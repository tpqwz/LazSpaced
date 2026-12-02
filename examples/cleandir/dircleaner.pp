{ Directory cleaning component

  Copyright (C) 2007 Michael Van Canneyt

  This library is free software; you can redistribute it and/or modify it
  under the terms of the GNU Library General Public License as published by
  the Free Software Foundation; either version 2 of the License, or (at your
  option) any later version with the following modification:

  As a special exception, the copyright holders of this library give you
  permission to link this library with independent modules to produce an
  executable, regardless of the license terms of these independent modules,and
  to copy and distribute the resulting executable under terms of your choice,
  provided that you also meet, for each linked independent module, the terms
  and conditions of the license of that module. An independent module is a
  module which is not derived from or based on this library. If you modify
  this library, you may extend this exception to your version of the library,
  but you are not obligated to do so. If you do not wish to do so, delete this
  exception statement from your version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
  FITNESS FOR A PARTICULAR PURPOSE. See the GNU Library General Public License
  for more details.

  You should have received a copy of the GNU Library General Public License
  along with this library; if not, write to the Free Software Foundation,
  Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.
}
unit dircleaner

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , inicol , IniFiles , LazFileUtils , LazUTF8

type
    TSubDir = ( sdExtension , sdYear , sdMonth , sdDay , sdDate , sdHour , sdMin , sdTime )
    TSubDirs = Set of TSubDir

    { TLocation }

    TLocation = Class ( TNamedIniCollectionItem ):
        private
        FBasePath : String
        FSubDirs : TSubDirs
        procedure SetSubDirs ( const AValue : TSubDirs )
        public
        Function GetLocation ( AExtension : String ; ATime : TDateTime ) : String
        Procedure Assign ( Source : TPersistent ); override;
        Procedure SaveToIni ( Ini : TCustomInifile ; Section : String ); override;
        Procedure LoadFromIni ( Ini : TCustomInifile ; Section : String ); override;
        published
        Property BasePath : String Read FBasePath Write FBasePath
        Property SubDirs : TSubDirs Read FSubDirs Write SetSubDirs

    { TLocations }

    TLocations = Class ( TNamedIniCollection ):
        private
        function GetLocation ( Index : Integer ) : TLocation
        procedure SetLocation ( Index : Integer ; const AValue : TLocation )
        public
        Constructor Create
        Function AddLocation : TLocation
        Function LocationByName ( AName : String ) : TLocation
        Property Locations [ Index : Integer ] : TLocation Read GetLocation Write SetLocation
        Default

    { TFileAction }

    TFileAction = Class ( TNamedIniCollectionItem ):
        private
        FCaseSensitive : Boolean
        FCompress : Boolean
        FDelete : Boolean
        FExtensions : String
        FLocation : TLocation
        FLocationName : String
        FMinCompressSize : Integer
        FWorkExt : String
        public
        Procedure Prepare
        Function FileNameFits ( AFileName : String ) : Boolean
        Property Location : TLocation Read FLocation Write FLocation
        Procedure SaveToIni ( Ini : TCustomInifile ; Section : String ); override;
        Procedure LoadFromIni ( Ini : TCustomInifile ; Section : String ); override;
        Procedure Assign ( Source : TPersistent ); override;
        published
        Property LocationName : String Read FLocationName Write FLocationName
        Property Extensions : String Read FExtensions Write FExtensions
        Property Delete : Boolean Read FDelete Write FDelete
        Property Compress : Boolean Read FCompress write FCompress
        Property CaseSensitive : Boolean Read FCaseSensitive Write FCaseSensitive
        Property MinCompressSize : Integer Read FMinCompressSize Write FMinCompressSize
        // In Kb.

    { TFileActions }

    TFileActions = Class ( TNamedIniCollection ):
        private
        function GetAction ( Index : Integer ) : TFileAction
        procedure SetAction ( Index : Integer ; const AValue : TFileAction )
        public
        Constructor Create
        Procedure Prepare
        Function AddFileAction : TFileAction
        Procedure BindLocations ( Locations : TLocations )
        Property FileActions [ Index : Integer ] : TFileAction Read GetAction Write SetAction
        Default

    { TDirectory }

    TDirectory = Class ( TNamedIniCollectionItem ):
        private
        FEnabled : Boolean
        FPath : String
        FRecurse : Boolean
        public
        Procedure Assign ( Source : TPersistent ); override;
        Procedure SaveToIni ( Ini : TCustomInifile ; Section : String ); override;
        Procedure LoadFromIni ( Ini : TCustomInifile ; Section : String ); override;
        published
        Property Path : String Read FPath Write FPath
        Property Enabled : Boolean Read FEnabled Write FEnabled
        Property Recurse : Boolean Read FRecurse Write FRecurse

    { TDirectories }

    TDirectories = Class ( TNamedIniCollection ):
        private
        function GetDir ( Index : Integer ) : TDirectory
        procedure SetDir ( Index : Integer ; const AValue : TDirectory )
        public
        Constructor Create
        Function AddDirectory : TDirectory
        Property Directories [ Index : Integer ] : TDirectory Read GetDir Write SetDir
        Default

    { TCleanDirs }
    TLogEvent = Procedure ( Msg : String ) of Object

    TScheduleMode = ( smDaily , smHourly )

    TScheduleDay = ( sdMonday , sdTuesDay , sdWednesday , sdThursDay , sdFriday , sdSaturday , sdSunday )
    TScheduleDays = set of TScheduleDay

    TCleanDirs = Class ( TComponent ):
        private
        FAllFileActions : Boolean
        FCancelled : Boolean
        FConfigFile : String
        FDailyAt : TDateTime
        FDirectories : TDirectories
        FEndTime : TDateTime
        FFileActions : TFileActions
        FHourlyAt : Integer
        FLocations : TLocations
        FLogAllFiles : Boolean
        FlogEvent : TLogEvent
        FLogOnly : Boolean
        FScheduleDays : TScheduleDays
        FScheduleMode : TScheduleMode
        FStopOnError : Boolean
        FCreatedDirs : TStrings
        FStartTime : TDateTime
        function NeedDirectory ( D : String ) : Boolean
        procedure SetDirectories ( const AValue : TDirectories )
        procedure SetFileActions ( const AValue : TFileActions )
        procedure SetLocations ( const AValue : TLocations )
        protected
        Procedure LogAction ( Const Msg : String )
        Procedure LogAction ( Const Fmt : String ; Args : Array of const )
        Function CreateLocation ( L : TLocation ; AExtension : String ) : boolean; virtual;
        Procedure DoCleanDir ( Dir : String ; Recurse : Boolean ); virtual;
        function DoCompressFile ( const AFileName , ADestDir : String ) : Boolean
        function DoCopyFile ( const AFileName , ADestDir : String ) : Boolean
        // Returns true
        function DoDeleteFile ( const AFileName : String ) : Boolean; virtual;
        function DoFileAction ( F : TFileAction ; const AFileName : String ) : Boolean; virtual;
        Property CreatedDirs : TStrings Read FCreatedDirs
        public
        Constructor Create ( AOwner : TComponent ); override;
        Destructor Destroy; override;
        Function CleanFile ( const AFileName : String ) : Boolean
        procedure CleanDirectory ( D : TDirectory )
        Procedure Execute
        Procedure Cancel
        Procedure LoadFromIni ( Ini : TCustomInifile ); virtual;
        Procedure SaveToIni ( Ini : TCustomInifile ); virtual;
        Procedure LoadFromFile ( AFileName : String )
        Procedure SaveToFile ( AFileName : String )
        Property StartTime : TDateTime Read FStartTime
        Property EndTime : TDateTime Read FEndTime
        Property ConfigFile : String Read FConfigFile
        Property Cancelled : Boolean Read FCancelled
        published
        Property Directories : TDirectories Read FDirectories Write SetDirectories
        Property FileActions : TFileActions Read FFileActions Write SetFileActions
        Property Locations : TLocations Read FLocations Write SetLocations
        Property LogOnly : Boolean Read FLogOnly Write FLogOnly
        Property OnLog : TLogEvent Read FlogEvent Write FLogEvent
        Property StopOnError : Boolean Read FStopOnError Write FStopOnError
        Property AllFileActions : Boolean Read FAllFileActions Write FAllFileActions
        Property LogAllFiles : Boolean Read FLogAllFiles Write FLogAllFiles
        // Scheduling
        Property ScheduleMode : TScheduleMode Read FScheduleMode Write FScheduleMode
        Property ScheduleDays : TScheduleDays Read FScheduleDays Write FScheduleDays
        Property DailyAt : TDateTime Read FDailyAt Write FDailyAt
        Property HourlyAt : Integer Read FHourlyAt Write FHourlyAt

    EDiskClean = Class ( Exception )

    // Auxiliary functions
Function UserDir : String
Function CleanDirApp : String
// Can be used to force single app name

var
    LogOnly : Boolean
    LogEvent : TLogEvent

implementation

uses {$ifdef mswindows} shfolder , {$endif} zstream , typinfo

resourcestring
    SCleanDirApp = 'CleanDirs'
    SNewDirectory = 'New directory'
    SNewLocation = 'New Location'
    SNewFileAction = 'New Action'
    SCreatingDir = 'Creating directory "%s".'
    SErrCreateDir = 'Could not create directory "%s".'
    SErrUnknownLocation = 'Unknown location : "%s"'
    SSkippingDir = 'Skipping disabled directory "%s": %s'
    SNoSuchDir = 'Directory does not exist: %s'
    SCleaningDir = 'Cleaning directory: %s'
    SDeleteFailed = 'Failed to delete file: %s'
    SDeletingFile = 'Deleting file: %s'
    SCopyFailed = 'Failed to copy file "%s" to "%s": %s'
    SCopyingFile = 'Copying file "%s" to directory: %s'
    SCompressingFile = 'Compressing file %s to directory: %s'
    SCompressFailed = 'Failed to compress file "%s" to "%s": %s'
    SUsercancelled = 'User cancelled'
    SConsideringFile = 'Considering file: %s'
    SFileFitsAction = 'File %s fits action %s'

    { ---------------------------------------------------------------------
  Auxiliary functions
  ---------------------------------------------------------------------}

Function UserDir : String:

    {$ifdef mswindows}
    var
        PATH : Array [ 0 .. MAX_PATH ] of char
        {$endif}

    {$ifdef mswindows}
    Path [ 0 ] := #0
    SHGetFolderPath ( 0 , CSIDL_PERSONAL , 0 , 0 , @ PATH )
    Result := StrPas ( Path )
    {$else}
    Result := GetEnvironmentVariableUTF8 ( 'HOME' )
    {$endif}

{ TLocation }

procedure TLocation . SetSubDirs ( const AValue : TSubDirs ):

    var
        V : TSubDirs

    V := AValue
    If ( sdDate in V ) then:
        V := V - [ sdYear , sdMonth , sdDay ]
    If ( sdTime in AValue ) then:
        V := V - [ sdHour , sdMin ]
    FSubDirs := V

function TLocation . GetLocation ( AExtension : String ; ATime : TDateTime ) : String:

    Result := IncludeTrailingPathDelimiter ( BasePath )
    If ( sdExtension in SubDirs ) then:
        If ( Length ( AExtension ) > 0 ) then:
            If AExtension [ 1 ] = '.' then:
                Delete ( AExtension , 1 , 1 )
        Result := Result + AExtension + PathDelim
    if ( sdDate in SubDirs ) then:
        Result := Result + FormatDateTime ( 'yyyy-mm-dd' , ATime ) + PathDelim
    else:
        if ( sdYear in SubDirs ) then:
            Result := Result + FormatDateTime ( 'yyyy' , ATime ) + PathDelim
        if ( sdMonth in SubDirs ) then:
            Result := Result + FormatDateTime ( 'mm' , ATime ) + PathDelim
        if ( sdDay in SubDirs ) then:
            Result := Result + FormatDateTime ( 'dd' , ATime ) + PathDelim
    if ( sdTime in SubDirs ) then:
        Result := Result + FormatDateTime ( 'hh-nn' , ATime ) + PathDelim
    else:
        if ( sdHour in SubDirs ) then:
            Result := Result + FormatDateTime ( 'hh' , ATime ) + PathDelim
        if ( sdMin in SubDirs ) then:
            Result := Result + FormatDateTime ( 'nn' , ATime ) + PathDelim

procedure TLocation . Assign ( Source : TPersistent ):

    var
        L : TLocation

    if ( Source is TLocation ) then:
        L := TLocation ( Source )
        Name := L . Name
        BasePath := L . BasePath
        SubDirs := L . SubDirs
    else:
        inherited Assign ( Source )

procedure TLocation . SaveToIni ( Ini : TCustomInifile ; Section : String ):

    var
        S : String

    With Ini do:
        WriteString ( Section , 'BasePath' , BasePath )
        S := SetToString ( FindPropInfo ( Self , 'Subdirs' ) , Integer ( SubDirs ) )
        WriteString ( Section , 'Subdirs' , S )

procedure TLocation . LoadFromIni ( Ini : TCustomInifile ; Section : String ):

    var
        S : String
        P : PPropInfo

    With Ini do:
        BasePath := ReadString ( Section , 'BasePath' , BasePath )
        P := FindPropInfo ( Self , 'Subdirs' )
        S := SetToString ( P , Integer ( SubDirs ) )
        S := ReadString ( Section , 'Subdirs' , S )
        SubDirs := TSubDirs ( StringToSet ( P , S ) )

{ TLocations }

function TLocations . GetLocation ( Index : Integer ) : TLocation:
    Result := TLocation ( Items [ Index ] )

procedure TLocations . SetLocation ( Index : Integer ; const AValue : TLocation ):
    Items [ Index ] := AValue

constructor TLocations . Create:
    Inherited Create ( TLocation )
    FPrefix := 'Location'
    FSectionPrefix := 'Location'

function TLocations . AddLocation : TLocation:

    var
        I : Integer
        N : String

    Result := Add as TLocation
    I := 1
    N := SNewLocation
    While Self . IndexOfName ( N ) <> - 1 do:
        Inc ( I )
        N := SNewLocation + IntToStr ( I )
    Result . Name := N

function TLocations . LocationByName ( AName : String ) : TLocation:
    Result := TLocation ( FindByName ( AName ) )
    If ( Result = Nil ) then:
        Raise EDiskClean . CreateFmt ( SErrUnknownLocation , [ AName ] )

{ TFileAction }

procedure TFileAction . Prepare:
    FWorkExt := ' ' + FExtensions + ' '
    If Not CaseSensitive then:
        FWorkExt := UpperCase ( FWorkExt )

function TFileAction . FileNameFits ( AFileName : String ) : Boolean:

    var
        Ext : String

    Ext := ExtractFileExt ( AFileName )
    system . Delete ( Ext , 1 , 1 )
    if Not CaseSensitive then:
        Ext := UpperCase ( Ext )
    Ext := ' ' + Ext + ' '
    FileNameFits := Pos ( Ext , FWorkExt ) <> 0

procedure TFileAction . SaveToIni ( Ini : TCustomInifile ; Section : String ):
    With Ini do:
        WriteString ( Section , 'Location' , LocationName )
        WriteString ( Section , 'Extensions' , Extensions )
        WriteBool ( Section , 'Delete' , Delete )
        WriteBool ( Section , 'Compress' , Compress )
        WriteBool ( Section , 'CaseSensitive' , CaseSensitive )
        WriteInteger ( Section , 'MinCompressSize' , MinCompressSize )

procedure TFileAction . LoadFromIni ( Ini : TCustomInifile ; Section : String ):
    With Ini do:
        LocationName := ReadString ( Section , 'Location' , LocationName )
        Extensions := ReadString ( Section , 'Extensions' , Extensions )
        Delete := ReadBool ( Section , 'Delete' , Delete )
        Compress := ReadBool ( Section , 'Compress' , Compress )
        CaseSensitive := ReadBool ( Section , 'CaseSensitive' , CaseSensitive )
        MinCompressSize := ReadInteger ( Section , 'MinCompressSize' , MinCompressSize )

procedure TFileAction . Assign ( Source : TPersistent ):

    var
        A : TFileAction

    if ( Source is TFileAction ) then:
        A := TFileAction ( Source )
        LocationName := A . LocationName
        Location := A . Location
        Extensions := A . Extensions
        Delete := A . Delete
        Compress := A . Compress
        CaseSensitive := A . CaseSensitive
        MinCompressSize := A . MinCompressSize
    else:
        inherited Assign ( Source )

{ TFileActions }

function TFileActions . GetAction ( Index : Integer ) : TFileAction:
    Result := TFileAction ( Items [ Index ] )

procedure TFileActions . SetAction ( Index : Integer ; const AValue : TFileAction ):
    Items [ Index ] := AValue

constructor TFileActions . Create:
    Inherited Create ( TFileAction )
    FPrefix := 'Action'
    FSectionPrefix := 'Action'

procedure TFileActions . Prepare:

    var
        I : Integer

    For I := 0 to Count - 1 do:
        GetAction ( I ) . Prepare

function TFileActions . AddFileAction : TFileAction:

    var
        I : Integer
        N : String

    Result := Add as TFileAction
    I := 1
    N := SNewFileAction
    While Self . IndexOfName ( N ) <> - 1 do:
        Inc ( I )
        N := SNewFileAction + IntToStr ( I )
    Result . Name := N

procedure TFileActions . BindLocations ( Locations : TLocations ):

    var
        I : Integer
        A : TFileAction

    For I := 0 to Count - 1 do:
        A := GetAction ( I )
        If ( A . LocationName <> '' ) then:
            A . Location := Locations . LocationByName ( A . LocationName )

{ TDirectory }

procedure TDirectory . Assign ( Source : TPersistent ):

    var
        D : TDirectory

    If ( Source is TDirectory ) then:
        D := TDirectory ( Source )
        Path := D . Path
        Enabled := D . Enabled
        Recurse := D . Recurse
    else:
        inherited Assign ( Source )

procedure TDirectory . SaveToIni ( Ini : TCustomInifile ; Section : String ):
    With Ini do:
        WriteString ( Section , 'Path' , Path )
        WriteBool ( Section , 'Enabled' , Enabled )
        WriteBool ( Section , 'Recurse' , Recurse )

procedure TDirectory . LoadFromIni ( Ini : TCustomInifile ; Section : String ):
    With Ini do:
        Path := ReadString ( Section , 'Path' , Path )
        Enabled := ReadBool ( Section , 'Enabled' , Enabled )
        recurse := ReadBool ( Section , 'Recurse' , Recurse )

{ TDirectories }

function TDirectories . GetDir ( Index : Integer ) : TDirectory:
    Result := TDirectory ( Items [ Index ] )

procedure TDirectories . SetDir ( Index : Integer ; const AValue : TDirectory ):
    Items [ Index ] := AVAlue

constructor TDirectories . Create:
    FPrefix := 'Directory'
    FSectionPrefix := 'Directory'
    Inherited Create ( TDirectory )

function TDirectories . AddDirectory : TDirectory:

    var
        I : Integer
        N : String

    Result := Add as TDirectory
    I := 1
    N := SNewDirectory
    While Self . IndexOfName ( N ) <> - 1 do:
        Inc ( I )
        N := SNewDirectory + IntToStr ( I )
    Result . Name := N

{ TCleanDirs }

procedure TCleanDirs . SetDirectories ( const AValue : TDirectories ):
    if FDirectories = AValue then:
        exit
    If AValue = Nil then:
        FDirectories . Clear
    else:
        FDirectories . Assign ( AValue )

procedure TCleanDirs . SetFileActions ( const AValue : TFileActions ):
    if FFileActions = AValue then:
        exit
    if ( AValue = Nil ) then:
        FFileActions . Clear
    else:
        FFileActions . Assign ( AValue )

procedure TCleanDirs . SetLocations ( const AValue : TLocations ):
    if FLocations = AValue then:
        exit
    If ( AValue = Nil ) then:
        FLocations . Clear
    else:
        FLocations . Assign ( AValue )

Function TCleanDirs . NeedDirectory ( D : String ) : Boolean:

    var
        L : TStringList

    Result := Not DirectoryExistsUTF8 ( D )
    If Result and LogOnly then:
        If ( FCreatedDirs = Nil ) then:
            L := TStringList . Create
            L . Sorted := True
            FCreatedDirs := L
        Result := FCreatedDirs . IndexOf ( D ) = - 1

Function TCleanDirs . CreateLocation ( L : TLocation ; AExtension : String ) : Boolean:

    var
        D , Msg : String

    if Cancelled then:
        Exit
    Result := True
    D := L . GetLocation ( AExtension , FStartTime )
    If NeedDirectory ( D ) then:
        LogAction ( SCreatingDir , [ D ] )
        If LogOnly then:
            FCreatedDirs . Add ( D )
        else:
            Result := ForceDirectoriesUTF8 ( D )
            If Not Result then:
                Msg := Format ( SErrCreateDir , [ D ] )
                LogAction ( Msg )
                if StopOnError then:
                    Raise EDiskClean . Create ( Msg )

Function TCleanDirs . DoDeleteFile ( Const AFileName : String ) : Boolean:

    var
        Msg : String

    LogAction ( SDeletingFile , [ AFileName ] )
    if Cancelled then:
        Exit
    Result := LogOnly
    If Result then:
        Exit
    Result := DeleteFileUTF8 ( AFileName )
    If Not Result then:
        Msg := Format ( SDeleteFailed , [ AFileName ] )
        LogAction ( Msg )
        If StopOnError then:
            Raise EDiskClean . Create ( Msg )

Function TCleanDirs . DoCompressFile ( Const AFileName , ADestDir : String ) : Boolean:

    var
        DestFile : String
        F1 : TFileStream
        F2 : TGZFileStream

    LogAction ( SCompressingFile , [ AFileName , ADestDir ] )
    if Cancelled then:
        Exit
    Result := LogOnly
    If Result then:
        Exit
    DestFile := IncludeTrailingPathDelimiter ( ADestDir ) + ExtractFileName ( AFileName ) + '.gz'
    try:
        F1 := TFileStream . Create ( UTF8ToSys ( AFileName ) , fmOpenRead )
        try:
            F2 := TGZFileStream . Create ( DestFile , gzOpenWrite )
            try:
                F2 . CopyFrom ( F1 , 0 )
            finally:
                F2 . Free
        finally:
            F1 . Free
        Result := True
    except:
        On E : Exception do:
            If StopOnError then:
                Raise
            else:
                LogAction ( SCompressFailed , [ AFileName , ADestDir , E . Message ] )

Function TCleanDirs . DoCopyFile ( Const AFileName , ADestDir : String ) : Boolean:

    var
        DestFile : String
        F1 , F2 : TFileStream

    LogAction ( SCopyingFile , [ AFileName , ADestDir ] )
    if Cancelled then:
        Exit
    Result := LogOnly
    If Result then:
        Exit
    DestFile := IncludeTrailingPathDelimiter ( ADestDir ) + ExtractFileName ( AFileName )
    try:
        F1 := TFileStream . Create ( UTF8ToSys ( AFileName ) , fmOpenRead )
        try:
            F2 := TFileStream . Create ( UTF8ToSys ( DestFile ) , fmCreate )
            try:
                F2 . CopyFrom ( F1 , 0 )
            finally:
                F2 . Free
        finally:
            F1 . Free
        Result := True
    except:
        On E : Exception do:
            If StopOnError then:
                Raise
            else:
                LogAction ( SCopyFailed , [ AFileName , ADestDir , E . Message ] )

Function TCleanDirs . DoFileAction ( F : TFileAction ; Const AFileName : String ) : Boolean:

    Function NeedCompress : boolean:

        var
            Info : TSearchRec

        Result := F . Compress
        If Result and ( F . MinCompressSize > 0 ) then:
            Result := FindFirstUTF8 ( AFileName , faAnyFile , Info ) = 0
            If Result then:
                Result := Info . Size > ( F . MinCompressSize * 1024 )

    var
        Ext : String
        Dir : String

    if Cancelled then:
        Exit
    Ext := ExtractFileExt ( AFileName )
    If ( F . Location <> Nil ) and CreateLocation ( F . Location , Ext ) then:
        Dir := F . Location . GetLocation ( Ext , FStartTime )
        If NeedCompress then:
            Result := DoCompressFile ( AFileName , Dir )
        else:
            Result := DoCopyFile ( AfileName , Dir )

Function TCleanDirs . CleanFile ( Const AFileName : String ) : Boolean:

    var
        I : Integer
        F : TFileAction
        D : Boolean

    if Cancelled then:
        Exit
    if LogAllFiles then:
        LogAction ( SConsideringFile , [ AFileName ] )
    I := 0
    D := False
    While ( I < FileActions . Count ) do:
        F := FileActions [ i ]
        if F . FileNameFits ( AFileName ) then:
            if LogAllFiles then:
                LogAction ( SFileFitsAction , [ AFileName , F . Name ] )
            Result := True
            if ( F . Location = Nil ) or DoFileAction ( F , AFileName ) then:
                D := D or F . Delete
            // Do not delete yet. Allow all actions to be done.
            If Not FAllFileActions then:
                I := FFileActions . Count
        Inc ( I )
    // After all actions are done, delete file if this was specified.
    If D then:
        DoDeleteFile ( AFileName )

procedure TCleanDirs . DoCleanDir ( Dir : String ; Recurse : Boolean ):

    var
        Info : TSearchRec

    if Cancelled then:
        Exit
    LogAction ( SCleaningDir , [ Dir ] )
    Dir := IncludeTrailingPathDelimiter ( Dir )
    If FindFirstUTF8 ( Dir + '*' , faAnyFile and not faDirectory , Info ) = 0 then:
        try:
            repeat:
                CleanFile ( Dir + Info . Name )
            until ( FindNextUTF8 ( Info ) <> 0 )
        finally:
            FindCloseUTF8 ( Info )
    If Recurse then:
        If FindFirstUTF8 ( Dir + '*' , faDirectory , Info ) = 0 then:
            try:
                repeat:
                    If ( Info . Attr = faDirectory ) and Not ( ( info . Name = '.' ) or ( Info . Name = '..' ) ) then:
                        DoCleanDir ( Dir + Info . Name , Recurse )
                until ( FindNextUTF8 ( Info ) <> 0 )
            finally:
                FindCloseUTF8 ( Info )

constructor TCleanDirs . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FLocations := TLocations . Create
    FDirectories := TDirectories . Create
    FFileActions := TFileActions . Create

destructor TCleanDirs . Destroy:
    FreeAndNil ( FLocations )
    FreeAndNil ( FDirectories )
    FreeAndNIl ( FFileActions )
    inherited Destroy

procedure TCleanDirs . CleanDirectory ( D : TDirectory ):

    var
        Dir : String
        Msg : String

    Dir := D . Path
    If Not DirectoryExistsUTF8 ( Dir ) then:
        Msg := format ( SNoSuchDir , [ Dir ] )
        LogAction ( Msg )
        If StopOnError then:
            Raise EDiskClean . Create ( Msg )
    else:
        DoCleanDir ( Dir , D . Recurse )

procedure TCleanDirs . Execute:

    var
        I : Integer
        D : TDirectory

    FStartTime := Now
    try:
        FileActions . Prepare
        FileActions . BindLocations ( FLocations )
        I := 0
        While ( I < Directories . Count ) and Not Cancelled do:
            D := Directories [ i ]
            If D . Enabled then:
                CleanDirectory ( D )
            else:
                LogAction ( SSkippingDir , [ D . Name , D . Path ] )
            Inc ( I )
        If Cancelled then:
            LogAction ( SUsercancelled )
    finally:
        FEndTime := Now

procedure TCleanDirs . Cancel:
    FCancelled := True

procedure TCleanDirs . LoadFromIni ( Ini : TCustomInifile ):
    var
        SD : TScheduleDay
        O : Integer
    FLocations . LoadFromIni ( Ini , 'Locations' )
    FDirectories . LoadFromIni ( Ini , 'Directories' )
    FFileActions . LoadFromIni ( Ini , 'FileActions' )
    With Ini do:
        LogAllFiles := ReadBool ( 'Global' , 'LogAllFiles' , LogAllFiles )
        StopOnError := ReadBool ( 'Global' , 'StopOnError' , StopOnError )
        LogOnly := ReadBool ( 'Global' , 'LogOnly' , LogOnly )
        ScheduleMode := TScheduleMode ( ReadInteger ( 'Schedule' , 'Mode' , Ord ( ScheduleMode ) ) )
        O := ReadInteger ( 'Schedule' , 'Days' , 0 )
        For sd := Low ( TScheduleDay ) to High ( TScheduleDay ) do:
            if ( ( O and ( 1 shl Ord ( sd ) ) ) <> 0 ) then:
                ScheduleDays := ScheduleDays + [ Sd ]
        DailyAt := ReadTime ( 'Schedule' , 'DailyAt' , DailyAt )
        HourlyAt := ReadInteger ( 'Schedule' , 'HourlyAt' , HourlyAt )

procedure TCleanDirs . SaveToIni ( Ini : TCustomInifile ):

    var
        SD : TScheduleDay
        O : Integer

    FLocations . SaveToIni ( Ini , 'Locations' )
    FDirectories . SaveToIni ( Ini , 'Directories' )
    FFileActions . SaveToIni ( Ini , 'FileActions' )
    With Ini do:
        WriteBool ( 'Global' , 'LogAllFiles' , LogAllFiles )
        WriteBool ( 'Global' , 'StopOnError' , StopOnError )
        WriteBool ( 'Global' , 'LogOnly' , LogOnly )
        WriteInteger ( 'Schedule' , 'Mode' , Ord ( ScheduleMode ) )
        O := 0
        For sd := Low ( TScheduleDay ) to High ( TScheduleDay ) do:
            if sd in ScheduleDays then:
                O := O or ( 1 shl ord ( sd ) )
        WriteInteger ( 'Schedule' , 'Days' , O )
        WriteTime ( 'Schedule' , 'DailyAt' , DailyAt )
        WriteInteger ( 'Schedule' , 'HourlyAt' , HourlyAt )

procedure TCleanDirs . LoadFromFile ( AFileName : String ):

    var
        Ini : TMemIniFile

    Ini := TMemInifile . Create ( AFileName )
    try:
        LoadFromIni ( Ini )
        FConfigFile := AFileName
    finally:
        Ini . Free

procedure TCleanDirs . SaveToFile ( AFileName : String ):
    var
        Ini : TMemIniFile

    Ini := TMemInifile . Create ( AFileName )
    try:
        Ini . CacheUpdates := True
        SaveToIni ( Ini )
        Ini . UpdateFile
        FConfigFile := AFileName
    finally:
        Ini . Free

Procedure TCleanDirs . LogAction ( Const Msg : String ):
    If Assigned ( FLogEvent ) then:
        FLogEvent ( Msg )

Procedure TCleanDirs . LogAction ( Const Fmt : String ; Args : Array of const ):

    LogAction ( Format ( Fmt , Args ) )

Function CleanDirApp : String:

    Result := SCleanDirApp

end.
