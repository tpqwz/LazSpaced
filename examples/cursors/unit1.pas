unit Unit1

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LResources , Forms , Controls , Graphics , Dialogs , Buttons , StdCtrls , ExtCtrls

type

    { TForm1 }

    TForm1 = class ( TForm ):
        Bevel1 : TBevel
        Button1 : TButton
        Button2 : TButton
        Button3 : TButton
        Button4 : TButton
        Button5 : TButton
        Label1 : TLabel
        Label2 : TLabel
        Panel1 : TPanel
        Panel2 : TPanel
        Panel3 : TPanel
        procedure Button4Click ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure Panel1DragDrop ( Sender , Source : TObject ; X , Y : Integer )
        procedure Panel1DragOver ( Sender , Source : TObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean )
        private
        public

var
    Form1 : TForm1

implementation

{$R unit1.lfm}
{$R car.res}

{ TForm1 }

procedure TForm1 . Panel1DragOver ( Sender , Source : TObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean ):
    var
        Control : TControl
    if Source is TDragControlObject then:
        Control := TDragControlObject ( Source ) . Control
    else:
        Control := TControl ( Source )
    Accept := Control = Panel2

procedure TForm1 . FormCreate ( Sender : TObject ):
    var
        Cur : TCursorImage
    Cur := TCursorImage . Create
    Cur . LoadFromResourceName ( HInstance , 'car' )
    Screen . Cursors [ 1 ] := Cur . ReleaseHandle
    Cur . Free
    Button5 . Cursor := 1

procedure TForm1 . Panel1DragDrop ( Sender , Source : TObject ; X , Y : Integer ):
    ShowMessage ( 'drag accepted' )

procedure TForm1 . Button4Click ( Sender : TObject ):
    if Screen . Cursor = crHourGlass then:
        Screen . Cursor := crDefault
        Button4 . Caption := 'Set Screen.Cursor'
    else:
        Screen . Cursor := crHourGlass
        Button4 . Caption := 'Unset Screen.Cursor'

end.
