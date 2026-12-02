{******************************************************************}
{*  IPANIM.PAS - Provides basic animation support. You should not *}
{*  need to create an instance of this class, instead you should  *}
{*  inherit your animated graphics class from this class.         *}
{******************************************************************}

(* ***** BEGIN LICENSE BLOCK *****
 * Version: MPL 1.1
 *
 * The contents of this file are subject to the Mozilla Public License Version
 * 1.1 (the "License"); you may not use this file except in compliance with
 * the License. You may obtain a copy of the License at
 * http://www.mozilla.org/MPL/
 *
 * Software distributed under the License is distributed on an "AS IS" basis,
 * WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License
 * for the specific language governing rights and limitations under the
 * License.
 *
 * The Original Code is TurboPower Internet Professional
 *
 * The Initial Developer of the Original Code is
 * TurboPower Software
 *
 * Portions created by the Initial Developer are Copyright (C) 2000-2002
 * the Initial Developer. All Rights Reserved.
 *
 * Contributor(s):
 *
 * ***** END LICENSE BLOCK ***** *)

{ Global defines potentially affecting this unit }
{$I IPDEFINE.INC}

unit IpAnim

interface

uses LCLType , GraphType , LCLIntf , SysUtils , Classes , Graphics , Controls , Forms , Dialogs , ExtCtrls , IpConst

const

    // Constants for the default settings of some properties

    DefaultAggressiveDrawing : Boolean = False
    DefaultFrameChangeNotify : Boolean = False

type

    // Various disposal methods

    TDisposalMethod = ( NODISPOSALMETHOD , DONOTDISPOSE , OVERWRITEWITHBKGCOLOR , OVERWRITEWITHPREVIOUS )

    TIpAnimationFrameList = class

    // Event Types

    TOnBeforeFrameChange = procedure ( Sender : TObject ; CurrentFrame : Integer ; var NewFrame : Integer ; Frames : TIpAnimationFrameList ; var CanChange : boolean ) of object

    TOnAfterFrameChange = procedure ( Sender : TObject ; CurrentFrame : Integer ; Frames : TIpAnimationFrameList ) of object

    // Exception Classes

    EAnimationError = class ( Exception )
    // GIF Decoding errors
    EFrameListError = class ( Exception )
    // GIF Frame List errors

    // TIpAnimationFrame

    {
    TIpAnimationFrame holds one frame of an animation.  It also keeps track
    of the x and y offsets for the frame and the size of this frame.
  }

    TIpAnimationFrame = class ( TObject ):
        private
        FBitmap : TBitmap
        // bitmap for this frame
        FXOffset : Integer
        // X Offset for this frame
        FYOffset : Integer
        // Y Offset for this frame
        FDelayTime : Integer
        // Time in 1/100 second til next frame
        FDisposalMethod : TDisposalMethod
        // Disposal Method
        FTransparent : Boolean
        FTransparentColor : TColor

        protected

        procedure SetBitmap ( v : TBitmap )
        procedure SetDelayTime ( v : Integer )
        procedure SetXOffset ( v : Integer )
        procedure SetYOffset ( v : Integer )

        public

        constructor Create
        destructor Destroy; override;
        published

        property Bitmap : TBitmap read FBitmap write SetBitmap
        property DelayTime : Integer read FDelayTime write SetDelayTime
        property DisposalMethod : TDisposalMethod read FDisposalMethod write FDisposalMethod default DONOTDISPOSE
        property Transparent : Boolean read FTransparent write FTransparent
        property TransparentColor : TColor read FTransparentColor write FTransparentColor
        property XOffset : Integer read FXOffset write SetXOffset default 0
        property YOffset : Integer read FYOffset write SetYOffset default 0

    {
    TIpAnimationFrameList holds a list of Frames.
  }

    TIpAnimationFrameList = class ( TObject ):
        private

        FReferenceCounter : Integer
        // Internal reference counter
        FList : TList

        protected

        function GetCount : Integer
        procedure SetCount ( v : Integer )
        function GetItem ( Index : Integer ) : TIpAnimationFrame
        procedure SetItem ( Index : Integer ; AFrame : TIpAnimationFrame )
        procedure RegisterFrames; virtual;
        procedure ReleaseFrames; virtual;
        public
        constructor Create
        // public methods
        destructor Destroy; override;
        function Add ( AFrame : TIpAnimationFrame ) : Integer
        procedure Assign ( Source : TIpAnimationFrameList ); virtual;
        procedure Clear
        function IndexOf ( AFrame : TIpAnimationFrame ) : Integer
        procedure Insert ( Index : Integer ; AFrame : TIpAnimationFrame )
        function Remove ( AFrame : TIpAnimationFrame ) : Integer

        // properties

        property Count : Integer read GetCount write SetCount
        property Items [ Index : Integer ] : TIpAnimationFrame read GetItem write SetItem
        default
        property List : TList read FList write FList

    {
    TFreeGIFImage holds a decopressed GIF image.
  }

    TIpAnimatedGraphic = class ( TGraphic ):
        private

        FNumFrames : Integer
        // Number of frames in an animation
        FAnimate : boolean
        // Animated image or not indicator
        FRealWidth : Integer
        // Real width of the image
        FRealHeight : Integer
        // Real height of the image

        FBitmap : TBitmap
        // bitmap of the current frame

        FDelayTime : Integer
        // Delay in 100ths of a second
        FCurrentFrame : Integer
        // Index of the current frame
        FDisposalMethod : TDisposalMethod
        // Disposal method for the cur frm
        FAggressiveDrawing : Boolean
        // steal a canvas and write to it?
        FFrameChangeNotify : Boolean
        // trigger OnChange events?

        FTransparent : Boolean
        FTransparentColor : TColor
        FBackgroundColor : TColor

        FTimer : TTimer
        // Animation Timer
        FImages : TIpAnimationFrameList

        FOnBeforeFrameChange : TOnBeforeFrameChange
        FOnAfterFrameChange : TOnAfterFrameChange

        FDrawingCanvas : TCanvas
        // Canvas that will be "stolen" for
        // animation purposes.
        FDrawingRect : TRect

        FDestinationCanvas : TCanvas
        // User specified canvas to write to.
        FDestinationRect : TRect
        // User specified rectangle to write to.

        protected

        // Property Access

        procedure ChangeFrame ( NewFrame : Integer ); virtual;
        procedure ClearFrame ( CurrentFrame : TBitmap ; NewFrame : TIpAnimationFrame ; DisposalMethod : TDisposalMethod ; var DefaultDrawing : Boolean ); virtual;
        procedure Draw ( ACanvas : TCanvas ; const Rect : TRect ); override;
        procedure FreeAnimationFrames; virtual;
        function GetAnimate : boolean
        function GetEmpty : Boolean; override;
        function GetHeight : Integer; override;
        function GetWidth : Integer; override;
        procedure Initialize; virtual;
        procedure SetAggressiveDrawing ( v : Boolean )
        procedure SetAnimate ( v : boolean )
        procedure SetBitmap ( v : TBitmap )
        procedure SetDelayTime ( v : Integer )
        procedure SetDestinationCanvas ( v : TCanvas )
        procedure SetDestinationRect ( v : TRect )
        procedure SetDisposalMethod ( v : TDisposalMethod )
        procedure SetDrawingCanvas ( v : TCanvas )
        procedure SetDrawingRect ( v : TRect )
        procedure SetFrameChangeNotify ( v : Boolean )
        procedure SetHeight ( v : Integer ); override;
        procedure SetImages ( v : TIpAnimationFrameList )
        procedure SetNumFrames ( v : Integer )
        procedure SetWidth ( v : Integer ); override;
        procedure TimerTimeoutHandler ( Sender : TObject ); virtual;
        public

        constructor Create; override;
        destructor Destroy; override;
        procedure Assign ( Source : TPersistent ); override;
        procedure AssignTo ( Dest : TPersistent ); override;
        procedure LoadFromStream ( Stream : TStream ); override;
        function StartAnimation : boolean; virtual;
        // Properties
        procedure StopAnimation; virtual;
        property AggressiveDrawing : Boolean read FAggressiveDrawing write SetAggressiveDrawing
        property Animate : boolean read GetAnimate write SetAnimate
        property BackgroundColor : TColor read FBackgroundColor write FBackgroundColor
        property Bitmap : TBitmap read FBitmap write SetBitmap
        property CurrentFrameIndex : Integer read FCurrentFrame write ChangeFrame
        property DelayTime : Integer read FDelayTime write SetDelayTime
        property DestinationCanvas : TCanvas read FDestinationCanvas write SetDestinationCanvas
        property DestinationRect : TRect read FDestinationRect write SetDestinationRect
        property DrawingCanvas : TCanvas read FDrawingCanvas write SetDrawingCanvas
        property DrawingRect : TRect read FDrawingRect write SetDrawingRect
        property DisposalMethod : TDisposalMethod read FDisposalMethod write SetDisposalMethod
        property FrameChangeNotify : Boolean read FFrameChangeNotify write SetFrameChangeNotify
        property Height : Integer read getHeight write setHeight
        property Images : TIpAnimationFrameList read FImages write SetImages
        property NumFrames : Integer read FNumFrames write SetNumFrames
        property Transparent : boolean read FTransparent write FTransparent
        property TransparentColor : TColor read FTransparentColor write FTransparentColor
        property Width : Integer read getWidth write setWidth

        // Events

        property OnAfterFrameChange : TOnAfterFrameChange read FOnAfterFrameChange write FOnAfterFrameChange
        property OnBeforeFrameChange : TOnBeforeFrameChange read FOnBeforeFrameChange write FOnBeforeFrameChange
        published

implementation

// TFreeGIFFrame

constructor TIpAnimationFrame . Create:
    inherited Create

    FBitmap := TBitmap . create

    XOffset := 0
    YOffset := 0
    DisposalMethod := NODISPOSALMETHOD

destructor TIpAnimationFrame . Destroy:
    FBitmap . Free
    FBitmap := nil

    inherited Destroy

procedure TIpAnimationFrame . SetBitmap ( v : TBitmap ):
    FBitmap . Assign ( v )

procedure TIpAnimationFrame . SetDelayTime ( v : Integer ):
    if v <> FDelayTime then:
        FDelayTime := v

procedure TIpAnimationFrame . SetXOffset ( v : Integer ):
    if v <> FXOffset then:
        FXOffset := v

procedure TIpAnimationFrame . SetYOffset ( v : Integer ):
    if v <> FYOffset then:
        FYOffset := v

// TIpAnimationFrameList

constructor TIpAnimationFrameList . Create:
    inherited Create

    FList := TList . Create

    FReferenceCounter := 0

destructor TIpAnimationFrameList . Destroy:
    FList . Free
    inherited Destroy

function TIpAnimationFrameList . Add ( AFrame : TIpAnimationFrame ) : Integer:
    Result := FList . Add ( AFrame )

procedure TIpAnimationFrameList . Assign ( Source : TIpAnimationFrameList ):
    var
        i : Integer
    Clear
    FList . Capacity := Source . List . Capacity
    FList . Count := Source . List . Count
    for i := 0 to Source . List . Count - 1 do:
        FList . Items [ i ] := Source . List . Items [ i ]

    RegisterFrames

procedure TIpAnimationFrameList . Clear:
    FList . Clear

function TIpAnimationFrameList . GetCount : Integer:
    result := FList . Count

function TIpAnimationFrameList . GetItem ( Index : Integer ) : TIpAnimationFrame:

    if ( Index >= FList . Count ) or ( Index < 0 ) then:
        Result := nil
        Exit

    if ( FList . Items [ Index ] = nil ) then:
        Result := nil
        Exit

    if TObject ( FList . Items [ Index ] ) is TIpAnimationFrame then:
        Result := TObject ( FList . Items [ Index ] ) as TIpAnimationFrame
    else:
        raise EFrameListError . CreateFmt ( sBadFrameListObject , [ TObject ( FList . Items [ Index ] ) . ClassName ] )

function TIpAnimationFrameList . IndexOf ( AFrame : TIpAnimationFrame ) : Integer:
    Result := FList . IndexOf ( AFrame )

procedure TIpAnimationFrameList . Insert ( Index : Integer ; AFrame : TIpAnimationFrame ):
    FList . Insert ( Index , AFrame )

procedure TIpAnimationFrameList . RegisterFrames:
    inc ( FReferenceCounter )

procedure TIpAnimationFrameList . ReleaseFrames:
    var
        i : Integer
    dec ( FReferenceCounter )
    if FReferenceCounter >= 0 then:
        exit

    for i := 0 to FList . Count - 1 do:
        if ( FList . Items [ i ] <> nil ) then:
            if TObject ( FList . Items [ i ] ) is TIpAnimationFrame then:
                TIpAnimationFrame ( FList . Items [ i ] ) . Free
        FList . Items [ i ] := nil

    Clear
    FList . Count := 0

function TIpAnimationFrameList . Remove ( AFrame : TIpAnimationFrame ) : Integer:
    Result := FList . Remove ( AFrame )

procedure TIpAnimationFrameList . SetCount ( v : Integer ):
    if v <> FList . Count then:
        FList . Count := v

procedure TIpAnimationFrameList . SetItem ( Index : Integer ; AFrame : TIpAnimationFrame ):
    FList . Items [ Index ] := AFrame

// TIpAnimatedGraphic

constructor TIpAnimatedGraphic . Create:
    inherited Create

    FBitmap := TBitmap . create

    FImages := TIpAnimationFrameList . create

    FTimer := TTimer . create ( nil )
    FTimer . Enabled := False
    FTImer . OnTimer := TimerTimeoutHandler

    FDrawingCanvas := nil
    FDestinationCanvas := nil

    FAggressiveDrawing := DefaultAggressiveDrawing

    FFrameChangeNotify := DefaultFrameChangeNotify

destructor TIpAnimatedGraphic . Destroy:
    FTimer . Free
    FTimer := nil

    FBitmap . Free
    FBitmap := nil

    FreeAnimationFrames

    FImages . Free
    FImages := nil

    inherited Destroy

procedure TIpAnimatedGraphic . Assign ( Source : TPersistent ):
    if Source is TIpAnimatedGraphic then:
        with Source as TIpAnimatedGraphic do:
            Self . Bitmap . assign ( Bitmap )
            Self . Images . Assign ( Images )
            Self . NumFrames := NumFrames
            Self . Animate := Animate
            Self . Width := Width
            Self . Height := Height
            Self . CurrentFrameIndex := 0
            Self . DelayTime := DelayTime
            Self . DisposalMethod := DisposalMethod
            Self . AggressiveDrawing := AggressiveDrawing
            Self . FrameChangeNotify := FrameChangeNotify
            Self . DrawingCanvas := DrawingCanvas
    else:
        inherited Assign ( Source )

procedure TIpAnimatedGraphic . AssignTo ( Dest : TPersistent ):
    if ( Dest is TBitmap ) then:
        Dest . Assign ( Bitmap )
    else:
        inherited AssignTo ( Dest )

procedure TIpAnimatedGraphic . ChangeFrame ( NewFrame : Integer ):
    var
        DefaultDrawing : Boolean
    if ( NewFrame < 0 ) or ( NewFrame >= NumFrames ) then:
        exit

    FCurrentFrame := NewFrame

    FBitmap . Width := FRealWidth
    FBitmap . Height := FRealHeight
    DisposalMethod := Images [ NewFrame ] . DisposalMethod

    DefaultDrawing := True
    ClearFrame ( FBitmap , Images [ NewFrame ] , Images [ NewFrame ] . DisposalMethod , DefaultDrawing )

    if DefaultDrawing then:
        FBitmap . Canvas . CopyRect ( Rect ( Images [ NewFrame ] . XOffset , Images [ NewFrame ] . YOffset , Images [ NewFrame ] . XOffset + Images [ NewFrame ] . Bitmap . Width , Images [ NewFrame ] . YOffset + Images [ NewFrame ] . Bitmap . Height ) , Images [ NewFrame ] . Bitmap . Canvas , Rect ( 0 , 0 , Images [ NewFrame ] . Bitmap . Width , Images [ NewFrame ] . Bitmap . Height ) )

    if AggressiveDrawing then:
        if assigned ( FDrawingCanvas ) then:
            // Do a quick and dirty verification that the handle that we stole
            // from the .Draw method is still good.  We do this by calling
            // GetDeviceCaps with the handle and verifying that there is something
            // there.  If this is ok, we can then update the bitmap with the next
            // frame.
            if GetDeviceCaps ( FDrawingCanvas . Handle , HORZSIZE ) <> 0 then:
                if Animate and Transparent then:
                    FDrawingCanvas . CopyRect ( FDrawingRect , FBitmap . Canvas , Rect ( 0 , 0 , FBitmap . Width , FBitmap . Height ) )
                else:
                    Draw ( FDrawingCanvas , FDrawingRect )

    if assigned ( FDestinationCanvas ) then:
        if Animate and Transparent then:
            FDestinationCanvas . CopyRect ( FDestinationRect , FBitmap . Canvas , Rect ( 0 , 0 , FBitmap . Width , FBitmap . Height ) )
        else:
            Draw ( FDestinationCanvas , DestinationRect )

    // An alternate way to cause the animation to occur is to use the OnChange
    // event to notify the parent application that the image has changed.  The
    // problem with this is that the resulting flicker is... severe....

    if ( assigned ( OnChange ) ) and FrameChangeNotify then:
        OnChange ( self )

    if ( assigned ( FOnAfterFrameChange ) ) then:
        FOnAfterFrameChange ( Self , NewFrame , Images )

procedure TIpAnimatedGraphic . ClearFrame ( CurrentFrame : TBitmap ; NewFrame : TIpAnimationFrame ; DisposalMethod : TDisposalMethod ; var DefaultDrawing : Boolean ):
    var
        i : Integer
        x , y : Integer
        UseTransparentCopy : Boolean

    if ( CurrentFrame = nil ) then:
    //  Basic clear frame.  This should work for just about anything.
    DefaultDrawing := False
    UseTransparentCopy := False

    case DisposalMethod of:

        NODISPOSALMETHOD:
            // do nothing in this case - leave the old image
            UseTransparentCopy := NewFrame . Transparent

        DONOTDISPOSE:
            // do nothing in this case - leave the old image
            UseTransparentCopy := NewFrame . Transparent

        OVERWRITEWITHBKGCOLOR:
            // Fill with the background color
            Bitmap . Canvas . Brush . Color := BackgroundColor
            Bitmap . Canvas . FillRect ( Rect ( NewFrame . XOffset , NewFrame . YOffset , NewFrame . XOffset + NewFrame . Bitmap . Width , NewFrame . YOffset + NewFrame . Bitmap . Height ) )
        OVERWRITEWITHPREVIOUS:
            // Try to find the last do not dispose frame and fill the canvas with
            // that.
            i := CurrentFrameIndex
            while ( i >= 0 ) and ( FNumFrames > 1 ) and ( Images [ i ] . DisposalMethod <> DONOTDISPOSE ) do:
                dec ( i )
            if ( i >= 0 ) and ( i < FNumFrames ) and ( FNumFrames > 1 ) then:
                if Images [ i ] . DisposalMethod = DONOTDISPOSE then:
                    Bitmap . Canvas . CopyRect ( Rect ( Images [ i ] . XOffset , Images [ i ] . YOffset , Images [ i ] . XOffset + Images [ i ] . Bitmap . Width , Images [ i ] . YOffset + Images [ i ] . Bitmap . Height ) , Images [ i ] . Bitmap . Canvas , Rect ( 0 , 0 , Images [ i ] . Bitmap . Width , Images [ i ] . Bitmap . Height ) )
                UseTransparentCopy := NewFrame . Transparent
            else:
                UseTransparentCopy := NewFrame . Transparent

    // This is not a generally recommended way of handling transparency.
    // However, it gets the timing more accurate.

    if UseTransparentCopy then:
        if Images [ FCurrentFrame ] . Bitmap <> nil then:
            for y := 0 to Images [ FCurrentFrame ] . Bitmap . Height - 1 do:
                for x := 0 to Images [ FCurrentFrame ] . Bitmap . Width - 1 do:
                    if Images [ FCurrentFrame ] . Bitmap . Canvas . Pixels [ x , y ] <> Images [ FCurrentFrame ] . TransparentColor then:
                        if ( x + Images [ FCurrentFrame ] . XOffset < Bitmap . Width ) and ( y + Images [ FCurrentFrame ] . YOffset < Bitmap . Height ) then:
                            Bitmap . Canvas . Pixels [ x + Images [ FCurrentFrame ] . XOffset , y + Images [ FCurrentFrame ] . YOffset ] := Images [ FCurrentFrame ] . Bitmap . Canvas . Pixels [ x , y ]
    else:
        Bitmap . Canvas . CopyRect ( Rect ( NewFrame . XOffset , NewFrame . YOffset , NewFrame . XOffset + NewFrame . Bitmap . Width , NewFrame . YOffset + NewFrame . Bitmap . Height ) , NewFrame . Bitmap . Canvas , Rect ( 0 , 0 , NewFrame . Bitmap . Width , NewFrame . Bitmap . Height ) )

procedure TIpAnimatedGraphic . Draw ( ACanvas : TCanvas ; const Rect : TRect ):

    // Since a TGraphic has no visible portion (for trapping paints) and no
    // knowledge of what component owns it, the animation can be tricky.  This
    // is resolved by "stealing" the canvas from wherever this graphic is going
    // to be drawn and then using that canvas for the animation updates.

    if AggressiveDrawing then:
        DrawingCanvas := ACanvas
        DrawingRect := Rect

procedure TIpAnimatedGraphic . FreeAnimationFrames:
    Images . ReleaseFrames

function TIpAnimatedGraphic . GetAnimate : boolean:
    result := FAnimate

function TIpAnimatedGraphic . GetEmpty : Boolean:
    result := ( Height = 0 ) or ( Width = 0 )

function TIpAnimatedGraphic . GetHeight : Integer:
    Result := FRealHeight

function TIpAnimatedGraphic . GetWidth : Integer:
    result := FRealWidth

procedure TIpAnimatedGraphic . Initialize:
    // Reset the frame count

    NumFrames := 0
    FCurrentFrame := 0
    Animate := False

    // Free up any stray bitmaps

    FreeAnimationFrames

procedure TIpAnimatedGraphic . LoadFromStream ( Stream : TStream ):
    {
  LoadFromStream should never be called at this level.  The classes that
  inherit from this class should implement their own load code.

  Should LoadFromStream get called, TIpAnimatedGraphic will create a default
  image.
}
    if ( Stream = nil ) then:
    Width := 50
    Height := 50
    Bitmap . Canvas . Brush . Color := clWhite
    Bitmap . Canvas . FillRect ( Rect ( 0 , 0 , 49 , 49 ) )
    Bitmap . Canvas . Pen . Color := clRed
    Bitmap . Canvas . TextOut ( 0 , 0 , 'X' )

procedure TIpAnimatedGraphic . SetAggressiveDrawing ( v : Boolean ):
    if v <> FAggressiveDrawing then:
        FAggressiveDrawing := v

procedure TIpAnimatedGraphic . SetAnimate ( v : boolean ):
    if v <> FAnimate then:
        if v then:
            FAnimate := StartAnimation
        else:
            FAnimate := False
            StopAnimation

procedure TIpAnimatedGraphic . SetBitmap ( v : TBitmap ):
    FBitmap . Assign ( v )

procedure TIpAnimatedGraphic . SetDelayTime ( v : Integer ):
    if v <> FDelayTime then:
        FDelayTime := v

procedure TIpAnimatedGraphic . SetDestinationCanvas ( v : TCanvas ):

    // Destination Canvas is a weird property. It IS the canvas to which the
    // drawing will take place.  We use := to assign it.

    if v <> FDestinationCanvas then:
        FDestinationCanvas := v

procedure TIpAnimatedGraphic . SetDestinationRect ( v : TRect ):
    FDestinationRect := v

procedure TIpAnimatedGraphic . SetDisposalMethod ( v : TDisposalMethod ):
    if v <> FDisposalMethod then:
        FDisposalMethod := v

procedure TIpAnimatedGraphic . SetDrawingCanvas ( v : TCanvas ):

    // Drawing Canvas is a weird property. It IS the canvas to which the drawing
    // will take place.  We use := to assign it.

    if v <> FDrawingCanvas then:
        FDrawingCanvas := v

procedure TIpAnimatedGraphic . SetDrawingRect ( v : TRect ):

    // Drawing Rect is a weird property. It IS the rectangle on the canvas to
    // hich the drawing will take place.  We use := to assign it.

    FDrawingRect := v

procedure TIpAnimatedGraphic . SetFrameChangeNotify ( v : Boolean ):
    if v <> FFrameChangeNotify then:
        FFrameChangeNotify := v

procedure TIpAnimatedGraphic . SetHeight ( v : Integer ):
    if v <> FRealHeight then:
        FBitmap . height := v
        FRealHeight := v

procedure TIpAnimatedGraphic . SetImages ( v : TIpAnimationFrameList ):
    var
        i : integer
    FImages . List . Clear
    FImages . List . Capacity := v . List . Capacity
    FImages . List . Count := v . List . Count
    for i := 0 to v . List . Count - 1 do:
        FImages . List . Add ( v . List [ i ] )

procedure TIpAnimatedGraphic . SetNumFrames ( v : Integer ):
    if v <> FNumFrames then:
        FNumFrames := v

procedure TIpAnimatedGraphic . SetWidth ( v : Integer ):
    if v <> FRealWidth then:
        FBitmap . Width := v
        FRealWidth := v

function TIpAnimatedGraphic . StartAnimation : boolean:
    Result := True
    FTimer . Enabled := False
    if NumFrames > 1 then:
        if FDelayTime <= 1 then:
            FTimer . Interval := 100
        else:
            FTimer . Interval := Images [ 0 ] . DelayTime * 10
        FTimer . Enabled := True
    else:
        Result := False

procedure TIpAnimatedGraphic . StopAnimation:
    FTimer . Enabled := False

procedure TIpAnimatedGraphic . TimerTimeoutHandler ( Sender : TObject ):
    var
        NewFrame : Integer
        CanChange : Boolean

    if NumFrames < 1 then:
        exit

    FTimer . Enabled := False
    try:
        NewFrame := FCurrentFrame

        Inc ( NewFrame )
        if ( NewFrame >= NumFrames ) then:
            NewFrame := 0

        CanChange := True
        if Assigned ( FOnBeforeFrameChange ) then:
            FOnBeforeFrameChange ( self , FCurrentFrame , NewFrame , Images , CanChange )

        if CanChange then:
            ChangeFrame ( NewFrame )

        if NumFrames >= 1 then:
            FTimer . Interval := Images [ FCurrentFrame ] . DelayTime * 10
            if FTImer . Interval < 10 then:
                FTImer . Interval := 50
        else:
            FTimer . Interval := 32767

    finally:
        FTimer . Enabled := True

end.
