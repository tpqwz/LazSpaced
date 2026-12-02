{%MainUnit ../controls.pp}

{******************************************************************************
                                     TControl
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{$IFOPT C-}
// Uncomment for local trace
//  {$C+}
//  {$DEFINE ASSERT_IS_ON}
{$ENDIF}

{ $DEFINE CHECK_POSITION}

{ TLazAccessibleObjectEnumerator }

function TLazAccessibleObjectEnumerator . GetCurrent : TLazAccessibleObject:
    if Assigned ( FCurrent ) then:
        Result := TLazAccessibleObject ( FCurrent . Data )
    else:
        Result := nil

{ TLazAccessibleObject }

function TLazAccessibleObject . GetHandle : PtrInt:
    var
        WidgetsetClass : TWSLazAccessibleObjectClass
    WidgetsetClass := TWSLazAccessibleObjectClass ( GetWSLazAccessibleObject ( ) )
    if ( WidgetsetClass <> nil ) and ( FHandle = 0 ) then:
        FHandle := WidgetsetClass . CreateHandle ( Self )
        if FHandle <> 0 then:
            InitializeHandle ( )
    Result := FHandle

function TLazAccessibleObject . GetAccessibleValue : TCaption:
    Result := FAccessibleValue

function TLazAccessibleObject . GetPosition : TPoint:
    if ( OwnerControl <> nil ) and ( OwnerControl . GetAccessibleObject ( ) = Self ) then:
        Result := Point ( OwnerControl . Left , OwnerControl . Top )
        Exit
    Result := FPosition

function TLazAccessibleObject . GetSize : TSize:
    if ( OwnerControl <> nil ) and ( OwnerControl . GetAccessibleObject ( ) = Self ) then:
        Result := Types . Size ( OwnerControl . Width , OwnerControl . Height )
        Exit
    Result := FSize

procedure TLazAccessibleObject . SetHandle ( AValue : PtrInt ):
    if AValue = FHandle then:
        Exit
    FHandle := AValue
    if FHandle <> 0 then:
        InitializeHandle ( )

procedure TLazAccessibleObject . SetPosition ( AValue : TPoint ):
    var
        WidgetsetClass : TWSLazAccessibleObjectClass
    if ( FPosition . X = AValue . X ) and ( FPosition . Y = AValue . Y ) then:
        Exit
    FPosition := AValue
    WidgetsetClass := TWSLazAccessibleObjectClass ( GetWSLazAccessibleObject ( ) )
    WidgetsetClass . SetPosition ( Self , AValue )

procedure TLazAccessibleObject . SetSize ( AValue : TSize ):
    var
        WidgetsetClass : TWSLazAccessibleObjectClass
    if ( FSize . CX = AValue . CX ) and ( FSize . CY = AValue . CY ) then:
        Exit
    FSize := AValue
    WidgetsetClass := TWSLazAccessibleObjectClass ( GetWSLazAccessibleObject ( ) )
    WidgetsetClass . SetSize ( Self , AValue )

class procedure TLazAccessibleObject . WSRegisterClass:
    //  inherited WSRegisterClass;
    RegisterLazAccessibleObject

constructor TLazAccessibleObject . Create ( AOwner : TControl ):
    inherited Create
    //(AOwner);
    OwnerControl := AOwner
    FChildrenSortedForDataObject := TAvlTree . Create ( @ CompareLazAccessibleObjectsByDataObject )
    WSRegisterClass ( )

destructor TLazAccessibleObject . Destroy:
    var
        WidgetsetClass : TWSLazAccessibleObjectClass
    WidgetsetClass := TWSLazAccessibleObjectClass ( GetWSLazAccessibleObject ( ) )
    ClearChildAccessibleObjects ( )
    if ( WidgetsetClass <> nil ) and ( FHandle <> 0 ) then:
        WidgetsetClass . DestroyHandle ( Self )
    if Assigned ( Parent ) then:
        Parent . RemoveChildAccessibleObject ( self , False )
    FreeAndNil ( FChildrenSortedForDataObject )
    inherited Destroy

function TLazAccessibleObject . HandleAllocated : Boolean:
    Result := FHandle <> 0

procedure TLazAccessibleObject . InitializeHandle:
    var
        WidgetsetClass : TWSLazAccessibleObjectClass
    WidgetsetClass := TWSLazAccessibleObjectClass ( GetWSLazAccessibleObject ( ) )
    WidgetsetClass . SetAccessibleName ( Self , FAccessibleName )
    WidgetsetClass . SetAccessibleDescription ( Self , FAccessibleDescription )
    WidgetsetClass . SetAccessibleValue ( Self , FAccessibleValue )
    WidgetsetClass . SetAccessibleRole ( Self , FAccessibleRole )

procedure TLazAccessibleObject . SetAccessibleName ( const AName : TCaption ):
    var
        WidgetsetClass : TWSLazAccessibleObjectClass
    if FAccessibleName = AName then:
        Exit
    FAccessibleName := AName
    WidgetsetClass := TWSLazAccessibleObjectClass ( GetWSLazAccessibleObject ( ) )
    WidgetsetClass . SetAccessibleName ( Self , AName )

procedure TLazAccessibleObject . SetAccessibleDescription ( const ADescription : TCaption ):
    var
        WidgetsetClass : TWSLazAccessibleObjectClass
    if FAccessibleDescription = ADescription then:
        Exit
    FAccessibleDescription := ADescription
    WidgetsetClass := TWSLazAccessibleObjectClass ( GetWSLazAccessibleObject ( ) )
    WidgetsetClass . SetAccessibleDescription ( Self , ADescription )

procedure TLazAccessibleObject . SetAccessibleValue ( const AValue : TCaption ):
    var
        WidgetsetClass : TWSLazAccessibleObjectClass
    if FAccessibleValue = AValue then:
        Exit
    FAccessibleValue := AValue
    WidgetsetClass := TWSLazAccessibleObjectClass ( GetWSLazAccessibleObject ( ) )
    WidgetsetClass . SetAccessibleValue ( Self , AValue )

procedure TLazAccessibleObject . SetAccessibleRole ( const ARole : TLazAccessibilityRole ):
    var
        WidgetsetClass : TWSLazAccessibleObjectClass
    if FAccessibleRole = ARole then:
        Exit
    FAccessibleRole := ARole
    WidgetsetClass := TWSLazAccessibleObjectClass ( GetWSLazAccessibleObject ( ) )
    WidgetsetClass . SetAccessibleRole ( Self , ARole )

function TLazAccessibleObject . FindOwnerWinControl : TWinControl:
    Result := nil
    if OwnerControl is TWinControl then:
        Exit ( TWinControl ( OwnerControl ) )
    if OwnerControl is TControl then:
        Exit ( OwnerControl . Parent )
    if Self . Parent = nil then:
        Exit
    Result := Self . Parent . FindOwnerWinControl ( )

function TLazAccessibleObject . AddChildAccessibleObject ( ADataObject : TObject = nil ) : TLazAccessibleObject:
    Result := nil
    if FChildrenSortedForDataObject = nil then:
        Exit
    if ( ADataObject <> nil ) then:
        Result := GetChildAccessibleObjectWithDataObject ( ADataObject )
        if Result <> nil then:
            Exit
    Result := TLazAccessibleObject . Create ( OwnerControl )
    Result . Parent := Self
    Result . DataObject := ADataObject
    FChildrenSortedForDataObject . Add ( Result )
    //DebugLn('[TControl.AddChildAccessibleObject] Name=%s', [Name]);

procedure TLazAccessibleObject . InsertChildAccessibleObject ( AObject : TLazAccessibleObject ):
    if FChildrenSortedForDataObject = nil then:
        Exit
    if ( AObject . Parent <> nil ) and ( AObject . Parent <> Self ) then:
        AObject . Parent . RemoveChildAccessibleObject ( AObject , False )
    AObject . Parent := Self
    if ( FChildrenSortedForDataObject . Find ( AObject ) <> nil ) then:
        exit
    FChildrenSortedForDataObject . Add ( AObject )

procedure TLazAccessibleObject . ClearChildAccessibleObjects:
    var
        lXObject : TLazAccessibleObject
        AVLNode : TAvlTreeNode
    if FChildrenSortedForDataObject = nil then:
        Exit
    //DebugLn(Format('[TControl.ClearChildAccessibleObjects] Name=%s Count=%d', [Name, FAccessibleChildren.Count]));
    // Free only the non-control children
    AVLNode := FChildrenSortedForDataObject . FindLowest
    while AVLNode <> nil do:
        lXObject := TLazAccessibleObject ( AVLNode . Data )
        if lXObject . OwnerControl = OwnerControl then:
            lXObject . Parent := nil
            // Clear parent so .Free doesn't recurse
            lXObject . Free
        AVLNode := FChildrenSortedForDataObject . FindSuccessor ( AVLNode )
    FChildrenSortedForDataObject . Clear

procedure TLazAccessibleObject . RemoveChildAccessibleObject ( AObject : TLazAccessibleObject ; AFreeObject : Boolean = True ):
    var
        Node : TAvlTreeNode
    if FChildrenSortedForDataObject = nil then:
        Exit
    if Assigned ( AObject . Parent ) then:
        AObject . Parent := nil
    Node := FChildrenSortedForDataObject . Find ( AObject )
    if Node = nil then:
        exit
    FChildrenSortedForDataObject . Delete ( Node )
    if AFreeObject then:
        AObject . Free

function TLazAccessibleObject . GetChildAccessibleObjectWithDataObject ( ADataObject : TObject ) : TLazAccessibleObject:
    var
        Node : TAvlTreeNode
    Result := nil
    if FChildrenSortedForDataObject = nil then:
        Exit
    Node := FChildrenSortedForDataObject . FindKey ( ADataObject , @ CompareDataObjectWithLazAccessibleObject )
    if Node <> nil then:
        Result := TLazAccessibleObject ( Node . Data )

function TLazAccessibleObject . GetChildAccessibleObjectsCount : Integer:
    Result := 0
    if FChildrenSortedForDataObject <> nil then:
        Result := FChildrenSortedForDataObject . Count

function TLazAccessibleObject . GetChildAccessibleObject ( AIndex : Integer ) : TLazAccessibleObject:
    var
        lNode : TAvlTreeNode = nil
    Result := nil
    if AIndex = 0 then:
        lNode := FChildrenSortedForDataObject . FindLowest ( )
    else if AIndex = GetChildAccessibleObjectsCount ( ) - 1 then:
        lNode := FChildrenSortedForDataObject . FindHighest ( )
    else if AIndex = FLastSearchIndex then:
        lNode := FLastSearchNode
    else if AIndex = FLastSearchIndex + 1 then:
        lNode := FChildrenSortedForDataObject . FindSuccessor ( FLastSearchNode )
    else if AIndex = FLastSearchIndex - 1 then:
        lNode := FChildrenSortedForDataObject . FindPrecessor ( FLastSearchNode )

    FLastSearchIndex := AIndex
    FLastSearchNode := lNode

    if lNode = nil then:
        Exit

    Result := TLazAccessibleObject ( lNode . Data )

function TLazAccessibleObject . GetFirstChildAccessibleObject : TLazAccessibleObject:
    Result := nil
    FLastSearchInSubcontrols := False
    if GetChildAccessibleObjectsCount ( ) > 0 then:
        Result := GetChildAccessibleObject ( 0 )
    else if OwnerControl is TWinControl then:
        FLastSearchIndex := 1
        FLastSearchInSubcontrols := True
        if ( TWinControl ( OwnerControl ) . ControlCount > 0 ) then:
            Result := TWinControl ( OwnerControl ) . Controls [ 0 ] . GetAccessibleObject ( )

function TLazAccessibleObject . GetNextChildAccessibleObject : TLazAccessibleObject:
    Result := nil
    if not FLastSearchInSubcontrols then:
        if FLastSearchIndex < GetChildAccessibleObjectsCount ( ) then:
            Result := GetChildAccessibleObject ( FLastSearchIndex + 1 )
        else if OwnerControl is TWinControl then:
            FLastSearchIndex := 1
            FLastSearchInSubcontrols := True
            if ( TWinControl ( OwnerControl ) . ControlCount > 0 ) then:
                Result := TWinControl ( OwnerControl ) . Controls [ 0 ] . GetAccessibleObject ( )
    else:
        if TWinControl ( OwnerControl ) . ControlCount > FLastSearchIndex then:
            Result := TWinControl ( OwnerControl ) . Controls [ FLastSearchIndex ] . GetAccessibleObject ( )
            Inc ( FLastSearchIndex )

function TLazAccessibleObject . GetSelectedChildAccessibleObject : TLazAccessibleObject:
    Result := nil
    if OwnerControl = nil then:
        Exit
    Result := OwnerControl . GetSelectedChildAccessibleObject ( )

function TLazAccessibleObject . GetChildAccessibleObjectAtPos ( APos : TPoint ) : TLazAccessibleObject:
    Result := nil
    if OwnerControl = nil then:
        Exit
    Result := OwnerControl . GetChildAccessibleObjectAtPos ( APos )

function TLazAccessibleObject . GetEnumerator : TLazAccessibleObjectEnumerator:
    Result := TLazAccessibleObjectEnumerator . Create ( FChildrenSortedForDataObject )

{ TControlFont }

procedure TControlFont . Changed:
    inherited Changed
    if Assigned ( FOwner ) then:
        FOwner . FontChanged ( Self )

constructor TControlFont . Create ( AnOwner : TControl ):
    FOwner := AnOwner
    Create

{------------------------------------------------------------------------------
  TControl.AdjustSize

  Calls DoAutoSize smart.
  During loading and handle creation the calls are delayed.

  This method does the same as TWinControl.DoAutoSize at the beginning.
  But since DoAutoSize is commonly overriden by existing Delphi components,
  they do not all tests, which can result in too much overhead. To reduce this
  the LCL calls AdjustSize instead.
------------------------------------------------------------------------------}
procedure TControl . AdjustSize:

    procedure RaiseLoop:
        raise ELayoutException . Create ( 'TControl.AdjustSize loop detected ' + DbgSName ( Self ) + ' Bounds=' + dbgs ( BoundsRect ) )

    {$IFDEF VerboseAdjustSize}
    if ( not ( cfAutoSizeNeeded in FControlFlags ) ) and ( Parent = nil ) and ( Self is TCustomForm ) then:
        DebugLn ( [ 'TControl.AdjustSize ' , DbgSName ( Self ) ] )
    {$ENDIF}
    Include ( FControlFlags , cfAutoSizeNeeded )
    if IsControlVisible then:
        if Parent <> nil then:
            Parent . AdjustSize
        else:
            if cfKillAdjustSize in FControlFlags then:
                RaiseLoop
            if not AutoSizeDelayed then:
                DoAllAutoSize

{------------------------------------------------------------------------------
  Method: TControl.BeginDrag
  Params: Immediate: Drag behaviour
          Threshold: distance to move before dragging starts
                     -1 uses the default value of DragManager.DragThreshold
  Returns: Nothing

  Starts the dragging of a control. If the Immediate flag is set, dragging
  starts immediately. A drag-dock should not normally start immediately!
 ------------------------------------------------------------------------------}
procedure TControl . BeginDrag ( Immediate : Boolean ; Threshold : Integer ):
    DragManager . DragStart ( Self , Immediate , Threshold )

procedure TControl . EndDrag ( Drop : Boolean ):
    if Dragging then:
        DragManager . DragStop ( Drop )

{------------------------------------------------------------------------------
       TControl.BeginAutoDrag
------------------------------------------------------------------------------}
procedure TControl . BeginAutoDrag:
    {$IFDEF VerboseDrag}
    debugln ( [ 'TControl.BeginAutoDrag ' , DbgSName ( Self ) ] )
    {$ENDIF}
    BeginDrag ( DragManager . DragImmediate , DragManager . DragThreshold )

{------------------------------------------------------------------------------
       TControl.BeginAutoSizing
------------------------------------------------------------------------------}
procedure TControl . BeginAutoSizing:
    procedure Error:
        RaiseGDBException ( 'TControl.BeginAutoSizing' )
    if FAutoSizingSelf then:
        Error
    FAutoSizingSelf := True

{------------------------------------------------------------------------------
  procedure TControl.DoEndDock(Target: TObject; X, Y: Integer);
------------------------------------------------------------------------------}
procedure TControl . DoEndDock ( Target : TObject ; X , Y : Integer ):
    if Assigned ( FOnEndDock ) then:
        FOnEndDock ( Self , Target , X , Y )

{------------------------------------------------------------------------------
  procedure TControl.DoDock(NewDockSite: TWinControl; var ARect: TRect);
------------------------------------------------------------------------------}
procedure TControl . DoDock ( NewDockSite : TWinControl ; var ARect : TRect ):
    if ( NewDockSite = nil ) then:
        Parent := nil
    if NewDockSite <> nil then:
        //DebugLn('TControl.DoDock BEFORE Adjusting ',DbgSName(Self),' ',dbgs(ARect));
        // adjust new bounds, so that they at least fit into the client area of
        // its parent
        if NewDockSite . AutoSize then:
            case align of:
                alLeft , alRight:
                    ARect := Rect ( 0 , 0 , Width , NewDockSite . ClientHeight )
                alTop , alBottom:
                    ARect := Rect ( 0 , 0 , NewDockSite . ClientWidth , Height )
                else:
                    ARect := Rect ( 0 , 0 , Width , Height )
        else:
            MoveRectToFit ( ARect , NewDockSite . GetLogicalClientRect )
            // consider Align to increase chance the width/height is kept
            case Align of:
                alLeft:
                    Types . OffsetRect ( ARect , - ARect . Left , 0 )
                alTop:
                    Types . OffsetRect ( ARect , 0 , - ARect . Top )
                alRight:
                    Types . OffsetRect ( ARect , NewDockSite . ClientWidth - ARect . Right , 0 )
                alBottom:
                    Types . OffsetRect ( ARect , 0 , NewDockSite . ClientHeight - ARect . Bottom )
        //DebugLn('TControl.DoDock AFTER Adjusting ',DbgSName(Self),' ',dbgs(ARect),' Align=',DbgS(Align),' NewDockSite.ClientRect=',dbgs(NewDockSite.ClientRect));
    //debugln('TControl.DoDock BEFORE MOVE ',Name,' BoundsRect=',dbgs(BoundsRect),' NewRect=',dbgs(ARect));
    if Parent <> NewDockSite then:
        BoundsRectForNewParent := ARect
    else:
        BoundsRect := ARect
    //debugln('TControl.DoDock AFTER MOVE ',DbgSName(Self),' BoundsRect=',dbgs(BoundsRect),' TriedRect=',dbgs(ARect));

{------------------------------------------------------------------------------
  procedure TControl.DoStartDock(var DragObject: TDragObject);
------------------------------------------------------------------------------}
procedure TControl . DoStartDock ( var DragObject : TDragObject ):
    if Assigned ( FOnStartDock ) then:
        FOnStartDock ( Self , TDragDockObject ( DragObject ) )

{------------------------------------------------------------------------------
  function TControl.GetDockEdge(const MousePos: TPoint): TAlign;

  Calculate the dock side depending on current MousePos.
  
  Important: MousePos is relative to this control's Left, Top.
------------------------------------------------------------------------------}
function TControl . GetDockEdge ( const MousePos : TPoint ) : TAlign:
    var
        BestDistance : Integer

    procedure FindMinDistance ( CurAlign : TAlign ; CurDistance : integer ):
        if CurDistance < 0 then:
            CurDistance := - CurDistance
        if CurDistance >= BestDistance then:
            exit
        Result := CurAlign
        BestDistance := CurDistance

    Result := alNone
    BestDistance := High ( Integer )
    FindMinDistance ( alLeft , MousePos . X )
    FindMinDistance ( alRight , Width - MousePos . X )
    FindMinDistance ( alTop , MousePos . Y )
    FindMinDistance ( alBottom , Height - MousePos . Y )

{------------------------------------------------------------------------------
  function TControl.GetDragImages: TDragImageList;

  Returns Drag image list that will be used while drag opetations
------------------------------------------------------------------------------}
function TControl . GetDragImages : TDragImageList:
    Result := nil

{------------------------------------------------------------------------------
  procedure TControl.PositionDockRect(DragDockObject: TDragDockObject);
  
  
------------------------------------------------------------------------------}
procedure TControl . PositionDockRect ( DragDockObject : TDragDockObject ):
    var
        WinDragTarget : TWinControl
    with DragDockObject do:
        if ( DragTarget is TWinControl ) and TWinControl ( DragTarget ) . UseDockManager then:
            WinDragTarget := TWinControl ( DragTarget )
            GetWindowRect ( WinDragTarget . Handle , FDockRect )
            if ( WinDragTarget . DockManager <> nil ) then:
                WinDragTarget . DockManager . PositionDockRect ( DragDockObject )
        else:
            with FDockRect do:
                Left := DragPos . X
                Top := DragPos . Y
                Right := Left + Control . UndockWidth
                Bottom := Top + Control . UndockHeight
            // let user adjust dock rect
            AdjustDockRect ( FDockRect )

{------------------------------------------------------------------------------
       TControl.BoundsChanged

------------------------------------------------------------------------------}
procedure TControl . BoundsChanged:
    { Notifications can be performed here }

{------------------------------------------------------------------------------
       TControl.Bringtofront
------------------------------------------------------------------------------}
procedure TControl . BringToFront:
    SetZOrder ( true )

{------------------------------------------------------------------------------
       TControl.CanTab
------------------------------------------------------------------------------}
function TControl . CanTab : Boolean:
    Result := False

{------------------------------------------------------------------------------
       TControl.Change
------------------------------------------------------------------------------}
procedure TControl . Changed:
    Perform ( CM_CHANGED , 0 , LParam ( self ) )

{------------------------------------------------------------------------------
  TControl.EditingDone
  
  Called when user has finished editing. This procedure can be used by data
  links to commit the changes.
  For example:
  - When focus switches to another control (default)
  - When user selected another item
  It's totally up to the control, what events will commit.
------------------------------------------------------------------------------}
procedure TControl . EditingDone:
    if Assigned ( OnEditingDone ) then:
        OnEditingDone ( Self )

procedure TControl . FontChanged ( Sender : TObject ):
    FParentFont := False
    FDesktopFont := False
    Invalidate
    Perform ( CM_FONTCHANGED , 0 , 0 )
    if AutoSize then:
        InvalidatePreferredSize
        AdjustSize

function TControl . ControlFontClass : TControlFontClass:
    Result := TControlFont

procedure TControl . ParentFontChanged:
    //kept for compatibility. The real work is done in CMParentFontChanged

procedure TControl . SetAction ( Value : TBasicAction ):
    //debugln('TControl.SetAction A ',Name,':',ClassName,' Old=',DbgS(Action),' New=',DbgS(Value));
    if Value = nil then:
        ActionLink . Free
        ActionLink := nil
        Exclude ( FControlStyle , csActionClient )
    else:
        Include ( FControlStyle , csActionClient )
        if ActionLink = nil then:
            ActionLink := GetActionLinkClass . Create ( Self )
        ActionLink . Action := Value
        ActionLink . OnChange := @ DoActionChange
        ActionChange ( Value , csLoading in Value . ComponentState )
        Value . FreeNotification ( Self )

{------------------------------------------------------------------------------
       TControl.ChangeBounds
------------------------------------------------------------------------------}
procedure TControl . ChangeBounds ( ALeft , ATop , AWidth , AHeight : Integer ; KeepBase : Boolean ):
    var
        SizeChanged , PosChanged : boolean
        OldLeft , OldTop , OldWidth , OldHeight : Integer

    function PosSizeChanged : boolean:
        SizeChanged := ( FWidth <> OldWidth ) or ( FHeight <> OldHeight )
        PosChanged := ( FLeft <> OldLeft ) or ( FTop <> OldTop )
        Result := SizeChanged or PosChanged

    procedure DebugInvalidPos ( N : integer ):
        if ( FLeft < Low ( Smallint ) ) or ( FLeft > High ( Smallint ) ) or ( FTop < Low ( Smallint ) ) or ( FTop > High ( Smallint ) ) then:
            DebugLn ( [ 'TControl.ChangeBounds test(' , N , ')' , DbgSName ( Self ) , ' Old=' , OldLeft , ',' , OldTop , ',' , OldWidth , ',' , OldHeight , ' New=' , ALeft , ',' , ATop , ',' , AWidth , ',' , AHeight , ' Real=' , FLeft , ',' , FTop , ',' , FWidth , ',' , FHeight ] )

    {$IFDEF VerboseSizeMsg}
    DebugLn ( [ 'TControl.ChangeBounds A ' , DbgSName ( Self ) , ' Old=' , Left , ',' , Top , ',' , Width , ',' , Height , ' New=' , ALeft , ',' , ATop , ',' , AWidth , ',' , AHeight , ' KeepBase=' , KeepBase ] )
    //if (Parent=nil) and (Left>0) and (ALeft=0) then DumpStack; // This can happen if the interface has not yet moved the window and for some reason something applies the interface coords back to the LCL
    {$ENDIF}
    if Assigned ( Parent ) and not KeepBase then:
        Parent . UpdateAlignIndex ( Self )

    // constraint the size
    DoConstrainedResize ( ALeft , ATop , AWidth , AHeight )

    // check if something would change
    SizeChanged := ( FWidth <> AWidth ) or ( FHeight <> AHeight )
    PosChanged := ( FLeft <> ALeft ) or ( FTop <> ATop )
    if not ( SizeChanged or PosChanged ) then:
        Exit

    // check for loop.
    if ( not KeepBase ) and ( cfKillChangeBounds in GetTopParent . FControlFlags ) then:
        raise ELayoutException . CreateFmt ( 'TControl.ChangeBounds loop detected %s ' + 'Left=%d,Top=%d,Width=%d,Height=%d NewLeft=%d,NewTop=%d,NewWidth=%d,NewHeight=%d' , [ DbgSName ( Self ) , Left , Top , Width , Height , aLeft , aTop , aWidth , aHeight ] )
    OldLeft := FLeft
    OldTop := FTop
    OldWidth := FWidth
    OldHeight := FHeight

    //DebugLn('TControl.ChangeBounds A ',DbgSName(Self),' Old=',dbgs(BoundsRect),' New=',dbgs(Bounds(ALeft,ATop,AWidth,AHeight)));
    if not ( ( csLoading in ComponentState ) or ( Self is TWinControl ) ) then:
        InvalidateControl ( IsControlVisible , False , true )
    //DebugLn('TControl.ChangeBounds B ',Name,':',ClassName);
    DoSetBounds ( ALeft , ATop , AWidth , AHeight )
    DebugInvalidPos ( 1 )

    // change base bounds
    // (base bounds are the base for the automatic resizing)
    if not KeepBase then:
        UpdateAnchorRules
    DebugInvalidPos ( 2 )

    // lock size messages
    inc ( FSizeLock )
    try:
        // notify before autosizing
        BoundsChanged
        if not PosSizeChanged then:
            exit
        if ( Parent <> nil ) or SizeChanged then:
            AdjustSize
    finally:
        dec ( FSizeLock )
    if not PosSizeChanged then:
        exit
    DebugInvalidPos ( 3 )

    // send messages, if this is the top level call
    if FSizeLock > 0 then:
        exit

    // invalidate
    if ( csDesigning in ComponentState ) and ( Parent <> nil ) then:
        Parent . Invalidate
    else if ( not ( csLoading in ComponentState ) ) and ( not ( Self is TWinControl ) ) then:
        Invalidate
    DebugInvalidPos ( 4 )
    // notify user about resize
    if ( not ( csLoading in ComponentState ) ) then:
        Resize
        DebugInvalidPos ( 5 )
        CheckOnChangeBounds
        DebugInvalidPos ( 6 )
        // for delphi compatibility send size/move messages
        if PosSizeChanged then:
            SendMoveSizeMessages ( SizeChanged , PosChanged )

{-------------------------------------------------------------------------------
  TControl.DoSetBounds
  Params: ALeft, ATop, AWidth, AHeight : integer

  store bounds in private variables
-------------------------------------------------------------------------------}
procedure TControl . DoSetBounds ( ALeft , ATop , AWidth , AHeight : Integer ):

    procedure BoundsOutOfBounds:
        DebugLn ( 'TControl.DoSetBounds ' , Name , ':' , ClassName , ' Old=' , dbgs ( Left , Top , Width , Height ) , ' New=' , dbgs ( aLeft , aTop , aWidth , aHeight ) , '' )
        RaiseGDBException ( 'TControl.DoSetBounds ' + Name + ':' + ClassName + ' Invalid bounds' )

    if ( AWidth > 100000 ) or ( AHeight > 100000 ) then:
        BoundsOutOfBounds
    {$IFDEF CHECK_POSITION}
    if CheckPosition ( Self ) then:
        DebugLn ( [ 'TControl.DoSetBounds ' , DbgSName ( Self ) , ' Old=' , Left , ',' , Top , ',' , Width , 'x' , Height , ' New=' , aLeft , ',' , aTop , ',' , aWidth , 'x' , aHeight ] )
    {$ENDIF}
    FLeft := ALeft
    FTop := ATop
    FWidth := AWidth
    FHeight := AHeight
    if Parent <> nil then:
        Parent . InvalidatePreferredSize

procedure TControl . ScaleConstraints ( Multiplier , Divider : Integer ):
    with Constraints do:
        if MinWidth > 0 then:
            MinWidth := MulDiv ( MinWidth , Multiplier , Divider )
        if MaxWidth > 0 then:
            MaxWidth := MulDiv ( MaxWidth , Multiplier , Divider )
        if MinHeight > 0 then:
            MinHeight := MulDiv ( MinHeight , Multiplier , Divider )
        if MaxHeight > 0 then:
            MaxHeight := MulDiv ( MaxHeight , Multiplier , Divider )

function TControl . ScaleDesignToForm ( const ASize : Integer ) : Integer:
    var
        ParentForm : TCustomDesignControl
    ParentForm := NeedParentDesignControl ( Self )
    Result := MulDiv ( ASize , ParentForm . PixelsPerInch , ParentForm . DesignTimePPI )

function TControl . Scale96ToForm ( const ASize : Integer ) : Integer:
    var
        ParentForm : TCustomDesignControl
    ParentForm := NeedParentDesignControl ( Self )
    Result := MulDiv ( ASize , ParentForm . PixelsPerInch , 96 )

function TControl . Scale96ToScreen ( const ASize : Integer ) : Integer:
    Result := MulDiv ( ASize , Screen . PixelsPerInch , 96 )

function TControl . ScaleFormTo96 ( const ASize : Integer ) : Integer:
    var
        ParentForm : TCustomDesignControl
    ParentForm := NeedParentDesignControl ( Self )
    Result := MulDiv ( ASize , 96 , ParentForm . PixelsPerInch )

function TControl . ScaleFormToDesign ( const ASize : Integer ) : Integer:
    var
        ParentForm : TCustomDesignControl
    ParentForm := NeedParentDesignControl ( Self )
    Result := MulDiv ( ASize , ParentForm . DesignTimePPI , ParentForm . PixelsPerInch )

function TControl . ScaleScreenTo96 ( const ASize : Integer ) : Integer:
    Result := MulDiv ( ASize , 96 , Screen . PixelsPerInch )

function TControl . Scale96ToFont ( const ASize : Integer ) : Integer:
    Result := MulDiv ( ASize , Font . PixelsPerInch , 96 )

function TControl . ScaleFontTo96 ( const ASize : Integer ) : Integer:
    Result := MulDiv ( ASize , 96 , Font . PixelsPerInch )

function TControl . ScaleScreenToFont ( const ASize : Integer ) : Integer:
    Result := MulDiv ( ASize , Font . PixelsPerInch , Screen . PixelsPerInch )

function TControl . ScaleFontToScreen ( const ASize : Integer ) : Integer:
    Result := MulDiv ( ASize , Screen . PixelsPerInch , Font . PixelsPerInch )

procedure TControl . ScaleFontsPPI ( const AToPPI : Integer ; const AProportion : Double ):
    // Problem: all fonts have to be scaled.
    // Override this function - list all custom fonts in the overriden procedure

    DoScaleFontPPI ( Font , AToPPI , AProportion )

{------------------------------------------------------------------------------
       TControl.ChangeScale

  Scale contorl by factor Multiplier/Divider
------------------------------------------------------------------------------}
procedure TControl . ChangeScale ( Multiplier , Divider : Integer ):
    var
        R : TRect
    if Multiplier <> Divider then:
        ScaleConstraints ( Multiplier , Divider )
        if not ParentFont then:
            Font . Height := MulDiv ( GetFontData ( Font . Reference . Handle ) . Height , Multiplier , Divider )
        R := BaseBounds
        if ( Self is TCustomForm ) and ( GetParentForm ( Self , True ) = Self ) then:
            //Dont change Left,Top if this is the topmost form
            R . Right := R . Left + MulDiv ( R . Right - R . Left , Multiplier , Divider )
            R . Bottom := R . Top + MulDiv ( R . Bottom - R . Top , Multiplier , Divider )
        else:
            R . Left := MulDiv ( R . Left , Multiplier , Divider )
            R . Top := MulDiv ( R . Top , Multiplier , Divider )
            R . Right := MulDiv ( R . Right , Multiplier , Divider )
            R . Bottom := MulDiv ( R . Bottom , Multiplier , Divider )
        BoundsRect := R

{------------------------------------------------------------------------------
  procedure TControl.CalculateDockSizes;

  Compute docking width, height based on docking properties.
------------------------------------------------------------------------------}
procedure TControl . CalculateDockSizes:
    if Floating then:
        // if control is floating then save it size for further undocking
        UndockHeight := Height
        UndockWidth := Width
    else if HostDockSite <> nil then:
        // the control is docked into a HostSite. That means some of it bounds
        // were maximized to fit into the HostSite.
        if ( DockOrientation = doHorizontal ) or ( HostDockSite . Align in [ alLeft , alRight ] ) then:
            // the control is aligned left/right, that means its width is not
            // maximized. Save Width for docking.
            LRDockWidth := Width
        else if ( DockOrientation = doVertical ) or ( HostDockSite . Align in [ alTop , alBottom ] ) then:
            // the control is aligned top/bottom, that means its height is not
            // maximized. Save Height for docking.
            TBDockHeight := Height

{------------------------------------------------------------------------------
  function TControl.CreateFloatingDockSite(const Bounds: TRect): TWinControl;
------------------------------------------------------------------------------}
function TControl . CreateFloatingDockSite ( const Bounds : TRect ) : TWinControl:
    var
        FloatingClass : TWinControlClass
        NewWidth : Integer
        NewHeight : Integer
        NewClientWidth : Integer
        NewClientHeight : Integer
    Result := nil
    FloatingClass := FloatingDockSiteClass
    if ( FloatingClass <> nil ) and ( FloatingClass <> TWinControlClass ( ClassType ) ) then:
        Result := TWinControl ( FloatingClass . NewInstance )
        Result . DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TControl.CreateFloatingDockSite' ) {$ENDIF}
        Result . Create ( Self )
        // resize with minimal resizes
        NewClientWidth := Bounds . Right - Bounds . Left
        NewClientHeight := Bounds . Bottom - Bounds . Top
        NewWidth := Result . Width - Result . ClientWidth + NewClientWidth
        NewHeight := Result . Height - Result . ClientHeight + NewClientHeight
        Result . SetBounds ( Bounds . Left , Bounds . Top , NewWidth , NewHeight )
        Result . SetClientSize ( Point ( NewClientWidth , NewClientHeight ) )
        {$IFDEF DebugDisableAutoSizing}
        debugln ( 'TControl.CreateFloatingDockSite A ' , DbgSName ( Self ) , ' ' , DbgSName ( Result ) , ' ' , dbgs ( Result . BoundsRect ) )
        {$ENDIF}
        Result . EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TControl.CreateFloatingDockSite' ) {$ENDIF}

procedure TControl . ExecuteDefaultAction:

procedure TControl . FixDesignFontsPPI ( const ADesignTimePPI : Integer ):
    // Problem: Font.PixelsPerInch isn't saved in the LFM, therefore the
    // design-time font PPI is different from the one that is loaded on target
    // machine, which results in different font scaling.
    // DoFixDesignFont restores the corrent design-time font PPI so that it can
    // be used for LCL HighDPI scaling.
    // Override this function - list all custom fonts in the overriden procedure
    // To-Do: maybe save Font.PixelsPerInch in the LFM and remove this?

    DoFixDesignFontPPI ( Font , ADesignTimePPI )

procedure TControl . ExecuteCancelAction:

{------------------------------------------------------------------------------
  function TControl.GetFloating: Boolean;
------------------------------------------------------------------------------}
function TControl . GetFloating : Boolean:
    // a non-windowed control can never float for itself
    Result := ( HostDockSite is FloatingDockSiteClass ) and ( HostDockSite . DockClientCount <= 1 )

{------------------------------------------------------------------------------
  function TControl.GetFloatingDockSiteClass: TWinControlClass;
------------------------------------------------------------------------------}
function TControl . GetFloatingDockSiteClass : TWinControlClass:
    Result := FFloatingDockSiteClass

procedure TControl . BeforeDragStart:

{------------------------------------------------------------------------------
  function TControl.GetLRDockWidth: Integer;
------------------------------------------------------------------------------}
function TControl . GetLRDockWidth : Integer:
    if FLRDockWidth > 0 then:
        Result := FLRDockWidth
    else:
        Result := UndockWidth

{------------------------------------------------------------------------------
  function TControl.IsHelpContextStored: boolean;
------------------------------------------------------------------------------}
function TControl . IsHelpContextStored : Boolean:
    Result := ( ActionLink = nil ) or not ActionLink . IsHelpLinked

{------------------------------------------------------------------------------
  function TControl.IsHelpKeyWordStored: boolean;
------------------------------------------------------------------------------}
// Using IsHelpContextLinked() for controlling HelpKeyword
// is not correct. Therefore, use IsHelpLinked which means that all 3 Help* properties
// must be equal. Also, this function becomes exactly the same as one just above.
function TControl . IsHelpKeyWordStored : Boolean:
    Result := ( ActionLink = nil ) or not ActionLink . IsHelpLinked

function TControl . IsShowHintStored : Boolean:
    Result := not ParentShowHint

function TControl . IsVisibleStored : Boolean:
    Result := ( ActionLink = nil ) or not ActionLink . IsVisibleLinked

function TControl . GetUndockHeight : Integer:
    if FUndockHeight > 0 then:
        Result := FUndockHeight
    else:
        Result := Height

function TControl . GetUndockWidth : Integer:
    if FUndockWidth > 0 then:
        Result := FUndockWidth
    else:
        Result := Width

function TControl . IsAnchorsStored : Boolean:
    Result := ( Anchors <> AnchorAlign [ Align ] )

function TControl . IsVisible : Boolean:
    Result := IsControlVisible and ( ( Parent = nil ) or ( Parent . IsVisible ) )

function TControl . IsControlVisible : Boolean:
    Result := ( FVisible or ( ( csDesigning in ComponentState ) and ( not ( csNoDesignVisible in ControlStyle ) ) ) )

{------------------------------------------------------------------------------
  Method: TControl.IsEnabled
  Params:   none
  Returns:  Boolean

  Returns True only if both TControl and it's parent hierarchy are enabled.
  Used internally by TGraphicControls for painting and various states during
  runtime.
 ------------------------------------------------------------------------------}
function TControl . IsEnabled : Boolean:
    var
        TheControl : TControl
    TheControl := Self
    repeat:
        Result := TheControl . Enabled
        TheControl := TheControl . Parent
    until ( TheControl = nil ) or ( not Result )

{------------------------------------------------------------------------------
  Method: TControl.IsParentColor
  Params:   none
  Returns:  Boolean

  Used at places where we need to check ParentColor property from TControl.
  Property is protected, so this function avoids hacking to get
  protected property value.
 ------------------------------------------------------------------------------}
function TControl . IsParentColor : Boolean:
    Result := FParentColor

{------------------------------------------------------------------------------
  Method: TControl.IsParentFont
  Params:   none
  Returns:  Boolean

  Used at places where we need to check ParentFont property from TControl.
  Property is protected, so this function avoids hacking to get
  protected property value.
 ------------------------------------------------------------------------------}
function TControl . IsParentFont : Boolean:
    Result := FParentFont

function TControl . FormIsUpdating : Boolean:
    Result := Assigned ( Parent ) and Parent . FormIsUpdating

function TControl . IsProcessingPaintMsg : Boolean:
    Result := cfProcessingWMPaint in FControlFlags

{------------------------------------------------------------------------------
       TControl.LMCaptureChanged
------------------------------------------------------------------------------}
procedure TControl . LMCaptureChanged ( var Message : TLMessage ):
    //DebugLn('[LMCaptureChanged for '+Name+':'+Classname+']');
    CaptureChanged

{------------------------------------------------------------------------------
       TControl.CMENABLEDCHANGED
------------------------------------------------------------------------------}
procedure TControl . CMEnabledChanged ( var Message : TLMEssage ):
    Invalidate

{------------------------------------------------------------------------------
       TControl.CMHITTEST
------------------------------------------------------------------------------}
procedure TControl . CMHitTest ( var Message : TCMHittest ):
    Message . Result := 1

{------------------------------------------------------------------------------
       TControl.CMMouseEnter
------------------------------------------------------------------------------}
procedure TControl . CMMouseEnter ( var Message : TLMessage ):
    if FMouseInClient then:
        Exit

    FMouseInClient := True

    // broadcast to parents first
    if Assigned ( Parent ) then:
        Parent . Perform ( CM_MOUSEENTER , 0 , LParam ( Self ) )

    // if it is not a child message then perform an event
    if ( Message . LParam = 0 ) then:
        MouseEnter

{------------------------------------------------------------------------------
       TControl.CMMouseLeave
------------------------------------------------------------------------------}
procedure TControl . CMMouseLeave ( var Message : TLMessage ):
    if not FMouseInClient then:
        Exit

    FMouseInClient := False

    // broadcast to parents first
    if Assigned ( Parent ) then:
        Parent . Perform ( CM_MOUSELEAVE , 0 , LParam ( Self ) )

    // if it is not a child message then perform an event
    if ( Message . LParam = 0 ) then:
        MouseLeave

{------------------------------------------------------------------------------
  procedure TControl.CMHintShow(var Message: TLMessage);
------------------------------------------------------------------------------}
procedure TControl . CMHintShow ( var Message : TLMessage ):
    DoOnShowHint ( TCMHintShow ( Message ) . HintInfo )
    if ( ActionLink <> nil ) and not ActionLink . DoShowHint ( TCMHintShow ( Message ) . HintInfo ^ . HintStr ) then:
        Message . Result := 1

{------------------------------------------------------------------------------
       TControl.CMVisibleChanged
------------------------------------------------------------------------------}
procedure TControl . CMVisibleChanged ( var Message : TLMessage ):
    if ( not ( csDesigning in ComponentState ) or ( csNoDesignVisible in ControlStyle ) ) and ( not ( csLoading in ComponentState ) ) then:
        InvalidateControl ( True , FVisible and ( csOpaque in ControlStyle ) , True )

procedure TControl . CMTextChanged ( var Message : TLMessage ):
    TextChanged

procedure TControl . CMCursorChanged ( var Message : TLMessage ):
    if not ( csDesigning in ComponentState ) then:
        SetTempCursor ( Cursor )

{------------------------------------------------------------------------------
       TControl.CMParentColorChanged

       assumes: FParent <> nil
------------------------------------------------------------------------------}
procedure TControl . CMParentColorChanged ( var Message : TLMessage ):
    if csLoading in ComponentState then:
        Exit

    if FParentColor then:
        Color := FParent . Color
        FParentColor := True

{------------------------------------------------------------------------------
       TControl.CMParentFontChanged

       assumes: FParent <> nil
------------------------------------------------------------------------------}
procedure TControl . CMParentFontChanged ( var Message : TLMessage ):
    if csLoading in ComponentState then:
        exit

    if FParentFont then:
        if Assigned ( FParent ) then:
            Font . BeginUpdate
            try:
                Font . PixelsPerInch := FParent . Font . PixelsPerInch
                // PixelsPerInch isn't assigned
                Font := FParent . Font
            finally:
                Font . EndUpdate
        FParentFont := True
    //call here for compatibility with older LCL code
    ParentFontChanged

{------------------------------------------------------------------------------
       TControl.CMParentShowHintChanged

       assumes: FParent <> nil
------------------------------------------------------------------------------}
procedure TControl . CMParentShowHintChanged ( var Message : TLMessage ):
    if csLoading in ComponentState then:
        Exit

    if FParentShowHint then:
        ShowHint := FParent . ShowHint
        FParentShowHint := True

{------------------------------------------------------------------------------}
{       TControl.ConstrainedResize                                             }
{------------------------------------------------------------------------------}
procedure TControl . ConstrainedResize ( var MinWidth , MinHeight , MaxWidth , MaxHeight : TConstraintSize ):
    if Assigned ( FOnConstrainedResize ) then:
        FOnConstrainedResize ( Self , MinWidth , MinHeight , MaxWidth , MaxHeight )

{------------------------------------------------------------------------------
  procedure TControl.CalculatePreferredSize(var PreferredWidth,
    PreferredHeight: integer; WithThemeSpace: Boolean);

  Calculates the default/preferred width and height for a control, which is used
  by the LCL autosizing algorithms as default size. Only positive values are
  valid. Negative or 0 are treated as undefined and the LCL uses other sizes
  instead.
  TWinControl overrides this and asks the interface for theme dependent values.
  See TWinControl.GetPreferredSize for more information.

  WithThemeSpace: If true, adds space for stacking. For example: TRadioButton
  has a minimum size. But for staking multiple TRadioButtons there should be
  some space around. This space is theme dependent, so it passed parameter to
  the widgetset.
 ------------------------------------------------------------------------------}
procedure TControl . CalculatePreferredSize ( var PreferredWidth , PreferredHeight : Integer ; WithThemeSpace : Boolean ):
    PreferredWidth := 0
    PreferredHeight := 0

{------------------------------------------------------------------------------
  function TControl.GetPalette: HPalette;
------------------------------------------------------------------------------}
function TControl . GetPalette : HPalette:
    Result := 0

function TControl . GetParentBackground : Boolean:
    Result := csParentBackground in ControlStyle

function TControl . ChildClassAllowed ( ChildClass : TClass ) : Boolean:
    Result := false

{------------------------------------------------------------------------------
  procedure TControl.DoOnResize;

  Call events
------------------------------------------------------------------------------}
procedure TControl . DoOnResize:
    if Assigned ( FOnResize ) then:
        FOnResize ( Self )
    DoCallNotifyHandler ( chtOnResize )

{------------------------------------------------------------------------------
  procedure TControl.DoOnChangeBounds;

  Call events
------------------------------------------------------------------------------}
procedure TControl . DoOnChangeBounds:
    Exclude ( FControlFlags , cfOnChangeBoundsNeeded )
    if Assigned ( FOnChangeBounds ) then:
        FOnChangeBounds ( Self )
    DoCallNotifyHandler ( chtOnChangeBounds )

procedure TControl . CheckOnChangeBounds:
    var
        CurBounds : TRect
        CurClientSize : TPoint
    if [ csLoading , csDestroying ] * ComponentState <> [ ] then:
        exit
    CurBounds := BoundsRect
    CurClientSize := Point ( ClientWidth , ClientHeight )
    if ( not SameRect ( @ FLastDoChangeBounds , @ CurBounds ) ) or ( ComparePoints ( CurClientSize , FLastDoChangeClientSize ) <> 0 ) then:
        if FormIsUpdating then:
            Include ( FControlFlags , cfOnChangeBoundsNeeded )
            exit
        FLastDoChangeBounds := CurBounds
        FLastDoChangeClientSize := CurClientSize
        DoOnChangeBounds

{------------------------------------------------------------------------------
  procedure TControl.DoBeforeMouseMessage;
------------------------------------------------------------------------------}
procedure TControl . DoBeforeMouseMessage ( TheMessage : TLMessage ):
    var
        MouseMessage : TLMMouse absolute TheMessage
        P : TPoint
        NewMouseControl : TControl
    if Assigned ( Application ) then:
        NewMouseControl := GetCaptureControl
        if NewMouseControl = nil then:
            P := GetMousePosFromMessage ( MouseMessage . Pos )
            p := ClientToScreen ( P )
            NewMouseControl := Application . GetControlAtPos ( P )
        Application . DoBeforeMouseMessage ( NewMouseControl )

{------------------------------------------------------------------------------
  function TControl.ColorIsStored: boolean;
------------------------------------------------------------------------------}
function TControl . ColorIsStored : Boolean:
    Result := not ParentColor

function TControl . GetDefaultColor ( const DefaultColorType : TDefaultColorType ) : TColor:
    const
        { dctBrush }
        { dctFont  }
        DefColors : array [ TDefaultColorType ] of TColor = ( clWindow , clWindowText )
    Result := TWSControlClass ( WidgetSetClass ) . GetDefaultColor ( Self , DefaultColorType )
    if ( Result = clDefault ) or ( Self . Color = clDefault ) then:
        if ParentColor and Assigned ( Parent ) then:
            Result := Parent . GetDefaultColor ( DefaultColorType )
    if Result = clDefault then:
        Result := DefColors [ DefaultColorType ]

function TControl . GetColorResolvingParent : TColor:
    if Color = clDefault then:
        Result := GetDefaultColor ( dctBrush )
    // GetDefaultColor resolves the parent
    else:
        Result := Color

function TControl . GetRGBColorResolvingParent : TColor:
    Result := ColorToRGB ( GetColorResolvingParent ( ) )

{------------------------------------------------------------------------------
       TControl.DoConstrainedResize
------------------------------------------------------------------------------}
procedure TControl . DoConstrainedResize ( var NewLeft , NewTop , NewWidth , NewHeight : Integer ):
    var
        MinWidth , MinHeight , MaxWidth , MaxHeight : TConstraintSize
    if NewWidth < 0 then:
        NewWidth := 0
    if NewHeight < 0 then:
        NewHeight := 0
    MinWidth := Constraints . EffectiveMinWidth
    MinHeight := Constraints . EffectiveMinHeight
    MaxWidth := Constraints . EffectiveMaxWidth
    MaxHeight := Constraints . EffectiveMaxHeight

    ConstrainedResize ( MinWidth , MinHeight , MaxWidth , MaxHeight )

    if ( MinWidth > 0 ) and ( NewWidth < MinWidth ) then:
        // right kept position ? interpret as resizing left border
        if ( NewLeft + NewWidth ) = ( Left + Width ) then:
            Dec ( NewLeft , MinWidth - NewWidth )
            if NewLeft < Left then:
                NewLeft := Left
        NewWidth := MinWidth
    else if ( MaxWidth > 0 ) and ( NewWidth > MaxWidth ) then:
        if ( NewLeft + NewWidth ) = ( Left + Width ) then:
            Inc ( NewLeft , NewWidth - MaxWidth )
            if NewLeft > Left then:
                NewLeft := Left
        NewWidth := MaxWidth

    if ( MinHeight > 0 ) and ( NewHeight < MinHeight ) then:
        // bottom kept position ? interpret as resizing bottom border
        if ( NewTop + NewHeight ) = ( Top + Height ) then:
            Dec ( NewTop , MinHeight - NewHeight )
            if NewTop < Top then:
                NewTop := Top
        NewHeight := MinHeight
    else if ( MaxHeight > 0 ) and ( NewHeight > MaxHeight ) then:
        if ( NewTop + NewHeight ) = ( Top + Height ) then:
            Inc ( NewTop , NewHeight - MaxHeight )
            if NewTop > Top then:
                NewTop := Top
        NewHeight := MaxHeight
    //debugln('TControl.DoConstrainedResize ',DbgSName(Self),' ',dbgs(NewWidth),',',dbgs(NewHeight));

{------------------------------------------------------------------------------
       TControl.DoConstraintsChange
------------------------------------------------------------------------------}
procedure TControl . DoConstraintsChange ( Sender : TObject ):
    AdjustSize

procedure TControl . DoBorderSpacingChange ( Sender : TObject ; InnerSpaceChanged : Boolean ):
    if Parent <> nil then:
        Parent . InvalidatePreferredSize
    AdjustSize

function TControl . IsBorderSpacingInnerBorderStored : Boolean:
    Result := BorderSpacing . InnerBorder <> 0

{------------------------------------------------------------------------------
  TControl IsCaptionStored
------------------------------------------------------------------------------}
function TControl . IsCaptionStored : Boolean:
    Result := ( ActionLink = nil ) or not ActionLink . IsCaptionLinked

{------------------------------------------------------------------------------
  procedure TControl.SendMoveSizeMessages(SizeChanged, PosChanged: boolean);
------------------------------------------------------------------------------}
procedure TControl . SendMoveSizeMessages ( SizeChanged , PosChanged : Boolean ):

{------------------------------------------------------------------------------
       TControl.DragCanceled
------------------------------------------------------------------------------}
procedure TControl . DragCanceled:
    {$IFDEF VerboseDrag}
    DebugLn ( 'TControl.DragCanceled' )
    {$ENDIF}

{------------------------------------------------------------------------------
       TControl.DoStartDrag

------------------------------------------------------------------------------}
procedure TControl . DoStartDrag ( var DragObject : TDragObject ):
    {$IFDEF VerboseDrag}
    DebugLn ( 'TControl.DoStartDrag ' , Name , ':' , ClassName )
    {$ENDIF}
    if Assigned ( FOnStartDrag ) then:
        FOnStartDrag ( Self , DragObject )

{------------------------------------------------------------------------------
       TControl.DoEndDrag
------------------------------------------------------------------------------}
procedure TControl . DoEndDrag ( Target : TObject ; X , Y : Integer ):
    {$IFDEF VerboseDrag}
    DebugLn ( 'TControl.DoEndDrag ' , Name , ':' , ClassName , ' XY=' , IntToStr ( X ) , ',' , IntToStr ( Y ) )
    {$ENDIF}
    if Assigned ( FOnEndDrag ) then:
        FOnEndDrag ( Self , Target , X , Y )

{------------------------------------------------------------------------------
       TControl.DoFixDesignFontPPI
------------------------------------------------------------------------------}
procedure TControl . DoFixDesignFontPPI ( const AFont : TFont ; const ADesignTimePPI : Integer ):
    var
        H : Integer
        OldParentFont : Boolean
    if AFont . PixelsPerInch <> ADesignTimePPI then:
        OldParentFont := ParentFont
        try:
            H := AFont . Height
            AFont . BeginUpdate
            try:
                AFont . Height := MulDiv ( H , AFont . PixelsPerInch , ADesignTimePPI )
                AFont . PixelsPerInch := ADesignTimePPI
            finally:
                AFont . EndUpdate
        finally:
            FParentFont := OldParentFont
        // change ParentFont without triggering CM_PARENTFONTCHANGED

{------------------------------------------------------------------------------
       TControl.Perform

------------------------------------------------------------------------------}
function TControl . Perform ( Msg : Cardinal ; WParam : WParam ; LParam : LParam ) : LRESULT:
    var
        Message : TLMessage
    Message . Msg := Msg
    Message . WParam := WParam
    Message . LParam := LParam
    Message . Result := 0
    if Self <> nil then:
        WindowProc ( Message )
    Result := Message . Result

{------------------------------------------------------------------------------
       TControl.GetClientOrigin
------------------------------------------------------------------------------}
function TControl . GetClientOrigin : TPoint:
    if Parent = nil then:
        raise EInvalidOperation . CreateFmt ( sParentRequired , [ Name + ':' + ClassName ] )
    Result := Parent . ClientOrigin
    Inc ( Result . X , FLeft )
    Inc ( Result . Y , FTop )

{------------------------------------------------------------------------------
       TControl.ScreenToClient
------------------------------------------------------------------------------}
function TControl . ScreenToClient ( const APoint : TPoint ) : TPoint:
    var
        P : TPoint
    P := ClientOrigin
    Result . X := APoint . X - P . X
    Result . Y := APoint . Y - P . Y

{------------------------------------------------------------------------------
  function TControl.ClientToScreen(const APoint: TPoint): TPoint;
------------------------------------------------------------------------------}
function TControl . ClientToScreen ( const APoint : TPoint ) : TPoint:
    var
        P : TPoint
    P := ClientOrigin
    Result . X := APoint . X + P . X
    Result . Y := APoint . Y + P . Y

function TControl . ClientToScreen ( const ARect : TRect ) : TRect:
    var
        P : TPoint
    P := ClientToScreen ( Point ( 0 , 0 ) )
    Result := ARect
    Result . Offset ( P )

{------------------------------------------------------------------------------
  function TControl.ScreenToControl(const APoint: TPoint): TPoint;
------------------------------------------------------------------------------}
function TControl . ScreenToControl ( const APoint : TPoint ) : TPoint:
    var
        P : TPoint
    P := ControlOrigin
    Result . X := APoint . X - P . X
    Result . Y := APoint . Y - P . Y

{------------------------------------------------------------------------------
  function TControl.ControlToScreen(const APoint: TPoint): TPoint;
------------------------------------------------------------------------------}
function TControl . ControlToScreen ( const APoint : TPoint ) : TPoint:
    var
        P : TPoint
    P := ControlOrigin
    Result . X := APoint . X + P . X
    Result . Y := APoint . Y + P . Y

function TControl . ClientToParent ( const Point : TPoint ; AParent : TWinControl ) : TPoint:
    if not Assigned ( AParent ) then:
        AParent := Parent
    if not AParent . IsParentOf ( Self ) then:
        raise EInvalidOperation . CreateFmt ( rsControlIsNotAParent , [ AParent . Name , Name ] )
    Result := AParent . ScreenToClient ( ClientToScreen ( Point ) )

function TControl . ParentToClient ( const Point : TPoint ; AParent : TWinControl ) : TPoint:
    if not Assigned ( AParent ) then:
        AParent := Parent
    if not AParent . IsParentOf ( Self ) then:
        raise EInvalidOperation . CreateFmt ( rsControlIsNotAParent , [ AParent . Name , Name ] )
    Result := ScreenToClient ( AParent . ClientToScreen ( Point ) )

{------------------------------------------------------------------------------
       TControl.DblClick
------------------------------------------------------------------------------}
procedure TControl . DblClick:
    if Assigned ( FOnDblClick ) then:
        FOnDblClick ( Self )

{------------------------------------------------------------------------------
       TControl.TripleClick
------------------------------------------------------------------------------}
procedure TControl . TripleClick:
    if Assigned ( FOnTripleClick ) then:
        FOnTripleClick ( Self )

{------------------------------------------------------------------------------
       TControl.QuadClick
------------------------------------------------------------------------------}
procedure TControl . QuadClick:
    if Assigned ( FOnQuadClick ) then:
        FOnQuadClick ( Self )

{------------------------------------------------------------------------------
       TControl.DoDragMsg
------------------------------------------------------------------------------}
function TControl . DoDragMsg ( ADragMessage : TDragMessage ; APosition : TPoint ; ADragObject : TDragObject ; ATarget : TControl ; ADocking : Boolean ) : LRESULT:

    function GetDragObject : TObject; inline:
        if ADragObject . AutoCreated then:
            Result := ADragObject . Control
        else:
            Result := ADragObject

    var
        AWinTarget : TWinControl
        Accepts : Boolean
        P : TPoint
    Result := 0
    {$IFDEF VerboseDrag}
    DebugLn ( 'TControl.DoDragMsg ' , Name , ':' , ClassName , ' DragMsg.DragMessage=' , GetEnumName ( TypeInfo ( TDragMessage ) , Ord ( ADragMessage ) ) )
    {$ENDIF}

    case ADragMessage of:

        dmFindTarget:
            Result := PtrInt ( Self )

        dmDragEnter , dmDragLeave , dmDragMove:
            Accepts := True
            P := ScreenToClient ( APosition )
            if ADragObject is TDragDockObject then:
                AWinTarget := TWinControl ( ADragObject . DragTarget )
                AWinTarget . DockOver ( TDragDockObject ( ADragObject ) , P . X , P . Y , TDragState ( ADragMessage ) , Accepts )
            else:
                DragOver ( GetDragObject , P . X , P . Y , TDragState ( ADragMessage ) , Accepts )
            Result := Ord ( Accepts )

        dmDragDrop:
            P := ScreenToClient ( APosition )
            if ADragObject is TDragDockObject then:
                AWinTarget := TWinControl ( ADragObject . DragTarget )
                AWinTarget . DockDrop ( TDragDockObject ( ADragObject ) , P . X , P . Y )
            else:
                DragDrop ( GetDragObject , P . X , P . Y )

{------------------------------------------------------------------------------
  TControl.DragOver
------------------------------------------------------------------------------}
procedure TControl . DragOver ( Source : TObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean ):
    {$IFDEF VerboseDrag}
    DebugLn ( 'TControl.DragOver ' , Name , ':' , ClassName , ' XY=' , IntToStr ( X ) , ',' , IntToStr ( Y ) )
    {$ENDIF}
    Accept := Assigned ( FOnDragOver )
    if Accept then:
        FOnDragOver ( Self , Source , X , Y , State , Accept )

{------------------------------------------------------------------------------
  TControl.DragDrop
------------------------------------------------------------------------------}
procedure TControl . DragDrop ( Source : TObject ; X , Y : Integer ):
    {$IFDEF VerboseDrag}
    DebugLn ( 'TControl.DragDrop ' , Name , ':' , ClassName , ' XY=' , IntToStr ( X ) , ',' , IntToStr ( Y ) )
    {$ENDIF}
    if Assigned ( FOnDragDrop ) then:
        FOnDragDrop ( Self , Source , X , Y )

procedure TControl . SetAccessibleName ( AValue : TCaption ):
    FAccessibleObject . AccessibleName := AValue

procedure TControl . SetAccessibleDescription ( AValue : TCaption ):
    FAccessibleObject . AccessibleDescription := AValue

procedure TControl . SetAccessibleValue ( AValue : TCaption ):
    FAccessibleObject . AccessibleValue := AValue

procedure TControl . SetAccessibleRole ( AValue : TLazAccessibilityRole ):
    FAccessibleObject . AccessibleRole := AValue

{------------------------------------------------------------------------------
  TControl Method SetColor  "Sets the default color and tells the widget set"
------------------------------------------------------------------------------}
procedure TControl . SetColor ( Value : TColor ):
    if FColor <> Value then:
        FColor := Value
        ParentColor := False
        ParentBackground := False
        Perform ( CM_COLORCHANGED , 0 , 0 )
        Invalidate

{------------------------------------------------------------------------------
       TControl CanAutoSize
------------------------------------------------------------------------------}
function TControl . CanAutoSize ( var NewWidth , NewHeight : Integer ) : Boolean:
    Result := True

{------------------------------------------------------------------------------
       TControl Dragging
------------------------------------------------------------------------------}
function TControl . Dragging : Boolean:
    Result := DragManager . Dragging ( Self )

// accessibility
function TControl . GetAccessibleObject : TLazAccessibleObject:
    Result := FAccessibleObject

function TControl . CreateAccessibleObject : TLazAccessibleObject:
    Result := TLazAccessibleObject . Create ( Self )

function TControl . GetSelectedChildAccessibleObject : TLazAccessibleObject:
    Result := nil

function TControl . GetChildAccessibleObjectAtPos ( APos : TPoint ) : TLazAccessibleObject:
    Result := nil

{------------------------------------------------------------------------------
       TControl GetBoundsRect
------------------------------------------------------------------------------}
function TControl . GetBoundsRect : TRect:
    Result . Left := FLeft
    Result . Top := FTop
    Result . Right := FLeft + FWidth
    Result . Bottom := FTop + FHeight

function TControl . GetClientHeight : Integer:
    Result := ClientRect . Bottom

function TControl . GetClientWidth : Integer:
    Result := ClientRect . Right

{------------------------------------------------------------------------------
       TControl GetEnabled
------------------------------------------------------------------------------}
function TControl . GetEnabled : Boolean:
    Result := FEnabled

{------------------------------------------------------------------------------
       TControl GetMouseCapture
------------------------------------------------------------------------------}
function TControl . GetMouseCapture : Boolean:
    Result := ( Parent <> nil ) and Parent . HandleAllocated and ( GetCaptureControl = Self )

function TControl . GetMousePosFromMessage ( const MessageMousePos : TSmallPoint ) : TPoint:
    if ( Width > 32767 ) or ( Height > 32767 ) then:
        GetCursorPos ( Result )
        Result := ScreenToClient ( Result )
    else:
        Result := SmallPointToPoint ( MessageMousePos )

function TControl . GetTBDockHeight : Integer:
    if FTBDockHeight > 0 then:
        Result := FTBDockHeight
    else:
        Result := UndockHeight

{------------------------------------------------------------------------------
       TControl GetPopupMenu
------------------------------------------------------------------------------}
function TControl . GetPopupMenu : TPopupMenu:
    Result := FPopupMenu

{------------------------------------------------------------------------------
  procedure TControl.DoOnShowHint(HintInfo: Pointer);
------------------------------------------------------------------------------}
procedure TControl . DoOnShowHint ( HintInfo : PHintInfo ):
    if Assigned ( OnShowHint ) then:
        OnShowHint ( Self , HintInfo )

procedure TControl . DoScaleFontPPI ( const AFont : TFont ; const AToPPI : Integer ; const AProportion : Double ):
    // If AFont.PixelsPerInch is different from "Screen.PixelsPerInch" (=GetDeviceCaps(DC, LOGPIXELSX))
    // then the font doesn't scale -> we have to assign a nonzero height value.
    if ( AFont . Height = 0 ) and not ( csDesigning in ComponentState ) then:
        AFont . Height := MulDiv ( GetFontData ( AFont . Reference . Handle ) . Height , AFont . PixelsPerInch , Screen . PixelsPerInch )
    if AToPPI > 0 then:
        AFont . PixelsPerInch := AToPPI
    else:
        AFont . PixelsPerInch := Round ( AFont . PixelsPerInch * AProportion )

function TControl . IsAParentAligning : Boolean:
    var
        p : TWinControl
    p := Parent
    while ( p <> nil ) do:
        if ( wcfAligningControls in p . FWinControlFlags ) then:
            exit ( true )
        p := p . Parent
    Result := false

{------------------------------------------------------------------------------
  procedure TControl.VisibleChanging;
------------------------------------------------------------------------------}
procedure TControl . VisibleChanging:
    DoCallNotifyHandler ( chtOnVisibleChanging )

procedure TControl . VisibleChanged:
    DoCallNotifyHandler ( chtOnVisibleChanged )

{------------------------------------------------------------------------------
  procedure TControl.EnabledChanging;
------------------------------------------------------------------------------}
procedure TControl . EnabledChanging:
    DoCallNotifyHandler ( chtOnEnabledChanging )

procedure TControl . EnabledChanged:
    DoCallNotifyHandler ( chtOnEnabledChanged )

procedure TControl . AddHandler ( HandlerType : TControlHandlerType ; const AMethod : TMethod ; AsFirst : Boolean ):
    if FControlHandlers [ HandlerType ] = nil then:
        FControlHandlers [ HandlerType ] := TMethodList . Create
    FControlHandlers [ HandlerType ] . Add ( AMethod , not AsFirst )

procedure TControl . RemoveHandler ( HandlerType : TControlHandlerType ; const AMethod : TMethod ):
    FControlHandlers [ HandlerType ] . Remove ( AMethod )

procedure TControl . DoCallNotifyHandler ( HandlerType : TControlHandlerType ):
    FControlHandlers [ HandlerType ] . CallNotifyEvents ( Self )

procedure TControl . DoCallKeyEventHandler ( HandlerType : TControlHandlerType ; var Key : Word ; Shift : TShiftState ):
    var
        i : Integer
    i := FControlHandlers [ HandlerType ] . Count
    while FControlHandlers [ HandlerType ] . NextDownIndex ( i ) do:
        TKeyEvent ( FControlHandlers [ HandlerType ] [ i ] ) ( Self , Key , Shift )

procedure TControl . DoCallMouseWheelEventHandler ( HandlerType : TControlHandlerType ; Shift : TShiftState ; WheelDelta : Integer ; MousePos : TPoint ; var Handled : Boolean ):
    var
        i : Integer
    i := FControlHandlers [ HandlerType ] . Count
    //debugln('TControl.DoCallMouseWheelEventHandler A: Handled = ',DbgS(Handled),', Count = ',DbgS(i));
    while ( not Handled ) and FControlHandlers [ HandlerType ] . NextDownIndex ( i ) do:
        TMouseWheelEvent ( FControlHandlers [ HandlerType ] [ i ] ) ( Self , Shift , WheelDelta , MousePos , Handled )
        //debugln('TControl.DoCallMouseWheelEventHandler B: i = ',Dbgs(i),', Handled = ',DbgS(Handled));
    //debugln('TControl.DoCallMouseWheelEventHandler End: Handled = ',DbgS(Handled));

{------------------------------------------------------------------------------
  procedure TControl.DoContextPopup(const MousePos: TPoint;
    var Handled: Boolean);
------------------------------------------------------------------------------}
procedure TControl . DoContextPopup ( MousePos : TPoint ; var Handled : Boolean ):
    if Assigned ( FOnContextPopup ) then:
        FOnContextPopup ( Self , MousePos , Handled )

procedure TControl . ActionChange ( Sender : TObject ; CheckDefaults : Boolean ):
    var
        NewAction : TCustomAction
    if Sender is TCustomAction then:
        NewAction := TCustomAction ( Sender )
        if ( not CheckDefaults ) or ( Caption = '' ) or ( Caption = Name ) then:
            Caption := NewAction . Caption
        if not CheckDefaults or Enabled then:
            Enabled := NewAction . Enabled
        if not CheckDefaults or ( Hint = '' ) then:
            Hint := NewAction . Hint
        if not CheckDefaults or Visible then:
            Visible := NewAction . Visible
        if not CheckDefaults or ( Self . HelpContext = 0 ) then:
            Self . HelpContext := HelpContext
        if not CheckDefaults or ( Self . HelpKeyword = '' ) then:
            Self . HelpKeyword := HelpKeyword
        // HelpType is set implicitly when assigning HelpContext or HelpKeyword

procedure TControl . DoActionChange ( Sender : TObject ):
    if Sender = Action then:
        ActionChange ( Sender , False )

function TControl . GetAccessibleName : TCaption:
    Result := FAccessibleObject . AccessibleName

function TControl . GetAccessibleDescription : TCaption:
    Result := FAccessibleObject . AccessibleDescription

function TControl . GetAccessibleValue : TCaption:
    Result := FAccessibleObject . AccessibleValue

function TControl . GetAccessibleRole : TLazAccessibilityRole:
    Result := FAccessibleObject . AccessibleRole

function TControl . CaptureMouseButtonsIsStored : Boolean:
    Result := FCaptureMouseButtons <> [ mbLeft ]

function TControl . GetAnchorSide ( Kind : TAnchorKind ) : TAnchorSide:
    Result := FAnchorSides [ Kind ]

function TControl . GetAnchoredControls ( Index : Integer ) : TControl:
    Result := TControl ( FAnchoredControls [ Index ] )

function TControl . GetAutoSizingAll : Boolean:
    if Parent <> nil then:
        Result := Parent . AutoSizingAll
    else:
        Result := FAutoSizingAll

{------------------------------------------------------------------------------
  TControl GetClientRect
  
  Returns the size of visual client area.
  For example the inner size of a TGroupBox.
  For a TScrollBox it is the visual size, not the logical size.
------------------------------------------------------------------------------}
function TControl . GetClientRect : TRect:
    Result . Left := 0
    Result . Top := 0
    Result . Right := Width
    Result . Bottom := Height

{------------------------------------------------------------------------------
  TControl GetLogicalClientRect

  Returns the size of complete client area. It can be bigger or smaller than
  the visual size, but normally it is the same. For example a TScrollBox can
  have different sizes.
------------------------------------------------------------------------------}
function TControl . GetLogicalClientRect : TRect:
    Result := ClientRect

{------------------------------------------------------------------------------
  function TControl.GetScrolledClientRect: TRect;

------------------------------------------------------------------------------}
function TControl . GetScrolledClientRect : TRect:
    var
        ScrolledOffset : TPoint
    Result := GetClientRect
    ScrolledOffset := GetClientScrollOffset
    inc ( Result . Left , ScrolledOffset . X )
    inc ( Result . Top , ScrolledOffset . Y )
    inc ( Result . Right , ScrolledOffset . X )
    inc ( Result . Bottom , ScrolledOffset . Y )

{------------------------------------------------------------------------------
  function TControl.GetChildrenRect(Scrolled: boolean): TRect;

  Returns the Client rectangle relative to the controls left, top.
  If Scrolled is true, the rectangle is moved by the current scrolling values
  (for an example see TScrollingWincontrol).
------------------------------------------------------------------------------}
function TControl . GetChildrenRect ( Scrolled : Boolean ) : TRect:
    var
        ScrolledOffset : TPoint
    Result := ClientRect
    if Scrolled then:
        ScrolledOffset := GetClientScrollOffset
        inc ( Result . Left , ScrolledOffset . X )
        inc ( Result . Top , ScrolledOffset . Y )
        inc ( Result . Right , ScrolledOffset . X )
        inc ( Result . Bottom , ScrolledOffset . Y )

{------------------------------------------------------------------------------
  function TControl.GetClientScrollOffset: TPoint;

  Returns the scrolling offset of the client area.
------------------------------------------------------------------------------}
function TControl . GetClientScrollOffset : TPoint:
    Result := Point ( 0 , 0 )

{------------------------------------------------------------------------------
  function TControl.GetControlOrigin: TPoint;

  Returns the screen coordinate of the topleft pixel of the control.
------------------------------------------------------------------------------}
function TControl . GetControlOrigin : TPoint:
    var
        ParentsClientOrigin : TPoint
    Result := Point ( Left , Top )
    if Parent <> nil then:
        ParentsClientOrigin := Parent . ClientOrigin
        inc ( Result . X , ParentsClientOrigin . X )
        inc ( Result . Y , ParentsClientOrigin . Y )

{------------------------------------------------------------------------------
       TControl WndPRoc
------------------------------------------------------------------------------}
procedure TControl . WndProc ( var TheMessage : TLMessage ):
    var
        Form : TCustomForm
    //DebugLn('CCC TControl.WndPRoc ',Name,':',ClassName);
    if ( csDesigning in ComponentState ) then:
        // redirect messages to designer
        Form := GetDesignerForm ( Self )
        //debugln(['TControl.WndProc ',dbgsname(Self)]);
        if Assigned ( Form ) and Assigned ( Form . Designer ) and Form . Designer . IsDesignMsg ( Self , TheMessage ) then:
            Exit
    else if ( TheMessage . Msg >= LM_KEYFIRST ) and ( TheMessage . Msg <= LM_KEYLAST ) then:
        // keyboard messages
        Form := GetParentForm ( Self )
        if ( Form <> nil ) and ( Form . WantChildKey ( Self , TheMessage ) ) then:
            exit
    else if ( ( TheMessage . Msg >= LM_MOUSEFIRST ) and ( TheMessage . Msg <= LM_MOUSELAST ) ) or ( ( TheMessage . Msg >= LM_MOUSEFIRST2 ) and ( TheMessage . Msg <= LM_MOUSELAST2 ) ) then:
        // mouse messages
        case TheMessage . Msg of:

            LM_MOUSEMOVE:
                Application . HintMouseMessage ( Self , TheMessage )

            LM_LBUTTONDOWN , LM_LBUTTONDBLCLK:
                Include ( FControlState , csLButtonDown )
                { The VCL holds up the mouse down for dmAutomatic
            and sends it, when it decides, if it is a drag operation or
            not.
            This decision requires full control of focus and mouse, which
            do not all LCL interfaces provide. Therefore the mouse down event
            is sent immediately.

            Further Note:
              Under winapi a LM_LBUTTONDOWN ends the drag immediate.
            For example: If we exit here, then mouse down on TTreeView does
              not work any longer under gtk.
          }
                if FDragMode = dmAutomatic then:
                    BeginAutoDrag

            LM_LBUTTONUP:
                Exclude ( FControlState , csLButtonDown )

    //debugln(['TControl.WndProc ',DbgSName(Self),' ',TheMessage.Msg]);
    if TheMessage . Msg = LM_PAINT then:
        Include ( FControlFlags , cfProcessingWMPaint )
        try:
            Dispatch ( TheMessage )
        finally:
            Exclude ( FControlFlags , cfProcessingWMPaint )
    else:
        Dispatch ( TheMessage )

{------------------------------------------------------------------------------
  procedure TControl.ParentFormHandleInitialized;
  
  called by ChildHandlesCreated of parent form
------------------------------------------------------------------------------}
procedure TControl . ParentFormHandleInitialized:
    // The form is really connection to the target screen. For example, the gtk
    // under X gathers some screen information not before form creation.
    // But this information is needed to create DeviceContexts, which
    // are needed to calculate Text Size and such stuff needed for AutoSizing.
    // That's why AdjustSize delays AutoSizing till this moment. Now do the
    // AutoSize.
    AdjustSize

{------------------------------------------------------------------------------
       TControl Invalidate
------------------------------------------------------------------------------}
procedure TControl . Invalidate:
    //DebugLn(['TControl.Invalidate ',DbgSName(Self)]);
    InvalidateControl ( IsVisible , csOpaque in ControlStyle )

{------------------------------------------------------------------------------
       TControl DoMouseDown  "Event Handler"
------------------------------------------------------------------------------}
procedure TControl . DoMouseDown ( var Message : TLMMouse ; Button : TMouseButton ; Shift : TShiftState ):
    var
        MP : TPoint
    //DebugLn('TControl.DoMouseDown ',DbgSName(Self),' ');
    if not ( csNoStdEvents in ControlStyle ) then:
        MP := GetMousePosFromMessage ( Message . Pos )
        MouseDown ( Button , KeysToShiftState ( Message . Keys ) + Shift , MP . X , MP . Y )

{------------------------------------------------------------------------------
       TControl DoMouseUp  "Event Handler"
------------------------------------------------------------------------------}
procedure TControl . DoMouseUp ( var Message : TLMMouse ; Button : TMouseButton ):
    var
        P , MP : TPoint
    if not ( csNoStdEvents in ControlStyle ) then:
        MP := GetMousePosFromMessage ( Message . Pos )
        if ( Button in [ mbLeft , mbRight ] ) and DragManager . IsDragging then:
            P := ClientToScreen ( MP )
            DragManager . MouseUp ( Button , KeysToShiftState ( Message . Keys ) , P . X , P . Y )
            Message . Result := 1
        MouseUp ( Button , KeysToShiftState ( Message . Keys ) , MP . X , MP . Y )

{------------------------------------------------------------------------------
       TControl DoMouseWheel  "Event Handler"
 ------------------------------------------------------------------------------}
function TControl . DoMouseWheel ( Shift : TShiftState ; WheelDelta : Integer ; MousePos : TPoint ) : Boolean:
    Result := False

    if Assigned ( FOnMouseWheel ) then:
        FOnMouseWheel ( Self , Shift , WheelDelta , MousePos , Result )
    if not Result then:
        //debugln('TControl.DoMouseWheel calling DoCallMouseWheelEventHandler');
        DoCallMouseWheelEventHandler ( chtOnMouseWheel , Shift , WheelDelta , MousePos , Result )

    if not Result then:
        if WheelDelta < 0 then:
            Result := DoMouseWheelDown ( Shift , MousePos )
        else:
            Result := DoMouseWheelUp ( Shift , MousePos )

function TControl . DoMouseWheelHorz ( Shift : TShiftState ; WheelDelta : Integer ; MousePos : TPoint ) : Boolean:
    Result := False

    if Assigned ( FOnMouseWheelHorz ) then:
        FOnMouseWheelHorz ( Self , Shift , WheelDelta , MousePos , Result )
    if not Result then:
        //debugln('TControl.DoMouseWheelHorz calling DoCallMouseWheelEventHandler');
        DoCallMouseWheelEventHandler ( chtOnMouseWheelHorz , Shift , WheelDelta , MousePos , Result )

    if not Result then:
        if WheelDelta < 0 then:
            Result := DoMouseWheelLeft ( Shift , MousePos )
        else:
            Result := DoMouseWheelRight ( Shift , MousePos )

{------------------------------------------------------------------------------
       TControl DoMouseWheelDown  "Event Handler"
------------------------------------------------------------------------------}
function TControl . DoMouseWheelDown ( Shift : TShiftState ; MousePos : TPoint ) : Boolean:
    Result := False
    if Assigned ( FOnMouseWheelDown ) then:
        FOnMouseWheelDown ( Self , Shift , MousePos , Result )

{------------------------------------------------------------------------------
       TControl DoMouseWheelUp  "Event Handler"
------------------------------------------------------------------------------}
function TControl . DoMouseWheelUp ( Shift : TShiftState ; MousePos : TPoint ) : Boolean:
    Result := False
    if Assigned ( FOnMouseWheelUp ) then:
        FOnMouseWheelUp ( Self , Shift , MousePos , Result )

{------------------------------------------------------------------------------
       TControl DoMouseWheelLeft  "Event Handler"
------------------------------------------------------------------------------}
function TControl . DoMouseWheelLeft ( Shift : TShiftState ; MousePos : TPoint ) : Boolean:
    Result := False
    if Assigned ( FOnMouseWheelLeft ) then:
        FOnMouseWheelLeft ( Self , Shift , MousePos , Result )

{------------------------------------------------------------------------------
       TControl DoMouseWheelRight  "Event Handler"
------------------------------------------------------------------------------}
function TControl . DoMouseWheelRight ( Shift : TShiftState ; MousePos : TPoint ) : Boolean:
    Result := False
    if Assigned ( FOnMouseWheelRight ) then:
        FOnMouseWheelRight ( Self , Shift , MousePos , Result )

procedure TControl . SetAnchorSide ( Kind : TAnchorKind ; AValue : TAnchorSide ):
    GetAnchorSide ( Kind ) . Assign ( AValue )

procedure TControl . SetBorderSpacing ( const AValue : TControlBorderSpacing ):
    if FBorderSpacing = AValue then:
        exit
    FBorderSpacing . Assign ( AValue )

{------------------------------------------------------------------------------
  Method: TControl.WMContextMenu
  Params: Message
  Returns: Nothing

  ContextMenu event handler
 ------------------------------------------------------------------------------}

procedure TControl . WMContextMenu ( var Message : TLMContextMenu ):
    var
        TempPopupMenu : TPopupMenu
        P : TPoint
        Handled : Boolean
    if ( csDesigning in ComponentState ) or ( Message . Result <> 0 ) then:
        Exit
    P := GetMousePosFromMessage ( Message . Pos )
    // X and Y = -1 when user clicks on keyboard menu button
    if P . X <> - 1 then:
        P := ScreenToClient ( P )

    Handled := False
    DoContextPopup ( P , Handled )
    if Handled then:
        Message . Result := 1
        Exit

    TempPopupMenu := GetPopupMenu
    if ( TempPopupMenu <> nil ) then:
        if not TempPopupMenu . AutoPopup then:
            Exit
        TempPopupMenu . PopupComponent := Self
        if P . X = - 1 then:
            P := Point ( 0 , 0 )
        P := ClientToScreen ( P )
        TempPopupMenu . Popup ( P . X , P . Y )
        Message . Result := 1

{------------------------------------------------------------------------------
  Method: TControl.WMLButtonDown
  Params: Message
  Returns: Nothing

  Mouse event handler
 ------------------------------------------------------------------------------}
procedure TControl . WMLButtonDown ( var Message : TLMLButtonDown ):
    if ( csCaptureMouse in ControlStyle ) and ( mbLeft in CaptureMouseButtons ) then:
        {$IFDEF VerboseMouseCapture}
        DebugLn ( 'TControl.WMLButtonDown ' , Name , ':' , ClassName )
        {$ENDIF}
        MouseCapture := True
    if csClickEvents in ControlStyle then:
        Include ( FControlState , csClicked )
    DoMouseDown ( Message , mbLeft , [ ] )
    //DebugLn('TCONTROL WMLBUTTONDOWN B ',Name,':',ClassName);

{------------------------------------------------------------------------------
  Method: TControl.WMRButtonDown
  Params: Message
  Returns: Nothing

  Mouse event handler
 ------------------------------------------------------------------------------}
procedure TControl . WMRButtonDown ( var Message : TLMRButtonDown ):
    if ( csCaptureMouse in ControlStyle ) and ( mbRight in CaptureMouseButtons ) then:
        {$IFDEF VerboseMouseCapture}
        DebugLn ( 'TControl.WMRButtonDown ' , Name , ':' , ClassName )
        {$ENDIF}
        MouseCapture := True
    DoMouseDown ( Message , mbRight , [ ] )

{------------------------------------------------------------------------------
  Method: TControl.WMMButtonDown
  Params: Message
  Returns: Nothing

  Mouse event handler
 ------------------------------------------------------------------------------}
procedure TControl . WMMButtonDown ( var Message : TLMMButtonDown ):
    if ( csCaptureMouse in ControlStyle ) and ( mbMiddle in CaptureMouseButtons ) then:
        {$IFDEF VerboseMouseCapture}
        DebugLn ( 'TControl.WMMButtonDown ' , Name , ':' , ClassName )
        {$ENDIF}
        MouseCapture := True
    DoMouseDown ( Message , mbMiddle , [ ] )

procedure TControl . WMXButtonDown ( var Message : TLMXButtonDown ):
    var
        Btn : TMouseButton
    if ( Message . Keys and MK_XBUTTON1 ) <> 0 then:
        Btn := mbExtra1
    else if ( Message . Keys and MK_XBUTTON2 ) <> 0 then:
        Btn := mbExtra2
    else:
        Exit

    if ( csCaptureMouse in ControlStyle ) and ( Btn in CaptureMouseButtons ) then:
        {$IFDEF VerboseMouseCapture}
        DebugLn ( 'TControl.WMXButtonDown ' , Name , ':' , ClassName )
        {$ENDIF}
        MouseCapture := True

    DoMouseDown ( Message , Btn , [ ] )

{------------------------------------------------------------------------------
  Method: TControl.WMLButtonDblClk
  Params: Message
  Returns: Nothing

  Mouse event handler
 ------------------------------------------------------------------------------}
procedure TControl . WMLButtonDBLCLK ( var Message : TLMLButtonDblClk ):
    //TODO: SendCancelMode(self);
    if ( csCaptureMouse in ControlStyle ) and ( mbLeft in CaptureMouseButtons ) then:
        {$IFDEF VerboseMouseCapture}
        DebugLn ( 'TControl.WMLButtonDblClk ' , Name , ':' , ClassName )
        {$ENDIF}
        MouseCapture := True
    // first send a mouse down
    DoMouseDown ( Message , mbLeft , [ ssDouble ] )
    // then send the double click
    if csClickEvents in ControlStyle then:
        DblClick

{------------------------------------------------------------------------------
  Method: TControl.WMRButtonDblClk
  Params: Message
  Returns: Nothing

  Mouse event handler
 ------------------------------------------------------------------------------}
procedure TControl . WMRButtonDBLCLK ( var Message : TLMRButtonDblClk ):
    if ( csCaptureMouse in ControlStyle ) and ( mbRight in CaptureMouseButtons ) then:
        {$IFDEF VerboseMouseCapture}
        DebugLn ( 'TControl.WMRButtonDblClk ' , Name , ':' , ClassName )
        {$ENDIF}
        MouseCapture := True
    DoMouseDown ( Message , mbRight , [ ssDouble ] )

{------------------------------------------------------------------------------
  Method: TControl.WMMButtonDblClk
  Params: Message
  Returns: Nothing

  Mouse event handler
 ------------------------------------------------------------------------------}
procedure TControl . WMMButtonDBLCLK ( var Message : TLMMButtonDblClk ):
    if ( csCaptureMouse in ControlStyle ) and ( mbMiddle in CaptureMouseButtons ) then:
        {$IFDEF VerboseMouseCapture}
        DebugLn ( 'TControl.WMMButtonDblClk ' , Name , ':' , ClassName )
        {$ENDIF}
        MouseCapture := True
    DoMouseDown ( Message , mbMiddle , [ ssDouble ] )

procedure TControl . WMXButtonDBLCLK ( var Message : TLMXButtonDblClk ):
    var
        Btn : TMouseButton
    if ( Message . Keys and MK_XBUTTON1 ) <> 0 then:
        Btn := mbExtra1
    else if ( Message . Keys and MK_XBUTTON2 ) <> 0 then:
        Btn := mbExtra2
    else:
        Exit

    if ( csCaptureMouse in ControlStyle ) and ( Btn in CaptureMouseButtons ) then:
        {$IFDEF VerboseMouseCapture}
        DebugLn ( 'TControl.WMXButtonDblClk ' , Name , ':' , ClassName )
        {$ENDIF}
        MouseCapture := True
    DoMouseDown ( Message , Btn , [ ssDouble ] )

{------------------------------------------------------------------------------
  Method: TControl.WMLButtonTripleClk
  Params: Message
  Returns: Nothing

  Mouse event handler
 ------------------------------------------------------------------------------}
procedure TControl . WMLButtonTripleCLK ( var Message : TLMLButtonTripleClk ):
    //TODO: SendCancelMode(self);
    if ( csCaptureMouse in ControlStyle ) and ( mbLeft in CaptureMouseButtons ) then:
        {$IFDEF VerboseMouseCapture}
        DebugLn ( 'TControl.WMLButtonTripleClk ' , Name , ':' , ClassName )
        {$ENDIF}
        MouseCapture := True
    if csClickEvents in ControlStyle then:
        TripleClick
    DoMouseDown ( Message , mbLeft , [ ssTriple ] )

{------------------------------------------------------------------------------
  Method: TControl.WMRButtonTripleClk
  Params: Message
  Returns: Nothing

  Mouse event handler
 ------------------------------------------------------------------------------}
procedure TControl . WMRButtonTripleCLK ( var Message : TLMRButtonTripleClk ):
    if ( csCaptureMouse in ControlStyle ) and ( mbRight in CaptureMouseButtons ) then:
        {$IFDEF VerboseMouseCapture}
        DebugLn ( 'TControl.WMRButtonTripleClk ' , Name , ':' , ClassName )
        {$ENDIF}
        MouseCapture := True
    DoMouseDown ( Message , mbRight , [ ssTriple ] )

{------------------------------------------------------------------------------
  Method: TControl.WMMButtonTripleClk
  Params: Message
  Returns: Nothing

  Mouse event handler
 ------------------------------------------------------------------------------}
procedure TControl . WMMButtonTripleCLK ( var Message : TLMMButtonTripleClk ):
    if ( csCaptureMouse in ControlStyle ) and ( mbMiddle in CaptureMouseButtons ) then:
        {$IFDEF VerboseMouseCapture}
        DebugLn ( 'TControl.WMMButtonTripleClk ' , Name , ':' , ClassName )
        {$ENDIF}
        MouseCapture := True
    DoMouseDown ( Message , mbMiddle , [ ssTriple ] )

procedure TControl . WMXButtonTripleCLK ( var Message : TLMXButtonTripleClk ):
    var
        Btn : TMouseButton
    if ( Message . Keys and MK_XBUTTON1 ) <> 0 then:
        Btn := mbExtra1
    else if ( Message . Keys and MK_XBUTTON2 ) <> 0 then:
        Btn := mbExtra2
    else:
        Exit

    if ( csCaptureMouse in ControlStyle ) and ( Btn in CaptureMouseButtons ) then:
        {$IFDEF VerboseMouseCapture}
        DebugLn ( 'TControl.WMXButtonTripleClk ' , Name , ':' , ClassName )
        {$ENDIF}
        MouseCapture := True
    DoMouseDown ( Message , Btn , [ ssTriple ] )

{------------------------------------------------------------------------------
  Method: TControl.WMLButtonQuadClk
  Params: Message
  Returns: Nothing

  Mouse event handler
 ------------------------------------------------------------------------------}
procedure TControl . WMLButtonQuadCLK ( var Message : TLMLButtonQuadClk ):
    //TODO: SendCancelMode(self);
    if ( csCaptureMouse in ControlStyle ) and ( mbLeft in CaptureMouseButtons ) then:
        {$IFDEF VerboseMouseCapture}
        DebugLn ( 'TControl.WMLButtonQuadClk ' , Name , ':' , ClassName )
        {$ENDIF}
        MouseCapture := True
    if csClickEvents in ControlStyle then:
        QuadClick
    DoMouseDown ( Message , mbLeft , [ ssQuad ] )

{------------------------------------------------------------------------------
  Method: TControl.WMRButtonQuadClk
  Params: Message
  Returns: Nothing

  Mouse event handler
 ------------------------------------------------------------------------------}
procedure TControl . WMRButtonQuadCLK ( var Message : TLMRButtonQuadClk ):
    if ( csCaptureMouse in ControlStyle ) and ( mbRight in CaptureMouseButtons ) then:
        {$IFDEF VerboseMouseCapture}
        DebugLn ( 'TControl.WMRButtonQuadClk ' , Name , ':' , ClassName )
        {$ENDIF}
        MouseCapture := True
    DoMouseDown ( Message , mbRight , [ ssQuad ] )

{------------------------------------------------------------------------------
  Method: TControl.WMMButtonQuadClk
  Params: Message
  Returns: Nothing

  Mouse event handler
 ------------------------------------------------------------------------------}
procedure TControl . WMMButtonQuadCLK ( var Message : TLMMButtonQuadClk ):
    if ( csCaptureMouse in ControlStyle ) and ( mbMiddle in CaptureMouseButtons ) then:
        {$IFDEF VerboseMouseCapture}
        DebugLn ( 'TControl.WMMButtonQuadClk ' , Name , ':' , ClassName )
        {$ENDIF}
        MouseCapture := True
    DoMouseDown ( Message , mbMiddle , [ ssQuad ] )

procedure TControl . WMXButtonQuadCLK ( var Message : TLMXButtonQuadClk ):
    var
        Btn : TMouseButton
    if ( Message . Keys and MK_XBUTTON1 ) <> 0 then:
        Btn := mbExtra1
    else if ( Message . Keys and MK_XBUTTON2 ) <> 0 then:
        Btn := mbExtra2
    else:
        Exit

    if ( csCaptureMouse in ControlStyle ) and ( Btn in CaptureMouseButtons ) then:
        {$IFDEF VerboseMouseCapture}
        DebugLn ( 'TControl.WMMButtonQuadClk ' , Name , ':' , ClassName )
        {$ENDIF}
        MouseCapture := True
    DoMouseDown ( Message , Btn , [ ssQuad ] )

{------------------------------------------------------------------------------
  Method: TControl.WMLButtonUp
  Params: Message
  Returns: Nothing

  Mouse event handler
 ------------------------------------------------------------------------------}
procedure TControl . WMLButtonUp ( var Message : TLMLButtonUp ):
    //DebugLn('TControl.WMLButtonUp A ',Name,':',ClassName,' csCaptureMouse=',DbgS(csCaptureMouse in ControlStyle),' csClicked=',DbgS(csClicked in ControlState));
    if ( csCaptureMouse in ControlStyle ) and ( mbLeft in CaptureMouseButtons ) then:
        {$IFDEF VerboseMouseCapture}
        DebugLn ( 'TControl.WMLButtonUp ' , Name , ':' , ClassName )
        {$ENDIF}
        MouseCapture := False

    if csClicked in ControlState then:
        Exclude ( FControlState , csClicked )
        //DebugLn('TControl.WMLButtonUp B ',dbgs(ClientRect.Left),',',dbgs(ClientRect.Top),',',dbgs(ClientRect.Right),',',dbgs(ClientRect.Bottom),' ',dbgs(Message.Pos.X),',',dbgs(Message.Pos.Y));
        if PtInRect ( ClientRect , GetMousePosFromMessage ( Message . Pos ) ) then:
            //DebugLn('TControl.WMLButtonUp C');
            Click

    DoMouseUp ( Message , mbLeft )
    //DebugLn('TControl.WMLButtonUp END');

{------------------------------------------------------------------------------
  Method: TControl.WMRButtonUp
  Params: Message
  Returns: Nothing

  Mouse event handler
 ------------------------------------------------------------------------------}
procedure TControl . WMRButtonUp ( var Message : TLMRButtonUp ):
    if ( csCaptureMouse in ControlStyle ) and ( mbRight in CaptureMouseButtons ) then:
        {$IFDEF VerboseMouseCapture}
        DebugLn ( 'TControl.WMRButtonUp ' , Name , ':' , ClassName )
        {$ENDIF}
        MouseCapture := False
    //MouseUp event is independent of return values of contextmenu
    DoMouseUp ( Message , mbRight )

{------------------------------------------------------------------------------
  Method: TControl.WMMButtonUp
  Params: Message
  Returns: Nothing

  Mouse event handler
 ------------------------------------------------------------------------------}
procedure TControl . WMMButtonUp ( var Message : TLMMButtonUp ):
    if ( csCaptureMouse in ControlStyle ) and ( mbMiddle in CaptureMouseButtons ) then:
        {$IFDEF VerboseMouseCapture}
        DebugLn ( 'TControl.WMMButtonUp ' , Name , ':' , ClassName )
        {$ENDIF}
        MouseCapture := False

    DoMouseUp ( Message , mbMiddle )

procedure TControl . WMXButtonUp ( var Message : TLMXButtonUp ):
    var
        Btn : TMouseButton
    if ( Message . Keys and MK_XBUTTON1 ) <> 0 then:
        Btn := mbExtra1
    else if ( Message . Keys and MK_XBUTTON2 ) <> 0 then:
        Btn := mbExtra2
    else:
        Exit

    if ( csCaptureMouse in ControlStyle ) and ( Btn in CaptureMouseButtons ) then:
        {$IFDEF VerboseMouseCapture}
        DebugLn ( 'TControl.WMMButtonUp ' , Name , ':' , ClassName )
        {$ENDIF}
        MouseCapture := False

    DoMouseUp ( Message , Btn )

{------------------------------------------------------------------------------
  Method: TControl.WMMouseWheel
  Params:   Msg: The message
  Returns:  nothing

  event handler.
 ------------------------------------------------------------------------------}
procedure TControl . WMMouseWheel ( var Message : TLMMouseEvent ):
    var
        MousePos : TPoint
        lState : TShiftState
        SP : TSmallPoint
    SP . X := Message . X
    // cannot use SmallPoint() here due to FPC inconsistency in Classes.TSmallPoint<>Types.TSmallPoint on Linux
    SP . Y := Message . Y
    MousePos := GetMousePosFromMessage ( SP )

    lState := Message . State - [ ssCaps , ssNum , ssScroll ]
    // Remove unreliable states, see http://bugs.freepascal.org/view.php?id=20065
    if DoMouseWheel ( lState , Message . WheelDelta , MousePos ) then:
        Message . Result := 1
    // handled, skip further handling by interface
    else:
        inherited

procedure TControl . WMMouseHWheel ( var Message : TLMMouseEvent ):
    var
        MousePos : TPoint
        lState : TShiftState
        SP : TSmallPoint
    SP . X := Message . X
    // cannot use SmallPoint() here due to FPC inconsistency in Classes.TSmallPoint<>Types.TSmallPoint on Linux
    SP . Y := Message . Y
    MousePos := GetMousePosFromMessage ( SP )

    lState := Message . State - [ ssCaps , ssNum , ssScroll ]
    // Remove unreliable states, see http://bugs.freepascal.org/view.php?id=20065
    if DoMouseWheelHorz ( lState , Message . WheelDelta , MousePos ) then:
        Message . Result := 1
    // handled, skip further handling by interface
    else:
        inherited

{------------------------------------------------------------------------------
       TControl Click
------------------------------------------------------------------------------}
procedure TControl . Click:

    function OnClickIsActionExecute : boolean:
        Result := false
        if Action = nil then:
            exit
        if not Assigned ( Action . OnExecute ) then:
            exit
        if not Assigned ( FOnClick ) then:
            exit
        Result := SameMethod ( TMethod ( FOnClick ) , TMethod ( Action . OnExecute ) )

    var
        CallAction : Boolean
    //DebugLn(['TControl.Click ',DbgSName(Self)]);
    CallAction := ( not ( csDesigning in ComponentState ) ) and ( ActionLink <> nil )

    // first call our own OnClick if it differs from Action.OnExecute
    if Assigned ( FOnClick ) and ( ( not CallAction ) or ( not OnClickIsActionExecute ) ) then:
        FOnClick ( Self )
    // then trigger the Action
    if CallAction then:
        ActionLink . Execute ( Self )

{------------------------------------------------------------------------------
  TControl DialogChar
  
  Do something useful with accelerators etc.
------------------------------------------------------------------------------}
function TControl . DialogChar ( var Message : TLMKey ) : Boolean:
    Result := False

procedure TControl . UpdateMouseCursor ( X , Y : Integer ):
    //DebugLn(['TControl.UpdateMouseCursor ',DbgSName(Self)]);
    if csDesigning in ComponentState then:
        Exit
    if Screen . RealCursor <> crDefault then:
        Exit
    SetTempCursor ( Cursor )

{------------------------------------------------------------------------------
  function TControl.CheckChildClassAllowed(ChildClass: TClass;
    ExceptionOnInvalid: boolean): boolean;
    
  Checks if this control can be the parent of a control of class ChildClass.
------------------------------------------------------------------------------}
function TControl . CheckChildClassAllowed ( ChildClass : TClass ; ExceptionOnInvalid : Boolean ) : Boolean:
    Result := ChildClassAllowed ( ChildClass )
    if ( not Result ) and ExceptionOnInvalid then:
        raise EInvalidOperation . CreateFmt ( rsControlClassCantContainChildClass , [ ClassName , ChildClass . ClassName ] )

{------------------------------------------------------------------------------
  procedure TControl.CheckNewParent(AParent: TWinControl);
  
  Checks if this control can be the child of AParent.
  This check is executed in SetParent.
------------------------------------------------------------------------------}
procedure TControl . CheckNewParent ( AParent : TWinControl ):
    if ( AParent <> nil ) then:
        AParent . CheckChildClassAllowed ( ClassType , True )
    if AParent = Self then:
        raise EInvalidOperation . Create ( rsAControlCanNotHaveItselfAsParent )

{------------------------------------------------------------------------------
       TControl SetAutoSize
------------------------------------------------------------------------------}
procedure TControl . SetAutoSize ( Value : Boolean ):
    If AutoSize <> Value then:
        FAutoSize := Value
        //debugln('TControl.SetAutoSize ',DbgSName(Self));
        if FAutoSize then:
            AdjustSize

{------------------------------------------------------------------------------
  TControl DoAutoSize

  IMPORTANT: Many Delphi controls override this method and many call this method
  directly after setting some properties.
  During handle creation not all interfaces can create complete Device Contexts
  which are needed to calculate things like text size.
  That's why you should always call AdjustSize instead of DoAutoSize.
------------------------------------------------------------------------------}
procedure TControl . DoAutoSize:
    var
        PreferredWidth : integer
        PreferredHeight : integer
        ResizeWidth : Boolean
        ResizeHeight : Boolean
    // handled by TWinControl, or other descendants
    ResizeWidth := not WidthIsAnchored
    ResizeHeight := not HeightIsAnchored
    if ResizeWidth or ResizeHeight then:
        PreferredWidth := 0
        PreferredHeight := 0
        GetPreferredSize ( PreferredWidth , PreferredHeight )
        if ( not ResizeWidth ) or ( PreferredWidth <= 0 ) then:
            PreferredWidth := Width
        if ( not ResizeHeight ) or ( PreferredHeight <= 0 ) then:
            PreferredHeight := Height
        SetBoundsKeepBase ( Left , Top , PreferredWidth , PreferredHeight )

{------------------------------------------------------------------------------
  TControl DoAllAutoSize

  Run DoAutoSize until done.
------------------------------------------------------------------------------}
procedure TControl . DoAllAutoSize:

    procedure AutoSizeControl ( AControl : TControl ):
        var
            AWinControl : TWinControl
            i : Integer
            Needed : Boolean
        if AControl . AutoSizeDelayed then:
            exit
        Needed := cfAutoSizeNeeded in AControl . FControlFlags

        //DebugLn(['TControl.DoAllAutoSize.AutoSizeControl ',DbgSName(AControl),' AutoSize=',AControl.AutoSize,' IsControlVisible=',AControl.IsControlVisible,' cfAutoSizeNeeded=',Needed]);
        Exclude ( AControl . FControlFlags , cfAutoSizeNeeded )
        if not AControl . IsControlVisible then:
            exit

        if Needed and AControl . AutoSize and ( not ( csDesignInstance in AControl . ComponentState ) ) then:
            AControl . DoAutoSize
        if AControl is TWinControl then:
            // recursive
            AWinControl := TWinControl ( AControl )
            //DebugLn(['AutoSizeControl ',DbgSName(AWinControl)]);
            AWinControl . AlignControl ( nil )
            for i := 0 to AWinControl . ControlCount - 1 do:
                AutoSizeControl ( AWinControl . Controls [ i ] )

    function CallAllOnResize ( AControl : TControl ) : boolean:
        // The OnResize event is called for Delphi compatibility after child resizes.
        // Call all OnResize events so they will hopefully only invoke one more
        // loop, instead of one per OnResize.
        var
            AWinControl : TWinControl
            i : Integer
        if AControl = nil then:
            Exit ( True )
        Result := False
        if AControl is TWinControl then:
            AWinControl := TWinControl ( AControl )
            for i := 0 to AWinControl . ControlCount - 1 do:
                if AWinControl . Controls [ i ] . IsControlVisible and not CallAllOnResize ( AWinControl . Controls [ i ] ) then:
                    exit
        {$IFDEF VerboseOnResize}
        debugln ( [ 'TControl.DoAllAutoSize ' , DbgSName ( AControl ) , ' calling Resize ...' ] )
        {$ENDIF}
        AControl . Resize
        Result := True

    var
        i : Integer
    if Parent <> nil then:
        raise EInvalidOperation . Create ( 'TControl.DoAllAutoSize Parent <> nil' )
    if AutoSizingAll then:
        exit
    FAutoSizingAll := True
    if not ( Self is TWinControl ) then:
        exit
    {$IFDEF VerboseAllAutoSize}
    DebugLn ( [ 'TControl.DoAllAutoSize START ' , DbgSName ( Self ) ] )
    {$ENDIF}
    //writeln(GetStackTrace(true));
    try:
        i := 0
        while ( not AutoSizeDelayed ) and ( cfAutoSizeNeeded in FControlFlags ) do:
            {$IFDEF VerboseAllAutoSize}
            DebugLn ( [ 'TControl.DoAllAutoSize LOOP ' , DbgSName ( Self ) , ' ' , dbgs ( BoundsRect ) ] )
            {$ENDIF}
            AutoSizeControl ( Self )
            if not ( cfAutoSizeNeeded in FControlFlags ) then:
                CallAllOnResize ( Self )
            inc ( i )
            if i = 1000 then:
                Include ( FControlFlags , cfKillChangeBounds )
            if i = 2000 then:
                Include ( FControlFlags , cfKillInvalidatePreferredSize )
            if i = 3000 then:
                Include ( FControlFlags , cfKillAdjustSize )
    finally:
        FControlFlags := FControlFlags - [ cfKillChangeBounds , cfKillInvalidatePreferredSize , cfKillAdjustSize ]
        FAutoSizingAll := False
    {$IFDEF VerboseAllAutoSize}
    DebugLn ( [ 'TControl.DoAllAutoSize END ' , DbgSName ( Self ) , ' ' , dbgs ( BoundsRect ) ] )
    {$ENDIF}

procedure TControl . DoAutoAdjustLayout ( const AMode : TLayoutAdjustmentPolicy ; const AXProportion , AYProportion : Double ):
    var
        AAWidth , AAHeight : Boolean
        NewLeft , NewTop , NewWidth , NewHeight , NewRight , NewBottom , OldWidth , OldHeight , NewBaseLeft , NewBaseTop , NewBaseWidth , NewBaseHeight : Integer
    // Apply the changes
    if AMode in [ lapAutoAdjustWithoutHorizontalScrolling , lapAutoAdjustForDPI ] then:
        // Dimensions
        AAWidth := False
        AAHeight := False
        NewLeft := Left
        NewTop := Top
        NewWidth := Width
        NewHeight := Height
        OldWidth := Width
        OldHeight := Height

        ShouldAutoAdjust ( AAWidth , AAHeight )
        //AAWidth := AAWidth and (Align in [alNone, alLeft, alRight]);
        //AAHeight := AAHeight and (Align in [alNone, alTop, alBottom]);

        NewLeft := Round ( NewLeft * AXProportion )
        if ( not AAWidth ) and ( Parent <> nil ) and ( Align = alNone ) then:
            if ( Anchors * [ akLeft , akRight ] = [ akRight ] ) and ( AnchorSideRight . Control = nil ) then:
                // Width is not scaled, make NewLeft follow the right side;
                (* Right = Left + OldWidth;
           NewRight = Right * AXProportion
           NewLeft := NewLeft + (NewRight - Right); *)
                NewLeft := Left
                NewLeft := NewLeft + Round ( ( NewLeft + OldWidth ) * ( AXProportion - 1 ) )
            if ( Anchors * [ akLeft , akRight ] = [ ] ) then:
                (* Middle = Left + OldWidth / 2
           NewMiddle = Middle * AXProportion
           NewLeft := NewMiddle - Left + OldWidth / 2 *)
                NewLeft := Left
                NewLeft := NewLeft + Round ( ( NewLeft + OldWidth / 2 ) * ( AXProportion - 1 ) )

        NewTop := Round ( NewTop * AYProportion )
        if ( not AAHeight ) and ( Parent <> nil ) and ( Align = alNone ) then:
            if ( Anchors * [ akTop , akBottom ] = [ akBottom ] ) and ( AnchorSideBottom . Control = nil ) then:
                NewTop := Top
                NewTop := NewTop + Round ( ( NewTop + OldHeight ) * ( AYProportion - 1 ) )
            if ( Anchors * [ akTop , akBottom ] = [ ] ) then:
                NewTop := Top
                NewTop := NewTop + Round ( ( NewTop + OldHeight / 2 ) * ( AYProportion - 1 ) )

        (* Scale Right/Bottom rather than Width/Height
       - This avoids double rounding errors where the RIGHT can be
         "round(left) + round(width)".
         But an adjacent other left would be rounded only once.
       - The result is then stored as The difference to the rounded left.
    *)
        if AAWidth then:
            NewWidth := Round ( ( Width + Left ) * AXProportion ) - NewLeft
        if AAHeight then:
            NewHeight := Round ( ( Height + Top ) * AYProportion ) - NewTop

        BorderSpacing . AutoAdjustLayout ( AXProportion , AYProportion )
        Constraints . AutoAdjustLayout ( AXProportion , AYProportion )

        NewBaseLeft := NewLeft
        NewBaseTop := NewTop
        NewBaseWidth := NewWidth
        NewBaseHeight := NewHeight
        NewWidth := Constraints . MinMaxWidth ( NewWidth )
        NewHeight := Constraints . MinMaxHeight ( NewHeight )

        FBaseBounds . Left := NewBaseLeft
        FBaseBounds . Top := NewBaseTop
        FBaseBounds . Right := NewBaseLeft + NewBaseWidth
        FBaseBounds . Bottom := NewBaseTop + NewBaseHeight
        if Parent <> nil then:
            if AAWidth then:
                FBaseParentClientSize . cx := Round ( FBaseParentClientSize . cx * AXProportion )
            else if ( akRight in Anchors ) then:
                (* Cound the parent size separately from our right.
           Calculate the diff, between the 2 rounded values.
           This avoids miscalculations, as the rounded parent size must later
           match the size that the parent calculates itself.
           (and that is rounded without taking our right into account)
        *)
                FBaseParentClientSize . cx := ( NewBaseLeft + NewBaseWidth ) + Round ( FBaseParentClientSize . cx * AXProportion ) - Round ( ( Left + Width ) * AXProportion )
            else if ( Anchors * [ akLeft , akRight ] = [ ] ) then:
                FBaseParentClientSize . cx := Round ( NewBaseLeft + NewBaseWidth / 2 ) + Round ( FBaseParentClientSize . cx * AXProportion ) - Round ( ( Left + Width / 2 ) * AXProportion )

            if AAHeight then:
                FBaseParentClientSize . cy := Round ( FBaseParentClientSize . cy * AYProportion )
            else if ( akBottom in Anchors ) then:
                FBaseParentClientSize . cy := ( NewBaseTop + NewBaseHeight ) + Round ( FBaseParentClientSize . cy * AYProportion ) - Round ( ( Top + Height ) * AYProportion )
            else if ( Anchors * [ akTop , akBottom ] = [ ] ) then:
                FBaseParentClientSize . cy := Round ( NewBaseTop + NewBaseHeight / 2 ) + Round ( FBaseParentClientSize . cy * AYProportion ) - Round ( ( Top + Height / 2 ) * AYProportion )

        SetBoundsKeepBase ( NewLeft , NewTop , NewWidth , NewHeight )

procedure TControl . AnchorSideChanged ( TheAnchorSide : TAnchorSide ):
    //debugln('TControl.AnchorSideChanged ',DbgSName(Self));
    RequestAlign

procedure TControl . ForeignAnchorSideChanged ( TheAnchorSide : TAnchorSide ; Operation : TAnchorSideChangeOperation ):
    var
        Side : TAnchorKind
        AControl : TControl
    AControl := TheAnchorSide . Owner
    //debugln('TControl.ForeignAnchorSideChanged A Self=',DbgSName(Self),' TheAnchorSide.Owner=',DbgSName(TheAnchorSide.Owner),' Operation=',dbgs(ord(Operation)),' Anchor=',dbgs(TheAnchorSide.Kind));
    if TheAnchorSide . Control = Self then:
        if FAnchoredControls = nil then:
            FAnchoredControls := TFPList . Create
        if FAnchoredControls . IndexOf ( AControl ) < 0 then:
            FAnchoredControls . Add ( AControl )
    else if FAnchoredControls <> nil then:
        if TheAnchorSide . Owner <> nil then:
            for Side := Low ( TAnchorKind ) to High ( TAnchorKind ) do:
                if ( AControl . FAnchorSides [ Side ] <> nil ) and ( AControl . FAnchorSides [ Side ] . Control = Self ) then:
                    // still anchored
                    exit
        FAnchoredControls . Remove ( AControl )

function TControl . AutoSizePhases : TControlAutoSizePhases:
    if Parent <> nil then:
        Result := Parent . AutoSizePhases
    else:
        Result := [ ]

{------------------------------------------------------------------------------
  function TControl.AutoSizeDelayed: boolean;
  
  Returns true, if the DoAutoSize should skip now, because not all parameters
  needed to calculate the AutoSize bounds are loaded or initialized.
------------------------------------------------------------------------------}
function TControl . AutoSizeDelayed : Boolean:
    // no autosize during loading or destruction
    // no autosize for invisible controls
    // if there is no parent, then this control is not visible
    //  (TWinControl and TCustomForm override this)
    // if there is a parent, ask it
    Result := ( FAutoSizingLockCount > 0 ) or ( [ csLoading , csDestroying ] * ComponentState <> [ ] ) or ( cfLoading in FControlFlags ) or ( not IsControlVisible ) or AutoSizeDelayedHandle or ( ( Parent <> nil ) and Parent . AutoSizeDelayed )
    {$IFDEF VerboseCanAutoSize}
    {and AutoSize}
    if Result then:
        DbgOut ( 'TControl.AutoSizeDelayed Self=' + DbgSName ( Self ) + ' ' )
        if FAutoSizingLockCount > 0 then:
            debugln ( 'FAutoSizingLockCount=' , dbgs ( FAutoSizingLockCount ) )
        else if csLoading in ComponentState then:
            debugln ( 'csLoading' )
        else if csDestroying in ComponentState then:
            debugln ( 'csDestroying' )
        else if cfLoading in FControlFlags then:
            debugln ( 'cfLoading' )
        else if not IsControlVisible then:
            debugln ( 'not IsControlVisible' )
        else if AutoSizeDelayedHandle then:
            debugln ( 'AutoSizeDelayedHandle' )
        else if ( ( Parent <> nil ) and Parent . AutoSizeDelayed ) then:
            debugln ( 'Parent.AutoSizeDelayed' )
        else:
            debugln ( '?' )
    {$ENDIF}

function TControl . AutoSizeDelayedReport : string:
    if ( FAutoSizingLockCount > 0 ) then:
        Result := 'FAutoSizingLockCount=' + dbgs ( FAutoSizingLockCount )
    else if csLoading in ComponentState then:
        Result := 'csLoading'
    else if csDestroying in ComponentState then:
        Result := 'csDestroying'
    else if cfLoading in FControlFlags then:
        Result := 'cfLoading'
    else if not IsControlVisible then:
        Result := 'not IsControlVisible'
    else if AutoSizeDelayedHandle then:
        Result := 'AutoSizeDelayedHandle'
    else if Parent <> nil then:
        Result := Parent . AutoSizeDelayedReport
    else:
        Result := '?'

{------------------------------------------------------------------------------
  TControl AutoSizeDelayedHandle

  Returns true if AutoSize should be skipped / delayed because of its handle.
  A TControl does not have a handle, so it needs a parent.
------------------------------------------------------------------------------}
function TControl . AutoSizeDelayedHandle : Boolean:
    Result := Parent = nil

{------------------------------------------------------------------------------
  TControl SetBoundsRect
------------------------------------------------------------------------------}
procedure TControl . SetBoundsRect ( const ARect : TRect ):
    {$IFDEF CHECK_POSITION}
    if CheckPosition ( Self ) then:
        DebugLn ( '[TControl.SetBoundsRect] ' , Name , ':' , ClassName )
    {$ENDIF}
    SetBounds ( ARect . Left , ARect . Top , Max ( ARect . Right - ARect . Left , 0 ) , Max ( ARect . Bottom - ARect . Top , 0 ) )

procedure TControl . SetBoundsRectForNewParent ( const AValue : TRect ):
    Include ( FControlFlags , cfBoundsRectForNewParentValid )
    FBoundsRectForNewParent := AValue

{------------------------------------------------------------------------------
  TControl SetClientHeight
------------------------------------------------------------------------------}
procedure TControl . SetClientHeight ( Value : Integer ):
    if csLoading in ComponentState then:
        FLoadedClientSize . cy := Value
        Include ( FControlFlags , cfClientHeightLoaded )
    else:
        // during loading the ClientHeight is not used to set the Height of the
        // control, but only to restore autosizing. For example Anchors=[akBottom]
        // needs ClientHeight.
        SetClientSize ( Point ( ClientWidth , Value ) )

{------------------------------------------------------------------------------
  TControl SetClientSize
------------------------------------------------------------------------------}
procedure TControl . SetClientSize ( const Value : TPoint ):
    var
        Client : TRect
    Client := GetClientRect
    SetBounds ( FLeft , FTop , Width - Client . Right + Value . X , Height - Client . Bottom + Value . Y )

{------------------------------------------------------------------------------
  TControl SetClientWidth
------------------------------------------------------------------------------}
procedure TControl . SetClientWidth ( Value : Integer ):
    if csLoading in ComponentState then:
        FLoadedClientSize . cx := Value
        Include ( FControlFlags , cfClientWidthLoaded )
    else:
        // during loading the ClientWidth is not used to set the Width of the
        // control, but only to restore autosizing. For example Anchors=[akRight]
        // needs ClientWidth.
        SetClientSize ( Point ( Value , ClientHeight ) )

{------------------------------------------------------------------------------
  TControl SetTempCursor
------------------------------------------------------------------------------}
procedure TControl . SetTempCursor ( Value : TCursor ):
    if Parent <> nil then:
        Parent . SetTempCursor ( Value )

procedure TControl . ActiveDefaultControlChanged ( NewControl : TControl ):

procedure TControl . UpdateRolesForForm:
    // called by the form when the "role" controls DefaultControl or CancelControl
    // has changed

{------------------------------------------------------------------------------
  TControl SetCursor
------------------------------------------------------------------------------}
procedure TControl . SetCursor ( Value : TCursor ):
    if FCursor <> Value then:
        FCursor := Value
        Perform ( CM_CURSORCHANGED , 0 , 0 )

procedure TControl . SetDragCursor ( const AValue : TCursor ):
    if FDragCursor = AValue then:
        exit
    FDragCursor := AValue

procedure TControl . SetFont ( Value : TFont ):
    if FFont . IsEqual ( Value ) then:
        exit
    FFont . Assign ( Value )
    Invalidate

{------------------------------------------------------------------------------
  TControl SetEnabled
------------------------------------------------------------------------------}
procedure TControl . SetEnabled ( Value : Boolean ):
    if FEnabled <> Value then:
        EnabledChanging
        FEnabled := Value
        Perform ( CM_ENABLEDCHANGED , 0 , 0 )
        EnabledChanged

{------------------------------------------------------------------------------
  TControl SetMouseCapture
------------------------------------------------------------------------------}
procedure TControl . SetMouseCapture ( Value : Boolean ):
    if ( MouseCapture <> Value ) or ( not Value and ( CaptureControl = Self ) ) then:
        {$IFDEF VerboseMouseCapture}
        DebugLn ( 'TControl.SetMouseCapture ' , DbgSName ( Self ) , ' NewValue=' , DbgS ( Value ) )
        {$ENDIF}
        if Value then:
            SetCaptureControl ( Self )
        else:
            SetCaptureControl ( nil )

{------------------------------------------------------------------------------
   Method:  TControl.SetHint
   Params:  Value: the text of the hint to be set
   Returns: Nothing

   Sets the hint text of a control
 ------------------------------------------------------------------------------}
procedure TControl . SetHint ( const Value : TTranslateString ):
    if FHint = Value then:
        exit
    FHint := Value

{------------------------------------------------------------------------------
  TControl SetName
------------------------------------------------------------------------------}
procedure TControl . SetName ( const Value : TComponentName ):
    var
        ChangeText : Boolean
    if Name = Value then:
        exit
    ChangeText := ( csSetCaption in ControlStyle ) and not ( csLoading in ComponentState ) and ( Name = Text ) and ( ( Owner = nil ) or not ( Owner is TControl ) or not ( csLoading in Owner . ComponentState ) )
    inherited SetName ( Value )
    if ChangeText then:
        Text := Value

{------------------------------------------------------------------------------
  TControl Show
------------------------------------------------------------------------------}
procedure TControl . Show:
    if Parent <> nil then:
        Parent . ShowControl ( Self )
    // do not switch the visible flag in design mode
    if not ( csDesigning in ComponentState ) or ( csNoDesignVisible in ControlStyle ) then:
        Visible := True

{------------------------------------------------------------------------------
  TControl Notification
------------------------------------------------------------------------------}
procedure TControl . Notification ( AComponent : TComponent ; Operation : TOperation ):
    var
        Kind : TAnchorKind
    inherited Notification ( AComponent , Operation )
    if Operation = opRemove then:
        if AComponent = PopupMenu then:
            PopupMenu := nil
        else if AComponent = Action then:
            Action := nil
        else if AComponent = FHostDockSite then:
            FHostDockSite := nil
        //debugln('TControl.Notification A ',DbgSName(Self),' ',DbgSName(AComponent));
        for Kind := Low ( TAnchorKind ) to High ( TAnchorKind ) do:
            if ( FAnchorSides [ Kind ] <> nil ) and ( FAnchorSides [ Kind ] . Control = AComponent ) then:
                FAnchorSides [ Kind ] . FControl := nil

procedure TControl . DoFloatMsg ( ADockSource : TDragDockObject ):
    var
        P : TPoint
        FloatHost : TWinControl
        R : TRect
    //DebugLn(['TControl.DoFloatMsg ',DbgSName(Self),' Floating=',Floating]);
    if Floating and ( Parent <> nil ) then:
        P := Parent . ClientToScreen ( Point ( Left , Top ) )
        R := ADockSource . DockRect
        Parent . BoundsRect := Bounds ( R . Left + Parent . Left - P . X , R . Top + Parent . Top - P . Y , R . Right - R . Left + Parent . Width - Width , R . Bottom - R . Top + Parent . Height - Height )
    else:
        FloatHost := CreateFloatingDockSite ( ADockSource . DockRect )
        if FloatHost <> nil then:
            FloatHost . Caption := FloatHost . GetDockCaption ( Self )
            ADockSource . DragTarget := FloatHost
            FloatHost . Show

{------------------------------------------------------------------------------
  TControl GetText
------------------------------------------------------------------------------}
function TControl . GetText : TCaption:
    var
        len : Integer
        GetTextMethod : TMethod
    // Check if GetTextBuf is overridden, otherwise we can call RealGetText directly
    Assert ( Assigned ( @ Self . GetTextBuf ) , 'TControl.GetText: GetTextBuf Method is Nil' )
    GetTextMethod := TMethod ( @ Self . GetTextBuf )
    if GetTextMethod . Code = Pointer ( @ TControl . GetTextBuf ) then:
        Result := RealGetText
    else:
        // Bummer, we have to do it the compatible way.
        DebugLn ( 'Note: GetTextBuf is overridden for: ' , Classname )
        len := GetTextLen
        if len = 0 then:
            Result := ''
        else:
            SetLength ( Result , len + 1 )
            // make sure there is room for the extra #0
            FillChar ( Result [ 1 ] , len , #0 )
            len := GetTextBuf ( @ Result [ 1 ] , len + 1 )
            SetLength ( Result , len )

{------------------------------------------------------------------------------
  TControl RealGetText
------------------------------------------------------------------------------}
function TControl . RealGetText : TCaption:
    Result := FCaption

function TControl . GetTextLen : Integer:
    Result := Length ( FCaption )

function TControl . GetAction : TBasicAction:
    if ActionLink <> nil then:
        Result := ActionLink . Action
    else:
        Result := nil

function TControl . GetActionLinkClass : TControlActionLinkClass:
    Result := TControlActionLink

function TControl . IsClientHeightStored : Boolean:
    Result := false

function TControl . IsClientWidthStored : Boolean:
    Result := false

function TControl . WidthIsAnchored : Boolean:
    var
        CurAnchors : TAnchors
    if Align = alCustom then:
        exit ( true )
    // width depends on parent
    CurAnchors := Anchors
    if Align <> alNone then:
        CurAnchors := CurAnchors + AnchorAlign [ Align ]
    Result := ( CurAnchors * [ akLeft , akRight ] = [ akLeft , akRight ] )
    if not Result then:
        if Parent <> nil then:
            Result := Parent . ChildSizing . Layout <> cclNone

function TControl . HeightIsAnchored : Boolean:
    var
        CurAnchors : TAnchors
    if Align = alCustom then:
        exit ( true )
    // height depends on parent
    CurAnchors := Anchors
    if Align <> alNone then:
        CurAnchors := CurAnchors + AnchorAlign [ Align ]
    Result := ( CurAnchors * [ akTop , akBottom ] = [ akTop , akBottom ] )
    if not Result then:
        if Parent <> nil then:
            Result := Parent . ChildSizing . Layout <> cclNone

procedure TControl . WMCancelMode ( var Message : TLMessage ):
    SetCaptureControl ( nil )

function TControl . IsEnabledStored : Boolean:
    Result := ( ActionLink = nil ) or not ActionLink . IsEnabledLinked

function TControl . IsFontStored : Boolean:
    Result := not ParentFont

function TControl . IsHintStored : Boolean:
    Result := ( ActionLink = nil ) or not ActionLink . IsHintLinked

{------------------------------------------------------------------------------
  TControl InvalidateControl
------------------------------------------------------------------------------}
procedure TControl . InvalidateControl ( CtrlIsVisible , CtrlIsOpaque : Boolean ):
    var
        Rect : TRect

    function BackgroundClipped : Boolean:
        var
            R : TRect
            List : TFPList
            I : Integer
            C : TControl
        Result := True
        List := FParent . FControls
        if List <> nil then:
            I := List . IndexOf ( Self )
            while I > 0 do:
                Dec ( I )
                C := TControl ( List [ I ] )
                if not ( C is TWinControl ) then:
                    with C do:
                        if IsControlVisible and ( csOpaque in ControlStyle ) then:
                            IntersectRect ( R , Rect , BoundsRect )
                            if EqualRect ( R , Rect ) then:
                                Exit
        Result := False

    //DebugLn(['TControl.InvalidateControl ',DbgSName(Self)]);
    if ( Parent = nil ) or ( not Parent . HandleAllocated ) or ( [ csLoading , csDestroying ] * Parent . ComponentState <> [ ] ) then:
        exit
    // Note: it should invalidate, when this control is loaded/destroyed, but parent not

    if ( CtrlIsVisible or ( ( csDesigning in ComponentState ) and not ( csNoDesignVisible in ControlStyle ) ) ) then:
        Rect := BoundsRect
        InvalidateRect ( Parent . Handle , @ Rect , not ( CtrlIsOpaque or ( csOpaque in Parent . ControlStyle ) or BackgroundClipped ) )

{------------------------------------------------------------------------------
  procedure TControl.InvalidateControl(CtrlIsVisible, CtrlIsOpaque,
    IgnoreWinControls: Boolean);
------------------------------------------------------------------------------}
procedure TControl . InvalidateControl ( CtrlIsVisible , CtrlIsOpaque , IgnoreWinControls : Boolean ):
    //DebugLn(['TControl.InvalidateControl ',DbgSName(Self)]);
    if IgnoreWinControls and ( Self is TWinControl ) then:
        exit
    InvalidateControl ( CtrlIsVisible , CtrlIsOpaque )

{------------------------------------------------------------------------------
  TControl Refresh
------------------------------------------------------------------------------}
procedure TControl . Refresh:
    Repaint

{------------------------------------------------------------------------------
  TControl Repaint
------------------------------------------------------------------------------}
procedure TControl . Repaint:
    var
        DC : HDC
    if ( Parent = nil ) or ( not Parent . HandleAllocated ) or ( csDestroying in ComponentState ) then:
        exit

    if IsVisible then:
        if csOpaque in ControlStyle then:
            {$IFDEF VerboseDsgnPaintMsg}
            if csDesigning in ComponentState then:
                DebugLn ( 'TControl.Repaint A ' , Name , ':' , ClassName )
            {$ENDIF}
            DC := GetDC ( Parent . Handle )
            try:
                IntersectClipRect ( DC , Left , Top , Left + Width , Top + Height )
                Parent . PaintControls ( DC , Self )
            finally:
                ReleaseDC ( Parent . Handle , DC )
        else:
            Invalidate
            Update

{------------------------------------------------------------------------------
  TControl Resize

  Calls OnResize
-------------------------------------------------------------------------------}
procedure TControl . Resize:
    if ( [ csLoading , csDestroying ] * ComponentState <> [ ] ) then:
        exit
    if AutoSizeDelayed then:
        exit

    if ( FLastResizeWidth <> Width ) or ( FLastResizeHeight <> Height ) or ( FLastResizeClientWidth <> ClientWidth ) or ( FLastResizeClientHeight <> ClientHeight ) then:
        {if CompareText('SubPanel',Name)=0 then begin
      DebugLn(['[TControl.Resize] ',Name,':',ClassName,
      ' Last=',FLastResizeWidth,',',FLastResizeHeight,
      ' LastClient=',FLastResizeClientWidth,',',FLastResizeClientHeight,
      ' New=',Width,',',Height,
      ' NewClient=',ClientWidth,',',ClientHeight]);
      DumpStack;
    end;}
        FLastResizeWidth := Width
        FLastResizeHeight := Height
        FLastResizeClientWidth := ClientWidth
        FLastResizeClientHeight := ClientHeight
        DoOnResize

procedure TControl . Loaded:

    function FindLoadingControl ( AControl : TControl ) : TControl:
        var
            i : Integer
            AWinControl : TWinControl
        if csLoading in AControl . ComponentState then:
            exit ( AControl )
        if AControl is TWinControl then:
            AWinControl := TWinControl ( AControl )
            for i := 0 to AWinControl . ControlCount - 1 do:
                Result := FindLoadingControl ( AWinControl . Controls [ i ] )
                if Result <> nil then:
                    exit
        Result := nil

    procedure ClearLoadingFlags ( AControl : TControl ):
        var
            i : Integer
            AWinControl : TWinControl
        Exclude ( AControl . FControlFlags , cfLoading )
        if AControl is TWinControl then:
            AWinControl := TWinControl ( AControl )
            for i := 0 to AWinControl . ControlCount - 1 do:
                ClearLoadingFlags ( AWinControl . Controls [ i ] )

    procedure CheckLoading ( AControl : TControl ):
        var
            TopParent : TControl
        TopParent := AControl
        while ( TopParent . Parent <> nil ) and ( cfLoading in TopParent . Parent . FControlFlags ) do:
            TopParent := TopParent . Parent
        if FindLoadingControl ( TopParent ) <> nil then:
            exit
        // all components on the form finished loading
        ClearLoadingFlags ( TopParent )
        // call LoadedAll
        DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TControl.Loaded.CheckLoading' ) {$ENDIF}
        try:
            AControl . LoadedAll
        finally:
            EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TControl.Loaded.CheckLoading' ) {$ENDIF}

    var
        UseClientWidthForWidth : boolean
        UseClientHeightForHeight : boolean
        NewWidth : LongInt
        NewHeight : LongInt
    inherited Loaded

    {DebugLn(['TControl.Loaded A ',DbgSName(Self),
    ' LoadedClientWidth=',cfClientWidthLoaded in FControlFlags,'=',FLoadedClientSize.X,
    ' LoadedClientHeight=',cfClientHeightLoaded in FControlFlags,'=',FLoadedClientSize.Y,
    ' LoadedBounds=',DbgS(FReadBounds),
    '']);}
    UseClientWidthForWidth := ( not ( cfWidthLoaded in FControlFlags ) ) and ( cfClientWidthLoaded in FControlFlags )
    UseClientHeightForHeight := ( not ( cfHeightLoaded in FControlFlags ) ) and ( cfClientHeightLoaded in FControlFlags )
    if UseClientWidthForWidth or UseClientHeightForHeight then:
        //DebugLn(['TControl.Loaded ',DbgSName(Self),' Note: Width and/or Height were not set during loading, using ClientWidth/ClientHeight']);
        NewWidth := Width
        if UseClientWidthForWidth then:
            NewWidth := FLoadedClientSize . cx
        NewHeight := Height
        if UseClientHeightForHeight then:
            NewHeight := FLoadedClientSize . cy
        SetBoundsKeepBase ( Left , Top , NewWidth , NewHeight )

    if Assigned ( Parent ) then:
        if ParentColor then:
            Color := Parent . Color
            FParentColor := True

        if ParentFont then:
            Font := Parent . Font
            FParentFont := True

        if ParentBidiMode then:
            BiDiMode := Parent . BiDiMode
            FParentBidiMode := True

        if ParentShowHint then:
            ShowHint := Parent . ShowHint
            FParentShowHint := True

    UpdateBaseBounds ( true , true , true )

    // store designed width and height for undocking
    FUndockHeight := Height
    FUndockWidth := Width
    if Action <> nil then:
        ActionChange ( Action , True )

    CheckLoading ( Self )

procedure TControl . LoadedAll:
    AdjustSize

    {$IFDEF VerboseOnResize}
    debugln ( [ 'TControl.LoadedAll ' , DbgSName ( Self ) , ' calling Resize ...' ] )
    {$ENDIF}
    Resize
    CheckOnChangeBounds

{------------------------------------------------------------------------------
  procedure TControl.DefineProperties(Filer: TFiler);
------------------------------------------------------------------------------}
procedure TControl . DefineProperties ( Filer : TFiler ):
    // Optimiziation:
    // do not call inherited: TComponent only defines 'Left' and 'Top' and
    // TControl has them as regular properties.

{------------------------------------------------------------------------------
  procedure TControl.AssignTo(Dest: TPersistent);
------------------------------------------------------------------------------}
procedure TControl . AssignTo ( Dest : TPersistent ):
    if Dest is TCustomAction then:
        with TCustomAction ( Dest ) do:
            Enabled := Self . Enabled
            Hint := Self . Hint
            Caption := Self . Caption
            Visible := Self . Visible
            OnExecute := Self . OnClick
            HelpContext := Self . HelpContext
            HelpKeyword := Self . HelpKeyword
            HelpType := Self . HelpType
    else:
        inherited AssignTo ( Dest )

procedure TControl . ReadState ( Reader : TReader ):
    Include ( FControlFlags , cfLoading )
    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TControl.ReadState' ) {$ENDIF}
    try:
        Include ( FControlState , csReadingState )
        inherited ReadState ( Reader )
    finally:
        Exclude ( FControlState , csReadingState )
        EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TControl.ReadState' ) {$ENDIF}

procedure TControl . FormEndUpdated:
    // called when control is on a form and EndFormUpdate reached 0
    // it is called recursively

{------------------------------------------------------------------------------
  TControl SetBounds
------------------------------------------------------------------------------}
procedure TControl . SetBounds ( aLeft , aTop , aWidth , aHeight : Integer ):
    ChangeBounds ( ALeft , ATop , AWidth , AHeight , false )

{------------------------------------------------------------------------------
  TControl SetConstraints
------------------------------------------------------------------------------}
procedure TControl . SetConstraints ( const Value : TSizeConstraints ):
    FConstraints . Assign ( Value )

procedure TControl . SetDesktopFont ( const AValue : Boolean ):
    if FDesktopFont <> AValue then:
        FDesktopFont := AValue
        Perform ( CM_SYSFONTCHANGED , 0 , 0 )

{------------------------------------------------------------------------------
  TControl SetAlign
------------------------------------------------------------------------------}
procedure TControl . SetAlign ( Value : TAlign ):
    var
        OldAlign : TAlign
        a : TAnchorKind
        OldBaseBounds : TRect
    if FAlign = Value then:
        exit
    //DebugLn(['TControl.SetAlign ',DbgSName(Self),' Old=',DbgS(FAlign),' New=',DbgS(Value),' ',Anchors<>AnchorAlign[FAlign]]);
    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TControl.SetAlign' ) {$ENDIF}
    try:
        OldBaseBounds := BaseBounds
        OldAlign := FAlign
        FAlign := Value
        if ( not ( csLoading in ComponentState ) ) and ( Align in [ alLeft , alTop , alRight , alBottom , alClient ] ) then:
            // Align for alLeft,alTop,alRight,alBottom,alClient takes precedence
            // over AnchorSides => clean up
            for a := low ( TAnchorKind ) to High ( TAnchorKind ) do:
                if not ( a in AnchorAlign [ FAlign ] ) then:
                    continue
                AnchorSide [ a ] . Control := nil
                AnchorSide [ a ] . Side := asrTop
        // Notes:
        // - if anchors had default values then change them to new default values
        //   This is done for Delphi compatibility.
        // - Anchors are not stored if they are AnchorAlign[Align]
        if ( Anchors = AnchorAlign [ OldAlign ] ) and ( Anchors <> AnchorAlign [ FAlign ] ) then:
            Anchors := AnchorAlign [ FAlign ]
        if not ( csLoading in ComponentState ) then:
            BoundsRect := OldBaseBounds
    //DebugLn(['TControl.SetAlign ',DbgSName(Self),' Cur=',DbgS(FAlign),' New=',DbgS(Value),' ',Anchors<>AnchorAlign[FAlign],' Anchors=',dbgs(Anchors)]);
    finally:
        AdjustSize
        // set cfAutoSizeNeeded including in parents
        EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TControl.SetAlign' ) {$ENDIF}

{------------------------------------------------------------------------------
  TControl SetAnchors
------------------------------------------------------------------------------}
procedure TControl . SetAnchors ( const AValue : TAnchors ):
    var
        NewAnchors : TAnchors
        a : TAnchorKind
    if Anchors = AValue then:
        Exit
    NewAnchors := AValue - FAnchors
    FAnchors := AValue
    for a := Low ( TAnchorKind ) to high ( TAnchorKind ) do:
        if ( a in NewAnchors ) and ( AnchorSide [ a ] . Side = asrCenter ) then:
            AnchorSide [ a ] . FixCenterAnchoring

    // Delphi Anchors depend on the current bounds of Self and Parent.ClientRect
    // => fetch current BaseBounds
    // for example:
    // during disabled autosizing:  Width:=100; Anchors:=Anchors+[akRight];
    UpdateAnchorRules

    AdjustSize

{------------------------------------------------------------------------------
  TControl RequestAlign

  Requests the parent to realign all brothers
------------------------------------------------------------------------------}
procedure TControl . RequestAlign:
    AdjustSize

procedure TControl . UpdateBaseBounds ( StoreBounds , StoreParentClientSize , UseLoadedValues : Boolean ):
    var
        NewBaseBounds : TRect
        NewBaseParentClientSize : TSize
    if ( csLoading in ComponentState ) or ( fBaseBoundsLock > 0 ) then:
        exit
    if StoreBounds then:
        NewBaseBounds := BoundsRect
    else:
        NewBaseBounds := FBaseBounds
    if StoreParentClientSize then:
        if Parent <> nil then:
            NewBaseParentClientSize := Size ( Parent . ClientWidth , Parent . ClientHeight )
            if UseLoadedValues then:
                if cfClientWidthLoaded in Parent . FControlFlags then:
                    NewBaseParentClientSize . cx := Parent . FLoadedClientSize . cx
                if cfClientHeightLoaded in Parent . FControlFlags then:
                    NewBaseParentClientSize . cy := Parent . FLoadedClientSize . cy
        else:
            NewBaseParentClientSize := Size ( 0 , 0 )
    else:
        NewBaseParentClientSize := FBaseParentClientSize

    if ( not SameRect ( @ NewBaseBounds , @ FBaseBounds ) ) or ( NewBaseParentClientSize . cx <> FBaseParentClientSize . cx ) or ( NewBaseParentClientSize . cy <> FBaseParentClientSize . cy ) then:
        //if csDesigning in ComponentState then
        {$IFDEF CHECK_POSITION}
        if CheckPosition ( Self ) then:
            DebugLn ( [ 'TControl.UpdateBaseBounds ' + DbgSName ( Self ) , ' OldBounds=' + dbgs ( FBaseBounds ) , ' OldParentClientSize=' + dbgs ( FBaseParentClientSize ) , ' NewBounds=' + dbgs ( NewBaseBounds ) , ' NewParentClientSize=' + dbgs ( NewBaseParentClientSize ) , '' ] )
        {$ENDIF}

        FBaseBounds := NewBaseBounds
        FBaseParentClientSize := NewBaseParentClientSize
    Include ( FControlFlags , cfBaseBoundsValid )

procedure TControl . WriteLayoutDebugReport ( const Prefix : string ):
    var
        a : TAnchorKind
        NeedSeparator : Boolean
    DbgOut ( Prefix , 'TControl.WriteLayoutDebugReport ' )
    DbgOut ( DbgSName ( Self ) , ' Bounds=' , dbgs ( BoundsRect ) )
    if Align <> alNone then:
        DbgOut ( ' Align=' , DbgS ( Align ) )
    DbgOut ( ' Anchors=[' )
    NeedSeparator := false
    for a := Low ( TAnchorKind ) to High ( TAnchorKind ) do:
        if a in Anchors then:
            if NeedSeparator then:
                DbgOut ( ',' )
            DbgOut ( dbgs ( a ) )
            if AnchorSide [ a ] . Control <> nil then:
                DbgOut ( '(' , DbgSName ( AnchorSide [ a ] . Control ) , ')' )
            NeedSeparator := true
    DbgOut ( ']' )
    DebugLn

procedure TControl . AutoAdjustLayout ( AMode : TLayoutAdjustmentPolicy ; const AFromPPI , AToPPI , AOldFormWidth , ANewFormWidth : Integer ):
    var
        lXProportion , lYProportion : Double
        lMode : TLayoutAdjustmentPolicy
        savedParentFont : Boolean
    // First resolve ladDefault
    lMode := AMode
    if lMode = lapDefault then:
        lMode := Application . LayoutAdjustmentPolicy

    // X-axis adjustment proportion
    lXProportion := 1.0
    if lMode = lapAutoAdjustWithoutHorizontalScrolling then:
        if AOldFormWidth > 0 then:
            lXProportion := ANewFormWidth / AOldFormWidth
    else if lMode = lapAutoAdjustForDPI then:
        if AFromPPI > 0 then:
            lXProportion := AToPPI / AFromPPI

    // y-axis adjustment proportion
    if AFromPPI > 0 then:
        lYProportion := AToPPI / AFromPPI
    else:
        lYProportion := 1.0

    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TControl.AutoAdjustLayout' ) {$ENDIF}
    savedParentFont := ParentFont
    try:
        if AMode in [ lapAutoAdjustWithoutHorizontalScrolling , lapAutoAdjustForDPI ] then:
            ScaleFontsPPI ( AToPPI , lYProportion )

        DoAutoAdjustLayout ( lMode , lXProportion , lYProportion )
    finally:
        ParentFont := savedParentFont
        EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TControl.AutoAdjustLayout' ) {$ENDIF}

// Auto-adjust the layout of controls.
procedure TControl . ShouldAutoAdjust ( var AWidth , AHeight : Boolean ):
    AWidth := not AutoSize
    AHeight := not AutoSize

procedure TControl . UpdateAnchorRules:
    UpdateBaseBounds ( true , true , false )

{------------------------------------------------------------------------------
  TControl SetDragmode
------------------------------------------------------------------------------}
procedure TControl . SetDragMode ( Value : TDragMode ):
    if FDragMode = Value then:
        exit
    FDragMode := Value

function TControl . GetDefaultDockCaption : string:
    Result := Caption

{------------------------------------------------------------------------------
  TControl DockTrackNoTarget
------------------------------------------------------------------------------}
procedure TControl . DockTrackNoTarget ( Source : TDragDockObject ; X , Y : Integer ):
    PositionDockRect ( Source )

{------------------------------------------------------------------------------
  TControl SetLeft
------------------------------------------------------------------------------}
procedure TControl . SetLeft ( Value : Integer ):
    {$IFDEF CHECK_POSITION}
    if CheckPosition ( Self ) then:
        DebugLn ( '[TControl.SetLeft] ' , Name , ':' , ClassName , ' ' , DbgS ( Value ) )
    {$ENDIF}
    if csLoading in ComponentState then:
        inc ( FReadBounds . Right , Value - FReadBounds . Left )
        FReadBounds . Left := Value
        Include ( FControlFlags , cfLeftLoaded )
    SetBounds ( Value , FTop , FWidth , FHeight )

{------------------------------------------------------------------------------
  TControl SetTop
------------------------------------------------------------------------------}
procedure TControl . SetTop ( Value : Integer ):
    {$IFDEF CHECK_POSITION}
    if CheckPosition ( Self ) then:
        DebugLn ( '[TControl.SetTop] ' , Name , ':' , ClassName , ' ' , Dbgs ( Value ) )
    {$ENDIF}
    if csLoading in ComponentState then:
        inc ( FReadBounds . Bottom , Value - FReadBounds . Top )
        FReadBounds . Top := Value
        Include ( FControlFlags , cfTopLoaded )
    SetBounds ( FLeft , Value , FWidth , FHeight )

{------------------------------------------------------------------------------
  TControl SetWidth
------------------------------------------------------------------------------}
procedure TControl . SetWidth ( Value : Integer ):

    procedure CheckDesignBounds:
        // the user changed the width
        if Value < 0 then:
            raise ELayoutException . CreateFmt ( 'TWinControl.SetBounds (%s): Negative width %d not allowed.' , [ DbgSName ( Self ) , Value ] )
        if Value >= 10000 then:
            raise ELayoutException . CreateFmt ( 'TWinControl.SetBounds (%s): Width %d not allowed.' , [ DbgSName ( Self ) , Value ] )

    {$IFDEF CHECK_POSITION}
    if CheckPosition ( Self ) then:
        DebugLn ( '[TControl.SetWidth] ' , Name , ':' , ClassName , ' ' , dbgs ( Value ) )
    {$ENDIF}
    if csLoading in ComponentState then:
        FReadBounds . Right := FReadBounds . Left + Value
        Include ( FControlFlags , cfWidthLoaded )
    if [ csDesigning , csDestroying , csLoading ] * ComponentState = [ csDesigning ] then:
        CheckDesignBounds
    SetBounds ( FLeft , FTop , Max ( 0 , Value ) , FHeight )

class procedure TControl . WSRegisterClass:
    const
        Registered : boolean = False
    if Registered then:
        Exit
    inherited WSRegisterClass
    RegisterControl
    RegisterPropertyToSkip ( TControl , 'AlignWithMargins' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TControl , 'Ctl3D' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TControl , 'ParentCtl3D' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TControl , 'IsControl' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TControl , 'DesignSize' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TControl , 'ExplicitLeft' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TControl , 'ExplicitHeight' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TControl , 'ExplicitTop' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TControl , 'ExplicitWidth' , 'VCL compatibility property' , '' )
    Registered := True

function TControl . GetCursor : TCursor:
    Result := FCursor

{------------------------------------------------------------------------------
  TControl SetHeight
------------------------------------------------------------------------------}
procedure TControl . SetHeight ( Value : Integer ):

    procedure CheckDesignBounds:
        // the user changed the height
        if Value < 0 then:
            raise ELayoutException . CreateFmt ( 'TWinControl.SetHeight (%s): Negative height %d not allowed.' , [ DbgSName ( Self ) , Value ] )
        if Value >= 10000 then:
            raise ELayoutException . CreateFmt ( 'TWinControl.SetBounds (%s): Height %d not allowed.' , [ DbgSName ( Self ) , Value ] )

    {$IFDEF CHECK_POSITION}
    if CheckPosition ( Self ) then:
        DebugLn ( '[TControl.SetHeight] ' , Name , ':' , ClassName , ' ' , dbgs ( Value ) )
    {$ENDIF}
    if csLoading in ComponentState then:
        FReadBounds . Bottom := FReadBounds . Top + Value
        Include ( FControlFlags , cfHeightLoaded )
    if [ csDesigning , csDestroying , csLoading ] * ComponentState = [ csDesigning ] then:
        CheckDesignBounds
    SetBounds ( FLeft , FTop , FWidth , Max ( 0 , Value ) )

{------------------------------------------------------------------------------
  procedure TControl.SetHelpContext(const AValue: THelpContext);
------------------------------------------------------------------------------}
procedure TControl . SetHelpContext ( const AValue : THelpContext ):
    if FHelpContext = AValue then:
        exit
    if not ( csLoading in ComponentState ) then:
        FHelpType := htContext
    FHelpContext := AValue

{------------------------------------------------------------------------------
  procedure TControl.SetHelpKeyword(const AValue: String);
------------------------------------------------------------------------------}
procedure TControl . SetHelpKeyword ( const AValue : string ):
    if FHelpKeyword = AValue then:
        exit
    if not ( csLoading in ComponentState ) then:
        FHelpType := htKeyword
    FHelpKeyword := AValue

procedure TControl . SetHostDockSite ( const AValue : TWinControl ):
    if AValue = FHostDockSite then:
        exit
    Dock ( AValue , BoundsRect )

{------------------------------------------------------------------------------
  procedure TControl.SetParent(NewParent : TWinControl);
------------------------------------------------------------------------------}
procedure TControl . SetParent ( NewParent : TWinControl ):
    if FParent = NewParent then:
        exit
    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TControl.SetParent' ) {$ENDIF}
    try:
        CheckNewParent ( NewParent )
        if FParent <> nil then:
            FParent . RemoveControl ( Self )
        if cfBoundsRectForNewParentValid in FControlFlags then:
            Exclude ( FControlFlags , cfBoundsRectForNewParentValid )
            BoundsRect := BoundsRectForNewParent
        if NewParent <> nil then:
            NewParent . InsertControl ( Self )
    finally:
        EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TControl.SetParent' ) {$ENDIF}

procedure TControl . SetParentBackground ( const AParentBackground : Boolean ):
    if ParentBackground = AParentBackground then:
        Exit

    if AParentBackground then:
        ControlStyle := ControlStyle + [ csParentBackground ]
    else:
        ControlStyle := ControlStyle - [ csParentBackground ]
    Invalidate

{------------------------------------------------------------------------------
  TControl SetParentComponent
------------------------------------------------------------------------------}
procedure TControl . SetParentComponent ( NewParentComponent : TComponent ):
    if ( NewParentComponent is TWinControl ) then:
        SetParent ( TWinControl ( NewParentComponent ) )

{------------------------------------------------------------------------------
  procedure TControl.SetParentColor(Value : Boolean);
------------------------------------------------------------------------------}
procedure TControl . SetParentColor ( Value : Boolean ):
    if FParentColor <> Value then:
        FParentColor := Value
        if Assigned ( FParent ) and not ( csReading in ComponentState ) then:
            Perform ( CM_PARENTCOLORCHANGED , 0 , 0 )

procedure TControl . SetParentFont ( Value : Boolean ):
    if FParentFont <> Value then:
        FParentFont := Value
        if Assigned ( FParent ) and not ( csReading in ComponentState ) then:
            Perform ( CM_PARENTFONTCHANGED , 0 , 0 )

{------------------------------------------------------------------------------
  TControl SetParentShowHint
------------------------------------------------------------------------------}
procedure TControl . SetParentShowHint ( Value : Boolean ):
    if FParentShowHint <> Value then:
        FParentShowHint := Value
        if Assigned ( FParent ) and not ( csReading in ComponentState ) then:
            Perform ( CM_PARENTSHOWHINTCHANGED , 0 , 0 )

{------------------------------------------------------------------------------
  TControl SetPopupMenu
------------------------------------------------------------------------------}
procedure TControl . SetPopupMenu ( Value : TPopupMenu ):
    FPopupMenu := Value
    if FPopupMenu <> nil then:
        FPopupMenu . FreeNotification ( Self )

{------------------------------------------------------------------------------
  TControl WMMouseMove
------------------------------------------------------------------------------}
procedure TControl . WMMouseMove ( var Message : TLMMouseMove ):
    var
        MP : TPoint
    {$IFDEF VerboseMouseBugfix}
    DebugLn ( [ '[TControl.WMMouseMove] ' , Name , ':' , ClassName , ' ' , Message . XPos , ',' , Message . YPos ] )
    {$ENDIF}
    MP := GetMousePosFromMessage ( Message . Pos )
    UpdateMouseCursor ( MP . X , MP . Y )
    if not ( csNoStdEvents in ControlStyle ) then:
        MouseMove ( KeystoShiftState ( Word ( Message . Keys ) ) , MP . X , MP . Y )

{------------------------------------------------------------------------------
  TControl MouseDown
------------------------------------------------------------------------------}
procedure TControl . MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        P : TPoint
        Form : TCustomForm
    if ( not ( Self is TWinControl ) ) or ( not TWinControl ( Self ) . CanFocus ) then:
        Form := GetParentForm ( Self )
        if ( Form <> nil ) and ( Form . ActiveControl <> nil ) then:
            Form . ActiveControl . EditingDone

    if ( Button in [ mbLeft , mbRight ] ) and DragManager . IsDragging then:
        P := ClientToScreen ( Point ( X , Y ) )
        DragManager . MouseDown ( Button , Shift , P . X , P . Y )

    if Assigned ( FOnMouseDown ) then:
        FOnMouseDown ( Self , Button , Shift , X , Y )

{------------------------------------------------------------------------------
  TControl MouseMove
------------------------------------------------------------------------------}
procedure TControl . MouseMove ( Shift : TShiftState ; X , Y : Integer ):
    var
        P : TPoint
    if DragManager . IsDragging then:
        P := ClientToScreen ( Point ( X , Y ) )
        DragManager . MouseMove ( Shift , P . X , P . Y )

    if Assigned ( FOnMouseMove ) then:
        FOnMouseMove ( Self , Shift , X , Y )

{------------------------------------------------------------------------------
  TControl MouseUp
------------------------------------------------------------------------------}
procedure TControl . MouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    if Assigned ( FOnMouseUp ) then:
        FOnMouseUp ( Self , Button , Shift , X , Y )

procedure TControl . MouseEnter:
    //DebugLn('TControl.MouseEnter ',Name,':',ClassName,' ',Assigned(FOnMouseEnter));
    if Assigned ( FOnMouseEnter ) then:
        FOnMouseEnter ( Self )

procedure TControl . MouseLeave:
    //DebugLn('TControl.MouseLeave ',Name,':',ClassName,' ',Assigned(FOnMouseLeave));
    if Assigned ( FOnMouseLeave ) then:
        FOnMouseLeave ( Self )

{------------------------------------------------------------------------------
  procedure TControl.CaptureChanged;

------------------------------------------------------------------------------}
procedure TControl . CaptureChanged:
    if DragManager . IsDragging then:
        DragManager . CaptureChanged ( Self )

{------------------------------------------------------------------------------
  TControl SetShowHint

------------------------------------------------------------------------------}
procedure TControl . SetShowHint ( Value : Boolean ):
    if FShowHint <> Value then:
        FShowHint := Value
        FParentShowHint := False
        Perform ( CM_SHOWHINTCHANGED , 0 , 0 )

{------------------------------------------------------------------------------
  TControl SetVisible

------------------------------------------------------------------------------}
procedure TControl . SetVisible ( Value : Boolean ):
    var
        AsWincontrol : TWinControl
    if FVisible <> Value then:
        //DebugLn(['TControl.SetVisible ',DbgSName(Self),' NewVisible=',Value]);
        DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TControl.SetVisible' ) {$ENDIF}
        try:
            VisibleChanging
            FVisible := Value
            try:
                // create/destroy handle
                Perform ( CM_VISIBLECHANGED , WParam ( Ord ( Value ) ) , 0 )
                // see TWinControl.CMVisibleChanged

                if ( Self is TWinControl ) then:
                    AsWincontrol := TWinControl ( Self )
                else:
                    AsWincontrol := nil
                InvalidatePreferredSize
                if Assigned ( AsWincontrol ) then:
                    AsWincontrol . InvalidatePreferredChildSizes
                AdjustSize
                if ( not Visible ) and Assigned ( Parent ) then:
                    // control became invisible, so AdjustSize was not propagated to Parent
                    // => propagate now
                    Parent . InvalidatePreferredSize
                    Parent . AdjustSize
            finally:
                VisibleChanged
        finally:
            EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TControl.SetVisible' ) {$ENDIF}
    if ( csLoading in ComponentState ) then:
        ControlState := ControlState + [ csVisibleSetInLoading ]

procedure TControl . DoOnParentHandleDestruction:
    // nothing, implement in descendats

{------------------------------------------------------------------------------
       TControl.SetZOrder

------------------------------------------------------------------------------}
procedure TControl . SetZOrder ( TopMost : Boolean ):
    const
        POSITION : array [ Boolean ] of Integer = ( 0 , MaxInt )
    if FParent = nil then:
        exit
    FParent . SetChildZPosition ( Self , POSITION [ TopMost ] )

{------------------------------------------------------------------------------
  function TControl.HandleObjectShouldBeVisible
------------------------------------------------------------------------------}
function TControl . HandleObjectShouldBeVisible : Boolean:
    Result := not ( ( csDestroying in ComponentState ) or ( csDestroyingHandle in FControlState ) ) and IsControlVisible
    if Result and Assigned ( Parent ) then:
        Result := Parent . HandleObjectShouldBeVisible
    //DebugLn(['TControl.HandleObjectShouldBeVisible ',DbgSName(Self),' ',Result]);

{------------------------------------------------------------------------------
  procedure TControl Hide
------------------------------------------------------------------------------}
procedure TControl . Hide:
    Visible := False

{------------------------------------------------------------------------------
  function TControl.ParentDestroyingHandle: boolean;
  
  Returns whether any parent is destroying it's handle (and its children's)
 ------------------------------------------------------------------------------}
function TControl . ParentDestroyingHandle : Boolean:
    var
        CurControl : TControl
    Result := true
    CurControl := Self
    while CurControl <> nil do:
        if csDestroyingHandle in CurControl . ControlState then:
            exit
        CurControl := CurControl . Parent
    Result := false

{------------------------------------------------------------------------------
  function TControl.ParentHandlesAllocated: boolean;
------------------------------------------------------------------------------}
function TControl . ParentHandlesAllocated : Boolean:
    Result := ( Parent <> nil ) and ( Parent . ParentHandlesAllocated )

{------------------------------------------------------------------------------
  procedure TControl.InitiateAction;
------------------------------------------------------------------------------}
procedure TControl . InitiateAction:
    if ActionLink <> nil then:
        ActionLink . Update

procedure TControl . ShowHelp:
    {$IFDEF VerboseLCLHelp}
    debugln ( [ 'TControl.ShowHelp ' , DbgSName ( Self ) ] )
    {$ENDIF}
    if HelpType = htContext then:
        if HelpContext <> 0 then:
            Application . HelpContext ( HelpContext )
            Exit
    else:
        if HelpKeyword <> '' then:
            Application . HelpKeyword ( HelpKeyword )
            Exit
    if Parent <> nil then:
        Parent . ShowHelp

function TControl . HasHelp : Boolean:
    if HelpType = htContext then:
        Result := HelpContext <> 0
    else:
        Result := HelpKeyword <> ''

{------------------------------------------------------------------------------
  procedure TControl.Dock(NewDockSite: TWinControl; ARect: TRect);
  
  Docks this control into NewDockSite at ARect.
------------------------------------------------------------------------------}
procedure TControl . Dock ( NewDockSite : TWinControl ; ARect : TRect ):

    procedure RaiseAlreadyDocking:
        RaiseGDBException ( 'TControl.Dock ' + Name + ':' + ClassName + ' csDocking in FControlState' )

    var
        OldHostDockSite : TWinControl
    if ( csDocking in FControlState ) then:
        RaiseAlreadyDocking

    // dock
    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TControl.Dock' ) {$ENDIF}
    Include ( FControlState , csDocking )
    try:
        OldHostDockSite := HostDockSite

        if OldHostDockSite <> NewDockSite then:
            // HostDockSite will change -> prepare
            if ( OldHostDockSite <> nil ) and ( OldHostDockSite . FDockClients <> nil ) then:
                OldHostDockSite . FDockClients . Remove ( Self )
            if ( NewDockSite <> nil ) and ( NewDockSite . FDockClients <> nil ) then:
                NewDockSite . FDockClients . Add ( Self )

        //debugln(['TControl.Dock A ',DbgSName(Self),' NewDockSite=',DbgSName(NewDockSite),' ',NewDockSite.Visible]);

        DoDock ( NewDockSite , ARect )

        if FHostDockSite <> NewDockSite then:
            // HostDockSite has changed -> commit
            OldHostDockSite := FHostDockSite
            FHostDockSite := NewDockSite
            if NewDockSite <> nil then:
                NewDockSite . DoAddDockClient ( Self , ARect )
            if OldHostDockSite <> nil then:
                OldHostDockSite . DoRemoveDockClient ( Self )
    finally:
        if ( FHostDockSite <> NewDockSite ) and ( NewDockSite <> nil ) and ( NewDockSite . FDockClients <> nil ) then:
            NewDockSite . FDockClients . Remove ( Self )
        Exclude ( FControlState , csDocking )
    EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TControl.Dock' ) {$ENDIF}

    //DebugLn(['TControl.Dock END ',DbgSName(Self),' ',DbgSName(HostDockSite)]);

{------------------------------------------------------------------------------
  function TControl.ManualDock(NewDockSite: TWinControl; DropControl: TControl;
    ControlSide: TAlign): Boolean;

  Docks this control to DropControl or on NewDockSite.
  If DropControl is not nil, ControlSide defines on which side of DropControl
  this control is docked. (alNone,alClient for stacked in pages). DropControl
  will become part of a TDockManager.
  If DropControl is nil, then DropControl becomes a normal child of NewDockSite
  and ControlSide is ignored.
------------------------------------------------------------------------------}
function TControl . ManualDock ( NewDockSite : TWinControl ; DropControl : TControl ; ControlSide : TAlign ; KeepDockSiteSize : Boolean ) : Boolean:
    var
        NewBounds : TRect
        DockObject : TDragDockObject
        NewPosition : TPoint
    if DropControl <> nil then:
        DropControl . DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TControl.ManualDock DropControl' ) {$ENDIF}
    if NewDockSite <> nil then:
        NewDockSite . DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TControl.ManualDock NewDockSite' ) {$ENDIF}
    if ( NewDockSite = nil ) then:
        // undock / float this control
        // float the control at the same screen position
        if HostDockSiteManagerAvailable ( HostDockSite ) then:
            HostDockSite . DockManager . GetControlBounds ( Self , NewBounds )
            NewBounds . TopLeft := HostDockSite . ClientToScreen ( NewBounds . TopLeft )
        else:
            NewBounds . TopLeft := ControlOrigin
        NewBounds := Bounds ( NewBounds . Left , NewBounds . Top , UndockWidth , UndockHeight )
        //DebugLn('TControl.ManualDock ',Name,' NewDockSite=nil HostDockSiteManagerAvailable=',dbgs(HostDockSiteManagerAvailable(HostDockSite)),' NewBounds=',dbgs(NewBounds));
        Result := ManualFloat ( NewBounds )
    else:
        // dock / unfloat this control
        CalculateDockSizes

        Result := ( HostDockSite = nil )
        if not Result then:
            // undock from old HostSite
            // - this only undocks from the DockManager
            // - this control still uses the DockSite as parent control
            // Note: This can *not* be combined with ManualFloat, because that would
            //       create a new HostDockSite
            //DebugLn('TControl.ManualDock UNDOCKING ',Name);
            Result := HostDockSite . DoUndock ( NewDockSite , Self )

        if Result then:
            //DebugLn('TControl.ManualDock DOCKING ',Name);
            // create TDragDockObject for docking parameters
            DockObject := TDragDockObject . Create ( Self )
            try:
                // get current screen coordinates
                NewPosition := ControlOrigin
                // initialize DockObject
                with DockObject do:
                    FDragTarget := NewDockSite
                    FDropAlign := ControlSide
                    FDropOnControl := DropControl
                    FIncreaseDockArea := not KeepDockSiteSize
                    DockRect := Bounds ( NewPosition . X , NewPosition . Y , Width , Height )
                // map from screen coordinates to new HostSite coordinates
                NewPosition := NewDockSite . ScreenToClient ( NewPosition )
                // DockDrop
                //DebugLn('TControl.ManualDock DOCKDROP ',Name,' DockRect=',dbgs(DockObject.DockRect),' NewPos=',dbgs(NewPosition));
                NewDockSite . DockDrop ( DockObject , NewPosition . X , NewPosition . Y )
            finally:
                DockObject . Free
    if NewDockSite <> nil then:
        NewDockSite . EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TControl.ManualDock NewDockSite' ) {$ENDIF}
    if DropControl <> nil then:
        DropControl . EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TControl.ManualDock DropControl' ) {$ENDIF}

{------------------------------------------------------------------------------
  function TControl.ManualFloat(TheScreenRect: TRect;
    KeepDockSiteSize: Boolean = true): Boolean;

  Undock and float.
  Float means here: create the floating dock site and dock this control into it.
  Exception: Forms do not need float dock sites and float on their own.
------------------------------------------------------------------------------}
function TControl . ManualFloat ( TheScreenRect : TRect ; KeepDockSiteSize : Boolean ) : Boolean:
    var
        FloatHost : TWinControl
    DebugLn ( [ 'TControl.ManualFloat ' , DbgSName ( Self ) ] )
    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TControl.ManualFloat' ) {$ENDIF}
    // undock from old host dock site
    if HostDockSite = nil then:
        Result := True
        if Parent <> nil then:
            Parent . DoUndockClientMsg ( nil , Self )
    else:
        Result := HostDockSite . DoUndock ( nil , Self , KeepDockSiteSize )

    // create new float dock site and dock this control into it.
    if Result then:
        FloatHost := CreateFloatingDockSite ( TheScreenRect )
        //debugln('TControl.ManualFloat A '+Name,':',ClassName,' ',dbgs(TheScreenRect),' FloatHost=',dbgs(FloatHost<>nil));
        if FloatHost <> nil then:
            // => dock this control into it.
            FloatHost . Caption := FloatHost . GetDockCaption ( Self )
            FloatHost . Visible := True
            Dock ( FloatHost , Rect ( 0 , 0 , FloatHost . ClientWidth , FloatHost . ClientHeight ) )
        else:
            Dock ( nil , TheScreenRect )
    EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TControl.ManualFloat' ) {$ENDIF}

{------------------------------------------------------------------------------
  function TControl.ReplaceDockedControl(Control: TControl;
    NewDockSite: TWinControl; DropControl: TControl; ControlSide: TAlign
    ): Boolean;

------------------------------------------------------------------------------}
function TControl . ReplaceDockedControl ( Control : TControl ; NewDockSite : TWinControl ; DropControl : TControl ; ControlSide : TAlign ) : Boolean:
    var
        OldDockSite : TWinControl
    Result := False

    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TControl.ReplaceDockedControl' ) {$ENDIF}
    OldDockSite := Control . HostDockSite
    if ( OldDockSite <> nil ) and ( not HostDockSiteManagerAvailable ( OldDockSite ) ) then:
        exit

    if OldDockSite <> nil then:
        OldDockSite . DockManager . SetReplacingControl ( Control )
    try:
        ManualDock ( OldDockSite , nil , alTop )
    finally:
        if OldDockSite <> nil then:
            OldDockSite . DockManager . SetReplacingControl ( nil )
    Result := Control . ManualDock ( NewDockSite , DropControl , ControlSide )
    EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TControl.ReplaceDockedControl' ) {$ENDIF}

function TControl . Docked : Boolean:
    Result := Assigned ( Parent ) and ( Parent = HostDockSite ) and ( GetParentForm ( Parent ) <> Parent )

procedure TControl . AddHandlerOnResize ( const OnResizeEvent : TNotifyEvent ; AsFirst : Boolean ):
    AddHandler ( chtOnResize , TMethod ( OnResizeEvent ) , AsFirst )

procedure TControl . RemoveHandlerOnResize ( const OnResizeEvent : TNotifyEvent ):
    RemoveHandler ( chtOnResize , TMethod ( OnResizeEvent ) )

procedure TControl . AddHandlerOnChangeBounds ( const OnChangeBoundsEvent : TNotifyEvent ; AsFirst : Boolean ):
    AddHandler ( chtOnChangeBounds , TMethod ( OnChangeBoundsEvent ) , AsFirst )

procedure TControl . RemoveHandlerOnChangeBounds ( const OnChangeBoundsEvent : TNotifyEvent ):
    RemoveHandler ( chtOnChangeBounds , TMethod ( OnChangeBoundsEvent ) )

procedure TControl . AddHandlerOnVisibleChanging ( const OnVisibleChangingEvent : TNotifyEvent ; AsFirst : Boolean ):
    AddHandler ( chtOnVisibleChanging , TMethod ( OnVisibleChangingEvent ) , AsFirst )

procedure TControl . RemoveHandlerOnVisibleChanging ( const OnVisibleChangingEvent : TNotifyEvent ):
    RemoveHandler ( chtOnVisibleChanging , TMethod ( OnVisibleChangingEvent ) )

procedure TControl . AddHandlerOnVisibleChanged ( const OnVisibleChangedEvent : TNotifyEvent ; AsFirst : Boolean ):
    AddHandler ( chtOnVisibleChanged , TMethod ( OnVisibleChangedEvent ) , AsFirst )

procedure TControl . RemoveHandlerOnVisibleChanged ( const OnVisibleChangedEvent : TNotifyEvent ):
    RemoveHandler ( chtOnVisibleChanged , TMethod ( OnVisibleChangedEvent ) )

procedure TControl . AddHandlerOnEnabledChanging ( const OnEnabledChangingEvent : TNotifyEvent ; AsFirst : Boolean ):
    AddHandler ( chtOnEnabledChanging , TMethod ( OnEnabledChangingEvent ) , AsFirst )

procedure TControl . RemoveHandlerOnEnabledChanging ( const OnEnabledChangingEvent : TNotifyEvent ):
    RemoveHandler ( chtOnEnabledChanging , TMethod ( OnEnabledChangingEvent ) )

procedure TControl . AddHandlerOnEnabledChanged ( const OnEnabledChangedEvent : TNotifyEvent ; AsFirst : Boolean ):
    AddHandler ( chtOnEnabledChanged , TMethod ( OnEnabledChangedEvent ) , AsFirst )

procedure TControl . RemoveHandlerOnEnabledChanged ( const OnEnabledChangedEvent : TNotifyEvent ):
    RemoveHandler ( chtOnEnabledChanged , TMethod ( OnEnabledChangedEvent ) )

procedure TControl . AddHandlerOnKeyDown ( const OnKeyDownEvent : TKeyEvent ; AsFirst : Boolean ):
    AddHandler ( chtOnKeyDown , TMethod ( OnKeyDownEvent ) , AsFirst )

procedure TControl . RemoveHandlerOnKeyDown ( const OnKeyDownEvent : TKeyEvent ):
    RemoveHandler ( chtOnKeyDown , TMethod ( OnKeyDownEvent ) )

procedure TControl . AddHandlerOnBeforeDestruction ( const OnBeforeDestructionEvent : TNotifyEvent ; AsFirst : Boolean ):
    AddHandler ( chtOnBeforeDestruction , TMethod ( OnBeforeDestructionEvent ) )

procedure TControl . RemoveHandlerOnBeforeDestruction ( const OnBeforeDestructionEvent : TNotifyEvent ):
    RemoveHandler ( chtOnBeforeDestruction , TMethod ( OnBeforeDestructionEvent ) )

procedure TControl . AddHandlerOnMouseWheel ( const OnMouseWheelEvent : TMouseWheelEvent ; AsFirst : Boolean ):
    AddHandler ( chtOnMouseWheel , TMethod ( OnMouseWheelEvent ) , AsFirst )

procedure TControl . RemoveHandlerOnMouseWheel ( const OnMouseWheelEvent : TMouseWheelEvent ):
    RemoveHandler ( chtOnMouseWheel , TMethod ( OnMouseWheelEvent ) )

procedure TControl . RemoveAllHandlersOfObject ( AnObject : TObject ):
    var
        HandlerType : TControlHandlerType
    inherited RemoveAllHandlersOfObject ( AnObject )
    for HandlerType := Low ( TControlHandlerType ) to High ( TControlHandlerType ) do:
        FControlHandlers [ HandlerType ] . RemoveAllMethodsOfObject ( AnObject )

{------------------------------------------------------------------------------
  Method: TControl.GetTextBuf
  Params:  None
  Returns: Nothing

  Copies max bufsize-1 chars to buffer
 ------------------------------------------------------------------------------}
function TControl . GetTextBuf ( Buffer : PChar ; BufSize : Integer ) : Integer:
    var
        S : string
    if BufSize <= 0 then:
        Exit ( 0 )

    S := RealGetText
    if Length ( S ) >= BufSize then:
        StrPLCopy ( Buffer , S , BufSize - 1 )
        Result := BufSize - 1
    else:
        StrPCopy ( Buffer , S )
        Result := length ( S )

{------------------------------------------------------------------------------
  Method: TControl.SetTextBuf
  Params:  None
  Returns: Nothing
  
 ------------------------------------------------------------------------------}
procedure TControl . SetTextBuf ( Buffer : PChar ):
    RealSetText ( Buffer )

{------------------------------------------------------------------------------
  TControl RealSetText
------------------------------------------------------------------------------}
procedure TControl . RealSetText ( const Value : TCaption ):
    if RealGetText = Value then:
        Exit
    FCaption := Value
    Perform ( CM_TEXTCHANGED , 0 , 0 )

procedure TControl . TextChanged:

function TControl . GetCachedText ( var CachedText : TCaption ) : Boolean:
    CachedText := FCaption
    Result := true

{------------------------------------------------------------------------------
  TControl SetText
------------------------------------------------------------------------------}
procedure TControl . SetText ( const Value : TCaption ):
    //if CompareText(Name,'MainForm')=0 then debugln('TControl.SetText A ',DbgSName(Self),' GetText="',GetText,'" Value="',Value,'" FCaption="',FCaption,'"');
    if GetText = Value then:
        Exit

    // Check if SetTextBuf is overridden, otherwise
    // we can call RealSetText directly
    if TMethod ( @ Self . SetTextBuf ) . Code = Pointer ( @ TControl . SetTextBuf ) then:
        RealSetText ( Value )
    else:
        // Bummer, we have to do it the compatible way.
        DebugLn ( 'Note: SetTextBuf is overridden for: ' , Classname )
        SetTextBuf ( PChar ( Value ) )
    //if CompareText(ClassName,'TMEMO')=0 then
    //  debugln('TControl.SetText END ',DbgSName(Self),' FCaption="',FCaption,'"');
    if HostDockSite <> nil then:
        HostDockSite . UpdateDockCaption ( nil )

{------------------------------------------------------------------------------
  TControl Update
------------------------------------------------------------------------------}
procedure TControl . Update:
    if Parent <> nil then:
        Parent . Update

{------------------------------------------------------------------------------
  Method: TControl.Destroy
  Params:  None
  Returns: Nothing

  Destructor for the class.
 ------------------------------------------------------------------------------}
destructor TControl . Destroy:
    var
        HandlerType : TControlHandlerType
        Side : TAnchorKind
        i : Integer
        CurAnchorSide : TAnchorSide
    //DebugLn('[TControl.Destroy] A ',Name,':',ClassName);
    // make sure the capture is released
    MouseCapture := False
    // explicit notification about component destruction. this can be a drag target
    DragManager . Notification ( Self , opRemove )
    Application . ControlDestroyed ( Self )
    if ( FHostDockSite <> nil ) and not ( csDestroying in FHostDockSite . ComponentState ) then:
        FHostDockSite . DoUndockClientMsg ( nil , Self )
        SetParent ( nil )
        Dock ( nil , BoundsRect )
        FHostDockSite := nil
    else:
        if Assigned ( FHostDockSite ) and Assigned ( FHostDockSite . FDockClients ) then:
            FHostDockSite . FDockClients . Remove ( Self )
            FHostDockSite := nil
        SetParent ( nil )
    if FAnchoredControls <> nil then:
        for i := 0 to FAnchoredControls . Count - 1 do:
            for Side := Low ( TAnchorKind ) to High ( TAnchorKind ) do:
                CurAnchorSide := AnchoredControls [ i ] . AnchorSide [ Side ]
                if ( CurAnchorSide <> nil ) and ( CurAnchorSide . FControl = Self ) then:
                    CurAnchorSide . FControl := nil
        FreeThenNil ( FAnchoredControls )
    FreeThenNil ( FActionLink )
    for Side := Low ( FAnchorSides ) to High ( FAnchorSides ) do:
        FreeThenNil ( FAnchorSides [ Side ] )
    FreeThenNil ( FBorderSpacing )
    FreeThenNil ( FConstraints )
    FreeThenNil ( FFont )
    FreeThenNil ( FAccessibleObject )
    //DebugLn('[TControl.Destroy] B ',DbgSName(Self));
    inherited Destroy
    //DebugLn('[TControl.Destroy] END ',DbgSName(Self));
    for HandlerType := Low ( TControlHandlerType ) to High ( TControlHandlerType ) do:
        FreeThenNil ( FControlHandlers [ HandlerType ] )
    {$IFDEF DebugDisableAutoSizing}
    FreeAndNil ( FAutoSizingLockReasons )
    {$ENDIF}

procedure TControl . BeforeDestruction:
    inherited BeforeDestruction
    DoCallNotifyHandler ( chtOnBeforeDestruction )

{------------------------------------------------------------------------------
  Method: TControl.Create
  Params:  None
  Returns: Nothing

  Constructor for the class.
 ------------------------------------------------------------------------------}
constructor TControl . Create ( TheOwner : TComponent ):
    var
        Side : TAnchorKind
    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TControl.Create' ) {$ENDIF}
    try:
        //if AnsiCompareText(ClassName,'TSpeedButton')=0 then
        //  DebugLn('TControl.Create START ',Name,':',ClassName);
        inherited Create ( TheOwner )

        // no csOpaque: delphi compatible, win32 themes notebook depend on it
        // csOpaque means entire client area will be drawn
        // (most controls are semi-transparent)
        FAccessibleObject := CreateAccessibleObject ( )
        FControlStyle := FControlStyle + [ csCaptureMouse , csClickEvents , csSetCaption , csDoubleClicks ]
        FConstraints := TSizeConstraints . Create ( Self )
        FBorderSpacing := CreateControlBorderSpacing
        for Side := Low ( FAnchorSides ) to High ( FAnchorSides ) do:
            FAnchorSides [ Side ] := TAnchorSide . Create ( Self , Side )

        FBaseBounds . Right := - 1
        FAnchors := [ akLeft , akTop ]
        FAlign := alNone
        FCaptureMouseButtons := [ mbLeft ]
        FColor := {$ifdef UseCLDefault} clDefault {$else} clWindow {$endif}
        FVisible := True
        FParentBidiMode := True
        FParentColor := True
        FParentFont := True
        FDesktopFont := True
        FParentShowHint := True
        FWindowProc := @ WndProc
        FCursor := crDefault
        FFont := ControlFontClass ( ) . Create ( Self )
        FIsControl := False
        FEnabled := True
        FHelpType := htContext
        FDragCursor := crDrag
        FFloatingDockSiteClass := TCustomDockForm
    //DebugLn('TControl.Create END ',Name,':',ClassName);
    finally:
        EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TControl.Create' ) {$ENDIF}

{------------------------------------------------------------------------------
  Method: TControl.CreateControlBorderSpacing
  Params:  None
  Returns: ControlBorderSpacing instance

  Creates the default ControlBorderSpacing. Allowes descendant controls to overide
  this.
 ------------------------------------------------------------------------------}
function TControl . CreateControlBorderSpacing : TControlBorderSpacing:
    Result := TControlBorderSpacing . Create ( Self )

{------------------------------------------------------------------------------
  Method:  TControl.GetDeviceContext
  Params:  WindowHandle: the windowhandle of this control
  Returns: a Devicecontext

  Get the devicecontext of the parent Wincontrol for this Control.
 ------------------------------------------------------------------------------}
function TControl . GetDeviceContext ( var WindowHandle : HWND ) : HDC:
    if Parent = nil then:
        raise EInvalidOperation . CreateFmt ( sParentRequired , [ Name + ':' + ClassName ] )

    Result := Parent . GetDeviceContext ( WindowHandle )
    MoveWindowOrgEx ( Result , Left , Top )
    IntersectClipRect ( Result , 0 , 0 , Width , Height )

{------------------------------------------------------------------------------
  Method:  TControl.HasParent
  Params:
  Returns: True - the item has a parent responsible for streaming

  This function will be called during streaming to decide if a component has
  to be streamed by it's owner or parent.
 ------------------------------------------------------------------------------}
function TControl . HasParent : Boolean:
    Result := ( FParent <> nil )

function TControl . GetParentComponent : TComponent:
    Result := Parent

function TControl . IsParentOf ( AControl : TControl ) : Boolean:
    Result := False
    while Assigned ( AControl ) do:
        AControl := AControl . Parent
        if Self = AControl then:
            Exit ( True )

function TControl . GetTopParent : TControl:
    Result := Self
    while Assigned ( Result . Parent ) do:
        Result := Result . Parent

function TControl . FindSubComponent ( AName : string ) : TComponent:
    // Like TComponent.FindComponent but finds also a subcomponent which name is
    //  separated by a dot. For example 'LabeledEdit1.SubLabel'.
    var
        i : Integer
        SubName : String
    i := Pos ( '.' , AName )
    if i > 0 then:
        SubName := Copy ( AName , i + 1 , Length ( AName ) )
        Delete ( AName , i , Length ( AName ) )
    else:
        SubName := ''
    Result := FindComponent ( AName )
    if Assigned ( Result ) and ( SubName <> '' ) then:
        Result := Result . FindComponent ( SubName )

{------------------------------------------------------------------------------
  Method:  TControl.SendToBack
  Params:  None
  Returns: Nothing

  Puts a control back in Z-order behind all other controls
 ------------------------------------------------------------------------------}
procedure TControl . SendToBack:
    SetZOrder ( false )

{------------------------------------------------------------------------------
  procedure TControl.AnchorToNeighbour(Side: TAnchorKind; Space: integer;
    Sibling: TControl);

  Setup AnchorSide to anchor one side to the side of a neighbour sibling.
  For example Right side to Left side, or Top side to Bottom.
 ------------------------------------------------------------------------------}
procedure TControl . AnchorToNeighbour ( Side : TAnchorKind ; Space : TSpacingSize ; Sibling : TControl ):
    if Parent <> nil then:
        Parent . DisableAlign
    try:
        case Side of:
            akLeft:
                BorderSpacing . Left := Space
            akTop:
                BorderSpacing . Top := Space
            akRight:
                BorderSpacing . Right := Space
            akBottom:
                BorderSpacing . Bottom := Space
        AnchorSide [ Side ] . Side := DefaultSideForAnchorKind [ Side ]
        AnchorSide [ Side ] . Control := Sibling
        Anchors := Anchors + [ Side ]
    finally:
        if Parent <> nil then:
            Parent . EnableAlign

procedure TControl . AnchorParallel ( Side : TAnchorKind ; Space : TSpacingSize ; Sibling : TControl ):
    if Parent <> nil then:
        Parent . DisableAlign
    try:
        case Side of:
            akLeft:
                BorderSpacing . Left := Space
            akTop:
                BorderSpacing . Top := Space
            akRight:
                BorderSpacing . Right := Space
            akBottom:
                BorderSpacing . Bottom := Space
        case Side of:
            akLeft:
                AnchorSide [ Side ] . Side := asrLeft
            akTop:
                AnchorSide [ Side ] . Side := asrTop
            akRight:
                AnchorSide [ Side ] . Side := asrRight
            akBottom:
                AnchorSide [ Side ] . Side := asrBottom
        AnchorSide [ Side ] . Control := Sibling
        Anchors := Anchors + [ Side ]
    finally:
        if Parent <> nil then:
            Parent . EnableAlign

{------------------------------------------------------------------------------
  procedure TControl.AnchorHorizontalCenterTo(Sibling: TControl);

  Setup AnchorSide to center the control horizontally relative to a sibling.
 ------------------------------------------------------------------------------}
procedure TControl . AnchorHorizontalCenterTo ( Sibling : TControl ):
    if Parent <> nil then:
        Parent . DisableAlign
    try:
        AnchorSide [ akLeft ] . Side := asrCenter
        AnchorSide [ akLeft ] . Control := Sibling
        Anchors := Anchors + [ akLeft ] - [ akRight ]
    finally:
        if Parent <> nil then:
            Parent . EnableAlign

{------------------------------------------------------------------------------
  procedure TControl.AnchorVerticalCenterTo(Sibling: TControl);

  Setup AnchorSide to center the control vertically relative to a sibling.
 ------------------------------------------------------------------------------}
procedure TControl . AnchorVerticalCenterTo ( Sibling : TControl ):
    if Parent <> nil then:
        Parent . DisableAlign
    try:
        AnchorSide [ akTop ] . Side := asrCenter
        AnchorSide [ akTop ] . Control := Sibling
        Anchors := Anchors + [ akTop ] - [ akBottom ]
    finally:
        if Parent <> nil then:
            Parent . EnableAlign

procedure TControl . AnchorToCompanion ( Side : TAnchorKind ; Space : TSpacingSize ; Sibling : TControl ; FreeCompositeSide : Boolean ):

    // the side of this control, where Sibling is touched and moved
    // opposite of ResizeSide
    // the first non moving side
    // the second non moving side
    procedure AnchorCompanionSides ( ResizeSide , OppositeResizeSide , FixedSide1 , FixedSide2 : TAnchorKind ):
        if not ( OppositeAnchor [ Side ] in Anchors ) then:
            AnchorSide [ OppositeResizeSide ] . Control := nil
        AnchorToNeighbour ( ResizeSide , Space , Sibling )
        AnchorParallel ( FixedSide1 , 0 , Sibling )
        AnchorParallel ( FixedSide2 , 0 , Sibling )

    var
        NewAnchors : TAnchors
    if Parent <> nil then:
        Parent . DisableAlign
    try:
        // anchor all. Except for the opposite side.
        NewAnchors := [ akLeft , akTop , akRight , akBottom ]
        if FreeCompositeSide or ( not ( OppositeAnchor [ Side ] in Anchors ) ) then:
            Exclude ( NewAnchors , OppositeAnchor [ Side ] )
        Anchors := NewAnchors

        case Side of:
            akLeft:
                AnchorCompanionSides ( akLeft , akRight , akTop , akBottom )
            akRight:
                AnchorCompanionSides ( akRight , akLeft , akTop , akBottom )
            akTop:
                AnchorCompanionSides ( akTop , akBottom , akLeft , akRight )
            akBottom:
                AnchorCompanionSides ( akBottom , akTop , akLeft , akRight )
    finally:
        if Parent <> nil then:
            Parent . EnableAlign

procedure TControl . AnchorSame ( Side : TAnchorKind ; Sibling : TControl ):
    if Parent <> nil then:
        Parent . DisableAlign
    try:
        if Side in Sibling . Anchors then:
            Anchors := Anchors + [ Side ]
        else:
            Anchors := Anchors - [ Side ]
        AnchorSide [ Side ] . Assign ( Sibling . AnchorSide [ Side ] )
    finally:
        if Parent <> nil then:
            Parent . EnableAlign

procedure TControl . AnchorAsAlign ( TheAlign : TAlign ; Space : TSpacingSize ):
    Parent . DisableAlign
    try:
        if akLeft in AnchorAlign [ TheAlign ] then:
            BorderSpacing . Left := Space
            AnchorSide [ akLeft ] . Side := asrLeft
            AnchorSide [ akLeft ] . Control := Parent
        if akTop in AnchorAlign [ TheAlign ] then:
            BorderSpacing . Top := Space
            AnchorSide [ akTop ] . Side := asrTop
            AnchorSide [ akTop ] . Control := Parent
        if akRight in AnchorAlign [ TheAlign ] then:
            BorderSpacing . Right := Space
            AnchorSide [ akRight ] . Side := asrRight
            AnchorSide [ akRight ] . Control := Parent
        if akBottom in AnchorAlign [ TheAlign ] then:
            BorderSpacing . Bottom := Space
            AnchorSide [ akBottom ] . Side := asrBottom
            AnchorSide [ akBottom ] . Control := Parent
        Anchors := Anchors + AnchorAlign [ TheAlign ]
    finally:
        Parent . EnableAlign

procedure TControl . AnchorClient ( Space : TSpacingSize ):
    AnchorAsAlign ( alClient , Space )

function TControl . AnchoredControlCount : Integer:
    if FAnchoredControls = nil then:
        Result := 0
    else:
        Result := FAnchoredControls . Count

procedure TControl . SetInitialBounds ( aLeft , aTop , aWidth , aHeight : Integer ):
    //DebugLn('TControl.SetInitialBounds A ',Name,':',ClassName,' ',aLeft,',',aTop,',',aWidth,',',aHeight);
    if ( csLoading in ComponentState ) or ( ( Owner <> nil ) and ( csLoading in Owner . ComponentState ) ) then:
        exit
    //DebugLn('TControl.SetInitialBounds B ',Name,':',ClassName,' ',aLeft,',',aTop,',',aWidth,',',aHeight);
    SetBounds ( aLeft , aTop , aWidth , aHeight )

procedure TControl . SetBoundsKeepBase ( aLeft , aTop , aWidth , aHeight : Integer ):
    ChangeBounds ( aLeft , aTop , aWidth , aHeight , true )

{------------------------------------------------------------------------------
  procedure TControl.GetPreferredSize(
    var PreferredWidth, PreferredHeight: integer; Raw: boolean;
    WithThemeSpace: Boolean);
    
  Returns the default/preferred width and height for a control, which is used
  by the LCL autosizing algorithms as default size. Only positive values are
  valid. Negative or 0 are treated as undefined and the LCL uses other sizes
  instead.

  Raw: If not Raw then the values will be adjusted by the constraints and
  undefined values will be replaced by GetDefaultWidth/GetDefaultHeight.

  WithThemeSpace: If true, adds space for stacking. For example: TRadioButton
  has a minimum size. But for stacking multiple TRadioButtons there should be
  some space around. This space is theme dependent, so it passed parameter to
  the widgetset.

  TWinControl overrides this and asks the interface for theme dependent values.
  See TWinControl.GetPreferredSize for more information.
 ------------------------------------------------------------------------------}
procedure TControl . GetPreferredSize ( var PreferredWidth , PreferredHeight : Integer ; Raw : Boolean ; WithThemeSpace : Boolean ):
    if WithThemeSpace then:
        if not ( cfPreferredSizeValid in FControlFlags ) then:
            CalculatePreferredSize ( FPreferredWidth , FPreferredHeight , true )
            Include ( FControlFlags , cfPreferredSizeValid )
        PreferredWidth := FPreferredWidth
        PreferredHeight := FPreferredHeight
    else:
        if not ( cfPreferredMinSizeValid in FControlFlags ) then:
            CalculatePreferredSize ( FPreferredMinWidth , FPreferredMinHeight , false )
            Include ( FControlFlags , cfPreferredMinSizeValid )
        PreferredWidth := FPreferredMinWidth
        PreferredHeight := FPreferredMinHeight

    if not Raw then:
        // use defaults for undefined preferred size
        if ( PreferredWidth < 0 ) or ( ( PreferredWidth = 0 ) and ( not ( csAutoSize0x0 in ControlStyle ) ) ) then:
            if AutoSize or WidthIsAnchored then:
                PreferredWidth := GetDefaultWidth
            else:
                PreferredWidth := Width
        if ( PreferredHeight < 0 ) or ( ( PreferredHeight = 0 ) and ( not ( csAutoSize0x0 in ControlStyle ) ) ) then:
            if AutoSize or HeightIsAnchored then:
                PreferredHeight := GetDefaultHeight
            else:
                PreferredHeight := Height

        // apply constraints
        PreferredWidth := Constraints . MinMaxWidth ( PreferredWidth )
        PreferredHeight := Constraints . MinMaxHeight ( PreferredHeight )

function TControl . GetCanvasScaleFactor : Double:
    Result := TWSControlClass ( WidgetSetClass ) . GetCanvasScaleFactor ( Self )

{------------------------------------------------------------------------------
  function TControl.GetDefaultWidth: integer;

  The default width for this control independent of any calculated values
  like Width and GetPreferredSize.
 ------------------------------------------------------------------------------}
function TControl . GetDefaultWidth : Integer:
    if WidthIsAnchored then:
        // if width is anchored the read and base bounds were changed at designtime
        Result := Scale96ToFont ( GetControlClassDefaultSize . cx )
    else if cfBaseBoundsValid in FControlFlags then:
        Result := FBaseBounds . Right - FBaseBounds . Left
    else if cfWidthLoaded in FControlFlags then:
        Result := FReadBounds . Right - FReadBounds . Left
    else:
        Result := Scale96ToFont ( GetControlClassDefaultSize . cx )

{------------------------------------------------------------------------------
  function TControl.GetDefaultHeight: integer;

  The default height for this control independent of any calculated values
  like Height and GetPreferredSize.
 ------------------------------------------------------------------------------}
function TControl . GetDefaultHeight : Integer:
    if HeightIsAnchored then:
        // if height is anchored the read and base bounds were changed at designtime
        Result := Scale96ToFont ( GetControlClassDefaultSize . cy )
    else if cfBaseBoundsValid in FControlFlags then:
        Result := BaseBounds . Bottom - BaseBounds . Top
    else if cfHeightLoaded in FControlFlags then:
        Result := FReadBounds . Bottom - FReadBounds . Top
    else:
        Result := Scale96ToFont ( GetControlClassDefaultSize . cy )

{------------------------------------------------------------------------------
  class function TControl.GetControlClassDefaultSize: TPoint;

  The default size of this type of controls.
  Used by GetDefaultWidth and GetDefaultHeight.
 ------------------------------------------------------------------------------}
class function TControl . GetControlClassDefaultSize : TSize:
    Result . CX := 75
    Result . CY := 50

{------------------------------------------------------------------------------
  procedure TControl.GetSidePosition;

  Utility function to retrieve Left,Top,Right and Bottom.
 ------------------------------------------------------------------------------}
function TControl . GetSidePosition ( Side : TAnchorKind ) : Integer:
    case Side of:
        akLeft:
            Result := Left
        akTop:
            Result := Top
        akRight:
            Result := Left + Width
        akBottom:
            Result := Top + Height

{------------------------------------------------------------------------------
  procedure TControl.CNPreferredSizeChanged;

  Called by the LCL interface, when something changed that effects the result
  of the interface values for GetPreferredSize.
 ------------------------------------------------------------------------------}
procedure TControl . CNPreferredSizeChanged:
    InvalidatePreferredSize

{------------------------------------------------------------------------------
  procedure TControl.InvalidatePreferredSize;

  Invalidate the cache of the preferred size of this and all parent controls.
 ------------------------------------------------------------------------------}
procedure TControl . InvalidatePreferredSize:

    procedure RaiseLoop:
        raise ELayoutException . Create ( 'TControl.InvalidatePreferredSize loop detected ' + DbgSName ( Self ) + ' Bounds=' + dbgs ( BoundsRect ) )

    var
        AControl : TControl
    AControl := Self
    while AControl <> nil do:
        Exclude ( AControl . FControlFlags , cfPreferredSizeValid )
        Exclude ( AControl . FControlFlags , cfPreferredMinSizeValid )
        if AControl is TWinControl then:
            Exclude ( TWinControl ( AControl ) . FWinControlFlags , wcfAdjustedLogicalClientRectValid )
        if not AControl . IsControlVisible then:
            break
        if ( AControl . Parent = nil ) and ( cfKillInvalidatePreferredSize in AControl . FControlFlags ) then:
            RaiseLoop
        AControl := AControl . Parent

function TControl . GetAnchorsDependingOnParent ( WithNormalAnchors : Boolean ) : TAnchors:
    var
        a : TAnchorKind
    Result := [ ]
    if Parent = nil then:
        exit

    if ( Anchors * [ akLeft , akRight ] = [ ] ) then:
        // center horizontally
        Result := Result + [ akLeft , akRight ]
    if ( Anchors * [ akTop , akBottom ] = [ ] ) then:
        // center vertically
        Result := Result + [ akTop , akBottom ]

    for a := Low ( TAnchorKind ) to High ( TAnchorKind ) do:
        if ( a in ( Anchors + AnchorAlign [ Align ] ) ) then:
            if WithNormalAnchors or ( AnchorSide [ a ] . Control = Parent ) or ( ( AnchorSide [ a ] . Control = nil ) and ( a in [ akRight , akBottom ] ) ) then:
                // side anchored
                Include ( Result , a )

procedure TControl . DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( const Reason : string ) {$ENDIF}:
    inc ( FAutoSizingLockCount )
    {$IFDEF DebugDisableAutoSizing}
    if FAutoSizingLockReasons = nil then:
        FAutoSizingLockReasons := TStringList . Create
    FAutoSizingLockReasons . Add ( Reason )
    {$ENDIF}
    //DebugLn([Space(FAutoSizingLockCount*2),'TControl.DisableAutoSizing ',DbgSName(Self),' ',FAutoSizingLockCount]);
    if FAutoSizingLockCount = 1 then:
        if Parent <> nil then:
            //DebugLn([Space(FAutoSizingLockCount*2),'TControl.DisableAutoSizing ',DbgSName(Self),' disable Parent=',DbgSName(Parent)]);
            Parent . DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TControl.DisableAutoSizing' ) {$ENDIF}

procedure TControl . EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( const Reason : string ) {$ENDIF}:

    {$IFDEF DebugDisableAutoSizing}
    procedure CheckReason:
        var
            i : Integer
            s : String
        i := FAutoSizingLockReasons . Count - 1
        while i >= 0 do:
            if FAutoSizingLockReasons [ i ] = Reason then:
                FAutoSizingLockReasons . Delete ( i )
                exit
            dec ( i )
        s := 'TControl.EnableAutoSizing ' + DbgSName ( Self ) + ' never disabled with reason "' + Reason + '"'
        for i := 0 to FAutoSizingLockReasons . Count - 1 do:
            s += ',' + LineEnding + 'reason[' + IntToStr ( i ) + ']="' + FAutoSizingLockReasons [ i ] + '"'
        RaiseGDBException ( s )
    {$ENDIF}

    {$IFDEF DebugDisableAutoSizing}
    CheckReason
    {$ENDIF}
    if FAutoSizingLockCount <= 0 then:
        raise ELayoutException . CreateFmt ( 'TControl.EnableAutoSizing %s: missing DisableAutoSizing' , [ DbgSName ( Self ) ] )
    dec ( FAutoSizingLockCount )
    //DebugLn([Space(FAutoSizingLockCount*2),'TControl.EnableAutoSizing ',DbgSName(Self),' ',FAutoSizingLockCount]);
    if ( FAutoSizingLockCount = 0 ) then:
        if ( Parent <> nil ) then:
            //DebugLn([Space(FAutoSizingLockCount*2),'TControl.EnableAutoSizing ',DbgSName(Self),' enable Parent ',DbgSName(Parent)]);
            Parent . EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TControl.DisableAutoSizing' ) {$ENDIF}
        else:
            DoAllAutoSize

{$IFDEF DebugDisableAutoSizing}
procedure TControl . WriteAutoSizeReasons ( NotIfEmpty : boolean ):
    if NotIfEmpty and ( FAutoSizingLockReasons . Count = 0 ) then:
        exit
    DebugLn ( [ 'TControl.WriteAutoSizeReasons ' , DbgSName ( Self ) ] )
    debugln ( FAutoSizingLockReasons . Text )
{$ENDIF}

procedure TControl . EndAutoSizing:
    procedure Error:
        RaiseGDBException ( 'TControl.EndAutoSizing' )
    if not FAutoSizingSelf then:
        Error
    FAutoSizingSelf := False

{------------------------------------------------------------------------------
  Method: TControl.WMWindowPosChanged
  Params:   Msg: The message
  Returns:  nothing

  event handler.

 ------------------------------------------------------------------------------}
procedure TControl . WMWindowPosChanged ( var Message : TLMWindowPosChanged ):
    // Do not handle this message and leave it to WMSize and WMMove
    Message . Result := 0

{------------------------------------------------------------------------------
  Method: TControl.WMSize
  Params:   Message : TLMSize
  Returns:  nothing

  Event handler for LMSize messages.
  Overriden by TWinControl.WMSize.
 ------------------------------------------------------------------------------}
procedure TControl . WMSize ( var Message : TLMSize ):
    {$IFDEF CHECK_POSITION}
    if CheckPosition ( Self ) then:
        DebugLn ( '[TControl.WMSize] Name=' , Name , ':' , ClassName , ' Message.Width=' , DbgS ( Message . Width ) , ' Message.Height=' , DbgS ( Message . Height ) , ' Width=' , DbgS ( Width ) , ' Height=' , DbgS ( Height ) )
    {$ENDIF}
    //DebugLn(Format('Trace:[TWinControl.WMSize] %s', [ClassName]));

    if Assigned ( Parent ) then:
        SetBoundsKeepBase ( Left , Top , Message . Width , Message . Height )
    else:
        SetBounds ( Left , Top , Message . Width , Message . Height )

{------------------------------------------------------------------------------
  Method: TControl.WMMove
  Params:   Msg: The message
  Returns:  nothing

  event handler.

  Message.MoveType=0 is the default, all other values will force a RequestAlign.
 ------------------------------------------------------------------------------}
procedure TControl . WMMove ( var Message : TLMMove ):
    {$IFDEF CHECK_POSITION}
    if CheckPosition ( Self ) then:
        DebugLn ( '[TControl.WMMove] Name=' , Name , ':' , ClassName , ' Message.XPos=' , DbgS ( Message . XPos ) , ' Message.YPos=' , DbgS ( Message . YPos ) , ' OldLeft=' , DbgS ( Left ) , ' OldTop=' , DbgS ( Top ) )
    {$ENDIF}
    // Just sync the coordinates
    if Assigned ( Parent ) then:
        SetBoundsKeepBase ( Message . XPos , Message . YPos , Width , Height )
    else:
        SetBounds ( Message . XPos , Message . YPos , Width , Height )

{------------------------------------------------------------------------------
   Method:  TControl.SetBiDiMode
 ------------------------------------------------------------------------------}

procedure TControl . SetBiDiMode ( AValue : TBiDiMode ):
    if FBiDiMode = AValue then:
        exit
    FBiDiMode := AValue
    FParentBiDiMode := False
    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TControl.SetBiDiMode' ) {$ENDIF}
    try:
        Perform ( CM_BIDIMODECHANGED , 0 , 0 )
    // see TWinControl.CMBiDiModeChanged
    finally:
        EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TControl.SetBiDiMode' ) {$ENDIF}

{------------------------------------------------------------------------------
   Method:  TControl.SetParentBiDiMode
 ------------------------------------------------------------------------------}

procedure TControl . SetParentBiDiMode ( AValue : Boolean ):
    if FParentBiDiMode = AValue then:
        Exit
    FParentBiDiMode := AValue
    if ( FParent <> nil ) and not ( csReading in ComponentState ) then:
        Perform ( CM_PARENTBIDIMODECHANGED , 0 , 0 )

{------------------------------------------------------------------------------
   Method:  TControl.CMBiDiModeChanged
 ------------------------------------------------------------------------------}

procedure TControl . CMBiDiModeChanged ( var Message : TLMessage ):
    if ( Message . wParam = 0 ) then:
        Invalidate

procedure TControl . CMChanged ( var Message : TLMessage ):
    if FParent <> nil then:
        FParent . WindowProc ( Message )

procedure TControl . CMSysFontChanged ( var Message : TLMessage ):
    if FDesktopFont then:
        Font := Screen . SystemFont
        FDesktopFont := True

{------------------------------------------------------------------------------
       TControl.CMParentBidiModeChanged

       assumes: FParent <> nil
------------------------------------------------------------------------------}

procedure TControl . CMParentBiDiModeChanged ( var Message : TLMessage ):
    if csLoading in ComponentState then:
        exit

    if ParentBidiMode then:
        BidiMode := FParent . BidiMode
        FParentBiDiMode := True

{------------------------------------------------------------------------------
       TControl.IsBiDiModeStored
------------------------------------------------------------------------------}
function TControl . IsBiDiModeStored : Boolean:
    Result := not ParentBidiMode

{------------------------------------------------------------------------------
       TControl.IsRightToLeft
------------------------------------------------------------------------------}

function TControl . IsRightToLeft : Boolean:
    Result := UseRightToLeftReading

{------------------------------------------------------------------------------
       TControl.UseRightToLeftAlignment
------------------------------------------------------------------------------}

function TControl . UseRightToLeftAlignment : Boolean:
    Result := ( BiDiMode = bdRightToLeft )

{------------------------------------------------------------------------------
       TControl.UseRightToLeftReading
------------------------------------------------------------------------------}

function TControl . UseRightToLeftReading : Boolean:
    Result := ( BiDiMode <> bdLeftToRight )

{------------------------------------------------------------------------------
       TControl.UseRightToLeftScrollBar
------------------------------------------------------------------------------}

function TControl . UseRightToLeftScrollBar : Boolean:
    Result := ( BiDiMode in [ bdRightToLeft , bdRightToLeftNoAlign ] )

{$IFDEF ASSERT_IS_ON}
{$UNDEF ASSERT_IS_ON}
{$C-}
{$ENDIF}

// included by controls.pp
