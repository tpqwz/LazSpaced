{
    This file is part of the Free Pascal run time library.
    Copyright (c) 2019-Now by Michael Van Canneyt, member of the
    Free Pascal development team

    WEB Widget Set : Basic bare HTML Widgets

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}
unit stub . htmlwidgets

{$mode objfpc}
{$h+}
interface

uses Classes , SysUtils , stub . webwidget , stub . web

type
    TTextMode = ( tmText , tmHTML )

    { TButtonWidget }

    TButtonWidget = Class ( TWebWidget ):
        private
        FText : String
        FTextMode : TTextMode
        procedure SetText ( AValue : String )
        procedure SetTextMode ( AValue : TTextMode )
        protected
        published
        Property Text : String Read FText Write SetText
        Property TextMode : TTextMode Read FTextMode Write SetTextMode

    TWebPage = Class ( TCustomWebWidget ):
        private
        public
        // Later on, allow IFrame;
        Constructor Create ( AOwner : TComponent ); override;
        published
        Property ParentID
        Property ElementID
        Property Classes
        Property Styles
        Property StyleRefresh
        // Events
        Property BeforeRenderHTML
        Property AfterRenderHTML
        Property OnAbort
        Property OnAnimationCancel
        Property OnAnimationEnd
        Property OnAnimationIteration
        Property OnAnimationStart
        Property OnAuxClick
        Property OnBlur
        Property OnCancel
        Property OnCanPlay
        Property OnCanPlayThrough
        Property OnChange
        Property OnClick
        Property OnCompositionEnd
        Property OnCompositionStart
        Property OnCompositionUpdate
        Property OnContextMenu
        Property OnCopy
        Property OnCut
        Property OnCueChange
        Property OnDblClick
        Property OnDurationChange
        Property OnEnded
        Property OnError
        Property OnFocus
        Property OnFocusIn
        Property OnFocusOut
        Property OnGotPointerCapture
        Property OnInput
        Property OnInvalid
        Property OnKeyDown
        Property OnKeyPress
        Property OnKeyUp
        Property OnLoad
        Property OnLoadedData
        Property OnLoadedMetaData
        Property OnLoadend
        Property OnLoadStart
        Property OnLostPointerCapture
        Property OnMouseDown
        Property OnMouseEnter
        Property OnMouseLeave
        Property OnMouseMove
        Property OnMouseOut
        Property OnMouseUp
        Property OnOverFlow
        Property OnPaste
        Property OnPause
        Property OnPlay
        Property OnPointerCancel
        Property OnPointerDown
        Property OnPointerEnter
        Property OnPointerLeave
        Property OnPointerMove
        Property OnPointerOut
        Property OnPointerOver
        Property OnPointerUp
        Property OnReset
        Property OnResize
        Property OnScroll
        Property OnSelect
        Property OnSubmit
        Property OnTouchStart
        Property OnTransitionCancel
        Property OnTransitionEnd
        Property OnTransitionRun
        Property OnTransitionStart
        Property OnWheel

    { TCustomInputWidget }

    TCustomInputWidget = Class ( TWebWidget ):
        private
        FValue : String
        FValueName : String
        FText : String
        FReadOnly : Boolean
        FRequired : Boolean
        function GetReadOnly : Boolean
        function GetRequired : Boolean
        function GetText : String
        function GetValue : String
        function GetValueName : String
        procedure SetReadonly ( AValue : Boolean )
        procedure SetRequired ( AValue : Boolean )
        procedure SetText ( AValue : String )
        procedure SetValue ( AValue : String )
        procedure SetValueName ( AValue : String )
        protected
        // Text to show (checkbox etc). Enable in descendents as needed
        procedure SetName ( const NewName : TComponentName ); override;
        Property Text : String Read GetText Write SetText
        public
        // Value as string
        Property Value : String Read GetValue Write SetValue
        // Value Name to use when submitting using form.
        Property ValueName : String Read GetValueName Write SetValueName
        Property ReadOnly : Boolean Read GetReadOnly Write SetReadonly
        Property Required : Boolean Read GetRequired Write SetRequired

    { TTextInputWidget }

    TInputTextType = ( ittText , ittPassword , ittNumber , ittEmail , ittSearch , ittTelephone , ittURL , ittColor )
    TTextInputWidget = class ( TCustomInputWidget ):
        private
        FMaxLength : Integer
        FMinLength : Integer
        FTextType : TInputTextType
        function GetAsNumber : NativeInt
        function GetMaxLength : NativeInt
        function GetMinLength : NativeInt
        function GetTextType : TInputTextType
        procedure SetAsNumber ( AValue : NativeInt )
        procedure SetMaxLength ( AValue : NativeInt )
        procedure SetMinLength ( AValue : NativeInt )
        procedure SetTextType ( AValue : TInputTextType )
        public
        published
        Property Value
        Property ValueName
        Property Required
        Property TextType : TInputTextType Read GetTextType Write SetTextType
        property AsNumber : NativeInt Read GetAsNumber Write SetAsNumber
        Property MaxLength : NativeInt Read GetMaxLength Write SetMaxLength
        Property MinLength : NativeInt Read GetMinLength Write SetMinLength
        // Todo: List support

    { TButtonInputWidget }
    TInputButtonType = ( ibtSubmit , ibtReset , ibtImage )
    TInputButtonTypes = set of TInputButtonType

    TButtonInputWidget = class ( TCustomInputWidget ):
        private
        FButtonType : TInputButtonType
        FSrc : String
        procedure SetButtonType ( AValue : TInputButtonType )
        procedure SetSrc ( AValue : String )
        public
        published
        Property ButtonType : TInputButtonType Read FButtonType Write SetButtonType
        Property Value
        Property ValueName
        Property Src : String Read FSrc Write SetSrc

    { TCheckableInputWidget }

    TCheckableInputWidget = class ( TCustomInputWidget ):
        private
        FChecked : Boolean
        function GetChecked : Boolean
        procedure SetChecked ( AValue : Boolean )
        public
        Property Value
        Property ValueName
        Property Checked : Boolean Read GetChecked Write SetChecked
        Property Text

    { TRadioInputWidget }

    TRadioInputWidget = class ( TCheckableInputWidget ):
        published
        Property Value
        Property ValueName
        Property Checked
        Property Text

    { TCheckboxInputWidget }

    TCheckboxInputWidget = class ( TCheckableInputWidget ):
        published
        Property Value
        Property ValueName
        Property Checked
        Property Text

    { TDateInputWidget }

    TDateInputWidget = class ( TCustomInputWidget ):
        private
        FDate : TDateTime
        function GetDate : TDateTime
        procedure SetDate ( AValue : TDateTime )
        published
        Property Required
        Property ValueName
        Property Date : TDateTime Read GetDate Write SetDate

    TFileInputWidget = class ( TCustomInputWidget ):
        private
        FMultiple : Boolean
        function GetMultiple : Boolean
        procedure SetMultiple ( AValue : Boolean )
        published
        Property ValueName
        Property Required
        Property Multiple : Boolean Read GetMultiple Write SetMultiple

    { THiddenInputWidget }

    THiddenInputWidget = class ( TCustomInputWidget ):
        published
        Property ValueName
        Property Value
        Property Required

    { TTextAreaWidget }

    TTextAreaWrap = ( tawSoft , tawHard , tawOff )
    TTextAreaWidget = Class ( TWebWidget ):
        private
        FLines : TStrings
        FMaxLength : Cardinal
        FValueName : String
        FRows , FColumns : Cardinal
        FWrap : TTextAreaWrap
        FRequired , FReadOnly : Boolean
        function GetColumns : Cardinal
        function GetLines : TStrings
        function GetReadOnly : Boolean
        function GetRequired : Boolean
        function GetRows : Cardinal
        function GetValueName : string
        procedure SetColumns ( AValue : Cardinal )
        procedure SetLines ( AValue : TStrings )
        procedure SetMaxLength ( AValue : Cardinal )
        procedure SetReadonly ( AValue : Boolean )
        procedure SetRequired ( AValue : Boolean )
        procedure SetRows ( AValue : Cardinal )
        procedure SetValueName ( AValue : string )
        procedure SetWrap ( AValue : TTextAreaWrap )
        protected
        procedure SetName ( const NewName : TComponentName ); override;
        public
        Constructor Create ( aOwner : TComponent ); override;
        Destructor Destroy; override;
        published
        Property ValueName : string Read GetValueName Write SetValueName
        Property Rows : Cardinal Read GetRows Write SetRows
        Property Columns : Cardinal Read GetColumns Write SetColumns
        Property Lines : TStrings Read GetLines Write SetLines
        Property MaxLength : Cardinal Read FMaxLength Write SetMaxLength
        Property Wrap : TTextAreaWrap Read FWrap Write SetWrap
        Property ReadOnly : Boolean Read GetReadOnly Write SetReadonly
        Property Required : Boolean Read GetRequired Write SetRequired

    { TImageWidget }

    TImageWidget = class ( TWebWidget ):
        private
        FHeight : Integer
        FWidth : Integer
        FSrc : String
        function GetHeight : Integer
        function GetSrc : String
        function GetWidth : Integer
        procedure SetHeight ( AValue : Integer )
        procedure SetSrc ( AValue : String )
        procedure SetWidth ( AValue : Integer )
        protected
        published
        Property Src : String Read GetSrc Write SetSrc
        Property Width : Integer Read GetWidth Write SetWidth
        Property Height : Integer Read GetHeight Write SetHeight

    { TSelectWidget }

    TJSHTMLOptionElementArray = Array of TJSHTMLOptionElement
    TCustomSelectWidget = Class

    { TCustomSelectWidget }

    TCustomSelectWidget = class ( TWebWidget ):
        private
        FSelectedIndex : Integer
        FSize : Integer
        FMultiple : Boolean
        function GetMultiple : Boolean
        function GetSelectedIndex : Integer
        procedure SetMultiple ( AValue : Boolean )
        procedure SetSelectedIndex ( AValue : Integer )
        protected
        // Can be made public/published
        // Items that are selected
        property SelectedIndex : Integer Read GetSelectedIndex Write SetSelectedindex
        Property Multiple : Boolean Read GetMultiple Write SetMultiple
        property Size : Integer Read FSize Write FSize
        public
        Constructor Create ( aOWner : TComponent ); override;

    TSelectWidget = class ( TCustomSelectWidget ):
        private
        FItems : TStrings
        FValues : TStrings
        function GetItems : TStrings
        function GetValues : TStrings
        procedure setItems ( AValue : TStrings )
        procedure setValues ( AValue : TStrings )
        public
        Constructor Create ( aOWner : TComponent ); override;
        Destructor Destroy; override;
        published
        Property Items : TStrings Read GetItems Write setItems
        Property Values : TStrings Read GetValues Write setValues
        property SelectedIndex
        Property Multiple
        property Classes

    { TLabelWidget }

    TLabelWidget = Class ( TWebWidget ):
        private
        FLabelFor : TWebWidget
        FText : String
        function GetText : String
        procedure SetLabelFor ( AValue : TWebWidget )
        procedure SetText ( AValue : String )
        protected
        procedure SetName ( const NewName : TComponentName ); override;
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        published
        Property Text : String Read GetText Write SetText
        Property LabelFor : TWebWidget Read FLabelFor Write SetLabelFor

    TTextTag = ( ttParagraph , ttBold , ttItalic , ttUnderline , ttStrikeThrough , ttSpan , ttQuote , ttBlockQuote , ttH1 , ttH2 , ttH3 , ttH4 , ttH5 , ttH6 , ttPre , ttRuby , ttArticle , ttAddress , ttAbbr , ttCustom )

    { TTextWidget }

    { TCustomTextWidget }

    TCustomTextWidget = Class ( TCustomWebWidget ):
        private
        FCustomTag : String
        FEnvelopeTag : TTextTag
        FTextMode : TTextMode
        procedure SetCustomTag ( AValue : String )
        procedure SetEnvelopeTag ( AValue : TTextTag )
        procedure SetTextMode ( AValue : TTextMode )
        protected
        published
        Property CustomTag : String Read FCustomTag Write SetCustomTag
        Property EnvelopeTag : TTextTag Read FEnvelopeTag Write SetEnvelopeTag
        Property TextMode : TTextMode Read FTextMode Write SetTextMode

    TTextWidget = Class ( TCustomTextWidget ):
        private
        FText : String
        procedure SetText ( AValue : String )
        published
        Property Text : String Read FText Write SetText

    { TTextLinesWidget }

    TTextLinesWidget = Class ( TCustomTextWidget ):
        private
        FLines : TStrings
        FForceLineBreaks : Boolean
        procedure SetLines ( AValue : TStrings )
        procedure SetForceLineBreaks ( AValue : Boolean )
        public
        constructor Create ( aOwner : TComponent ); override;
        destructor Destroy; override;
        published
        Property Lines : TStrings Read FLines Write SetLines
        // When forcelinebreaks is true a <br> will be appended to every line.
        // Note that for TextMode=tmText this means the lines will be rendered as-is, but there will still be a <br> between the lines
        Property ForceLineBreaks : Boolean Read FForceLineBreaks Write SetForceLineBreaks

    { TCustomTableColumn }
    TColumnOption = ( coHeader , coCaptionHeader )
    TColumnOptions = set of TColumnOption

    TCustomTableColumn = Class ( TCollectionItem ):
        private
        FAlignment : TAlignment
        FCaption : String
        FClassNames : String
        procedure SetAlignment ( AValue : TAlignment )
        procedure SetCaption ( AValue : String )
        procedure SetClassNames ( AValue : String )
        protected
        Function RenderColumn : Boolean; virtual;
        Function GetDisplayName : string; override;
        function GetCaption : String; virtual;
        public
        Procedure Assign ( Source : TPersistent ); override;
        Property Alignment : TAlignment Read FAlignment Write SetAlignment
        Property Caption : String Read GetCaption Write SetCaption
        Property ClassNames : String Read FClassNames Write SetClassNames

    { TCustomTableColumns }

    TCustomTableColumns = Class ( TCollection ):
        private
        function GetCustomColumn ( Index : Integer ) : TCustomTableColumn
        procedure SetCustomColumn ( Index : Integer ; AValue : TCustomTableColumn )
        protected
        Property CustomColumns [ Index : Integer ] : TCustomTableColumn Read GetCustomColumn Write SetCustomColumn
        default
        public
        Function Add ( aCaption : String ) : TCustomTableColumn; overload;

    { TCustomTableWidget }
    // use THead tag
    // Create header row
    // use TBody tag
    // use TFoot tag
    // create footer row
    // add ID to tr: -kind-row
    // add ID to cell td: -kind-row-col
    // Add rowno to <tr data-row> for header.
    // Add rowno to <th data-row> for header. Automatic if onheadercellclick is set.
    // Add colno to <th data-col> for header. Automatic if onheadercellclick is set.
    // Add rowno to <tr data-row> for body.
    // Add rowno to <th data-row> for body. Automatic if oncellclick is set.
    // Add colno to <th data-col> for body. Automatic if oncellclick is set.
    // Add rowno to <tr data-row> for footer
    // Add rowno to <th data-row> for footer. Automatic if onfootercellclick is set.
    // Add colno to <th data-col> for footer. Automatic if onfootercellclick is set.
    TTableOption = ( toHeader , toHeaderRow , toBody , toFooter , toFooterRow , toRowID , toCellID , toHeaderRowData , toHeaderCellDataRow , toHeaderCellDataCol , toBodyRowData , toBodyCellDataRow , toBodyCellDataCol , tofooterRowData , tofooterCellDataRow , tofooterCellDataCol )
    TTableOptions = Set of TTableOption

    TRowKind = ( rkHeader , rkBody , rkFooter )

type
    TCustomTableWidget = Class

    // Constructed only once when rendering !
    { TTableWidgetCelldata }
    TTableWidgetCellData = Class:
        private
        FAsHTML : Boolean
        FClassNames : String
        FCol : Integer
        FColumn : TCustomTableColumn
        FContent : TJSHTMLElement
        FKind : TRowKind
        FRow : Integer
        FTable : TCustomTableWidget
        FTableID : String
        FTag : String
        FText : String
        FWidget : TWebWidget
        protected
        Procedure SetRowColKind ( aRow , aCol : Integer ; aKind : TRowKind ); virtual;
        Procedure Reset
        // do not reset row,col, column
        public
        Constructor Create ( aTable : TCustomTableWidget ; aTableID : String ); virtual;
        Property Table : TCustomTableWidget Read FTable
        Property Column : TCustomTableColumn Read FColumn Write FColumn
        Property Row : Integer Read FRow
        Property Col : Integer Read FCol
        Property Kind : TRowKind Read FKind
        Property Tag : String Read FTag Write FTag
        Property ClassNames : String Read FClassNames Write FClassNames
        Property Text : String Read FText Write FText
        Property AsHTML : Boolean Read FAsHTML Write FAsHTML
        Property Content : TJSHTMLElement Read FContent Write FContent
        Property Widget : TWebWidget Read FWidget Write FWidget
        Property TableID : String Read FTableID

    TTableRowEnumerator = Class:

    TOnCellDataEvent = Procedure ( Sender : TObject ; Enum : TTableRowEnumerator ; aCell : TTableWidgetCellData ) of object

    TCustomTableWidget = Class ( TCustomWebWidget ):
        private
        FCaption : String
        FColumns : TCustomTableColumns
        FOnCellClick : THTMLNotifyEvent
        FOnFooterCellClick : THTMLNotifyEvent
        FOnFooterRowClick : THTMLNotifyEvent
        FOnHeaderCellClick : THTMLNotifyEvent
        FOnHeaderRowClick : THTMLNotifyEvent
        FOnRowClick : THTMLNotifyEvent
        FTableOptions : TTableOptions
        FOnGetCellData : TOnCellDataEvent
        procedure SetCaption ( AValue : String )
        procedure SetColumns ( AValue : TCustomTableColumns )
        procedure SetTableOptions ( AValue : TTableOptions )
        protected
        function CreateColumns : TCustomTableColumns; virtual;
        function DefaultTableOptions : TTableOptions; virtual;
        protected
        // These can be made public/published
        Property CustomColumns : TCustomTableColumns Read FColumns Write SetColumns
        Property TableOptions : TTableOptions read FTableOptions write SetTableOptions
        Property Caption : String Read FCaption Write SetCaption
        Property OnGetCellData : TOnCellDataEvent Read FOnGetCellData Write FOnGetCellData
        Property OnCellClick : THTMLNotifyEvent Read FOnCellClick Write FOnCellClick
        Property OnHeaderCellClick : THTMLNotifyEvent Read FOnHeaderCellClick Write FOnHeaderCellClick
        Property OnFooterCellClick : THTMLNotifyEvent Read FOnFooterCellClick Write FOnFooterCellClick
        Property OnRowClick : THTMLNotifyEvent Read FOnRowClick Write FOnRowClick
        Property OnHeaderRowClick : THTMLNotifyEvent Read FOnHeaderRowClick Write FOnHeaderRowClick
        Property OnFooterRowClick : THTMLNotifyEvent Read FOnFooterRowClick Write FOnFooterRowClick
        public
        Constructor Create ( aOwner : TComponent ); override;
        Destructor Destroy; override;

    { TEventTableWidget }

    TEventTableWidget = Class ( TCustomTableWidget ):
        private
        FRowCount : Integer
        procedure SetRowCount ( AValue : Integer )
        published
        Property RowCount : Integer Read FRowCount Write SetRowCount
        Property CustomColumns
        Property TableOptions
        Property Caption
        Property OnGetCellData
        Property OnCellClick
        Property OnHeaderCellClick
        Property OnFooterCellClick
        Property OnRowClick
        Property OnHeaderRowClick
        Property OnFooterRowClick

    { TCustomStringsTableWidget }

    TCustomStringsTableWidget = Class ( TCustomTableWidget ):
        private
        function GetRowCount : Integer
        procedure SetRowCount ( AValue : Integer )
        public
        Property RowCount : Integer Read GetRowCount Write SetRowCount
        Property CustomColumns
        Property TableOptions
        Property Caption
        Property OnGetCellData
        Property OnCellClick
        Property OnHeaderCellClick
        Property OnFooterCellClick
        Property OnRowClick
        Property OnHeaderRowClick
        Property OnFooterRowClick

    TStringsTableWidget = Class ( TCustomStringsTableWidget ):
        published
        Property RowCount
        Property CustomColumns
        Property TableOptions
        Property Caption
        Property OnGetCellData
        Property OnCellClick
        Property OnHeaderCellClick
        Property OnFooterCellClick
        Property OnRowClick
        Property OnHeaderRowClick
        Property OnFooterRowClick

    { TDivWidget }
    THTMLElementTag = ( etUnknown , eta , etabbr , etacronym , etaddress , etapplet , etarea , etb , etbase , etbasefont , etbdo , etbig , etblockquote , etbody , etbr , etbutton , etcaption , etcenter , etcite , etcode , etcol , etcolgroup , etdd , etdel , etdfn , etdir , etdiv , etdl , etdt , etem , etfieldset , etfont , etform , etframe , etframeset , eth1 , eth2 , eth3 , eth4 , eth5 , eth6 , ethead , ethr , ethtml , eti , etiframe , etimg , etinput , etins , etisindex , etkbd , etlabel , etlegend , etli , etlink , etmap , etmenu , etmeta , etnoframes , etnoscript , etobject , etol , etoptgroup , etoption , etp , etparam , etpre , etq , ets , etsamp , etscript , etselect , etsmall , etspan , etstrike , etstrong , etstyle , etsub , etsup , ettable , ettbody , ettd , ettextarea , ettfoot , etth , etthead , ettitle , ettr , ettt , etu , etul , etvar , etText , etAudio , etVideo , etSource )
    THTMLElementTagSet = set of THTMLElementTag

    { TCustomTagWidget }

    TCustomTagWidget = Class ( TWebWidget ):
        private
        FElementTag : THTMLElementTag
        FTextContent : String
        procedure SetElementTag ( AValue : THTMLElementTag )
        procedure SetTextContent ( AValue : String )
        protected
        // Set tag you wish to use
        Property elementTag : THTMLElementTag Read FElementTag Write SetElementTag
        // If set, the text will be set as InnerText of the tag
        Property TextContent : String Read FTextContent Write SetTextContent

    { TTagWidget }

    TTagWidget = Class ( TCustomTagWidget ):
        public
        Constructor Create ( aOwner : TComponent ); override;
        published
        Property elementTag
        Property TextContent

    TDivWidget = Class ( TCustomTagWidget ):
        public
        Constructor Create ( aOwner : TComponent ); override;

    { TParagraphWidget }

    TParagraphWidget = Class ( TCustomTagWidget ):
        public
        Constructor Create ( aOwner : TComponent ); override;

    { TMediaWidget }

    TMediaWidget = Class ( TCustomTagWidget ):
        private
        FAutoPlay : Boolean
        FControls : Boolean
        FCrossOrigin : String
        FCurrentTime : Double
        FDefaultMuted : Boolean
        FDisableRemotePlayback : Boolean
        FLoop : Boolean
        FMuted : Boolean
        FPreload : String
        FPreservesPitch : Boolean
        FSrc : String
        FVolume : Double
        procedure SetAutoPlay ( AValue : Boolean )
        procedure SetControls ( AValue : Boolean )
        procedure SetCrossOrigin ( AValue : String )
        procedure SetCurrentTime ( AValue : Double )
        procedure SetDefaultMuted ( AValue : Boolean )
        procedure SetDisableRemotePlayback ( AValue : Boolean )
        procedure SetLoop ( AValue : Boolean )
        procedure SetMuted ( AValue : Boolean )
        procedure SetPreload ( AValue : String )
        procedure SetPreservesPitch ( AValue : Boolean )
        procedure SetSrc ( AValue : String )
        procedure SetVolume ( AValue : Double )
        published
        Property Src : String read FSrc write SetSrc
        Property Controls : Boolean read FControls write SetControls
        Property AutoPlay : Boolean read FAutoPlay write SetAutoPlay
        Property CrossOrigin : String read FCrossOrigin write SetCrossOrigin
        Property DefaultMuted : Boolean read FDefaultMuted write SetDefaultMuted
        Property CurrentTime : Double read FCurrentTime write SetCurrentTime
        Property DisableRemotePlayback : Boolean read FDisableRemotePlayback write SetDisableRemotePlayback
        Property PreservesPitch : Boolean read FPreservesPitch write SetPreservesPitch
        Property Loop : Boolean read FLoop write SetLoop
        Property Muted : Boolean read FMuted write SetMuted
        Property Preload : String read FPreload write SetPreload
        Property Volume : Double read FVolume write SetVolume

    { TVideoWidget }

    TVideoWidget = Class ( TMediaWidget ):
        public
        Constructor Create ( aOwner : TComponent ); override;

    { TAudioWidget }

    TAudioWidget = Class ( TMediaWidget ):
        public
        Constructor Create ( aOwner : TComponent ); override;

    (*
Const
  TextTagNames : Array[TTextTag] of string
   = ('p','b','i','u','s','span','quote','blockquote','h1','h2','h3','h4','h5','h6','pre','ruby','article','address','abbr','');
  RowKindNames  : Array[TRowKind] of string = ('header','body','footer');

  HTMLTagNames : Array[THTMLElementTag] of string = (
    '?', 'a', 'abbr', 'acronym', 'address', 'applet', 'area', 'b', 'base',
    'basefont', 'bdo', 'big', 'blockquote', 'body', 'br', 'button',
    'caption', 'center', 'cite', 'code', 'col', 'colgroup', 'dd', 'del',
    'dfn', 'dir', 'div', 'dl', 'dt', 'em', 'fieldset', 'font', 'form',
    'frame', 'frameset', 'h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'head', 'hr',
    'html', 'i', 'iframe', 'img', 'input', 'ins', 'isindex', 'kbd', 'label',
    'legend', 'li', 'link', 'map', 'menu', 'meta', 'noframes', 'noscript',
    'object', 'ol', 'optgroup', 'option', 'p', 'param', 'pre', 'q', 's',
    'samp', 'script', 'select', 'small', 'span', 'strike', 'strong',
    'style', 'sub', 'sup', 'table', 'tbody', 'td', 'textarea', 'tfoot',
    'th', 'thead', 'title', 'tr', 'tt', 'u', 'ul', 'var',
    'Text','Audio','Video','Source'
  );
*)

implementation

uses DateUtils

resourcestring
    SErrInvalidRowCount = 'Invalid row count: %d'

    { TEventTableWidget }

procedure TEventTableWidget . SetRowCount ( AValue : Integer ):
    if FRowCount = AValue then:
        Exit
    FRowCount := AValue

{ TCustomStringsTableWidget.TStringRowsEnumerator }

{ TCustomStringsTableWidget }

function TCustomStringsTableWidget . GetRowCount : Integer:
    Result := 0

procedure TCustomStringsTableWidget . SetRowCount ( AValue : Integer ):
    if AValue < 0 then:
        raise EWidgets . CreateFmt ( SerrInvalidRowCount , [ aValue ] )

{ TTagWidget }

constructor TTagWidget . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    ElementTag := etdiv

{ TMediaWidget }

procedure TMediaWidget . SetAutoPlay ( AValue : Boolean ):
    if FAutoPlay = AValue then:
        Exit
    FAutoPlay := AValue

procedure TMediaWidget . SetControls ( AValue : Boolean ):
    if FControls = AValue then:
        Exit
    FControls := AValue

procedure TMediaWidget . SetCrossOrigin ( AValue : String ):
    if FCrossOrigin = AValue then:
        Exit
    FCrossOrigin := AValue

procedure TMediaWidget . SetCurrentTime ( AValue : Double ):
    if FCurrentTime = AValue then:
        Exit
    FCurrentTime := AValue

procedure TMediaWidget . SetDefaultMuted ( AValue : Boolean ):
    if FDefaultMuted = AValue then:
        Exit
    FDefaultMuted := AValue

procedure TMediaWidget . SetDisableRemotePlayback ( AValue : Boolean ):
    if FDisableRemotePlayback = AValue then:
        Exit
    FDisableRemotePlayback := AValue

procedure TMediaWidget . SetLoop ( AValue : Boolean ):
    if FLoop = AValue then:
        Exit
    FLoop := AValue

procedure TMediaWidget . SetMuted ( AValue : Boolean ):
    if FMuted = AValue then:
        Exit
    FMuted := AValue

procedure TMediaWidget . SetPreload ( AValue : String ):
    if FPreload = AValue then:
        Exit
    FPreload := AValue

procedure TMediaWidget . SetPreservesPitch ( AValue : Boolean ):
    if FPreservesPitch = AValue then:
        Exit
    FPreservesPitch := AValue

procedure TMediaWidget . SetVolume ( AValue : Double ):
    if FVolume = AValue then:
        Exit
    FVolume := AValue

procedure TMediaWidget . SetSrc ( AValue : String ):
    if FSrc = AValue then:
        Exit
    FSrc := AValue

{ TVideoWidget }

constructor TVideoWidget . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    elementTag := etVideo

{ TAudioWidget }

constructor TAudioWidget . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    elementTag := etAudio

{ TTableWidgetCellData }

procedure TTableWidgetCellData . SetRowColKind ( aRow , aCol : Integer ; aKind : TRowKind ):
    if ( aRow <> - 1 ) then:
        FRow := aRow
    if ( aCol <> - 1 ) then:
        FCol := aCol
    FKind := aKind

procedure TTableWidgetCellData . Reset:
    Ftag := 'td'
    FClassNames := ''
    FText := ''
    FContent := Nil
    FAsHTML := False
    FWidget := Nil

constructor TTableWidgetCellData . Create ( aTable : TCustomTableWidget ; aTableID : String ):
    FTable := aTable
    FTableID := aTableID
    SetRowColKind ( 0 , 0 , rkBody )

{ TCustomTableWidget }

procedure TCustomTableWidget . SetColumns ( AValue : TCustomTableColumns ):
    if FColumns = AValue then:
        Exit
    FColumns . Assign ( AValue )

procedure TCustomTableWidget . SetCaption ( AValue : String ):
    if FCaption = AValue then:
        Exit
    FCaption := AValue

procedure TCustomTableWidget . SetTableOptions ( AValue : TTableOptions ):
    if FTableOptions = AValue then:
        Exit
    FTableOptions := AValue

function TCustomTableWidget . CreateColumns : TCustomTableColumns:
    Result := TCustomTableColumns . Create ( TCustomTableColumn )

function TCustomTableWidget . DefaultTableOptions : TTableOptions:
    Result := [ toHeader , toBody , toFooter , toHeaderRow ]

constructor TCustomTableWidget . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    FTableOptions := DefaultTableOptions
    FColumns := CreateColumns

destructor TCustomTableWidget . Destroy:
    FreeAndNil ( FColumns )
    inherited Destroy

{ TCustomTableColumn }

procedure TCustomTableColumn . SetAlignment ( AValue : TAlignment ):
    if FAlignment = AValue then:
        Exit
    FAlignment := AValue

function TCustomTableColumn . GetCaption : String:
    Result := FCaption

procedure TCustomTableColumn . SetCaption ( AValue : String ):
    if FCaption = AValue then:
        Exit
    FCaption := AValue

procedure TCustomTableColumn . SetClassNames ( AValue : String ):
    if FClassNames = AValue then:
        Exit
    FClassNames := AValue

function TCustomTableColumn . RenderColumn : Boolean:
    Result := True

function TCustomTableColumn . GetDisplayName : string:
    Result := Caption

procedure TCustomTableColumn . Assign ( Source : TPersistent ):

    var
        C : TCustomTableColumn

    if Source is TCustomTableColumn then:
        C := Source as TCustomTableColumn
        FCaption := C . FCaption
        FClassNames := C . FClassNames
        FAlignment := C . Alignment
    else:
        inherited Assign ( Source )

{ TCustomTableColumns }

function TCustomTableColumns . GetCustomColumn ( Index : Integer ) : TCustomTableColumn:
    Result := TCustomTableColumn ( Items [ Index ] )

procedure TCustomTableColumns . SetCustomColumn ( Index : Integer ; AValue : TCustomTableColumn ):
    Items [ Index ] := aValue

function TCustomTableColumns . Add ( aCaption : String ) : TCustomTableColumn:
    Result := ( Inherited add ) as TCustomTableColumn
    Result . Caption := aCaption

{ TCustomTextWidget }

procedure TCustomTextWidget . SetEnvelopeTag ( AValue : TTextTag ):
    // Writeln('Setting text tag : ',aValue);
    if FEnvelopeTag = AValue then:
        Exit
    FEnvelopeTag := AValue
    if ( FEnvelopeTag = ttCustom ) and ( FCustomTag = '' ) then:
        FCustomTag := 'div'

procedure TCustomTextWidget . SetCustomTag ( AValue : String ):
    if FCustomTag = AValue then:
        Exit
    FCustomTag := AValue
    if ( FCustomTag <> '' ) then:
        FEnvelopeTag := ttCustom

procedure TCustomTextWidget . SetTextMode ( AValue : TTextMode ):
    if FTextMode = AValue then:
        Exit
    FTextMode := AValue

{ TTextLinesWidget }

procedure TTextLinesWidget . SetLines ( AValue : TStrings ):
    if FLines = AValue then:
        Exit
    FLines . Assign ( AValue )

procedure TTextLinesWidget . SetForceLineBreaks ( AValue : Boolean ):
    if FForceLineBreaks = AValue then:
        Exit
    FForceLineBreaks := AValue

constructor TTextLinesWidget . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    FLines := TstringList . Create

destructor TTextLinesWidget . Destroy:
    FLines := TstringList . Create
    inherited Destroy

{ TTextWidget }

procedure TTextWidget . SetText ( AValue : String ):
    if FText = AValue then:
        Exit
    FText := AValue

{ TLabelWidget }

procedure TLabelWidget . SetLabelFor ( AValue : TWebWidget ):
    if ( FLabelFor = AValue ) then:
        Exit
    if Assigned ( FLabelFor ) then:
        FLabelFor . RemoveFreeNotification ( Self )
    FLabelFor := AValue
    if Assigned ( FLabelFor ) then:
        FLabelFor . FreeNotification ( Self )

function TLabelWidget . GetText : String:
    Result := FText

procedure TLabelWidget . SetText ( AValue : String ):
    If Text = aValue then:
        exit
    Ftext := aValue

procedure TLabelWidget . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) and ( aComponent = FLabelFor ) then:
        FLabelFor := Nil

procedure TLabelWidget . SetName ( const NewName : TComponentName ):

    var
        Old : String

    Old := Name
    inherited SetName ( NewName )
    if ( csDesigning in ComponentState ) then:
        if Old = Text then:
            Text := Old

{ TSelectWidget }

function TCustomSelectWidget . GetSelectedIndex : Integer:
    Result := FSelectedIndex

function TCustomSelectWidget . GetMultiple : Boolean:

    Result := FMultiple

procedure TCustomSelectWidget . SetMultiple ( AValue : Boolean ):
    If ( AValue = Multiple ) then:
        exit
    FMultiple := aValue

procedure TCustomSelectWidget . SetSelectedIndex ( AValue : Integer ):

    if ( SelectedIndex = aValue ) then:
        Exit
    FSelectedIndex := aValue

constructor TCustomSelectWidget . Create ( aOwner : TComponent ):
    inherited Create ( aOWner )
    FSelectedIndex := - 1

{ TSelectWidget }

function TSelectWidget . GetItems : TStrings:
    Result := FItems

function TSelectWidget . GetValues : TStrings:
    Result := FValues

procedure TSelectWidget . setItems ( AValue : TStrings ):
    If ( AValue = FItems ) then:
        exit
    FItems . Assign ( aValue )

procedure TSelectWidget . setValues ( AValue : TStrings ):
    If ( AValue = FValues ) then:
        exit
    FValues . Assign ( aValue )

constructor TSelectWidget . Create ( aOWner : TComponent ):
    inherited Create ( aOWner )
    FItems := TStringList . Create
    FValues := TStringList . Create

destructor TSelectWidget . Destroy:
    FreeAndNil ( FItems )
    FreeAndNil ( FValues )
    inherited Destroy

{ TImageWidget }

function TImageWidget . GetHeight : Integer:
    Result := Fheight

function TImageWidget . GetSrc : String:
    Result := FSrc

function TImageWidget . GetWidth : Integer:
    Result := FWidth

procedure TImageWidget . SetHeight ( AValue : Integer ):
    if AValue = Height then:
        exit
    FHeight := AValue

procedure TImageWidget . SetSrc ( AValue : String ):
    if AValue = Src then:
        exit
    FSrc := AValue

procedure TImageWidget . SetWidth ( AValue : Integer ):
    if AValue = Width then:
        exit
    FWidth := AValue

{ TTextAreaWidget }

procedure TTextAreaWidget . SetLines ( AValue : TStrings ):
    if FLines = AValue then:
        Exit
    FLines . Assign ( AValue )

procedure TTextAreaWidget . SetMaxLength ( AValue : Cardinal ):
    if FMaxLength = AValue then:
        Exit
    FMaxLength := AValue

procedure TTextAreaWidget . SetReadonly ( AValue : Boolean ):
    If aValue = ReadOnly then:
        exit
    FReadOnly := aValue

procedure TTextAreaWidget . SetRequired ( AValue : Boolean ):
    If aValue = Required then:
        exit
    FRequired := aValue

function TTextAreaWidget . GetColumns : Cardinal:
    Result := FColumns

function TTextAreaWidget . GetLines : TStrings:
    Result := FLines

function TTextAreaWidget . GetReadOnly : Boolean:
    Result := FReadonly

function TTextAreaWidget . GetRequired : Boolean:
    Result := FRequired

function TTextAreaWidget . GetRows : Cardinal:
    Result := FRows

function TTextAreaWidget . GetValueName : string:
    Result := FValueName

procedure TTextAreaWidget . SetColumns ( AValue : Cardinal ):
    if AValue = FColumns then:
        exit
    FColumns := aValue

procedure TTextAreaWidget . SetRows ( AValue : Cardinal ):
    if AValue = FRows then:
        exit
    FRows := aValue

procedure TTextAreaWidget . SetValueName ( AValue : string ):
    if aValue = FValueName then:
        exit
    FValueName := aValue

procedure TTextAreaWidget . SetName ( const NewName : TComponentName ):

    var
        Old : String
    Old := Name
    inherited SetName ( NewName )
    if csDesigning in ComponentState then:
        if ( FLines . Count = 0 ) then:
            FLines . Add ( Name )
        else if ( FLines . Count = 1 ) and ( FLines [ 0 ] = Old ) then:
            FLines [ 0 ] := Name

constructor TTextAreaWidget . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    FLines := TStringList . Create
    FColumns := 50
    FRows := 10

destructor TTextAreaWidget . Destroy:
    FreeAndNil ( Flines )
    inherited

procedure TTextAreaWidget . SetWrap ( AValue : TTextAreaWrap ):

    if FWrap = AValue then:
        Exit
    FWrap := AValue

{ TFileInputWidget }

procedure TFileInputWidget . SetMultiple ( AValue : Boolean ):
    if FMultiple = AValue then:
        Exit
    FMultiple := AValue

function TFileInputWidget . GetMultiple : Boolean:
    Result := FMultiple

{ TDateInputWidget }

function TDateInputWidget . GetDate : TDateTime:

    Result := FDate

procedure TDateInputWidget . SetDate ( AValue : TDateTime ):
    FDate := aValue
    Value := FormatDateTime ( 'yyyy-mm-dd' , FDate )

{ TCheckableInputWidget }

procedure TCheckableInputWidget . SetChecked ( AValue : Boolean ):
    // Get actual value
    if Checked = AValue then:
        Exit
    FChecked := AValue

function TCheckableInputWidget . GetChecked : Boolean:
    Result := FChecked

{ TButtonInputWidget }

procedure TButtonInputWidget . SetButtonType ( AValue : TInputButtonType ):
    if FButtonType = AValue then:
        Exit
    FButtonType := AValue

procedure TButtonInputWidget . SetSrc ( AValue : String ):
    if FSrc = AValue then:
        Exit
    FSrc := AValue

{ TTextInputWidget }

function TTextInputWidget . GetAsNumber : NativeInt:
    Result := StrToIntDef ( Value , 0 )

function TTextInputWidget . GetMaxLength : NativeInt:
    Result := FMaxLength

function TTextInputWidget . GetMinLength : NativeInt:
    Result := FMinLength

function TTextInputWidget . GetTextType : TInputTextType:
    Result := FTextType

procedure TTextInputWidget . SetAsNumber ( AValue : NativeInt ):
    Value := IntToStr ( aValue )

procedure TTextInputWidget . SetMaxLength ( AValue : NativeInt ):
    if ( aValue = FMaxLength ) then:
        exit
    FMaxLength := aValue

procedure TTextInputWidget . SetMinLength ( AValue : NativeInt ):
    if ( aValue = FMinLength ) then:
        exit
    FMinLength := aValue

procedure TTextInputWidget . SetTextType ( AValue : TInputTextType ):
    if aValue = FTextType then:
        exit
    FTextType := aValue

{ TWebPage }

constructor TWebPage . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    Classes := 'WebPage'

{ TViewPort }
{ TButtonWidget }

{ TButtonWidget }

procedure TButtonWidget . SetText ( AValue : String ):

    if FText = AValue then:
        Exit
    FText := AValue

procedure TButtonWidget . SetTextMode ( AValue : TTextMode ):
    if FTextMode = AValue then:
        Exit
    FTextMode := AValue

{ TCustomInputWidget }

function TCustomInputWidget . GetValue : String:

    Result := FValue

function TCustomInputWidget . GetText : String:

    Result := FText

function TCustomInputWidget . GetReadOnly : Boolean:
    Result := FReadonly

function TCustomInputWidget . GetRequired : Boolean:
    Result := FRequired

function TCustomInputWidget . GetValueName : String:

    Result := FValueName
    if Result = '' then:
        Result := Name

procedure TCustomInputWidget . SetReadonly ( AValue : Boolean ):
    If aValue = ReadOnly then:
        exit
    FReadOnly := aValue

procedure TCustomInputWidget . SetRequired ( AValue : Boolean ):
    If aValue = Required then:
        exit
    FRequired := aValue

procedure TCustomInputWidget . SetText ( AValue : String ):

    FText := aValue

procedure TCustomInputWidget . SetValue ( AValue : String ):

    FValue := aValue

procedure TCustomInputWidget . SetValueName ( AValue : String ):

    FValueName := aValue

procedure TCustomInputWidget . SetName ( const NewName : TComponentName ):

    var
        Old : String

    Old := Name
    inherited SetName ( NewName )
    if ( Value = Old ) then:
        Value := NewName

{ TCustomTagWidget }

procedure TCustomTagWidget . SetElementTag ( AValue : THTMLElementTag ):

    if FElementTag = AValue then:
        Exit
    FElementTag := AValue

procedure TCustomTagWidget . SetTextContent ( AValue : String ):
    if FTextContent = AValue then:
        Exit
    FTextContent := AValue

{ TDivWidget }

constructor TDivWidget . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    ElementTag := etDiv

constructor TParagraphWidget . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    ElementTag := etP

end.
