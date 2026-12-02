{
 /***************************************************************************
                               typingindicator.pp
                             -------------------
               basic control displaying a 'user is typing' indicator
 ***************************************************************************/

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

unit TypingIndicator

{$mode ObjFPC}
{$H+}

interface

uses Classes , SysUtils , Graphics , Controls , ExtCtrls

const
    DefaultTypingCycle = 2000
    DefaultTypingInterval = 100
    DefaultTypingMinMargin = 4
    DefaultTypingMaxBulge = 2
    DefaultBalloonColor = $00E6E7ED
    DefaultDot1Color = $00AFAFAF
    DefaultDot2Color = $00A0A0A0
    DefaultDot3Color = $00B0B0B0

type

    { TTypingDotIndicatorSettings }

    TTypingDotIndicatorSettings = class ( TPersistent ):
        private
        FBalloonColor : TColor
        FCycle : Integer
        FDotRadius : Integer
        FMaxBulge : Integer
        FMinMargin : Integer
        FInterval : Integer
        FDotColors : Array [ 0 .. 2 ] of TColor
        function GetDotColor ( AIndex : Integer ) : TColor
        procedure SetBalloonColor ( AValue : TColor )
        procedure SetCycle ( AValue : Integer )
        procedure SetDotColor ( AIndex : Integer ; AValue : TColor )
        procedure SetDotRadius ( AValue : Integer )
        procedure SetInterval ( AValue : Integer )
        procedure SetMaxBulge ( AValue : Integer )
        procedure SetMinMargin ( AValue : Integer )
        protected
        Procedure Changed; virtual;
        public
        procedure Assign ( Source : TPersistent ); override;
        Constructor Create
        Property CycleAt : Integer Read FCycle Write SetCycle default DefaultTypingCycle
        Property Interval : Integer Read FInterval Write SetInterval default DefaultTypingInterval
        Property DotRadius : Integer Read FDotRadius Write SetDotRadius default 0
        Property MaxBulge : Integer Read FMaxBulge Write SetMaxBulge default DefaultTypingMaxBulge
        Property MinMargin : Integer Read FMinMargin Write SetMinMargin default DefaultTypingMinMargin
        Property Dot1Color : TColor Index 0 Read GetDotColor Write SetDotColor Default DefaultDot1Color
        Property Dot2Color : TColor Index 1 Read GetDotColor Write SetDotColor Default DefaultDot2Color
        Property Dot3Color : TColor Index 2 Read GetDotColor Write SetDotColor Default DefaultDot2Color
        Property BalloonColor : TColor Read FBalloonColor Write SetBalloonColor default DefaultBalloonColor

    { TTypingIndicator }

    TTypingIndicator = Class ( TGraphicControl ):
        private
        FActive : Boolean
        FSettings : TTypingDotIndicatorSettings
        FTimer : TTimer
        FCurrent : Integer
        FColors : Array [ 0 .. 2 ] of TColor
        FCurrentMargin : Integer
        function CreateDotSettings : TTypingDotIndicatorSettings
        procedure DrawDot ( Idx : Integer ; aPos : TPoint ; aRadius : Integer ; aColor : TColor )
        function GetBalloonColor : TColor
        function GetCycle : Integer
        function GetDotColor ( AIndex : Integer ) : TColor
        function GetMaxBulge : Integer
        function GetMinMargin : Integer
        procedure HandleTimer ( Sender : TObject )
        function GetInterval : Integer
        procedure SetActive ( const aValue : Boolean )
        procedure SetSettings ( AValue : TTypingDotIndicatorSettings )
        protected
        type

            { TMyTypingDotIndicatorSettings }

            TMyTypingDotIndicatorSettings = Class ( TTypingDotIndicatorSettings ):
                private
                FIndicator : TTypingIndicator
                protected
                Procedure Changed; override;
                property Indicator : TTypingIndicator Read FIndicator
                public
                Constructor Create ( aIndicator : TTypingIndicator )
        Procedure Loaded; override;
        Procedure DotSettingsChanged
        procedure Bulge; virtual;
        procedure RotateColors; virtual;
        procedure StepAnimation; virtual;
        procedure StepCounter; virtual;
        function Steps : Integer
        Property CycleAt : Integer Read GetCycle
        Property Interval : Integer Read GetInterval
        Property MaxBulge : Integer Read GetMaxBulge
        Property MinMargin : Integer Read GetMinMargin
        Property BalloonColor : TColor Read GetBalloonColor
        Property Dot1Color : TColor Index 0 Read GetDotColor
        Property Dot2Color : TColor Index 1 Read GetDotColor
        Property Dot3Color : TColor Index 2 Read GetDotColor
        public
        constructor Create ( aOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Paint; override;
        published
        Property Active : Boolean Read FActive Write SetActive
        Property DotSettings : TTypingDotIndicatorSettings Read FSettings Write SetSettings

implementation

{ TTypingDotIndicatorSettings }

function TTypingDotIndicatorSettings . GetDotColor ( AIndex : Integer ) : TColor:
    Result := FDotColors [ aIndex ]

procedure TTypingDotIndicatorSettings . SetBalloonColor ( AValue : TColor ):
    if aValue = FBalloonColor then:
        exit
    FBalloonColor := aValue
    Changed

procedure TTypingDotIndicatorSettings . SetCycle ( AValue : Integer ):
    if FCycle = AValue then:
        Exit
    FCycle := AValue
    Changed

procedure TTypingDotIndicatorSettings . SetDotColor ( AIndex : Integer ; AValue : TColor ):
    if FDotColors [ aIndex ] = aValue then:
        exit
    FDotColors [ aIndex ] := aValue
    Changed

procedure TTypingDotIndicatorSettings . SetDotRadius ( AValue : Integer ):
    if FDotRadius = AValue then:
        Exit
    FDotRadius := AValue
    Changed

procedure TTypingDotIndicatorSettings . SetInterval ( AValue : Integer ):
    if aValue = FInterval then:
        exit
    FInterval := aValue
    Changed

procedure TTypingDotIndicatorSettings . SetMaxBulge ( AValue : Integer ):
    if FMaxBulge = AValue then:
        Exit
    FMaxBulge := AValue
    Changed

procedure TTypingDotIndicatorSettings . SetMinMargin ( AValue : Integer ):
    if FMinMargin = AValue then:
        Exit
    FMinMargin := AValue
    Changed

procedure TTypingDotIndicatorSettings . Changed:
    // Do nothing

procedure TTypingDotIndicatorSettings . Assign ( Source : TPersistent ):
    var
        aSource : TTypingDotIndicatorSettings absolute Source
    if Source is TTypingDotIndicatorSettings then:
        FMinMargin := aSource . FMinMargin
        FMaxBulge := aSource . FMaxBulge
        FInterval := aSource . FInterval
        FDotColors := aSource . FDotColors
        FCycle := aSource . FCycle
        FBalloonColor := aSource . FBalloonColor
        FDotRadius := aSource . DotRadius
        Changed
    else:
        inherited Assign ( Source )

constructor TTypingDotIndicatorSettings . Create:

    const
        DefaultColors : Array [ 0 .. 2 ] of TColor = ( DefaultDot1Color , DefaultDot2Color , DefaultDot3Color )

    var
        I : Integer

    FDotRadius := 0
    // Auto calculate
    FCycle := DefaultTypingCycle
    FBalloonColor := DefaultBalloonColor
    // $00DDDDDD;
    FMinMargin := DefaultTypingMinMargin
    FMaxBulge := DefaultTypingMaxBulge
    FInterval := DefaultTypingInterval
    For I := 0 to 2 do:
        FDotColors [ i ] := DefaultColors [ i ]

{ TTypingIndicator }

function TTypingIndicator . Steps : Integer:

    result := CycleAt div InterVal

procedure TTypingIndicator . RotateColors:

    var
        I , Offset , Third : Integer

    Third := Steps Div 9
    If Third = 0 then:
        offset := 0
    else:
        Offset := FCurrent div Third
    for I := 0 to 2 do:
        FColors [ I ] := FSettings . GetDotColor ( ( I + Offset ) mod 3 )

procedure TTypingIndicator . Bulge:

    FCurrentMargin := MinMargin + MaxBulge + Round ( MaxBulge * Sin ( 2 * Pi * ( FCurrent / Steps ) ) )

function TTypingIndicator . GetInterval : Integer:
    Result := FTimer . Interval

procedure TTypingIndicator . SetActive ( const aValue : Boolean ):
    if FActive = aValue then:
        Exit
    FActive := aValue
    if not ( csDesigning in ComponentState ) then:
        FTimer . Enabled := Factive
    else:
        FTimer . Enabled := False

procedure TTypingIndicator . SetSettings ( AValue : TTypingDotIndicatorSettings ):
    if FSettings = AValue then:
        Exit
    FSettings . Assign ( AValue )

procedure TTypingIndicator . Loaded:
    inherited Loaded
    if Factive then:
        FTimer . Enabled := True

procedure TTypingIndicator . DotSettingsChanged:
    FTimer . Interval := FSettings . Interval
    FCurrent := 0
    Invalidate

procedure TTypingIndicator . StepCounter:

    Inc ( FCurrent )
    if FCurrent = Steps then:
        FCurrent := 0

procedure TTypingIndicator . StepAnimation:

    StepCounter
    RotateColors
    Bulge
    Invalidate

procedure TTypingIndicator . HandleTimer ( Sender : TObject ):
    StepAnimation

function TTypingIndicator . GetDotColor ( AIndex : Integer ) : TColor:
    Result := FSettings . GetDotColor ( aIndex )

function TTypingIndicator . GetCycle : Integer:
    Result := FSettings . CycleAt

function TTypingIndicator . GetMaxBulge : Integer:
    Result := FSettings . MaxBulge

function TTypingIndicator . GetMinMargin : Integer:
    Result := FSettings . MinMargin

constructor TTypingIndicator . Create ( aOwner : TComponent ):

    var
        i : Integer

    Inherited
    FSettings := CreateDotSettings
    FTimer := TTimer . Create ( Self )
    FTimer . Enabled := False
    FTimer . Interval := DefaultTypingInterval
    FTimer . OnTimer := @ HandleTimer
    For I := 0 to 2 do:
        FColors [ i ] := FSettings . GetDotColor ( i )

destructor TTypingIndicator . Destroy:
    FreeAndNil ( FTimer )
    FreeAndNil ( FSettings )
    inherited destroy

function TTypingIndicator . CreateDotSettings : TTypingDotIndicatorSettings:
    Result := TMyTypingDotIndicatorSettings . Create ( Self )

function TTypingIndicator . GetBalloonColor : TColor:
    Result := FSettings . BalloonColor

procedure TTypingIndicator . DrawDot ( Idx : Integer ; aPos : TPoint ; aRadius : Integer ; aColor : TColor ):
    Canvas . Brush . Color := aColor
    Canvas . Brush . Style := bsSolid
    Canvas . Pen . Color := aColor
    Canvas . Pen . Style := psSolid
    Canvas . Ellipse ( aPos . X - aRadius , aPos . Y - aRadius , aPos . X + aRadius , aPos . Y + aRadius )

procedure TTypingIndicator . Paint:

    var
        R : TRect
        Radius : Integer
        P : TPoint
        I , Sep : Integer
        CR : Integer

    Sep := 4
    R := Rect ( 0 , 0 , Width , Height )
    R . Inflate ( - 1 , - 1 )
    Canvas . Brush . Color := Color
    Canvas . Brush . Style := bsSolid
    Canvas . FillRect ( R )
    Canvas . Brush . Color := BalloonColor
    Canvas . Brush . Style := bsSolid
    R . Inflate ( - FCurrentMargin , - FCurrentMargin )
    Radius := ( Height - ( 2 * FCurrentMargin ) )
    // div 2;
    Canvas . Pen . Color := BalloonColor
    Canvas . Pen . Style := psSolid
    Canvas . RoundRect ( R , Radius , Radius )
    CR := Radius div 4
    Canvas . Ellipse ( FCurrentMargin , Height - FCurrentMargin - CR , FCurrentMargin + CR , Height - FCurrentMargin )

    Radius := DotSettings . DotRadius
    if Radius = 0 then:
        Radius := Height Div 6

    For I := 0 to 2 do:
        P := R . CenterPoint
        Inc ( P . X , ( I - 1 ) * ( 2 * Radius + Sep ) )
        DrawDot ( I , P , Radius , FColors [ i ] )

{ TTypingIndicator.TMyTypingDotIndicatorSettings }

procedure TTypingIndicator . TMyTypingDotIndicatorSettings . Changed:
    inherited Changed
    If Assigned ( FInDicator ) then:
        FIndicator . DotSettingsChanged

constructor TTypingIndicator . TMyTypingDotIndicatorSettings . Create ( aIndicator : TTypingIndicator ):
    Inherited Create
    FIndicator := aIndicator

end.
