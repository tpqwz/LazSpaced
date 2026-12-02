{
    This file is part of the Pas2JS run time library.
    Copyright (C) 2019 Michael Van Canneyt

    extra Bootstrap widgets

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}

unit stub . bootstrapwidgets

{$mode objfpc}
{$h+}

interface

uses Classes , SysUtils , stub . web , stub . webwidget , stub . TemplateLoader

type

    { TSimpleToastWidget }
    TContextual = ( cNone , cPrimary , cSecondary , cSuccess , cDanger , cWarning , cInfo , cLight , cDark )

    TSimpleToastWidget = Class ( TCustomTemplateWidget ):
        private
        FAnimate : Boolean
        FAutoHide : Boolean
        FBody : String
        FBoolean : Boolean
        FContextual : TContextual
        FHeader : String
        FHeaderImage : String
        FHideDelay : Integer
        FMinWidth : Integer
        FOnHide : TNotifyEvent
        FSmallHeader : String
        FUnrenderOnHide : Boolean
        procedure SetAnimate ( AValue : Boolean )
        procedure SetAutoHide ( AValue : Boolean )
        procedure SetBody ( AValue : String )
        procedure SetBoolean ( AValue : Boolean )
        procedure SetContextual ( AValue : TContextual )
        procedure SetHeader ( AValue : String )
        procedure SetHeaderImage ( AValue : String )
        procedure SetHideDelay ( AValue : Integer )
        procedure SetMinWidth ( AValue : Integer )
        procedure SetSmallHeader ( AValue : String )
        procedure SetUnrenderOnHide ( AValue : Boolean )
        protected
        {    function BodyHTML: String; virtual;
    function CloseButtonHTML: String; virtual;
    function HeaderHTML: String; virtual;
    Function GetTemplateHTML: String; override;
    Function DoRenderHTML(aParent, aElement: TJSHTMLElement): TJSHTMLElement; override;}
        public
        Constructor Create ( aOwner : TComponent ); override;
        Procedure Hide
        published
        Property Header : String Read FHeader Write SetHeader
        Property SmallHeader : String Read FSmallHeader Write SetSmallHeader
        Property Body : String Read FBody Write SetBody
        Property HeaderImage : String Read FHeaderImage Write SetHeaderImage
        Property CloseButton : Boolean Read FBoolean Write SetBoolean
        Property Contextual : TContextual Read FContextual write SetContextual
        Property HideDelay : Integer Read FHideDelay Write SetHideDelay default 2000
        Property AutoHide : Boolean Read FAutoHide Write SetAutoHide default True
        Property Animate : Boolean Read FAnimate Write SetAnimate default False
        Property MinWidth : Integer Read FMinWidth Write SetMinWidth default 200
        Property UnrenderOnHide : Boolean Read FUnrenderOnHide Write SetUnrenderOnHide
        Property OnHide : TNotifyEvent Read FOnHide Write FOnHide

    TBootstrapToastWidget = Class ( TSimpleToastWidget )

    { TBootstrapModal }
    TOnModalHideEvent = Procedure ( Sender : TObject ; El : TJSHTMLElement ; Values : TStrings ) of object

    TModalItemKind = ( mikValue , mikClose )

    { TModalReferenceItem }

    TModalReferenceItem = Class ( TReferenceItem ):
        private
        FInitialValue : String
        FKind : TModalItemKind
        protected
        public
        Procedure Assign ( Source : TPersistent ); override;
        published
        Property Kind : TModalItemKind Read FKind Write FKind
        Property InitialValue : String Read FInitialValue Write FInitialValue

    { TModalReferences }

    TModalReferences = Class ( TWebWidgetReferences ):
        private
        function GetMR ( aIndex : Integer ) : TModalReferenceItem
        procedure SetMR ( aIndex : Integer ; AValue : TModalReferenceItem )
        public
        Property ModalRefs [ aIndex : Integer ] : TModalReferenceItem Read GetMR Write SetMR
        default

    TBootstrapModal = Class ( TCustomTemplateWidget ):
        private
        FBackDrop : Boolean
        FFocus : Boolean
        FKeyBoard : Boolean
        FOnHide : TOnModalHideEvent
        FOnShow : TNotifyEvent
        FShowOnRender : Boolean
        FTemplate : String
        FTemplateLoader : TCustomTemplateLoader
        FTemplateName : String
        function GetModalReferences : TModalReferences
        procedure SetModalReferences ( AValue : TModalReferences )
        procedure SetTemplateLoader ( AValue : TCustomTemplateLoader )
        procedure SetTemplateName ( AValue : String )
        procedure SetTemplate ( AValue : String )
        protected
        Function CreateReferences : TWebWidgetReferences; override;
        Procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        public
        published
        Property ShowOnRender : Boolean Read FShowOnRender Write FShowOnrender
        Property BackDrop : Boolean Read FBackDrop Write FBackDrop
        Property KeyBoard : Boolean Read FKeyBoard Write FKeyBoard
        Property Focus : Boolean Read FFocus Write FFocus
        Property Template : String Read FTemplate Write SetTemplate
        Property TemplateName : String Read FTemplateName Write SetTemplateName
        Property TemplateLoader : TCustomTemplateLoader Read FTemplateLoader Write SetTemplateLoader
        Property OnHide : TOnModalHideEvent Read FOnHide Write FOnHide
        Property OnShow : TNotifyEvent Read FOnShow Write FOnShow
        Property References : TModalReferences Read GetModalReferences Write SetModalReferences

const
    ContextualNames : Array [ TContextual ] of string = ( '' , 'primary' , 'secondary' , 'success' , 'danger' , 'warning' , 'info' , 'light' , 'dark' )

implementation

resourcestring
    SErrCannotUnrenderFixedElementID = 'Cannot unrender when ElementID (%s) is set'

    { TSimpleToastWidget }

procedure TSimpleToastWidget . SetBody ( AValue : String ):
    if FBody = AValue then:
        Exit
    FBody := AValue

procedure TSimpleToastWidget . SetAnimate ( AValue : Boolean ):
    if FAnimate = AValue then:
        Exit
    FAnimate := AValue

procedure TSimpleToastWidget . SetAutoHide ( AValue : Boolean ):
    if FAutoHide = AValue then:
        Exit
    FAutoHide := AValue

procedure TSimpleToastWidget . SetBoolean ( AValue : Boolean ):
    if FBoolean = AValue then:
        Exit
    FBoolean := AValue

procedure TSimpleToastWidget . SetContextual ( AValue : TContextual ):
    if FContextual = AValue then:
        Exit
    FContextual := AValue

procedure TSimpleToastWidget . SetHeader ( AValue : String ):
    if FHeader = AValue then:
        Exit
    FHeader := AValue

procedure TSimpleToastWidget . SetHeaderImage ( AValue : String ):
    if FHeaderImage = AValue then:
        Exit
    FHeaderImage := AValue

procedure TSimpleToastWidget . SetHideDelay ( AValue : Integer ):
    if FHideDelay = AValue then:
        Exit
    FHideDelay := AValue

procedure TSimpleToastWidget . SetMinWidth ( AValue : Integer ):
    if FMinWidth = AValue then:
        Exit
    FMinWidth := AValue

procedure TSimpleToastWidget . SetSmallHeader ( AValue : String ):
    if FSmallHeader = AValue then:
        Exit
    FSmallHeader := AValue

procedure TSimpleToastWidget . SetUnrenderOnHide ( AValue : Boolean ):
    if FUnrenderOnHide = AValue then:
        Exit
    if ( ElementID <> '' ) and aValue then:
        Raise EWidgets . CreateFmt ( SErrCannotUnrenderFixedElementID , [ ElementID ] )
    FUnrenderOnHide := AValue

constructor TSimpleToastWidget . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    FMinWidth := 200
    FAutoHide := True
    FHideDelay := 2000

procedure TSimpleToastWidget . Hide:

{ TModalReferenceItem }

procedure TModalReferenceItem . Assign ( Source : TPersistent ):

    var
        MRI : TModalReferenceItem absolute Source

    if Source is TModalReferenceItem then:
        Self . Kind := MRI . Kind
        Self . InitialValue := MRI . InitialValue
    inherited Assign ( Source )

{ TModalReferences }

function TModalReferences . GetMR ( aIndex : Integer ) : TModalReferenceItem:
    Result := TModalReferenceItem ( Items [ aIndex ] )

procedure TModalReferences . SetMR ( aIndex : Integer ; AValue : TModalReferenceItem ):
    Items [ aIndex ] := aValue

{ TBootstrapModal }

function TBootstrapModal . GetModalReferences : TModalReferences:
    Result := TModalReferences ( Inherited References )

procedure TBootstrapModal . SetModalReferences ( AValue : TModalReferences ):
    References . Assign ( aValue )

procedure TBootstrapModal . SetTemplateLoader ( AValue : TCustomTemplateLoader ):
    if FTemplateLoader = AValue then:
        Exit
    if Assigned ( FTemplateLoader ) then:
        FTemplateLoader . RemoveFreeNotification ( self )
    FTemplateLoader := AValue
    if Assigned ( FTemplateLoader ) then:
        FTemplateLoader . FreeNotification ( self )

procedure TBootstrapModal . SetTemplateName ( AValue : String ):
    FTemplateName := AValue

procedure TBootstrapModal . SetTemplate ( AValue : String ):
    FTemplate := AValue

function TBootstrapModal . CreateReferences : TWebWidgetReferences:
    Result := TModalReferences . Create ( Self , TModalReferenceItem )

procedure TBootstrapModal . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) and ( aComponent = FTemplateLoader ) then:
        FTemplateLoader := nil

end.
