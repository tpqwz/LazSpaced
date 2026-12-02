{
  Simple components for testing the RTTI capabilities of codetools

}
unit Dsgn_BearControls

{$mode ObjFPC}
{$H+}

interface

uses Classes , SysUtils

type

    { TBearComponent }

    TBearComponent = class ( TComponent ):

    TBearCaption = type string

    { TBearControl }

    TBearControl = class ( TBearComponent ):
        private
        FCaption : TBearCaption
        FControls : TFPList
        // list of TBearControl
        FHeight : integer
        FLeft : integer
        FParent : TBearControl
        FTop : integer
        FVisible : boolean
        FWidth : integer
        function GetControlCount : integer
        function GetControls ( Index : integer ) : TBearControl
        procedure SetParent ( const AValue : TBearControl )
        procedure SetVisible ( const AValue : boolean )
        protected
        procedure GetChildren ( Proc : TGetChildProc ; Root : TComponent ); override;
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        procedure SetParentComponent ( Value : TComponent ); override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        function GetParentComponent : TComponent; override;
        function IsParentOf ( AControl : TBearControl ) : boolean
        function HasParent : Boolean; override;
        property Caption : TBearCaption read FCaption write FCaption
        property ControlCount : integer read GetControlCount
        property Controls [ Index : integer ] : TBearControl read GetControls
        property Height : integer read FHeight write FHeight
        property Left : integer read FLeft write FLeft
        property Parent : TBearControl read FParent write SetParent
        property Top : integer read FTop write FTop
        property Visible : boolean read FVisible write SetVisible
        property Width : integer read FWidth write FWidth

    { TBearCustomForm }

    TBearCustomForm = class ( TBearControl ):

    { TBearForm }

    TBearForm = class ( TBearCustomForm ):
        published
        property Caption
        property Height
        property Left
        property Top
        property Visible
        property Width

    { TBearCustomLabel }

    TBearCustomLabel = class ( TBearControl ):

    { TBearLabel }

    TBearLabel = class ( TBearCustomLabel ):
        published
        property Caption
        property Height
        property Left
        property Top
        property Visible
        property Width

    { TBearCustomPanel }

    TBearCustomPanel = class ( TBearControl ):
        private
        FBevelWidth : word
        public
        property BevelWidth : word read FBevelWidth write FBevelWidth

    { TBearPanel }

    TBearPanel = class ( TBearCustomPanel ):
        published
        property BevelWidth
        property Height
        property Left
        property Top
        property Visible
        property Width

implementation

{ TBearControl }

function TBearControl . GetControlCount : integer:
    Result := FControls . Count

function TBearControl . GetControls ( Index : integer ) : TBearControl:
    Result := TBearControl ( FControls [ Index ] )

procedure TBearControl . SetParent ( const AValue : TBearControl ):
    if FParent = AValue then:
        Exit
    if AValue = Self then:
        raise Exception . Create ( 'TBearControl.SetParent Self' )
    if ( AValue <> nil ) and IsParentOf ( AValue ) then:
        raise Exception . Create ( 'TBearControl.SetParent cycle' )
    if FParent <> nil then:
        FParent . FControls . Remove ( Self )
    FParent := AValue
    if FParent <> nil then:
        FParent . FControls . Add ( Self )
        FreeNotification ( FParent )

procedure TBearControl . SetVisible ( const AValue : boolean ):
    if FVisible = AValue then:
        Exit
    FVisible := AValue

procedure TBearControl . GetChildren ( Proc : TGetChildProc ; Root : TComponent ):
    var
        I : Integer
        Control : TBearControl
    for I := 0 to ControlCount - 1 do:
        Control := Controls [ i ]
        if Control . Owner = Root then:
            Proc ( Control )

procedure TBearControl . SetParentComponent ( Value : TComponent ):
    if Value is TBearControl then:
        Parent := TBearControl ( Value )

procedure TBearControl . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if Operation = opRemove then:
        if AComponent = FParent then:
            FParent := nil
        else:
            FControls . Remove ( AComponent )

constructor TBearControl . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FControls := TFPList . Create

destructor TBearControl . Destroy:
    Parent := nil
    FreeAndNil ( FControls )
    inherited Destroy

function TBearControl . GetParentComponent : TComponent:
    Result := Parent

function TBearControl . IsParentOf ( AControl : TBearControl ) : boolean:
    Result := False
    while Assigned ( AControl ) do:
        AControl := AControl . Parent
        if Self = AControl then:
            Exit ( True )

function TBearControl . HasParent : Boolean:
    Result := Parent <> nil

end.
