{/***************************************************************************
                             ControlSelection.pp
                             -------------------
                         cointains selected controls.


                 Initial Revision  : Mon June 19 23:15:32 CST 2000


 ***************************************************************************/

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
}
unit ControlSelection

{$mode objfpc}
{$H+}

interface

{ $DEFINE VerboseDesigner}

// LCL
// LazUtils
// IDEIntf
// IDE
uses Types , Classes , SysUtils , Math , FPCanvas , LCLIntf , Controls , Forms , Graphics , Menus , ComCtrls , GraphType , GraphMath , LazLoggerBase , PropEditUtils , ComponentEditors , FormEditingIntf , EnvGuiOptions , DesignerProcs

type
    TArrSize = array of array [ 0 .. 3 ] of integer

    TControlSelection = class
    TGrabber = class

    { TGrabber }

    TGrabIndex = 0 .. 7

    TGrabPosition = ( gpTop , gpBottom , gpLeft , gpRight )
    TGrabPositions = set of TGrabPosition

    TGrabberMoveEvent = procedure ( Grabber : TGrabber ; const OldRect , NewRect : TRect ) of object

    // A TGrabber is one of the 8 small black rectangles at the boundaries of
    // a selection
    TGrabber = class:
        private
        FOnMove : TGrabberMoveEvent
        FPositions : TGrabPositions
        FHeight : integer
        FTop : integer
        FWidth : integer
        FLeft : integer
        FOldLeft : integer
        FOldTop : integer
        FOldWidth : integer
        FOldHeight : integer
        FGrabIndex : TGrabIndex
        FCursor : TCursor
        public
        procedure SaveBounds
        procedure Move ( NewLeft , NewTop : integer )
        procedure GetRect ( out ARect : TRect )
        procedure InvalidateOnForm ( AForm : TCustomForm )

        property Positions : TGrabPositions read FPositions write FPositions
        property Left : integer read FLeft write FLeft
        property Top : integer read FTop write FTop
        property Width : integer read FWidth write FWidth
        property Height : integer read FHeight write FHeight
        property OldLeft : integer read FOldLeft write FOldLeft
        property OldTop : integer read FOldTop write FOldTop
        property OldWidth : integer read FOldWidth write FOldWidth
        property OldHeight : integer read FOldHeight write FOldHeight
        property GrabIndex : TGrabIndex read FGrabIndex write FGrabIndex
        property Cursor : TCursor read FCursor write FCursor
        property OnMove : TGrabberMoveEvent read FOnMove write FOnMove

    { TSelectedControl }

    TSelectedControlFlag = ( scfParentInSelection , scfChildInSelection , scfMarkersPainted )
    TSelectedControlFlags = set of TSelectedControlFlag

    { TSelectedControl }

    TSelectedControl = class:
        private
        FDesignerForm : TCustomForm
        FFlags : TSelectedControlFlags
        FIsNonVisualComponent : boolean
        FIsTComponent : boolean
        FIsTControl : boolean
        FIsTWinControl : boolean
        FIsVisible : boolean
        FMarkerPaintedBounds : TRect
        FMovedResizedBounds : TRect
        FOldFormRelativeLeftTop : TPoint
        FOldHeight : integer
        FOldLeft : integer
        FOldTop : integer
        FOldWidth : integer
        FOwner : TControlSelection
        FPersistent : TPersistent
        FUsedHeight : integer
        FUsedLeft : integer
        FUsedTop : integer
        FUsedWidth : integer
        function GetIsNonVisualComponent : boolean
        function GetLeft : integer
        procedure SetLeft ( ALeft : integer )
        function GetTop : integer
        procedure SetTop ( ATop : integer )
        function GetWidth : integer
        procedure SetWidth ( AWidth : integer )
        function GetHeight : integer
        procedure SetHeight ( AHeight : integer )
        public
        constructor Create ( AnOwner : TControlSelection ; APersistent : TPersistent )
        destructor Destroy; override;
        procedure SetBounds ( ALeft , ATop , AWidth , AHeight : integer )
        function GetBounds : TRect
        procedure SetFormRelativeBounds ( ALeft , ATop , AWidth , AHeight : integer )
        procedure GetFormRelativeBounds ( out ALeft , ATop , AWidth , AHeight : integer ; StoreAsUsed : boolean = false )
        procedure SetUsedBounds ( ALeft , ATop , AWidth , AHeight : integer )
        procedure SaveBounds
        function BoundsHaveChangedSinceLastResize : boolean
        function IsTopLvl : boolean
        function ChildInSelection : boolean
        function ParentInSelection : boolean
        procedure InvalidateNonVisualPersistent

        property Persistent : TPersistent read FPersistent
        property Owner : TControlSelection read FOwner
        // current bounds
        property Left : integer read GetLeft write SetLeft
        property Top : integer read GetTop write SetTop
        property Width : integer read GetWidth write SetWidth
        property Height : integer read GetHeight write SetHeight
        // bounds at start of moving/resizing
        property OldLeft : integer read FOldLeft write FOldLeft
        property OldTop : integer read FOldTop write FOldTop
        property OldWidth : integer read FOldWidth write FOldWidth
        property OldHeight : integer read FOldHeight write FOldHeight
        property OldFormRelativeLeftTop : TPoint read FOldFormRelativeLeftTop write FOldFormRelativeLeftTop
        property MovedResizedBounds : TRect read FMovedResizedBounds write FMovedResizedBounds
        // bounds last used for painting helpers, e.g. guidelines
        property UsedLeft : integer read FUsedLeft write FUsedLeft
        // form relative (not Left)
        property UsedTop : integer read FUsedTop write FUsedTop
        // form relative (not Top)
        property UsedWidth : integer read FUsedWidth write FUsedWidth
        property UsedHeight : integer read FUsedHeight write FUsedHeight
        property MarkerPaintedBounds : TRect read FMarkerPaintedBounds write FMarkerPaintedBounds

        property Flags : TSelectedControlFlags read FFlags write FFlags
        property IsVisible : boolean read FIsVisible
        property IsTComponent : boolean read FIsTComponent
        property IsTControl : boolean read FIsTControl
        property IsTWinControl : boolean read FIsTWinControl
        property IsNonVisualComponent : boolean read GetIsNonVisualComponent
        property DesignerForm : TCustomForm read FDesignerForm

    TComponentAlignment = ( csaNone , csaSides1 , csaCenters , csaSides2 , csaCenterInWindow , csaSpaceEqually , csaSide1SpaceEqually , csaSide2SpaceEqually )
    TComponentSizing = ( cssNone , cssShrinkToSmallest , cssGrowToLargest , cssFixed )
    TSelectionSortCompare = function ( Index1 , Index2 : integer ) : integer of object
    TOnSelectionFormChanged = procedure ( Sender : TObject ; OldForm , NewForm : TCustomForm ) of object
    TOnSelectionUpdate = procedure ( Sender : TObject ; ForceUpdate : Boolean ) of object

    TNearestInt = record:
        OldValue : integer
        NewValue : integer
        Valid : boolean

    TGuideLineCache = record:
        CacheValid : boolean
        LineValid : boolean
        Line : TRect
        PaintedLineValid : boolean
        PaintedLine : TRect

    TGuideLineType = ( glLeft , glTop , glRight , glBottom )

    TRubberbandType = ( rbtSelection , rbtCreating )

    { TControlSelection }

    TControlSelState = ( cssLookupRootSelected , cssOnlyNonVisualNeedsUpdate , cssOnlyNonVisualSelected , cssOnlyVisualNeedsUpdate , cssOnlyVisualSelected , cssOnlyInvisibleNeedsUpdate , cssOnlyInvisibleSelected , cssOnlyBoundLessNeedsUpdate , cssOnlyBoundLessSelected , cssBoundsNeedsUpdate , cssBoundsNeedsSaving , cssParentLevelNeedsUpdate , cssGridParentNeedsUpdate , cssGridRectNeedsUpdate , cssDoNotSaveBounds , cssSnapping , cssChangedDuringLock , cssRubberbandActive , cssRubberbandPainted , cssCacheGuideLines , cssVisible , cssParentChildFlagsNeedUpdate , cssGrabbersPainted , cssGuideLinesPainted )
    TControlSelStates = set of TControlSelState

const
    cssSelectionChangeFlags = [ cssOnlyNonVisualNeedsUpdate , cssOnlyVisualNeedsUpdate , cssOnlyInvisibleNeedsUpdate , cssOnlyBoundLessNeedsUpdate , cssParentLevelNeedsUpdate , cssParentChildFlagsNeedUpdate , cssGridParentNeedsUpdate , cssGridRectNeedsUpdate ]

type

    { TControlSelection }

    TControlSelection = class ( TComponent ):
        private
        FControls : TList
        // list of TSelectedControl
        FDesigner : TComponentEditorDesigner
        FMediator : TDesignerMediator

        // current bounds of the selection (only valid if Count>0)
        // These are the values set by the user
        // But due to snapping and lcl aligning the components can have other bounds
        FLeft : Integer
        FTop : Integer
        FWidth : Integer
        FHeight : Integer

        // These are the real bounds of the selection (only valid if Count>0)
        FRealLeft : integer
        FRealTop : integer
        FRealWidth : integer
        FRealHeight : integer

        // saved bounds of the selection (only valid if Count>0)
        FOldLeft : integer
        FOldTop : integer
        FOldWidth : integer
        FOldHeight : integer

        // caches
        FGuideLinesCache : array [ TGuideLineType ] of TGuideLineCache
        FParentLevel : integer
        FGridParent : TComponent
        FGridRect : TRect

        FActiveGrabber : TGrabber
        FForm : TCustomForm
        // form to draw on (not necessarily the root)
        FGrabbers : array [ TGrabIndex ] of TGrabber
        FGrabberSize : integer
        FMarkerSize : integer
        FOnChange : TOnSelectionUpdate
        FOnPropertiesChanged : TNotifyEvent
        FOnSelectionFormChanged : TOnSelectionFormChanged
        FResizeLockCount : integer
        FRubberBandBounds : TRect
        FRubberbandCreationColor : TColor
        FRubberbandSelectionColor : TColor
        FRubberbandType : TRubberbandType
        FLookupRoot : TComponent
        // component owning the selected components
        FStates : TControlSelStates
        FUpdateLock : integer
        FChangeStamp : int64

        function CompareBottom ( Index1 , Index2 : integer ) : integer
        function CompareHorCenter ( Index1 , Index2 : integer ) : integer
        function CompareInts ( i1 , i2 : integer ) : integer
        function CompareLeft ( Index1 , Index2 : integer ) : integer
        function CompareRight ( Index1 , Index2 : integer ) : integer
        function CompareTop ( Index1 , Index2 : integer ) : integer
        function CompareVertCenter ( Index1 , Index2 : integer ) : integer
        function GetCacheGuideLines : boolean
        function GetGrabberColor : TColor
        function GetGrabbers ( AGrabIndex : TGrabIndex ) : TGrabber
        function GetItems ( Index : integer ) : TSelectedControl
        function GetMarkerColor : TColor
        function GetRubberbandActive : boolean
        function GetRubberbandCreationColor : TColor
        function GetRubberbandSelectionColor : TColor
        function GetSelectionOwner : TComponent
        function GetSnapping : boolean
        function GetVisible : boolean
        procedure DoChangeProperties
        procedure GrabberMove ( {%H-} Grabber : TGrabber ; const OldRect , NewRect : TRect )
        procedure SetCacheGuideLines ( const AValue : boolean )
        procedure SetCustomForm
        procedure SetGrabbers ( AGrabIndex : TGrabIndex ; const AGrabber : TGrabber )
        procedure SetGrabberSize ( const NewSize : integer )
        procedure SetItems ( Index : integer ; ASelectedControl : TSelectedControl )
        procedure SetRubberbandActive ( const AValue : boolean )
        procedure SetRubberBandBounds ( ARect : TRect )
        procedure SetRubberbandType ( const AValue : TRubberbandType )
        procedure SetSnapping ( const AValue : boolean )
        procedure SetVisible ( const AValue : Boolean )
        function GetParentFormRelativeBounds ( AComponent : TComponent ) : TRect
        procedure GetCompSize ( var arr : TArrSize )
        protected
        procedure AdjustGrabbers
        procedure InvalidateGrabbers
        procedure InvalidateGuideLines
        procedure DoApplyUserBounds
        procedure UpdateRealBounds
        procedure UpdateParentChildFlags
        procedure DoDrawMarker ( Index : integer ; DC : TDesignerDeviceContext )
        // snapping
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        function CleanGridSizeX : integer
        function CleanGridSizeY : integer
        function PersistentAlignable ( APersistent : TPersistent ) : boolean
        function GetBottomGuideLine ( var ALine : TRect ) : boolean
        function GetLeftGuideLine ( var ALine : TRect ) : boolean
        function GetRightGuideLine ( var ALine : TRect ) : boolean
        function GetRealGrabberSize : integer
        function GetTopGuideLine ( var ALine : TRect ) : boolean
        procedure FindNearestBottomGuideLine ( var NearestInt : TNearestInt )
        procedure FindNearestClientLeftRight ( var NearestInt : TNearestInt )
        procedure FindNearestClientTopBottom ( var NearestInt : TNearestInt )
        procedure FindNearestGridX ( var NearestInt : TNearestInt )
        procedure FindNearestGridY ( var NearestInt : TNearestInt )
        procedure FindNearestLeftGuideLine ( var NearestInt : TNearestInt )
        procedure FindNearestOldBottom ( var NearestInt : TNearestInt )
        procedure FindNearestOldLeft ( var NearestInt : TNearestInt )
        procedure FindNearestOldRight ( var NearestInt : TNearestInt )
        procedure FindNearestOldTop ( var NearestInt : TNearestInt )
        procedure FindNearestRightGuideLine ( var NearestInt : TNearestInt )
        procedure FindNearestTopGuideLine ( var NearestInt : TNearestInt )
        procedure ImproveNearestInt ( var NearestInt : TNearestInt ; Candidate : integer )
        function GetFirstGridParent : TComponent
        function GetFirstGridRect : TRect
        public
        arrOldSize , arrNewSize : TArrSize

        constructor Create; reintroduce;
        destructor Destroy; override;
        procedure OnIdle ( Sender : TObject ; var {%H-} Done : Boolean )

        procedure BeginUpdate
        procedure EndUpdate
        procedure DoChange ( ForceUpdate : Boolean = False )
        property UpdateLock : integer read FUpdateLock

        // items
        property Items [ Index : integer ] : TSelectedControl read GetItems write SetItems
        default
        function Count : integer
        procedure Sort ( SortProc : TSelectionSortCompare )
        function IndexOf ( APersistent : TPersistent ) : integer
        function Add ( APersistent : TPersistent ) : integer
        procedure Remove ( APersistent : TPersistent )
        procedure Delete ( Index : integer )
        procedure Clear
        function Equals ( const ASelection : TPersistentSelectionList ) : boolean; reintroduce;
        function AssignPersistent ( APersistent : TPersistent ) : boolean
        procedure Assign ( AControlSelection : TControlSelection ); reintroduce;
        procedure AssignSelection ( const ASelection : TPersistentSelectionList )
        // set selection
        procedure GetSelection ( const ASelection : TPersistentSelectionList )
        function IsSelected ( APersistent : TPersistent ) : Boolean
        function IsOnlySelected ( APersistent : TPersistent ) : Boolean
        function ParentLevel : integer
        function OkToCopy : boolean
        function OnlyNonVisualPersistentsSelected : boolean
        function OnlyVisualComponentsSelected : boolean
        function OnlyInvisiblePersistentsSelected : boolean
        function OnlyBoundlessComponentsSelected : boolean
        function LookupRootSelected : boolean

        // resizing, moving, aligning, mirroring, ...
        function IsResizing : boolean
        procedure BeginResizing ( IsStartUndo : boolean )
        procedure EndResizing ( ApplyUserBounds , ActionIsProcess : boolean )
        procedure SaveBounds ( OnlyIfChanged : boolean = true )
        // store current bounds as base for resizing
        function BoundsHaveChangedSinceLastResize : boolean
        procedure UpdateBounds
        procedure RestoreBounds

        function MoveSelection ( dx , dy : integer ; TotalDeltas : Boolean ) : Boolean
        function MoveSelectionWithSnapping ( TotalDx , TotalDy : integer ) : Boolean
        procedure SizeSelection ( dx , dy : integer )
        procedure SetBounds ( NewLeft , NewTop , NewWidth , NewHeight : integer )
        procedure AlignComponents ( HorizAlignment , VertAlignment : TComponentAlignment )
        procedure MirrorHorizontal
        procedure MirrorVertical
        procedure SizeComponents ( HorizSizing : TComponentSizing ; AWidth : integer ; VertSizing : TComponentSizing ; AHeight : integer )
        procedure ScaleComponents ( Percent : integer )
        function CheckForLCLChanges ( Update : boolean ) : boolean

        // snapping
        function FindNearestSnapLeft ( ALeft , AWidth : integer ) : integer
        function FindNearestSnapLeft ( ALeft : integer ) : integer
        function FindNearestSnapRight ( ARight : integer ) : integer
        function FindNearestSnapTop ( ATop , AHeight : integer ) : integer
        function FindNearestSnapTop ( ATop : integer ) : integer
        function FindNearestSnapBottom ( ABottom : integer ) : integer
        function SnapGrabberMousePos ( const CurMousePos : TPoint ) : TPoint
        property Snapping : boolean read GetSnapping write SetSnapping
        procedure DrawGuideLines ( DC : TDesignerDeviceContext )
        property CacheGuideLines : boolean read GetCacheGuideLines write SetCacheGuideLines
        procedure InvalidateGuideLinesCache

        // grabbers and markers
        property GrabberSize : integer read FGrabberSize write SetGrabberSize
        property GrabberColor : TColor read GetGrabberColor
        procedure DrawGrabbers ( DC : TDesignerDeviceContext )
        function GrabberAtPos ( X , Y : integer ) : TGrabber
        property Grabbers [ AGrabIndex : TGrabIndex ] : TGrabber read GetGrabbers write SetGrabbers
        property MarkerSize : integer read FMarkerSize write FMarkerSize
        property MarkerColor : TColor read GetMarkerColor
        property OnChange : TOnSelectionUpdate read FOnChange write FOnChange
        property OnPropertiesChanged : TNotifyEvent read FOnPropertiesChanged write FOnPropertiesChanged
        procedure DrawMarker ( AComponent : TComponent ; DC : TDesignerDeviceContext )
        procedure DrawMarkerAt ( DC : TDesignerDeviceContext ; ALeft , ATop , AWidth , AHeight : integer )
        procedure DrawMarkers ( DC : TDesignerDeviceContext )
        property ActiveGrabber : TGrabber read FActiveGrabber write FActiveGrabber
        procedure InvalidateMarkers
        procedure InvalidateMarkersForComponent ( AComponent : TComponent )

        // user wished bounds:
        property Left : integer read FLeft
        property Top : integer read FTop
        property Width : integer read FWidth
        property Height : integer read FHeight

        // real current bounds
        property RealLeft : integer read FRealLeft
        property RealTop : integer read FRealTop
        property RealWidth : integer read FRealWidth
        property RealHeight : integer read FRealHeight

        // bounds before resizing
        property OldLeft : integer read FOldLeft
        property OldTop : integer read FOldTop
        property OldWidth : integer read FOldWidth
        property OldHeight : integer read FOldHeight

        // rubberband
        property RubberbandBounds : TRect read FRubberbandBounds write SetRubberbandBounds
        property RubberbandActive : boolean read GetRubberbandActive write SetRubberbandActive
        property RubberbandType : TRubberbandType read FRubberbandType write SetRubberbandType
        property RubberbandSelectionColor : TColor read GetRubberbandSelectionColor
        property RubberbandCreationColor : TColor read GetRubberbandCreationColor
        procedure DrawRubberband ( DC : TDesignerDeviceContext )

        procedure SelectAll ( ALookupRoot : TComponent )
        function SelectWithRubberBand ( ALookupRoot : TComponent ; AMediator : TDesignerMediator ; ClearBefore , ExclusiveOr : boolean ; MaxParentComponent : TComponent ) : boolean
        // return true if the selection has changed

        property Visible : boolean read GetVisible write SetVisible

        property SelectionForm : TCustomForm read FForm
        property Designer : TComponentEditorDesigner read FDesigner
        property Mediator : TDesignerMediator read FMediator
        property OnSelectionFormChanged : TOnSelectionFormChanged read FOnSelectionFormChanged write FOnSelectionFormChanged
        property LookupRoot : TComponent read FLookupRoot
        property ChangeStamp : int64 read FChangeStamp

var
    TheControlSelection : TControlSelection

implementation

const
    GRAB_CURSOR : array [ TGrabIndex ] of TCursor = ( crSizeNW , crSizeN , crSizeNE , crSizeW , crSizeE , crSizeSW , crSizeS , crSizeSE )

    GRAB_POSITIONS : array [ TGrabIndex ] of TGrabPositions = ( [ gpLeft , gpTop ] , [ gpTop ] , [ gpTop , gpRight ] , [ gpLeft ] , [ gpRight ] , [ gpLeft , gpBottom ] , [ gpBottom ] , [ gpBottom , gpRight ] )

function RoundToGrid ( p , GridOrigin , GridStep : integer ) : integer:
    if GridStep <= 1 then:
        exit ( p )
    GridOrigin := GridOrigin mod GridStep
    Result := p - GridOrigin + GridStep div 2
    Result := Result - Result mod GridStep + GridOrigin

{ TGrabber }

procedure TGrabber . SaveBounds:
    FOldLeft := FLeft
    FOldTop := FTop
    FOldWidth := FWidth
    FOldHeight := FHeight

procedure TGrabber . Move ( NewLeft , NewTop : integer ):
    var
        OldRect , NewRect : TRect
    if ( NewLeft = FLeft ) and ( NewTop = FTop ) then:
        exit
    GetRect ( OldRect )
    FLeft := NewLeft
    FTop := NewTop
    GetRect ( NewRect )
    if Assigned ( FOnMove ) then:
        FOnMove ( Self , OldRect , NewRect )

procedure TGrabber . GetRect ( out ARect : TRect ):
    ARect . Left := FLeft
    ARect . Top := FTop
    ARect . Right := FLeft + FWidth
    ARect . Bottom := FTop + FHeight

procedure TGrabber . InvalidateOnForm ( AForm : TCustomForm ):
    var
        ARect : TRect
    GetRect ( ARect )
    if AForm . HandleAllocated then:
        InvalidateDesignerRect ( AForm . Handle , @ ARect )

{ TSelectedControl }

constructor TSelectedControl . Create ( AnOwner : TControlSelection ; APersistent : TPersistent ):
    inherited Create
    FOwner := AnOwner
    FPersistent := APersistent
    FIsTComponent := FPersistent is TComponent
    FIsTControl := FPersistent is TControl
    FIsTWinControl := FPersistent is TWinControl
    FDesignerForm := GetDesignerForm ( FPersistent )
    GetIsNonVisualComponent
    FIsVisible := FIsTComponent and not ComponentIsInvisible ( TComponent ( APersistent ) )

function TSelectedControl . GetIsNonVisualComponent : boolean:
    //recalculate because FIsNonVisualComponent doesn't work properly for Non LCL
    FIsNonVisualComponent := FIsTComponent and ( not FIsTControl )
    if ( Owner . Mediator <> nil ) and FIsTComponent then:
        FIsNonVisualComponent := Owner . Mediator . ComponentIsIcon ( TComponent ( FPersistent ) )
    Result := FIsNonVisualComponent

destructor TSelectedControl . Destroy:
    inherited Destroy

procedure TSelectedControl . SetBounds ( ALeft , ATop , AWidth , AHeight : integer ):
    FMovedResizedBounds := Bounds ( ALeft , ATop , AWidth , AHeight )
    if Owner . Mediator <> nil then:
        Owner . Mediator . SetBounds ( TComponent ( FPersistent ) , FMovedResizedBounds )
    else if FIsTControl then:
        TControl ( FPersistent ) . SetBounds ( ALeft , ATop , AWidth , AHeight )
    else if FIsNonVisualComponent then:
        if ( Left <> ALeft ) or ( Top <> ATop ) then:
            //debugln(['TSelectedControl.SetBounds Old=',Left,',',Top,' New=',ALeft,',',ATop]);
            InvalidateNonVisualPersistent
            Left := ALeft
            Top := ATop
            InvalidateNonVisualPersistent
            //debugln(['TSelectedControl.SetBounds Now=',Left,',',Top,' Expected=',ALeft,',',ATop]);

function TSelectedControl . GetBounds : TRect:
    var
        aLeft : integer
        aTop : integer
        aWidth : integer
        aHeight : integer
    if FIsTComponent then:
        if Owner . Mediator <> nil then:
            Owner . Mediator . GetBounds ( TComponent ( FPersistent ) , Result )
        else:
            GetComponentBounds ( TComponent ( FPersistent ) , aLeft , aTop , aWidth , aHeight )
            Result := Bounds ( aLeft , aTop , aWidth , aHeight )
    else:
        Result := Rect ( 0 , 0 , 0 , 0 )

procedure TSelectedControl . SetFormRelativeBounds ( ALeft , ATop , AWidth , AHeight : integer ):
    var
        ParentOffset : TPoint
        OldBounds : TRect
    if not FIsTComponent then:
        exit
    if Owner . Mediator <> nil then:
        if Owner . Mediator . ComponentIsIcon ( TComponent ( FPersistent ) ) then:
            SetBounds ( ALeft , ATop , AWidth , AHeight )
        else:
            Owner . Mediator . GetBounds ( TComponent ( FPersistent ) , OldBounds )
            ParentOffset := Owner . Mediator . GetComponentOriginOnForm ( TComponent ( FPersistent ) )
            dec ( ParentOffset . X , OldBounds . Left )
            dec ( ParentOffset . Y , OldBounds . Top )
            SetBounds ( ALeft - ParentOffset . X , ATop - ParentOffset . Y , AWidth , AHeight )
    else:
        ParentOffset := GetParentFormRelativeParentClientOrigin ( TComponent ( FPersistent ) )
        SetBounds ( ALeft - ParentOffset . X , ATop - ParentOffset . Y , AWidth , AHeight )

procedure TSelectedControl . GetFormRelativeBounds ( out ALeft , ATop , AWidth , AHeight : integer ; StoreAsUsed : boolean ):
    var
        ALeftTop : TPoint
        CurBounds : TRect
    if FIsTComponent then:
        if Owner . Mediator <> nil then:
            if Owner . Mediator . ComponentIsIcon ( TComponent ( FPersistent ) ) then:
                GetComponentBounds ( TComponent ( FPersistent ) , ALeft , ATop , AWidth , AHeight )
            else:
                ALeftTop := Owner . Mediator . GetComponentOriginOnForm ( TComponent ( FPersistent ) )
                Owner . Mediator . GetBounds ( TComponent ( FPersistent ) , CurBounds )
                ALeft := ALeftTop . X
                ATop := ALeftTop . Y
                AWidth := CurBounds . Right - CurBounds . Left
                AHeight := CurBounds . Bottom - CurBounds . Top
        else:
            ALeftTop := GetParentFormRelativeTopLeft ( TComponent ( FPersistent ) )
            ALeft := ALeftTop . X
            ATop := ALeftTop . Y
            AWidth := GetComponentWidth ( TComponent ( FPersistent ) )
            AHeight := GetComponentHeight ( TComponent ( FPersistent ) )
    else:
        ALeft := 0
        ATop := 0
        AWidth := 0
        AHeight := 0
    if StoreAsUsed then:
        SetUsedBounds ( ALeft , ATop , AWidth , AHeight )

procedure TSelectedControl . SetUsedBounds ( ALeft , ATop , AWidth , AHeight : integer ):
    FUsedLeft := ALeft
    FUsedTop := ATop
    FUsedWidth := AWidth
    FUsedHeight := AHeight

procedure TSelectedControl . SaveBounds:
    var
        r : TRect
    if not FIsTComponent then:
        exit
    if Owner . Mediator <> nil then:
        if Owner . Mediator . ComponentIsIcon ( TComponent ( FPersistent ) ) then:
            GetComponentBounds ( TComponent ( FPersistent ) , FOldLeft , FOldTop , FOldWidth , FOldHeight )
        else:
            Owner . Mediator . GetBounds ( TComponent ( FPersistent ) , r )
            FOldLeft := r . Left
            FOldTop := r . Top
            FOldWidth := r . Right - r . Left
            FOldHeight := r . Bottom - r . Top
        FOldFormRelativeLeftTop := Owner . Mediator . GetComponentOriginOnForm ( TComponent ( FPersistent ) )
    else:
        GetComponentBounds ( TComponent ( FPersistent ) , FOldLeft , FOldTop , FOldWidth , FOldHeight )
        FOldFormRelativeLeftTop := GetParentFormRelativeTopLeft ( TComponent ( FPersistent ) )

function TSelectedControl . BoundsHaveChangedSinceLastResize : boolean:
    var
        r : TRect
    r := GetBounds
    Result := not SameRect ( @ r , @ FMovedResizedBounds )

function TSelectedControl . IsTopLvl : boolean:
    Result := ( not FIsTComponent ) or ( TComponent ( FPersistent ) . Owner = nil ) or ( FIsTControl and ( TControl ( FPersistent ) . Parent = nil ) )

function TSelectedControl . ChildInSelection : boolean:
    if Owner <> nil then:
        Owner . UpdateParentChildFlags
        Result := scfChildInSelection in FFlags
    else:
        Result := false

function TSelectedControl . ParentInSelection : boolean:
    if Owner <> nil then:
        Owner . UpdateParentChildFlags
        Result := scfParentInSelection in FFlags
    else:
        Result := false

procedure TSelectedControl . InvalidateNonVisualPersistent:
    var
        AForm : TCustomForm
        CompRect : TRect
    AForm := DesignerForm
    if ( AForm = nil ) or ( not FIsTComponent ) then:
        Exit

    CompRect . Left := LeftFromDesignInfo ( TComponent ( FPersistent ) . DesignInfo )
    CompRect . Top := TopFromDesignInfo ( TComponent ( FPersistent ) . DesignInfo )
    CompRect . Right := CompRect . Left + NonVisualCompWidth
    CompRect . Bottom := CompRect . Top + NonVisualCompWidth

    if AForm . HandleAllocated then:
        InvalidateDesignerRect ( AForm . Handle , @ CompRect )

function TSelectedControl . GetLeft : integer:
    var
        r : TRect
    if FIsTComponent then:
        if Owner . Mediator <> nil then:
            Owner . Mediator . GetBounds ( TComponent ( FPersistent ) , r )
            Result := r . Left
        else:
            Result := GetComponentLeft ( TComponent ( FPersistent ) )
    else:
        Result := 0

procedure TSelectedControl . SetLeft ( ALeft : integer ):
    var
        r : TRect
    if FIsTControl then:
        TControl ( FPersistent ) . Left := Aleft
    else if FIsTComponent then:
        if Owner . Mediator <> nil then:
            Owner . Mediator . GetBounds ( TComponent ( FPersistent ) , r )
            r . Left := ALeft
            Owner . Mediator . SetBounds ( TComponent ( FPersistent ) , r )
        else:
            ALeft := Max ( Low ( SmallInt ) , Min ( ALeft , High ( SmallInt ) ) )
            TComponent ( FPersistent ) . DesignInfo := LeftTopToDesignInfo ( ALeft , Top )

function TSelectedControl . GetTop : integer:
    var
        r : TRect
    if FIsTComponent then:
        if Owner . Mediator <> nil then:
            Owner . Mediator . GetBounds ( TComponent ( FPersistent ) , r )
            Result := r . Top
        else:
            Result := GetComponentTop ( TComponent ( FPersistent ) )
    else:
        Result := 0

procedure TSelectedControl . SetTop ( ATop : integer ):
    var
        r : TRect
    if FIsTControl then:
        TControl ( FPersistent ) . Top := ATop
    else if FIsTComponent then:
        if Owner . Mediator <> nil then:
            Owner . Mediator . GetBounds ( TComponent ( FPersistent ) , r )
            r . Top := ATop
            Owner . Mediator . SetBounds ( TComponent ( FPersistent ) , r )
        else:
            ATop := Max ( Low ( SmallInt ) , Min ( ATop , High ( SmallInt ) ) )
            TComponent ( FPersistent ) . DesignInfo := LeftTopToDesignInfo ( Left , ATop )

function TSelectedControl . GetWidth : integer:
    var
        r : TRect
    Result := 0
    if FIsTComponent then:
        if Owner . Mediator <> nil then:
            Owner . Mediator . GetBounds ( TComponent ( FPersistent ) , r )
            Result := r . Right - r . Left
        else:
            Result := GetComponentWidth ( TComponent ( FPersistent ) )

procedure TSelectedControl . SetWidth ( AWidth : integer ):
    var
        r : TRect
    if FIsTControl then:
        TControl ( FPersistent ) . Width := AWidth
    else if FIsTComponent and ( Owner . Mediator <> nil ) then:
        Owner . Mediator . GetBounds ( TComponent ( FPersistent ) , r )
        r . Right := r . Left + AWidth
        Owner . Mediator . SetBounds ( TComponent ( FPersistent ) , r )

function TSelectedControl . GetHeight : integer:
    var
        r : TRect
    if FIsTComponent then:
        if Owner . Mediator <> nil then:
            Owner . Mediator . GetBounds ( TComponent ( FPersistent ) , r )
            Result := r . Bottom - r . Top
        else:
            Result := GetComponentHeight ( TComponent ( FPersistent ) )
    else:
        Result := 0

procedure TSelectedControl . SetHeight ( AHeight : integer ):
    var
        r : TRect
    if FIsTControl then:
        TControl ( FPersistent ) . Height := AHeight
    else if FIsTComponent and ( Owner . Mediator <> nil ) then:
        Owner . Mediator . GetBounds ( TComponent ( FPersistent ) , r )
        r . Bottom := r . Top + AHeight
        Owner . Mediator . SetBounds ( TComponent ( FPersistent ) , r )

{ TControlSelection }

constructor TControlSelection . Create:
    var
        g : TGrabIndex
    inherited Create ( nil )
    FControls := TList . Create
    FGrabberSize := 5
    FMarkerSize := 5
    for g := Low ( TGrabIndex ) to High ( TGrabIndex ) do:
        FGrabbers [ g ] := TGrabber . Create
        FGrabbers [ g ] . Positions := GRAB_POSITIONS [ g ]
        FGrabbers [ g ] . GrabIndex := g
        FGrabbers [ g ] . Cursor := GRAB_CURSOR [ g ]
        FGrabbers [ g ] . OnMove := @ GrabberMove
    FForm := nil
    FLookupRoot := nil
    FActiveGrabber := nil
    FUpdateLock := 0
    FStates := [ cssOnlyNonVisualNeedsUpdate , cssOnlyVisualNeedsUpdate , cssOnlyInvisibleNeedsUpdate , cssOnlyBoundLessNeedsUpdate , cssParentLevelNeedsUpdate , cssCacheGuideLines ]
    FRubberbandType := rbtSelection
    FRubberbandCreationColor := clMaroon
    FRubberbandSelectionColor := clNavy
    Application . AddOnIdleHandler ( @ OnIdle )

destructor TControlSelection . Destroy:
    var
        g : TGrabIndex
    Application . RemoveAllHandlersOfObject ( Self )
    Clear
    FControls . Free
    for g := Low ( TGrabIndex ) to High ( TGrabIndex ) do:
        FGrabbers [ g ] . Free
    inherited Destroy

procedure TControlSelection . OnIdle ( Sender : TObject ; var Done : Boolean ):
    CheckForLCLChanges ( true )

procedure TControlSelection . BeginUpdate:
    inc ( FUpdateLock )

procedure TControlSelection . EndUpdate:
    if FUpdateLock <= 0 then:
        DebugLn ( 'WARNING: TControlSelection.EndUpdate FUpdateLock=' , IntToStr ( FUpdateLock ) )
        exit
    dec ( FUpdateLock )
    if FUpdateLock = 0 then:
        if cssChangedDuringLock in FStates then:
            DoChange
        if cssBoundsNeedsUpdate in FStates then:
            UpdateBounds
        if cssBoundsNeedsSaving in FStates then:
            SaveBounds

procedure TControlSelection . BeginResizing ( IsStartUndo : boolean ):
    if FResizeLockCount = 0 then:
        BeginUpdate
    inc ( FResizeLockCount )

    SetLength ( arrOldSize , Count )
    GetCompSize ( arrOldSize )

    if ( Designer <> nil ) and ( Count > 0 ) and ( Designer . FUndoState = ucsNone ) and IsStartUndo then:
        Designer . FUndoState := ucsStartChange

procedure TControlSelection . EndResizing ( ApplyUserBounds , ActionIsProcess : boolean ):
    var
        IsActionsBegin : boolean

    function SaveAct ( AIndex : integer ) : boolean:
        var
            CurrComp : TComponent
        Result := false
        if ( Designer . FUndoState = ucsStartChange ) and Items [ AIndex ] . IsTComponent then:
            CurrComp := TComponent ( Items [ AIndex ] . Persistent )
            if ( SelectionForm <> CurrComp ) and ( CurrComp . Owner <> SelectionForm ) then:
                exit
            Result := ( ( arrOldSize [ AIndex , 0 ] <> arrNewSize [ AIndex , 0 ] ) or ( arrOldSize [ AIndex , 1 ] <> arrNewSize [ AIndex , 1 ] ) or ( arrOldSize [ AIndex , 2 ] <> arrNewSize [ AIndex , 2 ] ) or ( arrOldSize [ AIndex , 3 ] <> arrNewSize [ AIndex , 3 ] ) )
            if Result then:
                with Designer do:
                    AddUndoAction ( CurrComp , uopChange , not ( IsActionsBegin ) , 'Top' , arrOldSize [ AIndex , 0 ] , arrNewSize [ AIndex , 0 ] )
                    AddUndoAction ( CurrComp , uopChange , false , 'Left' , arrOldSize [ AIndex , 1 ] , arrNewSize [ AIndex , 1 ] )
                    AddUndoAction ( CurrComp , uopChange , false , 'Height' , arrOldSize [ AIndex , 2 ] , arrNewSize [ AIndex , 2 ] )
                    AddUndoAction ( CurrComp , uopChange , false , 'Width' , arrOldSize [ AIndex , 3 ] , arrNewSize [ AIndex , 3 ] )

    var
        i : integer
    if FResizeLockCount <= 0 then:
        DebugLn ( 'WARNING: TControlSelection.EndResizing FResizeLockCount=' , IntToStr ( FResizeLockCount ) )
        exit
    if FResizeLockCount = 1 then:
        if ApplyUserBounds then:
            DoApplyUserBounds

    IsActionsBegin := false
    SetLength ( arrNewSize , Count )
    GetCompSize ( arrNewSize )
    for i := 0 to Count - 1 do:
        IsActionsBegin := SaveAct ( i ) or IsActionsBegin
    if ActionIsProcess then:
        if IsActionsBegin then:
            ( FindRootDesigner ( Items [ 0 ] . Persistent ) as TComponentEditorDesigner ) . FUndoState := ucsSaveChange
    else:
        ( FindRootDesigner ( Items [ 0 ] . Persistent ) as TComponentEditorDesigner ) . FUndoState := ucsNone

    dec ( FResizeLockCount )
    if FResizeLockCount > 0 then:
        exit
    EndUpdate

procedure TControlSelection . SetCacheGuideLines ( const AValue : boolean ):
    if CacheGuideLines = AValue then:
        exit
    if AValue then:
        Include ( FStates , cssCacheGuideLines )
    else:
        Exclude ( FStates , cssCacheGuideLines )
    InvalidateGuideLinesCache

function TControlSelection . GetSnapping : boolean:
    Result := cssSnapping in FStates

function TControlSelection . GetVisible : boolean:
    Result := cssVisible in FStates

function TControlSelection . GetRubberbandActive : boolean:
    Result := cssRubberbandActive in FStates

function TControlSelection . GetRubberbandCreationColor : TColor:
    Result := EnvironmentGuiOpts . RubberbandCreationColor

function TControlSelection . GetRubberbandSelectionColor : TColor:
    Result := EnvironmentGuiOpts . RubberbandSelectionColor

procedure TControlSelection . GrabberMove ( Grabber : TGrabber ; const OldRect , NewRect : TRect ):
    if FForm = nil then:
        exit
    {if Grabber.Positions=[gpTop,gpLeft] then begin
    writeln('TControlSelection.GrabberMove ',
      ' OldRect=',OldRect.Left,',',OldRect.Top,',',OldRect.Right,',',OldRect.Bottom,
      ' NewRect=',NewRect.Left,',',NewRect.Top,',',NewRect.Right,',',NewRect.Bottom,
      ' ');
  end;}
    if FForm . HandleAllocated then:
        InvalidateDesignerRect ( FForm . Handle , @ OldRect )
        InvalidateDesignerRect ( FForm . Handle , @ NewRect )

function TControlSelection . GetCacheGuideLines : boolean:
    Result := cssCacheGuideLines in FStates

function TControlSelection . GetGrabberColor : TColor:
    Result := EnvironmentGuiOpts . GrabberColor

function TControlSelection . GetMarkerColor : TColor:
    Result := EnvironmentGuiOpts . MarkerColor

procedure TControlSelection . SetCustomForm:
    var
        OldCustomForm , NewCustomForm : TCustomForm
    if Count > 0 then:
        NewCustomForm := Items [ 0 ] . DesignerForm
    else:
        NewCustomForm := nil
    if NewCustomForm = FForm then:
        exit
    // form changed
    InvalidateGuideLines
    InvalidateGrabbers
    OldCustomForm := FForm
    FForm := NewCustomForm
    if FForm is FormEditingHook . NonFormProxyDesignerForm [ NonControlProxyDesignerFormId ] then:
        FMediator := ( FForm as INonControlDesigner ) . Mediator
    else:
        FMediator := nil
    FLookupRoot := GetSelectionOwner
    FDesigner := nil
    if Count > 0 then:
        FDesigner := TComponentEditorDesigner ( FindRootDesigner ( Items [ 0 ] . Persistent ) )
    if Assigned ( FOnSelectionFormChanged ) then:
        FOnSelectionFormChanged ( Self , OldCustomForm , NewCustomForm )

function TControlSelection . GetGrabbers ( AGrabIndex : TGrabIndex ) : TGrabber:
    Result := FGrabbers [ AGrabIndex ]

procedure TControlSelection . SetGrabbers ( AGrabIndex : TGrabIndex ; const AGrabber : TGrabber ):
    FGrabbers [ AGrabIndex ] := AGrabber

procedure TControlSelection . SetGrabberSize ( const NewSize : integer ):
    if NewSize = FGrabberSize then:
        exit
    FGrabberSize := NewSize

procedure TControlSelection . UpdateBounds:
    if FUpdateLock > 0 then:
        Include ( FStates , cssBoundsNeedsUpdate )
        exit
    UpdateRealBounds
    FLeft := FRealLeft
    FTop := FRealTop
    FWidth := FRealWidth
    FHeight := FRealHeight
    InvalidateGuideLinesCache
    Exclude ( FStates , cssBoundsNeedsUpdate )
    DoChangeProperties

procedure TControlSelection . RestoreBounds:
    var
        i : integer
        OldLeftTop : TPoint
    BeginUpdate
    FLeft := OldLeft
    FTop := OldTop
    FWidth := FOldWidth
    FHeight := FOldHeight
    for i := 0 to Count - 1 do:
        with Items [ i ] do:
            OldLeftTop := OldFormRelativeLeftTop
            SetFormRelativeBounds ( OldLeftTop . X , OldLeftTop . Y , OldWidth , OldHeight )
    UpdateBounds
    EndUpdate

procedure TControlSelection . AdjustGrabbers:
    var
        g : TGrabIndex
        OutPix , InPix , NewGrabberLeft , NewGrabberTop , AGrabberSize : integer
    AGrabberSize := GetRealGrabberSize
    OutPix := AGrabberSize div 2
    InPix := AGrabberSize - OutPix
    for g := Low ( TGrabIndex ) to High ( TGrabIndex ) do:
        if gpLeft in FGrabbers [ g ] . Positions then:
            NewGrabberLeft := FRealLeft - OutPix
        else if gpRight in FGrabbers [ g ] . Positions then:
            NewGrabberLeft := FRealLeft + FRealWidth - InPix
        else:
            NewGrabberLeft := FRealLeft + ( ( FRealWidth - AGrabberSize ) div 2 )
        if gpTop in FGrabbers [ g ] . Positions then:
            NewGrabberTop := FRealTop - OutPix
        else if gpBottom in FGrabbers [ g ] . Positions then:
            NewGrabberTop := FRealTop + FRealHeight - InPix
        else:
            NewGrabberTop := FRealTop + ( ( FRealHeight - AGrabberSize ) div 2 )
        FGrabbers [ g ] . Width := AGrabberSize
        FGrabbers [ g ] . Height := AGrabberSize
        FGrabbers [ g ] . Move ( NewGrabberLeft , NewGrabberTop )

procedure TControlSelection . InvalidateGrabbers:
    var
        g : TGrabIndex
    if cssGrabbersPainted in FStates then:
        for g := Low ( TGrabIndex ) to High ( TGrabIndex ) do:
            FGrabbers [ g ] . InvalidateOnForm ( FForm )
        Exclude ( FStates , cssGrabbersPainted )

procedure TControlSelection . InvalidateGuideLines:
    var
        g : TGuideLineType
        LineRect : TRect
    if ( FForm = nil ) or ( not FForm . HandleAllocated ) then:
        exit
    if ( cssGuideLinesPainted in FStates ) then:
        if ( FForm <> nil ) and CacheGuideLines then:
            for g := Low ( TGuideLineType ) to High ( TGuideLineType ) do:
                if FGuideLinesCache [ g ] . PaintedLineValid then:
                    LineRect := FGuideLinesCache [ g ] . PaintedLine
                    if LineRect . Top = LineRect . Bottom then:
                        inc ( LineRect . Bottom )
                    if LineRect . Left = LineRect . Right then:
                        inc ( LineRect . Right )
                    InvalidateDesignerRect ( FForm . Handle , @ LineRect )
        Exclude ( FStates , cssGuideLinesPainted )

procedure TControlSelection . DoApplyUserBounds:
    var
        i : integer
        OldLeftTop : TPoint
        NewLeft , NewTop , NewRight , NewBottom , NewWidth , NewHeight : integer
        Item : TSelectedControl
    BeginUpdate
    try:
        if Count = 1 then:
            // single selection
            NewLeft := FLeft
            NewTop := FTop
            NewRight := FLeft + FWidth
            NewBottom := FTop + FHeight
            {$IFDEF VerboseDesigner}
            DebugLn ( '[TControlSelection.DoApplyUserBounds] S Old=' , DbgS ( FOldLeft , FOldTop , FOldWidth , FOldHeight ) , ' User=' , Dbgs ( FLeft , FTop , FWidth , FHeight ) )
            {$ENDIF}
            Item := Items [ 0 ]
            //DebugLn(['TControlSelection.DoApplyUserBounds BEFORE ',Items.Left,' ',Items[0].Top]);
            if Item . IsTComponent and ( not ComponentBoundsDesignable ( TComponent ( Item . Persistent ) ) ) then:
                exit
            Item . SetFormRelativeBounds ( Min ( NewLeft , NewRight ) , Min ( NewTop , NewBottom ) , Abs ( FWidth ) , Abs ( FHeight ) )
            //DebugLn(['TControlSelection.DoApplyUserBounds AFTER ',Items.Left,' ',Items[0].Top]);
            InvalidateGuideLinesCache
        else if Count > 1 then:
            // multi selection
            {$IFDEF VerboseDesigner}
            DebugLn ( '[TControlSelection.DoApplyUserBounds] M Old=' , DbgS ( FOldLeft , FOldTop , FOldWidth , FOldHeight ) , ' User=' , DbgS ( FLeft , FTop , FWidth , FHeight ) )
            {$ENDIF}

            // ToDo: sort selection with parent level and size/move parents first

            if ( FOldWidth <> 0 ) and ( FOldHeight <> 0 ) then:
                for i := 0 to Count - 1 do:
                    Item := Items [ i ]
                    if Item . IsTComponent and ( not ComponentBoundsDesignable ( TComponent ( Item . Persistent ) ) ) then:
                        continue
                    OldLeftTop := Items [ i ] . OldFormRelativeLeftTop
                    //if i=0 then debugln(['TControlSelection.DoApplyUserBounds OldLeftTop=',dbgs(OldLeftTop),' FWidth=',FWidth,' FHeight=',FHeight]);
                    NewLeft := FLeft + round ( ( single ( OldLeftTop . X - FOldLeft ) * single ( FWidth ) ) / single ( FOldWidth ) )
                    NewTop := FTop + round ( ( single ( OldLeftTop . Y - FOldTop ) * single ( FHeight ) ) / single ( FOldHeight ) )
                    NewWidth := round ( single ( Item . OldWidth * FWidth ) / single ( FOldWidth ) )
                    NewHeight := round ( single ( Item . OldHeight * FHeight ) / single ( FOldHeight ) )
                    if NewWidth < 0 then:
                        NewWidth := - NewWidth
                        dec ( NewLeft , NewWidth )
                    if NewWidth < 1 then:
                        NewWidth := 1
                    if NewHeight < 0 then:
                        NewHeight := - NewHeight
                        dec ( NewTop , NewHeight )
                    if NewHeight < 1 then:
                        NewHeight := 1
                    Item . SetFormRelativeBounds ( NewLeft , NewTop , NewWidth , NewHeight )
                    {$IFDEF VerboseDesigner}
                    DebugLn ( [ ' i=' , i , ' ' , DbgSName ( Item . Persistent ) , ' Expected=' , NewLeft , ',' , NewTop , ',' , NewWidth , 'x' , NewHeight , ' Actual=' , Item . Left , ',' , Item . Top , ',' , Item . Width , 'x' , Item . Height ] )
                    {$ENDIF}
                InvalidateGuideLinesCache
    finally:
        UpdateBounds
        EndUpdate

procedure TControlSelection . UpdateRealBounds:
    var
        i : integer
        NextRealLeft , NextRealTop , NextRealHeight , NextRealWidth : integer
    if FControls . Count >= 1 then:
        Items [ 0 ] . GetFormRelativeBounds ( FRealLeft , FRealTop , FRealWidth , FRealHeight , true )
        //DebugLn(['TControlSelection.UpdateRealBounds ',FRealLeft,',',FRealTop,',',FRealWidth,'x',FRealHeight]);
        for i := 1 to FControls . Count - 1 do:
            Items [ i ] . GetFormRelativeBounds ( NextRealLeft , NextRealTop , NextRealWidth , NextRealHeight , true )
            if FRealLeft > NextRealLeft then:
                inc ( FRealWidth , FRealLeft - NextRealLeft )
                FRealLeft := NextRealLeft
            if FRealTop > NextRealTop then:
                inc ( FRealHeight , FRealTop - NextRealTop )
                FRealTop := NextRealTop
            FRealWidth := Max ( FRealLeft + FRealWidth , NextRealLeft + NextRealWidth ) - FRealLeft
            FRealHeight := Max ( FRealTop + FRealHeight , NextRealTop + NextRealHeight ) - FRealTop
        AdjustGrabbers
        InvalidateGuideLines

procedure TControlSelection . UpdateParentChildFlags:
    var
        i , j , Cnt : integer
        Control1 , Control2 : TControl
    if not ( cssParentChildFlagsNeedUpdate in FStates ) then:
        exit
    Cnt := Count
    for i := 0 to Cnt - 1 do:
        Items [ i ] . FFlags := Items [ i ] . FFlags - [ scfParentInSelection , scfChildInSelection ]
    for i := 0 to Cnt - 1 do:
        if not Items [ i ] . IsTControl then:
            continue
        Control1 := TControl ( Items [ i ] . Persistent )
        for j := 0 to Cnt - 1 do:
            if not Items [ j ] . IsTControl then:
                continue
            Control2 := TControl ( Items [ j ] . Persistent )
            if i = j then:
                continue
            if Control1 . IsParentOf ( Control2 ) then:
                Include ( Items [ i ] . FFlags , scfChildInSelection )
                Include ( Items [ j ] . FFlags , scfParentInSelection )
    Exclude ( FStates , cssParentChildFlagsNeedUpdate )

procedure TControlSelection . DoDrawMarker ( Index : integer ; DC : TDesignerDeviceContext ):
    var
        CompLeft , CompTop , CompWidth , CompHeight : integer
        DCOrigin : TPoint
        CurItem : TSelectedControl
    CurItem := Items [ Index ]
    if not CurItem . IsTComponent then:
        exit

    CurItem . GetFormRelativeBounds ( CompLeft , CompTop , CompWidth , CompHeight )
    DCOrigin := DC . FormOrigin
    CompLeft := CompLeft - DCOrigin . X
    CompTop := CompTop - DCOrigin . Y

    {writeln('DoDrawMarker A ',FForm.Name
    ,' Component',AComponent.Name,',',CompLeft,',',CompLeft
    ,' DCOrigin=',DCOrigin.X,',',DCOrigin.Y
    );}

    DrawMarkerAt ( DC , CompLeft , CompTop , CompWidth , CompHeight )
    CurItem . Flags := CurItem . Flags + [ scfMarkersPainted ]
    CurItem . MarkerPaintedBounds := Bounds ( CompLeft , CompTop , CompWidth , CompHeight )

procedure TControlSelection . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if Operation = opRemove then:
        Remove ( AComponent )

function TControlSelection . CleanGridSizeX : integer:
    Result := EnvironmentGuiOpts . GridSizeX
    if Result < 1 then:
        Result := 1

function TControlSelection . CleanGridSizeY : integer:
    Result := EnvironmentGuiOpts . GridSizeY
    if Result < 1 then:
        Result := 1

function TControlSelection . PersistentAlignable ( APersistent : TPersistent ) : boolean:
    var
        CurParentLevel : integer
        AComponent : TComponent
    Result := false
    if not ( APersistent is TComponent ) then:
        exit
    AComponent := TComponent ( APersistent )
    if AComponent = nil then:
        exit
    if AComponent is TControl then:
        if not ControlIsInDesignerVisible ( TControl ( AComponent ) ) then:
            //writeln('not alignable: A not ControlIsDesignerVisible ',AComponent.Name);
            exit
        if Count > 0 then:
            if OnlyNonVisualPersistentsSelected then:
                //writeln('not alignable: B OnlyNonVisualPersistentsSelected ',AComponent.Name);
                exit
        if ParentLevel > 0 then:
            CurParentLevel := GetParentLevel ( TControl ( AComponent ) )
            if CurParentLevel <> ParentLevel then:
                //writeln('not alignable: C CurParentLevel<>ParentLevel ',AComponent.Name,' ',CurParentLevel,'<>',ParentLevel);
                exit
    else:
        if ComponentIsInvisible ( AComponent ) then:
            exit
        if ( Count > 0 ) and OnlyVisualComponentsSelected then:
            exit
    if IsSelected ( AComponent ) then:
        exit

    Result := true

procedure TControlSelection . ImproveNearestInt ( var NearestInt : TNearestInt ; Candidate : integer ):
    if ( not NearestInt . Valid ) or ( Abs ( NearestInt . OldValue - NearestInt . NewValue ) > Abs ( NearestInt . OldValue - Candidate ) ) then:
        NearestInt . Valid := true
        NearestInt . NewValue := Candidate

function TControlSelection . GetFirstGridParent : TComponent:
    var
        aControl : TControl
        i : Integer
    if cssGridParentNeedsUpdate in FStates then:
        if LookupRootSelected or OnlyNonVisualPersistentsSelected then:
            FGridParent := LookupRoot
        else:
            FGridParent := nil
            for i := 0 to Count - 1 do:
                if not Items [ i ] . IsTControl then:
                    continue
                aControl := TControl ( Items [ i ] . Persistent )
                if aControl . Parent <> nil then:
                    aControl := aControl . Parent
                if ( FGridParent = nil ) or aControl . IsParentOf ( TControl ( FGridParent ) ) then:
                    FGridParent := aControl
        Exclude ( FStates , cssGridParentNeedsUpdate )
    Result := FGridParent

function TControlSelection . GetFirstGridRect : TRect:
    var
        GridParent : TComponent
        p : types . TPoint
    if cssGridRectNeedsUpdate in FStates then:
        GridParent := GetFirstGridParent
        if GridParent is TWinControl then:
            FGridRect := TWinControl ( GridParent ) . ClientRect
            p := GetParentFormRelativeClientOrigin ( GridParent )
            FGridRect . Left += p . x
            FGridRect . Top += p . y
            FGridRect . Right += p . x
            FGridRect . Bottom += p . y
        else:
            FGridRect := FForm . ClientRect
        Exclude ( FStates , cssGridRectNeedsUpdate )
    Result := FGridRect

procedure TControlSelection . FindNearestClientLeftRight ( var NearestInt : TNearestInt ):
    var
        MaxDist : integer
    MaxDist := ( CleanGridSizeX + 1 ) div 2
    if NearestInt . OldValue < MaxDist then:
        ImproveNearestInt ( NearestInt , 0 )
    if ( FForm <> nil ) and ( Abs ( NearestInt . OldValue - FForm . ClientWidth ) < MaxDist ) then:
        ImproveNearestInt ( NearestInt , FForm . ClientWidth )

procedure TControlSelection . FindNearestClientTopBottom ( var NearestInt : TNearestInt ):
    var
        MaxDist : integer
    MaxDist := ( CleanGridSizeY + 1 ) div 2
    if NearestInt . OldValue < MaxDist then:
        ImproveNearestInt ( NearestInt , 0 )
    if ( FForm <> nil ) and ( Abs ( NearestInt . OldValue - FForm . ClientHeight ) < MaxDist ) then:
        ImproveNearestInt ( NearestInt , FForm . ClientHeight )

procedure TControlSelection . FindNearestOldLeft ( var NearestInt : TNearestInt ):
    var
        MaxDist : integer
    MaxDist := ( CleanGridSizeX + 1 ) div 2
    if Abs ( NearestInt . OldValue - FOldLeft ) < MaxDist then:
        ImproveNearestInt ( NearestInt , FOldLeft )

procedure TControlSelection . FindNearestOldRight ( var NearestInt : TNearestInt ):
    var
        MaxDist , FOldRight : integer
    MaxDist := ( CleanGridSizeX + 1 ) div 2
    FOldRight := FOldLeft + FOldWidth
    if Abs ( NearestInt . OldValue - FOldRight ) < MaxDist then:
        ImproveNearestInt ( NearestInt , FOldRight )

procedure TControlSelection . FindNearestOldTop ( var NearestInt : TNearestInt ):
    var
        MaxDist : integer
    MaxDist := ( CleanGridSizeY + 1 ) div 2
    if Abs ( NearestInt . OldValue - FOldTop ) < MaxDist then:
        ImproveNearestInt ( NearestInt , FOldTop )

procedure TControlSelection . FindNearestOldBottom ( var NearestInt : TNearestInt ):
    var
        MaxDist , FOldBottom : integer
    MaxDist := ( CleanGridSizeY + 1 ) div 2
    FOldBottom := FOldTop + FOldHeight
    if Abs ( NearestInt . OldValue - FOldBottom ) < MaxDist then:
        ImproveNearestInt ( NearestInt , FOldBottom )

procedure TControlSelection . FindNearestLeftGuideLine ( var NearestInt : TNearestInt ):
    var
        i , CurLeft , MaxDist , CurDist : integer
        AComponent : TComponent
    if ( not EnvironmentGuiOpts . SnapToGuideLines ) or ( FLookupRoot = nil ) then:
        exit
    // search in all not selected components
    MaxDist := ( CleanGridSizeX + 1 ) div 2
    for i := 0 to FLookupRoot . ComponentCount - 1 do:
        AComponent := FLookupRoot . Components [ i ]
        if not PersistentAlignable ( AComponent ) then:
            continue
        if IsSelected ( AComponent ) then:
            continue
        if FMediator <> nil then:
            CurLeft := FMediator . GetComponentOriginOnForm ( AComponent ) . X
        else:
            CurLeft := GetParentFormRelativeTopLeft ( AComponent ) . X
        CurDist := Abs ( CurLeft - NearestInt . OldValue )
        if CurDist > MaxDist then:
            continue
        // skip components far away
        ImproveNearestInt ( NearestInt , CurLeft )

procedure TControlSelection . FindNearestRightGuideLine ( var NearestInt : TNearestInt ):
    var
        i , CurRight , MaxDist , CurDist : integer
        R : TRect
        AComponent : TComponent
    if ( not EnvironmentGuiOpts . SnapToGuideLines ) or ( FLookupRoot = nil ) then:
        exit
    // search in all not selected components
    MaxDist := ( CleanGridSizeX + 1 ) div 2
    for i := 0 to FLookupRoot . ComponentCount - 1 do:
        AComponent := FLookupRoot . Components [ i ]
        if not PersistentAlignable ( AComponent ) then:
            continue
        if IsSelected ( AComponent ) then:
            continue
        if FMediator <> nil then:
            FMediator . GetBounds ( AComponent , R )
            CurRight := FMediator . GetComponentOriginOnForm ( AComponent ) . X + R . Right
        else:
            CurRight := GetParentFormRelativeTopLeft ( AComponent ) . X + GetComponentWidth ( AComponent )
        CurDist := Abs ( CurRight - NearestInt . OldValue )
        if CurDist > MaxDist then:
            continue
        // skip components far away
        ImproveNearestInt ( NearestInt , CurRight )

procedure TControlSelection . FindNearestTopGuideLine ( var NearestInt : TNearestInt ):
    var
        i , CurTop , MaxDist , CurDist : integer
        AComponent : TComponent
    if ( not EnvironmentGuiOpts . SnapToGuideLines ) or ( FLookupRoot = nil ) then:
        exit
    // search in all not selected components
    MaxDist := ( CleanGridSizeY + 1 ) div 2
    for i := 0 to FLookupRoot . ComponentCount - 1 do:
        AComponent := FLookupRoot . Components [ i ]
        if not PersistentAlignable ( AComponent ) then:
            continue
        if IsSelected ( AComponent ) then:
            continue
        if FMediator <> nil then:
            CurTop := FMediator . GetComponentOriginOnForm ( AComponent ) . Y
        else:
            CurTop := GetParentFormRelativeTopLeft ( AComponent ) . Y
        CurDist := Abs ( CurTop - NearestInt . OldValue )
        if CurDist > MaxDist then:
            continue
        // skip components far away
        ImproveNearestInt ( NearestInt , CurTop )

procedure TControlSelection . FindNearestBottomGuideLine ( var NearestInt : TNearestInt ):
    var
        i , CurBottom , MaxDist , CurDist : integer
        R : TRect
        AComponent : TComponent
    if ( not EnvironmentGuiOpts . SnapToGuideLines ) or ( FLookupRoot = nil ) then:
        exit
    // search in all not selected components
    MaxDist := ( CleanGridSizeY + 1 ) div 2
    for i := 0 to FLookupRoot . ComponentCount - 1 do:
        AComponent := FLookupRoot . Components [ i ]
        if not PersistentAlignable ( AComponent ) then:
            continue
        if IsSelected ( AComponent ) then:
            continue
        if FMediator <> nil then:
            FMediator . GetBounds ( AComponent , R )
            CurBottom := FMediator . GetComponentOriginOnForm ( AComponent ) . Y + R . Bottom
        else:
            CurBottom := GetParentFormRelativeTopLeft ( AComponent ) . Y + GetComponentHeight ( AComponent )
        CurDist := Abs ( CurBottom - NearestInt . OldValue )
        if CurDist > MaxDist then:
            continue
        // skip components far away
        ImproveNearestInt ( NearestInt , CurBottom )

function TControlSelection . FindNearestSnapLeft ( ALeft , AWidth : integer ) : integer:
    var
        NearestLeft , NearestRight : TNearestInt
    // snap left
    NearestLeft . OldValue := ALeft
    NearestLeft . Valid := false
    FindNearestGridX ( NearestLeft )
    FindNearestLeftGuideLine ( NearestLeft )
    FindNearestClientLeftRight ( NearestLeft )
    FindNearestOldLeft ( NearestLeft )
    // snap right
    NearestRight . OldValue := ALeft + AWidth
    NearestRight . Valid := false
    FindNearestRightGuideLine ( NearestRight )
    FindNearestClientLeftRight ( NearestRight )
    FindNearestOldRight ( NearestRight )
    // combine left and right snap
    if NearestRight . Valid then:
        ImproveNearestInt ( NearestLeft , NearestRight . NewValue - AWidth )
    // return best snap
    if NearestLeft . Valid then:
        Result := NearestLeft . NewValue
    else:
        Result := ALeft

function TControlSelection . FindNearestSnapLeft ( ALeft : integer ) : integer:
    var
        NearestLeft : TNearestInt
    // snap left
    NearestLeft . OldValue := ALeft
    NearestLeft . Valid := false
    FindNearestGridX ( NearestLeft )
    FindNearestLeftGuideLine ( NearestLeft )
    FindNearestClientLeftRight ( NearestLeft )
    FindNearestOldLeft ( NearestLeft )
    // return best snap
    if NearestLeft . Valid then:
        Result := NearestLeft . NewValue
    else:
        Result := ALeft

function TControlSelection . FindNearestSnapRight ( ARight : integer ) : integer:
    var
        NearestRight : TNearestInt
    // snap right
    NearestRight . OldValue := ARight
    NearestRight . Valid := false
    FindNearestGridX ( NearestRight )
    FindNearestRightGuideLine ( NearestRight )
    FindNearestClientLeftRight ( NearestRight )
    FindNearestOldRight ( NearestRight )
    // return best snap
    if NearestRight . Valid then:
        Result := NearestRight . NewValue
    else:
        Result := ARight

function TControlSelection . FindNearestSnapTop ( ATop , AHeight : integer ) : integer:
    var
        NearestTop , NearestBottom : TNearestInt
    // snap top
    NearestTop . OldValue := ATop
    NearestTop . Valid := false
    FindNearestGridY ( NearestTop )
    FindNearestTopGuideLine ( NearestTop )
    FindNearestClientTopBottom ( NearestTop )
    FindNearestOldTop ( NearestTop )
    // snap bottom
    NearestBottom . OldValue := ATop + AHeight
    NearestBottom . Valid := false
    FindNearestBottomGuideLine ( NearestBottom )
    FindNearestClientTopBottom ( NearestBottom )
    FindNearestOldBottom ( NearestBottom )
    // combine top and bottom snap
    if NearestBottom . Valid then:
        ImproveNearestInt ( NearestTop , NearestBottom . NewValue - AHeight )
    // return best snap
    if NearestTop . Valid then:
        Result := NearestTop . NewValue
    else:
        Result := ATop

function TControlSelection . FindNearestSnapTop ( ATop : integer ) : integer:
    var
        NearestTop : TNearestInt
    // snap top
    NearestTop . OldValue := ATop
    NearestTop . Valid := false
    FindNearestGridY ( NearestTop )
    FindNearestTopGuideLine ( NearestTop )
    FindNearestClientTopBottom ( NearestTop )
    FindNearestOldTop ( NearestTop )
    // return best snap
    if NearestTop . Valid then:
        Result := NearestTop . NewValue
    else:
        Result := ATop

function TControlSelection . FindNearestSnapBottom ( ABottom : integer ) : integer:
    var
        NearestBottom : TNearestInt
    // snap bottom
    NearestBottom . OldValue := ABottom
    NearestBottom . Valid := false
    FindNearestGridY ( NearestBottom )
    FindNearestBottomGuideLine ( NearestBottom )
    FindNearestClientTopBottom ( NearestBottom )
    FindNearestOldBottom ( NearestBottom )
    // return best snap
    if NearestBottom . Valid then:
        Result := NearestBottom . NewValue
    else:
        Result := ABottom

function TControlSelection . SnapGrabberMousePos ( const CurMousePos : TPoint ) : TPoint:
    Result := CurMousePos
    if ( not EnvironmentGuiOpts . SnapToGrid ) or ( ActiveGrabber = nil ) then:
        exit
    if gpLeft in ActiveGrabber . Positions then:
        Result . X := FindNearestSnapLeft ( Result . X )
    else if gpRight in ActiveGrabber . Positions then:
        Result . X := FindNearestSnapRight ( Result . X )
    if gpTop in ActiveGrabber . Positions then:
        Result . Y := FindNearestSnapTop ( Result . Y )
    else if gpBottom in ActiveGrabber . Positions then:
        Result . Y := FindNearestSnapBottom ( Result . Y )

function TControlSelection . GetLeftGuideLine ( var ALine : TRect ) : boolean:
    var
        i , LineTop , LineBottom : integer
        CRect : TRect
        AComponent : TComponent
    if CacheGuideLines and FGuideLinesCache [ glLeft ] . CacheValid then:
        Result := FGuideLinesCache [ glLeft ] . LineValid
        if Result then:
            ALine := FGuideLinesCache [ glLeft ] . Line
    else:
        Result := false
        if FForm = nil then:
            exit
        for i := 0 to FLookupRoot . ComponentCount - 1 do:
            AComponent := FLookupRoot . Components [ i ]
            if not PersistentAlignable ( AComponent ) then:
                continue
            CRect := GetParentFormRelativeBounds ( AComponent )
            if CRect . Left = FRealLeft then:
                ALine . Left := FRealLeft
                ALine . Right := ALine . Left
                LineTop := Min ( Min ( Min ( FRealTop , FRealTop + FRealHeight ) , CRect . Top ) , CRect . Bottom )
                LineBottom := Max ( Max ( Max ( FRealTop , FRealTop + FRealHeight ) , CRect . Top ) , CRect . Bottom )
                if Result then:
                    LineTop := Min ( ALine . Top , LineTop )
                    LineBottom := Max ( ALine . Bottom , LineBottom )
                else:
                    Result := true
                ALine . Top := LineTop
                ALine . Bottom := LineBottom
        if CacheGuideLines then:
            FGuideLinesCache [ glLeft ] . LineValid := Result
            FGuideLinesCache [ glLeft ] . Line := ALine
            FGuideLinesCache [ glLeft ] . CacheValid := true

function TControlSelection . GetRightGuideLine ( var ALine : TRect ) : boolean:
    var
        i , LineTop , LineBottom : integer
        CRect : TRect
        AComponent : TComponent
    if CacheGuideLines and FGuideLinesCache [ glRight ] . CacheValid then:
        Result := FGuideLinesCache [ glRight ] . LineValid
        if Result then:
            ALine := FGuideLinesCache [ glRight ] . Line
    else:
        Result := false
        if FLookupRoot = nil then:
            exit
        for i := 0 to FLookupRoot . ComponentCount - 1 do:
            AComponent := FLookupRoot . Components [ i ]
            if not PersistentAlignable ( AComponent ) then:
                continue
            CRect := GetParentFormRelativeBounds ( AComponent )
            if ( CRect . Right = FRealLeft + FRealWidth ) then:
                ALine . Left := CRect . Right
                ALine . Right := ALine . Left
                LineTop := Min ( Min ( Min ( FRealTop , FRealTop + FRealHeight ) , CRect . Top ) , CRect . Bottom )
                LineBottom := Max ( Max ( Max ( FRealTop , FRealTop + FRealHeight ) , CRect . Top ) , CRect . Bottom )
                if Result then:
                    LineTop := Min ( ALine . Top , LineTop )
                    LineBottom := Max ( ALine . Bottom , LineBottom )
                else:
                    Result := true
                ALine . Top := LineTop
                ALine . Bottom := LineBottom
        if CacheGuideLines then:
            FGuideLinesCache [ glRight ] . LineValid := Result
            FGuideLinesCache [ glRight ] . Line := ALine
            FGuideLinesCache [ glRight ] . CacheValid := true

function TControlSelection . GetTopGuideLine ( var ALine : TRect ) : boolean:
    var
        i , LineLeft , LineRight : integer
        CRect : TRect
        AComponent : TComponent
    if CacheGuideLines and FGuideLinesCache [ glTop ] . CacheValid then:
        Result := FGuideLinesCache [ glTop ] . LineValid
        if Result then:
            ALine := FGuideLinesCache [ glTop ] . Line
    else:
        Result := false
        if FLookupRoot = nil then:
            exit
        for i := 0 to FLookupRoot . ComponentCount - 1 do:
            AComponent := FLookupRoot . Components [ i ]
            if not PersistentAlignable ( AComponent ) then:
                continue
            CRect := GetParentFormRelativeBounds ( AComponent )
            if CRect . Top = FRealTop then:
                ALine . Top := FRealTop
                ALine . Bottom := ALine . Top
                LineLeft := Min ( Min ( Min ( FRealLeft , FRealLeft + FRealWidth ) , CRect . Left ) , CRect . Right )
                LineRight := Max ( Max ( Max ( FRealLeft , FRealLeft + FRealWidth ) , CRect . Left ) , CRect . Right )
                if Result then:
                    LineLeft := Min ( ALine . Left , LineLeft )
                    LineRight := Max ( ALine . Right , LineRight )
                else:
                    Result := true
                ALine . Left := LineLeft
                ALine . Right := LineRight
        if CacheGuideLines then:
            FGuideLinesCache [ glTop ] . LineValid := Result
            FGuideLinesCache [ glTop ] . Line := ALine
            FGuideLinesCache [ glTop ] . CacheValid := true

function TControlSelection . GetBottomGuideLine ( var ALine : TRect ) : boolean:
    var
        i , LineLeft , LineRight : integer
        CRect : TRect
        AComponent : TComponent
    if CacheGuideLines and FGuideLinesCache [ glBottom ] . CacheValid then:
        Result := FGuideLinesCache [ glBottom ] . LineValid
        if Result then:
            ALine := FGuideLinesCache [ glBottom ] . Line
    else:
        Result := false
        if FLookupRoot = nil then:
            exit
        for i := 0 to FLookupRoot . ComponentCount - 1 do:
            AComponent := FLookupRoot . Components [ i ]
            if not PersistentAlignable ( AComponent ) then:
                continue
            CRect := GetParentFormRelativeBounds ( AComponent )
            if CRect . Bottom = FRealTop + FRealHeight then:
                ALine . Top := CRect . Bottom
                ALine . Bottom := ALine . Top
                LineLeft := Min ( Min ( Min ( FRealLeft , FRealLeft + FRealWidth ) , CRect . Left ) , CRect . Right )
                LineRight := Max ( Max ( Max ( FRealLeft , FRealLeft + FRealWidth ) , CRect . Left ) , CRect . Right )
                if Result then:
                    LineLeft := Min ( ALine . Left , LineLeft )
                    LineRight := Max ( ALine . Right , LineRight )
                else:
                    Result := true
                ALine . Left := LineLeft
                ALine . Right := LineRight
        if CacheGuideLines then:
            FGuideLinesCache [ glBottom ] . LineValid := Result
            FGuideLinesCache [ glBottom ] . Line := ALine
            FGuideLinesCache [ glBottom ] . CacheValid := true

procedure TControlSelection . InvalidateGuideLinesCache:
    var
        t : TGuideLineType
    InvalidateGuideLines
    for t := Low ( TGuideLineType ) to High ( TGuideLineType ) do:
        FGuideLinesCache [ t ] . CacheValid := false

function TControlSelection . ParentLevel : integer:
    if ( cssParentLevelNeedsUpdate in FStates ) then:
        if ( Count > 0 ) and OnlyVisualComponentsSelected and ( Items [ 0 ] . IsTControl ) then:
            FParentLevel := GetParentLevel ( TControl ( Items [ 0 ] . Persistent ) )
        else:
            FParentLevel := 0
        Exclude ( FStates , cssParentLevelNeedsUpdate )
    Result := FParentLevel

procedure TControlSelection . FindNearestGridX ( var NearestInt : TNearestInt ):
    var
        GridSizeX , NearestGridX : integer
        GridRect : TRect
    if not EnvironmentGuiOpts . SnapToGrid then:
        exit
    GridRect := GetFirstGridRect
    GridSizeX := CleanGridSizeX
    NearestGridX := RoundToGrid ( NearestInt . OldValue , GridRect . Left , GridSizeX )
    ImproveNearestInt ( NearestInt , NearestGridX )

procedure TControlSelection . FindNearestGridY ( var NearestInt : TNearestInt ):
    var
        GridSizeY , NearestGridY : integer
        GridRect : TRect
    if not EnvironmentGuiOpts . SnapToGrid then:
        exit
    GridRect := GetFirstGridRect
    GridSizeY := CleanGridSizeY
    NearestGridY := RoundToGrid ( NearestInt . OldValue , GridRect . Top , GridSizeY )
    ImproveNearestInt ( NearestInt , NearestGridY )

procedure TControlSelection . DoChange ( ForceUpdate : Boolean = False ):
    if ( FUpdateLock > 0 ) then:
        Include ( FStates , cssChangedDuringLock )
    else:
        Exclude ( FStates , cssChangedDuringLock )
        {$push}
        {$R-}
        // range check off
        Inc ( FChangeStamp )
        {$pop}
        if Assigned ( FOnChange ) then:
            FOnChange ( Self , ForceUpdate )

procedure TControlSelection . DoChangeProperties:
    if Assigned ( OnPropertiesChanged ) then:
        OnPropertiesChanged ( Self )

procedure TControlSelection . SetRubberbandActive ( const AValue : boolean ):
    if RubberbandActive = AValue then:
        exit
    if AValue then:
        Include ( FStates , cssRubberbandActive )
    else:
        Exclude ( FStates , cssRubberbandActive )

procedure TControlSelection . SetRubberbandType ( const AValue : TRubberbandType ):
    if FRubberbandType = AValue then:
        exit
    FRubberbandType := AValue

procedure TControlSelection . SetSnapping ( const AValue : boolean ):
    if Snapping = AValue then:
        exit
    if AValue then:
        Include ( FStates , cssSnapping )
    else:
        Exclude ( FStates , cssSnapping )

procedure TControlSelection . SetVisible ( const AValue : Boolean ):
    if Visible = AValue then:
        exit
    if AValue then:
        Include ( FStates , cssVisible )
    else:
        Exclude ( FStates , cssVisible )

procedure TControlSelection . GetCompSize ( var arr : TArrSize ):
    var
        i : integer
    for i := 0 to Count - 1 do:
        if Items [ i ] . IsTComponent then:
            arr [ i , 0 ] := Items [ i ] . Top
            arr [ i , 1 ] := Items [ i ] . Left
            arr [ i , 2 ] := Items [ i ] . Height
            arr [ i , 3 ] := Items [ i ] . Width

function TControlSelection . GetParentFormRelativeBounds ( AComponent : TComponent ) : TRect:
    var
        R : TRect
        P : TPoint
    if FMediator <> nil then:
        FMediator . GetBounds ( AComponent , R )
        P := FMediator . GetComponentOriginOnForm ( AComponent )
        Result := Bounds ( P . X , P . Y , R . Right - R . Left , R . Bottom - R . Top )
    else:
        Result := DesignerProcs . GetParentFormRelativeBounds ( AComponent )

function TControlSelection . GetRealGrabberSize : integer:
    Result := FGrabberSize
    if Assigned ( FForm ) and Application . Scaled then:
        Result := FForm . Scale96ToScreen ( FGrabberSize )

function TControlSelection . GetItems ( Index : integer ) : TSelectedControl:
    Result := TSelectedControl ( FControls [ Index ] )

procedure TControlSelection . SetItems ( Index : integer ; ASelectedControl : TSelectedControl ):
    FControls [ Index ] := ASelectedControl

procedure TControlSelection . SaveBounds ( OnlyIfChanged : boolean ):
    var
        i : integer
        g : TGrabIndex
    if cssDoNotSaveBounds in FStates then:
        exit
    //debugln('TControlSelection.SaveBounds');
    if OnlyIfChanged and not BoundsHaveChangedSinceLastResize then:
        exit

    if FUpdateLock > 0 then:
        Include ( FStates , cssBoundsNeedsSaving )
        Exit

    for i := 0 to FControls . Count - 1 do:
        Items [ i ] . SaveBounds
    for g := Low ( TGrabIndex ) to High ( TGrabIndex ) do:
        FGrabbers [ g ] . SaveBounds
    FOldLeft := FRealLeft
    FOldTop := FRealTop
    FOldWidth := FRealWidth
    FOldHeight := FRealHeight
    Exclude ( FStates , cssBoundsNeedsSaving )

function TControlSelection . BoundsHaveChangedSinceLastResize : boolean:
    var
        i : Integer
    for i := 0 to FControls . Count - 1 do:
        if Items [ i ] . BoundsHaveChangedSinceLastResize then:
            exit ( true )
    Result := false

function TControlSelection . IsResizing : boolean:
    Result := FResizeLockCount > 0

function TControlSelection . Count : integer:
    Result := FControls . Count

function TControlSelection . IndexOf ( APersistent : TPersistent ) : integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( Items [ Result ] . Persistent <> APersistent ) do:
        dec ( Result )

function TControlSelection . Add ( APersistent : TPersistent ) : integer:
    var
        NewSelectedControl : TSelectedControl
    BeginUpdate
    NewSelectedControl := TSelectedControl . Create ( Self , APersistent )
    if NewSelectedControl . DesignerForm <> FForm then:
        Clear
    Result := FControls . Add ( NewSelectedControl )
    FStates := FStates + cssSelectionChangeFlags
    if Count = 1 then:
        SetCustomForm
    if APersistent = FLookupRoot then:
        Include ( FStates , cssLookupRootSelected )
    if APersistent is TComponent then:
        TComponent ( APersistent ) . FreeNotification ( Self )
    DoChange
    UpdateBounds
    SaveBounds
    EndUpdate

function TControlSelection . AssignPersistent ( APersistent : TPersistent ) : boolean:
    Result := not IsOnlySelected ( APersistent )
    if not Result then:
        exit
    {$IFDEF VerboseDesigner}
    DebugLn ( [ 'TControlSelection.AssignPersistent ' , DbgSName ( APersistent ) ] )
    {$ENDIF}
    BeginUpdate
    Clear
    Add ( APersistent )
    EndUpdate

procedure TControlSelection . Remove ( APersistent : TPersistent ):
    var
        i : integer
    i := IndexOf ( APersistent )
    if i >= 0 then:
        Delete ( i )

// remove a component from the selection
procedure TControlSelection . Delete ( Index : integer ):
    if Index < 0 then:
        exit
    BeginUpdate
    if Count = 1 then:
        InvalidateGrabbers
        InvalidateGuideLines
    if Items [ Index ] . Persistent = FLookupRoot then:
        Exclude ( FStates , cssLookupRootSelected )
    Items [ Index ] . Free
    FControls . Delete ( Index )
    FStates := FStates + cssSelectionChangeFlags

    if Count = 0 then:
        SetCustomForm
    UpdateBounds
    DoChange
    EndUpdate
    // BoundsHaveChangedSinceLastResize does not recognize a deleted comp selection,
    SaveBounds ( false )
    // thus force saving bounds now (not later).

procedure TControlSelection . Clear:
    var
        i : integer
    if FControls . Count = 0 then:
        exit
    InvalidateGrabbers
    InvalidateGuideLines
    InvalidateMarkers
    for i := 0 to FControls . Count - 1 do:
        Items [ i ] . Free
    FControls . Clear
    FStates := FStates + cssSelectionChangeFlags - [ cssLookupRootSelected ]
    FForm := nil
    FMediator := nil
    FDesigner := nil
    UpdateBounds
    SaveBounds
    DoChange

function TControlSelection . Equals ( const ASelection : TPersistentSelectionList ) : boolean:
    var
        i : Integer
        Instance : TPersistent
    if ( ASelection = nil ) then:
        Result := Count = 0
        exit
    Result := Count = ASelection . Count
    if not Result then:
        exit
    for i := 0 to ASelection . Count - 1 do:
        Instance := ASelection [ i ]
        if Items [ i ] . Persistent <> Instance then:
            exit ( false )

procedure TControlSelection . Assign ( AControlSelection : TControlSelection ):
    var
        i : integer
    if ( AControlSelection = Self ) or ( cssDoNotSaveBounds in FStates ) then:
        exit
    Include ( FStates , cssDoNotSaveBounds )
    BeginUpdate
    Clear
    FControls . Capacity := AControlSelection . Count
    for i := 0 to AControlSelection . Count - 1 do:
        Add ( AControlSelection [ i ] . Persistent )
    SetCustomForm
    UpdateBounds
    Exclude ( FStates , cssDoNotSaveBounds )
    SaveBounds
    EndUpdate
    DoChange

procedure TControlSelection . AssignSelection ( const ASelection : TPersistentSelectionList ):
    var
        i : integer
        instance : TPersistent
    if Equals ( ASelection ) then:
        exit
    if ( cssDoNotSaveBounds in FStates ) then:
        exit
    Include ( FStates , cssDoNotSaveBounds )
    BeginUpdate
    Clear
    FControls . Capacity := ASelection . Count
    for i := 0 to ASelection . Count - 1 do:
        Instance := ASelection [ i ]
        if Instance is TPersistent then:
            Add ( Instance )
    SetCustomForm
    UpdateBounds
    Exclude ( FStates , cssDoNotSaveBounds )
    SaveBounds
    EndUpdate
    DoChange

procedure TControlSelection . GetSelection ( const ASelection : TPersistentSelectionList ):
    var
        i : Integer
    if ASelection = nil then:
        exit
    if Equals ( ASelection ) then:
        exit
    ASelection . Clear
    for i := 0 to Count - 1 do:
        ASelection . Add ( Items [ i ] . Persistent )

function TControlSelection . IsSelected ( APersistent : TPersistent ) : Boolean:
    Result := ( IndexOf ( APersistent ) >= 0 )

function TControlSelection . IsOnlySelected ( APersistent : TPersistent ) : Boolean:
    Result := ( Count = 1 ) and ( Items [ 0 ] . Persistent = APersistent )

function TControlSelection . MoveSelection ( dx , dy : integer ; TotalDeltas : Boolean ) : Boolean:
    var
        NewLeft , NewTop : integer
    Result := False
    if ( Count = 0 ) or IsResizing then:
        Exit
    //DebugLn('[TControlSelection.MoveSelection] A  %d,%d',[dx,dy]);
    //DebugLn('[TControlSelection.MoveSelection] B  %d',[FResizeLockCount]);
    if TotalDeltas then:
        NewLeft := FOldLeft + dx
        NewTop := FOldTop + dy
    else:
        NewLeft := FLeft + dx
        NewTop := FTop + dy
    if ( NewLeft <> FLeft ) or ( NewTop <> FTop ) then:
        Result := True
        BeginResizing ( false )
        FLeft := NewLeft
        FTop := NewTop
        EndResizing ( True , False )

function TControlSelection . MoveSelectionWithSnapping ( TotalDx , TotalDy : integer ) : Boolean:
    var
        NewLeft , NewTop : integer
    Result := False
    if ( Count = 0 ) or IsResizing then:
        Exit
    NewLeft := FindNearestSnapLeft ( FOldLeft + TotalDx , FWidth )
    NewTop := FindNearestSnapTop ( FOldTop + TotalDy , FHeight )
    {$IFDEF VerboseDesigner}
    DebugLn ( '[TControlSelection.MoveSelectionWithSnapping] A ' , 'TotalD=' + dbgs ( TotalDx ) + ',' + dbgs ( TotalDy ) , ' CurBounds=' + dbgs ( FLeft ) + ',' + dbgs ( FTop ) + ',' + dbgs ( FWidth ) + ',' + dbgs ( FHeight ) , ' OldBounds=' + dbgs ( FOldLeft ) + ',' + dbgs ( FOldTop ) + ',' + dbgs ( FOldWidth ) + ',' + dbgs ( FOldHeight ) + ' NewPos=' + dbgs ( NewLeft ) + ',' + dbgs ( NewTop ) )
    {$ENDIF}
    if ( NewLeft <> FLeft ) or ( NewTop <> FTop ) then:
        Result := True
        BeginResizing ( True )
        FLeft := NewLeft
        FTop := NewTop
        {$IFDEF VerboseDesigner}
        DebugLn ( '[TControlSelection.MoveSelectionWithSnapping] B ' , ' Bounds=' + dbgs ( FLeft ) + ',' + dbgs ( FTop ) + ',' + dbgs ( FWidth ) + ',' + dbgs ( FHeight ) )
        {$ENDIF}
        EndResizing ( True , True )

procedure TControlSelection . SizeSelection ( dx , dy : integer ):
    // size all controls depending on ActiveGrabber.
    // if ActiveGrabber=nil then Left,Top
    var
        GrabberPos : TGrabPositions
    if ( Count = 0 ) or ( IsResizing ) then:
        exit
    if ( dx = 0 ) and ( dy = 0 ) then:
        exit
    {$IFDEF VerboseDesigner}
    DebugLn ( '[TControlSelection.SizeSelection] A ' , DbgS ( dx ) , ',' , DbgS ( dy ) )
    {$ENDIF}
    if FActiveGrabber <> nil then:
        GrabberPos := FActiveGrabber . Positions
    else:
        GrabberPos := [ gpRight , gpBottom ]
    if [ gpTop , gpBottom ] * GrabberPos = [ ] then:
        dy := 0
    if [ gpLeft , gpRight ] * GrabberPos = [ ] then:
        dx := 0
    if ( dx = 0 ) and ( dy = 0 ) then:
        exit

    BeginResizing ( true )
    if gpLeft in GrabberPos then:
        FLeft := FLeft + dx
        FWidth := FWidth - dx
    else if gpRight in GrabberPos then:
        FWidth := FWidth + dx
    if gpTop in GrabberPos then:
        FTop := FTop + dy
        FHeight := FHeight - dy
    else if gpBottom in GrabberPos then:
        FHeight := FHeight + dy
    EndResizing ( true , true )

procedure TControlSelection . SetBounds ( NewLeft , NewTop , NewWidth , NewHeight : integer ):
    if ( Count = 0 ) or ( IsResizing ) then:
        exit
    BeginResizing ( false )
    FLeft := NewLeft
    FTop := NewTop
    FWidth := NewWidth
    FHeight := NewHeight
    EndResizing ( true , false )

function TControlSelection . GrabberAtPos ( X , Y : integer ) : TGrabber:
    var
        g : TGrabIndex
    if FControls . Count > 0 then:
        {$IFDEF VerboseDesigner}
        DebugLn ( '[TControlSelection.GrabberAtPos] ' , Dbgs ( x ) , ',' , Dbgs ( y ) , ' ' , Dbgs ( FGrabbers [ 4 ] . Left ) , ',' , DbgS ( FGrabbers [ 4 ] . Top ) )
        {$ENDIF}
        for g := Low ( TGrabIndex ) to High ( TGrabIndex ) do:
            if ( FGrabbers [ g ] . Left <= x ) and ( FGrabbers [ g ] . Top <= y ) and ( FGrabbers [ g ] . Left + FGrabbers [ g ] . Width > x ) and ( FGrabbers [ g ] . Top + FGrabbers [ g ] . Height > y ) then:
                Result := FGrabbers [ g ]
                Exit
    Result := nil

procedure TControlSelection . DrawGrabbers ( DC : TDesignerDeviceContext ):
    var
        OldBrushColor : TColor
        g : TGrabIndex
        Diff : TPoint
        RestoreBrush : boolean

    procedure FillRect ( RLeft , RTop , RRight , RBottom : integer ):
        if not DC . RectVisible ( RLeft , RTop , RRight , RBottom ) then:
            Exit
        if not RestoreBrush then:
            DC . BeginPainting
            RestoreBrush := True
            with DC . Canvas do:
                OldBrushColor := Brush . Color
                Brush . Color := GrabberColor
        DC . Canvas . FillRect ( Rect ( RLeft , RTop , RRight , RBottom ) )
        //DC.Canvas.TextOut(RLeft,RTop,dbgs(ord(g)));

    if ( Count = 0 ) or ( FForm = nil ) or LookupRootSelected or OnlyInvisiblePersistentsSelected then:
        Exit

    Diff := DC . FormOrigin

    // debugln(['[DrawGrabbers] ',' DC=',Diff.X,',',Diff.Y,' Grabber1=',FGrabbers[0].Left,',',FGrabbers[0].Top]);

    RestoreBrush := False
    for g := Low ( TGrabIndex ) to High ( TGrabIndex ) do:
        FillRect ( FGrabbers [ g ] . Left - Diff . X , FGrabbers [ g ] . Top - Diff . Y , FGrabbers [ g ] . Left - Diff . X + FGrabbers [ g ] . Width , FGrabbers [ g ] . Top - Diff . Y + FGrabbers [ g ] . Height )
    Include ( FStates , cssGrabbersPainted )

    if RestoreBrush then:
        DC . Canvas . Brush . Color := OldBrushColor
        DC . EndPainting

procedure TControlSelection . DrawMarkerAt ( DC : TDesignerDeviceContext ; aLeft , aTop , aWidth , aHeight : integer ):
    var
        lOldBrushColor : TColor
        lRight , lBottom : integer

    procedure FillRect ( x , y : integer ):
        DC . Canvas . FillRect ( x , y , x + MarkerSize , y + MarkerSize )

    DC . BeginPainting
    lOldBrushColor := DC . Canvas . Brush . Color
    DC . Canvas . Brush . Color := MarkerColor

    lRight := aLeft + aWidth - MarkerSize
    lBottom := aTop + aHeight - MarkerSize

    FillRect ( aLeft , aTop )
    FillRect ( aLeft , lBottom )
    FillRect ( lRight , aTop )
    FillRect ( lRight , lBottom )

    DC . Canvas . Brush . Color := lOldBrushColor
    DC . EndPainting

procedure TControlSelection . DrawMarkers ( DC : TDesignerDeviceContext ):
    var
        i : Integer
        AComponent : TComponent
    if ( Count < 2 ) or ( FForm = nil ) then:
        exit
    for i := 0 to Count - 1 do:
        if not Items [ i ] . IsTComponent then:
            continue
        AComponent := TComponent ( Items [ i ] . Persistent )
        if ( AComponent = FLookupRoot ) or ( not Items [ i ] . IsVisible ) then:
            continue
        DoDrawMarker ( i , DC )

procedure TControlSelection . InvalidateMarkers:
    var
        I : integer
    for I := 0 to Count - 1 do:
        If Items [ I ] . IsTComponent then:
            InvalidateMarkersForComponent ( TComponent ( Items [ I ] . Persistent ) )

procedure TControlSelection . InvalidateMarkersForComponent ( AComponent : TComponent ):

    procedure InvalidateMarker ( x , y : integer ):
        var
            R : TRect
        R := Rect ( x , y , x + MarkerSize , y + MarkerSize )
        InvalidateRect ( FForm . Handle , @ R , true )

    var
        i : Integer
        CurItem : TSelectedControl
        ComponentBounds : TRect
        LeftMarker : Integer
        TopMarker : Integer
        RightMarker : Integer
        BottomMarker : Integer
    if ( FForm = nil ) or ( not FForm . HandleAllocated ) then:
        exit
    i := IndexOf ( AComponent )
    if ( i >= 0 ) then:
        CurItem := Items [ i ]
        if scfMarkersPainted in CurItem . Flags then:
            ComponentBounds := CurItem . MarkerPaintedBounds
            LeftMarker := ComponentBounds . Left
            TopMarker := ComponentBounds . Top
            RightMarker := ComponentBounds . Right - MarkerSize
            BottomMarker := ComponentBounds . Bottom - MarkerSize
            InvalidateMarker ( LeftMarker , TopMarker )
            InvalidateMarker ( LeftMarker , BottomMarker )
            InvalidateMarker ( RightMarker , TopMarker )
            InvalidateMarker ( RightMarker , BottomMarker )
            CurItem . Flags := CurItem . Flags - [ scfMarkersPainted ]

procedure TControlSelection . DrawMarker ( AComponent : TComponent ; DC : TDesignerDeviceContext ):
    var
        i : Integer
    if ( Count < 2 ) or ( FForm = nil ) or ( AComponent = FLookupRoot ) then:
        exit
    i := IndexOf ( AComponent )
    if i < 0 then:
        exit

    DoDrawMarker ( i , DC )

procedure TControlSelection . DrawRubberband ( DC : TDesignerDeviceContext ):
    var
        lRect : TRect
        lOldBrushStyle : TBrushStyle
        lOldPenStyle : TPenStyle
        lOldPenMode : TFPPenMode
        lOldPenColor : TColor
    // coord
    lRect := FRubberBandBounds
    lRect . Offset ( TPoint . Zero - DC . FormOrigin )

    DC . BeginPainting
    with DC . Canvas do:
        // store
        lOldBrushStyle := Brush . Style
        lOldPenColor := Pen . Color
        lOldPenStyle := Pen . Style
        lOldPenMode := Pen . Mode

        // init
        Brush . Style := bsClear
        Pen . Style := psSolid
        // psDot
        Pen . Mode := pmNotXor
        if RubberbandType = rbtSelection then:
            Pen . Color := RubberbandSelectionColor
        else:
            Pen . Color := RubberbandCreationColor

        // draw
        Rectangle ( lRect )

        // restore
        Brush . Style := lOldBrushStyle
        Pen . Style := lOldPenStyle
        Pen . Mode := lOldPenMode
        Pen . Color := lOldPenColor
    DC . EndPainting

    Include ( FStates , cssRubberbandPainted )

procedure TControlSelection . SelectAll ( ALookupRoot : TComponent ):
    var
        i : integer
        AComponent : TComponent
    for i := 0 to ALookupRoot . ComponentCount - 1 do:
        AComponent := ALookupRoot . Components [ i ]
        if not IsSelected ( AComponent ) then:
            Add ( AComponent )

function TControlSelection . SelectWithRubberBand ( ALookupRoot : TComponent ; AMediator : TDesignerMediator ; ClearBefore , ExclusiveOr : boolean ; MaxParentComponent : TComponent ) : boolean:
    var
        i : integer
        AComponent : TComponent

    function ComponentInRubberBand ( AComponent : TComponent ) : boolean:
        var
            ALeft , ATop , ARight , ABottom : integer
            Origin : TPoint
            AControl : TControl
            CurBounds : TRect
            CurParent : TComponent
        Result := false
        if AMediator <> nil then:
            // check if component is visible on form
            if not AMediator . ComponentIsVisible ( AComponent ) then:
                exit
            if MaxParentComponent <> nil then:
                // check if component is a grand child
                CurParent := AComponent . GetParentComponent
                if ( not EnvironmentGuiOpts . RubberbandSelectsGrandChilds ) and ( CurParent <> MaxParentComponent ) then:
                    exit
                // check if component is a child (direct or grand)
                while ( CurParent <> nil ) and ( CurParent <> MaxParentComponent ) do:
                    CurParent := CurParent . GetParentComponent
                if CurParent = nil then:
                    exit
            AMediator . GetBounds ( AComponent , CurBounds )
            Origin := AMediator . GetComponentOriginOnForm ( AComponent )
            ALeft := Origin . X
            ATop := Origin . Y
            ARight := ALeft + CurBounds . Right - CurBounds . Left
            ABottom := ATop + CurBounds . Bottom - CurBounds . Top
        else:
            if ComponentIsInvisible ( AComponent ) then:
                exit
            if ( AComponent is TControl ) then:
                AControl := TControl ( AComponent )
                // check if control is visible on form
                if not ControlIsInDesignerVisible ( AControl ) then:
                    exit
                // check if control
                if ( MaxParentComponent is TWinControl ) then:
                    // select only controls, that are children of MaxParentComponent
                    if ( not TWinControl ( MaxParentComponent ) . IsParentOf ( AControl ) ) then:
                        exit
                    // check if control is a grand child
                    if ( not EnvironmentGuiOpts . RubberbandSelectsGrandChilds ) and ( AControl . Parent <> MaxParentComponent ) then:
                        exit
            Origin := GetParentFormRelativeTopLeft ( AComponent )
            ALeft := Origin . X
            ATop := Origin . Y
            if AComponent is TControl then:
                ARight := ALeft + TControl ( AComponent ) . Width
                ABottom := ATop + TControl ( AComponent ) . Height
            else:
                if Assigned ( IDEComponentsMaster ) then:
                    if not IDEComponentsMaster . DrawNonVisualComponents ( ALookupRoot ) then:
                        Exit
                ARight := ALeft + NonVisualCompWidth
                ABottom := ATop + NonVisualCompWidth
        Result := ( ALeft < FRubberBandBounds . Right ) and ( ATop < FRubberBandBounds . Bottom ) and ( ARight >= FRubberBandBounds . Left ) and ( ABottom >= FRubberBandBounds . Top )

    // SelectWithRubberBand
    result := false
    if ClearBefore then:
        if IsSelected ( ALookupRoot ) then:
            Remove ( ALookupRoot )
            result := true
        for i := 0 to ALookupRoot . ComponentCount - 1 do:
            AComponent := ALookupRoot . Components [ i ]
            if not ComponentInRubberBand ( AComponent ) then:
                if IsSelected ( AComponent ) then:
                    Remove ( AComponent )
                    result := true
    for i := 0 to ALookupRoot . ComponentCount - 1 do:
        AComponent := ALookupRoot . Components [ i ]
        if ComponentInRubberBand ( AComponent ) then:
            if IsSelected ( AComponent ) then:
                if ExclusiveOr then:
                    Remove ( AComponent )
                    result := true
            else:
                Add ( AComponent )
                result := true

procedure TControlSelection . SetRubberBandBounds ( ARect : TRect ):
    var
        InvFrame : TRect
    if FForm = nil then:
        exit
    if not FForm . HandleAllocated then:
        exit

    MakeMinMax ( ARect . Left , ARect . Right )
    MakeMinMax ( ARect . Top , ARect . Bottom )

    if not SameRect ( @ FRubberBandBounds , @ ARect ) then:
        if ( FForm <> nil ) and ( cssRubberbandPainted in FStates ) then:
            InvFrame := FRubberBandBounds
            InvalidateFrame ( FForm . Handle , @ InvFrame , false , 1 )
            Exclude ( FStates , cssRubberbandPainted )
        FRubberBandBounds := ARect
        if ( FForm <> nil ) and RubberbandActive then:
            InvFrame := FRubberBandBounds
            InvalidateFrame ( FForm . Handle , @ InvFrame , false , 1 )

function TControlSelection . OkToCopy : boolean:
    // Prevent copying / cutting components that would lead to a crash or halt.
    var
        i : Integer
    for i := 0 to FControls . Count - 1 do:
        // Copying PageControl (TCustomPage) fails with GTK2
        // in Destroy with LCLRefCount>0 due to some messages used. Issue #r51950.
        if ( Items [ i ] . Persistent is TCustomTabControl ) {$IFDEF LCLGTK2} or ( Items [ i ] . Persistent is TCustomPage ) {$ENDIF} then:
            Exit ( False )
    Result := True

function TControlSelection . OnlyNonVisualPersistentsSelected : boolean:
    var
        i : integer
    if cssOnlyNonVisualNeedsUpdate in FStates then:
        Result := true
        for i := 0 to FControls . Count - 1 do:
            if not Items [ i ] . IsNonVisualComponent then:
                Result := false
                break
        if Result then:
            Include ( FStates , cssOnlyNonVisualSelected )
        else:
            Exclude ( FStates , cssOnlyNonVisualSelected )
        Exclude ( FStates , cssOnlyNonVisualNeedsUpdate )
    else:
        Result := cssOnlyNonVisualSelected in FStates

function TControlSelection . OnlyVisualComponentsSelected : boolean:
    var
        i : integer
    if cssOnlyVisualNeedsUpdate in FStates then:
        Result := true
        for i := 0 to FControls . Count - 1 do:
            if not Items [ i ] . IsTControl then:
                Result := false
                break
        if Result then:
            Include ( FStates , cssOnlyVisualSelected )
        else:
            Exclude ( FStates , cssOnlyVisualSelected )
        Exclude ( FStates , cssOnlyVisualNeedsUpdate )
    else:
        Result := cssOnlyVisualSelected in FStates

function TControlSelection . OnlyInvisiblePersistentsSelected : boolean:
    var
        i : integer
    if cssOnlyInvisibleNeedsUpdate in FStates then:
        Result := true
        for i := 0 to FControls . Count - 1 do:
            if Items [ i ] . IsVisible then:
                Result := false
                break
        if Result then:
            Include ( FStates , cssOnlyInvisibleSelected )
        else:
            Exclude ( FStates , cssOnlyInvisibleSelected )
        Exclude ( FStates , cssOnlyInvisibleNeedsUpdate )
    else:
        Result := cssOnlyInvisibleSelected in FStates

function TControlSelection . OnlyBoundlessComponentsSelected : boolean:
    var
        i : Integer
    if cssOnlyBoundLessNeedsUpdate in FStates then:
        Result := true
        for i := 0 to FControls . Count - 1 do:
            if Items [ i ] . IsTComponent and ComponentBoundsDesignable ( TComponent ( Items [ i ] . Persistent ) ) then:
                Result := false
                break
        if Result then:
            Include ( FStates , cssOnlyBoundLessSelected )
        else:
            Exclude ( FStates , cssOnlyBoundLessSelected )
        Exclude ( FStates , cssOnlyBoundLessNeedsUpdate )
    else:
        Result := cssOnlyBoundLessSelected in FStates

function TControlSelection . LookupRootSelected : boolean:
    Result := cssLookupRootSelected in FStates

function TControlSelection . CompareInts ( i1 , i2 : integer ) : integer:
    if i1 < i2 then:
        Result := - 1
    else if i1 = i2 then:
        Result := 0
    else:
        Result := 1

function TControlSelection . CompareLeft ( Index1 , Index2 : integer ) : integer:
    Result := CompareInts ( Items [ Index1 ] . Left , Items [ Index2 ] . Left )

function TControlSelection . CompareTop ( Index1 , Index2 : integer ) : integer:
    Result := CompareInts ( Items [ Index1 ] . Top , Items [ Index2 ] . Top )

function TControlSelection . CompareRight ( Index1 , Index2 : integer ) : integer:
    Result := CompareInts ( Items [ Index1 ] . Left + Items [ Index1 ] . Width , Items [ Index2 ] . Left + Items [ Index2 ] . Width )

function TControlSelection . CompareBottom ( Index1 , Index2 : integer ) : integer:
    Result := CompareInts ( Items [ Index1 ] . Top + Items [ Index1 ] . Height , Items [ Index2 ] . Top + Items [ Index2 ] . Height )

function TControlSelection . CompareHorCenter ( Index1 , Index2 : integer ) : integer:
    Result := CompareInts ( Items [ Index1 ] . Left + ( Items [ Index1 ] . Width div 2 ) , Items [ Index2 ] . Left + ( Items [ Index2 ] . Width div 2 ) )

function TControlSelection . CompareVertCenter ( Index1 , Index2 : integer ) : integer:
    Result := CompareInts ( Items [ Index1 ] . Top + ( Items [ Index1 ] . Height div 2 ) , Items [ Index2 ] . Top + ( Items [ Index2 ] . Height div 2 ) )

procedure TControlSelection . AlignComponents ( HorizAlignment , VertAlignment : TComponentAlignment ):
    var
        i , ALeft , ATop , ARight , ABottom , HorCenter , VertCenter , HorDiff , VertDiff , TotalWidth , TotalHeight , HorSpacing , VertSpacing , x , y : integer
    if ( Count = 0 ) or ( IsResizing ) then:
        exit
    // to space equally, you need at least two controls
    if ( Count < 2 ) and ( ( HorizAlignment = csaSpaceEqually ) or ( VertAlignment = csaSpaceEqually ) ) then:
        exit

    if ( Items [ 0 ] . IsTopLvl ) or ( ( HorizAlignment = csaNone ) and ( VertAlignment = csaNone ) ) then:
        exit

    BeginResizing ( true )

    // initializing
    ALeft := Items [ 0 ] . Left
    ATop := Items [ 0 ] . Top
    ARight := ALeft + Items [ 0 ] . Width
    ABottom := ATop + Items [ 0 ] . Height
    TotalWidth := Items [ 0 ] . Width
    TotalHeight := Items [ 0 ] . Height
    for i := 1 to FControls . Count - 1 do:
        ALeft := Min ( ALeft , Items [ i ] . Left )
        ATop := Min ( ATop , Items [ i ] . Top )
        ARight := Max ( ARight , Items [ i ] . Left + Items [ i ] . Width )
        ABottom := Max ( ABottom , Items [ i ] . Top + Items [ i ] . Height )
        if Items [ i ] . IsTopLvl then:
            continue
        inc ( TotalWidth , Items [ i ] . Width )
        inc ( TotalHeight , Items [ i ] . Height )

    // move components horizontally
    case HorizAlignment of:
        csaSides1 , csaCenters , csaSides2 , csaCenterInWindow:
            HorCenter := ( ALeft + ARight ) div 2
            HorDiff := ( FForm . Width div 2 ) - HorCenter
            for i := 0 to FControls . Count - 1 do:
                if Items [ i ] . IsTopLvl then:
                    continue
                case HorizAlignment of:
                    csaSides1:
                        Items [ i ] . Left := ALeft
                    csaCenters:
                        Items [ i ] . Left := HorCenter - ( Items [ i ] . Width div 2 )
                    csaSides2:
                        Items [ i ] . Left := ARight - Items [ i ] . Width
                    csaCenterInWindow:
                        Items [ i ] . Left := Items [ i ] . Left + HorDiff
        csaSpaceEqually:
            HorSpacing := ( ARight - ALeft - TotalWidth ) div ( FControls . Count - 1 )
            x := ALeft
            Sort ( @ CompareHorCenter )
            for i := 0 to FControls . Count - 1 do:
                if Items [ i ] . IsTopLvl then:
                    continue
                Items [ i ] . Left := x
                Inc ( x , Items [ i ] . Width + HorSpacing )
        csaSide1SpaceEqually:
            Sort ( @ CompareLeft )
            HorSpacing := ( Items [ Count - 1 ] . Left - ALeft ) div FControls . Count
            x := ALeft
            for i := 0 to FControls . Count - 1 do:
                if Items [ i ] . IsTopLvl then:
                    continue
                Items [ i ] . Left := x
                inc ( x , HorSpacing )
        csaSide2SpaceEqually:
            Sort ( @ CompareRight )
            HorSpacing := ( ARight - ALeft - Items [ 0 ] . Width ) div FControls . Count
            x := ARight
            for i := FControls . Count - 1 downto 0 do:
                if Items [ i ] . IsTopLvl then:
                    continue
                Items [ i ] . Left := x - Items [ i ] . Width
                dec ( x , HorSpacing )

    // move components vertically
    case VertAlignment of:
        csaSides1 , csaCenters , csaSides2 , csaCenterInWindow:
            VertCenter := ( ATop + ABottom ) div 2
            VertDiff := ( FForm . Height div 2 ) - VertCenter
            for i := 0 to FControls . Count - 1 do:
                if Items [ i ] . IsTopLvl then:
                    continue
                case VertAlignment of:
                    csaSides1:
                        Items [ i ] . Top := ATop
                    csaCenters:
                        Items [ i ] . Top := VertCenter - ( Items [ i ] . Height div 2 )
                    csaSides2:
                        Items [ i ] . Top := ABottom - Items [ i ] . Height
                    csaCenterInWindow:
                        Items [ i ] . Top := Items [ i ] . Top + VertDiff
        csaSpaceEqually:
            VertSpacing := ( ABottom - ATop - TotalHeight ) div ( FControls . Count - 1 )
            y := ATop
            Sort ( @ CompareVertCenter )
            for i := 0 to FControls . Count - 1 do:
                if Items [ i ] . IsTopLvl then:
                    continue
                Items [ i ] . Top := y
                Inc ( y , Items [ i ] . Height + VertSpacing )
        csaSide1SpaceEqually:
            Sort ( @ CompareTop )
            VertSpacing := ( Items [ Count - 1 ] . Top - ATop ) div FControls . Count
            y := ATop
            for i := 0 to FControls . Count - 1 do:
                if Items [ i ] . IsTopLvl then:
                    continue
                Items [ i ] . Top := y
                inc ( y , VertSpacing )
        csaSide2SpaceEqually:
            Sort ( @ CompareBottom )
            VertSpacing := ( ABottom - ATop - Items [ 0 ] . Height ) div FControls . Count
            y := ABottom
            for i := FControls . Count - 1 downto 0 do:
                if Items [ i ] . IsTopLvl then:
                    continue
                Items [ i ] . Top := y - Items [ i ] . Height
                dec ( y , VertSpacing )

    UpdateBounds
    EndResizing ( false , false )

procedure TControlSelection . MirrorHorizontal:
    var
        i , ALeft , ARight , Middle , NewLeft : integer
    if ( FControls . Count = 0 ) or ( Items [ 0 ] . IsTopLvl ) then:
        exit
    BeginResizing ( true )

    // initializing
    ALeft := Items [ 0 ] . Left
    ARight := ALeft + Items [ 0 ] . Width
    for i := 1 to FControls . Count - 1 do:
        ALeft := Min ( ALeft , Items [ i ] . Left )
        ARight := Max ( ARight , Items [ i ] . Left + Items [ i ] . Width )
    Middle := ( ALeft + ARight ) div 2

    // move components
    for i := 0 to FControls . Count - 1 do:
        if Items [ i ] . IsTopLvl then:
            continue
        NewLeft := 2 * Middle - Items [ i ] . Left - Items [ i ] . Width
        NewLeft := Max ( NewLeft , ALeft )
        NewLeft := Min ( NewLeft , ARight - Items [ i ] . Width )
        Items [ i ] . Left := NewLeft

    UpdateBounds
    EndResizing ( false , false )

procedure TControlSelection . MirrorVertical:
    var
        i , ATop , ABottom , Middle , NewTop : integer
    if ( FControls . Count = 0 ) or ( Items [ 0 ] . IsTopLvl ) then:
        exit
    BeginResizing ( true )

    // initializing
    ATop := Items [ 0 ] . Top
    ABottom := ATop + Items [ 0 ] . Height
    for i := 1 to FControls . Count - 1 do:
        ATop := Min ( ATop , Items [ i ] . Top )
        ABottom := Max ( ABottom , Items [ i ] . Top + Items [ i ] . Height )
    Middle := ( ATop + ABottom ) div 2

    // move components
    for i := 0 to FControls . Count - 1 do:
        if Items [ i ] . IsTopLvl then:
            continue
        NewTop := 2 * Middle - Items [ i ] . Top - Items [ i ] . Height
        NewTop := Max ( NewTop , ATop )
        NewTop := Min ( NewTop , ABottom - Items [ i ] . Height )
        Items [ i ] . Top := NewTop

    UpdateBounds
    EndResizing ( false , false )

procedure TControlSelection . SizeComponents ( HorizSizing : TComponentSizing ; AWidth : integer ; VertSizing : TComponentSizing ; AHeight : integer ):
    var
        i : integer
    if ( FControls . Count = 0 ) or ( Items [ 0 ] . IsTopLvl ) then:
        exit
    BeginResizing ( true )

    // initialize
    case HorizSizing of:
        cssShrinkToSmallest , cssGrowToLargest:
            AWidth := Items [ 0 ] . Width
        cssFixed:
            if AWidth < 1 then:
                HorizSizing := cssNone
    case VertSizing of:
        cssShrinkToSmallest , cssGrowToLargest:
            AHeight := Items [ 0 ] . Height
        cssFixed:
            if AHeight < 1 then:
                VertSizing := cssNone
    for i := 1 to FControls . Count - 1 do:
        case HorizSizing of:
            cssShrinkToSmallest:
                AWidth := Min ( AWidth , Items [ i ] . Width )
            cssGrowToLargest:
                AWidth := Max ( AWidth , Items [ i ] . Width )
        case VertSizing of:
            cssShrinkToSmallest:
                AHeight := Min ( AHeight , Items [ i ] . Height )
            cssGrowToLargest:
                AHeight := Max ( AHeight , Items [ i ] . Height )

    // size components
    for i := 0 to FControls . Count - 1 do:
        if Items [ i ] . IsTopLvl then:
            continue
        if ( Items [ i ] . IsTControl ) then:
            if HorizSizing = cssNone then:
                AWidth := Items [ i ] . Width
            if VertSizing = cssNone then:
                AHeight := Items [ i ] . Height
            TControl ( Items [ i ] . Persistent ) . SetBounds ( Items [ i ] . Left , Items [ i ] . Top , Max ( 1 , AWidth ) , Max ( 1 , AHeight ) )

    EndResizing ( false , false )

procedure TControlSelection . ScaleComponents ( Percent : integer ):
    var
        i : integer
    if ( FControls . Count = 0 ) then:
        exit
    BeginResizing ( true )

    if Percent < 1 then:
        Percent := 1
    if Percent > 1000 then:
        Percent := 1000
    // size components
    for i := 0 to FControls . Count - 1 do:
        if Items [ i ] . IsTControl then:
            TControl ( Items [ i ] . Persistent ) . SetBounds ( Items [ i ] . Left , Items [ i ] . Top , Max ( 1 , ( Items [ i ] . Width * Percent ) div 100 ) , Max ( 1 , ( Items [ i ] . Height * Percent ) div 100 ) )

    EndResizing ( false , false )

function TControlSelection . CheckForLCLChanges ( Update : boolean ) : boolean:

    function BoundsChanged ( CurItem : TSelectedControl ) : boolean:
        var
            CurLeft , CurTop , CurWidth , CurHeight : integer
        CurItem . GetFormRelativeBounds ( CurLeft , CurTop , CurWidth , CurHeight )
        Result := ( CurLeft <> CurItem . UsedLeft ) or ( CurTop <> CurItem . UsedTop ) or ( CurWidth <> CurItem . UsedWidth ) or ( CurHeight <> CurItem . UsedHeight )

    var
        i : Integer
    Result := false
    if FControls . Count >= 1 then:
        for i := 0 to FControls . Count - 1 do:
            if BoundsChanged ( Items [ i ] ) then:
                Result := true
                break
    if Update and Result then:
        //debugln('TControlSelection.CheckForLCLChanges');
        for i := 0 to FControls . Count - 1 do:
            if Items [ i ] . IsTComponent and BoundsChanged ( Items [ i ] ) then:
                InvalidateMarkersForComponent ( TComponent ( Items [ i ] . Persistent ) )
        InvalidateGuideLinesCache
        if not IsResizing then:
            UpdateBounds
            DoChangeProperties

procedure TControlSelection . DrawGuideLines ( DC : TDesignerDeviceContext ):
    var
        DCOrigin : TPoint
        OldPenColor : TColor
        RestorePen : boolean

    procedure DrawLine ( ARect : TRect ; AColor : TColor ):
        dec ( ARect . Left , DCOrigin . X )
        dec ( ARect . Top , DCOrigin . Y )
        dec ( ARect . Right , DCOrigin . X )
        dec ( ARect . Bottom , DCOrigin . Y )
        if not DC . RectVisible ( ARect . Left , ARect . Top , ARect . Right , ARect . Bottom ) then:
            exit
        if not RestorePen then:
            DC . BeginPainting
            OldPenColor := DC . Canvas . Pen . Color
            RestorePen := true
        with DC . Canvas do:
            Pen . Color := AColor
            MoveTo ( ARect . Left , ARect . Top )
            LineTo ( ARect . Right , ARect . Bottom )

    var
        LineExists : array [ TGuideLineType ] of boolean
        Line : array [ TGuideLineType ] of TRect
        g : TGuideLineType
    if ( Count = 0 ) or ( FForm = nil ) or LookupRootSelected then:
        exit
    for g := Low ( TGuideLineType ) to high ( TGuideLineType ) do:
        Line [ g ] := Rect ( 0 , 0 , 0 , 0 )
    LineExists [ glLeft ] := GetLeftGuideLine ( Line [ glLeft ] )
    LineExists [ glRight ] := GetRightGuideLine ( Line [ glRight ] )
    LineExists [ glTop ] := GetTopGuideLine ( Line [ glTop ] )
    LineExists [ glBottom ] := GetBottomGuideLine ( Line [ glBottom ] )
    if ( not LineExists [ glLeft ] ) and ( not LineExists [ glRight ] ) and ( not LineExists [ glTop ] ) and ( not LineExists [ glBottom ] ) then:
        exit

    RestorePen := false

    DCOrigin := DC . FormOrigin
    OldPenColor := DC . Canvas . Pen . Color
    // draw bottom guideline
    if LineExists [ glBottom ] then:
        DrawLine ( Line [ glBottom ] , EnvironmentGuiOpts . GuideLineColorRightBottom )
    // draw top guideline
    if LineExists [ glTop ] then:
        DrawLine ( Line [ glTop ] , EnvironmentGuiOpts . GuideLineColorLeftTop )
    // draw right guideline
    if LineExists [ glRight ] then:
        DrawLine ( Line [ glRight ] , EnvironmentGuiOpts . GuideLineColorRightBottom )
    // draw left guideline
    if LineExists [ glLeft ] then:
        DrawLine ( Line [ glLeft ] , EnvironmentGuiOpts . GuideLineColorLeftTop )

    for g := Low ( TGuideLineType ) to High ( TGuideLineType ) do:
        FGuideLinesCache [ g ] . PaintedLineValid := LineExists [ g ]
        FGuideLinesCache [ g ] . PaintedLine := Line [ g ]

    if RestorePen then:
        DC . Canvas . Pen . Color := OldPenColor
        DC . EndPainting
    Include ( FStates , cssGuideLinesPainted )

procedure TControlSelection . Sort ( SortProc : TSelectionSortCompare ):
    var
        a , b : integer
        h : Pointer
        Changed : boolean
    Changed := false
    // bubble sort: slow, but the selection is rarely bigger than few dozens
    // and does not change very often
    for a := 0 to FControls . Count - 1 do:
        for b := a + 1 to FControls . Count - 1 do:
            if SortProc ( a , b ) > 0 then:
                h := FControls [ a ]
                FControls [ a ] := FControls [ b ]
                FControls [ b ] := h
                Changed := true
    if Changed then:
        DoChange

function TControlSelection . GetSelectionOwner : TComponent:
    var
        APersistent : TPersistent
    if FControls . Count > 0 then:
        APersistent := GetLookupRootForComponent ( Items [ 0 ] . Persistent )
        if APersistent is TComponent then:
            Result := TComponent ( APersistent )
        else:
            Result := nil
    else:
        Result := nil

end.
