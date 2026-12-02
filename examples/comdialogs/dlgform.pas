unit DlgForm

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , StdCtrls

type

    { TForm1 }

    TForm1 = class ( TForm ):
        dirButton : TButton
        colorButton : TButton
        fontButton : TButton
        saveButton : TButton
        openButton : TButton
        closeButton : TButton
        dirLabel : TLabel
        fileLabel : TLabel
        procedure ButtonClick ( Sender : TObject )
        private

        public

var
    Form1 : TForm1

implementation

{$R *.lfm}

{ TForm1 }

procedure TForm1 . ButtonClick ( Sender : TObject ):
    case TButton ( Sender ) . Tag of:
        1:
            Close
        2:
            with TOpenDialog . Create ( Self ) do:
                Filter := '*.pp'
                Options := Options + [ ofAllowMultiSelect ]
                if Execute then:
                    fileLabel . Caption := FileName
                Free
        3:
            with TSaveDialog . Create ( Self ) do:
                Filename := 'untitled.pp'
                if Execute then:
                    fileLabel . Caption := FileName
                Free
        4:
            with TFontDialog . Create ( Self ) do:
                Font . Assign ( fontButton . Font )
                if Execute then:
                    fontButton . Font . Assign ( Font )
                Free
        5:
            with TColorDialog . Create ( Self ) do:
                Color := Self . Color
                if Execute then:
                    Self . Color := Color
                Free
        6:
            with TSelectDirectoryDialog . Create ( Self ) do:
                if Execute then:
                    dirLabel . Caption := FileName
                Free

end.
