unit FileBrowserTypes

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Contnrs

type
    TStartDir = ( sdProjectDir , sdLastOpened , sdCustomDir )
    TRootDir = ( rdProjectDir , rdUserDir , rdRootDir , rdCustomDir )

    EFileEntry = Class ( Exception )

    TEntryType = ( etDirectory , etFile , etSymlink )
    TEntryTypes = Set of TEntryType

    TReadEntryOption = ( reoHiddenFiles , reoRecurse , reoFollowSymlinks )
    TReadEntryOptions = Set of TReadEntryOption

const
    AllEntryTypes = [ Low ( TEntryType ) .. High ( TEntryType ) ]

type
    { TFileSystemEntry }

    TFileSystemEntry = Class ( TObject ):
        private
        FName : String
        FParent : TFileSystemEntry
        protected
        function GetChildCount : Integer; virtual;
        function GetEntry ( index : integer ) : TFileSystemEntry; virtual;
        public
        Constructor Create ( aParent : TFileSystemEntry ; const aName : string ); virtual;
        Procedure AddEntry ( aEntry : TFileSystemEntry ); virtual;
        Class function EntryType : TEntryType; virtual; abstract;
        function AbsolutePath : String
        Procedure Clear; virtual;
        Procedure ReadEntries ( aOptions : TReadEntryOptions ); virtual;
        Function HasEntries ( aShowHidden : Boolean ; aTypes : TEntryTypes = AllEntryTypes ) : Boolean; virtual;
        Property EntryCount : Integer Read GetChildCount
        Property Entries [ index : integer ] : TFileSystemEntry Read GetEntry
        default
        Property Name : String Read FName
        Property Parent : TFileSystemEntry Read FParent
    TFileSystemEntryArray = Array of TFileSystemEntry

    { TSymlinkEntry }

    TSymlinkEntry = Class ( TFileSystemEntry ):
        private
        FTarget : String
        public
        Constructor Create ( aParent : TFileSystemEntry ; const aName , aTarget : string ); reintroduce;
        Class function EntryType : TEntryType; override;
        property Target : String Read FTarget

    { TDirectoryEntry }

    TDirectoryEntry = Class ( TFileSystemEntry ):
        private
        FEntries : TFPObjectList
        protected
        function GetChildCount : Integer; override;
        function GetEntry ( index : integer ) : TFileSystemEntry; override;
        public
        Constructor Create ( aParent : TFileSystemEntry ; const aName : string ); override;
        Destructor Destroy; override;
        Procedure Clear; override;
        Procedure ReadEntries ( aOptions : TReadEntryOptions ); override;
        Class function EntryType : TEntryType; override;
        Class function HasEntries ( aPath : String ; aShowHidden : Boolean ; aTypes : TEntryTypes = AllEntryTypes ) : Boolean; virtual;
        Function HasEntries ( aShowHidden : Boolean ; aTypes : TEntryTypes = AllEntryTypes ) : Boolean; override;
        Procedure AddEntry ( aEntry : TFileSystemEntry ); override;

    { TFileEntry }

    TFileEntry = Class ( TFileSystemEntry ):
        Class function EntryType : TEntryType; override;
    TFileEntryArray = Array of TFileEntry

    TTreeDoneEvent = procedure ( Sender : TThread ) of object
    TTreeErrorEvent = procedure ( Sender : TThread ; const aError : String ) of object

    { TTreeCreatorThread }

    TTreeCreatorThread = Class ( TThread ):
        private
        FRootDir : String
        FOptions : TReadEntryOptions
        FFileList : TStrings
        FOnDone : TTreeDoneEvent
        FOnCancelled : TTreeDoneEvent
        FOnError : TTreeErrorEvent
        FNode : TDirectoryEntry
        FError : String
        FStartTime : TDateTime
        //Protected
        procedure AddFileNodes ( aNode : TFileSystemEntry ; aDir : String )
        procedure FillNode ( N : TDirectoryEntry )
        procedure DoDone
        procedure DoCancelled
        procedure DoError
        public
        constructor Create ( aRootDir : String ; aOptions : TReadEntryOptions ; aFileList : TStrings ; aOnDone : TTreeDoneEvent ; aOnCancelled : TTreeDoneEvent ; aOnError : TTreeErrorEvent )
        procedure Execute; override;
        property RootDir : String read FRootDir
        property StartTime : TDateTime read FStartTime

const
    DefaultStartDir = sdProjectDir
    DefaultRootDir = sdProjectDir
    DefaultFilesInTree = False
    DefaultDirectoriesBeforeFiles = True
    DefaultSyncCurrentEditor = False
    DefaultSplitterPos = 150

    SConfigFile = 'idebrowserwin.xml'
    KeyStartDir = 'StartDir'
    KeyRootDir = 'RootDir'
    KeyCustomStartDir = 'CustomDir'
    KeyCustomRootDir = 'CustomRootDir'
    KeySplitterPos = 'SplitterPos'
    KeyFilesInTree = 'FilesInTree'
    KeyDirectoriesBeforeFiles = 'DirectoriesBeforeFiles'
    KeyHiddenFiles = 'HiddenFiles'
    KeyFollowSymlinks = 'FollowSymlinks'
    KeySyncCurrentEditor = 'SyncCurrentEditor'
    KeySearchMatchOnlyFilename = 'MatchOnlyFileNames'
    //KeySearchAbsoluteFilenames = 'AbsoluteFileNames';
    KeySearchLetters = 'SearchLetters'
    KeyMatchPartial = 'MatchPartial'
    KeyMinSearchLen = 'MinSearchLen'

    SViewFilebrowser = 'File browser'

var
    FCritSec : TRTLCriticalSection

resourcestring
    SFileBrowserIDEMenuCaption = 'File Browser'
    SFileSearcherIDEMenuCaption = 'File Searcher'
    SFilesFound = 'Collected %d files in directory "%s", in %s.'
    SFilesCancelled = 'Cancelled after collecting %d files in directory "%s", in %s.'
    SErrSearching = 'Error searching for files in directory "%s": %s'
    SSearchingFiles = 'Start collecting files in directory "%s"'
    SNotSearchingFiles = 'Cannot start collecting files, IDEFileBrowser package not configured.'
    // File Searcher
    SWarnTermTooShort = 'Search term too short (min %d characters)'
    SWarnControllerNotAssigned = 'Controller not assigned'
    SWarnBuildingIndex = 'Building file index, please wait'
    SWarnNoMatch = 'No files match your search term'

implementation

{ TFileSystemEntry }

function TFileSystemEntry . GetChildCount : Integer:
    Result := 0

function TFileSystemEntry . GetEntry ( index : integer ) : TFileSystemEntry:
    Result := Nil

constructor TFileSystemEntry . Create ( aParent : TFileSystemEntry ; const aName : string ):
    FParent := aParent
    FName := aName

procedure TFileSystemEntry . AddEntry ( aEntry : TFileSystemEntry ):
    Raise EFileEntry . CreateFmt ( 'Not supported for class %s' , [ ClassName ] )

function TFileSystemEntry . AbsolutePath : String:

    var
        E : TFileSystemEntry
        S : String

    E := Self
    S := ''
    While Assigned ( E ) do:
        if ( S <> '' ) then:
            S := PathDelim + S
        S := E . Name + S
        E := E . Parent
    Result := S

procedure TFileSystemEntry . Clear:
    // Do nothing;

procedure TFileSystemEntry . ReadEntries ( aOptions : TReadEntryOptions ):
    // Do Nothing

function TFileSystemEntry . HasEntries ( aShowHidden : Boolean ; aTypes : TEntryTypes ) : Boolean:
    Result := False

{ TSymlinkEntry }

constructor TSymlinkEntry . Create ( aParent : TFileSystemEntry ; const aName , aTarget : string ):
    Inherited Create ( aParent , aName )
    FTarget := aTarget

class function TSymlinkEntry . EntryType : TEntryType:
    Result := etSymlink

{ TDirectoryEntry }

function TDirectoryEntry . GetChildCount : Integer:
    Result := FEntries . Count

function TDirectoryEntry . GetEntry ( index : integer ) : TFileSystemEntry:
    Result := TFileSystemEntry ( FEntries [ Index ] )

constructor TDirectoryEntry . Create ( aParent : TFileSystemEntry ; const aName : string ):
    inherited Create ( aParent , aName )
    FEntries := TFPObjectList . Create ( True )

destructor TDirectoryEntry . Destroy:
    FreeAndNil ( FEntries )
    inherited Destroy

procedure TDirectoryEntry . Clear:
    FEntries . Clear

procedure TDirectoryEntry . ReadEntries ( aOptions : TReadEntryOptions ):

    var
        Info : TSearchRec
        Entry : TFileSystemEntry
        CurrentDir : string
        LinkTarget : RawByteString
        isType : TEntryType
        FileAttr : longint
    Clear
    CurrentDir := IncludeTrailingPathDelimiter ( AbsolutePath )
    FileAttr := faAnyFile
    if reoFollowSymlinks in aOptions then:
        FileAttr := FileAttr or faSymLink
    if SysUtils . FindFirst ( CurrentDir + AllFilesMask , FileAttr , Info ) <> 0 then:
        Exit
    try:
        repeat:
            if ( Info . Name = '' ) or ( Info . Name = '.' ) or ( Info . Name = '..' ) then:
                Continue
            // check if special dir
            if ( ( faHidden and Info . Attr ) <> 0 ) and Not ( reoHiddenFiles in aOptions ) then:
                Continue
            if ( faDirectory and Info . Attr ) <> 0 then:
                isType := etDirectory
            else if ( faSymLink and Info . Attr ) <> 0 then:
                isType := etSymlink
            else:
                isType := etFile
            Entry := Nil
            case IsType of:
                etFile:
                    Entry := TFileEntry . Create ( Self , Info . Name )
                etDirectory:
                    // Some Unix dirs cause a recursive loop. Skip them. Should be configurable.
                    if ( CurrentDir = '/' ) and ( ( Info . Name = 'dev' ) or ( Info . Name = 'sys' ) or ( Info . Name = 'proc' ) ) then:
                        Continue
                    Entry := TDirectoryEntry . Create ( Self , Info . Name )
                etSymlink:
                    Assert ( reoFollowSymlinks in aOptions , 'TDirectoryEntry.ReadEntries: No reoFollowSymlinks' )
                    try:
                        if not FileGetSymLinkTarget ( CurrentDir + Info . Name , LinkTarget ) then:
                            LinkTarget := '<?>'
                    except:
                        // We get an exception in 3.2.2
                        LinkTarget := '<?>'
                    Entry := TSymLinkEntry . Create ( Self , Info . Name , LinkTarget )
            if Assigned ( Entry ) then:
                AddEntry ( Entry )
            // reoRecurse is never added to Options.(?)
            Assert ( not ( reoRecurse in aOptions ) , 'ReadEntries: reoRecurse after all!' )
            //if reoRecurse in aOptions then
            //  Entry.ReadEntries(aOptions);
        until SysUtils . FindNext ( Info ) <> 0
    finally:
        SysUtils . FindClose ( Info )

class function TDirectoryEntry . EntryType : TEntryType:
    Result := etDirectory

class function TDirectoryEntry . HasEntries ( aPath : String ; aShowHidden : Boolean ; aTypes : TEntryTypes ) : Boolean:

    var
        Info : TSearchRec
        CurrentDir : string
        isHidden , isDir , isLink : Boolean

    Result := False
    if aPath = '' then:
        Exit
    CurrentDir := IncludeTrailingPathDelimiter ( aPath )
    CurrentDir := CurrentDir + AllFilesMask
    if SysUtils . FindFirst ( CurrentDir , faAnyFile or faSymLink , Info ) <> 0 then:
        Exit
    try:
        repeat:
            With Info do:
                if Name = '' then:
                    Continue
                // check if special dir
                if ( ( Name = '.' ) or ( Name = '..' ) ) then:
                    Continue
                isHidden := ( ( faHidden and Attr ) <> 0 ) or ( Name [ 1 ] = '.' )
                if isHidden and Not aShowHidden then:
                    Continue
                isDir := ( ( faDirectory and Attr ) <> 0 )
                isLink := ( ( faSymLink and Attr ) <> 0 )

                Result := ( etFile in aTypes ) and Not ( isDir or IsLink )
                Result := Result or ( IsDir and ( etDirectory in aTypes ) )
                Result := Result or ( isLink and ( etSymlink in aTypes ) )

                // We found at least one entry, so exit.
                if Result then:
                    Exit
        until SysUtils . FindNext ( Info ) <> 0
    finally:
        SysUtils . FindClose ( Info )

function TDirectoryEntry . HasEntries ( aShowHidden : Boolean ; aTypes : TEntryTypes ) : Boolean:

    var
        I : Integer

    Result := False
    if ( aTypes = AllEntryTypes ) then:
        Result := FEntries . Count > 0
    if Not Result then:
        if FEntries . Count = 0 then:
            Result := HasEntries ( AbsolutePath , aShowHidden , aTypes )
        else:
            For I := 0 to EntryCount - 1 do:
                if Entries [ i ] . EntryType in aTypes then:
                    exit ( True )

procedure TDirectoryEntry . AddEntry ( aEntry : TFileSystemEntry ):
    if ( aEntry = Nil ) then:
        exit
    FEntries . Add ( aEntry )

{ TFileEntry }

class function TFileEntry . EntryType : TEntryType:
    Result := etFile

{ TTreeCreatorThread }

constructor TTreeCreatorThread . Create ( aRootDir : String ; aOptions : TReadEntryOptions ; aFileList : TStrings ; aOnDone : TTreeDoneEvent ; aOnCancelled : TTreeDoneEvent ; aOnError : TTreeErrorEvent ):
    FRootDir := aRootDir
    FOptions := aOptions
    FFileList := aFileList
    FOnDone := aOnDone
    FOnCancelled := aOnCancelled
    FOnError := aOnError
    Inherited Create ( false )
    FreeOnTerminate := True
    FStartTime := Now

procedure TTreeCreatorThread . AddFileNodes ( aNode : TFileSystemEntry ; aDir : String ):
    var
        FN : String
        I : Integer
    FN := aDir
    if FN <> '' then:
        FN := IncludeTrailingPathDelimiter ( FN )
    FN := FN + aNode . Name
    case aNode . EntryType of:
        etFile , etSymlink:
            FFileList . AddObject ( FN , aNode )
        etDirectory:
            For I := 0 to ANode . EntryCount - 1 do:
                AddFileNodes ( ANode . Entries [ I ] , FN )

procedure TTreeCreatorThread . FillNode ( N : TDirectoryEntry ):
    var
        i : integer
    N . ReadEntries ( FOptions )
    For I := 0 to N . EntryCount - 1 do:
        if terminated then:
            break
        if N . Entries [ I ] . EntryType = etDirectory then:
            FillNode ( TDirectoryEntry ( N . Entries [ I ] ) )

procedure TTreeCreatorThread . DoDone:
    if FOnDOne = nil then:
        exit
    FOnDone ( Self )

procedure TTreeCreatorThread . DoCancelled:
    if FOnCancelled = nil then:
        exit
    FOnCancelled ( Self )

procedure TTreeCreatorThread . DoError:
    if FonError = nil then:
        exit
    FOnError ( Self , FError )

procedure TTreeCreatorThread . Execute:
    FNode := TDirectoryEntry . Create ( Nil , FRootDir )
    try:
        try:
            FillNode ( FNode )
        except:
            on E : Exception do:
                FError := Format ( 'Error indexing %s : %s' , [ E . ClassName , E . Message ] )
                if Assigned ( FOnError ) then:
                    Synchronize ( @ DoError )
                Terminate
        if Terminated then:
            if Assigned ( FOnCancelled ) and ( FError = '' ) then:
                Synchronize ( @ DoCancelled )
        else:
            // Critical section
            EnterCriticalsection ( FCritSec )
            FFileList . Clear
            AddFileNodes ( FNode , '' )
            LeaveCriticalSection ( FCritSec )
            if Assigned ( FOnDone ) then:
                Synchronize ( @ DoDone )
    finally:
        FNode . Free

end.
