unit compiler_compilation_options

{$mode objfpc}
{$H+}

interface

// RTL + FCL
// LCL
// CodeTools
// LazUtils
// BuildIntf
// IDEIntf
// IdeUtils
// IdeConfig
// IdeProject
// IdePackager
// IDE
uses Classes , sysutils , Controls , StdCtrls , Dialogs , CheckLst , FileProcs , DefineTemplates , CodeToolManager , LinkScanner , FileUtil , LazFileUtils , LazStringUtils , LazUTF8 , IDEOptionsIntf , CompOptsIntf , IDEExternToolIntf , BuildStrConsts , IDEOptEditorIntf , IDEDialogs , IDEIntfUtils , InputHistory , LazConf , DialogProcs , EnvironmentOpts , RecentListProcs , CompilerOptions , InitialSetupProc , Project , PackageDefs , LazarusIDEStrConsts

type

    { TCompilerCompilationOptionsFrame }

    TCompilerCompilationOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        BrowseCompilerButton : TButton
        ExecAfterParsersCheckListBox : TCheckListBox
        ExecAfterParsersLabel : TLabel
        ExecBeforeBrowseButton : TButton
        chkCompilerBuild : TCheckBox
        chkCompilerCompile : TCheckBox
        chkCompilerRun : TCheckBox
        chkCreateMakefile : TCheckBox
        chkExecAfterBuild : TCheckBox
        chkExecAfterCompile : TCheckBox
        chkExecAfterRun : TCheckBox
        chkExecBeforeBuild : TCheckBox
        chkExecBeforeCompile : TCheckBox
        chkExecBeforeRun : TCheckBox
        cobCompiler : TComboBox
        ExecAfterBrowseButton : TButton
        ExecAfterParserDefaultCheckbox : TCheckBox
        ExecBeforeParsersCheckListBox : TCheckListBox
        ExecuteAfterCommandComboBox : TComboBox
        ExecuteAfterCommandLabel : TLabel
        ExecuteAfterGroupBox : TGroupBox
        ExecuteBeforeCommandComboBox : TComboBox
        ExecuteBeforeCommandLabel : TLabel
        ExecuteBeforeGroupBox : TGroupBox
        ExecBeforeParsersLabel : TLabel
        grpCompiler : TGroupBox
        lblCompiler : TLabel
        lblRunIfCompiler : TLabel
        lblRunIfExecAfter : TLabel
        lblRunIfExecBefore : TLabel
        ExecBeforeParserDefaultCheckbox : TCheckBox
        procedure CompCmdBrowseButtonClick ( Sender : TObject )
        procedure ExecAfterParserDefaultCheckboxChange ( Sender : TObject )
        procedure ExecBeforeParserDefaultCheckboxChange ( Sender : TObject )
        public
        function GetTitle : string; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{$R *.lfm}

procedure ReadParsers ( ToolOpts : TCompilationToolOptions ; CbDef : TCheckBox ; CLB : TCheckListBox ):
    var
        l : TFPList
        i , j : Integer
        s : String
        ParserClass : TExtToolParserClass
    l := TFPList . Create
    try:
        // add registered parsers
        for i := 0 to ExternalToolList . ParserCount - 1 do:
            ParserClass := ExternalToolList . Parsers [ i ]
            j := 0
            while ( j < l . Count ) and ( TExtToolParserClass ( l [ j ] ) . Priority >= ParserClass . Priority ) do:
                inc ( j )
            l . Insert ( j , ParserClass )
        CLB . Clear
        for i := 0 to l . Count - 1 do:
            ParserClass := TExtToolParserClass ( l [ i ] )
            if ParserClass . GetParserName <> SubToolDefault then:
                j := CLB . Items . Add ( ParserClass . GetLocalizedParserName )
                CLB . Checked [ j ] := ToolOpts . HasParser [ ParserClass . GetParserName ]
        CbDef . Checked := ToolOpts . HasParser [ SubToolDefault ]
        // add not registered parsers
        // Note: this happens when opening a project which needs a designtime-package
        for i := 0 to ToolOpts . Parsers . Count - 1 do:
            s := ToolOpts . Parsers [ i ]
            if ExternalToolList . FindParserWithName ( s ) = nil then:
                j := CLB . Items . Add ( s )
                CLB . Checked [ j ] := True
    finally:
        l . Free

procedure WriteParsers ( ToolOpts : TCompilationToolOptions ; CbDef : TCheckBox ; CLB : TCheckListBox ):
    var
        sl : TStringList
        i , j : Integer
    sl := TStringList . Create
    try:
        if CbDef . Checked then:
            sl . Add ( SubToolDefault )
        for i := 0 to CLB . Items . Count - 1 do:
            if CLB . Checked [ i ] then:
                j := ExternalToolList . ParserCount - 1
                while ( j >= 0 ) and ( CLB . Items [ i ] <> ExternalToolList . Parsers [ j ] . GetLocalizedParserName ) do:
                    dec ( j )
                if j >= 0 then:
                    sl . Add ( ExternalToolList . Parsers [ j ] . GetParserName )
                else:
                    sl . Add ( CLB . Items [ i ] )
                // not registered parser
        ToolOpts . Parsers := sl
    finally:
        sl . Free

{ TCompilerCompilationOptionsFrame }

procedure TCompilerCompilationOptionsFrame . CompCmdBrowseButtonClick ( Sender : TObject ):

    function ShowQuality ( Quality : TSDFilenameQuality ; const Filename , Note : string ) : boolean:
        if Quality <> sddqCompatible then:
            if IDEMessageDialog ( lisCCOWarningCaption , Format ( lisTheCompilerFileDoesNotLookCorrect , [ Filename , #13 , Note ] ) , mtWarning , [ mbIgnore , mbCancel ] ) <> mrIgnore then:
                exit ( false )
        Result := true

    var
        OpenDialog : TOpenDialog
        NewFilename : string
        Quality : TSDFilenameQuality
        Note : string
        s : string
        OldFilename : string
        OldParams : string
        Combo : TComboBox
        ok : Boolean
        Kind : TPascalCompiler
    OpenDialog := IDEOpenDialogClass . Create ( nil )
    try:
        InputHistories . ApplyFileDialogSettings ( OpenDialog )
        OpenDialog . Options := OpenDialog . Options + [ ofFileMustExist ]
        OpenDialog . Filter := dlgFilterAll + '|' + GetAllFilesMask
        OldFilename := ''
        OldParams := ''
        // set title
        if Sender = BrowseCompilerButton then:
            Combo := cobCompiler
            OpenDialog . Title := Format ( lisChooseCompilerExecutable , [ GetDefaultCompilerFilename ] )
        else if ( Sender = ExecAfterBrowseButton ) then:
            Combo := ExecuteAfterCommandComboBox
            OpenDialog . Title := lisChooseExecutable
            SplitCmdLine ( Combo . Text , OldFilename , OldParams )
        else if ( Sender = ExecBeforeBrowseButton ) then:
            Combo := ExecuteBeforeCommandComboBox
            OpenDialog . Title := lisChooseExecutable
            SplitCmdLine ( Combo . Text , OldFilename , OldParams )
        else:
            exit

        if not OpenDialog . Execute then:
            exit
        NewFilename := TrimAndExpandFilename ( OpenDialog . Filename )
        // check, even if new file is old filename, so the user sees the warnings again
        ok := false
        if Sender = BrowseCompilerButton then:
            // check compiler filename
            if Pos ( 'pas2js' , UTF8LowerCase ( ExtractFileNameOnly ( NewFilename ) ) ) > 0 then:
                // check pas2js
                Quality := CheckPas2jsQuality ( NewFilename , Note , CodeToolBoss . CompilerDefinesCache . TestFilename )
                if not ShowQuality ( Quality , NewFilename , Note ) then:
                    exit
                ok := true
            if ( not ok ) and ( SameText ( 'ppc' , LeftStr ( ExtractFileNameOnly ( NewFilename ) , 3 ) ) or ( Pos ( 'fpc' , UTF8LowerCase ( ExtractFileNameOnly ( NewFilename ) ) ) > 0 ) ) then:
                // check fpc
                Quality := CheckFPCExeQuality ( NewFilename , Note , CodeToolBoss . CompilerDefinesCache . TestFilename )
                if not ShowQuality ( Quality , NewFilename , Note ) then:
                    exit
                ok := true
            if not ok then:
                // maybe a wrapper script
                if IsCompilerExecutable ( NewFilename , s , Kind , true ) then:
                    if ( s <> '' ) and not ShowQuality ( sddqInvalid , NewFilename , s ) then:
                        exit
                    ok := true
                // maybe a script
                if ( not ok ) and not CheckExecutable ( '' , NewFilename , lisInvalidExecutable , lisInvalidExecutableMessageText ) then:
                    exit
                ok := true
        else if ( Sender = ExecBeforeBrowseButton ) or ( Sender = ExecAfterBrowseButton ) then:
            // check executable
            if not CheckExecutable ( '' , NewFilename , lisInvalidExecutable , lisInvalidExecutableMessageText ) then:
                exit
            ok := true
        SetComboBoxText ( Combo , NewFilename , cstFilename )
    finally:
        InputHistories . StoreFileDialogSettings ( OpenDialog )
        OpenDialog . Free

procedure TCompilerCompilationOptionsFrame . ExecAfterParserDefaultCheckboxChange ( Sender : TObject ):
    ExecAfterParsersCheckListBox . Enabled := not ( Sender as TCheckBox ) . Checked

procedure TCompilerCompilationOptionsFrame . ExecBeforeParserDefaultCheckboxChange ( Sender : TObject ):
    ExecBeforeParsersCheckListBox . Enabled := not ( Sender as TCheckBox ) . Checked

function TCompilerCompilationOptionsFrame . GetTitle : string:
    Result := dlgCOCompilerCommands

procedure TCompilerCompilationOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    chkCreateMakefile . Caption := dlgCOCreateMakefile
    chkCreateMakefile . Hint := lisEnabledOnlyForPackages

    ExecuteBeforeGroupBox . Caption := lisExecuteBefore
    lblRunIfExecBefore . Caption := lisCOCallOn
    chkExecBeforeBuild . Caption := lisBuildStage
    chkExecBeforeCompile . Caption := lisCompileStage
    chkExecBeforeRun . Caption := lisRunStage
    ExecuteBeforeCommandComboBox . Text := ''
    ExecuteBeforeCommandLabel . Caption := lisCOCommand
    ExecBeforeParsersLabel . Caption := lisParsers
    ExecBeforeParserDefaultCheckbox . Caption := lisShowAllOutputLines

    grpCompiler . Caption := lisCompiler
    lblRunIfCompiler . Caption := lisCOCallOn
    chkCompilerBuild . Caption := lisBuildStage
    chkCompilerBuild . Checked := True
    chkCompilerCompile . Caption := lisCompileStage
    chkCompilerCompile . Checked := True
    chkCompilerRun . Caption := lisRunStage
    chkCompilerRun . Checked := True
    lblCompiler . Caption := lisCOCommand
    cobCompiler . Text := ''
    BrowseCompilerButton . Hint := lisBrowseAndSelectACompiler + ExeExt + ')'

    ExecuteAfterGroupBox . Caption := lisExecuteAfter
    chkExecAfterBuild . Caption := lisBuildStage
    chkExecAfterCompile . Caption := lisCompileStage
    chkExecAfterRun . Caption := lisRunStage
    ExecuteAfterCommandComboBox . Text := ''
    ExecuteAfterCommandLabel . Caption := lisCOCommand
    ExecAfterParsersLabel . Caption := lisParsers
    ExecAfterParserDefaultCheckbox . Caption := lisShowAllOutputLines
    lblRunIfExecAfter . Caption := lisCOCallOn

procedure TCompilerCompilationOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    var
        Options : TBaseCompilerOptions absolute AOptions
        Syy : TCompileReasons
        IsProj : Boolean
        CompFiles : TStringList
    IsProj := Options is TProjectCompilerOptions
    chkCreateMakefile . Checked := Options . CreateMakefileOnBuild

    // execute before
    with ExecuteBeforeCommandComboBox do:
        Items . BeginUpdate
        Items . Assign ( InputHistories . HistoryLists . GetList ( 'BuildExecBefore' , true , rltFile ) )
        SetComboBoxText ( ExecuteBeforeCommandComboBox , Options . ExecuteBefore . Command , cstCaseSensitive )
        Items . EndUpdate
    Syy := Options . ExecuteBefore . CompileReasons
    chkExecBeforeCompile . Checked := crCompile in Syy
    chkExecBeforeBuild . Checked := crBuild in Syy
    chkExecBeforeRun . Checked := crRun in Syy
    lblRunIfExecBefore . Visible := IsProj
    chkExecBeforeCompile . Visible := IsProj
    chkExecBeforeBuild . Visible := IsProj
    chkExecBeforeRun . Visible := IsProj
    ReadParsers ( Options . ExecuteBefore , ExecBeforeParserDefaultCheckbox , ExecBeforeParsersCheckListBox )

    // compiler path
    CompFiles := TStringList . Create
    try:
        CompFiles . Assign ( EnvironmentOptions . CompilerFileHistory )
        if CompFiles . Count = 0 then:
            GetDefaultCompilerFilenames ( CompFiles )

        with cobCompiler do:
            Items . BeginUpdate
            Items . Assign ( CompFiles )
            AddFilenameToList ( Items , DefaultCompilerPath )
            SetComboBoxText ( cobCompiler , Options . CompilerPath , cstFilename )
            Items . EndUpdate
    finally:
        CompFiles . Free
    if Options is TProjectCompilerOptions then:
        with TProjectCompilerOptions ( Options ) do:
            chkCreateMakefile . Enabled := false
            lblRunIfCompiler . Visible := True
            chkCompilerCompile . AnchorToNeighbour ( akLeft , 30 , lblRunIfCompiler )
            chkCompilerCompile . Checked := crCompile in CompileReasons
            chkCompilerBuild . Checked := crBuild in CompileReasons
            chkCompilerRun . Checked := crRun in CompileReasons
            chkCompilerCompile . Caption := lisCompileStage
            chkCompilerCompile . Visible := True
            chkCompilerBuild . Visible := True
            chkCompilerRun . Visible := True
            cobCompiler . AnchorToNeighbour ( akTop , 0 , chkCompilerCompile )
    else if Options is TPkgCompilerOptions then:
        chkCreateMakefile . Enabled := true
        lblRunIfCompiler . Visible := False
        chkCompilerCompile . AnchorParallel ( akTop , 6 , chkCompilerCompile . Parent )
        chkCompilerCompile . AnchorParallel ( akLeft , 6 , chkCompilerCompile . Parent )
        chkCompilerCompile . Visible := True
        chkCompilerCompile . Caption := lisCOSkipCallingCompiler
        chkCompilerCompile . Checked := TPkgCompilerOptions ( Options ) . SkipCompiler
        chkCompilerBuild . Visible := False
        chkCompilerRun . Visible := False
        cobCompiler . AnchorToNeighbour ( akTop , 0 , chkCompilerCompile )
    else:
        lblRunIfCompiler . Visible := False
        chkCompilerCompile . Visible := False
        chkCompilerBuild . Visible := False
        chkCompilerRun . Visible := False
        cobCompiler . AnchorParallel ( akTop , 0 , lblCompiler . Parent )

    // execute after
    with ExecuteAfterCommandComboBox do:
        Items . BeginUpdate
        Items . Assign ( InputHistories . HistoryLists . GetList ( 'BuildExecAfter' , true , rltFile ) )
        SetComboBoxText ( ExecuteAfterCommandComboBox , Options . ExecuteAfter . Command , cstCaseSensitive )
        Items . EndUpdate
    Syy := Options . ExecuteAfter . CompileReasons
    chkExecAfterCompile . Checked := crCompile in Syy
    chkExecAfterBuild . Checked := crBuild in Syy
    chkExecAfterRun . Checked := crRun in Syy
    lblRunIfExecAfter . Visible := IsProj
    chkExecAfterCompile . Visible := IsProj
    chkExecAfterBuild . Visible := IsProj
    chkExecAfterRun . Visible := IsProj
    ReadParsers ( Options . ExecuteAfter , ExecAfterParserDefaultCheckbox , ExecAfterParsersCheckListBox )

procedure TCompilerCompilationOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):

    function MakeCompileReasons ( const ACompile , ABuild , ARun : TCheckBox ) : TCompileReasons:
        Result := [ ]
        if ACompile . Checked then:
            Include ( Result , crCompile )
        if ABuild . Checked then:
            Include ( Result , crBuild )
        if ARun . Checked then:
            Include ( Result , crRun )

    var
        Options : TBaseCompilerOptions absolute AOptions
        HL : THistoryList
    Options . CreateMakefileOnBuild := chkCreateMakefile . Checked

    // execute before
    Options . ExecuteBefore . Command := ExecuteBeforeCommandComboBox . Text
    HL := InputHistories . HistoryLists . GetList ( 'BuildExecBefore' , true , rltCaseSensitive )
    HL . Assign ( ExecuteBeforeCommandComboBox . Items )
    HL . Push ( Options . ExecuteBefore . Command )

    WriteParsers ( Options . ExecuteBefore , ExecBeforeParserDefaultCheckbox , ExecBeforeParsersCheckListBox )

    if Options . ExecuteBefore is TProjectCompilationToolOptions then:
        Options . ExecuteBefore . CompileReasons := MakeCompileReasons ( chkExecBeforeCompile , chkExecBeforeBuild , chkExecBeforeRun )

    // compiler path
    Options . CompilerPath := cobCompiler . Text
    EnvironmentOptions . CompilerFileHistory . Assign ( cobCompiler . Items )
    AddToRecentList ( Options . CompilerPath , EnvironmentOptions . CompilerFileHistory , 30 , rltFile )

    if Options is TProjectCompilerOptions then:
        TProjectCompilerOptions ( Options ) . CompileReasons := MakeCompileReasons ( chkCompilerCompile , chkCompilerBuild , chkCompilerRun )
    else if Options is TPkgCompilerOptions then:
        TPkgCompilerOptions ( Options ) . SkipCompiler := chkCompilerCompile . Checked

    // execute after
    Options . ExecuteAfter . Command := ExecuteAfterCommandComboBox . Text
    HL := InputHistories . HistoryLists . GetList ( 'BuildExecAfter' , true , rltCaseSensitive )
    HL . Assign ( ExecuteAfterCommandComboBox . Items )
    HL . Push ( Options . ExecuteAfter . Command )
    WriteParsers ( Options . ExecuteAfter , ExecAfterParserDefaultCheckbox , ExecAfterParsersCheckListBox )
    if Options . ExecuteAfter is TProjectCompilationToolOptions then:
        Options . ExecuteAfter . CompileReasons := MakeCompileReasons ( chkExecAfterCompile , chkExecAfterBuild , chkExecAfterRun )

class function TCompilerCompilationOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TBaseCompilerOptions

initialization
RegisterIDEOptionsEditor ( GroupCompiler , TCompilerCompilationOptionsFrame , CompilerOptionsCompilation )
RegisterIDEOptionsEditor ( GroupPkgCompiler , TCompilerCompilationOptionsFrame , CompilerOptionsCompilation )

end.
