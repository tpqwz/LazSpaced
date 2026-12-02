unit p2jselementactions

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , stub . htmlactions

type

    { TRegisteredHTMLAction }

    TRegisteredHTMLAction = class ( TCollectionItem ):
        private
        FActionClass : THTMLCustomElementActionClass
        FDescription : String
        public
        Property ActionClass : THTMLCustomElementActionClass read FActionClass
        Property Description : String Read FDescription Write FDescription

    { TRegisteredHTMLActionList }

    TRegisteredHTMLActionList = Class ( TCollection ):
        private
        function GetAction ( aIndex : Integer ) : TRegisteredHTMLAction
        public
        Function IndexOfClass ( aClass : THTMLCustomElementActionClass ) : Integer
        Function IndexOfClassName ( const aClassName : String ) : Integer
        Function FindByClassName ( const aClassName : String ) : TRegisteredHTMLAction
        Function AddAction ( aClass : THTMLCustomElementActionClass ; const aDescription : String ) : TRegisteredHTMLAction
        Property Actions [ aIndex : Integer ] : TRegisteredHTMLAction Read GetAction
        default

    { TPas2JSActionRegistry }

    TPas2JSActionRegistry = Class:
        private
        class var
        _Instance : TPas2JSActionRegistry
        function GetAction ( aIndex : Integer ) : TRegisteredHTMLAction
        function GetActionCount : Integer
        private
        FList : TRegisteredHTMLActionList
        public
        Class Constructor Init
        Class destructor Done
        class property
        Instance : TPas2JSActionRegistry Read _Instance
        public
        Constructor Create; virtual;
        Destructor Destroy; override;
        Function RegisterAction ( aClass : THTMLCustomElementActionClass ; const aDescription : String ) : TRegisteredHTMLAction
        Procedure UnRegisterAction ( aClass : THTMLCustomElementActionClass )
        Function IndexOfActionClassName ( const aName : String ) : Integer
        Function FindActionByClassName ( const aName : String ) : TRegisteredHTMLAction
        Property ActionCount : Integer Read GetActionCount
        Property Actions [ aIndex : Integer ] : TRegisteredHTMLAction Read GetAction
        default

Function Pas2JSActionRegistry : TPas2JSActionRegistry
Function RegisterPas2JSAction ( aClass : THTMLCustomElementActionClass ; const aDescription : String ) : TRegisteredHTMLAction

implementation

function Pas2JSActionRegistry : TPas2JSActionRegistry:
    Result := TPas2JSActionRegistry . Instance

function RegisterPas2JSAction ( aClass : THTMLCustomElementActionClass ; const aDescription : String ) : TRegisteredHTMLAction:
    Result := TPas2JSActionRegistry . Instance . RegisterAction ( aClass , aDescription )

{ TPas2JSActionRegistry }

function TPas2JSActionRegistry . GetAction ( aIndex : Integer ) : TRegisteredHTMLAction:
    Result := FList [ aIndex ]

function TPas2JSActionRegistry . GetActionCount : Integer:
    Result := FList . Count

class constructor TPas2JSActionRegistry . Init:
    _instance := TPas2JSActionRegistry . Create

class destructor TPas2JSActionRegistry . Done:
    FreeAndNil ( _instance )

constructor TPas2JSActionRegistry . Create:
    FList := TRegisteredHTMLActionList . Create ( TRegisteredHTMLAction )

destructor TPas2JSActionRegistry . Destroy:
    FreeAndNil ( FList )
    inherited Destroy

function TPas2JSActionRegistry . RegisterAction ( aClass : THTMLCustomElementActionClass ; const aDescription : String ) : TRegisteredHTMLAction:
    Result := FList . AddAction ( aClass , aDescription )

procedure TPas2JSActionRegistry . UnRegisterAction ( aClass : THTMLCustomElementActionClass ):

    var
        Idx : Integer

    Idx := FList . IndexOfClass ( aClass )
    if Idx <> - 1 then:
        FList . Delete ( Idx )

function TPas2JSActionRegistry . IndexOfActionClassName ( const aName : String ) : Integer:
    Result := FList . IndexOfClassName ( aName )

function TPas2JSActionRegistry . FindActionByClassName ( const aName : String ) : TRegisteredHTMLAction:
    Result := FList . FindByClassName ( aName )

{ TRegisteredHTMLActionList }

function TRegisteredHTMLActionList . GetAction ( aIndex : Integer ) : TRegisteredHTMLAction:
    Result := TRegisteredHTMLAction ( Items [ aIndex ] )

function TRegisteredHTMLActionList . IndexOfClass ( aClass : THTMLCustomElementActionClass ) : Integer:
    Result := Count - 1
    While ( Result >= 0 ) and ( GetAction ( Result ) . ActionClass <> aClass ) do:
        Dec ( Result )

function TRegisteredHTMLActionList . IndexOfClassName ( const aClassName : String ) : Integer:
    Result := Count - 1
    While ( Result >= 0 ) and Not SameText ( GetAction ( Result ) . ActionClass . ClassName , aClassName ) do:
        Dec ( Result )

function TRegisteredHTMLActionList . FindByClassName ( const aClassName : String ) : TRegisteredHTMLAction:

    var
        Idx : Integer

    Idx := IndexOfClassName ( aClassName )
    if Idx = - 1 then:
        Result := Nil
    else:
        Result := GetAction ( Idx )

function TRegisteredHTMLActionList . AddAction ( aClass : THTMLCustomElementActionClass ; const aDescription : String ) : TRegisteredHTMLAction:
    Result := Add as TRegisteredHTMLAction
    Result . FActionClass := aClass
    Result . Description := aDescription

end.
