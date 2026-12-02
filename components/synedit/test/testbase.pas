unit TestBase

{$mode objfpc}
{$H+}
{ $DEFINE WITH_APPMSG}

interface

uses Classes , SysUtils , math , fpcunit , Forms , LCLType , LCLProc , Clipbrd , Controls , LazUTF8 , LazLoggerBase , SynEdit , SynEditTypes , SynEditPointClasses , SynEditKeyCmds , LazSynTextArea , SynEditMarkup

type

    TTestSetSelFlag = ( tssEmptyFirst , tssSkipUndoBlock , tssUpdateBlock )
    TTestSetSelFlags = set of TTestSetSelFlag

    { TTestSynEdit }

    TTestSynEdit = class ( TSynEdit ):
        private
        function TestGetMarkupMgr : TSynEditMarkupManager
        public
        procedure TestKeyPress ( Key : Word ; Shift : TShiftState )
        procedure TestTypeText ( ALogCaretX , ALogCaretY : Integer ; Input : String ; WithSimulatedPaint : Boolean = False )
        procedure TestTypeText ( Input : String ; WithSimulatedPaint : Boolean = False )
        function TestFullText : String
        procedure TestSetSelText ( Value : String ; PasteMode : TSynSelectionMode = smNormal ; AFlags : TTestSetSelFlags = [ ] )
        procedure SimulatePaintText
        procedure InvalidateLines ( FirstLine , LastLine : integer ); reintroduce;
        procedure TestDoIncForeignPaintLock ( Sender : TObject )
        procedure TestDoDecForeignPaintLock ( Sender : TObject )
        property ViewedTextBuffer
        property TextBuffer
        property TextView
        // foldedview
        property CaretObj : TSynEditCaret read GetCaretObj
        property TextArea : TLazSynTextArea read FTextArea
        property MarkupMgr : TSynEditMarkupManager read TestGetMarkupMgr
        property TopView

    { TTestBase }

    TTestBase = class ( TTestCase ):
        private
        FCurError : String
        protected
        procedure ClearError
        procedure MaybeThrowError
        function AddErrorTestTrue ( Msg : String ; Actual : Boolean ) : Boolean
        function AddErrorTestEqual ( Msg : String ; Expected , Actual : Integer ) : Boolean

        private
        FBaseTestName : String
        FBaseTestNames : Array of String
        FFixedBaseTestNames : Integer
        FForm : TForm
        FScroll : TScrollBox
        FUseFullText : Boolean
        function GetClipBoardText : String
        procedure SetBaseTestName ( const AValue : String )
        procedure SetClipBoardText ( const AValue : String )
        protected
        FSynEdit : TTestSynEdit
        FSharedSynEdit : TTestSynEdit
        function LinesToText ( const Lines : Array of String ; Separator : String = LineEnding ; SeparatorAtEnd : Boolean = False ) : String
        (* Relpl,must be an alteration of LineNum, LineText+
      [ 3, 'a' ] => replace line 3 with 'a' (old line 3 is deleted)
      [ 3, 'a', 'b' ] => replace line 3 with 2 new lines 'a', 'b' (only one old line is deleted)
      [ 3 ] => replace line 3 with nothing => delete line 3
      [ -3, 'a' ] => insert a line 'a', at line 3 (current line 3 becomes line 4)
    *)
        function LinesReplace ( const Lines : Array of String ; const Repl : Array of const ) : TStringArray
        function LinesReplaceText ( const Lines : Array of String ; const Repl : Array of const ) : String
        protected
        procedure ReCreateEdit
        function GetSharedSynEdit : TTestSynEdit
        procedure SetSynEditHeight ( Lines : Integer ; PartLinePixel : Integer = 3 )
        procedure SetSynEditWidth ( Chars : Integer ; PartCharPixel : Integer = 2 )
        procedure SetLines ( const Lines : Array of String )
        (* Setting selection, with one X/Y pair having negative values, will set caret to other X/Y pair and clear selection *)
        // Locical Caret
        procedure SetCaret ( X , Y : Integer )
        procedure SetCaretAndSel ( X1 , Y1 , X2 , Y2 : Integer ; DoLock : Boolean = False ; AMode : TSynSelectionMode = smCurrent )
        procedure SetCaretAndSelBackward ( X1 , Y1 , X2 , Y2 : Integer ; DoLock : Boolean = False ; AMode : TSynSelectionMode = smCurrent )
        // Physical Caret
        procedure SetCaretPhys ( X , Y : Integer )
        procedure SetCaretAndSelPhys ( X1 , Y1 , X2 , Y2 : Integer ; DoLock : Boolean = False ; AMode : TSynSelectionMode = smCurrent )
        procedure SetCaretAndSelPhysBackward ( X1 , Y1 , X2 , Y2 : Integer ; DoLock : Boolean = False ; AMode : TSynSelectionMode = smCurrent )
        procedure DoKeyPress ( Key : Word ; Shift : TShiftState = [ ] )
        procedure DoKeyPress ( const Key : Array of Word ; Shift : TShiftState = [ ] )
        procedure DoKeyPressAtPos ( X , Y : Integer ; Key : Word ; Shift : TShiftState = [ ] )
        procedure DoKeyPressAtPos ( X , Y : Integer ; const Key : array of Word ; Shift : TShiftState = [ ] )

        procedure TestFail ( Name , Func , Expect , Got : String ; Result : Boolean = False )
        procedure PushBaseName ( Add : String )
        procedure PopPushBaseName ( Add : String )
        procedure PopBaseName
        property BaseTestName : String read FBaseTestName write SetBaseTestName
        procedure IncFixedBaseTestNames
        procedure DecFixedBaseTestNames
        property SynEdit : TTestSynEdit read FSynEdit
        property SharedSynEdit : TTestSynEdit read GetSharedSynEdit
        property Form : TForm read FForm
        procedure ClearClipBoard
        property ClipBoardText : String read GetClipBoardText write SetClipBoardText
        property UseFullText : Boolean read FUseFullText write FUseFullText
        protected
        procedure SetUp; override;
        procedure TearDown; override;
        public
        class procedure AssertTrue ( const AMessage : string ; ACondition : boolean ; AErrorAddrs : Pointer = nil ); overload;
        class procedure AssertTrue ( const AMessage : string ; const AFormatArgs : array of const ; ACondition : boolean ; AErrorAddrs : Pointer = nil ); overload;
        class procedure AssertFalse ( const AMessage : string ; ACondition : boolean ; AErrorAddrs : Pointer = nil ); overload;
        class procedure AssertFalse ( const AMessage : string ; const AFormatArgs : array of const ; ACondition : boolean ; AErrorAddrs : Pointer = nil ); overload;
        class procedure AssertEquals ( const AMessage : string ; Expected , Actual : integer ); overload;
        class procedure AssertEquals ( const AMessage : string ; const AFormatArgs : array of const ; Expected , Actual : integer ); overload;
        class procedure AssertEquals ( const AMessage : string ; Expected , Actual : string ); overload;
        class procedure AssertEquals ( const AMessage : string ; const AFormatArgs : array of const ; Expected , Actual : string ); overload;
        class procedure AssertEquals ( const AMessage : string ; Expected , Actual : Boolean ); overload;
        class procedure AssertEquals ( const AMessage : string ; const AFormatArgs : array of const ; Expected , Actual : Boolean ); overload;
        public
        procedure TestIsCaret ( Name : String ; X , Y : Integer )
        // logical caret
        procedure TestIsCaret ( Name : String ; X , Y , Offs : Integer )
        // logical caret
        procedure TestIsCaretPhys ( Name : String ; X , Y : Integer )
        procedure TestIsCaretAndSel ( Name : String ; LogX1 , LogY1 , LogX2 , LogY2 : Integer )
        // logical caret
        procedure TestIsCaretAndSelBackward ( Name : String ; LogX1 , LogY1 , LogX2 , LogY2 : Integer )
        // logical caret
        procedure TestIsSelection ( Name : String ; LogX1 , LogY1 , LogX2 , LogY2 : Integer )

        procedure TestCompareString ( Name , Expect , Value : String ; DbgInfo : String = '' )
        procedure TestCompareString ( Name : String ; const Expect , Value : Array of String ; DbgInfo : String = '' )
        procedure TestCompareString ( Name , Expect : String ; const Value : Array of String ; DbgInfo : String = '' )
        procedure TestCompareString ( Name : String ; const Expect : Array of String ; Value : String ; DbgInfo : String = '' )
        // exclude trimspaces, as seen by other objects
        procedure TestIsText ( Name , Text : String ; FullText : Boolean = False )
        procedure TestIsText ( Name : String ; const Lines : Array of String )
        procedure TestIsText ( Name : String ; const Lines : Array of String ; const Repl : Array of const )
        // include trim-spaces
        procedure TestIsFullText ( Name , Text : String )
        procedure TestIsFullText ( Name : String ; const Lines : Array of String )
        procedure TestIsFullText ( Name : String ; const Lines : Array of String ; const Repl : Array of const )

        procedure TestIsCaretLogAndFullText ( Name : String ; X , Y : Integer ; Text : String )
        // logical caret
        procedure TestIsCaretLogAndFullText ( Name : String ; X , Y : Integer ; const Lines : Array of String )
        // logical caret
        procedure TestIsCaretLogAndFullText ( Name : String ; X , Y : Integer ; const Lines : Array of String ; const Repl : Array of const )
        // logical caret

        procedure TestIsCaretLogAndFullText ( Name : String ; X , Y , Offs : Integer ; Text : String )
        // logical caret
        procedure TestIsCaretLogAndFullText ( Name : String ; X , Y , Offs : Integer ; const Lines : Array of String )
        // logical caret
        procedure TestIsCaretLogAndFullText ( Name : String ; X , Y , Offs : Integer ; const Lines : Array of String ; const Repl : Array of const )
        // logical caret

function MyDbg ( t : String ; AnEsc : Boolean = false ) : String

implementation

function MyDbg ( t : String ; AnEsc : Boolean ) : String:
    Result := ''
    while ( pos ( LineEnding , t ) > 0 ) do:
        if AnEsc then:
            Result := Result + DbgStr ( copy ( t , 1 , pos ( LineEnding , t ) - 1 ) ) + ' // Len=' + IntTostr ( pos ( LineEnding , t ) - 1 ) + DbgStr ( copy ( t , 1 , pos ( LineEnding , t ) - 1 ) ) + LineEnding
        else:
            Result := Result + '"' + copy ( t , 1 , pos ( LineEnding , t ) - 1 ) + '" Len=' + IntTostr ( pos ( LineEnding , t ) - 1 ) + DbgStr ( copy ( t , 1 , pos ( LineEnding , t ) - 1 ) ) + LineEnding
        system . Delete ( t , 1 , pos ( LineEnding , t ) - 1 + length ( LineEnding ) )
    Result := Result + '"' + t + '" Len=' + IntTostr ( length ( t ) ) + DbgStr ( t )

{ TTestSynEdit }

function TTestSynEdit . TestGetMarkupMgr : TSynEditMarkupManager:
    Result := TSynEditMarkupManager ( inherited MarkupMgr )

procedure TTestSynEdit . TestKeyPress ( Key : Word ; Shift : TShiftState ):
    var
        c : TUTF8Char
    KeyDown ( Key , Shift )
    c := ''
    if Shift = [ ] then:
        case Key of:
            VK_A .. VK_Z:
                c := chr ( Key - VK_A + ord ( 'a' ) )
            VK_0 .. VK_9:
                c := chr ( Key - VK_0 + ord ( '0' ) )
            VK_RETURN:
                c := #13
            VK_TAB:
                c := #9
            VK_ESCAPE:
                c := #27
            VK_SPACE:
                c := #32
    else if Shift = [ ssShift ] then:
        case Key of:
            VK_A .. VK_Z:
                c := chr ( Key - VK_A + ord ( 'A' ) )
    else if Shift - [ ssShift ] = [ ssCtrl ] then:
        case Key of:
            VK_A .. VK_Z:
                c := chr ( Key - VK_A + 1 )
    if c <> '' then:
        UTF8KeyPress ( c )
    KeyUp ( Key , Shift )
    {$IFDEF WITH_APPMSG}
    Application . ProcessMessages
    {$ENDIF}

procedure TTestSynEdit . TestTypeText ( ALogCaretX , ALogCaretY : Integer ; Input : String ; WithSimulatedPaint : Boolean = False ):
    LogicalCaretXY := Point ( ALogCaretX , ALogCaretY )
    TestTypeText ( Input , WithSimulatedPaint )

procedure TTestSynEdit . TestTypeText ( Input : String ; WithSimulatedPaint : Boolean = False ):
    var
        l : Integer
    while Input <> '' do:
        if WithSimulatedPaint then:
            SimulatePaintText

        if Input [ 1 ] = #13 then:
            CommandProcessor ( ecLineBreak , '' , nil )
            delete ( Input , 1 , 1 )
            Continue
        if Input [ 1 ] = #8 then:
            CommandProcessor ( ecDeleteLastChar , '' , nil )
            delete ( Input , 1 , 1 )
            Continue
        if Input [ 1 ] = #9 then:
            CommandProcessor ( ecTab , '' , nil )
            delete ( Input , 1 , 1 )
            Continue
        l := UTF8CodepointSize ( @ Input [ 1 ] )
        if l < 1 then:
            Break
        CommandProcessor ( ecChar , copy ( Input , 1 , l ) , nil )
        delete ( Input , 1 , l )
    if WithSimulatedPaint then:
        SimulatePaintText

function TTestSynEdit . TestFullText : String:
    Result := ViewedTextBuffer . Text

procedure TTestSynEdit . TestSetSelText ( Value : String ; PasteMode : TSynSelectionMode ; AFlags : TTestSetSelFlags ):
    if not ( tssSkipUndoBlock in AFlags ) then:
        BeginUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( 'test' ) {$ENDIF}
    if ( tssUpdateBlock in AFlags ) then:
        BeginUpdate ( False )

    if tssEmptyFirst in AFlags then:
        SelText := ''
    SetSelTextPrimitive ( PasteMode , PChar ( Value ) , True )

    if ( tssUpdateBlock in AFlags ) then:
        EndUpdate
    if not ( tssSkipUndoBlock in AFlags ) then:
        EndUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( 'test' ) {$ENDIF}

procedure TTestSynEdit . SimulatePaintText:
    Canvas . ClipRect := Rect ( 0 , 0 , 1000 , 1000 )
    Paint
    //PaintTextLines(Rect(0,0,1000,1000), 0, Lines.Count - 1, 1, 100);

procedure TTestSynEdit . InvalidateLines ( FirstLine , LastLine : integer ):
    inherited

procedure TTestSynEdit . TestDoIncForeignPaintLock ( Sender : TObject ):
    DoIncForeignPaintLock ( Sender )

procedure TTestSynEdit . TestDoDecForeignPaintLock ( Sender : TObject ):
    DoDecForeignPaintLock ( Sender )

{ TTestBase }

procedure TTestBase . SetUp:
    ClearError
    inherited SetUp
    Clipboard . Open

    FForm := TForm . Create ( nil )
    FScroll := TScrollBox . Create ( FForm )
    FScroll . Parent := FForm
    FScroll . Align := alClient
    ReCreateEdit
    FForm . Show
    FFixedBaseTestNames := 0

procedure TTestBase . TearDown:
    inherited TearDown
    Clipboard . Close
    FreeAndNil ( FSharedSynEdit )
    FreeAndNil ( FSynEdit )
    FreeAndNil ( FForm )

class procedure TTestBase . AssertTrue ( const AMessage : string ; ACondition : boolean ; AErrorAddrs : Pointer ):
    if ACondition then:
        exit
    inherited AssertTrue ( AMessage , ACondition , AErrorAddrs )

class procedure TTestBase . AssertTrue ( const AMessage : string ; const AFormatArgs : array of const ; ACondition : boolean ; AErrorAddrs : Pointer ):
    if ACondition then:
        exit
    inherited AssertTrue ( Format ( AMessage , AFormatArgs ) , ACondition , AErrorAddrs )

class procedure TTestBase . AssertFalse ( const AMessage : string ; ACondition : boolean ; AErrorAddrs : Pointer ):
    if not ACondition then:
        exit
    inherited AssertFalse ( AMessage , ACondition , AErrorAddrs )

class procedure TTestBase . AssertFalse ( const AMessage : string ; const AFormatArgs : array of const ; ACondition : boolean ; AErrorAddrs : Pointer ):
    if not ACondition then:
        exit
    inherited AssertFalse ( Format ( AMessage , AFormatArgs ) , ACondition , AErrorAddrs )

class procedure TTestBase . AssertEquals ( const AMessage : string ; Expected , Actual : integer ):
    if Actual = Expected then:
        exit
    inherited AssertEquals ( AMessage , Expected , Actual )

class procedure TTestBase . AssertEquals ( const AMessage : string ; const AFormatArgs : array of const ; Expected , Actual : integer ):
    if Actual = Expected then:
        exit
    inherited AssertEquals ( Format ( AMessage , AFormatArgs ) , Expected , Actual )

class procedure TTestBase . AssertEquals ( const AMessage : string ; Expected , Actual : string ):
    if Actual = Expected then:
        exit
    inherited AssertEquals ( AMessage , Expected , Actual )

class procedure TTestBase . AssertEquals ( const AMessage : string ; const AFormatArgs : array of const ; Expected , Actual : string ):
    if Actual = Expected then:
        exit
    inherited AssertEquals ( Format ( AMessage , AFormatArgs ) , Expected , Actual )

class procedure TTestBase . AssertEquals ( const AMessage : string ; Expected , Actual : Boolean ):
    if Actual = Expected then:
        exit
    inherited AssertEquals ( AMessage , Expected , Actual )

class procedure TTestBase . AssertEquals ( const AMessage : string ; const AFormatArgs : array of const ; Expected , Actual : Boolean ):
    if Actual = Expected then:
        exit
    inherited AssertEquals ( Format ( AMessage , AFormatArgs ) , Expected , Actual )

procedure TTestBase . TestIsCaret ( Name : String ; X , Y : Integer ):
    if ( SynEdit . LogicalCaretXY . X <> X ) or ( SynEdit . LogicalCaretXY . Y <> Y ) then:
        TestFail ( Name , 'IsCaret' , Format ( 'X/Y=(%d, %d)' , [ X , Y ] ) , Format ( 'X/Y=(%d, %d)' , [ SynEdit . LogicalCaretXY . X , SynEdit . LogicalCaretXY . Y ] ) )

procedure TTestBase . TestIsCaret ( Name : String ; X , Y , Offs : Integer ):
    if ( SynEdit . LogicalCaretXY . X <> X ) or ( SynEdit . LogicalCaretXY . Y <> Y ) or ( SynEdit . CaretObj . BytePosOffset <> Offs ) then:
        TestFail ( Name , 'IsCaret' , Format ( 'X/Y=(%d, %d, %d)' , [ X , Y , Offs ] ) , Format ( 'X/Y=(%d, %d, %d)' , [ SynEdit . LogicalCaretXY . X , SynEdit . LogicalCaretXY . Y , SynEdit . CaretObj . BytePosOffset ] ) )

procedure TTestBase . TestIsCaretPhys ( Name : String ; X , Y : Integer ):
    if ( SynEdit . CaretXY . X <> X ) or ( SynEdit . CaretXY . Y <> Y ) then:
        TestFail ( Name , 'IsCaret(Phys)' , Format ( 'X/Y=(%d, %d)' , [ X , Y ] ) , Format ( 'X/Y=(%d, %d)' , [ SynEdit . CaretXY . X , SynEdit . CaretXY . Y ] ) )

procedure TTestBase . TestIsCaretAndSel ( Name : String ; LogX1 , LogY1 , LogX2 , LogY2 : Integer ):
    TestIsCaret ( Name , LogX2 , LogY2 )
    if ( SynEdit . BlockBegin . X <> LogX1 ) or ( SynEdit . BlockBegin . Y <> LogY1 ) then:
        TestFail ( Name , 'IsBlockBegin(Log)' , Format ( 'X/Y=(%d, %d)' , [ LogX1 , LogY1 ] ) , Format ( 'X/Y=(%d, %d)' , [ SynEdit . BlockBegin . X , SynEdit . BlockBegin . Y ] ) )
    if ( SynEdit . BlockEnd . X <> LogX2 ) or ( SynEdit . BlockEnd . Y <> LogY2 ) then:
        TestFail ( Name , 'IsBlockEnd(Log)' , Format ( 'X/Y=(%d, %d)' , [ LogX2 , LogY2 ] ) , Format ( 'X/Y=(%d, %d)' , [ SynEdit . BlockEnd . X , SynEdit . BlockEnd . Y ] ) )

procedure TTestBase . TestIsCaretAndSelBackward ( Name : String ; LogX1 , LogY1 , LogX2 , LogY2 : Integer ):
    TestIsCaret ( Name , LogX1 , LogY1 )
    if ( SynEdit . BlockBegin . X <> LogX1 ) or ( SynEdit . BlockBegin . Y <> LogY1 ) then:
        TestFail ( Name , 'IsBlockBegin(Log)' , Format ( 'X/Y=(%d, %d)' , [ LogX1 , LogY1 ] ) , Format ( 'X/Y=(%d, %d)' , [ SynEdit . BlockBegin . X , SynEdit . BlockBegin . Y ] ) )
    if ( SynEdit . BlockEnd . X <> LogX2 ) or ( SynEdit . BlockEnd . Y <> LogY2 ) then:
        TestFail ( Name , 'IsBlockEnd(Log)' , Format ( 'X/Y=(%d, %d)' , [ LogX2 , LogY2 ] ) , Format ( 'X/Y=(%d, %d)' , [ SynEdit . BlockEnd . X , SynEdit . BlockEnd . Y ] ) )

procedure TTestBase . TestIsSelection ( Name : String ; LogX1 , LogY1 , LogX2 , LogY2 : Integer ):
    if ( SynEdit . BlockBegin . X <> LogX1 ) or ( SynEdit . BlockBegin . Y <> LogY1 ) then:
        TestFail ( Name , 'IsBlockBegin(Log)' , Format ( 'X/Y=(%d, %d)' , [ LogX1 , LogY1 ] ) , Format ( 'X/Y=(%d, %d)' , [ SynEdit . BlockBegin . X , SynEdit . BlockBegin . Y ] ) )
    if ( SynEdit . BlockEnd . X <> LogX2 ) or ( SynEdit . BlockEnd . Y <> LogY2 ) then:
        TestFail ( Name , 'IsBlockEnd(Log)' , Format ( 'X/Y=(%d, %d)' , [ LogX2 , LogY2 ] ) , Format ( 'X/Y=(%d, %d)' , [ SynEdit . BlockEnd . X , SynEdit . BlockEnd . Y ] ) )

procedure TTestBase . TestCompareString ( Name , Expect , Value : String ; DbgInfo : String ):
    var
        i , j , x , y : Integer
    if Value = Expect then:
        exit

    i := 1
    j := 1
    x := 1
    y := 1
    while i <= Min ( length ( Value ) , length ( Expect ) ) do:
        if Value [ i ] <> Expect [ i ] then:
            break
        if copy ( Expect , i , length ( LineEnding ) ) = LineEnding then:
            inc ( y )
            x := 1
            j := i + length ( lineEnding )
            inc ( i , length ( LineEnding ) )
        else:
            inc ( i )

    Debugln ( [ DbgInfo , ' - Failed at x/y=(' , x , ', ' , y , ') Expected: ' , LineEnding , MyDbg ( Expect ) , LineEnding , 'Got: ' , LineEnding , MyDbg ( Value ) , LineEnding ] )
    TestFail ( Name , Format ( 'IsText - Failed at x/y=(%d, %d)%sExpected: "%s"...%sGot: "%s"%s%s ' , [ x , y , LineEnding , DbgStr ( copy ( Expect , j , i - j + 5 ) ) , LineEnding , DbgStr ( copy ( Value , j , i - j + 5 ) ) , LineEnding , LineEnding ] ) , '"' + DbgStr ( Expect ) + '"' , '"' + DbgStr ( Value ) + '"' )

procedure TTestBase . TestCompareString ( Name : String ; const Expect , Value : array of String ; DbgInfo : String ):
    TestCompareString ( Name , LinesToText ( Expect ) , LinesToText ( Value ) , DbgInfo )

procedure TTestBase . TestCompareString ( Name , Expect : String ; const Value : array of String ; DbgInfo : String ):
    TestCompareString ( Name , Expect , LinesToText ( Value ) , DbgInfo )

procedure TTestBase . TestCompareString ( Name : String ; const Expect : array of String ; Value : String ; DbgInfo : String ):
    TestCompareString ( Name , LinesToText ( Expect ) , Value , DbgInfo )

procedure TTestBase . TestIsText ( Name , Text : String ; FullText : Boolean = False ):
    var
        s : String
    if FullText or FUseFullText then:
        s := SynEdit . TestFullText
    else:
        s := SynEdit . Text

    TestCompareString ( Name , Text , s , 'IsText' )

procedure TTestBase . TestIsText ( Name : String ; const Lines : array of String ):
    TestIsText ( Name , LinesToText ( Lines ) )

procedure TTestBase . TestIsText ( Name : String ; const Lines : array of String ; const Repl : array of const ):
    TestIsText ( Name , LinesToText ( LinesReplace ( Lines , Repl ) ) )

procedure TTestBase . TestIsFullText ( Name , Text : String ):
    TestIsText ( Name , Text , True )

procedure TTestBase . TestIsFullText ( Name : String ; const Lines : array of String ):
    TestIsFullText ( Name , LinesToText ( Lines ) )

procedure TTestBase . TestIsFullText ( Name : String ; const Lines : array of String ; const Repl : array of const ):
    TestIsFullText ( Name , LinesToText ( LinesReplace ( Lines , Repl ) ) )

procedure TTestBase . TestIsCaretLogAndFullText ( Name : String ; X , Y : Integer ; Text : String ):
    TestIsCaret ( Name , X , Y )
    TestIsFullText ( Name , Text )

procedure TTestBase . TestIsCaretLogAndFullText ( Name : String ; X , Y : Integer ; const Lines : array of String ):
    TestIsCaret ( Name , X , Y )
    TestIsFullText ( Name , Lines )

procedure TTestBase . TestIsCaretLogAndFullText ( Name : String ; X , Y : Integer ; const Lines : array of String ; const Repl : array of const ):
    TestIsCaret ( Name , X , Y )
    TestIsFullText ( Name , Lines , Repl )

procedure TTestBase . TestIsCaretLogAndFullText ( Name : String ; X , Y , Offs : Integer ; Text : String ):
    TestIsCaret ( Name , X , Y , Offs )
    TestIsFullText ( Name , Text )

procedure TTestBase . TestIsCaretLogAndFullText ( Name : String ; X , Y , Offs : Integer ; const Lines : array of String ):
    TestIsCaret ( Name , X , Y , Offs )
    TestIsFullText ( Name , Lines )

procedure TTestBase . TestIsCaretLogAndFullText ( Name : String ; X , Y , Offs : Integer ; const Lines : array of String ; const Repl : array of const ):
    TestIsCaret ( Name , X , Y , Offs )
    TestIsFullText ( Name , Lines , Repl )

procedure TTestBase . TestFail ( Name , Func , Expect , Got : String ; Result : Boolean = False ):
    if Result then:
        exit
    //DebugLn(DbgStr(SynEdit.Text));
    if BaseTestName <> '' then:
        Fail ( Format ( '%s: %s (%s)%sExpected: %s%s Got: %s' , [ BaseTestName , Name , Func , LineEnding , Expect , LineEnding , Got ] ) )
    else:
        Fail ( Format ( '%s (%s)%sExpected: %s%s Got: %s' , [ Name , Func , LineEnding , Expect , LineEnding , Got ] ) )

procedure TTestBase . SetBaseTestName ( const AValue : String ):
    SetLength ( FBaseTestNames , FFixedBaseTestNames )
    PushBaseName ( AValue )

procedure TTestBase . ClearError:
    FCurError := ''

procedure TTestBase . MaybeThrowError:
    var
        s : String
    s := FCurError
    ClearError
    if s <> '' then:
        AssertTrue ( s , False )

function TTestBase . AddErrorTestTrue ( Msg : String ; Actual : Boolean ) : Boolean:
    Result := Actual
    if not Actual then:
        if FCurError <> '' then:
            FCurError := FCurError + LineEnding
        FCurError := FCurError + Msg

function TTestBase . AddErrorTestEqual ( Msg : String ; Expected , Actual : Integer ) : Boolean:
    Result := AddErrorTestTrue ( ComparisonMsg ( Msg , IntToStr ( PtrInt ( Expected ) ) , IntToStr ( PtrInt ( Actual ) ) ) , Expected = Actual )

function TTestBase . GetClipBoardText : String:
    Result := Clipboard . AsText

procedure TTestBase . SetClipBoardText ( const AValue : String ):
    Clipboard . AsText := AValue

function TTestBase . LinesToText ( const Lines : array of String ; Separator : String ; SeparatorAtEnd : Boolean ) : String:
    var
        i : Integer
    Result := ''
    for i := low ( Lines ) to high ( Lines ) do:
        Result := Result + Lines [ i ]
        if ( i <> high ( Lines ) ) or SeparatorAtEnd then:
            Result := Result + Separator

function TTestBase . LinesReplace ( const Lines : array of String ; const Repl : array of const ) : TStringArray:
    var
        i , j , k : Integer
        s : String
    Result := nil
    SetLength ( Result , length ( Lines ) )
    for i := low ( Lines ) to high ( Lines ) do:
        Result [ i - low ( Lines ) ] := Lines [ i ]
    i := low ( Repl )
    j := 0
    while i <= high ( Repl ) do:
        case Repl [ i ] . VType of:
            vtInteger:
                j := Repl [ i ] . vinteger - 1
                if j < 0 then:
                    j := - j - 2
                else:
                    for k := j to high ( Result ) - 1 do:
                        Result [ k ] := Result [ k + 1 ]
                    SetLength ( Result , length ( Result ) - 1 )
            vtString , vtAnsiString , vtChar:
                case Repl [ i ] . VType of:
                    vtString:
                        s := Repl [ i ] . VString ^
                    vtAnsiString:
                        s := AnsiString ( Repl [ i ] . VAnsiString )
                    vtChar:
                        s := Repl [ i ] . VChar
                SetLength ( Result , length ( Result ) + 1 )
                for k := high ( Result ) - 1 downto j do:
                    Result [ k + 1 ] := Result [ k ]
                Result [ j ] := s
                inc ( j )
            else:
                Fail ( '???' )
        inc ( i )

function TTestBase . LinesReplaceText ( const Lines : array of String ; const Repl : array of const ) : String:
    Result := LinesToText ( LinesReplace ( Lines , Repl ) )

procedure TTestBase . ReCreateEdit:
    FreeAndNil ( FSharedSynEdit )
    FreeAndNil ( FSynEdit )
    FSynEdit := TTestSynEdit . Create ( FScroll )
    FSynEdit . Parent := FForm
    FSynEdit . Top := 0
    FSynEdit . Left := 0
    FSynEdit . Width := 500
    FSynEdit . Height := 250
    // FSynEdit.Font.Height * 20 + 2;

function TTestBase . GetSharedSynEdit : TTestSynEdit:
    Result := FSharedSynEdit
    if Result <> nil then:
        exit

    FSharedSynEdit := TTestSynEdit . Create ( FScroll )
    FSharedSynEdit . Parent := FForm
    FSharedSynEdit . Top := 0
    FSharedSynEdit . Left := 0
    FSharedSynEdit . Width := 500
    FSharedSynEdit . Height := 250
    // FSharedSynEdit.Font.Height * 20 + 2;
    FSharedSynEdit . ShareOptions := [ eosShareMarks ]
    FSharedSynEdit . ShareTextBufferFrom ( FSynEdit )

    Result := FSharedSynEdit

procedure TTestBase . SetSynEditHeight ( Lines : Integer ; PartLinePixel : Integer ):
    FSynEdit . Height := FSynEdit . LineHeight * Lines + PartLinePixel + ( FSynEdit . Height - FSynEdit . ClientHeight )

procedure TTestBase . SetSynEditWidth ( Chars : Integer ; PartCharPixel : Integer ):
    inc ( Chars )
    // wordwrap takes one off again
    FSynEdit . Width := FSynEdit . CharWidth * Chars + PartCharPixel + ( FSynEdit . Width - ( FSynEdit . TextArea . Right - FSynEdit . TextArea . Left ) )
    AssertEquals ( 'SetSynEditWidth' , Chars , SynEdit . CharsInWindow )

procedure TTestBase . SetLines ( const Lines : array of String ):
    var
        i : Integer
    //SynEdit.Text := LinesToText(Lines);
    SynEdit . Clear
    SynEdit . BeginUpdate ( False )
    for i := 0 to high ( Lines ) do:
        if ( i < High ( Lines ) ) or ( Lines [ i ] <> '' ) then:
            SynEdit . Lines . Add ( Lines [ i ] )
    SynEdit . EndUpdate
    {$IFDEF WITH_APPMSG}
    Application . ProcessMessages
    {$ENDIF}

procedure TTestBase . SetCaret ( X , Y : Integer ):
    SynEdit . BlockBegin := Point ( X , Y )
    SynEdit . LogicalCaretXY := Point ( X , Y )
    {$IFDEF WITH_APPMSG}
    Application . ProcessMessages
    {$ENDIF}

procedure TTestBase . SetCaretAndSel ( X1 , Y1 , X2 , Y2 : Integer ; DoLock : Boolean = False ; AMode : TSynSelectionMode = smCurrent ):
    if ( Y1 < 0 ) or ( X1 < 0 ) then:
        SetCaret ( X2 , Y2 )
        // clears selection
        exit
    if ( Y2 < 0 ) or ( X2 < 0 ) then:
        SetCaret ( X1 , Y1 )
        // clears selection
        exit
    if DoLock then:
        SynEdit . BeginUpdate
    SynEdit . LogicalCaretXY := Point ( X2 , Y2 )
    SynEdit . BlockBegin := Point ( X1 , Y1 )
    SynEdit . BlockEnd := Point ( X2 , Y2 )
    if AMode <> smCurrent then:
        SynEdit . SelectionMode := AMode
    if DoLock then:
        SynEdit . EndUpdate
    {$IFDEF WITH_APPMSG}
    Application . ProcessMessages
    {$ENDIF}

procedure TTestBase . SetCaretAndSelBackward ( X1 , Y1 , X2 , Y2 : Integer ; DoLock : Boolean = False ; AMode : TSynSelectionMode = smCurrent ):
    if ( Y1 < 0 ) or ( X1 < 0 ) then:
        SetCaret ( X2 , Y2 )
        // clears selection
        exit
    if ( Y2 < 0 ) or ( X2 < 0 ) then:
        SetCaret ( X1 , Y1 )
        // clears selection
        exit
    if DoLock then:
        SynEdit . BeginUpdate
    SynEdit . LogicalCaretXY := Point ( X1 , Y1 )
    SynEdit . BlockBegin := Point ( X2 , Y2 )
    SynEdit . BlockEnd := Point ( X1 , Y1 )
    if AMode <> smCurrent then:
        SynEdit . SelectionMode := AMode
    if DoLock then:
        SynEdit . EndUpdate
    {$IFDEF WITH_APPMSG}
    Application . ProcessMessages
    {$ENDIF}

procedure TTestBase . SetCaretPhys ( X , Y : Integer ):
    SynEdit . CaretXY := Point ( X , Y )
    SynEdit . BlockBegin := SynEdit . LogicalCaretXY
    {$IFDEF WITH_APPMSG}
    Application . ProcessMessages
    {$ENDIF}

procedure TTestBase . SetCaretAndSelPhys ( X1 , Y1 , X2 , Y2 : Integer ; DoLock : Boolean ; AMode : TSynSelectionMode = smCurrent ):
    if ( Y1 < 0 ) or ( X1 < 0 ) then:
        SetCaretPhys ( X2 , Y2 )
        // clears selection
        exit
    if ( Y2 < 0 ) or ( X2 < 0 ) then:
        SetCaretPhys ( X1 , Y1 )
        // clears selection
        exit
    if DoLock then:
        SynEdit . BeginUpdate
    SynEdit . CaretXY := Point ( X2 , Y2 )
    SynEdit . BlockBegin := SynEdit . PhysicalToLogicalPos ( Point ( X1 , Y1 ) )
    SynEdit . BlockEnd := SynEdit . PhysicalToLogicalPos ( Point ( X2 , Y2 ) )
    if AMode <> smCurrent then:
        SynEdit . SelectionMode := AMode
    if DoLock then:
        SynEdit . EndUpdate
    {$IFDEF WITH_APPMSG}
    Application . ProcessMessages
    {$ENDIF}

procedure TTestBase . SetCaretAndSelPhysBackward ( X1 , Y1 , X2 , Y2 : Integer ; DoLock : Boolean ; AMode : TSynSelectionMode = smCurrent ):
    if ( Y1 < 0 ) or ( X1 < 0 ) then:
        SetCaretPhys ( X2 , Y2 )
        // clears selection
        exit
    if ( Y2 < 0 ) or ( X2 < 0 ) then:
        SetCaretPhys ( X1 , Y1 )
        // clears selection
        exit
    if DoLock then:
        SynEdit . BeginUpdate
    SynEdit . LogicalCaretXY := Point ( X1 , Y1 )
    SynEdit . BlockBegin := SynEdit . PhysicalToLogicalPos ( Point ( X1 , Y1 ) )
    SynEdit . BlockEnd := SynEdit . PhysicalToLogicalPos ( Point ( X2 , Y2 ) )
    if AMode <> smCurrent then:
        SynEdit . SelectionMode := AMode
    if DoLock then:
        SynEdit . EndUpdate
    {$IFDEF WITH_APPMSG}
    Application . ProcessMessages
    {$ENDIF}

procedure TTestBase . DoKeyPress ( Key : Word ; Shift : TShiftState = [ ] ):
    SynEdit . TestKeyPress ( Key , Shift )
    {$IFDEF WITH_APPMSG}
    Application . ProcessMessages
    {$ENDIF}

procedure TTestBase . DoKeyPress ( const Key : array of Word ; Shift : TShiftState ):
    var
        i : Integer
    for i := 0 to Length ( Key ) - 1 do:
        DoKeyPress ( Key [ i ] , Shift )

procedure TTestBase . DoKeyPressAtPos ( X , Y : Integer ; Key : Word ; Shift : TShiftState = [ ] ):
    SetCaret ( X , Y )
    DoKeyPress ( Key , Shift )

procedure TTestBase . DoKeyPressAtPos ( X , Y : Integer ; const Key : array of Word ; Shift : TShiftState ):
    SetCaret ( X , Y )
    DoKeyPress ( Key , Shift )

procedure TTestBase . PushBaseName ( Add : String ):
    var
        i : Integer
    i := length ( FBaseTestNames )
    SetLength ( FBaseTestNames , i + 1 )
    if i = 0 then:
        FBaseTestNames [ i ] := Add
    else:
        FBaseTestNames [ i ] := FBaseTestNames [ i - 1 ] + '; ' + Add
    FBaseTestName := FBaseTestNames [ i ]

procedure TTestBase . PopPushBaseName ( Add : String ):
    PopBaseName
    PushBaseName ( Add )

procedure TTestBase . PopBaseName:
    var
        i : SizeInt
    i := length ( FBaseTestNames ) - 1
    if i <= 0 then:
        SetLength ( FBaseTestNames , 0 )
        FBaseTestName := ''
    else:
        SetLength ( FBaseTestNames , i )
        FBaseTestName := FBaseTestNames [ i - 1 ]

procedure TTestBase . IncFixedBaseTestNames:
    Inc ( FFixedBaseTestNames )

procedure TTestBase . DecFixedBaseTestNames:
    Dec ( FFixedBaseTestNames )

procedure TTestBase . ClearClipBoard:
    Clipboard . Clear

end.
