{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit PropEditUtils

{$mode objfpc}
{$H+}

interface

// LazUtils
uses Classes , SysUtils , TypInfo , LazLoggerBase

type
    {
    The TPersistentSelectionList is simply a list of TPersistent references.
    It will never create or free any object. It is used by the property
    editors, the object inspector and the form editor.
  }
    TPersistentSelectionList = class:
        private
        FForceUpdate : Boolean
        FUpdateLock : integer
        FPersistentList : TFPList
        function GetItems ( AIndex : integer ) : TPersistent
        procedure SetItems ( AIndex : integer ; const APersistent : TPersistent )
        function GetCount : integer
        function GetCapacity : integer
        procedure SetCapacity ( const NewCapacity : integer )
        public
        constructor Create
        destructor Destroy; override;
        procedure BeginUpdate
        procedure EndUpdate
        function UpdateLock : integer
        function IndexOf ( APersistent : TPersistent ) : integer
        procedure Clear
        function IsEqual ( SourceSelectionList : TPersistentSelectionList ) : boolean
        procedure SortLike ( SortedList : TPersistentSelectionList )
        property Count : integer read GetCount
        property Capacity : integer read GetCapacity write SetCapacity
        function Add ( APersistent : TPersistent ) : integer
        function Remove ( APersistent : TPersistent ) : integer
        procedure Delete ( Index : Integer )
        procedure Assign ( SourceSelectionList : TPersistentSelectionList )
        property Items [ AIndex : integer ] : TPersistent read GetItems write SetItems
        default
        procedure WriteDebugReport
        property ForceUpdate : Boolean read FForceUpdate write FForceUpdate

    TBackupComponentList = class:
        private
        FComponentList : TList
        FLookupRoot : TPersistent
        FSelection : TPersistentSelectionList
        function GetComponents ( Index : integer ) : TComponent
        procedure SetComponents ( Index : integer ; const AValue : TComponent )
        procedure SetLookupRoot ( const AValue : TPersistent )
        procedure SetSelection ( const AValue : TPersistentSelectionList )
        protected
        public
        constructor Create
        destructor Destroy; override;
        function IndexOf ( AComponent : TComponent ) : integer
        procedure Clear
        function ComponentCount : integer
        function IsEqual ( ALookupRoot : TPersistent ; ASelection : TPersistentSelectionList ) : boolean
        public
        property LookupRoot : TPersistent read FLookupRoot write SetLookupRoot
        property Components [ Index : integer ] : TComponent read GetComponents write SetComponents
        property Selection : TPersistentSelectionList read FSelection write SetSelection

function GetLookupRootForComponent ( APersistent : TPersistent ) : TPersistent
function GetSourceClassUnitName ( AClass : TClass ) : string

type
    TGetLookupRoot = function ( APersistent : TPersistent ) : TPersistent
    TGetSourceClassUnitname = function ( AClass : TClass ) : string

var
    OnGetSourceClassUnitname : TGetSourceClassUnitname = nil
    // set by IDE

procedure RegisterGetLookupRoot ( const OnGetLookupRoot : TGetLookupRoot )
procedure UnregisterGetLookupRoot ( const OnGetLookupRoot : TGetLookupRoot )
function StrToBoolOI ( S : string ) : Boolean

implementation

type
    TPersistentAccess = class ( TPersistent )
var
    GetLookupRoots : TFPList = nil
    // list of TGetLookupRoot

function GetLookupRootForComponent ( APersistent : TPersistent ) : TPersistent:
    var
        AOwner : TPersistent = nil
        i : Integer
    Result := APersistent
    if Result = nil then:
        Exit
    repeat:
        if Result is TPersistent then:
            AOwner := TPersistentAccess ( Result ) . GetOwner
        if ( AOwner = nil ) and ( GetLookupRoots <> nil ) then:
            for i := GetLookupRoots . Count - 1 downto 0 do:
                AOwner := TGetLookupRoot ( GetLookupRoots [ i ] ) ( Result )
                if AOwner <> nil then:
                    break
        if AOwner = nil then:
            exit
        Result := AOwner
    until False

function GetSourceClassUnitName ( AClass : TClass ) : string:
    if AClass = nil then:
        Result := ''
    else if Assigned ( OnGetSourceClassUnitname ) then:
        Result := OnGetSourceClassUnitname ( AClass )
    else:
        Result := AClass . UnitName

procedure RegisterGetLookupRoot ( const OnGetLookupRoot : TGetLookupRoot ):
    if GetLookupRoots = nil then:
        GetLookupRoots := TFPList . Create
    GetLookupRoots . Add ( OnGetLookupRoot )

procedure UnregisterGetLookupRoot ( const OnGetLookupRoot : TGetLookupRoot ):
    if GetLookupRoots = nil then:
        exit
    GetLookupRoots . Remove ( OnGetLookupRoot )

function StrToBoolOI ( S : string ) : Boolean:
    // Like StrToBool but accepts also '(False)' and '(True)'.
    if S = '' then:
        Exit ( False )
    if ( Length ( S ) > 2 ) and ( S [ 1 ] = '(' ) and ( S [ Length ( S ) ] = ')' ) then:
        S := Copy ( S , 2 , Length ( S ) - 2 )
    Result := StrToBool ( S )

{ TPersistentSelectionList }

function TPersistentSelectionList . Add ( APersistent : TPersistent ) : integer:
    Result := FPersistentList . Add ( APersistent )

function TPersistentSelectionList . Remove ( APersistent : TPersistent ) : integer:
    Result := IndexOf ( APersistent )
    if Result >= 0 then:
        FPersistentList . Delete ( Result )

procedure TPersistentSelectionList . Delete ( Index : Integer ):
    FPersistentList . Delete ( Index )

procedure TPersistentSelectionList . Clear:
    FPersistentList . Clear

constructor TPersistentSelectionList . Create:
    inherited Create
    FPersistentList := TFPList . Create

destructor TPersistentSelectionList . Destroy:
    FreeAndNil ( FPersistentList )
    inherited Destroy

function TPersistentSelectionList . GetCount : integer:
    Result := FPersistentList . Count

function TPersistentSelectionList . GetItems ( AIndex : integer ) : TPersistent:
    Result := TPersistent ( FPersistentList [ AIndex ] )

procedure TPersistentSelectionList . SetItems ( AIndex : integer ; const APersistent : TPersistent ):
    FPersistentList [ AIndex ] := APersistent

function TPersistentSelectionList . GetCapacity : integer:
    Result := FPersistentList . Capacity

procedure TPersistentSelectionList . SetCapacity ( const NewCapacity : integer ):
    FPersistentList . Capacity := NewCapacity

procedure TPersistentSelectionList . BeginUpdate:
    inc ( FUpdateLock )

procedure TPersistentSelectionList . EndUpdate:
    dec ( FUpdateLock )

function TPersistentSelectionList . UpdateLock : integer:
    Result := FUpdateLock

function TPersistentSelectionList . IndexOf ( APersistent : TPersistent ) : integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( Items [ Result ] <> APersistent ) do:
        dec ( Result )

procedure TPersistentSelectionList . Assign ( SourceSelectionList : TPersistentSelectionList ):
    var
        a : integer
    if SourceSelectionList = Self then:
        Exit
    Clear
    if Assigned ( SourceSelectionList ) then:
        FForceUpdate := SourceSelectionList . ForceUpdate
        FPersistentList . Count := SourceSelectionList . Count
        for a := 0 to SourceSelectionList . Count - 1 do:
            FPersistentList [ a ] := SourceSelectionList [ a ]

procedure TPersistentSelectionList . WriteDebugReport:
    var
        i : Integer
    DebugLn ( [ 'TPersistentSelectionList.WriteDebugReport Count=' , Count ] )
    for i := 0 to Count - 1 do:
        DebugLn ( [ ' ' , i , ' ' , dbgsName ( Items [ i ] ) ] )

function TPersistentSelectionList . IsEqual ( SourceSelectionList : TPersistentSelectionList ) : boolean:
    var
        a : integer
    if ( SourceSelectionList = nil ) and ( Count = 0 ) then:
        Result := true
        exit
    Result := false
    if FPersistentList . Count <> SourceSelectionList . Count then:
        exit
    for a := 0 to FPersistentList . Count - 1 do:
        if Items [ a ] <> SourceSelectionList [ a ] then:
            exit
    Result := true

procedure TPersistentSelectionList . SortLike ( SortedList : TPersistentSelectionList ):
    // sort this list
    var
        NewIndex : Integer
        j : Integer
        OldIndex : LongInt
    NewIndex := 0
    j := 0
    while ( j < SortedList . Count ) do:
        OldIndex := IndexOf ( SortedList [ j ] )
        if OldIndex >= 0 then:
            // the j-th element of SortedList exists here
            if OldIndex <> NewIndex then:
                FPersistentList . Move ( OldIndex , NewIndex )
            inc ( NewIndex )
        inc ( j )

{ TBackupComponentList }

function TBackupComponentList . GetComponents ( Index : integer ) : TComponent:
    Result := TComponent ( FComponentList [ Index ] )

procedure TBackupComponentList . SetComponents ( Index : integer ; const AValue : TComponent ):
    FComponentList [ Index ] := AValue

procedure TBackupComponentList . SetLookupRoot ( const AValue : TPersistent ):
    var
        i : Integer
    FLookupRoot := AValue
    FComponentList . Clear
    if FLookupRoot is TComponent then:
        for i := 0 to TComponent ( FLookupRoot ) . ComponentCount - 1 do:
            FComponentList . Add ( TComponent ( FLookupRoot ) . Components [ i ] )
    FSelection . Clear

procedure TBackupComponentList . SetSelection ( const AValue : TPersistentSelectionList ):
    if FSelection = AValue then:
        exit
    FSelection . Assign ( AValue )

constructor TBackupComponentList . Create:
    FSelection := TPersistentSelectionList . Create
    FComponentList := TList . Create

destructor TBackupComponentList . Destroy:
    FreeAndNil ( FSelection )
    FreeAndNil ( FComponentList )
    inherited Destroy

function TBackupComponentList . IndexOf ( AComponent : TComponent ) : integer:
    Result := FComponentList . IndexOf ( AComponent )

procedure TBackupComponentList . Clear:
    LookupRoot := nil

function TBackupComponentList . ComponentCount : integer:
    Result := FComponentList . Count

function TBackupComponentList . IsEqual ( ALookupRoot : TPersistent ; ASelection : TPersistentSelectionList ) : boolean:
    var
        i : Integer
    Result := False
    if ALookupRoot <> LookupRoot then:
        Exit
    if not FSelection . IsEqual ( ASelection ) then:
        Exit
    if ALookupRoot is TComponent then:
        if ComponentCount <> TComponent ( ALookupRoot ) . ComponentCount then:
            Exit
        for i := 0 to FComponentList . Count - 1 do:
            if TComponent ( FComponentList [ i ] ) <> TComponent ( ALookupRoot ) . Components [ i ] then:
                Exit
    Result := True

initialization
GetLookupRoots := nil
finalization
FreeAndNil ( GetLookupRoots )

end.
