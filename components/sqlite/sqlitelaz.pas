{ This file was automatically created by Lazarus. Do not edit!
  This source is only used to compile and install the package.
 }

unit sqlitelaz

{$warn 5023 off : no warning about unused units}
interface

uses registersqlite , sqlitecompstrings , LazarusPackageIntf

implementation

procedure Register:
    RegisterUnit ( 'registersqlite' , @ registersqlite . Register )

initialization
RegisterPackage ( 'sqlitelaz' , @ Register )
end.
