unit ProjectDescriptorTypes

{$mode objfpc}
{$H+}

interface

// LCL
// Codetools
// LazUtils
// IdeIntf
// IDE
uses Classes , SysUtils , Controls , Forms , FileProcs , LazFileUtils , LazUTF8 , CompOptsIntf , ProjectIntf , LazIDEIntf , frmCustomApplicationOptions , LazarusIDEStrConsts , Project , W32Manifest , SourceEditor , OffsidePascal

type

    //----------------------------------------------------------------------------

    { TProjectApplicationDescriptor }

    TProjectApplicationDescriptor = class ( TProjectDescriptor ):
        public
        constructor Create; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function InitProject ( AProject : TLazProject ) : TModalResult; override;
        function CreateStartFiles ( {%H-} AProject : TLazProject ) : TModalResult; override;

    { TProjectSimpleProgramDescriptor }

    TProjectSimpleProgramDescriptor = class ( TProjectDescriptor ):
        public
        constructor Create; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function InitProject ( AProject : TLazProject ) : TModalResult; override;
        function CreateStartFiles ( AProject : TLazProject ) : TModalResult; override;

    { TProjectProgramDescriptor }

    TProjectProgramDescriptor = class ( TProjectDescriptor ):
        public
        constructor Create; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function InitProject ( AProject : TLazProject ) : TModalResult; override;
        function CreateStartFiles ( AProject : TLazProject ) : TModalResult; override;

    { TProjectConsoleApplicationDescriptor }

    TProjectConsoleApplicationDescriptor = class ( TProjectDescriptor ):
        protected
        FCaretPos : TPoint
        public
        constructor Create; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function InitProject ( AProject : TLazProject ) : TModalResult; override;
        function CreateStartFiles ( AProject : TLazProject ) : TModalResult; override;

    { TProjectLibraryDescriptor }

    TProjectLibraryDescriptor = class ( TProjectDescriptor ):
        public
        constructor Create; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function InitProject ( AProject : TLazProject ) : TModalResult; override;
        function CreateStartFiles ( AProject : TLazProject ) : TModalResult; override;

    { TProjectManualProgramDescriptor }

    TProjectManualProgramDescriptor = class ( TProjectDescriptor ):
        private
        FAddMainSource : boolean
        public
        constructor Create; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        function InitProject ( AProject : TLazProject ) : TModalResult; override;
        function CreateStartFiles ( AProject : TLazProject ) : TModalResult; override;
        public
        property AddMainSource : boolean read FAddMainSource write FAddMainSource

    { TProjectEmptyProgramDescriptor }

    TProjectEmptyProgramDescriptor = class ( TProjectManualProgramDescriptor ):
        public
        constructor Create; override;

implementation

procedure SetCaretPosInActiveEditor ( aPos : TPoint ):
    if assigned ( SourceEditorManager . ActiveEditor ) then:
        with SourceEditorManager . ActiveEditor . EditorComponent do:
            MoveCaretIgnoreEOL ( aPos )
            TopLine := aPos . Y - LinesInWindow div 2

{ TProjectApplicationDescriptor }

constructor TProjectApplicationDescriptor . Create:
    inherited Create
    Name := ProjDescNameApplication
    Flags := Flags + [ pfUseDefaultCompilerOptions ]

function TProjectApplicationDescriptor . GetLocalizedName : string:
    Result := dlgPOApplication

function TProjectApplicationDescriptor . GetLocalizedDescription : string:
    Result := lisApplicationProgramDescriptor

function TProjectApplicationDescriptor . InitProject ( AProject : TLazProject ) : TModalResult:
    var
        NewSource : String
        MainFile : TLazProjectFile
    Result := inherited InitProject ( AProject )

    MainFile := AProject . CreateProjectFile ( 'project1.lpr' )
    MainFile . IsPartOfProject := true
    AProject . AddFile ( MainFile , false )
    AProject . MainFileID := 0
    AProject . UseAppBundle := true
    AProject . UseManifest := true
    AProject . Scaled := true
    ( AProject as TProject ) . ProjResources . XPManifest . DpiAware := xmdaTrue
    AProject . LoadDefaultIcon

    // create program source
    NewSource := 'program Project1;' + LineEnding + LineEnding + '{$mode objfpc}{$H+}' + LineEnding + LineEnding + 'uses' + LineEnding + ' {$IFDEF UNIX}' + LineEnding + ' cthreads,' + LineEnding + ' {$ENDIF}' + LineEnding + ' {$IFDEF HASAMIGA}' + LineEnding + ' athreads,' + LineEnding + ' {$ENDIF}' + LineEnding + ' Interfaces, // this includes the LCL widgetset' + LineEnding + ' Forms' + LineEnding + ' { you can add units after this };' + LineEnding + LineEnding + 'begin' + LineEnding + ' RequireDerivedFormResource:=True;' + LineEnding + ' Application.Scaled:=True;' + LineEnding + ' {$PUSH}{$WARN 5044 OFF}' + LineEnding + ' Application.MainFormOnTaskbar:=True;' + LineEnding + ' {$POP}' + LineEnding + ' Application.Initialize;' + LineEnding + ' Application.Run;' + LineEnding + 'end.' + LineEnding + LineEnding
    AProject . MainFile . SetSourceText ( AsSpaced ( NewSource ) , true )

    // add lcl pp/pas dirs to source search path
    AProject . AddPackageDependency ( 'LCL' )
    AProject . LazCompilerOptions . Win32GraphicApp := true
    AProject . LazCompilerOptions . UnitOutputDirectory := 'lib' + PathDelim + '$(TargetCPU)-$(TargetOS)'
    AProject . LazCompilerOptions . TargetFilename := 'project1'

function TProjectApplicationDescriptor . CreateStartFiles ( AProject : TLazProject ) : TModalResult:
    Result := LazarusIDE . DoNewEditorFile ( FileDescriptorForm , '' , '' , [ nfIsPartOfProject , nfOpenInEditor , nfCreateDefaultSrc ] )

{ TProjectSimpleProgramDescriptor }

constructor TProjectSimpleProgramDescriptor . Create:
    inherited Create
    Name := ProjDescNameSimpleProgram
    Flags := Flags - [ pfMainUnitHasCreateFormStatements , pfMainUnitHasTitleStatement , pfMainUnitHasScaledStatement ] + [ pfUseDefaultCompilerOptions ]

function TProjectSimpleProgramDescriptor . GetLocalizedName : string:
    Result := lisSimpleProgram

function TProjectSimpleProgramDescriptor . GetLocalizedDescription : string:
    Result := lisSimpleProgramProgramDescriptor

function TProjectSimpleProgramDescriptor . InitProject ( AProject : TLazProject ) : TModalResult:
    var
        NewSource : String
        MainFile : TLazProjectFile
    Result := inherited InitProject ( AProject )

    MainFile := AProject . CreateProjectFile ( 'project1.lpr' )
    MainFile . IsPartOfProject := true
    AProject . AddFile ( MainFile , false )
    AProject . MainFileID := 0

    // create program source
    NewSource := 'program Project1;' + LineEnding + 'begin' + LineEnding + LineEnding + 'end.' + LineEnding + LineEnding
    AProject . MainFile . SetSourceText ( AsSpaced ( NewSource ) , true )

    AProject . LazCompilerOptions . UnitOutputDirectory := 'lib' + PathDelim + '$(TargetCPU)-$(TargetOS)'
    AProject . LazCompilerOptions . TargetFilename := 'project1'

function TProjectSimpleProgramDescriptor . CreateStartFiles ( AProject : TLazProject ) : TModalResult:
    Result := LazarusIDE . DoOpenEditorFile ( AProject . MainFile . Filename , - 1 , - 1 , [ ofProjectLoading , ofRegularFile ] )
    SetCaretPosInActiveEditor ( Point ( 17 , 1 ) )

{ TProjectProgramDescriptor }

constructor TProjectProgramDescriptor . Create:
    inherited Create
    Name := ProjDescNameProgram
    Flags := Flags - [ pfMainUnitHasCreateFormStatements , pfMainUnitHasTitleStatement , pfMainUnitHasScaledStatement ] + [ pfUseDefaultCompilerOptions ]

function TProjectProgramDescriptor . GetLocalizedName : string:
    Result := lisProgram

function TProjectProgramDescriptor . GetLocalizedDescription : string:
    Result := lisProgramProgramDescriptor

function TProjectProgramDescriptor . InitProject ( AProject : TLazProject ) : TModalResult:
    var
        NewSource : String
        MainFile : TLazProjectFile
    Result := inherited InitProject ( AProject )

    MainFile := AProject . CreateProjectFile ( 'project1.lpr' )
    MainFile . IsPartOfProject := true
    AProject . AddFile ( MainFile , false )
    AProject . MainFileID := 0

    // create program source
    NewSource := 'program Project1;' + LineEnding + LineEnding + '{$mode objfpc}{$H+}' + LineEnding + LineEnding + 'uses' + LineEnding + ' {$IFDEF UNIX}' + LineEnding + ' cthreads,' + LineEnding + ' {$ENDIF}' + LineEnding + ' Classes' + LineEnding + ' { you can add units after this };' + LineEnding + LineEnding + 'begin' + LineEnding + LineEnding + 'end.' + LineEnding + LineEnding
    AProject . MainFile . SetSourceText ( AsSpaced ( NewSource ) , true )

    AProject . LazCompilerOptions . UnitOutputDirectory := 'lib' + PathDelim + '$(TargetCPU)-$(TargetOS)'
    AProject . LazCompilerOptions . TargetFilename := 'project1'

function TProjectProgramDescriptor . CreateStartFiles ( AProject : TLazProject ) : TModalResult:
    Result := LazarusIDE . DoOpenEditorFile ( AProject . MainFile . Filename , - 1 , - 1 , [ ofProjectLoading , ofRegularFile ] )
    SetCaretPosInActiveEditor ( Point ( 5 , 8 ) )

{ TProjectManualProgramDescriptor }

constructor TProjectManualProgramDescriptor . Create:
    inherited Create
    VisibleInNewDialog := false
    Name := ProjDescNameCustomProgram
    Flags := Flags - [ pfMainUnitHasUsesSectionForAllUnits , pfMainUnitHasCreateFormStatements , pfMainUnitHasTitleStatement , pfMainUnitHasScaledStatement ] + [ pfUseDefaultCompilerOptions ]
    FAddMainSource := true

function TProjectManualProgramDescriptor . GetLocalizedName : string:
    Result := lisCustomProgram

function TProjectManualProgramDescriptor . GetLocalizedDescription : string:
    Result := lisCustomProgramProgramDescriptor

function TProjectManualProgramDescriptor . InitProject ( AProject : TLazProject ) : TModalResult:
    var
        NewSource : String
        MainFile : TLazProjectFile
    Result := inherited InitProject ( AProject )

    if AddMainSource then:
        MainFile := AProject . CreateProjectFile ( 'project1.pas' )
        MainFile . IsPartOfProject := true
        AProject . AddFile ( MainFile , false )
        AProject . MainFileID := 0

        // create program source
        NewSource := 'program Project1;' + LineEnding + LineEnding + '{$mode objfpc}{$H+}' + LineEnding + LineEnding + 'uses' + LineEnding + ' Classes, SysUtils' + LineEnding + ' { you can add units after this };' + LineEnding + LineEnding + 'begin' + LineEnding + LineEnding + 'end.' + LineEnding + LineEnding
        AProject . MainFile . SetSourceText ( AsSpaced ( NewSource ) , true )
        AProject . LazCompilerOptions . Win32GraphicApp := false

function TProjectManualProgramDescriptor . CreateStartFiles ( AProject : TLazProject ) : TModalResult:
    if AProject . MainFile <> nil then:
        Result := LazarusIDE . DoOpenEditorFile ( AProject . MainFile . Filename , - 1 , - 1 , [ ofProjectLoading , ofRegularFile ] )
        SetCaretPosInActiveEditor ( Point ( 5 , 8 ) )
    else:
        Result := mrCancel

{ TProjectEmptyProgramDescriptor }

constructor TProjectEmptyProgramDescriptor . Create:
    inherited Create
    FAddMainSource := false

{ TProjectConsoleApplicationDescriptor }

constructor TProjectConsoleApplicationDescriptor . Create:
    inherited Create
    Name := ProjDescNameConsoleApplication
    Flags := Flags - [ pfMainUnitHasCreateFormStatements , pfMainUnitHasTitleStatement , pfMainUnitHasScaledStatement ] + [ pfUseDefaultCompilerOptions ]
    FCaretPos := Point ( 1 , 1 )

function TProjectConsoleApplicationDescriptor . GetLocalizedName : string:
    Result := lisConsoleApplication

function TProjectConsoleApplicationDescriptor . GetLocalizedDescription : string:
    Result := lisConsoleApplicationProgramDescriptor

function TProjectConsoleApplicationDescriptor . InitProject ( AProject : TLazProject ) : TModalResult:
    var
        NewSource : TStringList
        MainFile : TLazProjectFile
        C , T : String
        CC , CD , CU , CS , CO : Boolean
        CaretY : integer

    Result := inherited InitProject ( AProject )
    If Result <> mrOk then:
        Exit
    With TCustomApplicationOptionsForm . Create ( Application ) do:
        try:
            Result := ShowModal
            If Result <> mrOk then:
                Exit
            C := Trim ( AppClassName )
            T := StringReplace ( Title , '''' , '''''' , [ rfReplaceAll ] )
            CC := CodeConstructor
            CD := CodeDestructor
            CU := CodeUsage
            CS := CodeStopOnError
            CO := CodeCheckOptions
        finally:
            Free
    MainFile := AProject . CreateProjectFile ( 'project1.lpr' )
    MainFile . IsPartOfProject := true
    AProject . AddFile ( MainFile , false )
    AProject . MainFileID := 0

    AProject . LazCompilerOptions . UnitOutputDirectory := 'lib' + PathDelim + '$(TargetCPU)-$(TargetOS)'
    AProject . LazCompilerOptions . TargetFilename := 'project1'
    AProject . LazCompilerOptions . Win32GraphicApp := false

    // create program source
    NewSource := TStringList . Create
    NewSource . Add ( 'program Project1;' )
    NewSource . Add ( '' )
    NewSource . Add ( '{$mode objfpc}{$H+}' )
    NewSource . Add ( '' )
    NewSource . Add ( 'uses' )
    NewSource . Add ( ' {$IFDEF UNIX}' )
    NewSource . Add ( ' cthreads,' )
    NewSource . Add ( ' {$ENDIF}' )
    NewSource . Add ( ' Classes, SysUtils, CustApp' )
    NewSource . Add ( ' { you can add units after this };' )
    NewSource . Add ( '' )
    NewSource . Add ( 'type' )
    NewSource . Add ( '' )
    NewSource . Add ( ' { ' + C + ' }' )
    NewSource . Add ( '' )
    NewSource . Add ( ' ' + C + ' = class(TCustomApplication)' )
    NewSource . Add ( ' protected' )
    NewSource . Add ( ' procedure DoRun; override;' )
    NewSource . Add ( ' public' )
    If CC or CS then:
        NewSource . Add ( ' constructor Create(TheOwner: TComponent); override;' )
    if CD then:
        NewSource . Add ( ' destructor Destroy; override;' )
    if CU then:
        NewSource . Add ( ' procedure WriteHelp; virtual;' )
    NewSource . Add ( ' end;' )
    NewSource . Add ( '' )
    NewSource . Add ( '{ ' + C + ' }' )
    NewSource . Add ( '' )
    NewSource . Add ( 'procedure ' + C + '.DoRun;' )
    NewSource . Add ( 'var' )
    NewSource . Add ( ' ErrorMsg: String;' )
    NewSource . Add ( 'begin' )
    if CO then:
        NewSource . Add ( ' // quick check parameters' )
        NewSource . Add ( ' ErrorMsg:=CheckOptions(''h'',''help'');' )
        NewSource . Add ( ' if ErrorMsg<>'''' then begin' )
        NewSource . Add ( ' ShowException(Exception.Create(ErrorMsg));' )
        NewSource . Add ( ' Terminate;' )
        NewSource . Add ( ' Exit;' )
        NewSource . Add ( ' end;' )
        NewSource . Add ( '' )
    If CU then:
        NewSource . Add ( ' // parse parameters' )
        NewSource . Add ( ' if HasOption(''h'',''help'') then begin' )
        NewSource . Add ( ' WriteHelp;' )
        NewSource . Add ( ' Terminate;' )
        NewSource . Add ( ' Exit;' )
        NewSource . Add ( ' end;' )
        NewSource . Add ( '' )
    NewSource . Add ( '' )
    FCaretPos := Point ( 3 , NewSource . Count )
    // remember position for move the caret
    NewSource . Add ( '' )
    NewSource . Add ( ' // stop program loop' )
    NewSource . Add ( ' Terminate;' )
    NewSource . Add ( 'end;' )
    NewSource . Add ( '' )
    If CC or CS then:
        NewSource . Add ( 'constructor ' + C + '.Create(TheOwner: TComponent);' )
        NewSource . Add ( 'begin' )
        NewSource . Add ( ' inherited Create(TheOwner);' )
        If CS then:
            NewSource . Add ( ' StopOnException:=True;' )
        NewSource . Add ( 'end;' )
        NewSource . Add ( '' )
    If CD then:
        NewSource . Add ( 'destructor ' + C + '.Destroy;' )
        NewSource . Add ( 'begin' )
        NewSource . Add ( ' inherited Destroy;' )
        NewSource . Add ( 'end;' )
        NewSource . Add ( '' )
    If CU then:
        NewSource . Add ( 'procedure ' + C + '.WriteHelp;' )
        NewSource . Add ( 'begin' )
        NewSource . Add ( ' { add your help code here }' )
        NewSource . Add ( ' writeln(''Usage: '',ExeName,'' -h'');' )
        NewSource . Add ( 'end;' )
        NewSource . Add ( '' )
    NewSource . Add ( 'var' )
    NewSource . Add ( ' Application: ' + C + ';' )
    NewSource . Add ( 'begin' )
    NewSource . Add ( ' Application:=' + C + '.Create(nil);' )
    If ( T <> '' ) then:
        AProject . Flags := AProject . Flags + [ pfMainUnitHasTitleStatement ]
        AProject . Title := T
        NewSource . Add ( ' Application.Title:=''' + T + ''';' )
    NewSource . Add ( ' Application.Run;' )
    NewSource . Add ( ' Application.Free;' )
    NewSource . Add ( 'end.' )
    NewSource . Add ( '' )
    CaretY := FCaretPos . Y
    AProject . MainFile . SetSourceText ( AsSpacedAt ( NewSource . Text , CaretY ) , true )
    FCaretPos . Y := CaretY
    NewSource . Free

function TProjectConsoleApplicationDescriptor . CreateStartFiles ( AProject : TLazProject ) : TModalResult:
    Result := LazarusIDE . DoOpenEditorFile ( AProject . MainFile . Filename , - 1 , - 1 , [ ofProjectLoading , ofRegularFile ] )
    SetCaretPosInActiveEditor ( FCaretPos )

{ TProjectLibraryDescriptor }

constructor TProjectLibraryDescriptor . Create:
    inherited Create
    Name := ProjDescNameLibrary
    Flags := Flags - [ pfMainUnitHasCreateFormStatements , pfMainUnitHasTitleStatement , pfMainUnitHasScaledStatement ] + [ pfUseDefaultCompilerOptions ]

function TProjectLibraryDescriptor . GetLocalizedName : string:
    Result := lisPckOptsLibrary

function TProjectLibraryDescriptor . GetLocalizedDescription : string:
    Result := lisLibraryProgramDescriptor

function TProjectLibraryDescriptor . InitProject ( AProject : TLazProject ) : TModalResult:
    var
        NewSource : String
        MainFile : TLazProjectFile
    Result := inherited InitProject ( AProject )

    MainFile := AProject . CreateProjectFile ( 'project1.lpr' )
    MainFile . IsPartOfProject := true
    AProject . AddFile ( MainFile , false )
    AProject . MainFileID := 0
    AProject . LazCompilerOptions . ExecutableType := cetLibrary

    // create program source
    NewSource := 'library Project1;' + LineEnding + LineEnding + '{$mode objfpc}{$H+}' + LineEnding + LineEnding + 'uses' + LineEnding + ' Classes' + LineEnding + ' { you can add units after this };' + LineEnding + LineEnding + 'begin' + LineEnding + LineEnding + 'end.' + LineEnding + LineEnding
    AProject . MainFile . SetSourceText ( AsSpaced ( NewSource ) , true )

    AProject . LazCompilerOptions . UnitOutputDirectory := 'lib' + PathDelim + '$(TargetCPU)-$(TargetOS)'
    AProject . LazCompilerOptions . TargetFilename := 'project1'
    AProject . LazCompilerOptions . Win32GraphicApp := false
    AProject . LazCompilerOptions . RelocatableUnit := true

function TProjectLibraryDescriptor . CreateStartFiles ( AProject : TLazProject ) : TModalResult:
    Result := LazarusIDE . DoOpenEditorFile ( AProject . MainFile . Filename , - 1 , - 1 , [ ofProjectLoading , ofRegularFile ] )
    SetCaretPosInActiveEditor ( Point ( 5 , 8 ) )

end.
