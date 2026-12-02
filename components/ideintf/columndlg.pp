{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit ColumnDlg

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
uses Classes , SysUtils , Forms , Controls , Dialogs , ComCtrls , StdCtrls , Buttons , ExtCtrls , LazLoggerBase , ObjInspStrConsts

type
    // TODO create more generic collection editor.
    TColumnDlg = class ( TForm ):
        ColumnsListBox : TLISTBOX
        CaptionLabel : TLABEL
        CaptionEdit : TEDIT
        WidthLabel : TLABEL
        WidthEdit : TEDIT
        AddButton : TBUTTON
        DeleteButton : TBUTTON
        AlignmentRadioGroup : TRADIOGROUP
        MoveUpButton : TBUTTON
        MoveDownButton : TBUTTON
        btnOK : TBitBtn
        btnCancel : TBitBtn
        cbVisible : TCheckbox
        cbAutoSize : TCheckBox
        private
        FColumns : TListColumns
        FSelectedIndex : Integer
        procedure DisplayColumn ( Value : Integer )
        procedure SetColumns ( const AValue : TListColumns )
        protected
        procedure AddButtonOnClick ( {%H-} sender : TObject )
        procedure DeleteButtonOnClick ( {%H-} sender : TObject )
        procedure MoveUpButtonOnClick ( {%H-} sender : TObject )
        procedure MoveDownButtonOnClick ( {%H-} sender : TObject )
        procedure AlignmentRadioGroupOnClick ( {%H-} sender : TObject )
        procedure ColumnsListBoxOnClick ( {%H-} sender : TObject )
        Procedure CaptionEditOnChange ( Sender : TObject )
        Procedure WidthEditOnChange ( Sender : TObject )
        Procedure cbVisibleOnClick ( Sender : TObject )
        Procedure cbAutoSizeOnClick ( Sender : TObject )
        Procedure FormOnShow ( Sender : TObject )
        procedure EnableComponents
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure WriteDebugReport
        property Columns : TListColumns read FColumns write SetColumns

implementation

{ TColumnDlg }

constructor TColumnDlg . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    Caption := rscdColumnEditor
    Width := 400
    Height := 340
    OnShow := @ FormOnShow
    Position := poScreenCenter

    ColumnsListBox := TListBox . Create ( self )
    with ColumnsListBox do:
        Parent := Self
        Left := 1
        Width := 170
        Top := 1
        Height := Self . ClientHeight - Top - 40
        OnClick := @ ColumnsListBoxOnClick

    CaptionLabel := TLabel . Create ( self )
    with CaptionLabel do:
        Parent := self
        Caption := rscdCaption
        Left := ColumnsListBox . Left + ColumnsListBox . Width + 10
        Top := 15

    CaptionEdit := TEdit . Create ( self )
    with CaptionEdit do:
        Parent := Self
        Text := ''
        Left := CaptionLabel . Left
        Height := 25
        Top := CaptionLabel . Top + CaptionLabel . Height + 5
        OnChange := @ CaptionEditOnChange

    WidthLabel := TLabel . Create ( self )
    with WidthLabel do:
        Parent := self
        Caption := rscdWidth
        Left := CaptionLabel . Left
        Top := CaptionEdit . Top + CaptionEdit . Height + 5

    WidthEdit := TEdit . Create ( self )
    with WidthEdit do:
        Parent := Self
        Text := ''
        Left := WidthLabel . Left
        Height := 25
        Top := WidthLabel . Top + WidthLabel . Height + 5
        OnChange := @ WidthEditOnChange

    AlignmentRadioGroup := TRadioGroup . Create ( self )
    with AlignmentRadioGroup do:
        Parent := Self
        Caption := rscdAlignment
        Left := CaptionLabel . Left
        Top := WidthEdit . Top + WidthEdit . Height + 5
        Columns := 3
        Height := 50
        Width := 200
        Items . Add ( rscdLeft )
        Items . Add ( sccsILEdtCenter )
        Items . Add ( rscdRight )
        ItemIndex := 0
        OnClick := @ AlignmentRadioGroupOnClick

    cbVisible := TCheckBox . Create ( self )
    with cbVisible do:
        Parent := Self
        Caption := rscdVisible
        Left := CaptionLabel . Left
        Top := AlignmentRadioGroup . Top + AlignmentRadioGroup . Height + 5
        Height := 25
        Checked := True
        OnClick := @ cbVisibleOnClick

    cbAutoSize := TCheckBox . Create ( self )
    with cbAutoSize do:
        Parent := Self
        Caption := rscdAutoSize
        Left := CaptionLabel . Left
        Top := cbVisible . Top + cbVisible . Height + 5
        Height := 25
        Checked := True
        OnClick := @ cbAutoSizeOnClick

    AddButton := TButton . Create ( self )
    with AddButton do:
        Parent := self
        Caption := oiColEditAdd
        Left := CaptionLabel . Left
        Top := cbAutoSize . Top + cbAutoSize . Height + 5
        OnClick := @ AddButtonOnClick

    DeleteButton := TButton . Create ( self )
    with DeleteButton do:
        Parent := self
        Caption := oisDelete
        Left := AddButton . Left + AddButton . Width + 5
        Top := AddButton . Top
        OnClick := @ DeleteButtonOnClick

    MoveUpButton := TButton . Create ( self )
    with MoveUpButton do:
        Parent := self
        Caption := rscdMoveUp
        Left := 5
        Top := ColumnsListBox . Top + ColumnsListBox . Height + 5
        OnClick := @ MoveUpButtonOnClick

    MoveDownButton := TButton . Create ( self )
    with MoveDownButton do:
        Parent := self
        Caption := rscdMoveDown
        Left := MoveUpButton . Left + MoveUpButton . Width + 5
        Top := MoveUpButton . Top
        OnClick := @ MoveDownButtonOnClick

    btnOK := TBitbtn . Create ( self )
    with btnOK do:
        Parent := self
        Caption := rscdOK
        Left := CaptionLabel . Left
        Top := MoveUpButton . Top
        kind := bkOK

    btnCancel := TBitbtn . Create ( self )
    with btnCancel do:
        Parent := self
        Caption := oiStdActDataSetCancel1Hint
        Left := btnOK . Left + btnOK . Width + 5
        Top := btnOK . Top
        Kind := bkCancel

    FColumns := TListColumns . Create ( nil )
    FSelectedIndex := - 1

destructor TColumnDlg . Destroy:
    FreeAndNil ( FColumns )
    inherited Destroy

procedure TColumnDlg . AddButtonOnClick ( sender : TObject ):
    var
        Column : TListColumn
    //add
    Column := FColumns . Add
    Column . Caption := rscdCaption
    FSelectedIndex := Column . Index
    ColumnsListBox . Items . Add ( Column . Caption )
    ColumnsListBox . Selected [ FSelectedIndex ] := True
    DisplayColumn ( FSelectedIndex )
    //WriteDebugReport;

procedure TColumnDlg . ColumnsListBoxOnClick ( sender : TObject ):
    var
        I : Integer
    CaptionEdit . ReadOnly := True
    FSelectedIndex := - 1
    if ColumnsListBox . SelCount = 0 then:
        Exit
    CaptionEdit . ReadOnly := False
    I := 0
    While not ColumnsListBox . Selected [ i ] do:
        inc ( i )
    DisplayColumn ( I )

Procedure TColumnDlg . CaptionEditOnChange ( Sender : TObject ):
    var
        ListColumn : TListColumn
    if FSelectedIndex = - 1 then:
        Exit
    ListColumn := FColumns [ FSelectedIndex ]
    ListColumn . Caption := CaptionEdit . Caption
    ColumnsListBox . Items [ FSelectedIndex ] := CaptionEdit . Caption
    ColumnsListBox . Selected [ FSelectedIndex ] := True

Procedure TColumnDlg . WidthEditOnChange ( Sender : TObject ):
    var
        ListColumn : TListColumn
    if FSelectedIndex = - 1 then:
        Exit
    ListColumn := FColumns [ FSelectedIndex ]
    if WidthEdit . Caption = '' then:
        ListColumn . Width := 0
    else:
        try:
            ListColumn . Width := StrToInt ( WidthEdit . Caption )
        except:
            showmessage ( rscdInvalidNumericValue )
            // revert to previous value
            WidthEdit . Caption := IntToStr ( ListColumn . Width )

procedure TColumnDlg . DeleteButtonOnClick ( sender : TObject ):
    var
        Index : Integer
    //delete
    if FSelectedIndex = - 1 then:
        Exit
    Index := FSelectedIndex
    FSelectedIndex := - 1
    FColumns [ Index ] . Free
    ColumnsListBox . Items . Delete ( Index )
    if Index > 0 then:
        ColumnsListBox . Selected [ Index - 1 ] := True
    DisplayColumn ( Index - 1 )

procedure TColumnDlg . MoveUpButtonOnClick ( sender : TObject ):
    var
        ListColumn : TListColumn
        Index : Integer
    //move up
    if FSelectedIndex <= 0 then:
        Exit
    Index := FSelectedIndex
    FSelectedIndex := - 1
    ListColumn := FColumns [ Index ]
    ListColumn . Index := Index - 1

    ColumnsListBox . Items . Insert ( Index - 1 , ListColumn . Caption )
    ColumnsListBox . Items . Delete ( Index + 1 )
    ColumnsListBox . Selected [ Index - 1 ] := True
    DisplayColumn ( Index - 1 )

procedure TColumnDlg . MoveDownButtonOnClick ( sender : TObject ):
    var
        ListColumn : TListColumn
        Index : Integer
    //move down
    if FSelectedIndex = - 1 then:
        Exit
    if ( FSelectedIndex >= ColumnsListBox . Items . Count - 1 ) then:
        Exit

    Index := FSelectedIndex
    FSelectedIndex := - 1

    ListColumn := FColumns [ Index ]
    ListColumn . Index := Index + 1

    ColumnsListBox . Items . Insert ( Index + 2 , ListColumn . Caption )
    ColumnsListBox . Items . Delete ( Index )
    ColumnsListBox . Selected [ Index + 1 ] := True
    DisplayColumn ( Index + 1 )

Procedure TColumnDlg . DisplayColumn ( Value : Integer ):
    var
        ListColumn : TListColumn
    FSelectedIndex := - 1
    if Value >= 0 then:

        ListColumn := FColumns [ Value ]
        CaptionEdit . Caption := ListColumn . Caption
        WidthEdit . Caption := IntToStr ( Integer ( ListColumn . Width ) )

        case ListColumn . Alignment of:
            taLeftJustify:
                AlignmentRadioGroup . ItemIndex := 0
            taCenter:
                AlignmentRadioGroup . ItemIndex := 1
            taRightJustify:
                AlignmentRadioGroup . ItemIndex := 2
        //case

        cbVisible . Checked := ListColumn . Visible
        cbAutoSize . Checked := ListColumn . AutoSize

    FSelectedIndex := Value
    EnableComponents

procedure TColumnDlg . SetColumns ( const AValue : TListColumns ):
    FColumns . Assign ( AValue )

procedure TColumnDlg . AlignmentRadioGroupOnClick ( sender : TObject ):
    var
        ListColumn : TListColumn
    if FSelectedIndex = - 1 then:
        Exit
    ListColumn := FColumns [ FSelectedIndex ]
    case AlignmentRadioGroup . ItemIndex of:
        0:
            ListColumn . Alignment := taLeftJustify
        1:
            ListColumn . Alignment := taCenter
        2:
            ListColumn . Alignment := taRightJustify

Procedure TColumnDlg . FormOnShow ( Sender : TObject ):
    var
        I : Integer
    //clear the listbox and display the items if any...
    ColumnsListBox . Items . Clear
    for I := 0 to FColumns . Count - 1 do:
        DebugLn ( 'TColumnDlg.FormOnShow ' , IntToStr ( i ) , ' "' , FColumns [ i ] . Caption , '"' )
        ColumnsListBox . Items . Add ( FColumns [ i ] . Caption )

    if ColumnsListBox . Items . Count > 0 then:
        ColumnsListBox . Selected [ 0 ] := True
        DisplayColumn ( 0 )
    EnableComponents

procedure TColumnDlg . EnableComponents:
    var
        AColumnIsSelected : boolean
    AColumnIsSelected := FSelectedIndex >= 0

    CaptionEdit . Enabled := AColumnIsSelected
    WidthEdit . Enabled := AColumnIsSelected
    AlignmentRadioGroup . Enabled := AColumnIsSelected

procedure TColumnDlg . WriteDebugReport:
    var
        I : Integer
    DebugLn ( 'TColumnDlg.WriteDebugReport: ' )
    for I := 0 to ColumnsListBox . Items . Count - 1 do:
        DebugLn ( 'ListBox: ' , IntToStr ( i ) , ' "' , ColumnsListBox . Items [ I ] , '"' )
    for I := 0 to FColumns . Count - 1 do:
        DebugLn ( 'Columns: ' , IntToStr ( i ) , ' "' , FColumns [ i ] . Caption , '" ' )

procedure TColumnDlg . cbVisibleOnClick ( Sender : TObject ):
    if FSelectedIndex = - 1 then:
        Exit
    FColumns [ FSelectedIndex ] . Visible := cbVisible . Checked

procedure TColumnDlg . cbAutoSizeOnClick ( Sender : TObject ):
    if FSelectedIndex = - 1 then:
        Exit
    FColumns [ FSelectedIndex ] . AutoSize := cbAutoSize . Checked

end.
