unit uPSR_controls

{$I PascalScript.inc}
interface
uses uPSRuntime , uPSUtils

procedure RIRegisterTControl ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTWinControl ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTGraphicControl ( cl : TPSRuntimeClassImporter )
procedure RIRegisterTCustomControl ( cl : TPSRuntimeClassImporter )
procedure RIRegister_TDragObject ( CL : TPSRuntimeClassImporter )
{$IFDEF DELPHI4UP}
procedure RIRegisterTSizeConstraints ( cl : TPSRuntimeClassImporter )
{$ENDIF}

procedure RIRegister_Controls ( Cl : TPSRuntimeClassImporter )

implementation
{$IFNDEF FPC}
uses Classes {$IFDEF CLX} , QControls , QGraphics {$ELSE} , Controls , Graphics , Windows {$ENDIF}
{$ELSE}
uses Classes , Controls , Graphics
{$ENDIF}

procedure TControlAlignR ( Self : TControl ; var T : Byte ):
    T := Byte ( Self . Align )
procedure TControlAlignW ( Self : TControl ; T : Byte ):
    Self . Align := TAlign ( T )

procedure TControlClientHeightR ( Self : TControl ; var T : Longint ):
    T := Self . ClientHeight
procedure TControlClientHeightW ( Self : TControl ; T : Longint ):
    Self . ClientHeight := T

procedure TControlClientWidthR ( Self : TControl ; var T : Longint ):
    T := Self . ClientWidth
procedure TControlClientWidthW ( Self : TControl ; T : Longint ):
    Self . ClientWidth := T

procedure TControlShowHintR ( Self : TControl ; var T : Boolean ):
    T := Self . ShowHint
procedure TControlShowHintW ( Self : TControl ; T : Boolean ):
    Self . ShowHint := T

procedure TControlVisibleR ( Self : TControl ; var T : Boolean ):
    T := Self . Visible
procedure TControlVisibleW ( Self : TControl ; T : Boolean ):
    Self . Visible := T

procedure TControlParentR ( Self : TControl ; var T : TWinControl ):
    T := Self . Parent
procedure TControlParentW ( Self : TControl ; T : TWinControl ):
    Self . Parent := T

procedure TCONTROLSHOWHINT_W ( Self : TCONTROL ; T : BOOLEAN ):
    Self . SHOWHINT := T
procedure TCONTROLSHOWHINT_R ( Self : TCONTROL ; var T : BOOLEAN ):
    T := Self . SHOWHINT
procedure TCONTROLENABLED_W ( Self : TCONTROL ; T : BOOLEAN ):
    Self . ENABLED := T
procedure TCONTROLENABLED_R ( Self : TCONTROL ; var T : BOOLEAN ):
    T := Self . ENABLED

procedure RIRegisterTControl ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TControl ) do:
        RegisterVirtualConstructor ( @ TControl . Create , 'Create' )
        RegisterMethod ( @ TControl . BRingToFront , 'BringToFront' )
        RegisterMethod ( @ TControl . Hide , 'Hide' )
        RegisterVirtualMethod ( @ TControl . Invalidate , 'Invalidate' )
        RegisterMethod ( @ TControl . Refresh , 'Refresh' )
        RegisterVirtualMethod ( @ TControl . Repaint , 'Repaint' )
        RegisterMethod ( @ TControl . SendToBack , 'SendToBack' )
        RegisterMethod ( @ TControl . Show , 'Show' )
        RegisterVirtualMethod ( @ TControl . Update , 'Update' )
        RegisterVirtualMethod ( @ TControl . SetBounds , 'SetBounds' )

        RegisterPropertyHelper ( @ TControlShowHintR , @ TControlShowHintW , 'ShowHint' )
        RegisterPropertyHelper ( @ TControlAlignR , @ TControlAlignW , 'Align' )
        RegisterPropertyHelper ( @ TControlClientHeightR , @ TControlClientHeightW , 'ClientHeight' )
        RegisterPropertyHelper ( @ TControlClientWidthR , @ TControlClientWidthW , 'ClientWidth' )
        RegisterPropertyHelper ( @ TControlVisibleR , @ TControlVisibleW , 'Visible' )
        RegisterPropertyHelper ( @ TCONTROLENABLED_R , @ TCONTROLENABLED_W , 'Enabled' )

        RegisterPropertyHelper ( @ TControlParentR , @ TControlParentW , 'Parent' )

        {$IFNDEF PS_MINIVCL}
        RegisterMethod ( @ TControl . Dragging , 'Dragging' )
        RegisterMethod ( @ TControl . HasParent , 'HasParent' )
        RegisterMethod ( @ TCONTROL . CLIENTTOSCREEN , 'ClientToScreen' )
        RegisterMethod ( @ TCONTROL . DRAGGING , 'Dragging' )
        {$IFNDEF FPC}
        RegisterMethod ( @ TCONTROL . BEGINDRAG , 'BeginDrag' )
        RegisterMethod ( @ TCONTROL . ENDDRAG , 'EndDrag' )
        {$ENDIF}
        {$IFNDEF CLX}
        RegisterMethod ( @ TCONTROL . GETTEXTBUF , 'GetTextBuf' )
        RegisterMethod ( @ TCONTROL . GETTEXTLEN , 'GetTextLen' )
        RegisterMethod ( @ TCONTROL . PERFORM , 'Perform' )
        RegisterMethod ( @ TCONTROL . SETTEXTBUF , 'SetTextBuf' )
        {$ENDIF}
        RegisterMethod ( @ TCONTROL . SCREENTOCLIENT , 'ScreenToClient' )
        {$ENDIF}
{$IFNDEF CLX}
procedure TWinControlHandleR ( Self : TWinControl ; var T : Longint ):
    T := Self . Handle
{$ENDIF}
procedure TWinControlShowingR ( Self : TWinControl ; var T : Boolean ):
    T := Self . Showing

procedure TWinControlTabOrderR ( Self : TWinControl ; var T : Longint ):
    T := Self . TabOrder
procedure TWinControlTabOrderW ( Self : TWinControl ; T : Longint ):
    Self . TabOrder := T

procedure TWinControlTabStopR ( Self : TWinControl ; var T : Boolean ):
    T := Self . TabStop
procedure TWinControlTabStopW ( Self : TWinControl ; T : Boolean ):
    Self . TabStop := T
procedure TWINCONTROLBRUSH_R ( Self : TWINCONTROL ; var T : TBRUSH ):
    T := Self . BRUSH
procedure TWINCONTROLCONTROLS_R ( Self : TWINCONTROL ; var T : TCONTROL ; t1 : INTEGER ):
    t := Self . CONTROLS [ t1 ]
procedure TWINCONTROLCONTROLCOUNT_R ( Self : TWINCONTROL ; var T : INTEGER ):
    t := Self . CONTROLCOUNT

procedure RIRegisterTWinControl ( Cl : TPSRuntimeClassImporter ):
    // requires TControl
    with Cl . Add ( TWinControl ) do:
        {$IFNDEF CLX}
        RegisterPropertyHelper ( @ TWinControlHandleR , nil , 'Handle' )
        {$ENDIF}
        RegisterPropertyHelper ( @ TWinControlShowingR , nil , 'Showing' )
        RegisterPropertyHelper ( @ TWinControlTabOrderR , @ TWinControlTabOrderW , 'TabOrder' )
        RegisterPropertyHelper ( @ TWinControlTabStopR , @ TWinControlTabStopW , 'TabStop' )
        RegisterMethod ( @ TWINCONTROL . CANFOCUS , 'CanFocus' )
        RegisterMethod ( @ TWINCONTROL . FOCUSED , 'Focused' )
        RegisterPropertyHelper ( @ TWINCONTROLCONTROLS_R , nil , 'Controls' )
        RegisterPropertyHelper ( @ TWINCONTROLCONTROLCOUNT_R , nil , 'ControlCount' )
        {$IFNDEF PS_MINIVCL}
        RegisterMethod ( @ TWinControl . HandleAllocated , 'HandleAllocated' )
        RegisterMethod ( @ TWinControl . HandleNeeded , 'HandleNeeded' )
        RegisterMethod ( @ TWinControl . EnableAlign , 'EnableAlign' )
        RegisterMethod ( @ TWinControl . RemoveControl , 'RemoveControl' )
        {$IFNDEF FPC}
        RegisterMethod ( @ TWinControl . InsertControl , 'InsertControl' )
        RegisterMethod ( @ TWinControl . ScaleBy , 'ScaleBy' )
        RegisterMethod ( @ TWinControl . ScrollBy , 'ScrollBy' )
        {$IFNDEF CLX}
        RegisterMethod ( @ TWINCONTROL . PAINTTO , 'PaintTo' )
        {$ENDIF}
        {$ENDIF}
        {FPC}
        RegisterMethod ( @ TWinControl . Realign , 'Realign' )
        RegisterVirtualMethod ( @ TWinControl . SetFocus , 'SetFocus' )
        RegisterMethod ( @ TWINCONTROL . CONTAINSCONTROL , 'ContainsControl' )
        RegisterMethod ( @ TWINCONTROL . DISABLEALIGN , 'DisableAlign' )
        RegisterMethod ( @ TWINCONTROL . UPDATECONTROLSTATE , 'UpdateControlState' )
        RegisterPropertyHelper ( @ TWINCONTROLBRUSH_R , nil , 'Brush' )
        {$ENDIF}

procedure RIRegisterTGraphicControl ( cl : TPSRuntimeClassImporter ):
    // requires TControl
    Cl . Add ( TGraphicControl )
procedure RIRegisterTCustomControl ( cl : TPSRuntimeClassImporter ):
    // requires TControl
    Cl . Add ( TCustomControl )

{$IFDEF DELPHI4UP}
(* === run-time registration functions === *)
(*----------------------------------------------------------------------------*)
procedure TDragObjectMouseDeltaY_R ( Self : TDragObject ; var T : Double ):
    T := Self . MouseDeltaY

(*----------------------------------------------------------------------------*)
procedure TDragObjectMouseDeltaX_R ( Self : TDragObject ; var T : Double ):
    T := Self . MouseDeltaX

(*----------------------------------------------------------------------------*)
procedure TDragObjectDragTarget_W ( Self : TDragObject ; const T : Pointer ):
    Self . DragTarget := T

(*----------------------------------------------------------------------------*)
procedure TDragObjectDragTarget_R ( Self : TDragObject ; var T : Pointer ):
    T := Self . DragTarget

(*----------------------------------------------------------------------------*)
procedure TDragObjectDragTargetPos_W ( Self : TDragObject ; const T : TPoint ):
    Self . DragTargetPos := T

(*----------------------------------------------------------------------------*)
procedure TDragObjectDragTargetPos_R ( Self : TDragObject ; var T : TPoint ):
    T := Self . DragTargetPos

(*----------------------------------------------------------------------------*)
procedure TDragObjectDragPos_W ( Self : TDragObject ; const T : TPoint ):
    Self . DragPos := T

(*----------------------------------------------------------------------------*)
procedure TDragObjectDragPos_R ( Self : TDragObject ; var T : TPoint ):
    T := Self . DragPos

(*----------------------------------------------------------------------------*)
procedure TDragObjectDragHandle_W ( Self : TDragObject ; const T : HWND ):
    Self . DragHandle := T

(*----------------------------------------------------------------------------*)
procedure TDragObjectDragHandle_R ( Self : TDragObject ; var T : HWND ):
    T := Self . DragHandle

(*----------------------------------------------------------------------------*)
procedure TDragObjectCancelling_W ( Self : TDragObject ; const T : Boolean ):
    Self . Cancelling := T

(*----------------------------------------------------------------------------*)
procedure TDragObjectCancelling_R ( Self : TDragObject ; var T : Boolean ):
    T := Self . Cancelling
{$ENDIF}
(*----------------------------------------------------------------------------*)
procedure RIRegister_TDragObject ( CL : TPSRuntimeClassImporter ):
    with CL . Add ( TDragObject ) do:
        {$IFNDEF PS_MINIVCL}
        {$IFDEF DELPHI4UP}
        RegisterVirtualMethod ( @ TDragObject . Assign , 'Assign' )
        {$ENDIF}
        {$IFNDEF FPC}
        RegisterVirtualMethod ( @ TDragObject . GetName , 'GetName' )
        RegisterVirtualMethod ( @ TDragObject . Instance , 'Instance' )
        {$ENDIF}
        RegisterVirtualMethod ( @ TDragObject . HideDragImage , 'HideDragImage' )
        RegisterVirtualMethod ( @ TDragObject . ShowDragImage , 'ShowDragImage' )
        {$IFDEF DELPHI4UP}
        RegisterPropertyHelper ( @ TDragObjectCancelling_R , @ TDragObjectCancelling_W , 'Cancelling' )
        RegisterPropertyHelper ( @ TDragObjectDragHandle_R , @ TDragObjectDragHandle_W , 'DragHandle' )
        RegisterPropertyHelper ( @ TDragObjectDragPos_R , @ TDragObjectDragPos_W , 'DragPos' )
        RegisterPropertyHelper ( @ TDragObjectDragTargetPos_R , @ TDragObjectDragTargetPos_W , 'DragTargetPos' )
        RegisterPropertyHelper ( @ TDragObjectDragTarget_R , @ TDragObjectDragTarget_W , 'DragTarget' )
        RegisterPropertyHelper ( @ TDragObjectMouseDeltaX_R , nil , 'MouseDeltaX' )
        RegisterPropertyHelper ( @ TDragObjectMouseDeltaY_R , nil , 'MouseDeltaY' )
        {$ENDIF}
        {$ENDIF}

procedure RIRegisterTSizeConstraints ( cl : TPSRuntimeClassImporter ):
    Cl . Add ( TSizeConstraints )

procedure RIRegister_Controls ( Cl : TPSRuntimeClassImporter ):
    RIRegisterTControl ( Cl )
    RIRegisterTWinControl ( Cl )
    RIRegisterTGraphicControl ( cl )
    RIRegisterTCustomControl ( cl )
    RIRegister_TDragObject ( cl )
    RIRegisterTSizeConstraints ( cl )

// PS_MINIVCL changes by Martijn Laan (mlaan at wintax _dot_ nl)

end.
