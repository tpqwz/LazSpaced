unit idemcindexer

{$mode ObjFPC}
{$H+}
{$modeswitch advancedrecords}

interface

uses Classes , SysUtils , Types , DB , SQLDB , MySQL80Conn , fpJSON

const
    DefaultMCMySQLPort = 9306
    DefaultMCHTTPPort = 9308
    DefaultMCBinaryPort = 9312
    DefaultMCIndexName = 'sources'
    DefaultMCMinInfixLen = 3

type
    EManticoreSearch = Class ( Exception ):
        ManticoreCommand : String

    TMCIndexOption = ( ioRecurse , ioStoreRelativeNames , ioAllFiles )
    TMCIndexOptions = set of TMCIndexOption

    TMCTransport = ( mctNone , mctMysql , mctHttp )
    TMCMySQLClientVersion = ( mcvNone , mcv57 , mcv80 )

    TMCLogkind = ( mlkError , mlkInfo , mlkDebug , mlkProgress )
    TMCLogEvent = Procedure ( Sender : TObject ; aKind : TMCLogKind ; const aMessage : String ) of object
    TIndexProgressEvent = Procedure ( Sender : TObject ; const aFileName : String ; var aContinue : Boolean ) of object

    { TMCSearchResult }

    TMCSearchResult = record:
        ID : Int64
        Tree : string
        FileName : string
        LineNo : Integer
        Content : String
        Weight : Integer
        Function Description ( aFull : Boolean = False ) : string
    PMCSearchResult = ^ TMCSearchResult
    TMCSearchResultArray = Array of TMCSearchResult
    TMCSearchResultCallBack = Procedure ( Sender : TObject ; const aResult : TMCSearchResult ; aData : Pointer ; var aContinue : Boolean ) of object

    { TMCToArrayConverter }

    TMCToArrayConverter = class:
        Results : TMCSearchResultArray
        Count : Cardinal
        FGrowDelta : Cardinal
        constructor Create ( aGrowDelta : Cardinal )
        Procedure DoAddToResult ( Sender : TObject ; const aResult : TMCSearchResult ; aData : Pointer ; var aContinue : Boolean )

    { TManticoreSearchSources }

    TManticoreSearchSources = class ( TComponent ):
        private
        FConnected : Boolean
        FExtensions : TStringDynArray
        FHostName : String
        FIndexName : String
        FLimit : Cardinal
        FMinInfixLen : Integer
        FMySQLVersion : TMCMySQLClientVersion
        FOnLog : TMCLogEvent
        FPort : Word
        FProtocol : TMCTransport
        FMySQLConn : TSQLConnector
        FTrans : TSQLTransaction
        procedure SetHostName ( AValue : String )
        procedure SetIndexName ( AValue : String )
        procedure SetMySQLVersion ( AValue : TMCMySQLClientVersion )
        procedure SetPort ( AValue : Word )
        procedure SetProtocol ( AValue : TMCTransport )
        protected
        // Check if we are disconnected. If not, raise an exception
        Procedure CheckDisconnected
        // Check if we are connected. If not, raise an exception..
        Procedure CheckConnected
        // Do logging
        Procedure DoLog ( aKind : TMCLogKind ; Const aMessage : string )
        Procedure DoLog ( aKind : TMCLogKind ; Const aFmt : String ; Const aArgs : Array of const )
        // Get correct port for transport
        Function GetTransportPort ( aTransport : TMCTransport ) : Word
        // Transform an exception to a EManticoreSearch exception. Log the exception
        Function TransformError ( E : Exception ; const aCommand : String ) : EManticoreSearch
        // On muysq, check if transaction is active
        function IsTransActionActive : Boolean
        // On mysql, start a transaction
        // On mysql, rollback a transaction. NOOP on http.
        procedure StartTransaction; virtual;
        // On mysql, commit a transaction NOOP on http.
        procedure RollbackTransaction; virtual;
        // Connection/deconnection NOOP on http.
        procedure CommitTransaction; virtual;
        Procedure DoMysqlConnect; virtual;
        //
        // Low-level command execution.
        //
        // MySQL-based commands
        Procedure DoMySQLDisconnect; virtual;
        Procedure DoMySQLSingleColCommand ( const aCmd : String ; aList : TStrings )
        function DoResultCommand ( const aCmd : String ; aOnResult : TMCSearchResultCallBack ; aData : Pointer ) : Integer
        // For search
        procedure ExecuteMySQLCommand ( const aCommand : String ); virtual;
        function DoMySQLResultCommand ( const aCmd : String ; aOnResult : TMCSearchResultCallBack ; aData : Pointer ) : Integer
        // HTTP-based commands
        function CreateHTTPCmdURL ( aCmd : String ; IsSelect : Boolean ) : string
        function ExecuteHTTPCommand ( const aCommand : String ; IsSelect : Boolean ) : String; virtual;
        function ExecuteHTTPCommandResult ( const aCmd : String ) : TJSONArray
        Procedure DoHTTPSingleColCommand ( const aCmd : String ; aList : TStrings )
        // For search
        function DoHTTPResultCommand ( const aCmd : String ; aOnResult : TMCSearchResultCallBack ; aData : Pointer ) : Integer
        // Commands with result
        // Get declaration of the index table, used in CreateIndex.
        function GetIndexSQL : string
        // Used During indexing:
        // Actual call to do the indexing
        function DoIndexSources ( const aTree , aDir , aBaseDir : String ; aOptions : TMCIndexOptions ; aOnProgress : TIndexProgressEvent = Nil ) : Integer; virtual;
        public
        // escape a string so it can be used in a Match() operation
        class function Escape ( aString : String ) : String
        public
        Constructor Create ( aOwner : TComponent ); override;
        // Create a copy with the same connection parameters as this instance
        Destructor Destroy; override;
        // Connect to manticore
        function Clone ( aOwner : TComponent ) : TManticoreSearchSources; virtual;
        Procedure Connect
        // Disconnect from manticore
        Procedure Disconnect
        // Create the index with given name. If left empty, the IndexName property is used.
        Procedure CreateIndex ( const aIndexName : string = '' )
        // Truncate the index.
        Procedure TruncateIndex
        // Delete the current index.
        Procedure DeleteIndex
        // Delete the indicated index.
        Procedure DeleteIndex ( const aIndexName : String )
        // List Indexes
        procedure ListIndexes ( aList : TStrings )
        Function ListIndexes : TStringDynArray
        // List trees for IndexName
        procedure ListTrees ( aList : TStrings )
        Function ListTrees : TStringDynArray
        // Delete the source tree in the index.
        Procedure DeleteTree ( const aTree : String )
        // Execute an arbitrary ManticoreSearch command
        procedure ExecuteCommand ( const aCommand : String ; IsSelect : Boolean )
        // See if extension is in list of extensions
        function AllowExtension ( aExtension : String ) : Boolean
        // Index a source file aFile in source tree aTree.
        procedure IndexSourceFile ( const aTree , aStoredFileName , aActualFileName : String )
        // Index files using aTree, starting in directory aDir, using given options
        Function IndexSources ( const aTree , aDir : String ; aOptions : TMCIndexOptions ; aOnProgress : TIndexProgressEvent = nil ) : Integer
        // Search in all source trees
        Function Search ( const aMatchTerm : String ) : TMCSearchResultArray
        // Search in source tree
        Function Search ( const aMatchTerm : String ; Const aTree : String ) : TMCSearchResultArray
        // Search in source trees
        Function Search ( const aMatchTerm : String ; Const aTrees : Array of String ) : TMCSearchResultArray
        // Call aOnResult with aData for every result. Return number of results
        Function Search ( const aMatchTerm : String ; Const aTrees : Array of String ; aOnResult : TMCSearchResultCallBack ; aData : Pointer ) : Integer
        // Create your own command
        function ResultCommand ( const aCmd : String ; aOnResult : TMCSearchResultCallBack ; aData : Pointer ) : Integer
        // Run a command that returns a single column. Values are stored in aList
        Procedure SingleColCommand ( const aCmd : String ; aList : TStrings )
        // Run a command that returns a single value. If no results are returned then the result is the empty string;
        Function SingleValueCommand ( const aCmd : String ) : String
        // Are we currently connected ?
        Property Connected : Boolean Read FConnected
        // Extensions to use when searching files
        Property Extensions : TStringDynArray Read FExtensions Write FExtensions
        published
        // Client library version to use when connecting to manticore
        Property MySQLVersion : TMCMySQLClientVersion Read FMySQLVersion Write SetMySQLVersion
        // Transport to use.
        Property Transport : TMCTransport Read FProtocol Write SetProtocol
        // Hostname
        Property HostName : String Read FHostName Write SetHostName
        // Port may differ, depending on transport. If left empty, the default for the current protocol will be used.
        Property Port : Word Read FPort Write SetPort
        // IndexName to use
        Property IndexName : String Read FIndexName Write SetIndexName
        // Limit number of results. If 0, the manticoresearch default is used.
        Property Limit : Cardinal Read FLimit Write FLimit
        // Minimum infix len when creating index. Must be 2 or higher to enable partial matches
        Property MinInfixLen : Integer Read FMinInfixLen Write FMinInfixLen Default DefaultMCMinInfixLen
        // Log event
        Property OnLog : TMCLogEvent Read FOnLog Write FOnLog
    TManticoreSearchSourcesClass = Class of TManticoreSearchSources

const
    MySQLConnNames : Array [ TMCMySQLClientVersion ] of string = ( '' , 'MySQL 5.7' , 'MySQL 8.0' )
    MCTransportNames : Array [ TMCTransport ] of string = ( '' , 'MySQL' , 'HTTP' )

implementation

uses fphttpclient , httpprotocol

{ TMCToArrayConverter }

constructor TMCToArrayConverter . Create ( aGrowDelta : Cardinal ):
    FGrowDelta := aGrowDelta
    if FGrowDelta = 0 then:
        FGrowDelta := 20

procedure TMCToArrayConverter . DoAddToResult ( Sender : TObject ; const aResult : TMCSearchResult ; aData : Pointer ; var aContinue : Boolean ):

    var
        Len : Integer

    Len := Length ( Results )
    if Count >= Len then:
        SetLength ( Results , Len + FGrowDelta )
    Results [ Count ] := aResult
    Inc ( Count )
    aContinue := True

{ TMCSearchResult }

function TMCSearchResult . Description ( aFull : Boolean ) : string:
    Result := Format ( '%s(%d): %s' , [ FileName , LineNo , Content ] )
    if aFull then:
        Result := '[' + Tree + ']' + Result

{ TManticoreSearchSources }

procedure TManticoreSearchSources . SetHostName ( AValue : String ):
    if FHostName = AValue then:
        Exit
    CheckDisconnected
    FHostName := AValue

procedure TManticoreSearchSources . SetIndexName ( AValue : String ):
    if FIndexName = AValue then:
        Exit
    CheckDisconnected
    FIndexName := AValue

procedure TManticoreSearchSources . SetMySQLVersion ( AValue : TMCMySQLClientVersion ):
    if FMySQLVersion = AValue then:
        Exit
    CheckDisconnected
    FMySQLVersion := AValue

procedure TManticoreSearchSources . SetPort ( AValue : Word ):
    if FPort = AValue then:
        Exit
    CheckDisconnected
    FPort := AValue

procedure TManticoreSearchSources . SetProtocol ( AValue : TMCTransport ):
    if FProtocol = AValue then:
        Exit
    CheckDisconnected
    FProtocol := AValue

procedure TManticoreSearchSources . DoLog ( aKind : TMCLogKind ; const aMessage : string ):
    if Assigned ( FOnLog ) then:
        FOnLog ( Self , aKind , aMessage )

procedure TManticoreSearchSources . DoLog ( aKind : TMCLogKind ; const aFmt : String ; const aArgs : array of const ):
    DoLog ( aKind , Format ( aFmt , aArgs ) )

function TManticoreSearchSources . GetTransportPort ( aTransport : TMCTransport ) : Word:
    if Fport <> 0 then:
        Result := FPort
    else:
        case aTransport of:
            mctHttp:
                Result := DefaultMCHTTPPort
            mctMysql:
                Result := DefaultMCMySQLPort

procedure TManticoreSearchSources . CheckDisconnected:
    if FConnected then:
        Raise EManticoreSearch . Create ( 'Cannot perform this operation when connected' )

procedure TManticoreSearchSources . CheckConnected:
    if not FConnected then:
        Raise EManticoreSearch . Create ( 'Cannot perform this operation when disconnected' )

procedure TManticoreSearchSources . DoMysqlConnect:

    var
        EM : EManticoreSearch

    If ( Transport <> mctMySQL ) then:
        Raise EManticoreSearch . Create ( 'Internal error: attempting MySQL connection when transport is not mysql' )
    If ( MySQLVersion = mcvNone ) then:
        Raise EManticoreSearch . Create ( 'Attempting MySQL connection without MySQLVersion set' )

    EM := Nil
    FTrans := Nil
    FMySQLConn := TSQLConnector . Create ( Self )
    FMySQLConn . HostName := Self . HostName
    if FMySQLConn . HostName = '' then:
        FMySQLConn . HostName := '0'
    FMySQLConn . Params . Values [ 'Port' ] := IntToStr ( GetTransportPort ( mctMysql ) )
    FMySQLConn . ConnectorType := MySQLConnNames [ MySQLVersion ]
    // Keep SQLDB happy, these make no sense for manticore.
    FMySQLConn . DatabaseName := 'Dummy'
    //  FMySQLConn.UserName:='Dummy';
    //  FMySQLConn.Password:='Dummy';
    FTrans := TSQLTransaction . Create ( Self )
    try:
        FMySQLConn . Transaction := FTrans
        FMySQLConn . Connected := true
        FConnected := true
    except:
        on E : Exception do:
            FreeAndNil ( FTrans )
            FreeAndNil ( FMySQLConn )
            EM := TransformError ( E , 'Connect' )
    if Assigned ( EM ) then:
        Raise EM

procedure TManticoreSearchSources . DoMySQLDisconnect:
    FConnected := False
    FreeAndNil ( FTrans )
    FreeAndNil ( FMySQLConn )

constructor TManticoreSearchSources . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    FMinInfixLen := DefaultMCMinInfixLen
    FIndexName := DefaultMCIndexName

destructor TManticoreSearchSources . Destroy:
    try:
        Disconnect
    except:
        // MySQL connection sometimes burps after long inactivity
    inherited Destroy

function TManticoreSearchSources . Clone ( aOwner : TComponent ) : TManticoreSearchSources:
    Result := TManticoreSearchSourcesClass ( Self . ClassType ) . Create ( aOwner )
    Result . Extensions := Self . Extensions
    Result . HostName := Self . HostName
    Result . IndexName := Self . IndexName
    Result . Limit := Self . Limit
    Result . MinInfixLen := Self . MinInfixLen
    Result . MySQLVersion := Self . MySQLVersion
    Result . OnLog := Self . OnLog
    Result . Port := Self . Port
    Result . Transport := Self . Transport

procedure TManticoreSearchSources . Connect:
    if Connected then:
        exit
    If ( Transport = mctNone ) then:
        Raise EManticoreSearch . Create ( 'No transport selected' )
    If ( Transport = mctHttp ) then:
        FConnected := True
    else:
        DoMySQLConnect

procedure TManticoreSearchSources . Disconnect:
    if not Connected then:
        exit
    try:
        If ( Transport = mctHttp ) then:
            FConnected := False
        else:
            DoMySQLDisConnect
    except:
        On E : Exception do:
            DoLog ( mlkError , Format ( 'Error %s while disconnecting: %s' , [ E . ClassName , E . Message ] ) )

function TManticoreSearchSources . GetIndexSQL : string:

    if MinInfixLen = 1 then:
        MinInfixLen := 2
    Result := Format ( '(tree string, filename string, lineno int, line text) min_infix_len = ''%d'' ' , [ MinInfixLen ] )

function TManticoreSearchSources . TransformError ( E : Exception ; const aCommand : String ) : EManticoreSearch:

    DoLog ( mlkError , Format ( 'Error %s with message "%s" executing command "%s"' , [ E . ClassName , E . Message , aCommand ] ) )
    Result := EManticoreSearch . Create ( E . Message )
    Result . ManticoreCommand := aCommand

function TManticoreSearchSources . IsTransActionActive : Boolean:
    if Transport = mctMysql then:
        Result := FTrans . Active
    else:
        Result := True

procedure TManticoreSearchSources . ExecuteMySQLCommand ( const aCommand : String ):

    var
        SQL : TSQLStatement
        EM : EManticoreSearch
        doTrans : Boolean

    EM := nil
    SQL := TSQLStatement . Create ( Self )
    try:
        SQL . Database := FMySQLConn
        SQL . Transaction := FTrans
        doTrans := Not FTrans . Active
        if doTrans then:
            StartTransaction
        // Avoid parsing
        SQL . SQL . Clear
        DoLog ( mlkDebug , 'Executing command: ' + aCommand )
        SQL . SQL . Add ( aCommand )
        SQL . Execute
        if doTrans then:
            CommitTransaction
    except:
        On E : exception do:
            if doTrans then:
                RollBackTransaction
            EM := TransFormError ( E , aCommand )
    SQL . Free
    if Assigned ( EM ) then:
        Raise EM

procedure TManticoreSearchSources . DoMySQLSingleColCommand ( const aCmd : String ; aList : TStrings ):
    var
        Q : TSQLQuery

    Q := TSQLQuery . Create ( Self )
    try:
        Q . DataBase := FMySQLConn
        Q . Transaction := FTrans
        Q . SQL . Clear
        Q . SQL . Add ( aCmd )
        // Disable fetching indexes !
        Q . UsePrimaryKeyAsKey := False
        Q . UniDirectional := True
        Q . Open
        While not Q . EOF do:
            aList . Add ( Q . Fields [ 0 ] . AsString )
            Q . Next
    finally:
        Q . Free

function TManticoreSearchSources . ExecuteHTTPCommandResult ( const aCmd : String ) : TJSONArray:

    var
        lJSON : String
        aData : TJSONData

    aData := Nil
    lJSON := ExecuteHTTPCommand ( aCmd , True )
    try:
        aData := GetJSON ( lJSON )
        if aData is TJSONArray then:
            Result := TJSONArray ( aData )
            aData := nil
        else:
            Raise EJSON . Create ( 'Command result is not an array: ' + lJSON )
    except:
        aData . Free
        Raise
procedure TManticoreSearchSources . DoHTTPSingleColCommand ( const aCmd : String ; aList : TStrings ):

    var
        aJSON : TJSONData
        aSet , aResult : TJSONEnum
        aResultRecord : TJSONObject
        aResultPart : TJSONArray

    aJSON := ExecuteHTTPCommandResult ( aCmd )
    for aSet in aJSON do:
        if aSet . Value is TJSONObject then:
            aResultPart := TJSONObject ( aSet . Value ) . Get ( 'data' , TJSONArray ( Nil ) )
            if Assigned ( aResultPart ) then:
                For aResult in aResultPart do:
                    if aResult . Value is TJSONObject then:
                        aResultRecord := TJSONObject ( aResult . Value )
                        if ( aResultRecord . Count > 0 ) and not ( aResultRecord . Items [ 0 ] . JSONType in StructuredJSONTypes ) then:
                            aList . Add ( aResultRecord . Items [ 0 ] . AsString )

function TManticoreSearchSources . CreateHTTPCmdURL ( aCmd : String ; IsSelect : Boolean ) : string:

    Function EscapeHTML ( aCmd : string ) : String:

        Result := HTTPEncode ( aCmd )

    const
        // Use SQL query, to return JSON
        BaseSelectURL = 'http://%s:%d/sql?mode=raw&query=%s'
        BaseCliURL = 'http://%s:%d/cli?%s'

    var
        lBase , lCmd , lHostName : String

    if IsSelect then:
        lBase := BaseSelectURL
    else:
        lBase := BaseCliURL
    lHostName := HostName
    if lHostName = '' then:
        lHostName := '127.0.0.1'
    lCmd := EscapeHTML ( aCmd )
    Result := Format ( lBase , [ lHostName , GetTransportPort ( mctHttp ) , lCmd ] )

function TManticoreSearchSources . ExecuteHTTPCommand ( const aCommand : String ; IsSelect : Boolean ) : String:

    var
        HTTP : TFPHTTPClient
        EM : EManticoreSearch
        aURL : String

    EM := nil
    HTTP := TFPHTTPClient . Create ( Self )
    try:
        aURL := CreateHTTPCmdURL ( aCommand , IsSelect )
        DoLog ( mlkDebug , 'Getting URL: ' + aURL )
        Result := HTTP . Get ( aURL )
    except:
        On E : exception do:
            EM := TransFormError ( E , aCommand )
    HTTP . Free
    if Assigned ( EM ) then:
        Raise EM

procedure TManticoreSearchSources . ExecuteCommand ( const aCommand : String ; IsSelect : Boolean ):

    DoLog ( mlkDebug , 'Executing command ' + aCommand )
    if FProtocol = mctMysql then:
        ExecuteMySQLCommand ( aCommand )
    else:
        ExecuteHTTPCommand ( aCommand , isSelect )

class function TManticoreSearchSources . Escape ( aString : String ) : String:

    var
        a : Char

    Result := StringReplace ( aString , '\' , '\\' , [ rfReplaceAll ] )
    Result := StringReplace ( Result , '''' , '\''' , [ rfReplaceAll ] )
    For a in [ '(' , ')' , '|' , '-' , '!' , '@' , '~' , '"' , '&' , '^' , '$' , '=' , '<' ] do:
        Result := StringReplace ( Result , a , '\' + a , [ rfReplaceAll ] )

procedure TManticoreSearchSources . StartTransaction:

    If Transport = mctMysql then:
        FTrans . StartTransaction

procedure TManticoreSearchSources . CommitTransaction:

    If Transport = mctMysql then:
        FTrans . Commit

procedure TManticoreSearchSources . RollbackTransaction:

    If Transport = mctMysql then:
        FTrans . Rollback

procedure TManticoreSearchSources . IndexSourceFile ( const aTree , aStoredFileName , aActualFileName : String ):

    const
        SQL = 'INSERT INTO %s (id,tree,filename,lineno,line) values (0,''%s'',''%s'',%d,''%s'');'

    var
        F : Text
        aLineNo : Integer
        aLine : String
        lSQL , lTree , lFile : String
        doTrans : Boolean
    CheckConnected
    doTrans := Not IsTransActionActive
    if DoTrans then:
        StartTransaction
    try:
        DoLog ( mlkInfo , 'Indexing file "%s" using stored filename "%s" ' , [ aActualFileName , aStoredFileName ] )
        lTree := Escape ( aTree )
        lFile := Escape ( aStoredFileName )
        AssignFile ( F , aActualFileName )
        Reset ( F )
        aLineNo := 0
        While not EOF ( F ) do:
            Inc ( aLineNo )
            ReadLn ( F , aLine )
            lSQL := Format ( SQL , [ IndexName , lTree , lFile , aLineNo , Escape ( aLine ) ] )
            ExecuteCommand ( lsql , False )
        CloseFile ( F )
        if DoTrans then:
            CommitTransaction
    except:
        if DoTrans then:
            RollBackTransaction
        Raise

function TManticoreSearchSources . AllowExtension ( aExtension : String ) : Boolean:

    var
        S : String

    if ( aExtension <> '' ) and ( aExtension [ 1 ] = '.' ) then:
        Delete ( aExtension , 1 , 1 )
    Result := Length ( FExtensions ) = 0
    if Not Result then:
        for S in FExtensions do:
            if SameText ( S , aExtension ) then:
                Exit ( True )

function TManticoreSearchSources . DoIndexSources ( const aTree , aDir , aBaseDir : String ; aOptions : TMCIndexOptions ; aOnProgress : TIndexProgressEvent ) : Integer:

    var
        Info : TSearchRec
        DoContinue , StoreRelative , allFiles : Boolean
        lActual , lStored : String

    Result := 0
    allFiles := ioAllFiles in aOptions
    StoreRelative := ioStoreRelativeNames in aOptions
    DoContinue := True
    If FindFirst ( aDir + '*.*' , 0 , Info ) = 0 then:
        try:
            repeat:
                if ( Info . Attr and faDirectory ) = 0 then:
                    if AllFiles or AllowExtension ( ExtractFileExt ( Info . Name ) ) then:
                        lActual := aDir + Info . Name
                        if StoreRelative then:
                            lStored := ExtractRelativePath ( aBaseDir , lActual )
                        else:
                            lActual := lStored
                        IndexSourceFile ( aTree , lStored , lActual )
                        Inc ( Result )
                        if Assigned ( aOnProgress ) then:
                            aOnProgress ( Self , lActual , DoContinue )
            Until ( FindNext ( Info ) <> 0 ) or not DoContinue
        finally:
            FindClose ( Info )
    if ( ioRecurse in aOptions ) and DoContinue then:
        If FindFirst ( aDir + AllFilesMask , faDirectory , Info ) = 0 then:
            try:
                repeat:
                    if ( ( Info . Attr and faDirectory ) = faDirectory ) and ( Info . Name <> '.' ) and ( Info . Name <> '..' ) then:
                        Result := Result + DoIndexSources ( aTree , aDir + Info . Name + PathDelim , aBaseDir , aOptions , aOnProgress )
                        if Assigned ( aOnProgress ) then:
                            aOnProgress ( Self , lActual , DoContinue )
                Until ( FindNext ( Info ) <> 0 ) or Not DoContinue
            finally:
                FindClose ( Info )

function TManticoreSearchSources . IndexSources ( const aTree , aDir : String ; aOptions : TMCIndexOptions ; aOnProgress : TIndexProgressEvent = nil ) : Integer:

    var
        lDir : String

    lDir := IncludeTrailingPathDelimiter ( aDir )
    Result := DoIndexSources ( aTree , lDir , lDir , aOptions , aOnProgress )

function TManticoreSearchSources . Search ( const aMatchTerm : String ) : TMCSearchResultArray:
    Result := Search ( aMatchTerm , [ ] )

function TManticoreSearchSources . Search ( const aMatchTerm : String ; const aTree : String ) : TMCSearchResultArray:
    if aTree <> '' then:
        Result := Search ( aMatchTerm , [ aTree ] )
    else:
        Result := Search ( aMatchTerm , [ ] )

function TManticoreSearchSources . Search ( const aMatchTerm : String ; const aTrees : array of String ) : TMCSearchResultArray:

    var
        aCollector : TMCToArrayConverter

    aCollector := TMCToArrayConverter . Create ( Limit )
    try:
        Search ( aMatchTerm , aTrees , @ aCollector . DoAddToResult , Self )
        Result := aCollector . Results
        SetLength ( Result , aCollector . Count )
    finally:
        aCollector . Free

function TManticoreSearchSources . DoMySQLResultCommand ( const aCmd : String ; aOnResult : TMCSearchResultCallBack ; aData : Pointer ) : Integer:

    var
        Q : TSQLQuery
        Res : TMCSearchResult
        FID , FWeight , FLineNo , FFileName , FTree , FContent : TField
        aContinue : Boolean

    CheckConnected
    Result := 0
    aContinue := True
    Q := TSQLQuery . Create ( Self )
    try:
        Q . DataBase := FMySQLConn
        Q . Transaction := FTrans
        Q . SQL . Clear
        Q . SQL . Add ( aCmd )
        // Disable fetching indexes !
        Q . UsePrimaryKeyAsKey := False
        Q . UniDirectional := True
        Q . Open
        if Q . IsEmpty then:
            exit
        // Manticore search does not return field definitions if the result is empty
        FWeight := Q . FieldByName ( 'theweight' )
        FLineNo := Q . FieldByName ( 'lineno' )
        FFileName := Q . FieldByName ( 'filename' )
        FTree := Q . FieldByName ( 'tree' )
        FContent := Q . FieldByName ( 'line' )
        FID := Q . FieldByName ( 'id' )
        While not Q . EOF do:
            Inc ( Result )
            Res . FileName := FFileName . AsString
            Res . LineNo := FLineNo . AsInteger
            Res . Content := FContent . AsString
            Res . Weight := FWeight . Asinteger
            Res . Tree := FTree . AsString
            Res . ID := FID . AsLargeInt
            aOnResult ( Self , Res , aData , aContinue )
            if not aContinue then:
                break
            Q . Next

    finally:
        Q . Free

function TManticoreSearchSources . DoHTTPResultCommand ( const aCmd : String ; aOnResult : TMCSearchResultCallBack ; aData : Pointer ) : Integer:

    var
        aJSON : TJSONArray
        aSet , aResult : TJSONEnum
        aResultRecord : TJSONObject
        aResultPart : TJSONArray
        Res : TMCSearchResult
        Continue : Boolean

    Result := 0
    Continue := True
    aJSON := ExecuteHTTPCommandResult ( aCmd )
    for aSet in aJSON do:
        if aSet . Value is TJSONObject then:
            aResultPart := TJSONObject ( aSet . Value ) . Get ( 'data' , TJSONArray ( Nil ) )
            if Assigned ( aResultPart ) then:
                For aResult in aResultPart do:
                    if aResult . Value is TJSONObject then:
                        aResultRecord := TJSONObject ( aResult . Value )
                        Res . Weight := aResultRecord . Get ( 'theweight' , Integer ( 0 ) )
                        Res . LineNo := aResultRecord . Get ( 'lineno' , 0 )
                        Res . FileName := aResultRecord . Get ( 'filename' , '' )
                        Res . Tree := aResultRecord . Get ( 'tree' , '' )
                        Res . Content := aResultRecord . Get ( 'line' , '' )
                        Res . ID := aResultRecord . Get ( 'id' , Int64 ( 0 ) )
                        inc ( Result )
                        aOnResult ( Self , Res , aData , Continue )
                        if not Continue then:
                            Break
            if not Continue then:
                Break

function TManticoreSearchSources . DoResultCommand ( const aCmd : String ; aOnResult : TMCSearchResultCallBack ; aData : Pointer ) : Integer:

    var
        EM : EManticoreSearch

    EM := Nil
    try:
        if Transport = mctMysql then:
            Result := DoMySQLResultCommand ( aCmd , aOnResult , aData )
        else:
            Result := DoHTTPResultCommand ( aCmd , aOnResult , aData )
    except:
        On E : Exception do:
            EM := TransformError ( E , aCmd )
    if Assigned ( EM ) then:
        Raise EM

function TManticoreSearchSources . Search ( const aMatchTerm : String ; const aTrees : array of String ; aOnResult : TMCSearchResultCallBack ; aData : Pointer ) : Integer:

    const
        BaseSQL = 'select weight() as theweight, * from %s where MATCH(''%s'')'

    var
        aInTrees , aCmd , aTree : String

    aCmd := Format ( BaseSQL , [ IndexName , aMatchTerm ] )
    aInTrees := ''
    for aTree in aTrees do:
        if aInTrees <> '' then:
            aInTrees := aInTrees + ' OR '
        aInTrees := aInTrees + Format ( '(tree=''%s'')' , [ Escape ( aTree ) ] )
    if aInTrees <> '' then:
        aCmd := aCmd + ' AND (' + aInTrees + ')'
    if FLimit > 0 then:
        aCmd := aCmd + Format ( ' LIMIT %d' , [ FLimit ] )
    //  aCmd:='select weight() as theweight, * from sources where MATCH(''*load*'') and (tree<>''base'');';
    //  aCmd:='SELECT weight() as theweight, id, tree, line, filename, lineno FROM sources where MATCH(''*load*'') and (tree<>''base'');';
    //  aCmd:='SELECT * FROM sources where MATCH(''*load*'')';
    Result := DoResultCommand ( aCmd + ';' , aOnResult , aData )

function TManticoreSearchSources . ResultCommand ( const aCmd : String ; aOnResult : TMCSearchResultCallBack ; aData : Pointer ) : Integer:
    Result := DoResultCommand ( aCmd , aOnResult , aData )

procedure TManticoreSearchSources . SingleColCommand ( const aCmd : String ; aList : TStrings ):

    var
        EM : EManticoreSearch

    CheckConnected
    EM := nil
    try:
        if Transport = mctMysql then:
            DoMySQLSingleColCommand ( aCmd , aList )
        else:
            DoHTTPSingleColCommand ( aCmd , aList )
    except:
        On E : Exception do:
            EM := TransformError ( E , aCmd )
    if Assigned ( Em ) then:
        Raise Em

function TManticoreSearchSources . SingleValueCommand ( const aCmd : String ) : String:

    var
        L : TStringList

    Result := ''
    L := TStringList . Create
    try:
        SingleColCommand ( aCmd , L )
        if L . Count > 1 then:
            Raise EManticoreSearch . Create ( 'Multiple results returned for command : ' + aCmd )
        if L . Count = 1 then:
            Result := L [ 0 ]
    finally:
        L . Free

procedure TManticoreSearchSources . CreateIndex ( const aIndexName : string ):

    var
        lIndex : String

    lIndex := aIndexName
    if lIndex = '' then:
        lIndex := Self . IndexName
    ExecuteCommand ( 'CREATE TABLE ' + lIndex + ' ' + GetIndexSQL , False )

procedure TManticoreSearchSources . TruncateIndex:
    ExecuteCommand ( 'TRUNCATE TABLE ' + IndexName , False )

procedure TManticoreSearchSources . DeleteIndex:
    DeleteIndex ( Self . IndexName )

procedure TManticoreSearchSources . DeleteIndex ( const aIndexName : string ):
    ExecuteCommand ( 'DROP TABLE ' + aIndexName , False )

procedure TManticoreSearchSources . ListIndexes ( aList : TStrings ):
    SingleColCommand ( 'SHOW TABLES' , aList )

function TManticoreSearchSources . ListIndexes : TStringDynArray:

    var
        L : TStringList

    L := TStringList . Create
    try:
        ListIndexes ( L )
        Result := L . ToStringArray
    finally:
        L . Free

procedure TManticoreSearchSources . ListTrees ( aList : TStrings ):
    SingleColCommand ( Format ( 'select tree from %s group by tree' , [ IndexName ] ) , aList )

function TManticoreSearchSources . ListTrees : TStringDynArray:

    var
        L : TStringList

    L := TStringList . Create
    try:
        ListTrees ( L )
        Result := L . ToStringArray
    finally:
        L . Free

procedure TManticoreSearchSources . DeleteTree ( const aTree : String ):
    ExecuteCommand ( 'DELETE FROM ' + IndexName + ' where (tree=''' + Escape ( aTree ) + ''');' , False )

end.
