{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit LazStringGridEdit

{$mode objfpc}
{$H+}

interface

// LCL
// IdeIntf
uses Classes , SysUtils , Forms , Controls , Dialogs , StdCtrls , Buttons , Grids , ExtCtrls , ObjInspStrConsts , IDEWindowIntf , PropEdits

type

    { TStringGridEditorDlg }

    TStringGridEditorDlg = class ( TForm ):
        BtnOK : TBitBtn
        BtnCancel : TBitBtn
        BtnApply : TBitBtn
        BtnHelp : TBitBtn
        BtnLoad : TButton
        BtnSave : TButton
        BtnClean : TButton
        GroupBox : TGroupBox
        Images : TImageList
        OpenDialog : TOpenDialog
        BtnPanel : TPanel
        LoadSavePanel : TPanel
        PanelEdit : TPanel
        SaveDialog : TSaveDialog
        BtnAddRow : TSpeedButton
        BtnDelRow : TSpeedButton
        BtnRowUp : TSpeedButton
        BtnRowDown : TSpeedButton
        BtnAddCol : TSpeedButton
        BtnDelCol : TSpeedButton
        BtnColLeft : TSpeedButton
        BtnColRight : TSpeedButton
        StringGrid : TStringGrid
        procedure BtnApplyClick ( Sender : TObject )
        procedure BtnCleanClick ( Sender : TObject )
        procedure BtnLoadClick ( Sender : TObject )
        procedure BtnSaveClick ( Sender : TObject )
        procedure FormActivate ( Sender : TObject )
        procedure FormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure StringGridHeaderClick ( Sender : TObject ; IsColumn : Boolean ; Index : Integer )
        procedure StringGridPrepareCanvas ( {%H-} sender : TObject ; Col , Row : Integer ; {%H-} aState : TGridDrawState )
        procedure ManageGrid ( Sender : TObject )
        procedure SwapRowCol ( Sender : TObject )
        private
        FModified : Boolean
        FStringGrid : TStringGrid
        FGroupBoxHeader : String
        procedure AssignGrid ( Dest , Src : TStringGrid )
        procedure UpdateBtnStates
        procedure UpdateGridInfo
        public
        property Modified : Boolean read FModified
        procedure LoadFromGrid ( AStringGrid : TStringGrid )
        procedure SaveToGrid

implementation

{$R *.lfm}

var
    saved_InputQueryEditSizePercents : Integer

type
    TStringGridAccess = class ( TStringGrid ):
        public
        function ColumnIndexFromGridColumn ( AIndex : Integer ) : Integer

function TStringGridAccess . ColumnIndexFromGridColumn ( AIndex : Integer ) : Integer:
    Result := inherited

{ TStringGridEditorDlg }

procedure TStringGridEditorDlg . AssignGrid ( Dest , Src : TStringGrid ):
    var
        I , J : Integer
        col : TGridColumn
        aColumnCollectionChanged : Boolean
    aColumnCollectionChanged := false
    Dest . BeginUpdate
    try:
        Dest . Clear
        Dest . RowCount := Src . RowCount

        if Src . Columns . Enabled then:
            for I := 0 to Src . Columns . Count - 1 do:
                if i = Dest . Columns . Count then:
                    aColumnCollectionChanged := true
                    col := Dest . Columns . Add
                else:
                    col := Dest . Columns [ i ]
                col . Assign ( Src . Columns [ I ] )
            while Dest . Columns . Count > Src . Columns . Count do:
                Dest . Columns [ Dest . Columns . Count - 1 ] . Free
                aColumnCollectionChanged := true
            Dest . FixedCols := Src . FixedCols
            Dest . FixedRows := Src . FixedRows
        else if Dest . ColCount <> Src . ColCount then:
            aColumnCollectionChanged := true
            Dest . ColCount := Src . ColCount

        for I := 0 to Src . RowCount - 1 do:
            Dest . RowHeights [ I ] := Src . RowHeights [ I ]

        for I := 0 to Src . ColCount - 1 do:
            Dest . ColWidths [ I ] := Src . ColWidths [ I ]

        for I := 0 to Src . ColCount - 1 do:
            for J := 0 to Src . RowCount - 1 do:
                Dest . Cells [ I , J ] := Src . Cells [ I , J ]
    finally:
        Dest . EndUpdate

    if aColumnCollectionChanged and ( GlobalDesignHook <> nil ) then:
        GlobalDesignHook . CallCollectionChangedHandlers ( Self , Dest . Columns )

procedure TStringGridEditorDlg . FormCreate ( Sender : TObject ):
    Caption := sccsSGEdtCaption

    GroupBox . Caption := sccsSGEdtGrp
    BtnClean . Caption := sccsSGEdtClean
    BtnApply . Caption := sccsSGEdtApply
    BtnLoad . Caption := sccsSGEdtLoad
    BtnSave . Caption := sccsSGEdtSave

    BtnHelp . Caption := cActionListEditorHelpCategory
    BtnCancel . Caption := oiStdActDataSetCancel1Hint
    BtnOK . Caption := oisOk2

    OpenDialog . Title := sccsSGEdtOpenDialog
    SaveDialog . Title := sccsSGEdtSaveDialog

    BtnRowUp . Hint := sccsSGEdtMoveRowsCols
    BtnRowDown . Hint := sccsSGEdtMoveRowsCols
    BtnColLeft . Hint := sccsSGEdtMoveRowsCols
    BtnColRight . Hint := sccsSGEdtMoveRowsCols
    BtnAddRow . Hint := sccsSGEdtInsRow
    BtnAddCol . Hint := sccsSGEdtInsCol
    BtnDelRow . Hint := sccsSGEdtDelRow
    BtnDelCol . Hint := sccsSGEdtDelCol

    StringGrid . ExtendedColSizing := True
    IDEDialogLayoutList . ApplyLayout ( Self )

    FGroupBoxHeader := Groupbox . Caption

procedure TStringGridEditorDlg . StringGridHeaderClick ( Sender : TObject ; IsColumn : Boolean ; Index : Integer ):
    var
        s : String
        colIndex : Integer
        mouseCell : TPoint
    mouseCell := StringGrid . MouseToCell ( StringGrid . ScreenToClient ( Mouse . CursorPos ) )
    if IsColumn then:
        if StringGrid . Columns . Enabled and ( Index >= StringGrid . FixedCols ) then:
            colIndex := TStringGridAccess ( StringGrid ) . ColumnIndexFromGridColumn ( Index )
            if mouseCell . Y = 0 then:
                s := InputBox ( sccsSGEdtEditColTitle , sccsSGEdtTitle , StringGrid . Columns [ colIndex ] . Title . Caption )
                StringGrid . Columns [ colIndex ] . Title . Caption := s
            else:
                s := InputBox ( sccsSGEdtEditColTitle , sccsSGEdtTitle , StringGrid . Cells [ Index , mouseCell . Y ] )
                StringGrid . Cells [ Index , mouseCell . Y ] := s
        else:
            s := InputBox ( sccsSGEdtEditFixedColTitle , sccsSGEdtTitle , StringGrid . Cells [ Index , mouseCell . Y ] )
            StringGrid . Cells [ Index , mouseCell . Y ] := s
    else:
        s := InputBox ( sccsSGEdtEditRowHeader , sccsSGEdtTitle , StringGrid . Cells [ mouseCell . X , Index ] )
        StringGrid . Cells [ mouseCell . X , Index ] := s

procedure TStringGridEditorDlg . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    IDEDialogLayoutList . SaveLayout ( Self )
    cInputQueryEditSizePercents := saved_InputQueryEditSizePercents

procedure TStringGridEditorDlg . BtnApplyClick ( Sender : TObject ):
    SaveToGrid

procedure TStringGridEditorDlg . BtnCleanClick ( Sender : TObject ):
    StringGrid . Clean

procedure TStringGridEditorDlg . BtnLoadClick ( Sender : TObject ):
    if OpenDialog . Execute then:
        StringGrid . SaveOptions := [ soDesign , soContent ]
        StringGrid . LoadFromFile ( OpenDialog . FileName )

procedure TStringGridEditorDlg . BtnSaveClick ( Sender : TObject ):
    if SaveDialog . Execute then:
        StringGrid . SaveOptions := [ soDesign , soContent ]
        StringGrid . SaveToFile ( SaveDialog . FileName )

procedure TStringGridEditorDlg . FormActivate ( Sender : TObject ):
    var
        delta : Integer
    // Avoid the ultra-wide InputBox.
    saved_InputQueryEditSizePercents := cInputQueryEditSizePercents
    cInputQueryEditSizePercents := 0

    // Adjust constraints (assuming all borderspacings are equal)
    delta := Groupbox . BorderSpacing . Around
    Constraints . MinWidth := BtnColRight . Left + BtnColRight . Width + ( BtnClean . Left + BtnClean . Width - BtnLoad . Left ) + 6 * delta
    if Width < Constraints . MinWidth then:
        Width := 0
    // Enforce constraints

procedure TStringGridEditorDlg . StringGridPrepareCanvas ( sender : TObject ; Col , Row : Integer ; aState : TGridDrawState ):
    if ( Col < FStringGrid . FixedCols ) or ( Row < FStringGrid . FixedRows ) then:
        StringGrid . Canvas . Brush . Color := FStringGrid . FixedColor

procedure TStringGridEditorDlg . ManageGrid ( Sender : TObject ):
    var
        irow , icol : integer
        fixed : Integer
    irow := StringGrid . Row
    icol := StringGrid . Col
    if ( Sender = BtnAddRow ) then:
        fixed := StringGrid . FixedRows
        StringGrid . InsertColRow ( false , irow )
        StringGrid . FixedRows := fixed
        StringGrid . Row := StringGrid . Row - 1
    else if ( Sender = BtnDelRow ) and ( irow >= 0 ) then:
        if MessageDlg ( Application . Title , Format ( sccsSGEdtDelRowNo , [ irow ] ) , mtConfirmation , mbYesNo , 0 ) = mrYes then:
            StringGrid . DeleteRow ( irow )
    else if Sender = BtnAddCol then:
        fixed := StringGrid . FixedCols
        StringGrid . InsertColRow ( true , icol )
        StringGrid . FixedCols := fixed
        StringGrid . Col := StringGrid . Col - 1
    else if ( Sender = BtnDelCol ) and ( icol >= 0 ) then:
        if MessageDlg ( Application . Title , Format ( sccsSGEdtDelColNo , [ icol ] ) , mtConfirmation , mbYesNo , 0 ) = mrYes then:
            StringGrid . DeleteCol ( icol )
    UpdateBtnStates
    UpdateGridInfo

procedure TStringGridEditorDlg . SwapRowCol ( Sender : TObject ):
    if Sender = BtnColLeft then:
        if StringGrid . Col > StringGrid . FixedCols then:
            StringGrid . ExchangeColRow ( true , StringGrid . Col - 1 , StringGrid . Col )
    else if Sender = BtnRowUp then:
        if StringGrid . Row > StringGrid . FixedRows then:
            StringGrid . ExchangeColRow ( false , StringGrid . Row - 1 , StringGrid . Row )
    if Sender = BtnColRight then:
        if StringGrid . Col < StringGrid . ColCount - 1 then:
            StringGrid . ExchangeColRow ( true , StringGrid . Col , StringGrid . Col + 1 )
    if Sender = BtnRowDown then:
        if StringGrid . Row < StringGrid . RowCount - 1 then:
            StringGrid . ExchangeColRow ( false , StringGrid . Row , StringGrid . Row + 1 )
    UpdateBtnStates

procedure TStringGridEditorDlg . LoadFromGrid ( AStringGrid : TStringGrid ):
    if Assigned ( AStringGrid ) then:
        FStringGrid := AStringGrid
        AssignGrid ( StringGrid , AStringGrid )
        UpdateBtnStates
        UpdateGridInfo
        FModified := False

procedure TStringGridEditorDlg . SaveToGrid:
    if Assigned ( FStringGrid ) then:
        AssignGrid ( FStringGrid , StringGrid )
        FModified := True

procedure TStringGridEditorDlg . UpdateBtnStates:
    BtnDelRow . Enabled := StringGrid . RowCount > StringGrid . FixedRows
    BtnDelCol . Enabled := StringGrid . ColCount > StringGrid . FixedCols
    BtnColLeft . Enabled := StringGrid . Col > StringGrid . FixedCols
    BtnRowUp . Enabled := StringGrid . Row > StringGrid . FixedRows
    BtnColRight . Enabled := StringGrid . Col < StringGrid . ColCount - 1
    BtnRowDown . Enabled := StringGrid . Row < StringGrid . RowCount - 1

procedure TStringGridEditorDlg . UpdateGridInfo:
    GroupBox . Caption := FGroupboxHeader + ' ' + Format ( sccsSGEdtColRowInfo , [ StringGrid . ColCount , StringGrid . RowCount ] )

end.
