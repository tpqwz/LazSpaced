{ This file was automatically created by Lazarus. Do not edit!
 This source is only used to compile and install the package.
 }

unit ExampleProjects;

{$warn 5023 off : no warning about unused units}
interface

uses
  uIntf, uConst, uLaz_Examples, uExampleData, ExWinSettings, LazarusPackageIntf;

implementation

procedure Register;
begin
 RegisterUnit('uIntf', @uIntf.Register);
end;

initialization
 RegisterPackage('ExampleProjects', @Register);
end.
