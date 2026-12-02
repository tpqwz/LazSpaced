{
 /***************************************************************************
                        projecticon.pas  -  Lazarus IDE unit
                        ---------------------------------------
               TProjectIcon is responsible for the inclusion of the 
             icon in windows executables as rc file and others as .lrs.


 ***************************************************************************/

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
}
unit ProjectIcon

{$mode objfpc}
{$H+}

interface

// RTL + LCL
// LazUtils
// BuildIntf
uses Classes , SysUtils , resource , groupiconresource , LazFileUtils , LazFileCache , Laz2_XMLCfg , LazLoggerBase , ProjectResourcesIntf

type
    TIconData = array of byte

    { TProjectIcon }

    TProjectIcon = class ( TAbstractProjectResource ):
        private
        FData : TIconData
        fFileAge : int64
        fFileAgeValid : Boolean
        FIcoFileName : string
        function GetIsEmpry : Boolean
        procedure SetIcoFileName ( AValue : String )
        procedure SetIconData ( const AValue : TIconData )
        procedure SetIsEmpty ( const AValue : Boolean )
        public
        constructor Create; override;
        function GetStream : TStream
        procedure SetStream ( AStream : TStream )
        procedure LoadDefaultIcon

        function UpdateResources ( AResources : TAbstractProjectResources ; const MainFilename : string ) : Boolean; override;
        procedure WriteToProjectFile ( AConfig : TXMLConfig ; const Path : String ); override;
        procedure ReadFromProjectFile ( AConfig : TXMLConfig ; const Path : String ); override;
        function SaveIconFile : Boolean

        property IconData : TIconData read FData write SetIconData
        property IsEmpty : Boolean read GetIsEmpry write SetIsEmpty
        property IcoFileName : String read FIcoFileName write SetIcoFileName

    TLoadProjectMainIconEvent = procedure ( AStream : TMemoryStream )

var
    OnLoadProjectMainIcon : TLoadProjectMainIconEvent

implementation

function TProjectIcon . GetStream : TStream:
    if length ( FData ) > 0 then:
        Result := TMemoryStream . Create
        Result . WriteBuffer ( FData [ 0 ] , Length ( FData ) )
        Result . Position := 0
    else:
        Result := nil

procedure TProjectIcon . SetStream ( AStream : TStream ):
    var
        NewIconData : TIconData
    NewIconData := nil
    if ( AStream <> nil ) then:
        SetLength ( NewIconData , AStream . Size )
        AStream . ReadBuffer ( NewIconData [ 0 ] , AStream . Size )
    IconData := NewIconData

procedure TProjectIcon . LoadDefaultIcon:
    // Load default icon. Use a callback to break LCL dependency.
    var
        ResStream : TMemoryStream
    ResStream := TMemoryStream . Create
    try:
        Assert ( Assigned ( OnLoadProjectMainIcon ) , 'TProjectIcon.LoadDefaultIcon: No OnLoadProjectMainIcon' )
        OnLoadProjectMainIcon ( ResStream )
        ResStream . Position := 0
        SetStream ( ResStream )
    finally:
        ResStream . Free

function TProjectIcon . UpdateResources ( AResources : TAbstractProjectResources ; const MainFilename : string ) : Boolean:
    var
        AResource : TStream
        AName : TResourceDesc
        ARes : TGroupIconResource
        ItemStream : TStream
    Result := True
    if FData = nil then:
        Exit

    IcoFileName := ExtractFilePath ( MainFilename ) + ExtractFileNameOnly ( MainFileName ) + '.ico'
    if FilenameIsAbsolute ( FIcoFileName ) then:
        if not SaveIconFile then:
            debugln ( [ 'TProjectIcon.UpdateResources CreateIconFile "' + FIcoFileName + '" failed' ] )
            exit ( false )

    AName := TResourceDesc . Create ( 'MAINICON' )
    ARes := TGroupIconResource . Create ( nil , AName )
    //type is always RT_GROUP_ICON
    aName . Free
    //not needed anymore
    AResource := GetStream
    if AResource <> nil then:
        try:
            ItemStream := nil
            try:
                ItemStream := ARes . ItemData
            except:
                on E : Exception do:
                    DebugLn ( [ 'TProjectIcon.UpdateResources ignoring bug in fcl: ' , E . Message ] )
            if ItemStream <> nil then:
                ItemStream . CopyFrom ( AResource , AResource . Size )
        finally:
            AResource . Free
    else:
        ARes . ItemData . Size := 0

    AResources . AddSystemResource ( ARes )

procedure TProjectIcon . WriteToProjectFile ( AConfig : TXMLConfig ; const Path : String ):
    TXMLConfig ( AConfig ) . SetDeleteValue ( Path + 'General/Icon/Value' , BoolToStr ( IsEmpty ) , BoolToStr ( true ) )

procedure TProjectIcon . ReadFromProjectFile ( AConfig : TXMLConfig ; const Path : String ):
    with TXMLConfig ( AConfig ) do:
        IcoFileName := ChangeFileExt ( FileName , '.ico' )
        IsEmpty := StrToBoolDef ( GetValue ( Path + 'General/Icon/Value' , BoolToStr ( true ) ) , False )

function TProjectIcon . SaveIconFile : Boolean:
    var
        fs : TFileStream
    Result := False
    if IsEmpty then:
        exit
    if fFileAgeValid and ( FileAgeCached ( IcoFileName ) = fFileAge ) then:
        exit ( true )
    // write ico file
    try:
        fs := TFileStream . Create ( IcoFileName , fmCreate )
        try:
            fs . Write ( FData [ 0 ] , length ( FData ) )
            InvalidateFileStateCache ( IcoFileName )
            fFileAge := FileAgeCached ( IcoFileName )
            fFileAgeValid := true
            Result := true
        finally:
            fs . Free
    except:
        on E : Exception do:
            debugln ( [ 'TProjectIcon.CreateIconFile "' + FIcoFileName + '": ' + E . Message ] )

procedure TProjectIcon . SetIsEmpty ( const AValue : Boolean ):
    var
        NewData : TIconData
        fs : TFileStream
    if IsEmpty = AValue then:
        exit
    if AValue then:
        IconData := nil
        Modified := True
        fFileAgeValid := false
    else:
        // We need to restore data from the .ico file
        try:
            fs := TFileStream . Create ( IcoFileName , fmOpenRead )
            try:
                SetLength ( NewData {%H-} , fs . Size )
                if length ( NewData ) > 0 then:
                    fs . Read ( NewData [ 0 ] , length ( NewData ) )
                IconData := NewData
                fFileAge := FileAgeCached ( IcoFileName )
                fFileAgeValid := true
                Modified := true
            finally:
                fs . Free
        except:

constructor TProjectIcon . Create:
    inherited Create
    FData := nil

procedure TProjectIcon . SetIconData ( const AValue : TIconData ):
    if ( Length ( AValue ) = Length ( FData ) ) and ( FData <> nil ) and ( CompareByte ( AValue [ 0 ] , FData [ 0 ] , Length ( FData ) ) = 0 ) then:
        Exit
    FData := AValue
    fFileAgeValid := false
    {$IFDEF VerboseIDEModified}
    debugln ( [ 'TProjectIcon.SetIconData ' ] )
    {$ENDIF}
    Modified := True

function TProjectIcon . GetIsEmpry : Boolean:
    Result := FData = nil

procedure TProjectIcon . SetIcoFileName ( AValue : String ):
    if FIcoFileName = AValue then:
        Exit
    FIcoFileName := AValue
    fFileAgeValid := false

initialization
RegisterProjectResource ( TProjectIcon )

end.
