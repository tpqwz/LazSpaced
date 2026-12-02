{******************************************************************}
{*     IPHTML.PAS - HTML Browser and associated classes           *}
{******************************************************************}

{ $Id$ }

(* ***** BEGIN LICENSE BLOCK *****
 * Version: MPL 1.1
 *
 * The contents of this file are subject to the Mozilla Public License Version
 * 1.1 (the "License"); you may not use this file except in compliance with
 * the License. You may obtain a copy of the License at
 * http://www.mozilla.org/MPL/
 *
 * Software distributed under the License is distributed on an "AS IS" basis,
 * WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License
 * for the specific language governing rights and limitations under the
 * License.
 *
 * The Original Code is Turbo Power Internet Professional
 *
 * The Initial Developer of the Original Code is
 * TurboPower Software
 *
 * Portions created by the Initial Developer are Copyright (C) 2000-2002
 * the Initial Developer. All Rights Reserved.
 *
 * 09/29/2007  DefaultTypeFace and FixedTypeFace are enabled
 *             FactBAParag: Incremental factor for space between lines
 *               default value is 1,
 *               proof it with values of 0.5 = {... margin-top: 0.5em; margin-bottom: 0.5em; }
 *             Delphi: adjustments
 * 10/01/2007  TextWidth of an anchor (<a name="XXXX">), before = TextWidth (' ') now is only 1
 *             Delphi: adjustments (crush when TIpHtmlPanelH was run-time created)
 * 10/03/2007  Delphi: supports jpg, png, etc
 *
 * Contributor(s):
 *
 * adem baba <adembaba@users.sourceforge.net>
 *
 * ***** END LICENSE BLOCK ***** *)

{ Global defines potentially affecting this unit }
{$I IPDEFINE.INC}

{off $DEFINE IP_LAZARUS_DBG}

unit IpHtml

interface

// LCL
// LCL
//TODO all of this units not exists
// LazUtils
// TurboPower_ipro
uses LCLType , LCLIntf , Types , contnrs , SysUtils , Classes , TypInfo , Variants , LResources , LMessages , Messages , Graphics , Controls , StdCtrls , ExtCtrls , Buttons , Forms , ClipBrd , Dialogs , {$IFDEF UseGifImageUnit} GifImage , {$ELSE} IpAnim , {$IFDEF AndersGIFImage } IpAnAGif , {$ENDIF} {$IFDEF ImageLibGIFImage } IpAnImgL , {$ENDIF} {$ENDIF} {$IFDEF UsePNGGraphic} IpPNGImg , {$ENDIF} LazStringUtils , LConvEncoding , LazUTF8 , LazLoggerBase , LazMemManager , AvgLvlTree , IpConst , IpUtils , IpHtmlTypes , IpHtmlClasses , IpHtmlProp , IpMsg , IpCSS , IpHtmlUtils , IpHtmlTabList

type
    {Note: Some of the code below relies on the fact that
   the end tag (when present) immediately follows the start tag.}

    {$I iphtmlgenerated.inc}

type
    TIpEnumItemsMethod = TLCLEnumItemsMethod
    TIpHtmlPoolManager = class ( TLCLNonFreeMemManager ):
        public
        constructor Create ( TheItemSize , MaxItems : DWord )
        function NewItm : Pointer

    TIpHtml = class
    TIpAbstractHtmlDataProvider = class
    TIpHtmlNode = class
    TIpHtmlNodeCore = class
    TIpHtmlNodeBlock = class
    TIpHtmlNodeAlignInline = class

    { TIpHtmlBaseLayouter }

    TIpHtmlNodeIterator = procedure ( ANode : TIpHtmlNode ; AProps : TIpHtmlProps ; var Done : Boolean )

    // Abstract base class for the HTML Layout engine
    TIpHtmlBaseLayouter = class:
        protected
        FOwner : TIpHtmlNodeCore
        FElementQueue : TFPList
        FCurProps : TIpHtmlProps
        FBlockMin , FBlockMax : Integer
        function GetProps : TIpHtmlProps
        procedure ProcessDuplicateLFs
        procedure RemoveLeadingLFs
        public
        FPageRect : TRect
        constructor Create ( AOwner : TIpHtmlNodeCore ); virtual;
        destructor Destroy; override;
        procedure ClearWordList
        // Used by TIpHtmlNodeBlock descendants: Layout, CalcMinMaxPropWidth, Render
        procedure Layout ( RenderProps : TIpHtmlProps ; TargetRect : TRect ); virtual; abstract;
        procedure CalcMinMaxPropWidth ( RenderProps : TIpHtmlProps ; var aMin , aMax : Integer ); virtual; abstract;
        procedure Render ( RenderProps : TIpHtmlProps ); virtual; abstract;
        procedure IterateParents ( AProc : TIpHtmlNodeIterator )
        public
        property Props : TIpHtmlProps read GetProps

    TIpHtmlBaseLayouterClass = class of TIpHtmlBaseLayouter

    { TIpHtmlBaseTableLayouter }

    // Abstract base class for layout methods of a HTML table
    TIpHtmlBaseTableLayouter = class ( TIpHtmlBaseLayouter ):
        protected
        FMin , FMax : Integer
        FTableWidth : Integer
        FCellSpacing : Integer
        FCellPadding : Integer
        FRowSp : TIntArr
        // dynamic flag used for row spanning
        public
        constructor Create ( AOwner : TIpHtmlNodeCore ); override;
        // Used by TIpHtmlNodeTABLE
        destructor Destroy; override;
        procedure ResetSize
        procedure CalcMinMaxColTableWidth ( RenderProps : TIpHtmlProps ; var Min , Max : Integer ); virtual; abstract;
        procedure CalcSize ( ParentWidth : Integer ; RenderProps : TIpHtmlProps ); virtual; abstract;
        function GetColCount : Integer; virtual; abstract;
        public
        property Min : Integer read FMin
        property Max : Integer read FMax
        property TableWidth : Integer read FTableWidth
        property CellSpacing : Integer read FCellSpacing write FCellSpacing
        property CellPadding : Integer read FCellPadding write FCellPadding
        property RowSp : TIntArr read FRowSp

    TIpHtmlBaseTableLayouterClass = class of TIpHtmlBaseTableLayouter

    TIpHtmlElement = record:
        ElementType : TElementType
        AnsiWord : string
        IsBlank : Integer
        SizeProp : TIpHtmlPropA
        Size : TSize
        WordRect2 : TRect
        Props : TIpHtmlProps
        Owner : TIpHtmlNode
        LFHeight : Integer
        // Height of LineFeed elements
        IsSelected : boolean
    PIpHtmlElement = ^ TIpHtmlElement

    TRectMethod = procedure ( const R : TRect ) of object
    TIpHtmlNodeEnumProc = procedure ( Node : TIpHtmlNode ; const UserData : Pointer ) of object
    TIpHtmlNodeClass = class of TIpHtmlNode

    {abstract base node}
    TIpHtmlNode = class ( TPersistent ):
        protected
        FOwner : TIpHtml
        FParentNode : TIpHtmlNode
        procedure ScreenLine ( StartPoint , EndPoint : TPoint ; const Width : Integer ; const Color : TColor )
        procedure ScreenRect ( R : TRect ; const Color : TColor )
        procedure ScreenFrame ( R : TRect ; Raised : boolean )
        procedure ScreenPolygon ( Points : array of TPoint ; const Color : TColor )
        function PagePtToScreen ( const Pt : TPoint ) : TPoint
        procedure Invalidate; virtual;
        procedure InvalidateSize; virtual;
        procedure SubmitRequest; virtual;
        procedure ResetRequest; virtual;
        function GetHint : string; virtual;
        procedure CreateControl ( Parent : TWinControl ); virtual;
        procedure MakeVisible; virtual;
        procedure UnmarkControl; virtual;
        procedure HideUnmarkedControl; virtual;
        procedure EnumChildren ( EnumProc : TIpHtmlNodeEnumProc ; UserData : Pointer ); virtual;
        procedure AppendSelection ( var S : string ; var Completed : Boolean ); virtual;
        function GetMargin ( AMargin : TIpHtmlElemMargin ; ADefault : Integer ) : Integer; virtual;
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        destructor Destroy; override;
        procedure Enqueue; virtual;
        procedure EnqueueElement ( const Entry : PIpHtmlElement ); virtual;
        function ElementQueueIsEmpty : Boolean; virtual;
        function ExpParentWidth : Integer; virtual;
        procedure ImageChange ( NewPicture : TPicture ); virtual;
        function PageRectToScreen ( const Rect : TRect ; var ScreenRect : TRect ) : Boolean
        procedure ReportDrawRects ( M : TRectMethod ); virtual;
        procedure ReportCurDrawRects ( Owner : TIpHtmlNode ; M : TRectMethod ); virtual;
        procedure ReportMapRects ( M : TRectMethod ); virtual;
        procedure GetAttributes ( Target : TStrings ; IncludeValues , IncludeBlanks : Boolean )
        procedure SetAttributeValue ( const AttrName , NewValue : string )
        procedure SetProps ( const RenderProps : TIpHtmlProps ); virtual;
        public
        property Owner : TIpHtml read FOwner
        property ParentNode : TIpHtmlNode read FParentNode

    TIpHtmlNodeNv = class ( TIpHtmlNode ):
        protected
        procedure Invalidate; override;
        procedure InvalidateSize; override;
        public
        procedure Enqueue; override;
        procedure EnqueueElement ( const Entry : PIpHtmlElement ); override;
        function ElementQueueIsEmpty : Boolean; override;
        procedure ReportDrawRects ( M : TRectMethod ); override;
        procedure SetProps ( const RenderProps : TIpHtmlProps ); override;

    TIpHtmlNodeMulti = class ( TIpHtmlNode ):
        private
        FProps : TIpHtmlProps
        FChildren : TFPList
        function GetChildNode ( Index : Integer ) : TIpHtmlNode
        function GetChildCount : Integer
        protected
        procedure AppendSelection ( var S : string ; var Completed : Boolean ); override;
        procedure EnumChildren ( EnumProc : TIpHtmlNodeEnumProc ; UserData : Pointer ); override;
        function GetMargin ( AMargin : TIpHtmlElemMargin ; ADefault : Integer ) : Integer; override;
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        destructor Destroy; override;
        procedure Enqueue; override;
        procedure ReportDrawRects ( M : TRectMethod ); override;
        procedure ReportMapRects ( M : TRectMethod ); override;
        procedure SetProps ( const RenderProps : TIpHtmlProps ); override;
        public
        property ChildCount : Integer read GetChildCount
        property ChildNode [ Index : Integer ] : TIpHtmlNode read GetChildNode
        property Props : TIpHtmlProps read FProps

    { TIpHtmlNodeCore }

    TIpHtmlNodeCore = class ( TIpHtmlNodeMulti ):
        private
        FDir : TIpHtmlDirection
        FHoverPropsLookupDone : Boolean
        FElementName : String
        FStyle : string
        FClassId : string
        FTitle : string
        FId : string
        protected
        FAreaList : TFPList
        FCombinedCSSProps : TCSSProps
        // props from all matching CSS selectors plus inline CSS combined
        FHoverPropsRef : TCSSProps
        // props for :hover (this is only a cached reference, we don't own it)
        FInlineCSSProps : TCSSProps
        // props from the style attribute
        procedure AddArea ( const R : TRect )
        procedure BuildAreaList; virtual;
        procedure ClearAreaList; virtual;
        function SelectCSSFont ( const aFont : string ) : string
        procedure ApplyCSSProps ( const ACSSProps : TCSSProps ; const props : TIpHtmlProps )
        function GetAlign : TIpHtmlAlign; virtual;
        function GetFontSizeFromCSS ( CurrentFontSize : Integer ; aFontSize : string ) : Integer
        procedure SetAlign ( const Value : TIpHtmlAlign ); virtual;
        procedure SetId ( const Value : string ); virtual;
        property ElementName : String read FElementName write FElementName
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        destructor Destroy; override;
        procedure LoadAndApplyCSSProps; virtual;
        procedure MakeVisible; override;
        procedure ParseBaseProps ( aOwner : TIpHtml )
        property InlineCSS : TCSSProps read FInlineCSSProps write FInlineCSSProps
        property Align : TIpHtmlAlign read GetAlign write SetAlign
        property ClassId : string read FClassId write FClassId
        property Dir : TIpHtmlDirection read FDir write FDir
        property Id : string read FId write SetId
        property Style : string read FStyle write FStyle
        property Title : string read FTitle write FTitle

    TIpHtmlNodeInline = class ( TIpHtmlNodeCore ):
        protected
        procedure Invalidate; override;
        public
        procedure EnqueueElement ( const Entry : PIpHtmlElement ); override;
        function ElementQueueIsEmpty : Boolean; override;

    TIpHtmlNodeAlignInline = class ( TIpHtmlNodeInline ):
        private
        FAlignment : TIpHtmlImageAlign
        protected
        Element : PIpHtmlElement
        procedure SetRect ( TargetRect : TRect ); virtual;
        procedure SetAlignment ( const Value : TIpHtmlImageAlign )
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        destructor Destroy; override;
        procedure Draw ( Block : TIpHtmlNodeBlock ); virtual; abstract;
        procedure Enqueue; override;
        procedure CalcMinMaxWidth ( var Min , Max : Integer ); virtual; abstract;
        function GetDim ( ParentWidth : Integer ) : TSize; virtual; abstract;
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Align : TIpHtmlImageAlign read FAlignment write SetAlignment

    TIpHtmlNodeControl = class ( TIpHtmlNodeAlignInline ):
        protected
        FControl : TWinControl
        Shown : Boolean
        FAlt : string
        FDisabled : Boolean
        procedure HideUnmarkedControl; override;
        procedure UnmarkControl; override;
        function AdjustFromCss : boolean
        procedure SetDisabled ( const AValue : Boolean ); virtual;
        property Disabled : Boolean read FDisabled write SetDisabled default false
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        destructor Destroy; override;
        procedure AddValues ( NameList , ValueList : TStringList ); virtual; abstract;
        procedure Draw ( Block : TIpHtmlNodeBlock ); override;
        function GetDim ( ParentWidth : Integer ) : TSize; override;
        procedure SetProps ( const RenderProps : TIpHtmlProps ); override;
        procedure CalcMinMaxWidth ( var Min , Max : Integer ); override;
        procedure Reset; virtual; abstract;
        function Successful : Boolean; virtual; abstract;
        public
        property Control : TWinControl read FControl
        property Alt : string read FAlt write FAlt

    // Used by TIpHtmlNodeBlock

    TWordInfo = record:
        BaseX : Integer
        BOff : Integer
        CurAsc : Integer
        Sz : TSize
        VA : TIpHtmlVAlign3
        Hs : Integer
    PWordInfo = ^ TWordInfo

    TWordList = array [ 0 .. Pred ( MAXWORDS ) ] of TWordInfo
    PWordList = ^ TWordList

    { TIpHtmlNodeBlock }

    TIpHtmlNodeBlock = class ( TIpHtmlNodeCore ):
        private
        function GetPageRect : TRect
        protected
        FLayouter : TIpHtmlBaseLayouter
        FLastW , FLastH : Integer
        FBackground : string
        FBgColor : TColor
        FTextColor : TColor
        procedure CalcMinMaxPropWidth ( RenderProps : TIpHtmlProps ; var aMin , aMax : Integer ); virtual;
        procedure Invalidate; override;
        function GetHeight ( const RenderProps : TIpHtmlProps ; const Width : Integer ) : Integer
        procedure AppendSelection ( var S : string ; var Completed : Boolean ); override;
        procedure SetBackground ( const AValue : string )
        procedure SetBgColor ( const AValue : TColor )
        procedure SetTextColor ( const AValue : TColor )
        public
        constructor Create ( ParentNode : TIpHtmlNode ; LayouterClass : TIpHtmlBaseLayouterClass ); overload;
        constructor Create ( ParentNode : TIpHtmlNode ); overload;
        destructor Destroy; override;
        procedure EnqueueElement ( const Entry : PIpHtmlElement ); override;
        function ElementQueueIsEmpty : Boolean; override;
        procedure InvalidateSize; override;
        procedure Layout ( RenderProps : TIpHtmlProps ; const TargetRect : TRect ); virtual;
        procedure Render ( RenderProps : TIpHtmlProps ); virtual;
        function Level0 : Boolean
        procedure LoadAndApplyCSSProps; override;
        procedure ReportCurDrawRects ( aOwner : TIpHtmlNode ; M : TRectMethod ); override;
        public
        property Layouter : TIpHtmlBaseLayouter read FLayouter
        property PageRect : TRect read GetPageRect
        property Background : string read FBackground write SetBackground
        property BgColor : TColor read FBgColor write SetBgColor
        property TextColor : TColor read FTextColor write SetTextColor

    TIpHtmlNodeHEAD = class ( TIpHtmlNodeMulti ):
        private
        FProfile : string
        FLang : string
        public
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Lang : string read FLang write FLang
        property Profile : string read FProfile write FProfile

    TIpHtmlNodeSTYLE = class ( TIpHtmlNodeMulti ):
        private
        FMedia : string
        FTitle : string
        FType : string
        public
        procedure EnqueueElement ( const Entry : PIpHtmlElement ); override;
        function ElementQueueIsEmpty : Boolean; override;
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Media : string read FMedia write FMedia
        property Title : string read FTitle write FTitle
        property Type_ : string read FType write FType

    TIpHtmlNodeHeader = class ( TIpHtmlNodeInline ):
        private
        FAlign : TIpHtmlAlign
        FSize : TIpHtmlHeaderSize
        protected
        function GetAlign : TIpHtmlAlign; override;
        procedure SetAlign ( const Value : TIpHtmlAlign ); override;
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        destructor Destroy; override;
        procedure Enqueue; override;
        procedure LoadAndApplyCSSProps; override;
        procedure SetProps ( const RenderProps : TIpHtmlProps ); override;
        property ElementName
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        //    property Align : TIpHtmlAlign read FAlign write FAlign;
        property Size : TIpHtmlHeaderSize read FSize write FSize

    { TIpHtmlNodeP }

    TIpHtmlNodeP = class ( TIpHtmlNodeInline ):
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
    property Align : TIpHtmlAlign read GetAlign write SetAlign;
  *)
        procedure SetProps ( const RenderProps : TIpHtmlProps ); override;

    TIpHtmlNodeHtml = class ( TIpHtmlNodeMulti ):
        private
        FLang : string
        FVersion : string
        FDir : TIpHtmlDirection
        protected
        procedure CalcMinMaxHtmlWidth ( const RenderProps : TIpHtmlProps ; var Min , Max : Integer )
        function GetHeight ( const RenderProps : TIpHtmlProps ; const Width : Integer ) : Integer
        public
        function HasBodyNode : Boolean
        procedure Layout ( const RenderProps : TIpHtmlProps ; const TargetRect : TRect )
        procedure Render ( RenderProps : TIpHtmlProps )
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Dir : TIpHtmlDirection read FDir write FDir
        property Lang : string read FLang write FLang
        property Version : string read FVersion write FVersion

    { cannot be moved to IpHtmlNodes, used by TIpHtml directly }
    TIpHtmlNodeTITLE = class ( TIpHtmlNodeNv ):
        private
        FTitle : string
        public
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Title : string read FTitle write FTitle

    { TIpHtmlNodeBODY }

    TIpHtmlNodeBODY = class ( TIpHtmlNodeBlock ):
        private
        FLink : TColor
        FVLink : TColor
        FALink : TColor
        procedure SetAlink ( const Value : TColor )
        procedure SetLink ( const Value : TColor )
        procedure SetVlink ( const Value : TColor )
        protected
        FBGPicture : TPicture
        public
        constructor Create ( ParentNode : TIpHtmlNode )
        destructor Destroy; override;
        procedure ImageChange ( NewPicture : TPicture ); override;
        procedure LoadAndApplyCSSProps; override;
        procedure Render ( RenderProps : TIpHtmlProps ); override;
        property BgPicture : TPicture read FBgPicture
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property ALink : TColor read Falink write SetAlink
        property Background
        property BgColor
        property Link : TColor read FLink write SetLink
        property VLink : TColor read FVLink write SetVlink

    TIpHtmlNodeFRAMESET = class ( TIpHtmlNodeCore ):
        private
        FCols : TIpHtmlMultiLengthList
        FRows : TIpHtmlMultiLengthList
        public
        destructor Destroy; override;
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Cols : TIpHtmlMultiLengthList read FCols write FCols
        property Rows : TIpHtmlMultiLengthList read FRows write FRows
        property ClassID
        property ID
        property Title

    TIpHtmlFrame = class

    TIpHtmlNodeIFRAME = class ( TIpHtmlNodeControl ):
        private
        FAlign : TIpHtmlAlign
        FFrameBorder : Integer
        FHeight : TIpHtmlLength
        FLongDesc : string
        FMarginHeight : Integer
        FMarginWidth : Integer
        FName : string
        FScrolling : TIpHtmlFrameScrolling
        FSrc : string
        FWidth : TIpHtmlLength
        FFrame : TIpHtmlFrame
        procedure SetFrameBorder ( const Value : Integer )
        procedure SetMarginHeight ( const Value : Integer )
        procedure SetMarginWidth ( const Value : Integer )
        procedure SetScrolling ( const Value : TIpHtmlFrameScrolling )
        protected
        procedure SetAlign ( const Value : TIpHtmlAlign ); override;
        procedure CreateControl ( Parent : TWinControl ); override;
        public
        destructor Destroy; override;
        procedure AddValues ( NameList , ValueList : TStringList ); override;
        procedure Reset; override;
        function Successful : Boolean; override;
        procedure WidthChanged ( Sender : TObject )
        {$IFDEF HTML_RTTI}
        published
        {$ENDIF}
        property Align : TIpHtmlAlign read FAlign write SetAlign
        property Frame : TIpHtmlFrame read FFrame
        property FrameBorder : Integer read FFrameBorder write SetFrameBorder
        property Height : TIpHtmlLength read FHeight write FHeight
        property LongDesc : string read FLongDesc write FLongDesc
        property MarginHeight : Integer read FMarginHeight write SetMarginHeight
        property MarginWidth : Integer read FMarginWidth write SetMarginWidth
        property Name : string read FName write FName
        property Scrolling : TIpHtmlFrameScrolling read FScrolling write SetScrolling
        property Src : string read FSrc write FSrc
        property Width : TIpHtmlLength read FWidth write FWidth

    TInvalidateEvent = procedure ( Sender : TIpHtml ; const Rect : TRect ) of object

    TIpHtmlBasicParser = class:
        public
        function Execute : Boolean; virtual; abstract;
        function FindAttribute ( const AttrNameSet : TIpHtmlAttributesSet ) : string; virtual; abstract;

    TWriteCharProvider = procedure ( C : AnsiChar ) of object

    TIpHtmlDataGetImageEvent = procedure ( Sender : TIpHtmlNode ; const URL : string ; var Picture : TPicture ) of object

    TIpHtmlScrollEvent = procedure ( Sender : TIpHtml ; const R : TRect ; ShowAtTop : Boolean ) of object

    TGetEvent = procedure ( Sender : TIpHtml ; const URL : string ) of object

    TPostEvent = procedure ( Sender : TIpHtml ; const URL : string ; FormData : TIpFormDataEntity ) of object

    TIFrameCreateEvent = procedure ( Sender : TIpHtml ; Parent : TWinControl ; Frame : TIpHtmlNodeIFRAME ; var Control : TWinControl ) of object

    TURLCheckEvent = procedure ( Sender : TIpHtml ; const URL : string ; var Visited : Boolean ) of object

    TReportURLEvent = procedure ( Sender : TIpHtml ; const URL : string ) of object

    TIpHtmlRectListEntry = record:
        Rect : TRect
        Element : PIpHtmlElement
        Block : TIpHtmlNodeBlock
    PIpHtmlRectListEntry = ^ TIpHtmlRectListEntry

    TControlEvent = procedure ( Sender : TIpHtml ; Node : TIpHtmlNodeControl ) of object

    TControlEvent2 = procedure ( Sender : TIpHtml ; Node : TIpHtmlNodeControl ; var cancel : boolean ) of object

    TIpHtml = class:
        private
        FHotNode : TIpHtmlNode
        FCurElement : PIpHtmlElement
        FHotPoint : TPoint
        FMouseLastPoint : TPoint
        FOnInvalidateRect : TInvalidateEvent
        FTarget : TCanvas
        FVLinkColor : TColor
        FLinkColor : TColor
        FALinkColor : TColor
        FTextColor : TColor
        FBgColor : TColor
        FFontQuality : TFontQuality
        FFactBAParag : Real
        FHasFrames : Boolean
        FLinksUnderlined : Boolean
        FOnGetImageX : TIpHtmlDataGetImageEvent
        FOnScroll : TIpHtmlScrollEvent
        FOnInvalidateSize : TNotifyEvent
        FOnGet : TGetEvent
        FOnPost : TPostEvent
        FOnIFrameCreate : TIFrameCreateEvent
        FOnURLCheck : TURLCheckEvent
        FOnReportURL : TReportURLEvent
        FControlClick : TControlEvent
        FControlClick2 : TControlEvent2
        FControlOnEditingDone : TControlEvent
        FControlOnChange : TControlEvent
        FControlCreate : TControlEvent
        FCurFrameSet : TIpHtmlNodeFRAMESET
        FCanPaint : Boolean
        FMarginHeight : Integer
        FMarginWidth : Integer
        FRenderDev : TIpHtmlRenderDevice
        FCSS : TCSSGlobalProps
        FDocCharset : string
        FTabList : TIpHtmlTabList
        FNeedResize : Boolean
        FParser : TIpHtmlBasicParser
        protected
        CharStream : TStream
        FHtml : TIpHtmlNodeHtml
        FFlagErrors : Boolean
        FPageRect : TRect
        FClientRect : TRect
        {the coordinates of the paint rectangle}
        FPageViewRect : TRect
        {the current section of the page}
        FPageViewBottom : Integer
        {the lower end of the page, may be different from PageViewRect.Bottom }
        FPageViewTop : Integer
        { the upper end of the page }
        DefaultProps : TIpHtmlProps
        FBody : TIpHtmlNodeBODY
        FTitleNode : TIpHtmlNodeTITLE
        FDataProvider : TIpAbstractHtmlDataProvider
        IdList : TStringList
        GifQueue : TFPList
        PaintBufferBitmap : TBitmap
        PaintBuffer : TCanvas
        Destroying : Boolean
        FAllSelected : Boolean
        RectList : TFPList
        FStartSel , FEndSel : TPoint
        ElementPool : TIpHtmlPoolManager
        FCurURL : string
        RenderCanvas : TCanvas
        FPageHeight : Integer
        FFixedTypeface : string
        FDefaultTypeFace : string
        FDefaultFontSize : integer
        procedure ResetCanvasData
        procedure ResetWordLists
        procedure ResetBlocks ( Node : TIpHtmlNode )
        procedure ResetImages ( Node : TIpHtmlNode )
        procedure ResetElementMetrics ( P : Pointer )
        function CheckKnownURL ( URL : string ) : boolean
        procedure ReportReference ( URL : string )
        procedure PaintSelection
        function FindAttribute ( const AttrNameSet : TIpHtmlAttributesSet ) : string
        procedure Parse
        procedure SetDefaultProps
        procedure MakeVisible ( const R : TRect ; ShowAtTop : Boolean = True )
        procedure InvalidateSize
        procedure ClearGifQueue
        procedure StartGifPaint ( Target : TCanvas )
        procedure ClearAreaLists
        procedure BuildAreaList
        procedure ClearRectList
        procedure CreateIFrame ( Parent : TWinControl ; Frame : TIpHtmlNodeIFRAME ; var Control : TWinControl )
        procedure FinalizeRecs ( P : Pointer )
        procedure AddWordEntry ( const Value : string ; Props : TIpHtmlProps ; Owner : TIpHtmlNode )
        function FindElement ( const Name : string ) : TIpHtmlNode
        function FindElementId ( const Id : String ) : TIpHtmlNode
        procedure Clear
        {clear any contents}
        procedure Home
        function GetPageRect ( TargetCanvas : TCanvas ; Width , Height : Integer ) : TRect
        // computes the layout for this Canvas
        procedure MouseMove ( Pt : TPoint )
        procedure DeselectAllItems ( Item : Pointer )
        procedure SetSelection ( StartPoint , EndPoint : TPoint )
        function HaveSelection : Boolean
        procedure CopyToClipboard
        procedure ReportReferences ( Node : TIpHtmlNode )
        procedure RequestImageNodes ( Node : TIpHtmlNode )
        procedure SelectAll
        procedure DeselectAll
        property HotNode : TIpHtmlNode read FHotNode
        property CurElement : PIpHtmlElement read FCurElement write FCurElement
        property HotPoint : TPoint read FHotPoint
        property OnInvalidateRect : TInvalidateEvent read FOnInvalidateRect write FOnInvalidateRect
        property TextColor : TColor read FTextColor write FTextColor
        property LinkColor : TColor read FLinkColor write FLinkColor
        property VLinkColor : TColor read FVLinkColor write FVLinkColor
        property ALinkColor : TColor read FALinkColor write FALinkColor
        property BgColor : TColor read FBgColor write FBgColor
        property HasFrames : Boolean read FHasFrames
        property OnGetImageX : TIpHtmlDataGetImageEvent read FOnGetImageX write FOnGetImageX
        property OnScroll : TIpHtmlScrollEvent read FOnScroll write FOnScroll
        property OnInvalidateSize : TNotifyEvent read FOnInvalidateSize write FOnInvalidateSize
        property OnGet : TGetEvent read FOnGet write FOnGet
        property OnPost : TPostEvent read FOnPost write FOnPost
        property OnIFrameCreate : TIFrameCreateEvent read FOnIFrameCreate write FOnIFrameCreate
        property OnURLCheck : TURLCheckEvent read FOnURLCheck write FOnURLCheck
        property OnReportURL : TReportURLEvent read FOnReportURL write FOnReportURL
        property OnControlClick : TControlEvent read FControlClick write FControlClick
        property OnControlClick2 : TControlEvent2 read FControlClick2 write FControlClick2
        property OnControlEditingDone : TControlEvent read FControlOnEditingDone write FControlOnEditingDone
        property OnControlChange : TControlEvent read FControlOnChange write FControlOnChange
        property OnControlCreate : TControlEvent read FControlCreate write FControlCreate
        property CanPaint : Boolean read FCanPaint
        property MarginWidth : Integer read FMarginWidth write FMarginWidth default 20
        property MarginHeight : Integer read FMarginHeight write FMarginHeight default 20
        function GetSelectionBlocks ( out StartSelIndex , EndSelIndex : Integer ) : boolean
        function getControlCount : integer
        function getControl ( i : integer ) : TIpHtmlNode
        public
        ControlParent : TWinControl
        DoneLoading : Boolean
        SoftLF , HardLF , SoftHyphen , HardLFClearLeft , HardLFClearRight , HardLFClearBoth : PIpHtmlElement
        LIndent , LOutdent : PIpHtmlElement
        AnchorList : TFPList
        AreaList : TFPList
        ControlList : TFPList
        MapList : TFPList
        NameList : TStringList
        PropACache : TIpHtmlPropsAList
        PropBCache : TIpHtmlPropsBList
        MapImgList : TFPList
        DefaultImage : TPicture
        {$IFDEF UseGifImageUnit}
        GifImages : TFPList ; {$ELSE} AnimationFrames : TFPList
        {$ENDIF}
        public
        constructor Create
        destructor Destroy; override;
        procedure AddGifQueue ( Graphic : TGraphic ; const R : TRect )
        procedure AddRect ( const R : TRect ; AElement : PIpHtmlElement ; ABlock : TIpHtmlNodeBlock )
        procedure AddWord ( Value : string ; Props : TIpHtmlProps ; Owner : TIpHtmlNode )
        function BuildStandardEntry ( EType : TElementType ) : PIpHtmlElement
        function BuildLinefeedEntry ( EType : TElementType ; AHeight : Integer ) : PIpHtmlElement
        function BuildPath ( const Ext : string ) : string
        procedure ClearAreaList
        procedure ControlCreate ( Sender : TIpHtmlNodeControl )
        procedure ControlClick ( Sender : TIpHtmlNodeControl )
        procedure ControlClick2 ( Sender : TIpHtmlNodeControl ; var cancel : boolean )
        procedure ControlOnChange ( Sender : TIpHtmlNodeControl )
        procedure ControlOnEditingDone ( Sender : TIpHtmlNodeControl )
        procedure DoGetImage ( Sender : TIpHtmlNode ; const URL : string ; var Picture : TPicture )
        procedure FixMissingBodyTag
        procedure Get ( const URL : string )
        procedure InvalidateRect ( R : TRect )
        function LinkVisited ( const URL : string ) : Boolean
        property LinksUnderlined : Boolean read FLinksUnderlined write FLinksUnderlined
        procedure LoadFromStream ( S : TStream )
        function NewElement ( EType : TElementType ; Own : TIpHtmlNode ) : PIpHtmlElement
        function PagePtToScreen ( const Pt : TPoint ) : TPoint
        function PageRectToScreen ( const Rect : TRect ; var ScreenRect : TRect ) : Boolean
        procedure Post ( const URL : string ; FormData : TIpFormDataEntity )
        procedure Render ( TargetCanvas : TCanvas ; TargetPageRect : TRect ; UsePaintBuffer : Boolean ; const TopLeft : TPoint ); overload;
        procedure Render ( TargetCanvas : TCanvas ; TargetPageRect : TRect ; APageTop , APageBottom : Integer ; UsePaintBuffer : Boolean ; const TopLeft : TPoint ); overload;
        {$IFOPT C+}
        procedure CheckImage ( Picture : TPicture )
        {$ENDIF}
        {$IFDEF IP_LAZARUS_DBG}
        procedure DebugChild ( Node : TIpHtmlNode ; const UserData : Pointer )
        procedure DebugAll
        {$ENDIF}
        property AllSelected : Boolean read FAllSelected
        property Body : TIpHtmlNodeBODY read FBody
        property CSS : TCSSGlobalProps read FCSS write FCSS
        property DataProvider : TIpAbstractHtmlDataProvider read FDataProvider
        property FlagErrors : Boolean read FFlagErrors write FFlagErrors
        property FixedTypeface : string read FFixedTypeface write FFixedTypeface
        property DefaultTypeFace : string read FDefaultTypeFace write FDefaultTypeFace
        property DefaultFontSize : integer read FDefaultFontSize write FDefaultFontSize
        property FontQuality : TFontQuality read FFontQuality write FFontQuality
        property HtmlNode : TIpHtmlNodeHtml read FHtml
        property CurUrl : string read FCurUrl
        property TabList : TIpHtmlTabList read FTabList
        property DocCharset : String read FDocCharset
        // Encoding of html text
        property Target : TCanvas read FTarget
        property TitleNode : TIpHtmlNodeTITLE read FTitleNode
        property PageHeight : Integer read FPageHeight
        property PageViewRect : TRect read FPageViewRect
        property PageViewBottom : Integer read FPageViewBottom
        property PageViewTop : Integer read FPageViewTop
        property ClientRect : TRect read FClientRect
        property ControlsCount : integer read getControlCount
        property Controls [ i : integer ] : TIpHtmlNode read getControl
        property FrameSet : TIpHtmlNodeFRAMESET read FCurFrameSet
        property FactBAParag : Real read FFactBAParag write FFactBAParag
        property MouseLastPoint : TPoint read FMouseLastPoint
        property RenderDevice : TIpHtmlRenderDevice read FRenderDev
        property NeedResize : Boolean read FNeedResize write FNeedResize

    TIpHtmlInternalPanel = class

    TIpHtmlScrollBar = class:
        private
        FKind : TScrollBarKind
        FIncrement : TScrollBarInc
        FPosition : Integer
        FRange : Integer
        FTracking : Boolean
        FVisible : Boolean
        procedure SetPosition ( Value : Integer )
        procedure SetVisible ( Value : Boolean )
        protected
        FControl : TIpHtmlInternalPanel
        FPageIncrement : TScrollbarInc
        FCalcRange : Integer
        FUpdateNeeded : Boolean
        procedure CalcAutoRange
        function ControlSize ( ControlSB , AssumeSB : Boolean ) : Integer
        procedure DoSetRange ( Value : Integer )
        function NeedsScrollBarVisible : Boolean
        procedure ScrollMessage ( var Msg : TLMScroll )
        procedure Update ( ControlSB , AssumeSB : Boolean )
        public
        constructor Create ( AControl : TIpHtmlInternalPanel ; AKind : TScrollBarKind )
        property Kind : TScrollBarKind read FKind
        property Increment : TScrollBarInc read FIncrement write FIncrement stored False default 8
        property Position : Integer read FPosition write SetPosition default 0
        {write SetRange stored IsRangeStored default 0}
        property Range : Integer read FRange
        property Tracking : Boolean read FTracking write FTracking default False
        property Visible : Boolean read FVisible write SetVisible default True

    TIpHtmlCustomPanel = class

    { TIpHtmlInternalPanel }

    TIpHtmlInternalPanel = class ( TCustomControl ):
        private
        FHyper : TIpHtml
        FPageRect : TRect
        FPageRectValid : boolean
        FAutoScroll : Boolean
        FOnHotChange : TNotifyEvent
        FOnCurElementChange : TNotifyEvent
        FOnHotClick : TNotifyEvent
        FOnClick : TNotifyEvent
        function GetPageRect : TRect
        procedure SetHtml ( const Value : TIpHtml )
        procedure SetPageRect ( const Value : TRect )
        protected
        FUpdatingScrollbars : Boolean
        {$IFDEF Html_Print}
        InPrint : Integer
        {$ENDIF}
        SettingPageRect : Boolean
        FPaintingLock : Integer
        MouseDownX , MouseDownY : Integer
        HaveSelection , MouseIsDown , NewSelection : Boolean
        SelStart , SelEnd : TPoint
        HintWindow : THintWindow
        CurHint : string
        HintX , HintY : Integer
        HintShownHere : Boolean
        Printed : Boolean
        procedure UpdateScrollBars
        procedure ClearSelection
        procedure SetSelection
        procedure ScrollPtInView ( P : TPoint )
        procedure ShowHintNow ( const NewHint : string )
        procedure CreateParams ( var Params : TCreateParams ); override;
        procedure Paint; override;
        procedure WMHScroll ( var Message : TLMHScroll ); message LM_HSCROLL;
        procedure WMVScroll ( var Message : TLMVScroll ); message LM_VSCROLL;
        procedure AsyncHotInvoke ( data : ptrint )

        procedure MouseMove ( Shift : TShiftState ; X , Y : Integer ); override;
        procedure MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ); override;
        procedure MouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ); override;
        procedure MouseLeave; override;
        procedure KeyDown ( var Key : Word ; Shift : TShiftState ); override;
        function DoMouseWheel ( Shift : TShiftState ; WheelDelta : Integer ; MousePos : TPoint ) : Boolean; override;
        procedure DoHotChange
        procedure DoCurElementChange
        procedure DoHotInvoke
        procedure DoClick
        procedure DoOnResize; override;
        procedure ScrollInView ( R : TRect )
        procedure ScrollInViewRaw ( R : TRect )
        function PagePtToScreen ( const Pt : TPoint ) : TPoint
        procedure WMEraseBkgnd ( var Message : TWmEraseBkgnd ); message WM_ERASEBKGND;
        procedure HideHint
        function HtmlPanel : TIpHtmlCustomPanel
        {$IFDEF Html_Print}
        procedure BeginPrint
        procedure ResetPrint
        procedure EndPrint
        {$ENDIF}
        public
        ViewTop , ViewLeft : Integer
        HScroll , VScroll : TIpHtmlScrollBar
        {$IFDEF Html_Print}
        PrintPageRect : TRect ; PrintWidth , PrintHeight : Integer ; PrintTopLeft : TPoint ; PageCount : Integer
        function PreviewAntiAliasingMode : TAntiAliasingMode
        {$ENDIF}
        procedure InvalidateSize
        property Hyper : TIpHtml read FHyper write SetHtml
        property PageRect : TRect read GetPageRect write SetPageRect
        constructor Create ( AOwner : TComponent ); override;
        property AutoScroll : Boolean read FAutoScroll write FAutoScroll
        property OnHotChange : TNotifyEvent read FOnHotChange write FOnHotChange
        property OnCurElementChange : TNotifyEvent read FOnCurElementChange write FOnCurElementChange
        property OnHotClick : TNotifyEvent read FOnHotClick write FOnHotClick
        property OnClick : TNotifyEvent read FOnClick write FOnClick
        destructor Destroy; override;
        procedure ScrollRequest ( Sender : TIpHtml ; const R : TRect ; ShowAtTop : Boolean = True )
        {$IFDEF Html_Print}
        function GetPrintPageCount : Integer
        procedure PrintPages ( FromPage , ToPage : Integer )
        procedure PrintPreview
        function SelectPrinterDlg : boolean
        {$ENDIF}
        procedure EraseBackground ( DC : HDC ); override;

    { TIpAbstractHtmlDataProvider }

    TIpAbstractHtmlDataProvider = class ( TIpBaseComponent ):
        protected
        function DoGetHtmlStream ( const URL : string ; PostData : TIpFormDataEntity ) : TStream; virtual; abstract;
        function DoCheckURL ( const URL : string ; var ContentType : string ) : Boolean; virtual; abstract;
        procedure DoLeave ( Html : TIpHtml ); virtual; abstract;
        procedure DoReference ( const URL : string ); virtual; abstract;
        procedure DoGetImage ( Sender : TIpHtmlNode ; const URL : string ; var Picture : TPicture ); virtual; abstract;
        function CanHandle ( const URL : string ) : Boolean; virtual; abstract;
        public
        // The following methods were protected in the original code
        // but had to be made public to cooperate with the TIpHtmlParser.
        { provider assumes ownership of returned TStream and will free it when
      done using it. }
        function BuildURL ( const OldURL , NewURL : string ) : string; virtual; abstract;
        function DoGetStream ( const URL : string ) : TStream; virtual; abstract;

    TIpHtmlEnumerator = procedure ( Document : TIpHtml ) of object

    TIpHtmlFrame = class:
        protected
        FCURURL : string
        FCurAnchor : string
        FViewer : TIpHtmlCustomPanel
        FNoScroll : Boolean
        FFramePanel : TPanel
        Pnl : array [ 0 .. Pred ( IPMAXFRAMES ) ] of TPanel
        FMarginWidth , FMarginHeight : Integer
        FFlagErrors : Boolean
        PostData : TIpFormDataEntity
        FHtml : TIpHtml
        HyperPanel : TIpHtmlInternalPanel
        FFrameCount : Integer
        FFrames : array [ 0 .. Pred ( IPMAXFRAMES ) ] of TIpHtmlFrame
        FDataProvider : TIpAbstractHtmlDataProvider
        FParent : TCustomPanel
        FName : string
        InOpen : Boolean
        procedure InvalidateRect ( Sender : TIpHtml ; const R : TRect )
        procedure FramePanelResize ( Sender : TObject )
        procedure AlignPanels
        procedure InvalidateSize ( Sender : TObject )
        procedure Get ( Sender : TIpHtml ; const URL : string )
        procedure Post ( Sender : TIpHtml ; const URL : string ; FormData : TIpFormDataEntity )
        procedure IFrameCreate ( Sender : TIpHtml ; Parent : TWinControl ; Frame : TIpHtmlNodeIFRAME ; var Control : TWinControl )
        procedure InitHtml
        procedure EnumDocuments ( Enumerator : TIpHtmlEnumerator )
        procedure ControlClick ( Sender : TIpHtml ; Node : TIpHtmlNodeControl )
        procedure ControlClick2 ( Sender : TIpHtml ; Node : TIpHtmlNodeControl ; var cancel : boolean )
        procedure ControlOnChange ( Sender : TIpHtml ; Node : TIpHtmlNodeControl )
        procedure ControlOnEditingDone ( Sender : TIpHtml ; Node : TIpHtmlNodeControl )
        procedure ControlCreate ( Sender : TIpHtml ; Node : TIpHtmlNodeControl )
        procedure OpenRelativeURL ( const URL : string )
        procedure SelectAll
        procedure DeselectAll
        procedure CopyToClipboard
        function HaveSelection : Boolean
        function FindFrame ( const FrameName : string ) : TIpHtmlFrame
        procedure MakeAnchorVisible ( const URL : string )
        function Scroll ( Action : TIpScrollAction ; ADistance : Integer = 100 ) : Boolean
        procedure Home
        function IsExternal ( const URL : string ) : Boolean
        procedure SetHtml ( NewHtml : TIpHtml )
        procedure Stop
        function getFrame ( i : integer ) : TIpHtmlFrame
        procedure InternalFreeFrames
        procedure InternalCreateFrames
        procedure RemoveDataProvider
        public
        constructor Create ( Viewer : TIpHtmlCustomPanel ; Parent : TCustomPanel ; DataProvider : TIpAbstractHtmlDataProvider ; FlagErrors , NoScroll : Boolean ; MarginWidth , MarginHeight : Integer )
        destructor Destroy; override;
        procedure OpenURL ( const URL : string ; Delayed : Boolean )
        property CurUrl : string read FCurUrl
        property CurAnchor : string read FCurAnchor
        property Html : TIpHtml read FHtml
        property FramePanel : TPanel read FFramePanel
        property Name : string read FName
        property FrameCount : integer read FFrameCount
        property Frames [ i : integer ] : TIpHtmlFrame read getFrame
        property Viewer : TIpHtmlCustomPanel read FViewer

    TIpHtmlCustomScanner = class
    TIpHtmlNVFrame = class:
        protected
        FCURURL : string
        FCurAnchor : string
        FScanner : TIpHtmlCustomScanner
        FFlagErrors : Boolean
        PostData : TIpFormDataEntity
        FHtml : TIpHtml
        FFrameCount : Integer
        FFrames : array [ 0 .. Pred ( IPMAXFRAMES ) ] of TIpHtmlNVFrame
        FDataProvider : TIpAbstractHtmlDataProvider
        FName : string
        procedure InitHtml
        procedure EnumDocuments ( Enumerator : TIpHtmlEnumerator )
        procedure OpenRelativeURL ( const URL : string )
        procedure SelectAll
        procedure CopyToClipboard
        function HaveSelection : Boolean
        function FindFrame ( const FrameName : string ) : TIpHtmlNvFrame
        procedure MakeAnchorVisible ( const URL : string )
        procedure Home
        procedure Stop
        function getFrame ( i : integer ) : TIpHtmlNVFrame
        public
        constructor Create ( Scanner : TIpHtmlCustomScanner ; DataProvider : TIpAbstractHtmlDataProvider ; FlagErrors : Boolean )
        destructor Destroy; override;
        procedure OpenURL ( const URL : string )
        property CurUrl : string read FCurUrl
        property CurAnchor : string read FCurAnchor
        property Html : TIpHtml read FHtml
        property Name : string read FName
        property FrameCount : integer read FFrameCount
        property Frames [ i : integer ] : TIpHtmlNVFrame read getFrame
        property Scanner : TIpHtmlCustomScanner read FScanner

    TIpHtmlControlEvent = procedure ( Sender : TIpHtmlCustomPanel ; Frame : TIpHtmlFrame ; Html : TIpHtml ; Node : TIpHtmlNodeControl ) of object

    TIpHtmlControlEvent2 = procedure ( Sender : TIpHtmlCustomPanel ; Frame : TIpHtmlFrame ; Html : TIpHtml ; Node : TIpHtmlNodeControl ; var cancel : boolean ) of object

    { TIpHtmlCustomPanel }

    TIpHtmlHotURLEvent = procedure ( Sender : TObject ; const URL : String ) of object

    TIpHtmlCustomPanel = class ( TCustomPanel ):
        private
        FHotChange : TNotifyEvent
        FHotClick : TNotifyEvent
        FHotURLEvent : TIpHtmlHotURLEvent
        FControlClick : TIpHtmlControlEvent
        FControlClick2 : TIpHtmlControlEvent2
        FControlOnEditingDone : TIpHtmlControlEvent
        FControlOnChange : TIpHtmlControlEvent
        FControlCreate : TIpHtmlControlEvent
        FCurElementChange : TNotifyEvent
        FDocumentOpen : TNotifyEvent
        FAllowTextSelect : Boolean
        FCurElement : PIpHtmlElement
        FPrintSettings : TIpHtmlPrintSettings
        FFactBAParag : Real
        FFontQuality : TFontQuality
        FWantTabs : Boolean
        FScrollDist : Integer
        FUsePaintBuffer : Boolean
        procedure SetDataProvider ( const AValue : TIpAbstractHtmlDataProvider )
        procedure SetFactBAParag ( const Value : Real )
        function FactBAParagNotIs1 : Boolean
        function GetVScrollPos : Integer
        procedure SetVScrollPos ( const Value : Integer )
        procedure SetFontQuality ( const AValue : TFontQuality )
        protected
        FFlagErrors : Boolean
        FFixedTypeface : string
        FDefaultTypeFace : string
        FDefaultFontSize : integer
        FHotURL : string
        FDataProvider : TIpAbstractHtmlDataProvider
        URLStack : TStringList
        TargetStack : TStringList
        Stp : Integer
        VisitedList : TStringMap
        FVLinkColor : TColor
        FLinkColor : TColor
        FALinkColor : TColor
        FTextColor : TColor
        FBgColor : TColor
        FLinksUnderlined : Boolean
        FShowHints : Boolean
        FMarginHeight : Integer
        FMarginWidth : Integer
        FMasterFrame : TIpHtmlFrame
        FHotNode : TIpHtmlNode
        GetURL : string
        PostURL : string
        PostData : TIpFormDataEntity
        procedure Push ( const Target , URL : string )
        function GetTitle : string
        procedure InternalOpenURL ( const Target , HRef : string )
        procedure URLCheck ( Sender : TIpHtml ; const URL : string ; var Visited : Boolean )
        procedure ReportURL ( Sender : TIpHtml ; const URL : string )
        procedure Paint; override;
        procedure HotChange ( Sender : TObject )
        procedure CurElementChange ( Sender : TObject )
        procedure HotClick ( Sender : TObject )
        procedure ClientClick ( Sender : TObject )
        procedure DoHotChange
        procedure DoHotClick
        procedure DoOnMouseWheel ( Shift : TShiftState ; Delta , XPos , YPos : SmallInt )
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        procedure WMGetDlgCode ( var Msg : TMessage ); message WM_GETDLGCODE;
        procedure WMEraseBkgnd ( var Message : TWmEraseBkgnd ); message WM_ERASEBKGND;
        procedure CMIpHttpGetRequest ( var Message : TMessage ); message CM_IpHttpGetRequest;
        procedure ControlClick ( pFrame : TIpHtmlFrame ; pHtml : TIpHtml ; pNode : TIpHtmlNodeControl )
        procedure ControlClick2 ( pFrame : TIpHtmlFrame ; pHtml : TIpHtml ; pNode : TIpHtmlNodeControl ; var pCancel : boolean )
        procedure ControlOnChange ( pFrame : TIpHtmlFrame ; pHtml : TIpHtml ; pNode : TIpHtmlNodeControl )
        procedure ControlOnEditingdone ( pFrame : TIpHtmlFrame ; pHtml : TIpHtml ; pNode : TIpHtmlNodeControl )
        procedure ControlCreate ( pFrame : TIpHtmlFrame ; pHtml : TIpHtml ; pNode : TIpHtmlNodeControl )
        function GetVersion : string
        function GetCurUrl : string
        procedure SetVersion ( const Value : string )
        procedure SetDefaultTypeFace ( const Value : string )
        procedure SetDefaultFontSize ( const Value : integer )
        procedure CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ); override;
        property UsePaintBuffer : Boolean read FUsePaintBuffer write FUsePaintBuffer default true
        public
        {$IFDEF Html_Print}
        function GetPrintPageCount : Integer
        {$ENDIF}
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure EraseBackground ( DC : HDC ); override;
        procedure CopyToClipboard
        procedure EnumDocuments ( Enumerator : TIpHtmlEnumerator )
        procedure GoBack
        function canGoBack : boolean
        procedure GoForward
        function canGoForward : boolean
        function HaveSelection : Boolean
        property MasterFrame : TIpHtmlFrame read FMasterFrame
        property HotNode : TIpHtmlNode read FHotNode
        function IsURLHtml ( const URL : string ) : Boolean
        procedure MakeAnchorVisible ( const Name : string )
        procedure OpenURL ( const URL : string )
        function Scroll ( Action : TIpScrollAction ; ADistance : Integer = 100 ) : Boolean
        procedure SelectAll
        procedure DeselectAll
        procedure SetHtml ( NewHtml : TIpHtml )
        procedure SetHtmlFromFile ( const AFileName : String )
        procedure SetHtmlFromStr ( NewHtml : string )
        procedure SetHtmlFromStream ( NewHtml : TStream )
        procedure Stop
        {$IFDEF Html_Print}
        procedure Print ( FromPg , ToPg : LongInt )
        procedure PrintPreview
        {$ENDIF}
        function GetContentSize : TSize

        property VScrollPos : Integer read GetVScrollPos write SetVScrollPos
        property BgColor : TColor read FBgColor write FBgColor default clWhite
        property ALinkColor : TColor read FALinkColor write FALinkColor default clRed
        property AllowTextSelect : Boolean read FAllowTextSelect write FAllowTextSelect default True
        property CurElement : PIpHtmlElement read FCurElement
        property DataProvider : TIpAbstractHtmlDataProvider read FDataProvider write SetDataProvider
        property FactBAParag : Real read FFactBAParag write SetFactBAParag stored FactBAParagNotIs1
        property FlagErrors : Boolean read FFlagErrors write FFlagErrors
        property FixedTypeface : string read FFixedTypeface write FFixedTypeface
        property DefaultTypeFace : string read FDefaultTypeFace write SetDefaultTypeFace
        property DefaultFontSize : integer read FDefaultFontSize write SetDefaultFontSize
        property FontQuality : TFontQuality read FFontQuality write SetFontQuality default fqDefault
        property HotURL : string read FHotURL
        property LinkColor : TColor read FLinkColor write FLinkColor default clBlue
        property LinksUnderlined : Boolean read FLinksUnderlined write FLinksUnderlined default DEFAULT_LINKS_UNDERLINED
        property MarginHeight : Integer read FMarginHeight write FMarginHeight default 10
        property MarginWidth : Integer read FMarginWidth write FMarginWidth default 10
        property PrintSettings : TIpHtmlPrintSettings read FPrintSettings write FPrintSettings
        property ScrollDist : Integer read FScrollDist write FScrollDist default 100
        property ShowHints : Boolean read FShowHints write FShowHints default True
        property TextColor : TColor read FTextColor write FTextColor default clBlack
        property Title : string read GetTitle
        property VLinkColor : TColor read FVLinkColor write FVLinkColor default clMaroon

        property OnControlClick : TIpHtmlControlEvent read FControlClick write FControlClick
        property OnControlClick2 : TIpHtmlControlEvent2 read FControlClick2 write FControlClick2
        property OnControlEditingDone : TIpHtmlControlEvent read FControlOnEditingDone write FControlOnEditingDone
        property OnControlChange : TIpHtmlControlEvent read FControlOnChange write FControlOnChange
        property OnControlCreate : TIpHtmlControlEvent read FControlCreate write FControlCreate
        property OnCurElementChange : TNotifyEvent read FCurElementChange write FCurElementChange
        property OnDocumentOpen : TNotifyEvent read FDocumentOpen write FDocumentOpen
        property OnHotChange : TNotifyEvent read FHotChange write FHotChange
        property OnHotClick : TNotifyEvent read FHotClick write FHotClick
        property OnHotURL : TIpHtmlHotURLEvent read FHotURLEvent write FHotURLEvent
        property CurURL : string read GetCurUrl
        property WantTabs : Boolean read FWantTabs write FWantTabs default True
        published
        property Version : string read GetVersion write SetVersion stored False

    TIpHtmlPanel = class ( TIpHtmlCustomPanel ):
        published
        property Align
        property ALinkColor
        property AllowTextSelect
        property Anchors
        property BgColor
        property BorderSpacing
        property BorderWidth
        property BorderStyle
        property Constraints
        property DataProvider
        property Enabled
        property FixedTypeface
        property FontQuality
        property DefaultTypeFace
        property DefaultFontSize
        property FactBAParag
        property FlagErrors
        property LinkColor
        property LinksUnderlined
        property MarginHeight
        property MarginWidth
        property PopupMenu
        property PrintSettings
        property ScrollDist
        property ShowHints
        property TabOrder
        property TabStop
        property TextColor
        property UsePaintBuffer
        property Visible
        property VLinkColor
        property WantTabs
        property OnClick
        property OnConstrainedResize
        property OnContextPopup
        property OnControlClick
        property OnControlClick2
        property OnControlChange
        property OnControlEditingDone
        property OnControlCreate
        property OnCurElementChange
        property OnDocumentOpen
        property OnEnter
        property OnExit
        property OnHotChange
        property OnHotClick
        property OnHotURL

    TIpHtmlCustomScanner = class ( TComponent ):
        private
        FDataProvider : TIpAbstractHtmlDataProvider
        FFlagErrors : Boolean
        function GetTitle : string
        function GetVersion : string
        procedure SetVersion ( const Value : string )
        protected
        URLStack : TStringList
        TargetStack : TStringList
        Stp : Integer
        FCurURL : string
        FMasterFrame : TIpHtmlNVFrame
        procedure Push ( const Target , URL : string )
        procedure InternalOpenURL ( const Target , HRef : string )
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure EnumDocuments ( Enumerator : TIpHtmlEnumerator )
        function IsURLHtml ( const URL : string ) : Boolean
        procedure OpenURL ( const URL : string )
        procedure Stop

        property MasterFrame : TIpHtmlNVFrame read FMasterFrame
        property DataProvider : TIpAbstractHtmlDataProvider read FDataProvider write FDataProvider
        property FlagErrors : Boolean read FFlagErrors write FFlagErrors
        property Title : string read GetTitle
        property CurUrl : string read FCurUrl
        published
        property Version : string read GetVersion write SetVersion stored False

    TIpHtmlScanner = class ( TIpHtmlCustomScanner ):
        published
        property DataProvider
        property FlagErrors

    TIdFindNodeCriteria = function ( ACurrNode : TIpHtmlNodeCore ; const AParamStr : string ) : Boolean

var
    // LayouterClass is initialized by the layout unit.
    BlockLayouterClass : TIpHtmlBaseLayouterClass
    TableElemLayouterClass : TIpHtmlBaseLayouterClass
    TableLayouterClass : TIpHtmlBaseTableLayouterClass

function SizeRec ( cx , cy : Integer ) : TSize
function StdIndent : Integer
procedure SetWordRect ( Element : PIpHtmlElement ; const Value : TRect )
function CalcMultiLength ( const List : TIpHtmlMultiLengthList ; Avail : Integer ; var Sections : Integer ) : TIntArr
//function GetAlignmentForStr(str: string; pDefault: TIpHtmlAlign = haDefault): TIpHtmlAlign;
procedure TrimFormatting ( const S : string ; Target : PAnsiChar ; PreFormatted : Boolean = False )
function dbgs ( et : TElementType ) : string; overload;
function GetNextSiblingNode ( ANode : TIpHtmlNode ) : TIpHtmlNode
function GetPrevSiblingNode ( ANode : TIpHtmlNode ) : TIpHtmlNode
function GetParentNodeOfClass ( ANode : TIpHtmlNode ; AClass : TIpHtmlNodeClass ) : TIpHtmlNode
function FindNode ( ANode : TIpHtmlNode ; ACriteria : TIdFindNodeCriteria ; const AParamStr : string ) : TIpHtmlNodeCore
function FindNodeByElemId ( ANode : TIpHtmlNode ; const AElemId : string ) : TIpHtmlNodeCore
function FindNodeByElemClass ( ANode : TIpHtmlNode ; const AElemClass : string ) : TIpHtmlNodeCore

procedure Register

implementation

// ipHtmlBlockLayout and ipHtmlTableLayout should not be needed here but
// the initialization section is not called otherwise.
uses {$IFDEF Html_Print} Printers , PrintersDlgs , IpHtmlPv , {$ENDIF} ipHtmlNodes , ipHtmlParser , ipHtmlBlockLayout , ipHtmlTableLayout

{$R *.res}

var
    FlatSB_GetScrollInfo : function ( hWnd : HWND ; BarFlag : Integer ; var ScrollInfo : TScrollInfo ) : BOOL
    stdcall
    FlatSB_GetScrollPos : function ( hWnd : HWND ; nBar : Integer ) : Integer
    stdcall
    FlatSB_SetScrollPos : function ( hWnd : HWND ; nBar , nPos : Integer ; bRedraw : BOOL ) : Integer
    stdcall
    FlatSB_SetScrollProp : function ( p1 : HWND ; index : Integer ; newValue : Integer ; p4 : Bool ) : Bool
    stdcall
    FlatSB_SetScrollInfo : function ( hWnd : HWND ; BarFlag : Integer ; const ScrollInfo : TScrollInfo ; Redraw : BOOL ) : Integer
    stdcall

const
    MaxElements = 1024 * 1024
    //  ShyChar = #1; {character used to represent soft-hyphen in strings}
    //  NbspChar = #2; {character used to represent no-break space in strings}
    //  NbspUtf8 = #194#160;  {utf8 code of no-break space character}
    WheelDelta = 8

const
    WSB_PROP_CYVSCROLL = $00000001
    WSB_PROP_CXHSCROLL = $00000002
    WSB_PROP_CYHSCROLL = $00000004
    WSB_PROP_CXVSCROLL = $00000008
    WSB_PROP_CXHTHUMB = $00000010
    WSB_PROP_CYVTHUMB = $00000020
    WSB_PROP_VBKGCOLOR = $00000040
    WSB_PROP_HBKGCOLOR = $00000080
    WSB_PROP_VSTYLE = $00000100
    WSB_PROP_HSTYLE = $00000200
    WSB_PROP_WINSTYLE = $00000400
    WSB_PROP_PALETTE = $00000800
    WSB_PROP_MASK = $00000FFF
    FSB_FLAT_MODE = 2
    FSB_ENCARTA_MODE = 1
    FSB_REGULAR_MODE = 0

    {$IFDEF IP_LAZARUS_DBG}
procedure DumpTIpHtmlProps ( aProps : TIpHtmlProps ):
    var
        propA : TIpHtmlPropAFieldsRec
        propB : TIpHtmlPropBFieldsRec
    if aProps = nil then:
        writeln ( 'TIpHtmlProps is nil' )
        exit
    writeln ( '>>> ' , aProps . FOwner . ClassName , ': ' , dbgs ( @ aProps ) )
    if aProps . PropA <> nil then:
        propA := aProps . PropA . FPropRec
        writeln ( 'PropA >>>:' )
        writeln ( 'BaseFontSize :' , propA . BaseFontSize )
        writeln ( 'FontSize :' , propA . FontSize )
        //writeln('FontStyle :', propA.FontStyle);
        writeln ( 'FontName :' , propA . FontName )

    if aProps . PropB <> nil then:
        propB := aProps . PropB . FPropRec
        writeln ( 'PropB >>>:' )
        writeln ( 'FontBaseline :' , propB . FontBaseline )
        writeln ( 'Alignment :' , Ord ( propB . Alignment ) )
        writeln ( 'FontColor :' , propB . FontColor )
        writeln ( 'VAlignment :' , Ord ( propB . VAlignment ) )
        writeln ( 'LinkColor :' , propB . LinkColor )
        writeln ( 'VLinkColor :' , propB . VLinkColor )
        writeln ( 'ALinkColor :' , propB . ALinkColor )
        writeln ( 'BgColor :' , propB . BgColor )
        writeln ( 'NoBreak :' , propB . NoBreak )

procedure DebugBox ( Canvas : TCanvas ; R : TRect ; cl : TColor ; dbg : boolean = false ):
    var
        OldPenColor : TColor
    OldPenColor := Canvas . Pen . Color
    Canvas . Pen . Color := cl
    Canvas . Moveto ( r . left + ( r . right - r . left ) div 2 , r . top )
    Canvas . Lineto ( r . left + ( r . right - r . left ) div 2 , r . bottom )
    Canvas . MoveTo ( r . Left , r . top + ( r . bottom - r . top ) div 2 )
    Canvas . LineTo ( r . right , r . top + ( r . bottom - r . top ) div 2 )
    if Dbg then:
        DebugLn ( 'DebugBox:R=' , dbgs ( R ) )
    Canvas . Pen . Color := OldPenColor
{$ENDIF}

function dbgs ( et : TElementType ) : string:
    writestr ( Result , et )

function GetNextSiblingNode ( ANode : TIpHtmlNode ) : TIpHtmlNode:
    var
        node : TIpHtmlNode
        parent : TIpHtmlNodeMulti
        i : Integer
    Result := nil
    if ANode = nil then:
        exit
    if ( ANode . FParentNode = nil ) or not ( ANode . ParentNode is TIpHtmlNodeMulti ) then:
        exit
    parent := TIpHtmlNodeMulti ( ANode . FParentNode )
    if parent . ChildCount = 1 then:
        exit
    Result := parent . ChildNode [ parent . ChildCount - 1 ]
    for i := parent . ChildCount - 2 downto 0 do:
        node := parent . ChildNode [ i ]
        if node = ANode then:
            exit
        Result := node
    Result := nil

function GetPrevSiblingNode ( ANode : TIpHtmlNode ) : TIpHtmlNode:
    var
        node : TIpHtmlNode
        parent : TIpHtmlNodeMulti
        i : Integer
    Result := nil
    if ANode = nil then:
        exit
    if ( ANode . FParentNode = nil ) or not ( ANode . ParentNode is TIpHtmlNodeMulti ) then:
        exit
    parent := TIpHtmlNodeMulti ( ANode . FParentNode )
    if parent . ChildCount = 1 then:
        exit
    Result := parent . ChildNode [ 0 ]
    for i := 1 to parent . ChildCount - 1 do:
        node := parent . ChildNode [ i ]
        if node = ANode then:
            exit
        Result := node
    Result := nil

function GetParentNodeOfClass ( ANode : TIpHtmlNode ; AClass : TIpHtmlNodeClass ) : TIpHtmlNode:
    Result := ANode
    while Assigned ( Result ) and not ( Result is AClass ) do:
        Result := Result . FParentNode

function FindNode ( ANode : TIpHtmlNode ; ACriteria : TIdFindNodeCriteria ; const AParamStr : string ) : TIpHtmlNodeCore:
    var
        I : Integer
        VNode : TIpHtmlNodeMulti
        VPrevNode , VNextNode : TIpHtmlNode
    if not Assigned ( ANode ) or not ( ANode is TIpHtmlNodeMulti ) then:
        Exit ( nil )
    VNode := ANode as TIpHtmlNodeMulti
    if VNode . ChildCount < 1 then:
        Exit ( nil )
    for I := 0 to Pred ( VNode . ChildCount ) do:
        VPrevNode := VNode . ChildNode [ I ]
        VNextNode := FindNode ( VPrevNode , ACriteria , AParamStr )
        if not Assigned ( VNextNode ) then:
            VNextNode := VPrevNode
        if VNextNode is TIpHtmlNodeCore then:
            Result := VNextNode as TIpHtmlNodeCore
            if ACriteria ( Result , AParamStr ) then:
                Exit
    Result := nil

function Criteria_FindNodeByElemId ( ACurrNode : TIpHtmlNodeCore ; const AParamStr : string ) : Boolean:
    if ACurrNode . Id = AParamStr then:
        Exit ( True )
    Result := False

function FindNodeByElemId ( ANode : TIpHtmlNode ; const AElemId : string ) : TIpHtmlNodeCore:
    Result := FindNode ( ANode , Criteria_FindNodeByElemId , AElemId )

function Criteria_FindNodeByElemClass ( ACurrNode : TIpHtmlNodeCore ; const AParamStr : string ) : Boolean:
    if ACurrNode . ClassId = AParamStr then:
        Exit ( True )
    Result := False

function FindNodeByElemClass ( ANode : TIpHtmlNode ; const AElemClass : string ) : TIpHtmlNodeCore:
    Result := FindNode ( ANode , Criteria_FindNodeByElemClass , AElemClass )

(*
  procedure TurnSiblingsOff;
  var
    I: Integer;
    Sibling: TControl;
  begin
    if Parent <> nil then
      with Parent do
        for I := 0 to ControlCount - 1 do begin
          Sibling := Controls[I];
          if (Sibling <> Self)
          and (Sibling is THtmlRadioButton)
          and (Sibling.Tag = Self.Tag) then
            with THtmlRadioButton(Sibling) do
              SetChecked(False);
        end;
  end;

begin
  if FChecked <> Value then begin
    FChecked := Value;
    TabStop := Value;
    if HandleAllocated then
      SendMessage(Handle, BM_SETCHECK, Integer(FChecked), 0);
    if Value then begin
      TurnSiblingsOff;
      inherited Changed;
      if not ClicksDisabled then
        Click;
    end;
  end;
end;
*)

{$IFDEF Html_Print}
procedure GetRelativeAspect ( PrinterDC : hDC ):
    var
        ScreenDC : hDC
    ScreenDC := GetDC ( 0 )
    try:
        Aspect := Printer . XDPI / GetDeviceCaps ( ScreenDC , LOGPIXELSX )
    finally:
        ReleaseDC ( 0 , ScreenDC )
{$ENDIF}

constructor TIpHtmlPoolManager . Create ( TheItemSize , MaxItems : DWord ):
    inherited Create ( TheItemSize )
    ClearOnCreate := true

function TIpHtmlPoolManager . NewItm : Pointer:
    Result := NewItem

(*

constructor TIpHtmlPoolManager.Create(ItemSize, MaxItems : DWord);
begin
  InitializeCriticalSection(Critical);
  EnterCriticalSection(Critical);
  try
    InternalSize := ItemSize;
    while 4096 mod InternalSize <> 0 do
      Inc(InternalSize);
    Root := VirtualAlloc(nil, InternalSize * MaxItems,
      MEM_RESERVE, PAGE_NOACCESS);
    NextPage := Root;
    Next := Root;
  finally
    LeaveCriticalSection(Critical);
  end;
  {Top := Pointer(DWord(Root) + InternalSize * MaxItems);}
end;

destructor TIpHtmlPoolManager.Destroy;
begin
  EnterCriticalSection(Critical);
  try
    if Root <> nil then
      VirtualFree(Root, 0, MEM_RELEASE);
    inherited Destroy;
  finally
    LeaveCriticalSection(Critical);
  end;
  DeleteCriticalSection(Critical);
end;

function TIpHtmlPoolManager.NewItm : Pointer;
begin
  EnterCriticalSection(Critical);
  if Next = NextPage then
    Grow;
  Result := Next;
  Inc(DWord(Next), InternalSize);
  LeaveCriticalSection(Critical);
end;

procedure TIpHtmlPoolManager.Grow;
var
  P: Pointer;
begin
  P := VirtualAlloc(NextPage, 4096, MEM_COMMIT, PAGE_READWRITE);
  if P = nil then
    raise Exception.Create('Out of memory');
  Inc(DWord(NextPage),4096);
end;

procedure TIpHtmlPoolManager.EnumerateItems(Method: TIpEnumItemsMethod);
var
  P : Pointer;
begin
  P := Root;
  while DWord(P) < DWord(Next) do begin
    Method(P);
    Inc(DWord(P), InternalSize);
  end;
end;
*)

procedure SetWordRect ( Element : PIpHtmlElement ; const Value : TRect ):
    Element . WordRect2 := Value
    if Element . ElementType = etObject then:
        if ( Value . Left < Value . Right ) and ( Value . Bottom > Value . Top ) and ( Value . Left >= 0 ) and ( Value . Top >= 0 ) then:
            TIpHtmlNodeAlignInline ( Element . Owner ) . SetRect ( Value )

function StdIndent : Integer:
    if ScaleBitmaps and ( Aspect > 0 ) then:
        Result := round ( 16 * Aspect )
    else:
        Result := 16

function SizeRec ( cx , cy : Integer ) : TSize:
    Result . cx := cx
    Result . cy := cy

{ TIpHtmlBaseLayouter }

constructor TIpHtmlBaseLayouter . Create ( AOwner : TIpHtmlNodeCore ):
    inherited Create
    FOwner := AOwner
    FBlockMin := - 1
    FBlockMax := - 1

destructor TIpHtmlBaseLayouter . Destroy:
    inherited Destroy

procedure TIpHtmlBaseLayouter . ClearWordList:
    if FElementQueue <> nil then:
        FElementQueue . Clear

function TIpHtmlBaseLayouter . GetProps : TIpHtmlProps:
    Result := FOwner . Props

procedure TIpHtmlBaseLayouter . IterateParents ( AProc : TIpHtmlNodeIterator ):
    var
        p : TIpHtmlNode
        done : Boolean
    p := FOwner
    //.FParentNode;
    done := false
    while Assigned ( p ) do:
        AProc ( p , Props , done )
        if done then:
            break
        else:
            p := p . FParentNode

procedure TIpHtmlBaseLayouter . ProcessDuplicateLFs:
    var
        i : Integer
        elem : PIpHtmlElement
        prevelem : PIpHtmlElement
    i := pred ( FElementQueue . Count )
    while i > 0 do:
        elem := PIpHtmlElement ( FElementQueue [ i ] )
        prevelem := PIpHtmlElement ( FElementQueue [ i - 1 ] )
        case PIpHtmlElement ( FElementQueue [ i ] ) ^ . ElementType of:
            etSoftLF:
                if ( prevelem . ElementType in [ etHardLF , etSoftLF ] ) then:
                    prevelem . LFHeight := MaxI2 ( prevelem . LFHeight , elem . LFHeight )
                    FElementQueue . Delete ( i )
            etHardLF:
                if ( prevelem . ElementType = etSoftLF ) then:
                    prevelem . LFHeight := MaxI2 ( prevelem . LFHeight , elem . LFHeight )
                    FElementQueue . Delete ( i - 1 )
            // nothing to do for etHardLF
        dec ( i )

procedure TIpHtmlBaseLayouter . RemoveLeadingLFs:
    while ( FElementQueue . Count > 0 ) and ( PIpHtmlElement ( FElementQueue [ 0 ] ) ^ . ElementType in [ etSoftLF , etHardLF ] ) do:
        FElementQueue . Delete ( 0 )

{ TIpHtmlBaseTableLayouter }

constructor TIpHtmlBaseTableLayouter . Create ( AOwner : TIpHtmlNodeCore ):
    inherited Create ( AOwner )
    ResetSize
    FRowSp := TIntArr . Create

destructor TIpHtmlBaseTableLayouter . Destroy:
    FRowSp . Free
    inherited Destroy

procedure TIpHtmlBaseTableLayouter . ResetSize:
    FMin := - 1
    FMax := - 1

{ TIpHtmlNode }

function TIpHtmlNode . GetHint : string:
    Result := ''

constructor TIpHtmlNode . Create ( ParentNode : TIpHtmlNode ):
    inherited Create
    if assigned ( ParentNode ) then:
        if ParentNode is TIpHtmlNodeMulti then:
            TIpHtmlNodeMulti ( ParentNode ) . FChildren . Add ( Self )
        else:
            raise EIpHtmlException . Create ( SHtmlNotContainer )
    FParentNode := ParentNode
    if ParentNode <> nil then:
        FOwner := ParentNode . Owner

destructor TIpHtmlNode . Destroy:
    if ( ( Owner = nil ) or not Owner . Destroying ) and ( FParentNode <> nil ) then:
        TIpHtmlNodeMulti ( FParentNode ) . FChildren . Remove ( Self )

function TIpHtmlNode . PageRectToScreen ( const Rect : TRect ; var ScreenRect : TRect ) : Boolean:
    { -convert coordinates of rect passed in to screen coordinates and
  return false if entire rect is clipped}
    var
        Tmp : TRect
    if ( Rect . Left = 0 ) and ( Rect . Right = 0 ) and ( Rect . Top = 0 ) and ( Rect . Bottom = 0 ) then:
        Result := False
        Exit
    if not IntersectRect ( Tmp , Rect , Owner . FPageViewRect ) then:
        Result := False
        Exit
    ScreenRect := Rect
    with Owner . FPageViewRect do:
        OffsetRect ( ScreenRect , - Left , - Top )
    with Owner . FClientRect do:
        OffsetRect ( ScreenRect , Left , Top )
    if not IntersectRect ( Tmp , ScreenRect , Owner . FClientRect ) then:
        Result := False
        Exit
    Result := True

procedure TIpHtmlNode . ScreenLine ( StartPoint , EndPoint : TPoint ; const Width : Integer ; const Color : TColor ):
    var
        SaveWidth : Integer
        aPen : TPen
        aCanvas : TCanvas
    StartPoint := PagePtToScreen ( StartPoint )
    EndPoint := PagePtToScreen ( EndPoint )
    aCanvas := Owner . Target
    aPen := aCanvas . Pen
    SaveWidth := aPen . Width
    aPen . Width := Width
    aPen . Color := Color
    aCanvas . MoveTo ( StartPoint . x , StartPoint . y )
    aCanvas . LineTo ( EndPoint . x , EndPoint . y )
    aPen . Width := SaveWidth

procedure TIpHtmlNode . ScreenRect ( R : TRect ; const Color : TColor ):
    if PageRectToScreen ( R , R ) then:
        with Owner . Target do:
            Brush . Style := bsSolid
            Brush . Color := Color
            FrameRect ( R )

procedure TIpHtmlNode . ScreenFrame ( R : TRect ; Raised : boolean ):
    var
        SaveWidth : Integer
    procedure DoLine ( X1 , Y1 , X2 , Y2 : Integer ; Clr : TColor ):
        with Owner . Target do:
            Pen . Color := Clr
            Line ( X1 , Y1 , X2 , Y2 )
    if PageRectToScreen ( R , R ) then:
        with Owner . Target do:
            Brush . Style := bsSolid
            SaveWidth := Pen . Width
            Pen . Width := 1
            if Raised then:
                DoLine ( R . Left , R . Top , R . Right - 1 , R . Top , RGB ( 220 , 220 , 220 ) )
                // above
                DoLine ( R . Right - 1 , R . Bottom - 1 , R . Left , R . Bottom - 1 , RGB ( 64 , 64 , 64 ) )
                // below
                DoLine ( R . Left , R . Top , r . Left , R . Bottom - 1 , RGB ( 192 , 192 , 192 ) )
                // Left
                DoLine ( R . Right - 1 , R . Bottom - 1 , R . Right - 1 , R . Top , RGB ( 128 , 128 , 128 ) )
                // Right
            else:
                DoLine ( R . Left , R . Top , R . Right - 1 , R . Top , RGB ( 64 , 64 , 64 ) )
                // above
                DoLine ( R . Right - 1 , R . Bottom - 1 , R . Left , R . Bottom - 1 , RGB ( 220 , 220 , 220 ) )
                // below
                DoLine ( R . Left , R . Top , r . Left , R . Bottom - 1 , RGB ( 128 , 128 , 128 ) )
                // Left
                DoLine ( R . Right - 1 , R . Bottom - 1 , R . Right - 1 , R . Top , RGB ( 192 , 192 , 192 ) )
                // Right
            Pen . Width := SaveWidth

procedure TIpHtmlNode . ScreenPolygon ( Points : array of TPoint ; const Color : TColor ):
    var
        Pt : TPoint
        i : Integer
        SaveColor : TColor
    for i := 0 to High ( Points ) do:
        Pt := PagePtToScreen ( Points [ i ] )
        Points [ i ] := Pt
    with Owner . Target do:
        Pen . Color := Color
        SaveColor := Brush . Color
        Brush . Color := Color
        Polygon ( Points )
        Brush . Color := SaveColor

function TIpHtmlNode . PagePtToScreen ( const Pt : TPoint ) : TPoint:
    {-convert coordinates of point passed in to screen coordinates}
    Result := Pt
    with Owner . FPageViewRect do:
        Dec ( Result . x , Left )
        Dec ( Result . y , Top )
    with Owner . FClientRect do:
        Inc ( Result . x , Left )
        Inc ( Result . y , Top )

procedure TIpHtmlNode . ReportDrawRects ( M : TRectMethod ):

procedure TIpHtmlNode . ReportMapRects ( M : TRectMethod ):

procedure TIpHtmlNode . InvalidateSize:
    if FParentNode = nil then:
        Owner . InvalidateSize
    else:
        FParentNode . InvalidateSize

procedure TIpHtmlNode . EnumChildren ( EnumProc : TIpHtmlNodeEnumProc ; UserData : Pointer ):
    EnumProc ( Self , UserData )

procedure TIpHtmlNode . SubmitRequest:
    if FParentNode <> nil then:
        FParentNode . SubmitRequest

procedure TIpHtmlNode . ResetRequest:
    if FParentNode <> nil then:
        FParentNode . ResetRequest

procedure TIpHtmlNode . ReportCurDrawRects ( Owner : TIpHtmlNode ; M : TRectMethod ):
    if FParentNode <> nil then:
        FParentNode . ReportCurDrawRects ( Owner , M )

procedure TIpHtmlNode . AppendSelection ( var S : string ; var Completed : Boolean ):

procedure TIpHtmlNode . CreateControl ( Parent : TWinControl ):

procedure TIpHtmlNode . Enqueue:

procedure TIpHtmlNode . EnqueueElement ( const Entry : PIpHtmlElement ):

function TIpHtmlNode . ElementQueueIsEmpty : Boolean:
    Result := True

procedure TIpHtmlNode . HideUnmarkedControl:

procedure TIpHtmlNode . ImageChange ( NewPicture : TPicture ):

procedure TIpHtmlNode . Invalidate:

procedure TIpHtmlNode . MakeVisible:

procedure TIpHtmlNode . SetProps ( const RenderProps : TIpHtmlProps ):

procedure TIpHtmlNode . UnmarkControl:

function TIpHtmlNode . GetMargin ( AMargin : TIpHtmlElemMargin ; ADefault : Integer ) : Integer:
    Result := ADefault

{Attribute support code}

function GetPropertyValue ( PI : PPropInfo ; const AObject : TObject ) : string:

    function GetPropType : PTypeInfo:
        Result := PI . PropType

    function GetIntegerProperty : string:
        Result := IntToStr ( GetOrdProp ( AObject , PI ) )

    function GetCharProperty : string:
        Result := Char ( GetOrdProp ( AObject , PI ) )

    function GetEnumProperty : string:
        Result := GetEnumName ( GetPropType , GetOrdProp ( AObject , PI ) )

    function GetFloatProperty : string:
        const
            Precisions : array [ TFloatType ] of Integer = ( 7 , 15 , 18 , 18 , 19 )
        Result := FloatToStrF ( GetFloatProp ( AObject , PI ) , ffGeneral , Precisions [ GetTypeData ( GetPropType ) ^ . FloatType ] , 0 )

    function GetLStringProperty : string:
        Result := GetStrProp ( AObject , PI )

    function GetWCharProperty : string:
        Result := Char ( GetOrdProp ( AObject , PI ) )

    function GetVariantProperty : string:
        Result := VarToStr ( GetVariantProp ( AObject , PI ) )

    function GetStringProperty : string:
        Result := GetStrProp ( AObject , PI )

    type
        TCardinalSet = set of 0 .. SizeOf ( Cardinal ) * 8 - 1

    function GetSetProperty : string:
        var
            TypeInfo : PTypeInfo
            W : Cardinal
            I : Integer
        Result := '['
        W := GetOrdProp ( AObject , PI )
        TypeInfo := GetTypeData ( GetPropType ) ^ . CompType
        for I := 0 to Pred ( sizeof ( Cardinal ) * 8 ) do:
            if I in TCardinalSet ( W ) then:
                if Length ( Result ) <> 1 then:
                    Result := Result + ','
                Result := Result + GetEnumName ( TypeInfo , I )
        Result := Result + ']'

    Result := '??'
    case PI . PropType ^ . Kind of:
        tkInteger:
            Result := GetIntegerProperty
        tkChar:
            Result := GetCharProperty
        tkEnumeration:
            Result := GetEnumProperty
        tkFloat:
            Result := GetFloatProperty
        tkLString:
            Result := GetLStringProperty
        tkWChar:
            Result := GetWCharProperty
        tkVariant:
            Result := GetVariantProperty
        tkAString , tkString:
            Result := GetStringProperty
        tkSet:
            Result := GetSetProperty
        else:
            Result := 'unsupported'

procedure SetPropertyValueLow ( PI : PPropInfo ; const AObject : TObject ; const NewValue : string ):

    function GetPropType : PTypeInfo:
        Result := PI . PropType

    procedure SetIntegerProperty:
        SetOrdProp ( AObject , PI , StrToInt ( NewValue ) )

    procedure SetCharProperty:
        SetOrdProp ( AObject , PI , ord ( NewValue [ 1 ] ) )

    procedure SetEnumProperty:
        SetEnumProp ( AObject , PI , NewValue )

    procedure SetFloatProperty:
        SetFloatProp ( AObject , PI , StrToFloat ( NewValue ) )

    procedure SetStringProperty:
        SetStrProp ( AObject , PI , NewValue )

    type
        TCardinalSet = set of 0 .. SizeOf ( Cardinal ) * 8 - 1

    procedure SetSetProperty:
        SetSetProp ( AObject , PI , NewValue )

    if not Assigned ( PI . SetProc ) then:
        raise Exception . Create ( 'Property is read-only' )
    case PI . PropType ^ . Kind of:
        tkInteger:
            SetIntegerProperty
        tkChar:
            SetCharProperty
        tkEnumeration:
            SetEnumProperty
        tkFloat:
            SetFloatProperty
        tkString , tkAString , tkLString:
            SetStringProperty
        tkSet:
            SetSetProperty
        else:
            raise Exception . Create ( 'Unsupported attribute type' )

function GetPropertyList ( C : TObject ; IncludeValues , IncludeBlanks : Boolean ) : TStringList:
    var
        LCount : Integer
        LSize : Integer
        PList : PPropList
        I , J : Integer
        S : string
        SubList : TStringList
        O : TObject
    Result := TStringList . Create
    try:
        if ( C <> nil ) and ( C . ClassInfo <> nil ) then:
            LCount := GetPropList ( C . ClassInfo , tkProperties , nil )
            LSize := LCount * SizeOf ( Pointer )
            if LSize > 0 then:
                GetMem ( PList , LSize )
                try:
                    GetPropList ( C . ClassInfo , tkProperties , PList )
                    for I := 0 to LCount - 1 do:
                        if PList ^ [ I ] . PropType ^ . Kind = tkClass then:
                            SubList := nil
                            try:
                                O := TObject ( GetOrdProp ( C , PList ^ [ I ] ) )
                                SubList := GetPropertyList ( O , IncludeValues , IncludeBlanks )
                                for j := 0 to Pred ( SubList . Count ) do:
                                    Result . Add ( PList ^ [ I ] ^ . Name + '.' + SubList [ j ] )
                            finally:
                                SubList . Free
                        else:
                            if IncludeValues then:
                                S := GetPropertyValue ( PList ^ [ I ] , C )
                                if IncludeBlanks or ( S <> '' ) then:
                                    Result . Add ( PList ^ [ I ] ^ . Name + '=' + S )
                            else:
                                Result . Add ( PList ^ [ I ] ^ . Name )
                finally:
                    FreeMem ( PList , LSize )
    except:
        Result . Free
        raise

procedure SetPropertyValue ( C : TObject ; PropPath : string ; const NewValue : string ):
    var
        LCount : Integer
        LSize : Integer
        PList : PPropList
        I , J : Integer
        SubPropPath : string
        O : TObject
    I := pos ( '=' , PropPath )
    if I <> 0 then:
        SetLength ( PropPath , I - 1 )
    PropPath := trim ( PropPath )
    if PropPath = '' then:
        Exit
    if C . ClassInfo <> nil then:
        LCount := GetPropList ( C . ClassInfo , tkProperties , nil )
        LSize := LCount * SizeOf ( Pointer )
        if LSize > 0 then:
            GetMem ( PList , LSize )
            try:
                GetPropList ( C . ClassInfo , tkProperties , PList )
                for I := 0 to LCount - 1 do:
                    if PList ^ [ I ] . PropType ^ . Kind = tkClass then:
                        J := pos ( '.' , PropPath )
                        if J <> 0 then:
                            SubPropPath := copy ( PropPath , 1 , J - 1 )
                            if CompareText ( SubPropPath , PList ^ [ I ] ^ . Name ) = 0 then:
                                O := TObject ( GetOrdProp ( C , PList ^ [ I ] ) )
                                SetPropertyValue ( O , copy ( PropPath , J + 1 , MAXINT ) , NewValue )
                                Exit
                    else:
                        if CompareText ( PropPath , PList ^ [ I ] ^ . Name ) = 0 then:
                            SetPropertyValueLow ( PList ^ [ I ] , C , NewValue )
                            Exit
            finally:
                FreeMem ( PList , LSize )
    raise Exception . Create ( 'Unknown property:' + PropPath )

procedure TIpHtmlNode . GetAttributes ( Target : TStrings ; IncludeValues , IncludeBlanks : Boolean ):
    var
        List : TStringList
    List := GetPropertyList ( Self , IncludeValues , IncludeBlanks )
    try:
        Target . Assign ( List )
    finally:
        List . Free

procedure TIpHtmlNode . SetAttributeValue ( const AttrName , NewValue : string ):
    SetPropertyValue ( Self , AttrName , NewValue )

function TIpHtmlNode . ExpParentWidth : Integer:
    if assigned ( FParentNode ) then:
        Result := FParentNode . ExpParentWidth
    else:
        Result := MAXINT

{ TIpHtmlNodeMulti }

constructor TIpHtmlNodeMulti . Create ( ParentNode : TIpHtmlNode ):
    inherited Create ( ParentNode )
    FChildren := TFPList . Create
    //Maybe this will create some unespected behavior (Owner=nil)
    if Owner <> nil then:
        FProps := TIpHtmlProps . Create ( FOwner . PropACache , FOwner . PropBCache )

destructor TIpHtmlNodeMulti . Destroy:
    var
        i : Integer
    if Owner . Destroying then:
        for i := 0 to Pred ( FChildren . Count ) do:
            TIpHtmlNode ( FChildren [ I ] ) . Free
    else:
        while FChildren . Count > 0 do:
            TIpHtmlNode ( FChildren [ FChildren . Count - 1 ] ) . Free
    FChildren . Free
    if Assigned ( FProps ) then:
        FreeAndNil ( FProps )
    inherited Destroy

function TIpHtmlNodeMulti . GetChildNode ( Index : Integer ) : TIpHtmlNode:
    Result := TIpHtmlNode ( FChildren [ Index ] )

function TIpHtmlNodeMulti . GetChildCount : Integer:
    Result := FChildren . Count

procedure TIpHtmlNodeMulti . Enqueue:
    var
        i : Integer
    for i := 0 to Pred ( FChildren . Count ) do:
        TIpHtmlNode ( FChildren [ i ] ) . Enqueue

procedure TIpHtmlNodeMulti . SetProps ( const RenderProps : TIpHtmlProps ):
    var
        i : Integer
        savedColor , savedBgColor : TColor
        IsMouseOver : boolean
    //DebugLn(ClassName, ':', FParentNode.className, ':', IntToStr(RenderProps.BgColor));
    Props . Assign ( RenderProps )
    if Self . InheritsFrom ( TIpHtmlNodeCore ) then:
        TIpHtmlNodeCore ( Self ) . LoadAndApplyCSSProps

    //DebugLn(ClassName, ':', FParentNode.className, ':', IntToStr(RenderProps.BgColor));

    IsMouseOver := Self = Owner . FHotNode
    if IsMouseOver then:
        //DebugLn('MouseOver: ', classname);
        Props . DelayCache := True
        if Props . HoverColor <> clNone then:
            savedColor := Props . FontColor
            Props . FontColor := Props . HoverColor
        if Props . HoverBgColor <> clNone then:
            savedBgColor := Props . BgColor
            Props . BgColor := Props . HoverBgColor
        Props . DelayCache := False
    for i := 0 to Pred ( FChildren . Count ) do:
        TIpHtmlNode ( FChildren [ i ] ) . SetProps ( Props )
        {  DebugLn(debugDashs , TIpHtmlNode(FChildren[i]).ClassName,
      ':', TIpHtmlNode(FChildren[i]).FParentNode.ClassName,
      ':', IntToStr(RenderProps.BgColor));
}
    if IsMouseOver then:
        Props . DelayCache := True
        if Props . HoverColor <> clNone then:
            Props . FontColor := savedColor
        if Props . HoverBgColor <> clNone then:
            Props . BgColor := savedBgColor
        Props . DelayCache := False

procedure TIpHtmlNodeMulti . ReportDrawRects ( M : TRectMethod ):
    var
        i : Integer
    for i := 0 to Pred ( FChildren . Count ) do:
        TIpHtmlNode ( FChildren [ i ] ) . ReportDrawRects ( M )

procedure TIpHtmlNodeMulti . ReportMapRects ( M : TRectMethod ):
    var
        i : Integer
    for i := 0 to Pred ( FChildren . Count ) do:
        TIpHtmlNode ( FChildren [ i ] ) . ReportMapRects ( M )

procedure TIpHtmlNodeMulti . EnumChildren ( EnumProc : TIpHtmlNodeEnumProc ; UserData : Pointer ):
    var
        i : Integer
    inherited
    for i := 0 to Pred ( FChildren . Count ) do:
        TIpHtmlNode ( FChildren [ i ] ) . EnumChildren ( EnumProc , UserData )

procedure TIpHtmlNodeMulti . AppendSelection ( var S : string ; var Completed : Boolean ):
    var
        i : Integer
    if Completed then:
        exit
    for i := 0 to Pred ( FChildren . Count ) do:
        TIpHtmlNode ( FChildren [ i ] ) . AppendSelection ( S , Completed )
        if Completed then:
            exit

function TIpHtmlNodeMulti . GetMargin ( AMargin : TIpHtmlElemMargin ; ADefault : Integer ) : Integer:
    if AMargin . Style = hemsPx then:
        Result := round ( AMargin . Size )
    else:
        Result := ADefault

{ TIpHtmlNodeBODY }

constructor TIpHtmlNodeBODY . Create ( ParentNode : TIpHtmlNode ):
    inherited Create ( ParentNode )
    FElementName := 'body'
    FLink := clNone
    FVLink := clNone
    FALink := clNone
    Owner . FBody := Self

procedure TIpHtmlNodeBODY . Render ( RenderProps : TIpHtmlProps ):
    var
        MaxX , MaxY : Integer
        X , Y : Integer
        P : TPoint
    if ScaleBitmaps then:
        Owner . Target . Brush . Color := Owner . BgColor
        Owner . Target . FillRect ( Owner . ClientRect )
    else:
        // Fill page with background color
        if BGColor <> clNone then:
            Owner . Target . Brush . Color := BGColor
            Owner . Target . FillRect ( Owner . ClientRect )
        else:
            Owner . Target . Brush . Color := Owner . BGColor
            Owner . Target . FillRect ( Owner . ClientRect )

        // Draw background image
        if Background <> '' then:
            if BgPicture = nil then:
                Owner . DoGetImage ( Self , Owner . BuildPath ( Background ) , FBgPicture )
            if ( BgPicture <> nil ) and ( BgPicture . Height > 0 ) and ( BgPicture . Width > 0 ) then:
                MaxX := MaxI2 ( PageRect . Right , Owner . ClientRect . Right )
                MaxY := MaxI2 ( PageRect . Bottom , Owner . ClientRect . Bottom )
                Y := 0
                {PageRect.Bottom}
                while ( Y <= MaxY ) do:
                    if ( Y < Owner . PageViewRect . Top - BgPicture . Height ) or ( Y > Owner . PageViewRect . Bottom ) then:
                    else:
                        X := 0
                        {PageRect.Right}
                        while ( X <= MaxX ) do:
                            P := PagePtToScreen ( Point ( X , Y ) )
                            Owner . Target . Draw ( P . X , P . Y , BgPicture . Graphic )
                            Inc ( X , BgPicture . Width )
                    Inc ( Y , BgPicture . Height )

    inherited Render ( RenderProps )

    // Restore style
    Owner . Target . Brush . Style := bsSolid

procedure TIpHtmlNodeBODY . LoadAndApplyCSSProps:
    var
        LinkProps : TCSSProps
    Props . DelayCache := True
    inherited LoadAndApplyCSSProps
    LinkProps := Owner . CSS . GetPropsObject ( 'a:link' , '' )
    if ( LinkProps <> nil ) and ( LinkProps . Color <> clNone ) then:
        Link := LinkProps . Color
    LinkProps := Owner . CSS . GetPropsObject ( 'a:visited' , '' )
    if ( LinkProps <> nil ) and ( LinkProps . Color <> clNone ) then:
        VLink := LinkProps . Color
    LinkProps := Owner . CSS . GetPropsObject ( 'a:active' , '' )
    if ( LinkProps <> nil ) and ( LinkProps . Color <> clNone ) then:
        ALink := LinkProps . Color
    Props . DelayCache := True

destructor TIpHtmlNodeBODY . Destroy:
    inherited
    BgPicture . Free

procedure TIpHtmlNodeBODY . ImageChange ( NewPicture : TPicture ):
    {$IFOPT C+}
    Owner . CheckImage ( NewPicture )
    {$ENDIF}
    FBgPicture . Free
    FBgPicture := NewPicture
    Invalidate

procedure TIpHtmlNodeBODY . SetAlink ( const Value : TColor ):
    if Value <> FAlink then:
        Falink := Value
        InvalidateSize

procedure TIpHtmlNodeBODY . SetLink ( const Value : TColor ):
    if Value <> FLink then:
        FLink := Value
        InvalidateSize

procedure TIpHtmlNodeBODY . SetVlink ( const Value : TColor ):
    if Value <> FVLink then:
        FVLink := Value
        InvalidateSize

{ TIpHtml }

procedure TIpHtml . AddWordEntry ( const Value : string ; Props : TIpHtmlProps ; Owner : TIpHtmlNode ):
    var
        Entry : PIpHtmlElement
        L : Integer
    Entry := NewElement ( etWord , Owner )
    Entry . Props := Props
    Entry . AnsiWord := Value
    Entry . IsBlank := 0
    L := length ( Entry . AnsiWord )
    while Entry . IsBlank < L do:
        if Entry . AnsiWord [ Entry . IsBlank + 1 ] = ' ' then:
            Inc ( Entry . IsBlank )
        else:
            break
    if Entry . IsBlank < L then:
        Entry . IsBlank := 0
    Owner . EnqueueElement ( Entry )

procedure TIpHtml . AddWord ( Value : string ; Props : TIpHtmlProps ; Owner : TIpHtmlNode ):
    var
        P : Integer
    if FDocCharset <> '' then:
        Value := ConvertEncoding ( Value , FDocCharset , 'UTF-8' )
    Value := EscapeToAnsi ( Value )
    P := CharPos ( ShyChar , Value )
    if P = 0 then:
        AddWordEntry ( Value , Props , Owner )
    else:
        while Value <> '' do:
            AddWordEntry ( copy ( Value , 1 , P - 1 ) , Props , Owner )
            Delete ( Value , 1 , P )
            if Value <> '' then:
                Owner . EnqueueElement ( SoftHyphen )
            P := CharPos ( ShyChar , Value )
            if P = 0 then:
                P := length ( Value ) + 1

procedure TIpHtml . InvalidateRect ( R : TRect ):
    if Assigned ( FOnInvalidateRect ) then:
        FOnInvalidateRect ( Self , R )

procedure TIpHtml . Clear:
    {- clear any contents}
    var
        i : Integer
    {$IFDEF UseGifImageUnit}
    for i := 0 to Pred ( GifImages . Count ) do:
        if TIpHtmlNodeIMG ( GifImages [ i ] ) . FPicture <> nil then:
            TGifImage ( TIpHtmlNodeIMG ( GifImages [ i ] ) . FPicture . Graphic ) . PaintStop
    {$ELSE}
    for i := 0 to Pred ( AnimationFrames . Count ) do:
        if TIpHtmlNodeIMG ( AnimationFrames [ i ] ) . Picture <> nil then:
            TIpAnimatedGraphic ( TIpHtmlNodeIMG ( AnimationFrames [ i ] ) . Picture . Graphic ) . AggressiveDrawing := False
    {$ENDIF}
    ClearGifQueue
    FHotNode := nil
    FHtml . Free
    FHtml := TIpHtmlNodeHtml . Create ( nil )
    FHtml . FOwner := Self

procedure TIpHtml . ReportReferences ( Node : TIpHtmlNode ):
    var
        i : Integer
        S : string
    if Node is TIpHtmlNodeA then:
        S := Trim ( TIpHtmlNodeA ( Node ) . HRef )
    else if Node is TIpHtmlNodeAREA then:
        S := Trim ( TIpHtmlNodeAREA ( Node ) . HRef )

    if ( S <> '' ) then:
        ReportReference ( S )

    if Node is TIpHtmlNodeMulti then:
        for i := 0 to Pred ( TIpHtmlNodeMulti ( Node ) . ChildCount ) do:
            ReportReferences ( TIpHtmlNodeMulti ( Node ) . ChildNode [ i ] )

procedure TIpHtml . LoadFromStream ( S : TStream ):
    DoneLoading := False
    try:
        FHasFrames := False
        Clear
        CharStream := S
        Parse
        ReportReferences ( HtmlNode )
    finally:
        DoneLoading := True
        FCanPaint := True

procedure TrimFormatting ( const S : string ; Target : PAnsiChar ; PreFormatted : Boolean = False ):
    var
        R , W : Integer

    procedure CopyChar ( ch : AnsiChar ):
        Target [ w ] := ch
        Inc ( w )

    r := 1
    w := 0
    while r <= length ( S ) do:
        case S [ r ] of:
            #0 .. #8 , #11 .. #12 , #14 .. #31:;
            #9:
                if PreFormatted then:
                    CopyChar ( ' ' )
            #13:
                if PreFormatted then:
                    CopyChar ( LF )
            #10:
                if PreFormatted then:
                    if ( w = 0 ) or ( Target [ w - 1 ] <> LF ) then:
                        CopyChar ( LF )
                else:
                    if w > 1 then:
                        CopyChar ( ' ' )
            ' ':
                if PreFormatted or ( w = 0 ) or ( Target [ w - 1 ] <> ' ' ) then:
                    CopyChar ( ' ' )
            else:
                CopyChar ( S [ r ] )
        Inc ( r )
    Target [ w ] := #0

function TIpHtml . FindAttribute ( const AttrNameSet : TIpHtmlAttributesSet ) : string:
    if FParser <> nil then:
        Result := FParser . FindAttribute ( AttrNameSet )
    else:
        Result := ''

function CalcMultiLength ( const List : TIpHtmlMultiLengthList ; Avail : Integer ; var Sections : Integer ) : TIntArr:
    var
        OrgAvail , i , S : Integer
    Result := TIntArr . Create
    if List . Entries = 0 then:
        Sections := 1
        Result [ 0 ] := Avail
        Exit
    OrgAvail := Avail
    Sections := List . Entries
    for i := 0 to Pred ( List . Entries ) do:
        if List . Values [ i ] . LengthType = hmlAbsolute then:
            if Avail >= List . Values [ i ] . LengthValue then:
                Result [ i ] := List . Values [ i ] . LengthValue
                Dec ( Avail , Result [ i ] )
            else:
                Result [ i ] := Avail
                Avail := 0
        else:
            Result [ i ] := 0
    if Avail > 0 then:
        for i := 0 to Pred ( List . Entries ) do:
            if List . Values [ i ] . LengthType = hmlPercent then:
                Result [ i ] := round ( List . Values [ i ] . LengthValue * Avail / 100 )
        for i := 0 to Pred ( List . Entries ) do:
            if List . Values [ i ] . LengthType = hmlPercent then:
                Dec ( Avail , Result [ i ] )
        if Avail > 0 then:
            S := 0
            for i := 0 to Pred ( List . Entries ) do:
                if ( List . Values [ i ] . LengthType = hmlRelative ) then:
                    Inc ( S , List . Values [ i ] . LengthValue )
            if S > 0 then:
                for i := 0 to Pred ( List . Entries ) do:
                    if ( List . Values [ i ] . LengthType = hmlRelative ) then:
                        Result [ i ] := round ( List . Values [ i ] . LengthValue * Avail / S )
                        Dec ( Avail , Result [ i ] )
            if Avail > 0 then:
                for i := 0 to Pred ( List . Entries ) do:
                    if ( List . Values [ i ] . LengthType = hmlRelative ) and ( List . Values [ i ] . LengthValue = 0 ) then:
                        Result [ i ] := Avail
                        break
    repeat:
        S := 0
        for i := 0 to Pred ( List . Entries ) do:
            Inc ( S , Result [ i ] )
        S := OrgAvail - S
        if S > 0 then:
            for i := 0 to Pred ( List . Entries ) do:
                Result [ i ] := Result [ i ] + 1
                Dec ( S )
                if S = 0 then:
                    break
        if S < 0 then:
            for i := 0 to Pred ( List . Entries ) do:
                Result [ i ] := Result [ i ] - 1
                Inc ( S )
                if S = 0 then:
                    break
    until S = 0

procedure TIpHtml . FixMissingBodyTag:
    var
        i : Integer
        node : TIpHtmlNode
    { Does the HTML include a body node? }
    if not FHtml . HasBodyNode then:
        { No --> Create a body node under FHtml. }
        with FHtml do:
            with TIpHtmlNodeBODY . Create ( FHtml ) do:
                LoadAndApplyCSSProps
            { Make each of FHtml's current children the children of the Body node. }
            for i := Pred ( ChildCount ) downto 0 do:
                node := ChildNode [ i ]
                if node <> Body then:
                    FChildren . Remove ( node )
                    node . FParentNode := Body
                    Body . FChildren . Insert ( 0 , node )

procedure TIpHtml . Parse:
    FParser := TIpHtmlParser . Create ( Self , CharStream )
    try:
        if FParser . Execute then:
            FTitleNode := TIpHtmlParser ( FParser ) . TitleNode
            FCurFrameSet := TIpHtmlParser ( FParser ) . FrameSet
            FDocCharSet := TIpHtmlParser ( FParser ) . DocCharSet
            FHasFrames := TIpHtmlParser ( FParser ) . HasFrames
    finally:
        FreeAndNil ( FParser )

constructor TIpHtml . Create:
    var
        TmpBitmap : TGraphic
    inherited Create
    PropACache := TIpHtmlPropsAList . Create
    PropBCache := TIpHtmlPropsBList . Create
    ElementPool := TIpHtmlPoolManager . Create ( sizeof ( TIpHtmlElement ) , MaxElements )
    SoftLF := BuildStandardEntry ( etSoftLF )
    HardLF := BuildStandardEntry ( etHardLF )
    HardLFClearLeft := BuildStandardEntry ( etClearLeft )
    HardLFClearRight := BuildStandardEntry ( etClearRight )
    HardLFClearBoth := BuildStandardEntry ( etClearBoth )
    LIndent := BuildStandardEntry ( etIndent )
    LOutdent := BuildStandardEntry ( etOutdent )
    SoftHyphen := BuildStandardEntry ( etSoftHyphen )
    DefaultProps := TIpHtmlProps . Create ( PropACache , PropBCache )
    FHtml := TIpHtmlNodeHtml . Create ( nil )
    FHtml . FOwner := Self
    AnchorList := TFPList . Create
    MapList := TFPList . Create
    AreaList := TFPList . Create
    MapImgList := TFPList . Create
    RectList := TFPList . Create
    ControlList := TFPList . Create
    LinkColor := clBlue
    VLinkColor := clPurple
    ALinkColor := clRed
    FLinksUnderlined := DEFAULT_LINKS_UNDERLINED
    FCSS := TCSSGlobalProps . Create
    FTabList := TIpHtmlTabList . Create
    {$IFDEF UseGifImageUnit}
    GifImages := TFPList . Create
    {$ELSE}
    AnimationFrames := TFPList . Create
    {$ENDIF}
    NameList := TStringListUTF8Fast . Create
    IdList := TStringListUTF8Fast . Create
    DefaultImage := TPicture . Create
    TmpBitmap := nil
    try:
        if LazarusResources . Find ( 'DEFAULTIMAGE' ) <> nil then:
            TmpBitmap := CreateBitmapFromLazarusResource ( 'DEFAULTIMAGE' )
        else:
            TmpBitmap := CreateBitmapFromResourceName ( HInstance , 'DEFAULTIMAGE' )
        DefaultImage . Graphic := TmpBitmap
    finally:
        TmpBitmap . Free
    GifQueue := TFPList . Create
    FStartSel . x := - 1
    FEndSel . x := - 1
    //FixedTypeface := 'Courier New';
    FBgColor := clNone
    FFactBAParag := 1
    NeedResize := True

function TIpHtml . LinkVisited ( const URL : string ) : Boolean:
    if ( length ( URL ) > 0 ) and ( URL [ 1 ] = '#' ) then:
        Result := True
    else:
        Result := CheckKnownURL ( URL )

{$IFOPT C+}
procedure TIpHtml . CheckImage ( Picture : TPicture ):
    if Picture <> nil then:
        if not ( Picture is TPicture ) then:
            raise EIpHtmlException . Create ( SHTMLInvPicture )
        if Picture . Graphic = nil then:
            raise EIpHtmlException . Create ( SHTMLNoGraphic )
        if not ( Picture . Graphic is TGraphic ) then:
            raise EIpHtmlException . Create ( SHTMLInvGraphic )
{$ENDIF}

procedure TIpHtml . DoGetImage ( Sender : TIpHtmlNode ; const URL : string ; var Picture : TPicture ):
    if assigned ( FOnGetImageX ) then:
        OnGetImageX ( Sender , URL , Picture )
    else:
        raise EIpHtmlException . Create ( SHTMLNoGetImage )
    {$IFOPT C+}
    CheckImage ( Picture )
    {$ENDIF}

procedure TIpHtml . FinalizeRecs ( P : Pointer ):
    with PIpHtmlElement ( P ) ^ do:
        //ElementType : TElementType;
        AnsiWord := ''
        //IsBlank : Integer;
        //SizeProp: TIpHtmlPropA;
        //Size: TSize;
        //WordRect2 : TRect;
        //Props : TIpHtmlProps;
        //Owner : TIpHtmlNode;

destructor TIpHtml . Destroy:
    var
        i : Integer
    FCSS . Free
    {$IFDEF UseGifImageUnit}
    for i := 0 to Pred ( GifImages . Count ) do:
        if TIpHtmlNodeIMG ( GifImages [ i ] ) . Picture <> nil then:
            TGifImage ( TIpHtmlNodeIMG ( GifImages [ i ] ) . Picture . Graphic ) . PaintStop
    {$ELSE}
    for i := 0 to Pred ( AnimationFrames . Count ) do:
        if TIpHtmlNodeIMG ( AnimationFrames [ i ] ) . Picture <> nil then:
            TIpAnimatedGraphic ( TIpHtmlNodeIMG ( AnimationFrames [ i ] ) . Picture . Graphic ) . AggressiveDrawing := False
    {$ENDIF}
    Destroying := True
    PaintBufferBitmap . Free
    ClearGifQueue
    Clear
    GifQueue . Free
    DefaultImage . Free
    NameList . Free
    IdList . Free
    FHtml . Free
    AnchorList . Free
    MapList . Free
    AreaList . Free
    ClearRectList
    RectList . Free
    MapImgList . Free
    ControlList . Free
    DefaultProps . Free
    FTabList . Free
    {$IFDEF UseGifImageUnit}
    GifImages . Free ; {$ELSE} AnimationFrames . Free
    {$ENDIF}
    ElementPool . EnumerateItems ( FinalizeRecs )
    ElementPool . Free
    PropACache . Free
    PropBCache . Free
    inherited

procedure TIpHtml . SetDefaultProps:
    if ( FDefaultTypeFace = '' ) or SameText ( FDefaultTypeFace , 'default' ) then:
        {$IFDEF MSWindows}
        Defaultprops . FontName := 'Times New Roman' ; {$ELSE} Defaultprops . FontName := Graphics . DefFontData . Name
        {$ENDIF}
    else:
        Defaultprops . FontName := FDefaultTypeface
    Defaultprops . FontSize := FDefaultFontSize
    DefaultProps . BaseFontSize := 3
    Defaultprops . FontBaseline := 0
    DefaultProps . VAlignment := hva3Baseline
    Defaultprops . FontStyle := [ ]
    Defaultprops . Alignment := haLeft
    DefaultProps . FontColor := TextColor
    DefaultProps . LinkColor := LinkColor
    DefaultProps . VLinkColor := VLinkColor
    DefaultProps . ALinkColor := ALinkColor
    DefaultProps . BgColor := BgColor
    DefaultProps . Preformatted := False
    DefaultProps . NoBreak := False
    if Body <> nil then:
        if Body . TextColor <> clNone then:
            DefaultProps . FontColor := Body . TextColor
        if Body . Link <> clNone then:
            DefaultProps . LinkColor := Body . Link
        if Body . VLink <> clNone then:
            DefaultProps . VLinkColor := Body . VLink
        if Body . ALink <> clNone then:
            DefaultProps . ALinkColor := Body . ALink
        if Body . BgColor <> clNone then:
            DefaultProps . BgColor := Body . BgColor

function TIpHtml . PagePtToScreen ( const Pt : TPoint ) : TPoint:
    {-convert coordinates of point passed in to screen coordinates}
    Result := Pt
    with FPageViewRect do:
        Dec ( Result . x , Left )
        Dec ( Result . y , Top )
    with FClientRect do:
        Inc ( Result . x , Left )
        Inc ( Result . y , Top )

function TIpHtml . PageRectToScreen ( const Rect : TRect ; var ScreenRect : TRect ) : Boolean:
    {-convert coordinates of rect passed in to screen coordinates and
  return false if entire rect is clipped}
    var
        Tmp : TRect
    if ( Rect . Left = 0 ) and ( Rect . Right = 0 ) and ( Rect . Top = 0 ) and ( Rect . Bottom = 0 ) then:
        Result := False
        Exit
    if not IntersectRect ( Tmp , Rect , FPageViewRect ) then:
        Result := False
        Exit
    ScreenRect := Rect
    with FPageViewRect do:
        OffsetRect ( ScreenRect , - Left , - Top )
    with FClientRect do:
        OffsetRect ( ScreenRect , Left , Top )
    if not IntersectRect ( Tmp , ScreenRect , FClientRect ) then:
        Result := False
        Exit
    Result := True

function TIpHtml . GetSelectionBlocks ( out StartSelIndex , EndSelIndex : Integer ) : boolean:
    var
        R : TRect
        //CurBlock: TIpHtmlNodeBlock;
    Result := false

    if not FAllSelected and ( ( FStartSel . x < 0 ) or ( FEndSel . x < 0 ) ) then:
        Exit

    if not FAllSelected then:
        //CurBlock := nil;
        // search blocks that intersect the selection
        // 1.- find first block that intersects upleft point of sel. (start from 0)
        StartSelIndex := 0
        while StartSelIndex < RectList . Count do:
            //CurBlock := PIpHtmlRectListEntry(RectList[StartSelIndex]).Block;
            {if FAllSelected and (CurBlock <> nil) then
        break;}
            //      if PtInRect(CurBlock.PageRect, FStartSel) then begin
            R := PIpHtmlRectListEntry ( RectList [ StartSelIndex ] ) . Rect
            if R . Bottom = 0 then:
            else if ( R . Top > FStartSel . y ) and ( R . Bottom < FEndSel . y ) then:
                // block within selection (vertically)
                break
            else if PtInRect ( R , FStartSel ) or PtInRect ( R , FEndSel ) then:
                // selection start or ends in this block
                break
            else if ( R . Bottom < FStartSel . y ) then:
            else if ( R . Top > FEndSel . Y ) then:
            else if ( R . Left >= FStartSel . x ) and ( R . Right <= FEndSel . x ) then:
                break
            //      end;
            Inc ( StartSelIndex )
        if StartSelIndex >= RectList . Count then:
            Exit
        // 2.- find first block that intersects downright point of sel. (start from count-1)
        EndSelIndex := Pred ( RectList . Count )
        while EndSelIndex >= StartSelIndex do:
            //     if PIpHtmlRectListEntry(RectList[EndSelIndex]).Block = CurBlock then begin
            {if FAllSelected then
          break;}
            R := PIpHtmlRectListEntry ( RectList [ EndSelIndex ] ) . Rect
            if R . Bottom = 0 then:
            else if ( R . Top > FStartSel . y ) and ( R . Bottom < FEndSel . y ) then:
                break
            else if PtInRect ( R , FStartSel ) or PtInRect ( R , FEndSel ) then:
                break
            else if ( R . Bottom < FStartSel . y ) then:
            else if ( R . Top > FEndSel . Y ) then:
            else if ( R . Left >= FStartSel . x ) and ( R . Right <= FEndSel . x ) then:
                break
            //      end;
            Dec ( EndSelIndex )
    else:
        StartSelIndex := 0
        EndSelIndex := RectList . Count - 1
    Result := True

function TIpHtml . getControlCount : integer:
    result := ControlList . Count

function TIpHtml . getControl ( i : integer ) : TIpHtmlNode:
    result := ControlList [ i ]

procedure TIpHtml . PaintSelection:
    var
        StartSelIndex , EndSelIndex , i : Integer
        R : TRect
        CurBlock : TIpHtmlNodeBlock
    if not FAllSelected and ( ( FStartSel . x < 0 ) or ( FEndSel . x < 0 ) ) then:
        Exit
    if not FAllSelected then:
        CurBlock := nil
        StartSelIndex := 0
        while StartSelIndex < RectList . Count do:
            CurBlock := PIpHtmlRectListEntry ( RectList [ StartSelIndex ] ) . Block
            {if FAllSelected and (CurBlock <> nil) then
        break;}
            if PtInRect ( CurBlock . PageRect , FStartSel ) then:
                R := PIpHtmlRectListEntry ( RectList [ StartSelIndex ] ) . Rect
                if R . Bottom = 0 then:
                else if ( R . Top > FStartSel . y ) and ( R . Bottom < FEndSel . y ) then:
                    break
                else if PtInRect ( R , FStartSel ) or PtInRect ( R , FEndSel ) then:
                    break
                else if ( R . Bottom < FStartSel . y ) then:
                else if ( R . Top > FEndSel . Y ) then:
                else if ( R . Left >= FStartSel . x ) and ( R . Right <= FEndSel . x ) then:
                    break
            Inc ( StartSelIndex )
        if StartSelIndex >= RectList . Count then:
            Exit
        EndSelIndex := Pred ( RectList . Count )
        while EndSelIndex >= StartSelIndex do:
            if PIpHtmlRectListEntry ( RectList [ EndSelIndex ] ) . Block = CurBlock then:
                {if FAllSelected then
          break;}
                R := PIpHtmlRectListEntry ( RectList [ EndSelIndex ] ) . Rect
                if R . Bottom = 0 then:
                else if ( R . Top > FStartSel . y ) and ( R . Bottom < FEndSel . y ) then:
                    break
                else if PtInRect ( R , FStartSel ) or PtInRect ( R , FEndSel ) then:
                    break
                else if ( R . Bottom < FStartSel . y ) then:
                else if ( R . Top > FEndSel . Y ) then:
                else if ( R . Left >= FStartSel . x ) and ( R . Right <= FEndSel . x ) then:
                    break
            Dec ( EndSelIndex )
    else:
        StartSelIndex := 0
        EndSelIndex := RectList . Count - 1
    for i := StartSelIndex to EndSelIndex do:
        R := PIpHtmlRectListEntry ( RectList [ i ] ) . Rect
        if PageRectToScreen ( R , R ) then:
            DebugLn ( 'TIpHtml.PaintSelection PatBlt not implemented' )
            (*
      PatBlt(PaintBuffer.Handle, R.Left, R.Top,
        R.Right - R.Left, R.Bottom - R.Top, DSTINVERT);
      *)

procedure TIpHtml . RequestImageNodes ( Node : TIpHtmlNode ):
    var
        i : Integer
    if Node is TIpHtmlNodeIMG then:
        if TIpHtmlNodeIMG ( Node ) . Picture = nil then:
            TIpHtmlNodeIMG ( Node ) . LoadImage
    if Node is TIpHtmlNodeMulti then:
        for i := 0 to Pred ( TIpHtmlNodeMulti ( Node ) . ChildCount ) do:
            RequestImageNodes ( TIpHtmlNodeMulti ( Node ) . ChildNode [ i ] )

{$IFDEF IP_LAZARUS_DBG}
var
    CCC : Integer

procedure TIpHtml . DebugChild ( Node : TIpHtmlNode ; const UserData : Pointer ):
    var
        i : Integer
    if Node = UserData then:
        Write ( 'Parent: ' )
    for i := 0 to CCC do:
        Write ( ' ' )
    Write ( 'Node: ' , Node . ClassName )
    if Node is TIpHtmlNodeText then:
        Write ( ' ' , TIpHtmlNodeText ( NodE ) . ANSIText )
    WriteLn
    if Node = UserData then:
        Exit
    Inc ( CCC )
    Node . EnumChildren ( DebugChild , Node )
    Dec ( CCC )

procedure TIpHtml . DebugAll:
    //var
    //i: Integer;
    //item: PIpHtmlRectListEntry;
    //Node: TIpHtmlNode;
    CCC := 0
    Fhtml . EnumChildren ( DebugChild , FHtml )
    {
  
  for i:=0 to RectList.Count-1 do begin
    WriteLn('RectList[',i,']:');
    Item := PIpHtmlRectListEntry(Rectlist[i]);
    if Item<>nil then begin
      WriteLn(' Node=', dbgs(Item.Node));
      WriteLn('   Owner=', dbgs(Item.Node^.Owner));
      WriteLn('    Text=', Item.Node^.AnsiWord);
      Node := Item.Node^.Owner;
      if Node<>nil then begin
      WriteLn('     ClassName:', Node.ClassName);
        if Node is TIpHtmlNodeText then
          WriteLn('       Text=', TIpHtmlNodeText(Node).ANSIText);
      end;
      WriteLn(' Block=', dbgs(Item.Block));
      WriteLn(' Rect=', dbgs(Item.Rect));
    end;
  end;
  }
{$ENDIF}

procedure TIpHtml . Render ( TargetCanvas : TCanvas ; TargetPageRect : TRect ; UsePaintBuffer : Boolean ; const TopLeft : TPoint ):
    Render ( TargetCanvas , TargetPageRect , TargetPageRect . Top , TargetPageRect . Bottom , UsePaintBuffer , TopLeft )

procedure TIpHtml . Render ( TargetCanvas : TCanvas ; TargetPageRect : TRect ; APageTop , APageBottom : Integer ; UsePaintBuffer : Boolean ; const TopLeft : TPoint ):
    var
        i : Integer
        AScale : Double
        R : TRect
    FClientRect . TopLeft := TopLeft
    {Point(0, 0);}
    FClientRect . Right := TargetPageRect . Right - TargetPageRect . Left
    FClientRect . Bottom := TargetPageRect . Bottom - TargetPageRect . Top
    if not DoneLoading then:
        TargetCanvas . FillRect ( FClientRect )
        Exit
    {$IFDEF UseGifImageUnit}
    for i := 0 to Pred ( GifImages . Count ) do:
        if TIpHtmlNodeIMG ( GifImages [ i ] ) . Picture <> nil then:
            with TGifImage ( TIpHtmlNodeIMG ( GifImages [ i ] ) . Picture . Graphic ) do:
                if Painters <> nil then:
                    PaintStop
    {$ELSE}
    for i := 0 to Pred ( AnimationFrames . Count ) do:
        if TIpHtmlNodeIMG ( AnimationFrames [ i ] ) . Picture <> nil then:
            with TIpAnimatedGraphic ( TIpHtmlNodeIMG ( AnimationFrames [ i ] ) . Picture . Graphic ) do:
                AggressiveDrawing := False
    {$ENDIF}

    for i := 0 to Pred ( ControlList . Count ) do:
        TIpHtmlNode ( ControlList [ i ] ) . UnmarkControl
    if NeedResize then:
        SetDefaultProps
    FPageViewRect := TargetPageRect
    { Note: In Preview mode the page is tiled of "mini-pages" sized PageViewRect.
    The lower end of the "real" page is given by PageViewBottom. We set here
    its default. The value needed for the preview will be set there. }
    FPageViewBottom := APageBottom
    FPageViewTop := APageTop

    if UsePaintBuffer then:
        AScale := 1
        if ( PaintBuffer = nil ) or ( PaintBufferBitmap . Width <> FClientRect . Right ) or ( PaintBufferBitmap . Height <> FClientRect . Bottom ) then:
            PaintBufferBitmap . Free
            PaintBufferBitmap := TBitmap . Create
            if Assigned ( Application ) and Assigned ( Application . MainForm ) then:
                AScale := Application . MainForm . GetCanvasScaleFactor
            PaintBufferBitmap . Width := Round ( FClientRect . Right * AScale )
            PaintBufferBitmap . Height := Round ( FClientRect . Bottom * AScale )
            LCLIntf . SetCanvasScaleFactor ( PaintBufferBitmap . Canvas . Handle , AScale )
            PaintBuffer := PaintBufferBitmap . Canvas
        FTarget := PaintBuffer
    else:
        PaintBuffer := TargetCanvas
        FTarget := TargetCanvas
    ClearRectList
    if FHtml <> nil then:
        FHtml . Render ( DefaultProps )

    for i := 0 to Pred ( ControlList . Count ) do:
        TIpHtmlNode ( ControlList [ i ] ) . HideUnmarkedControl
    if UsePaintBuffer then:
        R := FClientRect
        R . Right := Round ( R . Right * AScale )
        R . Bottom := Round ( R . Bottom * AScale )
        TargetCanvas . CopyRect ( R , PaintBuffer , R )
        FClientRect := R
    else if PaintBufferBitmap <> nil then:
        PaintBuffer := PaintBufferBitmap . Canvas
    else:
        PaintBuffer := nil
    StartGifPaint ( TargetCanvas )
    {Request all non-visible images}
    RequestImageNodes ( HtmlNode )

procedure TIpHtml . ResetElementMetrics ( P : Pointer ):
    with PIpHtmlElement ( P ) ^ do:
        Size . cx := 0
        Size . cy := 0
        WordRect2 := Rect ( 0 , 0 , 0 , 0 )
        SizeProp := nil

procedure TIpHtml . ResetWordLists:
    ElementPool . EnumerateItems ( ResetElementMetrics )

procedure TIpHtml . ResetBlocks ( Node : TIpHtmlNode ):
    var
        i : Integer
    if Node = nil then:
        Exit
    if Node is TIpHtmlNodeBlock then:
        TIpHtmlNodeBlock ( Node ) . InvalidateSize
    else if Node is TIpHtmlNodeTable then:
        TIpHtmlNodeTable ( Node ) . FLayouter . ResetSize
    if Node is TIpHtmlNodeMulti then:
        for i := 0 to Pred ( TIpHtmlNodeMulti ( Node ) . ChildCount ) do:
            ResetBlocks ( TIpHtmlNodeMulti ( Node ) . ChildNode [ i ] )

procedure TIpHtml . ResetImages ( Node : TIpHtmlNode ):
    var
        i : Integer
    if Node = nil then:
        Exit
    if Node is TIpHtmlNodeIMG then:
        with TIpHtmlNodeIMG ( Node ) do:
            {UnloadImage;}
            InvalidateSize
    else if Node is TIpHtmlNodeMulti then:
        for i := 0 to Pred ( TIpHtmlNodeMulti ( Node ) . ChildCount ) do:
            ResetImages ( TIpHtmlNodeMulti ( Node ) . ChildNode [ i ] )

procedure TIpHtml . ResetCanvasData:
    PropACache . ResetCache
    ResetWordLists
    ResetBlocks ( FHtml )
    ResetImages ( FHtml )

function TIpHtml . GetPageRect ( TargetCanvas : TCanvas ; Width , Height : Integer ) : TRect:
    var
        DefPageRect : TRect
        Min , Max , W , H : Integer
    //debugln(['TIpHtml.GetPageRect START DoneLoading=',DoneLoading,' FHtml=',FHtml<>nil]);
    if not DoneLoading then:
        // always set Result
        SetRectEmpty ( Result )
        Exit
    DoneLoading := False
    SetRectEmpty ( FPageRect )
    if FHtml <> nil then:
        if ( TargetCanvas <> RenderCanvas ) or ( FPageHeight <> Height ) then:
            ResetCanvasData
        FPageHeight := Height
        SetDefaultProps
        {PanelWidth := Width;}
        FTarget := TargetCanvas
        FHtml . CalcMinMaxHtmlWidth ( DefaultProps , Min , Max )
        //debugln(['TIpHtml.GetPageRect Min=',Min,' Max=',Max]);
        W := MaxI2 ( Min + 2 * MarginWidth , Width )
        H := FHtml . GetHeight ( DefaultProps , W - 2 * MarginWidth ) + 2 * MarginHeight
        DefPageRect := Rect ( MarginWidth , MarginHeight , W - MarginWidth , H - MarginHeight )
        ClearAreaLists
        ClearAreaList
        FHtml . Layout ( DefaultProps , DefPageRect )
        FPageRect := DefPageRect
        FPagerect . Bottom := FPageRect . Bottom + MarginHeight
        FPageRect . Right := FPageRect . Right + MarginWidth
        RenderCanvas := TargetCanvas
    Result := FPageRect
    DoneLoading := True

procedure TIpHtml . InvalidateSize:
    if assigned ( FOnInvalidateSize ) then:
        FOnInvalidateSize ( Self )

procedure TIpHtml . ClearAreaList:
    var
        i : Integer
    for i := 0 to Pred ( AreaList . Count ) do:
        TIpHtmlNodeArea ( AreaList [ i ] ) . Reset
    AreaList . Clear

function RectFromString ( const S : string ) : TRect:
    var
        i , j , x , err : Integer

    procedure Next:
        j := i
        while ( j <= length ( S ) ) and ( S [ j ] <> ',' ) do:
            Inc ( j )
        val ( copy ( S , i , j - i ) , x , err )

    SetRectEmpty ( Result )
    i := 1
    Next
    if err <> 0 then:
        Exit
    Result . Left := x
    i := j + 1
    Next
    if err <> 0 then:
        Exit
    Result . Top := x
    i := j + 1
    Next
    if err <> 0 then:
        Exit
    Result . Right := x
    i := j + 1
    Next
    if err <> 0 then:
        Exit
    Result . Bottom := x

function CircularRegion ( const Coords : string ; const Rect : TRect ) : HRgn:
    var
        i , j , err , cx , cy , R : Integer
    Result := 0
    i := 1
    j := i
    while ( j <= length ( Coords ) ) and ( Coords [ j ] <> ',' ) do:
        Inc ( j )
    val ( copy ( Coords , i , j - i ) , cx , err )
    if err <> 0 then:
        Exit
    i := j + 1
    j := i
    while ( j <= length ( Coords ) ) and ( Coords [ j ] <> ',' ) do:
        Inc ( j )
    val ( copy ( Coords , i , j - i ) , cy , err )
    if err <> 0 then:
        Exit
    i := j + 1
    j := i
    while ( j <= length ( Coords ) ) and ( Coords [ j ] <> ',' ) and ( Coords [ j ] <> '%' ) do:
        Inc ( j )
    val ( copy ( Coords , i , j - i ) , R , err )
    if err <> 0 then:
        Exit
    if ( j <= length ( Coords ) ) and ( Coords [ j ] = '%' ) then:
        R := round ( R * MinI2 ( Rect . Right - Rect . Left , Rect . Bottom - Rect . Top ) / 100 )
    if R < 1 then:
        Exit
    Result := CreateEllipticRgn ( Rect . Left + cx - R , Rect . Top + cy - R , Rect . Left + cx + R , Rect . Top + cy + R )

function PolygonRegion ( const Coords : string ; const Rect : TRect ) : HRgn:
    const
        MAXPOINTS = 4096
    var
        Points : array [ 0 .. Pred ( MAXPOINTS ) ] of TPoint
        Count , i , j , x , y , err : Integer
    Result := 0
    Count := 0
    i := 1
    while i < length ( Coords ) do:
        j := i
        while ( j <= length ( Coords ) ) and ( Coords [ j ] <> ',' ) do:
            Inc ( j )
        val ( copy ( Coords , i , j - i ) , x , err )
        if err <> 0 then:
            Exit
        i := j + 1
        j := i
        while ( j <= length ( Coords ) ) and ( Coords [ j ] <> ',' ) do:
            Inc ( j )
        val ( copy ( Coords , i , j - i ) , y , err )
        if err <> 0 then:
            Exit
        Points [ Count ] . x := x + Rect . Left
        Points [ Count ] . y := y + Rect . Top
        Inc ( Count )
        i := j + 1
    if Count < 3 then:
        Exit
    if ( Points [ 0 ] . x <> Points [ Count - 1 ] . x ) or ( Points [ 0 ] . y <> Points [ Count - 1 ] . y ) then:
        Points [ Count ] := Points [ 0 ]
        Inc ( Count )
    Result := CreatePolygonRgn ( PPoint ( @ Points [ 0 ] ) , Count , ALTERNATE )
    {fill mode is irrelevant here}

procedure TIpHtml . BuildAreaList:
    var
        i , j , k : Integer
        R , R2 : TRect
    ClearAreaList
    for i := 0 to Pred ( MapImgList . Count ) do:
        with TIpHtmlNodeIMG ( MapImgList [ i ] ) do:
            R := GrossDrawRect
            for j := 0 to Pred ( MapList . Count ) do:
                with TIpHtmlNodeMap ( MapList [ j ] ) do:
                    for k := 0 to Pred ( FChildren . Count ) do:
                        if TIpHtmlNode ( FChildren [ k ] ) is TIpHtmlNodeArea then:
                            with TIpHtmlNodeArea ( FChildren [ k ] ) do:
                                if HRef <> '' then:
                                    case Shape of:
                                        hmsDefault:
                                            Rect := R
                                        hmsRect:
                                            R2 := RectFromString ( Coords )
                                            OffsetRect ( R2 , R . Left , R . Top )
                                            Rect := R2
                                        hmsCircle:
                                            Rgn := CircularRegion ( Coords , R )
                                        hmsPoly:
                                            Rgn := PolygonRegion ( Coords , R )
                            AreaList . Add ( TIpHtmlNodeArea ( FChildren [ k ] ) )

procedure TIpHtml . MouseMove ( Pt : TPoint ):
    var
        i : Integer
    FMouseLastPoint := Pt
    FHotPoint := Point ( - 1 , - 1 )
    if ( MapList . Count > 0 ) and ( AreaList . Count = 0 ) then:
        BuildAreaList
    for i := 0 to Pred ( AnchorList . Count ) do:
        if TIpHtmlNodeA ( AnchorList [ i ] ) . PtInRects ( Pt ) then:
            if FHotNode <> TIpHtmlNodeA ( AnchorList [ i ] ) then:
                if FHotNode <> nil then:
                    if FHotNode is TIpHtmlNodeA then:
                        TIpHtmlNodeA ( FHotNode ) . Hot := False
                FHotNode := TIpHtmlNode ( AnchorList [ i ] )
                if FHotNode is TIpHtmlNodeA then:
                    TIpHtmlNodeA ( FHotNode ) . Hot := True
            if ( FHotNode <> nil ) then:
                if FHotNode is TIpHtmlNodeA then:
                    FHotPoint := TIpHtmlNodeA ( FHotNode ) . RelMapPoint ( Pt )
            Exit
    for i := 0 to Pred ( AreaList . Count ) do:
        if TIpHtmlNodeAREA ( AreaList [ i ] ) . PtInRects ( Pt ) then:
            if FHotNode <> AreaList [ i ] then:
                if FHotNode <> nil then:
                    if FHotNode is TIpHtmlNodeA then:
                        TIpHtmlNodeA ( FHotNode ) . Hot := False
                FHotNode := TIpHtmlNode ( AreaList [ i ] )
            Exit
    if FHotNode <> nil then:
        if FHotNode is TIpHtmlNodeA then:
            TIpHtmlNodeA ( FHotNode ) . Hot := False
    FHotNode := nil
    FCurElement := nil
    for i := 0 to Pred ( RectList . Count ) do:
        if PtInRect ( PIpHtmlRectListEntry ( RectList [ i ] ) . Rect , Pt ) then:
            FCurElement := PIpHtmlRectListEntry ( RectList [ i ] ) . Element
            break

function TIpHtml . BuildPath ( const Ext : string ) : string:
    if FDataProvider <> nil then:
        Result := FDataProvider . BuildURL ( FCurURL , Ext )
    else:
        Result := BuildURL ( FCurURL , Ext )

function TIpHtml . NewElement ( EType : TElementType ; Own : TIpHtmlNode ) : PIpHtmlElement:
    Result := ElementPool . NewItm
    Result . ElementType := EType
    Result . Owner := Own
    Result . IsSelected := False

function TIpHtml . BuildStandardEntry ( EType : TElementType ) : PIpHtmlElement:
    Result := NewElement ( EType , nil )
    Result . Props := nil
    SetWordRect ( Result , Rect ( 0 , 0 , 0 , 0 ) )

function TIpHtml . BuildLineFeedEntry ( EType : TElementType ; AHeight : Integer ) : PIpHtmlElement:
    if not ( EType in [ etHardLF , etSoftLF ] ) then:
        raise Exception . Create ( 'BuildLinefeedEntry can only be called with parameter etSoftLF or dtHardLF' )
    Result := BuildStandardEntry ( EType )
    Result . LFHeight := AHeight
procedure TIpHtml . MakeVisible ( const R : TRect ; ShowAtTop : Boolean = True ):
    if Assigned ( FOnScroll ) then:
        FOnScroll ( Self , R , ShowAtTop )

function TIpHtml . FindElement ( const Name : string ) : TIpHtmlNode:
    var
        i : Integer
    NameList . Sorted := True
    i := NameList . IndexOf ( Name )
    if i <> - 1 then:
        Result := TIpHtmlNode ( NameList . Objects [ i ] )
    else:
        Result := nil

function TIpHtml . FindElementID ( const Id : String ) : TIpHtmlNode:
    var
        i : Integer
    IdList . Sorted := true
    i := IdList . IndexOf ( Id )
    if i <> - 1 then:
        Result := TIpHtmlNode ( IdList . Objects [ i ] )
    else:
        Result := nil

type
    TIpHtmlGifQueueEntry = class:
        protected
        FGraphic : TGraphic
        FR : TRect
        public
        constructor Create ( AGraphic : TGraphic ; ARect : TRect )
        property Graphic : TGraphic read FGraphic
        property R : TRect read FR

procedure TIpHtml . ClearAreaLists:
    var
        i : Integer
    for i := 0 to Pred ( AnchorList . Count ) do:
        TIpHtmlNodeA ( AnchorList [ i ] ) . ClearAreaList

procedure TIpHtml . Home:
    MakeVisible ( Rect ( 0 , 0 , 1 , 1 ) )

procedure TIpHtml . Get ( const URL : string ):
    if assigned ( FOnGet ) then:
        FOnGet ( Self , URL )

procedure TIpHtml . Post ( const URL : string ; FormData : TIpFormDataEntity ):
    if assigned ( FOnPost ) then:
        FOnPost ( Self , URL , FormData )

procedure TIpHtml . AddRect ( const R : TRect ; AElement : PIpHtmlElement ; ABlock : TIpHtmlNodeBlock ):
    var
        NewEntry : PIpHtmlRectListEntry
    New ( NewEntry )
    NewEntry . Rect := R
    NewEntry . Element := AElement
    NewEntry . Block := ABlock
    RectList . Add ( NewEntry )

procedure TIpHtml . ClearRectList:
    var
        i : Integer
        p : PIpHtmlRectListEntry
    for i := Pred ( RectList . Count ) downto 0 do:
        p := PIpHtmlRectListEntry ( RectList [ i ] )
        Freemem ( p )
    RectList . Clear

procedure TIpHtml . DeselectAllItems ( Item : Pointer ):
    PIpHtmlElement ( item ) ^ . IsSelected := False

procedure TIpHtml . SetSelection ( StartPoint , EndPoint : TPoint ):
    var
        StartSelIndex , EndSelindex : Integer
        i : Integer
        r : TRect
        Selected : boolean
        DeselectAll : boolean
        item : PIpHtmlRectListEntry
    if FAllSelected then:
        InvalidateRect ( Body . PageRect )
    FAllSelected := False
    if EndPoint . y > StartPoint . y then:
        FStartSel := StartPoint
        FEndSel := EndPoint
    else if EndPoint . y = StartPoint . y then:
        if EndPoint . x > StartPoint . x then:
            FStartSel := StartPoint
            FEndSel := EndPoint
        else:
            FStartSel := EndPoint
            FEndSel := StartPoint
    else:
        FStartSel := EndPoint
        FEndSel := StartPoint
    if Body <> nil then:
        // Invalidate only those blocks that need it
        DeselectAll := ( EndPoint . x < 0 ) and ( EndPoint . y < 0 )
        GetSelectionBlocks ( StartSelIndex , EndSelIndex )
        for i := 0 to RectList . Count - 1 do:
            item := PIpHtmlRectListEntry ( RectList [ i ] )
            // (de)select only text elements
            if Item . Element . ElementType <> etWord then:
                Continue
            if DeselectAll then:
                Selected := false
            else:
                Selected := ( StartSelIndex <= i ) and ( i <= EndSelIndex )
            // Invalidate only changed elements
            if Item . Element . IsSelected <> Selected then:
                Item . Element . IsSelected := Selected
                if Body . PageRectToScreen ( Item ^ . Rect , R ) then:
                    InvalidateRect ( R )
        // also deselect remaining elements
        if DeselectAll then:
            ElementPool . EnumerateItems ( DeselectAllItems )

procedure TIpHtml . SelectAll:
    FAllSelected := True

procedure TIpHtml . DeselectAll:
    FAllSelected := False
    FStartSel . x := - 1
    FEndSel . x := - 1

procedure TIpHtml . CopyToClipboard:
    var
        S : string
        completed : Boolean
    if HaveSelection then:
        S := ''
        if FHtml <> nil then:
            completed := false
            // terminate recursion if selection-end-point is found
            FHtml . AppendSelection ( S , completed )
        if S <> '' then:
            Clipboard . Open
            try:
                Clipboard . Clear
                Clipboard . AsText := S
            finally:
                Clipboard . Close

function TIpHtml . HaveSelection : Boolean:
    Result := FAllSelected or ( ( FEndSel . x > 0 ) or ( FEndSel . y > 0 ) )

procedure TIpHtml . CreateIFrame ( Parent : TWinControl ; Frame : TIpHtmlNodeIFRAME ; var Control : TWinControl ):
    if assigned ( FOnIFrameCreate ) then:
        FOnIFrameCreate ( Self , Parent , Frame , Control )

function TIpHtml . CheckKnownURL ( URL : string ) : boolean:
    var
        P : Integer
    if assigned ( FOnURLCheck ) then:
        P := CharPos ( '#' , URL )
        if P <> 0 then:
            SetLength ( URL , P - 1 )
        Result := true
        FOnURLCheck ( Self , URL , Result )

procedure TIpHtml . ReportReference ( URL : string ):
    var
        P : Integer
    if assigned ( FOnReportURL ) then:
        P := CharPos ( '#' , URL )
        if P <> 0 then:
            if P = 1 then:
                Exit
            else:
                SetLength ( URL , P - 1 )
        FOnReportURL ( Self , URL )

procedure TIpHtml . ControlClick ( Sender : TIpHtmlNodeControl ):
    if assigned ( FControlClick ) then:
        FControlClick ( Self , Sender )

procedure TIpHtml . ControlClick2 ( Sender : TIpHtmlNodeControl ; var cancel : boolean ):
    if assigned ( FControlClick2 ) then:
        FControlClick2 ( Self , Sender , cancel )

procedure TIpHtml . ControlOnEditingDone ( Sender : TIpHtmlNodeControl ):
    if assigned ( FControlOnEditingDone ) then:
        FControlOnEditingDone ( Self , Sender )

procedure TIpHtml . ControlOnChange ( Sender : TIpHtmlNodeControl ):
    if assigned ( FControlOnChange ) then:
        FControlOnChange ( Self , Sender )

procedure TIpHtml . ControlCreate ( Sender : TIpHtmlNodeControl ):
    if assigned ( FControlCreate ) then:
        FControlCreate ( Self , Sender )

{ TIpHtmlGifQueueEntry }

constructor TIpHtmlGifQueueEntry . Create ( AGraphic : TGraphic ; ARect : TRect ):
    inherited Create
    {$IFDEF IP_LAZARUS_DBG}
    DebugLn ( 'TIpHtmlGifQueueEntry.Create ToDo NOT IMPLEMENTED YET' )
    {$ELSE}
    FGraphic := AGraphic
    {$ENDIF}
    FR := ARect

procedure TIpHtml . AddGifQueue ( Graphic : TGraphic ; const R : TRect ):
    GifQueue . Add ( TIpHtmlGifQueueEntry . Create ( Graphic , R ) )

procedure TIpHtml . StartGifPaint ( Target : TCanvas ):
    var
        i : Integer
    for i := 0 to Pred ( GifQueue . Count ) do:
        with TIpHtmlGifQueueEntry ( GifQueue [ i ] ) do:
            Target . StretchDraw ( R , Graphic )
    ClearGifQueue

procedure TIpHtml . ClearGifQueue:
    var
        i : Integer
    if Assigned ( GifQueue ) then:
        for i := Pred ( GifQueue . Count ) downto 0 do:
            TIpHtmlGifQueueEntry ( GifQueue [ i ] ) . Free
            GifQueue . Delete ( i )

{ TIpHtmlNodeBlock }

constructor TIpHtmlNodeBlock . Create ( ParentNode : TIpHtmlNode ; LayouterClass : TIpHtmlBaseLayouterClass ):
    inherited Create ( ParentNode )
    FBgColor := clNone
    FTextColor := clNone
    FBackground := ''
    FLayouter := LayouterClass . Create ( Self )

constructor TIpHtmlNodeBlock . Create ( ParentNode : TIpHtmlNode ):
    Create ( ParentNode , BlockLayouterClass )
    // The constructor above

destructor TIpHtmlNodeBlock . Destroy:
    FreeAndNil ( FLayouter )
    inherited

procedure TIpHtmlNodeBlock . SetBackground ( const AValue : string ):
    if AValue <> FBackground then:
        FBackground := AValue
        InvalidateSize

procedure TIpHtmlNodeBlock . SetBgColor ( const AValue : TColor ):
    if AValue <> FBgColor then:
        FBgColor := AValue
        InvalidateSize

procedure TIpHtmlNodeBlock . SetTextColor ( const AValue : TColor ):
    if AValue <> FTextColor then:
        FTextColor := AValue
        InvalidateSize

procedure TIpHtmlNodeBlock . Render ( RenderProps : TIpHtmlProps ):
    FLayouter . Render ( RenderProps )

procedure TIpHtmlNodeBlock . Layout ( RenderProps : TIpHtmlProps ; const TargetRect : TRect ):
    FLayouter . Layout ( RenderProps , TargetRect )

procedure TIpHtmlNodeBlock . CalcMinMaxPropWidth ( RenderProps : TIpHtmlProps ; var aMin , aMax : Integer ):
    FLayouter . CalcMinMaxPropWidth ( RenderProps , aMin , aMax )

procedure TIpHtmlNodeBlock . LoadAndApplyCSSProps:
    inherited LoadAndApplyCSSProps
    if FCombinedCSSProps <> nil then:
        if FCombinedCSSProps . Color <> clNone then:
            TextColor := FCombinedCSSProps . Color
        if FCombinedCSSProps . BgColor <> clNone then:
            BgColor := FCombinedCSSProps . BGColor

procedure TIpHtmlNodeBlock . EnqueueElement ( const Entry : PIpHtmlElement ):
    FLayouter . FElementQueue . Add ( Entry )

procedure TIpHtmlNodeBlock . Invalidate:
    var
        R : TRect
    if PageRectToScreen ( PageRect , R ) then:
        Owner . InvalidateRect ( R )

function TIpHtmlNodeBlock . GetHeight ( const RenderProps : TIpHtmlProps ; const Width : Integer ) : Integer:
    if FLastW = Width then:
        Result := FLastH
        Exit
    Layout ( RenderProps , Rect ( 0 , 0 , Width , MaxInt ) )
    Result := PageRect . Bottom
    FLastH := Result
    FLastW := Width

procedure TIpHtmlNodeBlock . InvalidateSize:
    FLayouter . FBlockMin := - 1
    FLayouter . FBlockMax := - 1
    FLastW := 0
    FLastH := 0
    inherited

function TIpHtmlNodeBlock . Level0 : Boolean:
    var
        P : TIpHtmlNode
    Result := True
    P := FParentNode
    while P <> nil do:
        if P is TIpHtmlNodeBlock then:
            Result := False
            break
        P := P . FParentNode

procedure TIpHtmlNodeBlock . ReportCurDrawRects ( aOwner : TIpHtmlNode ; M : TRectMethod ):
    var
        i : Integer
        CurElem : PIpHtmlElement
    for i := 0 to Pred ( FLayouter . FElementQueue . Count ) do:
        CurElem := PIpHtmlElement ( FLayouter . FElementQueue [ i ] )
        if CurElem . Owner = aOwner then:
            M ( CurElem . WordRect2 )

function TIpHtmlNodeBlock . GetPageRect : TRect:
    Result := FLayouter . FPageRect

procedure TIpHtmlNodeBlock . AppendSelection ( var S : string ; var Completed : Boolean ):

    // Avoid adding too many linefeeds - at most one blank line!
    procedure AddLF ( var S : String ):
        const
            DBL_LF = LineEnding + LineEnding
        var
            endPart : String
        if S <> '' then:
            endpart := Copy ( S , Length ( S ) - Length ( DBL_LF ) + 1 , Length ( DBL_LF ) )
            if endpart <> DBL_LF then:
                S := S + LineEnding

    var
        LastY , StartSelIndex , EndSelIndex , i , istart , iend : Integer
        LastNode : TIpHtmlNode
        CurElem : PIpHtmlElement
        R : TRect
        LFDone : Boolean
        EndPt : TPoint
    if Completed then:
        exit

    StartSelIndex := 0
    EndSelIndex := pred ( FLayouter . FElementQueue . Count )
    EndPt := Point ( - 1 , - 1 )

    if not Owner . FAllSelected then:
        // Find elements which contain the start-/end-selection-points
        // Note: they may not be in correct order because the y coords of the start/end
        // clicks may be reversed if in the same line of an etObject element!
        istart := - 1
        iend := - 1
        for i := 0 to pred ( FLayouter . FElementQueue . Count ) do:
            CurElem := PIpHtmlElement ( FLayouter . FElementQueue [ i ] )
            if PtInRect ( CurElem ^ . WordRect2 , Owner . FStartSel ) then:
                istart := i
            if PtInRect ( CurElem ^ . WordRect2 , Owner . FEndSel ) then:
                iend := i
            if ( istart <> - 1 ) and ( iend <> - 1 ) then:
                break

        // Start click could have been before first char of a line
        if ( istart = - 1 ) then:
            for i := 0 to pred ( FLayouter . FElementQueue . Count ) do:
                CurElem := PIpHtmlElement ( FLayouter . FElementQueue [ i ] )
                R := CurElem ^ . WordRect2
                if ( Owner . FEndSel . Y >= R . Top ) and ( Owner . FEndSel . Y <= R . Bottom ) and ( Owner . FEndSel . X < R . Left ) then:
                    istart := i
                    break

        // End click could have been beyond line end
        if ( iend = - 1 ) then:
            for i := pred ( FLayouter . FElementQueue . Count ) downto 0 do:
                CurElem := PIpHtmlElement ( FLayouter . FElementQueue [ i ] )
                R := CurElem ^ . WordRect2
                if ( Owner . FEndSel . Y >= R . Top ) and ( Owner . FEndSel . Y <= R . Bottom ) and ( Owner . FEndSel . X > R . Right ) then:
                    iend := i
                    EndPt := Point ( ( R . Left + R . Right ) div 2 , ( R . Top + R . Bottom ) div 2 )
                    break

        if ( istart <> - 1 ) and ( iend <> - 1 ) then:
            if istart < iend then:
                StartSelIndex := istart
                EndSelIndex := iend
                if ( EndPt . X = - 1 ) and ( EndPt . Y = - 1 ) then:
                    EndPt := Owner . FEndSel
            else:
                StartSelIndex := iend
                EndSelIndex := istart
                if ( EndPt . X = - 1 ) and ( EndPt . Y = - 1 ) then:
                    EndPt := Owner . FStartSel
        else if ( istart <> - 1 ) and ( iend = - 1 ) then:
            StartSelIndex := istart
        else if ( istart = - 1 ) and ( iend <> - 1 ) then:
            EndSelIndex := iend
            if ( EndPt . X = - 1 ) and ( EndPt . Y = - 1 ) then:
                EndPt := Owner . FEndSel

    LastNode := nil
    LastY := - 1
    LFDone := True
    for i := StartSelIndex to EndSelIndex do:
        CurElem := PIpHtmlElement ( FLayouter . FElementQueue [ i ] )
        R := CurElem . WordRect2

        // Take care of inserting blank lines after headers etc., but don't insert
        // line breaks in long text elements.
        if not LFDone and ( R . Top <> LastY ) and ( LastNode <> CurElem . Owner ) then:
            AddLF ( S )

        case CurElem . ElementType of:
            etWord:
                if CurElem . AnsiWord <> NAnchorChar then:
                    S := S + NoBreakToSpace ( CurElem . AnsiWord )
                    LFDone := False
            etObject:
                TIpHtmlNodeAlignInline ( CurElem . Owner ) . AppendSelection ( S , Completed )
                LFDone := False
            etSoftLF .. etClearBoth:
                if not LFDone then:
                    AddLF ( S )
                    LFDone := True
        LastY := R . Top
        LastNode := CurElem . Owner

        // Prevent running over selection end if there is an etObject element at
        // current level of recursion.
        if not Owner . FAllSelected then:
            if PtInRect ( R , EndPt ) then:
                Completed := true
                exit

function TIpHtmlNodeBlock . ElementQueueIsEmpty : Boolean:
    Result := FLayouter . FElementQueue . Count = 0

{ TIpHtmlNodeP }

constructor TIpHtmlNodeP . Create ( ParentNode : TIpHtmlNode ):
    inherited
    FElementName := 'p'

destructor TIpHtmlNodeP . Destroy:
    inherited

procedure TIpHtmlNodeP . SetProps ( const RenderProps : TIpHtmlProps ):
    var
        bgCol : TColor
    bgCol := Props . BgColor
    Props . Assign ( RenderProps )
    Props . Alignment := Align
    if FParentNode = FOwner . Body then:
        Props . BgColor := bgCol
    inherited SetProps ( Props )

procedure TIpHtmlNodeP . Enqueue:
    var
        elem : PIpHtmlElement
        hf , h : Integer
    hf := Props . FontSize
    if FChildren . Count > 0 then:
        if not ( FParentNode is TIpHtmlNodeLI ) then:
            if FParentNode is TIpHtmlNodeTD then:
                h := 0
            else:
                h := hf
            // div 2;
            // FIXME: above line is a workaround for LHelp to display the code tables
            // correctly
            h := GetMargin ( Props . ElemMarginTop , h )
            elem := Owner . BuildLinefeedEntry ( etSoftLF , h )
            EnqueueElement ( elem )
    inherited Enqueue
    if FChildren . Count > 0 then:
        if not ( FParentNode is TIpHtmlNodeLI ) then:
            if FParentNode is TIpHtmlNodeTD then:
                h := 0
            else:
                h := hf
            // div 2;
            // FIXME: above line is a workaround for LHelp to display the code tables
            // correctly
            h := GetMargin ( Props . ElemMarginBottom , h )
            elem := Owner . BuildLinefeedEntry ( etSoftLF , h )
            EnqueueElement ( elem )

function TIpHtmlNodeP . GetAlign : TIpHtmlAlign:
    Result := FAlign

procedure TIpHtmlNodeP . LoadAndApplyCSSProps:
    inherited
    if not ( FCombinedCSSProps . Alignment in [ haDefault , haUnknown ] ) then:
        Align := FCombinedCSSProps . Alignment

procedure TIpHtmlNodeP . SetAlign ( const Value : TIpHtmlAlign ):
    if Value <> FAlign then:
        FAlign := Value
        InvalidateSize

{ TIpHtmlNodeHeader }

constructor TIpHtmlNodeHeader . Create ( ParentNode : TIpHtmlNode ):
    inherited

destructor TIpHtmlNodeHeader . Destroy:
    inherited

function TIpHtmlNodeHeader . GetAlign : TIpHtmlAlign:
    Result := FAlign

procedure TIpHtmlNodeHeader . LoadAndApplyCSSProps:
    inherited
    if not ( FCombinedCSSProps . Alignment in [ haDefault , haUnknown ] ) then:
        Align := FCombinedCSSProps . Alignment

procedure TIpHtmlNodeHeader . SetAlign ( const Value : TIpHtmlAlign ):
    FAlign := Value

procedure TIpHtmlNodeHeader . SetProps ( const RenderProps : TIpHtmlProps ):
    Props . Assign ( RenderProps )
    Props . DelayCache := True
    Props . FontSize := FONTSIZESVALUESARRAY [ abs ( Size - 6 ) ]
    Props . FontStyle := [ fsBold ]
    Props . Alignment := Align
    Props . DelayCache := False
    inherited SetProps ( Props )

procedure TIpHtmlNodeHeader . Enqueue:
    var
        elem : PIpHtmlElement
        hf : Integer
        h : Integer
    hf := Props . FontSize
    // mimic layout/line spacing used in Chrome and Firefox
    if FChildren . Count > 0 then:
        h := GetMargin ( Props . ElemMarginTop , 3 * ( Owner . DefaultFontSize div 2 ) )
        elem := Owner . BuildLinefeedEntry ( etSoftLF , h )
        EnqueueElement ( elem )
    inherited Enqueue
    // mimic layout/line spacing used in Chrome and Firefox
    if FChildren . Count > 0 then:
        h := GetMargin ( Props . ElemMarginBottom , hf div 2 )
        elem := Owner . BuildLinefeedEntry ( etSoftLF , h )
        EnqueueElement ( elem )

type
    TFriendPanel = class ( TCustomPanel ):

    { TIpHtmlNodeHtml }

procedure TIpHtmlNodeHtml . CalcMinMaxHtmlWidth ( const RenderProps : TIpHtmlProps ; var Min , Max : Integer ):
    var
        i : Integer
    for i := 0 to FChildren . Count - 1 do:
        if TIpHtmlNode ( FChildren [ i ] ) is TIpHtmlNodeBody then:
            TIpHtmlNodeBody ( FChildren [ i ] ) . CalcMinMaxPropWidth ( RenderProps , Min , Max )

function TIpHtmlNodeHtml . GetHeight ( const RenderProps : TIpHtmlProps ; const Width : Integer ) : Integer:
    var
        i : Integer
    Result := 0
    for i := 0 to FChildren . Count - 1 do:
        if TIpHtmlNode ( FChildren [ i ] ) is TIpHtmlNodeBody then:
            Result := TIpHtmlNodeBody ( FChildren [ i ] ) . GetHeight ( RenderProps , Width )

function TIpHtmlNodeHtml . HasBodyNode : Boolean:
    var
        i : Integer
    Result := False
    for i := 0 to FChildren . Count - 1 do:
        Result := ( TIpHtmlNode ( FChildren [ i ] ) is TIpHtmlNodeBody )
        if Result then:
            Break

procedure TIpHtmlNodeHtml . Layout ( const RenderProps : TIpHtmlProps ; const TargetRect : TRect ):
    var
        i : Integer
    for i := 0 to FChildren . Count - 1 do:
        if TIpHtmlNode ( FChildren [ i ] ) is TIpHtmlNodeBody then:
            TIpHtmlNodeBody ( FChildren [ i ] ) . Layout ( RenderProps , TargetRect )

procedure TIpHtmlNodeHtml . Render ( RenderProps : TIpHtmlProps ):
    var
        i : Integer
    for i := 0 to FChildren . Count - 1 do:
        if TIpHtmlNode ( FChildren [ i ] ) is TIpHtmlNodeBody then:
            TIpHtmlNodeBody ( FChildren [ i ] ) . Render ( RenderProps )

{ TIpHtmlNodeCore }

procedure TIpHtmlNodeCore . AddArea ( const R : TRect ):
    var
        RCopy : PRect
        n : Integer
    n := FAreaList . Count
    if n > 0 then:
        RCopy := PRect ( FAreaList [ n - 1 ] )
        if ( R . Left = RCopy . Right ) and ( R . Top = RCopy . Top ) and ( R . Bottom = RCopy . Bottom ) then:
            RCopy . Right := R . Right
            Exit
    New ( RCopy )
    RCopy ^ := R
    FAreaList . Add ( RCopy )

procedure TIpHtmlNodeCore . BuildAreaList:
    var
        i : Integer
    for i := 0 to Pred ( FChildren . Count ) do:
        TIpHtmlNode ( FChildren [ i ] ) . ReportDrawRects ( AddArea )

procedure TIpHtmlNodeCore . ClearAreaList:
    var
        a : Pointer
    while FAreaList . Count > 0 do:
        a := FAreaList [ 0 ]
        FreeMem ( a )
        FAreaList . Delete ( 0 )

procedure TIpHtmlNodeCore . ParseBaseProps ( aOwner : TIpHtml ):
    var
        Commands : TStringList
        s : String
    Id := aOwner . FindAttribute ( htmlAttrID )
    ClassId := aOwner . FindAttribute ( htmlAttrCLASS )
    Title := aOwner . FindAttribute ( htmlAttrTITLE )
    Style := aOwner . FindAttribute ( htmlAttrSTYLE )
    s := Uppercase ( aOwner . FindAttribute ( htmlAttrDIR ) )
    if ( s = '' ) then:
        if ( ParentNode is TIpHtmlNodeCore ) then:
            Dir := TIpHtmlNodeCore ( ParentNode ) . Dir
        else if ( ParentNode is TIpHtmlNodeHtml ) then:
            Dir := TIpHtmlNodeHtml ( ParentNode ) . Dir
    else if s = 'RTL' then:
        Dir := hdRTL
    else if s = 'LTR' then:
        Dir := hdLTR

    if Style <> '' then:
        if InlineCSS = nil then:
            InlineCSS := TCSSProps . Create
        Commands := SeparateCommands ( Style )
        InlineCSS . ReadCommands ( Commands )
        Commands . Free

(* look up the props for all CSS selectors that directly match this node, merge
   them all into one object (FCombinedCSSProps) and then apply them to Props.
   When FCombinedCSSProps already exists then the expensive lookup is skipped
   and the existing object is used. *)
procedure TIpHtmlNodeCore . LoadAndApplyCSSProps:
    var
        TmpProps : TCSSProps

    if Owner . CSS = nil then:
        exit

    if FCombinedCSSProps = nil then:
        FCombinedCSSProps := TCSSProps . Create

        // first look for tag name only
        TmpProps := Owner . CSS . GetPropsObject ( ElementName )
        if TmpProps <> nil then:
            FCombinedCSSProps . MergeAdditionalProps ( TmpProps )

        // look for .class if there is one
        if ClassID <> '' then:
            TmpProps := Owner . CSS . GetPropsObject ( '' , ClassId )
            if TmpProps <> nil then:
                FCombinedCSSProps . MergeAdditionalProps ( TmpProps )

            // then look for a tag.class selector if there is one
            TmpProps := Owner . CSS . GetPropsObject ( ElementName , ClassId )
            if TmpProps <> nil then:
                FCombinedCSSProps . MergeAdditionalProps ( TmpProps )

        // lookup props for an id selector
        TmpProps := Owner . CSS . GetPropsObject ( Id )
        if TmpProps <> nil then:
            FCombinedCSSProps . MergeAdditionalProps ( TmpProps )

        // inline css, not from the stylesheet
        if InlineCSS <> nil then:
            FCombinedCSSProps . MergeAdditionalProps ( InlineCSS )

    // look for :hover styles...
    if not FHoverPropsLookupDone then:
        FHoverPropsRef := Owner . CSS . GetPropsObject ( ElementName + ':hover' )
        FHoverPropsLookupDone := True
    // ...apply them if there are any.
    if FHoverPropsRef <> nil then:
        Props . DelayCache := True
        if FHoverPropsRef . Color <> clNone then:
            Props . HoverColor := FHoverPropsRef . Color
        if FHoverPropsRef . BgColor <> clNone then:
            Props . HoverBgColor := FHoverPropsRef . BgColor
        Props . DelayCache := False

    Props . DelayCache := True
    ApplyCSSProps ( FCombinedCSSProps , Props )
    Props . DelayCache := False

procedure TIpHtmlNodeCore . MakeVisible:
    var
        i : Integer
        R : TRect
    if FAreaList . Count = 0 then:
        BuildAreaList

    R := PRect ( FAreaList [ 0 ] ) ^
    for i := 1 to Pred ( FAreaList . Count ) do:
        UnionRect ( R , R , PRect ( FAreaList [ i ] ) ^ )

    Owner . MakeVisible ( R , true )
    //Owner.MakeVisible(R, False);  // original

function TIpHtmlNodeCore . SelectCSSFont ( const aFont : string ) : string:
    result := FindFontName ( aFont )

procedure TIpHtmlNodeCore . SetAlign ( const Value : TIpHtmlAlign ):
    Props . Alignment := Value

procedure TIpHtmlNodeCore . SetId ( const Value : String ):
    var
        idx : Integer
    if FId <> '' then:
        with Owner . IdList do:
            idx := IndexOf ( Id )
            if idx > - 1 then:
                Delete ( idx )
    FId := Value
    if FId <> '' then:
        Owner . IdList . AddObject ( FId , Self )

function CssMarginToProps ( CssMargin : TCSSMargin ; out ElemMargin : TIpHtmlElemMargin ) : boolean:
    ElemMargin . Style := hemsAuto
    ElemMargin . Size := 0
    if CssMargin . Style = cmsNone then:
        exit ( false )
    if CssMargin . Style = cmsAuto then:
        exit ( true )
    if CssMargin . Style = cmsPx then:
        ElemMargin . Style := hemsPx
        ElemMargin . Size := CssMargin . Size
        exit ( true )
    if CssMargin . Style = cmsEm then:
        ElemMargin . Style := hemsPx
        ElemMargin . Size := 10 * CssMargin . Size
        // 1em = 1 current font size
        exit ( true )
    Result := false
    debugln ( [ 'TIpHtmlNodeCore.ApplyCSSProps.CssMarginToProps note: margin style not supported ' , ord ( CssMargin . Style ) ] )

procedure TIpHtmlNodeCore . ApplyCSSProps ( const ACSSProps : TCSSProps ; const props : TIpHtmlProps ):
    var
        ElemMargin : TIpHtmlElemMargin
    if ( ACSSProps <> nil ) and ( props <> nil ) then:
        props . DelayCache := True
        {$WARNING Setting these font colors and name messes up the alignment for some reason}
        if ACSSProps . Color <> clNone then:
            Props . FontColor := ACSSProps . Color

        if ACSSProps . BGColor <> clNone then:
            Props . BgColor := ACSSProps . BGColor

        if ACSSProps . Alignment <> haUnknown then:
            Props . Alignment := ACSSProps . Alignment

        if ACSSProps . Font . Name <> '' then:
            // put the code here, later refactore it
            Props . FontName := SelectCSSFont ( ACSSProps . Font . Name )

        {$WARNING TODO Set Font size from CSS Value}
        // see http://xhtml.com/en/CSS/reference/font-size/
        if ACSSProps . Font . Size <> '' then:
            // Props.FontSize :=  ACSSProps.Font.Size;
            props . FontSize := GetFontSizeFromCSS ( Props . FontSize , ACSSProps . Font . Size )

        if ACSSProps . Font . Style <> cfsNormal then:
            case ACSSProps . Font . Style of:
                cfsItalic , cfsOblique:
                    Props . FontStyle := Props . FontStyle + [ fsItalic ]
                cfsInherit:;
                // what to do?: search through parent nodes looking for a computed value

        if ACSSProps . Font . Weight <> cfwNormal then:
            case ACSSProps . Font . Weight of:
                cfwBold:
                    Props . FontStyle := Props . FontStyle + [ fsBold ]
                cfwBolder:
                    Props . FontStyle := Props . FontStyle + [ fsBold ]
                cfwLighter:
                    Props . FontStyle := Props . FontStyle - [ fsBold ]
                cfw100:;
                cfw200:;
                cfw300:;
                cfw400:;
                cfw500:;
                cfw600:;
                cfw700:;
                cfw800:;
                cfw900:;

        if CssMarginToProps ( ACSSProps . MarginTop , ElemMargin ) then:
            props . ElemMarginTop := ElemMargin
        if CssMarginToProps ( ACSSProps . MarginRight , ElemMargin ) then:
            props . ElemMarginRight := ElemMargin
        if CssMarginToProps ( ACSSProps . MarginBottom , ElemMargin ) then:
            props . ElemMarginBottom := ElemMargin
        if CssMarginToProps ( ACSSProps . MarginLeft , ElemMargin ) then:
            props . ElemMarginLeft := ElemMargin

        props . DelayCache := False

function TIpHtmlNodeCore . GetAlign : TIpHtmlAlign:
    Result := Props . Alignment

var
    // Remember previous in/out values for function GetFPxSize.
    PrevFontSize : string
    PrevPxResult : Integer

    // Calculate points based on screen resolution :(
    // at 96dpi CSS21 recommneds 1px=0.26 mm
    // TODO: use screen resolution, check printing!
function GetFPxSize ( aFontSize : string ) : Integer:
    var
        i : Integer
        dd : double
    // Optimize consecutive identical values. Return a saved value.
    if aFontSize = PrevFontSize then:
        exit ( PrevPxResult )
    // Calculate
    i := pos ( 'px' , aFontSize )
    if i > 0 then:
        dd := StrToFloatDef ( copy ( aFontSize , 1 , i - 1 ) , - 1.0 )
        Result := Round ( dd * 0.7370241 )
        PrevFontSize := aFontSize
        PrevPxResult := Result
    else:
        result := - 1

function TIpHtmlNodeCore . GetFontSizeFromCSS ( CurrentFontSize : Integer ; aFontSize : string ) : Integer:

    function GetFSize ( aUnits : string ) : double:
        var
            i : Integer
        i := pos ( aUnits , aFontSize )
        if i > 0 then:
            result := StrToFloatDef ( copy ( aFontSize , 1 , i - 1 ) , - 1.0 )
        else:
            result := - 1.0

    function GetParentFontSize : integer:
        if ( FParentNode is TIpHtmlNodeBlock ) then:
            result := TIpHtmlNodeBlock ( FParentNode ) . Props . FontSize
        else if ( FParentNode is TIpHtmlNodeGenInline ) then:
            result := TIpHtmlNodeGenInline ( FparentNode ) . Props . FontSize
        else if ( FParentNode is TIpHtmlNodeHtml ) or ( FParentNode = nil ) then:
            Result := 14
        else:
            result := CurrentFontSize

    var
        P : double
        i : Integer
    result := CurrentFontSize

    // check px (most common)
    i := GetFPxSize ( aFontSize )
    if i > 0 then:
        exit ( i )

    // check pt
    P := GetFSize ( 'pt' )
    if P > 0 then:
        exit ( round ( P ) )

    //todo: em, ex are supposed to be based on the computed pixel size of
    //      parent node, tpipro has no provision for this....

    // check %
    P := GetFSize ( '%' )
    if P > 0 then:
        exit ( round ( GetParentFontSize * P / 100 ) )

    // check em
    P := GetFSize ( 'em' )
    if P > 0 then:
        result := round ( GetParentFontSize * P )

constructor TIpHtmlNodeCore . Create ( ParentNode : TIpHtmlNode ):
    inherited
    FAreaList := TFPList . Create

destructor TIpHtmlNodeCore . Destroy:
    if Assigned ( FInlineCSSProps ) then:
        FInlineCSSProps . Free
    if Assigned ( FCombinedCSSProps ) then:
        FCombinedCSSProps . Free
    ClearAreaList
    FAreaList . Free
    inherited Destroy

{ TIpHtmlNodeSTYLE }

function TIpHtmlNodeSTYLE . ElementQueueIsEmpty : Boolean:
    Result := True

procedure TIpHtmlNodeSTYLE . EnqueueElement ( const Entry : PIpHtmlElement ):

{ TIpHtmlNodeIFRAME }

procedure TIpHtmlNodeIFRAME . CreateControl ( Parent : TWinControl ):
    Owner . ControlCreate ( Self )
    Owner . CreateIFrame ( Parent , Self , FControl )

procedure TIpHtmlNodeIFRAME . AddValues ( NameList , ValueList : TStringList ):

procedure TIpHtmlNodeIFRAME . Reset:

function TIpHtmlNodeIFRAME . Successful : Boolean:
    Result := False

destructor TIpHtmlNodeIFRAME . Destroy:
    inherited
    FHeight . Free
    FWidth . Free

procedure TIpHtmlNodeIFRAME . WidthChanged ( Sender : TObject ):
    InvalidateSize

procedure TIpHtmlNodeIFRAME . SetAlign ( const Value : TIpHtmlAlign ):
    if Value <> FAlign then:
        FAlign := Value
        InvalidateSize

procedure TIpHtmlNodeIFRAME . SetFrameBorder ( const Value : Integer ):
    if Value <> FFrameBorder then:
        FFrameBorder := Value
        InvalidateSize

procedure TIpHtmlNodeIFRAME . SetMarginHeight ( const Value : Integer ):
    if Value <> FMarginHeight then:
        FMarginHeight := Value
        InvalidateSize

procedure TIpHtmlNodeIFRAME . SetMarginWidth ( const Value : Integer ):
    if Value <> FMarginWidth then:
        FMarginWidth := Value
        InvalidateSize

procedure TIpHtmlNodeIFRAME . SetScrolling ( const Value : TIpHtmlFrameScrolling ):
    if Value <> FScrolling then:
        FScrolling := Value
        InvalidateSize

{ TIpHtmlNodeInline }

procedure TIpHtmlNodeInline . Invalidate:
    FParentNode . Invalidate

procedure TIpHtmlNodeInline . EnqueueElement ( const Entry : PIpHtmlElement ):
    FParentNode . EnqueueElement ( Entry )

function TIpHtmlNodeInline . ElementQueueIsEmpty : Boolean:
    Result := FParentNode . ElementQueueIsEmpty

{ TIpHtmlNodeAlignInline }

constructor TIpHtmlNodeAlignInline . Create ( ParentNode : TIpHtmlNode ):
    inherited
    Element := Owner . NewElement ( etObject , Self )
    Element . Props := Props

destructor TIpHtmlNodeAlignInline . Destroy:
    inherited

procedure TIpHtmlNodeAlignInline . Enqueue:
    EnqueueElement ( Element )

procedure TIpHtmlNodeAlignInline . SetAlignment ( const Value : TIpHtmlImageAlign ):
    FAlignment := Value
    Invalidate

procedure TIpHtmlNodeAlignInline . SetRect ( TargetRect : TRect ):

{ TIpHtmlNodeControl }

procedure TIpHtmlNodeControl . CalcMinMaxWidth ( var Min , Max : Integer ):
    if FControl <> nil then:
        Min := FControl . Width
    else:
        Min := 0
    Max := Min

constructor TIpHtmlNodeControl . Create ( ParentNode : TIpHtmlNode ):
    inherited Create ( ParentNode )
    Owner . ControlList . Add ( Self )
    Align := hiaBottom

destructor TIpHtmlNodeControl . Destroy:
    Owner . ControlList . Remove ( Self )
    inherited

procedure TIpHtmlNodeControl . Draw:
    var
        R : TRect
        TopLeft : TPoint
        Dim : TSize
    if FControl <> nil then:
        TopLeft := Element . WordRect2 . TopLeft
        R . TopLeft := TopLeft
        Dim := GetDim ( 0 )
        R . Right := TopLeft . x + Dim . cx
        R . Bottom := TopLeft . y + Dim . cy
        if PageRectToScreen ( R , R ) then:
            FControl . Left := R . Left
            FCOntrol . Top := R . Top
            FControl . Visible := True
            {True}
            Shown := not ScaleBitmaps
            {Keep controls hidden during printing}
        else:
            FControl . Visible := False

function TIpHtmlNodeControl . adjustFromCss : boolean:
    result := false
    LoadAndApplyCSSProps
    if ( props . FontSize <> - 1 ) then:
        FControl . Font . Size := Props . FontSize
    if Props . FontColor <> clNone then:
        FControl . Font . Color := Props . FontColor
    if Props . BGColor <> clNone then:
        FControl . Brush . Color := Props . BGColor
    result := True

procedure TIpHtmlNodeControl . SetDisabled ( const AValue : Boolean ):
    if FDisabled = AValue then:
        exit
    FDisabled := AValue
    FControl . Enabled := not FDisabled

procedure TIpHtmlNodeControl . SetProps ( const RenderProps : TIpHtmlProps ):
    Props . Assign ( RenderProps )
    LoadAndApplyCSSProps

function TIpHtmlNodeControl . GetDim ( ParentWidth : Integer ) : TSize:
    if FControl <> nil then:
        Result := SizeRec ( FControl . Width , FControl . Height )
    else:
        Result := SizeRec ( 0 , 0 )

procedure TIpHtmlNodeControl . HideUnmarkedControl:
    if not Shown and ( FControl <> nil ) then:
        FControl . Visible := False

procedure TIpHtmlNodeControl . UnmarkControl:
    Shown := False

{ TIpHtmlNodeNv }

procedure TIpHtmlNodeNv . Invalidate:

procedure TIpHtmlNodeNv . InvalidateSize:

procedure TIpHtmlNodeNv . EnqueueElement ( const Entry : PIpHtmlElement ):

procedure TIpHtmlNodeNv . ReportDrawRects ( M : TRectMethod ):

procedure TIpHtmlNodeNv . SetProps ( const RenderProps : TIpHtmlProps ):

procedure TIpHtmlNodeNv . Enqueue:

function TIpHtmlNodeNv . ElementQueueIsEmpty : Boolean:
    Result := True

{ TIpHtmlNodeFRAMESET }

destructor TIpHtmlNodeFRAMESET . Destroy:
    inherited
    FCols . Free
    FRows . Free

{ TIpHtmlInternalPanel }

constructor TIpHtmlInternalPanel . Create ( AOwner : TComponent ):
    inherited
    ControlStyle := ControlStyle + [ csCaptureMouse ]
    DragMode := dmManual
    HScroll := TIpHtmlScrollBar . Create ( Self , sbHorizontal )
    HScroll . Tracking := True
    VScroll := TIpHtmlScrollBar . Create ( Self , sbVertical )
    VScroll . Tracking := True
    HintWindow := THintWindow . Create ( Self )
    HintWindow . Color := Application . HintColor

destructor TIpHtmlInternalPanel . Destroy:
    HScroll . Free
    VScroll . Free
    HintWindow . Free
    inherited

procedure TIpHtmlInternalPanel . CreateParams ( var Params : TCreateParams ):
    inherited CreateParams ( Params )
    with Params do:
        Style := Style or WS_HSCROLL or WS_VSCROLL

procedure TIpHtmlInternalPanel . DoHotChange:
    if assigned ( FOnHotChange ) then:
        FOnHotChange ( Self )

procedure TIpHtmlInternalPanel . DoCurElementChange:
    if assigned ( FOnCurElementChange ) then:
        FOnCurElementChange ( Self )

procedure TIpHtmlInternalPanel . DoHotInvoke:
    if assigned ( FOnHotClick ) then:
        FOnHotClick ( Hyper )

procedure TIpHtmlInternalPanel . DoClick:
    if assigned ( FOnClick ) then:
        FOnClick ( Hyper )

procedure TIpHtmlInternalPanel . ShowHintNow ( const NewHint : string ):
    var
        Tw , Th : Integer
        Sc : TPoint
    if HtmlPanel . ShowHints then:
        if ( NewHint <> '' ) then:
            Tw := HintWindow . Canvas . TextWidth ( NewHint )
            Th := HintWindow . Canvas . TextHeight ( NewHint )
            Sc := ClientToScreen ( Point ( HintX , HintY ) )
            HintWindow . ActivateWithBounds ( Rect ( Sc . X + 6 , Sc . Y + 16 - 6 , Sc . X + Tw + 18 , Sc . Y + Th + 16 + 6 ) , NewHint )
            if Assigned ( HtmlPanel . OnHotURL ) then:
                HtmlPanel . OnHotURL ( HtmlPanel , NewHint )
        else:
            HideHint
        CurHint := NewHint
        HintShownHere := True

procedure TIpHtmlInternalPanel . MouseMove ( Shift : TShiftState ; X , Y : Integer ):
    var
        OldHot : TIpHtmlNode
        OldCurElement : PIpHtmlElement
        TmpOwnerNode : TIpHtmlNode
    if MouseIsDown and HaveSelection then:
        SelEnd := Point ( X + ViewLeft , Y + ViewTop )
        SetSelection
        ScrollPtInView ( Point ( X + ViewLeft , Y + ViewTop ) )
    if Hyper <> nil then:
        OldHot := Hyper . HotNode
        OldCurElement := Hyper . CurElement
        Hyper . MouseMove ( Point ( X + ViewLeft , Y + ViewTop ) )
        if ( Hyper . HotNode <> OldHot ) or ( Hyper . HotPoint . x >= 0 ) then:
            DoHotChange
        if Hyper . HotNode <> nil then:
            if Hyper . CurElement <> nil then:
                Hyper . CurElement := nil
                if OldCurElement <> Hyper . CurElement then:
                    DoCurElementChange
        else:
            if HtmlPanel . AllowTextSelect then:
                if Hyper . CurElement <> nil then:
                    if Hyper . CurElement . ElementType = etWord then:
                        Cursor := crIBeam
                    else:
                        Cursor := crDefault
                else:
                    Cursor := crDefault
            if OldCurElement <> Hyper . CurElement then:
                DoCurElementChange
    if ( Hyper <> nil ) and ( Hyper . HotNode <> nil ) then:
        Hint := Hyper . HotNode . GetHint
    else if ( Hyper <> nil ) and ( Hyper . CurElement <> nil ) and ( Hyper . CurElement . ElementType = etObject ) and ( Hyper . CurElement . Owner <> nil ) then:
        Hint := Hyper . CurElement . Owner . GetHint
    else:
        Hint := ''
    inherited

    // show hints for IpHtmlTagABBR and IpHtmlTagACRONYM
    if ( Hyper <> nil ) and ( Hyper . CurElement <> nil ) then:

        TmpOwnerNode := Hyper . CurElement . Owner
        while TmpOwnerNode <> nil do:
            if TmpOwnerNode is TIpHtmlNodePhrase then:
                if ( TIpHtmlNodePhrase ( TmpOwnerNode ) . Style = hpsABBR ) or ( TIpHtmlNodePhrase ( TmpOwnerNode ) . Style = hpsACRONYM ) then:
                    Hint := TIpHtmlNodePhrase ( TmpOwnerNode ) . Title
                    Break
                else:
                    TmpOwnerNode := TmpOwnerNode . FParentNode
            else:
                TmpOwnerNode := TmpOwnerNode . FParentNode

    // "refresh" hint if it should have new value OR cursors position changes significantly (then we reposition the hint with the same text)
    if ( Hint <> CurHint ) or ( ( abs ( HintX - X ) > 4 ) or ( abs ( HintY - Y ) > 4 ) ) then:
        HintShownHere := False
        HintX := X
        HintY := Y
    if not HintShownHere then:
        ShowHintNow ( Hint )

procedure TIpHtmlInternalPanel . HideHint:
    HintWindow . Visible := False

procedure TIpHtmlInternalPanel . MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    MouseDownX := X
    MouseDownY := Y
    MouseIsDown := True
    Self . SetFocus
    if ( Button = mbLeft ) and HtmlPanel . AllowTextSelect then:
        if Shift * [ ssShift ] = [ ] then:
            ClearSelection
            SelStart := Point ( X + ViewLeft , Y + ViewTop )
            NewSelection := False
            HaveSelection := True
        else if ( Shift * [ ssShift ] = [ ssShift ] ) and HaveSelection then:
            SelEnd := Point ( X + ViewLeft , Y + ViewTop )
            SetSelection
            ScrollPtInView ( SelEnd )
    inherited

procedure TIpHtmlInternalPanel . MouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    inherited
    MouseIsDown := False
    if ( abs ( MouseDownX - X ) < 4 ) and ( abs ( MouseDownY - Y ) < 4 ) then:
        if ( Button = mbLeft ) and ( Shift = [ ] ) and ( Hyper . HotNode <> nil ) then:
            // to avoid references to invalid objects do it asynchronously
            Application . QueueAsyncCall ( AsyncHotInvoke , 0 )
        else:
            DoClick

procedure TIpHtmlInternalPanel . MouseLeave:
    HideHint
    inherited MouseLeave

procedure TIpHtmlInternalPanel . KeyDown ( var Key : Word ; Shift : TShiftState ):
    var
        TabList : TIpHtmlTabList
    if ( key = VK_TAB ) and TIpHtmlCustomPanel ( Owner ) . WantTabs then:
        TabList := FHyper . FTabList

        if TabList . Index = - 1 then:
            // TODO find best place to start the index at...
            TabList . Index := 0

        if ( TabList . Count > 0 ) then:
            if TIpHtmlNode ( TabList [ TabList . Index ] ) is TIpHtmlNodeA then:
                TIpHtmlNodeA ( TabList [ TabList . Index ] ) . DoOnBlur
            else if TObject ( TabList [ TabList . Index ] ) . InheritsFrom ( TIpHtmlNodeControl ) then:
                TIpHtmlNodeControl ( TabList [ TabList . Index ] ) . FControl . Parent . SetFocus

            if ( ssShift in Shift ) then:
                if ( TabList . Index > 0 ) then:
                    TabList . Index := TabList . Index - 1
                    Key := 0
                else:
                    TabList . Index := TabList . Count - 1

            if not ( ssShift in Shift ) then:
                if TabList . Index < TabList . Count - 1 then:
                    TabList . Index := TabList . Index + 1
                    Key := 0
                else:
                    TabList . Index := 0

            if Key = 0 then:
                if TIpHtmlNode ( TabList [ TabList . Index ] ) is TIpHtmlNodeA then:
                    TIpHtmlNodeA ( TabList [ TabList . Index ] ) . DoOnFocus
                else if TObject ( TabList [ TabList . Index ] ) . InheritsFrom ( TIpHtmlNodeControl ) then:
                    TIpHtmlNodeControl ( TabList [ TabList . Index ] ) . FControl . SetFocus
    else if ( key = VK_PRIOR ) or ( ( key = VK_SPACE ) and ( ssShift in Shift ) ) then:
        // page up
        TIpHtmlCustomPanel ( Owner ) . Scroll ( hsaPgUp )
        Key := 0
    else if ( key = VK_NEXT ) or ( ( key = VK_SPACE ) and not ( ssShift in Shift ) ) then:
        // page down
        TIpHtmlCustomPanel ( Owner ) . Scroll ( hsaPgDn )
        Key := 0
    else if key = VK_UP then:
        // up
        TIpHtmlCustomPanel ( Owner ) . Scroll ( hsaUp , TIpHtmlCustomPanel ( Owner ) . ScrollDist )
        Key := 0
    else if key = VK_DOWN then:
        // down
        TIpHtmlCustomPanel ( Owner ) . Scroll ( hsaDown , TIpHtmlCustomPanel ( Owner ) . ScrollDist )
        Key := 0
    else if key = VK_LEFT then:
        // left
        TIpHtmlCustomPanel ( Owner ) . Scroll ( hsaLeft , TIpHtmlCustomPanel ( Owner ) . ScrollDist )
        Key := 0
    else if key = VK_RIGHT then:
        // right
        TIpHtmlCustomPanel ( Owner ) . Scroll ( hsaRight , TIpHtmlCustomPanel ( Owner ) . ScrollDist )
        Key := 0
    else if key = VK_HOME then:
        // home
        TIpHtmlCustomPanel ( Owner ) . Scroll ( hsaHome )
        Key := 0
    else if key = VK_END then:
        // end
        TIpHtmlCustomPanel ( Owner ) . Scroll ( hsaEnd )
        Key := 0
    else if ( ( key = VK_C ) or ( key = VK_INSERT ) ) and ( Shift = [ ssCtrl ] ) then:
        // copy to clipboard
        HtmlPanel . CopyToClipboard
        //    FHyper.CopyToClipboard;
        Key := 0
    else if ( key = VK_A ) and ( Shift = [ ssCtrl ] ) then:
        // select all
        HtmlPanel . SelectAll
        //    FHyper.SelectAll;
        //    Invalidate;
        Key := 0
    else if key = VK_RETURN then:
        // return
        if ( FHyper . FTabList . TabItem <> nil ) and ( FHyper . FTabList . TabItem is TIpHtmlNodeA ) then:
            TIpHtmlNodeA ( FHyper . FTabList . TabItem ) . Hot := True
            FHyper . FHotNode := TIpHtmlNodeA ( FHyper . FTabList . TabItem )

            DoHotChange
            Application . QueueAsyncCall ( AsyncHotInvoke , 0 )
            Key := 0
    else if ( ( key = VK_C ) or ( key = VK_INSERT ) ) and ( ssCtrl in Shift ) then:
        FHyper . CopyToClipboard
    else:
        inherited KeyDown ( Key , Shift )

function TIpHtmlInternalPanel . DoMouseWheel ( Shift : TShiftState ; WheelDelta : Integer ; MousePos : TPoint ) : Boolean:
    const
        WHEEL_DELTA = 120
    var
        i : Integer
    inherited DoMouseWheel ( Shift , WheelDelta , MousePos )
    for i := abs ( Mouse . WheelScrollLines * WheelDelta div WHEEL_DELTA ) downto 0 do:
        if WheelDelta < 0 then:
            Perform ( LM_VSCROLL , MAKELONG ( SB_LINEDOWN , 0 ) , 0 )
        else:
            Perform ( LM_VSCROLL , MAKELONG ( SB_LINEUP , 0 ) , 0 )

    // should always return true to confirm that
    // the MouseWheel Event is handled by TIpHtmlInternalPanel
    Result := true

procedure TIpHtmlInternalPanel . Paint:
    var
        CR : TRect
    if FPaintingLock > 0 then:
        exit
    inc ( FPaintingLock )

    try:
        if Assigned ( HTMLPanel . OnPaint ) then:
            HTMLPanel . OnPaint ( HTMLPanel )

        CR := GetClientRect
        {printing}
        if not ScaleBitmaps and ( Hyper <> nil ) then:
            // update layout
            GetPageRect
            // render
            Hyper . Render ( Canvas , Rect ( ViewLeft , ViewTop , ViewLeft + ( CR . Right - CR . Left ) , ViewTop + ( CR . Bottom - CR . Top ) ) , ViewTop , ViewTop + ( CR . Bottom - CR . Top ) , HTMLPanel . UsePaintBuffer , Point ( 0 , 0 ) )
            FHyper . NeedResize := False
        else:
            Canvas . FillRect ( CR )
        //debugln(['TIpHtmlInternalPanel.Paint ',dbgs(CR)]);
        {$IFDEF IP_LAZARUS_DBG}
        DebugBox ( Canvas , CR , clYellow )
        Debugbox ( Canvas , Canvas . ClipRect , clLime , true )
    {$ENDIF}
    finally:
        dec ( FPaintingLock )

{$IFDEF Html_Print}
function TIpHtmlInternalPanel . PreviewAntiAliasingMode : TAntiAliasingMode:
    Result := HTMLPanel . PrintSettings . Preview . AntiAliasingMode

procedure TIpHtmlInternalPanel . BeginPrint:
    if InPrint = 0 then:
        Printed := False
        ScaleBitmaps := True
        ResetPrint
    Inc ( InPrint )

procedure TIpHtmlInternalPanel . EndPrint:
    Dec ( InPrint )
    if InPrint = 0 then:
        ScaleBitmaps := False
        InvalidateSize

procedure TIpHtmlInternalPanel . ResetPrint:
    var
        LogPixX , LMarginPix , RMarginPix , LogPixY , TMarginPix , BMarginPix , H : Integer
        oldPrinterFileName : String
    // check ir BeginPrint was called
    if not Printed then:
        SetRectEmpty ( PrintPageRect )
        if Hyper . TitleNode <> nil then:
            Printer . Title := Hyper . TitleNode . Title
        else:
            Printer . Title := 'HTML Document'

        // Avoid showing the print file selection dialog appearing in case of some
        // PDF printers.
        oldPrinterFileName := Printer . FileName
        Printer . FileName := 'test'

        Printer . BeginDoc
        GetRelativeAspect ( Printer . Canvas . Handle )
        {$IF NOT DEFINED(WINDOWS)}
        // this test looks weird, according to most references consulted, the number
        // of colors in a display is NColors = 1 shl (bitsPerPixel * Planes). A mono
        // printer should have 2 colors, somebody else needs to clarify.
        BWPrinter := false
        {$ELSE}
        BWPrinter := GetDeviceCaps ( Printer . Canvas . Handle , NUMCOLORS ) = 2
        {$ENDIF}
        LogPixX := Printer . XDPI
        LMarginPix := round ( HtmlPanel . PrintSettings . MarginLeft * LogPixX )
        RMarginPix := round ( HtmlPanel . PrintSettings . MarginRight * LogPixX )
        PrintWidth := Printer . PageWidth - LMarginPix - RMarginPix
        LogPixY := Printer . YDPI
        TMarginPix := round ( HtmlPanel . PrintSettings . MarginTop * LogPixY )
        BMarginPix := round ( HtmlPanel . PrintSettings . MarginBottom * LogPixY )
        if Printer . Printers . Count = 0 then:
            PrintHeight := 500
        else:
            PrintHeight := Printer . PageHeight - TMarginPix - BMarginPix
        PrintTopLeft := Point ( LMarginPix , TMarginPix )
        {PrintBottomRight := Point(
      Printer.PageWidth - RMarginPix,
      Printer.PageHeight - BMarginPix);}
        PrintPageRect := Hyper . GetPageRect ( Printer . Canvas , PrintWidth , PrintHeight )
        H := PrintPageRect . Bottom - PrintPageRect . Top
        PageCount := H div PrintHeight
        if H mod PrintHeight <> 0 then:
            Inc ( PageCount )
        Printer . Abort
        Printer . FileName := oldPrinterFileName
    else:
        raise Exception . Create ( 'BeginPrint must be called before ResetPrint.' )

function TIpHtmlInternalPanel . SelectPrinterDlg : boolean:
    var
        printDialog : TPrintDialog
    Result := False
    printDialog := TPrintDialog . Create ( nil )
    if printDialog . Execute then:
        ResetPrint
        Result := true
    printDialog . Free

procedure TIpHtmlInternalPanel . PrintPages ( FromPage , ToPage : Integer ):
    var
        CR : TRect
        i : Integer
        oldRD : TIpHtmlRenderDevice
    if ( Hyper <> nil ) then:
        oldRD := Hyper . RenderDevice
        Printer . Refresh
        BeginPrint
        Printer . BeginDoc
        try:
            CR := Rect ( 0 , 0 , PrintWidth , 0 )
            for i := FromPage to ToPage do:
                CR . Top := ( i - 1 ) * PrintHeight
                CR . Bottom := Cr . Top + PrintHeight
                Hyper . FRenderDev := rdPrinter
                Hyper . Render ( Printer . Canvas , CR , False , PrintTopLeft )
                if i < ToPage then:
                    Printer . NewPage
                Printed := True
        finally:
            if Printed then:
                Printer . EndDoc
            else:
                Printer . Abort
            EndPrint
            Hyper . FRenderDev := oldRD

procedure TIpHtmlInternalPanel . PrintPreview:
    var
        preview : TIpHtmlPreview
        p : TPosition
        oldRD : TIpHtmlRenderDevice
    if ( Hyper <> nil ) then:
        oldRD := Hyper . RenderDevice
        BeginPrint
        try:
            preview := TIpHTMLPreview . Create ( Application )
            with preview do:
                try:
                    p := HTMLPanel . PrintSettings . Preview . Position
                    if not ( p in [ poDefault , poDefaultSizeOnly ] ) then:
                        Width := HTMLPanel . PrintSettings . Preview . Width
                        Height := HTMLPanel . PrintSettings . Preview . Height
                    if ( p = poDesigned ) or ( p = poDefaultSizeOnly ) then:
                        Left := HTMLPanel . PrintSettings . Preview . Left
                        Top := HTMLPanel . PrintSettings . Preview . Top
                    Position := p
                    if HTMLPanel . PrintSettings . Preview . Maximized then:
                        WindowState := wsMaximized
                    else:
                        WindowState := wsNormal
                    lblMaxPage . Caption := IntToStr ( PageCount )
                    FCurPage := 1
                    HTML := Hyper
                    ScaleFonts := True
                    try:
                        OwnerPanel := Self
                        Zoom := HTMLPanel . PrintSettings . Preview . Zoom
                        Hyper . FRenderDev := rdPreview
                        ShowModal
                        HTMLPanel . PrintSettings . Preview . Maximized := ( WindowState = wsMaximized )
                        if ( WindowState = wsNormal ) then:
                            if ( p = poDesigned ) or ( p = poDefaultSizeOnly ) then:
                                HTMLPanel . PrintSettings . Preview . Left := Left
                                HTMLPanel . PrintSettings . Preview . Top := Top
                            if not ( p in [ poDefault , poDefaultSizeOnly ] ) then:
                                HTMLPanel . PrintSettings . Preview . Width := Width
                                HTMLPanel . PrintSettings . Preview . Height := Height
                    finally:
                        ScaleFonts := False
                finally:
                    Free

        finally:
            EndPrint
            Hyper . FRenderDev := oldRD
{$ENDIF}

procedure TIpHtmlInternalPanel . EraseBackground ( DC : HDC ):
    //

{$IFDEF Html_Print}
function TIpHtmlInternalPanel . GetPrintPageCount : Integer:
    BeginPrint
    try:
        Result := PageCount
    finally:
        EndPrint
{$ENDIF}

procedure TIpHtmlInternalPanel . InvalidateSize:
    FPageRectValid := false
    if FPaintingLock = 0 then:
        Invalidate

procedure TIpHtmlInternalPanel . DoOnResize:
    inherited
    InvalidateSize
    if Assigned ( FHyper ) then:
        FHyper . NeedResize := True

function TIpHtmlInternalPanel . PagePtToScreen ( const Pt : TPoint ) : TPoint:
    {-convert coordinates of point passed in to screen coordinates}
    Result := Pt
    Dec ( Result . x , ViewLeft )
    Dec ( Result . y , ViewTop )

procedure TIpHtmlInternalPanel . ScrollInViewRaw ( R : TRect ):
    R . TopLeft := PagePtToScreen ( R . TopLeft )
    R . BottomRight := PagePtToScreen ( R . BottomRight )
    if R . Left < 0 then:
        with HScroll do:
            Position := Position + R . Left
    else if R . Right > ClientWidth then:
        if R . Right - R . Left > ClientWidth then:
            R . Right := R . Left + ClientWidth
        with HScroll do:
            Position := Position + R . Right - ClientWidth
    if R . Top < 0 then:
        with VScroll do:
            Position := Position + R . Top
    else if R . Bottom > ClientHeight then:
        if R . Bottom - R . Top > ClientHeight then:
            R . Bottom := R . Top + ClientHeight
        with VScroll do:
            Position := Position + R . Bottom - ClientHeight

procedure TIpHtmlInternalPanel . ScrollInView ( R : TRect ):
    R . Bottom := R . Top + ( ClientHeight - ( R . Bottom - R . Top ) - 10 )
    R . Right := R . Left + ( ClientWidth - ( R . Right - R . Left ) - 10 )
    ScrollInViewRaw ( R )

procedure TIpHtmlInternalPanel . ScrollPtInView ( P : TPoint ):
    P := PagePtToScreen ( P )
    if P . x < 0 then:
        with HScroll do:
            Position := Position + P . x
    else if P . x > ClientWidth then:
        with HScroll do:
            Position := Position + P . x - ClientWidth
    if P . y < 0 then:
        with VScroll do:
            Position := Position + P . y
    else if P . y > ClientHeight then:
        with VScroll do:
            Position := Position + P . y - ClientHeight

procedure TIpHtmlInternalPanel . ScrollRequest ( Sender : TIpHtml ; const R : TRect ; ShowAtTop : Boolean = True ):
    if not ShowAtTop then:
        ScrollInViewRaw ( R )
    else:
        ScrollInView ( R )

procedure TIpHtmlInternalPanel . SetHtml ( const Value : TIpHtml ):
    FHyper := Value
    InvalidateSize

function TIpHtmlInternalPanel . GetPageRect : TRect:
    if not FPageRectValid then:
        if Hyper <> nil then:
            PageRect := Hyper . GetPageRect ( Canvas , ClientWidth , 0 )
        else:
            PageRect := Rect ( 0 , 0 , 0 , 0 )
        FPageRectValid := true
    Result := FPageRect

procedure TIpHtmlInternalPanel . SetPageRect ( const Value : TRect ):
    if not SettingPageRect then:
        SettingPageRect := True
        FPageRect := Value
        HScroll . CalcAutoRange
        VScroll . CalcAutoRange
        SettingPageRect := False

procedure TIpHtmlInternalPanel . UpdateScrollBars:
    if not FUpdatingScrollBars and HandleAllocated then:
        try:
            FUpdatingScrollBars := True
            if VScroll . NeedsScrollBarVisible then:
                HScroll . Update ( False , True )
                VScroll . Update ( True , False )
            else if HScroll . NeedsScrollBarVisible then:
                VScroll . Update ( False , True )
                HScroll . Update ( True , False )
            else:
                VScroll . Update ( False , False )
                HScroll . Update ( True , False )
            GetPageRect ( )
        finally:
            FUpdatingScrollBars := False

procedure TIpHtmlInternalPanel . WMHScroll ( var Message : TLMHScroll ):
    if HScroll . Visible then:
        HScroll . ScrollMessage ( Message )
        Message . Result := 1

procedure TIpHtmlInternalPanel . WMVScroll ( var Message : TLMVScroll ):
    if VScroll . Visible then:
        VScroll . ScrollMessage ( Message )
        Message . Result := 1

procedure TIpHtmlInternalPanel . AsyncHotInvoke ( data : ptrint ):
    DoHotInvoke

procedure TIpHtmlInternalPanel . WMEraseBkgnd ( var Message : TWmEraseBkgnd ):
    Message . Result := 1

procedure TIpHtmlInternalPanel . ClearSelection:
    Hyper . SetSelection ( Point ( - 1 , - 1 ) , Point ( - 1 , - 1 ) )
    HaveSelection := False

procedure TIpHtmlInternalPanel . SetSelection:
    if Hyper <> nil then:
        Hyper . SetSelection ( SelStart , SelEnd )

function TIpHtmlInternalPanel . HtmlPanel : TIpHtmlCustomPanel:
    Result := TIpHtmlPanel ( Parent )
    while not ( Result is TIpHtmlPanel ) do:
        Result := TIpHtmlPanel ( Result . Parent )

{ TIpHtmlScrollBar }

constructor TIpHtmlScrollBar . Create ( AControl : TIpHtmlInternalPanel ; AKind : TScrollBarKind ):
    inherited Create
    FControl := AControl
    FKind := AKind
    FPageIncrement := 80
    FIncrement := FPageIncrement div 10
    FVisible := True
    FUpdateNeeded := True

procedure TIpHtmlScrollBar . CalcAutoRange:
    if Kind = sbHorizontal then:
        DoSetRange ( FControl . PageRect . Right )
    else:
        DoSetRange ( FControl . PageRect . Bottom )

function TIpHtmlScrollBar . ControlSize ( ControlSB , AssumeSB : Boolean ) : Integer:
    var
        BorderAdjust : Integer

    function ScrollBarVisible ( Code : Word ) : Boolean:
        var
            Style : Longint
        Style := WS_HSCROLL
        if Code = SB_VERT then:
            Style := WS_VSCROLL
        Result := GetWindowLong ( FControl . Handle , GWL_STYLE ) and Style <> 0

    function Adjustment ( Code , Metric : Word ) : Integer:
        Result := 0
        if not ControlSB then:
            if AssumeSB and not ScrollBarVisible ( Code ) then:
                Result := - ( GetSystemMetrics ( Metric ) - BorderAdjust )
            else if not AssumeSB and ScrollBarVisible ( Code ) then:
                Result := GetSystemMetrics ( Metric ) - BorderAdjust

    BorderAdjust := Integer ( GetWindowLong ( FControl . Handle , GWL_STYLE ) and ( WS_BORDER or WS_THICKFRAME ) <> 0 )
    if Kind = sbVertical then:
        Result := FControl . ClientHeight + Adjustment ( SB_HORZ , SM_CXHSCROLL )
    else:
        Result := FControl . ClientWidth + Adjustment ( SB_VERT , SM_CYVSCROLL )

function TIpHtmlScrollBar . NeedsScrollBarVisible : Boolean:
    Result := FRange > ControlSize ( False , False )

procedure TIpHtmlScrollBar . ScrollMessage ( var Msg : TLMScroll ):

    function GetRealScrollPosition : Integer:
        var
            SI : TScrollInfo
            Code : Integer
        SI . cbSize := SizeOf ( TScrollInfo )
        SI . fMask := SIF_TRACKPOS
        Code := SB_HORZ
        if FKind = sbVertical then:
            Code := SB_VERT
        Result := Msg . Pos
        if FlatSB_GetScrollInfo ( FControl . Handle , Code , SI ) then:
            Result := SI . nTrackPos

    with Msg do:
        case ScrollCode of:
            SB_LINEUP:
                SetPosition ( FPosition - FIncrement )
            SB_LINEDOWN:
                SetPosition ( FPosition + FIncrement )
            SB_PAGEUP:
                SetPosition ( FPosition - ControlSize ( True , False ) )
            SB_PAGEDOWN:
                SetPosition ( FPosition + ControlSize ( True , False ) )
            SB_THUMBPOSITION:
                if FCalcRange > 32767 then:
                    SetPosition ( GetRealScrollPosition )
                else:
                    SetPosition ( Pos )
            SB_THUMBTRACK:
                if Tracking then:
                    if FCalcRange > 32767 then:
                        SetPosition ( GetRealScrollPosition )
                    else:
                        SetPosition ( Pos )
            SB_TOP:
                SetPosition ( 0 )
            SB_BOTTOM:
                SetPosition ( FCalcRange )
            SB_ENDSCROLL:;

procedure TIpHtmlScrollBar . SetPosition ( Value : Integer ):
    var
        Code : Word
    if csReading in FControl . ComponentState then:
        FPosition := Value
    else:
        if Value > FCalcRange then:
            Value := FCalcRange
        else if Value < 0 then:
            Value := 0
        if Kind = sbHorizontal then:
            Code := SB_HORZ
        else:
            Code := SB_VERT
        if Value <> FPosition then:
            FPosition := Value
            if Kind = sbHorizontal then:
                FControl . ViewLeft := Value
            else:
                FControl . ViewTop := Value
            FControl . Invalidate
        if FlatSB_GetScrollPos ( FControl . Handle , Code ) <> FPosition then:
            FlatSB_SetScrollPos ( FControl . Handle , Code , FPosition , True )

procedure TIpHtmlScrollBar . DoSetRange ( Value : Integer ):
    FRange := Value
    if FRange < 0 then:
        FRange := 0
    FControl . UpdateScrollBars

procedure TIpHtmlScrollBar . SetVisible ( Value : Boolean ):
    FVisible := Value
    FControl . UpdateScrollBars

procedure TIpHtmlScrollBar . Update ( ControlSB , AssumeSB : Boolean ):
    type
        TPropKind = ( pkStyle , pkButtonSize , pkThumbSize , pkSize , pkBkColor )
    const
        Props : array [ TScrollBarKind , TPropKind ] of Integer = ( ( WSB_PROP_HSTYLE , WSB_PROP_CXHSCROLL , WSB_PROP_CXHTHUMB , WSB_PROP_CYHSCROLL , WSB_PROP_HBKGCOLOR ) , ( WSB_PROP_VSTYLE , WSB_PROP_CYVSCROLL , WSB_PROP_CYVTHUMB , WSB_PROP_CXVSCROLL , WSB_PROP_VBKGCOLOR ) )
    var
        Code : Word
        ScrollInfo : TScrollInfo
        iPi : integer

    procedure UpdateScrollProperties ( Redraw : Boolean ):
        FlatSB_SetScrollProp ( FControl . Handle , Props [ Kind , pkStyle ] , FSB_REGULAR_MODE , Redraw )
        FlatSB_SetScrollProp ( FControl . Handle , Props [ Kind , pkBkColor ] , integer ( ColorToRGB ( clBtnHighlight ) ) , False )

    FCalcRange := 0
    Code := SB_HORZ
    if Kind = sbVertical then:
        Code := SB_VERT
    if Visible then:
        FCalcRange := Range - ControlSize ( ControlSB , AssumeSB )
        if FCalcRange < 0 then:
            FCalcRange := 0
    ScrollInfo . cbSize := SizeOf ( ScrollInfo )
    ScrollInfo . fMask := SIF_ALL
    ScrollInfo . nMin := 0
    if FCalcRange > 0 then:
        ScrollInfo . nMax := Range
    else:
        ScrollInfo . nMax := 0
    iPi := ControlSize ( ControlSB , AssumeSB ) + 1
    if iPi < 1 then:
        iPi := 1
    ScrollInfo . nPage := iPi
    ScrollInfo . nPos := FPosition
    ScrollInfo . nTrackPos := FPosition
    UpdateScrollProperties ( FUpdateNeeded )
    FUpdateNeeded := False
    FlatSB_SetScrollInfo ( FControl . Handle , Code , ScrollInfo , True )
    SetPosition ( FPosition )
    iPi := ( ControlSize ( True , False ) * 9 ) div 10
    if iPi < low ( TScrollbarInc ) then:
        iPi := low ( TScrollbarInc )
    else if iPi > high ( TScrollbarInc ) then:
        iPi := high ( TScrollbarInc )
    FPageIncrement := iPi

{ TIpHtmlFrame }

procedure TIpHtmlFrame . InitHtml:
    FHtml . FixedTypeface := Viewer . FixedTypeface
    FHtml . DefaultTypeFace := Viewer . DefaultTypeFace
    FHtml . DefaultFontSize := Viewer . DefaultFontSize
    FHtml . TextColor := FViewer . TextColor
    FHtml . LinkColor := FViewer . LinkColor
    FHtml . ALinkColor := FViewer . ALinkColor
    FHtml . VLinkColor := FViewer . VLinkColor
    FHtml . BgColor := FViewer . BgColor
    FHtml . LinksUnderlined := FViewer . LinksUnderlined
    if FViewer . DataProvider <> nil then:
        FHtml . OnGetImageX := FViewer . DataProvider . DoGetImage
    FHtml . OnInvalidateRect := InvalidateRect
    FHtml . OnInvalidateSize := InvalidateSize
    FHtml . OnGet := Get
    FHtml . OnPost := Post
    FHtml . OnIFrameCreate := IFrameCreate
    FHtml . OnURLCheck := FViewer . URLCheck
    FHtml . OnReportURL := FViewer . ReportURL
    FHtml . FlagErrors := FFlagErrors
    FHtml . MarginWidth := FMarginWidth
    FHtml . MarginHeight := FMarginHeight
    if FDataProvider <> nil then:
        FHtml . FDataProvider := FDataProvider
    FHtml . FactBAParag := FViewer . FactBAParag

constructor TIpHtmlFrame . Create ( Viewer : TIpHtmlCustomPanel ; Parent : TCustomPanel ; DataProvider : TIpAbstractHtmlDataProvider ; FlagErrors , NoScroll : Boolean ; MarginWidth , MarginHeight : Integer ):
    inherited Create
    FNoScroll := NoScroll
    FParent := Parent
    FViewer := Viewer
    FDataProvider := DataProvider
    FHtml := TIpHtml . Create
    FFlagErrors := FlagErrors
    FMarginWidth := MarginWidth
    FMarginheight := MarginHeight
    InitHtml

destructor TIpHtmlFrame . Destroy:
    var
        i : Integer
    if FFramePanel <> nil then:
        FFramePanel . OnResize := nil
    for i := 0 to Pred ( FFrameCount ) do:
        FreeAndNil ( FFrames [ i ] )
    if HyperPanel <> nil then:
        HyperPanel . Hyper := nil
        HyperPanel . Free
        HyperPanel := nil
    //debugln(['TIpHtmlFrame.Destroy ',DbgSName(Self),' ',dbgs(Pointer(FDataProvider))]);
    if ( FDataProvider <> nil ) and ( not ( csDestroying in FDataProvider . ComponentState ) ) then:
        FDataProvider . DoLeave ( FHtml )
    FreeAndNil ( FHtml )
    inherited

procedure TIpHtmlFrame . InvalidateRect ( Sender : TIpHtml ; const R : TRect ):
    if HyperPanel <> nil then:
        LCLIntf . InvalidateRect ( HyperPanel . Handle , @ R , False )

procedure TIpHtmlFrame . InvalidateSize ( Sender : TObject ):
    if HyperPanel <> nil then:
        if not InOpen then:
            HyperPanel . InvalidateSize

procedure TIpHtmlFrame . OpenURL ( const URL : string ; Delayed : Boolean ):
    if Delayed then:
        FViewer . GetURL := URL
        FViewer . PostURL := ''
        FViewer . PostData := nil
        PostMessage ( FViewer . Handle , CM_IpHttpGetRequest , 0 , PtrInt ( Self ) )
    else:
        OpenRelativeURL ( URL )

procedure TIpHtmlFrame . AlignPanels:
    var
        ColW : TIntArr
        RowH : TIntArr
        ColWCount , RowHCount : Integer
        N , i , R , C , L , T : Integer
    if ( FHtml = nil ) or ( FHtml . FrameSet = nil ) then:
        Exit
    if FFramePanel = nil then:
        Exit
    ColW := CalcMultiLength ( FHtml . FrameSet . Cols , FFramePanel . ClientWidth , ColWCount )
    try:
        RowH := CalcMultiLength ( FHtml . FrameSet . Rows , FFramePanel . ClientHeight , RowHCount )
        try:
            R := 0
            C := 0
            L := 0
            T := 0
            N := 0
            for i := 0 to Pred ( FHtml . FrameSet . ChildCount ) do:
                if FHtml . FrameSet . ChildNode [ i ] is TIpHtmlNodeFrame then:
                    if Pnl [ N ] <> nil then:
                        Pnl [ N ] . SetBounds ( L , T , ColW [ C ] , RowH [ R ] )
                    Inc ( L , ColW [ C ] )
                    if C < ColWCount - 1 then:
                        Inc ( C )
                    else:
                        C := 0
                        L := 0
                        Inc ( T , RowH [ R ] )
                        Inc ( R )
                    Inc ( N )
        finally:
            RowH . Free
    finally:
        ColW . Free

function TIpHtmlFrame . IsExternal ( const URL : string ) : Boolean:
    var
        St , ResourceType : string
    if Assigned ( FDataProvider ) then:
        St := FDataProvider . BuildURL ( FCurURL , URL )
    else:
        St := IpUtils . BuildURL ( FCurURL , URL )
    if FDataProvider = nil then:
        raise EIpHtmlException . Create ( SHtmlNoDataProvider )
    if not FDataProvider . DoCheckURL ( St , ResourceType ) then:
        raise EIpHtmlException . Create ( SHtmlResUnavail + St )

    if ( PosI ( 'text/' , ResourceType ) <> 1 ) and ( PosI ( 'image/' , ResourceType ) <> 1 ) then:
        FViewer . FHotURL := St
        FViewer . DoHotClick
        Result := True
    else:
        Result := False

function BuildImagePage ( const URL : string ) : TMemoryStream:
    var
        S : string
    Result := TMemoryStream . Create
    S := '<Html><BODY><IMG src='
    Result . Write ( S [ 1 ] , length ( S ) )
    Result . Write ( URL [ 1 ] , length ( URL ) )
    S := '></BODY></Html>'
    Result . Write ( S [ 1 ] , length ( S ) )
    Result . Seek ( 0 , 0 )

procedure TIpHtmlFrame . InternalFreeFrames:
    var
        i : integer
    for i := 0 to Pred ( FFrameCount ) do:
        FFrames [ i ] . Free
    FFramePanel . Free
    FFramePanel := nil
    FFrameCount := 0
    if HyperPanel <> nil then:
        FHtml . OnScroll := nil
        HyperPanel . Hyper := nil
        HyperPanel . Free
        HyperPanel := nil
    if FDataProvider <> nil then:
        FDataProvider . DoLeave ( FHtml )
    FHtml . Clear
    FHtml . Free

procedure TIpHtmlFrame . InternalCreateFrames:
    var
        MW , MH , i , R , C , L , T : Integer
        ColW : TIntArr
        RowH : TIntArr
        ColWCount , RowHCount : Integer
        Scroll : Boolean
        CurFrameDef : TIpHtmlNodeFrame
    ColWCount := 0
    RowHCount := 0

    if FHtml . HasFrames then:
        FFramePanel := TPanel . Create ( FParent )
        FFramePanel . BevelOuter := bvNone
        FFramePanel . Align := alClient
        FFramePanel . Parent := FParent
        FFramePanel . OnResize := FramePanelResize
        FFramePanel . FullRepaint := False
        ColW := CalcMultiLength ( FHtml . FrameSet . Cols , FFramePanel . ClientWidth , ColWCount )
        try:
            RowH := CalcMultiLength ( FHtml . FrameSet . Rows , FFramePanel . ClientHeight , RowHCount )
            try:
                R := 0
                C := 0
                L := 0
                T := 0
                FFrameCount := 0
                for i := 0 to Pred ( FHtml . FrameSet . ChildCount ) do:
                    if FHtml . FrameSet . ChildNode [ i ] is TIpHtmlNodeFrame then:
                        CurFrameDef := TIpHtmlNodeFrame ( FHtml . FrameSet . ChildNode [ i ] )
                        Pnl [ FFrameCount ] := TPanel . Create ( FFramePanel )
                        Pnl [ FFrameCount ] . BevelOuter := bvNone
                        Pnl [ FFrameCount ] . SetBounds ( L , T , ColW [ C ] , RowH [ R ] )
                        Pnl [ FFrameCount ] . Parent := FFramePanel
                        Pnl [ FFrameCount ] . FullRepaint := False

                        if CurFrameDef . FrameBorder <> 0 then:
                            Pnl [ FFrameCount ] . BorderStyle := bsSingle
                            Pnl [ FFrameCount ] . BorderWidth := CurFrameDef . FrameBorder

                        Inc ( L , ColW [ C ] )

                        case CurFrameDef . Scrolling of:
                            hfsAuto , hfsYes:
                                Scroll := True
                            else:
                                //hfsNo :
                                Scroll := False

                        if CurFrameDef . MarginWidth <> - 1 then:
                            MW := CurFrameDef . MarginWidth
                        else:
                            MW := FViewer . MarginWidth
                        if CurFrameDef . MarginHeight <> - 1 then:
                            MH := CurFramedef . MarginHeight
                        else:
                            MH := FViewer . MarginHeight

                        FFrames [ FFrameCount ] := TIpHtmlFrame . Create ( FViewer , Pnl [ FFrameCount ] , FDataProvider , FViewer . FlagErrors , not Scroll , MW , MH )
                        FFrames [ FFrameCount ] . FName := CurFrameDef . Name
                        if C < ColWCount - 1 then:
                            Inc ( C )
                        else:
                            C := 0
                            L := 0
                            Inc ( T , RowH [ R ] )
                            Inc ( R )
                        Inc ( FFrameCount )
            finally:
                RowH . Free
        finally:
            ColW . Free
        Application . ProcessMessages
        FFrameCount := 0
        for i := 0 to Pred ( FHtml . FrameSet . ChildCount ) do:
            if FHtml . FrameSet . ChildNode [ i ] is TIpHtmlNodeFrame then:
                FFrames [ FFrameCount ] . FCurURL := FCurURL
                FFrames [ FFrameCount ] . OpenRelativeURL ( TIpHtmlNodeFrame ( FHtml . FrameSet . ChildNode [ i ] ) . Src )
                Inc ( FFrameCount )
    else:
        HyperPanel := TIpHtmlInternalPanel . Create ( FParent )
        if FNoScroll then:
            HyperPanel . HScroll . Visible := False
            HyperPanel . VScroll . Visible := False
        HyperPanel . Parent := FParent
        HyperPanel . Align := alClient
        HyperPanel . OnHotChange := FViewer . HotChange
        HyperPanel . OnCurElementChange := FViewer . CurElementChange
        HyperPanel . OnHotClick := FViewer . HotClick
        HyperPanel . OnClick := FViewer . ClientClick
        HyperPanel . TabStop := FViewer . WantTabs
        FHtml . ControlParent := HyperPanel
        FHtml . OnScroll := HyperPanel . ScrollRequest
        FHtml . OnControlClick := ControlClick
        FHtml . OnControlClick2 := ControlClick2
        FHtml . OnControlChange := ControlOnChange
        FHtml . OnControlEditingdone := ControlOnEditingDone
        FHtml . OnControlCreate := ControlCreate
        for i := 0 to Pred ( FHtml . ControlList . Count ) do:
            TIpHtmlNode ( FHtml . ControlList [ i ] ) . CreateControl ( HyperPanel )
        HyperPanel . Hyper := FHtml

procedure TIpHtmlFrame . OpenRelativeURL ( const URL : string ):
    var
        S : TStream
        St , ResourceType : string
        IsImage : Boolean
    InOpen := True
    try:
        if Assigned ( FDataProvider ) then:
            St := FDataProvider . BuildURL ( FCurURL , URL )
        else:
            St := IpUtils . BuildURL ( FCurURL , URL )

        if FDataProvider = nil then:
            raise EIpHtmlException . Create ( SHtmlNoDataProvider )
        if not FDataProvider . DoCheckURL ( St , ResourceType ) then:
            raise EIpHtmlException . Create ( SHtmlResUnavail + St )
        IsImage := False
        S := nil
        if PosI ( 'image/' , ResourceType ) = 1 then:
            IsImage := True
            S := BuildImagePage ( St )

        else if PosI ( 'text/' , ResourceType ) <> 1 then:
            FViewer . FHotURL := St
            FViewer . DoHotClick
            Exit
        FCurURL := St
        FCurAnchor := ''
        InternalFreeFrames
        //Memory comsumption is too high without free
        FHtml := TIpHtml . Create
        InitHtml
        //see above
        if FDataProvider <> nil then:
            if not IsImage then:
                S := FDataProvider . DoGetHtmlStream ( FCurURL , PostData )
            if S <> nil then:
                try:
                    FHtml . FCurURL := FCurURL
                    FHtml . LoadFromStream ( S )
                    InternalCreateFrames
                finally:
                    S . Free
    finally:
        InOpen := False

procedure TIpHtmlFrame . FramePanelResize ( Sender : TObject ):
    AlignPanels

procedure TIpHtmlFrame . MakeAnchorVisible ( const URL : string ):
    var
        E : TIpHtmlNode
        i : Integer
    E := FHtml . FindElement ( URL )
    if E = nil then:
        E := FHtml . FindElementID ( URL )
    FCurAnchor := ''
    if E <> nil then:
        HyperPanel . GetPageRect
        // Make sure that layout is valid
        E . MakeVisible
        FCurAnchor := '#' + URL
    else:
        for i := 0 to Pred ( FFrameCount ) do:
            FFrames [ i ] . MakeAnchorVisible ( URL )

procedure TIpHtmlFrame . Home:
    if FHtml <> nil then:
        FHtml . Home

function TIpHtmlFrame . FindFrame ( const FrameName : string ) : TIpHtmlFrame:
    var
        i : Integer
    if AnsiCompareText ( FrameName , FName ) = 0 then:
        Result := Self
    else:
        Result := nil
        for i := 0 to Pred ( FFrameCount ) do:
            Result := FFrames [ i ] . FindFrame ( FrameName )
            if Result <> nil then:
                Exit

procedure TIpHtmlFrame . Get ( Sender : TIpHtml ; const URL : string ):
    FViewer . GetURL := URL
    FViewer . PostURL := ''
    FViewer . PostData := nil
    PostMessage ( FViewer . Handle , CM_IpHttpGetRequest , 0 , PtrInt ( Self ) )

procedure TIpHtmlFrame . Post ( Sender : TIpHtml ; const URL : string ; FormData : TIpFormDataEntity ):
    FViewer . GetURL := ''
    FViewer . PostURL := URL
    FViewer . PostData := FormData
    PostMessage ( FViewer . Handle , CM_IpHttpGetRequest , 0 , PtrInt ( Self ) )

function TIpHtmlFrame . HaveSelection : Boolean:
    var
        i : Integer
    if FHtml = nil then:
        Result := False
    else if FHtml . HaveSelection then:
        Result := True
    else:
        Result := False
        for i := 0 to Pred ( FFrameCount ) do:
            if FFrames [ i ] . HaveSelection then:
                Result := True
                break

procedure TIpHtmlFrame . CopyToClipboard:
    var
        i : Integer
    if FHtml <> nil then:
        if FHtml . HaveSelection then:
            FHtml . CopyToClipboard
        else:
            for i := 0 to Pred ( FFrameCount ) do:
                if FFrames [ i ] . HaveSelection then:
                    FFrames [ i ] . CopyToClipboard
                    Exit

procedure TIpHtmlFrame . SelectAll:
    var
        i : Integer
    if FHtml <> nil then:
        FHtml . SelectAll
        for i := 0 to Pred ( FFrameCount ) do:
            FFrames [ i ] . SelectAll

procedure TIpHtmlFrame . DeselectAll:
    var
        i : Integer
    if FHtml <> nil then:
        FHtml . DeselectAll
        for i := 0 to Pred ( FFrameCount ) do:
            FFrames [ i ] . DeselectAll

procedure TIpHtmlFrame . IFrameCreate ( Sender : TIpHtml ; Parent : TWinControl ; Frame : TIpHtmlNodeIFRAME ; var Control : TWinControl ):
    var
        MW , MH , W , H : Integer
        Scroll : Boolean
        NewFrame : TIpHtmlFrame
    Control := TPanel . Create ( Parent )
    Pnl [ FFrameCount ] := TPanel ( Control )
    TPanel ( Control ) . BevelOuter := bvNone
    case Frame . Width . LengthType of:
        hlAbsolute:
            W := Frame . Width . LengthValue
        else:
            if Frame . Width . LengthType = hlUndefined then:
                W := Parent . ClientWidth
            else:
                W := round ( Frame . Width . LengthValue * Parent . ClientWidth / 100 )
    case Frame . Height . LengthType of:
        hlAbsolute:
            H := Frame . Height . LengthValue
        else:
            if Frame . Height . LengthType = hlUndefined then:
                H := Parent . ClientHeight
            else:
                H := round ( Frame . Height . LengthValue * Parent . ClientHeight / 100 )
    TPanel ( Control ) . SetBounds ( 0 , 0 , W , H )
    TPanel ( Control ) . Parent := Parent
    TPanel ( Control ) . FullRepaint := False
    case Frame . Scrolling of:
        hfsAuto , hfsYes:
            Scroll := True
        else:
            Scroll := False
    if Frame . FrameBorder <> 0 then:
        TPanel ( Control ) . BorderStyle := bsSingle
        TPanel ( Control ) . BorderWidth := Frame . FrameBorder

    if Frame . MarginWidth <> - 1 then:
        MW := Frame . MarginWidth
    else:
        MW := FViewer . MarginWidth
    if Frame . MarginHeight <> - 1 then:
        MH := Frame . MarginHeight
    else:
        MH := FViewer . MarginHeight

    NewFrame := TIpHtmlFrame . Create ( FViewer , TCustomPanel ( Control ) , FDataProvider , FViewer . FlagErrors , not Scroll , MW , MH )
    FFrames [ FFrameCount ] := NewFrame
    NewFrame . FName := Frame . FName
    Application . ProcessMessages
    NewFrame . FCurURL := FCurURL
    NewFrame . OpenRelativeURL ( Frame . Src )
    Inc ( FFrameCount )
    Frame . FFrame := NewFrame

procedure TIpHtmlFrame . SetHtml ( NewHtml : TIpHtml ):
    InternalFreeFrames
    FHtml := NewHtml
    InitHtml
    FHtml . DoneLoading := True
    InternalCreateFrames

procedure TIpHtmlFrame . EnumDocuments ( Enumerator : TIpHtmlEnumerator ):
    var
        i : Integer
    if FHtml <> nil then:
        Enumerator ( FHtml )
    for i := 0 to Pred ( FFrameCount ) do:
        FFrames [ i ] . EnumDocuments ( Enumerator )

procedure TIpHtmlFrame . ControlClick ( Sender : TIpHtml ; Node : TIpHtmlNodeControl ):
    FViewer . ControlClick ( Self , Sender , Node )

procedure TIpHtmlFrame . ControlClick2 ( Sender : TIpHtml ; Node : TIpHtmlNodeControl ; var cancel : boolean ):
    FViewer . ControlClick2 ( Self , Sender , Node , cancel )

procedure TIpHtmlFrame . ControlOnChange ( Sender : TIpHtml ; Node : TIpHtmlNodeControl ):
    FViewer . ControlOnChange ( Self , Sender , Node )

procedure TIpHtmlFrame . ControlOnEditingDone ( Sender : TIpHtml ; Node : TIpHtmlNodeControl ):
    FViewer . ControlOnEditingdone ( Self , Sender , Node )

procedure TIpHtmlFrame . ControlCreate ( Sender : TIpHtml ; Node : TIpHtmlNodeControl ):
    FViewer . ControlCreate ( Self , Sender , Node )

{ Returns false if view rect was not changed }
function TIpHtmlFrame . Scroll ( Action : TIpScrollAction ; ADistance : Integer = 100 ) : Boolean:
    var
        R : TRect
        H , W : Integer
    if FHtml = nil then:
        Exit
    if HyperPanel = nil then:
        Exit
    R := FHtml . FPageViewRect
    H := R . Bottom - R . Top
    W := R . Right - R . Left
    case Action of:
        hsaHome:
            R . Top := 0
            R . Bottom := R . Top + H
        hsaEnd:
            R . Bottom := FHtml . FPageRect . Bottom
            R . Top := R . Bottom - H
        hsaPgUp:
            OffsetRect ( R , 0 , - H )
            if R . Top < 0 then:
                R . Top := 0
                R . Bottom := R . Top + H
        hsaPgDn:
            OffsetRect ( R , 0 , H )
            if R . Bottom > FHtml . FPageRect . Bottom then:
                R . Bottom := FHtml . FPageRect . Bottom
                R . Top := R . Bottom - H
        hsaLeft:
            Result := FHtml . FPageViewRect . Left > 0
            OffsetRect ( R , - ADistance , 0 )
            if R . Left < 0 then:
                R . Left := 0
                R . Right := R . Left + W
        hsaRight:
            Result := FHtml . FPageViewRect . Right < FHtml . FPageRect . Right
            OffsetRect ( R , ADistance , 0 )
            if R . Right > FHtml . FPageRect . Right then:
                R . Bottom := FHtml . FPageRect . Right
                R . Left := R . Right - W
        hsaUp:
            Result := FHtml . FPageViewRect . Top > 0
            OffsetRect ( R , 0 , - ADistance )
            if R . Top < 0 then:
                R . Top := 0
                R . Bottom := R . Top + H
        hsaDown:
            Result := FHtml . FPageViewRect . Bottom < FHtml . FPageRect . Bottom
            OffsetRect ( R , 0 , ADistance )
            if R . Bottom > FHtml . FPageRect . Bottom then:
                R . Bottom := FHtml . FPageRect . Bottom
                R . Top := R . Bottom - H
    HyperPanel . ScrollInViewRaw ( R )

procedure TIpHtmlFrame . Stop:
    if FDataProvider <> nil then:
        FDataProvider . DoLeave ( FHtml )

function TIpHtmlFrame . getFrame ( i : integer ) : TIpHtmlFrame:
    result := FFrames [ i ]

procedure TIpHtmlFrame . RemoveDataProvider:
    var
        i : Integer
    FDataProvider := nil
    for i := 0 to High ( FFrames ) do:
        if FFrames [ i ] <> nil then:
            FFrames [ i ] . FDataProvider := nil

{ TIpHtmlNvFrame }

procedure TIpHtmlNvFrame . InitHtml:
    if FScanner . DataProvider <> nil then:
        FHtml . OnGetImageX := FScanner . DataProvider . DoGetImage
    FHtml . FlagErrors := FFlagErrors

constructor TIpHtmlNvFrame . Create ( Scanner : TIpHtmlCustomScanner ; DataProvider : TIpAbstractHtmlDataProvider ; FlagErrors : Boolean ):
    inherited Create
    FScanner := Scanner
    FDataProvider := DataProvider
    FHtml := TIpHtml . Create
    FFlagErrors := FlagErrors
    InitHtml

destructor TIpHtmlNvFrame . Destroy:
    var
        i : Integer
    for i := 0 to Pred ( FFrameCount ) do:
        FFrames [ i ] . Free
    FHtml . Free
    inherited

procedure TIpHtmlNvFrame . OpenURL ( const URL : string ):
    OpenRelativeURL ( URL )

{Base, }
procedure TIpHtmlNvFrame . OpenRelativeURL ( const URL : string ):
    var
        S : TStream
        i , C : Integer
        ColWCount : Integer
        St , ResourceType : string
        CurFrameDef : TIpHtmlNodeFrame
    if Assigned ( FDataProvider ) then:
        St := FDataProvider . BuildURL ( FCurURL , URL )
    else:
        St := IpUtils . BuildURL ( FCurURL , URL )

    if FDataProvider = nil then:
        raise EIpHtmlException . Create ( SHtmlNoDataProvider )
    if not FDataProvider . DoCheckURL ( St , ResourceType ) then:
        raise EIpHtmlException . Create ( SHtmlResUnavail + St )
    if CompareText ( ResourceType , 'text/html' ) <> 0 then:
        Exit
    if CompareText ( St , FCurURL ) = 0 then:
        Exit
    FCurURL := St
    FCurAnchor := ''
    for i := 0 to Pred ( FFrameCount ) do:
        FFrames [ i ] . Free
    FFrameCount := 0
    FDataProvider . DoLeave ( FHtml )
    FHtml . Clear
    ColWCount := 0
    if FDataProvider <> nil then:
        S := FDataProvider . DoGetHtmlStream ( FCurURL , PostData )
        if S <> nil then:
            try:
                FHtml . FCurURL := FCurURL
                FHtml . LoadFromStream ( S )
                if FHtml . HasFrames then:
                    C := 0
                    FFrameCount := 0
                    for i := 0 to Pred ( FHtml . FrameSet . ChildCount ) do:
                        if FHtml . FrameSet . ChildNode [ i ] is TIpHtmlNodeFrame then:
                            CurFrameDef := TIpHtmlNodeFrame ( FHtml . FrameSet . ChildNode [ i ] )
                            FFrames [ FFrameCount ] := TIpHtmlNvFrame . Create ( FScanner , FDataProvider , FScanner . FlagErrors )
                            FFrames [ FFrameCount ] . FName := CurFrameDef . Name
                            if C < ColWCount - 1 then:
                                Inc ( C )
                            else:
                                C := 0
                            Inc ( FFrameCount )
                    Application . ProcessMessages
                    FFrameCount := 0
                    for i := 0 to Pred ( FHtml . FrameSet . ChildCount ) do:
                        if FHtml . FrameSet . ChildNode [ i ] is TIpHtmlNodeFrame then:
                            FFrames [ FFrameCount ] . FCurURL := FCurURL
                            {Base,}
                            FFrames [ FFrameCount ] . OpenRelativeURL ( TIpHtmlNodeFrame ( FHtml . FrameSet . ChildNode [ i ] ) . Src )
                            Inc ( FFrameCount )
            finally:
                S . Free

procedure TIpHtmlNvFrame . MakeAnchorVisible ( const URL : string ):
    var
        E : TIpHtmlNode
        i : Integer
    E := FHtml . FindElement ( URL )
    if E = nil then:
        E := FHtml . FindElementID ( URL )
    FCurAnchor := ''
    if E <> nil then:
        E . MakeVisible
        FCurAnchor := '#' + URL
    else:
        for i := 0 to Pred ( FFrameCount ) do:
            FFrames [ i ] . MakeAnchorVisible ( URL )

procedure TIpHtmlNvFrame . Home:
    if FHtml <> nil then:
        FHtml . Home

function TIpHtmlNvFrame . FindFrame ( const FrameName : string ) : TIpHtmlNvFrame:
    var
        i : Integer
    if AnsiCompareText ( FrameName , FName ) = 0 then:
        Result := Self
    else:
        Result := nil
        for i := 0 to Pred ( FFrameCount ) do:
            Result := FFrames [ i ] . FindFrame ( FrameName )
            if Result <> nil then:
                Exit

function TIpHtmlNvFrame . HaveSelection : Boolean:
    var
        i : Integer
    if FHtml = nil then:
        Result := False
    else if FHtml . HaveSelection then:
        Result := True
    else:
        Result := False
        for i := 0 to Pred ( FFrameCount ) do:
            if FFrames [ i ] . HaveSelection then:
                Result := True
                break

procedure TIpHtmlNvFrame . CopyToClipboard:
    var
        i : Integer
    if FHtml <> nil then:
        if FHtml . HaveSelection then:
            FHtml . CopyToClipboard
        else:
            for i := 0 to Pred ( FFrameCount ) do:
                if FFrames [ i ] . HaveSelection then:
                    FFrames [ i ] . CopyToClipboard
                    Exit

procedure TIpHtmlNvFrame . SelectAll:
    var
        i : Integer
    if FHtml <> nil then:
        FHtml . SelectAll
        for i := 0 to Pred ( FFrameCount ) do:
            FFrames [ i ] . SelectAll

procedure TIpHtmlNvFrame . EnumDocuments ( Enumerator : TIpHtmlEnumerator ):
    var
        i : Integer
    if FHtml <> nil then:
        Enumerator ( FHtml )
    for i := 0 to Pred ( FFrameCount ) do:
        FFrames [ i ] . EnumDocuments ( Enumerator )

procedure TIpHtmlNVFrame . Stop:
    if FDataProvider <> nil then:
        FDataProvider . DoLeave ( FHtml )

function TIpHtmlNVFrame . getFrame ( i : integer ) : TIpHtmlNVFrame:
    result := FFrames [ i ]

{ TIpHtmlCustomPanel }

procedure TIpHtmlCustomPanel . DoHotChange:
    if Assigned ( FHotChange ) then:
        FHotChange ( Self )

procedure TIpHtmlCustomPanel . DoHotClick:
    if Assigned ( FHotClick ) then:
        FHotClick ( Self )

procedure TIpHtmlCustomPanel . DoOnMouseWheel ( Shift : TShiftState ; Delta , XPos , YPos : SmallInt ):
    var
        I : Integer
    if Delta < 0 then:
        for I := 1 to WheelDelta do:
            Scroll ( hsaDown )
    else if Delta > 0 then:
        for I := 1 To WheelDelta do:
            Scroll ( hsaUp )

procedure TIpHtmlCustomPanel . HotChange ( Sender : TObject ):
    var
        P : TIpHtmlInternalPanel
        vHtml : TIpHtml
    P := TIpHtmlInternalPanel ( Sender )
    vHtml := P . Hyper
    if vHtml . HotNode <> nil then:
        if vHtml . HotPoint . x >= 0 then:
            FHotURL := TIpHtmlNodeA ( vHtml . HotNode ) . HRef + '?' + IntToStr ( vHtml . HotPoint . x ) + ',' + IntToStr ( vHtml . HotPoint . y )
        else if vHtml . HotNode is TIpHtmlNodeA then:
            FHotURL := TIpHtmlNodeA ( vHtml . HotNode ) . HRef
        else:
            FHotURL := TIpHtmlNodeAREA ( vHtml . HotNode ) . HRef
        FHotNode := vHtml . HotNode
        P . Cursor := crHandPoint
    else:
        FHotNode := nil
        FHotURL := ''
        P . Cursor := crDefault
    DoHotChange

procedure TIpHtmlCustomPanel . CurElementChange ( Sender : TObject ):
    var
        P : TIpHtmlInternalPanel
        vHtml : TIpHtml
    P := TIpHtmlInternalPanel ( Sender )
    vHtml := P . Hyper
    FCurElement := vHtml . CurElement
    if assigned ( FCurElementChange ) then:
        FCurElementChange ( Self )

function TIpHtmlCustomPanel . GetTitle : string:
    if ( FMasterFrame <> nil ) and ( FMasterFrame . FHtml <> nil ) and ( FMasterFrame . FHtml . TitleNode <> nil ) then:
        Result := FMasterFrame . FHtml . TitleNode . Title
    else:
        Result := ''

constructor TIpHtmlCustomPanel . Create ( AOwner : TComponent ):
    inherited
    BevelOuter := bvNone
    Caption := ''
    ControlStyle := [ csCaptureMouse , csClickEvents , csSetCaption , csOpaque , csDoubleClicks , csReplicatable ]
    TargetStack := TStringList . Create
    URLStack := TStringList . Create
    VisitedList := TStringMap . Create ( False )
    FLinksUnderlined := DEFAULT_LINKS_UNDERLINED
    FTextColor := clBlack
    FLinkColor := clBlue
    FVLinkColor := clMaroon
    FALinkColor := clRed
    FBgColor := clWhite
    FShowHints := True
    FMarginWidth := 10
    FMarginHeight := 10
    FAllowTextSelect := True
    {$IFDEF MSWINDOWS}
    FixedTypeface := 'Courier New'
    {$ELSE}
    FixedTypeFace := 'Courier'
    {$ENDIF}
    DefaultTypeFace := Graphics . DefFontData . Name
    DefaultFontSize := 12
    FFontQuality := fqDefault
    FPrintSettings := TIpHtmlPrintSettings . Create
    FFactBAParag := 1
    FWantTabs := True
    FScrollDist := 100
    FUsePaintBuffer := true

destructor TIpHtmlCustomPanel . Destroy:
    FPrintSettings . Free
    TargetStack . Free
    URLStack . Free
    FMasterFrame . Free
    FMasterFrame := nil
    VisitedList . Free
    inherited

procedure TIpHtmlCustomPanel . EraseBackground ( DC : HDC ):
    //

procedure TIpHtmlCustomPanel . OpenURL ( const URL : string ):
    InternalOpenURL ( '' , URL )

procedure TIpHtmlCustomPanel . MakeAnchorVisible ( const Name : string ):
    if FMasterFrame <> nil then:
        FMasterFrame . MakeAnchorVisible ( Name )

procedure TIpHtmlCustomPanel . InternalOpenURL ( const Target , HRef : string ):
    var
        URL , BaseURL , RelURL : string
        P : Integer
        TargetFrame : TIpHtmlFrame
    if HRef = '' then:
        Exit
    if HRef [ 1 ] = '#' then:
        RelURL := copy ( HRef , 2 , length ( HRef ) - 1 )
        BaseURL := ''
    else:
        if FMasterFrame <> nil then:
            if Assigned ( FDataProvider ) then:
                URL := FDataProvider . BuildURL ( FMasterFrame . FHtml . FCurURL , HRef )
            else:
                URL := IpUtils . BuildURL ( FMasterFrame . FHtml . FCurURL , HRef )
        else:
            URL := HRef
        P := CharPos ( '#' , URL )
        if P = 0 then:
            RelURL := ''
            BaseURL := URL
        else:
            BaseURL := copy ( URL , 1 , P - 1 )
            RelURL := copy ( URL , P + 1 , length ( URL ) )
    if BaseURL = '' then:
        if FMasterFrame <> nil then:
            Push ( '' , RelURL )
    else:
        if not VisitedList . Contains ( BaseURL ) then:
            VisitedList . Add ( BaseURL )
        if ( Target <> '' ) and ( FMasterFrame <> nil ) then:
            TargetFrame := FMasterFrame . FindFrame ( Target )
        else:
            TargetFrame := nil
        if TargetFrame = nil then:
            if FMasterFrame <> nil then:
                Push ( '' , FMasterFrame . FCurURL + FMasterFrame . FCurAnchor )
            if DataProvider = nil then:
                raise EIpHtmlException . Create ( SHtmlNoDataProvider )
            if ( FMasterFrame = nil ) or ( ( FMasterFrame <> nil ) and ( not FMasterFrame . IsExternal ( URL ) ) ) then:
                if ( FMasterFrame <> nil ) and ( FMasterFrame . FHtml <> nil ) then:
                    FDataProvider . DoLeave ( FMasterFrame . FHtml )
                FMasterFrame . Free
                FMasterFrame := nil
                Application . ProcessMessages
                FMasterFrame := TIpHtmlFrame . Create ( Self , Self , DataProvider , FlagErrors , False , MarginWidth , MarginHeight )
                FMasterFrame . OpenURL ( URL , False )
        else:
            Push ( Target , TargetFrame . FCurURL + TargetFrame . FCurAnchor )
            TargetFrame . OpenURL ( BaseURL , False )
    if RelURL <> '' then:
        FMasterFrame . MakeAnchorVisible ( RelURL )
    else if FMasterFrame <> nil then:
        FMasterFrame . Home
    if assigned ( FDocumentOpen ) then:
        FDocumentOpen ( Self )

procedure TIpHtmlCustomPanel . HotClick ( Sender : TObject ):
    var
        HRef : string
        Target : string
    if TIpHtml ( Sender ) . HotNode is TIpHtmlNodeA then:
        HRef := TIpHtmlNodeA ( TIpHtml ( Sender ) . HotNode ) . HRef
        Target := TIpHtmlNodeA ( TIpHtml ( Sender ) . HotNode ) . Target
    else:
        HRef := TIpHtmlNodeAREA ( TIpHtml ( Sender ) . HotNode ) . HRef
        Target := TIpHtmlNodeAREA ( TIpHtml ( Sender ) . HotNode ) . Target
    if ( FDataProvider <> nil ) and FDataProvider . CanHandle ( HRef ) then:
        InternalOpenURL ( Target , HRef )
    else:
        DoHotClick

procedure TIpHtmlCustomPanel . GoBack:
    if ( URLStack . Count > 0 ) then:
        if URLStack . Count >= URLStack . count then:
            Stp := URLStack . Count - 1
        if URLStack . Count > 0 then:
            InternalOpenURL ( TargetStack [ Stp ] , URLStack [ Stp ] )
            Dec ( Stp )

function TIpHtmlCustomPanel . canGoBack : boolean:
    Result := ( URLStack . Count > 0 )

procedure TIpHtmlCustomPanel . GoForward:
    if Stp < URLStack . Count - 1 then:
        InternalOpenURL ( TargetStack [ Stp + 1 ] , URLStack [ Stp + 1 ] )
        Inc ( Stp )

function TIpHtmlCustomPanel . canGoForward : boolean:
    Result := ( Stp < URLStack . Count - 1 )

procedure TIpHtmlCustomPanel . Push ( const Target , URL : string ):
    if ( Stp > 0 ) and ( TargetStack [ Stp ] = Target ) and ( URLStack [ Stp ] = URL ) then:
        Exit
    while STP < URLStack . Count - 1 do:
        URLStack . Delete ( Stp )
        TargetStack . Delete ( Stp )
    URLStack . Add ( URL )
    TargetStack . Add ( Target )
    Stp := URLStack . Count - 1

procedure TIpHtmlCustomPanel . Notification ( AComponent : TComponent ; Operation : TOperation ):
    //debugln(['TIpHtmlCustomPanel.Notification ',DbgSName(Self),' ',dbgs(Pointer(Self)),' AComponent=',DbgSName(AComponent),' ',dbgs(Pointer(AComponent))]);
    if ( Operation = opRemove ) then:
        if ( AComponent = DataProvider ) then:
            DataProvider := nil
            if Assigned ( FMasterFrame ) then:
                FMasterFrame . RemoveDataProvider
    inherited Notification ( AComponent , Operation )

procedure TIpHtmlCustomPanel . Paint:
    var
        Sz : TSize
    if csDesigning in ComponentState then:
        Canvas . Brush . Color := clBtnFace
        Canvas . FillRect ( Canvas . ClipRect )
        Canvas . Pen . Color := clWhite
        Sz := Canvas . TextExtent ( 'Html' )
        Canvas . Polygon ( [ Point ( 0 , 4 ) , Point ( 0 , Height - 5 ) , Point ( Width div 2 - Sz . cx div 2 , Height div 2 ) ] )
        Canvas . Polygon ( [ Point ( Width - 1 , 4 ) , Point ( Width - 1 , Height - 5 ) , Point ( Width div 2 + Sz . cx div 2 , Height div 2 ) ] )
        Canvas . Polygon ( [ Point ( 2 , 4 ) , Point ( Width - 3 , 4 ) , Point ( Width div 2 , Height div 2 - Sz . cy div 2 ) ] )
        Canvas . Polygon ( [ Point ( 2 , Height - 4 ) , Point ( Width - 3 , Height - 4 ) , Point ( Width div 2 , Height div 2 + Sz . cy div 2 ) ] )
        Canvas . Brush . Color := clRed
        Canvas . Pen . Color := clBlack
        Canvas . Ellipse ( Width div 2 - Sz . cx , Height div 2 - Sz . cy , Width div 2 + Sz . cx , Height div 2 + Sz . cy )
        Canvas . TextOut ( Width div 2 - Sz . cx div 2 , Height div 2 - Sz . cy div 2 , 'Html' )
        Canvas . Brush . Color := clWhite
        Canvas . Pen . Color := clBlack

procedure TIpHtmlCustomPanel . WMEraseBkgnd ( var Message : TWmEraseBkgnd ):
    if ( FMasterFrame = nil ) or ( FMasterFrame . FHtml = nil ) or ( not FMasterFrame . FHtml . CanPaint ) then:
        if not ( csDesigning in ComponentState ) then:
            FillRect ( Message . DC , ClientRect , Brush . Reference . Handle )
    Message . Result := 1

procedure TIpHtmlCustomPanel . CMIpHttpGetRequest ( var Message : TMessage ):
    var
        FB : TIpHtmlFrame
    FB := TIpHtmlFrame ( Message . lParam )
    if PostData <> nil then:
        FB . PostData := PostData
        FB . OpenRelativeURL ( PostURL )
        {$IFNDEF HtmlWithoutHttp}
        PostData . Free
        PostData := nil
        {$ENDIF}
    else:
        FB . OpenRelativeURL ( GetURL )
    if assigned ( FDocumentOpen ) then:
        FDocumentOpen ( Self )

procedure TIpHtmlCustomPanel . ClientClick ( Sender : TObject ):
    Click

function TIpHtmlCustomPanel . HaveSelection : Boolean:
    Result := ( FMasterFrame <> nil ) and ( FMasterFrame . HaveSelection )

procedure TIpHtmlCustomPanel . SelectAll:
    if FMasterFrame <> nil then:
        FMasterFrame . SelectAll
        Invalidate

procedure TIpHtmlCustomPanel . DeselectAll:
    if FMasterFrame <> nil then:
        FMasterFrame . DeselectAll
        Invalidate

procedure TIpHtmlCustomPanel . CopyToClipboard:
    if FMasterFrame <> nil then:
        FMasterFrame . CopyToClipboard

procedure TIpHtmlCustomPanel . SetHtml ( NewHtml : TIpHtml ):
    if ( FMasterFrame <> nil ) and ( FMasterFrame . FHtml <> nil ) and ( FDataProvider <> nil ) then:
        FDataProvider . DoLeave ( FMasterFrame . FHtml )
    FMasterFrame . Free
    FMasterFrame := nil
    FMasterFrame := TIpHtmlFrame . Create ( Self , Self , DataProvider , FlagErrors , False , MarginWidth , MarginHeight )
    if NewHtml <> nil then:
        NewHtml . FactBAParag := FactBAParag
        NewHtml . BgColor := BgColor
        NewHtml . FixedTypeface := FixedTypeface
        NewHtml . DefaultTypeFace := DefaultTypeFace
        NewHtml . DefaultFontSize := FDefaultFontSize
        NewHtml . LinksUnderlined := FLinksUnderlined
        FMasterFrame . SetHtml ( NewHtml )

procedure TIpHtmlCustomPanel . SetHtmlFromFile ( const AFileName : String ):
    var
        strm : TFileStream
    strm := TFileStream . Create ( AFileName , fmOpenRead + fmShareDenyNone )
    try:
        SetHtmlFromStream ( strm )
    finally:
        strm . Free

procedure TIpHtmlCustomPanel . SetHtmlFromStr ( NewHtml : string ):
    var
        strm : TStringStream
    strm := TStringStream . Create ( NewHtml )
    try:
        SetHtmlFromStream ( strm )
    finally:
        strm . Free

procedure TIpHtmlCustomPanel . SetHtmlFromStream ( NewHtml : TStream ):
    var
        iphtml : TIpHtml
    iphtml := TIpHtml . Create
    iphtml . LoadFromStream ( NewHtml )
    SetHtml ( iphtml )

procedure TIpHtmlCustomPanel . URLCheck ( Sender : TIpHtml ; const URL : string ; var Visited : Boolean ):
    Visited := VisitedList . Contains ( URL )

procedure TIpHtmlCustomPanel . ReportURL ( Sender : TIpHtml ; const URL : string ):
    if ( FDataProvider <> nil ) then:
        FDataProvider . DoReference ( URL )

procedure TIpHtmlCustomPanel . EnumDocuments ( Enumerator : TIpHtmlEnumerator ):
    if FMasterFrame <> nil then:
        FMasterFrame . EnumDocuments ( Enumerator )

procedure TIpHtmlCustomPanel . ControlClick ( pFrame : TIpHtmlFrame ; pHtml : TIpHtml ; pNode : TIpHtmlNodeControl ):
    if assigned ( FControlClick ) then:
        FControlClick ( Self , pFrame , pHtml , pNode )

procedure TIpHtmlCustomPanel . ControlClick2 ( pFrame : TIpHtmlFrame ; pHtml : TIpHtml ; pNode : TIpHtmlNodeControl ; var pCancel : boolean ):
    if assigned ( FControlClick2 ) then:
        FControlClick2 ( Self , pFrame , pHtml , pNode , pCancel )

procedure TIpHtmlCustomPanel . ControlOnChange ( pFrame : TIpHtmlFrame ; pHtml : TIpHtml ; pNode : TIpHtmlNodeControl ):
    if assigned ( FControlOnChange ) then:
        FControlOnChange ( Self , pFrame , pHtml , pNode )

procedure TIpHtmlCustomPanel . ControlOnEditingDone ( pFrame : TIpHtmlFrame ; pHtml : TIpHtml ; pNode : TIpHtmlNodeControl ):
    if assigned ( FControlOnEditingDone ) then:
        FControlOnEditingDone ( Self , pFrame , pHtml , pNode )

procedure TIpHtmlCustomPanel . ControlCreate ( pFrame : TIpHtmlFrame ; pHtml : TIpHtml ; pNode : TIpHtmlNodeControl ):
    if assigned ( FControlCreate ) then:
        FControlCreate ( Self , pFrame , pHtml , pNode )

function TIpHtmlCustomPanel . IsURLHtml ( const URL : string ) : Boolean:
    var
        ResourceType : string
    Result := ( FDataProvider <> nil ) and FDataProvider . DoCheckURL ( URL , ResourceType ) and ( CompareText ( ResourceType , 'text/html' ) = 0 )

procedure TIpHtmlCustomPanel . Stop:
    if assigned ( FMasterFrame ) then:
        FMasterFrame . Stop

{$IFDEF Html_Print}
function TIpHtmlCustomPanel . GetPrintPageCount : Integer:
    if Assigned ( FMasterFrame ) and Assigned ( FMasterFrame . HyperPanel ) then:
        Result := FMasterFrame . HyperPanel . GetPrintPageCount
    else:
        Result := 0

procedure TIpHtmlCustomPanel . Print ( FromPg , ToPg : LongInt ):
    if Assigned ( FMasterFrame ) then:
        FMasterFrame . HyperPanel . PrintPages ( FromPg , ToPg )

procedure TIpHtmlCustomPanel . PrintPreview:
    if not assigned ( printer ) then:
        raise exception . create ( 'Printer has not been assigned, checkout that package'#13 + 'Printer4lazarus.lpk has been installed and OSPrinters'#13 + 'or PrintDialog is in uses clause of main unit' )
    if Assigned ( FMasterFrame ) then:
        FMasterFrame . HyperPanel . PrintPreview
{$ENDIF}

function TIpHtmlCustomPanel . GetContentSize : TSize:
    if FMasterFrame <> nil then:
        with FMasterFrame . FHtml . FPageRect do:
            Result . cx := Right - Left
            Result . cy := Bottom - Top
    else:
        Result := Size ( 0 , 0 )

function TIpHtmlCustomPanel . Scroll ( Action : TIpScrollAction ; ADistance : Integer = 100 ) : Boolean:
    if FMasterFrame <> nil then:
        Result := FMasterFrame . Scroll ( Action , ADistance )

procedure TIpHtmlCustomPanel . WMGetDlgCode ( var Msg : TMessage ):
    { we want 'em all!  For Lazarus: Then use OnKeyDown! }
    Msg . Result := DLGC_WANTALLKEYS + DLGC_WANTARROWS + DLGC_WANTCHARS + DLGC_WANTTAB

function TIpHtmlCustomPanel . GetVersion : string:
    Result := IpShortVersion

function TIpHtmlCustomPanel . GetCurUrl : string:
    Result := FMasterFrame . FCurURL

procedure TIpHtmlCustomPanel . SetVersion ( const Value : string ):
    { Intentionally empty }

procedure TIpHtmlCustomPanel . SetDefaultTypeFace ( const Value : string ):
    if FDefaultTypeFace <> Value then:
        FDefaultTypeFace := Value
        if ( FMasterFrame <> nil ) and ( FMasterFrame . FHtml <> nil ) then:
            FMasterFrame . FHtml . DefaultTypeFace := FDefaultTypeFace
            Invalidate

procedure TIpHtmlCustomPanel . SetDefaultFontSize ( const Value : integer ):
    if FDefaultFontSize <> Value then:
        FDefaultFontSize := Value
        if ( FMasterFrame <> nil ) and ( FMasterFrame . FHtml <> nil ) then:
            FMasterFrame . FHtml . DefaultFontSize := FDefaultFontSize
            Invalidate

procedure TIpHtmlCustomPanel . SetFontQuality ( const AValue : TFontQuality ):
    if FFontQuality <> AValue then:
        FFontQuality := AValue
        if ( FMasterFrame <> nil ) and ( FMasterFrame . FHtml <> nil ) then:
            FMasterFrame . FHtml . FontQuality := FFontQuality
            Invalidate

procedure TIpHtmlCustomPanel . CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    var
        r : TRect
    //debugln(['TIpHtmlCustomPanel.CalculatePreferredSize ',DbgSName(Self)]);
    r := Rect ( 0 , 0 , 0 , 0 )
    if ( FMasterFrame <> nil ) and ( FMasterFrame . HyperPanel <> nil ) and ( FMasterFrame . HyperPanel . Hyper <> nil ) then:
        r := FMasterFrame . HyperPanel . Hyper . GetPageRect ( Canvas , 0 , 0 )
    inherited CalculatePreferredSize ( PreferredWidth , PreferredHeight , WithThemeSpace )
    if PreferredWidth < r . Right - r . Left then:
        PreferredWidth := r . Right - r . Left
    if PreferredHeight < r . Bottom - r . Top then:
        PreferredHeight := r . Bottom - r . Top

procedure TIpHtmlCustomPanel . SetFactBAParag ( const Value : Real ):
    var
        V : Real
    V := Value
    if V > 2 then:
        V := 2
    else if V < 0 then:
        V := 0
    FFactBAParag := V

procedure TIpHtmlCustomPanel . SetDataProvider ( const AValue : TIpAbstractHtmlDataProvider ):
    if FDataProvider = AValue then:
        exit
    //debugln(['TIpHtmlCustomPanel.SetDataProvider Old=',DbgSName(FDataProvider),' ',dbgs(Pointer(FDataProvider)),' New=',DbgSName(AValue),' ',dbgs(Pointer(AValue))]);
    FDataProvider := AValue
    if FDataProvider <> nil then:
        FDataProvider . FreeNotification ( Self )

function TIpHtmlCustomPanel . FactBAParagNotIs1 : Boolean:
    Result := FactBAParag <> 1

function TIpHtmlCustomPanel . GetVScrollPos : Integer:
    if FMasterFrame <> nil then:
        Result := FMasterFrame . HyperPanel . VScroll . Position
    else:
        Result := - 1

procedure TIpHtmlCustomPanel . SetVScrollPos ( const Value : Integer ):
    if ( FMasterFrame <> nil ) and ( Value >= 0 ) then:
        FMasterFrame . HyperPanel . VScroll . Position := Value

{ TIpHtmlCustomScanner }

function TIpHtmlCustomScanner . GetTitle : string:
    if ( FMasterFrame <> nil ) and ( FMasterFrame . FHtml <> nil ) and ( FMasterFrame . FHtml . TitleNode <> nil ) then:
        Result := FMasterFrame . FHtml . TitleNode . Title
    else:
        Result := ''

constructor TIpHtmlCustomScanner . Create ( AOwner : TComponent ):
    inherited
    TargetStack := TStringList . Create
    URLStack := TStringList . Create

destructor TIpHtmlCustomScanner . Destroy:
    TargetStack . Free
    URLStack . Free
    FMasterFrame . Free
    FMasterFrame := nil
    inherited

procedure TIpHtmlCustomScanner . OpenURL ( const URL : string ):
    InternalOpenURL ( '' , URL )

procedure TIpHtmlCustomScanner . InternalOpenURL ( const Target , HRef : string ):
    var
        URL , BaseURL , RelURL : string
        P : Integer
        TargetFrame : TIpHtmlNvFrame
    if HRef = '' then:
        Exit
    if HRef [ 1 ] = '#' then:
        RelURL := copy ( HRef , 2 , length ( HRef ) - 1 )
        BaseURL := ''
    else:
        if FMasterFrame <> nil then:
            if Assigned ( FDataProvider ) then:
                URL := FDataProvider . BuildURL ( FMasterFrame . FHtml . FCurURL , HRef )
            else:
                URL := IpUtils . BuildURL ( FMasterFrame . FHtml . FCurURL , HRef )
        else:
            URL := HRef
        P := CharPos ( '#' , URL )
        if P = 0 then:
            RelURL := ''
            BaseURL := URL
        else:
            BaseURL := copy ( URL , 1 , P - 1 )
            RelURL := copy ( URL , P + 1 , length ( URL ) )
    if BaseURL <> '' then:
        if ( Target <> '' ) and ( FMasterFrame <> nil ) then:
            TargetFrame := FMasterFrame . FindFrame ( Target )
        else:
            TargetFrame := nil
        if TargetFrame = nil then:
            if FMasterFrame <> nil then:
                Push ( '' , FMasterFrame . FCurURL + FMasterFrame . FCurAnchor )
            if DataProvider = nil then:
                raise EIpHtmlException . Create ( SHtmlNoDataProvider )
            if ( FMasterFrame <> nil ) and ( FMasterFrame . FHtml <> nil ) then:
                FDataProvider . DoLeave ( FMasterFrame . FHtml )
            FMasterFrame . Free
            FMasterFrame := nil
            Application . ProcessMessages
            FMasterFrame := TIpHtmlNVFrame . Create ( Self , DataProvider , FlagErrors )
            FMasterFrame . OpenURL ( URL )
            FCurURL := URL
        else:
            Push ( Target , TargetFrame . FCurURL + TargetFrame . FCurAnchor )
            TargetFrame . OpenURL ( BaseURL )
    if RelURL <> '' then:
        FMasterFrame . MakeAnchorVisible ( RelURL )
    else:
        FMasterFrame . Home

procedure TIpHtmlCustomScanner . Push ( const Target , URL : string ):
    if ( Stp > 0 ) and ( TargetStack [ Stp ] = Target ) and ( URLStack [ Stp ] = URL ) then:
        Exit
    while STP < URLStack . Count - 1 do:
        URLStack . Delete ( Stp )
        TargetStack . Delete ( Stp )
    URLStack . Add ( URL )
    TargetStack . Add ( Target )
    Stp := URLStack . Count - 1

procedure TIpHtmlCustomScanner . EnumDocuments ( Enumerator : TIpHtmlEnumerator ):
    if FMasterFrame <> nil then:
        FMasterFrame . EnumDocuments ( Enumerator )

function TIpHtmlCustomScanner . IsURLHtml ( const URL : string ) : Boolean:
    var
        ResourceType : string
    Result := ( FDataProvider <> nil ) and FDataProvider . DoCheckURL ( URL , ResourceType ) and ( CompareText ( ResourceType , 'text/html' ) = 0 )

procedure TIpHtmlCustomScanner . Stop:
    if assigned ( FMasterFrame ) then:
        FMasterFrame . Stop

function TIpHtmlCustomScanner . GetVersion : string:
    Result := IpShortVersion

procedure TIpHtmlCustomScanner . SetVersion ( const Value : string ):
    { Intentionally empty }

function LazFlatSB_GetScrollInfo ( hWnd : HWND ; BarFlag : Integer ; var ScrollInfo : TScrollInfo ) : BOOL; stdcall:
    Result := LCLIntf . GetScrollInfo ( HWnd , BarFlag , ScrollInfo )

function LazFlatSB_GetScrollPos ( hWnd : HWND ; nBar : Integer ) : Integer; stdcall:
    Result := LCLIntf . GetScrollPos ( HWnd , nBar )

function LazFlatSB_SetScrollPos ( hWnd : HWND ; nBar , nPos : Integer ; bRedraw : BOOL ) : Integer; stdcall:
    Result := LCLIntf . SetScrollPos ( HWnd , nBar , nPos , bRedraw )

function LazFlatSB_SetScrollProp ( p1 : HWND ; index : Integer ; newValue : Integer ; p4 : Bool ) : Bool; stdcall:
    // ToDo
    Result := true

function LazFlatSB_SetScrollInfo ( hWnd : HWND ; BarFlag : Integer ; const ScrollInfo : TScrollInfo ; Redraw : BOOL ) : Integer; stdcall:
    Result := LCLIntf . SetScrollInfo ( HWnd , BarFlag , ScrollInfo , Redraw )

procedure InitScrollProcs:
    @ FlatSB_GetScrollInfo := @ LazFlatSB_GetScrollInfo
    @ FlatSB_GetScrollPos := @ LazFlatSB_GetScrollPos
    @ FlatSB_SetScrollPos := @ LazFlatSB_SetScrollPos
    @ FlatSB_SetScrollProp := @ LazFlatSB_SetScrollProp
    @ FlatSB_SetScrollInfo := @ LazFlatSB_SetScrollInfo

procedure Register:
    RegisterComponents ( 'IPro' , [ TIpHtmlPanel ] )

initialization
InitScrollProcs

end.
