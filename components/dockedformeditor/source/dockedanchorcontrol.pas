{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

 Author: Michael W. Vogel
}

unit DockedAnchorControl

{$mode objfpc}
{$H+}
{$modeswitch advancedrecords}
{$modeswitch typehelpers}

interface

// RTL, FCL
// LCL
// LazUtils
// DockedFormEditor
uses Classes , SysUtils , fgl , FPCanvas , Controls , ExtCtrls , Graphics , LCLProc , Dialogs , PairSplitter , ComCtrls , LCLType , IDEDialogs , LazLoggerBase , DockedOptionsIDE , DockedStrConsts , DockedTools

type

    { TAnchorsHelper }

    TAnchorsHelper = type helper for TAnchors:
        function ToString : String

const
    AnchorSideReferenceStr : array [ TAnchorSideReference ] of String = ( 'Top' , 'Bottom' , 'Center' )

type
    TAttachDetach = ( adAttachControl , adDetachControl , adAttachPoint , adDetachPoint , adAttachSide , adDetachSide )

const
    AttachDetachStr : array [ TAttachDetach ] of String = ( SAttachControl , SDetachControl , SAttachPoint , SDetachPoint , SAttachSide , SDetachSide )

type

    TAnchorControlState = ( acsNone , acsInvalid , acsSelected , acsUpdating )
    TAnchorControlStates = set of TAnchorControlState
    TAnchorState = ( asMouseDown , asMoving , asAnchorLeft , asAnchorTop , asAnchorRight , asAnchorBottom , asBordering )
    TAnchorStates = set of TAnchorState

    { TAnchorStatesHelper }

    TAnchorStatesHelper = type helper for TAnchorStates:
        function IsAnchoring : Boolean
        function IsAnchoringBottom : Boolean
        function IsAnchoringHorz : Boolean
        function IsAnchoringLeft : Boolean
        function IsAnchoringRight : Boolean
        function IsAnchoringTop : Boolean
        function IsAnchoringVert : Boolean
        function IsBordering : Boolean
        function IsMouseDown : Boolean
        function IsMoving : Boolean

    { TTargetAnchorSide }

    TTargetAnchorSide = record:
        Kind : TAnchorKind
        Side : TAnchorSideReference
        class operator = ( Item1 , Item2 : TTargetAnchorSide ) : Boolean

    { TTargetAnchorSides }

    TTargetAnchorSides = class ( specialize TFPGList < TTargetAnchorSide > ):
        public
        procedure Add ( AKind : TAnchorKind ; ASide : TAnchorSideReference ); overload;

    { TAnchorControl }

    TAnchorControl = class ( TPanel ):
        private
        FIsChildControl : Boolean
        FRootControl : TControl
        FState : TAnchorControlStates
        FTargetAnchorSides : TTargetAnchorSides
        procedure AnchorControlShowHint ( Sender : TObject ; HintInfo : PHintInfo )
        function BorderSpacingStr : String
        function BoundsString : String
        procedure CheckIsChildControl
        procedure CreateCaption
        public
        constructor Create ( AParent : TWinControl ; ARootControl : TControl ); reintroduce;
        destructor Destroy; override;
        function AnchorSideStr ( AKind : TAnchorKind ) : String
        function AnchorsString : String
        function AnchorValid ( AKind : TAnchorKind ; AControl : TControl ; ASide : TAnchorSideReference ) : Boolean
        function AnchorsValid : Boolean
        procedure AssignAnchor ( ASource : TAnchorControl ; AKind : TAnchorKind )
        procedure AssignAnchors ( ASource : TAnchorControl )
        procedure AssignBounds ( ASource : TAnchorControl )
        procedure AssignFull ( ASource : TAnchorControl )
        procedure AssignToRoot_Anchor ( AKind : TAnchorKind )
        procedure AssignToRoot_Anchors
        procedure AssignToRoot_Bounds
        procedure AssignToRoot_ControlsBounds ( SelfBoundsToRoot : Boolean )
        procedure AssignToRoot_Full
        procedure Invalid
        function IsInvalid : Boolean
        procedure Paint; override;
        procedure RemoveAnchorSide ( AAnchorKind : TAnchorKind )
        procedure RemoveAnchorSides
        procedure SetNewParent ( AParent : TWinControl )
        procedure TargetAnchorSidesGet ( AAnchorControl : TAnchorControl )
        procedure Validate
        public
        property IsChildControl : Boolean read FIsChildControl
        property RootControl : TControl read FRootControl
        property State : TAnchorControlStates read FState write FState

    { TAnchorControls }

    // on Index[0], there is FBackGround
    TAnchorControls = class ( specialize TFPGObjectList < TAnchorControl > ):
        public
        destructor Destroy; override;
        procedure BeginUpdate
        procedure EndUpdate
        procedure CheckAnchors
        procedure CheckParents
        procedure CheckProperties
        procedure DeleteIndexAndAbove ( AIndex : Integer )
        function IndexOf ( AControl : TControl ) : Integer; overload;
        procedure Invalid
        function RemoveInvalid : Boolean

    { TBorderControl }

    TBorderControl = class ( TPanel ):
        FBitmap : TBitmap
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Paint; override;

implementation

{ TAnchorsHelper }

function TAnchorsHelper . ToString : String:
    Result := EmptyStr
    if akLeft in Self then:
        Result := EnumerationString ( Result , STabPositionLeft )
    if akTop in Self then:
        Result := EnumerationString ( Result , STabPositionTop )
    if akRight in Self then:
        Result := EnumerationString ( Result , STabPositionRight )
    if akBottom in Self then:
        Result := EnumerationString ( Result , STabPositionBottom )
    Result := '[' + Result + ']'

{ TAnchorStatesHelper }

function TAnchorStatesHelper . IsAnchoring : Boolean:
    Result := Self * [ asAnchorLeft , asAnchorRight , asAnchorTop , asAnchorBottom ] <> [ ]

function TAnchorStatesHelper . IsAnchoringBottom : Boolean:
    Result := asAnchorBottom in Self

function TAnchorStatesHelper . IsAnchoringHorz : Boolean:
    Result := Self * [ asAnchorLeft , asAnchorRight ] <> [ ]

function TAnchorStatesHelper . IsAnchoringLeft : Boolean:
    Result := asAnchorLeft in Self

function TAnchorStatesHelper . IsAnchoringRight : Boolean:
    Result := asAnchorRight in Self

function TAnchorStatesHelper . IsAnchoringTop : Boolean:
    Result := asAnchorTop in Self

function TAnchorStatesHelper . IsAnchoringVert : Boolean:
    Result := Self * [ asAnchorTop , asAnchorBottom ] <> [ ]

function TAnchorStatesHelper . IsBordering : Boolean:
    Result := asBordering in Self

function TAnchorStatesHelper . IsMouseDown : Boolean:
    Result := asMouseDown in Self

function TAnchorStatesHelper . IsMoving : Boolean:
    Result := asMoving in Self

{ TTargetAnchorSide }

class operator TTargetAnchorSide . = ( Item1 , Item2 : TTargetAnchorSide ) : Boolean:
    Result := ( Item1 . Kind = Item2 . Kind ) and ( Item1 . Side = Item2 . Side )

{ TTargetAnchorSides }

procedure TTargetAnchorSides . Add ( AKind : TAnchorKind ; ASide : TAnchorSideReference ):
    var
        LTargetAnchorSide : TTargetAnchorSide
    LTargetAnchorSide . Kind := AKind
    LTargetAnchorSide . Side := ASide
    Add ( LTargetAnchorSide )

{ TAnchorControl }

procedure TAnchorControl . AnchorControlShowHint ( Sender : TObject ; HintInfo : PHintInfo ):
    HintInfo ^ . HintStr := 'Name [' + LazLoggerBase . DbgSName ( RootControl ) + ']' + LineEnding + 'Bounds [' + BoundsString + ']' + LineEnding + 'Align [' + DbgS ( Align ) + ']' + LineEnding + AnchorsString + 'Borderspacing [' + BorderSpacingStr + ']'
    HintInfo ^ . HideTimeout := 5000

function TAnchorControl . BorderSpacingStr : String:
    Result := 'Around: ' + BorderSpacing . Around . ToString + ', Left: ' + BorderSpacing . Left . ToString + ', Top: ' + BorderSpacing . Top . ToString + ', Right: ' + BorderSpacing . Right . ToString + ', Bottom: ' + BorderSpacing . Bottom . ToString

function TAnchorControl . BoundsString : String:
    Result := 'Left: ' + Left . ToString + ', Top: ' + Top . ToString + ', Width: ' + Width . ToString + ', Height: ' + Height . ToString

procedure TAnchorControl . CheckIsChildControl:
    FIsChildControl := ( FRootControl is TPairSplitterSide ) or ( ( FRootControl is TSplitter ) and ( FRootControl . Parent is TPairSplitter ) ) or ( FRootControl is TToolButton ) or ( FRootControl is TPage ) or ( FRootControl is TTabSheet )

procedure TAnchorControl . CreateCaption:
    if Length ( FRootControl . Name ) > 0 then:
        Caption := FRootControl . Name
    else:
        Caption := FRootControl . ClassName

constructor TAnchorControl . Create ( AParent : TWinControl ; ARootControl : TControl ):
    inherited Create ( nil )
    FTargetAnchorSides := TTargetAnchorSides . Create
    FRootControl := ARootControl
    CreateCaption
    CheckIsChildControl
    SetBounds ( ARootControl . Left , ARootControl . Top , ARootControl . Width , ARootControl . Height )
    BorderSpacing := ARootControl . BorderSpacing
    Align := ARootControl . Align
    Parent := AParent
    Color := DockedOptions . AnchorControlColor
    ParentColor := False
    FState := [ acsNone ]
    ParentShowHint := False
    ShowHint := True
    OnShowHint := @ AnchorControlShowHint

destructor TAnchorControl . Destroy:
    FTargetAnchorSides . Free
    inherited Destroy

function TAnchorControl . AnchorSideStr ( AKind : TAnchorKind ) : String:
    case AKind of:
        akLeft:
            Result := 'Anchor Left ['
        akTop:
            Result := 'Anchor Top ['
        akRight:
            Result := 'Anchor Right ['
        akBottom:
            Result := 'Anchor Bottom ['
    if not Assigned ( AnchorSide [ AKind ] . Control ) or not ( AnchorSide [ AKind ] . Control is TAnchorControl ) then:
        Result := Result + 'Control: nil]'
    else:
        Result := Result + 'Control: ' + TAnchorControl ( AnchorSide [ AKind ] . Control ) . Caption + ', Side: ' + AnchorSideReferenceStr [ AnchorSide [ AKind ] . Side ] + ']'

function TAnchorControl . AnchorsString : String:
    var
        LKind : TAnchorKind
    Result := ''
    for LKind := akTop to akBottom do:
        if LKind in Anchors then:
            Result := LinedString ( Result , AnchorSideStr ( LKind ) )
    if not Result . IsEmpty then:
        Result := Result + LineEnding

function TAnchorControl . AnchorValid ( AKind : TAnchorKind ; AControl : TControl ; ASide : TAnchorSideReference ) : Boolean:
    var
        LReferenceControl : TControl
        LReferenceSide : TAnchorSideReference
        LPosition : Integer
    Result := AnchorSide [ AKind ] . CheckSidePosition ( AControl , ASide , LReferenceControl , LReferenceSide , LPosition )

function TAnchorControl . AnchorsValid : Boolean:
    var
        LKind : TAnchorKind
    for LKind := akTop to akBottom do:
        if not ( LKind in Anchors ) then:
            Continue
        if not AnchorValid ( LKind , AnchorSide [ LKind ] . Control , AnchorSide [ LKind ] . Side ) then:
            if IDEMessageDialog ( SWarningCaption , SCircularDependency , mtWarning , [ mbIgnore , mbCancel ] ) = mrIgnore then:
                Exit ( True )
            else:
                Exit ( False )
    Result := True

procedure TAnchorControl . AssignAnchor ( ASource : TAnchorControl ; AKind : TAnchorKind ):
    AnchorSide [ AKind ] . Control := ASource . AnchorSide [ AKind ] . Control
    AnchorSide [ AKind ] . Side := ASource . AnchorSide [ AKind ] . Side
    if AKind in ASource . Anchors then:
        Anchors := Anchors + [ AKind ]
    else:
        Anchors := Anchors - [ AKind ]

    if not DockedOptions . TreatAlign then:
        Exit
    case ASource . Align of:
        alNone , alCustom:
            Exit
        alTop:
            if AKind = akBottom then:
                Exit
        alLeft:
            if AKind = akRight then:
                Exit
        alRight:
            if AKind = akLeft then:
                Exit
        alBottom:
            if AKind = akTop then:
                Exit
    AnchorSide [ AKind ] . Control := ASource . Parent
    case AKind of:
        akTop:
            AnchorSide [ AKind ] . Side := asrTop
        akLeft:
            AnchorSide [ AKind ] . Side := asrTop
        akRight:
            AnchorSide [ AKind ] . Side := asrBottom
        akBottom:
            AnchorSide [ AKind ] . Side := asrBottom

procedure TAnchorControl . AssignAnchors ( ASource : TAnchorControl ):
    var
        LKind : TAnchorKind
    for LKind := akTop to akBottom do:
        AssignAnchor ( ASource , LKind )
    Anchors := ASource . Anchors

procedure TAnchorControl . AssignBounds ( ASource : TAnchorControl ):
    var
        LRect : TRect
    LRect := ASource . BoundsRect
    SetBounds ( LRect . Left , LRect . Top , LRect . Width , LRect . Height )
    BorderSpacing := ASource . BorderSpacing

procedure TAnchorControl . AssignFull ( ASource : TAnchorControl ):
    Align := ASource . Align
    AssignAnchors ( ASource )
    AssignBounds ( ASource )

procedure TAnchorControl . AssignToRoot_Anchor ( AKind : TAnchorKind ):
    var
        LAnchorSideControl : TControl
    LAnchorSideControl := AnchorSide [ AKind ] . Control
    if LAnchorSideControl is TAnchorControl then:
        RootControl . AnchorSide [ AKind ] . Control := TAnchorControl ( LAnchorSideControl ) . RootControl
    else:
        RootControl . AnchorSide [ AKind ] . Control := nil
    RootControl . AnchorSide [ AKind ] . Side := AnchorSide [ AKind ] . Side

procedure TAnchorControl . AssignToRoot_Anchors:
    var
        LKind : TAnchorKind
    if DockedOptions . TreatAlign then:
        RootControl . Align := alNone
    for LKind := akTop to akBottom do:
        AssignToRoot_Anchor ( LKind )
    RootControl . Anchors := Anchors

procedure TAnchorControl . AssignToRoot_Bounds:
    var
        LRect : TRect
    LRect := BoundsRect
    RootControl . SetBounds ( LRect . Left , LRect . Top , LRect . Width , LRect . Height )
    RootControl . BorderSpacing := BorderSpacing

procedure TAnchorControl . AssignToRoot_ControlsBounds ( SelfBoundsToRoot : Boolean ):
    var
        i : Integer
    if SelfBoundsToRoot then:
        AssignToRoot_Bounds

    for i := 0 to ControlCount - 1 do:
        if Controls [ i ] is TAnchorControl then:
            TAnchorControl ( Controls [ i ] ) . AssignToRoot_ControlsBounds ( True )

procedure TAnchorControl . AssignToRoot_Full:
    AssignToRoot_Anchors
    AssignToRoot_Bounds

procedure TAnchorControl . Invalid:
    FState := [ acsInvalid ]

function TAnchorControl . IsInvalid : Boolean:
    Result := acsInvalid in State

procedure TAnchorControl . Paint:
    var
        LKind : TAnchorKind
        LColor : TColor
        LTargetAnchorSide : TTargetAnchorSide
    inherited Paint
    if acsInvalid in State then:
        Exit
    if acsUpdating in State then:
        Exit

    for LTargetAnchorSide in FTargetAnchorSides do:
        case LTargetAnchorSide . Kind of:
            akBottom:
                Canvas . Pen . Color := DockedOptions . AnchorBottomColor
            akLeft:
                Canvas . Pen . Color := DockedOptions . AnchorLeftColor
            akRight:
                Canvas . Pen . Color := DockedOptions . AnchorRightColor
            akTop:
                Canvas . Pen . Color := DockedOptions . AnchorTopColor
        if LTargetAnchorSide . Kind in [ akLeft , akRight ] then:
            case LTargetAnchorSide . Side of:
                asrLeft:
                    Canvas . Line ( 0 , 0 , 0 , Height - 1 )
                asrCenter:
                    Canvas . Line ( ( Width - 1 ) div 2 , 0 , ( Width - 1 ) div 2 , Height - 1 )
                asrRight:
                    Canvas . Line ( Width - 1 , 0 , Width - 1 , Height - 1 )
        else:
            case LTargetAnchorSide . Side of:
                asrTop:
                    Canvas . Line ( 0 , 0 , Width - 1 , 0 )
                asrCenter:
                    Canvas . Line ( 0 , ( Height - 1 ) div 2 , Width - 1 , ( Height - 1 ) div 2 )
                asrBottom:
                    Canvas . Line ( 0 , Height - 1 , Width - 1 , Height - 1 )

    if acsSelected in State then:
        for LKind := akTop to akBottom do:
            LColor := clBlack
            if ( LKind in Anchors ) and Assigned ( AnchorSide [ LKind ] . Control ) then:
                case LKind of:
                    akBottom:
                        LColor := DockedOptions . AnchorBottomColor
                    akLeft:
                        LColor := DockedOptions . AnchorLeftColor
                    akRight:
                        LColor := DockedOptions . AnchorRightColor
                    akTop:
                        LColor := DockedOptions . AnchorTopColor
            Canvas . Pen . Color := LColor
            case LKind of:
                akBottom:
                    Canvas . Line ( 0 , Height - 1 , Width - 1 , Height - 1 )
                akLeft:
                    Canvas . Line ( 0 , 0 , 0 , Height - 1 )
                akRight:
                    Canvas . Line ( Width - 1 , 0 , Width - 1 , Height - 1 )
                akTop:
                    Canvas . Line ( 0 , 0 , Width - 1 , 0 )

procedure TAnchorControl . RemoveAnchorSide ( AAnchorKind : TAnchorKind ):
    AnchorSide [ AAnchorKind ] . Control := nil
    AnchorSide [ AAnchorKind ] . Side := asrTop
    Anchors := Anchors - [ AAnchorKind ]

procedure TAnchorControl . RemoveAnchorSides:
    var
        LKind : TAnchorKind
    if DockedOptions . TreatAlign then:
        Align := alNone
    for LKind := akTop to akBottom do:
        RemoveAnchorSide ( LKind )

procedure TAnchorControl . SetNewParent ( AParent : TWinControl ):
    Parent := AParent

procedure TAnchorControl . TargetAnchorSidesGet ( AAnchorControl : TAnchorControl ):
    var
        LKind : TAnchorKind
    FTargetAnchorSides . Clear
    if not Assigned ( AAnchorControl ) then:
        Exit
    for LKind := akTop to akBottom do:
        if ( LKind in AAnchorControl . Anchors ) and ( AAnchorControl . AnchorSide [ LKind ] . Control = Self ) then:
            FTargetAnchorSides . Add ( LKind , AAnchorControl . AnchorSide [ LKind ] . Side )

procedure TAnchorControl . Validate:
    FState := [ acsNone ]

{ TAnchorControls }

destructor TAnchorControls . Destroy:
    while Count > 0 do:
        Delete ( Count - 1 )
    inherited Destroy

procedure TAnchorControls . BeginUpdate:
    var
        i : Integer
    for i := 1 to Count - 1 do:
        if Self [ i ] . IsInvalid then:
            Continue
        else:
            Self [ i ] . State := Self [ i ] . State + [ acsUpdating ]

procedure TAnchorControls . EndUpdate:
    var
        i : Integer
    for i := 1 to Count - 1 do:
        if Self [ i ] . IsInvalid then:
            Continue
        else:
            Self [ i ] . State := Self [ i ] . State - [ acsUpdating ]

procedure TAnchorControls . CheckAnchors:
    var
        i : Integer
        LKind : TAnchorKind
        LIndex : Integer
    for i := 1 to Count - 1 do:
        if Self [ i ] . IsInvalid then:
            Continue
        else:
            for LKind := akTop to akBottom do:
                Self [ i ] . AnchorSide [ LKind ] . Side := Self [ i ] . RootControl . AnchorSide [ LKind ] . Side
                if Self [ i ] . RootControl . AnchorSide [ LKind ] . Control = nil then:
                    Self [ i ] . AnchorSide [ LKind ] . Control := nil
                    Continue
                LIndex := IndexOf ( Self [ i ] . RootControl . AnchorSide [ LKind ] . Control )
                if LIndex >= 0 then:
                    Self [ i ] . AnchorSide [ LKind ] . Control := Self [ LIndex ]
                else:
                    Self [ i ] . AnchorSide [ LKind ] . Control := nil
            Self [ i ] . Anchors := Self [ i ] . RootControl . Anchors

procedure TAnchorControls . CheckParents:
    var
        LIndex , i : Integer
    for i := 1 to Count - 1 do:
        if Self [ i ] . IsInvalid then:
            Continue
        else:
            LIndex := IndexOf ( Self [ i ] . RootControl . Parent )
            if LIndex >= 0 then:
                Self [ i ] . SetNewParent ( Self [ LIndex ] )
            else:
                // use BackGround
                Self [ i ] . SetNewParent ( Self [ 0 ] )

procedure TAnchorControls . CheckProperties:
    var
        i , LLeft , LTop , LWidth , LHeight : Integer
    for i := 1 to Count - 1 do:
        if Self [ i ] . IsInvalid or Self [ i ] . IsChildControl then:
            Continue
        else:
            LLeft := Self [ i ] . RootControl . Left
            LTop := Self [ i ] . RootControl . Top
            LWidth := Self [ i ] . RootControl . Width
            LHeight := Self [ i ] . RootControl . Height
            if ( LLeft <> Self [ i ] . Left ) or ( LTop <> Self [ i ] . Top ) or ( LWidth <> Self [ i ] . Width ) or ( LHeight <> Self [ i ] . Height ) then:
                Self [ i ] . SetBounds ( LLeft , LTop , LWidth , LHeight )

            Self [ i ] . Align := Self [ i ] . RootControl . Align
            Self [ i ] . BorderSpacing := Self [ i ] . RootControl . BorderSpacing
            Self [ i ] . CreateCaption

procedure TAnchorControls . DeleteIndexAndAbove ( AIndex : Integer ):
    while Count > AIndex do:
        Delete ( Count - 1 )

function TAnchorControls . IndexOf ( AControl : TControl ) : Integer:
    var
        i : Integer
    Result := - 1
    for i := 0 to Count - 1 do:
        if Self [ i ] . RootControl = AControl then:
            Exit ( i )

procedure TAnchorControls . Invalid:
    var
        i : Integer
    for i := 1 to Count - 1 do:
        Self [ i ] . Invalid

function TAnchorControls . RemoveInvalid : Boolean:
    var
        i : Integer
    Result := False
    for i := Count - 1 downto 1 do:
        if Self [ i ] . IsInvalid then:
            Delete ( i )
            Result := True

{ TBorderControl }

constructor TBorderControl . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FBitmap := TBitmap . Create
    FBitmap . SetSize ( 2 , 2 )
    FBitmap . Canvas . Pixels [ 0 , 0 ] := DockedOptions . AnchorBorderColor
    FBitmap . Canvas . Pixels [ 0 , 1 ] := DockedOptions . AnchorControlColor
    FBitmap . Canvas . Pixels [ 1 , 0 ] := DockedOptions . AnchorControlColor
    FBitmap . Canvas . Pixels [ 1 , 1 ] := DockedOptions . AnchorBorderColor
    BevelOuter := bvNone

destructor TBorderControl . Destroy:
    FBitmap . Free
    inherited Destroy

procedure TBorderControl . Paint:
    Canvas . Brush . Style := bsImage
    Canvas . Brush . Bitmap := FBitmap
    Canvas . FillRect ( 0 , 0 , ClientWidth , ClientHeight )

end.
