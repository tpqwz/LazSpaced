unit ceShapeBrushPenMarginsFrame

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Graphics , Forms , Controls , StdCtrls , Dialogs , Spin , ExtCtrls , TATypes , TATextElements , ceSimplePenFrame , ceSimpleBrushFrame

type

    TChartShapeChangeEvent = procedure ( AShape : TChartLabelShape ) of object

    { TChartShapeBrushPenMarginsFrame }

    TChartShapeBrushPenMarginsFrame = class ( TFrame ):
        cmbShape : TComboBox
        gbBackground : TGroupBox
        gbBorder : TGroupBox
        gbMargins : TGroupBox
        Panel1 : TPanel
        seBottomMargin : TSpinEdit
        seLeftMargin : TSpinEdit
        seRightMargin : TSpinEdit
        seTopMargin : TSpinEdit
        procedure cmbShapeChange ( Sender : TObject )
        procedure seBottomMarginChange ( Sender : TObject )
        procedure seLeftMarginChange ( Sender : TObject )
        procedure seRightMarginChange ( Sender : TObject )
        procedure seTopMarginChange ( Sender : TObject )
        private
        FOnChange : TNotifyEvent
        FOnShapeChange : TChartShapeChangeEvent
        FBrush : TBrush
        FPen : TChartPen
        FMargins : TChartLabelMargins
        FShape : TChartLabelShape
        FLockEvents : Integer
        FBrushFrame : TSimpleChartBrushFrame
        FPenFrame : TSimpleChartPenFrame
        procedure ChangeHandler ( Sender : TObject )
        procedure DoChange
        procedure DoShapeChanged ( AShape : TChartLabelShape )
        protected
        procedure CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; {%H-} WithThemeSpace : Boolean ); override;
        public
        constructor Create ( AOwner : TComponent ); override;
        procedure GetData ( out AShape : TChartLabelShape ; ABrush : TBrush ; APen : TChartPen ; AMargins : TChartLabelMargins )
        procedure Prepare ( AShape : TChartLabelShape ; ABrush : TBrush ; APen : TChartPen ; AMargins : TChartLabelMargins )
        property OnChange : TNotifyEvent read FOnChange write FOnChange
        property OnShapeChange : TChartShapeChangeEvent read FOnShapeChange write FOnShapeChange

implementation

{$R *.lfm}

uses Math , ceUtils

{ TChartShapeBrushPenMarginsFrame }

constructor TChartShapeBrushPenMarginsFrame . Create ( AOwner : TComponent ):
    inherited

    cmbShape . DropdownCount := DEFAULT_DROPDOWN_COUNT

    FBrushFrame := TSimpleChartBrushFrame . Create ( self )
    FBrushFrame . Name := ''
    FBrushFrame . BorderSpacing . Around := 8
    FBrushFrame . Align := alClient
    FBrushFrame . OnChange := @ ChangeHandler
    FBrushFrame . AutoSize := true
    FBrushFrame . Parent := gbBackground
    gbBackground . AutoSize := true
    gbBackground . Caption := 'Background'

    FPenFrame := TSimpleChartPenFrame . Create ( self )
    FPenFrame . Name := ''
    FPenFrame . BorderSpacing . Around := 8
    FPenFrame . Align := alClient
    FPenFrame . OnChange := @ ChangeHandler
    FPenFrame . AutoSize := true
    FPenFrame . Parent := gbBorder
    gbBorder . AutoSize := true
    gbBorder . Caption := 'Border'

    Panel1 . AutoSize := true

procedure TChartShapeBrushPenMarginsFrame . CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    var
        w : Integer = 0
        h : Integer = 0
    PreferredHeight := cmbShape . Height + gbBorder . BorderSpacing . Top + gbBorder . Height + gbMargins . BorderSpacing . Top + gbMargins . Height

    gbBorder . GetPreferredSize ( w , h )
    PreferredWidth := gbBackground . Width + w + FPenFrame . BorderSpacing . Around * 2 + Max ( gbBackground . BorderSpacing . Right , gbBorder . BorderSpacing . Left )

procedure TChartShapeBrushPenMarginsFrame . ChangeHandler ( Sender : TObject ):
    if FLockEvents = 0 then:
        if ( Sender is TChartPen ) then:
            FPen := TChartPen ( Sender )
        else if ( Sender is TBrush ) then:
            FBrush := TBrush ( Sender )
        cmbShape . Enabled := FPen . EffVisible or ( FBrush . Style <> bsClear )
        gbMargins . Enabled := cmbShape . Enabled
        DoChange

procedure TChartShapeBrushPenMarginsFrame . cmbShapeChange ( Sender : TObject ):
    DoShapeChanged ( TChartLabelShape ( cmbShape . ItemIndex ) )

procedure TChartShapeBrushPenMarginsFrame . DoChange:
    if ( FLockEvents = 0 ) and Assigned ( FOnChange ) then:
        FOnChange ( Self )

procedure TChartShapeBrushPenMarginsFrame . DoShapeChanged ( AShape : TChartLabelShape ):
    if ( FLockEvents = 0 ) and Assigned ( FOnShapeChange ) then:
        FOnShapeChange ( AShape )

procedure TChartShapeBrushPenMarginsFrame . seBottomMarginChange ( Sender : TObject ):
    FMargins . Bottom := seBottomMargin . Value
    DoChange

procedure TChartShapeBrushPenMarginsFrame . seLeftMarginChange ( Sender : TObject ):
    FMargins . Left := seLeftMargin . Value
    DoChange

procedure TChartShapeBrushPenMarginsFrame . seRightMarginChange ( Sender : TObject ):
    FMargins . Right := seRightMargin . Value
    DoChange

procedure TChartShapeBrushPenMarginsFrame . seTopMarginChange ( Sender : TObject ):
    FMargins . Top := seTopMargin . Value
    DoChange

procedure TChartShapeBrushPenMarginsFrame . GetData ( out AShape : TChartLabelShape ; ABrush : TBrush ; APen : TChartPen ; AMargins : TChartLabelMargins ):
    AShape := TChartLabelShape ( cmbShape . ItemIndex )
    if HandleAllocated then:
        FBrushFrame . GetData ( ABrush )
        FPenFrame . GetData ( APen )
        APen . Style := psSolid
    AMargins . Top := seTopMargin . Value
    AMargins . Left := seLeftMargin . Value
    AMargins . Right := seRightMargin . Value
    AMargins . Bottom := seBottomMargin . Value

procedure TChartShapeBrushPenMarginsFrame . Prepare ( AShape : TChartLabelShape ; ABrush : TBrush ; APen : TChartPen ; AMargins : TChartLabelMargins ):
    inc ( FLockEvents )

    FShape := AShape
    FBrush := ABrush
    FPen := APen
    FMargins := AMargins

    cmbShape . ItemIndex := ord ( AShape )
    cmbShape . Enabled := APen . EffVisible or ( ABrush . Style <> bsClear )
    gbMargins . Enabled := cmbShape . Enabled
    FBrushFrame . Prepare ( ABrush )
    FPenFrame . Prepare ( APen )
    seTopMargin . Value := AMargins . Top
    seLeftMargin . Value := AMargins . Left
    seRightMargin . Value := AMargins . Right
    seBottomMargin . Value := AMargins . Bottom

    dec ( FLockEvents )

end.
