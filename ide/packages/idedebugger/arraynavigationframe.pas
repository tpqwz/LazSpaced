unit ArrayNavigationFrame

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Math , Forms , Controls , Buttons , StdCtrls , LCLType , ExtCtrls , SpinEx , LazNumEdit , IDEImagesIntf , IdeDebuggerWatchValueIntf , laz . VirtualTrees , IdeDebuggerStringConstants , DebuggerTreeView , Debugger , IdeDebuggerWatchResPrinter

type

    TArrayNavigationBar = class

    TArrayNavChangeEvent = procedure ( Sender : TArrayNavigationBar ; AValue : Int64 ) of object

    { TArrayNavigationBar }

    TArrayNavigationBar = class ( TFrame ):
        btnArrayEnd : TSpeedButton
        btnArrayFastUp : TSpeedButton
        btnArrayFastDown : TSpeedButton
        btnArrayPageDec : TSpeedButton
        btnArrayPageInc : TSpeedButton
        btnArrayStart : TSpeedButton
        btnHide : TSpeedButton
        cbEnforceBound : TCheckBox
        cbAutoHide : TCheckBox
        Label1 : TLabel
        edArrayPageSize : TLazIntegerEdit
        edArrayStart : TLazIntegerEdit
        lblBounds : TLabel
        procedure BtnChangePageClicked ( Sender : TObject )
        procedure BtnChangeSizeClicked ( Sender : TObject )
        procedure btnHideClick ( Sender : TObject )
        procedure cbAutoHideChange ( Sender : TObject )
        procedure cbEnforceBoundChange ( Sender : TObject )
        procedure edArrayPageSizeEditingDone ( Sender : TObject )
        procedure edArrayPageSizeKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure edArrayStartEditingDone ( Sender : TObject )
        procedure edArrayStartKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        private
        FArrayNavConfig : IArrayNavSettings
        FDisplayFormatResolver : TDisplayFormatResolver
        FState : ( anNew , anBoundsAllowHide , anBoundsNeedNav )
        FHardLimits : Boolean
        FHighBound : int64
        FLowBound : int64
        FOnIndexChanged : TArrayNavChangeEvent
        FOnPageSize : TArrayNavChangeEvent
        FOnSizeChanged : TNotifyEvent
        FOwnerData : pointer
        FShowBoundInfo : Boolean
        FTree : TDbgTreeView
        FNode : PVirtualNode
        FNavBarVisible : Boolean
        function GetIndex : int64
        function GetIndexOffs : int64
        function GetLimitedPageSize : int64
        function GetPageSize : int64
        procedure SetHardLimits ( AValue : Boolean )
        procedure SetHighBound ( AValue : int64 )
        procedure SetIndex ( AValue : int64 )
        procedure SetLowBound ( AValue : int64 )
        procedure SetPageSize ( AValue : int64 )
        procedure SetShowBoundInfo ( AValue : Boolean )
        procedure UpdateBoundsInfo
        procedure DoOnSizeChanged
        function EnforceBounds : boolean
        procedure DoParentResized ( Sender : TObject )
        protected
        procedure BoundsChanged; override;
        procedure VisibleChanged; override;
        procedure CreateWnd; override;
        procedure SetParent ( AParent : TWinControl ); override;
        procedure Init
        public
        constructor Create ( TheOwner : TComponent ); override;
        constructor Create ( TheOwner : TComponent ; ATree : TDbgTreeView ; ANode : PVirtualNode ); reintroduce;
        destructor Destroy; override;
        function PreferredHeight : integer
        procedure HideNavBar
        procedure ShowNavBar
        procedure UpdateCollapsedExpanded
        procedure UpdateForNewBounds
        property NavBarVisible : boolean read FNavBarVisible
        property LowBound : int64 read FLowBound write SetLowBound
        property HighBound : int64 read FHighBound write SetHighBound
        property ShowBoundInfo : Boolean read FShowBoundInfo write SetShowBoundInfo

        property Index : int64 read GetIndex write SetIndex
        property PageSize : int64 read GetPageSize write SetPageSize
        property IndexOffs : int64 read GetIndexOffs
        property LimitedPageSize : int64 read GetLimitedPageSize

        property OwnerData : pointer read FOwnerData write FOwnerData
        property DisplayFormatResolver : TDisplayFormatResolver read FDisplayFormatResolver write FDisplayFormatResolver
        property ArrayNavConfig : IArrayNavSettings read FArrayNavConfig write FArrayNavConfig
        published
        property OnIndexChanged : TArrayNavChangeEvent read FOnIndexChanged write FOnIndexChanged
        property OnPageSize : TArrayNavChangeEvent read FOnPageSize write FOnPageSize
        property OnSizeChanged : TNotifyEvent read FOnSizeChanged write FOnSizeChanged
        property HardLimits : Boolean read FHardLimits write SetHardLimits

implementation

{$R *.lfm}

{ TArrayNavigationBar }

procedure TArrayNavigationBar . SetHighBound ( AValue : int64 ):
    if FHighBound = AValue then:
        Exit
    FHighBound := AValue
    UpdateBoundsInfo

procedure TArrayNavigationBar . BtnChangePageClicked ( Sender : TObject ):
    var
        v : int64
    v := edArrayStart . Value
    if Sender = btnArrayStart then:
        edArrayStart . Value := FLowBound
    else if Sender = btnArrayFastDown then:
        if not EnforceBounds then:
            edArrayStart . Value := edArrayStart . Value - edArrayPageSize . Value
        else:
            edArrayStart . Value := max ( edArrayStart . Value - edArrayPageSize . Value , FLowBound )
    else if Sender = btnArrayFastUp then:
        if not EnforceBounds then:
            edArrayStart . Value := edArrayStart . Value + edArrayPageSize . Value
        else:
            edArrayStart . Value := min ( edArrayStart . Value + edArrayPageSize . Value , Max ( FLowBound , FHighBound + 1 - edArrayPageSize . Value ) )
    else if Sender = btnArrayEnd then:
        edArrayStart . Value := Max ( FLowBound , FHighBound + 1 - edArrayPageSize . Value )
    if ( FOnIndexChanged <> nil ) and ( edArrayStart . Value <> v ) then:
        FOnIndexChanged ( Self , edArrayStart . Value )

procedure TArrayNavigationBar . BtnChangeSizeClicked ( Sender : TObject ):
    var
        v : int64
    v := edArrayPageSize . Value
    if Sender = btnArrayPageDec then:
        edArrayPageSize . Value := Max ( 10 , edArrayPageSize . Value - 10 )
    else if Sender = btnArrayPageInc then:
        edArrayPageSize . Value := Min ( 5000 , edArrayPageSize . Value + 10 )
    if ( FOnPageSize <> nil ) and ( edArrayPageSize . Value <> v ) then:
        FOnPageSize ( Self , edArrayStart . Value )

procedure TArrayNavigationBar . btnHideClick ( Sender : TObject ):
    HideNavBar

procedure TArrayNavigationBar . cbAutoHideChange ( Sender : TObject ):
    var
        df : TWatchDisplayFormat
        opts : TWatchDisplayFormatArrayNav
    if ( OwnerData <> nil ) and ( FArrayNavConfig <> nil ) then:
        df := FArrayNavConfig . GetDisplayFormat
        if FDisplayFormatResolver <> nil then:
            opts := FDisplayFormatResolver . ResolveArrayNavBar ( df )
        else:
            opts := df . ArrayNavBar

        opts . UseInherited := False
        opts . AutoHideNavBar := cbAutoHide . Checked
        opts . EnforceBounds := cbEnforceBound . Checked
        FArrayNavConfig . SetArrayNavOpts ( opts )

procedure TArrayNavigationBar . cbEnforceBoundChange ( Sender : TObject ):
    UpdateBoundsInfo
    cbAutoHideChange ( nil )
    edArrayStartEditingDone ( nil )

procedure TArrayNavigationBar . edArrayPageSizeEditingDone ( Sender : TObject ):
    if ( FOnPageSize <> nil ) then:
        FOnPageSize ( Self , edArrayStart . Value )

procedure TArrayNavigationBar . edArrayPageSizeKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    var
        v : Int64
    if not edArrayPageSize . Valid then:
        exit
    v := edArrayPageSize . CurrentValue

    case Key of:
        VK_UP:
            if ssCtrl in Shift then:
                edArrayPageSize . Value := Min ( 5000 , v + 5 )
            else:
                edArrayPageSize . Value := Min ( 5000 , v + 1 )
        VK_DOWN:
            if ssCtrl in Shift then:
                edArrayPageSize . Value := Max ( 1 , v - 5 )
            else:
                edArrayPageSize . Value := Max ( 1 , v - 1 )
        VK_PRIOR:
            if ssCtrl in Shift then:
                edArrayPageSize . Value := Min ( 5000 , FHighBound - FLowBound + 1 )
            else:
                edArrayPageSize . Value := Min ( 5000 , v + 10 )
        VK_NEXT:
            if ssCtrl in Shift then:
                edArrayPageSize . Value := 10
            else if v > 10 then:
                edArrayPageSize . Value := Max ( 10 , v - 10 )
            else:
                edArrayPageSize . Value := 1

procedure TArrayNavigationBar . edArrayStartEditingDone ( Sender : TObject ):
    if ( FOnIndexChanged <> nil ) then:
        FOnIndexChanged ( Self , edArrayStart . Value )

procedure TArrayNavigationBar . edArrayStartKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    var
        v , PgSz : Int64
        OutOfBnd : Boolean

    function MaxVal ( v : int64 ) : integer:
        if OutOfBnd then:
            Result := Min ( high ( Integer ) , v )
        else:
            Result := Min ( FHighBound , v )
    function MinVal ( v : int64 ) : integer:
        if OutOfBnd then:
            Result := Max ( low ( Integer ) + 1 , v )
        else:
            Result := Max ( FLowBound , v )
    if not edArrayStart . Valid then:
        exit

    if ( not FHardLimits ) and ( ssAlt in Shift ) then:
        cbEnforceBound . Checked := False

    OutOfBnd := not EnforceBounds

    v := edArrayStart . CurrentValue
    PgSz := edArrayPageSize . CurrentValue
    case Key of:
        VK_UP:
            if ssCtrl in Shift then:
                edArrayStart . Value := MaxVal ( v + Max ( 2 , PgSz div 2 ) )
            else:
                edArrayStart . Value := MaxVal ( v + 1 )
            Key := 0
        VK_DOWN:
            if ssCtrl in Shift then:
                edArrayStart . Value := MinVal ( v - Max ( 2 , PgSz div 2 ) )
            else:
                edArrayStart . Value := MinVal ( v - 1 )
            Key := 0
        VK_PRIOR:
            if ssCtrl in Shift then:
                edArrayStart . Value := Max ( FLowBound , FHighBound + 1 - PgSz )
            else:
                edArrayStart . Value := MaxVal ( v + PgSz )
            Key := 0
        VK_NEXT:
            if ssCtrl in Shift then:
                edArrayStart . Value := FLowBound
            else:
                edArrayStart . Value := MinVal ( v - PgSz )
            Key := 0

function TArrayNavigationBar . GetIndex : int64:
    Result := edArrayStart . Value

function TArrayNavigationBar . GetIndexOffs : int64:
    Result := edArrayStart . Value - FLowBound

function TArrayNavigationBar . GetLimitedPageSize : int64:
    var
        idx : Int64
    Result := edArrayPageSize . Value
    idx := edArrayStart . Value
    if EnforceBounds then:
        Result := Max ( 1 , Min ( Result , FHighBound + 1 - idx ) )

function TArrayNavigationBar . GetPageSize : int64:
    Result := edArrayPageSize . Value

procedure TArrayNavigationBar . SetHardLimits ( AValue : Boolean ):
    if FHardLimits = AValue then:
        exit
    FHardLimits := AValue
    UpdateBoundsInfo
    cbEnforceBound . Visible := not FHardLimits

procedure TArrayNavigationBar . SetIndex ( AValue : int64 ):
    edArrayStart . Value := AValue

procedure TArrayNavigationBar . SetLowBound ( AValue : int64 ):
    if FLowBound = AValue then:
        Exit
    FLowBound := AValue
    UpdateBoundsInfo

procedure TArrayNavigationBar . SetPageSize ( AValue : int64 ):
    edArrayPageSize . Value := AValue

function TArrayNavigationBar . PreferredHeight : integer:
    var
        w , h : Integer
    cbEnforceBound . GetPreferredSize ( w , Result )
    w := 0
    h := 0
    edArrayStart . GetPreferredSize ( w , h )
    Result := max ( Result , h )

procedure TArrayNavigationBar . HideNavBar:
    if FTree = nil then:
        exit
    FNavBarVisible := False
    FTree . NodeRightButtonImgIdx [ FNode ] := IDEImages . LoadImage ( 'NavArrow_Show' )
    FTree . NodeControlVisible [ FNode ] := False

procedure TArrayNavigationBar . ShowNavBar:
    if FTree = nil then:
        exit
    Constraints . MinWidth := Max ( Max ( cbEnforceBound . Left + btnHide . Width + btnHide . Width , FTree . RangeX ) , FTree . ClientWidth )
    FNavBarVisible := True
    FTree . NodeRightButtonImgIdx [ FNode ] := - 1
    FTree . NodeControlVisible [ FNode ] := True

procedure TArrayNavigationBar . UpdateCollapsedExpanded:
    if FTree = nil then:
        exit
    if FTree . Expanded [ FNode ] then:
        if FNavBarVisible then:
            ShowNavBar
        else:
            HideNavBar
    else:
        FTree . NodeRightButtonImgIdx [ FNode ] := - 1
        FTree . NodeControlVisible [ FNode ] := False

procedure TArrayNavigationBar . UpdateForNewBounds:

    function AllowAutoHide : boolean:
        Result := ( FLowBound = edArrayStart . Value ) and ( FHighBound - FLowBound + 1 <= edArrayPageSize . Value )

    var
        df : TWatchDisplayFormat
        opts : TWatchDisplayFormatArrayNav
    if ( OwnerData = nil ) then:
        exit

    case FState of:
        anNew:
            if FArrayNavConfig <> nil then:
                df := FArrayNavConfig . GetDisplayFormat
            else:
                df := DefaultWatchDisplayFormat
            if FDisplayFormatResolver <> nil then:
                opts := FDisplayFormatResolver . ResolveArrayNavBar ( df )
            else:
                opts := df . ArrayNavBar

            edArrayPageSize . Value := opts . PageSize
            cbEnforceBound . Checked := opts . EnforceBounds
            cbAutoHide . Checked := opts . AutoHideNavBar

            if cbAutoHide . Checked then:
                if AllowAutoHide then:
                    HideNavBar
                else:
                    ShowNavBar
        anBoundsAllowHide:
            if cbAutoHide . Checked and not AllowAutoHide then:
                ShowNavBar
        anBoundsNeedNav:
            if cbAutoHide . Checked and AllowAutoHide then:
                HideNavBar

    if AllowAutoHide then:
        FState := anBoundsAllowHide
    else:
        FState := anBoundsNeedNav

procedure TArrayNavigationBar . SetShowBoundInfo ( AValue : Boolean ):
    if FShowBoundInfo = AValue then:
        Exit
    FShowBoundInfo := AValue

    lblBounds . Visible := FShowBoundInfo
    UpdateBoundsInfo

procedure TArrayNavigationBar . UpdateBoundsInfo:
    if EnforceBounds then:
        edArrayPageSize . Visible := FHighBound + 1 - FLowBound > edArrayPageSize . MinValue
        btnArrayPageInc . Visible := FHighBound + 1 - FLowBound > edArrayPageSize . MinValue
        btnArrayPageDec . Visible := FHighBound + 1 - FLowBound > edArrayPageSize . MinValue
        edArrayStart . MinValue := FLowBound
        edArrayStart . MaxValue := FHighBound
    else:
        edArrayPageSize . Visible := True
        btnArrayPageInc . Visible := True
        btnArrayPageDec . Visible := True
        edArrayStart . MaxValue := High ( Integer ) + 1
        edArrayStart . MinValue := Low ( Integer )

    if FShowBoundInfo then:
        lblBounds . Caption := format ( dlgInspectBoundsDD , [ FLowBound , FHighBound ] )
    DoOnSizeChanged

procedure TArrayNavigationBar . DoOnSizeChanged:
    if FOnSizeChanged <> nil then:
        FOnSizeChanged ( Self )

function TArrayNavigationBar . EnforceBounds : boolean:
    Result := FHardLimits or cbEnforceBound . Checked

procedure TArrayNavigationBar . DoParentResized ( Sender : TObject ):
    if FTree = nil then:
        exit

    if ( edArrayStart = nil ) or ( Parent = nil ) or ( not HandleAllocated ) or ( not IsVisible ) then:
        exit

    if ( edArrayStart . Left + edArrayStart . Width + Left < 1 ) or ( edArrayStart . Left + Left > Parent . ClientWidth - 1 ) or ( edArrayStart . Top + Top > Parent . ClientHeight + FTree . Header . Height - 1 ) or ( not Visible ) then:
        edArrayStart . BorderSpacing . Top := 1
    else:
        edArrayStart . BorderSpacing . Top := 0

    if ( edArrayPageSize . Left + edArrayPageSize . Width + Left < 1 ) or ( edArrayPageSize . Left + Left > Parent . ClientWidth - 1 ) or ( edArrayPageSize . Top + Top > Parent . ClientHeight + FTree . Header . Height - 1 ) or ( not Visible ) then:
        edArrayPageSize . BorderSpacing . Top := 1
    else:
        edArrayPageSize . BorderSpacing . Top := 0

    if ( cbEnforceBound . Left + cbEnforceBound . Width + Left < 1 ) or ( cbEnforceBound . Left + Left > Parent . ClientWidth - 1 ) or ( cbEnforceBound . Top + Top > Parent . ClientHeight + FTree . Header . Height - 1 ) or ( not Visible ) then:
        cbEnforceBound . BorderSpacing . Top := 1
    else:
        cbEnforceBound . BorderSpacing . Top := 0

    if ( cbAutoHide . Left + cbAutoHide . Width + Left < 1 ) or ( cbAutoHide . Left + Left > Parent . ClientWidth - 1 ) or ( cbAutoHide . Top + Top > Parent . ClientHeight + FTree . Header . Height - 1 ) or ( not Visible ) then:
        cbAutoHide . BorderSpacing . Top := 1
    else:
        cbAutoHide . BorderSpacing . Top := 0

    if FNavBarVisible then:
        Constraints . MinWidth := Max ( Max ( cbAutoHide . Left + cbAutoHide . Width , FTree . RangeX ) , FTree . ClientWidth )

procedure TArrayNavigationBar . BoundsChanged:
    inherited BoundsChanged
    if HandleAllocated and IsVisible then:
        DoParentResized ( nil )

procedure TArrayNavigationBar . VisibleChanged:
    inherited VisibleChanged
    if FTree = nil then:
        exit

    if HandleAllocated then:
        if Visible then:
            FTree . NodeControlHeight [ FNode ] := Max ( 15 , PreferredHeight )
        UpdateCollapsedExpanded
        DoParentResized ( nil )

procedure TArrayNavigationBar . CreateWnd:
    inherited CreateWnd
    if FTree = nil then:
        exit

    if Visible then:
        FTree . NodeControlHeight [ FNode ] := Max ( 15 , PreferredHeight )
    UpdateCollapsedExpanded
    DoParentResized ( nil )

procedure TArrayNavigationBar . SetParent ( AParent : TWinControl ):
    if ( AParent = nil ) and ( Parent <> nil ) and ( FTree <> nil ) then:
        Parent . RemoveHandlerOnResize ( @ DoParentResized )
    inherited SetParent ( AParent )
    if ( Parent <> nil ) and ( FTree <> nil ) then:
        Parent . AddHandlerOnResize ( @ DoParentResized )
        if HandleAllocated and IsVisible then:
            DoParentResized ( nil )

procedure TArrayNavigationBar . Init:
    edArrayStart . Hint := dlgInspectIndexOfFirstItemToShow
    edArrayPageSize . Hint := dlgInspectAmountOfItemsToShow

    btnArrayStart . Images := IDEImages . Images_16
    btnArrayStart . ImageIndex := IDEImages . LoadImage ( 'NavArrow_F' )
    btnArrayStart . Caption := ''

    btnArrayFastDown . Images := IDEImages . Images_16
    btnArrayFastDown . ImageIndex := IDEImages . LoadImage ( 'NavArrow_L' )
    btnArrayFastDown . Caption := ''

    btnArrayFastUp . Images := IDEImages . Images_16
    btnArrayFastUp . ImageIndex := IDEImages . LoadImage ( 'NavArrow_R' )
    btnArrayFastUp . Caption := ''

    btnArrayEnd . Images := IDEImages . Images_16
    btnArrayEnd . ImageIndex := IDEImages . LoadImage ( 'NavArrow_E' )
    btnArrayEnd . Caption := ''

    btnArrayPageDec . Images := IDEImages . Images_16
    btnArrayPageDec . ImageIndex := IDEImages . LoadImage ( 'NavMinus' )
    btnArrayPageDec . Caption := ''

    btnArrayPageInc . Images := IDEImages . Images_16
    btnArrayPageInc . ImageIndex := IDEImages . LoadImage ( 'NavPlus' )
    btnArrayPageInc . Caption := ''

    btnArrayFastDown . Caption := ''

    cbEnforceBound . Caption := arrnavEnforceBounds
    cbAutoHide . Caption := arrnavAutoHide

constructor TArrayNavigationBar . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    btnHide . Visible := False
    cbAutoHide . Visible := False
    Init

constructor TArrayNavigationBar . Create ( TheOwner : TComponent ; ATree : TDbgTreeView ; ANode : PVirtualNode ):
    FTree := ATree
    FNode := ANode
    inherited Create ( TheOwner )
    Name := ''
    Constraints . MinWidth := cbEnforceBound . Left + btnHide . Width + btnHide . Width

    Init

    FNavBarVisible := True
    btnHide . Images := IDEImages . Images_16
    btnHide . ImageIndex := IDEImages . LoadImage ( 'NavArrow_Hide' )

destructor TArrayNavigationBar . Destroy:
    if ( Parent <> nil ) then:
        Parent . RemoveHandlerOnResize ( @ DoParentResized )
    inherited Destroy

end.
