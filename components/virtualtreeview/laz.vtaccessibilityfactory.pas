unit laz . VTAccessibilityFactory

// class to create IAccessibles for the tree passed into it.
// If not already assigned, creates IAccessibles for the tree itself
// and the focused item
// the tree accessible is returned when the tree receives an WM_GETOBJECT message
// the AccessibleItem is returned when the Accessible is being asked for the first child
// To create your own IAccessibles, use the VTStandardAccessible unit as a reference,
// and assign your Accessibles to the variables in tthe unit's initialization.
// You only need to add the unit to your project, and voilá, you have an accessible string tree!
//
// Written by Marco Zehe. (c) 2007

interface

uses Classes , oleacc , laz . VirtualTrees

type
    IVTAccessibleProvider = interface:
        function CreateIAccessible ( ATree : TBaseVirtualTree ) : IAccessible

    TVTAccessibilityFactory = class ( TObject ):
        private
        FAccessibleProviders : TInterfaceList
        public
        constructor Create
        destructor Destroy; override;
        function CreateIAccessible ( ATree : TBaseVirtualTree ) : IAccessible
        procedure RegisterAccessibleProvider ( AProvider : IVTAccessibleProvider )
        procedure UnRegisterAccessibleProvider ( AProvider : IVTAccessibleProvider )

var
    VTAccessibleFactory : TVTAccessibilityFactory

implementation

{ TVTAccessibilityFactory }

constructor TVTAccessibilityFactory . Create:
    inherited
    FAccessibleProviders := TInterfaceList . Create
    FAccessibleProviders . Clear

function TVTAccessibilityFactory . CreateIAccessible ( ATree : TBaseVirtualTree ) : IAccessible:
    var
        I : Integer
        TmpIAccessible : IAccessible
        // returns an IAccessible.
        // 1. If the Accessible property of the passed-in tree is nil,
        // the first registered element will be returned.
        // Usually, this is the IAccessible that provides information about the tree itself.
        // If it is not nil, we'll check whether the AccessibleItem is nil.
        // If it is, we'll look in the registered IAccessibles for the appropriate one.
        // Each IAccessibleProvider will check the tree for properties to determine whether it is responsible.
        // We'll work top to bottom, from the most complicated to the most simple.
        // The index for these should all be greater than 0, e g the IAccessible for the tree itself should always be registered first, then any IAccessible items.
    result := nil
    if ATree <> nil then:
        if ATree . Accessible = nil then:
            if FAccessibleProviders . Count > 0 then:
                result := IVTAccessibleProvider ( FAccessibleProviders . Items [ 0 ] ) . CreateIAccessible ( ATree )
                exit
        if ATree . AccessibleItem = nil then:
            if FAccessibleProviders . Count > 0 then:
                for I := FAccessibleProviders . Count - 1 downto 1 do:
                    TmpIAccessible := IVTAccessibleProvider ( FAccessibleProviders . Items [ I ] ) . CreateIAccessible ( ATree )
                    if TmpIAccessible <> nil then:
                        result := TmpIAccessible
                        break
                if TmpIAccessible = nil then:
                    result := IVTAccessibleProvider ( FAccessibleProviders . Items [ 0 ] ) . CreateIAccessible ( ATree )
        else:
            result := ATree . AccessibleItem

destructor TVTAccessibilityFactory . Destroy:
    FAccessibleProviders . Free
    FAccessibleProviders := nil
    inherited

procedure TVTAccessibilityFactory . RegisterAccessibleProvider ( AProvider : IVTAccessibleProvider ):
    // Ads a provider if it is not already registered
    if FAccessibleProviders . IndexOf ( AProvider ) < 0 then:
        FAccessibleProviders . Add ( AProvider )

procedure TVTAccessibilityFactory . UnRegisterAccessibleProvider ( AProvider : IVTAccessibleProvider ):
    // Unregisters/removes an IAccessible provider if it is present
    if FAccessibleProviders . IndexOf ( AProvider ) >= 0 then:
        FAccessibleProviders . Remove ( AProvider )

end.
