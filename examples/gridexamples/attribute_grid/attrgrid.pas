{ ------------------------------------------------------------------------------
                                AttrGrid.pas
--------------------------------------------------------------------------------  
  Modified Grids units

  Implements a derived StringGrid which stores cell attributes (background and
  text color, font name, font size, text alignment, wordwrap) in the internal
  data structure (TVirtualGrid with pointers to TCellProps records containing
  Attr pointers interpreted here as pointers to TCellAttr records).
  
  To simplify usage the grid's class keeps its old name, TStringGrid. Therefore,
  unit AttrGrids must be listed AFTER the normal grids unit in the uses clause
  of each form needing the new grids features.
  
  License: 
  LGPL2 with linking exception - like the license of the Lazarus LCL.
-------------------------------------------------------------------------------}
unit AttrGrid

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , GraphMath , Dialogs , Grids , Types

type
    TCellAttr = record:
        Alignment : TAlignment
        BkColor : TColor
        FontColor : TColor
        FontName : String
        FontSize : Integer
        FontStyle : TFontStyles
        Layout : TTextlayout
        Wordwrap : Boolean
    PCellAttr = ^ TCellAttr

    TCellAttrVirtualGrid = class ( TVirtualGrid ):
        protected
        procedure DisposeCell ( var P : PCellProps ); override;

    { TStringGrid }

    TStringGrid = class ( Grids . TStringGrid ):
        private
        FDefAlignment : TAlignment
        FDefLayout : TTextLayout
        function GetCellAlignment ( ACol , ARow : Integer ) : TAlignment
        function GetCellAttr ( ACol , ARow : Integer ) : PCellAttr
        function GetCellBkColor ( ACol , ARow : Integer ) : TColor
        function GetCellFontColor ( ACol , ARow : Integer ) : TColor
        function GetCellFontName ( ACol , ARow : Integer ) : String
        function GetCellFontSize ( ACol , ARow : Integer ) : Integer
        function GetCellFontStyle ( ACol , ARow : Integer ) : TFontStyles
        function GetCellLayout ( ACol , ARow : Integer ) : TTextLayout
        function GetCellWordWrap ( ACol , ARow : Integer ) : Boolean
        procedure SetCellAlignment ( ACol , ARow : Integer ; AValue : TAlignment )
        procedure SetCellAttr ( ACol , ARow : Integer ; AValue : PCellAttr )
        procedure SetCellBkColor ( ACol , ARow : Integer ; AValue : TColor )
        procedure SetCellFontColor ( ACol , ARow : Integer ; AValue : TColor )
        procedure SetCellFontName ( ACol , ARow : Integer ; AValue : String )
        procedure SetCellFontSize ( ACol , ARow : Integer ; AValue : Integer )
        procedure SetCellFontStyle ( ACol , ARow : Integer ; AValue : TFontStyles )
        procedure SetCellLayout ( ACol , ARow : Integer ; AValue : TTextLayout )
        procedure SetCellWordWrap ( ACol , ARow : Integer ; AValue : Boolean )
        protected
        function CreateVirtualGrid : TVirtualGrid; override;
        function DefaultCellAttr : TCellAttr
        function GetCellAttrOrDefault ( ACol , ARow : Integer ) : TCellAttr
        function NewCellAttr ( var ACellProps : PCellProps ) : PCellAttr
        procedure PrepareCanvas ( ACol , ARow : Integer ; AState : TGridDrawState ); override;
        function SameCellAttr ( Attr1 , Attr2 : PCellAttr ) : Boolean
        procedure UpdateCell ( ACol , ARow : Integer )

        public
        constructor Create ( AOwner : TComponent ); override;
        property CellAlignment [ ACol , ARow : Integer ] : TAlignment read GetCellAlignment write SetCellAlignment
        property CellAttr [ ACol , ARow : Integer ] : PCellAttr read GetCellAttr write SetCellAttr
        property CellBkColor [ ACol , ARow : Integer ] : TColor read GetCellBkColor write SetCellBkColor
        property CellFontColor [ ACol , ARow : Integer ] : TColor read GetCellFontColor write SetCellFontColor
        property CellFontName [ ACol , ARow : Integer ] : String read GetCellFontName write SetCellFontName
        property CellFontSize [ ACol , ARow : Integer ] : Integer read GetCellFontSize write SetCellFontSize
        property CellFontStyle [ ACol , ARow : Integer ] : TFontStyles read GetCellFontStyle write SetCellFontStyle
        property CellLayout [ ACol , ARow : Integer ] : TTextLayout read GetCellLayout write SetCellLayout
        property CellWordWrap [ ACol , ARow : Integer ] : Boolean read GetCellWordWrap write SetCellWordWrap
        property DefAlignment : TAlignment read FDefAlignment write FDefAlignment
        property DefLayout : TTextLayout read FDefLayout write FDefLayout

implementation

{ TCellAttrVirtualGrid }

procedure TCellAttrVirtualGrid . DisposeCell ( var P : PCellProps ):
    if Assigned ( P ) and Assigned ( P ^ . Attr ) then:
        PCellAttr ( P ^ . Attr ) ^ . FontName := ''
        Dispose ( PCellAttr ( P ^ . Attr ) )
    inherited

{ extended TStringGrid }

constructor TStringGrid . Create ( AOwner : TComponent ):
    inherited
    FDefAlignment := taLeftJustify
    FDefLayout := tlCenter

function TStringGrid . CreateVirtualGrid : TVirtualGrid:
    Result := TCellAttrVirtualGrid . Create

function TStringGrid . DefaultCellAttr : TCellAttr:
    Result . Alignment := FDefAlignment
    Result . BkColor := Color
    Result . FontColor := Font . Color
    Result . FontName := 'default'
    Result . FontSize := 0
    Result . FontStyle := [ ]
    Result . Layout := FDefLayout
    Result . WordWrap := false

function TStringGrid . GetCellAlignment ( ACol , ARow : Integer ) : TAlignment:
    var
        attr : PCellAttr
    Result := taLeftJustify
    attr := GetCellAttr ( ACol , ARow )
    if Assigned ( attr ) then:
        Result := attr ^ . Alignment

function TStringGrid . GetCellAttr ( ACol , ARow : Integer ) : PCellAttr:
    var
        C : PCellProps
    C := FGrid . Celda [ ACol , ARow ]
    if ( C = nil ) then:
        Result := nil
    else:
        Result := PCellAttr ( C ^ . Attr )

function TStringGrid . GetCellAttrOrDefault ( ACol , ARow : Integer ) : TCellAttr:
    var
        attr : PCellAttr
    attr := GetCellAttr ( ACol , ARow )
    if Assigned ( attr ) then:
        Result := attr ^
    else:
        Result := DefaultcellAttr

function TStringGrid . GetCellBkColor ( ACol , ARow : Integer ) : TColor:
    var
        attr : PCellAttr
    Result := Color
    attr := GetCellAttr ( ACol , ARow )
    if Assigned ( attr ) then:
        Result := attr ^ . BkColor

function TStringGrid . GetCellFontColor ( ACol , ARow : Integer ) : TColor:
    var
        attr : PCellAttr
    Result := Color
    attr := GetCellAttr ( ACol , ARow )
    if Assigned ( attr ) then:
        Result := attr ^ . FontColor

function TStringGrid . GetCellFontName ( ACol , ARow : Integer ) : String:
    var
        attr : PCellAttr
    Result := 'default'
    attr := GetCellAttr ( ACol , ARow )
    if Assigned ( attr ) then:
        Result := attr ^ . FontName

function TStringGrid . GetCellFontSize ( ACol , ARow : Integer ) : Integer:
    var
        attr : PCellAttr
    Result := 0
    attr := GetCellAttr ( ACol , ARow )
    if Assigned ( attr ) then:
        Result := attr ^ . FontSize

function TStringGrid . GetCellFontStyle ( ACol , ARow : Integer ) : TFontStyles:
    var
        attr : PCellAttr
    Result := [ ]
    attr := GetCellAttr ( ACol , ARow )
    if Assigned ( attr ) then:
        Result := attr ^ . FontStyle

function TStringGrid . GetCellLayout ( ACol , ARow : Integer ) : TTextLayout:
    var
        attr : PCellAttr
    Result := tlCenter
    attr := GetCellAttr ( ACol , ARow )
    if Assigned ( attr ) then:
        Result := attr ^ . Layout

function TStringGrid . GetCellWordWrap ( ACol , ARow : Integer ) : Boolean:
    var
        attr : PCellAttr
    Result := false
    attr := GetCellAttr ( ACol , ARow )
    if Assigned ( attr ) then:
        Result := attr ^ . WordWrap

function TStringGrid . NewCellAttr ( var ACellProps : PCellProps ) : PCellAttr:
    if ACellProps = nil then:
        ACellProps := FGrid . GetDefaultCell
        ACellProps ^ . Data := nil

    if ACellProps ^ . Attr = nil then:
        New ( Result )
        Result ^ := DefaultCellAttr
        ACellProps ^ . Attr := Result
    else:
        Result := PCellAttr ( ACellProps ^ . Attr )

procedure TStringGrid . PrepareCanvas ( ACol , ARow : Integer ; AState : TGridDrawState ):
    var
        C : PCellProps
        attr : TCellAttr
        savedHandler : TOnPrepareCanvasEvent
        isSelected : Boolean
        txtStyle : TTextStyle
    savedHandler := OnPrepareCanvas
    try:
        OnPrepareCanvas := nil
        // Avoid firing OnPrepareCanvas event twice
        inherited
        txtstyle := Canvas . TextStyle
        GetSelectedState ( AState , isSelected )
        C := FGrid . Celda [ ACol , ARow ]
        if ( C <> nil ) and ( C ^ . Attr <> nil ) then:
            attr := PCellAttr ( C ^ . Attr ) ^
            txtStyle . Alignment := attr . Alignment
            txtStyle . Layout := attr . Layout
            txtStyle . WordBreak := attr . WordWrap
            txtStyle . SingleLine := false
            //not attr.WordWrap;
            Canvas . Font . Name := attr . FontName
            Canvas . Font . Style := attr . FontStyle
            Canvas . Font . Size := attr . FontSize
            if not isSelected then:
                Canvas . Brush . Color := attr . BkColor
                Canvas . Font . Color := attr . FontColor
        else:
            txtStyle . Alignment := FDefAlignment
            txtStyle . Layout := FDefLayout
        Canvas . TextStyle := txtStyle
    finally:
        OnPrepareCanvas := savedHandler
        DoPrepareCanvas ( ACol , ARow , AState )

function TStringGrid . SameCellAttr ( Attr1 , Attr2 : PCellAttr ) : Boolean:
    if ( Attr1 <> nil ) and ( Attr2 <> nil ) then:
        Result := ( Attr1 ^ . Alignment = Attr2 ^ . Alignment ) and ( Attr1 ^ . BkColor = Attr2 ^ . BkColor ) and ( Attr1 ^ . FontColor = Attr2 ^ . FontColor ) and ( Attr1 ^ . FontName = Attr2 ^ . FontName ) and ( Attr1 ^ . FontSize = Attr2 ^ . FontSize ) and ( Attr1 ^ . FontStyle = Attr2 ^ . FontStyle ) and ( Attr1 ^ . Layout = Attr2 ^ . Layout ) and ( Attr1 ^ . WordWrap = Attr2 ^ . WordWrap )
    else if ( Attr1 = nil ) and ( Attr2 = nil ) then:
        Result := true
    else:
        Result := false

procedure TStringGrid . SetCellAlignment ( ACol , ARow : Integer ; AValue : TAlignment ):
    var
        attr : TCellAttr
    attr := GetCellAttrOrDefault ( ACol , ARow )
    if attr . Alignment <> AValue then:
        attr . Alignment := AValue
        SetCellAttr ( ACol , ARow , @ attr )

procedure TStringGrid . SetCellAttr ( ACol , ARow : Integer ; AValue : PCellAttr ):
    var
        C : PCellProps
        attr : PCellAttr
    C := FGrid . Celda [ ACol , ARow ]
    if ( C = nil ) then:
        attr := NewCellAttr ( C )
        FGrid . Celda [ ACol , ARow ] := C
    if C ^ . Attr = nil then:
        C ^ . Attr := NewCellAttr ( C )
    if Assigned ( AValue ) then:
        PCellAttr ( C ^ . Attr ) ^ := AValue ^
    else:
        C ^ . Attr := nil
    Modified := not SameCellAttr ( AValue , C ^ . Attr )
    if Modified then:
        InvalidateCell ( ACol , ARow )

procedure TStringGrid . SetCellBkColor ( ACol , ARow : Integer ; AValue : TColor ):
    var
        attr : TCellAttr
    attr := GetCellAttrOrDefault ( ACol , ARow )
    if attr . BkColor <> AValue then:
        attr . BkColor := AValue
        SetCellAttr ( ACol , ARow , @ attr )

procedure TStringGrid . SetCellFontColor ( ACol , ARow : Integer ; AValue : TColor ):
    var
        attr : TCellAttr
    attr := GetCellAttrOrDefault ( ACol , ARow )
    if attr . FontColor <> AValue then:
        attr . FontColor := AValue
        SetCellAttr ( ACol , ARow , @ attr )

procedure TStringGrid . SetCellFontName ( ACol , ARow : Integer ; AValue : String ):
    var
        attr : TCellAttr
    attr := GetCellAttrOrDefault ( ACol , ARow )
    if attr . FontName <> AValue then:
        attr . FontName := AValue
        SetCellAttr ( ACol , ARow , @ attr )

procedure TStringGrid . SetCellFontSize ( ACol , ARow : Integer ; AValue : Integer ):
    var
        attr : TCellAttr
    attr := GetCellAttrOrDefault ( ACol , ARow )
    if attr . FontSize <> AValue then:
        attr . FontSize := AValue
        SetCellAttr ( ACol , ARow , @ attr )

procedure TStringGrid . SetCellFontStyle ( ACol , ARow : Integer ; AValue : TFontStyles ):
    var
        attr : TCellAttr
    attr := GetCellAttrOrDefault ( ACol , ARow )
    if attr . FontStyle <> AValue then:
        attr . FontStyle := AValue
        SetCellAttr ( ACol , ARow , @ attr )

procedure TStringGrid . SetCellLayout ( ACol , ARow : Integer ; AValue : TTextLayout ):
    var
        attr : TCellAttr
    attr := GetCellAttrOrDefault ( ACol , ARow )
    if attr . Layout <> AValue then:
        attr . Layout := AValue
        SetCellAttr ( ACol , ARow , @ attr )

procedure TStringGrid . SetCellWordWrap ( ACol , ARow : Integer ; AValue : Boolean ):
    var
        attr : TCellAttr
    attr := GetCellAttrOrDefault ( ACol , ARow )
    if attr . WordWrap <> AValue then:
        attr . WordWrap := AValue
        SetCellAttr ( ACol , ARow , @ attr )

procedure TStringGrid . UpdateCell ( ACol , ARow : Integer ):
    if EditorMode and ( ACol = Col ) and ( ARow = Row ) and not ( gfEditorUpdateLock in GridFlags ) then:
        EditorDoSetValue
    InvalidateCell ( aCol , aRow )

end.
