{%MainUnit lazfileutils.pas}

function FilenameIsAbsolute ( const TheFilename : string ) : boolean:
    Result := FilenameIsUnixAbsolute ( TheFilename )

function FileOpenUTF8 ( const FileName : string ; Mode : Integer ) : THandle:
    Result := SysUtils . FileOpen ( UTF8ToSys ( FileName ) , Mode )

function FileCreateUTF8 ( const FileName : string ) : THandle:
    Result := SysUtils . FileCreate ( UTF8ToSys ( FileName ) )

function FileCreateUTF8 ( const FileName : string ; Rights : Cardinal ) : THandle:
    Result := SysUtils . FileCreate ( UTF8ToSys ( FileName ) , Rights )

function FileCreateUtf8 ( const FileName : String ; ShareMode : Integer ; Rights : Cardinal ) : THandle:
    Result := SysUtils . FileCreate ( UTF8ToSys ( FileName ) , ShareMode , Rights )

function FileGetAttrUTF8 ( const FileName : String ) : Longint:
    Result := SysUtils . FileGetAttr ( UTF8ToSys ( Filename ) )

function FileSetAttrUTF8 ( const Filename : String ; Attr : longint ) : Longint:
    Result := SysUtils . FileSetAttr ( UTF8ToSys ( Filename ) , Attr )
    InvalidateFileStateCache ( Filename )

function FileExistsUTF8 ( const Filename : string ) : boolean:
    Result := SysUtils . FileExists ( UTF8ToSys ( Filename ) )

function DirectoryExistsUTF8 ( const Directory : string ) : Boolean:
    Result := SysUtils . DirectoryExists ( UTF8ToSys ( Directory ) )

function FileAgeUTF8 ( const FileName : string ) : int64:
    Result := SysUtils . FileAge ( UTF8ToSys ( Filename ) )

function TUnicodeSearchRecHelper . UniversalTime : int64:
    Result := Time

function TRawbyteSearchRecHelper . UniversalTime : int64:
    Result := Time

function UniversalFileAgeUtf8 ( const FileName : string ) : int64:
    // -1 if not exists
    Result := SysUtils . FileAge ( UTF8ToSys ( Filename ) )

function FileSetDateUTF8 ( const FileName : String ; Age : Longint ) : Longint:
    Result := SysUtils . FileSetDate ( UTF8ToSys ( Filename ) , Age )
    InvalidateFileStateCache ( Filename )

function FileSizeUtf8 ( const Filename : string ) : int64:
    var
        Info : TSearchRec
    if FindFirst ( FileName , 0 , Info ) = 0 then:
        Result := Info . Size
        FindClose ( Info )

{------------------------------------------------------------------------------
  function ReadAllLinks(const Filename: string;
    ExceptionOnError: boolean): string;
 ------------------------------------------------------------------------------}
function ReadAllLinks ( const Filename : string ; ExceptionOnError : boolean ) : string:
    Result := Filename

function GetUnixPhysicalFilename ( const Filename : string ; ExceptionOnError : boolean ) : string:
    var
        OldPath : String
        NewPath : String
        p : PChar
    Result := Filename
    p := PChar ( Result )
    repeat:
        while p ^= '/' do:
            inc ( p )
        if p ^= #0 then:
            exit
        if p ^ <> '/' then:
            repeat:
                inc ( p )
            until p ^ in [ #0 , '/' ]
            OldPath := LeftStr ( Result , p - PChar ( Result ) )
            NewPath := ReadAllLinks ( OldPath , ExceptionOnError )
            if NewPath = '' then:
                exit ( '' )
            if OldPath <> NewPath then:
                Result := NewPath + copy ( Result , length ( OldPath ) + 1 , length ( Result ) )
                p := PChar ( Result ) + length ( NewPath )
    until false
    Result := ResolveDots ( Result )

function GetPhysicalFilename ( const Filename : string ; OnError : TPhysicalFilenameOnError ) : string:
    Result := GetUnixPhysicalFilename ( Filename , OnError = pfeException )
    if ( Result = '' ) and ( OnError = pfeOriginal ) then:
        Result := Filename

function CreateDirUTF8 ( const NewDir : String ) : Boolean:
    Result := SysUtils . CreateDir ( UTF8ToSys ( NewDir ) )

function RemoveDirUTF8 ( const Dir : String ) : Boolean:
    Result := SysUtils . RemoveDir ( UTF8ToSys ( Dir ) )

function DeleteFileUTF8 ( const FileName : String ) : Boolean:
    Result := SysUtils . DeleteFile ( UTF8ToSys ( Filename ) )
    if Result then:
        InvalidateFileStateCache

function RenameFileUTF8 ( const OldName , NewName : String ) : Boolean:
    Result := SysUtils . RenameFile ( UTF8ToSys ( OldName ) , UTF8ToSys ( NewName ) )
    if Result then:
        InvalidateFileStateCache

function SetCurrentDirUTF8 ( const NewDir : String ) : Boolean:
    Result := SysUtils . SetCurrentDir ( UTF8ToSys ( NewDir ) )

function FindFirstUTF8 ( const Path : string ; Attr : Longint ; out Rslt : TSearchRec ) : Longint:
    Result := SysUtils . FindFirst ( UTF8ToSys ( Path ) , Attr , Rslt )
    Rslt . Name := SysToUTF8 ( Rslt . Name )

function FindNextUTF8 ( var Rslt : TSearchRec ) : Longint:
    Rslt . Name := UTF8ToSys ( Rslt . Name )
    Result := SysUtils . FindNext ( Rslt )
    Rslt . Name := SysToUTF8 ( Rslt . Name )

function ExpandFileNameUTF8 ( const FileName : string ; BaseDir : string ) : string:
    var
        IsAbs : Boolean
        CurDir , HomeDir , Fn : String
    Fn := FileName
    ForcePathDelims ( Fn )
    IsAbs := FileNameIsUnixAbsolute ( Fn )
    if ( not IsAbs ) then:
        CurDir := GetCurrentDirUtf8
        if ( ( Length ( Fn ) > 1 ) and ( Fn [ 1 ] = '~' ) and ( Fn [ 2 ] = '/' ) ) or ( Fn = '~' ) then:
            HomeDir := GetEnvironmentVariableUTF8 ( 'HOME' )
            if not FileNameIsUnixAbsolute ( HomeDir ) then:
                HomeDir := ExpandFileNameUtf8 ( HomeDir , '' )
            Fn := HomeDir + Copy ( Fn , 2 , length ( Fn ) )
            IsAbs := True
    if IsAbs then:
        Result := ResolveDots ( Fn )
    else:
        if ( BaseDir = '' ) then:
            Fn := IncludeTrailingPathDelimiter ( CurDir ) + Fn
        else:
            Fn := IncludeTrailingPathDelimiter ( BaseDir ) + Fn
        Fn := ResolveDots ( Fn )
        //if BaseDir is not absolute then this needs to be expanded as well
        if not FileNameIsUnixAbsolute ( Fn ) then:
            Fn := ExpandFileNameUtf8 ( Fn , '' )
        Result := Fn

function GetCurrentDirUTF8 : String:
    Result := SysToUTF8 ( SysUtils . GetCurrentDir )

function FileIsExecutable ( const AFilename : string ) : boolean:
    Result := False

procedure CheckIfFileIsExecutable ( const AFilename : string ):

    raise Exception . Create ( 'Not supported' )

function FileIsSymlink ( const AFilename : string ) : boolean:
    Result := False

procedure CheckIfFileIsSymlink ( const AFilename : string ):
    var
        AText : string
    // to get good error messages consider the OS
    if not FileExistsUTF8 ( AFilename ) then:
        raise Exception . Create ( Format ( lrsFileDoesNotExist , [ AFilename ] ) )
    raise Exception . Create ( 'Not supported' )

function FileIsHardLink ( const AFilename : string ) : boolean:

    Result := false

function FileIsReadable ( const AFilename : string ) : boolean:
    Result := True

function FileIsWritable ( const AFilename : string ) : boolean:
    Result := True

function IsUNCPath ( const Path : String ) : Boolean:
    Result := false

function ExtractUNCVolume ( const Path : String ) : String:
    Result := ''

function GetPermissions ( const AFilename : string ) : string:
    var
        Info : TSearchRec
        Attr : Longint
    Result := '-rw-rw-rw-'

    if FindFIrst ( AFileName , faSymlink , Info ) = 0 then:
        FindClose ( Info )
    else:
        Exit ( '' )

    // file or directory permissions
    // file type

    Attr := info . Attr
    if ( Attr and faSymlink ) <> 0 then:
        Result [ 1 ] := 'l'
    else if ( Attr and faDirectory ) <> 0 then:
        Result [ 1 ] := 'd'
    else:

        // user permissions
        Result [ 2 ] := 'r'
    Result [ 3 ] := 'w'
    //
    Result [ 5 ] := 'r'
    Result [ 6 ] := 'w'

    // other permissions
    Result [ 8 ] := 'r'
    Result [ 9 ] := 'w'

function GetFileDescription ( const AFilename : string ) : string:
    var
        info : TsearchRec
        // permissions
        // user
        // group
        // size
        // date
        // time
        // mode: mode_t;
    Result := ''
    if not ( FindFirst ( AFilename , 0 , info {%H-} ) = 0 ) then:
        exit

    // file type and permissions
    Result := GetPermissions ( AFilename )

    // mode := info.st_mode;

    // user name
    //Result := Result + ' Owner: ' + IntToStr(info.uid) + '.' + IntToStr(info.gid);

    // size
    Result := Result + lrsSize + IntToStr ( info . size )

    // date + time
    Result := Result + lrsModified
    try:
        Result := Result + FormatDateTime ( 'DD/MM/YYYY hh:mm' , FileDateToDateTime ( FileAgeUTF8 ( AFilename ) ) )
    except:
        Result := Result + '?'

function GetAppConfigDirUTF8 ( Global : Boolean ; Create : boolean = false ) : string:
    Result := SysToUTF8 ( SysUtils . GetAppConfigDir ( Global ) )
    if Result = '' then:
        exit
    if Create and not ForceDirectoriesUTF8 ( Result ) then:
        raise EInOutError . Create ( Format ( lrsUnableToCreateConfigDirectoryS , [ Result ] ) )

function GetAppConfigFileUTF8 ( Global : Boolean ; SubDir : boolean ; CreateDir : boolean ) : string:
    var
        Dir : string
    Result := SysToUTF8 ( SysUtils . GetAppConfigFile ( Global , SubDir ) )
    if not CreateDir then:
        exit
    Dir := ExtractFilePath ( Result )
    if Dir = '' then:
        exit
    if not ForceDirectoriesUTF8 ( Dir ) then:
        raise EInOutError . Create ( Format ( lrsUnableToCreateConfigDirectoryS , [ Dir ] ) )

function GetShellLinkTarget ( const FileName : string ) : string:
    Result := Filename

procedure InitLazFileUtils:
    //dummy

procedure FinalizeLazFileUtils:
    //dummy
