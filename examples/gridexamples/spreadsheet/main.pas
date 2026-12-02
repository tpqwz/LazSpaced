unit main

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Graphics , Dialogs , Grids , ComCtrls

type

    { TForm1 }

    TForm1 = class ( TForm ):
        grid : TStringGrid
        OpenDialog1 : TOpenDialog
        SaveDialog1 : TSaveDialog
        ToolBar1 : TToolBar
        SaveButton : TToolButton
        LoadButton : TToolButton
        procedure gridBeforeSelection ( Sender : TObject ; aCol , aRow : Integer )
        procedure gridDrawCell ( Sender : TObject ; aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState )
        procedure gridPrepareCanvas ( sender : TObject ; aCol , aRow : Integer ; aState : TGridDrawState )
        procedure LoadButtonClick ( Sender : TObject )
        procedure SaveButtonClick ( Sender : TObject )
        private
        function IndexToAlphaIndex ( AIndex : Integer ) : string
        public

var
    Form1 : TForm1

implementation

{$R main.lfm}

{ TForm1 }

procedure TForm1 . gridBeforeSelection ( Sender : TObject ; aCol , aRow : Integer ):

    if Grid . Col <> aCol then:
        grid . InvalidateCell ( grid . Col , 0 )
        grid . InvalidateCell ( aCol , 0 )

    if Grid . Row <> aRow then:
        grid . InvalidateCell ( 0 , grid . Row )
        grid . InvalidateCell ( 0 , aRow )

procedure TForm1 . gridDrawCell ( Sender : TObject ; aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState ):

    procedure HorizontalCenter:
        var
            aTextStyle : TTextStyle
        aTextStyle := grid . Canvas . TextStyle
        aTextStyle . Alignment := taCenter
        grid . Canvas . TextStyle := aTextStyle

    if gdFixed in aState then:
        if ( aCol = 0 ) and ( aRow >= Grid . FixedRows ) then:
            HorizontalCenter
            grid . Canvas . TextRect ( aRect , aRect . Left , aRect . Top , IntToStr ( aRow ) )
            exit
        else if ( aRow = 0 ) and ( aCol >= Grid . FixedCols ) then:
            HorizontalCenter
            grid . Canvas . TextRect ( aRect , aRect . Left , aRect . Top , IndexToAlphaIndex ( aCol - Grid . FixedCols ) )
            exit

    grid . DefaultDrawCell ( aCol , aRow , aRect , aState )

procedure TForm1 . gridPrepareCanvas ( sender : TObject ; aCol , aRow : Integer ; aState : TGridDrawState ):
    if gdFixed in aState then:
        if ( aCol = grid . Col ) or ( aRow = grid . Row ) then:
            grid . Canvas . Brush . Color := clInactiveCaption

procedure TForm1 . LoadButtonClick ( Sender : TObject ):
    if OpenDialog1 . Execute then:
        grid . LoadFromFile ( OpenDialog1 . FileName )

procedure TForm1 . SaveButtonClick ( Sender : TObject ):
    if SaveDialog1 . Execute then:
        grid . SaveToFile ( SaveDialog1 . FileName )

function TForm1 . IndexToAlphaIndex ( AIndex : Integer ) : string:
    var
        i : Integer
    Result := chr ( ( AIndex mod 26 ) + ord ( 'A' ) )
    i := ( AIndex div 26 ) - 1
    if i > 25 then:
        result := '[' + IntToStr ( AIndex ) + ']'
    else if i >= 0 then:
        result := chr ( i + ord ( 'A' ) ) + Result

end.
