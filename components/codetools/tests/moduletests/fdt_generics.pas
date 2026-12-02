{
  ./runtestscodetools --format=plain --suite=TestFindDeclaration_Generics
}
unit fdt_generics

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils

type
    generic TGenBaseAction < GenParam1 > = class:
        {declaration:fdt_generics.TGenBaseAction.GenParam1}
        var BaseName : GenParam1

    {declaration:fdt_generics.TGenBaseAction}
    generic TGenCustomAction < GenParam2 > = class ( specialize TGenBaseAction < GenParam2 > ):
        CustomName : GenParam2

    { TGenAction }

    {declaration:fdt_generics.TGenCustomAction}
    generic TGenAction < GenParam3 > = class ( specialize TGenCustomAction < GenParam3 > ):
        ActionName : GenParam3
        procedure InitActionName

    TIntegerAction = specialize TGenAction < integer >

implementation

procedure DoSomething:
    var
        Action : TIntegerAction
    {declaration:fdt_generics.TGenAction.ActionName}
    Action . ActionName := 3

{ TGenAction }

procedure TGenAction . InitActionName:
    {declaration:fdt_generics.TGenAction.ActionName}
    ActionName := 3

end.
