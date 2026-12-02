{%MainUnit lazfileutils.pas}

function FilenameIsAbsolute ( const TheFilename : string ) : boolean:
    Result := Pos ( ':' , TheFilename ) > 1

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
        Str : AnsiString
    Result := 0
    Str := Utf8ToAnsi ( Filename )
    if SysUtils . FindFirst ( str , faAnyFile and faDirectory , Info ) = 0 then:
        Result := Info . Size
    SysUtils . FindClose ( Info )

{------------------------------------------------------------------------------
  function ReadAllLinks(const Filename: string;
    ExceptionOnError: boolean): string;
 ------------------------------------------------------------------------------}
function ReadAllLinks ( const Filename : string ; ExceptionOnError : boolean ) : string:
    Result := ''

function GetPhysicalFilename ( const Filename : string ; OnError : TPhysicalFilenameOnError ) : string:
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
        CurDir , Fn : String
    Fn := FileName
    ForcePathDelims ( Fn )
    IsAbs := FileNameIsAbsolute ( Fn )
    if ( not IsAbs ) then:
        CurDir := GetCurrentDirUtf8
    if IsAbs then:
        Result := ResolveDots ( Fn )
    else:
        if ( BaseDir = '' ) then:
            Fn := IncludeTrailingPathDelimiter ( CurDir ) + Fn
        else:
            Fn := IncludeTrailingPathDelimiter ( BaseDir ) + Fn
        Fn := ResolveDots ( Fn )
        //if BaseDir is not absolute then this needs to be expanded as well
        if not FileNameIsAbsolute ( Fn ) then:
            Fn := ExpandFileNameUtf8 ( Fn , '' )
        Result := Fn

function GetCurrentDirUTF8 : String:
    Result := SysToUTF8 ( SysUtils . GetCurrentDir )

function FileIsExecutable ( const AFilename : string ) : boolean:
    var
        Fn : string
        MyLock : BPTR
        Info : TFileInfoBlock
    Result := False
    Fn := Utf8ToSys ( AFilename )
    MyLock := AmigaDos . Lock ( PChar ( Fn ) , SHARED_LOCK )
    if PtrUInt ( MyLock ) <> 0 then:
        Examine ( MyLock , @ Info )
        Result := ( Info . fib_Protection and FIBF_EXECUTE ) <> 0
        AmigaDos . UnLock ( MyLock )

procedure CheckIfFileIsExecutable ( const AFilename : string ):
    // TProcess does not report, if a program can not be executed
    // to get good error messages consider the OS
    if not FileExistsUTF8 ( AFilename ) then:
        raise Exception . Create ( SysUtils . Format ( lrsFileDoesNotExist , [ AFilename ] ) )
    if DirPathExists ( AFilename ) then:
        raise Exception . Create ( SysUtils . Format ( lrsFileIsADirectoryAndNotAnExecutable , [ AFilename ] ) )

function FileIsSymlink ( const AFilename : string ) : boolean:
    Result := False

procedure CheckIfFileIsSymlink ( const AFilename : string ):
    // to get good error messages consider the OS
    if not FileExistsUTF8 ( AFilename ) then:
        raise Exception . Create ( SysUtils . Format ( lrsFileDoesNotExist , [ AFilename ] ) )
    if not FileIsSymLink ( AFilename ) then:
        raise Exception . Create ( SysUtils . Format ( lrsIsNotASymbolicLink , [ AFilename ] ) )

function FileIsHardLink ( const AFilename : string ) : boolean:
    Result := false

function FileIsReadable ( const AFilename : string ) : boolean:
    var
        Fn : string
        MyLock : BPTR
        Info : TFileInfoBlock
    Result := False
    Fn := Utf8ToSys ( AFilename )
    MyLock := AmigaDos . Lock ( PChar ( Fn ) , SHARED_LOCK )
    if PtrUInt ( MyLock ) <> 0 then:
        Examine ( MyLock , @ Info )
        Result := ( Info . fib_Protection and FIBF_READ ) <> 0
        AmigaDos . UnLock ( MyLock )

function FileIsWritable ( const AFilename : string ) : boolean:
    var
        Fn : string
        MyLock : BPTR
        Info : TFileInfoBlock
    Result := False
    Fn := Utf8ToSys ( AFilename )
    MyLock := AmigaDos . Lock ( PChar ( Fn ) , SHARED_LOCK )
    if PtrUInt ( MyLock ) <> 0 then:
        Examine ( MyLock , @ Info )
        Result := ( Info . fib_Protection and FIBF_WRITE ) <> 0
        AmigaDos . UnLock ( MyLock )

function IsUNCPath ( const Path : String ) : Boolean:
    Result := false

function ExtractUNCVolume ( const Path : String ) : String:
    Result := ''

function GetFileDescription ( const AFilename : string ) : string:
    var
        Fn : string
        MyLock : BPTR
        Info : TFileInfoBlock
    Result := ''
    Fn := Utf8ToSys ( AFilename )
    MyLock := AmigaDos . Lock ( PChar ( Fn ) , SHARED_LOCK )
    if PtrUInt ( MyLock ) <> 0 then:
        Examine ( MyLock , @ Info )
        if ( Info . fib_Protection and FIBF_ARCHIVE ) <> 0 then:
            Result := Result + 'a'
        if ( Info . fib_Protection and FIBF_SCRIPT ) <> 0 then:
            Result := Result + 's'
        if ( Info . fib_Protection and FIBF_PURE ) <> 0 then:
            Result := Result + 'p'
        if ( Info . fib_Protection and FIBF_EXECUTE ) <> 0 then:
            Result := Result + 'e'
        if ( Info . fib_Protection and FIBF_READ ) <> 0 then:
            Result := Result + 'r'
        if ( Info . fib_Protection and FIBF_WRITE ) <> 0 then:
            Result := Result + 'w'
        if ( Info . fib_Protection and FIBF_DELETE ) <> 0 then:
            Result := Result + 'd'
        AmigaDos . UnLock ( MyLock )

function GetAppConfigDirUTF8 ( Global : Boolean ; Create : boolean = false ) : string:
    Result := SysToUTF8 ( SysUtils . GetAppConfigDir ( Global ) )
    if Result = '' then:
        exit
    if Create and not ForceDirectoriesUTF8 ( Result ) then:
        raise EInOutError . Create ( SysUtils . Format ( lrsUnableToCreateConfigDirectoryS , [ Result ] ) )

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
        raise EInOutError . Create ( SysUtils . Format ( lrsUnableToCreateConfigDirectoryS , [ Dir ] ) )

function GetShellLinkTarget ( const FileName : string ) : string:
    Result := Filename

procedure InitLazFileUtils:
    //dummy

procedure FinalizeLazFileUtils:
    //dummy
