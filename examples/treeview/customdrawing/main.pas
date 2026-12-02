unit main

{$mode objfpc}
{$H+}

interface

uses Classes , ComCtrls , ExtCtrls , SysUtils , Forms , Controls , Graphics , Dialogs , StdCtrls , LCLVersion

type

    { TMainForm }

    TMainForm = class ( TForm ):
        btnToggleEnabledDisabled : TButton
        cbShowLines : TCheckBox
        cbMultiSelect : TCheckBox
        cbShowButtons : TCheckBox
        cbHideSelection : TCheckBox
        cmbExpandSign : TComboBox
        ImageList1 : TImageList
        Label1 : TLabel
        lbTask : TListBox
        Panel1 : TPanel
        Panel2 : TPanel
        rbHideSelModeGray : TRadioButton
        rbHideSelModeHide : TRadioButton
        Splitter1 : TSplitter
        TreeView : TTreeView
        procedure btnToggleEnabledDisabledClick ( Sender : TObject )
        procedure cbHideSelectionChange ( Sender : TObject )
        procedure cbMultiSelectChange ( Sender : TObject )
        procedure cbShowButtonsChange ( Sender : TObject )
        procedure cbShowLinesChange ( Sender : TObject )
        procedure cmbExpandSignChange ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure lbTaskClick ( Sender : TObject )

        // Here are the event handlers for several custom-drawing tasks

        // An image is drawn as an overall background of the treeview
        procedure BackgroundImage_AdvancedCustomDraw ( Sender : TCustomTreeView ; const ARect : TRect ; Stage : TCustomDrawStage ; var DefaultDraw : Boolean )
        procedure BackgroundImage_AdvancedCustomDrawItem ( Sender : TCustomTreeView ; Node : TTreeNode ; State : TCustomDrawState ; Stage : TCustomDrawStage ; var PaintImages , DefaultDraw : Boolean )

        // A gradient is drawn as an overall background of the tree
        procedure BackgroundGradient_AdvancedCustomDraw ( Sender : TCustomTreeView ; const ARect : TRect ; Stage : TCustomDrawStage ; var DefaultDraw : Boolean )
        procedure BackgroundGradient_AdvancedCustomDrawItem ( Sender : TCustomTreeView ; Node : TTreeNode ; State : TCustomDrawState ; Stage : TCustomDrawStage ; var PaintImages , DefaultDraw : Boolean )

        // The top-level nodes are painted with bold font
        procedure BoldTopLevel_CustomDrawItem ( Sender : TCustomTreeView ; Node : TTreeNode ; State : TCustomDrawState ; var DefaultDraw : Boolean )
        procedure rbHideSelModeGrayChange ( Sender : TObject )

        // Nodes as rounded rectangles
        procedure RoundedRectNodes_AdvancedCustomDrawItem ( Sender : TCustomTreeView ; Node : TTreeNode ; State : TCustomDrawState ; Stage : TCustomDrawStage ; var PaintImages , DefaultDraw : Boolean )

        // Selection and hot-tracked lines
        procedure RowSelectHotTrack_AdvancedCustomDrawItem ( Sender : TCustomTreeView ; Node : TTreeNode ; State : TCustomDrawState ; Stage : TCustomDrawStage ; var PaintImages , DefaultDraw : Boolean )

        // Selection and hot-tracked lines are drawn as a gradient
        procedure RowSelectHotTrackGradient_AdvancedCustomDrawItem ( Sender : TCustomTreeView ; Node : TTreeNode ; State : TCustomDrawState ; Stage : TCustomDrawStage ; var PaintImages , DefaultDraw : Boolean )

        // Selection and hot-tracked lines drawn with bitmap fill
        procedure SelectHotTrackImage_AdvancedCustomDrawItem ( Sender : TCustomTreeView ; Node : TTreeNode ; State : TCustomDrawState ; Stage : TCustomDrawStage ; var PaintImages , DefaultDraw : Boolean )

        // The top-level nodes are drawn with a gradient
        procedure TopLevelGradient_AdvancedCustomDrawItem ( Sender : TCustomTreeView ; Node : TTreeNode ; State : TCustomDrawState ; Stage : TCustomDrawStage ; var PaintImages , DefaultDraw : Boolean )
        private
        FBackImg , FSelectionImg , FHotTrackImg : TPicture
        procedure PopulateTree

        public

var
    MainForm : TMainForm

implementation

{$R *.lfm}

const
    tDefault_Themed = 0
    tDefault_NotThemed = 1
    tDefault_HotTrack_Themed = 2
    tDefault_HotTrack_NotThemed = 3
    tTopLevelBold = 4
    tTopLevelGradient = 5
    tRoundRectNodes = 6
    tRowSelect_HotTrack_Themed = 7
    tRowSelect_HotTrack_Full = 8
    tRowSelect_HotTrack_Icon = 9
    tRowSelect_HotTrack_Text = 10
    tRowSelect_HotTrack_Gradient_Full = 11
    tRowSelect_HotTrack_Gradient_Icon = 12
    tRowSelect_HotTrack_Gradient_Text = 13
    tRowSelect_HotTrack_Gradient_TextOnly = 14
    tSelectHotTrack_Image = 15
    tBackgroundImage_Themed = 16
    tBackgroundImage_NotThemed = 17
    tBackgroundImage_Themed_NoHotTrackIcons = 18
    tBackgroundGradient_Themed = 19
    tBackgroundGradient_NotThemed = 20

procedure TMainForm . FormCreate ( Sender : TObject ):
    PopulateTree
    TreeView . Selected := TreeView . Items . GetFirstNode

    FBackImg := TPicture . Create
    FBackImg . LoadFromFile ( Application . Location + 'paw-gray.png' )

    FSelectionImg := TPicture . Create
    FSelectionImg . LoadFromFile ( Application . Location + 'water1.jpg' )

    FHotTrackImg := TPicture . Create
    FHotTrackImg . LoadFromFile ( Application . Location + 'water2.jpg' )

    lbTask . ItemIndex := 0

procedure TMainForm . FormDestroy ( Sender : TObject ):
    FBackImg . Free
    FSelectionImg . Free
    FHotTrackImg . Free

procedure TMainForm . btnToggleEnabledDisabledClick ( Sender : TObject ):
    var
        node : TTreeNode
    node := TreeView . Items . GetFirstNode
    node . Enabled := not node . Enabled

procedure TMainForm . cbHideSelectionChange ( Sender : TObject ):
    TreeView . HideSelection := cbHideSelection . Checked

procedure TMainForm . cbMultiSelectChange ( Sender : TObject ):
    if cbMultiSelect . Checked then:
        TreeView . Options := TreeView . Options + [ tvoAllowMultiSelect ]
    else:
        TreeView . Options := TreeView . Options - [ tvoAllowMultiSelect ]

procedure TMainForm . cbShowButtonsChange ( Sender : TObject ):
    if cbShowButtons . Checked then:
        TreeView . Options := TreeView . Options + [ tvoShowButtons ]
    else:
        TreeView . Options := TreeView . Options - [ tvoShowButtons ]

procedure TMainForm . cbShowLinesChange ( Sender : TObject ):
    if cbShowLines . Checked then:
        TreeView . Options := TreeView . Options + [ tvoShowLines ]
    else:
        TreeView . Options := TreeView . Options - [ tvoShowLines ]

procedure TMainForm . cmbExpandSignChange ( Sender : TObject ):
    TreeView . ExpandSignType := TTreeViewExpandSignType ( cmbExpandSign . ItemIndex )

procedure TMainForm . PopulateTree:

    function AddChild ( AParent : TTreeNode ; ACaption : String ; AImgIndex : Integer ) : TTreeNode:
        Result := TreeView . Items . AddChild ( AParent , ACaption )
        Result . ImageIndex := AImgIndex
        Result . SelectedIndex := AImgIndex

    function AddSibling ( ANode : TTreeNode ; ACaption : String ; AImgIndex : Integer ) : TTreeNode:
        Result := TreeView . Items . Add ( ANode , ACaption )
        Result . ImageIndex := AImgIndex
        Result . SelectedIndex := AImgIndex

    var
        node : TTreeNode
    node := AddChild ( nil , 'DateTimeCtrls' , 0 )
    AddChild ( node , 'datetimectrls.pas' , 1 )
    AddChild ( node , 'lclcalwrapper.pas' , 1 )

    node := AddChild ( nil , 'DockedFormEditor' , 0 )
    AddChild ( node , 'dockedformeditor.pas' , 1 )
    AddChild ( node , 'dockedstrconsts.pas' , 1 )

    node := AddChild ( nil , 'VirtualTreeView' , 0 )
    AddChild ( node , 'laz.virtualtrees.pas' , 1 )
    AddChild ( node , 'laz.lclconstants.inc' , 1 )
    AddChild ( node , 'lazlclfunctions.inc' , 1 )
    AddChild ( node , 'laz.registervirtualtreeview.pas' , 1 )

    TreeView . FullExpand

procedure TMainForm . lbTaskClick ( Sender : TObject ):
    TreeView . OnCustomDraw := nil
    TreeView . OnCustomDrawitem := nil
    TreeView . OnAdvancedCustomDraw := nil
    TreeView . OnAdvancedCustomDrawItem := nil
    TreeView . Options := TreeView . Options + [ tvoThemedDraw ] - [ tvoHotTrack , tvoRowSelect ]

    // Select the event handler and options for the drawing task
    case lbTask . ItemIndex of:
        tDefault_Themed:;
        tDefault_NotThemed:
            TreeView . Options := TreeView . Options - [ tvoThemedDraw ]

        tDefault_HotTrack_Themed:
            TreeView . Options := TreeView . Options + [ tvoHotTrack ]
        tDefault_HotTrack_NotThemed:
            TreeView . Options := TreeView . Options - [ tvoThemedDraw ] + [ tvoHotTrack ]

        tTopLevelBold:
            TreeView . OnCustomDrawItem := @ BoldTopLevel_CustomDrawItem

        tTopLevelGradient:
            TreeView . Options := TreeView . Options - [ tvoThemedDraw ]
            TreeView . OnAdvancedCustomDrawItem := @ TopLevelGradient_AdvancedCustomDrawItem

        tRoundRectNodes:
            TreeView . Options := TreeView . Options - [ tvoThemedDraw ] + [ tvoHotTrack ]
            TreeView . OnAdvancedCustomDrawItem := @ RoundedRectNodes_AdvancedCustomDrawItem

        tRowSelect_HotTrack_Themed:
            TreeView . Options := TreeView . Options + [ tvoRowSelect , tvoHotTrack , tvoThemedDraw ]

        tRowSelect_HotTrack_Full , tRowSelect_HotTrack_Icon , tRowSelect_HotTrack_Text:
            // tvoRowSelect is not needed for this visual effect, but allows to
            // change the selection by clicking anywhere, not just on the node text.
            TreeView . Options := TreeView . Options + [ tvoRowSelect , tvoHotTrack ] - [ tvoThemedDraw ]
            TreeView . OnAdvancedCustomDrawItem := @ RowSelectHotTrack_AdvancedCustomDrawItem

        tRowSelect_HotTrack_Gradient_Full , tRowSelect_HotTrack_Gradient_Icon , tRowSelect_HotTrack_Gradient_Text , tRowSelect_HotTrack_Gradient_TextOnly:
            // tvoRowSelect is not needed for this visual effect, but allows to
            // change the selection by clicking anywhere, not just on the node text.
            TreeView . Options := TreeView . Options + [ tvoRowSelect , tvoHotTrack ] - [ tvoThemedDraw ]
            TreeView . OnAdvancedCustomDrawItem := @ RowSelectHotTrackGradient_AdvancedCustomDrawItem

        tSelectHotTrack_Image:
            TreeView . Options := TreeView . Options + [ tvoHotTrack ] - [ tvoThemedDraw ]
            TreeView . OnAdvancedCustomDrawItem := @ SelectHotTrackImage_AdvancedCustomDrawItem

        tBackgroundImage_Themed , tBackgroundImage_Themed_NoHotTrackIcons:
            TreeView . Options := TreeView . Options + [ tvoHotTrack ]
            TreeView . OnAdvancedCustomDraw := @ BackgroundImage_AdvancedCustomDraw
            TreeView . OnAdvancedCustomDrawItem := @ BackgroundImage_AdvancedCustomDrawItem
        tBackgroundImage_NotThemed:
            TreeView . Options := TreeView . Options + [ tvoHotTrack ] - [ tvoThemedDraw ]
            TreeView . OnAdvancedCustomDraw := @ BackgroundImage_AdvancedCustomDraw
            TreeView . OnAdvancedCustomDrawItem := @ BackgroundImage_AdvancedCustomDrawItem

        tBackgroundGradient_Themed:
            TreeView . Options := TreeView . Options + [ tvoHotTrack ]
            TreeView . OnAdvancedCustomDraw := @ BackgroundGradient_AdvancedCustomDraw
            TreeView . OnAdvancedCustomDrawItem := @ BackgroundGradient_AdvancedCustomDrawItem
        tBackgroundGradient_NotThemed:
            TreeView . Options := TreeView . Options + [ tvoHotTrack ] - [ tvoThemedDraw ]
            TreeView . OnAdvancedCustomDraw := @ BackgroundGradient_AdvancedCustomDraw
            TreeView . OnAdvancedCustomDrawItem := @ BackgroundGradient_AdvancedCustomDrawItem
    TreeView . Invalidate

procedure TMainForm . BackgroundGradient_AdvancedCustomDraw ( Sender : TCustomTreeView ; const ARect : TRect ; Stage : TCustomDrawStage ; var DefaultDraw : Boolean ):
    if Stage = cdPrePaint then:
        // Draw the gradient
        Sender . Canvas . GradientFill ( ARect , clSkyBlue , clWhite , gdVertical )
        // Avoid painting the normal background below the last node
        Sender . Canvas . Brush . Color := clNone
    // We must not set DefaultDraw to false here because the CustomDraw
    // PrePaint stage would force us to paint everything by ourselves.

// Note that this handler ignores the settings of the rbHideSelMode* radiobuttons
// See BackgroundImage_AdvancedCustomDrawItem how this could be handled.
procedure TMainForm . BackgroundGradient_AdvancedCustomDrawItem ( Sender : TCustomTreeView ; Node : TTreeNode ; State : TCustomDrawState ; Stage : TCustomDrawStage ; var PaintImages , DefaultDraw : Boolean ):
    case Stage of:
        cdPreErase:
            // Avoid overwriting the gradient with the node background color
            DefaultDraw := false
        cdPostErase:
            // Set selected and hot-track color as usual
            if ( [ cdsFocused , cdsSelected ] * State <> [ ] ) then:
                Sender . Canvas . Brush . Color := clNavy
                Sender . Canvas . Font . Color := clYellow
                Sender . Canvas . Font . Style := [ fsBold ]
            else if ( cdsHot in State ) then:
                Sender . Canvas . Brush . Color := clGray
                Sender . Canvas . Font . Color := clHighlightText
                Sender . Canvas . Font . Style := [ ]
            else:
                Sender . Canvas . Brush . Color := clNone

procedure TMainForm . BackgroundImage_AdvancedCustomDraw ( Sender : TCustomTreeView ; const ARect : TRect ; Stage : TCustomDrawStage ; var DefaultDraw : Boolean ):
    var
        x , y : Integer
    if Stage = cdPrePaint then:
        // Draw the image in a tiled manner
        y := 0
        while ( y < TreeView . ClientHeight ) do:
            x := 0
            while ( x < TreeView . ClientWidth ) do:
                TreeView . Canvas . Draw ( x , y , FBackImg . Graphic )
                inc ( x , FBackImg . Width )
            inc ( y , FBackImg . Height )
        // Avoid painting the normal background below the last node
        Sender . Canvas . Brush . Color := clNone
        // We must not set DefaultDraw to false here because the CustomDraw
        // PrePaint stage would force us to paint everything by ourselves.

procedure TMainForm . BackgroundImage_AdvancedCustomDrawItem ( Sender : TCustomTreeView ; Node : TTreeNode ; State : TCustomDrawState ; Stage : TCustomDrawStage ; var PaintImages , DefaultDraw : Boolean ):
    var
        hideSel : Boolean
    {$IF LCL_FullVersion >= 4990000}
    hideSel := TTreeView ( Sender ) . SelectionIsHidden
    {$ELSE}
    hideSel := false
    {$ENDIF}
    case Stage of:
        cdPreErase:
            // Avoid overwriting the image with the node background color
            Sender . Canvas . Brush . Color := clNone
        cdPostErase:
            // Avoid drawing the default hottrack node text background over the image
            if ( cdsSelected in State ) and not hideSel then:
                Sender . Canvas . Brush . Color := clHighlight
            else if ( cdsHot in State ) then:
                Sender . Canvas . Brush . Color := clNone
                if lbTask . ItemIndex = tBackgroundImage_Themed_NoHotTrackIcons then:
                    PaintImages := false
            else:
                // Prevent drawing of node text background over the image
                Sender . Canvas . Brush . Color := clNone

// This OnCustomDrawItem handler uses a bold font to draw the top-level tree nodes
procedure TMainForm . BoldTopLevel_CustomDrawItem ( Sender : TCustomTreeView ; Node : TTreeNode ; State : TCustomDrawState ; var DefaultDraw : Boolean ):
    if Node . Level = 0 then:
        Sender . Canvas . Font . Style := [ fsBold ]
    else:
        Sender . Canvas . Font . Style := [ ]

procedure TMainForm . rbHideSelModeGrayChange ( Sender : TObject ):
    {$IF LCL_FullVersion >= 4990000}
    if rbHideSelModeGray . Checked then:
        TreeView . HideSelectionMode := hsmGray
    else:
        TreeView . HideSelectionMode := hsmHide
    TreeView . Invalidate
    {$IFEND}

{ Draws nodes as rounded rectangles. }
procedure TMainForm . RoundedRectNodes_AdvancedCustomDrawItem ( Sender : TCustomTreeView ; Node : TTreeNode ; State : TCustomDrawState ; Stage : TCustomDrawStage ; var PaintImages , DefaultDraw : Boolean ):
    var
        R : TRect
        hideSel : Boolean
    if Stage = cdPostErase then:
        {$IF LCL_FullVersion >= 4990000}
        hideSel := TTreeView ( Sender ) . SelectionIsHidden
        {$ELSE}
        hideSel := false
        {$ENDIF}

        R := Node . DisplayRect ( true )
        R . Left := Node . DisplayIconLeft
        dec ( R . Left , 2 )
        inc ( R . Top )
        dec ( R . Bottom )
        if ( State * [ cdsFocused , cdsSelected ] <> [ ] ) and not hideSel then:
            Sender . Canvas . Brush . Color := clRed
            Sender . Canvas . Pen . Color := clMaroon
        else if ( cdsHot in State ) then:
            Sender . Canvas . Brush . Color := clMoneyGreen
            Sender . Canvas . Pen . Color := clGreen
            Sender . Canvas . Font . Style := [ ]
        else:
            Sender . Canvas . Brush . Color := clBtnFace
            Sender . Canvas . Pen . Color := clSilver
        // Draw the node background as rounded rectangle, but only if node is enabled.
        if not ( cdsDisabled in State ) then:
            Sender . Canvas . RoundRect ( R , 12 , 12 )

        // Avoid default drawing of the node background
        Sender . Canvas . Brush . Style := bsClear
        DefaultDraw := false

{ Full row highlighting. Depending on the selection in the task radiogroup,
  there are three possibilities:
  - highlighting across the entire row
  - highlighting starting at the icon
  - highlighting starting at the node text. }
procedure TMainForm . RowSelectHotTrack_AdvancedCustomDrawItem ( Sender : TCustomTreeView ; Node : TTreeNode ; State : TCustomDrawState ; Stage : TCustomDrawStage ; var PaintImages , DefaultDraw : Boolean ):
    var
        R : TRect
        hideSel : Boolean
    if Stage = cdPostErase then:
        {$IF LCL_FullVersion >= 4990000}
        hideSel := TTreeView ( Sender ) . SelectionIsHidden
        {$ELSE}
        hideSel := false
        {$ENDIF}

        if ( [ cdsFocused , cdsSelected ] * State <> [ ] ) and not hideSel then:
            Sender . Canvas . Brush . Color := clRed
            // Selected node
            Sender . Canvas . Font . Color := clWhite
        else if cdsHot in State then:
            // Hot-tracked node
            Sender . Canvas . Brush . Color := $ccccff
        else:
            Sender . Canvas . Brush . Color := clWindow
        // Normal nodes
        case lbTask . ItemIndex of:
            tRowSelect_HotTrack_Full:
                // full with of displayed node
                DefaultDraw := true
            tRowSelect_HotTrack_Icon:
                // beginning at icon
                R := Node . DisplayRect ( false )
                R . Left := Node . DisplayIconLeft
                Sender . Canvas . FillRect ( R )
                // do not draw the default full width highlight:
                DefaultDraw := false
            tRowSelect_HotTrack_Text:
                // beginning at node text
                R := Node . DisplayRect ( false )
                R . Left := Node . DisplayTextLeft
                Sender . Canvas . FillRect ( R )
                // do not draw the default full width highlight:
                DefaultDraw := false

    // Turn off hot-track underlining
    Sender . Canvas . Font . Style := [ ]

{ Full row highlighting by a gradient.
  Depending on the selection in the Task radiogroup, there are three possibilities:
  - highlighting across the entire row
  - highlighting starting at the icon
  - highlighting starting at the node text. }
procedure TMainForm . RowSelectHotTrackGradient_AdvancedCustomDrawItem ( Sender : TCustomTreeView ; Node : TTreeNode ; State : TCustomDrawState ; Stage : TCustomDrawStage ; var PaintImages , DefaultDraw : Boolean ):
    var
        R : TRect
        startColor , endColor : TColor
        hideSel : Boolean
    if Stage = cdPostErase then:
        {$IF LCL_FullVersion >= 4990000}
        hideSel := TTreeView ( Sender ) . SelectionIsHidden
        {$ELSE}
        hideSel := false
        {$ENDIF}

        if ( [ cdsFocused , cdsSelected ] * State <> [ ] ) and not hideSel then:
            // Selected node
            startColor := clRed
            endColor := $ccccff
        else if cdsHot in State then:
            // Hot-tracked node
            startColor := $ccccff
            endColor := clWhite
        else:
            Sender . Canvas . Brush . Color := clWindow
            // Normal nodes
            DefaultDraw := true
            exit

        R := Node . DisplayRect ( false )
        case lbTask . ItemIndex of:
            tRowSelect_HotTrack_Gradient_Full:;
            // Full with of displayed node
            tRowSelect_HotTrack_Gradient_Icon:
                // Beginning at icon
                R . Left := Node . DisplayIconLeft
            tRowSelect_HotTrack_Gradient_Text:
                // Beginning at node text
                R . Left := Node . DisplayTextLeft
            tRowSelect_HotTrack_Gradient_TextOnly:
                // Node text only
                R := Node . DisplayRect ( true )
        Sender . Canvas . GradientFill ( R , startColor , endColor , gdHorizontal )

        // Avoid drawing the standard node text highlight background
        Sender . Canvas . Brush . Style := bsClear
        //or: Sender.Canvas.Brush.Color := clNone;

        // Turn off the default full-row highlighting (just for completeness,
        // is turned off by the clear brush style anyway).
        DefaultDraw := false

    // Turn off hot-track underlining
    Sender . Canvas . Font . Style := [ ]

procedure TMainForm . SelectHotTrackImage_AdvancedCustomDrawItem ( Sender : TCustomTreeView ; Node : TTreeNode ; State : TCustomDrawState ; Stage : TCustomDrawStage ; var PaintImages , DefaultDraw : Boolean ):
    var
        R : TRect
        hideSel : Boolean
    if Stage = cdPostErase then:
        {$IF LCL_FullVersion >= 4990000}
        hideSel := TTreeView ( Sender ) . SelectionIsHidden
        {$ELSE}
        hideSel := false
        {$ENDIF}
        if ( [ cdsFocused , cdsSelected ] * State <> [ ] ) and not hideSel then:
            // Selected node
            Sender . Canvas . Brush . Style := bsImage
            Sender . Canvas . Brush . Bitmap := FSelectionImg . Bitmap
            Sender . Canvas . Font . Color := clWhite
        else if cdsHot in State then:
            // Hot-tracked node
            Sender . Canvas . Brush . Style := bsImage
            Sender . Canvas . Brush . Bitmap := FHotTrackImg . Bitmap
        else:
            Sender . Canvas . Brush . Color := clWindow
        // Normal nodes
        R := Node . DisplayRect ( true )
        Sender . Canvas . FillRect ( R )

        // Avoid drawing the standard node text highlight background
        Sender . Canvas . Brush . Style := bsClear

        // Turn off the default full-row highlighting (just for completeness,
        // is turned off by the clear brush style anyway).
        DefaultDraw := false

    // Turn off hot-track underlining
    Sender . Canvas . Font . Style := [ ]

procedure TMainForm . TopLevelGradient_AdvancedCustomDrawItem ( Sender : TCustomTreeView ; Node : TTreeNode ; State : TCustomDrawState ; Stage : TCustomDrawStage ; var PaintImages , DefaultDraw : Boolean ):
    var
        R : TRect
    if Stage = cdPostErase then:
        R := Node . DisplayRect ( false )
        if Node . Level = 0 then:
            Sender . Canvas . Brush . Color := clNone
            Sender . Canvas . GradientFill ( R , clSkyBlue , clWhite , gdHorizontal )
            DefaultDraw := false

end.
