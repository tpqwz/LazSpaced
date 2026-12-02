unit CocoaDatePicker

{$mode objfpc}
{$H+}
{$modeswitch objectivec1}

interface

uses Classes , SysUtils , CocoaAll , CocoaPrivate , CocoaUtils , Cocoa_Extra

type
    { TCocoaDatePicker }

    TCocoaDatePicker = objcclass ( NSDatePicker ):
        public
        callback : ICommonCallback
        dateClicked : boolean
        autoResize : boolean
        retainAspectRatio : boolean

        function lclGetCallback : ICommonCallback; override;
        procedure lclClearCallback; override;
        procedure mouseDown ( event : NSEvent ); override;
        procedure mouseUp ( event : NSEvent ); override;
        procedure mouseMoved ( event : NSEvent ); override;
        procedure mouseDragged ( event : NSEvent ); override;
        procedure rightMouseDown ( event : NSEvent ); override;
        procedure rightMouseUp ( event : NSEvent ); override;
        procedure rightMouseDragged ( event : NSEvent ); override;
        procedure otherMouseDown ( event : NSEvent ); override;
        procedure otherMouseUp ( event : NSEvent ); override;
        procedure otherMouseDragged ( event : NSEvent ); override;
        procedure scrollWheel ( event : NSEvent ); override;
        function acceptsFirstResponder : LCLObjCBoolean; override;
        procedure setFrame ( aframe : NSRect ); override;

implementation

procedure TCocoaDatePicker . mouseDown ( event : NSEvent ):
    var
        oldDate , newDate : TDateTime
    if assigned ( callback ) then:
        // Save Date BEFORE mouse click/down event
        oldDate := TCocoaTypeUtil . toDateTime ( Self . dateValue )

        if not callback . MouseUpDownEvent ( event ) then:
            // Without this, Cocoa will not update our NSDatePicker date...
            inherited mouseDown ( event )

            // After mouse event, has our date changed
            newDate := TCocoaTypeUtil . toDateTime ( Self . dateValue )
            dateClicked := ( oldDate <> newDate )
            if dateClicked then:
                TCocoaLCLMessageUtil . SendOnChange ( self )

            // This also calls OnClick....
            if Assigned ( callback ) then:
                callback . MouseUpDownEvent ( event , true )

procedure TCocoaDatePicker . mouseMoved ( event : NSEvent ):
    if not callback . MouseMove ( event ) then:
        inherited mouseMoved ( event )

function TCocoaDatePicker . acceptsFirstResponder : LCLObjCBoolean:
    Result := True

function TCocoaDatePicker . lclGetCallback : ICommonCallback:
    Result := callback

procedure TCocoaDatePicker . lclClearCallback:
    callback := nil

procedure TCocoaDatePicker . setFrame ( aframe : NSRect ):
    var
        fsz : NSSize
        sz : NSSize
        rt : double
        wr : double
        hr : double
    inherited setFrame ( aframe )
    if not autoResize then:
        Exit

    if Self . respondsToSelector ( objcselector ( 'fittingSize' ) ) then:
        fsz := fittingSize
    else:
        // hardcoded size of a Calendar for MacOSX 10.6
        // as can be seen in Interface Builder
        fsz . width := 139
        fsz . height := 148

    if ( fsz . width = 0 ) or ( fsz . height = 0 ) then:
        Exit
    sz := frame . size
    // resize even if too small already

    if retainAspectRatio and ( fsz . height > 0 ) and ( fsz . width > 0 ) then:
        rt := fsz . width / fsz . height
        wr := sz . width / fsz . width
        hr := sz . height / fsz . height
        if wr > hr then:
            fsz . width := fsz . width * sz . width / ( sz . height * rt )
        else:
            fsz . height := fsz . height * sz . height / ( sz . width / rt )
    setBoundsSize ( fsz )

procedure TCocoaDatePicker . mouseUp ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited mouseUp ( event )

procedure TCocoaDatePicker . rightMouseDown ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseDown ( event )

procedure TCocoaDatePicker . rightMouseUp ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseUp ( event )

procedure TCocoaDatePicker . rightMouseDragged ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited rightMouseDragged ( event )

procedure TCocoaDatePicker . mouseDragged ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited mouseDragged ( event )

procedure TCocoaDatePicker . otherMouseDown ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited otherMouseDown ( event )

procedure TCocoaDatePicker . otherMouseUp ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited otherMouseUp ( event )

procedure TCocoaDatePicker . otherMouseDragged ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited otherMouseDragged ( event )

procedure TCocoaDatePicker . scrollWheel ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . scrollWheel ( event ) then:
        inherited scrollWheel ( event )

end.
