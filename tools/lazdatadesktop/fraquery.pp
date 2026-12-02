unit fraquery

{$mode objfpc}
{$H+}
{$modeswitch typehelpers}

interface

uses Classes , SysUtils , DB , Forms , LCLType , Controls , ComCtrls , ActnList , Dialogs , ExtCtrls , Menus , StdActns , FileUtil , SynEdit , SynHighlighterSQL , fpDatadict , fradata , lazdatadeskstr , sqlscript , sqldb , fpddsqldb , lazddsqlutils , fraparams

type
    TExecuteMode = ( emSingle , emSelection , emScript , emSelectionScript )
    TScriptMode = ( smStopNextError , smStopNoErrors , smAbort )
    TBusyMode = ( bmIdle , bmSingle , bmScript )

    { TQueryFrame }

    TQueryFrame = class ( TFrame ):
        ACloseQuery : TAction
        ACreateCode : TAction
        aCommit : TAction
        aCopyAsSQLConst : TAction
        aCopyAsTStringsAdd : TAction
        aCleanPascalCode : TAction
        aPrepareParameters : TAction
        aRollBack : TAction
        AExecuteSelectionScript : TAction
        AExecuteScript : TAction
        AExecuteSelection : TAction
        AExecuteSingle : TAction
        AExport : TAction
        ASaveSQL : TAction
        ALoadSQL : TAction
        ANextQuery : TAction
        APreviousQuery : TAction
        AExecute : TAction
        ALQuery : TActionList
        aCopy : TEditCopy
        aCut : TEditCut
        aPaste : TEditPaste
        aSelectAll : TEditSelectAll
        MenuItem1 : TMenuItem
        MenuItem2 : TMenuItem
        MenuItem3 : TMenuItem
        MenuItem4 : TMenuItem
        mnuPrevSQL : TMenuItem
        mnuNextSQL : TMenuItem
        mnuSep2 : TMenuItem
        mnuSep : TMenuItem
        mnuSelectAll : TMenuItem
        mnuPaste : TMenuItem
        mnuCopy : TMenuItem
        mnuCut : TMenuItem
        MIExecuteSelectionScript : TMenuItem
        MIExecuteScript : TMenuItem
        MIExecuteSelection : TMenuItem
        MIExecuteSingle : TMenuItem
        ODSQL : TOpenDialog
        PCResult : TPageControl
        FMSQL : TSynEdit
        PMExecute : TPopupMenu
        pmSynEdit : TPopupMenu
        SDSQL : TSaveDialog
        SQuery : TSplitter
        SQLSyn : TSynSQLSyn
        MResult : TSynEdit
        tbPrepareParams : TToolButton
        TSParams : TTabSheet
        TBExecute : TToolButton
        TBSep1 : TToolButton
        TBPrevious : TToolButton
        TBClose : TToolButton
        TBNext : TToolButton
        TBSep2 : TToolButton
        TBLoadSQL : TToolButton
        TBSaveSQL : TToolButton
        TBSep3 : TToolButton
        TBExport : TToolButton
        TBCreateCode : TToolButton
        btnCommit : TToolButton
        btnRollback : TToolButton
        ToolButton5 : TToolButton
        TSResult : TTabSheet
        TSData : TTabSheet
        TBQuery : TToolBar
        procedure aCleanPascalCodeExecute ( Sender : TObject )
        procedure aCommitExecute ( Sender : TObject )
        procedure aCommitUpdate ( Sender : TObject )
        procedure aCopyAsSQLConstExecute ( Sender : TObject )
        procedure aCopyAsTStringsAddExecute ( Sender : TObject )
        procedure AExecuteExecute ( Sender : TObject )
        procedure AExecuteScriptExecute ( Sender : TObject )
        procedure AExecuteSelectionExecute ( Sender : TObject )
        procedure AExecuteSelectionScriptExecute ( Sender : TObject )
        procedure AExecuteSingleExecute ( Sender : TObject )
        procedure aPrepareParametersExecute ( Sender : TObject )
        procedure aRollBackExecute ( Sender : TObject )
        procedure aRollBackUpdate ( Sender : TObject )
        procedure CloseQueryClick ( Sender : TObject )
        procedure HaveNextQuery ( Sender : TObject )
        procedure HavePreviousQuery ( Sender : TObject )
        procedure HaveSQLSelection ( Sender : TObject )
        procedure LoadQueryClick ( Sender : TObject )
        procedure NextQueryClick ( Sender : TObject )
        procedure NotBusy ( Sender : TObject )
        procedure OnMemoKey ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure PreviousQueryClick ( Sender : TObject )
        procedure SaveQueryClick ( Sender : TObject )
        procedure ExportDataClick ( Sender : TObject )
        procedure CreateCodeClick ( Sender : TObject )
        Procedure HaveParamsAvailabe ( Sender : TObject )
        Procedure DataShowing ( Sender : TObject )
        private
        { private declarations }
        FParamFrame : TfraParams
        FEngine : TFPDDEngine
        FQueryHistory : TStrings
        FCurrentQuery : Integer
        FBusy : TBusyMode
        FData : TDataFrame
        FScript : TEventSQLScript
        FScriptMode : TScriptMode
        FErrorCount , FStatementCount : Integer
        FSQLConstName : String
        FSQLQuoteOptions : TQuoteOptions
        FAbortScript : Boolean
        FExecParams : TParams
        procedure AddToResult ( const Msg : String ; SetCursorPos : Boolean = false )
        procedure ClearParams
        procedure ClearResults
        function CountStatements ( const S : String ) : Integer
        function DetermineExecuteMode : TExecuteMode
        // Script events
        procedure DoCommit ( Sender : TObject )
        procedure DoDirective ( Sender : TObject ; Directive , Argument : AnsiString ; var StopExecution : Boolean )
        procedure DoSQLStatement ( Sender : TObject ; Statement : TStrings ; var StopExecution : Boolean )
        // Execute SQL
        procedure DoExecuteQuery ( const Qry : TStrings ; ACount : Integer )
        function GetTransaction : TSQLTransaction
        procedure LocalizeFrame
        function SelectionHint : Boolean
        procedure SetTableNames
        public
        protected
        Function HaveTransaction : Boolean
        Function HaveParams : Boolean
        Function TransactionIsActive : Boolean
        procedure SetEngine ( const AValue : TFPDDEngine )
        Function GetDataset : TDataset
        Procedure CreateControls; virtual;
        Property Transaction : TSQLTransaction Read GetTransaction
        public
        Constructor Create ( AOwner : TComponent ); override;
        Destructor Destroy; override;
        function ExecuteQuery ( const Qry : TStrings ; ACount : Integer = 0 ) : Boolean
        procedure ExecuteScript ( AScript : String )
        procedure SaveQuery ( AFileName : String )
        procedure LoadQuery ( AFileName : String )
        Function AddToHistory ( Qry : String ) : Integer
        Function NextQuery : Integer
        Function PreviousQuery : Integer
        Procedure CloseDataset
        Procedure FreeDataset
        Procedure ExportData
        Procedure CreateCode
        Procedure ActivatePanel
        Property Dataset : TDataset Read GetDataset
        Property Engine : TFPDDEngine Read FEngine Write SetEngine
        Property QueryHistory : TStrings Read FQueryHistory
        Property CurrentQuery : Integer Read FCurrentQuery
        Property Busy : TBusyMode Read FBusy
        Property SQLQuoteOptions : TQuoteOptions Read FSQLQuoteOptions Write FSQLQuoteOptions
        Property SQLConstName : String Read FSQLConstName Write FSQLConstName
        Property ParamFrame : TfraParams Read FParamFrame
        { public declarations }

    { TSQLDBHelper }

    TSQLDBHelper = class helper for TSQLDBDDEngine:
        private
        function GetConn : TSQLConnection
        function GetTrans : TSQLTransaction
        public
        {$IFDEF VER3_2}
        Procedure ApplyParams ( DS : TDataset ; Params : TParams )
        Function RunQuery ( SQL : String ; Params : TParams ) : Integer; overload; {$ENDIF}
        Property SQLConnection : TSQLConnection Read GetConn
        Property Transaction : TSQLTransaction Read GetTrans

implementation

uses Clipbrd , strutils , fpdataexporter , fpcodegenerator

{$r *.lfm}

{ TSQLDBHelper }

function TSQLDBHelper . GetConn : TSQLConnection:
    Result := Connection

function TSQLDBHelper . GetTrans : TSQLTransaction:

    var
        Conn : TSQLConnection

    Conn := SQLConnection
    if Assigned ( Conn ) then:
        Result := Conn . Transaction
    else:
        Result := Nil

{$IFDEF VER3_2}
procedure TSQLDBHelper . ApplyParams ( DS : TDataset ; Params : TParams ):
    if Assigned ( Params ) and ( DS is TSQLQuery ) then:
        TSQLQuery ( DS ) . Params . Assign ( Params )

function TSQLDBHelper . RunQuery ( SQL : String ; Params : TParams ) : Integer:

    var
        Q : TSQLQuery

    Q := CreateSQLQuery ( Nil )
    try:
        Q . SQL . Text := SQL
        if Assigned ( Params ) then:
            ApplyParams ( Q , Params )
        Q . ExecSQL
        Result := 0
    finally:
        Q . Free
{$ENDIF}

constructor TQueryFrame . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FQueryHistory := TStringList . Create
    FCurrentQuery := - 1
    CreateControls
    LocalizeFrame

destructor TQueryFrame . Destroy:
    FreeAndNil ( FQueryHistory )
    inherited Destroy

procedure TQueryFrame . SetEngine ( const AValue : TFPDDEngine ):
    if FEngine = AValue then:
        exit
    If Assigned ( Dataset ) then:
        CloseDataset
        FreeDataset
    FEngine := AValue
    SetTableNames
    TSParams . TabVisible := HaveParams

procedure TQueryFrame . SetTableNames:

    SQLSyn . TableNames . BeginUpdate
    try:
        SQLSyn . TableNames . Clear
        if ( FEngine = Nil ) or Not ( FEngine . Connected ) then:
            exit
        FEngine . GetTableList ( SQLSyn . TableNames )
    finally:
        SQLSyn . TableNames . EndUpdate

function TQueryFrame . HaveTransaction : Boolean:
    Result := ( Dataset is TSQLQuery ) and Assigned ( TSQLQuery ( Dataset ) . SQLTransaction )
    if not Result then:
        if FEngine is TSQLDBDDEngine then:
            Result := Assigned ( TSQLDBDDEngine ( FEngine ) . Transaction )

function TQueryFrame . HaveParams : Boolean:
    {$ifdef VER3_2}
    Result := FEngine is TSQLDBDDEngine
    {$ELSE}
    Result := ecParams in FEngine . EngineCapabilities
    {$endif}

function TQueryFrame . TransactionIsActive : Boolean:
    Result := HaveTransaction
    if Result then:
        if FEngine is TSQLDBDDEngine then:
            Result := TSQLDBDDEngine ( FEngine ) . Transaction . Active

procedure TQueryFrame . ExportDataClick ( Sender : TObject ):
    ExportData

procedure TQueryFrame . CreateCodeClick ( Sender : TObject ):
    CreateCode

function TQueryFrame . GetDataset : TDataset:
    Result := FData . Dataset

procedure TQueryFrame . LocalizeFrame:

    // Localize
    AExecute . Caption := SExecute
    AExecute . Hint := SHintExecute
    APreviousQuery . Caption := SPrevious
    APreviousQuery . Hint := SHintPrevious
    ANextQuery . Caption := SNext
    ANextQuery . Hint := SHintNext
    ALoadSQL . Caption := SLoad
    ALoadSQL . Hint := SHintLoad
    ASaveSQL . Caption := SSave
    ASaveSQL . Hint := SHintSave
    ACloseQuery . Caption := SClose
    ACloseQuery . Hint := SHintClose
    AExport . Caption := SExport
    AExport . Hint := SHintExport
    ACreateCode . Caption := SCreateCode
    ACreateCode . Hint := SHintCreateCode
    ODSQL . Filter := SSQLFilters
    SDSQL . Filter := SSQLFilters
    aCommit . Caption := SCommit
    aCommit . Hint := SCommitTransaction
    aRollback . Caption := SRollback
    aRollBack . Hint := SRollbackransaction

procedure TQueryFrame . CreateControls:

    FData := TDataFrame . Create ( Self )
    FData . Parent := TSData
    FData . Align := alClient
    FData . Visible := True
    FData . ShowExtraButtons := False
    MResult . Lines . Clear
    MResult . Append ( SReadyForSQL )
    FScript := TEventSQLScript . Create ( Self )
    FScript . UseDefines := True
    FScript . UseSetTerm := True
    FScript . UseCommit := True
    FScript . OnSQLStatement := @ DoSQLStatement
    FScript . OnDirective := @ DoDirective
    FScript . OnCommit := @ DoCommit
    PCResult . ActivePage := TSResult
    FParamFrame := TfraParams . Create ( Self )
    FParamFrame . Parent := TSParams
    FParamFrame . Align := alClient

{ ---------------------------------------------------------------------
  Callbacks
  ---------------------------------------------------------------------}

procedure TQueryFrame . OnMemoKey ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    If ( Key = VK_E ) and ( Shift = [ ssCtrl ] ) then:
        AExecute . Execute
        Key := 0

procedure TQueryFrame . ClearResults:

    var
        DS : TDataset

    MResult . Clear
    DS := Dataset
    If Assigned ( DS ) then:
        CloseDataset

function TQueryFrame . CountStatements ( const S : String ) : Integer:

    var
        I : integer

    Result := 1
    For I := 2 To Length ( S ) do:
        If S [ I - 1 ] = ';' then:
            inc ( Result )

function TQueryFrame . DetermineExecuteMode : TExecuteMode:

    if SelectionHint then:
        Result := emSelection
        if CountStatements ( Trim ( FMSQL . SelText ) ) > 1 then:
            Result := emSelectionScript
    else:
        Result := emSingle
        if ( FMSQL . Lines . Count > 300 ) then:
            Result := emScript
        else if CountStatements ( Trim ( FMSQL . Lines . Text ) ) > 1 then:
            result := emScript

procedure TQueryFrame . DoSQLStatement ( Sender : TObject ; Statement : TStrings ; var StopExecution : Boolean ):

    var
        RetryStatement : Boolean
    Application . ProcessMessages
    StopExecution := False
    RetryStatement := False
    Inc ( FStatementCount )
    repeat:
        If not ExecuteQuery ( Statement , FStatementCount ) then:
            If not RetryStatement then:
                Inc ( FErrorCount )
            if ( FScriptMode = smStopNextError ) then:
                Case QuestionDlg ( SErrInScript , SErrInScriptChoice , mtWarning , [ mrYes , SStopOnNextError , mrYesToAll , SStopNoError , mrAbort , SAbortScript , mrRetry , SRetryStatement ] , 0 ) of:
                    mrYesToAll:
                        FScriptMode := smStopNoErrors
                    mrAbort:
                        StopExecution := True
                    mrRetry:
                        RetryStatement := True
                    else:
                        FScriptMode := smStopNextError
    until StopExecution or Not RetryStatement
    if FAbortScript then:
        StopExecution := True
    Application . ProcessMessages

procedure TQueryFrame . DoCommit ( Sender : TObject ):
    if not HaveTransaction then:
        AddToResult ( SErrCommitNotSupported )
    else:
        Transaction . Commit

procedure TQueryFrame . DoDirective ( Sender : TObject ; Directive , Argument : AnsiString ; var StopExecution : Boolean ):
    MResult . Append ( Format ( SErrUnknownDirective , [ Directive , Argument ] ) )
    StopExecution := False
    // Not yet implemented

procedure TQueryFrame . AExecuteExecute ( Sender : TObject ):

    ClearResults
    Case DetermineExecuteMode of:
        emSingle:
            AExecuteSingle . Execute
        emSelection:
            AExecuteSelection . Execute
        emScript:
            AExecuteScript . Execute
        emSelectionScript:
            AExecuteSelectionScript . Execute

procedure TQueryFrame . aCommitExecute ( Sender : TObject ):
    if HaveTransaction then:
        Transaction . Commit

procedure TQueryFrame . aCleanPascalCodeExecute ( Sender : TObject ):
    var
        Src , Dest : TStrings

    Dest := nil
    Src := TStringList . Create
    try:
        Dest := TStringList . Create
        if FMSQL . SelEnd = FMSQL . SelEnd then:
            Src . AddStrings ( FMSQL . Lines )
        else:
            Src . Text := FMSQL . SelText
        UnQuoteSQL ( Src , Dest )
        if FMSQL . SelEnd = FMSQL . SelEnd then:
            FMSQL . Lines := Dest
        else:
            FMSQL . SelText := Dest . Text
    finally:
        Dest . Free
        Src . Free

procedure TQueryFrame . aCommitUpdate ( Sender : TObject ):

    ( Sender as TAction ) . Enabled := HaveTransaction and Transaction . Active

procedure TQueryFrame . aCopyAsSQLConstExecute ( Sender : TObject ):

    var
        Src , Dest : TStrings

    Dest := nil
    Src := TStringList . Create
    try:
        Dest := TStringList . Create
        if FMSQL . SelEnd = FMSQL . SelEnd then:
            Src . AddStrings ( FMSQL . Lines )
        else:
            Src . Text := FMSQL . SelText
        QuoteSQL ( Src , Dest , SQLQuoteOptions , SQLConstName )
        Clipboard . AsText := Dest . Text
    finally:
        Dest . Free
        Src . Free

procedure TQueryFrame . aCopyAsTStringsAddExecute ( Sender : TObject ):
    var
        Src , Dest : TStrings

    Dest := nil
    Src := TStringList . Create
    try:
        Dest := TStringList . Create
        if FMSQL . SelEnd = FMSQL . SelEnd then:
            Src . AddStrings ( FMSQL . Lines )
        else:
            Src . Text := FMSQL . SelText
        QuoteSQL ( Src , Dest , [ qoTStringsAdd ] , SQLConstName )
        Clipboard . AsText := Dest . Text
    finally:
        Dest . Free
        Src . Free

procedure TQueryFrame . AExecuteScriptExecute ( Sender : TObject ):
    ClearResults
    ExecuteScript ( Trim ( FMSQL . Lines . Text ) )

procedure TQueryFrame . AExecuteSelectionExecute ( Sender : TObject ):

    var
        SQL : TStrings

    ClearResults
    SQL := TStringList . Create
    try:
        SQL . Text := FMSQL . SelText
        ExecuteQuery ( SQL )
    finally:
        SQL . Free
        ClearParams

procedure TQueryFrame . AExecuteSelectionScriptExecute ( Sender : TObject ):
    ClearResults
    ExecuteScript ( Trim ( FMSQL . SelText ) )
    ClearParams

procedure TQueryFrame . AExecuteSingleExecute ( Sender : TObject ):
    ClearResults
    ExecuteQuery ( FMSQL . Lines )
    ClearParams

procedure TQueryFrame . ClearParams:

    FreeAndNil ( FExecParams )
    TSParams . TabVisible := False

procedure TQueryFrame . aPrepareParametersExecute ( Sender : TObject ):

    //  ShowMessage(ParamFrame.SGParams.Columns[1].PickList.Text);
    if Assigned ( FExecParams ) then:
        ParamFrame . Params . Clear
        FreeAndNil ( FExecParams )
        PCResult . ActivePage := TSResult
        TSParams . TabVisible := False
    else:
        FExecParams := TParams . Create ( TParam )
        FExecParams . ParseSQL ( FMSQL . Lines . Text , True )
        ParamFrame . Params := FExecParams
        TSParams . TabVisible := True
        PCResult . ActivePage := TSParams

procedure TQueryFrame . aRollBackExecute ( Sender : TObject ):
    if HaveTransaction then:
        Transaction . RollBack

procedure TQueryFrame . aRollBackUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := HaveTransaction and Transaction . Active

procedure TQueryFrame . CloseQueryClick ( Sender : TObject ):

    CloseDataset

procedure TQueryFrame . HaveParamsAvailabe ( Sender : TObject ):

    NotBusy ( Sender )
    ( Sender as TAction ) . Enabled := ( Sender as TAction ) . Enabled and HaveParams

procedure TQueryFrame . DataShowing ( Sender : TObject ):

    var
        DS : TDataset

    DS := Dataset
    ( Sender as TAction ) . Enabled := Assigned ( DS ) and DS . Active

procedure TQueryFrame . HaveNextQuery ( Sender : TObject ):

    ( Sender as TAction ) . Enabled := ( FCurrentQuery < FQueryHistory . Count - 1 )

procedure TQueryFrame . HavePreviousQuery ( Sender : TObject ):

    ( Sender as TAction ) . Enabled := ( FCurrentQuery > 0 )

function TQueryFrame . SelectionHint : Boolean:

    var
        S : String

    S := Trim ( FMSQL . SelText )
    Result := WordCount ( S , [ #10 , #13 , #9 , ' ' ] ) > 1

procedure TQueryFrame . HaveSQLSelection ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := SelectionHint

procedure TQueryFrame . NextQueryClick ( Sender : TObject ):

    NextQuery

procedure TQueryFrame . NotBusy ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := FBusy = bmIdle

procedure TQueryFrame . PreviousQueryClick ( Sender : TObject ):

    PreviousQuery

procedure TQueryFrame . LoadQueryClick ( Sender : TObject ):

    With ODSQL do:
        Options := [ ofFileMustExist ]
        If Execute then:
            LoadQuery ( FileName )

procedure TQueryFrame . SaveQueryClick ( Sender : TObject ):

    With SDSQL . Create ( Self ) do:
        If Execute then:
            SaveQuery ( FileName )

{ ---------------------------------------------------------------------
  Actual commands
  ---------------------------------------------------------------------}

procedure TQueryFrame . LoadQuery ( AFileName : String ):

    FMSQL . Lines . LoadFromFile ( AFileName )

function TQueryFrame . AddToHistory ( Qry : String ) : Integer:

    var
        I : Integer

    I := FQueryHistory . IndexOf ( Qry )
    If ( I = - 1 ) then:
        FCurrentQuery := FQueryHistory . Add ( Qry )
    else:
        FQueryHistory . Move ( I , FQueryHistory . Count - 1 )
        FCurrentQuery := FQueryHistory . Count - 1
    Result := FCurrentQuery

function TQueryFrame . NextQuery : Integer:
    If FCurrentQuery < FQueryHistory . Count - 1 then:
        Inc ( FCurrentQuery )
        FMSQL . Lines . Text := FQueryHistory [ FCurrentQuery ]
    Result := FCurrentQuery

function TQueryFrame . PreviousQuery : Integer:
    If ( FCurrentQuery > 0 ) then:
        Dec ( FCurrentQuery )
        FMSQL . Lines . Text := FQueryHistory [ FCurrentQuery ]
    Result := FCurrentQuery

procedure TQueryFrame . SaveQuery ( AFileName : String ):

    FMSQL . Lines . SaveToFile ( AFileName )

procedure TQueryFrame . DoExecuteQuery ( const Qry : TStrings ; ACount : Integer ):

    var
        DS : TDataset
        SQL , S , RowsAff : String
        N : Integer
        TS , TE : TDateTime

    RowsAff := ''
    TS := Now
    if ACount <> 0 then:
        AddToResult ( Format ( SExecutingSQLStatementCount , [ DateTimeToStr ( TS ) , ACount ] ) )
    else:
        AddToResult ( Format ( SExecutingSQLStatement , [ DateTimeToStr ( TS ) ] ) )
    For S in Qry do:
        AddToResult ( S , False )
    If Not assigned ( FEngine ) then:
        Raise Exception . Create ( SErrNoEngine )
    if Assigned ( FExecParams ) then:
        FExecParams . Assign ( ParamFrame . Params )
    SQL := Qry . Text
    S := ExtractDelimited ( 1 , Trim ( SQL ) , [ ' ' , #9 , #13 , #10 ] )
    If ( IndexText ( S , [ 'With' , 'SELECT' ] ) = - 1 ) then:
        if HaveParams and Assigned ( FExecParams ) then:
            {$IFDEF VER3_2}
            if FEngine is TSQLDBDDEngine then:
                N := TSQLDBDDEngine ( FEngine ) . RunQuery ( SQL , FExecParams )
            {$ELSE}
            FEngine . RunQuery ( SQL , FExecParams )
            {$ENDIF}
        else:
            N := FEngine . RunQuery ( SQL )
        TE := Now
        If ecRowsAffected in FEngine . EngineCapabilities then:
            RowsAff := Format ( SRowsAffected , [ N ] )
        TSData . TabVisible := False
        TSParams . TabVisible := False
        PCResult . ActivePage := TSResult
    else:
        DS := Dataset
        If Assigned ( DS ) then:
            FEngine . SetQueryStatement ( SQL , DS )
        else:
            DS := FEngine . CreateQuery ( SQL , Self )
            FData . Dataset := DS
        TSData . TabVisible := true
        TSParams . TabVisible := False
        PCResult . ActivePage := TSData
        FData . Visible := True
        if HaveParams and Assigned ( FExecParams ) then:
            {$IFDEF VER3_2}
            if FEngine is TSQLDBDDEngine then:
                TSQLDBDDEngine ( FEngine ) . ApplyParams ( DS , FExecParams )
            {$ELSE}
            FEngine . ApplyParams ( DS , FExecParams )
            {$ENDIF}
        DS . Open
        TE := Now
        RowsAff := Format ( SRecordsFetched , [ DS . RecordCount ] )
    AddToResult ( Format ( SSQLExecutedOK , [ DateTimeToStr ( TE ) ] ) )
    AddToResult ( Format ( SExecutionTime , [ FormatDateTime ( 'hh:nn:ss.zzz' , TE - TS , [ fdoInterval ] ) ] ) , RowsAff = '' )
    if ( RowsAff <> '' ) then:
        AddToResult ( RowsAff , True )
    AddToHistory ( SQL )
    ACloseQuery . Update

function TQueryFrame . GetTransaction : TSQLTransaction:
    Result := Nil
    if ( Dataset is TSQLQuery ) then:
        Result := TSQLQuery ( Dataset ) . SQLTransaction
    if ( Result = Nil ) then:
        if FEngine is TSQLDBDDEngine then:
            Result := TSQLDBDDEngine ( FEngine ) . Transaction

procedure TQueryFrame . AddToResult ( const Msg : String ; SetCursorPos : Boolean ):

    var
        MsgLines : TStringList

    MsgLines := TStringList . Create
    try:
        MsgLines . Text := Msg
        MResult . Lines . AddStrings ( MsgLines )
        if SetCursorPos then:
            MResult . SelStart := Length ( MResult . Text )
            MResult . EnsureCursorPosVisible
    finally:
        MsgLines . Free

function TQueryFrame . ExecuteQuery ( const Qry : TStrings ; ACount : Integer ) : Boolean:

    var
        Msg : String

    Result := False
    if ACount > 0 then:
        FBusy := bmScript
    else:
        FBusy := bmSingle
    try:
        try:
            DoExecuteQuery ( Qry , ACount )
            Result := True
        except:
            {$IFNDEF VER2_6}
            on Ed : ESQLDatabaseError do:
                Msg := Ed . Message
                if Ed . ErrorCode <> 0 then:
                    Msg := Msg + sLineBreak + Format ( SSQLErrorCode , [ Ed . ErrorCode ] )
                if ( Ed . SQLState <> '' ) then:
                    Msg := Msg + sLineBreak + Format ( SSQLStatus , [ Ed . SQLState ] )
            {$ENDIF}
            On E : EDatabaseError do:
                Msg := E . Message
        if ( Msg <> '' ) then:
            PCResult . ActivePage := TSResult
            AddToResult ( Msg , True )
    finally:
        TSParams . TabVisible := False
        if ACount <= 0 then:
            FBusy := bmIdle

procedure TQueryFrame . ExecuteScript ( AScript : String ):

    FStatementCount := 0
    FErrorCount := 0
    FScriptMode := smStopNextError

    FBusy := bmScript
    try:
        FScript . Script . Text := AScript
        FScript . Execute
        If Fscript . Aborted then:
            MResult . Append ( Format ( SScriptAborted , [ FStatementCount ] ) )
        else:
            MResult . Append ( Format ( SScriptCompleted , [ FStatementCount ] ) )
        if FErrorCount > 0 then:
            MResult . Append ( Format ( SScriptErrorCount , [ FErrorCount ] ) )
    finally:
        FBusy := bmIdle

procedure TQueryFrame . CloseDataset:
    if FBusy = bmScript then:
        FAbortScript := True
    else:
        fBusy := bmSingle
        try:
            FData . Dataset . Close
            FData . Visible := False
            ACloseQuery . Update
        finally:
            FBusy := bmIdle

procedure TQueryFrame . FreeDataset:

    var
        D : TDataset

    D := FData . Dataset
    FData . Dataset := Nil
    D . Free

procedure TQueryFrame . ExportData:

    With TFPDataExporter . Create ( Dataset ) do:
        try:
            Execute
        finally:
            Free

procedure TQueryFrame . CreateCode:
    With TFPCodeGenerator . Create ( Dataset ) do:
        try:
            SQL := FMSQL . Lines
            DataSet := Self . Dataset
            Execute
        finally:
            Free

procedure TQueryFrame . ActivatePanel:
    If SQLSyn . TableNames . Count = 0 then:
        SetTableNames
end.
