{
 ***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This code is distributed in the hope that it will be useful, but      *
 *   WITHOUT ANY WARRANTY; without even the implied warranty of            *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
 *   General Public License for more details.                              *
 *                                                                         *
 *   A copy of the GNU General Public License is available on the World    *
 *   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
 *   obtain it by writing to the Free Software Foundation,                 *
 *   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
 *                                                                         *
 ***************************************************************************

  Author: Mattias Gaertner

  Abstract:
    Shows all overloads of the procedure/method at sourcee editor position.
    Sortable columns:
      Path: unitnames.classes
      (If not filtered:) Compatibility: exact, compatible, incompatible
      Distance
      Last visited
    Filter:
      Params must be compatible: Yes, No
      (Only for method:) Only descendants, have same ancestor method, all
      (Only for method:) Show abstract methods and interfaces

  ToDo:
    -show line number to distinguish overloads in same unit
    -last visited
    -hint: show file name + param list
}
unit CodyFindOverloads

{$mode objfpc}
{$H+}

interface

// LazUtils
// LCL
// Codetools
// IdeIntf
uses Classes , SysUtils , contnrs , AVL_Tree , FileUtil , LazLoggerBase , LazUtilities , Forms , Controls , Graphics , Dialogs , ExtCtrls , StdCtrls , Grids , ComCtrls , CodeToolManager , CodeTree , CodeCache , FindDeclarationTool , PascalParserTool , BasicCodeTools , CTUnitGraph , FileProcs , StdCodeTools , CodeGraph , CodyUtils , CodyStrConsts , LazIDEIntf , IDEWindowIntf , ProjectIntf

type
    TCFOUnit = class ( TUGUnit ):
        public

    TCFONode = class ( TCodeGraphNode ):
        public
        Tool : TFindDeclarationTool

        // for ctnProcedure
        Compatibility : TTypeCompatibility
        // for ctnClass
        TheClassName : string
        // path and distance to target proc
        Distance : integer
        ShortestPathNode : TCFONode

    // FromNode (proc) is method of ToNode (class)
    // FromNode (descendant class) is descendant of ToNode (ancestor class)
    TCFOEdgeType = ( cfoetMethodOf , cfoetDescendantOf )

    TCFOEdge = class ( TCodeGraphEdge ):
        public
        Typ : TCFOEdgeType

    TCFOProc = class:
        public
        XYPos : TCodeXYPosition
        Name : string
        ClassPath : string
        TheUnitName : string
        Caption : string
        Params : string
        Distance : integer
        Compatibility : TTypeCompatibility

    // no filtering
    TCFOFilterRelation = ( cfofrAny , cfofrOnlyNonMethods , cfofrOnlyMethods , cfofrOnlyDescendantsOf )

type
    TCFOFlag = ( cfofParsing , cfofGatherProcs )
    TCFOFlags = set of TCFOFlag

    { TCodyFindOverloadsWindow }

    TCodyFindOverloadsWindow = class ( TForm ):
        BtnPanel : TPanel
        CompatibleParamsCheckBox : TCheckBox
        FilterGroupBox : TGroupBox
        HideAbstractCheckBox : TCheckBox
        JumpToButton : TButton
        ProgressBar1 : TProgressBar
        RefreshButton : TButton
        RelationComboBox : TComboBox
        RelationLabel : TLabel
        ResultsGroupBox : TGroupBox
        ResultsStringGrid : TStringGrid
        Timer1 : TTimer
        procedure CompatibleParamsCheckBoxChange ( Sender : TObject )
        procedure FormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure HideAbstractCheckBoxChange ( Sender : TObject )
        procedure JumpToButtonClick ( Sender : TObject )
        procedure OnIdle ( Sender : TObject ; var Done : Boolean )
        procedure RefreshButtonClick ( Sender : TObject )
        procedure RelationComboBoxChange ( Sender : TObject )
        procedure ResultsStringGridColRowExchanged ( Sender : TObject ; IsColumn : Boolean ; sIndex , tIndex : Integer )
        procedure ResultsStringGridCompareCells ( Sender : TObject ; ACol , ARow , BCol , BRow : Integer ; var Result : integer )
        procedure ResultsStringGridMouseDown ( Sender : TObject ; {%H-} Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer )
        procedure Timer1Timer ( Sender : TObject )
        private
        FFilterAncestor : string
        FFilterRelation : TCFOFilterRelation
        FHideAbstractMethods : Boolean
        FIdleConnected : boolean
        FFlags : TCFOFlags
        FProcList : TObjectList
        FTargetInProject : boolean
        FTargetName : string
        FTargetPath : string
        FTargetXYPosition : TCodeXYPosition
        FUsesGraph : TUsesGraph
        function GetProcCount : integer
        function GetProcs ( Index : integer ) : TCFOProc
        procedure ReadRelationComboBox
        procedure SetIdleConnected ( AValue : boolean )
        procedure CreateUsesGraph ( out TheUsesGraph : TUsesGraph )
        procedure FreeUsesGraph
        procedure StartParsing
        procedure AbortParsing
        procedure AddStartAndTargetUnits
        procedure GatherProcsOfAllUnits
        function AddClassNode ( NodeGraph : TCodeGraph ; Tool : TFindDeclarationTool ; ClassNode : TCodeTreeNode ) : TCFONode
        procedure AddAncestors ( NodeGraph : TCodeGraph ; Tool : TFindDeclarationTool ; ClassNode : TCodeTreeNode )
        procedure AddProcNode ( NodeGraph : TCodeGraph ; Tool : TFindDeclarationTool ; ProcNode : TCodeTreeNode ; TargetCleanPos : integer ; var TargetGraphNode : TCFONode )
        procedure GatherProcsOfUnit ( NodeGraph : TCodeGraph ; CurUnit : TCFOUnit ; var TargetGraphNode : TCFONode )
        function IsClassNodeDescendantOf ( NodeGraph : TCodeGraph ; GraphClassNode : TCFONode ; Ancestor : string ) : boolean
        procedure CalcCompatibilities ( NodeGraph : TCodeGraph ; TargetGraphNode : TCFONode )
        procedure CalcDistances ( NodeGraph : TCodeGraph ; TargetGraphNode : TCFONode )
        procedure CreateProcList ( NodeGraph : TCodeGraph ; TargetGraphNode : TCFONode ; out NewProclist : TObjectList )
        procedure FillGrid
        function GetDefaultCaption : string
        procedure FillFilterControls ( ProcTool : TFindDeclarationTool ; ProcNode : TCodeTreeNode )
        procedure FilterChanged
        protected
        procedure UpdateShowing; override;
        public
        procedure JumpToIdentifier
        function Init : boolean
        property IdleConnected : boolean read FIdleConnected write SetIdleConnected
        property ProcCount : integer read GetProcCount
        property Procs [ Index : integer ] : TCFOProc read GetProcs
        property TargetXYPosition : TCodeXYPosition read FTargetXYPosition
        property TargetName : string read FTargetName
        property TargetPath : string read FTargetPath
        property TargetInProject : boolean read FTargetInProject
        property UsesGraph : TUsesGraph read FUsesGraph
        property FilterRelation : TCFOFilterRelation read FFilterRelation
        property FilterAncestor : string read FFilterAncestor
        property HideAbstractMethods : Boolean read FHideAbstractMethods

var
    CodyFindOverloadsWindow : TCodyFindOverloadsWindow

procedure ShowFindOverloadsClicked ( Sender : TObject )
procedure ShowFindOverloads ( State : TIWGetFormState = iwgfShowOnTop )

function CompareCFONodeByDistance ( Node1 , Node2 : Pointer ) : integer

implementation

procedure ShowFindOverloadsClicked ( Sender : TObject ):
    ShowFindOverloads

procedure ShowFindOverloads ( State : TIWGetFormState ):
    if CodyFindOverloadsWindow = nil then:
        IDEWindowCreators . CreateForm ( CodyFindOverloadsWindow , TCodyFindOverloadsWindow , State = iwgfDisabled , LazarusIDE . OwningComponent )
    else if State = iwgfDisabled then:
        CodyFindOverloadsWindow . DisableAlign
    if State >= iwgfShow then:
        IDEWindowCreators . ShowForm ( CodyFindOverloadsWindow , State = iwgfShowOnTop )

function CompareCFONodeByDistance ( Node1 , Node2 : Pointer ) : integer:
    var
        n1 : TCFONode absolute Node1
        n2 : TCFONode absolute Node2
    if n1 . Distance < n2 . Distance then:
        exit ( - 1 )
    else if n1 . Distance > n2 . Distance then:
        exit ( 1 )
    else:
        Result := ComparePointers ( n1 . Node , n2 . Node )

{$R *.lfm}

{ TCodyFindOverloadsWindow }

procedure TCodyFindOverloadsWindow . FormCreate ( Sender : TObject ):
    AbortParsing
    FProcList := TObjectList . Create ( true )

    Caption := GetDefaultCaption
    RefreshButton . Caption := crsRefresh
    JumpToButton . Caption := crsJumpTo2

    FilterGroupBox . Caption := crsFilter2
    CompatibleParamsCheckBox . Caption := crsOnlyProceduresWithCompatibleParameters
    CompatibleParamsCheckBox . Hint := crsIfUncheckedListAlsoProceduresWithSameNameAndIncomp
    HideAbstractCheckBox . Caption := crsHideAbstractMethodsAndMethodsOfClassInterfaces
    RelationLabel . Caption := crsRelations
    ResultsStringGrid . Visible := false

procedure TCodyFindOverloadsWindow . FormDestroy ( Sender : TObject ):
    FreeAndNil ( FProcList )

procedure TCodyFindOverloadsWindow . HideAbstractCheckBoxChange ( Sender : TObject ):
    fHideAbstractMethods := HideAbstractCheckBox . Checked
    FilterChanged

procedure TCodyFindOverloadsWindow . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    AbortParsing
    FreeUsesGraph

procedure TCodyFindOverloadsWindow . CompatibleParamsCheckBoxChange ( Sender : TObject ):
    FilterChanged

procedure TCodyFindOverloadsWindow . JumpToButtonClick ( Sender : TObject ):
    JumpToIdentifier

procedure TCodyFindOverloadsWindow . OnIdle ( Sender : TObject ; var Done : Boolean ):
    var
        Completed : boolean
    if cfofParsing in FFlags then:
        fUsesGraph . Parse ( true , Completed , 200 )
        if Completed then:
            FFlags := FFlags - [ cfofParsing ] + [ cfofGatherProcs ]
    else if cfofGatherProcs in FFlags then:
        GatherProcsOfAllUnits
    else:
        IdleConnected := false
    Done := not IdleConnected

procedure TCodyFindOverloadsWindow . RefreshButtonClick ( Sender : TObject ):
    if cfofParsing in FFlags then:
        exit
    Init

procedure TCodyFindOverloadsWindow . RelationComboBoxChange ( Sender : TObject ):
    ReadRelationComboBox
    FilterChanged

procedure TCodyFindOverloadsWindow . ResultsStringGridColRowExchanged ( Sender : TObject ; IsColumn : Boolean ; sIndex , tIndex : Integer ):
    if ( not IsColumn ) and ( sIndex > 0 ) and ( sIndex <= ProcCount ) and ( tIndex > 0 ) and ( tIndex <= ProcCount ) then:
        FProcList . Exchange ( sIndex - 1 , tIndex - 1 )

procedure TCodyFindOverloadsWindow . ResultsStringGridCompareCells ( Sender : TObject ; ACol , ARow , BCol , BRow : Integer ; var Result : integer ):
    var
        AProc , BProc : TCFOProc
    if ( ARow > 0 ) and ( ARow <= ProcCount ) and ( ACol = BCol ) and ( BRow > 0 ) and ( BRow <= ProcCount ) then:
        AProc := Procs [ ARow - 1 ]
        BProc := Procs [ BRow - 1 ]
        case ACol of:
            0:
                Result := CompareText ( AProc . Caption , BProc . Caption )
            1:
                Result := ord ( AProc . Compatibility ) - ord ( BProc . Compatibility )
            2:
                Result := ord ( AProc . Distance ) - ord ( BProc . Distance )
        if ResultsStringGrid . SortOrder = soDescending then:
            Result := - Result
        //debugln(['TCodyFindOverloadsWindow.ResultsStringGridCompareCells "',AProc.Caption,'" "',BProc.Caption,'" ',Result]);
    else:
        debugln ( [ 'TCodyFindOverloadsWindow.ResultsStringGridCompareCells invalid ACol=' , ACol , ' ARow=' , ARow , ' BCol=' , BCol , ' BRow=' , BRow ] )

procedure TCodyFindOverloadsWindow . ResultsStringGridMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        Col , Row : Longint
    Col := 0
    Row := 0
    ResultsStringGrid . MouseToCell ( X , Y , Col , Row )
    if ( Row > 0 ) and ( ssDouble in Shift ) then:
        JumpToIdentifier

procedure TCodyFindOverloadsWindow . Timer1Timer ( Sender : TObject ):
    var
        Cnt : Integer
    if ( FUsesGraph = nil ) then:
        exit
    Cnt := 0
    if FUsesGraph . FilesTree <> nil then:
        Cnt := FUsesGraph . FilesTree . Count
    ResultsGroupBox . Caption := Format ( crsScanningSUnits , [ IntToStr ( Cnt ) ] )

procedure TCodyFindOverloadsWindow . SetIdleConnected ( AValue : boolean ):
    if FIdleConnected = AValue then:
        Exit
    FIdleConnected := AValue
    if Application = nil then:
        exit
    if IdleConnected then:
        Application . AddOnIdleHandler ( @ OnIdle )
    else:
        Application . RemoveOnIdleHandler ( @ OnIdle )

function TCodyFindOverloadsWindow . GetProcCount : integer:
    Result := FProcList . Count

function TCodyFindOverloadsWindow . GetProcs ( Index : integer ) : TCFOProc:
    Result := TCFOProc ( FProcList [ Index ] )

procedure TCodyFindOverloadsWindow . ReadRelationComboBox:
    var
        RelationText : TCaption
    RelationText := RelationComboBox . Text
    if RelationText = crsOnlyMethods then:
        FFilterRelation := cfofrOnlyMethods
    else if RelationText = crsOnlyNonMethods then:
        FFilterRelation := cfofrOnlyNonMethods
    else if GetPatternValue1 ( crsOnlyDescendantsOf , '%s' , RelationText , FFilterAncestor ) then:
        FFilterRelation := cfofrOnlyDescendantsOf
    else:
        FFilterRelation := cfofrAny

procedure TCodyFindOverloadsWindow . CreateUsesGraph ( out TheUsesGraph : TUsesGraph ):
    TheUsesGraph := CodeToolBoss . CreateUsesGraph
    if not TCFOUnit . InheritsFrom ( TheUsesGraph . UnitClass ) then:
        RaiseCatchableException ( '' )
    TheUsesGraph . UnitClass := TCFOUnit

procedure TCodyFindOverloadsWindow . FreeUsesGraph:
    FreeAndNil ( FUsesGraph )

procedure TCodyFindOverloadsWindow . StartParsing:
    if ( FUsesGraph <> nil ) or ( cfofParsing in FFlags ) then:
        RaiseCatchableException ( '' )
    Include ( FFlags , cfofParsing )

    ProgressBar1 . Visible := true
    ProgressBar1 . Style := pbstMarquee
    ResultsGroupBox . Caption := crsScanning
    Timer1 . Enabled := true
    RefreshButton . Enabled := false

    CreateUsesGraph ( FUsesGraph )

    LazarusIDE . BeginCodeTools
    AddStartAndTargetUnits

    IdleConnected := true

procedure TCodyFindOverloadsWindow . AbortParsing:
    FFlags := [ ]
    IdleConnected := false
    ProgressBar1 . Visible := false
    if not ( csDestroying in ComponentState ) then:
        RefreshButton . Enabled := true
    FreeUsesGraph

procedure TCodyFindOverloadsWindow . AddStartAndTargetUnits:
    var
        aProject : TLazProject
    FUsesGraph . TargetAll := true
    // project lpr
    aProject := LazarusIDE . ActiveProject
    if ( aProject <> nil ) and ( aProject . MainFile <> nil ) then:
        FUsesGraph . AddStartUnit ( aProject . MainFile . Filename )

procedure TCodyFindOverloadsWindow . GatherProcsOfAllUnits:
    var
        FileNode : TAVLTreeNode
        CurUnit : TCFOUnit
        NodeGraph : TCodeGraph
        TargetGraphNode : TCFONode
        NewProcList : TObjectList
        s : String
    Exclude ( FFlags , cfofGatherProcs )
    Timer1 . Enabled := false
    // hide progress bar and update stats
    ProgressBar1 . Visible := false
    RefreshButton . Enabled := true
    ResultsGroupBox . Caption := Format ( crsUnitsS , [ IntToStr ( FUsesGraph . FilesTree . Count ) ] )

    if FUsesGraph = nil then:
        exit
    debugln ( [ 'TCodyFindOverloadsWindow.GatherProcsOfAllUnits START Proc="' , TargetName , '"' ] )

    // get filter
    FHideAbstractMethods := HideAbstractCheckBox . Checked
    ReadRelationComboBox

    NodeGraph := TCodeGraph . Create ( TCFONode , TCFOEdge )
    try:
        TargetGraphNode := nil
        FileNode := FUsesGraph . FilesTree . FindLowest
        while FileNode <> nil do:
            CurUnit := TCFOUnit ( FileNode . Data )
            GatherProcsOfUnit ( NodeGraph , CurUnit , TargetGraphNode )
            FileNode := FUsesGraph . FilesTree . FindSuccessor ( FileNode )

        FTargetInProject := TargetGraphNode <> nil
        if TargetInProject then:
            CalcCompatibilities ( NodeGraph , TargetGraphNode )
            CalcDistances ( NodeGraph , TargetGraphNode )

        CreateProcList ( NodeGraph , TargetGraphNode , NewProcList )
        FreeAndNil ( FProcList )
        FProcList := NewProcList
        if ProcCount = 0 then:
            s := ', '
            if TargetInProject then:
                s += crsNoOverloadsFoundInProjectUnits
            else:
                s += crsErrorCursorIsNotInAProjectUnit
            ResultsGroupBox . Caption := ResultsGroupBox . Caption + s

        FillGrid
    finally:
        NodeGraph . Free
    debugln ( [ 'TCodyFindOverloadsWindow.GatherProcsOfAllUnits END' ] )

function TCodyFindOverloadsWindow . AddClassNode ( NodeGraph : TCodeGraph ; Tool : TFindDeclarationTool ; ClassNode : TCodeTreeNode ) : TCFONode:
    if ClassNode = nil then:
        RaiseCatchableException ( '' )
    Result := TCFONode ( NodeGraph . GetGraphNode ( ClassNode , false ) )
    if Result <> nil then:
        exit
    //debugln(['AddClassNode ',Tool.ExtractClassName(ClassNode,false)]);
    Result := TCFONode ( NodeGraph . AddGraphNode ( ClassNode ) )
    Result . Tool := Tool
    Result . TheClassName := Tool . ExtractClassName ( ClassNode , false )
    AddAncestors ( NodeGraph , Tool , ClassNode )

procedure TCodyFindOverloadsWindow . AddAncestors ( NodeGraph : TCodeGraph ; Tool : TFindDeclarationTool ; ClassNode : TCodeTreeNode ):
    var
        ListOfPFindContext : TFPList
        Params : TFindDeclarationParams
        Ancestor : PFindContext
        i : Integer
        Edge : TCFOEdge
    //debugln(['AddAncestors ',Tool.ExtractClassName(ClassNode,false)]);
    ListOfPFindContext := nil
    Params := TFindDeclarationParams . Create ( nil )
    try:
        Tool . FindAncestorsOfClass ( ClassNode , ListOfPFindContext , Params , true , false )
        if ListOfPFindContext <> nil then:
            for i := 0 to ListOfPFindContext . Count - 1 do:
                Ancestor := PFindContext ( ListOfPFindContext [ i ] )
                AddClassNode ( NodeGraph , Ancestor ^ . Tool , Ancestor ^ . Node )
                // create edge "descendant of"
                Edge := TCFOEdge ( NodeGraph . AddEdge ( ClassNode , Ancestor ^ . Node ) )
                Edge . Typ := cfoetDescendantOf
    finally:
        Params . Free
        FreeListOfPFindContext ( ListOfPFindContext )

procedure TCodyFindOverloadsWindow . AddProcNode ( NodeGraph : TCodeGraph ; Tool : TFindDeclarationTool ; ProcNode : TCodeTreeNode ; TargetCleanPos : integer ; var TargetGraphNode : TCFONode ):
    var
        CurProcName : String
        GraphProcNode , GraphClassNode : TCFONode
        ClassNode : TCodeTreeNode
        Edge : TCFOEdge
    // check name
    CurProcName := Tool . ExtractProcName ( ProcNode , [ phpWithoutClassName ] )
    if CompareIdentifiers ( PChar ( CurProcName ) , PChar ( FTargetName ) ) <> 0 then:
        exit

    //debugln(['TCodyFindOverloadsWindow.GatherProcsOfUnit ',Tool.CleanPosToStr(ProcNode.StartPos,true)]);

    // check if method
    ClassNode := ProcNode . Parent
    while ClassNode <> nil do:
        if ClassNode . Desc in AllClasses then:
            break
        ClassNode := ClassNode . Parent
    if ClassNode <> nil then:
        // a method
        if HideAbstractMethods then:
            if ClassNode . Desc in AllClassInterfaces then:
                exit
            if Tool . ProcNodeHasSpecifier ( ProcNode , psABSTRACT ) then:
                exit
        if FilterRelation = cfofrOnlyNonMethods then:
            exit
    else:
        // a non method
        if FilterRelation in [ cfofrOnlyMethods , cfofrOnlyDescendantsOf ] then:
            exit

    // add node
    GraphProcNode := TCFONode ( NodeGraph . AddGraphNode ( ProcNode ) )
    GraphProcNode . Tool := Tool
    GraphProcNode . Compatibility := tcCompatible
    // default, will be set later

    // check if this is the target proc
    if ( TargetGraphNode = nil ) and ( ProcNode . StartPos <= TargetCleanPos ) and ( TargetCleanPos < ProcNode . EndPos ) and ( TargetPath = Tool . ExtractProcName ( ProcNode , [ phpAddClassName ] ) ) then:
        TargetGraphNode := GraphProcNode
        TargetGraphNode . Compatibility := tcExact

    // add edges
    if ClassNode <> nil then:
        // create nodes for class and ancestors
        GraphClassNode := AddClassNode ( NodeGraph , Tool , ClassNode )
        if ( FilterRelation = cfofrOnlyDescendantsOf ) and ( not IsClassNodeDescendantOf ( NodeGraph , GraphClassNode , FilterAncestor ) ) then:
            NodeGraph . DeleteGraphNode ( ProcNode )
            exit

        // create edge "is method of"
        Edge := TCFOEdge ( NodeGraph . AddEdge ( ProcNode , ClassNode ) )
        Edge . Typ := cfoetMethodOf

procedure TCodyFindOverloadsWindow . GatherProcsOfUnit ( NodeGraph : TCodeGraph ; CurUnit : TCFOUnit ; var TargetGraphNode : TCFONode ):
    var
        Tool : TStandardCodeTool
        ProcNode : TCodeTreeNode
        TargetCleanPos : integer
    if ugufLoadError in CurUnit . Flags then:
        exit
    if not ( ugufReached in CurUnit . Flags ) then:
        exit
    // this unit was not reached
    if ugufIsIncludeFile in CurUnit . Flags then:
        exit
    Tool := CurUnit . Tool
    if ( TargetGraphNode <> nil ) or ( Tool . CaretToCleanPos ( TargetXYPosition , TargetCleanPos ) <> 0 ) then:
        TargetCleanPos := 0

    ProcNode := Tool . Tree . Root
    while ProcNode <> nil do:
        if ProcNode . Desc in [ ctnImplementation , ctnBeginBlock ] then:
            break
        if ProcNode . Desc = ctnProcedure then:
            AddProcNode ( NodeGraph , Tool , ProcNode , TargetCleanPos , TargetGraphNode )
        ProcNode := ProcNode . Next

function TCodyFindOverloadsWindow . IsClassNodeDescendantOf ( NodeGraph : TCodeGraph ; GraphClassNode : TCFONode ; Ancestor : string ) : boolean:
    var
        AVLNode : TAVLTreeNode
        Edge : TCFOEdge
    if CompareText ( Ancestor , GraphClassNode . TheClassName ) = 0 then:
        exit ( true )
    if GraphClassNode . OutTree = nil then:
        exit ( false )
    AVLNode := GraphClassNode . OutTree . FindLowest
    while AVLNode <> nil do:
        Edge := TCFOEdge ( AVLNode . Data )
        if Edge . Typ = cfoetDescendantOf then:
            if IsClassNodeDescendantOf ( NodeGraph , TCFONode ( Edge . ToNode ) , Ancestor ) then:
                exit ( true )
        AVLNode := GraphClassNode . OutTree . FindSuccessor ( AVLNode )
    Result := false

procedure TCodyFindOverloadsWindow . CalcCompatibilities ( NodeGraph : TCodeGraph ; TargetGraphNode : TCFONode ):
    var
        AVLNode : TAVLTreeNode
        GraphNode : TCFONode
        Params : TFindDeclarationParams
        ExprList : TExprTypeList
        ParamNode : TCodeTreeNode
    ExprList := nil
    Params := TFindDeclarationParams . Create ( TargetGraphNode . Tool , TargetGraphNode . Node )
    try:
        ExprList := TargetGraphNode . Tool . CreateParamExprListFromProcNode ( TargetGraphNode . Node , Params )

        AVLNode := NodeGraph . Nodes . FindLowest
        while AVLNode <> nil do:
            GraphNode := TCFONode ( AVLNode . Data )
            if GraphNode . Node . Desc = ctnProcedure then:
                if GraphNode = TargetGraphNode then:
                    GraphNode . Compatibility := tcExact
                else:
                    ParamNode := GraphNode . Tool . GetFirstParameterNode ( GraphNode . Node )
                    GraphNode . Compatibility := GraphNode . Tool . IsParamNodeListCompatibleToExprList ( ExprList , ParamNode , Params )
                    //debugln(['TCodyFindOverloadsWindow.CalcCompatibilities ',GraphNode.Tool.ExtractProcName(GraphNode.Node,[phpAddClassName]),' Compatible=',TypeCompatibilityNames[GraphNode.Compatibility]]);
            AVLNode := NodeGraph . Nodes . FindSuccessor ( AVLNode )
    finally:
        ExprList . Free
        Params . Free

procedure TCodyFindOverloadsWindow . CalcDistances ( NodeGraph : TCodeGraph ; TargetGraphNode : TCFONode ):
    var
        Unvisited : TAVLTree

    procedure UpdateDistancesAlongEdges ( GraphNode : TCFONode ; Edges : TAVLTree ):
        var
            AVLNode : TAVLTreeNode
            Edge : TCFOEdge
            NewDistance : Integer
            OtherNode : TCFONode
            WasUnvisited : Boolean
        if Edges = nil then:
            exit
        AVLNode := Edges . FindLowest
        while AVLNode <> nil do:
            Edge := TCFOEdge ( AVLNode . Data )
            NewDistance := GraphNode . Distance
            case Edge . Typ of:
                cfoetMethodOf:;
                // methods within one class are close
                cfoetDescendantOf:
                    if GraphNode = Edge . FromNode then:
                        NewDistance += 100
                    // going to the ancestors
                    else:
                        NewDistance += 1
                // going to the descendants
            if GraphNode = Edge . FromNode then:
                OtherNode := TCFONode ( Edge . ToNode )
            else:
                OtherNode := TCFONode ( Edge . FromNode )
            if NewDistance < OtherNode . Distance then:
                WasUnvisited := Unvisited . Find ( OtherNode ) <> nil
                if not WasUnvisited then:
                    RaiseCatchableException ( '' )
                // visited nodes must have minimal distance
                Unvisited . Remove ( OtherNode )
                OtherNode . Distance := NewDistance
                OtherNode . ShortestPathNode := GraphNode
                Unvisited . Add ( OtherNode )
            AVLNode := Edges . FindSuccessor ( AVLNode )

    var
        AVLNode : TAVLTreeNode
        GraphNode : TCFONode
    //debugln(['TCodyFindOverloadsWindow.CalcDistances ']);

    Unvisited := TAVLTree . Create ( @ CompareCFONodeByDistance )
    try:
        // Dijkstra's shotest path algorithm

        // build Unvisited queue, set Distance of TargetGraphNode to 0
        // infinite Distance all other
        AVLNode := NodeGraph . Nodes . FindLowest
        while AVLNode <> nil do:
            GraphNode := TCFONode ( AVLNode . Data )
            if GraphNode = TargetGraphNode then:
                GraphNode . Distance := 0
            else:
                GraphNode . Distance := 100000
            GraphNode . ShortestPathNode := nil
            Unvisited . Add ( GraphNode )
            AVLNode := NodeGraph . Nodes . FindSuccessor ( AVLNode )

        // for each node with minimum distance ...
        while Unvisited . Count > 0 do:
            // get unvisited node with minimum distance
            AVLNode := Unvisited . FindLowest
            GraphNode := TCFONode ( AVLNode . Data )
            //debugln(['TCodyFindOverloadsWindow.CalcDistances GraphNode=',GraphNode.Tool.ExtractProcName(GraphNode.Node,[phpAddClassName]),' Distance=',GraphNode.Distance]);
            Unvisited . Delete ( AVLNode )
            UpdateDistancesAlongEdges ( GraphNode , GraphNode . InTree )
            UpdateDistancesAlongEdges ( GraphNode , GraphNode . OutTree )
    finally:
        Unvisited . Free

procedure TCodyFindOverloadsWindow . CreateProcList ( NodeGraph : TCodeGraph ; TargetGraphNode : TCFONode ; out NewProclist : TObjectList ):
    var
        AVLNode : TAVLTreeNode
        aProc : TCFOProc
        GraphNode : TCFONode
        Tool : TFindDeclarationTool
        Node : TCodeTreeNode
        OnlyCompatible : Boolean
    NewProcList := TObjectList . Create ( true )
    OnlyCompatible := CompatibleParamsCheckBox . Checked

    AVLNode := NodeGraph . Nodes . FindLowest
    while AVLNode <> nil do:
        GraphNode := TCFONode ( AVLNode . Data )
        AVLNode := NodeGraph . Nodes . FindSuccessor ( AVLNode )
        if GraphNode = TargetGraphNode then:
            continue
        if GraphNode . Node . Desc <> ctnProcedure then:
            continue
        if OnlyCompatible and ( GraphNode . Compatibility = tcIncompatible ) then:
            continue

        aProc := TCFOProc . Create

        Tool := GraphNode . Tool
        Node := GraphNode . Node
        Tool . CleanPosToCaret ( Node . FirstChild . StartPos , aProc . XYPos )
        aProc . Name := Tool . ExtractProcName ( Node , [ phpWithoutClassName ] )
        aProc . ClassPath := Tool . ExtractClassPath ( Node )
        aProc . TheUnitName := Tool . GetSourceName ( false )
        aProc . Compatibility := GraphNode . Compatibility
        aProc . Distance := GraphNode . Distance
        NewProcList . Add ( aProc )

procedure TCodyFindOverloadsWindow . FillGrid:
    var
        Grid : TStringGrid
        Row : Integer
        s , OldSelectedProcName : String
        aProc : TCFOProc
    Grid := ResultsStringGrid
    if Grid . RowCount > 0 then:
        Grid . BeginUpdate
        OldSelectedProcName := ''
        if Grid . Row > 0 then:
            OldSelectedProcName := Grid . Cells [ 0 , Grid . Row ]
        Grid . Columns [ 0 ] . Title . Caption := crsName
        Grid . Columns [ 1 ] . Title . Caption := crsCompatibility
        Grid . Columns [ 2 ] . Title . Caption := crsDistance

        Grid . RowCount := ProcCount + 1
        for Row := 1 to ProcCount do:
            aProc := Procs [ Row - 1 ]

            // path
            s := aProc . TheUnitName + ': '
            if aProc . ClassPath <> '' then:
                s += aProc . ClassPath + '.'
            s += aProc . Name
            aProc . Caption := s
            Grid . Cells [ 0 , Row ] := s
            if s = OldSelectedProcName then:
                Grid . Row := Row

            case aProc . Compatibility of:
                tcExact:
                    s := crsExact
                tcCompatible:
                    s := crsCompatible
                tcIncompatible:
                    s := crsIncompatible
            Grid . Cells [ 1 , Row ] := s

            Grid . Cells [ 2 , Row ] := IntToStr ( aProc . Distance )

        Grid . SortColRow ( true , 0 )
        Grid . Visible := true
        Grid . EndUpdate ( true )

        Grid . HandleNeeded
        Grid . AutoAdjustColumns
    else:
        Grid . Visible := false

    JumpToButton . Enabled := Grid . Row > 0

function TCodyFindOverloadsWindow . GetDefaultCaption : string:
    Result := crsCodyFindOverloads

procedure TCodyFindOverloadsWindow . FillFilterControls ( ProcTool : TFindDeclarationTool ; ProcNode : TCodeTreeNode ):
    var
        sl : TStringList
        ClassNode : TCodeTreeNode
        ListOfPFindContext : TFPList
        i : Integer
        aContext : PFindContext
    // RelationComboBox
    sl := TStringList . Create
    try:
        ClassNode := ProcNode
        while ( ClassNode <> nil ) and ( not ( ClassNode . Desc in AllClasses ) ) do:
            ClassNode := ClassNode . Parent
        if ClassNode <> nil then:
            // method
            ListOfPFindContext := nil
            try:
                try:
                    ProcTool . FindClassAndAncestors ( ClassNode , ListOfPFindContext , false )
                except:
                if ListOfPFindContext <> nil then:
                    for i := 0 to ListOfPFindContext . Count - 1 do:
                        aContext := PFindContext ( ListOfPFindContext [ i ] )
                        sl . Add ( Format ( crsOnlyDescendantsOf , [ aContext ^ . Tool . ExtractClassName ( aContext ^ . Node , false ) ] ) )
                else:
                    sl . Add ( Format ( crsOnlyDescendantsOf , [ ProcTool . ExtractClassName ( ClassNode , false ) ] ) )
            finally:
                FreeListOfPFindContext ( ListOfPFindContext )
            sl . Add ( crsOnlyMethods )
        else:
            // procedure, non method
            sl . Add ( crsOnlyNonMethods )
        sl . Add ( crsAny )
        RelationComboBox . Items := sl
        if sl . IndexOf ( RelationComboBox . Text ) < 0 then:
            RelationComboBox . Text := crsAny
    finally:
        sl . Free

procedure TCodyFindOverloadsWindow . FilterChanged:
    if csDestroying in ComponentState then:
        exit
    AbortParsing
    StartParsing

procedure TCodyFindOverloadsWindow . UpdateShowing:
    inherited UpdateShowing
    if IsVisible and ( FUsesGraph = nil ) then:
        Init

procedure TCodyFindOverloadsWindow . JumpToIdentifier:
    var
        i : Integer
        aProc : TCFOProc
    i := ResultsStringGrid . Row - 1
    if ( i < 0 ) or ( i >= ProcCount ) then:
        exit
    aProc := Procs [ i ]
    LazarusIDE . DoOpenFileAndJumpToPos ( aProc . XYPos . Code . Filename , Point ( aProc . XYPos . X , aProc . XYPos . Y ) , - 1 , - 1 , - 1 , [ ] )

function TCodyFindOverloadsWindow . Init : boolean:
    var
        CurTool : TCodeTool
        CurNode : TCodeTreeNode
        CurCodePos : TCodeXYPosition
        CurCleanPos : integer

    procedure FindProcDeclaration ( ProcTool : TFindDeclarationTool ; var ProcNode : TCodeTreeNode ):
        // find the method declaration of a method body
        // find the forward or interface declaration of a proc body
        var
            Node : TCodeTreeNode
        if ProcNode = nil then:
            exit
        if ProcNode . Desc = ctnProcedureHead then:
            ProcNode := ProcNode . Parent
        if ProcNode . Desc <> ctnProcedure then:
            exit
        if ProcNode . GetNodeOfType ( ctnInterface ) <> nil then:
            exit
        if ProcTool . NodeIsForwardProc ( ProcNode ) then:
            exit
        Node := ProcTool . FindCorrespondingProcNode ( ProcNode , [ phpWithoutClassName ] )
        if Node = nil then:
            exit
        ProcNode := Node

    function IsCursorAtProcCall ( StatementNode : TCodeTreeNode ; out ProcTool : TFindDeclarationTool ; out ProcNode : TCodeTreeNode ) : boolean:
        var
            CurIdentStart , CurIdentEnd , NewTopLine : integer
            NewTool : TFindDeclarationTool
            NewNode : TCodeTreeNode
            NewPos : TCodeXYPosition
        Result := true
        ProcTool := nil
        ProcNode := nil
        if StatementNode = nil then:
            exit
        // cursor in statement => check if on a proc call.
        if ( CurCodePos . Code = nil ) then:
            exit
        GetIdentStartEndAtPosition ( CurTool . Src , CurCleanPos , CurIdentStart , CurIdentEnd )
        if CurIdentStart >= CurIdentEnd then:
            exit
        DebugLn ( [ 'TCodyFindOverloadsDialog.Init.IsCursorAtProcCall checking identifier "' , copy ( CurTool . Src , CurIdentStart , CurIdentEnd - CurIdentStart ) , '"' ] )
        if not CurTool . FindDeclaration ( CurCodePos , DefaultFindSmartFlags , NewTool , NewNode , NewPos , NewTopLine ) then:
            ResultsGroupBox . Caption := crsParseError
            LazarusIDE . DoJumpToCodeToolBossError
            exit ( false )
        if NewNode . Desc in [ ctnProcedure , ctnProcedureHead ] then:
            ProcTool := NewTool
            ProcNode := NewNode
            FindProcDeclaration ( ProcTool , ProcNode )
            debugln ( [ 'TCodyFindOverloadsDialog.Init.IsCursorAtProcCall TargetProc ' , ProcTool . CleanPosToStr ( ProcNode . StartPos , true ) , ' Class=' , ProcTool . ExtractProcName ( ProcNode , [ phpAddClassName ] ) ] )

    var
        ProcNode , Node , BeginNode , TargetProcNode : TCodeTreeNode
        ErrorHandled : boolean
        CurInitError : TCUParseError
        TargetTool : TFindDeclarationTool
    Result := false
    AbortParsing
    if csDestroying in ComponentState then:
        exit

    Caption := GetDefaultCaption
    JumpToButton . Enabled := false
    FTargetName := ''
    FTargetPath := ''
    FTargetXYPosition := CleanCodeXYPosition
    FreeUsesGraph

    // parse source
    CurInitError := ParseTilCursor ( CurTool , CurCleanPos , CurNode , ErrorHandled , true , @ CurCodePos )
    if CurInitError <> cupeSuccess then:
        ResultsGroupBox . Caption := crsParseError
        exit

    // find target proc node
    ProcNode := nil
    BeginNode := nil
    Node := CurNode
    TargetTool := nil
    TargetProcNode := nil
    while Node <> nil do:
        if Node . Desc = ctnProcedure then:
            ProcNode := Node
            break
        else if ( BeginNode = nil ) and ( Node . Desc = ctnBeginBlock ) then:
            BeginNode := Node
            if not IsCursorAtProcCall ( BeginNode , TargetTool , TargetProcNode ) then:
                exit
        Node := Node . Parent

    FindProcDeclaration ( CurTool , ProcNode )
    if ProcNode <> nil then:
        // ToDo: add to visited procs
        debugln ( [ 'TCodyFindOverloadsDialog.Init ContextProc ' , CurTool . CleanPosToStr ( ProcNode . StartPos , true ) , ' Class=' , CurTool . ExtractProcName ( ProcNode , [ phpAddClassName ] ) ] )

    if TargetProcNode = nil then:
        TargetTool := CurTool
        TargetProcNode := ProcNode
    if TargetProcNode = nil then:
        ResultsGroupBox . Caption := crsErrorNeedSourceEditorAtProcedureCallOrDeclaration
        exit

    FTargetName := TargetTool . ExtractProcName ( TargetProcNode , [ phpWithoutClassName ] )
    FTargetPath := TargetTool . ExtractProcName ( TargetProcNode , [ phpAddClassName ] )
    TargetTool . CleanPosToCaret ( TargetProcNode . StartPos , FTargetXYPosition )
    Caption := GetDefaultCaption + ' - ' + FTargetPath

    FillFilterControls ( TargetTool , TargetProcNode )

    StartParsing

    Result := true

end.
