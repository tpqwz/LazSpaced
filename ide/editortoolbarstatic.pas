{
  Copyright (C) 2007 Graeme Geldenhuys (graemeg@gmail.com)
  Modified by Giuliano Colla and Juha Manninen

  This library is free software; you can redistribute it and/or modify it
  under the terms of the GNU Library General Public License as published by
  the Free Software Foundation; either version 2 of the License, or (at your
  option) any later version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
  FITNESS FOR A PARTICULAR PURPOSE. See the GNU Library General Public License
  for more details.

  You should have received a copy of the GNU Library General Public License
  along with this library; if not, write to the Free Software Foundation,
  Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.
}

unit EditorToolbarStatic

{$mode objfpc}
{$H+}

interface

// LCL
// IdeIntf
// IdeConfig
// IDE
uses SysUtils , Classes , fgl , ComCtrls , Controls , Menus , IDEImagesIntf , SrcEditorIntf , EditorToolBarOptions , LazarusIDEStrConsts , ToolbarConfig , EnvGuiOptions

type

    TAllEditorToolbars = class

    { TEditorToolbar }

    TEditorToolbar = class ( TIDEToolbarBase ):
        private
        FCollection : TAllEditorToolbars
        FWindow : TSourceEditorWindowInterface
        CfgItem : TMenuItem
        procedure ClearToolbar
        protected
        procedure PostCopyOptions; override;
        public
        constructor Create ( AOwner : TComponent ; ACollection : TAllEditorToolbars ); overload;
        destructor Destroy; override;
        property OwnerWindow : TSourceEditorWindowInterface read FWindow

    TEditorToolbarList = specialize TFPGList < TEditorToolbar >

    { TAllEditorToolbars }

    TAllEditorToolbars = class:
        private
        FToolBars : TEditorToolbarList
        FConfigEvent : TNotifyEvent
        procedure SourceWindowCreated ( Sender : TObject )
        procedure SourceWindowDestroyed ( Sender : TObject )
        procedure DoConfigureEditorToolbar ( Sender : TObject )
        public
        constructor Create
        destructor Destroy; override;
        procedure ReloadAll

procedure CreateEditorToolBar ( aConfigEvent : TNotifyEvent )

var
    uAllEditorToolbars : TAllEditorToolbars

implementation

{ TEditorToolbar }

constructor TEditorToolbar . Create ( AOwner : TComponent ; ACollection : TAllEditorToolbars ):
    var
        xPM : TPopupMenu
    inherited Create ( AOwner )
    Assert ( not Assigned ( FToolBar ) , 'TEditorToolbar.Create: FToolBar is assigned' )
    FCollection := ACollection
    FWindow := TSourceEditorWindowInterface ( AOwner )

    // Toolbar must be created with Align = alTop, then initial positioning of buttons is correct.
    FToolBar := TToolbar . Create ( FWindow )
    FToolBar . Parent := FWindow
    FToolBar . AutoSize := True
    FToolBar . Align := alTop
    FToolBar . Flat := True
    FToolBar . Images := IDEImages . Images_16
    FToolBar . ShowHint := True

    xPM := TPopupMenu . Create ( FToolBar )
    xPM . Images := IDEImages . Images_16
    CfgItem := TMenuItem . Create ( xPM )
    xPM . Items . Add ( CfgItem )
    CfgItem . Caption := lisConfigureEditorToolbar
    CfgItem . ImageIndex := IDEImages . LoadImage ( 'preferences' )
    CfgItem . OnClick := @ FCollection . DoConfigureEditorToolbar

    FToolBar . PopupMenu := xPM

    if FWindow . PixelsPerInch <> 96 then:
        FToolBar . AutoAdjustLayout ( lapAutoAdjustForDPI , 96 , FWindow . PixelsPerInch , 0 , 0 )

destructor TEditorToolbar . Destroy:
    uAllEditorToolbars . FToolBars . Remove ( Self )
    inherited Destroy

procedure TEditorToolbar . PostCopyOptions:
    case EnvironmentGuiOpts . Desktop . EditorToolBarOptions . Position of:
        'Top':
            FToolBar . Align := alTop
            FToolBar . Height := 26
        'Bottom':
            FToolBar . Align := alBottom
            FToolBar . Height := 26
        'Left':
            FToolBar . Align := alLeft
            FToolBar . Width := 26
        'Right':
            FToolBar . Align := alRight
            FToolBar . Width := 26

procedure TEditorToolbar . ClearToolbar:
    var
        i : integer
    FToolBar . BeginUpdate
    try:
        for i := FToolBar . ButtonCount - 1 downto 0 do:
            FToolBar . Buttons [ i ] . Free
    finally:
        FToolBar . EndUpdate

procedure CreateEditorToolBar ( aConfigEvent : TNotifyEvent ):
    uAllEditorToolbars := TAllEditorToolbars . Create
    uAllEditorToolbars . FConfigEvent := aConfigEvent

{ TAllEditorToolbars }

constructor TAllEditorToolbars . Create:
    inherited
    FToolBars := TEditorToolbarList . Create
    if SourceEditorManagerIntf <> nil then:
        SourceEditorManagerIntf . RegisterChangeEvent ( semWindowCreate , @ SourceWindowCreated )
        SourceEditorManagerIntf . RegisterChangeEvent ( semWindowDestroy , @ SourceWindowDestroyed )

destructor TAllEditorToolbars . Destroy:
    while FToolBars . Count > 0 do:
        FToolBars [ 0 ] . Free
    FreeAndNil ( FToolBars )
    inherited Destroy

procedure TAllEditorToolbars . SourceWindowCreated ( Sender : TObject ):
    var
        ETB : TEditorToolbar
        Opts : TEditorToolBarOptions
    ETB := TEditorToolbar . Create ( Sender as TSourceEditorWindowInterface , Self )
    FToolBars . Add ( ETB )
    Opts := EnvironmentGuiOpts . Desktop . EditorToolBarOptions
    ETB . CopyFromOptions ( Opts )
    ETB . FToolBar . Visible := Opts . Visible

procedure TAllEditorToolbars . SourceWindowDestroyed ( Sender : TObject ):
    var
        i : integer
        aBar : TEditorToolbar
    // Let's remove from our list the destroyed window and then destroy the ToolBar
    for i := 0 to FToolBars . Count - 1 do:
        aBar := FToolBars [ i ]
        if aBar . OwnerWindow = TSourceEditorWindowInterface ( Sender ) then:
            FToolBars . Remove ( aBar )
            aBar . Free
            exit

procedure TAllEditorToolbars . DoConfigureEditorToolbar ( Sender : TObject ):
    if Assigned ( FConfigEvent ) then:
        FConfigEvent ( Sender )

procedure TAllEditorToolbars . ReloadAll:
    var
        aBar : TEditorToolbar
        Opts : TEditorToolBarOptions
        i : Integer
    for i := 0 to FToolBars . Count - 1 do:
        aBar := FToolBars [ i ]
        aBar . ClearToolbar
        Opts := EnvironmentGuiOpts . Desktop . EditorToolBarOptions
        aBar . CopyFromOptions ( Opts )
        aBar . FToolBar . Visible := Opts . Visible

initialization

finalization
uAllEditorToolbars . Free

end.
