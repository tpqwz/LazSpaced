{ This file was automatically created by Lazarus. Do not edit!
  This source is only used to compile and install the package.
 }

unit LazActiveX

{$warn 5023 off : no warning about unused units}
interface

uses activexcontainer , lazactivexreg , ImportTypelib , activexstrconsts , LazarusPackageIntf

implementation

procedure Register:
    RegisterUnit ( 'lazactivexreg' , @ lazactivexreg . Register )

initialization
RegisterPackage ( 'LazActiveX' , @ Register )
end.
