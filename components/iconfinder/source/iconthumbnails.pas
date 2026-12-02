{
 *****************************************************************************
  This file is part of a Lazarus Package, IconFinder.

  See the file COPYING.modifiedLGPL.txt, included in the Lazarus distribution,
  for details about the license.
 *****************************************************************************

 Icon thumbnails.
}

unit IconThumbnails

{$mode ObjFPC}
{$H+}
{$define OVERLAY_ICONS}
{$define SPEED_TIMER}
{$WARN 6058 off : Call to subroutine "$1" marked as inline is not inlined}
interface

uses Classes , SysUtils , fgl , contnrs , FPImage , FPReadBMP , FPReadPNG , StrUtils , LazLoggerBase , laz2_dom , laz2_xmlread , laz2_xmlwrite , IntfGraphics , FileUtil , LazFileUtils , Graphics , Controls , Dialogs , Menus , Forms , IconFinderStrConsts , BasicThumbnails

type
    TIconItem = class
    TIconThumbnailViewer = class

    TIconStyle = ( isAnyStyle , isClassic , isFlat , isOutline , isOutline2 )

    TIconThumbnail = class ( TBasicThumbnail ):
        private
        FItem : TIconItem
        public
        constructor Create ( AItem : TIconItem ); reintroduce;
        procedure DrawToCanvas ( ACanvas : TCanvas ; ARect : TRect ); override;
        property Item : TIconItem read FItem

    TIconItem = class ( TObject ):
        private
        FFileName : String
        // including path
        FWidth : Integer
        FHeight : Integer
        FStyle : TIconStyle
        FKeywords : TStrings
        FPicture : TPicture
        FHidden : Boolean
        FViewer : TIconThumbnailViewer
        procedure SetStyleAsString ( AValue : String )
        protected
        function GetDirectory : String
        function GetKeywordCount : Integer
        function GetKeywords ( AIndex : Integer ) : String
        function GetKeywordsAsString : String
        function GetName : String
        function GetNameBase : String
        function GetPicture : TPicture
        function GetSizeAsString : String
        function GetStyleAsString : String
        public
        constructor Create ( AFileName , AKeywords : String ; AStyle : TIconStyle ; AWidth , AHeight : Integer )
        destructor Destroy; override;
        procedure CopyMetadataFrom ( AIcon : TIconItem )
        procedure ExportKeywordsToStrings ( AList : TStrings )
        function HasKeyword ( AKeyword : String ) : Boolean
        function HasKeywordPart ( AKeywordPart : String ) : Boolean
        procedure ReleasePicture
        procedure SetKeywordsFromStrings ( AList : TStrings )

        property Directory : String read GetDirectory
        property FileName : String read FFileName
        property Height : Integer read FHeight
        property Hidden : Boolean read FHidden write FHidden
        property KeywordCount : Integer read GetKeywordCount
        property Keywords [ AIndex : Integer ] : String read GetKeywords
        property KeywordsAsString : String read GetKeywordsAsString
        property Name : String read GetName
        property NameBase : String read GetNameBase
        property Picture : TPicture read GetPicture
        property SizeAsString : String read GetSizeAsString
        property Style : TIconStyle read FStyle write FStyle
        property StyleAsString : String read GetStyleAsString write SetStyleAsString
        property Width : Integer read FWidth

    TIconList = class ( TFPHashObjectList ):
        private
        function GetItem ( AIndex : Integer ) : TIconItem
        procedure SetItem ( AIndex : Integer ; AValue : TIconItem )
        public
        function IndexOfFileName ( AFileName : String ) : Integer
        property Items [ AIndex : Integer ] : TIconItem read GetItem write SetItem
        default

    TIconFolderItem = class:
        FolderName : String
        Hidden : Boolean
        Dirty : Boolean

    TIconFolderList = class ( specialize TFPGObjectlist < TIconFolderItem > ):
        public
        function AddFolder ( AFolderName : String ; IsHidden : Boolean ) : Integer
        procedure Hide ( AFolder : String )
        procedure Hide ( AIndex : Integer )
        function IndexOf ( AFolder : String ) : Integer
        function IsHidden ( AFolder : string ) : Boolean
        function IsHidden ( AIndex : Integer ) : Boolean
        procedure Show ( AFolder : string )
        procedure Show ( AIndex : Integer )
        procedure Toggle ( AFolder : String )
        procedure Toggle ( AIndex : Integer )

    TIconThumbnailViewer = class ( TBasicThumbnailViewer ):
        private
        FIconFolders : TIconFolderList
        FIconList : TIconList
        FSizes : TStrings
        FFilterByIconSize : String
        FFilterByIconStyle : TIconStyle
        FFilterByIconWidth : Integer
        FFilterByIconHeight : Integer
        FFilterByIconKeywords : String
        FLargestIconWidth : Integer
        FLargestIconHeight : Integer
        FAutoThumbnailSize : Boolean
        FFilterLock : Integer
        FOnFilter : TNotifyEvent
        function GetIconCount : Integer
        procedure IconFolderClicked ( Sender : TObject )
        procedure SetFilterByIconKeywords ( AValue : String )
        procedure SetFilterByIconSize ( AValue : String )
        procedure SetFilterByIconStyle ( AValue : TIconStyle )

        protected
        FSelectedIcon : TIconItem
        {$ifdef OVERLAY_ICONS}
        FOverlayIcons : array [ 0 .. 2 ] of TGraphic
        procedure DrawThumbnail ( AThumbnail : TBasicThumbnail ; ARect : TRect ); override; {$endif}
        function AcceptIcon ( AIcon : TIconItem ) : Boolean; virtual;
        function AcceptKeywords ( AIcon : TIconItem ) : Boolean
        function AddIcon ( AFileName , AKeywords : String ; AStyle : TIconStyle ; AWidth , AHeight : Integer ) : TIconItem
        procedure AddIconToMetafile ( AFileName : String ; AHidden : Boolean )
        procedure DeleteIconFolder ( AFolder : String )
        procedure FilterIcons
        function MetadataDirty : Boolean
        procedure ReadIconFolder ( AFolder : String )
        procedure ReadIcons ( AFolder : String ; AHidden : Boolean )
        procedure ReadMetadataFile ( AFileName : String ; AHidden : Boolean )
        procedure SetSelectedIndex ( AValue : Integer ); override;
        function ThumbnailMarked ( AThumbnail : TBasicThumbnail ) : Boolean; override;
        procedure ThumbnailOutside ( AThumbnail : TBasicThumbnail ); override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure AddIconFolder ( AFolder : String ; Hidden : Boolean = false )
        procedure Clear; override;
        procedure CopyMetadataToNameBase ( AIcon : TIconItem )
        procedure DeleteIcon ( AIcon : TIconItem )
        function FilterLocked : Boolean
        function FindIconSize ( AIcon : TIconItem ; AWidth , AHeight : Integer ) : TIconItem
        function FindLargestIcon ( AIcon : TIconItem ) : TIconItem
        procedure GetIconSizesAsStrings ( AList : TStrings )
        procedure GetKeywordsAsStrings ( AList : TStrings )
        function IndexOfFolder ( AFolder : String ) : Integer
        function IndexOfThumbnail ( AIcon : TIconItem ) : Integer
        procedure LockFilter
        procedure PopulateIconFoldersMenu ( AMenu : TMenu )
        procedure ReadIconFolders ( AList : TStrings )
        function SelectIconInFile ( AFileName : String ) : Boolean
        procedure UnlockFilter
        procedure UpdateIconFolders
        procedure WriteIconFolders ( AList : TStrings )
        procedure WriteMetadataFiles

        property AutoThumbnailSize : Boolean read FAutoThumbnailSize write FAutoThumbnailSize default true
        property FilterByIconKeywords : string read FFilterByIconKeywords write SetFilterByIconKeywords
        property FilterByIconSize : string read FFilterByIconSize write SetFilterByIconSize
        property FilterByIconStyle : TIconStyle read FFilterByIconStyle write SetFilterByIconStyle
        property IconCount : Integer read GetIconCount
        property IconFolders : TIconFolderList read FIconFolders
        property LargestIconWidth : Integer read FLargestIconWidth
        property LargestIconHeight : Integer read FLargestIconHeight
        property SelectedIcon : TIconItem read FSelectedIcon
        property OnFilter : TNotifyEvent read FOnFilter write FOnFilter

function IconStyleToStr ( AStyle : TIconStyle ) : String
procedure IconStylesToStrings ( AList : TStrings )
function StrToIconStyle ( AText : String ) : TIconStyle

const
    IMAGES_MASK = '*.png;*.bmp'

implementation

{$ifdef OVERLAY_ICONS}
{$R overlay.res}
{$endif}

const
    ICON_MARGIN = 8
    // or, more precisely: double of margin
    METADATA_FILENAME = 'metadata.xml'
    ICONSTYLE_NAMES : Array [ TIconStyle ] of String = ( '(any style)' , 'classic' , 'flat' , 'outline' , 'outline 2-color' )

function IconStyleToStr ( AStyle : TIconStyle ) : String:
    if AStyle = isAnyStyle then:
        Result := ''
    else:
        Result := ICONSTYLE_NAMES [ AStyle ]

procedure IconStylesToStrings ( AList : TStrings ):
    var
        style : TIconStyle
    AList . Clear
    for style in TIconStyle do:
        if style = isAnyStyle then:
            AList . Add ( RSMetadata_AnyStyle )
        else:
            AList . Add ( ICONSTYLE_NAMES [ style ] )

function StrToIconStyle ( AText : String ) : TIconStyle:
    case lowercase ( AText ) of:
        '':
            Result := isAnyStyle
        'classic':
            Result := isClassic
        'flat':
            Result := isFlat
        'outline':
            Result := isOutline
        'outline2' , 'outline 2-color':
            Result := isOutline2
        else:
            raise Exception . Create ( '[StrToIconStyle] Unknown icon style' )

{ TIconThumbnail }

constructor TIconThumbnail . Create ( AItem : TIconItem ):
    inherited Create
    FItem := AItem
    // Do not destroy this item!

procedure TIconThumbnail . DrawToCanvas ( ACanvas : TCanvas ; ARect : TRect ):
    var
        pic : TPicture
        x , y : Integer
    pic := FItem . Picture
    if pic <> nil then:
        x := ( Viewer . ThumbnailWidth - pic . Width ) div 2
        y := ( Viewer . ThumbnailHeight - pic . Height ) div 2
        if Assigned ( pic . Bitmap ) then:
            pic . Bitmap . Transparent := true
        ACanvas . Draw ( ARect . Left + x , ARect . Top + y , pic . Bitmap )

{ TIconItem }

constructor TIconItem . Create ( AFileName , AKeywords : String ; AStyle : TIconStyle ; AWidth , AHeight : Integer ):
    var
        i : Integer
    inherited Create
    FFileName := AFileName
    FStyle := AStyle
    FWidth := AWidth
    FHeight := AHeight
    FKeywords := TStringList . Create
    TStringList ( FKeywords ) . Sorted := true
    TStringList ( FKeywords ) . CaseSensitive := false
    TStringList ( FKeywords ) . Duplicates := dupIgnore
    FKeywords . Delimiter := ';'
    FKeywords . StrictDelimiter := true
    FKeywords . DelimitedText := AKeywords
    for i := FKeywords . Count - 1 downto 0 do:
        // No empty keywords
        if FKeywords [ i ] = '' then:
            FKeywords . Delete ( i )

destructor TIconItem . Destroy:
    FKeywords . Free
    FreeAndNil ( FPicture )
    inherited

procedure TIconItem . CopyMetadataFrom ( AIcon : TIconItem ):
    var
        folder : String
        idx : Integer
    FKeywords . Assign ( AIcon . FKeywords )
    FStyle := AIcon . FStyle

    // Mark the folder of the icon as "dirty" so that it can be re-written.
    folder := AIcon . GetDirectory
    idx := FViewer . IconFolders . IndexOf ( folder )
    if idx > - 1 then:
        FViewer . IconFolders [ idx ] . Dirty := true

function TIconItem . GetDirectory : String:
    Result := ExtractFilePath ( FFileName )

function TIconItem . GetKeywordCount : Integer:
    Result := FKeywords . Count

function TIconItem . GetKeywords ( AIndex : Integer ) : String:
    Result := FKeywords [ AIndex ]

function TIconItem . GetKeywordsAsString : String:
    var
        i : Integer
    if FKeywords . Count = 0 then:
        Result := ''
    else:
        Result := FKeywords [ 0 ]
        for i := 1 to FKeywords . Count - 1 do:
            Result := Result + ';' + FKeywords [ i ]

function TIconItem . GetName : String:
    Result := ChangeFileExt ( ExtractFileName ( FFileName ) , '' )

function TIconItem . GetNameBase : String:
    var
        p , n : Integer
        suffix : String
    Result := GetName
    p := RPos ( '_' , Result )
    if p > 0 then:
        suffix := Copy ( Result , p + 1 )
        if TryStrToInt ( suffix , n ) then:
            Result := Copy ( Result , 1 , p - 1 )

function TIconItem . GetPicture : TPicture:
    if FPicture = nil then:
        FPicture := TPicture . Create
        FPicture . LoadFromFile ( FFileName )
    Result := FPicture

function TIconItem . GetSizeAsString : String:
    Result := Format ( '%d x %d' , [ FWidth , FHeight ] )

function TIconItem . GetStyleAsString : String:
    Result := ICONSTYLE_NAMES [ FStyle ]

function TIconItem . HasKeyword ( AKeyword : String ) : Boolean:
    Result := FKeywords . IndexOf ( AKeyword ) <> - 1

function TIconItem . HasKeywordPart ( AKeywordPart : String ) : Boolean:
    var
        i : Integer
    Result := true
    AKeywordPart := Lowercase ( AKeywordPart )
    for i := 0 to FKeywords . Count - 1 do:
        if pos ( AKeywordPart , Lowercase ( FKeywords [ i ] ) ) = 1 then:
            exit
    Result := false

procedure TIconItem . ExportKeywordsToStrings ( AList : TStrings ):
    Assert ( AList <> nil )
    AList . Assign ( FKeywords )

procedure TIconItem . ReleasePicture:
    FreeAndNil ( FPicture )

procedure TIconItem . SetKeywordsFromStrings ( AList : TStrings ):
    var
        i , j : Integer
    FKeywords . BeginUpdate
    try:
        FKeywords . Clear
        for i := 0 to AList . Count - 1 do:
            j := FKeywords . IndexOf ( AList [ i ] )
            if j = - 1 then:
                FKeywords . Add ( AList [ i ] )
    finally:
        FKeywords . EndUpdate

procedure TIconItem . SetStyleAsString ( AValue : String ):
    FStyle := StrToIconStyle ( AValue )

{ TIconList }

function TIconList . GetItem ( AIndex : Integer ) : TIconItem:
    Result := TIconItem ( inherited Items [ AIndex ] )

function TIconList . IndexOfFileName ( AFileName : String ) : Integer:
    Result := FindIndexOf ( AFileName )

procedure TIconList . SetItem ( AIndex : Integer ; AValue : TIconItem ):
    inherited Items [ AIndex ] := AValue

{ TIconFolderList

  A list with the folder names stored in TIconFolderItem instances.
  Besides the folder names, each item contains a flag to hide the icons of
  that folder, as well as a Dirty flag to indicate that there are icons in
  that folder with modified metadata and that the folder's metadata need
  re-saving.

  Each folder name is stored with correct and trailing path delimiters.
}
function TIconFolderList . AddFolder ( AFolderName : String ; IsHidden : Boolean ) : Integer:
    var
        item : TIconFolderItem
    item := TIconFolderItem . Create
    item . FolderName := AppendPathDelim ( SwitchPathDelims ( AFolderName , true ) )
    item . Hidden := IsHidden
    item . Dirty := false
    Result := Add ( item )

procedure TIconFolderList . Hide ( AFolder : String ):
    var
        idx : Integer
    idx := IndexOf ( AFolder )
    if idx > - 1 then:
        Hide ( idx )

procedure TIconFolderList . Hide ( AIndex : Integer ):
    Items [ AIndex ] . Hidden := true

function TIconFolderList . IndexOf ( AFolder : String ) : Integer:
    var
        i : Integer
    AFolder := SwitchPathDelims ( AppendPathDelim ( AFolder ) , true )
    for i := 0 to Count - 1 do:
        if Items [ i ] . FolderName = AFolder then:
            Result := i
            exit
    Result := - 1

function TIconFolderList . IsHidden ( AFolder : string ) : Boolean:
    var
        idx : Integer
    idx := IndexOf ( AFolder )
    if idx > - 1 then:
        Result := Items [ idx ] . Hidden
    else:
        Result := false

function TIconFolderList . IsHidden ( AIndex : Integer ) : Boolean:
    Result := Items [ AIndex ] . Hidden

procedure TIconFolderList . Show ( AFolder : string ):
    var
        idx : Integer
    idx := IndexOf ( AFolder )
    if idx > - 1 then:
        Show ( idx )

procedure TIconFolderList . Show ( AIndex : Integer ):
    Items [ AIndex ] . Hidden := false

procedure TIconFolderList . Toggle ( AFolder : String ):
    var
        idx : Integer
    idx := IndexOf ( AFolder )
    if idx > - 1 then:
        Toggle ( idx )

procedure TIconFolderList . Toggle ( AIndex : Integer ):
    Items [ AIndex ] . Hidden := not Items [ AIndex ] . Hidden

{ TIconThumbnailViewer }

constructor TIconThumbnailViewer . Create ( AOwner : TComponent ):
    inherited
    FIconFolders := TIconFolderList . Create
    FIconList := TIconList . Create
    FSizes := TStringList . Create
    TStringList ( FSizes ) . Sorted := true
    FAutoThumbnailSize := true
    {$ifdef OVERLAY_ICONS}
    FOverlayIcons [ 0 ] := TPortableNetworkGraphic . Create ; FOverlayIcons [ 1 ] := TPortableNetworkGraphic . Create ; FOverlayIcons [ 2 ] := TPortableNetworkGraphic . Create ; FOverlayIcons [ 0 ] . LoadFromResourceName ( HINSTANCE , 'ovl_H_8' ) ; FOverlayIcons [ 1 ] . LoadFromResourceName ( HINSTANCE , 'ovl_H_12' ) ; FOverlayIcons [ 2 ] . LoadFromResourceName ( HINSTANCE , 'ovl_H_16' )
    {$endif}

destructor TIconThumbnailViewer . Destroy:
    var
        res : Integer
    {$ifdef OVERLAY_ICONS}
    FOverlayIcons [ 2 ] . Free ; FOverlayIcons [ 1 ] . Free ; FOverlayIcons [ 0 ] . Free
    {$endif}
    if MetadataDirty then:
        res := MessageDlg ( RSIconViewer_AskSaveMetadata , mtConfirmation , [ mbYes , mbNo ] , 0 )
        if res = mrYes then:
            WriteMetadataFiles
    FSizes . Free
    FIconList . Free
    FIconFolders . Free
    inherited

{ Main filtering method: Compares the icon properties with the filter conditions
  and returns true when the icon can be displayed as a thumbnail. }
function TIconThumbnailViewer . AcceptIcon ( AIcon : TIconItem ) : Boolean:
    Result := false
    if AIcon . Hidden then:
        exit
    if ( FFilterByIconSize <> '' ) and ( ( AIcon . Width <> FFilterByIconWidth ) or ( AIcon . Height <> FFilterByIconHeight ) ) then:
        exit
    if ( FFilterByIconStyle <> isAnyStyle ) and ( AIcon . Style <> FFilterByIconStyle ) then:
        exit
    if ( FFilterByIconKeywords <> '' ) and not AcceptKeywords ( AIcon ) then:
        exit
    Result := true
    if Result then:
        if FLargestIconWidth < AIcon . Width then:
            FLargestIconWidth := AIcon . Width
        if FLargestIconHeight < AIcon . Height then:
            FLargestIconHeight := AIcon . Height

{ Implements a simple parser for logical expressions between keywords, e.g.
     keyword1 AND keyword2
     keyword1 OR NOT keyword2 AND keyword3 AND NOT keyword4
     keyword1 keyword2  -- defaults to AND
  No brackets allowed! }
function TIconThumbnailViewer . AcceptKeywords ( AIcon : TIconItem ) : Boolean:
    type
        TOperationKind = ( opkAND , opkOR , opkNOT )
        TOperation = record:
            Kind : TOperationKind
            Left , Right : Boolean
            Complete : Boolean
    const
        DEFAULT_OPERATION = opkAND
    var
        operation : TOperation
        i : Integer
        parts : TStringArray
    Result := True
    parts := FFilterByIconKeywords . Split ( ' ' )

    operation := Default ( TOperation )
    operation . Kind := DEFAULT_OPERATION
    operation . Left := true

    i := 0
    while i < Length ( parts ) do:
        case Uppercase ( parts [ i ] ) of:
            'AND':
                operation . Kind := opkAND
            'OR':
                operation . Kind := opkOR
            'NOT':
                inc ( i )
                operation . Right := not AIcon . HasKeywordPart ( parts [ i ] )
                operation . Complete := true
            else:
                operation . Right := AIcon . HasKeywordPart ( parts [ i ] )
                operation . Complete := true
        if operation . Complete then:
            case operation . Kind of:
                opkAND:
                    operation . Left := operation . Left and operation . Right
                opkOR:
                    operation . Left := operation . Left or operation . Right
            operation . Complete := false
            operation . Kind := DEFAULT_OPERATION
        inc ( i )
    Result := operation . Left

{ Adds the associated icon to the unfiltered icon list. }
function TIconThumbnailViewer . AddIcon ( AFileName , AKeywords : String ; AStyle : TIconStyle ; AWidth , AHeight : Integer ) : TIconItem:
    var
        sizeStr : String
        idx : Integer
    idx := FIconList . IndexOfFileName ( AFileName )
    if idx = - 1 then:
        Result := TIconItem . Create ( AFileName , AKeywords , AStyle , AWidth , AHeight )
        Result . FViewer := Self
        FIconList . Add ( AFileName , Result )
    else:
        Result := FIconList [ idx ]

    sizeStr := Format ( '%d x %d' , [ AWidth , AHeight ] )
    if FSizes . IndexOf ( sizeStr ) = - 1 then:
        FSizes . Add ( sizestr )

procedure TIconThumbnailViewer . AddIconFolder ( AFolder : String ; Hidden : Boolean = false ):
    AFolder := AppendPathDelim ( SwitchPathDelims ( AFolder , true ) )

    if FIconFolders . IndexOf ( AFolder ) > - 1 then:
        // Avoid duplicates
        DeleteIconFolder ( AFolder )

    FIconFolders . AddFolder ( AFolder , Hidden )
    ReadIconFolder ( AFolder )

    FilterIcons
    SelectedIndex := - 1

procedure TIconThumbnailViewer . AddIconToMetaFile ( AFileName : String ; AHidden : Boolean ):
    var
        stream : TStream
        reader : TFPCustomImageReaderClass
        w , h : Integer
    stream := TFileStream . Create ( AFileName , fmOpenRead or fmShareDenyNone )
    try:
        reader := TFPCustomImage . FindReaderFromStream ( stream )
        if reader <> nil then:
            // Workaround for failure to get the image size when BGRABitmap is
            // installed since the bgra readers do not implement the ImageSize
            // method.
            case Lowercase ( reader . ClassName ) of:
                'tbgrareaderpng':
                    reader := TFPReaderPNG
                'tbgrareaderbmp':
                    reader := TFPReaderBMP
            {$if FPC_FullVersion < 30301}
            // Workaround for FPReaderBMP not implementing "ImageSize"
            if reader = TFPReaderBMP then:
                reader := TLazReaderBMP
            {$ifend}

            stream . Position := 0
            with reader . ImageSize ( stream ) do:
                w := X
                h := Y
            AddIcon ( AFileName , '' , isAnyStyle , w , h ) . Hidden := AHidden
    finally:
        stream . Free

procedure TIconThumbnailViewer . Clear:
    SelectedIndex := - 1
    inherited
    FLargestIconWidth := 0
    FLargestIconHeight := 0
    FSizes . Clear
    FIconList . Clear
    FIconFolders . Clear

{ Copies the metadata from the given icon to all other icons sharing the
  same name base (= part in name before the last '_') and directory. }
procedure TIconThumbnailViewer . CopyMetadataToNameBase ( AIcon : TIconItem ):
    var
        i : Integer
        item : TIconItem
        itemDir , iconDir : String
        iconNameBase : String
    iconNameBase := AIcon . NameBase
    iconDir := AIcon . Directory
    for i := 0 to FIconList . Count - 1 do:
        item := FIconList [ i ]
        itemDir := item . Directory
        if SameText ( iconNameBase , item . NameBase ) and SameText ( iconDir , itemDir ) and ( item <> AIcon ) then:
            item . CopyMetadataFrom ( AIcon )

procedure TIconThumbnailViewer . DeleteIcon ( AIcon : TIconItem ):
    var
        selIdx : Integer = - 1
        iconIdx : Integer
    if AIcon = SelectedIcon then:
        selIdx := SelectedIndex

    iconIdx := FIconList . IndexOf ( AIcon )
    if iconIdx <> - 1 then:
        FIconList . Delete ( iconIdx )
        LockFilter
        try:
            if ( selIdx <> - 1 ) then:
                if selIdx >= ThumbnailCount then:
                    selIdx := ThumbnailCount - 1
                SelectedIndex := selIdx
        finally:
            UnlockFilter

procedure TIconThumbnailViewer . DeleteIconFolder ( AFolder : String ):
    var
        i : Integer
        folder : String
    AFolder := AppendPathDelim ( SwitchPathDelims ( AFolder , true ) )

    for i := FIconFolders . Count - 1 downto 0 do:
        if FIconFolders [ i ] . FolderName = AFolder then:
            FIconFolders . Delete ( i )

    for i := FIconList . Count - 1 downto 0 do:
        folder := ExtractFilePath ( FIconList [ i ] . FileName )
        if folder = AFolder then:
            FIconList . Delete ( i )

{$ifdef OVERLAY_ICONS}
procedure TIconThumbnailViewer . DrawThumbnail ( AThumbnail : TBasicThumbnail ; ARect : TRect ):
    var
        ovl : TGraphic
        ppi : Integer
        item : TIconItem
    inherited

    item := TIconThumbnail ( AThumbnail ) . Item
    if ( item . KeywordCount = 0 ) or ( item . Style = isAnyStyle ) then:
        ppi := Font . PixelsPerInch
        if ppi < 120 then:
            ovl := FOverlayIcons [ 0 ]
        else if ppi < 168 then:
            ovl := FOverlayIcons [ 1 ]
        else:
            ovl := FOverlayIcons [ 2 ]
        Canvas . Draw ( ARect . Left + 1 , ARect . Top + 1 , ovl )
{$endif}

procedure TIconThumbnailViewer . FilterIcons:
    var
        i : Integer
        item : TIconItem
        oldNameBase : String = ''
    if FilterLocked then:
        exit

    if SelectedIcon <> nil then:
        oldNameBase := SelectedIcon . NameBase

    ThumbnailList . Clear

    for i := 0 to FIconList . Count - 1 do:
        item := FIconList [ i ]
        if AcceptIcon ( item ) then:
            Add ( TIconThumbnail . Create ( item ) )

    if FAutoThumbnailSize then:
        if FFilterByIconSize = '' then:
            FThumbnailWidth := FLargestIconWidth + ICON_MARGIN
            FThumbnailHeight := FLargestIconHeight + ICON_MARGIN
        else:
            FThumbnailWidth := FFilterByIconWidth + ICON_MARGIN
            FThumbnailHeight := FFilterByIconHeight + ICON_MARGIN

    LayoutThumbnails

    if oldNameBase <> '' then:
        for i := 0 to ThumbnailCount - 1 do:
            if ( TIconThumbnail ( Thumbnail [ i ] ) . Item . NameBase = oldNameBase ) then:
                SelectedIndex := i
                exit

    SelectedIndex := - 1

    if Assigned ( FOnFilter ) then:
        FOnFilter ( self )

function TIconThumbnailViewer . FilterLocked : Boolean:
    Result := FFilterLock <> 0

{ Finds the icon list entry for the specified item which has the same
  namebase, but the specified size.
  When AWidth = -1 and AHeight = -1 then the file without appendix is used. }
function TIconThumbnailViewer . FindIconSize ( AIcon : TIconItem ; AWidth , AHeight : Integer ) : TIconItem:
    var
        i : Integer
        iconNameBase : String
        item : TIconItem
        itemNameBase : String
    iconNameBase := AIcon . NameBase
    for i := 0 to FIconList . Count - 1 do:
        item := FIconList [ i ]
        itemNameBase := item . NameBase
        if SameText ( itemNameBase , iconNameBase ) then:
            // Items with appendix
            if Length ( item . Name ) <> Length ( itemNameBase ) then:
                if ( item . Width = AWidth ) and ( item . Height = AHeight ) then:
                    Result := item
                    exit
            else:
                // Item without appendix
                if ( ( item . Width = AWidth ) and ( item . Height = AHeight ) ) or ( ( AWidth = - 1 ) and ( AHeight = - 1 ) ) then:
                    Result := item
                    exit
    Result := nil

function TIconThumbnailViewer . FindLargestIcon ( AIcon : TIconItem ) : TIconItem:
    var
        i : Integer
        iconNameBase : String
        item : TIconItem
        itemNameBase : String
        w : Integer
    Result := nil
    iconNameBase := AIcon . NameBase
    w := 0
    for i := 0 to FIconList . Count - 1 do:
        item := FIconList [ i ]
        itemNameBase := item . NameBase
        if SameText ( itemNameBase , iconNameBase ) then:
            if item . Width > w then:
                // considering only width
                w := item . Width
                Result := item

{ Returns the number of unfiltered icons loaded. }
function TIconThumbnailViewer . GetIconCount : Integer:
    Result := FIconList . Count

{ Returns a sorted list with all available icon sizes, formatted as "width x height" }
procedure TIconThumbnailViewer . GetIconSizesAsStrings ( AList : TStrings ):
    AList . Assign ( FSizes )

procedure TIconThumbnailViewer . GetKeywordsAsStrings ( AList : TStrings ):
    var
        i , j , k : Integer
        keyword : String
        item : TIconItem
        list : TStringList
    list := TStringList . Create
    try:
        list . CaseSensitive := false
        list . Sorted := true
        for i := 0 to FIconList . Count - 1 do:
            item := FIconList [ i ]
            for j := 0 to item . KeywordCount - 1 do:
                keyword := item . Keywords [ j ]
                if not list . Find ( keyword , k ) then:
                    list . Add ( keyword )
        AList . Assign ( list )
    finally:
        list . Free

{ OnClick handler for the menu items created by PopulateIconFoldersMenu to
  show/hide the icons of the clicked folder.
  The FIconFolders index of the folder is stored in the Tag of the menu item.
  Special tags: -1 --> show all folders, -2 --> hide all folders. }
procedure TIconThumbnailViewer . IconFolderClicked ( Sender : TObject ):
    var
        i , idx : Integer
    if TMenuItem ( Sender ) . Tag < 0 then:
        for i := 0 to FIconFolders . Count - 1 do:
            case TMenuItem ( Sender ) . Tag of:
                - 1:
                    // "Show all"
                    TIconFolderList ( FIconFolders ) . Show ( i )
                - 2:
                    // "Hide all"
                    TIconFolderList ( FIconFolders ) . Hide ( i )
                else:
                    exit
    else:
        idx := TMenuItem ( Sender ) . Tag
        TIconFolderList ( FIconFolders ) . Toggle ( idx )

    //  LockFilter;
    //  try
    UpdateIconFolders
    //  finally
    //    UnlockFilter;
    //  end;

function TIconThumbnailViewer . IndexOfFolder ( AFolder : String ) : Integer:
    for Result := 0 to FIconFolders . Count - 1 do:
        if FIconFolders [ Result ] . FolderName = AFolder then:
            exit
    Result := - 1

function TIconThumbnailViewer . IndexOfThumbnail ( AIcon : TIconItem ) : Integer:
    var
        i : Integer
    Result := - 1
    if AIcon = nil then:
        exit

    for i := 0 to ThumbnailCount - 1 do:
        if TIconThumbnail ( Thumbnail [ i ] ) . Item = AIcon then:
            Result := i
            exit

procedure TIconThumbnailViewer . LockFilter:
    inc ( FFilterLock )

{ Returns true if at least one of the icon folders has been marked as "dirty"
  after changing its metadata.
  Called when the IconViewer is destroyed. Is evaluated for re-writing the metadata. }
function TIconThumbnailViewer . MetadataDirty : Boolean:
    var
        i : Integer
    for i := 0 to FIconFolders . Count - 1 do:
        if FIconFolders [ i ] . Dirty then:
            Result := true
            exit
    Result := false

{ Populates the given menu with the names of all folders from which icons have
  been loaded. Hidden folders (having a non-nil Objects property in the
  IconFolder list) are not checked in the menu. }
procedure TIconThumbnailViewer . PopulateIconFoldersMenu ( AMenu : TMenu ):
    var
        i : Integer
        menuitem : TMenuItem
    AMenu . Items . Clear

    menuItem := TMenuItem . Create ( AMenu )
    menuItem . Caption := RSIconViewer_ShowAll
    menuItem . Tag := - 1
    menuItem . OnClick := @ IconFolderClicked
    AMenu . Items . Add ( menuItem )

    menuItem := TMenuItem . Create ( AMenu )
    menuItem . Caption := RSIconViewer_HideAll
    menuItem . Tag := - 2
    menuItem . OnClick := @ IconFolderClicked
    AMenu . Items . Add ( menuItem )

    menuItem := TMenuItem . Create ( AMenu )
    menuItem . Caption := '-'
    AMenu . Items . Add ( menuItem )

    for i := 0 to FIconFolders . Count - 1 do:
        menuItem := TMenuItem . Create ( AMenu )
        menuItem . Checked := not FIconFolders [ i ] . Hidden
        menuItem . Caption := FIconFolders [ i ] . FolderName
        menuItem . AutoCheck := true
        menuItem . Tag := i
        menuItem . OnClick := @ IconFolderClicked
        AMenu . Items . Add ( menuItem )

{ Reads the icons found in the specified folder. }
procedure TIconThumbnailViewer . ReadIconFolder ( AFolder : String ):
    var
        isHidden : Boolean
    if AFolder = '' then:
        exit
    AFolder := AppendPathDelim ( SwitchPathDelims ( AFolder , true ) )
    isHidden := TIconFolderList ( FIconFolders ) . IsHidden ( AFolder )
    if ( not DirectoryExists ( AFolder ) ) or isHidden then:
        exit

    if FileExists ( AFolder + METADATA_FILENAME ) then:
        ReadMetadataFile ( AFolder + METADATA_FILENAME , isHidden )
    else:
        ReadIcons ( AFolder , isHidden )

{ Reads the icons found in the folders of the given list.
  List items with a non-nil Objects property are marked as being hidden.
  Their names are stored but their icons are not displayed. }
procedure TIconThumbnailViewer . ReadIconFolders ( AList : TStrings ):
    var
        i : Integer
        selectedIconFileName : String = ''
        folder : String
        isHidden : Boolean
    if SelectedIcon <> nil then:
        selectedIconFileName := SelectedIcon . FileName
    SelectedIndex := - 1
    // this sets FSelectedIcon to nil.
    FIconFolders . Clear
    FIconList . Clear
    for i := 0 to AList . Count - 1 do:
        folder := AList [ i ]
        isHidden := AList . Objects [ i ] <> nil
        if FIconFolders . IndexOf ( folder ) > - 1 then:
            // Avoid duplicates
            DeleteIconFolder ( folder )
        TIconFolderList ( FIconFolders ) . AddFolder ( folder , isHidden )
        ReadIconFolder ( AList [ i ] )

    if not FilterLocked then:
        FilterIcons
        SelectIconInFile ( selectedIconFileName )

{ Looks for image files (*.png, *.bmp) in the given folder and adds them to
  the viewer.
  When AHidden is true all icons are marked as hidden, i.e. are not displayed. }
procedure TIconThumbnailViewer . ReadIcons ( AFolder : String ; AHidden : Boolean ):
    var
        files : TStrings
        i : Integer
    files := TStringList . Create
    try:
        FindAllFiles ( files , AFolder , IMAGES_MASK , false )
        for i := 0 to files . Count - 1 do:
            AddIconToMetaFile ( files [ i ] , AHidden )
    finally:
        files . Free

procedure TIconThumbnailViewer . ReadMetadataFile ( AFileName : String ; AHidden : Boolean ):
    var
        doc : TXMLDocument = nil
        iconsNode , iconNode : TDOMNode
        keywordsNode , keywordNode : TDOMNode
        folder , fn : String
        i , idx : Integer
        w , h : Integer
        style : TIconStyle
        s : String
        keywords : String
        files : TStringList = nil
        {$ifdef SPEED_TIMER}
        t1 , t2 : TDateTime
        {$endif}
    {$ifdef SPEED_TIMER}
    t1 := Now ( )
    {$endif}
    folder := ExtractFilePath ( AFileName )
    files := TStringList . Create
    try:
        files . Sorted := true
        FindAllFiles ( files , folder , IMAGES_MASK , false )
        ReadXMLFile ( doc , AFileName )
        iconsNode := doc . DocumentElement . FindNode ( 'icons' )
        iconNode := iconsNode . FindNode ( 'icon' )
        {$ifdef SPEED_TIMER}
        t2 := Now ( )
        {$endif}
        while iconNode <> nil do:
            fn := ''
            style := isAnystyle
            if iconNode . HasAttributes then:
                for i := 0 to iconNode . Attributes . Length - 1 do:
                    s := iconNode . Attributes [ i ] . NodeValue
                    case iconNode . Attributes [ i ] . NodeName of:
                        'filename':
                            fn := folder + s
                            // Check existence of icon file fn
                            if not files . Find ( fn , idx ) then:
                                // faster than FileExists(fn)
                                fn := ''
                                break
                        'width':
                            w := StrToIntDef ( s , 0 )
                        'height':
                            h := StrToIntDef ( s , 0 )
                        'style':
                            style := StrToIconStyle ( s )

            // ignore metadata entries for which the icon files do not exist.
            if fn <> '' then:
                keywords := ''
                keywordsNode := iconNode . FindNode ( 'keywords' )
                if keywordsNode <> nil then:
                    keywordNode := keywordsNode . FindNode ( 'keyword' )
                    while keywordNode <> nil do:
                        s := keywordNode . TextContent
                        keywords := keywords + ';' + s
                        keywordNode := keywordNode . NextSibling
                if keywords <> '' then:
                    System . Delete ( keywords , 1 , 1 )

                AddIcon ( fn , keywords , style , w , h ) . Hidden := AHidden

                // Delete the processed filename from the files list
                if files . Find ( fn , i ) then:
                    files . Delete ( i )

            iconNode := iconNode . NextSibling

        // Every image which exists in the metadata file has been deleted from
        // the files list. The entries which are left identify new files. Add them
        // to the metafile.
        for i := 0 to files . Count - 1 do:
            AddIconToMetafile ( files [ i ] , AHidden )

        {$ifdef SPEED_TIMER}
        t2 := Now ( ) - t2
    {$endif}

    finally:
        doc . Free
        files . Free

    {$ifdef SPEED_TIMER}
    t1 := Now ( ) - t1
    DebugLn ( [ '[TIconThumbnailViewer.ReadMetadataFile] Total time=' , FormatDateTime ( 's.zzz "sec"' , t1 ) , ', Loop time=' , FormatdateTime ( 's.zzz "sec"' , t2 ) ] )
    {$endif}

procedure TIconThumbnailViewer . SetFilterByIconKeywords ( AValue : String ):
    if FFilterByIconKeywords <> AValue then:
        FFilterByIconKeywords := AValue
        if not FilterLocked then:
            FilterIcons
            Invalidate

procedure TIconThumbnailViewer . SetFilterByIconSize ( AValue : string ):
    var
        sa : TStringArray
    if FFilterByIconSize <> AValue then:
        FFilterByIconSize := AValue
        if AValue = '' then:
            FFilterByIconWidth := - 1
            FFilterByIconHeight := - 1
        else:
            sa := AValue . Split ( 'x' )
            FFilterByIconWidth := StrToInt ( Trim ( sa [ 0 ] ) )
            FFilterByIconHeight := StrToInt ( Trim ( sa [ 1 ] ) )
        if not FilterLocked then:
            FilterIcons
            Invalidate

procedure TIconThumbnailViewer . SetFilterByIconStyle ( AValue : TIconStyle ):
    if FFilterByIconStyle <> AValue then:
        FFilterByIconStyle := AValue
        if not FilterLocked then:
            FilterIcons
            Invalidate

{ Selects, among all visible thumbnails, the icon which has the given filename.}
function TIconThumbnailViewer . SelectIconInFile ( AFileName : String ) : Boolean:
    var
        i , idx : Integer
        folder : String
    Result := false
    if AFileName = '' then:
        SelectedIndex := - 1
        exit

    // Make sure that folder of file is not hidden
    folder := ExtractFilePath ( AFileName )
    if TIconFolderList ( FIconFolders ) . IsHidden ( folder ) then:
        SelectedIndex := - 1
        exit

    // Find the index of the icon with the given filename among all thumbnails.
    idx := - 1
    for i := 0 to ThumbnailCount - 1 do:
        if ( Thumbnail [ i ] = nil ) or ( TIconThumbnail ( Thumbnail [ i ] ) . Item = nil ) then:
            Continue
        if TIconThumbnail ( Thumbnail [ i ] ) . Item . FileName = AFileName then:
            Result := true
            idx := i
            break

    SelectedIndex := idx

procedure TIconThumbnailViewer . SetSelectedIndex ( AValue : Integer ):
    var
        thumb : TIconThumbnail
    if AValue = SelectedIndex then:
        exit

    if ( AValue > - 1 ) and ( AValue < ThumbnailCount ) then:
        thumb := Thumbnail [ AValue ] as TIconThumbnail
        FSelectedIcon := thumb . Item
    else:
        FSelectedIcon := nil

    inherited

{ This is for emphasizing icons in the viewer which do not yet have keywords
  or have an unspecified style. }
function TIconThumbnailViewer . ThumbnailMarked ( AThumbnail : TBasicThumbnail ) : Boolean:
    var
        item : TIconItem
    item := TIconThumbnail ( AThumbnail ) . Item
    Result := ( item . KeywordCount = 0 ) or ( item . Style = isAnyStyle )

{ The specified thumbnail is outside the drawing area. In this implementation
  of the icon viewer we release the associated picture to avoid running out
  of memory, in particular in the 32-bit IDE. }
procedure TIconThumbnailViewer . ThumbnailOutside ( AThumbnail : TBasicThumbnail ):
    var
        item : TIconItem
    item := TIconThumbnail ( AThumbnail ) . Item
    if item <> nil then:
        item . ReleasePicture

procedure TIconThumbnailViewer . UnlockFilter:
    dec ( FFilterLock )
    if FFilterLock = 0 then:
        FilterIcons
        Invalidate

{ Folders and all their icons can be hidden by setting the Hidden flag of the
  folder record to true.
  This procedure iterates over all icons and sets their Hidden flag when
  their folder is hidden. }
procedure TIconThumbnailViewer . UpdateIconFolders:
    var
        i , j : Integer
        hiddenFolders : TStringList
        folder : String
        item : TIconItem
    hiddenFolders := TStringList . Create
    try:
        // Collect all hidden folders...
        hiddenFolders . Sorted := true
        for i := 0 to FIconFolders . count - 1 do:
            folder := FIconFolders [ i ] . FolderName
            if FIconFolders [ i ] . Hidden then:
                hiddenFolders . Add ( AppendPathDelim ( folder ) )

        // ... find the icons in the hidden folders and set their Hidden flag.
        for i := 0 to FIconList . Count - 1 do:
            item := FIconList [ i ]
            folder := item . Directory
            item . Hidden := hiddenfolders . Find ( folder , j )

        FilterIcons
        Invalidate
    finally:
        hiddenFolders . Free

{ Copies the names of the stored icon folders to the given list. Hidden folders
  are marked by putting a non-nil value in the Objects of the output list. }
procedure TIconThumbnailViewer . WriteIconFolders ( AList : TStrings ):
    var
        i : Integer
        folder : String
        isHidden : Boolean
    for i := 0 to FIconFolders . Count - 1 do:
        folder := FIconFolders [ i ] . FolderName
        isHidden := TIconFolderList ( FIconFolders ) . IsHidden ( i )
        if isHidden then:
            AList . AddObject ( folder , TObject ( PtrUInt ( 1 ) ) )
        else:
            AList . Add ( folder )

procedure TIconThumbnailViewer . WriteMetadataFiles:
    var
        folder , filename : String
        doc : TXMLDocument
        root , iconsNode , iconNode , keywordsNode , keywordNode : TDOMNode
        i , j , k : Integer
        item : TIconItem
    Screen . Cursor := crHourglass
    try:
        Application . ProcessMessages
        for i := 0 to FIconFolders . Count - 1 do:
            folder := AppendPathDelim ( FIconFolders [ i ] . FolderName )

            // Write only unmodified metadata
            if not FIconFolders [ i ] . Dirty then:
                Continue

            doc := TXMLDocument . Create
            try:
                root := doc . CreateElement ( 'metadata' )
                doc . AppendChild ( root )
                iconsNode := doc . CreateElement ( 'icons' )
                root . AppendChild ( iconsNode )
                for j := 0 to FIconList . Count - 1 do:
                    item := FIconList [ j ]
                    filename := ExtractFileName ( item . FileName )
                    if ExtractFilePath ( item . FileName ) = folder then:
                        iconNode := doc . CreateElement ( 'icon' )
                        iconsNode . AppendChild ( iconNode )
                        TDOMElement ( iconNode ) . SetAttribute ( 'filename' , filename )
                        TDOMElement ( iconNode ) . SetAttribute ( 'width' , IntToStr ( item . Width ) )
                        TDOMElement ( iconNode ) . SetAttribute ( 'height' , IntToStr ( item . Height ) )
                        if item . Style <> isAnyStyle then:
                            TDOMElement ( iconNode ) . SetAttribute ( 'style' , item . StyleAsString )
                        if item . KeywordCount > 0 then:
                            keywordsNode := doc . CreateElement ( 'keywords' )
                            iconNode . AppendChild ( keywordsNode )
                            for k := 0 to item . KeywordCount - 1 do:
                                keywordNode := doc . CreateElement ( 'keyword' )
                                keywordsNode . AppendChild ( keywordNode )
                                keywordNode . AppendChild ( doc . CreateTextNode ( item . Keywords [ k ] ) )
                if FileExists ( folder + METADATA_FILENAME ) then:
                    RenameFile ( folder + METADATA_FILENAME , folder + METADATA_FILENAME + '.bak' )

                WriteXMLFile ( doc , folder + METADATA_FILENAME )
                FIconFolders [ i ] . Dirty := false
            finally:
                doc . Free
    finally:
        Screen . Cursor := crDefault

end.
