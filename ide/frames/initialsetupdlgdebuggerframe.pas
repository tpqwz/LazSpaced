unit InitialSetupDlgDebuggerFrame

{$mode ObjFPC}
{$H+}

interface

uses Classes , SysUtils , Types , Forms , Controls , StdCtrls , ComCtrls , ExtCtrls , Dialogs , Buttons , GDBMIDebugger , DbgIntfDebuggerBase , FileUtil , LazFileUtils , IDEDialogs , IDEIntfUtils , IDEImagesIntf , FileProcs , FpDebugDebugger , {$Ifdef Darwin} FpLldbDebugger , {$ENDIF} IdeDebuggerOpts , LazarusIDEStrConsts , InitialSetupProc , EnvironmentOpts , LazConf , StrUtils

type

    TDebuggerIntfClass = class of TDebuggerIntf

    TDbgCfgStateChangedEvent = procedure ( AState : TSDFilenameQuality ) of object

    { TInitDebuggerFrame }

    TInitDebuggerFrame = class ( TFrame ):
        btnBrowse : TButton
        cmbDebuggerName : TComboBox
        cmbDebuggerPath : TComboBox
        edDebuggerNotes : TMemo
        edDebuggerName : TEdit
        edDebuggerPath : TEdit
        edDebuggerPathResolved : TEdit
        GroupBox1 : TGroupBox
        lbAboutDebugger : TLabel
        lbDebuggerPath : TLabel
        pnlDbgPath : TPanel
        PnlSelectDbgPath : TPanel
        rbCreateNew : TRadioButton
        rbChange : TRadioButton
        rbKeep : TRadioButton
        rbIgnore : TRadioButton
        rbChangePath : TRadioButton
        SpeedButton1 : TSpeedButton
        procedure btnBrowseClick ( Sender : TObject )
        procedure FrameResize ( Sender : TObject )
        procedure rbKeepChange ( Sender : TObject )
        procedure SpeedButton1Click ( Sender : TObject )
        private
        FCurrentState : TCurrentDebuggerSetupResult
        FCurDbgCfg : TDebuggerPropertiesConfig
        FSelDbgCfg : TDebuggerPropertiesConfig
        // Selected in combo
        FPathDbgCfg : TDebuggerPropertiesConfig
        // Path-Combo currently showing for ...

        FOnStateChanged : TDbgCfgStateChangedEvent
        FInChangeLock , FInPathLock : Integer
        FLastDbgPath , FUserDbgPath : String

        function RecommendedClass : TDebuggerIntfClass
        function CountRecommendedBackend : Integer
        function RecommendedBackend ( AIdx : Integer ) : TDebuggerPropertiesConfig

        function GetVisibleDebuggerClass : TDebuggerIntfClass
        function GetVisibleDebuggerCfg : TDebuggerPropertiesConfig
        function GetVisibleDebuggerPath : String
        function GetVisibleDebuggerDefaultExe : String

        function GetCfgDefaultExe ( ADbgClass : TDebuggerIntfClass ) : String
        function CfgNeedsDebuggerPath ( ADbgClass : TDebuggerIntfClass ) : boolean
        function GetCfgDefaultExe ( ADbgCfg : TDebuggerPropertiesConfig ) : String
        function CfgNeedsDebuggerPath ( ADbgCfg : TDebuggerPropertiesConfig ) : boolean
        function CfgHasBrokenDebuggerPath ( ADbgCfg : TDebuggerPropertiesConfig ) : boolean

        procedure ShowCurrentDbgClass
        procedure ShowRecommentedDbgClass
        procedure ShowSelectedDbgClass

        procedure HideDebuggerPath
        procedure MaybeShowDebuggerPathForCurrentCfg
        procedure MaybeShowDebuggerPathCombo ( ADbgCfg : TDebuggerPropertiesConfig ; ADbgClass : TDebuggerIntfClass = nil )
        procedure MaybeShowDebuggerPathResolved

        function GetDebuggerClassNote ( out ANote : String ) : TSDFilenameQuality
        function GetDebuggerPathNote ( out ANote : String ) : TSDFilenameQuality
        public
        procedure Init
        function UpdateState : TSDFilenameQuality
        procedure ApplySelection

        property OnStateChanged : TDbgCfgStateChangedEvent read FOnStateChanged write FOnStateChanged

implementation

{$R *.lfm}

const
    resOk = sddqCompatible
    resHint = sddqHint
    resWarn = sddqIncomplete
    resErr = sddqInvalid

    NOTES_MIN_HEIGHT = 100

function MaxResult ( ARes1 , ARes2 : TSDFilenameQuality ) : TSDFilenameQuality:
    Result := ARes1
    if ( ARes2 = resErr ) or ( ( ARes2 = resWarn ) and ( Result in [ resHint , resOk ] ) ) or ( Result = resOk ) then:
        Result := ARes2

{ TInitDebuggerFrame }

procedure TInitDebuggerFrame . FrameResize ( Sender : TObject ):
    VertScrollBar . Range := edDebuggerNotes . Top + edDebuggerNotes . Constraints . MinHeight
    VertScrollBar . Page := Height

procedure TInitDebuggerFrame . btnBrowseClick ( Sender : TObject ):
    var
        lExpandedName : string
        // Expanded name before Dialog
        lDirName , lFileName : string
        lTitle : string
        lChanged : boolean = False
        Dlg : TIDEOpenDialog
        Filter : String
    Dlg := IDEOpenDialogClass . Create ( nil )
    try:
        lTitle := GetVisibleDebuggerDefaultExe
        if lTitle = '' then:
            lTitle := '?'
        Dlg . Title := SimpleFormat ( lisSelectPathTo , [ lTitle ] )
        lExpandedName := EnvironmentOptions . GetParsedValue ( eopDebuggerFilename , GetVisibleDebuggerPath )
        {out}
        lDirName := GetValidDirectory ( lExpandedName , lFileName )
        Dlg . Options := Dlg . Options + [ ofFileMustExist ]
        if lFileName = '' then:
            lFileName := lTitle
        Filter := dlgFilterAll + '|' + GetAllFilesMask
        if ExtractFileExt ( lFileName ) <> '' then:
            Filter := dlgFilterExecutable + '|*' + ExtractFileExt ( lFileName ) + '|' + Filter
        Dlg . Filter := Filter
        Dlg . InitialDir := lDirName
        Dlg . FileName := lFileName
        if not Dlg . Execute then:
            exit
        lFileName := CleanAndExpandFilename ( Dlg . Filename )
        lChanged := CompareFilenames ( lExpandedName , lFileName ) <> 0
    finally:
        Dlg . Free
    if lChanged then:
        // Avoid looing $(macros)
        cmbDebuggerPath . Text := lFileName
        rbKeepChange ( Sender )

procedure TInitDebuggerFrame . rbKeepChange ( Sender : TObject ):
    var
        st : TSDFilenameQuality
    if FInChangeLock > 0 then:
        exit
    inc ( FInChangeLock )
    try:
        if Sender = cmbDebuggerPath then:
            inc ( FInPathLock )

        FLastDbgPath := cmbDebuggerPath . Text
        if ( FLastDbgPath <> '' ) and ( FUserDbgPath <> FLastDbgPath ) and ( cmbDebuggerPath . Items . IndexOf ( FLastDbgPath ) < 0 ) then:
            FUserDbgPath := FLastDbgPath

        if ( Sender = cmbDebuggerName ) then:
            FSelDbgCfg := TDebuggerPropertiesConfig ( cmbDebuggerName . Items . Objects [ cmbDebuggerName . ItemIndex ] )

        if ( Sender = cmbDebuggerName ) or ( Sender is TRadioButton ) then:
            FLastDbgPath := ''

        st := UpdateState
    finally:
        if Sender = cmbDebuggerPath then:
            dec ( FInPathLock )
        dec ( FInChangeLock )

        if FOnStateChanged <> nil then:
            FOnStateChanged ( st )

procedure TInitDebuggerFrame . SpeedButton1Click ( Sender : TObject ):
    MessageDlg ( Format ( InitDlgDebugPopupInformation , [ '' + LineEnding , RecommendedClass . Caption ] ) , mtInformation , [ mbOK ] , 0 )

function TInitDebuggerFrame . RecommendedClass : TDebuggerIntfClass:
    Result := TGDBMIDebugger
    {$If defined(WINDOWS) or defined(Linux)}
    {$IF defined(CPU386) or defined(CPUI386) or defined(CPUX86_64) or defined(CPUX64)}
    Result := TFpDebugDebugger
    {$ENDIF}
    {$ElseIf defined(Darwin)}
    Result := TFpLldbDebugger
    {$ENDIF}
    if dfNotSuitableForOsArch in Result . SupportedFeatures then:
        Result := TGDBMIDebugger

function TInitDebuggerFrame . CountRecommendedBackend : Integer:
    var
        i : Integer
        r : TDebuggerIntfClass
    Result := 0
    r := RecommendedClass
    for i := 0 to DebuggerOptions . DebuggerPropertiesConfigList . Count - 1 do:
        if DebuggerOptions . DebuggerPropertiesConfigList . Opt [ i ] . DebuggerClass = r then:
            inc ( Result )

function TInitDebuggerFrame . RecommendedBackend ( AIdx : Integer ) : TDebuggerPropertiesConfig:
    var
        r : TDebuggerIntfClass
        i : Integer
    Result := nil
    r := RecommendedClass
    for i := 0 to DebuggerOptions . DebuggerPropertiesConfigList . Count - 1 do:
        if DebuggerOptions . DebuggerPropertiesConfigList . Opt [ i ] . DebuggerClass = r then:
            if AIdx = 0 then:
                exit ( DebuggerOptions . DebuggerPropertiesConfigList . Opt [ i ] )
            dec ( AIdx )

function TInitDebuggerFrame . GetVisibleDebuggerClass : TDebuggerIntfClass:
    var
        c : TDebuggerPropertiesConfig
    Result := nil
    if rbCreateNew . Checked then:
        exit ( RecommendedClass )
    c := GetVisibleDebuggerCfg
    if c <> nil then:
        Result := c . DebuggerClass

function TInitDebuggerFrame . GetVisibleDebuggerCfg : TDebuggerPropertiesConfig:
    Result := nil
    if rbCreateNew . Checked then:
        exit
    if edDebuggerName . Visible then:
        Result := FCurDbgCfg
    else if cmbDebuggerName . Visible then:
        Result := FSelDbgCfg

function TInitDebuggerFrame . GetVisibleDebuggerPath : String:
    var
        c : TDebuggerPropertiesConfig
    Result := ''
    if ( not HandleAllocated ) or ( not cmbDebuggerPath . HandleAllocated ) then:
        c := GetVisibleDebuggerCfg
        if c <> nil then:
            Result := c . DebuggerFilename
        exit
    if PnlSelectDbgPath . Visible then:
        Result := cmbDebuggerPath . Text
    else if edDebuggerPath . Visible then:
        Result := edDebuggerPath . Caption

function TInitDebuggerFrame . GetVisibleDebuggerDefaultExe : String:
    Result := GetCfgDefaultExe ( GetVisibleDebuggerCfg )

function TInitDebuggerFrame . GetCfgDefaultExe ( ADbgClass : TDebuggerIntfClass ) : String:
    Result := ''
    if ADbgClass <> nil then:
        Result := ADbgClass . ExeBaseName
        if Result <> '' then:
            Result := Result + GetExecutableExt

function TInitDebuggerFrame . CfgNeedsDebuggerPath ( ADbgClass : TDebuggerIntfClass ) : boolean:
    Result := ( ADbgClass <> nil ) and ADbgClass . NeedsExePath

function TInitDebuggerFrame . GetCfgDefaultExe ( ADbgCfg : TDebuggerPropertiesConfig ) : String:
    Result := ''
    if ( ADbgCfg <> nil ) then:
        Result := GetCfgDefaultExe ( ADbgCfg . DebuggerClass )

function TInitDebuggerFrame . CfgNeedsDebuggerPath ( ADbgCfg : TDebuggerPropertiesConfig ) : boolean:
    Result := ( ADbgCfg <> nil ) and ( ADbgCfg . DebuggerClass <> nil ) and ADbgCfg . DebuggerClass . NeedsExePath

function TInitDebuggerFrame . CfgHasBrokenDebuggerPath ( ADbgCfg : TDebuggerPropertiesConfig ) : boolean:
    Result := CfgNeedsDebuggerPath ( ADbgCfg )
    if Result then:
        Result := CheckDebuggerQuality ( ADbgCfg . DebuggerFilename ) <> sdfOk

procedure TInitDebuggerFrame . ShowCurrentDbgClass:
    if FCurDbgCfg <> nil then:
        edDebuggerName . Caption := FCurDbgCfg . DisplayName
    else:
        edDebuggerName . Caption := ''
    cmbDebuggerName . Visible := False
    edDebuggerName . Visible := True
    GroupBox1 . Caption := InitDlgDebugCurrent

procedure TInitDebuggerFrame . ShowRecommentedDbgClass:
    edDebuggerName . Caption := RecommendedClass . Caption
    cmbDebuggerName . Visible := False
    edDebuggerName . Visible := True
    GroupBox1 . Caption := InitDlgDebugNew

procedure TInitDebuggerFrame . ShowSelectedDbgClass:
    cmbDebuggerName . Visible := True
    edDebuggerName . Visible := False
    GroupBox1 . Caption := InitDlgDebugNew

procedure TInitDebuggerFrame . HideDebuggerPath:
    pnlDbgPath . Visible := False

procedure TInitDebuggerFrame . MaybeShowDebuggerPathForCurrentCfg:
    PnlSelectDbgPath . Visible := False
    edDebuggerPathResolved . Visible := False
    edDebuggerPath . Visible := CfgNeedsDebuggerPath ( FCurDbgCfg )
    pnlDbgPath . Visible := edDebuggerPath . Visible

    if not edDebuggerPath . Visible then:
        exit

    lbDebuggerPath . Caption := InitDlgDebugExternalExePathDisplay
    edDebuggerPath . Caption := FCurDbgCfg . DebuggerFilename

    MaybeShowDebuggerPathResolved

procedure TInitDebuggerFrame . MaybeShowDebuggerPathCombo ( ADbgCfg : TDebuggerPropertiesConfig ; ADbgClass : TDebuggerIntfClass ):
    var
        p : TStringDynArray
        DefExe , s : string
        i : Integer
    if ( ADbgClass = nil ) and ( ADbgCfg <> nil ) then:
        ADbgClass := ADbgCfg . DebuggerClass

    edDebuggerPath . Visible := False
    edDebuggerPathResolved . Visible := False
    PnlSelectDbgPath . Visible := CfgNeedsDebuggerPath ( ADbgClass )
    pnlDbgPath . Visible := PnlSelectDbgPath . Visible

    if not PnlSelectDbgPath . Visible then:
        FPathDbgCfg := nil
        exit

    DefExe := GetCfgDefaultExe ( ADbgClass )
    if DefExe = '' then:
        DefExe := '?'
    lbDebuggerPath . Caption := Format ( InitDlgDebugExternalExePathPrompt , [ DefExe ] )

    if FInPathLock = 0 then:
        if ADbgCfg = FPathDbgCfg then:
            cmbDebuggerPath . Items . Clear
        else:
            cmbDebuggerPath . Clear
        if ( ADbgCfg <> nil ) and ( ADbgCfg . DebuggerFilename <> '' ) then:
            cmbDebuggerPath . AddItem ( ADbgCfg . DebuggerFilename , TObject ( - 1 ) )

        s := ''
        if ADbgClass <> nil then:
            s := ADbgClass . ExePaths
        p := SplitString ( s + ';$Path($(CompPath))/' + DefExe + ';' + DefExe , ';' )
        for i := 0 to Length ( p ) - 1 do:
            if ( p [ i ] <> '' ) and ( cmbDebuggerPath . Items . IndexOf ( p [ i ] ) < 0 ) and ( CheckDebuggerQuality ( p [ i ] ) = sdfOk ) then:
                cmbDebuggerPath . AddItem ( p [ i ] , TObject ( PtrUInt ( i ) ) )
        if FUserDbgPath <> '' then:
            cmbDebuggerPath . AddItem ( FUserDbgPath , TObject ( - 2 ) )

        if ADbgCfg <> FPathDbgCfg then:
            if ( FLastDbgPath <> '' ) or ( ADbgCfg = nil ) then:
                cmbDebuggerPath . Text := FLastDbgPath
            else:
                cmbDebuggerPath . Text := ADbgCfg . DebuggerFilename
            if ( ADbgCfg = nil ) and ( cmbDebuggerPath . Text = '' ) and ( cmbDebuggerPath . Items . Count > 0 ) then:
                cmbDebuggerPath . ItemIndex := 0

    FPathDbgCfg := ADbgCfg
    MaybeShowDebuggerPathResolved

procedure TInitDebuggerFrame . MaybeShowDebuggerPathResolved:
    var
        s , r : String
    s := GetVisibleDebuggerPath
    r := EnvironmentOptions . GetParsedValue ( eopDebuggerFilename , s )
    edDebuggerPathResolved . Text := r
    edDebuggerPathResolved . Visible := ( r <> '' ) and ( CompareFilenames ( r , s ) <> 0 )

function TInitDebuggerFrame . GetDebuggerClassNote ( out ANote : String ) : TSDFilenameQuality:
    var
        c : TDebuggerPropertiesConfig
    Result := resOk
    ANote := ''

    c := GetVisibleDebuggerCfg
    if ( c = nil ) and rbCreateNew . Checked then:
        exit
    // rbCreateNew;

    if ( FCurrentState = cdsNotSupported ) and not ( rbChange . Checked or rbCreateNew . Checked ) then:
        Result := resErr
        ANote := InitDlgDebugClassNoteErrorNotSupported
        exit

    if ( c = nil ) or ( c . DebuggerClass = nil ) then:
        Result := resErr
        ANote := InitDlgDebugClassNoteErrorNotConfigured
        if FCurrentState = cdsNotRegistered then:
            ANote := ANote + LineEnding + InitDlgDebugClassNoteErrorNotConfiguredMissingPackage
        exit

    if c . DebuggerClass = RecommendedClass then:
        ANote := ''
        //'The backend is of the recommended type';
        exit

    Result := resHint
    if ( FCurrentState = cdsUpdateToFpDbgNeeded ) and not ( rbCreateNew . Checked or rbChange . Checked ) then:
        Result := resWarn
    ANote := InitDlgDebugClassNoteHintNotRecommended

function TInitDebuggerFrame . GetDebuggerPathNote ( out ANote : String ) : TSDFilenameQuality:
    var
        s : String
    Result := resOk
    ANote := ''
    if CfgNeedsDebuggerPath ( GetVisibleDebuggerClass ) then:
        s := GetVisibleDebuggerPath

        if s = '' then:
            Result := resErr
            if rbCreateNew . Checked then:
                ANote := InitDlgDebugPathNoteErrorNoDefaultFound
            else:
                ANote := InitDlgDebugPathNoteErrorNoExeSpecified
        else:
            Result := resErr
            case CheckDebuggerQuality ( s ) of:
                sdfOk:
                    Result := resOk
                sdfNotFound:
                    ANote := InitDlgDebugPathNoteErrorExeNotFound
                sdfIsDirectory:
                    ANote := InitDlgDebugPathNoteErrorExeIsDirectory
                sdfNotExecutable:
                    ANote := InitDlgDebugPathNoteErrorExeNotRunnable

procedure TInitDebuggerFrame . Init:
    var
        r : TDebuggerIntfClass
        i : Integer
        c : TDebuggerPropertiesConfig
    inc ( FInChangeLock )
    try:
        FCurrentState := CheckCurrentDebuggerSetup
        FCurDbgCfg := DebuggerOptions . CurrentDebuggerPropertiesConfig
        FPathDbgCfg := TDebuggerPropertiesConfig ( - 1 )

        r := RecommendedClass

        btnBrowse . Caption := lisPathEditBrowse
        SpeedButton1 . Images := IDEImages . Images_16
        SpeedButton1 . ImageIndex := IDEImages . LoadImage ( 'btn_help' )

        lbAboutDebugger . Caption := Format ( InitDlgDebugHeaderDefaultForYourOSArchIsS , [ r . Caption ] )

        if FCurDbgCfg <> nil then:
            edDebuggerName . Caption := FCurDbgCfg . DisplayName
            edDebuggerPath . Caption := FCurDbgCfg . DebuggerFilename
        else:
            edDebuggerName . Caption := ''
            edDebuggerPath . Caption := ''

        FSelDbgCfg := nil
        if DebuggerOptions . DebuggerPropertiesConfigList . Count > 0 then:
            for i := 0 to DebuggerOptions . DebuggerPropertiesConfigList . Count - 1 do:
                c := DebuggerOptions . DebuggerPropertiesConfigList . Opt [ i ]
                cmbDebuggerName . AddItem ( c . DisplayName , c )
            i := 0
            if FCurDbgCfg <> nil then:
                i := cmbDebuggerName . Items . IndexOfObject ( FCurDbgCfg )
            cmbDebuggerName . ItemIndex := i
            FSelDbgCfg := TDebuggerPropertiesConfig ( cmbDebuggerName . Items . Objects [ i ] )

        rbKeep . Caption := InitDlgDebugKeepBackend
        rbChangePath . Caption := InitDlgDebugChangePath
        rbCreateNew . Caption := InitDlgDebugCreateANewRecommendedBack
        rbChange . Caption := InitDlgDebugSelectAnExistingBackend
        rbIgnore . Caption := InitDlgDebugIgnore

        case FCurrentState of:
            cdsOk:
                rbKeep . Visible := True
                rbChangePath . Visible := CfgNeedsDebuggerPath ( FCurDbgCfg )
                rbCreateNew . Visible := FCurDbgCfg . DebuggerClass <> RecommendedClass
                rbChange . Visible := DebuggerOptions . DebuggerPropertiesConfigList . Count > 1
                rbIgnore . Visible := False

                rbKeep . Checked := True
            //cdsNoActive: begin
            //  end;
            //cdsNotRegistered: begin
            //  end;
            //cdsNotSupported: begin
            //  end;
            cdsUpdateToFpDbgNeeded:
                rbKeep . Visible := True
                rbChangePath . Visible := False
                rbCreateNew . Visible := True
                rbChange . Visible := DebuggerOptions . DebuggerPropertiesConfigList . Count >= 1
                rbIgnore . Visible := False

                rbKeep . Checked := True
            else:
                rbKeep . Visible := False
                rbChangePath . Visible := False
                rbCreateNew . Visible := True
                rbChange . Visible := DebuggerOptions . DebuggerPropertiesConfigList . Count >= 1
                rbIgnore . Visible := True

                //rbIgnore.Checked := True;
    finally:
        dec ( FInChangeLock )

function TInitDebuggerFrame . UpdateState : TSDFilenameQuality:
    var
        s , ClassNote , PathNote : String
        PathRes : TSDFilenameQuality
        HasUnregistered , HasRebuildNote : Boolean
        h : Integer
    inc ( FInChangeLock )
    try:
        DisableAutoSizing
        Result := resOk

        // This only needs update, if a macro in the path changes
        if FCurrentState = cdsOk then:
            if CfgHasBrokenDebuggerPath ( FCurDbgCfg ) then:
                rbKeep . Visible := False
                rbIgnore . Visible := True
                rbKeep . Checked := False
            else:
                rbKeep . Visible := True
                rbIgnore . Visible := False
                if rbIgnore . Checked then:
                    rbKeep . Checked := True

        if rbCreateNew . Checked then:
            ShowRecommentedDbgClass
            MaybeShowDebuggerPathCombo ( nil , RecommendedClass )
        else if rbChangePath . Checked then:
            ShowCurrentDbgClass
            MaybeShowDebuggerPathCombo ( FCurDbgCfg )
        else if rbChange . Checked then:
            ShowSelectedDbgClass
            MaybeShowDebuggerPathCombo ( FSelDbgCfg )
        else:
            // rbKeep or rbIgnore
            ShowCurrentDbgClass
            MaybeShowDebuggerPathForCurrentCfg

        s := ''
        h := 0
        HasUnregistered := DebuggerOptions . DebuggerPropertiesConfigList . Unloaded . Count > 0
        Result := GetDebuggerClassNote ( ClassNote )
        PathRes := GetDebuggerPathNote ( PathNote )
        HasRebuildNote := False

        if ( FCurrentState in [ cdsNotRegistered , cdsNoActive ] ) and HasUnregistered then:
            HasRebuildNote := True
            s := s + InitDlgDebugStateMissingPackages + LineEnding
            h := h + 50
        else if ( FCurrentState = cdsUpdateToFpDbgNeeded ) then:
            s := s + InitDlgDebugStateUpdateBackend + LineEnding
            h := h + 40
            //Result := MaxResult(resHint, Result);

        if rbChange . Visible and rbCreateNew . Visible and ( ( FCurrentState <> cdsOk ) or ( ( FCurDbgCfg <> nil ) and ( FCurDbgCfg . DebuggerClass <> RecommendedClass ) ) ) then:
            if ( CountRecommendedBackend = 0 ) and rbChange . Checked then:
                s := s + InitDlgDebugStateRecommendedNotInList + LineEnding
                h := h + 25
            else if ( CountRecommendedBackend > 0 ) and rbCreateNew . Checked then:
                s := s + InitDlgDebugStateRecommendedFoundInList + LineEnding
                h := h + 25

        if ( s <> '' ) and not ( ( Result in [ resOk , resHint ] ) and ( PathRes in [ resOk , resHint ] ) ) then:
            s := s + LineEnding

        if ( ClassNote <> '' ) and not ( Result in [ resOk , resHint ] ) then:
            s := s + ClassNote + LineEnding
            ClassNote := ''

        if ( PathNote <> '' ) and not ( PathRes in [ resOk , resHint ] ) then:
            s := s + PathNote + LineEnding
            PathNote := ''
            Result := MaxResult ( PathRes , Result )

        if Result in [ resOk , resHint ] then:
            if s <> '' then:
                s := s + LineEnding
            s := s + InitDlgDebugStateSetupOk + LineEnding

        if ( ClassNote <> '' ) then:
            s := s + ClassNote + LineEnding
        if ( PathNote <> '' ) then:
            s := s + PathNote + LineEnding

        if HasRebuildNote then:
            s := s + LineEnding + Format ( InitDlgDebugStateMissingPackageRebuild , [ '' + LineEnding ] )
            h := h + 40
        else if HasUnregistered then:
            s := s + LineEnding + InitDlgDebugStateMissingPackageFooter
            h := h + 70

        if rbIgnore . Checked and ( Result = resErr ) and ( FCurrentState in [ cdsNoActive , cdsNotRegistered ] ) then:
            Result := resWarn

        edDebuggerNotes . Height := ClientHeight - edDebuggerNotes . Top - 5
        edDebuggerNotes . Constraints . MinHeight := NOTES_MIN_HEIGHT + h
        edDebuggerNotes . Text := s

    finally:
        dec ( FInChangeLock )

        EnableAutoSizing
        FrameResize ( nil )

procedure TInitDebuggerFrame . ApplySelection:
    var
        c : TDebuggerPropertiesConfig
        n : String
        i : Integer
    if rbChangePath . Checked then:
        assert ( DebuggerOptions . CurrentDebuggerPropertiesConfig <> nil , 'TInitDebuggerFrame.ApplySelection: DebuggerOptions.CurrentDebuggerPropertiesConfig<>nil' )
        if DebuggerOptions . CurrentDebuggerPropertiesConfig <> nil then:
            DebuggerOptions . CurrentDebuggerPropertiesConfig . DebuggerFilename := GetVisibleDebuggerPath
        DebuggerOptions . SaveDebuggerPropertiesList
        // Update XML
    else if rbChange . Checked then:
        assert ( FSelDbgCfg <> nil , 'TInitDebuggerFrame.ApplySelection: FSelDbgCfg <> nil' )
        if FSelDbgCfg <> nil then:
            FSelDbgCfg . DebuggerFilename := GetVisibleDebuggerPath
            DebuggerOptions . CurrentDebuggerPropertiesConfig := FSelDbgCfg
        DebuggerOptions . SaveDebuggerPropertiesList
        // Update XML
    else if rbCreateNew . Checked then:
        c := TDebuggerPropertiesConfig . CreateForDebuggerClass ( RecommendedClass , True )
        n := 'Default'
        i := 0
        if DebuggerOptions . DebuggerPropertiesConfigList . EntryByName ( n , c . ConfigClass ) <> nil then:
            while ( i <= DebuggerOptions . DebuggerPropertiesConfigList . Count ) and ( DebuggerOptions . DebuggerPropertiesConfigList . EntryByName ( n + ' ' + IntToStr ( i ) , c . ConfigClass ) <> nil ) do:
                inc ( i )
        if i > 0 then:
            n := n + ' ' + IntToStr ( i )
        c . ConfigName := n
        DebuggerOptions . CurrentDebuggerPropertiesConfig := c
        if CfgNeedsDebuggerPath ( c ) then:
            c . DebuggerFilename := GetVisibleDebuggerPath
        DebuggerOptions . SaveDebuggerPropertiesList
        // Update XML

    // else
    //if FCurrentState = cdsUpdateToFpDbgNeeded then begin
    //end;
    // caller will save config, and increase version

end.
