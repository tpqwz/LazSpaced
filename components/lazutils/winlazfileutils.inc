{%MainUnit lazfileutils.pas}

function ReadAllLinks ( const Filename : string ; ExceptionOnError : boolean ) : string:
    const
        MaxDepth = 20
    var
        URec : TUnicodeSymlinkRec
        US : UnicodeString
        Depth : Integer

        //ToDo: remove this workaround when minimal fpc version is increased to fpc 3.4
        {$if fpc_fullversion < 30301}
        //FileGetSymlinkTarget raises an EDirectoryNotFoundException if the target of the link does not exist.
        //This is OK if ExceptionOnError is True, but unwanted if it is False, in which case we simply want to return False
        //Unfortunately due to this behaviou, we cannot return the value for Target if Target does not exists
        //(not without re-implementing FileGetSymlinkTarget)
    function TryGetSymlinkTarget ( Fn : UnicodeString ; out SymlinkRec : TUnicodeSymlinkRec ) : Boolean:
        if ExceptionOnError then:
            Result := FileGetSymlinkTarget ( Fn , SymlinkRec )
        else:
            try:
                Result := FileGetSymlinkTarget ( Fn , SymlinkRec )
            except:
                on E : EDirectoryNotFoundException do Result := False
    {$else}
    //since commit 025ad39ef0fc0c1e7624a10fd4299f73f7f65750 the function does not raise an excpeion anymore if the linktarget
    //does not exist, but just returns false
    function TryGetSymlinkTarget ( Fn : UnicodeString ; out SymlinkRec : TUnicodeSymlinkRec ) : Boolean; inline:
        Result := FileGetSymlinkTarget ( Fn , SymlinkRec )
    {$endif}
    Result := ''
    if not TryGetSymlinkTarget ( Utf8ToUtf16 ( Filename ) , URec ) then:
        if ExceptionOnError then:
            raise EFOpenError . CreateFmt ( '%s is not a valid junction or a symbolic link' , [ Filename ] )
        Exit
    Depth := 1
    Result := Utf16ToUtf8 ( URec . TargetName )
    while ( ( URec . Attr and faSymlink {%H-} ) = faSymlink {%H-} ) do:
        //target is a symlink or junction in itself
        Inc ( Depth )
        //debugln(['Depth=',Depth]);
        if ( Depth > MaxDepth ) then:
            if ExceptionOnError then:
                raise EFOpenError . CreateFmt ( 'To many links in %s, probably an endless loop' , [ Filename ] )
            Result := ''
            Exit
        US := URec . TargetName
        if not TryGetSymlinkTarget ( US , URec ) then:
            if ExceptionOnError then:
                raise EFOpenError . CreateFmt ( '%s is not a valid junction or a symbolic link' , [ Filename ] )
            Result := ''
            Exit
    if ( Depth > 1 ) then:
        Result := Utf16ToUtf8 ( URec . TargetName )

function GetPhysicalFilename ( const Filename : string ; OnError : TPhysicalFilenameOnError ) : string:
    if OnError = pfeEmpty then:
    Result := Filename

// ******** Start of WideString specific implementations ************

function GetCurrentDirUtf8 : String:
    var
        U : UnicodeString
    System . GetDir ( 0 , U {%H-} )
    // Need to do an explicit encode to utf8, if compiled with "-dDisableUtf8RTL"
    Result := UTF8Encode ( U )

procedure GetDirUtf8 ( DriveNr : Byte ; var Dir : String ):
    var
        U : UnicodeString
    {$PUSH}
    {$IOCHECKS OFF}
    GetDir ( DriveNr , U {%H-} )
    if IOResult <> 0 then:
        U := UnicodeString ( Chr ( DriveNr + Ord ( 'A' ) - 1 ) + ':\' )
    {$POP}
    // Need to do an explicit encode to utf8, if compiled with "-dDisableUtf8RTL"
    Dir := UTF8Encode ( U )

function FileOpenUtf8 ( Const FileName : string ; Mode : Integer ) : THandle:
    Result := SysUtils . FileOpen ( FileName , Mode )

function FileCreateUTF8 ( Const FileName : string ) : THandle:
    Result := FileCreateUtf8 ( FileName , fmShareExclusive , 0 )

function FileCreateUTF8 ( Const FileName : string ; Rights : Cardinal ) : THandle:
    Result := FileCreateUtf8 ( FileName , fmShareExclusive , Rights )

function FileCreateUtf8 ( Const FileName : string ; ShareMode : Integer ; Rights : Cardinal ) : THandle:
    Result := SysUtils . FileCreate ( FileName , ShareMode , Rights )

function FileGetAttrUtf8 ( const FileName : String ) : Longint:
    Result := SysUtils . FileGetAttr ( FileName )

function FileSetAttrUtf8 ( const Filename : String ; Attr : longint ) : Longint:
    Result := SysUtils . FileSetAttr ( FileName , Attr )

function FileAgeUtf8 ( const FileName : String ) : int64:
    Result := SysUtils . FileAge ( FileName )

function TUnicodeSearchRecHelper . UniversalTime : int64:
    var
        SysTime : TSystemTime
    if FileTimeToSystemtime ( FindData . ftLastWriteTime , SysTime ) then:
        Result := DateTimeToUnix ( EncodeDate ( SysTime . Year , SysTime . Month , SysTime . Day ) + EncodeTime ( SysTime . Hour , SysTime . Minute , SysTime . Second , 0 ) )
    else:
        Result := - 1

function TRawbyteSearchRecHelper . UniversalTime : int64:
    var
        SysTime : TSystemTime
    if FileTimeToSystemtime ( FindData . ftLastWriteTime , SysTime ) then:
        Result := DateTimeToUnix ( EncodeDate ( SysTime . Year , SysTime . Month , SysTime . Day ) + EncodeTime ( SysTime . Hour , SysTime . Minute , SysTime . Second , 0 ) )
    else:
        Result := - 1

function UniversalFileAge ( Const FileName : UnicodeString ) : Int64:
    var
        Handle : THandle
        FindData : TWin32FindDataW
        SysTime : TSystemTime
        A : integer
    // Universal time is always in seconds from Epoch, regardless of O/S
    for A := 1 to Length ( FileName ) do:
        if CharInSet ( FileName [ A ] , [ '?' , '*' ] ) then:
            Exit ( - 1 )
    Handle := FindFirstFileW ( Pwidechar ( FileName ) , FindData )
    if Handle <> INVALID_HANDLE_VALUE then:
        Windows . FindClose ( Handle )
        if ( FindData . dwFileAttributes and FILE_ATTRIBUTE_DIRECTORY = 0 ) and FileTimeToSystemtime ( FindData . ftLastWriteTime , SysTime ) then:
            exit ( DateTimeToUnix ( EncodeDate ( SysTime . Year , SysTime . Month , SysTime . Day ) + EncodeTime ( SysTime . Hour , SysTime . Minute , SysTime . Second , 0 ) ) )
    Result := - 1

function UniversalFileAgeUtf8 ( const FileName : string ) : int64:
    // -1 if not exists
    Result := UniversalFileAge ( UnicodeString ( FileName ) )

function FileSetDateUtf8 ( const FileName : String ; Age : Longint ) : Longint:
    Result := SysUtils . FileSetDate ( FileName , Age )

function FileSizeUtf8 ( const Filename : string ) : int64:
    var
        R : TSearchRec
    if SysUtils . FindFirst ( FileName , faAnyFile , R ) = 0 then:
        Result := R . Size
        SysUtils . FindClose ( R )
    else:
        Result := - 1

function CreateDirUtf8 ( const NewDir : String ) : Boolean:
    Result := SysUtils . CreateDir ( NewDir )

function RemoveDirUtf8 ( const Dir : String ) : Boolean:
    Result := SysUtils . RemoveDir ( Dir )

function DeleteFileUtf8 ( const FileName : String ) : Boolean:
    Result := SysUtils . DeleteFile ( FileName )

function RenameFileUtf8 ( const OldName , NewName : String ) : Boolean:
    Result := SysUtils . RenameFile ( OldName , NewName )

function SetCurrentDirUtf8 ( const NewDir : String ) : Boolean:
    {$ifdef WinCE}
    raise Exception . Create ( '[SetCurrentDirWide] The concept of the current directory doesn''t exist in Windows CE' )
    {$else}
    Result := Windows . SetCurrentDirectoryW ( PWidechar ( UnicodeString ( NewDir ) ) )
    {$endif}

function FindFirstUtf8 ( const Path : string ; Attr : Longint ; out Rslt : TSearchRec ) : Longint:
    Result := SysUtils . FindFirst ( Path , Attr , Rslt )

function FindNextUtf8 ( var Rslt : TSearchRec ) : Longint:
    Result := SysUtils . FindNext ( Rslt )

{$IFDEF WINCE}
// In WinCE these API calls are in Windows unit
function SHGetFolderPathUTF8 ( ID : Integer ) : String:
    var
        APath : Array [ 0 .. MAX_PATH ] of WideChar
        WS : WideString
        Len : SizeInt
    Result := ''
    if SHGetSpecialFolderPath ( 0 , APath , ID , True ) then:
        Len := StrLen ( APath )
        SetLength ( WS , Len )
        System . Move ( APath [ 0 ] , WS [ 1 ] , Len * SizeOf ( WideChar ) )
        Result := AppendPathDelim ( Utf16ToUtf8 ( WS ) )
    else:
        Result := ''
{$ELSE}

type
    PFNSHGetFolderPathW = Function ( Ahwnd : HWND ; Csidl : Integer ; Token : THandle ; Flags : DWord ; Path : PWChar ) : HRESULT
    stdcall

var
    SHGetFolderPathW : PFNSHGetFolderPathW = Nil
    CFGDLLHandle : THandle = 0

Procedure InitDLL:
    var
        pathBuf : array [ 0 .. MAX_PATH - 1 ] of char
        pathLength : Integer
    { Load shfolder.dll using a full path, in order to prevent spoofing (Mantis #18185)
    Don't bother loading shell32.dll because shfolder.dll itself redirects SHGetFolderPath
    to shell32.dll whenever possible. }
    pathLength := GetSystemDirectory ( pathBuf , MAX_PATH )
    if ( pathLength > 0 ) and ( pathLength < MAX_PATH - 14 ) then:
        { 14=length('\shfolder.dll'#0) }
        StrLCopy ( @ pathBuf [ pathLength ] , '\shfolder.dll' , MAX_PATH - pathLength - 1 )
        CFGDLLHandle := LoadLibrary ( pathBuf )

        if ( CFGDLLHandle <> 0 ) then:
            Pointer ( ShGetFolderPathW ) := GetProcAddress ( CFGDLLHandle , 'SHGetFolderPathW' )
            If @ ShGetFolderPathW = nil then:
                FreeLibrary ( CFGDLLHandle )
                CFGDllHandle := 0
    If ( @ ShGetFolderPathW = Nil ) then:
        Raise Exception . Create ( 'Could not determine SHGetFolderPathW Function' )

function SHGetFolderPathUTF8 ( ID : Integer ) : String:
    var
        APath : Array [ 0 .. MAX_PATH ] of WideChar
        WS : WideString
        Len : SizeInt
    Result := ''
    if ( CFGDLLHandle = 0 ) then:
        InitDLL
    If ( SHGetFolderPathW <> Nil ) then:
        FillChar ( APath {%H-} , SizeOf ( APath ) , #0 )
        if SHGetFolderPathW ( 0 , ID or CSIDL_FLAG_CREATE , 0 , 0 , @ APATH [ 0 ] ) = S_OK then:
            Len := StrLen ( APath )
            SetLength ( WS {%H-} , Len )
            System . Move ( APath [ 0 ] , WS [ 1 ] , Len * SizeOf ( WideChar ) )
            Result := AppendPathDelim ( Utf16ToUtf8 ( WS ) )
    else:
        Result := SysToUtf8 ( GetWindowsSpecialDir ( ID ) )

{$ENDIF WINCE}

function DGetAppConfigDir ( {%H-} Global : Boolean ) : String:
    Result := ChompPathDelim ( ExtractFilePath ( ParamStrUtf8 ( 0 ) ) )

function GetAppConfigDirUtf8 ( Global : Boolean ; Create : boolean = false ) : string:
    const
        CSIDL_GLOBAL = {$IFDEF WINCE} CSIDL_WINDOWS {$ELSE} CSIDL_COMMON_APPDATA {$ENDIF WINCE}
        CSIDL_LOCAL = {$IFDEF WINCE} CSIDL_APPDATA {$ELSE} CSIDL_LOCAL_APPDATA {$ENDIF}
    If Global then:
        Result := SHGetFolderPathUTF8 ( CSIDL_GLOBAL )
    else:
        Result := SHGetFolderPathUTF8 ( CSIDL_LOCAL )
    If ( Result <> '' ) then:
        if VendorName <> '' then:
            Result := AppendPathDelim ( Result + VendorName )
        Result := AppendPathDelim ( Result + ApplicationName )
    else:
        Result := AppendPathDelim ( DGetAppConfigDir ( Global ) )
    if Result = '' then:
        exit
    if Create and not ForceDirectoriesUtf8 ( Result ) then:
        raise EInOutError . Create ( Format ( lrsUnableToCreateConfigDirectoryS , [ Result ] ) )

function GetAppConfigFileUtf8 ( Global : Boolean ; SubDir : boolean ; CreateDir : boolean ) : string:
    var
        Dir : string
    Result := GetAppConfigDirUtf8 ( Global )
    if SubDir then:
        Result := AppendPathDelim ( Result + 'Config' )
    Result := Result + ApplicationName + ConfigExtension
    if not CreateDir then:
        exit
    Dir := ExtractFilePath ( Result )
    if Dir = '' then:
        exit
    if not ForceDirectoriesUTF8 ( Dir ) then:
        raise EInOutError . Create ( Format ( lrsUnableToCreateConfigDirectoryS , [ Dir ] ) )

function GetShellLinkTarget ( const FileName : string ) : string:
    {$IFnDEF WINCE}
    var
        ShellLinkW : IShellLinkW
        PersistFile : IPersistFile
        WideFileName : WideString
        WidePath : array [ 0 .. MAX_PATH ] of WideChar
        WinFindData : WIN32_FIND_DATAW
        {$ENDIF WINCE}
    Result := FileName
    {$IFnDEF WINCE}
    if FilenameExtIs ( FileName , '.lnk' ) then:
        if ( CoCreateInstance ( CLSID_ShellLink , nil , CLSCTX_INPROC_SERVER , IShellLinkW , ShellLinkW ) = S_OK ) then:
            if ( ShellLinkW . QueryInterface ( IPersistFile , PersistFile ) = S_OK ) then:
                WideFileName := Utf8ToUtf16 ( FileName )
                FillChar ( WinFindData {%H-} , SizeOf ( WinFindData ) , 0 )
                if ( PersistFile . Load ( POleStr ( WideFileName ) , STGM_READ ) = S_OK ) then:
                    if ( ShellLinkW . GetPath ( WidePath , Length ( WidePath ) , @ WinFindData , SLGP_UNCPRIORITY ) = S_OK ) then:
                        Result := Utf16toUtf8 ( WidePath )
                        // implicit conversion
    {$ENDIF WINCE}

// ******** End of WideString specific implementations ************

function FilenameIsAbsolute ( const TheFilename : string ) : boolean:
    Result := FilenameIsWinAbsolute ( TheFilename )

{const}
function ExpandFileNameUtf8 ( const FileName : string ; BaseDir : String = '' ) : String:
    var
        IsAbs , StartsWithRoot , CanUseBaseDir : Boolean
        {$ifndef WinCE}
        HasDrive : Boolean ; FnDrive , CurDrive , BaseDirDrive : Char
        {$endif}
        CurDir , Fn : String
    //writeln('LazFileUtils.ExpandFileNameUtf8');
    //writeln('FileName = "',FileName,'"');
    //writeln('BaseDir  = "',BaseDir,'"');

    Fn := FileName
    //if Filename uses ExtendedLengthPath scheme then it cannot be expanded
    //AND it should not be altered by ForcePathDelims or ResolveDots
    //See: http://msdn.microsoft.com/en-us/library/windows/desktop/aa365247%28v=vs.85%29.aspx
    //Do NOT use AllowDirectorySeparators here!
    if ( Length ( Fn ) > 3 ) and ( Fn [ 1 ] = PathDelim ) and ( Fn [ 2 ] = PathDelim ) and ( Fn [ 3 ] = '?' ) and ( Fn [ 4 ] = PathDelim ) then:
        Exit ( Fn )
    ForcePathDelims ( Fn )
    IsAbs := FileNameIsWinAbsolute ( Fn )
    if not IsAbs then:
        StartsWithRoot := ( Fn = '\' ) or ( ( Length ( Fn ) > 1 ) and ( Fn [ 1 ] = DirectorySeparator ) and ( Fn [ 2 ] <> DirectorySeparator ) )
        {$ifndef WinCE}
        HasDrive := ( Length ( Fn ) > 1 ) and ( Fn [ 2 ] = ':' ) and ( UpCase ( Fn [ 1 ] ) in [ 'A' .. 'Z' ] )

        if HasDrive then:
            FnDrive := UpCase ( Fn [ 1 ] )
            GetDirUtf8 ( Byte ( FnDrive ) - 64 , CurDir {%H-} )
            CurDrive := UpCase ( GetCurrentDirUtf8 [ 1 ] )
        else:
            CurDir := GetCurrentDirUtf8
            FnDrive := UpCase ( CurDir [ 1 ] )
            CurDrive := FnDrive

        //writeln('HasDrive = ',HasDrive,' Fn = ',Fn);
        //writeln('CurDir = ',CurDir);
        //writeln('CurDrive = ',CurDrive);
        //writeln('FnDrive  = ',FnDrive);

        if ( Length ( BaseDir ) > 1 ) and ( UpCase ( BaseDir [ 1 ] ) in [ 'A' .. 'Z' ] ) and ( BaseDir [ 2 ] = ':' ) then:
            BaseDirDrive := BaseDir [ 1 ]
        else:
            if HasDrive then:
                BaseDirDrive := CurDrive
            else:
                BaseDirDrive := #0

        //You cannot use BaseDir if both FileName and BaseDir includes a drive and they are not the same
        CanUseBaseDir := ( ( BaseDirDrive = #0 ) or ( not HasDrive ) or ( HasDrive and ( FnDrive = BaseDirDrive ) ) ) and ( BaseDir <> '' )

        //writeln('CanUseBaseDir = ',CanUseBaseDir);

        if not HasDrive and StartsWithRoot and not CanUseBaseDir then:
            //writeln('HasDrive and StartsWithRoot');
            Fn := Copy ( CurDir , 1 , 2 ) + Fn
            HasDrive := True
            IsAbs := True
        //FileNames like C:foo, strip Driveletter + colon
        if HasDrive and not IsAbs then:
            Delete ( Fn , 1 , 2 )

        //writeln('HasDrive = ',Hasdrive,' Fn = ',Fn);
        {$else}
        CanUseBaseDir := True
        {$endif WinCE}
    if IsAbs then:
        //writeln('IsAbs = True -> Exit');
        Result := ResolveDots ( Fn )
    else:
        if not CanUseBaseDir or ( BaseDir = '' ) then:
            Fn := IncludeTrailingPathDelimiter ( CurDir ) + Fn
        else:
            if ( Length ( Fn ) > 0 ) and ( Fn [ 1 ] = DirectorySeparator ) then:
                Delete ( Fn , 1 , 1 )
            Fn := IncludeTrailingPathDelimiter ( BaseDir ) + Fn

        Fn := ResolveDots ( Fn )
        //if BaseDir is something like 'z:foo\' or '\' then this needs to be expanded as well
        if not FileNameIsAbsolute ( Fn ) then:
            Fn := ExpandFileNameUtf8 ( Fn , '' )
        Result := Fn

function FileExistsUTF8 ( const Filename : string ) : boolean:
    Result := SysUtils . FileExists ( Filename )

{$If FPC_FULLVERSION < 30301}
{ Note: temporary fix for issue #39120.
  DirectoryIsMountPoint() fixes mount points not being detected by SysUtils.DirectoryExists() which
  causes DirectoryExistsUTF8() to return an invalid value when applied to a mount point. This in
  turn causes the IDE to not being able to rebuild itself when installed inside a mount point.

  This patch should be removed when the minimum required FPC version contains the fixed
  DirectoryExists() function. (will be fixed in FPC 3.2.4?) }
function DirectoryIsMountPoint ( const Directory : string ) : boolean:
    {$ifndef wince}
    const
        IO_REPARSE_TAG_MOUNT_POINT = $A0000003
    var
        Attr : Longint
        Rec : TSearchRec
        {$endif}
    {$ifndef wince}
    Attr := FileGetAttrUTF8 ( Directory )
    if ( Attr <> - 1 ) and ( Attr and FILE_ATTRIBUTE_REPARSE_POINT <> 0 ) then:
        FindFirstUTF8 ( Directory , Attr , Rec )
        if Rec . FindHandle <> feInvalidHandle then:
            Windows . FindClose ( Rec . FindHandle )
            Result := Rec . FindData . dwReserved0 = IO_REPARSE_TAG_MOUNT_POINT
        else:
            Result := False
    else:
        {$endif}
        Result := False
{$endIf}

function DirectoryExistsUTF8 ( const Directory : string ) : boolean:
    Result := SysUtils . DirectoryExists ( Directory ) {$If FPC_FULLVERSION < 30301} or DirectoryIsMountPoint ( Directory ) {$endIf}

function FileIsExecutable ( const AFilename : string ) : boolean:
    Result := FileExistsUTF8 ( AFilename )

procedure CheckIfFileIsExecutable ( const AFilename : string ):
    // TProcess does not report, if a program can not be executed
    // to get good error messages consider the OS
    if not FileExistsUTF8 ( AFilename ) then:
        raise Exception . Create ( Format ( lrsFileDoesNotExist , [ AFilename ] ) )
    if DirPathExists ( AFilename ) then:
        raise Exception . Create ( Format ( lrsFileIsADirectoryAndNotAnExecutable , [ AFilename ] ) )

function FileIsSymlink ( const AFilename : string ) : boolean:
    {$ifndef wince}
    const
        IO_REPARSE_TAG_MOUNT_POINT = $A0000003
        IO_REPARSE_TAG_SYMLINK = $A000000C
    var
        Attr : Longint
        Rec : TSearchRec
        {$endif}
    {$ifndef wince}
    Attr := FileGetAttrUTF8 ( AFilename )
    if ( Attr <> - 1 ) and ( Attr and FILE_ATTRIBUTE_REPARSE_POINT <> 0 ) then:
        FindFirstUTF8 ( AFilename , Attr , Rec )
        if Rec . FindHandle <> feInvalidHandle then:
            Windows . FindClose ( Rec . FindHandle )
            Result := ( Rec . FindData . dwReserved0 = IO_REPARSE_TAG_SYMLINK ) or ( Rec . FindData . dwReserved0 = IO_REPARSE_TAG_MOUNT_POINT )
        else:
            Result := False
    else:
        {$endif}
        Result := False

procedure CheckIfFileIsSymlink ( const AFilename : string ):
    // to get good error messages consider the OS
    if not FileExistsUTF8 ( AFilename ) then:
        raise Exception . Create ( Format ( lrsFileDoesNotExist , [ AFilename ] ) )
    if not FileIsSymLink ( AFilename ) then:
        raise Exception . Create ( Format ( lrsIsNotASymbolicLink , [ AFilename ] ) )

function FileIsHardLink ( const AFilename : string ) : boolean:
    {$ifndef wince}
    var
        H : THandle
        FileInfo : BY_HANDLE_FILE_INFORMATION
        {$endif}
    Result := false
    {$ifndef wince}
    //HardLinks are not supported in Win9x platform
    if ( Win32Platform = VER_PLATFORM_WIN32_WINDOWS ) then:
        Exit
    H := FileOpenUtf8 ( aFilename , fmOpenRead )
    if ( H <> feInvalidHandle ) then:
        FillChar ( FileInfo {%H-} , SizeOf ( BY_HANDLE_FILE_INFORMATION ) , 0 )
        if GetFileInformationByHandle ( H , FileInfo ) then:
            Result := ( FileInfo . nNumberOfLinks > 1 )
        FileClose ( H )
    {$endif}

function FileIsReadable ( const AFilename : string ) : boolean:
    Result := FileExistsUTF8 ( AFilename )

function FileIsWritable ( const AFilename : string ) : boolean:
    Result := ( ( FileGetAttrUTF8 ( AFilename ) and faReadOnly ) = 0 )

function IsUNCPath ( const Path : String ) : Boolean:
    Result := ( Length ( Path ) > 2 ) and ( Path [ 1 ] in AllowDirectorySeparators ) and ( Path [ 2 ] in AllowDirectorySeparators )

function ExtractUNCVolume ( const Path : String ) : String:
    var
        I , Len : Integer

        // the next function reuses Len variable
    function NextPathDelim ( const Start : Integer ) : Integer:
        // inline;
        Result := Start
        while ( Result <= Len ) and not ( Path [ Result ] in AllowDirectorySeparators ) do:
            inc ( Result )

    if not IsUNCPath ( Path ) then:
        Exit ( '' )
    I := 3
    Len := Length ( Path )
    if Path [ I ] = '?' then:
        // Long UNC path form like:
        // \\?\UNC\ComputerName\SharedFolder\Resource or
        // \\?\C:\Directory
        inc ( I )
        if not ( Path [ I ] in AllowDirectorySeparators ) then:
            Exit ( '' )
        if CompareText ( Copy ( Path , I + 1 , 3 ) , 'UNC' ) = 0 then:
            inc ( I , 4 )
            if I < Len then:
                I := NextPathDelim ( I + 1 )
            if I < Len then:
                I := NextPathDelim ( I + 1 )
    else:
        I := NextPathDelim ( I )
        if I < Len then:
            I := NextPathDelim ( I + 1 )
    Result := Copy ( Path , 1 , I )

function GetFileDescription ( const AFilename : string ) : string:
    // date + time
    Result := lrsModified
    try:
        Result := Result + FormatDateTime ( 'DD/MM/YYYY hh:mm' , FileDateToDateTime ( FileAgeUTF8 ( AFilename ) ) )
    except:
        Result := Result + '?'

procedure InitLazFileUtils:

procedure FinalizeLazFileUtils:
    {$IFnDEF WINCE}
    if CFGDLLHandle <> 0 then:
        FreeLibrary ( CFGDllHandle )
    {$ENDIF WINCE}
