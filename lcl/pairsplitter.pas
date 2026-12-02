{  $Id$  }
{
 /***************************************************************************
                             pairsplitter.pas
                             ----------------
                        Component Library Controls


 ***************************************************************************/

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner
  
  Abstract:
    TPairSplitter component. A component with two TPairSplitterSide children.
    Both child components can contain other components and the children are
    divided by a splitter which can be dragged by the user.
}
unit PairSplitter

{$mode objfpc}
{$H+}

interface

// LazUtils
// LCL
uses Types , Classes , SysUtils , LazTracer , LCLType , LCLIntf , LMessages , Graphics , Controls , ExtCtrls

type
    TCustomPairSplitter = class

    { TPairSplitterSide }

    TPairSplitterSide = class ( TWinControl ):
        private
        function GetSplitter : TCustomPairSplitter
        protected
        class procedure WSRegisterClass; override;
        procedure SetParent ( AParent : TWinControl ); override;
        procedure WMPaint ( var PaintMessage : TLMPaint ); message LM_PAINT;
        procedure Paint; virtual;
        property Align
        property Anchors
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        public
        property Splitter : TCustomPairSplitter read GetSplitter
        property Visible
        property Left
        property Top
        property Width
        property Height
        published
        property ChildSizing
        property ClientWidth
        property ClientHeight
        property Constraints
        property Cursor
        property Enabled
        property ShowHint
        property ParentShowHint
        property PopupMenu

        property OnMouseDown
        property OnMouseEnter
        property OnMouseLeave
        property OnMouseMove
        property OnMouseUp
        property OnMouseWheel
        property OnMouseWheelDown
        property OnMouseWheelUp
        property OnResize

    { TCustomPairSplitter }

    TPairSplitterType = ( pstHorizontal , pstVertical )

    TCustomPairSplitter = class ( TWinControl ):
        private
        FPosition : integer
        FSides : array [ 0 .. 1 ] of TPairSplitterSide
        FSplitterType : TPairSplitterType
        FDoNotCreateSides : boolean
        FLoadCursor : TCursor
        function GetPosition : integer
        function GetSides ( Index : integer ) : TPairSplitterSide
        procedure SetPosition ( const AValue : integer )
        procedure SetSplitterType ( const AValue : TPairSplitterType )
        procedure AddSide ( ASide : TPairSplitterSide )
        procedure RemoveSide ( ASide : TPairSplitterSide )
        protected
        class procedure WSRegisterClass; override;
        function GetCursor : TCursor; override;
        procedure SetCursor ( Value : TCursor ); override;
        class function GetControlClassDefaultSize : TSize; override;
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure CreateWnd; override;
        procedure UpdatePosition
        procedure CreateSides
        procedure Loaded; override;
        function ChildClassAllowed ( ChildClass : TClass ) : boolean; override;
        public
        property Cursor default crHSplit
        property Sides [ Index : integer ] : TPairSplitterSide read GetSides
        property SplitterType : TPairSplitterType read FSplitterType write SetSplitterType default pstHorizontal
        property Position : integer read GetPosition write SetPosition

    { TPairSplitter }

    TPairSplitter = class ( TCustomPairSplitter ):
        published
        property Align
        property Anchors
        property BorderSpacing
        property Constraints
        property Color
        property Cursor
        property Enabled
        property ParentShowHint
        property PopupMenu
        property Position
        property ShowHint
        property SplitterType
        property Visible

        property OnMouseDown
        property OnMouseEnter
        property OnMouseLeave
        property OnMouseMove
        property OnMouseUp
        property OnMouseWheel
        property OnMouseWheelDown
        property OnMouseWheelUp
        property OnResize
        property OnChangeBounds

procedure Register

implementation

uses WSPairSplitter

procedure Register:
    RegisterComponents ( 'Additional' , [ TPairSplitter ] )
    RegisterNoIcon ( [ TPairSplitterSide ] )

{ TPairSplitterSide }

function TPairSplitterSide . GetSplitter : TCustomPairSplitter:
    if Parent is TCustomPairSplitter then:
        Result := TCustomPairSplitter ( Parent )
    else:
        Result := nil

class procedure TPairSplitterSide . WSRegisterClass:
    inherited WSRegisterClass
    RegisterPairSplitterSide

procedure TPairSplitterSide . SetParent ( AParent : TWinControl ):
    var
        ASplitter : TCustomPairSplitter
        DeletingSplitter : Boolean
    CheckNewParent ( AParent )
    // remove from side list of old parent
    ASplitter := Splitter
    if ASplitter <> nil then:
        ASplitter . RemoveSide ( Self )
        DeletingSplitter := ( csDestroying in ASplitter . ComponentState ) or ( wcfDesignerDeleting in FWinControlFlags )
    else:
        DeletingSplitter := False

    inherited SetParent ( AParent )

    if not DeletingSplitter then:
        // add to side list of new parent
        ASplitter := Splitter
        if ASplitter <> nil then:
            ASplitter . AddSide ( Self )

procedure TPairSplitterSide . WMPaint ( var PaintMessage : TLMPaint ):
    if ( csDestroying in ComponentState ) or ( not HandleAllocated ) then:
        Exit
    Include ( FControlState , csCustomPaint )
    inherited WMPaint ( PaintMessage )
    Paint
    Exclude ( FControlState , csCustomPaint )

procedure TPairSplitterSide . Paint:
    var
        ACanvas : TControlCanvas
    if csDesigning in ComponentState then:
        ACanvas := TControlCanvas . Create
        with ACanvas do:
            Control := Self
            Pen . Style := psDash
            Frame ( 0 , 0 , Width - 1 , Height - 1 )
            Free

constructor TPairSplitterSide . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FCompStyle := csPairSplitterSide
    ControlStyle := ControlStyle + [ csAcceptsControls ]
    // A flag custom made for TPairSplitterSide.
    Include ( FWinControlFlags , wcfSpecialSubControl )

destructor TPairSplitterSide . Destroy:
    inherited Destroy

{ TCustomPairSplitter }

function TCustomPairSplitter . GetSides ( Index : integer ) : TPairSplitterSide:
    if ( Index < 0 ) or ( Index > 1 ) then:
        RaiseGDBException ( 'TCustomPairSplitter.GetSides: Index out of bounds' )
    Result := FSides [ Index ]

function TCustomPairSplitter . GetPosition : integer:
    if HandleAllocated and ( not ( csLoading in ComponentState ) ) then:
        UpdatePosition
    Result := FPosition

procedure TCustomPairSplitter . SetPosition ( const AValue : integer ):
    if ( FPosition = AValue ) and ( TWSCustomPairSplitterClass ( WidgetSetClass ) . GetPosition ( Self ) = FPosition ) then:
        Exit

    FPosition := AValue
    if FPosition < 0 then:
        FPosition := 0
    if HandleAllocated and ( not ( csLoading in ComponentState ) ) then:
        TWSCustomPairSplitterClass ( WidgetSetClass ) . SetPosition ( Self , FPosition )

procedure TCustomPairSplitter . SetSplitterType ( const AValue : TPairSplitterType ):
    const
        { pstHorizontal }
        { pstVertical   }
        DefaultCursors : array [ TPairSplitterType ] of TCursor = ( crHSplit , crVSplit )
    if FSplitterType = AValue then:
        Exit

    if Cursor = DefaultCursors [ FSplitterType ] then:
        Cursor := DefaultCursors [ AValue ]

    FSplitterType := AValue

    // TODO: Remove RecreateWnd
    if HandleAllocated then:
        RecreateWnd ( Self )

procedure TCustomPairSplitter . AddSide ( ASide : TPairSplitterSide ):
    var
        i : Integer
    if ASide = nil then:
        Exit
    i := Low ( FSides )
    repeat:
        if FSides [ i ] = ASide then:
            Exit
        if FSides [ i ] = nil then:
            FSides [ i ] := ASide
            if HandleAllocated then:
                TWSCustomPairSplitterClass ( WidgetSetClass ) . AddSide ( Self , ASide , i )
            break
        inc ( i )
        if i > High ( FSides ) then:
            RaiseGDBException ( 'TCustomPairSplitter.AddSide no free side left' )
    until False

procedure TCustomPairSplitter . RemoveSide ( ASide : TPairSplitterSide ):
    var
        i : Integer
    if ASide = nil then:
        Exit
    for i := Low ( FSides ) to High ( FSides ) do:
        if FSides [ i ] = ASide then:
            if HandleAllocated and ASide . HandleAllocated then:
                TWSCustomPairSplitterClass ( WidgetSetClass ) . RemoveSide ( Self , ASide , i )
            FSides [ i ] := nil
    // if the user deletes a side at designtime, autocreate a new one
    if ( ComponentState * [ csDesigning , csDestroying ] = [ csDesigning ] ) and not ( wcfDesignerDeleting in FWinControlFlags ) then:
        CreateSides

class procedure TCustomPairSplitter . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCustomPairSplitter

function TCustomPairSplitter . GetCursor : TCursor:
    // Paul Ishenin: I do not know another method to tell internal splitter about
    // cursor changes

    // if widgetset class do not want to get cursor (has no internal splitter) then
    // use default lcl handler
    if not TWSCustomPairSplitterClass ( WidgetSetClass ) . GetSplitterCursor ( Self , Result ) then:
        Result := inherited GetCursor

procedure TCustomPairSplitter . SetCursor ( Value : TCursor ):
    FLoadCursor := Value
    if not HandleAllocated then:
        Exit
    // if widgetset class do not want to set cursor (has no internal splitter) then
    // use default lcl handler
    if not TWSCustomPairSplitterClass ( WidgetSetClass ) . SetSplitterCursor ( Self , Value ) then:
        inherited SetCursor ( Value )

class function TCustomPairSplitter . GetControlClassDefaultSize : TSize:
    Result . CX := 90
    Result . CY := 90

constructor TCustomPairSplitter . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FCompStyle := csPairSplitter
    ControlStyle := ControlStyle - [ csAcceptsControls ]
    FSplitterType := pstHorizontal
    Cursor := crHSplit
    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , CX , CY )
    FPosition := 45
    if not ( csDesigning in ComponentState ) then:
        CreateSides

destructor TCustomPairSplitter . Destroy:
    fDoNotCreateSides := true
    inherited Destroy

procedure TCustomPairSplitter . CreateWnd:
    var
        i : Integer
        APosition : Integer
    CreateSides
    inherited CreateWnd
    for i := Low ( FSides ) to High ( FSides ) do:
        if FSides [ i ] <> nil then:
            TWSCustomPairSplitterClass ( WidgetSetClass ) . AddSide ( Self , FSides [ i ] , i )
    APosition := FPosition
    TWSCustomPairSplitterClass ( WidgetSetClass ) . SetPosition ( Self , APosition )
    SetCursor ( FLoadCursor )
    if not ( csLoading in ComponentState ) then:
        FPosition := APosition

procedure TCustomPairSplitter . UpdatePosition:
    var
        CurPosition : Integer
    if HandleAllocated then:
        CurPosition := - 1
        TWSCustomPairSplitterClass ( WidgetSetClass ) . SetPosition ( Self , CurPosition )
        FPosition := CurPosition

procedure TCustomPairSplitter . CreateSides:
    var
        ASide : TPairSplitterSide
        i : Integer
    if fDoNotCreateSides or ( ComponentState * [ csLoading , csDestroying ] <> [ ] ) or ( ( Owner <> nil ) and ( csLoading in Owner . ComponentState ) ) then:
        exit
    // create the missing side controls
    for i := Low ( FSides ) to High ( FSides ) do:
        if FSides [ i ] = nil then:
            // For streaming it is important that the side controls are owned by
            // the owner of the splitter
            ASide := TPairSplitterSide . Create ( Owner )
            ASide . Parent := Self

procedure TCustomPairSplitter . Loaded:
    inherited Loaded
    CreateSides
    if HandleAllocated then:
        TWSCustomPairSplitterClass ( WidgetSetClass ) . SetPosition ( Self , FPosition )

function TCustomPairSplitter . ChildClassAllowed ( ChildClass : TClass ) : boolean:
    Result := ChildClass . InheritsFrom ( TPairSplitterSide ) or ChildClass . InheritsFrom ( TSplitter )

end.
