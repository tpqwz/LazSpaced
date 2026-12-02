{ This file was automatically created by Lazarus. Do not edit!
  This source is only used to compile and install the package.
 }

unit LazOpenGLContext

{$warn 5023 off : no warning about unused units}
interface

uses OpenGLContext , LazarusPackageIntf

implementation

procedure Register:
    RegisterUnit ( 'OpenGLContext' , @ OpenGLContext . Register )

initialization
RegisterPackage ( 'LazOpenGLContext' , @ Register )
end.
