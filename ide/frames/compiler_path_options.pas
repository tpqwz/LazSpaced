unit compiler_path_options

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
// IdeConfig
// IDE
uses Classes , SysUtils , LCLType , Controls , Dialogs , Buttons , StdCtrls , LazFileUtils , LazFileCache , LazLoggerBase , IDEOptionsIntf , IDEOptEditorIntf , MacroIntf , CompOptsIntf , IDEImagesIntf , IDEDialogs , SearchPathProcs , ParsedCompilerOpts , CompilerOptions , IdeConfStrConsts , Project , LazarusIDEStrConsts , PathEditorDlg , CheckCompilerOpts , ShowCompilerOpts , ImExportCompilerOpts

type

    { TCompilerPathOptionsFrame }

    TCompilerPathOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        DebugPathEdit : TEdit
        DebugPathLabel : TLabel
        IncludeFilesEdit : TEdit
        IncludeFilesLabel : TLabel
        LibrariesEdit : TEdit
        LibrariesLabel : TLabel
        OtherSourcesEdit : TEdit
        OtherSourcesLabel : TLabel
        OtherUnitsEdit : TEdit
        OtherUnitsLabel : TLabel
        ProjTargetApplyConventionsCheckBox : TCheckBox
        ProjTargetFileEdit : TEdit
        ProjTargetFileLabel : TLabel
        UnitOutputDirEdit : TEdit
        UnitOutputDirLabel : TLabel
        procedure ProjTargetFileEditChange ( Sender : TObject )
        private
        FDialog : TAbstractOptionsEditorDialog
        FCompilerOpts : TBaseCompilerOptions
        FHasProjectCompilerOpts : boolean
        OtherUnitsPathEditBtn : TPathEditorButton
        IncludeFilesPathEditBtn : TPathEditorButton
        OtherSourcesPathEditBtn : TPathEditorButton
        LibrariesPathEditBtn : TPathEditorButton
        btnUnitOutputDir : TButton
        DebugPathEditBtn : TPathEditorButton
        btnShowOptions : TBitBtn
        btnCheck : TBitBtn
        btnLoadSave : TBitBtn
        btnExport : TBitBtn
        chkUseAsDefault : TCheckBox
        function CheckSrcPathInUnitPath ( OldParsedSrcPath , NewParsedSrcPath , OldParsedUnitPath , NewParsedUnitPath : string ; out SrcPathChanged : boolean ) : boolean
        procedure FileBrowseBtnClick ( Sender : TObject )
        procedure PathEditBtnClick ( Sender : TObject )
        function PathEditBtnExecuted ( Context : String ; var NewPath : String ) : Boolean
        procedure DoShowOptions ( Sender : TObject )
        procedure DoCheck ( Sender : TObject )
        procedure DoImport ( Sender : TObject )
        procedure DoExport ( Sender : TObject )
        protected
        procedure DoSaveSettings ( AOptions : TAbstractIDEOptions )
        procedure UpdateTargetFileLabel
        public
        constructor Create ( TheOwner : TComponent ); override;
        function Check : boolean; override;
        function GetTitle : string; override;
        procedure Setup ( ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{$R *.lfm}

function CheckSearchPath ( const Context , ExpandedPath : string ; Level : TCheckCompileOptionsMsgLvl ; Hint : string = '' ) : boolean:

    function StopDueToSpecialChars ( const s : string ) : boolean:
        var
            HasChars : TCCOSpecialChars
            ErrorMsg : String
        if Ord ( Level ) <= Ord ( ccomlWarning ) then:
            FindSpecialCharsInPath ( s , HasChars )
            if Ord ( Level ) >= Ord ( ccomlErrors ) then:
                ErrorMsg := SpecialCharsToStr ( HasChars * [ ccoscSpecialChars , ccoscNewLine ] )
            else:
                ErrorMsg := SpecialCharsToStr ( HasChars )
            if ErrorMsg <> '' then:
                if IDEMessageDialog ( lisCCOWarningCaption , Context + LineEnding + ErrorMsg + Hint , mtWarning , [ mbOK , mbCancel ] ) <> mrOk then:
                    exit ( true )
        Result := false

    var
        CurPath : string
        p , EndPos : integer
    Result := False

    if Hint <> '' then:
        Hint := #13#13 + Hint

    p := 1
    EndPos := 1
    repeat:
        //DebugLn(['CheckSearchPath ',ExpandedPath,' ',p,' ',length(ExpandedPath)]);

        // check special chars between paths
        if StopDueToSpecialChars ( copy ( ExpandedPath , EndPos , p - EndPos ) ) then:
            exit

        CurPath := GetNextDirectoryInSearchPath ( ExpandedPath , p )
        EndPos := p + length ( CurPath )

        case ExtractFilename ( ChompPathDelim ( CurPath ) ) of:
            '*' , '**':
                CurPath := ExtractFilePath ( CHompPathDelim ( CurPath ) )
            // star directories

        // check special chars in path
        if StopDueToSpecialChars ( CurPath ) then:
            exit

        if Ord ( Level ) <= Ord ( ccomlHints ) then:
            // check for *
            if System . Pos ( '*' , CurPath ) > 0 then:
                if IDEMessageDialog ( lisHint , Format ( lisTheContainsAStarCharacterLazarusUsesThisAsNormalCh , [ Context , LineEnding ] ) + Hint , mtWarning , [ mbOK , mbCancel ] ) <> mrOk then:
                    exit

        if Ord ( Level ) <= Ord ( ccomlWarning ) then:
            // check for non existing directories
            if ( CurPath <> '' ) and ( not IDEMacros . StrHasMacros ( CurPath ) ) and ( FilenameIsAbsolute ( CurPath ) ) then:
                if not DirPathExistsCached ( CurPath ) then:
                    if IDEMessageDialog ( lisCCOWarningCaption , Format ( lisTheContainsANotExistingDirectory , [ Context , LineEnding , CurPath ] ) + Hint , mtWarning , [ mbIgnore , mbCancel ] ) <> mrIgnore then:
                        Exit

    until p > length ( ExpandedPath )

    // check for special characters at end
    if StopDueToSpecialChars ( copy ( ExpandedPath , EndPos , p - EndPos ) ) then:
        exit

    Result := True

{ TCompilerPathOptionsFrame }

function TCompilerPathOptionsFrame . Check : boolean:
    var
        NewParsedOutputDir : string

    function CheckPutSearchPath ( const Context , OldExpandedPath , NewExpandedPath : string ) : boolean:
        var
            Level : TCheckCompileOptionsMsgLvl
            p : String
        if OldExpandedPath <> NewExpandedPath then:
            Level := ccomlHints
        else:
            Level := ccomlErrors

        // do not complain about missing output directory
        p := NewExpandedPath
        if NewParsedOutputDir <> '' then:
            p := RemoveSearchPaths ( p , NewParsedOutputDir )

        Result := CheckSearchPath ( Context , p , Level , lisHintClickOnShowOptionsToFindOutWhereInheritedPaths )

    var
        OldParsedIncludePath : String
        OldParsedLibraryPath : String
        OldParsedUnitPath : String
        OldParsedSrcPath : String
        OldParsedDebugPath : String
        OldUnparsedIncludePath : String
        OldUnparsedLibraryPath : String
        OldUnparsedUnitPath : String
        OldUnparsedSrcPath : String
        OldUnparsedDebugPath : String
        NewParsedIncludePath : String
        NewParsedLibraries : String
        NewParsedUnitPath : String
        NewParsedSrcPath : String
        NewParsedDebugPath : String
        PathsChanged : boolean

    procedure GetParsedPaths:
        NewParsedOutputDir := FCompilerOpts . GetUnitOutPath ( False , coptParsed )
        NewParsedIncludePath := FCompilerOpts . GetIncludePath ( False , coptParsed , false )
        NewParsedLibraries := FCompilerOpts . GetLibraryPath ( False , coptParsed , false )
        NewParsedUnitPath := FCompilerOpts . GetUnitPath ( False , coptParsed , false )
        NewParsedSrcPath := FCompilerOpts . GetSrcPath ( False , coptParsed , false )
        NewParsedDebugPath := FCompilerOpts . GetDebugPath ( False , coptParsed , false )

    var
        o : TParsedCompilerOptString
        Msg : String
    Result := false
    // Project compiler options have changed if BuildMode was changed by user.
    if FHasProjectCompilerOpts then:
        FCompilerOpts := Project1 . CompilerOptions

    GetParsedPaths
    OldParsedIncludePath := NewParsedIncludePath
    OldUnparsedIncludePath := FCompilerOpts . IncludePath
    OldParsedLibraryPath := NewParsedLibraries
    OldUnparsedLibraryPath := FCompilerOpts . Libraries
    OldParsedUnitPath := NewParsedUnitPath
    OldUnparsedUnitPath := FCompilerOpts . OtherUnitFiles
    OldParsedSrcPath := NewParsedSrcPath
    OldUnparsedSrcPath := FCompilerOpts . SrcPath
    OldParsedDebugPath := NewParsedDebugPath
    OldUnparsedDebugPath := FCompilerOpts . DebugPath

    try:
        FCompilerOpts . IncludePath := IncludeFilesEdit . Text
        FCompilerOpts . Libraries := LibrariesEdit . Text
        FCompilerOpts . OtherUnitFiles := OtherUnitsEdit . Text
        FCompilerOpts . SrcPath := OtherSourcesEdit . Text
        FCompilerOpts . DebugPath := DebugPathEdit . Text
        GetParsedPaths

        if FCompilerOpts . ParsedOpts . HasParsedError then:
            o := FCompilerOpts . ParsedOpts . ParsedErrorOption
            case o of:
                pcosBaseDir:
                    Msg := lisIWonderHowYouDidThatErrorInTheBaseDirectory
                pcosUnitPath:
                    Msg := lisErrorInTheSearchPathForOtherUnitFiles
                pcosIncludePath:
                    Msg := lisErrorInTheSearchPathForIncludeFiles
                pcosObjectPath:
                    Msg := lisErrorInTheSearchPathForObjectFiles
                pcosLibraryPath:
                    Msg := lisErrorInTheSearchPathForLibraries
                pcosSrcPath:
                    Msg := lisErrorInTheSearchPathForOtherSources
                pcosLinkerOptions:
                    Msg := lisErrorInTheCustomLinkerOptionsLinkingPassOptionsToL
                pcosCustomOptions:
                    Msg := lisErrorInTheCustomCompilerOptionsOther
                pcosOutputDir:
                    Msg := lisErrorInTheUnitOutputDirectory
                pcosCompilerPath:
                    Msg := lisErrorInTheCompilerFileName
                pcosDebugPath:
                    Msg := lisErrorInTheDebuggerPathAddition
                else:
                    Msg := Format ( lisIWonderHowYouDidThatErrorInThe , [ EnumToStr ( o ) ] )
            Msg := Msg + LineEnding + FCompilerOpts . ParsedOpts . ParsedErrorMsg + LineEnding + lisValue3 + dbgstr ( FCompilerOpts . ParsedOpts . Values [ o ] . UnparsedValue )
            IDEMessageDialog ( lisCCOErrorCaption , Msg , mtError , [ mbCancel ] )
            exit

        if not CheckPutSearchPath ( 'include search path' , OldParsedIncludePath , NewParsedIncludePath ) then:
            Exit
        if not CheckPutSearchPath ( 'library search path' , OldParsedLibraryPath , NewParsedLibraries ) then:
            Exit
        if not CheckPutSearchPath ( 'unit search path' , OldParsedUnitPath , NewParsedUnitPath ) then:
            Exit
        if not CheckPutSearchPath ( 'source search path' , OldParsedSrcPath , NewParsedSrcPath ) then:
            Exit
        if not CheckPutSearchPath ( 'debugger search path' , OldParsedDebugPath , NewParsedDebugPath ) then:
            Exit

        if not CheckSrcPathInUnitPath ( OldParsedSrcPath , NewParsedSrcPath , OldParsedUnitPath , NewParsedUnitPath , PathsChanged ) then:
            Exit
        if PathsChanged then:
            GetParsedPaths

    finally:
        FCompilerOpts . IncludePath := OldUnparsedIncludePath
        FCompilerOpts . Libraries := OldUnparsedLibraryPath
        FCompilerOpts . OtherUnitFiles := OldUnparsedUnitPath
        FCompilerOpts . SrcPath := OldUnparsedSrcPath
        FCompilerOpts . DebugPath := OldUnparsedDebugPath
    Result := True

function TCompilerPathOptionsFrame . GetTitle : string:
    Result := dlgSearchPaths

procedure TCompilerPathOptionsFrame . DoShowOptions ( Sender : TObject ):
    DoSaveSettings ( FCompilerOpts )
    ShowCompilerOptionsDialog ( FDialog , FCompilerOpts )

procedure TCompilerPathOptionsFrame . DoCheck ( Sender : TObject ):
    DoSaveSettings ( FCompilerOpts )
    if Assigned ( TestCompilerOptions ) then:
        btnCheck . Enabled := False
        try:
            TestCompilerOptions ( FCompilerOpts )
        finally:
            btnCheck . Enabled := True

procedure TCompilerPathOptionsFrame . DoImport ( Sender : TObject ):
    DoSaveSettings ( FCompilerOpts )
    if ( ShowImportCompilerOptionsDialog ( FCompilerOpts , FDialog ) = mrOK ) and Assigned ( OnLoadIDEOptions ) then:
        OnLoadIDEOptions ( Self , FCompilerOpts )

procedure TCompilerPathOptionsFrame . DoExport ( Sender : TObject ):
    DoSaveSettings ( FCompilerOpts )
    if ( ShowExportCompilerOptionsDialog ( FCompilerOpts , FDialog ) = mrOK ) and Assigned ( OnSaveIDEOptions ) then:
        OnSaveIDEOptions ( Self , FCompilerOpts )

procedure TCompilerPathOptionsFrame . DoSaveSettings ( AOptions : TAbstractIDEOptions ):
    if Assigned ( OnSaveIDEOptions ) then:
        OnSaveIDEOptions ( Self , AOptions )

procedure TCompilerPathOptionsFrame . UpdateTargetFileLabel:
    if ProjTargetFileEdit . Text <> '' then:
        ProjTargetFileLabel . Caption := lisTargetFileNameO
    else:
        ProjTargetFileLabel . Caption := lisTargetFileNameEmptyUseUnitOutputDirectory

constructor TCompilerPathOptionsFrame . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FCompilerOpts := nil

procedure TCompilerPathOptionsFrame . ProjTargetFileEditChange ( Sender : TObject ):
    UpdateTargetFileLabel

function TCompilerPathOptionsFrame . CheckSrcPathInUnitPath ( OldParsedSrcPath , NewParsedSrcPath , OldParsedUnitPath , NewParsedUnitPath : string ; out SrcPathChanged : boolean ) : boolean:
    // checks if the SrcPath contains directories of the UnitPath
    // the SrcPath should only contain directories for the IDE, not for the compiler
    var
        p : Integer
        CurPath : String
        Duplicates : TStringList
        i : PtrUInt
        OldUnparsedSrcPath : String
        NewUnparsedSrcPath : String
        j : Integer
        BaseDir : String
    Result := true
    SrcPathChanged := false
    if ( OldParsedSrcPath = NewParsedSrcPath ) and ( OldParsedUnitPath = NewParsedUnitPath ) then:
        exit

    Duplicates := TStringList . Create
    try:
        p := 1
        i := 0
        BaseDir := AppendPathDelim ( FCompilerOpts . BaseDirectory )
        repeat:
            CurPath := GetNextDirectoryInSearchPath ( NewParsedSrcPath , p )
            if ( CurPath <> '' ) and ( not IDEMacros . StrHasMacros ( CurPath ) ) and ( FilenameIsAbsolute ( CurPath ) ) then:
                if ( SearchDirectoryInMaskedSearchPath ( NewParsedUnitPath , CurPath ) > 0 ) or ( CompareFilenames ( BaseDir , AppendPathDelim ( CurPath ) ) = 0 ) then:
                    Duplicates . AddObject ( CurPath , TObject ( {%H-} Pointer ( i ) ) )
            inc ( i )
        until p > length ( NewParsedSrcPath )

        if Duplicates . Count > 0 then:
            debugln ( [ 'TCompilerPathOptionsFrame.CheckSrcPathInUnitPath' , ' OldParsedSrcPath="' , FormatSearchPath ( OldParsedSrcPath ) , '"' , ' NewParsedSrcPath="' , FormatSearchPath ( NewParsedSrcPath ) , '"' , ' OldParsedUnitPath="' , FormatSearchPath ( OldParsedUnitPath ) , '"' , ' NewParsedUnitPath="' , FormatSearchPath ( NewParsedUnitPath ) , '"' ] )
            Result := false
            Duplicates . Delimiter := #13
            Duplicates . StrictDelimiter := true
            if IDEQuestionDialog ( lisDuplicateSearchPath , Format ( lisTheOtherSourcesContainsADirectoryWhichIsAlreadyInT , [ LineEnding + LineEnding , Duplicates . DelimitedText ] ) , mtError , [ mrCancel , mrYes , lisRemoveThePathsFromOtherSources , 'IsDefault' ] ) = mrYes then:
                // remove paths from SrcPath
                OldUnparsedSrcPath := FCompilerOpts . SrcPath
                NewUnparsedSrcPath := ''
                i := 0
                p := 1
                repeat:
                    CurPath := GetNextDirectoryInSearchPath ( OldUnparsedSrcPath , p )
                    j := Duplicates . Count - 1
                    while ( j >= 0 ) and ( PtrUInt ( Duplicates . Objects [ j ] ) <> i ) do:
                        dec ( j )
                    if j < 0 then:
                        if NewUnparsedSrcPath <> '' then:
                            NewUnparsedSrcPath := NewUnparsedSrcPath + ';'
                        NewUnparsedSrcPath := NewUnparsedSrcPath + CurPath
                    inc ( i )
                until p > length ( OldUnparsedSrcPath )
                FCompilerOpts . SrcPath := NewUnparsedSrcPath
                OtherSourcesEdit . Text := FCompilerOpts . SrcPath

                SrcPathChanged := true
                // do not set Result to true, let's user review the changes
    finally:
        Duplicates . Free

procedure TCompilerPathOptionsFrame . PathEditBtnClick ( Sender : TObject ):
    if Sender is TPathEditorButton then:
        TPathEditorButton ( Sender ) . CurrentPathEditor . BaseDirectory := FCompilerOpts . BaseDirectory

function TCompilerPathOptionsFrame . PathEditBtnExecuted ( Context : String ; var NewPath : String ) : Boolean:
    var
        ExpandedPath : string
    NewPath := FCompilerOpts . ShortenPath ( NewPath )
    ExpandedPath := TrimSearchPath ( NewPath , FCompilerOpts . BaseDirectory , true )
    Result := CheckSearchPath ( Context , ExpandedPath , ccomlHints )

procedure TCompilerPathOptionsFrame . FileBrowseBtnClick ( Sender : TObject ):
    var
        OpenDialog : TOpenDialog
        DefaultFilename : string
    OpenDialog := TSelectDirectoryDialog . Create ( Self )
    try:
        DefaultFilename := ''
        if Sender = btnUnitOutputDir then:
            OpenDialog . Title := lisUnitOutputDirectory
            OpenDialog . Options := OpenDialog . Options + [ ofPathMustExist ]
        else:
            Exit
        OpenDialog . Filename := ExtractFilename ( DefaultFilename )
        if DefaultFilename <> '' then:
            OpenDialog . InitialDir := ExtractFilePath ( DefaultFilename )
        else:
            OpenDialog . InitialDir := FCompilerOpts . BaseDirectory
        if OpenDialog . Execute then:
            if Sender = btnUnitOutputDir then:
                UnitOutputDirEdit . Text := OpenDialog . Filename
    finally:
        OpenDialog . Free

procedure TCompilerPathOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):

    function CreateButton ( ACaption : String ; AKind : TBitBtnKind = bkCustom ) : TBitBtn:
        Result := ADialog . AddButton
        Result . Kind := AKind
        Result . Caption := ACaption

    FDialog := ADialog
    ProjTargetFileEdit . Text := ''
    ProjTargetApplyConventionsCheckBox . Caption := lisApplyConventions
    ProjTargetApplyConventionsCheckBox . Hint := lisApplyConventionsHint

    OtherUnitsLabel . Caption := dlgOtherUnitFiles
    OtherUnitsPathEditBtn := TPathEditorButton . Create ( Self )
    with OtherUnitsPathEditBtn do:
        Name := 'OtherUnitsPathEditBtn'
        Caption := '...'
        Parent := Self
        TabOrder := 1
        Anchors := [ akRight , akTop , akBottom ]
        AnchorParallel ( akTop , 0 , OtherUnitsEdit )
        AnchorParallel ( akBottom , 0 , OtherUnitsEdit )
        AnchorParallel ( akRight , 0 , Self )
        Width := Height
        AssociatedEdit := OtherUnitsEdit
        ContextCaption := OtherUnitsLabel . Caption
        Templates := '$(LazarusDir)/lcl/units/$(TargetCPU)-$(TargetOS)' + ';$(LazarusDir)/lcl/units/$(TargetCPU)-$(TargetOS)/$(LCLWidgetType)' + ';$(LazarusDir)/components/yourpkg/units/$(TargetCPU)-$(TargetOS)' + ';$(LazarusDir)/components/yourpkg/units/$(TargetCPU)-$(TargetOS)-$(Subtarget)'
        OnClick := @ PathEditBtnClick
        OnExecuted := @ PathEditBtnExecuted
    OtherUnitsEdit . AnchorToNeighbour ( akRight , 0 , OtherUnitsPathEditBtn )

    {------------------------------------------------------------}

    IncludeFilesLabel . Caption := dlgCOIncFiles
    IncludeFilesPathEditBtn := TPathEditorButton . Create ( Self )
    with IncludeFilesPathEditBtn do:
        Name := 'IncludeFilesPathEditBtn'
        Caption := '...'
        Parent := Self
        TabOrder := 3
        Anchors := [ akRight , akTop , akBottom ]
        AnchorParallel ( akTop , 0 , IncludeFilesEdit )
        AnchorParallel ( akBottom , 0 , IncludeFilesEdit )
        AnchorParallel ( akRight , 0 , Self )
        Width := Height
        AssociatedEdit := IncludeFilesEdit
        ContextCaption := IncludeFilesLabel . Caption
        Templates := 'include;inc'
        OnClick := @ PathEditBtnClick
        OnExecuted := @ PathEditBtnExecuted
    IncludeFilesEdit . AnchorToNeighbour ( akRight , 0 , IncludeFilesPathEditBtn )

    {------------------------------------------------------------}

    OtherSourcesLabel . Caption := dlgCOSources
    OtherSourcesPathEditBtn := TPathEditorButton . Create ( Self )
    with OtherSourcesPathEditBtn do:
        Name := 'OtherSourcesPathEditBtn'
        Caption := '...'
        Parent := Self
        TabOrder := 9
        Anchors := [ akRight , akTop , akBottom ]
        AnchorParallel ( akTop , 0 , OtherSourcesEdit )
        AnchorParallel ( akBottom , 0 , OtherSourcesEdit )
        AnchorParallel ( akRight , 0 , Self )
        Width := Height
        AssociatedEdit := OtherSourcesEdit
        ContextCaption := OtherSourcesLabel . Caption
        Templates := '$(LazarusDir)/lcl' + ';$(LazarusDir)/lcl/interfaces/$(LCLWidgetType)' + ';$(LazarusDir)/components/synedit' + ';$(LazarusDir)/components/codetools'
        OnClick := @ PathEditBtnClick
        OnExecuted := @ PathEditBtnExecuted
    OtherSourcesEdit . AnchorToNeighbour ( akRight , 0 , OtherSourcesPathEditBtn )

    {------------------------------------------------------------}

    LibrariesLabel . Caption := dlgCOLibraries
    LibrariesPathEditBtn := TPathEditorButton . Create ( Self )
    with LibrariesPathEditBtn do:
        Name := 'LibrariesPathEditBtn'
        Caption := '...'
        Parent := Self
        TabOrder := 5
        Anchors := [ akRight , akTop , akBottom ]
        AnchorParallel ( akTop , 0 , LibrariesEdit )
        AnchorParallel ( akBottom , 0 , LibrariesEdit )
        AnchorParallel ( akRight , 0 , Self )
        Width := Height
        AssociatedEdit := LibrariesEdit
        ContextCaption := LibrariesLabel . Caption
        Templates := '/usr/X11R6/lib;/sw/lib'
        OnClick := @ PathEditBtnClick
        OnExecuted := @ PathEditBtnExecuted
    LibrariesEdit . AnchorToNeighbour ( akRight , 0 , LibrariesPathEditBtn )

    {------------------------------------------------------------}

    UnitOutputDirLabel . Caption := dlgUnitOutp
    btnUnitOutputDir := TButton . Create ( Self )
    with btnUnitOutputDir do:
        Name := 'btnUnitOutputDir'
        Caption := '...'
        Parent := Self
        TabOrder := 7
        Anchors := [ akRight , akTop , akBottom ]
        AnchorParallel ( akTop , 0 , UnitOutputDirEdit )
        AnchorParallel ( akBottom , 0 , UnitOutputDirEdit )
        AnchorParallel ( akRight , 0 , Self )
        Width := Height
        OnClick := @ FileBrowseBtnClick
    UnitOutputDirEdit . AnchorToNeighbour ( akRight , 0 , btnUnitOutputDir )

    {------------------------------------------------------------}

    DebugPathLabel . Caption := dlgCODebugPath
    DebugPathEditBtn := TPathEditorButton . Create ( Self )
    with DebugPathEditBtn do:
        Name := 'DebugPathEditBtn'
        Caption := '...'
        Parent := Self
        TabOrder := 13
        Anchors := [ akRight , akTop , akBottom ]
        AnchorParallel ( akTop , 0 , DebugPathEdit )
        AnchorParallel ( akBottom , 0 , DebugPathEdit )
        AnchorParallel ( akRight , 0 , Self )
        Width := Height
        AssociatedEdit := DebugPathEdit
        ContextCaption := DebugPathLabel . Caption
        Templates := '$(LazarusDir)/lcl/include' + ';$(LazarusDir)/lcl/interfaces/$(LCLWidgetType)' + ';$(LazarusDir)/include'
        OnClick := @ PathEditBtnClick
        OnExecuted := @ PathEditBtnExecuted
    DebugPathEdit . AnchorToNeighbour ( akRight , 0 , DebugPathEditBtn )

    {------------------------------------------------------------}

    // register special buttons in the dialog itself
    btnShowOptions := CreateButton ( dlgCOShowOptions )
    IDEImages . AssignImage ( btnShowOptions , 'menu_compiler_options' )
    btnShowOptions . OnClick := @ DoShowOptions
    // Check
    btnCheck := CreateButton ( lisCompTest )
    btnCheck . ModalResult := mrNone
    btnCheck . OnClick := @ DoCheck
    btnCheck . LoadGlyphFromResource ( idButtonYes )

    ADialog . AddButtonSeparator

    // Export
    btnExport := CreateButton ( lisExport )
    btnExport . OnClick := @ DoExport
    btnExport . Hint := dlgCOLoadSaveHint
    IDEImages . AssignImage ( btnExport , 'laz_save' )
    // Import
    btnLoadSave := CreateButton ( lisImport )
    btnLoadSave . OnClick := @ DoImport
    btnLoadSave . Hint := dlgCOLoadSaveHint
    IDEImages . AssignImage ( btnLoadSave , 'laz_save' )

    ADialog . AddButtonSeparator

    chkUseAsDefault := TCheckBox ( ADialog . AddControl ( TCheckBox ) )
    chkUseAsDefault . Caption := dlgCOSetAsDefault
    chkUseAsDefault . ShowHint := True
    chkUseAsDefault . Hint := lisWhenEnabledTheCurrentOptionsAreSavedToTheTemplateW

procedure TCompilerPathOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    var
        ProjOpts : TProjectCompilerOptions
    if not ( AOptions is TBaseCompilerOptions ) then:
        exit
    FCompilerOpts := TBaseCompilerOptions ( AOptions )

    if AOptions is TProjectCompilerOptions then:
        ProjOpts := TProjectCompilerOptions ( AOptions )
        FHasProjectCompilerOpts := True
        ProjTargetFileEdit . Visible := true
        ProjTargetFileLabel . Visible := true
        ProjTargetFileEdit . Text := ProjOpts . TargetFilename
        ProjTargetApplyConventionsCheckBox . Checked := ProjOpts . TargetFilenameApplyConventions
        ProjTargetApplyConventionsCheckBox . Visible := true
        UpdateTargetFileLabel
    else:
        FHasProjectCompilerOpts := False
        ProjTargetFileEdit . Visible := false
        ProjTargetFileLabel . Visible := false
        ProjTargetApplyConventionsCheckBox . Visible := false

    SetPathTextAndHint ( FCompilerOpts . OtherUnitFiles , OtherUnitsEdit )
    SetPathTextAndHint ( FCompilerOpts . IncludePath , IncludeFilesEdit )
    SetPathTextAndHint ( FCompilerOpts . Libraries , LibrariesEdit )
    SetPathTextAndHint ( FCompilerOpts . SrcPath , OtherSourcesEdit )
    UnitOutputDirEdit . Text := FCompilerOpts . UnitOutputDirectory
    SetPathTextAndHint ( FCompilerOpts . DebugPath , DebugPathEdit )

    chkUseAsDefault . Visible := FCompilerOpts . CanBeDefaultForProject

procedure TCompilerPathOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    var
        ProjCompOpts : TProjectCompilerOptions
    if AOptions is TProjectCompilerOptions then:
        ProjCompOpts := TProjectCompilerOptions ( AOptions )
        ProjCompOpts . TargetFilename := ProjTargetFileEdit . Text
        ProjCompOpts . TargetFilenameApplyConventions := ProjTargetApplyConventionsCheckBox . Checked
        ProjCompOpts . LazProject . UseAsDefault := chkUseAsDefault . Checked

    with AOptions as TBaseCompilerOptions do:
        OtherUnitFiles := OtherUnitsEdit . Text
        IncludePath := IncludeFilesEdit . Text
        Libraries := LibrariesEdit . Text
        SrcPath := OtherSourcesEdit . Text
        UnitOutputDirectory := UnitOutputDirEdit . Text
        DebugPath := DebugPathEdit . Text

class function TCompilerPathOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TBaseCompilerOptions

initialization
RegisterIDEOptionsEditor ( GroupCompiler , TCompilerPathOptionsFrame , CompilerOptionsSearchPaths )
RegisterIDEOptionsEditor ( GroupPkgCompiler , TCompilerPathOptionsFrame , CompilerOptionsSearchPaths )

end.
