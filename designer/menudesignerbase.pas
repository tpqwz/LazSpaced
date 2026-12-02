{***************************************************************************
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

  Author: Howard Page-Clark, Juha Manninen and other contributors }

unit MenuDesignerBase

{$mode objfpc}
{$H+}

interface

// FCL
// LCL
// LazUtils
// IdeIntf
// IDE
uses Classes , SysUtils , fgl , Controls , Forms , Menus , Graphics , LazLoggerBase , FormEditingIntf , ComponentEditors , MenuShortcuts , MenuTemplates

type

    TShadowItemDisplayState = ( dsNormal , dsSelected , dsDisabled )
    TByteArray = Array of Byte

    { TShadowItemBase }

    TShadowItemBase = class ( TCustomControl ):
        private
        protected
        FRealItem : TMenuItem
        FState : TShadowItemDisplayState
        public
        constructor Create ( AOwner : TComponent ; aRealItem : TMenuItem ); reintroduce;
        destructor Destroy; override;
        function GetHeight : integer
        function GetWidth : integer; virtual; abstract;
        procedure ShowDisabled
        procedure ShowNormal
        procedure ShowSelected
        public
        property RealItem : TMenuItem read FRealItem write FRealItem

    TShadowItemList = specialize TFPGList < TShadowItemBase >

    { TShadowBoxBase }

    TShadowBoxBase = class ( TCustomControl ):
        private
        function GetRadioGroupValues : TByteArray
        protected
        FLevel : integer
        FLastRIValue : boolean
        FParentBox : TShadowBoxBase
        FParentMenuItem : TMenuItem
        FShadowList : TShadowItemList
        function GetIsMainMenu : boolean; virtual; abstract;
        function GetIsMenuBar : boolean; virtual; abstract;
        public
        constructor Create ( AOwner : TComponent ; aParentItem : TMenuItem ); reintroduce;
        destructor Destroy; override;
        public
        function GetInnerDims : TPoint
        property IsMainMenu : boolean read GetIsMainMenu
        property IsMenuBar : boolean read GetIsMenuBar
        property Level : integer read FLevel
        property LastRIValue : boolean read FLastRIValue write FLastRIValue
        property ParentMenuItem : TMenuItem read FParentMenuItem
        property ParentBox : TShadowBoxBase read FParentBox
        property ShadowList : TShadowItemList read FShadowList
        property RadioGroupValues : TByteArray read GetRadioGroupValues

    TShadowBoxList = specialize TFPGList < TShadowBoxBase >

    { TShadowMenuBase }

    TShadowMenuBase = class ( TScrollBox ):
        private
        protected
        FEditorDesigner : TComponentEditorDesigner
        FLookupRoot : TComponent
        FMainCanvas : TCanvas
        FMenu : TMenu
        FSelectedMenuItem : TMenuItem
        FBoxList : TShadowBoxList
        function GetStringWidth ( const aText : string ; isBold : boolean ) : integer
        public
        constructor Create ( AOwner : TComponent ; aMenu : TMenu ); reintroduce;
        destructor Destroy; override;
        procedure RefreshFakes; virtual; abstract;
        procedure SetSelectedMenuItem ( aMI : TMenuItem ; viaDesigner , prevWasDeleted : boolean ); virtual; abstract;
        procedure UpdateBoxLocationsAndSizes; virtual; abstract;
        function GetParentBoxForMenuItem ( aMI : TMenuItem ) : TShadowBoxBase
        function GetShadowForMenuItem ( aMI : TMenuItem ) : TShadowItemBase
        function IsMainMenu : boolean
        public
        property EditorDesigner : TComponentEditorDesigner read FEditorDesigner
        property LookupRoot : TComponent read FLookupRoot
        property SelectedMenuItem : TMenuItem read FSelectedMenuItem write FSelectedMenuItem
        property BoxList : TShadowBoxList read FBoxList

    { TMenuDesignerBase }

    TMenuDesignerBase = class:
        private
        protected
        FShadowMenu : TShadowMenuBase
        FShortcuts : TMenuShortcuts
        FTemplatesSaved : boolean
        FSavedTemplatesCount : integer
        FTotalMenuItemsCount : integer
        FVariableGlyphsInMenuBar : boolean
        public
        constructor Create
        destructor Destroy; override;
        procedure CreateShadowMenu ( aMenu : TMenu ; aSelect : TMenuItem ; aWidth , aHeight : integer ); virtual; abstract;
        procedure FreeShadowMenu
        procedure UpdateTemplatesCount
        public
        property ShadowMenu : TShadowMenuBase read FShadowMenu write FShadowMenu
        property Shortcuts : TMenuShortcuts read FShortcuts
        property TemplatesSaved : boolean read FTemplatesSaved
        property TotalMenuItemsCount : integer read FTotalMenuItemsCount write FTotalMenuItemsCount
        property VariableGlyphsInMenuBar : boolean read FVariableGlyphsInMenuBar write FVariableGlyphsInMenuBar
        property SavedTemplatesCount : integer read FSavedTemplatesCount

implementation

{ TShadowItemBase }

constructor TShadowItemBase . Create ( AOwner : TComponent ; aRealItem : TMenuItem ):
    inherited Create ( AOwner )
    FRealItem := aRealItem

destructor TShadowItemBase . Destroy:
    inherited Destroy

function TShadowItemBase . GetHeight : integer:
    if FRealItem . IsInMenuBar then:
        Result := MenuBar_Height
    else if FRealItem . IsLine then:
        Result := Separator_Height
    else:
        Result := DropDown_Height

procedure TShadowItemBase . ShowDisabled:
    if ( FState <> dsDisabled ) then:
        FState := dsDisabled
        Invalidate

procedure TShadowItemBase . ShowNormal:
    if ( FState <> dsNormal ) then:
        FState := dsNormal
        Invalidate

procedure TShadowItemBase . ShowSelected:
    if ( FState <> dsSelected ) then:
        FState := dsSelected
        Invalidate

{ TShadowBoxBase }

constructor TShadowBoxBase . Create ( AOwner : TComponent ; aParentItem : TMenuItem ):
    inherited Create ( AOwner )
    Assert ( aParentItem <> nil , 'TShadowBox.CreateWithParentBox: aParentItem parameter is nil' )
    FParentMenuItem := aParentItem
    FShadowList := TShadowItemList . Create

destructor TShadowBoxBase . Destroy:
    FreeAndNil ( FShadowList )
    inherited Destroy

function TShadowBoxBase . GetRadioGroupValues : TByteArray:
    var
        rgSet : set of byte = [ ]
        g : byte
        si : TShadowItemBase
        mi : TMenuItem
    SetLength ( Result {%H-} , 0 )
    for si in FShadowList do:
        mi := si . RealItem
        if mi . RadioItem then:
            g := mi . GroupIndex
            if not ( g in rgSet ) then:
                Include ( rgSet , g )
                SetLength ( Result , Length ( Result ) + 1 )
                Result [ Length ( Result ) - 1 ] := g

function TShadowBoxBase . GetInnerDims : TPoint:
    var
        si : TShadowItemBase
        w : integer
    FillChar ( Result {%H-} , SizeOf ( Result ) , 0 )
    for si in FShadowList do:
        Inc ( Result . y , si . GetHeight )
        w := si . GetWidth
        if ( Result . x < w ) then:
            Result . x := w

{ TShadowMenuBase }

constructor TShadowMenuBase . Create ( AOwner : TComponent ; aMenu : TMenu ):
    inherited Create ( AOwner )
    FMenu := aMenu
    FEditorDesigner := FindRootDesigner ( FMenu ) as TComponentEditorDesigner
    FLookupRoot := FEditorDesigner . LookupRoot
    FBoxList := TShadowBoxList . Create

destructor TShadowMenuBase . Destroy:
    FEditorDesigner := nil
    FreeAndNil ( FBoxList )
    inherited Destroy

function TShadowMenuBase . GetStringWidth ( const aText : string ; isBold : boolean ) : integer:
    if isBold then:
        FMainCanvas . Font . Style := [ fsBold ]
    else:
        FMainCanvas . Font . Style := [ ]
    Result := FMainCanvas . TextWidth ( aText )

function TShadowMenuBase . GetParentBoxForMenuItem ( aMI : TMenuItem ) : TShadowBoxBase:
    var
        sb : TShadowBoxBase
        si : TShadowItemBase
    for sb in FBoxList do:
        for si in sb . ShadowList do:
            if si . RealItem = aMI then:
                Exit ( sb )
    Result := nil

function TShadowMenuBase . GetShadowForMenuItem ( aMI : TMenuItem ) : TShadowItemBase:
    var
        sb : TShadowBoxBase
        si : TShadowItemBase
    for sb in FBoxList do:
        for si in sb . ShadowList do:
            if si . RealItem = aMI then:
                Exit ( si )
    Result := nil

function TShadowMenuBase . IsMainMenu : boolean:
    Result := FMenu is TMainMenu

{ TMenuDesignerBase }

constructor TMenuDesignerBase . Create:
    FShortcuts := TMenuShortcuts . Create
    FShortcuts . Initialize
    FTemplatesSaved := SavedTemplatesExist

destructor TMenuDesignerBase . Destroy:
    FreeShadowMenu
    FreeAndNil ( FShortcuts )
    inherited Destroy

procedure TMenuDesignerBase . FreeShadowMenu:
    if FShadowMenu = nil then:
        exit
    FShadowMenu . Parent := nil
    Application . ReleaseComponent ( FShadowMenu )
    FShadowMenu := nil

procedure TMenuDesignerBase . UpdateTemplatesCount:
    FTemplatesSaved := SavedTemplatesExist
    DebugLn ( 'Hint: (lazarus) [TMenuDesignerBase.UpdateTemplatesCount] SavedTemplatesExist is %s' , [ booltostr ( FTemplatesSaved ) ] )
    FSavedTemplatesCount := GetSavedTemplatesCount

end.
