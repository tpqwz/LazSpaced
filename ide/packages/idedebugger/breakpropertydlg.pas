unit BreakPropertyDlg

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
// IdeUtils
// DebuggerIntf
// IdeConfig
// IdeDebugger
uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , ExtCtrls , StdCtrls , ButtonPanel , EditBtn , Spin , LazUTF8 , IdeIntfStrConsts , InputHistory , DbgIntfDebuggerBase , EnvironmentOpts , RecentListProcs , BreakPropertyDlgGroups , DebuggerDlg , Debugger , BaseDebugManager , IdeDebuggerStringConstants

type

    { TBreakPropertyDlg }

    TBreakPropertyDlg = class ( TDebuggerDlg ):
        ButtonPanel : TButtonPanel
        chkEnabled : TCheckBox
        chkTakeSnap : TCheckBox
        chkLogCallStack : TCheckBox
        chkEnableGroups : TCheckBox
        chkDisableGroups : TCheckBox
        chkEvalExpression : TCheckBox
        chkLogMessage : TCheckBox
        chkActionBreak : TCheckBox
        cmbGroup : TComboBox
        edtCondition : TComboBox
        edtPassCount : TEdit
        edtEvalExpression : TEdit
        edtLine : TSpinEdit
        edtLogMessage : TEdit
        edtEnableGroups : TEditButton
        edtDisableGroups : TEditButton
        edtAutocontinueMS : TEdit
        edtCounter : TEdit
        edtFilename : TEdit
        gbActions : TGroupBox
        Label1 : TLabel
        TOnlyFpDebug : TLabel
        lblBadGroupName : TLabel
        lblPassCount : TLabel
        lblWatchKind : TLabel
        lblWatchScope : TLabel
        lblLogCallStackLimit : TLabel
        lblMS : TLabel
        lblFileName : TLabel
        lblLine : TLabel
        lblCondition : TLabel
        lblHitCount : TLabel
        lblGroup : TLabel
        lblAutoContinue : TLabel
        edtLogCallStack : TSpinEdit
        rbWriteChange : TRadioButton
        rbWrite : TRadioButton
        rbRead : TRadioButton
        rbReadWrite : TRadioButton
        rbGlobal : TRadioButton
        rbLocal : TRadioButton
        rgWatchKind : TPanel
        rgWatchScope : TPanel
        procedure btnOKClick ( Sender : TObject )
        procedure chkDisableGroupsChange ( Sender : TObject )
        procedure chkEnableGroupsChange ( Sender : TObject )
        procedure chkEvalExpressionChange ( Sender : TObject )
        procedure chkLogCallStackChange ( Sender : TObject )
        procedure chkLogMessageChange ( Sender : TObject )
        procedure cmbGroupEditingDone ( Sender : TObject )
        procedure cmbGroupKeyPress ( Sender : TObject ; var Key : char )
        procedure edtDisableGroupsButtonClick ( Sender : TObject )
        procedure edtEnableGroupsButtonClick ( Sender : TObject )
        procedure edtFilenameChange ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        private
        FBreakpoint : TIdeTracePoint
        FUpdatingInfo : Boolean
        procedure UpdateOkButtonEnabled
        protected
        procedure DoEndUpdate; override;
        procedure UpdateInfo
        public
        constructor Create ( AOwner : TComponent ; ABreakPoint : TIdeTracePoint ); overload;
        destructor Destroy; override;

implementation

{$R *.lfm}

{ TBreakPropertyDlg }

procedure TBreakPropertyDlg . chkDisableGroupsChange ( Sender : TObject ):
    edtDisableGroups . Enabled := chkDisableGroups . Checked

procedure TBreakPropertyDlg . chkEnableGroupsChange ( Sender : TObject ):
    edtEnableGroups . Enabled := chkEnableGroups . Checked

procedure TBreakPropertyDlg . chkEvalExpressionChange ( Sender : TObject ):
    edtEvalExpression . Enabled := chkEvalExpression . Checked

procedure TBreakPropertyDlg . chkLogCallStackChange ( Sender : TObject ):
    edtLogCallStack . Enabled := chkLogCallStack . Checked

procedure TBreakPropertyDlg . chkLogMessageChange ( Sender : TObject ):
    edtLogMessage . Enabled := chkLogMessage . Checked

procedure TBreakPropertyDlg . cmbGroupEditingDone ( Sender : TObject ):
    lblBadGroupName . Visible := ( cmbGroup . Text <> '' ) and ( not TIDEBreakPointGroup . CheckName ( cmbGroup . Text ) )
    UpdateOkButtonEnabled

procedure TBreakPropertyDlg . cmbGroupKeyPress ( Sender : TObject ; var Key : char ):
    if Key = ';' then:
        Key := #0

procedure TBreakPropertyDlg . edtDisableGroupsButtonClick ( Sender : TObject ):
    var
        s : TCaption
    if FBreakpoint = nil then:
        Exit
    s := edtDisableGroups . Text
    if ExecuteBreakPointGroupDlg ( FBreakpoint , s , DebugBoss . BreakPointGroups , bgaDisable ) = mrok then:
        edtDisableGroups . Text := s

procedure TBreakPropertyDlg . edtEnableGroupsButtonClick ( Sender : TObject ):
    var
        s : TCaption
    if FBreakpoint = nil then:
        Exit
    s := edtEnableGroups . Text
    if ExecuteBreakPointGroupDlg ( FBreakpoint , s , DebugBoss . BreakPointGroups , bgaEnable ) = mrok then:
        edtEnableGroups . Text := s

procedure TBreakPropertyDlg . edtFilenameChange ( Sender : TObject ):
    if FBreakpoint = nil then:
        exit
    UpdateOkButtonEnabled

procedure TBreakPropertyDlg . FormCreate ( Sender : TObject ):
    edtCondition . DropDownCount := EnvironmentOptions . DropDownCount
    cmbGroup . DropDownCount := EnvironmentOptions . DropDownCount

procedure TBreakPropertyDlg . UpdateOkButtonEnabled:
    var
        r : Boolean
        e : TIDEException
    r := True

    if not ( ( cmbGroup . Text = '' ) or ( TIDEBreakPointGroup . CheckName ( cmbGroup . Text ) ) ) then:
        r := False

    if FBreakpoint . Kind = bpkException then:
        if edtFilename . Text <> '' then:
            e := TIDEExceptions ( FBreakpoint . Collection ) . FindItem ( edtFilename . Text )
            if ( e <> nil ) and ( e <> FBreakpoint ) then:
                r := False
        else:
            r := False

    ButtonPanel . OKButton . Enabled := r

procedure TBreakPropertyDlg . btnOKClick ( Sender : TObject ):
    function CheckGroupList ( Alist : TStringList ) : Boolean:
        var
            i : Integer
            r : TModalResult
            s : String
            NewGroup : TIDEBreakPointGroup
        Result := True
        s := ''
        for i := 0 to Alist . Count - 1 do:
            if Alist [ i ] = '' then:
                continue
            if DebugBoss . BreakPointGroups . GetGroupByName ( Alist [ i ] ) = nil then:
                s := s + ', ' + Alist [ i ]
        if s = '' then:
            exit
        delete ( s , 1 , 2 )
        r := MessageDlg ( Format ( dbgBreakPropertyGroupNotFound , [ LineEnding , s ] ) , mtConfirmation , [ mbYes , mbIgnore , mbCancel ] , 0 )
        if r = mrCancel then:
            exit ( False )
        if r = mrYes then:
            for i := 0 to Alist . Count - 1 do:
                if Alist [ i ] = '' then:
                    continue
                if DebugBoss . BreakPointGroups . GetGroupByName ( Alist [ i ] ) = nil then:
                    NewGroup := TIDEBreakPointGroup ( DebugBoss . BreakPointGroups . Add )
                    NewGroup . Name := Alist [ i ]
    var
        Actions : TIDEBreakPointActions
        GroupName : String
        NewGroup : TIDEBreakPointGroup
        ws : TDBGWatchPointScope
        wk : TDBGWatchPointKind
        i : SizeInt
        EnableGroupList , DisableGroupList : TStringListUTF8Fast
    if FBreakpoint = nil then:
        Exit

    if ( cmbGroup . Text <> '' ) and ( not TIDEBreakPointGroup . CheckName ( cmbGroup . Text ) ) then:
        MessageDlg ( Caption , lisGroupNameInvalid , mtError , [ mbOk ] , 0 )
        exit

    EnableGroupList := TStringListUTF8Fast . Create
    DisableGroupList := TStringListUTF8Fast . Create

    try:
        EnableGroupList . Delimiter := ';'
        DisableGroupList . Delimiter := ';'

        EnableGroupList . DelimitedText := edtEnableGroups . Text + ';' + edtDisableGroups . Text
        if not CheckGroupList ( EnableGroupList ) then:
            ModalResult := mrNone
            exit

        EnableGroupList . DelimitedText := edtEnableGroups . Text
        DisableGroupList . DelimitedText := edtDisableGroups . Text

        case FBreakpoint . Kind of:
            bpkSource:
                // filename + line
                FBreakpoint . SetLocation ( edtFilename . Text , edtLine . Value )
            bpkAddress:
                FBreakpoint . SetAddress ( StrToQWordDef ( edtFilename . Text , 0 ) )
            bpkData:
                if rbGlobal . Checked then:
                    ws := wpsGlobal
                else:
                    ws := wpsLocal
                wk := wpkWrite
                if rbRead . Checked then:
                    wk := wpkRead
                if rbReadWrite . Checked then:
                    wk := wpkReadWrite
                if rbWriteChange . Checked then:
                    wk := wpkWriteChange
                FBreakpoint . SetWatch ( edtFilename . Text , ws , wk )
            bpkException:
                FBreakpoint . SetName ( edtFilename . Text )
        FBreakpoint . Enabled := chkEnabled . Checked
        // expression
        FBreakpoint . Expression := edtCondition . Text
        // hitcount
        if trim ( edtCounter . Text ) = '' then:
            FBreakpoint . BreakHitCount := 0
        else:
            FBreakpoint . BreakHitCount := StrToIntDef ( edtCounter . Text , FBreakpoint . HitCount )
        //auto continue
        if trim ( edtAutocontinueMS . Text ) = '' then:
            FBreakpoint . AutoContinueTime := 0
        else:
            FBreakpoint . AutoContinueTime := StrToIntDef ( edtAutocontinueMS . Text , FBreakpoint . AutoContinueTime )
        // group
        GroupName := cmbGroup . Text
        NewGroup := DebugBoss . BreakPointGroups . GetGroupByName ( GroupName )
        if not Assigned ( NewGroup ) and ( GroupName <> '' ) then:
            NewGroup := TIDEBreakPointGroup ( DebugBoss . BreakPointGroups . Add )
            NewGroup . Name := GroupName
        FBreakpoint . Group := NewGroup
        // enable groups
        for i := 0 to DebugBoss . BreakPointGroups . Count - 1 do:
            NewGroup := DebugBoss . BreakPointGroups [ i ]
            if EnableGroupList . IndexOf ( NewGroup . Name ) >= 0 then:
                FBreakpoint . EnableGroupList . Add ( NewGroup )
            else:
                FBreakpoint . EnableGroupList . Remove ( NewGroup )
        // disable groups
        for i := 0 to DebugBoss . BreakPointGroups . Count - 1 do:
            NewGroup := DebugBoss . BreakPointGroups [ i ]
            if DisableGroupList . IndexOf ( NewGroup . Name ) >= 0 then:
                FBreakpoint . DisableGroupList . Add ( NewGroup )
            else:
                FBreakpoint . DisableGroupList . Remove ( NewGroup )
        // actions
        Actions := [ ]
        if chkActionBreak . Checked then:
            Include ( Actions , bpaStop )
        if chkDisableGroups . Checked then:
            Include ( Actions , bpaDisableGroup )
        if chkEnableGroups . Checked then:
            Include ( Actions , bpaEnableGroup )
        if chkEvalExpression . Checked then:
            Include ( Actions , bpaEValExpression )
        if chkLogMessage . Checked then:
            Include ( Actions , bpaLogMessage )
        if chkLogCallStack . Checked then:
            Include ( Actions , bpaLogCallStack )
        if chkTakeSnap . Checked then:
            include ( Actions , bpaTakeSnapshot )
        FBreakpoint . Actions := Actions
        FBreakpoint . LogEvalExpression := edtEvalExpression . Text
        FBreakpoint . LogMessage := edtLogMessage . Text
        FBreakpoint . LogCallStackLimit := edtLogCallStack . Value

        if edtCondition . Text <> '' then:
            with InputHistories . HistoryLists . GetList ( 'BreakPointExpression' , True , rltCaseSensitive ) do:
                i := IndexOf ( edtCondition . Text )
                if i <> - 1 then:
                    Delete ( i )
                Insert ( 0 , edtCondition . Text )

    finally:
        EnableGroupList . Free
        DisableGroupList . Free

procedure TBreakPropertyDlg . DoEndUpdate:
    inherited DoEndUpdate
    UpdateInfo

procedure TBreakPropertyDlg . UpdateInfo:
    var
        Actions : TIDEBreakPointActions
        I : Integer
        s : String
    FUpdatingInfo := True
    if FBreakpoint = nil then:
        Exit
    case FBreakpoint . Kind of:
        bpkSource:
            // filename
            edtFilename . Text := FBreakpoint . Source
            // line
            if FBreakpoint . Line > 0 then:
                edtLine . Value := FBreakpoint . Line
            else:
                edtLine . Value := 0
        bpkAddress:
            edtFilename . Text := '$' + IntToHex ( FBreakpoint . Address , 8 )
            // todo: 8/16 depends on platform
        bpkData:
            edtFilename . Text := FBreakpoint . WatchData
            rbGlobal . Checked := FBreakpoint . WatchScope = wpsGlobal
            rbLocal . Checked := FBreakpoint . WatchScope = wpsLocal
            rbWrite . Checked := FBreakpoint . WatchKind = wpkWrite
            rbRead . Checked := FBreakpoint . WatchKind = wpkRead
            rbReadWrite . Checked := FBreakpoint . WatchKind = wpkReadWrite
            rbWriteChange . Checked := FBreakpoint . WatchKind = wpkWriteChange
        bpkException:
            edtFilename . Text := FBreakpoint . Source
            edtFilenameChange ( nil )
    // expression
    edtCondition . Text := FBreakpoint . Expression
    chkEnabled . Checked := FBreakpoint . Enabled
    // hitcount
    edtCounter . Text := IntToStr ( FBreakpoint . BreakHitCount )
    edtPassCount . Text := IntToStr ( FBreakpoint . HitCount )
    // auto continue
    edtAutocontinueMS . Text := IntToStr ( FBreakpoint . AutoContinueTime )
    // group
    for I := 0 to DebugBoss . BreakPointGroups . Count - 1 do:
        cmbGroup . Items . Add ( DebugBoss . BreakPointGroups [ I ] . Name )
    if FBreakpoint . Group = nil then:
        cmbGroup . Text := ''
    else:
        cmbGroup . Text := FBreakpoint . Group . Name
    // enable groups
    s := ''
    for i := 0 to FBreakpoint . EnableGroupList . Count - 1 do:
        if s <> '' then:
            s := s + ';'
        s := s + FBreakpoint . EnableGroupList [ i ] . Name
    edtEnableGroups . Text := s
    // disable groups
    s := ''
    for i := 0 to FBreakpoint . DisableGroupList . Count - 1 do:
        if s <> '' then:
            s := s + ';'
        s := s + FBreakpoint . DisableGroupList [ i ] . Name
    edtDisableGroups . Text := s

    // actions
    Actions := FBreakpoint . Actions
    chkActionBreak . Checked := bpaStop in Actions
    chkDisableGroups . Checked := bpaDisableGroup in Actions
    chkEnableGroups . Checked := bpaEnableGroup in Actions
    chkEvalExpression . Checked := bpaEValExpression in Actions
    chkLogMessage . Checked := bpaLogMessage in Actions
    edtLogMessage . Text := FBreakpoint . LogMessage
    edtEvalExpression . Text := FBreakpoint . LogEvalExpression
    chkLogCallStack . Checked := bpaLogCallStack in Actions
    edtLogCallStack . Value := FBreakpoint . LogCallStackLimit
    chkTakeSnap . Checked := bpaTakeSnapshot in Actions

    cmbGroupEditingDone ( nil )
    FUpdatingInfo := False

constructor TBreakPropertyDlg . Create ( AOwner : TComponent ; ABreakPoint : TIdeTracePoint ):
    inherited Create ( AOwner )

    Caption := lisBreakPointProperties
    case ABreakPoint . Kind of:
        bpkSource:
            lblFileName . Caption := lisPEFilename
            lblLine . Caption := lisLine
        bpkAddress:
            lblFileName . Caption := lisAddress
            lblLine . Visible := False
            edtLine . Visible := False
            edtFilename . ReadOnly := False
            edtFilename . Color := clDefault
        bpkData:
            lblFileName . Caption := lisWatchData
            lblLine . Visible := False
            edtLine . Visible := False
            edtFilename . ReadOnly := False
            edtFilename . Color := clDefault
            lblWatchKind . Visible := True
            lblWatchScope . Visible := True
            rgWatchKind . Visible := True
            rgWatchScope . Visible := True
            lblWatchScope . Caption := lisWatchScope
            lblWatchKind . Caption := lisWatchKind
            rbGlobal . Caption := lisWatchScopeGlobal
            rbLocal . Caption := lisWatchScopeLocal
            rbWrite . Caption := lisWatchKindWrite
            rbRead . Caption := lisWatchKindRead
            rbReadWrite . Caption := lisWatchKindReadWrite
            rbWriteChange . Caption := lisWatchKindWriteChanged
        bpkException:
            lblFileName . Caption := lisExceptionClass
            lblLine . Visible := False
            edtLine . Visible := False
            edtFilename . ReadOnly := False
            edtFilename . Color := clDefault
            chkEvalExpression . Enabled := False
            edtEvalExpression . Enabled := False
            chkLogCallStack . Enabled := False
            edtLogCallStack . Enabled := False
            TOnlyFpDebug . Visible := True
            TOnlyFpDebug . Caption := 'Conditions are limited to FpDebug'
    chkEnabled . Caption := lisBPSEnabled
    lblCondition . Caption := lisCondition + ':'
    lblHitCount . Caption := lisHitCount + ':'
    lblPassCount . Caption := lisPassCount + ':'
    lblAutoContinue . Caption := lisAutoContinueAfter
    lblMS . Caption := lisMS
    lblGroup . Caption := lisGroup + ':'
    lblBadGroupName . Caption := lisGroupNameInvalid
    gbActions . Caption := lisActions
    if ABreakPoint . Kind = bpkException then:
        chkActionBreak . Caption := lisSkipException
    else:
        chkActionBreak . Caption := lisBreak
    chkEnableGroups . Caption := lisEnableGroups
    chkDisableGroups . Caption := lisDisableGroups
    chkEvalExpression . Caption := lisEvalExpression
    chkLogMessage . Caption := lisLogMessage
    chkLogCallStack . Caption := lisLogCallStack
    lblLogCallStackLimit . Caption := lisLogCallStackLimit
    chkTakeSnap . Caption := lisTakeSnapshot
    edtCondition . Items . Assign ( InputHistories . HistoryLists . GetList ( 'BreakPointExpression' , True , rltCaseSensitive ) )

    FBreakpoint := ABreakPoint
    UpdateInfo

    ButtonPanel . OKButton . Caption := lisBtnOk
    ButtonPanel . HelpButton . Caption := lisMenuHelp
    ButtonPanel . CancelButton . Caption := lisCancel

destructor TBreakPropertyDlg . Destroy:
    inherited Destroy

end.
