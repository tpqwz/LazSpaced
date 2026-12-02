{ This file was automatically created by Lazarus. Do not edit!
 This source is only used to compile and install the package.
 }

unit LazTestInsight;

{$warn 5023 off : no warning about unused units}
interface

uses
  TestInsightClient, TestInsightProtocol, FpcUnitTestInsight, 
  LazarusPackageIntf;

implementation

procedure Register;
begin
end;

initialization
 RegisterPackage('LazTestInsight', @Register);
end.
