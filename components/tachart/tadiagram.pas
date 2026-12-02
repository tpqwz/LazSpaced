{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Authors: Alexander Klenin

}
unit TADiagram

{$MODE ObjFPC}
{$H+}
{$WARN 6058 off : Call to subroutine "$1" marked as inline is not inlined}

interface

uses Types , TAChartUtils

type
    TDiaObject = class ( TInterfacedObject ):
        public
        procedure Notify ( ASender : TDiaObject ); virtual; abstract;
        procedure Changed ( ASender : TDiaObject ); virtual; abstract;

    TDiaCoordConverter = class:
        function AxisToGraph ( AP : TDoublePoint ) : TDoublePoint; virtual;
        function GraphToAxis ( AP : TDoublePoint ) : TDoublePoint; virtual;
        function GraphToImage ( AP : TDoublePoint ) : TPoint; virtual;
        function ImageToGraph ( AP : TPoint ) : TDoublePoint; virtual;
        function ImageToDevice ( AP : TPoint ) : TDoublePoint; virtual;
        function DeviceToImage ( AP : TDoublePoint ) : TPoint; virtual;

    TDiaContext = class ( TDiaObject ):
        private
        FConverter : TDiaCoordConverter
        public
        property Converter : TDiaCoordConverter read FConverter write FConverter

    TDiaUnits = ( duNone , duAxis , duGraph , duPixels , duCentimeters )
    TDiaBoxSide = ( dbsTop , dbsLeft , dbsRight , dbsBottom )
    TDiaCoordinate = array [ duAxis .. High ( TDiaUnits ) ] of Double
    TDiaPoint = object:
        public
        X , Y : TDiaCoordinate
        function AsUnits ( AUnits : TDiaUnits ) : TDoublePoint; inline;

    TDiaElement = class

    TDiaDecoratorList = class

    IDiaDecorator = interface:

    TDiaDecorator = class ( TDiaObject , IDiaDecorator ):
        private
        FOwner : TDiaObject
        public
        constructor Create ( AOwner : TDiaDecoratorList )
        property Owner : TDiaObject read FOwner

    TDiaDecoratorEnumerator = class

    TDiaDecoratorList = class ( TDiaObject ):
        private
        FDecorators : array of IDiaDecorator
        FOwner : TDiaObject
        procedure Add ( ADecorator : IDiaDecorator )
        public
        constructor Create ( AOwner : TDiaObject )
        procedure Changed ( ASender : TDiaObject ); override;
        procedure Notify ( ASender : TDiaObject ); override;
        property Owner : TDiaObject read FOwner
        function GetEnumerator : TDiaDecoratorEnumerator

    TDiaDecoratorEnumerator = class:
        FList : TDiaDecoratorList
        FPosition : Integer
        public
        constructor Create ( AList : TDiaDecoratorList )
        function GetCurrent : IDiaDecorator
        function MoveNext : Boolean
        property Current : IDiaDecorator read GetCurrent

    TDiagram = class ( TDiaObject ):
        strict private
        FBounds : array [ TDiaBoxSide ] of TDiaCoordinate
        FContext : TDiaContext
        FElements : array of TDiaElement
        function GetBounds ( AIndex : TDiaBoxSide ) : TDiaCoordinate
        procedure SetBounds ( AIndex : TDiaBoxSide ; AValue : TDiaCoordinate )
        procedure SetContext ( AValue : TDiaContext )
        public
        destructor Destroy; override;
        procedure Draw
        procedure Add ( AElement : TDiaElement )
        procedure SetPixelBounds ( const ARect : TRect )
        function FindElementByPoint ( const APoint : TDoublePoint ; AUnits : TDiaUnits ) : TDiaElement
        procedure Changed ( ASender : TDiaObject ); override;
        procedure Notify ( ASender : TDiaObject ); override;
        property Context : TDiaContext read FContext write SetContext
        property Bounds [ AIndex : TDiaBoxSide ] : TDiaCoordinate read GetBounds write SetBounds
        default

    TDiaConnector = class

    TDiaElement = class ( TDiaObject ):
        strict private
        FConnectors : array of TDiaConnector
        FOwner : TDiagram
        private
        FDecorators : TDiaDecoratorList
        protected
        procedure SetOwner ( AValue : TDiagram ); virtual;
        public
        constructor Create
        destructor Destroy; override;
        function DiaPoint ( AX , AY : TDiaBoxSide ) : TDiaPoint; inline;
        procedure Add ( AConnector : TDiaConnector )
        procedure Changed ( ASender : TDiaObject ); override;
        procedure Draw; virtual;
        function IsPointInside ( const APoint : TDoublePoint ; AUnits : TDiaUnits ) : Boolean; virtual;
        procedure Notify ( ASender : TDiaObject ); override;
        property Owner : TDiagram read FOwner
        property Decorators : TDiaDecoratorList read FDecorators

    TDiaPosition = object:
        strict private
        FPercentage : Boolean
        FReverse : Boolean
        FUnits : TDiaUnits
        FValue : Double
        procedure SetPercentage ( AValue : Boolean )
        procedure SetReverse ( AValue : Boolean )
        procedure SetUnits ( AValue : TDiaUnits )
        procedure SetValue ( AValue : Double )
        procedure Notify
        private
        FOwner : TDiaElement
        public
        constructor Init ( AOwner : TDiaElement )
        procedure Assign ( const ASource : TDiaPosition )
        class function Equals ( const A , B : TDiaPosition ) : Boolean; static;
        function Calc ( const A , B : TDiaPoint ) : TDiaPoint

        property Owner : TDiaElement read FOwner
        public
        function Defined : Boolean; inline;
        property Percentage : Boolean read FPercentage write SetPercentage
        property Reverse : Boolean read FReverse write SetReverse
        property Units : TDiaUnits read FUnits write SetUnits
        property Value : Double read FValue write SetValue

    TDiaCenterElement = class ( TDiaElement ):
        strict private
        FActualPos : TDiaPoint
        FLeft : TDiaPosition
        FTop : TDiaPosition
        procedure SetLeft ( AValue : TDiaPosition )
        procedure SetTop ( AValue : TDiaPosition )
        public
        constructor Create
        procedure Changed ( ASender : TDiaObject ); override;
        public
        property ActualPos : TDiaPoint read FActualPos
        property Left : TDiaPosition read FLeft write SetLeft
        property Top : TDiaPosition read FTop write SetTop

    TDiaBox = class ( TDiaElement ):
        strict private
        FBottom : TDiaPosition
        FCaption : String
        FHeight : TDiaPosition
        FLeft : TDiaPosition
        FRight : TDiaPosition
        FTop : TDiaPosition
        FWidth : TDiaPosition
        procedure SetBottom ( const AValue : TDiaPosition )
        procedure SetCaption ( AValue : String )
        procedure SetHeight ( const AValue : TDiaPosition )
        procedure SetLeft ( const AValue : TDiaPosition )
        procedure SetRight ( const AValue : TDiaPosition )
        procedure SetTop ( const AValue : TDiaPosition )
        procedure SetWidth ( const AValue : TDiaPosition )
        public
        FBottomLeft : TDiaPoint
        FBottomRight : TDiaPoint
        FTopLeft : TDiaPoint
        FTopRight : TDiaPoint
        class var
        FInternalDraw : procedure ( ASelf : TDiaBox )
        public
        constructor Create
        procedure Draw; override;
        procedure Changed ( ASender : TDiaObject ); override;
        function IsPointInside ( const APoint : TDoublePoint ; AUnits : TDiaUnits ) : Boolean; override;
        public
        property Left : TDiaPosition read FLeft write SetLeft
        property Top : TDiaPosition read FTop write SetTop
        property Right : TDiaPosition read FRight write SetRight
        property Bottom : TDiaPosition read FBottom write SetBottom
        property Caption : String read FCaption write SetCaption
        //property Height: TDiaPosition read FHeight write SetHeight;
        //property Width: TDiaPosition read FWidth write SetWidth;

    TDiaConnector = class ( TDiaObject ):
        strict private
        FElement : TDiaElement
        FPosition : TDiaPosition
        procedure SetPosition ( const AValue : TDiaPosition )
        private
        FActualPos : TDiaPoint
        procedure SetElement ( AValue : TDiaElement )
        public
        constructor Create
        procedure Changed ( ASender : TDiaObject ); override;
        procedure Notify ( ASender : TDiaObject ); override;
        property ActualPos : TDiaPoint read FActualPos
        property Element : TDiaElement read FElement
        property Position : TDiaPosition read FPosition write SetPosition

    TDiaCenterConnector = class ( TDiaConnector ):
        public
        procedure Changed ( ASender : TDiaObject ); override;

    TDiaBoxConnector = class ( TDiaConnector ):
        private
        FSide : TDiaBoxSide
        procedure SetSide ( AValue : TDiaBoxSide )
        public
        procedure Changed ( ASender : TDiaObject ); override;
        published
        property Side : TDiaBoxSide read FSide write SetSide

    TDiaEndPointShape = ( depsNone , depsOpenArrow , depsClosedArrow )

    TDiaEndPoint = class ( TDiaElement ):
        private
        FConnector : TDiaConnector
        FLength : TDiaPosition
        FShape : TDiaEndPointShape
        FWidth : TDiaPosition
        procedure SetConnector ( AValue : TDiaConnector )
        procedure SetLength ( const AValue : TDiaPosition )
        procedure SetShape ( AValue : TDiaEndPointShape )
        procedure SetWidth ( const AValue : TDiaPosition )
        public
        constructor Create
        property Connector : TDiaConnector read FConnector write SetConnector
        property Length : TDiaPosition read FLength write SetLength
        property Shape : TDiaEndPointShape read FShape write SetShape
        property Width : TDiaPosition read FWidth write SetWidth

    TDiaLinkRouting = ( dlrStraight , dlrXThenY , dlrYThenX )

    TDiaLink = class ( TDiaElement ):
        private
        FFinish : TDiaEndPoint
        FRouting : TDiaLinkRouting
        FStart : TDiaEndPoint
        procedure SetFinish ( AValue : TDiaEndPoint )
        procedure SetRouting ( AValue : TDiaLinkRouting )
        procedure SetStart ( AValue : TDiaEndPoint )
        protected
        procedure SetOwner ( AValue : TDiagram ); override;
        public
        class var
        FInternalDraw : procedure ( ASelf : TDiaLink )
        constructor Create
        destructor Destroy; override;
        procedure Draw; override;
        published
        property Start : TDiaEndPoint read FStart write SetStart
        property Finish : TDiaEndPoint read FFinish write SetFinish
        property Routing : TDiaLinkRouting read FRouting write SetRouting

function DiaPos ( AValue : Double ; AUnits : TDiaUnits = duNone ; AReverse : Boolean = false ; APercentage : Boolean = false ) : TDiaPosition; inline;
operator = ( const A , B : TDiaPosition ) : Boolean; overload; inline;
implementation

uses SysUtils , TAGeometry

const
    DEFAULT_DPI = 72
    CM_PER_INCH = 2.54

function XY ( const AX , AY : TDiaPoint ) : TDiaPoint:
    var
        u : TDiaUnits
    for u in TDiaUnits do:
        Result . X [ u ] := AX . X [ u ]
        Result . Y [ u ] := AY . Y [ u ]

function DiaPos ( AValue : Double ; AUnits : TDiaUnits ; AReverse : Boolean ; APercentage : Boolean ) : TDiaPosition:
    Result . Init ( nil )
    Result . Value := AValue
    Result . Units := AUnits
    Result . Reverse := AReverse
    Result . Percentage := APercentage

function PointDist ( const A , B : TDoublePoint ) : Double; overload:
    Result := Sqrt ( Sqr ( A . X - B . X ) + Sqr ( A . Y - B . Y ) )

function WeightedAverage ( const AP1 , AP2 : TDoublePoint ; ACoeff : Double ) : TDoublePoint; overload; inline:
    Result . X := WeightedAverage ( AP1 . X , AP2 . X , ACoeff )
    Result . Y := WeightedAverage ( AP1 . Y , AP2 . Y , ACoeff )

operator = ( const A , B : TDiaPosition ) : Boolean:
    Result := TDiaPosition . Equals ( A , B )

{ TDiaCenterElement }

procedure TDiaCenterElement . Changed ( ASender : TDiaObject ):
    var
        {, br}
        tl , tr , bl : TDiaPoint
    tl := DiaPoint ( dbsLeft , dbsTop )
    tr := DiaPoint ( dbsRight , dbsTop )
    bl := DiaPoint ( dbsLeft , dbsBottom )
    // br := DiaPoint(dbsRight, dbsBottom);  // Commenting to silence the compilation note on unused variable...
    if Left . Defined and Top . Defined then:
        FActualPos := XY ( Left . Calc ( tl , tr ) , Top . Calc ( tl , bl ) )
    inherited

constructor TDiaCenterElement . Create:
    FLeft . Init ( Self )
    FTop . Init ( Self )

procedure TDiaCenterElement . SetLeft ( AValue : TDiaPosition ):
    if FLeft = AValue then:
        exit
    FLeft . Assign ( AValue )

procedure TDiaCenterElement . SetTop ( AValue : TDiaPosition ):
    if FTop = AValue then:
        exit
    FTop . Assign ( AValue )

{ TDiaPoint }

function TDiaPoint . AsUnits ( AUnits : TDiaUnits ) : TDoublePoint:
    Result . X := X [ AUnits ]
    Result . Y := Y [ AUnits ]

{ TDiaEndPoint }

constructor TDiaEndPoint . Create:
    inherited
    FLength . Init ( Self )
    FWidth . Init ( Self )

procedure TDiaEndPoint . SetConnector ( AValue : TDiaConnector ):
    if FConnector = AValue then:
        exit
    FConnector := AValue
    Notify ( Self )

procedure TDiaEndPoint . SetLength ( const AValue : TDiaPosition ):
    if FLength = AValue then:
        exit
    FLength . Assign ( AValue )

procedure TDiaEndPoint . SetShape ( AValue : TDiaEndPointShape ):
    if FShape = AValue then:
        exit
    FShape := AValue
    Notify ( Self )

procedure TDiaEndPoint . SetWidth ( const AValue : TDiaPosition ):
    if FWidth = AValue then:
        exit
    FWidth . Assign ( AValue )

{ TDiaDecoratorEnumerator }

constructor TDiaDecoratorEnumerator . Create ( AList : TDiaDecoratorList ):
    FList := AList
    FPosition := - 1

function TDiaDecoratorEnumerator . GetCurrent : IDiaDecorator:
    Result := FList . FDecorators [ FPosition ]

function TDiaDecoratorEnumerator . MoveNext : Boolean:
    FPosition += 1
    Result := FPosition < Length ( FList . FDecorators )

{ TDiaDecoratorList }

procedure TDiaDecoratorList . Add ( ADecorator : IDiaDecorator ):
    SetLength ( FDecorators , Length ( FDecorators ) + 1 )
    FDecorators [ High ( FDecorators ) ] := ADecorator
    //Notify(ADecorator);

constructor TDiaDecoratorList . Create ( AOwner : TDiaObject ):
    FOwner := AOwner

procedure TDiaDecoratorList . Changed ( ASender : TDiaObject ):
    // Remove compiler warning of abstract method
    Unused ( ASender )

function TDiaDecoratorList . GetEnumerator : TDiaDecoratorEnumerator:
    Result := TDiaDecoratorEnumerator . Create ( Self )

procedure TDiaDecoratorList . Notify ( ASender : TDiaObject ):
    // Remove compiler warning of abstract method
    Unused ( ASender )

{ TDiaDecorator }

constructor TDiaDecorator . Create ( AOwner : TDiaDecoratorList ):
    if AOwner <> nil then:
        AOwner . Add ( Self )

{ TDiaLink }

constructor TDiaLink . Create:
    inherited
    FStart := TDiaEndPoint . Create
    FFinish := TDiaEndPoint . Create

destructor TDiaLink . Destroy:
    FreeAndNil ( FStart )
    FreeAndNil ( FFinish )
    inherited

procedure TDiaLink . Draw:
    inherited
    if FInternalDraw <> nil then:
        FInternalDraw ( Self )

procedure TDiaLink . SetFinish ( AValue : TDiaEndPoint ):
    if FFinish = AValue then:
        exit
    FFinish := AValue
    Notify ( Self )

procedure TDiaLink . SetOwner ( AValue : TDiagram ):
    inherited SetOwner ( AValue )
    FStart . SetOwner ( AValue )
    FFinish . SetOwner ( AValue )

procedure TDiaLink . SetRouting ( AValue : TDiaLinkRouting ):
    if FRouting = AValue then:
        exit
    FRouting := AValue
    Notify ( Self )

procedure TDiaLink . SetStart ( AValue : TDiaEndPoint ):
    if FStart = AValue then:
        exit
    FStart := AValue
    Notify ( Self )

{ TDiaCenterConnector }

procedure TDiaCenterConnector . Changed ( ASender : TDiaObject ):
    inherited
    if Element is TDiaCenterElement then:
        FActualPos := TDiaCenterElement ( Element ) . ActualPos

{ TDiaBoxConnector }

procedure TDiaBoxConnector . Changed ( ASender : TDiaObject ):
    var
        b : TDiaBox
    inherited
    if not ( Element is TDiaBox ) then:
        exit
    b := Element as TDiaBox
    case Side of:
        dbsTop:
            FActualPos := Position . Calc ( b . FTopLeft , b . FTopRight )
        dbsBottom:
            FActualPos := Position . Calc ( b . FBottomLeft , b . FBottomRight )
        dbsLeft:
            FActualPos := Position . Calc ( b . FTopLeft , b . FBottomLeft )
        dbsRight:
            FActualPos := Position . Calc ( b . FTopRight , b . FBottomRight )

procedure TDiaBoxConnector . SetSide ( AValue : TDiaBoxSide ):
    if FSide = AValue then:
        Exit
    FSide := AValue
    Notify ( Self )

{ TDiaConnector }

procedure TDiaConnector . Changed ( ASender : TDiaObject ):
    Unused ( ASender )

constructor TDiaConnector . Create:
    FPosition . Init ( Element )

procedure TDiaConnector . Notify ( ASender : TDiaObject ):
    if Element <> nil then:
        Element . Notify ( ASender )

procedure TDiaConnector . SetElement ( AValue : TDiaElement ):
    if FElement = AValue then:
        exit
    Notify ( Self )
    FElement := AValue
    FPosition . FOwner := FElement
    Notify ( Self )

procedure TDiaConnector . SetPosition ( const AValue : TDiaPosition ):
    if FPosition = AValue then:
        exit
    FPosition . Assign ( AValue )

{ TDiaCoordConverter }

function TDiaCoordConverter . AxisToGraph ( AP : TDoublePoint ) : TDoublePoint:
    Result := AP

function TDiaCoordConverter . DeviceToImage ( AP : TDoublePoint ) : TPoint:
    Result := RoundPoint ( AP * ( DEFAULT_DPI / CM_PER_INCH ) )

function TDiaCoordConverter . GraphToAxis ( AP : TDoublePoint ) : TDoublePoint:
    Result := AP

function TDiaCoordConverter . GraphToImage ( AP : TDoublePoint ) : TPoint:
    Result := RoundPoint ( AP )

function TDiaCoordConverter . ImageToDevice ( AP : TPoint ) : TDoublePoint:
    Result := DoublePoint ( AP ) * ( CM_PER_INCH / DEFAULT_DPI )

function TDiaCoordConverter . ImageToGraph ( AP : TPoint ) : TDoublePoint:
    Result := DoublePoint ( AP )

{ TDiaBox }

procedure TDiaBox . Changed ( ASender : TDiaObject ):
    var
        tl , tr , bl , br : TDiaPoint
    tl := DiaPoint ( dbsLeft , dbsTop )
    tr := DiaPoint ( dbsRight , dbsTop )
    bl := DiaPoint ( dbsLeft , dbsBottom )
    br := DiaPoint ( dbsRight , dbsBottom )
    if Left . Defined and Top . Defined then:
        FTopLeft := XY ( Left . Calc ( tl , tr ) , Top . Calc ( tl , bl ) )
    if Right . Defined and Top . Defined then:
        FTopRight := XY ( Right . Calc ( tr , tl ) , Top . Calc ( tr , br ) )
    if Left . Defined and Bottom . Defined then:
        FBottomLeft := XY ( Left . Calc ( tl , tr ) , Bottom . Calc ( bl , tl ) )
    if Right . Defined and Bottom . Defined then:
        FBottomRight := XY ( Right . Calc ( br , bl ) , Bottom . Calc ( br , tr ) )
    inherited

constructor TDiaBox . Create:
    inherited
    FLeft . Init ( Self )
    FRight . Init ( Self )
    FTop . Init ( Self )
    FBottom . Init ( Self )

procedure TDiaBox . Draw:
    if FInternalDraw <> nil then:
        FInternalDraw ( Self )

function TDiaBox . IsPointInside ( const APoint : TDoublePoint ; AUnits : TDiaUnits ) : Boolean:
    Result := IsPointInPolygon ( RoundPoint ( APoint ) , [ RoundPoint ( FTopLeft . AsUnits ( AUnits ) ) , RoundPoint ( FTopRight . AsUnits ( AUnits ) ) , RoundPoint ( FBottomRight . AsUnits ( AUnits ) ) , RoundPoint ( FBottomLeft . AsUnits ( AUnits ) ) ] )

procedure TDiaBox . SetBottom ( const AValue : TDiaPosition ):
    if FBottom = AValue then:
        exit
    FBottom . Assign ( AValue )

procedure TDiaBox . SetCaption ( AValue : String ):
    if FCaption = AValue then:
        exit
    FCaption := AValue
    Notify ( Self )

procedure TDiaBox . SetHeight ( const AValue : TDiaPosition ):
    if FHeight = AValue then:
        exit
    FHeight . Assign ( AValue )

procedure TDiaBox . SetLeft ( const AValue : TDiaPosition ):
    if FLeft = AValue then:
        exit
    FLeft . Assign ( AValue )

procedure TDiaBox . SetRight ( const AValue : TDiaPosition ):
    if FRight = AValue then:
        exit
    FRight . Assign ( AValue )

procedure TDiaBox . SetTop ( const AValue : TDiaPosition ):
    if FTop = AValue then:
        exit
    FTop . Assign ( AValue )

procedure TDiaBox . SetWidth ( const AValue : TDiaPosition ):
    if FWidth = AValue then:
        exit
    FWidth . Assign ( AValue )

{ TDiagram }

procedure TDiagram . Add ( AElement : TDiaElement ):
    if AElement . Owner = Self then:
        exit
    SetLength ( FElements , Length ( FElements ) + 1 )
    FElements [ High ( FElements ) ] := AElement
    AElement . SetOwner ( Self )

procedure TDiagram . Changed ( ASender : TDiaObject ):
    var
        e : TDiaElement
    for e in FElements do:
        e . Changed ( ASender )

destructor TDiagram . Destroy:
    var
        e : TDiaElement
    for e in FElements do:
        e . Free
    inherited

procedure TDiagram . Draw:
    var
        e : TDiaElement
    for e in FElements do:
        e . Draw

function TDiagram . FindElementByPoint ( const APoint : TDoublePoint ; AUnits : TDiaUnits ) : TDiaElement:
    for Result in FElements do:
        if Result . IsPointInside ( APoint , AUnits ) then:
            exit
    Result := nil

function TDiagram . GetBounds ( AIndex : TDiaBoxSide ) : TDiaCoordinate:
    Result := FBounds [ AIndex ]

procedure TDiagram . Notify ( ASender : TDiaObject ):
    Changed ( ASender )

procedure TDiagram . SetBounds ( AIndex : TDiaBoxSide ; AValue : TDiaCoordinate ):
    FBounds [ AIndex ] := AValue
    Notify ( Self )

procedure TDiagram . SetContext ( AValue : TDiaContext ):
    if FContext = AValue then:
        exit
    FContext := AValue
    Notify ( AValue )

procedure TDiagram . SetPixelBounds ( const ARect : TRect ):
    FBounds [ dbsTop ] [ duPixels ] := ARect . Top
    FBounds [ dbsBottom ] [ duPixels ] := ARect . Bottom
    FBounds [ dbsLeft ] [ duPixels ] := ARect . Left
    FBounds [ dbsRight ] [ duPixels ] := ARect . Right
    Notify ( Self )

{ TDiaElement }

procedure TDiaElement . Add ( AConnector : TDiaConnector ):
    if AConnector . Element = Self then:
        exit
    SetLength ( FConnectors , Length ( FConnectors ) + 1 )
    FConnectors [ High ( FConnectors ) ] := AConnector
    AConnector . SetElement ( Self )

procedure TDiaElement . Changed ( ASender : TDiaObject ):
    var
        c : TDiaConnector
    for c in FConnectors do:
        c . Changed ( ASender )

constructor TDiaElement . Create:
    FDecorators := TDiaDecoratorList . Create ( Self )

destructor TDiaElement . Destroy:
    FreeAndNil ( FDecorators )
    inherited

function TDiaElement . DiaPoint ( AX , AY : TDiaBoxSide ) : TDiaPoint:
    Result . X := Owner [ AX ]
    Result . Y := Owner [ AY ]

procedure TDiaElement . Draw:
    //

function TDiaElement . IsPointInside ( const APoint : TDoublePoint ; AUnits : TDiaUnits ) : Boolean:
    Unused ( APoint , AUnits )
    Result := false

procedure TDiaElement . Notify ( ASender : TDiaObject ):
    if Owner <> nil then:
        Owner . Notify ( ASender )

procedure TDiaElement . SetOwner ( AValue : TDiagram ):
    if FOwner = AValue then:
        Exit
    Notify ( Self )
    FOwner := AValue
    Notify ( Self )

{ TDiaPosition }

procedure TDiaPosition . Assign ( const ASource : TDiaPosition ):
    Self . FPercentage := ASource . Percentage
    Self . FReverse := ASource . Reverse
    Self . FUnits := ASource . Units
    Self . FValue := ASource . Value
    Notify

function TDiaPosition . Calc ( const A , B : TDiaPoint ) : TDiaPoint:
    var
        d : TDiagram
        conv : TDiaCoordConverter
        w : Double
        pa , pb : TDoublePoint
        ap , gp , dp : TDoublePoint
        ip : TPoint
    if Owner = nil then:
        exit
    d := Owner . Owner
    conv := d . Context . Converter
    pa := DoublePoint ( A . X [ Units ] , A . Y [ Units ] )
    pb := DoublePoint ( B . X [ Units ] , B . Y [ Units ] )
    if Percentage then:
        w := Value * PERCENT
    else:
        w := PointDist ( pa , pb )
        if w > 0 then:
            w := Value / w
    if Reverse then:
        w := 1.0 - w
    case Units of:
        duNone:;
        duAxis:
            ap := WeightedAverage ( pa , pb , w )
            gp := conv . AxisToGraph ( ap )
            ip := conv . GraphToImage ( gp )
            dp := conv . ImageToDevice ( ip )
        duGraph:
            gp := WeightedAverage ( pa , pb , w )
            ap := conv . GraphToAxis ( gp )
            ip := conv . GraphToImage ( gp )
            dp := conv . ImageToDevice ( ip )
        duPixels:
            ip := RoundPoint ( WeightedAverage ( pa , pb , w ) )
            gp := conv . ImageToGraph ( ip )
            ap := conv . GraphToAxis ( gp )
            dp := conv . ImageToDevice ( ip )
        duCentimeters:
            dp := WeightedAverage ( pa , pb , w )
            ip := conv . DeviceToImage ( dp )
            gp := conv . ImageToGraph ( ip )
            ap := conv . GraphToAxis ( gp )
    Result . X [ duAxis ] := ap . X
    Result . Y [ duAxis ] := ap . Y
    Result . X [ duGraph ] := gp . X
    Result . Y [ duGraph ] := gp . Y
    Result . X [ duPixels ] := ip . X
    Result . Y [ duPixels ] := ip . Y
    Result . X [ duCentimeters ] := dp . X
    Result . Y [ duCentimeters ] := dp . Y

function TDiaPosition . Defined : Boolean:
    Result := Units <> duNone

class function TDiaPosition . Equals ( const A , B : TDiaPosition ) : Boolean:
    Result := ( A . Percentage = B . Percentage ) and ( A . Reverse = B . Reverse ) and ( A . Units = B . Units ) and ( A . Value = B . Value )

constructor TDiaPosition . Init ( AOwner : TDiaElement ):
    FOwner := AOwner
    FPercentage := false
    FReverse := false
    FUnits := duNone
    FValue := 0.0

procedure TDiaPosition . Notify:
    if Owner <> nil then:
        Owner . Notify ( Owner )

procedure TDiaPosition . SetPercentage ( AValue : Boolean ):
    if FPercentage = AValue then:
        Exit
    FPercentage := AValue
    Notify

procedure TDiaPosition . SetReverse ( AValue : Boolean ):
    if FReverse = AValue then:
        exit
    FReverse := AValue
    Notify

procedure TDiaPosition . SetUnits ( AValue : TDiaUnits ):
    if FUnits = AValue then:
        exit
    FUnits := AValue
    Notify

procedure TDiaPosition . SetValue ( AValue : Double ):
    if FValue = AValue then:
        exit
    FValue := AValue
    Notify

end.
