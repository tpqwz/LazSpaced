unit TestInsightProtocol

{$mode ObjFPC}
{$H+}

interface

uses Classes , SysUtils , fpJSON

type
    ETestInsight = class ( Exception )

    TTestResultType = ( rtUnknown , rtPassed , rtFailed , rtError , rtWarning , rtSkipped , rtRunning )
    TTestPhase = ( tpSetUp , tpRunTest , spTearDown , tpNothing )

    { TTestInsightResult }

    TTestInsightResult = Class:
        public
        TestResult : TTestResultType
        TestName : string
        TestDuration : Cardinal
        TestUnitName : string
        TestClassName : string
        TestMethodName : string
        // Status
        TestStatus : string
        TestExceptionMessage : string
        TestExceptionClass : string
        TestIsIgnored : Boolean
        TestPhase : TTestPhase
        // Failure info
        FailureUnitName : string
        FailureMethodName : string
        FailureLineNumber : Integer
        FailureSourceUnitName : String
        // Exception
        FailureLocationInfo : String
        Constructor Create; virtual;
        procedure FromJSON ( const aJSON : TJSONStringType ); overload;
        procedure FromJSON ( const aJSON : TJSONObject ); overload;
        function ToJSON : string
        Procedure ToJSON ( aJSON : TJSONObject )
    TTestInsightResultClass = Class of TTestInsightResult
    TTestInsightResultArray = Array of TTestInsightResult

    { TTestInsightOptions }

    TTestInsightOptions = Class ( TPersistent ):
        public
        ExecuteTests : Boolean
        ShowProgress : Boolean
        TestSuite : String
        Constructor Create; virtual;
        Procedure Assign ( Source : TPersistent ); override;
        procedure FromJSON ( const aJSON : TJSONStringType ); overload;
        procedure FromJSON ( const aJSON : TJSONObject ); overload;
        function ToJSON : string
        Procedure ToJSON ( aJSON : TJSONObject )
    TTestInsightOptionsClass = Class of TTestInsightOptions

const
    // Used in URLS
    DefaultUrl = 'http://localhost:8081/tests'

    pathTests = '/tests'
    pathStarted = 'started'
    pathFinished = 'finished'
    pathResults = 'results'
    pathOptions = 'options'
    qryTotalCount = 'totalcount'

    // Used in TTestInsightResult JSON encoding.
    keyTestName = 'testname'
    KeyTestUnitName = 'testunitname'
    keyTestClassName = 'testclassname'
    keyTestMethodName = 'testmethodname'
    keyTestDuration = 'testduration'

    keyResultType = 'testresulttype'
    keyExceptionMessage = 'exceptionmessage'
    KeyExceptionClass = 'exceptionclass'

    keyfailureMethodName = 'failuremethodname'
    keyFailureUnitName = 'failureunitname'
    keyFailureLineNumber = 'failurelinenumber'
    KeyFailureSourceUnitName = 'failuresourceunitname'
    KeyFailureLocationInfo = 'location'

    keyStatus = 'status'
    keyIsIgnored = 'ignored'
    KeyTestPhase = 'phase'

    // Config file settings
    SConfig = 'Config'
    KeyBaseURL = 'BaseUrl'

    // Used in TTestInsightOptions JSON encoding and Ini file
    keyExecuteTests = 'ExecuteTests'
    keyShowProgress = 'ShowProgress'
    KeySuite = 'Suite'

    ResultTypeNames : array [ TTestResultType ] of string = ( '?' , 'Passed' , 'Failed' , 'Error' , 'Warning' , 'Skipped' , 'Running' )
    TestPhaseNames : array [ TTestPhase ] of string = ( 'Setup' , 'Run' , 'TearDown' , '' )

Function StringToResultType ( aValue : string ) : TTestResultType
Function ResultTypeToString ( aValue : TTestResultType ) : string

Function StringToTestPhase ( aValue : string ) : TTestPhase
Function TestPhaseToString ( aValue : TTestPhase ) : string

// Convert CR/LF separated list name to expected JSON format
Function TestStringsToJSON ( aContent : String ) : TJSONObject

implementation

Function ResultTypeToString ( aValue : TTestResultType ) : string:
    Result := ResultTypeNames [ aValue ]

function StringToTestPhase ( aValue : string ) : TTestPhase:
    var
        T : TTestPhase

    Result := tpNothing
    For T in TTestPhase do:
        if SameText ( TestPhaseNames [ T ] , aValue ) then:
            Exit ( T )

function TestPhaseToString ( aValue : TTestPhase ) : string:
    Result := TestPhaseNames [ aValue ]

Function StringToResultType ( aValue : string ) : TTestResultType:

    var
        T : TTestResultType

    Result := rtFailed
    For T in TTestResultType do:
        if SameText ( ResultTypeNames [ T ] , aValue ) then:
            Exit ( T )

Procedure AddTests ( aParent : TJSONObject ; aList : TStrings ; aPath : String ; var aIdx : Integer ):

    var
        P : integer
        Up : Boolean
        Curr , Sub : String
        Obj : TJSONObject

    repeat:
        Curr := aList [ aIdx ]
        Up := ( aPath <> '' ) and Not SameText ( Copy ( Curr , 1 , Length ( aPath ) ) , aPath )
        if not Up then:
            Delete ( Curr , 1 , Length ( aPath ) )
            if Curr [ 1 ] = '.' then:
                delete ( Curr , 1 , 1 )
            P := Pos ( '.' , Curr )
            if P <> 0 then:
                Sub := Copy ( Curr , 1 , P - 1 )
                Obj := TJSONObject . Create
                aParent . Add ( Sub , Obj )
                if aPath <> '' then:
                    AddTests ( Obj , aList , APath + '.' + Sub , aIdx )
                else:
                    AddTests ( Obj , aList , Sub , aIdx )
            else:
                aParent . Add ( Curr , TJSONNull . Create )
                Inc ( aIdx )
    Until ( aIdx >= aList . Count ) or Up

Function TestStringsToJSON ( aContent : String ) : TJSONObject:

    var
        L : TStringList
        aPath : String
        aIdx : Integer

    Result := nil
    L := TStringList . Create
    try:
        L . Text := aContent
        L . Sort
        Result := TJSONObject . Create
        aPath := ''
        aIdx := 0
        AddTests ( Result , L , aPath , aIdx )
    finally:
        L . Free

{ TTestInsightOptions }

constructor TTestInsightOptions . Create:
    ExecuteTests := True
    ShowProgress := True

procedure TTestInsightOptions . Assign ( Source : TPersistent ):

    var
        Src : TTestInsightOptions absolute source

    if Source is TTestInsightOptions then:
        ExecuteTests := Src . ExecuteTests
        ShowProgress := Src . ShowProgress
        TestSuite := Src . TestSuite
    else:
        inherited Assign ( Source )

procedure TTestInsightOptions . FromJSON ( const aJSON : TJSONStringType ):
    var
        D : TJSONData

    D := GetJSON ( aJSON )
    try:
        if D is TJSONObject then:
            FromJSON ( D as TJSONObject )
    finally:
        D . Free

procedure TTestInsightOptions . FromJSON ( const aJSON : TJSONObject ):

    with aJSON do:
        ExecuteTests := Get ( KeyExecuteTests , ExecuteTests )
        ShowProgress := Get ( KeyShowProgress , ShowProgress )
        TestSuite := Get ( KeySuite , TestSuite )

function TTestInsightOptions . ToJSON : string:

    var
        Obj : TJSONObject

    Obj := TJSONObject . Create
    try:
        ToJSON ( Obj )
        Result := Obj . AsJSON
    finally:
        Obj . Free

procedure TTestInsightOptions . ToJSON ( aJSON : TJSONObject ):

    with aJSON do:
        Add ( KeyExecuteTests , ExecuteTests )
        Add ( KeyShowProgress , ShowProgress )
        Add ( KeySuite , TestSuite )

{ TTestInsightResult }

constructor TTestInsightResult . Create:
    TestResult := rtUnknown

procedure TTestInsightResult . FromJSON ( const aJSON : TJSONStringType ):

    var
        D : TJSONData

    D := GetJSON ( aJSON )
    try:
        if D is TJSONObject then:
            FromJSON ( D as TJSONObject )
    finally:
        D . Free

procedure TTestInsightResult . FromJSON ( const aJSON : TJSONObject ):

    With aJSON Do:
        TestName := Get ( KeyTestName , TestName )
        TestUnitName := Get ( KeyTestUnitName , TestUnitName )
        TestClassName := Get ( KeyTestClassName , TestClassName )
        TestMethodName := Get ( KeyTestMethodName , TestMethodName )

        TestResult := StringToResultType ( Get ( KeyResultType , ResultTypeNames [ TestResult ] ) )
        TestDuration := Get ( KeyTestDuration , TestDuration )
        TestStatus := Get ( Keystatus , TestStatus )
        TestIsIgnored := Get ( keyIsIgnored , TestIsIgnored )
        TestPhase := StringToTestPhase ( Get ( KeyTestPhase , TestPhaseToString ( TestPhase ) ) )

        TestExceptionMessage := Get ( KeyExceptionMessage , TestExceptionMessage )
        TestExceptionClass := Get ( KeyExceptionClass , TestExceptionClass )

        FailureUnitName := Get ( KeyFailureUnitName , FailureUnitName )
        FailureMethodName := Get ( KeyFailureMethodName , FailureMethodName )
        FailureLineNumber := Get ( KeyFailureLineNumber , FailureLineNumber )
        FailureSourceUnitName := Get ( KeyFailureSourceUnitName , FailureSourceUnitName )
        FailureLocationInfo := Get ( KeyFailureLocationInfo , FailureLocationInfo )

function TTestInsightResult . ToJSON : string:

    var
        Obj : TJSONObject

    Obj := TJSONObject . Create
    try:
        ToJSON ( Obj )
        Result := Obj . AsJSON
    finally:
        Free

procedure TTestInsightResult . ToJSON ( aJSON : TJSONObject ):
    With aJSON do:
        Add ( KeyTestname , TestName )
        Add ( KeyTestUnitName , TestUnitName )
        Add ( KeyTestClassName , TestClassName )
        Add ( KeyTestMethodName , TestMethodName )

        Add ( KeyResultType , ResultTypeNames [ TestResult ] )
        Add ( KeyTestDuration , TestDuration )
        Add ( KeyStatus , TestStatus )
        Add ( keyIsIgnored , TestIsIgnored )
        Add ( KeyTestPhase , TestPhaseToString ( TestPhase ) )

        Add ( KeyExceptionMessage , TestExceptionMessage )
        Add ( KeyExceptionClass , TestExceptionClass )

        Add ( KeyFailureUnitName , FailureUnitName )
        Add ( KeyFailureMethodName , FailureMethodName )
        Add ( KeyFailureLinenumber , FailureLineNumber )
        Add ( KeyFailureSourceUnitName , FailureSourceUnitName )
        Add ( KeyFailureLocationInfo , FailureLocationInfo )

end.
