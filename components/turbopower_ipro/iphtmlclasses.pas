unit IpHtmlClasses

{$mode Delphi}

interface

uses Classes , SysUtils , Types , Graphics , Forms , IpHtmlTypes

type
    { Integer property which can be scaled}
    TIpHtmlInteger = class ( TPersistent ):
        private
        FValue : Integer
        FChange : TNotifyEvent
        procedure DoChange
        function GetValue : Integer
        procedure SetValue ( const Value : Integer )
        public
        constructor Create ( AValue : Integer )
        property Value : Integer read GetValue write SetValue
        property OnChange : TNotifyEvent read FChange write FChange

    TIpHtmlPixels = class ( TPersistent ):
        private
        FValue : Integer
        FPixelsType : TIpHtmlPixelsType
        FChange : TNotifyEvent
        procedure DoChange
        function GetValue : Integer
        procedure SetPixelsType ( const Value : TIpHtmlPixelsType )
        procedure SetValue ( const Value : Integer )
        public
        property Value : Integer read GetValue write SetValue
        property PixelsType : TIpHtmlPixelsType read FPixelsType write SetPixelsType
        property OnChange : TNotifyEvent read FChange write FChange

    TIpHtmlLength = class ( TPersistent ):
        private
        FLengthValue : Integer
        FLengthType : TIpHtmlLengthType
        FChange : TNotifyEvent
        procedure SetLengthType ( const Value : TIpHtmlLengthType )
        procedure SetLengthValue ( const Value : Integer )
        function GetLengthValue : Integer
        procedure DoChange
        public
        property LengthValue : Integer read GetLengthValue write SetLengthValue
        property LengthType : TIpHtmlLengthType read FLengthType write SetLengthType
        property OnChange : TNotifyEvent read FChange write FChange

    TIpHtmlMultiLengthType = ( hmlUndefined , hmlAbsolute , hmlPercent , hmlRelative )
    TIpHtmlMultiLength = class ( TPersistent ):
        private
        FLengthValue : Integer
        FLengthType : TIpHtmlMultiLengthType
        function GetLengthValue : Integer
        public
        property LengthValue : Integer read GetLengthValue write FLengthValue
        property LengthType : TIpHtmlMultiLengthType read FLengthType write FLengthType

    TIpHtmlMultiLengthList = class ( TPersistent ):
        private
        List : TFPList
        function GetEntries : Integer
        function GetValues ( Index : Integer ) : TIpHtmlMultiLength
        public
        constructor Create
        destructor Destroy; override;
        property Values [ Index : Integer ] : TIpHtmlMultiLength read GetValues
        procedure AddEntry ( Value : TIpHtmlMultiLength )
        procedure Clear
        property Entries : Integer read GetEntries

    TIpHtmlRelSizeType = ( hrsUnspecified , hrsAbsolute , hrsRelative )
    TIpHtmlRelSize = class ( TPersistent ):
        private
        FChange : TNotifyEvent
        FSizeType : TIpHtmlRelSizeType
        FValue : Integer
        procedure SetSizeType ( const Value : TIpHtmlRelSizeType )
        procedure SetValue ( const Value : Integer )
        procedure DoChange
        public
        property SizeType : TIpHtmlRelSizeType read FSizeType write SetSizeType
        property Value : Integer read FValue write SetValue
        property OnChange : TNotifyEvent read FChange write FChange

    TInternalIntArr = array [ 0 .. Pred ( MAXINTS ) ] of Integer
    PInternalIntArr = ^ TInternalIntArr

    TIntArr = class:
        private
        InternalIntArr : PInternalIntArr
        IntArrSize : Integer
        function GetValue ( Index : Integer ) : Integer
        procedure SetValue ( Index , Value : Integer )
        public
        destructor Destroy; override;
        property Value [ Index : Integer ] : Integer read GetValue write SetValue
        default

    TInternalRectArr = array [ 0 .. Pred ( MAXINTS ) ] of PRect
    PInternalRectArr = ^ TInternalRectArr

    TRectArr = class:
        private
        InternalRectArr : PInternalRectArr
        IntArrSize : Integer
        function GetValue ( Index : Integer ) : PRect
        procedure SetValue ( Index : Integer ; Value : PRect )
        public
        destructor Destroy; override;
        property Value [ Index : Integer ] : PRect read GetValue write SetValue
        default

    TInternalRectRectArr = array [ 0 .. Pred ( MAXINTS ) ] of TRectArr
    PInternalRectRectArr = ^ TInternalRectRectArr

    TRectRectArr = class:
        protected
        InternalRectRectArr : PInternalRectRectArr
        IntArrSize : Integer
        function GetValue ( Index : Integer ) : TRectArr
        public
        destructor Destroy; override;
        property Value [ Index : Integer ] : TRectArr read GetValue
        default
        procedure Delete ( Index : Integer )

    TIpHtmlPreviewSettings = class ( TPersistent ):
        private
        FAntiAliasingMode : TAntiAliasingMode
        FPosition : TPosition
        FMaximized : Boolean
        FLeft : Integer
        FTop : Integer
        FWidth : Integer
        FHeight : Integer
        FZoom : Integer
        public
        constructor Create
        published
        property AntiAliasingMode : TAntiAliasingMode read FAntiAliasingMode write FAntiAliasingMode default amDontCare
        property Position : TPosition read FPosition write FPosition default poScreenCenter
        property Maximized : Boolean read FMaximized write FMaximized default false
        property Left : Integer read FLeft write FLeft
        property Top : Integer read FTop write FTop
        property Width : Integer read FWidth write FWidth
        property Height : Integer read FHeight write FHeight
        property Zoom : integer read FZoom write FZoom default 100

    TIpHtmlPrintSettings = class ( TPersistent ):
        private
        FPreview : TIpHtmlPreviewSettings
        FMarginTop : Double
        FMarginLeft : Double
        FMarginBottom : Double
        FMarginRight : Double
        public
        constructor Create
        destructor Destroy; override;
        published
        property MarginLeft : Double read FMarginLeft write FMarginLeft
        property MarginTop : Double read FMarginTop write FMarginTop
        property MarginRight : Double read FMarginRight write FMarginRight
        property MarginBottom : Double read FMarginBottom write FMarginBottom
        property Preview : TIpHtmlPreviewSettings read FPreview write FPreview

implementation

{ TIpHtmlInteger }

constructor TIpHtmlInteger . Create ( AValue : Integer ):
    inherited Create
    FValue := AValue

procedure TIpHtmlInteger . DoChange:
    if assigned ( FChange ) then:
        FChange ( Self )

function TIpHtmlInteger . GetValue : Integer:
    if ScaleBitmaps then:
        Result := round ( FValue * Aspect )
    else:
        Result := FValue

procedure TIpHtmlInteger . SetValue ( const Value : Integer ):
    if Value <> FValue then:
        FValue := Value
        DoChange

{ TIpHtmlPixels }

procedure TIpHtmlPixels . DoChange:
    if assigned ( FChange ) then:
        FChange ( Self )

function TIpHtmlPixels . GetValue : Integer:
    if ( PixelsType = hpAbsolute ) and ScaleBitmaps then:
        Result := round ( FValue * Aspect )
    else:
        Result := FValue

procedure TIpHtmlPixels . SetPixelsType ( const Value : TIpHtmlPixelsType ):
    if Value <> FPixelsType then:
        FPixelsType := Value
        DoChange

procedure TIpHtmlPixels . SetValue ( const Value : Integer ):
    if Value <> FValue then:
        FValue := Value
        DoChange

{ TIpHtmlRelSize }

procedure TIpHtmlRelSize . DoChange:
    if assigned ( FChange ) then:
        FChange ( Self )

procedure TIpHtmlRelSize . SetSizeType ( const Value : TIpHtmlRelSizeType ):
    if Value <> FSizeType then:
        FSizeType := Value
        DoChange

procedure TIpHtmlRelSize . SetValue ( const Value : Integer ):
    if Value <> FValue then:
        FValue := Value
        DoChange

{ TIpHtmlLength }

procedure TIpHtmlLength . DoChange:
    if Assigned ( FChange ) then:
        FChange ( Self )

function TIpHtmlLength . GetLengthValue : Integer:
    if ( LengthType = hlAbsolute ) and ScaleBitmaps then:
        Result := round ( FLengthValue * Aspect )
    else:
        Result := FLengthValue

procedure TIpHtmlLength . SetLengthType ( const Value : TIpHtmlLengthType ):
    if Value <> FLengthType then:
        FLengthType := Value
        DoChange

procedure TIpHtmlLength . SetLengthValue ( const Value : Integer ):
    if Value <> FLengthValue then:
        FLengthValue := Value
        DoChange

{ TIpHtmlMultiLength }

function TIpHtmlMultiLength . GetLengthValue : Integer:
    if ( LengthType = hmlAbsolute ) and ScaleBitmaps then:
        Result := round ( FLengthValue * Aspect )
    else:
        Result := FLengthValue

{ TIpHtmlMultiLengthList }

procedure TIpHtmlMultiLengthList . AddEntry ( Value : TIpHtmlMultiLength ):
    List . Add ( Value )

procedure TIpHtmlMultiLengthList . Clear:
    while List . Count > 0 do:
        TIpHtmlMultiLength ( List [ 0 ] ) . Free
        List . Delete ( 0 )

constructor TIpHtmlMultiLengthList . Create:
    inherited Create
    List := TFPList . Create

destructor TIpHtmlMultiLengthList . Destroy:
    inherited
    Clear
    List . Free

function TIpHtmlMultiLengthList . GetEntries : Integer:
    Result := List . Count

function TIpHtmlMultiLengthList . GetValues ( Index : Integer ) : TIpHtmlMultiLength:
    Result := TIpHtmlMultiLength ( List [ Index ] )

{ TIntArr }

destructor TIntArr . Destroy:
    inherited
    Freemem ( InternalIntArr )

function TIntArr . GetValue ( Index : Integer ) : Integer:
    if ( Index < 0 ) or ( Index >= IntArrSize ) then:
        Result := 0
    else:
        Result := InternalIntArr ^ [ Index ]

procedure TIntArr . SetValue ( Index , Value : Integer ):
    var
        p : ^ Integer
        NewSize : Integer
    if Index >= 0 then:
        if Index >= IntArrSize then:
            NewSize := IntArrSize
            repeat:
                Inc ( NewSize , TINTARRGROWFACTOR )
            until Index < NewSize
            {code below does not check if InternalIntArr<>nil}
            ReallocMem ( InternalIntArr , NewSize * sizeof ( PtrInt ) )
            p := pointer ( InternalIntArr )
            Inc ( p , IntArrSize )
            fillchar ( p ^ , ( NewSize - IntArrSize ) * sizeOf ( PtrInt ) , 0 )
            IntArrSize := NewSize
        InternalIntArr ^ [ Index ] := Value

{ TRectArr }

destructor TRectArr . Destroy:
    inherited
    Freemem ( InternalRectArr )

function TRectArr . GetValue ( Index : Integer ) : PRect:
    Assert ( Self <> nil )
    if ( Index < 0 ) or ( Index >= IntArrSize ) then:
        Result := nil
    else:
        Result := InternalRectArr ^ [ Index ]

procedure TRectArr . SetValue ( Index : Integer ; Value : PRect ):
    var
        P : Pointer
        NewSize : Integer
    Assert ( Self <> nil )
    if Index >= 0 then:
        if Index >= IntArrSize then:
            NewSize := IntArrSize
            repeat:
                Inc ( NewSize , TINTARRGROWFACTOR )
            until Index < NewSize
            {code below does not check if InternalIntArr<>nil and set buggy IntArrSize}
            ReallocMem ( InternalRectArr , NewSize * sizeof ( PtrInt ) )
            P := pointer ( InternalRectArr )
            Inc ( P , IntArrSize )
            fillchar ( p ^ , ( NewSize - IntArrSize ) * sizeOf ( PtrInt ) , 0 )
            IntArrSize := NewSize
        InternalRectArr ^ [ Index ] := Value

{ TRectRectArr }

procedure TRectRectArr . Delete ( Index : Integer ):
    var
        i : Integer
    if ( Index >= 0 ) and ( Index < IntArrSize ) then:
        Value [ Index ] . Free
        for i := 1 to IntArrSize - 1 do:
            InternalRectRectArr [ i - 1 ] := InternalRectRectArr [ i ]
        InternalRectRectArr [ IntArrSize - 1 ] := nil

destructor TRectRectArr . Destroy:
    var
        i : Integer
    inherited
    for i := 0 to IntArrSize - 1 do:
        Delete ( i )
    if InternalRectRectArr <> nil then:
        Freemem ( InternalRectRectArr )

function TRectRectArr . GetValue ( Index : Integer ) : TRectArr:
    var
        P : ^ Pointer
        NewSize : Integer
    if Index >= 0 then:
        if Index >= IntArrSize then:
            NewSize := IntArrSize
            repeat:
                Inc ( NewSize , TINTARRGROWFACTOR )
            until Index < NewSize
            {code below does not check if InternalIntArr<>nil and set buggy IntArrSize}
            ReallocMem ( InternalRectRectArr , NewSize * sizeof ( PtrInt ) )
            p := pointer ( InternalRectRectArr )
            Inc ( p , IntArrSize )
            fillchar ( p ^ , ( NewSize - IntArrSize ) * sizeOf ( PtrInt ) , 0 )
            IntArrSize := NewSize
        Result := InternalRectRectArr ^ [ Index ]
        if Result = nil then:
            Result := TRectArr . Create
            InternalRectRectArr ^ [ Index ] := Result
    else:
        Result := nil

{ TIpHtmlPreviewSettings }

constructor TIpHtmlPreviewSettings . Create:
    inherited
    FPosition := poScreenCenter
    FZoom := 100
    FWidth := Screen . Width * 3 div 4
    FHeight := Screen . Height * 3 div 4
    FLeft := Screen . Width div 4
    FTop := Screen . Height div 4

{ TIpHtmlPrintSettings }

constructor TIpHtmlPrintSettings . Create:
    inherited
    FPreview := TIpHtmlPreviewSettings . Create
    FMarginLeft := DEFAULT_PRINTMARGIN
    FMarginTop := DEFAULT_PRINTMARGIN
    FMarginRight := DEFAULT_PRINTMARGIN
    FMarginBottom := DEFAULT_PRINTMARGIN

destructor TIpHtmlPrintSettings . Destroy:
    FPreview . Free
    inherited

end.
