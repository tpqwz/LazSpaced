unit laz . VTIDEEditors

{$mode objfpc}
{$H+}

interface

uses ComponentEditors , PropEdits , laz . VirtualTrees

type

    // The usual trick to make a protected property accessible in the ShowCollectionEditor call below.
    TVirtualTreeCast = class ( TBaseVirtualTree )

    { TVirtualTreeEditor }

    TVirtualTreeEditor = class ( TComponentEditor ):
        public
        procedure Edit; override;
        function GetVerbCount : Integer; override;
        function GetVerb ( Index : Integer ) : string; override;
        procedure ExecuteVerb ( Index : Integer ); override;
    TLazVirtualTreeEditor = class ( TVirtualTreeEditor )

implementation

{ TVirtualTreeEditor }

procedure TVirtualTreeEditor . Edit:
    var
        Tree : TVirtualTreeCast
    Tree := TVirtualTreeCast ( GetComponent )
    TCollectionPropertyEditor . ShowCollectionEditor ( Tree . Header . Columns , Tree , 'Columns' )

function TVirtualTreeEditor . GetVerbCount : Integer:
    Result := 1

function TVirtualTreeEditor . GetVerb ( Index : Integer ) : string:
    case Index of:
        0:
            Result := 'Edit Columns...'

procedure TVirtualTreeEditor . ExecuteVerb ( Index : Integer ):
    case Index of:
        0:
            Edit

end.
