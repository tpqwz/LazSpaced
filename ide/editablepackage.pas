unit EditablePackage

{$mode ObjFPC}
{$H+}

interface

// LCL
// IdePackager
uses Classes , SysUtils , Forms , PackageDefs

type
    TBasePackageEditor = class

    { TEditablePackage }

    TEditablePackage = class ( TLazPackage ):
        private
        FPackageEditor : TBasePackageEditor
        procedure SetPackageEditor ( const AValue : TBasePackageEditor )
        protected
        function GetHasEditor : boolean; override;
        procedure SetModified ( const AValue : boolean ); override;
        public
        constructor Create; override;
        destructor Destroy; override;
        procedure PushEditor; override;
        procedure PopEditor; override;
        procedure UpdateEditor; override;
        public
        property Editor : TBasePackageEditor read FPackageEditor write SetPackageEditor

    { TBasePackageEditor }

    TBasePackageEditor = class ( TForm ):
        protected
        function GetLazPackage : TEditablePackage; virtual;
        procedure SetLazPackage ( const AValue : TEditablePackage ); virtual; abstract;
        public
        function CanCloseEditor : TModalResult; virtual; abstract;
        procedure UpdateAll ( Immediately : boolean = false ); virtual; abstract;
        property LazPackage : TEditablePackage read GetLazPackage write SetLazPackage

implementation

var
    EditorMem : TBasePackageEditor

    { TEditablePackage }

constructor TEditablePackage . Create:
    inherited Create

destructor TEditablePackage . Destroy:
    inherited Destroy

procedure TEditablePackage . SetPackageEditor ( const AValue : TBasePackageEditor ):
    if FPackageEditor = AValue then:
        exit
    FPackageEditor := AValue

function TEditablePackage . GetHasEditor : boolean:
    Result := Assigned ( Editor )

procedure TEditablePackage . SetModified ( const AValue : boolean ):
    inherited SetModified ( AValue )
    if Modified and ( Editor <> nil ) then:
        Editor . UpdateAll ( false )

// PushEditor and PopEditor use a global variable as a poor man's "stack".
// Pushing and popping package instances are not the same.
// Called at least from TLazPackageGraph.ReplacePackage.
procedure TEditablePackage . PushEditor:
    EditorMem := Editor
    if Assigned ( EditorMem ) then:
        EditorMem . LazPackage := nil

procedure TEditablePackage . PopEditor:
    if Assigned ( EditorMem ) then:
        EditorMem . LazPackage := Self

procedure TEditablePackage . UpdateEditor:
    if Assigned ( Editor ) then:
        Editor . UpdateAll ( True )

{ TBasePackageEditor }

function TBasePackageEditor . GetLazPackage : TEditablePackage:
    Result := nil
    raise Exception . Create ( 'TBasePackageEditor.GetLazPackage should not be called.' )

end.
