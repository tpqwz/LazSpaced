{ This file was automatically created by Lazarus. Do not edit!
  This source is only used to compile and install the package.
 }

unit lr_add_function

{$warn 5023 off : no warning about unused units}
interface

uses lrAddFunctionLibrary , lr_add_function_const , frFuncDate , frFuncNum , frFuncSQL , frFuncStr , LazarusPackageIntf

implementation

procedure Register:
    RegisterUnit ( 'lrAddFunctionLibrary' , @ lrAddFunctionLibrary . Register )

initialization
RegisterPackage ( 'lr_add_function' , @ Register )
end.
