unit SQLStringsPropertyEditorDlg

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
// SynEdit
// SqlDb
uses Classes , SysUtils , StrUtils , SQLDb , db , fpsqltree , fpsqlparser , Forms , Controls , Graphics , Dialogs , ButtonPanel , ComCtrls , StdCtrls , Clipbrd , DBGrids , Menus , FileUtil , LazStringUtils , SrcEditorIntf , EditorOptionsIntf , SynEdit , SynHighlighterSQL , sqldbstrconst

type

    { TSQLStringsPropertyEditorDlg }

    TSQLStringsPropertyEditorDlg = class ( TForm ):
        ButtonsPanel : TButtonPanel
        CbxMetaData : TComboBox
        MIPaste : TMenuItem
        MetaDBGrid : TDBGrid
        EdtObject : TEdit
        ImageList : TImageList
        Label1 : TLabel
        MIMeta : TMenuItem
        MIMetaColumns : TMenuItem
        MICheck : TMenuItem
        MICreateConstant : TMenuItem
        MICleanup : TMenuItem
        PMSQL : TPopupMenu
        PMMeta : TPopupMenu
        ResultDBGrid : TDBGrid
        SQLDataSource : TDatasource
        OpenDialog : TOpenDialog
        PageControl : TPageControl
        SaveDialog : TSaveDialog
        SQLDataSource1 : TDatasource
        SQLEditor : TSynEdit
        SQLHighlighter : TSynSQLSyn
        EditorTabSheet : TTabSheet
        ResultTabSheet : TTabSheet
        SQLQuery : TSQLQuery
        MetaTabSheet : TTabSheet
        SQLMeta : TSQLQuery
        TBConst : TToolButton
        ToolBar : TToolBar
        OpenToolButton : TToolButton
        SaveToolButton : TToolButton
        DividerToolButton : TToolButton
        ExecuteToolButton : TToolButton
        TBCheck : TToolButton
        procedure MetaDBGridDblClick ( Sender : TObject )
        procedure ExecuteToolButtonClick ( Sender : TObject )
        procedure FormShow ( Sender : TObject )
        procedure MICleanupClick ( Sender : TObject )
        procedure MICreateConstantClick ( Sender : TObject )
        procedure MIMetaColumnsClick ( Sender : TObject )
        procedure MIPasteClick ( Sender : TObject )
        procedure OpenToolButtonClick ( Sender : TObject )
        procedure SaveToolButtonClick ( Sender : TObject )
        procedure SQLEditorMouseDown ( Sender : TObject ; Button : TMouseButton ; {%H-} Shift : TShiftState ; X , Y : Integer )
        procedure TBCheckClick ( Sender : TObject )
        procedure TBConstClick ( Sender : TObject )
        private
        { private declarations }
        FMetaFromSynedit : Boolean
        FConnection : TSQLConnection
        FISSQLScript : Boolean
        FTransaction : TSQLTransaction
        FWordUnderCursor : string
        function CheckConnection : boolean
        procedure CheckSQLSyntax ( {%H-} SQL : TStrings )
        procedure CleanupDelphiCode
        procedure CreateConstant
        procedure ShowMetaData
        public
        { public declarations }
        constructor Create ( AOwner : TComponent ); override;
        published
        property Connection : TSQLConnection read FConnection write FConnection
        property Transaction : TSQLTransaction read FTransaction write FTransaction
        Property IsSQLScript : Boolean Read FISSQLScript Write FIsSQLScript

implementation

{$R *.lfm}

{ TSQLStringsPropertyEditorDlg }

//----------------------------------------------------------------//
constructor TSQLStringsPropertyEditorDlg . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    IDEEditorOptions . GetSynEditorSettings ( SQLEditor )
    IDEEditorOptions . GetHighlighterSettings ( SQLHighlighter )
    EditorTabSheet . Caption := SSQLTabCaption
    ResultTabSheet . Caption := SResultTabCaption
    MetaTabSheet . Caption := SMetaTabCaption
    OpenToolButton . Hint := SLoadSQLCodeHint
    SaveToolButton . Hint := SSaveSQLCodeHint
    ExecuteToolButton . Hint := SRunSQLCodeHint
    TBCheck . Hint := SQuickCheckOfSQLSyntaxHint
    TBConst . Hint := SCreateStringConstant
    CbxMetaData . Items . Add ( SMetaTables )
    CbxMetaData . Items . Add ( SMetaSysTables )
    CbxMetaData . Items . Add ( SMetaColumns )
    CbxMetaData . Items . Add ( SMetaProcedures )

//----------------------------------------------------------//
function TSQLStringsPropertyEditorDlg . CheckConnection : boolean:
    Result := ( Assigned ( FConnection ) ) and ( Assigned ( FTransaction ) ) and ( FConnection . Connected )

//------------------------------------------------------------------------//
procedure TSQLStringsPropertyEditorDlg . OpenToolButtonClick ( Sender : TObject ):
    if ( OpenDialog . Execute ) then:
        SQLEditor . Lines . LoadFromFile ( OpenDialog . FileName )

//---------------------------------------------------------------------------//
procedure TSQLStringsPropertyEditorDlg . ExecuteToolButtonClick ( Sender : TObject ):
    FMetaFromSynedit := Sender . ClassNameIs ( 'TMenuItem' )
    if PageControl . ActivePage = MetaTabSheet then:
        ShowMetaData
    else:
        try:
            SQLQuery . Close
            SQLQuery . SQL . Text := SQLEditor . Text
            SQLQuery . Open
            PageControl . ActivePage := ResultTabSheet
        except:
            on e : Exception do:
                MessageDlg ( e . Message , mtError , [ mbOK ] , 0 )

procedure TSQLStringsPropertyEditorDlg . MetaDBGridDblClick ( Sender : TObject ):
    if assigned ( MetaDBGrid . SelectedField ) and ( MetaDBGrid . SelectedField . Value <> NULL ) then:
        if FMetaFromSynedit then:
            MIPasteClick ( Sender )
        else:
            EdtObject . Text := MetaDBGrid . SelectedField . AsString

//-------------------------------------------------------------//
procedure TSQLStringsPropertyEditorDlg . FormShow ( Sender : TObject ):

    var
        D : TSQLDialect

    TBCheck . Visible := True
    MICheck . Visible := True
    D := sqlStandard
    If Assigned ( FConnection ) then:
        if LazStartsText ( 'tib' , FConnection . ClassName ) then:
            D := sqlinterbase6
        else if LazStartsText ( 'toracle' , FConnection . ClassName ) then:
            D := sqloracle
        else if LazStartsText ( 'tmysql' , FConnection . ClassName ) then:
            D := sqlmysql
    if ( CheckConnection ) then:
        SQLQuery . DataBase := FConnection
        SQLQuery . Transaction := FTransaction
        SQLMeta . DataBase := FConnection
        SQLMeta . Transaction := FTransaction
        ResultTabSheet . TabVisible := True
        MetaTabSheet . TabVisible := True
        ExecuteToolButton . Visible := True
        FConnection . GetTableNames ( SQLHighLighter . TableNames )
    else:
        ResultTabSheet . TabVisible := False
        MetaTabSheet . TabVisible := False
        ExecuteToolButton . Visible := False
    SQLHighlighter . SQLDIalect := D
    SQLHighlighter . Enabled := True
    CbxMetaData . ItemIndex := 0
    {$ifdef unix}
    // keep this only because of gtk1
    {$ifdef LCLGtk}
    SQLEditor . Font . Name := '-adobe-courier-medium-r-normal-*-8-*-*-*-m-*-iso10646-1'
    {$endif}
    {$endif}
    SQLEditor . SetFocus

procedure TSQLStringsPropertyEditorDlg . MICleanupClick ( Sender : TObject ):

    CleanupDelphiCode

procedure TSQLStringsPropertyEditorDlg . CleanupDelphiCode:

    var
        L : TStringList
        I , J , K : Integer
        S : String
    L := TStringList . Create
    try:
        L . Assign ( SQLEditor . Lines )
        For I := 0 to L . Count - 1 do:
            S := L [ i ]
            K := 0
            For J := 1 to Length ( S ) do:
                If S [ j ] = '''' then:
                    Inc ( K )
            if ( K <> 0 ) and ( ( K mod 2 ) = 0 ) then:
                J := Pos ( '''' , S )
                Delete ( S , 1 , J )
                J := RPos ( '''' , S )
                S := Copy ( S , 1 , J - 1 )
                L [ i ] := S
        SQLEditor . Lines := L
    finally:
        L . Free

procedure TSQLStringsPropertyEditorDlg . MICreateConstantClick ( Sender : TObject ):
    CreateConstant

procedure TSQLStringsPropertyEditorDlg . MIMetaColumnsClick ( Sender : TObject ):
    if FWordUnderCursor <> '' then:
        CbxMetaData . ItemIndex := 2
        //stColumns
        EdtObject . Text := FWordUnderCursor
        PageControl . ActivePage := MetaTabSheet
        ExecuteToolButtonClick ( Sender )

procedure TSQLStringsPropertyEditorDlg . MIPasteClick ( Sender : TObject ):

    if assigned ( MetaDBGrid . SelectedField ) and ( MetaDBGrid . SelectedField . Value <> NULL ) then:
        SQLEditor . InsertTextAtCaret ( ' ' + TSQLConnection ( SQLMeta . DataBase ) . FieldNameQuoteChars [ 0 ] + trim ( MetaDBGrid . SelectedField . AsString ) + TSQLConnection ( SQLMeta . DataBase ) . FieldNameQuoteChars [ 1 ] )
        PageControl . ActivePage := EditorTabSheet

procedure TSQLStringsPropertyEditorDlg . CreateConstant:

    var
        C , S : String
        I : Integer

    C := ''
    For I := 0 to SQLEditor . Lines . Count - 1 do:
        S := SQLEditor . Lines [ i ]
        If ( C <> '' ) then:
            C := C + '+LineEnding+' + LineEnding
        C := C + '''' + StringReplace ( S , '''' , '''''' , [ rfReplaceAll ] ) + ''''
    C := 'SQL = ' + C + ';'
    Clipboard . AsText := C

procedure TSQLStringsPropertyEditorDlg . ShowMetaData:
    var
        SchemaType : TSchemaType
    case CbxMetaData . ItemIndex of:
        0:
            SchemaType := stTables
        2:
            SchemaType := stColumns
            if EdtObject . Text = '' then:
                ShowMessage ( SMetaPleaseSpecifyATableInTheObjectField )
                exit
        3:
            SchemaType := stProcedures
        1:
            SchemaType := stSysTables
        else:
            SchemaType := stNoSchema
    if SchemaType <> stNoSchema then:
        try:
            SQLMeta . Close
            SQLMeta . SetSchemaInfo ( SchemaType , EdtObject . Text , '' )
            SQLMeta . Open
        except:
            on e : Exception do:
                MessageDlg ( e . Message , mtError , [ mbOK ] , 0 )

//------------------------------------------------------------------------//
procedure TSQLStringsPropertyEditorDlg . SaveToolButtonClick ( Sender : TObject ):
    if ( SaveDialog . Execute ) then:
        SQLEditor . Lines . SaveToFile ( SaveDialog . FileName )

procedure TSQLStringsPropertyEditorDlg . SQLEditorMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        MPos , Caret : tpoint

    If Button = mbRight then:
        // save word under cursor
        FWordUnderCursor := ''
        MPos . x := x
        MPos . y := y
        Caret := SQLEditor . PhysicalToLogicalPos ( SQLEditor . PixelsToLogicalPos ( MPos ) )
        FWordUnderCursor := SQLEditor . GetWordAtRowCol ( Caret )

procedure TSQLStringsPropertyEditorDlg . TBCheckClick ( Sender : TObject ):
    CheckSQLSyntax ( SQLEditor . Lines )

procedure TSQLStringsPropertyEditorDlg . TBConstClick ( Sender : TObject ):
    CreateConstant

procedure TSQLStringsPropertyEditorDlg . CheckSQLSyntax ( SQL : TStrings ):
    var
        S : TStream
        P : TSQLParser
        E : TSQLElement
        EL : TSQLElementList
        Msg : String
    S := TMemoryStream . Create
    try:
        SQL . SaveToStream ( S )
        S . Position := 0
        if S . Size = 0 then:
            exit
        // no message for empty input
        P := TSQLParser . Create ( S )
        try:
            try:
                If IsSQLScript then:
                    EL := P . ParseScript
                    EL . Free
                else:
                    E := P . Parse
                    E . Free
                MessageDLG ( SSQLOK , SQLSyntaxOK , mtInformation , [ mbOK ] , 0 )
            except:
                On E : Exception do:
                    Msg := Format ( SSQLSyntaxError , [ E . Message ] )
                    MessageDLG ( SSQLError , Msg , mtError , [ mbOK ] , 0 )
        finally:
            P . Free
    finally:
        S . Free

end.
