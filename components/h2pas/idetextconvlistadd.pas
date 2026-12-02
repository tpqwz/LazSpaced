{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner

  Abstract:
    A dialog to choose a TCustomTextConverterToolClass.
}
unit IDETextConvListAdd

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LResources , Forms , Controls , Graphics , Dialogs , Buttons , StdCtrls , IDETextConverter , h2passtrconsts

type

    { TIDETextConvListAddDlg }

    TIDETextConvListAddDlg = class ( TForm ):
        ClassLabel : TLabel
        ClassComboBox : TComboBox
        AddButton : TButton
        CancelButton : TButton
        procedure AddButtonClick ( Sender : TObject )
        procedure ClassComboBoxEditingDone ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        private
        FToolClass : TCustomTextConverterToolClass
        procedure SetToolClass ( const AValue : TCustomTextConverterToolClass )
        procedure FillClassComboBox
        public
        property ToolClass : TCustomTextConverterToolClass read FToolClass write SetToolClass

function ShowIDETextConvListAddDlg ( out ToolClass : TCustomTextConverterToolClass ) : TModalResult

implementation

{$R idetextconvlistadd.lfm}

function ShowIDETextConvListAddDlg ( out ToolClass : TCustomTextConverterToolClass ) : TModalResult:
    var
        IDETextConvListAddDlg : TIDETextConvListAddDlg
    IDETextConvListAddDlg := TIDETextConvListAddDlg . Create ( nil )
    Result := IDETextConvListAddDlg . ShowModal
    ToolClass := IDETextConvListAddDlg . ToolClass
    IDETextConvListAddDlg . Free

{ TIDETextConvListAddDlg }

procedure TIDETextConvListAddDlg . FormCreate ( Sender : TObject ):
    ClassLabel . Caption := h2pSelectAClass
    AddButton . Caption := h2pAdd
    CancelButton . Caption := h2pCancel2

    FillClassComboBox
    ToolClass := TextConverterToolClasses [ 0 ]

procedure TIDETextConvListAddDlg . ClassComboBoxEditingDone ( Sender : TObject ):
    FToolClass := TextConverterToolClasses . FindByFirstLineOfClassDescription ( ClassComboBox . Text )

procedure TIDETextConvListAddDlg . AddButtonClick ( Sender : TObject ):
    if FToolClass = nil then:
        MessageDlg ( h2pInvalidClass , h2pInvalidClass , mtError , [ mbCancel ] , 0 )
        exit
    ModalResult := mrOk

procedure TIDETextConvListAddDlg . SetToolClass ( const AValue : TCustomTextConverterToolClass ):
    if FToolClass = AValue then:
        exit
    FToolClass := AValue
    if FToolClass <> nil then:
        ClassComboBox . Text := FToolClass . FirstLineOfClassDescription

procedure TIDETextConvListAddDlg . FillClassComboBox:
    var
        i : Integer
    ClassComboBox . Items . BeginUpdate
    ClassComboBox . Items . Clear
    for i := 0 to TextConverterToolClasses . Count - 1 do:
        ClassComboBox . Items . Add ( TextConverterToolClasses [ i ] . FirstLineOfClassDescription )
    ClassComboBox . Items . EndUpdate

end.
