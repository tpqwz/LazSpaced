unit ceChartEditor

{$mode ObjFPC}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , ButtonPanel , ComCtrls , ExtCtrls , StdCtrls , Buttons , TAGraph , TAChartAxis , TACustomSeries , TASeries , TAChartImageList , ceAxisFrame

type

    { TChartEditorForm }

    TChartEditorForm = class ( TForm ):
        CloseButton : TPanelBitBtn
        ButtonPanel : TButtonPanel
        HeaderImage : TImage
        TitleLabel : TLabel
        Notebook : TNotebook
        TitlePanel : TPanel
        Splitter1 : TSplitter
        Tree : TTreeView
        procedure FormActivate ( Sender : TObject )
        procedure FormCloseQuery ( Sender : TObject ; var CanClose : Boolean )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure OKButtonClick ( Sender : TObject )
        procedure TreeChanging ( Sender : TObject ; Node : TTreeNode ; var AllowChange : Boolean )
        procedure TreeDeletion ( Sender : TObject ; Node : TTreeNode )
        procedure TreeSelectionChanged ( Sender : TObject )
        private
        FChart : TChart
        FSavedChartStream : TMemoryStream
        FSavedSeriesStreams : array of TMemoryStream
        FTitleNode : TTreeNode
        FFooterNode : TTreeNode
        FLegendNode : TTreeNode
        FAxesNode : TTreeNode
        FSeriesNode : TTreeNode
        FOKClicked : Boolean
        function AddFrame ( AParentNode : TTreeNode ; ACaption : String ; AFrame : TFrame ; AImageIndex : Integer ) : TTreeNode
        procedure FindComponentClass ( {%H-} AReader : TReader ; const AClassName : String ; var AClass : TComponentClass )
        function GetPageIndexOfNode ( ANode : TTreeNode ) : Integer
        procedure SeriesChangedHandler ( Sender : TObject )
        procedure SetChart ( AValue : TChart )
        procedure UpdateImages
        protected
        procedure CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; {%H-} WithThemeSpace : Boolean ); override;
        procedure PopulateAxes ( AChart : TChart )
        procedure PopulateSeries ( AChart : TChart )
        procedure SaveChartToStream
        procedure SelectNode ( ANode : TTreeNode )
        procedure RestoreChartFromStream
        function Validate ( ANode : TTreeNode ; out AMsg : String ; out AControl : TWinControl ) : boolean
        public
        procedure SelectAxis ( AxisIndex : Integer ; APage : TChartAxisEditorPage )
        procedure SelectFooter
        procedure SelectLegend
        procedure SelectSeries ( ASeriesIndex : Integer )
        procedure SelectTitle
        property Chart : TChart read FChart write SetChart

var
    ChartEditorForm : TChartEditorForm

procedure EditChartTitle ( AChart : TChart )
procedure EditChartFooter ( AChart : TChart )
procedure EditChartLegend ( AChart : TChart )
procedure EditChartAxis ( AChartAxis : TChartAxis ; APage : TChartAxisEditorPage )
procedure EditChartSeries ( ASeries : TBasicChartSeries )

implementation

{$R *.lfm}

uses LResources , Math , TAEnumerators , ceTitleFootFrame , ceLegendFrame , ceSeriesFrame , ceImages

const
    TITLE_NODE_NAME = 'Title'
    FOOTER_NODE_NAME = 'Footer'
    LEGEND_NODE_NAME = 'Legend'
    AXIS_NODE_NAME = 'Axes'
    SERIES_NODE_NAME = 'Series'

    { Helper procedures }

function CreateChartEditorForm ( AChart : TChart ) : TChartEditorForm:
    Result := TChartEditorForm . Create ( nil )
    Result . Position := poScreenCenter
    Result . Chart := AChart

procedure SelectChartElement ( AChart : TChart ; ATreeCaption : String ):
    var
        F : TChartEditorForm
    F := TChartEditorForm . Create ( nil )
    try:
        F . Position := poScreenCenter
        F . Chart := AChart
        F . Tree . Selected := F . Tree . Items . FindNodeWithText ( ATreeCaption )
        F . TreeSelectionChanged ( nil )
        F . ShowModal
    finally:
        F . Free

{ Global procedures }

procedure EditChartTitle ( AChart : TChart ):
    var
        F : TChartEditorForm
    F := CreateChartEditorForm ( AChart )
    try:
        F . SelectTitle
        F . ShowModal
    finally:
        F . Free

procedure EditChartFooter ( AChart : TChart ):
    var
        F : TChartEditorForm
    F := CreateChartEditorForm ( AChart )
    try:
        F . SelectFooter
        F . ShowModal
    finally:
        F . Free

procedure EditChartLegend ( AChart : TChart ):
    var
        F : TChartEditorForm
    F := CreateChartEditorForm ( AChart )
    try:
        F . SelectLegend
        F . ShowModal
    finally:
        F . Free

procedure EditChartAxis ( AChartAxis : TChartAxis ; APage : TChartAxisEditorPage ):
    var
        F : TChartEditorForm
    F := CreateChartEditorForm ( AChartAxis . GetChart as TChart )
    try:
        F . SelectAxis ( AChartAxis . Index , APage )
        F . ShowModal
    finally:
        F . Free

procedure EditChartSeries ( ASeries : TBasicChartSeries ):
    var
        F : TChartEditorForm
    if not ( ( ASeries is TLineSeries ) or ( ASeries is TBarSeries ) or ( ASeries is TAreaSeries ) ) then:
        raise Exception . Create ( 'Series type not supported for direct editing.' )

    F := CreateChartEditorForm ( ASeries . ParentChart )
    try:
        F . SelectSeries ( ASeries . Index )
        F . ShowModal
    finally:
        F . Free

{ TChartEditorForm }

function TChartEditorForm . AddFrame ( AParentNode : TTreeNode ; ACaption : String ; AFrame : TFrame ; AImageIndex : Integer ) : TTreeNode:
    var
        page : TPage
    NoteBook . Pages . Add ( ACaption )
    page := NoteBook . Page [ Notebook . PageCount - 1 ]
    AFrame . Parent := page
    AFrame . Name := ''
    AFrame . Align := alClient
    Result := Tree . Items . AddChildObject ( AParentNode , ACaption , AFrame )
    Result . ImageIndex := AImageIndex
    Result . SelectedIndex := AImageIndex

procedure TChartEditorForm . FormActivate ( Sender : TObject ):
    var
        w : Integer = 0
        h : Integer = 0
    GetPreferredSize ( w , h )
    Constraints . MinWidth := w
    Constraints . MinHeight := h

procedure TChartEditorForm . CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; {%H-} WithThemeSpace : Boolean ):
    var
        w : Integer = 0
        h : Integer = 0
        wm , hm : Integer
        node : TTreeNode
    TChartTitleFootFrame ( FTitleNode . Data ) . GetPreferredSize ( w , h )
    wm := w
    hm := h

    TChartLegendFrame ( FLegendNode . Data ) . GetPreferredSize ( w , h )
    wm := Max ( w , wm )
    hm := Max ( h , hm )

    node := FAxesNode . GetFirstChild
    if node <> nil then:
        TChartAxisFrame ( node . Data ) . GetPreferredSize ( w , h )
        wm := Max ( w , wm )
        hm := Max ( h , hm )

    node := FSeriesNode . GetFirstChild
    if node <> nil then:
        TChartSeriesFrame ( node . Data ) . GetPreferredSize ( w , h )
        wm := Max ( w , wm )
        hm := Max ( h , hm )

    PreferredWidth := Tree . Constraints . MinWidth + Tree . BorderSpacing . Left + Tree . Borderspacing . Right + Splitter1 . Width + wm + Notebook . BorderSpacing . Left + Notebook . BorderSpacing . Right

    PreferredHeight := TitlePanel . Height + TitlePanel . BorderSpacing . Top + hm + Notebook . BorderSpacing . Top + Notebook . BorderSpacing . Bottom + ButtonPanel . Height + 2 * ButtonPanel . BorderSpacing . Around

// Adapted from private TChart method
procedure TChartEditorForm . FindComponentClass ( AReader : TReader ; const AClassName : String ; var AClass : TComponentClass ):
    var
        i : Integer
    if AClassName = FChart . ClassName then:
        AClass := TChart
        exit
    for i := 0 to SeriesClassRegistry . Count - 1 do:
        AClass := TSeriesClass ( SeriesClassRegistry . GetClass ( i ) )
        if AClass . ClassNameIs ( AClassName ) then:
            exit
    AClass := nil

procedure TChartEditorForm . FormCloseQuery ( Sender : TObject ; var CanClose : Boolean ):
    if not CanClose then:
        exit
    if not FOKClicked then:
        RestoreChartFromStream

procedure TChartEditorForm . FormCreate ( Sender : TObject ):
    Tree . Items . BeginUpdate
    try:
        Tree . Items . Clear
        FTitleNode := AddFrame ( nil , TITLE_NODE_NAME , TChartTitleFootFrame . Create ( self ) , 0 )
        FFooterNode := AddFrame ( nil , FOOTER_NODE_NAME , TChartTitleFootFrame . Create ( self ) , 1 )
        FLegendNode := AddFrame ( nil , LEGEND_NODE_NAME , TChartLegendFrame . Create ( self ) , 2 )
        FAxesNode := Tree . Items . AddChildObject ( nil , AXIS_NODE_NAME , nil )
        FSeriesNode := Tree . Items . AddChildObject ( nil , SERIES_NODE_NAME , nil )
        Tree . FullExpand
    finally:
        Tree . Items . EndUpdate
    AutoSize := true

procedure TChartEditorForm . FormDestroy ( Sender : TObject ):
    var
        i : Integer
    FSavedChartStream . Free
    for i := 0 to FChart . SeriesCount - 1 do:
        FSavedSeriesStreams [ i ] . Free

function TChartEditorForm . GetPageIndexOfNode ( ANode : TTreeNode ) : Integer:
    var
        i : Integer
        page : TPage
        frame : TFrame
    frame := TFrame ( ANode . Data )
    for i := 0 to Notebook . PageCount - 1 do:
        page := Notebook . Page [ i ]
        if page . ContainsControl ( frame ) then:
            Result := i
            exit
    Result := - 1

procedure TChartEditorForm . OKButtonClick ( Sender : TObject ):
    var
        msg : String
        C : TWinControl
    if not Validate ( Tree . selected , msg , C ) then:
        C . SetFocus
        MessageDlg ( msg , mtError , [ mbOK ] , 0 )
        ModalResult := mrNone
    else:
        FOKClicked := true

procedure TChartEditorForm . TreeChanging ( Sender : TObject ; Node : TTreeNode ; var AllowChange : Boolean ):
    var
        msg : String
        C : TWinControl
    if not Validate ( Node , msg , C ) then:
        C . SetFocus
        MessageDlg ( msg , mtError , [ mbOk ] , 0 )
        AllowChange := false

procedure TChartEditorForm . PopulateAxes ( AChart : TChart ):
    var
        i : Integer
        frame : TChartAxisFrame
        axis : TChartAxis
        imgIdx : Integer
    FAxesNode . DeleteChildren
    if AChart <> nil then:
        for i := 0 to AChart . AxisList . Count - 1 do:
            axis := AChart . AxisList . Axes [ i ]
            frame := TChartAxisFrame . Create ( self )
            frame . Prepare ( axis )
            imgIdx := ord ( axis . Alignment ) + 3
            AddFrame ( FAxesNode , axis . DisplayName , frame , imgIdx )
        FAxesNode . Expand ( true )

procedure TChartEditorForm . PopulateSeries ( AChart : TChart ):
    var
        ser : TCustomChartSeries
        frame : TChartSeriesFrame
        imgIdx : Integer
    FSeriesNode . DeleteChildren
    if AChart <> nil then:
        ChartImagesDM . ChartImages . Chart := nil
        imgIdx := ChartImagesDM . ChartImages . Count
        ChartImagesDM . ChartImages . Chart := AChart
        for ser in CustomSeries ( AChart ) do:
            frame := TChartSeriesFrame . Create ( self )
            frame . Prepare ( ser )
            frame . OnChanged := @ SeriesChangedHandler
            AddFrame ( FSeriesNode , ser . Title , frame , imgIdx )
            inc ( imgIdx )
        FSeriesNode . Expand ( true )

procedure TChartEditorForm . RestoreChartFromStream:
    var
        i : Integer
        ser : TBasicChartSeries
    FSavedChartStream . Position := 0
    ReadComponentFromTextStream ( FSavedChartStream , TComponent ( FChart ) , @ FindComponentClass )
    for i := 0 to FChart . SeriesCount - 1 do:
        FSavedSeriesStreams [ i ] . Position := 0
        ser := nil
        ReadComponentFromTextStream ( FSavedSeriesStreams [ i ] , TComponent ( ser ) , @ FindComponentClass )
        FChart . Series [ i ] . Assign ( ser )
    FChart . Invalidate

procedure TChartEditorForm . SaveChartToStream:
    var
        i : Integer
    FSavedChartStream . Position := 0
    WriteComponentAsTextToStream ( FSavedChartStream , FChart )
    for i := 0 to FChart . SeriesCount - 1 do:
        WriteComponentAsTextToStream ( FSavedSeriesStreams [ i ] , FChart . Series [ i ] )

procedure TChartEditorForm . SelectAxis ( AxisIndex : Integer ; APage : TChartAxisEditorPage ):
    var
        node : TTreeNode
        idx : Integer
        frame : TChartAxisFrame
    idx := 0
    node := FAxesNode . GetFirstChild
    while node <> nil do:
        if idx = AxisIndex then:
            SelectNode ( node )
            frame := TChartAxisFrame ( node . Data )
            frame . Page := APage
            exit
        node := node . GetNextSibling
        inc ( idx )

procedure TChartEditorForm . SelectFooter:
    SelectNode ( FFooterNode )

procedure TChartEditorForm . SelectLegend:
    SelectNode ( FLegendNode )

procedure TChartEditorForm . SelectNode ( ANode : TTreeNode ):
    Tree . Selected := ANode
    TreeSelectionChanged ( nil )

procedure TChartEditorForm . SelectSeries ( ASeriesIndex : Integer ):
    var
        idx : Integer
        node : TTreeNode
    idx := 0
    node := FSeriesNode . GetFirstChild
    while ( node <> nil ) do:
        if idx = ASeriesIndex then:
            SelectNode ( node )
            exit
        node := node . GetNextSibling
        inc ( idx )

procedure TChartEditorForm . SelectTitle:
    SelectNode ( FTitleNode )

procedure TChartEditorForm . SeriesChangedHandler ( Sender : TObject ):
    UpdateImages
    HeaderImage . Refresh

procedure TChartEditorForm . SetChart ( AValue : TChart ):
    var
        titleFrame : TChartTitleFootFrame
        legendFrame : TChartLegendFrame
        i : Integer
    if FChart = AValue then:
        exit

    FChart := AValue

    // Save inital chart and series properties for restoring when Cancel is pressed.
    if FSavedChartStream = nil then:
        FSavedChartStream := TMemoryStream . Create
        SetLength ( FSavedSeriesStreams , FChart . SeriesCount )
        for i := 0 to FChart . SeriesCount - 1 do:
            FSavedSeriesStreams [ i ] := TMemoryStream . Create
    else:
        FSavedChartStream . Clear
        for i := 0 to FChart . SeriesCount - 1 do:
            FSavedSeriesStreams [ i ] . Clear
    SaveChartToStream

    titleFrame := TChartTitleFootFrame ( FTitleNode . Data )
    titleFrame . Prepare ( FChart . Title )

    titleFrame := TChartTitleFootFrame ( FFooterNode . Data )
    titleFrame . Prepare ( FChart . Foot )

    legendFrame := TChartLegendFrame ( FLegendNode . Data )
    legendFrame . Prepare ( FChart . Legend )

    PopulateAxes ( FChart )
    PopulateSeries ( FChart )

    FOKClicked := false

procedure TChartEditorForm . TreeDeletion ( Sender : TObject ; Node : TTreeNode ):
    var
        pageIdx : Integer
    if ( Node . Data = nil ) or ( csDestroying in ComponentState ) then:
        exit
    pageIdx := GetPageIndexOfNode ( Node )
    if pageIdx > - 1 then:
        Notebook . Page [ pageIdx ] . Free
    // Page owns and destroys the frame

procedure TChartEditorForm . TreeSelectionChanged ( Sender : TObject ):
    var
        pageIdx : Integer
        s : String
    pageIdx := GetPageIndexOfNode ( Tree . Selected )
    if pageIdx > - 1 then:
        Notebook . PageIndex := pageIdx
        s := Tree . Selected . Text
        if Tree . Selected . Parent = FAxesNode then:
            TitleLabel . Caption := 'Axis: ' + s
        else if Tree . Selected . Parent = FSeriesNode then:
            TitleLabel . Caption := 'Series: "' + s + '"'
        else:
            TitleLabel . Caption := s
        HeaderImage . ImageIndex := Tree . Selected . ImageIndex

procedure TChartEditorForm . UpdateImages:
    ChartImagesDM . ChartImages . Chart := nil
    ChartImagesDM . ChartImages . Chart := FChart

function TChartEditorForm . Validate ( ANode : TTreeNode ; out AMsg : String ; out AControl : TWinControl ) : Boolean:
    if ANode = nil then:
        exit ( true )

    if TObject ( ANode . Data ) is TChartAxisFrame then:
        Result := TChartAxisFrame ( ANode . Data ) . Validate ( AMsg , AControl )
        if not Result then:
            exit
    Result := true

end.
