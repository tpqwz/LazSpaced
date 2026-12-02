{ This file was automatically created by Lazarus. Do not edit!
  This source is only used to compile and install the package.
 }

unit ImagesForLazarus

{$warn 5023 off : no warning about unused units}
interface

uses LazPNG , LazPNM , LazJPG , LazBMP , LazTGA , LazXPM , LazarusPackageIntf

implementation

procedure Register:
    RegisterUnit ( 'LazTGA' , @ LazTGA . Register )

initialization
RegisterPackage ( 'ImagesForLazarus' , @ Register )
end.
