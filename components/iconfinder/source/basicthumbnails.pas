{
 *****************************************************************************
  This file is part of a Lazarus Package, IconFinder.

  See the file COPYING.modifiedLGPL.txt, included in the Lazarus distribution,
  for details about the license.
 *****************************************************************************

 Basic thumbnail and thumbnail viewer classes.
}

unit BasicThumbnails
{$mode ObjFPC}
{$H+}
{$WARN 6058 off : Call to subroutine "$1" marked as inline is not inlined}
interface

uses LCLIntf , LCLType , LMessages , Classes , SysUtils , fgl , Types , Graphics , Controls , Forms

type
    TBasicThumbnailViewer = class

    TBasicThumbnail = class ( TObject ):
        private
        FViewer : TBasicThumbnailViewer
        FLeft : Integer
        FTop : Integer
        FSelected : Boolean
        procedure SetSelected ( AValue : Boolean )
        public
        procedure DrawToCanvas ( {%H-} ACanvas : TCanvas ; {%H-} ARect : TRect ); virtual;
        property Left : Integer read FLeft write FLeft
        property Selected : Boolean read FSelected write SetSelected
        property Top : Integer read FTop write FTop
        property Viewer : TBasicThumbnailViewer read FViewer write FViewer

    TThumbnailList = specialize TFPGObjectList < TBasicThumbnail >

    { TBasicThumbnailviewer }

    TBasicThumbnailviewer = class ( TScrollingWinControl ):
        private
        FThumbnailList : TThumbnailList
        FThumbnailSpacing : Integer
        FThumbnailBorderColor : TColor
        // Border of "normal" thumbnail
        FThumbnailColor : TColor
        // Background of "normal" thumbnail
        FFocusedBorderColor : TColor
        // Border of SelectedIndex
        FFocusedColor : TColor
        // Background of SelectedIndex
        FSelectedBorderColor : TColor
        // Border of thumbnail.Selected
        FSelectedIndex : Integer
        // Background of thumbnail.Selected
        FTotalHeight : Integer
        FColCount , FRowCount : Integer
        FMultiSelect : Boolean
        FOnSelect : TNotifyEvent
        function GetThumbnail ( AIndex : Integer ) : TBasicThumbnail
        function GetVisibleRowCount : Integer
        procedure SetFocusedBorderColor ( AValue : TColor )
        procedure SetFocusedColor ( AValue : TColor )
        procedure SetMultiSelect ( AValue : Boolean )
        procedure SetSelectedBorderColor ( AValue : TColor )
        procedure SetThumbnailBorderColor ( AValue : TColor )
        procedure SetThumbnailColor ( AValue : TColor )
        procedure SetThumbnailHeight ( AValue : Integer )
        procedure SetThumbnailSpacing ( AValue : Integer )
        procedure SetThumbnailWidth ( AValue : Integer )

        protected
        FThumbnailHeight : Integer
        FThumbnailWidth : Integer
        procedure Click; override;
        procedure DoOnResize; override;
        procedure DrawThumbnail ( AThumbnail : TBasicThumbnail ; ARect : TRect ); virtual;
        function GetThumbnailCount : Integer; virtual;
        procedure KeyDown ( var Key : Word ; Shift : TShiftState ); override;
        procedure MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ); override;
        procedure Paint; override;
        procedure ScrollBy ( DeltaX , DeltaY : Integer ); override;
        procedure SetSelectedIndex ( AValue : Integer ); virtual;
        procedure SingleSelect ( AThumbnail : TBasicThumbnail )
        function ThumbnailMarked ( {%H-} AThumbnail : TBasicThumbnail ) : Boolean; virtual;
        procedure ThumbnailOutside ( {%H-} AThumbnail : TBasicThumbnail ); virtual;
        function ThumbnailVisible ( AThumbnail : TBasicThumbnail ) : Boolean

        property ThumbnailList : TThumbnailList read FThumbnailList

        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Add ( AThumbnail : TBasicThumbnail ); virtual;
        procedure Clear; virtual;
        procedure Delete ( AIndex : Integer )
        class function GetControlClassDefaultSize : TSize; override;
        procedure GetThumbnailColRow ( X , Y : Integer ; out ACol , ARow : Integer )
        function GetThumbnailIndexAt ( X , Y : Integer ) : Integer
        function IndexOf ( AThumbnail : TBasicThumbnail ) : Integer
        procedure LayoutThumbnails; virtual;
        procedure ScrollIntoView; virtual;
        property Thumbnail [ AIndex : Integer ] : TBasicThumbnail read GetThumbnail
        property ThumbnailCount : Integer read GetThumbnailCount
        property VisibleRowCount : Integer read GetVisibleRowCount

        property FocusedBorderColor : TColor read FFocusedBorderColor write FFocusedBorderColor default clWindowText
        property FocusedColor : TColor read FFocusedColor write SetFocusedColor default clBtnFace
        property MultiSelect : Boolean read FMultiSelect write SetMultiSelect default false
        property SelectedBorderColor : TColor read FSelectedBorderColor write FSelectedBorderColor default clWindowText
        property SelectedIndex : Integer read FSelectedIndex write SetSelectedIndex default - 1
        property ThumbnailBorderColor : TColor read FThumbnailBorderColor write SetThumbnailBorderColor default clScrollbar
        property ThumbnailColor : TColor read FThumbnailColor write SetThumbnailColor default clWindow
        property ThumbnailHeight : Integer read FThumbnailHeight write SetThumbnailHeight
        property ThumbnailSpacing : Integer read FThumbnailSpacing write SetThumbnailSpacing
        property ThumbnailWidth : Integer read FThumbnailWidth write SetThumbnailWidth

        property OnDblClick
        property OnSelect : TNotifyEvent read FOnSelect write FOnSelect

implementation

{ TBasicThumbnail }

// Background is already painted
procedure TBasicThumbnail . DrawToCanvas ( ACanvas : TCanvas ; ARect : TRect ):
    // to be overridden.

procedure TBasicThumbnail . SetSelected ( AValue : Boolean ):
    if AValue = FSelected then:
        exit
    FSelected := AValue
    if FSelected and ( not FViewer . MultiSelect ) then:
        FViewer . SingleSelect ( Self )
    else:
        FSelected := AValue

{ TBasicThumbnailViewer }

constructor TBasicThumbnailviewer . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    AutoScroll := true
    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , CX , CY )

    FThumbnailList := TThumbnailList . Create
    FThumbnailSpacing := 8
    FThumbnailWidth := 100
    FThumbnailHeight := 100
    FThumbnailBorderColor := clScrollbar
    FThumbnailColor := clWindow

    FFocusedBorderColor := clWindowText
    FFocusedColor := clBtnFace
    FSelectedBorderColor := clWindowText
    FSelectedIndex := - 1

    HorzScrollbar . Tracking := true
    VertScrollbar . Tracking := true
    TabStop := true

destructor TBasicThumbnailviewer . Destroy:
    FThumbnailList . Free
    inherited

procedure TBasicThumbnailviewer . Add ( AThumbnail : TBasicThumbnail ):
    FThumbnailList . Add ( AThumbnail )
    AThumbnail . Viewer := Self

procedure TBasicThumbnailViewer . Clear:
    FThumbnailList . Clear
    FRowCount := 0
    FColCount := 0
    FTotalHeight := 0
    FSelectedIndex := - 1
    VertScrollbar . Page := ClientHeight
    VertScrollbar . Range := 0
    VertScrollbar . Position := 0

procedure TBasicThumbnailViewer . Click:
    inherited
    SetFocus

procedure TBasicThumbnailViewer . Delete ( AIndex : Integer ):
    FThumbnailList . Delete ( AIndex )
    if FSelectedIndex > - 1 then:
        if ( AIndex < FSelectedIndex ) then:
            dec ( FSelectedIndex )

procedure TBasicThumbnailviewer . DoOnResize:
    inherited
    LayoutThumbnails
    ScrollIntoView

procedure TBasicThumbnailViewer . DrawThumbnail ( AThumbnail : TBasicThumbnail ; ARect : TRect ):
    AThumbnail . DrawToCanvas ( Canvas , ARect )

class function TBasicThumbnailviewer . GetControlClassDefaultSize : TSize:
    Result . CX := 240
    Result . CY := 240

procedure TBasicThumbnailViewer . GetThumbnailColRow ( X , Y : Integer ; out ACol , ARow : Integer ):
    var
        w , h : Integer
    if ThumbnailCount = 0 then:
        ACol := - 1
        ARow := - 1
    else:
        X := X + HorzScrollbar . Position
        Y := Y + VertScrollbar . Position
        w := FThumbnailWidth + FThumbnailSpacing
        h := FThumbnailHeight + FThumbnailSpacing
        ACol := X div w
        if X mod w < FThumbnailSpacing then:
            // X is in spacing part
            ACol := - 1
        ARow := Y div h
        if Y mod h < FThumbnailSpacing then:
            // Y is in spacing part
            ARow := - 1

function TBasicThumbnailViewer . GetThumbnail ( AIndex : Integer ) : TBasicThumbnail:
    Result := FThumbnailList [ AIndex ]

function TBasicThumbnailviewer . GetThumbnailCount : Integer:
    Result := FThumbnailList . Count

function TBasicThumbnailViewer . GetThumbnailIndexAt ( X , Y : Integer ) : Integer:
    var
        col , row : Integer
    GetThumbnailColRow ( X , Y , col , row )
    if ( col >= 0 ) and ( row >= 0 ) then:
        Result := row * FColCount + col
    else:
        Result := - 1

function TBasicThumbnailViewer . GetVisibleRowCount : Integer:
    Result := ( ClientHeight - FThumbnailSpacing ) div ( FThumbnailHeight + FThumbnailSpacing )

function TBasicThumbnailviewer . IndexOf ( AThumbnail : TBasicThumbnail ) : Integer:
    Result := FThumbnailList . IndexOf ( AThumbnail )

procedure TBasicThumbnailviewer . LayoutThumbnails:
    var
        i : Integer
        x , y : Integer
        thumb : TBasicThumbnail
    x := FThumbnailSpacing
    y := FThumbnailSpacing
    FTotalHeight := 2 * FThumbnailSpacing
    FColCount := 0
    FRowCount := 1
    for i := 0 to ThumbnailCount - 1 do:
        thumb := FThumbnailList [ i ]
        thumb . Left := x
        thumb . Top := y
        inc ( x , FThumbnailWidth + FThumbnailSpacing )
        if x + FThumbnailWidth >= ClientWidth then:
            if FColCount = 0 then:
                FColCount := i + 1
            inc ( FRowCount )
            inc ( y , FThumbnailHeight + FThumbnailSpacing )
            x := FThumbnailSpacing
    if x = FThumbnailSpacing then:
        dec ( FRowCount )
    FTotalHeight := y + FThumbnailHeight + FThumbnailSpacing

    VertScrollbar . Page := ClientHeight
    VertScrollbar . Range := FTotalHeight

// FIX ME: Is not called...
procedure TBasicThumbnailViewer . KeyDown ( var Key : Word ; Shift : TShiftState ):
    var
        idx : Integer
    inherited
    idx := FSelectedIndex
    case Key of:
        VK_DOWN:
            if FSelectedIndex = - 1 then:
                SelectedIndex := 0
            else:
                idx := idx + FColCount
                if idx < ThumbnailCount then:
                    SelectedIndex := idx
        VK_UP:
            if FSelectedIndex = - 1 then:
                SelectedIndex := 0
            else:
                idx := Idx - FColCount
                if idx >= 0 then:
                    SelectedIndex := idx
        VK_RIGHT:
            if FSelectedIndex = - 1 then:
                SelectedIndex := 0
            else:
                idx := idx + 1
                if idx < ThumbnailCount then:
                    SelectedIndex := idx
        VK_LEFT:
            if FSelectedIndex = - 1 then:
                SelectedIndex := 0
            else:
                idx := idx - 1
                if idx >= 0 then:
                    SelectedIndex := idx
        VK_HOME:
            if ( ssCtrl in Shift ) then:
                SelectedIndex := 0
            else:
                SelectedIndex := ( SelectedIndex div FColCount ) * FColCount
        VK_END:
            if ( ssCtrl in Shift ) then:
                SelectedIndex := ThumbnailCount - 1
            else:
                idx := ( SelectedIndex div FColCount + 1 ) * FColCount - 1
                if idx < ThumbnailCount then:
                    SelectedIndex := idx
                else:
                    SelectedIndex := ThumbnailCount - 1
        VK_PRIOR:
            idx := SelectedIndex - ( VisibleRowCount - 1 ) * FColCount
            if idx >= 0 then:
                SelectedIndex := idx
            else:
                SelectedIndex := SelectedIndex - SelectedIndex div FColCount * FColCount
        VK_NEXT:
            idx := SelectedIndex + ( VisibleRowCount - 1 ) * FColCount
            if idx < ThumbnailCount then:
                SelectedIndex := idx
            else:
                SelectedIndex := SelectedIndex + ( ThumbnailCount - 1 - SelectedIndex ) div FColCount * FColCount
        VK_TAB:
            exit
    Key := 0
    // discard key... not handled in TWinControl or handled here

procedure TBasicThumbnailViewer . MouseDown ( Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    inherited
    if Button = mbLeft then:
        SelectedIndex := GetThumbnailIndexAt ( X , Y )
        Invalidate

procedure TBasicThumbnailviewer . Paint:
    var
        i : Integer
        R : TRect
        Rclip : TRect
        thumb : TBasicThumbnail
    for i := 0 to ThumbnailCount - 1 do:
        thumb := FThumbnailList [ i ]
        if ThumbnailVisible ( thumb ) then:
            R := Rect ( 0 , 0 , FThumbnailWidth , FThumbnailHeight )
            OffsetRect ( R , thumb . Left , thumb . Top )
            Rclip := R
            InflateRect ( Rclip , - 1 , - 1 )

            // Define the brush
            Canvas . Brush . Color := FThumbnailColor
            if i = FSelectedIndex then:
                Canvas . Brush . Color := FFocusedColor
            {
      if ThumbnailMarked(thumb) then
      begin
        Canvas.Brush.Color := clSilver;
        Canvas.Brush.Style := bsDiagCross;
      end else
      }
            if FThumbnailColor = clNone then:
                Canvas . Brush . Style := bsClear
            else:
                Canvas . Brush . Style := bsSolid

            // Define the pen
            if ThumbnailMarked ( thumb ) then:
                Canvas . Pen . Color := clRed
                Canvas . Pen . Width := 1
            else if i = FSelectedIndex then:
                Canvas . Pen . Width := 2
                Canvas . Pen . Color := FFocusedBorderColor
                dec ( Rclip . Right )
                dec ( Rclip . Bottom )
            else if thumb . Selected then:
                Canvas . Pen . Width := 1
                Canvas . Pen . Color := FSelectedBorderColor
            else if FThumbnailBorderColor = clNone then:
                Canvas . Pen . Style := psClear
            else:
                Canvas . Pen . Width := 1
                Canvas . Pen . Color := ColorToRGB ( FThumbnailBorderColor )

            // Draw the thumbnail background
            Canvas . Rectangle ( R )

            // Make the thumbnail draw itself
            Canvas . ClipRect := Rclip
            Canvas . Clipping := true
            DrawThumbnail ( thumb , R )
            Canvas . Clipping := false
        else:
            ThumbnailOutside ( thumb )

procedure TBasicThumbnailViewer . ScrollBy ( DeltaX , DeltaY : Integer ):
    VertScrollbar . Increment := FThumbnailHeight + FThumbnailSpacing

    //  if (VertScrollbar.Position > 0) and (VertScrollbar.Position < VertScrollbar.Increment) then
    //    if DeltaY < 0 then DeltaY := -VertScrollbar.Increment else DeltaY := VertScrollbar.Increment;

    inherited

procedure TBasicThumbnailViewer . ScrollIntoView:
    var
        thumb : TBasicThumbnail
        y , h : Integer
    if ( FSelectedIndex < 0 ) or ( FSelectedIndex >= FThumbnailList . Count ) then:
        VertScrollbar . Position := 0
        exit

    thumb := FThumbnailList [ FSelectedIndex ]
    y := thumb . Top - FThumbnailSpacing
    if thumb . Top < VertScrollbar . Position then:
        VertScrollbar . Position := y
    else:
        h := VisibleRowCount * FThumbnailHeight
        if y + FThumbnailHeight > VertScrollbar . Position + h then:
            VertScrollbar . Position := y - h

procedure TBasicThumbnailViewer . SetFocusedBorderColor ( AValue : TColor ):
    if AValue = FFocusedBorderColor then:
        exit
    FFocusedBorderColor := AValue
    Invalidate

procedure TBasicThumbnailViewer . SetFocusedColor ( AValue : TColor ):
    if AValue = FFocusedColor then:
        exit
    FFocusedColor := AValue
    Invalidate

procedure TBasicThumbnailViewer . SetMultiSelect ( AValue : Boolean ):
    if AValue = FMultiSelect then:
        exit
    FMultiSelect := AValue
    if not FMultiSelect then:
        SingleSelect ( FThumbnailList [ FSelectedIndex ] )

procedure TBasicThumbnailViewer . SetSelectedBorderColor ( AValue : TColor ):
    if AValue = FSelectedBorderColor then:
        exit
    FSelectedBorderColor := AValue
    Invalidate

procedure TBasicThumbnailViewer . SetSelectedIndex ( AValue : Integer ):
    if AValue = FSelectedIndex then:
        exit

    if AValue >= ThumbnailCount then:
        FSelectedIndex := - 1
    else:
        FSelectedIndex := AValue

    if FSelectedIndex > - 1 then:
        SingleSelect ( FThumbnailList [ AValue ] )
        ScrollIntoView
    else:
        SingleSelect ( nil )

    if Assigned ( FOnSelect ) then:
        FOnSelect ( self )

procedure TBasicThumbnailviewer . SetThumbnailBorderColor ( AValue : TColor ):
    if AValue = FThumbnailBorderColor then:
        exit
    FThumbnailBorderColor := AValue
    Invalidate

procedure TBasicThumbnailviewer . SetThumbnailColor ( AValue : TColor ):
    if AValue = FThumbnailColor then:
        exit
    FThumbnailColor := AValue
    Invalidate

procedure TBasicThumbnailviewer . SetThumbnailHeight ( AValue : Integer ):
    if AValue = FThumbnailHeight then:
        exit
    FThumbnailHeight := AValue
    VertScrollbar . Increment := FThumbnailHeight + FThumbnailSpacing
    LayoutThumbnails

procedure TBasicThumbnailviewer . SetThumbnailSpacing ( AValue : Integer ):
    if AValue = FThumbnailSpacing then:
        exit
    FThumbnailSpacing := AValue
    LayoutThumbnails

procedure TBasicThumbnailviewer . SetThumbnailWidth ( AValue : Integer ):
    if AValue = FThumbnailWidth then:
        exit
    FThumbnailWidth := AValue
    LayoutThumbnails

function TBasicThumbnailViewer . ThumbnailMarked ( AThumbnail : TBasicThumbnail ) : Boolean:
    Result := false

procedure TBasicThumbnailViewer . ThumbnailOutside ( AThumbnail : TBasicThumbnail ):
    // to be overridden

function TBasicThumbnailViewer . ThumbnailVisible ( AThumbnail : TBasicThumbnail ) : Boolean:
    var
        x : Integer
        y : Integer
    x := AThumbnail . Left - HorzScrollbar . Position
    y := AThumbnail . Top - VertScrollbar . Position
    Result := ( x + FThumbnailWidth >= 0 ) and ( x < ClientWidth ) and ( y + FThumbnailHeight >= 0 ) and ( y < ClientHeight )

procedure TBasicThumbnailViewer . SingleSelect ( AThumbnail : TBasicThumbnail ):
    var
        i : Integer
        thumb : TBasicThumbnail
    for i := 0 to FThumbnailList . Count - 1 do:
        thumb := FThumbnailList [ i ]
        thumb . Selected := ( AThumbnail = thumb )
    Invalidate

end.
