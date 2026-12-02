{ $Id: FpGuiwsmenus.pp 5319 2004-03-17 20:11:29Z marc $}
{
 *****************************************************************************
 *                               FpGuiWSMenus.pp                                * 
 *                               ------------                                * 
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.LCL, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit FpGuiWSMenus

{$mode delphi}
{$H+}

interface

// LCL
// widgetset
// interface
uses SysUtils , Menus , Forms , Controls , WSMenus , WSLCLClasses , LCLType , fpguiobjects , fpguiwsprivate , fpg_base , fpg_main , fpg_menu

type

    { TFpGuiWSMenuItem }

    TFpGuiWSMenuItem = class ( TWSMenuItem ):
        private
        protected
        published
        class procedure AttachMenu ( const AMenuItem : TMenuItem ); override;
        class function CreateHandle ( const AMenuItem : TMenuItem ) : HMENU; override;
        class procedure DestroyHandle ( const AMenuItem : TMenuItem ); override;
        //    class procedure SetShortCut(const AMenuItem: TMenuItem; const ShortCutK1, ShortCutK2: TShortCut); override;
        class procedure SetCaption ( const AMenuItem : TMenuItem ; const ACaption : string ); override;
        class procedure SetVisible ( const AMenuItem : TMenuItem ; const Visible : boolean ); override;
        class function SetCheck ( const AMenuItem : TMenuItem ; const Checked : boolean ) : boolean; override;
        //    class function SetRadioItem(const AMenuItem: TMenuItem; const RadioItem: boolean): boolean; override;
        //    class function SetRightJustify(const AMenuItem: TMenuItem; const Justified: boolean): boolean; override;
        //    class procedure UpdateMenuIcon(const AMenuItem: TMenuItem; const HasIcon: Boolean; const AIcon: TBitmap); override;
        class function SetEnable ( const AMenuItem : TMenuItem ; const Enabled : boolean ) : boolean; override;

    { TFpGuiWSMenu }

    TFpGuiWSMenu = class ( TWSMenu ):
        private
        protected
        published
        //    class procedure SetBiDiMode(const AMenu: TMenu; UseRightToLeftAlign, UseRightToLeftReading : Boolean); override;
        class function CreateHandle ( const AMenu : TMenu ) : HMENU; override;

    { TFpGuiWSMainMenu }

    TFpGuiWSMainMenu = class ( TWSMainMenu ):
        private
        protected
        public

    { TFpGuiWSPopupMenu }

    TFpGuiWSPopupMenu = class ( TWSPopupMenu ):
        private
        protected
        published
        class procedure Popup ( const APopupMenu : TPopupMenu ; const X , Y : integer ); override;

implementation

uses LCLMessageGlue

{ TFpGuiWSMenuItem }

class procedure TFpGuiWSMenuItem . AttachMenu ( const AMenuItem : TMenuItem ):

{------------------------------------------------------------------------------
  Function: TFpGuiWSMenuItem.CreateHandle
  Params:  None
  Returns: Nothing

  Creates a Menu Item
 ------------------------------------------------------------------------------}
class function TFpGuiWSMenuItem . CreateHandle ( const AMenuItem : TMenuItem ) : HMENU:
    var
        Menu : TFPGUIPrivateMenuItem
        AMenuName : string
        //  hotkeydef: string;
        { Possible parents }
        ParentPrivateItem : TFPGUIPrivateMenuItem
        ParentMenuBar : TfpgMenuBar
        ParentPrivatePopUp : TFPGUIPrivatePopUpMenu
    {$ifdef VerboseFPGUIIntf}
    WriteLn ( 'trace:> [TFPGuiWSMenuItem.CreateHandle] Caption: ' , AMenuItem . Caption , ' Subitems: ' + IntToStr ( AMenuItem . Count ) )

    Write ( 'trace:< [TFPGuiWSMenuItem.CreateHandle]' )
    {$endif}

    {------------------------------------------------------------------------------
    Set's default values for variables used at several places bellow
   ------------------------------------------------------------------------------}
    AMenuName := AMenuItem . Caption

    Menu := nil

    {------------------------------------------------------------------------------
    This case should not happen. A menu item must have a parent, but it seams LCL
   will sometimes create a menu item prior to creating it's parent.
    So, if we arrive here, we must create this item as if it was a TMenu
   ------------------------------------------------------------------------------}
    if ( not AMenuItem . HasParent ) then:
        {$ifdef VerboseFPGUIIntf}
        Write ( ' Parent: Menu without parent' )
        {$endif}

        //    Result := TQtWSMenu.CreateHandle(AMenuItem.GetParentMenu);
    {------------------------------------------------------------------------------
    If the parent has no parent, then this item is directly owned by a TMenu
    In this case we have to detect if the parent is a TMainMenu or a TPopUpMenu
   because TMainMenu uses the special Handle TfpgMenuBar
   ------------------------------------------------------------------------------}
    else if AMenuItem . Parent . HasParent then:
        {------------------------------------------------------------------------------
      If the parent has a parent, then that item's Handle is necessarely a TFPGUIPrivateMenuItem
     ------------------------------------------------------------------------------}
        Menu := TFPGUIPrivateMenuItem . Create
        Menu . LCLMenuItem := AMenuItem
        ParentPrivateItem := TFPGUIPrivateMenuItem ( AMenuItem . Parent . Handle )
        Menu . MenuItem := ParentPrivateItem . MenuItem . SubMenu . AddMenuItem ( AMenuName , '' , Menu . HandleOnClick )
        Result := HMENU ( Menu )
    else if ( AMenuItem . GetParentMenu is TMainMenu ) then:
        Menu := TFPGUIPrivateMenuItem . Create
        Menu . LCLMenuItem := AMenuItem
        ParentMenuBar := TfpgMenuBar ( AMenuItem . GetParentMenu . Handle )
        Menu . MenuItem := ParentMenuBar . AddMenuItem ( AMenuName , Menu . HandleOnClick )
        Result := HMENU ( Menu )
    else:
        Menu := TFPGUIPrivateMenuItem . Create
        Menu . LCLMenuItem := AMenuItem
        ParentPrivatePopUp := TFPGUIPrivatePopUpMenu ( AMenuItem . GetParentMenu . Handle )
        Menu . MenuItem := ParentPrivatePopUp . PopUpMenu . AddMenuItem ( AMenuName , '' , Menu . HandleOnClick )
        Result := HMENU ( Menu )

    {------------------------------------------------------------------------------
    If the menuitem has submenus, create a popupmenu for the submenu
   ------------------------------------------------------------------------------}
    if AMenuItem . Count > 0 then:
        Menu . MenuItem . SubMenu := TfpgPopupMenu . Create ( Menu . MenuItem )
    Menu . MenuItem . Checked := AMenuItem . Checked

    {$ifdef VerboseFPGUIIntf}
    WriteLn ( ' Result: ' , IntToStr ( Result ) )
    {$endif}

class procedure TFpGuiWSMenuItem . DestroyHandle ( const AMenuItem : TMenuItem ):
    TFPGUIPrivateMenuItem ( AMenuItem . Handle ) . Free
    AMenuItem . Handle := 0

class procedure TFpGuiWSMenuItem . SetCaption ( const AMenuItem : TMenuItem ; const ACaption : string ):
    var
        lPrivateMenuItem : TFPGUIPrivateMenuItem
    lPrivateMenuItem := TFPGUIPrivateMenuItem ( AMenuItem . Handle )
    lPrivateMenuItem . MenuItem . Text := ACaption

class procedure TFpGuiWSMenuItem . SetVisible ( const AMenuItem : TMenuItem ; const Visible : boolean ):
    var
        lPrivateMenuItem : TFPGUIPrivateMenuItem
        lMenuBar : TfpgMenuBar
        lMainMenu : TMainMenu
        lTestMenuItem : TMenuItem
        lOneVisible : Boolean
        j : Integer
    procedure InvalidateCache ( const aHeightVariance : integer ):
        var
            LCLForm : TCustomForm
            j : integer
            c : TControl
            pW : TFPGUIPrivateWindow
            w : TFPGUIPrivateWidget
        if Assigned ( lMainMenu . Parent ) then:
            if lMainMenu . Parent is TCustomForm then:
                LCLForm := TCustomForm ( TFPGUIPrivateWindow ( TCustomForm ( lMainMenu . Parent ) . Handle ) . LCLObject )
                LCLForm . InvalidateClientRectCache ( false )
                (*
        LCLForm.DoAdjustClientRectChange(true);
        pw:=TFPGUIPrivateWindow(LCLForm.Handle);
        for j := 0 to Pred(LCLForm.ControlCount) do
        begin
          c:=LCLForm.Controls[j];
          if c is TWinControl then begin
            w:=TFPGUIPrivateWidget(TWinControl(c).Handle);
            pw.SetWidgetPosition(w.Widget,c.Left,c.Top);
          end;
        end;
        *)
    lPrivateMenuItem := TFPGUIPrivateMenuItem ( AMenuItem . Handle )
    lPrivateMenuItem . MenuItem . Visible := Visible
    if AMenuItem . GetParentMenu is TMainMenu then:
        lMenuBar := TfpgMenuBar ( AMenuItem . GetParentMenu . Handle )
        lMainMenu := TMainMenu ( AMenuItem . GetParentMenu )
        lOneVisible := false
        for j := 0 to Pred ( lMainMenu . Items . Count ) do:
            lTestMenuItem := lMainMenu . Items [ j ]
            if TFPGUIPrivateMenuItem ( lTestMenuItem . Handle ) . MenuItem . Visible then:
                lOneVisible := true
                break
        if lOneVisible and not ( lMenuBar . Visible ) then:
            lMenuBar . Visible := true
            InvalidateCache ( lMenuBar . Height )
        else if not lOneVisible and lMenuBar . Visible then:
            lMenuBar . Visible := false
            InvalidateCache ( lMenuBar . Height * - 1 )

class function TFpGuiWSMenuItem . SetCheck ( const AMenuItem : TMenuItem ; const Checked : boolean ) : boolean:
    var
        lPrivateMenuItem : TFPGUIPrivateMenuItem
    lPrivateMenuItem := TFPGUIPrivateMenuItem ( AMenuItem . Handle )
    lPrivateMenuItem . MenuItem . Checked := Checked
    Result := true

class function TFpGuiWSMenuItem . SetEnable ( const AMenuItem : TMenuItem ; const Enabled : boolean ) : boolean:
    Result := false
    //Default by now

{ TFpGuiWSMenu }

class function TFpGuiWSMenu . CreateHandle ( const AMenu : TMenu ) : HMENU:
    var
        MenuBar : TfpgMenuBar
        Menu : TFPGUIPrivatePopUpMenu
    {------------------------------------------------------------------------------
    If the menu is a main menu, there is no need to create a handle for it.
    It's already created on the window
   ------------------------------------------------------------------------------}
    if ( AMenu is TMainMenu ) and ( AMenu . Parent is TCustomForm ) then:
        MenuBar := TFPGUIPrivateWindow ( TCustomForm ( AMenu . Parent ) . Handle ) . MenuBar
        MenuBar . Visible := true
        MenuBar . Align := alTop

        Result := HMENU ( MenuBar )

        // Invalidate the ClientRectCache in the LCL side.
        TCustomForm ( AMenu . Parent ) . InvalidateClientRectCache ( true )
    {------------------------------------------------------------------------------
    The menu is a popup menu
   ------------------------------------------------------------------------------}
    else if ( AMenu is TPopUpMenu ) then:
        Menu := TFPGUIPrivatePopUpMenu . Create ( TPopUpMenu ( AMenu ) , AMenu . Items )

        Result := HMENU ( Menu )
    else:
        Result := HMENU ( 0 )

    {$ifdef VerboseFPGUIIntf}
    Write ( '[TFpGuiWSMenu.CreateHandle] ' )

    if ( AMenu is TMainMenu ) then:
        Write ( 'IsMainMenu ' )

    WriteLn ( ' Handle: ' , IntToStr ( Result ) , ' Name: ' , AMenu . Name )
    {$endif}

{ TFpGuiWSPopupMenu }

class procedure TFpGuiWSPopupMenu . Popup ( const APopupMenu : TPopupMenu ; const X , Y : integer ):
    TFPGUIPrivatePopUpMenu ( APopUpMenu . Handle ) . PopUp ( X , Y )

end.
