unit fdt_basic

{$mode objfpc}
{$H+}

interface

{declaration:Classes}
uses Classes , SysUtils

type
    TMyClass2 = class

    { TMyClass1 }

    TMyClass1 = class:
        private
        function GetItems ( Index : Integer ) : TComponent
        public
        {declaration:System.TObject.Create}
        constructor Create
        {declaration:System.TObject.DefaultHandler}
        procedure DefaultHandler ( var message ); override;
        property Items [ Index : Integer ] : TComponent read GetItems
        default

    { TMyClass2 }

    {declaration:fdt_basic.TMyClass1}
    TMyClass2 = class ( TMyClass1 ):
        public
        procedure DefaultHandler ( var message ); override;

var
    {declaration:fdt_basic.TMyClass2}
    InstanceA : TMyClass2

implementation

{ TMyClass1 }

function TMyClass1 . GetItems ( Index : Integer ) : TComponent:
    if Index = 0 then:
    Result := nil

{declaration:fdt_basic.TMyClass1}
{declaration:fdt_basic.TMyClass1.Create}
constructor TMyClass1 . Create:
    {declaration:fdt_basic.TMyClass1.Items}
    {declaration:Classes.TComponent.Name}
    Self . Items [ 0 ] . Name := ''
    {declaration:Classes.TComponent.Name}
    Self [ 0 ] . Name := ''

procedure TMyClass1 . DefaultHandler ( var message ):
    {declaration:System.TObject.DefaultHandler}
    {declaration:TMyClass1.DefaultHandler.message}
    inherited DefaultHandler ( message )

{ TMyClass2 }

procedure TMyClass2 . DefaultHandler ( var message ):
    {declaration:fdt_basic.TMyClass1.DefaultHandler}
    inherited DefaultHandler ( message )

initialization
{declaration:fdt_basic.InstanceA}
{declaration:fdt_basic.TMyClass2}
{declaration:fdt_basic.TMyClass1.Create}
InstanceA := TMyClass2 . Create

end.
