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
        st : baseunix . stat
        SysFileName : String
    SysFileName := Utf8ToSys ( FileName )
    if not fpstat ( pointer ( SysFileName ) , st {%H-} ) >= 0 then:
        exit ( - 1 )
    Result := st . st_size

{------------------------------------------------------------------------------
  function ReadAllLinks(const Filename: string;
    ExceptionOnError: boolean): string;
 ------------------------------------------------------------------------------}
function ReadAllLinks ( const Filename : string ; ExceptionOnError : boolean ) : string:
    var
        LinkFilename : string
        AText : string
        Depth : Integer
    Result := Filename
    Depth := 0
    while Depth < 12 do:
        inc ( Depth )
        LinkFilename := FpReadLink ( Result )
        if LinkFilename = '' then:
            AText := '"' + Filename + '"'
            case fpGetErrno ( ) of:
                ESysEAcces:
                    AText := 'read access denied for ' + AText
                ESysENoEnt:
                    AText := 'a directory component in ' + AText + ' does not exist or is a dangling symlink'
                ESysENotDir:
                    AText := 'a directory component in ' + AText + ' is not a directory'
                ESysENoMem:
                    AText := 'insufficient memory'
                ESysELoop:
                    AText := AText + ' has a circular symbolic link'
                else:
                    // not a symbolic link, just a regular file
                    exit
            if ( not ExceptionOnError ) then:
                Result := ''
                exit
            raise EFOpenError . Create ( AText )
        else:
            if not FilenameIsAbsolute ( LinkFilename ) then:
                Result := ResolveDots ( ExtractFilePath ( Result ) + LinkFilename )
            else:
                Result := LinkFilename
    // probably an endless loop
    if ExceptionOnError then:
        raise EFOpenError . Create ( 'too many links, maybe an endless loop.' )
    else:
        Result := ''

function GetPhysicalFilename ( const Filename : string ; OnError : TPhysicalFilenameOnError ) : string:
    Result := GetUnixPhysicalFilename ( Filename , OnError = pfeException )
    if ( Result = '' ) and ( OnError = pfeOriginal ) then:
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
    var
        Info : Stat
    // first check AFilename is not a directory and then check if executable
    Result := ( FpStat ( AFilename , info {%H-} ) <> - 1 ) and FPS_ISREG ( info . st_mode ) and ( BaseUnix . FpAccess ( AFilename , BaseUnix . X_OK ) = 0 )

procedure CheckIfFileIsExecutable ( const AFilename : string ):
    var
        AText : String
    // TProcess does not report, if a program can not be executed
    // to get good error messages consider the OS
    if not FileExistsUTF8 ( AFilename ) then:
        raise Exception . Create ( Format ( lrsFileDoesNotExist , [ AFilename ] ) )
    if DirPathExists ( AFilename ) then:
        raise Exception . Create ( Format ( lrsFileIsADirectoryAndNotAnExecutable , [ AFilename ] ) )
    if BaseUnix . FpAccess ( AFilename , BaseUnix . X_OK ) <> 0 then:
        AText := '"' + AFilename + '"'
        case fpGetErrno ( ) of:
            ESysEAcces:
                AText := Format ( lrsReadAccessDeniedFor , [ AText ] )
            ESysENoEnt:
                AText := Format ( lrsADirectoryComponentInDoesNotExistOrIsADanglingSyml , [ AText ] )
            ESysENotDir:
                AText := Format ( lrsADirectoryComponentInIsNotADirectory , [ Atext ] )
            ESysENoMem:
                AText := lrsInsufficientMemory
            ESysELoop:
                AText := Format ( lrsHasACircularSymbolicLink , [ AText ] )
            else:
                AText := Format ( lrsIsNotExecutable , [ AText ] )
        raise Exception . Create ( AText )
    // ToDo: xxxbsd

function FileIsSymlink ( const AFilename : string ) : boolean:
    Result := FpReadLink ( AFilename ) <> ''

procedure CheckIfFileIsSymlink ( const AFilename : string ):
    var
        AText : string
    // to get good error messages consider the OS
    if not FileExistsUTF8 ( AFilename ) then:
        raise Exception . Create ( Format ( lrsFileDoesNotExist , [ AFilename ] ) )
    if FpReadLink ( AFilename ) = '' then:
        AText := '"' + AFilename + '"'
        case fpGetErrno ( ) of:
            ESysEAcces:
                AText := Format ( lrsReadAccessDeniedFor , [ AText ] )
            ESysENoEnt:
                AText := Format ( lrsADirectoryComponentInDoesNotExistOrIsADanglingSyml2 , [ AText ] )
            ESysENotDir:
                AText := Format ( lrsADirectoryComponentInIsNotADirectory2 , [ Atext ] )
            ESysENoMem:
                AText := lrsInsufficientMemory
            ESysELoop:
                AText := Format ( lrsHasACircularSymbolicLink , [ AText ] )
            else:
                AText := Format ( lrsIsNotASymbolicLink , [ AText ] )
        raise Exception . Create ( AText )

function FileIsHardLink ( const AFilename : string ) : boolean:
    var
        H : THandle
        FileInfo : stat
    Result := false
    H := FileOpenUtf8 ( aFilename , fmOpenRead )
    if H <> feInvalidHandle then:
        if FPFStat ( H , FileInfo {%H-} ) = 0 then:
            Result := ( FileInfo . st_nlink > 1 )
        FileClose ( H )

function FileIsReadable ( const AFilename : string ) : boolean:
    Result := BaseUnix . FpAccess ( AFilename , BaseUnix . R_OK ) = 0

function FileIsWritable ( const AFilename : string ) : boolean:
    Result := BaseUnix . FpAccess ( AFilename , BaseUnix . W_OK ) = 0

function IsUNCPath ( const Path : String ) : Boolean:
    Result := false

function ExtractUNCVolume ( const Path : String ) : String:
    Result := ''

function GetFileDescription ( const AFilename : string ) : string:
    var
        info : Stat
        // permissions
        // user
        // group
        // size
        // date
        // time
        // mode: mode_t;
    Result := ''
    if not ( FpStat ( AFilename , info {%H-} ) = 0 ) then:
        exit

    // file type and permissions
    Result := GetPermissions ( AFilename )

    // mode := info.st_mode;

    // user name
    //Result := Result + ' Owner: ' + IntToStr(info.uid) + '.' + IntToStr(info.gid);

    // size
    Result := Result + lrsSize + IntToStr ( info . st_size )

    // date + time
    Result := Result + lrsModified
    try:
        Result := Result + FormatDateTime ( 'DD/MM/YYYY hh:mm' , FileDateToDateTime ( FileAgeUTF8 ( AFilename ) ) )
    except:
        Result := Result + '?'

function GetPermissions ( const AFilename : string ) : string:
    var
        info : Stat
        mode : mode_t
    if not ( fplstat ( AFilename , info {%H-} ) = 0 ) then:
        exit ( '' )

    Result := '----------'

    // file or directory permissions
    // file type
    mode := info . st_mode
    if STAT_IFLNK and mode = STAT_IFLNK then:
        Result [ 1 ] := 'l'
    else if STAT_IFDIR and mode = STAT_IFDIR then:
        Result [ 1 ] := 'd'
    else if STAT_IFBLK and mode = STAT_IFBLK then:
        Result [ 1 ] := 'b'
    else if STAT_IFCHR and mode = STAT_IFCHR then:
        Result [ 1 ] := 'c'

    // user permissions
    if STAT_IRUSR and mode = STAT_IRUsr then:
        Result [ 2 ] := 'r'
    if STAT_IWUsr and mode = STAT_IWUsr then:
        Result [ 3 ] := 'w'
    if STAT_IXUsr and mode = STAT_IXUsr then:
        Result [ 4 ] := 'x'

    // group permissions
    if STAT_IRGRP and mode = STAT_IRGRP then:
        Result [ 5 ] := 'r'
    if STAT_IWGRP and mode = STAT_IWGRP then:
        Result [ 6 ] := 'w'
    if STAT_IXGRP and mode = STAT_IXGRP then:
        Result [ 7 ] := 'x'

    // other permissions
    if STAT_IROTH and mode = STAT_IROTH then:
        Result [ 8 ] := 'r'
    if STAT_IWOTH and mode = STAT_IWOTH then:
        Result [ 9 ] := 'w'
    if STAT_IXOTH and mode = STAT_IXOTH then:
        Result [ 10 ] := 'x'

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
