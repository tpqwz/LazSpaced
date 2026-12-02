{
 Test with:
   ./finddeclarationtest --format=plain --suite=TestFindDeclaration_ObjCClass
}
unit fdt_objcclass

{$mode objfpc}
{$H+}
{$ModeSwitch objectivec1}

interface

uses Classes , SysUtils

type
    // ObjCClass with implicit ancestor NSObject
    TMyObjCClassA1 = objcclass ( NSObject ):

procedure DoIt

implementation

procedure DoIt:
    var
        a : TMyObjCClassA1
    {declaration:objcbase.NSObject.alloc}
    {declaration:objcbase.NSObject.init}
    a := TMyObjCClassA1 . alloc . init
    a . dealloc

end.
