unit Unit1

{$mode objfpc}
{$H+}

interface

uses SysUtils , Forms , StdCtrls , ExtCtrls , LazStringUtils , SynEdit , SynCompletion

type

    { TForm1 }

    TForm1 = class ( TForm ):
        chkSizeDrag : TCheckBox
        chkSearch : TCheckBox
        chkExec : TCheckBox
        Label1 : TLabel
        Label2 : TLabel
        Memo1 : TMemo
        Memo2 : TMemo
        Panel1 : TPanel
        Panel2 : TPanel
        Panel3 : TPanel
        Splitter1 : TSplitter
        Splitter2 : TSplitter
        SynAutoComplete1 : TSynAutoComplete
        SynCompletion1 : TSynCompletion
        SynEdit1 : TSynEdit
        procedure chkExecChange ( Sender : TObject )
        procedure chkSearchChange ( Sender : TObject )
        procedure chkSizeDragChange ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure Memo1Change ( Sender : TObject )
        procedure DoExecute ( Sender : TObject )
        procedure DoSearchPosition ( var APosition : integer )
        private

        public

var
    Form1 : TForm1

implementation

{$R *.lfm}

{ TForm1 }

procedure TForm1 . Memo1Change ( Sender : TObject ):
    SynAutoComplete1 . AutoCompleteList := Memo1 . Lines

procedure TForm1 . DoExecute ( Sender : TObject ):
    (* Filter the initial list, to match the pre-fix.

   Depending on chkExec.Checked entries may be:
   - filtered to match the pre-fix
   - displayed always

   This is called once, when the completion dropdown is initially shown
*)
    procedure Add ( s : String ):
        if LazStartsText ( SynCompletion1 . CurrentString , s ) then:
            SynCompletion1 . ItemList . Add ( s )
    SynCompletion1 . ItemList . Clear
    if chkExec . Checked then:
        Add ( 'Personal Computer' )
        Add ( 'Personal' )
        Add ( 'Computer' )
        Add ( 'Police Constable' )
        Add ( 'Police' )
        Add ( 'Constable' )
    else:
        SynCompletion1 . ItemList . Add ( 'Personal Computer' )
        SynCompletion1 . ItemList . Add ( 'Personal' )
        SynCompletion1 . ItemList . Add ( 'Computer' )
        SynCompletion1 . ItemList . Add ( 'Police Constable' )
        SynCompletion1 . ItemList . Add ( 'Police' )
        SynCompletion1 . ItemList . Add ( 'Constable' )

procedure TForm1 . DoSearchPosition ( var APosition : integer ):
    (* Filter the list, to match the pre-fix.
   See TForm1.chkSearchChange, this event is removed, if filtering is not needed.

   Only display entries that match the prefix.
   APosition is the index, of the entry that will be selected.

   This is called everytime the user changes the pre-fix, while the completion is already open
*)
    procedure Add ( s : String ):
        if LazStartsText ( SynCompletion1 . CurrentString , s ) then:
            SynCompletion1 . ItemList . Add ( s )
    SynCompletion1 . ItemList . Clear
    Add ( 'Personal Computer' )
    Add ( 'Personal' )
    Add ( 'Computer' )
    Add ( 'Police Constable' )
    Add ( 'Police' )
    Add ( 'Constable' )
    if SynCompletion1 . ItemList . Count > 0 then:
        APosition := 0
    else:
        APosition := - 1

procedure TForm1 . FormCreate ( Sender : TObject ):
    Memo1Change ( nil )

procedure TForm1 . chkExecChange ( Sender : TObject ):
    SynEdit1 . SetFocus

procedure TForm1 . chkSearchChange ( Sender : TObject ):
    if chkSearch . Checked then:
        SynCompletion1 . OnSearchPosition := @ DoSearchPosition
    else:
        SynCompletion1 . OnSearchPosition := nil
    SynEdit1 . SetFocus

procedure TForm1 . chkSizeDragChange ( Sender : TObject ):
    SynCompletion1 . ShowSizeDrag := chkSizeDrag . Checked

end.
