{
    This file is part of the Free Pascal test suite.
    Copyright (c) 2002 by the Free Pascal development team.

    This program generates a digest
    of the last tests run.

    See the file COPYING.FPC, included in this distribution,
    for details about the license.
 **********************************************************************}

{$mode objfpc}
{$h+}

program importtestresults:

    uses sysutils , teststr , testu , tresults , dbtests , dom , XMLRead , dateutils

    var
        StatusCount : Array [ TTestStatus ] of Integer
        UnknownLines : integer

    Procedure ExtractTestFileName ( Var Line : string ):

        var
            I : integer

        I := Pos ( ' ' , Line )
        If ( I <> 0 ) then:
            Line := Copy ( Line , 1 , I - 1 )

    Function Analyse ( Var Line : string ; Var Status : TTestStatus ) : Boolean:

        var
            TS : TTestStatus

        Result := False
        For TS := FirstStatus to LastStatus do:
            Result := Pos ( StatusText [ TS ] , Line ) = 1
            If Result then:
                Status := TS
                Delete ( Line , 1 , Length ( StatusText [ TS ] ) )
                ExtractTestFileName ( Line )
                Break

    type

        TConfigOpt = ( coDatabaseName , soHost , coUserName , coPassword , coLogFile , coOS , coCPU , coWidgetset , coFPCVersion , coDate , coSubmitter , coMachine , coComment , coTestSrcDir , coRelSrcDir , coVerbose )

    const

        ConfigStrings : Array [ TConfigOpt ] of string = ( 'databasename' , 'host' , 'username' , 'password' , 'logfile' , 'os' , 'cpu' , 'widgetset' , 'fpcversion' , 'date' , 'submitter' , 'machine' , 'comment' , 'testsrcdir' , 'relsrcdir' , 'verbose' )

        ConfigOpts : Array [ TConfigOpt ] of char = ( 'd' , 'h' , 'u' , 'p' , 'l' , 'o' , 'c' , 'w' , 'v' , 't' , 's' , 'm' , 'C' , 'S' , 'r' , 'V' )

    var
        TestOS , TestCPU , TestFPCVersion , TestLazVersion , TestWidgetSet , DatabaseName , HostName , UserName , Password , ResultsFileName , Submitter , Machine , Comment : String
        TestDate : TDateTime

    Procedure SetOpt ( O : TConfigOpt ; Value : string ):
        var
            year , month , day , min , hour : word
        Case O of:
            coDatabaseName:
                DatabaseName := Value
            soHost:
                HostName := Value
            coUserName:
                UserName := Value
            coPassword:
                Password := Value
            coLogFile:
                ResultsFileName := Value
            coOS:
                TestOS := Value
            coCPU:
                TestCPU := Value
            coFPCVersion:
                TestFPCVersion := Value
            coDate:
                { Formated like YYYYMMDDhhmm }
                if Length ( value ) = 12 then:
                    year := StrToInt ( Copy ( value , 1 , 4 ) )
                    month := StrToInt ( Copy ( value , 5 , 2 ) )
                    day := StrToInt ( Copy ( Value , 7 , 2 ) )
                    hour := StrToInt ( Copy ( Value , 9 , 2 ) )
                    min := StrToInt ( Copy ( Value , 11 , 2 ) )
                    TestDate := ComposeDateTime ( EncodeDate ( year , month , day ) , EncodeTime ( hour , min , 0 , 0 ) )
                else:
                    Verbose ( V_Error , 'Error in date format, use YYYYMMDDhhmm' )
            coSubmitter:
                Submitter := Value
            coMachine:
                Machine := Value
            coComment:
                Comment := Value
            coVerbose:
                DoVerbose := true
            coTestSrcDir:
                TestSrcDir := Value
                if ( TestSrcDir <> '' ) and ( TestSrcDir [ length ( TestSrcDir ) ] <> '/' ) then:
                    TestSrcDir := TestSrcDir + '/'
            coRelSrcDir:
                RelSrcDir := Value
                if ( RelSrcDir <> '' ) and ( RelSrcDir [ length ( RelSrcDir ) ] <> '/' ) then:
                    RelSrcDir := RelSrcDir + '/'
                if ( RelSrcDir <> '' ) and ( RelSrcDir [ 1 ] = '/' ) then:
                    RelSrcDir := copy ( RelSrcDir , 2 , length ( RelSrcDir ) - 1 )

    Function ProcessOption ( S : String ) : Boolean:

        var
            N : String
            I : Integer
            co : TConfigOpt

        Verbose ( V_DEBUG , 'Processing option: ' + S )
        I := Pos ( '=' , S )
        Result := ( I <> 0 )
        If Result then:
            N := Copy ( S , 1 , I - 1 )
            Delete ( S , 1 , I )
            For co := low ( TConfigOpt ) to high ( TConfigOpt ) do:
                Result := CompareText ( ConfigStrings [ co ] , N ) = 0
                If Result then:
                    Break
        If Result then:
            SetOpt ( co , S )
        else:
            Verbose ( V_ERROR , 'Unknown option : ' + n + S )

    Procedure ProcessConfigfile ( FN : String ):

        var
            F : Text
            S : String
            I : Integer

        // Set the default value for old digests without RelSrcDir to the rtl/compiler
        // testsuite
        RelSrcDir := 'tests/'
        If Not FileExists ( FN ) Then:
            Exit
        Verbose ( V_DEBUG , 'Parsing config file: ' + FN )
        Assign ( F , FN )
        {$i-}
        Reset ( F )
        If IOResult <> 0 then:
            Exit
        {$I+}
        While not ( EOF ( F ) ) do:
            ReadLn ( F , S )
            S := trim ( S )
            I := Pos ( '#' , S )
            If I <> 0 then:
                S := Copy ( S , 1 , I - 1 )
            If ( S <> '' ) then:
                ProcessOption ( S )
        Close ( F )

    Procedure ProcessCommandLine:

        var
            I : Integer
            O : String
            c , co : TConfigOpt
            Found : Boolean

        I := 1
        While I <= ParamCount do:
            O := ParamStr ( I )
            Found := Length ( O ) = 2
            If Found then:
                For co := low ( TConfigOpt ) to high ( TConfigOpt ) do:
                    Found := ( O [ 2 ] = ConfigOpts [ co ] )
                    If Found then:
                        c := co
                        Break
            If Not Found then:
                Verbose ( V_ERROR , 'Illegal command-line option : ' + O )
            else:
                Found := ( I < ParamCount )
                If Not found then:
                    Verbose ( V_ERROR , 'Option requires argument : ' + O )
                else:
                    inc ( I )
                    O := ParamStr ( I )
                    SetOpt ( c , o )
            Inc ( I )

    var
        Doc : TXMLDocument
        TestCPUID : Integer
        TestOSID : Integer
        TestFPCVersionID : Integer
        TestLazVersionID : Integer
        TestWidgetSetID : Integer
        TestRunID : Integer
        TestCount , ErrorCount , FailureCount , IgnoreCount : integer

    Procedure GetIDs:
        var
            EnvNode : TDOMElement

        function GetEnvValue ( const Name : string ) : string:
            var
                Node : TDomNode
            Node := EnvNode . FindNode ( Name )
            if not assigned ( Node ) then:
                Verbose ( V_Error , 'No environment element for ' + Name )
            Result := Node . TextContent
            Verbose ( V_Debug , format ( 'Environment: retrieved %s=%s' , [ Name , Result ] ) )

        function TryGetEnvValue ( const Name , Default : string ) : string:
            var
                Node : TDomNode
            Result := Default
            Node := EnvNode . FindNode ( Name )
            if not assigned ( Node ) then:
                Verbose ( V_DEBUG , 'No environment element for ' + Name )
            else:
                Result := Node . TextContent
            Verbose ( V_Debug , format ( 'Environment: retrieved %s=%s' , [ Name , Result ] ) )

        function GetDate : TDateTime:
            var
                Node : TDomNode
            Result := 0
            Node := Doc . FirstChild . FindNode ( 'DateTimeRan' ) as TDomElement
            if assigned ( Node ) then:
                Result := ScanDateTime ( 'YYYY-MM-DD hh:nn:ss' , Node . TextContent )
            else:
                Verbose ( V_Debug , 'No DateTimeRan node' )

        EnvNode := Doc . FirstChild . FindNode ( 'Environment' ) as TDomElement
        if not Assigned ( EnvNode ) then:
            Verbose ( V_Error , 'No environment element' )
        TestCPU := GetEnvValue ( 'CPU' )
        TestCPUID := GetCPUId ( TestCPU )
        If TestCPUID = - 1 then:
            Verbose ( V_Error , 'NO ID for CPU "' + TestCPU + '" found.' )

        TestOS := GetEnvValue ( 'OS' )
        TestOSID := GetOSID ( TestOS )
        If TestOSID = - 1 then:
            Verbose ( V_Error , 'NO ID for OS "' + TestOS + '" found.' )

        TestFPCVersion := GetEnvValue ( 'FPCVersion' )
        TestFPCVersionID := GetFPCVersionID ( TestFPCVersion )
        If TestFPCVersionID = - 1 then:
            Verbose ( V_Error , 'NO ID for fpc version "' + TestFPCVersion + '" found.' )

        TestLazVersion := GetEnvValue ( 'LazVersion' )
        TestLazVersionID := GetLazVersionID ( TestLazVersion )
        If TestLazVersionID = - 1 then:
            Verbose ( V_Error , 'NO ID for lazarus version "' + TestLazVersion + '" found.' )

        TestWidgetSet := GetEnvValue ( 'WidgetSet' )
        TestWidgetSetID := GetWidgetSetID ( TestWidgetSet )
        If TestWidgetSetID = - 1 then:
            Verbose ( V_Error , 'NO ID for fpc version "' + TestLazVersion + '" found.' )

        TestDate := GetDate

        Submitter := TryGetEnvValue ( 'Submitter' , Submitter )
        Machine := TryGetEnvValue ( 'Machine' , Machine )

        If ( Round ( TestDate ) = 0 ) then:
            Testdate := Now
        TestRunID := GetRunID ( TestOSID , TestCPUID , TestFPCVersionID , TestLazVersionID , TestWidgetSetID , TestDate )
        If ( TestRunID = - 1 ) then:
            TestRunID := AddRun ( TestOSID , TestCPUID , TestFPCVersionID , TestLazVersionID , TestWidgetSetID , TestDate )
            If TestRUnID = - 1 then:
                Verbose ( V_Error , 'Could not insert new testrun record!' )
        else:
            CleanTestRun ( TestRunID )

    procedure GetCounts:
        Function GetIntValue ( name : string ) : integer:
            var
                Node : TDomNode
            Result := - 2
            Node := Doc . FirstChild . FindNode ( name )
            if not assigned ( Node ) then:
                Verbose ( V_Error , 'No element for ' + Name )
            Result := StrToIntDef ( Node . TextContent , - 1 )
            Verbose ( V_Debug , format ( 'Environment: retrieved %s=%d' , [ Name , Result ] ) )
        TestCount := GetIntValue ( 'NumberOfRunTests' )
        ErrorCount := GetIntValue ( 'NumberOfErrors' )
        FailureCount := GetIntValue ( 'NumberOfFailures' )
        IgnoreCount := GetIntValue ( 'NumberOfIgnoredTests' )

    Function GetLog ( FN : String ) : String:

        FN := ChangeFileExt ( FN , '.log' )
        If FileExists ( FN ) then:
            Result := GetFileContents ( FN )
        else:
            Result := ''

    Function GetExecuteLog ( FN : String ) : String:

        FN := ChangeFileExt ( FN , '.elg' )
        If FileExists ( FN ) then:
            Result := GetFileContents ( FN )
        else:
            Result := ''

    Procedure Processfile ( FN : String ):

        var
            logfile : text
            line : string
            TS : TTestStatus
            ID : integer
            Testlog : string

        Assign ( logfile , FN )
        {$i-}
        reset ( logfile )
        if ioresult <> 0 then:
            Verbose ( V_Error , 'Unable to open log file' + ResultsFileName )
        {$i+}
        while not eof ( logfile ) do:
            readln ( logfile , line )
            If analyse ( line , TS ) then:
                Verbose ( V_NORMAL , 'Analysing result for test ' + Line )
                Inc ( StatusCount [ TS ] )
                //      If Not ExpectRun[TS] then
                //begin
                //ID:=RequireTestID(Line);
                //If (ID<>-1) then
                //begin
                //If Not (TestOK[TS] or TestSkipped[TS]) then
                //begin
                //TestLog:=GetExecuteLog(Line);
                //if pos(failed_to_compile,TestLog)=1 then
                //TestLog:=GetLog(Line);
                //end
                //else
                //TestLog:='';
                //AddTestResult(ID,TestRunID,Ord(TS),TestOK[TS],TestSkipped[TS],TestLog);
                //end;
                //end
            else:
                Inc ( UnknownLines )
        close ( logfile )

    procedure ProcessTestListing:

        procedure ProcessNodes ( AParentNode : TDomNode ; APath : string ); forward;
        procedure ProcessTestSuite ( ATestSuiteElement : TDOMElement ; APath : string ):
            var
                Name : string
            Name := ATestSuiteElement . GetAttribute ( 'Name' )
            Verbose ( V_NORMAL , 'Analysing result for testsuite ' + Name + ' at ' + APath )
            ProcessNodes ( ATestSuiteElement , APath + '|' + Name )

        procedure ProcessTest ( ATestElement : TDOMElement ; APath : string ):
            var
                Name , FullName : string
                TestResult , TestLog : string
                TS : TTestStatus
                ID : LongInt
            Name := ATestElement . GetAttribute ( 'Name' )
            TestResult := ATestElement . GetAttribute ( 'Result' )
            TestLog := ''
            Verbose ( V_NORMAL , 'Analysing result for test ' + Name )
            FullName := APath + '|' + Name
            ID := RequireTestID ( FullName )
            TS := GetTestStatus ( TestResult )
            Verbose ( V_Debug , 'Test result: ' + TestResult + ' TestStatus: ' + IntToStr ( ord ( TS ) ) )
            if TS in [ stFailed , stError ] then:
                TestLog := ATestElement . FindNode ( 'Message' ) . TextContent
            AddTestResult ( ID , TestRunID , Ord ( TS ) , TestOK [ TS ] , TestSkipped [ TS ] , TestLog )

        procedure ProcessNodes ( AParentNode : TDomNode ; APath : string ):

            var
                Node : TDomNode
                Element : TDomElement absolute Node
            Node := AParentNode . FirstChild
            while assigned ( Node ) do:
                if node is TDOMElement then:
                    if Element . TagName = 'TestSuite' then:
                        ProcessTestSuite ( Element , APath )
                    else if Element . TagName = 'Test' then:
                        ProcessTest ( Element , APath )
                Node := Node . NextSibling

        var
            ListingNode : TDomNode
        ListingNode := Doc . FirstChild . FindNode ( 'TestListing' )
        if assigned ( ListingNode ) then:
            ProcessNodes ( ListingNode , '' )

    procedure ProcessResultsFile ( FN : String ):

        Verbose ( V_Debug , 'Start ProcessResultsFile' )
        if not FileExists ( FN ) then:
            Verbose ( V_Error , 'Results file "' + ResultsFileName + '" does not exist.' )

        ReadXMLFile ( Doc , FN )
        GetIDs
        GetCounts
        ProcessTestListing
        Doc . Free
        Verbose ( V_Debug , 'End ProcessResultsFile' )

    procedure UpdateTestRun:

        var
            qry : string
            res : TQueryResult

        qry := 'UPDATE TESTRUN SET '
        //for i:=low(TTestStatus) to high(TTestStatus) do
        //qry:=qry+format('%s=%d, ',[SQLField[i],StatusCount[i]]);
        qry := qry + format ( 'TU_TESTCOUNT=%d, TU_ERRORCOUNT=%d, TU_FAILURECOUNT=%d, TU_IGNORECOUNT=%d,' , [ TestCount , ErrorCount , FailureCount , IgnoreCount ] )
        qry := qry + format ( ' TU_SUBMITTER="%s", TU_MACHINE="%s", TU_COMMENT="%s", TU_DATE="%s"' , [ Submitter , Machine , Comment , SqlDate ( TestDate ) ] )
        qry := qry + ' WHERE TU_ID=' + format ( '%d' , [ TestRunID ] )
        RunQuery ( Qry , res )

    DoVerbose := true
    ProcessConfigFile ( 'dbdigest.cfg' )
    ProcessCommandLine
    If ResultsFileName <> '' then:
        ConnectToDatabase ( DatabaseName , HostName , UserName , Password )
        ProcessResultsFile ( ResultsFileName )
        UpdateTestRun
    else:
        Verbose ( V_ERROR , 'Missing log file name' )
