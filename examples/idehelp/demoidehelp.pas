{ This file was automatically created by Lazarus. Do not edit!
  This source is only used to compile and install the package.
 }

unit DemoIDEHelp

{$warn 5023 off : no warning about unused units}
interface

uses MyIDEHelp , LazarusPackageIntf

implementation

procedure Register:
    RegisterUnit ( 'MyIDEHelp' , @ MyIDEHelp . Register )

initialization
RegisterPackage ( 'DemoIDEHelp' , @ Register )
end.
