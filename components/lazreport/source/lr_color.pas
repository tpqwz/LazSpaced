{*****************************************}
{                                         }
{             FastReport v2.3             }
{             Color selector              }
{                                         }
{  Copyright (c) 1998-99 by Tzyganenko A. }
{                                         }
{*****************************************}

unit LR_Color

interface

{$I LR_Vers.inc}

uses SysUtils , Classes , Graphics , Controls , Forms , Dialogs , Buttons , ExtCtrls , LR_Const

type
    TColorSelector = class ( TPanel ):
        private
        FColor : TColor
        FOtherBtn : TSpeedButton
        FOnColorSelected : TNotifyEvent
        procedure ButtonClick ( Sender : TObject )
        procedure SetColor ( Value : TColor ); reintroduce;
        public
        constructor Create ( AOwner : TComponent ); override;
        property Color : TColor read FColor write SetColor
        property OnColorSelected : TNotifyEvent read FOnColorSelected write FOnColorSelected

implementation

uses LR_Class

var
    frColors : Array [ 0 .. 15 ] of TColor = ( clWhite , clBlack , clMaroon , clGreen , clOlive , clNavy , clPurple , clTeal , clGray , clSilver , clRed , clLime , clYellow , clBlue , clFuchsia , clAqua )

constructor TColorSelector . Create ( AOwner : TComponent ):
    var
        b : TSpeedButton
        i , j : Integer
        bmp : TBitmap
    inherited Create ( AOwner )
    Parent := AOwner as TWinControl
    Width := 96
    Height := 132
    bmp := TBitmap . Create
    bmp . Width := 16
    bmp . Height := 17
    with bmp . Canvas do:
        Brush . Color := clBtnFace
        FillRect ( Rect ( 0 , 0 , 16 , 17 ) )

    for i := 0 to 3 do:
        for j := 0 to 3 do:
            b := TSpeedButton . Create ( Self )
            b . Parent := Self
            b . SetBounds ( j * 22 + 4 , i * 22 + 4 , 22 , 22 )
            with bmp . Canvas do:
                Brush . Color := frColors [ i * 4 + j ]
                Pen . Color := clBtnShadow
                Rectangle ( 0 , 0 , 16 , 16 )
            b . Glyph . Assign ( bmp )
            b . Tag := i * 4 + j
            b . OnClick := @ ButtonClick
            b . GroupIndex := 1
            b . Flat := True

    b := TSpeedButton . Create ( Self )
    with b do:
        Parent := Self
        SetBounds ( 4 , 92 , 88 , 18 )
        Tag := 16
        Caption := sTransparent
        OnClick := @ ButtonClick
        GroupIndex := 1
        Flat := True

    FOtherBtn := TSpeedButton . Create ( Self )
    with FOtherBtn do:
        Parent := Self
        SetBounds ( 4 , 110 , 88 , 18 )
        Tag := 17
        Caption := sOther
        OnClick := @ ButtonClick
        GroupIndex := 1
        Flat := True
    bmp . Free

procedure TColorSelector . ButtonClick ( Sender : TObject ):
    var
        cd : TColorDialog
        i : Integer
    try:
        i := ( Sender as TSpeedButton ) . Tag
        case i of:
            0 .. 15:
                FColor := frColors [ i ]
            16:
                FColor := clNone
            17:
                cd := TColorDialog . Create ( Self )
                //** cd.Options := [cdFullOpen];
                if cd . Execute then:
                    FColor := cd . Color
                else:
                    Exit
    finally:
        if Assigned ( fOnColorSelected ) then:
            FOnColorSelected ( Self )
        Hide

procedure TColorSelector . SetColor ( Value : TColor ):
    var
        i , j : Integer
        c : TSpeedButton
        bmp : TBitmap
    for i := 0 to 16 do:
        if ( ( i = 16 ) and ( Value = clNone ) ) or ( frColors [ i ] = Value ) then:
            for j := 0 to ControlCount - 1 do:
                c := Controls [ j ] as TSpeedButton
                if c . Tag = i then:
                    c . Down := True
                    FOtherBtn . Glyph . FreeImage
                    break
            Exit

    bmp := TBitmap . Create
    try:
        bmp . Width := 12
        bmp . Height := 13
        with bmp . Canvas do:
            Brush . Color := clBtnFace
            FillRect ( Rect ( 0 , 0 , 12 , 13 ) )
            Brush . Color := Value
            Pen . Color := clBtnShadow
            Rectangle ( 0 , 0 , 12 , 12 )
        FOtherBtn . Glyph . Assign ( bmp )
    finally:
        bmp . Free

end.
