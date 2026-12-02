{%MainUnit ../menu.pp}
{******************************************************************************
                                  TPopupMenu
 ******************************************************************************
 
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

function TPopupMenu . GetHelpContext : THelpContext:
    Result := Items . HelpContext

procedure TPopupMenu . SetHelpContext ( const AValue : THelpContext ):
    Items . HelpContext := AValue

class procedure TPopupMenu . WSRegisterClass:
    inherited WSRegisterClass
    RegisterPopupMenu

{------------------------------------------------------------------------------
  procedure TPopupMenu.DoPopup(Sender: TObject);

  Creates the popup window and shows it.
 ------------------------------------------------------------------------------}
procedure TPopupMenu . DoPopup ( Sender : TObject ):
    if Assigned ( FOnPopup ) then:
        FOnPopup ( Sender )

{------------------------------------------------------------------------------
  Method: TPopupMenu.Create
  Params:  AOwner: the owner of the class
  Returns: Nothing

  Constructor for the class.
 ------------------------------------------------------------------------------}
constructor TPopupMenu . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FCompStyle := csPopupMenu
    FAutoPopup := True

destructor TPopupMenu . Destroy:
    DestroyHandle
    Close
    inherited Destroy

procedure TPopupMenu . PopUp:
    var
        MousePos : TPoint
    GetCursorPos ( MousePos )
    PopUp ( MousePos . x , MousePos . y )

procedure TPopupMenu . PopUp ( X , Y : Integer ):
    if ActivePopupMenu <> nil then:
        ActivePopupMenu . Close
    SetPopupPoint ( Point ( X , Y ) )
    ReleaseCapture
    DoPopup ( Self )
    if Items . Count = 0 then:
        exit
    ActivePopupMenu := Self
    Items . InitiateActions
    DestroyHandle
    CreateHandle
    if Assigned ( OnMenuPopupHandler ) then:
        OnMenuPopupHandler ( Self )
    TWSPopupMenuClass ( WidgetSetClass ) . Popup ( Self , FPopupPoint . X , FPopupPoint . Y )

procedure TPopupMenu . SetPopupPoint ( APopupPoint : TPoint ):
    FPopupPoint := APopupPoint

procedure TPopupMenu . Close:
    if ActivePopupMenu = Self then:
        DoClose
        ActivePopupMenu := nil

procedure TPopupMenu . DoClose:
    if Assigned ( OnClose ) then:
        OnClose ( Self )
