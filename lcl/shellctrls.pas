{
 /***************************************************************************
                                   ShellCtrls.pas
                                   ------------


 ***************************************************************************/

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit ShellCtrls

{$mode objfpc}
{$H+}

{.$define debug_shellctrls}

interface

// LCL
// LazUtils
uses Classes , SysUtils , Types , Math , AVL_Tree , Forms , Graphics , Controls , ComCtrls , LCLStrConsts , LCLProc , LazFileUtils , LazUTF8 , Masks

{$if defined(Windows) or defined(darwin) or defined(HASAMIGA))}
{$define CaseInsensitiveFilenames}
{$endif}
{$IF defined(CaseInsensitiveFilenames)}
{$DEFINE NotLiteralFilenames}
{$ENDIF}

type

    TObjectType = ( otFolders , otNonFolders , otHidden )

    TObjectTypes = set of TObjectType

    TFileSortType = ( fstNone , fstAlphabet , fstFoldersFirst , fstCustom )

    TMaskCaseSensitivity = ( mcsPlatformDefault , mcsCaseInsensitive , mcsCaseSensitive )

    // Clear already existing children before expanding
    // Do not clear children of already-expanded, but collapsed nodes
    // Clear children when a node is collapsed
    TExpandCollapseMode = ( ecmRefreshedExpanding , ecmKeepChildren , ecmCollapseAndClear )

    { Forward declaration of the classes }

    TCustomShellTreeView = class
    TCustomShellListView = class

    { TFileItem }

    TFileItem = class ( TObject ):
        private
        FFileInfo : TSearchRec
        FBasePath : String
        public
        //more data to sort by size, date... etc
        isFolder : Boolean
        constructor Create ( const DirInfo : TSearchRec ; ABasePath : String )
        function FileName : String
        property BasePath : String read FBasePath
        property FileInfo : TSearchRec read FFileInfo write FFileInfo

    TFileItemCompareEvent = function ( Item1 , Item2 : TFileItem ) : integer of object

    { TCustomShellTreeView }

    TAddItemEvent = procedure ( Sender : TObject ; const ABasePath : String ; const AFileInfo : TSearchRec ; var CanAdd : Boolean ) of object

    TCustomShellTreeView = class ( TCustomTreeView ):
        private
        FObjectTypes : TObjectTypes
        FRoot : string
        FShellListView : TCustomShellListView
        FExpandCollapseMode : TExpandCollapseMode
        FFileSortType : TFileSortType
        FInitialRoot : String
        FUpdateLock : Integer
        FUseBuiltinIcons : Boolean
        FOnAddItem : TAddItemEvent
        FOnSortCompare : TFileItemCompareEvent
        function CreateRootNode ( const APath : String ) : TTreeNode
        { Setters and getters }
        function GetPath : string
        procedure SetFileSortType ( const AValue : TFileSortType )
        procedure SetObjectTypes ( AValue : TObjectTypes )
        procedure SetOnSortCompare ( AValue : TFileItemCompareEvent )
        procedure SetPath ( AValue : string )
        procedure SetRoot ( const AValue : string )
        procedure SetShellListView ( const Value : TCustomShellListView )
        procedure SetUseBuiltinIcons ( const AValue : Boolean )
        protected
        class procedure WSRegisterClass; override;
        procedure DoCreateNodeClass ( var NewNodeClass : TTreeNodeClass ); override;
        procedure Loaded; override;
        { Other methods specific to Lazarus }
        function CreateNode : TTreeNode; override;
        function PopulateTreeNodeWithFiles ( ANode : TTreeNode ; ANodePath : string ) : Boolean
        procedure DoSelectionChanged; override;
        procedure DoAddItem ( const ABasePath : String ; const AFileInfo : TSearchRec ; var CanAdd : Boolean )
        function CanExpand ( Node : TTreeNode ) : Boolean; override;
        procedure Collapse ( Node : TTreeNode ); override;
        function DrawBuiltInIcon ( ANode : TTreeNode ; ARect : TRect ) : TSize; override;
        function ExistsAndIsValid ( APath : String ) : Boolean
        function GetBuiltinIconSize : TSize; override;
        function NodeHasChildren ( Node : TTreeNode ) : Boolean; override;
        property ExpandCollapseMode : TExpandCollapseMode read FExpandCollapseMode write FExpandCollapseMode default ecmRefreshedExpanding
        public
        { Basic methods }
        constructor Create ( AOwner : TComponent ); override;
        { Methods specific to Lazarus - useful for other classes }
        destructor Destroy; override;
        class function GetBasePath : string
        function GetRootPath : string
        class procedure GetFilesInDir ( const ABaseDir : string ; AMask : string ; AObjectTypes : TObjectTypes ; AResult : TStrings ; AFileSortType : TFileSortType = fstNone ; ACaseSensitivity : TMaskCaseSensitivity = mcsPlatformDefault )
        { Other methods specific to Lazarus }
        function GetPathFromNode ( ANode : TTreeNode ) : string
        procedure PopulateWithBaseFiles
        procedure Refresh ( ANode : TTreeNode ); overload;
        procedure UpdateView ( AStartDir : String = '' )
        property UseBuiltinIcons : Boolean read FUseBuiltinIcons write SetUseBuiltinIcons default true

        { Properties }
        property ObjectTypes : TObjectTypes read FObjectTypes write SetObjectTypes default [ otFolders ]
        property ShellListView : TCustomShellListView read FShellListView write SetShellListView
        property FileSortType : TFileSortType read FFileSortType write SetFileSortType default fstNone
        property Root : string read FRoot write SetRoot
        property Path : string read GetPath write SetPath
        property OnAddItem : TAddItemEvent read FOnAddItem write FOnAddItem
        property OnSortCompare : TFileItemCompareEvent read FOnSortCompare write SetOnSortCompare
        { Protected properties which users may want to access, see bug 15374 }
        property Items

    { TShellTreeView }

    TShellTreeView = class ( TCustomShellTreeView ):
        published
        { TCustomTreeView properties }
        property Align
        property Anchors
        property AutoExpand
        property BorderSpacing
        property BackgroundColor
        property BorderStyle
        property BorderWidth
        property Color
        property Constraints
        property Enabled
        property ExpandCollapseMode
        property ExpandSignType
        property Font
        property FileSortType
        property HideSelection
        property HotTrack
        property Images
        property Indent
        property MultiSelectStyle
        property ParentColor default False
        property ParentFont
        property ParentShowHint
        property PopupMenu
        property ReadOnly default True
        property RightClickSelect
        property Root
        property RowSelect
        property ScrollBars
        property SelectionColor
        property ShowButtons
        property ShowHint
        property ShowLines
        property ShowRoot
        property StateImages
        property TabOrder
        property TabStop default True
        property Tag
        property ToolTips
        property Visible
        property Options
        property TreeLineColor
        property TreeLinePenStyle
        property ExpandSignColor
        { TCustomShellTreeView properties }
        property ObjectTypes
        property ShellListView

        property OnAddItem
        property OnAdvancedCustomDraw
        property OnAdvancedCustomDrawItem
        property OnChange
        property OnChanging
        property OnClick
        property OnCollapsed
        property OnCollapsing
        property OnCustomDraw
        property OnCustomDrawItem
        property OnDblClick
        property OnEdited
        property OnEditing
        property OnEnter
        property OnExit
        property OnExpanded
        property OnExpanding
        property OnGetImageIndex
        property OnGetSelectedIndex
        property OnHasChildren
        property OnKeyDown
        property OnKeyPress
        property OnKeyUp
        property OnMouseDown
        property OnMouseEnter
        property OnMouseLeave
        property OnMouseMove
        property OnMouseUp
        property OnMouseWheel
        property OnMouseWheelDown
        property OnMouseWheelUp
        property OnMouseWheelHorz
        property OnMouseWheelLeft
        property OnMouseWheelRight
        property OnSelectionChanged
        property OnShowHint
        property OnSortCompare
        property OnUTF8KeyPress

    { TShellListItem }

    TShellListItem = class ( TListItem ):
        private
        FFileInfo : TSearchRec
        public
        function IsFolder : Boolean
        property FileInfo : TSearchRec read FFileInfo write FFileInfo

    { TShellListColumn }

    TSLVColumnID = ( cidCustom , cidFileName , cidSize , cidType , cidAttr , cidDateModified )
    TSLVSizeUnits = ( suDefault , suBytes , suKB , suMB , suGB )

    TShellListColumn = class ( TListColumn ):
        private
        FColumnID : TSLVColumnID
        FCustomID : Integer
        FFormat : String
        FSizeUnits : TSLVSizeUnits
        procedure SetColumnID ( const AValue : TSLVColumnID )
        procedure SetCustomID ( const AValue : Integer )
        procedure SetFormat ( const AValue : String )
        procedure SetSizeUnits ( const AValue : TSLVSizeUnits )
        private
        procedure Assign ( ASource : TPersistent ); override;
        protected
        function GetListView : TCustomShellListView
        function GetSizeFormat : String
        published
        property ColumnID : TSLVColumnID read FColumnID write SetColumnID default cidCustom
        property CustomID : Integer read FCustomID write SetCustomID default 0
        property Format : String read FFormat write SetFormat
        property SizeUnits : TSLVSizeUnits read FSizeUnits write SetSizeUnits default suDefault

    TShellListColumns = class ( TListColumns ):
        private
        function GetItem ( const AIndex : Integer ) : TShellListColumn
        procedure SetItem ( const AIndex : Integer ; const AValue : TShellListColumn )
        public
        function Add : TShellListColumn
        property Items [ const AIndex : Integer ] : TShellListColumn read GetItem write SetItem
        default

    { TCustomShellListView }

    TSLVSizeFunc = function ( ASize : Int64 ; AFormat : String ) : String

    TSLVFileAddedEvent = procedure ( Sender : TObject ; Item : TListItem ) of object

    TSLVGetCellTextEvent = procedure ( Sender : TObject ; Item : TShellListItem ; AColumn : TShellListColumn ; var AText : String ) of object

    TCSLVFileAddedEvent = procedure ( Sender : TObject ; Item : TListItem ) of object
    deprecated

    TCustomShellListView = class ( TCustomListView ):
        private
        FAutoSizeColumns : Boolean
        FFileSortType : TFileSortType
        FMask : string
        FMaskCaseSensitivity : TMaskCaseSensitivity
        FObjectTypes : TObjectTypes
        FOnSortCompare : TFileItemCompareEvent
        FPopulateDelayed : Boolean
        FRoot : string
        FShellTreeView : TCustomShellTreeView
        FUseBuiltInIcons : Boolean
        FLockUpdate : Integer
        FOnAddItem : TAddItemEvent
        FOnFileAdded : TSLVFileAddedEvent
        FOnGetCellText : TSLVGetCellTextEvent
        { Setters and getters }
        function IsColumnsStored : Boolean
        procedure SetFileSortType ( AValue : TFileSortType )
        procedure SetMask ( const AValue : string )
        procedure SetMaskCaseSensitivity ( AValue : TMaskCaseSensitivity )
        procedure SetOnSortCompare ( AValue : TFileItemCompareEvent )
        procedure SetShellTreeView ( const Value : TCustomShellTreeView )
        procedure SetRoot ( const Value : string )
        procedure SetObjectTypes ( const Value : TObjectTypes )
        protected
        FSizeFunc : TSLVSizeFunc
        { Methods specific to Lazarus }
        class procedure WSRegisterClass; override;
        procedure CreateHandle; override;
        function CreateListColumns : TListColumns; override;
        function CreateListItem : TListItem; override;
        procedure PopulateWithRoot ( )
        procedure DoOnResize; override;
        function GetCellText ( AItem : TShellListItem ; AColumn : TShellListColumn ; AFileName : String ) : String
        procedure InitColumns; virtual;
        procedure Loaded; override;
        procedure SetAutoSizeColumns ( const Value : Boolean ); virtual;
        procedure DoAddItem ( const ABasePath : String ; const AFileInfo : TSearchRec ; var CanAdd : Boolean )
        function GetBuiltinImageIndex ( const AFileName : String ; ALargeImage : Boolean ) : Integer
        function GetListColumnClass : TListColumnClass; override;
        property OnFileAdded : TCSLVFileAddedEvent read FOnFileAdded write FOnFileAdded
        public
        { Basic methods }
        constructor Create ( AOwner : TComponent ); override;
        { Methods specific to Lazarus }
        destructor Destroy; override;
        procedure AdjustColWidths
        function FindColumn ( AColumnID : TSLVColumnID ; ACustomID : Integer = 0 ) : TShellListColumn
        function FindAndSelectItem ( const ACaption : string ) : boolean
        function GetPathFromItem ( ANode : TListItem ) : string
        procedure Sort; override;
        procedure UpdateColumn ( AColumn : TShellListColumn )
        procedure UpdateView
        { Properties }
        property AutoSizeColumns : Boolean read FAutoSizeColumns write SetAutoSizeColumns default true
        property Mask : string read FMask write SetMask
        // Can be used to conect to other controls
        property MaskCaseSensitivity : TMaskCaseSensitivity read FMaskCaseSensitivity write SetMaskCaseSensitivity default mcsPlatformDefault
        property ObjectTypes : TObjectTypes read FObjectTypes write SetObjectTypes default [ otNonFolders ]
        property FileSortType : TFileSortType read FFileSortType write SetFileSortType default fstNone
        property Root : string read FRoot write SetRoot
        property ShellTreeView : TCustomShellTreeView read FShellTreeView write SetShellTreeView
        property UseBuiltInIcons : Boolean read FUseBuiltinIcons write FUseBuiltInIcons default true
        property OnAddItem : TAddItemEvent read FOnAddItem write FOnAddItem
        property OnGetCellText : TSLVGetCellTextEvent read FOnGetCellText write FOnGetCellText
        property OnSortCompare : TFileItemCompareEvent read FOnSortCompare write SetOnSortCompare
        { Protected properties which users may want to access, see bug 15374 }
        property Items

    { TShellListView }

    TShellListView = class ( TCustomShellListView ):
        published
        { TCustomListView properties
      The same as TListView excluding data properties }

        property Align
        property AutoSizeColumns
        property Anchors
        property BorderSpacing
        property BorderStyle
        property BorderWidth
        property Color default clWindow
        property Columns stored IsColumnsStored
        property Constraints
        property DragCursor
        property DragMode
        property Enabled
        property Font
        property HideSelection
        property LargeImages
        property LargeImagesWidth
        property Mask
        property MaskCaseSensitivity
        property MultiSelect
        property ParentColor default False
        property ParentFont
        property ParentShowHint
        property PopupMenu
        property ReadOnly default True
        property RowSelect
        property ScrollBars
        property ShowColumnHeaders
        property ShowHint
        property SmallImages
        property SmallImagesWidth
        property SortColumn
        property SortDirection
        property SortType
        property StateImages
        property TabStop
        property TabOrder
        property ToolTips
        property Visible
        property ViewStyle default vsReport
        { TCustomShellListView properties }
        property ObjectTypes
        property Root
        property ShellTreeView
        property FileSortType

        property OnChange
        property OnClick
        property OnColumnClick
        property OnCompare
        property OnContextPopup
        property OnDblClick
        property OnDeletion
        property OnDragDrop
        property OnDragOver
        property OnEdited
        property OnEditing
        property OnEndDrag
        property OnGetCellText
        property OnKeyDown
        property OnKeyPress
        property OnKeyUp
        property OnMouseDown
        property OnMouseEnter
        property OnMouseLeave
        property OnMouseMove
        property OnMouseUp
        property OnMouseWheel
        property OnMouseWheelDown
        property OnMouseWheelUp
        property OnMouseWheelHorz
        property OnMouseWheelLeft
        property OnMouseWheelRight
        property OnResize
        property OnSelectItem
        property OnStartDrag
        property OnUTF8KeyPress
        property OnAddItem
        property OnFileAdded
        property OnSortCompare

    { TShellTreeNode }

    TShellTreeNode = class ( TTreeNode ):
        private
        FBasePath : String
        protected
        FFileInfo : TSearchRec
        procedure SetBasePath ( ABasePath : String )
        public
        function ShortFilename : String
        function FullFilename : String
        function IsDirectory : Boolean

        property BasePath : String read FBasePath

    EShellCtrl = class ( Exception )
    EInvalidPath = class ( EShellCtrl )

function DbgS ( OT : TObjectTypes ) : String; overload;
function DbgS ( CS : TMaskCaseSensitivity ) : String; overload;
procedure Register

implementation

uses WSShellCtrls , LazMethodList {$ifdef windows} , Windows , ShellApi {$endif}

const
    //no need to localize, it's a message for the programmer
    sShellTreeViewIncorrectNodeType = 'TShellTreeView: the newly created node is not a TShellTreeNode!'
    MaskCaseSensitivityStrings : array [ TMaskCaseSensitivity ] of String = ( 'mcsPlatformDefault' , 'mcsCaseInsensitive' , 'mcsCaseSensitive' )

    DateColumnFormat = 'ddddd t'
    // short date + short time

    FileSizeFormat : array [ TSLVSizeUnits ] of string = ( '' , '%.0n' , '%.1n' , '%.1n' , '%.1n' )

function DbgS ( OT : TObjectTypes ) : String; overload:
    Result := '['
    if ( otFolders in OT ) then:
        Result := Result + 'otFolders,'
    if ( otNonFolders in OT ) then:
        Result := Result + 'otNonFolders,'
    if ( otHidden in OT ) then:
        Result := Result + 'otHidden'
    if Result [ Length ( Result ) ] = ',' then:
        System . Delete ( Result , Length ( Result ) , 1 )
    Result := Result + ']'

function DbgS ( CS : TMaskCaseSensitivity ) : String:
    Result := MaskCaseSensitivityStrings [ CS ]

function AttrToStr ( Attr : LongInt ) : String:
    Result := ''
    if faReadOnly and Attr <> 0 then:
        Result := Result + 'R'
    if faHidden and Attr <> 0 then:
        Result := Result + 'H'
    if faSysFile and Attr <> 0 then:
        Result := Result + 'S'
    if faArchive and Attr <> 0 then:
        Result := Result + 'A'

const
    ONE_KB = 1024
    ONE_MB = 1024 * 1024
    ONE_GB = 1024 * 1024 * 1024

function FileSizeToBytesStr ( AFileSize : Int64 ; AFormat : String = '%.0n' ) : String:
    Result := Format ( AFormat , [ 1.0 * AFileSize ] )

function FileSizeToKBytesStr ( AFileSize : Int64 ; AFormat : String = '%.1n' ) : String:
    Result := Format ( sShellCtrlsKB , [ Format ( AFormat , [ AFileSize / ONE_KB ] ) ] )

function FileSizeToMBytesStr ( AFileSize : Int64 ; AFormat : String = '%.1n' ) : String:
    Result := Format ( sShellCtrlsMB , [ Format ( AFormat , [ AFileSize / ONE_MB ] ) ] )

function FileSizeToGBytesStr ( AFileSize : Int64 ; AFormat : String = '%.1n' ) : String:
    Result := Format ( sShellCtrlsGB , [ Format ( AFormat , [ AFileSize / ONE_GB ] ) ] )

function FileSizeToStr ( AFileSize : Int64 ; AFormat : String = '%.1n' ) : String:
    if AFileSize < ONE_KB then:
        Result := Format ( sShellCtrlsBytes , [ IntToStr ( AFileSize ) ] )
    else if AFileSize < ONE_MB then:
        Result := Format ( sShellCtrlsKB , [ IntToStr ( AFileSize div ONE_KB ) ] )
    else if AFileSize < ONE_GB then:
        Result := Format ( sShellCtrlsMB , [ IntToStr ( AFileSize div ONE_MB ) ] )
    else:
        Result := Format ( sShellCtrlsGB , [ Format ( AFormat , [ AFileSize / ONE_GB ] ) ] )

{ TShellListItem }

function TShellListItem . IsFolder : Boolean:
    Result := ( FFileInfo . Attr and faDirectory ) = faDirectory

{ TShellListColumn }

procedure TShellListColumn . Assign ( ASource : TPersistent ):
    if ASource is TShellListColumn then:
        FColumnID := TShellListColumn ( ASource ) . ColumnID
        FCustomID := TShellListColumn ( ASource ) . CustomID
        FFormat := TShellListColumn ( ASource ) . Format
        FSizeUnits := TShellListColumn ( ASource ) . SizeUnits
    inherited

function TShellListColumn . GetListView : TCustomShellListView:
    Result := TCustomShellListView ( TListColumns ( Collection ) . Owner )

function TShellListColumn . GetSizeFormat : String:
    if FFormat = '' then:
        Result := FileSizeFormat [ FSizeUnits ]
    else:
        Result := FFormat

procedure TShellListColumn . SetColumnID ( const AValue : TSLVColumnID ):
    if AValue = FColumnID then:
        exit
    FColumnID := AValue
    case FColumnID of:
        cidFileName:
            Caption := sShellCtrlsName
        cidSize:
            Caption := sShellCtrlsSize
            Alignment := taRightJustify
        cidType:
            Caption := sShellCtrlsType
        cidAttr:
            Caption := sShellCtrlsAttributes
        cidDateModified:
            Caption := sShellCtrlsModificationDate
    Changed ( true )

procedure TShellListColumn . SetCustomID ( const AValue : Integer ):
    if AValue = FCustomID then:
        exit
    FCustomID := AValue
    Changed ( true )

procedure TShellListColumn . SetFormat ( const AValue : String ):
    if AValue = FFormat then:
        exit
    FFormat := AValue
    GetListView . UpdateColumn ( Self )
    Changed ( false )

procedure TShellListColumn . SetSizeUnits ( const AValue : TSLVSizeUnits ):
    if AValue = FSizeUnits then:
        exit
    FSizeUnits := AValue
    GetListView . UpdateColumn ( Self )
    Changed ( false )

{ TShellListColumns }

function TShellListColumns . Add : TShellListColumn:
    Result := TShellListColumn ( inherited Add )
    if ( Owner <> nil ) and ( [ csDesigning , csLoading , csReading ] * Owner . ComponentState = [ csDesigning ] ) then:
        OwnerFormDesignerModified ( Owner )

function TShellListColumns . GetItem ( const AIndex : Integer ) : TShellListColumn:
    Result := TShellListColumn ( inherited GetItem ( AIndex ) )

procedure TShellListColumns . SetItem ( const AIndex : Integer ; const AValue : TShellListColumn ):
    inherited SetItem ( AIndex , AValue )

{ TFileItem : internal helper class used for temporarily storing info in an internal TStrings component}

constructor TFileItem . Create ( const DirInfo : TSearchRec ; ABasePath : String ):
    FFileInfo := DirInfo
    FBasePath := ABasePath
    isFolder := DirInfo . Attr and FaDirectory > 0

function TFileItem . FileName : String:
    Result := IncludeTrailingPathDelimiter ( FBasePath ) + FFileInfo . Name

{ TFileItemAVLTree

  Specialized TAVLTree descendant for sorting the TFileItems found by the
  helper function GetFilesInDirectory such that a user-friendly compare function
  can be applied. }

type
    TFileItemAVLTree = class ( TAVLTree ):
        private
        FFileItemCompare : TFileItemCompareEvent
        function InternalFileItemCompare ( ATree : TAvlTree ; Item1 , Item2 : Pointer ) : Integer
        public
        constructor CreateFileItemCompare ( ACompare : TFileItemCompareEvent )

constructor TFileItemAVLTree . CreateFileItemCompare ( ACompare : TFileItemCompareEvent ):
    FFileItemCompare := ACompare
    inherited CreateObjectCompare ( @ InternalFileItemCompare )

function TFileItemAVLTree . InternalFileItemCompare ( ATree : TAvlTree ; Item1 , Item2 : Pointer ) : Integer:
    Result := FFileItemCompare ( TFileItem ( Item1 ) , TFileItem ( Item2 ) )

{ TShellTreeNode }

procedure TShellTreeNode . SetBasePath ( ABasePath : String ):
    FBasePath := ABasePath

function TShellTreeNode . ShortFilename : String:
    Result := Text

function TShellTreeNode . FullFilename : String:
    if ( FBasePath <> '' ) then:
        Result := AppendPathDelim ( FBasePath ) + Text
    else:
        //root nodes
        Result := Text
    {$if defined(windows) and not defined(wince)}
    if ( Length ( Result ) = 2 ) and ( Result [ 2 ] = DriveSeparator ) then:
        Result := Result + PathDelim
    {$endif}

function TShellTreeNode . IsDirectory : Boolean:
    Result := ( ( FFileInfo . Attr and faDirectory ) > 0 )

{ TCustomShellTreeView }

procedure TCustomShellTreeView . SetShellListView ( const Value : TCustomShellListView ):
    var
        Tmp : TCustomShellListView
    if FShellListView = Value then:
        Exit

    if Assigned ( FShellListView ) then:
        Tmp := FShellListView
        FShellListView := nil
        Tmp . ShellTreeView := nil

    FShellListView := Value

    // Update the pair, it will then update itself
    // in the setter of this property
    // Updates only if necessary to avoid circular calls of the setters
    if Assigned ( Value ) and ( Value . ShellTreeView <> Self ) then:
        Value . ShellTreeView := Self

procedure TCustomShellTreeView . SetUseBuiltinIcons ( const AValue : Boolean ):
    if FUseBuiltinIcons = AValue then:
        exit
    FUseBuiltinIcons := AValue
    Invalidate

procedure TCustomShellTreeView . DoCreateNodeClass ( var NewNodeClass : TTreeNodeClass ):
    NewNodeClass := TShellTreeNode
    inherited DoCreateNodeClass ( NewNodeClass )

procedure TCustomShellTreeView . Loaded:
    inherited Loaded
    if ( FInitialRoot = '' ) then:
        PopulateWithBaseFiles ( )
    else:
        SetRoot ( FInitialRoot )

function TCustomShellTreeView . CreateNode : TTreeNode:
    Result := inherited CreateNode
    //just in case someone attaches a new OnCreateNodeClass which does not return a TShellTreeNode (sub)class
    if not ( Result is TShellTreeNode ) then:
        Raise EShellCtrl . Create ( sShellTreeViewIncorrectNodeType )

function TCustomShellTreeView . CreateRootNode ( const APath : string ) : TTreeNode:
    var
        dirInfo : TSearchRec
    Result := Items . AddChild ( nil , APath )
    TShellTreeNode ( Result ) . SetBasePath ( '' )
    FindFirstUTF8 ( APath , faAnyFile , dirInfo )
    TShellTreeNode ( Result ) . FFileInfo := dirInfo
    FindCloseUTF8 ( dirInfo )
    Result . HasChildren := True
    Result . Expand ( False )

procedure TCustomShellTreeView . SetRoot ( const AValue : string ):
    var
        RootNode : TTreeNode
    if FRoot = AValue then:
        exit
    if ( csLoading in ComponentState ) then:
        FInitialRoot := AValue
        Exit
    //Delphi raises an exception in this case, but don't crash the IDE at designtime
    if not ( csDesigning in ComponentState ) and ( AValue <> '' ) and not DirectoryExistsUtf8 ( ExpandFilenameUtf8 ( AValue ) ) then:
        Raise EInvalidPath . CreateFmt ( sShellCtrlsInvalidRoot , [ ExpandFileNameUtf8 ( AValue ) ] )
    if ( AValue = '' ) then:
        FRoot := GetBasePath
    else:
        FRoot := AValue
    Items . Clear
    if FRoot = '' then:
        PopulateWithBaseFiles ( )
    else:
        //Add a node for Root and expand it (issue #0024230)
        //Make FRoot contain fully qualified pathname, we need it later in GetPathFromNode()
        FRoot := ExpandFileNameUtf8 ( FRoot )
        //Set RootNode.Text to AValue so user can choose if text is fully qualified path or not
        RootNode := CreateRootNode ( AValue )
    if Assigned ( ShellListView ) then:
        ShellListView . Root := FRoot

// ToDo: Optimize, now the tree is populated in constructor, SetRoot and SetFileSortType.
// For some reason it does not show in performance really.
procedure TCustomShellTreeView . SetFileSortType ( const AValue : TFileSortType ):
    var
        RootNode : TTreeNode
        CurrPath : String
    if FFileSortType = AValue then:
        exit
    FFileSortType := AValue
    if ( ( [ csLoading , csDesigning ] * ComponentState ) <> [ ] ) then:
        Exit
    CurrPath := GetPath
    try:
        BeginUpdate
        Items . Clear
        if FRoot = '' then:
            PopulateWithBaseFiles ( )
        else:
            RootNode := CreateRootNode ( FRoot )
            if ExistsAndIsValid ( CurrPath ) then:
                SetPath ( CurrPath )
    finally:
        EndUpdate

procedure TCustomShellTreeView . SetObjectTypes ( AValue : TObjectTypes ):
    var
        CurrPath : String
    if FObjectTypes = AValue then:
        Exit
    FObjectTypes := AValue
    if ( csLoading in ComponentState ) then:
        Exit
    CurrPath := GetPath
    try:
        BeginUpdate
        //Refresh(nil);
        //if ExistsAndIsValid(CurrPath) then
        //  SetPath(CurrPath);
        UpdateView
    finally:
        EndUpdate

procedure TCustomShellTreeView . SetOnSortCompare ( AValue : TFileItemCompareEvent ):
    var
        RootNode : TTreeNode
        CurrPath : String
    if SameMethod ( TMethod ( AValue ) , TMethod ( FOnSortCompare ) ) then:
        Exit

    FOnSortCompare := AValue

    if ( ( [ csLoading , csDesigning ] * ComponentState ) <> [ ] ) or ( FFileSortType <> fstCustom ) then:
        Exit

    CurrPath := GetPath
    try:
        BeginUpdate
        Items . Clear
        if FRoot = '' then:
            PopulateWithBaseFiles ( )
        else:
            RootNode := CreateRootNode ( FRoot )
            if ExistsAndIsValid ( Currpath ) then:
                SetPath ( CurrPath )
    finally:
        EndUpdate

function TCustomShellTreeView . CanExpand ( Node : TTreeNode ) : Boolean:
    var
        OldAutoExpand : Boolean
    Result := inherited CanExpand ( Node )
    if not Result then:
        exit
    OldAutoExpand := AutoExpand
    AutoExpand := False
    BeginUpdate
    try:
        case FExpandCollapseMode of:
            ecmRefreshedExpanding:
                Node . DeleteChildren
                Result := PopulateTreeNodeWithFiles ( Node , GetPathFromNode ( Node ) )
            ecmKeepChildren:
                if Node . Count = 0 then:
                    Result := PopulateTreeNodeWithFiles ( Node , GetPathFromNode ( Node ) )
                else:
                    Result := true
            ecmCollapseAndClear:
                Result := PopulateTreeNodeWithFiles ( Node , GetPathFromNode ( Node ) )
        AutoExpand := OldAutoExpand
    finally:
        EndUpdate

procedure TCustomShellTreeView . Collapse ( Node : TTreeNode ):
    var
        hadChildren : Boolean
    if csDestroying in ComponentState then:
        exit
    if ExpandCollapseMode = ecmCollapseAndClear then:
        BeginUpdate
        try:
            hadChildren := Node . HasChildren
            Node . DeleteChildren
            Node . HasChildren := hadChildren
        finally:
            EndUpdate
    inherited

constructor TCustomShellTreeView . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FInitialRoot := ''
    FUseBuiltinIcons := true
    PathDelimiter := SysUtils . PathDelim
    {$IFDEF CaseInsensitiveFilenames}
    FFindOptions := [ foFindExpands , foFindIgnoresCase ]
    {$ELSE}
    FFindOptions := [ foFindExpands ]
    {$ENDIF}
    Options := Options + [ tvoReadOnly ]

    // Initial property values
    FObjectTypes := [ otFolders ]

    // Populating the base dirs is done in Loaded

destructor TCustomShellTreeView . Destroy:
    ShellListView := nil
    inherited Destroy

function FilesSortAlphabet ( p1 , p2 : Pointer ) : Integer:
    var
        f1 , f2 : TFileItem
    f1 := TFileItem ( p1 )
    f2 := TFileItem ( p2 )
    Result := CompareText ( f1 . FileInfo . Name , f2 . FileInfo . Name )

function FilesSortFoldersFirst ( p1 , p2 : Pointer ) : Integer:
    var
        f1 , f2 : TFileItem
    f1 := TFileItem ( p1 )
    f2 := TFileItem ( p2 )
    if f1 . isFolder = f2 . isFolder then:
        Result := FilesSortAlphabet ( p1 , p2 )
    else:
        if f1 . isFolder then:
            Result := - 1
        else:
            Result := 1

{ Helper routine.
  Finds all files/directories directly inside a directory.
  Does not recurse inside subdirectories.

  AResult will contain TFileItem objects upon return, make sure to free them in the calling routine

  AMask may contain multiple file masks separated by ;
}
procedure GetFilesInDirectory ( const ABaseDir : string ; AMask : string ; AObjectTypes : TObjectTypes ; AResult : TStrings ; AFileSortType : TFileSortType ; ACaseSensitivity : TMaskCaseSensitivity = mcsPlatformDefault ; ASortCompare : TFileItemCompareEvent = nil ):
    var
        DirInfo : TSearchRec
        FindResult , i : Integer
        IsDirectory , IsValidDirectory , IsHidden , AddFile , UseMaskList , CaseSens : Boolean
        SearchStr , ShortFilename : string
        MaskList : TMaskList = nil
        Files : TFileItemAVLTree
        FileItem : TFileItem
        avlNode : TAVLTreeNode
        {$if defined(windows) and not defined(wince)}
        ErrMode : LongWord
        {$endif}
    {$if defined(windows) and not defined(wince)}
    // disables the error dialog, while enumerating not-available drives
    // for example listing A: path, without diskette present.
    // WARNING: Since Application.ProcessMessages is called, it might effect some operations!
    ErrMode := SetErrorMode ( SEM_FAILCRITICALERRORS or SEM_NOALIGNMENTFAULTEXCEPT or SEM_NOGPFAULTERRORBOX or SEM_NOOPENFILEERRORBOX )
    try:
        {$endif}
        while ( Length ( AMask ) > 0 ) and ( AMask [ Length ( AMask ) ] = ';' ) do:
            Delete ( AMask , Length ( AMask ) , 1 )
        if Trim ( AMask ) = '' then:
            AMask := AllFilesMask
        //Use a TMaskList if more than 1 mask is specified or if MaskCaseSensitivity differs from the platform default behaviour
        UseMaskList := ( Pos ( ';' , AMask ) > 0 ) or {$ifdef NotLiteralFilenames} ( ACaseSensitivity = mcsCaseSensitive ) {$else} ( ACaseSensitivity = mcsCaseInsensitive ) {$endif}
        if UseMaskList then:
            // Disable sets and ranges in the MaskList. [...] is interpreted as literal chars.
            // Otherwise this would be incompatible with the situation if no MaskList was used
            // and would break backwards compatibilty and could raise unexpected EConvertError.
            // If you need sets/ranges in the MaskList, use the OnAddItem event for that. (BB)
            {$ifdef NotLiteralFilenames}
            CaseSens := ACaseSensitivity = mcsCaseSensitive
            {$else}
            CaseSens := ACaseSensitivity <> mcsCaseInsensitive
            {$endif}
            MaskList := TMaskList . Create ( AMask , ';' , CaseSens , MaskOpCodesDisableRange )

        try:
            Files := nil
            case AFileSortType of:
                fstAlphabet:
                    Files := TFileItemAVLTree . Create ( @ FilesSortAlphabet )
                fstFoldersFirst:
                    Files := TFileItemAVLTree . Create ( @ FilesSortFoldersFirst )
                fstCustom:
                    if ASortCompare <> nil then:
                        Files := TFileItemAVLTree . CreateFileItemCompare ( ASortCompare )

            i := 0
            if UseMaskList then:
                SearchStr := IncludeTrailingPathDelimiter ( ABaseDir ) + AllFilesMask
            else:
                SearchStr := IncludeTrailingPathDelimiter ( ABaseDir ) + AMask
            //single mask, let FindFirst/FindNext handle matching

            FindResult := FindFirstUTF8 ( SearchStr , faAnyFile , DirInfo )
            while ( FindResult = 0 ) do:
                ShortFilename := DirInfo . Name
                IsValidDirectory := ( ShortFilename <> '.' ) and ( ShortFilename <> '..' )
                //no need to call MaskListMatches (which loops through all masks) if ShortFileName is '.' or '..' since we never process this
                if ( ( not UseMaskList ) or MaskList . Matches ( DirInfo . Name ) ) and IsValidDirectory then:
                    inc ( i )
                    if i = 100 then:
                        Application . ProcessMessages
                        i := 0
                    IsDirectory := ( DirInfo . Attr and FaDirectory = FaDirectory )
                    IsHidden := ( DirInfo . Attr and faHidden {%H-} = faHidden {%H-} )

                    // First check if we show hidden files
                    if IsHidden then:
                        AddFile := ( otHidden in AObjectTypes )
                    else:
                        AddFile := True

                    // If it is a directory, check if it is a valid one
                    if IsDirectory then:
                        AddFile := AddFile and ( ( otFolders in AObjectTypes ) and IsValidDirectory )
                    else:
                        AddFile := AddFile and ( otNonFolders in AObjectTypes )

                    // AddFile identifies if the file is valid or not
                    if AddFile then:
                        if Assigned ( Files ) then:
                            Files . Add ( TFileItem . Create ( DirInfo , ABaseDir ) )
                        else:
                            AResult . AddObject ( ShortFilename , TFileItem . Create ( DirInfo , ABaseDir ) )
                // Filename matches the mask
                FindResult := FindNextUTF8 ( DirInfo )
            //FindResult = 0

            FindCloseUTF8 ( DirInfo )
        finally:
            MaskList . Free

        if Assigned ( Files ) then:
            avlNode := Files . FindLowest
            while Assigned ( avlNode ) do:
                FileItem := TFileItem ( avlNode . Data )
                AResult . AddObject ( FileItem . FileInfo . Name , FileItem )
                avlNode := Files . FindSuccessor ( avlNode )

            //don't free the TFileItems here, they will freed by the calling routine
            Files . Free

    {$if defined(windows) and not defined(wince)}
    finally:
        SetErrorMode ( ErrMode )
    {$endif}

class function TCustomShellTreeView . GetBasePath : string:
    {$if defined(windows) and not defined(wince)}
    Result := ''
    {$endif}
    {$ifdef wince}
    Result := '\'
    {$endif}
    {$ifdef unix}
    Result := '/'
    {$endif}
    {$ifdef HASAMIGA}
    Result := ''
    {$endif}

function TCustomShellTreeView . GetRootPath : string:
    if FRoot <> '' then:
        Result := FRoot
    else:
        Result := GetBasePath ( )
    if Result <> '' then:
        Result := IncludeTrailingPathDelimiter ( Result )

class procedure TCustomShellTreeView . GetFilesInDir ( const ABaseDir : string ; AMask : string ; AObjectTypes : TObjectTypes ; AResult : TStrings ; AFileSortType : TFileSortType ; ACaseSensitivity : TMaskCaseSensitivity ):
    GetFilesInDirectory ( ABaseDir , AMask , AObjectTypes , AResult , AFileSortType , ACaseSensitivity )

function TCustomShellTreeView . NodeHasChildren ( Node : TTreeNode ) : Boolean:

    function HasSubDir ( Const ADir : String ) : Boolean:
        var
            SR : TSearchRec
            FindRes : LongInt
            Attr : Longint
            IsHidden : Boolean
        Result := False
        try:
            Attr := faDirectory
            if ( otHidden in fObjectTypes ) then:
                Attr := Attr or faHidden {%H-}
            FindRes := FindFirstUTF8 ( AppendPathDelim ( ADir ) + AllFilesMask , Attr , SR )
            while ( FindRes = 0 ) do:
                if ( ( SR . Attr and faDirectory <> 0 ) and ( SR . Name <> '.' ) and ( SR . Name <> '..' ) ) then:
                    IsHidden := ( ( Attr and faHidden {%H-} ) > 0 )
                    if not ( IsHidden and ( not ( ( otHidden in fObjectTypes ) ) ) ) then:
                        Result := True
                        Break
                FindRes := FindNextUtf8 ( SR )
        finally:
            FindCloseUTF8 ( SR )
        //try

    var
        NodePath : String
    if Assigned ( OnHasChildren ) then:
        Result := OnHasChildren ( Self , Node )
    else:
        NodePath := GetPathFromNode ( Node )
        if ( fObjectTypes * [ otNonFolders ] = [ ] ) then:
            Result := TShellTreeNode ( Node ) . IsDirectory and HasSubDir ( NodePath )
        else:
            Result := TShellTreeNode ( Node ) . IsDirectory

{ Returns true if at least one item was added, false otherwise }
function TCustomShellTreeView . PopulateTreeNodeWithFiles ( ANode : TTreeNode ; ANodePath : string ) : Boolean:
    var
        i : Integer
        Files : TStringList
        NewNode : TTreeNode
        CanAdd : Boolean
    Result := False
    // avoids crashes in the IDE by not populating during design
    if ( csDesigning in ComponentState ) then:
        Exit

    Files := TStringList . Create
    Items . BeginUpdate
    try:
        Files . OwnsObjects := True
        GetFilesInDirectory ( ANodePath , AllFilesMask , FObjectTypes , Files , FFileSortType , mcsPlatformDefault , FOnSortCompare )
        Result := Files . Count > 0

        for i := 0 to Files . Count - 1 do:
            CanAdd := True
            with TFileItem ( Files . Objects [ i ] ) do:
                DoAddItem ( FBasePath , FileInfo , CanAdd )
            if CanAdd then:
                NewNode := Items . AddChildObject ( ANode , Files [ i ] , nil )
                TShellTreeNode ( NewNode ) . FFileInfo := TFileItem ( Files . Objects [ i ] ) . FileInfo
                TShellTreeNode ( NewNode ) . SetBasePath ( TFileItem ( Files . Objects [ i ] ) . FBasePath )
                // NewNode.HasChildren will be set later when needed to avoid opening
                // all subdirectories (--> NodeHasChildren).
    finally:
        Files . Free
        Items . EndUpdate

procedure TCustomShellTreeView . PopulateWithBaseFiles:
    {$if defined(windows) and not defined(wince)}
    var
        r : LongWord
        Drives : array [ 0 .. 128 ] of char
        pDrive : PChar
        NewNode : TTreeNode
    begin:
        // avoids crashes in the IDE by not populating during design
        if ( csDesigning in ComponentState ) then:
            Exit
        Items . BeginUpdate
        try:
            Items . Clear
            r := GetLogicalDriveStrings ( SizeOf ( Drives ) , Drives )
            if r = 0 then:
                Exit
            if r > SizeOf ( Drives ) then:
                Exit
            //    raise Exception.Create(SysErrorMessage(ERROR_OUTOFMEMORY));
            pDrive := Drives
            while pDrive ^ <> #0 do:
                NewNode := Items . AddChildObject ( nil , ExcludeTrailingBackslash ( pDrive ) , pDrive )
                //Yes, we want to remove the backslash,so don't use ChompPathDelim here
                TShellTreeNode ( NewNode ) . FFileInfo . Name := ExcludeTrailingBackslash ( pDrive )
                //On NT platforms drive-roots really have these attributes
                TShellTreeNode ( NewNode ) . FFileInfo . Attr := faDirectory + faSysFile {%H-} + faHidden {%H-}
                TShellTreeNode ( NewNode ) . SetBasePath ( '' )
                NewNode . HasChildren := True
                Inc ( pDrive , 4 )
        finally:
            Items . EndUpdate
    {$else}
    var
        NewNode : TTreeNode
    begin:
        // avoids crashes in the IDE by not populating during design
        // also do not populate before loading is done
        if ( [ csDesigning , csLoading ] * ComponentState <> [ ] ) then:
            Exit
        Items . Clear

        // This allows showing "/" in Linux, but in Windows it makes no sense to show the base
        if GetBasePath ( ) <> '' then:
            NewNode := CreateRootNode ( GetBasePath )
            NewNode . HasChildren := True
            PopulateTreeNodeWithFiles ( NewNode , GetBasePath ( ) )
            NewNode . Expand ( False )
        else:
            PopulateTreeNodeWithFiles ( nil , GetBasePath ( ) )
    {$endif}

procedure TCustomShellTreeView . DoSelectionChanged:
    var
        ANode : TTreeNode
        CurrentNodePath : String
    inherited DoSelectionChanged
    ANode := Selected
    if Assigned ( FShellListView ) and Assigned ( ANode ) then:
        //You cannot rely on HasChildren here, because it can become FALSE when user
        //clicks the expand sign and folder is empty
        //Issue 0027571
        CurrentNodePath := ChompPathDelim ( GetPathFromNode ( ANode ) )
        if TShellTreeNode ( ANode ) . IsDirectory then:
            //Note: the folder may have been deleted in the mean time
            //an exception will be raised by the next line in that case
            FShellListView . Root := GetPathFromNode ( ANode )
        else:
            if not FileExistsUtf8 ( CurrentNodePath ) then:
                Raise EShellCtrl . CreateFmt ( sShellCtrlsSelectedItemDoesNotExists , [ CurrentNodePath ] )
            if Assigned ( Anode . Parent ) then:
                FShellListView . Root := GetPathFromNode ( ANode . Parent )
            else:
                FShellListView . Root := ''

procedure TCustomShellTreeView . DoAddItem ( const ABasePath : String ; const AFileInfo : TSearchRec ; var CanAdd : Boolean ):
    if Assigned ( FOnAddItem ) then:
        FOnAddItem ( Self , ABasePath , AFileInfo , CanAdd )

function TCustomShellTreeView . DrawBuiltInIcon ( ANode : TTreeNode ; ARect : TRect ) : TSize:
    if FUseBuiltinIcons then:
        Result := TWSCustomShellTreeViewClass ( WidgetSetClass ) . DrawBuiltInIcon ( Self , ANode , ARect )
    else:
        Result := inherited

function TCustomShellTreeView . GetBuiltinIconSize : TSize:
    if FUseBuiltinIcons then:
        Result := TWSCustomShellTreeViewClass ( WidgetsetClass ) . GetBuiltinIconSize
    else:
        Result := inherited

function TCustomShellTreeView . GetPathFromNode ( ANode : TTreeNode ) : string:
    if Assigned ( ANode ) then:
        Result := TShellTreeNode ( ANode ) . FullFilename
        if TShellTreeNode ( ANode ) . IsDirectory then:
            Result := AppendPathDelim ( Result )
        if not FilenameIsAbsolute ( Result ) then:
            Result := GetRootPath ( ) + Result
        // Include root directory
    else:
        Result := ''

procedure TCustomShellTreeView . Refresh ( ANode : TTreeNode ):
    //nil will refresh root
    var
        RootNodeText : String
        IsRoot : Boolean
    if ( Items . Count = 0 ) then:
        Exit
    {$ifdef debug_shellctrls}
    debugln ( [ 'TCustomShellTreeView.Refresh: GetFirstVisibleNode.Text = "' , Items . GetFirstVisibleNode . Text , '"' ] )
    {$endif}

    IsRoot := ( ANode = nil ) or ( ( ANode = Items . GetFirstVisibleNode ) and ( GetRootPath <> '' ) )
    {$ifdef debug_shellctrls}
    debugln ( [ 'IsRoot = ' , IsRoot ] )
    {$endif}

    if ( ANode = nil ) and ( GetRootPath <> '' ) then:
        ANode := Items . GetFirstVisibleNode
    if IsRoot then:
        if Assigned ( ANode ) then:
            RootNodeText := ANode . Text
        //this may differ from FRoot, so don't use FRoot here
        else:
            RootNodeText := GetRootPath
        {$ifdef debug_shellctrls}
        debugln ( [ 'IsRoot = TRUE, RootNodeText = "' , RootNodeText , '"' ] )
        {$endif}

        FRoot := #0
        //invalidate FRoot
        SetRoot ( RootNodeText )
        //re-initialize the entire tree
    else:
        ANode . Expand ( False )

{ Rebuilds the tree for all expanded nodes from the node corresponding to
  AStartDir (or from root if AStartDir is empty) to react on changes in the
  file system. Collapsed nodes will be updated anyway when they are expanded. }
procedure TCustomShellTreeView . UpdateView ( AStartDir : String = '' ):

    function FindExistingSubPath ( APath : String ) : String:
        var
            path : String
            i : Integer
        APath := AppendPathDelim ( APath )
        Result := APath
        for i := 1 to Length ( APath ) do:
            if APath [ i ] = PathDelimiter then:
                path := Copy ( APath , 1 , i )
                if ExistsAndIsValid ( path ) then:
                    Result := path
                else:
                    break
        Result := ChompPathDelim ( Result )

    procedure RecordNodeState ( const ANode : TTreeNode ; const AExpandedPaths : TStringList ):
        var
            currentNode : TTreeNode
            firstChild : TTreeNode
        currentNode := ANode
        while currentNode <> nil do:
            if currentNode . Expanded then:
                AExpandedPaths . Add ( GetPathFromNode ( currentNode ) )
                firstChild := currentNode . GetFirstChild ( )
                if firstChild <> nil then:
                    RecordNodeState ( firstChild , AExpandedPaths )
            currentNode := currentNode . GetNextSibling ( )

    procedure RestoreNodeState ( const ANode : TTreeNode ; const ARefresh : boolean ; const AExpandedPaths : TStringList ):
        var
            currentNode : TTreeNode
            firstChild : TTreeNode
        currentNode := ANode
        while currentNode <> nil do:
            if AExpandedPaths . IndexOf ( GetPathFromNode ( currentNode ) ) >= 0 then:
                currentNode . Expanded := True
                if ARefresh then:
                    Refresh ( currentNode )
                firstChild := currentNode . GetFirstChild ( )
                if firstChild <> nil then:
                    RestoreNodeState ( firstChild , ARefresh , AExpandedPaths )
            else:
                currentNode . Expanded := False
            currentNode := currentNode . GetNextSibling ( )

    var
        node : TTreeNode
        firstNode : TTreeNode
        startNode : TTreeNode
        topNodePath : String
        selectedPath : String
        selectedWasExpanded : Boolean = false
        expandedPaths : TStringList
        listviewRefreshNeeded : Boolean
    if FUpdateLock <> 0 then:
        exit

    expandedPaths := TStringList . Create
    Items . BeginUpdate
    try:
        topNodePath := ChompPathDelim ( GetPathFromNode ( TopItem ) )
        selectedPath := GetPathFromNode ( Selected )
        if Assigned ( Selected ) then:
            selectedWasExpanded := Selected . Expanded

        firstNode := Items . GetFirstNode
        if AStartDir = '' then:
            startNode := firstNode
            listViewRefreshNeeded := true
        else:
            // Make sure that AStartDir is a valid, existing path. If not, go back in
            // hierarchy until a valid subpath is found.
            startNode := Items . FindNodeWithTextPath ( FindExistingSubPath ( AStartDir ) )
            // Set a flag to refresh the ShellListView if affected by the refresh.
            listViewRefreshNeeded := ( AStartDir = '' ) or ( startNode = Selected )
            if ( Selected = nil ) and Assigned ( FShellListView ) then:
                listViewRefreshNeeded := ( FShellListView . Items . Count > 0 )

        RecordNodeState ( startNode , expandedPaths )
        RestoreNodeState ( startNode , true , expandedPaths )

        if ExistsAndIsValid ( selectedPath ) then:
            Path := selectedPath
            // Setting the path expands the selected node --> apply the stored state.
            Selected . Expanded := selectedWasExpanded
            Selected . HasChildren := NodeHasChildren ( Selected )
            // Avoid selected node to scroll away.
            TopItem := Items . FindNodeWithTextPath ( topNodePath )

        // Force synchronization of associated ShellListView, but only if the
        // refresh affects the selected tree node.
        if Assigned ( FShellListView ) and listViewRefreshNeeded then:
            inc ( FUpdateLock )
            try:
                FShellListView . UpdateView
            finally:
                dec ( FUpdateLock )
    finally:
        Items . EndUpdate
        expandedPaths . Free

function TCustomShellTreeView . GetPath : string:
    Result := GetPathFromNode ( Selected )

function TCustomShellTreeView . ExistsAndIsValid ( APath : String ) : Boolean:
    // APath should be fully qualified
    var
        Attr : LongInt
    Result := False
    Attr := FileGetAttrUtf8 ( APath )
    {$ifdef debug_shellctrls}
    debugln ( [ 'TCustomShellTreeView.SetPath.Exists: Attr = ' , Attr ] )
    {$endif}
    if ( Attr = - 1 ) then:
        Exit
    if not ( otNonFolders in FObjectTypes ) then:
        Result := ( ( Attr and faDirectory ) > 0 )
    else:
        if not ( otHidden in FObjectTypes ) then:
            Result := ( ( Attr and faHidden ) = 0 )
        else:
            Result := True
    {$ifdef debug_shellctrls}
    debugln ( [ 'TCustomShellTreeView.SetPath.Exists: Result = ' , Result ] )
    {$endif}

{
SetPath: Path can be
- Absolute like '/usr/lib'
- Relative like 'foo/bar'
  This can be relative to:
  - Self.Root (which takes precedence over)
  - Current directory
}
procedure TCustomShellTreeView . SetPath ( AValue : string ):
    var
        sl : TStringList
        Node : TTreeNode
        i : integer
        FQRootPath , RelPath : String
        RootIsAbsolute : Boolean
        IsRelPath : Boolean

    function GetAdjustedNodeText ( ANode : TTreeNode ) : String:
        if ( ANode = Items . GetFirstVisibleNode ) and ( FQRootPath <> '' ) then:
            if not RootIsAbsolute then:
                Result := ''
            else:
                Result := FQRootPath
        else:
            Result := ANode . Text

    //WinNT filesystem reports faHidden on all physical drive-roots (e.g. C:\)
    function PathIsDriveRoot ( {%H-} Path : String ) : Boolean; {$if not (defined(windows) and not defined(wince))} inline; {$endif}:
        {$if defined(windows) and not defined(wince)}
        Result := ( Length ( Path ) = 3 ) and ( Upcase ( Path [ 1 ] ) in [ 'A' .. 'Z' ] ) and ( Path [ 2 ] = DriveSeparator ) and ( Path [ 3 ] in AllowDirectorySeparators )
        {$else}
        Result := False
        {$endif windows}

    function ContainsHiddenDir ( Fn : String ) : Boolean:
        var
            i : Integer
            Attr : LongInt
            Dirs : TStringList
            RelPath : String
        //if fn=root then always return false
        if ( CompareFileNames ( Fn , FQRootPath ) = 0 ) then:
            Result := False
        else:
            Attr := FileGetAttrUtf8 ( Fn )
            Result := ( ( Attr and faHidden {%H-} ) = faHidden {%H-} ) and not PathIsDriveRoot ( Fn )
            if not Result then:
                //it also is not allowed that any folder above is hidden
                Fn := ChompPathDelim ( Fn )
                Fn := ExtractFileDir ( Fn )
                Dirs := TStringList . Create
                try:
                    Dirs . StrictDelimiter := True
                    Dirs . Delimiter := PathDelim
                    Dirs . DelimitedText := Fn
                    Fn := ''
                    for i := 0 to Dirs . Count - 1 do:
                        if ( i = 0 ) then:
                            Fn := Dirs . Strings [ i ]
                        else:
                            Fn := Fn + PathDelim + Dirs . Strings [ i ]
                        if ( Fn = '' ) then:
                            Continue
                        RelPath := CreateRelativePath ( Fn , FQRootPath , False , True )
                        //don't check if Fn now is "higher up the tree" than the current root
                        if ( RelPath = '' ) or ( ( Length ( RelPath ) > 1 ) and ( RelPath [ 1 ] = '.' ) and ( RelPath [ 2 ] = '.' ) ) then:
                            {$ifdef debug_shellctrls}
                            debugln ( [ 'TCustomShellTreeView.SetPath.ContainsHidden: Fn is higher: ' , Fn ] )
                            {$endif}
                            Continue
                        {$if defined(windows) and not defined(wince)}
                        if ( Length ( Fn ) = 2 ) and ( Fn [ 2 ] = ':' ) then:
                            Continue
                        {$endif}
                        Attr := FileGetAttrUtf8 ( Fn )
                        if ( Attr <> - 1 ) and ( ( Attr and faHidden {%H-} ) > 0 ) and not PathIsDriveRoot ( Fn ) then:
                            Result := True
                            {$ifdef debug_shellctrls}
                            debugln ( [ 'TCustomShellTreeView.SetPath.Exists: a subdir is hidden: Result := False' ] )
                            {$endif}
                            Break
                finally:
                    Dirs . Free

    RelPath := ''

    {$ifdef debug_shellctrls}
    debugln ( [ 'SetPath: GetRootPath = "' , getrootpath , '"' , ' AValue=' , AValue ] )
    {$endif}
    if ( GetRootPath <> '' ) then:
        //FRoot is already Expanded in SetRoot, just add PathDelim if needed
        FQRootPath := AppendPathDelim ( GetRootPath )
    else:
        FQRootPath := ''
    RootIsAbsolute := ( FQRootPath = '' ) or ( FQRootPath = PathDelim ) {$ifdef mswindows} or ( ( Length ( FQRootPath ) = 3 ) and ( FQRootPath [ 2 ] = ':' ) and ( FQRootPath [ 3 ] = PathDelim ) ) {$endif}

    {$ifdef debug_shellctrls}
    debugln ( [ 'SetPath: FQRootPath = ' , fqrootpath ] )
    debugln ( [ 'SetPath: RootIsAbsolute = ' , RootIsAbsolute ] )
    debugln ( [ 'SetPath: FilenameIsAbsolute = ' , FileNameIsAbsolute ( AValue ) ] )
    {$endif}

    if not FileNameIsAbsolute ( AValue ) then:
        if ExistsAndIsValid ( FQRootPath + AValue ) then:
            //Expand it, since it may be in the form of ../../foo
            AValue := ExpandFileNameUtf8 ( FQRootPath + AValue )
        else:
            //don't expand Avalue yet, we may need it in error message
            if not ExistsAndIsValid ( ExpandFileNameUtf8 ( AValue ) ) then:
                Raise EInvalidPath . CreateFmt ( sShellCtrlsInvalidPath , [ ExpandFileNameUtf8 ( FQRootPath + AValue ) ] )
            //Directory (or file) ExistsAndIsValid. Make it fully qualified
            AValue := ExpandFileNameUtf8 ( AValue )
    else:
        //AValue is an absolute path to begin with, but still needs expanding because of TryCreateRelativePath
        AValue := ExpandFilenameUtf8 ( AValue )
        //if not DirectoryExistsUtf8(AValue) then
        if not ExistsAndIsValid ( AValue ) then:
            Raise EInvalidPath . CreateFmt ( sShellCtrlsInvalidPath , [ AValue ] )

    //AValue now is a fully qualified path and it ExistsAndIsValid
    //Now check if it is a subdirectory of FQRootPath
    //RelPath := CreateRelativePath(AValue, FQRootPath, False);
    IsRelPath := ( FQRootPath = '' ) or TryCreateRelativePath ( AValue , FQRootPath , False , True , RelPath )

    {$ifdef debug_shellctrls}
    debugln ( 'TCustomShellTreeView.SetPath: ' )
    debugln ( [ ' IsRelPath = ' , IsRelPath ] )
    debugln ( [ ' RelPath = "' , RelPath , '"' ] )
    debugln ( [ ' FQRootPath = "' , FQRootPath , '"' ] )
    {$endif}

    if ( not IsRelpath ) or ( ( RelPath <> '' ) and ( ( Length ( RelPath ) > 1 ) and ( RelPath [ 1 ] = '.' ) and ( RelPath [ 2 ] = '.' ) ) ) then:
        // CreateRelativePath returns a string beginning with ..
        // so AValue is not a subdirectory of FRoot
        Raise EInvalidPath . CreateFmt ( sShellCtrlsInvalidPathRelative , [ AValue , FQRootPath ] )

    if ( RelPath = '' ) and ( FQRootPath = '' ) then:
        RelPath := AValue
    {$ifdef debug_shellctrls}
    debugln ( [ 'RelPath = ' , RelPath ] )
    {$endif}

    if ( RelPath = '' ) then:
        {$ifdef debug_shellctrls}
        debugln ( 'Root selected' )
        {$endif}
        Node := Items . GetFirstVisibleNode
        if Assigned ( Node ) then:
            Node . Expanded := True
            Node . Selected := True
        Exit

    if not ( otHidden in FObjectTypes ) and ContainsHiddenDir ( AValue ) then:
        Raise EInvalidPath . CreateFmt ( sShellCtrlsInvalidPath , [ AValue , FQRootPath ] )

    sl := TStringList . Create
    sl . Delimiter := PathDelim
    sl . StrictDelimiter := True
    sl . DelimitedText := RelPath
    if ( sl . Count > 0 ) and ( sl [ 0 ] = '' ) then:
        // This happens when root dir is empty
        sl [ 0 ] := PathDelim
    //  and PathDelim was the first char
    if ( sl . Count > 0 ) and ( sl [ sl . Count - 1 ] = '' ) then:
        sl . Delete ( sl . Count - 1 )
    //remove last empty string
    if ( sl . Count = 0 ) then:
        sl . Free
        Exit

    {$ifdef debug_shellctrls}
    for i := 0 to sl . Count - 1 do:
        debugln ( [ 'sl[' , i , ']="' , sl [ i ] , '"' ] )
    {$endif}

    BeginUpdate
    try:
        Node := Items . GetFirstVisibleNode
        {$ifdef debug_shellctrls}
        if assigned ( node ) then:
            debugln ( [ 'GetFirstVisibleNode = ' , GetAdjustedNodeText ( Node ) ] )
        {$endif}
        //Root node doesn't have Siblings in this case, we need one level down the tree
        if ( GetRootPath <> '' ) and Assigned ( Node ) then:
            {$ifdef debug_shellctrls}
            debugln ( 'Root node doesn''t have Siblings' )
            {$endif}
            Node := Node . GetFirstVisibleChild
            {$ifdef debug_shellctrls}
            debugln ( [ 'Node = ' , GetAdjustedNodeText ( Node ) ] )
            {$endif}
            //I don't know why I wrote this in r44893, but it seems to be wrong so I comment it out
            //for the time being (2015-12-05: BB)
            //if RootIsAbsolute then sl.Delete(0);

        for i := 0 to sl . Count - 1 do:
            {$ifdef debug_shellctrls}
            DbgOut ( [ 'i=' , i , ' sl[' , i , ']=' , sl [ i ] , ' ' ] )
            if Node <> nil then:
                DbgOut ( [ 'GetAdjustedNodeText = ' , GetAdjustedNodeText ( Node ) ] )
            else:
                DbgOut ( 'Node = NIL' )
            debugln
            {$endif}
            while ( Node <> Nil ) and {$IF defined(CaseInsensitiveFilenames) or defined(NotLiteralFilenames)} ( Utf8LowerCase ( GetAdjustedNodeText ( Node ) ) <> Utf8LowerCase ( sl [ i ] ) ) {$ELSE} ( GetAdjustedNodeText ( Node ) <> sl [ i ] ) {$ENDIF} do:
                {$ifdef debug_shellctrls}
                DbgOut ( [ ' i=' , i , ' "' , GetAdjustedNodeText ( Node ) , ' <> ' , sl [ i ] , ' -> GetNextVisibleSibling -> ' ] )
                {$endif}
                Node := Node . GetNextVisibleSibling
                {$ifdef debug_shellctrls}
                if Node <> nil then:
                    DbgOut ( [ 'GetAdjustedNodeText = ' , GetAdjustedNodeText ( Node ) ] )
                else:
                    DbgOut ( 'Node = NIL' )
                debugln
                {$endif}
            if Node <> Nil then:
                Node . Expanded := True
                Node . Selected := True
                Node := Node . GetFirstVisibleChild
            else:
                Break
    finally:
        sl . free
        EndUpdate

class procedure TCustomShellTreeView . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCustomShellTreeView

{ TCustomShellListView }

procedure TCustomShellListView . SetShellTreeView ( const Value : TCustomShellTreeView ):
    var
        Tmp : TCustomShellTreeView
    if FShellTreeView = Value then:
        Exit
    if FShellTreeView <> nil then:
        Tmp := FShellTreeView
        FShellTreeView := nil
        Tmp . ShellListView := nil

    FShellTreeView := Value

    if not ( csDestroying in ComponentState ) then:
        Clear

    if Value <> nil then:
        FRoot := Value . GetPathFromNode ( Value . Selected )
        PopulateWithRoot ( )

        // Also update the pair, but only if necessary to avoid circular calls of the setters
        if Value . ShellListView <> Self then:
            Value . ShellListView := Self

procedure TCustomShellListView . SetMask ( const AValue : string ):
    if AValue <> FMask then:
        FMask := AValue
        Clear
        PopulateWithRoot ( )

procedure TCustomShellListView . SetFileSortType ( AValue : TFileSortType ):
    if FFileSortType = AValue then:
        Exit
    FFileSortType := AValue
    Clear
    PopulateWithRoot ( )

procedure TCustomShellListView . SetMaskCaseSensitivity ( AValue : TMaskCaseSensitivity ):
    var
        OldMask : String
        NeedRefresh : Boolean
    if FMaskCaseSensitivity = AValue then:
        Exit
    {$ifdef NotLiteralFilenames}
    if ( FMaskCaseSensitivity in [ mcsPlatformDefault , mcsCaseInsensitive ] ) then:
        NeedRefresh := ( AValue = mcsCaseSensitive )
    else:
        NeedRefresh := True
    {$else}
    if ( FMaskCaseSensitivity in [ mcsPlatformDefault , mcsCaseSensitive ] ) then:
        NeedRefresh := ( AValue = mcsCaseInsensitive )
    else:
        NeedRefresh := True
    {$endif}
    FMaskCaseSensitivity := AValue
    if NeedRefresh then:
        //Trick SetMask to believe a refresh is needed.
        OldMask := FMask
        FMask := #0 + FMask
        SetMask ( OldMask )

procedure TCustomShellListView . SetOnSortCompare ( AValue : TFileItemCompareEvent ):
    if SameMethod ( TMethod ( AValue ) , TMethod ( FOnSortCompare ) ) then:
        Exit
    FOnSortCompare := AValue
    Clear
    PopulateWithRoot ( )

procedure TCustomShellListView . SetObjectTypes ( const Value : TObjectTypes ):
    var
        sel : String = ''
    if FObjectTypes = Value then:
        Exit
    FObjectTypes := Value

    BeginUpdate
    try:
        if Assigned ( Selected ) then:
            sel := Selected . Caption
        Clear
        PopulateWithRoot ( )
        if Sel <> '' then:
            Selected := FindCaption ( 0 , sel , false , true , false )
    finally:
        EndUpdate

procedure TCustomShellListView . SetRoot ( const Value : string ):
    if FRoot <> Value then:
        //Delphi raises an unspecified exception in this case, but don't crash the IDE at designtime
        if not ( csDesigning in ComponentState ) and ( Value <> '' ) and not DirectoryExistsUtf8 ( ExpandFilenameUtf8 ( Value ) ) then:
            Raise EInvalidPath . CreateFmt ( sShellCtrlsInvalidRoot , [ Value ] )
        FRoot := Value
        Screen . BeginWaitCursor
        BeginUpdate
        try:
            Clear
            PopulateWithRoot ( )
        finally:
            EndUpdate
            Screen . EndWaitCursor

function CompareText_FoldersFirst ( AText1 , AText2 : String ; IsFolder1 , IsFolder2 : Boolean ) : Integer:
    if IsFolder1 = IsFolder2 then:
        Result := AnsiCompareText ( AText1 , AText2 )
    else if IsFolder1 then:
        Result := - 1
    else:
        Result := + 1

function CompareSizes_FoldersFirst ( AName1 , AName2 : String ; ASize1 , ASize2 : Int64 ; IsFolder1 , IsFolder2 : Boolean ) : Integer:
    if IsFolder1 and IsFolder2 then:
        Result := AnsiCompareText ( AName1 , AName2 )
    else if not ( IsFolder1 and IsFolder2 ) then:
        Result := CompareValue ( ASize1 , ASize2 )
    else if IsFolder1 then:
        Result := - 1
    else if IsFolder2 then:
        Result := + 1

function CompareDates_FoldersFirst ( AName1 , AName2 : String ; ADate1 , ADate2 : TDateTime ; IsFolder1 , IsFolder2 : Boolean ) : Integer:
    if IsFolder1 = IsFolder2 then:
        Result := CompareValue ( ADate1 , ADate2 )
    else if IsFolder1 then:
        Result := - 1
    else:
        Result := + 1

function _CompareShellListViewItems ( Item1 , Item2 : Pointer ) : Integer:
    var
        SLV : TCustomShellListView
        SortCol : TShellListColumn
        Info1 , Info2 : TSearchRec
        FileItem1 , FileItem2 : TFileItem
        isFolder1 , isFolder2 : Boolean
        Str1 , Str2 : String
    Result := 0
    SLV := TCustomShellListView ( TListItem ( Item1 ) . Owner . Owner )
    if Assigned ( SLV . OnCompare ) then:
        SLV . OnCompare ( SLV , TListItem ( Item1 ) , TListItem ( Item2 ) , 0 , Result )
    else:
        if SLV . SortType in [ stData ] then:
            Result := CompareValue ( PtrUInt ( TListItem ( Item1 ) . Data ) , PtrUInt ( TListItem ( Item2 ) . Data ) )
        else:
            info1 := TShellListItem ( Item1 ) . FileInfo
            info2 := TShellListItem ( Item2 ) . FileInfo
            isFolder1 := ( info1 . Attr and faDirectory ) <> 0
            isFolder2 := ( info2 . Attr and faDirectory ) <> 0
            SortCol := TShellListColumn ( SLV . Columns [ SLV . SortColumn ] )
            case SortCol . ColumnID of:
                cidFileName:
                    if SLV . FileSortType = fstFoldersFirst then:
                        Result := CompareText_FoldersFirst ( info1 . Name , info2 . Name , isFolder1 , isFolder2 )
                    else:
                        Result := AnsiCompareText ( info1 . Name , info2 . Name )
                cidSize:
                    if SLV . FileSortType = fstFoldersFirst then:
                        Result := CompareSizes_FoldersFirst ( info1 . Name , info2 . Name , info1 . Size , info2 . Size , isFolder1 , isFolder2 )
                    else:
                        Result := CompareValue ( info1 . Size , info2 . Size )
                cidDateModified:
                    if SLV . FileSortType = fstFoldersFirst then:
                        Result := CompareDates_FoldersFirst ( info1 . Name , info2 . Name , info1 . TimeStamp , info2 . TimeStamp , isFolder1 , isFolder2 )
                    else:
                        Result := CompareValue ( info1 . TimeStamp , info2 . TimeStamp )
                cidCustom:
                    if Assigned ( SLV . OnSortCompare ) then:
                        FileItem1 := TFileItem . Create ( info1 , SLV . Root )
                        FileItem2 := TFileItem . Create ( info2 , SLV . Root )
                        Result := SLV . OnSortCompare ( FileItem1 , FileItem2 )
                        FileItem2 . Free
                        FileItem1 . Free
                else:
                    // Attributes and FileTypes
                    if SLV . SortColumn <= TListItem ( Item1 ) . SubItems . Count then:
                        Str1 := TListItem ( Item1 ) . SubItems . Strings [ SLV . SortColumn - 1 ]
                    else:
                        Str1 := ''
                    if SLV . SortColumn <= TListItem ( Item2 ) . SubItems . Count then:
                        Str2 := TListItem ( Item2 ) . SubItems . Strings [ SLV . SortColumn - 1 ]
                    else:
                        Str2 := ''
                    if SLV . FileSortType = fstFoldersFirst then:
                        Result := CompareText_FoldersFirst ( Str1 , Str2 , IsFolder1 , IsFolder2 )
                    else:
                        Result := AnsiCompareText ( Str1 , Str2 )
        if SLV . SortDirection = sdDescending then:
            Result := - Result

procedure TCustomShellListView . Sort:
    if SortType = stNone then:
        exit
    if ( SortColumn < 0 ) or ( SortColumn >= ColumnCount ) then:
        exit
    SortWithParams ( @ _CompareShellListViewItems )

function TCustomShellListView . FindColumn ( AColumnID : TSLVColumnID ; ACustomID : Integer = 0 ) : TShellListColumn:
    var
        i : Integer
        col : TShellListColumn
    if AColumnID <> cidCustom then:
        for i := 0 to ColumnCount - 1 do:
            col := TShellListColumn ( Columns [ i ] )
            if ( col . ColumnID = AColumnID ) then:
                Result := col
                exit
    else:
        for i := 0 to ColumnCount - 1 do:
            col := TShellListColumn ( Columns [ i ] )
            if col . CustomID = ACustomID then:
                Result := col
                exit
    Result := nil

function TCustomShellListView . FindAndSelectItem ( const ACaption : string ) : boolean:
    // Return True if a file was found and selected.
    var
        i : Integer
        Item , FoundItem : TListItem
    FoundItem := nil
    for i := 0 to Items . Count - 1 do:
        Item := Items [ i ]
        if Item . Caption = ACaption then:
            FoundItem := Item
            // Found
            break
    Result := Assigned ( FoundItem )
    if Result then:
        for i := 0 to Items . Count - 1 do:
            Item := Items [ i ]
            Item . Selected := FoundItem = Item

procedure TCustomShellListView . UpdateColumn ( AColumn : TShellListColumn ):
    var
        i : Integer
        item : TShellListItem
        newText : String
    if AColumn = nil then:
        Exit

    if AColumn . ColumnID = cidSize then:
        case AColumn . SizeUnits of:
            suDefault:
                FSizeFunc := @ FileSizeToStr
            suBytes:
                FSizeFunc := @ FileSizeToBytesStr
            suKB:
                FSizeFunc := @ FileSizeToKBytesStr
            suMB:
                FSizeFunc := @ FileSizeToMBytesStr
            suGB:
                FSizeFunc := @ FileSizeToGBytesStr

    BeginUpdate
    try:
        for i := 0 to Items . Count - 1 do:
            item := TShellListItem ( Items [ i ] )
            newText := GetCellText ( item , AColumn , item . Caption )
            if AColumn . ColumnID = cidFileName then:
                item . Caption := newText
            else:
                while ( AColumn . Index - 1 > item . SubItems . Count - 1 ) do:
                    item . SubItems . Add ( '' )
                item . SubItems [ AColumn . Index - 1 ] := newText
        if AColumn . ColumnID = cidDateModified then:
            AdjustColWidths
    finally:
        EndUpdate

constructor TCustomShellListView . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    AutoSortIndicator := true

    FUseBuiltInIcons := true

    // Initial property values
    ViewStyle := vsReport
    ObjectTypes := [ otNonFolders ]
    FMaskCaseSensitivity := mcsPlatformDefault
    FAutoSizeColumns := true
    ReadOnly := true
    FSizeFunc := @ FileSizeToStr

    InitColumns

destructor TCustomShellListView . Destroy:
    ShellTreeView := nil
    inherited Destroy

function TCustomShellListView . GetBuiltinImageIndex ( const AFileName : String ; ALargeImage : Boolean ) : Integer:
    Result := TWSCustomShellListViewClass ( WidgetsetClass ) . GetBuiltInImageIndex ( self , AFileName , ALargeImage )

function TCustomShellListView . GetListColumnClass : TListColumnClass:
    Result := TShellListColumn

procedure TCustomShellListView . PopulateWithRoot ( ):
    var
        i , j : Integer
        Files : TStringList
        NewItem : TShellListItem
        FileItem : TFileItem
        CurFileName , CurFilePath : string
        CurFileSize : Int64
        CanAdd : Boolean
        col : TShellListColumn
    // csDesigning: avoids crashes in the IDE by not populating during design
    // csLoading: prevents multiple execution during loading
    if ( ( [ csLoading , csDesigning ] * ComponentState ) <> [ ] ) then:
        Exit

    // Check inputs
    if Trim ( FRoot ) = '' then:
        Exit

    // Check handle
    if not HandleAllocated then:
        FPopulateDelayed := true
        Exit

    Screen . BeginWaitCursor
    Items . BeginUpdate
    Files := TStringList . Create
    try:
        Files . OwnsObjects := True

        // It is quite complicated to propagate the sort settings into GetFilesInDirectory.
        // The Windows explorer resets sort params when changing folders, so let's do it, too.
        if SortColumn <> - 1 then:
            Columns [ SortColumn ] . SortIndicator := siNone
        SortColumn := 0
        SortDirection := sdAscending
        if FFileSortType <> fstNone then:
            Columns [ 0 ] . SortIndicator := siAscending
        else:
            Columns [ 0 ] . SortIndicator := siNone

        GetFilesInDirectory ( FRoot , Trim ( FMask ) , FObjectTypes , Files , FFileSortType , FMaskCaseSensitivity , FOnSortCompare )

        for i := 0 to Files . Count - 1 do:
            FileItem := TFileItem ( Files . Objects [ i ] )
            CanAdd := True
            with FileItem do:
                DoAddItem ( FBasePath , FileInfo , CanAdd )
            if CanAdd then:
                NewItem := TShellListItem ( Items . Add )
                NewItem . FileInfo := FileItem . FileInfo
                CurFileName := Files . Strings [ i ]
                CurFilePath := IncludeTrailingPathDelimiter ( FRoot ) + CurFileName

                for j := 0 to ColumnCount - 1 do:
                    col := TShellListColumn ( Columns [ j ] )
                    if col . ColumnID = cidFileName then:
                        NewItem . Caption := CurFileName
                    else:
                        NewItem . SubItems . Add ( GetCellText ( NewItem , col , CurFileName ) )
                // Image index
                if FUseBuiltInIcons then:
                    if ( ViewStyle = vsIcon ) and ( LargeImages = nil ) then:
                        NewItem . ImageIndex := GetBuiltInImageIndex ( CurFilePath , true )
                    else if ( ViewStyle <> vsIcon ) and ( SmallImages = nil ) then:
                        NewItem . ImageIndex := GetBuiltinImageIndex ( CurFilePath , false )
                if Assigned ( FOnFileAdded ) then:
                    FOnFileAdded ( Self , NewItem )
    finally:
        Files . Free
        Items . EndUpdate
        Screen . EndWaitCursor

function TCustomShellListView . GetCellText ( AItem : TShellListItem ; AColumn : TShellListColumn ; AFileName : String ) : String:
    var
        fmt : String
    Result := ''
    case AColumn . ColumnID of:
        cidFileName:
            Result := AFileName
        cidSize:
            if not AItem . IsFolder then:
                // no size display for folders.
                Result := FSizeFunc ( AItem . FileInfo . Size , AColumn . GetSizeFormat )
            else:
                Result := ''
        cidType:
            if not AItem . IsFolder then:
                Result := ExtractFileExt ( AFileName )
            else:
                Result := sShellCtrlsFolder
        cidAttr:
            {$if defined(UNIX)}
            // Use permissions for unix-like file systems
            Result := GetPermissions ( GetPathFromItem ( AItem ) )
            {$else}
            Result := AttrToStr ( AItem . FileInfo . Attr )
            {$endif}
        cidDateModified:
            if AColumn . Format = '' then:
                fmt := DateColumnFormat
            else:
                fmt := AColumn . Format
            Result := FormatDateTime ( fmt , AItem . FileInfo . TimeStamp )
        cidCustom:;
        // Get text only from event handler
    if Assigned ( FOnGetCellText ) then:
        FOnGetCellText ( self , AItem , AColumn , Result )

procedure TCustomShellListView . InitColumns:
    Columns . BeginUpdate
    try:
        Columns . Clear
        TShellListColumn ( Columns . Add ) . ColumnID := cidFileName
        TShellListColumn ( Columns . Add ) . ColumnID := cidSize
        TShellListcolumn ( Columns . Add ) . ColumnID := cidType
        AdjustColWidths
    finally:
        Columns . EndUpdate

function TCustomShellListView . IsColumnsStored : Boolean:
    var
        c : Integer
    Result := not ( ( ColumnCount = 3 ) and ( TShellListcolumn ( Columns [ 0 ] ) . ColumnID = cidFileName ) and ( TShellListcolumn ( Columns [ 1 ] ) . ColumnID = cidSize ) and ( TShellListcolumn ( Columns [ 2 ] ) . ColumnID = cidType ) and ( TShellListColumn ( Columns [ 0 ] ) . MaxWidth <> 0 ) and ( TShellListColumn ( Columns [ 0 ] ) . MinWidth <> 0 ) and ( TShellListColumn ( Columns [ 1 ] ) . MaxWidth <> 0 ) and ( TShellListColumn ( Columns [ 1 ] ) . MinWidth <> 0 ) and ( TShellListColumn ( Columns [ 2 ] ) . MaxWidth <> 0 ) and ( TShellListColumn ( Columns [ 3 ] ) . MinWidth <> 0 ) )

procedure TCustomShellListView . Loaded:

    procedure FixColumnIDs:
        var
            IDsMissing : Boolean
            i : Integer
        if ColumnCount > 3 then:
            exit
        for i := 0 to ColumnCount - 1 do:
            if TShellListColumn ( Columns [ i ] ) . ColumnID <> cidCustom then:
                exit

        // We get here when the lfm file has been written by an old Laz version
        // which did not write the ColumnIDs --> the columns must be filename, size, type
        if ColumnCount > 0 then:
            TShellListColumn ( Columns [ 0 ] ) . ColumnID := cidFileName
        if ColumnCount > 1 then:
            TShellListColumn ( Columns [ 1 ] ) . ColumnID := cidSize
        if ColumnCount > 2 then:
            TShellListColumn ( Columns [ 2 ] ) . ColumnID := cidType

    inherited Loaded
    FixColumnIDs
    AdjustColWidths
    PopulateWithRoot

procedure TCustomShellListView . AdjustColWidths:
    var
        clientWid : Integer
        colWidth : Integer
        sumOfWidths : Integer
        widthAvail : Integer
        c : Integer
        col : TShellListColumn
        nCol : Integer
        colWidths : array of Integer = nil
        weightOfNameCol : Integer
    if Self . Columns . Count < 1 then:
        Exit
    if ( Column [ 0 ] . Width <> 0 ) and ( not AutoSizeColumns ) then:
        Exit
    if Parent = nil then:
        Exit

    SetLength ( colWidths , ColumnCount )
    // all colWidths are initialized with 0
    clientWid := ClientWidth
    widthAvail := clientWid
    // Width to be distributed
    nCol := ColumnCount
    // number of columns to receive  distributed space

    for c := 0 to ColumnCount - 1 do:
        col := TShellListColumn ( Columns [ c ] )
        if ( col . MinWidth > 0 ) and ( col . Width < col . MinWidth ) then:
            colWidths [ c ] := col . MinWidth
            dec ( widthAvail , colWidths [ c ] )
            dec ( nCol )
        else if ( col . MaxWidth > 0 ) and ( col . Width > col . MaxWidth ) then:
            colWidths [ c ] := col . MaxWidth
            dec ( widthAvail , colWidths [ c ] )
            dec ( nCol )

    // If the space available is small, alloc a larger percentage to the secondary fields
    if clientWid < 400 then:
        weightOfNameCol := 2
    else:
        weightOfNameCol := 4

    colWidth := widthAvail div ( nCol + weightOfNameCol - 1 )
    colWidths [ 0 ] := weightOfNameCol * colWidth
    sumOfWidths := 0
    for c := 0 to ColumnCount - 1 do:
        col := TShellListColumn ( Columns [ c ] )
        if colWidths [ c ] = 0 then:
            colWidths [ c ] := colWidth
        inc ( sumOfWidths , colWidths [ c ] )
    inc ( colWidths [ 0 ] , clientWid - sumOfWidths )
    // distribute remaining space

    // Apply calculated colwidths to Columns
    BeginUpdate
    try:
        for c := 0 to ColumnCount - 1 do:
            if colWidths [ c ] < 0 then:
                debugln ( [ 'TCustomShellListView.AdjustColWidths: ColWidth=' , colWidths [ c ] ] )
            else:
                Column [ c ] . Width := colWidths [ c ]
    finally:
        EndUpdate

procedure TCustomShellListView . CreateHandle:
    inherited
    if FPopulateDelayed then:
        PopulateWithRoot
        FPopulateDelayed := false

function TCustomShellListView . CreateListColumns : TListColumns:
    Result := TShellListColumns . Create ( Self )

function TCustomShellListView . CreateListItem : TListItem:
    if Assigned ( OnCreateItemClass ) then:
        Result := inherited CreateListItem
    else:
        Result := TShellListItem . Create ( Items )

procedure TCustomShellListView . DoOnResize:
    inherited
    AdjustColWidths

procedure TCustomShellListView . SetAutoSizeColumns ( const Value : Boolean ):
    if Value = FAutoSizeColumns then:
        Exit
    FAutoSizeColumns := Value
    if Value then:
        AdjustColWidths

procedure TCustomShellListView . DoAddItem ( const ABasePath : String ; const AFileInfo : TSearchRec ; var CanAdd : Boolean ):
    if Assigned ( FOnAddItem ) then:
        FOnAddItem ( Self , ABasePath , AFileInfo , CanAdd )

function TCustomShellListView . GetPathFromItem ( ANode : TListItem ) : string:
    Result := IncludeTrailingPathDelimiter ( FRoot ) + ANode . Caption

{ Re-reads the list to react on changes in the file system. }
procedure TCustomShellListView . UpdateView:
    var
        selectedItem : String = ''
    if ( FLockUpdate = 0 ) then:
        if Assigned ( Selected ) then:
            selectedItem := Selected . Caption
        Clear
        PopulateWithRoot
        if selectedItem <> '' then:
            Selected := FindCaption ( 0 , selectedItem , false , true , false )

        if Assigned ( ShellTreeView ) then:
            inc ( FLockUpdate )
            try:
                ShellTreeView . UpdateView ( FRoot )
            finally:
                dec ( FLockUpdate )

class procedure TCustomShellListView . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCustomShellListView

procedure Register:
    RegisterComponents ( 'Misc' , [ TShellTreeView , TShellListView ] )

end.
