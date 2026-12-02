{
 Test with:
   ./finddeclarationtest --format=plain --suite=TestFindDeclaration_ClassHelper
}
unit fdt_classhelper

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils

type

    { TStringsClassHelper }

    TStringsClassHelper = class helper for TStrings:
        public
        function MyVar : integer

    { TMyClass }

    TMyClass = class ( TObject ):
        public
        procedure Hello

    { TMyClassHelper }

    TMyClassHelper = class helper for TMyClass:
        public
        procedure Hello2

procedure DoIt

implementation

procedure DoIt:
    var
        sl : TStringList
    {declaration:Classes.TStringList}
    sl := TStringList . Create
    {declaration:fdt_classhelper.TStringsClassHelper.MyVar}
    writeln ( 'DoIt ' , sl . MyVar )
    sl . Free

{ TMyClassHelper }

procedure TMyClassHelper . Hello2:

{ TMyClass }

procedure TMyClass . Hello:
    {declaration:fdt_classhelper.TMyClassHelper.Hello2}
    Self . Hello2

{ TStringsClassHelper }

function TStringsClassHelper . MyVar : integer:
    Result := 123

end.
