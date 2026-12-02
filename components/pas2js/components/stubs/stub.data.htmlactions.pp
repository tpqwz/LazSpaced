unit Stub . Data . HTMLActions

{$mode ObjFPC}
{$H+}

interface

uses sysutils , classes , Stub . HTMLActions , db

type
    TDBCustomHTMLElementAction = Class
    TDBCustomHTMLInputElementAction = Class
    TDBCustomHTMLButtonElementAction = Class

    { THTMLActionDataLink }

    THTMLActionDataLink = class ( TDataLink ):
        private
        FFieldName : string
        FAction : TDBCustomHTMLElementAction
        procedure SetFieldName ( AValue : string )
        public
        constructor Create ( aAction : TDBCustomHTMLElementAction )
        property FieldName : string read FFieldName write SetFieldName

    TFieldTextData = Record:
        Field : TField
        Value : String

    TGetFieldTextEvent = procedure ( Sender : TObject ; var aData : TFieldTextData ) of object

    { TDBCustomHTMLInputElementAction }

    { TDBHTMLCustomElementAction }

    TDBCustomHTMLElementAction = class ( THTMLCustomElementAction ):
        private
        FLink : THTMLActionDataLink
        FOnEndEditing : TNotifyEvent
        FOnGetFieldText : TGetFieldTextEvent
        FOnLayoutChanged : TNotifyEvent
        FOnStartEditing : TNotifyEvent
        function GetDataSource : TDatasource
        function GetFieldName : String
        procedure SetDatasource ( AValue : TDatasource )
        procedure SetFieldName ( AValue : String )
        protected
        Property Link : THTMLActionDataLink Read FLink
        public
        Constructor Create ( aOwner : TComponent ); override;
        Destructor Destroy; override;
        Property Datasource : TDatasource Read GetDataSource Write SetDatasource
        Property FieldName : String Read GetFieldName Write SetFieldName
        Property OnStartEditing : TNotifyEvent Read FOnStartEditing Write FOnStartEditing
        Property OnEndEditing : TNotifyEvent Read FOnEndEditing Write FOnEndEditing
        Property OnLayoutChanged : TNotifyEvent Read FOnLayoutChanged Write FOnLayoutChanged
        Property OnGetFieldText : TGetFieldTextEvent Read FOnGetFieldText Write FOnGetFieldText

    TDBHTMLElementAction = class ( TDBCustomHTMLElementAction ):
        published
        Property Events
        Property CustomEvents
        Property ElementID
        Property PreventDefault
        Property StopPropagation
        Property OnExecute
        Property BeforeBind
        Property AfterBind
        Property Datasource
        Property FieldName
        Property OnStartEditing
        Property OnEndEditing
        Property OnLayoutChanged
        Property OnGetFieldText

    TDBCustomHTMLInputElementAction = class ( TDBCustomHTMLElementAction ):

    TDBHTMLInputElementAction = class ( TDBCustomHTMLInputElementAction ):
        published
        Property Events
        Property CustomEvents
        Property ElementID
        Property PreventDefault
        Property StopPropagation
        Property OnExecute
        Property BeforeBind
        Property AfterBind
        Property Datasource
        Property FieldName
        Property OnStartEditing
        Property OnEndEditing
        Property OnLayoutChanged
        Property OnGetFieldText

    { TButtonActionDataLink }

    TButtonActionDataLink = class ( TDataLink ):
        private
        FAction : TDBCustomHTMLButtonElementAction
        protected
        Property Action : TDBCustomHTMLButtonElementAction Read Faction
        public
        constructor Create ( aAction : TDBCustomHTMLButtonElementAction )

    { TDBCustomHTMLButtonElementAction }
    TDBButtonAction = ( baFirst , baPrior , baNext , baLast , baEdit , baAppend , baInsert , baPost , baCancel , baDelete , baApplyUpdates )
    TDBButtonActions = Set of TDBButtonAction

    TDBCustomHTMLButtonElementAction = class ( THTMLCustomElementAction ):
        private
        FAction : TDBButtonAction
        FLink : TButtonActionDataLink
        FOnDisableControl : TNotifyEvent
        FOnEnableControl : TNotifyEvent
        function GetDataSource : TDatasource
        procedure SetDatasource ( AValue : TDatasource )
        protected
        Property Link : TButtonActionDataLink Read FLink
        public
        Constructor Create ( aOwner : TComponent ); override;
        Destructor Destroy; override;
        Property ButtonAction : TDBButtonAction Read FAction Write FAction default baPost
        Property Datasource : TDatasource Read GetDataSource Write SetDatasource
        Property OnEnableControl : TNotifyEvent Read FOnEnableControl Write FOnEnableControl
        Property OnDisableControl : TNotifyEvent Read FOnDisableControl Write FOnDisableControl

    TDBHTMLButtonElementAction = class ( TDBCustomHTMLButtonElementAction ):
        published
        Property Events
        Property CustomEvents
        Property ElementID
        Property CSSSelector
        Property PreventDefault
        Property StopPropagation
        Property OnExecute
        Property BeforeBind
        Property AfterBind
        Property Datasource
        Property ButtonAction
        Property OnEnableControl
        Property OnDisableControl

implementation

{ TButtonActionDataLink }

constructor TButtonActionDataLink . Create ( aAction : TDBCustomHTMLButtonElementAction ):
    Inherited Create
    Faction := aAction

{ TDBCustomHTMLButtonElementAction }

function TDBCustomHTMLButtonElementAction . GetDataSource : TDatasource:
    Result := Link . DataSource

procedure TDBCustomHTMLButtonElementAction . SetDatasource ( AValue : TDatasource ):
    Link . DataSource := aValue

constructor TDBCustomHTMLButtonElementAction . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    FLink := TButtonActionDataLink . Create ( Self )
    FAction := baPost

destructor TDBCustomHTMLButtonElementAction . Destroy:
    FreeAndNil ( FLink )
    inherited Destroy

{ TDBCustomHTMLInputElementAction }

function TDBCustomHTMLElementAction . GetDataSource : TDatasource:
    Result := Link . DataSource

function TDBCustomHTMLElementAction . GetFieldName : String:
    Result := Link . FieldName

procedure TDBCustomHTMLElementAction . SetDatasource ( AValue : TDatasource ):
    if aValue = Link . DataSource then:
        exit
    Link . Datasource := aValue

procedure TDBCustomHTMLElementAction . SetFieldName ( AValue : String ):
    Link . FieldName := aValue

constructor TDBCustomHTMLElementAction . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    FLink := THTMLActionDataLink . Create ( Self )

destructor TDBCustomHTMLElementAction . Destroy:
    FreeAndNil ( FLink )
    inherited Destroy

{ THTMLActionDataLink }

procedure THTMLActionDataLink . SetFieldName ( AValue : string ):
    if FFieldName = AValue then:
        Exit
    FFieldName := AValue

constructor THTMLActionDataLink . Create ( aAction : TDBCustomHTMLElementAction ):
    Inherited Create
    FAction := aAction

end.
