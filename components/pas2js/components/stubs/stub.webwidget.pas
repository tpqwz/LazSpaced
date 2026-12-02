{
    This file is part of the Free Pascal run time library.
    Copyright (c) 2019-Now by Michael Van Canneyt, member of the
    Free Pascal development team

    WEB Widget Set stubs

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}
unit stub . webwidget

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , stub . web

const

    SElementData = 'wwElement'
    STopElementData = SElementData + 'Top'
    SContentElementData = SElementData + 'Content'
    SElementClass = 'wwClass'

    sEventAbort = 'abort'
    SEventAnimationCancel = 'animationcancel'
    SEventAnimationEnd = 'animationend'
    SEventAnimationIteration = 'animationiteration'
    SEventAnimationStart = 'animationstart'
    sEventAuxClick = 'auxclick'
    sEventBlur = 'blur'
    SEventCancel = 'cancel'
    SEventCanPlay = 'canplay'
    SEventCanPlayThrough = 'canplaythrough'
    SEventChange = 'change'
    sEventClick = 'click'
    sEventCompositionEnd = 'compositionend'
    sEventCompositionStart = 'compositionstart'
    sEventCompositionUpdate = 'compositionupdate'
    sEventContextMenu = 'contextmenu'
    sEventCopy = 'copy'
    sEventCut = 'cut'
    sEventCueChange = 'cuechange'
    sEventDblClick = 'dblclick'
    sEventDurationChange = 'durationchange'
    sEventEnded = 'ended'
    sEventError = 'error'
    sEventFocus = 'focus'
    sEventFocusIn = 'focusin'
    sEventFocusOut = 'focusout'
    SEventGotPointerCapture = 'gotpointercapture'
    SEventInput = 'input'
    SEventInvalid = 'invalid'
    sEventKeyDown = 'keydown'
    sEventKeyPress = 'keypress'
    sEventKeyUp = 'keyup'
    sEventLoad = 'load'
    sEventLoadedData = 'loadeddata'
    sEventLoadedMetaData = 'loadedmetadata'
    sEventLoadend = 'loadend'
    sEventLoadStart = 'loadstart'
    SEventLostPointerCapture = 'lostpointercapture'
    sEventMouseDown = 'mousedown'
    sEventMouseEnter = 'mouseenter'
    sEventMouseLeave = 'mouseleave'
    sEventMouseMove = 'mousemove'
    sEventMouseOut = 'mouseout'
    sEventMouseUp = 'mouseup'
    sEventOverFlow = 'overflow'
    sEventPaste = 'paste'
    sEventPause = 'pause'
    sEventPlay = 'play'
    SEventPointerCancel = 'pointercancel'
    SEventPointerDown = 'pointerdown'
    SEventPointerEnter = 'pointerenter'
    SEventPointerLeave = 'pointerleave'
    SEventPointerMove = 'pointermove'
    SEventPointerOut = 'pointerout'
    SEventPointerOver = 'pointerover'
    SEventPointerUp = 'pointerup'
    sEventReset = 'reset'
    sEventResize = 'resize'
    sEventScroll = 'scroll'
    sEventSelect = 'select'
    sEventSubmit = 'submit'
    sEventTouchStart = 'touchstart'
    SEventTransitionCancel = 'transitioncancel'
    SEventTransitionEnd = 'transitionend'
    SEventTransitionRun = 'transitionrun'
    SEventTransitionStart = 'transitionstart'
    SEventWheel = 'wheel'

type
    EWidgets = Class ( Exception )
    TCustomWebWidget = Class

    THTMLNotifyEvent = Procedure ( Sender : TObject ; Event : TJSEvent ) of object

    TEventDispatch = Record:
        MsgStr : String
        HTMLEvent : TJSEvent
        EventHandler : THTMLNotifyEvent

    { TStyleItem }
    TStylePriority = ( spNone , spImportant )

    TStyleItem = Class ( TCollectionItem ):
        private
        FPriority : TStylePriority
        FName : String
        FValue : String
        FImported : Boolean
        procedure SetPriority ( AValue : TStylePriority )
        procedure SetValue ( AValue : String )
        procedure SetName ( AValue : String )
        protected
        procedure MarkDirty
        Function GetDisplayName : string; override;
        public
        Property Imported : Boolean read FImported
        Procedure Assign ( Source : TPersistent ); override;
        published
        Property Name : String Read FName Write SetName
        Property Value : String Read FValue Write SetValue
        Property Priority : TStylePriority Read FPriority Write SetPriority

    { TWebWidgetStyles }

    TWebWidgetStyles = Class ( TOwnedCollection ):
        private
        function Add ( const aName : String ; const aValue : String ) : TStyleItem
        Function GetStyleItem ( aIndex : Integer ) : TStyleItem
        procedure SetStyleItem ( aIndex : Integer ; AValue : TStyleItem )
        protected
        function EnsureStyle ( const aName : String ; const aValue : String = '' ) : TStyleItem
        Function IndexOfStyle ( const aName : String ) : Integer
        Function FindStyle ( aName : String ) : TStyleItem
        public
        Property Styles [ aIndex : Integer ] : TStyleItem Read GetStyleItem Write SetStyleItem
        default

    // Only refresh styles if ElementID was set and we bind to existing element.
    // Always refresh styles
    TStyleRefresh = ( srOnElementID , srAlways , srNever )
    // Never refresh
    TStyleRefreshes = Set of TStyleRefresh

    { TReferenceItem }
    TJSHTMLElementArray = Array of TJSHTMLElement

    TReferenceItem = Class ( TCollectionItem ):
        private
        FName : String
        FSelector : String
        protected
        Function GetDisplayName : string; override;
        public
        Procedure Assign ( Source : TPersistent ); override;
        published
        Property Selector : String Read FSelector Write FSelector
        Property Name : String Read FName Write FName

    { TWebWidgetReferences }

    TWebWidgetReferences = Class ( TOwnedCollection ):
        private
        function GetReferenceItem ( aIndex : Integer ) : TReferenceItem
        procedure SetReferenceItem ( aIndex : Integer ; AValue : TReferenceItem )
        protected
        public
        Property Items [ aIndex : Integer ] : TReferenceItem Read GetReferenceItem Write SetReferenceItem

    { TCustomWebWidget }

    TCustomWebWidget = Class ( TComponent ):
        private
        const MaxEvents = 66
        private
        FElementID , FParentID , FClasses : String
        FAfterRenderHTML : TNotifyEvent
        FAfterUnRenderHTML : TNotifyEvent
        FBeforeRenderHTML : TNotifyEvent
        FBeforeUnRenderHTML : TNotifyEvent
        FStyleRefresh : TStyleRefresh
        FStyles : TWebWidgetStyles
        FReferences : TWebWidgetReferences
        FMyEvents : Array [ 0 .. MaxEvents ] of THTMLNotifyEvent
        FVisible : Boolean
        procedure SetVisible ( AValue : Boolean )
        function GetClasses : String
        function GetHaveReferences : Boolean
        function GetHTMLEvent ( AIndex : Integer ) : THTMLNotifyEvent
        function GetParentID : String
        function GetElementID : String
        function GetReferences : TWebWidgetReferences
        procedure SetClasses ( AValue : String )
        procedure SetElementID ( AValue : String )
        procedure SetHTMLEvent ( AIndex : Integer ; AValue : THTMLNotifyEvent )
        procedure SetParentID ( AValue : String )
        procedure SetReferences ( AValue : TWebWidgetReferences )
        procedure SetStyles ( AValue : TWebWidgetStyles )
        // This protected section is not meant to be made public
        protected
        function CreateStyles : TWebWidgetStyles; virtual;
        Function CreateReferences : TWebWidgetReferences; virtual;
        public
        Constructor Create ( aOwner : TComponent ); override;
        // This protected section can be published in descendents
        Destructor Destroy; override;
        protected
        // Parent or Element ID: Will be used when determining the HTML element when rendering.
        // Only one of the Parent or Element ID can be set.
        Property ParentID : String Read GetParentID Write SetParentID
        Property ElementID : String Read GetElementID Write SetElementID
        // When reading, returns the actual classes if rendered.
        // When rendering, these classes are added to any existing ones if the element exists.
        Property Classes : String Read GetClasses Write SetClasses
        // Apply these styles when rendering. Depending on StyleRefresh, styles are imported from actual element.
        Property Styles : TWebWidgetStyles Read FStyles Write SetStyles
        // When rendering, should we refresh styles ?
        Property StyleRefresh : TStyleRefresh Read FStyleRefresh Write FStyleRefresh
        // Possible references to sub widgets, based on CSS selectors
        Property References : TWebWidgetReferences Read GetReferences write SetReferences
        // Events of TWebWidget
        Property BeforeRenderHTML : TNotifyEvent Read FBeforeRenderHTML Write FBeforeRenderHTML
        Property AfterRenderHTML : TNotifyEvent Read FAfterRenderHTML Write FAfterRenderHTML
        Property BeforeUnRenderHTML : TNotifyEvent Read FBeforeUnRenderHTML Write FBeforeUnRenderHTML
        Property AfterUnRenderHTML : TNotifyEvent Read FAfterUnRenderHTML Write FAfterUnRenderHTML
        // HTML DOM events
        Property OnAbort : THTMLNotifyEvent Index 0 Read GetHTMLEvent Write SetHTMLEvent
        Property OnAnimationCancel : THTMLNotifyEvent Index 1 Read GetHTMLEvent Write SetHTMLEvent
        Property OnAnimationEnd : THTMLNotifyEvent Index 2 Read GetHTMLEvent Write SetHTMLEvent
        Property OnAnimationIteration : THTMLNotifyEvent Index 3 Read GetHTMLEvent Write SetHTMLEvent
        Property OnAnimationStart : THTMLNotifyEvent Index 4 Read GetHTMLEvent Write SetHTMLEvent
        Property OnAuxClick : THTMLNotifyEvent Index 5 Read GetHTMLEvent Write SetHTMLEvent
        Property OnBlur : THTMLNotifyEvent Index 6 Read GetHTMLEvent Write SetHTMLEvent
        Property OnCancel : THTMLNotifyEvent Index 7 Read GetHTMLEvent Write SetHTMLEvent
        Property OnCanPlay : THTMLNotifyEvent Index 8 Read GetHTMLEvent Write SetHTMLEvent
        Property OnCanPlayThrough : THTMLNotifyEvent Index 9 Read GetHTMLEvent Write SetHTMLEvent
        Property OnChange : THTMLNotifyEvent Index 10 Read GetHTMLEvent Write SetHTMLEvent
        Property OnClick : THTMLNotifyEvent Index 11 Read GetHTMLEvent Write SetHTMLEvent
        Property OnCompositionEnd : THTMLNotifyEvent Index 12 Read GetHTMLEvent Write SetHTMLEvent
        Property OnCompositionStart : THTMLNotifyEvent Index 13 Read GetHTMLEvent Write SetHTMLEvent
        Property OnCompositionUpdate : THTMLNotifyEvent Index 14 Read GetHTMLEvent Write SetHTMLEvent
        Property OnContextMenu : THTMLNotifyEvent Index 15 Read GetHTMLEvent Write SetHTMLEvent
        Property OnCopy : THTMLNotifyEvent Index 16 Read GetHTMLEvent Write SetHTMLEvent
        Property OnCut : THTMLNotifyEvent Index 17 Read GetHTMLEvent Write SetHTMLEvent
        Property OnCueChange : THTMLNotifyEvent Index 18 Read GetHTMLEvent Write SetHTMLEvent
        Property OnDblClick : THTMLNotifyEvent Index 19 Read GetHTMLEvent Write SetHTMLEvent
        Property OnDurationChange : THTMLNotifyEvent Index 20 Read GetHTMLEvent Write SetHTMLEvent
        Property OnEnded : THTMLNotifyEvent Index 21 Read GetHTMLEvent Write SetHTMLEvent
        Property OnError : THTMLNotifyEvent Index 22 Read GetHTMLEvent Write SetHTMLEvent
        Property OnFocus : THTMLNotifyEvent Index 23 Read GetHTMLEvent Write SetHTMLEvent
        Property OnFocusIn : THTMLNotifyEvent Index 24 Read GetHTMLEvent Write SetHTMLEvent
        Property OnFocusOut : THTMLNotifyEvent Index 25 Read GetHTMLEvent Write SetHTMLEvent
        Property OnGotPointerCapture : THTMLNotifyEvent Index 26 Read GetHTMLEvent Write SetHTMLEvent
        Property OnInput : THTMLNotifyEvent Index 27 Read GetHTMLEvent Write SetHTMLEvent
        Property OnInvalid : THTMLNotifyEvent Index 28 Read GetHTMLEvent Write SetHTMLEvent
        Property OnKeyDown : THTMLNotifyEvent Index 29 Read GetHTMLEvent Write SetHTMLEvent
        Property OnKeyPress : THTMLNotifyEvent Index 30 Read GetHTMLEvent Write SetHTMLEvent
        Property OnKeyUp : THTMLNotifyEvent Index 31 Read GetHTMLEvent Write SetHTMLEvent
        Property OnLoad : THTMLNotifyEvent Index 32 Read GetHTMLEvent Write SetHTMLEvent
        Property OnLoadedData : THTMLNotifyEvent Index 33 Read GetHTMLEvent Write SetHTMLEvent
        Property OnLoadedMetaData : THTMLNotifyEvent Index 34 Read GetHTMLEvent Write SetHTMLEvent
        Property OnLoadend : THTMLNotifyEvent Index 35 Read GetHTMLEvent Write SetHTMLEvent
        Property OnLoadStart : THTMLNotifyEvent Index 36 Read GetHTMLEvent Write SetHTMLEvent
        Property OnLostPointerCapture : THTMLNotifyEvent Index 37 Read GetHTMLEvent Write SetHTMLEvent
        Property OnMouseDown : THTMLNotifyEvent Index 38 Read GetHTMLEvent Write SetHTMLEvent
        Property OnMouseEnter : THTMLNotifyEvent Index 39 Read GetHTMLEvent Write SetHTMLEvent
        Property OnMouseLeave : THTMLNotifyEvent Index 40 Read GetHTMLEvent Write SetHTMLEvent
        Property OnMouseMove : THTMLNotifyEvent Index 41 Read GetHTMLEvent Write SetHTMLEvent
        Property OnMouseOut : THTMLNotifyEvent Index 42 Read GetHTMLEvent Write SetHTMLEvent
        Property OnMouseUp : THTMLNotifyEvent Index 43 Read GetHTMLEvent Write SetHTMLEvent
        Property OnOverFlow : THTMLNotifyEvent Index 44 Read GetHTMLEvent Write SetHTMLEvent
        Property OnPaste : THTMLNotifyEvent Index 45 Read GetHTMLEvent Write SetHTMLEvent
        Property OnPause : THTMLNotifyEvent Index 46 Read GetHTMLEvent Write SetHTMLEvent
        Property OnPlay : THTMLNotifyEvent Index 47 Read GetHTMLEvent Write SetHTMLEvent
        Property OnPointerCancel : THTMLNotifyEvent Index 48 Read GetHTMLEvent Write SetHTMLEvent
        Property OnPointerDown : THTMLNotifyEvent Index 49 Read GetHTMLEvent Write SetHTMLEvent
        Property OnPointerEnter : THTMLNotifyEvent Index 50 Read GetHTMLEvent Write SetHTMLEvent
        Property OnPointerLeave : THTMLNotifyEvent Index 51 Read GetHTMLEvent Write SetHTMLEvent
        Property OnPointerMove : THTMLNotifyEvent Index 52 Read GetHTMLEvent Write SetHTMLEvent
        Property OnPointerOut : THTMLNotifyEvent Index 53 Read GetHTMLEvent Write SetHTMLEvent
        Property OnPointerOver : THTMLNotifyEvent Index 54 Read GetHTMLEvent Write SetHTMLEvent
        Property OnPointerUp : THTMLNotifyEvent Index 55 Read GetHTMLEvent Write SetHTMLEvent
        Property OnReset : THTMLNotifyEvent Index 56 Read GetHTMLEvent Write SetHTMLEvent
        Property OnResize : THTMLNotifyEvent Index 57 Read GetHTMLEvent Write SetHTMLEvent
        Property OnScroll : THTMLNotifyEvent Index 58 Read GetHTMLEvent Write SetHTMLEvent
        Property OnSelect : THTMLNotifyEvent Index 59 Read GetHTMLEvent Write SetHTMLEvent
        Property OnSubmit : THTMLNotifyEvent Index 60 Read GetHTMLEvent Write SetHTMLEvent
        Property OnTouchStart : THTMLNotifyEvent Index 61 Read GetHTMLEvent Write SetHTMLEvent
        Property OnTransitionCancel : THTMLNotifyEvent Index 62 Read GetHTMLEvent Write SetHTMLEvent
        Property OnTransitionEnd : THTMLNotifyEvent Index 63 Read GetHTMLEvent Write SetHTMLEvent
        Property OnTransitionRun : THTMLNotifyEvent Index 64 Read GetHTMLEvent Write SetHTMLEvent
        Property OnTransitionStart : THTMLNotifyEvent Index 65 Read GetHTMLEvent Write SetHTMLEvent
        Property OnWheel : THTMLNotifyEvent Index 66 Read GetHTMLEvent Write SetHTMLEvent
    TCustomWebWidgetClass = Class of TCustomWebWidget

    { TWebWidget }

    TWebWidget = Class ( TCustomWebWidget ):
        published
        // Properties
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
    TWebWidgetClass = Class of TWebWidget

    { TContainerWidget }

    TContainerWidget = Class ( TWebWidget ):
        private
        const KnownStyleCount = 6
        Const KnownStyles : Array [ 0 .. KnownStyleCount ] of string = ( 'min-width' , 'max-width' , 'min-height' , 'max-height' , 'display' , 'width' , 'height' )

        function GetKnownStyle ( AIndex : Integer ) : String
        procedure SetKnownStyle ( AIndex : Integer ; AValue : String )
        public
        constructor Create ( aOwner : TComponent ); override;
        Property MinWidth : String Index 0 Read GetKnownStyle Write SetKnownStyle
        Property MaxWidth : String Index 1 Read GetKnownStyle Write SetKnownStyle
        Property MinHeight : String Index 2 Read GetKnownStyle Write SetKnownStyle
        Property MaxHeight : String Index 3 Read GetKnownStyle Write SetKnownStyle
        Property Display : String Index 4 Read GetKnownStyle Write SetKnownStyle
        Property Width : String Index 5 Read GetKnownStyle Write SetKnownStyle
        Property Height : String Index 6 Read GetKnownStyle Write SetKnownStyle

    { TCustomTemplateWidget }

    TCustomTemplateWidget = Class ( TWebWidget ):
        private
        FContainerTag : String
        procedure SetContainerTag ( AValue : String )
        protected
        // When set, a tag will be created and the template will be rendered below this tag.
        Property ContainerTag : String Read FContainerTag Write SetContainerTag
        public

    { TSimpleTemplateWidget }

    TSimpleTemplateWidget = Class ( TCustomTemplateWidget ):
        private
        FTemplate : String
        procedure SetTemplate ( AValue : String )
        public
        Property References
        published
        // The template.
        Property Template : String Read FTemplate Write SetTemplate
        Property ContainerTag

    TTemplateWidget = Class ( TCustomTemplateWidget ):
        private
        FTemplate : TStrings
        procedure SetTemplate ( AValue : TStrings )
        protected
        public
        Constructor Create ( aOwner : TComponent ); override;
        Destructor Destroy; override;
        Property References
        published
        // The template.
        Property Template : TStrings Read FTemplate Write SetTemplate
        Property ContainerTag

    { TCustomLoopTemplateWidget }

    { TLoopTemplateValue }

    TLoopTemplateValue = Class:
        public
        Index : Integer
        Name : String
        Value : String
    TGetLoopTemplateValueEvent = Procedure ( Sender : TObject ; aValue : TLoopTemplateValue ) of object

    { TLoopTemplateGroup }

    TLoopTemplateGroup = class ( TCollectionItem ):
        private
        FFooterTemplate : String
        FHeaderTemplate : String
        FName : string
        procedure SetFooterTemplate ( AValue : String )
        procedure SetHeaderTemplate ( AValue : String )
        procedure SetName ( AValue : string )
        public
        function GetDisplayName : string; override;
        Procedure Assign ( Source : TPersistent ); override;
        published
        Property Name : string Read FName Write SetName
        Property HeaderTemplate : String Read FHeaderTemplate Write SetHeaderTemplate
        Property FooterTemplate : String Read FFooterTemplate Write SetFooterTemplate

    { TLoopTemplateGroupList }

    TLoopTemplateGroupList = class ( TOwnedCollection ):
        private
        function GetG ( aIndex : Integer ) : TLoopTemplateGroup
        procedure SetG ( aIndex : Integer ; AValue : TLoopTemplateGroup )
        protected
        procedure Update ( Item : TCollectionItem ); override;
        public
        Function IndexOfGroup ( const aName : string ) : Integer
        Function FindGroup ( const aName : string ) : TLoopTemplateGroup
        Function GetGroup ( const aName : string ) : TLoopTemplateGroup
        Function AddGroup ( Const aName , aHeader , aFooter : String ) : TLoopTemplateGroup
        Property Groups [ aIndex : Integer ] : TLoopTemplateGroup Read GetG Write SetG
        default

    TCustomLoopTemplateWidget = Class ( TCustomTemplateWidget ):
        private
        FFooter : String
        FGroups : TLoopTemplateGroupList
        FHeader : String
        FOnGetValue : TGetLoopTemplateValueEvent
        FTemplate : String
        procedure SetFooter ( AValue : String )
        procedure SetGroups ( AValue : TLoopTemplateGroupList )
        procedure SetHeader ( AValue : String )
        procedure SetTemplate ( AValue : String )
        protected
        protected
        // Template support
        Class Function CreateGroups ( aOwner : TComponent ) : TLoopTemplateGroupList; virtual;
        public
        Constructor Create ( aOwner : TComponent ); override;
        Destructor Destroy; override;
        protected
        // The templates.
        Property Groups : TLoopTemplateGroupList Read FGroups Write SetGroups
        Property HeaderTemplate : String Read FHeader Write SetHeader
        Property ItemTemplate : String Read FTemplate Write SetTemplate
        Property FooterTemplate : String Read FFooter Write SetFooter
        Property OnGetValue : TGetLoopTemplateValueEvent Read FOnGetValue Write FOnGetValue

    { TSimpleLoopTemplateWidget }

    { TSimpleLoopTemplateGroup }

    TSimpleLoopTemplateGroup = Class ( TLoopTemplateGroup ):
        private
        FGroupValueTemplate : String
        procedure SetGroupValueTemplate ( AValue : String )
        published
        Property GroupValueTemplate : String Read FGroupValueTemplate Write SetGroupValueTemplate

    TSimpleLoopTemplateWidget = Class ( TCustomLoopTemplateWidget ):
        private
        FItemCount : Integer
        FOnGetGroupValue : TGetLoopTemplateValueEvent
        procedure SetItemCount ( AValue : Integer )
        published
        Property ItemCount : Integer Read FItemCount Write SetItemCount
        Property Groups
        Property HeaderTemplate
        Property ItemTemplate
        Property FooterTemplate
        Property OnGetValue
        Property OnGetGroupValue : TGetLoopTemplateValueEvent Read FOnGetGroupValue Write FOnGetGroupValue
        Property References
        Property ContainerTag

    { TListLoopTemplateWidget }
type
    TListKind = ( lkCollection , lkFPList , lkList , lkObjectArray , lkJSArray )
    TValueMode = ( vmRTTI , vmProperty )

    TListLoopTemplateWidget = Class ( TCustomLoopTemplateWidget ):
        published
        Property HeaderTemplate
        Property ItemTemplate
        Property FooterTemplate
        Property OnGetValue

implementation

uses TypInfo

resourcestring
    SErrUnknownTemplateGroup = 'Unknown template group item: "%s"'
    SErrDuplicateTemplateGroup = 'Duplicate template group item: "%s"'

    { TSimpleLoopTemplateGroup }

procedure TSimpleLoopTemplateGroup . SetGroupValueTemplate ( AValue : String ):
    if FGroupValueTemplate = AValue then:
        Exit
    FGroupValueTemplate := AValue
    Changed ( False )

{ TLoopTemplateGroupList }

function TLoopTemplateGroupList . GetG ( aIndex : Integer ) : TLoopTemplateGroup:
    Result := TLoopTemplateGroup ( Items [ aIndex ] )

procedure TLoopTemplateGroupList . SetG ( aIndex : Integer ; AValue : TLoopTemplateGroup ):
    Items [ aIndex ] := aValue

procedure TLoopTemplateGroupList . Update ( Item : TCollectionItem ):
    inherited Update ( Item )

function TLoopTemplateGroupList . IndexOfGroup ( const aName : string ) : Integer:
    Result := Count - 1
    While ( Result >= 0 ) and Not SameText ( GetG ( Result ) . Name , aName ) do:
        Dec ( Result )

function TLoopTemplateGroupList . FindGroup ( const aName : string ) : TLoopTemplateGroup:

    var
        Idx : Integer

    Idx := IndexOfGroup ( aName )
    if ( Idx = - 1 ) then:
        Result := Nil
    else:
        Result := GetG ( Idx )

function TLoopTemplateGroupList . GetGroup ( const aName : string ) : TLoopTemplateGroup:
    Result := FindGroup ( aName )
    if ( Result = Nil ) then:
        raise EWidgets . CreateFmt ( SErrUnknownTemplateGroup , [ aName ] )

function TLoopTemplateGroupList . AddGroup ( const aName , aHeader , aFooter : String ) : TLoopTemplateGroup:
    if IndexOfGroup ( aName ) <> - 1 then:
        raise EWidgets . CreateFmt ( SErrDuplicateTemplateGroup , [ aName ] )
    Result := add as TLoopTemplateGroup
    Result . Name := aName
    Result . FFooterTemplate := aFooter
    Result . HeaderTemplate := aHeader

{ TLoopTemplateGroup }

procedure TLoopTemplateGroup . SetFooterTemplate ( AValue : String ):
    if FFooterTemplate = AValue then:
        Exit
    FFooterTemplate := AValue
    Changed ( False )

procedure TLoopTemplateGroup . SetHeaderTemplate ( AValue : String ):
    if FHeaderTemplate = AValue then:
        Exit
    FHeaderTemplate := AValue
    Changed ( False )

procedure TLoopTemplateGroup . SetName ( AValue : string ):
    if FName = AValue then:
        Exit
    if Assigned ( Collection ) then:
        if TLoopTemplateGroupList ( Collection ) . IndexOfGroup ( aValue ) <> - 1 then:
            raise EWidgets . CreateFmt ( SErrDuplicateTemplateGroup , [ aValue ] )
    FName := AValue

function TLoopTemplateGroup . GetDisplayName : string:
    Result := Name
    if Result = '' then:
        Result := Inherited GetDisplayName

procedure TLoopTemplateGroup . Assign ( Source : TPersistent ):

    var
        G : TLoopTemplateGroup

    if Source is TLoopTemplateGroup then:
        G := Source as TLoopTemplateGroup
        FName := G . Name
        FHeaderTemplate := G . HeaderTemplate
        FFooterTemplate := G . FooterTemplate
    else:
        inherited Assign ( Source )

{ TSimpleLoopTemplateWidget }

procedure TSimpleLoopTemplateWidget . SetItemCount ( AValue : Integer ):
    if FItemCount = AValue then:
        Exit
    FItemCount := AValue

{ TCustomLoopTemplateWidget }

procedure TCustomLoopTemplateWidget . SetTemplate ( AValue : String ):
    if FTemplate = aValue then:
        exit
    FTemplate := aValue

class function TCustomLoopTemplateWidget . CreateGroups ( aOwner : TComponent ) : TLoopTemplateGroupList:
    Result := TLoopTemplateGroupList . Create ( aOwner , TLoopTemplateGroup )

procedure TCustomLoopTemplateWidget . SetFooter ( AValue : String ):
    if FFooter = AValue then:
        Exit
    FFooter := AValue

procedure TCustomLoopTemplateWidget . SetGroups ( AValue : TLoopTemplateGroupList ):
    if FGroups = AValue then:
        Exit
    FGroups . Assign ( AValue )

procedure TCustomLoopTemplateWidget . SetHeader ( AValue : String ):
    if FHeader = AValue then:
        Exit
    FHeader := AValue

constructor TCustomLoopTemplateWidget . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    FGroups := CreateGroups ( Self )

destructor TCustomLoopTemplateWidget . Destroy:
    FreeAndNil ( FGroups )
    inherited Destroy

{ TSimpleTemplateWidget }

procedure TSimpleTemplateWidget . SetTemplate ( AValue : String ):

    FTemplate := AValue

{ TWebWidgetReferences }

function TWebWidgetReferences . GetReferenceItem ( aIndex : Integer ) : TReferenceItem:
    Result := TReferenceItem ( Inherited Items [ aIndex ] )

procedure TWebWidgetReferences . SetReferenceItem ( aIndex : Integer ; AValue : TReferenceItem ):
    Items [ aIndex ] := aValue

{ TReferenceItem }

function TReferenceItem . GetDisplayName : string:
    Result := Name
    if Result = '' then:
        Result := inherited GetDisplayName

procedure TReferenceItem . Assign ( Source : TPersistent ):

    var
        RI : TReferenceItem absolute source

    if Source is TReferenceItem then:
        FName := RI . Name
        FSelector := RI . Selector

{ TCustomTemplateWidget }

procedure TCustomTemplateWidget . SetContainerTag ( AValue : String ):
    if FContainerTag = AValue then:
        Exit
    FContainerTag := AValue

{ TTemplateWidget }

procedure TTemplateWidget . SetTemplate ( AValue : TStrings ):
    if FTemplate = AValue then:
        Exit
    FTemplate . Assign ( AValue )

constructor TTemplateWidget . Create ( aOwner : TComponent ):

    inherited Create ( aOwner )
    FTemplate := TStringList . Create
    FContainerTag := ''

destructor TTemplateWidget . Destroy:

    FreeAndNil ( FTemplate )
    inherited Destroy

{ TContainerWidget }

function TContainerWidget . GetKnownStyle ( AIndex : Integer ) : String:

    var
        S : TStyleItem
    S := Styles . FindStyle ( KnownStyles [ aIndex ] )
    if Assigned ( S ) then:
        Result := S . Value

procedure TContainerWidget . SetKnownStyle ( AIndex : Integer ; AValue : String ):

    Styles . EnsureStyle ( KnownStyles [ aIndex ] ) . Value := aValue

constructor TContainerWidget . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    MinWidth := '32px'
    MinHeight := '12px'
    Width := '50%'
    Height := '50%'

{ TWebWidgetStyles }

function TWebWidgetStyles . GetStyleItem ( aIndex : Integer ) : TStyleItem:
    Result := TStyleItem ( Items [ Aindex ] )

procedure TWebWidgetStyles . SetStyleItem ( aIndex : Integer ; AValue : TStyleItem ):
    Items [ aIndex ] := aValue

function TWebWidgetStyles . Add ( const aName : String ; const aValue : String ) : TStyleItem:
    Result := ( Inherited Add ) as TStyleItem
    // Don't use Name
    Result . FName := aName
    if aValue <> '' then:
        Result . Value := aValue
    // will trigger markdirty

function TWebWidgetStyles . EnsureStyle ( const aName : String ; const aValue : String ) : TStyleItem:
    Result := FindStyle ( aName )
    if Result = Nil then:
        Result := Add ( aName , aValue )
    else if AValue <> '' then:
        Result . Value := aValue

function TWebWidgetStyles . IndexOfStyle ( const aName : String ) : integer:

    Result := Count - 1
    While ( Result >= 0 ) and not SameText ( aName , GetStyleItem ( Result ) . Name ) do:
        Dec ( Result )

function TWebWidgetStyles . FindStyle ( aName : String ) : TStyleItem:

    var
        Idx : integer

    Idx := IndexOfStyle ( aName )
    If Idx = - 1 then:
        Result := Nil
    else:
        Result := GetStyleItem ( Idx )

{ TStyleItem }

procedure TStyleItem . MarkDirty:

function TStyleItem . GetDisplayName : string:
    Result := Name
    if Result = '' then:
        Result := inherited GetDisplayName

procedure TStyleItem . SetValue ( AValue : String ):
    if FValue = AValue then:
        Exit
    FValue := aValue
    MarkDirty

procedure TStyleItem . SetPriority ( AValue : TStylePriority ):
    if FPriority = AValue then:
        Exit
    FPriority := AValue
    MarkDirty

procedure TStyleItem . SetName ( AValue : String ):
    if aValue = FName then:
        Exit
    FName := AValue
    MarkDirty

procedure TStyleItem . Assign ( Source : TPersistent ):

    var
        SI : TStyleItem absolute source

    if Source is TStyleItem then:
        FName := SI . FName
        FValue := SI . FValue
        FImported := SI . FImported
    else:
        inherited Assign ( Source )

{ TCustomWebWidget }

function TCustomWebWidget . GetHaveReferences : Boolean:

    Result := Assigned ( FReferences )

function TCustomWebWidget . GetHTMLEvent ( AIndex : Integer ) : THTMLNotifyEvent:

    Result := nil
    if ( aIndex >= 0 ) and ( aIndex <= MaxEvents ) then:
        Result := FMyEvents [ aindex ]

function TCustomWebWidget . GetClasses : String:
    Result := FClasses

function TCustomWebWidget . GetParentID : String:

    Result := FParentID

function TCustomWebWidget . GetElementID : String:

    Result := FElementID

function TCustomWebWidget . GetReferences : TWebWidgetReferences:
    Result := FReferences

procedure TCustomWebWidget . SetClasses ( AValue : String ):
    FClasses := aValue

procedure TCustomWebWidget . SetElementID ( AValue : String ):
    if ( FElementID = AValue ) then:
        Exit
    FElementID := AValue

procedure TCustomWebWidget . SetHTMLEvent ( AIndex : Integer ; AValue : THTMLNotifyEvent ):

    if ( aIndex < 0 ) or ( aIndex > MaxEvents ) then:
        exit
    FMyEvents [ aIndex ] := aValue

procedure TCustomWebWidget . SetParentID ( AValue : String ):

    if ( FParentID = AValue ) then:
        exit
    FParentID := aValue

procedure TCustomWebWidget . SetReferences ( AValue : TWebWidgetReferences ):
    if ( aValue = FReferences ) then:
        exit
    References . Assign ( aValue )

procedure TCustomWebWidget . SetStyles ( AValue : TWebWidgetStyles ):
    if FStyles = AValue then:
        Exit
    FStyles . Assign ( AValue )

procedure TCustomWebWidget . SetVisible ( AValue : Boolean ):

    if aValue = FVisible then:
        Exit
    FVisible := aValue

function TCustomWebWidget . CreateStyles : TWebWidgetStyles:
    Result := TWebWidgetStyles . Create ( Self , TStyleItem )

function TCustomWebWidget . CreateReferences : TWebWidgetReferences:
    Result := TWebWidgetReferences . Create ( Self , TReferenceItem )

constructor TCustomWebWidget . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    FReferences := CreateReferences
    FStyles := CreateStyles
    FVisible := True

destructor TCustomWebWidget . Destroy:

    FreeAndNil ( FStyles )
    FreeAndNil ( FReferences )
    inherited Destroy

end.
