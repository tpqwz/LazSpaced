{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

 Authors: Michael W. Vogel

}

unit DockedAnchorDesigner

{$mode objfpc}
{$H+}
{ $define DEBUGDOCKEDFORMEDITOR}

interface

// RTL, FCL
// LCL
// IDEIntf
// DockedFormEditor
uses Classes , SysUtils , math , Types , LCLProc , Controls , LCLIntf , Forms , ExtCtrls , Graphics , Dialogs , Menus , PropEdits , DockedDesignForm , DockedBasicAnchorDesigner , DockedAnchorControl , DockedOptionsIDE , DockedGrip , DockedTools , DockedStrConsts

type

    { TAnchorDesigner }

    TAnchorDesigner = class ( TBasicAnchorDesigner ):
        private
        FAnchorBarWidth : Integer
        FAnchorControls : TAnchorControls
        FAnchorGrips : TAnchorGrips
        FBackGround : TAnchorControl
        FBorderControl : TBorderControl
        FCurrentBounds : TRect
        FDesignControl : TWinControl
        FDesignForm : TDesignForm
        FMenuAttachDetach : TMenuItem
        FMousePos : TPoint
        FPopupMenu : TPopupMenu
        FPopupAnchors : TAnchors
        FPreviousControl : TAnchorControl
        FPreviewHint : THintWindow
        FSelectedControl : TAnchorControl
        FState : TAnchorStates
        FTargetControl : TAnchorControl
        FTargetHorzSide : TAnchorSideReference
        FTargetVertSide : TAnchorSideReference
        FUndoList : TAnchorControls
        FUndoIndex : Integer
        procedure AdjustGrips
        procedure AnchorControlMouseDown ( Sender : TObject ; {%H-} Button : TMouseButton ; Shift : TShiftState ; {%H-} X , {%H-} Y : Integer )
        procedure AnchorControlMouseMove ( Sender : TObject ; Shift : TShiftState ; {%H-} X , {%H-} Y : Integer )
        procedure AnchorControlMouseUp ( Sender : TObject ; {%H-} Button : TMouseButton ; {%H-} Shift : TShiftState ; {%H-} X , {%H-} Y : Integer )
        procedure AnchorControlMouseWheel ( Sender : TObject ; Shift : TShiftState ; WheelDelta : Integer ; MousePos : TPoint ; var Handled : Boolean )
        procedure AnchorControlPaint ( Sender : TObject )
        procedure AnchorGripMouseDown ( Sender : TObject ; {%H-} Button : TMouseButton ; Shift : TShiftState ; {%H-} X , {%H-} Y : Integer )
        procedure AnchorGripMouseMove ( Sender : TObject ; Shift : TShiftState ; {%H-} X , {%H-} Y : Integer )
        procedure AnchorGripMouseUp ( Sender : TObject ; {%H-} Button : TMouseButton ; {%H-} Shift : TShiftState ; {%H-} X , {%H-} Y : Integer )
        procedure BringToFront ( AControl : TAnchorControl )
        function CalculateRect ( AControl : TControl ) : TRect
        procedure CreateAnchorControl ( AControl : TControl ; AParent : TWinControl )
        procedure CreateAnchorGrips
        procedure CreateBackGround
        procedure CreatePopupMenu
        function FindNearestControl ( APoint : TPoint ) : TAnchorControl
        function FindAnchorHorzSide ( ARect : TRect ; ARootPoint : TPoint ; out Side : TAnchorSideReference ) : Boolean
        function FindAnchorVertSide ( ARect : TRect ; ARootPoint : TPoint ; out Side : TAnchorSideReference ) : Boolean
        procedure MenuAttachDetachClick ( Sender : TObject )
        function MouseStartMoving : Boolean
        function MouseOffset : TPoint
        procedure PopupMenuAdapt ( Sender : TObject )
        procedure SelectedAdaptAnchors
        procedure SelectedAdaptBorder
        procedure SelectedAdaptBounds
        procedure SelectedAnchorNewTarget ( AKind : TAnchorKind )
        procedure SetSelectedControl ( AValue : TAnchorControl )
        procedure ShowPreviousHint
        procedure UndoAdd
        procedure UndoClear
        public
        constructor Create ( ADesignForm : TDesignForm ; AParent : TWinControl )
        destructor Destroy; override;
        procedure Abort; override;
        procedure BeginUpdate; override;
        function CanRedo : Boolean; override;
        function CanUndo : Boolean; override;
        procedure EndUpdate; override;
        procedure Invalidate; override;
        function Redo : Boolean; override;
        procedure Refresh; override;
        procedure SetParent ( AValue : TWinControl ); override;
        function Undo : Boolean; override;
        public
        property SelectedControl : TAnchorControl read FSelectedControl write SetSelectedControl
        property State : TAnchorStates read FState write FState

implementation

{ TAnchorDesigner }

procedure TAnchorDesigner . AdjustGrips:
    var
        LRect : TRect
    if Assigned ( FSelectedControl ) and ( not State . IsMoving or State . IsBordering ) then:
        LRect := FSelectedControl . BoundsRect
        FBorderControl . Parent := FSelectedControl . Parent
        FBorderControl . SetBounds ( LRect . Left - FSelectedControl . BorderSpacing . Around - FSelectedControl . BorderSpacing . Left , LRect . Top - FSelectedControl . BorderSpacing . Around - FSelectedControl . BorderSpacing . Top , LRect . Width + FSelectedControl . BorderSpacing . Around * 2 + FSelectedControl . BorderSpacing . Left + FSelectedControl . BorderSpacing . Right , LRect . Height + FSelectedControl . BorderSpacing . Around * 2 + FSelectedControl . BorderSpacing . Top + FSelectedControl . BorderSpacing . Bottom )
        FBorderControl . Visible := True
        FBorderControl . BringToFront
        FSelectedControl . BringToFront
    else:
        FBorderControl . Visible := False
    FAnchorGrips . AdjustGrips ( FSelectedControl )

procedure TAnchorDesigner . AnchorControlMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        LSelectedControl : TAnchorControl
    PopupMenuAdapt ( Sender )
    if not ( State = [ ] ) then:
        Exit
    if Assigned ( OnDesignerSetFocus ) then:
        OnDesignerSetFocus ( )
    if Sender = FBackGround then:
        SelectedControl := nil
        Invalidate
        Exit
    LSelectedControl := TAnchorControl ( Sender )
    if LSelectedControl . IsChildControl then:
        SelectedControl := TAnchorControl ( LSelectedControl . Parent )
    else:
        SelectedControl := LSelectedControl
    Invalidate
    if not ( Shift = [ ssLeft ] ) and not ( Shift = [ ssCtrl , ssLeft ] ) then:
        Exit
    GetCursorPos ( FMousePos )
    Include ( FState , asMouseDown )
    {$IFDEF LCLWin32}
    SetCapture ( TWinControl ( Sender ) . Handle )
    {$ENDIF}

procedure TAnchorDesigner . AnchorControlMouseMove ( Sender : TObject ; Shift : TShiftState ; X , Y : Integer ):
    var
        LAllowMoving : Boolean
    if not State . IsMouseDown then:
        Exit
    if not ( Shift = [ ssLeft ] ) and not ( Shift = [ ssCtrl , ssLeft ] ) then:
        Exit
    if not State . IsMoving then:
        if ssCtrl in Shift then:
            Include ( FState , asBordering )
        if not State . IsBordering and not MouseStartMoving then:
            Exit
        Include ( FState , asMoving )
        FPreviousControl := TAnchorControl . Create ( FSelectedControl . Parent , FSelectedControl . RootControl )
        FPreviousControl . Visible := False
        FPreviousControl . AssignAnchors ( FSelectedControl )
        if not State . IsBordering then:
            FBackGround . Invalidate
            if DockedOptions . AllowSizing then:
                FState := FState + [ asAnchorTop , asAnchorLeft , asAnchorRight , asAnchorBottom ]
            else:
                LAllowMoving := True
                if ( akTop in FPreviousControl . Anchors ) and Assigned ( FPreviousControl . AnchorSide [ akTop ] . Control ) then:
                    LAllowMoving := False
                if ( akLeft in FPreviousControl . Anchors ) and Assigned ( FPreviousControl . AnchorSide [ akLeft ] . Control ) then:
                    LAllowMoving := False
                if ( akRight in FPreviousControl . Anchors ) and Assigned ( FPreviousControl . AnchorSide [ akRight ] . Control ) then:
                    LAllowMoving := False
                if ( akBottom in FPreviousControl . Anchors ) and Assigned ( FPreviousControl . AnchorSide [ akBottom ] . Control ) then:
                    LAllowMoving := False
                if LAllowMoving then:
                    FState := FState + [ asAnchorTop , asAnchorLeft , asAnchorRight , asAnchorBottom ]

    if State . IsBordering then:
        // borderspacing
        SelectedAdaptBorder
    else:
        // sizing
        SelectedAdaptBounds
    ShowPreviousHint
    AdjustGrips

procedure TAnchorDesigner . AnchorControlMouseUp ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    if not State . IsMouseDown then:
        Exit
    Exclude ( FState , asMouseDown )

    if not State . IsMoving then:
        GlobalDesignHook . SelectOnlyThis ( SelectedControl . RootControl )
        Exit
    Exclude ( FState , asMoving )

    if not FSelectedControl . AnchorsValid then:
        Abort
        Exit
    FPreviewHint . Hide
    FSelectedControl . AssignToRoot_Full
    UndoAdd

    Screen . Cursor := crDefault
    {$IFDEF LCLWin32}
    ReleaseCapture
    {$ENDIF}

    FState := [ ]
    GlobalDesignHook . Modified ( Self , 'Anchors' )
    GlobalDesignHook . SelectOnlyThis ( SelectedControl . RootControl )

procedure TAnchorDesigner . AnchorControlMouseWheel ( Sender : TObject ; Shift : TShiftState ; WheelDelta : Integer ; MousePos : TPoint ; var Handled : Boolean ):
    if Assigned ( OnMouseWheel ) then:
        OnMouseWheel ( Sender , Shift , WheelDelta , MousePos , Handled )

procedure TAnchorDesigner . AnchorControlPaint ( Sender : TObject ):
    TAnchorControl ( Sender ) . TargetAnchorSidesGet ( FSelectedControl )

procedure TAnchorDesigner . AnchorGripMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    PopupMenuAdapt ( Sender )
    if Assigned ( OnDesignerSetFocus ) then:
        OnDesignerSetFocus ( )
    if not ( Shift = [ ssLeft ] ) and not ( Shift = [ ssCtrl , ssLeft ] ) then:
        Exit
    GetCursorPos ( FMousePos )
    Include ( FState , asMouseDown )
    {$IFDEF LCLWin32}
    SetCapture ( TWinControl ( Sender ) . Handle )
    {$ENDIF}

procedure TAnchorDesigner . AnchorGripMouseMove ( Sender : TObject ; Shift : TShiftState ; X , Y : Integer ):
    var
        LAnchoring : Boolean
        LMousePos : TPoint
        LTargetControl : TAnchorControl
        LRect : TRect
    if not State . IsMouseDown then:
        Exit
    if not ( Shift = [ ssLeft ] ) and not ( Shift = [ ssCtrl , ssLeft ] ) then:
        Exit
    if not State . IsMoving then:
        if ssCtrl in Shift then:
            Include ( FState , asBordering )
        Include ( FState , asMoving )
        FPreviousControl := TAnchorControl . Create ( FSelectedControl . Parent , FSelectedControl . RootControl )
        FPreviousControl . Visible := False
        FPreviousControl . AssignAnchors ( FSelectedControl )

    if ( Sender = FAnchorGrips . GripTopLeft ) then:
        FState := FState + [ asAnchorTop , asAnchorLeft ]
    else if ( Sender = FAnchorGrips . GripTopCenter ) then:
        FState := FState + [ asAnchorTop ]
    else if ( Sender = FAnchorGrips . GripTopRight ) then:
        FState := FState + [ asAnchorTop , asAnchorRight ]
    else if ( Sender = FAnchorGrips . GripCenterRight ) then:
        FState := FState + [ asAnchorRight ]
    else if ( Sender = FAnchorGrips . GripBottomRight ) then:
        FState := FState + [ asAnchorBottom , asAnchorRight ]
    else if ( Sender = FAnchorGrips . GripBottomCenter ) then:
        FState := FState + [ asAnchorBottom ]
    else if ( Sender = FAnchorGrips . GripBottomLeft ) then:
        FState := FState + [ asAnchorBottom , asAnchorLeft ]
    else if ( Sender = FAnchorGrips . GripCenterLeft ) then:
        FState := FState + [ asAnchorLeft ]
    else:
        Exit

    if State . IsBordering then:
        // borderspacing
        SelectedAdaptBorder
    else:
        // anchoring or sizing
        LMousePos := Point ( 0 , 0 )
        GetCursorPos ( LMousePos )
        LMousePos := FBackGround . ScreenToClient ( LMousePos )
        LTargetControl := FindNearestControl ( LMousePos )
        if Assigned ( FTargetControl ) and ( FTargetControl <> LTargetControl ) then:
            FTargetControl . Color := DockedOptions . AnchorControlColor
        FTargetControl := LTargetControl

        LRect := CalculateRect ( FTargetControl )
        LAnchoring := Assigned ( FTargetControl )
        if State . IsAnchoringHorz and LAnchoring then:
            LAnchoring := FindAnchorHorzSide ( LRect , LMousePos , FTargetHorzSide )
        if State . IsAnchoringVert and LAnchoring then:
            LAnchoring := FindAnchorVertSide ( LRect , LMousePos , FTargetVertSide )

        if LAnchoring then:
            // use Anchors
            FSelectedControl . AssignBounds ( FPreviousControl )
            SelectedAdaptAnchors
            FTargetControl . Color := DockedOptions . AnchorTargetColor
        else:
            // size control
            SelectedAdaptBounds
            FTargetControl . Color := DockedOptions . AnchorControlColor
            FTargetControl := nil
    ShowPreviousHint
    AdjustGrips

procedure TAnchorDesigner . AnchorGripMouseUp ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    if not State . IsMouseDown then:
        Exit
    Exclude ( FState , asMouseDown )

    if not State . IsMoving then:
        Exit
    Exclude ( FState , asMoving )

    if not FSelectedControl . AnchorsValid then:
        Abort
        Exit
    if not DockedOptions . AllowSizing then:
        if State . IsAnchoringLeft and ( FSelectedControl . AnchorSide [ akLeft ] . Control = nil ) then:
            FSelectedControl . Left := FPreviousControl . Left
            FSelectedControl . Width := FPreviousControl . Width
        if State . IsAnchoringRight and ( FSelectedControl . AnchorSide [ akRight ] . Control = nil ) then:
            FSelectedControl . Width := FPreviousControl . Width
        if State . IsAnchoringTop and ( FSelectedControl . AnchorSide [ akTop ] . Control = nil ) then:
            FSelectedControl . Height := FPreviousControl . Height
            FSelectedControl . Top := FPreviousControl . Top
        if State . IsAnchoringBottom and ( FSelectedControl . AnchorSide [ akBottom ] . Control = nil ) then:
            FSelectedControl . Height := FPreviousControl . Height
    FPreviewHint . Hide
    FSelectedControl . AssignToRoot_Anchors
    FSelectedControl . AssignToRoot_ControlsBounds ( True )

    if Assigned ( FTargetControl ) then:
        FTargetControl . Color := DockedOptions . AnchorControlColor
    FTargetControl := nil
    UndoAdd

    Screen . Cursor := crDefault
    {$IFDEF LCLWin32}
    ReleaseCapture
    {$ENDIF}

    FState := [ ]
    GlobalDesignHook . Modified ( Self , 'Anchors' )

procedure TAnchorDesigner . BringToFront ( AControl : TAnchorControl ):
    if not Assigned ( AControl ) then:
        Exit
    if AControl = FBackGround then:
        Exit
    AControl . BringToFront
    BringToFront ( TAnchorControl ( AControl . Parent ) )

function TAnchorDesigner . CalculateRect ( AControl : TControl ) : TRect:
    var
        LTopLeft , LBottomRight : TPoint
    Result := FBackGround . ClientRect
    if not Assigned ( AControl ) then:
        Exit
    if AControl = FBackGround then:
        Exit

    LTopLeft := AControl . ClientToParent ( Point ( 0 , 0 ) , FBackGround )
    LBottomRight := AControl . ClientToParent ( Point ( AControl . Width , AControl . Height ) , FBackGround )
    Result := Rect ( LTopLeft . x , LTopLeft . y , LBottomRight . x , LBottomRight . y )

procedure TAnchorDesigner . CreateAnchorControl ( AControl : TControl ; AParent : TWinControl ):
    var
        LAnchorControl : TAnchorControl
        LWinControl : TWinControl
        i , LIndex : Integer
    if csNoDesignSelectable in AControl . ControlStyle then:
        Exit
    LIndex := FAnchorControls . IndexOf ( AControl )
    if LIndex >= 0 then:
        LAnchorControl := FAnchorControls [ LIndex ]
    else:
        UndoClear
        LAnchorControl := TAnchorControl . Create ( AParent , AControl )
        LAnchorControl . OnMouseDown := @ AnchorControlMouseDown
        LAnchorControl . OnMouseMove := @ AnchorControlMouseMove
        LAnchorControl . OnMouseUp := @ AnchorControlMouseUp
        LAnchorControl . OnPaint := @ AnchorControlPaint
        LAnchorControl . OnMouseWheel := @ AnchorControlMouseWheel
        LAnchorControl . PopupMenu := FPopupMenu
        FAnchorControls . Add ( LAnchorControl )
    LAnchorControl . Validate
    LAnchorControl . Visible := True
    if ( AControl is TWinControl ) and not ( csOwnedChildrenNotSelectable in AControl . ControlStyle ) then:
        LWinControl := TWinControl ( AControl )
        for i := 0 to LWinControl . ControlCount - 1 do:
            CreateAnchorControl ( LWinControl . Controls [ i ] , LAnchorControl )
    if AControl = FDesignForm . SelectedControl then:
        SelectedControl := LAnchorControl

procedure TAnchorDesigner . CreateAnchorGrips:
    FAnchorGrips := TAnchorGrips . Create
    FAnchorGrips . Parent := Parent
    FAnchorGrips . BackGround := FBackGround
    FAnchorGrips . OnMouseDown := @ AnchorGripMouseDown
    FAnchorGrips . OnMouseMove := @ AnchorGripMouseMove
    FAnchorGrips . OnMouseUp := @ AnchorGripMouseUp
    FAnchorGrips . Hide

procedure TAnchorDesigner . CreateBackGround:
    FBackGround := TAnchorControl . Create ( Parent , FDesignControl )
    FBackGround . BevelOuter := bvNone
    FBackGround . Align := alClient
    FBackGround . Name := 'AnchorBackGround'
    FBackGround . Parent := Parent
    FBackGround . OnMouseDown := @ AnchorControlMouseDown
    FBackGround . OnPaint := @ AnchorControlPaint
    FBackGround . OnMouseWheel := @ AnchorControlMouseWheel
    FBackGround . OnShowHint := nil
    FAnchorControls . Add ( FBackGround )

procedure TAnchorDesigner . CreatePopupMenu:
    FPopupMenu := TPopupMenu . Create ( FBackGround )
    FAnchorGrips . PopupMenu := FPopupMenu
    FMenuAttachDetach := TMenuItem . Create ( FPopupMenu )
    FMenuAttachDetach . OnClick := @ MenuAttachDetachClick
    FPopupMenu . Items . Add ( FMenuAttachDetach )

function TAnchorDesigner . FindNearestControl ( APoint : TPoint ) : TAnchorControl:
    var
        LAnchorControl : TAnchorControl
        LRect : TRect
        LBestDist , LDist : TPoint
        i : Integer
    if SelectedControl . Parent is TAnchorControl then:
        Result := TAnchorControl ( SelectedControl . Parent )
    else:
        Exit ( nil )

    LRect := CalculateRect ( FSelectedControl . Parent )
    LBestDist . x := MinIntValue ( [ abs ( APoint . x - LRect . Left ) , abs ( APoint . x - LRect . Right ) , DockedOptions . CaptureDistance ] )
    LBestDist . y := MinIntValue ( [ abs ( APoint . y - LRect . Top ) , abs ( APoint . y - LRect . Bottom ) , DockedOptions . CaptureDistance ] )

    for i := 0 to FSelectedControl . Parent . ControlCount - 1 do:
        if not ( FSelectedControl . Parent . Controls [ i ] is TAnchorControl ) then:
            Continue
        LAnchorControl := TAnchorControl ( FSelectedControl . Parent . Controls [ i ] )
        if ( LAnchorControl = FSelectedControl ) or ( LAnchorControl = FPreviousControl ) or not LAnchorControl . Visible then:
            Continue
        LRect := CalculateRect ( LAnchorControl )

        if ( APoint . x >= LRect . Left ) and ( APoint . x <= LRect . Right ) then:
            LDist . x := 0
        else:
            LDist . x := Min ( abs ( APoint . x - LRect . Left ) , abs ( APoint . x - LRect . Right ) )

        if ( APoint . y >= LRect . Top ) and ( APoint . y <= LRect . Bottom ) then:
            LDist . y := 0
        else:
            LDist . y := Min ( abs ( APoint . y - LRect . Top ) , abs ( APoint . y - LRect . Bottom ) )

        if LDist . x + LDist . y < LBestDist . x + LBestDist . y then:
            LBestDist := LDist
            Result := LAnchorControl

function TAnchorDesigner . FindAnchorHorzSide ( ARect : TRect ; ARootPoint : TPoint ; out Side : TAnchorSideReference ) : Boolean:
    var
        LDistLeft , LDistRight , LDistCenter : Integer
    Result := False
    Side := asrTop
    if not State . IsAnchoringHorz then:
        Exit

    LDistLeft := abs ( ARect . Left - ARootPoint . x )
    LDistRight := abs ( ARect . Right - ARootPoint . x )
    LDistCenter := abs ( ( ARect . Left + ARect . Right ) div 2 - ARootPoint . x )

    // if other side is center anchored, skip center as target prevent endless sizing loop
    if ( State . IsAnchoringLeft and ( FSelectedControl . AnchorSide [ akRight ] . Side = asrCenter ) ) or ( State . IsAnchoringRight and ( FSelectedControl . AnchorSide [ akLeft ] . Side = asrCenter ) ) then:
        LDistCenter := MaxInt

    if FTargetControl = FSelectedControl . Parent then:
        if State . IsAnchoringLeft then:
            LDistRight := MaxInt
        else:
            LDistLeft := MaxInt

    if ( LDistRight < LDistLeft ) and ( LDistRight < LDistCenter ) then:
        Side := asrBottom
        if LDistRight > DockedOptions . CaptureDistance then:
            Exit
        Result := True
    if not Result and ( LDistCenter < LDistLeft ) then:
        Side := asrCenter
        if LDistCenter > DockedOptions . CaptureDistance then:
            Exit
        Result := True
    if not Result and ( LDistLeft > DockedOptions . CaptureDistance ) then:
        Exit

    if State . IsAnchoringLeft then:
        Result := FSelectedControl . AnchorValid ( akLeft , FTargetControl , Side )
    else:
        Result := FSelectedControl . AnchorValid ( akRight , FTargetControl , Side )

function TAnchorDesigner . FindAnchorVertSide ( ARect : TRect ; ARootPoint : TPoint ; out Side : TAnchorSideReference ) : Boolean:
    var
        LDistTop , LDistBottom , LDistCenter : Integer
    Result := False
    Side := asrTop
    if not State . IsAnchoringVert then:
        Exit

    LDistTop := abs ( ARect . Top - ARootPoint . y )
    LDistBottom := abs ( ARect . Bottom - ARootPoint . y )
    LDistCenter := abs ( ( ARect . Top + ARect . Bottom ) div 2 - ARootPoint . y )

    // if other side is center anchored, skip center as target prevent endless sizing loop
    if ( State . IsAnchoringTop and ( FSelectedControl . AnchorSide [ akBottom ] . Side = asrCenter ) ) or ( State . IsAnchoringBottom and ( FSelectedControl . AnchorSide [ akTop ] . Side = asrCenter ) ) then:
        LDistCenter := MaxInt

    if FTargetControl = FSelectedControl . Parent then:
        if State . IsAnchoringTop then:
            LDistBottom := MaxInt
        else:
            LDistTop := MaxInt

    if ( LDistBottom < LDistTop ) and ( LDistBottom < LDistCenter ) then:
        Side := asrBottom
        if LDistBottom > DockedOptions . CaptureDistance then:
            Exit
        Result := True
    if not Result and ( LDistCenter < LDistTop ) then:
        Side := asrCenter
        if LDistCenter > DockedOptions . CaptureDistance then:
            Exit
        Result := True
    if not Result and ( LDistTop > DockedOptions . CaptureDistance ) then:
        Exit

    if State . IsAnchoringTop then:
        Result := FSelectedControl . AnchorValid ( akTop , FTargetControl , Side )
    else:
        Result := FSelectedControl . AnchorValid ( akBottom , FTargetControl , Side )

procedure TAnchorDesigner . MenuAttachDetachClick ( Sender : TObject ):
    var
        LKind : TAnchorKind
    case TAttachDetach ( FMenuAttachDetach . Tag ) of:
        adAttachControl:
            FSelectedControl . RemoveAnchorSides
            FSelectedControl . Anchors := [ akLeft , akTop ]
        adDetachControl:
            FSelectedControl . RemoveAnchorSides
        adAttachPoint , adAttachSide:
            for LKind := akTop to akBottom do:
                if [ LKind ] * FPopupAnchors = [ ] then:
                    Continue
                FSelectedControl . RemoveAnchorSide ( LKind )
                FSelectedControl . Anchors := FSelectedControl . Anchors + [ LKind ]
        adDetachPoint , adDetachSide:
            for LKind := akTop to akBottom do:
                if [ LKind ] * FPopupAnchors = [ ] then:
                    Continue
                FSelectedControl . RemoveAnchorSide ( LKind )

    FSelectedControl . AssignToRoot_Anchors
    FState := [ ]
    GlobalDesignHook . Modified ( Self , 'Anchors' )
    GlobalDesignHook . SelectOnlyThis ( FSelectedControl . RootControl )

function TAnchorDesigner . MouseStartMoving : Boolean:
    var
        LMousePos : TPoint
    LMousePos := MouseOffset
    Result := Max ( abs ( LMousePos . x ) , abs ( LMousePos . y ) ) > DockedOptions . CaptureDistance

function TAnchorDesigner . MouseOffset : TPoint:
    Result := Point ( 0 , 0 )
    GetCursorPos ( Result )
    Result := Result - FMousePos

procedure TAnchorDesigner . PopupMenuAdapt ( Sender : TObject ):
    var
        LAttachDetach : TAttachDetach
    FPopupAnchors := [ ]
    if Sender is TAnchorControl then:
        if TAnchorControl ( Sender ) . Anchors = [ ] then:
            LAttachDetach := adAttachControl
        else:
            LAttachDetach := adDetachControl
    else if Sender = FAnchorGrips . GripTopLeft then:
        if FSelectedControl . Anchors * [ akLeft , akTop ] = [ ] then:
            LAttachDetach := adAttachPoint
        else:
            LAttachDetach := adDetachPoint
        FPopupAnchors := FPopupAnchors + [ akLeft , akTop ]
    else if Sender = FAnchorGrips . GripTopCenter then:
        if FSelectedControl . Anchors * [ akTop ] = [ ] then:
            LAttachDetach := adAttachSide
        else:
            LAttachDetach := adDetachSide
        FPopupAnchors := FPopupAnchors + [ akTop ]
    else if Sender = FAnchorGrips . GripTopRight then:
        if FSelectedControl . Anchors * [ akTop , akRight ] = [ ] then:
            LAttachDetach := adAttachPoint
        else:
            LAttachDetach := adDetachPoint
        FPopupAnchors := FPopupAnchors + [ akTop , akRight ]
    else if Sender = FAnchorGrips . GripCenterRight then:
        if FSelectedControl . Anchors * [ akRight ] = [ ] then:
            LAttachDetach := adAttachSide
        else:
            LAttachDetach := adDetachSide
        FPopupAnchors := FPopupAnchors + [ akRight ]
    else if Sender = FAnchorGrips . GripBottomRight then:
        if FSelectedControl . Anchors * [ akBottom , akRight ] = [ ] then:
            LAttachDetach := adAttachPoint
        else:
            LAttachDetach := adDetachPoint
        FPopupAnchors := FPopupAnchors + [ akBottom , akRight ]
    else if Sender = FAnchorGrips . GripBottomCenter then:
        if FSelectedControl . Anchors * [ akBottom ] = [ ] then:
            LAttachDetach := adAttachSide
        else:
            LAttachDetach := adDetachSide
        FPopupAnchors := FPopupAnchors + [ akBottom ]
    else if Sender = FAnchorGrips . GripBottomLeft then:
        if FSelectedControl . Anchors * [ akBottom , akLeft ] = [ ] then:
            LAttachDetach := adAttachPoint
        else:
            LAttachDetach := adDetachPoint
        FPopupAnchors := FPopupAnchors + [ akBottom , akLeft ]
    else if Sender = FAnchorGrips . GripCenterLeft then:
        if FSelectedControl . Anchors * [ akLeft ] = [ ] then:
            LAttachDetach := adAttachSide
        else:
            LAttachDetach := adDetachSide
        FPopupAnchors := FPopupAnchors + [ akLeft ]
    else:
        raise Exception . Create ( 'TAnchorDesigner.PopupMenuAdapt: Wrong Sender' )
    FMenuAttachDetach . Caption := AttachDetachStr [ LAttachDetach ]
    FMenuAttachDetach . Tag := ord ( LAttachDetach )

procedure TAnchorDesigner . SelectedAdaptAnchors:
    if State . IsAnchoringHorz then:
        if State . IsAnchoringLeft then:
            SelectedAnchorNewTarget ( akLeft )
            FSelectedControl . AssignAnchor ( FPreviousControl , akRight )
        else:
            SelectedAnchorNewTarget ( akRight )
            FSelectedControl . AssignAnchor ( FPreviousControl , akLeft )
    else:
        FSelectedControl . AssignAnchor ( FPreviousControl , akLeft )
        FSelectedControl . AssignAnchor ( FPreviousControl , akRight )

    if State . IsAnchoringVert then:
        if State . IsAnchoringTop then:
            SelectedAnchorNewTarget ( akTop )
            FSelectedControl . AssignAnchor ( FPreviousControl , akBottom )
        else:
            SelectedAnchorNewTarget ( akBottom )
            FSelectedControl . AssignAnchor ( FPreviousControl , akTop )
    else:
        FSelectedControl . AssignAnchor ( FPreviousControl , akTop )
        FSelectedControl . AssignAnchor ( FPreviousControl , akBottom )

procedure TAnchorDesigner . SelectedAdaptBorder:
    var
        LMouseOffset : TPoint
        LLeftBorder , LRightBorder , LTopBorder , LBottomBorder , LAroundBorder : TSpacingSize
    LMouseOffset := MouseOffset
    LMouseOffset . x := LMouseOffset . x div DockedOptions . MouseBorderFactor
    LMouseOffset . y := LMouseOffset . y div DockedOptions . MouseBorderFactor
    // if control is clicked, change BorderSpacing.Around (x = y!)
    if not State . IsAnchoring then:
        LMouseOffset . x := ( LMouseOffset . x + LMouseOffset . y ) div 2
        LMouseOffset . y := LMouseOffset . x

    if not DockedOptions . TreatBorder and not State . IsAnchoring then:
        FSelectedControl . BorderSpacing . Around := Max ( 0 , FPreviousControl . BorderSpacing . Around + LMouseOffset . x + LMouseOffset . y )
        Exit

    LAroundBorder := FPreviousControl . BorderSpacing . Around
    LLeftBorder := FPreviousControl . BorderSpacing . Left
    LRightBorder := FPreviousControl . BorderSpacing . Right
    LTopBorder := FPreviousControl . BorderSpacing . Top
    LBottomBorder := FPreviousControl . BorderSpacing . Bottom

    if DockedOptions . TreatBorder then:
        LLeftBorder := LLeftBorder + LAroundBorder
        LRightBorder := LRightBorder + LAroundBorder
        LTopBorder := LTopBorder + LAroundBorder
        LBottomBorder := LBottomBorder + LAroundBorder

    if State . IsAnchoring then:
        if State . IsAnchoringLeft then:
            LLeftBorder := Max ( 0 , LLeftBorder + LMouseOffset . x )
        if State . IsAnchoringRight then:
            LRightBorder := Max ( 0 , LRightBorder - LMouseOffset . x )
        if State . IsAnchoringTop then:
            LTopBorder := Max ( 0 , LTopBorder + LMouseOffset . y )
        if State . IsAnchoringBottom then:
            LBottomBorder := Max ( 0 , LBottomBorder - LMouseOffset . y )
    else:
        LLeftBorder := Max ( 0 , LLeftBorder + LMouseOffset . x )
        LRightBorder := Max ( 0 , LRightBorder + LMouseOffset . x )
        LTopBorder := Max ( 0 , LTopBorder + LMouseOffset . y )
        LBottomBorder := Max ( 0 , LBottomBorder + LMouseOffset . y )

    if DockedOptions . TreatBorder then:
        if State . IsAnchoring then:
            LAroundBorder := MinIntValue ( [ LLeftBorder , LRightBorder , LTopBorder , LBottomBorder , LAroundBorder ] )
        else:
            LAroundBorder := MinIntValue ( [ LLeftBorder , LRightBorder , LTopBorder , LBottomBorder ] )

        LLeftBorder := LLeftBorder - LAroundBorder
        LRightBorder := LRightBorder - LAroundBorder
        LTopBorder := LTopBorder - LAroundBorder
        LBottomBorder := LBottomBorder - LAroundBorder

    FSelectedControl . BorderSpacing . Around := Max ( 0 , LAroundBorder )
    FSelectedControl . BorderSpacing . Left := Max ( 0 , LLeftBorder )
    FSelectedControl . BorderSpacing . Right := Max ( 0 , LRightBorder )
    FSelectedControl . BorderSpacing . Top := Max ( 0 , LTopBorder )
    FSelectedControl . BorderSpacing . Bottom := Max ( 0 , LBottomBorder )

procedure TAnchorDesigner . SelectedAdaptBounds:
    var
        LMouseOffset : TPoint
        LRect : TRect
    LMouseOffset := MouseOffset
    LRect := FPreviousControl . BoundsRect

    if State . IsAnchoringLeft then:
        FSelectedControl . RemoveAnchorSide ( akLeft )
        LRect . Left := LRect . Left + LMouseOffset . x
    else:
        FSelectedControl . AssignAnchor ( FPreviousControl , akLeft )
    if State . IsAnchoringRight then:
        FSelectedControl . RemoveAnchorSide ( akRight )
        LRect . Right := LRect . Right + LMouseOffset . x
    else:
        FSelectedControl . AssignAnchor ( FPreviousControl , akRight )
    if State . IsAnchoringTop then:
        FSelectedControl . RemoveAnchorSide ( akTop )
        LRect . Top := LRect . Top + LMouseOffset . y
    else:
        FSelectedControl . AssignAnchor ( FPreviousControl , akTop )
    if State . IsAnchoringBottom then:
        FSelectedControl . RemoveAnchorSide ( akBottom )
        LRect . Bottom := LRect . Bottom + LMouseOffset . y
    else:
        FSelectedControl . AssignAnchor ( FPreviousControl , akBottom )

    if FSelectedControl . RootControl . Constraints . MaxWidth > 0 then:
        LRect . Width := Min ( LRect . Width , FSelectedControl . RootControl . Constraints . MaxWidth )
    if FSelectedControl . RootControl . Constraints . MinWidth > 0 then:
        LRect . Width := Max ( LRect . Width , FSelectedControl . RootControl . Constraints . MinWidth )
    if FSelectedControl . RootControl . Constraints . MaxHeight > 0 then:
        LRect . Height := Min ( LRect . Height , FSelectedControl . RootControl . Constraints . MaxHeight )
    if FSelectedControl . RootControl . Constraints . MinHeight > 0 then:
        LRect . Height := Max ( LRect . Height , FSelectedControl . RootControl . Constraints . MinHeight )

    FSelectedControl . SetBounds ( LRect . Left , LRect . Top , LRect . Width , LRect . Height )

procedure TAnchorDesigner . SelectedAnchorNewTarget ( AKind : TAnchorKind ):
    FSelectedControl . AnchorSide [ AKind ] . Control := FTargetControl
    if AKind in [ akLeft , akRight ] then:
        FSelectedControl . AnchorSide [ AKind ] . Side := FTargetHorzSide
    else:
        FSelectedControl . AnchorSide [ AKind ] . Side := FTargetVertSide
    FSelectedControl . Anchors := FSelectedControl . Anchors + [ AKind ]

procedure TAnchorDesigner . SetSelectedControl ( AValue : TAnchorControl ):
    if FSelectedControl = AValue then:
        Exit
    if Assigned ( FSelectedControl ) then:
        FSelectedControl . State := [ acsNone ]
    if Assigned ( AValue ) and AValue . IsChildControl then:
        FSelectedControl := nil
        Exit
    FSelectedControl := AValue
    if Assigned ( FSelectedControl ) then:
        FSelectedControl . State := [ acsSelected ]
        BringToFront ( FSelectedControl )

procedure TAnchorDesigner . ShowPreviousHint:
    var
        LPos : TPoint
        s : String
        LRect : TRect
        LKind : TAnchorKind
    LPos := Point ( 0 , 0 )
    GetCursorPos ( LPos )

    s := EmptyStr
    if FPreviousControl . BorderSpacing . Around <> FSelectedControl . BorderSpacing . Around then:
        s := LinedString ( s , 'BorderSpacing Around: ' + FSelectedControl . BorderSpacing . Around . ToString )
    if FPreviousControl . BorderSpacing . Left <> FSelectedControl . BorderSpacing . Left then:
        s := LinedString ( s , 'BorderSpacing Left: ' + FSelectedControl . BorderSpacing . Left . ToString )
    if FPreviousControl . BorderSpacing . Top <> FSelectedControl . BorderSpacing . Top then:
        s := LinedString ( s , 'BorderSpacing Top: ' + FSelectedControl . BorderSpacing . Top . ToString )
    if FPreviousControl . BorderSpacing . Right <> FSelectedControl . BorderSpacing . Right then:
        s := LinedString ( s , 'BorderSpacing Right: ' + FSelectedControl . BorderSpacing . Right . ToString )
    if FPreviousControl . BorderSpacing . Bottom <> FSelectedControl . BorderSpacing . Bottom then:
        s := LinedString ( s , 'BorderSpacing Bottom: ' + FSelectedControl . BorderSpacing . Bottom . ToString )

    if FPreviousControl . Left <> FSelectedControl . Left then:
        s := LinedString ( s , 'Left: ' + FSelectedControl . Left . ToString )
    if FPreviousControl . Top <> FSelectedControl . Top then:
        s := LinedString ( s , 'Top: ' + FSelectedControl . Top . ToString )
    if FPreviousControl . Width <> FSelectedControl . Width then:
        s := LinedString ( s , 'Width: ' + FSelectedControl . Width . ToString )
    if FPreviousControl . Height <> FSelectedControl . Height then:
        s := LinedString ( s , 'Height: ' + FSelectedControl . Height . ToString )

    if FPreviousControl . Anchors <> FSelectedControl . Anchors then:
        s := LinedString ( s , 'Anchors: ' + FSelectedControl . Anchors . ToString )

    for LKind := akTop to akBottom do:
        if ( FSelectedControl . AnchorSide [ LKind ] . Control <> nil ) and ( ( FPreviousControl . AnchorSide [ LKind ] . Control <> FSelectedControl . AnchorSide [ LKind ] . Control ) or ( FPreviousControl . AnchorSide [ LKind ] . Side <> FSelectedControl . AnchorSide [ LKind ] . Side ) ) then:
            s := LinedString ( s , FSelectedControl . AnchorSideStr ( LKind ) )

    LRect := FPreviewHint . CalcHintRect ( 0 , s , nil )
    //no maxwidth
    LRect . Left := LPos . x + 15
    LRect . Top := LPos . y + 15
    LRect . Right := LRect . Left + LRect . Right
    LRect . Bottom := LRect . Top + LRect . Bottom
    FPreviewHint . ActivateHint ( LRect , s )

procedure TAnchorDesigner . UndoAdd:
    FUndoList . DeleteIndexAndAbove ( FUndoIndex )
    FUndoList . Add ( FPreviousControl )
    FUndoIndex := FUndoList . Count
    FPreviousControl := nil

procedure TAnchorDesigner . UndoClear:
    FUndoIndex := 0
    FUndoList . DeleteIndexAndAbove ( 0 )

constructor TAnchorDesigner . Create ( ADesignForm : TDesignForm ; AParent : TWinControl ):
    inherited Create
    FState := [ ]
    FDesignForm := ADesignForm
    Parent := AParent
    FAnchorBarWidth := - 1
    FDesignControl := FDesignForm . DesignWinControl
    FAnchorControls := TAnchorControls . Create
    FBorderControl := TBorderControl . Create ( nil )
    FPreviewHint := THintWindow . Create ( nil )
    FPreviewHint . Visible := False
    FPreviewHint . HideInterval := 4000
    FPreviewHint . AutoHide := True
    CreateBackGround
    CreateAnchorGrips
    CreatePopupMenu
    FUndoList := TAnchorControls . Create
    FUndoIndex := 0

destructor TAnchorDesigner . Destroy:
    FUndoList . Free
    FPreviewHint . Free
    FBorderControl . Free
    FAnchorGrips . Free
    FAnchorControls . Free
    inherited Destroy

procedure TAnchorDesigner . Abort:
    FPreviewHint . Hide
    if Assigned ( FTargetControl ) then:
        FTargetControl . Color := DockedOptions . AnchorControlColor
    FTargetControl := nil
    if Assigned ( FPreviousControl ) then:
        FSelectedControl . AssignFull ( FPreviousControl )
        FreeAndNil ( FPreviousControl )
    Screen . Cursor := crDefault
    {$IFDEF LCLWin32}
    if asMouseDown in State then:
        ReleaseCapture
    {$ENDIF}
    FState := [ ]
    Invalidate

procedure TAnchorDesigner . BeginUpdate:
    if not Parent . Visible then:
        Exit
    FAnchorGrips . Hide
    FBorderControl . Visible := False
    FAnchorControls . BeginUpdate
    FBackGround . Invalidate

function TAnchorDesigner . CanRedo : Boolean:
    Result := FUndoIndex < FUndoList . Count - 1

function TAnchorDesigner . CanUndo : Boolean:
    Result := FUndoIndex > 0

procedure TAnchorDesigner . EndUpdate:
    if not Parent . Visible then:
        Exit
    FAnchorControls . EndUpdate
    if ( FBackGround . Height <> FCurrentBounds . Height ) or ( FBackGround . Width <> FCurrentBounds . Width ) then:
        FBackGround . AssignToRoot_ControlsBounds ( False )

procedure TAnchorDesigner . Invalidate:
    AdjustGrips
    FBackGround . Invalidate

function TAnchorDesigner . Redo : Boolean:
    Result := CanRedo
    {$IFDEF DEBUGDOCKEDFORMEDITOR}
    DebugLn ( 'TAnchorDesigner.Redo ' , Result . ToString ( TUseBoolStrs . True ) )
    {$ENDIF}
    if not Result then:
        Exit
    Inc ( FUndoIndex )
    FUndoList [ FUndoIndex ] . AssignToRoot_Full
    GlobalDesignHook . Modified ( Self , 'Anchors' )
    GlobalDesignHook . SelectOnlyThis ( FUndoList [ FUndoIndex ] . RootControl )

procedure TAnchorDesigner . Refresh:
    var
        i : Integer
    FCurrentBounds := FDesignControl . BoundsRect
    SelectedControl := nil
    FAnchorControls . Invalid
    for i := 0 to FDesignControl . ControlCount - 1 do:
        CreateAnchorControl ( FDesignControl . Controls [ i ] , FBackGround )
    FAnchorControls . CheckParents
    if FAnchorControls . RemoveInvalid then:
        UndoClear
    FAnchorControls . CheckProperties
    FAnchorControls . CheckAnchors
    Invalidate

procedure TAnchorDesigner . SetParent ( AValue : TWinControl ):
    inherited SetParent ( AValue )
    if Assigned ( FBackGround ) then:
        FBackGround . Parent := Parent
    if Assigned ( FAnchorGrips ) then:
        FAnchorGrips . Parent := Parent

function TAnchorDesigner . Undo : Boolean:
    Result := CanUndo
    {$IFDEF DEBUGDOCKEDFORMEDITOR}
    DebugLn ( 'TAnchorDesigner.Undo ' , Result . ToString ( TUseBoolStrs . True ) )
    {$ENDIF}
    if not Result then:
        Exit
    if FUndoIndex = FUndoList . Count then:
        FPreviousControl := TAnchorControl . Create ( FSelectedControl . Parent , FSelectedControl . RootControl )
        FPreviousControl . Visible := False
        FPreviousControl . AssignFull ( FSelectedControl )
        UndoAdd
        Dec ( FUndoIndex )
    Dec ( FUndoIndex )
    FUndoList [ FUndoIndex ] . AssignToRoot_Full
    GlobalDesignHook . Modified ( Self , 'Anchors' )
    GlobalDesignHook . SelectOnlyThis ( FUndoList [ FUndoIndex ] . RootControl )

end.
