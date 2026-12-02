{%MainUnit ../extctrls.pp}

{******************************************************************************
                                TCustomTrayIcon
 ******************************************************************************
                          Felipe Monteiro de Carvalho
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
{

  Delphi compatibility:

  - TCustomTrayIcon is partially compatible with Delphi implementation
}

{*******************************************************************
*  TCustomTrayIcon.Create ()
*
*  DESCRIPTION:    Creates an object from the TCustomTrayIcon class
*
*  PARAMETERS:     TheOwner  - The owner of the component (this may be nil)
*
*  RETURNS:        A pointer to the newly created object
*
*******************************************************************}
constructor TCustomTrayIcon . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FDelayedShowing := False

    { Default property values }
    FBalloonTimeout := 3000
    FShowIcon := True
    FBalloonFlags := bfNone
    FVisible := False

    FIcon := TIcon . Create
    FIcon . OnChange := @ IconChanged

    // Animation objects
    FIcons := TImageList . Create ( Self )
    FAnimateTimer := TTimer . Create ( Self )
    FAnimateTimer . Enabled := False
    FAnimateTimer . OnTimer := @ HandleOnAnimateTimer

    FNotifier := TPopupNotifier . Create ( Self )
    FNotifier . OnClose := @ HandleNotifierClose

    FTimer := TTimer . Create ( Self )
    FTimer . Enabled := False
    FTimer . OnTimer := @ HandleNotifierTimeout

{*******************************************************************
*  TCustomTrayIcon.Destroy ()
*
*  DESCRIPTION:    Destroys an object derived from the TCustomTrayIcon class
*
*  PARAMETERS:     None
*
*  RETURNS:        Nothing
*
*******************************************************************}
destructor TCustomTrayIcon . Destroy:
    { Avoids an unremoved icon on the tray }
    Hide

    FTimer . Free
    FNotifier . Free
    FIcon . Free

    inherited Destroy

{*******************************************************************
*  TCustomTrayIcon.Hide ()
*
*  DESCRIPTION:    Hides the Icon
*
*  PARAMETERS:     None
*
*  RETURNS:        If successfull
*
*******************************************************************}
function TCustomTrayIcon . Hide : Boolean:
    if not FVisible then:
        Exit ( True )

    FVisible := False

    if not ( csDesigning in ComponentState ) then:
        Result := not ( csLoading in ComponentState )
        if Result then:
            Result := TWSCustomTrayIconClass ( WidgetSetClass ) . Hide ( Self )
        FVisible := not Result
        FAnimateTimer . Enabled := False
    else:
        Result := false

{*******************************************************************
*  TCustomTrayIcon.InternalShow()
*
*  DESCRIPTION:    Called when component is loaded, if Show() is called during
*                  loading.
*
*  PARAMETERS:     None
*
*  RETURNS:        If successfull
*
*******************************************************************}
function TCustomTrayIcon . InternalShow : Boolean:
    FDelayedShowing := csLoading in ComponentState
    if FDelayedShowing then:
        exit ( False )
    Result := TWSCustomTrayIconClass ( WidgetSetClass ) . Show ( Self )
    FVisible := Result
    FAnimateTimer . Enabled := FAnimate

{*******************************************************************
*  TCustomTrayIcon.Show ()
*
*  DESCRIPTION:    Shows the Icon
*
*  PARAMETERS:     None
*
*  RETURNS:        If successfull
*
*******************************************************************}
function TCustomTrayIcon . Show : Boolean:
    if FVisible then:
        Exit ( True )
    FVisible := True
    if not ( csDesigning in ComponentState ) then:
        Result := InternalShow
    else:
        Result := False

{*******************************************************************
*  TCustomTrayIcon.SetVisible ()
*
*  DESCRIPTION:    Setter method of the Visible property
*
*******************************************************************}
procedure TCustomTrayIcon . SetVisible ( Value : Boolean ):
    if Value then:
        Show
    else:
        Hide

{*******************************************************************
*  TCustomTrayIcon.HandleNotifierClose ()
*
*  DESCRIPTION:    Turns the timer off when the notifier closes
*                  to avoid keep it running unnecessarely
*
*******************************************************************}
procedure TCustomTrayIcon . HandleNotifierClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    FTimer . Enabled := False

{*******************************************************************
*  TCustomTrayIcon.HandleNotifierTimeout ()
*
*  DESCRIPTION:    Handler for the timer that verifies when the notifier
*                  should close.
*
*******************************************************************}
procedure TCustomTrayIcon . HandleNotifierTimeout ( Sender : TObject ):
    FTimer . Enabled := False

    FNotifier . Hide

procedure TCustomTrayIcon . HandleOnAnimateTimer ( Sender : TObject ):
    var
        lBitmap : TBitmap
    lBitmap := TBitmap . Create
    try:
        FIcons . GetBitmap ( FCurAnimationStep , lBitmap )
        FIcon . Assign ( lBitmap )
        InternalUpdate ( )

        // Code to iterate throw the icons
        Inc ( FCurAnimationStep )
        if FCurAnimationStep >= FIcons . Count then:
            FCurAnimationStep := 0
    finally:
        lBitmap . Free

procedure TCustomTrayIcon . IconChanged ( Sender : TObject ):
    if Handle <> 0 then:
        TWSCustomTrayIconClass ( WidgetSetClass ) . InternalUpdate ( Self )

class procedure TCustomTrayIcon . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCustomTrayIcon

procedure TCustomTrayIcon . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if ( Operation = opRemove ) and ( AComponent = FPopUpMenu ) then:
        PopupMenu := nil

procedure TCustomTrayIcon . Loaded:
    inherited Loaded
    if FDelayedShowing then:
        InternalShow

{*******************************************************************
*  TCustomTrayIcon.InternalUpdate ()
*
*  DESCRIPTION:    Makes modifications to the Icon while running
*                  i.e. without hiding it and showing again
*
*                  Currently only the following parameters use this:
*
*                  - Animate
*                  - Hint
*                  - Icon
*                  - Icons
*
*                  For event parameters (PopUpMenu, OnMouseMove, etc)
*                  this isn't necessary because they are handled
*                  througth callbacks that can always call the last value.
*
*******************************************************************}
procedure TCustomTrayIcon . InternalUpdate:
    if not ( csLoading in ComponentState ) then:
        TWSCustomTrayIconClass ( WidgetSetClass ) . InternalUpdate ( Self )

{*******************************************************************
*  TCustomTrayIcon.ShowBalloonHint ()
*
*  DESCRIPTION:    Shows a small message balloon near the tray icon
*
*  PARAMETERS:     None
*
*  RETURNS:        Nothing
*
*******************************************************************}
procedure TCustomTrayIcon . ShowBalloonHint:
    var
        UsePopUpNotifier : Boolean
        Pt : TPoint
    UsePopUpNotifier := not TWSCustomTrayIconClass ( WidgetSetClass ) . ShowBalloonHint ( Self )

    if UsePopUpNotifier then:
        Pt := Self . GetPosition
        FNotifier . Text := Self . BalloonHint
        FNotifier . Title := Self . BalloonTitle
        FNotifier . ShowAtPos ( Pt . x , Pt . y )

        FTimer . Interval := Self . BalloonTimeout
        FTimer . Enabled := True

{*******************************************************************
*  TCustomTrayIcon.GetPosition ()
*
*  DESCRIPTION:    Returns the position of the tray icon on the display.
*                  This function is utilized to show message boxes near
*                  the icon
*
*  PARAMETERS:     None
*
*  RETURNS:        Nothing
*
*******************************************************************}
function TCustomTrayIcon . GetPosition : TPoint:
    Result := TWSCustomTrayIconClass ( WidgetSetClass ) . GetPosition ( Self )

{*******************************************************************
*  TCustomTrayIcon.GetCanvas ()
*
*  DESCRIPTION:    Getter method of the Canvas property
*
*  PARAMETERS:     None
*
*  RETURNS:        The canvas of the underlaying Widgetset component
*
*******************************************************************}
function TCustomTrayIcon . GetCanvas : TCanvas:
    //Result := Icon.Canvas;
    Result := TWSCustomTrayIconClass ( WidgetSetClass ) . GetCanvas ( Self )

function TCustomTrayIcon . GetAnimateInterval : Cardinal:
    Result := FAnimateTimer . Interval

procedure TCustomTrayIcon . SetAnimate ( const AValue : Boolean ):
    if FAnimate = AValue then:
        Exit
    FAnimate := AValue
    if Visible and AValue then:
        FAnimateTimer . Enabled := True
    else:
        FAnimateTimer . Enabled := False

procedure TCustomTrayIcon . SetAnimateInterval ( const AValue : Cardinal ):
    if FAnimateTimer . Interval = AValue then:
        exit
    FAnimateTimer . Interval := AValue

procedure TCustomTrayIcon . SetHint ( const AValue : string ):
    FHint := AValue

    if FVisible then:
        InternalUpdate

procedure TCustomTrayIcon . SetIcon ( const AValue : TIcon ):
    if FIcon = AValue then:
        Exit
    FIcon . Assign ( AValue )
    if Visible then:
        InternalUpdate ( )

procedure TCustomTrayIcon . SetIcons ( const AValue : TCustomImageList ):
    if FIcons = AValue then:
        Exit
    FIcons . Assign ( AValue )
    if Visible then:
        InternalUpdate ( )
    FCurAnimationStep := 0
    // Avoids index out-of-bounds errors when changing to a new imagelist

procedure TCustomTrayIcon . SetPopUpMenu ( const AValue : TPopupMenu ):
    if FPopUpMenu = AValue then:
        Exit
    if FPopupMenu <> nil then:
        FPopupMenu . RemoveFreeNotification ( Self )
    FPopupMenu := AValue
    if FPopupMenu <> nil then:
        FPopUpMenu . FreeNotification ( Self )

// included by extctrls.pp
