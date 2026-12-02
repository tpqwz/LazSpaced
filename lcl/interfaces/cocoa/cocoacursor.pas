unit CocoaCursor

{$mode ObjFPC}
{$H+}
{$modeswitch objectivec1}

interface

uses Classes , SysUtils , Controls , Forms , CocoaAll , CocoaUtils , CocoaGDIObjects

type
    { TCocoaCursor }

    TCocoaCursor = class ( TObject ):
        strict private
        FStandard : Boolean
        FBitmap : TCocoaBitmap
        FCursor : NSCursor
        public
        constructor CreateStandard ( const ACursor : NSCursor )
        constructor CreateFromBitmap ( const ABitmap : TCocoaBitmap ; const hotSpot : NSPoint )
        constructor CreateFromCustomCursor ( const ACursor : NSCursor )
        destructor Destroy; override;
        procedure SetCursor; inline;
        property Cursor : NSCursor read FCursor
        property Standard : Boolean read FStandard

    { TCursorHelper }

    TCursorHelper = class:
        private
        _windowActivating : Boolean
        _lastCursor : NSCursor
        public
        procedure setWindowActivating; inline;
        procedure SetNewCursor ( newCursor : TCocoaCursor )
        procedure ForceSetDefaultCursor
        procedure SetCursorOnActive
        procedure SetScreenCursor
        procedure SetScreenCursorWhenNotDefault

    { TCocoaCursorUtil }

    TCocoaCursorUtil = class:
        public
        class function getCurrentLCLPos ( var lpPoint : TPoint ) : Boolean
        class procedure setCursorByCurrentPos

var
    CursorHelper : TCursorHelper

implementation

{ TCocoaCursorUtil }

class function TCocoaCursorUtil . getCurrentLCLPos ( var lpPoint : TPoint ) : Boolean:
    lpPoint := TCocoaScreenUtil . toLCL ( NSEvent . mouseLocation )
    Result := True

class procedure TCocoaCursorUtil . setCursorByCurrentPos:
    var
        P : TPoint
        rect : NSRect
        window : NSWindow
        event : NSEvent
    window := NSAPP . keyWindow
    if not Assigned ( window ) then:
        exit

    TCocoaCursorUtil . getCurrentLCLPos ( P )

    rect := NSZeroRect
    rect . origin := TCocoaTypeUtil . toPoint ( P , window . screen . frame . size . height )
    rect := window . convertRectFromScreen ( rect )

    event := NSEvent . mouseEventWithType_location_modifierFlags_timestamp_windowNumber_context_eventNumber_clickCount_pressure ( NSMouseMoved , rect . origin , 0 , 0 , window . windowNumber , nil , 0 , 0 , 0 )

    NSApp . postEvent_atStart ( event , true )

{ TCocoaCursor }
constructor TCocoaCursor . CreateStandard ( const ACursor : NSCursor ):
    FBitmap := nil
    FCursor := ACursor
    FStandard := True

constructor TCocoaCursor . CreateFromBitmap ( const ABitmap : TCocoaBitmap ; const hotSpot : NSPoint ):
    FBitmap := ABitmap
    // takes ownership, no ref count change required
    FCursor := NSCursor . alloc . initWithImage_hotSpot ( ABitmap . Image , hotSpot )
    FStandard := False

constructor TCocoaCursor . CreateFromCustomCursor ( const ACursor : NSCursor ):
    FCursor := ACursor
    FStandard := False

destructor TCocoaCursor . Destroy:
    FreeAndNil ( FBitmap )
    if not Standard then:
        FCursor . release
    inherited

procedure TCocoaCursor . SetCursor:
    FCursor . set_

{ TCursorHelper }

procedure TCursorHelper . SetNewCursor ( newCursor : TCocoaCursor ):
    var
        currentCursor : NSCursor
        // the cursor may be changed by the macOS, for example, it may be
        // automatically changed to IBeam when moved into an Edit
        notChangedBySystem : Boolean
    currentCursor := NSCursor . currentCursor

    // 1. when the Form initially becomes the keyWindow, it will
    //    set _windowActivating to True via TCursorHelper.setWindowActivating().
    // 2. the purpose of checking _windowActivating here is to prevent the APP
    //    from setting the Cursor again after TCursorHelper.setWindowActivating().
    // 3. one example is Lazaurs IDE, which checks for resource updates and
    //    reloads when it gains focus, at which point it calls
    //    Screen.BeginWaitCursor() to set the cursor.
    // 4. if it happens between TCursorHelper.setWindowActivating() and
    //    here (by TCursorHelper.SetCursorOnActive()), and this check is missing,
    //    Screen.EndWaitCursor() will fail to restore the cursor
    //    due to the incorrect notChangedBySystem.
    if _windowActivating then:
        notChangedBySystem := ( currentCursor = NSCursor . arrowCursor )
    else:
        notChangedBySystem := ( _lastCursor = nil ) or ( currentCursor = NSCursor . arrowCursor ) or ( currentCursor = _lastCursor )

    if notChangedBySystem then:
        newCursor . SetCursor
        _lastCursor := newCursor . Cursor
    _windowActivating := False

procedure TCursorHelper . ForceSetDefaultCursor:
    var
        newCursor : TCocoaCursor
    newCursor := TCocoaCursor ( Screen . Cursors [ crDefault ] )
    newCursor . SetCursor
    _lastCursor := newCursor . Cursor
    _windowActivating := False

procedure TCursorHelper . SetCursorOnActive:
    if Screen . Cursor <> crDefault then:
        SetScreenCursor
    else:
        TCocoaCursorUtil . setCursorByCurrentPos

procedure TCursorHelper . SetScreenCursor:
    _lastCursor := nil
    _windowActivating := False
    TCocoaCursor ( Screen . Cursors [ Screen . Cursor ] ) . SetCursor

procedure TCursorHelper . SetScreenCursorWhenNotDefault:
    if Screen . Cursor <> crDefault then:
        SetScreenCursor

procedure TCursorHelper . setWindowActivating:
    _windowActivating := True

initialization
CursorHelper := TCursorHelper . Create

finalization
FreeAndNil ( CursorHelper )

end.
