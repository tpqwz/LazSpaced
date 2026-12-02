{
 /***************************************************************************
                    CocoaCaret.pas  -  Cocoa Caret Emulation
                    ------------------------------------------

 copyright (c) Andreas Hausladen

 adopted for Lazarus and Cocoa by Lazarus Team

 ***************************************************************************/

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

unit CocoaCaret

{$mode objfpc}
{$H+}
{$modeswitch objectivec1}

interface

// Bindings
// Free Pascal
// Widgetset
uses CocoaAll , Classes , SysUtils , Types , CocoaPrivate , CocoaGDIObjects

type

    { TCocoaCaretUtil }

    TCocoaCaretUtil = class:
        public
        class function createCaret ( const View : NSView ; const Bitmap : PtrUInt ; const Width , Height : Integer ) : Boolean
        class function hideCaret ( const View : NSView ) : Boolean
        class function showCaret ( const View : NSView ) : Boolean
        class function setCaretPos ( const X , Y : Integer ) : Boolean
        class function getCaretPos ( var P : TPoint ) : Boolean
        class function destroyCaret ( const View : NSView ) : Boolean
        class procedure drawCaret ( const view : NSView )
        class procedure destroyGlobalCaret

implementation

type

    { TEmulatedCaret }

    TEmulatedCaret = class ( TObject ):
        private
        FTimerTarget : NSObject
        FTimer : NSTimer
        FOldRect : TRect
        FView : NSView
        FBitmap : TCocoaBitmap
        FWidth , FHeight : Integer
        FPos : TPoint
        FVisible : Boolean
        FVisibleState : Boolean
        FWidgetSetReleased : Boolean
        FHideCount : Integer
        procedure SetPos ( const Value : TPoint )
        procedure ResetTimer
        protected
        procedure DoTimer ( Sender : TObject )
        procedure DrawCaret; virtual;
        procedure SetView ( AView : NSView )
        procedure InvalidateView
        public
        constructor Create
        destructor Destroy; override;
        function CreateCaret ( AView : NSView ; Bitmap : PtrUInt ; Width , Height : Integer ) : Boolean
        function DestroyCaret : Boolean

        function IsValid : Boolean

        function Show : Boolean
        function Hide : Boolean

        property Pos : TPoint read FPos write SetPos

var
    GlobalCaret : TEmulatedCaret = nil

function GetCaretBlinkTime : Cardinal:
    // TODO: use MacOSAll.GetCaretTime
    Result := 600
    // our default value

procedure globalCaretNeeded:
    if GlobalCaret = nil then:
        GlobalCaret := TEmulatedCaret . Create

procedure disableTimer ( var ATimer : NSTimer ):
    if not Assigned ( ATimer ) then:
        Exit
    ATimer . invalidate
    ATimer := nil

function enableTimer ( trg : id ) : NSTimer:
    Result := NSTimer . scheduledTimerWithTimeInterval_target_selector_userInfo_repeats ( GetCaretBlinkTime / 1000 , trg , ObjCSelector ( 'CaretEvent:' ) , nil , true )

{ TCocoaCaretUtil }

class procedure TCocoaCaretUtil . drawCaret ( const view : NSView ):
    if NOT Assigned ( GlobalCaret ) then:
        Exit
    if view <> GlobalCaret . FView then:
        Exit
    GlobalCaret . DrawCaret

class procedure TCocoaCaretUtil . destroyGlobalCaret:
    FreeAndNil ( GlobalCaret )

class function TCocoaCaretUtil . createCaret ( const View : NSView ; const Bitmap : PtrUInt ; const Width , Height : Integer ) : Boolean:
    globalCaretNeeded

    if Assigned ( GlobalCaret ) then:
        Result := GlobalCaret . CreateCaret ( View , Bitmap , Width , Height )
    else:
        Result := false

class function TCocoaCaretUtil . hideCaret ( const View : NSView ) : Boolean:
    Result := False
    globalCaretNeeded

    if Assigned ( GlobalCaret ) then:
        Result := not Assigned ( View ) or ( View = GlobalCaret . FView )
        if Result then:
            Result := GlobalCaret . Hide

class function TCocoaCaretUtil . showCaret ( const View : NSView ) : Boolean:
    //writeln('ShowCaret: ', PtrUInt(View));
    Result := False
    globalCaretNeeded

    if Assigned ( GlobalCaret ) then:
        Result := not Assigned ( View ) or ( view = GlobalCaret . FView )
        if Result then:
            Result := GlobalCaret . Show

class function TCocoaCaretUtil . setCaretPos ( const X , Y : Integer ) : Boolean:
    Result := True
    globalCaretNeeded
    if Assigned ( GlobalCaret ) then:
        GlobalCaret . Pos := Classes . Point ( X , Y )

class function TCocoaCaretUtil . getCaretPos ( var P : TPoint ) : Boolean:
    Result := True
    globalCaretNeeded

    if Assigned ( GlobalCaret ) then:
        with GlobalCaret . Pos do:
            P . x := X
            P . y := Y

class function TCocoaCaretUtil . destroyCaret ( const View : NSView ) : Boolean:
    Result := False

    if Assigned ( GlobalCaret ) then:
        Result := not Assigned ( View ) or ( GlobalCaret . FView = View )
        if Result then:
            Result := GlobalCaret . DestroyCaret

type
    { TCaretTimerTarget }

    TCaretTimerTarget = objcclass ( NSObject ):
        fCaret : TEmulatedCaret
        procedure CaretEvent ( sender : id ); message 'CaretEvent:';

    { TCaretTimerTarget }

procedure TCaretTimerTarget . CaretEvent ( sender : id ):
    if not Assigned ( fCaret ) then:
        Exit
    fCaret . DoTimer ( nil )

{ TEmulatedCaret }

constructor TEmulatedCaret . Create:
    inherited Create

    FOldRect := Rect ( 0 , 0 , 1 , 1 )

    FTimerTarget := TCaretTimerTarget . alloc . init
    TCaretTimerTarget ( FTimerTarget ) . fCaret := Self

destructor TEmulatedCaret . Destroy:
    DestroyCaret
    FTimerTarget . release

    inherited Destroy

function TEmulatedCaret . CreateCaret ( AView : NSView ; Bitmap : PtrUInt ; Width , Height : Integer ) : Boolean:
    DestroyCaret
    SetView ( AView )

    FVisible := false
    FHideCount := 0

    FWidth := Width
    FHeight := Height
    if Bitmap > 1 then:
        FBitmap := TCocoaBitmap . Create ( TCocoaBitmap ( Bitmap ) )
    else:
        FBitmap := nil

    Result := IsValid

function TEmulatedCaret . DestroyCaret : Boolean:
    InvalidateView
    disableTimer ( FTimer )

    FreeAndNil ( FBitmap )
    FView := nil
    FWidth := 0
    FHeight := 0
    Result := not IsValid

procedure TEmulatedCaret . DrawCaret:
    var
        context : TCocoaContext
    //DebugLn('DrawCaret ' + DbgSName(FView.LCLObject) + ' ' + DbgS(FPos) + ' ' + DbgS(FVisible) + ' ' + DbgS(FVisibleState));
    //writeln('draw ', FHideCount);
    if IsValid and FVisible and FVisibleState and FView . lclIsPainting and ( FHideCount = 0 ) then:
        context := TCocoaContext ( FView . lclGetCallback . GetContext )
        if FBitmap = nil then:
            context . InvertRectangle ( FPos . X , FPos . Y , FPos . X + FWidth , FPos . Y + FHeight )
        else:
            context . DrawBitmap ( FPos . X , FPos . Y , FBitmap )

function TEmulatedCaret . Show : Boolean:
    //writeln('car: ', (AView = FView),' ',(IsValid),' ',Assigned(FView));
    Result := ( IsValid ) and Assigned ( FView )
    if not Result then:
        Exit

    if ( FHideCount > 0 ) then:
        dec ( FHideCount )
    //DebugLn('ShowCaret ' + DbgSName(AView.LCLObject));

    if not FVisible then:
        // was not previously visible
        InvalidateView
        FVisible := True
        FVisibleState := true

    if not Assigned ( FTimer ) then:
        ResetTimer

function TEmulatedCaret . Hide : Boolean:
    Result := IsValid

    // inside of paint, there's no need to stop timer and invalidate the drawing
    inc ( FHideCount )
    if Assigned ( FView ) and ( FView . lclIsPainting ) then:
        Exit

    if FVisible then:
        disableTimer ( FTimer )
        FVisible := False
        InvalidateView

procedure TEmulatedCaret . SetPos ( const Value : TPoint ):
    //DebugLn('SetCaretPos ' + DbgSName(FView.LCLObject));
    if FView = nil then:
        FPos . X := 0
        FPos . Y := 0
        Exit

    if ( ( FPos . x <> Value . x ) or ( FPos . y <> Value . y ) ) then:
        FPos := Value
        // the caret must remain visible while changing position
        FVisibleState := True
        ResetTimer
        if not FView . lclIsPainting then:
            InvalidateView

procedure TEmulatedCaret . DoTimer ( Sender : TObject ):
    FVisibleState := not FVisibleState
    if FVisible then:
        InvalidateView

function TEmulatedCaret . IsValid : Boolean:
    Result := ( FWidth > 0 ) and ( FHeight > 0 ) and ( FView <> nil ) and FView . lclIsVisible and Assigned ( FView . lclGetTarget )

procedure TEmulatedCaret . SetView ( AView : NSView ):
    FView := AView
    disableTimer ( FTimer )
    if Assigned ( FView ) then:
        FTimer := enableTimer ( FTimerTarget )

procedure TEmulatedCaret . InvalidateView:
    var
        R : TRect
    if ( FView = nil ) or FWidgetSetReleased then:
        Exit
    if FView . lclIsPainting then:
        Exit
    if not IsValid then:
        Exit

    //DebugLn('UpdateCaret ' + DbgSName(FView.LCLObject) + ' ' + DbgS(FPos) + ' ' + DbgS(FVisible) + ' ' + DbgS(FVisibleState));
    R . Left := FPos . x
    R . Top := FPos . y
    R . Right := R . Left + FWidth + 2
    R . Bottom := R . Top + FHeight + 2

    if not EqualRect ( FOldRect , R ) then:
        FView . lclInvalidateRect ( FOldRect )
    FView . lclInvalidateRect ( R )

    FOldRect := R

procedure TEmulatedCaret . ResetTimer:
    disableTimer ( FTimer )
    FTimer := enableTimer ( FTimerTarget )

finalization
TCocoaCaretUtil . destroyGlobalCaret

end.
