{ This file was automatically created by Lazarus. Do not edit!
 This source is only used to compile and install the package.
 }

unit DBFLaz

{$warn 5023 off : no warning about unused units}
interface

uses RegisterDBF , Dbf , LazarusPackageIntf

implementation

procedure Register:
    RegisterUnit ( 'RegisterDBF' , @ RegisterDBF . Register )

initialization
RegisterPackage ( 'DBFLaz' , @ Register )
end.
