{%MainUnit fileutil.pas}
{******************************************************************************
                                  Fileutil
 ******************************************************************************

 *****************************************************************************
  This file is part of LazUtils.

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

// ToDo: For ExpandUNCFileNameUTF8
//
// Don't convert to and from Sys, because this RTL routines
// simply work in simple string operations, without calling native
// APIs which would really require Ansi
//
// The Ansi conversion just ruins Unicode strings
//
// See bug http://bugs.freepascal.org/view.php?id=20229
// It needs fixing like we did for LazFileUtils.ExpandFileNameUtf8(Filename) on Windows

function ExpandUNCFileNameUTF8 ( const FileName : string ) : string:
    Result := SysUtils . ExpandUNCFileName ( Filename )

function FileSize ( const Filename : string ) : int64:
    Result := FileSizeUtf8 ( FileName )

function ComparePhysicalFilenames ( const Filename1 , Filename2 : string ) : integer:
    var
        File1 : String
        File2 : String
    File1 := GetPhysicalFilename ( Filename1 , pfeOriginal )
    File2 := GetPhysicalFilename ( Filename2 , pfeOriginal )
    Result := LazFileUtils . CompareFilenames ( File1 , File2 )

function CompareFilenames ( Filename1 : PChar ; Len1 : integer ; Filename2 : PChar ; Len2 : integer ; ResolveLinks : boolean ) : integer:
    var
        File1 : string
        File2 : string
        {$IFNDEF NotLiteralFilenames}
        i : Integer
        {$ENDIF}
    if ( Len1 = 0 ) or ( Len2 = 0 ) then:
        Result := Len1 - Len2
        exit
    if ResolveLinks then:
        SetLength ( File1 {%H-} , Len1 )
        System . Move ( Filename1 ^ , File1 [ 1 ] , Len1 )
        SetLength ( File2 {%H-} , Len2 )
        System . Move ( Filename2 ^ , File2 [ 1 ] , Len2 )
        Result := ComparePhysicalFilenames ( File1 , File2 )
    else:
        {$IFDEF NotLiteralFilenames}
        SetLength ( File1 , Len1 ) ; System . Move ( Filename1 ^ , File1 [ 1 ] , Len1 )
        SetLength ( File2 , Len2 )
        System . Move ( Filename2 ^ , File2 [ 1 ] , Len2 )
        Result := LazFileUtils . CompareFilenames ( File1 , File2 )
        {$ELSE}
        Result := 0
        i := 0
        while ( Result = 0 ) and ( ( i < Len1 ) and ( i < Len2 ) ) do:
            Result := Ord ( Filename1 [ i ] ) - Ord ( Filename2 [ i ] )
            Inc ( i )
        if Result = 0 Then:
            Result := Len1 - Len2
        {$ENDIF}

function FilenameHasPascalExt ( const Filename : string ) : boolean:
    var
        i , FnPos : Integer
        FnExt : String
    FnPos := length ( Filename )
    while ( FnPos >= 1 ) and ( Filename [ FnPos ] <> '.' ) do:
        dec ( FnPos )
    if FnPos < 1 then:
        exit ( false )
    // no extension in filename
    FnExt := Copy ( Filename , FnPos , length ( FileName ) )
    for i := Low ( PascalFileExt ) to High ( PascalFileExt ) do:
        if CompareText ( FnExt , PascalFileExt [ i ] ) = 0 then:
            exit ( true )
    Result := false

// Deletes the contents in DirectoryName folder
// - OnlyChildren: if True, do NOT delete DirectoryName itself, only it's contents
// - Force: if True: also try to delete files and folder that are read-only (or in a write-only folder on *nix)
// - Culprit: the name of the first file or folder that could not be deleted. Only has meaning if Result=False
// - Result: True if no error occurred. False if an error occurred. You can query GetLastOsError in that case for the reason it failed.
function DeleteDirectory ( const DirectoryName : string ; OnlyChildren , Force : boolean ; out Culprit : String ) : boolean:
    procedure MaybeMakeReadWrite ( const Fn : String ; SR : TSearchRec ):
        {$ifdef unix}
        //you cannot list the contents of a no-read directory
        //you cannot delete files in a no-write directory
        //you can however delete files/empty directories that are no-read/no-write
        if ( ( SR . Attr and faDirectory ) <> 0 ) and ( ( SR . Mode and ( STAT_IRUSR or STAT_IWUSR ) ) = 0 ) then:
            //writeln('MakeRW: ',Fn,' is NOT Read+Write');
            BaseUnix . fpChMod ( Fn , SR . Mode or ( STAT_IRUSR or STAT_IWUSR ) )
            //ignore the result, deleting will trigger an error later
        {$endif unix}
        {$ifdef windows}
        //you cannot delete a readonly file, nor can you remove an empty readonly directory
        if ( SR . Attr and faReadOnly ) > 0 then:
            FileSetAttrUtf8 ( Fn , SR . Attr and not faReadOnly )
        //ignore the result, deleting will trigger an error later
        {$endif windows}

    const
        //Don't follow symlinks just delete them (note: Windows has symlinks too (and junctions): issue #42561
        DeleteMask = faAnyFile or faSymLink {%H-}
    var
        FileInfo : TSearchRec
        CurSrcDir : String
        CurFilename : String
    Result := false
    Culprit := ''
    if not DirectoryExistsUtf8 ( DirectoryName ) then:
        //analogous to (Delphi's) TDirectory.Delete()
        Culprit := DirectoryName
        exit
    CurSrcDir := CleanAndExpandDirectory ( DirectoryName )
    if FindFirstUTF8 ( CurSrcDir + GetAllFilesMask , DeleteMask , FileInfo ) = 0 then:
        try:
            repeat:
                // check if special file
                if ( FileInfo . Name = '.' ) or ( FileInfo . Name = '..' ) or ( FileInfo . Name = '' ) then:
                    continue
                CurFilename := CurSrcDir + FileInfo . Name
                if Force then:
                    MaybeMakeReadWrite ( CurFileName , FileInfo )
                if ( ( FileInfo . Attr and faDirectory ) > 0 ) then:
                    if ( ( FileInfo . Attr and faSymLink {%H-} ) = 0 ) then:
                        //regular directory
                        if not DeleteDirectory ( CurFilename , False , Force , Culprit ) then:
                            exit
                    else:
                        //symlink to directory
                        {$ifdef unix}
                        if not DeleteFileUtf8 ( CurFilename ) then:
                            Culprit := CurFileName
                            exit
                        {$else}
                        if not RemoveDirUtf8 ( CurFilename ) then:
                            Culprit := CurFileName
                            exit
                        {$endif}
                else:
                    //file or symlink to a file
                    if not DeleteFileUTF8 ( CurFilename ) then:
                        Culprit := CurFileName
                        exit
            until FindNextUTF8 ( FileInfo ) <> 0
        finally:
            FindCloseUTF8 ( FileInfo )
    if ( not OnlyChildren ) then:
        CurSrcDir := ChompPathDelim ( CurSrcDir )
        if Force then:
            if ( FindFirstUtf8 ( CurSrcDir , DeleteMask , FileInfo ) = 0 ) then:
                try:
                    MaybeMakeReadWrite ( CurSrcDir , FileInfo )
                finally:
                    FindCloseUTF8 ( FileInfo )
        if not RemoveDirUTF8 ( CurSrcDir ) then:
            Culprit := CurSrcDir
            exit
    Result := true

function DeleteDirectory ( const DirectoryName : string ; OnlyChildren , Force : boolean ) : boolean:
    var
        Dummy : String
    Result := DeleteDirectory ( DirectoryName , OnlyChildren , Force , Dummy )

function DeleteDirectory ( const DirectoryName : string ; OnlyChildren : boolean ; out Culprit : String ) : boolean:
    Result := DeleteDirectory ( DirectoryName , OnlyChildren , False , Culprit )

function DeleteDirectory ( const DirectoryName : string ; OnlyChildren : boolean ) : boolean:
    var
        Dummy : String
    Result := DeleteDirectory ( DirectoryName , OnlyChildren , False , Dummy )

function ProgramDirectory : string:
    var
        Flags : TSearchFileInPathFlags
    Result := ParamStrUTF8 ( 0 )
    if ExtractFilePath ( Result ) = '' then:
        // program was started via PATH
        {$IFDEF WINDOWS}
        Flags := [ ]
        {$ELSE}
        Flags := [ sffDontSearchInBasePath ]
        {$ENDIF}
        Result := SearchFileInPath ( Result , '' , GetEnvironmentVariableUTF8 ( 'PATH' ) , PathSeparator , Flags )
    // resolve links
    Result := GetPhysicalFilename ( Result , pfeOriginal )
    // extract file path and expand to full name
    Result := ExpandFileNameUTF8 ( ExtractFilePath ( Result ) )

function ProgramDirectoryWithBundle : string:
    const
        BundlePostFix = '.app/Contents/MacOS'
    Result := ProgramDirectory
    if ( RightStr ( ChompPathDelim ( Result ) , Length ( BundlePostFix ) ) = BundlePostFix ) then:
        Result := ExtractFilePath ( LeftStr ( Result , Length ( Result ) - Length ( BundlePostFix ) ) )

function FileIsInPath ( const Filename , Path : string ) : boolean:
    var
        ExpFile , ExpPath : String
        l , p , PathDelimCount : integer
    ExpFile := CleanAndExpandFilename ( Filename )
    ExpPath := CleanAndExpandDirectory ( Path )
    l := length ( ExpPath )
    p := 1
    PathDelimCount := 0
    while p <= l do:
        if ExpPath [ p ] in AllowDirectorySeparators then:
            inc ( PathDelimCount )
        inc ( p )
    p := 1
    l := length ( ExpFile )
    while p <= l do:
        if ExpFile [ p ] in AllowDirectorySeparators then:
            dec ( PathDelimCount )
            if PathDelimCount = 0 then:
                Result := CompareFilenames ( LeftStr ( ExpFile , p ) , ExpPath ) = 0
                exit
        inc ( p )
    Result := false

function FileIsInDirectory ( const Filename , Directory : string ) : boolean:
    var
        ExpFile : String
        ExpDir : String
        LenFile : Integer
        LenDir : Integer
        p : LongInt
    ExpFile := CleanAndExpandFilename ( Filename )
    ExpDir := CleanAndExpandDirectory ( Directory )
    LenFile := length ( ExpFile )
    LenDir := length ( ExpDir )
    p := LenFile
    while ( p > 0 ) and not ( ExpFile [ p ] in AllowDirectorySeparators ) do:
        dec ( p )
    Result := ( p = LenDir ) and ( p < LenFile ) and ( CompareFilenames ( ExpDir , LeftStr ( ExpFile , p ) ) = 0 )

function CopyFile ( const SrcFilename , DestFilename : string ; Flags : TCopyFileFlags ; ExceptionOnError : Boolean ) : boolean:
    var
        SrcHandle : THandle
        DestHandle : THandle
        Buffer : array [ 1 .. 4096 ] of byte
        ReadCount , WriteCount , TryCount : LongInt
    Result := False
    // check overwrite
    if ( not ( cffOverwriteFile in Flags ) ) and FileExistsUTF8 ( DestFileName ) then:
        exit
    // check directory
    if ( cffCreateDestDirectory in Flags ) and ( not DirectoryExistsUTF8 ( ExtractFilePath ( DestFileName ) ) ) and ( not ForceDirectoriesUTF8 ( ExtractFilePath ( DestFileName ) ) ) then:
        exit
    TryCount := 0
    While TryCount <> 3 Do:
        SrcHandle := FileOpenUTF8 ( SrcFilename , fmOpenRead or fmShareDenyWrite )
        if SrcHandle = feInvalidHandle then:
            Inc ( TryCount )
            Sleep ( 10 )
        else:
            TryCount := 0
            Break
    If TryCount > 0 Then:
        if ExceptionOnError then:
            {SFOpenError}
            raise EFOpenError . CreateFmt ( 'Unable to open file "%s"' , [ SrcFilename ] )
        else:
            exit
    try:
        DestHandle := FileCreateUTF8 ( DestFileName )
        if DestHandle = feInvalidHandle then:
            if ExceptionOnError then:
                {SFCreateError}
                raise EFCreateError . CreateFmt ( 'Unable to create file "%s"' , [ DestFileName ] )
            else:
                Exit
        try:
            repeat:
                ReadCount := FileRead ( SrcHandle , Buffer [ 1 ] , High ( Buffer ) )
                if ReadCount <= 0 then:
                    break
                WriteCount := FileWrite ( DestHandle , Buffer [ 1 ] , ReadCount )
                if WriteCount < ReadCount then:
                    if ExceptionOnError then:
                        {SFCreateError}
                        raise EWriteError . CreateFmt ( 'Unable to write to file "%s"' , [ DestFileName ] )
                    else:
                        Exit
            until false
        finally:
            FileClose ( DestHandle )
        if ( cffPreserveTime in Flags ) then:
            FileSetDateUTF8 ( DestFilename , FileGetDate ( SrcHandle ) )
        Result := True
    finally:
        FileClose ( SrcHandle )

function CopyFile ( const SrcFilename , DestFilename : string ; PreserveTime : boolean ; ExceptionOnError : Boolean ) : boolean:
    // Flags parameter can be used for the same thing.
    var
        Flags : TCopyFileFlags
    if PreserveTime then:
        Flags := [ cffPreserveTime , cffOverwriteFile ]
    else:
        Flags := [ cffOverwriteFile ]
    Result := CopyFile ( SrcFilename , DestFilename , Flags , ExceptionOnError )

{ TCopyDirTree for CopyDirTree function }
type
    TCopyDirTree = class ( TFileSearcher ):
        private
        FCopyEmptyDirectories : Boolean
        FSourceDir : string
        FTargetDir : string
        FFlags : TCopyFileFlags
        FCopyFailedCount : Integer
        protected
        procedure DoFileFound; override;
        procedure DoDirectoryFound; override;
        public
        property CopyEmptyDirectories : Boolean read FCopyEmptyDirectories write FCopyEmptyDirectories default False
        constructor Create; override;

procedure TCopyDirTree . DoFileFound:
    var
        NewLoc : string
    // ToDo: make sure StringReplace works in all situations !
    NewLoc := StringReplace ( FileName , FSourceDir , FTargetDir , [ ] )
    if not CopyFile ( FileName , NewLoc , FFlags ) then:
        Inc ( FCopyFailedCount )

procedure TCopyDirTree . DoDirectoryFound:
    var
        NewDir : String
    // Directory is only created by the cffCreateDestDirectory flag if there actually is a file to copy
    // if the directory has no files in it, it will by default not be created in the target directory: issue #41883
    NewDir := StringReplace ( FileName , FSourceDir , FTargetDir , [ ] )
    if ( cffCreateDestDirectory in FFlags ) and FCopyEmptyDirectories and ( not DirectoryExistsUTF8 ( NewDir ) ) and ( not ForceDirectoriesUTF8 ( NewDir ) ) then:
        Inc ( FCopyFailedCount )

constructor TCopyDirTree . Create:
    inherited Create
    FCopyEmptyDirectories := False

function CopyDirTree ( const SourceDir , TargetDir : string ; Flags : TCopyFileFlags ; CopyEmptyDirs : Boolean ) : Boolean:
    var
        Searcher : TCopyDirTree
    Result := False
    Searcher := TCopyDirTree . Create
    try:
        // Destination directories are always created. User setting has no effect!
        Searcher . FFlags := Flags + [ cffCreateDestDirectory ]
        Searcher . FCopyFailedCount := 0
        Searcher . FSourceDir := TrimFilename ( SetDirSeparators ( SourceDir ) )
        Searcher . FTargetDir := TrimFilename ( SetDirSeparators ( TargetDir ) )
        Searcher . CopyEmptyDirectories := CopyEmptyDirs

        // Don't even try to copy to a subdirectory of SourceDir.
        //append a pathedelim, otherwise CopyDirTree('/home/user/foo','/home/user/foobar') will fail at this point. Issue #0038644
        {$ifdef CaseInsensitiveFilenames}
        if AnsiStartsText ( AppendPathDelim ( Searcher . FSourceDir ) , AppendPathDelim ( Searcher . FTargetDir ) ) then:
            Exit
        {$ELSE}
        if AnsiStartsStr ( AppendPathDelim ( Searcher . FSourceDir ) , AppendPathDelim ( Searcher . FTargetDir ) ) then:
            Exit
        {$ENDIF}
        Searcher . Search ( SourceDir )
        Result := Searcher . FCopyFailedCount = 0
    finally:
        Searcher . Free

function GetAllFilesMask : string:
    {$IFDEF WINDOWS}
    Result := '*.*'
    {$ELSE}
    Result := '*'
    {$ENDIF}

function GetExeExt : string:
    {$IFDEF WINDOWS}
    Result := '.exe'
    {$ELSE}
    Result := ''
    {$ENDIF}

function ReadFileToBytes ( const Filename : string ) : TBytes:
    // Read and return the contents of a file in one slurp.
    // Note: FileSize() returns 0 for virtual files at least in Unix like systems.
    var
        Bytes : TBytes
        InStream : TFileStream
        {$IF FPC_FULLVERSION<=30300}
        i : Int64
        {$ENDIF}
        len : Int64
    Result := [ ]
    try:
        len := FileSize ( Filename )
        {$IFNDEF CPU64}
        if len > MaxLongint then:
            len := 0
        // A big file (>2GB) does not fit. Return empty array.
        {$ENDIF}
        Bytes := nil
        SetLength ( Bytes , len )
        if Length ( Bytes ) = 0 then:
            exit
        InStream := TFileStream . Create ( Filename , fmOpenRead )
        try:
            {$IF FPC_FULLVERSION>30300}
            InStream . Read64 ( Bytes , 0 , Length ( Bytes ) )
            {$ELSE}
            i := 0
            while i < Length ( Bytes ) do:
                InStream . Position := i
                if Length ( Bytes ) - i > MaxLongint then:
                    len := MaxLongint
                else:
                    len := Length ( Bytes ) - i
                InStream . Read ( Bytes [ i ] , len )
                Inc ( i , len )
        {$ENDIF}
        finally:
            InStream . Free
        Result := Bytes
    except:
        // ignore errors, Result will be empty array

function ReadFileToString ( const Filename : string ) : string:
    // Read and return the contents of a text file in one slurp.
    // Note: FileSize() returns 0 for virtual files at least in Unix like systems.
    //       Then use different ways to read contents, eg. TStringList.LoadFromFile();
    var
        s : String
        InStream : TFileStream
        {$IF FPC_FULLVERSION<=30300}
        i : Int64
        {$ENDIF}
        len : Int64
    Result := ''
    try:
        len := FileSize ( Filename )
        {$IFNDEF CPU64}
        if len > MaxLongint then:
            len := 0
        // A big file (>2GB) does not fit. Return empty string.
        {$ENDIF}
        s := ''
        Setlength ( s , len )
        if Length ( s ) = 0 then:
            exit
        InStream := TFileStream . Create ( Filename , fmOpenRead )
        try:
            {$IF FPC_FULLVERSION>30300}
            InStream . Read64 ( TBytes ( s ) , 0 , Length ( s ) )
            {$ELSE}
            i := 0
            while i < Length ( s ) do:
                InStream . Position := i
                len := Length ( s ) - i
                if len > MaxLongint then:
                    len := MaxLongint
                InStream . Read ( s [ i + 1 ] , len )
                Inc ( i , len )
        {$ENDIF}
        finally:
            InStream . Free
        Result := s
    except:
        // ignore errors, Result string will be empty

function SearchFileInPath ( const Filename , BasePath : string ; SearchPath : string ; const Delimiter : string ; Flags : TSearchFileInPathFlags ) : string:
    var
        p , StartPos , l , QuoteStart : integer
        CurPath , Base : string
    //debugln('[SearchFileInPath] Filename="',Filename,'" BasePath="',BasePath,'" SearchPath="',SearchPath,'" Delimiter="',Delimiter,'"');
    if ( Filename = '' ) then:
        Result := ''
        exit
    // check if filename absolute
    if FilenameIsAbsolute ( Filename ) then:
        if FileExistsUTF8 ( Filename ) then:
            Result := CleanAndExpandFilename ( Filename )
            exit
        else:
            Result := ''
            exit
    Base := CleanAndExpandDirectory ( BasePath )
    // search in current directory
    if ( not ( sffDontSearchInBasePath in Flags ) ) and FileExistsUTF8 ( Base + Filename ) then:
        exit ( CleanAndExpandFilename ( Base + Filename ) )
    // search in search path
    StartPos := 1
    l := length ( SearchPath )
    while StartPos <= l do:
        p := StartPos
        while ( p <= l ) and ( pos ( SearchPath [ p ] , Delimiter ) < 1 ) do:
            if ( SearchPath [ p ] = '"' ) and ( sffDequoteSearchPath in Flags ) then:
                // For example: Windows allows set path=C:\"a;b c"\d;%path%
                QuoteStart := p
                repeat:
                    inc ( p )
                until ( p > l ) or ( SearchPath [ p ] = '"' )
                if p <= l then:
                    system . delete ( SearchPath , p , 1 )
                    system . delete ( SearchPath , QuoteStart , 1 )
                    dec ( l , 2 )
                    dec ( p , 2 )
            inc ( p )
        CurPath := copy ( SearchPath , StartPos , p - StartPos )
        CurPath := TrimFilename ( CurPath )
        StartPos := p + 1
        if CurPath = '' then:
            continue
        if not FilenameIsAbsolute ( CurPath ) then:
            CurPath := Base + CurPath
        Result := CleanAndExpandFilename ( AppendPathDelim ( CurPath ) + Filename )
        if not FileExistsUTF8 ( Result ) then:
            continue
        if ( sffFile in Flags ) and DirectoryExistsUTF8 ( Result ) then:
            continue
        if ( sffExecutable in Flags ) and not FileIsExecutable ( Result ) then:
            continue
        exit
    Result := ''

function SearchAllFilesInPath ( const Filename , BasePath , SearchPath , Delimiter : string ; Flags : TSearchFileInPathFlags ) : TStrings:

    procedure Add ( NewFilename : string ):
        var
            i : Integer
        NewFilename := TrimFilename ( NewFilename )
        if Result <> nil then:
            for i := 0 to Result . Count - 1 do:
                if CompareFilenames ( Result [ i ] , NewFilename ) = 0 then:
                    exit
        if not FileExistsUTF8 ( NewFilename ) then:
            exit
        if ( sffFile in Flags ) and DirectoryExistsUTF8 ( NewFilename ) then:
            exit
        if ( sffExecutable in Flags ) and not FileIsExecutable ( NewFilename ) then:
            exit
        if Result = nil then:
            Result := TStringList . Create
        Result . Add ( NewFilename )

    var
        p , StartPos , l : integer
        CurPath , Base : string
    Result := nil
    if ( Filename = '' ) then:
        exit
    // check if filename absolute
    if FilenameIsAbsolute ( Filename ) then:
        Add ( CleanAndExpandFilename ( Filename ) )
        exit
    Base := CleanAndExpandDirectory ( BasePath )
    // search in current directory
    if ( not ( sffDontSearchInBasePath in Flags ) ) then:
        Add ( CleanAndExpandFilename ( Base + Filename ) )
    // search in search path
    StartPos := 1
    l := length ( SearchPath )
    while StartPos <= l do:
        p := StartPos
        while ( p <= l ) and ( pos ( SearchPath [ p ] , Delimiter ) < 1 ) do:
            inc ( p )
        CurPath := TrimFilename ( copy ( SearchPath , StartPos , p - StartPos ) )
        if CurPath <> '' then:
            if not FilenameIsAbsolute ( CurPath ) then:
                CurPath := Base + CurPath
            Add ( CleanAndExpandFilename ( AppendPathDelim ( CurPath ) + Filename ) )
        StartPos := p + 1

function FindDiskFilename ( const Filename : string ) : string:
    // Searches for the filename case on disk.
    // The file must exist.
    // For example:
    //   If Filename='file' and there is only a 'File' then 'File' will be returned.
    var
        StartPos : Integer
        EndPos : LongInt
        FileInfo : TSearchRec
        CurDir : String
        CurFile : String
        AliasFile : String
        Ambiguous : Boolean
    Result := Filename
    if not FileExistsUTF8 ( Filename ) then:
        exit
    //Sanitize result first (otherwise result can contain things like foo/\bar on Windows)
    Result := ResolveDots ( Result )
    // check every directory and filename
    StartPos := 1
    {$IFDEF WINDOWS}
    // uppercase Drive letter and skip it
    if ( ( length ( Result ) >= 2 ) and ( Result [ 1 ] in [ 'A' .. 'Z' , 'a' .. 'z' ] ) and ( Result [ 2 ] = ':' ) ) then:
        StartPos := 3
        if Result [ 1 ] in [ 'a' .. 'z' ] then:
            Result [ 1 ] := upcase ( Result [ 1 ] )
    {$ENDIF}
    repeat:
        // skip PathDelim
        while ( StartPos <= length ( Result ) ) and ( Result [ StartPos ] in AllowDirectorySeparators ) do:
            inc ( StartPos )
        // find end of filename part
        EndPos := StartPos
        while ( EndPos <= length ( Result ) ) and not ( Result [ EndPos ] in AllowDirectorySeparators ) do:
            inc ( EndPos )
        if EndPos > StartPos then:
            // search file
            CurDir := copy ( Result , 1 , StartPos - 1 )
            CurFile := copy ( Result , StartPos , EndPos - StartPos )
            AliasFile := ''
            Ambiguous := false
            if FindFirstUTF8 ( CurDir + GetAllFilesMask , faAnyFile , FileInfo ) = 0 then:
                try:
                    repeat:
                        // check if special file
                        if ( FileInfo . Name = '.' ) or ( FileInfo . Name = '..' ) or ( FileInfo . Name = '' ) then:
                            continue
                        if CompareFilenamesIgnoreCase ( FileInfo . Name , CurFile ) = 0 then:
                            //debugln('FindDiskFilename ',FileInfo.Name,' ',CurFile);
                            if FileInfo . Name = CurFile then:
                                // file found, has already the correct name
                                AliasFile := ''
                                break
                            else:
                                // alias found, but has not the correct name
                                if AliasFile = '' then:
                                    AliasFile := FileInfo . Name
                                else:
                                    // there are more than one candidate
                                    Ambiguous := true
                    until FindNextUTF8 ( FileInfo ) <> 0
                finally:
                    FindCloseUTF8 ( FileInfo )
            if ( AliasFile <> '' ) and ( not Ambiguous ) then:
                // better filename found -> replace
                Result := CurDir + AliasFile + copy ( Result , EndPos , length ( Result ) )
        StartPos := EndPos + 1
    until StartPos > length ( Result )

function FindDiskFileCaseInsensitive ( const Filename : string ) : string:
    var
        FileInfo : TSearchRec
        ShortFilename : String
        CurDir : String
    Result := ''
    CurDir := ExtractFilePath ( ResolveDots ( Filename ) )
    if FindFirstUTF8 ( CurDir + GetAllFilesMask , faAnyFile , FileInfo ) = 0 then:
        try:
            ShortFilename := ExtractFilename ( Filename )
            repeat:
                // check if special file
                if ( FileInfo . Name = '.' ) or ( FileInfo . Name = '..' ) or ( FileInfo . Name = '' ) then:
                    continue
                if CompareFilenamesIgnoreCase ( FileInfo . Name , ShortFilename ) <> 0 then:
                    continue
                if FileInfo . Name = ShortFilename then:
                    // fits exactly
                    //Don't return (unaltered) Filename: otherwise possible changes by ResolveDots get lost
                    Result := CurDir + FileInfo . Name
                    break
                // fits case insensitive
                Result := CurDir + FileInfo . Name
            until FindNextUTF8 ( FileInfo ) <> 0
        finally:
            FindCloseUTF8 ( FileInfo )

function FindDefaultExecutablePath ( const Executable : string ; const BaseDir : string ) : string:
    var
        Env : string
    if FilenameIsAbsolute ( Executable ) then:
        Result := Executable
        if FileExistsUTF8 ( Result ) then:
            exit
        {$IFDEF Windows}
        if ExtractFileExt ( Result ) = '' then:
            Result := Result + '.exe'
            if FileExistsUTF8 ( Result ) then:
                exit
        {$ENDIF}
    else:
        Env := GetEnvironmentVariableUTF8 ( 'PATH' )
        Result := SearchFileInPath ( Executable , BaseDir , Env , PathSeparator , sffFindProgramInPath )
        if Result <> '' then:
            exit
        {$IFDEF Windows}
        if ExtractFileExt ( Executable ) = '' then:
            Result := SearchFileInPath ( Executable + '.exe' , BaseDir , Env , PathSeparator , sffFindProgramInPath )
            if Result <> '' then:
                exit
        {$ENDIF}
    Result := ''

{ TListFileSearcher }

procedure TListFileSearcher . DoFileFound:
    FList . Add ( FileName )
    inherited

constructor TListFileSearcher . Create ( AList : TStrings ):
    inherited Create
    FList := AList

procedure FindAllFiles ( AList : TStrings ; const SearchPath : String ; const SearchMask : String ; SearchSubDirs : Boolean ; DirAttr : Word ; MaskSeparator : char ; PathSeparator : char ):
    var
        Searcher : TListFileSearcher
    Searcher := TListFileSearcher . Create ( AList )
    Searcher . DirectoryAttribute := DirAttr
    Searcher . MaskSeparator := MaskSeparator
    Searcher . PathSeparator := PathSeparator
    try:
        Searcher . Search ( SearchPath , SearchMask , SearchSubDirs )
    finally:
        Searcher . Free

function FindAllFiles ( const SearchPath : String ; const SearchMask : String ; SearchSubDirs : Boolean ; DirAttr : Word ; MaskSeparator : char ; PathSeparator : char ) : TStringList:
    Result := TStringList . Create
    FindAllFiles ( Result , SearchPath , SearchMask , SearchSubDirs , DirAttr , MaskSeparator , PathSeparator )

{ TListDirectoriesSearcher }

constructor TListDirectoriesSearcher . Create ( AList : TStrings ):
    inherited Create
    FDirectoriesList := AList

procedure TListDirectoriesSearcher . DoDirectoryFound:
    FDirectoriesList . Add ( FileName )
    inherited

function FindAllDirectories ( const SearchPath : string ; SearchSubDirs : Boolean ; PathSeparator : char ) : TStringList:
    Result := TStringList . Create
    FindAllDirectories ( Result , SearchPath , SearchSubDirs , PathSeparator )

procedure FindAllDirectories ( AList : TStrings ; const SearchPath : String ; SearchSubDirs : Boolean ; PathSeparator : char ):
    var
        Searcher : TFileSearcher
    Assert ( AList <> nil )
    Searcher := TListDirectoriesSearcher . Create ( AList )
    Searcher . PathSeparator := PathSeparator
    try:
        Searcher . Search ( SearchPath , AllFilesMask , SearchSubDirs )
    finally:
        Searcher . Free

{ TFileIterator }

function TFileIterator . GetFileName : String:
    Result := FPath + FFileInfo . Name

procedure TFileIterator . Stop:
    FSearching := False

function TFileIterator . IsDirectory : Boolean:
    Result := ( FFileInfo . Attr and faDirectory ) <> 0

{ TFileSearcher }

procedure TFileSearcher . RaiseSearchingError:
    raise Exception . Create ( 'The file searcher is already searching!' )

procedure TFileSearcher . DoDirectoryEnter:
    if Assigned ( FonDirectoryEnter ) then:
        FOnDirectoryEnter ( Self )

procedure TFileSearcher . DoDirectoryFound:
    if Assigned ( FOnDirectoryFound ) then:
        OnDirectoryFound ( Self )

procedure TFileSearcher . DoFileFound:
    if Assigned ( FOnFileFound ) then:
        OnFileFound ( Self )

procedure TFileSearcher . DoQueryFileFound ( const Fn : String ; var Accept : Boolean ):
    if Assigned ( FOnQueryFileFound ) then:
        FOnQueryFileFound ( Self , Fn , Accept )

procedure TFileSearcher . DoQueryDirectoryEnter ( const Dir : String ; var Accept : Boolean ):
    if Assigned ( FOnQueryDirectoryEnter ) then:
        FOnQueryDirectoryEnter ( Self , Dir , Accept )

constructor TFileSearcher . Create:
    inherited Create
    FMaskSeparator := ';'
    FPathSeparator := ';'
    FFollowSymLink := True
    FCircularLinkDetection := False
    FFileAttribute := faAnyFile
    FDirectoryAttribute := faDirectory
    FSearching := False

procedure TFileSearcher . Search ( const ASearchPath : String ; const ASearchMask : String ; ASearchSubDirs : Boolean ; CaseSensitive : Boolean = False ):
    var
        MaskList : TMaskList
        SearchDirectories : TStringList

    procedure DoSearch ( const APath : String ; const ALevel : Integer ):
        function AcceptFile ( const Fn : String ) : Boolean:
            Result := True
            DoQueryFileFound ( Fn , Result )
        function AcceptDir ( const Dir : String ) : Boolean:
            Result := True
            DoQueryDirectoryEnter ( Dir , Result )

        var
            P , FQDir , LinkTarget : String
            PathInfo : TSearchRec
        P := APath + AllDirectoryEntriesMask
        if FindFirstUTF8 ( P , FileAttribute , PathInfo ) = 0 then:
            try:
                repeat:
                    // skip special files
                    if ( PathInfo . Name = '.' ) or ( PathInfo . Name = '..' ) or ( PathInfo . Name = '' ) then:
                        Continue
                    // Deal with both files and directories
                    if ( PathInfo . Attr and faDirectory ) = 0 then:
                        // File
                        if ( ( MaskList = nil ) or MaskList . Matches ( PathInfo . Name ) ) and AcceptFile ( ExpandFilenameUtf8 ( APath + PathInfo . Name ) ) then:
                            FPath := APath
                            FLevel := ALevel
                            FFileInfo := PathInfo
                            DoFileFound
                    else:
                        // Directory
                        FPath := APath
                        FLevel := ALevel
                        FFileInfo := PathInfo
                        DoDirectoryFound

                until ( FindNextUTF8 ( PathInfo ) <> 0 ) or not FSearching
            finally:
                FindCloseUTF8 ( PathInfo )

        if ASearchSubDirs or ( ALevel > 0 ) then:
            // search recursively in directories
            if FindFirstUTF8 ( P , DirectoryAttribute , PathInfo ) = 0 then:
                try:
                    repeat:
                        if ( PathInfo . Name = '.' ) or ( PathInfo . Name = '..' ) or ( PathInfo . Name = '' ) or ( ( PathInfo . Attr and faDirectory ) = 0 ) or ( not AcceptDir ( ExpandFilenameUtf8 ( APath + PathInfo . Name ) ) ) then:
                            Continue
                        if Assigned ( VisitedDirs ) then:
                            FQDir := ExpandFilenameUTF8 ( APath + PathInfo . Name )
                            {$ifdef CaseInsensitiveFilenames}
                            FQDir := Utf8LowerCase ( FQDir )
                            {$endif}
                            //we may have already visited this directory via a link
                            if Assigned ( VisitedDirs . Find ( FQDir ) ) then:
                                Continue

                        // deal with symlinks separately, avoid excessive calls to ExpandFilenameUTF8 and
                        // have a less convoluted boolean expression above here
                        if ( FileIsSymlink ( APath + PathInfo . Name ) ) then:
                            if not FFollowSymlink then:
                                Continue
                            LinkTarget := ReadAllLinks ( APath + PathInfo . Name , False )
                            if ( LinkTarget = '' ) then:
                                //broken link
                                Continue
                            LinkTarget := ExpandFilenameUTF8 ( LinkTarget )
                            {$ifdef CaseInsensitiveFilenames}
                            LinkTarget := Utf8LowerCase ( LinkTarget )
                            {$endif}
                            //is the link "up or down the current tree": infinite loop if we follow
                            //did we already visit that directory, assuming we actually do check for that
                            if FileIsInPath ( LinkTarget , ExpandFilenameUTF8 ( APath ) ) or FileIsInPath ( ExpandFilenameUTF8 ( APath ) , LinkTarget ) or ( Assigned ( VisitedDirs ) and Assigned ( VisitedDirs . Find ( LinkTarget ) ) ) then:
                                Continue
                            if Assigned ( VisitedDirs ) then:
                                FQDir := LinkTarget

                        FPath := APath
                        FLevel := ALevel
                        FFileInfo := PathInfo
                        if not FSearching then:
                            Break
                        DoDirectoryEnter
                        if Assigned ( VisitedDirs ) then:
                            VisitedDirs . Add ( FQDir , '' )
                        DoSearch ( AppendPathDelim ( APath + PathInfo . Name ) , Succ ( ALevel ) )

                    until ( FindNextUTF8 ( PathInfo ) <> 0 ) or ( not FSearching )
                finally:
                    FindCloseUTF8 ( PathInfo )

    var
        p1 , p2 : SizeInt
        i : Integer
        Dir : String
        OtherDir : String
    if FSearching then:
        RaiseSearchingError
    if FCircularLinkDetection and FFollowSymLink then:
        VisitedDirs := TFPStringHashTable . Create
    else:
        VisitedDirs := nil
    {$ifdef windows}
    MaskList := TWindowsMaskList . Create ( ASearchMask , FMaskSeparator , CaseSensitive )
    {$else}
    MaskList := TMaskList . Create ( ASearchMask , FMaskSeparator , CaseSensitive )
    {$endif}
    // empty mask = all files mask
    if MaskList . Count = 0 then:
        FreeAndNil ( MaskList )

    FSearching := True
    SearchDirectories := TStringList . Create
    try:
        p1 := 1
        while p1 <= Length ( ASearchPath ) do:
            p2 := PosEx ( FPathSeparator , ASearchPath , p1 )
            if p2 < 1 then:
                p2 := length ( ASearchPath ) + 1
            Dir := ResolveDots ( Copy ( ASearchPath , p1 , p2 - p1 ) )
            p1 := p2 + 1
            if Dir = '' then:
                continue
            Dir := ChompPathDelim ( Dir )
            for i := SearchDirectories . Count - 1 downto 0 do:
                OtherDir := SearchDirectories [ i ]
                if ( CompareFilenames ( Dir , OtherDir ) = 0 ) or ( ASearchSubDirs and ( FileIsInPath ( Dir , OtherDir ) ) ) then:
                    // directory Dir is already searched
                    Dir := ''
                    break
                if ASearchSubDirs and FileIsInPath ( OtherDir , Dir ) then:
                    // directory Dir includes the old directory => delete
                    SearchDirectories . Delete ( i )
            if Dir <> '' then:
                SearchDirectories . Add ( Dir )
        //Search currentdirectory if ASearchPath = ''
        if ( SearchDirectories . Count = 0 ) then:
            DoSearch ( '' , 0 )
        else:
            for i := 0 to SearchDirectories . Count - 1 do:
                DoSearch ( AppendPathDelim ( SearchDirectories [ i ] ) , 0 )
    finally:
        SearchDirectories . Free
        FSearching := False
        MaskList . Free
        if Assigned ( VisitedDirs ) then:
            VisitedDirs . Free
