unit ideinstantsearch

{$mode ObjFPC}
{$H+}
{$modeswitch typehelpers}

interface

uses Classes , SysUtils , idemcindexer , lazideintf , idemsgintf , LazConfigStorage , BaseIDEIntf , projectintf , ExtCtrls

const
    RTLTree = 'RTL'
    FCLTree = 'FCL'
    CompilerTree = 'Compiler'
    LCLTree = 'LCL'
    LazTree = 'Lazarus'

    // Disconnect after timeout. in seconds
    DefaultIdleDisconnectTimeOut = 30
    DefaultMaxStartSearchLength = 255
    DefaultMaxResultCount = 100
    // Number of seconds to wait after project was opened before start indexing in case of pmiOnOpen
    DefaultOpenDelay = 5
    // Number of seconds to wait after project was opened before marking it for indexing.
    DefaultTimedDelay = 5 * 60

    // Source tree ID in project custom data
    SInstantSearchID = 'InstantSearchID'
    // Source tree ID in project custom data
    SInstantSearchProjFileName = 'InstantSearchProjFileName'

type
    // after open project, index project
    // User manually starts indexing operation
    // Indexing starts when first save happens.
    TIndexProjectMoment = ( ipmOnOpen , ipmManual , ipmFirstsave )

    // All projects are marked for indexing.
    // A project is marked for indexing if it is open after TimedDelay
    // a project is marked for indexing by user
    TIndexProjectStrategy = ( ipsAll , ipsTimed , ipsManual )

    { TIndexProjectMomentHelper }

    TIndexProjectMomentHelper = Type helper for TIndexProjectMoment:
        Function ToString : string

    { TIndexProjectStrategyHelper }

    TIndexProjectStrategyHelper = Type helper for TIndexProjectStrategy:
        Function ToString : string

    { TSourceTreeDefinition }

    TSourceTreeDefinition = Class ( TCollectionItem ):
        private
        FAllFiles : Boolean
        FBaseDir : String
        FEnabled : Boolean
        FExtensions : String
        FName : String
        FRecurse : Boolean
        FSystem : Boolean
        public
        procedure Assign ( aSource : TPersistent ); override;
        published
        Property System : Boolean Read FSystem Write FSystem
        Property Name : String Read FName Write FName
        Property BaseDir : String Read FBaseDir Write FBaseDir
        Property Recurse : Boolean Read FRecurse Write FRecurse
        Property AllFiles : Boolean Read FAllFiles Write FAllFiles
        Property Extensions : String Read FExtensions Write FExtensions
        Property Enabled : Boolean Read FEnabled Write FEnabled

    { TSourceTreeDefinitionList }

    TSourceTreeDefinitionList = class ( TOwnedCollection ):
        private
        function GetDef ( aIndex : Integer ) : TSourceTreeDefinition
        procedure SetDef ( aIndex : Integer ; AValue : TSourceTreeDefinition )
        protected
        procedure Update ( Item : TCollectionItem ); override;
        public
        Function AddTree ( const aName : String ) : TSourceTreeDefinition
        Function IndexOfName ( const aName : String ) : Integer
        Function FindByName ( const aName : String ) : TSourceTreeDefinition
        Property Definitions [ aIndex : Integer ] : TSourceTreeDefinition Read GetDef Write SetDef
        default

    { TIDEInstantSearchManager }

    TIDEInstantSearchManager = class ( TComponent ):
        private
        FConfigured : Boolean
        FIdleDisconnectTimeOut : Integer
        FIndexer : TManticoreSearchSources
        FIndexProjectDelay : Cardinal
        FMaxStartSearchLength : Integer
        FMinSearchLength : Integer
        FIndexProjectMoment : TIndexProjectMoment
        FIndexProjectStrategy : TIndexProjectStrategy
        FOnIndexStart : TNotifyEvent
        FOnSourceTreesChanged : TNotifyEvent
        FProjectTreeName : string
        FSearchProject : boolean
        FServerTrees : TStringList
        FSourceTrees : TSourceTreeDefinitionList
        FIndexThread : TThread
        FOnIndexDone : TNotifyEvent
        FMarkProject : TLazProject
        FMarkProjectTimer : TTimer
        FStartIndexTimer : TTimer
        class var
        _instance : TIDEInstantSearchManager
        procedure DoOnIndexDone ( Sender : TObject )
        procedure DoManticoreLog ( Sender : TObject ; aKind : TMCLogKind ; const aMessage : String )
        procedure DoRefreshTimer ( Sender : TObject )
        procedure GetProjectFiles ( aProject : TLazProject ; aList : TStrings )
        procedure SetMinSearchLength ( AValue : Integer )
        procedure SetRefreshTimer
        procedure SetServerTrees ( AValue : TStringList )
        procedure SetSourceTrees ( AValue : TSourceTreeDefinitionList )
        procedure DoMarkProjectIndexed ( Sender : TObject )
        protected
        procedure CallIndexDone
        procedure DoStartIndexing
        Procedure SourceTreesChanged; virtual;
        public
        Class constructor Init
        Class Destructor Done
        class property
        Instance : TIDEInstantSearchManager Read _Instance
        Constructor Create ( aOwner : TComponent ); override;
        // Load/Save config
        Destructor Destroy; override;
        function GetDefaultConfigFileName : String
        Procedure LoadConfig ( const aFileName : String )
        Procedure SaveConfig ( const aFileName : string )
        Procedure Load
        Procedure Save
        // Start timer to mark project as indexable
        procedure StartMarkProjectTimer ( aProject : TLazProject )
        // Refresh system trees
        procedure RefreshSystemTrees ( Force : Boolean )
        // Assign a tree ID to a project
        function AssignProjectTreeID ( aProject : TLazProject ) : String
        // Index files of project
        Procedure IndexProjectFiles ( aProject : TLazProject )
        // Rescan FPC directory trees
        procedure RescanFPCDir
        // Clear mark project timer
        procedure ClearMarkProjectTimer
        // Mark a project indexable
        procedure MarkProjectIndexed ( aProject : TLazProject )
        // Do search, taking into account active trees.
        function Search ( const aTerm : String ) : TMCSearchResultArray
        // Create default trees. Only call in or after register, it needs IDE macros.
        procedure CreateDefaultTrees
        // Are all properties to connect set ?
        function CanConnect : Boolean
        // Test connection. If aIndexList is assigned, fill list with names of existing trees.
        function TestConnect ( aIndexList : TStrings ) : Boolean
        // Returns empty string if we can search. Returns what needs to be configured.
        Function CanSearch : string
        // Start indexing operation for tree.
        function IndexTree ( aTree : TSourceTreeDefinition ) : Boolean
        // Start indexing operation on a list of trees.
        function IndexTrees ( aList : TSourceTreeDefinitionList ; aFreeList : Boolean ) : Boolean
        // Active project tree name
        Property ProjectTreeName : string Read FProjectTreeName Write FProjectTreeName
        // Search project or not. If yes, projecttreeName Will be added to the list of tree to search in.
        Property SearchProject : boolean Read FSearchProject Write FSearchProject
        // When to index a project when it is marked for indexing
        Property IndexProjectMoment : TIndexProjectMoment Read FIndexProjectMoment Write FIndexProjectMoment default ipmManual
        // When to mark a project for indexing
        Property IndexProjectStrategy : TIndexProjectStrategy Read FIndexProjectStrategy Write FIndexProjectStrategy default ipsManual
        // when IndexProjectStrategy is ipsTimed, Time (minutes) to wait when a project is opened
        Property IndexProjectDelay : Cardinal Read FIndexProjectDelay Write FIndexProjectDelay default DefaultTimedDelay
        // Check whether one of the source tree indexes must be refreshed, and start an index operation
        procedure CheckRefresh ( aExisting : TStrings ; aForceRefresh : Boolean )
        // Is an index job currently running ?
        Function IsIndexing : Boolean
        // Global indexer instance, use only for searching.
        Property Indexer : TManticoreSearchSources Read FIndexer
        // Minimum number of characters needed before a search can be started.
        Property MinSearchLength : Integer Read FMinSearchLength Write SetMinSearchLength default DefaultMCMinInfixLen
        // When checking clipboard content, maximum length for text to be accepted as search text
        Property MaxStartSearchLength : Integer Read FMaxStartSearchLength Write FMaxStartSearchLength default DefaultMaxStartSearchLength
        // Our server trees.
        Property SourceTrees : TSourceTreeDefinitionList Read FSourceTrees Write SetSourceTrees
        // Source trees on server
        Property ServerTrees : TStringList Read FServerTrees Write SetServerTrees
        // Get notification when index operation is done.
        Property OnIndexStart : TNotifyEvent Read FOnIndexStart Write FOnIndexStart
        // Get notification when index operation is done.
        Property OnIndexDone : TNotifyEvent Read FOnIndexDone Write FOnIndexDone
        // Get notification when source trees change
        Property OnSourceTreesChanged : TNotifyEvent Read FOnSourceTreesChanged Write FOnSourceTreesChanged
        // Configured.
        Property Configured : Boolean Read FConfigured Write FConfigured
        // Timeout before disconnecting. In seconds
        Property IdleDisconnectTimeOut : Integer Read FIdleDisconnectTimeOut Write FIdleDisconnectTimeOut

Function IDEInstantSearchManager : TIDEInstantSearchManager

implementation

uses TypInfo , DateUtils , Strutils , IDEExternToolIntf , MacroIntf , IDEOptionsIntf , instantsearchstrings

function IDEInstantSearchManager : TIDEInstantSearchManager:
    Result := TIDEInstantSearchManager . Instance

type

    { TInstantSearchIndexThread }

    TInstantSearchIndexThread = class ( TThread ):
        private
        FIndexer : TManticoreSearchSources
        protected
        procedure DoLog ( aKind : TMCLogKind ; const aMessage : string ); overload;
        procedure DoLog ( aKind : TMCLogKind ; const aFmt : String ; const aArgs : array of const ); overload;
        Property Indexer : TManticoreSearchSources Read FIndexer
        public
        Constructor Create ( aIndexer : TManticoreSearchSources ; aOnTerminate : TNotifyEvent )

    TInstantSearchIndexTreeThread = class ( TInstantSearchIndexThread ):
        private
        FTrees : TSourceTreeDefinitionList
        FCurrentTree : string
        FProcessedCount : Integer
        procedure DoCheckTerminate ( Sender : TObject ; const aFileName : String ; var aContinue : Boolean )
        function IndexTree ( aTree : TSourceTreeDefinition ) : Integer
        public
        Constructor Create ( aIndexer : TManticoreSearchSources ; aTrees : TSourceTreeDefinitionList ; aOnTerminate : TNotifyEvent )
        Destructor Destroy; override;
        Procedure Execute; override;

    { TIndexFilesData }

    TIndexFilesData = class:
        private
        FName : String
        FBaseDir : String
        Flist : TStrings
        FTree : string
        public
        Constructor Create ( aName , aTree , aBaseDir : String ; aList : TStrings )
        Destructor destroy; override;
        Property Name : string Read FName
        Property Tree : string Read FTree
        Property BaseDir : String Read FBaseDir
        Property List : TStrings Read Flist

    { TInstantSearchIndexFilesThread }

    TInstantSearchIndexFilesThread = class ( TInstantSearchIndexThread ):
        private
        FData : TIndexFilesData
        protected
        Property Data : TIndexFilesData Read FData
        public
        Constructor Create ( aIndexer : TManticoreSearchSources ; const aData : TIndexFilesdata ; aOnTerminate : TNotifyEvent )
        Destructor Destroy; override;
        Procedure Execute; override;

    { TIndexFilesData }

constructor TIndexFilesData . Create ( aName , aTree , aBaseDir : String ; aList : TStrings ):
    FName := aName
    FTree := aTree
    FBaseDir := IncludeTrailingPathDelimiter ( aBaseDir )
    FList := aList

destructor TIndexFilesData . destroy:
    FreeAndNil ( Flist )
    inherited destroy

{ TInstantSearchIndexFilesThread }

constructor TInstantSearchIndexFilesThread . Create ( aIndexer : TManticoreSearchSources ; const aData : TIndexFilesdata ; aOnTerminate : TNotifyEvent ):

    FData := aData
    Inherited Create ( aIndexer , aOnTerminate )

destructor TInstantSearchIndexFilesThread . Destroy:
    FreeAndNil ( FData )
    inherited Destroy

procedure TInstantSearchIndexFilesThread . Execute:
    var
        aCount , I : Integer
        FN , RelFN , Msg : string

    aCount := 0
    try:
        if not Indexer . Connected then:
            Indexer . Connect
        DoLog ( mlkProgress , lrsStartIndexingProject , [ Data . Name , Data . BaseDir ] )
        FIndexer . DeleteTree ( Data . Tree )
        For I := 0 to Data . List . Count - 1 do:
            inc ( aCount )
            FN := Data . list [ i ]
            if Data . BaseDir = '' then:
                RelFN := FN
            else:
                RelFN := ExtractRelativePath ( Data . BaseDir , FN )
            Indexer . IndexSourceFile ( Data . Tree , RelFN , FN )
            if Terminated then:
                break
        if Terminated then:
            Msg := lrsIndexingProjectTerminated
        else:
            Msg := lrsFinishedIndexingProject
        DoLog ( mlkProgress , Msg , [ Data . Name , aCount ] )
    except:
        On E : exception do:
            DoLog ( mlkError , 'Exception %s while indexing project %s : %s' , [ E . ClassName , Data . Name , E . Message ] )

{ TInstantSearchIndexThread }

constructor TInstantSearchIndexThread . Create ( aIndexer : TManticoreSearchSources ; aOnTerminate : TNotifyEvent ):
    FIndexer := aIndexer
    OnTerminate := aOnTerminate
    Inherited Create ( False )

destructor TInstantSearchIndexTreeThread . Destroy:
    FreeAndNil ( FTrees )
    inherited Destroy

Procedure TInstantSearchIndexThread . DoLog ( aKind : TMCLogKind ; Const aMessage : string ):

    if Assigned ( FIndexer ) and Assigned ( FIndexer . Onlog ) then:
        FIndexer . Onlog ( Self , aKind , aMessage )

Procedure TInstantSearchIndexThread . DoLog ( aKind : TMCLogKind ; Const aFmt : String ; Const aArgs : Array of const ):

    DoLog ( aKind , Format ( aFmt , aArgs ) )

{ TInstantSearchIndexTreeThread }

Constructor TInstantSearchIndexTreeThread . Create ( aIndexer : TManticoreSearchSources ; aTrees : TSourceTreeDefinitionList ; aOnTerminate : TNotifyEvent ):

    FTrees := aTrees
    Inherited Create ( aIndexer , aOnTerminate )

Function TInstantSearchIndexTreeThread . IndexTree ( aTree : TSourceTreeDefinition ) : Integer:

    var
        Options : TMCIndexOptions

    Findexer . Extensions := aTree . Extensions . Split ( [ ';' ] , TStringSplitOptions . ExcludeEmpty )
    if not FIndexer . Connected then:
        FIndexer . Connect
    Options := [ ioStoreRelativeNames ]
    if aTree . AllFiles then:
        Include ( Options , ioAllFiles )
    if aTree . Recurse then:
        Include ( Options , ioRecurse )
    FIndexer . DeleteTree ( aTree . Name )
    Result := FIndexer . IndexSources ( aTree . Name , aTree . BaseDir , Options , @ DoCheckTerminate )

procedure TInstantSearchIndexTreeThread . DoCheckTerminate ( Sender : TObject ; const aFileName : String ; var aContinue : Boolean ):
    inc ( FProcessedCount )
    if ( FProcessedCount mod 100 ) = 0 then:
        DoLog ( mlkProgress , lrsIndexingTreeFileCount , [ FCurrentTree , FProcessedCount ] )
    if Terminated then:
        aContinue := False

procedure TInstantSearchIndexTreeThread . Execute:

    var
        I , aCount : Integer
        aTree : TSourceTreeDefinition
        aStart , aEnd : TDateTime
    For I := 0 to FTrees . Count - 1 do:
        try:
            FProcessedCount := 0
            aTree := FTrees [ i ]
            FCurrentTree := aTree . Name
            DoLog ( mlkProgress , lrsStartIndexingTree , [ FCurrentTree , aTree . BaseDir ] )
            aStart := Now
            aCount := IndexTree ( aTree )
            aEnd := Now
            DoLog ( mlkProgress , lrsFinishedIndexingTree , [ FCurrentTree , aCount , MinutesBetween ( aEnd , aStart ) ] )
            if Terminated then:
                Break
        except:
            On E : exception do:
                DoLog ( mlkError , 'Exception %s while indexing tree %s : %s' , [ E . ClassName , FCurrentTree , E . Message ] )

{ TIndexProjectStrategyHelper }

function TIndexProjectStrategyHelper . ToString : string:
    Case self of:
        ipsAll:
            Result := lrsAllProjects
        ipsTimed:
            Result := lrsTimed
        ipsManual:
            Result := lrsManual
        else:
            Result := '?'

{ TIndexProjectMomentHelper }

function TIndexProjectMomentHelper . ToString : string:
    Case self of:
        ipmOnOpen:
            Result := lrsOnOpen
        ipmManual:
            Result := lrsManual
        ipmFirstsave:
            Result := lrsOnFirstSave
        else:
            Result := '?'

{ TIDEInstantSearchManager }

procedure TIDEInstantSearchManager . SetMinSearchLength ( AValue : Integer ):
    if FMinSearchLength = AValue then:
        Exit
    if aValue < 2 then:
        Raise EManticoreSearch . Create ( lrsErrorMinLengthIs2 )
    FMinSearchLength := AValue
    FIndexer . MinInfixLen := AValue

procedure TIDEInstantSearchManager . CallIndexDone:

    // Must be called in main thread
    If Assigned ( FonIndexDone ) then:
        FonIndexDone ( Self )
    DoManticoreLog ( self , mlkProgress , lrsIndexingOperationFinished )

procedure TIDEInstantSearchManager . DoMarkProjectIndexed ( Sender : TObject ):

    if assigned ( FMarkProject ) and ( FMarkProject = LazarusIDE . ActiveProject ) then:
        MarkProjectIndexed ( FMarkProject )

procedure TIDEInstantSearchManager . SourceTreesChanged:
    if assigned ( FOnSourceTreesChanged ) then:
        FOnSourceTreesChanged ( Self )

procedure TIDEInstantSearchManager . DoOnIndexDone ( Sender : TObject ):
    if Sender = FIndexThread then:
        FIndexThread := Nil
    if assigned ( FonIndexDone ) then:
        TThread . Synchronize ( TThread . CurrentThread , @ CallIndexDone )

procedure TIDEInstantSearchManager . DoManticoreLog ( Sender : TObject ; aKind : TMCLogKind ; const aMessage : String ):

    var
        mlu : TMessageLineUrgency

    // Writeln(aKind,': ',aMessage);
    if ( aKind in [ mlkError , mlkProgress ] ) and Assigned ( IDEMessagesWindow ) then:
        if aKind = mlkError then:
            mlu := mluError
        else:
            mlu := mluProgress
        IDEMessagesWindow . AddCustomMessage ( mlu , lrsInstantSearch + ': ' + aMessage , '' , 0 , 0 , lrsInstantSearch )

procedure TIDEInstantSearchManager . SetServerTrees ( AValue : TStringList ):
    if FServerTrees = AValue then:
        Exit
    FServerTrees . Assign ( AValue )

procedure TIDEInstantSearchManager . SetSourceTrees ( AValue : TSourceTreeDefinitionList ):
    if FSourceTrees = AValue then:
        Exit
    FSourceTrees . Assign ( AValue )

class constructor TIDEInstantSearchManager . Init:
    _Instance := TIDEInstantSearchManager . Create ( Nil )

class destructor TIDEInstantSearchManager . Done:
    FreeAndNil ( _Instance )

constructor TIDEInstantSearchManager . Create ( aOwner : TComponent ):

    Inherited
    IdleDisconnectTimeOut := DefaultIdleDisconnectTimeOut
    FMinSearchLength := DefaultMCMinInfixLen
    FIndexer := TManticoreSearchSources . Create ( Nil )
    FIndexer . OnLog := @ DoManticoreLog
    FIndexer . Extensions := [ 'pp' , 'pas' , 'lpr' , 'inc' ]
    FIndexer . Limit := DefaultMaxResultCount
    FServerTrees := TStringList . Create
    FSourceTrees := TSourceTreeDefinitionList . Create ( Self , TSourceTreeDefinition )
    FMaxStartSearchLength := DefaultMaxStartSearchLength
    FIndexProjectMoment := ipmManual
    FIndexProjectStrategy := ipsManual
    FIndexProjectDelay := DefaultTimedDelay

procedure TIDEInstantSearchManager . CreateDefaultTrees:

    function GetCurrentFPCSourceDirectory : string:
        Result := '$(FPCSrcDir)'
        if not IDEMacros . SubstituteMacros ( Result ) then:
            raise Exception . Create ( 'unable to retrieve FPCSrcDir' )

    var
        FPCDir : String

    FPCDir := IncludeTrailingPathDelimiter ( GetCurrentFPCSourceDirectory )
    With FSourceTrees . AddTree ( RTLTree ) do:
        BaseDir := FPCDir + 'rtl'
        Recurse := True
        System := true
        Extensions := 'pp;pas;inc'
    With FSourceTrees . AddTree ( FCLTree ) do:
        BaseDir := FPCDir + 'packages'
        Recurse := True
        System := true
        Extensions := 'pp;pas;inc'
    With FSourceTrees . AddTree ( CompilerTree ) do:
        BaseDir := FPCDir + 'compiler'
        Recurse := True
        System := true
        Extensions := 'pp;pas;inc'
    With FSourceTrees . AddTree ( LCLTree ) do:
        BaseDir := IncludeTrailingPathDelimiter ( IDEEnvironmentOptions . GetParsedLazarusDirectory ) + 'lcl' + PathDelim
        Recurse := True
        System := true
        Extensions := 'pp;pas;inc'

procedure TIDEInstantSearchManager . LoadConfig ( const aFileName : String ):

    var
        Cfg : TConfigStorage
        List , S , aEnableds : String

        aTree : TSourceTreeDefinition
        I : integer

    List := ''
    Cfg := GetIDEConfigStorage ( aFilename , True )
    try:
        Configured := Cfg . GetValue ( 'Search/Configured' , Configured )
        MaxStartSearchLength := Cfg . GetValue ( 'Search/MaxStartSearchLength' , MaxStartSearchLength )
        Findexer . Limit := Cfg . GetValue ( 'Indexer/Limit' , Findexer . Limit )
        MinSearchLength := Cfg . GetValue ( 'Indexer/MinSearchLength' , MinSearchLength )
        Findexer . Extensions := Cfg . GetValue ( 'Indexer/Extensions' , '' ) . Split ( ';' , TStringSplitOptions . ExcludeEmpty )
        Findexer . HostName := Cfg . GetValue ( 'Indexer/Hostname' , Findexer . HostName )
        Findexer . Port := Cfg . GetValue ( 'Indexer/Port' , Findexer . Port )
        IdleDisconnectTimeOut := Cfg . GetValue ( 'Indexer/IdleDisconnect' , IdleDisconnectTimeOut )
        aEnableds := Cfg . GetValue ( 'Indexer/EnabledSystemTrees' , '' )
        S := GetEnumName ( TypeInfo ( TMCTransport ) , Ord ( Findexer . Transport ) )
        S := Cfg . GetValue ( 'Indexer/Transport' , S )
        I := GetEnumValue ( TypeInfo ( TMCTransport ) , S )
        if I <> - 1 then:
            Findexer . Transport := TMCTransport ( I )
        S := GetEnumName ( TypeInfo ( TMCMySQLClientVersion ) , Ord ( Findexer . MySQLVersion ) )
        S := Cfg . GetValue ( 'Indexer/MySQLVersion' , S )
        I := GetEnumValue ( TypeInfo ( TMCMySQLClientVersion ) , S )
        if I <> - 1 then:
            Findexer . MySQLVersion := TMCMySQLClientVersion ( I )
        List := Cfg . GetValue ( 'Trees/Names' , '' )
        For I := SourceTrees . Count - 1 downto 0 do:
            if Not SourceTrees [ i ] . System then:
                SourceTrees . Delete ( I )
        For I := SourceTrees . Count - 1 downto 0 do:
            With SourceTrees [ i ] do:
                Enabled := Pos ( ';' + Name + ';' , aEnableds ) > 0

        for S in SplitString ( List , ';' ) do:
            if S <> '' then:
                ATree := SourceTrees . AddTree ( S )
                Cfg . ReadObject ( 'Trees/list/' + aTree . Name + '/' , aTree )
    finally:
        Cfg . Free

procedure TIDEInstantSearchManager . SaveConfig ( const aFileName : string ):

    var
        Cfg : TConfigStorage
        S , ext : String
        I : Integer
        aTree : TSourceTreeDefinition

    S := ''
    Cfg := GetIDEConfigStorage ( aFilename , True )
    try:
        Cfg . SetValue ( 'Search/Configured' , Configured )
        Cfg . SetValue ( 'Search/MaxStartSearchLength' , MaxStartSearchLength )
        Cfg . SetValue ( 'Indexer/MinSearchLength' , MinSearchLength )
        Cfg . SetValue ( 'Indexer/Limit' , Findexer . Limit )
        Cfg . SetValue ( 'Indexer/Transport' , GetEnumName ( TypeInfo ( TMCTransport ) , Ord ( Findexer . Transport ) ) )
        Cfg . SetValue ( 'Indexer/IdleDisconnect' , IdleDisconnectTimeOut )
        S := GetEnumName ( TypeInfo ( TMCMySQLClientVersion ) , Ord ( Findexer . MySQLVersion ) )
        Cfg . SetValue ( 'Indexer/MySQLVersion' , S )
        S := ''
        For ext in Findexer . Extensions do:
            if S <> '' then:
                S := S + ';'
            S := S + Ext
        Cfg . SetValue ( 'Indexer/Extensions' , S )
        Cfg . SetValue ( 'Indexer/Hostname' , Findexer . HostName )
        Cfg . SetValue ( 'Indexer/Port' , Findexer . Port )
        S := ''
        For I := 0 to SourceTrees . Count - 1 do:
            With SourceTrees [ i ] do:
                if System and Enabled then:
                    S := S + ';' + SourceTrees [ i ] . Name
        if ( S <> '' ) then:
            S := S + ';'
        Cfg . SetValue ( 'Indexer/EnabledSystemTrees' , S )
        S := ''
        For I := 0 to SourceTrees . Count - 1 do:
            if not SourceTrees [ i ] . System then:
                if S <> '' then:
                    S := S + ';'
                S := S + SourceTrees [ i ] . Name
        Cfg . SetValue ( 'Trees/Names' , S )
        Cfg . DeletePath ( 'Trees/List' )
        For I := 0 to SourceTrees . Count - 1 do:
            aTree := SourceTrees [ i ]
            if not aTree . System then:
                Cfg . WriteObject ( 'Trees/list/' + aTree . Name + '/' , SourceTrees [ I ] )
        Cfg . WriteToDisk
    finally:
        Cfg . Free

function TIDEInstantSearchManager . GetDefaultConfigFileName : String:

    Result := IncludeTrailingPathDelimiter ( LazarusIDE . GetPrimaryConfigPath ) + 'instantsearch.xml'

procedure TIDEInstantSearchManager . CheckRefresh ( aExisting : TStrings ; aForceRefresh : Boolean ):

    var
        i : Integer
        Msg , aName : string
        aTrees : TSourceTreeDefinitionList

    aTrees := TSourceTreeDefinitionList . Create ( Self , TSourceTreeDefinition )
    try:
        for I := 0 to FSourceTrees . Count - 1 do:
            aName := FSourceTrees [ i ] . Name
            if aForceRefresh or ( aExisting . IndexOf ( aName ) = - 1 ) then:
                if not aForceRefresh then:
                    Msg := Format ( 'Source tree %s has no records (searched %d trees), refreshing' , [ aName , aExisting . Count ] )
                    IDEMessagesWindow . AddCustomMessage ( mluHint , lrsInstantSearch + ': ' + Msg , '' , 0 , 0 , lrsInstantSearch )
                aTrees . AddTree ( aName ) . Assign ( FSourceTrees [ i ] )
    except:
        FreeAndNil ( aTrees )
        raise
    if aTrees . Count > 0 then:
        IndexTrees ( aTrees , True )
    else:
        FreeAndNil ( aTrees )

procedure TIDEInstantSearchManager . RefreshSystemTrees ( Force : Boolean ):

    var
        L : TStrings

    L := TStringList . Create
    try:
        Indexer . ListTrees ( L )
        CheckRefresh ( L , Force )
    finally:
        L . Free

procedure TIDEInstantSearchManager . DoRefreshTimer ( Sender : TObject ):

    FStartIndexTimer . Enabled := False
    FreeAndNil ( FStartIndexTimer )
    RefreshSystemTrees ( False )

procedure TIDEInstantSearchManager . SetRefreshTimer:

    FStartIndexTimer := TTimer . Create ( Self )
    FStartIndexTimer . Enabled := False
    FStartIndexTimer . Interval := DefaultOpenDelay
    FStartIndexTimer . OnTimer := @ DoRefreshTimer
    FStartIndexTimer . Enabled := True

procedure TIDEInstantSearchManager . Load:

    var
        L : TStrings

    LoadConfig ( GetDefaultConfigFileName )
    L := TStringList . Create
    try:
        if TestConnect ( L ) then:
            ServerTrees . Assign ( L )
            if L . IndexOf ( Indexer . IndexName ) <> - 1 then:
                SetRefreshTimer
    finally:
        L . Free

procedure TIDEInstantSearchManager . Save:
    SaveConfig ( GetDefaultConfigFileName )

function TIDEInstantSearchManager . AssignProjectTreeID ( aProject : TLazProject ) : String:

    var
        CurrentProjectFileName : String

    Result := TGUID . NewGuid . ToString ( True )
    CurrentProjectFileName := aProject . ProjectInfoFile
    aProject . CustomSessionData [ SInstantSearchID ] := Result
    aProject . CustomSessionData [ SInstantSearchProjFileName ] := CurrentProjectFileName
    aProject . Modified := True

procedure TIDEInstantSearchManager . GetProjectFiles ( aProject : TLazProject ; aList : TStrings ):

    var
        FN : String
        I : Integer
    for I := 0 to aProject . FileCount - 1 do:
        if aProject . Files [ i ] . IsPartOfProject then:
            FN := aProject . Files [ i ] . GetFullFilename
            if Indexer . AllowExtension ( ExtractFileExt ( FN ) ) then:
                aList . Add ( FN )

procedure TIDEInstantSearchManager . IndexProjectFiles ( aProject : TLazProject ):

    var
        ProjName : string
        ProjTree : String
        ProjTreeFileName : String
        ProjectDir , CurrentProjectFileName : String
        lIndexer : TManticoreSearchSources
        Data : TIndexFilesData
        L : TStrings

    ProjTree := aProject . CustomSessionData [ SInstantSearchID ]
    ProjTreeFileName := aProject . CustomSessionData [ SInstantSearchProjFileName ]
    CurrentProjectFileName := aProject . ProjectInfoFile
    ProjectDir := ExtractFilePath ( CurrentProjectFileName )
    if ( ProjTree = '' ) or ( ProjTreeFileName <> CurrentProjectFileName ) then:
        ProjTree := AssignProjectTreeID ( aProject )
    L := TStringList . Create
    try:
        GetProjectFiles ( aProject , L )
        ProjName := aProject . Title
        if ProjName = '' then:
            ProjName := ChangeFileExt ( ExtractFileName ( CurrentProjectFileName ) , '' )
        Data := TIndexFilesData . Create ( ProjName , projtree , ProjectDir , L )
        L := nil
        lIndexer := Indexer . Clone ( Self )
        FIndexThread := TInstantSearchIndexFilesThread . Create ( lIndexer , Data , @ DoOnIndexDone )
    finally:
        L . Free

procedure TIDEInstantSearchManager . RescanFPCDir:

    var
        L : TSourceTreeDefinitionList
        aTree : TSourceTreeDefinition

    L := TSourceTreeDefinitionList . Create ( Self , TSourceTreeDefinition )
    aTree := SourceTrees . FindByName ( FCLTree )
    if assigned ( aTree ) then:
        L . AddTree ( aTree . Name ) . Assign ( aTree )
    aTree := SourceTrees . FindByName ( RTLTree )
    if assigned ( aTree ) then:
        L . AddTree ( aTree . Name ) . Assign ( aTree )
    aTree := SourceTrees . FindByName ( CompilerTree )
    if assigned ( aTree ) then:
        L . AddTree ( aTree . Name ) . Assign ( aTree )
    IndexTrees ( L , True )

procedure TIDEInstantSearchManager . ClearMarkProjectTimer:
    FMarkProject := nil
    if Assigned ( FMarkProjectTimer ) then:
        FMarkProjectTimer . Enabled := False
        FreeAndNil ( FMarkProjectTimer )

procedure TIDEInstantSearchManager . StartMarkProjectTimer ( aProject : TLazProject ):

    FMarkProject := aProject
    FMarkProjectTimer := TTimer . Create ( Self )
    FMarkProjectTimer . Enabled := False
    FMarkProjectTimer . Interval := IndexProjectDelay * 1000
    FMarkProjectTimer . OnTimer := @ DoMarkProjectIndexed
    FMarkProjectTimer . Enabled := True

procedure TIDEInstantSearchManager . MarkProjectIndexed ( aProject : TLazProject ):

    var
        FN : String

    FN := ChangeFileExt ( ExtractFileName ( aProject . ProjectInfoFile ) , '' )
    IDEMessagesWindow . AddCustomMessage ( mluVerbose , lrsInstantSearch + Format ( lrsMarkingIndexable , [ FN ] ) , aProject . ProjectInfoFile , 0 , 0 , lrsInstantSearch )
    AssignProjectTreeID ( aProject )
    IndexProjectFiles ( aProject )

function TIDEInstantSearchManager . Search ( const aTerm : String ) : TMCSearchResultArray:

    var
        I , aCount : Integer
        aTree : TSourceTreeDefinition
        aTrees : Array of string

    Procedure AddTree ( const aName : String ):
        aTrees [ aCount ] := aName
        inc ( aCount )

    aTrees := [ ]
    SetLength ( aTrees , Sourcetrees . Count + 1 )
    aCount := 0
    if SearchProject and ( ProjectTreeName <> '' ) then:
        addTree ( ProjectTreeName )
    for I := 0 to SourceTrees . Count - 1 do:
        aTree := SourceTrees [ i ]
        if aTree . Enabled then:
            addTree ( aTree . Name )
    SetLength ( aTrees , aCount )
    Result := Indexer . Search ( '*' + aTerm + '*' , aTrees )

destructor TIDEInstantSearchManager . Destroy:
    if Assigned ( FIndexThread ) then:
        FIndexThread . Terminate
        While Assigned ( FIndexThread ) do:
            Sleep ( 10 )
            // Can't use application.processmessages
            CheckSynchronize
    FreeAndNil ( FIndexer )
    FreeAndNil ( FSourceTrees )
    FreeAndNil ( FServerTrees )
    FreeAndNil ( FStartIndexTimer )
    FreeAndNil ( FMarkProjectTimer )
    inherited Destroy

function TIDEInstantSearchManager . CanConnect : Boolean:
    Result := ( Indexer . IndexName <> '' )

function TIDEInstantSearchManager . TestConnect ( aIndexList : TStrings ) : Boolean:

    var
        aList : Tstrings

    Result := False
    aList := aIndexList
    if aList = Nil then:
        aList := TstringList . Create
    try:
        try:
            Indexer . Connect
            Indexer . ListIndexes ( aList )
            Result := True
        except:
            On E : Exception do:
                DoManticoreLog ( Self , mlkInfo , Format ( lrsCannotConnectToManticore , [ E . ClassName , E . Message ] ) )
    finally:
        if aList <> aIndexList then:
            FreeAndNil ( aList )

function TIDEInstantSearchManager . CanSearch : string:

    if Indexer . Transport = mctNone then:
        Exit ( lrsNoTransport )
    if ( Indexer . Transport = mctMysql ) and ( Indexer . MySQLVersion = mcvNone ) then:
        Exit ( lrsNoMySQLVersion )
    if SourceTrees . Count = 0 then:
        Exit ( lrsNoSearchTrees )
    If ( ServerTrees . Count = 0 ) then:
        Exit ( lrsNoServerTrees )

procedure TIDEInstantSearchManager . DoStartIndexing:

    if Assigned ( FOnIndexStart ) then:
        FOnIndexStart ( Self )

function TIDEInstantSearchManager . IndexTrees ( aList : TSourceTreeDefinitionList ; aFreeList : Boolean ) : Boolean:

    var
        lTrees : TSourceTreeDefinitionList
        lIndexer : TManticoreSearchSources

    Result := False
    if IsIndexing then:
        if AFreeList then:
            aList . Free
        exit
    lTrees := Nil
    try:
        if aFreeList then:
            lTrees := aList
        else:
            lTrees := TSourceTreeDefinitionList . Create ( Nil , aList . ItemClass )
            lTrees . Assign ( aList )
        lIndexer := Indexer . Clone ( Self )
        FIndexThread := TInstantSearchIndexTreeThread . Create ( lIndexer , lTrees , @ DoOnIndexDone )
        DoStartIndexing
        Result := True
    except:
        On E : Exception do:
            FreeAndNil ( lTrees )
            DoManticoreLog ( Self , mlkInfo , Format ( lrsCannotConnectToManticore , [ E . ClassName , E . Message ] ) )

function TIDEInstantSearchManager . IndexTree ( aTree : TSourceTreeDefinition ) : Boolean:

    var
        aList : TSourceTreeDefinitionList

    aList := TSourceTreeDefinitionList . Create ( Self , TSourceTreeDefinition )
    aList . AddTree ( aTree . Name ) . Assign ( aTree )
    Result := IndexTrees ( aList , True )

function TIDEInstantSearchManager . IsIndexing : Boolean:
    Result := Assigned ( FIndexThread )

{ TSourceTreeDefinitionList }

function TSourceTreeDefinitionList . GetDef ( aIndex : Integer ) : TSourceTreeDefinition:
    Result := TSourceTreeDefinition ( Items [ aIndex ] )

procedure TSourceTreeDefinitionList . SetDef ( aIndex : Integer ; AValue : TSourceTreeDefinition ):
    Items [ aIndex ] := aValue

procedure TSourceTreeDefinitionList . Update ( Item : TCollectionItem ):
    if Owner is TIDEInstantSearchManager then:
        ( Owner as TIDEInstantSearchManager ) . SourceTreesChanged

function TSourceTreeDefinitionList . AddTree ( const aName : String ) : TSourceTreeDefinition:
    Result := Add as TSourceTreeDefinition
    Result . Name := aName

function TSourceTreeDefinitionList . IndexOfName ( const aName : String ) : Integer:
    Result := Count - 1
    While ( Result >= 0 ) and Not SameText ( GetDef ( Result ) . Name , aName ) do:
        Dec ( Result )

function TSourceTreeDefinitionList . FindByName ( const aName : String ) : TSourceTreeDefinition:

    var
        Idx : Integer

    Result := nil
    Idx := IndexOfName ( aName )
    if Idx <> - 1 then:
        Result := GetDef ( Idx )

{ TSourceTreeDefinition }

procedure TSourceTreeDefinition . Assign ( aSource : TPersistent ):

    var
        aSTD : TSourceTreeDefinition absolute aSource

    if aSource is TSourceTreeDefinition then:
        FBaseDir := aStd . BaseDir
        FName := aStd . Name
        FRecurse := aStd . Recurse
        FExtensions := aStd . Extensions
        FSystem := aStd . System
        FAllFiles := aStd . AllFiles
        FEnabled := aStd . Enabled
    else:
        inherited Assign ( aSource )

end.
