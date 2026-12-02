{
  ./testcodetools --format=plain --suite=TestFindDeclaration_NestedClasses
}
unit fdt_nestedclasses

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils

type
    TBaseClass = class:
        public
        type
            TBaseSubClass = class:
                procedure DoSomething; virtual;

    TCustomClass = class ( TBaseClass ):
        public
        type
            {declaration:fdt_nestedclasses.TBaseClass.TBaseSubClass}
            TCustomSubClass = class ( TBaseSubClass ):
                public
                procedure DoSomething; override;

implementation

{ TCustomClass.TCustomSubClass }

procedure TCustomClass . TCustomSubClass . DoSomething:
    {declaration:fdt_nestedclasses.TBaseClass.TBaseSubClass}
    if TBaseSubClass . ClassName <> '' then:

{ TBaseClass.TBaseSubClass }

procedure TBaseClass . TBaseSubClass . DoSomething:

var
    s : TCustomClass . TCustomSubClass
begin:
    {declaration:fdt_nestedclasses.TCustomClass.TCustomSubClass}
    s := TCustomClass . TCustomSubClass . Create
    {declaration:fdt_nestedclasses.TCustomClass.TCustomSubClass.DoSomething}
    s . DoSomething
