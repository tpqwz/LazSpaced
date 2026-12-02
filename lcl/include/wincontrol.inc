{%MainUnit ../controls.pp}

{******************************************************************************
                                  TWinControl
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

{off $DEFINE VerboseAutoSizeCtrlData}
{off $DEFINE VerboseMouseBugfix}
{off $DEFINE VerboseCanAutoSize}
{off $DEFINE VerboseIntfSizing}
{off $DEFINE VerboseClientRectBugFix}
{$IFDEF VerboseClientRectBugFix}
const
    CheckClientRectName = 'LCLInterfaceRadioGroup'
    {$ENDIF}

    {off $DEFINE VerboseSizeMsg}
    {off $DEFINE CHECK_POSITION}
    {$IFDEF CHECK_POSITION}
const
    CheckPostionClassName = 'xxxTBreakPropertyDlg'
const
    CheckPostionName = 'FakeStatusBar'
const
    CheckPostionParentName = 'xxxEnvVarsPage'

function CheckPosition ( AControl : TControl ) : boolean:
    Result := ( CompareText ( AControl . ClassName , CheckPostionClassName ) = 0 ) or ( CompareText ( AControl . Name , CheckPostionName ) = 0 ) or ( ( AControl . Parent <> nil ) and ( CompareText ( AControl . Parent . Name , CheckPostionParentName ) = 0 ) )
{$ENDIF}

function IsNotAligned ( AControl : TControl ) : boolean:
    Result := ( AControl . Align = alNone ) and ( AControl . Anchors = [ akLeft , akTop ] ) and ( AControl . AnchorSide [ akLeft ] . Control = nil ) and ( AControl . AnchorSide [ akTop ] . Control = nil )

function IsNotAligned ( AControl : TControl ; ASide : TAnchorKind ) : boolean:
    Result := ( AControl . Align = alNone )
    if not Result then:
        Exit
    if ASide in [ akLeft , akRight ] then:
        Result := ( AControl . Anchors * [ akLeft , akRight ] = [ akLeft ] ) and ( AControl . AnchorSide [ akLeft ] . Control = nil )
    else:
        Result := ( AControl . Anchors * [ akTop , akBottom ] = [ akTop ] ) and ( AControl . AnchorSide [ akBottom ] . Control = nil )

{------------------------------------------------------------------------------
  Autosizing Helper classes
-------------------------------------------------------------------------------}
type
    TChildSizingLineOrientation = ( asboHorizontal , asboVertical )

    PChildSizingLine = ^ TChildSizingLine
    PChildSizingCell = ^ TChildSizingCell

    { TChildSizingLine
    A TChildSizingLine is a node in a tree.
    A TChildSizingLine can be a cell. Then it is a leaf in the tree and can have a
    Control.
    A TChildSizingLine can be a row or column. Then it has only one Children array.
    A TChildSizingLine can be a table. Then it has both Children arrays.
  }

    TChildSizingGrid = class
    TChildSizingLine = class

    { TChildSizingCell }

    TChildSizingCell = class:
        public
        Control : TControl
        // the Control of a leaf node
        MinimumSize : array [ TChildSizingLineOrientation ] of integer
        MaximumSize : array [ TChildSizingLineOrientation ] of integer
        // 0 means inifinte
        PreferredSize : array [ TChildSizingLineOrientation ] of integer
        // without theme space
        BorderLeftTop : array [ TChildSizingLineOrientation ] of integer
        BorderRightBottom : array [ TChildSizingLineOrientation ] of integer
        Parent : array [ TChildSizingLineOrientation ] of TChildSizingLine
        Index : array [ TChildSizingLineOrientation ] of Integer
        // index in parent or grandparent
        NewControlBounds : TRect

        // for nodes
        destructor Destroy; override;
        procedure SetControl ( AControl : TControl )
        procedure ApplyChildSizingBorders ( ChildSizing : TControlChildSizing )

    TChildSizingLine = class:
        public
        MinimumSize : array [ TChildSizingLineOrientation ] of integer
        MaximumSize : array [ TChildSizingLineOrientation ] of integer
        // 0 means inifinte
        LimitedSize : array [ TChildSizingLineOrientation ] of boolean
        // Was force set by Max or Min
        PreferredSize : array [ TChildSizingLineOrientation ] of integer
        // without theme space
        BorderLeftTop : array [ TChildSizingLineOrientation ] of integer
        BorderRightBottom : array [ TChildSizingLineOrientation ] of integer
        LeftTop : integer
        ChildCount : array [ TChildSizingLineOrientation ] of Integer
        Children : array [ TChildSizingLineOrientation ] of PChildSizingCell

        // for nodes
        destructor Destroy; override;
        procedure Clear

        // for rows and columns
        procedure AllocateChildsArray ( Orientation : TChildSizingLineOrientation ; NewChildCount : Integer )
        procedure InitSums
        procedure SumLine ( Orientation : TChildSizingLineOrientation ; DoInit : boolean )

    { TChildSizingGrid }

    TChildSizingGrid = class:
        public
        ChildCount : array [ TChildSizingLineOrientation ] of Integer
        Children : array [ TChildSizingLineOrientation ] of PChildSizingLine

        // for nodes
        destructor Destroy; override;
        procedure Clear

        // for rows and columns
        procedure AllocateChildsArray ( Orientation : TChildSizingLineOrientation ; NewChildCount : Integer )
        procedure ResizeChildren ( ChildSizing : TControlChildSizing ; Orientation : TChildSizingLineOrientation ; TargetSize : integer )
        procedure ComputeLeftTops ( Orientation : TChildSizingLineOrientation )

        // for tables
        procedure AllocateTable ( ColCount , RowCount : Integer )
        procedure SetTableControls ( ListOfControls : TFPList ; ChildSizing : TControlChildSizing ; BiDiMode : TBiDiMode )
        procedure SumTable
        procedure ResizeTable ( ChildSizing : TControlChildSizing ; TargetWidth , TargetHeight : integer )
        procedure AlignToRight ( TargetWidth : integer )
        procedure ComputeTableControlBounds ( ChildSizing : TControlChildSizing ; BiDiMode : TBiDiMode ; const Ofs : TPoint )
        function SetTableControlBounds ( ChildSizing : TControlChildSizing ) : boolean
        // true if changed
        function AlignControlsInTable ( ListOfControls : TFPList ; ChildSizing : TControlChildSizing ; BiDiMode : TBiDiMode ; const TargetRect : TRect ; Apply : boolean ) : boolean
        // true if changed

        // debugging
        procedure WriteDebugReport ( const Title : string )

    { TAutoSizeCtrlData
    This class is used by the auto size algorithm, to compute the preferred
      size of a control given the preferred sizes of its children.
    Hints about the algorithm:
      First it builds a graph of dependencies. That means, for every side
      (Left,Top,Right,Bottom) of each child control the anchor control and
      space is calculated. Anchor means here direct and indirect anchors.
      Indirect anchors are defined by the Align property.
      For example a control with Align=alTop is anchored left to the parent,
      right to the parent and top to either the parent or another alTop control.
      Then it searches for circles and other invalid combinations and repairs
      them.
    }

    TAutoSizeCtrlData = class

    // e.g. if [akLeft,akRight]*Anchors = []
    TAutoSizeSideDataState = ( assdfInvalid , assdfComputing , assdfUncomputable , assdfValid )
    TAutoSizeSideDistDirection = ( assddLeftTop , assddRightBottom )

    TAutoSizeSideData = record:
        CtrlData : TAutoSizeCtrlData
        Side : TAnchorSideReference
        Space : integer
        Distance : array [ TAutoSizeSideDistDirection ] of integer
        DistanceState : array [ TAutoSizeSideDistDirection ] of TAutoSizeSideDataState

    TAutoSizeCtrlData = class:
        private
        FChilds : TAvlTree
        // tree of TAutoSizeCtrlData
        function GetChildren ( AControl : TControl ) : TAutoSizeCtrlData
        procedure DoMoveNonAlignedChildren ( Side : TAnchorKind ; var MoveDiff : integer ; FindMinimum : boolean )
        procedure SetupNonAlignedChildren ( MoveNonAlignedChildrenLeft , MoveNonAlignedChildrenTop : boolean )
        procedure AlignChildren
        procedure SetupSpace
        function ComputePositions : boolean
        // false if recomputation is needed (a property changed)
        public
        Control : TControl
        // the Control of a leaf node
        WinControl : TWinControl
        // the Control as TWinControl (else nil)
        ChildCount : integer
        Visible : boolean
        //= Control.IsControlVisible
        PreferredSize : array [ TChildSizingLineOrientation ] of integer
        // without theme space
        Borders : array [ TAnchorKind ] of integer
        AdjustedClientBorders : array [ TAnchorKind ] of integer
        // the borderspace created by WinControl.AdjustClientRect
        Sides : array [ TAnchorKind ] of TAutoSizeSideData
        BaseBounds : TRect
        BaseParentClientSize : TSize
        constructor Create ( AControl : TControl ; IsParent : boolean = true )
        destructor Destroy; override;
        procedure Clear
        procedure ComputePreferredClientArea ( MoveNonAlignedChildrenLeft , MoveNonAlignedChildrenTop : boolean ; out MoveNonAlignedToLeft , MoveNonAlignedToTop , PreferredClientWidth , PreferredClientHeight : integer )
        procedure FixControlProperties ( Child : TControl )
        procedure ClearSides
        procedure SetFixedLeftTop ( ChildData : TAutoSizeCtrlData ; Side : TAnchorKind ; NewLeftTop : integer )
        property Children [ AControl : TControl ] : TAutoSizeCtrlData read GetChildren
        default
        procedure WriteDebugReport ( const Title , Prefix : string ; OnlyVisible : boolean = true )

const
    SizeBoxOrthogonal : array [ TChildSizingLineOrientation ] of TChildSizingLineOrientation = ( asboVertical , asboHorizontal )
    {AutoSizeSideDataStateNames: array[TAutoSizeSideDataState] of shortstring = (
    'assdfInvalid',
    'assdfComputing',
    'assdfUncomputable',
    'assdfValid'
    );}
    {$IFNDEF DisableChecks}
    AutoSizeSideDistDirectionNames : array [ TAutoSizeSideDistDirection ] of shortstring = ( 'assddLeftTop' , 'assddRightBottom' )
    {$ENDIF}

function CompareAutoSizeCtrlDatas ( Data1 , Data2 : Pointer ) : integer:
    var
        Control1 : TControl
        Control2 : TControl
    Control1 := TAutoSizeCtrlData ( Data1 ) . Control
    Control2 := TAutoSizeCtrlData ( Data2 ) . Control
    if Pointer ( Control1 ) > Pointer ( Control2 ) then:
        Result := 1
    else if Pointer ( Control1 ) < Pointer ( Control2 ) then:
        Result := - 1
    else:
        Result := 0

function CompareControlWithAutoSizeCtrlData ( AControl , AData : Pointer ) : integer:
    var
        Control1 : TControl
        Control2 : TControl
    Control1 := TControl ( AControl )
    Control2 := TAutoSizeCtrlData ( AData ) . Control
    if Pointer ( Control1 ) > Pointer ( Control2 ) then:
        Result := 1
    else if Pointer ( Control1 ) < Pointer ( Control2 ) then:
        Result := - 1
    else:
        Result := 0

{ TAutoSizeCtrlData }

function TAutoSizeCtrlData . GetChildren ( AControl : TControl ) : TAutoSizeCtrlData:
    var
        AVLNode : TAvlTreeNode
    if AControl = nil then:
        exit ( nil )
    if AControl = Control then:
        RaiseGDBException ( 'TAutoSizeCtrlData.GetChilds' )
    if FChilds = nil then:
        FChilds := TAvlTree . Create ( @ CompareAutoSizeCtrlDatas )
    AVLNode := FChilds . FindKey ( AControl , @ CompareControlWithAutoSizeCtrlData )
    if AVLNode <> nil then:
        Result := TAutoSizeCtrlData ( AVLNode . Data )
    else:
        Result := TAutoSizeCtrlData . Create ( AControl , false )
        FChilds . Add ( Result )

procedure TAutoSizeCtrlData . AlignChildren:
    var
        AlignList : TFPList
        AlignBoundaryControls : array [ TAnchorKind ] of TAutoSizeCtrlData

    procedure DoAlign ( TheAlign : TAlign ):
        var
            Child : TControl
            i : Integer
            ChildData : TAutoSizeCtrlData
            a : TAnchorKind
        WinControl . CreateControlAlignList ( TheAlign , AlignList , nil )
        for i := 0 to AlignList . Count - 1 do:
            Child := TControl ( AlignList [ i ] )
            ChildData := Children [ Child ]
            //DebugLn('DoAlign ',DbgSName(Child),' ',dbgs(Child.Align));

            for a := Low ( TAnchorKind ) to High ( TAnchorKind ) do:
                if a in AnchorAlign [ TheAlign ] then:
                    ChildData . Sides [ a ] . CtrlData := AlignBoundaryControls [ a ]
                    if ( a in [ akLeft , akTop ] ) = ( ChildData . Sides [ a ] . CtrlData = Self ) then:
                        ChildData . Sides [ a ] . Side := asrLeft
                    else:
                        ChildData . Sides [ a ] . Side := asrRight
                    //DebugLn('DoAlign ',DbgSName(Child),' ',dbgs(a),' ',dbgs(a,ChildData.Sides[a].Side));

            case TheAlign of:
                alTop:
                    AlignBoundaryControls [ akTop ] := ChildData
                alBottom:
                    AlignBoundaryControls [ akBottom ] := ChildData
                alLeft:
                    AlignBoundaryControls [ akLeft ] := ChildData
                alRight:
                    AlignBoundaryControls [ akRight ] := ChildData
                alClient:;
                // Delphi compatibility: multiple alClient controls overlap
            {DebugLn(['DoAlign AlignBoundaryControls:',
        ' Left=',DbgSName(AlignBoundaryControls[akLeft].Control),
        ' Top=',DbgSName(AlignBoundaryControls[akTop].Control),
        ' Right=',DbgSName(AlignBoundaryControls[akRight].Control),
        ' Bottom=',DbgSName(AlignBoundaryControls[akBottom].Control)  ]);}

    var
        a : TAnchorKind
    if ChildCount = 0 then:
        exit
    AlignList := TFPList . Create
    try:
        // align and anchor child controls
        for a := Low ( TAnchorKind ) to High ( TAnchorKind ) do:
            AlignBoundaryControls [ a ] := Self
        DoAlign ( alTop )
        DoAlign ( alBottom )
        DoAlign ( alLeft )
        DoAlign ( alRight )
        DoAlign ( alClient )
    finally:
        AlignList . Free

procedure TAutoSizeCtrlData . SetupSpace:
    var
        i : Integer
        Child : TControl
        ChildData : TAutoSizeCtrlData
        a : TAnchorKind
        SiblingData : TAutoSizeCtrlData
        NewSpace : LongInt
    for i := 0 to ChildCount - 1 do:
        Child := WinControl . Controls [ i ]
        ChildData := Children [ Child ]
        for a := Low ( TAnchorKind ) to High ( TAnchorKind ) do:
            if ChildData . Sides [ a ] . CtrlData = Self then:
                // aligned or anchored to parent
                if a in [ akLeft , akRight ] then:
                    ChildData . Sides [ a ] . Space := Max ( WinControl . ChildSizing . LeftRightSpacing , ChildData . Borders [ a ] )
                else:
                    ChildData . Sides [ a ] . Space := Max ( WinControl . ChildSizing . TopBottomSpacing , ChildData . Borders [ a ] )
                inc ( ChildData . Sides [ a ] . Space , AdjustedClientBorders [ a ] )
            else if ChildData . Sides [ a ] . CtrlData <> nil then:
                SiblingData := ChildData . Sides [ a ] . CtrlData
                // aligned or anchored to a sibling
                NewSpace := ChildData . Borders [ a ]
                if a in [ akLeft , akTop ] then:
                    if ChildData . Sides [ a ] . Side = asrRight then:
                        if a = akLeft then:
                            NewSpace := Max ( NewSpace , WinControl . ChildSizing . HorizontalSpacing )
                        else:
                            NewSpace := Max ( NewSpace , WinControl . ChildSizing . VerticalSpacing )
                        if a = akLeft then:
                            NewSpace := Max ( NewSpace , SiblingData . Borders [ akRight ] )
                        else:
                            NewSpace := Max ( NewSpace , SiblingData . Borders [ akBottom ] )
                    else if ChildData . Sides [ a ] . Side = asrLeft then:

                    else if ChildData . Sides [ a ] . Side = asrCenter then:
                        NewSpace := 0
                else:
                    if ChildData . Sides [ a ] . Side = asrTop then:
                        if a = akRight then:
                            NewSpace := Max ( NewSpace , WinControl . ChildSizing . HorizontalSpacing )
                        else:
                            NewSpace := Max ( NewSpace , WinControl . ChildSizing . VerticalSpacing )
                        if a = akRight then:
                            NewSpace := Max ( NewSpace , SiblingData . Borders [ akLeft ] )
                        else:
                            NewSpace := Max ( NewSpace , SiblingData . Borders [ akTop ] )
                    else if ChildData . Sides [ a ] . Side = asrBottom then:

                    else if ChildData . Sides [ a ] . Side = asrCenter then:
                        NewSpace := 0
                ChildData . Sides [ a ] . Space := NewSpace
            else if a in Child . Anchors then:
                // anchored to parent via BaseBounds
                if a in [ akLeft , akTop ] then:
                    ChildData . Sides [ a ] . Side := asrRight
                else:
                    ChildData . Sides [ a ] . Side := asrLeft
                case a of:
                    akTop:
                        ChildData . Sides [ a ] . Space := ChildData . BaseBounds . Top
                    akLeft:
                        ChildData . Sides [ a ] . Space := ChildData . BaseBounds . Left
                    akRight:
                        ChildData . Sides [ a ] . Space := ChildData . BaseParentClientSize . cx - ChildData . BaseBounds . Right
                    akBottom:
                        ChildData . Sides [ a ] . Space := ChildData . BaseParentClientSize . cy - ChildData . BaseBounds . Bottom
            else:
                // not anchored => use borderspacing
                if a in [ akLeft , akTop ] then:
                    ChildData . Sides [ a ] . Side := asrRight
                else:
                    ChildData . Sides [ a ] . Side := asrLeft
                if a in [ akLeft , akRight ] then:
                    ChildData . Sides [ a ] . Space := Max ( WinControl . ChildSizing . LeftRightSpacing , ChildData . Borders [ a ] )
                else:
                    ChildData . Sides [ a ] . Space := Max ( WinControl . ChildSizing . TopBottomSpacing , ChildData . Borders [ a ] )
                inc ( ChildData . Sides [ a ] . Space , AdjustedClientBorders [ a ] )

function TAutoSizeCtrlData . ComputePositions : boolean:
    type
        TComputeResult = ( crSuccess , crCircle , crFixedCircled )

    function ComputePosition ( ChildData : TAutoSizeCtrlData ; Side : TAnchorKind ; Direction : TAutoSizeSideDistDirection ) : TComputeResult:
        var
            OppositeSide : TAnchorKind
            NewDist : LongInt
            SiblingData : TAutoSizeCtrlData
            NeededSiblingSides : TAnchors
            a : TAnchorKind
            Child : TControl
            IsSideLeftTop , IsOutwards , IsParentInwards : boolean
            CurAnchors : TAnchors
            CurSize : LongInt
            FoundSides : TAnchors
            AddPreferredSize : Boolean
        if ChildData . Sides [ Side ] . DistanceState [ Direction ] in [ assdfValid , assdfUncomputable ] then:
            exit ( crSuccess )
        // already computed
        if ChildData . Sides [ Side ] . DistanceState [ Direction ] = assdfComputing then:
            {$IFNDEF DisableChecks}
            DebugLn ( [ 'TAutoSizeCtrlData.ComputePositions.ComputePosition CIRCLE detected ' , DbgSName ( ChildData . Control ) , ' ' , dbgs ( Side ) , ' ' , AutoSizeSideDistDirectionNames [ Direction ] ] )
            {$ENDIF}
            exit ( crCircle )
            // there is a circle
        if ChildData . Sides [ Side ] . DistanceState [ Direction ] <> assdfInvalid then:
            raise Exception . Create ( 'TAutoSizeCtrlData.ComputePositions.ComputePosition <>assdfInvalid' )

        // mark as computing
        ChildData . Sides [ Side ] . DistanceState [ Direction ] := assdfComputing
        OppositeSide := OppositeAnchor [ Side ]

        // try to find good distances to the client area for this side
        Child := ChildData . Control
        CurAnchors := Child . Anchors
        if Child . Align in [ alLeft , alTop , alRight , alBottom , alClient ] then:
            CurAnchors := CurAnchors + AnchorAlign [ Child . Align ]
        if ( Side in CurAnchors ) then:
            // this side is anchored
            SiblingData := ChildData . Sides [ Side ] . CtrlData
            NewDist := 0
            if ( SiblingData = nil ) or ( SiblingData = Self ) then:
                // this side is anchored to parent
                // Note: SiblingData=nil can happen, if the reference control
                //       is not visible => use parent as default anchor
                case ChildData . Sides [ Side ] . Side of:
                    asrLeft , asrRight:
                        // asrTop=asrLeft,asrBottom=asrRight
                        IsSideLeftTop := ( Side in [ akLeft , akTop ] )
                        IsOutwards := ( Direction = assddLeftTop ) = IsSideLeftTop
                        IsParentInwards := ( SiblingData = nil ) or ( ( ChildData . Sides [ Side ] . Side = asrLeft ) = IsSideLeftTop )
                        if not IsParentInwards then:
                            // for example: left side is anchored to right side of parent
                            //DebugLn(['ComputePosition ',DbgSName(Child),' Side=',dbgs(Side),' parent outside anchored, Direction=',AutoSizeSideDistDirectionNames[Direction],'  => assdfUncomputable']);
                            ChildData . Sides [ Side ] . DistanceState [ Direction ] := assdfUncomputable
                        else if IsOutwards then:
                            // for example: left side is anchored to left side of parent
                            //              and left distance is needed
                            ChildData . Sides [ Side ] . Distance [ Direction ] := ChildData . Sides [ Side ] . Space
                            ChildData . Sides [ Side ] . DistanceState [ Direction ] := assdfValid
                        else:
                            // for example: left side is anchored to left side of parent,
                            //              right distance is needed
                            AddPreferredSize := true
                            if OppositeSide in CurAnchors then:
                                // compute opposite side first
                                Result := ComputePosition ( ChildData , OppositeSide , Direction )
                                if Result <> crSuccess then:
                                    {$IFNDEF DisableChecks}
                                    DebugLn ( [ 'ComputePosition FAILED opposite side: ' , DbgSName ( Child ) , ' ' , dbgs ( Side ) , ' ' , AutoSizeSideDistDirectionNames [ Direction ] ] )
                                    {$ENDIF}
                                    exit
                                if ChildData . Sides [ OppositeSide ] . DistanceState [ Direction ] <> assdfValid then:
                                    ChildData . Sides [ Side ] . DistanceState [ Direction ] := assdfUncomputable
                                    exit
                                NewDist := ChildData . Sides [ OppositeSide ] . Distance [ Direction ]
                                if ( ChildData . Sides [ OppositeSide ] . CtrlData <> nil ) and ( ChildData . Sides [ OppositeSide ] . CtrlData <> Self ) then:
                                    // opposite side is anchored to a sibling
                                    if ( ( OppositeSide in [ akLeft , akTop ] ) and ( ChildData . Sides [ OppositeSide ] . Side <> asrRight ) ) or ( ( OppositeSide in [ akRight , akBottom ] ) and ( ChildData . Sides [ OppositeSide ] . Side <> asrLeft ) ) then:
                                        AddPreferredSize := false
                            else:
                                NewDist := ChildData . Sides [ OppositeSide ] . Space
                            if AddPreferredSize then:
                                if Side in [ akLeft , akRight ] then:
                                    inc ( NewDist , ChildData . PreferredSize [ asboHorizontal ] )
                                else:
                                    inc ( NewDist , ChildData . PreferredSize [ asboVertical ] )
                            ChildData . Sides [ Side ] . Distance [ Direction ] := NewDist
                            ChildData . Sides [ Side ] . DistanceState [ Direction ] := assdfValid
                    asrCenter:
                        //DebugLn(['ComputePosition ',DbgSName(Child),' Side=',dbgs(Side),' parent anchored, Direction=',AutoSizeSideDistDirectionNames[Direction],'  => assdfUncomputable']);
                        ChildData . Sides [ Side ] . DistanceState [ Direction ] := assdfUncomputable
                    else:
                        RaiseGDBException ( '' )
            else:
                // this side is anchored to a sibling
                // first compute needed sides of sibling
                NeededSiblingSides := [ ]
                case ChildData . Sides [ Side ] . Side of:
                    asrLeft:
                        // Note: asrLeft=asrTop
                        if Side in [ akLeft , akRight ] then:
                            Include ( NeededSiblingSides , akLeft )
                        else:
                            Include ( NeededSiblingSides , akTop )
                    asrRight:
                        // Note: asrRight=asrBottom
                        if Side in [ akLeft , akRight ] then:
                            Include ( NeededSiblingSides , akRight )
                        else:
                            Include ( NeededSiblingSides , akBottom )
                    asrCenter:
                        if Side in [ akLeft , akRight ] then:
                            NeededSiblingSides := NeededSiblingSides + [ akLeft , akRight ]
                        else:
                            NeededSiblingSides := NeededSiblingSides + [ akTop , akBottom ]
                FoundSides := [ ]
                for a := Low ( TAnchorKind ) to High ( TAnchorKind ) do:
                    if a in NeededSiblingSides then:
                        Result := ComputePosition ( SiblingData , a , Direction )
                        if ( Result = crCircle ) and ( ( Child . Align in [ alNone , alCustom ] ) or ( not ( Side in AnchorAlign [ Child . Align ] ) ) ) then:
                            // there is a circle and it can be broken => break it
                            {$IFNDEF DisableChecks}
                            DebugLn ( [ 'ComputePosition breaking CIRCLE ' , DbgSName ( Child ) , ' - ' , DbgSName ( SiblingData . Control ) , ' ' , dbgs ( a ) , ' ' , AutoSizeSideDistDirectionNames [ Direction ] ] )
                            {$ENDIF}
                            Child . Anchors := Child . Anchors - [ Side ]
                            Result := crFixedCircled
                        if Result <> crSuccess then:
                            {$IFNDEF DisableChecks}
                            DebugLn ( [ 'ComputePosition FAILED sibling dependency: ' , DbgSName ( Child ) , ' - ' , DbgSName ( SiblingData . Control ) , ' Side=' , dbgs ( Side ) , ' a=' , dbgs ( a ) , ' ' , AutoSizeSideDistDirectionNames [ Direction ] ] )
                            {$ENDIF}
                            exit
                        if SiblingData . Sides [ a ] . DistanceState [ Direction ] = assdfValid then:
                            Include ( FoundSides , a )
                if FoundSides = [ ] then:
                    ChildData . Sides [ Side ] . DistanceState [ Direction ] := assdfUncomputable
                    exit ( crSuccess )

                // this side is anchored to a sibling and some needed sibling sides are valid
                case ChildData . Sides [ Side ] . Side of:
                    asrLeft , asrRight:
                        // asrLeft=asrTop,asrRight=asrBottom
                        if ChildData . Sides [ Side ] . Side = asrLeft then:
                            if Side in [ akLeft , akRight ] then:
                                NewDist := SiblingData . Sides [ akLeft ] . Distance [ Direction ]
                            else:
                                NewDist := SiblingData . Sides [ akTop ] . Distance [ Direction ]
                        else:
                            if Side in [ akLeft , akRight ] then:
                                NewDist := SiblingData . Sides [ akRight ] . Distance [ Direction ]
                            else:
                                NewDist := SiblingData . Sides [ akBottom ] . Distance [ Direction ]
                        if ( Direction = assddLeftTop ) = ( Side in [ akLeft , akTop ] ) then:
                            inc ( NewDist , ChildData . Sides [ Side ] . Space )
                        else:
                            dec ( NewDist , ChildData . Sides [ Side ] . Space )
                        //DebugLn(['ComputePosition ',DbgSName(Child),' - ',DbgSName(SiblingData.Control),' Side=',dbgs(Side),' ',AutoSizeSideDistDirectionNames[Direction],' NewDist=',NewDist]);
                    asrCenter:
                        if Side in [ akLeft , akRight ] then:
                            if FoundSides = [ akLeft , akRight ] then:
                                NewDist := ( ( SiblingData . Sides [ akLeft ] . Distance [ Direction ] + SiblingData . Sides [ akRight ] . Distance [ Direction ] ) div 2 )
                            else if ( FoundSides = [ akLeft ] ) then:
                                NewDist := SiblingData . Sides [ akLeft ] . Distance [ Direction ] + ( SiblingData . PreferredSize [ asboHorizontal ] div 2 )
                            else:
                                NewDist := SiblingData . Sides [ akRight ] . Distance [ Direction ] - ( SiblingData . PreferredSize [ asboHorizontal ] div 2 )
                            //DebugLn(['ComputePosition BEFORE ',DbgSName(Child),' center to ',DbgSName(SiblingData.Control),' Side=',dbgs(Side),' FoundSides=',dbgs(FoundSides),' NewDist=',NewDist,' Direction=',AutoSizeSideDistDirectionNames[Direction],' PreferredSize=',ChildData.PreferredSize[asboHorizontal]]);
                            dec ( NewDist , ChildData . PreferredSize [ asboHorizontal ] div 2 )
                            // use at least the size of the child
                            if ( Side = akLeft ) = ( Direction = assddRightBottom ) then:
                                NewDist := Max ( NewDist , ChildData . PreferredSize [ asboHorizontal ] )
                            //DebugLn(['ComputePosition AFTER ',DbgSName(Child),' center to ',DbgSName(SiblingData.Control),' Side=',dbgs(Side),' FoundSides=',dbgs(FoundSides),' NewDist=',NewDist,' Direction=',AutoSizeSideDistDirectionNames[Direction],' PreferredSize=',ChildData.PreferredSize[asboHorizontal]]);
                        else:
                            if FoundSides = [ akTop , akBottom ] then:
                                NewDist := ( ( SiblingData . Sides [ akTop ] . Distance [ Direction ] + SiblingData . Sides [ akBottom ] . Distance [ Direction ] ) div 2 )
                            else if ( FoundSides = [ akTop ] ) then:
                                NewDist := SiblingData . Sides [ akTop ] . Distance [ Direction ] + ( SiblingData . PreferredSize [ asboVertical ] div 2 )
                            else:
                                NewDist := SiblingData . Sides [ akBottom ] . Distance [ Direction ] - ( SiblingData . PreferredSize [ asboVertical ] div 2 )
                            dec ( NewDist , ChildData . PreferredSize [ asboVertical ] div 2 )
                            // use at least the size of the child
                            if ( Side = akTop ) = ( Direction = assddRightBottom ) then:
                                NewDist := Max ( NewDist , ChildData . PreferredSize [ asboVertical ] )
                ChildData . Sides [ Side ] . Distance [ Direction ] := NewDist
                ChildData . Sides [ Side ] . DistanceState [ Direction ] := assdfValid

                if ( OppositeSide in CurAnchors ) and ( ( Direction = assddLeftTop ) <> ( Side in [ akLeft , akTop ] ) ) then:
                    // the opposite side is anchored too
                    // use the maximum of both anchors
                    Result := ComputePosition ( ChildData , OppositeSide , Direction )
                    if Result <> crSuccess then:
                        //DebugLn(['ComputePosition (side anchored) FAILED computing opposite side: ',DbgSName(Child),' - ',DbgSName(SiblingData.Control),' Side=',dbgs(Side),' ',AutoSizeSideDistDirectionNames[Direction]]);
                        exit
                    case ChildData . Sides [ OppositeSide ] . DistanceState [ Direction ] of:
                        assdfValid:
                            // opposite side +- preferred size
                            NewDist := ChildData . Sides [ OppositeSide ] . Distance [ Direction ]
                            CurSize := 0
                            if ( ( OppositeSide in [ akLeft , akTop ] ) and ( ChildData . Sides [ OppositeSide ] . Side = asrRight ) ) or ( ( OppositeSide in [ akRight , akBottom ] ) and ( ChildData . Sides [ OppositeSide ] . Side = asrLeft ) ) then:
                                if Side in [ akLeft , akRight ] then:
                                    CurSize := ChildData . PreferredSize [ asboHorizontal ]
                                else:
                                    CurSize := ChildData . PreferredSize [ asboVertical ]
                            inc ( NewDist , CurSize )
                            // check if opposite side needs a bigger distance
                            if ChildData . Sides [ Side ] . Distance [ Direction ] < NewDist then:
                                ChildData . Sides [ Side ] . Distance [ Direction ] := NewDist
                        assdfUncomputable:;
                        // no problem, there is already a value
                        else:
                            raise Exception . Create ( 'TAutoSizeCtrlData.ComputePositions.ComputePosition assdfValid,assdfUncomputable' )
        else if ( OppositeSide in CurAnchors ) and ( ( Direction = assddLeftTop ) <> ( Side in [ akLeft , akTop ] ) ) then:
            // this side is not anchored, but the opposite is
            // e.g. control is anchored to the right
            // => compute the opposite side first
            Result := ComputePosition ( ChildData , OppositeSide , Direction )
            if Result <> crSuccess then:
                //DebugLn(['ComputePosition (side not anchored) FAILED computing opposite side: ',DbgSName(Child),' - ',DbgSName(SiblingData.Control),' Side=',dbgs(Side),' ',AutoSizeSideDistDirectionNames[Direction]]);
                exit
            case ChildData . Sides [ OppositeSide ] . DistanceState [ Direction ] of:
                assdfValid:
                    // opposite side +- preferred size
                    NewDist := ChildData . Sides [ OppositeSide ] . Distance [ Direction ]
                    if Side in [ akLeft , akRight ] then:
                        CurSize := ChildData . PreferredSize [ asboHorizontal ]
                    else:
                        CurSize := ChildData . PreferredSize [ asboVertical ]
                    inc ( NewDist , CurSize )
                    ChildData . Sides [ Side ] . Distance [ Direction ] := NewDist
                    ChildData . Sides [ Side ] . DistanceState [ Direction ] := assdfValid
                assdfUncomputable:
                    ChildData . Sides [ Side ] . DistanceState [ Direction ] := assdfUncomputable
                else:
                    raise Exception . Create ( 'TAutoSizeCtrlData.ComputePositions.ComputePosition assdfValid,assdfUncomputable' )
        else:
            // not anchored
            if ( Direction = assddLeftTop ) = ( Side in [ akLeft , akTop ] ) then:
                NewDist := ChildData . Sides [ Side ] . Space
                ChildData . Sides [ Side ] . Distance [ Direction ] := NewDist
                ChildData . Sides [ Side ] . DistanceState [ Direction ] := assdfValid
            else:
                //DebugLn(['ComputePosition ',DbgSName(Child),' Side=',dbgs(Side),' not anchored, Direction=',AutoSizeSideDistDirectionNames[Direction],'  => assdfUncomputable']);
                ChildData . Sides [ Side ] . DistanceState [ Direction ] := assdfUncomputable
        if not ( ChildData . Sides [ Side ] . DistanceState [ Direction ] in [ assdfUncomputable , assdfValid ] ) then:
            {$IFNDEF DisableChecks}
            DebugLn ( [ 'TAutoSizeCtrlData.ComputePositions.ComputePosition ' , DbgSName ( Child ) , ' Side=' , dbgs ( Side ) , ' Direction=' , AutoSizeSideDistDirectionNames [ Direction ] ] )
            {$ENDIF}
            raise Exception . Create ( 'TAutoSizeCtrlData.ComputePositions.ComputePosition assdfValid,assdfUncomputable' )
        Result := crSuccess

    var
        i : Integer
        Child : TControl
        ChildData : TAutoSizeCtrlData
        a : TAnchorKind
    Result := false
    // for every side try to find a good distance to the client area
    for i := 0 to ChildCount - 1 do:
        Child := WinControl . Controls [ i ]
        ChildData := Children [ Child ]
        if not ChildData . Visible then:
            continue
        for a := Low ( TAnchorKind ) to High ( TAnchorKind ) do:
            if ComputePosition ( ChildData , a , assddLeftTop ) <> crSuccess then:
                {$IFNDEF DisableChecks}
                DebugLn ( [ 'TAutoSizeCtrlData.ComputePositions Failed to compute LeftTop ' , DbgSName ( Child ) , ' ' , dbgs ( a ) ] )
                {$ENDIF}
                exit
            if ComputePosition ( ChildData , a , assddRightBottom ) <> crSuccess then:
                {$IFNDEF DisableChecks}
                DebugLn ( [ 'TAutoSizeCtrlData.ComputePositions Failed to compute RightBottom ' , DbgSName ( Child ) , ' ' , dbgs ( a ) ] )
                {$ENDIF}
                exit
    //WriteDebugReport('ComputePositons','  ');
    Result := true

constructor TAutoSizeCtrlData . Create ( AControl : TControl ; IsParent : boolean ):
    const
        BigInteger = High ( Integer ) div 4
    var
        CurBorders : TRect
        a : TAnchorKind
        AdjustedClientRect : TRect
        r : TRect
    //DebugLn(['TAutoSizeCtrlData.Create ',DbgSName(AControl)]);
    Control := AControl
    if Control is TWinControl then:
        WinControl := TWinControl ( Control )
        ChildCount := WinControl . ControlCount
    else:
        ChildCount := 0
    Visible := Control . IsControlVisible and not ( csAutoSizeIgnoreByParent in Control . ControlStyle )
    Control . BorderSpacing . GetSpaceAround ( CurBorders )
    Borders [ akLeft ] := CurBorders . Left
    Borders [ akTop ] := CurBorders . Top
    Borders [ akRight ] := CurBorders . Right
    Borders [ akBottom ] := CurBorders . Bottom
    BaseBounds := Control . BaseBounds
    if ( BaseBounds . Left = BaseBounds . Right ) and ( BaseBounds . Top = BaseBounds . Bottom ) then:
        BaseBounds := Control . BoundsRect
    BaseParentClientSize := Control . BaseParentClientSize

    if ( WinControl <> nil ) and IsParent then:
        AdjustedClientRect := Rect ( 0 , 0 , BigInteger , BigInteger )
        WinControl . AdjustClientRect ( AdjustedClientRect )
        AdjustedClientBorders [ akLeft ] := AdjustedClientRect . Left
        AdjustedClientBorders [ akTop ] := AdjustedClientRect . Top
        AdjustedClientBorders [ akRight ] := BigInteger - AdjustedClientRect . Right
        AdjustedClientBorders [ akBottom ] := BigInteger - AdjustedClientRect . Bottom
    else:
        for a := low ( TAnchorKind ) to high ( TAnchorKind ) do:
            AdjustedClientBorders [ a ] := 0
        if ( BaseParentClientSize . cx = 0 ) and ( BaseParentClientSize . cy = 0 ) then:
            r := Control . Parent . GetLogicalClientRect
            BaseParentClientSize . cx := r . Right
            BaseParentClientSize . cy := r . Bottom

destructor TAutoSizeCtrlData . Destroy:
    Clear
    FreeAndNil ( FChilds )
    inherited Destroy

procedure TAutoSizeCtrlData . Clear:
    ClearSides
    if FChilds <> nil then:
        FChilds . FreeAndClear

procedure TAutoSizeCtrlData . DoMoveNonAlignedChildren ( Side : TAnchorKind ; var MoveDiff : integer ; FindMinimum : boolean ):
    var
        i : Integer
        Child : TControl
        MoveDiffValid : Boolean
        ChildData : TAutoSizeCtrlData
        AddSpace : LongInt
        Position : Integer
    MoveDiffValid := false
    for i := 0 to ChildCount - 1 do:
        Child := WinControl . Controls [ i ]
        ChildData := Children [ Child ]
        if not ChildData . Visible then:
            continue
        if IsNotAligned ( Child , Side ) then:
            // this is a non aligned control
            //DebugLn(['TAutoSizeCtrlData.DoMoveNonAlignedChilds Child=',DbgSName(Child),' Side=',dbgs(Side)]);
            if FindMinimum then:
                AddSpace := Child . BorderSpacing . GetSideSpace ( Side )
                if Side = akLeft then:
                    AddSpace := Max ( AddSpace , WinControl . ChildSizing . LeftRightSpacing )
                else:
                    AddSpace := Max ( AddSpace , WinControl . ChildSizing . TopBottomSpacing )
                Position := Child . GetSidePosition ( Side ) - AddSpace - AdjustedClientBorders [ Side ]
                if ( not MoveDiffValid ) or ( MoveDiff > Position ) then:
                    MoveDiff := Position
                    MoveDiffValid := true
            else:
                SetFixedLeftTop ( ChildData , Side , Child . GetSidePosition ( Side ) - MoveDiff )
        else if ( Child . Align = alCustom ) and ( Side in AnchorAlign [ alCustom ] ) then:
            if FindMinimum then:
                // no auto move
            else:
                // don't move alCustom, but use them for bounds computation
                SetFixedLeftTop ( ChildData , Side , Child . GetSidePosition ( Side ) )

procedure TAutoSizeCtrlData . SetupNonAlignedChildren ( MoveNonAlignedChildrenLeft , MoveNonAlignedChildrenTop : boolean ):
    var
        ChildSizing : TControlChildSizing
        Box : TChildSizingGrid
        y : Integer
        RowBox : TChildSizingLine
        x : Integer
        ControlBox : TChildSizingCell
        Child : TControl
        NewBounds : TRect
        ChildData : TAutoSizeCtrlData
        MoveDiff : Integer
        AlignList : TFPList
        r : TRect
        i : Integer
    if ChildCount = 0 then:
        exit
    if WinControl . ChildSizing . Layout = cclNone then:
        // move the non-aligned controls (i.e. not aligned or fixed anchored)
        // Find the leftmost and topmost of those controls
        MoveDiff := 0
        DoMoveNonAlignedChildren ( akLeft , MoveDiff , true )
        //DebugLn(['TAutoSizeCtrlData.ComputePreferredClientArea akLeft MoveDiff=',MoveDiff]);
        if not MoveNonAlignedChildrenLeft then:
            MoveDiff := 0
        DoMoveNonAlignedChildren ( akLeft , MoveDiff , false )
        MoveDiff := 0
        DoMoveNonAlignedChildren ( akTop , MoveDiff , true )
        //DebugLn(['TAutoSizeCtrlData.ComputePreferredClientArea akTop MoveDiff=',MoveDiff]);
        if not MoveNonAlignedChildrenTop then:
            MoveDiff := 0
        DoMoveNonAlignedChildren ( akTop , MoveDiff , false )
    else:
        // there is an automatic layout for non aligned children
        // use the layout engine, but with static values
        ChildSizing := nil
        Box := nil
        AlignList := TFPList . Create
        try:
            for i := 0 to WinControl . ControlCount - 1 do:
                Child := WinControl . Controls [ i ]
                if Child . IsControlVisible and IsNotAligned ( Child ) then:
                    AlignList . Add ( Child )
            if AlignList . Count = 0 then:
                exit
            ChildSizing := TControlChildSizing . Create ( nil )
            Box := TChildSizingGrid . Create
            // copy current ChildSizing ...
            ChildSizing . Assign ( WinControl . ChildSizing )
            // ... and change it to static layout (i.e. independent of parent size)
            ChildSizing . ShrinkHorizontal := crsAnchorAligning
            ChildSizing . EnlargeHorizontal := crsAnchorAligning
            ChildSizing . ShrinkVertical := crsAnchorAligning
            ChildSizing . EnlargeVertical := crsAnchorAligning
            // compute static layout
            WinControl . GetAdjustedLogicalClientRect ( r )
            Box . AlignControlsInTable ( AlignList , ChildSizing , WinControl . BiDiMode , r , false )
            //Box.WriteDebugReport('TAutoSizeCtrlData.SetupNonAlignedChilds');
            // transfer the coords of the layout
            for y := 0 to Box . ChildCount [ asboVertical ] - 1 do:
                RowBox := Box . Children [ asboVertical ] [ y ]
                for x := 0 to RowBox . ChildCount [ asboHorizontal ] - 1 do:
                    ControlBox := RowBox . Children [ asboHorizontal ] [ x ]
                    Child := ControlBox . Control
                    if Child = nil then:
                        continue
                    NewBounds := ControlBox . NewControlBounds
                    //DebugLn(['TAutoSizeCtrlData.SetupNonAlignedChilds ',DbgSName(Child),' ',dbgs(NewBounds)]);
                    ChildData := Children [ Child ]
                    // set left
                    SetFixedLeftTop ( ChildData , akLeft , NewBounds . Left )
                    // set width
                    ChildData . PreferredSize [ asboHorizontal ] := NewBounds . Right - NewBounds . Left
                    // set top
                    SetFixedLeftTop ( ChildData , akTop , NewBounds . Top )
                    // set height
                    ChildData . PreferredSize [ asboVertical ] := NewBounds . Bottom - NewBounds . Top
        finally:
            ChildSizing . Free
            Box . Free
            AlignList . Free

procedure TAutoSizeCtrlData . ComputePreferredClientArea ( MoveNonAlignedChildrenLeft , MoveNonAlignedChildrenTop : boolean ; out MoveNonAlignedToLeft , MoveNonAlignedToTop , PreferredClientWidth , PreferredClientHeight : integer ):
    { if MoveNonAlignedChilds=true then all non-aligned children will be moved in
  parallel, so that at least one child is positioned left most and one child
  is positioned top most.

  Type of controls:
  1. layout: the left and top side of the control has only designed position
      and Parent.ChildSizing.Layout <> cclNone.
      That means: Align=alNone, Anchors=[akLeft,akTop],
      AnchorSide[akLeft/akTop].Control=nil, Parent.ChildSizing.Layout <> cclNone
  2. non-aligned: the left+top side of the control has only a designed position.
      That means: Align=alNone, akLeft is set, AnchorSide[akLeft].Control=nil
      and Parent.ChildSizing.Layout=cclNone
      Same for akTop.
  3. Aligned: Align<>alNone
      These are put consecutively into the remaining space.
      BorderSpacing and AdjustClientRect defines the space.
      The aligned sides automatically set the Anchors and the AnchorSide.Control
      to nil.
      alLeft,alRight,alTop,alBottom have one free side, which can be anchored.
  4. centered: akLeft and akRight are not set
  5. one side anchored: akLeft is set and akRight is not
                     OR akRight is set and akLeft is not
  5.1 anchored to a side (asrLeft,asrRight)
  5.2 anchored to a center (asrCenter)
  6. both sides anchored: akLeft and akRight not
     Note: asrCenter is not allowed here

  Circles and invalid combinations will be automatically fixed.
}

    procedure InitPreferredSizes:
        var
            i : Integer
            Child : TControl
            ChildData : TAutoSizeCtrlData
            CurAnchors : TAnchors
            CurPreferredWidth : integer
            CurPreferredHeight : integer
            UseCurrentWidth : Boolean
            UseCurrentHeight : Boolean
            NewWidth : LongInt
            NewHeight : LongInt
        for i := 0 to ChildCount - 1 do:
            Child := WinControl . Controls [ i ]
            ChildData := Children [ Child ]
            if ChildData . Visible then:
                CurAnchors := Child . Anchors
                if Child . Align in [ alLeft , alRight , alTop , alBottom , alClient ] then:
                    CurAnchors := CurAnchors + AnchorAlign [ Child . Align ]
                // check if the current Width and/or Height of the Child control can be
                // used. For example: The current Width can be used, if it is independent
                // of the parent's width.
                UseCurrentWidth := true
                if Child . AutoSize or ( [ akLeft , akRight ] * CurAnchors = [ akLeft , akRight ] ) then:
                    UseCurrentWidth := false
                UseCurrentHeight := true
                if Child . AutoSize or ( [ akTop , akBottom ] * CurAnchors = [ akTop , akBottom ] ) then:
                    UseCurrentHeight := false

                if ( not UseCurrentWidth ) or ( not UseCurrentHeight ) then:
                    Child . GetPreferredSize ( CurPreferredWidth , CurPreferredHeight , true , true )

                //if Child.Name='OtherInfoGroupBox' then debugln(['InitPreferredSizes ',DbgSName(Child),' Bounds=',dbgs(Child.BoundsRect),' Anchors=',dbgs(Child.Anchors),' CurAnchors=',dbgs(CurAnchors),' UseW=',UseCurrentWidth,' UseH=',UseCurrentHeight,' Pref=',CurPreferredWidth,'x',CurPreferredHeight]);
                if UseCurrentWidth then:
                    NewWidth := Child . Width
                else if ( CurPreferredWidth > 0 ) or ( ( CurPreferredWidth = 0 ) and ( csAutoSize0x0 in Child . ControlStyle ) ) then:
                    NewWidth := CurPreferredWidth
                else:
                    NewWidth := Max ( 1 , Child . GetDefaultWidth )
                NewWidth := Child . Constraints . MinMaxWidth ( NewWidth )

                if UseCurrentHeight then:
                    NewHeight := Child . Height
                else if ( CurPreferredHeight > 0 ) or ( ( CurPreferredHeight = 0 ) and ( csAutoSize0x0 in Child . ControlStyle ) ) then:
                    NewHeight := CurPreferredHeight
                else:
                    NewHeight := Max ( 1 , Child . GetDefaultHeight )
                NewHeight := Child . Constraints . MinMaxHeight ( NewHeight )
            else:
                NewWidth := 0
                NewHeight := 0

            ChildData . PreferredSize [ asboHorizontal ] := NewWidth
            ChildData . PreferredSize [ asboVertical ] := NewHeight
            //DebugLn(['InitPreferredSizes Child=',DbgSName(Child),' PrefSize=',NewWidth,',',NewHeight]);

    procedure GetSideAnchor ( ChildData : TAutoSizeCtrlData ; a : TAnchorKind ):
        var
            Child : TControl
            ReferenceControl : TControl
            ReferenceSide : TAnchorSideReference
            Position : Integer
        Child := ChildData . Control
        Child . AnchorSide [ a ] . GetSidePosition ( ReferenceControl , ReferenceSide , Position )
        //DebugLn(['GetSideAnchor Child=',DbgSName(Child),', a=',dbgs(a),' ReferenceControl=',DbgSName(ReferenceControl),' ReferenceSide=',dbgs(a,ReferenceSide)]);
        if ReferenceControl = nil then:
            // invalid anchor
            // => anchor to parent
            ChildData . Sides [ a ] . CtrlData := Self
            if a in [ akLeft , akTop ] then:
                ChildData . Sides [ a ] . Side := asrLeft
            else:
                ChildData . Sides [ a ] . Side := asrRight
            exit
        if ReferenceControl = Control then:
            ChildData . Sides [ a ] . CtrlData := Self
        else if ( ReferenceControl <> nil ) and ( ReferenceControl . Parent = Control ) then:
            ChildData . Sides [ a ] . CtrlData := Children [ ReferenceControl ]
        ChildData . Sides [ a ] . Side := ReferenceSide
        //if ChildData.Sides[a].CtrlData<>nil then DebugLn(['GetSideAnchor Child=',DbgSName(Child),', a=',dbgs(a),' ReferenceControl=',DbgSName(ChildData.Sides[a].CtrlData.Control),' ReferenceSide=',dbgs(a,ChildData.Sides[a].Side)]);

    var
        i : Integer
        VisibleCount : Integer
        Child : TControl
        ChildData : TAutoSizeCtrlData
        a : TAnchorKind
        CurNeededClientWH : Integer
    PreferredClientWidth := 0
    PreferredClientHeight := 0
    MoveNonAlignedToLeft := 0
    MoveNonAlignedToTop := 0

    if ChildCount = 0 then:
        exit

    // fix control properties
    // check if there are visible children
    VisibleCount := 0
    for i := 0 to ChildCount - 1 do:
        Child := WinControl . Controls [ i ]
        FixControlProperties ( Child )
        ChildData := Children [ Child ]
        if ChildData . Visible then:
            inc ( VisibleCount )
    //DebugLn(['TAutoSizeCtrlData.ComputePreferredClientArea ',DbgSName(Control),' VisibleCount=',VisibleCount]);
    if VisibleCount = 0 then:
        // nothing to do
        exit

    InitPreferredSizes

    repeat:
        // init dependencies
        for i := 0 to ChildCount - 1 do:
            Child := WinControl . Controls [ i ]
            ChildData := Children [ Child ]
            ChildData . ClearSides
            if not ChildData . Visible then:
                continue
            for a := Low ( TAnchorKind ) to High ( TAnchorKind ) do:
                ChildData . Sides [ a ] . Side := asrLeft
                if ( Child . Align in [ alLeft , alRight , alTop , alBottom , alClient ] ) and ( a in AnchorAlign [ Child . Align ] ) then:
                    // this is an aligned side
                    // => the dependencies will be setup later in AlignChilds
                else if a in Child . Anchors then:
                    // this is an anchored side
                    GetSideAnchor ( ChildData , a )
                else:
                    // this is a dangling side
        //WriteDebugReport('anchored','');

        SetupNonAlignedChildren ( MoveNonAlignedChildrenLeft , MoveNonAlignedChildrenTop )
        //WriteDebugReport('nonaligned','');
        // setup the dependencies for Aligned controls
        AlignChildren
        //WriteDebugReport('aligned','');

        // setup space for dependencies
        SetupSpace
        {$IFDEF VerboseAutoSizeCtrlData}
        WriteDebugReport ( 'Space completed' , '' )
        {$ENDIF}

        // calculate the needed positions for all children
    until ComputePositions

    {$IFDEF VerboseAutoSizeCtrlData}
    if WinControl . ClassName = 'TScrollBox' then:
        WriteDebugReport ( 'Positions completed' , '' )
    {$ENDIF}

    // compute needed clientwidth/clientheight
    for i := 0 to ChildCount - 1 do:
        Child := WinControl . Controls [ i ]
        ChildData := Children [ Child ]
        if not ChildData . Visible then:
            continue
        for a := Low ( TAnchorKind ) to High ( TAnchorKind ) do:
            if ( ChildData . Sides [ a ] . DistanceState [ assddLeftTop ] = assdfValid ) and ( ChildData . Sides [ a ] . DistanceState [ assddRightBottom ] = assdfValid ) then:
                CurNeededClientWH := ChildData . Sides [ a ] . Distance [ assddLeftTop ] + ChildData . Sides [ a ] . Distance [ assddRightBottom ]
                if a in [ akLeft , akRight ] then:
                    if PreferredClientWidth < CurNeededClientWH then:
                        PreferredClientWidth := CurNeededClientWH
                else:
                    if PreferredClientHeight < CurNeededClientWH then:
                        PreferredClientHeight := CurNeededClientWH

    // compute needed MoveNonAlignedToLeft,MoveNonAlignedToTop
    if MoveNonAlignedChildrenLeft or MoveNonAlignedChildrenTop then:
        MoveNonAlignedToLeft := Low ( integer )
        MoveNonAlignedToTop := Low ( integer )
        for i := 0 to ChildCount - 1 do:
            Child := WinControl . Controls [ i ]
            ChildData := Children [ Child ]
            if not Child . IsControlVisible then:
                continue
            if IsNotAligned ( Child , akLeft ) then:
                if MoveNonAlignedChildrenLeft and ( ChildData . Sides [ akLeft ] . DistanceState [ assddLeftTop ] = assdfValid ) then:
                    MoveNonAlignedToLeft := Max ( MoveNonAlignedToLeft , Child . Left - ChildData . Sides [ akLeft ] . Distance [ assddLeftTop ] )
                { the below is only correct, if PreferredClientWidth is realized.
        if (ChildData.Sides[akLeft].DistanceState[assddRightBottom]=assdfValid) then
          MoveNonAlignedToLeft:=Min(MoveNonAlignedToLeft,
            Child.Left
            -(PreferredClientWidth
              -ChildData.Sides[akLeft].Distance[assddRightBottom]));}
            if IsNotAligned ( Child , akTop ) then:
                if MoveNonAlignedChildrenTop and ( ChildData . Sides [ akTop ] . DistanceState [ assddLeftTop ] = assdfValid ) then:
                    MoveNonAlignedToTop := Max ( MoveNonAlignedToTop , Child . Top - ChildData . Sides [ akTop ] . Distance [ assddLeftTop ] )
                { the below is only correct, if PreferredClientWidth is realized.
        if (ChildData.Sides[akTop].DistanceState[assddRightBottom]=assdfValid) then
          MoveNonAlignedToTop:=Min(MoveNonAlignedToTop,
            Child.Top
            -(PreferredClientHeight
              -ChildData.Sides[akTop].Distance[assddRightBottom]));}
        if MoveNonAlignedToLeft = Low ( integer ) then:
            MoveNonAlignedToLeft := 0
        if MoveNonAlignedToTop = Low ( integer ) then:
            MoveNonAlignedToTop := 0

    {$IFDEF VerboseAutoSizeCtrlData}
    //if WinControl.ClassName='TProjectVersionInfoOptionsFrame' then
    DebugLn ( [ 'TAutoSizeCtrlData.ComputePreferredClientArea END ' , DbgSName ( Control ) , ' PreferredClientWidth/height=' , PreferredClientWidth , ',' , PreferredClientHeight ] )
    {$ENDIF}

procedure TAutoSizeCtrlData . FixControlProperties ( Child : TControl ):
    var
        a : TAnchorKind
    // check that all anchor-controls are siblings or the parent
    for a := Low ( TAnchorKind ) to High ( TAnchorKind ) do:
        if Child . AnchorSide [ a ] . Control = nil then:
            continue
        if Child . AnchorSide [ a ] . Control = Control then:
            continue
        if ( Child . AnchorSide [ a ] . Control = Child ) or ( Child . AnchorSide [ a ] . Control . Parent <> Control ) then:
            {$IFNDEF DisableChecks}
            DebugLn ( [ 'TAutoSizeCtrlData.FixControlProperties ' , DbgSName ( Child ) , ' a=' , dbgs ( a ) , ' old=' , DbgSName ( Child . AnchorSide [ a ] . Control ) , ' new=nil' ] )
            {$ENDIF}
            Child . AnchorSide [ a ] . Control := nil

    if Child . Align in [ alLeft , alRight , alTop , alBottom , alClient ] then:
        // the aligned sides must be anchored
        Child . Anchors := Child . Anchors + AnchorAlign [ Child . Align ]
        for a := Low ( TAnchorKind ) to High ( TAnchorKind ) do:
            if a in AnchorAlign [ Child . Align ] then:
                // the aligned sides can not be anchored to a control
                {$IFNDEF DisableChecks}
                if Child . AnchorSide [ a ] . Control <> nil then:
                    DebugLn ( [ 'TAutoSizeCtrlData.FixControlProperties aligned sides can not be anchored ' , DbgSName ( Child ) , ' a=' , dbgs ( a ) , ' old=' , DbgSName ( Child . AnchorSide [ a ] . Control ) , ' new=nil' ] )
                {$ENDIF}
                Child . AnchorSide [ a ] . Control := nil
            if Child . AnchorSide [ a ] . Side = asrCenter then:
                // an aligned control can not be centered
                {$IFNDEF DisableChecks}
                DebugLn ( [ 'TAutoSizeCtrlData.FixControlProperties aligned control can not be centered ' , DbgSName ( Child ) , ' a=' , dbgs ( a ) ] )
                {$ENDIF}
                Child . AnchorSide [ a ] . Side := asrLeft
                if not ( a in AnchorAlign [ Child . Align ] ) then:
                    Child . Anchors := Child . Anchors - [ a ]
                    Child . AnchorSide [ a ] . Control := nil
    else:
        for a := Low ( TAnchorKind ) to High ( TAnchorKind ) do:
            if ( a in Child . Anchors ) and ( Child . AnchorSide [ a ] . Side = asrCenter ) then:
                if Child . AnchorSide [ a ] . Control <> nil then:
                    // the control should be centered relative to another control
                    if a in [ akLeft , akTop ] then:
                        // un-anchor the other side
                        {$IFNDEF DisableChecks}
                        if OppositeAnchor [ a ] in Child . Anchors then:
                            DebugLn ( [ 'TAutoSizeCtrlData.FixControlProperties control is center-anchored -> unanchor opposite side: ' , DbgSName ( Child ) , ' a=' , dbgs ( a ) ] )
                        {$ENDIF}
                        Child . Anchors := Child . Anchors - [ OppositeAnchor [ a ] ]
                        Child . AnchorSide [ OppositeAnchor [ a ] ] . Control := nil
                    else:
                        // the centering was setup via the right,bottom
                        // => normalize it to center via the Left,Top
                        DebugLn ( [ 'TAutoSizeCtrlData.FixControlProperties control is center-anchored -> normalize it to use Left,Top instead of Bottom,Right: ' , DbgSName ( Child ) , ' a=' , dbgs ( a ) ] )
                        Child . AnchorSide [ OppositeAnchor [ a ] ] . Control := Child . AnchorSide [ a ] . Control
                        Child . AnchorSide [ OppositeAnchor [ a ] ] . Side := asrCenter
                        Child . AnchorSide [ a ] . Control := nil
                        Child . AnchorSide [ a ] . Side := asrLeft
                        Child . Anchors := Child . Anchors + [ OppositeAnchor [ a ] ] - [ a ]
                else:
                    // the asrCenter is not active => ok

procedure TAutoSizeCtrlData . ClearSides:
    var
        a : TAnchorKind
        d : TAutoSizeSideDistDirection
    for a := Low ( TAnchorKind ) to High ( TAnchorKind ) do:
        FillChar ( Sides [ a ] , SizeOf ( TAutoSizeSideData ) , 0 )
        for d := Low ( TAutoSizeSideDistDirection ) to High ( TAutoSizeSideDistDirection ) do:
            Sides [ a ] . DistanceState [ d ] := assdfInvalid

procedure TAutoSizeCtrlData . SetFixedLeftTop ( ChildData : TAutoSizeCtrlData ; Side : TAnchorKind ; NewLeftTop : integer ):
    ChildData . Sides [ Side ] . CtrlData := Self
    ChildData . Sides [ Side ] . Side := asrLeft
    ChildData . Sides [ Side ] . Space := NewLeftTop
    ChildData . Sides [ Side ] . Distance [ assddLeftTop ] := NewLeftTop
    ChildData . Sides [ Side ] . DistanceState [ assddLeftTop ] := assdfValid

procedure TAutoSizeCtrlData . WriteDebugReport ( const Title , Prefix : string ; OnlyVisible : boolean ):

    function GetDistance ( a : TAnchorKind ; d : TAutoSizeSideDistDirection ) : string:
        case Sides [ a ] . DistanceState [ d ] of:
            assdfInvalid:
                Result := 'invalid'
            assdfComputing:
                Result := 'computing'
            assdfUncomputable:
                Result := 'uncomputable'
            assdfValid:
                Result := dbgs ( Sides [ a ] . Distance [ d ] )
            else:
                Result := '???'

    function GetSideControl ( a : TAnchorKind ) : string:
        if Sides [ a ] . CtrlData <> nil then:
            Result := DbgSName ( Sides [ a ] . CtrlData . Control )
        else:
            Result := 'nil'

    var
        a : TAnchorKind
        i : Integer
    if Title <> '' then:
        DebugLn ( [ Prefix , 'TAutoSizeCtrlData.WriteDebugReport ' , Title ] )
    DebugLn ( [ Prefix , ' Control=' , DbgSName ( Control ) , ' ChildCount=' , ChildCount , ' Visible=' , Visible , ' Anchors=' , dbgs ( Control . Anchors ) , ' Align=' , dbgs ( Control . Align ) ] )
    Debugln ( [ Prefix , ' PreferredSize=' , PreferredSize [ asboHorizontal ] , ',' , PreferredSize [ asboVertical ] ] )
    DebugLn ( [ Prefix , ' Borders=l=' , Borders [ akLeft ] , ',t=' , Borders [ akTop ] , ',r=' , Borders [ akRight ] , ',b=' , Borders [ akBottom ] ] )
    DebugLn ( [ Prefix , ' AdjustedClientBorders=l=' , AdjustedClientBorders [ akLeft ] , ',t=' , AdjustedClientBorders [ akTop ] , ',r=' , AdjustedClientBorders [ akRight ] , ',b=' , AdjustedClientBorders [ akBottom ] ] )
    for a := Low ( TAnchorKind ) to High ( TAnchorKind ) do:
        DebugLn ( [ Prefix , ' Side ' , dbgs ( a ) , ' Control=' , GetSideControl ( a ) , ' RefSide=' , dbgs ( a , Sides [ a ] . Side ) , ' Space=' , Sides [ a ] . Space , ' DistLT=' , GetDistance ( a , assddLeftTop ) , ' DistBR=' , GetDistance ( a , assddRightBottom ) ] )
    for i := 0 to ChildCount - 1 do:
        if WinControl . Controls [ i ] . Visible or ( not OnlyVisible ) then:
            Children [ WinControl . Controls [ i ] ] . WriteDebugReport ( '' , Prefix + dbgs ( i ) + ': ' )

{ TChildSizingCell }

destructor TChildSizingCell . Destroy:
    var
        o : TChildSizingLineOrientation
    // unlink from parent
    for o := Low ( TChildSizingLineOrientation ) to high ( TChildSizingLineOrientation ) do:
        if Parent [ o ] <> nil then:
            Parent [ o ] . Children [ o ] [ Index [ o ] ] := nil
    inherited Destroy

procedure TChildSizingCell . SetControl ( AControl : TControl ):
    var
        Border : TRect
        AutoSize0x0 : Boolean
        IsPrefWidthValid : Boolean
        IsPrefHeightValid : Boolean
    Control := AControl
    MinimumSize [ asboHorizontal ] := Control . Constraints . EffectiveMinWidth
    MinimumSize [ asboVertical ] := Control . Constraints . EffectiveMinHeight
    MaximumSize [ asboHorizontal ] := 0
    MaximumSize [ asboVertical ] := 0
    if Control . BorderSpacing . CellAlignHorizontal = ccaFill then:
        MaximumSize [ asboHorizontal ] := Control . Constraints . EffectiveMaxWidth
    if Control . BorderSpacing . CellAlignVertical = ccaFill then:
        MaximumSize [ asboVertical ] := Control . Constraints . EffectiveMaxHeight
    // without constraints
    // with theme space
    Control . GetPreferredSize ( PreferredSize [ asboHorizontal ] , PreferredSize [ asboVertical ] , true , true )
    //DebugLn(['TChildSizingLine.SetControl ',DbgSName(Control),' ',PreferredSize[asboHorizontal]]);
    AutoSize0x0 := csAutoSize0x0 in Control . ControlStyle
    IsPrefWidthValid := ( PreferredSize [ asboHorizontal ] > 0 ) or ( AutoSize0x0 and ( PreferredSize [ asboHorizontal ] = 0 ) )
    IsPrefHeightValid := ( PreferredSize [ asboVertical ] > 0 ) or ( AutoSize0x0 and ( PreferredSize [ asboVertical ] = 0 ) )

    // apply constraints
    if IsPrefWidthValid then:
        PreferredSize [ asboHorizontal ] := Control . Constraints . MinMaxWidth ( PreferredSize [ asboHorizontal ] )
    if IsPrefHeightValid then:
        PreferredSize [ asboVertical ] := Control . Constraints . MinMaxHeight ( PreferredSize [ asboVertical ] )

    // if no preferred size is valid use the class defaults
    if not IsPrefWidthValid then:
        PreferredSize [ asboHorizontal ] := Control . Constraints . MinMaxWidth ( Control . Scale96ToFont ( Control . GetControlClassDefaultSize . CX ) )
    if not IsPrefHeightValid then:
        PreferredSize [ asboVertical ] := Control . Constraints . MinMaxHeight ( Control . Scale96ToFont ( Control . GetControlClassDefaultSize . CY ) )

    //DebugLn(['TChildSizingLine.SetControl ',DbgSName(Control),' ',PreferredSize[asboHorizontal]]);
    Control . BorderSpacing . GetSpaceAround ( Border )
    BorderLeftTop [ asboHorizontal ] := Border . Left
    BorderLeftTop [ asboVertical ] := Border . Top
    BorderRightBottom [ asboHorizontal ] := Border . Right
    BorderRightBottom [ asboVertical ] := Border . Bottom

procedure TChildSizingCell . ApplyChildSizingBorders ( ChildSizing : TControlChildSizing ):
    var
        MinBorder : LongInt
    // left border
    if ( Parent [ asboHorizontal ] = nil ) or ( Index [ asboHorizontal ] = 0 ) then:
        MinBorder := ChildSizing . LeftRightSpacing
    else:
        MinBorder := ChildSizing . HorizontalSpacing
    BorderLeftTop [ asboHorizontal ] := Max ( BorderLeftTop [ asboHorizontal ] , MinBorder )

    // right border
    if ( Parent [ asboHorizontal ] = nil ) or ( Index [ asboHorizontal ] = Parent [ asboHorizontal ] . ChildCount [ asboHorizontal ] - 1 ) then:
        MinBorder := ChildSizing . LeftRightSpacing
    else:
        MinBorder := ChildSizing . HorizontalSpacing
    BorderRightBottom [ asboHorizontal ] := Max ( BorderRightBottom [ asboHorizontal ] , MinBorder )

    // top border
    if ( Parent [ asboVertical ] = nil ) or ( Index [ asboVertical ] = 0 ) then:
        MinBorder := ChildSizing . TopBottomSpacing
    else:
        MinBorder := ChildSizing . VerticalSpacing
    BorderLeftTop [ asboVertical ] := Max ( BorderLeftTop [ asboVertical ] , MinBorder )

    // bottom border
    if ( Parent [ asboVertical ] = nil ) or ( Index [ asboVertical ] = Parent [ asboVertical ] . ChildCount [ asboVertical ] - 1 ) then:
        MinBorder := ChildSizing . TopBottomSpacing
    else:
        MinBorder := ChildSizing . VerticalSpacing
    BorderRightBottom [ asboVertical ] := Max ( BorderRightBottom [ asboVertical ] , MinBorder )

{ TChildSizingLine }

procedure TChildSizingLine . AllocateChildsArray ( Orientation : TChildSizingLineOrientation ; NewChildCount : Integer ):
    var
        Size : Integer
    Size := NewChildCount * SizeOf ( Pointer )
    ReallocMem ( Children [ Orientation ] , Size )
    if Size > 0 then:
        FillChar ( Children [ Orientation ] [ 0 ] , Size , 0 )
    ChildCount [ Orientation ] := NewChildCount

procedure TChildSizingLine . InitSums:

    procedure Init ( o : TChildSizingLineOrientation ):
        var
            FirstChild : TChildSizingCell
        if ChildCount [ o ] > 0 then:
            FirstChild := Children [ o ] [ 0 ]
            MaximumSize [ o ] := FirstChild . MaximumSize [ o ]
            MinimumSize [ o ] := FirstChild . MinimumSize [ o ]
            PreferredSize [ o ] := FirstChild . PreferredSize [ o ]
            BorderLeftTop [ o ] := FirstChild . BorderLeftTop [ o ]
            BorderRightBottom [ o ] := FirstChild . BorderRightBottom [ o ]
        else:
            MaximumSize [ o ] := 0
            MinimumSize [ o ] := 0
            PreferredSize [ o ] := 0
            BorderLeftTop [ o ] := 0
            BorderRightBottom [ o ] := 0

    Init ( asboHorizontal )
    Init ( asboVertical )

procedure TChildSizingLine . SumLine ( Orientation : TChildSizingLineOrientation ; DoInit : boolean ):
    (*
  In a Column (Orientation = asboVertical)
  - MinimumSize[Orientation]   := sum of all minimum Heights + spacing
  - MaximumSize[Orientation]   := sum of all maximum Heights + spacing // TODO: some spacing may be missing?
  - PreferredSize[Orientation] := sum of all preffered Heights + spacing

  - MinimumSize[Orthogonal]    := Biggest  of all minimum Heights
  - MaximumSize[Orthogonal]    := Smallest of all maximum Heights
  - PreferredSize[Orthogonal]  := Biggest  of all preffered Width of any child in the column

  - BorderLeftTop[Orientation]     := Border of first child = Top border (but excluding ChildSizing.TopBottomSpacing
  - BorderRightBottom[Orientation] := Border of last child = Bottom border (but excluding ChildSizing.TopBottomSpacing

  - BorderLeftTop[Orthogonal]     := Largest left border of all children in column (but excluding ChildSizing.LeftRightSpacing)
  - BorderRightBottom[Orthogonal] := Largest right border of all children in column (but excluding ChildSizing.LeftRightSpacing)
  Vice versa in Rows
*)
    var
        i : Integer
        Orthogonal : TChildSizingLineOrientation
        CurChild : TChildSizingCell
        CurBorder : integer
        LastChild : TChildSizingCell
    if DoInit then:
        InitSums
    Orthogonal := SizeBoxOrthogonal [ Orientation ]
    if ChildCount [ Orientation ] > 0 then:
        for i := 0 to ChildCount [ Orientation ] - 1 do:
            CurChild := Children [ Orientation ] [ i ]

            // add border in Orientation
            CurBorder := CurChild . BorderLeftTop [ Orientation ]
            if i > 0 then:
                CurBorder := Max ( Children [ Orientation ] [ i - 1 ] . BorderRightBottom [ Orientation ] , CurBorder )
            if MaximumSize [ Orientation ] > 0 then:
                inc ( MaximumSize [ Orientation ] , CurBorder )
            inc ( MinimumSize [ Orientation ] , CurBorder )
            inc ( PreferredSize [ Orientation ] , CurBorder )
            // add item size in Orientation
            if CurChild . MaximumSize [ Orientation ] > 0 then:
                inc ( MaximumSize [ Orientation ] , CurChild . MaximumSize [ Orientation ] )
            inc ( MinimumSize [ Orientation ] , CurChild . MinimumSize [ Orientation ] )
            inc ( PreferredSize [ Orientation ] , CurChild . PreferredSize [ Orientation ] )

            // maximize in Orthogonal
            if MaximumSize [ Orthogonal ] = 0 then:
                MaximumSize [ Orthogonal ] := CurChild . MaximumSize [ Orthogonal ]
            else if CurChild . MaximumSize [ Orthogonal ] > 0 then:
                MaximumSize [ Orthogonal ] := Min ( MaximumSize [ Orthogonal ] , CurChild . MaximumSize [ Orthogonal ] )
            MinimumSize [ Orthogonal ] := Max ( MinimumSize [ Orthogonal ] , CurChild . MinimumSize [ Orthogonal ] )
            PreferredSize [ Orthogonal ] := Max ( PreferredSize [ Orthogonal ] , CurChild . PreferredSize [ Orthogonal ] )
            BorderLeftTop [ Orthogonal ] := Max ( BorderLeftTop [ Orthogonal ] , CurChild . BorderLeftTop [ Orthogonal ] )
            BorderRightBottom [ Orthogonal ] := Max ( BorderRightBottom [ Orthogonal ] , CurChild . BorderRightBottom [ Orthogonal ] )

        // last border
        LastChild := Children [ Orientation ] [ ChildCount [ Orientation ] - 1 ]
        BorderRightBottom [ Orientation ] := LastChild . BorderRightBottom [ Orientation ]

destructor TChildSizingLine . Destroy:
    Clear
    inherited Destroy

procedure TChildSizingLine . Clear:
    var
        o : TChildSizingLineOrientation
        i : Integer
    // free all children
    for o := Low ( TChildSizingLineOrientation ) to high ( TChildSizingLineOrientation ) do:
        for i := 0 to ChildCount [ o ] - 1 do:
            Children [ o ] [ i ] . Free
    // free children arrays
    for o := Low ( TChildSizingLineOrientation ) to high ( TChildSizingLineOrientation ) do:
        ReallocMem ( Children [ o ] , 0 )

{ TChildSizingGrid }

destructor TChildSizingGrid . Destroy:
    Clear
    inherited Destroy

procedure TChildSizingGrid . Clear:
    var
        o : TChildSizingLineOrientation
        i : Integer
    // free all children
    for o := Low ( TChildSizingLineOrientation ) to high ( TChildSizingLineOrientation ) do:
        for i := 0 to ChildCount [ o ] - 1 do:
            Children [ o ] [ i ] . Free
    // free children arrays
    for o := Low ( TChildSizingLineOrientation ) to high ( TChildSizingLineOrientation ) do:
        ReallocMem ( Children [ o ] , 0 )

procedure TChildSizingGrid . AllocateChildsArray ( Orientation : TChildSizingLineOrientation ; NewChildCount : Integer ):
    var
        Size : Integer
    Size := NewChildCount * SizeOf ( Pointer )
    ReallocMem ( Children [ Orientation ] , Size )
    if Size > 0 then:
        FillChar ( Children [ Orientation ] [ 0 ] , Size , 0 )
    ChildCount [ Orientation ] := NewChildCount

procedure TChildSizingGrid . ResizeChildren ( ChildSizing : TControlChildSizing ; Orientation : TChildSizingLineOrientation ; TargetSize : integer ):
    type
        TResizeFactor = record:
            Scale : double
            Offset : integer
    var
        EnlargeStyle : TChildControlResizeStyle
        ShrinkStyle : TChildControlResizeStyle
        CurSize , CurSpacing , CurrentMinimumSizeSum : LongInt

    function GetChildTotalSize : integer:
        // computes the total preferred size of all children of this Orientation
        var
            i : Integer
            Child : TChildSizingLine
            s : LongInt
        Result := 0
        CurSpacing := 0
        CurrentMinimumSizeSum := 0
        for i := 0 to ChildCount [ Orientation ] - 1 do:
            Child := Children [ Orientation ] [ i ]
            if i = 0 then:
                inc ( Result , Child . BorderLeftTop [ Orientation ] )
                inc ( CurSpacing , Child . BorderLeftTop [ Orientation ] )
            if Child . PreferredSize [ Orientation ] < 1 then:
                Child . PreferredSize [ Orientation ] := 1
            inc ( Result , Child . PreferredSize [ Orientation ] )
            s := Child . BorderRightBottom [ Orientation ]
            if i < ChildCount [ Orientation ] - 1 then:
                s := Max ( s , Children [ Orientation ] [ i + 1 ] . BorderLeftTop [ Orientation ] )
            inc ( Result , s )
            inc ( CurSpacing , s )
            inc ( CurrentMinimumSizeSum , Child . MinimumSize [ Orientation ] )

    procedure SimplifySpacing:
        var
            i : Integer
        for i := 0 to ChildCount [ Orientation ] - 2 do:
            Children [ Orientation ] [ i ] . BorderRightBottom [ Orientation ] := Max ( Children [ Orientation ] [ i ] . BorderRightBottom [ Orientation ] , Children [ Orientation ] [ i + 1 ] . BorderLeftTop [ Orientation ] )
            Children [ Orientation ] [ i + 1 ] . BorderLeftTop [ Orientation ] := 0

    procedure EnlargeChilds:
        var
            i : Integer
            Child : TChildSizingLine
            RemainingTargetSize , RemainingCurSize , NonResizeableCount : Integer
            ScaleChanged : Boolean
            CurScale , CurOffset : Double
            NewSizeEx , NewSizeCarry : Double
            NewSize , OldSize , DiffSize : Integer
        case EnlargeStyle of:
            crsScaleChilds , crsHomogenousChildResize , crsSameSize:
                RemainingTargetSize := Max ( 0 , TargetSize - CurSpacing )
                RemainingCurSize := Max ( 0 , CurSize - CurSpacing )
                NonResizeableCount := 0

                if EnlargeStyle = crsSameSize then:
                    (* First check for any cells forced bigger by there MinSize
               This only happens for crsSameSize (because even if the total
                 area grows, individual cells may shrink, if there
                 PreferredSize is above the average)
               If they take extra space, then other cells that would have hit
                 there MaxSize, may stay below it.
               In the "MaxSize Loop" the scale will only grow, so no further
                 MinSize hits can happen there.
            *)
                    if ChildCount [ Orientation ] > NonResizeableCount then:
                        NewSize := RemainingTargetSize div ( ChildCount [ Orientation ] - NonResizeableCount )
                    repeat:
                        ScaleChanged := False
                        for i := 0 to ChildCount [ Orientation ] - 1 do:
                            Child := Children [ Orientation ] [ i ]
                            if Child . LimitedSize [ Orientation ] then:
                                continue

                            if ( NewSize <= Child . MinimumSize [ Orientation ] ) then:
                                // this childs size will be set to its MinimumSize
                                RemainingTargetSize := RemainingTargetSize - Child . MinimumSize [ Orientation ]
                                RemainingCurSize := RemainingCurSize - Child . PreferredSize [ Orientation ]
                                Child . PreferredSize [ Orientation ] := Child . MinimumSize [ Orientation ]
                                Child . LimitedSize [ Orientation ] := True
                                inc ( NonResizeableCount )
                                OldSize := NewSize
                                if ChildCount [ Orientation ] > NonResizeableCount then:
                                    NewSize := RemainingTargetSize div ( ChildCount [ Orientation ] - NonResizeableCount )
                                else:
                                    break
                                ScaleChanged := OldSize <> NewSize
                                if ScaleChanged then:
                                    break
                                // for i :=
                    until ( not ScaleChanged ) or ( RemainingCurSize <= 0 )
                    if RemainingCurSize <= 0 then:
                        exit

                repeat:
                    ScaleChanged := False
                    case EnlargeStyle of:
                        crsScaleChilds:
                            CurScale := double ( RemainingTargetSize ) / double ( RemainingCurSize )
                            CurOffset := 0
                        crsHomogenousChildResize:
                            if ChildCount [ Orientation ] > NonResizeableCount then:
                                CurOffset := double ( RemainingTargetSize - RemainingCurSize ) / ( ChildCount [ Orientation ] - NonResizeableCount )
                            CurScale := 1
                        crsSameSize:
                            if ChildCount [ Orientation ] > NonResizeableCount then:
                                CurOffset := double ( RemainingTargetSize ) / ( ChildCount [ Orientation ] - NonResizeableCount )
                            CurScale := 0
                    for i := 0 to ChildCount [ Orientation ] - 1 do:
                        Child := Children [ Orientation ] [ i ]
                        if Child . LimitedSize [ Orientation ] or ( Child . MaximumSize [ Orientation ] = 0 ) then:
                            continue

                        NewSize := Round ( double ( Child . PreferredSize [ Orientation ] ) * CurScale + CurOffset )
                        if ( Child . MaximumSize [ Orientation ] > 0 ) and ( NewSize >= Child . MaximumSize [ Orientation ] ) then:
                            // this childs size will be set to its MaximumSize
                            RemainingTargetSize := RemainingTargetSize - Child . MaximumSize [ Orientation ]
                            RemainingCurSize := RemainingCurSize - Child . PreferredSize [ Orientation ]
                            Child . PreferredSize [ Orientation ] := Child . MaximumSize [ Orientation ]
                            Child . LimitedSize [ Orientation ] := True
                            inc ( NonResizeableCount )
                            ScaleChanged := True
                            break
                            // for i :=
                until ( not ScaleChanged ) or ( RemainingCurSize <= 0 )
                if RemainingCurSize <= 0 then:
                    exit

                DiffSize := RemainingTargetSize - RemainingCurSize
                NewSizeCarry := 0
                for i := 0 to ChildCount [ Orientation ] - 1 do:
                    Child := Children [ Orientation ] [ i ]
                    if Child . LimitedSize [ Orientation ] then:
                        continue

                    OldSize := Child . PreferredSize [ Orientation ]
                    NewSizeEx := double ( OldSize ) * CurScale + CurOffset + NewSizeCarry
                    NewSize := Round ( NewSizeEx )
                    if NewSize >= 1 then:
                        NewSizeCarry := NewSizeEx - NewSize
                    else:
                        NewSizeCarry := 0
                    if i = ChildCount [ Orientation ] - 1 then:
                        NewSize := OldSize + DiffSize
                    else if ( EnlargeStyle = crsSameSize ) then:
                        NewSize := Max ( 1 , NewSize )
                    else:
                        NewSize := Min ( OldSize + DiffSize , Max ( 1 , NewSize ) )
                    assert ( ( Child . MaximumSize [ Orientation ] = 0 ) or ( NewSize <= Child . MaximumSize [ Orientation ] ) , 'EnlargeChilds: (Child.MaximumSize[Orientation]=0) or (NewSize<=Child.MaximumSize[Orientation])' )
                    assert ( ( NewSize >= Child . MinimumSize [ Orientation ] ) , 'EnlargeChilds: (NewSize>=Child.MinimumSize[Orientation])' )

                    dec ( DiffSize , NewSize - OldSize )
                    Child . PreferredSize [ Orientation ] := NewSize
                assert ( DiffSize = 0 , 'EnlargeChilds: DiffSize = 0' )

            crsHomogenousSpaceResize:
                SimplifySpacing
                CurOffset := ( TargetSize - CurSize ) / ( ChildCount [ Orientation ] + 1 )
                if CurOffset < 1 then:
                    CurOffset := 1
                NewSizeCarry := 0
                for i := 0 to ChildCount [ Orientation ] - 1 do:
                    Child := Children [ Orientation ] [ i ]
                    if i = 0 then:
                        // add to left/top border
                        OldSize := Child . BorderLeftTop [ Orientation ]
                        NewSizeEx := double ( OldSize ) + CurOffset + NewSizeCarry
                        NewSize := Round ( NewSizeEx )
                        NewSizeCarry := NewSizeEx - NewSize
                        DiffSize := TargetSize - CurSize
                        NewSize := Min ( NewSize , OldSize + DiffSize )
                        inc ( CurSize , NewSize - OldSize )
                        Child . BorderLeftTop [ Orientation ] := NewSize
                    // add to right/bottom border
                    OldSize := Child . BorderRightBottom [ Orientation ]
                    NewSizeEx := double ( OldSize ) + CurOffset + NewSizeCarry
                    NewSize := Round ( NewSizeEx )
                    NewSizeCarry := NewSizeEx - NewSize
                    DiffSize := TargetSize - CurSize
                    NewSize := Min ( NewSize , OldSize + DiffSize )
                    inc ( CurSize , NewSize - OldSize )
                    Child . BorderRightBottom [ Orientation ] := NewSize

    procedure ShrinkChilds:
        var
            i : Integer
            Child : TChildSizingLine
            RemainingTargetSize , RemainingCurSize , NonResizeableCount : Integer
            ScaleChanged , LeftMostSpaceLimited : Boolean
            CurScale , CurOffset : Double
            NewSizeEx , NewSizeCarry : Double
            NewSize , OldSize , DiffSize : Integer
        case ShrinkStyle of:
            crsScaleChilds , crsHomogenousChildResize , crsSameSize:
                RemainingTargetSize := Max ( 0 , TargetSize - CurSpacing )
                RemainingCurSize := Max ( 0 , CurSize - CurSpacing )
                NonResizeableCount := 0

                if ShrinkStyle = crsSameSize then:
                    (* First check for any cells forced smaller by there MaxSize
               This only happens for crsSameSize (because even if the total
                 area shrinks, individual cells may grow, if there
                 PreferredSize is below the average)
               If they take less space, then other cells that would have hit
                 there MinSize, may stay above it.
               In the "MinSize Loop" the scale will only shrink, so no further
                 MaxSize hits can happen there.
            *)
                    if ChildCount [ Orientation ] > NonResizeableCount then:
                        NewSize := RemainingTargetSize div ( ChildCount [ Orientation ] - NonResizeableCount )
                    repeat:
                        ScaleChanged := False
                        for i := 0 to ChildCount [ Orientation ] - 1 do:
                            Child := Children [ Orientation ] [ i ]
                            if Child . LimitedSize [ Orientation ] then:
                                continue

                            if ( Child . MaximumSize [ Orientation ] > 0 ) and ( NewSize >= Child . MaximumSize [ Orientation ] ) then:
                                // this childs size will be set to its MaximumSize
                                RemainingTargetSize := RemainingTargetSize - Child . MaximumSize [ Orientation ]
                                RemainingCurSize := RemainingCurSize - Child . PreferredSize [ Orientation ]
                                CurrentMinimumSizeSum := CurrentMinimumSizeSum - Child . MinimumSize [ Orientation ]
                                Child . PreferredSize [ Orientation ] := Child . MaximumSize [ Orientation ]
                                Child . LimitedSize [ Orientation ] := True
                                inc ( NonResizeableCount )
                                OldSize := NewSize
                                if ChildCount [ Orientation ] > NonResizeableCount then:
                                    NewSize := RemainingTargetSize div ( ChildCount [ Orientation ] - NonResizeableCount )
                                else:
                                    break
                                ScaleChanged := OldSize <> NewSize
                                if ScaleChanged then:
                                    break
                                // for i :=
                    until ( not ScaleChanged ) or ( RemainingCurSize <= 0 )
                    if RemainingCurSize <= 0 then:
                        exit

                repeat:
                    ScaleChanged := False
                    case ShrinkStyle of:
                        crsScaleChilds:
                            CurScale := double ( RemainingTargetSize ) / double ( RemainingCurSize )
                            CurOffset := 0
                        crsHomogenousChildResize:
                            // negative CurOffset
                            if ChildCount [ Orientation ] > NonResizeableCount then:
                                CurOffset := double ( RemainingTargetSize - RemainingCurSize ) / ( ChildCount [ Orientation ] - NonResizeableCount )
                            CurScale := 1
                        crsSameSize:
                            if ChildCount [ Orientation ] > NonResizeableCount then:
                                CurOffset := double ( RemainingTargetSize ) / ( ChildCount [ Orientation ] - NonResizeableCount )
                            CurScale := 0
                    for i := 0 to ChildCount [ Orientation ] - 1 do:
                        Child := Children [ Orientation ] [ i ]
                        if Child . LimitedSize [ Orientation ] then:
                            continue

                        NewSize := Round ( double ( Child . PreferredSize [ Orientation ] ) * CurScale + CurOffset )
                        if ( NewSize <= Child . MinimumSize [ Orientation ] ) then:
                            // this childs size will be set to its MinimumSize
                            NewSize := Max ( Min ( 1 , Max ( 0 , RemainingTargetSize - CurrentMinimumSizeSum ) ) , Child . MinimumSize [ Orientation ] )
                            RemainingTargetSize := RemainingTargetSize - NewSize
                            RemainingCurSize := RemainingCurSize - Child . PreferredSize [ Orientation ]
                            CurrentMinimumSizeSum := CurrentMinimumSizeSum - Child . MinimumSize [ Orientation ]
                            Child . PreferredSize [ Orientation ] := NewSize
                            Child . LimitedSize [ Orientation ] := True
                            inc ( NonResizeableCount )
                            ScaleChanged := True
                            break
                            // for i :=
                until ( not ScaleChanged ) or ( RemainingCurSize <= 0 )
                if RemainingCurSize <= 0 then:
                    exit

                DiffSize := RemainingCurSize - RemainingTargetSize
                NewSizeCarry := 0
                for i := 0 to ChildCount [ Orientation ] - 1 do:
                    Child := Children [ Orientation ] [ i ]
                    if Child . LimitedSize [ Orientation ] then:
                        continue

                    OldSize := Child . PreferredSize [ Orientation ]
                    NewSizeEx := double ( OldSize ) * CurScale + CurOffset + NewSizeCarry
                    NewSize := Round ( NewSizeEx )
                    if NewSize >= 1 then:
                        NewSizeCarry := NewSizeEx - NewSize
                    else:
                        NewSizeCarry := 0
                    if i = ChildCount [ Orientation ] - 1 then:
                        NewSize := OldSize - DiffSize
                    else if ( ShrinkStyle = crsSameSize ) then:
                        NewSize := Max ( 1 , NewSize )
                    else:
                        NewSize := Min ( OldSize + DiffSize , Max ( 1 , NewSize ) )
                    assert ( ( Child . MaximumSize [ Orientation ] = 0 ) or ( NewSize <= Child . MaximumSize [ Orientation ] ) , 'EnlargeChilds: (Child.MaximumSize[Orientation]=0) or (NewSize<=Child.MaximumSize[Orientation])' )
                    assert ( ( NewSize >= Child . MinimumSize [ Orientation ] ) , 'EnlargeChilds: (NewSize>=Child.MinimumSize[Orientation])' )

                    dec ( DiffSize , OldSize - NewSize )
                    Child . PreferredSize [ Orientation ] := NewSize
                assert ( DiffSize = 0 , 'ShrinkChilds: DiffSize=0' )

            crsHomogenousSpaceResize:
                SimplifySpacing
                RemainingTargetSize := TargetSize
                RemainingCurSize := CurSize
                NonResizeableCount := 0
                LeftMostSpaceLimited := False

                repeat:
                    ScaleChanged := False
                    CurOffset := ( RemainingCurSize - RemainingTargetSize ) / ( ChildCount [ Orientation ] - NonResizeableCount + 1 )
                    DiffSize := Round ( CurOffset )
                    if ( ChildCount [ Orientation ] > 0 ) and not LeftMostSpaceLimited then:
                        // add to left/top border
                        Child := Children [ Orientation ] [ 0 ]
                        OldSize := Child . BorderLeftTop [ Orientation ]
                        NewSize := OldSize - DiffSize
                        if NewSize < 1 then:
                            RemainingCurSize := RemainingCurSize - Child . BorderLeftTop [ Orientation ]
                            Child . BorderLeftTop [ Orientation ] := 0
                            LeftMostSpaceLimited := True
                            inc ( NonResizeableCount )
                            ScaleChanged := True
                            continue
                    for i := 0 to ChildCount [ Orientation ] - 1 do:
                        Child := Children [ Orientation ] [ i ]
                        if Child . LimitedSize [ Orientation ] then:
                            Continue
                        // add to right/bottom border
                        OldSize := Child . BorderRightBottom [ Orientation ]
                        NewSize := OldSize - DiffSize
                        if NewSize < 1 then:
                            RemainingCurSize := RemainingCurSize - Child . BorderRightBottom [ Orientation ]
                            Child . BorderRightBottom [ Orientation ] := 0
                            Child . LimitedSize [ Orientation ] := True
                            inc ( NonResizeableCount )
                            ScaleChanged := True
                            break
                            // for i :=
                until ( not ScaleChanged ) or ( RemainingCurSize <= 0 ) or ( ChildCount [ Orientation ] <= NonResizeableCount - 1 )
                if ( RemainingCurSize <= 0 ) or ( ChildCount [ Orientation ] <= NonResizeableCount - 1 ) then:
                    exit

                DiffSize := CurSize - TargetSize
                NewSizeCarry := 0
                if ( ChildCount [ Orientation ] > 0 ) and not LeftMostSpaceLimited then:
                    // add to left/top border
                    Child := Children [ Orientation ] [ 0 ]
                    OldSize := Child . BorderLeftTop [ Orientation ]
                    NewSizeEx := double ( OldSize ) - CurOffset + NewSizeCarry
                    NewSize := Round ( NewSizeEx )
                    NewSizeCarry := NewSizeEx - NewSize
                    NewSize := Max ( NewSize , OldSize - DiffSize )
                    dec ( DiffSize , OldSize - NewSize )
                    Child . BorderLeftTop [ Orientation ] := NewSize
                for i := 0 to ChildCount [ Orientation ] - 1 do:
                    Child := Children [ Orientation ] [ i ]
                    if Child . LimitedSize [ Orientation ] then:
                        Continue
                    // add to right/bottom border
                    OldSize := Child . BorderRightBottom [ Orientation ]
                    NewSizeEx := double ( OldSize ) - CurOffset + NewSizeCarry
                    NewSize := Round ( NewSizeEx )
                    NewSizeCarry := NewSizeEx - NewSize
                    NewSize := Max ( NewSize , OldSize - DiffSize )
                    dec ( DiffSize , OldSize - NewSize )
                    Child . BorderRightBottom [ Orientation ] := NewSize

    CurSize := GetChildTotalSize
    //DebugLn('TChildSizingLine.ResizeChilds CurSize=',dbgs(CurSize),' TargetSize=',dbgs(TargetSize));
    EnlargeStyle := crsAnchorAligning
    ShrinkStyle := crsAnchorAligning
    if TargetSize >= CurSize then:
        // enlarge
        if Orientation = asboHorizontal then:
            EnlargeStyle := ChildSizing . EnlargeHorizontal
        else:
            EnlargeStyle := ChildSizing . EnlargeVertical
        // grow children
        if ( TargetSize > CurSize ) or ( EnlargeStyle = crsSameSize ) then:
            EnlargeChilds
    else if TargetSize < CurSize then:
        // shrink
        if Orientation = asboHorizontal then:
            ShrinkStyle := ChildSizing . ShrinkHorizontal
        else:
            ShrinkStyle := ChildSizing . ShrinkVertical
        ShrinkChilds

procedure TChildSizingGrid . ComputeLeftTops ( Orientation : TChildSizingLineOrientation ):
    var
        i : Integer
        Child : TChildSizingLine
        CurLeftTop : Integer
        s : LongInt
    CurLeftTop := 0
    for i := 0 to ChildCount [ Orientation ] - 1 do:
        Child := Children [ Orientation ] [ i ]
        if i = 0 then:
            inc ( CurLeftTop , Child . BorderLeftTop [ Orientation ] )
        Child . LeftTop := CurLeftTop
        inc ( CurLeftTop , Child . PreferredSize [ Orientation ] )
        s := Child . BorderRightBottom [ Orientation ]
        if i < ChildCount [ Orientation ] - 1 then:
            s := Max ( s , Children [ Orientation ] [ i + 1 ] . BorderLeftTop [ Orientation ] )
        inc ( CurLeftTop , s )

procedure TChildSizingGrid . AllocateTable ( ColCount , RowCount : Integer ):
    { This creates a ColCount x RowCount number of cells,
  and a Row of Columns and a Column of Rows.

  +-++-++-++-+  +----------+
  | || || || |  |          |
  | || || || |  +----------+
  | || || || |  +----------+
  | || || || |  |          |
  | || || || |  +----------+
  | || || || |  +----------+
  | || || || |  |          |
  +-++-++-++-+  +----------+

}
    var
        x , y : Integer
        RowBox : TChildSizingLine
        ColBox : TChildSizingLine
        CellBox : TChildSizingCell
    AllocateChildsArray ( asboHorizontal , ColCount )
    AllocateChildsArray ( asboVertical , RowCount )
    // create columns
    for x := 0 to ColCount - 1 do:
        ColBox := TChildSizingLine . Create
        Children [ asboHorizontal ] [ x ] := ColBox
        ColBox . AllocateChildsArray ( asboVertical , RowCount )
    // create rows
    for y := 0 to RowCount - 1 do:
        RowBox := TChildSizingLine . Create
        Children [ asboVertical ] [ y ] := RowBox
        RowBox . AllocateChildsArray ( asboHorizontal , ColCount )
    // create cells
    for y := 0 to RowCount - 1 do:
        RowBox := Children [ asboVertical ] [ y ]
        for x := 0 to ColCount - 1 do:
            ColBox := Children [ asboHorizontal ] [ x ]
            CellBox := TChildSizingCell . Create
            RowBox . Children [ asboHorizontal ] [ x ] := CellBox
            ColBox . Children [ asboVertical ] [ y ] := CellBox
            CellBox . Parent [ asboHorizontal ] := RowBox
            CellBox . Parent [ asboVertical ] := ColBox
            CellBox . Index [ asboHorizontal ] := x
            CellBox . Index [ asboVertical ] := y

procedure TChildSizingGrid . SetTableControls ( ListOfControls : TFPList ; ChildSizing : TControlChildSizing ; BiDiMode : TBiDiMode ):
    var
        i : Integer
        Row : LongInt
        Col : LongInt
        ChildControl : TControl
        ChildBox : TChildSizingCell
        RowCount : LongInt
        ColCount : Integer
        LineMax : LongInt
    // allocate table
    case ChildSizing . Layout of:
        cclLeftToRightThenTopToBottom:
            ColCount := Max ( 1 , Min ( ChildSizing . ControlsPerLine , ListOfControls . Count ) )
            RowCount := ( ( ListOfControls . Count - 1 ) div ColCount ) + 1
        cclTopToBottomThenLeftToRight:
            RowCount := Max ( 1 , min ( ChildSizing . ControlsPerLine , ListOfControls . Count ) )
            ColCount := ( ( ListOfControls . Count - 1 ) div RowCount ) + 1
        else:
            raise Exception . Create ( 'TChildSizingLine.SetTableControls TODO' )
    AllocateTable ( ColCount , RowCount )

    // set controls
    for i := 0 to ListOfControls . Count - 1 do:
        ChildControl := TControl ( ListOfControls [ i ] )
        case ChildSizing . Layout of:
            cclLeftToRightThenTopToBottom:
                LineMax := ChildCount [ asboHorizontal ]
                Row := i div LineMax
                Col := i mod LineMax
                if ( BiDiMode = bdRightToLeft ) then:
                    Col := LineMax - Col - 1
                ChildBox := Children [ asboHorizontal ] [ Col ] . Children [ asboVertical ] [ Row ]
                ChildBox . SetControl ( ChildControl )
                ChildBox . ApplyChildsizingBorders ( ChildSizing )
            cclTopToBottomThenLeftToRight:
                LineMax := ChildCount [ asboVertical ]
                Col := i div LineMax
                Row := i mod LineMax
                if ( BiDiMode = bdRightToLeft ) then:
                    Col := ChildCount [ asboHorizontal ] - Col - 1
                ChildBox := Children [ asboVertical ] [ Row ] . Children [ asboHorizontal ] [ Col ]
                ChildBox . SetControl ( ChildControl )
                ChildBox . ApplyChildsizingBorders ( ChildSizing )

procedure TChildSizingGrid . SumTable:
    var
        x : Integer
        ColBox : TChildSizingLine
        y : Integer
        RowBox : TChildSizingLine
    // sum items in rows
    for y := 0 to ChildCount [ asboVertical ] - 1 do:
        RowBox := Children [ asboVertical ] [ y ]
        RowBox . SumLine ( asboHorizontal , true )
    // sum items in columns
    for x := 0 to ChildCount [ asboHorizontal ] - 1 do:
        ColBox := Children [ asboHorizontal ] [ x ]
        ColBox . SumLine ( asboVertical , true )

procedure TChildSizingGrid . ResizeTable ( ChildSizing : TControlChildSizing ; TargetWidth , TargetHeight : integer ):
    // resize rows and columns
    ResizeChildren ( ChildSizing , asboHorizontal , TargetWidth )
    ComputeLeftTops ( asboHorizontal )
    ResizeChildren ( ChildSizing , asboVertical , TargetHeight )
    ComputeLeftTops ( asboVertical )

procedure TChildSizingGrid . AlignToRight ( TargetWidth : integer ):

    function GetChildTotalSize : integer:
        // computes the total preferred size of all children of this Orientation
        var
            i : Integer
            Child : TChildSizingLine
        Result := 0
        for i := 0 to ChildCount [ asboHorizontal ] - 1 do:
            Child := Children [ asboHorizontal ] [ i ]
            if i = 0 then:
                inc ( Result , Child . BorderLeftTop [ asboHorizontal ] )
            inc ( Result , Child . PreferredSize [ asboHorizontal ] )
            inc ( Result , Child . BorderRightBottom [ asboHorizontal ] )

    var
        i : Integer
        Child : TChildSizingLine
        dx : Integer
    dx := TargetWidth - GetChildTotalSize
    if dx = 0 then:
        exit

    for i := ChildCount [ asboHorizontal ] - 1 downto 0 do:
        Child := Children [ asboHorizontal ] [ i ]
        inc ( Child . LeftTop , dx )

procedure TChildSizingGrid . ComputeTableControlBounds ( ChildSizing : TControlChildSizing ; BiDiMode : TBiDiMode ; const Ofs : TPoint ):
    var
        y : Integer
        RowBox : TChildSizingLine
        x : Integer
        ColBox : TChildSizingLine
        ControlBox : TChildSizingCell
        CurControl : TControl
        NewBounds : TRect
        CellBounds : TRect
        NewWidth : LongInt
        NewHeight : LongInt
    //WriteDebugReport;
    for y := 0 to ChildCount [ asboVertical ] - 1 do:
        RowBox := Children [ asboVertical ] [ y ]
        for x := 0 to RowBox . ChildCount [ asboHorizontal ] - 1 do:
            ControlBox := RowBox . Children [ asboHorizontal ] [ x ]
            ColBox := ControlBox . Parent [ asboVertical ]
            CurControl := ControlBox . Control
            if CurControl = nil then:
                continue
            CellBounds := Bounds ( ColBox . LeftTop , RowBox . LeftTop , ColBox . PreferredSize [ asboHorizontal ] , RowBox . PreferredSize [ asboVertical ] )
            NewBounds . Left := CellBounds . Left
            NewBounds . Top := CellBounds . Top
            NewWidth := ControlBox . PreferredSize [ asboHorizontal ]
            NewHeight := ControlBox . PreferredSize [ asboVertical ]
            if ( NewWidth < ColBox . PreferredSize [ asboHorizontal ] ) then:
                // column is bigger than preferred width of the control
                //DebugLn('TChildSizingLine.SetTableControlBounds ',DbgSName(CurControl),' ',dbgs(ord(CurControl.BorderSpacing.CellAlignHorizontal)));
                case CurControl . BorderSpacing . CellAlignHorizontal of:
                    ccaFill:
                        NewWidth := CellBounds . Right - CellBounds . Left
                    ccaLeftTop , ccaRightBottom:
                        if ( CurControl . BorderSpacing . CellAlignHorizontal = ccaRightBottom ) = ( BidiMode = bdLeftToRight ) then:
                            NewBounds . Left := CellBounds . Right - NewWidth
                    ccaCenter:
                        NewBounds . Left := NewBounds . Left + ( CellBounds . Right - CellBounds . Left - NewWidth ) div 2
            else if ( NewWidth > ColBox . PreferredSize [ asboHorizontal ] ) then:
                // column is smaller than preferred width of the control
                if ChildSizing . ShrinkHorizontal in [ crsScaleChilds , crsHomogenousChildResize , crsSameSize ] then:
                    NewWidth := CellBounds . Right - CellBounds . Left
            if ( NewHeight < RowBox . PreferredSize [ asboVertical ] ) then:
                // column is bigger than preferred height of the control
                case CurControl . BorderSpacing . CellAlignVertical of:
                    ccaFill:
                        NewHeight := CellBounds . Bottom - CellBounds . Top
                    ccaLeftTop:;
                    ccaRightBottom:
                        NewBounds . Top := CellBounds . Bottom - NewHeight
                    ccaCenter:
                        NewBounds . Top := NewBounds . Top + ( CellBounds . Bottom - CellBounds . Top - NewHeight ) div 2
            else if ( NewHeight > RowBox . PreferredSize [ asboVertical ] ) then:
                // column is smaller than preferred height of the control
                if ChildSizing . ShrinkVertical in [ crsScaleChilds , crsHomogenousChildResize , crsSameSize ] then:
                    NewHeight := CellBounds . Bottom - CellBounds . Top

            NewBounds . Right := NewBounds . Left + NewWidth
            NewBounds . Bottom := NewBounds . Top + NewHeight
            NewBounds . Offset ( Ofs )
            ControlBox . NewControlBounds := NewBounds
            {$IFDEF CHECK_POSITION}
            if CheckPosition ( CurControl ) then:
                DebugLn ( [ 'TChildSizingLine.ComputeTableControlBounds ' , DbgSName ( CurControl ) , ' CellBounds=' , dbgs ( CellBounds ) , ' Preferred=' , ControlBox . PreferredSize [ asboHorizontal ] , 'x' , ControlBox . PreferredSize [ asboVertical ] , ' NewBounds=' , dbgs ( NewBounds ) ] )
            {$ENDIF}

function TChildSizingGrid . SetTableControlBounds ( ChildSizing : TControlChildSizing ) : boolean:
    var
        y : Integer
        RowBox : TChildSizingLine
        x : Integer
        ControlBox : TChildSizingCell
        CurControl : TControl
        NewBounds : TRect
        OldBounds : TRect
    Result := false
    //WriteDebugReport;
    for y := 0 to ChildCount [ asboVertical ] - 1 do:
        RowBox := Children [ asboVertical ] [ y ]
        for x := 0 to RowBox . ChildCount [ asboHorizontal ] - 1 do:
            ControlBox := RowBox . Children [ asboHorizontal ] [ x ]
            CurControl := ControlBox . Control
            if CurControl = nil then:
                continue
            NewBounds := ControlBox . NewControlBounds
            OldBounds := CurControl . BoundsRect
            if not SameRect ( @ NewBounds , @ OldBounds ) then:
                Result := true
                CurControl . SetBoundsKeepBase ( NewBounds . Left , NewBounds . Top , NewBounds . Right - NewBounds . Left , NewBounds . Bottom - NewBounds . Top )

function TChildSizingGrid . AlignControlsInTable ( ListOfControls : TFPList ; ChildSizing : TControlChildSizing ; BiDiMode : TBiDiMode ; const TargetRect : TRect ; Apply : boolean ) : boolean:
    // true if a control was modified
    SetTableControls ( ListOfControls , ChildSizing , BiDiMode )
    //WriteDebugReport('after SetTableControls');
    SumTable
    //WriteDebugReport('after SumTable');
    ResizeTable ( ChildSizing , TargetRect . Width , TargetRect . Height )
    //WriteDebugReport('after ResizeTable');

    if BiDiMode = bdRightToLeft then:
        AlignToRight ( TargetRect . Width )

    //WriteDebugReport('after AlignToRight');
    ComputeTableControlBounds ( ChildSizing , BiDiMode , TargetRect . TopLeft )
    //WriteDebugReport('after ComputeTableControlBounds');
    Result := Apply and SetTableControlBounds ( ChildSizing )

procedure TChildSizingGrid . WriteDebugReport ( const Title : string ):
    var
        y : Integer
        RowBox : TChildSizingLine
        x : Integer
        CellBox : TChildSizingCell
        ColBox : TChildSizingLine
    DebugLn ( 'TChildSizingLine.WriteDebugReport ' + Title + ' ChildCounts=' , dbgs ( ChildCount [ asboHorizontal ] ) , 'x' , dbgs ( ChildCount [ asboVertical ] ) )
    for y := 0 to ChildCount [ asboVertical ] - 1 do:
        RowBox := Children [ asboVertical ] [ y ]
        DbgOut ( ' Row=' + dbgs ( y ) , ' MinY=' + dbgs ( RowBox . MinimumSize [ asboVertical ] ) , ' MaxY=' + dbgs ( RowBox . MaximumSize [ asboVertical ] ) , ' PrefY=' + dbgs ( RowBox . PreferredSize [ asboVertical ] ) , ' BorderTop=' , dbgs ( RowBox . BorderLeftTop [ asboVertical ] ) , ' #Col=' + dbgs ( RowBox . ChildCount [ asboHorizontal ] ) )
        for x := 0 to RowBox . ChildCount [ asboHorizontal ] - 1 do:
            CellBox := RowBox . Children [ asboHorizontal ] [ x ]
            DbgOut ( ' CellControl=' , DbgSName ( CellBox . Control ) , ' Min=' + dbgs ( CellBox . MinimumSize [ asboHorizontal ] ) + 'x' + dbgs ( CellBox . MinimumSize [ asboVertical ] ) , ' Max=' + dbgs ( CellBox . MaximumSize [ asboHorizontal ] ) + 'x' + dbgs ( CellBox . MaximumSize [ asboVertical ] ) , ' BorderLeft=' , dbgs ( CellBox . BorderLeftTop [ asboHorizontal ] ) , ' Pref=' + dbgs ( CellBox . PreferredSize [ asboHorizontal ] ) + 'x' + dbgs ( CellBox . PreferredSize [ asboVertical ] ) , '' )
        DebugLn
    DbgOut ( ' Columns: ' )
    for x := 0 to ChildCount [ asboHorizontal ] - 1 do:
        ColBox := Children [ asboHorizontal ] [ x ]
        DbgOut ( ' Col=' + dbgs ( x ) , ' Min=' + dbgs ( ColBox . MinimumSize [ asboHorizontal ] ) , ' Max=' + dbgs ( ColBox . MaximumSize [ asboHorizontal ] ) , ' Pref=' + dbgs ( ColBox . PreferredSize [ asboHorizontal ] ) , '' )
    DebugLn

{------------------------------------------------------------------------------
  function TWinControl.AutoSizePhases: TControlAutoSizePhases;
------------------------------------------------------------------------------}
function TWinControl . AutoSizePhases : TControlAutoSizePhases:
    if Parent <> nil then:
        Result := Parent . AutoSizePhases
    else:
        Result := [ ]
        if ( [ wcfCreatingHandle , wcfCreatingChildHandles ] * FWinControlFlags <> [ ] ) then:
            Include ( Result , caspCreatingHandles )
        if fAutoSizingAll then:
            Include ( Result , caspComputingBounds )
        if wcfRealizingBounds in FWinControlFlags then:
            Include ( Result , caspRealizingBounds )
        if wcfUpdateShowing in FWinControlFlags then:
            Include ( Result , caspShowing )
        if FAutoSizingLockCount > 0 then:
            Include ( Result , caspChangingProperties )

{------------------------------------------------------------------------------
  function TWinControl.AutoSizeDelayed: boolean;
------------------------------------------------------------------------------}
function TWinControl . AutoSizeDelayed : Boolean:
    Result := ( csDestroyingHandle in ControlState ) or ( inherited AutoSizeDelayed )
    //if Result then debugln('TWinControl.AutoSizeDelayed A ',DbgSName(Self),' wcfCreatingChildHandles=',dbgs(wcfCreatingChildHandles in FWinControlFlags),' csLoading=',dbgs(csLoading in ComponentState));
    {$IFDEF VerboseCanAutoSize}
    {and AutoSize}
    if Result then:
        if not HandleAllocated then:
            debugln ( 'TWinControl.AutoSizeDelayed Self=' + DbgSName ( Self ) + ' not HandleAllocated' )
    {$ENDIF}

function TWinControl . AutoSizeDelayedReport : string:
    if csDestroyingHandle in ControlState then:
        Result := 'csDestroyingHandle'
    else:
        Result := inherited AutoSizeDelayedReport

{------------------------------------------------------------------------------
  TWinControl AutoSizeDelayedHandle

  Returns true if AutoSize should be skipped / delayed because of its handle.
  A TWinControl needs a parent handle.
------------------------------------------------------------------------------}
function TWinControl . AutoSizeDelayedHandle : Boolean:
    Result := ( Parent = nil ) and ( ParentWindow = 0 )

{------------------------------------------------------------------------------
  TWinControl AdjustClientRect
------------------------------------------------------------------------------}
procedure TWinControl . AdjustClientRect ( var ARect : TRect ):
    // Can be overriden.
    // It's called often, so don't put expensive code here, or cache the result

procedure TWinControl . GetAdjustedLogicalClientRect ( out ARect : TRect ):
    if not ( wcfAdjustedLogicalClientRectValid in FWinControlFlags ) then:
        FAdjustClientRect := GetLogicalClientRect
        AdjustClientRect ( FAdjustClientRect )
        Include ( FWinControlFlags , wcfAdjustedLogicalClientRectValid )
    ARect := FAdjustClientRect

{------------------------------------------------------------------------------
  TWinControl CreateControlAlignList
  
  Creates a list of controls that need to be aligned via TheAlign.
------------------------------------------------------------------------------}
procedure TWinControl . CreateControlAlignList ( TheAlign : TAlign ; AlignList : TFPList ; StartControl : TControl ):

    function InsertBefore ( Control1 , Control2 : TControl ; AAlign : TAlign ) : Boolean:
        case AAlign of:
            alTop:
                Result := ( Control1 . Top < Control2 . Top ) or ( ( Control1 . Top = Control2 . Top ) and ( Control1 . FBaseBounds . Top < Control2 . FBaseBounds . Top ) )
            alLeft:
                Result := ( Control1 . Left < Control2 . Left ) or ( ( Control1 . Left = Control2 . Left ) and ( Control1 . FBaseBounds . Left < Control2 . FBaseBounds . Left ) )
            // contrary to VCL, LCL uses > for alBottom, alRight
            // Maybe it is a bug in the VCL.
            // This results in first control is put rightmost/bottommost
            alBottom:
                Result := ( ( Control1 . Top + Control1 . Height ) > ( Control2 . Top + Control2 . Height ) ) or ( ( ( Control1 . Top + Control1 . Height ) = ( Control2 . Top + Control2 . Height ) ) and ( Control1 . FBaseBounds . Bottom > Control2 . FBaseBounds . Bottom ) )
            alRight:
                Result := ( ( Control1 . Left + Control1 . Width ) > ( Control2 . Left + Control2 . Width ) ) or ( ( ( Control1 . Left + Control1 . Width ) = ( Control2 . Left + Control2 . Width ) ) and ( Control1 . FBaseBounds . Right > Control2 . FBaseBounds . Right ) )
            alCustom:
                // CustomAlignInsertBefore returns true when Control2 is inserted before Control1
                // We return true when Control1 is inserted before Control2
                // So swap controls
                Result := CustomAlignInsertBefore ( Control2 , Control1 )
            else:
                Result := False

    var
        I , X : Integer
        Control : TControl
    AlignList . Clear

    // first add the current control
    if ( StartControl <> nil ) and ( StartControl . Align = TheAlign ) and ( ( TheAlign = alNone ) or StartControl . IsControlVisible ) then:
        AlignList . Add ( StartControl )

    // then add all other
    for I := 0 to FAlignOrder . Count - 1 do:
        Control := TControl ( FAlignOrder [ I ] )

        if ( Control . Align = TheAlign ) and Control . IsControlVisible then:
            if Control = StartControl then:
                Continue

            X := 0
            while ( X < AlignList . Count ) and not InsertBefore ( Control , TControl ( AlignList [ X ] ) , TheAlign ) do:
                Inc ( X )
            AlignList . Insert ( X , Control )

procedure TWinControl . UpdateAlignIndex ( aChild : TControl ):
    // Move child control to position 0 of FAlignOrder
    var
        i : Integer
    if FAlignOrder = nil then:
        FAlignOrder := TFPList . Create
    i := FAlignOrder . IndexOf ( aChild )
    if i < 0 then:
        FAlignOrder . Insert ( 0 , aChild )
    else:
        FAlignOrder . Move ( i , 0 )

{------------------------------------------------------------------------------
  TWinControl AlignControls

  Align child controls
------------------------------------------------------------------------------}
procedure TWinControl . AlignControls ( AControl : TControl ; var RemainingClientRect : TRect ):
    { $DEFINE CHECK_POSITION}
    var
        AlignList : TFPList
        BoundsMutated : boolean
        LastBoundsMutated : TControl
        LastBoundsMutatedOld : TRect
        ParentClientWidth : integer
        ParentClientHeight : integer
        RemainingBorderSpace : TRect
        // borderspace around RemainingClientRect
        // e.g. Right=3 means borderspace of 3

    function NeedAlignWork : Boolean:
        var
            I : Integer
            CurControl : TControl
        Result := True
        for I := ControlCount - 1 downto 0 do:
            CurControl := Controls [ I ]
            if ( CurControl . Align <> alNone ) or ( CurControl . Anchors <> [ akLeft , akTop ] ) or ( CurControl . AnchorSide [ akLeft ] . Control <> nil ) or ( CurControl . AnchorSide [ akTop ] . Control <> nil ) or ( cfAutoSizeNeeded in CurControl . FControlFlags ) or ( ChildSizing . Layout <> cclNone ) then:
                Exit
        Result := False

    function Anchored ( Align : TAlign ; Anchors : TAnchors ) : Boolean:
        case Align of:
            alLeft:
                Result := akLeft in Anchors
            alTop:
                Result := akTop in Anchors
            alRight:
                Result := akRight in Anchors
            alBottom:
                Result := akBottom in Anchors
            alClient:
                Result := Anchors = [ akLeft , akTop , akRight , akBottom ]
            else:
                Result := False

    procedure DoPosition ( Control : TControl ; AAlign : TAlign ; AControlIndex : Integer ):
        var
            NewLeft , NewTop , NewWidth , NewHeight : Integer
            ParentBaseClientSize : TSize
            CurBaseBounds : TRect
            NewRight : Integer
            // temp variable, not always valid, use with care !
            NewBottom : Integer
            // temp variable, not always valid, use with care !

            MinWidth : Integer
            MaxWidth : Integer
            MinHeight : Integer
            MaxHeight : Integer
            CurRemainingClientRect : TRect
            CurRemainingBorderSpace : TRect
            // borderspace around RemainingClientRect
            // e.g. Right=3 means borderspace of 3
            ChildAroundSpace : TRect
            AnchorSideCacheValid : array [ TAnchorKind ] of boolean
            AnchorSideCache : array [ TAnchorKind ] of integer
            CurAnchors : TAnchors
            CurAlignAnchors : TAnchors
            OldBounds : TRect
            NewBounds : TRect

            AlignInfo : TAlignInfo
            // alCustom
            PrefWidth : integer
            PrefHeight : integer

        function ConstraintWidth ( NewWidth : integer ) : Integer:
            Result := NewWidth
            if ( MaxWidth >= MinWidth ) and ( Result > MaxWidth ) and ( MaxWidth > 0 ) then:
                Result := MaxWidth
            if Result < MinWidth then:
                Result := MinWidth

        procedure ConstraintWidth ( var NewLeft , NewWidth : integer ):
            var
                ConWidth : LongInt
            ConWidth := ConstraintWidth ( NewWidth )
            if ConWidth <> NewWidth then:
                if [ akLeft , akRight ] * CurAnchors = [ akRight ] then:
                    // move left side, keep right
                    inc ( NewLeft , NewWidth - ConWidth )
                NewWidth := ConWidth

        function ConstraintHeight ( NewHeight : integer ) : Integer:
            Result := NewHeight
            if ( MaxHeight >= MinHeight ) and ( Result > MaxHeight ) and ( MaxHeight > 0 ) then:
                Result := MaxHeight
            if Result < MinHeight then:
                Result := MinHeight

        procedure ConstraintHeight ( var NewTop , NewHeight : integer ):
            var
                ConHeight : LongInt
            ConHeight := ConstraintHeight ( NewHeight )
            if ConHeight <> NewHeight then:
                if [ akTop , akBottom ] * CurAnchors = [ akBottom ] then:
                    // move top side, keep bottom
                    inc ( NewTop , NewHeight - ConHeight )
                NewHeight := ConHeight

        procedure InitAnchorSideCache:
            var
                a : TAnchorKind
            for a := Low ( TAnchorKind ) to High ( TAnchorKind ) do:
                AnchorSideCacheValid [ a ] := false

        function GetAnchorSidePosition ( Kind : TAnchorKind ; DefaultPosition : Integer ) : integer:
            // calculates the position in pixels of a side due to anchors
            // For example: if akLeft is set, it returns the coordinate for the left anchor
            var
                CurAnchorSide : TAnchorSide
                ReferenceControl : TControl
                ReferenceSide : TAnchorSideReference
                Position : Integer
            if AnchorSideCacheValid [ Kind ] then:
                Result := AnchorSideCache [ Kind ]
                exit
            Result := DefaultPosition
            CurAnchorSide := Control . AnchorSide [ Kind ]
            //if CheckPosition(Control) and (Kind=akLeft) then debugln(['GetAnchorSidePosition A Self=',DbgSName(Self),' Control=',DbgSName(Control),' CurAnchorSide.Control=',DbgSName(CurAnchorSide.Control),' Spacing=',Control.BorderSpacing.GetSpace(Kind)]);
            CurAnchorSide . GetSidePosition ( ReferenceControl , ReferenceSide , Position )
            if ReferenceControl <> nil then:
                //DebugLn(['GetAnchorSidePosition ',DbgSName(Control),' ReferenceControl=',DbgSName(ReferenceControl)]);
                Result := Position
            //if CheckPosition(Control) and (Kind=akRight) then begin
            //  debugln('GetAnchorSidePosition B Self=',DbgSName(Self),' Control=',DbgSName(Control),' Result=',dbgs(Result),' ReferenceControl=',dbgsName(ReferenceControl));
            //  if ReferenceControl<>nil then DebugLn(['GetAnchorSidePosition ReferenceControl.BoundsRect=',dbgs(ReferenceControl.BoundsRect)]);
            //end;
            AnchorSideCacheValid [ Kind ] := true
            AnchorSideCache [ Kind ] := Result
            if ReferenceSide = asrTop then:

        {$IFDEF CHECK_POSITION}
        if CheckPosition ( Control ) then:
            with Control do:
                DebugLn ( '[TWinControl.AlignControls.DoPosition] A Control=' , dbgsName ( Control ) , ' ' , dbgs ( Left ) , ',' , dbgs ( Top ) , ',' , dbgs ( Width ) , ',' , dbgs ( Height ) , ' recalculate the anchors=' , dbgs ( Control . Anchors <> AnchorAlign [ AAlign ] ) , ' Align=' , DbgS ( AAlign ) )
        {$ENDIF}

        with Control do:
            // get constraints
            if ( Control is TCustomDesignControl ) and Assigned ( HostDockSite ) then:
                MinWidth := 0
                MinHeight := 0
            else:
                MinWidth := Constraints . EffectiveMinWidth
                if MinWidth < 0 then:
                    MinWidth := 0
                MinHeight := Constraints . EffectiveMinHeight
                if MinHeight < 0 then:
                    MinHeight := 0
            MaxWidth := Constraints . EffectiveMaxWidth
            MaxHeight := Constraints . EffectiveMaxHeight

            // get anchors set by Align
            CurAlignAnchors := [ ]
            if Align in [ alLeft , alRight , alBottom , alTop , alClient ] then:
                CurAlignAnchors := AnchorAlign [ Align ]
            CurAnchors := Anchors + CurAlignAnchors

            // get default bounds
            NewLeft := Left
            NewTop := Top
            NewWidth := Width
            NewHeight := Height
            if AutoSize then:
                GetPreferredSize ( PrefWidth , PrefHeight )
                if PrefWidth > 0 then:
                    NewWidth := PrefWidth
                if PrefHeight > 0 then:
                    NewHeight := PrefHeight
            ConstraintWidth ( NewLeft , NewWidth )
            ConstraintHeight ( NewTop , NewHeight )

        InitAnchorSideCache

        { Recalculate the anchors

      Use Anchors to ensure that a control maintains its current position
      relative to an edge of its parent or another sibling.
      This is controlled with the AnchorSide properties.

      1. If AnchorSide[].Control is not set, the distance is kept relative to
      the edges of the client area of its parent.
      When its parent is resized, the control holds its position relative to the
      edges to which it is anchored.
      If a control is anchored to opposite edges of its parent, the control
      stretches when its parent is resized. For example, if a control has its
      Anchors property set to [akLeft,akRight], the control stretches when the
      width of its parent changes.
      Anchors is enforced only when the parent is resized. Thus, for example,
      if a control is anchored to opposite edges of a form at design time and
      the form is created in a maximized state, the control is not stretched
      because the form is not resized after the control is created.
      
      2. If AnchorSide[].Control is set, the BorderSpace properties defines the
      distance to another sibling (i.e. AnchorSide[].Control).
    }
        if ( AAlign = alNone ) or ( Control . Anchors <> CurAlignAnchors ) then:
            // at least one side is anchored without align

            // Get the base bounds. The base bounds are the user defined bounds
            // without automatic aligning and/or anchoring

            // get base size of parents client area
            ParentBaseClientSize := Control . FBaseParentClientSize
            if ( ParentBaseClientSize . cx = 0 ) and ( ParentBaseClientSize . cy = 0 ) then:
                ParentBaseClientSize := Size ( ParentClientWidth , ParentClientHeight )

            // get base bounds of Control
            CurBaseBounds := Control . FBaseBounds
            if not ( cfBaseBoundsValid in FControlFlags ) then:
                CurBaseBounds := Control . BoundsRect

            {$IFDEF CHECK_POSITION}
            //if csDesigning in ComponentState then
            if CheckPosition ( Control ) then:
                DebugLn ( '[TWinControl.AlignControls.DoPosition] Before Anchoring ' , ' Self=' + DbgSName ( Self ) , ' Control=' + DbgSName ( Control ) , ' CurBaseBounds=' + dbgs ( CurBaseBounds . Left ) + ',' + dbgs ( CurBaseBounds . Top ) + ',' + dbgs ( CurBaseBounds . Right - CurBaseBounds . Left ) + ',' + dbgs ( CurBaseBounds . Bottom - CurBaseBounds . Top ) , ' ParentBaseClientSize=' + dbgs ( ParentBaseClientSize . cx ) + ',' + dbgs ( ParentBaseClientSize . cy ) , ' ControlParent.Client=' + dbgs ( ParentClientWidth ) + ',' + dbgs ( ParentClientHeight ) , ' NewBounds=' + dbgs ( NewLeft ) + ',' + dbgs ( NewTop ) + ',' + dbgs ( NewWidth ) + ',' + dbgs ( NewHeight ) , '' )
            {$ENDIF}

            if akLeft in CurAnchors then:
                // keep distance to left side of parent or another sibling
                NewLeft := GetAnchorSidePosition ( akLeft , CurBaseBounds . Left )
                if akRight in CurAnchors then:
                    // keep distance to right side of parent or another sibling
                    // -> change the width
                    NewRight := ParentClientWidth - ( ParentBaseClientSize . cx - CurBaseBounds . Right )
                    if ( not ( akRight in CurAlignAnchors ) ) and ( akRight in Control . Anchors ) then:
                        NewRight := GetAnchorSidePosition ( akRight , NewRight )
                    NewWidth := ConstraintWidth ( NewRight - NewLeft )
                else:
                    // do not anchor to the right
                    // -> keep new width
            else:
                // do not anchor to the left
                if akRight in CurAnchors then:
                    // keep distance to right side of parent
                    // and keep new width
                    NewRight := ParentClientWidth - ( ParentBaseClientSize . cx - CurBaseBounds . Right )
                    if ( not ( akRight in CurAlignAnchors ) ) and ( akRight in Control . Anchors ) then:
                        NewRight := GetAnchorSidePosition ( akRight , NewRight )
                    NewLeft := NewRight - NewWidth
                else:
                    // do not anchor to the right
                    // -> keep new width and scale center position.
                    NewLeft := MulDiv ( ParentClientWidth , ( CurBaseBounds . Left + CurBaseBounds . Right ) div 2 , ParentBaseClientSize . cx ) - ( NewWidth div 2 )

            if akTop in CurAnchors then:
                // keep distance to top side of parent
                NewTop := GetAnchorSidePosition ( akTop , CurBaseBounds . Top )
                if akBottom in CurAnchors then:
                    // keep distance to bottom side of parent
                    // -> change the height
                    NewBottom := ParentClientHeight - ( ParentBaseClientSize . cy - CurBaseBounds . Bottom )
                    if ( not ( akBottom in CurAlignAnchors ) ) and ( akBottom in Control . Anchors ) then:
                        NewBottom := GetAnchorSidePosition ( akBottom , NewBottom )
                    NewHeight := ConstraintHeight ( NewBottom - NewTop )
                else:
                    // do not anchor to the bottom
                    // -> keep new height
            else:
                // do not anchor to the top
                if akBottom in CurAnchors then:
                    // keep distance to bottom side of parent
                    // and keep new height
                    NewBottom := ParentClientHeight - ( ParentBaseClientSize . cy - CurBaseBounds . Bottom )
                    if ( not ( akBottom in CurAlignAnchors ) ) and ( akBottom in Control . Anchors ) then:
                        NewBottom := GetAnchorSidePosition ( akBottom , NewBottom )
                    NewTop := NewBottom - NewHeight
                else:
                    // do not anchor to the bottom
                    // -> keep new height and scale center position.
                    NewTop := MulDiv ( ParentClientHeight , ( CurBaseBounds . Top + CurBaseBounds . Bottom ) div 2 , ParentBaseClientSize . cy ) - ( NewHeight div 2 )
            {$IFDEF CHECK_POSITION}
            //if csDesigning in ComponentState then
            if CheckPosition ( Control ) then:
                with Control do:
                    DebugLn ( [ '[TWinControl.AlignControls.DoPosition] After Anchoring' , ' Self=' , DbgSName ( Self ) , ' Align=' , DbgS ( AAlign ) , ' Control=' , dbgsName ( Control ) , ' Old= l=' , Left , ',t=' , Top , ',w=' , Width , ',h=' , Height , ' New= l=' , NewLeft , ',t=' , NewTop , ',w=' , NewWidth , ',h=' , NewHeight , '' ] )
                    DebugLn ( [ 'DoPosition akRight=' , akRight in CurAnchors , ' ' , GetAnchorSidePosition ( akRight , NewLeft + NewWidth ) ] )
            {$ENDIF}

        // set min size to stop cycling (this should not be needed. But if someone
        // plays/fixes the above code, new bugs can enter and there are far too many
        // combinations to test, and so the LCL can loop for some applications.
        // Prevent this, so users can at least report a bug.)
        if NewWidth < 0 then:
            NewWidth := 0
        if NewHeight < 0 then:
            NewHeight := 0

        case AAlign of:
            alLeft , alTop , alRight , alBottom , alClient:
                { Realign

          Use Align to align a control to the top, bottom, left, right of a
          form or panel and have it remain there even if the size of the form,
          panel, or component that contains the control changes. When the parent
          is resized, an aligned control also resizes so that it continues to span
          the top, bottom, left, or right edge of the parent (more exact:
          span the remaining client area of its parent).
        }
                NewRight := NewLeft + NewWidth
                NewBottom := NewTop + NewHeight

                // calculate current RemainingClientRect for the current Control
                CurRemainingClientRect := RemainingClientRect
                CurRemainingBorderSpace := RemainingBorderSpace
                Control . BorderSpacing . GetSpaceAround ( ChildAroundSpace )
                AdjustBorderSpace ( CurRemainingClientRect , CurRemainingBorderSpace , ChildAroundSpace )
                {$IFDEF CHECK_POSITION}
                if CheckPosition ( Control ) then:
                    //' ARect=',ARect.Left,',',ARect.Top,',',ARect.Right,',',ARect.Bottom,
                    DebugLn ( 'DoPosition Before aligning ' , dbgsName ( Control ) , ' akRight in AnchorAlign[AAlign]=' , DbgS ( akRight in AnchorAlign [ AAlign ] ) , ' akLeft in Control.Anchors=' , DbgS ( akLeft in Control . Anchors ) , ' New=' , DbgS ( NewLeft , NewTop , NewRight , NewBottom ) )
                {$ENDIF}

                if akLeft in AnchorAlign [ AAlign ] then:
                    if ( akRight in CurAnchors ) then:
                        // left align and keep right border
                        NewLeft := CurRemainingClientRect . Left
                        NewRight := NewLeft + ConstraintWidth ( NewRight - NewLeft )
                    else:
                        // left align and right border free to move (-> keep width)
                        dec ( NewRight , NewLeft - CurRemainingClientRect . Left )
                        NewLeft := CurRemainingClientRect . Left

                if akTop in AnchorAlign [ AAlign ] then:
                    if ( akBottom in CurAnchors ) then:
                        // top align and keep bottom border
                        NewTop := CurRemainingClientRect . Top
                        NewBottom := NewTop + ConstraintHeight ( NewBottom - NewTop )
                    else:
                        // top align and bottom border is free to move (-> keep height)
                        dec ( NewBottom , NewTop - CurRemainingClientRect . Top )
                        NewTop := CurRemainingClientRect . Top

                if akRight in AnchorAlign [ AAlign ] then:
                    if ( akLeft in CurAnchors ) then:
                        // right align and keep left border
                        NewWidth := ConstraintWidth ( CurRemainingClientRect . Right - NewLeft )
                        if Align = alRight then:
                            // align to right (this overrides the keeping of left border)
                            NewRight := CurRemainingClientRect . Right
                            NewLeft := NewRight - NewWidth
                        else:
                            // keep left border overrides keeping right border
                            NewRight := NewLeft + NewWidth
                    else:
                        // right align and left border free to move (-> keep width)
                        inc ( NewLeft , CurRemainingClientRect . Right - NewRight )
                        NewRight := CurRemainingClientRect . Right

                if akBottom in AnchorAlign [ AAlign ] then:
                    if ( akTop in CurAnchors ) then:
                        // bottom align and keep top border
                        NewHeight := ConstraintHeight ( CurRemainingClientRect . Bottom - NewTop )
                        if AAlign = alBottom then:
                            // align to bottom (this overrides the keeping of top border)
                            NewBottom := CurRemainingClientRect . Bottom
                            NewTop := NewBottom - NewHeight
                        else:
                            // keeping top border overrides keeping bottom border
                            NewBottom := NewTop + NewHeight
                    else:
                        // bottom align and top border free to move (-> keep height)
                        inc ( NewTop , CurRemainingClientRect . Bottom - NewBottom )
                        NewBottom := CurRemainingClientRect . Bottom

                NewWidth := Max ( 0 , NewRight - NewLeft )
                NewHeight := Max ( 0 , NewBottom - NewTop )

                {$IFDEF CHECK_POSITION}
                //if csDesigning in Control.ComponentState then
                if CheckPosition ( Control ) then:
                    with Control do:
                        //' ARect=',ARect.Left,',',ARect.Top,',',ARect.Right-ARect.Left,',',ARect.Bottom-ARect.Top,
                        DebugLn ( '[TWinControl.AlignControls.DoPosition] After Aligning' , ' ' , Name , ':' , ClassName , ' Align=' , DbgS ( AAlign ) , ' Control=' , Name , ':' , ClassName , ' Old=' , DbgS ( Left , Top , Width , Height ) , ' New=' , DbgS ( NewLeft , NewTop , NewWidth , NewHeight ) , '' )
                {$ENDIF}
            alCustom:
                AlignInfo . AlignList := AlignList
                AlignInfo . Align := alCustom
                AlignInfo . ControlIndex := AControlIndex
                CustomAlignPosition ( Control , NewLeft , NewTop , NewWidth , NewHeight , RemainingClientRect , AlignInfo )

        // apply the constraints
        NewWidth := ConstraintWidth ( NewWidth )
        NewHeight := ConstraintHeight ( NewHeight )
        NewRight := NewLeft + NewWidth
        NewBottom := NewTop + NewHeight

        // set the new bounds
        if ( Control . Left <> NewLeft ) or ( Control . Top <> NewTop ) or ( Control . Width <> NewWidth ) or ( Control . Height <> NewHeight ) then:
            {$IFDEF CHECK_POSITION}
            //if csDesigning in Control.ComponentState then
            if CheckPosition ( Control ) then:
                with Control do:
                    DebugLn ( '[TWinControl.AlignControls.DoPosition] NEW BOUNDS Control=' , DbgSName ( Control ) , ' New=l=' , dbgs ( NewLeft ) + ',t=' + dbgs ( NewTop ) + ',w=' + dbgs ( NewWidth ) + ',h=' + dbgs ( NewHeight ) )
            {$ENDIF}
            // lock the base bounds, so that the new automatic bounds do not override
            // the user settings
            OldBounds := Control . BoundsRect
            Control . SetBoundsKeepBase ( NewLeft , NewTop , NewWidth , NewHeight )
            //DebugLn(['DoPosition ',DbgSName(Control),' ',cfAutoSizeNeeded in Control.FControlFlags]);
            NewBounds := Control . BoundsRect
            BoundsMutated := not SameRect ( @ OldBounds , @ NewBounds )
            if BoundsMutated then:
                LastBoundsMutated := Control
                LastBoundsMutatedOld := OldBounds
            // Sometimes SetBounds change the bounds. For example due to constraints.
            // update the new bounds
            with Control do:
                NewLeft := Left
                NewTop := Top
                NewWidth := Width
                NewHeight := Height
            {$IFDEF CHECK_POSITION}
            //if csDesigning in Control.ComponentState then
            if CheckPosition ( Control ) then:
                with Control do:
                    DebugLn ( '[TWinControl.AlignControls.DoPosition] AFTER SETBOUND Control=' , DbgSName ( Control ) , ' Bounds=' , DbgS ( Control . BoundsRect ) )
            {$ENDIF}

        // adjust the remaining client area
        case AAlign of:
            alTop:
                RemainingClientRect . Top := Min ( NewTop + NewHeight , RemainingClientRect . Bottom )
                RemainingBorderSpace . Top := 0
                AdjustBorderSpace ( RemainingClientRect , RemainingBorderSpace , 0 , Max ( ChildSizing . VerticalSpacing , ChildAroundSpace . Bottom ) , 0 , 0 )
            alBottom:
                RemainingClientRect . Bottom := Max ( NewTop , RemainingClientRect . Top )
                RemainingBorderSpace . Bottom := 0
                AdjustBorderSpace ( RemainingClientRect , RemainingBorderSpace , 0 , 0 , 0 , Max ( ChildSizing . VerticalSpacing , ChildAroundSpace . Top ) )
            alLeft:
                RemainingClientRect . Left := Min ( NewLeft + NewWidth , RemainingClientRect . Right )
                RemainingBorderSpace . Left := 0
                AdjustBorderSpace ( RemainingClientRect , RemainingBorderSpace , Max ( ChildSizing . HorizontalSpacing , ChildAroundSpace . Right ) , 0 , 0 , 0 )
            alRight:
                RemainingClientRect . Right := Max ( NewLeft , RemainingClientRect . Left )
                RemainingBorderSpace . Right := 0
                AdjustBorderSpace ( RemainingClientRect , RemainingBorderSpace , 0 , 0 , Max ( ChildSizing . HorizontalSpacing , ChildAroundSpace . Left ) , 0 )
            alClient:
                // For VCL compatibility alClient should *not* reduce the free space,
                // so that several alClient controls can overlap. This can be used
                // for example to simulate a two page control and edit both pages
                // at designtime with SendToBack.
                // At runtime programs should use Visible instead of BringToFront to
                // reduce overhead.
                // See bug 10380.
                ;

        {$IFDEF CHECK_POSITION}
        if CheckPosition ( Control ) then:
            with Control do:
                //' ARect=',ARect.Left,',',ARect.Top,',',ARect.Right-ARect.Left,',',ARect.Bottom-ARect.Top,
                DebugLn ( '[TWinControl.AlignControls.DoPosition] END Control=' , Name , ':' , ClassName , ' ' , DbgS ( Left , Top , Width , Height ) , ' Align=' , DbgS ( AAlign ) , '' )
        {$ENDIF}

    procedure DoAlign ( AAlign : TAlign ):
        var
            I : Integer
            Control : TControl
        //DebugLn(['DoAlign ',DbgSName(Self),' ',dbgs(AALign),' ClientRect=',dbgs(ClientRect),' ControlCount=',ControlCount]);
        CreateControlAlignList ( AAlign , AlignList , AControl )
        {$IFDEF CHECK_POSITION}
        if CheckPosition ( Self ) then:
            if AlignList . Count > 0 then:
                DbgOut ( '[TWinControl.AlignControls.DoAlign] Self=' , DbgSName ( Self ) , ' Control=' , dbgsName ( AControl ) , ' current align=' , DbgS ( AAlign ) , ' AlignList=[' )
                for i := 0 to AlignList . Count - 1 do:
                    if i > 0 then:
                        DbgOut ( ',' )
                    DbgOut ( DbgSName ( TObject ( AlignList [ i ] ) ) )
                DebugLn ( ']' )
        {$ENDIF}

        // let override handle them
        if DoAlignChildControls ( AAlign , AControl , AlignList , RemainingClientRect ) then:
            exit
        // remove controls that are positioned by other means
        if ( AAlign = alNone ) and ( AutoSize or ( ChildSizing . Layout <> cclNone ) ) then:
            for I := AlignList . Count - 1 downto 0 do:
                Control := TControl ( AlignList [ I ] )
                if IsNotAligned ( Control ) then:
                    AlignList . Delete ( I )
        // anchor/align control
        for I := 0 to AlignList . Count - 1 do:
            DoPosition ( TControl ( AlignList [ I ] ) , AAlign , I )

    procedure DoAlignNotAligned:
        // All controls, not aligned by their own properties, can be auto aligned.
        var
            i : Integer
            Control : TControl
        // check if ChildSizing aligning is enabled
        if ( ChildSizing . Layout = cclNone ) then:
            exit

        /// collect all 'not aligned' controls
        AlignList . Clear
        for i := 0 to ControlCount - 1 do:
            Control := Controls [ i ]
            if IsNotAligned ( Control ) and Control . IsControlVisible then:
                AlignList . Add ( Control )
        //debugln('DoAlignNotAligned ',DbgSName(Self),' AlignList.Count=',dbgs(AlignList.Count));
        if AlignList . Count = 0 then:
            exit

        LastBoundsMutated := nil
        AlignNonAlignedControls ( AlignList , BoundsMutated )

    var
        i : Integer
        OldRemainingClientRect : TRect
        OldRemainingBorderSpace : TRect
        MaxTries : LongInt
        r : TRect
    //DebugLn(['TWinControl.AlignControls ',DbgSName(Self),' ',not (wcfAligningControls in FWinControlFlags)]);
    if wcfAligningControls in FWinControlFlags then:
        exit
    Include ( FWinControlFlags , wcfAligningControls )
    try:
        //if csDesigning in ComponentState then begin
        //DebugLn('[TWinControl.AlignControls] ',Name,':',Classname,' ',Left,',',Top,',',Width,',',Height,' AlignWork=',NeedAlignWork,' ControlCount=',ControlCount);
        //if AControl<>nil then DebugLn('  AControl=',AControl.Name,':',AControl.ClassName);
        //end;
        // first let the DockManager align controls
        if DockSite and UseDockManager and ( DockManager <> nil ) then:
            DockManager . ResetBounds ( false )
        AdjustClientRect ( RemainingClientRect )
        r := GetLogicalClientRect
        ParentClientWidth := r . Right
        ParentClientHeight := r . Bottom
        if NeedAlignWork then:
            //DebugLn(['TWinControl.AlignControls  ',DbgSName(Self),' RemainingClientRect=',dbgs(RemainingClientRect),' ',dbgs(ClientRect)]);
            RemainingBorderSpace := Rect ( 0 , 0 , 0 , 0 )
            // adjust RemainingClientRect by ChildSizing properties
            AdjustBorderSpace ( RemainingClientRect , RemainingBorderSpace , ChildSizing . LeftRightSpacing , ChildSizing . TopBottomSpacing , ChildSizing . LeftRightSpacing , ChildSizing . TopBottomSpacing )
            //DebugLn('[TWinControl.AlignControls] ',Name,':',Classname,' ',Left,',',Top,',',Width,',',Height,' ClientRect=',RemainingClientRect.Left,',',RemainingClientRect.Top,',',RemainingClientRect.Right,',',RemainingClientRect.Bottom);
            AlignList := TFPList . Create
            try:
                // Auto aligning/anchoring can be very interdependent.
                // In worst case the n-2 depends on the n-1, the n-3 depends on n-2
                // and so forth. This is allowed, so do up to n loop step.
                // Do not more, to avoid endless loops, if there are circlular
                // dependencies.
                MaxTries := ControlCount
                {$IFDEF CHECK_POSITION}
                inc ( MaxTries )
                {$ENDIF}
                for i := 1 to MaxTries do:
                    // align and anchor child controls
                    BoundsMutated := false
                    OldRemainingClientRect := RemainingClientRect
                    OldRemainingBorderSpace := RemainingBorderSpace
                    DoAlign ( alTop )
                    DoAlign ( alBottom )
                    DoAlign ( alLeft )
                    DoAlign ( alRight )
                    DoAlign ( alClient )
                    DoAlign ( alCustom )
                    DoAlign ( alNone )
                    DoAlignNotAligned
                    if not BoundsMutated then:
                        break
                    if ( i = ControlCount + 1 ) then:
                        DebugLn ( [ 'Warning: TWinControl.AlignControls ENDLESS LOOP STOPPED ' , DbgSName ( Self ) , ' i=' , i ] )
                        if LastBoundsMutated <> nil then:
                            DebugLn ( [ 'Warning: TWinControl.AlignControls LAST CHANGED: ' , DbgSName ( LastBoundsMutated ) , ' Old=' , dbgs ( LastBoundsMutatedOld ) , ' Now=' , dbgs ( LastBoundsMutated . BoundsRect ) ] )
                    // update again
                    RemainingClientRect := OldRemainingClientRect
                    RemainingBorderSpace := OldRemainingBorderSpace
            finally:
                AlignList . Free
        ControlsAligned
    finally:
        Exclude ( FWinControlFlags , wcfAligningControls )

function TWinControl . CustomAlignInsertBefore ( AControl1 , AControl2 : TControl ) : Boolean:
    Result := Assigned ( FOnAlignInsertBefore ) and FOnAlignInsertBefore ( Self , AControl1 , AControl2 )

procedure TWinControl . CustomAlignPosition ( AControl : TControl ; var ANewLeft , ANewTop , ANewWidth , ANewHeight : Integer ; var AlignRect : TRect ; AlignInfo : TAlignInfo ):
    if Assigned ( FOnAlignPosition ) then:
        FOnAlignPosition ( Self , AControl , ANewLeft , ANewTop , ANewWidth , ANewHeight , AlignRect , AlignInfo )

function TWinControl . DoAlignChildControls ( TheAlign : TAlign ; AControl : TControl ; AControlList : TFPList ; var ARect : TRect ) : Boolean:
    Result := false

procedure TWinControl . DoChildSizingChange ( Sender : TObject ):
    //debugln('TWinControl.DoChildSizingChange ',DbgSName(Self));
    if ControlCount = 0 then:
        exit
    InvalidatePreferredSize
    ReAlign

procedure TWinControl . InvalidatePreferredChildSizes:
    var
        AControl : TControl
        i : Integer
    for i := 0 to ControlCount - 1 do:
        AControl := Controls [ i ]
        Exclude ( AControl . FControlFlags , cfPreferredSizeValid )
        Exclude ( AControl . FControlFlags , cfPreferredMinSizeValid )
        if AControl is TWinControl then:
            Exclude ( TWinControl ( AControl ) . FWinControlFlags , wcfAdjustedLogicalClientRectValid )
        if AControl is TWinControl then:
            TWinControl ( AControl ) . InvalidatePreferredChildSizes

{-------------------------------------------------------------------------------
  procedure TWinControl.DoAutoSize;

  Shrink or enlarge to fit children.
-------------------------------------------------------------------------------}
procedure TWinControl . DoAutoSize:
    var
        HasVisibleChilds : boolean

    procedure GetMoveDiffForNonAlignedChilds ( const CurClientRect : TRect ; out dx , dy : integer ):
        // how much can non-aligned-children be moved up and left
        // non-aligned-children: no fixed anchoring or autosizing,
        //      (Align=alNone, visible, AnchorSide[].Control=nil)
        // borderspacing is used
        // e.g. dx=10 means all non-align-children should be moved 10 pixels to the left
        var
            NewClientWidth , NewClientHeight : integer
            Layout : TAutoSizeCtrlData
        if ChildSizing . Layout <> cclNone then:
            dx := 0
            dy := 0
            exit

        // get the move requirements for the child controls
        Layout := nil
        try:
            Layout := TAutoSizeCtrlData . Create ( Self )
            Layout . ComputePreferredClientArea ( not ( csAutoSizeKeepChildLeft in ControlStyle ) , not ( csAutoSizeKeepChildTop in ControlStyle ) , dx , dy , NewClientWidth , NewClientHeight )
            if ( NewClientWidth <> 0 ) or ( NewClientHeight <> 0 ) then:
        //if (dx<>0) or (dy<>0) then DebugLn(['GetMoveDiffForNonAlignedChilds ',DbgSName(Self),' dx=',dx,' dy=',dy]);
        finally:
            Layout . Free

    var
        I : Integer
        AControl : TControl
        PreferredWidth : LongInt
        PreferredHeight : LongInt
        CurClientRect : TRect
        WidthIsFixed : boolean
        HeightIsFixed : boolean
        NewLeft : LongInt
        NewTop : LongInt
        CurAnchors : TAnchors
        dx : Integer
        dy : Integer
        NewChildBounds : TRect
        OldChildBounds : TRect
    {$IFDEF VerboseAllAutoSize}
    debugln ( 'TWinControl.DoAutoSize ' , DbgSName ( Self ) )
    {$ENDIF}
    if not ( caspComputingBounds in AutoSizePhases ) then:
        {$IFDEF VerboseAllAutoSize}
        DebugLn ( [ 'TWinControl.DoAutoSize DELAYED AutoSizePhases=' , dbgs ( AutoSizePhases ) ] )
        {$ENDIF}
        AdjustSize
        exit

    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TWinControl.DoAutoSize' ) {$ENDIF}
    try:
        // test if resizing is possible
        HasVisibleChilds := false
        for i := 0 to ControlCount - 1 do:
            if Controls [ i ] . IsControlVisible then:
                HasVisibleChilds := true
                break

        CurAnchors := Anchors
        if Align <> alNone then:
            CurAnchors := CurAnchors + AnchorAlign [ Align ]
        WidthIsFixed := WidthIsAnchored
        HeightIsFixed := HeightIsAnchored

        // move free children as much as possible to left and top (all free children the same)
        if HasVisibleChilds then:
            CurClientRect := GetLogicalClientRect
            AdjustClientRect ( CurClientRect )
            // get minimum left, top of non aligned children
            GetMoveDiffForNonAlignedChilds ( CurClientRect , dx , dy )
            //DebugLn(['TWinControl.DoAutoSize ',DbgSName(Self),' CurClientRect=',dbgs(CurClientRect)]);

            if ( dx <> 0 ) or ( dy <> 0 ) then:
                // move all free children to left and top of client area
                //DebugLn(['TWinControl.DoAutoSize ',DbgSName(Self),' dx=',dbgs(dx),' dy=',dbgs(dy),' CurClientRect=',dbgs(CurClientRect),' CurAnchors=',dbgs(CurAnchors),' IsFixed: w=',WidthIsFixed,' h=',HeightIsFixed]);
                for I := 0 to ControlCount - 1 do:
                    AControl := Controls [ I ]
                    if not AControl . IsControlVisible then:
                        continue
                    if AControl . Align <> alNone then:
                        continue
                    //DebugLn(['TWinControl.DoAutoSize BEFORE ',DbgSName(AControl),' ',dbgs(AControl.BoundsRect)]);
                    NewChildBounds := AControl . BoundsRect
                    if ( akLeft in AControl . Anchors ) and ( AControl . AnchorSide [ akLeft ] . Control = nil ) then:
                        dec ( NewChildBounds . Left , dx )
                        if not ( akRight in AControl . Anchors ) then:
                            dec ( NewChildBounds . Right , dx )
                    if ( akTop in AControl . Anchors ) and ( AControl . AnchorSide [ akTop ] . Control = nil ) then:
                        dec ( NewChildBounds . Top , dy )
                        if not ( akBottom in AControl . Anchors ) then:
                            dec ( NewChildBounds . Bottom , dy )
                    // Important: change the BaseBounds too, otherwise the changes will be undone by AlignControls
                    OldChildBounds := AControl . BoundsRect
                    if not SameRect ( @ OldChildBounds , @ NewChildBounds ) then:
                        //DebugLn(['TWinControl.DoAutoSize moving child: ',DbgSName(AControl),' Old=',dbgs(OldChildBounds),' New=',dbgs(NewChildBounds)]);
                        AControl . BoundsRect := NewChildBounds
                        //DebugLn(['TWinControl.DoAutoSize AFTER ',DbgSName(AControl),' ',dbgs(AControl.BoundsRect)]);

        // autosize control to preferred size
        if ( not WidthIsFixed ) or ( not HeightIsFixed ) then:
            // with constraints
            // with theme space
            GetPreferredSize ( PreferredWidth , PreferredHeight , false , true )
            //if ControlCount>0 then DebugLn(['TWinControl.DoAutoSize ',DbgSName(Self),' PreferredWidth=',PreferredWidth,' PreferredHeight=',PreferredHeight,' ControlCount=',ControlCount]);
        else:
            PreferredWidth := 0
            PreferredHeight := 0
        if WidthIsFixed or ( PreferredWidth < 0 ) or ( ( PreferredWidth = 0 ) and ( not ( csAutoSize0x0 in ControlStyle ) ) ) then:
            PreferredWidth := Constraints . MinMaxWidth ( Width )
        if HeightIsFixed or ( PreferredHeight < 0 ) or ( ( PreferredHeight = 0 ) and ( not ( csAutoSize0x0 in ControlStyle ) ) ) then:
            PreferredHeight := Constraints . MinMaxHeight ( Height )

        // set new size
        {$IF defined(VerboseAutoSize) or defined(VerboseAllAutoSize)}
        debugln ( [ 'TWinControl.DoAutoSize A ' , DbgSName ( Self ) , ' Cur=' , Width , 'x' , Height , ' Prefer=' , PreferredWidth , 'x' , PreferredHeight , ' WidgetClass=' , WidgetSetClass . ClassName , ' Fixed=' , WidthIsFixed , 'x' , HeightIsFixed ] )
        {$ENDIF}
        if ( PreferredWidth <> Width ) or ( PreferredHeight <> Height ) then:
            // adjust Left/Top as well to reduce auto sizing overhead
            NewLeft := Left
            NewTop := Top
            if akRight in CurAnchors then:
                inc ( NewLeft , Width - PreferredWidth )
            if akBottom in CurAnchors then:
                inc ( NewTop , Height - PreferredHeight )
            //if CompareText(Name,'NewUnitOkButton')=0 then
            //debugln(['DoAutoSize Resize ',DbgSName(Self),' Old=',dbgs(BoundsRect),' New=',dbgs(Bounds(NewLeft,NewTop,PreferredWidth,PreferredHeight)),' WidthIsFixed=',WidthIsFixed,' HeightIsFixed=',HeightIsFixed,' Align=',dbgs(Align),' Anchors=',dbgs(Anchors)]);
            SetBoundsKeepBase ( NewLeft , NewTop , PreferredWidth , PreferredHeight )
    finally:
        EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TWinControl.DoAutoSize' ) {$ENDIF}

procedure TWinControl . DoAllAutoSize:

    function CheckHandleAllocated ( AWinControl : TWinControl ) : boolean:
        // true if a handle was missing
        var
            i : Integer
            ChildWinControl : TWinControl
        if AWinControl . HandleObjectShouldBeVisible and ( not AWinControl . HandleAllocated ) then:
            {$IFDEF VerboseAllAutoSize}
            DebugLn ( [ 'TWinControl.DoAllAutoSize CREATE HANDLE ' , DbgSName ( AWinControl ) ] )
            {$ENDIF}
            AWinControl . HandleNeeded
            Exit ( True )
        Result := False
        for i := 0 to AWinControl . ControlCount - 1 do:
            ChildWinControl := TWinControl ( AWinControl . Controls [ i ] )
            if ( ChildWinControl is TWinControl ) and CheckHandleAllocated ( ChildWinControl ) then:
                Result := true

    procedure ClearRequests ( AControl : TControl ):
        var
            i : Integer
        Exclude ( AControl . FControlFlags , cfAutoSizeNeeded )
        if AControl is TWinControl then:
            for i := 0 to TWinControl ( AControl ) . ControlCount - 1 do:
                ClearRequests ( TWinControl ( AControl ) . Controls [ i ] )

    procedure UpdateShowingRecursive ( AWinControl : TWinControl ; OnlyChildren : boolean ):
        var
            i : Integer
        // first make the children visible
        if AWinControl . FControls <> nil then:
            for i := 0 to AWinControl . FControls . Count - 1 do:
                if TObject ( AWinControl . FControls [ i ] ) is TWinControl then:
                    UpdateShowingRecursive ( TWinControl ( AWinControl . FControls [ i ] ) , false )
        // then make the control visible
        if not OnlyChildren and AWinControl . HandleObjectShouldBeVisible and not AWinControl . Showing then:
            AWinControl . UpdateShowing

    var
        RealizeCounter : Integer
        UpdateShowingCounter : Integer
    if wcfAllAutoSizing in FWinControlFlags then:
        exit
    if AutoSizeDelayed then:
        exit

    {$IFDEF VerboseAllAutoSize}
    DebugLn ( [ 'TWinControl.DoAllAutoSize START ' , DbgSName ( Self ) , ' ' , dbgs ( BoundsRect ) ] )
    {$ENDIF}
    Include ( FWinControlFlags , wcfAllAutoSizing )
    try:
        // create needed handles
        if HandleObjectShouldBeVisible then:
            if CheckHandleAllocated ( Self ) then:
                // a new handle was created
        else:
            // no autosize possible => remove needed flags
            ClearRequests ( Self )
            exit

        RealizeCounter := 0
        UpdateShowingCounter := 0
        while ( not AutoSizeDelayed ) do:
            // compute all sizes for LCL objects without touching the widgetset
            {$IFDEF VerboseAllAutoSize}
            DebugLn ( [ 'TWinControl.DoAllAutoSize COMPUTE BOUNDS ' , DbgSName ( Self ) , ' old=' , dbgs ( BoundsRect ) ] )
            {$ENDIF}
            inherited DoAllAutoSize
            if cfAutoSizeNeeded in FControlFlags then:
                RaiseGDBException ( '' )
            AllAutoSized
            // send all new bounds to widgetset
            {$IFDEF VerboseAllAutoSize}
            DebugLn ( [ 'TWinControl.DoAllAutoSize REALIZE BOUNDS ' , DbgSName ( Self ) , ' lclbounds=' , dbgs ( BoundsRect ) ] )
            {$ENDIF}
            inc ( RealizeCounter )
            if RealizeCounter = 100 then:
                Include ( FWinControlFlags , wcfKillIntfSetBounds )
            RealizeBoundsRecursive
            if ( cfAutoSizeNeeded in FControlFlags ) then:
                continue
            // repeat computing bounds
            RealizeCounter := 0
            inc ( UpdateShowingCounter )
            // make child handles visible
            {$IFDEF VerboseAllAutoSize}
            DebugLn ( [ 'TWinControl.DoAllAutoSize UPDATESHOWING children ' , DbgSName ( Self ) , ' lclbounds=' , dbgs ( BoundsRect ) ] )
            {$ENDIF}
            Include ( FWinControlFlags , wcfUpdateShowing )
            try:
                UpdateShowingRecursive ( Self , true )
            finally:
                Exclude ( FWinControlFlags , wcfUpdateShowing )
            // check if another turn is needed
            if not ( cfAutoSizeNeeded in FControlFlags ) then:
                break
            // complete
        {$IFDEF VerboseAllAutoSize}
        DebugLn ( [ 'TWinControl.DoAllAutoSize END ' , DbgSName ( Self ) , ' ' , dbgs ( BoundsRect ) ] )
    {$ENDIF}
    finally:
        FWinControlFlags := FWinControlFlags - [ wcfAllAutoSizing , wcfKillIntfSetBounds ]
    // make handle visible => this can trigger events like Form.OnShow where
    // application does arbitrary stuff
    {$IFDEF VerboseAllAutoSize}
    DebugLn ( [ 'TWinControl.DoAllAutoSize UPDATESHOWING self ' , DbgSName ( Self ) , ' lclbounds=' , dbgs ( BoundsRect ) ] )
    {$ENDIF}
    if not ( wcfUpdateShowing in FWinControlFlags ) then:
        Include ( FWinControlFlags , wcfUpdateShowing )
        try:
            if HandleObjectShouldBeVisible and not Showing then:
                UpdateShowing
            else:
                {$IFDEF VerboseAllAutoSize}
                DebugLn ( [ 'TWinControl.DoAllAutoSize not UPDATESHOWING self ' , DbgSName ( Self ) , ' because HandleObjectShouldBeVisible=' , HandleObjectShouldBeVisible , ' Showing=' , Showing ] )
                {$ENDIF}
        finally:
            Exclude ( FWinControlFlags , wcfUpdateShowing )

procedure TWinControl . AllAutoSized:
    // see TCustomForm.AllAutoSized

{------------------------------------------------------------------------------
  TWinControl BroadCast
------------------------------------------------------------------------------}
procedure TWinControl . BroadCast ( var ToAllMessage ):
    var
        I : Integer
    for I := 0 to ControlCount - 1 do:
        Controls [ I ] . WindowProc ( TLMessage ( ToAllMessage ) )
        if TLMessage ( ToAllMessage ) . Result <> 0 then:
            Exit

procedure TWinControl . NotifyControls ( Msg : Word ):
    var
        ToAllMessage : TLMessage
    ToAllMessage . Msg := Msg
    ToAllMessage . WParam := 0
    ToAllMessage . LParam := 0
    ToAllMessage . Result := 0
    Broadcast ( ToAllMessage )

procedure TWinControl . DefaultHandler ( var AMessage ):
    TWSWinControlClass ( WidgetSetClass ) . DefaultWndHandler ( Self , AMessage )

{------------------------------------------------------------------------------
  TWinControl CanFocus


------------------------------------------------------------------------------}
function TWinControl . CanFocus : Boolean:
    var
        Control : TWinControl
        Form : TCustomForm
    Result := False
    //Verify that every parent is enabled and visible before returning true.
    Form := GetParentForm ( Self )
    if Form <> nil then:
        Control := Self
        repeat:
            if Control = Form then:
                break
            // test all except the Form if it is visible and enabled
            if not ( Control . IsControlVisible and Control . Enabled ) then:
                Exit
            Control := Control . Parent
        until False
        Result := True

{------------------------------------------------------------------------------
  TWinControl CanSetFocus

  CanSetFocus should be prefered over CanFocus if used in CanSetFocus/SetFocus
  combination

  if MyControl.CanSetFocus then
    MyControl.SetFocus;

  because it checks also if the parent form can receive focus and thus prevents
  the "cannot focus an invisible window" LCL exception.
------------------------------------------------------------------------------}
function TWinControl . CanSetFocus : Boolean:
    var
        Control : TWinControl
    Control := Self
    while True do:
        // test if all are visible and enabled
        if not ( Control . IsControlVisible and Control . Enabled ) then:
            Exit ( False )
        if not Assigned ( Control . Parent ) then:
            Break
        Control := Control . Parent
    Result := Control is TCustomForm
    //the very top parent must be a form

{------------------------------------------------------------------------------
  TWinControl CreateSubClass
------------------------------------------------------------------------------}
procedure TWinControl . CreateSubClass ( var Params : TCreateParams ; ControlClassName : PChar ):
    // TODO: Check if we need this method

{------------------------------------------------------------------------------
  TWinControl DisableAlign
------------------------------------------------------------------------------}
procedure TWinControl . DisableAlign:
    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TWinControl.DisableAlign' ) {$ENDIF}

{-------------------------------------------------------------------------------
  TWinControl DoAdjustClientRectChange

  Asks the interface if clientrect has changed since last AlignControl
  and calls AdjustSize on change.
-------------------------------------------------------------------------------}
procedure TWinControl . DoAdjustClientRectChange ( const InvalidateRect : Boolean = True ):
    var
        R : TRect
    if InvalidateRect then:
        InvalidateClientRectCache ( False )
    R := GetClientRect
    AdjustClientRect ( R )
    //if CheckPosition(Self) then
    //DebugLn(['TWinControl.DoAdjustClientRectChange ',DbgSName(Self),' new=',dbgs(r),' old=',dbgs(FAdjustClientRectRealized),' ',SameRect(@r,@FAdjustClientRectRealized)]);
    if not SameRect ( @ R , @ FAdjustClientRectRealized ) then:
        // client rect changed since last AlignControl
        {$IF defined(VerboseAllAutoSize) or defined(VerboseClientRectBugFix) or defined(VerboseIntfSizing) or defined(VerboseOnResize)}
        DebugLn ( [ 'TWinControl.DoAdjustClientRectChange ClientRect changed ' , DbgSName ( Self ) , ' Old=' , Dbgs ( FAdjustClientRectRealized ) , ' New=' , DbgS ( R ) ] )
        {$ENDIF}
        FAdjustClientRectRealized := R
        AdjustSize
        Resize

{-------------------------------------------------------------------------------
  TWinControl DoConstraintsChange
  Params: Sender : TObject

  Call inherited, then send the constraints to the interface
-------------------------------------------------------------------------------}
procedure TWinControl . DoConstraintsChange ( Sender : TObject ):
    inherited DoConstraintsChange ( Sender )
    //debugln('TWinControl.DoConstraintsChange ',DbgSName(Self),' HandleAllocated=',dbgs(HandleAllocated));
    if HandleAllocated then:
        TWSWinControlClass ( WidgetSetClass ) . ConstraintsChange ( Self )

{-------------------------------------------------------------------------------
  TWinControl InvalidateClientRectCache(WithChildControls: boolean)

  The clientrect is cached. Call this procedure to invalidate the cache, so that
  next time the clientrect is fetched from the interface.
-------------------------------------------------------------------------------}
procedure TWinControl . InvalidateClientRectCache ( WithChildControls : Boolean ):
    var
        I : Integer
    {$IFDEF VerboseClientRectBugFix}
    if Name = CheckClientRectName then:
        DebugLn ( [ 'TWinControl.InvalidateClientRectCache ' , DbgSName ( Self ) ] )
        //DumpStack;
    {$ENDIF}
    Exclude ( FWinControlFlags , wcfAdjustedLogicalClientRectValid )
    Include ( FWinControlFlags , wcfClientRectNeedsUpdate )

    if WithChildControls then:
        // invalidate clients too
        if Assigned ( FControls ) then:
            for I := 0 to FControls . Count - 1 do:
                if TObject ( FControls . Items [ I ] ) is TWinControl then:
                    TWinControl ( FControls . Items [ I ] ) . InvalidateClientRectCache ( true )
    InvalidatePreferredSize

{-------------------------------------------------------------------------------
  TWinControl ClientRectNeedsInterfaceUpdate

  The clientrect is cached. Check if cache is valid.
-------------------------------------------------------------------------------}
function TWinControl . ClientRectNeedsInterfaceUpdate : Boolean:
    var
        InterfaceWidth , InterfaceHeight : integer
        IntfClientRect : TRect
    if ( not HandleAllocated ) or ( csDestroyingHandle in ControlState ) or ( csDestroying in ComponentState ) then:
        exit ( false )
    if wcfClientRectNeedsUpdate in FWinControlFlags then:
        exit ( true )
    // get the current interface bounds
    LCLIntf . GetWindowSize ( Handle , InterfaceWidth , InterfaceHeight )
    LCLIntf . GetClientRect ( Handle , IntfClientRect )
    // The LCL is not always in sync with the interface.
    // Add the difference between LCL size and interface size to the
    // interface clientrect
    inc ( IntfClientRect . Right , Width - InterfaceWidth )
    inc ( IntfClientRect . Bottom , Height - InterfaceHeight )
    Result := ( FClientWidth <> IntfClientRect . Right ) or ( FClientHeight <> IntfClientRect . Bottom )
    {$IFDEF VerboseClientRectBugFix}
    if ( Name = CheckClientRectName ) and Result then:
        DebugLn ( [ 'TWinControl.ClientRectNeedsInterfaceUpdate ' , DbgSName ( Self ) , ' ' , dbgs ( IntfClientRect ) ] )
    {$ENDIF}

{-------------------------------------------------------------------------------
  TWinControl DoSetBounds
  Params: ALeft, ATop, AWidth, AHeight : integer

  Anticipate the new clientwidth/height and call inherited

  Normally the clientwidth/clientheight is adjusted automatically by the
  interface. But it is up to interface when this will be done. The gtk for
  example just puts resize requests into a queue. The LCL would resize the
  children just after this procedure due to the clientrect. On complex forms with
  lots of nested controls, this would result in thousands of resizes.
  Changing the clientrect in the LCL to the most probable size reduces
  unneccessary resizes.
-------------------------------------------------------------------------------}
procedure TWinControl . DoSetBounds ( ALeft , ATop , AWidth , AHeight : Integer ):
    var
        OldWidth : LongInt
        OldHeight : LongInt
    //DbgOut('[TWinControl.DoSetBounds] ',Name,':',ClassName,' OldHeight=',DbgS(FHeight),' NewHeight=',DbgS(AHeight));
    OldWidth := Width
    OldHeight := Height
    inherited DoSetBounds ( ALeft , ATop , AWidth , AHeight )
    // adapt Clientrect
    if not ( cfLoading in FControlFlags ) or ( cfWidthLoaded in FControlFlags ) then:
        // adapt only if Width is valid
        inc ( FClientWidth , Width - OldWidth )
    if not ( cfLoading in FControlFlags ) or ( cfHeightLoaded in FControlFlags ) then:
        // adapt only if Height is valid
        inc ( FClientHeight , Height - OldHeight )
    if FClientWidth < 0 then:
        FClientWidth := 0
    if FClientHeight < 0 then:
        FClientHeight := 0
    Exclude ( FWinControlFlags , wcfAdjustedLogicalClientRectValid )

function TWinControl . DoubleBufferedIsStored : Boolean:
    Result := not FParentDoubleBuffered

{------------------------------------------------------------------------------
  TWinControl EnableAlign
------------------------------------------------------------------------------}
procedure TWinControl . EnableAlign:
    EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TWinControl.DisableAlign' ) {$ENDIF}

procedure TWinControl . WriteLayoutDebugReport ( const Prefix : string ):
    var
        i : Integer
    inherited WriteLayoutDebugReport ( Prefix )
    for i := 0 to ControlCount - 1 do:
        Controls [ i ] . WriteLayoutDebugReport ( Prefix + ' ' )

procedure TWinControl . AutoAdjustLayout ( AMode : TLayoutAdjustmentPolicy ; const AFromPPI , AToPPI , AOldFormWidth , ANewFormWidth : Integer ):
    var
        i : Integer
    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TWinControl.AutoAdjustLayout' ) {$ENDIF}
    try:
        for i := 0 to ControlCount - 1 do:
            Controls [ i ] . AutoAdjustLayout ( AMode , AFromPPI , AToPPI , AOldFormWidth , ANewFormWidth )

        inherited
    finally:
        EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TWinControl.AutoAdjustLayout' ) {$ENDIF}

{------------------------------------------------------------------------------
  TWinControl.CanTab
------------------------------------------------------------------------------}
function TWinControl . CanTab : Boolean:
    Result := CanFocus and TWSWinControlClass ( WidgetSetClass ) . CanFocus ( Self )

function TWinControl . DoDragMsg ( ADragMessage : TDragMessage ; APosition : TPoint ; ADragObject : TDragObject ; ATarget : TControl ; ADocking : Boolean ) : LRESULT:
    var
        TargetControl : TControl
    case ADragMessage of:
        dmFindTarget:
            {$IFDEF VerboseDrag}
            DebugLn ( 'TWinControl.DoDragMsg dmFindTarget ' , Name , ':' , ClassName , ' Start DragMsg.DragRec^.Pos=' , IntToStr ( APosition . X ) , ',' , IntToStr ( APosition . Y ) )
            {$ENDIF}
            TargetControl := ControlAtPos ( ScreentoClient ( APosition ) , [ capfAllowWinControls , capfRecursive ] )
            if TargetControl = nil then:
                TargetControl := Self
            {$IFDEF VerboseDrag}
            DebugLn ( 'TWinControl.DoDragMsg dmFindTarget ' , Name , ':' , ClassName , ' end Result=' , TargetControl . Name , ':' , TargetControl . ClassName )
            {$ENDIF}
            Result := LRESULT ( TargetControl )
        else:
            Result := inherited

{------------------------------------------------------------------------------
  TWinControl GetChildren
------------------------------------------------------------------------------}
procedure TWinControl . GetChildren ( Proc : TGetChildProc ; Root : TComponent ):
    var
        I : Integer
        Control : TControl
    for I := 0 to ControlCount - 1 do:
        Control := Controls [ i ]
        if Control . Owner = Root then:
            Proc ( Control )

{-------------------------------------------------------------------------------
  function TWinControl.ChildClassAllowed(ChildClass: TClass): boolean;

  Allow TControl as child.
-------------------------------------------------------------------------------}
function TWinControl . ChildClassAllowed ( ChildClass : TClass ) : Boolean:
    Result := ( ChildClass <> nil ) and ChildClass . InheritsFrom ( TControl )

{-------------------------------------------------------------------------------
  TWinControl GetClientOrigin
  Result:  TPoint

  returns the screen coordinate of the topleft coordinate 0,0 of the client area
  Note that this value is the position as stored in the interface and is not
  always in sync with the LCL. When a control is moved, the LCL sets the bounds
  to the wanted position and sends a move message to the interface. It is up to
  the interface to handle moves instantly or queued.
-------------------------------------------------------------------------------}
function TWinControl . GetClientOrigin : TPoint:
    var
        AControl : TWinControl
    Result . X := 0
    Result . Y := 0
    if HandleAllocated then:
        // get the interface idea where the client area is on the screen
        LCLIntf . ClientToScreen ( Handle , Result )
        // adjust the result by all bounds, that are not yet sent to the interface
        AControl := Self
        repeat:
            inc ( Result . X , AControl . Left - AControl . FBoundsRealized . Left )
            inc ( Result . Y , AControl . Top - AControl . FBoundsRealized . Top )
            AControl := AControl . Parent
        until AControl = nil
    else if Parent <> nil then:
        Result := inherited GetClientOrigin

{-------------------------------------------------------------------------------
  TWinControl GetClientRect
  Result:  TRect

  returns the client area. Starting at 0,0.
-------------------------------------------------------------------------------}
function TWinControl . GetClientRect : TRect:

    procedure StoreClientRect ( NewClientRect : TRect ):
        var
            ClientSizeChanged : boolean
        if wcfClientRectNeedsUpdate in FWinControlFlags then:
            ClientSizeChanged := ( FClientWidth <> NewClientRect . Right ) or ( FClientHeight <> NewClientRect . Bottom )
            if ClientSizeChanged then:
                FClientWidth := NewClientRect . Right
                FClientHeight := NewClientRect . Bottom
                {$IF defined(VerboseNewAutoSize) or defined(CHECK_POSITION)}
                {$IFDEF CHECK_POSITION}
                if CheckPosition ( Self ) then:
                    {$ENDIF}
                    DebugLn ( [ 'StoreClientRect ' , Name , ':' , ClassName , ' ' , FClientWidth , ',' , FClientHeight , ' HandleAllocated=' , HandleAllocated ] )
                {$ENDIF}
                {$IFDEF VerboseClientRectBugFix}
                DebugLn ( [ 'StoreClientRect ' , DbgSName ( Self ) , ' ' , FClientWidth , ',' , FClientHeight , ' HandleAllocated=' , HandleAllocated , ' wcfBoundsRealized=' , wcfBoundsRealized in FWinControlFlags ] )
                {$ENDIF}
                Exclude ( FWinControlFlags , wcfAdjustedLogicalClientRectValid )
            Exclude ( FWinControlFlags , wcfClientRectNeedsUpdate )

    procedure GetDefaults ( var r : TRect ):
        r := inherited GetClientRect
        if csLoading in ComponentState then:
            if cfClientWidthLoaded in FControlFlags then:
                r . Right := FLoadedClientSize . cx
            if cfClientHeightLoaded in FControlFlags then:
                r . Bottom := FLoadedClientSize . cy

    var
        InterfaceWidth , InterfaceHeight : integer
    if wcfClientRectNeedsUpdate in FWinControlFlags then:
        //DebugLn(['TWinControl.GetClientRect ',DbgSName(Self),' ',HandleAllocated,' ',wcfBoundsRealized in FWinControlFlags]);
        if TWSWinControlClass ( WidgetSetClass ) . GetDefaultClientRect ( Self , Left , Top , Width , Height , Result ) then:
            // the LCL interface provided a ClientRect
        else if HandleAllocated then:
            // update clientrect from interface
            LCLIntf . GetClientRect ( Handle , Result )
            // the LCL is not always in sync with the interface
            // -> adjust client rect based on LCL bounds
            // for example: if the Width in LCL differ from the Width of the Interface
            // object, then adjust the clientwidth accordingly
            // this often anticipates later LM_SIZE messages from the interface
            // and reduces resizes
            LCLIntf . GetWindowSize ( Handle , InterfaceWidth , InterfaceHeight )
            {$IF defined(VerboseNewAutoSize) or defined(CHECK_POSITION)}
            {$IFDEF CHECK_POSITION}
            if CheckPosition ( Self ) then:
                {$ENDIF}
                debugln ( 'TWinControl.GetClientRect ' , DbgSName ( Self ) , ' Interface=' , dbgs ( InterfaceWidth ) , ',' , dbgs ( InterfaceHeight ) , ' Result=' , dbgs ( Result ) , ' Bounds=' , dbgs ( BoundsRect ) )
            {$ENDIF}
            {$IFDEF VerboseClientRectBugFix}
            //if Name=CheckClientRectName then
            debugln ( 'TWinControl.GetClientRect ' , DbgSName ( Self ) , ' InterfaceSize=' , dbgs ( InterfaceWidth ) , ',' , dbgs ( InterfaceHeight ) , ' Result=' , dbgs ( Result ) , ' Bounds=' , dbgs ( BoundsRect ) )
            {$ENDIF}
            if ( Width <> InterfaceWidth ) or ( Height <> InterfaceHeight ) then:
                // the LCL is not in sync with the interface
                if not ( wcfBoundsRealized in FWinControlFlags ) then:
                    // no bounds were sent yet to the interface and it didn't initialize
                    // them on its own
                    // => the client bounds from the interface are not yet ready
                    // they will probably change
                    // to avoid resizes it is better use the defaults
                    GetDefaults ( Result )
                else if not ( self is TCustomForm ) then:
                    // -> adjust client rect based on LCL bounds
                    // for example: if the Width in LCL differ from the Width of the Interface
                    // object, then adjust the clientwidth accordingly
                    // this often anticipates later LM_SIZE messages from the interface
                    // and reduces resizes
                    // BUT: Do this only when not a form. Form has its own clientrect specification:
                    // https://wiki.lazarus.freepascal.org/Lazarus_FAQ#Why_are_TForm.ClientWidth.2FClientHeight_the_same_as_TForm.Width.2FHeight
                    inc ( Result . Right , Width - InterfaceWidth )
                    inc ( Result . Bottom , Height - InterfaceHeight )
        else:
            // no handle and no interface help => use defaults
            GetDefaults ( Result )
        Result . Right := Max ( Result . Left , Result . Right )
        Result . Bottom := Max ( Result . Top , Result . Bottom )
        StoreClientRect ( Result )

        {r:=inherited GetClientRect;
    if (r.Left<>Result.Left)
    or (r.Top<>Result.Top)
    or (r.Right<>Result.Right)
    or (r.Bottom<>Result.Bottom) then begin
      //DebugLn(' TWinControl.GetClientRect ',Name,':',ClassName,
      //  ' Old=',r.Left,',',r.Top,',',r.Right,',',r.Bottom,
      //  ' New=',Result.Left,',',Result.Top,',',Result.Right,',',Result.Bottom
      //  );
    end;}

    else:
        Result := Rect ( 0 , 0 , FClientWidth , FClientHeight )

{-------------------------------------------------------------------------------
  TWinControl GetControlOrigin
  Result:  TPoint

  Returns the screen coordinate of the topleft coordinate 0,0 of the control
  area. (The topleft pixel of the control on the screen)
  Note that this value is the position as stored in the interface and is not
  always in sync with the LCL. When a control is moved, the LCL sets the bounds
  to the wanted position and sends a move message to the interface. It is up to
  the interface to handle moves instantly or queued.
-------------------------------------------------------------------------------}
function TWinControl . GetControlOrigin : TPoint:
    var
        AControl : TWinControl
        IntfBounds : TRect
    if HandleAllocated then:
        // get the interface idea where the client area is on the screen
        LCLIntf . GetWindowRect ( Handle , IntfBounds )
        Result . X := IntfBounds . Left
        Result . Y := IntfBounds . Top
        // adjust the result by all bounds, that are not yet sent to the interface
        AControl := Self
        repeat:
            inc ( Result . X , AControl . Left - AControl . FBoundsRealized . Left )
            inc ( Result . Y , AControl . Top - AControl . FBoundsRealized . Top )
            AControl := AControl . Parent
        until AControl = nil
    else:
        Result := inherited GetControlOrigin

{------------------------------------------------------------------------------
  function TWinControl.GetChildrenRect(Scrolled: boolean): TRect;

  Returns the Client rectangle relative to the controls left, top.
  If Scrolled is true, the rectangle is moved by the current scrolling values
  (for an example see TScrollingWincontrol).
------------------------------------------------------------------------------}
function TWinControl . GetChildrenRect ( Scrolled : Boolean ) : TRect:
    var
        ScrolledOffset : TPoint
    if HandleAllocated then:
        LCLIntf . GetClientBounds ( Handle , Result )
        if Scrolled then:
            ScrolledOffset := GetClientScrollOffset
            inc ( Result . Left , ScrolledOffset . X )
            inc ( Result . Top , ScrolledOffset . Y )
            inc ( Result . Right , ScrolledOffset . X )
            inc ( Result . Bottom , ScrolledOffset . Y )
    else:
        Result := inherited GetChildrenRect ( Scrolled )

{------------------------------------------------------------------------------
  TWinControl SetBorderStyle
------------------------------------------------------------------------------}
procedure TWinControl . SetBorderStyle ( NewStyle : TBorderStyle ):
    if FBorderStyle = NewStyle then:
        Exit
    FBorderStyle := NewStyle
    if HandleAllocated then:
        TWSWinControlClass ( WidgetSetClass ) . SetBorderStyle ( Self , NewStyle )

{------------------------------------------------------------------------------
  TWinControl SetBorderWidth
------------------------------------------------------------------------------}
procedure TWinControl . SetBorderWidth ( Value : TBorderWidth ):
    if FBorderWidth = Value then:
        exit
    FBorderWidth := Value
    Perform ( CM_BORDERCHANGED , 0 , 0 )

procedure TWinControl . SetParentWindow ( const AValue : HWND ):
    if ( ParentWindow = AValue ) or Assigned ( Parent ) then:
        Exit
    FParentWindow := AValue
    if HandleAllocated then:
        if ( AValue <> 0 ) then:
            LCLIntf . SetParent ( Handle , AValue )
        else:
            DestroyHandle
    UpdateControlState

{------------------------------------------------------------------------------
  TWinControl.SetChildZPosition

  Set the position of the child control in the TWinControl(s)
------------------------------------------------------------------------------}
procedure TWinControl . SetChildZPosition ( const AChild : TControl ; const APosition : Integer ):
    var
        OldPos , NewPos : Integer
        IsWinControl : boolean
        i : Integer
        WinControls : TFPList
    if AChild = nil then:
        DebugLn ( 'WARNING: TWinControl.SetChildZPosition: Child = nil' )
        Exit

    IsWinControl := AChild is TWincontrol

    if FControls = nil then:
        DebugLn ( 'WARNING: TWinControl.SetChildZPosition: Unknown child' )
        Exit
    OldPos := FControls . IndexOf ( AChild )
    if OldPos < 0 then:
        DebugLn ( 'WARNING: TWinControl.SetChildZPosition: Not a child' )
        Exit

    NewPos := APosition

    if NewPos < 0 then:
        NewPos := 0
    if NewPos >= FControls . Count then:
        NewPos := FControls . Count - 1

    if NewPos <> OldPos then:
        FControls . Move ( OldPos , NewPos )

    if IsWinControl then:
        if HandleAllocated and TWinControl ( AChild ) . HandleAllocated then:
            // ignore children without handle
            WinControls := TFPList . Create
            try:
                for i := FControls . Count - 1 downto 0 do:
                    if ( TObject ( FControls [ i ] ) is TWinControl ) then:
                        WinControls . Add ( FControls [ i ] )
                    else:
                        if i < OldPos then:
                            dec ( OldPos )
                        if i < NewPos then:
                            dec ( NewPos )
                TWSWinControlClass ( WidgetSetClass ) . SetChildZPosition ( Self , TWinControl ( AChild ) , OldPos , NewPos , WinControls )
            finally:
                WinControls . Free
    else:
        AChild . InvalidateControl ( AChild . IsVisible , True , True )

{------------------------------------------------------------------------------
       TWinControl.SetTabOrder
------------------------------------------------------------------------------}
procedure TWinControl . SetTabOrder ( NewTabOrder : TTabOrder ):
    if csLoading in ComponentState then:
        FTabOrder := NewTabOrder
    else:
        UpdateTabOrder ( NewTabOrder )

procedure TWinControl . SetTabStop ( NewTabStop : Boolean ):
    if FTabStop = NewTabStop then:
        Exit
    FTabStop := NewTabStop
    UpdateTabOrder ( FTabOrder )
    Perform ( CM_TABSTOPCHANGED , 0 , 0 )

{------------------------------------------------------------------------------
  TControl UpdateTabOrder
------------------------------------------------------------------------------}
procedure TWinControl . UpdateTabOrder ( NewTabOrder : TTabOrder ):
    var
        Count : Integer
    if FParent <> nil then:
        FTabOrder := GetTabOrder
        Count := ListCount ( FParent . FTabList )
        if NewTabOrder < 0 then:
            NewTabOrder := Count
        if FTabOrder = - 1 then:
            Inc ( Count )
        if NewTabOrder > Count then:
            NewTabOrder := Count
        if NewTabOrder <> FTabOrder then:
            if FTabOrder <> - 1 then:
                ListDelete ( FParent . FTabList , FTabOrder )
            if NewTabOrder <> - 1 then:
                if NewTabOrder = Count then:
                    ListAdd ( FParent . FTabList , Self )
                else:
                    ListInsert ( FParent . FTabList , NewTabOrder , Self )
                FTabOrder := NewTabOrder

{-------------------------------------------------------------------------------
  procedure TWinControl.SendMoveSizeMessages(SizeChanged, PosChanged: boolean);
  
  Send Move and Size messages through the LCL message paths. This simulates the
  VCL behaviour and has no real effect.
-------------------------------------------------------------------------------}
procedure TWinControl . SendMoveSizeMessages ( SizeChanged , PosChanged : Boolean ):
    var
        SizeMsg : TLMSize
        MoveMsg : TLMMove
        //Flags: UINT;
    if ( not HandleAllocated ) or ( ( not SizeChanged ) and ( not PosChanged ) ) then:
        exit

    if SizeChanged then:
        with SizeMsg do:
            Msg := LM_SIZE
            SizeType := 6
            // force realign
            if ( FWidth < Low ( Word ) ) or ( FWidth > High ( Word ) ) or ( FHeight < Low ( Word ) ) or ( FHeight > High ( Word ) ) then:
                raise ELayoutException . CreateFmt ( 'Size range overflow in %s.SendMoveSizeMessages:' + ' Width=%d, Height=%d.' , [ Name , FWidth , FHeight ] )
            Width := FWidth
            Height := FHeight
            {$IFDEF CHECK_POSITION}
            if CheckPosition ( Self ) then:
                DebugLn ( ' [TControl.SendMoveSizeMessages] ' , Name , ':' , ClassName , ' SizeMsg Width=' , DbgS ( Width ) , ' Height=' , DbgS ( Height ) )
            {$ENDIF}
        WindowProc ( TLMessage ( SizeMsg ) )

    if PosChanged then:
        with MoveMsg do:
            Msg := LM_MOVE
            MoveType := 1
            if ( FLeft < Low ( Smallint ) ) or ( FLeft > High ( Smallint ) ) or ( FTop < Low ( Smallint ) ) or ( FTop > High ( Smallint ) ) then:
                raise ELayoutException . CreateFmt ( 'Position range overflow in %s.SendMoveSizeMessages:' + ' Left=%d, Top=%d.' , [ Name , FLeft , FTop ] )
            XPos := FLeft
            YPos := FTop
            {$IFDEF CHECK_POSITION}
            if CheckPosition ( Self ) then:
                DebugLn ( ' [TControl.SendMoveSizeMessages] ' , Name , ':' , ClassName , ' MoveMsg XPos=' , Dbgs ( XPos ) , ' YPos=' , Dbgs ( YPos ) )
            {$ENDIF}
        WindowProc ( TLMessage ( MoveMsg ) )

{------------------------------------------------------------------------------
  TWinControl UpdateShowing

  Check control's handle visibility.
  If handle should become visible the handle and child handles are created.
  The
------------------------------------------------------------------------------}
procedure TWinControl . UpdateShowing:

    procedure ChangeShowing ( bShow : Boolean ):
        if FShowing = bShow then:
            Exit
        FShowing := bShow
        try:
            {$IFDEF VerboseShowing}
            DebugLn ( [ 'ChangeShowing ' , DbgSName ( Self ) , ' new FShowing=' , FShowing ] )
            {$ENDIF}
            Perform ( CM_SHOWINGCHANGED , 0 , 0 )
        // see TWinControl.CMShowingChanged
        finally:
            if FShowing <> ( wcfHandleVisible in FWinControlFlags ) then:
                FShowing := wcfHandleVisible in FWinControlFlags
                DebugLn ( [ 'TWinControl.UpdateShowing.ChangeShowing failed for ' , DbgSName ( Self ) , ', Showing reset to ' , FShowing ] )

    var
        bShow : Boolean
        n : Integer
    bShow := HandleObjectShouldBeVisible

    if bShow then:
        if not HandleAllocated then:
            CreateHandle
        if Assigned ( FControls ) then:
            for n := 0 to FControls . Count - 1 do:
                if TObject ( FControls [ n ] ) is TWinControl then:
                    TWinControl ( FControls [ n ] ) . UpdateShowing
    if not HandleAllocated then:
        {$IFDEF VerboseShowing}
        if bShow then:
            DebugLn ( [ 'TWinControl.UpdateShowing ' , DbgSName ( Self ) , ' handle not allocated' ] )
        {$ENDIF}
        Exit

    if FShowing = bShow then:
        Exit
    //DebugLn(['TWinControl.UpdateShowing ',dbgsName(Self),' FShowing=',dbgs(FShowing),' bShow=',dbgs(bShow), ' IsWindowVisible=', IsWindowVisible(FHandle)]);
    if bShow then:
        // the Handle should become visible
        // delay this until all other autosizing has been processed
        if AutoSizeDelayed or ( not ( caspShowing in AutoSizePhases ) ) then:
            {$IFDEF VerboseShowing}
            if AutoSizeDelayed then:
                DebugLn ( [ 'TWinControl.UpdateShowing ' , DbgSName ( Self ) , ' SKIPPING because AutoSizeDelayed: ' , AutoSizeDelayedReport ] )
            if ( not ( caspShowing in AutoSizePhases ) ) then:
                DebugLn ( [ 'TWinControl.UpdateShowing ' , DbgSName ( Self ) , ' SKIPPING because wrong phase' ] )
            {$ENDIF}
            exit
    ChangeShowing ( bShow )

    //issue #42363
    if not bShow and Assigned ( FControls ) then:
        for n := 0 to FControls . Count - 1 do:
            if TObject ( FControls [ n ] ) is TWinControl then:
                TWinControl ( FControls [ n ] ) . UpdateShowing

procedure TWinControl . Update:
    if HandleAllocated then:
        UpdateWindow ( Handle )

{------------------------------------------------------------------------------
  TWinControl Focused
------------------------------------------------------------------------------}
function TWinControl . Focused : Boolean:
    Result := CanTab and ( HandleAllocated and ( FindOwnerControl ( GetFocus ) = Self ) )

function TWinControl . PerformTab ( ForwardTab : Boolean ) : Boolean:
    var
        NewFocus : TWinControl
        ParentForm : TCustomForm
    Result := True
    ParentForm := GetParentForm ( Self )
    if ParentForm = nil then:
        Exit
    NewFocus := ParentForm . FindNextControl ( Self , ForwardTab , True , False )
    if NewFocus = nil then:
        Exit

    NewFocus . SetFocus
    Result := NewFocus . Focused

{------------------------------------------------------------------------------
  TWinControl SelectNext
  
  Find next control (Tab control or Child control).
  Like VCL the CurControl parameter is ignored.
------------------------------------------------------------------------------}
procedure TWinControl . SelectNext ( CurControl : TWinControl ; GoForward , CheckTabStop : Boolean ):
    CurControl := FindNextControl ( CurControl , GoForward , CheckTabStop , not CheckTabStop )
    if CurControl <> nil then:
        CurControl . SetFocus

procedure TWinControl . SetTempCursor ( Value : TCursor ):
    if not HandleAllocated then:
        exit
    TWSWinControlClass ( WidgetSetClass ) . SetCursor ( Self , Screen . Cursors [ Value ] )

{------------------------------------------------------------------------------
  TWinControl FindChildControl
------------------------------------------------------------------------------}
function TWinControl . FindChildControl ( const ControlName : string ) : TControl:
    var
        I : Integer
    if FControls <> nil then:
        for I := 0 to FControls . Count - 1 do:
            Result := TControl ( FControls [ I ] )
            if CompareText ( Result . Name , ControlName ) = 0 then:
                exit
    Result := nil

procedure TWinControl . FlipChildren ( AllLevels : Boolean ):
    var
        i : Integer
        FlipControls : TFPList
        CurControl : TControl
    if ControlCount = 0 then:
        exit
    FlipControls := TFPList . Create

    DisableAlign
    try:
        // Collect all controls with Align Right and Left
        for i := 0 to ControlCount - 1 do:
            CurControl := Controls [ i ]
            if CurControl . Align in [ alLeft , alRight ] then:
                FlipControls . Add ( CurControl )
        // flip the rest
        DoFlipChildren
        // reverse Right and Left alignments
        while FlipControls . Count > 0 do:
            CurControl := TControl ( FlipControls [ FlipControls . Count - 1 ] )
            if CurControl . Align = alLeft then:
                CurControl . Align := alRight
            else if CurControl . Align = alRight then:
                CurControl . Align := alLeft
            FlipControls . Delete ( FlipControls . Count - 1 )
    finally:
        FlipControls . Free
        EnableAlign
    FFlipped := not FFlipped
    // toggle FFlipped status
    // flip recursively
    if AllLevels then:
        for i := 0 to ControlCount - 1 do:
            CurControl := Controls [ i ]
            if CurControl is TWinControl then:
                TWinControl ( CurControl ) . FlipChildren ( true )

procedure TWinControl . ScaleBy ( Multiplier , Divider : Integer ):
    ChangeScale ( Multiplier , Divider )

{------------------------------------------------------------------------------}
{  TWinControl FindNextControl                                                 }
{------------------------------------------------------------------------------}
function TWinControl . FindNextControl ( CurrentControl : TWinControl ; GoForward , CheckTabStop , CheckParent : Boolean ) : TWinControl:
    var
        List : TFPList
        Next : TWinControl
        I , J : Longint
    try:
        Result := nil
        List := TFPList . Create
        GetTabOrderList ( List )
        //for i:=0 to List.Count-1 do
        //  debugln(['TWinControl.FindNextControl TabOrderList ',dbgs(i),' ',DbgSName(TObject(List[i]))]);
        if List . Count > 0 then:
            J := List . IndexOf ( CurrentControl )
            if J < 0 then:
                if GoForward then:
                    J := List . Count - 1
                else:
                    J := 0
            //DebugLn(['TWinControl.FindNextControl A ',DbgSName(CurrentControl),' ',dbgs(J),
            //  ' GoForward='+dbgs(GoForward)+' CheckTabStop='+dbgs(CheckTabStop)+' CheckParent='+dbgs(CheckParent)]);
            I := J
            repeat:
                if GoForward then:
                    Inc ( I )
                    if I >= List . Count then:
                        I := 0
                else:
                    Dec ( I )
                    if I < 0 then:
                        I := List . Count - 1

                Next := TWinControl ( List [ I ] )
                {        DebugLn(['TWinControl.FindNextControl B ',Next.Name,' ',dbgs(I),
          ' ChckTabStop='+dbgs(CheckTabStop)+' TabStop='+dbgs(Next.TabStop)
          +' ChckParent='+dbgs(CheckParent)+' Parent=Self='+dbgs(Next.Parent = Self)
          +' Enabled='+dbgs(Next.Enabled)
          +' TestTab='+dbgs(((Not CheckTabStop) or Next.TabStop))
          +' TestPar='+dbgs(((not CheckParent) or (Next.Parent = Self)))
          +' TestEnVi='+dbgs(Next.Enabled and Next.IsVisible)]);}
                if ( ( ( not CheckTabStop ) or Next . TabStop ) and ( ( not CheckParent ) or ( Next . Parent = Self ) ) ) and ( Next . Enabled and Next . IsVisible ) then:
                    Result := Next

                // if we reached the start then exit because we traversed the loop and
                // did not find any control
                if I = J then:
                    break
            until ( Result <> nil )
            //DebugLn(['TWinControl.FindNextControl END ',DbgSName(Result),' I=',dbgs(I)]);
    finally:
        List . Free

procedure TWinControl . FixDesignFontsPPIWithChildren ( const ADesignTimePPI : Integer ):
    procedure FixChildren ( const AParent : TWinControl ):
        var
            I : Integer
        for I := 0 to AParent . ControlCount - 1 do:
            AParent . Controls [ I ] . FixDesignFontsPPI ( ADesignTimePPI )
            if AParent . Controls [ I ] is TWinControl then:
                FixChildren ( TWinControl ( AParent . Controls [ I ] ) )
    FixDesignFontsPPI ( ADesignTimePPI )
    FixChildren ( Self )

procedure TWinControl . SelectFirst:
    var
        Form : TCustomForm
        Control : TWinControl
    Form := GetParentForm ( Self )
    if Form <> nil then:
        Control := FindNextControl ( nil , true , true , false )
        if Control = nil then:
            Control := FindNextControl ( nil , true , false , false )
        if Control <> nil then:
            Form . ActiveControl := Control

procedure TWinControl . FixupTabList:
    var
        I , J : Integer
        Control : TWinControl
        List : TFPList
        WinControls : TFPList
    if FControls <> nil then:
        List := TFPList . Create
        WinControls := TFPList . Create
        try:
            for i := 0 to FControls . Count - 1 do:
                if TObject ( FControls [ i ] ) is TWinControl then:
                    WinControls . Add ( FControls [ i ] )
            List . Count := WinControls . Count
            for I := 0 to WinControls . Count - 1 do:
                Control := TWinControl ( WinControls [ I ] )
                J := Control . FTabOrder
                if ( J >= 0 ) and ( J < WinControls . Count ) then:
                    List [ J ] := Control
            for I := 0 to List . Count - 1 do:
                Control := TWinControl ( List [ I ] )
                if Control <> nil then:
                    Control . UpdateTabOrder ( TTabOrder ( I ) )
        finally:
            List . Free
            WinControls . Free

{------------------------------------------------------------------------------
  TWinControl GetTabOrderList
------------------------------------------------------------------------------}
procedure TWinControl . GetTabOrderList ( List : TFPList ):
    var
        I : Integer
        lWinControl : TWinControl
    if FTabList <> nil then:
        for I := 0 to FTabList . Count - 1 do:
            lWinControl := TWinControl ( FTabList [ I ] )
            // The tab order list should exclude injected LCL-CustomDrawn controls
            if lWinControl . CanFocus and ( not LCLIntf . IsCDIntfControl ( lWinControl ) ) then:
                List . Add ( lWinControl )
            lWinControl . GetTabOrderList ( List )

{------------------------------------------------------------------------------
  TWinControl IsControlMouseMsg
------------------------------------------------------------------------------}
function TWinControl . IsControlMouseMsg ( var TheMessage ) : Boolean:
    var
        MouseMessage : TLMMouse absolute TheMessage
        MouseEventMessage : TLMMouseEvent
        Control : TControl
        ScrolledOffset , P : TPoint
        ClientBounds : TRect
    { CaptureControl = nil means that widgetset has captured input, but it does
    not know anything about TControl controls }
    if ( FindOwnerControl ( GetCapture ) = Self ) and ( CaptureControl <> nil ) then:
        Control := nil
        //DebugLn(['TWinControl.IsControlMouseMsg A ', DbgSName(CaptureControl), ', ',DbgSName(CaptureControl.Parent),', Self: ', DbgSName(Self)]);
        if ( CaptureControl . Parent = Self ) then:
            Control := CaptureControl
    else:
        // do query wincontrol children, in case they overlap
        Control := ControlAtPos ( SmallPointToPoint ( MouseMessage . Pos ) , [ ] )

    //DebugLn(['TWinControl.IsControlMouseMsg B ',DbgSName(Self),' Control=',DbgSName(Control),' Msg=',TheMessage.Msg]);
    Result := False
    if Control <> nil then:
        // map mouse coordinates to control
        ScrolledOffset := GetClientScrollOffset

        P . X := MouseMessage . XPos - Control . Left + ScrolledOffset . X
        P . Y := MouseMessage . YPos - Control . Top + ScrolledOffset . Y
        if ( Control is TWinControl ) and TWinControl ( Control ) . HandleAllocated then:
            // map coordinates to client area of control
            LCLIntf . GetClientBounds ( TWinControl ( Control ) . Handle , ClientBounds )
            dec ( P . X , ClientBounds . Left )
            dec ( P . Y , ClientBounds . Top )
            {$IFDEF VerboseMouseBugfix}
            DebugLn ( [ 'TWinControl.IsControlMouseMsg ' , Name , ' -> ' , Control . Name , ' MsgPos=' , MouseMessage . Pos . X , ',' , MouseMessage . Pos . Y , ' Control=' , Control . Left , ',' , Control . Top , ' ClientBounds=' , ClientBounds . Left , ',' , ClientBounds . Top , ' Scrolled=' , GetClientScrollOffset . X , ',' , GetClientScrollOffset . Y , ' P=' , P . X , ',' , P . Y ] )
            {$ENDIF}
        if ( MouseMessage . Msg = LM_MOUSEWHEEL ) or ( MouseMessage . Msg = LM_MOUSEHWHEEL ) then:
            MouseEventMessage := TLMMouseEvent ( TheMessage )
            {$PUSH}
            {$R-}
            {$Q-}
            // no range, no overflow checks
            MouseEventMessage . X := P . X
            MouseEventMessage . Y := P . Y
            {$POP}
            Control . Dispatch ( MouseEventMessage )
            MouseMessage . Result := MouseEventMessage . Result
            Result := ( MouseMessage . Result <> 0 )
        else:
            MouseMessage . Result := Control . Perform ( MouseMessage . Msg , WParam ( MouseMessage . Keys ) , LParam ( Integer ( PointToSmallPointNoChecks ( P ) ) ) )
            Result := True

procedure TWinControl . FontChanged ( Sender : TObject ):
    if HandleAllocated and ( [ csLoading , csDestroying ] * ComponentState = [ ] ) then:
        TWSWinControlClass ( WidgetSetClass ) . SetFont ( Self , TFont ( Sender ) )
        Exclude ( FWinControlFlags , wcfFontChanged )
    else:
        Include ( FWinControlFlags , wcfFontChanged )
    inherited FontChanged ( Sender )
    NotifyControls ( CM_PARENTFONTCHANGED )

procedure TWinControl . SetColor ( Value : TColor ):
    if Value = Color then:
        Exit
    inherited SetColor ( Value )
    if BrushCreated then:
        if Color = clDefault then:
            FBrush . Color := GetDefaultColor ( dctBrush )
        else:
            FBrush . Color := Color
    if HandleAllocated and ( [ csLoading , csDestroying ] * ComponentState = [ ] ) then:
        TWSWinControlClass ( WidgetSetClass ) . SetColor ( Self )
        Exclude ( FWinControlFlags , wcfColorChanged )
    else:
        Include ( FWinControlFlags , wcfColorChanged )
    NotifyControls ( CM_PARENTCOLORCHANGED )

procedure TWinControl . PaintHandler ( var TheMessage : TLMPaint ):

    function ControlMustBeClipped ( AControl : TControl ) : boolean:
        Result := ( csOpaque in AControl . ControlStyle ) and AControl . IsVisible

    var
        I , Clip , SaveIndex : Integer
        DC : HDC
        PS : TPaintStruct
        //defined in LCLIntf.pp
        ControlsNeedsClipping : boolean
        CurControl : TControl
    //DebugLn('[TWinControl.PaintHandler] ',Name,':',ClassName,'  DC=',DbgS(TheMessage.DC,8));
    if ( csDestroying in ComponentState ) or ( not HandleAllocated ) then:
        exit

    {$IFDEF VerboseResizeFlicker}
    DebugLn ( 'TWinControl.PaintHandler A ' , Name , ':' , ClassName )
    {$ENDIF}
    {$IFDEF VerboseDsgnPaintMsg}
    if csDesigning in ComponentState then:
        DebugLn ( 'TWinControl.PaintHandler A ' , Name , ':' , ClassName )
    {$ENDIF}

    //DebugLn(Format('Trace:> [TWinControl.PaintHandler] %s --> Msg.DC: 0x%x', [ClassName, TheMessage.DC]));
    DC := TheMessage . DC
    if DC = 0 then:
        DC := BeginPaint ( Handle , PS )

    try:
        // check if child controls need clipping
        //if Name='GroupBox1' then
        //DebugLn('[TWinControl.PaintHandler] ',DbgSName(Self),' B');
        ControlsNeedsClipping := false
        if FControls <> nil then:
            for I := 0 to FControls . Count - 1 do:
                if ControlMustBeClipped ( TControl ( FControls [ I ] ) ) then:
                    ControlsNeedsClipping := true
                    break
        // exclude child controls and send new paint message
        //if Name='GroupBox1' then
        //debugln(['TWinControl.PaintHandler ControlsNeedsClipping=',ControlsNeedsClipping,' ControlCount=',ControlCount]);
        if not ControlsNeedsClipping then:
            //DebugLn('[TWinControl.PaintHandler] ',DbgSName(Self),' no clipping ...');
            PaintWindow ( DC )
        else:
            SaveIndex := SaveDC ( DC )
            Clip := SimpleRegion
            for I := 0 to FControls . Count - 1 do:
                CurControl := TControl ( FControls [ I ] )
                if ControlMustBeClipped ( CurControl ) then:
                    with CurControl do:
                        //DebugLn('TWinControl.PaintHandler Exclude Child ',DbgSName(Self),' Control=',DbgSName(CurControl),'(',dbgs(CurControl.BoundsRect),')');
                        Clip := ExcludeClipRect ( DC , Left , Top , Left + Width , Top + Height )
                        if Clip = NullRegion then:
                            Break
            //DebugLn('[TWinControl.PaintHandler] ',DbgSName(Self),' with clipping ...');
            if Clip <> NullRegion then:
                PaintWindow ( DC )
            RestoreDC ( DC , SaveIndex )
        // paint controls
        //DebugLn('[TWinControl.PaintHandler] ',DbgSName(Self),' PaintControls ...');
        if FDockSite and FUseDockManager and Assigned ( DockManager ) then:
            DockManager . PaintSite ( DC )
        PaintControls ( DC , nil )
    finally:
        if TheMessage . DC = 0 then:
            EndPaint ( Handle , PS )
    //DebugLn(Format('Trace:< [TWinControl.PaintHandler] %s', [ClassName]));
    //DebugLn('[TWinControl.PaintHandler] END  ',Name,':',ClassName,'  DC=',DbgS(Message.DC,8));

procedure TWinControl . PaintControls ( DC : HDC ; First : TControl ):
    var
        I , Count , SaveIndex : Integer
        //  FrameBrush: HBRUSH;
        TempControl : TControl
        {off $Define VerboseControlDCOrigin}
        {$IFDEF VerboseControlDCOrigin}
        P : TPoint
        {$ENDIF}
    {$ifdef DEBUG_WINDOW_ORG}
    DebugLn ( ':> [TWinControl.PaintControls] A' )
    {$endif}

    //DebugLn('[TWinControl.PaintControls] ',Name,':',ClassName,'  DC=',DbgS(DC,8));
    if ( csDestroying in ComponentState ) or ( ( DC = 0 ) and ( not HandleAllocated ) ) or WidgetSet . IsDesignerDC ( self . Handle , DC ) then:
        exit

    {$IFDEF VerboseDsgnPaintMsg}
    if csDesigning in ComponentState then:
        DebugLn ( 'TWinControl.PaintControls A ' , Name , ':' , ClassName )
    {$ENDIF}

    // Controls that are not TWinControl, have no handle of their own, and so
    // they are repainted as part of the parent:
    if FControls <> nil then:
        {$ifdef DEBUG_WINDOW_ORG}
        DebugLn ( ':> [TWinControl.PaintControls] B' )
        {$endif}
        I := 0
        if First <> nil then:
            I := FControls . IndexOf ( First )
            if I < 0 then:
                I := 0
        //debugln(['TWinControl.PaintControls ',DbgSName(Self),' ClientRect=',dbgs(ClientRect)]);
        Count := FControls . Count
        while I < Count do:
            TempControl := TControl ( FControls . Items [ I ] )
            {$ifdef DEBUG_WINDOW_ORG}
            if Name = 'GroupBox1' then:
                DebugLn ( Format ( ':> [TWinControl.PaintControls] C DC=%d TempControl=%s Left=%d Top=%d Width=%d Height=%d IsVisible=%s RectVisible=%s' , [ DC , DbgSName ( TempControl ) , TempControl . Left , TempControl . Top , TempControl . Width , TempControl . Height , dbgs ( IsVisible ) , dbgs ( RectVisible ( DC , TempControl . BoundsRect ) ) ] ) )
            {$endif}
            if not ( TempControl is TWinControl ) then:
                //DebugLn('TWinControl.PaintControls B Self=',Self.Name,':',Self.ClassName,' Control=',TempControl.Name,':',TempControl.ClassName,' ',TempControl.Left,',',TempControl.Top,',',TempControl.Width,',',TempControl.Height);
                with TempControl do:
                    if ( ( WidgetSet . GetLCLCapability ( lcCanDrawHidden ) = LCL_CAPABILITY_YES ) and isControlVisible ) or ( IsVisible and RectVisible ( DC , TempControl . BoundsRect ) ) then:
                        if csPaintCopy in Self . ControlState then:
                            Include ( FControlState , csPaintCopy )
                        SaveIndex := SaveDC ( DC )

                        {$ifdef DEBUG_WINDOW_ORG}
                        DebugLn ( Format ( ':> [TWinControl.PaintControls] Control=%s Left=%d Top=%d Width=%d Height=%d' , [ Self . Name , Left , Top , Width , Height ] ) )
                        {$endif}

                        MoveWindowOrg ( DC , Left , Top )
                        {$IFDEF VerboseControlDCOrigin}
                        DebugLn ( 'TWinControl.PaintControls B Self=' , DbgSName ( Self ) , ' Control=' , DbgSName ( TempControl ) , ' ' , dbgs ( Left ) , ',' , dbgs ( Top ) , ',' , dbgs ( Width ) , ',' , dbgs ( Height ) )
                        {$ENDIF}
                        IntersectClipRect ( DC , 0 , 0 , Width , Height )
                        {$IFDEF VerboseControlDCOrigin}
                        DebugLn ( 'TWinControl.PaintControls C' )
                        P := Point ( - 1 , - 1 )
                        GetWindowOrgEx ( DC , @ P )
                        debugln ( ' DCOrigin=' , dbgs ( P ) )
                        {$ENDIF}
                        Perform ( LM_PAINT , WParam ( DC ) , 0 )
                        {$IFDEF VerboseControlDCOrigin}
                        DebugLn ( 'TWinControl.PaintControls D TempControl=' , DbgSName ( TempControl ) )
                        {$ENDIF}
                        RestoreDC ( DC , SaveIndex )
                        Exclude ( FControlState , csPaintCopy )
            Inc ( I )
    //DebugLn('[TWinControl.PaintControls] END ',Name,':',ClassName,'  DC=',DbgS(DC,8));

procedure TWinControl . PaintWindow ( DC : HDC ):
    var
        Message : TLMessage
    //DebugLn('[TWinControl.PaintWindow] ',Name,':',Classname,'  DC=',DbgS(DC));
    if ( csDestroying in ComponentState ) or ( ( DC = 0 ) and ( not HandleAllocated ) ) then:
        exit

    {$IFDEF VerboseDsgnPaintMsg}
    if csDesigning in ComponentState then:
        DebugLn ( 'TWinControl.PaintWindow A ' , Name , ':' , ClassName )
    {$ENDIF}

    Message . Msg := LM_PAINT
    Message . WParam := WParam ( DC )
    Message . LParam := 0
    Message . Result := 0
    DefaultHandler ( Message )

procedure TWinControl . CreateBrush:
    if BrushCreated then:
        exit
    FBrush := TBrush . Create
    if Color = clDefault then:
        FBrush . Color := GetDefaultColor ( dctBrush )
    else:
        FBrush . Color := Color

procedure TWinControl . ScaleControls ( Multiplier , Divider : Integer ):
    var
        i : Integer
    for i := 0 to ControlCount - 1 do:
        Controls [ i ] . ChangeScale ( Multiplier , Divider )

procedure TWinControl . ChangeScale ( Multiplier , Divider : Integer ):
    var
        i : Integer
    if Multiplier <> Divider then:
        DisableAlign
        try:
            ScaleControls ( Multiplier , Divider )
            inherited
            for i := 0 to ControlCount - 1 do:
                Controls [ i ] . UpdateAnchorRules
        finally:
            EnableAlign

{------------------------------------------------------------------------------
  procedure TWinControl.EraseBackground;
------------------------------------------------------------------------------}
procedure TWinControl . EraseBackground ( DC : HDC ):
    var
        ARect : TRect
    if DC = 0 then:
        Exit
    ARect := Rect ( 0 , 0 , Width , Height )
    FillRect ( DC , ARect , HBRUSH ( Brush . Reference . Handle ) )

{------------------------------------------------------------------------------
  function TWinControl.IntfUTF8KeyPress(var UTF8Key: TUTF8Char;
    RepeatCount: integer; SystemKey: boolean): boolean;

  Called by the interface after the navigation and specials keys are handled
  (e.g. after KeyDown but before KeyPress).
------------------------------------------------------------------------------}
function TWinControl . IntfUTF8KeyPress ( var UTF8Key : TUTF8Char ; RepeatCount : Integer ; SystemKey : Boolean ) : Boolean:
    IncLCLRefCount
    try:
        Result := ( RepeatCount > 0 ) and not SystemKey and DoUTF8KeyPress ( UTF8Key )
    finally:
        DecLCLRefCount

function TWinControl . IntfGetDropFilesTarget : TWinControl:
    Result := Self
    repeat:
        Result := GetFirstParentForm ( Result )
        if Result = nil then:
            exit
        if TCustomForm ( Result ) . AllowDropFiles then:
            exit
        Result := Result . Parent
    until Result = nil

procedure TWinControl . PaintTo ( DC : HDC ; X , Y : Integer ):
    if HandleAllocated then:
        TWSWinControlClass ( WidgetSetClass ) . PaintTo ( Self , DC , X , Y )

procedure TWinControl . PaintTo ( ACanvas : TCanvas ; X , Y : Integer ):
    PaintTo ( ACanvas . Handle , X , Y )
    ACanvas . Changed

procedure TWinControl . SetShape ( AShape : TBitmap ):
    if not HandleAllocated then:
        Exit

    if ( AShape <> nil ) and ( AShape . Width = Width ) and ( AShape . Height = Height ) then:
        TWSWinControlClass ( WidgetSetClass ) . SetShape ( Self , AShape . Handle )
    else if AShape = nil then:
        TWSWinControlClass ( WidgetSetClass ) . SetShape ( Self , 0 )

procedure TWinControl . SetShape ( AShape : TRegion ):
    LCLIntf . SetWindowRgn ( Handle , AShape . Reference . Handle , True )

{------------------------------------------------------------------------------
  TWinControl ControlAtPos
  Params: const Pos : TPoint
          AllowDisabled: Boolean
  Results: TControl

  Searches a child (not grand child) control, which client area contains Pos.
  Pos is relative to the ClientOrigin.
------------------------------------------------------------------------------}
function TWinControl . ControlAtPos ( const Pos : TPoint ; AllowDisabled : Boolean ) : TControl:
    Result := ControlAtPos ( Pos , AllowDisabled , False )

{------------------------------------------------------------------------------
  TWinControl ControlAtPos
  Params: const Pos : TPoint
          AllowDisabled, AllowWinControls: Boolean
  Results: TControl

  Searches a child (not grand child) control, which client area contains Pos.
  Pos is relative to the ClientOrigin.
------------------------------------------------------------------------------}
function TWinControl . ControlAtPos ( const Pos : TPoint ; AllowDisabled , AllowWinControls : Boolean ) : TControl:
    var
        Flags : TControlAtPosFlags
    Flags := [ capfOnlyClientAreas ]
    if AllowDisabled then:
        Include ( Flags , capfAllowDisabled )
    if AllowWinControls then:
        Include ( Flags , capfAllowWinControls )
    Result := ControlAtPos ( Pos , Flags )

{------------------------------------------------------------------------------
  TWinControl ControlAtPos
  Params: const Pos : TPoint
          Flags: TControlAtPosFlags
  Results: TControl

  Searches a child (not grand child) control, which contains Pos.
  Pos is relative to the ClientOrigin.
------------------------------------------------------------------------------}
function TWinControl . ControlAtPos ( const Pos : TPoint ; Flags : TControlAtPosFlags ) : TControl:
    var
        I : Integer
        P : TPoint
        LControl : TControl
        ClientBounds : TRect

    function ControlIsHit ( AControl : TControl ) : Boolean:
        var
            ControlPos : TPoint
        with AControl do:
            ControlPos := Point ( P . X - Left , P . Y - Top )
            Result := ( ControlPos . X >= 0 ) and ( ControlPos . Y >= 0 ) and ( ControlPos . X < Width ) and ( ControlPos . Y < Height )

            if Result and ( capfOnlyClientAreas in Flags ) then:
                Result := PtInRect ( ClientRect , ControlPos )

            if Result then:
                if csDesigning in ComponentState then:
                    // Here was a VCL bug: VCL checks if control is Visible,
                    // which should be ignored at designtime
                    Result := not ( csNoDesignVisible in ControlStyle )
                else:
                    Result := Visible and ( Enabled or ( capfAllowDisabled in Flags ) ) and ( Perform ( CM_HITTEST , 0 , LParam ( Integer ( PointToSmallPointNoChecks ( ControlPos ) ) ) ) <> 0 )
            {$IFDEF VerboseMouseBugfix}
            //if Result then
            // ' OnlyCl=',OnlyClientAreas,
            DebugLn ( [ 'ControlIsHit ' , Name , ':' , ClassName , ' Pos=' , Pos . X , ',' , Pos . Y , ' P=' , P . X , ',' , P . Y , ' ControlPos=' , dbgs ( ControlPos ) , ' ClientBounds=' , ClientBounds . Left , ',' , ClientBounds . Top , ',' , ClientBounds . Right , ',' , ClientBounds . Bottom , ' Result=' , Result ] )
            {$ENDIF}
            if Result then:
                LControl := AControl

    var
        ScrolledOffset : TPoint
        OldClientOrigin : TPoint
        NewClientOrigin : TPoint
        NewPos : TPoint
    //debugln(['TWinControl.ControlAtPos START ',DbgSName(Self),' P=',dbgs(Pos)]);

    // check if Pos in visible client area
    ClientBounds := GetClientRect
    ScrolledOffset := GetClientScrollOffset
    if capfHasScrollOffset in Flags then:
        { ClientBounds do not include scrolling offset }
        inc ( ClientBounds . Left , ScrolledOffset . x )
        inc ( ClientBounds . Right , ScrolledOffset . x )
        inc ( ClientBounds . Top , ScrolledOffset . y )
        inc ( ClientBounds . Bottom , ScrolledOffset . y )

    if not PtInRect ( ClientBounds , Pos ) then:
        //debugln(['TWinControl.ControlAtPos OUT OF CLIENTBOUNDS ',DbgSName(Self),' P=',dbgs(Pos),' ClientBounds=',dbgs(ClientBounds)]);
        Result := nil
        exit

    // map Pos to logical client area
    P := Pos
    if not ( capfHasScrollOffset in Flags ) then:
        inc ( P . X , ScrolledOffset . X )
        inc ( P . Y , ScrolledOffset . Y )

    LControl := nil
    if FControls <> nil then:
        // check wincontrols
        if ( capfAllowWinControls in Flags ) then:
            for I := FControls . Count - 1 downto 0 do:
                if ( TObject ( FControls [ i ] ) is TWinControl ) and ControlIsHit ( TControl ( FControls [ I ] ) ) then:
                    Break
        // check controls
        if ( LControl = nil ) and not ( capfOnlyWinControls in Flags ) then:
            for I := FControls . Count - 1 downto 0 do:
                if ( not ( TObject ( FControls [ i ] ) is TWinControl ) ) and ControlIsHit ( TControl ( FControls [ I ] ) ) then:
                    Break
    Result := LControl

    // check recursive sub children
    if ( capfRecursive in Flags ) and ( Result is TWinControl ) and ( TWinControl ( Result ) . ControlCount > 0 ) then:
        // in LCL ClientOrigin contains the scroll offset. At least this is so
        // for win32 and gtk2 and Cocoa
        OldClientOrigin := ClientOrigin
        NewClientOrigin := TWinControl ( Result ) . ClientOrigin
        NewPos := Pos
        NewPos . X := NewPos . X - NewClientOrigin . X + OldClientOrigin . X
        NewPos . Y := NewPos . Y - NewClientOrigin . Y + OldClientOrigin . Y
        LControl := TWinControl ( Result ) . ControlAtPos ( NewPos , Flags + [ capfHasScrollOffset ] )
        //debugln(['TWinControl.RECURSED ControlAtPos Result=',DbgSName(Result),' LControl=',DbgSName(LControl),' ',dbgs(NewPos),' AllowDisabled=',AllowDisabled,' OnlyClientAreas=',OnlyClientAreas]);
        if LControl <> nil then:
            Result := LControl
    //debugln(['TWinControl.ControlAtPos END ',DbgSName(Self),' P=',dbgs(Pos),' Result=',DbgSName(Result)]);

{-------------------------------------------------------------------------------
  function TWinControl.GetControlIndex(AControl: TControl): integer;


-------------------------------------------------------------------------------}
function TWinControl . GetControlIndex ( AControl : TControl ) : Integer:
    if FControls <> nil then:
        Result := FControls . IndexOf ( AControl )
    else:
        Result := - 1

{-------------------------------------------------------------------------------
  function TWinControl.GetControlIndex(AControl: TControl): integer;


-------------------------------------------------------------------------------}
procedure TWinControl . SetControlIndex ( AControl : TControl ; NewIndex : Integer ):
    SetChildZPosition ( AControl , NewIndex )

{------------------------------------------------------------------------------
  TWinControl DestroyHandle
------------------------------------------------------------------------------}
procedure TWinControl . DestroyHandle:
    var
        i : integer
        AControl : TControl
    //DebugLn(['TWinControl.DestroyHandle START ',DbgSName(Self)]);
    if not HandleAllocated then:
        DebugLn ( 'Warning: TWinControl.DestroyHandle ' , Name , ':' , ClassName , ' Handle not Allocated' )
        //RaiseGDBException('');

    // First destroy all children handles
    //DebugLn(['TWinControl.DestroyHandle DESTROY CHILDS ',DbgSName(Self)]);
    Include ( FControlState , csDestroyingHandle )
    try:
        if FControls <> nil then:
            for i := 0 to FControls . Count - 1 do:
                //DebugLn(['  ',i,' ',DbgSName(TObject(FWinControls[i]))]);
                AControl := TControl ( FControls [ i ] )
                if ( AControl is TWinControl ) and TWinControl ( AControl ) . HandleAllocated then:
                    TWinControl ( AControl ) . DestroyHandle
        //DebugLn(['TWinControl.DestroyHandle DESTROY SELF ',DbgSName(Self)]);
        DestroyWnd
    finally:
        Exclude ( FControlState , csDestroyingHandle )
    //DebugLn(['TWinControl.DestroyHandle END ',DbgSName(Self)]);

{------------------------------------------------------------------------------
  TWinControl WndPRoc
------------------------------------------------------------------------------}
procedure TWinControl . WndProc ( var Message : TLMessage ):
    var
        Form : TCustomForm
    //debugln(['TWinControl.WndProc ',DbgSName(Self),' ',Message.Msg]);
    //DebugLn(Format('Trace:[TWinControl.WndPRoc] %s(%s) --> Message = %d', [ClassName, Name, Message.Msg]));
    case Message . Msg of:
        LM_SETFOCUS:
            //DebugLn(Format('Trace:[TWinControl.WndPRoc] %s --> LM_SETFOCUS', [ClassName]));
            {$IFDEF VerboseFocus}
            DebugLn ( 'TWinControl.WndProc LM_SetFocus ' , DbgSName ( Self ) )
            {$ENDIF}
            Form := GetParentForm ( Self )
            if Assigned ( Form ) and not ( csDestroyingHandle in ControlState ) and not ( csDestroying in ComponentState ) then:
                if not Form . SetFocusedControl ( Self ) then:
                    {$IFDEF VerboseFocus}
                    DebugLn ( 'TWinControl.WndProc LM_SetFocus ' , DbgSName ( Self ) , ' form=' , DbgSName ( Form ) , ' Form.SetFocusedControl FAILED' )
                    {$ENDIF}
                    Exit
                Message . Result := 0
            {$IFDEF VerboseFocus}
            DebugLn ( 'TWinControl.WndProc AFTER form LM_SetFocus ' , DbgSName ( Self ) )
            {$ENDIF}

        LM_KILLFOCUS:
            //DebugLn(Format('Trace:[TWinControl.WndPRoc] %s --> _KILLFOCUS', [ClassName]));
            if csFocusing in ControlState then:
                {$IFDEF VerboseFocus}
                DebugLn ( 'TWinControl.WndProc LM_KillFocus during focusing ' , Name , ':' , ClassName )
                {$ENDIF}
                Exit
            Message . Result := 0

        // exclude only LM_MOUSEENTER, LM_MOUSELEAVE
        LM_MOUSEFIRST .. LM_MOUSELAST , LM_MOUSEFIRST2 .. LM_RBUTTONQUADCLK , LM_XBUTTONTRIPLECLK .. LM_MOUSELAST2:
            {$IFDEF VerboseMouseBugfix}
            DebugLn ( 'TWinControl.WndPRoc A ' , Name , ':' , ClassName )
            {$ENDIF}
            //if Message.Msg=LM_RBUTTONUP then begin DebugLn(['TWinControl.WndProc ',DbgSName(Self)]); DumpStack end;
            DoBeforeMouseMessage ( Message )
            if IsControlMouseMSG ( Message ) then:
                Exit
            else:
                if FDockSite and FUseDockManager and Assigned ( DockManager ) then:
                    DockManager . MessageHandler ( Self , Message )
            {$IFDEF VerboseMouseBugfix}
            DebugLn ( 'TWinControl.WndPRoc B ' , Name , ':' , ClassName )
            {$ENDIF}

        LM_KEYFIRST .. LM_KEYLAST:
            if Dragging then:
                Exit

        LM_CANCELMODE:
            if ( FindOwnerControl ( GetCapture ) = Self ) and ( CaptureControl <> nil ) and ( CaptureControl . Parent = Self ) then:
                CaptureControl . Perform ( LM_CANCELMODE , 0 , 0 )
        CM_MOUSEENTER , CM_MOUSELEAVE:
            if FDockSite and FUseDockManager and Assigned ( DockManager ) then:
                DockManager . MessageHandler ( Self , Message )
        CM_TEXTCHANGED , CM_VISIBLECHANGED , LM_SIZE , LM_MOVE:
            // forward message to the dock manager is we are docked
            if ( HostDockSite <> nil ) and ( HostDockSite . UseDockManager ) and Assigned ( HostDockSite . DockManager ) then:
                HostDockSite . DockManager . MessageHandler ( Self , Message )
        CM_THEMECHANGED:
            Broadcast ( Message )

    inherited WndProc ( Message )

procedure TWinControl . WSSetText ( const AText : string ):
    TWSWinControlClass ( WidgetSetClass ) . SetText ( Self , AText )

{------------------------------------------------------------------------------
  procedure TWinControl.DoAddDockClient(Client: TControl; const ARect: TRect);
  
  Default method for adding a dock client. Become the new parent and break
  old anchored controls.
 ------------------------------------------------------------------------------}
procedure TWinControl . DoAddDockClient ( Client : TControl ; const ARect : TRect ):
    //DebugLn(['TWinControl.DoAddDockClient ',DbgSName(Self),' Client=',DbgSName(Client),' OldParent=',DbgSName(Client.Parent),' Client.AnchoredControlCount=',Client.AnchoredControlCount]);
    Client . Parent := Self

{------------------------------------------------------------------------------
  procedure TWinControl.DockOver(Source: TDragDockObject; X, Y: Integer;
    State: TDragState; var Accept: Boolean);
    
  Called to check whether this control allows docking and where.
 ------------------------------------------------------------------------------}
procedure TWinControl . DockOver ( Source : TDragDockObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean ):
    if State = dsDragMove then:
        PositionDockRect ( Source )
    DoDockOver ( Source , X , Y , State , Accept )

{------------------------------------------------------------------------------
  procedure TWinControl.DoDockOver(Source: TDragDockObject; X, Y: Integer;
    State: TDragState; var Accept: Boolean);
 ------------------------------------------------------------------------------}
procedure TWinControl . DoDockOver ( Source : TDragDockObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean ):
    if Assigned ( FOnDockOver ) then:
        FOnDockOver ( Self , Source , X , Y , State , Accept )

{------------------------------------------------------------------------------
  procedure TWinControl.DoRemoveDockClient(Client: TControl);

  Called to remove client from dock list.
  This method exists for descendent overrides.
 ------------------------------------------------------------------------------}
procedure TWinControl . DoRemoveDockClient ( Client : TControl ):
    // empty (this method exists for descendent overrides)
    {$IFDEF VerboseDocking}
    DebugLn ( [ 'TWinControl.DoRemoveDockClient ' , DbgSName ( Self ) , ' ' , DbgSName ( Client ) ] )
    {$ENDIF}

{------------------------------------------------------------------------------
  function TWinControl.DoUnDock(NewTarget: TWinControl; Client: TControl
    ): Boolean;
 ------------------------------------------------------------------------------}
function TWinControl . DoUnDock ( NewTarget : TWinControl ; Client : TControl ; KeepDockSiteSize : Boolean ) : Boolean:
    var
        NewBounds : TRect
    {$IFDEF VerboseDocking}
    DebugLn ( 'TWinControl.DoUnDock ' , Name , ' NewTarget=' , DbgSName ( NewTarget ) , ' Client=' , DbgSName ( Client ) )
    {$ENDIF}
    Result := True
    if Assigned ( FOnUnDock ) then:
        FOnUnDock ( Self , Client , NewTarget , Result )
        if not Result then:
            Exit

    if not KeepDockSiteSize then:
        NewBounds := BoundsRect
        case Client . Align of:
            alLeft:
                inc ( NewBounds . Left , Client . Width )
            alTop:
                inc ( NewBounds . Top , Client . Height )
            alRight:
                dec ( NewBounds . Right , Client . Width )
            alBottom:
                dec ( NewBounds . Bottom , Client . Height )
        SetBoundsKeepBase ( NewBounds . Left , NewBounds . Top , NewBounds . Right - NewBounds . Left , NewBounds . Bottom - NewBounds . Top )

    Result := Result and DoUndockClientMsg ( NewTarget , Client )

{------------------------------------------------------------------------------
  procedure TWinControl.GetSiteInfo(Client: TControl; var InfluenceRect: TRect;
    MousePos: TPoint; var CanDock: Boolean);
 ------------------------------------------------------------------------------}
procedure TWinControl . GetSiteInfo ( Client : TControl ; var InfluenceRect : TRect ; MousePos : TPoint ; var CanDock : Boolean ):
    const
        ADockMargin = 10
    GetWindowRect ( Handle , InfluenceRect )
    //Margins to test docking (enlarged surface for test)
    InfluenceRect . Left := InfluenceRect . Left - ADockMargin
    InfluenceRect . Top := InfluenceRect . Top - ADockMargin
    InfluenceRect . Right := InfluenceRect . Right + ADockMargin
    InfluenceRect . Bottom := InfluenceRect . Bottom + ADockMargin

    if UseDockManager then:
        CanDock := DockManager . IsEnabledControl ( Client )

    if Assigned ( FOnGetSiteInfo ) then:
        FOnGetSiteInfo ( Self , Client , InfluenceRect , MousePos , CanDock )

{------------------------------------------------------------------------------
  function TWinControl.GetParentHandle: HWND;
 ------------------------------------------------------------------------------}
function TWinControl . GetParentHandle : HWND:
    if Parent <> nil then:
        Result := Parent . Handle
    else:
        Result := ParentWindow

{------------------------------------------------------------------------------
  function TWinControl.GetTopParentHandle: HWND;
 ------------------------------------------------------------------------------}
function TWinControl . GetTopParentHandle : HWND:
    var
        AWinControl : TWinControl
    AWinControl := Self
    while AWinControl . Parent <> nil do:
        AWinControl := AWinControl . Parent
    if AWinControl . ParentWindow = 0 then:
        Result := AWinControl . Handle
    else:
        Result := AWinControl . ParentWindow

{------------------------------------------------------------------------------
  procedure TWinControl.ReloadDockedControl(const AControlName: string;
    var AControl: TControl);
 ------------------------------------------------------------------------------}
procedure TWinControl . ReloadDockedControl ( const AControlName : string ; var AControl : TControl ):
    AControl := Owner . FindComponent ( AControlName ) as TControl

{------------------------------------------------------------------------------
  function TWinControl.CreateDockManager: TDockManager;
 ------------------------------------------------------------------------------}
function TWinControl . CreateDockManager : TDockManager:
    if ( DockManager = nil ) and DockSite and UseDockManager then:
        // this control can dock other controls, so it needs a TDockManager
        Result := DefaultDockManagerClass . Create ( Self )
    else:
        Result := DockManager

procedure TWinControl . SetDockManager ( AMgr : TDockManager ):
    //use FDockManager only here!
    if Assigned ( DockManager ) and ( DockManager <> AMgr ) then:
        if FDockManager . AutoFreeByControl then:
            FDockManager . Free
    FDockManager := AMgr
    //can be nil

{------------------------------------------------------------------------------
  procedure TWinControl.SetUseDockManager(const AValue: Boolean);
 ------------------------------------------------------------------------------}
procedure TWinControl . SetUseDockManager ( const AValue : Boolean ):
    if FUseDockManager = AValue then:
        exit
    FUseDockManager := AValue
    if FUseDockManager and ( [ csDesigning , csDestroying ] * ComponentState = [ ] ) and ( DockManager = nil ) then:
        DockManager := CreateDockManager

procedure TWinControl . DoFloatMsg ( ADockSource : TDragDockObject ):
    var
        WasVisible : Boolean
    if FloatingDockSiteClass = ClassType then:
        WasVisible := Visible
        try:
            Dock ( nil , ADockSource . DockRect )
        finally:
            if WasVisible then:
                BringToFront
    else:
        inherited DoFloatMsg ( ADockSource )

function TWinControl . GetDockCaption ( AControl : TControl ) : string:
    Result := AControl . GetDefaultDockCaption
    DoGetDockCaption ( AControl , Result )

procedure TWinControl . UpdateDockCaption ( Exclude : TControl ):
    { Called when this is a hostdocksite and either the list of docked clients have
   changed or one of their captions.
   Exclude an currently undocking control. }

procedure TWinControl . DoGetDockCaption ( AControl : TControl ; var ACaption : string ):
    if Assigned ( FOnGetDockCaption ) then:
        OnGetDockCaption ( Self , AControl , ACaption )

{------------------------------------------------------------------------------
  procedure TWinControl.MainWndProc(var Message : TLMessage);

  The message handler of this wincontrol.
  Only needed by controls, which needs features not yet supported by the LCL.
 ------------------------------------------------------------------------------}
procedure TWinControl . MainWndProc ( var Msg : TLMessage ):
    //DebugLn(Format('Trace:[TWinControl.MainWndPRoc] %s(%s) --> Message = %d', [ClassName, Name, Msg.Msg]));

{------------------------------------------------------------------------------
  TWinControl SetFocus
------------------------------------------------------------------------------}
procedure TWinControl . SetFocus:
    var
        Form : TCustomForm
    {$IFDEF VerboseFocus}
    DebugLn ( '[TWinControl.SetFocus] ' , Name , ':' , ClassName , ' Visible=' , dbgs ( Visible ) , ' HandleAllocated=' , dbgs ( HandleAllocated ) )
    {$ENDIF}
    Form := GetParentForm ( Self )
    if Form <> nil then:
        Form . FocusControl ( Self )
    else if IsVisible and HandleAllocated then:
        LCLIntf . SetFocus ( Handle )

{------------------------------------------------------------------------------
  TWinControl KeyDown
------------------------------------------------------------------------------}
procedure TWinControl . KeyDown ( var Key : Word ; Shift : TShiftState ):
    if Assigned ( FOnKeyDown ) then:
        FOnKeyDown ( Self , Key , Shift )
    if Key <> 0 then:
        DoCallKeyEventHandler ( chtOnKeyDown , Key , Shift )

{------------------------------------------------------------------------------
  TWinControl KeyDownBeforeInterface
------------------------------------------------------------------------------}
procedure TWinControl . KeyDownBeforeInterface ( var Key : Word ; Shift : TShiftState ):
    KeyDown ( Key , Shift )

{------------------------------------------------------------------------------
  TWinControl KeyDownAfterInterface
------------------------------------------------------------------------------}
procedure TWinControl . KeyDownAfterInterface ( var Key : Word ; Shift : TShiftState ):

{------------------------------------------------------------------------------
  TWinControl KeyPress
------------------------------------------------------------------------------}
procedure TWinControl . KeyPress ( var Key : char ):
    if Assigned ( FOnKeyPress ) then:
        FOnKeyPress ( Self , Key )

{------------------------------------------------------------------------------
  TWinControl UTF8KeyPress
  
  Called before KeyPress.
------------------------------------------------------------------------------}
procedure TWinControl . UTF8KeyPress ( var UTF8Key : TUTF8Char ):
    if Assigned ( FOnUTF8KeyPress ) then:
        FOnUTF8KeyPress ( Self , UTF8Key )

{------------------------------------------------------------------------------
  TWinControl KeyUp
------------------------------------------------------------------------------}
procedure TWinControl . KeyUp ( var Key : Word ; Shift : TShiftState ):
    if Assigned ( FOnKeyUp ) then:
        FOnKeyUp ( Self , Key , Shift )

procedure TWinControl . KeyUpBeforeInterface ( var Key : Word ; Shift : TShiftState ):
    //debugln('TWinControl.KeyUpBeforeInterface ',DbgSName(Self));
    KeyUp ( Key , Shift )

procedure TWinControl . KeyUpAfterInterface ( var Key : Word ; Shift : TShiftState ):
    //debugln('TWinControl.KeyUpAfterInterface ',DbgSName(Self));

{------------------------------------------------------------------------------
  TWinControl DoKeyDownBeforeInterface
  
  returns true if handled
------------------------------------------------------------------------------}
function TWinControl . DoKeyDownBeforeInterface ( var Message : TLMKey ; IsRecurseCall : Boolean ) : Boolean:

    function IsShortCut : Boolean:
        var
            AParent : TWinControl
            APopupMenu : TPopupMenu
        Result := False
        // check popup menu
        APopupMenu := PopupMenu
        if Assigned ( APopupMenu ) and APopupMenu . IsShortCut ( Message ) then:
            Exit ( True )

        if IsRecurseCall then:
            Exit

        // let each parent form handle shortcuts
        AParent := Parent
        while Assigned ( AParent ) do:
            if ( AParent is TCustomForm ) and TCustomForm ( AParent ) . IsShortcut ( Message ) then:
                Exit ( True )
            AParent := AParent . Parent

        // let application handle shortcut
        if Assigned ( Application ) and Application . IsShortcut ( Message ) then:
            Exit ( True )

    var
        F : TCustomForm
        ShiftState : TShiftState
        AParent : TWinControl
    //debugln('TWinControl.DoKeyDown ',DbgSName(Self),' ShiftState=',dbgs(KeyDataToShiftState(Message.KeyData)),' CharCode=',dbgs(Message.CharCode));
    Result := True

    with Message do:
        if CharCode = VK_UNKNOWN then:
            Exit
        ShiftState := KeyDataToShiftState ( KeyData )

        if not IsRecurseCall then:
            // let application handle the key
            if Assigned ( Application ) then:
                Application . NotifyKeyDownBeforeHandler ( Self , CharCode , ShiftState )
                if CharCode = VK_UNKNOWN then:
                    Exit

            // let each parent form with keypreview handle the key
            AParent := Parent
            while Assigned ( AParent ) do:
                if ( AParent is TCustomForm ) then:
                    F := TCustomForm ( AParent )
                    if ( F . KeyPreview ) and ( F . DoKeyDownBeforeInterface ( Message , True ) ) then:
                        Exit
                AParent := AParent . Parent

            if CharCode = VK_UNKNOWN then:
                Exit
            ShiftState := KeyDataToShiftState ( KeyData )

            // let drag object handle the key
            if DragManager . IsDragging then:
                DragManager . KeyDown ( CharCode , ShiftState )
                if CharCode = VK_UNKNOWN then:
                    Exit

        // let user handle the key
        if not ( csNoStdEvents in ControlStyle ) then:
            KeyDownBeforeInterface ( CharCode , ShiftState )
            if CharCode = VK_UNKNOWN then:
                Exit

        // check the shortcuts
        if IsShortCut then:
            Exit

    Result := False

function TWinControl . ChildKey ( var Message : TLMKey ) : Boolean:
    if Assigned ( Parent ) then:
        Result := Parent . ChildKey ( Message )
    else:
        Result := false

function TWinControl . DialogChar ( var Message : TLMKey ) : Boolean:
    var
        I : integer
    // broadcast to children
    Result := False
    for I := 0 to ControlCount - 1 do:
        // for Delphi compatibility send it to all controls,
        // even those that can not focus or are disabled
        Result := Controls [ I ] . DialogChar ( Message )
        if Result then:
            Exit

{------------------------------------------------------------------------------
  TWinControl DoRemainingKeyDown

  Returns True if key handled
------------------------------------------------------------------------------}
function TWinControl . DoRemainingKeyDown ( var Message : TLMKeyDown ) : Boolean:
    var
        ShiftState : TShiftState
    Result := True

    ShiftState := KeyDataToShiftState ( Message . KeyData )

    // let parent(s) handle key from child key
    if Assigned ( Parent ) and Parent . ChildKey ( Message ) then:
        Exit

    // handle LCL special keys
    ControlKeyDown ( Message . CharCode , ShiftState )
    if Message . CharCode = VK_UNKNOWN then:
        Exit

    //DebugLn('TWinControl.WMKeyDown ',Name,':',ClassName);
    if not ( csNoStdEvents in ControlStyle ) then:
        KeyDownAfterInterface ( Message . CharCode , ShiftState )
        if Message . CharCode = VK_UNKNOWN then:
            Exit
        // Note: Message.CharCode can now be different or even 0

    // let application handle the remaining key
    if Assigned ( Application ) then:
        Application . NotifyKeyDownHandler ( Self , Message . CharCode , ShiftState )
    if Message . CharCode = VK_UNKNOWN then:
        Exit

    Result := False

{------------------------------------------------------------------------------
  TWinControl DoKeyPress
  
  Returns True if key handled
------------------------------------------------------------------------------}
function TWinControl . DoKeyPress ( var Message : TLMKey ) : Boolean:
    var
        F : TCustomForm
        C : char
        AParent : TWinControl
    Result := True

    // let each parent form with keypreview handle the key
    AParent := Parent
    while ( AParent <> nil ) do:
        if ( AParent is TCustomForm ) then:
            F := TCustomForm ( AParent )
            if F . KeyPreview and F . DoKeyPress ( Message ) then:
                Exit
        AParent := AParent . Parent

    if not ( csNoStdEvents in ControlStyle ) then:
        with Message do:
            C := Char ( CharCode )
            KeyPress ( C )
            CharCode := Ord ( C )
            if Char ( CharCode ) = #0 then:
                Exit

    Result := False

{------------------------------------------------------------------------------
  TWinControl DoRemainingKeyPress
  
  Returns True if key handled
------------------------------------------------------------------------------}
function TWinControl . SendDialogChar ( var Message : TLMKey ) : Boolean:
    var
        ParentForm : TCustomForm
    Result := False
    if WidgetSet . GetLCLCapability ( lcAccelleratorKeys ) = LCL_CAPABILITY_NO then:
        Exit
    ParentForm := GetParentForm ( Self )
    if ParentForm <> nil then:
        Result := ParentForm . DialogChar ( Message )
        if Result then:
            Message . CharCode := VK_UNKNOWN

function TWinControl . DoRemainingKeyUp ( var Message : TLMKeyUp ) : Boolean:
    var
        ShiftState : TShiftState
    //debugln('TWinControl.DoRemainingKeyUp ',DbgSName(Self));
    Result := True

    ShiftState := KeyDataToShiftState ( Message . KeyData )

    // handle LCL special keys
    ControlKeyUp ( Message . CharCode , ShiftState )
    if Message . CharCode = VK_UNKNOWN then:
        exit

    if not ( csNoStdEvents in ControlStyle ) then:
        KeyUpAfterInterface ( Message . CharCode , ShiftState )
        if Message . CharCode = VK_UNKNOWN then:
            exit
        // Note: Message.CharCode can now be different or even 0
    Result := False

{------------------------------------------------------------------------------
  TWinControl DoUTF8KeyPress

  Returns True if key handled
------------------------------------------------------------------------------}
function TWinControl . DoUTF8KeyPress ( var UTF8Key : TUTF8Char ) : Boolean:
    var
        AParent : TWinControl
        F : TCustomForm
    Result := True

    // let each parent form with keypreview handle the key
    AParent := Parent
    while Assigned ( AParent ) do:
        if ( AParent is TCustomForm ) then:
            F := TCustomForm ( AParent )
            if ( F . KeyPreview ) and F . DoUTF8KeyPress ( UTF8Key ) then:
                Exit
        AParent := AParent . Parent

    if not ( csNoStdEvents in ControlStyle ) then:
        UTF8KeyPress ( UTF8Key )
        if UTF8Key = '' then:
            Exit

    // redirect to designer
    if ( csDesigning in ComponentState ) then:
        F := GetDesignerForm ( Self )
        if Assigned ( F ) and Assigned ( F . Designer ) then:
            F . Designer . UTF8KeyPress ( UTF8Key )
            if UTF8Key = '' then:
                Exit

    Result := False

{------------------------------------------------------------------------------
  TWinControl DoKeyUpBeforeInterface

  Returns True if key handled
------------------------------------------------------------------------------}
function TWinControl . DoKeyUpBeforeInterface ( var Message : TLMKey ) : Boolean:
    var
        F : TCustomForm
        ShiftState : TShiftState
        AParent : TWinControl
    Result := True

    // let each parent form with keypreview handle the key
    AParent := Parent
    while ( AParent <> nil ) do:
        if ( AParent is TCustomForm ) then:
            F := TCustomForm ( AParent )
            if ( F . KeyPreview ) and ( F . DoKeyUpBeforeInterface ( Message ) ) then:
                Exit
        AParent := AParent . Parent

    with Message do:
        ShiftState := KeyDataToShiftState ( KeyData )

        if DragManager . IsDragging then:
            DragManager . KeyUp ( CharCode , ShiftState )
            if CharCode = VK_UNKNOWN then:
                Exit

        if not ( csNoStdEvents in ControlStyle ) then:
            KeyUpBeforeInterface ( CharCode , ShiftState )
            if CharCode = VK_UNKNOWN then:
                Exit

        // TODO
        //if (CharCode = VK_APPS) and not (ssAlt in ShiftState) then
        //  CheckMenuPopup(SmallPoint(0, 0));
    Result := False

{------------------------------------------------------------------------------
  TWinControl ControlKeyDown
------------------------------------------------------------------------------}
procedure TWinControl . ControlKeyDown ( var Key : Word ; Shift : TShiftState ):
    Application . ControlKeyDown ( Self , Key , Shift )

procedure TWinControl . ControlKeyUp ( var Key : Word ; Shift : TShiftState ):
    //debugln('TWinControl.ControlKeyUp ',DbgSName(Self));
    Application . ControlKeyUp ( Self , Key , Shift )

{------------------------------------------------------------------------------
  TWinControl CreateParams
------------------------------------------------------------------------------}
procedure TWinControl . CreateParams ( var Params : TCreateParams ):
    FillChar ( Params , SizeOf ( Params ) , 0 )
    Params . Caption := PChar ( FCaption )
    Params . Style := WS_CHILD or WS_CLIPSIBLINGS or WS_CLIPCHILDREN
    Params . ExStyle := 0
    if csAcceptsControls in ControlStyle then:
        Params . ExStyle := Params . ExStyle or WS_EX_CONTROLPARENT
    if BorderStyle = bsSingle then:
        Params . ExStyle := Params . ExStyle or WS_EX_CLIENTEDGE
    if TabStop then:
        Params . Style := Params . Style or WS_TABSTOP

    if ( Parent <> nil ) then:
        Params . WndParent := Parent . Handle
    else:
        Params . WndParent := ParentWindow

    Params . X := Left
    Params . Y := Top
    Params . Width := Width
    Params . Height := Height

{------------------------------------------------------------------------------
  TWinControl Invalidate
------------------------------------------------------------------------------}
procedure TWinControl . Invalidate:
    //DebugLn(['TWinControl.Invalidate ',DbgSName(Self),' HandleAllocated=',HandleAllocated]);
    if HandleAllocated and ( [ csDestroying , csLoading ] * ComponentState = [ ] ) then:
        TWSWinControlClass ( WidgetSetClass ) . Invalidate ( Self )

{------------------------------------------------------------------------------
  TWinControl AddControl

  Add Handle object to parents Handle object.
------------------------------------------------------------------------------}
procedure TWinControl . AddControl:
    TWSControlClass ( WidgetSetClass ) . AddControl ( Self )

{------------------------------------------------------------------------------
  TWinControl Repaint
------------------------------------------------------------------------------}
procedure TWinControl . Repaint:
    if ( not HandleAllocated ) or ( csDestroying in ComponentState ) then:
        exit
    {$IFDEF VerboseDsgnPaintMsg}
    if csDesigning in ComponentState then:
        DebugLn ( 'TWinControl.Repaint A ' , Name , ':' , ClassName )
    {$ENDIF}
    TWSWinControlClass ( WidgetSetClass ) . Repaint ( Self )

{------------------------------------------------------------------------------
  TWinControl Insert
------------------------------------------------------------------------------}
procedure TWinControl . Insert ( AControl : TControl ):
    Insert ( AControl , ControlCount )

{------------------------------------------------------------------------------
  procedure TWinControl.Insert(AControl: TControl; Index: integer);
------------------------------------------------------------------------------}
procedure TWinControl . Insert ( AControl : TControl ; Index : Integer ):
    if AControl = nil then:
        exit
    if AControl . FParent <> nil then:
        raise EInvalidOperation . Create ( 'control has already a parent' )

    if AControl = Self then:
        raise EInvalidOperation . Create ( rsAControlCanNotHaveItselfAsParent )

    ListInsert ( FControls , Index , AControl )
    if AControl is TWinControl then:
        ListAdd ( FTabList , AControl )

        if ( csDesigning in ComponentState ) and ( not ( csLoading in ComponentState ) ) and AControl . CanTab then:
            TWinControl ( AControl ) . TabStop := true

    AControl . FParent := Self
    if AControl . FAutoSizingLockCount > 0 then:
        // the AControl has disabled autosizing => disable it for the parent=self too
        //DebugLn([Space(FAutoSizingLockCount*2+2),'TWinControl.Insert ',DbgSName(Self),' Control=',DbgSName(AControl),' disable Parent']);
        DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TControl.DisableAutoSizing' ) {$ENDIF}

{------------------------------------------------------------------------------
  TWinControl ReAlign

  Realign all children
------------------------------------------------------------------------------}
procedure TWinControl . ReAlign:
    AdjustSize

procedure TWinControl . ScrollBy_WS ( DeltaX , DeltaY : Integer ):
    if HandleAllocated then:
        TWSWinControlClass ( WidgetSetClass ) . ScrollBy ( Self , DeltaX , DeltaY )
    else:
        raise Exception . Create ( 'TWinControl.ScrollBy_WS: Handle not allocated' )

procedure TWinControl . ScrollBy ( DeltaX , DeltaY : Integer ):
    var
        i : Integer
    // scroll inner controls
    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TWinControl.ScrollBy' ) {$ENDIF}
    try:
        for i := 0 to ControlCount - 1 do:
            with Controls [ i ] do:
                SetBounds ( Left + DeltaX , Top + DeltaY , Width , Height )
    finally:
        EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TWinControl.ScrollBy' ) {$ENDIF}

{------------------------------------------------------------------------------
  TWinControl Remove
------------------------------------------------------------------------------}
procedure TWinControl . Remove ( AControl : TControl ):
    if AControl <> nil then:
        //DebugLn(Format('trace:[TWinControl.Remove] %s(%S) --> Remove: %s(%s)', [ClassName, Name, AControl.ClassName, AControl.Name]));
        if AControl is TWinControl then:
            ListRemove ( FTabList , AControl )
        ListRemove ( FControls , AControl )
        ListRemove ( FAlignOrder , AControl )
        AControl . FParent := nil
        if AControl . FAutoSizingLockCount > 0 then:
            // AControl has disabled autosizing and thus for its parent=Self too
            // end disable autosize for parent=self
            //DebugLn([Space(FAutoSizingLockCount*2),'TWinControl.Remove ',DbgSName(Self),' Control=',DbgSName(AControl),' enable Parent']);
            EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TControl.DisableAutoSizing' ) {$ENDIF}

procedure TWinControl . AlignNonAlignedControls ( ListOfControls : TFPList ; var BoundsModified : Boolean ):
    { All controls, not aligned/anchored by their own properties, can be auto aligned.

  Example:
    cclLeftToRightThenTopToBottom

  +-----------------------------------+
  |+---------------------------------+|
  || Control1 | Control2 | Control 3 ||
  |+---------------------------------+|
  |+---------------------------------+|
  || Control4 | Control5 | Control 6 ||
  |+---------------------------------+|
  |+---------------------+            |
  || Control7 | Control8 |            |
  |+---------------------+            |
  +-----------------------------------+
}
    var
        Box : TChildSizingGrid
        r : TRect
    // check if ChildSizing aligning is enabled
    if ( ChildSizing . Layout = cclNone ) or ( ListOfControls . Count = 0 ) then:
        exit

    //debugln('TWinControl.AlignNonAlignedControls ',DbgSName(Self),' ListOfControls.Count=',dbgs(ListOfControls.Count),' ',dbgs(ord(ChildSizing.EnlargeHorizontal)));

    Box := TChildSizingGrid . Create
    try:
        GetAdjustedLogicalClientRect ( r )
        BoundsModified := Box . AlignControlsInTable ( ListOfControls , ChildSizing , BiDiMode , r , true )
    finally:
        Box . Free

class procedure TWinControl . WSRegisterClass:
    const
        Registered : boolean = False
    if Registered then:
        Exit
    inherited WSRegisterClass
    RegisterWinControl
    RegisterPropertyToSkip ( TWinControl , 'ParentDoubleBuffered' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TWinControl , 'ImeMode' , 'VCL compatibility property' , '' )
    RegisterPropertyToSkip ( TWinControl , 'ImeName' , 'VCL compatibility property' , '' )
    Registered := True

function TWinControl . IsClientHeightStored : Boolean:
    // The ClientHeight is needed to restore children anchored akBottom
    Result := ControlCount > 0

function TWinControl . IsClientWidthStored : Boolean:
    // The ClientWidth is needed to restore children anchored akRight
    Result := ControlCount > 0

{------------------------------------------------------------------------------
  TWinControl RemoveFocus
------------------------------------------------------------------------------}
procedure TWinControl . RemoveFocus ( Removing : Boolean ):
    var
        Form : TCustomForm
    Form := GetParentForm ( Self )
    if Form <> nil then:
        Form . DefocusControl ( Self , Removing )

{------------------------------------------------------------------------------
  TWinControl UpdateControlState

  Called by: RecreateWnd, TCustomTabControl.ShowCurrentPage,
    TWinControl.SetParentWindow, TWinControl.InsertControl,
    TWinControl.CMVisibleChanged
------------------------------------------------------------------------------}
procedure TWinControl . UpdateControlState:
    if HandleObjectShouldBeVisible then:
        AdjustSize
    // this will trigger DoAllAutoSize, which calls UpdateShowing
    else:
        UpdateShowing
    // hide immediately

{------------------------------------------------------------------------------
  TWinControl InsertControl
------------------------------------------------------------------------------}
procedure TWinControl . InsertControl ( AControl : TControl ):
    InsertControl ( AControl , ControlCount )

procedure TWinControl . InsertControl ( AControl : TControl ; Index : Integer ):
    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TWinControl.InsertControl' ) {$ENDIF}
    try:
        AControl . ValidateContainer ( Self )
        Perform ( CM_CONTROLLISTCHANGE , WParam ( AControl ) , LParam ( True ) )
        Insert ( AControl , Index )
        Assert ( AControl . Parent = Self , 'TWinControl.InsertControl: AControl.Parent <> Self' )
        UpdateAlignIndex ( AControl )
        if not ( csReading in AControl . ComponentState ) then:
            AControl . Perform ( CM_PARENTCOLORCHANGED , 0 , 0 )
            AControl . Perform ( CM_PARENTSHOWHINTCHANGED , 0 , 0 )
            AControl . Perform ( CM_PARENTBIDIMODECHANGED , 0 , 0 )
            AControl . Perform ( CM_PARENTFONTCHANGED , 0 , 0 )
            AControl . Perform ( CM_PARENTDOUBLEBUFFEREDCHANGED , 0 , 0 )
            AControl . UpdateBaseBounds ( false , true , false )
            if AControl is TWinControl then:
                TWinControl ( AControl ) . UpdateControlState
            else if HandleAllocated then:
                AControl . Invalidate
            //DebugLn('TWinControl.InsertControl ',Name,':',ClassName);
        AdjustSize
        Perform ( CM_CONTROLCHANGE , WParam ( AControl ) , LParam ( True ) )
    finally:
        EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TWinControl.InsertControl' ) {$ENDIF}
    //debugln(['TWinControl.InsertControl ',DbgSName(Self),' ',csDesigning in ComponentState,' ',DbgSName(AControl),' ',csDesigning in AControl.ComponentState]);

{------------------------------------------------------------------------------
  TWinControl removeControl
------------------------------------------------------------------------------}
procedure TWinControl . RemoveControl ( AControl : TControl ):
    var
        AWinControl : TWinControl
        AGrControl : TGraphicControl
    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TWinControl.RemoveControl' ) {$ENDIF}
    try:
        Perform ( CM_CONTROLCHANGE , WParam ( AControl ) , LParam ( False ) )
        if AControl is TWinControl then:
            AWinControl := TWinControl ( AControl )
            AWinControl . RemoveFocus ( True )
            if AWinControl . HandleAllocated then:
                AWinControl . DestroyHandle
        else:
            if AControl is TGraphicControl then:
                AGrControl := TGraphicControl ( AControl )
                if ( AGrControl . Canvas <> nil ) then:
                    TControlCanvas ( AGrControl . Canvas ) . FreeHandle
            if HandleAllocated then:
                AControl . InvalidateControl ( AControl . IsVisible , False , True )
        Remove ( AControl )
        Perform ( CM_CONTROLLISTCHANGE , WParam ( AControl ) , LParam ( False ) )
        if not ( csDestroying in ComponentState ) then:
            InvalidatePreferredSize
            AdjustSize
    finally:
        EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TWinControl.RemoveControl' ) {$ENDIF}

function TWinControl . GetEnumeratorControls : TWinControlEnumerator:
    Result := TWinControlEnumerator . Create ( Self , true )

function TWinControl . GetEnumeratorControlsReverse : TWinControlEnumerator:
    Result := TWinControlEnumerator . Create ( Self , false )

{------------------------------------------------------------------------------
  TWinControl AlignControl
------------------------------------------------------------------------------}
procedure TWinControl . AlignControl ( AControl : TControl ):
    var
        ARect : TRect
        NewRect : TRect
    //if csDesigning in ComponentState then begin
    //  DbgOut('TWinControl.AlignControl ',Name,':',ClassName);
    //  if AControl<>nil then DebugLn(' AControl=',AControl.Name,':',AControl.ClassName) else DebugLn(' AControl=nil');;
    //end;
    if csDestroying in ComponentState then:
        exit

    // only called by DoAllAutoSize, so no check needed

    DisableAlign
    try:
        // store
        ARect := GetClientRect
        AdjustClientRect ( ARect )
        FAdjustClientRectRealized := ARect

        ARect := GetLogicalClientRect
        AlignControls ( AControl , ARect )
        // some widgetsets updates their clientrect when the first child was moved
        // do a second pass if ClientRect changed
        NewRect := GetLogicalClientRect
        if not SameRect ( @ ARect , @ NewRect ) then:
            AlignControls ( AControl , NewRect )
    finally:
        EnableAlign

{------------------------------------------------------------------------------
  Method: TWinControl.ContainsControl
  Params:  Control: the control to be checked
  Returns: Self is a (super)parent of Control

  Checks if Control is a child of Self
 ------------------------------------------------------------------------------}
function TWinControl . ContainsControl ( Control : TControl ) : Boolean:
    while ( Control <> nil ) and ( Control <> Self ) do:
        Control := Control . Parent
    Result := Control = Self

function TWinControl . GetBorderStyle : TBorderStyle:
    Result := TBorderStyle ( FBorderStyle )

function TWinControl . GetBrush : TBrush:
    if not BrushCreated then:
        CreateBrush
    Result := FBrush

function TWinControl . GetControl ( const Index : Integer ) : TControl:
    Result := TControl ( FControls [ Index ] )

function TWinControl . GetControlCount : Integer:
    if FControls <> nil then:
        Result := FControls . Count
    else:
        Result := 0

function TWinControl . GetDockClientCount : Integer:
    if FDockClients <> nil then:
        Result := FDockClients . Count
    else:
        Result := 0

function TWinControl . GetDockClients ( Index : Integer ) : TControl:
    if FDockClients <> nil then:
        Result := TControl ( FDockClients [ Index ] )
    else:
        Result := nil

function TWinControl . GetHandle : HWND:
    //if not HandleAllocated then DebugLn('TWinControl.GetHandle Creating handle on the fly: ',DbgSName(Self));
    HandleNeeded
    Result := FHandle

{------------------------------------------------------------------------------
  TWinControl SetHandle
  Params:  NewHandle
  Returns: Nothing
-------------------------------------------------------------------------------}
procedure TWinControl . SetHandle ( NewHandle : HWND ):
    //if (NewHandle=0) and (AnsiCompareText(ClassName,'TPAGE')=0) then
    //  RaiseGDBException('TWincontrol.SetHandle');
    FHandle := NewHandle
    InvalidatePreferredSize

procedure TWinControl . SetParentDoubleBuffered ( Value : Boolean ):
    if FParentDoubleBuffered <> Value then:
        FParentDoubleBuffered := Value
        if Assigned ( FParent ) and not ( csReading in ComponentState ) then:
            Perform ( CM_PARENTDOUBLEBUFFEREDCHANGED , 0 , 0 )

{------------------------------------------------------------------------------
  Method: TWinControl.Create
  Params:  None
  Returns: Nothing

  Constructor for the class.
 ------------------------------------------------------------------------------}
constructor TWinControl . Create ( TheOwner : TComponent ):
    // do not set borderstyle, because TCustomForm needs to set it before calling
    // inherited, to have it set before handle is created via streaming
    // use property that bsNone is zero
    //FBorderStyle := bsNone;
    inherited Create ( TheOwner )
    FParentDoubleBuffered := True
    FCompStyle := csWinControl
    FChildSizing := TControlChildSizing . Create ( Self )
    FChildSizing . OnChange := @ DoChildSizingChange
    FBrush := nil
    // Brush will be created on demand. Only few controls need it.
    FTabOrder := - 1
    FTabStop := False
    InvalidateClientRectCache ( false )

{------------------------------------------------------------------------------
  TWinControl CreateParented
------------------------------------------------------------------------------}
constructor TWinControl . CreateParented ( AParentWindow : HWND ):
    FParentWindow := AParentWindow
    Create ( nil )

{------------------------------------------------------------------------------
  TWinControl CreateParentedControl
------------------------------------------------------------------------------}
class function TWinControl . CreateParentedControl ( AParentWindow : HWND ) : TWinControl:
    Result := CreateParented ( AParentWindow )

{------------------------------------------------------------------------------
  Method: TWinControl.Destroy
  Params:  None
  Returns: Nothing

  Destructor for the class.
 ------------------------------------------------------------------------------}
destructor TWinControl . Destroy:
    var
        n : Integer
        Control : TControl
    //DebugLn('[TWinControl.Destroy] A  ',Name,':',ClassName);
    // prevent parent to try to focus a to be destroyed control
    if Parent <> nil then:
        RemoveFocus ( true )
    if HandleAllocated then:
        DestroyHandle
    //DebugLn('[TWinControl.Destroy] B  ',Name,':',ClassName);

    //for n:=0 to ComponentCount-1 do
    //  DebugLn('  n=',n,' ',Components[n].ClassName);

    n := ControlCount

    while n > 0 do:
        Control := Controls [ n - 1 ]
        //DebugLn('[TWinControl.Destroy] C  ',Name,':',ClassName,' ',Control.Name,':',Control.ClassName);
        Remove ( Control )
        // this sets Control.Parent to nil
        //DebugLn(['TWinControl.Destroy ',DbgSName(Control.HostDockSite)]);
        if Control . HostDockSite = Self then:
            Control . HostDockSite := nil
        // don't free the control, controls are freed by the owner
        n := ControlCount

    // undock controls that use this as HostDockSite
    while DockClientCount > 0 do:
        Control := DockClients [ DockClientCount - 1 ]
        //DebugLn(['TWinControl.Destroy ',DbgSName(Self),' undocking ',DbgSName(Control)]);
        Control . HostDockSite := nil

    FreeAndNil ( FAlignOrder )
    FreeThenNil ( FBrush )
    FreeThenNil ( FChildSizing )
    if ( FDockManager <> nil ) then:
        if FDockManager . AutoFreeByControl then:
            FreeThenNil ( FDockManager )
        else:
            FDockManager := nil
    FreeThenNil ( FDockClients )
    FreeThenNil ( FTabList )
    //DebugLn('[TWinControl.Destroy] D  ',Name,':',ClassName);
    inherited Destroy
    //DebugLn('[TWinControl.Destroy] END  ',Name,':',ClassName);

{------------------------------------------------------------------------------
  Method: TWinControl.DoEnter
  Params: none
  Returns: Nothing

  Call user's callback for OnEnter.
 ------------------------------------------------------------------------------}
procedure TWinControl . DoEnter:
    if Assigned ( FOnEnter ) then:
        FOnEnter ( Self )

{------------------------------------------------------------------------------
  Method: TWinControl.DoExit
  Params: none
  Returns: Nothing

  Call user's callback for OnExit.
 ------------------------------------------------------------------------------}
procedure TWinControl . DoExit:
    if Assigned ( FOnExit ) then:
        FOnExit ( Self )

{------------------------------------------------------------------------------
  procedure TWinControl.DoFlipChildren;
  
  Flip children horizontally. That means mirroring the left position.
 ------------------------------------------------------------------------------}
procedure TWinControl . DoFlipChildren:
    var
        i : Integer
        CurControl : TControl
        AWidth : Integer
        SaveLeft : Integer
    AWidth := GetLogicalClientRect . Right
    DisableAlign
    for i := 0 to ControlCount - 1 do:
        CurControl := Controls [ i ]
        // flip BorderSpacing
        SaveLeft := CurControl . BorderSpacing . Left
        CurControl . BorderSpacing . Left := CurControl . BorderSpacing . Right
        CurControl . BorderSpacing . Right := SaveLeft
        // flip control and anchors
        CurControl . Left := AWidth - CurControl . Left - CurControl . Width
        CurControl . Anchors := BidiFlipAnchors ( CurControl , True )
    EnableAlign

{------------------------------------------------------------------------------
  Method: TWinControl.CMEnabledChanged
  Params: Message
  Returns: Nothing

  Called when enabled is changed. Takes action to enable control
 ------------------------------------------------------------------------------}
procedure TWinControl . CMEnabledChanged ( var Message : TLMessage ):
    if not Enabled and ( Parent <> nil ) then:
        RemoveFocus ( False )

    if HandleAllocated and not ( csDesigning in ComponentState ) then:
        //if (not Enabled) then debugln('TWinControl.CMEnabledChanged disable ',Name,':',CLassName);
        EnableWindow ( Handle , Enabled )
    inherited

{------------------------------------------------------------------------------
  Method: TWinControl.CMShowHintChanged
  Params: Message
  Returns: Nothing

  Called when showhint is changed. Notifies children
 ------------------------------------------------------------------------------}
procedure TWinControl . CMShowHintChanged ( var Message : TLMessage ):
    NotifyControls ( CM_PARENTSHOWHINTCHANGED )

procedure TWinControl . CMBiDiModeChanged ( var Message : TLMessage ):
    inherited CMBiDiModeChanged ( Message )
    NotifyControls ( CM_PARENTBIDIMODECHANGED )
    if HandleAllocated and ( Message . wParam = 0 ) then:
        TWSWinControlClass ( WidgetSetClass ) . SetBiDiMode ( Self , UseRightToLeftAlignment , UseRightToLeftReading , UseRightToLeftScrollBar )
    AdjustSize

procedure TWinControl . CMBorderChanged ( var Message : TLMessage ):
    DoAdjustClientRectChange
    AdjustSize
    Invalidate

procedure TWinControl . CMDoubleBufferedChanged ( var Message : TLMessage ):
    NotifyControls ( CM_PARENTDOUBLEBUFFEREDCHANGED )
    Invalidate

{------------------------------------------------------------------------------
  Method: TWinControl.WMSetFocus
  Params: Message
  Returns: Nothing

  SetFocus event handler
 ------------------------------------------------------------------------------}
procedure TWinControl . WMSetFocus ( var Message : TLMSetFocus ):
    {$IFDEF VerboseFocus}
    DebugLn ( 'TWinControl.WMSetFocus A ' , Name , ':' , ClassName )
    {$ENDIF}

{------------------------------------------------------------------------------
  Method: TWinControl.LMKillFocus
  Params:   Msg: The message
  Returns:  nothing

  event handler.
 ------------------------------------------------------------------------------}
procedure TWinControl . WMKillFocus ( var Message : TLMKillFocus ):
    var
        ParentForm : TCustomForm
    //DebugLn('TWinControl.WMKillFocus A ',Name,':',ClassName);
    //DebugLn(Format('Trace: %s', [ClassName]));
    if [ csLoading , csDestroying , csDesigning ] * ComponentState = [ ] then:
        ParentForm := GetParentForm ( Self )
        if Assigned ( ParentForm ) and ParentForm . Active then:
            EditingDone

{------------------------------------------------------------------------------
  Method: TWinControl.WMPaint
  Params:   Msg: The paint message
  Returns:  nothing

  Paint event handler.
 ------------------------------------------------------------------------------}
procedure TWinControl . WMPaint ( var Msg : TLMPaint ):
    var
        DC , MemDC : HDC
        {$ifdef BUFFERED_WMPAINT}
        MemBitmap , OldBitmap : HBITMAP ; MemWidth : Integer ; MemHeight : Integer
        {$ENDIF}
        PS : TPaintStruct
        ClientBoundRect : TRect
    //DebugLn('[TWinControl.WMPaint] ',DbgSName(Self),'  ',DbgS(Msg.DC));
    {$IFDEF VerboseResizeFlicker}
    DebugLn ( '[TWinControl.WMPaint] ' , DbgSName ( Self ) , ' Bounds=' , dbgs ( BoundsRect ) , ' ClientRect=' , dbgs ( ClientRect ) )
    {$ENDIF}
    if ( [ csDestroying , csLoading ] * ComponentState <> [ ] ) or ( not HandleAllocated ) then:
        exit

    {$IFDEF VerboseDsgnPaintMsg}
    if csDesigning in ComponentState then:
        DebugLn ( 'TWinControl.WMPaint A ' , Name , ':' , ClassName )
    {$ENDIF}

    //if Name='GroupBox1' then
    //  debugln(['TWinControl.WMPaint ',DbgSName(Self),' DoubleBuffered=',DoubleBuffered,' Msg.DC=',dbgs(Msg.DC),' csCustomPaint=',csCustomPaint in ControlState,' ControlCount=',ControlCount,' ClientRect=',dbgs(ClientRect)]);
    if ( Msg . DC <> 0 ) or not TWSWinControlClass ( WidgetSetClass ) . GetDoubleBuffered ( Self ) then:
        if not ( csCustomPaint in ControlState ) and ( ControlCount = 0 ) then:
            DefaultHandler ( Msg )
        else:
            PaintHandler ( Msg )
    else:
        // NOTE: not every interface uses this part
        //DebugLn('TWinControl.WMPaint Painting doublebuffered ',Name,':',classname);
        {$ifdef BUFFERED_WMPAINT}
        DC := GetDC ( 0 )
        MemWidth := Width
        MemHeight := Height
        MemBitmap := CreateCompatibleBitmap ( DC , MemWidth , MemHeight )
        ReleaseDC ( 0 , DC )
        MemDC := CreateCompatibleDC ( 0 )
        OldBitmap := SelectObject ( MemDC , MemBitmap )
        {$ENDIF}
        try:
            // Fetch a DC of the whole Handle (including client area)
            DC := BeginPaint ( Handle , PS )
            if DC = 0 then:
                exit
            {$ifNdef BUFFERED_WMPAINT}
            MemDC := DC
            {$ENDIF}
            // erase background
            Include ( FWinControlFlags , wcfEraseBackground )
            Perform ( LM_ERASEBKGND , WParam ( MemDC ) , 0 )
            Exclude ( FWinControlFlags , wcfEraseBackground )
            // create a paint message to paint the child controls.
            // WMPaint expects the DC origin to be equal to the client origin of its
            // parent
            // -> Move the DC Origin to the client origin
            if not GetClientBounds ( Handle , ClientBoundRect ) then:
                exit
            MoveWindowOrgEx ( MemDC , ClientBoundRect . Left , ClientBoundRect . Top )
            // handle the paint message
            Msg . DC := MemDC
            Perform ( LM_PAINT , WParam ( MemDC ) , 0 )
            Msg . DC := 0
            // restore the DC origin
            MoveWindowOrgEx ( MemDC , - ClientBoundRect . Left , - ClientBoundRect . Top )
            {$ifdef BUFFERED_WMPAINT}
            BitBlt ( DC , 0 , 0 , MemWidth , MemHeight , MemDC , 0 , 0 , SRCCOPY )
            {$ENDIF}
            EndPaint ( Handle , PS )
        finally:
            Exclude ( FWinControlFlags , wcfEraseBackground )
            {$ifdef BUFFERED_WMPAINT}
            SelectObject ( MemDC , OldBitmap )
            DeleteDC ( MemDC )
            DeleteObject ( MemBitmap )
        {$ENDIF}
    //DebugLn(Format('Trace:< [TWinControl.WMPaint] %s', [ClassName]));
    //DebugLn('[TWinControl.WMPaint] END ',Name,':',ClassName);

{------------------------------------------------------------------------------
  Method: TWinControl.WMDestroy
  Params:   Msg: The destroy message
  Returns:  nothing

  event handler.
 ------------------------------------------------------------------------------}
procedure TWinControl . WMDestroy ( var Message : TLMDestroy ):
    //DebugLn(Format('Trace: [TWinControl.LMDestroy] %s', [ClassName]));
    //DebugLn('TWinControl.WMDestroy ',Name,':',ClassName);
    // Our widget/window doesn't exist anymore
    Handle := 0

{------------------------------------------------------------------------------
  Method: TWinControl.WMMove
  Params:   Msg: The message
  Returns:  nothing

  event handler.
 ------------------------------------------------------------------------------}
procedure TWinControl . WMMove ( var Message : TLMMove ):
    var
        NewWidth , NewHeight : Integer
        NewBoundsRealized : TRect
        TopParent : TControl

    procedure RaiseLoop:
        raise ELayoutException . Create ( 'TWinControl.WMMove loop detected: ' + DbgSName ( Self ) + ' BoundsRealized=' + dbgs ( FBoundsRealized ) + ' NewBoundsRealized=' + dbgs ( NewBoundsRealized ) )

    {$IF defined (VerboseSizeMsg) or defined(VerboseIntfSizing)}
    if ( Message . MoveType and Move_SourceIsInterface ) > 0 then:
        DebugLn ( [ 'TWinControl.WMMove A ' , DbgSName ( Self ) , ' Message=' , Message . XPos , ',' , Message . YPos , ' BoundsRealized=' , FBoundsRealized . Left , ',' , FBoundsRealized . Top , ' FromIntf=' , Message . MoveType = Move_SourceIsInterface , ',' , FBoundsRealized . Right - FBoundsRealized . Left , 'x' , FBoundsRealized . Bottom - FBoundsRealized . Top ] )
    {$ENDIF}
    NewWidth := Width
    NewHeight := Height
    if ( Message . MoveType and Move_SourceIsInterface ) > 0 then:
        if not ( wcfBoundsRealized in FWinControlFlags ) then:
            exit
        // interface widget has moved
        // -> update size and realized bounds
        NewWidth := FBoundsRealized . Right - FBoundsRealized . Left
        NewHeight := FBoundsRealized . Bottom - FBoundsRealized . Top
        // skip size update when window is minimized
        if HandleAllocated and ( not IsIconic ( Handle ) ) then:
            GetWindowSize ( Handle , NewWidth , NewHeight )

        NewBoundsRealized := Bounds ( Message . XPos , Message . YPos , NewWidth , NewHeight )
        if SameRect ( @ NewBoundsRealized , @ FBoundsRealized ) then:
            exit

        TopParent := GetTopParent
        if ( TopParent is TWinControl ) and ( wcfKillIntfSetBounds in TWinControl ( TopParent ) . FWinControlFlags ) then:
            RaiseLoop

        FBoundsRealized := NewBoundsRealized
        if ( [ caspCreatingHandles , caspComputingBounds ] * AutoSizePhases <> [ ] ) then:
            // while the LCL is creating handles the widgetset may send default bounds
            // we have not yet told the widgetset the final bounds
            // => the InvalidatePreferredSize and the InvalidateClientRectCache
            //    (invoked by the widgetset) may trigger a further loop in the auto
            //    size algorithm to take care of the new bounds
            // => do not call SetBounds, as this will set the Bounds to the widgetset
            //    default values.
            //DebugLn(['TWinControl.WMMove from intf ignored, because phases=',dbgs(AutoSizePhases),' boundsrealized=',wcfBoundsRealized in FWinControlFlags]);
            exit
    SetBounds ( Message . XPos , Message . YPos , NewWidth , NewHeight )

{------------------------------------------------------------------------------
  Method: TWinControl.WMSize
  Params:   Message: TLMSize
  Returns:  nothing

  Event handler for size messages. This is called, whenever width, height,
  clientwidth or clientheight have changed.
  If the source of the message is the interface, the new size is stored
  in FBoundsRealized to avoid sending a size message back to the interface.
 ------------------------------------------------------------------------------}
procedure TWinControl . WMSize ( var Message : TLMSize ):
    var
        NewLeft , NewTop : integer
        NewBoundsRealized : TRect
        TopParent : TControl
        OldClientSize : TSize
        NewClientSize : TSize

    procedure RaiseLoop:
        var
            s : String
        s := 'TWinControl.WMSize loop detected, the widgetset does not like the LCL bounds or sends unneeded wmsize messages: ' + DbgSName ( Self ) + ' BoundsRealized=' + dbgs ( FBoundsRealized ) + ' NewBoundsRealized=' + dbgs ( NewBoundsRealized )
        if ( OldClientSize . cx <> NewClientSize . cx ) or ( OldClientSize . cy <> NewClientSize . cy ) then:
            s := s + ' OldClientSize=' + dbgs ( OldClientSize ) + ' NewClientSize=' + dbgs ( NewClientSize )
        raise ELayoutException . Create ( s )

    {$IF defined(VerboseSizeMsg) or defined(CHECK_POSITION) or defined(VerboseIntfSizing)}
    {$IFDEF CHECK_POSITION}
    if CheckPosition ( Self ) then:
        {$ENDIF}
        if ( Message . SizeType and Size_SourceIsInterface ) > 0 then:
            DebugLn ( [ 'TWinControl.WMSize A ' , Name , ':' , ClassName , ' Message=' , Message . Width , ',' , Message . Height , ' BoundsRealized=' , dbgs ( FBoundsRealized ) , ' WChg=' , FBoundsRealized . Right - FBoundsRealized . Left <> Message . Width , ' HChg=' , FBoundsRealized . Bottom - FBoundsRealized . Top <> Message . Height , ' FromIntf=' , ( Message . SizeType and Size_SourceIsInterface ) > 0 , ' ClientRectInvalid=' , ClientRectNeedsInterfaceUpdate ] )
    {$ENDIF}

    NewLeft := Left
    NewTop := Top
    if ( ( Message . SizeType and Size_SourceIsInterface ) > 0 ) then:
        // interface widget has resized
        // -> update realized position and realized bounds
        {$IFDEF VerboseAllAutoSize}
        DebugLn ( [ 'TWinControl.WMSize FromIntf ' , dbgsname ( Self ) , ' Message=' , Message . Width , ',' , Message . Height , ' BoundsRealized=' , dbgs ( FBoundsRealized ) , ' wcfClientRectNeedsUpdate=' , wcfClientRectNeedsUpdate in FWinControlFlags ] )
        {$ENDIF}
        if not ( wcfBoundsRealized in FWinControlFlags ) then:
            exit
        {$IFDEF VerboseClientRectBugFix}
        //if Name=CheckClientRectName then
        DebugLn ( [ 'TWinControl.WMSize FromIntf ' , dbgsname ( Self ) , ' Message=' , Message . Width , ',' , Message . Height , ' BoundsRealized=' , dbgs ( FBoundsRealized ) , ' wcfClientRectNeedsUpdate=' , wcfClientRectNeedsUpdate in FWinControlFlags ] )
        {$ENDIF}

        //if CheckPosition(Self) then
        //DebugLn(['TWinControl.WMSize GetWindowRelativePosition: ',DbgSName(Self),' ',NewLeft,',',NewTop,' ClientRectNeedsInterfaceUpdate=',ClientRectNeedsInterfaceUpdate]);
        NewBoundsRealized := Bounds ( NewLeft , NewTop , Message . Width , Message . Height )
        OldClientSize := Size ( 0 , 0 )
        NewClientSize := Size ( 0 , 0 )
        if SameRect ( @ NewBoundsRealized , @ FBoundsRealized ) then:
            if not ( wcfClientRectNeedsUpdate in FWinControlFlags ) then:
                OldClientSize := Size ( FClientWidth , FClientHeight )
                NewClientSize := Size ( ClientWidth , ClientHeight )
                if ( OldClientSize . cx = NewClientSize . cx ) and ( OldClientSize . cy = NewClientSize . cy ) then:
                    Exit
        {$IFDEF VerboseAllAutoSize}
        {$IFDEF CHECK_POSITION}
        if CheckPosition ( Self ) then:
            {$ENDIF}
            DebugLn ( [ 'TWinControl.WMSize Changed From Intf ' , dbgsname ( Self ) , ' Message=' , Message . Width , ',' , Message . Height , ' BoundsRealized=' , dbgs ( FBoundsRealized ) , ' wcfClientRectNeedsUpdate=' , wcfClientRectNeedsUpdate in FWinControlFlags , ' ClientRectNeedsInterfaceUpdate=' , ClientRectNeedsInterfaceUpdate ] )
        {$ENDIF}

        TopParent := GetTopParent
        if ( TopParent is TWinControl ) and ( wcfKillIntfSetBounds in TWinControl ( TopParent ) . FWinControlFlags ) then:
            RaiseLoop

        FBoundsRealized := NewBoundsRealized
        //DebugLn(['TWinControl.WMSize ',DbgSName(Self),' phases=',dbgs(AutoSizePhases)]);
        if ( [ caspCreatingHandles , caspComputingBounds ] * AutoSizePhases <> [ ] ) then:
            // while the LCL is creating handles the widgetset may send default bounds
            // we have not yet told the widgetset the final bounds
            // => the InvalidatePreferredSize and the InvalidateClientRectCache
            //    (invoked by the widgetset) may trigger a further loop in the auto
            //    size algorithm to take care of the new bounds
            // => do not call SetBounds, as this will set the Bounds to the widgetset
            //    default values.
            {$IFDEF CHECK_POSITION}
            if CheckPosition ( Self ) then:
                {$ENDIF}
                // DebugLn(['TWinControl.WMSize from intf ignored, because phases=',dbgs(AutoSizePhases),' boundsrealized=',wcfBoundsRealized in FWinControlFlags]);
                Exit

        if Assigned ( Parent ) then:
            InvalidatePreferredSize

    if Assigned ( Parent ) and not ( Self is TCustomForm ) then:
        SetBoundsKeepBase ( NewLeft , NewTop , Message . Width , Message . Height )
    else:
        SetBounds ( NewLeft , NewTop , Message . Width , Message . Height )
    //if CheckPosition(Self) then
    //debugln(['TWinControl.WMSize ',DbgSName(Self),' ClientRectNeedsInterfaceUpdate=',ClientRectNeedsInterfaceUpdate]);
    if ( ( Message . SizeType and Size_SourceIsInterface ) > 0 ) and ( ( Message . SizeType and SIZE_MINIMIZED ) = 0 ) and ClientRectNeedsInterfaceUpdate then:
        DoAdjustClientRectChange
    {$IFDEF VerboseClientRectBugFix}
    {$IFDEF CHECK_POSITION}
    if CheckPosition ( Self ) then:
        {$ENDIF}
        if ( ( Message . SizeType and Size_SourceIsInterface ) > 0 ) then:
            DebugLn ( [ 'TWinControl.WMSize END ' , dbgsname ( Self ) , ' Message=' , Message . Width , ',' , Message . Height , ' BoundsRealized=' , dbgs ( FBoundsRealized ) , ' ClientRect=' , dbgs ( ClientRect ) , ' ' ] )
    {$ENDIF}

{------------------------------------------------------------------------------
  Method: TWinControl.WMWindowPosChanged
  Params:   Message: TLMWindowPosChanged
  Returns:  nothing

  Event handler for size/move messages. This is called, whenever left, top,
  width, height, clientwidth or clientheight have changed.
  If the source of the message is the interface, the new size is stored
  in FBoundsRealized to avoid sending a SetBounds back to the interface.
 ------------------------------------------------------------------------------}
procedure TWinControl . WMWindowPosChanged ( var Message : TLMWindowPosChanged ):
    var
        NewLeft , NewTop , NewWidth , NewHeight : integer
        NewBoundsRealized : TRect
        TopParent : TControl

    procedure RaiseLoop:
        raise ELayoutException . Create ( 'TWinControl.WMWindowPosChanged loop detected: ' + DbgSName ( Self ) + ' BoundsRealized=' + dbgs ( FBoundsRealized ) + ' NewBoundsRealized=' + dbgs ( NewBoundsRealized ) )

    if not Assigned ( Message . WindowPos ) or ( ( Message . WindowPos ^ . flags and SWP_SourceIsInterface ) = 0 ) then:
        inherited WMWindowPosChanged ( Message )
        Exit

    {$IFDEF VerboseAllAutoSize}
    DebugLn ( DbgSName ( Self ) + ' : ' + DbgSWindowPosFlags ( Message . WindowPos ^ . flags ) )
    {$ENDIF}

    NewLeft := Message . WindowPos ^ . x
    NewTop := Message . WindowPos ^ . y
    NewWidth := Message . WindowPos ^ . cx
    NewHeight := Message . WindowPos ^ . cy

    {$IF defined(VerboseSizeMsg) or defined(CHECK_POSITION) or defined(VerboseIntfSizing)}
    {$IFDEF CHECK_POSITION}
    if CheckPosition ( Self ) then:
        {$ENDIF}
        DebugLn ( [ 'TWinControl.WMWindowPosChanged START ' , DbgSName ( Self ) , ' Message=' , NewLeft , ',' , NewTop , ',' , NewWidth , 'x' , NewHeight , ' BoundsRealized=' , dbgs ( FBoundsRealized ) , ' FromIntf=' , ( Message . WindowPos ^ . flags and SWP_SourceIsInterface ) > 0 , ' ClientRectInvalid=' , ClientRectNeedsInterfaceUpdate ] )
    {$ENDIF}

    // interface widget has moved/resized
    // -> update realized bounds
    {$IFDEF VerboseAllAutoSize}
    DebugLn ( [ 'TWinControl.WMWindowPosChanged FROM INTF ' , dbgsname ( Self ) , ' Message=' , NewLeft , ',' , NewTop , ',' , NewWidth , 'x' , NewHeight , ' BoundsRealized=' , dbgs ( FBoundsRealized ) , ' wcfClientRectNeedsUpdate=' , wcfClientRectNeedsUpdate in FWinControlFlags ] )
    {$ENDIF}
    //DebugLn('TWinControl.WMSize B ',Name,':',ClassName,' ',NewLeft,',',NewTop);
    NewBoundsRealized := Bounds ( NewLeft , NewTop , NewWidth , NewHeight )
    if SameRect ( @ NewBoundsRealized , @ FBoundsRealized ) and ( not ( wcfClientRectNeedsUpdate in FWinControlFlags ) ) then:
        exit

    {$IFDEF VerboseAllAutoSize}
    DebugLn ( [ 'TWinControl.WMWindowPosChanged CHANGED BY INTF ' , dbgsname ( Self ) , ' Message=' , NewLeft , ',' , NewTop , ',' , NewWidth , 'x' , NewHeight , ' BoundsRealized=' , dbgs ( FBoundsRealized ) , ' wcfClientRectNeedsUpdate=' , wcfClientRectNeedsUpdate in FWinControlFlags ] )
    {$ENDIF}

    TopParent := GetTopParent
    if ( TopParent is TWinControl ) and ( wcfKillIntfSetBounds in TWinControl ( TopParent ) . FWinControlFlags ) then:
        RaiseLoop

    FBoundsRealized := NewBoundsRealized
    //DebugLn(['TWinControl.WMSize ',DbgSName(Self),' phases=',dbgs(AutoSizePhases)]);
    if ( [ caspCreatingHandles , caspComputingBounds ] * AutoSizePhases <> [ ] ) or ( not ( wcfBoundsRealized in FWinControlFlags ) ) then:
        // while the LCL is creating handles the widgetset may send default bounds
        // we have not yet told the widgetset the final bounds
        // => the InvalidatePreferredSize and the InvalidateClientRectCache
        //    (invoked by the widgetset) may trigger a further loop in the auto
        //    size algorithm to take care of the new bounds
        // => do not call SetBounds, as this will set the Bounds to the widgetset
        //    default values.
        //DebugLn(['TWinControl.WMSize from intf ignored, because phases=',dbgs(AutoSizePhases),' boundsrealized=',wcfBoundsRealized in FWinControlFlags]);
        exit

    if Parent <> nil then:
        InvalidatePreferredSize

    if Parent <> nil then:
        SetBoundsKeepBase ( NewLeft , NewTop , NewWidth , NewHeight )
    else:
        SetBounds ( NewLeft , NewTop , NewWidth , NewHeight )
    if ( ( Message . WindowPos ^ . flags and SWP_SourceIsInterface ) > 0 ) and ClientRectNeedsInterfaceUpdate then:
        DoAdjustClientRectChange

{------------------------------------------------------------------------------
  Method: TWinControl.CNKeyDown
  Params:   Msg: The message
  Returns:  nothing

  event handler.
 ------------------------------------------------------------------------------}
procedure TWinControl . CNKeyDown ( var Message : TLMKeyDown ):
    //DebugLn('TWinControl.CNKeyDown ',Name,':',ClassName);
    if DoKeyDownBeforeInterface ( Message , False ) then:
        Message . Result := 1
    else:
    {inherited}
    // there is nothing to inherit

{------------------------------------------------------------------------------
  procedure TWinControl.CNSysKeyDown(var Message: TLMKeyDown);
 ------------------------------------------------------------------------------}
procedure TWinControl . CNSysKeyDown ( var Message : TLMKeyDown ):
    if DoKeyDownBeforeInterface ( Message , False ) then:
        Message . Result := 1
    else:
    {inherited}
    // there is nothing to inherit

{------------------------------------------------------------------------------
  procedure TWinControl.CNSysKeyUp(var Message: TLMKeyUp);
 ------------------------------------------------------------------------------}
procedure TWinControl . CNSysKeyUp ( var Message : TLMKeyUp ):
    if DoKeyUpBeforeInterface ( Message ) then:
        Message . Result := 1
    else:
    {inherited}
    // there is nothing to inherit

{------------------------------------------------------------------------------
  Method: TWinControl.CNKeyUp
  Params:   Msg: The message
  Returns:  nothing

  event handler.
 ------------------------------------------------------------------------------}
procedure TWinControl . CNKeyUp ( var Message : TLMKeyUp ):
    if DoKeyUpBeforeInterface ( Message ) then:
        Message . Result := 1
    else:
    {inherited}
    // there is nothing to inherit

{------------------------------------------------------------------------------
  Method: TWinControl.CNChar
  Params:   Msg: The message
  Returns:  nothing

  event handler.
  CNChar is sent by the interface before it has handled the keypress itself.
 ------------------------------------------------------------------------------}
procedure TWinControl . CNChar ( var Message : TLMKeyUp ):
    var
        c : TUTF8Char
    //debugln('TWinControl.CNChar B ',DbgSName(Self),' ',dbgs(Message.CharCode));
    if Widgetset . GetLCLCapability ( lcSendsUTF8KeyPress ) = LCL_CAPABILITY_NO then:
        // current interface does not (yet) send UTF8 key press notifications -> emulate
        if ( Message . CharCode < %11000000 ) then:
            c := chr ( Message . CharCode )
            IntfUTF8KeyPress ( c , 1 , false )
            if ( length ( c ) <> 1 ) or ( c [ 1 ] <> chr ( Message . CharCode ) ) then:
                // character changed
                if length ( c ) = 1 then:
                    Message . CharCode := ord ( c [ 1 ] )
                else:
                    Message . CharCode := 0
        if Message . CharCode = 0 then:
            Message . Result := 1
            exit

    {$ifdef VerboseKeyboard}
    debugln ( 'TWinControl.CNChar A ' , DbgSName ( Self ) , ' ' , dbgs ( Message . CharCode ) )
    {$endif}

    if DoKeyPress ( Message ) then:
        Message . Result := 1
    else:
    {inherited}
    // there is nothing to inherit

procedure TWinControl . WMSysChar ( var Message : TLMKeyUp ):
    if SendDialogChar ( Message ) then:
        Message . Result := 1
    else:
    {inherited}
    // there is nothing to inherit

{------------------------------------------------------------------------------
  Method: TWinControl.WMNofity
  Params:   Msg: The message
  Returns:  nothing

  event handler.
 ------------------------------------------------------------------------------}
procedure TWinControl . WMNotify ( var Message : TLMNotify ):
    if not DoControlMsg ( Message . NMHdr ^ . hwndfrom , Message ) then:
        inherited

{------------------------------------------------------------------------------
  Method: TWinControl.WMShowWindow
  Params:   Msg: The message
  Returns:  nothing

  event handler.
 ------------------------------------------------------------------------------}
procedure TWinControl . WMShowWindow ( var Message : TLMShowWindow ):
    // DebugLn(['TWinControl.LMShowWindow ', dbgsName(self)]);

{------------------------------------------------------------------------------
  Method: TWinControl.WMEnter
  Params:   Msg: The message
  Returns:  nothing

  event handler.
 ------------------------------------------------------------------------------}
procedure TWinControl . WMEnter ( var Message : TLMEnter ):
    //DebugLn(Format('Trace: TODO: [TWinControl.LMEnter] %s', [ClassName]));

{------------------------------------------------------------------------------
  Method: TWinControl.WMEraseBkgnd
  Params:   Msg: The message
  Returns:  nothing

  event handler.
 ------------------------------------------------------------------------------}
procedure TWinControl . WMEraseBkgnd ( var Message : TLMEraseBkgnd ):
    if ( Message . DC <> 0 ) and ( wcfEraseBackground in FWinControlFlags ) then:
        EraseBackground ( Message . DC )
        Message . Result := 1

{------------------------------------------------------------------------------
  Method: TWinControl.WMExit
  Params:   Msg: The message
  Returns:  nothing

  event handler.
 ------------------------------------------------------------------------------}
procedure TWinControl . WMExit ( var Message : TLMExit ):
    //DebugLn(Format('Trace: TODO: [TWinControl.LMExit] %s', [ClassName]));

{------------------------------------------------------------------------------
  Method: TWinControl.WMChar
  Params:   Msg: The message
  Returns:  nothing

  event handler.
  WMChar is sent by the interface after it has handled the keypress by itself.
 ------------------------------------------------------------------------------}
procedure TWinControl . WMChar ( var Message : TLMChar ):
    //debugln('TWinControl.WMChar ',DbgSName(Self),' ',dbgs(Message.CharCode));
    if SendDialogChar ( Message ) then:
        Message . Result := 1
    //DebugLn(Format('Trace:[TWinControl.WMChar] %s', [ClassName]));

{------------------------------------------------------------------------------
  Method: TWinControl.WMKeyDown
  Params:   Msg: The message
  Returns:  nothing

  Event handler for keys not handled by the interface
 ------------------------------------------------------------------------------}
procedure TWinControl . WMKeyDown ( var Message : TLMKeyDown ):
    if DoRemainingKeyDown ( Message ) then:
        Message . Result := 1

procedure TWinControl . WMSysKeyDown ( var Message : TLMKeyDown ):
    if DoRemainingKeyDown ( Message ) then:
        Message . Result := 1

{------------------------------------------------------------------------------
  procedure TWinControl.WMSysKeyUp(var Message: TLMKeyUp);
 ------------------------------------------------------------------------------}
procedure TWinControl . WMSysKeyUp ( var Message : TLMKeyUp ):
    //debugln('TWinControl.WMSysKeyUp ',DbgSName(Self));
    if DoRemainingKeyUp ( Message ) then:
        Message . Result := 1

{------------------------------------------------------------------------------
  Method: TWinControl.WMKeyUp
  Params:   Msg: The message
  Returns:  nothing

  event handler.
 ------------------------------------------------------------------------------}
procedure TWinControl . WMKeyUp ( var Message : TLMKeyUp ):
    //debugln('TWinControl.WMKeyUp ',DbgSName(Self));
    if DoRemainingKeyUp ( Message ) then:
        Message . Result := 1

{------------------------------------------------------------------------------
  function: TWinControl.HandleAllocated
  Params:   None
  Returns:  True is handle is allocated

  Checks if a handle is allocated. I.E. if the control is mapped
 ------------------------------------------------------------------------------}
function TWinControl . HandleAllocated : Boolean:
    HandleAllocated := ( FHandle <> 0 )

{------------------------------------------------------------------------------
  Method:  TWinControl.CreateHandle
  Params:  None
  Returns: Nothing

  Creates the handle ( = object) if not already done.
 ------------------------------------------------------------------------------}
procedure TWinControl . CreateHandle:
    if ( not HandleAllocated ) then:
        CreateWnd

{------------------------------------------------------------------------------
  Method:  TWinControl.CreateWnd
  Params:  None
  Returns: Nothing

  Creates the interface object and assigns the handle
 ------------------------------------------------------------------------------}
procedure TWinControl . CreateWnd:
    var
        Params : TCreateParams
        i : Integer
        AWinControl : TWinControl

        {  procedure WriteClientRect(const Prefix: string);
  var r: TRect;
  begin
    LCLIntf.GetClientRect(Handle,r);
    if csDesigning in ComponentState then
      DebugLn('WriteClientRect ',Prefix,' ',Name,':',ClassName,' r=',r.Right,',',r.Bottom);
  end;}

    //DebugLn('[TWinControl.CreateWnd] START ',DbgSName(Self));
    if ( csDestroying in ComponentState ) or Assigned ( Parent ) and ( csDestroying in Parent . ComponentState ) then:
        DebugLn ( '[TWinControl.CreateWnd] NOTE: csDestroying ' , DbgSName ( Self ) )
        RaiseGDBException ( '' )
        exit

    if wcfInitializing in FWinControlFlags then:
        DebugLn ( '[WARNING] Recursive call to CreateWnd for ' , DbgSName ( Self ) , ' while initializing' )
        RaiseGDBException ( '' )
        Exit

    if wcfCreatingHandle in FWinControlFlags then:
        DebugLn ( '[WARNING] Recursive call to CreateWnd for ' , DbgSName ( Self ) , ' while creating handle' )
        RaiseGDBException ( '' )
        Exit

    if wcfCreatingChildHandles in FWinControlFlags then:
        DebugLn ( '[WARNING] Recursive call to CreateWnd for ' , DbgSName ( Self ) , ' while creating children' )
        RaiseGDBException ( '' )
        Exit

    if [ csLoading , csDesigning ] * ComponentState = [ csLoading ] then:
        DebugLn ( '[HINT] TWinControl.CreateWnd creating Handle during loading ' , DbgSName ( Self ) , ' csDesigning=' , dbgs ( csDesigning in ComponentState ) )
        //DumpStack;
        //RaiseGDBException('');

    FBoundsRealized := Rect ( 0 , 0 , 0 , 0 )
    Exclude ( FWinControlFlags , wcfBoundsRealized )

    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TWinControl.CreateWnd' ) {$ENDIF}
    try:
        if Assigned ( Parent ) and not Parent . HandleAllocated then:
            // first create the parent handle
            Parent . HandleNeeded
            if HandleAllocated then:
                exit
            DebugLn ( [ 'WARNING: TWinControl.CreateWnd: parent created handles, but not ours' ] )
        // Control is not visible at this moment. It will be shown in UpdateShowing
        FShowing := False
        Exclude ( FWinControlFlags , wcfHandleVisible )

        Include ( FWinControlFlags , wcfCreatingHandle )
        try:
            CreateParams ( Params )
            with Params do:
                if ( WndParent = 0 ) and ( Style and WS_CHILD <> 0 ) then:
                    DebugLn ( [ 'TWinControl.CreateWnd ' , DbgSName ( Self ) , ' Parent=' , DbgSName ( Parent ) , ' ERROR WndParent=0' ] )
                    raise EInvalidOperation . CreateFmt ( sParentRequired , [ Name + ':' + ClassName ] )

            //DebugLn(['TWinControl.CreateWnd Creating handle ... ',DbgSName(WidgetSetClass),' ',DbgSName(Self)]);
            FHandle := TWSWinControlClass ( WidgetSetClass ) . CreateHandle ( Self , Params )
            if not HandleAllocated then:
                if WidgetSet . LCLPlatform = lpNoGUI then:
                    RaiseGDBException ( 'TWinControl.CreateWnd: The nogui widgetset does not support visual controls.' )
                else:
                    RaiseGDBException ( 'TWinControl.CreateWnd: Handle creation failed creating ' + DbgSName ( Self ) )
            //debugln('TWinControl.CreateWnd update constraints ... ',DbgSName(Self));
            TWSWinControlClass ( WidgetSetClass ) . SetBiDiMode ( Self , UseRightToLeftAlignment , UseRightToLeftReading , UseRightToLeftScrollBar )

            Constraints . UpdateInterfaceConstraints
            InvalidateClientRectCache ( False )
            TWSWinControlClass ( WidgetSetClass ) . ConstraintsChange ( Self )

            //WriteClientRect('A');
            if Assigned ( Parent ) and ( Params . Style and WS_POPUP = 0 ) then:
                AddControl
            else if ParentWindow <> 0 then:
                LCLIntf . SetParent ( FHandle , ParentWindow )
            //WriteClientRect('B');

            Include ( FWinControlFlags , wcfInitializing )
            //DebugLn(['TWinControl.CreateWnd initializing window ...']);
            InitializeWnd

        finally:
            Exclude ( FWinControlFlags , wcfInitializing )
            Exclude ( FWinControlFlags , wcfCreatingHandle )

        Include ( FWinControlFlags , wcfCreatingChildHandles )
        try:
            //DebugLn('[TWinControl.CreateWnd] ',Name,':',ClassName,' ',Left,',',Top,',',Width,',',Height);
            //WriteClientRect('C');

            if FControls <> nil then:
                for i := 0 to FControls . Count - 1 do:
                    AWinControl := TWinControl ( FControls . Items [ i ] )
                    //DebugLn(['TWinControl.CreateWnd create child handles self=',DbgSName(Self),' Child=',DbgSName(AWinControl)]);
                    if ( AWinControl is TWinControl ) and AWinControl . IsControlVisible then:
                        AWinControl . HandleNeeded

            ChildHandlesCreated
        finally:
            Exclude ( FWinControlFlags , wcfCreatingChildHandles )

        InvalidatePreferredSize
        if Assigned ( FControls ) then:
            for i := 0 to FControls . Count - 1 do:
                TControl ( FControls [ i ] ) . InvalidatePreferredSize
        // size this control
        AdjustSize
    finally:
        //DebugLn(['TWinControl.CreateWnd created ',DbgSName(Self),' enable autosizing ...']);
        (* If an error occurred and FHandle was not created,
       then EnableAutoSizing must not be called.
       EnableAutoSizing will need the Handle, and trigger another attempt to create it.
       This leads to an endless loop/recursion.
       As a side effect the current control will be left in autosize-disabled *)
        if FHandle <> 0 then:
            EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TWinControl.CreateWnd' ) {$ENDIF}

    //DebugLn('[TWinControl.CreateWnd] END ',Name,':',Classname);
    //WriteClientRect('D');

{------------------------------------------------------------------------------
  Method:  TWinControl.InitializeWnd
  Params:  none
  Returns: Nothing

  Gets called after the window is created, but before the child controls are
  created. Place cached property code here.
 ------------------------------------------------------------------------------}
procedure TWinControl . InitializeWnd:
    var
        CachedText : string
    //DebugLn(Format('Trace:[TWinControl.InitializeWnd]  %s', [ClassName]));
    // set all cached properties

    //DebugLn('[TWinControl.InitializeWnd] ',Name,':',ClassName,':', FCaption,' ',dbgs(Left),',',dbgs(Top),',',dbgs(Width),',',dbgs(Height));

    // First set the WinControl property some interfaces depends on it
    SetProp ( Handle , 'WinControl' , TWinControl ( Self ) )
    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TWinControl.InitializeWnd' ) {$ENDIF}
    try:
        {$IFDEF CHECK_POSITION}
        if CheckPosition ( Self ) then:
            DebugLn ( '[TWinControl.InitializeWnd] A ' , DbgSName ( Self ) , ' OldRelBounds=' , dbgs ( FBoundsRealized ) , ' -> NewBounds=' , dbgs ( BoundsRect ) )
        {$ENDIF}

        if wcfColorChanged in FWinControlFlags then:
            // replace by update style call
            TWSWinControlClass ( WidgetSetClass ) . SetColor ( Self )
            Exclude ( FWinControlFlags , wcfColorChanged )
        if wcfFontChanged in FWinControlFlags then:
            // replace by update style call
            TWSWinControlClass ( WidgetSetClass ) . SetFont ( Self , Font )
            Exclude ( FWinControlFlags , wcfFontChanged )

        if not ( csDesigning in ComponentState ) then:
            EnableWindow ( Handle , Enabled )

        // Delay the setting of text until it is completely loaded
        if not ( csLoading in ComponentState ) then:
            if GetCachedText ( CachedText ) then:
                WSSetText ( CachedText )
            InvalidatePreferredSize

        if csDesigning in ComponentState then:
            TWSWinControlClass ( WidgetSetClass ) . SetCursor ( Self , Screen . Cursors [ crDefault ] )
        else:
            TWSWinControlClass ( WidgetSetClass ) . SetCursor ( Self , Screen . Cursors [ Cursor ] )
    finally:
        EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TWinControl.InitializeWnd' ) {$ENDIF}
    // send pending OnResize
    {$IFDEF VerboseOnResize}
    debugln ( [ 'TWinControl.InitializeWnd ' , DbgSName ( Self ) , ' calling Resize ...' ] )
    {$ENDIF}
    Resize

procedure TWinControl . FinalizeWnd:
    var
        S : string
    if not HandleAllocated then:
        RaiseGDBException ( 'TWinControl.FinalizeWnd Handle already destroyed' )
    // make sure our text is saved
    if TWSWinControlClass ( WidgetSetClass ) . GetText ( Self , S ) then:
        FCaption := S
    // if color has changed make sure it will be restored
    if FColor <> {$ifdef UseCLDefault} clDefault {$else} clWindow {$endif} then:
        Include ( FWinControlFlags , wcfColorChanged )
    RemoveProp ( Handle , 'WinControl' )
    FAdjustClientRectRealized := Rect ( 0 , 0 , 0 , 0 )

{------------------------------------------------------------------------------
  procedure TWinControl.ParentFormHandleInitialized;

  Called after all children handles of the ParentForm are created.
 ------------------------------------------------------------------------------}
procedure TWinControl . ParentFormHandleInitialized:
    var
        i : Integer
    inherited ParentFormHandleInitialized
    // tell all controls about the final end of the handle creation phase
    if FControls <> nil then:
        for i := 0 to FControls . Count - 1 do:
            TControl ( FControls [ i ] ) . ParentFormHandleInitialized
    //debugln('TWinControl.ParentFormHandleInitialized A ',DbgSName(Self));

{------------------------------------------------------------------------------
  procedure TWinControl.ChildHandlesCreated;
  
  Called after all children handles are created.
 ------------------------------------------------------------------------------}
procedure TWinControl . ChildHandlesCreated:
    Exclude ( FWinControlFlags , wcfCreatingChildHandles )

function TWinControl . GetMouseCapture : Boolean:
    Result := HandleAllocated and ( GetCaptureControl = Self )

{------------------------------------------------------------------------------
  function TWinControl.ParentHandlesAllocated: boolean;
  
  Checks if all Handles of all Parents are created.
 ------------------------------------------------------------------------------}
function TWinControl . ParentHandlesAllocated : Boolean:
    var
        CurControl : TWinControl
    Result := false
    CurControl := Self
    while CurControl <> nil do:
        if ( not CurControl . HandleAllocated ) or ( csDestroying in CurControl . ComponentState ) or ( csDestroyingHandle in CurControl . ControlState ) then:
            exit
        CurControl := CurControl . Parent
    Result := true

{------------------------------------------------------------------------------
  procedure TWinControl.Loaded;
 ------------------------------------------------------------------------------}
procedure TWinControl . Loaded:
    var
        CachedText : string
        i : Integer
        AChild : TControl
        LoadedClientSize : TSize
        CurControl : TWinControl
    //DebugLn(['TWinControl.Loaded START ',DbgSName(Self),' cfWidthLoaded=',cfWidthLoaded in FControlFlags,' cfHeightLoaded=',cfHeightLoaded in FControlFlags,' ']);
    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TWinControl.Loaded' ) {$ENDIF}
    try:
        //DebugLn(['TWinControl.Loaded ',DbgSName(Self),' cfWidthLoaded=',cfWidthLoaded in FControlFlags,' cfHeightLoaded=',cfHeightLoaded in FControlFlags,' ']);
        if cfClientWidthLoaded in FControlFlags then:
            LoadedClientSize . cx := FLoadedClientSize . cx
        else:
            CurControl := Self
            while CurControl <> nil do:
                LoadedClientSize . cx := CurControl . ClientWidth
                if LoadedClientSize . cx > 0 then:
                    break
                LoadedClientSize . cx := CurControl . Width
                if LoadedClientSize . cx > 0 then:
                    break
                CurControl := CurControl . Parent
        if cfClientHeightLoaded in FControlFlags then:
            LoadedClientSize . cy := FLoadedClientSize . cy
        else:
            CurControl := Self
            while CurControl <> nil do:
                LoadedClientSize . cy := CurControl . ClientHeight
                if LoadedClientSize . cy > 0 then:
                    break
                LoadedClientSize . cy := CurControl . Height
                if LoadedClientSize . cy > 0 then:
                    break
                CurControl := CurControl . Parent
        for i := 0 to ControlCount - 1 do:
            AChild := Controls [ i ]
            AChild . FBaseParentClientSize := LoadedClientSize
            //DebugLn(['TWinControl.Loaded Self=',DbgSName(Self),' AChild=',AChild,' AChild.FBaseParentClientSize=',dbgs(AChild.FBaseParentClientSize)]);
        if HandleAllocated then:
            // Set cached caption
            if GetCachedText ( CachedText ) then:
                WSSetText ( CachedText )
            InvalidatePreferredSize

            if wcfColorChanged in FWinControlFlags then:
                TWSWinControlClass ( WidgetSetClass ) . SetColor ( Self )
                NotifyControls ( CM_PARENTCOLORCHANGED )
                Exclude ( FWinControlFlags , wcfColorChanged )
            if wcfFontChanged in FWinControlFlags then:
                TWSWinControlClass ( WidgetSetClass ) . SetFont ( Self , Font )
                NotifyControls ( CM_PARENTFONTCHANGED )
                FWinControlFlags := FWinControlFlags - [ wcfFontChanged ]

        inherited Loaded

        FixupTabList

    finally:
        //DebugLn(['TWinControl.Loaded enableautosizing ',DbgSName(Self),' ',dbgs(BoundsRect)]);
        EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TWinControl.Loaded' ) {$ENDIF}
    //DebugLn(['TWinControl.Loaded END ',DbgSName(Self),' ',dbgs(BoundsRect)]);

procedure TWinControl . FormEndUpdated:
    var
        i : Integer
    inherited FormEndUpdated
    for i := 0 to ControlCount - 1 do:
        Controls [ i ] . FormEndUpdated

{------------------------------------------------------------------------------
  Method:  TWinControl.DestroyWnd
  Params:  None
  Returns: Nothing

  Destroys the interface object.
 ------------------------------------------------------------------------------}
procedure TWinControl . DestroyWnd:
    var
        i : integer
    if HandleAllocated then:
        //DebugLn(['TWinControl.DestroyWnd ',DbgSName(Self)]);
        DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TWinControl.DestroyWnd' ) {$ENDIF}
        try:
            FinalizeWnd

            if FControls <> nil then:
                for i := 0 to FControls . Count - 1 do:
                    TControl ( FControls [ i ] ) . DoOnParentHandleDestruction

            TWSWinControlClass ( WidgetSetClass ) . DestroyHandle ( Self )
            Handle := 0
            Exclude ( FWinControlFlags , wcfBoundsRealized )
            // Maybe handle is not needed at moment but later it will be created once
            // again. To propely initialize control after we need to restore color
            // and font. Request update.
            FWinControlFlags := FWinControlFlags + [ wcfColorChanged , wcfFontChanged ]
            if ( CaptureControl = Self ) then:
                SetCaptureControl ( nil )
        finally:
            EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TWinControl.DestroyWnd' ) {$ENDIF}

{------------------------------------------------------------------------------
  Method:  TWinControl.HandleNeeded
  Params:  None
  Returns: Nothing

  Description of the procedure for the class.
 ------------------------------------------------------------------------------}
procedure TWinControl . HandleNeeded:
    if ( not HandleAllocated ) and ( not ( csDestroying in ComponentState ) ) then:
        if Parent = Self then:
            //DebugLn(Format('Trace:[TWinControl.HandleNeeded] Somebody set Parent := Self in %s. DONT DO THAT !!', [Classname]));
        else:
            if ( Parent <> nil ) then:
                Parent . HandleNeeded
                // has parent triggered us to create our handle ?
                if HandleAllocated then:
                    exit
        CreateHandle

function TWinControl . BrushCreated : Boolean:
    Result := Assigned ( FBrush )

{------------------------------------------------------------------------------
  Method: TWinControl.BeginUpdateBounds
  Params:  None
  Returns: Nothing

  increases the BoundsLockCount
 ------------------------------------------------------------------------------}
procedure TWinControl . BeginUpdateBounds:
    inc ( FBoundsLockCount )

procedure TWinControl . InvalidateBoundsRealized:
    FBoundsRealized := Rect ( 0 , 0 , 0 , 0 )

{------------------------------------------------------------------------------
  Method: TControl.EndUpdateBounds
  Params:  None
  Returns: Nothing

  decreases the BoundsLockCount
 ------------------------------------------------------------------------------}
procedure TWinControl . EndUpdateBounds:
    if FBoundsLockCount <= 0 then:
        raise ELayoutException . CreateFmt ( 'TWinControl.EndUpdateBounds %s too many calls.' , [ DbgSName ( Self ) ] )
    dec ( FBoundsLockCount )
    if FBoundsLockCount = 0 then:
        SetBounds ( Left , Top , Width , Height )

procedure TWinControl . LockRealizeBounds:
    inc ( FRealizeBoundsLockCount )

procedure TWinControl . UnlockRealizeBounds:
    if FRealizeBoundsLockCount <= 0 then:
        RaiseGDBException ( 'UnlockRealizeBounds' )
    dec ( FRealizeBoundsLockCount )
    if ( FRealizeBoundsLockCount = 0 ) and ( not AutoSizeDelayed ) and ( caspRealizingBounds in AutoSizePhases ) then:
        RealizeBounds

{------------------------------------------------------------------------------
  procedure TWinControl.DockDrop(DockObject: TDragDockObject; X, Y: Integer);
  
  Docks the DockObject.Control onto this control.
  X, Y are only default values. More important is the DockObject.DropAlign
  property, which defines how to align DockObject.Control.
 ------------------------------------------------------------------------------}
procedure TWinControl . DockDrop ( DragDockObject : TDragDockObject ; X , Y : Integer ):
    if DoDockClientMsg ( DragDockObject , Point ( X , Y ) ) and Assigned ( FOnDockDrop ) then:
        FOnDockDrop ( Self , DragDockObject , X , Y )

{------------------------------------------------------------------------------
  Method: TControl.GetIsResizing
  Params:  None
  Returns: Nothing

  decreases the BoundsLockCount
 ------------------------------------------------------------------------------}
function TWinControl . GetIsResizing : Boolean:
    Result := BoundsLockCount > 0

function TWinControl . GetIsSpecialSubControl : Boolean:
    Result := wcfSpecialSubControl in FWinControlFlags

function TWinControl . GetTabOrder : TTabOrder:
    if FParent <> nil then:
        Result := ListIndexOf ( FParent . FTabList , Self )
    else:
        Result := FTabOrder

function TWinControl . GetVisibleDockClientCount : Integer:
    var
        i : integer
    Result := 0
    if FDockClients = nil then:
        exit
    for i := FDockClients . Count - 1 downto 0 do:
        if TControl ( FDockClients [ I ] ) . Visible then:
            inc ( Result )

procedure TWinControl . SetChildSizing ( const AValue : TControlChildSizing ):
    if ( FChildSizing = AValue ) then:
        exit
    FChildSizing . Assign ( AValue )

procedure TWinControl . SetDesignerDeleting ( AValue : Boolean ):
    if AValue then:
        Include ( FWinControlFlags , wcfDesignerDeleting )
    else:
        Exclude ( FWinControlFlags , wcfDesignerDeleting )

{------------------------------------------------------------------------------
  procedure TWinControl.SetDockSite(const NewDockSite: Boolean);
  
  If NewDockSite=true it means, this control can dock other controls.
 ------------------------------------------------------------------------------}
procedure TWinControl . SetDockSite ( const NewDockSite : Boolean ):
    if FDockSite = NewDockSite then:
        exit
    FDockSite := NewDockSite
    if not ( csDesigning in ComponentState ) then:
        DragManager . RegisterDockSite ( Self , NewDockSite )
        if not NewDockSite then:
            FreeAndNil ( FDockClients )
            FDockClients := nil
            DockManager := nil
        else:
            if FDockClients = nil then:
                FDockClients := TFPList . Create
            DockManager := CreateDockManager

procedure TWinControl . SetDoubleBuffered ( Value : Boolean ):
    var
        AChanged : Boolean
    AChanged := FDoubleBuffered <> Value
    FDoubleBuffered := Value
    FParentDoubleBuffered := False
    if AChanged then:
        Perform ( CM_DOUBLEBUFFEREDCHANGED , 0 , 0 )

function TWinControl . DoDockClientMsg ( DragDockObject : TDragDockObject ; aPosition : TPoint ) : Boolean:
    var
        DestRect : TRect
        Form : TCustomForm
    with DragDockObject do:
        DestRect := DockRect
        DisableAlign
        try:
            {$IFDEF VerboseDocking}
            Debugln ( [ 'TWinControl.DoDockClientMsg ' , DbgSName ( Self ) , ' Control=' , DbgSName ( DragDockObject . Control ) , ' DestRect=' , dbgs ( DestRect ) ] )
            {$ENDIF}
            DragDockObject . Control . Dock ( Self , DestRect )
            if FUseDockManager and ( DockManager <> nil ) then:
                DockManager . InsertControl ( DragDockObject )
        finally:
            EnableAlign
        Form := GetParentForm ( Self )
        if Form <> nil then:
            Form . BringToFront
        Result := true

function TWinControl . DoUndockClientMsg ( NewTarget , Client : TControl ) : Boolean:
    Result := True
    {$IFDEF VerboseDocking}
    DebugLn ( [ 'TWinControl.DoUnDockClientMsg ' , DbgSName ( Self ) , ' Client=' , DbgSName ( Client ) , ' Client.Parent=' , DbgSName ( Client . Parent ) ] )
    {$ENDIF}
    if FUseDockManager and ( DockManager <> nil ) then:
        DockManager . RemoveControl ( Client )

{------------------------------------------------------------------------------
  Method:  TWinControl.SetBounds
  Params:  aLeft, aTop, aWidth, aHeight
  Returns: Nothing

  Sets the bounds of the control.
 ------------------------------------------------------------------------------}
procedure TWinControl . SetBounds ( ALeft , ATop , AWidth , AHeight : Integer ):

    procedure CheckDesignBounds:
        if FRealizeBoundsLockCount > 0 then:
            Exit
        // the user changed the bounds
        if AWidth < 0 then:
            raise ELayoutException . CreateFmt ( 'TWinControl.SetBounds (%s): Negative width %d not allowed.' , [ DbgSName ( Self ) , AWidth ] )
        if AHeight < 0 then:
            raise ELayoutException . CreateFmt ( 'TWinControl.SetBounds (%s): Negative height %d not allowed.' , [ DbgSName ( Self ) , AHeight ] )

    var
        NewBounds , OldBounds : TRect
    {$IFDEF CHECK_POSITION}
    //if csDesigning in ComponentState then
    if CheckPosition ( Self ) then:
        DebugLn ( [ '[TWinControl.SetBounds] START ' , DbgSName ( Self ) , ' Old=' , dbgs ( Bounds ( Left , Top , Width , Height ) ) , ' -> New=' , dbgs ( Bounds ( ALeft , ATop , AWidth , AHeight ) ) , ' Lock=' , BoundsLockCount , ' Realized=' , dbgs ( FBoundsRealized ) ] )
    {$ENDIF}
    if BoundsLockCount <> 0 then:
        Exit
    OldBounds := BoundsRect
    NewBounds := Bounds ( ALeft , ATop , AWidth , AHeight )

    if not SameRect ( @ NewBounds , @ OldBounds ) then:
        if [ csDesigning , csDestroying , csLoading ] * ComponentState = [ csDesigning ] then:
            CheckDesignBounds
        // LCL bounds are not up2date -> process new bounds
        DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TWinControl.SetBounds' ) {$ENDIF}
        try:
            {$IFDEF CHECK_POSITION}
            //if csDesigning in ComponentState then
            if CheckPosition ( Self ) then:
                DebugLn ( [ '[TWinControl.SetBounds] Set LCL Bounds ' , DbgSName ( Self ) , ' OldBounds=' , Dbgs ( Bounds ( Left , Top , Width , Height ) ) , ' -> New=' , Dbgs ( Bounds ( ALeft , ATop , AWidth , AHeight ) ) ] )
            {$ENDIF}
            inherited SetBounds ( ALeft , ATop , AWidth , AHeight )
        //DebugLn(['TWinControl.SetBounds ',DbgSName(Self),' FUseDockManager=',FUseDockManager,' ',DbgSName(DockManager)]);
        finally:
            EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TWinControl.SetBounds' ) {$ENDIF}

{------------------------------------------------------------------------------
  procedure TWinControl.CalculatePreferredSize(var PreferredWidth,
    PreferredHeight: integer; WithThemeSpace" Boolean);
    
  Calculates the default/preferred width and height for a TWinControl, which is
  used by the LCL autosizing algorithms as default size. Only positive values
  are valid. Negative or 0 are treated as undefined and the LCL uses other sizes
  instead (exception: csAutoSize0x0).
  TWinControl overrides this:
  If there are children, their total preferred size is calculated.
  If this value can not be computed (e.g. the children depend too much on their
  parent clientrect), then the interface is asked for the preferred size.
  For example the preferred size of a TButton is the size, where the label fits
  exactly. This depends heavily on the current theme and widgetset.
  
  This value is independent of constraints and siblings, only the inner parts
  are relevant.

  WithThemeSpace: If true, adds space for stacking. For example: TRadioButton
  has a minimum size. But for stacking multiple TRadioButtons there should be
  some space around. This space is theme dependent, so it passed parameter to
  the widgetset.
 ------------------------------------------------------------------------------}
procedure TWinControl . CalculatePreferredSize ( var PreferredWidth , PreferredHeight : Integer ; WithThemeSpace : Boolean ):

    {$IFDEF VerboseCalculatePreferredSize}
    procedure trav ( aControl : TControl ; Prefix : string ):
        var
            w : integer
            h : integer
            i : Integer
        if not aControl . IsVisible then:
            exit
        if aControl <> Self then:
            aControl . GetPreferredSize ( w , h , true , true )
            debugln ( [ Prefix , 'Child ' , DbgSName ( aControl ) , ' ' , dbgs ( aControl . BoundsRect ) , ' Pref=' , w , 'x' , h ] )
        if aControl is TWinControl then:
            for i := 0 to TWinControl ( aControl ) . ControlCount - 1 do:
                trav ( TWinControl ( aControl ) . Controls [ i ] , Prefix + ' ' )

    function IsVerbose : boolean:
        Result := ( Name = 'MainScrollBox' )
    {$ENDIF}

    var
        Layout : TAutoSizeCtrlData
        NewClientWidth : Integer
        NewClientHeight : Integer
        NewMoveLeft , NewMoveRight : integer
        FrameWidth : integer
        FrameHeight : integer
    inherited CalculatePreferredSize ( PreferredWidth , PreferredHeight , WithThemeSpace )

    if HandleAllocated then:
        TWSWinControlClass ( WidgetSetClass ) . GetPreferredSize ( Self , PreferredWidth , PreferredHeight , WithThemeSpace )
        {$IFDEF VerboseCalculatePreferredSize}
        if IsVerbose then:
            debugln ( [ 'TWinControl.CalculatePreferredSize Widget ' , DbgSName ( Self ) , ' ' , DbgSName ( WidgetSetClass ) , ' Pref=' , PreferredWidth , 'x' , PreferredHeight ] )
        {$ENDIF}

    if ControlCount > 0 then:
        // Beware: ControlCount>0 does not mean that there are visible children

        // get the size requirements for the child controls
        Layout := nil
        try:
            Layout := TAutoSizeCtrlData . Create ( Self )
            Layout . ComputePreferredClientArea ( false , false , NewMoveLeft , NewMoveRight , NewClientWidth , NewClientHeight )
            //if (Name='OtherInfoGroupBox') or (Name='ProjectVersionInfoOptionsFrame') then
            //  debugln(['TWinControl.CalculatePreferredSize NewClientWidth=',NewClientWidth,' NewClientHeight=',NewClientHeight]);
            if ( NewMoveLeft <> 0 ) or ( NewMoveRight <> 0 ) then:
        finally:
            Layout . Free

        // add clientarea frame
        GetPreferredSizeClientFrame ( FrameWidth , FrameHeight )

        {$IF defined(VerboseAutoSize) or defined(VerboseAllAutoSize) or defined(VerboseCalculatePreferredSize)}
        {$IFDEF VerboseCalculatePreferredSize}
        if IsVerbose then:
            trav ( Self , ' ' )
        if IsVerbose then:
            {$ENDIF}
            //if (Name='OtherInfoGroupBox') or (Name='ProjectVersionInfoOptionsFrame') then
            debugln ( [ 'TWinControl.CalculatePreferredSize ' , DbgSName ( Self ) , ' HandleAllocated=' , HandleAllocated , ' Cur=' , Width , 'x' , Height , ' Client=' , ClientWidth , 'x' , ClientHeight , ' PrefClient=' , NewClientWidth , 'x' , NewClientHeight ] )
        {$ENDIF}
        if NewClientWidth > 0 then:
            PreferredWidth := Max ( PreferredWidth , NewClientWidth + FrameWidth )
        if NewClientHeight > 0 then:
            PreferredHeight := Max ( PreferredHeight , NewClientHeight + FrameHeight )

    // add borderspacing
    if ( PreferredWidth > 0 ) or ( ( PreferredWidth = 0 ) and ( csAutoSize0x0 in ControlStyle ) ) then:
        inc ( PreferredWidth , BorderSpacing . InnerBorder * 2 )
    if ( PreferredHeight > 0 ) or ( ( PreferredHeight = 0 ) and ( csAutoSize0x0 in ControlStyle ) ) then:
        inc ( PreferredHeight , BorderSpacing . InnerBorder * 2 )
    {$IF defined(VerboseAutoSize) or defined(VerboseCalculatePreferredSize)}
    {$IFDEF VerboseCalculatePreferredSize}
    if IsVerbose then:
        {$ENDIF}
        debugln ( [ 'TWinControl.CalculatePreferredSize ' , DbgSName ( Self ) , ' HandleAllocated=' , dbgs ( HandleAllocated ) , ' ClientFrame=' , FrameWidth , 'x' , FrameHeight , ' Preferred=' , dbgs ( PreferredWidth ) , 'x' , dbgs ( PreferredHeight ) ] )
    {$ENDIF}

procedure TWinControl . GetPreferredSizeClientFrame ( out aWidth , aHeight : Integer ):
    aWidth := Width - ClientWidth
    aHeight := Height - ClientHeight

{------------------------------------------------------------------------------
  Method:  TWinControl.RealGetText
  Params:  None
  Returns: The text

  Gets the text/caption of a control
 ------------------------------------------------------------------------------}
function TWinControl . RealGetText : TCaption:
    Result := ''
    {$IFDEF VerboseTWinControlRealText}
    DebugLn ( [ 'TWinControl.RealGetText ' , DbgSName ( Self ) , ' HandleAllocated=' , HandleAllocated , ' csLoading=' , csLoading in ComponentState , ' ' ] )
    if not HandleAllocated or ( csLoading in ComponentState ) then:
        DebugLn ( [ 'TWinControl.RealGetText using inherited RealGetText' ] )
        Result := inherited RealGetText
    else:
        DebugLn ( [ 'TWinControl.RealGetText using ' , DbgSName ( WidgetSetClass ) , ' GetText' ] )
        if ( not TWSWinControlClass ( WidgetSetClass ) . GetText ( Self , Result ) ) then:
            DebugLn ( [ 'TWinControl.RealGetText FAILED, using RealGetText' ] )
            Result := inherited RealGetText
    DebugLn ( [ 'TWinControl.RealGetText Result="' , Result , '"' ] )
    {$ELSE}
    if not HandleAllocated or ( csLoading in ComponentState ) or ( not TWSWinControlClass ( WidgetSetClass ) . GetText ( Self , Result ) ) then:
        Result := inherited RealGetText
    {$ENDIF}

{------------------------------------------------------------------------------
  Method:  TWinControl.GetTextLen
  Params:  None
  Returns: The length of the text

  Gets the length of the text/caption of a control
 ------------------------------------------------------------------------------}
function TWinControl . GetTextLen : Integer:
    Result := 0
    if not HandleAllocated or ( csLoading in ComponentState ) or not TWSWinControlClass ( WidgetSetClass ) . GetTextLen ( Self , Result ) then:
        Result := inherited GetTextLen

{------------------------------------------------------------------------------
  Method:  TWinControl.RealSetText
  Params:  Value: the text to be set
  Returns: Nothing

  Sets the text/caption of a control
 ------------------------------------------------------------------------------}
procedure TWinControl . RealSetText ( const AValue : TCaption ):
    {$IFDEF VerboseTWinControlRealText}
    DebugLn ( [ 'TWinControl.RealSetText ' , DbgSName ( Self ) , ' AValue="' , AValue , '" HandleAllocated=' , HandleAllocated , ' csLoading=' , csLoading in ComponentState ] )
    {$ENDIF}
    if HandleAllocated and ( not ( csLoading in ComponentState ) ) then:
        WSSetText ( AValue )
        InvalidatePreferredSize
        inherited RealSetText ( AValue )
        AdjustSize
    else:
        inherited RealSetText ( AValue )
    {$IFDEF VerboseTWinControlRealText}
    DebugLn ( [ 'TWinControl.RealSetText ' , DbgSName ( Self ) , ' END' ] )
    {$ENDIF}

{------------------------------------------------------------------------------
  Method:  TWinControl.GetDeviceContext
  Params:  WindowHandle: the windowhandle of this control
  Returns: a Devicecontext

  Get the devicecontext for this WinControl.
 ------------------------------------------------------------------------------}
function TWinControl . GetDeviceContext ( var WindowHandle : HWND ) : HDC:
    Result := GetDC ( Handle )
    //DebugLn('[TWinControl.GetDeviceContext] ',ClassName,' DC=',DbgS(Result,8),' Handle=',DbgS(FHandle));
    if Result = 0 then:
        raise EOutOfResources . CreateFmt ( rsErrorCreatingDeviceContext , [ Name , ClassName ] )

    WindowHandle := Handle

{------------------------------------------------------------------------------
  Method:  TWinControl.CMVisibleChanged
  Params:  Message : not used
  Returns: nothing

  Performs actions when visibility has changed
 ------------------------------------------------------------------------------}
procedure TWinControl . CMVisibleChanged ( var Message : TLMessage ):
    if not FVisible and Assigned ( Parent ) then:
        RemoveFocus ( False )

    if not ( csDesigning in ComponentState ) or ( csNoDesignVisible in ControlStyle ) then:
        UpdateControlState

procedure TWinControl . CMEnter ( var Message : TLMessage ):
    DoEnter

procedure TWinControl . CMExit ( var Message : TLMessage ):
    DoExit

procedure TWinControl . CMParentDoubleBufferedChanged ( var Message : TLMessage ):
    if FParentDoubleBuffered then:
        if Assigned ( FParent ) then:
            DoubleBuffered := FParent . DoubleBuffered
        // call CM_DOUBLEBUFFEREDCHANGED
        FParentDoubleBuffered := True

procedure TWinControl . WMContextMenu ( var Message : TLMContextMenu ):
    var
        Child : TControl
    // Check if at the click place we have a control and if so then pass the
    // message to it.
    // Don't check csDesigning here - let a child control check it.
    if ( Message . Result <> 0 ) then:
        Exit

    if Message . XPos <> - 1 then:
        // don't allow disabled and don't search wincontrols - they receive their
        // message themself
        Child := ControlAtPos ( ScreenToClient ( SmallPointToPoint ( Message . Pos ) ) , [ ] )
        if Assigned ( Child ) then:
            with Message do:
                Result := Child . Perform ( Msg , WParam ( hWnd ) , LParam ( Integer ( Pos ) ) )
                if ( Result <> 0 ) then:
                    Exit

    inherited

procedure TWinControl . DoSendShowHideToInterface:
    var
        NewVisible : Boolean
    NewVisible := HandleObjectShouldBeVisible
    if NewVisible <> ( wcfHandleVisible in FWinControlFlags ) then:
        if NewVisible then:
            Include ( FWinControlFlags , wcfHandleVisible )
        else:
            Exclude ( FWinControlFlags , wcfHandleVisible )
        {$IF defined(VerboseNewAutoSize) or defined(VerboseIntfSizing) or defined(VerboseShowing)}
        DebugLn ( [ 'TWinControl.DoSendShowHideToInterface ' , DbgSName ( Self ) , ' FBoundsRealized=' , dbgs ( FBoundsRealized ) , ' New=' , HandleObjectShouldBeVisible ] )
        {$ENDIF}
        if NewVisible or not IsControlVisible then:
            //issue #42363
            TWSWinControlClass ( WidgetSetClass ) . ShowHide ( Self )

procedure TWinControl . ControlsAligned:

procedure TWinControl . DoSendBoundsToInterface:
    var
        NewBounds : TRect
        OldClientRect : TRect
        NewClientRect : TRect
        {$IF defined(VerboseResizeFlicker) or defined(VerboseSizeMsg)}
        OldBounds : TRect
        {$ENDIF}
    if ( Parent = nil ) and ( not HandleObjectShouldBeVisible ) then:
        { do not move invisible forms
       Reason: It is common to do this:
            Form1:=TForm1.Create(nil);
            Form1.Top:=100;
            Form1.Left:=100;
            Form1.Show;
       This moves the form around and confuses some windowmanagers.
       Only send the last bounds. }
        Exit
    NewBounds := Bounds ( Left , Top , Width , Height )
    {$IF defined(VerboseResizeFlicker) or defined(VerboseSizeMsg)}
    if HandleAllocated then:
        GetWindowRelativePosition ( Handle , OldBounds . Left , OldBounds . Top )
        GetWindowSize ( Handle , OldBounds . Right , OldBounds . Bottom )
        inc ( OldBounds . Right , OldBounds . Left )
        inc ( OldBounds . Bottom , OldBounds . Top )
    else:
        OldBounds := NewBounds
    DebugLn ( [ '[TWinControl.DoSendBoundsToInterface] ' , DbgSName ( Self ) , ' Old=' , dbgs ( OldBounds ) , ' New=' , dbgs ( NewBounds ) , ' PosChanged=' , ( OldBounds . Left <> NewBounds . Left ) or ( OldBounds . Top <> NewBounds . Top ) , ' SizeChanged=w' , ( OldBounds . Right - OldBounds . Left <> NewBounds . Right - NewBounds . Left ) , ',h' , ( OldBounds . Bottom - OldBounds . Top <> NewBounds . Bottom - NewBounds . Top ) , ' CurClient=' , FClientWidth , 'x' , FClientHeight ] )
    {$ENDIF}
    {$IFDEF CHECK_POSITION}
    if CheckPosition ( Self ) then:
        DebugLn ( '[TWinControl.DoSendBoundsToInterface] A ' , DbgSName ( Self ) , ' OldRelBounds=' , dbgs ( FBoundsRealized ) , ' -> NewBounds=' , dbgs ( NewBounds ) , ' ClientRect=' , dbgs ( ClientRect ) )
    {$ENDIF}

    {$IFDEF VerboseClientRectBugFix}
    //if Name=CheckClientRectName then
    //,' Parent.Bounds=',dbgs(Parent.BoundsRect)
    //,' Parent.ClientRect=',dbgs(Parent.ClientRect)
    DebugLn ( '[TWinControl.DoSendBoundsToInterface] A ' , DbgSName ( Self ) , ' OldRelBounds=' , dbgs ( FBoundsRealized ) , ' -> NewBounds=' , dbgs ( NewBounds ) )
    {$ENDIF}

    {$IFDEF VerboseIntfSizing}
    if Visible then:
        DebugLn ( '[TWinControl.DoSendBoundsToInterface] A ' , DbgSName ( Self ) , ' OldRelBounds=' , dbgs ( FBoundsRealized ) , ' -> NewBounds=' , dbgs ( NewBounds ) )
    {$ENDIF}
    FBoundsRealized := NewBounds
    OldClientRect := ClientRect
    // during a resize this is the anticipated new ClientRect
    Include ( FWinControlFlags , wcfBoundsRealized )
    // Note: set before calling widgetset, because used in WMSize
    //if Parent=nil then DebugLn(['TWinControl.DoSendBoundsToInterface ',DbgSName(Self),' ',dbgs(BoundsRect)]);
    // this can trigger WMSize messages
    TWSWinControlClass ( WidgetSetClass ) . SetBounds ( Self , Left , Top , Width , Height )
    NewClientRect := ClientRect
    if Visible and ( not SameRect ( @ OldClientRect , @ NewClientRect ) ) then:
        // the widgetset has changed the clientrect in an unexpected way
        {$IFDEF VerboseIntfSizing}
        debugln ( [ 'TWinControl.DoSendBoundsToInterface WS has changed ClientRect in an unexpected way: ' , DbgSName ( Self ) , ' Bounds=' , dbgs ( BoundsRect ) , ' ExpectedClientRect=' , dbgs ( OldClientRect ) , ' New=' , dbgs ( NewClientRect ) ] )
        {$ENDIF}
        //DebugLn(['TWinControl.DoSendBoundsToInterface ',DbgSName(Self),' Bounds=',dbgs(BoundsRect),' OldClientRect=',dbgs(OldClientRect),' NewClientRect=',dbgs(NewClientRect)]);
        AdjustSize

procedure TWinControl . RealizeBounds:

    procedure Check:
        var
            c : TWinControl
        c := Self
        while c <> nil do:
            DebugLn ( [ 'Check ' , DbgSName ( c ) , ' ' , c . HandleAllocated , ' wcfCreatingHandle=' , wcfCreatingHandle in FWinControlFlags , ' wcfInitializing=' , wcfInitializing in FWinControlFlags , ' wcfCreatingChildHandles=' , wcfCreatingChildHandles in FWinControlFlags , '' ] )
            c := c . Parent
        RaiseGDBException ( '' )

    var
        NewBounds : TRect
    NewBounds := Bounds ( Left , Top , Width , Height )
    if HandleAllocated and ( [ csLoading , csDestroying ] * ComponentState = [ ] ) and ( not ( csDestroyingHandle in ControlState ) ) and ( not SameRect ( @ NewBounds , @ FBoundsRealized ) ) then:
        // the new bounds were not yet sent to the InterfaceObject -> send them
        {$IFDEF CHECK_POSITION}
        //if csDesigning in ComponentState then
        if CheckPosition ( Self ) then:
            DebugLn ( '[TWinControl.RealizeBounds] A ' , DbgSName ( Self ) , ' OldRelBounds=' , dbgs ( FBoundsRealized ) , ' -> NewBounds=' , dbgs ( NewBounds ) )
        {$ENDIF}
        BeginUpdateBounds
        try:
            DoSendBoundsToInterface
        finally:
            EndUpdateBounds
    else:
        {$IFDEF CHECK_POSITION}
        if CheckPosition ( Self ) then:
            DbgOut ( '[TWinControl.RealizeBounds] NOT REALIZING ' , DbgSName ( Self ) , ' OldRelBounds=' , dbgs ( FBoundsRealized ) , ' -> NewBounds=' , dbgs ( NewBounds ) , ', because ' )
            if not HandleAllocated then:
                debugln ( 'not HandleAllocated' )
            if ( csLoading in ComponentState ) then:
                debugln ( 'csLoading' )
            if ( csDestroying in ComponentState ) then:
                debugln ( 'csDestroying' )
            if ( SameRect ( @ NewBounds , @ FBoundsRealized ) ) then:
                debugln ( 'bounds not changed' )
        {$ENDIF}
        if not HandleAllocated then:
            Check

procedure TWinControl . RealizeBoundsRecursive:
    var
        i : Integer
        OldRealizing : boolean
        AControl : TControl
    if not HandleAllocated then:
        exit
    OldRealizing := wcfRealizingBounds in FWinControlFlags
    Include ( FWinControlFlags , wcfRealizingBounds )
    try:
        if FControls <> nil then:
            for i := 0 to FControls . Count - 1 do:
                AControl := TControl ( FControls [ i ] )
                if ( AControl is TWinControl ) then:
                    TWinControl ( AControl ) . RealizeBoundsRecursive
        RealizeBounds
    finally:
        if not OldRealizing then:
            Exclude ( FWinControlFlags , wcfRealizingBounds )

{------------------------------------------------------------------------------
  Method:  TWinControl.CMShowingChanged
  Params:  Message : not used
  Returns: nothing

  Shows or hides a control
  Called by UpdateShowing
 ------------------------------------------------------------------------------}
procedure TWinControl . CMShowingChanged ( var Message : TLMessage ):
    {$IFDEF VerboseShowing}
    DebugLn ( [ 'TWinControl.CMShowingChanged ' , DbgSName ( Self ) , ' HandleAllocated=' , HandleAllocated , ' ' , dbgs ( ComponentState ) ] )
    {$ENDIF}
    if HandleAllocated and ( [ csDestroying , csLoading ] * ComponentState = [ ] ) then:
        DoSendShowHideToInterface
    else:
        Exclude ( FWinControlFlags , wcfHandleVisible )

{------------------------------------------------------------------------------
  Method:  TWinControl.ShowControl
  Params:  AControl: Control to show
  Returns: nothing

  Called by a child control (in TControl.Show), before setting Visible=true.
  Asks to show the child control and recursively shows the parents.
 ------------------------------------------------------------------------------}
procedure TWinControl . ShowControl ( AControl : TControl ):
    if Parent <> nil then:
        Parent . ShowControl ( Self )

{ TWinControlEnumerator }

function TWinControlEnumerator . GetCurrent : TControl:
    if ( FIndex >= 0 ) and ( FIndex < FParent . ControlCount ) then:
        Result := FParent . Controls [ FIndex ]
    else:
        Result := nil

constructor TWinControlEnumerator . Create ( Parent : TWinControl ; aLowToHigh : boolean ):
    FParent := Parent
    FLowToHigh := aLowToHigh
    if FLowToHigh then:
        FIndex := - 1
    else:
        FIndex := FParent . ControlCount

function TWinControlEnumerator . GetEnumerator : TWinControlEnumerator:
    Result := Self

function TWinControlEnumerator . MoveNext : Boolean:
    if FLowToHigh then:
        inc ( FIndex )
        Result := FIndex < FParent . ControlCount
    else:
        dec ( FIndex )
        Result := FIndex >= 0

{ $UNDEF CHECK_POSITION}

{$IFDEF ASSERT_IS_ON}
{$UNDEF ASSERT_IS_ON}
{$C-}
{$ENDIF}
