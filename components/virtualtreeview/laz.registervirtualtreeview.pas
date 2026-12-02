unit laz . RegisterVirtualTreeView

{$Mode ObjFpc}
{$H+}

interface

procedure Register

implementation

{$R laz.ideicons.res}

uses Classes , SysUtils , LazarusPackageIntf , laz . VirtualTrees , laz . VTHeaderPopup , laz . VTIDEEditors , ComponentEditors

procedure RegisterUnitVirtualTrees:
    RegisterComponents ( 'LazControls' , [ TLazVirtualDrawTree , TLazVirtualStringTree ] )

procedure RegisterUnitVTHeaderPopup:
    RegisterComponents ( 'LazControls' , [ TLazVTHeaderPopupMenu ] )

procedure Register:

    RegisterComponentEditor ( [ TLazVirtualDrawTree , TLazVirtualStringTree ] , TLazVirtualTreeEditor )
    RegisterUnit ( 'laz.VirtualTrees' , @ RegisterUnitVirtualTrees )
    RegisterUnit ( 'laz.VTHeaderPopup' , @ RegisterUnitVTHeaderPopup )

end.
