unit frmtestinsight

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LazFileUtils , LazUTF8 , Forms , Controls , Graphics , Dialogs , ExtCtrls , ComCtrls , ActnList , Menus , Clipbrd , StdCtrls , LCLProc , AsyncProcess , IniFiles , fpJSON , testinsightprotocol , testinsightserver , jsonparser , types , StrUtils , strtestcaseopts

type
    { TTestInsightForm }

    TTestInsightForm = class ( TForm ):
        ActCloseForm : TAction
        ActCopyErrorMsg : TAction
        ActCheckCurrentSuite : TAction
        ActCheckAll : TAction
        ActCopyTextToClipboard : TAction
        aRefresh : TAction
        ActRunHighlightedTest : TAction
        ActUncheckAll : TAction
        ActUncheckCurrentSuite : TAction
        pTest : TAsyncProcess
        ilNodeStates : TImageList
        MMtestInsight : TMainMenu
        mDetails : TMemo
        MenuItem10 : TMenuItem
        MenuItem11 : TMenuItem
        MenuItem12 : TMenuItem
        MenuItem13 : TMenuItem
        MenuItem14 : TMenuItem
        MenuItem15 : TMenuItem
        MenuItem16 : TMenuItem
        MenuItem17 : TMenuItem
        MenuItem19 : TMenuItem
        MenuItem2 : TMenuItem
        MenuItemEdit : TMenuItem
        MenuItem3 : TMenuItem
        MenuItemTestTree : TMenuItem
        MenuItemActions : TMenuItem
        miExpandNodes : TMenuItem
        miCollapseNodes : TMenuItem
        MenuItem4 : TMenuItem
        MenuItem5 : TMenuItem
        MenuItem6 : TMenuItem
        MenuItem7 : TMenuItem
        MenuItem8 : TMenuItem
        MenuItem9 : TMenuItem
        miRunTest : TMenuItem
        miShowfailureMsg : TMenuItem
        pbBar : TPaintBox
        pmResults : TPopupMenu
        actRunAll : TAction
        alTestInsight : TActionList
        sbTestInsight : TStatusBar
        TestTree : TTreeView
        TestTreeImageList : TImageList
        ILMenu : TImageList
        miRefresh : TMenuItem
        MenuItemCopyText : TMenuItem
        pmDetails : TPopupMenu
        Panel1 : TPanel
        Panel2 : TPanel
        ToolBar1 : TToolBar
        ToolButton1 : TToolButton
        ToolButton2 : TToolButton
        actNextError : TAction
        MenuItem20 : TMenuItem
        actPrevError : TAction
        MenuItem21 : TMenuItem
        MenuItem22 : TMenuItem
        MenuItem23 : TMenuItem
        ToolButton3 : TToolButton
        ToolButton4 : TToolButton
        ToolButton5 : TToolButton
        ToolButton6 : TToolButton
        ToolButton7 : TToolButton
        procedure actNextErrorUpdate ( Sender : TObject )
        procedure actPrevErrorUpdate ( Sender : TObject )
        procedure actRunAllUpdate ( Sender : TObject )
        procedure aRefreshExecute ( Sender : TObject )
        procedure aRefreshUpdate ( Sender : TObject )
        procedure FormClose ( Sender : TObject ; var CloseAction : TCloseAction )
        procedure pTestReadData ( Sender : TObject )
        procedure TestInsightFormCreate ( Sender : TObject )
        procedure TestInsightFormDestroy ( Sender : TObject )
        procedure ActCheckAllExecute ( Sender : TObject )
        procedure ActCheckCurrentSuiteExecute ( Sender : TObject )
        procedure ActCloseFormExecute ( Sender : TObject )
        procedure ActCopyTextToClipboardExecute ( Sender : TObject )
        procedure ActCopyTextToClipboardUpdate ( Sender : TObject )
        procedure ActRunHighlightedTestExecute ( Sender : TObject )
        procedure ActUncheckAllExecute ( Sender : TObject )
        procedure ActRunHighLightedTestUpdate ( Sender : TObject )
        procedure ActUncheckCurrentSuiteExecute ( Sender : TObject )
        procedure ActCopyErrorMsgExecute ( Sender : TObject )
        procedure ActCopyErrorMsgUpdate ( Sender : TObject )
        procedure actNextErrorExecute ( Sender : TObject )
        procedure actPrevErrorExecute ( Sender : TObject )
        procedure miCollapseNodesClick ( Sender : TObject )
        procedure miExpandNodesClick ( Sender : TObject )
        procedure RunAllExecute ( Sender : TObject )
        procedure TestTreeChange ( Sender : TObject ; Node : TTreeNode )
        procedure TestTreeCreateNodeClass ( Sender : TCustomTreeView ; var NodeClass : TTreeNodeClass )
        procedure TestTreeDblClick ( Sender : TObject )
        procedure TestTreeMouseDown ( Sender : TObject ; {%H-} Button : TMouseButton ; {%H-} Shift : TShiftState ; X , Y : Integer )
        procedure TestTreeSelectionChanged ( Sender : TObject )
        procedure pbBarPaint ( Sender : TObject )
        private
        FConfStoreFile : String
        FTestProject : String
        FTestCount : Integer
        failureCounter : Integer
        errorCounter : Integer
        testsCounter : Integer
        skipsCounter : Integer
        barColor : TColor
        FTestSuite : TTestItem
        FSelectedTestSuite : TTestItem
        FFirstFailure : TTreeNode
        // reference to first failed test
        FServer : TTestInsightServer
        FTestsRunning : Boolean
        procedure AddSelected ( N : TTreeNode ; var Tests : TStringDynArray ; var aLen : Integer )
        // Callbacks for server
        procedure DoClearTests ( Sender : TObject )
        procedure DoFinishedTests ( Sender : TObject )
        procedure DoGetSelectedTests ( Sender : TObject ; var Tests : TStringDynArray )
        procedure DoSetTestResult ( Sender : TObject ; aResult : TTestInsightResultArray )
        procedure DoGetOptions ( Sender : TObject ; aOptions : TTestInsightOptions )
        procedure DoSetTestSuite ( Sender : TObject ; Tests : TTestItem )
        procedure DoStartTests ( Sender : TObject ; aCount : Integer )
        // Tree handling
        function FindNode ( aTest : String ) : TTreeNode
        function HaveErrors : Boolean
        function MakeTestPath ( Node : TTreeNode ) : string
        procedure ResetNodeColors
        procedure PaintNodeError ( aNode : TTreeNode )
        procedure PaintNodeFailure ( aNode : TTreeNode )
        procedure PaintNodeIgnore ( aNode : TTreeNode )
        procedure PaintNodeNonFailed ( aNode : TTreeNode )
        procedure PaintNodeBusy ( aNode : TTreeNode )
        procedure EnableRunActions ( AValue : boolean )
        procedure ShowDetails ( const Node : TTreeNode )
        protected
        procedure ClearDetails
        procedure CreateTestRunConfigFile ( aConfStoreFile : string ; aSendNamesOnly : Boolean )
        procedure ShowTestSuite
        procedure RestoreTree
        procedure SaveTree
        procedure BuildTree ( rootNode : TTreeNode ; aSuite : TTestItem )
        Procedure SetFirstFailure ( aNode : TTreeNode )
        public
        procedure AddFailure ( aNode : TTreeNode ; ATest : TTestItem )
        procedure AddError ( aNode : TTreeNode ; ATest : TTestItem )
        procedure StartTest ( ATest : String )
        procedure EndTest ( aNode : TTreeNode ; ATest : TTestItem )
        procedure RunTest ( ATest : TTestItem ); virtual;
        procedure NextError
        procedure PrevError
        procedure MaybeStartTestProject
        // test project handling. Needs to integrate with Lazarus IDE.
        function ShowRefreshTestproject : Boolean; virtual;
        function AutoFetchTests : Boolean; virtual;
        function GetBaseURL : String; virtual;
        function GetTestProject : String; virtual;
        procedure RunTestProject ( aExecutable : String ; SendNamesOnly : Boolean ); virtual;
        function TestRunning : Boolean; virtual;
        procedure ConfigureServer ( aServer : TTestInsightServer ); virtual;
        function CreateServer ( aOwner : TComponent ) : TTestInsightServer; virtual;
        procedure NavigateTo ( const {%H-} aClass , {%H-} aMethod , {%H-} aUnit , {%H-} aLocationFile : String ; {%H-} aLocationLine : Integer ); virtual;
        procedure DoneServer ( aServer : TTestInsightServer ); virtual;
        procedure ShowMessage ( aType : TInsightMessageType ; Const Msg : String ); virtual;
        procedure HandleServerLog ( Sender : TObject ; const aType : TInsightMessageType ; const aMessage : String ); virtual;
        Property Server : TTestInsightServer Read FServer
        public

implementation

{$R *.lfm}

const
    // TestTreeImageList indexes:
    imgGreenBall = 0
    //success result
    imgRedBall = 2
    // error result
    imgPurpleBall = 3
    //failure result
    imgWarningSign = 4
    imgInfoSign = 11
    imgGrayBall = 12
    //default
    imgBlueBall = 13
    //busy

const
    SectionName_TestNodes = 'Tests'

type
    TTreeNodeState = ( tsUnChecked , tsChecked )

    { TMessageTreeNode }

    TMessageTreeNode = class ( TTreeNode ):
        private
        FMessage : string
        public
        property Message : string read FMessage write FMessage

function FirstLine ( const s : string ) : string:
    var
        NewLinePos : integer
    NewLinePos := pos ( LineEnding , s )
    if NewLinePos > 0 then:
        Result := copy ( s , 1 , NewLinePos - 1 )
    else:
        Result := s

{ TTestInsightForm }

function TTestInsightForm . MakeTestPath ( Node : TTreeNode ) : string:
    Result := Node . Text
    Node := Node . Parent
    If Node = Nil then:
        Exit
    // We can now skip the unnecessary "All Tests" text
    while Node . Parent <> nil do:
        Result := Node . Text + '.' + Result
        Node := Node . Parent

procedure TTestInsightForm . SaveTree:

    function SkipNode ( const Node : TTreeNode ) : boolean:
        Result := Node . Data = nil

    var
        i : integer
        NodePath : String
    With TMemIniFile . Create ( FConfStoreFile ) do:
        try:
            EraseSection ( SectionName_TestNodes )
            for i := 0 to TestTree . Items . Count - 1 do:
                if SkipNode ( TestTree . Items [ i ] ) then:
                    continue
                NodePath := MakeTestPath ( TestTree . Items [ i ] )
                WriteBool ( SectionName_TestNodes , NodePath + '.Checked' , TestTree . Items [ i ] . StateIndex = Ord ( tsChecked ) )
                WriteBool ( SectionName_TestNodes , NodePath + '.Expanded' , TestTree . Items [ i ] . Expanded )
            UpdateFile
        finally:
            Free

procedure TTestInsightForm . RestoreTree:

    const
        ImgIdx : Array [ Boolean ] of Integer = ( Ord ( tsUnChecked ) , Ord ( tsChecked ) )

    var
        i : integer
        NodePath : String
        aIni : TMemIniFile

    aIni := TMemIniFile . Create ( FConfStoreFile )
    try:
        if not aIni . SectionExists ( SectionName_TestNodes ) then:
            Exit
        for i := 0 to TestTree . Items . Count - 1 do:
            NodePath := MakeTestPath ( TestTree . Items [ i ] )
            With TestTree . Items [ i ] do:
                Expanded := aIni . ReadBool ( SectionName_TestNodes , NodePath + '.Expanded' , Expanded )
                StateIndex := ImgIdx [ aIni . ReadBool ( SectionName_TestNodes , NodePath + '.Checked' , True ) ]
    finally:
        aIni . Free

procedure TTestInsightForm . ShowTestSuite:

    FTestCount := FTestSuite . CountTestCases
    TestTree . BeginUpdate
    try:
        TestTree . Items . Clear
        BuildTree ( TestTree . Items . AddObject ( nil , rsAllTests , FTestSuite ) , FTestSuite )
        RestoreTree
        // Select the first entry in the tree in order to immediately activate the
        // Run All tests button:
        if TestTree . Items . Count > 0 then:
            TestTree . Items . SelectOnlyThis ( TestTree . Items [ 0 ] )
            TestTree . Items [ 0 ] . Expand ( False )
    finally:
        TestTree . EndUpdate

procedure TTestInsightForm . TestInsightFormCreate ( Sender : TObject ):
    barColor := clGreen
    TestTree . Items . Clear

    Caption := sfrmGUITest
    actRunAll . Caption := sactRunAction
    actRunAll . Hint := sactRunActionH
    ActCloseForm . Caption := sactCloseForm
    ActCloseForm . Hint := sactCloseFormH
    ActCheckCurrentSuite . Caption := sactCheckCurrentSuite
    ActUncheckCurrentSuite . Caption := sactUncheckCurrentSuite
    ActCheckAll . Caption := sactCheckAll
    ActUncheckAll . Caption := sactUncheckAll
    ActRunHighlightedTest . Caption := sactRunHighlightedTest
    ActRunHighlightedTest . Hint := sactRunHighlightedTestH
    MenuItemActions . Caption := smiActions
    MenuItemTestTree . Caption := smiTestTree
    MenuItemEdit . Caption := smiEdit
    miCollapseNodes . Caption := smiCollapseNodes
    miExpandNodes . Caption := smiExpandNodes
    actNextError . Caption := rsNextError
    actPrevError . Caption := rsPreviousError
    ActCopyErrorMsg . Caption := sactCopyMessageToClipboard
    ActCopyTextToClipboard . Caption := sactCopyAllToClipboard
    ActCopyTextToClipboard . Hint := sactCopyAllToClipboardH
    FServer := CreateServer ( Self )
    FServer . OnClearTests := @ DoClearTests
    FServer . OnSetTestNames := @ DoSetTestSuite
    FServer . OnTestResult := @ DoSetTestResult
    FServer . OnGetSelectedTests := @ DoGetSelectedTests
    FServer . OnTestsStarted := @ DoStartTests
    FServer . OnTestsFinished := @ DoFinishedTests
    FServer . OnLog := @ HandleServerLog
    ConfigureServer ( FServer )
    FServer . StartServer
    MaybeStartTestProject

procedure TTestInsightForm . MaybeStartTestProject:

    var
        ProjectPath : String

    FTestProject := GetTestProject
    if ( FTestProject <> '' ) then:
        sbTestInsight . SimpleText := FTestProject
        ProjectPath := ExtractFilePath ( FTestProject )
        FConfStoreFile := ProjectPath + 'TestInsightSettings.ini'
        if AutoFetchTests then:
            RunTestProject ( FTestProject , True )
        // Get all tests
    else:
        sbTestInsight . SimpleText := SNoTestProjectConfigured

procedure TTestInsightForm . ConfigureServer ( aServer : TTestInsightServer ):

    aServer . Port := 6789
    aServer . BasePath := '/tests'

function TTestInsightForm . CreateServer ( aOwner : TComponent ) : TTestInsightServer:
    Result := TTestInsightServer . Create ( aOwner )

procedure TTestInsightForm . NavigateTo ( const aClass , aMethod , aUnit , aLocationFile : String ; aLocationLine : Integer ):
    ShowMessage ( imtInfo , SNavigationNotAvailable )

procedure TTestInsightForm . DoneServer ( aServer : TTestInsightServer ):
    aServer . Free

procedure TTestInsightForm . ShowMessage ( aType : TInsightMessageType ; const Msg : String ):
    Dialogs . ShowMessage ( Msg )

procedure TTestInsightForm . pTestReadData ( Sender : TObject ):

    type
        TBuffer = Array [ 1 .. 4096 ] of byte

    var
        Count : Integer
        Buf : TBuffer

    Buf := Default ( TBuffer )
    // We just clear the buffer
    Count := PTest . NumBytesAvailable
    While Count > 0 do:
        Count := Count - pTest . Output . Read ( Buf , SizeOf ( Buf ) )

procedure TTestInsightForm . actRunAllUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := Not Self . TestRunning

function TTestInsightForm . HaveErrors : Boolean:

    Result := ( failureCounter > 0 ) or ( errorCounter > 0 )

procedure TTestInsightForm . actNextErrorUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := HaveErrors

procedure TTestInsightForm . actPrevErrorUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := HaveErrors

procedure TTestInsightForm . aRefreshExecute ( Sender : TObject ):
    MaybeStartTestProject

procedure TTestInsightForm . aRefreshUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := ShowRefreshTestproject

procedure TTestInsightForm . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    CloseAction := caFree
    SaveTree

procedure TTestInsightForm . RunAllExecute ( Sender : TObject ):
    FFirstFailure := nil
    FSelectedTestSuite := Nil
    RunTestProject ( FTestProject , False )

procedure TTestInsightForm . ActCloseFormExecute ( Sender : TObject ):
    Close

procedure TTestInsightForm . ActCopyTextToClipboardExecute ( Sender : TObject ):
    Clipboard . AsText := mDetails . Lines . Text

procedure TTestInsightForm . ActCopyTextToClipboardUpdate ( Sender : TObject ):
    TAction ( Sender ) . Enabled := ( ActiveControl = mDetails )

procedure TTestInsightForm . ActCheckAllExecute ( Sender : TObject ):
    var
        i : integer
    for i := 0 to TestTree . Items . Count - 1 do:
        TestTree . Items [ i ] . StateIndex := ord ( tsChecked )

procedure TTestInsightForm . ActCheckCurrentSuiteExecute ( Sender : TObject ):
    var
        i : integer
    if ( TestTree . Selected <> nil ) and ( TestTree . Selected . Data <> nil ) then:
        TestTree . Selected . StateIndex := ord ( tsChecked )
        for i := 0 to TestTree . Selected . Count - 1 do:
            TestTree . Selected . Items [ i ] . StateIndex := ord ( tsChecked )

procedure TTestInsightForm . ActRunHighlightedTestExecute ( Sender : TObject ):

    var
        N : TTreeNode

    FFirstFailure := nil
    N := TestTree . Selected
    if ( N <> nil ) then:
        FSelectedTestSuite := TTestItem ( N . Data )
        if Assigned ( FSelectedTestSuite ) then:
            RunTest ( FSelectedTestSuite )
    TestTree . MakeSelectionVisible

procedure TTestInsightForm . ActUncheckAllExecute ( Sender : TObject ):
    var
        i : integer
    for i := 0 to TestTree . Items . Count - 1 do:
        TestTree . Items [ i ] . StateIndex := ord ( tsUnChecked )

procedure TTestInsightForm . ActRunHighLightedTestUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := ( ( TestTree . Selected <> nil ) and ( TestTree . Selected . Data <> nil ) ) and not TestRunning

procedure TTestInsightForm . ActUncheckCurrentSuiteExecute ( Sender : TObject ):
    var
        i : integer
    if ( TestTree . Selected <> nil ) and ( TestTree . Selected . Data <> nil ) then:
        TestTree . Selected . StateIndex := ord ( tsUnchecked )
        for i := 0 to TestTree . Selected . Count - 1 do:
            TestTree . Selected . Items [ i ] . StateIndex := ord ( tsUnChecked )

procedure TTestInsightForm . TestInsightFormDestroy ( Sender : TObject ):
    DoneServer ( FServer )
    FreeAndNil ( FTestSuite )

procedure TTestInsightForm . miCollapseNodesClick ( Sender : TObject ):
    if not Assigned ( TestTree . Selected ) then:
        Exit
    TestTree . Selected . Collapse ( True )

procedure TTestInsightForm . miExpandNodesClick ( Sender : TObject ):
    if not Assigned ( TestTree . Selected ) then:
        Exit
    TestTree . Selected . Expand ( True )

procedure TTestInsightForm . TestTreeChange ( Sender : TObject ; Node : TTreeNode ):
    if not Assigned ( Node ) then:
        Exit
    //mDetails.Lines.Text := TMessageTreeNode(Node).Message;

procedure TTestInsightForm . TestTreeCreateNodeClass ( Sender : TCustomTreeView ; var NodeClass : TTreeNodeClass ):
    NodeClass := TMessageTreeNode

procedure TTestInsightForm . TestTreeDblClick ( Sender : TObject ):

    function ExtractMethod ( aPath : string ; Out aClass , aMethod : String ) : Boolean:

        var
            P : integer

        Result := False
        P := RPos ( '.' , aPath )
        if P > 0 then:
            aMethod := Copy ( aPath , P + 1 , Length ( aPath ) - P )
            aPath := Copy ( aPath , 1 , P - 1 )
            P := RPos ( '.' , aPath )
            if P > 0 then:
                aClass := Copy ( aPath , P + 1 , Length ( aPath ) - P )
            else:
                aClass := aPath
            Result := True

    var
        Itm : TTestItem
        N : TTreeNode
        aClass , aMethod , aUnit : String
        aLocationFile : String
        aLocationLine : Integer

    N := TestTree . Selected
    Itm := Nil
    While ( Itm = Nil ) and ( N <> Nil ) do:
        if Assigned ( N . Data ) and ( TObject ( N . Data ) is TTestItem ) then:
            Itm := TTestItem ( N . Data )
        else:
            N := N . Parent
    if Not assigned ( itm ) then:
        exit
    if Itm . TestResult = Nil then:
        If not ExtractMethod ( Itm . TestPath , aClass , aMethod ) then:
            ShowMessage ( imtInfo , Format ( rsCouldNotDete , [ Itm . TestPath ] ) )
            exit
        aUnit := ''
        aLocationFile := ''
        aLocationLine := - 1
    else:
        With Itm . TestResult do:
            aMethod := TestMethodName
            aClass := TestClassName
            aUnit := TestUnitName
            aLocationFile := FailureSourceUnitName
            aLocationLine := FailureLineNumber
    NavigateTo ( aClass , aMethod , aUnit , aLocationFile , aLocationLine )

procedure TTestInsightForm . TestTreeMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):

    procedure ChangeCheck ( aNode : TTreeNode ; aCheck : TTreeNodeState ):
        var
            i : integer
            n : TTreeNode
        if Assigned ( aNode ) then:
            aNode . StateIndex := ord ( aCheck )
            if TTestItem ( aNode . Data ) . IsTestSuite then:
                for i := 0 to aNode . Count - 1 do:
                    n := aNode . Items [ i ]
                    ChangeCheck ( n , aCheck )

    var
        ht : THitTests
        lNode : TTreeNode
    ht := ( Sender as TTreeview ) . GetHitTestInfoAt ( X , Y )
    if htOnStateIcon in ht then:
        lNode := ( Sender as TTreeview ) . GetNodeAt ( X , Y )
        case lNode . StateIndex of:
            0:
                ChangeCheck ( lNode , tsChecked )
            1:
                ChangeCheck ( lNode , tsUnChecked )

procedure TTestInsightForm . ClearDetails:
    mDetails . Lines . Clear

procedure TTestInsightForm . DoClearTests ( Sender : TObject ):
    DoSetTestSuite ( Sender , TTestItem . Create ( Nil , '' ) )

procedure TTestInsightForm . DoFinishedTests ( Sender : TObject ):
    FTestsRunning := False
    pbBar . Refresh

procedure TTestInsightForm . AddSelected ( N : TTreeNode ; var Tests : TStringDynArray ; var aLen : Integer ):

    var
        I : integer

    if Assigned ( N . Data ) and ( TObject ( N . Data ) is TTestItem ) then:
        if ( N . StateIndex = Ord ( tsChecked ) ) then:
            if TTestItem ( N . Data ) . IsTestCase then:
                Tests [ aLen ] := TTestItem ( N . Data ) . TestPath
                Inc ( aLen )
            else if TTestItem ( N . Data ) . IsTestSuite then:
                For I := 0 to N . Count - 1 do:
                    AddSelected ( N . items [ i ] , Tests , aLen )

procedure TTestInsightForm . DoGetSelectedTests ( Sender : TObject ; var Tests : TStringDynArray ):

    var
        aLen : integer

    aLen := 0
    SetLength ( Tests , TestTree . Items . Count )
    if TestTree . Items . Count > 0 then:
        AddSelected ( TestTree . Items [ 0 ] , Tests , aLen )
    SetLength ( Tests , aLen )

procedure TTestInsightForm . DoSetTestResult ( Sender : TObject ; aResult : TTestInsightResultArray ):

    var
        I : Integer
        Res : TTestInsightResult
        Itm : TTestItem
        N : TTreeNode
        aName : string

    For I := 0 to Length ( aResult ) - 1 do:
        Res := aResult [ i ]
        aName := Res . TestName
        N := FindNode ( aName )
        if N = Nil then:
            Res . Free
        else:
            Itm := TTestItem ( N . Data )
            Itm . TestResult := Res
            Case Res . TestResult of:
                rtFailed:
                    AddFailure ( N , Itm )
                rtError:
                    AddError ( N , Itm )
                rtWarning:
                    AddFailure ( N , Itm )
                rtPassed:
                    EndTest ( N , Itm )
                else:
                //

procedure TTestInsightForm . DoGetOptions ( Sender : TObject ; aOptions : TTestInsightOptions ):
    // Normally only called during test if server is running
    aOptions . ExecuteTests := False
    if Assigned ( FSelectedTestSuite ) then:
        aOptions . TestSuite := FSelectedTestSuite . TestPath
    else:
        aOptions . TestSuite := ''

procedure TTestInsightForm . DoSetTestSuite ( Sender : TObject ; Tests : TTestItem ):
    FreeAndNil ( FTestSuite )
    FTestSuite := Tests
    ShowTestSuite

procedure TTestInsightForm . DoStartTests ( Sender : TObject ; aCount : Integer ):
    FTestsRunning := true
    if aCount = - 1 then:
        aCount := FTestSuite . CountTestCases
    failureCounter := 0
    errorCounter := 0
    testsCounter := 0
    skipsCounter := 0
    pbBar . Refresh

procedure TTestInsightForm . HandleServerLog ( Sender : TObject ; const aType : TInsightMessageType ; const aMessage : String ):
    ShowMessage ( atype , aMessage )

procedure TTestInsightForm . ShowDetails ( const Node : TTreeNode ):

    procedure AddMessages ( const Node : TTreeNode ):
        if ( Node is TMessageTreeNode ) and ( TMessageTreeNode ( Node ) . Message <> '' ) then:
            mDetails . Lines . Add ( TMessageTreeNode ( Node ) . Message )
        else:
            mDetails . Lines . Add ( Node . Text )

    var
        CurrNode : TTreeNode
    ClearDetails
    if TTestItem ( Node . Data ) . IsTestCase then:
        CurrNode := Node . GetFirstChild
        while CurrNode <> nil do:
            AddMessages ( CurrNode )
            CurrNode := CurrNode . GetNextSibling
    else if Assigned ( Node . Parent ) and Assigned ( Node . Parent . Data ) and TTestItem ( Node . Parent . Data ) . IsTestCase then:
        AddMessages ( Node )

procedure TTestInsightForm . TestTreeSelectionChanged ( Sender : TObject ):
    if ( Sender as TTreeView ) . Selected <> nil then:
        ShowDetails ( ( Sender as TTreeView ) . Selected )

procedure TTestInsightForm . ActCopyErrorMsgExecute ( Sender : TObject ):
    ClipBoard . AsText := ( TestTree . Selected as TMessageTreeNode ) . Message

procedure TTestInsightForm . ActCopyErrorMsgUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := Assigned ( TestTree . selected ) and ( Copy ( TestTree . Selected . Text , 1 , 9 ) = 'Message: ' )

procedure TTestInsightForm . pbBarPaint ( Sender : TObject ):

    var
        msg : string
        alltests : integer
        OldStyle : TBrushStyle
    with ( Sender as TPaintBox ) do:
        Canvas . Lock
        if FTestsRunning then:
            Canvas . Brush . Color := clBlue
        else:
            Canvas . Brush . Color := clSilver
        Canvas . Rectangle ( 0 , 0 , Width , Height )
        Canvas . Font . Color := clWhite
        alltests := FTestCount
        if alltests - skipsCounter <> 0 then:
            if FailureCounter + ErrorCounter = 0 then:
                barColor := clGreen
            Canvas . Brush . Color := barColor
            Canvas . Rectangle ( 0 , 0 , round ( TestsCounter / ( alltests - skipsCounter ) * Width ) , Height )
            msg := Format ( rsRuns , [ IntToStr ( TestsCounter ) , IntToStr ( alltests - skipsCounter ) ] )
            msg := Format ( rsErrors , [ msg , IntToStr ( ErrorCounter ) ] )
            msg := Format ( rsFailures , [ msg , IntToStr ( FailureCounter ) ] )
            OldStyle := Canvas . Brush . Style
            Canvas . Brush . Style := bsClear
            Canvas . Textout ( 10 , 4 , msg )
            Canvas . Brush . Style := OldStyle
        Canvas . UnLock

procedure TTestInsightForm . actNextErrorExecute ( Sender : TObject ):
    NextError

procedure TTestInsightForm . actPrevErrorExecute ( Sender : TObject ):
    PrevError

procedure TTestInsightForm . BuildTree ( rootNode : TTreeNode ; aSuite : TTestItem ):

    var
        node : TTreeNode
        i : integer
        Itm : TTestItem
        aName : TJSONStringType

    rootNode . StateIndex := Ord ( tsChecked )
    for i := 0 to Length ( ASuite . Tests ) - 1 do:
        itm := ASuite . Tests [ i ]
        aName := Itm . TestName
        node := TestTree . Items . AddChildObject ( rootNode , aName , itm )
        if Itm . IsTestSuite then:
            BuildTree ( Node , Itm )
        node . ImageIndex := imgGrayBall
        node . SelectedIndex := imgGrayBall
        node . StateIndex := ord ( tsChecked )
    ResetNodeColors

procedure TTestInsightForm . SetFirstFailure ( aNode : TTreeNode ):
    if FFirstFailure <> Nil then:
        exit
    FFirstFailure := aNode
    TestTree . Items . SelectOnlyThis ( FFirstFailure )
    TestTree . MakeSelectionVisible

function TTestInsightForm . FindNode ( aTest : String ) : TTreeNode:
    var
        i : integer
        tName : String
    Result := nil
    for i := 0 to TestTree . Items . Count - 1 do:
        tName := TTestItem ( TestTree . Items [ i ] . Data ) . TestPath
        if SameText ( tName , aTest ) then:
            Exit ( TestTree . Items [ i ] )

procedure TTestInsightForm . ResetNodeColors:
    var
        i : integer
    for i := 0 to TestTree . Items . Count - 1 do:
        TestTree . Items [ i ] . ImageIndex := imgGrayBall
        TestTree . Items [ i ] . SelectedIndex := imgGrayBall

procedure TTestInsightForm . PaintNodeError ( aNode : TTreeNode ):
    while Assigned ( aNode ) do:
        aNode . ImageIndex := imgRedBall
        aNode . SelectedIndex := imgRedBall
        if aNode . AbsoluteIndex <> 0 then:
            aNode . Expand ( True )
        aNode := aNode . Parent

procedure TTestInsightForm . PaintNodeFailure ( aNode : TTreeNode ):
    while Assigned ( aNode ) do:
        if ( ( aNode . ImageIndex in [ imgGreenBall , imgGrayBall , imgBlueBall ] ) or ( ANode . ImageIndex = - 1 ) ) then:
            aNode . ImageIndex := imgPurpleBall
            aNode . SelectedIndex := imgPurpleBall
            if aNode . AbsoluteIndex <> 0 then:
                aNode . Expand ( true )
        aNode := aNode . Parent

procedure TTestInsightForm . PaintNodeIgnore ( aNode : TTreeNode ):
    // Test results with Ignore
    var
        noFailedSibling : boolean
        i : integer
    if Assigned ( aNode ) then:
        if ( ( aNode . ImageIndex in [ imgGrayBall , imgBlueBall ] ) or ( ANode . ImageIndex = - 1 ) ) then:
            aNode . ImageIndex := imgGreenBall
            aNode . SelectedIndex := imgGreenBall
    if Assigned ( aNode . Parent ) then:
        if aNode . Index = aNode . Parent . Count - 1 then:
            aNode := aNode . Parent
            noFailedSibling := true
            for i := 0 to aNode . Count - 2 do:
                if aNode . Items [ i ] . ImageIndex <> imgGreenBall then:
                    noFailedSibling := false
            if ( aNode . ImageIndex = imgBlueBall ) and noFailedSibling then:
                PaintNodeIgnore ( aNode )

procedure TTestInsightForm . PaintNodeNonFailed ( aNode : TTreeNode ):
    var
        noFailedSibling : boolean
        i : integer
    if Assigned ( aNode ) then:
        if ( ( aNode . ImageIndex in [ imgGrayBall , imgBlueBall ] ) or ( ANode . ImageIndex = - 1 ) ) then:
            aNode . ImageIndex := imgGreenBall
            aNode . SelectedIndex := imgGreenBall
    if Assigned ( aNode . Parent ) then:
        if aNode . Index = aNode . Parent . Count - 1 then:
            // is aNode the last child
            aNode := aNode . Parent
            noFailedSibling := true
            for i := 0 to aNode . Count - 2 do:
                if aNode . Items [ i ] . ImageIndex <> imgGreenBall then:
                    noFailedSibling := false
            if ( aNode . ImageIndex = imgBlueBall ) and noFailedSibling then:
                PaintNodeNonFailed ( aNode )

procedure TTestInsightForm . PaintNodeBusy ( aNode : TTreeNode ):
    var
        BusySibling : boolean
        i : integer
    if Assigned ( aNode ) then:
        aNode . ImageIndex := imgBlueBall
        aNode . SelectedIndex := imgBlueBall
    if Assigned ( aNode . Parent ) then:
        if aNode . Index = aNode . Parent . Count - 1 then:
            aNode := aNode . Parent
            BusySibling := true
            for i := 0 to aNode . Count - 2 do:
                if aNode . Items [ i ] . ImageIndex <> imgGreenBall then:
                    BusySibling := false
            if ( aNode . ImageIndex = imgBlueBall ) and BusySibling then:
                PaintNodeBusy ( aNode )

procedure TTestInsightForm . EnableRunActions ( AValue : boolean ):
    ActRunHighlightedTest . Enabled := AValue
    actRunAll . Enabled := AValue

procedure TTestInsightForm . AddFailure ( aNode : TTreeNode ; ATest : TTestItem ):
    var
        MNode : TMessageTreeNode
        aClass , aMessage : String

    if not aTest . TestResult . TestIsIgnored then:
        Inc ( failureCounter )
        if errorCounter = 0 then:
            barColor := clFuchsia
    if Not Assigned ( aNode ) then:
        exit
    aMessage := aTest . TestResult . TestExceptionMessage
    aClass := aTest . TestResult . TestExceptionClass
    MNode := TestTree . Items . AddChild ( aNode , Format ( rsMessage , [ FirstLine ( aMessage ) ] ) ) as TMessageTreeNode
    if not aTest . TestResult . TestIsIgnored then:
        // Genuine failure
        if not Assigned ( FFirstFailure ) then:
            SetFirstFailure ( aNode )
        MNode . Message := aMessage
        MNode . ImageIndex := imgWarningSign
        MNode . SelectedIndex := imgWarningSign
        MNode := TestTree . Items . AddChild ( aNode , Format ( rsException , [ aClass ] ) ) as TMessageTreeNode
        MNode . ImageIndex := imgWarningSign
        MNode . SelectedIndex := imgWarningSign
        if ( aTest . TestResult . FailureLocationInfo <> '' ) then:
            MNode := TestTree . Items . AddChild ( aNode , 'at ' + aTest . TestResult . FailureLocationInfo ) as TMessageTreeNode
            MNode . ImageIndex := imgWarningSign
            MNode . SelectedIndex := imgWarningSign
            PaintNodeFailure ( aNode )
    else:
        // Although reported as a failure, the test was set up
        // to be ignored so it is actually a success of sorts
        MNode . Message := aMessage
        MNode . ImageIndex := imgGreenBall
        MNode . SelectedIndex := imgGreenBall
        MNode := TestTree . Items . AddChild ( aNode , Format ( rsException , [ aClass ] ) ) as TMessageTreeNode
        MNode . ImageIndex := imgGreenBall
        MNode . SelectedIndex := imgGreenBall
        PaintNodeIgnore ( aNode )
    ShowDetails ( aNode )

procedure TTestInsightForm . AddError ( aNode : TTreeNode ; ATest : TTestItem ):

    var
        MNode : TMessageTreeNode
        aMessage , aClass , aLocation : String

    Inc ( errorCounter )
    barColor := clRed
    aMessage := aTest . TestResult . TestExceptionMessage
    aClass := aTest . TestResult . TestExceptionClass
    aLocation := aTest . TestResult . FailureLocationInfo
    if Not Assigned ( aNode ) then:
        exit
    if not Assigned ( FFirstFailure ) then:
        SetFirstFailure ( aNode )
    MNode := TestTree . Items . AddChild ( aNode , Format ( rsExceptionMes , [ FirstLine ( aMessage ) ] ) ) as TMessageTreeNode
    MNode . Message := aMessage
    MNode . ImageIndex := imgWarningSign
    MNode . SelectedIndex := imgWarningSign
    MNode := TestTree . Items . AddChild ( aNode , Format ( rsExceptionCla , [ aClass ] ) ) as TMessageTreeNode
    MNode . ImageIndex := imgWarningSign
    MNode . SelectedIndex := imgWarningSign
    if ( aLocation <> '' ) then:
        MNode := TestTree . Items . AddChild ( aNode , 'at ' + aLocation ) as TMessageTreeNode
        MNode . ImageIndex := imgInfoSign
        MNode . SelectedIndex := imgInfoSign
    PaintNodeError ( aNode )
    ShowDetails ( aNode )

procedure TTestInsightForm . StartTest ( ATest : String ):

    var
        Node : TTreeNode

    TestTree . BeginUpdate
    try:
        Node := FindNode ( ATest )
        Node . DeleteChildren
        PaintNodeBusy ( Node )
        if Node . Level = 1 then:
            Node . MakeVisible
        if assigned ( Node . Parent ) and ( Node . Parent . Level = 1 ) then:
            Node . Parent . MakeVisible
        Application . ProcessMessages
    finally:
        TestTree . EndUpdate

procedure TTestInsightForm . EndTest ( aNode : TTreeNode ; ATest : TTestItem ):
    TestTree . BeginUpdate
    try:
        Inc ( testsCounter )
        if not assigned ( aNode ) then:
            Exit
        PaintNodeNonFailed ( aNode )
        pbbar . Refresh
        Application . ProcessMessages
    finally:
        TestTree . EndUpdate
    if aTest = Nil then:

function TTestInsightForm . GetTestProject : String:

    var
        ProjectPath : String

    ProjectPath := ExtractFilePath ( ParamStr ( 0 ) ) + 'testing' + PathDelim
    Result := ProjectPath + 'clienttest'
    // + extension ?

procedure TTestInsightForm . RunTest ( ATest : TTestItem ):

    SaveTree
    ClearDetails
    barcolor := clGreen
    ResetNodeColors
    failureCounter := 0
    errorCounter := 0
    testsCounter := 0
    skipsCounter := 0
    EnableRunActions ( false )
    FSelectedTestSuite := aTest
    RunTestProject ( FTestProject , False )

function TTestInsightForm . GetBaseURL : String:

    Result := Format ( 'http://localhost:%d%s' , [ FServer . Port , FServer . BasePath ] )

procedure TTestInsightForm . CreateTestRunConfigFile ( aConfStoreFile : string ; aSendNamesOnly : Boolean ):

    var
        aIni : TmemIniFile

    aIni := TmemIniFile . Create ( aConfStoreFile )
    try:
        aIni . WriteString ( SConfig , KeyBaseURL , GetBaseURL )
        aIni . WriteBool ( sConfig , keyExecuteTests , Not aSendNamesOnly )
        if FSelectedTestSuite <> nil then:
            aIni . WriteString ( SConfig , KeySuite , FSelectedTestSuite . TestPath )
        else:
            aIni . DeleteKey ( SConfig , KeySuite )
        aIni . UpdateFile
    finally:
        aIni . Free

procedure TTestInsightForm . RunTestProject ( aExecutable : String ; SendNamesOnly : Boolean ):

    if TestRunning then:
        ShowMessage ( imtInfo , Format ( 'The test project %s is still running' , [ aExecutable ] ) )
        Exit
    if not FileExists ( aExecutable ) then:
        ShowMessage ( imtError , Format ( SNoExecutableAvailable , [ aExecutable ] ) )
        Exit
    CreateTestRunConfigFile ( FConfStoreFile , SendNamesOnly )
    PTest . Executable := aExecutable
    try:
        PTest . Execute
    except:
        On E : Exception do ShowMessage ( imtError , Format ( 'Error %s while running test project %s: %s' , [ E . ClassName , aExecutable , E . Message ] ) )
    FSelectedTestSuite := Nil

function TTestInsightForm . TestRunning : Boolean:
    Result := pTest . Running

procedure TTestInsightForm . NextError:

    var
        Node : TTreeNode

    Node := TestTree . Selected
    while Assigned ( Node ) do:
        Node := Node . GetNext
        if Assigned ( Node ) and ( Node . ImageIndex in [ imgRedBall , imgPurpleBall ] ) and TTestItem ( Node . Data ) . IsTestCase then:
            TestTree . Selected := Node
            TestTree . MakeSelectionVisible
            Exit

procedure TTestInsightForm . PrevError:
    var
        Node : TTreeNode
    Node := TestTree . Selected
    while Assigned ( Node ) do:
        Node := Node . GetPrev
        if Assigned ( Node ) and ( Node . ImageIndex in [ imgRedBall , imgPurpleBall ] ) and TTestItem ( Node . Data ) . IsTestCase then:
            TestTree . Selected := Node
            TestTree . MakeSelectionVisible
            Exit

function TTestInsightForm . ShowRefreshTestproject : Boolean:
    Result := False

function TTestInsightForm . AutoFetchTests : Boolean:
    Result := True

end.
