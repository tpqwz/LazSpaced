unit Unit1

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , Menus , StdCtrls

type

    { TForm1 }

    TForm1 = class ( TForm ):
        Memo1 : TMemo
        // Text editing area
        MainMenu1 : TMainMenu
        // Main menu bar
        MenuItemFile : TMenuItem
        // 'File' menu
        MenuItemNew : TMenuItem
        // 'New' file
        MenuItemOpen : TMenuItem
        // 'Open' file
        MenuItemSave : TMenuItem
        // 'Save' file
        MenuItemExit : TMenuItem
        // 'Exit' application
        OpenDialog1 : TOpenDialog
        // Dialog to select the file to be opened
        SaveDialog1 : TSaveDialog
        // Dialog to select the file name for saving
        procedure FormCreate ( Sender : TObject )
        procedure MenuItemFileClick ( Sender : TObject )

        procedure MenuItemExitClick ( Sender : TObject )
        procedure MenuItemNewClick ( Sender : TObject )
        procedure MenuItemOpenClick ( Sender : TObject )
        procedure MenuItemSaveClick ( Sender : TObject )
        private

        public

var
    Form1 : TForm1

implementation

{$R *.lfm}
// Links the .lfm form file

{ TForm1 }

procedure TForm1 . FormCreate ( Sender : TObject ):
    // Optional: Set dialog filters and default file extensions
    OpenDialog1 . Filter := 'Text files (*.txt)|*.txt|All files (*.*)|*.*'
    SaveDialog1 . Filter := 'Text files (*.txt)|*.txt|All files (*.*)|*.*'

procedure TForm1 . MenuItemExitClick ( Sender : TObject ):
    // Closes the application
    Close

procedure TForm1 . MenuItemFileClick ( Sender : TObject ):
    // Shows the file open dialog
    if OpenDialog1 . Execute then:
        // Loads file contents into the memo
        Memo1 . Lines . LoadFromFile ( OpenDialog1 . FileName )

procedure TForm1 . MenuItemNewClick ( Sender : TObject ):
    // Clears the text editor for a new file
    Memo1 . Clear

procedure TForm1 . MenuItemOpenClick ( Sender : TObject ):
    // Shows the file open dialog
    if OpenDialog1 . Execute then:
        // Loads file contents into the memo
        Memo1 . Lines . LoadFromFile ( OpenDialog1 . FileName )

procedure TForm1 . MenuItemSaveClick ( Sender : TObject ):
    // Shows the file save dialog
    if SaveDialog1 . Execute then:
        // Saves memo contents to the selected file
        Memo1 . Lines . SaveToFile ( SaveDialog1 . FileName )

end.
