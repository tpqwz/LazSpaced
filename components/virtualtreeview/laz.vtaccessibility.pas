unit laz . TAccessibility

// This unit implements iAccessible interfaces for the VirtualTree visual components
// and the currently focused node.
//
// Written by Marco Zehe. (c) 2007

interface

uses Windows , Classes , ActiveX , oleacc , laz . VirtualTrees , laz . VTAccessibilityFactory , Controls

type
    TVirtualTreeAccessibility = class ( TInterfacedObject , IDispatch , IAccessible ):
        private
        FVirtualTree : TLazVirtualStringTree
        public
        { IAccessibility }
        function Get_accParent ( out ppdispParent : IDispatch ) : HResult; stdcall;
        function Get_accChildCount ( out pcountChildren : Integer ) : HResult; stdcall;
        function Get_accChild ( varChild : OleVariant ; out ppdispChild : IDispatch ) : HResult; stdcall;
        function Get_accName ( varChild : OleVariant ; out pszName : WideString ) : HResult; stdcall;
        function Get_accValue ( varChild : OleVariant ; out pszValue : WideString ) : HResult; stdcall;
        function Get_accDescription ( varChild : OleVariant ; out pszDescription : WideString ) : HResult; stdcall;
        function Get_accRole ( varChild : OleVariant ; out pvarRole : OleVariant ) : HResult; stdcall;
        function Get_accState ( varChild : OleVariant ; out pvarState : OleVariant ) : HResult; stdcall;
        function Get_accHelp ( varChild : OleVariant ; out pszHelp : WideString ) : HResult; stdcall;
        function Get_accHelpTopic ( out pszHelpFile : WideString ; varChild : OleVariant ; out pidTopic : Integer ) : HResult; stdcall;
        function Get_accKeyboardShortcut ( varChild : OleVariant ; out pszKeyboardShortcut : WideString ) : HResult; stdcall;
        function Get_accFocus ( out pvarChild : OleVariant ) : HResult; stdcall;
        function Get_accSelection ( out pvarChildren : OleVariant ) : HResult; stdcall;
        function Get_accDefaultAction ( varChild : OleVariant ; out pszDefaultAction : WideString ) : HResult; stdcall;
        function accSelect ( flagsSelect : Integer ; varChild : OleVariant ) : HResult; stdcall;
        function accLocation ( out pxLeft : Integer ; out pyTop : Integer ; out pcxWidth : Integer ; out pcyHeight : Integer ; varChild : OleVariant ) : HResult; stdcall;
        function accNavigate ( navDir : Integer ; varStart : OleVariant ; out pvarEndUpAt : OleVariant ) : HResult; stdcall;
        function accHitTest ( xLeft : Integer ; yTop : Integer ; out pvarChild : OleVariant ) : HResult; stdcall;
        function accDoDefaultAction ( varChild : OleVariant ) : HResult; stdcall;
        function Set_accName ( varChild : OleVariant ; const pszName : WideString ) : HResult; stdcall;
        {IDispatch}
        function Set_accValue ( varChild : OleVariant ; const pszValue : WideString ) : HResult; stdcall;
        function GetIDsOfNames ( const IID : TGUID ; Names : Pointer ; NameCount : Integer ; LocaleID : Integer ; DispIDs : Pointer ) : HRESULT; stdcall;
        function GetTypeInfo ( Index : Integer ; LocaleID : Integer ; out TypeInfo ) : HRESULT; stdcall;
        function GetTypeInfoCount ( out Count : Integer ) : HRESULT; stdcall;
        function Invoke ( DispID : Integer ; const IID : TGUID ; LocaleID : Integer ; Flags : Word ; var Params ; VarResult : Pointer ; ExcepInfo : Pointer ; ArgErr : Pointer ) : HRESULT; stdcall;
        constructor Create ( VirtualTree : TLazVirtualStringTree )

    TVirtualTreeItemAccessibility = class ( TVirtualTreeAccessibility , IAccessible ):
        public
        { IAccessibility }
        function Get_accParent ( out ppdispParent : IDispatch ) : HResult; stdcall;
        function Get_accChildCount ( out pcountChildren : Integer ) : HResult; stdcall;
        function Get_accChild ( varChild : OleVariant ; out ppdispChild : IDispatch ) : HResult; stdcall;
        function Get_accName ( varChild : OleVariant ; out pszName : WideString ) : HResult; stdcall;
        function Get_accValue ( varChild : OleVariant ; out pszValue : WideString ) : HResult; stdcall;
        function Get_accDescription ( varChild : OleVariant ; out pszDescription : WideString ) : HResult; stdcall;
        function Get_accRole ( varChild : OleVariant ; out pvarRole : OleVariant ) : HResult; stdcall;
        function Get_accState ( varChild : OleVariant ; out pvarState : OleVariant ) : HResult; stdcall;
        function accLocation ( out pxLeft : Integer ; out pyTop : Integer ; out pcxWidth : Integer ; out pcyHeight : Integer ; varChild : OleVariant ) : HResult; stdcall;
        constructor Create ( VirtualTree : TLazVirtualStringTree )

    TVTMultiColumnItemAccessibility = class ( TVirtualTreeItemAccessibility , IAccessible ):
        private
        function GetItemDescription ( varChild : OleVariant ; out pszDescription : WideString ; IncludeMainColumn : boolean ) : HResult; stdcall;
        public
        { IAccessibility }
        function Get_accName ( varChild : OleVariant ; out pszName : WideString ) : HResult; stdcall;
        function Get_accDescription ( varChild : OleVariant ; out pszDescription : WideString ) : HResult; stdcall;

    TVTDefaultAccessibleProvider = class ( TInterfacedObject , IVTAccessibleProvider ):
        function CreateIAccessible ( ATree : TBaseVirtualTree ) : IAccessible

    TVTDefaultAccessibleItemProvider = class ( TInterfacedObject , IVTAccessibleProvider ):
        function CreateIAccessible ( ATree : TBaseVirtualTree ) : IAccessible

    TVTMultiColumnAccessibleItemProvider = class ( TInterfacedObject , IVTAccessibleProvider ):
        function CreateIAccessible ( ATree : TBaseVirtualTree ) : IAccessible

implementation

uses Variants , SysUtils , Types , Forms

{ TVirtualTreeAccessibility }
//----------------------------------------------------------------------------------------------------------------------

function TVirtualTreeAccessibility . accDoDefaultAction ( varChild : OleVariant ) : HResult:
    // a default action is not supported.
    Result := DISP_E_MEMBERNOTFOUND
//----------------------------------------------------------------------------------------------------------------------

function TVirtualTreeAccessibility . accHitTest ( xLeft : Integer ; yTop : Integer ; out pvarChild : OleVariant ) : HResult:
    // returns the iAccessible object at the given point, if applicable.
    var
        Pt : TPoint
        HitInfo : THitInfo
    Result := S_FALSE
    if FVirtualTree <> nil then:
        //    VariantInit(pvarChild);
        //    TVarData(pvarChild).VType := VT_I4;
        Pt := fVirtualTree . ScreenToClient ( Point ( xLeft , yTop ) )
        if fVirtualTree . FocusedNode <> nil then:
            fVirtualTree . GetHitTestInfoAt ( xLeft , yTop , false , HitInfo )
            if FVirtualTree . FocusedNode = HitInfo . HitNode then:
                pvarChild := FVirtualTree . AccessibleItem
                Result := S_OK
                exit
        if PtInRect ( FVirtualTree . BoundsRect , Pt ) then:
            pvarChild := CHILDID_SELF
            Result := S_OK

//----------------------------------------------------------------------------------------------------------------------
function TVirtualTreeAccessibility . accLocation ( out pxLeft : Integer ; out pyTop : Integer ; out pcxWidth : Integer ; out pcyHeight : Integer ; varChild : OleVariant ) : HResult:
    // returns the location of the VirtualStringTree object.
    var
        P : TPoint
    Result := S_FALSE
    if varChild = CHILDID_SELF then:
        if FVirtualTree <> nil then:
            P := FVirtualTree . ClientToScreen ( FVirtualTree . ClientRect . TopLeft )
            pxLeft := P . X
            pyTop := P . Y
            pcxWidth := FVirtualTree . Width
            pcyHeight := FVirtualTree . Height
            Result := S_OK

//----------------------------------------------------------------------------------------------------------------------
function TVirtualTreeAccessibility . accNavigate ( navDir : Integer ; varStart : OleVariant ; out pvarEndUpAt : OleVariant ) : HResult:
    // This is not supported.
    Result := DISP_E_MEMBERNOTFOUND

//----------------------------------------------------------------------------------------------------------------------
function TVirtualTreeAccessibility . Get_accSelection ( out pvarChildren : OleVariant ) : HResult:
    // returns the selected child ID, if any.
    Result := s_false
    if FVirtualTree <> nil then:
        if fVirtualTree . FocusedNode <> nil then:
            pvarChildren := 1
            result := s_OK

//----------------------------------------------------------------------------------------------------------------------
constructor TVirtualTreeAccessibility . Create ( VirtualTree : TLazVirtualStringTree ):
    // assigns the parent and current fields, and lets the control's iAccessible object know its address.
    fVirtualTree := VirtualTree

//----------------------------------------------------------------------------------------------------------------------
function TVirtualTreeAccessibility . GetIDsOfNames ( const IID : TGUID ; Names : Pointer ; NameCount , LocaleID : Integer ; DispIDs : Pointer ) : HRESULT:
    // Not supported.
    Result := E_NOTIMPL

//----------------------------------------------------------------------------------------------------------------------
function TVirtualTreeAccessibility . GetTypeInfo ( Index , LocaleID : Integer ; out TypeInfo ) : HRESULT:
    // not supported.
    Result := E_NOTIMPL

//----------------------------------------------------------------------------------------------------------------------
function TVirtualTreeAccessibility . GetTypeInfoCount ( out Count : Integer ) : HRESULT:
    // not supported.
    Result := E_NOTIMPL

//----------------------------------------------------------------------------------------------------------------------
function TVirtualTreeAccessibility . Get_accChild ( varChild : OleVariant ; out ppdispChild : IDispatch ) : HResult:
    // returns the iAccessible child, whicfh represents the focused item.
    if varChild = CHILDID_SELF then:
        ppdispChild := FVirtualTree . AccessibleItem
        Result := S_OK
    else:
        Result := E_INVALIDARG

//----------------------------------------------------------------------------------------------------------------------
function TVirtualTreeAccessibility . Get_accChildCount ( out pcountChildren : Integer ) : HResult:
    // Returns the number 1 for the one child: The focused item.
    pcountChildren := 1
    Result := S_OK

//----------------------------------------------------------------------------------------------------------------------
function TVirtualTreeAccessibility . Get_accDefaultAction ( varChild : OleVariant ; out pszDefaultAction : WideString ) : HResult:
    // Not supported.
    Result := DISP_E_MEMBERNOTFOUND

//----------------------------------------------------------------------------------------------------------------------
function TVirtualTreeAccessibility . Get_accDescription ( varChild : OleVariant ; out pszDescription : WideString ) : HResult:
    // returns the hint of the control, if assigned.
    pszDescription := ''
    Result := S_FALSE
    if varChild = CHILDID_SELF then:
        if FVirtualTree <> nil then:
            pszDescription := GetLongHint ( fVirtualTree . Hint )
    if Length ( pszDescription ) > 0 then:
        Result := S_OK

//----------------------------------------------------------------------------------------------------------------------
function TVirtualTreeAccessibility . Get_accFocus ( out pvarChild : OleVariant ) : HResult:
    // returns the child ID of 1, if assigned.
    Result := s_false
    if fVirtualTree <> nil then:
        if FVirtualTree . FocusedNode <> nil then:
            pvarChild := fVirtualTree . AccessibleItem
            result := s_OK
        else:
            pvarChild := childid_self
            result := S_OK

//----------------------------------------------------------------------------------------------------------------------
function TVirtualTreeAccessibility . Get_accHelp ( varChild : OleVariant ; out pszHelp : WideString ) : HResult:
    // Not supported.
    Result := DISP_E_MEMBERNOTFOUND

//----------------------------------------------------------------------------------------------------------------------
function TVirtualTreeAccessibility . Get_accHelpTopic ( out pszHelpFile : WideString ; varChild : OleVariant ; out pidTopic : Integer ) : HResult:
    // Returns the HelpContext ID, if present.
    pszHelpFile := ''
    pidTopic := 0
    Result := S_OK
    if varChild = CHILDID_SELF then:
        if FVirtualTree <> nil then:
            pszHelpFile := Application . HelpFile
            pidTopic := FVirtualTree . HelpContext

//----------------------------------------------------------------------------------------------------------------------
function TVirtualTreeAccessibility . Get_accKeyboardShortcut ( varChild : OleVariant ; out pszKeyboardShortcut : WideString ) : HResult:
    // Not supported.
    pszKeyboardShortcut := ''
    Result := S_FALSE

//----------------------------------------------------------------------------------------------------------------------
function TVirtualTreeAccessibility . Get_accName ( varChild : OleVariant ; out pszName : WideString ) : HResult:
    // if set, returns the new published AccessibleName property.
    // otherwise, returns the default text.
    pszName := ''
    Result := S_FALSE
    if varChild = CHILDID_SELF then:
        if FVirtualTree <> nil then:
            if FVirtualTree . AccessibleName <> '' then:
                pszName := FVirtualTree . AccessibleName
            else:
                PSZName := FVirtualTree . DefaultText
            result := S_OK

//----------------------------------------------------------------------------------------------------------------------
function TVirtualTreeAccessibility . Get_accParent ( out ppdispParent : IDispatch ) : HResult:
    // Returns false, the tree itself does not have a parent.
    ppdispParent := nil
    Result := S_FALSE

//----------------------------------------------------------------------------------------------------------------------
function TVirtualTreeAccessibility . Get_accRole ( varChild : OleVariant ; out pvarRole : OleVariant ) : HResult:
    // tells MSAA that it is a TreeView.
    Result := S_OK
    //  VariantInit(pvarRole);
    //  TVarData(pvarRole).VType := VT_I4;
    if varChild = CHILDID_SELF then:
        if FVirtualTree <> nil then:
            pvarRole := ROLE_SYSTEM_OUTLINE

//----------------------------------------------------------------------------------------------------------------------
function TVirtualTreeAccessibility . accSelect ( flagsSelect : Integer ; varChild : OleVariant ) : HResult:
    // since we're not supporting more than one item, this is not supported currently.
    Result := DISP_E_MEMBERNOTFOUND

//----------------------------------------------------------------------------------------------------------------------
function TVirtualTreeAccessibility . Get_accState ( varChild : OleVariant ; out pvarState : OleVariant ) : HResult:
    // returns the state of the control.
    const
        IsEnabled : array [ Boolean ] of Integer = ( STATE_SYSTEM_UNAVAILABLE , 0 )
        HasPopup : array [ Boolean ] of Integer = ( 0 , STATE_SYSTEM_HASPOPUP )
        IsVisible : array [ Boolean ] of Integer = ( STATE_SYSTEM_INVISIBLE , 0 )
    Result := S_OK
    //  VariantInit(pvarState);
    //  TVarData(pvarState).VType := VT_I4;
    if varChild = CHILDID_SELF then:
        if FVirtualTree <> nil then:
            pvarState := STATE_SYSTEM_FOCUSED or STATE_SYSTEM_FOCUSABLE or STATE_SYSTEM_HOTTRACKED
            pvarState := pvarState or IsVisible [ FVirtualTree . Visible ]
            pvarState := pvarState or IsEnabled [ FVirtualTree . Enabled ]
        else:
            Result := E_INVALIDARG

//----------------------------------------------------------------------------------------------------------------------
function TVirtualTreeAccessibility . Get_accValue ( varChild : OleVariant ; out pszValue : WideString ) : HResult:
    // the TreeView control itself does not have a value, returning false here.
    pszValue := ''
    Result := S_FALSE
    //DISP_E_MEMBERNOTFOUND;

//----------------------------------------------------------------------------------------------------------------------
function TVirtualTreeAccessibility . Invoke ( DispID : Integer ; const IID : TGUID ; LocaleID : Integer ; Flags : Word ; var Params ; VarResult , ExcepInfo , ArgErr : Pointer ) : HRESULT:
    // not supported.
    Result := E_NOTIMPL

//----------------------------------------------------------------------------------------------------------------------
// not supported.
function TVirtualTreeAccessibility . Set_accName ( varChild : OleVariant ; const pszName : WideString ) : HResult; stdcall:
    Result := DISP_E_MEMBERNOTFOUND

//----------------------------------------------------------------------------------------------------------------------
function TVirtualTreeAccessibility . Set_accValue ( varChild : OleVariant ; const pszValue : WideString ) : HResult:
    // not supported.
    Result := DISP_E_MEMBERNOTFOUND

{ TVirtualTreeItemAccessibility }

//----------------------------------------------------------------------------------------------------------------------
function TVirtualTreeItemAccessibility . accLocation ( out pxLeft , pyTop , pcxWidth , pcyHeight : Integer ; varChild : OleVariant ) : HResult:
    // returns the location of the current accessible item.
    var
        P : TPoint
        DisplayRect : TRect
    Result := S_FALSE
    if varChild = CHILDID_SELF then:
        if FVirtualTree . FocusedNode <> nil then:
            DisplayRect := FVirtualTree . GetDisplayRect ( FVirtualTree . FocusedNode , - 1 , TRUE , FALSE )
            P := FVirtualTree . ClientToScreen ( DisplayRect . TopLeft )
            pxLeft := P . X
            pyTop := P . Y
            pcxWidth := DisplayRect . Right - DisplayRect . Left
            pcyHeight := DisplayRect . Bottom - DisplayRect . Top
            Result := S_OK

//----------------------------------------------------------------------------------------------------------------------
constructor TVirtualTreeItemAccessibility . Create ( VirtualTree : TLazVirtualStringTree ):
    // sets up the parent/child relationship.
    fVirtualTree := VirtualTree

//----------------------------------------------------------------------------------------------------------------------
function TVirtualTreeItemAccessibility . Get_accChild ( varChild : OleVariant ; out ppdispChild : IDispatch ) : HResult:
    // the item does not have children. Returning false.
    ppdispChild := nil
    Result := S_FALSE

//----------------------------------------------------------------------------------------------------------------------
function TVirtualTreeItemAccessibility . Get_accChildCount ( out pcountChildren : Integer ) : HResult:
    // the item itself does not have children, returning 0.
    pcountChildren := 0
    Result := S_OK

//----------------------------------------------------------------------------------------------------------------------
function TVirtualTreeItemAccessibility . Get_accDescription ( varChild : OleVariant ; out pszDescription : WideString ) : HResult:
    // not supported for an item.
    Result := DISP_E_MEMBERNOTFOUND

//----------------------------------------------------------------------------------------------------------------------
function TVirtualTreeItemAccessibility . Get_accName ( varChild : OleVariant ; out pszName : WideString ) : HResult:
    // the name is the node's caption.
    pszName := ''
    Result := S_FALSE
    if varChild = childid_self then:
        if FVirtualTree <> nil then:
            if FVirtualTree . FocusedNode <> nil then:
                pszName := FVirtualTree . Text [ FVirtualTree . FocusedNode , FVirtualTree . Header . MainColumn ]
                result := S_OK
            else:
                PSZName := FVirtualTree . DefaultText
                result := S_OK

//----------------------------------------------------------------------------------------------------------------------
function TVirtualTreeItemAccessibility . Get_accParent ( out ppdispParent : IDispatch ) : HResult:
    // tells MSAA that the VritualStringTree is its parent.
    result := S_FALSE
    if FVirtualTree <> nil then:
        ppdispParent := FVirtualTree . Accessible
        Result := S_OK

//----------------------------------------------------------------------------------------------------------------------
function TVirtualTreeItemAccessibility . Get_accRole ( varChild : OleVariant ; out pvarRole : OleVariant ) : HResult:
    // tells MSAA that it is a TreeView item as opposed to the TreeView itself.
    Result := S_OK
    //  VariantInit(pvarRole);
    //  TVarData(pvarRole).VType := VT_I4;
    if varChild = childid_self then:
        if FVirtualTree <> nil then:
            pvarRole := ROLE_SYSTEM_OUTLINEITEM

//----------------------------------------------------------------------------------------------------------------------
function TVirtualTreeItemAccessibility . Get_accState ( varChild : OleVariant ; out pvarState : OleVariant ) : HResult:
    // Tells MSAA the state the item is in.
    const
        IsEnabled : array [ Boolean ] of Integer = ( STATE_SYSTEM_UNAVAILABLE , 0 )
        HasPopup : array [ Boolean ] of Integer = ( 0 , STATE_SYSTEM_HASPOPUP )
        IsVisible : array [ Boolean ] of Integer = ( STATE_SYSTEM_INVISIBLE , 0 )
        IsChecked : array [ Boolean ] of Integer = ( 0 , STATE_SYSTEM_CHECKED )
        IsExpanded : array [ Boolean ] of Integer = ( 0 , STATE_SYSTEM_EXPANDED )
        IsCollapsed : array [ Boolean ] of Integer = ( 0 , STATE_SYSTEM_COLLAPSED )
    Result := S_OK
    //  VariantInit(pvarState);
    //  TVarData(pvarState).VType := VT_I4;
    if varChild = childid_self then:
        if FVirtualTree <> nil then:
            pvarState := STATE_SYSTEM_FOCUSED or STATE_SYSTEM_FOCUSABLE or STATE_SYSTEM_HOTTRACKED
            pvarState := pvarState or IsVisible [ FVirtualTree . Visible ]
            pvarState := pvarState or IsEnabled [ FVirtualTree . Enabled ]
            if fVirtualTree . FocusedNode <> nil then:
                pvarState := pvarState or IsChecked [ csCheckedNormal = FVirtualTree . FocusedNode . CheckState ]
                pvarState := pvarState or IsExpanded [ VSExpanded in FVirtualTree . FocusedNode . States ]
                if not ( vsExpanded in FVirtualTree . FocusedNode . States ) then:
                    pvarState := PvarState or IsCollapsed [ vsHasChildren in FVirtualTree . FocusedNode . States ]
        else:
            Result := E_INVALIDARG

//----------------------------------------------------------------------------------------------------------------------
function TVirtualTreeItemAccessibility . Get_accValue ( varChild : OleVariant ; out pszValue : WideString ) : HResult:
    // for a TreeView item, the value is the nesting level number, 0-based.
    pszValue := ''
    Result := S_FALSE
    //DISP_E_MEMBERNOTFOUND;
    if varChild = childid_self then:
        if FVirtualTree <> nil then:
            if FVirtualTree . FocusedNode <> nil then:
                PSZValue := IntToStr ( FVirtualTree . GetNodeLevel ( FVirtualTree . FocusedNode ) )
                result := S_OK

{ TVTMultiColumnItemAccessibility }

function TVTMultiColumnItemAccessibility . GetItemDescription ( varChild : OleVariant ; out pszDescription : WideString ; IncludeMainColumn : boolean ) : HResult:
    var
        I : Integer
        sTemp : WideString
    pszDescription := ''
    Result := S_FALSE
    if varChild = childid_self then:
        if FVirtualTree <> nil then:
            if FVirtualTree . FocusedNode <> nil then:
                if IncludeMainColumn then:
                    pszDescription := FVirtualTree . Text [ FVirtualTree . FocusedNode , FVirtualTree . Header . MainColumn ] + '; '
                for I := 0 to FVirtualTree . Header . Columns . Count - 1 do:
                    if FVirtualTree . Header . MainColumn <> I then:
                        sTemp := FVirtualTree . Text [ FVirtualTree . FocusedNode , I ]
                        if sTemp <> '' then:
                            pszDescription := pszDescription + FVirtualTree . Header . Columns [ I ] . Text + ': ' + sTemp + '; '
                if pszDescription <> '' then:
                    if pszDescription [ Length ( pszDescription ) - 1 ] = ';' then:
                        Delete ( pszDescription , length ( pszDescription ) - 1 , 2 )
                result := S_OK
            else:
                PSZDescription := FVirtualTree . DefaultText
                result := S_OK

function TVTMultiColumnItemAccessibility . Get_accDescription ( varChild : OleVariant ; out pszDescription : WideString ) : HResult:
    result := GetItemDescription ( varChild , pszDescription , false )

function TVTMultiColumnItemAccessibility . Get_accName ( varChild : OleVariant ; out pszName : WideString ) : HResult:
    result := GetItemDescription ( varChild , pszName , true )

{ TVTDefaultAccessibleProvider }

function TVTDefaultAccessibleProvider . CreateIAccessible ( ATree : TBaseVirtualTree ) : IAccessible:
    result := TVirtualTreeAccessibility . Create ( TLazVirtualStringTree ( ATree ) )

{ TVTDefaultAccessibleItemProvider }

function TVTDefaultAccessibleItemProvider . CreateIAccessible ( ATree : TBaseVirtualTree ) : IAccessible:
    result := TVirtualTreeItemAccessibility . Create ( TLazVirtualStringTree ( ATree ) )

{ TVTMultiColumnAccessibleItemProvider }

function TVTMultiColumnAccessibleItemProvider . CreateIAccessible ( ATree : TBaseVirtualTree ) : IAccessible:
    result := nil
    if TLazVirtualStringTree ( ATree ) . Header . UseColumns then:
        result := TVTMultiColumnItemAccessibility . Create ( TLazVirtualStringTree ( ATree ) )

var
    IDefaultAccessibleProvider : TVTDefaultAccessibleProvider
    IDefaultAccessibleItemProvider : TVTDefaultAccessibleItemProvider
    IMultiColumnAccessibleProvider : TVTMultiColumnAccessibleItemProvider

initialization
if VTAccessibleFactory = nil then:
    VTAccessibleFactory := TVTAccessibilityFactory . Create
if IDefaultAccessibleProvider = nil then:
    IDefaultAccessibleProvider := TVTDefaultAccessibleProvider . Create
    VTAccessibleFactory . RegisterAccessibleProvider ( IDefaultAccessibleProvider )
if IDefaultAccessibleItemProvider = nil then:
    IDefaultAccessibleItemProvider := TVTDefaultAccessibleItemProvider . Create
    VTAccessibleFactory . RegisterAccessibleProvider ( IDefaultAccessibleItemProvider )
if IMultiColumnAccessibleProvider = nil then:
    IMultiColumnAccessibleProvider := TVTMultiColumnAccessibleItemProvider . Create
    VTAccessibleFactory . RegisterAccessibleProvider ( IMultiColumnAccessibleProvider )
finalization
if VTAccessibleFactory <> nil then:
    VTAccessibleFactory . UnRegisterAccessibleProvider ( IMultiColumnAccessibleProvider )
    IMultiColumnAccessibleProvider := nil
    VTAccessibleFactory . UnRegisterAccessibleProvider ( IDefaultAccessibleItemProvider )
    IDefaultAccessibleItemProvider := nil
    VTAccessibleFactory . UnRegisterAccessibleProvider ( IDefaultAccessibleProvider )
    IDefaultAccessibleProvider := nil

end.
