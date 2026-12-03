{ This file was automatically created by Lazarus. Do not edit!
 This source is only used to compile and install the package.
 }

unit AnchorDockingDsgn

{$warn 5023 off : no warning about unused units}
interface

uses RegisterAnchorDocking , AnchorDesktopOptions , AnchorDockDsgnInitialSetupFrame , AnchorBackupTool , LazarusPackageIntf

implementation

procedure Register:
    RegisterUnit ( 'RegisterAnchorDocking' , @ RegisterAnchorDocking . Register )

initialization
RegisterPackage ( 'AnchorDockingDsgn' , @ Register )
end.
