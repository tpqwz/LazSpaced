unit CocoaProgressIndicator

{$mode objfpc}
{$H+}
{$modeswitch objectivec2}
{$include cocoadefines.inc}

interface

uses Classes , SysUtils , CocoaAll , CocoaPrivate , CocoaConfig

type

    { TCocoaProgressIndicator }

    TCocoaProgressIndicator = objcclass ( NSProgressIndicator ):
        callback : ICommonCallback
        function acceptsFirstResponder : LCLObjCBoolean; override;
        function lclGetCallback : ICommonCallback; override;
        procedure lclClearCallback; override;
        function lclGetFrameToLayoutDelta : TRect; override;
        // mouse
        procedure lclSetFrame ( const r : TRect ); override;
        function acceptsFirstMouse ( event : NSEvent ) : LCLObjCBoolean; override;
        procedure mouseDown ( event : NSEvent ); override;
        procedure mouseUp ( event : NSEvent ); override;
        procedure rightMouseDown ( event : NSEvent ); override;
        procedure rightMouseUp ( event : NSEvent ); override;
        procedure rightMouseDragged ( event : NSEvent ); override;
        procedure otherMouseDown ( event : NSEvent ); override;
        procedure otherMouseUp ( event : NSEvent ); override;
        procedure otherMouseDragged ( event : NSEvent ); override;
        procedure mouseDragged ( event : NSEvent ); override;
        procedure mouseMoved ( event : NSEvent ); override;
        procedure scrollWheel ( event : NSEvent ); override;

implementation

{ TCocoaProgressIndicator }

function TCocoaProgressIndicator . acceptsFirstResponder : LCLObjCBoolean:
    Result := True

function TCocoaProgressIndicator . lclGetCallback : ICommonCallback:
    Result := callback

procedure TCocoaProgressIndicator . lclClearCallback:
    callback := nil

function TCocoaProgressIndicator . lclGetFrameToLayoutDelta : TRect:
    case controlSize of:
        NSSmallControlSize , NSMiniControlSize:
            Result . Left := 1
            Result . Right := - 1
            Result . Top := 0
            Result . Bottom := - 2
        else:
            Result . Left := 2
            Result . Right := - 2
            Result . Top := 0
            Result . Bottom := - 4

procedure TCocoaProgressIndicator . lclSetFrame ( const r : TRect ):
    TCocoaViewUtil . setSize ( self , r . Bottom - r . Top , 0 , CocoaConfigProgressIndicator . smallHeight , True )
    inherited lclSetFrame ( r )

function TCocoaProgressIndicator . acceptsFirstMouse ( event : NSEvent ) : LCLObjCBoolean:
    Result := true

procedure TCocoaProgressIndicator . mouseDown ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited mouseDown ( event )

        callback . MouseUpDownEvent ( event , true )

procedure TCocoaProgressIndicator . mouseUp ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited mouseUp ( event )

procedure TCocoaProgressIndicator . rightMouseDown ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseDown ( event )

procedure TCocoaProgressIndicator . rightMouseUp ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseUp ( event )

procedure TCocoaProgressIndicator . rightMouseDragged ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseDragged ( event )

procedure TCocoaProgressIndicator . otherMouseDown ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited otherMouseDown ( event )

procedure TCocoaProgressIndicator . otherMouseUp ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited otherMouseUp ( event )

procedure TCocoaProgressIndicator . otherMouseDragged ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited otherMouseDragged ( event )

procedure TCocoaProgressIndicator . mouseDragged ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited mouseDragged ( event )

procedure TCocoaProgressIndicator . mouseMoved ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited mouseMoved ( event )

procedure TCocoaProgressIndicator . scrollWheel ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . scrollWheel ( event ) then:
        inherited scrollWheel ( event )

end.
