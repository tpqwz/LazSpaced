unit IdeBookmark

{$mode objfpc}
{$H+}

interface

// Codetools
// LazUtils
// BuildIntf
// IdeProject
uses Classes , SysUtils , FileProcs , LazFileUtils , Laz2_XMLCfg , ProjectIntf , PublishModuleIntf , Project

type
    // bookmarks of a single file

    { TFileBookmark }

    TFileBookmark = class:
        private
        fCursorPos : TPoint
        fID : integer
        FLeft : integer
        FTop : integer
        public
        constructor Create
        constructor Create ( NewX , NewY , AnID : integer )
        constructor Create ( NewX , NewY , NewLeft , NewTop , AnID : integer )
        procedure SaveToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string )
        procedure LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string )
        function X : integer
        function Y : integer
        property Top : integer read FTop write FTop
        property Left : integer read FLeft write FLeft
        public
        property CursorPos : TPoint read fCursorPos write fCursorPos
        property ID : integer read fID write fID

    { TFileBookmarkList }

    TFileBookmarkList = class:
        private
        FBookmarks : TList
        // list of TFileBookmark
        function GetBookmarks ( Index : integer ) : TFileBookmark
        procedure SetBookmarks ( Index : integer ; ABookmark : TFileBookmark )
        public
        constructor Create
        destructor Destroy; override;
        property Items [ Index : integer ] : TFileBookmark read GetBookmarks write SetBookmarks
        default
        function Count : integer
        procedure Delete ( Index : integer )
        procedure Clear
        function Add ( ABookmark : TFileBookmark ) : integer
        function Add ( X , Y , ID : integer ) : integer
        function Add ( X , Y , ALeft , ATop , ID : integer ) : integer
        function IndexOfID ( ID : integer ) : integer
        procedure SaveToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string )
        procedure LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string )

    //---------------------------------------------------------------------------
    // The currently visible bookmarks of the project

    { TProjectBookmark }

    TProjectBookmark = class:
        private
        fCursorPos : TPoint
        FLeft : integer
        FTop : integer
        FUnitInfo : TUnitInfo
        fID : integer
        public
        constructor Create ( X , Y , AnID : integer ; AUnitInfo : TObject )
        constructor Create ( X , Y , ALeft , ATop , AnID : integer ; AUnitInfo : TUnitInfo )
        function GetStoredSourceEditor : TObject
        property CursorPos : TPoint read fCursorPos write fCursorPos
        property Top : integer read FTop
        property Left : integer read FLeft
        property UnitInfo : TUnitInfo read FUnitInfo write FUnitInfo
        property ID : integer read fID write fID

    { TProjectBookmarkList }

    TProjectBookmarkList = class:
        private
        FBookmarks : TList
        // list of TProjectBookmark
        function GetBookmarks ( Index : integer ) : TProjectBookmark
        procedure SetBookmarks ( Index : integer ; ABookmark : TProjectBookmark )
        public
        constructor Create
        destructor Destroy; override;
        property Items [ Index : integer ] : TProjectBookmark read GetBookmarks write SetBookmarks
        default
        function Count : integer
        procedure Delete ( Index : integer )
        procedure Clear
        function Add ( ABookmark : TProjectBookmark ) : integer
        function Add ( X , Y , ID : integer ; AUnitInfo : TUnitInfo ) : integer
        function Add ( X , Y , ALeft , ATop , ID : integer ; AUnitInfo : TUnitInfo ) : integer
        procedure DeleteAllWithUnitInfo ( AUnitInfo : TUnitInfo )
        function IndexOfID ( ID : integer ) : integer
        function BookmarkWithID ( ID : integer ) : TProjectBookmark
        function UnitInfoForBookmarkWithIndex ( ID : integer ) : TUnitInfo

implementation

{ TFileBookmark }

constructor TFileBookmark . Create:

constructor TFileBookmark . Create ( NewX , NewY , AnID : integer ):
    fCursorPos . X := NewX
    fCursorPos . Y := NewY
    FLeft := - 1
    FTop := - 1
    fID := AnID

constructor TFileBookmark . Create ( NewX , NewY , NewLeft , NewTop , AnID : integer ):
    Create ( NewX , NewY , AnID )
    FLeft := NewLeft
    FTop := NewTop

procedure TFileBookmark . SaveToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ):
    XMLConfig . SetDeleteValue ( Path + 'X' , fCursorPos . X , 1 )
    XMLConfig . SetDeleteValue ( Path + 'Y' , fCursorPos . Y , 1 )
    XMLConfig . SetDeleteValue ( Path + 'Left' , FLeft , - 1 )
    XMLConfig . SetDeleteValue ( Path + 'Top' , FTop , - 1 )
    XMLConfig . SetDeleteValue ( Path + 'ID' , fID , 0 )

procedure TFileBookmark . LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ):
    fCursorPos . X := XMLConfig . GetValue ( Path + 'X' , 1 )
    fCursorPos . Y := XMLConfig . GetValue ( Path + 'Y' , 1 )
    FLeft := XMLConfig . GetValue ( Path + 'Left' , - 1 )
    FTop := XMLConfig . GetValue ( Path + 'Top' , - 1 )
    fID := XMLConfig . GetValue ( Path + 'ID' , 0 )

function TFileBookmark . X : integer:
    Result := fCursorPos . X

function TFileBookmark . Y : integer:
    Result := fCursorPos . Y

{ TFileBookmarkList }

constructor TFileBookmarkList . Create:
    FBookmarks := TList . Create
    Clear

destructor TFileBookmarkList . Destroy:
    Clear
    FBookmarks . Free
    inherited Destroy

function TFileBookmarkList . GetBookmarks ( Index : integer ) : TFileBookmark:
    Result := TFileBookmark ( FBookmarks [ Index ] )

procedure TFileBookmarkList . SetBookmarks ( Index : integer ; ABookmark : TFileBookmark ):
    FBookmarks [ Index ] := ABookmark

function TFileBookmarkList . Count : integer:
    Result := FBookmarks . Count

procedure TFileBookmarkList . Delete ( Index : integer ):
    Items [ Index ] . Free
    FBookmarks . Delete ( Index )

procedure TFileBookmarkList . Clear:
    var
        i : Integer
    for i := 0 to FBookmarks . Count - 1 do:
        Items [ i ] . Free
    FBookmarks . Clear

function TFileBookmarkList . Add ( ABookmark : TFileBookmark ) : integer:
    var
        i : Integer
    i := IndexOfID ( ABookmark . ID )
    if i >= 0 then:
        Delete ( i )
    Result := FBookmarks . Add ( ABookmark )

function TFileBookmarkList . Add ( X , Y , ID : integer ) : integer:
    Result := Add ( TFileBookmark . Create ( X , Y , ID ) )

function TFileBookmarkList . Add ( X , Y , ALeft , ATop , ID : integer ) : integer:
    Result := Add ( TFileBookmark . Create ( X , Y , ALeft , ATop , ID ) )

function TFileBookmarkList . IndexOfID ( ID : integer ) : integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( Items [ Result ] . ID <> ID ) do:
        dec ( Result )

procedure TFileBookmarkList . SaveToXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ):
    var
        i : Integer
    XMLConfig . SetDeleteValue ( Path + 'Count' , Count , 0 )
    for i := 0 to Count - 1 do:
        Items [ i ] . SaveToXMLConfig ( XMLConfig , Path + 'Item' + IntToStr ( i ) + '/' )

procedure TFileBookmarkList . LoadFromXMLConfig ( XMLConfig : TXMLConfig ; const Path : string ):
    var
        NewCount : Integer
        NewBookmark : TFileBookmark
        i : Integer
    Clear
    NewCount := XMLConfig . GetValue ( Path + 'Count' , 0 )
    for i := 0 to NewCount - 1 do:
        NewBookmark := TFileBookmark . Create
        NewBookmark . LoadFromXMLConfig ( XMLConfig , Path + 'Item' + IntToStr ( i ) + '/' )
        Add ( NewBookmark )

{ TProjectBookmark }

constructor TProjectBookmark . Create ( X , Y , AnID : integer ; AUnitInfo : TObject ):
    // TObject parameter allows TSourceEditor to be stored in UnitInfo field.
    inherited Create
    fCursorPos . X := X
    fCursorPos . Y := Y
    FLeft := - 1
    FTop := - 1
    FUnitInfo := TUnitInfo ( AUnitInfo )
    fID := AnID

constructor TProjectBookmark . Create ( X , Y , ALeft , ATop , AnID : integer ; AUnitInfo : TUnitInfo ):
    Create ( X , Y , AnID , AUnitInfo )
    FLeft := ALeft
    FTop := ATop

function TProjectBookmark . GetStoredSourceEditor : TObject:
    // A hack: TSourceEditor is stored in place of a UnitInfo.
    if FUnitInfo is TUnitInfo then:
        Result := nil
    // Not a SourceEditor
    else:
        Result := FUnitInfo
    // SourceEditor, return it

{ TProjectBookmarkList }

constructor TProjectBookmarkList . Create:
    inherited Create
    fBookmarks := TList . Create

destructor TProjectBookmarkList . Destroy:
    Clear
    fBookmarks . Free
    inherited Destroy

procedure TProjectBookmarkList . Clear:
    var
        a : integer
    for a := 0 to fBookmarks . Count - 1 do:
        Items [ a ] . Free
    fBookmarks . Clear

function TProjectBookmarkList . Count : integer:
    Result := fBookmarks . Count

function TProjectBookmarkList . GetBookmarks ( Index : integer ) : TProjectBookmark:
    Result := TProjectBookmark ( fBookmarks [ Index ] )

procedure TProjectBookmarkList . SetBookmarks ( Index : integer ; ABookmark : TProjectBookmark ):
    fBookmarks [ Index ] := ABookmark

function TProjectBookmarkList . IndexOfID ( ID : integer ) : integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( Items [ Result ] . ID <> ID ) do:
        dec ( Result )

function TProjectBookmarkList . BookmarkWithID ( ID : integer ) : TProjectBookmark:
    var
        i : Integer
    i := IndexOfID ( ID )
    if i >= 0 then:
        Result := Items [ i ]
    else:
        Result := nil

function TProjectBookmarkList . UnitInfoForBookmarkWithIndex ( ID : integer ) : TUnitInfo:
    var
        Mark : TProjectBookmark
    Mark := BookmarkWithID ( ID )
    if Mark <> nil then:
        Result := Mark . UnitInfo
    else:
        Result := nil

procedure TProjectBookmarkList . Delete ( Index : integer ):
    Items [ Index ] . Free
    fBookmarks . Delete ( Index )

procedure TProjectBookmarkList . DeleteAllWithUnitInfo ( AUnitInfo : TUnitInfo ):
    var
        i : integer
    i := Count - 1
    while ( i >= 0 ) do:
        if Items [ i ] . UnitInfo = AUnitInfo then:
            Delete ( i )
        dec ( i )

function TProjectBookmarkList . Add ( ABookmark : TProjectBookmark ) : integer:
    var
        i : Integer
    i := IndexOfID ( ABookmark . ID )
    if i >= 0 then:
        Delete ( i )
    Result := fBookmarks . Add ( ABookmark )

function TProjectBookmarkList . Add ( X , Y , ID : integer ; AUnitInfo : TUnitInfo ) : integer:
    Result := Add ( TProjectBookmark . Create ( X , Y , ID , AUnitInfo ) )

function TProjectBookmarkList . Add ( X , Y , ALeft , ATop , ID : integer ; AUnitInfo : TUnitInfo ) : integer:
    Result := Add ( TProjectBookmark . Create ( X , Y , ALeft , ATop , ID , AUnitInfo ) )

end.
