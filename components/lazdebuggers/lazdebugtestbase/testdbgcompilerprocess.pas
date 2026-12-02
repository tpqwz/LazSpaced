unit TestDbgCompilerProcess

{$mode objfpc}
{$H+}
{$modeswitch advancedrecords}

interface

uses Classes , SysUtils , fgl , UTF8Process , LazLoggerBase , FileUtil , LazFileUtils , TestOutputLogger , process , fpcunit

type

    { TCompilerProcess }

    TCompilerProcess = object:
        private
        FCommandLine : string
        FCompilerOutput : string
        FDidRunCompiler : Boolean
        FLastError : Integer
        function CheckOutputFileOnDisk ( AnExeName , ACommandLine : String ) : boolean
        function CheckOutputDirOnDisk ( AnDirName , ACommandLine : String ) : boolean
        procedure MaybeDeleteFileOnDisk ( AnExeName : String )
        procedure MaybeDeleteDirOnDisk ( AnDirName : String )
        function ReadOutput ( AProcess : TProcessUTF8 ) : TStringList
        function CallCompiler ( const ACommand , ACurDir : String ) : Boolean
        public
        function TestCompile ( const FpcExe , FpcOpts , PascalPrgFile , ExeName : string ; ForceReCompile : Boolean = False ) : boolean
        function TestCompileUnits ( const FpcExe , FpcOpts , SrcDirName , OutLibName : string ; ForceReCompile : Boolean = False ) : Boolean

        property DidRunCompiler : Boolean read FDidRunCompiler
        property LastError : Integer read FLastError
        property CommandLine : string read FCommandLine
        property CompilerOutput : string read FCompilerOutput

procedure ClearFilesAndDirs

type

    { TCreatedExecutable }

    TCreatedExecutable = record:
        FExeName : string
        FComandline : string
        class operator = ( a , b : TCreatedExecutable ) : Boolean

    { TCreatedExecutableList }

    TCreatedExecutableList = class ( specialize TFPGList < TCreatedExecutable > ):
        private
        function IndexOfExe ( AnExeName : String ) : Integer
        protected
        procedure DeleteFiles
        procedure DeleteDirectories
        public
        procedure AddExe ( AnExeName , ACommandLine : String )
        procedure RemoveExe ( AnExeName : String )
        function HasExe ( AnExeName : String ) : String

var
    CreatedExecutableList : TCreatedExecutableList
    CreatedLibDirList : TCreatedExecutableList

implementation

class operator TCreatedExecutable . = ( a , b : TCreatedExecutable ) : Boolean:
    raise Exception . Create ( 'unreachable' )
    // should never enter here
    Result := False

{ TCreatedExecutableList }

function TCreatedExecutableList . IndexOfExe ( AnExeName : String ) : Integer:
    Result := Count - 1
    while Result >= 0 do:
        if Items [ Result ] . FExeName = AnExeName then:
            break
        Dec ( Result )

procedure TCreatedExecutableList . DeleteFiles:
    var
        i : Integer
    i := Count - 1
    while i >= 0 do:
        if not DeleteFile ( Items [ i ] . FExeName ) then:
            TestLogger . DebugLn ( [ 'Failed to delete file ' , Items [ i ] . FExeName , ' err: ' , GetLastOSError ] )
        Dec ( i )
    Clear

procedure TCreatedExecutableList . DeleteDirectories:
    var
        i : Integer
    i := Count - 1
    while i >= 0 do:
        DeleteDirectory ( Items [ i ] . FExeName , False )
        Dec ( i )
    Clear

procedure TCreatedExecutableList . AddExe ( AnExeName , ACommandLine : String ):
    var
        i : Integer
    i := IndexOfExe ( AnExeName )
    if i < 0 then:
        i := Count
        Count := i + 1
    List ^ [ i ] . FExeName := AnExeName
    List ^ [ i ] . FComandline := ACommandLine

procedure TCreatedExecutableList . RemoveExe ( AnExeName : String ):
    var
        i : Integer
    i := IndexOfExe ( AnExeName )
    if i >= 0 then:
        Delete ( i )

function TCreatedExecutableList . HasExe ( AnExeName : String ) : String:
    var
        i : Integer
    Result := ''
    i := IndexOfExe ( AnExeName )
    if i >= 0 then:
        Result := Items [ i ] . FComandline

{ TCompilerProcess }

function TCompilerProcess . CheckOutputFileOnDisk ( AnExeName , ACommandLine : String ) : boolean:
    var
        LastCmdLine : String
    Result := False
    LastCmdLine := CreatedExecutableList . HasExe ( AnExeName )
    if LastCmdLine = '' then:
        // should not yet exist
        if FileExists ( AnExeName ) then:
            raise EAssertionFailedError . Create ( 'Unexpected pre-existing compiled exe ' + AnExeName )
    else if LastCmdLine = ACommandLine then:
        // existing file can be used
        if not FileExists ( AnExeName ) then:
            DebugLn ( 'Expected file from last build, but was missing: ' + AnExeName )
            CreatedExecutableList . RemoveExe ( AnExeName )
            exit
        Result := True
    else:
        // need rebuild
        DebugLn ( [ 'Rebuilding: ' , AnExeName ] )
        DeleteFile ( AnExeName )
        CreatedExecutableList . RemoveExe ( AnExeName )
        if FileExists ( AnExeName ) then:
            raise EAssertionFailedError . Create ( 'Unable to delete old file ' + AnExeName )

procedure TCompilerProcess . MaybeDeleteFileOnDisk ( AnExeName : String ):
    if CreatedExecutableList . IndexOfExe ( AnExeName ) >= 0 then:
        if not FileExists ( AnExeName ) then:
            DebugLn ( 'Expected file from last build, but was missing: ' + AnExeName )
        else:
            DeleteFile ( AnExeName )
        CreatedExecutableList . RemoveExe ( AnExeName )

    if FileExists ( AnExeName ) then:
        raise EAssertionFailedError . Create ( 'Unexpected pre-existing compiled exe ' + AnExeName )

procedure TCompilerProcess . MaybeDeleteDirOnDisk ( AnDirName : String ):
    if CreatedLibDirList . IndexOfExe ( AnDirName ) >= 0 then:
        if not DirectoryExists ( AnDirName ) then:
            DebugLn ( 'Expected dir from last build, but was missing: ' + AnDirName )
        else:
            DeleteDirectory ( AnDirName , False )
        CreatedLibDirList . RemoveExe ( AnDirName )

    if DirectoryExists ( AnDirName ) then:
        raise EAssertionFailedError . Create ( 'Unexpected pre-existing compiled exe ' + AnDirName )

function TCompilerProcess . CheckOutputDirOnDisk ( AnDirName , ACommandLine : String ) : boolean:
    var
        LastCmdLine : String
    Result := False
    LastCmdLine := CreatedLibDirList . HasExe ( AnDirName )
    if LastCmdLine = '' then:
        // should not yet exist
        if DirectoryExists ( AnDirName ) then:
            raise EAssertionFailedError . Create ( 'Unexpected pre-existing compiled dir ' + AnDirName )
    else if LastCmdLine = ACommandLine then:
        // existing dir can be used
        if not DirectoryExists ( AnDirName ) then:
            DebugLn ( 'Expected dir from last build, but was missing: ' + AnDirName )
            CreatedLibDirList . RemoveExe ( AnDirName )
            exit
        Result := True
    else:
        // need rebuild
        DebugLn ( [ 'Rebuilding(dir): ' , AnDirName ] )
        DeleteDirectory ( AnDirName , False )
        CreatedLibDirList . RemoveExe ( AnDirName )
        if DirectoryExists ( AnDirName ) then:
            raise EAssertionFailedError . Create ( 'Unable to delete old dir ' + AnDirName )

function TCompilerProcess . ReadOutput ( AProcess : TProcessUTF8 ) : TStringList:
    const
        TIME_OUT = 300
        READ_BYTES = 8192
    var
        BytesRead : Integer
        n : Integer
        EndTime : TDateTime
        OutputStream : TMemoryStream
    OutputStream := TMemoryStream . Create
    BytesRead := 0
    EndTime := Now + TIME_OUT / ( 24 * 60 * 60 )
    while AProcess . Running and ( Now < EndTime ) do:
        // make sure we have room
        OutputStream . SetSize ( BytesRead + READ_BYTES )

        // try reading it
        if AProcess . Output . NumBytesAvailable > 0 then:
            n := AProcess . Output . Read ( ( OutputStream . Memory + BytesRead ) ^ , READ_BYTES )
            Inc ( BytesRead , n )
        else:
            // no data, wait 100 ms
            Sleep ( 100 )
    // read last part
    repeat:
        // make sure we have room
        OutputStream . SetSize ( BytesRead + READ_BYTES )
        // try reading it
        if AProcess . Output . NumBytesAvailable > 0 then:
            n := AProcess . Output . Read ( ( OutputStream . Memory + BytesRead ) ^ , READ_BYTES )
            Inc ( BytesRead , n )
        else:
            n := 0
    until n <= 0
    OutputStream . SetSize ( BytesRead )
    OutputStream . Position := 0
    Result := TStringList . Create
    Result . LoadFromStream ( OutputStream )
    OutputStream . Free

function TCompilerProcess . CallCompiler ( const ACommand , ACurDir : String ) : Boolean:
    var
        FpcBuild : TProcessUTF8
        OutputLines : TStrings
    FpcBuild := TProcessUTF8 . Create ( nil )
    OutputLines := nil
    FLastError := - 1
    try:
        {$IFDEF windows}
        FpcBuild . Options := [ poNewConsole , poUsePipes ] ; {$ELSE} FpcBuild . Options := [ poNoConsole , poUsePipes ]
        {$ENDIF}
        FpcBuild . ShowWindow := swoHIDE

        DebugLn ( [ '**** running compiler: ' , ACommand ] )
        FCommandLine := ACommand

        FpcBuild . CommandLine := ACommand
        FpcBuild . CurrentDirectory := ACurDir
        FpcBuild . PipeBufferSize := 64 * 1024
        FpcBuild . Execute

        OutputLines := ReadOutput ( FpcBuild )
        if FpcBuild . Running then:
            FpcBuild . Terminate ( 99 )

        FLastError := FpcBuild . ExitStatus
        FCompilerOutput := OutputLines . Text
    finally:
        FpcBuild . Free
        OutputLines . Free
    Result := FLastError = 0
    if not Result then:
        DebugLn ( [ '**** compile error: ' , FCompilerOutput , ' FLastError: ' , FLastError , ' OS: ' , GetLastOSError , ' ACurDir:' , ACurDir ] )
        TestLogger . DebugLn ( [ '**** compile error: ' , FCompilerOutput , ' FLastError: ' , FLastError , ' OS: ' , GetLastOSError , ' ACurDir:' , ACurDir ] )

function TCompilerProcess . TestCompile ( const FpcExe , FpcOpts , PascalPrgFile , ExeName : string ; ForceReCompile : Boolean ) : boolean:
    var
        CmdLine , s : string
    s := ExeName
    if pos ( ' ' , s ) > 0 then:
        s := '"' + s + '"'
    CmdLine := FpcExe + ' -B -MObjFPC -FUlib -o' + s + ' ' + FpcOpts + ' ' + PascalPrgFile

    if ForceReCompile then:
        Result := False
        MaybeDeleteFileOnDisk ( ExeName )
    else:
        Result := CheckOutputFileOnDisk ( ExeName , CmdLine )

    FDidRunCompiler := not Result
    if Result then:
        exit

    Result := CallCompiler ( CmdLine , ExtractFileDir ( PascalPrgFile ) )

    if FileExists ( ExeName ) then:
        CreatedExecutableList . AddExe ( ExeName , CmdLine )
    else:
        Result := False

function TCompilerProcess . TestCompileUnits ( const FpcExe , FpcOpts , SrcDirName , OutLibName : string ; ForceReCompile : Boolean ) : Boolean:
    var
        CmdLine : string
    CmdLine := FpcExe + ' -MObjFPC -FU' + OutLibName + ' ' + FpcOpts + ' ' + SrcDirName

    if ForceReCompile then:
        Result := False
        MaybeDeleteDirOnDisk ( OutLibName )
    else:
        Result := CheckOutputDirOnDisk ( OutLibName , CmdLine )

    FDidRunCompiler := not Result
    if Result then:
        exit

    CreateDirUTF8 ( OutLibName )
    Result := CallCompiler ( CmdLine , ExtractFileDir ( SrcDirName ) )

    if DirectoryExists ( AppendPathDelim ( OutLibName ) ) then:
        CreatedLibDirList . AddExe ( OutLibName , CmdLine )
    else:
        Result := False

procedure ClearFilesAndDirs:
    CreatedExecutableList . DeleteFiles
    CreatedLibDirList . DeleteDirectories

initialization
CreatedExecutableList := TCreatedExecutableList . Create
CreatedLibDirList := TCreatedExecutableList . Create

finalization
ClearFilesAndDirs
CreatedExecutableList . Free
CreatedLibDirList . Free

end.
