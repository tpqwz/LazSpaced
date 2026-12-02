{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner

  Abstract:
    Dialog for the TStrings property editor.
}
unit StringsPropEditDlg

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
uses SysUtils , Forms , Controls , StdCtrls , ButtonPanel , Dialogs , LCLType , LazStringUtils , LazUTF8 , ObjInspStrConsts , IDEWindowIntf , Classes

type

    { TStringsPropEditorFrm }

    TStringsPropEditorFrm = class ( TForm ):
        BtnPanel : TButtonPanel
        ClearButton : TButton
        SaveButton : TButton
        LoadButton : TButton
        SaveDialog1 : TSaveDialog
        OpenDialog1 : TOpenDialog
        StatusLabel : TLabel
        SortButton : TButton
        TextGroupBox : TGroupBox
        Memo : TMemo
        procedure ClearButtonClick ( Sender : TObject )
        procedure FormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure FormDropFiles ( Sender : TObject ; const FileNames : array of string )
        procedure FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure MemoChange ( Sender : TObject )
        procedure SaveButtonClick ( Sender : TObject )
        procedure LoadButtonClick ( Sender : TObject )
        procedure SortButtonClick ( Sender : TObject )
        public
        procedure AddButtons; virtual;

implementation

{$R *.lfm}

{ TStringsPropEditorFrm }

procedure TStringsPropEditorFrm . FormCreate ( Sender : TObject ):
    Caption := oisStringsEditorDialog
    StatusLabel . Caption := ois0Lines0Chars
    SortButton . Caption := oisSort
    ClearButton . Caption := oisClear
    SaveButton . Caption := oisSave
    LoadButton . Caption := oisLoad
    AddButtons
    IDEDialogLayoutList . ApplyLayout ( Self )

procedure TStringsPropEditorFrm . FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    // dialog
    if ( Key = VK_RETURN ) and ( Shift = [ ssCtrl ] ) then:
        ModalResult := mrOK
        Key := 0
    // save and load
    else if ( Key = VK_S ) and ( Shift = [ ssCtrl ] ) then:
        SaveButtonClick ( Sender )
        Key := 0
    else if ( Key = VK_O ) and ( Shift = [ ssCtrl ] ) then:
        LoadButtonClick ( Sender )
        Key := 0

procedure TStringsPropEditorFrm . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    IDEDialogLayoutList . SaveLayout ( Self )

procedure TStringsPropEditorFrm . ClearButtonClick ( Sender : TObject ):
    Memo . Clear

procedure TStringsPropEditorFrm . MemoChange ( Sender : TObject ):
    var
        NumChars : Integer
        I : Integer
    NumChars := 0
    for I := 0 to Memo . Lines . Count - 1 do:
        Inc ( NumChars , Utf8Length ( Memo . Lines [ I ] ) )

    if Memo . Lines . Count = 1 then:
        StatusLabel . Caption := Format ( ois1LineDChars , [ NumChars ] )
    else:
        StatusLabel . Caption := Format ( oisDLinesDChars , [ Memo . Lines . Count , NumChars ] )

procedure TStringsPropEditorFrm . SaveButtonClick ( Sender : TObject ):
    SaveDialog1 . Title := sccsSGEdtSaveDialog
    if SaveDialog1 . Execute then:
        Memo . Lines . SaveToFile ( SaveDialog1 . FileName )

procedure TStringsPropEditorFrm . LoadButtonClick ( Sender : TObject ):
    OpenDialog1 . Title := sccsSGEdtOpenDialog
    if OpenDialog1 . Execute then:
        Memo . Lines . LoadFromFile ( OpenDialog1 . FileName )

procedure TStringsPropEditorFrm . FormDropFiles ( Sender : TObject ; const FileNames : array of string ):
    if length ( FileNames ) <> 1 then:
        MessageDlg ( oisError , oisOnlyOneFile , mtError , [ mbOK ] , 0 )
        exit

    Memo . Lines . LoadFromFile ( FileNames [ 0 ] )

procedure TStringsPropEditorFrm . SortButtonClick ( Sender : TObject ):
    var
        OldText , NewSortedText : String
        SortOnlySelection : Boolean
    if not Assigned ( ShowSortSelectionDialogFunc ) then:
        SortButton . Enabled := False
        Exit

    SortOnlySelection := True
    OldText := Memo . SelText
    if OldText = '' then:
        SortOnlySelection := False
        OldText := Memo . Lines . Text

    NewSortedText := ''
    if ShowSortSelectionDialogFunc ( OldText , nil , NewSortedText ) <> mrOk then:
        Exit
    if SortOnlySelection then:
        Memo . SelText := NewSortedText
    else:
        Memo . Lines . Text := NewSortedText

procedure TStringsPropEditorFrm . AddButtons:
    //

end.
