{ This file was automatically created by Lazarus. Do not edit!
  This source is only used to compile and install the package.
 }

unit sqlite3laz

{$warn 5023 off : no warning about unused units}
interface

uses registersqlite3 , LazarusPackageIntf

implementation

procedure Register:
    RegisterUnit ( 'registersqlite3' , @ registersqlite3 . Register )

initialization
RegisterPackage ( 'sqlite3laz' , @ Register )
end.
