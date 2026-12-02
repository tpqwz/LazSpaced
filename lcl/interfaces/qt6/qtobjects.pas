{
 *****************************************************************************
 *                              QtObjects.pas                                *
 *                              --------------                               *
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit qtobjects

{$mode objfpc}
{$H+}

interface

{$I qtdefines.inc}

// Bindings
// Free Pascal
// LCL
uses qt6 , Classes , SysUtils , Types , LCLType , LCLIntf , LCLProc , LazUTF8 , Menus , Graphics , ClipBrd , ExtCtrls , Interfacebase , maps

type
    // forward declarations
    TQActions = Array of QActionH
    TQtImage = class
    TQtFontMetrics = class
    TQtFontInfo = class
    TQtTimer = class
    TRop2OrCompositionSupport = ( rocNotSupported , rocSupported , rocUndefined )

    { TQtObject }
    TQtObject = class ( TObject ):
        private
        FUpdateCount : Integer
        FInEventCount : Integer
        FReleaseInEvent : Boolean
        public
        FDeleteLater : Boolean
        FEventHook : QObject_hookH
        FDestroyedHook : QObject_hookH
        TheObject : QObjectH
        constructor Create; virtual; overload;
        destructor Destroy; override;
        procedure Release; virtual;
        public
        procedure AttachEvents; virtual;
        procedure DetachEvents; virtual;
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; virtual; abstract;
        procedure Destroyed; cdecl; virtual;
        procedure BeginEventProcessing
        procedure EndEventProcessing
        function InEvent : Boolean
        public
        procedure BeginUpdate; virtual;
        procedure EndUpdate; virtual;
        function InUpdate : Boolean

    { TQtResource }

    TQtResource = class ( TObject ):
        public
        Owner : TObject
        FShared : Boolean
        FSelected : Boolean

    { TQtActionGroup }

    TQtActionGroup = class ( TObject ):
        private
        FActions : TQActions
        FGroupIndex : integer
        FHandle : QActionGroupH
        function getEnabled : boolean
        function getExclusive : boolean
        function getVisible : boolean
        procedure setEnabled ( const AValue : boolean )
        procedure setExclusive ( const AValue : boolean )
        procedure setVisible ( const AValue : boolean )
        public
        constructor Create ( const AParent : QObjectH = nil )
        destructor Destroy; override;
        function addAction ( action : QActionH ) : QActionH; overload;
        function addAction ( text : WideString ) : QActionH; overload;
        function addAction ( icon : QIconH ; text : WideString ) : QActionH; overload;
        procedure removeAction ( action : QActionH )
        function actions : TQActions
        function checkedAction : QActionH
        procedure setDisabled ( ADisabled : Boolean )
        property Enabled : boolean read getEnabled write setEnabled
        property Exclusive : boolean read getExclusive write setExclusive
        property GroupIndex : integer read FGroupIndex write FGroupIndex
        property Handle : QActionGroupH read FHandle
        property Visible : boolean read getVisible write setVisible

    { TQtAction }

    TQtAction = class ( TObject ):
        private
        FIcon : QIconH
        public
        FHandle : QActionH
        MenuItem : TMenuItem
        public
        constructor Create ( const AHandle : QActionH )
        destructor Destroy; override;
        public
        procedure SlotTriggered ( {%H-} checked : Boolean = False ); cdecl;
        public
        procedure setChecked ( p1 : Boolean )
        procedure setCheckable ( p1 : Boolean )
        procedure setEnabled ( p1 : Boolean )
        procedure setIcon ( const AIcon : QIconH )
        procedure setImage ( const AImage : TQtImage )
        procedure setVisible ( p1 : Boolean )

    { TQtImage }

    TQtImage = class ( TObject ):
        private
        FData : PByte
        FDataOwner : Boolean
        FHandle : QImageH
        public
        constructor Create
        constructor Create ( vHandle : QImageH ); overload;
        constructor Create ( AData : PByte ; width : Integer ; height : Integer ; format : QImageFormat ; const ADataOwner : Boolean = False ); overload;
        constructor Create ( AData : PByte ; width : Integer ; height : Integer ; bytesPerLine : Integer ; format : QImageFormat ; const ADataOwner : Boolean = False ); overload;
        destructor Destroy; override;
        function AsIcon ( AMode : QIconMode = QIconNormal ; AState : QIconState = QIconOff ) : QIconH
        function AsPixmap ( flags : QtImageConversionFlags = QtAutoColor ) : QPixmapH
        function AsBitmap ( flags : QtImageConversionFlags = QtAutoColor ) : QBitmapH
        procedure CopyFrom ( AImage : QImageH ; x , y , w , h : integer )
        public
        function height : Integer
        function width : Integer
        function depth : Integer
        function dotsPerMeterX : Integer
        function dotsPerMeterY : Integer
        function bits : PByte
        function numBytes : Integer
        function bytesPerLine : Integer
        procedure invertPixels ( InvertMode : QImageInvertMode = QImageInvertRgb )
        function getFormat : QImageFormat
        property Handle : QImageH read FHandle

    { TQtFont }

    TQtFont = class ( TQtResource ):
        private
        FDefaultFont : QFontH
        FMetrics : TQtFontMetrics
        FFontInfo : TQtFontInfo
        function GetFontInfo : TQtFontInfo
        function GetMetrics : TQtFontMetrics
        function GetDefaultFont : QFontH
        public
        FHandle : QFontH
        Angle : Integer
        public
        constructor Create ( CreateHandle : Boolean ); virtual;
        constructor Create ( AFromFont : QFontH ); virtual;
        destructor Destroy; override;
        public
        function getPointSize : Integer
        function getPixelSize : Integer
        function getWeight : QtFontWeight
        function getItalic : Boolean
        function getBold : Boolean
        function getUnderline : Boolean
        function getStrikeOut : Boolean
        function getFamily : WideString
        function getHintingPreference : QFontHintingPreference
        function getStyleStategy : QFontStyleStrategy

        procedure setPointSize ( p1 : Integer )
        procedure setPixelSize ( p1 : Integer )
        procedure setWeight ( p1 : QtFontWeight )
        procedure setBold ( p1 : Boolean )
        procedure setItalic ( b : Boolean )
        procedure setUnderline ( p1 : Boolean )
        procedure setStrikeOut ( p1 : Boolean )
        procedure setRawName ( p1 : string )
        procedure setFamily ( p1 : string )
        procedure setHintingPreference ( pref : QFontHintingPreference )
        procedure setStyleStrategy ( s : QFontStyleStrategy )
        procedure family ( retval : PWideString )
        function fixedPitch : Boolean

        property FontInfo : TQtFontInfo read GetFontInfo
        property Metrics : TQtFontMetrics read GetMetrics

    { TQtFontMetrics }

    TQtFontMetrics = class ( TObject ):
        private
        public
        FHandle : QFontMetricsH
        public
        constructor Create ( Parent : QFontH ); virtual;
        destructor Destroy; override;
        public
        function height : Integer
        function ascent : Integer
        function descent : Integer
        function leading : Integer
        function maxWidth : Integer
        procedure boundingRect ( retval : PRect ; r : PRect ; flags : Integer ; text : PWideString ; tabstops : Integer = 0 ; tabarray : PInteger = nil ); overload;
        procedure boundingRect ( retval : PRect ; r : PRect ; flags : Integer ; text : QStringH ; tabstops : Integer = 0 ; tabarray : PInteger = nil ); overload;
        function charWidth ( str : WideString ; pos : Integer ) : Integer; overload;
        function charWidth ( str : QStringH ; pos : Integer ) : Integer; overload;
        function width ( str : PWideString ; len : integer ) : integer; overload;
        function width ( str : QStringH ; len : integer ) : integer; overload;
        function averageCharWidth : Integer
        function elidedText ( const AText : WideString ; const AMode : QtTextElideMode ; const AWidth : Integer ; const AFlags : Integer = 0 ) : WideString

    { TQtFontInfo }

    TQtFontInfo = class ( TObject ):
        private
        function GetBold : Boolean
        function GetExactMatch : Boolean
        function GetFamily : WideString
        function GetFixedPitch : Boolean
        function GetFontStyle : QFontStyle
        function GetFontStyleHint : QFontStyleHint
        function GetItalic : Boolean
        function GetOverLine : Boolean
        function GetPixelSize : Integer
        function GetPointSize : Integer
        function GetRawMode : Boolean
        function GetStrikeOut : Boolean
        function GetUnderline : Boolean
        function GetWeight : Integer
        public
        FHandle : QFontInfoH
        public
        constructor Create ( AFont : QFontH ); virtual;
        destructor Destroy; override;
        public
        property Bold : Boolean read GetBold
        property Italic : Boolean read GetItalic
        property ExactMatch : Boolean read GetExactMatch
        property Family : WideString read GetFamily
        property FixedPitch : Boolean read GetFixedPitch
        property Overline : Boolean read GetOverLine
        property PointSize : Integer read GetPointSize
        property PixelSize : Integer read GetPixelSize
        property RawMode : Boolean read GetRawMode
        property StrikeOut : Boolean read GetStrikeOut
        property Style : QFontStyle read GetFontStyle
        property StyleHint : QFontStyleHint read GetFontStyleHint
        property Underline : Boolean read GetUnderline
        property Weight : Integer read GetWeight

    { TQtBrush }

    TQtBrush = class ( TQtResource ):
        private
        FRadialGradient : QRadialGradientH
        function getStyle : QtBrushStyle
        procedure setStyle ( style : QtBrushStyle )
        public
        FHandle : QBrushH
        constructor Create ( CreateHandle : Boolean ); virtual;
        constructor CreateWithRadialGradient ( ALogBrush : TLogRadialGradient )
        destructor Destroy; override;
        function getColor : PQColor
        function GetLBStyle ( out AStyle : LongWord ; out AHatch : PtrUInt ) : Boolean
        procedure setColor ( AColor : PQColor )
        procedure setTexture ( pixmap : QPixmapH )
        procedure setTextureImage ( image : QImageH )
        property Style : QtBrushStyle read getStyle write setStyle

    { TQtPen }

    TQtPen = class ( TQtResource ):
        private
        FIsExtPen : Boolean
        public
        FHandle : QPenH
        constructor Create ( CreateHandle : Boolean ); virtual;
        destructor Destroy; override;
        public
        function getCapStyle : QtPenCapStyle
        function getColor : TQColor
        function getCosmetic : Boolean
        function getJoinStyle : QtPenJoinStyle
        function getWidth : Integer
        function getStyle : QtPenStyle
        function getDashPattern : TQRealArray

        procedure setCapStyle ( pcs : QtPenCapStyle )
        procedure setColor ( p1 : TQColor )
        procedure setCosmetic ( b : Boolean )
        procedure setJoinStyle ( pcs : QtPenJoinStyle )
        procedure setStyle ( AStyle : QtPenStyle )
        procedure setBrush ( brush : QBrushH )
        procedure setWidth ( p1 : Integer )
        procedure setDashPattern ( APattern : PDWord ; ALength : DWord )

        property IsExtPen : Boolean read FIsExtPen write FIsExtPen

    { TQtRegion }

    TQtRegion = class ( TQtResource ):
        private
        FPolygon : QPolygonH
        function GetIsPolyRegion : Boolean
        public
        FHandle : QRegionH
        constructor Create ( CreateHandle : Boolean ); virtual; overload;
        constructor Create ( CreateHandle : Boolean ; X1 , Y1 , X2 , Y2 : Integer ; Const RegionType : QRegionRegionType = QRegionRectangle ); virtual; overload;
        constructor Create ( CreateHandle : Boolean ; Poly : QPolygonH ; Const Fill : QtFillRule = QtWindingFill ); virtual; overload;
        destructor Destroy; override;
        function containsPoint ( X , Y : Integer ) : Boolean
        function containsRect ( R : TRect ) : Boolean
        function intersects ( R : TRect ) : Boolean; overload;
        function intersects ( Rgn : QRegionH ) : Boolean; overload;
        function GetRegionType : integer
        function getBoundingRect : TRect
        function numRects : Integer
        procedure translate ( dx , dy : Integer )
        property IsPolyRegion : Boolean read GetIsPolyRegion
        property Polygon : QPolygonH read FPolygon

    // NOTE: PQtDCData was a pointer to a structure with QPainter information
    //       about current state, currently this functionality is implemented
    //       using native functions qpainter_save and qpainter_restore. If in
    //       future it needs to save/restore aditional information, PQtDCData
    //       should point to a structure holding the additional information.
    //       see SaveDC and RestoreDC for more information.
    //       for example: what about textcolor, it's currently not saved....

    {
  TQtDCData = record
  end;
  PQtDCData = ^TQtDCData;
  }
    PQtDCData = pointer

    { TQtDeviceContext }

    TQtDeviceContext = class ( TObject ):
        private
        FPenTextInternal : boolean
        FSupportRasterOps : TRop2OrCompositionSupport
        FSupportComposition : TRop2OrCompositionSupport
        FRopMode : Integer
        FPenPos : TQtPoint
        FOwnPainter : Boolean
        FUserDC : boolean
        FDeleteWidget : boolean
        {eg FScreenContext or FDefaultContext must delete it's QWidget since it does not have parent}
        SelFont : TQtFont
        SelBrush : TQtBrush
        SelPen : TQtPen
        FMetrics : TQtFontMetrics
        FOpacity : Byte
        procedure SetOpacity ( AValue : Byte )
        function GetMetrics : TQtFontMetrics
        function GetRop : Integer
        function DeviceSupportsComposition : Boolean
        function DeviceSupportsRasterOps : Boolean
        function R2ToQtRasterOp ( AValue : Integer ) : QPainterCompositionMode
        procedure SetRop ( const AValue : Integer )
        public
        { public fields }
        Widget : QPainterH
        Parent : QWidgetH
        ParentPixmap : QPixmapH
        vBrush : TQtBrush
        vFont : TQtFont
        vImage : TQtImage
        vPen : TQtPen
        vRegion : TQtRegion
        vBackgroundBrush : TQtBrush
        vClipRect : PRect
        // is the cliprect paint event give to us
        vClipRectDirty : boolean
        // false=paint cliprect is still valid
        vTextColor : TColorRef
        vMapMode : Integer
        public
        { Our own functions }
        constructor Create ( AWidget : QWidgetH ; const APaintEvent : Boolean = False ); virtual;
        constructor CreatePrinterContext ( ADevice : QPrinterH ); virtual;
        constructor CreateFromPainter ( APainter : QPainterH )
        destructor Destroy; override;
        procedure CreateObjects
        procedure DestroyObjects
        function CreateDCData : PQtDCDATA
        function RestoreDCData ( var {%H-} DCData : PQtDCData ) : boolean
        procedure DebugClipRect ( const msg : string )
        procedure setImage ( AImage : TQtImage )
        procedure CorrectCoordinates ( var ARect : TRect )
        function GetLineLastPixelPos ( PrevPos , NewPos : TPoint ) : TPoint
        procedure SetTextPen
        public
        { Qt functions }

        procedure qDrawPlainRect ( x , y , w , h : integer ; AColor : PQColor = nil ; lineWidth : Integer = 1 ; FillBrush : QBrushH = nil )
        procedure qDrawShadeRect ( x , y , w , h : integer ; Palette : QPaletteH = nil ; Sunken : Boolean = False ; lineWidth : Integer = 1 ; midLineWidth : Integer = 0 ; FillBrush : QBrushH = nil )
        procedure qDrawWinPanel ( x , y , w , h : integer ; ATransparent : boolean ; Palette : QPaletteH = nil ; Sunken : Boolean = False ; lineWidth : Integer = 1 ; FillBrush : QBrushH = nil )

        procedure drawPoint ( x1 : Integer ; y1 : Integer )
        procedure drawRect ( x1 : Integer ; y1 : Integer ; w : Integer ; h : Integer )
        procedure drawRectF ( x1 : double ; y1 : double ; w : double ; h : double )
        procedure drawRoundRect ( x , y , w , h , rx , ry : Integer )
        procedure drawText ( x : Integer ; y : Integer ; s : PWideString ); overload;
        procedure drawText ( x , y , w , h , flags : Integer ; s : PWideString ); overload;
        procedure drawText ( x : Integer ; y : Integer ; s : QStringH ); overload;
        procedure drawText ( x , y , w , h , flags : Integer ; s : QStringH ); overload;
        procedure drawLine ( x1 : Integer ; y1 : Integer ; x2 : Integer ; y2 : Integer )
        procedure drawLineF ( x1 : double ; y1 : double ; x2 : double ; y2 : double )
        procedure drawEllipse ( x : Integer ; y : Integer ; w : Integer ; h : Integer )
        procedure drawPixmap ( p : PQtPoint ; pm : QPixmapH ; sr : PRect )
        procedure drawPolyLine ( P : PPoint ; NumPts : Integer )
        procedure drawPolygon ( P : PPoint ; NumPts : Integer ; FillRule : QtFillRule = QtOddEvenFill )
        procedure eraseRect ( ARect : PRect )
        procedure fillRect ( ARect : PRect ; ABrush : QBrushH ); overload;
        procedure fillRect ( x , y , w , h : Integer ; ABrush : QBrushH ); overload;
        procedure fillRect ( x , y , w , h : Integer ); overload;
        function getBKMode : Integer
        procedure getBrushOrigin ( retval : PPoint )
        function getClipping : Boolean
        function getCompositionMode : QPainterCompositionMode
        procedure setCompositionMode ( mode : QPainterCompositionMode )
        procedure getPenPos ( retval : PPoint )
        function getWorldTransform : QTransformH
        procedure setBrushOrigin ( x , y : Integer )
        procedure setPenPos ( x , y : Integer )

        function font : TQtFont
        procedure setFont ( AFont : TQtFont )
        function brush : TQtBrush
        procedure setBrush ( ABrush : TQtBrush )
        function BackgroundBrush : TQtBrush
        function GetBkColor : TColorRef
        function pen : TQtPen
        function setPen ( APen : TQtPen ) : TQtPen
        function SetBkColor ( Color : TColorRef ) : TColorRef
        function SetBkMode ( BkMode : Integer ) : Integer
        function getDepth : integer
        function getDeviceSize : TPoint
        function getRegionType ( ARegion : QRegionH ) : integer
        function getClipRegion : TQtRegion
        function preferFloatingPointDrawingFunctions : boolean
        {when screen is scaled we use drawLineF, drawRectF etc.}
        procedure setClipping ( const AValue : Boolean )
        procedure setClipRect ( const ARect : TRect )
        procedure setClipRegion ( ARegion : QRegionH ; AOperation : QtClipOperation = QtReplaceClip )
        procedure setRegion ( ARegion : TQtRegion )
        procedure drawImage ( targetRect : PRect ; image : QImageH ; sourceRect : PRect ; mask : QImageH ; maskRect : PRect ; flags : QtImageConversionFlags = QtAutoColor )
        procedure ApplyDstInvert ( const ARect : TRect )
        function PaintEngine : QPaintEngineH
        procedure rotate ( a : Double )
        procedure setRenderHint ( AHint : QPainterRenderHint ; AValue : Boolean )
        procedure save
        procedure restore
        procedure translate ( dx : Double ; dy : Double )
        property Metrics : TQtFontMetrics read GetMetrics
        property Opacity : Byte read FOpacity write SetOpacity
        property Rop2 : Integer read GetRop write SetRop
        property UserDC : boolean read FUserDC write FUserDC
        {if context is created from GetDC() and it's not default DC.}
        property PenTextInternal : boolean read FPenTextInternal write FPenTextInternal
        {optimization for ExtTextOut}

    { TQtPixmap }

    TQtPixmap = class ( TObject ):
        protected
        FHandle : QPixmapH
        public
        constructor Create ( p1 : PSize ); virtual;
        destructor Destroy; override;
        public
        property Handle : QPixmapH read FHandle

        function getHeight : Integer
        function getWidth : Integer
        procedure toImage ( retval : QImageH )
        class procedure fromImage ( retval : QPixmapH ; image : QImageH ; flags : QtImageConversionFlags = QtAutoColor )

    { TQtIcon }

    TQtIcon = class ( TObject ):
        protected
        FHandle : QIconH
        public
        constructor Create
        destructor Destroy; override;
        procedure addPixmap ( pixmap : QPixmapH ; mode : QIconMode = QIconNormal ; state : QIconState = QIconOff )
        property Handle : QIconH read FHandle

    { TQtCursor }

    TQtCursor = class ( TObject ):
        protected
        FHandle : QCursorH
        public
        constructor Create
        constructor Create ( pixmap : QPixmapH ; hotX : Integer = - 1 ; hotY : Integer = - 1 )
        constructor Create ( shape : QtCursorShape )
        destructor Destroy; override;
        property Handle : QCursorH read FHandle

    { TQtButtonGroup }

    TQtButtonGroup = class ( TObject ):
        private
        public
        Handle : QButtonGroupH
        constructor Create ( AParent : QObjectH ); virtual;
        destructor Destroy; override;
        public
        procedure AddButton ( AButton : QAbstractButtonH ); overload;
        procedure AddButton ( AButton : QAbstractButtonH ; Id : Integer ); overload;
        function ButtonFromId ( id : Integer ) : QAbstractButtonH
        procedure RemoveButton ( AButton : QAbstractButtonH )
        function GetExclusive : Boolean
        procedure SetExclusive ( AExclusive : Boolean )
        procedure SignalButtonClicked ( AButton : QAbstractButtonH ); cdecl;

    { TQtClipboard }

    TQtClipboard = class ( TQtObject ):
        private
        FLockClip : Boolean
        FClipDataChangedHook : QClipboard_hookH
        {$IFDEF HASX11}
        // timer for keyboard X11 selection
        FClipSelectionChangedHook : QClipboard_hookH ; FSelTimer : TQtTimer ; FSelFmtCount : Integer ; FLockX11Selection : Integer
        class var
        FX11Delay : boolean
        {small delay to stop freezing clipboard under x11 in some circumstances. eg gtk2/gtk3 platform theme dialogs.}
        {$ENDIF}
        FClipChanged : Boolean
        FClipBoardFormats : TStringList
        FOnClipBoardRequest : Array [ TClipBoardType ] of TClipboardRequestEvent
        function IsClipboardChanged : Boolean
        public
        constructor Create; override;
        destructor Destroy; override;
        procedure AttachEvents; override;
        procedure DetachEvents; override;
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;
        function Clipboard : QClipboardH; inline;
        function getMimeData ( AMode : QClipboardMode ) : QMimeDataH
        procedure setMimeData ( AMimeData : QMimeDataH ; AMode : QClipboardMode )
        procedure Clear ( AMode : QClipboardMode )

        function FormatToMimeType ( AFormat : TClipboardFormat ) : String
        function RegisterFormat ( AMimeType : String ) : TClipboardFormat
        function GetData ( ClipboardType : TClipboardType ; FormatID : TClipboardFormat ; Stream : TStream ) : boolean
        function GetFormats ( ClipboardType : TClipboardType ; var Count : integer ; var List : PClipboardFormat ) : boolean
        function GetOwnerShip ( ClipboardType : TClipboardType ; OnRequestProc : TClipboardRequestEvent ; FormatCount : integer ; Formats : PClipboardFormat ) : boolean

        procedure signalDataChanged; cdecl;
        {$IFDEF HASX11}
        procedure BeginX11SelectionLock
        procedure EndX11SelectionLock
        function InX11SelectionLock : Boolean
        procedure signalSelectionChanged; cdecl;
        class procedure X11DelayTimeOut; cdecl;
        procedure selectionTimer
        {$ENDIF}

    { TQtPrinter }

    TQtPrinter = class ( TObject ):
        protected
        FHandle : QPrinterH
        FPrinterContext : TQtDeviceContext
        private
        FPrinterActive : Boolean
        FPrintQuality : QPrinterPrinterMode
        function GetDuplexMode : QPrinterDuplexMode
        function GetHandle : QPrinterH
        function getPrinterContext : TQtDeviceContext
        function getCollateCopies : Boolean
        function getColorMode : QPrinterColorMode
        function getCreator : WideString
        function getDevType : Integer
        function getDocName : WideString
        function getDoubleSidedPrinting : Boolean
        function getFontEmbedding : Boolean
        function getFullPage : Boolean
        function getOutputFormat : QPrinterOutputFormat
        function getPaperSource : QPrinterPaperSource
        function getPrintProgram : WideString
        function getPrintRange : QPrinterPrintRange
        procedure setCollateCopies ( const AValue : Boolean )
        procedure setColorMode ( const AValue : QPrinterColorMode )
        procedure setCreator ( const AValue : WideString )
        procedure setDocName ( const AValue : WideString )
        procedure setDoubleSidedPrinting ( const AValue : Boolean )
        procedure SetDuplexMode ( AValue : QPrinterDuplexMode )
        procedure setFontEmbedding ( const AValue : Boolean )
        procedure setFullPage ( const AValue : Boolean )
        procedure setOutputFormat ( const AValue : QPrinterOutputFormat )
        procedure setPaperSource ( const AValue : QPrinterPaperSource )
        procedure setPrinterName ( const AValue : WideString )
        function getPrinterName : WideString
        procedure setOutputFileName ( const AValue : WideString )
        function getOutputFileName : WideString
        procedure setOrientation ( const AValue : QPrinterOrientation )
        function getOrientation : QPrinterOrientation
        procedure setPageSize ( const AValue : QPageSizeId )
        function getPageSize : QPageSizeId
        procedure setPageOrder ( const AValue : QPrinterPageOrder )
        function getPageOrder : QPrinterPageOrder
        procedure setPrintProgram ( const AValue : WideString )
        procedure setPrintRange ( const AValue : QPrinterPrintRange )
        procedure setResolution ( const AValue : Integer )
        function getResolution : Integer
        function getNumCopies : Integer
        procedure setNumCopies ( const AValue : Integer )
        function getPrinterState : QPrinterPrinterState
        public
        constructor Create; virtual; overload;
        constructor Create ( AMode : QPrinterPrinterMode ); virtual; overload;
        destructor Destroy; override;
        function DefaultPrinter : WideString
        function GetAvailablePrinters ( Lst : TStrings ) : Boolean

        procedure beginDoc
        procedure endDoc

        function NewPage : Boolean
        function Abort : Boolean
        procedure setFromPageToPage ( Const AFromPage , AToPage : Integer )
        function fromPage : Integer
        function toPage : Integer
        function PaintEngine : QPaintEngineH
        function PageRect : TRect; overload;
        function PaperRect : TRect; overload;
        function PageRect ( AUnits : QPrinterUnit ) : TRect; overload;
        function PaperRect ( AUnits : QPrinterUnit ) : TRect; overload;
        function PrintEngine : QPrintEngineH
        function GetPaperSize ( AUnits : QPrinterUnit ) : TSize
        procedure SetPaperSize ( ASize : TSize ; AUnits : QPrinterUnit )
        function SupportedResolutions : TPtrIntArray

        property Collate : Boolean read getCollateCopies write setCollateCopies
        property ColorMode : QPrinterColorMode read getColorMode write setColorMode
        property Creator : WideString read getCreator write setCreator
        property DeviceType : Integer read getDevType
        property DocName : WideString read getDocName write setDocName
        property DoubleSidedPrinting : Boolean read getDoubleSidedPrinting write setDoubleSidedPrinting
        property Duplex : QPrinterDuplexMode read GetDuplexMode write SetDuplexMode
        property FontEmbedding : Boolean read getFontEmbedding write setFontEmbedding
        property FullPage : Boolean read getFullPage write setFullPage
        property Handle : QPrinterH read GetHandle
        property NumCopies : Integer read getNumCopies write setNumCopies
        property Orientation : QPrinterOrientation read getOrientation write setOrientation
        property OutputFormat : QPrinterOutputFormat read getOutputFormat write setOutputFormat
        property OutputFileName : WideString read getOutputFileName write setOutputFileName
        property PageOrder : QPrinterPageOrder read getPageOrder write setPageOrder
        property PageSize : QPageSizeId read getPageSize write setPageSize
        property PaperSource : QPrinterPaperSource read getPaperSource write setPaperSource
        property PrinterContext : TQtDeviceContext read getPrinterContext
        property PrinterName : WideString read getPrinterName write setPrinterName
        property PrinterActive : Boolean read FPrinterActive
        property PrintRange : QPrinterPrintRange read getPrintRange write setPrintRange
        property PrinterState : QPrinterPrinterState read getPrinterState
        property PrintProgram : WideString read getPrintProgram write setPrintProgram
        property PrintQuality : QPrinterPrinterMode read FPrintQuality
        property Resolution : Integer read getResolution write setResolution

    { TQtTimer }

    TQtTimer = class ( TQtObject ):
        private
        FTimerHook : QTimer_hookH
        FCallbackFunc : TWSTimerProc
        FId : Integer
        FAppObject : QObjectH
        function getTimerEnabled : Boolean
        procedure setTimerEnabled ( const AValue : Boolean )
        public
        constructor CreateTimer ( Interval : integer ; const TimerFunc : TWSTimerProc ; App : QObjectH ); virtual;
        destructor Destroy; override;
        procedure AttachEvents; override;
        procedure DetachEvents; override;
        procedure signalTimeout; cdecl;
        property TimerEnabled : Boolean read getTimerEnabled write setTimerEnabled
        property TimerID : Integer read FId
        public
        function EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl; override;

    { TQtStringList }

    TQtStringList = class ( TStrings ):
        private
        FHandle : QStringListH
        FOwnHandle : Boolean
        protected
        function Get ( Index : Integer ) : string; override;
        function GetCount : Integer; override;
        public
        constructor Create
        constructor Create ( Source : QStringListH )
        destructor Destroy; override;
        procedure Clear; override;
        procedure Delete ( Index : Integer ); override;
        procedure Insert ( Index : Integer ; const S : string ); override;
        property Handle : QStringListH read FHandle

    { TQtWidgetPalette }

    TQtWidgetPalette = class ( TObject ):
        private
        procedure initializeSysColors
        function ColorChangeNeeded ( const AColor : TQColor ; const ATextRole : Boolean ) : Boolean
        protected
        FForceColor : Boolean
        FInReload : Boolean
        FWidget : QWidgetH
        FWidgetRole : QPaletteColorRole
        FTextRole : QPaletteColorRole
        FDefaultColor : TQColor
        FCurrentColor : TQColor
        FDefaultTextColor : TQColor
        FCurrentTextColor : TQColor
        FDisabledColor : TQColor
        FDisabledTextColor : TQColor
        FHandle : QPaletteH
        public
        constructor Create ( AWidgetColorRole : QPaletteColorRole ; AWidgetTextColorRole : QPaletteColorRole ; AWidget : QWidgetH )
        destructor Destroy; override;
        procedure ReloadPaletteBegin
        // used in QEventPaletteChange !
        procedure ReloadPaletteEnd
        // used in QEventPaletteChange !
        procedure setColor ( const AColor : PQColor )
        procedure setTextColor ( const AColor : PQColor )
        property Handle : QPaletteH read FHandle
        property CurrentColor : TQColor read FCurrentColor
        property CurrentTextColor : TQColor read FCurrentTextColor
        property DefaultColor : TQColor read FDefaultColor
        property DefaultTextColor : TQColor read FDefaultTextColor
        property DisabledColor : TQColor read FDisabledColor
        property DisabledTextColor : TQColor read FDisabledTextColor
        property InReload : Boolean read FInReload
        property ForceColor : Boolean read FForceColor write FForceColor

    {TQtObjectDump}

    // helper class to dump complete children tree
    TQtObjectDump = class ( TObject ):
        private
        FRoot : QObjectH
        FObjList : TFPList
        FList : TStrings
        procedure Iterator ( ARoot : QObjectH )
        procedure AddToList ( AnObject : QObjectH )
        public
        constructor Create ( AnObject : QObjectH )
        destructor Destroy; override;
        procedure DumpObject
        function findWidgetByName ( const AName : WideString ) : QWidgetH
        function IsWidget ( AnObject : QObjectH ) : Boolean
        function GetObjectName ( AnObject : QObjectH ) : WideString
        function InheritsQtClass ( AnObject : QObjectH ; AQtClass : AnsiString ) : Boolean
        property List : TStrings read FList
        property ObjList : TFPList read FObjList

    { TQtGDIObjects }

    TQtGDIObjects = class ( TObject ):
        private
        {$IFDEF DebugQTGDIObjects}
        FMaxCount : Int64 ; FInvalidCount : Int64
        {$ENDIF}
        FCount : PtrInt
        FSavedHandlesList : TMap
        public
        constructor Create
        destructor Destroy; override;
        procedure AddGDIObject ( AObject : TObject )
        procedure RemoveGDIObject ( AObject : TObject )
        function IsValidGDIObject ( AGDIObject : PtrUInt ) : Boolean
        property Count : PtrInt read FCount

const
    LCLQt_Destroy = QEventType ( Ord ( QEventUser ) + $1000 )

procedure TQColorToColorRef ( const AColor : TQColor ; out AColorRef : TColorRef )
procedure ColorRefToTQColor ( const AColorRef : TColorRef ; var AColor : TQColor )
function EqualTQColor ( const Color1 , Color2 : TQColor ) : Boolean
procedure DebugRegion ( const msg : string ; Rgn : QRegionH )

function CheckGDIObject ( const AGDIObject : HGDIOBJ ; const AMethodName : String ; AParamName : String = '' ) : Boolean
function CheckBitmap ( const ABitmap : HBITMAP ; const AMethodName : String ; AParamName : String = '' ) : Boolean

function QtDefaultPrinter : TQtPrinter
function Clipboard : TQtClipboard
function QtDefaultContext : TQtDeviceContext
function QtScreenContext : TQtDeviceContext

procedure AssignQtFont ( FromFont : QFontH ; ToFont : QFontH )
function IsFontEqual ( AFont1 , AFont2 : TQtFont ) : Boolean

function LazCpIsRegionalIndicator ( cp : Integer ) : Boolean

var
    QtGDIObjects : TQtGDIObjects = nil

implementation

uses Controls , LazUtilities , qtproc , math

const
    {ctPrimarySelection  }
    {ctSecondarySelection}
    {ctClipboard         }
    ClipbBoardTypeToQtClipboard : array [ TClipboardType ] of QClipboardMode = ( QClipboardSelection , QClipboardSelection , QClipboardClipboard )

const
    Rop2CompSupported : Array [ Boolean ] of TRop2OrCompositionSupport = ( rocNotSupported , rocSupported )

const
    SQTWSPrefix = 'TQTWidgetSet.'

    {$IFDEF HASX11}
    // defined here to reduce includes (qtint)
    LCLQt_ClipboardPrimarySelection = QEventType ( Ord ( QEventUser ) + $1004 )
    {$ENDIF}

var
    FClipboard : TQtClipboard = nil
    FDefaultContext : TQtDeviceContext = nil
    FScreenContext : TQtDeviceContext = nil
    FPrinter : TQtPrinter = nil

    {------------------------------------------------------------------------------
  Name:    CheckGDIObject
  Params:  GDIObject   - Handle to a GDI Object (TQTFont, ...)
           AMethodName - Method name
           AParamName  - Param name
  Returns: If the GDIObject is valid

  Remark: All handles for GDI objects must be pascal objects so we can
 distinguish between them
 ------------------------------------------------------------------------------}
function CheckGDIObject ( const AGDIObject : HGDIOBJ ; const AMethodName : String ; AParamName : String ) : Boolean:
    {$note CheckGDIObject TODO: make TQTImage a TQtResource}
    Result := ( TObject ( AGDIObject ) is TQtResource ) or ( TObject ( AGDIObject ) is TQtImage )
    if Result then:
        Exit

    if Pos ( '.' , AMethodName ) = 0 then:
        DebugLn ( SQTWSPrefix + AMethodName + ' Error - invalid GDIObject ' + AParamName + ' = ' + DbgS ( AGDIObject ) + '!' )
    else:
        DebugLn ( AMethodName + ' Error - invalid GDIObject ' + AParamName + ' = ' + DbgS ( AGDIObject ) + '!' )

{------------------------------------------------------------------------------
  Name:    CheckBitmap
  Params:  Bitmap      - Handle to a bitmap (TQTBitmap)
           AMethodName - Method name
           AParamName  - Param name
  Returns: If the bitmap is valid
 ------------------------------------------------------------------------------}
function CheckBitmap ( const ABitmap : HBITMAP ; const AMethodName : String ; AParamName : String ) : Boolean:
    Result := TObject ( ABitmap ) is TQTImage
    if Result then:
        Exit

    if Pos ( '.' , AMethodName ) = 0 then:
        DebugLn ( SQTWSPrefix + AMethodName + ' Error - invalid bitmap ' + AParamName + ' = ' + DbgS ( ABitmap ) + '!' )
    else:
        DebugLn ( AMethodName + ' Error - invalid bitmap ' + AParamName + ' = ' + DbgS ( ABitmap ) + '!' )

function QtDefaultContext : TQtDeviceContext:
    var
        AWidget : QWidgetH
        AName : WideString
    if FDefaultContext = nil then:
        (*
    AWidget := QWidget_Create(nil, QtDesktop);
    AName := 'lcl_qt6_application_default_context'; // debugging purposes only
    QWidget_setAttribute(AWidget, QtWA_DontShowOnScreen);
    QObject_setObjectName(AWidget, @AName);
    QWidget_setGeometry(AWidget, 0, 0, 32, 32); *)
        FDefaultContext := TQtDeviceContext . Create ( nil , False )
        // FDefaultContext.FDeleteWidget := True;
    Result := FDefaultContext

function QtScreenContext : TQtDeviceContext:
    var
        AWidget : QWidgetH
        AScreen : QScreenH
        R : TRect
        AName : WideString
    if FScreenContext = nil then:
        {$warning fixme Qt6 ScreenContext}
        {Qt6 workaround we don't have QApplication_desktop() anymore :( in Qt6}
        AScreen := QGuiApplication_primaryScreen ( )
        QScreen_geometry ( AScreen , @ R )
        AWidget := QWidget_Create ( nil , QtDesktop )
        AName := 'lcl_qt6_application_desktop'
        // debugging purposes only
        QWidget_setAttribute ( AWidget , QtWA_DontShowOnScreen )
        QObject_setObjectName ( AWidget , @ AName )
        QWidget_setGeometry ( AWidget , @ R )
        FScreenContext := TQtDeviceContext . Create ( AWidget , False )
        FScreenContext . FDeleteWidget := True
        // aWidget is deleted later
    Result := FScreenContext

procedure AssignQtFont ( FromFont : QFontH ; ToFont : QFontH ):
    var
        FntFam : WideString
    QFont_family ( FromFont , @ FntFam )
    QFont_setFamily ( ToFont , @ FntFam )
    if QFont_pixelSize ( FromFont ) > 0 then:
        QFont_setPixelSize ( ToFont , QFont_pixelSize ( FromFont ) )
    else:
        QFont_setPointSize ( ToFont , QFont_pointSize ( FromFont ) )
    QFont_setWeight ( ToFont , QFont_weight ( FromFont ) )
    QFont_setBold ( ToFont , QFont_bold ( FromFont ) )
    QFont_setItalic ( ToFont , QFont_italic ( FromFont ) )
    QFont_setUnderline ( ToFont , QFont_underline ( FromFont ) )
    QFont_setStrikeOut ( ToFont , QFont_strikeOut ( FromFont ) )
    QFont_setStyle ( ToFont , QFont_style ( FromFont ) )
    QFont_setStyleStrategy ( ToFont , QFont_styleStrategy ( FromFont ) )

function IsFontEqual ( AFont1 , AFont2 : TQtFont ) : Boolean:
    var
        AInfo1 , AInfo2 : TQtFontInfo
    Result := False
    if ( AFont1 = nil ) or ( AFont2 = nil ) then:
        exit
    if ( AFont1 . FHandle = nil ) or ( AFont2 . FHandle = nil ) then:
        exit
    AInfo1 := AFont1 . FontInfo
    AInfo2 := AFont2 . FontInfo
    if ( AInfo1 = nil ) or ( AInfo2 = nil ) then:
        exit
    Result := ( AInfo1 . Family = AInfo2 . Family ) and ( AInfo1 . Bold = AInfo2 . Bold ) and ( AInfo1 . Italic = AInfo2 . Italic ) and ( AInfo1 . FixedPitch = AInfo2 . FixedPitch ) and ( AInfo1 . Underline = AInfo2 . Underline ) and ( AInfo1 . Overline = AInfo2 . OverLine ) and ( AInfo1 . PixelSize = AInfo2 . PixelSize ) and ( AInfo1 . PointSize = AInfo2 . PointSize ) and ( AInfo1 . StrikeOut = AInfo2 . StrikeOut ) and ( AInfo1 . Weight = AInfo2 . Weight ) and ( AInfo1 . RawMode = AInfo2 . RawMode ) and ( AInfo1 . Style = AInfo2 . Style ) and ( AInfo1 . StyleHint = AInfo2 . StyleHint )

{ TQtFontInfo }

function TQtFontInfo . GetBold : Boolean:
    Result := QFontInfo_bold ( FHandle )

function TQtFontInfo . GetExactMatch : Boolean:
    Result := QFontInfo_exactMatch ( FHandle )

function TQtFontInfo . GetFamily : WideString:
    QFontInfo_family ( FHandle , @ Result )

function TQtFontInfo . GetFixedPitch : Boolean:
    Result := QFontInfo_fixedPitch ( FHandle )

function TQtFontInfo . GetFontStyle : QFontStyle:
    Result := QFontInfo_style ( FHandle )

function TQtFontInfo . GetFontStyleHint : QFontStyleHint:
    Result := QFontInfo_styleHint ( FHandle )

function TQtFontInfo . GetItalic : Boolean:
    Result := QFontInfo_italic ( FHandle )

function TQtFontInfo . GetOverLine : Boolean:
    Result := QFontInfo_overline ( FHandle )

function TQtFontInfo . GetPixelSize : Integer:
    Result := QFontInfo_pixelSize ( FHandle )

function TQtFontInfo . GetPointSize : Integer:
    Result := QFontInfo_pointSize ( FHandle )

function TQtFontInfo . GetRawMode : Boolean:
    Result := False
    //QFontInfo_rawMode(FHandle);

function TQtFontInfo . GetStrikeOut : Boolean:
    Result := QFontInfo_strikeOut ( FHandle )

function TQtFontInfo . GetUnderline : Boolean:
    Result := QFontInfo_underline ( FHandle )

function TQtFontInfo . GetWeight : Integer:
    Result := QFontInfo_weight ( FHandle )

constructor TQtFontInfo . Create ( AFont : QFontH ):
    FHandle := QFontInfo_create ( AFont )

destructor TQtFontInfo . Destroy:
    QFontInfo_destroy ( FHandle )
    inherited Destroy

{ TQtObject }

constructor TQtObject . Create:
    FDeleteLater := False
    FEventHook := nil
    FUpdateCount := 0
    FInEventCount := 0
    FReleaseInEvent := False

destructor TQtObject . Destroy:
    if TheObject <> nil then:
        DetachEvents
        if FDeleteLater then:
            QObject_deleteLater ( TheObject )
        else:
            QObject_destroy ( TheObject )
        TheObject := nil
    inherited Destroy

procedure TQtObject . Release:
    if InEvent then:
        FDeleteLater := True
        FReleaseInEvent := True
    else:
        Free

procedure TQtObject . AttachEvents:
    FEventHook := QObject_hook_create ( TheObject )
    QObject_hook_hook_events ( FEventHook , @ EventFilter )
    FDestroyedHook := QObject_hook_create ( TheObject )
    QObject_hook_hook_destroyed ( FDestroyedHook , @ Destroyed )

procedure TQtObject . DetachEvents:
    if FEventHook <> nil then:
        QObject_hook_destroy ( FEventHook )
        FEventHook := nil
    if FDestroyedHook <> nil then:
        QObject_hook_destroy ( FDestroyedHook )
        FDestroyedHook := nil

procedure TQtObject . Destroyed; cdecl:

procedure TQtObject . BeginEventProcessing:
    inc ( FInEventCount )

procedure TQtObject . EndEventProcessing:
    if FInEventCount > 0 then:
        dec ( FInEventCount )
    if ( FInEventCount = 0 ) and FReleaseInEvent then:
        Free

function TQtObject . InEvent : Boolean:
    Result := FInEventCount > 0

procedure TQtObject . BeginUpdate:
    inc ( FUpdateCount )

procedure TQtObject . EndUpdate:
    if FUpdateCount > 0 then:
        dec ( FUpdateCount )

function TQtObject . InUpdate : Boolean:
    Result := FUpdateCount > 0

{ TQtAction }

{------------------------------------------------------------------------------
  Method: TQtAction.Create

  Constructor for the class.
 ------------------------------------------------------------------------------}
constructor TQtAction . Create ( const AHandle : QActionH ):
    FHandle := AHandle
    FIcon := nil

{------------------------------------------------------------------------------
  Method: TQtAction.Destroy

  Destructor for the class.
 ------------------------------------------------------------------------------}
destructor TQtAction . Destroy:
    if FIcon <> nil then:
        QIcon_destroy ( FIcon )

    if FHandle <> nil then:
        QAction_destroy ( FHandle )

    inherited Destroy

{------------------------------------------------------------------------------
  Method: TQtAction.SlotTriggered

  Callback for menu item click
 ------------------------------------------------------------------------------}
procedure TQtAction . SlotTriggered ( checked : Boolean ); cdecl:
    if Assigned ( MenuItem ) and Assigned ( MenuItem . OnClick ) then:
        MenuItem . OnClick ( Self . MenuItem )

{------------------------------------------------------------------------------
  Method: TQtAction.setChecked

  Checks or unchecks a menu entry
  
  To mimic the behavior LCL should have we added code to handle
 setCheckable automatically
 ------------------------------------------------------------------------------}
procedure TQtAction . setChecked ( p1 : Boolean ):
    if p1 then:
        setCheckable ( True )
    else:
        setCheckable ( False )

    QAction_setChecked ( FHandle , p1 )

{------------------------------------------------------------------------------
  Method: TQtAction.setCheckable

  Set's if a menu can be checked. Is false by default
 ------------------------------------------------------------------------------}
procedure TQtAction . setCheckable ( p1 : Boolean ):
    QAction_setCheckable ( FHandle , p1 )

{------------------------------------------------------------------------------
  Method: TQtAction.setEnabled
 ------------------------------------------------------------------------------}
procedure TQtAction . setEnabled ( p1 : Boolean ):
    QAction_setEnabled ( FHandle , p1 )

procedure TQtAction . setIcon ( const AIcon : QIconH ):
    QAction_setIcon ( FHandle , AIcon )

procedure TQtAction . setImage ( const AImage : TQtImage ):
    if FIcon <> nil then:
        QIcon_destroy ( FIcon )
        FIcon := nil

    if AImage <> nil then:
        FIcon := AImage . AsIcon ( )
    else:
        FIcon := QIcon_create ( )

    setIcon ( FIcon )

{------------------------------------------------------------------------------
  Method: TQtAction.setVisible
 ------------------------------------------------------------------------------}
procedure TQtAction . setVisible ( p1 : Boolean ):
    QAction_setVisible ( FHandle , p1 )

{ TQtImage }

constructor TQtImage . Create:
    FHandle := QImage_create ( )
    FData := nil
    FDataOwner := False
    QtGDIObjects . AddGDIObject ( Self )

{------------------------------------------------------------------------------
  Method: TQtImage.Create

  Constructor for the class.
 ------------------------------------------------------------------------------}
constructor TQtImage . Create ( vHandle : QImageH ):
    FHandle := vHandle
    FData := nil
    FDataOwner := False
    QtGDIObjects . AddGDIObject ( Self )

{------------------------------------------------------------------------------
  Method: TQtImage.Create

  Constructor for the class.
 ------------------------------------------------------------------------------}
constructor TQtImage . Create ( AData : PByte ; width : Integer ; height : Integer ; format : QImageFormat ; const ADataOwner : Boolean = False ):
    FData := AData
    FDataOwner := ADataOwner

    if FData = nil then:
        FHandle := QImage_create ( width , height , format )
        QImage_fill ( FHandle , 0 )
    else:
        FHandle := QImage_create ( FData , width , height , format )
        if format = QImageFormat_Mono then:
            QImage_setColorCount ( FHandle , 2 )
            {$IFDEF DARWIN}
            //rgba
            QImage_SetColor ( FHandle , 0 , $000000FF )
            {$ELSE}
            //argb
            QImage_SetColor ( FHandle , 0 , $FF000000 )
            {$ENDIF}
            QImage_SetColor ( FHandle , 1 , $FFFFFFFF )
    QtGDIObjects . AddGDIObject ( Self )

constructor TQtImage . Create ( AData : PByte ; width : Integer ; height : Integer ; bytesPerLine : Integer ; format : QImageFormat ; const ADataOwner : Boolean ):
    FData := AData
    FDataOwner := ADataOwner

    if FData = nil then:
        FHandle := QImage_create ( width , height , format )
    else:
        FHandle := QImage_create ( FData , width , height , bytesPerLine , format )
        if format = QImageFormat_Mono then:
            QImage_setColorCount ( FHandle , 2 )
            {$IFDEF DARWIN}
            // rgba
            QImage_SetColor ( FHandle , 0 , $000000FF )
            {$ELSE}
            // argb
            QImage_SetColor ( FHandle , 0 , $FF000000 )
            {$ENDIF}
            QImage_SetColor ( FHandle , 1 , $FFFFFFFF )
    QtGDIObjects . AddGDIObject ( Self )

{------------------------------------------------------------------------------
  Method: TQtImage.Destroy
  Params:  None
  Returns: Nothing

  Destructor for the class.
 ------------------------------------------------------------------------------}
destructor TQtImage . Destroy:
    {$ifdef VerboseQt}
    WriteLn ( 'TQtImage.Destroy Handle:' , dbgs ( Handle ) )
    {$endif}

    QtGDIObjects . RemoveGDIObject ( Self )

    if FHandle <> nil then:
        QImage_destroy ( FHandle )
    if ( FDataOwner ) and ( FData <> nil ) then:
        FreeMem ( FData )

    inherited Destroy

function TQtImage . AsIcon ( AMode : QIconMode = QIconNormal ; AState : QIconState = QIconOff ) : QIconH:
    var
        APixmap : QPixmapH
    APixmap := AsPixmap
    Result := QIcon_create ( )
    if Result <> nil then:
        QIcon_addPixmap ( Result , APixmap , AMode , AState )
    QPixmap_destroy ( APixmap )

function TQtImage . AsPixmap ( flags : QtImageConversionFlags = QtAutoColor ) : QPixmapH:
    Result := QPixmap_create ( )
    QPixmap_fromImage ( Result , FHandle , flags )

function TQtImage . AsBitmap ( flags : QtImageConversionFlags = QtAutoColor ) : QBitmapH:
    Result := QBitmap_create ( )
    QBitmap_fromImage ( Result , FHandle , flags )

procedure TQtImage . CopyFrom ( AImage : QImageH ; x , y , w , h : integer ):
    QImage_copy ( AImage , FHandle , x , y , w , h )

{------------------------------------------------------------------------------
  Method: TQtImage.height
  Params:  None
  Returns: The height of the image
 ------------------------------------------------------------------------------}
function TQtImage . height : Integer:
    Result := QImage_height ( FHandle )

{------------------------------------------------------------------------------
  Method: TQtImage.width
  Params:  None
  Returns: The width of the image
 ------------------------------------------------------------------------------}
function TQtImage . width : Integer:
    Result := QImage_width ( FHandle )

function TQtImage . depth : Integer:
    Result := QImage_depth ( FHandle )

function TQtImage . dotsPerMeterX : Integer:
    Result := QImage_dotsPerMeterX ( FHandle )

function TQtImage . dotsPerMeterY : Integer:
    Result := QImage_dotsPerMeterY ( FHandle )

{------------------------------------------------------------------------------
  Method: TQtImage.bits
  Params:  None
  Returns: The internal array of bits of the image
 ------------------------------------------------------------------------------}
function TQtImage . bits : PByte:
    Result := QImage_constBits ( FHandle )

{------------------------------------------------------------------------------
  Method: TQtImage.numBytes
  Params:  None
  Returns: The number of bytes the image occupies in memory
 ------------------------------------------------------------------------------}
function TQtImage . numBytes : Integer:
    Result := QImage_numBytes ( FHandle )

function TQtImage . bytesPerLine : Integer:
    Result := QImage_bytesPerLine ( FHandle )

procedure TQtImage . invertPixels ( InvertMode : QImageInvertMode = QImageInvertRgb ):
    QImage_invertPixels ( FHandle , InvertMode )

function TQtImage . getFormat : QImageFormat:
    Result := QImage_format ( FHandle )

{ TQtFont }

function TQtFont . GetMetrics : TQtFontMetrics:
    if FMetrics = nil then:
        if FHandle = nil then:
            FMetrics := TQtFontMetrics . Create ( getDefaultFont )
        else:
            FMetrics := TQtFontMetrics . Create ( FHandle )
    Result := FMetrics

function TQtFont . GetFontInfo : TQtFontInfo:
    if not Assigned ( FFontInfo ) and Assigned ( FHandle ) then:
        FFontInfo := TQtFontInfo . Create ( FHandle )
    Result := FFontInfo

{------------------------------------------------------------------------------
  Function: TQtFont.GetDefaultFont
  Params:  None
  Returns: QFontH
  If our Widget is nil then we have to ask for default application font.
 ------------------------------------------------------------------------------}
function TQtFont . GetDefaultFont : QFontH:
    if FDefaultFont = nil then:
        FDefaultFont := QFont_create ( )
        QApplication_font ( FDefaultFont )
    Result := FDefaultFont

{------------------------------------------------------------------------------
  Function: TQtFont.Create
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
constructor TQtFont . Create ( CreateHandle : Boolean ):
    {$ifdef VerboseQt}
    WriteLn ( 'TQtFont.Create CreateHandle: ' , dbgs ( CreateHandle ) )
    {$endif}

    if CreateHandle then:
        FHandle := QFont_create
    else:
        FHandle := nil

    FShared := False
    FMetrics := nil
    FDefaultFont := nil
    FFontInfo := nil
    QtGDIObjects . AddGDIObject ( Self )

constructor TQtFont . Create ( AFromFont : QFontH ):
    {$ifdef VerboseQt}
    WriteLn ( 'TQtFont.Create AFromFont: ' , dbgs ( AFromFont ) )
    {$endif}

    FHandle := QFont_create ( AFromFont )
    FShared := False
    FMetrics := nil
    FDefaultFont := nil
    GetFontInfo
    QtGDIObjects . AddGDIObject ( Self )

{------------------------------------------------------------------------------
  Function: TQtFont.Destroy
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
destructor TQtFont . Destroy:
    {$ifdef VerboseQt}
    WriteLn ( 'TQtFont.Destroy' )
    {$endif}

    QtGDIObjects . RemoveGDIObject ( Self )

    if FMetrics <> nil then:
        FMetrics . Free

    if FFontInfo <> nil then:
        FFontInfo . Free

    if not FShared and ( FHandle <> nil ) then:
        QFont_destroy ( FHandle )

    if FDefaultFont <> nil then:
        QFont_destroy ( FDefaultFont )

    inherited Destroy

function TQtFont . getPointSize : Integer:
    if FHandle = nil then:
        Result := QFont_pointSize ( getDefaultFont )
    else:
        Result := QFont_pointSize ( FHandle )

procedure TQtFont . setPointSize ( p1 : Integer ):
    if p1 > 0 then:
        QFont_setPointSize ( FHandle , p1 )

function TQtFont . getPixelSize : Integer:
    if FHandle = nil then:
        Result := QFont_pixelSize ( getDefaultFont )
    else:
        Result := QFont_pixelSize ( FHandle )

procedure TQtFont . setPixelSize ( p1 : Integer ):
    if p1 > 0 then:
        QFont_setPixelSize ( FHandle , p1 )

function TQtFont . getWeight : QtFontWeight:
    if FHandle = nil then:
        Result := QFont_weight ( getDefaultFont )
    else:
        Result := QFont_weight ( FHandle )

function TQtFont . getItalic : Boolean:
    if FHandle = nil then:
        Result := QFont_italic ( getDefaultFont )
    else:
        Result := QFont_italic ( FHandle )

function TQtFont . getBold : Boolean:
    if FHandle = nil then:
        Result := QFont_bold ( getDefaultFont )
    else:
        Result := QFont_bold ( FHandle )

function TQtFont . getUnderline : Boolean:
    if FHandle = nil then:
        Result := QFont_underline ( getDefaultFont )
    else:
        Result := QFont_underline ( FHandle )

function TQtFont . getStrikeOut : Boolean:
    if FHandle = nil then:
        Result := QFont_strikeOut ( getDefaultFont )
    else:
        Result := QFont_strikeOut ( FHandle )

function TQtFont . getFamily : WideString:
    if FHandle = nil then:
        QFont_family ( getDefaultFont , @ Result )
    else:
        QFont_family ( FHandle , @ Result )

function TQtFont . getHintingPreference : QFontHintingPreference:
    Result := QFont_hintingPreference ( FHandle )

function TQtFont . getStyleStategy : QFontStyleStrategy:
    if FHandle = nil then:
        Result := QFont_styleStrategy ( getDefaultFont )
    else:
        Result := QFont_styleStrategy ( FHandle )

procedure TQtFont . setWeight ( p1 : QtFontWeight ):
    QFont_setWeight ( FHandle , p1 )

procedure TQtFont . setBold ( p1 : Boolean ):
    QFont_setBold ( FHandle , p1 )

procedure TQtFont . setItalic ( b : Boolean ):
    QFont_setItalic ( FHandle , b )

procedure TQtFont . setUnderline ( p1 : Boolean ):
    QFont_setUnderline ( FHandle , p1 )

procedure TQtFont . setStrikeOut ( p1 : Boolean ):
    QFont_setStrikeOut ( FHandle , p1 )

procedure TQtFont . setRawName ( p1 : string ):
    var
        Str : WideString
    // Str := GetUtf8String(p1);

    //QFont_setRawName(FHandle, @Str);

procedure TQtFont . setFamily ( p1 : string ):
    var
        Str : WideString
    Str := {%H-} p1

    QFont_setFamily ( FHandle , @ Str )

procedure TQtFont . setHintingPreference ( pref : QFontHintingPreference ):
    QFont_setHintingPreference ( FHandle , pref )

procedure TQtFont . setStyleStrategy ( s : QFontStyleStrategy ):
    QFont_setStyleStrategy ( FHandle , s )

procedure TQtFont . family ( retval : PWideString ):
    if FHandle = nil then:
        QFont_family ( getDefaultFont , retval )
    else:
        QFont_family ( FHandle , retval )

function TQtFont . fixedPitch : Boolean:
    if FHandle = nil then:
        Result := QFont_fixedPitch ( getDefaultFont )
    else:
        Result := QFont_fixedPitch ( FHandle )

{ TQtFontMetrics }

constructor TQtFontMetrics . Create ( Parent : QFontH ):
    FHandle := QFontMetrics_create ( Parent )

destructor TQtFontMetrics . Destroy:
    QFontMetrics_destroy ( FHandle )
    FHandle := nil

    inherited Destroy

function TQtFontMetrics . height : Integer:
    Result := QFontMetrics_height ( FHandle )

function TQtFontMetrics . ascent : Integer:
    Result := QFontMetrics_ascent ( FHandle )

function TQtFontMetrics . descent : Integer:
    Result := QFontMetrics_descent ( FHandle )

function TQtFontMetrics . leading : Integer:
    Result := QFontMetrics_leading ( FHandle )

function TQtFontMetrics . maxWidth : Integer:
    Result := QFontMetrics_maxWidth ( FHandle )

procedure TQtFontMetrics . boundingRect ( retval : PRect ; r : PRect ; flags : Integer ; text : PWideString ; tabstops : Integer = 0 ; tabarray : PInteger = nil ):
    QFontMetrics_boundingRect ( FHandle , retval , r , flags , text , tabstops , tabarray )

procedure TQtFontMetrics . boundingRect ( retval : PRect ; r : PRect ; flags : Integer ; text : QStringH ; tabstops : Integer = 0 ; tabarray : PInteger = nil ):
    QFontMetrics_boundingRect ( FHandle , retval , r , flags , text , tabstops , tabarray )

function TQtFontMetrics . charWidth ( str : WideString ; pos : Integer ) : Integer:
    {$warning fixme Qt6}
    Result := QFontMetrics_charWidth ( FHandle , @ str , pos )

function TQtFontMetrics . charWidth ( str : QStringH ; pos : Integer ) : Integer:
    {$warning fixme Qt6}
    Result := QFontMetrics_charWidth ( FHandle , str , pos )

function TQtFontMetrics . width ( str : PWideString ; len : integer ) : integer:
    Result := QFontMetrics_horizontalAdvance ( FHandle , str , len )

function TQtFontMetrics . width ( str : QStringH ; len : integer ) : integer:
    Result := QFontMetrics_horizontalAdvance ( FHandle , str , len )

function TQtFontMetrics . averageCharWidth : Integer:
    Result := QFontMetrics_averageCharWidth ( FHandle )

function TQtFontMetrics . elidedText ( const AText : WideString ; const AMode : QtTextElideMode ; const AWidth : Integer ; const AFlags : Integer = 0 ) : WideString:
    QFontMetrics_elidedText ( FHandle , @ Result , @ AText , AMode , AWidth , AFlags )

{ TQtBrush }

{------------------------------------------------------------------------------
  Function: TQtBrush.Create
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
constructor TQtBrush . Create ( CreateHandle : Boolean ):
    // Creates the widget
    {$ifdef VerboseQt}
    WriteLn ( 'TQtBrush.Create CreateHandle: ' , dbgs ( CreateHandle ) )
    {$endif}

    if CreateHandle then:
        FHandle := QBrush_create
    else:
        FHandle := nil

    FShared := False
    FSelected := False
    QtGDIObjects . AddGDIObject ( Self )

constructor TQtBrush . CreateWithRadialGradient ( ALogBrush : TLogRadialGradient ):
    var
        i : Integer
        lColor : TQColor
        lR , lG , lB , lA : Double
    FRadialGradient := QRadialGradient_create ( ALogBrush . radCenterX , ALogBrush . radCenterY , ALogBrush . radCenterY , ALogBrush . radFocalX , ALogBrush . radFocalY )
    for i := 0 to Length ( ALogBrush . radStops ) - 1 do:
        lR := ALogBrush . radStops [ i ] . radColorR / $FFFF
        lG := ALogBrush . radStops [ i ] . radColorG / $FFFF
        lB := ALogBrush . radStops [ i ] . radColorB / $FFFF
        lA := ALogBrush . radStops [ i ] . radColorA / $FFFF
        QColor_fromRgbF ( @ lColor , lR , lG , lB , lA )
        QGradient_setColorAt ( FRadialGradient , ALogBrush . radStops [ i ] . radPosition , @ lColor )

    FHandle := QBrush_create ( FRadialGradient )

{------------------------------------------------------------------------------
  Function: TQtBrush.Destroy
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
destructor TQtBrush . Destroy:
    {$ifdef VerboseQt}
    WriteLn ( 'TQtBrush.Destroy' )
    {$endif}

    QtGDIObjects . RemoveGDIObject ( Self )

    if not FShared and ( FHandle <> nil ) and not FSelected then:
        QBrush_destroy ( FHandle )

    inherited Destroy

function TQtBrush . getColor : PQColor:
    Result := QBrush_Color ( FHandle )

function TQtBrush . GetLBStyle ( out AStyle : LongWord ; out AHatch : PtrUInt ) : Boolean:
    Result := FHandle <> nil
    if not Result then:
        exit

    AStyle := BS_SOLID
    if Style in [ QtHorPattern , QtVerPattern , QtCrossPattern , QtBDiagPattern , QtFDiagPattern , QtDiagCrossPattern ] then:
        AStyle := BS_HATCHED
    else:
        AHatch := 0
    case Style of:
        QtNoBrush:
            AStyle := BS_NULL
        QtHorPattern:
            AHatch := HS_HORIZONTAL
        QtVerPattern:
            AHatch := HS_VERTICAL
        QtCrossPattern:
            AHatch := HS_CROSS
        QtBDiagPattern:
            AHatch := HS_BDIAGONAL
        QtFDiagPattern:
            AHatch := HS_FDIAGONAL
        QtDiagCrossPattern:
            AHatch := HS_DIAGCROSS
        QtTexturePattern:
            AStyle := BS_PATTERN

procedure TQtBrush . setColor ( AColor : PQColor ):
    QBrush_setColor ( FHandle , AColor )

function TQtBrush . getStyle : QtBrushStyle:
    Result := QBrush_style ( FHandle )

{------------------------------------------------------------------------------
  Function: TQtBrush.setStyle
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtBrush . setStyle ( style : QtBrushStyle ):
    QBrush_setStyle ( FHandle , style )

procedure TQtBrush . setTexture ( pixmap : QPixmapH ):
    QBrush_setTexture ( FHandle , pixmap )

procedure TQtBrush . setTextureImage ( image : QImageH ):
    var
        TempImage : QImageH
    // workaround thurther deletion of original image
    // When image is deleted its data will be deleted too
    // If image has been created with predefined data then it will be owner of it
    // => it will Free owned data => brush will be invalid
    // as workaround we are copying an original image so qt create new image with own data
    TempImage := QImage_create ( )
    QImage_copy ( image , TempImage , 0 , 0 , QImage_width ( image ) , QImage_height ( image ) )
    QBrush_setTextureImage ( FHandle , TempImage )
    QImage_destroy ( TempImage )

{ TQtPen }

{------------------------------------------------------------------------------
  Function: TQtPen.Create
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
constructor TQtPen . Create ( CreateHandle : Boolean ):
    {$ifdef VerboseQt}
    WriteLn ( 'TQtPen.Create CreateHandle: ' , dbgs ( CreateHandle ) )
    {$endif}

    if CreateHandle then:
        FHandle := QPen_create
    else:
        FHandle := nil
    FShared := False
    FIsExtPen := False
    QtGDIObjects . AddGDIObject ( Self )

{------------------------------------------------------------------------------
  Function: TQtPen.Destroy
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
destructor TQtPen . Destroy:
    {$ifdef VerboseQt}
    WriteLn ( 'TQtPen.Destroy' )
    {$endif}

    QtGDIObjects . RemoveGDIObject ( Self )

    if not FShared and ( FHandle <> nil ) then:
        QPen_destroy ( FHandle )

    inherited Destroy

function TQtPen . getCapStyle : QtPenCapStyle:
    Result := QPen_capStyle ( FHandle )

function TQtPen . getWidth : Integer:
    Result := QPen_width ( FHandle )

function TQtPen . getStyle : QtPenStyle:
    Result := QPen_style ( FHandle )

function TQtPen . getDashPattern : TQRealArray:
    QPen_dashPattern ( FHandle , @ Result )

{------------------------------------------------------------------------------
  Function: TQtPen.setBrush
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}

procedure TQtPen . setBrush ( brush : QBrushH ):
    QPen_setBrush ( FHandle , brush )

{------------------------------------------------------------------------------
  Function: TQtPen.setStyle
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtPen . setStyle ( AStyle : QtPenStyle ):
    QPen_setStyle ( FHandle , AStyle )

{------------------------------------------------------------------------------
  Function: TQtPen.setWidth
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtPen . setWidth ( p1 : Integer ):
    QPen_setWidth ( FHandle , p1 )

procedure TQtPen . setDashPattern ( APattern : PDWord ; ALength : DWord ):
    var
        QtPattern : TQRealArray
        i : integer
    SetLength ( QtPattern , ALength )
    for i := 0 to ALength - 1 do:
        QtPattern [ i ] := APattern [ i ]
    QPen_setDashPattern ( FHandle , @ QtPattern )

procedure TQtPen . setJoinStyle ( pcs : QtPenJoinStyle ):
    QPen_setJoinStyle ( FHandle , pcs )

function TQtPen . getColor : TQColor:
    QPen_color ( FHandle , @ Result )

function TQtPen . getCosmetic : Boolean:
    Result := QPen_isCosmetic ( FHandle )

function TQtPen . getJoinStyle : QtPenJoinStyle:
    Result := QPen_joinStyle ( FHandle )

procedure TQtPen . setCapStyle ( pcs : QtPenCapStyle ):
    QPen_setCapStyle ( FHandle , pcs )

{------------------------------------------------------------------------------
  Function: TQtPen.setColor
  Params:  p1: TQColor
  Returns: Nothing
  Setting pen color. 
 ------------------------------------------------------------------------------}
procedure TQtPen . setColor ( p1 : TQColor ):
    QPen_setColor ( FHandle , @ p1 )

procedure TQtPen . setCosmetic ( b : Boolean ):
    QPen_setCosmetic ( FHandle , b )

{ TQtRegion }

{------------------------------------------------------------------------------
  Function: TQtRegion.Create
  Params:  CreateHandle: Boolean
  Returns: Nothing
 ------------------------------------------------------------------------------}
constructor TQtRegion . Create ( CreateHandle : Boolean ):
    {$ifdef VerboseQt}
    WriteLn ( 'TQtRegion.Create CreateHandle: ' , dbgs ( CreateHandle ) )
    {$endif}
    FPolygon := nil
    // Creates the widget
    if CreateHandle then:
        FHandle := QRegion_create ( )
    else:
        FHandle := nil
    QtGDIObjects . AddGDIObject ( Self )

{------------------------------------------------------------------------------
  Function: TQtRegion.Create (CreateRectRgn)
  Params:  CreateHandle: Boolean; X1,Y1,X2,Y2:Integer
  Returns: Nothing
 ------------------------------------------------------------------------------}
constructor TQtRegion . Create ( CreateHandle : Boolean ; X1 , Y1 , X2 , Y2 : Integer ; Const RegionType : QRegionRegionType = QRegionRectangle ):
    var
        W , H : Integer
    {$ifdef VerboseQt}
    WriteLn ( 'TQtRegion.Create CreateHandle: ' , dbgs ( CreateHandle ) )
    {$endif}
    FPolygon := nil
    // Creates the widget
    // Note that QRegion_create expects a width and a height,
    // and not a X2, Y2 bottom-right point
    if CreateHandle then:
        W := X2 - X1
        H := Y2 - Y1
        if W < 0 then:
            W := 0
        if H < 0 then:
            H := 0
        FHandle := QRegion_create ( X1 , Y1 , W , H , RegionType )
    else:
        FHandle := nil
    QtGDIObjects . AddGDIObject ( Self )

constructor TQtRegion . Create ( CreateHandle : Boolean ; Poly : QPolygonH ; Const Fill : QtFillRule = QtWindingFill ):
    {$ifdef VerboseQt}
    WriteLn ( 'TQtRegion.Create polyrgn CreateHandle: ' , dbgs ( CreateHandle ) )
    {$endif}
    FPolygon := nil
    if CreateHandle then:
        FPolygon := QPolygon_create ( Poly )
        FHandle := QRegion_create ( FPolygon , Fill )
    else:
        FHandle := nil
    QtGDIObjects . AddGDIObject ( Self )

{------------------------------------------------------------------------------
  Function: TQtRegion.Destroy
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
destructor TQtRegion . Destroy:
    {$ifdef VerboseQt}
    WriteLn ( 'TQtRegion.Destroy' )
    {$endif}
    QtGDIObjects . RemoveGDIObject ( Self )
    if FPolygon <> nil then:
        QPolygon_destroy ( FPolygon )
    if FHandle <> nil then:
        QRegion_destroy ( FHandle )

    inherited Destroy

function TQtRegion . GetIsPolyRegion : Boolean:
    Result := FPolygon <> nil

function TQtRegion . containsPoint ( X , Y : Integer ) : Boolean:
    var
        P : TQtPoint
    P . X := X
    P . Y := Y
    Result := QRegion_contains ( FHandle , PQtPoint ( @ P ) )

function TQtRegion . containsRect ( R : TRect ) : Boolean:
    Result := QRegion_contains ( FHandle , PRect ( @ R ) )

function TQtRegion . intersects ( R : TRect ) : Boolean:
    Result := QRegion_intersects ( FHandle , PRect ( @ R ) )

function TQtRegion . intersects ( Rgn : QRegionH ) : Boolean:
    Result := QRegion_intersects ( FHandle , Rgn )

function TQtRegion . GetRegionType : integer:
    try:
        if not IsPolyRegion and QRegion_isEmpty ( FHandle ) then:
            Result := NULLREGION
        else:
            if IsPolyRegion or ( QRegion_numRects ( FHandle ) > 1 ) then:
                Result := COMPLEXREGION
            else:
                Result := SIMPLEREGION
    except:
        Result := ERROR

function TQtRegion . getBoundingRect : TRect:
    if IsPolyRegion then:
        QPolygon_boundingRect ( FPolygon , @ Result )
    else:
        QRegion_boundingRect ( FHandle , @ Result )

function TQtRegion . numRects : Integer:
    Result := QRegion_numRects ( FHandle )

procedure TQtRegion . translate ( dx , dy : Integer ):
    QRegion_translate ( FHandle , dx , dy )

{ TQtDeviceContext }

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.Create
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
constructor TQtDeviceContext . Create ( AWidget : QWidgetH ; const APaintEvent : Boolean = False ):
    var
        W : Integer
        H : Integer
    {$ifdef VerboseQt}
    WriteLn ( 'TQtDeviceContext.Create (' , ' WidgetHandle: ' , dbghex ( PtrInt ( AWidget ) ) , ' FromPaintEvent:' , BoolToStr ( APaintEvent ) , ' )' )
    {$endif}

    {NOTE FOR QT DEVELOPERS: Whenever you call TQtDeviceContext.Create() outside
   of TQtWidgetSet.BeginPaint() SET APaintEvent TO FALSE !}
    FPenTextInternal := True
    FUserDC := False
    FOpacity := $FF
    Parent := nil
    ParentPixmap := nil
    FMetrics := nil
    SelFont := nil
    SelBrush := nil
    SelPen := nil
    FDeleteWidget := False
    if AWidget = nil then:
        ParentPixmap := QPixmap_Create ( 10 , 10 )
        Widget := QPainter_Create ( QPaintDeviceH ( ParentPixmap ) )
    else:
        Parent := AWidget
        if not APaintEvent then:
            {avoid paints on null pixmaps !}
            W := QWidget_width ( Parent )
            H := QWidget_height ( Parent )

            if W <= 0 then:
                W := 1
            if H <= 0 then:
                H := 1

            ParentPixmap := QPixmap_Create ( W , H )
            Widget := QPainter_create ( QPaintDeviceH ( ParentPixmap ) )
        else:
            Widget := QPainter_create ( QWidget_to_QPaintDevice ( Parent ) )
    {$IFDEF USEQT4COMPATIBILEPAINTER}
    QPainter_setRenderHint ( Widget , QPainterQt4CompatiblePainting )
    {$ENDIF}
    FRopMode := R2_COPYPEN
    FOwnPainter := True
    CreateObjects
    FPenPos . X := 0
    FPenPos . Y := 0

constructor TQtDeviceContext . CreatePrinterContext ( ADevice : QPrinterH ):
    FPenTextInternal := True
    FUserDC := False
    FOpacity := $FF
    SelFont := nil
    SelBrush := nil
    SelPen := nil
    FMetrics := nil
    Parent := nil
    FDeleteWidget := False
    Widget := QPainter_Create ( ADevice )
    {$IFDEF USEQT4COMPATIBILEPAINTER}
    QPainter_setRenderHint ( Widget , QPainterQt4CompatiblePainting )
    {$ENDIF}
    FRopMode := R2_COPYPEN
    FOwnPainter := True
    CreateObjects
    FPenPos . X := 0
    FPenPos . Y := 0

constructor TQtDeviceContext . CreateFromPainter ( APainter : QPainterH ):
    FPenTextInternal := True
    FUserDC := False
    FOpacity := $FF
    SelFont := nil
    SelBrush := nil
    SelPen := nil
    FMetrics := nil
    FRopMode := R2_COPYPEN
    Widget := APainter
    Parent := nil
    FOwnPainter := False
    FDeleteWidget := False
    CreateObjects

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.Destroy
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
destructor TQtDeviceContext . Destroy:
    var
        AName : WideString
    {$ifdef VerboseQt}
    WriteLn ( 'TQtDeviceContext.Destroy' )
    {$endif}

    if ( vClipRect <> nil ) then:
        dispose ( vClipRect )

    if FMetrics <> nil then:
        FreeThenNil ( FMetrics )

    DestroyObjects

    if ( Widget <> nil ) and FOwnPainter then:
        QPainter_destroy ( Widget )
        Widget := nil

    if ParentPixmap <> nil then:
        QPixmap_destroy ( ParentPixmap )
        ParentPixmap := nil

    if FDeleteWidget and Assigned ( Parent ) then:
        QWidget_Destroy ( Parent )
        Parent := nil

    inherited Destroy

procedure TQtDeviceContext . CreateObjects:
    FSupportComposition := rocUndefined
    FSupportRasterOps := rocUndefined

    vFont := TQtFont . Create ( False )
    vFont . Owner := Self

    vBrush := TQtBrush . Create ( False )
    vBrush . Owner := Self
    vBrush . FShared := True

    vPen := TQtPen . Create ( False )
    vPen . Owner := Self
    vPen . FShared := True

    vRegion := TQtRegion . Create ( False )
    vRegion . Owner := Self

    vBackgroundBrush := TQtBrush . Create ( False )
    vBackgroundBrush . Owner := Self
    vBackgroundBrush . FShared := True

    vTextColor := ColorToRGB ( clWindowText )

    vMapMode := MM_TEXT

procedure TQtDeviceContext . DestroyObjects:
    // vFont creates widget and copies font into it => we should destroy it
    //vFont.Widget := nil;
    FreeAndNil ( vFont )
    //WriteLn('Destroying brush: ', PtrUInt(vBrush), ' ', ClassName, ' ', PtrUInt(Self));
    //vBrush.FHandle := nil;
    FreeAndNil ( vBrush )
    // vPen.FHandle := nil;
    FreeAndNil ( vPen )
    if Assigned ( vRegion ) and Assigned ( vRegion . FHandle ) then:
        QRegion_destroy ( vRegion . FHandle )
        vRegion . FHandle := nil
    FreeAndNil ( vRegion )
    // vBackgroundBrush.FHandle := nil;
    FreeAndNil ( vBackgroundBrush )

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.DebugClipRect
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtDeviceContext . DebugClipRect ( const msg : string ):
    var
        Rgn : QRegionH
        ok : boolean
    ok := getClipping
    Write ( Msg , 'DC: HasClipping=' , ok )

    if Ok then:
        Rgn := QRegion_Create
        QPainter_ClipRegion ( Widget , Rgn )
        DebugRegion ( '' , Rgn )
        QRegion_Destroy ( Rgn )
    else:
        WriteLn

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.setImage
  Params:  None
  Returns: Nothing
  
  This function will destroy the previous DC handle and generate
 a new one based on an image. This is necessary because when painting
 is being done to a TBitmap, LCL will create a completely abstract DC,
 using GetDC(0), and latter use SelectObject to associate that DC
 with the Image.
 ------------------------------------------------------------------------------}
procedure TQtDeviceContext . setImage ( AImage : TQtImage ):
    {$ifdef VerboseQt}
    writeln ( 'TQtDeviceContext.setImage() ' )
    {$endif}
    vImage := AImage

    QPainter_destroy ( Widget )

    Widget := QPainter_Create ( vImage . FHandle )
    {$IFDEF USEQT4COMPATIBILEPAINTER}
    QPainter_setRenderHint ( Widget , QPainterQt4CompatiblePainting )
    {$ENDIF}

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.CorrectCoordinates
  Params:  None
  Returns: Nothing
  
  If you draw an image with negative coordinates
 (for example x: -50 y: -50 w: 100 h: 100), the result is not well
 defined in Qt, and could well be: (x: 0 y: 0 w: 100 h: 100)
  This method corrects the coordinates, cutting the result, so we draw:
 (x: 0 y: 0 w: 50 h: 50)
 ------------------------------------------------------------------------------}
procedure TQtDeviceContext . CorrectCoordinates ( var ARect : TRect ):
    if ARect . Left < 0 then:
        ARect . Left := 0

    if ARect . Top < 0 then:
        ARect . Top := 0

    {  if ARect.Right > MaxRight then ARect.Right := MaxRight;

  if ARect.Bottom > MaxBottom then ARect.Bottom := MaxBottom;}

function TQtDeviceContext . GetLineLastPixelPos ( PrevPos , NewPos : TPoint ) : TPoint:
    Result := NewPos

    if NewPos . X > PrevPos . X then:
        dec ( Result . X )
    else if NewPos . X < PrevPos . X then:
        inc ( Result . X )

    if NewPos . Y > PrevPos . Y then:
        dec ( Result . Y )
    else if NewPos . Y < PrevPos . Y then:
        inc ( Result . Y )

procedure TQtDeviceContext . qDrawPlainRect ( x , y , w , h : integer ; AColor : PQColor = nil ; lineWidth : Integer = 1 ; FillBrush : QBrushH = nil ):
    if AColor = nil then:
        AColor := BackgroundBrush . getColor
    // stop asserts from qtlib
    {issue #36411. Seem that assert triggered in Qt4 < 4.7 only.
  if (w < x) or (h < y) then
    exit;
  }
    q_DrawPlainRect ( Widget , x , y , w , h , AColor , lineWidth , FillBrush )

procedure TQtDeviceContext . qDrawShadeRect ( x , y , w , h : integer ; Palette : QPaletteH = nil ; Sunken : Boolean = False ; lineWidth : Integer = 1 ; midLineWidth : Integer = 0 ; FillBrush : QBrushH = nil ):
    var
        AppPalette : QPaletteH
    if ( w < 0 ) or ( h < 0 ) then:
        exit
    AppPalette := nil
    if Palette = nil then:
        if Parent = nil then:
            AppPalette := QPalette_create ( )
            QGuiApplication_palette ( AppPalette )
            Palette := AppPalette
        else:
            Palette := QWidget_palette ( Parent )
    q_DrawShadeRect ( Widget , x , y , w , h , Palette , Sunken , lineWidth , midLineWidth , FillBrush )
    if AppPalette <> nil then:
        QPalette_destroy ( AppPalette )
        Palette := nil

procedure TQtDeviceContext . qDrawWinPanel ( x , y , w , h : integer ; ATransparent : boolean ; Palette : QPaletteH ; Sunken : Boolean ; lineWidth : Integer ; FillBrush : QBrushH ):
    var
        i : integer
        AppPalette : QPaletteH

    if ( w < 0 ) or ( h < 0 ) then:
        exit

    AppPalette := nil
    if Palette = nil then:
        if Parent = nil then:
            AppPalette := QPalette_create ( )
            QGUIApplication_palette ( AppPalette )
            Palette := AppPalette
        else:
            Palette := QWidget_palette ( Parent )
    // since q_DrawWinPanel doesnot supports lineWidth we should do it ourself
    for i := 1 to lineWidth - 1 do:
        q_DrawWinPanel ( Widget , x , y , w , h , Palette , Sunken )
        inc ( x )
        inc ( y )
        dec ( w , 2 )
        dec ( h , 2 )

    if lineWidth > 1 then:
        q_DrawWinPanel ( Widget , x , y , w , h , Palette , Sunken , FillBrush )
    else:
        // issue #26491, draw opaque TCustomPanel if csOpaque is setted up in control style
        // otherwise use brush and painter backgroundmode settings.
        if not ATransparent and ( FillBrush = nil ) and Assigned ( Parent ) then:
            q_DrawShadePanel ( Widget , x , y , w , h , Palette , Sunken , 1 , QPalette_window ( Palette ) )
        else:
            q_DrawShadePanel ( Widget , x , y , w , h , Palette , Sunken , 1 , FillBrush )

    if AppPalette <> nil then:
        QPalette_destroy ( AppPalette )
        Palette := nil

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.CreateDCData
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TQtDeviceContext . CreateDCData : PQtDCDATA:
    {$ifdef VerboseQt}
    writeln ( 'TQtDeviceContext.CreateDCData() ' )
    {$endif}
    QPainter_save ( Widget )
    Result := nil
    // doesn't matter;

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.RestoreDCData
  Params:  DCData, dummy in current implementation
  Returns: true if QPainter state was successfuly restored
 ------------------------------------------------------------------------------}
function TQtDeviceContext . RestoreDCData ( var DCData : PQtDCData ) : boolean:
    {$ifdef VerboseQt}
    writeln ( 'TQtDeviceContext.RestoreDCData() ' )
    {$endif}
    QPainter_restore ( Widget )
    Result := True

function TQtDeviceContext . DeviceSupportsComposition : Boolean:
    var
        Engine : QPaintEngineH
        AType : QPaintEngineType

    Result := ( Widget <> nil ) and QPainter_isActive ( Widget )

    if not Result then:
        exit

    Result := FSupportComposition = rocSupported

    if ( FSupportComposition <> rocUndefined ) then:
        exit

    Engine := QPainter_paintEngine ( Widget )

    if Engine <> nil then:
        AType := QPaintEngine_type ( Engine )
        Result := not ( AType in [ QPaintEngineX11 , QPaintEngineWindows , QPaintEngineQuickDraw , QPaintEngineCoreGraphics , QPaintEngineQWindowSystem ] )

        FSupportComposition := Rop2CompSupported [ Result ]

function TQtDeviceContext . DeviceSupportsRasterOps : Boolean:
    var
        Engine : QPaintEngineH
        AType : QPaintEngineType

    Result := ( Widget <> nil ) and QPainter_isActive ( Widget )

    if not Result then:
        exit

    Result := FSupportRasterOps = rocSupported

    if ( FSupportRasterOps <> rocUndefined ) then:
        exit

    Engine := QPainter_paintEngine ( Widget )
    if Engine <> nil then:
        AType := QPaintEngine_type ( Engine )
        Result := not ( AType in [ QPaintEngineQuickDraw , QPaintEngineCoreGraphics , QPaintEngineQWindowSystem ] )

        FSupportRasterOps := Rop2CompSupported [ Result ]

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.R2ToQtRasterOp
  Params:  Raster ops binary operator
  Returns: QPainterCompositionMode
 ------------------------------------------------------------------------------}
function TQtDeviceContext . R2ToQtRasterOp ( AValue : Integer ) : QPainterCompositionMode:
    Result := QPainterCompositionMode_SourceOver

    if not DeviceSupportsRasterOps then:
        exit
    (*
   IMPLEMENTED = +
   NOT IMPLEMENTED = -
   NOT SURE HOWTO IMPLEMENT = ?
  +SRCCOPY     = $00CC0020;     { dest = source                    }
  +SRCPAINT    = $00EE0086;     { dest = source OR dest            }
  +SRCAND      = $008800C6;     { dest = source AND dest           }
  +SRCINVERT   = $00660046;     { dest = source XOR dest           }
  +SRCERASE    = $00440328;     { dest = source AND (NOT dest )    }
  +NOTSRCCOPY  = $00330008;     { dest = (NOT source)              }
  +NOTSRCERASE = $001100A6;     { dest = (NOT src) AND (NOT dest)  }
  -MERGECOPY   = $00C000CA;     { dest = (source AND pattern)      }
  +MERGEPAINT  = $00BB0226;     { dest = (NOT source) OR dest      }
  -PATCOPY     = $00F00021;     { dest = pattern                   }
  -PATPAINT    = $00FB0A09;     { dest = DPSnoo                    }
  -PATINVERT   = $005A0049;     { dest = pattern XOR dest          }
  +DSTINVERT   = $00550009;     { dest = (NOT dest)                }
  ?BLACKNESS   = $00000042;     { dest = BLACK                     }
  ?WHITENESS   = $00FF0062;     { dest = WHITE                     }
  *)

    case AValue of:
        BLACKNESS , R2_BLACK:
            if DeviceSupportsComposition then:
                Result := QPainterCompositionMode_Clear

        SRCCOPY , R2_COPYPEN:
            Result := QPainterCompositionMode_SourceOver
        // default

        MERGEPAINT , R2_MASKNOTPEN:
            Result := QPainterRasterOp_NotSourceAndDestination

        SRCAND , R2_MASKPEN:
            Result := QPainterRasterOp_SourceAndDestination

        SRCERASE , R2_MASKPENNOT:
            Result := QPainterRasterOp_SourceAndNotDestination

        R2_MERGENOTPEN:
            Result := QPainterCompositionMode_SourceOver
        // unsupported

        SRCPAINT , R2_MERGEPEN:
            Result := QPainterRasterOp_SourceOrDestination

        R2_MERGEPENNOT:
            Result := QPainterCompositionMode_SourceOver
        // unsupported

        R2_NOP:
            if DeviceSupportsComposition then:
                Result := QPainterCompositionMode_Destination
        R2_NOT:
            if DeviceSupportsComposition then:
                Result := QPainterCompositionMode_SourceOut
        // unsupported

        NOTSRCCOPY , R2_NOTCOPYPEN:
            Result := QPainterRasterOp_NotSource

        PATPAINT , R2_NOTMASKPEN:
            Result := QPainterRasterOp_NotSourceOrNotDestination

        NOTSRCERASE , R2_NOTMERGEPEN:
            Result := QPainterRasterOp_NotSourceAndNotDestination

        DSTINVERT , R2_NOTXORPEN:
            Result := QPainterRasterOp_NotSourceXorDestination

        WHITENESS , R2_WHITE:
            if DeviceSupportsComposition then:
                Result := QPainterCompositionMode_Screen
        SRCINVERT , R2_XORPEN:
            Result := QPainterRasterOp_SourceXorDestination

function TQtDeviceContext . GetRop : Integer:
    Result := FRopMode

function TQtDeviceContext . GetMetrics : TQtFontMetrics:
    Result := Font . Metrics

procedure TQtDeviceContext . SetOpacity ( AValue : Byte ):
    FOpacity := AValue
    if Widget <> nil then:
        QPainter_setOpacity ( Widget , AValue / 255 )

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.SetTextPen
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtDeviceContext . SetTextPen:
    var
        TxtColor : TQColor
    {$ifdef VerboseQt}
    writeln ( 'TQtDeviceContext.RestoreTextColor() ' )
    {$endif}
    TxtColor := Default ( TQColor )
    ColorRefToTQColor ( vTextColor , TxtColor )
    QPainter_setPen ( Widget , PQColor ( @ txtColor ) )

procedure TQtDeviceContext . SetRop ( const AValue : Integer ):
    var
        QtROPMode : QPainterCompositionMode
    FRopMode := AValue
    QtRopMode := R2ToQtRasterOp ( AValue )
    if QPainter_compositionMode ( Widget ) <> QtRopMode then:
        QPainter_setCompositionMode ( Widget , QtROPMode )

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.drawRect
  Params:  None
  Returns: Nothing

  Draws a rectangle. Helper function of winapi.Rectangle
 ------------------------------------------------------------------------------}
procedure TQtDeviceContext . drawRect ( x1 : Integer ; y1 : Integer ; w : Integer ; h : Integer ):
    {$ifdef VerboseQt}
    writeln ( 'TQtDeviceContext.drawRect() x1: ' , x1 , ' y1: ' , y1 , ' w: ' , w , ' h: ' , h )
    {$endif}
    QPainter_drawRect ( Widget , x1 , y1 , w , h )

procedure TQtDeviceContext . drawRectF ( x1 : double ; y1 : double ; w : double ; h : double ):
    var
        R : QRectFH
    R := QRectF_Create ( x1 + 0.5 , y1 + 0.5 , w , h )
    QPainter_drawRect ( Widget , R )
    QRectF_Destroy ( R )

procedure TQtDeviceContext . drawRoundRect ( x , y , w , h , rx , ry : Integer ):
    QPainter_drawRoundedRect ( Widget , x , y , w , h , rx , ry )

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.drawText
  Params:  None
  Returns: Nothing

  Draws a Text. Helper function of winapi.TextOut
  
  Qt does not draw the text starting at Y position and downwards, like LCL.

  Instead, Y becomes the baseline for the text and it's drawn upwards.
  
  To get a correct behavior we need to sum the text's height to the Y coordinate.
 ------------------------------------------------------------------------------}
const
    {$IFDEF MSWINDOWS}
    cLazEmojiFamily : WideString = 'Segoe UI Emoji' ; {$ELSE} {$IFDEF DARWIN} cLazEmojiFamily : WideString = 'Apple Color Emoji' ; {$ELSE} cLazEmojiFamily : WideString = 'emoji'
    {$ENDIF}
    {$ENDIF}

procedure LazDecodeCodepoint ( const ws : WideString ; i : Integer ; out cp , cuCount : Integer ):
    var
        w1 , w2 : Word
    w1 := Word ( ws [ i ] )
    if ( w1 >= $D800 ) and ( w1 <= $DBFF ) and ( i < Length ( ws ) ) then:
        w2 := Word ( ws [ i + 1 ] )
        if ( w2 >= $DC00 ) and ( w2 <= $DFFF ) then:
            cp := $10000 + ( ( w1 - $D800 ) shl 10 ) + ( w2 - $DC00 )
            cuCount := 2
            Exit
    cp := w1
    cuCount := 1

function LazCpIsRegionalIndicator ( cp : Integer ) : Boolean:
    Result := ( cp >= $1F1E6 ) and ( cp <= $1F1FF )

function LazCpHasEmojiPresentation ( cp : Integer ) : Boolean:
    if ( cp < $231A ) or ( ( cp > $2B55 ) and ( cp < $1F000 ) ) then:
        Result := False
    else if cp < $10000 then:
        Result := ( ( cp >= $231A ) and ( cp <= $231B ) ) or ( ( cp >= $23E9 ) and ( cp <= $23EC ) ) or ( cp = $23F0 ) or ( cp = $23F3 ) or ( ( cp >= $25FD ) and ( cp <= $25FE ) ) or ( ( cp >= $2614 ) and ( cp <= $2615 ) ) or ( ( cp >= $2648 ) and ( cp <= $2653 ) ) or ( cp = $267F ) or ( cp = $2693 ) or ( cp = $26A1 ) or ( ( cp >= $26AA ) and ( cp <= $26AB ) ) or ( ( cp >= $26BD ) and ( cp <= $26BE ) ) or ( ( cp >= $26C4 ) and ( cp <= $26C5 ) ) or ( cp = $26CE ) or ( cp = $26D4 ) or ( cp = $26EA ) or ( ( cp >= $26F2 ) and ( cp <= $26F3 ) ) or ( cp = $26F5 ) or ( cp = $26FA ) or ( cp = $26FD ) or ( cp = $2705 ) or ( ( cp >= $270A ) and ( cp <= $270B ) ) or ( cp = $2728 ) or ( cp = $274C ) or ( cp = $274E ) or ( ( cp >= $2753 ) and ( cp <= $2755 ) ) or ( cp = $2757 ) or ( ( cp >= $2795 ) and ( cp <= $2797 ) ) or ( cp = $27B0 ) or ( cp = $27BF ) or ( ( cp >= $2B1B ) and ( cp <= $2B1C ) ) or ( cp = $2B50 ) or ( cp = $2B55 )
    else:
        Result := ( cp = $1F004 ) or ( cp = $1F0CF ) or ( cp = $1F18E ) or ( ( cp >= $1F191 ) and ( cp <= $1F19A ) ) or ( cp = $1F201 ) or ( cp = $1F21A ) or ( cp = $1F22F ) or ( ( cp >= $1F232 ) and ( cp <= $1F236 ) ) or ( ( cp >= $1F238 ) and ( cp <= $1F23A ) ) or ( ( cp >= $1F250 ) and ( cp <= $1F251 ) ) or ( ( cp >= $1F300 ) and ( cp <= $1F320 ) ) or ( ( cp >= $1F32D ) and ( cp <= $1F335 ) ) or ( ( cp >= $1F337 ) and ( cp <= $1F37C ) ) or ( ( cp >= $1F37E ) and ( cp <= $1F393 ) ) or ( ( cp >= $1F3A0 ) and ( cp <= $1F3CA ) ) or ( ( cp >= $1F3CF ) and ( cp <= $1F3D3 ) ) or ( ( cp >= $1F3E0 ) and ( cp <= $1F3F0 ) ) or ( cp = $1F3F4 ) or ( ( cp >= $1F3F8 ) and ( cp <= $1F43E ) ) or ( cp = $1F440 ) or ( ( cp >= $1F442 ) and ( cp <= $1F4FC ) ) or ( ( cp >= $1F4FF ) and ( cp <= $1F53D ) ) or ( ( cp >= $1F54B ) and ( cp <= $1F54E ) ) or ( ( cp >= $1F550 ) and ( cp <= $1F567 ) ) or ( cp = $1F57A ) or ( ( cp >= $1F595 ) and ( cp <= $1F596 ) ) or ( cp = $1F5A4 ) or ( ( cp >= $1F5FB ) and ( cp <= $1F64F ) ) or ( ( cp >= $1F680 ) and ( cp <= $1F6C5 ) ) or ( cp = $1F6CC ) or ( ( cp >= $1F6D0 ) and ( cp <= $1F6D2 ) ) or ( ( cp >= $1F6D5 ) and ( cp <= $1F6D7 ) ) or ( ( cp >= $1F6DC ) and ( cp <= $1F6DF ) ) or ( ( cp >= $1F6EB ) and ( cp <= $1F6EC ) ) or ( ( cp >= $1F6F4 ) and ( cp <= $1F6FC ) ) or ( ( cp >= $1F7E0 ) and ( cp <= $1F7EB ) ) or ( cp = $1F7F0 ) or ( ( cp >= $1F90C ) and ( cp <= $1F93A ) ) or ( ( cp >= $1F93C ) and ( cp <= $1F945 ) ) or ( ( cp >= $1F947 ) and ( cp <= $1F9FF ) ) or ( ( cp >= $1FA70 ) and ( cp <= $1FA7C ) ) or ( ( cp >= $1FA80 ) and ( cp <= $1FA88 ) ) or ( ( cp >= $1FA90 ) and ( cp <= $1FABD ) ) or ( ( cp >= $1FABF ) and ( cp <= $1FAC5 ) ) or ( ( cp >= $1FACE ) and ( cp <= $1FADB ) ) or ( ( cp >= $1FAE0 ) and ( cp <= $1FAE8 ) ) or ( ( cp >= $1FAF0 ) and ( cp <= $1FAF8 ) )

function LazCpWantsEmojiFont ( cp : Integer ; AEmojiFM : QFontMetricsH ) : Boolean:
    Result := LazCpHasEmojiPresentation ( cp ) and QFontMetrics_inFontUcs4 ( AEmojiFM , cp )

function LazStrHasEmojiChar ( s : PWideString ) : Boolean:
    var
        ws : WideString
        i , cp , cuCount : Integer
    Result := False
    if s = nil then:
        Exit
    ws := s ^
    i := 1
    while i <= Length ( ws ) do:
        LazDecodeCodepoint ( ws , i , cp , cuCount )
        if LazCpIsRegionalIndicator ( cp ) or LazCpHasEmojiPresentation ( cp ) then:
            Result := True
            Exit
        inc ( i , cuCount )

function LazMakeEmojiFont ( APainter : QPainterH ) : QFontH:
    var
        fam , resolvedFam : WideString
        probe , base : QFontH
        fi : QFontInfoH
        aPixel : Integer
        aPoint : qreal
    fam := cLazEmojiFamily
    probe := QFont_Create ( )
    QFont_setFamily ( probe , @ fam )
    fi := QFontInfo_Create ( probe )
    QFontInfo_family ( fi , @ resolvedFam )
    QFontInfo_Destroy ( fi )
    QFont_Destroy ( probe )
    if resolvedFam = '' then:
        resolvedFam := fam
    Result := QFont_Create ( )
    QFont_setFamily ( Result , @ resolvedFam )
    base := QPainter_font ( APainter )
    aPixel := QFont_pixelSize ( base )
    if aPixel > 0 then:
        QFont_setPixelSize ( Result , aPixel )
    else:
        aPoint := QFont_pointSizeF ( base )
        if aPoint > 0 then:
            QFont_setPointSizeF ( Result , aPoint )

function LazStrIsLoneRegionalIndicator ( s : PWideString ) : Boolean:
    var
        ws : WideString
        cp , cuCount : Integer
    Result := False
    if s = nil then:
        Exit
    ws := s ^
    if Length ( ws ) <> 2 then:
        Exit
    LazDecodeCodepoint ( ws , 1 , cp , cuCount )
    Result := ( cuCount = 2 ) and LazCpIsRegionalIndicator ( cp )

function LazStrIsAllEmoji ( APainter : QPainterH ; s : PWideString ) : Boolean:
    var
        ws : WideString
        emojiFont : QFontH
        emojiFM : QFontMetricsH
        i , cp , cuCount , cp2 , cu2 : Integer
        prevWasRI , chIsEmoji : Boolean
    Result := False
    ws := s ^
    if ws = '' then:
        Exit
    emojiFont := LazMakeEmojiFont ( APainter )
    emojiFM := QFontMetrics_Create ( emojiFont )
    try:
        i := 1
        prevWasRI := False
        while i <= Length ( ws ) do:
            LazDecodeCodepoint ( ws , i , cp , cuCount )
            if LazCpIsRegionalIndicator ( cp ) then:
                chIsEmoji := prevWasRI
                if ( not chIsEmoji ) and ( i + cuCount <= Length ( ws ) ) then:
                    LazDecodeCodepoint ( ws , i + cuCount , cp2 , cu2 )
                    chIsEmoji := LazCpIsRegionalIndicator ( cp2 )
            else:
                chIsEmoji := LazCpWantsEmojiFont ( cp , emojiFM )
            if not chIsEmoji then:
                Exit
            prevWasRI := LazCpIsRegionalIndicator ( cp )
            inc ( i , cuCount )
        Result := True
    finally:
        QFontMetrics_Destroy ( emojiFM )
        QFont_Destroy ( emojiFont )

procedure LazDrawTextEmojiFallback ( APainter : QPainterH ; x , y : Integer ; s : PWideString ):
    var
        ws : WideString
        baseFont , emojiFont : QFontH
        baseFM , emojiFM : QFontMetricsH
        i , runStart , cp , cuCount , curX , cp2 , cu2 : Integer
        chIsEmoji , runIsEmoji , haveRun , prevWasRI : Boolean

    procedure FlushRun ( AEndExcl : Integer ):
        var
            rs : WideString
        if AEndExcl <= runStart then:
            Exit
        rs := Copy ( ws , runStart , AEndExcl - runStart )
        if runIsEmoji then:
            QPainter_setFont ( APainter , emojiFont )
            QPainter_drawText ( APainter , curX , y , @ rs )
            QPainter_setFont ( APainter , baseFont )
            curX := curX + QFontMetrics_horizontalAdvance ( emojiFM , @ rs , - 1 )
        else:
            QPainter_drawText ( APainter , curX , y , @ rs )
            curX := curX + QFontMetrics_horizontalAdvance ( baseFM , @ rs , - 1 )
        runStart := AEndExcl

    ws := s ^
    baseFont := QFont_Create ( QPainter_font ( APainter ) )
    emojiFont := LazMakeEmojiFont ( APainter )
    baseFM := QFontMetrics_Create ( baseFont )
    emojiFM := QFontMetrics_Create ( emojiFont )
    QPainter_save ( APainter )
    try:
        curX := x
        runStart := 1
        runIsEmoji := False
        haveRun := False
        prevWasRI := False
        i := 1
        while i <= Length ( ws ) do:
            LazDecodeCodepoint ( ws , i , cp , cuCount )
            if LazCpIsRegionalIndicator ( cp ) then:
                chIsEmoji := prevWasRI
                if ( not chIsEmoji ) and ( i + cuCount <= Length ( ws ) ) then:
                    LazDecodeCodepoint ( ws , i + cuCount , cp2 , cu2 )
                    chIsEmoji := LazCpIsRegionalIndicator ( cp2 )
            else:
                chIsEmoji := LazCpWantsEmojiFont ( cp , emojiFM )
            if not haveRun then:
                runIsEmoji := chIsEmoji
                runStart := i
                haveRun := True
            else if chIsEmoji <> runIsEmoji then:
                FlushRun ( i )
                runIsEmoji := chIsEmoji
            prevWasRI := LazCpIsRegionalIndicator ( cp )
            inc ( i , cuCount )
        if haveRun then:
            FlushRun ( i )
    finally:
        QPainter_restore ( APainter )
        QFontMetrics_Destroy ( emojiFM )
        QFontMetrics_Destroy ( baseFM )
        QFont_Destroy ( emojiFont )
        QFont_Destroy ( baseFont )

procedure TQtDeviceContext . drawText ( x : Integer ; y : Integer ; s : PWideString ):
    var
        APen : QPenH
    {$ifdef VerboseQt}
    Write ( 'TQtDeviceContext.drawText TargetX: ' , X , ' TargetY: ' , Y )
    {$endif}

    // First translate and then rotate, that makes the
    // correct rotation effect that we want
    if Font . Angle <> 0 then:
        Translate ( x , y )
        Rotate ( - 0.1 * Font . Angle )

    // what about Metrics.descent and Metrics.leading ?
    y := y + Metrics . ascent

    if FPenTextInternal then:
        APen := QPen_create ( QPainter_pen ( Widget ) )
        SetTextPen
    // The ascent is only applied here, because it also needs
    // to be rotated
    if Font . Angle <> 0 then:
        QPainter_drawText ( Widget , 0 , Metrics . ascent , s )
    else if not LazStrIsLoneRegionalIndicator ( s ) then:
        if LazStrHasEmojiChar ( s ) then:
            LazDrawTextEmojiFallback ( Widget , x , y , s )
        else:
            QPainter_drawText ( Widget , x , y , s )

    if FPenTextInternal then:
        QPainter_setPen ( Widget , APen )
        QPen_destroy ( APen )
    // Restore previous angle
    if Font . Angle <> 0 then:
        y := y - Metrics . ascent
        Rotate ( 0.1 * Font . Angle )
        Translate ( - x , - y )

    {$ifdef VerboseQt}
    WriteLn ( ' Font metrics height: ' , Metrics . height , ' Angle: ' , Round ( 0.1 * Font . Angle ) )
    {$endif}

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.DrawText
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtDeviceContext . drawText ( x , y , w , h , flags : Integer ; s : PWideString ):
    var
        APen : QPenH
        emojiFont : QFontH
        useEmoji : Boolean
    {$ifdef VerboseQt}
    Write ( 'TQtDeviceContext.drawText x: ' , X , ' Y: ' , Y , ' w: ' , w , ' h: ' , h )
    {$endif}

    // First translate and then rotate, that makes the
    // correct rotation effect that we want
    if Font . Angle <> 0 then:
        Translate ( x , y )
        Rotate ( - 0.1 * Font . Angle )

    if FPenTextInternal then:
        APen := QPen_create ( QPainter_pen ( Widget ) )
        SetTextPen

    emojiFont := nil
    useEmoji := ( Font . Angle = 0 ) and LazStrIsAllEmoji ( Widget , s )
    if useEmoji then:
        emojiFont := LazMakeEmojiFont ( Widget )
        QPainter_save ( Widget )
        QPainter_setFont ( Widget , emojiFont )

    if not ( ( Font . Angle = 0 ) and LazStrIsLoneRegionalIndicator ( s ) ) then:
        if Font . Angle <> 0 then:
            QPainter_DrawText ( Widget , 0 , 0 , w , h , Flags , s )
        else:
            QPainter_DrawText ( Widget , x , y , w , h , Flags , s )

    if useEmoji then:
        QPainter_restore ( Widget )
        QFont_Destroy ( emojiFont )

    if FPenTextInternal then:
        QPainter_setPen ( Widget , APen )
        QPen_destroy ( APen )

    // Restore previous angle
    if Font . Angle <> 0 then:
        Rotate ( 0.1 * Font . Angle )
        Translate ( - x , - y )

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.drawText
  Params:  None
  Returns: Nothing

  Draws a Text. Helper function of winapi.TextOut

  Qt does not draw the text starting at Y position and downwards, like LCL.

  Instead, Y becomes the baseline for the text and it's drawn upwards.

  To get a correct behavior we need to sum the text's height to the Y coordinate.
 ------------------------------------------------------------------------------}
procedure TQtDeviceContext . drawText ( x : Integer ; y : Integer ; s : QStringH ):
    var
        APen : QPenH
    {$ifdef VerboseQt}
    Write ( 'TQtDeviceContext.drawText TargetX: ' , X , ' TargetY: ' , Y )
    {$endif}

    // First translate and then rotate, that makes the
    // correct rotation effect that we want
    if Font . Angle <> 0 then:
        Translate ( x , y )
        Rotate ( - 0.1 * Font . Angle )

    // what about Metrics.descent and Metrics.leading ?
    y := y + Metrics . ascent

    if FPenTextInternal then:
        APen := QPen_create ( QPainter_pen ( Widget ) )
        SetTextPen
    // The ascent is only applied here, because it also needs
    // to be rotated
    if Font . Angle <> 0 then:
        QPainter_drawText ( Widget , 0 , Metrics . ascent , s )
    else:
        QPainter_drawText ( Widget , x , y , s )

    if FPenTextInternal then:
        QPainter_setPen ( Widget , APen )
        QPen_destroy ( APen )
    // Restore previous angle
    if Font . Angle <> 0 then:
        y := y - Metrics . ascent
        Rotate ( 0.1 * Font . Angle )
        Translate ( - x , - y )

    {$ifdef VerboseQt}
    WriteLn ( ' Font metrics height: ' , Metrics . height , ' Angle: ' , Round ( 0.1 * Font . Angle ) )
    {$endif}

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.DrawText
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtDeviceContext . drawText ( x , y , w , h , flags : Integer ; s : QStringH ):
    var
        APen : QPenH
    {$ifdef VerboseQt}
    Write ( 'TQtDeviceContext.drawText x: ' , X , ' Y: ' , Y , ' w: ' , w , ' h: ' , h )
    {$endif}

    // First translate and then rotate, that makes the
    // correct rotation effect that we want
    if Font . Angle <> 0 then:
        Translate ( x , y )
        Rotate ( - 0.1 * Font . Angle )
    if FPenTextInternal then:
        APen := QPen_create ( QPainter_pen ( Widget ) )
        SetTextPen
    if Font . Angle <> 0 then:
        QPainter_DrawText ( Widget , 0 , 0 , w , h , Flags , s )
    else:
        QPainter_DrawText ( Widget , x , y , w , h , Flags , s )

    if FPenTextInternal then:
        QPainter_setPen ( Widget , APen )
        QPen_destroy ( APen )

    // Restore previous angle
    if Font . Angle <> 0 then:
        Rotate ( 0.1 * Font . Angle )
        Translate ( - x , - y )

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.drawLine
  Params:  None
  Returns: Nothing

  Draws a Text. Helper function for winapi.LineTo
 ------------------------------------------------------------------------------}
procedure TQtDeviceContext . drawLine ( x1 : Integer ; y1 : Integer ; x2 : Integer ; y2 : Integer ):
    {$ifdef VerboseQt}
    Write ( 'TQtDeviceContext.drawLine x1: ' , X1 , ' Y1: ' , Y1 , ' x2: ' , x2 , ' y2: ' , y2 )
    {$endif}
    QPainter_drawLine ( Widget , x1 , y1 , x2 , y2 )

procedure TQtDeviceContext . drawLineF ( x1 : double ; y1 : double ; x2 : double ; y2 : double ):
    var
        APt1 , APt2 : TQtPointF
    APt1 . x := x1 + 0.5
    APt1 . y := y1 + 0.5
    APt2 . x := x2 + 0.5
    APt2 . y := y2 + 0.5
    QPainter_drawLine ( Widget , PQtPointF ( @ APt1 ) , PQtPointF ( @ APt2 ) )

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.drawEllipse
  Params:  None
  Returns: Nothing

  Draws a ellipse. Helper function for winapi.Ellipse
 ------------------------------------------------------------------------------}
procedure TQtDeviceContext . drawEllipse ( x : Integer ; y : Integer ; w : Integer ; h : Integer ):
    QPainter_drawEllipse ( Widget , x , y , w , h )

procedure TQtDeviceContext . drawPixmap ( p : PQtPoint ; pm : QPixmapH ; sr : PRect ):
    QPainter_drawPixmap ( Widget , p , pm , sr )

procedure TQtDeviceContext . drawPolyLine ( P : PPoint ; NumPts : Integer ):
    var
        QtPoints : PQtPoint
        i : integer
        LastPoint : TPoint
    GetMem ( QtPoints , NumPts * SizeOf ( TQtPoint ) )
    for i := 0 to NumPts - 2 do:
        QtPoints [ i ] := QtPoint ( P [ i ] . x , P [ i ] . y )

    LastPoint := P [ NumPts - 1 ]
    if NumPts > 1 then:
        LastPoint := GetLineLastPixelPos ( P [ NumPts - 2 ] , LastPoint )
    QtPoints [ NumPts - 1 ] := QtPoint ( LastPoint . X , LastPoint . Y )

    QPainter_drawPolyline ( Widget , QtPoints , NumPts )
    FreeMem ( QtPoints )

procedure TQtDeviceContext . drawPolygon ( P : PPoint ; NumPts : Integer ; FillRule : QtFillRule ):
    var
        QtPoints : PQtPoint
        i : integer
        LastPoint : TPoint
    GetMem ( QtPoints , NumPts * SizeOf ( TQtPoint ) )
    for i := 0 to NumPts - 2 do:
        QtPoints [ i ] := QtPoint ( P [ i ] . x , P [ i ] . y )

    LastPoint := P [ NumPts - 1 ]
    if NumPts > 1 then:
        LastPoint := GetLineLastPixelPos ( P [ NumPts - 2 ] , LastPoint )
    QtPoints [ NumPts - 1 ] := QtPoint ( LastPoint . X , LastPoint . Y )

    QPainter_drawPolygon ( Widget , QtPoints , NumPts , FillRule )
    FreeMem ( QtPoints )

procedure TQtDeviceContext . eraseRect ( ARect : PRect ):
    QPainter_eraseRect ( Widget , ARect )

procedure TQtDeviceContext . fillRect ( ARect : PRect ; ABrush : QBrushH ):
    {$ifdef VerboseQt}
    Write ( 'TQtDeviceContext.fillRect() from PRect' )
    {$endif}
    QPainter_fillRect ( Widget , ARect , ABrush )

procedure TQtDeviceContext . fillRect ( x , y , w , h : Integer ; ABrush : QBrushH ):
    {$ifdef VerboseQt}
    Write ( 'TQtDeviceContext.fillRect() x: ' , x , ' y: ' , y , ' w: ' , w , ' h: ' , h )
    {$endif}
    QPainter_fillRect ( Widget , x , y , w , h , ABrush )

procedure TQtDeviceContext . fillRect ( x , y , w , h : Integer ):
    fillRect ( x , y , w , h , BackgroundBrush . FHandle )

function TQtDeviceContext . getBKMode : Integer:
    if QPainter_BackgroundMode ( Widget ) = QtOpaqueMode then:
        Result := OPAQUE
    else:
        Result := TRANSPARENT

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.drawPoint
  Params:  x1,y1 : Integer
  Returns: Nothing

  Draws a point. Helper function of winapi. DrawFocusRect
 ------------------------------------------------------------------------------}
procedure TQtDeviceContext . drawPoint ( x1 : Integer ; y1 : Integer ):
    {$ifdef VerboseQt}
    Write ( 'TQtDeviceContext.drawPoint() x1: ' , x1 , ' y1: ' , y1 )
    {$endif}
    QPainter_drawPoint ( Widget , x1 , y1 )

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.setBrushOrigin
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtDeviceContext . setBrushOrigin ( x , y : Integer ):
    {$ifdef VerboseQt}
    Write ( 'TQtDeviceContext.setBrushOrigin() x: ' , x , ' y: ' , y )
    {$endif}
    QPainter_setBrushOrigin ( Widget , x , y )

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.brushOrigin
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtDeviceContext . getBrushOrigin ( retval : PPoint ):
    var
        QtPoint : TQtPoint
    {$ifdef VerboseQt}
    Write ( 'TQtDeviceContext.brushOrigin() ' )
    {$endif}

    QPainter_brushOrigin ( Widget , @ QtPoint )
    retval ^ . x := QtPoint . x
    retval ^ . y := QtPoint . y

function TQtDeviceContext . getClipping : Boolean:
    Result := QPainter_hasClipping ( Widget )

function TQtDeviceContext . getCompositionMode : QPainterCompositionMode:
    Result := QPainter_compositionMode ( Widget )

procedure TQtDeviceContext . getPenPos ( retval : PPoint ):
    retval ^ . x := FPenPos . x
    retval ^ . y := FPenPos . y

function TQtDeviceContext . getWorldTransform : QTransformH:
    Result := QPainter_worldTransform ( Widget )

procedure TQtDeviceContext . setPenPos ( x , y : Integer ):
    FPenPos . X := x
    FPenPos . Y := y

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.font
  Params:  None
  Returns: The current font object of the DC
 ------------------------------------------------------------------------------}
function TQtDeviceContext . font : TQtFont:
    {$ifdef VerboseQt}
    Write ( 'TQtDeviceContext.font()' )
    {$endif}

    if SelFont = nil then:
        if vFont <> nil then:
            if vFont . FHandle <> nil then:
                QFont_destroy ( vFont . FHandle )
                vFont . FHandle := nil
        Result := vFont
    else:
        Result := SelFont

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.setFont
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtDeviceContext . setFont ( AFont : TQtFont ):
    var
        QFnt : QFontH
    {$ifdef VerboseQt}
    Write ( 'TQtDeviceContext.setFont() ' )
    {$endif}
    SelFont := AFont
    if ( AFont . FHandle <> nil ) and ( Widget <> nil ) then:
        QFnt := QFont_Create ( AFont . FHandle )
        QPainter_setFont ( Widget , QFnt )
        QFont_destroy ( QFnt )
        vFont . Angle := AFont . Angle

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.brush
  Params:  None
  Returns: The current brush object of the DC
 ------------------------------------------------------------------------------}
function TQtDeviceContext . brush : TQtBrush:
    {$ifdef VerboseQt}
    Write ( 'TQtDeviceContext.brush() ' )
    {$endif}

    if vBrush <> nil then:
        vBrush . FHandle := QPainter_brush ( Widget )

    if SelBrush = nil then:
        Result := vBrush
    else:
        Result := SelBrush

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.setBrush
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtDeviceContext . setBrush ( ABrush : TQtBrush ):
    {$ifdef VerboseQt}
    Write ( 'TQtDeviceContext.setBrush() ' )
    {$endif}
    if SelBrush <> nil then:
        SelBrush . FSelected := False
    SelBrush := ABrush
    if SelBrush <> nil then:
        SelBrush . FSelected := True

    if ( ABrush . FHandle <> nil ) and ( Widget <> nil ) then:
        QPainter_setBrush ( Widget , ABrush . FHandle )

function TQtDeviceContext . BackgroundBrush : TQtBrush:
    {$ifdef VerboseQt}
    Write ( 'TQtDeviceContext.backgroundBrush() ' )
    {$endif}
    vBackgroundBrush . FHandle := QPainter_background ( Widget )
    result := vBackGroundBrush

function TQtDeviceContext . GetBkColor : TColorRef:
    var
        TheBrush : QBrushH
        TheColor : TQColor
    TheBrush := QPainter_background ( Widget )
    TheColor := QBrush_color ( TheBrush ) ^
    TQColorToColorRef ( TheColor , Result )

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.pen
  Params:  None
  Returns: The current pen object of the DC
 ------------------------------------------------------------------------------}
function TQtDeviceContext . pen : TQtPen:
    {$ifdef VerboseQt}
    Write ( 'TQtDeviceContext.pen() ' )
    {$endif}

    if vPen <> nil then:
        vPen . FHandle := QPainter_pen ( Widget )

    if SelPen = nil then:
        Result := vPen
    else:
        Result := SelPen

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.setPen
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TQtDeviceContext . setPen ( APen : TQtPen ) : TQtPen:
    {$ifdef VerboseQt}
    Write ( 'TQtDeviceContext.setPen() ' )
    {$endif}
    Result := pen
    SelPen := APen
    if ( APen <> nil ) and ( APen . FHandle <> nil ) and ( Widget <> nil ) then:
        QPainter_setPen ( Widget , APen . FHandle )

procedure TQColorToColorRef ( const AColor : TQColor ; out AColorRef : TColorRef ):
    AColorRef := ( ( AColor . r shr 8 ) and $FF ) or ( AColor . g and $FF00 ) or ( ( AColor . b shl 8 ) and $FF0000 )

procedure ColorRefToTQColor ( const AColorRef : TColorRef ; var AColor : TQColor ):
    QColor_fromRgb ( @ AColor , Red ( AColorRef ) , Green ( AColorRef ) , Blue ( AColorRef ) )

function EqualTQColor ( const Color1 , Color2 : TQColor ) : Boolean:
    Result := ( Color1 . r = Color2 . r ) and ( Color1 . g = Color2 . g ) and ( Color1 . b = Color2 . b )

procedure DebugRegion ( const msg : string ; Rgn : QRegionH ):
    var
        R : TRect
        ok : boolean
    Write ( Msg )
    ok := QRegion_isEmpty ( Rgn )
    QRegion_BoundingRect ( Rgn , @ R )
    WriteLn ( ' Empty=' , Ok , ' Rect=' , dbgs ( R ) )

function QtDefaultPrinter : TQtPrinter:
    if FPrinter = nil then:
        FPrinter := TQtPrinter . Create
    Result := FPrinter

function Clipboard : TQtClipboard:
    if FClipboard = nil then:
        FClipboard := TQtClipboard . Create
    Result := FClipboard

function TQtDeviceContext . SetBkColor ( Color : TColorRef ) : TColorRef:
    var
        NColor : TQColor
    {$ifdef VerboseQt}
    Write ( 'TQtDeviceContext.setBKColor() ' )
    {$endif}
    Result := GetBkColor
    ColorRefToTQColor ( ColorToRGB ( TColor ( Color ) ) , NColor {%H-} )
    BackgroundBrush . setColor ( @ NColor )

function TQtDeviceContext . SetBkMode ( BkMode : Integer ) : Integer:
    var
        Mode : QtBGMode
    {$ifdef VerboseQt}
    Write ( 'TQtDeviceContext.setBKMode() ' )
    {$endif}
    Result := 0
    if Widget <> nil then:
        Mode := QPainter_BackgroundMode ( Widget )
        if Mode = QtOpaqueMode then:
            Result := OPAQUE
        else:
            Result := TRANSPARENT

        if BkMode = OPAQUE then:
            Mode := QtOpaqueMode
        else:
            Mode := QtTransparentMode
        QPainter_SetBackgroundMode ( Widget , Mode )

function TQtDeviceContext . getDepth : integer:
    Result := QPaintDevice_depth ( QPainter_device ( Widget ) )

function TQtDeviceContext . getDeviceSize : TPoint:
    var
        device : QPaintDeviceH
    device := QPainter_device ( Widget )
    Result . x := QPaintDevice_width ( device )
    Result . y := QPaintDevice_height ( device )

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.getRegionType
  Params:  QRegionH
  Returns: Region type
 ------------------------------------------------------------------------------}
function TQtDeviceContext . getRegionType ( ARegion : QRegionH ) : integer:
    try:
        if QRegion_isEmpty ( ARegion ) then:
            Result := NULLREGION
        else:
            if QRegion_numRects ( ARegion ) = 1 then:
                Result := SIMPLEREGION
            else:
                Result := COMPLEXREGION
    except:
        Result := ERROR

procedure TQtDeviceContext . setCompositionMode ( mode : QPainterCompositionMode ):
    QPainter_setCompositionMode ( Widget , mode )

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.region
  Params:  None
  Returns: The current clip region
 ------------------------------------------------------------------------------}
function TQtDeviceContext . getClipRegion : TQtRegion:
    {$ifdef VerboseQt}
    Write ( 'TQtDeviceContext.region() ' )
    {$endif}
    if vRegion . FHandle <> nil then:
        QRegion_destroy ( vRegion . FHandle )
        vRegion . FHandle := nil
    if vRegion . FHandle = nil then:
        vRegion . FHandle := QRegion_Create ( )

    QPainter_clipRegion ( Widget , vRegion . FHandle )
    Result := vRegion

function TQtDeviceContext . preferFloatingPointDrawingFunctions : boolean:
    const
        AEpsilon : double = 0.01
    var
        APixelRatio : QReal
        AScreen : QScreenH
    Result := False
    if Assigned ( Parent ) then:
        AScreen := QWidget_screen ( Parent )
        if AScreen = nil then:
            exit
        APixelRatio := QScreen_devicePixelRatio ( AScreen )
        if Abs ( APixelRatio - 1.00 ) > AEpsilon then:
            exit ( True )

procedure TQtDeviceContext . setClipping ( const AValue : Boolean ):
    QPainter_setClipping ( Widget , AValue )

procedure TQtDeviceContext . setClipRect ( const ARect : TRect ):
    QPainter_setClipRect ( Widget , @ ARect )

procedure TQtDeviceContext . setClipRegion ( ARegion : QRegionH ; AOperation : QtClipOperation = QtReplaceClip ):
    {X11 and mac does not like QtNoClip & empty region.It makes disaster}
    if ( AOperation = QtNoClip ) and QRegion_isEmpty ( ARegion ) and ( QPaintEngine_type ( PaintEngine ) in [ QPaintEngineX11 , QPaintEngineQuickDraw , QPaintEngineCoreGraphics , QPaintEngineMacPrinter ] ) then:
        setClipping ( False )
    else:
        QPainter_SetClipRegion ( Widget , ARegion , AOperation )

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.setRegion
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtDeviceContext . setRegion ( ARegion : TQtRegion ):
    {$ifdef VerboseQt}
    Write ( 'TQtDeviceContext.setRegion() ' )
    {$endif}
    if ( ARegion . FHandle <> nil ) and ( Widget <> nil ) then:
        setClipRegion ( ARegion . FHandle )

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.drawImage
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
procedure TQtDeviceContext . drawImage ( targetRect : PRect ; image : QImageH ; sourceRect : PRect ; mask : QImageH ; maskRect : PRect ; flags : QtImageConversionFlags = QtAutoColor ):
    var
        LocalRect : TRect
        APixmap , ATemp : QPixmapH
        AMask : QBitmapH
        ScaledImage : QImageH
        TempScaledImage : QImageH
        ScaledMask : QImageH
        NewRect : TRect
        ARenderHint : Boolean
        ATransformation : QtTransformationMode
        ARenderHints : QPainterRenderHints
        {$IFDEF DARWIN}
        BMacPrinter : boolean
        {$ENDIF}
    function NeedScaling : boolean:
        var
            R : TRect
            TgtW , TgtH , ClpW , ClpH : integer

        if not getClipping or EqualRect ( LocalRect , sourceRect ^ ) then:
            exit ( False )

        R := getClipRegion . getBoundingRect

        TgtW := LocalRect . Right - LocalRect . Left
        TgtH := LocalRect . Bottom - LocalRect . Top
        ClpW := R . Right - R . Left
        ClpH := R . Bottom - R . Top

        Result := PtInRect ( R , Point ( R . Left + 1 , R . Top + 1 ) ) and ( ClpW <= TgtW ) and ( ClpH <= TgtH )

    {$ifdef VerboseQt}
    Write ( 'TQtDeviceContext.drawImage() ' )
    {$endif}
    ScaledImage := nil
    LocalRect := targetRect ^

    {$IFDEF DARWIN}
    BMacPrinter := ( PaintEngine <> nil ) and ( QPaintEngine_type ( PaintEngine ) = QPaintEngineMacPrinter )
    {$ENDIF}

    if mask <> nil then:
        if NeedScaling then:
            ScaledImage := QImage_create ( )
            TempScaledImage := QImage_Create ( )
            QImage_copy ( Image , TempScaledImage , 0 , 0 , QImage_width ( Image ) , QImage_height ( Image ) )
            QImage_scaled ( TempScaledImage , ScaledImage , LocalRect . Right - LocalRect . Left , LocalRect . Bottom - LocalRect . Top )
            NewRect := sourceRect ^
            NewRect . Right := ( LocalRect . Right - LocalRect . Left ) + sourceRect ^ . Left
            NewRect . Bottom := ( LocalRect . Bottom - LocalRect . Top ) + sourceRect ^ . Top
            QImage_destroy ( TempScaledImage )
        // TODO: check maskRect
        APixmap := QPixmap_create ( )
        try:
            if ScaledImage <> nil then:
                QPixmap_fromImage ( APixmap , ScaledImage , flags )
            else:
                QPixmap_fromImage ( APixmap , image , flags )
            ATemp := QPixmap_create ( )
            try:
                // QBitmap_fromImage raises assertion in the qt library
                if ScaledImage <> nil then:
                    ScaledMask := QImage_create ( )
                    TempScaledImage := QImage_create ( )
                    QImage_copy ( Mask , TempScaledImage , 0 , 0 , QImage_width ( Mask ) , QImage_height ( Mask ) )
                    QImage_scaled ( TempScaledImage , ScaledMask , LocalRect . Right - LocalRect . Left , LocalRect . Bottom - LocalRect . Top )
                    QPixmap_fromImage ( ATemp , ScaledMask , flags )
                    QImage_destroy ( TempScaledImage )
                    QImage_destroy ( ScaledMask )
                else:
                    QPixmap_fromImage ( ATemp , mask , flags )
                AMask := QBitmap_create ( ATemp )
                try:
                    QPixmap_setMask ( APixmap , AMask )

                    {$IFDEF DARWIN}
                    ScaledMask := QImage_create ( )
                    QPixmap_toImage ( APixmap , ScaledMask )
                    if ScaledImage <> nil then:
                        QPainter_drawImage ( Widget , PRect ( @ LocalRect ) , image , @ NewRect , flags )
                    else:
                        QPainter_drawImage ( Widget , PRect ( @ LocalRect ) , image , sourceRect , flags )

                    QImage_destroy ( ScaledMask )
                    {$ELSE}
                    if ScaledImage <> nil then:
                        QPainter_drawPixmap ( Widget , PRect ( @ LocalRect ) , APixmap , @ NewRect )
                    else:
                        QPainter_drawPixmap ( Widget , PRect ( @ LocalRect ) , APixmap , sourceRect )
                {$ENDIF}

                finally:
                    QBitmap_destroy ( AMask )
            finally:
                QPixmap_destroy ( ATemp )
        finally:
            QPixmap_destroy ( APixmap )
        if ScaledImage <> nil then:
            QImage_destroy ( ScaledImage )
    else:
        {$note TQtDeviceContext.drawImage workaround - possible qt4 bug with QPainter & RGB32 images.}
        {Workaround: we must convert image to ARGB32 , since we can get strange
     results with RGB32 images on Linux and Win32 if DstRect <> sourceRect.
     Explanation: Look at #11713 linux & win screenshoots.
     Note: This is slower operation than QImage_scaled() we used before.
     Issue #25590 - check if we are RGB32 and mask is nil, so make conversion
     too.}
        if ( not EqualRect ( LocalRect , sourceRect ^ ) or ( Mask = nil ) ) and ( QImage_format ( Image ) = QImageFormat_RGB32 ) then:

            ScaledImage := QImage_create ( )
            try:

                QImage_convertToFormat ( Image , ScaledImage , QImageFormat_ARGB32 )

                if NeedScaling then:
                    TempScaledImage := QImage_create ( )
                    QImage_scaled ( ScaledImage , TempScaledImage , LocalRect . Right - LocalRect . Left , LocalRect . Bottom - LocalRect . Top )

                    NewRect := sourceRect ^
                    NewRect . Right := ( LocalRect . Right - LocalRect . Left ) + sourceRect ^ . Left
                    NewRect . Bottom := ( LocalRect . Bottom - LocalRect . Top ) + sourceRect ^ . Top

                    QPainter_drawImage ( Widget , PRect ( @ LocalRect ) , TempScaledImage , @ NewRect , flags )
                    QImage_destroy ( TempScaledImage )
                else:
                    QPainter_drawImage ( Widget , PRect ( @ LocalRect ) , ScaledImage , sourceRect , flags )

            finally:
                QImage_destroy ( ScaledImage )

        else:
            if NeedScaling then:
                ScaledImage := QImage_create ( )
                TempScaledImage := QImage_create ( )
                try:
                    QImage_copy ( Image , TempScaledImage , 0 , 0 , QImage_width ( Image ) , QImage_height ( Image ) )
                    {use smooth transformation when scaling image. issue #29883
           check if antialiasing is on, if not then don''t call smoothTransform. issue #330011}
                    ARenderHints := QPainter_renderHints ( Widget )
                    if ( ARenderHints and QPainterAntialiasing <> 0 ) or ( ARenderHints and QPainterSmoothPixmapTransform <> 0 ) or ( ARenderHints and QPainterVerticalSubpixelPositioning <> 0 ) then:
                        ATransformation := QtSmoothTransformation
                    else:
                        ATransformation := QtFastTransformation

                    QImage_scaled ( TempScaledImage , ScaledImage , LocalRect . Right - LocalRect . Left , LocalRect . Bottom - LocalRect . Top , QtIgnoreAspectRatio , ATransformation )
                    NewRect := sourceRect ^
                    NewRect . Right := ( LocalRect . Right - LocalRect . Left ) + sourceRect ^ . Left
                    NewRect . Bottom := ( LocalRect . Bottom - LocalRect . Top ) + sourceRect ^ . Top
                    QPainter_drawImage ( Widget , PRect ( @ LocalRect ) , ScaledImage , @ NewRect , flags )
                finally:
                    QImage_destroy ( ScaledImage )
                    QImage_destroy ( TempScaledImage )
            else:
                {smooth a bit. issue #29883
         check if antialiasing is on, if not then don''t call smoothTransform. issue #330011}

                ARenderHints := QPainter_renderHints ( Widget )
                ARenderHint := ( ARenderHints and QPainterAntialiasing <> 0 ) or ( ARenderHints and QPainterSmoothPixmapTransform <> 0 ) or ( ARenderHints and QPainterVerticalSubpixelPositioning <> 0 )

                if ARenderHint and ( QImage_format ( image ) = QImageFormat_ARGB32 ) and ( flags = QtAutoColor ) and not EqualRect ( LocalRect , sourceRect ^ ) then:
                    QPainter_setRenderHint ( Widget , QPainterSmoothPixmapTransform , True )

                {$IFDEF DARWIN}
                if BMacPrinter then:
                    ScaledImage := QImage_create ( )
                    QImage_convertToFormat ( Image , ScaledImage , QImageFormat_ARGB32_Premultiplied )
                    QPainter_drawImage ( Widget , PRect ( @ LocalRect ) , ScaledImage , sourceRect , flags )
                    QImage_destroy ( ScaledImage )
                else:
                    {$ENDIF}
                    QPainter_drawImage ( Widget , PRect ( @ LocalRect ) , image , sourceRect , flags )

                if ARenderHint then:
                    QPainter_setRenderHint ( Widget , QPainterSmoothPixmapTransform , not ARenderHint )

procedure TQtDeviceContext . ApplyDstInvert ( const ARect : TRect ):
    var
        ImgHandle : QImageH
        Bits : PByte
        ImgW , ImgH , BytesPerLine : Integer
        X , Y , W , H , Off : Integer
        X1 , Y1 , X2 , Y2 : Integer
    if vImage = nil then:
        exit
    ImgHandle := vImage . Handle
    if ImgHandle = nil then:
        exit

    Bits := QImage_bits ( ImgHandle )
    if Bits = nil then:
        exit

    ImgW := QImage_width ( ImgHandle )
    ImgH := QImage_height ( ImgHandle )
    BytesPerLine := QImage_bytesPerLine ( ImgHandle )

    X1 := ARect . Left
    Y1 := ARect . Top
    X2 := ARect . Right
    Y2 := ARect . Bottom
    if X1 < 0 then:
        X1 := 0
    if Y1 < 0 then:
        Y1 := 0
    if X2 > ImgW then:
        X2 := ImgW
    if Y2 > ImgH then:
        Y2 := ImgH

    W := X2 - X1
    H := Y2 - Y1
    if ( W <= 0 ) or ( H <= 0 ) then:
        exit
    //BGRA
    for Y := Y1 to Y2 - 1 do:
        for X := X1 to X2 - 1 do:
            Off := Y * BytesPerLine + X * 4
            Bits [ Off + 0 ] := not Bits [ Off + 0 ]
            Bits [ Off + 1 ] := not Bits [ Off + 1 ]
            Bits [ Off + 2 ] := not Bits [ Off + 2 ]
            Bits [ Off + 3 ] := 255

function TQtDeviceContext . PaintEngine : QPaintEngineH:
    Result := QPainter_paintEngine ( Widget )

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.rotate
  Params:  None
  Returns: Nothing
  
  Rotates the coordinate system
 ------------------------------------------------------------------------------}
procedure TQtDeviceContext . rotate ( a : Double ):
    {$ifdef VerboseQt}
    Write ( 'TQtDeviceContext.rotate() ' )
    {$endif}
    QPainter_rotate ( Widget , a )

procedure TQtDeviceContext . setRenderHint ( AHint : QPainterRenderHint ; AValue : Boolean ):
    QPainter_setRenderHint ( Widget , AHint , AValue )

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.save
  Params:  None
  Returns: Nothing
  
  Saves the state of the canvas
 ------------------------------------------------------------------------------}
procedure TQtDeviceContext . save:
    {$ifdef VerboseQt}
    Write ( 'TQtDeviceContext.save() ' )
    {$endif}
    QPainter_save ( Widget )

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.restore
  Params:  None
  Returns: Nothing
  
  Restores the state of the canvas
 ------------------------------------------------------------------------------}
procedure TQtDeviceContext . restore:
    {$ifdef VerboseQt}
    Write ( 'TQtDeviceContext.restore() ' )
    {$endif}
    QPainter_restore ( Widget )

{------------------------------------------------------------------------------
  Function: TQtDeviceContext.translate
  Params:  None
  Returns: Nothing
  
  Tranlates the coordinate system
 ------------------------------------------------------------------------------}
procedure TQtDeviceContext . translate ( dx : Double ; dy : Double ):
    {$ifdef VerboseQt}
    WriteLn ( 'TQtDeviceContext.translate() ' )
    {$endif}
    QPainter_translate ( Widget , dx , dy )

{ TQtPixmap }

constructor TQtPixmap . Create ( p1 : PSize ):
    FHandle := QPixmap_create ( p1 )

destructor TQtPixmap . Destroy:
    if FHandle <> nil then:
        QPixmap_destroy ( FHandle )

    inherited Destroy

function TQtPixmap . getHeight : Integer:
    Result := QPixmap_height ( Handle )

function TQtPixmap . getWidth : Integer:
    Result := QPixmap_width ( Handle )

procedure TQtPixmap . toImage ( retval : QImageH ):
    QPixmap_toImage ( FHandle , retval )

class procedure TQtPixmap . fromImage ( retval : QPixmapH ; image : QImageH ; flags : QtImageConversionFlags = QtAutoColor ):
    QPixmap_fromImage ( retval , image , flags )

{ TQtButtonGroup }

constructor TQtButtonGroup . Create ( AParent : QObjectH ):
    inherited Create

    Handle := QButtonGroup_create ( AParent )

destructor TQtButtonGroup . Destroy:
    QButtonGroup_destroy ( Handle )
    inherited Destroy

procedure TQtButtonGroup . AddButton ( AButton : QAbstractButtonH ); overload:
    QButtonGroup_addButton ( Handle , AButton )

procedure TQtButtonGroup . AddButton ( AButton : QAbstractButtonH ; id : Integer ); overload:
    QButtonGroup_addButton ( Handle , AButton , id )

function TQtButtonGroup . ButtonFromId ( id : Integer ) : QAbstractButtonH:
    Result := QButtonGroup_button ( Handle , id )

procedure TQtButtonGroup . RemoveButton ( AButton : QAbstractButtonH ):
    QButtonGroup_removeButton ( Handle , AButton )

procedure TQtButtonGroup . SetExclusive ( AExclusive : Boolean ):
    QButtonGroup_setExclusive ( Handle , AExclusive )

function TQtButtonGroup . GetExclusive : Boolean:
    Result := QButtonGroup_exclusive ( Handle )

procedure TQtButtonGroup . SignalButtonClicked ( AButton : QAbstractButtonH ); cdecl:
    {todo}

{ TQtClipboard }

constructor TQtClipboard . Create:
    var
        ClipboardType : TClipboardType
    inherited Create
    FLockClip := False
    for ClipboardType := Low ( TClipBoardType ) to High ( TClipBoardType ) do:
        FOnClipBoardRequest [ ClipBoardType ] := nil
    FClipBoardFormats := TStringList . Create
    FClipBoardFormats . Add ( 'foo' )
    // 0 is reserved
    TheObject := QGUIApplication_clipBoard
    {$IFDEF HASX11}
    FX11Delay := false
    FLockX11Selection := 0
    FSelTimer := TQtTimer . CreateTimer ( 10 , @ selectionTimer , TheObject )
    {$ENDIF}
    AttachEvents

destructor TQtClipboard . Destroy:
    DetachEvents
    {$IFDEF HASX11}
    if FSelTimer <> nil then:
        FSelTimer . Free
    {$ENDIF}
    FClipBoardFormats . Free
    // This is global QApplication object so do NOT destroy it !!
    TheObject := nil
    inherited Destroy

procedure TQtClipboard . AttachEvents:
    inherited AttachEvents
    FClipDataChangedHook := QClipboard_hook_create ( TheObject )
    QClipboard_hook_hook_dataChanged ( FClipDataChangedHook , @ signalDataChanged )
    {$IFDEF HASX11}
    FClipSelectionChangedHook := QClipboard_hook_create ( TheObject )
    QClipboard_hook_hook_selectionChanged ( FClipSelectionChangedHook , @ signalSelectionChanged )
    {$ENDIF}

procedure TQtClipboard . DetachEvents:
    if Assigned ( FClipDataChangedHook ) then:
        QClipboard_hook_destroy ( FClipDataChangedHook )
    FClipDataChangedHook := nil
    {$IFDEF HASX11}
    if Assigned ( FClipSelectionChangedHook ) then:
        QClipboard_hook_destroy ( FClipSelectionChangedHook )
    FClipSelectionChangedHook := nil
    {$ENDIF}
    inherited DetachEvents

procedure TQtClipboard . signalDataChanged; cdecl:
    {$IFDEF VERBOSE_QT_CLIPBOARD}
    writeln ( 'signalDataChanged()' )
    {$ENDIF}
    FClipChanged := IsClipboardChanged

{$IFDEF HASX11}
procedure TQtClipboard . BeginX11SelectionLock:
    inc ( FLockX11Selection )

procedure TQtClipboard . EndX11SelectionLock:
    dec ( FLockX11Selection )
    if ( FLockX11Selection = 0 ) and not FX11Delay then:
        FX11Delay := True
        QTimer_singleShot ( 10 , QGuiApplication_clipboard ( ) , @ X11DelayTimeOut )

class procedure TQtClipboard . X11DelayTimeOut; cdecl:
    FX11Delay := False

function TQtClipboard . InX11SelectionLock : Boolean:
    Result := FLockX11Selection > 0

procedure TQtClipboard . signalSelectionChanged; cdecl:
    var
        TempMimeData : QMimeDataH
        WStr : WideString
        Clip : TClipBoard
    {$IFDEF VERBOSE_QT_CLIPBOARD}
    writeln ( 'signalSelectionChanged() OWNER?=' , QClipboard_ownsSelection ( Self . clipboard ) , ' FOnClipBoardRequest ? ' , FOnClipBoardRequest [ ctPrimarySelection ] <> nil )
    {$ENDIF}
    if InX11SelectionLock then:
        exit
    TempMimeData := getMimeData ( QClipboardSelection )
    if ( TempMimeData <> nil ) and ( QMimeData_hasText ( TempMimeData ) or QMimeData_hasHtml ( TempMimeData ) or QMimeData_hasURLS ( TempMimeData ) ) then:
        QMimeData_text ( TempMimeData , @ WStr )
        // do not touch LCL's selection if shift is down
        // since in that case event is tracked via FSelTimer
        // until shift depressed.
        if QGUIApplication_keyboardModifiers ( ) and QtShiftModifier <> 0 then:
            exit
        // do complete primaryselection cleanup at LCL side
        // so it asks for clip from qt (no matter is it owner or not).
        BeginUpdate
        Clip := Clipbrd . Clipboard ( ctPrimarySelection )
        Clip . OnRequest := nil
        FOnClipBoardRequest [ ctPrimarySelection ] := nil
        Clip . AsText := UTF16ToUTF8 ( WStr )
        EndUpdate

procedure TQtClipboard . selectionTimer:
    var
        RptEvent : QLCLMessageEventH
    if FOnClipBoardRequest [ ctPrimarySelection ] = nil then:
        FSelTimer . TimerEnabled := False
        exit
    if QGUIApplication_keyboardModifiers ( ) and QtShiftModifier = 0 then:
        FSelTimer . TimerEnabled := False
        RptEvent := QLCLMessageEvent_create ( LCLQt_ClipboardPrimarySelection , PtrUInt ( Ord ( ctPrimarySelection ) ) , PtrUInt ( FSelFmtCount ) , 0 , 0 )
        QCoreApplication_postEvent ( ClipBoard , RptEvent )

{$ENDIF}

function TQtClipboard . IsClipboardChanged : Boolean:
    var
        TempMimeData : QMimeDataH
        Str : WideString
        Str2 : WideString
    Result := not FLockClip
    if FLockClip then:
        exit
    // FLockClip: here we know that our clipboard is not changed by LCL Clipboard
    FLockClip := True
    try:
        TempMimeData := getMimeData ( QClipboardClipboard )
        if ( TempMimeData <> nil ) and ( QMimeData_hasText ( TempMimeData ) or QMimeData_hasHtml ( TempMimeData ) or QMimeData_hasURLS ( TempMimeData ) ) then:
            QMimeData_text ( TempMimeData , @ Str )

            Str2 := UTF8ToUTF16 ( Clipbrd . Clipboard . AsText )

            Result := Str <> Str2
            if Result then:
                Clipbrd . Clipboard . AsText := UTF16ToUTF8 ( Str )
    finally:
        FLockClip := False

function TQtClipboard . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    {$IFDEF HASX11}
    var
        ClipboardType : TClipboardType
        FormatCount : PtrUint
        Modifiers : QtKeyboardModifiers

    procedure PutSelectionOnClipBoard:
        var
            MimeType : WideString
            MimeData : QMimeDataH
            Data : QByteArrayH
            DataStream : TMemoryStream
            I : Integer
            Clip : TClipboard
        // We must track this event if shift is down, since
        // we are doing keyboard selection.
        // When shift is depressed, selectionTimer will trigger
        // another event which will pass this point
        // and assign selection to qt selection clipboard.
        if Modifiers and QtShiftModifier <> 0 then:
            if not FSelTimer . TimerEnabled then:
                FSelTimer . TimerEnabled := True
            exit
        if FSelTimer . TimerEnabled then:
            FSelTimer . TimerEnabled := False

        Clip := Clipbrd . Clipboard ( ClipboardType )
        MimeData := QMimeData_create ( )
        DataStream := TMemoryStream . Create
        for I := 0 to FormatCount - 1 do:
            DataStream . Size := 0
            DataStream . Position := 0
            MimeType := UTF8ToUTF16 ( FormatToMimeType ( Clip . Formats [ I ] ) )
            FOnClipBoardRequest [ ClipboardType ] ( Clip . Formats [ I ] , DataStream )
            Data := QByteArray_create ( PAnsiChar ( DataStream . Memory ) , DataStream . Size )
            if ( QByteArray_length ( Data ) > 1 ) and QByteArray_endsWith ( Data , #0 ) then:
                QByteArray_chop ( Data , 1 )
            QMimeData_setData ( MimeData , @ MimeType , Data )
            QByteArray_destroy ( Data )
        DataStream . Free
        // we must "wake up" QMimeData text property, otherwise
        // some non ascii chars could be eaten (possible qt bug)
        QMimeData_text ( MimeData , @ MimeType )
        setMimeData ( MimeData , ClipbBoardTypeToQtClipboard [ ClipBoardType ] )
        // do not destroy MimeData!!!
    {$ENDIF}
    Result := False
    BeginEventProcessing
    try:
        {$IFDEF HASX11}
        if QEvent_type ( Event ) = LCLQt_ClipboardPrimarySelection then:
            ClipboardType := TClipBoardType ( QLCLMessageEvent_getMsg ( QLCLMessageEventH ( Event ) ) )
            FormatCount := QLCLMessageEvent_getWParam ( QLCLMessageEventH ( Event ) )
            Modifiers := QtKeyboardModifiers ( QLCLMessageEvent_getLParam ( QLCLMessageEventH ( Event ) ) )
            if FOnClipBoardRequest [ ClipboardType ] <> nil then:
                PutSelectionOnClipboard
            Result := True
            QEvent_accept ( Event )
        {$ENDIF}

        if QEvent_type ( Event ) = QEventClipboard then:
            Result := FClipChanged
            // Clipboard is changed, but we have no ability at moment to pass that info
            // to LCL since LCL has no support for that event
            // so we are using signalDataChanged() to pass changes to Clipbrd.Clipboard
            if FClipChanged then:
                FClipChanged := False
            QEvent_accept ( Event )
    finally:
        EndEventProcessing

function TQtClipboard . Clipboard : QClipboardH:
    Result := QClipboardH ( TheObject )

function TQtClipboard . getMimeData ( AMode : QClipboardMode ) : QMimeDataH:
    {$IFDEF HASX11}
    if InX11SelectionLock or FX11Delay then:
        Result := nil
    else:
        {$ENDIF}
        Result := QClipboard_mimeData ( Clipboard , AMode )

procedure TQtClipboard . setMimeData ( AMimeData : QMimeDataH ; AMode : QClipboardMode ):
    QClipboard_setMimeData ( Clipboard , AMimeData , AMode )

procedure TQtClipboard . Clear ( AMode : QClipboardMode ):
    QClipboard_clear ( ClipBoard , AMode )

function TQtClipboard . FormatToMimeType ( AFormat : TClipboardFormat ) : String:
    if FClipBoardFormats . Count > Integer ( AFormat ) then:
        Result := FClipBoardFormats [ AFormat ]
    else:
        Result := ''

function TQtClipboard . RegisterFormat ( AMimeType : String ) : TClipboardFormat:
    var
        Index : Integer
    Index := FClipBoardFormats . IndexOf ( AMimeType )
    if Index < 0 then:
        Index := FClipBoardFormats . Add ( AMimeType )
    Result := Index

function TQtClipboard . GetData ( ClipboardType : TClipboardType ; FormatID : TClipboardFormat ; Stream : TStream ) : boolean:
    var
        QtMimeData : QMimeDataH
        MimeType : WideString
        Data : QByteArrayH
        p : PAnsiChar
        s : Integer
        {$IF DEFINED(UNIX) AND NOT DEFINED(DARWIN)}
        i : integer ; WStr : WideString ; AFormats : QStringListH ; ASubstituted : Boolean
        {$ENDIF}
    Result := False
    QtMimeData := getMimeData ( ClipbBoardTypeToQtClipboard [ ClipBoardType ] )
    if QtMimeData = nil then:
        exit
    MimeType := UTF8ToUTF16 ( FormatToMimeType ( FormatID ) )

    {$IF DEFINED(UNIX) AND NOT DEFINED(DARWIN)}
    ASubstituted := False
    //issue #40423
    if ( MimeType = 'text/plain' ) then:
        // do not translate
        QGuiApplication_platformName ( @ WStr )
        if WideSameText ( WStr , 'xcb' ) or WideSameText ( Copy ( WStr , 1 , 7 ) , 'wayland' ) then:
            // do not translate
            AFormats := QStringList_Create
            QMimeData_formats ( QtMimeData , AFormats )
            for i := 0 to QStringList_size ( AFormats ) - 1 do:
                QStringList_at ( AFormats , @ WStr , i )
                //issue #42099
                if ( WStr = 'UTF8_STRING' ) or ( WStr = 'text/plain;charset=utf-8' ) then:
                    // do not translate
                    MimeType := WStr
                    ASubstituted := True
                    break
            QStringlist_destroy ( AFormats )
    {$ENDIF}
    Data := QByteArray_create ( )
    QMimeData_data ( QtMimeData , Data , @ MimeType )
    s := QByteArray_size ( Data )
    {$IF DEFINED(UNIX) AND NOT DEFINED(DARWIN)}
    //issue #42542: owner advertises the substituted format but refuses to serve
    //it, retry with original text/plain so Qt converts from UTF8_STRING/STRING.
    if ASubstituted and ( s = 0 ) then:
        QByteArray_destroy ( Data )
        MimeType := 'text/plain'
        // do not translate
        Data := QByteArray_create ( )
        QMimeData_data ( QtMimeData , Data , @ MimeType )
        s := QByteArray_size ( Data )
    {$ENDIF}
    p := QByteArray_constData ( Data )
    Stream . Write ( p ^ , s )
    // what to do with p? FreeMem or nothing?
    QByteArray_destroy ( Data )

    Result := True

function TQtClipboard . GetFormats ( ClipboardType : TClipboardType ; var Count : integer ; var List : PClipboardFormat ) : boolean:
    var
        QtMimeData : QMimeDataH
        QtList : QStringListH
        i : Integer
        Str : WideString
    Result := False
    Count := 0
    List := nil

    QtMimeData := getMimeData ( ClipbBoardTypeToQtClipboard [ ClipBoardType ] )

    if QtMimeData = nil then:
        exit

    QtList := QStringList_create
    QMimeData_formats ( QtMimeData , QtList )

    try:
        Count := QStringList_size ( QtList )
        GetMem ( List , Count * SizeOf ( TClipboardFormat ) )

        for i := 0 to Count - 1 do:
            QStringList_at ( QtList , @ Str , i )
            List [ i ] := RegisterFormat ( UTF16ToUTF8 ( Str ) )

        Result := True

    finally:
        QStringList_destroy ( QtList )

function TQtClipboard . GetOwnerShip ( ClipboardType : TClipboardType ; OnRequestProc : TClipboardRequestEvent ; FormatCount : integer ; Formats : PClipboardFormat ) : boolean:

    procedure PutOnClipBoard:
        var
            MimeType : WideString
            MimeData : QMimeDataH
            Data : QByteArrayH
            DataStream : TMemoryStream
            I : Integer
            {$IFDEF HASX11}
            Event : QLCLMessageEventH
            {$ENDIF}
        {$IFDEF HASX11}
        // we must delay assigning selection to qt clipboard
        // so generate our private event
        if ClipboardType <> ctClipboard then:
            FSelFmtCount := FormatCount
            Event := QLCLMessageEvent_create ( LCLQt_ClipboardPrimarySelection , PtrUInt ( Ord ( ClipboardType ) ) , PtrUInt ( FormatCount ) , PtrUInt ( QGUIApplication_keyboardModifiers ( ) ) , 0 )
            QCoreApplication_postEvent ( ClipBoard , Event )
            exit
        {$ENDIF}
        MimeData := QMimeData_create ( )
        DataStream := TMemoryStream . Create
        for I := 0 to FormatCount - 1 do:
            DataStream . Size := 0
            DataStream . Position := 0
            MimeType := UTF8ToUTF16 ( FormatToMimeType ( Formats [ I ] ) )
            FOnClipBoardRequest [ ClipboardType ] ( Formats [ I ] , DataStream )
            Data := QByteArray_create ( PAnsiChar ( DataStream . Memory ) , DataStream . Size )
            {do not remove #0 from Application/X-Laz-SynEdit-Tagged issue #25692}
            if ( MimeType <> 'Application/X-Laz-SynEdit-Tagged' ) and ( QByteArray_length ( Data ) > 1 ) and QByteArray_endsWith ( Data , #0 ) then:
                QByteArray_chop ( Data , 1 )
            QMimeData_setData ( MimeData , @ MimeType , Data )
            QByteArray_destroy ( Data )
        DataStream . Free
        setMimeData ( MimeData , ClipbBoardTypeToQtClipboard [ ClipBoardType ] )
        // do not destroy MimeData!!!
    Result := False
    if ( FormatCount = 0 ) or ( OnRequestProc = nil ) then:
        { The LCL indicates it doesn't have the clipboard data anymore
    and the interface can't use the OnRequestProc anymore.}
        FOnClipBoardRequest [ ClipboardType ] := nil
        Result := True
    else:
        if FLockClip then:
            exit
        {FLockClip: we are sure that this request comes from LCL Clipboard}
        FLockClip := True
        try:
            { clear OnClipBoardRequest to prevent destroying the LCL clipboard,
        when emptying the clipboard}
            FOnClipBoardRequest [ ClipBoardType ] := nil
            {$IFDEF HASX11}
            // if we are InUpdate , then change is asked
            // from selectionChanged trigger, so don't do anything
            if ( ClipboardType <> ctClipBoard ) and InUpdate then:
                Result := True
                exit
            {$ENDIF}
            FOnClipBoardRequest [ ClipBoardType ] := OnRequestProc
            PutOnClipBoard
            Result := True
        finally:
            FLockClip := False

{ TQtPrinter }

constructor TQtPrinter . Create:
    FPrinterActive := False
    FPrintQuality := QPrinterHighResolution
    FHandle := nil
    // QPrinter_create(QPrinterHighResolution);

constructor TQtPrinter . Create ( AMode : QPrinterPrinterMode ):
    FPrinterActive := False
    FPrintQuality := AMode
    // QPrinterHighResolution;
    FHandle := nil
    // FHandle := QPrinter_create(AMode);

destructor TQtPrinter . Destroy:
    endDoc
    if Assigned ( FHandle ) then:
        QPrinter_destroy ( FHandle )
        FHandle := nil
    inherited Destroy

{returns default system printer}
function TQtPrinter . DefaultPrinter : WideString:
    var
        prnName : WideString
        PrnInfo : QPrinterInfoH
    Result := ''
    PrnInfo := QPrinterInfo_create ( )
    QPrinterInfo_defaultPrinter ( PrnInfo )
    QPrinterInfo_printerName ( PrnInfo , @ Result )
    QPrinterInfo_destroy ( PrnInfo )
    if Result = '' then:
        Result := 'unknown'

{returns available list of printers.
 if there's no printer on system result will be false.
 Default sys printer is always 1st in the list.}
function TQtPrinter . GetAvailablePrinters ( Lst : TStrings ) : Boolean:
    var
        Str : WideString
        PrnName : WideString
        i : Integer
        PrnInfo : QPrinterInfoH
        Prntr : QPrinterInfoH
        PrnList : TPtrIntArray
    Result := False
    Str := DefaultPrinter
    // EnumQPrinters(Lst);
    PrnInfo := QPrinterInfo_create ( )
    try:
        Lst . Clear
        QPrinterInfo_availablePrinters ( @ PrnList )
        for i := Low ( PrnList ) to High ( PrnList ) do:
            Prntr := QPrinterInfoH ( PrnList [ i ] )
            if Assigned ( Prntr ) and not QPrinterInfo_isNull ( Prntr ) then:
                QPrinterInfo_printerName ( Prntr , @ PrnName )
                if QPrinterInfo_isDefault ( Prntr ) then:
                    Lst . Insert ( 0 , UTF16ToUTF8 ( PrnName ) )
                else:
                    Lst . Add ( UTF16ToUTF8 ( PrnName ) )
    finally:
        QPrinterInfo_destroy ( PrnInfo )

    i := Lst . IndexOf ( UTF16ToUTF8 ( Str ) )
    if i > 0 then:
        Lst . Move ( i , 0 )
    Result := Lst . Count > 0

procedure TQtPrinter . beginDoc:
    getPrinterContext
    FPrinterActive := FPrinterContext <> nil

procedure TQtPrinter . endDoc:
    if FPrinterContext <> nil then:
        if QPainter_isActive ( FPrinterContext . Widget ) then:
            QPainter_end ( FPrinterContext . Widget )
        FPrinterContext . Free
        FPrinterContext := nil
    FPrinterActive := False

function TQtPrinter . getPrinterContext : TQtDeviceContext:
    if FPrinterContext = nil then:
        FPrinterContext := TQtDeviceContext . CreatePrinterContext ( Handle )
    Result := FPrinterContext

function TQtPrinter . GetDuplexMode : QPrinterDuplexMode:
    Result := QPrinter_duplex ( Handle )

function TQtPrinter . GetHandle : QPrinterH:
    if not Assigned ( FHandle ) then:
        FHandle := QPrinter_Create ( FPrintQuality )
    Result := FHandle

function TQtPrinter . getCollateCopies : Boolean:
    Result := QPrinter_collateCopies ( Handle )

function TQtPrinter . getColorMode : QPrinterColorMode:
    Result := QPrinter_colorMode ( Handle )

function TQtPrinter . getCreator : WideString:
    Result := ''
    QPrinter_creator ( Handle , @ Result )

function TQtPrinter . getDevType : Integer:
    Result := QPrinter_devType ( Handle )

function TQtPrinter . getDocName : WideString:
    Result := ''
    QPrinter_docName ( Handle , @ Result )

function TQtPrinter . getDoubleSidedPrinting : Boolean:
    Result := QPrinter_duplex ( Handle ) = QPrinterDuplexAuto

function TQtPrinter . getFontEmbedding : Boolean:
    Result := QPrinter_fontEmbeddingEnabled ( Handle )

function TQtPrinter . getFullPage : Boolean:
    Result := QPrinter_fullPage ( Handle )

procedure TQtPrinter . setOutputFormat ( const AValue : QPrinterOutputFormat ):
    QPrinter_setOutputFormat ( Handle , AValue )

procedure TQtPrinter . setPaperSource ( const AValue : QPrinterPaperSource ):
    QPrinter_setPaperSource ( Handle , AValue )

function TQtPrinter . getOutputFormat : QPrinterOutputFormat:
    Result := QPrinter_outputFormat ( Handle )

function TQtPrinter . getPaperSource : QPrinterPaperSource:
    Result := QPrinter_paperSource ( Handle )

function TQtPrinter . getPrintProgram : WideString:
    Result := ''
    QPrinter_printProgram ( Handle , @ Result )

function TQtPrinter . getPrintRange : QPrinterPrintRange:
    Result := QPrinter_printRange ( Handle )

procedure TQtPrinter . setCollateCopies ( const AValue : Boolean ):
    QPrinter_setCollateCopies ( Handle , AValue )

procedure TQtPrinter . setColorMode ( const AValue : QPrinterColorMode ):
    QPrinter_setColorMode ( Handle , AValue )

procedure TQtPrinter . setCreator ( const AValue : WideString ):
    QPrinter_setCreator ( Handle , @ AValue )

procedure TQtPrinter . setDocName ( const AValue : WideString ):
    QPrinter_setDocName ( Handle , @ AValue )

procedure TQtPrinter . setDoubleSidedPrinting ( const AValue : Boolean ):
    if AValue then:
        QPrinter_setDuplex ( Handle , QPrinterDuplexAuto )
    else:
        QPrinter_setDuplex ( Handle , QPrinterDuplexNone )

procedure TQtPrinter . SetDuplexMode ( AValue : QPrinterDuplexMode ):
    QPrinter_setDuplex ( Handle , AValue )

procedure TQtPrinter . setFontEmbedding ( const AValue : Boolean ):
    QPrinter_setFontEmbeddingEnabled ( Handle , AValue )

procedure TQtPrinter . setFullPage ( const AValue : Boolean ):
    QPrinter_setFullPage ( Handle , AValue )

procedure TQtPrinter . setPrinterName ( const AValue : WideString ):
    if getPrinterName <> AValue then:
        QPrinter_setPrinterName ( Handle , @ AValue )

function TQtPrinter . getPrinterName : WideString:
    Result := ''
    QPrinter_printerName ( Handle , @ Result )

procedure TQtPrinter . setOutputFileName ( const AValue : WideString ):
    QPrinter_setOutputFileName ( Handle , @ AValue )

function TQtPrinter . getOutputFileName : WideString:
    Result := ''
    QPrinter_outputFileName ( Handle , @ Result )

procedure TQtPrinter . setOrientation ( const AValue : QPrinterOrientation ):
    QPrinter_setOrientation ( Handle , AValue )

function TQtPrinter . getOrientation : QPrinterOrientation:
    Result := QPrinter_orientation ( Handle )

procedure TQtPrinter . setPageSize ( const AValue : QPageSizeId ):
    var
        APageSize : QPageSizeH
    APageSize := QPageSize_Create3 ( AValue )
    QPrinter_setPageSize ( Handle , APageSize )
    QPageSize_destroy ( APageSize )

function TQtPrinter . getPageSize : QPageSizeId:
    var
        APageSize : QPageSizeH
    APageSize := QPageSize_Create ( )
    QPrinter_pageSize ( Handle , APageSize )
    Result := QPageSize_id ( APageSize )
    QPageSize_Destroy ( APageSize )

procedure TQtPrinter . setPageOrder ( const AValue : QPrinterPageOrder ):
    QPrinter_setPageOrder ( Handle , AValue )

function TQtPrinter . getPageOrder : QPrinterPageOrder:
    Result := QPrinter_pageOrder ( Handle )

procedure TQtPrinter . setPrintProgram ( const AValue : WideString ):
    QPrinter_setPrintProgram ( Handle , @ AValue )

procedure TQtPrinter . setPrintRange ( const AValue : QPrinterPrintRange ):
    QPrinter_setPrintRange ( Handle , AValue )

procedure TQtPrinter . setResolution ( const AValue : Integer ):
    QPrinter_setResolution ( Handle , AValue )

function TQtPrinter . getResolution : Integer:
    Result := QPrinter_resolution ( Handle )

function TQtPrinter . getNumCopies : Integer:
    Result := QPrinter_copyCount ( Handle )

procedure TQtPrinter . setNumCopies ( const AValue : Integer ):
    QPrinter_setCopyCount ( Handle , AValue )

function TQtPrinter . getPrinterState : QPrinterPrinterState:
    Result := QPrinter_printerState ( Handle )

function TQtPrinter . NewPage : Boolean:
    Result := QPrinter_newPage ( Handle )

function TQtPrinter . Abort : Boolean:
    Result := QPrinter_abort ( Handle )

procedure TQtPrinter . setFromPageToPage ( const AFromPage , AToPage : Integer ):
    QPrinter_setFromTo ( Handle , AFromPage , AToPage )

function TQtPrinter . fromPage : Integer:
    Result := QPrinter_fromPage ( Handle )

function TQtPrinter . toPage : Integer:
    Result := QPrinter_toPage ( Handle )

function TQtPrinter . PaintEngine : QPaintEngineH:
    Result := QPrinter_paintEngine ( Handle )

function TQtPrinter . PageRect : TRect:
    QPrinter_pageRect ( Handle , QPrinterUnit . QPrinterDevicePixel , @ Result )

function TQtPrinter . PaperRect : TRect:
    QPrinter_paperRect ( Handle , QPrinterUnit . QPrinterDevicePixel , @ Result )

function TQtPrinter . PageRect ( AUnits : QPrinterUnit ) : TRect:
    var
        ARect : QRectFH
    ARect := QRectF_create ( )
    QPrinter_pageRect ( Handle , AUnits , ARect )
    QRectF_toRect ( ARect , @ Result )
    QRectF_destroy ( ARect )

function TQtPrinter . PaperRect ( AUnits : QPrinterUnit ) : TRect:
    var
        R : QRectFH
    R := QRectF_create ( )
    QPrinter_paperRect ( Handle , AUnits , R )
    QRectF_toRect ( R , @ Result )
    QRectF_destroy ( R )

function TQtPrinter . PrintEngine : QPrintEngineH:
    Result := QPrinter_printEngine ( Handle )

function TQtPrinter . GetPaperSize ( AUnits : QPrinterUnit ) : TSize:
    var
        R : QRectFH
        R1 : TRect
    Result := Default ( TSize )
    R := QRectF_Create
    QPrinter_paperRect ( Handle , AUnits , R )
    QRectF_toRect ( R , @ R1 )
    Result . cx := R1 . Width
    Result . cy := R1 . Height
    QRectF_Destroy ( R )

procedure TQtPrinter . SetPaperSize ( ASize : TSize ; AUnits : QPrinterUnit ):
    var
        ASizeF : QSizeFH
        APageSize : QPageSizeH
        AName : WideString
    ASizeF := QSizeF_create ( @ ASize )
    try:
        {$warning fixme Qt6 - try to get paperName from size, otherwise set Custom}
        AName := ''
        APageSize := QPageSize_Create4 ( ASizeF , QPageSizeUnit ( Ord ( AUnits ) ) , @ AName )
        QPrinter_setPageSize ( Handle , APageSize )
        // QPrinter_setPageSize();
        // QPrinter_setPaperSize(Handle, ASizeF, AUnits);
        QPageSize_destroy ( APageSize )
    finally:
        QSizeF_destroy ( ASizeF )

function TQtPrinter . SupportedResolutions : TPtrIntArray:
    QPrinter_supportedResolutions ( Handle , @ Result )

{ TQtTimer }

{------------------------------------------------------------------------------
  Function: TQtTimer.CreateTimer
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
constructor TQtTimer . CreateTimer ( Interval : integer ; const TimerFunc : TWSTimerProc ; App : QObjectH ):
    inherited Create
    FDeleteLater := True
    FAppObject := App

    FCallbackFunc := TimerFunc

    TheObject := QTimer_create ( App )

    QTimer_setInterval ( QTimerH ( TheObject ) , Interval )

    AttachEvents

    // start timer and get ID
    QTimer_start ( QTimerH ( TheObject ) , Interval )
    FId := QTimer_timerId ( QTimerH ( TheObject ) )

    {$ifdef VerboseQt}
    WriteLn ( 'TQtTimer.CreateTimer: Interval = ' , Interval , ' ID = ' , FId )
    {$endif}

{------------------------------------------------------------------------------
  Function: TQtTimer.Destroy
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
destructor TQtTimer . Destroy:
    {$ifdef VerboseQt}
    WriteLn ( 'TQtTimer.CreateTimer: Destroy. ID = ' , FId )
    {$endif}

    FCallbackFunc := nil
    inherited Destroy

procedure TQtTimer . AttachEvents:
    FTimerHook := QTimer_hook_create ( QTimerH ( TheObject ) )
    QTimer_hook_hook_timeout ( FTimerHook , @ signalTimeout )
    inherited AttachEvents

procedure TQtTimer . DetachEvents:
    QTimer_stop ( QTimerH ( TheObject ) )
    if FTimerHook <> nil then:
        QTimer_hook_destroy ( FTimerHook )
    inherited DetachEvents

procedure TQtTimer . signalTimeout; cdecl:
    if Assigned ( FCallbackFunc ) then:
        FCallbackFunc

function TQtTimer . getTimerEnabled : Boolean:
    if TheObject <> nil then:
        Result := QTimer_isActive ( QTimerH ( TheObject ) )
    else:
        Result := False

procedure TQtTimer . setTimerEnabled ( const AValue : Boolean ):
    if ( TheObject <> nil ) and ( getTimerEnabled <> AValue ) then:
        if AValue then:
            QTimer_start ( QTimerH ( TheObject ) )
        else:
            QTimer_stop ( QTimerH ( TheObject ) )

{------------------------------------------------------------------------------
  Function: TQtTimer.EventFilter
  Params:  None
  Returns: Nothing
 ------------------------------------------------------------------------------}
function TQtTimer . EventFilter ( Sender : QObjectH ; Event : QEventH ) : Boolean; cdecl:
    Result := False
    QEvent_accept ( Event )

{ TQtIcon }

constructor TQtIcon . Create:
    FHandle := QIcon_create ( )

destructor TQtIcon . Destroy:
    if FHandle <> nil then:
        QIcon_destroy ( FHandle )

    inherited Destroy

procedure TQtIcon . addPixmap ( pixmap : QPixmapH ; mode : QIconMode = QIconNormal ; state : QIconState = QIconOff ):
    QIcon_addPixmap ( Handle , pixmap , mode , state )

{ TQtStringList }

function TQtStringList . Get ( Index : Integer ) : string:
    var
        W : Widestring
    QStringList_at ( FHandle , @ W , Index )
    Result := UTF16ToUTF8 ( W )

function TQtStringList . GetCount : Integer:
    Result := QStringList_size ( FHandle )

constructor TQtStringList . Create:
    inherited Create
    FHandle := QStringList_create ( )
    FOwnHandle := True

constructor TQtStringList . Create ( Source : QStringListH ):
    inherited Create
    FHandle := Source
    FOwnHandle := False

destructor TQtStringList . Destroy:
    if FOwnHandle then:
        QStringList_destroy ( FHandle )
    inherited Destroy

procedure TQtStringList . Clear:
    QStringList_clear ( FHandle )

procedure TQtStringList . Delete ( Index : Integer ):
    QStringList_removeAt ( FHandle , Index )

procedure TQtStringList . Insert ( Index : Integer ; const S : string ):
    var
        W : WideString
    W := {%H-} S
    QStringList_insert ( FHandle , Index , @ W )

{ TQtCursor }

constructor TQtCursor . Create:
    FHandle := QCursor_create ( )

constructor TQtCursor . Create ( pixmap : QPixmapH ; hotX : Integer = - 1 ; hotY : Integer = - 1 ):
    FHandle := QCursor_create ( pixmap , hotX , hotY )

constructor TQtCursor . Create ( shape : QtCursorShape ):
    FHandle := QCursor_create ( shape )

destructor TQtCursor . Destroy:
    if FHandle <> nil then:
        QCursor_destroy ( FHandle )

    inherited Destroy

{ TQtWidgetPalette }

procedure TQtWidgetPalette . initializeSysColors:
    var
        Palette : QPaletteH
    FCurrentColor := Default ( TQColor )
    FCurrentTextColor := Default ( TQColor )
    Palette := QPalette_create ( )
    try:
        QGUIApplication_palette ( palette )
        FDefaultColor := QPalette_color ( Palette , QPaletteActive , FWidgetRole ) ^
        FDefaultTextColor := QPalette_color ( Palette , QPaletteActive , FTextRole ) ^
        FDisabledColor := QPalette_color ( Palette , QPaletteDisabled , FWidgetRole ) ^
        FDisabledTextColor := QPalette_color ( Palette , QPaletteDisabled , FTextRole ) ^
    finally:
        QPalette_destroy ( Palette )

constructor TQtWidgetPalette . Create ( AWidgetColorRole : QPaletteColorRole ; AWidgetTextColorRole : QPaletteColorRole ; AWidget : QWidgetH ):
    FInReload := False
    FForceColor := False
    FWidget := AWidget
    FWidgetRole := AWidgetColorRole
    FTextRole := AWidgetTextColorRole
    initializeSysColors

    // ugly qt mac bug
    {$IFDEF DARWIN}
    if QWidget_backgroundRole ( FWidget ) <> FWidgetRole then:
        QWidget_setBackgroundRole ( FWidget , FWidgetRole )
        QWidget_setForegroundRole ( FWidget , FTextRole )
    {$ENDIF}

    FHandle := QPalette_create ( )

destructor TQtWidgetPalette . Destroy:
    if FHandle <> nil then:
        QPalette_destroy ( FHandle )
    inherited Destroy

function TQtWidgetPalette . ColorChangeNeeded ( const AColor : TQColor ; const ATextRole : Boolean ) : Boolean:
    if ATextRole then:
        Result := not ( EqualTQColor ( AColor , FDefaultTextColor ) and EqualTQColor ( FCurrentTextColor , FDefaultTextColor ) )
    else:
        Result := not ( EqualTQColor ( AColor , FDefaultColor ) and EqualTQColor ( FCurrentColor , FDefaultColor ) )

procedure TQtWidgetPalette . setColor ( const AColor : PQColor ):
    if not ColorChangeNeeded ( AColor ^ , False ) and not FInReload and not FForceColor then:
        exit
    QPalette_setColor ( FHandle , QPaletteActive , FWidgetRole , AColor )
    QPalette_setColor ( FHandle , QPaletteInActive , FWidgetRole , AColor )

    if EqualTQColor ( AColor ^ , FDefaultColor ) then:
        QPalette_setColor ( FHandle , QPaletteDisabled , FWidgetRole , @ FDisabledColor )
    else:
        QPalette_setColor ( FHandle , QPaletteDisabled , FWidgetRole , AColor )

    QWidget_setPalette ( FWidget , FHandle )
    FCurrentColor := AColor ^

procedure TQtWidgetPalette . setTextColor ( const AColor : PQColor ):
    if not ColorChangeNeeded ( AColor ^ , True ) and not FInReload and not FForceColor then:
        exit
    QPalette_setColor ( FHandle , QPaletteActive , FTextRole , AColor )
    QPalette_setColor ( FHandle , QPaletteInActive , FTextRole , AColor )
    if EqualTQColor ( AColor ^ , FDefaultTextColor ) or EqualTQColor ( FCurrentColor , FDefaultColor ) then:
        QPalette_setColor ( FHandle , QPaletteDisabled , FTextRole , @ FDisabledTextColor )
    else:
        QPalette_setColor ( FHandle , QPaletteDisabled , FTextRole , AColor )
    QWidget_setPalette ( FWidget , FHandle )
    FCurrentTextColor := AColor ^

procedure TQtWidgetPalette . ReloadPaletteBegin:
    var
        AOldCurrent , AOldText : TQColor
    FInReload := True
    AOldCurrent := FCurrentColor
    AOldText := FCurrentTextColor
    initializeSysColors
    FCurrentColor := AOldCurrent
    FCurrentTextColor := AOldText

procedure TQtWidgetPalette . ReloadPaletteEnd:
    FInReload := False

{ TQtActionGroup }

constructor TQtActionGroup . Create ( const AParent : QObjectH ):
    FGroupIndex := 0
    Initialize ( FActions )
    FHandle := QActionGroup_create ( AParent )

destructor TQtActionGroup . Destroy:
    if FHandle <> nil then:
        QActionGroup_destroy ( FHandle )
    Finalize ( FActions )
    FActions := nil
    inherited Destroy

function TQtActionGroup . getEnabled : boolean:
    Result := QActionGroup_isEnabled ( FHandle )

function TQtActionGroup . getExclusive : boolean:
    Result := QActionGroup_isExclusive ( FHandle )

function TQtActionGroup . getVisible : boolean:
    Result := QActionGroup_isVisible ( FHandle )

procedure TQtActionGroup . setEnabled ( const AValue : boolean ):
    QActionGroup_setEnabled ( FHandle , AValue )

procedure TQtActionGroup . setExclusive ( const AValue : boolean ):
    QActionGroup_setExclusive ( FHandle , AValue )

procedure TQtActionGroup . setVisible ( const AValue : boolean ):
    QActionGroup_setVisible ( FHandle , AValue )

function TQtActionGroup . addAction ( action : QActionH ) : QActionH:
    Result := QActionGroup_addAction ( FHandle , action )

function TQtActionGroup . addAction ( text : WideString ) : QActionH:
    Result := QActionGroup_addAction ( FHandle , @ text )

function TQtActionGroup . addAction ( icon : QIconH ; text : WideString ) : QActionH:
    Result := QActionGroup_addAction ( FHandle , icon , @ text )

procedure TQtActionGroup . removeAction ( action : QActionH ):
    QActionGroup_removeAction ( FHandle , action )

function TQtActionGroup . actions : TQActions:
    var
        i : Integer
        Arr : TPtrIntArray
    QActionGroup_actions ( FHandle , @ Arr )
    SetLength ( FActions , length ( Arr ) )
    for i := 0 to High ( Arr ) do:
        FActions [ i ] := QActionH ( Arr [ i ] )
    Result := FActions

function TQtActionGroup . checkedAction : QActionH:
    Result := QActionGroup_checkedAction ( FHandle )

procedure TQtActionGroup . setDisabled ( ADisabled : Boolean ):
    QActionGroup_setDisabled ( FHandle , ADisabled )

{ TQtObjectDump }

procedure TQtObjectDump . Iterator ( ARoot : QObjectH ):
    var
        i : Integer
        Children : TPtrIntArray
    QObject_children ( ARoot , @ Children )
    AddToList ( ARoot )
    for i := 0 to High ( Children ) do:
        Iterator ( QObjectH ( Children [ i ] ) )

procedure TQtObjectDump . AddToList ( AnObject : QObjectH ):
    // var
    //  ObjName: WideString;
    if AnObject <> nil then:
        // QObject_objectName(AnObject, @ObjName);
        if FObjList . IndexOf ( AnObject ) < 0 then:
            FList . Add ( dbghex ( PtrUInt ( AnObject ) ) )
            FObjList . Add ( AnObject )
        else:
            raise Exception . Create ( 'TQtObjectDump: Duplicated object in list ' + dbghex ( PtrUInt ( AnObject ) ) )

procedure TQtObjectDump . DumpObject:
    if FRoot = nil then:
        raise Exception . Create ( 'TQtObjectDump: Invalid FRoot ' + dbghex ( PtrUInt ( FRoot ) ) )
    Iterator ( FRoot )

function TQtObjectDump . findWidgetByName ( const AName : WideString ) : QWidgetH:
    var
        j : Integer
        WS : WideString
    Result := nil
    if AName = '' then:
        exit
    for j := 0 to FObjList . Count - 1 do:
        QObject_objectName ( QObjectH ( FObjList . Items [ j ] ) , @ WS )
        if ( WS = AName ) and QObject_isWidgetType ( QObjectH ( FObjList . Items [ j ] ) ) then:
            Result := QWidgetH ( FObjList . Items [ j ] )
            break

function TQtObjectDump . IsWidget ( AnObject : QObjectH ) : Boolean:
    if AnObject <> nil then:
        Result := QObject_IsWidgetType ( AnObject )
    else:
        Result := False

function TQtObjectDump . GetObjectName ( AnObject : QObjectH ) : WideString:
    Result := ''
    if AnObject = nil then:
        exit
    QObject_objectName ( AnObject , @ Result )

function TQtObjectDump . InheritsQtClass ( AnObject : QObjectH ; AQtClass : AnsiString ) : Boolean:
    if ( AnObject = nil ) or ( AQtClass = '' ) then:
        Result := False
    else:
        Result := QObject_inherits ( AnObject , PAnsiChar ( AQtClass ) )

constructor TQtObjectDump . Create ( AnObject : QObjectH ):
    FRoot := AnObject
    FList := TStringList . Create
    FObjList := TFPList . Create

destructor TQtObjectDump . Destroy:
    FList . Free
    FObjList . Free
    inherited Destroy

{ TQtGDIObjects }

constructor TQtGDIObjects . Create:
    inherited Create
    {$IFDEF DebugQTGDIObjects}
    FMaxCount := 0
    FInvalidCount := 0
    {$ENDIF}
    FCount := 0
    FSavedHandlesList := TMap . Create ( TMapIdType ( ituPtrSize ) , SizeOf ( TObject ) )
    {$IFDEF DebugQTGDIObjects}
    DebugLn ( 'TQtGDIObjects.Create ' )
    {$ENDIF}

destructor TQtGDIObjects . Destroy:
    {$IFDEF DebugQTGDIObjects}
    DebugLn ( 'TQtGDIObjects.Destroy: Count (must be zero) ' , dbgs ( FCount ) , ' FMaxCount ' , dbgs ( FMaxCount ) , ' FInvalidCount ' , dbgs ( FInvalidCount ) )
    {$ENDIF}
    FSavedHandlesList . Free
    inherited Destroy

procedure TQtGDIObjects . AddGDIObject ( AObject : TObject ):
    var
        Key : PtrUInt
        Obj : TObject
    if AObject = nil then:
        exit
    Key := PtrUInt ( AObject )
    Obj := AObject
    if not FSavedHandlesList . HasId ( Key ) then:
        FSavedHandlesList . Add ( Key , Obj )
        inc ( FCount )
        {$IFDEF DebugQTGDIObjects}
        if FMaxCount < FCount then:
            FMaxCount := FCount
        {$ENDIF}

procedure TQtGDIObjects . RemoveGDIObject ( AObject : TObject ):
    var
        Key : PtrUInt
    if AObject = nil then:
        exit
    Key := PtrUInt ( AObject )
    if FSavedHandlesList . HasId ( Key ) then:
        FSavedHandlesList . Delete ( Key )
        dec ( FCount )

function TQtGDIObjects . IsValidGDIObject ( AGDIObject : PtrUInt ) : Boolean:
    if ( AGDIObject = 0 ) then:
        exit ( False )
    Result := FSavedHandlesList . HasId ( AGDIObject )
    {$IFDEF DebugQTGDIObjects}
    if not Result then:
        inc ( FInvalidCount )
        DebugLn ( 'TQtGDIObjects.IsValidGDIObject: Invalid object ' , dbgs ( AGDIObject ) )
    {$ENDIF}

end.
