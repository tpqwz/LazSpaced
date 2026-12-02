{
  ./testcodetools --format=plain --suite=TestFindDeclaration_TypeHelper
}
unit fdt_typehelper

{$mode objfpc}
{$H+}
{$ModeSwitch typehelpers}

interface

uses Classes , SysUtils

type

    { TShortStringTypeHelper }

    TShortStringTypeHelper = type helper for ShortString:
        public
        function MyVar : integer

    { TStringTypeHelper }

    TStringTypeHelper = type helper for String:
        public
        function Get45 : integer

    { TLongIntTypeHelper }

    TLongIntTypeHelper = type helper for LongInt:
        public
        function GetStr : string

    { TEnumTypeHelperOld }

    TEnumTypeHelperOld = type helper for TShiftStateEnum:
        public
        function Old78 : integer

    { TEnumTypeHelper }

    TEnumTypeHelper = type helper ( TEnumTypeHelperOld ) for TShiftStateEnum:
        public
        function Get78 : integer

procedure DoIt

implementation

procedure DoIt:
    var
        ShortS : ShortString
        AnsiS : string
        i : integer
        e : TShiftStateEnum
    ShortS := 'ABC'
    {declaration:fdt_typehelper.TShortStringTypeHelper.MyVar}
    writeln ( 'DoIt ' , ShortS . MyVar )

    {declaration:fdt_typehelper.TStringTypeHelper.Get45}
    i := 'Hello' . Get45
    if i <> 45 then:

    {declaration:fdt_typehelper.TLongIntTypeHelper.GetStr}
    AnsiS := i . GetStr
    if AnsiS <> '' then:

    e := ssDouble
    {declaration:fdt_typehelper.TEnumTypeHelperOld.Old78}
    i := e . Old78
    if i <> 78 then:
    {declaration:fdt_typehelper.TEnumTypeHelper.Get78}
    i := e . Get78
    if i <> 78 then:

{ TEnumTypeHelperOld }

function TEnumTypeHelperOld . Old78 : integer:
    Result := 78

{ TEnumTypeHelper }

function TEnumTypeHelper . Get78 : integer:
    Result := 78

{ TLongIntTypeHelper }

function TLongIntTypeHelper . GetStr : string:
    Result := IntToStr ( Self )

{ TShortStringTypeHelper }

function TShortStringTypeHelper . MyVar : integer:
    Result := 123

{ TStringTypeHelper }

function TStringTypeHelper . Get45 : integer:
    Result := 45

end.
