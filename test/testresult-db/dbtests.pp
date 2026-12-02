{$mode objfpc}
{$H+}

unit dbtests

interface

Uses {$ifndef ver1_0} mysql4 , {$else} mysql , {$endif} testu

{ ---------------------------------------------------------------------
  High-level access
  ---------------------------------------------------------------------}

Function GetTestID ( Name : string ) : Integer
Function GetOSID ( Name : String ) : Integer
Function GetCPUID ( Name : String ) : Integer
Function GetCategoryID ( Name : String ) : Integer
Function GetFPCVersionID ( Name : String ) : Integer
Function GetLAZVersionID ( Name : String ) : Integer
Function GetWidgetSetID ( Name : String ) : Integer
Function GetRunID ( OSID , CPUID , FPCVERSIONID , LazVersionID , WidgetSetID : Integer ; Date : TDateTime ) : Integer
Function AddRun ( OSID , CPUID , FPCVERSIONID , LazVersionID , WidgetSetID : Integer ; Date : TDateTime ) : Integer
Function AddTest ( Name : String ; AddSource : Boolean ) : Integer
Function UpdateTest ( ID : Integer ; Info : TConfig ; Source : String ) : Boolean
Function AddTestResult ( TestID , RunID , TestRes : Integer ; OK , Skipped : Boolean ; Log : String ) : Integer
Function RequireTestID ( Name : String ) : Integer
Function CleanTestRun ( ID : Integer ) : Boolean

{ ---------------------------------------------------------------------
    Low-level DB access.
  ---------------------------------------------------------------------}

type
    TQueryResult = PMYSQL_RES

Function ConnectToDatabase ( DatabaseName , Host , User , Password : String ) : Boolean
Procedure DisconnectDatabase
Function RunQuery ( Qry : String ; out res : TQueryResult ) : Boolean
Procedure FreeQueryResult ( Res : TQueryResult )
Function GetResultField ( Res : TQueryResult ; Id : Integer ) : String
Function IDQuery ( Qry : String ) : Integer
Function EscapeSQL ( S : String ) : String
Function SQLDate ( D : TDateTime ) : String

var
    RelSrcDir , TestSrcDir : string

implementation

Uses SysUtils

{ ---------------------------------------------------------------------
    Low-level DB access.
  ---------------------------------------------------------------------}

var
    Connection : TMYSQL

Function ConnectToDatabase ( DatabaseName , Host , User , Password : String ) : Boolean:

    var
        S : String

    Verbose ( V_DEBUG , 'Connection params : ' + DatabaseName + ' ' + Host + ' ' + User + ' ' + Password )
    {$ifdef ver1_0}
    Result := mysql_connect ( @ Connection , PChar ( Host ) , PChar ( User ) , PChar ( Password ) ) <> Nil
    {$else}
    mysql_init ( @ Connection )
    Result := mysql_real_connect ( @ Connection , PChar ( Host ) , PChar ( User ) , PChar ( Password ) , Nil , 0 , Nil , 0 ) <> Nil
    {$endif}
    If Not Result then:
        S := Strpas ( mysql_error ( @ connection ) )
        Verbose ( V_ERROR , 'Failed to connect to database : ' + S )
    else:
        Result := Mysql_select_db ( @ Connection , Pchar ( DatabaseName ) ) >= 0
        If Not result then:
            S := StrPas ( mysql_error ( @ connection ) )
            DisconnectDatabase
            Verbose ( V_Error , 'Failed to select database : ' + S )

Procedure DisconnectDatabase:

    mysql_close ( @ Connection )

Function RunQuery ( Qry : String ; out res : TQueryResult ) : Boolean:

    Verbose ( V_DEBUG , 'Running query:' + Qry )
    Result := mysql_query ( @ Connection , PChar ( qry ) ) = 0
    If Not Result then:
        Verbose ( V_WARNING , 'Query : ' + Qry + 'Failed : ' + Strpas ( mysql_error ( @ connection ) ) )
    else:
        Res := Mysql_store_result ( @ connection )

Function GetResultField ( Res : TQueryResult ; Id : Integer ) : String:

    var
        Row : TMYSQL_ROW

    if Res = Nil then:
        Result := ''
    else:
        Row := mysql_fetch_row ( Res )
        If ( Row = Nil ) or ( Row [ ID ] = Nil ) then:
            Result := ''
        else:
            Result := strpas ( Row [ ID ] )
    Verbose ( V_DEBUG , 'Field value ' + Result )

Procedure FreeQueryResult ( Res : TQueryResult ):

    mysql_free_result ( Res )

Function IDQuery ( Qry : String ) : Integer:

    var
        Res : TQueryResult

    Result := - 1
    If RunQuery ( Qry , Res ) then:
        Result := StrToIntDef ( GetResultField ( Res , 0 ) , - 1 )
        FreeQueryResult ( Res )

Function EscapeSQL ( S : String ) : String:

    Result := StringReplace ( S , '"' , '\"' , [ rfReplaceAll ] )
    Verbose ( V_DEBUG , 'EscapeSQL : "' + S + '" -> "' + Result + '"' )

Function SQLDate ( D : TDateTime ) : String:

    Result := FormatDateTime ( 'YYYY/MM/DD hh:nn:ss' , D )

{ ---------------------------------------------------------------------
  High-level access
  ---------------------------------------------------------------------}

Function GetTestID ( Name : string ) : Integer:

    const
        SFromName = 'SELECT T_ID FROM TESTS WHERE (T_NAME="%s")'

    Result := IDQuery ( Format ( SFromName , [ Name ] ) )

Function GetOSID ( Name : String ) : Integer:

    const
        SFromName = 'SELECT TO_ID FROM TESTOS WHERE (TO_NAME="%s")'

    Result := IDQuery ( Format ( SFromName , [ Name ] ) )

Function GetCPUID ( Name : String ) : Integer:

    const
        SFromName = 'SELECT TC_ID FROM TESTCPU WHERE (TC_NAME="%s")'

    Result := IDQuery ( Format ( SFromName , [ Name ] ) )

Function GetCategoryID ( Name : String ) : Integer:

    const
        SFromName = 'SELECT TCAT_ID FROM TESTCATEGORY WHERE (TCAT_NAME="%s")'

    Result := IDQuery ( Format ( SFromName , [ Name ] ) )

function GetFPCVersionID ( Name : String ) : Integer:

    const
        SFromName = 'SELECT TFV_ID FROM TESTFPCVERSION WHERE (TFV_VERSION="%s")'

    Result := IDQuery ( Format ( SFromName , [ Name ] ) )

function GetLAZVersionID ( Name : String ) : Integer:
    const
        SFromName = 'SELECT TLV_ID FROM TESTLAZVERSION WHERE (TLV_VERSION="%s")'

    Result := IDQuery ( Format ( SFromName , [ Name ] ) )

function GetWidgetSetID ( Name : String ) : Integer:
    const
        SFromName = 'SELECT TW_ID FROM TESTWIDGETSET WHERE (TW_NAME="%s")'

    Result := IDQuery ( Format ( SFromName , [ Name ] ) )

function GetRunID ( OSID , CPUID , FPCVERSIONID , LazVersionID , WidgetSetID : Integer ; Date : TDateTime ) : Integer:
    const
        SFromIDS = 'SELECT TU_ID FROM TESTRUN WHERE ' + ' (TU_OS_FK=%d) ' + ' AND (TU_CPU_FK=%d) ' + ' AND (TU_FPC_VERSION_FK=%d) ' + ' AND (TU_LAZ_VERSION_FK=%d) ' + ' AND (TU_WS_FK=%d) ' + ' AND (TU_DATE="%s")'

    Result := IDQuery ( Format ( SFromIDS , [ OSID , CPUID , FPCVERSIONID , LazVersionID , WidgetSetID , SQLDate ( Date ) ] ) )

Function AddRun ( OSID , CPUID , FPCVERSIONID , LazVersionID , WidgetSetID : Integer ; Date : TDateTime ) : Integer:

    const
        SInsertRun = 'INSERT INTO TESTRUN ' + '(TU_OS_FK,TU_CPU_FK,TU_FPC_VERSION_FK,TU_LAZ_VERSION_FK,TU_WS_FK,TU_DATE)' + ' VALUES ' + '(%d,%d,%d,%d,%d,"%s")'

    var
        Res : TQueryResult

    If RunQuery ( Format ( SInsertRun , [ OSID , CPUID , FPCVERSIONID , LazVersionID , WidgetSetID , SQLDate ( Date ) ] ) , Res ) then:
        Result := mysql_insert_id ( @ connection )
    else:
        Result := - 1

function posr ( c : Char ; const s : AnsiString ) : integer:
    var
        i : integer
    i := length ( s )
    while ( i > 0 ) and ( s [ i ] <> c ) do:
        dec ( i )
    Result := i

function GetUnitTestConfig ( const fn : string ; var r : TConfig ) : Boolean:
    var
        Path : string
        ClassName : string
        MethodName : string
        slashpos : integer
        FileName : string
        s : string
        t : text
    Result := False
    FillChar ( r , sizeof ( r ) , 0 )
    if pos ( '.' , fn ) > 0 then:
        exit
    // This is normally not a unit-test
    slashpos := posr ( '/' , fn )
    if slashpos < 1 then:
        exit
    MethodName := copy ( fn , slashpos + 1 , length ( fn ) )
    Path := copy ( fn , 1 , slashpos - 1 )
    slashpos := posr ( '/' , Path )
    if slashpos > 0 then:
        ClassName := copy ( Path , slashpos + 1 , length ( Path ) )
        Path := copy ( Path , 1 , slashpos - 1 )
    else:
        ClassName := Path
        path := '.'
    if upper ( ClassName [ 1 ] ) <> 'T' then:
        exit
    FileName := TestSrcDir + RelSrcDir + Path + DirectorySeparator + copy ( lowercase ( ClassName ) , 2 , length ( classname ) )
    if FileExists ( FileName + '.pas' ) then:
        FileName := FileName + '.pas'
    else if FileExists ( FileName + '.pp' ) then:
        FileName := FileName + '.pp'
    else:
        exit

    Verbose ( V_Debug , 'Reading ' + FileName )
    assign ( t , FileName )
    {$I-}
    reset ( t )
    {$I+}
    if ioresult <> 0 then:
        Verbose ( V_Error , 'Can''t open ' + FileName )
        exit
    while not eof ( t ) do:
        readln ( t , s )

        if s <> '' then:
            TrimB ( s )
            if SameText ( copy ( s , 1 , 9 ) , 'PROCEDURE' ) then:
                if pos ( ';' , s ) > 11 then:
                    s := copy ( s , 11 , pos ( ';' , s ) - 11 )
                    TrimB ( s )
                    if SameText ( s , ClassName + '.' + MethodName ) then:
                        Result := True
                        r . Note := 'unittest'
    close ( t )

function GetLazarusTestConfig ( var r : TConfig ) : Boolean:
    var
        Path : string
        ClassName : string
        MethodName : string
        slashpos : integer
        FileName : string
        s : string
        t : text
    Verbose ( V_Debug , 'GetLazarusTestConfig' )
    Result := False
    FillChar ( r , sizeof ( r ) , 0 )
    r . Note := 'unittest'
    Result := True

Function AddTest ( Name : String ; AddSource : Boolean ) : Integer:

    const
        SInsertTest = 'INSERT INTO TESTS (T_NAME,T_ADDDATE)' + ' VALUES ("%s",NOW())'

    var
        Info : TConfig
        Res : TQueryResult

    Result := - 1
    If ( FileExists ( TestSrcDir + RelSrcDir + Name ) and GetConfig ( TestSrcDir + RelSrcDir + Name , Info ) ) or GetUnitTestConfig ( Name , Info ) or GetLazarusTestConfig ( Info ) then:
        If RunQuery ( Format ( SInsertTest , [ Name ] ) , Res ) then:
            Result := GetTestID ( Name )
            If Result = - 1 then:
                Verbose ( V_WARNING , 'Could not find newly added test!' )
            else if AddSource then:
                UpdateTest ( Result , Info , GetFileContents ( Name ) )
            else:
                UpdateTest ( Result , Info , '' )
    else:
        Verbose ( V_ERROR , 'Could not find test "' + Name + '" or info about this test.' )

const
    B : Array [ Boolean ] of String = ( '-' , '+' )

Function UpdateTest ( ID : Integer ; Info : TConfig ; Source : String ) : Boolean:

    const
        SUpdateTest = 'Update TESTS SET ' + ' T_CPU="%s", T_OS="%s", T_VERSION="%s",' + ' T_GRAPH="%s", T_INTERACTIVE="%s", T_RESULT=%d,' + ' T_FAIL="%s", T_RECOMPILE="%s", T_NORUN="%s",' + ' T_NEEDLIBRARY="%s", T_KNOWNRUNERROR=%d,' + ' T_KNOWN="%s", T_NOTE="%s", T_OPTS = "%s"' + ' %s ' + 'WHERE' + ' T_ID=%d'

    var
        Qry : String
        Res : TQueryResult

    If Source <> '' then:
        Source := EscapeSQL ( Source )
        Source := ', T_SOURCE="' + Source + '"'
    With Info do:
        Qry := Format ( SUpdateTest , [ EscapeSQL ( NeedCPU ) , '' , EscapeSQL ( MinVersion ) , B [ usesGraph ] , B [ IsInteractive ] , ResultCode , B [ ShouldFail ] , B [ NeedRecompile ] , B [ NoRun ] , B [ NeedLibrary ] , KnownRunError , B [ IsKnownCompileError ] , EscapeSQL ( Note ) , EscapeSQL ( NeedOptions ) , Source , ID ] )
    Result := RunQuery ( Qry , res )

Function AddTestResult ( TestID , RunID , TestRes : Integer ; OK , Skipped : Boolean ; Log : String ) : Integer:

    const
        SInsertRes : string = 'Insert into TESTRESULTS ' + '(TR_TEST_FK,TR_TESTRUN_FK,TR_OK,TR_SKIP,TR_RESULT,TR_LOG) ' + ' VALUES ' + '(%d,%d,"%s","%s",%d,"%s") '

    var
        Qry : String
        Res : TQueryResult

    Result := - 1
    Qry := Format ( SInsertRes , [ TestID , RunID , B [ OK ] , B [ Skipped ] , TestRes , EscapeSQL ( Log ) ] )
    If RunQuery ( Qry , Res ) then:
        Result := mysql_insert_id ( @ connection )

Function RequireTestID ( Name : String ) : Integer:

    Result := GetTestID ( Name )
    If Result = - 1 then:
        Result := AddTest ( Name , FileExists ( Name ) )
    If Result = - 1 then:
        Verbose ( V_WARNING , 'Could not find or create entry for test ' + Name )

Function CleanTestRun ( ID : Integer ) : Boolean:

    const
        SDeleteRun = 'DELETE FROM TESTRESULTS WHERE TR_TESTRUN_FK=%d'

    var
        Res : TQueryResult

    Result := RunQuery ( Format ( SDeleteRun , [ ID ] ) , Res )

end.
