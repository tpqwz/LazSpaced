{ $Id: $}
{                  --------------------------------------------
                  cocoatextedits.pas  -  Cocoa internal classes
                  --------------------------------------------

 This unit contains the private classhierarchy for the Cocoa implemetations

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit CocoaTextEdits

{$mode objfpc}
{$H+}
{$modeswitch objectivec2}
{$interfaces corba}
{$include cocoadefines.inc}

{.$DEFINE COCOA_DEBUG_SETBOUNDS}
{.$DEFINE COCOA_SPIN_DEBUG}
{.$DEFINE COCOA_SPINEDIT_INSIDE_CONTAINER}

interface

// needed for MinDouble, MaxDouble
uses Types , Classes , SysUtils , Math , LCLType , Graphics , Controls , StdCtrls , MacOSAll , CocoaAll , CocoaConfig , CocoaUtils , CocoaGDIObjects , CocoaPrivate

type

    TCocoaFieldEditor = objcclass

    NSTextField_LCLExt = objcprotocol:
        procedure lclSetMaxLength ( amax : integer ); message 'lclSetMaxLength:';

    { TCocoaVertAlignTextFieldCell }

    TCocoaVertAlignTextFieldCell = objcclass ( NSTextFieldCell ):
        public
        vertAlignment : TTextLayout
        public
        function drawingRectForBounds ( theRect : NSRect ) : NSRect; override;

    { TCocoaTextField }

    TCocoaTextField = objcclass ( NSTextField , NSTextField_LCLExt ):
        callback : ICommonCallback
        maxLength : Integer
        fixedInitSetting : Boolean

        function acceptsFirstResponder : LCLObjCBoolean; override;
        function lclGetCallback : ICommonCallback; override;
        // key
        procedure lclClearCallback; override;
        procedure textDidChange ( notification : NSNotification ); override;
        // mouse
        function textView_shouldChangeTextInRange_replacementString ( textView : NSTextView ; affectedCharRange : NSRange ; replacementString : NSString ) : ObjCBOOL; message 'textView:shouldChangeTextInRange:replacementString:';
        procedure mouseDown ( event : NSEvent ); override;
        procedure mouseUp ( event : NSEvent ); override;
        procedure rightMouseDown ( event : NSEvent ); override;
        procedure rightMouseUp ( event : NSEvent ); override;
        procedure otherMouseDown ( event : NSEvent ); override;
        procedure otherMouseUp ( event : NSEvent ); override;
        procedure mouseDragged ( event : NSEvent ); override;
        procedure mouseMoved ( event : NSEvent ); override;
        procedure scrollWheel ( event : NSEvent ); override;
        procedure lclSetMaxLength ( amax : integer )

    { TCocoaSecureTextField }

    TCocoaSecureTextField = objcclass ( NSSecureTextField , NSTextField_LCLExt ):
        public
        maxLength : Integer
        callback : ICommonCallback
        function acceptsFirstResponder : LCLObjCBoolean; override;
        function lclGetCallback : ICommonCallback; override;
        // key
        procedure lclClearCallback; override;
        // mouse
        procedure textDidChange ( notification : NSNotification ); override;
        procedure mouseDown ( event : NSEvent ); override;
        procedure mouseUp ( event : NSEvent ); override;
        procedure rightMouseDown ( event : NSEvent ); override;
        procedure rightMouseUp ( event : NSEvent ); override;
        procedure otherMouseDown ( event : NSEvent ); override;
        procedure otherMouseUp ( event : NSEvent ); override;
        procedure mouseDragged ( event : NSEvent ); override;
        procedure mouseMoved ( event : NSEvent ); override;
        procedure scrollWheel ( event : NSEvent ); override;
        procedure lclSetMaxLength ( amax : integer )

    { TCocoaTextView }

    TCocoaTextView = objcclass ( NSTextView , NSTextDelegateProtocol , NSTextViewDelegateProtocol ):
        public
        callback : ICommonCallback
        FEnabled : Boolean
        FUndoManager : NSUndoManager

        supressTextChangeEvent : Integer
        // if above zero, then don't send text change event
        wantReturns : Boolean

        procedure dealloc; override;
        function acceptsFirstResponder : LCLObjCBoolean; override;
        function lclGetCallback : ICommonCallback; override;
        procedure lclClearCallback; override;
        // keyboard
        procedure changeColor ( sender : id ); override;
        procedure cut ( sender : id ); override;
        procedure paste ( sender : id ); override;
        // mouse
        procedure insertNewline ( sender : id ); override;
        procedure mouseDown ( event : NSEvent ); override;
        procedure mouseUp ( event : NSEvent ); override;
        procedure rightMouseDown ( event : NSEvent ); override;
        procedure rightMouseUp ( event : NSEvent ); override;
        procedure otherMouseDown ( event : NSEvent ); override;
        procedure otherMouseUp ( event : NSEvent ); override;
        procedure mouseDragged ( event : NSEvent ); override;
        procedure mouseEntered ( event : NSEvent ); override;
        procedure mouseExited ( event : NSEvent ); override;
        procedure mouseMoved ( event : NSEvent ); override;
        function lclIsEnabled : Boolean; override;
        // delegate methods
        procedure lclSetEnabled ( AEnabled : Boolean ); override;
        procedure textDidChange ( notification : NSNotification ); message 'textDidChange:';
        procedure lclExpectedKeys ( var wantTabs , wantArrows , wantReturn , wantAll : Boolean ); override;
        function undoManagerForTextView ( view : NSTextView ) : NSUndoManager; message 'undoManagerForTextView:';

    { TCococaFieldEditorExt }

    // this override should take care of any Cocoa editors possible
    // for example NSSecureTextView used with TCocoaSecureField aka NSSecureTextField
    TCococaFieldEditorExt = objccategory ( NSTextView ):
        function lclGetCallback : ICommonCallback; reintroduce;

    { TCocoaFieldEditor }

    TCocoaFieldEditor = objcclass ( NSTextView ):
        public
        // This flag is used to hack an infinite loop
        // when switching "editable" (readonly) mode of NSTextField
        // see TCocoaWSCustomEdit.SetReadOnly
        goingReadOnly : Boolean
        function lclGetCallback : ICommonCallback; override;
        function becomeFirstResponder : LCLObjCBoolean; override;
        procedure setDelegate ( adelegate : NSTextDelegateProtocol ); override;
        // keyboard
        procedure lclReviseCursorColor; message 'lclReviseCursorColor';
        procedure cut ( sender : id ); override;
        procedure paste ( sender : id ); override;
        // mouse
        procedure insertNewline ( sender : id ); override;
        procedure mouseDown ( event : NSEvent ); override;
        procedure mouseUp ( event : NSEvent ); override;
        procedure rightMouseDown ( event : NSEvent ); override;
        procedure rightMouseUp ( event : NSEvent ); override;
        procedure otherMouseDown ( event : NSEvent ); override;
        procedure otherMouseUp ( event : NSEvent ); override;
        procedure mouseDragged ( event : NSEvent ); override;
        procedure mouseMoved ( event : NSEvent ); override;
        procedure scrollWheel ( event : NSEvent ); override;

    { TCocoaTextControlUtil }

    TCocoaTextControlUtil = class:
        public
        class procedure setStringValue ( const text : NSText ; const s : String )
        class function getStringValue ( const text : NSText ) : String
        class function setLCLFont ( const textField : NSTextField ; const lclFont : TFont ) : Boolean; overload;
        class function setLCLFont ( const textField : NSTextField ; const lclControl : TObject ) : Boolean; overload;
        class procedure setWordWrap ( const textView : NSTextView ; const scrollView : NSScrollView ; const wordWrap : Boolean )
        class procedure setAllignment ( const textView : NSTextView ; const align : TAlignment )
        class procedure setAllignment ( const textField : NSTextField ; const align : TAlignment )
        class procedure setBorderStyle ( const textField : NSTextField ; const lclEdit : TCustomEdit )
        class procedure setTextHint ( const textField : NSTextField ; const str : String ); overload;
        class procedure setTextHint ( const obj : NSObject ; const str : String ); overload;

    { TCocoaSpinEdit }
    {$IFDEF COCOA_SPINEDIT_INSIDE_CONTAINER}
    TCocoaSpinEdit = objcclass ( NSControl ):
        public
        callback : ICommonCallback
        Stepper : NSStepper
        Edit : NSTextField
        Spin : TCustomFloatSpinEdit
        procedure dealloc; override;
        procedure UpdateControl ( ASpinEdit : TCustomFloatSpinEdit ); message 'UpdateControl:';
        procedure CreateSubcontrols ( ASpinEdit : TCustomFloatSpinEdit ; const AParams : TCreateParams ); message 'CreateSubControls:AParams:';
        procedure PositionSubcontrols ( const ALeft , ATop , AWidth , AHeight : Integer ); message 'PositionSubcontrols:ATop:AWidth:AHeight:';
        procedure CalculateSubcontrolPos ( const ASpinLCLBounds : TRect ; out AEditBounds , AStepperBounds : TRect ); message 'CalculateSubcontrolPos:AEditBounds:AStepperBounds:';
        // lcl
        procedure StepperChanged ( sender : NSObject ); message 'StepperChanged:';
        function acceptsFirstResponder : Boolean; override;
        function lclGetCallback : ICommonCallback; override;
        // NSViewFix
        procedure lclClearCallback; override;
        function fittingSize : NSSize; override;
    {$ELSE}

    { TCocoaSpinEditStepper }

    TCocoaSpinEditStepper = objcclass ( NSStepper ):
        callback : ICommonCallback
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

    TCocoaSpinEdit = objcclass ( TCocoaTextField ):
        Stepper : NSStepper
        NumberFormatter : NSNumberFormatter
        decimalPlaces : Integer

        avoidChangeEvent : Integer
        anyChange : Boolean

        //Spin: TCustomFloatSpinEdit;
        procedure dealloc; override;
        function updateStepper : boolean; message 'updateStepper';
        procedure UpdateControl ( min , max , inc , avalue : double ; ADecimalPlaces : Integer ; checkMinMax : Boolean ); message 'UpdateControl::::::';
        procedure lclCreateSubcontrols ( const AParams : TCreateParams ); message 'lclCreateSubControls:';
        procedure lclReleaseSubcontrols; message 'lclReleaseSubcontrols';
        procedure PositionSubcontrols ( const ALeft , ATop , AWidth , AHeight : Integer ); message 'PositionSubcontrols:ATop:AWidth:AHeight:';
        procedure StepperChanged ( sender : NSObject ); message 'StepperChanged:';
        procedure textDidChange ( notification : NSNotification ); override;
        // lcl
        procedure textDidEndEditing ( notification : NSNotification ); override;
        function acceptsFirstResponder : LCLObjCBoolean; override;
        function lclGetCallback : ICommonCallback; override;
        procedure lclClearCallback; override;
        procedure lclSetVisible ( AVisible : Boolean ); override;
        // NSViewFix
        procedure lclSetFrame ( const r : TRect ); override;
        // mouse
        function fittingSize : NSSize; override;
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
    {$ENDIF}

    // they have already been added to Cocoa_Extra;
    // they are kept here just for historical compatibility.
const
    NSTextAlignmentLeft = 0
    NSTextAlignmentRight = {$ifdef USE_IOS_VALUES} 2 {$else} 1 {$endif}
    // it's 2 for iOS and family
    NSTextAlignmentCenter = {$ifdef USE_IOS_VALUES} 1 {$else} 2 {$endif}
    // it's 1 for iOS and family
    NSTextAlignmentJustified = 3
    NSTextAlignmentNatural = 4

implementation

{ TCococaFieldEditorExt }

function TCococaFieldEditorExt . lclGetCallback : ICommonCallback:
    if isFieldEditor and Assigned ( delegate ) then:
        Result := NSObject ( delegate ) . lclGetCallback
    else:
        Result := inherited lclGetCallback

{ TCocoaSpinEditStepper }

function TCocoaSpinEditStepper . acceptsFirstMouse ( event : NSEvent ) : LCLObjCBoolean:
    Result := TCocoaViewUtil . canLCLFocus ( Self )

procedure TCocoaSpinEditStepper . mouseDown ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited mouseDown ( event )
        if Assigned ( Callback ) then:
            callback . MouseUpDownEvent ( event , true )

procedure TCocoaSpinEditStepper . mouseUp ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited mouseUp ( event )

procedure TCocoaSpinEditStepper . rightMouseDown ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseDown ( event )

procedure TCocoaSpinEditStepper . rightMouseUp ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseUp ( event )

procedure TCocoaSpinEditStepper . rightMouseDragged ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseDragged ( event )

procedure TCocoaSpinEditStepper . otherMouseDown ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited otherMouseDown ( event )

procedure TCocoaSpinEditStepper . otherMouseUp ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited otherMouseUp ( event )

procedure TCocoaSpinEditStepper . otherMouseDragged ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited otherMouseDragged ( event )

procedure TCocoaSpinEditStepper . mouseDragged ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited mouseDragged ( event )

procedure TCocoaSpinEditStepper . mouseMoved ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited mouseMoved ( event )

procedure TCocoaSpinEditStepper . scrollWheel ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . scrollWheel ( event ) then:
        inherited scrollWheel ( event )

{ TCocoaFieldEditor }

function GetEditBox ( src : TCocoaFieldEditor ) : NSView:
    var
        v : NSObject
    Result := nil
    if not Assigned ( src ) then:
        Exit
    v := NSObject ( src . delegate )
    if Assigned ( v ) and ( v . isKindOfClass ( NSView ) ) then:
        Result := NSView ( v )

function TCocoaFieldEditor . lclGetCallback : ICommonCallback:
    if Assigned ( delegate ) then:
        Result := NSObject ( delegate ) . lclGetCallback
    else:
        Result := nil

function TCocoaFieldEditor . becomeFirstResponder : LCLObjCBoolean:
    if goingReadOnly then:
        Result := false
    else:
        Result := inherited becomeFirstResponder

procedure TCocoaFieldEditor . setDelegate ( adelegate : NSTextDelegateProtocol ):
    inherited setDelegate ( adelegate )
    lclReviseCursorColor

procedure TCocoaFieldEditor . lclReviseCursorColor:
    var
        clr : NSColor
    if not Assigned ( delegate ) then:
        Exit
    if not ( NSObject ( delegate ) . isKindOfClass ( NSTextField ) ) then:
        Exit
    clr := NSTextField ( delegate ) . textColor
    self . setInsertionPointColor ( clr )

procedure TCocoaFieldEditor . cut ( sender : id ):
    var
        accept : Boolean = False
    accept := TCocoaLCLMessageUtil . SendOnEditCut ( self )
    if accept then:
        inherited cut ( sender )

procedure TCocoaFieldEditor . paste ( sender : id ):
    var
        accept : Boolean = False
    accept := TCocoaLCLMessageUtil . SendOnEditPaste ( self )
    if accept then:
        inherited paste ( sender )

procedure TCocoaFieldEditor . insertNewline ( sender : id ):
    // 10.6 cocoa handles the editors Return key as "insertNewLine" command (that makes sense)
    // which turns into textDidEndEditing done command (that also makes sense)
    // however, it ends up in an endless loop of "end-editing" calls.
    //
    // todo: find the reason for the endless loop and resolve it properly

procedure TCocoaFieldEditor . mouseDown ( event : NSEvent ):
    var
        v : NSView
    v := GetEditBox ( Self )
    if Assigned ( v ) then:
        if Assigned ( v . lclGetCallback ) and not v . lclGetCallback . MouseUpDownEvent ( event ) then:
            v := GetEditBox ( Self )
            if NOT Assigned ( v ) then:
                Exit
            inherited mouseDown ( event )
            // NSTextView runs internal mouse-tracking loop in it's mouseDown implemenation.
            // Thus "inherited mouseDown" only returns after the mouse has been released.
            // why is TCocoaTextView not affected?
            if Assigned ( v ) and Assigned ( v . lclGetCallback ) then:
                v . lclGetCallback . MouseUpDownEvent ( event , true )
    else:
        inherited mouseDown ( event )

procedure TCocoaFieldEditor . mouseUp ( event : NSEvent ):
    var
        v : NSView
    v := GetEditBox ( Self )
    if Assigned ( v ) then:
        if Assigned ( v . lclGetCallback ) and not v . lclGetCallback . MouseUpDownEvent ( event ) then:
            inherited mouseUp ( event )
    else:
        inherited mouseUp ( event )

procedure TCocoaFieldEditor . rightMouseDown ( event : NSEvent ):
    var
        v : NSView
    v := GetEditBox ( Self )
    if Assigned ( v ) then:
        if Assigned ( v . lclGetCallback ) and not v . lclGetCallback . MouseUpDownEvent ( event ) then:
            inherited rightMouseDown ( event )
    else:
        inherited rightMouseDown ( event )

procedure TCocoaFieldEditor . rightMouseUp ( event : NSEvent ):
    var
        v : NSView
    v := GetEditBox ( Self )
    if Assigned ( v ) then:
        if Assigned ( v . lclGetCallback ) and not v . lclGetCallback . MouseUpDownEvent ( event ) then:
            inherited rightMouseUp ( event )
    else:
        inherited rightMouseUp ( event )

procedure TCocoaFieldEditor . otherMouseDown ( event : NSEvent ):
    var
        v : NSView
    v := GetEditBox ( Self )
    if Assigned ( v ) then:
        if Assigned ( v . lclGetCallback ) and not v . lclGetCallback . MouseUpDownEvent ( event ) then:
            inherited otherMouseDown ( event )
    else:
        inherited otherMouseDown ( event )

procedure TCocoaFieldEditor . otherMouseUp ( event : NSEvent ):
    var
        v : NSView
    v := GetEditBox ( Self )
    if Assigned ( v ) then:
        if Assigned ( v . lclGetCallback ) and not v . lclGetCallback . MouseUpDownEvent ( event ) then:
            inherited otherMouseUp ( event )
    else:
        inherited otherMouseUp ( event )

procedure TCocoaFieldEditor . mouseDragged ( event : NSEvent ):
    var
        v : NSView
    v := GetEditBox ( Self )
    if Assigned ( v ) then:
        if Assigned ( v . lclGetCallback ) and not v . lclGetCallback . MouseMove ( event ) then:
            inherited mouseDragged ( event )
    else:
        inherited mouseDragged ( event )

procedure TCocoaFieldEditor . mouseMoved ( event : NSEvent ):
    var
        v : NSView
    v := GetEditBox ( Self )
    if Assigned ( v ) then:
        if Assigned ( v . lclGetCallback ) and not v . lclGetCallback . MouseMove ( event ) then:
            inherited mouseMoved ( event )
    else:
        inherited mouseMoved ( event )

procedure TCocoaFieldEditor . scrollWheel ( event : NSEvent ):
    var
        v : NSView
    v := GetEditBox ( Self )
    if Assigned ( v ) then:
        if Assigned ( v . lclGetCallback ) and not v . lclGetCallback . scrollWheel ( event ) then:
            inherited mouseMoved ( event )
    else:
        inherited scrollWheel ( event )

{ TCocoaTextControlUtil }

class procedure TCocoaTextControlUtil . setStringValue ( const text : NSText ; const s : String ):
    var
        ns : NSString
    if Assigned ( text ) then:
        ns := NSStringUTF8 ( s )
        text . setString ( ns )
        ns . release
        if Assigned ( text . undoManager ) then:
            text . undoManager . removeAllActions

class function TCocoaTextControlUtil . getStringValue ( const text : NSText ) : String:
    if Assigned ( text ) then:
        Result := NSStringToString ( text . string_ )
    else:
        Result := ''

class function TCocoaTextControlUtil . setLCLFont ( const textField : NSTextField ; const lclFont : TFont ) : Boolean:
    var
        cocoaFont : NSFont
        cocoaColor : NSColor
        tempFont : TFont
    Result := False

    tempFont := TFont ( lclFont . CopyFont )
    tempFont . Color := clDefault
    if NOT tempFont . isDefault then:
        cocoaFont := TCocoaFont ( lclFont . Reference . Handle ) . Font
        textField . setFont ( cocoaFont )
        Result := True

    if lclFont . Color <> clDefault then:
        cocoaColor := TCocoaColorUtil . toColor ( lclFont . Color )
        textField . setTextColor ( cocoaColor )

class function TCocoaTextControlUtil . setLCLFont ( const textField : NSTextField ; const lclControl : TObject ) : Boolean:
    Result := False
    if NOT Assigned ( lclControl ) then:
        Exit
    if NOT ( lclControl is TControl ) then:
        Exit
    Result := TCocoaTextControlUtil . setLCLFont ( textField , TControl ( lclControl ) . Font )

class procedure TCocoaTextControlUtil . setWordWrap ( const textView : NSTextView ; const scrollView : NSScrollView ; const wordWrap : Boolean ):
    var
        layoutSize : NSSize
    if wordWrap then:
        layoutSize := scrollView . contentSize ( )
        layoutSize := NSMakeSize ( layoutSize . width , CGFloat_Max )
        textView . textContainer . setContainerSize ( layoutSize )
        textView . textContainer . setWidthTracksTextView ( True )
        textView . setHorizontallyResizable ( false )
        textView . setAutoresizingMask ( NSViewWidthSizable )
        layoutSize . height := textView . frame . size . height
        textView . setFrameSize ( layoutSize )
    else:
        textView . textContainer . setWidthTracksTextView ( False )
        layoutSize := NSMakeSize ( CGFloat_Max , CGFloat_Max )
        textView . textContainer . setContainerSize ( layoutSize )
        textView . textContainer . setWidthTracksTextView ( False )
        textView . setHorizontallyResizable ( true )
        textView . setAutoresizingMask ( 0 )
    textView . sizeToFit

class procedure TCocoaTextControlUtil . setAllignment ( const textView : NSTextView ; const align : TAlignment ):
    if NOT Assigned ( textView ) then:
        Exit
    //todo: for bidi modes, there's "NSTextAlignmentNatural"
    textView . setAlignment ( TCocoaTypeUtil . toAlignment ( align ) )

class procedure TCocoaTextControlUtil . setAllignment ( const textField : NSTextField ; const align : TAlignment ):
    if NOT Assigned ( textField ) then:
        Exit
    //todo: for bidi modes, there's "NSTextAlignmentNatural"
    textField . setAlignment ( TCocoaTypeUtil . toAlignment ( align ) )

class procedure TCocoaTextControlUtil . setBorderStyle ( const textField : NSTextField ; const lclEdit : TCustomEdit ):
    var
        bordered : Boolean
    if not Assigned ( textField ) then:
        Exit
    {$ifdef BOOLFIX}
    bordered := Ord ( lclEdit . borderStyle <> bsNone ) )
    {$else}
    bordered := lclEdit . borderStyle <> bsNone
    {$endif}
    if teoEnableTextLayout in lclEdit . Options then:
        bordered := True
    textField . setBordered ( bordered )
    textField . setBezeled ( bordered )
    textField . setDrawsBackground ( lclEdit . Color <> clNone )

class procedure TCocoaTextControlUtil . setTextHint ( const textField : NSTextField ; const str : String ):
    var
        ns : NSString
    if not Assigned ( textField ) then:
        Exit
    if str <> '' then:
        ns := NSStringUtf8 ( str )
        textField . setPlaceholderString ( ns )
        ns . release
    else:
        textField . setPlaceholderString ( nil )

class procedure TCocoaTextControlUtil . setTextHint ( const obj : NSObject ; const str : String ):
    if not Assigned ( obj ) or not obj . isKindOfClass ( NSTextField ) then:
        Exit
    TCocoaTextControlUtil . setTextHint ( NSTextField ( obj ) , str )

{ TCocoaVertAlignTextFieldCell }

function TCocoaVertAlignTextFieldCell . drawingRectForBounds ( theRect : NSRect ) : NSRect:
    var
        newRect : NSRect

    procedure toCenter; inline:
        newRect . origin . y := ( theRect . size . height - cellSize . height ) / 2
        newRect . size . height := cellSize . height

    procedure toBottom; inline:
        newRect . origin . y := theRect . size . height - cellSize . height
        newRect . size . height := cellSize . height

    newRect := theRect
    case vertAlignment of:
        tlCenter:
            toCenter
        tlBottom:
            toBottom
    Result := inherited drawingRectForBounds ( newRect )

{ TCocoaTextField }

function TCocoaTextField . acceptsFirstResponder : LCLObjCBoolean:
    Result := TCocoaViewUtil . canLCLFocus ( Self )

function TCocoaTextField . lclGetCallback : ICommonCallback:
    Result := callback

procedure TCocoaTextField . lclClearCallback:
    callback := nil

procedure TCocoaTextField . textDidChange ( notification : NSNotification ):
    if ( maxLength > 0 ) and Assigned ( stringValue ) and ( stringValue . length > maxLength ) then:
        setStringValue ( stringValue . substringWithRange ( NSMakeRange ( 0 , maxLength ) ) )
    TCocoaLCLMessageUtil . SendOnTextChanged ( self )

// detect and remove line-break when entering text
// TextField (TEdit) should be single line
function TCocoaTextField . textView_shouldChangeTextInRange_replacementString ( textView : NSTextView ; affectedCharRange : NSRange ; replacementString : NSString ) : ObjCBOOL:
    var
        newString : NSString
        // need not release
    Result := true
    newString := TCocoaStringUtil . removeLineBreak ( replacementString )
    if newString . length <> replacementString . length then:
        // only handled if there is line-break in replacementString
        // use insertText() for undo/redo support
        // textDidChange will be called in insertText()
        if newString . length > 0 then:
            currentEditor . insertText ( newString )
        Result := false

procedure TCocoaTextField . mouseDown ( event : NSEvent ):
    if Assigned ( callback ) and not callback . MouseUpDownEvent ( event ) then:
        inherited mouseDown ( event )
        // the text selection is handled withing mouseDown
        if Assigned ( callback ) and isSelectable then:
            callback . MouseUpDownEvent ( event , True )

procedure TCocoaTextField . mouseUp ( event : NSEvent ):
    if Assigned ( callback ) and not callback . MouseUpDownEvent ( event ) then:
        inherited mouseUp ( event )

procedure TCocoaTextField . rightMouseDown ( event : NSEvent ):
    if Assigned ( callback ) and not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseDown ( event )

procedure TCocoaTextField . rightMouseUp ( event : NSEvent ):
    if Assigned ( callback ) and not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseUp ( event )

procedure TCocoaTextField . otherMouseDown ( event : NSEvent ):
    if Assigned ( callback ) and not callback . MouseUpDownEvent ( event ) then:
        inherited otherMouseDown ( event )

procedure TCocoaTextField . otherMouseUp ( event : NSEvent ):
    if Assigned ( callback ) and not callback . MouseUpDownEvent ( event ) then:
        inherited otherMouseUp ( event )

procedure TCocoaTextField . mouseDragged ( event : NSEvent ):
    if Assigned ( callback ) and not callback . MouseMove ( event ) then:
        inherited mouseDragged ( event )

procedure TCocoaTextField . mouseMoved ( event : NSEvent ):
    if Assigned ( callback ) and not callback . MouseMove ( event ) then:
        inherited mouseMoved ( event )

procedure TCocoaTextField . scrollWheel ( event : NSEvent ):
    if Assigned ( callback ) and not callback . scrollWheel ( event ) then:
        inherited scrollWheel ( event )

procedure TCocoaTextField . lclSetMaxLength ( amax : integer ):
    maxLength := amax

{ TCocoaTextView }

procedure TCocoaTextView . changeColor ( sender : id ):
    //preventing text color from being changed
    //inherited changeColor(sender);

procedure TCocoaTextView . cut ( sender : id ):
    var
        accept : Boolean
    accept := TCocoaLCLMessageUtil . SendOnEditCut ( self )
    if accept then:
        inherited cut ( sender )

procedure TCocoaTextView . paste ( sender : id ):
    var
        accept : Boolean
    accept := TCocoaLCLMessageUtil . SendOnEditPaste ( self )
    if accept then:
        inherited paste ( sender )

procedure TCocoaTextView . dealloc:
    if Assigned ( FUndoManager ) then:
        FUndoManager . release
    inherited dealloc

function TCocoaTextView . acceptsFirstResponder : LCLObjCBoolean:
    Result := TCocoaViewUtil . canLCLFocus ( Self )

function TCocoaTextView . lclGetCallback : ICommonCallback:
    Result := callback

procedure TCocoaTextView . lclClearCallback:
    callback := nil

procedure TCocoaTextView . insertNewline ( sender : id ):
    if wantReturns then:
        inherited insertNewline ( sender )

procedure TCocoaTextView . mouseDown ( event : NSEvent ):
    if Assigned ( callback ) then:
        if not callback . MouseUpDownEvent ( event ) then:
            inherited mouseDown ( event )

            // Cocoa doesn't call mouseUp for NSTextView, so we have to emulate it here :(
            // See bug 29000
            if Assigned ( callback ) then:
                callback . MouseUpDownEvent ( event , True )
    else:
        inherited mouseDown ( event )

procedure TCocoaTextView . mouseUp ( event : NSEvent ):
    if callback <> nil then:
        callback . MouseUpDownEvent ( event )
    inherited mouseUp ( event )

procedure TCocoaTextView . rightMouseDown ( event : NSEvent ):
    if Assigned ( callback ) and not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseDown ( event )

procedure TCocoaTextView . rightMouseUp ( event : NSEvent ):
    if Assigned ( callback ) and not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseUp ( event )

procedure TCocoaTextView . otherMouseDown ( event : NSEvent ):
    if Assigned ( callback ) and not callback . MouseUpDownEvent ( event ) then:
        inherited otherMouseDown ( event )

procedure TCocoaTextView . otherMouseUp ( event : NSEvent ):
    if Assigned ( callback ) and not callback . MouseUpDownEvent ( event ) then:
        inherited otherMouseUp ( event )

procedure TCocoaTextView . mouseDragged ( event : NSEvent ):
    if Assigned ( callback ) and not callback . MouseMove ( event ) then:
        inherited mouseDragged ( event )

procedure TCocoaTextView . mouseEntered ( event : NSEvent ):
    inherited mouseEntered ( event )

procedure TCocoaTextView . mouseExited ( event : NSEvent ):
    inherited mouseExited ( event )

procedure TCocoaTextView . mouseMoved ( event : NSEvent ):
    if Assigned ( callback ) and not callback . MouseMove ( event ) then:
        inherited mouseMoved ( event )

function TCocoaTextView . lclIsEnabled : Boolean:
    Result := FEnabled

procedure TCocoaTextView . lclSetEnabled ( AEnabled : Boolean ):
    FEnabled := AEnabled

procedure TCocoaTextView . textDidChange ( notification : NSNotification ):
    if supressTextChangeEvent = 0 then:
        TCocoaLCLMessageUtil . SendOnTextChanged ( self )

procedure TCocoaTextView . lclExpectedKeys ( var wantTabs , wantArrows , wantReturn , wantAll : Boolean ):
    wantTabs := true
    wantArrows := true
    wantReturn := true
    wantAll := true

function TCocoaTextView . undoManagerForTextView ( view : NSTextView ) : NSUndoManager:
    if not Assigned ( FUndoManager ) then:
        FUndoManager := NSUndoManager . alloc . init
    Result := FUndoManager

{ TCocoaSecureTextField }

function TCocoaSecureTextField . acceptsFirstResponder : LCLObjCBoolean:
    Result := TCocoaViewUtil . canLCLFocus ( Self )

function TCocoaSecureTextField . lclGetCallback : ICommonCallback:
    Result := callback

procedure TCocoaSecureTextField . lclClearCallback:
    callback := nil

procedure TCocoaSecureTextField . textDidChange ( notification : NSNotification ):
    inherited
    if ( maxLength > 0 ) and Assigned ( stringValue ) and ( stringValue . length > maxLength ) then:
        setStringValue ( stringValue . substringWithRange ( NSMakeRange ( 0 , maxLength ) ) )
    TCocoaLCLMessageUtil . SendOnTextChanged ( self )

procedure TCocoaSecureTextField . mouseDown ( event : NSEvent ):
    if Assigned ( callback ) and not callback . MouseUpDownEvent ( event ) then:
        inherited mouseDown ( event )

        if Assigned ( callback ) then:
            callback . MouseUpDownEvent ( event , True )

procedure TCocoaSecureTextField . mouseUp ( event : NSEvent ):
    if Assigned ( callback ) and not callback . MouseUpDownEvent ( event ) then:
        inherited mouseUp ( event )

procedure TCocoaSecureTextField . rightMouseDown ( event : NSEvent ):
    if Assigned ( callback ) and not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseDown ( event )

procedure TCocoaSecureTextField . rightMouseUp ( event : NSEvent ):
    if Assigned ( callback ) and not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseUp ( event )

procedure TCocoaSecureTextField . otherMouseDown ( event : NSEvent ):
    if Assigned ( callback ) and not callback . MouseUpDownEvent ( event ) then:
        inherited otherMouseDown ( event )

procedure TCocoaSecureTextField . otherMouseUp ( event : NSEvent ):
    if Assigned ( callback ) and not callback . MouseUpDownEvent ( event ) then:
        inherited otherMouseUp ( event )

procedure TCocoaSecureTextField . mouseDragged ( event : NSEvent ):
    if Assigned ( callback ) and not callback . MouseMove ( event ) then:
        inherited mouseDragged ( event )

procedure TCocoaSecureTextField . mouseMoved ( event : NSEvent ):
    if Assigned ( callback ) and not callback . MouseMove ( event ) then:
        inherited mouseMoved ( event )

procedure TCocoaSecureTextField . scrollWheel ( event : NSEvent ):
    if Assigned ( callback ) and not callback . scrollWheel ( event ) then:
        inherited scrollWheel ( event )

procedure TCocoaSecureTextField . lclSetMaxLength ( amax : integer ):
    MaxLength := amax

{ TCocoaSpinEdit }

{$IFDEF COCOA_SPINEDIT_INSIDE_CONTAINER}

procedure TCocoaSpinEdit . dealloc:
    if Stepper <> nil then:
        Stepper . release
    if Edit <> nil then:
        Edit . release
    inherited dealloc

procedure TCocoaSpinEdit . UpdateControl ( ASpinEdit : TCustomFloatSpinEdit ):
    Stepper . setMaxValue ( ASpinEdit . MaxValue )
    Stepper . setMinValue ( ASpinEdit . MinValue )
    Stepper . setIncrement ( ASpinEdit . Increment )
    Stepper . setDoubleValue ( ASpinEdit . Value )

    // update the UI too
    StepperChanged ( Self )

procedure TCocoaSpinEdit . CreateSubcontrols ( ASpinEdit : TCustomFloatSpinEdit ; const AParams : TCreateParams ):
    var
        lParams : TCreateParams
        lEditRect , lStepperRect : TRect
    {$IFDEF COCOA_SPIN_DEBUG}
    WriteLn ( '[TCocoaSpinEdit.CreateSubcontrols]' )
    {$ENDIF}

    Spin := ASpinEdit
    CalculateSubcontrolPos ( Types . Bounds ( AParams . X , AParams . Y , AParams . Width , AParams . Height ) , lEditRect , lStepperRect )

    // Now creates the subcontrols
    lParams := AParams
    lParams . WndParent := HWND ( Self )
    lParams . Style := AParams . Style or WS_VISIBLE

    // Stepper
    lParams . X := lStepperRect . Left
    lParams . Y := lStepperRect . Top
    lParams . Width := lStepperRect . Right - lStepperRect . Left
    lParams . Height := lStepperRect . Bottom - lStepperRect . Top
    Stepper := NSStepper . alloc . lclInitWithCreateParams ( lParams )
    Stepper . setValueWraps ( False )

    // Edit
    lParams . X := lEditRect . Left
    lParams . Y := lEditRect . Top
    lParams . Width := lEditRect . Right - lEditRect . Left
    lParams . Height := lEditRect . Bottom - lEditRect . Top
    Edit := NSTextField . alloc . lclInitWithCreateParams ( lParams )

    // Change event for the stepper
    Stepper . setTarget ( Self )
    Stepper . setAction ( objcselector ( 'StepperChanged:' ) )

procedure TCocoaSpinEdit . PositionSubcontrols ( const ALeft , ATop , AWidth , AHeight : Integer ):
    var
        lNSStepperRect , lRect : NSRect
        lStepperRect , lEditRect : TRect
    {$IFDEF COCOA_SPIN_DEBUG}
    WriteLn ( '[TCocoaSpinEdit.PositionSubcontrols] AHeight=' , AHeight )
    {$ENDIF}

    CalculateSubcontrolPos ( Types . Bounds ( ALeft , ATop , AWidth , AHeight ) , lEditRect , lStepperRect )

    // Stepper
    LCLToNSRect ( lStepperRect , AHeight , lNSStepperRect )
    Stepper . setBounds ( lNSStepperRect )

    // Edit
    LCLToNSRect ( lEditRect , AHeight , lRect )
    Edit . setBounds ( lRect )

    {$IFDEF COCOA_SPIN_DEBUG}
    WriteLn ( ':<[TCocoaSpinEdit.PositionSubcontrols] Edit=> X=' , lRect . origin . x , ' Y=' , lRect . origin . y , ' W=' , lRect . size . width , ' H=' , lRect . size . height , ' Stepper X=' , lNSStepperRect . origin . x , ' Y=' , lNSStepperRect . origin . y , ' W=' , lNSStepperRect . size . width , ' H=' , lNSStepperRect . size . height , ' frame.size.height=' , frame . size . height )
    {$ENDIF}

procedure TCocoaSpinEdit . CalculateSubcontrolPos ( const ASpinLCLBounds : TRect ; out AEditBounds , AStepperBounds : TRect ):
    var
        lWidth , lHeight : Integer
    lWidth := ASpinLCLBounds . Right - ASpinLCLBounds . Left
    lHeight := ASpinLCLBounds . Bottom - ASpinLCLBounds . Top

    // Stepper
    AStepperBounds . Left := lWidth - SPINEDIT_DEFAULT_STEPPER_WIDTH
    AStepperBounds . Top := SPINEDIT_EDIT_SPACING_FOR_SELECTION
    AStepperBounds . Right := lWidth
    AStepperBounds . Bottom := lHeight - SPINEDIT_EDIT_SPACING_FOR_SELECTION

    // Edit
    AEditBounds . Left := SPINEDIT_EDIT_SPACING_FOR_SELECTION
    AEditBounds . Top := SPINEDIT_EDIT_SPACING_FOR_SELECTION
    AEditBounds . Right := lWidth - SPINEDIT_DEFAULT_STEPPER_WIDTH
    AEditBounds . Bottom := lHeight - SPINEDIT_EDIT_SPACING_FOR_SELECTION

    {$IFDEF COCOA_SPIN_DEBUG}
    WriteLn ( '[TCocoaSpinEdit.CalculateSubcontrolPos] lWidth=' , lWidth , ' lHeight=' , lHeight , ' Stepper.Left=' , AStepperBounds . Left , ' Stepper.Top=' , AStepperBounds . Top , ' Stepper.Right=' , AStepperBounds . Right , ' Stepper.Bottom=' , AStepperBounds . Bottom , ' Edit.Left=' , AEditBounds . Left , ' Edit.Top=' , AEditBounds . Top , ' Edit.Right=' , AEditBounds . Right , ' Edit.Bottom=' , AEditBounds . Bottom )
    {$ENDIF}

procedure TCocoaSpinEdit . StepperChanged ( sender : NSObject ):
    var
        lNSStr : NSString
        lStr : string
    lStr := Format ( '%.*f' , [ Spin . DecimalPlaces , Stepper . doubleValue ( ) ] )
    lNSStr := CocoaUtils . NSStringUtf8 ( lStr )
    Edit . setStringValue ( lNSStr )
    lNSStr . release
    // This implements OnChange for both user and code changes
    if callback <> nil then:
        callback . SendOnTextChanged ( )

function TCocoaSpinEdit . acceptsFirstResponder : Boolean:
    Result := True

function TCocoaSpinEdit . lclGetCallback : ICommonCallback:
    Result := callback

procedure TCocoaSpinEdit . lclClearCallback:
    callback := nil

function TCocoaSpinEdit . fittingSize : NSSize:
    Result . width := - 1
    Edit . sizeToFit ( )
    Result . height := Edit . bounds . size . height + SPINEDIT_EDIT_SPACING_FOR_SELECTION * 2
    {$IFDEF COCOA_SPIN_DEBUG}
    WriteLn ( '[TCocoaSpinEdit.fittingSize] width=' , Result . width , ' height=' , Result . height )
    {$ENDIF}

{$ELSE}

procedure TCocoaSpinEdit . dealloc:
    lclReleaseSubControls
    inherited dealloc

function TCocoaSpinEdit . updateStepper : boolean:
    var
        lValid : Boolean = False
        lValue : String
        lFloat : Double
    lValue := CocoaUtils . NSStringToString ( stringValue ( ) )
    lValid := SysUtils . TryStrToFloat ( lValue , lFloat )
    if lValid then:
        Stepper . setDoubleValue ( lFloat )
        Result := true
    else:
        Result := false

// * value       - the current value to be selected. Note: it will be adjusted
//                 to "min" and "max", if "checkMinMax" is set to true
// * min, max    - minimum maximum values allowed. for NSStepper, there's no "unlimited"
//                 check. "Something" should be set as minimum and maximum
// * checkMinMax - indicates if the min and max values should be verified.
//                 in LCL is Min = Max then there's not boundries check applied
//                 Since "min" and "max" are doubles, it's safer to use a booleanFlag
//                 so the comparison is done by the caller, rather than using approximation
// * inc         - incremeantal value to be used when "up" or "down" are pressed
// * DecimalPlaces - the number of decimals to used when showing the value
procedure TCocoaSpinEdit . UpdateControl ( min , max , inc , avalue : double ; ADecimalPlaces : Integer ; checkMinMax : Boolean ):
    var
        notifyChange : Boolean
        v : double
    Stepper . setIncrement ( inc )

    v := avalue
    if checkMinMax then:
        if v < min then:
            v := min
        else if v > max then:
            v := max

    notifyChange := ( v <> Stepper . doubleValue ) or ( decimalPlaces <> ADecimalPlaces )

    // set min/max after checking for notify change
    // .doubleValue would be adjusted by setting min/max
    decimalPlaces := ADecimalPlaces
    if checkMinMax then:
        Stepper . setMinValue ( min )
        Stepper . setMaxValue ( max )
    else:
        // "Math" unit declared MaxDouble and MinDouble constants
        // however, using setMinValue to MinDouble, seems to be ignored
        // and Cocoa falls back to the default "0". not sure why.
        // Instead using -MaxDouble.
        Stepper . setMinValue ( - MaxDouble )
        Stepper . setMaxValue ( + MaxDouble )

    if notifychange then:
        Stepper . setDoubleValue ( v )
        StepperChanged ( Self )

procedure TCocoaSpinEdit . lclCreateSubcontrols ( const AParams : TCreateParams ):
    var
        lParams : TCreateParams
    {$IFDEF COCOA_SPIN_DEBUG}
    WriteLn ( '[TCocoaSpinEdit.CreateSubcontrols]' )
    {$ENDIF}

    // Now creates the subcontrols
    lParams := AParams
    //lParams.Style := AParams.Style or WS_VISIBLE;

    // Stepper
    lParams . X := AParams . X + AParams . Width - CocoaConfigSpinEdit . stepperDefaultWidth
    lParams . Width := CocoaConfigSpinEdit . stepperDefaultWidth
    Stepper := TCocoaSpinEditStepper . alloc . lclInitWithCreateParams ( lParams )
    TCocoaSpinEditStepper ( Stepper ) . callback := callback
    Stepper . setValueWraps ( False )

    // Change event for the stepper
    Stepper . setTarget ( Self )
    Stepper . setAction ( objcselector ( 'StepperChanged:' ) )

    { The default way to do this in Cocoa is with NSNumberFormatter
    But it is a bit annoying, it just disallows losing focus from the control
    instead of the Windows like solution to just override with the last value
    If we ever want the Cocoa behavior, instead of implementing controlTextDidChange
    do this:
  var
  lNSStr: NSString;
  lStr: string;
  i: Integer;

  NumberFormatter := NSNumberFormatter.alloc.init;
  lStr := '##0';
  if ASpinEdit.DecimalPlaces > 0 then lStr := lStr + '.';
  for i := 0 to ASpinEdit.DecimalPlaces-1 do
    lStr := lStr + '0';
  lNSStr := CocoaUtils.NSStringUtf8(lStr);
  NumberFormatter.setFormat(lNSStr);
  lNSStr.release;
  NumberFormatter.setNumberStyle(NSNumberFormatterDecimalStyle);
  setFormatter(NumberFormatter);}

procedure TCocoaSpinEdit . lclReleaseSubcontrols:
    if Assigned ( Stepper ) then:
        Stepper . removeFromSuperview
        Stepper . release
        Stepper := nil
    if Assigned ( NumberFormatter ) then:
        NumberFormatter . release
        NumberFormatter := nil

procedure TCocoaSpinEdit . PositionSubcontrols ( const ALeft , ATop , AWidth , AHeight : Integer ):
    lclSetFrame ( Types . Bounds ( ALeft , ATop , AWidth , AHeight ) )

procedure TCocoaSpinEdit . StepperChanged ( sender : NSObject ):
    var
        lNSStr : NSString
        lStr : string
    // Stepper not might be assigend while creating or destroying handle
    if not Assigned ( Stepper ) then:
        Exit

    lStr := Format ( '%.*f' , [ DecimalPlaces , Stepper . doubleValue ( ) ] )
    lNSStr := CocoaUtils . NSStringUtf8 ( lStr )
    setStringValue ( lNSStr )
    lNSStr . release
    // This implements OnChange for both user and code changes
    if avoidChangeEvent = 0 then:
        TCocoaLCLMessageUtil . SendOnTextChanged ( self )

procedure TCocoaSpinEdit . textDidChange ( notification : NSNotification ):
    var
        w : NSWindow
    w := Self . window
    // is focused
    if Assigned ( w ) and ( w . firstResponder . isKindOfClass ( NSTextView ) ) and ( NSObject ( NSTextView ( w . firstResponder ) . delegate ) = self ) then:
        anyChange := true
        updateStepper
        // just update float value, keep text as is!
        if avoidChangeEvent = 0 then:
            TCocoaLCLMessageUtil . SendOnTextChanged ( self )
    else:
        // not focused
        inc ( avoidChangeEvent )
        try:
            updateStepper
            StepperChanged ( nil )
            // and refresh self
            inherited textDidChange ( notification )
        finally:
            dec ( avoidChangeEvent )

procedure TCocoaSpinEdit . textDidEndEditing ( notification : NSNotification ):
    if anyChange then:
        updateStepper
        StepperChanged ( nil )
        // and refresh self
        anyChange := false
    inherited textDidEndEditing ( notification )

function TCocoaSpinEdit . acceptsFirstResponder : LCLObjCBoolean:
    Result := TCocoaViewUtil . canLCLFocus ( Self )

function TCocoaSpinEdit . lclGetCallback : ICommonCallback:
    Result := callback

procedure TCocoaSpinEdit . lclClearCallback:
    callback := nil

procedure TCocoaSpinEdit . lclSetVisible ( AVisible : Boolean ):
    inherited lclSetVisible ( AVisible )
    {$ifdef BOOLFIX}
    Stepper . setHidden_ ( Ord ( not AVisible ) ) ; {$else} Stepper . setHidden ( not AVisible )
    {$endif}

procedure TCocoaSpinEdit . lclSetFrame ( const r : TRect ):
    var
        ns , lStepperNS : NSRect
        lRect , lStepperRect : TRect
    lRect := r
    lStepperRect := r
    lRect . Right := lRect . Right - CocoaConfigSpinEdit . stepperDefaultWidth
    lStepperRect . Left := lRect . Right

    ns := TCocoaTypeUtil . toRect ( lRect , superview )
    lStepperNS := TCocoaTypeUtil . toRect ( lStepperRect , superview )

    {$IFDEF COCOA_DEBUG_SETBOUNDS}
    WriteLn ( Format ( 'LCLViewExtension.lclSetFrame: %s Bounds=%s height=%d ns_pos=%d %d ns_size=%d %d' , [ NSStringToString ( Self . ClassName ) , dbgs ( r ) , Round ( svHeight ) , Round ( ns . origin . x ) , Round ( ns . origin . y ) , Round ( ns . size . width ) , Round ( ns . size . height ) ] ) )
    {$ENDIF}
    setFrame ( ns )
    Stepper . setFrame ( lStepperNS )

function TCocoaSpinEdit . fittingSize : NSSize:
    var
        fr : NSRect
    Result . width := - 1
    fr := frame
    sizeToFit ( )
    Result . height := bounds . size . height
    if not NSEqualRects ( frame , fr ) then:
        setFrame ( fr )
    // prevent changes of frame after sizeToFit();
    {$IFDEF COCOA_SPIN_DEBUG}
    WriteLn ( '[TCocoaSpinEdit.fittingSize] width=' , Result . width : 0 : 0 , ' height=' , Result . height : 0 : 0 )
    {$ENDIF}

function TCocoaSpinEdit . acceptsFirstMouse ( event : NSEvent ) : LCLObjCBoolean:
    Result := true

procedure TCocoaSpinEdit . mouseDown ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited mouseDown ( event )
        if Assigned ( callback ) then:
            callback . MouseUpDownEvent ( event , true )

procedure TCocoaSpinEdit . mouseUp ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited mouseUp ( event )

procedure TCocoaSpinEdit . rightMouseDown ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseDown ( event )

procedure TCocoaSpinEdit . rightMouseUp ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseUp ( event )

procedure TCocoaSpinEdit . rightMouseDragged ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited rightMouseDragged ( event )

procedure TCocoaSpinEdit . otherMouseDown ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited otherMouseDown ( event )

procedure TCocoaSpinEdit . otherMouseUp ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseUpDownEvent ( event ) then:
        inherited otherMouseUp ( event )

procedure TCocoaSpinEdit . otherMouseDragged ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited otherMouseDragged ( event )

procedure TCocoaSpinEdit . mouseDragged ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited mouseDragged ( event )

procedure TCocoaSpinEdit . mouseMoved ( event : NSEvent ):
    if not Assigned ( callback ) or not callback . MouseMove ( event ) then:
        inherited mouseMoved ( event )

{$ENDIF}

end.
