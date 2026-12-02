unit stub . htmlactions

{$mode ObjFPC}
{$H+}
{$WARN 5024 off : Parameter "$1" not used}
interface

uses {$ifdef pas2js} web , {$endif} htmleventnames , Classes , SysUtils

type
    {$ifndef pas2js}
    TJSEvent = Class ( TObject )
    TJSElement = class ( TObject )
    TJSHTMLElement = class ( TJSElement )
    TJSHTMLElementArray = array of TJSHTMLElement

    {$endif}
    THTMLNotifyEvent = Procedure ( Sender : TObject ; Event : TJSEvent ) of object
    THTMLCustomElementActionList = Class

    { THTMLElementAction }

    { THTMLCustomElementAction }

    TForeachHTMLElementDataEx = {$ifdef pas2js} reference to {$endif} procedure ( aElement : TJSHTMLElement ; aData : TObject )
    TForeachHTMLElementData = {$ifdef pas2js} reference to {$endif} procedure ( aElement : TJSHTMLElement )

    THTMLCustomElementAction = class ( TComponent ):
        private
        FActionList : THTMLCustomElementActionList
        FCSSSelector : String
        FCustomEvents : String
        FElementID : String
        FElement : TJSHTMLElement
        FElements : TJSHTMLElementArray
        FEvents : THTMLEvents
        FOnExecute : THTMLNotifyEvent
        FPreventDefault : Boolean
        FStopPropagation : Boolean
        FBeforeBind : TNotifyEvent
        FAfterBind : TNotifyEvent
        function GetIndex : Integer
        procedure SetActionList ( AValue : THTMLCustomElementActionList )
        procedure SetCSSSelector ( AValue : String )
        procedure SetCustomEvents ( AValue : String )
        procedure SetElementID ( AValue : String )
        procedure SetIndex ( AValue : Integer )
        protected
        procedure SetParentComponent ( AParent : TComponent ); override;
        procedure ReadState ( Reader : TReader ); override;
        Procedure BindElementEvents; virtual;
        Procedure DoBeforeBind
        Procedure DoAfterBind
        public
        Destructor Destroy; override;
        function GetParentComponent : TComponent; override;
        function HasParent : Boolean; override;
        Procedure Bind; virtual;
        Procedure BindEvents ( aEl : TJSElement ); virtual;
        procedure HandleEvent ( Event : TJSEvent ); virtual;
        Procedure ForEach ( aCallback : TForeachHTMLElementDataEx ; aData : TObject ); overload;
        Procedure ForEach ( aCallback : TForeachHTMLElementData ); overload;
        Procedure AddClass ( const aClass : String )
        Procedure RemoveClass ( const aClass : String )
        Procedure ToggleClass ( const aClass : String )
        Property ActionList : THTMLCustomElementActionList Read FActionList Write SetActionList
        Property Element : TJSHTMLElement Read FElement
        Property Elements : TJSHTMLElementArray Read FElements
        Property Index : Integer Read GetIndex Write SetIndex
        public
        // These can be published in descendents
        Property Events : THTMLEvents Read FEvents Write FEvents
        Property CustomEvents : String Read FCustomEvents Write SetCustomEvents
        Property ElementID : String Read FElementID Write SetElementID
        Property CSSSelector : String Read FCSSSelector Write SetCSSSelector
        Property OnExecute : THTMLNotifyEvent Read FOnExecute Write FOnExecute
        Property PreventDefault : Boolean Read FPreventDefault Write FPreventDefault default false
        Property StopPropagation : Boolean Read FStopPropagation Write FStopPropagation default false
        property BeforeBind : TNotifyEvent Read FBeforeBind Write FAfterBind
        Property AfterBind : TNotifyEvent Read FAfterBind Write FAfterBind
    THTMLCustomElementActionClass = Class of THTMLCustomElementAction
    THTMLCustomElementActionArray = Array of THTMLCustomElementAction

    THTMLElementAction = Class ( THTMLCustomElementAction ):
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
    THTMLElementActionClass = class of THTMLElementAction

    THTMLGLobalNotifyEvent = Procedure ( Sender : TObject ; Event : TJSEvent ; var Handled : Boolean ) of object

    { THTMLCustomElementActionList }

    THTMLCustomElementActionList = class ( TComponent ):
        private
        FAfterBind : TNotifyEvent
        FBeforeBind : TNotifyEvent
        FList : TFPList
        FOnExecute : THTMLGLobalNotifyEvent
        function GetAction ( aIndex : Integer ) : THTMLCustomElementAction
        function GetActionsCount : Integer
        protected
        class function CreateAction ( aOwner : TComponent ; aClass : THTMLCustomElementActionClass ) : THTMLCustomElementAction; virtual;
        function GetActionIndex ( aAction : THTMLCustomElementAction ) : Integer
        Procedure SetActionIndex ( aAction : THTMLCustomElementAction ; aValue : Integer )
        procedure GetChildren ( Proc : TGetChildProc ; Root : TComponent ); override;
        Procedure AddAction ( aAction : THTMLCustomElementAction ); virtual;
        Procedure RemoveAction ( aAction : THTMLCustomElementAction ); virtual;
        Function ExecuteAction ( aAction : THTMLCustomElementAction ; aEvent : TJSEvent ) : Boolean; reintroduce;
        public
        Constructor Create ( aOwner : TComponent ); override;
        Destructor Destroy; override;
        Procedure Clear
        Function IndexOfElementID ( aID : String ; StartAt : Integer = 0 ) : Integer
        Function FindActionByElementID ( aID : String ; StartAt : Integer = 0 ) : THTMLCustomElementAction
        Function GetActionsForElementID ( aID : String ) : THTMLCustomElementActionArray
        Function NewAction ( aOwner : TComponent ; aClass : THTMLCustomElementActionClass = Nil ) : THTMLCustomElementAction
        Function ActionByName ( aName : String ) : THTMLCustomElementAction
        Property Actions [ aIndex : Integer ] : THTMLCustomElementAction Read GetAction
        Property ActionCount : Integer Read GetActionsCount
        protected
        Property OnExecute : THTMLGLobalNotifyEvent Read FOnExecute Write FOnExecute
        property BeforeBind : TNotifyEvent Read FBeforeBind Write FAfterBind
        Property AfterBind : TNotifyEvent Read FAfterBind Write FAfterBind

    THTMLElementActionList = Class ( THTMLCustomElementActionList ):
        published
        Property OnExecute
        property AfterBind
        property BeforeBind

implementation

{ ----------------------------------------------------------------------
  THTMLCustomElementActionList
  ----------------------------------------------------------------------}

function THTMLCustomElementActionList . GetAction ( aIndex : Integer ) : THTMLCustomElementAction:
    Result := THTMLCustomElementAction ( FList [ aIndex ] )

function THTMLCustomElementActionList . GetActionsCount : Integer:
    Result := FList . Count

function THTMLCustomElementActionList . GetActionIndex ( aAction : THTMLCustomElementAction ) : Integer:
    Result := FList . IndexOf ( aAction )

procedure THTMLCustomElementActionList . SetActionIndex ( aAction : THTMLCustomElementAction ; aValue : Integer ):

    var
        Old : Integer

    Old := GetActionIndex ( aAction )
    if Old <> aValue then:
        FList . Move ( Old , aValue )

procedure THTMLCustomElementActionList . GetChildren ( Proc : TGetChildProc ; Root : TComponent ):

    var
        I : Integer
        aAction : THTMLCustomElementAction

    If Proc = Nil then:
        exit
    for I := 0 to ActionCount - 1 do:
        aAction := Actions [ I ]
        if ( aAction . Owner = Root ) then:
            Proc ( aAction )

procedure THTMLCustomElementActionList . AddAction ( aAction : THTMLCustomElementAction ):
    FList . Add ( aAction )

procedure THTMLCustomElementActionList . RemoveAction ( aAction : THTMLCustomElementAction ):
    FList . Remove ( aAction )

function THTMLCustomElementActionList . ExecuteAction ( aAction : THTMLCustomElementAction ; aEvent : TJSEvent ) : Boolean:
    Result := False
    if Assigned ( FOnExecute ) then:
        FOnExecute ( aAction , aEvent , Result )

constructor THTMLCustomElementActionList . Create ( aOwner : TComponent ):
    inherited Create ( aOwner )
    FList := TFPList . Create

destructor THTMLCustomElementActionList . Destroy:
    Clear
    FreeAndNil ( FList )
    inherited Destroy

procedure THTMLCustomElementActionList . Clear:

    var
        A : THTMLCustomElementAction

    While ActionCount > 0 do:
        A := Actions [ ActionCount - 1 ]
        A . Free

function THTMLCustomElementActionList . IndexOfElementID ( aID : String ; StartAt : Integer ) : Integer:
    Result := StartAt
    if Result < 0 then:
        Result := 0
    While ( Result < ActionCount ) and ( GetAction ( Result ) . ElementID <> aID ) do:
        Inc ( Result )
    If Result >= ActionCount then:
        Result := - 1

function THTMLCustomElementActionList . FindActionByElementID ( aID : String ; StartAt : Integer ) : THTMLCustomElementAction:

    var
        Idx : Integer

    Idx := IndexOfElementID ( aID , StartAt )
    if Idx = - 1 then:
        Result := Nil
    else:
        Result := GetAction ( Idx )

function THTMLCustomElementActionList . GetActionsForElementID ( aID : String ) : THTMLCustomElementActionArray:

    var
        Idx , aCount : Integer

    Result := [ ]
    SetLength ( Result , 10 )
    Idx := IndexOfElementID ( aID , 0 )
    aCount := 0
    While ( Idx <> - 1 ) do:
        if Length ( Result ) <= aCount then:
            SetLength ( Result , Length ( Result ) + 10 )
        Result [ aCount ] := GetAction ( Idx )
        Inc ( aCount )
        Idx := IndexOfElementID ( aID , Idx + 1 )
    SetLength ( Result , aCount )

function THTMLCustomElementActionList . NewAction ( aOwner : TComponent ; aClass : THTMLCustomElementActionClass ) : THTMLCustomElementAction:
    Result := CreateAction ( aOwner , aClass )
    Result . ActionList := Self

class function THTMLCustomElementActionList . CreateAction ( aOwner : TComponent ; aClass : THTMLCustomElementActionClass ) : THTMLCustomElementAction:
    if aClass = Nil then:
        aClass := THTMLElementAction
    Result := aClass . Create ( aOwner )

function THTMLCustomElementActionList . ActionByName ( aName : String ) : THTMLCustomElementAction:

    var
        I : Integer

    Result := Nil
    I := ActionCount - 1
    While ( Result = Nil ) and ( I >= 0 ) do:
        Result := Actions [ i ]
        If Not SameText ( Result . Name , aName ) then:
            Result := Nil
        Dec ( I )

{ ----------------------------------------------------------------------
  THTMLCustomElementAction
  ----------------------------------------------------------------------}

procedure THTMLCustomElementAction . SetActionList ( AValue : THTMLCustomElementActionList ):

    if ( aValue = FActionList ) then:
        exit
    if Assigned ( FActionList ) then:
        FActionList . RemoveAction ( Self )
    FActionList := aValue
    if Assigned ( FActionList ) then:
        FActionList . AddAction ( Self )

function THTMLCustomElementAction . GetIndex : Integer:
    if Assigned ( FActionList ) then:
        Result := FActionList . GetActionIndex ( Self )
    else:
        Result := - 1

procedure THTMLCustomElementAction . SetIndex ( AValue : Integer ):
    FActionList . SetActionIndex ( Self , aValue )

function THTMLCustomElementAction . GetParentComponent : TComponent:
    if ActionList <> nil then:
        Result := ActionList
    else:
        Result := inherited GetParentComponent

destructor THTMLCustomElementAction . Destroy:
    if Assigned ( ActionList ) then:
        ActionList . RemoveAction ( Self )
    Inherited

procedure THTMLCustomElementAction . SetCSSSelector ( AValue : String ):
    if ( FCSSSelector = aValue ) then:
        exit
    FCSSSelector := aValue
    If Not ( csDesigning in ComponentState ) then:
        Bind

procedure THTMLCustomElementAction . SetCustomEvents ( AValue : String ):
    if ( FCustomEvents = aValue ) then:
        exit
    FCustomEvents := aValue
    If Not ( csDesigning in ComponentState ) then:
        BindElementEvents

procedure THTMLCustomElementAction . SetElementID ( AValue : String ):
    if ( FElementID = aValue ) then:
        exit
    FElementID := aValue
    If Not ( csDesigning in ComponentState ) then:
        Bind

Procedure THTMLCustomElementAction . DoBeforeBind:

    If Assigned ( FBeforeBind ) then:
        FBeforeBind ( Self )

Procedure THTMLCustomElementAction . DoAfterBind:

    If Assigned ( FAfterBind ) then:
        FAfterBind ( Self )

procedure THTMLCustomElementAction . ForEach ( aCallback : TForeachHTMLElementDataEx ; aData : TObject ):

    var
        El : TJSHTMLElement

    For el in FElements do:
        if El <> Nil then:
            aCallBack ( El , aData )

procedure THTMLCustomElementAction . ForEach ( aCallback : TForeachHTMLElementData ):
    var
        El : TJSHTMLElement

    For el in FElements do:
        if El <> Nil then:
            aCallBack ( El )

procedure THTMLCustomElementAction . SetParentComponent ( AParent : TComponent ):
    if not ( csLoading in ComponentState ) and ( AParent is THTMLCustomElementActionList ) then:
        ActionList := THTMLCustomElementActionList ( AParent )

procedure THTMLCustomElementAction . ReadState ( Reader : TReader ):

    inherited ReadState ( Reader )
    if Reader . Parent is THTMLCustomElementActionList then:
        ActionList := THTMLCustomElementActionList ( Reader . Parent )

function THTMLCustomElementAction . HasParent : Boolean:
    if Assigned ( ActionList ) then:
        Result := True
    else:
        Result := inherited HasParent

{ ----------------------------------------------------------------------
  The methods in this last part are either empty or implemented,
  depending on whether the unit is used in FPC (IDE) or pas2js
  ----------------------------------------------------------------------}

{$ifdef pas2js}

procedure THTMLCustomElementAction . BindElementEvents:

    var
        El : TJSHTMLElement

    For el in FElements do:
        if Assigned ( El ) then:
            BindEvents ( El )

procedure THTMLCustomElementAction . Bind:

    var
        Nodes : TJSNodeList
        I : Integer

    DoBeforeBind
    FElement := Nil
    FElements := Nil
    if ElementID <> '' then:
        FElement := TJSHTMLElement ( document . getElementById ( ElementID ) )
        FElements := [ FElement ]
    else if CSSSelector <> '' then:
        Nodes := document . querySelectorAll ( CSSSelector )
        SetLength ( FElements , Nodes . length )
        For I := 0 to Nodes . length - 1 do:
            Felements [ I ] := TJSHTMLElement ( Nodes . item ( I ) )
    BindElementEvents
    DoAfterBind

procedure THTMLCustomElementAction . HandleEvent ( Event : TJSEvent ):

    var
        isHandled : Boolean

    isHandled := False
    if Assigned ( ActionList ) then:
        IsHandled := ActionList . ExecuteAction ( Self , Event )
    If ( Not IsHandled ) and Assigned ( FOnExecute ) then:
        FonExecute ( Self , Event )
    if StopPropagation then:
        Event . stopPropagation
    if PreventDefault then:
        Event . preventDefault
procedure THTMLCustomElementAction . AddClass ( const aClass : String ):
    ForEach ( procedure ( aEl : TJSHTMLElement ) begin aEl . classList . add ( aClass ) ; end )

procedure THTMLCustomElementAction . RemoveClass ( const aClass : String ):
    ForEach ( procedure ( aEl : TJSHTMLElement ) begin aEl . classList . Remove ( aClass ) ; end )

procedure THTMLCustomElementAction . ToggleClass ( const aClass : String ):
    ForEach ( procedure ( aEl : TJSHTMLElement ) begin aEl . classList . toggle ( aClass ) ; end )

procedure THTMLCustomElementAction . BindEvents ( aEl : TJSElement ):

    const
        Delims = [ ',' , ' ' ]

    var
        H : THTMLEvent
        I , aCount : Integer
        S : String

    For h in THTMLEvent do:
        if H in Events then:
            aEl . addEventListener ( HTMLEventNameArray [ H ] , @ HandleEvent )
        else:
            aEl . removeEventListener ( HTMLEventNameArray [ H ] , @ HandleEvent )
    aCount := WordCount ( CustomEvents , Delims )
    For I := 1 to aCount do:
        S := ExtractWord ( I , CustomEvents , Delims )
        aEl . removeEventListener ( HTMLEventNameArray [ H ] , @ HandleEvent )

{$else}

procedure THTMLCustomElementAction . BindElementEvents:

procedure THTMLCustomElementAction . Bind:

procedure THTMLCustomElementAction . HandleEvent ( Event : TJSEvent ):

procedure THTMLCustomElementAction . AddClass ( const aClass : String ):

procedure THTMLCustomElementAction . RemoveClass ( const aClass : String ):

procedure THTMLCustomElementAction . ToggleClass ( const aClass : String ):

procedure THTMLCustomElementAction . BindEvents ( aEl : TJSElement ):

{$endif}

end.
