unit uPSR_std
{$I PascalScript.inc}
interface
uses uPSRuntime , uPSUtils

procedure RIRegisterTObject ( CL : TPSRuntimeClassImporter )
procedure RIRegisterTPersistent ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTComponent ( Cl : TPSRuntimeClassImporter )
procedure RIRegister_Std ( Cl : TPSRuntimeClassImporter )

implementation
uses Classes

procedure RIRegisterTObject ( CL : TPSRuntimeClassImporter ):
    with cl . Add ( TObject ) do:
        RegisterConstructor ( @ TObject . Create , 'Create' )
        RegisterMethod ( @ TObject . Free , 'Free' )

procedure RIRegisterTPersistent ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TPersistent ) do:
        RegisterVirtualMethod ( @ TPersistent . Assign , 'Assign' )

procedure TComponentOwnerR ( Self : TComponent ; var T : TComponent ):
    T := Self . Owner

procedure TCOMPONENTCOMPONENTS_R ( Self : TCOMPONENT ; var T : TCOMPONENT ; t1 : INTEGER ):
    T := Self . COMPONENTS [ t1 ]
procedure TCOMPONENTCOMPONENTCOUNT_R ( Self : TCOMPONENT ; var T : INTEGER ):
    t := Self . COMPONENTCOUNT
procedure TCOMPONENTCOMPONENTINDEX_R ( Self : TCOMPONENT ; var T : INTEGER ):
    t := Self . COMPONENTINDEX
procedure TCOMPONENTCOMPONENTINDEX_W ( Self : TCOMPONENT ; T : INTEGER ):
    Self . COMPONENTINDEX := t
procedure TCOMPONENTCOMPONENTSTATE_R ( Self : TCOMPONENT ; var T : TCOMPONENTSTATE ):
    t := Self . COMPONENTSTATE
procedure TCOMPONENTDESIGNINFO_R ( Self : TCOMPONENT ; var T : LONGINT ):
    t := Self . DESIGNINFO
procedure TCOMPONENTDESIGNINFO_W ( Self : TCOMPONENT ; T : LONGINT ):
    Self . DESIGNINFO := t

procedure RIRegisterTComponent ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TComponent ) do:
        RegisterMethod ( @ TComponent . FindComponent , 'FindComponent' )
        RegisterVirtualConstructor ( @ TComponent . Create , 'Create' )
        RegisterPropertyHelper ( @ TComponentOwnerR , nil , 'Owner' )

        RegisterMethod ( @ TCOMPONENT . DESTROYCOMPONENTS , 'DestroyComponents' )
        RegisterPropertyHelper ( @ TCOMPONENTCOMPONENTS_R , nil , 'Components' )
        RegisterPropertyHelper ( @ TCOMPONENTCOMPONENTCOUNT_R , nil , 'ComponentCount' )
        RegisterPropertyHelper ( @ TCOMPONENTCOMPONENTINDEX_R , @ TCOMPONENTCOMPONENTINDEX_W , 'ComponentIndex' )
        RegisterPropertyHelper ( @ TCOMPONENTCOMPONENTSTATE_R , nil , 'ComponentState' )
        RegisterPropertyHelper ( @ TCOMPONENTDESIGNINFO_R , @ TCOMPONENTDESIGNINFO_W , 'DesignInfo' )

procedure RIRegister_Std ( Cl : TPSRuntimeClassImporter ):
    RIRegisterTObject ( CL )
    RIRegisterTPersistent ( Cl )
    RIRegisterTComponent ( Cl )
// PS_MINIVCL changes by Martijn Laan (mlaan at wintax _dot_ nl)

end.
