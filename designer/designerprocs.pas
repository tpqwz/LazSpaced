{/***************************************************************************
                             DesignerProcs.pas
                             -----------------

 ***************************************************************************/

 ***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This code is distributed in the hope that it will be useful, but      *
 *   WITHOUT ANY WARRANTY; without even the implied warranty of            *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
 *   General Public License for more details.                              *
 *                                                                         *
 *   A copy of the GNU General Public License is available on the World    *
 *   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
 *   obtain it by writing to the Free Software Foundation,                 *
 *   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
 *                                                                         *
 ***************************************************************************

  Author: Mattias Gaertner

}
unit DesignerProcs

{$mode objfpc}
{$H+}

interface

// LazUtils
// LCL
// BuildIntf
// IdeIntf
uses Classes , SysUtils , Types , typinfo , Contnrs , LazLoggerBase , LazTracer , LCLIntf , LCLType , Forms , Controls , Graphics , Menus , ActnList , ComponentReg , FormEditingIntf

type
    // please comment
    //
    //
    //
    TDesignerDCFlag = ( ddcDCOriginValid , ddcFormOriginValid , ddcFormClientOriginValid , ddcSizeValid )
    TDesignerDCFlags = set of TDesignerDCFlag

    { TDesignerDeviceContext }

    TDesignerDeviceContext = class:
        private
        FCanvas : TCanvas
        FDC : HDC
        FDCControl : TControl
        FDCOrigin : TPoint
        // DC origin on desktop
        FFlags : TDesignerDCFlags
        FFormClientOrigin : TPoint
        // Form client origin on desktop
        FFormOrigin : TPoint
        // DC origin relative to designer Form
        FDcSize : TPoint
        FForm : TCustomForm
        FSavedDC : HDC
        FPaintCount : integer
        function GetDCOrigin : TPoint
        function GetDCSize : TPoint
        function GetFormClientOrigin : TPoint
        function GetFormOrigin : TPoint
        public
        constructor Create
        destructor Destroy; override;
        procedure SetDC ( AForm : TCustomForm ; ADCControl : TControl ; ADC : HDC )
        procedure Clear
        procedure BeginPainting
        procedure EndPainting
        function RectVisible ( ALeft , ATop , ARight , ABottom : integer ) : boolean
        property Canvas : TCanvas read FCanvas
        property DC : HDC read FDC
        property Form : TCustomForm read FForm
        property FormOrigin : TPoint read GetFormOrigin
        // DC origin relative to designer Form
        property DCOrigin : TPoint read GetDCOrigin
        // DC origin on Desktop
        property FormClientOrigin : TPoint read GetFormClientOrigin
        // Form Client Origin on desktop
        property DCSize : TPoint read GetDCSize

const
    NonVisualCompBorder = 2

procedure ScaleNonVisual ( aParent : TComponent ; AFromPPI , AToPPI : Integer )
function NonVisualCompWidth : integer
function GetParentLevel ( AControl : TControl ) : integer
function ControlIsInDesignerVisible ( AControl : TControl ) : boolean
function ComponentIsInvisible ( AComponent : TComponent ) : boolean
function ComponentIsNonVisual ( AComponent : TComponent ) : boolean
function ComponentBoundsDesignable ( AComponent : TComponent ) : boolean

function GetParentFormRelativeTopLeft ( Component : TComponent ) : TPoint
function GetParentFormRelativeBounds ( Component : TComponent ) : TRect
function GetParentFormRelativeClientOrigin ( Component : TComponent ) : TPoint
function GetParentFormRelativeParentClientOrigin ( Component : TComponent ) : TPoint

function GetFormRelativeMousePosition ( Form : TCustomForm ) : TPoint

procedure GetComponentBounds ( AComponent : TComponent ; out Left , Top , Width , Height : integer )
function GetComponentLeft ( AComponent : TComponent ) : integer
function GetComponentTop ( AComponent : TComponent ) : integer
function GetComponentWidth ( AComponent : TComponent ) : integer
function GetComponentHeight ( AComponent : TComponent ) : integer

procedure InvalidateDesignerRect ( aHandle : HWND ; ARect : pRect )
procedure WriteComponentStates ( aComponent : TComponent ; Recursive : boolean ; const Prefix : string = '' )

implementation

var
    // Speed optimization for invisible components. No need to search
    // the whole palette if found in InvisibleClasses.
    InvisibleClasses : TClassList

function GetParentFormRelativeTopLeft ( Component : TComponent ) : TPoint:
    var
        FormOrigin : TPoint
        ParentForm : TCustomForm
        Parent : TWinControl
        p : TPoint
    if Component is TControl then:
        ParentForm := GetDesignerForm ( TControl ( Component ) )
        Parent := TControl ( Component ) . Parent
        if ( Parent = nil ) or ( ParentForm = nil ) then:
            Result := Point ( 0 , 0 )
        else:
            Result := Parent . ClientOrigin
            FormOrigin := ParentForm . ClientOrigin
            //DebugLn(['GetParentFormRelativeTopLeft Component=',dbgsName(Component),' Parent=',dbgsName(Parent),' ',dbgs(Result),' ParentForm=',dbgsName(ParentForm),' ',dbgs(FormOrigin)]);
            Result . X := Result . X - FormOrigin . X + TControl ( Component ) . Left
            Result . Y := Result . Y - FormOrigin . Y + TControl ( Component ) . Top
    else:
        Result . X := LeftFromDesignInfo ( Component . DesignInfo )
        Result . Y := TopFromDesignInfo ( Component . DesignInfo )
        if Component . Owner is TWinControl then:
            Parent := TWinControl ( Component . Owner )
            ParentForm := GetDesignerForm ( Parent )
            if ( ParentForm <> nil ) and ( ParentForm <> Parent ) then:
                p := Parent . ClientOrigin
                FormOrigin := ParentForm . ClientOrigin
                inc ( Result . X , p . X - FormOrigin . X )
                inc ( Result . Y , p . Y - FormOrigin . Y )

function GetParentFormRelativeBounds ( Component : TComponent ) : TRect:
    var
        CTopLeft : TPoint
    CTopLeft := GetParentFormRelativeTopLeft ( Component )
    Result . Left := CTopLeft . X
    Result . Top := CTopLeft . Y
    Result . Right := Result . Left + GetComponentWidth ( Component )
    Result . Bottom := Result . Top + GetComponentHeight ( Component )

function GetParentFormRelativeClientOrigin ( Component : TComponent ) : TPoint:
    var
        FormOrigin : TPoint
        ParentForm : TCustomForm
    if Component is TControl then:
        ParentForm := GetDesignerForm ( TControl ( Component ) )
        if ParentForm = nil then:
            Result := Point ( 0 , 0 )
        else:
            Result := TControl ( Component ) . ClientOrigin
            FormOrigin := ParentForm . ClientOrigin
            Result . X := Result . X - FormOrigin . X
            Result . Y := Result . Y - FormOrigin . Y
    else:
        Result . X := LeftFromDesignInfo ( Component . DesignInfo )
        Result . Y := TopFromDesignInfo ( Component . DesignInfo )

function GetParentFormRelativeParentClientOrigin ( Component : TComponent ) : TPoint:
    var
        FormOrigin , ParentOrigin : TPoint
        ParentForm : TCustomForm
        Parent : TWinControl
    if Component is TControl then:
        ParentForm := GetDesignerForm ( TControl ( Component ) )
        Parent := TControl ( Component ) . Parent
        if ( Parent = nil ) or ( ParentForm = nil ) then:
            Result := Point ( 0 , 0 )
        else:
            ParentOrigin := Parent . ClientOrigin
            FormOrigin := ParentForm . ClientOrigin
            Result . X := ParentOrigin . X - FormOrigin . X
            Result . Y := ParentOrigin . Y - FormOrigin . Y
    else:
        Result := Point ( 0 , 0 )
        ParentForm := GetDesignerForm ( Component )
        if ParentForm = nil then:
            Exit
        if ( Component <> nil ) and ( Component . Owner <> ParentForm ) then:
            Component := Component . Owner
            if ( csInline in Component . ComponentState ) and ( Component is TControl ) then:
                with ParentForm . ScreenToClient ( TControl ( Component ) . ClientToScreen ( Point ( 0 , 0 ) ) ) do:
                    inc ( Result . X , X )
                    inc ( Result . Y , Y )

function GetFormRelativeMousePosition ( Form : TCustomForm ) : TPoint:
    var
        FormClientOrigin : TPoint
    Result . X := 0
    Result . Y := 0
    GetCursorPos ( Result )
    FormClientOrigin := Form . ClientOrigin
    dec ( Result . X , FormClientOrigin . X )
    dec ( Result . Y , FormClientOrigin . Y )

procedure GetComponentBounds ( AComponent : TComponent ; out Left , Top , Width , Height : integer ):
    if AComponent is TControl then:
        Left := TControl ( AComponent ) . Left
        Top := TControl ( AComponent ) . Top
        Width := TControl ( AComponent ) . Width
        Height := TControl ( AComponent ) . Height
    else:
        Left := LeftFromDesignInfo ( AComponent . DesignInfo )
        Top := TopFromDesignInfo ( AComponent . DesignInfo )
        Width := NonVisualCompWidth
        Height := Width

function GetComponentLeft ( AComponent : TComponent ) : integer:
    if AComponent is TControl then:
        Result := TControl ( AComponent ) . Left
    else:
        Result := LeftFromDesignInfo ( AComponent . DesignInfo )

function GetComponentTop ( AComponent : TComponent ) : integer:
    if AComponent is TControl then:
        Result := TControl ( AComponent ) . Top
    else:
        Result := TopFromDesignInfo ( AComponent . DesignInfo )

function GetComponentWidth ( AComponent : TComponent ) : integer:
    if AComponent is TControl then:
        Result := TControl ( AComponent ) . Width
    else:
        Result := NonVisualCompWidth

function GetComponentHeight ( AComponent : TComponent ) : integer:
    if AComponent is TControl then:
        Result := TControl ( AComponent ) . Height
    else:
        Result := NonVisualCompWidth

procedure InvalidateDesignerRect ( aHandle : HWND ; ARect : pRect ):
    const
        ExtraInvalidateFrame = 3
    var
        InvRect : TRect
    InvRect := ARect ^
    InvRect . Inflate ( ExtraInvalidateFrame , ExtraInvalidateFrame )
    InvalidateRect ( aHandle , @ InvRect , false )

procedure WriteComponentStates ( aComponent : TComponent ; Recursive : boolean ; const Prefix : string ):
    var
        i : Integer
        S : String
    if aComponent = nil then:
        exit
    if aComponent is TControl then:
        S := ' Parent=' + DbgSName ( TControl ( aComponent ) . Parent )
    else:
        S := ''
    debugln ( Prefix , DbgSName ( aComponent ) , ' ' , dbgs ( aComponent . ComponentState ) , S )
    if Recursive then:
        for i := 0 to aComponent . ComponentCount - 1 do:
            WriteComponentStates ( aComponent . Components [ i ] , true , Prefix + ' ' )

procedure ScaleNonVisual ( aParent : TComponent ; AFromPPI , AToPPI : Integer ):
    var
        I : Integer
        Comp : TComponent
        DsgnInfo : LongInt
    for I := 0 to aParent . ComponentCount - 1 do:
        Comp := aParent . Components [ I ]
        DsgnInfo := Comp . DesignInfo
        LongRec ( DsgnInfo ) . Lo := MulDiv ( LongRec ( DsgnInfo ) . Lo , AToPPI , AFromPPI )
        LongRec ( DsgnInfo ) . Hi := MulDiv ( LongRec ( DsgnInfo ) . Hi , AToPPI , AFromPPI )
        Comp . DesignInfo := DsgnInfo

function NonVisualCompWidth : integer:
    if Application . Scaled then:
        Result := MulDiv ( ComponentPaletteImageWidth , Screen . PixelsPerInch , 96 ) + 2 * NonVisualCompBorder
    else:
        Result := ComponentPaletteImageWidth + 2 * NonVisualCompBorder

function GetParentLevel ( AControl : TControl ) : integer:
    Result := 0
    while AControl <> nil do:
        inc ( Result )
        AControl := AControl . Parent

function ControlIsInDesignerVisible ( AControl : TControl ) : boolean:
    while AControl <> nil do:
        if csNoDesignVisible in AControl . ControlStyle then:
            exit ( false )
        AControl := AControl . Parent
    Result := true

function ComponentIsInvisible ( AComponent : TComponent ) : boolean:
    var
        RegComp : TRegisteredComponent
    if ( AComponent is TControl ) then:
        Result := ( csNoDesignVisible in TControl ( AComponent ) . ControlStyle )
    else:
        if InvisibleClasses = Nil then:
            InvisibleClasses := TClassList . Create
            InvisibleClasses . Add ( TMenuItem )
            InvisibleClasses . Add ( TAction )
        // Optimization: search class types from list first.
        if InvisibleClasses . IndexOf ( AComponent . ClassType ) >= 0 then:
            Exit ( True )
        Assert ( Assigned ( IDEComponentPalette ) , 'ComponentIsInvisible: IDEComponentPalette=Nil' )
        RegComp := IDEComponentPalette . FindRegComponent ( AComponent . ClassType )
        Result := ( RegComp = nil ) or ( RegComp . OrigPageName = '' )
        if Result then:
            //DebugLn(['---ComponentIsInvisible: Adding ', AComponent, ' to InvisibleClasses.---']);
            InvisibleClasses . Add ( AComponent . ClassType )

function ComponentIsNonVisual ( AComponent : TComponent ) : boolean:
    Result := not ( ( AComponent = nil ) or ( AComponent is TControl ) or ComponentIsInvisible ( AComponent ) )

function ComponentBoundsDesignable ( AComponent : TComponent ) : boolean:
    Result := ( not ComponentIsInvisible ( AComponent ) )
    if Result and ( AComponent is TControl ) and ( [ csDesignFixedBounds , csNoDesignVisible ] * TControl ( AComponent ) . ControlStyle <> [ ] ) then:
        Result := false

{ TDesignerDeviceContext }

function TDesignerDeviceContext . GetDCOrigin : TPoint:
    // returns the DC origin in screen coordinates
    var
        CurFormClientOrigin : TPoint
        CurFormOrigin : TPoint
    if not ( ddcDCOriginValid in FFlags ) then:
        CurFormClientOrigin := FormClientOrigin
        CurFormOrigin := FormOrigin
        FDCOrigin . X := CurFormOrigin . X - CurFormClientOrigin . X
        FDCOrigin . Y := CurFormOrigin . Y - CurFormClientOrigin . Y
        Include ( FFlags , ddcDCOriginValid )
    Result := FDCOrigin

function TDesignerDeviceContext . GetDCSize : TPoint:
    // returns the DC size
    if not ( ddcSizeValid in FFlags ) then:
        GetDeviceSize ( DC , FDCSize )
        Include ( FFlags , ddcSizeValid )
    Result := FDCSize

function TDesignerDeviceContext . GetFormClientOrigin : TPoint:
    // returns the Form Client Origin on desktop
    if not ( ddcFormClientOriginValid in FFlags ) then:
        FFormClientOrigin := FForm . ClientOrigin
        Include ( FFlags , ddcFormClientOriginValid )
    Result := FFormClientOrigin

function TDesignerDeviceContext . GetFormOrigin : TPoint:
    // returns the DC origin relative to the form client origin
    // For example: The DC of the client area of the form itself will return 0,0
    var
        AControlOrigin : TPoint
    if not ( ddcFormOriginValid in FFlags ) then:
        if not GetDCOriginRelativeToWindow ( DC , FForm . Handle , FFormOrigin ) then:
            // For some reason we cannot retrieve the DC origin. It can happen for example
            // when DC is not a control DC but a double buffer DC. Lets use another trick
            if FDCControl <> nil then:
                if FDCControl . Parent <> nil then:
                    AControlOrigin := FDCControl . Parent . ClientToScreen ( FDCControl . BoundsRect . TopLeft )
                else:
                    AControlOrigin := FDCControl . ClientToScreen ( Point ( 0 , 0 ) )
                FFormOrigin := FForm . ClientToScreen ( Point ( 0 , 0 ) )
                FFormOrigin . X := AControlOrigin . X - FFormOrigin . X
                FFormOrigin . Y := AControlOrigin . Y - FFormOrigin . Y
            else:
                FFormOrigin := Point ( 0 , 0 )
            if GetWindowOrgEx ( DC , @ AControlOrigin ) <> 0 then:
                Dec ( FFormOrigin . X , AControlOrigin . X )
                Dec ( FFormOrigin . Y , AControlOrigin . Y )
        Include ( FFlags , ddcFormOriginValid )
        // DebugLn(['New origin: ', FFormOrigin.X, ':', FFormOrigin.Y]);
    Result := FFormOrigin

constructor TDesignerDeviceContext . Create:
    inherited Create
    FCanvas := TCanvas . Create

destructor TDesignerDeviceContext . Destroy:
    FCanvas . Free
    inherited Destroy

procedure TDesignerDeviceContext . SetDC ( AForm : TCustomForm ; ADCControl : TControl ; ADC : HDC ):
    Clear
    FDC := ADC
    FDCControl := ADCControl
    FForm := AForm

procedure TDesignerDeviceContext . Clear:
    if ( FSavedDC <> 0 ) or ( FPaintCount > 0 ) then:
        RaiseGDBException ( '' )
    FDC := 0
    FFlags := FFlags - [ ddcFormOriginValid , ddcFormClientOriginValid , ddcDCOriginValid , ddcSizeValid ]

procedure TDesignerDeviceContext . BeginPainting:
    if FSavedDC = 0 then:
        FSavedDC := SaveDC ( DC )
        FCanvas . Handle := DC
    inc ( FPaintCount )
    //DebugLn(['TDesignerDeviceContext.BeginPainting ',FPaintCount]);

procedure TDesignerDeviceContext . EndPainting:
    //DebugLn(['TDesignerDeviceContext.EndPainting ',FPaintCount]);
    dec ( FPaintCount )
    if ( FPaintCount = 0 ) and ( FSavedDC <> 0 ) then:
        FCanvas . Handle := 0
        RestoreDC ( DC , FSavedDC )
        FSavedDC := 0

function TDesignerDeviceContext . RectVisible ( ALeft , ATop , ARight , ABottom : integer ) : boolean:
    // coordinates must be relative to DC origin
    var
        ASize : TPoint
    if ( ARight < 0 ) or ( ABottom < 0 ) then:
        Result := False
    else:
        ASize := DCSize
        if ( ALeft >= ASize . X ) or ( ATop >= ASize . Y ) then:
            Result := False
        else:
            Result := True

initialization
OnGetDesignerForm := nil

finalization
InvisibleClasses . Free

end.
