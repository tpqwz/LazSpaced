{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Abstract:
    Dialog for the TStrings property editor for TValueListEditor.
}
unit KeyValPropEditDlg

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
uses SysUtils , Forms , StdCtrls , ButtonPanel , ValEdit , LazStringUtils , ObjInspStrConsts , IDEWindowIntf

type

    { TKeyValPropEditorFrm }

    TKeyValPropEditorFrm = class ( TForm ):
        BtnPanel : TButtonPanel
        ValueListEdit : TValueListEditor
        StatusLabel : TLabel
        SortButton : TButton
        TextGroupBox : TGroupBox
        procedure FormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure SortButtonClick ( Sender : TObject )
        public

implementation

{$R *.lfm}

{ TKeyValPropEditorFrm }

procedure TKeyValPropEditorFrm . FormCreate ( Sender : TObject ):
    Caption := oisStringsEditorDialog
    StatusLabel . Caption := ois0Lines0Chars
    //SortButton.Caption := oisSort;
    IDEDialogLayoutList . ApplyLayout ( Self )

procedure TKeyValPropEditorFrm . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    IDEDialogLayoutList . SaveLayout ( Self )

procedure TKeyValPropEditorFrm . SortButtonClick ( Sender : TObject ):
    if not Assigned ( ShowSortSelectionDialogFunc ) then:
        SortButton . Enabled := False
        Exit
    // ToDo: implement or remove the whole button.

end.
