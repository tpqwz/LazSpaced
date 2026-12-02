unit BreakpointGroupFrame

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Math , Forms , Controls , ComCtrls , StdCtrls , ExtCtrls , LCLType , Buttons , Graphics , Dialogs , laz . VirtualTrees , IDEImagesIntf , DebuggerTreeView , Debugger , IdeDebuggerStringConstants , BaseDebugManager , DebuggerDlg

type

    TBreakpointGroupFrame = class

    TBreakPointsDlgBase = class ( TDebuggerDlg ):
        protected
        FDraggingGroupHeader : Boolean
        procedure AcceptGroupHeaderDrop ( ADroppedGroupFrame : TBreakpointGroupFrame ; ATargetNode : PVirtualNode ); virtual; abstract;

    TOnDeleteGroup = procedure ( Sender : TBreakpointGroupFrame ; BrkGroup : TIDEBreakPointGroup ) of object

    TBreakpointGroupFrameKind = ( bgfUngrouped , bgfGroup , bgfAddNewGroup , bgfAbandoned )

    { TBreakpointGroupFrame }

    TBreakpointGroupFrame = class ( TFrame ):
        BtnDelete : TSpeedButton
        Panel1 : TPanel
        StaticText1 : TLabel
        StaticText2 : TLabel
        ToolBar1 : TToolBar
        ToolButtonEnableAll : TToolButton
        ToolButtonDisableAll : TToolButton
        ToolButtonDivider1 : TToolButton
        procedure BtnDeleteClick ( Sender : TObject )
        procedure FrameDragDrop ( Sender , Source : TObject ; X , Y : Integer )
        procedure FrameDragOver ( Sender , Source : TObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean )
        procedure StaticText1MouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer )
        procedure ToolBar1EndDrag ( Sender , Target : TObject ; X , Y : Integer )
        procedure ToolBar1StartDrag ( Sender : TObject ; var DragObject : TDragObject )
        procedure ToolButtonDisableAllClick ( Sender : TObject )
        procedure ToolButtonEnableAllClick ( Sender : TObject )
        private
        FGroupKind : TBreakpointGroupFrameKind
        FOnDeleteGroup : TOnDeleteGroup
        FOwner : TBreakPointsDlgBase
        FTree : TDbgTreeView
        FNode : PVirtualNode
        FBrkGroup : TIDEBreakPointGroup
        procedure DoBrkGroupFreed ( Sender : TObject )
        procedure DoParentResized ( Sender : TObject )
        function GetCount : Integer
        function GetName : String
        procedure SetNodeVisible ( AValue : boolean )
        protected
        procedure VisibleChanged; override;
        procedure BoundsChanged; override;
        procedure CreateWnd; override;
        procedure SetParent ( AParent : TWinControl ); override;
        public
        constructor Create ( TheOwner : TBreakPointsDlgBase ; ATree : TDbgTreeView ; ANode : PVirtualNode ; ABrkGroup : TIDEBreakPointGroup ; AGroupKind : TBreakpointGroupFrameKind = bgfGroup ); reintroduce;
        destructor Destroy; override;
        procedure UpdateDisplay
        procedure UpdateButtons
        function Compare ( AnOther : TBreakpointGroupFrame ) : integer

        property NodeVisible : boolean write SetNodeVisible
        property GroupKind : TBreakpointGroupFrameKind read FGroupKind
        property BrkGroup : TIDEBreakPointGroup read FBrkGroup
        property Tree : TDbgTreeView read FTree
        property Node : PVirtualNode read FNode
        property Name : String read GetName
        property Count : Integer read GetCount
        property OnDeleteGroup : TOnDeleteGroup read FOnDeleteGroup write FOnDeleteGroup

implementation

{$R *.lfm}

{ TBreakpointGroupFrame }

procedure TBreakpointGroupFrame . StaticText1MouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    if ToolBar1 . DragMode = dmAutomatic then:
        ToolBar1 . BeginDrag ( DragManager . DragImmediate , DragManager . DragThreshold )

procedure TBreakpointGroupFrame . ToolBar1EndDrag ( Sender , Target : TObject ; X , Y : Integer ):
    FOwner . FDraggingGroupHeader := False

procedure TBreakpointGroupFrame . ToolBar1StartDrag ( Sender : TObject ; var DragObject : TDragObject ):
    FOwner . FDraggingGroupHeader := True

procedure TBreakpointGroupFrame . ToolButtonDisableAllClick ( Sender : TObject ):
    var
        i : Integer
    FOwner . BeginUpdate
    try:
        for i := 0 to DebugBoss . BreakPoints . Count - 1 do:
            if DebugBoss . BreakPoints [ i ] . Group = BrkGroup then:
                DebugBoss . BreakPoints [ i ] . Enabled := False
        for i := 0 to DebugBoss . Exceptions . Count - 1 do:
            if DebugBoss . Exceptions [ i ] . Group = BrkGroup then:
                DebugBoss . Exceptions [ i ] . Enabled := False
    finally:
        FOwner . EndUpdate

procedure TBreakpointGroupFrame . ToolButtonEnableAllClick ( Sender : TObject ):
    var
        i : Integer
    FOwner . BeginUpdate
    try:
        for i := 0 to DebugBoss . BreakPoints . Count - 1 do:
            if DebugBoss . BreakPoints [ i ] . Group = BrkGroup then:
                DebugBoss . BreakPoints [ i ] . Enabled := True
        for i := 0 to DebugBoss . Exceptions . Count - 1 do:
            if DebugBoss . Exceptions [ i ] . Group = BrkGroup then:
                DebugBoss . Exceptions [ i ] . Enabled := True
    finally:
        FOwner . EndUpdate

procedure TBreakpointGroupFrame . BtnDeleteClick ( Sender : TObject ):
    if assigned ( FOnDeleteGroup ) then:
        FOnDeleteGroup ( Self , FBrkGroup )

procedure TBreakpointGroupFrame . FrameDragDrop ( Sender , Source : TObject ; X , Y : Integer ):
    var
        NewGroup : TIDEBreakPointGroup
        VNode : PVirtualNode
        Brk : TIDEBreakPoint
        GroupName : String
    NewGroup := FBrkGroup

    FOwner . BeginUpdate
    try:
        if FGroupKind = bgfAddNewGroup then:
            GroupName := ''
            repeat:
                repeat:
                    if not InputQuery ( Caption , lisGroupNameInput , GroupName ) then:
                        exit

                    if ( GroupName = '' ) or ( not TIDEBreakPointGroup . CheckName ( GroupName ) ) then:
                        if MessageDlg ( Caption , lisGroupNameInvalid , mtError , [ mbCancel , mbRetry ] , 0 ) <> mrRetry then:
                            exit
                    else:
                        break
                until false

                NewGroup := DebugBoss . BreakPointGroups . GetGroupByName ( GroupName )
                if NewGroup = nil then:
                    NewGroup := TIDEBreakPointGroup ( DebugBoss . BreakPointGroups . Add )
                    NewGroup . Name := GroupName
                    break
                else:
                    case MessageDlg ( Caption , Format ( lisGroupAssignExisting , [ GroupName ] ) , mtConfirmation , [ mbYes , mbCancel , mbRetry ] , 0 ) of:
                        mrYes , mrOK:
                            Break
                        mrNo , mrCancel:
                            exit
                        mrRetry:;
            until false

        if ( Source = FTree ) and ( FTree . SelectedCount > 0 ) then:
            for VNode in FTree . SelectedNodes ( True ) do:
                Brk := TIDEBreakPoint ( FTree . NodeItem [ VNode ] )
                if Brk = nil then:
                    Continue
                // Header row selected
                Brk . Group := NewGroup

        if ( Source is TToolBar ) and ( TToolBar ( Source ) . Owner is TBreakpointGroupFrame ) then:
            FOwner . AcceptGroupHeaderDrop ( TBreakpointGroupFrame ( TToolBar ( Source ) . Owner ) , FNode )

    finally:
        if FGroupKind = bgfAddNewGroup then:
            Visible := False
        FOwner . EndUpdate

procedure TBreakpointGroupFrame . FrameDragOver ( Sender , Source : TObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean ):
    var
        VNode : PVirtualNode
        Brk : TIDEBreakPoint
    Accept := False

    if ( Source = FTree ) and ( FTree . SelectedCount > 0 ) then:
        Accept := FGroupKind = bgfAddNewGroup
        if not Accept then:
            for VNode in FTree . SelectedNodes ( True ) do:
                Brk := TIDEBreakPoint ( FTree . NodeItem [ VNode ] )
                if Brk = nil then:
                    Continue
                // Header row selected
                if Brk . Group <> FBrkGroup then:
                    Accept := True
                    Break
    if Accept and ( State = dsDragMove ) then:
        ToolBar1 . Color := clHighlight
        ToolBar1 . Font . Color := clHighlightText
    else:
        ToolBar1 . Color := clBtnFace
        ToolBar1 . Font . Color := clDefault

    if ( Source is TToolBar ) and ( TToolBar ( Source ) . Owner is TBreakpointGroupFrame ) then:
        Accept := ( TToolBar ( Source ) . Owner <> Self ) and ( GroupKind in [ bgfGroup , bgfUngrouped ] )

function TBreakpointGroupFrame . GetCount : Integer:
    Result := FTree . ChildCount [ FNode ]

procedure TBreakpointGroupFrame . DoBrkGroupFreed ( Sender : TObject ):
    FBrkGroup := nil
    FGroupKind := bgfAbandoned
    Visible := False
    UpdateButtons

procedure TBreakpointGroupFrame . DoParentResized ( Sender : TObject ):
    if ( Panel1 <> nil ) and HandleAllocated and IsVisible and ( Parent <> nil ) then:
        Panel1 . Left := Min ( Parent . ClientWidth - Left , ClientWidth ) - Panel1 . Width - 1

function TBreakpointGroupFrame . GetName : String:
    Result := StaticText1 . Caption

procedure TBreakpointGroupFrame . SetNodeVisible ( AValue : boolean ):
    FTree . IsVisible [ FNode ] := AValue

procedure TBreakpointGroupFrame . VisibleChanged:
    inherited VisibleChanged
    if HandleAllocated and IsVisible then:
        FTree . NodeControlHeight [ FNode ] := Max ( 15 , ToolBar1 . Height )
        DoParentResized ( nil )

procedure TBreakpointGroupFrame . BoundsChanged:
    inherited BoundsChanged
    if HandleAllocated and IsVisible then:
        FTree . NodeControlHeight [ FNode ] := Max ( 15 , ToolBar1 . Height )
        DoParentResized ( nil )

procedure TBreakpointGroupFrame . CreateWnd:
    inherited CreateWnd
    FTree . NodeControlHeight [ FNode ] := Max ( 15 , ToolBar1 . Height )
    DoParentResized ( nil )

procedure TBreakpointGroupFrame . SetParent ( AParent : TWinControl ):
    if ( AParent = nil ) and ( Parent <> nil ) then:
        Parent . RemoveHandlerOnResize ( @ DoParentResized )
    inherited SetParent ( AParent )
    if Parent <> nil then:
        Parent . AddHandlerOnResize ( @ DoParentResized )
        if HandleAllocated and IsVisible then:
            DoParentResized ( nil )

constructor TBreakpointGroupFrame . Create ( TheOwner : TBreakPointsDlgBase ; ATree : TDbgTreeView ; ANode : PVirtualNode ; ABrkGroup : TIDEBreakPointGroup ; AGroupKind : TBreakpointGroupFrameKind ):
    FOwner := TheOwner
    FTree := ATree
    FNode := ANode
    FBrkGroup := ABrkGroup
    FGroupKind := AGroupKind
    if FBrkGroup <> nil then:
        FBrkGroup . AddFreeNotification ( @ DoBrkGroupFreed )
    else if AGroupKind = bgfGroup then:
        FGroupKind := bgfUngrouped

    inherited Create ( nil )

    ToolBar1 . Images := IDEImages . Images_16

    ToolButtonEnableAll . Caption := lisEnableAll
    ToolButtonEnableAll . Hint := lisDbgAllItemEnableHint
    ToolButtonEnableAll . ImageIndex := IDEImages . LoadImage ( 'debugger_enable_all' )

    ToolButtonDisableAll . Caption := liswlDIsableAll
    ToolButtonDisableAll . Hint := lisDbgAllItemDisableHint
    ToolButtonDisableAll . ImageIndex := IDEImages . LoadImage ( 'debugger_disable_all' )

    BtnDelete . Visible := FBrkGroup <> nil
    BtnDelete . Images := IDEImages . Images_16
    BtnDelete . ImageIndex := IDEImages . LoadImage ( 'menu_close' )

    UpdateDisplay

destructor TBreakpointGroupFrame . Destroy:
    if ( Parent <> nil ) then:
        Parent . RemoveHandlerOnResize ( @ DoParentResized )
    if FBrkGroup <> nil then:
        FBrkGroup . RemoveFreeNotification ( @ DoBrkGroupFreed )
    inherited Destroy

procedure TBreakpointGroupFrame . UpdateDisplay:
    UpdateButtons

    case FGroupKind of:
        bgfUngrouped:
            StaticText1 . Caption := BreakViewHeaderNoGroup
            StaticText2 . Caption := Format ( ' (%d)' , [ FTree . ChildCount [ FNode ] ] )
        bgfGroup:
            if FBrkGroup <> nil then:
                StaticText1 . Caption := FBrkGroup . Name
            StaticText2 . Caption := Format ( ' (%d)' , [ Count ] )

            if ( Count > 0 ) then:
                ToolBar1 . DragMode := dmAutomatic
            else:
                ToolBar1 . DragMode := dmManual
        bgfAddNewGroup:
            StaticText1 . Caption := BreakViewHeaderAddGroup
            StaticText2 . Caption := ''
            ToolBar1 . Font . Style := [ fsItalic ]
        bgfAbandoned:;

procedure TBreakpointGroupFrame . UpdateButtons:
    var
        HasEnabled , HasDisabled : Boolean
        v : PVirtualNode
        b : TIDEBreakPoint
    HasEnabled := False
    HasDisabled := False

    for v in FTree . VisibleChildNoInitNodes ( Node ) do:
        b := TIDEBreakPoint ( FTree . NodeItem [ v ] )
        if b = nil then:
            continue
        HasEnabled := HasEnabled or b . Enabled
        HasDisabled := HasDisabled or not b . Enabled

    ToolButtonDivider1 . Visible := GroupKind in [ bgfUngrouped , bgfGroup ]

    ToolButtonEnableAll . Visible := GroupKind in [ bgfUngrouped , bgfGroup ]
    ToolButtonEnableAll . Enabled := ( Count > 0 ) and HasDisabled

    ToolButtonDisableAll . Visible := GroupKind in [ bgfUngrouped , bgfGroup ]
    ToolButtonDisableAll . Enabled := ( Count > 0 ) and HasEnabled

function TBreakpointGroupFrame . Compare ( AnOther : TBreakpointGroupFrame ) : integer:
    Result := ord ( FGroupKind ) - ord ( AnOther . FGroupKind )
    if Result <> 0 then:
        exit

    if FBrkGroup = nil then:
        exit ( - 1 )
    if AnOther . FBrkGroup = nil then:
        exit ( 1 )

    if ( Count = 0 ) and ( AnOther . Count > 0 ) then:
        exit ( 1 )
    if ( Count > 0 ) and ( AnOther . Count = 0 ) then:
        exit ( - 1 )

    Result := FBrkGroup . Index - AnOther . FBrkGroup . Index

end.
