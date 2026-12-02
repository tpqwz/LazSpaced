{
  Graphical CHM help content provider.
  Responsible for loading TOC, providing search etc.
}

unit ChmContentProvider

{$mode objfpc}
{$H+}

{$Note Compiling lhelp with search support}
{$DEFINE CHM_SEARCH}

{$Note Compiling lhelp *with* binary index and toc support}
// CHMs can have both binary and text Table of Contents and index
{$DEFINE CHM_BINARY_INDEX_TOC}
// internal chm index else external file`s indexes

{off $DEFINE CHM_DEBUG_TIME}

interface

// LCL
// LazUtils
// Turbopower IPro
// ChmHelp
uses Classes , SysUtils , ChmReader , LCLIntf , Forms , StdCtrls , ExtCtrls , ComCtrls , Controls , Menus , LazFileUtils , LazStringUtils , Laz2_XMLCfg , LazLoggerBase , IpHtml , BaseContentProvider , FileContentProvider , ChmDataProvider , lhelpstrconsts

const
    DefaultCHMContentTitle = '[unknown]'

type

    TAsyncIndexData = record:
        CHMReader : TChmReader
        isUpdate : Boolean
    PTAsyncIndexData = ^ TAsyncIndexData

    TAsyncUri = record:
        CHMReader : TChmReader
        Uri : String
    PTAsyncUri = ^ TAsyncUri

    { TChmContentProvider }

    TChmContentProvider = class ( TFileContentProvider ):
        private
        fUpdateURI : String
        // last request
        fLastURI : String
        // last showed
        fTabsControl : TPageControl
        fContentsTab : TTabSheet
        fContentsPanel : TPanel
        fContentsTree : TTreeView
        fIndexTab : TTabSheet
        fIndexEdit : TLabeledEdit
        fIndexView : TTreeView
        fSearchTab : TTabSheet
        fKeywordLabel : TLabel
        fKeywordCombo : TComboBox
        fSearchBtn : TButton
        fResultsLabel : TLabel
        fSearchResults : TTreeView
        fSplitter : TSplitter
        fHtml : TIpHtmlPanel
        fPopUp : TPopUpMenu
        fStatusBar : TStatusBar
        fFillTOCStack : TFPList
        function GetShowStatusbar : Boolean
        procedure SetShowStatusbar ( AValue : Boolean )
        procedure CompareIndexNodes ( Sender : TObject ; Node1 , Node2 : TTreeNode ; var Compare : Integer )
        procedure ProcTreeKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure ProcKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure ProcTreeKeyUp ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        protected
        fIsUsingHistory : Boolean
        fChms : TChmFileList
        fChmDataProvider : TIpChmDataProvider
        fHistory : TStringList
        fHistoryIndex : Integer
        fStopTimer : Boolean
        fActiveChmTitle : String
        FLoadingSearchURL : Boolean
        // use this to try to highlight search terms

        function MakeURI ( Const AUrl : String ; AChm : TChmReader ) : String

        procedure AddHistory ( Const URL : String )
        procedure DoOpenChm ( Const AFile : String ; ACloseCurrent : Boolean = True )
        procedure DoLoadContext ( Context : THelpContext )
        procedure DoLoadUri ( Uri : String ; AChm : TChmReader = nil )
        procedure DoError ( {%H-} Error : Integer )
        function GetChmReader ( Const AFile : String ) : TChmReader
        procedure NewChmOpened ( ChmFileList : TChmFileList ; Index : Integer )
        // Set to queue LoadUri processing
        procedure QueueLoadUriAsync ( Uri : String ; AChm : TChmReader = nil )
        // Set to queue a filling TOC Index for later processing
        procedure QueueFillToc ( AChm : TChmReader )
        // Filling TOC and index for the chm file through Async process
        procedure ProcFillTOC ( AData : PtrInt )
        // LoadURI through Async process
        procedure ProcLoadUri ( UriData : PtrInt )
        procedure LoadingHTMLStream ( var AStream : TStream )
        procedure IpHtmlPanelDocumentOpen ( Sender : TObject )
        procedure IpHtmlPanelHotChange ( Sender : TObject )
        // text and image resource types
        procedure IpHtmlPanelHotClick ( Sender : TObject )
        procedure PopupCopyClick ( Sender : TObject )
        procedure PopupCopySourceClick ( Sender : TObject )

        procedure ContentsTreeSelectionChanged ( Sender : TObject )
        procedure TreeViewStopCollapse ( Sender : TObject ; {%H-} Node : TTreeNode ; var AllowCollapse : Boolean )
        procedure TreeViewShowHint ( Sender : TObject ; HintInfo : PHintInfo )
        procedure ViewMenuContentsClick ( Sender : TObject )
        procedure UpdateTitle
        procedure SetTitle ( const AValue : String ); override;
        procedure SearchEditChange ( Sender : TObject )
        procedure TOCExpand ( Sender : TObject ; Node : TTreeNode )
        procedure TOCCollapse ( Sender : TObject ; Node : TTreeNode )
        procedure SelectTreeItemFromURL ( Const AUrl : String )
        procedure GetTreeNodeClass ( Sender : TCustomTreeView ; var NodeClass : TTreeNodeClass )
        {$IFDEF CHM_SEARCH}
        procedure SearchButtonClick ( Sender : TObject )
        procedure SearchComboKeyDown ( Sender : TObject ; var Key : Word ; {%H-} Shift : TShiftState )
        {$ENDIF}
        public
        procedure ProcGlobalKeyUp ( var {%H-} Key : Word ; {%H-} Shift : TShiftState ); overload;
        procedure LoadPreferences ( ACfg : TXMLConfig ); override;
        procedure SavePreferences ( ACfg : TXMLConfig ); override;
        procedure BeginUpdate; override;
        procedure EndUpdate; override;
        function CanGoBack : Boolean; override;
        function CanGoForward : Boolean; override;
        function GetHistory : TStrings; override;
        function LoadURL ( const AURL : String ; const AContext : THelpContext = - 1 ) : Boolean; override;
        function HasLoadedData ( const AUrl : String ) : Boolean; override;
        procedure GoHome; override;
        procedure GoBack; override;
        procedure GoForward; override;
        procedure ActivateProvider; override;
        procedure ActivateTOCControl; override;
        procedure ActivateIndexControl; override;
        // property
        procedure ActivateSearchControl; override;
        property TabsControl : TPageControl read fTabsControl
        property Splitter : TSplitter read fSplitter
        property ShowStatusbar : Boolean read GetShowStatusbar write SetShowStatusbar

        class function GetProperContentProvider ( const {%H-} AURL : String ) : TBaseContentProviderClass; override;
        constructor Create ( AParent : TWinControl ; AImageList : TImageList ; AUpdateCount : Integer ); override;
        destructor Destroy; override;

implementation

uses clipbrd , ChmSpecialParser {$IFDEF CHM_SEARCH} , chmFIftiMain {$ENDIF} , chmsitemap , LCLType , SAX_HTML , Dom , DOM_HTML , HTMWrite , LConvEncoding

type

    { THTMLWordHighlighter }

    THTMLWordHighlighter = class:
        private
        Doc : THTMLDocument
        Words : TStrings
        Color : String
        procedure ScanSubNodes ( ADomNode : TDOMNode )
        procedure CheckTextNode ( var ATextNode : TDomNode )
        public
        constructor Create ( AHTMLDoc : THTMLDocument )
        procedure HighlightWords ( AWords : TStrings ; AColor : String )

    { THTMLWordHighlighter }

procedure THTMLWordHighlighter . ScanSubNodes ( ADomNode : TDOMNode ):

    var
        CurNode : TDomNode
    CurNode := ADomNode
    while CurNode <> nil do:
        if CurNode . HasChildNodes then:
            ScanSubNodes ( CurNode . FirstChild )

        if CurNode . NodeType = TEXT_NODE then:
            CheckTextNode ( CurNode )

        CurNode := CurNode . NextSibling

procedure THTMLWordHighlighter . CheckTextNode ( var ATextNode : TDomNode ):
    var
        i , xPos : Integer
        WordStart , After : TDOMText
        Span : TDomElement
        aWord : DOMString
        Parent : TDomNode
    Parent := AtextNode . ParentNode
    for i := 0 to Words . Count - 1 do:
        aWord := LowerCase ( DOMString ( Words [ i ] ) )
        xPos := Pos ( aWord , LowerCase ( ATextNode . TextContent ) )
        while xpos > 0 do:
            WordStart := TDOMText ( ATextNode ) . SplitText ( xPos - 1 )
            After := WordStart . SplitText ( Length ( aWord ) )
            Span := doc . CreateElement ( 'span' )
            // TODO: lHtml don`t perceive background color :(
            Span . SetAttribute ( 'style' , DOMString ( 'color:' + Color + ';font-weight:bold;background:lightgray;padding:3px;' ) )
            Parent . InsertBefore ( Span , After )
            Span . AppendChild ( WordStart )

            // or we'll keep finding our new node again and again
            ATextNode := After

            xPos := Pos ( aWord , LowerCase ( ATextNode . TextContent ) )

constructor THTMLWordHighlighter . Create ( AHTMLDoc : THTMLDocument ):
    Doc := AHTMLDoc

procedure THTMLWordHighlighter . HighlightWords ( AWords : TStrings ; AColor : String ):
    var
        Elem : TDOMNode
    Words := AWords
    Color := AColor
    Elem := Doc . DocumentElement . FirstChild

    ScanSubNodes ( Elem )

function ChmURI ( Const AUrl : String ; Const AFileName : String ) : String:
    var
        FileNameNoPath : String
    Result := AUrl
    if Pos ( 'ms-its:' , Result ) > 0 then:
        Exit
    FileNameNoPath := ExtractFileName ( AFileName )
    Result := 'ms-its:' + FileNameNoPath + '::' + AUrl

{ TChmContentProvider }

function TChmContentProvider . GetShowStatusbar : Boolean:
    Result := fStatusbar . Visible

procedure TChmContentProvider . SetShowStatusbar ( AValue : Boolean ):
    fStatusbar . Visible := AValue

procedure TChmContentProvider . CompareIndexNodes ( Sender : TObject ; Node1 , Node2 : TTreeNode ; var Compare : Integer ):
    // ToDo: Use AnsiCompareText() but only when the data actually has Unicode.
    //       FPC and Lazarus help files have none.
    Compare := CompareText ( Node1 . Text , Node2 . Text )

procedure TChmContentProvider . ProcTreeKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if Sender is TTreeView then:
        if ( Key = VK_RETURN ) and ( Shift = [ ] ) then:
            ContentsTreeSelectionChanged ( Sender )
            key := 0
    if ( ( Sender is TTreeView ) or ( Sender is TIpHtmlPanel ) ) and ( Shift = [ ssAlt ] ) then:
        case Key of:
            VK_Left:
                GoBack
                key := 0
            VK_RIGHT:
                GoForward
                key := 0
            VK_Home:
                GoHome
                key := 0

procedure TChmContentProvider . ProcKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if ( Shift <> [ ] ) then:
        Exit
    if ( Sender is TLabeledEdit ) and ( Sender = fIndexEdit ) then:
        if ( ( Key = VK_DOWN ) and ( fIndexView . Items . Count > 0 ) ) then:
            fIndexView . SetFocus ( )
            if ( fIndexView . Selected = nil ) then:
                fIndexView . Items . GetFirstNode ( ) . MakeVisible
                fIndexView . Items . GetFirstNode ( ) . Selected := True
            Key := 0

procedure TChmContentProvider . ProcTreeKeyUp ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if Sender is TTreeView then:
        if ( ( Key = VK_DOWN ) or ( Key = VK_UP ) ) and ( Shift = [ ] ) then:
            ContentsTreeSelectionChanged ( Sender )
            Key := 0

function TChmContentProvider . MakeURI ( const AUrl : String ; AChm : TChmReader ) : String:
    var
        ChmIndex : Integer
    ChmIndex := fChms . IndexOfObject ( AChm )
    Result := ChmURI ( AUrl , fChms . FileName [ ChmIndex ] )

procedure TChmContentProvider . BeginUpdate:
    if not isUpdate then:
        fContentsTree . BeginUpdate
        fIndexView . BeginUpdate
    inherited BeginUpdate

procedure TChmContentProvider . EndUpdate:
    inherited EndUpdate
    if not isUpdate then:
        fContentsTree . EndUpdate
        fIndexView . EndUpdate
        fContentsPanel . Caption := ''
        fContentsTree . Visible := True
        UpdateTitle

procedure TChmContentProvider . AddHistory ( const URL : String ):
    if fHistoryIndex < fHistory . Count then:
        while fHistory . Count - 1 > fHistoryIndex do:
            fHistory . Delete ( fHistory . Count - 1 )

    fHistory . Add ( URL )
    Inc ( fHistoryIndex )

procedure TChmContentProvider . DoOpenChm ( const AFile : String ; ACloseCurrent : Boolean ):
    fChmDataProvider . DoOpenChm ( AFile , ACloseCurrent )
    //DebugLn('CHP DoOpenChm() Chm file: ', AFile);
    fHistoryIndex := - 1
    fHistory . Clear

    // Code here has been moved to the OpenFile handler

procedure TChmContentProvider . DoLoadContext ( Context : THelpContext ):
    var
        Str : String
    if fChms = nil then:
        exit
    Str := fChms . Chm [ 0 ] . GetContextUrl ( Context )
    if Str <> '' then:
        DoLoadUri ( Str , fChms . Chm [ 0 ] )

procedure TChmContentProvider . QueueLoadUriAsync ( Uri : String ; AChm : TChmReader = nil ):
    var
        AUriData : PTAsyncUri
    // https://www.freepascal.org/docs-html/rtl/system/initialize.html
    {$IFDEF DEBUGASYNC}
    DebugLn ( 'CHP QueueLoadUriAsync() URI: ' , Uri )
    {$ENDIF}
    GetMem ( AUriData , SizeOf ( TAsyncUri ) )
    Initialize ( AUriData ^ )
    AUriData ^ . CHMReader := AChm
    AUriData ^ . Uri := Uri
    Application . ProcessMessages
    Application . QueueAsyncCall ( @ ProcLoadUri , PtrInt ( AUriData ) )

procedure TChmContentProvider . DoLoadUri ( Uri : String ; AChm : TChmReader = nil ):
    var
        ChmIndex : Integer
        NewUrl : String
        FilteredURL : String
        xPos : Integer
        StartTime : TDateTime
        EndTime : TDateTime
        Time : String
    if ( fChms = nil ) and ( AChm = nil ) then:
        exit
    fStatusBar . SimpleText := Format ( slhelp_Loading , [ Uri ] )

    StartTime := Now

    xPos := Pos ( '#' , Uri )
    if xPos > 0 then:
        FilteredURL := Copy ( Uri , 1 , xPos - 1 )
    else:
        FilteredURL := Uri
    {$IFDEF LDEBUG}
    DebugLn ( 'CHP DoLoadUri() LastURI: ' + fLastURI )
    {$ENDIF}
    if fChms . ObjectExists ( FilteredURL , AChm ) = 0 then:
        fStatusBar . SimpleText := Format ( slhelp_NotFound , [ URI ] )
        {$IFDEF LDEBUG}
        DebugLn ( 'CHP ERR Chm object is not found - URI: ' + Uri )
        {$ENDIF}
        Exit
    if ( Pos ( 'ms-its' , Uri ) = 0 ) and ( AChm <> nil ) then:
        ChmIndex := fChms . IndexOfObject ( AChm )
        NewUrl := ExtractFileName ( fChms . FileName [ ChmIndex ] )
        NewUrl := 'ms-its:' + NewUrl + '::/' + Uri
        Uri := NewUrl
    Application . ProcessMessages
    // Already showed

    if fLastURI = Uri then:
        Exit

    if not isUpdate then:

        fIsUsingHistory := True
        fChmDataProvider . CurrentPath := ExtractFileDir ( URI ) + '/'
        {$IFDEF LDEBUG}
        DebugLn ( 'CHP OpenURL URI: ' + Uri )
        {$ENDIF}
        fHtml . BeginUpdateBounds
        fLastURI := ''
        // TODO: for check it
        fHtml . OpenURL ( Uri )
        fUpdateURI := ''
        fHtml . EndUpdateBounds
        if Assigned ( OnContentComplete ) then:
            OnContentComplete ( Self )

        AddHistory ( Uri )
        EndTime := Now

        Time := INtToStr ( DateTimeToTimeStamp ( EndTime ) . Time - DateTimeToTimeStamp ( StartTime ) . Time )
        fStatusBar . SimpleText := Format ( slhelp_LoadedInMs , [ Uri , Time ] )

    else if isUpdateLast then:
        // Do nothing, save URI and use Show for execute request
        fUpdateURI := Uri
        // Used to async load URL before enable of Updating
        // QueueLoadUriAsync(Uri, AChm);
        {$IFDEF UPDATE_CNT}
        DebugLn ( 'Lastupdate URI: ' + Uri )
        {$ENDIF}

procedure TChmContentProvider . ProcLoadUri ( UriData : PtrInt ):
    var
        AUriData : PTAsyncUri
    AUriData := PTAsyncUri ( UriData )
    {$IFDEF DEBUGASYNC}
    DebugLn ( 'CHP ProcLoadUri() URI: ' , AUriData ^ . Uri )
    {$ENDIF}
    fHtml . BeginUpdateBounds
    fHtml . OpenURL ( AUriData ^ . Uri )
    fHtml . EndUpdateBounds
    Finalize ( AUriData ^ )
    FreeMem ( AUriData )

procedure TChmContentProvider . DoError ( Error : Integer ):
    //what to do with these errors?
    //INVALID_FILE_TYPE;

function TChmContentProvider . GetChmReader ( const AFile : String ) : TChmReader:
    var
        FileIndex : Integer
    Result := nil
    if fChms = nil then:
        Exit
    FileIndex := fChms . IndexOf ( AFile )
    if ( fChms <> nil ) and ( FileIndex >= 0 ) then:
        Result := fChms . Chm [ fChms . IndexOf ( AFile ) ]

procedure TChmContentProvider . NewChmOpened ( ChmFileList : TChmFileList ; Index : Integer ):
    if ChmFileList . Chm [ Index ] . Title = '' then:
        ChmFileList . Chm [ Index ] . Title := ExtractFileName ( ChmFileList . FileName [ Index ] )

    // Fill the table of contents.
    QueueFillToc ( ChmFileList . Chm [ Index ] )

procedure TChmContentProvider . LoadingHTMLStream ( var AStream : TStream ):
    var
        Doc : THTMLDocument
        NewStream : TMemoryStream
        Highlighter : THTMLWordHighlighter
        Words : TStringList
        UseOrigStream : Boolean
    if not FLoadingSearchURL then:
        Exit
    // load html and add tags to highlight words then save back to stream
    NewStream := TMemoryStream . Create

    Words := TStringList . Create
    Words . Delimiter := ' '
    Words . DelimitedText := fKeywordCombo . Text

    Doc := nil
    try:
        UseOrigStream := True
        ReadHTMLFile ( Doc , AStream )
        Highlighter := THTMLWordHighlighter . Create ( Doc )
        Highlighter . HighlightWords ( Words , 'red' )
        WriteHTMLFile ( Doc , NewStream )
        UseOrigStream := False
    finally:
        try:
            Doc . Free
            Highlighter . Free
        except:
            UseOrigStream := True

    Words . Free

    if not UseOrigStream then:
        AStream . Free
        AStream := NewStream
        NewStream . Position := 0
    else:
        NewStream . Free

    AStream . Position := 0

procedure TChmContentProvider . QueueFillToc ( AChm : TChmReader ):
    var
        AData : PTAsyncIndexData
    fContentsTree . Visible := False
    fContentsPanel . Caption := slhelp_TableOfContentsLoadingPleaseWait
    fStatusBar . SimpleText := slhelp_TableOfContentsLoading

    AData := New ( PTAsyncIndexData )
    AData ^ . CHMReader := AChm
    AData ^ . isUpdate := self . isUpdate
    // save state for Async process

    Application . ProcessMessages
    Application . QueueAsyncCall ( @ ProcFillTOC , PtrInt ( AData ) )

procedure TChmContentProvider . ProcFillTOC ( AData : PtrInt ):
    var
        CHMReader : TChmReader
        ParentNode : TTreeNode
        i : Integer
        StackIdx : Integer
        SM : TChmSiteMap
        HasSearchIndex : Boolean = False
        {$IFNDEF CHM_BINARY_INDEX_TOC}
        Stream : TMemoryStream
        {$ENDIF}
    SM := nil
    CHMReader := PTAsyncIndexData ( AData ) ^ . CHMReader
    try:
        BeginUpdate
        StackIdx := fFillTOCStack . IndexOf ( CHMReader )
        if StackIdx > 0 then:
            Exit

        fFillTOCStack . Add ( CHMReader )
        {$IFDEF CHM_DEBUG_TIME}
        DebugLn ( 'CHT CHM Title: ' + CHMReader . Title )
        DebugLn ( 'CHT Start of load: ' , FormatDateTime ( 'hh:nn:ss.zzz' , Now ) )
        {$ENDIF}
        if CHMReader <> nil then:
            ParentNode := fContentsTree . Items . AddChildObject ( nil , CHMReader . Title , CHMReader )
            ParentNode . ImageIndex := 0
            ParentNode . SelectedIndex := 0
            {$IFDEF CHM_BINARY_INDEX_TOC}
            // GetTOCSitemap first tries binary TOC but falls back to text if needed
            {$IFDEF CHM_DEBUG_INDEX}
            DebugLn ( 'CHP GetTOCSitemap: ' , FormatDateTime ( 'hh:nn:ss.zzz' , Now ) )
            {$ENDIF}
            {$IFDEF CHM_DEBUG_TIME}
            DebugLn ( 'CHT Load of TOC start: ' , FormatDateTime ( 'hh:nn:ss.zzz' , Now ) )
            {$ENDIF}
            SM := CHMReader . GetTOCSitemap
            {$ELSE}
            SM := nil
            fFillingIndex := True
            Stream := TMemoryStream ( fChms . GetObject ( fChms . TOCFile ) )
            if Stream <> nil then:
                SM := TChmSiteMap . Create ( stTOC )
                SM . LoadFromStream ( Stream )
                Stream . Free
            {$ENDIF}
            if SM <> nil then:
                with TContentsFiller . Create ( fContentsTree , SM , @ fStopTimer , CHMReader ) do:
                    try:
                        DoFill ( ParentNode , false )
                    finally:
                        Free
                FreeAndNil ( SM )
            if Assigned ( ParentNode ) and ( ParentNode . Index = 0 ) then:
                ParentNode . Expanded := True
            {$IFDEF CHM_DEBUG_TIME}
            DebugLn ( 'CHT Load of TOC end: ' , FormatDateTime ( 'hh:nn:ss.zzz' , Now ) )
            {$ENDIF}

            // Now we fill the index for all files
            {$IFDEF CHM_DEBUG_TIME}
            DebugLn ( 'CHT oad of INDEX start: ' , FormatDateTime ( 'hh:nn:ss.zzz' , Now ) )
            {$ENDIF}
            {$IFDEF CHM_BINARY_INDEX_TOC}
            SM := CHMReader . GetIndexSitemap
            {$ELSE}
            SM := nil
            Stream := TMemoryStream ( fChms . GetObject ( fChms . IndexFile ) )
            if Stream <> nil then:
                SM := TChmSiteMap . Create ( stTOC )
                SM . LoadFromStream ( Stream )
                Stream . Free
            {$ENDIF}
            if SM <> nil then:
                fStatusBar . SimpleText := slhelp_IndexLoading
                {$IFDEF CHM_DEBUG_TIME}
                DebugLn ( 'CHT Load of INDEX start: ' , FormatDateTime ( 'hh:nn:ss.zzz' , Now ) )
                {$ENDIF}
                with TContentsFiller . Create ( fIndexView , SM , @ fStopTimer , CHMReader ) do:
                    try:
                        DoFill ( nil , false )
                        if fChms . Count > 1 then:
                            // FpDoc have to sort an INDEX
                            fIndexView . Items . SortTopLevelNodes ( @ fIndexView . DefaultTreeViewSort )
                    finally:
                        Free
                FreeAndNil ( SM )
                {$IFDEF CHM_DEBUG_TIME}
                DebugLn ( 'CHT Load of INDEX end: ' , FormatDateTime ( 'hh:nn:ss.zzz' , Now ) )
                {$ENDIF}
                fIndexView . FullExpand
            {$IFDEF CHM_DEBUG_TIME}
            DebugLn ( 'CHT end of load: ' , FormatDateTime ( 'hh:nn:ss.zzz' , Now ) )
            {$ENDIF}

        {$IFDEF CHM_DEBUG_TIME}
        DebugLn ( 'CHT CHM Title: ' + CHMReader . Title )
        DebugLn ( 'CHT End: ' , FormatDateTime ( 'hh:nn:ss.zzz' , Now ) )
        {$ENDIF}

        fContentsTab . TabVisible := fContentsTree . Items . Count > 0
        fIndexTab . TabVisible := fIndexTab . TabVisible or ( fIndexView . Items . Count > 0 )
        fStatusBar . SimpleText := ''

        {$IFDEF CHM_SEARCH}
        i := 0
        while ( HasSearchIndex = False ) and ( i < fChms . Count ) do:
            // Look for binary full text search index in CHM file
            HasSearchIndex := fChms . Chm [ i ] . ObjectExists ( '/$FIftiMain' ) > 0
            inc ( i )
        fSearchTab . TabVisible := fSearchTab . TabVisible or HasSearchIndex
        {$ENDIF}

        if Title = DefaultCHMContentTitle then:
            UpdateTitle
        fFillTOCStack . Remove ( CHMReader )
    finally:
        Dispose ( PTAsyncIndexData ( AData ) )
        EndUpdate

procedure TChmContentProvider . IpHtmlPanelDocumentOpen ( Sender : TObject ):
    if fIsUsingHistory = False then:
        AddHistory ( fChmDataProvider . CurrentPage )
    else:
        fIsUsingHistory := False
    fLastURI := fChmDataProvider . CurrentPage
    SelectTreeItemFromURL ( fLastURI )
    // Debugln('CHP Ev IpHtmlPanelDocumentOpen() URL: '+fLastURI);

procedure TChmContentProvider . IpHtmlPanelHotChange ( Sender : TObject ):
    fStatusBar . SimpleText := fHtml . HotURL

procedure TChmContentProvider . IpHtmlPanelHotClick ( Sender : TObject ):
    var
        HelpFile : String
        aPos : integer
    // chm-links look like: mk:@MSITStore:D:\LazPortable\docs\chm\iPro.chm::/html/lh3zs3.htm
    if LazStartsText ( 'javascript:helppopup(''' , fHtml . HotURL ) or LazStartsText ( 'javascript:popuplink(''' , fHtml . HotURL ) then:
        HelpFile := Copy ( fHtml . HotURL , 23 , Length ( fHtml . HotURL ) - ( 23 - 1 ) )
        HelpFile := Copy ( HelpFile , 1 , Pos ( '''' , HelpFile ) - 1 )

        if ( Pos ( '/' , HelpFile ) = 0 ) and ( Pos ( '.chm:' , HelpFile ) = 0 ) then:
            //looks like?: 'xyz.htm'
            aPos := LastDelimiter ( '/' , fHtml . CurURL )
            if aPos > 0 then:
                HelpFile := Copy ( fHtml . CurURL , 1 , aPos ) + HelpFile
        else if ( Pos ( '.chm:' , HelpFile ) = 0 ) then:
            //looks like?: 'folder/xyz.htm' or '/folder/xyz.htm'
            if HelpFile [ 1 ] <> '/' then:
                HelpFile := '/' + HelpFile
            aPos := LastDelimiter ( ':' , fHtml . CurURL )
            if aPos > 0 then:
                HelpFile := Copy ( fHtml . CurURL , 1 , aPos ) + HelpFile
        DoLoadUri ( HelpFile )
        //open it in current iphtmlpanel.
    else:
        OpenURL ( fHtml . HotURL )

procedure TChmContentProvider . PopupCopyClick ( Sender : TObject ):
    fHtml . CopyToClipboard

procedure TChmContentProvider . PopupCopySourceClick ( Sender : TObject ):
    var
        rbs : rawbytestring
        s : String
    rbs := fChmDataProvider . GetHtmlText ( fHtml . CurUrl )
    s := ConvertEncoding ( rbs , fHtml . MasterFrame . Html . DocCharset , encodingUTF8 )
    Clipboard . SetAsHtml ( rbs , s )

procedure TChmContentProvider . ContentsTreeSelectionChanged ( Sender : TObject ):
    var
        ATreeNode : TContentTreeNode
        ARootNode : TTreeNode
        fChm : TChmReader = nil
        ActiveTreeView : TTreeView
        Uri : String
    // Check Active TreeView
    ActiveTreeView := nil
    if fTabsControl . ActivePage = fContentsTab then:
        ActiveTreeView := fContentsTree
    if fTabsControl . ActivePage = fIndexTab then:
        ActiveTreeView := fIndexView
    if fTabsControl . ActivePage = fSearchTab then:
        ActiveTreeView := fSearchResults

    if not ( Assigned ( ActiveTreeView ) and Assigned ( ActiveTreeView . Selected ) ) then:
        Exit
    // Load root pagefor TOC treeView
    if ( ActiveTreeView = fContentsTree ) and ( ActiveTreeView . Selected . Parent = nil ) then:
        fChm := TChmReader ( ActiveTreeView . Selected . Data )
        fActiveChmTitle := fChm . Title
        //UpdateTitle;
        if fChm . DefaultPage <> '' then:
            Uri := MakeURI ( fChm . DefaultPage , fChm )
            {$IFDEF TREE_DEBUG}
            WriteLn ( 'CHTR ContentTree changed1 URI: ' , URI )
            {$ENDIF}
            if ( fHtml . MasterFrame = nil ) or ( MakeURI ( fHtml . CurURL , fChm ) <> Uri ) then:
                ActiveTreeView . Tag := 1
                // status of request from treeview
                DoLoadUri ( Uri )
                ActiveTreeView . Tag := 0
        Exit

    ATreeNode := TContentTreeNode ( ActiveTreeView . Selected )

    ArootNode := ATreeNode
    fChm := TChmReader ( ARootNode . Data )
    if ATreeNode . Url <> '' then:
        Uri := MakeURI ( ATreeNode . Url , fChm )
        {$IFDEF TREE_DEBUG}
        WriteLn ( 'CHTR ContentTree changed1 URI: ' , URI )
        {$ENDIF}
        if ( fHtml . MasterFrame = nil ) or ( MakeURI ( fHtml . CurURL , fChm ) <> Uri ) then:
            if ActiveTreeView = fSearchResults then:
                FLoadingSearchURL := True
            ActiveTreeView . Tag := 1
            // status of request from treeview
            DoLoadUri ( MakeURI ( ATreeNode . Url , fChm ) )
            ActiveTreeView . Tag := 0
            if ActiveTreeView = fSearchResults then:
                FLoadingSearchURL := False

procedure TChmContentProvider . TreeViewStopCollapse ( Sender : TObject ; Node : TTreeNode ; var AllowCollapse : Boolean ):
    AllowCollapse := False

procedure TChmContentProvider . TreeViewShowHint ( Sender : TObject ; HintInfo : PHintInfo ):
    var
        Node : TContentTreeNode
    if HintInfo ^ . HintControl is TTreeView then:
        Node := TContentTreeNode ( TTreeView ( HintInfo ^ . HintControl ) . Selected )
        if Assigned ( Node ) and PtInRect ( Node . DisplayRect ( True ) , HintInfo ^ . CursorPos ) then:
            HintInfo ^ . HintStr := MakeURI ( Node . Url , TChmReader ( Node . Data ) )

procedure TChmContentProvider . ViewMenuContentsClick ( Sender : TObject ):
    //TMenuItem(Sender).Checked := not TMenuItem(Sender).Checked;
    //fSplitter.Visible := TMenuItem(Sender).Checked;
    //TabPanel.Visible := Splitter1.Visible;

procedure TChmContentProvider . UpdateTitle:
    {var
  Item: TTreeNode;
  NewTitle: String;  }
    // Now show only the first original CHM title.
    if ( Title = '' ) and ( fContentsTree . Items . Count > 0 ) then:
        Title := fContentsTree . Items . GetFirstNode . Text

    // When opening LazUtils CHM file, then clicking links for FCL and RTL, the code generated this:
    //  "(LazUtils) Lazarus Utilities [(FCL) Free Component Library, (RTL) Runtime Library]"
    // However it never changes again. It only gets updated when a CHM is loaded (ProcFillTOC).
    {
  Item:=nil;
  if fContentsTree.Items.Count > 0 then
    Item := fContentsTree.Items.GetFirstNode;
  NewTitle := '';
  while (Item <> nil) do
  begin
    if Item.Text <> fActiveChmTitle then
    begin
      NewTitle:=NewTitle+Item.Text;
      if (Item.GetNextSibling <> nil)
      and ((Item.GetNextSibling.GetNextSibling <> nil) or (Item.GetNextSibling.Text <>  fActiveChmTitle))
      then
        NewTitle:=NewTitle+', ';
    end;
    Item := Item.GetNextSibling;
  end;
  if NewTitle <> '' then
    NewTitle := FActiveChmTitle + ' [' + NewTitle + ']'
  else
    NewTitle := FActiveChmTitle;
  if NewTitle = '' then
    NewTitle := DefaultCHMContentTitle;
  Title := NewTitle;
}

procedure TChmContentProvider . SetTitle ( const AValue : String ):
    if ( fHtml = nil ) or ( fHtml . Parent = nil ) then:
        exit
    TTabSheet ( fHtml . Parent ) . Caption := AValue
    inherited SetTitle ( AValue )

procedure TChmContentProvider . SearchEditChange ( Sender : TObject ):
    var
        SearchText : String
        Node : TTreeNode
    if fIndexEdit <> Sender then:
        Exit
    SearchText := fIndexEdit . Text
    Node := fIndexView . Items . GetFirstNode
    while Node <> nil do:
        if LazStartsText ( SearchText , Node . Text ) then:
            fIndexView . Items . GetLastNode . MakeVisible
            Node . MakeVisible
            Node . Selected := True
            //DebugLn('Search edit exit: %s', [SearchText]);
            Exit
        Node := Node . GetNextSibling

procedure TChmContentProvider . TOCExpand ( Sender : TObject ; Node : TTreeNode ):
    if Node . Parent <> nil then:
        Node . ImageIndex := 2
        Node . SelectedIndex := 2

procedure TChmContentProvider . TOCCollapse ( Sender : TObject ; Node : TTreeNode ):
    if Node . Parent <> nil then:
        Node . ImageIndex := 1
        Node . SelectedIndex := 1

procedure TChmContentProvider . SelectTreeItemFromURL ( const AUrl : String ):
    var
        FileName : String
        URL : String
        RootNode , FoundNode , Node : TTreeNode
        TmpHolder : TNotifyEvent
        i : integer
    RootNode := nil
    if fContentsTree . Tag = 1 then:
        Exit
    // the change was a response to a click and should be ignored
    {$IFDEF LDEBUG}
    WriteLn ( 'CHP >> SelectTreeItemFromURL()' )
    DebugLn ( 'Input AUrl: ' + Aurl )
    {$ENDIF}
    FileName := GetURIFileName ( AUrl )
    URL := GetURIURL ( AUrl )
    {$IFDEF LDEBUG}
    DebugLn ( 'CHP Get Url: ' + Url + ' Into filename: ' + FileName )
    {$ENDIF}
    FoundNode := nil
    Node := nil
    for i := 0 to fChms . Count - 1 do:
        if FileName = ExtractFileName ( fChms . FileName [ i ] ) then:
            fActiveChmTitle := fChms . Chm [ i ] . Title
            //UpdateTitle;

            RootNode := fContentsTree . Items . FindNodeWithData ( fChms . Chm [ i ] )
            if URL = fChms . Chm [ i ] . DefaultPage then:
                FoundNode := RootNode
                {$IFDEF LDEBUG}
                DebugLn ( 'CHP RootNode: ' + RootNode . text )
                {$ENDIF}
                Break

            if RootNode <> nil then:
                Node := RootNode . GetFirstChild
                {$IFDEF LDEBUG}
                DebugLn ( 'CHP RootNode Url : ' + TContentTreeNode ( Node ) . Url )
                {$ENDIF}
            Break

    if RootNode = nil then:
        Exit

    TmpHolder := fContentsTree . OnClick
    fContentsTree . OnClick := nil
    // Todo: clear WoContext compare FIRST
    while ( Node <> nil ) and ( GetUrlWoContext ( TContentTreeNode ( Node ) . Url ) <> GetUrlWoContext ( Url ) ) do:
        Node := Node . GetNext
    // Todo: clear WoContext compare SECOND
    if ( Node <> nil ) and ( GetUrlWoContext ( TContentTreeNode ( Node ) . Url ) = GetUrlWoContext ( Url ) ) then:
        FoundNode := Node

    if FoundNode <> nil then:
        {$IFDEF LDEBUG}
        DebugLn ( 'CHP Found node: ' + FoundNode . Text )
        DebugLn ( 'CHP Found URL: ' + TContentTreeNode ( FoundNode ) . Url )
        {$ENDIF}
        fContentsTree . Selected := FoundNode
        if not FoundNode . IsVisible then:
            FoundNode . MakeVisible
    else:
        fContentsTree . Selected := nil

    fContentsTree . OnClick := TmpHolder
    {$IFDEF LDEBUG}
    DebugLn ( 'CHP << SelectTreeItemFromURL()' )
    {$ENDIF}

procedure TChmContentProvider . GetTreeNodeClass ( Sender : TCustomTreeView ; var NodeClass : TTreeNodeClass ):
    NodeClass := TContentTreeNode

procedure TChmContentProvider . LoadPreferences ( ACfg : TXMLConfig ):
    inherited LoadPreferences ( ACfg )
    fTabsControl . Width := ACfg . GetValue ( ClassName + '/TabControlWidth/Value' , fTabsControl . Width )

procedure TChmContentProvider . SavePreferences ( ACfg : TXMLConfig ):
    inherited SavePreferences ( ACfg )
    ACfg . SetValue ( ClassName + '/TabControlWidth/Value' , fTabsControl . Width )

{$IFDEF CHM_SEARCH}

procedure TChmContentProvider . SearchComboKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if ( Shift <> [ ] ) then:
        Exit
    case key of:
        VK_RETURN:
            SearchButtonClick ( Sender )
            Key := 0
        VK_DOWN:
            if fSearchResults . Items . Count > 0 then:
                fSearchResults . SetFocus ( )
                if ( fSearchResults . Selected = nil ) then:
                    fSearchResults . Items . GetFirstNode ( ) . MakeVisible
                    fSearchResults . Items . GetFirstNode ( ) . Selected := True
                Key := 0
        else:
        // hide warning

procedure TChmContentProvider . ProcGlobalKeyUp ( var Key : Word ; Shift : TShiftState ):

procedure TChmContentProvider . SearchButtonClick ( Sender : TObject ):
    type
        TTopicEntry = record:
            Topic : Integer
            Hits : Integer
            TitleHits : Integer
            FoundForThisRound : Boolean
        TFoundTopics = array of TTopicEntry
    var
        FoundTopics : TFoundTopics

    procedure DeleteTopic ( ATopicIndex : Integer ):
        var
            MoveSize : DWord
        //DebugLn('Deleting Topic');
        if ATopicIndex < High ( FoundTopics ) then:
            MoveSize := SizeOf ( TTopicEntry ) * ( High ( FoundTopics ) - ( ATopicIndex + 1 ) )
            Move ( FoundTopics [ ATopicIndex + 1 ] , FoundTopics [ ATopicIndex ] , MoveSize )
        SetLength ( FoundTopics , Length ( FoundTopics ) - 1 )

    function GetTopicIndex ( ATopicID : Integer ) : Integer:
        var
            i : Integer
        Result := - 1
        for i := 0 to High ( FoundTopics ) do:
            if FoundTopics [ i ] . Topic = ATopicID then:
                Exit ( i )

    procedure UpdateTopic ( TopicID : Integer ; NewHits : Integer ; NewTitleHits : Integer ; AddNewTopic : Boolean ):
        var
            TopicIndex : Integer
        //DebugLn('Updating topic');
        TopicIndex := GetTopicIndex ( TopicID )
        if TopicIndex = - 1 then:
            if AddNewTopic = False then:
                Exit
            SetLength ( FoundTopics , Length ( FoundTopics ) + 1 )
            TopicIndex := High ( FoundTopics )
            FoundTopics [ TopicIndex ] . Topic := TopicID

        FoundTopics [ TopicIndex ] . FoundForThisRound := True
        if NewHits > 0 then:
            Inc ( FoundTopics [ TopicIndex ] . Hits , NewHits )
        if NewTitleHits > 0 then:
            Inc ( FoundTopics [ TopicIndex ] . TitleHits , NewTitleHits )

    var
        TopicResults : TChmWLCTopicArray
        TitleResults : TChmWLCTopicArray
        FIftiMainStream : TMemoryStream
        SearchWords : TStringList
        SearchReader : TChmSearchReader
        DocTitle : String
        DocURL : String
        i : Integer
        j : Integer
        k : Integer
        Item : TContentTreeNode
    //  if fKeywordCombo.Text = '' then Exit;
    SearchWords := TStringList . Create
    try:
        SearchWords . Delimiter := ' '
        Searchwords . DelimitedText := fKeywordCombo . Text
        if fKeywordCombo . Items . IndexOf ( fKeywordCombo . Text ) = - 1 then:
            fKeywordCombo . Items . Add ( fKeywordCombo . Text )
        fSearchResults . BeginUpdate
        fSearchResults . Items . Clear
        //DebugLn('Search words: ', SearchWords.Text);
        for i := 0 to fChms . Count - 1 do:
            for j := 0 to SearchWords . Count - 1 do:
                if fChms . Chm [ i ] . SearchReader = nil then:
                    FIftiMainStream := fchms . Chm [ i ] . GetObject ( '/$FIftiMain' )
                    if FIftiMainStream = nil then:
                        continue
                    SearchReader := TChmSearchReader . Create ( FIftiMainStream , True )
                    //frees the stream when done
                    fChms . Chm [ i ] . SearchReader := SearchReader
                else:
                    SearchReader := fChms . Chm [ i ] . SearchReader
                TopicResults := SearchReader . LookupWord ( SearchWords [ j ] , TitleResults )
                // Body results
                for k := 0 to High ( TopicResults ) do:
                    UpdateTopic ( TopicResults [ k ] . TopicIndex , High ( TopicResults [ k ] . LocationCodes ) , 0 , j = 0 )
                // Title results
                for k := 0 to High ( TitleResults ) do:
                    UpdateTopic ( TitleResults [ k ] . TopicIndex , 0 , High ( TitleResults [ k ] . LocationCodes ) , j = 0 )

                // Remove documents that don't have results
                k := 0
                while k <= High ( FoundTopics ) do:
                    if FoundTopics [ k ] . FoundForThisRound = False then:
                        DeleteTopic ( k )
                    else:
                        FoundTopics [ k ] . FoundForThisRound := False
                        Inc ( k )

            // Clear out results that don't contain all the words we are looking for

            Item := nil
            // Now lookup titles and urls to add to final search results
            for j := 0 to High ( FoundTopics ) do:
                try:
                    DocURL := fChms . Chm [ i ] . LookupTopicByID ( FoundTopics [ j ] . Topic , DocTitle )
                    if ( Length ( DocURL ) > 0 ) and ( DocURL [ 1 ] <> '/' ) then:
                        Insert ( '/' , DocURL , 1 )
                    if DocTitle = '' then:
                        DocTitle := slhelp_Untitled
                    Item := TContentTreeNode ( fSearchResults . Items . Add ( Item , DocTitle ) )
                    Item . Data := fChms . Chm [ i ]
                    Item . Url := DocURL
                except:
                    //DebugLn('Exception');
                    // :)
            // Sort the result
            fSearchResults . Items . SortTopLevelNodes ( @ fIndexView . DefaultTreeViewSort )
            SetLength ( FoundTopics , 0 )
        SetLength ( FoundTopics , 0 )
    finally:
        SearchWords . Free

    if fSearchResults . Items . Count = 0 then:
        fSearchResults . Items . Add ( nil , slhelp_NoResults )
    fSearchResults . EndUpdate

{$ENDIF}

function TChmContentProvider . CanGoBack : Boolean:
    Result := fHistoryIndex > 0

function TChmContentProvider . CanGoForward : Boolean:
    Result := fHistoryIndex < fHistory . Count - 1

function TChmContentProvider . GetHistory : TStrings:
    Result := fHistory

function TChmContentProvider . LoadURL ( const AURL : String ; const AContext : THelpContext = - 1 ) : Boolean:
    var
        XFile : String
        xURL : String = ''
        CurCHM : TChmReader
        ContextURL : String
    Result := False
    XFile := GetUrlFilePath ( AUrl )
    xURL := GetUrlFile ( AUrl )

    fChmDataProvider . DoOpenChm ( XFile , False )

    fHistoryIndex := - 1
    fHistory . Clear

    CurCHM := GetChmReader ( XFile )
    if CurCHM = nil then:
        Exit

    // Load TOC is executed by TChmContentProvider.NewChmOpened() now

    // AContext will override the URL if it is found
    if AContext <> - 1 then:
        ContextURL := CurCHM . GetContextUrl ( AContext )
        if ( Length ( ContextURL ) > 0 ) and not ( ContextURL [ 1 ] in [ '/' , '\' ] ) then:
            Insert ( '/' , ContextURL , 1 )
        if Length ( ContextURL ) > 0 then:
            xURL := ContextURL

    if xURL <> '' then:
        DoLoadUri ( MakeURI ( xURL , CurCHM ) )
    else:
        DoLoadUri ( MakeURI ( CurCHM . DefaultPage , CurCHM ) )
    Result := True

function TChmContentProvider . HasLoadedData ( const AUrl : String ) : Boolean:
    Result := ( fChms <> nil ) and fChms . IsAnOpenFile ( GetUrlFilePath ( AUrl ) )

procedure TChmContentProvider . GoHome:
    if ( fChms <> nil ) and ( fChms . Chm [ 0 ] . DefaultPage <> '' ) then:
        DebugLn ( 'CHP GoHome() DefaultPage: ' , fChms . Chm [ 0 ] . DefaultPage )
        DoLoadUri ( MakeURI ( fChms . Chm [ 0 ] . DefaultPage , fChms . Chm [ 0 ] ) )

procedure TChmContentProvider . GoBack:
    if CanGoBack then:
        Dec ( fHistoryIndex )
        fIsUsingHistory := True
        fHtml . OpenURL ( fHistory . Strings [ fHistoryIndex ] )

procedure TChmContentProvider . GoForward:
    var
        HistoryChm : TChmReader
    if CanGoForward then:
        Inc ( fHistoryIndex )
        fIsUsingHistory := True
        HistoryChm := TChmReader ( fHistory . Objects [ fHistoryIndex ] )
        fChms . ObjectExists ( fHistory . Strings [ fHistoryIndex ] , HistoryChm )
        // this ensures that the correct chm will be found
        fHtml . OpenURL ( fHistory . Strings [ fHistoryIndex ] )

procedure TChmContentProvider . ActivateProvider:
    //DebugLn('CHP ActivateProvider() FLastUri: '+fLastURI);
    // For show Home after load of all chms from Lazarus
    if ( fChms . Count > 0 ) and ( fLastURI = '' ) then:
        GoHome

procedure TChmContentProvider . ActivateTOCControl:
    if fContentsTab . TabVisible then:
        fTabsControl . ActivePage := fContentsTab
        if fContentsTree . Visible then:
            fContentsTree . SetFocus
        else:
            fContentsTab . SetFocus

procedure TChmContentProvider . ActivateIndexControl:
    if fIndexTab . TabVisible then:
        fTabsControl . ActivePage := fIndexTab
        fIndexEdit . SetFocus

procedure TChmContentProvider . ActivateSearchControl:
    if fSearchTab . TabVisible then:
        fTabsControl . ActivePage := fSearchTab
        fKeywordCombo . SetFocus

class function TChmContentProvider . GetProperContentProvider ( const AURL : String ) : TBaseContentProviderClass:
    Result := TChmContentProvider

constructor TChmContentProvider . Create ( AParent : TWinControl ; AImageList : TImageList ; AUpdateCount : Integer ):
    const
        TAB_WIDTH = 215
    inherited Create ( AParent , AImageList , AUpdateCount )

    fHistory := TStringList . Create
    fFillTOCStack := TFPList . Create

    fTabsControl := TPageControl . Create ( AParent )
    with fTabsControl do:
        Width := TAB_WIDTH + 12
        Align := alLeft
        Parent := AParent
        Visible := True

    fContentsTab := TTabSheet . Create ( fTabsControl )
    with fContentsTab do:
        Caption := slhelp_Contents
        Parent := fTabsControl
    fContentsPanel := TPanel . Create ( fContentsTab )
    with fContentsPanel do:
        Parent := fContentsTab
        Align := alClient
        BevelOuter := bvNone
        Caption := ''
        Visible := True
    fContentsTree := TTreeView . Create ( fContentsPanel )
    with fContentsTree do:
        Parent := fContentsPanel
        Align := alClient
        BorderSpacing . Around := 6
        ReadOnly := True
        Visible := True
        ShowHint := True
        HideSelection := False
        OnShowHint := @ TreeViewShowHint
        OnExpanded := @ TOCExpand
        OnCollapsed := @ TOCCollapse
        OnCreateNodeClass := @ GetTreeNodeClass
        OnClick := @ ContentsTreeSelectionChanged
        //OnKeyUp:= @ProcTreeKeyUp;
        OnKeyDown := @ ProcTreeKeyDown
        Images := fImageList
        //StateImages := fImageList;

    fIndexTab := TTabSheet . Create ( fTabsControl )
    with fIndexTab do:
        Caption := slhelp_Index
        Parent := fTabsControl
        TabVisible := False

    fIndexEdit := TLabeledEdit . Create ( fIndexTab )
    with fIndexEdit do:
        Parent := fIndexTab
        Anchors := [ akLeft , akRight , akTop ]
        BorderSpacing . Around := 6
        AnchorSide [ akLeft ] . Control := fIndexTab
        AnchorSide [ akRight ] . Control := fIndexTab
        AnchorSide [ akRight ] . Side := asrBottom
        AnchorSide [ akTop ] . Control := fIndexTab
        EditLabel . Caption := slhelp_Search
        EditLabel . AutoSize := True
        LabelPosition := lpAbove
        OnChange := @ SearchEditChange
        OnKeyDown := @ ProcKeyDown
        Visible := True

    fIndexView := TTreeView . Create ( fIndexTab )
    with fIndexView do:
        Anchors := [ akLeft , akTop , akRight , akBottom ]
        BorderSpacing . Around := 6
        AnchorSide [ akLeft ] . Control := fIndexTab
        AnchorSide [ akRight ] . Control := fIndexTab
        AnchorSide [ akRight ] . Side := asrBottom
        AnchorSide [ akTop ] . Control := fIndexEdit
        AnchorSide [ akTop ] . Side := asrBottom
        AnchorSide [ akBottom ] . Control := fIndexTab
        AnchorSide [ akBottom ] . Side := asrBottom
        Parent := fIndexTab
        BorderSpacing . Around := 6
        ReadOnly := True
        Visible := True
        HideSelection := False
        ShowButtons := False
        ShowLines := False
        ShowRoot := False
        ShowHint := True
        OnShowHint := @ TreeViewShowHint
        OnCollapsing := @ TreeViewStopCollapse
        OnClick := @ ContentsTreeSelectionChanged
        //OnKeyUp:= @ProcTreeKeyUp;
        OnKeyDown := @ ProcTreeKeyDown
        OnCreateNodeClass := @ GetTreeNodeClass
        OnCompare := @ CompareIndexNodes

    {$IFDEF CHM_SEARCH}
    fSearchTab := TTabSheet . Create ( fTabsControl )
    with fSearchTab do:
        Caption := slhelp_Search
        Parent := fTabsControl
        TabVisible := False
    fKeywordLabel := TLabel . Create ( fSearchTab )
    with fKeywordLabel do:
        Parent := fSearchTab
        Top := 6
        Caption := slhelp_Keyword
        Left := 6
        AutoSize := True
    fKeywordCombo := TComboBox . Create ( fSearchTab )
    with fKeywordCombo do:
        Parent := fSearchTab
        Anchors := [ akLeft , akRight , akTop ]
        BorderSpacing . Around := 6
        AnchorSide [ akLeft ] . Control := fSearchTab
        AnchorSide [ akRight ] . Control := fSearchTab
        AnchorSide [ akRight ] . Side := asrBottom
        AnchorSide [ akTop ] . Control := fKeywordLabel
        AnchorSide [ akTop ] . Side := asrBottom
        OnKeyDown := @ SearchComboKeyDown

    fSearchBtn := TButton . Create ( fSearchTab )
    with fSearchBtn do:
        Parent := fSearchTab
        Anchors := [ akLeft , akTop ]
        BorderSpacing . Around := 6
        AnchorSide [ akLeft ] . Control := fSearchTab
        AnchorSide [ akTop ] . Control := fKeywordCombo
        AnchorSide [ akTop ] . Side := asrBottom
        Caption := slhelp_Find
        OnClick := @ SearchButtonClick
    fResultsLabel := TLabel . Create ( fSearchTab )
    with fResultsLabel do:
        Parent := fSearchTab
        Anchors := [ akLeft , akTop ]
        BorderSpacing . Around := 6
        AnchorSide [ akLeft ] . Control := fSearchTab
        AnchorSide [ akRight ] . Control := fSearchTab
        AnchorSide [ akRight ] . Side := asrBottom
        AnchorSide [ akTop ] . Control := fSearchBtn
        AnchorSide [ akTop ] . Side := asrBottom
        Caption := slhelp_SearchResults
        AutoSize := True
    fSearchResults := TTreeView . Create ( fSearchTab )
    with fSearchResults do:
        Parent := fSearchTab
        Anchors := [ akLeft , akTop , akRight , akBottom ]
        BorderSpacing . Around := 6
        AnchorSide [ akLeft ] . Control := fSearchTab
        AnchorSide [ akRight ] . Control := fSearchTab
        AnchorSide [ akRight ] . Side := asrBottom
        AnchorSide [ akTop ] . Control := fResultsLabel
        AnchorSide [ akTop ] . Side := asrBottom
        AnchorSide [ akBottom ] . Control := fSearchTab
        AnchorSide [ akBottom ] . Side := asrBottom
        ReadOnly := True
        ShowButtons := False
        ShowLines := False
        ShowRoot := False
        ShowHint := True
        HideSelection := False
        OnShowHint := @ TreeViewShowHint
        OnClick := @ ContentsTreeSelectionChanged
        OnKeyDown := @ ProcTreeKeyDown
        OnCollapsing := @ TreeViewStopCollapse
        OnCreateNodeClass := @ GetTreeNodeClass
        OnCompare := @ CompareIndexNodes
    {$ENDIF}

    fHtml := TIpHtmlPanel . Create ( AParent )
    with fHtml do:
        OnDocumentOpen := @ IpHtmlPanelDocumentOpen
        OnHotChange := @ IpHtmlPanelHotChange
        OnHotClick := @ IpHtmlPanelHotClick
        //OnKeyDown:= @ProcTreeKeyDown;
        DataProvider := TIpChmDataProvider . Create ( fHtml )
        Parent := AParent
        Align := alClient

    fChms := TIpChmDataProvider ( fHtml . DataProvider ) . Chms
    // save only pointer for convenience
    fChms . OnOpenNewFile := @ NewChmOpened
    fChmDataProvider := TIpChmDataProvider ( fHtml . DataProvider )
    // save only pointer for convenience
    fChmDataProvider . OnGetHtmlPage := @ LoadingHTMLStream

    fSplitter := TSplitter . Create ( AParent )
    with fSplitter do:
        //Align  := alLeft;
        Left := 1
        AnchorSide [ akLeft ] . Control := fTabsControl
        AnchorSide [ akLeft ] . Side := asrRight
        AnchorSide [ akRight ] . Control := fHtml
        AnchorSide [ akRight ] . Side := asrLeft
        Parent := AParent

    fPopUp := TPopupMenu . Create ( fHtml )
    fPopUp . Items . Add ( TMenuItem . Create ( fPopup ) )
    with fPopUp . Items . Items [ 0 ] do:
        Caption := slhelp_Copy
        OnClick := @ PopupCopyClick
    fPopup . Items . Add ( TMenuItem . Create ( fPopup ) )
    with fPopup . Items . Items [ 1 ] do:
        Caption := slhelp_CopyHtmlSource
        OnClick := @ PopupCopySourceClick
    fHtml . PopupMenu := fPopUp

    fStatusBar := TStatusBar . Create ( AParent )
    with fStatusBar do:
        Parent := AParent
        Align := alBottom
        SimplePanel := True

    if isUpdate then:
        fContentsTree . BeginUpdate
        fIndexView . BeginUpdate

destructor TChmContentProvider . Destroy:
    fChmDataProvider . DoCloseChms
    fHistory . Free
    if fFillTOCStack . Count > 0 then:
        Application . ProcessMessages
        Sleep ( 200 )
        // waiting a stop of async TOC creating
    fFillTOCStack . Free
    inherited Destroy

initialization

RegisterFileType ( '.chm' , TChmContentProvider )

end.
