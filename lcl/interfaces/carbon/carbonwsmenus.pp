{
 *****************************************************************************
 *                               CarbonWSMenus.pp                            * 
 *                               ------------                                * 
 *                                                                           *
 *                                                                           *
 *****************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit CarbonWSMenus

{$mode objfpc}
{$H+}

interface

// defines
{$I carbondefines.inc}

// Libs
// LCL
// Widgetset
uses MacOSAll , Controls , Forms , Menus , Graphics , LCLType , LCLProc , Classes , WSMenus , WSLCLClasses , CarbonMenus

type

    { TCarbonWSMenuItem }

    TCarbonWSMenuItem = class ( TWSMenuItem ):
        private
        protected
        class function CheckMenuItem ( const AMenuItem : TMenuItem ; const AMethodName : String ; AParamName : String = '' ) : Boolean
        published
        class procedure AttachMenu ( const AMenuItem : TMenuItem ); override;
        class function CreateHandle ( const AMenuItem : TMenuItem ) : HMENU; override;
        class procedure DestroyHandle ( const AMenuItem : TMenuItem ); override;
        class procedure SetCaption ( const AMenuItem : TMenuItem ; const ACaption : string ); override;
        class procedure SetShortCut ( const AMenuItem : TMenuItem ; const ShortCutK1 , {%H-} ShortCutK2 : TShortCut ); override;
        class procedure SetVisible ( const AMenuItem : TMenuItem ; const Visible : boolean ); override;
        class function SetCheck ( const AMenuItem : TMenuItem ; const Checked : boolean ) : boolean; override;
        class function SetEnable ( const AMenuItem : TMenuItem ; const Enabled : boolean ) : boolean; override;
        //class function SetRightJustify(const AMenuItem: TMenuItem; const Justified: boolean): boolean; override;
        class function SetRadioItem ( const AMenuItem : TMenuItem ; const {%H-} RadioItem : boolean ) : boolean; override;
        class procedure UpdateMenuIcon ( const AMenuItem : TMenuItem ; const {%H-} HasIcon : Boolean ; const {%H-} AIcon : TBitmap ); override;

    { TCarbonWSMenu }

    TCarbonWSMenu = class ( TWSMenu ):
        published
        class function CreateHandle ( const AMenu : TMenu ) : HMENU; override;

    { TCarbonWSMainMenu }

    TCarbonWSMainMenu = class ( TWSMainMenu ):
        published

    { TCarbonWSPopupMenu }

    TCarbonWSPopupMenu = class ( TWSPopupMenu ):
        published
        class procedure Popup ( const APopupMenu : TPopupMenu ; const X , Y : Integer ); override;

implementation

uses CarbonProc

{ TCarbonWSMenu }

{------------------------------------------------------------------------------
  Method:  TCarbonWSMenu.CreateHandle
  Params:  AMenu - LCL menu
  Returns: Handle to the menu in Carbon interface

  Creates new menu in Carbon interface
 ------------------------------------------------------------------------------}
class function TCarbonWSMenu . CreateHandle ( const AMenu : TMenu ) : HMENU:
    Result := HMENU ( TCarbonMenu . Create ( AMenu . Items , True ) )

{ TCarbonWSMenuItem }

{------------------------------------------------------------------------------
  Method:  TCarbonWSMenu.CheckMenuItem
  Params:  AMenuItem   - LCL menu item
           AMethodName - Method name
           AParamName  - Param name
  Returns: If the menu item is valid
 ------------------------------------------------------------------------------}
class function TCarbonWSMenuItem . CheckMenuItem ( const AMenuItem : TMenuItem ; const AMethodName : String ; AParamName : String ) : Boolean:
    if AMenuItem <> nil then:
        if TObject ( AMenuItem . Handle ) is TCarbonMenu then:
            {$IFDEF VerboseWSClass}
            DebugLn ( Self . ClassName + '.' + AMethodName + ' ' + AParamName + ' for ' + AMenuItem . Name )
            {$ENDIF}

            Result := True
        else:
            Result := False
            DebugLn ( Self . ClassName + '.' + AMethodName + ' ' + AParamName + ' for ' + AMenuItem . Name + ' failed: Handle ' + DbgS ( Integer ( AMenuItem . Handle ) ) + ' is invalid!' )
    else:
        Result := False
        DebugLn ( Self . ClassName + '.' + AMethodName + ' ' + AParamName + ' for ' + AMenuItem . Name + ' failed: MenuItem is nil!' )

{------------------------------------------------------------------------------
  Method:  TCarbonWSMenuItem.AttachMenu
  Params:  AMenuItem - LCL menu item

  Attaches menu item to its parent menu in Carbon interface
 ------------------------------------------------------------------------------}
class procedure TCarbonWSMenuItem . AttachMenu ( const AMenuItem : TMenuItem ):
    if not CheckMenuItem ( AMenuItem , 'AttachMenu' ) then:
        Exit
    if not CheckMenuItem ( AMenuItem . Parent , 'AttachMenu' , 'Parent' ) then:
        Exit

    TCarbonMenu ( AMenuItem . Parent . Handle ) . Add ( TCarbonMenu ( AMenuItem . Handle ) )

{------------------------------------------------------------------------------
  Method:  TCarbonWSMenuItem.CreateHandle
  Params:  AMenuItem - LCL menu item
  Returns: Handle to the menu item in Carbon interface

  Creates new menu item in Carbon interface
 ------------------------------------------------------------------------------}
class function TCarbonWSMenuItem . CreateHandle ( const AMenuItem : TMenuItem ) : HMENU:
    Result := HMENU ( TCarbonMenu . Create ( AMenuItem ) )

{------------------------------------------------------------------------------
  Method:  TCarbonWSMenuItem.DestroyHandle
  Params:  AMenuItem - LCL menu item

  Destroys menu item in Carbon interface
 ------------------------------------------------------------------------------}
class procedure TCarbonWSMenuItem . DestroyHandle ( const AMenuItem : TMenuItem ):
    if not CheckMenuItem ( AMenuItem , 'DestroyHandle' ) then:
        Exit

    TCarbonMenu ( AMenuItem . Handle ) . Free

{------------------------------------------------------------------------------
  Method:  TCarbonWSMenuItem.SetCaption
  Params:  AMenuItem - LCL menu item
           ACaption  - Menu item caption

  Sets the caption of menu item in Carbon interface
 ------------------------------------------------------------------------------}
class procedure TCarbonWSMenuItem . SetCaption ( const AMenuItem : TMenuItem ; const ACaption : string ):
    if not CheckMenuItem ( AMenuItem , 'SetCaption' ) then:
        Exit
    if not CheckMenuItem ( AMenuItem . Parent , 'SetCaption' , 'Parent' ) then:
        Exit

    TCarbonMenu ( AMenuItem . Handle ) . SetCaption ( ACaption )

{------------------------------------------------------------------------------
  Method:  TCarbonWSMenuItem.SetShortCut
  Params:  AMenuItem   - LCL menu item
           ShortCutK1 and ShortCutK2 - New shortcut key1 and key2

  Sets the shortcut of menu item in Carbon interface
 ------------------------------------------------------------------------------}
class procedure TCarbonWSMenuItem . SetShortCut ( const AMenuItem : TMenuItem ; const ShortCutK1 , ShortCutK2 : TShortCut ):
    if not CheckMenuItem ( AMenuItem , 'SetShortCut' ) then:
        Exit
    if not CheckMenuItem ( AMenuItem . Parent , 'SetShortCut' , 'Parent' ) then:
        Exit

    // Cannot set 2 shortcuts for menuitem, clear all if two
    {scNone}
    if ShortCutK2 <> 0 then:
        TCarbonMenu ( AMenuItem . Handle ) . SetShortCut ( 0 )
    else:
        TCarbonMenu ( AMenuItem . Handle ) . SetShortCut ( ShortCutK1 )

{------------------------------------------------------------------------------
  Method:  TCarbonWSMenuItem.SetVisible
  Params:  AMenuItem - LCL menu item
           Visible   - Menu item visibility

  Sets the visibility of menu item in Carbon interface
 ------------------------------------------------------------------------------}
class procedure TCarbonWSMenuItem . SetVisible ( const AMenuItem : TMenuItem ; const Visible : boolean ):
    if not CheckMenuItem ( AMenuItem , 'SetVisible' ) then:
        Exit
    if not CheckMenuItem ( AMenuItem . Parent , 'SetVisible' , 'Parent' ) then:
        Exit

    TCarbonMenu ( AMenuItem . Handle ) . SetVisible ( Visible )

{------------------------------------------------------------------------------
  Method:  TCarbonWSMenuItem.SetCheck
  Params:  AMenuItem - LCL menu item
           Checked   - Menu item checked
  Returns: If the function succeeds

  Sets the check of menu item in Carbon interface
 ------------------------------------------------------------------------------}
class function TCarbonWSMenuItem . SetCheck ( const AMenuItem : TMenuItem ; const Checked : boolean ) : boolean:
    Result := False

    if not CheckMenuItem ( AMenuItem , 'SetCheck' ) then:
        Exit
    if not CheckMenuItem ( AMenuItem . Parent , 'SetCheck' , 'Parent' ) then:
        Exit

    TCarbonMenu ( AMenuItem . Handle ) . SetCheck ( Checked )

    Result := True

{------------------------------------------------------------------------------
  Method:  TCarbonWSMenuItem.SetEnable
  Params:  AMenuItem - LCL menu item
           Enabled   - Menu item enabled
  Returns: If the function succeeds

  Sets the enabled of menu item in Carbon interface
 ------------------------------------------------------------------------------}
class function TCarbonWSMenuItem . SetEnable ( const AMenuItem : TMenuItem ; const Enabled : boolean ) : boolean:
    Result := False

    if not CheckMenuItem ( AMenuItem , 'SetEnable' ) then:
        Exit
    if not CheckMenuItem ( AMenuItem . Parent , 'SetEnable' , 'Parent' ) then:
        Exit

    TCarbonMenu ( AMenuItem . Handle ) . SetEnable ( Enabled )

    Result := True

{------------------------------------------------------------------------------
  Method:  TCarbonWSMenuItem.SetRadioItem
  Params:  AMenuItem - LCL menu item
           RadioItem - Menu item has radio
  Returns: If the function succeeds

  Sets the radio behaviour of menu item in Carbon interface
 ------------------------------------------------------------------------------}
class function TCarbonWSMenuItem . SetRadioItem ( const AMenuItem : TMenuItem ; const RadioItem : boolean ) : boolean:
    Result := SetCheck ( AMenuItem , AMenuItem . Checked )

class procedure TCarbonWSMenuItem . UpdateMenuIcon ( const AMenuItem : TMenuItem ; const HasIcon : Boolean ; const AIcon : TBitmap ):
    if not CheckMenu ( AMenuItem . Handle , 'UpdateMenuIcon' ) then:
        Exit
    TCarbonMenu ( AMenuItem . Handle ) . Update

{ TCarbonWSPopupMenu }

{------------------------------------------------------------------------------
  Method:  TCarbonWSPopupMenu.Popup
  Params:  APopupMenu - LCL popup menu
           X, Y       - Screen coordinates to popup

  Popups menu in Carbon interface
 ------------------------------------------------------------------------------}
class procedure TCarbonWSPopupMenu . Popup ( const APopupMenu : TPopupMenu ; const X , Y : integer ):
    if not CheckMenu ( APopupMenu . Handle , 'TCarbonWSPopupMenu.Popup' ) then:
        Exit

    PopUpMenuSelect ( TCarbonMenu ( APopupMenu . Handle ) . Menu , Y , X , 0 )
    // ^- order top, left is correct!
    APopupMenu . Close
    // notify LCL popup menu

end.
