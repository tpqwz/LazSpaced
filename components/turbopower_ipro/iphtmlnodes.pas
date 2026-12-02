unit IpHtmlNodes

{ Global defines potentially affecting this unit }
{$I IPDEFINE.INC}

interface

// RTL, FCL
// LCL
// TurboPower_ipro
uses Types , Math , Classes , SysUtils , LazUTF8 , LCLType , LCLIntf , Graphics , GraphUtil , Controls , StdCtrls , ExtCtrls , Buttons , Dialogs , IpConst , IpCSS , IpHtmlTypes , IpHtmlClasses , IpHtmlProp , ipUnicode , IpHtmlUtils , IpMsg , IpHtml

type
    { Descendants of TIpHtmlNode }

    TIpHtmlNodeText = class ( TIpHtmlNode ):
        private
        FEscapedText : string
        FFirstW : Boolean
        function GetAnsiText : string
        procedure SetAnsiText ( const Value : string )
        procedure SetEscapedText ( const Value : string )
        procedure AddAWord ( StartP : PAnsiChar )
        function CutAndAddWord ( StartP , EndP : PAnsiChar ) : PAnsiChar
        procedure DoPreformattedWords ( N : PAnsiChar )
        procedure DoNormalWords ( N : PAnsiChar )
        procedure BuildWordList
        protected
        PropsR : TIpHtmlProps
        {reference}
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        destructor Destroy; override;
        procedure ReportDrawRects ( M : TRectMethod ); override;
        procedure Enqueue; override;
        procedure EnqueueElement ( const Entry : PIpHtmlElement ); override;
        function ElementQueueIsEmpty : Boolean; override;
        procedure SetProps ( const RenderProps : TIpHtmlProps ); override;
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property ANSIText : string read GetAnsiText write SetAnsiText
        property EscapedText : string read FEscapedText write SetEscapedText

    { Descendants of TIpHtmlNodeNv <- TIpHtmlNode }

    TIpHtmlNodeMETA = class ( TIpHtmlNodeNv ):
        private
        FScheme : string
        FContent : string
        FHttpEquiv : string
        FName : string
        public
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Content : string read FContent write FContent
        property HttpEquiv : string read FHttpEquiv write FHttpEquiv
        property Name : string read FName write FName
        property Scheme : string read FScheme write FScheme

    TIpHtmlNodePARAM = class ( TIpHtmlNodeNv ):
        private
        FId : string
        FValueType : TIpHtmlObjectValueType
        FValue : string
        FName : string
        public
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Id : string read FId write FId
        property Name : string read FName write FName
        property Value : string read FValue write FValue
        property ValueType : TIpHtmlObjectValueType read FValueType write FValueType

    TIpHtmlNodeSCRIPT = class ( TIpHtmlNodeNv )

    { Descendants of TIpHtmlNodeCore <-- TIpHtmlNodeMulti <-- TIpHtmlNode }

    TIpHtmlNodeAREA = class ( TIpHtmlNodeCore ):
        private
        FShape : TIpHtmlMapShape
        FTabIndex : Integer
        FTarget : string
        protected
        FNoHRef : Boolean
        FHRef : string
        FCoords : string
        FAlt : string
        FRect : TRect
        FRgn : HRgn
        function GetHint : string; override;
        public
        destructor Destroy; override;
        function PtInRects ( const P : TPoint ) : Boolean
        procedure Reset
        property Rect : TRect read FRect write FRect
        property Rgn : HRgn read FRgn write FRgn

        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Alt : string read FAlt write FAlt
        property Coords : string read FCoords write FCoords
        property HRef : string read FHRef write FHRef
        property NoHRef : Boolean read FNoHRef write FNoHRef
        property Shape : TIpHtmlMapShape read FShape write FShape
        property TabIndex : Integer read FTabIndex write FTabIndex
        property Target : string read FTarget write FTarget

    TIpHtmlNodeCOL = class ( TIpHtmlNodeCore ):
        private
        FAlign : TIpHtmlAlign
        FVAlign : TIpHtmlVAlign3
        FSpan : Integer
        FWidth : TIpHtmlMultiLength
        protected
        function GetAlign : TIpHtmlAlign; override;
        procedure SetAlign ( const Value : TIpHtmlAlign ); override;
        public
        destructor Destroy; override;
        procedure LoadAndApplyCSSProps; override;
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Align
        property Span : Integer read FSpan write FSpan
        property VAlign : TIpHtmlVAlign3 read FVAlign write FVAlign
        property Width : TIpHtmlMultiLength read FWidth write FWidth

    TIpHtmlNodeCOLGROUP = class ( TIpHtmlNodeCore ):
        private
        FAlign : TIpHtmlAlign
        FSpan : Integer
        FVAlign : TIpHtmlVAlign3
        FWidth : TIpHtmlMultiLength
        protected
        function GetAlign : TIpHtmlAlign; override;
        procedure SetAlign ( const Value : TIpHtmlAlign ); override;
        public
        destructor Destroy; override;
        procedure LoadAndApplyCSSProps; override;
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Align
        property Span : Integer read FSpan write FSpan
        property VAlign : TIpHtmlVAlign3 read FVAlign write FVAlign
        property Width : TIpHtmlMultiLength read FWidth write FWidth

    TIpHtmlNodeFIELDSET = class ( TIpHtmlNodeCore )

    TIpHtmlNodeFRAME = class ( TIpHtmlNodeCore ):
        private
        FFrameBorder : Integer
        FLongDesc : string
        FMarginHeight : Integer
        FMarginWidth : Integer
        FName : string
        FNoResize : Boolean
        FScrolling : TIpHtmlFrameScrolling
        FSrc : string
        procedure SetFrameBorder ( const Value : Integer )
        procedure SetMarginHeight ( const Value : Integer )
        procedure SetMarginWidth ( const Value : Integer )
        procedure SetScrolling ( const Value : TIpHtmlFrameScrolling )
        public
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property FrameBorder : Integer read FFrameBorder write SetFrameBorder
        property LongDesc : string read FLongDesc write FLongDesc
        property MarginHeight : Integer read FMarginHeight write SetMarginHeight
        property MarginWidth : Integer read FMarginWidth write SetMarginWidth
        property Name : string read FName write FName
        property NoResize : Boolean read FNoResize write FNoResize
        property Scrolling : TIpHtmlFrameScrolling read FScrolling write SetScrolling
        property Src : string read FSrc write FSrc

    TIpHtmlNodeLEGEND = class ( TIpHtmlNodeCore ):
        private
        FAlign : TIpHtmlVAlignment2
        public
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Align : TIpHtmlVAlignment2 read FAlign write FAlign

    TIpHtmlNodeLINK = class ( TIpHtmlNodeCore ):
        private
        FHRef : string
        FRev : string
        FRel : string
        FType : string
        public
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property HRef : string read FHRef write FHRef
        property Rel : string read FRel write FRel
        property Rev : string read FRev write FRev
        property Type_ : string read FType write FType

    TIpHtmlNodeMAP = class ( TIpHtmlNodeCore ):
        private
        FName : string
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        destructor Destroy; override;
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Name : string read FName write FName

    TIpHtmlNodeNOFRAMES = class ( TIpHtmlNodeCore )

    TIpHtmlNodeOPTGROUP = class ( TIpHtmlNodeCore ):
        private
        FDisabled : Boolean
        FGroupLabel : string
        public
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Disabled : Boolean read FDisabled write FDisabled
        property GroupLabel : string read FGroupLabel write FGroupLabel

    TIpHtmlNodeOPTION = class ( TIpHtmlNodeCore ):
        private
        FDisabled : Boolean
        FOptionLabel : string
        FSelected : Boolean
        FValue : string
        public
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Disabled : Boolean read FDisabled write FDisabled
        property OptionLabel : string read FOptionLabel write FOptionLabel
        property Selected : Boolean read FSelected write FSelected
        property Value : string read FValue write FValue

    TIpHtmlNodeTHeadFootBody = class ( TIpHtmlNodeCore ):
        private
        FAlign : TIpHtmlAlign
        protected
        function GetAlign : TIpHtmlAlign; override;
        procedure SetAlign ( const Value : TIpHtmlAlign ); override;
        public
        procedure LoadAndApplyCSSProps; override;

    TIpHtmlNodeTABLEHEADFOOTBODYClass = class of TIpHtmlNodeTHeadFootBody

    TIpHtmlNodeTR = class ( TIpHtmlNodeCore ):
        private
        FAlign : TIpHtmlAlign
        FVAlign : TIpHtmlVAlign
        FBgColor : TColor
        FTextColor : TColor
        procedure SetBgColor ( const AValue : TColor )
        procedure SetTextColor ( const AValue : TColor )
        protected
        procedure AppendSelection ( var S : String ; var Completed : Boolean ); override;
        function GetAlign : TIpHtmlAlign; override;
        procedure SetAlign ( const Value : TIpHtmlAlign ); override;
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        procedure LoadAndApplyCSSProps; override;
        procedure SetProps ( const RenderProps : TIpHtmlProps ); override;
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Align
        property VAlign : TIpHtmlVAlign read FVAlign write FVAlign
        property BgColor : TColor read FBgColor write SetBgColor
        property TextColor : TColor read FTextColor write SetTextColor

    { Descendants of TIpHtmlNodeHeadFootBody <-- TIpHtmlNodeCore <-- TIpHtmNodeMulti <-- TIpHtmlNode }

    TIpHtmlNodeTBODY = class ( TIpHtmlNodeTHeadFootBody ):
        private
        FVAlign : TIpHtmlVAlign3
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Align
        property VAlign : TIpHtmlVAlign3 read FVAlign write FVAlign

    TIpHtmlNodeTFOOT = class ( TIpHtmlNodeTHeadFootBody ):
        private
        FVAlign : TIpHtmlVAlign3
        public
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property VAlign : TIpHtmlVAlign3 read FVAlign write FVAlign

    TIpHtmlNodeTHEAD = class ( TIpHtmlNodeTHeadFootBody ):
        private
        FVAlign : TIpHtmlVAlign3
        protected
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Align
        property VAlign : TIpHtmlVAlign3 read FVAlign write FVAlign

    { Descendants of TIpHtmlNodeBlock <-- TIpHtmlNodeCore <-- TIpHtmNodeMulti <-- TIpHtmlNode }

    TIpHtmlNodeCAPTION = class ( TIpHtmlNodeBlock ):
        private
        FAlign : TIpHtmlVAlignment2
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Align : TIpHtmlVAlignment2 read FAlign write FAlign

    TIpHtmlNodeTableHeaderOrCell = class ( TIpHtmlNodeBlock ):
        private
        FAlign : TIpHtmlAlign
        FCalcWidthMin : Integer
        FCalcWidthMax : Integer
        FColspan : Integer
        FHeight : TIpHtmlPixels
        FNowrap : Boolean
        FRowspan : Integer
        FWidth : TIpHtmlLength
        FVAlign : TIpHtmlVAlign3
        protected
        procedure AppendSelection ( var S : String ; var Completed : Boolean ); override;
        function GetAlign : TIpHtmlAlign; override;
        procedure SetAlign ( const Value : TIpHtmlAlign ); override;
        public
        FPadRect : TRect
        constructor Create ( ParentNode : TIpHtmlNode )
        destructor Destroy; override;
        procedure Layout ( RenderProps : TIpHtmlProps ; const TargetRect : TRect ); override;
        procedure LoadAndApplyCSSProps; override;
        procedure Render ( RenderProps : TIpHtmlProps ); override;
        procedure CalcMinMaxPropWidth ( RenderProps : TIpHtmlProps ; var Min , Max : Integer ); override;
        procedure DimChanged ( Sender : TObject )
        public
        property PadRect : TRect read FPadRect write FPadRect
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Align
        property BgColor
        property CalcWidthMin : Integer read FCalcWidthMin write FCalcWidthMin
        property CalcWidthMax : Integer read FCalcWidthMax write FCalcWidthMax
        property Colspan : Integer read FColspan write FColspan
        {Integer}
        property Height : TIpHtmlPixels read FHeight write FHeight
        property Nowrap : Boolean read FNowrap write FNowrap
        property Rowspan : Integer read FRowspan write FRowspan
        property VAlign : TIpHtmlVAlign3 read FVAlign write FVAlign
        property Width : TIpHtmlLength read FWidth write FWidth

    { Descendants of TIpHtmlNodeTableHeaderOrCell <-- TIpHtmlNodeBlock 
      <-- TIpHtmlNodeCore <-- TIpHtmNodeMulti <-- TIpHtmlNode }

    TIpHtmlNodeTH = class ( TIpHtmlNodeTableHeaderOrCell ):
        public
        constructor Create ( ParentNode : TIpHtmlNode )

    TIpHtmlNodeTD = class ( TIpHtmlNodeTableHeaderOrCell ):
        public
        constructor Create ( ParentNode : TIpHtmlNode )

    { Descendants of TIpHtmlNodeInline <-- TIpHtmlNodeCore <-- TIpHtmlNodeMulti <-- TIpHtmlNode }

    TIpHtmlNodeA = class ( TIpHtmlNodeInline ):
        private
        FHRef : string
        FName : string
        FRel : string
        FRev : string
        FShape : TIpHtmlMapShape
        FTabIndex : Integer
        FTarget : string
        procedure SetHRef ( const Value : string )
        procedure SetName ( const Value : string )
        protected
        FHasRef : Boolean
        FHot : Boolean
        MapAreaList : TFPList
        procedure ClearAreaList; override;
        procedure SetHot ( const Value : Boolean )
        procedure BuildAreaList; override;
        procedure AddMapArea ( const R : TRect )
        function GetHint : string; override;
        property HasRef : Boolean read FHasRef
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        //    procedure MakeVisible; override;
        destructor Destroy; override;
        procedure SetProps ( const RenderProps : TIpHtmlProps ); override;
        public
        // These were originally protected, but had to be made public for unit IpHtmlNodes.
        procedure DoOnBlur
        procedure DoOnFocus
        function PtInRects ( const P : TPoint ) : Boolean
        function RelMapPoint ( const P : TPoint ) : TPoint
        property Hot : Boolean read FHot write SetHot
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property HRef : string read FHRef write SetHRef
        property Name : string read FName write SetName
        property Rel : string read FRel write FRel
        property Rev : string read FRev write FRev
        property Shape : TIpHtmlMapShape read FShape write FShape
        property TabIndex : Integer read FTabIndex write FTabIndex
        property Target : string read FTarget write FTarget

    TIpHtmlNodeADDRESS = class ( TIpHtmlNodeInline )

    TIpHtmlNodeAPPLET = class ( TIpHtmlNodeInline ):
        private
        FArchive : string
        FObjectCode : string
        FVSpace : Integer
        FHSpace : Integer
        FHeight : Integer
        FWidth : TIpHtmlLength
        FName : string
        FCodebase : string
        FCode : string
        FAlt : string
        FAlignment : TIpHtmlImageAlign
        protected
        function GetHint : string; override;
        public
        destructor Destroy; override;
        procedure WidthChanged ( Sender : TObject )
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Align : TIpHtmlImageAlign read FAlignment write FAlignment
        property Archive : string read FArchive write FArchive
        property Alt : string read FAlt write FAlt
        property ClassID
        property Code : string read FCode write FCode
        property Codebase : string read FCodebase write FCodebase
        property Height : Integer read FHeight write FHeight
        property HSpace : Integer read FHSpace write FHSpace
        property Id
        property Name : string read FName write FName
        property ObjectCode : string read FObjectCode write FObjectCode
        property Style
        property Title
        property VSpace : Integer read FVSpace write FVSpace
        property Width : TIpHtmlLength read FWidth write FWidth

    TIpHtmlNodeBLINK = class ( TIpHtmlNodeInline )

    TIpHtmlNodeBLOCKQUOTE = class ( TIpHtmlNodeInline ):
        public
        procedure Enqueue; override;

    TIpHtmlNodeBR = class ( TIpHtmlNodeInline ):
        private
        FClear : TIpHtmlBreakClear
        FId : string
        protected
        procedure SetClear ( const Value : TIpHtmlBreakClear )
        function GetMargin ( AMargin : TIpHtmlElemMargin ; ADefault : Integer ) : Integer; override;
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        procedure Enqueue; override;
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property ClassID
        property Clear : TIpHtmlBreakClear read FClear write SetClear
        property Id : string read FId write FId
        property Title

    TIpHtmlNodeDD = class ( TIpHtmlNodeInline ):
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        procedure Enqueue; override;

    TIpHtmlNodeDIV = class ( TIpHtmlNodeInline ):
        private
        FAlign : TIpHtmlAlign
        protected
        function GetAlign : TIpHtmlAlign; override;
        procedure SetAlign ( const Value : TIpHtmlAlign ); override;
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        destructor Destroy; override;
        procedure Enqueue; override;
        procedure LoadAndApplyCSSProps; override;
        (*
  {$IFDEF HTML_RTTI}
  published
  {$ENDIF}
    property Align : TIpHtmlAlign read FAlign write FAlign;
    *)
        procedure SetProps ( const RenderProps : TIpHtmlProps ); override;

    TIpHtmlNodeDL = class ( TIpHtmlNodeInline ):
        private
        FCompact : Boolean
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        procedure Enqueue; override;
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Compact : Boolean read FCompact write FCompact

    TIpHtmlNodeDT = class ( TIpHtmlNodeInline ):
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        procedure Enqueue; override;

    TIpHtmlNodeFORM = class ( TIpHtmlNodeInline ):
        private
        FAccept : string
        FAcceptCharset : string
        FName : string
        FEnctype : string
        FAction : string
        FMethod : TIpHtmlFormMethod
        protected
        procedure AddChild ( Node : TIpHtmlNode ; const UserData : Pointer )
        procedure ResetControl ( Node : TIpHtmlNode ; const UserData : Pointer )
        procedure ResetRequest; override;
        {$IFNDEF HtmlWithoutHttp}
        procedure SubmitRequest; override; {$ENDIF}
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        destructor Destroy; override;
        procedure ResetForm
        procedure SubmitForm
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Accept : string read FAccept write FAccept
        property AcceptCharset : string read FAcceptCharset write FAcceptCharset
        property Action : string read FAction write FAction
        property Enctype : string read FEnctype write FEnctype
        property Method : TIpHtmlFormMethod read FMethod write FMethod
        property Name : string read FName write FName

    TIpHtmlNodeGenInline = class ( TIpHtmlNodeInline ):
        protected
        Props : TIpHtmlProps
        procedure ApplyProps ( const RenderProps : TIpHtmlProps ); virtual; abstract;
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        destructor Destroy; override;
        procedure SetProps ( const RenderProps : TIpHtmlProps ); override;

    TIpHtmlNodeLABEL = class ( TIpHtmlNodeInline ):
        private
        FLabelFor : string
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        destructor Destroy; override;
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property LabelFor : string read FLabelFor write FLabelFor

    TIpHtmlNodeList = class ( TIpHtmlNodeInline ):
        private
        FCompact : Boolean
        FListType : TIpHtmlULType
        procedure SetListType ( const Value : TIpHtmlULType )
        public
        procedure Enqueue; override;
        procedure LoadAndApplyCSSProps; override;
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Compact : Boolean read FCompact write FCompact
        property ListType : TIpHtmlULType read FListType write SetListType

    TIpHtmlNodeNOSCRIPT = class ( TIpHtmlNodeInline )

    TIpHtmlNodeOBJECT = class ( TIpHtmlNodeInline ):
        private
        FAlignment : TIpHtmlImageAlign
        FArchive : string
        FBorder : Integer
        FCodebase : string
        FCodeType : string
        FData : string
        FDeclare : Boolean
        FHeight : Integer
        FHSpace : Integer
        FName : string
        FStandby : string
        FUseMap : string
        FVSpace : Integer
        FWidth : TIpHtmlLength
        protected
        public
        destructor Destroy; override;
        procedure WidthChanged ( Sender : TObject )
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Align : TIpHtmlImageAlign read FAlignment write FAlignment
        property Archive : string read FArchive write FArchive
        property Border : Integer read FBorder write FBorder
        property ClassID
        property Codebase : string read FCodebase write FCodebase
        property CodeType : string read FCodeType write FCodeType
        property Data : string read FData write FData
        property Declare : Boolean read FDeclare write FDeclare
        property Height : Integer read FHeight write FHeight
        property HSpace : Integer read FHSpace write FHSpace
        property Name : string read FName write FName
        property Standby : string read FStandby write FStandby
        property UseMap : string read FUseMap write FUseMap
        property VSpace : Integer read FVSpace write FVSpace
        property Width : TIpHtmlLength read FWidth write FWidth

    TIpHtmlNodePRE = class ( TIpHtmlNodeInline ):
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        destructor Destroy; override;
        procedure Enqueue; override;
        procedure SetProps ( const RenderProps : TIpHtmlProps ); override;

    TIpHtmlNodeQ = class ( TIpHtmlNodeInline )

    { Descendants of TIpHtmlNodeAlignInline <-- TIpHtmlNodeInline 
      <-- TIpHtmlNodeCore <-- TIpHtmlNodeMulti <-- TIpHtmlNode }

    TIpHtmlNodeHR = class ( TIpHtmlNodeAlignInline ):
        private
        FColor : TColor
        FNoShade : Boolean
        FSize : TIpHtmlInteger
        FWidth : TIpHtmlLength
        protected
        SizeWidth : TIpHtmlPixels
        FDim : TSize
        function GrossDrawRect : TRect
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        destructor Destroy; override;
        procedure Draw ( Block : TIpHtmlNodeBlock ); override;
        procedure CalcMinMaxWidth ( var Min , Max : Integer ); override;
        procedure Enqueue; override;
        function GetDim ( ParentWidth : Integer ) : TSize; override;
        procedure WidthChanged ( Sender : TObject )
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Color : TColor read FColor write FColor
        property NoShade : Boolean read FNoShade write FNoShade
        property Size : TIpHtmlInteger read FSize write FSize
        property Width : TIpHtmlLength read FWidth write FWidth

    TIpHtmlNodeIMG = class ( TIpHtmlNodeAlignInline ):
        private
        FAlt : string
        FBorder : Integer
        FHeight : TIpHtmlPixels
        FHSpace : Integer
        FIsMap : Boolean
        FLongDesc : string
        FName : string
        FPicture : TPicture
        FSrc : string
        FUseMap : string
        FVSpace : Integer
        FWidth : TIpHtmlLength
        function GetBorder : Integer
        procedure SetBorder ( const Value : Integer )
        procedure SetUseMap ( const Value : string )
        procedure SetHSpace ( const Value : Integer )
        procedure SetVSpace ( const Value : Integer )
        protected
        FSize : TSize
        NetDrawRect : TRect
        SizeWidth : TIpHtmlPixels
        function GetHint : string; override;
        procedure InvalidateSize; override;
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        destructor Destroy; override;
        procedure Draw ( Block : TIpHtmlNodeBlock ); override;
        procedure SetProps ( const RenderProps : TIpHtmlProps ); override;
        procedure CalcMinMaxWidth ( var Min , Max : Integer ); override;
        function GetDim ( ParentWidth : Integer ) : TSize; override;
        procedure ImageChange ( NewPicture : TPicture ); override;
        procedure DimChanged ( Sender : TObject )
        public
        // Were protected initially, but had to be made public for unit IpHtmlNodes
        function GrossDrawRect : TRect
        procedure LoadImage
        procedure UnloadImage
        procedure ReportDrawRects ( M : TRectMethod ); override;
        procedure ReportMapRects ( M : TRectMethod ); override;
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Alt : string read FAlt write FAlt
        property Border : Integer read GetBorder write SetBorder
        property Height : TIpHtmlPixels read FHeight write FHeight
        property HSpace : Integer read FHSpace write SetHSpace
        property IsMap : Boolean read FIsMap write FIsMap
        property LongDesc : string read FLongDesc write FLongDesc
        property Name : string read FName write FName
        property Picture : TPicture read FPicture
        property Src : string read FSrc write FSrc
        property UseMap : string read FUseMap write SetUseMap
        property VSpace : Integer read FVSpace write SetVSpace
        property Width : TIpHtmlLength read FWidth write FWidth

    TIpHtmlNodeLI = class ( TIpHtmlNodeAlignInline ):
        private
        FCompact : Boolean
        FListType : TIpHtmlULType
        FValue : Integer
        procedure SetListType ( const Value : TIpHtmlULType )
        procedure SetValue ( const Value : Integer )
        protected
        WordEntry : PIpHtmlElement
        function GrossDrawRect : TRect
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        procedure Draw ( Block : TIpHtmlNodeBlock ); override;
        procedure Enqueue; override;
        procedure SetProps ( const RenderProps : TIpHtmlProps ); override;
        procedure CalcMinMaxWidth ( var Min , Max : Integer ); override;
        function GetDim ( ParentWidth : Integer ) : TSize; override;
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Compact : Boolean read FCompact write FCompact
        property ListType : TIpHtmlULType read FListType write SetListType
        property Value : Integer read FValue write SetValue

    TIpHtmlNodeOL = class ( TIpHtmlNodeInline ):
        private
        FCompact : Boolean
        FStart : Integer
        FOLStyle : TIpHtmlOLStyle
        procedure SetStart ( const Value : Integer )
        procedure SetOLStyle ( const Value : TIpHtmlOLStyle )
        protected
        Counter : Integer
        function GetNumString : string
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        procedure Enqueue; override;
        procedure LoadAndApplyCSSProps; override;
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Compact : Boolean read FCompact write FCompact
        property Start : Integer read FStart write SetStart
        property Style : TIpHtmlOLStyle read FOLStyle write SetOLStyle

    { TIpHtmlNodeTABLE }

    TIpHtmlNodeTABLE = class ( TIpHtmlNodeAlignInline ):
        private
        FBgColor : TColor
        FBorder : Integer
        FBorderColor : TColor
        FBorderStyle : TCSSBorderStyle
        FFrame : TIpHtmlFrameProp
        FRules : TIpHtmlRules
        FSummary : string
        function GetCellPadding : Integer
        function GetCellSpacing : Integer
        function GetMaxWidth : Integer
        function GetMinWidth : Integer
        function GetTableWidth : Integer
        procedure SetBorder ( const Value : Integer )
        procedure SetCellPadding ( const Value : Integer )
        procedure SetCellSpacing ( const Value : Integer )
        procedure SetFrame ( const Value : TIpHtmlFrameProp )
        procedure SetRules ( const Value : TIpHtmlRules )
        protected
        FWidth : TIpHtmlLength
        SizeWidth : TIpHtmlPixels
        {last computed width of table}
        procedure SetRect ( TargetRect : TRect ); override;
        procedure InvalidateSize; override;
        function GetColCount : Integer
        public
        FCaption : TIpHtmlNodeCAPTION
        FLayouter : TIpHtmlBaseTableLayouter
        BorderRect : TRect
        BorderRect2 : TRect
        {includes caption if any}
        constructor Create ( ParentNode : TIpHtmlNode )
        destructor Destroy; override;
        procedure Draw ( Block : TIpHtmlNodeBlock ); override;
        function ExpParentWidth : Integer; override;
        procedure SetProps ( const RenderProps : TIpHtmlProps ); override;
        procedure CalcMinMaxWidth ( var Min , Max : Integer ); override;
        procedure Enqueue; override;
        function GetDim ( ParentWidth : Integer ) : TSize; override;
        procedure LoadAndApplyCSSProps; override;
        procedure WidthChanged ( Sender : TObject )
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property BgColor : TColor read FBgColor write FBgColor
        property Border : Integer read FBorder write SetBorder
        property BorderStyle : TCSSBorderStyle read FBorderStyle write FBorderStyle
        property BorderColor : TColor read FBorderColor write FBorderColor
        property CalcMinWidth : Integer read GetMinWidth
        property CalcMaxWidth : Integer read GetMaxWidth
        property CalcTableWidth : Integer read GetTableWidth
        property CellPadding : Integer read GetCellPadding write SetCellPadding
        property CellSpacing : Integer read GetCellSpacing write SetCellSpacing
        property ColCount : Integer read GetColCount
        property Frame : TIpHtmlFrameProp read FFrame write SetFrame
        property Rules : TIpHtmlRules read FRules write SetRules
        property Summary : string read FSummary write FSummary
        property Width : TIpHtmlLength read FWidth write FWidth

    { Descendants of TIpHtmlNodeGenInline <-- TIpHtmlNodeInline 
      <-- TIpHtmlNodeCore <-- TIpHtmlNodeMulti <-- TIpHtmlNode}

    TIpHtmlNodeBASEFONT = class ( TIpHtmlNodeGenInline ):
        private
        FSize : Integer
        protected
        procedure ApplyProps ( const RenderProps : TIpHtmlProps ); override;
        public
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Size : Integer read FSize write FSize

    TIpHtmlNodeDEL = class ( TIpHtmlNodeGenInline ):
        private
        FCite : string
        FDateTime : string
        protected
        procedure ApplyProps ( const RenderProps : TIpHtmlProps ); override;
        public
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Cite : string read FCite write FCite
        property DateTime : string read FDateTime write FDateTime

    TIpHtmlNodeFONT = class ( TIpHtmlNodeGenInline ):
        private
        FSize : TIpHtmlRelSize
        FFace : string
        FColor : TColor
        procedure SetColor ( const Value : TColor )
        procedure SetFace ( const Value : string )
        protected
        procedure ApplyProps ( const RenderProps : TIpHtmlProps ); override;
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        destructor Destroy; override;
        procedure SizeChanged ( Sender : TObject )
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Color : TColor read FColor write SetColor
        property Face : string read FFace write SetFace
        property Size : TIpHtmlRelSize read FSize write FSize

    TIpHtmlNodeFontStyle = class ( TIpHtmlNodeGenInline ):
        private
        FHFStyle : TIpHtmlFontStyles
        protected
        procedure ApplyProps ( const RenderProps : TIpHtmlProps ); override;
        public
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Style : TIpHtmlFontStyles read FHFStyle write FHFStyle

    TIpHtmlNodeINS = class ( TIpHtmlNodeGenInline ):
        private
        FCite : string
        FDateTime : string
        protected
        procedure ApplyProps ( const RenderProps : TIpHtmlProps ); override;
        public
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Cite : string read FCite write FCite
        property DateTime : string read FDateTime write FDateTime

    TIpHtmlNodeNOBR = class ( TIpHtmlNodeGenInline ):
        protected
        procedure ApplyProps ( const RenderProps : TIpHtmlProps ); override;
        public

    TIpHtmlNodePhrase = class ( TIpHtmlNodeGenInline ):
        private
        FPhrStyle : TIpHtmlPhraseStyle
        protected
        procedure ApplyProps ( const RenderProps : TIpHtmlProps ); override;
        public
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Style : TIpHtmlPhraseStyle read FPhrStyle write FPhrStyle

    TIpHtmlNodeSPAN = class ( TIpHtmlNodeGenInline ):
        private
        FAlign : TIpHtmlAlign
        protected
        procedure ApplyProps ( const RenderProps : TIpHtmlProps ); override;
        function GetAlign : TIpHtmlAlign; override;
        procedure SetAlign ( const Value : TIpHtmlAlign ); override;
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        (*
  {$IFDEF HTML_RTTI}
  published
  {$ENDIF}
    property Align : TIpHtmlAlign read FAlign write FAlign;
    *)
        procedure LoadAndApplyCSSProps; override;

    { Descendants of TIpHtmlNodeList <-- TIpHtmlNodeInline <-- TIpHtmlNodeCore 
      <-- TIpHtmlNodeMulti <-- TIpHtmlNode}

    TIpHtmlNodeUL = class ( TIpHtmlNodeList ):
        public
        constructor Create ( ParentNode : TIpHtmlNode )

    TIpHtmlNodeDIR = class ( TIpHtmlNodeList )
    TIpHtmlNodeMENU = class ( TIpHtmlNodeList )

    { Descendants of TIpHtmlNodeControl <-- TIpHtmlNodeAlignInline 
      <-- TIpHtmlNodeInline <-- TIpHtmlNodeCore <-- TIpHtmlNodeMulti 
      <-- TIpHtmlNode}

    TIpHtmlNodeBUTTON = class ( TIpHtmlNodeControl ):
        private
        FTabIndex : Integer
        FValue : string
        FName : string
        FInputType : TIpHtmlButtonType
        function GetButtonCaption : String
        procedure SetInputType ( const AValue : TIpHtmlButtonType )
        procedure SetValue ( const AValue : String )
        protected
        procedure CalcSize
        procedure SubmitClick ( Sender : TObject )
        procedure ResetClick ( Sender : TObject )
        procedure ButtonClick ( Sender : TObject )
        procedure CreateControl ( Parent : TWinControl ); override;
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        destructor Destroy; override;
        procedure AddValues ( NameList , ValueList : TStringList ); override;
        procedure Reset; override;
        function Successful : Boolean; override;
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property ButtonType : TIpHtmlButtonType read FInputType write SetInputType
        property Disabled
        property Name : string read FName write FName
        property TabIndex : Integer read FTabIndex write FTabIndex
        property Value : string read FValue write SetValue

    TIpHtmlNodeINPUT = class ( TIpHtmlNodeControl ):
        private
        FChecked : Boolean
        FInputType : TIpHtmlInputType
        FMaxLength : Integer
        FName : string
        FReadOnly : Boolean
        FTabIndex : Integer
        FSize : Integer
        FSrc : string
        FValue : string
        protected
        FPicture : TPicture
        FFileEdit : TEdit
        FFileSelect : TButton
        procedure SubmitClick ( Sender : TObject )
        procedure ResetClick ( Sender : TObject )
        procedure FileSelect ( Sender : TObject )
        procedure getControlValue
        procedure ButtonClick ( Sender : TObject )
        procedure ControlOnEditingDone ( Sender : TObject )
        procedure ControlOnChange ( Sender : TObject )
        function GetHint : string; override;
        procedure SetImageGlyph ( Picture : TPicture )
        procedure CreateControl ( Parent : TWinControl ); override;
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        destructor Destroy; override;
        procedure AddValues ( NameList , ValueList : TStringList ); override;
        procedure Draw ( Block : TIpHtmlNodeBlock ); override;
        procedure Reset; override;
        function Successful : Boolean; override;
        procedure ImageChange ( NewPicture : TPicture ); override;
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Alt
        property Checked : Boolean read FChecked write FChecked
        property Disabled
        property InputType : TIpHtmlInputType read FInputType write FInputType
        property MaxLength : Integer read FMaxLength write FMaxLength
        property Name : string read FName write FName
        property ReadOnly : Boolean read FReadOnly write FReadOnly
        property Size : Integer read FSize write FSize
        property Src : string read FSrc write FSrc
        property TabIndex : Integer read FTabIndex write FTabIndex
        property Value : string read FValue write FValue

    TIpHtmlNodeSELECT = class ( TIpHtmlNodeControl ):
        private
        FMultiple : Boolean
        FComboBox : Boolean
        FName : string
        FSize : Integer
        FWidth : integer
        FTabIndex : Integer
        protected
        procedure CreateControl ( Parent : TWinControl ); override;
        procedure ButtonClick ( Sender : TObject )
        procedure ControlOnEditingDone ( Sender : TObject )
        procedure ListBoxSelectionChange ( Sender : TObject ; User : boolean )
        procedure setText ( aText : string )
        function getText : string
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        destructor Destroy; override;
        procedure AddValues ( NameList , ValueList : TStringList ); override;
        procedure Reset; override;
        function Successful : Boolean; override;
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Disabled
        property Multiple : Boolean read FMultiple write FMultiple
        property ComboBox : Boolean read FComboBox write FComboBox
        property Name : string read FName write FName
        property Size : Integer read FSize write FSize
        property Width : Integer read FWidth write FWidth
        property TabIndex : Integer read FTabIndex write FTabIndex
        property Text : string read getText write setText

    TIpHtmlNodeTEXTAREA = class ( TIpHtmlNodeControl ):
        private
        FReadOnly : Boolean
        FTabIndex : Integer
        FCols : Integer
        FRows : Integer
        FName : string
        protected
        procedure CreateControl ( Parent : TWinControl ); override;
        procedure ControlOnEditingDone ( Sender : TObject )
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        destructor Destroy; override;
        procedure AddValues ( NameList , ValueList : TStringList ); override;
        procedure Reset; override;
        function Successful : Boolean; override;
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Cols : Integer read FCols write FCols
        property Disabled
        property Name : string read FName write FName
        property ReadOnly : Boolean read FReadOnly write FReadOnly
        property Rows : Integer read FRows write FRows
        property TabIndex : Integer read FTabIndex write FTabIndex

implementation

//TODO all of this units not exists
uses {$IFDEF UseGifImageUnit} GifImage , {$ELSE} IpAnim , {$IFDEF AndersGIFImage } IpAnAGif , {$ENDIF} {$IFDEF ImageLibGIFImage } IpAnImgL , {$ENDIF} {$ENDIF} StrUtils , LazStringUtils

type
    THtmlRadioButton = class ( TRadioButton ):
        protected
        FChecked : Boolean
        procedure SetChecked ( Value : Boolean ); override;
        function GetChecked : Boolean; override;
        procedure CreateWnd; override;

procedure THtmlRadioButton . CreateWnd:
    inherited CreateWnd
    //SendMessage(Handle, BM_SETCHECK, Integer(FChecked), 0);

function THtmlRadioButton . GetChecked : Boolean:
    Result := FChecked

procedure THtmlRadioButton . SetChecked ( Value : Boolean ):
    inherited SetChecked ( Value )

function CalcBorderColor ( AColor : TColor ; AStyle : TCSSBorderStyle ; ASide : TIpHtmlFrameProp ) : TColor:
    case AStyle of:
        cbsRidge , cbsInset:
            if ASide in [ hfAbove , hfLhs ] then:
                Result := ColorAdjustLuma ( AColor , - 60 , False )
            else:
                Result := ColorAdjustLuma ( AColor , 60 , False )
        cbsGroove , cbsOutset:
            if ASide in [ hfAbove , hfLhs ] then:
                Result := ColorAdjustLuma ( AColor , 60 , False )
            else:
                Result := ColorAdjustLuma ( AColor , - 60 , False )
        else:
            Result := AColor

{-------------------------------------------------------------------------------
                         Descendants of TIpHtmlNodeText
-------------------------------------------------------------------------------}

{ TIpHtmlNodeText }

constructor TIpHtmlNodeText . Create ( ParentNode : TIpHtmlNode ):
    inherited Create ( ParentNode )
    PropsR := TIpHtmlProps . Create ( FOwner . PropACache , FOwner . PropBCache )

destructor TIpHtmlNodeText . Destroy:
    inherited
    PropsR . Free

procedure TIpHtmlNodeText . SetProps ( const RenderProps : TIpHtmlProps ):
    var
        bgCol : TColor
    bgCol := PropsR . BgColor
    PropsR . Assign ( RenderProps )
    if FParentNode = FOwner . Body then:
        PropsR . BgColor := bgCol

procedure TIpHtmlNodeText . Enqueue:
    BuildWordList

procedure TIpHtmlNodeText . AddAWord ( StartP : PAnsiChar ):
    if FFirstW then:
        Owner . AddWord ( StartP , PropsR , Self )
    else:
        Owner . AddWord ( StartP , nil , Self )
    FFirstW := False

function TIpHtmlNodeText . CutAndAddWord ( StartP , EndP : PAnsiChar ) : PAnsiChar:
    var
        EndCh : AnsiChar
    EndCh := EndP ^
    EndP ^ := #0
    AddAWord ( StartP )
    EndP ^ := EndCh
    Result := EndP

procedure TIpHtmlNodeText . DoPreformattedWords ( N : PAnsiChar ):
    var
        N2 : PAnsiChar
        ImplicitLF : Boolean
    ImplicitLF := False
    while N ^ <> #0 do:
        case N ^ of:
            CR:
                ImplicitLF := True
            LF:
                EnqueueElement ( Owner . HardLF )
                Inc ( N )
                ImplicitLF := False
            else:
                if ImplicitLF then:
                    EnqueueElement ( Owner . HardLF )
                    Inc ( N )
                    ImplicitLF := False
                N2 := StrScan ( N , CR )
                if N2 <> nil then:
                    N := CutAndAddWord ( N , N2 )
                else:
                    N2 := StrScan ( N , LF )
                    if N2 <> nil then:
                        N := CutAndAddWord ( N , N2 )
                    else:
                        AddAWord ( N )
                        N ^ := #0

procedure TIpHtmlNodeText . DoNormalWords ( N : PAnsiChar ):
    var
        NewEntry : PIpHtmlElement
        N2 : PAnsiChar
        CurCode , LastCode : DWord
        CodepointLen : integer
    while N ^ <> #0 do:
        case N ^ of:
            LF:
                EnqueueElement ( Owner . HardLF )
                Inc ( N )
            ' ':
                if not ElementQueueIsEmpty then:
                    NewEntry := Owner . NewElement ( etWord , Self )
                    NewEntry . AnsiWord := ' '
                    NewEntry . IsBlank := 1
                    if FFirstW then:
                        NewEntry . Props := PropsR
                    else:
                        NewEntry . Props := nil
                    EnqueueElement ( NewEntry )
                    FFirstW := False
                Inc ( N )
            else:
                N2 := N
                LastCode := 0
                repeat:
                    case N2 ^ of:
                        #0 , ' ' , LF:
                            break
                        #192 .. #255:
                            CurCode := UTF8CodepointToUnicode ( N2 , CodepointLen )
                            if IsWordBreak ( LastCode , CurCode ) then:
                                break
                            LastCode := CurCode
                            Inc ( N2 , CodepointLen )
                        else:
                            LastCode := ord ( N2 ^ )
                            Inc ( N2 )
                until false
                if N2 ^ <> #0 then:
                    N := CutAndAddWord ( N , N2 )
                    if not ( N2 ^ in [ ' ' , LF ] ) then:
                        if not ElementQueueIsEmpty then:
                            NewEntry := Owner . NewElement ( etWord , Self )
                            NewEntry . AnsiWord := ''
                            NewEntry . IsBlank := 1
                            if FFirstW then:
                                NewEntry . Props := PropsR
                            else:
                                NewEntry . Props := nil
                            EnqueueElement ( NewEntry )
                            FFirstW := False
                else:
                    AddAWord ( N )
                    N := N2

procedure TIpHtmlNodeText . BuildWordList:
    var
        l : Integer
        B : PAnsiChar
    FFirstW := True
    l := length ( EscapedText )
    if l > 0 then:
        Getmem ( B , l + 1 )
        try:
            TrimFormatting ( EscapedText , B , PropsR . Preformatted )
            if PropsR . Preformatted then:
                DoPreformattedWords ( B )
            else:
                DoNormalWords ( B )
        finally:
            FreeMem ( B )

function TIpHtmlNodeText . GetAnsiText : string:
    Result := EscapeToAnsi ( FEscapedText )

procedure TIpHtmlNodeText . EnqueueElement ( const Entry : PIpHtmlElement ):
    FParentNode . EnqueueElement ( Entry )

function FindInnerBlock ( Node : TIpHTMLNode ) : TIpHtmlNodeBlock:
    while ( Node <> nil ) and not ( Node is TIpHtmlNodeBlock ) do:
        Node := Node . ParentNode
    Result := TIpHtmlNodeBlock ( Node )

procedure TIpHtmlNodeText . SetAnsiText ( const Value : string ):
    EscapedText := AnsiToEscape ( Value )

procedure TIpHtmlNodeText . SetEscapedText ( const Value : string ):
    var
        Block : TIpHtmlNodeBlock
    FEscapedText := Value
    Block := FindInnerBlock ( Self )
    if Block = nil then:
        exit

    {we need to clear the queue so that it will be built again}
    Block . Layouter . ClearWordList

    {then, we need to Invalidate the block so that
   the rendering logic recalculates everything}
    Block . InvalidateSize

procedure TIpHtmlNodeText . ReportDrawRects ( M : TRectMethod ):
    ReportCurDrawRects ( Self , M )

function TIpHtmlNodeText . ElementQueueIsEmpty : Boolean:
    Result := FParentNode . ElementQueueIsEmpty

{-------------------------------------------------------------------------------
                         Descendants of TIpHtmlNodeCore
-------------------------------------------------------------------------------}

{ TIpHtmlNodeAREA }

destructor TIpHtmlNodeAREA . Destroy:
    var
        I : Integer
    I := Owner . AreaList . IndexOf ( Self )
    if I <> - 1 then:
        Owner . AreaList . Delete ( I )
    inherited

function TIpHtmlNodeAREA . GetHint : string:
    if Alt <> '' then:
        Result := Alt
    else:
        Result := HRef

function TIpHtmlNodeAREA . PtInRects ( const P : TPoint ) : Boolean:
    if PtInRect ( FRect , P ) then:
        Result := True
    else if FRgn <> 0 then:
        Result := PtInRegion ( FRgn , P . x , P . y )
    else:
        Result := False

procedure TIpHtmlNodeAREA . Reset:
    if FRgn <> 0 then:
        DeleteObject ( FRgn )
    SetRectEmpty ( FRect )

{ TIpHtmlNodeCOL }

destructor TIpHtmlNodeCOL . Destroy:
    inherited
    FWidth . Free

procedure TIpHtmlNodeCOL . LoadAndApplyCSSProps:
    inherited
    if not ( FCombinedCSSProps . Alignment in [ haDefault , haUnknown ] ) then:
        Align := FCombinedCSSProps . Alignment
    // wp: what about VAlign?

function TIpHtmlNodeCOL . GetAlign : TIpHtmlAlign:
    Result := FAlign

procedure TIpHtmlNodeCOL . SetAlign ( const Value : TIpHtmlAlign ):
    FAlign := Value

{ TIpHtmlNodeCOLGROUP }

destructor TIpHtmlNodeCOLGROUP . Destroy:
    inherited
    FWidth . Free

procedure TIpHtmlNodeCOLGROUP . LoadAndApplyCSSProps:
    inherited
    if not ( FCombinedCSSProps . Alignment in [ haDefault , haUnknown ] ) then:
        Align := FCombinedCSSProps . Alignment
    // wp: what about VAlign?

function TIpHtmlNodeCOLGROUP . GetAlign : TIpHtmlAlign:
    Result := FAlign

procedure TIpHtmlNodeCOLGROUP . SetAlign ( const Value : TIpHtmlAlign ):
    FAlign := Value

{ TIpHtmlNodeFRAME }

procedure TIpHtmlNodeFRAME . SetFrameBorder ( const Value : Integer ):
    if Value <> FFrameBorder then:
        FFrameBorder := Value
        InvalidateSize

procedure TIpHtmlNodeFRAME . SetMarginHeight ( const Value : Integer ):
    if Value <> FMarginHeight then:
        FMarginHeight := Value
        InvalidateSize

procedure TIpHtmlNodeFRAME . SetMarginWidth ( const Value : Integer ):
    if Value <> FMarginWidth then:
        FMarginWidth := Value
        InvalidateSize

procedure TIpHtmlNodeFRAME . SetScrolling ( const Value : TIpHtmlFrameScrolling ):
    if Value <> FScrolling then:
        FScrolling := Value
        InvalidateSize

{ TIpHtmlNodeMAP }

constructor TIpHtmlNodeMAP . Create ( ParentNode : TIpHtmlNode ):
    inherited
    Owner . MapList . Add ( Self )

destructor TIpHtmlNodeMAP . Destroy:
    Owner . MapList . Remove ( Self )
    inherited

{ TIpHtmlNodeTHeadFootBody }

function TIpHtmlNodeTHeadFootBody . GetAlign : TIpHtmlAlign:
    Result := FAlign

procedure TIpHtmlNodeTHeadFootBody . LoadAndApplyCSSProps:
    inherited
    if not ( FCombinedCSSProps . Alignment in [ haDefault , haUnknown ] ) then:
        Align := FCombinedCSSProps . Alignment
    // wp: what about VAlign?

procedure TIpHtmlNodeTHeadFootBody . SetAlign ( const Value : TIpHtmlAlign ):
    FAlign := Value

{ TIpNodeTR }

constructor TIpHtmlNodeTR . Create ( ParentNode : TIpHtmlNode ):
    inherited Create ( ParentNode )
    ElementName := 'tr'
    FAlign := haDefault
    FValign := hvaMiddle
    FBgColor := clNone
    FTextColor := clNone

function TIpHtmlNodeTR . GetAlign : TIpHtmlAlign:
    Result := FAlign

procedure TIpHtmlNodeTR . LoadAndApplyCSSProps:
    inherited
    if Assigned ( FCombinedCSSProps ) then:
        if not ( FCombinedCSSProps . Alignment in [ haDefault , haUnknown ] ) then:
            Align := FCombinedCSSProps . Alignment
        if FCombinedCSSProps . BgColor <> clNone then:
            BgColor := FCombinedCSSProps . BGColor
        // wp: what about VAlign?

procedure TIpHtmlNodeTR . SetAlign ( const Value : TIpHtmlAlign ):
    FAlign := Value

procedure TIpHtmlNodeTR . SetProps ( const RenderProps : TIpHtmlProps ):
    Props . Assign ( RenderProps )
    Props . FontColor := TextColor
    Props . BgColor := BgColor
    inherited SetProps ( Props )

procedure TIpHtmlNodeTR . AppendSelection ( var S : String ; var Completed : Boolean ):
    var
        prev : TIpHtmlNode
    if Completed then:
        exit
    prev := GetPrevSiblingNode ( Self )
    if prev is TIpHtmlNodeTR then:
        S := S + LineEnding
    inherited AppendSelection ( S , Completed )

procedure TIpHtmlNodeTR . SetBgColor ( const AValue : TColor ):
    if AValue <> FBgColor then:
        FBgColor := AValue
        InvalidateSize

procedure TIpHtmlNodeTR . SetTextColor ( const AValue : TColor ):
    if AValue <> FTextColor then:
        FTextColor := AValue
        InvalidateSize

{-------------------------------------------------------------------------------
                   Descendants of TIpHtmlNodeTHeadFootBody
-------------------------------------------------------------------------------}

{ TIpHtmlNodeTBODY }

constructor TIpHtmlNodeTBODY . Create ( ParentNode : TIpHtmlNode ):
    inherited
    ElementName := 'tbody'
    FVAlign := hva3Middle

{ TIpHtmlNodeTHEAD }

constructor TIpHtmlNodeTHEAD . Create ( ParentNode : TIpHtmlNode ):
    inherited
    ElementName := 'thead'
    FVAlign := hva3Middle

{-------------------------------------------------------------------------------
                     Descendants of TIpHtmlNodeBlock
-------------------------------------------------------------------------------}

{ TIpHtmlNodeCAPTION }

constructor TIpHtmlNodeCAPTION . Create ( ParentNode : TIpHtmlNode ):
    inherited Create ( ParentNode )
    ElementName := 'caption'

{ TIpHtmlNodeTableHeaderOrCell }

constructor TIpHtmlNodeTableHeaderOrCell . Create ( ParentNode : TIpHtmlNode ):
    inherited Create ( ParentNode , TableElemLayouterClass )
    FRowSpan := 1
    FColSpan := 1
    FAlign := haDefault
    FVAlign := hva3Middle
    BgColor := clNone

destructor TIpHtmlNodeTableHeaderOrCell . Destroy:
    FWidth . Free
    FHeight . Free
    inherited

procedure TIpHtmlNodeTableHeaderOrCell . AppendSelection ( var S : String ; var Completed : Boolean ):
    var
        prev : TIpHtmlNode
    if Completed then:
        exit
    prev := GetPrevSiblingNode ( self )
    if prev is TIpHtmlNodeTableHeaderOrCell then:
        S := S + #9
    inherited AppendSelection ( S , Completed )

procedure TIpHtmlNodeTableHeaderOrCell . CalcMinMaxPropWidth ( RenderProps : TIpHtmlProps ; var Min , Max : Integer ):
    FLayouter . CalcMinMaxPropWidth ( RenderProps , Min , Max )

function TIpHtmlNodeTableHeaderOrCell . GetAlign : TIpHtmlAlign:
    Result := FAlign

procedure TIpHtmlNodeTableHeaderOrCell . Render ( RenderProps : TIpHtmlProps ):
    FLayouter . Render ( RenderProps )

procedure TIpHtmlNodeTableHeaderOrCell . SetAlign ( const Value : TIpHtmlAlign ):
    FAlign := Value

procedure TIpHtmlNodeTableHeaderOrCell . Layout ( RenderProps : TIpHtmlProps ; const TargetRect : TRect ):
    FLayouter . Layout ( Props , TargetRect )

procedure TIpHtmlNodeTableHeaderOrCell . LoadAndApplyCSSProps:
    inherited
    if Assigned ( FCombinedCSSProps ) then:
        if not ( FCombinedCSSProps . Alignment in [ haDefault , haUnknown ] ) then:
            Align := FCombinedCSSProps . Alignment
        // wp: what about VAlign?
        if FCombinedCSSProps . Width . LengthType <> cltUndefined then:
            Width . LengthType := TIpHtmlLengthType ( FCombinedCSSProps . Width . LengthType )
            Width . LengthValue := FCombinedCSSProps . Width . LengthValue

procedure TIpHtmlNodeTableHeaderOrCell . DimChanged ( Sender : TObject ):
    InvalidateSize

{-------------------------------------------------------------------------------
                   Descendants of TIpHtmlNodeTableHeaderOrCell
-------------------------------------------------------------------------------}

{ TIpHtmlNodeTH }

constructor TIpHtmlNodeTH . Create ( ParentNode : TIpHtmlNode ):
    inherited Create ( ParentNode )
    ElementName := 'th'

{ TIpHtmlNodeTD }

constructor TIpHtmlNodeTD . Create ( ParentNode : TIpHtmlNode ):
    inherited Create ( ParentNode )
    ElementName := 'td'

{-------------------------------------------------------------------------------
                         Descendants of TIpHtmlNodeInline 
-------------------------------------------------------------------------------}

{ TIpHtmlNodeA }

constructor TIpHtmlNodeA . Create ( ParentNode : TIpHtmlNode ):
    inherited Create ( ParentNode )
    ElementName := 'a'
    MapAreaList := TFPList . Create

destructor TIpHtmlNodeA . Destroy:
    if HasRef then:
        Owner . AnchorList . Remove ( Self )
    inherited
    MapAreaList . Free

procedure TIpHtmlNodeA . AddMapArea ( const R : TRect ):
    var
        RCopy : PRect
        c : Integer
    c := MapAreaList . Count
    if c > 0 then:
        RCopy := PRect ( FAreaList [ c - 1 ] )
        if ( R . Left = RCopy . Right ) and ( R . Top = RCopy . Top ) and ( R . Bottom = RCopy . Bottom ) then:
            RCopy . Right := R . Right
            Exit
    New ( RCopy )
    RCopy ^ := R
    MapAreaList . Add ( RCopy )

procedure TIpHtmlNodeA . ClearAreaList:
    var
        m : Pointer
    inherited
    while MapAreaList . Count > 0 do:
        m := MapAreaList [ 0 ]
        FreeMem ( m )
        MapAreaList . Delete ( 0 )

procedure TIpHtmlNodeA . BuildAreaList:
    var
        i : Integer
    inherited
    for i := 0 to Pred ( ChildCount ) do:
        ChildNode [ i ] . ReportMapRects ( AddMapArea )

function TIpHtmlNodeA . PtInRects ( const P : TPoint ) : Boolean:
    var
        i : Integer
    if FAreaList . Count = 0 then:
        BuildAreaList
    for i := 0 to Pred ( FAreaList . Count ) do:
        with PRect ( FAreaList [ i ] ) ^ do:
            if PtInRect ( PRect ( FAreaList [ i ] ) ^ , P ) then:
                Result := True
                Exit
    Result := False

function TIpHtmlNodeA . RelMapPoint ( const P : TPoint ) : TPoint:
    var
        i : Integer
    if FAreaList . Count = 0 then:
        BuildAreaList
    for i := 0 to Pred ( MapAreaList . Count ) do:
        with PRect ( MapAreaList [ i ] ) ^ do:
            if PtInRect ( PRect ( FAreaList [ i ] ) ^ , P ) then:
                Result := Point ( P . x - PRect ( FAreaList [ i ] ) ^ . Left , P . y - PRect ( FAreaList [ i ] ) ^ . Top )
                Exit
    Result := Point ( - 1 , - 1 )

procedure TIpHtmlNodeA . SetHot ( const Value : Boolean ):
    var
        i : Integer
        R : TRect
    FHot := Value
    if FAreaList . Count = 0 then:
        BuildAreaList
    if FOwner . NeedResize then:
        SetProps ( Props )
    for i := 0 to Pred ( FAreaList . Count ) do:
        if PageRectToScreen ( PRect ( FAreaList [ i ] ) ^ , R ) then:
            Owner . InvalidateRect ( R )

procedure TIpHtmlNodeA . SetHRef ( const Value : string ):
    var
        NewHasRef : Boolean
    FHRef := Value
    NewHasRef := Value <> ''
    if NewHasRef <> HasRef then:
        if HasRef then:
            Owner . AnchorList . Remove ( Self )
        else:
            Owner . AnchorList . Add ( Self )
        FHasRef := NewHasRef

procedure TIpHtmlNodeA . DoOnBlur:
    {FHasFocus := False;}
    Hot := False

procedure TIpHtmlNodeA . DoOnFocus:
    {FHasFocus := True;}
    MakeVisible
    Hot := True

procedure TIpHtmlNodeA . SetName ( const Value : string ):
    if FName <> '' then:
        with Owner . NameList do:
            Delete ( IndexOf ( FName ) )
    FName := Value
    if FName <> '' then:
        Owner . NameList . AddObject ( FName , Self )
(*
procedure TIpHtmlNodeA.MakeVisible;
var
  i : Integer;
  R : TRect;
begin
  if AreaList.Count = 0 then
    BuildAreaList;
  SetRectEmpty(R);
  for i := 0 to Pred(AreaList.Count) do
    UnionRect(R, R, PRect(AreaList[i])^);

  Owner.MakeVisible(R, true );
  //Owner.MakeVisible(R, False);  // original
end;
    *)
procedure TIpHtmlNodeA . SetProps ( const RenderProps : TIpHtmlProps ):
    Props . Assign ( RenderProps )
    Props . DelayCache := True
    if FHot then:
        Props . FontColor := Props . LinkColor
        Props . FontStyle := Props . FontStyle + [ fsUnderline ]
    else if HasRef then:
        if Owner . LinksUnderlined then:
            Props . FontStyle := Props . FontStyle + [ fsUnderline ]
        else:
            Props . FontStyle := Props . FontStyle - [ fsUnderline ]
        if Owner . LinkVisited ( HRef ) then:
            Props . FontColor := Props . VLinkColor
        else:
            Props . FontColor := Props . LinkColor
    Props . DelayCache := False
    inherited SetProps ( Props )

function TIpHtmlNodeA . GetHint : string:
    if Title = '' then:
        Result := HRef
    else:
        Result := Title

{ TIpHtmlNodeAPPLET }

destructor TIpHtmlNodeAPPLET . Destroy:
    inherited
    FWidth . Free

function TIpHtmlNodeAPPLET . GetHint : string:
    Result := Alt

procedure TIpHtmlNodeAPPLET . WidthChanged ( Sender : TObject ):
    InvalidateSize

{ TIpHtmlNodeBLOCKQUOTE }

procedure TIpHtmlNodeBLOCKQUOTE . Enqueue:
    var
        hf : Integer
        elem : PIpHtmlElement
    // display: block;
    hf := Props . FontSize
    elem := Owner . BuildLinefeedEntry ( etHardLF , hf )
    EnqueueElement ( elem )

    EnqueueElement ( Owner . LIndent )
    inherited
    EnqueueElement ( Owner . LOutdent )

    // close the block
    elem := Owner . BuildLinefeedEntry ( etHardLF , hf )
    EnqueueElement ( elem )

{ TIpHtmlNodeBR }

constructor TIpHtmlNodeBR . Create ( ParentNode : TIpHtmlNode ):
    inherited Create ( ParentNode )
    ElementName := 'br'

procedure TIpHtmlNodeBR . Enqueue:
    var
        h : Integer
        elem : PIpHtmlElement
    h := 0
    (*      // wp: is there any reason why h should be > 0 for other node types?
  if (ParentNode is TIpHtmlNodeP) or
     (ParentNode is TIpHtmlNodeDIV) or
     (ParentNode is TIpHtmlNodeLI) or
//     (ParentNode is TIpHtmlNodePRE) or
     (ParentNode is TIpHtmlNodeHeader) or
     (ParentNode is TIpHtmlNodeBody)
  then
    h := 0
  else
    h := Props.FontSize;
  *)

    case Clear of:
        hbcNone:
            elem := Owner . BuildLinefeedEntry ( etHardLF , h )
            EnqueueElement ( elem )
        hbcLeft:
            EnqueueElement ( Owner . HardLFClearLeft )
        hbcRight:
            EnqueueElement ( Owner . HardLFClearRight )
        hbcAll:
            EnqueueElement ( Owner . HardLFClearBoth )

function TIpHtmlNodeBR . GetMargin ( AMargin : TIpHtmlElemMargin ; ADefault : Integer ) : Integer:
    var
        default : Integer
    if ( ParentNode is TIpHtmlNodeP ) then:
        default := 0
    else:
        default := ADefault
    Result := inherited GetMargin ( AMargin , default )

procedure TIpHtmlNodeBR . SetClear ( const Value : TIpHtmlBreakClear ):
    FClear := Value
    InvalidateSize

{ TIpHtmlNodeDD }

constructor TIpHtmlNodeDD . Create ( ParentNode : TIpHtmlNode ):
    inherited
    ElementName := 'dd'

procedure TIpHtmlNodeDD . Enqueue:
    var
        elem : PIpHtmlElement
    // avoid top and bottom margins... they're always inherited from DL
    if ChildCount > 0 then:
        elem := Owner . BuildLineFeedEntry ( etSoftLF , 0 )
        EnqueueElement ( elem )

    EnqueueElement ( Owner . LIndent )
    inherited
    EnqueueElement ( Owner . LOutdent )

    if ChildCount > 0 then:
        elem := Owner . BuildLineFeedEntry ( etSoftLF , 0 )
        EnqueueElement ( elem )

{ TIpHtmlNodeDIV }

constructor TIpHtmlNodeDIV . Create ( ParentNode : TIpHtmlNode ):
    inherited
    ElementName := 'div'

destructor TIpHtmlNodeDIV . Destroy:
    inherited

function TIpHtmlNodeDIV . GetAlign : TIpHtmlAlign:
    Result := FAlign

procedure TIpHtmlNodeDIV . LoadAndApplyCSSProps:
    inherited
    if not ( FCombinedCSSProps . Alignment in [ haDefault , haUnknown ] ) then:
        Align := FCombinedCSSProps . Alignment

procedure TIpHtmlNodeDIV . SetAlign ( const Value : TIpHtmlAlign ):
    FAlign := Value

procedure TIpHtmlNodeDIV . SetProps ( const RenderProps : TIpHtmlProps ):
    var
        bgCol : TColor
    bgCol := Props . BgColor
    Props . Assign ( RenderProps )
    Props . Alignment := Align
    LoadAndApplyCSSProps
    if FParentNode = FOwner . Body then:
        Props . BgColor := bgCol
    inherited SetProps ( Props )

procedure TIpHtmlNodeDIV . Enqueue:
    var
        elem : PIpHtmlElement
        h : Integer
    //hf := Props.FontSize;
    if ChildCount > 0 then:
        h := GetMargin ( Props . ElemMarginTop , 0 )
        //hf div 4);
        elem := Owner . BuildLinefeedEntry ( etSoftLF , h )
        EnqueueElement ( elem )
    inherited Enqueue
    if ChildCount > 0 then:
        h := GetMargin ( Props . ElemMarginBottom , 0 )
        //hf div 4);
        elem := Owner . BuildLinefeedEntry ( etSoftLF , h )
        EnqueueElement ( elem )
(* this is the original code
begin
  if FChildren.Count > 0 then begin
    if Props.ElemMarginTop.Style=hemsAuto then
      EnqueueElement(Owner.HardLF)
    else begin
      // ToDo: Props.ElemMarginTop
      EnqueueElement(Owner.HardLFClearBoth);
    end;
  end;
  inherited Enqueue;
  if FChildren.Count > 0 then begin
    if Props.ElemMarginTop.Style=hemsAuto then
      EnqueueElement(Owner.HardLF)
    else begin
      // ToDo: Props.ElemMarginTop
      EnqueueElement(Owner.HardLFClearBoth)
    end;
  end;
end;
*)

{ TIpHtmlNodeDL }

constructor TIpHtmlNodeDL . Create ( ParentNode : TIpHtmlNode ):
    inherited
    ElementName := 'dl'

procedure TIpHtmlNodeDL . Enqueue:
    var
        hf , h : Integer
        elem : PIpHtmlElement
    // display block
    hf := Props . FontSize
    h := GetMargin ( Props . ElemMarginTop , hf )
    elem := Owner . BuildLinefeedEntry ( etHardLF , h )
    EnqueueElement ( elem )

    // indent not needed here
    // EnqueueElement(Owner.LIndent);
    inherited
    // outdent not needed here
    // EnqueueElement(Owner.LOutdent);

    // close the block
    h := GetMargin ( Props . ElemMarginBottom , hf )
    elem := Owner . BuildLinefeedEntry ( etHardLF , h )
    EnqueueElement ( elem )

{ TIpHtmlNodeDT }

constructor TIpHtmlNodeDT . Create ( ParentNode : TIpHtmlNode ):
    inherited
    ElementName := 'dt'

procedure TIpHtmlNodeDT . Enqueue:
    var
        hf , h : integer
        elem : PIPHtmlElement
    //  display inline block
    // avoid top margin... it's always inherited from DL
    // use fractional font height between DD and DT
    if ChildCount > 0 then:
        hf := Props . FontSize
        h := 3 * ( hf div 8 )
        elem := Owner . BuildLinefeedEntry ( etSoftLF , h )
        EnqueueElement ( elem )

    inherited

    // close the inline block
    // use fractional font height between DT and DD
    if ChildCount > 0 then:
        hf := Props . FontSize
        h := hf div 8
        elem := Owner . BuildLinefeedEntry ( etSoftLF , h )
        EnqueueElement ( elem )

{ TIpHtmlNodeFORM }

constructor TIpHtmlNodeFORM . Create ( ParentNode : TIpHtmlNode ):
    inherited Create ( ParentNode )
    ElementName := 'form'

destructor TIpHtmlNodeFORM . Destroy:
    inherited

procedure TIpHtmlNodeFORM . AddChild ( Node : TIpHtmlNode ; const UserData : Pointer ):
    if Node is TIpHtmlNodeControl then:
        if TIpHtmlNodeControl ( Node ) . SuccessFul then:
            TFPList ( UserData ) . Add ( Node )

{$IFNDEF HtmlWithoutHttp}
procedure TIpHtmlNodeFORM . SubmitForm:
    var
        CList : TFPList
        FList , VList : TStringList
        URLData : string
        FormData : TIpFormDataEntity

    procedure IndentifySuccessfulControls:
        EnumChildren ( AddChild , CList )

    procedure BuildDataset:
        var
            i : Integer
        for i := 0 to Pred ( CList . Count ) do:
            with TIpHtmlNodeControl ( CList [ i ] ) do:
                AddValues ( FList , VList )

    procedure URLEncodeDataset:

        function Escape ( const S : string ) : string:
            var
                i : Integer
            Result := ''
            for i := 1 to length ( S ) do:
                case S [ i ] of:
                    #0 .. #31 , '+' , '&' , '%' , '=':
                        Result := Result + '%' + IntToHex ( ord ( S [ i ] ) , 2 )
                    ' ':
                        Result := Result + '+'
                    else:
                        Result := Result + S [ i ]

        var
            i : Integer
        URLData := ''
        for i := 0 to Pred ( FList . Count ) do:
            if URLData <> '' then:
                URLData := URLData + '&'
            URLData := URLData + Escape ( FList [ i ] ) + '=' + Escape ( VList [ i ] )

    procedure MimeEncodeDataset:
        var
            i : Integer
        FormData := TIpFormDataEntity . Create ( nil )
        for i := 0 to Pred ( FList . Count ) do:
            if LazStartsStr ( 'file://' , VList [ i ] ) then:
                FormData . AddFile ( copy ( VList [ i ] , 8 , length ( VList [ i ] ) ) , Accept , 'plain' , embinary )
            else:
                FormData . AddFormData ( FList [ i ] , VList [ i ] )

    procedure SubmitDataset:
        case Method of:
            hfmGet:
                Owner . Get ( Action + '?' + URLData )
            hfmPost:
                Owner . Post ( Action , FormData )
                {The Formdata object will be freed by the post logic,
         which is called asynchroneously via PostMessage.
         Clear the pointer to prevent our finalization
         section from stepping on it prematurely.}
                FormData := nil

    FormData := nil
    CList := nil
    FList := nil
    VList := nil
    try:
        CList := TFPList . Create
        FList := TStringList . Create
        VList := TStringList . Create
        IndentifySuccessfulControls
        BuildDataset
        case Method of:
            hfmGet:
                URLEncodeDataset
            else:
                MimeEncodeDataset
        SubmitDataset
    finally:
        FormData . Free
        CList . Free
        FList . Free
        VList . Free

procedure TIpHtmlNodeFORM . SubmitRequest:
    SubmitForm
{$ENDIF}

procedure TIpHtmlNodeFORM . ResetRequest:
    ResetForm

procedure TIpHtmlNodeFORM . ResetControl ( Node : TIpHtmlNode ; const UserData : Pointer ):
    if Node is TIpHtmlNodeControl then:
        TIpHtmlNodeControl ( Node ) . Reset

procedure TIpHtmlNodeFORM . ResetForm:
    EnumChildren ( ResetControl , nil )

{ TIpHtmlNodeGenInline }

constructor TIpHtmlNodeGenInline . Create ( ParentNode : TIpHtmlNode ):
    inherited Create ( ParentNode )
    Props := TIpHtmlProps . Create ( Owner . PropACache , Owner . PropBCache )

destructor TIpHtmlNodeGenInline . Destroy:
    Props . Free
    inherited

procedure TIpHtmlNodeGenInline . SetProps ( const RenderProps : TIpHtmlProps ):
    ApplyProps ( RenderProps )
    inherited SetProps ( Props )

{ TIpHtmlNodeLABEL }

constructor TIpHtmlNodeLABEL . Create ( ParentNode : TIpHtmlNode ):
    inherited Create ( ParentNode )
    Owner . ControlList . Add ( Self )

destructor TIpHtmlNodeLABEL . Destroy:
    Owner . ControlList . Remove ( Self )
    inherited

{ TIpHtmlNodeList }

procedure TIpHtmlNodeList . Enqueue:
    var
        i , hf : Integer
        elem : PIpHtmlElement
    hf := Props . FontSize

    if ChildCount > 0 then:
        // nested list has different first line margin
        if ( FParentNode is TIpHtmlNodeOL ) or ( FParentNode is TIpHtmlNodeList ) or ( FParentNode is TIpHtmlNodeLI ) then:
            elem := Owner . BuildLineFeedEntry ( etHardLF , 0 )
            ParentNode . EnqueueElement ( elem )
            elem := Owner . BuildLineFeedEntry ( etSoftLF , 3 * ( hf div 16 ) )
            ParentNode . EnqueueElement ( elem )
            ParentNode . EnqueueElement ( Owner . LIndent )
        else:
            // start block container and inline block for list items
            elem := Owner . BuildLineFeedEntry ( etHardLF , hf )
            EnqueueElement ( elem )
            elem := Owner . BuildLineFeedEntry ( etSoftLF , 3 * ( hf div 16 ) )
            EnqueueElement ( elem )
            EnqueueElement ( Owner . LIndent )

    // render list
    for i := 0 to Pred ( ChildCount ) do:
        // handle list items
        if ( ChildNode [ i ] is TIpHtmlNodeLI ) then:
            TIpHtmlNodeLI ( ChildNode [ i ] ) . Enqueue
            elem := Owner . BuildLineFeedEntry ( etSoftLF , 3 * ( hf div 16 ) )
            EnqueueElement ( elem )
        else:
            // handle a nested list
            ChildNode [ i ] . Enqueue

    if ChildCount > 0 then:
        // close inline block
        ParentNode . EnqueueElement ( Owner . LOutdent )
        elem := Owner . BuildLineFeedEntry ( etSoftLF , 0 )
        EnqueueElement ( elem )

        // nested list has different bottom margin
        if ( FParentNode is TIpHtmlNodeOL ) or ( FParentNode is TIpHtmlNodeList ) or ( FParentNode is TIpHtmlNodeLI ) then:
            elem := Owner . BuildLineFeedEntry ( etSoftLF , hf div 8 )
        // close the block
        else:
            elem := Owner . BuildLineFeedEntry ( etHardLF , 3 * ( hf div 8 ) )
        EnqueueElement ( elem )

procedure TIpHtmlNodeList . LoadAndApplyCSSProps:
    var
        i : Integer
    inherited
    if FCombinedCSSProps <> nil then:
        case FCombinedCSSProps . ListType of:
            ltULCircle:
                FListType := ulCircle
            ltULDisc:
                FListType := ulDisc
            ltULSquare:
                FListType := ulSquare
    for i := 0 to ChildCount - 1 do:
        if ChildNode [ i ] is TIpHtmlNodeLI then:
            if TIpHtmlNodeLI ( ChildNode [ i ] ) . ListType = ulUndefined then:
                TIpHtmlNodeLI ( ChildNode [ i ] ) . ListType := FListType

procedure TIpHtmlNodeList . SetListType ( const Value : TIpHtmlULType ):
    if Value <> FListType then:
        FListType := Value
        InvalidateSize

{ TIpHtmlNodeOBJECT }

destructor TIpHtmlNodeOBJECT . Destroy:
    inherited
    FWidth . Free

procedure TIpHtmlNodeOBJECT . WidthChanged ( Sender : TObject ):
    InvalidateSize

{ TIpHtmlNodePRE }

constructor TIpHtmlNodePRE . Create ( ParentNode : TIpHtmlNode ):
    inherited Create ( ParentNode )
    ElementName := 'pre'

destructor TIpHtmlNodePRE . Destroy:
    inherited

procedure TIpHtmlNodePRE . SetProps ( const RenderProps : TIpHtmlProps ):
    Props . Assign ( RenderProps )
    Props . DelayCache := True
    Props . Preformatted := True
    Props . FontName := Owner . FixedTypeface
    Props . FontSize := Props . FontSize - 2
    Props . DelayCache := False
    inherited SetProps ( Props )

procedure TIpHtmlNodePRE . Enqueue:
    var
        hf , h : Integer
        elem : PIpHtmlElement
    hf := Props . FontSize

    // start block with top margin
    if ( ChildCount > 0 ) then:
        h := GetMargin ( Props . ElemMarginTop , hf )
        elem := Owner . BuildLineFeedEntry ( etHardLF , h )
        EnqueueElement ( elem )

    inherited Enqueue

    // close block with optional bottom margin
    if ( ChildCount > 0 ) then:
        h := GetMargin ( Props . ElemMarginBottom , 0 )
        elem := Owner . BuildLineFeedEntry ( etHardLF , h )
        EnqueueElement ( elem )

{-------------------------------------------------------------------------------
                   Descendants of TIpHtmlNodeAlignInline 
-------------------------------------------------------------------------------}

{ TIpHtmlNodeHR }

constructor TIpHtmlNodeHR . Create ( ParentNode : TIpHtmlNode ):
    inherited Create ( ParentNode )
    FColor := clNone
    Align := hiaCenter
    SizeWidth := TIpHtmlPixels . Create

destructor TIpHtmlNodeHR . Destroy:
    inherited
    FWidth . Free
    SizeWidth . Free
    FSize . Free

procedure TIpHtmlNodeHR . CalcMinMaxWidth ( var Min , Max : Integer ):
    Min := 0
    Max := 0
    case Width . LengthType of:
        hlAbsolute:
            Min := Width . LengthValue
            Max := Min

procedure TIpHtmlNodeHR . Draw:
    var
        R : TRect
        TopLeft : TPoint
        Dim : TSize
        SaveBrushColor , SavePenColor : TColor
        aCanvas : TCanvas
    aCanvas := Owner . Target
    TopLeft := GrossDrawRect . TopLeft
    R . TopLeft := TopLeft
    Dim := GetDim ( 0 )
    R . Right := TopLeft . x + Dim . cx
    R . Bottom := TopLeft . y + Dim . cy
    if not PageRectToScreen ( R , R ) then:
        Exit
    if NoShade or ( Color <> clNone ) then:
        SavePenColor := aCanvas . Pen . Color
        SaveBrushColor := aCanvas . Brush . Color
        if Color = clNone then:
            aCanvas . Pen . Color := clBlack
            aCanvas . Brush . Color := clBlack
        else:
            aCanvas . Pen . Color := Color
            aCanvas . Brush . Color := Color
        aCanvas . FillRect ( R )
        aCanvas . Pen . Color := SavePenColor
        aCanvas . Brush . Color := SaveBrushColor
    else:
        SavePenColor := aCanvas . Pen . Color
        SaveBrushColor := aCanvas . Brush . Color
        aCanvas . Pen . Color := clGray
        aCanvas . Brush . Color := clGray
        aCanvas . FillRect ( R )
        aCanvas . Pen . Color := clWhite
        aCanvas . MoveTo ( R . Left - 1 , R . Bottom + 1 )
        aCanvas . LineTo ( R . Left - 1 , R . Top - 1 )
        aCanvas . LineTo ( R . Right + 1 , R . Top - 1 )
        aCanvas . Pen . Color := clBlack
        aCanvas . LineTo ( R . Right + 1 , R . Bottom + 1 )
        aCanvas . LineTo ( R . Left - 1 , R . Bottom + 1 )
        aCanvas . Pen . Color := SavePenColor
        aCanvas . Brush . Color := SaveBrushColor

procedure TIpHtmlNodeHR . Enqueue:
    EnqueueElement ( Owner . SoftLF )
    inherited
    EnqueueElement ( Owner . SoftLF )

function TIpHtmlNodeHR . GetDim ( ParentWidth : Integer ) : TSize:
    if ( SizeWidth . PixelsType <> hpAbsolute ) or ( ( ParentWidth <> 0 ) and ( SizeWidth . Value <> ParentWidth ) ) then:
        case Width . LengthType of:
            hlUndefined:
                FDim . cx := 0
            hlAbsolute:
                FDim . cx := Width . LengthValue
            hlPercent:
                FDim . cx := round ( ParentWidth * Width . LengthValue / 100 )
        FDim . cy := Size . Value
        SizeWidth . Value := ParentWidth
        SizeWidth . PixelsType := hpAbsolute
    Result := FDim

function TIpHtmlNodeHR . GrossDrawRect : TRect:
    Result := PIpHtmlElement ( Element ) . WordRect2

procedure TIpHtmlNodeHR . WidthChanged ( Sender : TObject ):
    InvalidateSize

{ TIpHtmlNodeIMG }

constructor TIpHtmlNodeIMG . Create:
    inherited
    ElementName := 'img'
    SizeWidth := TIpHtmlPixels . Create

destructor TIpHtmlNodeIMG . Destroy:
    UnloadImage
    UseMap := ''
    inherited
    FWidth . Free
    SizeWidth . Free
    FHeight . Free

procedure TIpHtmlNodeIMG . LoadImage:
    if Src <> '' then:
        if FPicture <> Owner . DefaultImage then:
            FPicture . Free
            FPicture := nil
        Owner . DoGetImage ( Self , Owner . BuildPath ( Src ) , FPicture )
        if FPicture = nil then:
            FPicture := Owner . DefaultImage

        {$IFDEF UseGifImageUnit}
        if ( FPicture <> nil ) and ( FPicture . Graphic <> nil ) and ( FPicture . Graphic is TGifImage ) then:
            Owner . GifImages . Add ( Self )
        {$ELSE}
        if ( FPicture <> nil ) and ( FPicture . Graphic <> nil ) and ( FPicture . Graphic is TIpAnimatedGraphic ) then:
            Owner . AnimationFrames . Add ( Self )
        {$ENDIF}

procedure TIpHtmlNodeIMG . UnloadImage:
    {$IFDEF UseGifImageUnit}
    if ( FPicture <> nil ) and ( FPicture . Graphic <> nil ) and ( FPicture . Graphic is TGifImage ) then:
        Owner . GifImages . Remove ( Self )
    {$ELSE}
    if ( FPicture <> nil ) and ( FPicture . Graphic <> nil ) and ( FPicture . Graphic is TIpAnimatedGraphic ) then:
        Owner . AnimationFrames . Remove ( Self )
    {$ENDIF}
    if FPicture <> Owner . DefaultImage then:
        FPicture . Free
        FPicture := nil

function TIpHtmlNodeIMG . GetBorder : Integer:
    if ( FPicture <> nil ) and ( FPicture . Graphic = nil ) then:
        Result := 1
    else:
        Result := fBorder

procedure TIpHtmlNodeIMG . Draw:
    var
        R : TRect
        TopLeft : TPoint
        Dim : TSize
    if FPicture = nil then:
        LoadImage

    if ( FPicture <> nil ) and ( FPicture . Graphic = nil ) then:
        LoadImage
    Owner . AddRect ( GrossDrawRect , Element , Block )
    TopLeft := GrossDrawRect . TopLeft
    R . TopLeft := TopLeft
    Dim := GetDim ( 0 )
    R . Right := TopLeft . x + Dim . cx
    R . Bottom := TopLeft . y + Dim . cy

    if Border <> 0 then:
        if Border = 1 then:
            ScreenLine ( R . TopLeft , Point ( R . Right , R . Top ) , 1 , RGB ( 220 , 220 , 220 ) )
            ScreenLine ( R . BottomRight , Point ( R . Left , R . Bottom ) , 1 , RGB ( 64 , 64 , 64 ) )
            ScreenLine ( R . TopLeft , Point ( R . Left , R . Bottom ) , 1 , RGB ( 192 , 192 , 192 ) )
            ScreenLine ( R . BottomRight , Point ( R . Right , R . Top ) , 1 , RGB ( 128 , 128 , 128 ) )
        else:
            ScreenPolygon ( [ R . TopLeft , Point ( R . Right - 1 , R . Top ) , Point ( R . Right - Border , R . Top + Border - 1 ) , Point ( R . Left + Border - 1 , R . Top + Border - 1 ) ] , RGB ( 220 , 220 , 220 ) )
            ScreenPolygon ( [ Point ( R . Right - 1 , R . Bottom - 1 ) , Point ( R . Right - Border , R . Bottom - Border ) , Point ( R . Left + ( Border - 1 ) , R . Bottom - Border ) , Point ( R . Left , R . Bottom - 1 ) ] , RGB ( 64 , 64 , 64 ) )
            ScreenPolygon ( [ R . TopLeft , Point ( R . Left , R . Bottom - 1 ) , Point ( R . Left + ( Border - 1 ) , R . Bottom - Border ) , Point ( R . Left + ( Border - 1 ) , R . Top + ( Border - 1 ) ) ] , RGB ( 192 , 192 , 192 ) )
            ScreenPolygon ( [ Point ( R . Right - 1 , R . Bottom - 1 ) , Point ( R . Right - 1 , R . Top ) , Point ( R . Right - Border , R . Top + ( Border - 1 ) ) , Point ( R . Right - Border , R . Bottom - Border ) ] , RGB ( 128 , 128 , 128 ) )
        InflateRect ( R , - Border , - Border )

    InflateRect ( R , - HSpace , - VSpace )

    if FPicture <> nil then:
        if FPicture . Graphic = nil then:
            if PageRectToScreen ( R , R ) then:
                Owner . Target . TextRect ( R , R . Left , R . Top , GetHint )
            Exit
        FPicture . Graphic . Transparent := True
        NetDrawRect := R
        if PageRectToScreen ( R , R ) then:
            {$IFDEF UseGifImageUnit}
            if ( FPicture . Graphic is TGifImage ) and ( TGifImage ( FPicture . Graphic ) . Images . Count > 1 ) then:
                with TGifImage ( FPicture . Graphic ) do:
                    DrawOptions := DrawOptions + [ goDirectDraw ]
                Owner . AddGifQueue ( FPicture . Graphic , R )
            else:
            {$ELSE}
            if ( FPicture . Graphic is TIpAnimatedGraphic ) and ( TIpAnimatedGraphic ( FPicture . Graphic ) . Images . Count > 1 ) then:
                TIpAnimatedGraphic ( FPicture . Graphic ) . AggressiveDrawing := True
                Owner . AddGifQueue ( FPicture . Graphic , R )
            else:
                {$ENDIF}
                if FPicture = Owner . DefaultImage then:
                    if ( NetDrawRect . Right - NetDrawRect . Left > FPicture . Graphic . Width ) and ( NetDrawRect . Bottom - NetDrawRect . Top > FPicture . Graphic . Height ) then:
                        Owner . Target . Brush . Color := Props . FontColor
                        Owner . Target . FrameRect ( R )
                        Owner . Target . Draw ( R . Left + 1 , R . Top + 1 , FPicture . Graphic )
                    else:
                        Owner . Target . StretchDraw ( R , FPicture . Graphic )
                else:
                    Owner . Target . StretchDraw ( R , FPicture . Graphic )

function TIpHtmlNodeIMG . GrossDrawRect : TRect:
    Result := PIpHtmlElement ( Element ) . WordRect2

procedure TIpHtmlNodeIMG . ReportDrawRects ( M : TRectMethod ):
    M ( GrossDrawRect )

procedure TIpHtmlNodeIMG . ReportMapRects ( M : TRectMethod ):
    if IsMap then:
        M ( GrossDrawRect )

procedure TIpHtmlNodeIMG . ImageChange ( NewPicture : TPicture ):
    var
        OldDim , Dim : TSize
    {$IFOPT C+}
    Owner . CheckImage ( NewPicture )
    {$ENDIF}
    OldDim := GetDim ( - 1 )

    {$IFDEF UseGifImageUnit}
    if ( FPicture <> nil ) and ( FPicture . Graphic <> nil ) and ( FPicture . Graphic is TGifImage ) then:
        Owner . GifImages . Remove ( Self )
    {$ELSE}
    if ( FPicture <> nil ) and ( FPicture . Graphic <> nil ) and ( FPicture . Graphic is TIpAnimatedGraphic ) then:
        Owner . AnimationFrames . Remove ( Self )
    {$ENDIF}

    if FPicture <> Owner . DefaultImage then:
        FPicture . Free
    FPicture := NewPicture

    {$IFDEF UseGifImageUnit}
    if ( FPicture <> nil ) and ( FPicture . Graphic <> nil ) and ( FPicture . Graphic is TGifImage ) then:
        Owner . GifImages . Add ( Self )
    {$ELSE}
    if ( FPicture <> nil ) and ( FPicture . Graphic <> nil ) and ( FPicture . Graphic is TIpAnimatedGraphic ) then:
        Owner . AnimationFrames . Add ( Self )
    {$ENDIF}

    SizeWidth . PixelsType := hpUndefined
    Dim := GetDim ( 0 )
    if ( Dim . cx <> OldDim . cx ) or ( Dim . cy <> OldDim . cy ) then:
        InvalidateSize
    else:
        Invalidate

procedure TIpHtmlNodeIMG . SetProps ( const RenderProps : TIpHtmlProps ):
    Props . Assign ( RenderProps )

function TIpHtmlNodeIMG . GetDim ( ParentWidth : Integer ) : TSize:
    var
        DimKnown , NoLoad : Boolean
    if ParentWidth < 0 then:
        NoLoad := True
        ParentWidth := 0
    else:
        NoLoad := False
    if ( SizeWidth . PixelsType <> hpAbsolute ) or ( ( ParentWidth <> 0 ) and ( SizeWidth . Value <> ParentWidth ) ) then:
        DimKnown := True
        if ( Height . PixelsType <> hpUndefined ) and ( Width . LengthType <> hlUndefined ) then:
            case Width . LengthType of:
                hlUndefined:
                    DimKnown := False
                hlAbsolute:
                    FSize := SizeRec ( Width . LengthValue , Height . Value )
                hlPercent:
                    FSize := SizeRec ( round ( ParentWidth * Width . LengthValue / 100 ) - 2 * HSpace - 2 * Border , Height . Value )
        else:
            DimKnown := False
        if not DimKnown then:
            if ( FPicture <> nil ) then:
                if FPicture . Graphic = nil then:
                    // todo: needs to return the "text size" of GetHint
                    FSize := SizeRec ( 100 , 20 )
                else if ScaleBitmaps then:
                    FSize := SizeRec ( round ( FPicture . Width * Aspect ) , round ( FPicture . Height * Aspect ) )
                else:
                    FSize := SizeRec ( FPicture . Width , FPicture . Height )
            else:
                if NoLoad then:
                    FSize := SizeRec ( 0 , 0 )
                else:
                    LoadImage
                    if FPicture <> nil then:
                        if ScaleBitmaps then:
                            FSize := SizeRec ( round ( FPicture . Width * Aspect ) , round ( FPicture . Height * Aspect ) )
                        else if FPicture . Graphic = nil then:
                            // todo: needs to return the "text size" of GetHint
                            FSize := SizeRec ( 100 , 20 )
                        else:
                            FSize := SizeRec ( FPicture . Width , FPicture . Height )
                    else:
                        FSize := SizeRec ( 0 , 0 )
            if FPicture <> nil then:
                case Width . LengthType of:
                    hlUndefined:;
                    hlAbsolute:
                        FSize := SizeRec ( Width . LengthValue , FSize . cy )
                    hlPercent:
                        FSize := SizeRec ( round ( ParentWidth * Width . LengthValue / 100 ) - 2 * HSpace - 2 * Border , FSize . cy )
                if Height . PixelsType <> hpUndefined then:
                    FSize . cy := Height . Value
        FSize := SizeRec ( FSize . cx + 2 * HSpace + 2 * Border , FSize . cy + 2 * VSpace + 2 * Border )
        SizeWidth . Value := ParentWidth
        SizeWidth . PixelsType := hpAbsolute
    Result := FSize

procedure TIpHtmlNodeIMG . CalcMinMaxWidth ( var Min , Max : Integer ):
    var
        Dim : TSize
    Dim := GetDim ( 0 )
    Min := Dim . cx
    Max := Min

procedure TIpHtmlNodeIMG . SetUseMap ( const Value : string ):
    if FUseMap <> '' then:
        Owner . MapImgList . Remove ( Self )
        Owner . ClearAreaList
    FUseMap := Value
    if FUseMap <> '' then:
        Owner . MapImgList . Add ( Self )
        Owner . ClearAreaList

function TIpHtmlNodeIMG . GetHint : string:
    Result := Alt

procedure TIpHtmlNodeIMG . SetBorder ( const Value : Integer ):
    FBorder := Value
    InvalidateSize

procedure TIpHtmlNodeIMG . SetHSpace ( const Value : Integer ):
    FHSpace := Value
    InvalidateSize

procedure TIpHtmlNodeIMG . SetVSpace ( const Value : Integer ):
    FVSpace := Value
    InvalidateSize

procedure TIpHtmlNodeIMG . DimChanged ( Sender : TObject ):
    InvalidateSize

procedure TIpHtmlNodeIMG . InvalidateSize:
    inherited
    SizeWidth . PixelsType := hpUndefined

{ TIpHtmlNodeLI }

constructor TIpHtmlNodeLI . Create ( ParentNode : TIpHtmlNode ):
    inherited
    ElementName := 'li'
    Align := hiaBottom
    WordEntry := Owner . NewElement ( etWord , Self )
    WordEntry . Props := Props

procedure TIpHtmlNodeLI . CalcMinMaxWidth ( var Min , Max : Integer ):
    if ScaleBitmaps then:
        Min := round ( 8 * Aspect )
        Max := round ( 8 * Aspect )
    else:
        Min := 8
        Max := 8

procedure TIpHtmlNodeLI . Draw:
    var
        R : TRect
        SaveColor : Tcolor
    if PageRectToScreen ( GrossDrawRect , R ) then:
        SaveColor := Owner . Target . Brush . Color
        case ListType of:
            ulDisc:
                Owner . Target . Brush . Color := Props . FontColor
                if ScaleBitmaps then:
                    Owner . Target . Ellipse ( R . Left , R . Top , R . Left + round ( 7 * Aspect ) , R . Top + round ( 7 * Aspect ) )
                else:
                    Owner . Target . Ellipse ( R . Left , R . Top , R . Left + 7 , R . Top + 7 )
                Owner . Target . Brush . Color := SaveColor
            ulSquare:
                Owner . Target . Brush . Color := Props . FontColor
                if ScaleBitmaps then:
                    Owner . Target . Rectangle ( R . Left , R . Top , R . Left + round ( 7 * Aspect ) , R . Top + round ( 7 * Aspect ) )
                else:
                    Owner . Target . Rectangle ( R . Left , R . Top , R . Left + 7 , R . Top + 7 )
                Owner . Target . Brush . Color := SaveColor
            ulCircle:
                if ScaleBitmaps then:
                    Owner . Target . Ellipse ( R . Left , R . Top , R . Left + round ( 7 * Aspect ) , R . Top + round ( 7 * Aspect ) )
                else:
                    Owner . Target . Ellipse ( R . Left , R . Top , R . Left + 7 , R . Top + 7 )

procedure SetRawWordValue ( Entry : PIpHtmlElement ; const Value : string ):
    var
        L : Integer
    Entry . AnsiWord := EscapeToAnsi ( Value )
    Entry . IsBlank := 0
    L := length ( Entry . AnsiWord )
    while Entry . IsBlank < L do:
        if Entry . AnsiWord [ Entry . IsBlank + 1 ] = ' ' then:
            Inc ( Entry . IsBlank )
        else:
            break
    if Entry . IsBlank < L then:
        Entry . IsBlank := 0

procedure TIpHtmlNodeLI . Enqueue:
    var
        S : string
        i : Integer
    if FParentNode is TIpHtmlNodeOL then:
        S := TIpHtmlNodeOL ( FParentNode ) . GetNumString
        SetRawWordValue ( WordEntry , S )
        EnqueueElement ( WordEntry )
    else:
        EnqueueElement ( Element )
    EnqueueElement ( Owner . LIndent )
    for i := 0 to Pred ( ChildCount ) do:
        ChildNode [ i ] . Enqueue
    EnqueueElement ( Owner . LOutdent )

function TIpHtmlNodeLI . GetDim ( ParentWidth : Integer ) : TSize:
    if ScaleBitmaps then:
        Result := SizeRec ( round ( Aspect * 8 ) , round ( Aspect * 8 ) )
    else:
        Result := SizeRec ( 8 , 8 )

function TIpHtmlNodeLI . GrossDrawRect : TRect:
    Result := PIpHtmlElement ( Element ) . WordRect2

procedure TIpHtmlNodeLI . SetListType ( const Value : TIpHtmlULType ):
    if Value <> FListType then:
        FListType := Value
        InvalidateSize

procedure TIpHtmlNodeLI . SetProps ( const RenderProps : TIpHtmlProps ):
    Props . Assign ( RenderProps )
    inherited SetProps ( Props )

procedure TIpHtmlNodeLI . SetValue ( const Value : Integer ):
    if Value <> FValue then:
        FValue := Value
        InvalidateSize

{ TIpHtmlNodeOL }

constructor TIpHtmlNodeOL . Create ( ParentNode : TIpHtmlNode ):
    inherited
    ElementName := 'ol'

procedure TIpHtmlNodeOL . Enqueue:
    var
        i : Integer
        iVal : Integer
        elem : PIpHtmlElement
        hf : Integer
    // display block
    hf := Props . FontSize

    if ChildCount > 0 then:
        // nested list has different top margin
        if ( FParentNode is TIpHtmlNodeOL ) or ( FParentNode is TIpHtmlNodeList ) or ( FParentNode is TIpHtmlNodeLI ) then:
            elem := Owner . BuildLineFeedEntry ( etHardLF , 0 )
            ParentNode . EnqueueElement ( elem )
            elem := Owner . BuildLineFeedEntry ( etSoftLF , 3 * ( hf div 16 ) )
            ParentNode . EnqueueElement ( elem )
            ParentNode . EnqueueElement ( Owner . LIndent )
        else:
            // start block container and inline block for list items
            elem := Owner . BuildLineFeedEntry ( etHardLF , hf )
            EnqueueElement ( elem )
            elem := Owner . BuildLineFeedEntry ( etSoftLF , 3 * ( hf div 16 ) )
            EnqueueElement ( elem )
            EnqueueElement ( Owner . LIndent )

    // render list
    iVal := - 1
    for i := 0 to Pred ( ChildCount ) do:
        // handle list items
        if ( ChildNode [ i ] is TIpHtmlNodeLI ) then:
            Inc ( iVal )
            Counter := Start + iVal
            TIpHtmlNodeLI ( ChildNode [ i ] ) . Enqueue
            elem := Owner . BuildLineFeedEntry ( etSoftLF , 3 * ( hf div 16 ) )
            EnqueueElement ( elem )
        else:
            // handle a nested list
            ChildNode [ i ] . Enqueue

    if ChildCount > 0 then:
        // close inline block
        ParentNode . EnqueueElement ( Owner . LOutdent )
        elem := Owner . BuildLineFeedEntry ( etSoftLF , 0 )
        EnqueueElement ( elem )

        // nested list has different bottom margin
        if ( FParentNode is TIpHtmlNodeOL ) or ( FParentNode is TIpHtmlNodeList ) or ( FParentNode is TIpHtmlNodeLI ) then:
            elem := Owner . BuildLineFeedEntry ( etSoftLF , hf div 8 )
        // close the block
        else:
            elem := Owner . BuildLineFeedEntry ( etHardLF , 3 * ( hf div 8 ) )
        EnqueueElement ( elem )

function TIpHtmlNodeOL . GetNumString : string:
    Result := ''
    // stop warning
    case Style of:
        olArabic:
            Str ( Counter , Result )
        olLowerAlpha:
            Result := chr ( ord ( 'a' ) + Counter - 1 )
        olUpperAlpha:
            Result := chr ( ord ( 'A' ) + Counter - 1 )
        olLowerRoman:
            // rtl version... its not buggy
            Result := Lowercase ( StrUtils . IntToRoman ( Counter ) )
        olUpperRoman:
            // rtl version... its not buggy
            Result := StrUtils . IntToRoman ( Counter )
    Result := Result + '. '
    // right-align roman counter values
    if Style in [ olLowerRoman , olUpperRoman ] then:
        Result := PadLeft ( Result , 7 )

procedure TIpHtmlNodeOL . LoadAndApplyCSSProps:
    inherited
    // Override list style by CSS
    if FCombinedCSSProps <> nil then:
        case FCombinedCSSProps . ListType of:
            ltOLDecimal:
                FOLStyle := olArabic
            ltOLLowerAlpha:
                FOLStyle := olLowerAlpha
            ltOLUpperAlpha:
                FOLStyle := olUpperAlpha
            ltOLLowerRoman:
                FOLStyle := olLowerRoman
            ltOLUpperRoman:
                FOLStyle := olUpperRoman

procedure TIpHtmlNodeOL . SetStart ( const Value : Integer ):
    if Value <> FStart then:
        FStart := Value
        InvalidateSize

procedure TIpHtmlNodeOL . SetOLStyle ( const Value : TIpHtmlOLStyle ):
    if Value <> FOLStyle then:
        FOLStyle := Value
        InvalidateSize

{ TIpHtmlNodeTABLE }

constructor TIpHtmlNodeTABLE . Create ( ParentNode : TIpHtmlNode ):
    inherited Create ( ParentNode )
    ElementName := 'table'
    BgColor := clNone
    SizeWidth := TIpHtmlPixels . Create
    SizeWidth . PixelsType := hpUndefined
    FBorderColor := $808080
    FBorderStyle := cbsInset
    FLayouter := TableLayouterClass . Create ( Self )

destructor TIpHtmlNodeTABLE . Destroy:
    FWidth . Free
    SizeWidth . Free
    FreeAndNil ( FLayouter )
    inherited

procedure TIpHtmlNodeTABLE . SetRect ( TargetRect : TRect ):
    var
        dx , dy : Integer
        z , i , j : Integer
        R : TRect
    if ColCount = 0 then:
        Exit

    dx := TargetRect . Left - BorderRect2 . Left
    dy := TargetRect . Top - BorderRect2 . Top

    OffsetRect ( BorderRect , dx , dy )
    OffsetRect ( BorderRect2 , dx , dy )
    if FCaption <> nil then:
        with FCaption do:
            if not IsRectEmpty ( PageRect ) then:
                R := PageRect
                OffsetRect ( R , dx , dy )
                Layout ( Props , R )

    for z := 0 to Pred ( ChildCount ) do:
        if ( TIpHtmlNode ( ChildNode [ z ] ) is TIpHtmlNodeTHeadFootBody ) then:
            with TIpHtmlNodeCore ( ChildNode [ z ] ) do:
                for i := 0 to Pred ( ChildCount ) do:
                    if TIpHtmlNode ( ChildNode [ i ] ) is TIpHtmlNodeTR then:
                        with TIpHtmlNodeTR ( ChildNode [ i ] ) do:
                            for j := 0 to Pred ( ChildCount ) do:
                                if TIpHtmlNode ( ChildNode [ j ] ) is TIpHtmlNodeTableHeaderOrCell then:
                                    with TIpHtmlNodeTableHeaderOrCell ( ChildNode [ j ] ) do:
                                        if not IsRectEmpty ( PadRect ) then:
                                            OffsetRect ( FPadRect , dx , dy )
                                        if not IsRectEmpty ( PageRect ) then:
                                            R := PageRect
                                            OffsetRect ( R , dx , dy )
                                            Layout ( Props , R )

procedure TIpHtmlNodeTABLE . Draw ( Block : TIpHtmlNodeBlock ):
    var
        z , i , j : Integer
        R : TRect
        Al : TIpHtmlVAlign3
        TRBgColor , TrTextColor : TColor
        aCanvas : TCanvas
    aCanvas := Owner . Target

    if ( FOwner . Body . BgPicture <> nil ) or ( Props . BGColor = 1 ) then:
        aCanvas . Brush . Style := bsClear
    else if ( Props . BGColor <> clNone ) and PageRectToScreen ( BorderRect , R ) then:
        aCanvas . Brush . Color := Props . BGColor
        aCanvas . FillRect ( R )
    aCanvas . Pen . Color := clBlack

    Al := Props . VAlignment

    for z := 0 to Pred ( ColCount ) do:
        FLayouter . RowSp [ z ] := 0

    for z := 0 to Pred ( ChildCount ) do:
        if ( TIpHtmlNode ( ChildNode [ z ] ) is TIpHtmlNodeTHeadFootBody ) then:
            with TIpHtmlNodeCore ( ChildNode [ z ] ) do:
                for i := 0 to Pred ( ChildCount ) do:
                    if TIpHtmlNode ( ChildNode [ i ] ) is TIpHtmlNodeTR then:
                        with TIpHtmlNodeTR ( ChildNode [ i ] ) do:
                            case VAlign of:
                                hvaTop:
                                    Al := hva3Top
                                hvaMiddle:
                                    Al := hva3Middle
                                hvaBottom:
                                    Al := hva3Bottom

                            TrBgColor := BgColor
                            TrTextColor := TextColor

                            for j := 0 to Pred ( ChildCount ) do:
                                if TIpHtmlNode ( ChildNode [ j ] ) is TIpHtmlNodeTableHeaderOrCell then:
                                    with TIpHtmlNodeTableHeaderOrCell ( ChildNode [ j ] ) do:
                                        if VAlign <> hva3Default then:
                                            Al := VAlign

                                        // set TR color, Render override them anyway if TD/TH have own settings
                                        if FOwner . NeedResize then:
                                            Props . BGColor := TrBgColor
                                            Props . FontColor := TrTextColor

                                            Props . VAlignment := Al
                                        Render ( Props )
                                        {paint left rule if selected}
                                        case Rules of:
                                            hrNone , hrGroups:;
                                            hrRows:;
                                            hrCols , hrAll:
                                                if not IsRectEmpty ( PadRect ) then:
                                                    R := PadRect
                                                    Inflaterect ( R , 1 , 1 )
                                                    ScreenFrame ( R , False )

    {render frames}
    // to frame
    if Frame in [ hfAbove , hfHSides , hfBox , hfBorder ] then:
        if Border = 1 then:
            ScreenLine ( BorderRect . TopLeft , Point ( BorderRect . Right - 1 , BorderRect . Top ) , 1 , CalcBorderColor ( BorderColor , BorderStyle , hfAbove ) )
        else:
            ScreenPolygon ( [ BorderRect . TopLeft , Point ( BorderRect . Right , BorderRect . Top ) , Point ( BorderRect . Right - ( Border - 1 ) , BorderRect . Top + Border - 1 ) , Point ( BorderRect . Left + Border - 1 , BorderRect . Top + Border - 1 ) ] , CalcBorderColor ( BorderColor , BorderStyle , hfAbove ) )
    // bottom frame
    if Frame in [ hfBelow , hfHSides , hfBox , hfBorder ] then:
        if Border = 1 then:
            ScreenLine ( Point ( BorderRect . Right - 1 , BorderRect . Bottom - 1 ) , Point ( BorderRect . Left , BorderRect . Bottom - 1 ) , 1 , CalcBorderColor ( BorderColor , BorderStyle , hfBelow ) )
        else:
            ScreenPolygon ( [ Point ( BorderRect . Right - 1 , BorderRect . Bottom - 1 ) , Point ( BorderRect . Right - ( Border - 1 ) , BorderRect . Bottom - ( Border - 1 ) - 1 ) , Point ( BorderRect . Left + Border , BorderRect . Bottom - ( Border - 1 ) - 1 ) , Point ( BorderRect . Left , BorderRect . Bottom - 1 ) ] , CalcBorderColor ( BorderColor , BorderStyle , hfBelow ) )
    // left frame
    if Frame in [ hfLhs , hfvSides , hfBox , hfBorder ] then:
        if Border = 1 then:
            ScreenLine ( BorderRect . TopLeft , Point ( BorderRect . Left , BorderRect . Bottom - 1 ) , 1 , CalcBorderColor ( BorderColor , BorderStyle , hfLhs ) )
        else:
            ScreenPolygon ( [ BorderRect . TopLeft , Point ( BorderRect . Left , BorderRect . Bottom - 1 ) , Point ( BorderRect . Left + ( Border - 1 ) , BorderRect . Bottom - Border ) , Point ( BorderRect . Left + ( Border - 1 ) , BorderRect . Top + ( Border - 1 ) ) ] , CalcBorderColor ( BorderColor , BorderStyle , hfLhs ) )
    // right frame
    if Frame in [ hfRhs , hfvSides , hfBox , hfBorder ] then:
        if Border = 1 then:
            ScreenLine ( Point ( BorderRect . Right - 1 , BorderRect . Bottom - 1 ) , Point ( BorderRect . Right - 1 , BorderRect . Top ) , 1 , CalcBorderColor ( BorderColor , BorderStyle , hfRhs ) )
        else:
            ScreenPolygon ( [ Point ( BorderRect . Right - 1 , BorderRect . Bottom - 1 ) , Point ( BorderRect . Right - 1 , BorderRect . Top ) , Point ( BorderRect . Right - ( Border - 1 ) - 1 , BorderRect . Top + ( Border - 1 ) ) , Point ( BorderRect . Right - ( Border - 1 ) - 1 , BorderRect . Bottom - Border ) ] , CalcBorderColor ( BorderColor , BorderStyle , hfRhs ) )

    {render caption}
    if assigned ( FCaption ) then:
        FCaption . Render ( Props )

procedure TIpHtmlNodeTABLE . SetProps ( const RenderProps : TIpHtmlProps ):
    Props . Assign ( RenderProps )
    Props . NoBreak := False
    inherited SetProps ( RenderProps )
    //BgColor := Props.BgColor;

function TIpHtmlNodeTABLE . GetDim ( ParentWidth : Integer ) : TSize:
    if ( SizeWidth . PixelsType <> hpAbsolute ) or ( SizeWidth . Value <> ParentWidth ) then:
        SizeWidth . PixelsType := hpUndefined
        FLayouter . CalcSize ( ParentWidth , Props )
        SizeWidth . Value := ParentWidth
        SizeWidth . PixelsType := hpAbsolute
    Result := SizeRec ( BorderRect2 . Right - BorderRect2 . Left , BorderRect2 . Bottom - BorderRect2 . Top )

procedure TIpHtmlNodeTABLE . CalcMinMaxWidth ( var Min , Max : Integer ):
    FLayouter . CalcMinMaxColTableWidth ( Props , Min , Max )
    case Width . LengthType of:
        hlAbsolute:
            Min := MaxI2 ( Min , Width . LengthValue )
            Max := MaxI2 ( Max , Min )

procedure TIpHtmlNodeTABLE . InvalidateSize:
    SizeWidth . PixelsType := hpUndefined
    FLayouter . ResetSize
    inherited

function TIpHtmlNodeTABLE . GetColCount : Integer:
    Result := FLayouter . GetColCount

procedure TIpHtmlNodeTABLE . Enqueue:
    var
        h : Integer
        elem : PIpHtmlElement
    // display block

    //The commented code below prevents a blank line before the table
    {
    case Align of
    hiaTop,
    hiaMiddle,
    hiaBottom,
    hiaCenter :
      EnqueueElement(Owner.SoftLF);
    end;
  }

    // vertical margin: specified in CSS or none
    h := GetMargin ( Props . ElemMarginTop , 0 )
    elem := Owner . BuildLinefeedEntry ( etSoftLF , h )
    EnqueueElement ( elem )

    // insert element content
    EnqueueElement ( Element )

    // close block
    // vertical margin: specified in CSS or none
    h := GetMargin ( Props . ElemMarginBottom , 0 )
    elem := Owner . BuildLinefeedEntry ( etHardLF , h )
    EnqueueElement ( elem )

    {
    case Align of
    hiaTop,
    hiaMiddle,
    hiaBottom,
    hiaCenter :
      EnqueueElement(Owner.SoftLF);
    end;
   }

procedure TIpHtmlNodeTABLE . SetBorder ( const Value : Integer ):
    FBorder := Value
    if Border = 0 then:
        Frame := hfVoid
        Rules := hrNone
    else:
        Frame := hfBorder
        Rules := hrAll
    InvalidateSize

function TIpHtmlNodeTABLE . GetMaxWidth : Integer:
    Result := FLayouter . Max

function TIpHtmlNodeTABLE . GetMinWidth : Integer:
    Result := FLayouter . Min

function TIpHtmlNodeTABLE . GetTableWidth : Integer:
    Result := FLayouter . TableWidth

function TIpHtmlNodeTABLE . GetCellPadding : Integer:
    Result := FLayouter . CellPadding

function TIpHtmlNodeTABLE . GetCellSpacing : Integer:
    Result := FLayouter . CellSpacing

procedure TIpHtmlNodeTABLE . SetCellPadding ( const Value : Integer ):
    FLayouter . CellPadding := Value
    InvalidateSize

procedure TIpHtmlNodeTABLE . SetCellSpacing ( const Value : Integer ):
    if not ( FLayouter is TIpHtmlBaseTableLayouter ) then:
        raise Exception . Create ( 'TIpHtmlNodeTABLE.FLayouter has wrong type: ' + FLayouter . ClassName )
    FLayouter . CellSpacing := Value
    InvalidateSize

procedure TIpHtmlNodeTABLE . SetFrame ( const Value : TIpHtmlFrameProp ):
    FFrame := Value
    InvalidateSize

procedure TIpHtmlNodeTABLE . SetRules ( const Value : TIpHtmlRules ):
    FRules := Value
    InvalidateSize

procedure TIpHtmlNodeTABLE . WidthChanged ( Sender : TObject ):
    InvalidateSize

function TIpHtmlNodeTABLE . ExpParentWidth : Integer:
    case Width . LengthType of:
        hlAbsolute:
            Result := Width . LengthValue
        else:
            Result := inherited ExpParentWidth

procedure TIpHtmlNodeTABLE . LoadAndApplyCSSProps:
    inherited LoadAndApplyCSSProps
    if FCombinedCSSProps = nil then:
        exit
    if FCombinedCSSProps . Border . Style <> cbsNone then:
        FBorder := FCombinedCSSProps . Border . Width
        BorderColor := FCombinedCSSProps . Border . Color
        BorderStyle := FCombinedCSSProps . Border . Style
        if Frame = hfVoid then:
            Frame := hfBorder
            Rules := hrGroups
    if FCombinedCSSProps . Width . LengthType <> cltUndefined then:
        FWidth . Free
        FWidth := TIpHtmlLength . Create
        FWidth . LengthValue := FCombinedCSSProps . Width . LengthValue
        FWidth . LengthType := TIpHtmlLengthType ( ord ( FCombinedCSSProps . Width . LengthType ) )
        FWidth . OnChange := WidthChanged

{-------------------------------------------------------------------------------
                    Descendants of TIpHtmlNodeGenInline 
-------------------------------------------------------------------------------}

{ TIpHtmlNodeBASEFONT }

procedure TIpHtmlNodeBASEFONT . ApplyProps ( const RenderProps : TIpHtmlProps ):
    Props . Assign ( RenderProps )
    Props . FontSize := FONTSIZESVALUESARRAY [ Size - 1 ]
    Props . BaseFontSize := Size

{ TIpHtmlNodeDEL }

procedure TIpHtmlNodeDEL . ApplyProps ( const RenderProps : TIpHtmlProps ):
    Props . Assign ( RenderProps )
    Props . FontStyle := Props . FontStyle + [ fsStrikeOut ]

{ TIpHtmlNodeFONT }

procedure TIpHtmlNodeFONT . ApplyProps ( const RenderProps : TIpHtmlProps ):

    function GetFontSizeValue ( aSize : integer ) : integer:
        aSize := MaxI2 ( aSize , low ( FONTSIZESVALUESARRAY ) )
        aSize := MinI2 ( aSize , high ( FONTSIZESVALUESARRAY ) )
        Result := FONTSIZESVALUESARRAY [ aSize ]

    var
        TmpSize : Integer
    Props . Assign ( RenderProps )
    if Face <> '' then:
        Props . FontName := FindFontName ( Face )
    case Size . SizeType of:
        hrsAbsolute:
            TmpSize := Size . Value
            Props . FontSize := GetFontSizeValue ( TmpSize )
        hrsRelative:
            TmpSize := Props . BaseFontSize + Size . Value
            Props . FontSize := GetFontSizeValue ( TmpSize )
    if Color <> clNone then:
        Props . FontColor := Color

constructor TIpHtmlNodeFONT . Create ( ParentNode : TIpHtmlNode ):
    inherited
    FSize := TIpHtmlRelSize . Create

destructor TIpHtmlNodeFONT . Destroy:
    inherited
    FreeAndNil ( FSize )

procedure TIpHtmlNodeFONT . SetColor ( const Value : TColor ):
    if Value <> FColor then:
        FColor := Value
        InvalidateSize

procedure TIpHtmlNodeFONT . SetFace ( const Value : string ):
    if Value <> FFace then:
        FFace := Value
        InvalidateSize

procedure TIpHtmlNodeFONT . SizeChanged ( Sender : TObject ):
    InvalidateSize

{ TIpHtmlNodeFontStyle }

procedure TIpHtmlNodeFontStyle . ApplyProps ( const RenderProps : TIpHtmlProps ):
    Props . Assign ( RenderProps )
    case Style of:
        hfsTT:
            Props . FontName := Owner . FixedTypeface
            ElementName := 'tt'
        hfsI:
            Props . FontStyle := Props . FontStyle + [ fsItalic ]
            ElementName := 'i'
        hfsB:
            Props . FontStyle := Props . FontStyle + [ fsBold ]
            ElementName := 'b'
        hfsU:
            Props . FontStyle := Props . FontStyle + [ fsUnderline ]
            ElementName := 'u'
        hfsSTRIKE:
            Props . FontStyle := Props . FontStyle + [ fsStrikeout ]
            ElementName := 'strike'
        hfsS:
            Props . FontStyle := Props . FontStyle + [ fsStrikeout ]
            ElementName := 's'
        hfsBIG:
            Props . FontSize := Props . FontSize + 2
            ElementName := 'big'
        hfsSMALL:
            Props . FontSize := Max ( Props . FontSize - 2 , 0 )
            ElementName := 'small'
        hfsSUB:
            Props . FontSize := Max ( Props . FontSize - 4 , 0 )
            Props . FontBaseline := Props . FontBaseline - 4
            // Mattias: was - 2
            ElementName := 'sub'
        hfsSUP:
            Props . FontSize := Max ( Props . FontSize - 4 , 0 )
            Props . FontBaseline := Props . FontBaseline + 6
            // Mattias: was + 4
            ElementName := 'sup'

{ TIpHtmlNodeINS }

procedure TIpHtmlNodeINS . ApplyProps ( const RenderProps : TIpHtmlProps ):
    Props . Assign ( RenderProps )
    Props . FontStyle := Props . FontStyle + [ fsUnderline ]

{ TIpHtmlNodeNOBR }

procedure TIpHtmlNodeNOBR . ApplyProps ( const RenderProps : TIpHtmlProps ):
    Props . Assign ( RenderProps )
    Props . NoBreak := True

{ TIpHtmlNodePhrase }

procedure TIpHtmlNodePhrase . ApplyProps ( const RenderProps : TIpHtmlProps ):
    Props . Assign ( RenderProps )
    case Style of:
        hpsEM , hpsVAR , hpsCITE:
            Props . FontStyle := Props . FontStyle + [ fsItalic ]
        hpsSTRONG:
            Props . FontStyle := Props . FontStyle + [ fsBold ]
        hpsCODE , hpsKBD , hpsSAMP:
            Props . FontName := Owner . FixedTypeface
    case Style of:
        hpsEM:
            ElementName := 'em'
        hpsSTRONG:
            ElementName := 'strong'
        hpsDFN:
            ElementName := 'dfn'
        hpsCODE:
            ElementName := 'code'
        hpsSAMP:
            ElementName := 'samp'
        hpsKBD:
            ElementName := 'kbd'
        hpsVAR:
            ElementName := 'var'
        hpsCITE:
            ElementName := 'cite'
        hpsABBR:
            ElementName := 'abbr'
        hpsACRONYM:
            ElementName := 'acronym'

{ TIpHtmlNodeSPAN }

constructor TIpHtmlNodeSPAN . Create ( ParentNode : TIpHtmlNode ):
    inherited Create ( ParentNode )
    ElementName := 'span'

procedure TIpHtmlNodeSPAN . ApplyProps ( const RenderProps : TIpHtmlProps ):
    Props . Assign ( RenderProps )
    Props . DelayCache := True
    Props . Alignment := Align
    LoadAndApplyCSSProps
    Props . DelayCache := False

function TIpHtmlNodeSPAN . GetAlign : TIpHtmlAlign:
    Result := FAlign

procedure TIpHtmlNodeSPAN . LoadAndApplyCSSProps:
    inherited
    if not ( FCombinedCSSProps . Alignment in [ haDefault , haUnknown ] ) then:
        Align := FCombinedCSSProps . Alignment

procedure TIpHtmlNodeSPAN . SetAlign ( const Value : TIpHtmlAlign ):
    FAlign := Value

{-------------------------------------------------------------------------------
                     Descendants of TIpHtmlNodeList
-------------------------------------------------------------------------------}

constructor TIpHtmlNodeUL . Create ( ParentNode : TIpHtmlNode ):
    inherited
    ElementName := 'ul'

{-------------------------------------------------------------------------------
                     Descendants of TIpHtmlNodeControl
-------------------------------------------------------------------------------}

{ TIpHtmlNodeBUTTON }

procedure TIpHtmlNodeBUTTON . AddValues ( NameList , ValueList : TStringList ):

constructor TIpHtmlNodeBUTTON . Create ( ParentNode : TIpHtmlNode ):
    inherited Create ( ParentNode )
    ElementName := 'button'
    Owner . ControlList . Add ( Self )
    if Owner . DoneLoading then:
        CreateControl ( Owner . ControlParent )

destructor TIpHtmlNodeBUTTON . Destroy:
    Owner . ControlList . Remove ( Self )
    inherited

procedure TIpHtmlNodeBUTTON . CreateControl ( Parent : TWinControl ):
    inherited
    Owner . ControlCreate ( Self )

    FControl := TButton . Create ( Parent )
    FControl . Visible := False
    FControl . Parent := Parent
    adjustFromCss

    with TButton ( FControl ) do:
        Enabled := not Self . Disabled
        Caption := GetButtonCaption
        OnClick := ButtonClick
        CalcSize

function TIpHtmlNodeBUTTON . GetButtonCaption : String:
    if FValue = '' then:
        case FInputType of:
            hbtSubmit:
                Result := SHtmlDefSubmitCaption
            hbtReset:
                Result := SHtmlDefResetCaption
            hbtButton:
                Result := ''
    else:
        Result := FValue

procedure TIpHtmlNodeBUTTON . Reset:

procedure TIpHtmlNodeBUTTON . ResetClick ( Sender : TObject ):
    ResetRequest

procedure TIpHtmlNodeBUTTON . SubmitClick ( Sender : TObject ):
    SubmitRequest

procedure TIpHtmlNodeBUTTON . ButtonClick ( Sender : TObject ):
    case ButtonType of:
        hbtSubmit:
            SubmitRequest
        hbtReset:
            ResetRequest
        hbtButton:
            Owner . ControlClick ( Self )

function TIpHtmlNodeBUTTON . Successful : Boolean:
    Result := False

procedure TIpHtmlNodeBUTTON . CalcSize:
    var
        oldFontSize : integer
        lCanvas : TCanvas
    with Control as TButton do:
        lCanvas := TCustomPanel ( Parent ) . Canvas
        oldFontSize := lCanvas . Font . Size
        Width := lCanvas . TextWidth ( Caption ) + 40
        Height := lCanvas . TextHeight ( 'Tg' ) + 10
        lCanvas . Font . Size := oldFontSize

procedure TIpHtmlNodeBUTTON . SetInputType ( const AValue : TIpHtmlButtonType ):
    if FInputType = AValue then:
        exit
    FInputType := AValue
    if Owner . DoneLoading and ( FControl <> nil ) and ( Self . Value = '' ) then:
        SetValue ( GetButtonCaption )

procedure TIpHtmlNodeBUTTON . SetValue ( const AValue : String ):
    if FValue = AValue then:
        Exit
    FValue := AValue
    if Owner . DoneLoading and ( FControl <> nil ) then:
        ( FControl as TButton ) . Caption := GetButtonCaption
        CalcSize

{ TIpHtmlNodeINPUT }

constructor TIpHtmlNodeINPUT . Create ( ParentNode : TIpHtmlNode ):
    inherited
    ElementName := 'input'
    Props . BgColor := clWhite

destructor TIpHtmlNodeINPUT . Destroy:
    inherited
    FPicture . Free

procedure TIpHtmlNodeINPUT . SetImageGlyph ( Picture : TPicture ):
    var
        FBitmap : TBitmap
    with TBitbtn ( FControl ) do:
        FBitmap := TBitmap . Create
        try:
            FBitmap . Width := Picture . Width
            FBitmap . Height := Picture . Height
            Picture . Graphic . Transparent := False
            FBitmap . TransparentMode := tmFixed
            FBitmap . TransparentColor := RGBToColor ( 254 , 254 , 254 )
            FBitmap . Canvas . Draw ( 0 , 0 , Picture . Graphic )
            Glyph . Assign ( FBitmap )
            Width := FBitmap . Width + 4
            Height := FBitmap . Height + 4
        finally:
            FBitmap . Free

procedure TIpHtmlNodeINPUT . Reset:
    case InputType of:
        hitText:
            with TEdit ( FControl ) do:
                Text := Value
        hitPassword:
            with TEdit ( FControl ) do:
                Text := Value
        hitCheckbox:
            with TCheckBox ( FControl ) do:
                Checked := Self . Checked
        hitRadio:
            with THtmlRadioButton ( FControl ) do:
                Checked := Self . Checked

procedure TIpHtmlNodeINPUT . CreateControl ( Parent : TWinControl ):
    var
        iCurFontSize : integer
        aCanvas : TCanvas

    function OwnerForm : TIpHtmlNode:
        Result := FParentNode
        while ( Result <> nil ) and not ( Result is TIpHtmlNodeFORM ) do:
            Result := Result . ParentNode

    procedure setCommonProperties:
        FControl . Parent := Parent
        FControl . Visible := False
        AdjustFromCss
        aCanvas . Font . Size := FControl . Font . Size

    procedure SetWidthHeight ( iSize , iTopPlus , iSidePlus : integer ):
        if iSize <> - 1 then:
            FControl . Width := iSize * aCanvas . TextWidth ( '0' ) + iSidePlus
        else:
            FControl . Width := 20 * aCanvas . TextWidth ( '0' ) + iSidePlus
        FControl . Height := aCanvas . TextHeight ( 'Wy' ) + iTopPlus

    inherited
    Owner . ControlCreate ( Self )

    aCanvas := TCustomPanel ( Parent ) . Canvas
    iCurFontSize := aCanvas . Font . Size
    case InputType of:
        hitText:
            FControl := TEdit . Create ( Parent )
            setCommonProperties
            with TEdit ( FControl ) do:
                Color := Brush . Color
                Text := Value
                MaxLength := Self . MaxLength
                SetWidthHeight ( Self . Size , 8 , 0 )
                Enabled := not Self . Disabled
                ReadOnly := Self . ReadOnly
                OnChange := ButtonClick
                OnEditingDone := ControlOnEditingDone
        hitPassword:
            FControl := TEdit . Create ( Parent )
            setCommonProperties
            with TEdit ( FControl ) do:
                Color := Brush . Color
                Text := Value
                MaxLength := Self . MaxLength
                SetWidthHeight ( Self . Size , 8 , 0 )
                Enabled := not Self . Disabled
                ReadOnly := Self . ReadOnly
                PasswordChar := '*'
                OnChange := ButtonClick
                OnEditingDone := ControlOnEditingDone
        hitCheckbox:
            FControl := TCheckBox . Create ( Parent )
            setCommonProperties
            with TCheckBox ( FControl ) do:
                Color := Brush . Color
                SetWidthHeight ( 1 , 8 , 0 )
                Checked := Self . Checked
                Enabled := not Self . Disabled and not Self . Readonly
                OnClick := ButtonClick
                OnEditingDone := ControlOnEditingDone
        hitRadio:
            FControl := THtmlRadioButton . Create ( Parent )
            FControl . Tag := PtrInt ( OwnerForm )
            setCommonProperties
            with THtmlRadioButton ( FControl ) do:
                Color := Brush . Color
                SetWidthHeight ( 1 , 8 , 0 )
                Checked := Self . Checked
                Enabled := not Self . Disabled and not Self . Readonly
                OnClick := ButtonClick
                OnEditingDone := ControlOnEditingDone
        hitSubmit:
            FControl := TButton . Create ( Parent )
            setCommonProperties
            with TButton ( FControl ) do:
                if Self . Value <> '' then:
                    Caption := Self . Value
                else:
                    Caption := SHtmlDefSubmitCaption
                Color := Brush . Color
                Width := aCanvas . TextWidth ( Caption ) + 40
                Height := aCanvas . TextHeight ( Caption ) + 10
                Enabled := not Self . Disabled and not Self . Readonly
                OnClick := SubmitClick
        hitReset:
            FControl := TButton . Create ( Parent )
            setCommonProperties
            with TButton ( FControl ) do:
                if Self . Value <> '' then:
                    Caption := Self . Value
                else:
                    Caption := SHtmlDefResetCaption
                Color := Brush . Color
                Width := aCanvas . TextWidth ( Caption ) + 40
                Height := aCanvas . TextHeight ( Caption ) + 10
                Enabled := not Self . Disabled and not Self . Readonly
                OnClick := ResetClick
        hitFile:
            FControl := TPanel . Create ( Parent )
            setCommonProperties
            with TPanel ( FControl ) do:
                Width := 200
                Height := aCanvas . TextHeight ( 'Wy' ) + 12
                Enabled := not Self . Disabled and not Self . Readonly
                BevelInner := bvNone
                BevelOuter := bvNone
                BorderStyle := bsNone
            FFileSelect := TButton . Create ( Parent )
            with FFileSelect do:
                Parent := FControl
                Height := aCanvas . TextHeight ( SHtmlDefBrowseCaption ) + 10
                Width := aCanvas . TextWidth ( SHtmlDefBrowseCaption ) + 40
                Left := FControl . Left + FControl . Width - Width
                Top := 1
                Caption := SHtmlDefBrowseCaption
                OnClick := FileSelect
            FFileEdit := TEdit . Create ( Parent )
            with FFileEdit do:
                Parent := FControl
                Color := Brush . Color
                Left := 1
                Top := 1
                Width := FControl . Width - FFileSelect . Width
                Height := FControl . Height - 2
        hitHidden:
            ;
        hitImage:
            FControl := TBitbtn . Create ( Parent )
            setCommonProperties
            Owner . DoGetImage ( Self , Owner . BuildPath ( Src ) , FPicture )
            if FPicture = nil then:
                FPicture := Owner . DefaultImage
            with TBitbtn ( FControl ) do:
                Caption := Self . Value
                Enabled := not Self . Disabled and not Self . Readonly
                SetImageGlyph ( FPicture )
        hitButton:
            FControl := TButton . Create ( Parent )
            setCommonProperties
            with TButton ( FControl ) do:
                Caption := Self . Value
                Width := aCanvas . TextWidth ( Caption ) + 40
                Height := aCanvas . TextHeight ( Caption ) + 10
                Enabled := not Self . Disabled and not Self . Readonly
                OnClick := ButtonClick
    if FControl <> nil then:
        FControl . Hint := Alt
        FControl . ShowHint := True
        if ( FControl is TEdit ) then:
            FControl . ControlStyle := FControl . ControlStyle + [ csOpaque ]
    aCanvas . Font . Size := iCurFontSize

procedure TIpHtmlNodeINPUT . Draw:
    {
  if Assigned(FInlineCSSProps) then
  begin
       if FInlineCSSProps.BGColor <> clNone then FControl.Color := FInlineCSSProps.BGColor;
       if FInlineCSSProps.Color <> clNone then FControl.Font.Color := FInlineCSSProps.Color;
       if FInlineCSSProps.Font.Size <> '' then FControl.Font.size := GetFontSizeFromCSS(FControl.Font.size, FInlineCSSProps.Font.Size);
  end;
}
    inherited
    if ( Props . BgColor <> clNone ) and ( ( FControl is THtmlRadioButton ) or ( FControl is TCustomEdit ) ) then:
        FControl . Color := Props . BgColor

procedure TIpHtmlNodeINPUT . ImageChange ( NewPicture : TPicture ):
    {$IFOPT C+}
    Owner . CheckImage ( NewPicture )
    {$ENDIF}
    if FPicture <> Owner . DefaultImage then:
        FPicture . Free
    FPicture := NewPicture
    SetImageGlyph ( FPicture )
    InvalidateSize

procedure TIpHtmlNodeINPUT . AddValues ( NameList , ValueList : TStringList ):
    var
        S : string
    S := ''
    case InputType of:
        hitText , hitPassword:
            S := TEdit ( FControl ) . Text
        hitCheckbox:
            S := Value
        hitRadio:
            S := Value
        hitFile:
            S := 'file://' + FFileEdit . Text
        hitHidden:
            S := FValue
    if S <> '' then:
        NameList . Add ( Name )
        ValueList . Add ( S )

function TIpHtmlNodeINPUT . Successful : Boolean:
    Result := ( Name <> '' ) and ( ( InputType = hitHidden ) or ( ( not Disabled ) and ( InputType in [ hitText , hitPassword , hitCheckbox , hitRadio , hitFile ] ) ) )
    if Result then:
        case InputType of:
            hitText , hitPassword:
                Result := TEdit ( FControl ) . Text <> ''
            hitCheckbox:
                Result := TCheckBox ( FControl ) . Checked
            hitRadio:
                Result := THtmlRadioButton ( FControl ) . Checked
            hitFile:
                Result := FFileEdit . Text <> ''
            hitHidden:
                Result := FValue <> ''

procedure TIpHtmlNodeINPUT . SubmitClick ( Sender : TObject ):
    var
        vCancel : boolean
    vCancel := False
    Owner . ControlClick2 ( Self , vCancel )
    if not vCancel then:
        SubmitRequest

procedure TIpHtmlNodeINPUT . ResetClick ( Sender : TObject ):
    ResetRequest

procedure TIpHtmlNodeINPUT . getControlValue:
    case InputType of:
        hitText , hitPassword:
            Value := TEdit ( FControl ) . Text
        hitCheckbox:
            Checked := TCheckBox ( FControl ) . Checked
        hitRadio:
            Checked := THtmlRadioButton ( FControl ) . Checked

procedure TIpHtmlNodeINPUT . ButtonClick ( Sender : TObject ):
    getControlValue
    Owner . ControlClick ( Self )

procedure TIpHtmlNodeINPUT . ControlOnEditingDone ( Sender : TObject ):
    getControlValue
    Owner . ControlOnEditingDone ( Self )

procedure TIpHtmlNodeINPUT . ControlOnChange ( Sender : TObject ):
    getControlValue
    Owner . ControlOnChange ( Self )

function TIpHtmlNodeINPUT . GetHint : string:
    Result := Alt

procedure TIpHtmlNodeINPUT . FileSelect ( Sender : TObject ):
    with TOpenDialog . Create ( FControl ) do:
        try:
            if Execute then:
                FFileEdit . Text := FileName
        finally:
            free

{ TIpHtmlNodeSELECT }

constructor TIpHtmlNodeSELECT . Create ( ParentNode : TIpHtmlNode ):
    inherited
    ElementName := 'select'
    FWidth := - 1
    FSize := - 1

destructor TIpHtmlNodeSELECT . Destroy:
    inherited

procedure TIpHtmlNodeSELECT . AddValues ( NameList , ValueList : TStringList ):
    var
        i : Integer
    if FControl is TListBox then:
        with TListBox ( FControl ) do:
            for i := 0 to Pred ( Items . Count ) do:
                if Selected [ i ] then:
                    NameList . Add ( Self . Name )
                    ValueList . Add ( Items [ i ] )
    else:
        with TComboBox ( FControl ) do:
            NameList . Add ( Self . Name )
            ValueList . Add ( Items [ ItemIndex ] )

procedure TIpHtmlNodeSELECT . CreateControl ( Parent : TWinControl ):
    var
        aCanvas : TCanvas
        SelectedText : string
        MinW : Integer

    procedure AdjustControl:
        var
            Sz : Integer
        Sz := Size
        if Sz = - 1 then:
            Sz := 1
        FControl . Visible := False
        FControl . Parent := Parent
        FControl . Height := ( 4 + aCAnvas . TextHeight ( 'Wy' ) ) * Sz
        FControl . Enabled := not Disabled
        FControl . OnClick := ButtonClick
        adjustFromCss

    procedure CreateControlSub ( Opt : TIpHtmlNodeOPTION ):
        var
            k : Integer
            B : PAnsiChar
            S : String
        if ( Opt . ChildCount > 0 ) and ( TObject ( Opt . ChildNode [ 0 ] ) is TIpHtmlNodeText ) then:
            S := TIpHtmlNodeText ( Opt . ChildNode [ 0 ] ) . EscapedText
            Getmem ( B , length ( S ) + 1 )
            try:
                TrimFormatting ( S , B )
                S := Trim ( B )
                if Multiple then:
                    k := TListBox ( FControl ) . Items . Add ( S )
                    TListBox ( FControl ) . Selected [ k ] := Opt . Selected
                else:
                    TComboBox ( FControl ) . Items . Add ( S )
                    if Opt . Selected then:
                        SelectedText := S
                MinW := MaxI2 ( MinW , aCanvas . TextWidth ( S ) )
            finally:
                FreeMem ( B )

    var
        i , j , iCurFontSize : integer
        OptGroup : TIpHtmlNodeOPTGROUP
    inherited
    Owner . ControlCreate ( Self )

    aCanvas := TCustomPanel ( Parent ) . Canvas
    iCurFontSize := aCanvas . Font . Size
    if Multiple then:
        FControl := TListBox . Create ( Parent )
        AdjustControl
        with TListBox ( FControl ) do:
            IntegralHeight := True
            MultiSelect := True
            OnSelectionChange := ListBoxSelectionChange
    else:
        FControl := TComboBox . Create ( Parent )
        AdjustControl
        with TComboBox ( FControl ) do:
            Style := csDropDownList
            OnEditingDone := ControlOnEditingdone
    MinW := 50
    SelectedText := ''
    for i := 0 to Pred ( ChildCount ) do:
        if ChildNode [ i ] is TIpHtmlNodeOPTION then:
            CreateControlSub ( TIpHtmlNodeOPTION ( ChildNode [ i ] ) )
        else if ChildNode [ i ] is TIpHtmlNodeOPTGROUP then:
            OptGroup := TIpHtmlNodeOPTGROUP ( ChildNode [ i ] )
            for j := 0 to Pred ( OptGroup . ChildCount ) do:
                if OptGroup . ChildNode [ j ] is TIpHtmlNodeOPTION then:
                    CreateControlSub ( TIpHtmlNodeOPTION ( OptGroup . ChildNode [ j ] ) )
    if SelectedText <> '' then:
        with TComboBox ( FControl ) do:
            ItemIndex := Items . IndexOf ( SelectedText )
    if FComboBox and ( Width <> - 1 ) then:
        FControl . Width := Width * aCanvas . TextWidth ( '0' ) + 20
    else:
        FControl . Width := MinW + 40
    FControl . ShowHint := True
    FControl . Hint := Alt
    aCanvas . Font . Size := iCurFontSize

procedure TIpHtmlNodeSELECT . Reset:
    var
        SelectedText : string

    procedure ResetSub ( Opt : TIpHtmlNodeOPTION ):
        var
            k : Integer
            B : PAnsiChar
            S : String
        if ( Opt . ChildCount > 0 ) and ( Opt . ChildNode [ 0 ] is TIpHtmlNodeText ) then:
            S := TIpHtmlNodeText ( Opt . ChildNode [ 0 ] ) . EscapedText
            GetMem ( B , length ( S ) + 1 )
            try:
                TrimFormatting ( S , B )
                if Multiple then:
                    k := TListBox ( FControl ) . Items . Add ( Trim ( B ) )
                    TListBox ( FControl ) . Selected [ k ] := Opt . Selected
                else:
                    TComboBox ( FControl ) . Items . Add ( Trim ( B ) )
                    if Opt . Selected then:
                        SelectedText := Trim ( B )
            finally:
                FreeMem ( B )

    var
        i , j : Integer
        OptGroup : TIpHtmlNodeOPTGROUP
    SelectedText := ''
    if Multiple then:
        TListBox ( FControl ) . Clear
    else:
        TComboBox ( FControl ) . Clear
    for i := 0 to Pred ( ChildCount ) do:
        if ChildNode [ i ] is TIpHtmlNodeOPTION then:
            // Option
            ResetSub ( TIpHtmlNodeOPTION ( ChildNode [ i ] ) )
        else if ChildNode [ i ] is TIpHtmlNodeOPTGROUP then:
            // Option Group
            OptGroup := TIpHtmlNodeOPTGROUP ( ChildNode [ i ] )
            for j := 0 to Pred ( OptGroup . ChildCount ) do:
                if OptGroup . ChildNode [ j ] is TIpHtmlNodeOPTION then:
                    ResetSub ( TIpHtmlNodeOPTION ( OptGroup . ChildNode [ j ] ) )
    if not Multiple and ( SelectedText <> '' ) then:
        with TComboBox ( FControl ) do:
            ItemIndex := Items . IndexOf ( SelectedText )

function TIpHtmlNodeSELECT . Successful : Boolean:
    Result := ( Name <> '' ) and not Disabled
    if Result then:
        if FControl is TListBox then:
            Result := TListBox ( FControl ) . SelCount > 0
        else:
            Result := TComboBox ( FControl ) . ItemIndex <> - 1

procedure TIpHtmlNodeSELECT . ButtonClick ( Sender : TObject ):
    Owner . ControlClick ( Self )

procedure TIpHtmlNodeSELECT . ControlOnEditingDone ( Sender : TObject ):
    Owner . ControlOnEditingDone ( Self )

procedure TIpHtmlNodeSELECT . ListBoxSelectionChange ( Sender : TObject ; User : boolean ):
    Owner . ControlOnEditingDone ( Self )

procedure TIpHtmlNodeSELECT . SetText ( aText : string ):
    if FComboBox then:
        TComboBox ( FControl ) . Text := aText

function TIpHtmlNodeSELECT . getText : string:
    if FComboBox then:
        result := TComboBox ( FControl ) . Text
    else if FMultiple then:
        result := IntToStr ( TComboBox ( FControl ) . ItemIndex )
    else:
        result := IntToStr ( TComboBox ( FControl ) . ItemIndex )

{ TIpHtmlNodeTEXTAREA }

constructor TIpHtmlNodeTEXTAREA . Create ( ParentNode : TIpHtmlNode ):
    inherited
    ElementName := 'textarea'

destructor TIpHtmlNodeTEXTAREA . Destroy:
    inherited

procedure TIpHtmlNodeTEXTAREA . AddValues ( NameList , ValueList : TStringList ):
    NameList . Add ( Name )
    ValueList . Add ( TMemo ( FControl ) . Text )

procedure TIpHtmlNodeTEXTAREA . CreateControl ( Parent : TWinControl ):
    var
        i : Integer
        S : string
        B : PAnsiChar
        iCurFontSize : integer
        aCanvas : TCanvas
    inherited
    Owner . ControlCreate ( Self )

    aCanvas := TCustomPanel ( Parent ) . Canvas
    iCurFontSize := aCanvas . Font . Size
    FControl := TMemo . Create ( Parent )
    FControl . Visible := False
    FControl . Parent := Parent
    TMemo ( FControl ) . OnEditingDone := ControlOnEditingDone
    adjustFromCss

    with TMemo ( FControl ) do:
        Width := Cols * TCustomPanel ( Parent ) . Canvas . TextWidth ( '0' )
        Height := Rows * TCustomPanel ( Parent ) . Canvas . TextHeight ( 'Wy' )
        Enabled := not Self . Disabled

    for i := 0 to Pred ( ChildCount ) do:
        if ChildNode [ i ] is TIpHtmlNodeText then:
            S := TIpHtmlNodeText ( ChildNode [ i ] ) . EscapedText
            Getmem ( B , length ( S ) + 1 )
            try:
                TrimFormatting ( S , B )
                TMemo ( FControl ) . Lines . Add ( B )
            finally:
                FreeMem ( B )
    aCanvas . Font . Size := iCurFontSize

procedure TIpHtmlNodeTEXTAREA . Reset:
    var
        i : Integer
        S : string
        B : PAnsiChar
    TMemo ( FControl ) . Clear
    for i := 0 to Pred ( ChildCount ) do:
        if ChildNode [ i ] is TIpHtmlNodeText then:
            S := TIpHtmlNodeText ( ChildNode [ i ] ) . EscapedText
            GetMem ( B , length ( S ) + 1 )
            try:
                TrimFormatting ( S , B )
                TMemo ( FControl ) . Lines . Add ( B )
            finally:
                Freemem ( B )

function TIpHtmlNodeTEXTAREA . Successful : Boolean:
    Result := trim ( TMemo ( FControl ) . Text ) <> ''

procedure TIpHtmlNodeTEXTAREA . ControlOnEditingDone ( Sender : TObject ):
    Owner . ControlOnEditingDone ( Self )

end.
