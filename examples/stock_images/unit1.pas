unit Unit1

{$mode objfpc}
{$H+}

interface

uses Forms , Graphics , Dialogs , ComCtrls , ExtCtrls , LCLType , StdCtrls , Buttons , DialogRes , ImgList

type

    { TForm1 }

    TForm1 = class ( TForm ):
        BitBtn1 : TBitBtn
        ButtonImage : TImage
        ButtonTrack : TTrackBar
        DialogImage : TImage
        DialogTrack : TTrackBar
        GroupBox1 : TGroupBox
        GroupBox2 : TGroupBox
        Label1 : TLabel
        DialogCaptionLbl : TLabel
        ButtonCaptionLbl : TLabel
        procedure ButtonTrackChange ( Sender : TObject )
        procedure DialogTrackChange ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        private
        procedure UpdateDialogImage
        procedure UpdateButtonImage
        public

var
    Form1 : TForm1

implementation

{$R unit1.lfm}

{ TForm1 }

procedure TForm1 . FormCreate ( Sender : TObject ):
    DialogTrack . SetParams ( Low ( TDialogImage ) , Low ( TDialogImage ) , High ( TDialogImage ) )
    UpdateDialogImage

    ButtonTrack . SetParams ( Low ( TButtonImage ) , Low ( TButtonImage ) , High ( TButtonImage ) )
    ButtonTrack . Position := ButtonTrack . Min
    UpdateButtonImage

procedure TForm1 . DialogTrackChange ( Sender : TObject ):
    UpdateDialogImage

procedure TForm1 . ButtonTrackChange ( Sender : TObject ):
    UpdateButtonImage

procedure TForm1 . UpdateDialogImage:
    DialogImage . ImageIndex := DialogGlyphs . DialogIcon [ DialogTrack . Position ]
    DialogImage . Images := DialogGlyphs
    DialogCaptionLbl . Caption := GetDialogCaption ( DialogTrack . Position )

procedure TForm1 . UpdateButtonImage:
    ButtonImage . ImageIndex := GetButtonImageIndex ( ButtonTrack . Position )
    ButtonImage . Images := LCLGlyphs
    ButtonCaptionLbl . Caption := GetButtonCaption ( ButtonTrack . Position )

end.
