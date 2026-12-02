{ This file was automatically created by Lazarus. Do not edit!
  This source is only used to compile and install the package.
 }

unit LazCustForms

{$warn 5023 off : no warning about unused units}
interface

uses custforms , LazarusPackageIntf

implementation

procedure Register:
    RegisterUnit ( 'custforms' , @ custforms . Register )

initialization
RegisterPackage ( 'LazCustForms' , @ Register )
end.
