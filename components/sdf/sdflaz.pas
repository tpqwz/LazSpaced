{ This file was automatically created by Lazarus. Do not edit!
 This source is only used to compile and install the package.
 }

unit SDFLaz

{$warn 5023 off : no warning about unused units}
interface

uses RegisterSDF , sdfdata , LazarusPackageIntf

implementation

procedure Register:
    RegisterUnit ( 'RegisterSDF' , @ RegisterSDF . Register )

initialization
RegisterPackage ( 'SDFLaz' , @ Register )
end.
