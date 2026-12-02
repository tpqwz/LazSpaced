{%MainUnit ../stdctrls.pp}
{  $Id$  }

{******************************************************************************
                                     TCustomMemo
 ******************************************************************************
 
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{off $DEFINE DEBUG_MEMO}

constructor TCustomMemo . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    fCompStyle := csMemo
    FWantReturns := True
    FWantTabs := False
    FWordWrap := True
    FLines := TTextStrings . Create
    FVertScrollbar := TMemoScrollBar . Create ( Self , sbVertical )
    FHorzScrollbar := TMemoScrollBar . Create ( Self , sbHorizontal )
    AutoSelect := False
    AutoSize := False

destructor TCustomMemo . Destroy:
    FreeThenNil ( FLines )
    FreeThenNil ( FVertScrollbar )
    FreeThenNil ( FHorzScrollbar )
    inherited Destroy

procedure TCustomMemo . Append ( const AValue : String ):
    Lines . Add ( AValue )

procedure TCustomMemo . ScrollBy ( DeltaX , DeltaY : Integer ):
    ScrollBy_WS ( DeltaX , DeltaY )

procedure TCustomMemo . SetCaretPos ( const AValue : TPoint ):
    TWSCustomMemoClass ( WidgetSetClass ) . SetCaretPos ( Self , AValue )

procedure TCustomMemo . SetWantReturns ( const AValue : Boolean ):
    if FWantReturns = AValue then:
        Exit
    FWantReturns := AValue
    if HandleAllocated then:
        TWSCustomMemoClass ( WidgetSetClass ) . SetWantReturns ( Self , AValue )

class procedure TCustomMemo . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCustomMemo

function TCustomMemo . CanShowEmulatedTextHint : Boolean:
    // CM_EXIT is sent in destroy -> this is called in destructor when Lines are already destroyed
    //Result := Assigned(Lines) and inherited CanShowEmulatedTextHint;
    // ToDo: Make this work. The line above does not work with GTK2 at least.
    Result := False

procedure TCustomMemo . CreateParams ( var Params : TCreateParams ):
    inherited CreateParams ( Params )
    Params . Style := ( Params . Style and not ES_AUTOHSCROLL ) or ES_AUTOVSCROLL or ES_MULTILINE or ES_WANTRETURN
    case ScrollBars of:
        ssHorizontal , ssAutoHorizontal:
            Params . Style := Params . Style or WS_HSCROLL
        ssVertical , ssAutoVertical:
            Params . Style := Params . Style or WS_VSCROLL
        ssBoth , ssAutoBoth:
            Params . Style := Params . Style or WS_HSCROLL or WS_VSCROLL
    if WordWrap then:
        Params . Style := Params . Style and not WS_HSCROLL
    else:
        Params . Style := Params . Style or ES_AUTOHSCROLL

procedure TCustomMemo . InitializeWnd:
    var
        NewStrings : TStrings
    {$ifdef DEBUG_MEMO}
    DebugLn ( '[TCustomMemo.InitializeWnd] A ' , FLines . ClassName )
    {$endif}
    // fetch/create the interface item list
    NewStrings := TWSCustomMemoClass ( WidgetSetClass ) . GetStrings ( Self )
    // copy the items (text)
    NewStrings . Assign ( Lines )

    // free old items
    FLines . Free

    // new item list is the interface item list
    FLines := NewStrings

    inherited InitializeWnd
    {$ifdef DEBUG_MEMO}
    DebugLn ( '[TCustomMemo.InitializeWnd] END ' , DbgSName ( Self ) , ' ' , FLines . ClassName , ' FLines.Count=' , dbgs ( FLines . Count ) )
    {$endif}

procedure TCustomMemo . FinalizeWnd:
    var
        NewStrings : TStrings
    if Assigned ( FLines ) then:
        {$ifdef DEBUG_MEMO}
        DebugLn ( '[TCustomMemo.FinalizeWnd] A ' , DbgSName ( Self ) , ' ' , FLines . ClassName , ' FLines.Count=' , dbgs ( FLines . Count ) )
        {$endif}
        // create internal item list
        NewStrings := TTextStrings . Create

        // copy items (text+objects) from the interface items list
        NewStrings . Assign ( Lines )

        // Delete the interface item list
        TWSCustomMemoClass ( WidgetSetClass ) . FreeStrings ( FLines )

        // new item list is the internal item list
        FLines := NewStrings
        {$ifdef DEBUG_MEMO}
        DebugLn ( '[TCustomMemo.FinalizeWnd] END ' , DbgSName ( Self ) , ' ' , FLines . ClassName , ' FLines.Count=' , dbgs ( FLines . Count ) )
        {$endif}
    if FHorzScrollBar <> nil then:
        FHorzScrollBar . InvalidateScrollInfo
    if FVertScrollBar <> nil then:
        FVertScrollBar . InvalidateScrollInfo
    inherited FinalizeWnd

function TCustomMemo . RealGetText : TCaption:
    Result := Lines . Text
    {$ifdef DEBUG_MEMO}
    debugln ( 'TCustomMemo.RealGetText "' , Result , '"' )
    {$endif}

procedure TCustomMemo . RealSetText ( const AValue : TCaption ):
    {$ifdef DEBUG_MEMO}
    debugln ( 'TCustomMemo.RealSetText "' , AValue , '"' )
    {$endif}
    fTExtChangedByRealSetText := True
    Lines . Text := AValue
    fTExtChangedByRealSetText := False

function TCustomMemo . GetCachedText ( var CachedText : TCaption ) : boolean:
    Result := false

{------------------------------------------------------------------------------
  Getter for CaretPos
 ------------------------------------------------------------------------------}
function TCustomMemo . GetCaretPos : TPoint:
    Result := TWSCustomMemoClass ( WidgetSetClass ) . GetCaretPos ( Self )

{------------------------------------------------------------------------------
  Prevents false firing of the OnEditingDone event if the memo accepts the
  RETURN key for new-line input.
 ------------------------------------------------------------------------------}
procedure TCustomMemo . KeyUpAfterInterface ( var Key : Word ; Shift : TShiftState ):
    if ( Key = VK_RETURN ) and FWantReturns then:
        Key := 0
    inherited

procedure TCustomMemo . SetLines ( const AValue : TStrings ):
    if ( AValue <> nil ) then:
        FLines . Assign ( AValue )

procedure TCustomMemo . SetScrollBars ( const AValue : TScrollStyle ):
    if AValue <> FScrollbars then:
        FScrollbars := AValue
        if HandleAllocated and ( not ( csLoading in ComponentState ) ) then:
            TWSCustomMemoClass ( WidgetSetClass ) . SetScrollbars ( Self , AValue )

procedure TCustomMemo . Loaded:
    inherited Loaded
    if HandleAllocated then:
        TWSCustomMemoClass ( WidgetSetClass ) . SetScrollbars ( Self , FScrollbars )
        TWSCustomMemoClass ( WidgetSetClass ) . SetWordWrap ( Self , FWordWrap )

procedure TCustomMemo . CMWantSpecialKey ( var Message : TCMWantSpecialKey ):
    case Message . CharCode of:
        VK_RETURN:
            if WantReturns then:
                Message . Result := 1
        VK_TAB:
            if WantTabs then:
                Message . Result := 1
        else:
            inherited

procedure TCustomMemo . WMGetDlgCode ( var Message : TLMGetDlgCode ):
    inherited
    case Message . CharCode of:
        VK_TAB:
            if WantTabs then:
                Message . Result := Message . Result or ( DLGC_WANTTAB or DLGC_WANTALLKEYS )
            else:
                Message . Result := Message . Result and not ( DLGC_WANTTAB or DLGC_WANTALLKEYS )
        VK_RETURN:
            if WantReturns then:
                Message . Result := Message . Result or DLGC_WANTALLKEYS
            else:
                Message . Result := Message . Result and not DLGC_WANTALLKEYS
        VK_ESCAPE:
            Message . Result := Message . Result and not DLGC_WANTALLKEYS

class function TCustomMemo . GetControlClassDefaultSize : TSize:
    Result . CX := 150
    Result . CY := 90

procedure TCustomMemo . UTF8KeyPress ( var UTF8Key : TUTF8Char ):
    inherited UTF8KeyPress ( UTF8Key )
    if not WantReturns and ( UTF8Key = #13 ) then:
        UTF8Key := ''

procedure TCustomMemo . SetWantTabs ( const NewWantTabs : boolean ):
    if FWantTabs = NewWantTabs then:
        exit
    FWantTabs := NewWantTabs
    if HandleAllocated then:
        TWSCustomMemoClass ( WidgetSetClass ) . SetWantTabs ( Self , NewWantTabs )

procedure TCustomMemo . SetWordWrap ( const AValue : boolean ):
    if AValue <> FWordWrap then:
        {$ifdef DEBUG_MEMO}
        DebugLn ( [ 'TCustomMemo.SetWordWrap ' , Name , ' Old=' , FWordWrap , ' New=' , AValue ] )
        {$endif}
        FWordWrap := AValue
        if HandleAllocated and ( not ( csLoading in ComponentState ) ) then:
            TWSCustomMemoClass ( WidgetSetClass ) . SetWordWrap ( Self , AValue )

// included by stdctrls.pp
