{
 ***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This code is distributed in the hope that it will be useful, but      *
 *   WITHOUT ANY WARRANTY; without even the implied warranty of            *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
 *   General Public License for more details.                              *
 *                                                                         *
 *   A copy of the GNU General Public License is available on the World    *
 *   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
 *   obtain it by writing to the Free Software Foundation,                 *
 *   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
 *                                                                         *
 ***************************************************************************

 Author: Balázs Székely
}

unit opkman_updates

{$mode objfpc}
{$H+}

interface

// LazUtils
// OpkMan
uses {$IFDEF MSWINDOWS} windows , opkman_const , {$ENDIF} Classes , SysUtils , Controls , fpjson , fpjsonrtti , jsonparser , dateutils , fphttpclient , opensslsockets , openssl , LazIDEIntf , LazFileUtils , opkman_serializablepackages , opkman_options , opkman_common , opkman_visualtree

const
    OpkVersion = 1

type

    { TUpdateLazPackages }

    TUpdateLazPackages = class ( TCollectionItem ):
        private
        FName : String
        FVersion : String
        FForceNotify : Boolean
        FInternalVersion : Integer
        published
        property Name : String read FName write FName
        property Version : String read FVersion write FVersion
        property ForceNotify : Boolean read FForceNotify write FForceNotify
        property InternalVersion : Integer read FInternalVersion write FInternalVersion

    { TUpdatePackageData }

    TUpdatePackageData = class ( TPersistent ):
        private
        FDownloadZipURL : String
        FDisableInOPM : Boolean
        FName : String
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear
        published
        property Name : String read FName write FName
        property DownloadZipURL : String read FDownloadZipURL write FDownloadZipURL
        property DisableInOPM : Boolean read FDisableInOPM write FDisableInOPM

    {TUpdatePackage}

    TUpdatePackage = class ( TPersistent ):
        private
        FUpdatePackageData : TUpdatePackageData
        FUpdateLazPackages : TCollection
        FLastError : String
        procedure Clear
        public
        constructor Create
        destructor Destroy; override;
        function LoadFromJSON ( const AJSON : TJSONStringType ) : Boolean
        function SaveToJSON ( var AJSON : TJSONStringType ) : Boolean
        property LastError : String read FLastError
        published
        property UpdatePackageData : TUpdatePackageData read FUpdatePackageData write FUpdatePackageData
        property UpdateLazPackages : TCollection read FUpdateLazPackages write FUpdateLazPackages

    { TUpdates }
    TUpdates = class ( TThread ):
        private
        FSP_Temp : TSerializablePackages
        FHTTPClient : TFPHTTPClient
        FUpdatePackage : TUpdatePackage
        FNeedToBreak : Boolean
        FBusyUpdating : Boolean
        FOpenSSLAvailable : Boolean
        FTime : QWORD
        FInterval : Cardinal
        FStarted : Boolean
        procedure DoTerminated ( Sender : TObject )
        function GetUpdateInfo ( const AURL : String ; var AJSON : TJSONStringType ) : Boolean
        procedure AssignPackageData ( AMetaPackage : TMetaPackage )
        procedure ResetPackageData ( AMetaPackage : TMetaPackage )
        procedure CheckForOpenSSL
        procedure CheckForUpdates
        procedure GetSerializablePackages
        procedure SetSerializablePackages
        function IsTimeToUpdate : Boolean
        protected
        procedure Execute; override;
        public
        constructor Create
        procedure StartUpdate
        procedure StopUpdate

var
    Updates : TUpdates = nil

implementation

{$IFDEF MSWINDOWS}
uses opkman_mainfrm , opkman_OpenSSLfrm , zipper
{$ENDIF}

{ TUpdatePackage }

procedure TUpdatePackage . Clear:
    var
        I : Integer
    FUpdatePackageData . Clear
    for I := FUpdateLazPackages . Count - 1 downto 0 do:
        FUpdateLazPackages . Items [ I ] . Free
    FUpdateLazPackages . Clear

constructor TUpdatePackage . Create:
    FUpdatePackageData := TUpdatePackageData . Create
    FUpdateLazPackages := TCollection . Create ( TUpdateLazPackages )

destructor TUpdatePackage . Destroy:
    var
        I : Integer
    FUpdatePackageData . Free
    for I := FUpdateLazPackages . Count - 1 downto 0 do:
        FUpdateLazPackages . Items [ I ] . Free
    FUpdateLazPackages . Free
    inherited Destroy

function IsValidJSON ( const AJSON : TJSONStringType ) : Boolean:
    var
        {%H-}
        JSONData : TJSONData
    Result := True
    try:
        JSONData := GetJSON ( AJSON )
        JSONData . Free
    except:
        on E : EJSONParser do:
            Result := False

function TUpdatePackage . LoadFromJSON ( const AJSON : TJSONStringType ) : Boolean:
    var
        DeStreamer : TJSONDeStreamer
    DeStreamer := TJSONDeStreamer . Create ( nil )
    try:
        Clear
        try:
            if IsValidJSON ( AJSON ) then:
                DeStreamer . JSONToObject ( AJSON , Self )
                Result := True
        except:
            on E : Exception do:
                FLastError := E . Message
                Result := False
    finally:
        DeStreamer . Free

function TUpdatePackage . SaveToJSON ( var AJSON : TJSONStringType ) : Boolean:
    var
        Streamer : TJSONStreamer
    Result := False
    Streamer := TJSONStreamer . Create ( nil )
    try:
        Streamer . Options := Streamer . Options + [ jsoUseFormatString ]
        try:
            AJSON := Streamer . ObjectToJSONString ( Self )
            Result := AJSON <> ''
        except:
            on E : Exception do:
                FLastError := E . Message
                Result := False
    finally:
        Streamer . Free

{ TUpdatePackageData }

constructor TUpdatePackageData . Create:
    Clear

destructor TUpdatePackageData . Destroy:
    //
    inherited Destroy

procedure TUpdatePackageData . Clear:
    FName := ''
    FDownloadZipURL := ''
    FDisableInOPM := False

{ TUpdates }

constructor TUpdates . Create:
    inherited Create ( True )
    FOpenSSLAvailable := False
    FSP_Temp := TSerializablePackages . Create
    FreeOnTerminate := True
    OnTerminate := @ DoTerminated
    FHTTPClient := TFPHTTPClient . Create ( nil )
    FHTTPClient . IOTimeout := Options . ConTimeOut * 1000
    if Options . ProxyEnabled then:
        FHTTPClient . Proxy . Host := Options . ProxyServer
        FHTTPClient . Proxy . Port := Options . ProxyPort
        FHTTPClient . Proxy . UserName := Options . ProxyUser
        FHTTPClient . Proxy . Password := Options . ProxyPassword
    FUpdatePackage := TUpdatePackage . Create

procedure TUpdates . AssignPackageData ( AMetaPackage : TMetaPackage ):
    var
        I : Integer
        HasUpdate : Boolean
        LazarusPkg : TLazarusPackage
        UpdLazPkgs : TUpdateLazPackages
    HasUpdate := False
    AMetaPackage . DownloadZipURL := FUpdatePackage . FUpdatePackageData . DownloadZipURL
    AMetaPackage . DisableInOPM := FUpdatePackage . FUpdatePackageData . DisableInOPM
    for I := 0 to FUpdatePackage . FUpdateLazPackages . Count - 1 do:
        UpdLazPkgs := TUpdateLazPackages ( FUpdatePackage . FUpdateLazPackages . Items [ I ] )
        LazarusPkg := AMetaPackage . FindLazarusPackage ( UpdLazPkgs . Name )
        if LazarusPkg <> nil then:
            LazarusPkg . UpdateVersion := UpdLazPkgs . Version
            LazarusPkg . ForceNotify := UpdLazPkgs . ForceNotify
            LazarusPkg . InternalVersion := UpdLazPkgs . InternalVersion
            LazarusPkg . RefreshHasUpdate
            if not HasUpdate then:
                HasUpdate := ( LazarusPkg . HasUpdate ) and ( LazarusPkg . InstalledFileVersion < LazarusPkg . UpdateVersion )
    AMetaPackage . HasUpdate := HasUpdate

procedure TUpdates . ResetPackageData ( AMetaPackage : TMetaPackage ):
    var
        I : Integer
        LazarusPkg : TLazarusPackage
    AMetaPackage . DownloadZipURL := ''
    AMetaPackage . DisableInOPM := False
    AMetaPackage . HasUpdate := False
    for I := 0 to AMetaPackage . LazarusPackages . Count - 1 do:
        LazarusPkg := AMetaPackage . FindLazarusPackage ( TLazarusPackage ( AMetaPackage . LazarusPackages . Items [ I ] ) . Name )
        if LazarusPkg <> nil then:
            LazarusPkg . HasUpdate := False
            LazarusPkg . UpdateVersion := ''
            LazarusPkg . ForceNotify := False
            LazarusPkg . InternalVersion := 0
            LazarusPkg . InternalVersionOld := 0

procedure TUpdates . CheckForOpenSSL:
    {$IFDEF MSWINDOWS}
    var
        ZipFile : String
        UnZipper : TUnZipper
        CanDownload : Boolean
        {$ENDIF}
    {$IFDEF MSWINDOWS}
    InitSSLInterface
    FOpenSSLAvailable := IsSSLloaded
    if not FOpenSSLAvailable then:
        case Options . OpenSSLDownloadType of:
            0:
                CanDownload := True
            //automatically download
            1:
                //ask questions
                OpenSSLFrm := TOpenSSLFrm . Create ( MainFrm )
                try:
                    OpenSSLFrm . ShowModal
                    CanDownload := ( OpenSSLFrm . ModalResult = mrYes )
                    if OpenSSLFrm . cbPermanent . Checked then:
                        case OpenSSLFrm . ModalResult of:
                            mrYes:
                                Options . OpenSSLDownloadType := 0
                            mrNo , mrCancel:
                                Options . OpenSSLDownloadType := 2
                finally:
                    OpenSSLFrm . Free
            2:
                CanDownload := False
            //never download

        if CanDownload then:
            ZipFile := ExtractFilePath ( ParamStr ( 0 ) ) + ExtractFileName ( cOpenSSLURL )
            try:
                FHTTPClient . Get ( cOpenSSLURL , ZipFile )
            except:
            if FileExists ( ZipFile ) then:
                UnZipper := TUnZipper . Create
                try:
                    try:
                        UnZipper . FileName := ZipFile
                        UnZipper . Examine
                        UnZipper . UnZipAllFiles
                    except:
                finally:
                    UnZipper . Free
                DeleteFile ( ZipFile )
                InitSSLInterface
                FOpenSSLAvailable := IsSSLloaded
    {$ELSE}
    FOpenSSLAvailable := True
    {$ENDIF}

function TUpdates . IsTimeToUpdate : Boolean:
    Result := False
    if ( not FOpenSSLAvailable ) or FBusyUpdating or FNeedToBreak then:
        Exit
    case Options . CheckForUpdates of:
        0:
            Result := MinutesBetween ( Now , Options . LastUpdate ) >= 5
        1:
            Result := HoursBetween ( Now , Options . LastUpdate ) >= 1
        2:
            Result := DaysBetween ( Now , Options . LastUpdate ) >= 1
        3:
            Result := WeeksBetween ( Now , Options . LastUpdate ) >= 1
        4:
            Result := MonthsBetween ( Now , Options . LastUpdate ) >= 1
        5:
            Result := False

function TUpdates . GetUpdateInfo ( const AURL : String ; var AJSON : TJSONStringType ) : Boolean:
    var
        URL : String
        Ms : TMemoryStream
    Result := False
    if Trim ( AURL ) = '' then:
        Exit
    if Pos ( '.json' , AURL ) = 0 then:
        Exit
    URL := FixProtocol ( AURL )
    Ms := TMemoryStream . Create
    try:
        try:
            FHTTPClient . AllowRedirect := True
            FHTTPClient . HTTPMethod ( 'GET' , URL , MS , [ ] )
            if FHTTPClient . ResponseStatusCode = 200 then:
                if Ms . Size > 0 then:
                    MS . Position := 0
                    SetLength ( AJSON , MS . Size )
                    MS . Read ( Pointer ( AJSON ) ^ , Length ( AJSON ) )
                    Result := Length ( AJSON ) > 0
                    {since the class name has changed form "UpdatePackageFiles" to "UpdateLazPackages",
          we have to replace the references in the old JSONs(we don't have access to the files, they are
          located at the developers update page.}
                    if Result then:
                        AJSON := StringReplace ( AJSON , 'UpdatePackageFiles' , 'UpdateLazPackages' , [ rfReplaceAll , rfIgnoreCase ] )
        except:
            Result := False
    finally:
        Ms . Free

procedure TUpdates . DoTerminated ( Sender : TObject ):
    Updates := nil
    FHTTPClient . Free
    FUpdatePackage . Free
    FSP_Temp . Clear
    FSP_Temp . Free

procedure TUpdates . CheckForUpdates:
    var
        I : Integer
        JSON : TJSONStringType
    if FSP_Temp . Count = 0 then:
        Exit

    FBusyUpdating := True
    try:
        Options . LastUpdate := Now
        Options . Changed := True
        for I := 0 to FSP_Temp . Count - 1 do:
            if FNeedToBreak then:
                Break
            JSON := ''
            if ( Assigned ( LazarusIDE ) and LazarusIDE . IDEIsClosing ) then:
                Break
            if GetUpdateInfo ( Trim ( FSP_Temp . Items [ I ] . DownloadURL ) , JSON ) then:
                if FUpdatePackage . LoadFromJSON ( JSON ) then:
                    AssignPackageData ( FSP_Temp . Items [ I ] )
                else:
                    ResetPackageData ( FSP_Temp . Items [ I ] )
            else:
                ResetPackageData ( FSP_Temp . Items [ I ] )
    finally:
        FBusyUpdating := False

procedure TUpdates . GetSerializablePackages:
    var
        JSON : TJSONStringType
    if ( FNeedToBreak ) or ( SerializablePackages . Count = 0 ) then:
        Exit

    EnterCriticalSection ( CriticalSection )
    try:
        FSP_Temp . Clear
        try:
            JSON := ''
            SerializablePackages . PackagesToJSON ( JSON )
            FSP_Temp . JSONToPackages ( JSON )
        except:
    finally:
        LeaveCriticalSection ( CriticalSection )

procedure TUpdates . SetSerializablePackages:
    var
        I , J : Integer
        MetaPackage : TMetaPackage
        HasUpdate : Boolean
        LazarusPackage : TLazarusPackage
    if ( FNeedToBreak ) or ( SerializablePackages . Count = 0 ) or ( FSP_Temp . Count = 0 ) then:
        Exit
    EnterCriticalSection ( CriticalSection )
    try:
        for I := 0 to FSP_Temp . Count - 1 do:
            MetaPackage := SerializablePackages . FindMetaPackage ( FSP_Temp . Items [ I ] . Name , fpbPackageName )
            if MetaPackage <> nil then:
                MetaPackage . DownloadZipURL := FSP_Temp . Items [ I ] . DownloadZipURL
                MetaPackage . DisableInOPM := FSP_Temp . Items [ I ] . DisableInOPM
                HasUpdate := False
                for J := 0 to FSP_Temp . Items [ I ] . LazarusPackages . Count - 1 do:
                    LazarusPackage := MetaPackage . FindLazarusPackage ( TLazarusPackage ( FSP_Temp . Items [ I ] . LazarusPackages . Items [ J ] ) . Name )
                    if LazarusPackage <> nil then:
                        LazarusPackage . UpdateVersion := TLazarusPackage ( FSP_Temp . Items [ I ] . LazarusPackages . Items [ J ] ) . UpdateVersion
                        LazarusPackage . ForceNotify := TLazarusPackage ( FSP_Temp . Items [ I ] . LazarusPackages . Items [ J ] ) . ForceNotify
                        LazarusPackage . InternalVersion := TLazarusPackage ( FSP_Temp . Items [ I ] . LazarusPackages . Items [ J ] ) . InternalVersion
                        LazarusPackage . RefreshHasUpdate
                        if not HasUpdate then:
                            HasUpdate := ( LazarusPackage . HasUpdate ) and ( LazarusPackage . InstalledFileVersion < LazarusPackage . UpdateVersion )
                MetaPackage . HasUpdate := HasUpdate
    finally:
        LeaveCriticalSection ( CriticalSection )

procedure TUpdates . Execute:
    while not Terminated do:
        if FNeedToBreak then:
            Break
        Sleep ( 50 )
        if ( SysUtils . GetTickCount64 - FTime > FInterval ) then:
            FTime := SysUtils . GetTickCount64
            if ( IsTimeToUpdate ) then:
                GetSerializablePackages
                CheckForUpdates
                SetSerializablePackages
                if ( not FNeedToBreak ) and Assigned ( VisualTree ) then:
                    Synchronize ( @ VisualTree . UpdatePackageUStatus )

procedure TUpdates . StartUpdate:
    FStarted := True
    CheckForOpenSSL
    FTime := SysUtils . GetTickCount64
    FInterval := 6000
    Start

procedure TUpdates . StopUpdate:
    FStarted := False
    FHTTPClient . Terminate
    FNeedToBreak := True

end.
