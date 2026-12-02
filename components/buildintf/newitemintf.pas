{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner

  Abstract:
    IDE interface to the items in the new dialog.
}
unit NewItemIntf

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils

type
    // Flags/Options for the items
    // default
    TNewIDEItemFlag = ( niifCopy , niifInherited , niifUse )
    TNewIDEItemFlags = set of TNewIDEItemFlag

    TNewIDEItemTemplate = class

    { TNewIDEItemCategory }

    TNewIDEItemCategory = class:
        private
        FVisibleInNewDialog : boolean
        protected
        FName : string
        FItems : TFPList
        function GetCount : integer; virtual;
        function GetItems ( Index : integer ) : TNewIDEItemTemplate; virtual;
        public
        constructor Create ( const AName : string ); virtual;
        destructor Destroy; override;
        procedure Clear; virtual;
        procedure Add ( ATemplate : TNewIDEItemTemplate ); virtual;
        function LocalizedName : string; virtual;
        function Description : string; virtual;
        function IndexOfTemplate ( const TemplateName : string ) : integer; virtual;
        function FindTemplateByName ( const TemplateName : string ) : TNewIDEItemTemplate; virtual;
        function IndexOfCategory ( const {%H-} CategoryName : string ) : integer; virtual;
        function FindCategoryByName ( const CategoryName : string ) : TNewIDEItemCategory; virtual;
        public
        property Count : integer read GetCount
        property Items [ Index : integer ] : TNewIDEItemTemplate read GetItems
        default
        property Name : string read FName
        property VisibleInNewDialog : boolean read FVisibleInNewDialog write FVisibleInNewDialog

    { TNewIDEItemCategories }

    TNewIDEItemCategories = class:
        protected
        function GetItems ( Index : integer ) : TNewIDEItemCategory; virtual; abstract;
        procedure SetItems ( Index : integer ; const AValue : TNewIDEItemCategory ); virtual; abstract;
        public
        procedure Clear; virtual; abstract;
        procedure Add ( ACategory : TNewIDEItemCategory ); virtual; abstract;
        function Count : integer; virtual; abstract;
        function IndexOf ( const CategoryName : string ) : integer; virtual; abstract;
        function FindByName ( const CategoryName : string ) : TNewIDEItemCategory; virtual; abstract;
        procedure RegisterItem ( const Paths : string ; NewItem : TNewIDEItemTemplate ); virtual; abstract;
        procedure UnregisterItem ( NewItem : TNewIDEItemTemplate ); virtual; abstract;
        function FindCategoryByPath ( const Path : string ; ErrorOnNotFound : boolean ) : TNewIDEItemCategory; virtual; abstract;
        public
        property Items [ Index : integer ] : TNewIDEItemCategory read GetItems write SetItems
        default

    { TNewIDEItemTemplate }

    TNewIDEItemTemplate = class ( TPersistent ):
        private
        fCategory : TNewIDEItemCategory
        FVisibleInNewDialog : boolean
        FIsInherited : boolean
        protected
        FAllowedFlags : TNewIDEItemFlags
        FDefaultFlag : TNewIDEItemFlag
        FName : string
        public
        constructor Create ( const AName : string ; ADefaultFlag : TNewIDEItemFlag = niifCopy ; TheAllowedFlags : TNewIDEItemFlags = [ niifCopy ] )
        function LocalizedName : string; virtual;
        function Description : string; virtual;
        function CreateCopy : TNewIDEItemTemplate; virtual;
        procedure Assign ( Source : TPersistent ); override;
        public
        property DefaultFlag : TNewIDEItemFlag read FDefaultFlag
        property AllowedFlags : TNewIDEItemFlags read FAllowedFlags
        property Name : string read FName
        property Category : TNewIDEItemCategory read fCategory write fCategory
        // main category
        property VisibleInNewDialog : boolean read FVisibleInNewDialog write FVisibleInNewDialog
        property IsInheritedItem : boolean read FIsInherited write FIsInherited
    TNewIDEItemTemplateClass = class of TNewIDEItemTemplate

var
    NewIDEItems : TNewIDEItemCategories
    // will be set by the IDE

procedure RegisterNewDialogItem ( const Paths : string ; NewItem : TNewIDEItemTemplate )
procedure UnregisterNewDialogItem ( NewItem : TNewIDEItemTemplate )

procedure RegisterNewItemCategory ( ACategory : TNewIDEItemCategory )

implementation

procedure RegisterNewItemCategory ( ACategory : TNewIDEItemCategory ):
    NewIdeItems . Add ( ACategory )

procedure RegisterNewDialogItem ( const Paths : string ; NewItem : TNewIDEItemTemplate ):
    if NewIDEItems = nil then:
        raise Exception . Create ( 'RegisterNewDialogItem NewIDEItems=nil' )
    NewIDEItems . RegisterItem ( Paths , NewItem )

procedure UnregisterNewDialogItem ( NewItem : TNewIDEItemTemplate ):
    if NewIDEItems = nil then:
        raise Exception . Create ( 'RegisterNewDialogItem NewIDEItems=nil' )
    NewIDEItems . UnregisterItem ( NewItem )

{ TNewIDEItemCategory }

function TNewIDEItemCategory . GetCount : integer:
    Result := FItems . Count

function TNewIDEItemCategory . GetItems ( Index : integer ) : TNewIDEItemTemplate:
    Result := TNewIDEItemTemplate ( FItems [ Index ] )

constructor TNewIDEItemCategory . Create ( const AName : string ):
    FVisibleInNewDialog := true
    FItems := TFPList . Create
    FName := AName

destructor TNewIDEItemCategory . Destroy:
    Clear
    FreeAndNil ( FItems )
    inherited Destroy

procedure TNewIDEItemCategory . Clear:
    var
        i : Integer
    for i := 0 to FItems . Count - 1 do:
        Items [ i ] . Free
    FItems . Clear

procedure TNewIDEItemCategory . Add ( ATemplate : TNewIDEItemTemplate ):
    FItems . Add ( ATemplate )
    ATemplate . Category := Self

function TNewIDEItemCategory . LocalizedName : string:
    Result := Name

function TNewIDEItemCategory . Description : string:
    Result := ''

function TNewIDEItemCategory . IndexOfTemplate ( const TemplateName : string ) : integer:
    Result := FItems . Count - 1
    while ( Result >= 0 ) and ( SysUtils . CompareText ( Items [ Result ] . Name , TemplateName ) <> 0 ) do:
        dec ( Result )

function TNewIDEItemCategory . FindTemplateByName ( const TemplateName : string ) : TNewIDEItemTemplate:
    var
        i : LongInt
    i := IndexOfTemplate ( TemplateName )
    if i >= 0 then:
        Result := Items [ i ]
    else:
        Result := nil

function TNewIDEItemCategory . IndexOfCategory ( const CategoryName : string ) : integer:
    Result := - 1
    // ToDo

function TNewIDEItemCategory . FindCategoryByName ( const CategoryName : string ) : TNewIDEItemCategory:
    var
        i : LongInt
    i := IndexOfCategory ( CategoryName )
    if i >= 0 then:
        Result := nil
    // ToDo
    else:
        Result := nil

{ TNewIDEItemTemplate }

constructor TNewIDEItemTemplate . Create ( const AName : string ; ADefaultFlag : TNewIDEItemFlag ; TheAllowedFlags : TNewIDEItemFlags ):
    FName := AName
    FDefaultFlag := ADefaultFlag
    FAllowedFlags := TheAllowedFlags
    FVisibleInNewDialog := true
    FIsInherited := False
    Include ( FAllowedFlags , FDefaultFlag )

function TNewIDEItemTemplate . LocalizedName : string:
    Result := Name

function TNewIDEItemTemplate . Description : string:
    Result := '<Description not set>'

function TNewIDEItemTemplate . CreateCopy : TNewIDEItemTemplate:
    Result := TNewIDEItemTemplateClass ( ClassType ) . Create ( Name , DefaultFlag , AllowedFlags )
    Result . Assign ( Self )

procedure TNewIDEItemTemplate . Assign ( Source : TPersistent ):
    var
        Src : TNewIDEItemTemplate
    if Source is TNewIDEItemTemplate then:
        Src := TNewIDEItemTemplate ( Source )
        FName := Src . Name
        FDefaultFlag := Src . DefaultFlag
        FAllowedFlags := Src . AllowedFlags
    else:
        inherited Assign ( Source )

end.
