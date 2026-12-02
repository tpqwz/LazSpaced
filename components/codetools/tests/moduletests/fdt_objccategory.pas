{
 Test with:
   ./finddeclarationtest --format=plain --suite=TestFindDeclaration_ObjCCategory
}
unit fdt_objccategory

{$mode objfpc}
{$H+}
{$ModeSwitch objectivec1}

interface

uses Classes , SysUtils

type

    { TMyObjCClassB1 }

    TMyObjCClassB1 = objcclass ( NSObject ):

    { TCategoryA }

    TCategoryA = objccategory ( NSObject ):
        procedure categoryAmethod; message 'categoryAmethod';

    { TCategoryB }

    TCategoryB = objccategory ( TMyObjCClassB1 ):
        procedure categoryBmethod; message 'categoryBmethod';

    { TCategoryC }

    // contrary to helpers there can be multiple ObjCCategory active for a class
    TCategoryC = objccategory ( TMyObjCClassB1 ):
        procedure categoryCmethod; message 'categoryCmethod';

procedure DoIt

implementation

procedure DoIt:
    var
        a : TMyObjCClassB1
    {declaration:objcbase.NSObject.init}
    a := TMyObjCClassB1 . alloc . init
    {declaration:fdt_objccategory.TCategoryA.categoryAmethod}
    a . categoryAmethod
    {declaration:fdt_objccategory.TCategoryB.categoryBmethod}
    a . categoryBmethod
    {declaration:fdt_objccategory.TCategoryC.categoryCmethod}
    a . categoryCmethod
    a . dealloc

{ TCategoryA }

procedure TCategoryA . categoryAmethod:

{ TCategoryB }

procedure TCategoryB . categoryBmethod:

{ TCategoryC }

procedure TCategoryC . categoryCmethod:

end.
