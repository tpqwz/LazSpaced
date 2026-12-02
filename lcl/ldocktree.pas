{
 /***************************************************************************
                               LDockTree.pas
                             -----------------

 ***************************************************************************/

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner

Abstract:
  This unit contains TLazDockTree, a more dockmanager supporting simple layouts.

  Example1: Docking "A" (source window) left to "B" (target window)

     +---+    +----+
     | A | -> | B  |
     +---+    |    |
              +----+
    Result: A new docktree will be created. Height of "A" will be resized to
            the height of "B".
            A splitter will be inserted between "A" and "B".
            And all three are children of the newly created TLazDockForm of the
            newly created TDockTree.

     +------------+
     |+---+|+----+|
     || A ||| B  ||
     ||   |||    ||
     |+---+|+----+|
     +------------+

    If "A" or "B" were floating controls, the floating dock sites are freed.
    If "A" or "B" were forms, their decorations (title bars and borders) are
    replaced by docked decorations.
    If "A" had a TDockTree, it is freed and its child dockzones are merged to
    the docktree of "B". Analog for docking "C" left to "A":

     +------------------+
     |+---+|+---+|+----+|
     || C ||| A ||| B  ||
     ||   |||   |||    ||
     |+---+|+---+|+----+|
     +------------------+



  Example2: Docking A into B
              +-----+
     +---+    |     |
     | A | ---+-> B |
     +---+    |     |
              +-----+

    Result: A new docktree will be created. "A" will be resized to the size
            of "B". Both will be put into a TLazDockPages control which is the
            child of the newly created TDockTree.

     +-------+
     |[B][A] |
     |+-----+|
     ||     ||
     || A   ||
     ||     ||
     |+-----+|
     +-------+

  Every DockZone has siblings and children. Siblings can either be
  - horizontally (left to right, splitter),
  - vertically (top to bottom, splitter)
  - or upon each other (as pages, left to right).


  InsertControl - undock control and dock it into the manager. For example
                  dock Form1 left to a Form2:
                  InsertControl(Form1,alLeft,Form2);
                  To dock "into", into a TDockPage, use Align=alNone.
  PositionDockRect - calculates where a control would be placed, if it would
                     be docked via InsertControl.
  RemoveControl - removes a control from the dock manager.

  GetControlBounds - TODO for Delphi compatibility
  ResetBounds - TODO for Delphi compatibility
  SetReplacingControl - TODO for Delphi compatibility
  PaintSite - TODO for Delphi compatibility
}
unit LDockTree

{$mode objfpc}
{$H+}

interface

// LazUtils
// LCL
uses Math , Types , Classes , SysUtils , typinfo , LazLoggerBase , LazTracer , GraphMath , LCLType , LCLIntf , Graphics , Controls , ExtCtrls , Forms , Menus , Themes , ComCtrls , LMessages

type
    TLazDockPages = class
    TLazDockPage = class
    TLazDockSplitter = class

    { TLazDockZone }

    TLazDockZone = class ( TDockZone ):
        private
        FPage : TLazDockPage
        FPages : TLazDockPages
        FSplitter : TLazDockSplitter
        public
        destructor Destroy; override;
        procedure FreeSubComponents
        function GetCaption : string
        function GetParentControl : TWinControl
        property Splitter : TLazDockSplitter read FSplitter write FSplitter
        property Pages : TLazDockPages read FPages write FPages
        property Page : TLazDockPage read FPage write FPage

    TDockHeaderMouseState = record:
        Rect : TRect
        IsMouseDown : Boolean

    TDockHeaderImageKind = ( dhiRestore , dhiClose )

    TDockHeaderImages = array [ TDockHeaderImageKind ] of TCustomBitmap

    { TLazDockTree }

    TLazDockTree = class ( TDockTree ):
        private
        FAutoFreeDockSite : boolean
        FMouseState : TDockHeaderMouseState
        FDockHeaderImages : TDockHeaderImages
        protected
        procedure AnchorDockLayout ( Zone : TLazDockZone )
        procedure CreateDockLayoutHelperControls ( Zone : TLazDockZone )
        procedure ResetSizes ( Zone : TLazDockZone )
        procedure BreakAnchors ( Zone : TDockZone )
        procedure PaintDockFrame ( ACanvas : TCanvas ; AControl : TControl ; const ARect : TRect ); override;
        procedure UndockControlForDocking ( AControl : TControl )
        function DefaultDockGrabberSize : Integer
        public
        constructor Create ( TheDockSite : TWinControl ); override;
        destructor Destroy; override;
        procedure AdjustDockRect ( AControl : TControl ; var ARect : TRect ); override;
        procedure InsertControl ( AControl : TControl ; InsertAt : TAlign ; DropControl : TControl ); override;
        procedure RemoveControl ( AControl : TControl ); override;
        procedure BuildDockLayout ( Zone : TLazDockZone )
        procedure FindBorderControls ( Zone : TLazDockZone ; Side : TAnchorKind ; var List : TFPList )
        function FindBorderControl ( Zone : TLazDockZone ; Side : TAnchorKind ) : TControl
        function GetAnchorControl ( Zone : TLazDockZone ; Side : TAnchorKind ; OutSide : boolean ) : TControl
        procedure PaintSite ( DC : HDC ); override;
        procedure MessageHandler ( Sender : TControl ; var Message : TLMessage ); override;
        procedure DumpLayout ( FileName : String ); override;
        public
        property AutoFreeDockSite : boolean read FAutoFreeDockSite write FAutoFreeDockSite

    // total header rect
    // header caption
    // header restore button
    // header close button
    TLazDockHeaderPart = ( ldhpAll , ldhpCaption , ldhpRestoreButton , ldhpCloseButton )

    { TLazDockForm
    The default DockSite for a TLazDockTree.
 }

    TLazDockForm = class ( TCustomForm ):
        private
        FMainControl : TControl
        FMouseState : TDockHeaderMouseState
        FDockHeaderImages : TDockHeaderImages
        procedure SetMainControl ( const AValue : TControl )
        protected
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        procedure UpdateMainControl
        procedure MouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ); override;
        procedure MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ); override;
        procedure MouseMove ( Shift : TShiftState ; X , Y : Integer ); override;
        procedure MouseLeave; override;
        procedure PaintWindow ( DC : HDC ); override;
        procedure TrackMouse ( X , Y : Integer )
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        function CloseQuery : boolean; override;
        procedure UpdateCaption; virtual;
        class procedure UpdateMainControlInParents ( StartControl : TControl )
        function FindMainControlCandidate : TControl
        function FindHeader ( x , y : integer ; out Part : TLazDockHeaderPart ) : TControl
        procedure InsertControl ( AControl : TControl ; Index : integer ); override;
        function IsDockedControl ( Control : TControl ) : boolean
        function ControlHasTitle ( Control : TControl ) : boolean
        function GetTitleRect ( Control : TControl ) : TRect
        function GetTitleOrientation ( Control : TControl ) : TDockOrientation
        property MainControl : TControl read FMainControl write SetMainControl
        // used for the default caption

    { TLazDockPage
    Pretty the same as a TLazDockForm but as page of a TLazDockPages }

    TLazDockPage = class ( TCustomPage ):
        private
        FDockZone : TDockZone
        function GetPageControl : TLazDockPages
        public
        procedure InsertControl ( AControl : TControl ; Index : integer ); override;
        property DockZone : TDockZone read FDockZone
        property PageControl : TLazDockPages read GetPageControl

    { TLazDockPages }

    TLazDockPages = class ( TCustomTabControl ):
        private
        function GetActiveNotebookPageComponent : TLazDockPage
        function GetNoteBookPage ( Index : Integer ) : TLazDockPage
        procedure SetActiveNotebookPageComponent ( const AValue : TLazDockPage )
        protected
        function GetFloatingDockSiteClass : TWinControlClass; override;
        function GetPageClass : TCustomPageClass; override;
        procedure Change; override;
        public
        property Page [ Index : Integer ] : TLazDockPage read GetNoteBookPage
        property ActivePageComponent : TLazDockPage read GetActiveNotebookPageComponent write SetActiveNotebookPageComponent
        property Pages

    { TLazDockSplitter }

    TLazDockSplitter = class ( TCustomSplitter ):
        public
        constructor Create ( AOwner : TComponent ); override;

const
    { alNone   }
    { alTop    }
    { alBottom }
    { alLeft   }
    { alRight  }
    { alClient }
    { alCustom }
    DockAlignOrientations : array [ TAlign ] of TDockOrientation = ( doPages , doHorizontal , doHorizontal , doVertical , doVertical , doPages , doPages )

type
    TAnchorControlsRect = array [ TAnchorKind ] of TControl

function GetLazDockSplitter ( Control : TControl ; Side : TAnchorKind ; out Splitter : TLazDockSplitter ) : boolean
function GetLazDockSplitterOrParent ( Control : TControl ; Side : TAnchorKind ; out AnchorControl : TControl ) : boolean
function CountAnchoredControls ( Control : TControl ; Side : TAnchorKind ) : Integer
function NeighbourCanBeShrinked ( EnlargeControl , Neighbour : TControl ; Side : TAnchorKind ) : boolean
function ControlIsAnchoredIndirectly ( StartControl : TControl ; Side : TAnchorKind ; DestControl : TControl ) : boolean
procedure GetAnchorControlsRect ( Control : TControl ; out ARect : TAnchorControlsRect )
function GetEnclosingControlRect ( ControlList : TFPlist ; out ARect : TAnchorControlsRect ) : boolean
function GetEnclosedControls ( const ARect : TAnchorControlsRect ) : TFPList

implementation

{$R lcl_dock_images.res}

const
    { dhiRestore }
    { dhiClose   }
    DockHeaderImageNames : array [ TDockHeaderImageKind ] of String = ( 'lcl_dock_restore' , 'lcl_dock_close' )

type

    { TDockHeader }

    // maybe once it will be control, so now better to move all related to header things to class
    TDockHeader = class:
        class procedure CreateDockHeaderImages ( out Images : TDockHeaderImages )
        class procedure DestroyDockHeaderImages ( var Images : TDockHeaderImages )

        class function GetRectOfPart ( AHeaderRect : TRect ; AOrientation : TDockOrientation ; APart : TLazDockHeaderPart ) : TRect
        class function FindPart ( AHeaderRect : TRect ; APoint : TPoint ; AOrientation : TDockOrientation ) : TLazDockHeaderPart
        class procedure Draw ( ACanvas : TCanvas ; ACaption : String ; DockBtnImages : TDockHeaderImages ; AOrientation : TDockOrientation ; const ARect : TRect ; const MousePos : TPoint )
        class procedure PerformMouseUp ( AControl : TControl ; APart : TLazDockHeaderPart )
        class procedure PerformMouseDown ( AControl : TControl ; APart : TLazDockHeaderPart )

class procedure TDockHeader . CreateDockHeaderImages ( out Images : TDockHeaderImages ):
    var
        ImageKind : TDockHeaderImageKind
    for ImageKind := Low ( TDockHeaderImageKind ) to High ( TDockHeaderImageKind ) do:
        Images [ ImageKind ] := TPortableNetworkGraphic . Create
        Images [ ImageKind ] . LoadFromResourceName ( hInstance , DockHeaderImageNames [ ImageKind ] )

class procedure TDockHeader . DestroyDockHeaderImages ( var Images : TDockHeaderImages ):
    var
        ImageKind : TDockHeaderImageKind
    for ImageKind := Low ( TDockHeaderImageKind ) to High ( TDockHeaderImageKind ) do:
        FreeAndNil ( Images [ ImageKind ] )

class function TDockHeader . GetRectOfPart ( AHeaderRect : TRect ; AOrientation : TDockOrientation ; APart : TLazDockHeaderPart ) : TRect:
    var
        d : Integer
    Result := AHeaderRect
    if APart = ldhpAll then:
        Exit
    InflateRect ( Result , - 2 , - 2 )
    case AOrientation of:
        doHorizontal:
            d := Result . Bottom - Result . Top
            if APart = ldhpCloseButton then:
                Result . Left := Max ( Result . Left , Result . Right - d )
                Exit
            Result . Right := Max ( Result . Left , Result . Right - d - 1 )
            if APart = ldhpRestoreButton then:
                Result . Left := Max ( Result . Left , Result . Right - d )
                Exit
            Result . Right := Max ( Result . Left , Result . Right - d - 1 )
            InflateRect ( Result , - 4 , 0 )
        doVertical:
            d := Result . Right - Result . Left
            if APart = ldhpCloseButton then:
                Result . Bottom := Min ( Result . Bottom , Result . Top + d )
                Exit
            Result . Top := Min ( Result . Bottom , Result . Top + d + 1 )
            if APart = ldhpRestoreButton then:
                Result . Bottom := Min ( Result . Bottom , Result . Top + d )
                Exit
            Result . Top := Min ( Result . Bottom , Result . Top + d + 1 )
            InflateRect ( Result , 0 , - 4 )

class function TDockHeader . FindPart ( AHeaderRect : TRect ; APoint : TPoint ; AOrientation : TDockOrientation ) : TLazDockHeaderPart:
    var
        SubRect : TRect
    for Result := Low ( TLazDockHeaderPart ) to High ( TLazDockHeaderPart ) do:
        if Result = ldhpAll then:
            Continue
        SubRect := GetRectOfPart ( AHeaderRect , AOrientation , Result )
        if PtInRect ( SubRect , APoint ) then:
            Exit
    Result := ldhpAll

class procedure TDockHeader . Draw ( ACanvas : TCanvas ; ACaption : String ; DockBtnImages : TDockHeaderImages ; AOrientation : TDockOrientation ; const ARect : TRect ; const MousePos : TPoint ):

    procedure DrawButton ( ARect : TRect ; IsMouseDown , IsMouseOver : Boolean ; ABitmap : TCustomBitmap ); inline:
        const
            // ------------- Pressed, Hot -----------------------
            BtnDetail : array [ Boolean , Boolean ] of TThemedToolBar = ( ( ttbButtonNormal , ttbButtonHot ) , ( ttbButtonNormal , ttbButtonPressed ) )
        var
            Details : TThemedElementDetails
            dx , dy : integer
        Details := ThemeServices . GetElementDetails ( BtnDetail [ IsMouseDown , IsMouseOver ] )
        ThemeServices . DrawElement ( ACanvas . Handle , Details , ARect )
        ARect := ThemeServices . ContentRect ( ACanvas . Handle , Details , ARect )
        dx := ( ARect . Right - ARect . Left - ABitmap . Width ) div 2
        dy := ( ARect . Bottom - ARect . Top - ABitmap . Height ) div 2
        ACanvas . Draw ( ARect . Left + dx , ARect . Top + dy , ABitmap )

    procedure DrawTitle ( ARect : TRect ); inline:
        ACanvas . Pen . Color := clBtnShadow
        ACanvas . Brush . Color := clBtnFace
        ACanvas . Rectangle ( ARect )

    var
        BtnRect : TRect
        DrawRect : TRect
        // LCL do not handle orientation in TFont
        OldFont , RotatedFont : HFONT
        OldMode : Integer
        ALogFont : TLogFont
        IsMouseDown : Boolean
    DrawRect := ARect
    InflateRect ( DrawRect , - 1 , - 1 )
    DrawTitle ( DrawRect )
    InflateRect ( DrawRect , - 1 , - 1 )

    IsMouseDown := ( GetKeyState ( VK_LBUTTON ) and $80 ) <> 0

    // draw close button
    BtnRect := GetRectOfPart ( ARect , AOrientation , ldhpCloseButton )

    DrawButton ( BtnRect , IsMouseDown , PtInRect ( BtnRect , MousePos ) , DockBtnImages [ dhiClose ] )

    // draw restore button
    BtnRect := GetRectOfPart ( ARect , AOrientation , ldhpRestoreButton )
    DrawButton ( BtnRect , IsMouseDown , PtInRect ( BtnRect , MousePos ) , DockBtnImages [ dhiRestore ] )

    // draw caption
    DrawRect := GetRectOfPart ( ARect , AOrientation , ldhpCaption )

    OldMode := SetBkMode ( ACanvas . Handle , TRANSPARENT )

    case AOrientation of:
        doHorizontal:
            DrawText ( ACanvas . Handle , PChar ( ACaption ) , - 1 , DrawRect , DT_LEFT or DT_SINGLELINE or DT_VCENTER )
        doVertical:
            OldFont := 0
            if GetObject ( ACanvas . Font . Reference . Handle , SizeOf ( ALogFont ) , @ ALogFont ) <> 0 then:
                ALogFont . lfEscapement := 900
                RotatedFont := CreateFontIndirect ( ALogFont )
                if RotatedFont <> 0 then:
                    OldFont := SelectObject ( ACanvas . Handle , RotatedFont )
            // from msdn: DrawText doesnot support font with orientation and escapement <> 0
            TextOut ( ACanvas . Handle , DrawRect . Left , DrawRect . Bottom , PChar ( ACaption ) , Length ( ACaption ) )
            if OldFont <> 0 then:
                DeleteObject ( SelectObject ( ACanvas . Handle , OldFont ) )
    SetBkMode ( ACanvas . Handle , OldMode )

class procedure TDockHeader . PerformMouseUp ( AControl : TControl ; APart : TLazDockHeaderPart ):
    case APart of:
        ldhpRestoreButton:
            AControl . ManualDock ( nil , nil , alNone )
        ldhpCloseButton:
            if AControl is TCustomForm then:
                TCustomForm ( AControl ) . Close
            else:
                // not a form => doesnot have close => just hide
                AControl . Visible := False

class procedure TDockHeader . PerformMouseDown ( AControl : TControl ; APart : TLazDockHeaderPart ):
    if AControl = nil then:
        exit
    case APart of:
        ldhpAll , ldhpCaption:
            // mouse down on not buttons => start drag
            AControl . BeginDrag ( False )

function GetLazDockSplitter ( Control : TControl ; Side : TAnchorKind ; out Splitter : TLazDockSplitter ) : boolean:
    Result := false
    Splitter := nil
    if not ( Side in Control . Anchors ) then:
        exit
    Splitter := TLazDockSplitter ( Control . AnchorSide [ Side ] . Control )
    if not ( Splitter is TLazDockSplitter ) then:
        Splitter := nil
        exit
    if Splitter . Parent <> Control . Parent then:
        exit
    Result := true

function GetLazDockSplitterOrParent ( Control : TControl ; Side : TAnchorKind ; out AnchorControl : TControl ) : boolean:
    Result := false
    AnchorControl := nil
    if not ( Side in Control . Anchors ) then:
        exit
    AnchorControl := Control . AnchorSide [ Side ] . Control
    if ( AnchorControl is TLazDockSplitter ) and ( AnchorControl . Parent = Control . Parent ) then:
        Result := true
    else if AnchorControl = Control . Parent then:
        Result := true

function CountAnchoredControls ( Control : TControl ; Side : TAnchorKind ) : Integer:
    { return the number of siblings, that are anchored on Side of Control
  For example: if Side=akLeft it will return the number of controls, which
  right side is anchored to the left of Control }
    var
        i : Integer
        Neighbour : TControl
    Result := 0
    for i := 0 to Control . Parent . ControlCount - 1 do:
        Neighbour := Control . Parent . Controls [ i ]
        if Neighbour = Control then:
            continue
        if ( OppositeAnchor [ Side ] in Neighbour . Anchors ) and ( Neighbour . AnchorSide [ OppositeAnchor [ Side ] ] . Control = Control ) then:
            inc ( Result )

function NeighbourCanBeShrinked ( EnlargeControl , Neighbour : TControl ; Side : TAnchorKind ) : boolean:
    const
        MinControlSize = 20
    var
        Splitter : TLazDockSplitter
    Result := false
    if not GetLazDockSplitter ( EnlargeControl , OppositeAnchor [ Side ] , Splitter ) then:
        exit
    case Side of:
        akLeft:
            // check if left side of Neighbour can be moved
            Result := Neighbour . Left + Neighbour . Width > EnlargeControl . Left + EnlargeControl . Width + Splitter . Width + MinControlSize
        akRight:
            // check if right side of Neighbour can be moved
            Result := Neighbour . Left + MinControlSize + Splitter . Width < EnlargeControl . Left
        akTop:
            // check if top side of Neighbour can be moved
            Result := Neighbour . Top + Neighbour . Height > EnlargeControl . Top + EnlargeControl . Height + Splitter . Height + MinControlSize
        akBottom:
            // check if bottom side of Neighbour can be moved
            Result := Neighbour . Top + MinControlSize + Splitter . Height < EnlargeControl . Top

function ControlIsAnchoredIndirectly ( StartControl : TControl ; Side : TAnchorKind ; DestControl : TControl ) : boolean:
    { true if there is an Anchor way from StartControl to DestControl over Side.
  For example:

    +-+|+-+
    |A|||B|
    +-+|+-+

  A is akLeft to B.
  B is akRight to A.
  The splitter is akLeft to B.
  The splitter is akRight to A.
  All other are false.
}
    var
        Checked : array of Boolean
        Parent : TWinControl

    function Check ( ControlIndex : integer ) : boolean:
        var
            AControl : TControl
            SideControl : TControl
            i : Integer
        if Checked [ ControlIndex ] then:
            exit ( false )
        Checked [ ControlIndex ] := true
        AControl := Parent . Controls [ ControlIndex ]
        if AControl = DestControl then:
            exit ( true )

        if ( Side in AControl . Anchors ) then:
            SideControl := AControl . AnchorSide [ Side ] . Control
            if ( SideControl <> nil ) and Check ( Parent . GetControlIndex ( SideControl ) ) then:
                exit ( true )
        for i := 0 to Parent . ControlCount - 1 do:
            if Checked [ i ] then:
                continue
            SideControl := Parent . Controls [ i ]
            if OppositeAnchor [ Side ] in SideControl . Anchors then:
                if ( SideControl . AnchorSide [ OppositeAnchor [ Side ] ] . Control = AControl ) and Check ( i ) then:
                    exit ( true )
        Result := false

    var
        i : Integer
    if ( StartControl = nil ) or ( DestControl = nil ) or ( StartControl . Parent = nil ) or ( StartControl . Parent <> DestControl . Parent ) or ( StartControl = DestControl ) then:
        exit ( false )
    Parent := StartControl . Parent
    SetLength ( Checked , Parent . ControlCount )
    for i := 0 to length ( Checked ) - 1 do:
        Checked [ i ] := false
    Result := Check ( Parent . GetControlIndex ( StartControl ) )

procedure GetAnchorControlsRect ( Control : TControl ; out ARect : TAnchorControlsRect ):
    var
        a : TAnchorKind
    for a := Low ( TAnchorKind ) to High ( TAnchorKind ) do:
        ARect [ a ] := Control . AnchorSide [ a ] . Control

function GetEnclosingControlRect ( ControlList : TFPlist ; out ARect : TAnchorControlsRect ) : boolean:
    { ARect will be the minimum TAnchorControlsRect around the controls in the list
  returns true, if there is such a TAnchorControlsRect.

  The controls in ARect will either be the Parent or a TLazDockSplitter
}
    var
        Parent : TWinControl

    function ControlIsValidAnchor ( Control : TControl ; Side : TAnchorKind ) : boolean:
        var
            i : Integer
        Result := false
        if ( Control = ARect [ Side ] ) then:
            exit ( true )
        // this allows Parent at the beginning

        if not ( Control is TLazDockSplitter ) then:
            exit
        // not a splitter
        if ( TLazDockSplitter ( Control ) . ResizeAnchor in [ akLeft , akRight ] ) <> ( Side in [ akLeft , akRight ] ) then:
            exit
        // wrong alignment
        if ControlList . IndexOf ( Control ) >= 0 then:
            exit
        // is an inner control
        if ControlIsAnchoredIndirectly ( Control , Side , ARect [ Side ] ) then:
            exit
        // this anchor would be worse than the current maximum
        for i := 0 to ControlList . Count - 1 do:
            if not ControlIsAnchoredIndirectly ( Control , Side , TControl ( ControlList [ i ] ) ) then:
                // this anchor is not above (below, ...) the inner controls
                exit
        Result := true

    var
        TopIndex : Integer
        TopControl : TControl
        RightIndex : Integer
        RightControl : TControl
        BottomIndex : Integer
        BottomControl : TControl
        LeftIndex : Integer
        LeftControl : TControl
        Candidates : TFPList
        i : Integer
        a : TAnchorKind
    Result := false
    if ( ControlList = nil ) or ( ControlList . Count = 0 ) then:
        exit

    // get Parent
    Parent := TControl ( ControlList [ 0 ] ) . Parent
    if Parent = nil then:
        exit
    for i := 0 to ControlList . Count - 1 do:
        if TControl ( ControlList [ i ] ) . Parent <> Parent then:
            exit

    // set the default rect: the Parent
    Result := true
    for a := Low ( TAnchorKind ) to High ( TAnchorKind ) do:
        ARect [ a ] := Parent

    // find all possible Candidates
    Candidates := TFPList . Create
    Candidates . Add ( Parent )
    for i := 0 to Parent . ControlCount - 1 do:
        if Parent . Controls [ i ] is TLazDockSplitter then:
            Candidates . Add ( Parent . Controls [ i ] )

    // now check every possible rectangle
    // Note: four loops seems to be dog slow, but the checks
    //       avoid most possibilities early
    for TopIndex := 0 to Candidates . Count - 1 do:
        TopControl := TControl ( Candidates [ TopIndex ] )
        if not ControlIsValidAnchor ( TopControl , akTop ) then:
            continue

        for RightIndex := 0 to Candidates . Count - 1 do:
            RightControl := TControl ( Candidates [ RightIndex ] )
            if ( TopControl . AnchorSide [ akRight ] . Control <> RightControl ) and ( RightControl . AnchorSide [ akTop ] . Control <> TopControl ) then:
                continue
            // not touching / not a corner
            if not ControlIsValidAnchor ( RightControl , akRight ) then:
                continue

            for BottomIndex := 0 to Candidates . Count - 1 do:
                BottomControl := TControl ( Candidates [ BottomIndex ] )
                if ( RightControl . AnchorSide [ akBottom ] . Control <> BottomControl ) and ( BottomControl . AnchorSide [ akRight ] . Control <> RightControl ) then:
                    continue
                // not touching / not a corner
                if not ControlIsValidAnchor ( BottomControl , akBottom ) then:
                    continue

                for LeftIndex := 0 to Candidates . Count - 1 do:
                    LeftControl := TControl ( Candidates [ LeftIndex ] )
                    if ( BottomControl . AnchorSide [ akLeft ] . Control <> LeftControl ) and ( LeftControl . AnchorSide [ akBottom ] . Control <> BottomControl ) then:
                        continue
                    // not touching / not a corner
                    if ( TopControl . AnchorSide [ akLeft ] . Control <> LeftControl ) and ( LeftControl . AnchorSide [ akTop ] . Control <> LeftControl ) then:
                        continue
                    // not touching / not a corner
                    if not ControlIsValidAnchor ( LeftControl , akLeft ) then:
                        continue

                    // found a better rectangle
                    ARect [ akLeft ] := LeftControl
                    ARect [ akRight ] := RightControl
                    ARect [ akTop ] := TopControl
                    ARect [ akBottom ] := BottomControl

    Candidates . Free

function GetEnclosedControls ( const ARect : TAnchorControlsRect ) : TFPList:
    { return a list of all controls bounded by the anchors in ARect }
    var
        Parent : TWinControl

    procedure Fill ( AControl : TControl ):
        var
            a : TAnchorKind
            SideControl : TControl
            i : Integer
        if AControl = nil then:
            exit
        if AControl = Parent then:
            exit
        // do not add Parent
        for a := Low ( TAnchorKind ) to High ( TAnchorKind ) do:
            if ARect [ a ] = AControl then:
                exit
        // do not add boundary

        if Result . IndexOf ( AControl ) >= 0 then:
            exit
        // already added
        Result . Add ( AControl )

        for a := Low ( TAnchorKind ) to High ( TAnchorKind ) do:
            Fill ( AControl . AnchorSide [ a ] . Control )
        for i := 0 to Parent . ControlCount - 1 do:
            SideControl := Parent . Controls [ i ]
            for a := Low ( TAnchorKind ) to High ( TAnchorKind ) do:
                if SideControl . AnchorSide [ a ] . Control = AControl then:
                    Fill ( SideControl )

    var
        i : Integer
        AControl : TControl
        LeftTopControl : TControl
    Result := TFPList . Create
    LeftTopControl := nil

    // find the Parent
    if ( ARect [ akLeft ] = ARect [ akRight ] ) and ( ARect [ akLeft ] is TWinControl ) then:
        Parent := TWinControl ( ARect [ akLeft ] )
    else:
        Parent := ARect [ akLeft ] . Parent

    // find the left, top most control
    for i := 0 to Parent . ControlCount - 1 do:
        AControl := Parent . Controls [ i ]
        if ( AControl . AnchorSide [ akLeft ] . Control = ARect [ akLeft ] ) and ( AControl . AnchorSide [ akTop ] . Control = ARect [ akTop ] ) then:
            LeftTopControl := AControl
            break
    if Result . Count = 0 then:
        exit

    // use flood fill to find the rest
    Fill ( LeftTopControl )

{ TLazDockPages }

function TLazDockPages . GetActiveNotebookPageComponent : TLazDockPage:
    Result := TLazDockPage ( inherited ActivePageComponent )

function TLazDockPages . GetNoteBookPage ( Index : Integer ) : TLazDockPage:
    Result := TLazDockPage ( inherited Page [ Index ] )

procedure TLazDockPages . SetActiveNotebookPageComponent ( const AValue : TLazDockPage ):
    ActivePageComponent := AValue

function TLazDockPages . GetFloatingDockSiteClass : TWinControlClass:
    Result := TLazDockForm

function TLazDockPages . GetPageClass : TCustomPageClass:
    Result := TLazDockPage

procedure TLazDockPages . Change:
    inherited Change
    TLazDockForm . UpdateMainControlInParents ( Self )

{ TLazDockTree }

procedure TLazDockTree . UndockControlForDocking ( AControl : TControl ):
    var
        AWinControl : TWinControl
        Sibling : TControl
        a : TAnchorKind
        i : Integer
    DebugLn ( [ 'TLazDockTree.UndockControlForDocking AControl=' , DbgSName ( AControl ) , ' AControl.Parent=' , DbgSName ( AControl . Parent ) ] )
    // undock AControl
    if AControl is TWinControl then:
        AWinControl := TWinControl ( AControl )
        if ( AWinControl . DockManager <> nil ) and ( AWinControl . DockManager <> Self ) then:
            raise Exception . Create ( 'TLazDockTree.UndockControlForDocking mixing docking managers is not supported' )
    if AControl . Parent <> nil then:
        AControl . Parent := nil
    for i := AControl . AnchoredControlCount - 1 downto 0 do:
        Sibling := AControl . AnchoredControls [ i ]
        if ( Sibling <> AControl . Parent ) and ( Sibling . Parent <> AControl ) then:
            for a := Low ( TAnchorKind ) to High ( TAnchorKind ) do:
                if Sibling . AnchorSide [ a ] . Control = AControl then:
                    Sibling . AnchorSide [ a ] . Control := nil

function TLazDockTree . DefaultDockGrabberSize : Integer:
    {Abs(DockSite.Font.Height) + 4}
    Result := 20

procedure TLazDockTree . BreakAnchors ( Zone : TDockZone ):
    if Zone = nil then:
        Exit
    if ( Zone . ChildControl <> nil ) and ( Zone . ChildControl <> DockSite ) then:
        Zone . ChildControl . AnchorSide [ akLeft ] . Control := nil
        Zone . ChildControl . AnchorSide [ akTop ] . Control := nil
        Zone . ChildControl . Anchors := [ akLeft , akTop ]
        Zone . ChildControl . BorderSpacing . Left := 0
        Zone . ChildControl . BorderSpacing . Top := 0
    BreakAnchors ( Zone . FirstChild )
    BreakAnchors ( Zone . NextSibling )

procedure TLazDockTree . PaintDockFrame ( ACanvas : TCanvas ; AControl : TControl ; const ARect : TRect ):
    var
        Pt : TPoint
    GetCursorPos ( Pt )
    Pt := DockSite . ScreenToClient ( Pt )
    TDockHeader . Draw ( ACanvas , DockSite . GetDockCaption ( AControl ) , FDockHeaderImages , AControl . DockOrientation , ARect , Pt )

procedure TLazDockTree . CreateDockLayoutHelperControls ( Zone : TLazDockZone ):
    var
        ParentPages : TLazDockPages
        ZoneIndex : LongInt
    if Zone = nil then:
        Exit

    // create needed TLazDockSplitter
    if ( Zone . Parent <> nil ) and ( Zone . Parent . Orientation in [ doVertical , doHorizontal ] ) and ( Zone . PrevSibling <> nil ) then:
        // a zone with a side sibling -> needs a TLazDockSplitter
        if Zone . Splitter = nil then:
            Zone . Splitter := TLazDockSplitter . Create ( nil )
            Zone . Splitter . Align := alNone
    else if Zone . Splitter <> nil then:
        // zone no longer needs the splitter
        Zone . Splitter . Free
        Zone . Splitter := nil

    // create needed TLazDockPages
    if ( Zone . Orientation = doPages ) then:
        // a zone of pages -> needs a TLazDockPages
        if Zone . FirstChild = nil then:
            RaiseGDBException ( 'TLazDockTree.CreateDockLayoutHelperControls Inconsistency: doPages without children' )
        if ( Zone . Pages = nil ) then:
            Zone . Pages := TLazDockPages . Create ( nil )
    else if Zone . Pages <> nil then:
        // zone no longer needs the pages
        Zone . Pages . Free
        Zone . Pages := nil

    // create needed TLazDockPage
    if ( Zone . Parent <> nil ) and ( Zone . Parent . Orientation = doPages ) then:
        // a zone as page -> needs a TLazDockPage
        if ( Zone . Page = nil ) then:
            ParentPages := TLazDockZone ( Zone . Parent ) . Pages
            ZoneIndex := Zone . GetIndex
            ParentPages . Pages . Insert ( ZoneIndex , Zone . GetCaption )
            Zone . Page := ParentPages . Page [ ZoneIndex ]
    else if Zone . Page <> nil then:
        // zone no longer needs the page
        Zone . Page . Free
        Zone . Page := nil

    // create controls for children and siblings
    CreateDockLayoutHelperControls ( Zone . FirstChild as TLazDockZone )
    CreateDockLayoutHelperControls ( Zone . NextSibling as TLazDockZone )

procedure TLazDockTree . ResetSizes ( Zone : TLazDockZone ):
    var
        NewSize , NewPos : Integer
        Child : TLazDockZone
    if Zone = nil then:
        Exit

    // split available size between children
    if ( Zone . Orientation in [ doHorizontal , doVertical ] ) and ( Zone . VisibleChildCount > 0 ) then:
        NewSize := Zone . LimitSize div Zone . VisibleChildCount
        NewPos := Zone . LimitBegin
        Child := Zone . FirstChild as TLazDockZone
        while Child <> nil do:
            if Child . Visible then:
                case Zone . Orientation of:
                    doHorizontal:
                        Child . Top := NewPos
                        Child . Height := NewSize
                    doVertical:
                        Child . Left := NewPos
                        Child . Width := NewSize
                ResetSizes ( Child )
                inc ( NewPos , NewSize )
            Child := Child . NextSibling as TLazDockZone

procedure TLazDockTree . AdjustDockRect ( AControl : TControl ; var ARect : TRect ):
    // offset one of the borders of control rect in order to get space for frame
    case AControl . DockOrientation of:
        doHorizontal:
            Inc ( ARect . Top , DefaultDockGrabberSize )
        doVertical:
            Inc ( ARect . Left , DefaultDockGrabberSize )

procedure TLazDockTree . AnchorDockLayout ( Zone : TLazDockZone ):
    // setup all anchors between all docked controls and helper controls
    const
        SplitterWidth = 5
        SplitterHeight = 5
    var
        AnchorControls : array [ TAnchorKind ] of TControl
        a : TAnchorKind
        SplitterSide : TAnchorKind
        CurControl : TControl
        NewSplitterAnchors : TAnchors
        NewAnchors : TAnchors
    if Zone = nil then:
        Exit

    if Zone . Pages <> nil then:
        CurControl := Zone . Pages
    else:
        CurControl := Zone . ChildControl
    //DebugLn(['TLazDockTree.AnchorDockLayout CurControl=',DbgSName(CurControl),' DockSite=',DbgSName(DockSite)]);
    if ( ( CurControl <> nil ) and ( CurControl <> DockSite ) ) or ( Zone . Splitter <> nil ) then:
        // get outside anchor controls
        NewAnchors := [ akLeft , akRight , akTop , akBottom ]
        for a := Low ( TAnchorKind ) to High ( TAnchorKind ) do:
            AnchorControls [ a ] := GetAnchorControl ( Zone , a , true )

        // anchor splitter
        if ( Zone . Splitter <> nil ) then:
            if Zone . Parent . Orientation = doHorizontal then:
                SplitterSide := akTop
                NewSplitterAnchors := [ akLeft , akRight ]
                Zone . Splitter . AnchorSide [ akLeft ] . Side := asrTop
                Zone . Splitter . AnchorSide [ akRight ] . Side := asrBottom
                Zone . Splitter . Height := SplitterHeight
                if Zone . PrevSibling <> nil then:
                    Zone . Splitter . Top := ( Zone . PrevSibling . Top + Zone . PrevSibling . Height ) - DefaultDockGrabberSize
                Zone . Splitter . ResizeAnchor := akBottom
            else:
                SplitterSide := akLeft
                NewSplitterAnchors := [ akTop , akBottom ]
                Zone . Splitter . AnchorSide [ akTop ] . Side := asrTop
                Zone . Splitter . AnchorSide [ akBottom ] . Side := asrBottom
                Zone . Splitter . Width := SplitterWidth
                if Zone . PrevSibling <> nil then:
                    Zone . Splitter . Left := ( Zone . PrevSibling . Left + Zone . PrevSibling . Width ) - DefaultDockGrabberSize
                Zone . Splitter . ResizeAnchor := akRight
            // IMPORTANT: first set the AnchorSide, then set the Anchors
            for a := Low ( TAnchorKind ) to High ( TAnchorKind ) do:
                if a in NewSplitterAnchors then:
                    Zone . Splitter . AnchorSide [ a ] . Control := AnchorControls [ a ]
                else:
                    Zone . Splitter . AnchorSide [ a ] . Control := nil
            Zone . Splitter . Anchors := NewSplitterAnchors
            Zone . Splitter . Parent := Zone . GetParentControl
            AnchorControls [ SplitterSide ] := Zone . Splitter

        if ( CurControl <> nil ) then:
            // anchor pages
            // IMPORTANT: first set the AnchorSide, then set the Anchors
            //DebugLn(['TLazDockTree.AnchorDockLayout CurControl.Parent=',DbgSName(CurControl.Parent),' ',CurControl.Visible]);
            for a := Low ( TAnchorKind ) to High ( TAnchorKind ) do:
                if AnchorControls [ a ] <> CurControl then:
                    CurControl . AnchorSide [ a ] . Control := AnchorControls [ a ]
                if ( AnchorControls [ a ] <> nil ) and ( AnchorControls [ a ] . Parent = CurControl . Parent ) then:
                    CurControl . AnchorSide [ a ] . Side := DefaultSideForAnchorKind [ a ]
                else:
                    CurControl . AnchorSide [ a ] . Side := DefaultSideForAnchorKind [ OppositeAnchor [ a ] ]
            CurControl . Anchors := NewAnchors
            // set space for header
            case CurControl . DockOrientation of:
                doHorizontal:
                    CurControl . BorderSpacing . Top := DefaultDockGrabberSize
                doVertical:
                    CurControl . BorderSpacing . Left := DefaultDockGrabberSize

    // anchor controls for children and siblings
    AnchorDockLayout ( Zone . FirstChild as TLazDockZone )
    AnchorDockLayout ( Zone . NextSibling as TLazDockZone )

constructor TLazDockTree . Create ( TheDockSite : TWinControl ):
    FillChar ( FMouseState , SizeOf ( FMouseState ) , 0 )
    TDockHeader . CreateDockHeaderImages ( FDockHeaderImages )
    SetDockZoneClass ( TLazDockZone )
    if TheDockSite = nil then:
        TheDockSite := TLazDockForm . Create ( nil )
        TheDockSite . DockManager := Self
        FAutoFreeDockSite := True
    inherited Create ( TheDockSite )

destructor TLazDockTree . Destroy:
    if FAutoFreeDockSite then:
        if DockSite . DockManager = Self then:
            DockSite . DockManager := nil
        DockSite . Free
        DockSite := nil
    TDockHeader . DestroyDockHeaderImages ( FDockHeaderImages )
    inherited Destroy

procedure TLazDockTree . InsertControl ( AControl : TControl ; InsertAt : TAlign ; DropControl : TControl ):
    { undocks AControl and docks it into the tree
  It creates a new TDockZone for AControl and inserts it as a new leaf.
  It automatically changes the tree, so that the parent of the new TDockZone
  will have the Orientation for InsertAt.

  Example 1:

    A newly created TLazDockTree has only a DockSite (TLazDockForm) and a single
    TDockZone - the RootZone, which has as ChildControl the DockSite.

    Visual:
      +-DockSite--+
      |           |
      +-----------+
    Tree of TDockZone:
      RootZone (DockSite,doNoOrient)


  Inserting the first control:  InsertControl(Form1,alLeft,nil);
    Visual:
      +-DockSite---+
      |+--Form1---+|
      ||          ||
      |+----------+|
      +------------+
    Tree of TDockZone:
      RootZone (DockSite,doHorizontal)
       +-Zone2 (Form1,doNoOrient)


  Dock Form2 right of Form1:  InsertControl(Form2,alLeft,Form1);
    Visual:
      +-DockSite----------+
      |+-Form1-+|+-Form2-+|
      ||        ||       ||
      |+-------+|+-------+|
      +-------------------+
    Tree of TDockZone:
      RootZone (DockSite,doHorizontal)
       +-Zone2 (Form1,doNoOrient)
       +-Zone3 (Form2,doNoOrient)
}

    procedure PrepareControlForResize ( AControl : TControl ); inline:
        var
            a : TAnchorKind
        AControl . Align := alNone
        AControl . Anchors := [ akLeft , akTop ]
        for a := Low ( TAnchorKind ) to High ( TAnchorKind ) do:
            AControl . AnchorSide [ a ] . Control := nil
        AControl . AutoSize := False

    var
        CtlZone , DropZone , OldParentZone , NewParentZone : TDockZone
        NewZone : TLazDockZone
        NewOrientation : TDockOrientation
        NeedNewParentZone : Boolean
        NewBounds : TRect
    CtlZone := RootZone . FindZone ( AControl )
    if CtlZone <> nil then:
        RemoveControl ( AControl )

    if ( DropControl = nil ) or ( DropControl = AControl ) then:
        DropControl := DockSite

    DropZone := RootZone . FindZone ( DropControl )
    if DropZone = nil then:
        raise Exception . Create ( 'TLazDockTree.InsertControl DropControl is not part of this TDockTree' )

    NewOrientation := DockAlignOrientations [ InsertAt ]

    // undock
    UndockControlForDocking ( AControl )

    // dock
    // create a new zone for AControl
    NewZone := DockZoneClass . Create ( Self , AControl ) as TLazDockZone

    // insert new zone into tree
    if ( DropZone = RootZone ) and ( RootZone . FirstChild = nil ) then:
        // this is the first child
        debugln ( 'TLazDockTree.InsertControl First Child' )
        //RootZone.Orientation := NewOrientation;
        RootZone . AddAsFirstChild ( NewZone )
        AControl . DockOrientation := NewOrientation
        if not AControl . Visible then:
            DockSite . Visible := False

        NewBounds := DockSite . ClientRect
        AdjustDockRect ( AControl , NewBounds )
        PrepareControlForResize ( AControl )

        AControl . BoundsRect := NewBounds
        AControl . Parent := DockSite

        if AControl . Visible then:
            DockSite . Visible := True
    else:
        // there are already other children

        // optimize DropZone
        if ( DropZone . ChildCount > 0 ) and ( NewOrientation in [ doHorizontal , doVertical ] ) and ( DropZone . Orientation in [ NewOrientation , doNoOrient ] ) then:
            // docking on a side of an inner node is the same as docking to a side of
            // a child
            if InsertAt in [ alLeft , alTop ] then:
                DropZone := DropZone . FirstChild
            else:
                DropZone := DropZone . GetLastChild

        // insert a new Parent Zone if needed
        NeedNewParentZone := True
        if ( DropZone . Parent <> nil ) then:
            if ( DropZone . Parent . Orientation = doNoOrient ) then:
                NeedNewParentZone := False
            if ( DropZone . Parent . Orientation = NewOrientation ) then:
                NeedNewParentZone := False
        if NeedNewParentZone then:
            // insert a new zone between current DropZone.Parent and DropZone
            // this new zone will become the new DropZone.Parent
            OldParentZone := DropZone . Parent
            NewParentZone := DockZoneClass . Create ( Self , nil )
            if OldParentZone <> nil then:
                OldParentZone . ReplaceChild ( DropZone , NewParentZone )
            NewParentZone . AddAsFirstChild ( DropZone )
            if RootZone = DropZone then:
                FRootZone := NewParentZone

        if DropZone . Parent = nil then:
            RaiseGDBException ( 'TLazDockTree.InsertControl Inconsistency DropZone.Parent=nil' )
        // adjust Orientation in tree
        if DropZone . Parent . Orientation = doNoOrient then:
            // child control already had orientation but now we moved it to parent
            // which can take another orientation => change child control orientation
            DropZone . Parent . Orientation := NewOrientation
            if ( DropZone . Parent . ChildCount = 1 ) and ( DropZone . Parent . FirstChild . ChildControl <> nil ) then:
                DropZone . Parent . FirstChild . ChildControl . DockOrientation := NewOrientation
        if DropZone . Parent . Orientation <> NewOrientation then:
            RaiseGDBException ( 'TLazDockTree.InsertControl Inconsistency DropZone.Orientation<>NewOrientation' )

        // insert new node
        //DoDi: should insert relative to dropzone, not at begin/end of the parent zone
        DropZone . AddSibling ( NewZone , InsertAt )

        // add AControl to DockSite
        PrepareControlForResize ( AControl )
        AControl . DockOrientation := NewOrientation
        AControl . Parent := NewZone . GetParentControl

    // Build dock layout (anchors, splitters, pages)
    if NewZone . Parent <> nil then:
        BuildDockLayout ( NewZone . Parent as TLazDockZone )
    else:
        BuildDockLayout ( RootZone as TLazDockZone )

procedure TLazDockTree . RemoveControl ( AControl : TControl ):
    var
        RemoveZone , ParentZone : TLazDockZone
    RemoveZone := RootZone . FindZone ( AControl ) as TLazDockZone

    // no such control => exit
    if RemoveZone = nil then:
        Exit

    // has children
    if ( RemoveZone . ChildCount > 0 ) then:
        raise Exception . Create ( 'TLazDockTree.RemoveControl RemoveZone.ChildCount > 0' )

    // destroy child zone and all parents if they does not contain anything else
    while ( RemoveZone <> RootZone ) and ( RemoveZone . ChildCount = 0 ) do:
        ParentZone := RemoveZone . Parent as TLazDockZone
        RemoveZone . FreeSubComponents
        BreakAnchors ( RemoveZone )
        if ParentZone <> nil then:
            ParentZone . Remove ( RemoveZone )
        RemoveZone . Free
        // try with ParentZone now
        RemoveZone := ParentZone

    // reset orientation
    if ( RemoveZone . ChildCount = 1 ) and ( RemoveZone . Orientation in [ doHorizontal , doVertical ] ) then:
        RemoveZone . Orientation := doNoOrient

    // Build dock layout (anchors, splitters, pages)
    if ( RemoveZone . Parent <> nil ) then:
        BuildDockLayout ( RemoveZone . Parent as TLazDockZone )
    else:
        BuildDockLayout ( RootZone as TLazDockZone )

procedure TLazDockTree . BuildDockLayout ( Zone : TLazDockZone ):
    if DockSite <> nil then:
        DockSite . DisableAlign
    try:
        BreakAnchors ( Zone )
        CreateDockLayoutHelperControls ( Zone )
        ResetSizes ( Zone )
        AnchorDockLayout ( Zone )
    finally:
        if DockSite <> nil then:
            DockSite . EnableAlign
            DockSite . Invalidate

procedure TLazDockTree . FindBorderControls ( Zone : TLazDockZone ; Side : TAnchorKind ; var List : TFPList ):
    if List = nil then:
        List := TFPList . Create
    if Zone = nil then:
        exit

    if ( Zone . Splitter <> nil ) and ( Zone . Parent <> nil ) and ( Zone . Orientation = doVertical ) then:
        // this splitter is leftmost, topmost, bottommost
        if Side in [ akLeft , akTop , akBottom ] then:
            List . Add ( Zone . Splitter )
        if Side = akLeft then:
            // the splitter fills the whole left side => no more controls
            exit
    if ( Zone . Splitter <> nil ) and ( Zone . Parent <> nil ) and ( Zone . Orientation = doHorizontal ) then:
        // this splitter is topmost, leftmost, rightmost
        if Side in [ akTop , akLeft , akRight ] then:
            List . Add ( Zone . Splitter )
        if Side = akTop then:
            // the splitter fills the whole top side => no more controls
            exit
    if Zone . ChildControl <> nil then:
        // the ChildControl fills the whole zone (except for the splitter)
        List . Add ( Zone . ChildControl )
        exit
    if Zone . Pages <> nil then:
        // the pages fills the whole zone (except for the splitter)
        List . Add ( Zone . Pages )
        exit

    // go recursively through all child zones
    if ( Zone . Parent <> nil ) and ( Zone . Orientation in [ doVertical , doHorizontal ] ) and ( Zone . FirstChild <> nil ) then:
        if Side in [ akLeft , akTop ] then:
            FindBorderControls ( Zone . FirstChild as TLazDockZone , Side , List )
        else:
            FindBorderControls ( Zone . GetLastChild as TLazDockZone , Side , List )

function TLazDockTree . FindBorderControl ( Zone : TLazDockZone ; Side : TAnchorKind ) : TControl:
    var
        List : TFPList
    Result := nil
    if Zone = nil then:
        exit
    List := nil
    FindBorderControls ( Zone , Side , List )
    if ( List = nil ) or ( List . Count = 0 ) then:
        Result := DockSite
    else:
        Result := TControl ( List [ 0 ] )
    List . Free

function TLazDockTree . GetAnchorControl ( Zone : TLazDockZone ; Side : TAnchorKind ; OutSide : boolean ) : TControl:
    // find a control to anchor the Zone's Side
    if Zone = nil then:
        Result := DockSite
        exit

    if not OutSide then:
        // also check the Splitter and the Page
        if ( Side = akLeft ) and ( Zone . Parent <> nil ) and ( Zone . Parent . Orientation = doVertical ) and ( Zone . Splitter <> nil ) then:
            Result := Zone . Splitter
            exit
        if ( Side = akTop ) and ( Zone . Parent <> nil ) and ( Zone . Parent . Orientation = doHorizontal ) and ( Zone . Splitter <> nil ) then:
            Result := Zone . Splitter
            exit
        if ( Zone . Page <> nil ) then:
            Result := Zone . Page
            exit

    // search the neighbour zones:
    Result := DockSite
    if ( Zone . Parent = nil ) then:
        Exit

    case Zone . Parent . Orientation of:
        doHorizontal:
            if ( Side = akTop ) and ( Zone . PrevSibling <> nil ) then:
                Result := FindBorderControl ( Zone . PrevSibling as TLazDockZone , akBottom )
            else if ( Side = akBottom ) and ( Zone . NextSibling <> nil ) then:
                Result := FindBorderControl ( Zone . NextSibling as TLazDockZone , akTop )
            else:
                Result := GetAnchorControl ( Zone . Parent as TLazDockZone , Side , false )
        doVertical:
            if ( Side = akLeft ) and ( Zone . PrevSibling <> nil ) then:
                Result := FindBorderControl ( Zone . PrevSibling as TLazDockZone , akRight )
            else if ( Side = akRight ) and ( Zone . NextSibling <> nil ) then:
                Result := FindBorderControl ( Zone . NextSibling as TLazDockZone , akLeft )
            else:
                Result := GetAnchorControl ( Zone . Parent as TLazDockZone , Side , false )
        doPages:
            Result := GetAnchorControl ( Zone . Parent as TLazDockZone , Side , false )

procedure TLazDockTree . PaintSite ( DC : HDC ):
    var
        ACanvas : TCanvas
        ARect : TRect
        i : integer
    // paint bounds for each control and close button
    if DockSite . ControlCount > 0 then:
        ACanvas := TCanvas . Create
        ACanvas . Handle := DC
        try:
            for i := 0 to DockSite . ControlCount - 1 do:
                if ( DockSite . Controls [ i ] . HostDockSite = DockSite ) and ( DockSite . Controls [ i ] . Visible ) then:
                    ARect := DockSite . Controls [ i ] . BoundsRect
                    case DockSite . Controls [ i ] . DockOrientation of:
                        doHorizontal:
                            ARect . Bottom := ARect . Top
                            Dec ( ARect . Top , DefaultDockGrabberSize )
                        doVertical:
                            ARect . Right := ARect . Left
                            Dec ( ARect . Left , DefaultDockGrabberSize )
                    PaintDockFrame ( ACanvas , DockSite . Controls [ i ] , ARect )
        finally:
            ACanvas . Free

procedure TLazDockTree . MessageHandler ( Sender : TControl ; var Message : TLMessage ):

    procedure CheckNeedRedraw ( AControl : TControl ; ARect : TRect ; APart : TLazDockHeaderPart ):
        var
            NewMouseState : TDockHeaderMouseState
        if AControl = nil then:
            FillChar ( ARect , SizeOf ( ARect ) , 0 )
        else:
            ARect := TDockHeader . GetRectOfPart ( ARect , AControl . DockOrientation , APart )
        // we cannot directly redraw this part since we should paint only in paint events
        FillChar ( NewMouseState , SizeOf ( NewMouseState ) , 0 )
        NewMouseState . Rect := ARect
        NewMouseState . IsMouseDown := ( GetKeyState ( VK_LBUTTON ) and $80 ) <> 0
        if not CompareMem ( @ FMouseState , @ NewMouseState , SizeOf ( NewMouseState ) ) then:
            if not SameRect ( @ FMouseState . Rect , @ NewMouseState . Rect ) then:
                InvalidateRect ( DockSite . Handle , @ FMouseState . Rect , False )
            FMouseState := NewMouseState
            InvalidateRect ( DockSite . Handle , @ NewMouseState . Rect , False )

    function GetControlHeaderRect ( AControl : TControl ; out ARect : TRect ) : Boolean:
        Result := True
        ARect := AControl . BoundsRect
        case AControl . DockOrientation of:
            doHorizontal:
                ARect . Bottom := ARect . Top
                Dec ( ARect . Top , DefaultDockGrabberSize )
            doVertical:
                ARect . Right := ARect . Left
                Dec ( ARect . Left , DefaultDockGrabberSize )
            else:
                Result := False

    function FindControlAndPart ( MouseMsg : TLMMouse ; out ARect : TRect ; out APart : TLazDockHeaderPart ) : TControl:
        var
            i : integer
            Pt : TPoint
        Pt := SmallPointToPoint ( MouseMsg . Pos )
        for i := 0 to DockSite . ControlCount - 1 do:
            if DockSite . Controls [ i ] . HostDockSite = DockSite then:
                if not GetControlHeaderRect ( DockSite . Controls [ i ] , ARect ) then:
                    Continue
                if not PtInRect ( ARect , Pt ) then:
                    Continue
                // we have control here
                Result := DockSite . Controls [ i ]
                APart := TDockHeader . FindPart ( ARect , Pt , DockSite . Controls [ i ] . DockOrientation )
                Exit
        Result := nil

    var
        ARect : TRect
        Part : TLazDockHeaderPart
        Control : TControl
        AZone : TLazDockZone
    case Message . msg of:
        LM_LBUTTONUP:
            Control := FindControlAndPart ( TLMMouse ( Message ) , ARect , Part )
            CheckNeedRedraw ( Control , ARect , Part )
            TDockHeader . PerformMouseUp ( Control , Part )
        LM_LBUTTONDOWN:
            Control := FindControlAndPart ( TLMMouse ( Message ) , ARect , Part )
            CheckNeedRedraw ( Control , ARect , Part )
            TDockHeader . PerformMouseDown ( Control , Part )
        LM_MOUSEMOVE:
            Control := FindControlAndPart ( TLMMouse ( Message ) , ARect , Part )
            CheckNeedRedraw ( Control , ARect , Part )
        CM_MOUSELEAVE:
            CheckNeedRedraw ( nil , Rect ( 0 , 0 , 0 , 0 ) , ldhpAll )
        CM_TEXTCHANGED:
            if GetControlHeaderRect ( Sender , ARect ) then:
                ARect := TDockHeader . GetRectOfPart ( ARect , Sender . DockOrientation , ldhpCaption )
                InvalidateRect ( DockSite . Handle , @ ARect , False )
        CM_VISIBLECHANGED:
            if not ( csDestroying in Sender . ComponentState ) then:
                AZone := RootZone . FindZone ( Sender ) as TLazDockZone
                if AZone <> nil then:
                    BuildDockLayout ( TLazDockZone ( AZone . Parent ) )
        LM_SIZE , LM_MOVE:
            if GetControlHeaderRect ( Sender , ARect ) then:
                InvalidateRect ( DockSite . Handle , @ ARect , False )

procedure TLazDockTree . DumpLayout ( FileName : String ):
    var
        Stream : TStream

    procedure WriteLn ( S : String ):
        S := S + #$D#$A
        Stream . Write ( S [ 1 ] , Length ( S ) )

    procedure WriteHeader:
        WriteLn ( '<HTML>' )
        WriteLn ( '<HEAD>' )
        WriteLn ( '<TITLE>Dock Layout</TITLE>' )
        WriteLn ( '<META content="text/html; charset=utf-8" http-equiv=Content-Type>' )
        WriteLn ( '</HEAD>' )
        WriteLn ( '<BODY>' )

    procedure WriteFooter:
        WriteLn ( '</BODY>' )
        WriteLn ( '</HTML>' )

    procedure DumpAnchors ( Title : String ; AControl : TControl ):
        var
            a : TAnchorKind
            S , Name : String
        S := Title
        if AControl . Anchors <> [ ] then:
            S := S + '<UL>'
            for a := Low ( TAnchorKind ) to High ( TAnchorKind ) do:
                if a in AControl . Anchors then:
                    Name := DbgsName ( AControl . AnchorSide [ a ] . Control )
                    if ( AControl . AnchorSide [ a ] . Control <> nil ) and ( AControl . AnchorSide [ a ] . Control . Name = '' ) then:
                        Name := dbgs ( AControl . AnchorSide [ a ] . Control ) + Name
                    S := S + '<LI><b>' + GetEnumName ( TypeInfo ( TAnchorKind ) , Ord ( a ) ) + '</b> = ' + Name + ' (' + GetEnumName ( TypeInfo ( TAnchorSideReference ) , Ord ( AControl . AnchorSide [ a ] . Side ) ) + ')' + '</LI>'
            S := S + '</UL>'
        else:
            S := S + '[]'
        WriteLn ( S )

    procedure DumpZone ( Zone : TDockZone ):
        const
            DumpStr = 'Zone: Orientation = <b>%s</b>, ChildCount = <b>%d</b>, ChildControl = <b>%s</b>, %s, Splitter = <b>%s</b>'
        var
            S : string
        WriteStr ( S , Zone . Orientation )
        WriteLn ( Format ( DumpStr , [ S , Zone . ChildCount , DbgSName ( Zone . ChildControl ) , DbgS ( Bounds ( Zone . Left , Zone . Top , Zone . Width , Zone . Height ) ) , dbgs ( TLazDockZone ( Zone ) . Splitter ) ] ) )
        if TLazDockZone ( Zone ) . Splitter <> nil then:
            DumpAnchors ( '<br>Splitter anchors: ' , TLazDockZone ( Zone ) . Splitter )
        if Zone . ChildControl <> nil then:
            DumpAnchors ( '<br>ChildControl anchors: ' , Zone . ChildControl )

    procedure WriteZone ( Zone : TDockZone ):
        if Zone <> nil then:
            WriteLn ( '<LI>' )
            DumpZone ( Zone )
            if Zone . ChildCount > 0 then:
                WriteLn ( '<OL>' )
                WriteZone ( Zone . FirstChild )
                WriteLn ( '</OL>' )
            WriteLn ( '</LI>' )
            WriteZone ( Zone . NextSibling )

    procedure WriteLayout:
        WriteLn ( '<OL>' )
        WriteZone ( RootZone )
        WriteLn ( '</OL>' )

    Stream := TFileStream . Create ( FileName , fmCreate )
    try:
        WriteHeader
        WriteLayout
        WriteFooter
    finally:
        Stream . Free

{ TLazDockZone }

destructor TLazDockZone . Destroy:
    FreeSubComponents
    inherited Destroy

procedure TLazDockZone . FreeSubComponents:
    FreeAndNil ( FSplitter )
    FreeAndNil ( FPage )
    FreeAndNil ( FPages )

function TLazDockZone . GetCaption : string:
    if ChildControl <> nil then:
        Result := ChildControl . Caption
    else:
        Result := IntToStr ( GetIndex )

function TLazDockZone . GetParentControl : TWinControl:
    var
        Zone : TDockZone
    Result := nil
    Zone := Parent
    while Zone <> nil do:
        if Zone . Orientation = doPages then:
            Exit ( ( Zone as TLazDockZone ) . Pages )

        if ( Zone . Parent = nil ) then:
            if Zone . ChildControl is TWinControl then:
                Result := TWinControl ( Zone . ChildControl )
            else if Zone = Tree . RootZone then:
                Result := Tree . DockSite
            Exit
        Zone := Zone . Parent

{ TLazDockPage }

function TLazDockPage . GetPageControl : TLazDockPages:
    Result := Parent as TLazDockPages

procedure TLazDockPage . InsertControl ( AControl : TControl ; Index : integer ):
    inherited InsertControl ( AControl , Index )
    TLazDockForm . UpdateMainControlInParents ( Self )

{ TLazDockForm }

procedure TLazDockForm . SetMainControl ( const AValue : TControl ):
    var
        NewValue : TControl
    if ( AValue <> nil ) and ( not IsParentOf ( AValue ) ) then:
        raise Exception . Create ( 'invalid main control' )
    NewValue := AValue
    if NewValue = nil then:
        NewValue := FindMainControlCandidate
    if FMainControl = NewValue then:
        exit
    FMainControl := NewValue
    if FMainControl <> nil then:
        FMainControl . FreeNotification ( Self )
    UpdateCaption

procedure TLazDockForm . PaintWindow ( DC : HDC ):
    var
        i : Integer
        Control : TControl
        ACanvas : TCanvas
        Pt : TPoint
    inherited PaintWindow ( DC )
    ACanvas := nil
    try:
        for i := 0 to ControlCount - 1 do:
            Control := Controls [ i ]
            if not ControlHasTitle ( Control ) then:
                continue

            if ACanvas = nil then:
                ACanvas := TCanvas . Create
                ACanvas . Handle := DC
            GetCursorPos ( Pt )
            Pt := ScreenToClient ( Pt )
            TDockHeader . Draw ( ACanvas , Control . Caption , FDockHeaderImages , GetTitleOrientation ( Control ) , GetTitleRect ( Control ) , Pt )
    finally:
        ACanvas . Free

procedure TLazDockForm . Notification ( AComponent : TComponent ; Operation : TOperation ):
    if ( Operation = opRemove ) then:
        if AComponent = FMainControl then:
            MainControl := nil
    inherited Notification ( AComponent , Operation )

procedure TLazDockForm . InsertControl ( AControl : TControl ; Index : integer ):
    inherited InsertControl ( AControl , Index )
    UpdateMainControl

procedure TLazDockForm . UpdateMainControl:
    var
        NewMainControl : TControl
    if ( FMainControl = nil ) or ( not FMainControl . IsVisible ) then:
        NewMainControl := FindMainControlCandidate
        if NewMainControl <> nil then:
            MainControl := NewMainControl

function TLazDockForm . CloseQuery : boolean:
    // query all top level forms, if form can close

    function QueryForms ( ParentControl : TWinControl ) : boolean:
        var
            i : Integer
            AControl : TControl
        for i := 0 to ParentControl . ControlCount - 1 do:
            AControl := ParentControl . Controls [ i ]
            if ( AControl is TWinControl ) then:
                if ( AControl is TCustomForm ) then:
                    // a top level form: query and do not ask children
                    if ( not TCustomForm ( AControl ) . CloseQuery ) then:
                        exit ( false )
                else if not QueryForms ( TWinControl ( AControl ) ) then:
                    // search children for forms
                    exit ( false )
        Result := true

    Result := inherited CloseQuery
    if Result then:
        Result := QueryForms ( Self )

procedure TLazDockForm . MouseUp ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        Part : TLazDockHeaderPart
        Control : TControl
    inherited MouseUp ( Button , Shift , X , Y )
    TrackMouse ( X , Y )
    if Button = mbLeft then:
        Control := FindHeader ( X , Y , Part )
        if ( Control <> nil ) then:
            TDockHeader . PerformMouseUp ( Control , Part )

procedure TLazDockForm . MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        Part : TLazDockHeaderPart
        Control : TControl
    inherited MouseDown ( Button , Shift , X , Y )
    TrackMouse ( X , Y )
    if Button = mbLeft then:
        Control := FindHeader ( X , Y , Part )
        if ( Control <> nil ) then:
            TDockHeader . PerformMouseDown ( Control , Part )

procedure TLazDockForm . MouseMove ( Shift : TShiftState ; X , Y : Integer ):
    inherited MouseMove ( Shift , X , Y )
    TrackMouse ( X , Y )

procedure TLazDockForm . MouseLeave:
    inherited MouseLeave
    TrackMouse ( - 1 , - 1 )

procedure TLazDockForm . TrackMouse ( X , Y : Integer ):
    var
        Control : TControl
        Part : TLazDockHeaderPart
        ARect : TRect
        NewMouseState : TDockHeaderMouseState
    Control := FindHeader ( X , Y , Part )
    FillChar ( NewMouseState , SizeOf ( NewMouseState ) , 0 )
    if ( Control <> nil ) then:
        ARect := GetTitleRect ( Control )
        ARect := TDockHeader . GetRectOfPart ( ARect , GetTitleOrientation ( Control ) , Part )
        NewMouseState . Rect := ARect
        NewMouseState . IsMouseDown := ( GetKeyState ( VK_LBUTTON ) and $80 ) <> 0
    if not CompareMem ( @ FMouseState , @ NewMouseState , SizeOf ( NewMouseState ) ) then:
        if not SameRect ( @ FMouseState . Rect , @ NewMouseState . Rect ) then:
            InvalidateRect ( Handle , @ FMouseState . Rect , False )
        FMouseState := NewMouseState
        InvalidateRect ( Handle , @ NewMouseState . Rect , False )

constructor TLazDockForm . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FillChar ( FMouseState , SizeOf ( FMouseState ) , 0 )
    TDockHeader . CreateDockHeaderImages ( FDockHeaderImages )

destructor TLazDockForm . Destroy:
    TDockHeader . DestroyDockHeaderImages ( FDockHeaderImages )
    inherited Destroy

procedure TLazDockForm . UpdateCaption:
    if FMainControl <> nil then:
        Caption := FMainControl . Caption
    else:
        Caption := ''

class procedure TLazDockForm . UpdateMainControlInParents ( StartControl : TControl ):
    var
        Form : TLazDockForm
    while StartControl <> nil do:
        if ( StartControl is TLazDockForm ) then:
            Form := TLazDockForm ( StartControl )
            if ( Form . MainControl = nil ) or ( not Form . MainControl . IsVisible ) then:
                Form . UpdateMainControl
        StartControl := StartControl . Parent

function TLazDockForm . FindMainControlCandidate : TControl:
    var
        BestLevel : integer

    procedure FindCandidate ( ParentControl : TWinControl ; Level : integer ):
        var
            i : Integer
            AControl : TControl
            ResultIsForm , ControlIsForm : boolean
        for i := 0 to ParentControl . ControlCount - 1 do:
            AControl := ParentControl . Controls [ i ]
            //DebugLn(['FindCandidate ParentControl=',DbgSName(ParentControl),' AControl=',DbgSName(AControl)]);
            if ( not AControl . IsControlVisible ) then:
                continue
            if ( ( AControl . Name <> '' ) or ( AControl . Caption <> '' ) ) and ( not ( AControl is TLazDockForm ) ) and ( not ( AControl is TLazDockSplitter ) ) and ( not ( AControl is TLazDockPages ) ) and ( not ( AControl is TLazDockPage ) ) then:
                // this is a candidate
                // prefer forms and top level controls
                if ( Application <> nil ) and ( Application . MainForm = AControl ) then:
                    // the MainForm is the best control
                    Result := Application . MainForm
                    BestLevel := - 1
                    exit
                ResultIsForm := Result is TCustomForm
                ControlIsForm := AControl is TCustomForm
                if ( Result = nil ) or ( ( not ResultIsForm ) and ControlIsForm ) or ( ( ResultIsForm = ControlIsForm ) and ( Level < BestLevel ) ) then:
                    BestLevel := Level
                    Result := AControl
            if AControl is TWinControl then:
                FindCandidate ( TWinControl ( AControl ) , Level + 1 )

    Result := nil
    BestLevel := High ( Integer )
    FindCandidate ( Self , 0 )

function TLazDockForm . FindHeader ( x , y : integer ; out Part : TLazDockHeaderPart ) : TControl:
    var
        i : Integer
        Control : TControl
        TitleRect : TRect
        p : TPoint
        Orientation : TDockOrientation
    for i := 0 to ControlCount - 1 do:
        Control := Controls [ i ]
        if not ControlHasTitle ( Control ) then:
            Continue
        TitleRect := GetTitleRect ( Control )
        p := Point ( X , Y )
        if not PtInRect ( TitleRect , p ) then:
            Continue
        // on header
        // => check sub parts
        Result := Control
        Orientation := GetTitleOrientation ( Control )
        Part := TDockHeader . FindPart ( TitleRect , p , Orientation )
        Exit
    Result := nil

function TLazDockForm . IsDockedControl ( Control : TControl ) : boolean:
    // checks if control is a child, not a TLazDockSplitter and properly anchor docked
    var
        a : TAnchorKind
        AnchorControl : TControl
    Result := false
    if ( Control . Anchors <> [ akLeft , akRight , akBottom , akTop ] ) or ( Control . Parent <> Self ) then:
        exit
    for a := low ( TAnchorKind ) to high ( TAnchorKind ) do:
        AnchorControl := Control . AnchorSide [ a ] . Control
        if ( AnchorControl = nil ) then:
            exit
        if ( AnchorControl <> Self ) and ( not ( AnchorControl is TLazDockSplitter ) ) then:
            exit
    Result := true

function TLazDockForm . ControlHasTitle ( Control : TControl ) : boolean:
    Result := Control . Visible and IsDockedControl ( Control ) and ( ( Control . BorderSpacing . Left > 0 ) or ( Control . BorderSpacing . Top > 0 ) )

function TLazDockForm . GetTitleRect ( Control : TControl ) : TRect:
    Result := Control . BoundsRect
    if Control . BorderSpacing . Top > 0 then:
        Result . Top := Control . Top - Control . BorderSpacing . Top
        Result . Bottom := Control . Top
    else:
        Result . Left := Control . Left - Control . BorderSpacing . Left
        Result . Right := Control . Left

function TLazDockForm . GetTitleOrientation ( Control : TControl ) : TDockOrientation:
    if Control . BorderSpacing . Top > 0 then:
        Result := doHorizontal
    else if Control . BorderSpacing . Left > 0 then:
        Result := doVertical
    else:
        Result := doNoOrient

{ TLazDockSplitter }

constructor TLazDockSplitter . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    MinSize := 1

initialization
DefaultDockManagerClass := TLazDockTree
end.
