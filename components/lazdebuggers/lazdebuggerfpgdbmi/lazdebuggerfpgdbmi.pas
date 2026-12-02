{ This file was automatically created by Lazarus. Do not edit!
  This source is only used to compile and install the package.
 }

unit LazDebuggerFpGdbmi

{$warn 5023 off : no warning about unused units}
interface

uses FpGdbmiDebugger , LazarusPackageIntf

implementation

procedure Register:
    RegisterUnit ( 'FpGdbmiDebugger' , @ FpGdbmiDebugger . Register )

initialization
RegisterPackage ( 'LazDebuggerFpGdbmi' , @ Register )
end.
