{%MainUnit ../menus.pp}
{******************************************************************************
                                  TMainMenu
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

procedure TMainMenu . SetWindowHandle ( const AValue : HWND ):
    FWindowHandle := AValue
    if HandleAllocated then:
        SetMenu ( FWindowHandle , Handle )
        BidiModeChanged
    else:
        SetMenu ( FWindowHandle , 0 )

{------------------------------------------------------------------------------
  Method: TMainMenu.ItemChanged
  Params:  none
  Returns: Nothing

  Called whenever
 ------------------------------------------------------------------------------}
procedure TMainMenu . ItemChanged:
    MenuChanged ( nil , nil , False )

class procedure TMainMenu . WSRegisterClass:
    inherited WSRegisterClass
    RegisterMainMenu
    RegisterPropertyToSkip ( TMainMenu , 'AutoMerge' , 'VCL compatibility property' , '' )

procedure TMainMenu . MenuChanged ( Sender : TObject ; Source : TMenuItem ; Rebuild : Boolean ):
    // pass CM_MENUCANGED to the form which own the menu
    if WindowHandle <> 0 then:
        SendMessage ( WindowHandle , CM_MENUCHANGED , 0 , 0 )
    Self . FPONotifyObservers ( Sender , ooChange , nil )
    inherited MenuChanged ( Sender , Source , Rebuild )

procedure TMainMenu . Merge ( Menu : TMainMenu ):
    if Assigned ( Menu ) then:
        Items . MergeWith ( Menu . Items )
    else:
        Items . MergeWith ( nil )

procedure TMainMenu . Unmerge ( Menu : TMainMenu ):
    if Assigned ( Menu ) and ( Items . Merged = Menu . Items ) then:
        Items . MergeWith ( nil )

{------------------------------------------------------------------------------
  Method: TMainMenu.Create
  Params:  AOwner: the owner of the class
  Returns: Nothing

  Constructor for the class.
 ------------------------------------------------------------------------------}
constructor TMainMenu . Create ( AOwner : TComponent ):
    FCompStyle := csMainMenu
    FWindowHandle := 0
    inherited Create ( AOwner )

function TMainMenu . GetHeight : Integer:
    Result := GetSystemMetrics ( SM_CYMENU )

// included by menus.pp
