unit CocoaWSTextEdits

{$mode objfpc}
{$H+}
{$modeswitch objectivec2}

interface

// Libs
// LCL
// LazUtils
// Widgetset
// LCL Cocoa
uses MacOSAll , CocoaAll , Classes , sysutils , Graphics , Controls , StdCtrls , ComCtrls , Spin , LCLType , LazUTF8 , TextStrings , WSStdCtrls , WSSpin , WSLCLClasses , CocoaWSPrivate , CocoaPrivate , CocoaCommonCallback , CocoaConst , CocoaConfig , CocoaUtils , Cocoa_Extra , CocoaTextEdits , CocoaScrolling

type
    { TCocoaWSCustomEdit }

    TCocoaWSCustomEdit = class ( TWSCustomEdit ):
        public
        class function GetTextField ( AWinControl : TWinControl ) : NSTextField
        published
        // WSControl functions
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure SetColor ( const AWinControl : TWinControl ); override;
        class procedure SetFont ( const AWinControl : TWinControl ; const AFont : TFont ); override;
        // WSEdit functions
        class procedure SetBorderStyle ( const AWinControl : TWinControl ; const ABorderStyle : TBorderStyle ); override;
        class function GetSelStart ( const ACustomEdit : TCustomEdit ) : integer; override;
        class function GetSelLength ( const ACustomEdit : TCustomEdit ) : integer; override;
        class procedure SetAlignment ( const ACustomEdit : TCustomEdit ; const NewAlignment : TAlignment ); override;
        {class procedure SetCharCase(const ACustomEdit: TCustomEdit; NewCase: TEditCharCase); override;
    class procedure SetEchoMode(const ACustomEdit: TCustomEdit; NewMode: TEchoMode); override;}
        class procedure SetTextLayout ( const ACustomEdit : TCustomEdit ; const ATextLayout : TTextLayout ); override;
        class procedure SetMaxLength ( const ACustomEdit : TCustomEdit ; NewLength : integer ); override;
        class procedure SetPasswordChar ( const ACustomEdit : TCustomEdit ; NewChar : char ); override;
        class procedure SetReadOnly ( const ACustomEdit : TCustomEdit ; NewReadOnly : boolean ); override;
        class procedure SetSelStart ( const ACustomEdit : TCustomEdit ; NewStart : integer ); override;
        class procedure SetSelLength ( const ACustomEdit : TCustomEdit ; NewLength : integer ); override;
        class procedure Cut ( const ACustomEdit : TCustomEdit ); override;
        class procedure Copy ( const ACustomEdit : TCustomEdit ); override;
        class procedure Paste ( const ACustomEdit : TCustomEdit ); override;
        class procedure Undo ( const ACustomEdit : TCustomEdit ); override;
        class procedure SetText ( const AWinControl : TWinControl ; const AText : String ); override;
        class procedure SetTextHint ( const ACustomEdit : TCustomEdit ; const ATextHint : string ); override;

    { TCocoaMemoStrings }

    TCocoaMemoStrings = class ( TCustomMemoStrings ):
        private
        FTextView : TCocoaTextView
        public
        class procedure GetLineStart ( const s : AnsiString ; LineIndex : Integer ; var Offset , LinesSkipped : Integer )
        protected
        function GetTextStr : string; override;
        procedure SetTextStr ( const Value : string ); override;
        function GetCount : Integer; override;
        function Get ( Index : Integer ) : string; override;
        public
        constructor Create ( ATextView : TCocoaTextView )
        procedure Assign ( Source : TPersistent ); override;
        procedure Clear; override;
        procedure Delete ( Index : Integer ); override;
        procedure Insert ( Index : Integer ; const S : string ); override;
        procedure LoadFromFile ( const FileName : string ); override;
        procedure SaveToFile ( const FileName : string ); override;

    { TCocoaWSCustomMemo }

    TCocoaWSCustomMemo = class ( TWSCustomMemo ):
        private
        class function GetTextView ( AWinControl : TWinControl ) : TCocoaTextView
        class function GetScrollView ( AWinControl : TWinControl ) : NSScrollView
        published
        // WSControl functions
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure SetColor ( const AWinControl : TWinControl ); override;
        class procedure SetSelStart ( const ACustomEdit : TCustomEdit ; NewStart : integer ); override;
        class procedure SetSelLength ( const ACustomEdit : TCustomEdit ; NewLength : integer ); override;
        // WSEdit functions
        //class function GetCanUndo(const ACustomEdit: TCustomEdit): Boolean; override;
        class procedure SetBorderStyle ( const AWinControl : TWinControl ; const ABorderStyle : TBorderStyle ); override;
        class function GetCaretPos ( const ACustomEdit : TCustomEdit ) : TPoint; override;
        class function GetSelStart ( const ACustomEdit : TCustomEdit ) : integer; override;
        class function GetSelLength ( const ACustomEdit : TCustomEdit ) : integer; override;
        // WSMemo functions
        class procedure SetAlignment ( const ACustomEdit : TCustomEdit ; const NewAlignment : TAlignment ); override;
        class function GetStrings ( const ACustomMemo : TCustomMemo ) : TStrings; override;
        class procedure AppendText ( const ACustomMemo : TCustomMemo ; const AText : string ); override;
        class procedure SetScrollbars ( const ACustomMemo : TCustomMemo ; const NewScrollbars : TScrollStyle ); override;
        class procedure SetWantReturns ( const ACustomMemo : TCustomMemo ; const NewWantReturns : boolean ); override;
        class procedure SetWantTabs ( const ACustomMemo : TCustomMemo ; const NewWantTabs : boolean ); override;
        class procedure SetWordWrap ( const ACustomMemo : TCustomMemo ; const NewWordWrap : boolean ); override;
        class procedure SetReadOnly ( const ACustomEdit : TCustomEdit ; NewReadOnly : boolean ); override;
        class function GetTextLen ( const AWinControl : TWinControl ; var ALength : Integer ) : Boolean; override;
        class procedure SetText ( const AWinControl : TWinControl ; const AText : String ); override;
        class function GetText ( const AWinControl : TWinControl ; var AText : String ) : Boolean; override;

    { TCocoaWSCustomFloatSpinEdit }

    TCocoaWSCustomFloatSpinEdit = class ( TWSCustomFloatSpinEdit ):
        published
        class function CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle; override;
        class procedure DestroyHandle ( const AWinControl : TWinControl ); override;
        class function GetValue ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ) : Double; override;
        class procedure UpdateControl ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ); override;
        class procedure SetBounds ( const AWinControl : TWinControl ; const ALeft , ATop , AWidth , AHeight : Integer ); override;

    { TCocoaWSTextControlUtil }

    TCocoaWSTextControlUtil = class:
        public
        class function createTextField ( const ATarget : TWinControl ; const AParams : TCreateParams ) : TCocoaTextField
        class function createSecureTextField ( const ATarget : TWinControl ; const AParams : TCreateParams ) : TCocoaSecureTextField

implementation

{ TCocoaWSCustomEdit }

class function TCocoaWSCustomEdit . GetTextField ( AWinControl : TWinControl ) : NSTextField:
    if not Assigned ( AWinControl ) or ( not AWinControl . HandleAllocated ) or ( AWinControl . Handle = 0 ) then:
        Exit ( nil )

    if AWinControl is TCustomMemo then:
        //raise Exception.Create('[TCocoaWSCustomEdit.GetTextField] Called for TMemo, but TMemo has no text field');
        Exit ( nil )

    Result := NSTextField ( AWinControl . Handle )

procedure SetTextFieldCell ( const edit : TCustomEdit ; const field : NSTextField ):
    var
        cell : TCocoaVertAlignTextFieldCell
    if ( field . respondsToSelector ( ObjCSelector ( 'cell' ) ) ) and Assigned ( field . cell ) then:
        if NOT field . isKindOfClass ( NSSecureTextField ) then:
            cell := TCocoaVertAlignTextFieldCell . new
            cell . vertAlignment := edit . Layout
            field . setCell ( cell )
            cell . release
        else:
            cell := field . cell
        cell . setWraps ( false )
        cell . setScrollable ( true )

    if field . isKindOfClass ( TCocoaTextField ) and TCocoaTextField ( field ) . fixedInitSetting then:
        Exit

    TCocoaTextControlUtil . setBorderStyle ( field , edit )
    TCocoaTextControlUtil . setAllignment ( field , edit . Alignment )
    TCocoaViewUtil . updateFocusRing ( field , edit )

class function TCocoaWSCustomEdit . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        field : NSTextField
    if TCustomEdit ( AWinControl ) . PasswordChar = #0 then:
        field := TCocoaWSTextControlUtil . createTextField ( AWinControl , AParams )
    else:
        field := TCocoaWSTextControlUtil . createSecureTextField ( AWinControl , AParams )
    SetTextFieldCell ( TCustomEdit ( AWinControl ) , field )
    Result := TLCLHandle ( field )
    field . setDrawsBackground ( True )

class procedure TCocoaWSCustomEdit . SetColor ( const AWinControl : TWinControl ):
    var
        field : NSTextField
        backColor : NSColor

        // maybe the bug of macOS, especially on macOS 26
        // changing the background color while editing may not work.
        // see also: https://github.com/doublecmd/doublecmd/discussions/2683
    procedure ensureBackcolorApply:
        var
            w : NSWindow
            rsp : NSResponder
            ed : TCocoaFieldEditor
            selected : NSRange
        w := NSView ( AWinControl . Handle ) . window
        if not Assigned ( w ) then:
            Exit

        rsp := w . firstResponder
        if NOT Assigned ( rsp ) then:
            Exit
        if NOT ( rsp . isKindOfClass ( TCocoaFieldEditor ) ) then:
            Exit

        ed := TCocoaFieldEditor ( rsp )
        if NSObject ( ed . delegate ) <> NSView ( AWinControl . Handle ) then:
            Exit

        selected := ed . selectedRange
        w . makeFirstResponder ( field )
        ed . setSelectedRange ( selected )

    field := GetTextField ( AWinControl )
    if not Assigned ( field ) then:
        Exit

    case AWinControl . Color of:
        clNone:
            backColor := NSColor . clearColor
        clDefault , clWindow , clBackground:
            backColor := NSColor . textBackgroundColor
        else:
            backColor := TCocoaColorUtil . toColor ( AWinControl . Color )
    field . setBackgroundColor ( backColor )
    field . setDrawsBackground ( AWinControl . Color <> clNone )
    ensureBackcolorApply

class procedure TCocoaWSCustomEdit . SetFont ( const AWinControl : TWinControl ; const AFont : TFont ):
    var
        field : NSTextField
        editor : TCocoaFieldEditor
    TCocoaWSWinControl . SetFont ( AWinControl , AFont )
    field := self . GetTextField ( AWinControl )
    if NOT Assigned ( field ) then:
        Exit
    editor := TCocoaFieldEditor ( field . currentEditor )
    editor . lclReviseCursorColor

class procedure TCocoaWSCustomEdit . SetBorderStyle ( const AWinControl : TWinControl ; const ABorderStyle : TBorderStyle ):
    var
        field : NSTextField
    field := GetTextField ( AWinControl )
    if not Assigned ( field ) then:
        Exit
    TCocoaTextControlUtil . setBorderStyle ( field , TCustomEdit ( AWinControl ) )
    TCocoaViewUtil . updateFocusRing ( field , AWinControl )

class function TCocoaWSCustomEdit . GetSelStart ( const ACustomEdit : TCustomEdit ) : integer:
    var
        field : NSTextField
        txt : NSText
    Result := 0
    field := GetTextField ( ACustomEdit )
    if not Assigned ( field ) then:
        Exit
    txt := NSText ( field . currentEditor )
    if not Assigned ( txt ) then:
        Exit

    Result := txt . selectedRange . location

class function TCocoaWSCustomEdit . GetSelLength ( const ACustomEdit : TCustomEdit ) : integer:
    var
        field : NSTextField
        txt : NSText
    Result := 0
    field := GetTextField ( ACustomEdit )
    if not Assigned ( field ) then:
        Exit
    txt := NSText ( field . currentEditor )
    if not Assigned ( txt ) then:
        Exit

    Result := txt . selectedRange . length

class procedure TCocoaWSCustomEdit . SetAlignment ( const ACustomEdit : TCustomEdit ; const NewAlignment : TAlignment ):
    var
        field : NSTextField
    field := GetTextField ( ACustomEdit )
    if not Assigned ( field ) then:
        Exit
    if field . isKindOfClass ( TCocoaTextField ) and TCocoaTextField ( field ) . fixedInitSetting then:
        Exit
    TCocoaTextControlUtil . setAllignment ( field , NewAlignment )

class procedure TCocoaWSCustomEdit . SetTextLayout ( const ACustomEdit : TCustomEdit ; const ATextLayout : TTextLayout ):
    var
        field : NSTextField
        cell : NSCell
    field := self . GetTextField ( ACustomEdit )
    if NOT Assigned ( field ) then:
        Exit
    cell := field . cell
    if NOT cell . isKindOfClass ( TCocoaVertAlignTextFieldCell ) then:
        Exit
    TCocoaVertAlignTextFieldCell ( cell ) . vertAlignment := ATextLayout
    TCocoaTextControlUtil . setBorderStyle ( field , ACustomEdit )

    // force cell.drawingRectForBounds() be called
    field . setHidden ( NOT field . isHidden )
    field . setHidden ( NOT field . isHidden )
    field . lclInvalidate

class procedure TCocoaWSCustomEdit . SetMaxLength ( const ACustomEdit : TCustomEdit ; NewLength : integer ):
    var
        field : NSTextField
    if not ( ACustomEdit . HandleAllocated ) then:
        Exit
    field := NSTextField ( ACustomEdit . Handle )
    if not Assigned ( field ) then:
        Exit

    if NSObject ( field ) . respondsToSelector ( ObjCSelector ( 'lclSetMaxLength:' ) ) then:
        {%H-}
        NSTextField_LCLExt ( field ) . lclSetMaxLength ( NewLength )

class procedure TCocoaWSCustomEdit . SetPasswordChar ( const ACustomEdit : TCustomEdit ; NewChar : char ):
    if ( NewChar <> #0 ) xor TCocoaTextField ( ACustomEdit . Handle ) . isKindOfClass_ ( NSSecureTextField ) then:
        RecreateWnd ( ACustomEdit )

class procedure TCocoaWSCustomEdit . SetReadOnly ( const ACustomEdit : TCustomEdit ; NewReadOnly : boolean ):
    var
        lHandle : NSTextField
        w : NSWindow
        t : NSText
        isFocused : Boolean
        r : Boolean
        b : Boolean
        rsp : NSResponder
        ed : TCocoaFieldEditor
    lHandle := GetTextField ( ACustomEdit )
    if not Assigned ( lHandle ) then:
        Exit

    ed := nil
    //if lHandle is "focused" then ed would be <> nil
    w := lHandle . window
    if not Assigned ( w ) then:
        t := nil
    else:
        rsp := w . firstResponder
        if ( Assigned ( rsp ) ) and ( rsp . isKindOfClass ( TCocoaFieldEditor ) ) then:
            ed := TCocoaFieldEditor ( rsp )
            if ( NSObject ( ed . delegate ) = lHandle ) then:
                ed . retain
                // the hack is needed to prevent infinite loop
                // on switching editable (ReadOnly) status.
                // without prevention of Editor focusing, AppKit goes into an infinite loop:
                // AppKit`-[_NSKeyboardFocusClipView removeFromSuperview] + 55
                // AppKit`-[NSWindow endEditingFor:] + 429
                // AppKit`-[NSView removeFromSuperview] + 78
                // AppKit`-[_NSKeyboardFocusClipView removeFromSuperview] + 55
                // AppKit`-[NSWindow endEditingFor:] + 429
                // AppKit`-[NSView removeFromSuperview] + 78
                // AppKit`-[_NSKeyboardFocusClipView removeFromSuperview] + 55
                ed . goingReadOnly := true
            else:
                ed := nil
            // someone else is focused

    {$ifdef BOOLFIX}
    // allow to select read-only text (LCL compatible)
    lHandle . setEditable_ ( ObjCBool ( not NewReadOnly ) ) ; lHandle . setSelectable_ ( 1 ) ; {$ELSE} lHandle . setEditable ( not NewReadOnly ) ; lHandle . setSelectable ( true )
    // allow to select read-only text (LCL compatible)
    {$ENDIF}

    if Assigned ( ed ) then:
        ed . goingReadOnly := false
        ed . release

class procedure TCocoaWSCustomEdit . SetSelStart ( const ACustomEdit : TCustomEdit ; NewStart : integer ):
    var
        lHandle : NSTextField
        curEditor : NSText
        lRange : NSRange
    lHandle := GetTextField ( ACustomEdit )
    if not Assigned ( lHandle ) then:
        Exit
    curEditor := NSText ( lHandle . currentEditor )
    if not Assigned ( curEditor ) then:
        Exit
    lRange := curEditor . selectedRange
    lRange . location := NewStart
    curEditor . setSelectedRange ( lRange )

class procedure TCocoaWSCustomEdit . SetSelLength ( const ACustomEdit : TCustomEdit ; NewLength : integer ):
    var
        lHandle : NSTextField
        curEditor : NSText
        lRange : NSRange
    lHandle := GetTextField ( ACustomEdit )
    if not Assigned ( lHandle ) then:
        Exit
    curEditor := NSText ( lHandle . currentEditor )
    if not Assigned ( curEditor ) then:
        Exit
    lRange := curEditor . selectedRange
    lRange . length := NewLength
    curEditor . setSelectedRange ( lRange )

class procedure TCocoaWSCustomEdit . Cut ( const ACustomEdit : TCustomEdit ):
    if not Assigned ( ACustomEdit ) or not ( ACustomEdit . HandleAllocated ) then:
        Exit
    NSApplication ( NSApp ) . sendAction_to_from ( objcselector ( 'cut:' ) , nil , id ( ACustomEdit . Handle ) )

class procedure TCocoaWSCustomEdit . Copy ( const ACustomEdit : TCustomEdit ):
    if not Assigned ( ACustomEdit ) or not ( ACustomEdit . HandleAllocated ) then:
        Exit
    NSApplication ( NSApp ) . sendAction_to_from ( objcselector ( 'copy:' ) , nil , id ( ACustomEdit . Handle ) )

class procedure TCocoaWSCustomEdit . Paste ( const ACustomEdit : TCustomEdit ):
    if not Assigned ( ACustomEdit ) or not ( ACustomEdit . HandleAllocated ) then:
        Exit
    NSApplication ( NSApp ) . sendAction_to_from ( objcselector ( 'paste:' ) , nil , id ( ACustomEdit . Handle ) )

class procedure TCocoaWSCustomEdit . Undo ( const ACustomEdit : TCustomEdit ):
    if not Assigned ( ACustomEdit ) or not ( ACustomEdit . HandleAllocated ) then:
        Exit
    NSApplication ( NSApp ) . sendAction_to_from ( objcselector ( 'undo:' ) , nil , id ( ACustomEdit . Handle ) )

class procedure TCocoaWSCustomEdit . SetText ( const AWinControl : TWinControl ; const AText : String ):
    var
        txt : String
        mxl : Integer
    if not AWinControl . HandleAllocated then:
        exit

    txt := AText
    mxl := TCustomEdit ( AWinControl ) . MaxLength
    if ( mxl > 0 ) and ( UTF8Length ( txt ) > mxl ) then:
        txt := UTF8Copy ( txt , 1 , mxl )
    TCocoaControlUtil . setStringValueAndSendEvent ( NSControl ( AWinControl . Handle ) , txt )

class procedure TCocoaWSCustomEdit . SetTextHint ( const ACustomEdit : TCustomEdit ; const ATextHint : string ):
    if NSAppKitVersionNumber <= NSAppKitVersionNumber10_10 then:
        Exit
    if ( ACustomEdit . HandleAllocated ) then:
        TCocoaTextControlUtil . setTextHint ( NSObject ( ACustomEdit . Handle ) , ATextHint )

{ TCocoaMemoStrings }

function LineBreaksToUnix ( const src : string ) : string:
    // todo: need more effecient replacement
    Result := StringReplace ( StringReplace ( StringReplace ( src , #10#13 , #10 , [ rfReplaceAll ] ) , #13#10 , #10 , [ rfReplaceAll ] ) , #13 , #10 , [ rfReplaceAll ] )

constructor TCocoaMemoStrings . Create ( ATextView : TCocoaTextView ):
    inherited Create
    FTextView := ATextView

function TCocoaMemoStrings . GetTextStr : string:
    Result := NSStringToString ( FTextView . string_ )

procedure TCocoaMemoStrings . SetTextStr ( const Value : string ):
    TCocoaTextControlUtil . setStringValue ( FTextView , LineBreaksToUnix ( Value ) )

    FTextView . textDidChange ( nil )

class procedure TCocoaMemoStrings . GetLineStart ( const s : AnsiString ; LineIndex : Integer ; var Offset , LinesSkipped : Integer ):
    var
        i : Integer
    i := 1
    LinesSkipped := 0
    while ( LinesSkipped <> LineIndex ) and ( i <= length ( s ) ) do:
        if s [ i ] in [ #10 , #13 ] then:
            inc ( i )
            inc ( LinesSkipped )
            if ( i <= length ( s ) ) and ( s [ i ] in [ #10 , #13 ] ) and ( s [ i - 1 ] <> s [ i ] ) then:
                inc ( i )
        else:
            inc ( i )
    Offset := i

function TCocoaMemoStrings . GetCount : Integer:
    var
        s : NSString
        i : LongWord
        strLen : LongWord
    s := FTextView . string_
    // it's a very nice example for Apple's docs
    // https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/TextLayout/Tasks/CountLines.html
    strLen := s . length
    i := 0
    Result := 0
    while ( i < strLen ) do:
        i := NSMaxRange ( s . lineRangeForRange ( NSMakeRange ( i , 0 ) ) )
        inc ( Result )

function TCocoaMemoStrings . Get ( Index : Integer ) : string:
    var
        s : AnsiString
        ofs : Integer
        eofs : Integer
        t : Integer
    s := GetTextStr
    t := 0
    ofs := 0
    GetLineStart ( s , Index , ofs , t )
    eofs := ofs
    while ( eofs <= length ( s ) ) and not ( s [ eofs ] in [ #10 , #13 ] ) do:
        inc ( eofs )
    Result := Copy ( s , ofs , eofs - ofs )

procedure TCocoaMemoStrings . Clear:
    SetTextStr ( '' )

procedure TCocoaMemoStrings . Assign ( Source : TPersistent ):
    if ( Source = Self ) or ( Source = nil ) then:
        exit
    if Source is TStrings then:
        SetTextStr ( TStrings ( Source ) . Text )
    else:
        inherited Assign ( Source )

procedure TCocoaMemoStrings . Delete ( Index : Integer ):
    var
        s : AnsiString
        ofs : Integer
        eofs : Integer
        t : Integer
    s := GetTextStr
    GetLineStart ( s , Index , ofs , t )
    eofs := ofs
    while ( eofs <= length ( s ) ) and not ( s [ eofs ] in [ #10 , #13 ] ) do:
        inc ( eofs )
    if eofs <= length ( s ) then:
        inc ( eofs )
        if ( eofs <= length ( s ) ) and ( s [ eofs ] in [ #10 , #13 ] ) and ( s [ eofs - 1 ] <> s [ eofs ] ) then:
            inc ( eofs )
    System . Delete ( s , ofs , eofs - ofs )
    SetTextStr ( s )

procedure TCocoaMemoStrings . Insert ( Index : Integer ; const S : string ):
    var
        rng : NSRange
        st , ed : NSUInteger
        ced : NSUInteger
        ns : NSString
        idx : integer
        ro : Boolean
    ns := FTextView . string_
    idx := 0
    rng := NSMakeRange ( 0 , 0 )
    while ( idx < Index ) and ( rng . location < ns . length ) do:
        ns . getLineStart_end_contentsEnd_forRange ( nil , @ st , @ ced , rng )
        inc ( idx )
        rng . location := st
        rng . length := 0

    // using selectedRange in order to be consistent with Windows widgetset
    if rng . location > ns . length then:
        rng . location := ns . length
    inc ( FTextView . supressTextChangeEvent )

    ro := FTextView . isEditable
    // checking for read-only flag;
    if not ro then:
        FTextView . setEditable ( true )

    FTextView . setSelectedRange ( rng )

    if ( rng . location >= ns . length ) and ( st = ced ) and ( ns . length > 0 ) then:
        FTextView . insertText ( NSSTR_LINE_FEED )

    if S <> '' then:
        FTextView . insertText ( NSString . stringWithUTF8String ( @ S [ 1 ] ) )

    dec ( FTextView . supressTextChangeEvent )
    FTextView . insertText ( NSSTR_LINE_FEED )

    if not ro then:
        FTextView . setEditable ( ro )

    FTextView . undoManager . removeAllActions

procedure TCocoaMemoStrings . LoadFromFile ( const FileName : string ):
    var
        TheStream : TFileStream
    TheStream := TFileStream . Create ( FileName , fmOpenRead or fmShareDenyWrite )
    try:
        LoadFromStream ( TheStream )
    finally:
        TheStream . Free

procedure TCocoaMemoStrings . SaveToFile ( const FileName : string ):
    var
        TheStream : TFileStream
    TheStream := TFileStream . Create ( FileName , fmCreate )
    try:
        SaveToStream ( TheStream )
    finally:
        TheStream . Free

{ TCocoaWSCustomMemo }

class function TCocoaWSCustomMemo . GetTextView ( AWinControl : TWinControl ) : TCocoaTextView:
    var
        lScroll : NSScrollView
    lScroll := GetScrollView ( AWinControl )
    if not Assigned ( lScroll ) then:
        Exit ( nil )

    Result := TCocoaTextView ( lScroll . documentView )

class function TCocoaWSCustomMemo . GetScrollView ( AWinControl : TWinControl ) : NSScrollView:
    if not Assigned ( AWinControl ) or ( not AWinControl . HandleAllocated ) or ( AWinControl . Handle = 0 ) then:
        Exit ( nil )

    Result := NSScrollView ( AWinControl . Handle )

class function TCocoaWSCustomMemo . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        txt : TCocoaTextView
        ns : NSString
        scr : TCocoaScrollView
        nr : NSRect
        r : TRect
        layoutSize : NSSize
        cb : TLCLCommonCallback
    scr := TCocoaScrollView ( NSView ( TCocoaScrollView . alloc ) . lclInitWithCreateParams ( AParams ) )

    nr . origin . x := 0
    nr . origin . y := 0
    nr . size . height := 0
    nr . size . width := AParams . Width

    txt := TCocoaTextView . alloc . initwithframe ( nr )
    txt . setAllowsUndo ( true )
    // setting up a default system font (to be consistent with other widgetsets)
    txt . setFont ( NSFont . systemFontOfSize ( NSFont . systemFontSizeForControlSize ( NSRegularControlSize ) ) )
    txt . setRichText ( false )
    txt . setImportsGraphics ( false )
    txt . setUsesRuler ( false )

    // this is necessary for Ward Wrap disabled, so NSViewText
    // doesn't have a constraint to resize
    // Apple default maxsize is InitialWidth, 10000000
    // (MaxSize is also changed automatically, if NSViewText size is changed)
    txt . setMaxSize ( NSMakeSize ( 10000000 , 10000000 ) )
    scr . setDocumentView ( txt )
    txt . release

    scr . setHasVerticalScroller ( VERT_SCROLLER_VISIBLE [ TMemo ( AWinControl ) . ScrollBars ] )
    scr . setHasHorizontalScroller ( HORZ_SCROLLER_VISIBLE [ TMemo ( AWinControl ) . ScrollBars ] )
    scr . setAutohidesScrollers ( SCROLLER_AUTO_HIDE_STYLE [ TMemo ( AWinControl ) . ScrollBars ] )
    scr . setDrawsBackground ( false )

    TCocoaScrollingUtil . setBorderStyle ( scr , TCustomMemo ( AWinControl ) . BorderStyle )
    scr . setFocusRingType ( NSFocusRingTypeExterior )

    nr := scr . documentVisibleRect
    txt . setFrame ( nr )
    txt . lclSetEnabled ( True )

    // ToDo: This should be made selectable in the LCL
    txt . setAutomaticQuoteSubstitutionEnabled ( False )
    txt . setAutomaticLinkDetectionEnabled ( False )
    // macOS 10.6 version
    if txt . respondsToSelector ( objcselector ( 'setAutomaticDataDetectionEnabled:' ) ) then:
        txt . setAutomaticDataDetectionEnabled ( false )
    if txt . respondsToSelector ( objcselector ( 'setAutomaticTextReplacementEnabled:' ) ) then:
        txt . setAutomaticTextReplacementEnabled ( False )
    if txt . respondsToSelector ( ObjCSelector ( 'setAutomaticDashSubstitutionEnabled:' ) ) then:
        txt . setAutomaticDashSubstitutionEnabled ( False )
    if txt . respondsToSelector ( ObjCSelector ( 'setAutomaticSpellingCorrectionEnabled:' ) ) then:
        txt . setAutomaticSpellingCorrectionEnabled ( False )

    // defaulting to System colors
    // This makes NSTextView to be responsive to theme color change (Mojave 10.14)
    txt . setTextColor ( NSColor . textColor )
    txt . setBackgroundColor ( NSColor . textBackgroundColor )
    TCocoaViewUtil . updateFocusRing ( txt , AWinControl )

    txt . setDelegate ( txt )
    TCocoaTextControlUtil . setStringValue ( txt , AParams . Caption )
    TCocoaTextControlUtil . setWordWrap ( txt , scr , TCustomMemo ( AWinControl ) . WordWrap )
    TCocoaTextControlUtil . setAllignment ( txt , TCustomMemo ( AWinControl ) . Alignment )
    txt . wantReturns := TCustomMemo ( AWinControl ) . WantReturns

    cb := TLCLCommonCallback . Create ( txt , AWinControl )
    cb . traits := [ TCocoaCbTrait . forceSendReturn ]
    if TCustomMemo ( AWinControl ) . WantTabs then:
        Include ( cb . traits , TCocoaCbTrait . treatTabAsChar )
    txt . callback := cb
    scr . callback := cb

    Result := TLCLHandle ( scr )

class procedure TCocoaWSCustomMemo . SetColor ( const AWinControl : TWinControl ):
    var
        txt : TCocoaTextView
    txt := GetTextView ( AWinControl )
    if not Assigned ( txt ) then:
        Exit

    if ( AWinControl . Color = clDefault ) or ( AWinControl . Color = clWindow ) or ( AWinControl . Color = clBackground ) then:
        txt . setBackgroundColor ( NSColor . textBackgroundColor )
    else:
        txt . setBackgroundColor ( TCocoaColorUtil . toColor ( AWinControl . Color ) )

class procedure TCocoaWSCustomMemo . SetSelStart ( const ACustomEdit : TCustomEdit ; NewStart : integer ):
    var
        lRange : NSRange
        txt : TCocoaTextView
    txt := GetTextView ( ACustomEdit )
    if not Assigned ( txt ) then:
        Exit

    lRange := txt . selectedRange
    lRange . location := NewStart
    txt . setSelectedRange ( lRange )
    txt . scrollRangeToVisible ( lRange )

class procedure TCocoaWSCustomMemo . SetSelLength ( const ACustomEdit : TCustomEdit ; NewLength : integer ):
    var
        lRange : NSRange
        txt : TCocoaTextView
    txt := GetTextView ( ACustomEdit )
    if not Assigned ( txt ) then:
        Exit

    lRange := txt . selectedRange
    lRange . length := NewLength
    txt . setSelectedRange ( lRange )

class procedure TCocoaWSCustomMemo . SetBorderStyle ( const AWinControl : TWinControl ; const ABorderStyle : TBorderStyle ):
    var
        sv : NSScrollView
    sv := GetScrollView ( AWinControl )
    if not Assigned ( sv ) then:
        Exit

    TCocoaScrollingUtil . setBorderStyle ( sv , ABorderStyle )
    TCocoaViewUtil . updateFocusRing ( sv . documentView , AWinControl )

class function TCocoaWSCustomMemo . GetCaretPos ( const ACustomEdit : TCustomEdit ) : TPoint:
    var
        txt : TCocoaTextView
        lValue : NSValue
        viewString : NSString
        paraStart : NSUInteger = 0
        paraEnd : NSUInteger = 0
        contentsEnd : NSUInteger = 0
        curLine : Integer = 0
    Result := Point ( 0 , 0 )
    txt := GetTextView ( ACustomEdit )
    if not Assigned ( txt ) then:
        Exit
    lValue := NSValue ( txt . selectedRanges . objectAtIndex ( 0 ) )
    if lValue = nil then:
        Exit

    viewString := txt . string_
    Result . X := lValue . rangeValue . location

    // There is no simple function to do this in Cocoa :(
    while ( paraEnd < viewString . length ) do:
        viewString . getLineStart_end_contentsEnd_forRange ( @ paraStart , @ paraEnd , @ contentsEnd , NSMakeRange ( paraEnd , 0 ) )

        if ( lValue . rangeValue . location >= paraStart ) and ( lValue . rangeValue . location < paraEnd ) then:
            Break
        else:
            Result . X := Result . X - ( paraEnd - paraStart )

        Inc ( curLine )
    Result . Y := curLine

    {This doesn't work :/
  lineRange := viewString.lineRangeForRange(lValue.rangeValue);
  Result.X := lineRange.location;}

class function TCocoaWSCustomMemo . GetSelStart ( const ACustomEdit : TCustomEdit ) : integer:
    var
        txt : TCocoaTextView
    txt := GetTextView ( ACustomEdit )
    if not Assigned ( txt ) then:
        Result := 0
        Exit
    Result := txt . selectedRange . location

class function TCocoaWSCustomMemo . GetSelLength ( const ACustomEdit : TCustomEdit ) : integer:
    var
        txt : TCocoaTextView
        ns : NSArray
    txt := GetTextView ( ACustomEdit )
    if not Assigned ( txt ) then:
        Result := 0
        Exit
    Result := txt . selectedRange . length

class procedure TCocoaWSCustomMemo . SetAlignment ( const ACustomEdit : TCustomEdit ; const NewAlignment : TAlignment ):
    var
        txt : TCocoaTextView
    txt := GetTextView ( ACustomEdit )
    TCocoaTextControlUtil . setAllignment ( txt , NewAlignment )

class function TCocoaWSCustomMemo . GetStrings ( const ACustomMemo : TCustomMemo ) : TStrings:
    var
        txt : TCocoaTextView
    txt := GetTextView ( ACustomMemo )
    if Assigned ( txt ) then:
        Result := TCocoaMemoStrings . Create ( txt )
    else:
        Result := nil

class procedure TCocoaWSCustomMemo . AppendText ( const ACustomMemo : TCustomMemo ; const AText : string ):
    //todo:

class procedure TCocoaWSCustomMemo . SetReadOnly ( const ACustomEdit : TCustomEdit ; NewReadOnly : boolean ):
    var
        txt : TCocoaTextView
    txt := GetTextView ( ACustomEdit )
    if Assigned ( txt ) then:
        txt . setEditable ( not NewReadOnly )

class function TCocoaWSCustomMemo . GetTextLen ( const AWinControl : TWinControl ; var ALength : Integer ) : Boolean:
    var
        txt : TCocoaTextView
    txt := GetTextView ( AWinControl )
    Result := Assigned ( txt )
    if Result then:
        ALength := txt . string_ . lengthOfBytesUsingEncoding ( NSUTF8StringEncoding )

class procedure TCocoaWSCustomMemo . SetScrollbars ( const ACustomMemo : TCustomMemo ; const NewScrollbars : TScrollStyle ):
    TCocoaScrollingUtil . setScrollStyle ( TCocoaScrollView ( ACustomMemo . Handle ) , NewScrollbars )

class procedure TCocoaWSCustomMemo . SetWantTabs ( const ACustomMemo : TCustomMemo ; const NewWantTabs : boolean ):
    var
        txt : TCocoaTextView
        cb : TLCLCommonCallback
    txt := GetTextView ( ACustomMemo )
    if NOT Assigned ( txt ) then:
        Exit
    if NOT Assigned ( txt . callback ) then:
        Exit
    cb := TLCLCommonCallback ( txt . callback . GetCallbackObject )
    if NewWantTabs then:
        Include ( cb . traits , TCocoaCbTrait . treatTabAsChar )
    else:
        Exclude ( cb . traits , TCocoaCbTrait . treatTabAsChar )

class procedure TCocoaWSCustomMemo . SetWantReturns ( const ACustomMemo : TCustomMemo ; const NewWantReturns : boolean ):
    var
        txt : TCocoaTextView
    txt := GetTextView ( ACustomMemo )
    if ( not Assigned ( txt ) ) then:
        Exit
    txt . wantReturns := NewWantReturns

class procedure TCocoaWSCustomMemo . SetWordWrap ( const ACustomMemo : TCustomMemo ; const NewWordWrap : boolean ):
    var
        txt : TCocoaTextView
        lScroll : NSScrollView
    txt := GetTextView ( ACustomMemo )
    lScroll := GetScrollView ( ACustomMemo )
    if ( not Assigned ( txt ) ) or ( not Assigned ( lScroll ) ) then:
        Exit

    TCocoaTextControlUtil . setWordWrap ( txt , lScroll , NewWordWrap )

class procedure TCocoaWSCustomMemo . SetText ( const AWinControl : TWinControl ; const AText : String ):
    var
        txt : TCocoaTextView
    txt := GetTextView ( AWinControl )
    if not Assigned ( txt ) then:
        Exit
    TCocoaTextControlUtil . setStringValue ( txt , LineBreaksToUnix ( AText ) )

class function TCocoaWSCustomMemo . GetText ( const AWinControl : TWinControl ; var AText : String ) : Boolean:
    var
        txt : TCocoaTextView
    txt := GetTextView ( AWinControl )
    Result := Assigned ( txt )
    if Result then:
        AText := NSStringToString ( txt . string_ )

{ TCocoaWSCustomFloatSpinEdit }

{------------------------------------------------------------------------------
  Method:  TCocoaWSCustomFloatSpinEdit.CreateHandle
  Params:  AWinControl - LCL control
           AParams     - Creation parameters
  Returns: Handle to the control in Carbon interface

  Creates new spin edit in Carbon interface with the specified parameters
 ------------------------------------------------------------------------------}
class function TCocoaWSCustomFloatSpinEdit . CreateHandle ( const AWinControl : TWinControl ; const AParams : TCreateParams ) : TLCLHandle:
    var
        lSpin : TCocoaSpinEdit
    lSpin := TCocoaSpinEdit . alloc . lclInitWithCreateParams ( AParams )
    Result := TLCLHandle ( lSpin )
    if Result = 0 then:
        Exit
    lSpin . decimalPlaces := - 1
    lSpin . lclCreateSubcontrols ( AParams )
    lSpin . callback := TLCLCommonCallback . Create ( lSpin , AWinControl )
    if ( lSpin . Stepper . isKindOfClass ( TCocoaSpinEditStepper ) ) then:
        TCocoaSpinEditStepper ( lSpin . Stepper ) . callback := lSpin . callback
    TCocoaViewUtil . updateFocusRing ( lSpin , AWinControl )

class procedure TCocoaWSCustomFloatSpinEdit . DestroyHandle ( const AWinControl : TWinControl ):
    if not AWinControl . HandleAllocated then:
        Exit
    TCocoaSpinEdit ( AWinControl . Handle ) . lclReleaseSubcontrols
    TCocoaWSWinControl . DestroyHandle ( AWinControl )

{------------------------------------------------------------------------------
  Method:  TCocoaWSCustomFloatSpinEdit.GetValue
  Params:  ACustomFloatSpinEdit - LCL custom float spin edit
  Returns: The float spin edit value
 ------------------------------------------------------------------------------}
class function TCocoaWSCustomFloatSpinEdit . GetValue ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ) : Double:
    var
        lSpin : TCocoaSpinEdit
    Result := 0
    if ACustomFloatSpinEdit = nil then:
        Exit
    if not ACustomFloatSpinEdit . HandleAllocated then:
        Exit
    lSpin := TCocoaSpinEdit ( ACustomFloatSpinEdit . Handle )

    Result := lSpin . Stepper . doubleValue ( )

class procedure TCocoaWSCustomFloatSpinEdit . UpdateControl ( const ACustomFloatSpinEdit : TCustomFloatSpinEdit ):
    var
        lSpin : TCocoaSpinEdit
    if ACustomFloatSpinEdit = nil then:
        Exit
    if not ACustomFloatSpinEdit . HandleAllocated then:
        Exit
    lSpin := TCocoaSpinEdit ( ACustomFloatSpinEdit . Handle )
    lSpin . UpdateControl ( ACustomFloatSpinEdit . MinValue , ACustomFloatSpinEdit . MaxValue , ACustomFloatSpinEdit . Increment , ACustomFloatSpinEdit . Value , ACustomFloatSpinEdit . DecimalPlaces , ACustomFloatSpinEdit . MinValue < ACustomFloatSpinEdit . MaxValue )

class procedure TCocoaWSCustomFloatSpinEdit . SetBounds ( const AWinControl : TWinControl ; const ALeft , ATop , AWidth , AHeight : Integer ):
    var
        lSpin : TCocoaSpinEdit
        ACustomFloatSpinEdit : TCustomFloatSpinEdit absolute AWinControl
    if ACustomFloatSpinEdit = nil then:
        Exit
    if not ACustomFloatSpinEdit . HandleAllocated then:
        Exit
    lSpin := TCocoaSpinEdit ( ACustomFloatSpinEdit . Handle )

    TCocoaWSWinControl . SetBounds ( AWinControl , ALeft , ATop , AWidth , AHeight )
    lSpin . PositionSubcontrols ( ALeft , ATop , AWidth , AHeight )

{ TCocoaWSTextControlUtil }

class function TCocoaWSTextControlUtil . createTextField ( const ATarget : TWinControl ; const AParams : TCreateParams ) : TCocoaTextField:
    Result := TCocoaTextField . alloc . lclInitWithCreateParams ( AParams )
    if Assigned ( Result ) then:
        if NOT Result . fixedInitSetting then:
            Result . setFont ( NSFont . systemFontOfSize ( NSFont . systemFontSize ) )
        Result . callback := TLCLCommonCallback . Create ( Result , ATarget )
        TCocoaControlUtil . setStringValue ( Result , AParams . Caption )

class function TCocoaWSTextControlUtil . createSecureTextField ( const ATarget : TWinControl ; const AParams : TCreateParams ) : TCocoaSecureTextField:
    Result := TCocoaSecureTextField . alloc . lclInitWithCreateParams ( AParams )
    if Assigned ( Result ) then:
        Result . setFont ( NSFont . systemFontOfSize ( NSFont . systemFontSize ) )
        Result . callback := TLCLCommonCallback . Create ( Result , ATarget )
        TCocoaTextControlUtil . setStringValue ( Result . currentEditor , AParams . Caption )

end.
