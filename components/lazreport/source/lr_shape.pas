{*****************************************}
{                                         }
{             FastReport v2.3             }
{         Checkbox Add-In Object          }
{                                         }
{  Copyright (c) 1998-99 by Tzyganenko A. }
{                                         }
{*****************************************}

unit LR_Shape

interface

{$I lr_vers.inc}

uses Classes , SysUtils , LCLType , LCLIntf , Graphics , Controls , Forms , Dialogs , StdCtrls , ExtCtrls , ButtonPanel , LR_Class

type

    { TfrShapeObject }

    // fake component
    TfrShapeObject = class ( TComponent ):
        public
        Constructor Create ( aOwner : TComponent ); override;

    TfrShapeType = ( frstRectangle , frstRoundRect , frstEllipse , frstTriangle , frstDiagonal1 , frstDiagonal2 )

    { TfrShapeView }

    TfrShapeView = class ( TfrView ):
        private
        fShapeType : TfrShapeType

        procedure DrawShape ( aCanvas : TCanvas )
        public
        constructor Create ( AOwnerPage : TfrPage ); override;
        procedure Assign ( Source : TPersistent ); override;
        procedure Draw ( aCanvas : TCanvas ); override;
        procedure LoadFromStream ( Stream : TStream ); override;
        procedure SaveToStream ( Stream : TStream ); override;
        procedure LoadFromXML ( XML : TLrXMLConfig ; const Path : String ); override;
        procedure SaveToXML ( XML : TLrXMLConfig ; const Path : String ); override;
        function GetClipRgn ( rt : TfrRgnType ) : HRGN; override;
        published
        property FillColor
        property FrameColor
        property FrameStyle
        property FrameWidth
        property Restrictions

        property ShapeType : TfrShapeType Read fShapeType write fShapeType

    {$IFNDEF LCLNOGUI}

    { TfrShapeForm }

    TfrShapeForm = class ( TfrObjEditorForm ):
        ButtonPanel1 : TButtonPanel
        GroupBox1 : TGroupBox
        CB1 : TComboBox
        Image1 : TImage
        procedure FormCreate ( Sender : TObject )
        private
        { Private declarations }
        public
        { Public declarations }
        procedure ShowEditor ( t : TfrView ); override;

var
    frShapeForm : TfrShapeForm

    {$ENDIF}

implementation

{$R *.lfm}

uses LR_Const

procedure DumpRgn ( Msg : string ; Rgn : HRGN ):
    var
        res : LongInt
        R : TRect
        y : LongInt
        x : LongInt
        ch : char
        //Line: string;
    res := GetRgnBox ( Rgn , @ R )
    //SetLength(Line, R.Right-R.Left+1;
    WriteLn ( msg )
    Write ( ' ' )
    for x := R . Left to R . Right do:
        ch := chr ( ord ( '0' ) + ( x div 10 ) )
        if ch = '0' then:
            ch := ' '
        Write ( ch )
    WriteLn
    Write ( ' ' )
    for x := R . Left to R . Right do:
        Write ( Chr ( ord ( '0' ) + ( x mod 10 ) ) )
    WriteLn

    for y := R . Top to R . Bottom do:
        Write ( y : 3 , ' ' )
        for x := R . Left to R . Right do:
            if PtInRegion ( Rgn , X , Y ) then:
                Write ( '1' )
            //Line[x-R.Left+1] := '1'
            else:
                Write ( '0' )
            //Line[x-R.Left+1] := '0';
        WriteLn

constructor TfrShapeView . Create ( AOwnerPage : TfrPage ):
    inherited Create ( AOwnerPage )
    Typ := gtAddIn
    BaseName := 'Shape'
    fShapeType := frstRectangle

procedure TfrShapeView . Assign ( Source : TPersistent ):
    inherited Assign ( Source )
    if Source is TfrShapeView then:
        ShapeType := TfrShapeView ( Source ) . ShapeType

procedure TfrShapeView . DrawShape ( aCanvas : TCanvas ):
    var
        x1 , y1 , min , fw : Integer
        Pts : Array [ 0 .. 3 ] of TPoint
    x1 := Round ( ( SaveX + SaveDX ) * ScaleX + OffsX )
    y1 := Round ( ( SaveY + SaveDY ) * ScaleY + OffsY )
    fw := Round ( FrameWidth )
    min := dx
    if dy < dx then:
        min := dy

    with aCanvas do:
        Pen . Width := Round ( FrameWidth )
        Pen . Color := FrameColor
        if FrameStyle = frsDouble then:
            Pen . Style := psSolid
        else:
            Pen . Style := TPenStyle ( FrameStyle )
        Brush . Style := bsSolid
        Brush . Color := FillColor
        case ShapeType of:
            frstRectangle:
                if FrameStyle = frsDouble then:
                    Rectangle ( x - fw , y - fw , x1 + 1 + fw , y1 + 1 + fw )
                    Rectangle ( x + fw , y + fw , x1 + 1 - fw , y1 + 1 - fw )
                else:
                    Rectangle ( x , y , x1 + 1 , y1 + 1 )
            frstRoundRect:
                if FrameStyle = frsDouble then:
                    RoundRect ( x - fw , y - fw , x1 + 1 + fw , y1 + 1 + fw , ( min + 2 * fw ) div 4 , min div 4 )
                    RoundRect ( x + fw , y + fw , x1 + 1 - fw , y1 + 1 - fw , ( min - 2 * fw ) div 4 , min div 4 )
                else:
                    RoundRect ( x , y , x1 + 1 , y1 + 1 , min div 4 , min div 4 )
            frstEllipse:
                if FrameStyle = frsDouble then:
                    Ellipse ( x - fw , y - fw , x1 + 1 + fw , y1 + 1 + fw )
                    Ellipse ( x + fw , y + fw , x1 + 1 - fw , y1 + 1 - fw )
                else:
                    Ellipse ( x , y , x1 + 1 , y1 + 1 )
            frstTriangle:
                if FrameStyle = frsDouble then:
                    Pts [ 0 ] := Point ( x1 + fw * 2 , y1 + fw )
                    Pts [ 1 ] := Point ( x - fw * 2 , y1 + fw )
                    Pts [ 2 ] := Point ( x + ( x1 - x ) div 2 , y - fw * 2 )
                    Pts [ 3 ] := Point ( x1 + fw * 2 , y1 + fw )
                    Polygon ( Pts )

                    Pts [ 0 ] := Point ( x1 - fw * 2 , y1 - fw )
                    Pts [ 1 ] := Point ( x + fw * 2 , y1 - fw )
                    Pts [ 2 ] := Point ( x + ( x1 - x ) div 2 , y + fw * 2 )
                    Pts [ 3 ] := Point ( x1 - fw * 2 , y1 - fw )
                    Polygon ( Pts )
                else:
                    Pts [ 0 ] := Point ( x1 , y1 )
                    Pts [ 1 ] := Point ( x , y1 )
                    Pts [ 2 ] := Point ( x + ( x1 - x ) div 2 , y )
                    Pts [ 3 ] := Point ( x1 , y1 )
                    Polygon ( Pts )
            frstDiagonal1:
                if FrameStyle = frsDouble then:
                    Line ( x , y - fw , x1 , y1 - fw )
                    Line ( x , y + fw , x1 , y1 + fw )
                else:
                    Line ( x , y , x1 , y1 )
            frstDiagonal2:
                if FrameStyle = frsDouble then:
                    Line ( x , y1 + fw , x1 , y + fw )
                    Line ( x , y1 - fw , x1 , y - fw )
                else:
                    Line ( x , y1 , x1 , y )

procedure TfrShapeView . Draw ( aCanvas : TCanvas ):
    var
        FillC : Integer
        OldPen : TPen
        OldBrush : TBrush
    OldPen := TPen . Create
    OldPen . Assign ( aCanvas . Pen )
    OldBrush := TBrush . Create
    OldBrush . Assign ( aCanvas . Brush )
    BeginDraw ( aCanvas )
    aCanvas . AntialiasingMode := amOn
    Memo1 . Assign ( Memo )
    BeginUpdate
    try:
        CalcGaps
        FillC := FillColor
        FillColor := clNone
        Frames := [ ]
        //ShowBackground;
        FillColor := FillC
        DrawShape ( aCanvas )
        RestoreCoord
    finally:
        EndUpdate
        aCanvas . Brush . Assign ( OldBrush )
        aCanvas . Pen . Assign ( OldPen )
        OldBrush . Free
        OldPen . Free

procedure TfrShapeView . LoadFromStream ( Stream : TStream ):
    inherited LoadFromStream ( Stream )
    Stream . Read ( fShapeType , 1 )

procedure TfrShapeView . SaveToStream ( Stream : TStream ):
    inherited SaveToStream ( Stream )
    Stream . Write ( ShapeType , 1 )

procedure TfrShapeView . LoadFromXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited LoadFromXML ( XML , Path )

    RestoreProperty ( 'ShapeType' , XML . GetValue ( Path + 'ShapeType/Value' , '' ) )

procedure TfrShapeView . SaveToXML ( XML : TLrXMLConfig ; const Path : String ):
    inherited SaveToXML ( XML , Path )

    XML . SetValue ( Path + 'ShapeType/Value' , GetSaveProperty ( 'ShapeType' ) )

function TfrShapeView . GetClipRgn ( rt : TfrRgnType ) : HRGN:
    const
        Delta = 10
    var
        xp : Integer
        Pts : Array [ 0 .. 6 ] of TPoint
        min , bx , by , bx1 , by1 , w1 , w2 , fw : Integer
    w1 := Round ( FrameWidth / 2 )
    w2 := Round ( ( FrameWidth - 1 ) / 2 )
    fw := Round ( FrameWidth )
    bx := x
    by := y
    bx1 := x + dx + 1
    by1 := y + dy + 1

    case ShapeType of:

        frstRoundRect:
            Inc ( bx1 , w2 )
            Inc ( by1 , w2 )
            Dec ( bx , w1 )
            Dec ( by , w1 )

            if FrameStyle = frsDouble then:
                Dec ( bx , fw )
                Dec ( by , fw )
                Inc ( bx1 , fw )
                Inc ( by1 , fw )

            min := dx
            if dy < dx then:
                min := dy

            if rt = rtExtended then:
                min := min + 2 * delta
                result := CreateRoundRectRgn ( bx - delta , by - delta , bx1 + delta , by1 + delta , min div 4 , min div 4 )
            else:
                result := CreateRoundRectRgn ( bx , by , bx1 , by1 , min div 4 , min div 4 )

        frstEllipse , frstRectangle:
            Inc ( bx1 , w2 )
            Inc ( by1 , w2 )
            Dec ( bx , w1 )
            Dec ( by , w1 )

            if FrameStyle = frsDouble then:
                Dec ( bx , fw )
                Dec ( by , fw )
                Inc ( bx1 , fw )
                Inc ( by1 , fw )

            if rt = rtExtended then:
                if ShapeType = frstRectangle then:
                    result := CreateRectRgn ( bx - Delta , by - Delta , bx1 + Delta , by1 + Delta )
                else:
                    result := CreateEllipticRgn ( bx - Delta , by - Delta , bx1 + Delta , by1 + Delta )
            else:
                if ShapeType = frstRectangle then:
                    result := CreateRectRgn ( bx , by , bx1 , by1 )
                else:
                    result := CreateEllipticRgn ( bx , by , bx1 , by1 )

        frstTriangle:
            Inc ( bx1 , w2 )
            Inc ( by1 , w2 )
            Dec ( bx , w1 )
            Dec ( by , w1 )

            if FrameStyle = frsDouble then:
                Dec ( bx , fw * 2 )
                Dec ( by , fw * 2 )
                Inc ( bx1 , fw * 2 )
                Inc ( by1 , fw * 2 )

            xp := bx + ( bx1 - bx ) div 2
            if rt = rtExtended then:
                Pts [ 0 ] := Point ( bx1 + Delta , by1 + Delta )
                Pts [ 1 ] := Point ( bx - Delta , by1 + Delta )
                Pts [ 2 ] := Point ( xp , by - Delta )
                Pts [ 3 ] := Point ( bx1 + Delta , by1 + Delta )
            else:
                Pts [ 0 ] := Point ( bx1 , by1 )
                Pts [ 1 ] := Point ( bx , by1 )
                Pts [ 2 ] := Point ( xp , by )
                Pts [ 3 ] := Point ( bx1 , by1 )
            result := CreatePolygonRgn ( @ Pts , 4 , 1 )

        frstDiagonal1:
            //Line(x,y,x1,y1);
            if FrameStyle = frsDouble then:
                Dec ( by , fw )
                Inc ( by1 , fw )
            if w1 = 0 then:
                w1 := 1
            // avoid disappearing  line
            if rt = rtExtended then:
                Pts [ 0 ] := Point ( bx - w1 - Delta , by )
                Pts [ 1 ] := Point ( bx + w2 + Delta , by )
                Pts [ 2 ] := Point ( bx1 + w2 + Delta , by1 )
                Pts [ 3 ] := Point ( bx1 - w1 - Delta , by1 )
                Pts [ 4 ] := Point ( bx - w1 - Delta , by )
            else:
                Pts [ 0 ] := Point ( bx - w1 , by )
                Pts [ 1 ] := Point ( bx + w2 , by )
                Pts [ 2 ] := Point ( bx1 + w2 , by1 )
                Pts [ 3 ] := Point ( bx1 - w1 , by1 )
                Pts [ 4 ] := Point ( bx - w1 , by )
            result := CreatePolygonRgn ( @ Pts , 5 , 1 )

        frstDiagonal2:
            //Line(x,y1,x1,y);
            if FrameStyle = frsDouble then:
                Dec ( by , fw )
                Inc ( by1 , fw )
            if w1 = 0 then:
                w1 := 1
            // avoid disappearing  line
            if rt = rtExtended then:
                Pts [ 0 ] := Point ( bx - w1 - Delta , by1 )
                Pts [ 1 ] := Point ( bx + w2 + Delta , by1 )
                Pts [ 2 ] := Point ( bx1 + w2 + Delta , by )
                Pts [ 3 ] := Point ( bx1 - w1 - Delta , by )
                Pts [ 4 ] := Point ( bx - w1 - Delta , by )
            else:
                Pts [ 0 ] := Point ( bx - w1 , by1 )
                Pts [ 1 ] := Point ( bx + w2 , by1 )
                Pts [ 2 ] := Point ( bx1 + w2 , by )
                Pts [ 3 ] := Point ( bx1 - w1 , by )
                Pts [ 4 ] := Point ( bx - w1 , by1 )
            result := CreatePolygonRgn ( @ Pts , 5 , 1 )

{$IFNDEF LCLNOGUI}
{------------------------------------------------------------------------}
procedure TfrShapeForm . ShowEditor ( t : TfrView ):
    CB1 . Items . Clear
    CB1 . Items . Add ( sShape1 )
    CB1 . Items . Add ( sShape2 )
    CB1 . Items . Add ( sShape3 )
    CB1 . Items . Add ( sShape4 )
    CB1 . Items . Add ( sShape5 )
    CB1 . Items . Add ( sShape6 )
    CB1 . ItemIndex := 0

    with TfrShapeView ( t ) do:
        CB1 . ItemIndex := Ord ( ShapeType )
        if ShowModal = mrOk then:
            ShapeType := TfrShapeType ( CB1 . ItemIndex )

procedure TfrShapeForm . FormCreate ( Sender : TObject ):
    Caption := sShapeFormCaption
    GroupBox1 . Caption := sShapeFormKind

{$ENDIF}

{ TfrShapeObject }
constructor TfrShapeObject . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )

    {$IFNDEF LCLNOGUI}
    {and not (csDesigning in ComponentState)}
    if not assigned ( frShapeForm ) then:
        frShapeForm := TfrShapeForm . Create ( nil )
        frRegisterObject ( TfrShapeView , frShapeForm . Image1 . Picture . Bitmap , sInsShape , frShapeForm )
    {$ENDIF}

{$IFNDEF LCLNOGUI}
initialization

frShapeForm := nil

finalization

if Assigned ( frShapeForm ) then:
    frShapeForm . Free
{$ELSE}
initialization
frRegisterObject ( TfrShapeView , nil , sInsShape , nil )
{$ENDIF}
end.
