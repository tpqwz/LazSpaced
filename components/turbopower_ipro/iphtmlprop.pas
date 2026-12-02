unit IpHtmlProp

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Types , Contnrs , AVL_Tree , Graphics , IpConst , IpUtils , IpHtmlTypes

type
    TIpHtmlElemMargin = record:
        Style : TIpHtmlElemMarginStyle
        Size : single
        // negative values are not yet supported

    PIpHtmlPropAFieldsRec = ^ TIpHtmlPropAFieldsRec
    TIpHtmlPropAFieldsRec = packed record:
        BaseFontSize : Integer
        FontSize : Integer
        FontName : string
        FontStyle : TFontStyles

    PIpHtmlPropBFieldsRec = ^ TIpHtmlPropBFieldsRec
    TIpHtmlPropBFieldsRec = packed record:
        FontBaseline : Integer
        FontColor : TColor
        LinkColor : TColor
        VLinkColor : TColor
        ALinkColor : TColor
        HoverColor : TColor
        HoverBgColor : TColor
        BgColor : TColor
        Alignment : TIpHtmlAlign
        VAlignment : TIpHtmlVAlign3
        Preformatted : Boolean
        NoBreak : Boolean
        ElemMarginTop : TIpHtmlElemMargin
        ElemMarginLeft : TIpHtmlElemMargin
        ElemMarginBottom : TIpHtmlElemMargin
        ElemMarginRight : TIpHtmlElemMargin

    TIpHtmlPropBase = class

    { TObjectAVLTree }

    // This container owns its objects. They are freed at the end.
    TObjectAVLTree = class ( TAVLTree ):
        public
        destructor Destroy; override;
        function Add ( AProp : TIpHtmlPropBase ) : TAVLTreeNode
        function Remove ( AProp : TIpHtmlPropBase ) : Boolean

    { TIpHtmlPropBase }

    TIpHtmlPropBase = class:
        private
        FOwner : TObjectAVLTree
        FUseCount : Integer
        public
        constructor Create ( AOwner : TObjectAVLTree )

    { TIpHtmlPropA }

    {display properties that affect the font size}
    TIpHtmlPropA = class ( TIpHtmlPropBase ):
        private
        FPropRec : TIpHtmlPropAFieldsRec
        FKnownSizeOfSpace : TSize
        FSizeOfSpaceKnown : Boolean
        procedure SetBaseFontSize ( const Value : Integer )
        procedure SetFontName ( const Value : string )
        procedure SetFontSize ( const Value : Integer )
        procedure SetFontStyle ( const Value : TFontStyles )
        public
        KnownSizeOfHyphen : TSize
        tmAscent , tmDescent , tmHeight : Integer
        procedure Assign ( const Source : TIpHtmlPropA )
        procedure DecUse
        procedure IncUse
        procedure SetKnownSizeOfSpace ( const Size : TSize )
        public
        property SizeOfSpaceKnown : Boolean read FSizeOfSpaceKnown
        property KnownSizeOfSpace : TSize read FKnownSizeOfSpace
        property BaseFontSize : Integer read FPropRec . BaseFontSize write SetBaseFontSize
        property FontName : string read FPropRec . FontName write SetFontName
        property FontSize : Integer read FPropRec . FontSize write SetFontSize
        property FontStyle : TFontStyles read FPropRec . FontStyle write SetFontStyle

    { TIpHtmlPropB }

    {display properties that don't affect the font size}
    TIpHtmlPropB = class ( TIpHtmlPropBase ):
        private
        FPropRec : TIpHtmlPropBFieldsRec
        public
        constructor Create ( AOwner : TObjectAVLTree )
        procedure Assign ( const Source : TIpHtmlPropB )
        procedure DecUse
        procedure IncUse
        public
        property FontBaseline : Integer read FPropRec . FontBaseline write FPropRec . FontBaseline
        property FontColor : TColor read FPropRec . FontColor write FPropRec . FontColor
        property Alignment : TIpHtmlAlign read FPropRec . Alignment write FPropRec . Alignment
        property VAlignment : TIpHtmlVAlign3 read FPropRec . VAlignment write FPropRec . VAlignment
        property LinkColor : TColor read FPropRec . LinkColor write FPropRec . LinkColor
        property VLinkColor : TColor read FPropRec . VLinkColor write FPropRec . VLinkColor
        property ALinkColor : TColor read FPropRec . ALinkColor write FPropRec . ALinkColor
        property HoverColor : TColor read FPropRec . HoverColor write FPropRec . HoverColor
        property HoverBgColor : TColor read FPropRec . HoverBgColor write FPropRec . HoverBgColor
        property BgColor : TColor read FPropRec . BgColor write FPropRec . BgColor
        property Preformatted : Boolean read FPropRec . Preformatted write FPropRec . Preformatted
        property NoBreak : Boolean read FPropRec . NoBreak write FPropRec . NoBreak
        property ElemMarginTop : TIpHtmlElemMargin read FPropRec . ElemMarginTop write FPropRec . ElemMarginTop
        property ElemMarginLeft : TIpHtmlElemMargin read FPropRec . ElemMarginLeft write FPropRec . ElemMarginLeft
        property ElemMarginBottom : TIpHtmlElemMargin read FPropRec . ElemMarginBottom write FPropRec . ElemMarginBottom
        property ElemMarginRight : TIpHtmlElemMargin read FPropRec . ElemMarginRight write FPropRec . ElemMarginRight

    { TIpHtmlPropsAList }

    TIpHtmlPropsAList = class ( TObjectAVLTree ):
        private
        FDummyA : TIpHtmlPropA
        public
        constructor Create
        function FindPropARec ( pRec : PIpHtmlPropAFieldsRec ) : TIpHtmlPropA
        procedure ResetCache

    { TIpHtmlPropsBList }

    TIpHtmlPropsBList = class ( TObjectAVLTree ):
        private
        FDummyB : TIpHtmlPropB
        public
        constructor Create
        function FindPropBRec ( pRec : PIpHtmlPropBFieldsRec ) : TIpHtmlPropB

    { TIpHtmlProps }

    {-class for holding the currently active style attributes}
    TIpHtmlProps = class:
        private
        FPropsACache : TIpHtmlPropsAList
        FPropsBCache : TIpHtmlPropsBList
        FPropA : TIpHtmlPropA
        FPropB : TIpHtmlPropB
        FDelayCache : integer
        function GetAlignment : TIpHtmlAlign
        function GetALinkColor : TColor
        function GetBaseFontSize : Integer
        function GetBgColor : TColor
        function GetElemMarginBottom : TIpHtmlElemMargin
        function GetElemMarginLeft : TIpHtmlElemMargin
        function GetElemMarginRight : TIpHtmlElemMargin
        function GetElemMarginTop : TIpHtmlElemMargin
        function GetFontBaseline : Integer
        function GetFontColor : TColor
        function GetFontName : string
        function GetFontSize : Integer
        function GetFontStyle : TFontStyles
        function GetLinkColor : TColor
        function GetPreformatted : Boolean
        function GetVAlignment : TIpHtmlVAlign3
        function GetVLinkColor : TColor
        function GetHoverColor : TColor
        function GetHoverBgColor : TColor
        procedure SetAlignment ( const Value : TIpHtmlAlign )
        procedure SetALinkColor ( const Value : TColor )
        procedure SetBaseFontSize ( const Value : Integer )
        procedure SetBgColor ( const Value : TColor )
        procedure SetElemMarginBottom ( const AValue : TIpHtmlElemMargin )
        procedure SetElemMarginLeft ( const AValue : TIpHtmlElemMargin )
        procedure SetElemMarginRight ( const AValue : TIpHtmlElemMargin )
        procedure SetElemMarginTop ( const AValue : TIpHtmlElemMargin )
        procedure SetFontBaseline ( const Value : Integer )
        procedure SetFontColor ( const Value : TColor )
        procedure SetFontName ( const Value : string )
        procedure SetFontSize ( const Value : Integer )
        procedure SetFontStyle ( const Value : TFontStyles )
        procedure SetLinkColor ( const Value : TColor )
        procedure SetPreformatted ( const Value : Boolean )
        procedure SetVAlignment ( const Value : TIpHtmlVAlign3 )
        procedure SetVLinkColor ( const Value : TColor )
        procedure SetHoverColor ( const Value : TColor )
        procedure SetHoverBgColor ( const Value : TColor )
        function GetNoBreak : Boolean
        procedure SetNoBreak ( const Value : Boolean )
        procedure CopyPropARecTo ( pRec : PIpHtmlPropAFieldsRec )
        procedure CopyPropBRecTo ( pRec : PIpHtmlPropBFieldsRec )
        procedure FindOrCreatePropA ( pRec : PIpHtmlPropAFieldsRec )
        procedure FindOrCreatePropB ( pRec : PIpHtmlPropBFieldsRec )
        procedure SetDelayCache ( b : boolean )
        function getDelayCache : boolean
        protected
        public
        constructor Create ( APropsAList : TIpHtmlPropsAList ; APropsBList : TIpHtmlPropsBList )
        destructor Destroy; override;
        procedure Assign ( Source : TIpHtmlProps )
        procedure CommitCache
        function IsEqualTo ( Compare : TIpHtmlProps ) : Boolean
        function AIsEqualTo ( Compare : TIpHtmlProps ) : Boolean
        function BIsEqualTo ( Compare : TIpHtmlProps ) : Boolean
        property BaseFontSize : Integer read GetBaseFontSize write SetBaseFontSize
        property FontName : string read GetFontName write SetFontName
        property FontSize : Integer read GetFontSize write SetFontSize
        property FontBaseline : Integer read GetFontBaseline write SetFontBaseline
        property FontStyle : TFontStyles read GetFontStyle write SetFontStyle
        property FontColor : TColor read GetFontColor write SetFontColor
        property Alignment : TIpHtmlAlign read GetAlignment write SetAlignment
        property VAlignment : TIpHtmlVAlign3 read GetVAlignment write SetVAlignment
        property LinkColor : TColor read GetLinkColor write SetLinkColor
        property VLinkColor : TColor read GetVLinkColor write SetVLinkColor
        property ALinkColor : TColor read GetALinkColor write SetALinkColor
        property HoverColor : TColor read GetHoverColor write SetHoverColor
        property HoverBgColor : TColor read GetHoverBgColor write SetHoverBgColor
        property BgColor : TColor read GetBgColor write SetBgColor
        property Preformatted : Boolean read GetPreformatted write SetPreformatted
        property NoBreak : Boolean read GetNoBreak write SetNoBreak
        property ElemMarginTop : TIpHtmlElemMargin read GetElemMarginTop write SetElemMarginTop
        property ElemMarginLeft : TIpHtmlElemMargin read GetElemMarginLeft write SetElemMarginLeft
        property ElemMarginBottom : TIpHtmlElemMargin read GetElemMarginBottom write SetElemMarginBottom
        property ElemMarginRight : TIpHtmlElemMargin read GetElemMarginRight write SetElemMarginRight
        public
        property PropA : TIpHtmlPropA read FPropA
        property PropB : TIpHtmlPropB read FPropB
        property DelayCache : Boolean read getDelayCache write setDelayCache

implementation

function AreHtmlMarginsEqual ( Margin1 , Margin2 : TIpHtmlElemMargin ) : boolean:
    Result := ( Margin1 . Style = Margin2 . Style ) and ( Margin1 . Size = Margin2 . Size )

{ TObjectAVLTree }

destructor TObjectAVLTree . Destroy:
    var
        Enumerator : TAVLTreeNodeEnumerator
    Enumerator := GetEnumerator
    while Enumerator . MoveNext do:
        TObject ( Enumerator . Current . Data ) . Free
    Enumerator . Free
    inherited Destroy

function TObjectAVLTree . Add ( AProp : TIpHtmlPropBase ) : TAVLTreeNode:
    AProp . FUseCount := 1
    // Initial count. Will not be disposed so quickly.
    Result := inherited Add ( AProp )

function TObjectAVLTree . Remove ( AProp : TIpHtmlPropBase ) : Boolean:
    Result := inherited Remove ( AProp )
    if Result then:
        AProp . Free

{ TIpHtmlPropBase }

constructor TIpHtmlPropBase . Create ( AOwner : TObjectAVLTree ):
    inherited Create
    FOwner := AOwner

{ TIpHtmlPropA }

procedure TIpHtmlPropA . Assign ( const Source : TIpHtmlPropA ):
    if Source <> nil then:
        Move ( Source . FPropRec , FPropRec , sizeof ( TIpHtmlPropAFieldsRec ) )

procedure TIpHtmlPropA . DecUse:
    if FUseCount > 0 then:
        Dec ( FUseCount )

procedure TIpHtmlPropA . IncUse:
    Inc ( FUseCount )

procedure TIpHtmlPropA . SetBaseFontSize ( const Value : Integer ):
    if Value <> FPropRec . BaseFontSize then:
        FPropRec . BaseFontSize := Value
        FSizeOfSpaceKnown := False

procedure TIpHtmlPropA . SetFontName ( const Value : string ):
    if Value <> FPropRec . FontName then:
        FPropRec . FontName := Value
        FSizeOfSpaceKnown := False

procedure TIpHtmlPropA . SetFontSize ( const Value : Integer ):
    if Value <> FPropRec . FontSize then:
        FPropRec . FontSize := Value
        FSizeOfSpaceKnown := False

procedure TIpHtmlPropA . SetFontStyle ( const Value : TFontStyles ):
    if Value <> FPropRec . FontStyle then:
        FPropRec . FontStyle := Value
        FSizeOfSpaceKnown := False

procedure TIpHtmlPropA . SetKnownSizeOfSpace ( const Size : TSize ):
    FKnownSizeOfSpace := Size
    FSizeOfSpaceKnown := True

{ TIpHtmlPropB }

constructor TIpHtmlPropB . Create ( AOwner : TObjectAVLTree ):
    inherited Create ( AOwner )
    FPropRec . BgColor := clNone
    FPropRec . HoverColor := clNone
    FPropRec . HoverBgColor := clNone

procedure TIpHtmlPropB . Assign ( const Source : TIpHtmlPropB ):
    if Source <> nil then:
        FPropRec := Source . FPropRec

procedure TIpHtmlPropB . DecUse:
    Dec ( FUseCount )
    if FUseCount < 0 then:
        raise EIpHtmlException . Create ( SHtmlInternal )
    else if FUseCount = 0 then:
        if not FOwner . Remove ( Self ) then:
            raise EIpHtmlException . Create ( SHtmlInternal )

procedure TIpHtmlPropB . IncUse:
    Inc ( FUseCount )

{ TIpHtmlPropsAList }

function ComparePropARec ( Prop1 , Prop2 : PIpHtmlPropAFieldsRec ) : integer:
    Result := Prop1 ^ . BaseFontSize - Prop2 ^ . BaseFontSize
    if Result <> 0 then:
        Exit
    Result := Prop1 ^ . FontSize - Prop2 ^ . FontSize
    if Result <> 0 then:
        Exit
    Result := LongWord ( Prop1 ^ . FontStyle ) - LongWord ( Prop2 ^ . FontStyle )
    if Result <> 0 then:
        Exit
    Result := CompareStr ( Prop1 ^ . FontName , Prop2 ^ . FontName )

function ComparePropAFields ( Data1 , Data2 : Pointer ) : integer:
    Result := ComparePropARec ( @ TIpHtmlPropA ( Data1 ) . FPropRec , @ TIpHtmlPropA ( Data2 ) . FPropRec )

function CompareKeyPropA ( Key , Data : Pointer ) : integer:
    Result := ComparePropARec ( PIpHtmlPropAFieldsRec ( Key ) , @ TIpHtmlPropA ( Data ) . FPropRec )

constructor TIpHtmlPropsAList . Create:
    inherited Create ( @ ComparePropAFields )
    FDummyA := TIpHtmlPropA . Create ( Self )
    Add ( FDummyA )

function TIpHtmlPropsAList . FindPropARec ( pRec : PIpHtmlPropAFieldsRec ) : TIpHtmlPropA:
    var
        Node : TAVLTreeNode
    Node := FindKey ( pRec , @ CompareKeyPropA )
    if Assigned ( Node ) then:
        Result := TIpHtmlPropA ( Node . Data )
    else:
        Result := Nil

procedure TIpHtmlPropsAList . ResetCache:
    var
        Enumerator : TAVLTreeNodeEnumerator
        Prop : TIpHtmlPropA
    Enumerator := GetEnumerator
    while Enumerator . MoveNext do:
        Prop := TIpHtmlPropA ( Enumerator . Current . Data )
        Prop . FSizeOfSpaceKnown := False
        Prop . tmHeight := 0
    Enumerator . Free

{ TIpHtmlPropsBList }

function ComparePropBFields ( Data1 , Data2 : Pointer ) : integer:
    Result := CompareByte ( TIpHtmlPropB ( Data1 ) . FPropRec , TIpHtmlPropB ( Data2 ) . FPropRec , SizeOf ( TIpHtmlPropBFieldsRec ) )

function CompareKeyPropB ( Key , Data : Pointer ) : integer:
    Result := CompareByte ( Key ^ , TIpHtmlPropB ( Data ) . FPropRec , SizeOf ( TIpHtmlPropBFieldsRec ) )

constructor TIpHtmlPropsBList . Create:
    inherited Create ( @ ComparePropBFields )
    FDummyB := TIpHtmlPropB . Create ( Self )
    Add ( FDummyB )

function TIpHtmlPropsBList . FindPropBRec ( pRec : PIpHtmlPropBFieldsRec ) : TIpHtmlPropB:
    var
        Node : TAVLTreeNode
    Node := FindKey ( pRec , @ CompareKeyPropB )
    if Assigned ( Node ) then:
        Result := TIpHtmlPropB ( Node . Data )
    else:
        Result := Nil

{ TIpHtmlProps }

constructor TIpHtmlProps . Create ( APropsAList : TIpHtmlPropsAList ; APropsBList : TIpHtmlPropsBList ):
    inherited Create
    FPropsACache := APropsAList
    FPropsBCache := APropsBList
    FPropA := FPropsACache . FDummyA
    FPropA . IncUse
    FPropB := FPropsBCache . FDummyB
    FPropB . IncUse
    //BgColor := clNone;

destructor TIpHtmlProps . Destroy:
    FPropA . DecUse
    FPropB . DecUse
    inherited

procedure TIpHtmlProps . Assign ( Source : TIpHtmlProps ):
    if FPropA <> Source . FPropA then:
        FPropA . DecUse
        FPropA := Source . FPropA
        FPropA . IncUse
    if FPropB <> Source . FPropB then:
        FPropB . DecUse
        FPropB := Source . FPropB
        FPropB . IncUse

function TIpHtmlProps . AIsEqualTo ( Compare : TIpHtmlProps ) : Boolean:
    Result := ( FPropA = Compare . FPropA )

function TIpHtmlProps . BIsEqualTo ( Compare : TIpHtmlProps ) : Boolean:
    Result := ( FPropB = Compare . FPropB )

function TIpHtmlProps . IsEqualTo ( Compare : TIpHtmlProps ) : Boolean:
    Result := ( FPropA = Compare . FPropA ) and ( FPropB = Compare . FPropB )

function TIpHtmlProps . GetAlignment : TIpHtmlAlign:
    Result := FPropB . Alignment

function TIpHtmlProps . GetALinkColor : TColor:
    Result := FPropB . ALinkColor

function TIpHtmlProps . GetBaseFontSize : Integer:
    Result := FPropA . BaseFontSize

function TIpHtmlProps . GetBgColor : TColor:
    Result := FPropB . BgColor

function TIpHtmlProps . GetElemMarginBottom : TIpHtmlElemMargin:
    Result := FPropB . ElemMarginBottom

function TIpHtmlProps . GetElemMarginLeft : TIpHtmlElemMargin:
    Result := FPropB . ElemMarginLeft

function TIpHtmlProps . GetElemMarginRight : TIpHtmlElemMargin:
    Result := FPropB . ElemMarginRight

function TIpHtmlProps . GetElemMarginTop : TIpHtmlElemMargin:
    Result := FPropB . ElemMarginTop

function TIpHtmlProps . GetFontBaseline : Integer:
    Result := FPropB . FontBaseline

function TIpHtmlProps . GetFontColor : TColor:
    Result := FPropB . FontColor

function TIpHtmlProps . GetFontName : string:
    Result := FPropA . FontName

function TIpHtmlProps . GetFontSize : Integer:
    Result := FPropA . FontSize

function TIpHtmlProps . GetFontStyle : TFontStyles:
    Result := FPropA . FontStyle

function TIpHtmlProps . GetLinkColor : TColor:
    Result := FPropB . LinkColor

function TIpHtmlProps . GetNoBreak : Boolean:
    Result := FPropB . NoBreak

function TIpHtmlProps . GetPreformatted : Boolean:
    Result := FPropB . Preformatted

function TIpHtmlProps . GetVAlignment : TIpHtmlVAlign3:
    Result := FPropB . VAlignment

function TIpHtmlProps . GetVLinkColor : TColor:
    Result := FPropB . VLinkColor

function TIpHtmlProps . GetHoverColor : TColor:
    Result := FPropB . HoverColor

function TIpHtmlProps . GetHoverBgColor : TColor:
    Result := FPropB . HoverBgColor

procedure TIpHtmlProps . CommitCache:
    if FDelayCache > 0 then:
        FDelayCache := 1
        SetDelayCache ( false )

function TIpHtmlProps . getDelayCache : boolean:
    result := FDelayCache > 0

procedure TIpHtmlProps . SetDelayCache ( b : boolean ):
    if b then:
        Inc ( FDelayCache )
    else if FDelayCache > 0 then:
        Dec ( FDelayCache )

procedure TIpHtmlProps . CopyPropARecTo ( pRec : PIpHtmlPropAFieldsRec ):
    pRec ^ . BaseFontSize := FPropA . FPropRec . BaseFontSize
    pRec ^ . FontSize := FPropA . FPropRec . FontSize
    pRec ^ . FontStyle := FPropA . FPropRec . FontStyle
    pRec ^ . FontName := FPropA . FPropRec . FontName
    // Cannot use Move() because of a reference counted string.
    //Move(FPropA.FPropRec, pRec^, sizeof(TIpHtmlPropAFieldsRec))

procedure TIpHtmlProps . CopyPropBRecTo ( pRec : PIpHtmlPropBFieldsRec ):
    Move ( FPropB . FPropRec , pRec ^ , sizeof ( TIpHtmlPropBFieldsRec ) )

procedure TIpHtmlProps . FindOrCreatePropA ( pRec : PIpHtmlPropAFieldsRec ):
    var
        NewPropA : TIpHtmlPropA
    NewPropA := FPropsACache . FindPropARec ( pRec )
    if NewPropA = nil then:
        NewPropA := TIpHtmlPropA . Create ( FPropsACache )
        NewPropA . FPropRec . BaseFontSize := pRec ^ . BaseFontSize
        NewPropA . FPropRec . FontSize := pRec ^ . FontSize
        NewPropA . FPropRec . FontStyle := pRec ^ . FontStyle
        NewPropA . FPropRec . FontName := pRec ^ . FontName
        // Reference counted string.
        FPropsACache . Add ( NewPropA )
    NewPropA . IncUse
    FPropA . DecUse
    FPropA := NewPropA

procedure TIpHtmlProps . FindOrCreatePropB ( pRec : PIpHtmlPropBFieldsRec ):
    var
        NewPropB : TIpHtmlPropB
    NewPropB := FPropsBCache . FindPropBRec ( pRec )
    if NewPropB = nil then:
        NewPropB := TIpHtmlPropB . Create ( FPropsBCache )
        Move ( pRec ^ , NewPropB . FPropRec , sizeof ( TIpHtmlPropBFieldsRec ) )
        FPropsBCache . Add ( NewPropB )
    NewPropB . IncUse
    FPropB . DecUse
    FPropB := NewPropB

// For TIpHtmlPropAFieldsRec

procedure TIpHtmlProps . SetBaseFontSize ( const Value : Integer ):
    var
        Rec : TIpHtmlPropAFieldsRec
    if Value <> BaseFontSize then:
        CopyPropARecTo ( @ Rec )
        Rec . BaseFontSize := Value
        FindOrCreatePropA ( @ Rec )

procedure TIpHtmlProps . SetFontName ( const Value : string ):
    var
        Rec : TIpHtmlPropAFieldsRec
    if Value <> FontName then:
        CopyPropARecTo ( @ Rec )
        Rec . FontName := Value
        FindOrCreatePropA ( @ Rec )

procedure TIpHtmlProps . SetFontSize ( const Value : Integer ):
    var
        Rec : TIpHtmlPropAFieldsRec
    if Value <> FontSize then:
        CopyPropARecTo ( @ Rec )
        Rec . FontSize := Value
        FindOrCreatePropA ( @ Rec )

procedure TIpHtmlProps . SetFontStyle ( const Value : TFontStyles ):
    var
        Rec : TIpHtmlPropAFieldsRec
    if Value <> FontStyle then:
        CopyPropARecTo ( @ Rec )
        Rec . FontStyle := Value
        FindOrCreatePropA ( @ Rec )

// For TIpHtmlPropBFieldsRec

procedure TIpHtmlProps . SetAlignment ( const Value : TIpHtmlAlign ):
    var
        Rec : TIpHtmlPropBFieldsRec
    if ( Value <> haDefault ) and ( Value <> Alignment ) then:
        CopyPropBRecTo ( @ Rec )
        Rec . Alignment := Value
        FindOrCreatePropB ( @ Rec )

procedure TIpHtmlProps . SetALinkColor ( const Value : TColor ):
    var
        Rec : TIpHtmlPropBFieldsRec
    if Value <> ALinkColor then:
        CopyPropBRecTo ( @ Rec )
        Rec . ALinkColor := Value
        FindOrCreatePropB ( @ Rec )

procedure TIpHtmlProps . SetBgColor ( const Value : TColor ):
    var
        Rec : TIpHtmlPropBFieldsRec
    if Value <> BgColor then:
        CopyPropBRecTo ( @ Rec )
        Rec . BgColor := Value
        FindOrCreatePropB ( @ Rec )

procedure TIpHtmlProps . SetFontBaseline ( const Value : Integer ):
    var
        Rec : TIpHtmlPropBFieldsRec
    if Value <> FontBaseline then:
        CopyPropBRecTo ( @ Rec )
        Rec . FontBaseline := Value
        FindOrCreatePropB ( @ Rec )

procedure TIpHtmlProps . SetFontColor ( const Value : TColor ):
    var
        Rec : TIpHtmlPropBFieldsRec
    if Value <> FontColor then:
        CopyPropBRecTo ( @ Rec )
        Rec . FontColor := Value
        FindOrCreatePropB ( @ Rec )

procedure TIpHtmlProps . SetLinkColor ( const Value : TColor ):
    var
        Rec : TIpHtmlPropBFieldsRec
    if Value <> LinkColor then:
        CopyPropBRecTo ( @ Rec )
        Rec . LinkColor := Value
        FindOrCreatePropB ( @ Rec )

procedure TIpHtmlProps . SetElemMarginBottom ( const AValue : TIpHtmlElemMargin ):
    var
        Rec : TIpHtmlPropBFieldsRec
    if AreHtmlMarginsEqual ( AValue , ElemMarginBottom ) then:
        exit
    CopyPropBRecTo ( @ Rec )
    Rec . ElemMarginBottom := AValue
    FindOrCreatePropB ( @ Rec )

procedure TIpHtmlProps . SetElemMarginLeft ( const AValue : TIpHtmlElemMargin ):
    var
        Rec : TIpHtmlPropBFieldsRec
    if AreHtmlMarginsEqual ( AValue , ElemMarginLeft ) then:
        exit
    CopyPropBRecTo ( @ Rec )
    Rec . ElemMarginLeft := AValue
    FindOrCreatePropB ( @ Rec )

procedure TIpHtmlProps . SetElemMarginRight ( const AValue : TIpHtmlElemMargin ):
    var
        Rec : TIpHtmlPropBFieldsRec
    if AreHtmlMarginsEqual ( AValue , ElemMarginRight ) then:
        exit
    CopyPropBRecTo ( @ Rec )
    Rec . ElemMarginRight := AValue
    FindOrCreatePropB ( @ Rec )

procedure TIpHtmlProps . SetElemMarginTop ( const AValue : TIpHtmlElemMargin ):
    var
        Rec : TIpHtmlPropBFieldsRec
    if AreHtmlMarginsEqual ( AValue , ElemMarginTop ) then:
        exit
    CopyPropBRecTo ( @ Rec )
    Rec . ElemMarginTop := AValue
    FindOrCreatePropB ( @ Rec )

procedure TIpHtmlProps . SetNoBreak ( const Value : Boolean ):
    var
        Rec : TIpHtmlPropBFieldsRec
    if Value <> NoBreak then:
        CopyPropBRecTo ( @ Rec )
        Rec . NoBreak := Value
        FindOrCreatePropB ( @ Rec )

procedure TIpHtmlProps . SetPreformatted ( const Value : Boolean ):
    var
        Rec : TIpHtmlPropBFieldsRec
    if Value <> Preformatted then:
        CopyPropBRecTo ( @ Rec )
        Rec . Preformatted := Value
        FindOrCreatePropB ( @ Rec )

procedure TIpHtmlProps . SetVAlignment ( const Value : TIpHtmlVAlign3 ):
    var
        Rec : TIpHtmlPropBFieldsRec
    if Value <> VAlignment then:
        CopyPropBRecTo ( @ Rec )
        Rec . VAlignment := Value
        FindOrCreatePropB ( @ Rec )

procedure TIpHtmlProps . SetVLinkColor ( const Value : TColor ):
    var
        Rec : TIpHtmlPropBFieldsRec
    if Value <> VLinkColor then:
        CopyPropBRecTo ( @ Rec )
        Rec . VLinkColor := Value
        FindOrCreatePropB ( @ Rec )

procedure TIpHtmlProps . SetHoverColor ( const Value : TColor ):
    var
        Rec : TIpHtmlPropBFieldsRec
    if Value <> HoverColor then:
        CopyPropBRecTo ( @ Rec )
        Rec . HoverColor := Value
        FindOrCreatePropB ( @ Rec )

procedure TIpHtmlProps . SetHoverBgColor ( const Value : TColor ):
    var
        Rec : TIpHtmlPropBFieldsRec
    if Value <> HoverBgColor then:
        CopyPropBRecTo ( @ Rec )
        Rec . HoverBgColor := Value
        FindOrCreatePropB ( @ Rec )

end.
