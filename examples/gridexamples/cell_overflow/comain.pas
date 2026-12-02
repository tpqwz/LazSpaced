unit comain

{$mode objfpc}
{$H+}

interface

uses Classes , Controls , Dialogs , FileUtil , Forms , Graphics , Grids , ComCtrls , SysUtils , Types

type

    TStringGrid = class ( Grids . TStringGrid ):
        protected
        procedure ColWidthsChanged; override;
        procedure DoEditorHide; override;
        procedure DoEditorShow; override;
        procedure DrawRow ( ARow : Integer ); override;
        function OverflowCellRect ( ACol , ARow : integer ; AState : TGridDrawState ; out ANumColsNeededAtRight : Integer ) : TRect; overload;
        function OverflowCellRect ( ACol , ARow : Integer ) : TRect; overload;

    { TMainForm }

    TMainForm = class ( TForm ):
        StatusBar : TStatusBar
        StringGrid : TStringGrid
        procedure FormCreate ( Sender : TObject )
        procedure StringGridClick ( Sender : TObject )
        procedure StringGridPrepareCanvas ( sender : TObject ; aCol , aRow : Integer ; aState : TGridDrawState )
        private

var
    MainForm : TMainForm

implementation

{$R *.lfm}

uses LCLIntf

{ Helper routines copied from grids.pas }

function HorizontalIntersect ( const aRect , bRect : TRect ) : boolean:
    result := ( aRect . Left < bRect . Right ) and ( aRect . Right > bRect . Left )

function VerticalIntersect ( const aRect , bRect : TRect ) : boolean:
    result := ( aRect . Top < bRect . Bottom ) and ( aRect . Bottom > bRect . Top )

{------------------------------------------------------------------------------}
{                        Extended StringGrid                                   }
{------------------------------------------------------------------------------}

{ Makes sure that overflowing cells are painted correctly if they a column
  width changes. }
procedure TStringGrid . ColWidthsChanged:
    inherited
    InvalidateGrid

{ After editing a repaint of the current row is needed because the edited cell
  may overflow differently }
procedure TStringGrid . DoEditorHide:
    inherited
    InvalidateRow ( Row )

{ Make sure that the cell editor has the same size as the OverflowCellRect }
procedure TStringGrid . DoEditorShow:
    inherited
    with OverflowCellRect ( Col , Row ) do:
        Editor . Width := Right - Left - 4
    InvalidateRow ( Row )

{ Draws an entire row to correctly process overflowing cells.
  Most of the code is copied from TCustomGrid.DrawRow }
procedure TStringGrid . DrawRow ( ARow : Integer ):
    var
        gds : TGridDrawState
        aCol : Integer
        ncols : Integer
        Rs : Boolean
        R : TRect
        tmpR : TRect
        ClipArea : Trect

    function IsPushCellActive : boolean:
        with GCache do:
            result := ( PushedCell . X <> - 1 ) and ( PushedCell . Y <> - 1 )

    procedure DoDrawCell:
        with GCache do:
            if ( aCol = HotCell . x ) and ( aRow = HotCell . y ) and not IsPushCellActive ( ) then:
                Include ( gds , gdHot )
                HotCellPainted := True
            if ClickCellPushed and ( aCol = PushedCell . x ) and ( aRow = PushedCell . y ) then:
                Include ( gds , gdPushed )

        Canvas . SaveHandleState
        try:
            InterSectClipRect ( Canvas . Handle , R . Left , R . Top , R . Right , R . Bottom )
            DrawCell ( aCol , aRow , R , gds )
        finally:
            Canvas . RestoreHandleState

    // Upper and Lower bounds for this row
    ColRowToOffSet ( False , True , aRow , R . Top , R . Bottom )

    // is this row within the ClipRect?
    ClipArea := Canvas . ClipRect
    if ( R . Top >= R . Bottom ) or not VerticalIntersect ( R , ClipArea ) then:
        {$IFDEF DbgVisualChange}
        DebugLn ( 'Drawrow: Skipped row: ' , IntToStr ( aRow ) )
        {$ENDIF}
        exit

    // Draw columns in this row
    with GCache . VisibleGrid do:
        aCol := FixedCols
        while ( aCol < ColCount ) do:
            gds := GetGridDrawState ( ACol , ARow )
            with OverflowCellRect ( ACol , ARow , gds , ncols ) do:
                R . Left := Left
                R . Right := Right
            if ( R . Left < R . Right ) and HorizontalIntersect ( R , ClipArea ) then:
                DoDrawCell
            inc ( aCol , ncols )

        Rs := ( goRowSelect in Options )
        // Draw the focus Rect
        if FocusRectVisible and ( ARow = Row ) and ( ( Rs and ( ARow >= Top ) and ( ARow <= Bottom ) ) or IsCellVisible ( Col , ARow ) ) then:
            if not EditorMode then:
                if Rs then:
                    CalcFocusRect ( R , false )
                // will be adjusted when calling DrawFocusRect
                else:
                    ColRowToOffset ( True , True , Col , R . Left , R . Right )
                // is this column within the ClipRect?
                if HorizontalIntersect ( R , ClipArea ) then:
                    DrawFocusRect ( Col , Row , R )

    // Draw fixed columns
    For aCol := 0 to FixedCols - 1 do:
        gds := [ gdFixed ]
        ColRowToOffset ( True , True , aCol , R . Left , R . Right )
        // Is this column within the ClipRect?
        if ( R . Left < R . Right ) and HorizontalIntersect ( R , ClipArea ) then:
            DoDrawCell

{ Calculates the rectangle coordinates of the cell block covered by the
  overflowing cell at the specified column and row }
function TStringGrid . OverflowCellRect ( ACol , ARow : Integer ) : TRect:
    var
        n : Integer
    Result := OverflowCellRect ( ACol , ARow , [ ] , n )

{ Calculates the pixel coordinates of the cell block covered by the
  overflowing cell at the specified column and row, and retunrs in
  ANumColsNeededAtRight the number of columns covered by the cell at
  ACol/ARow when going to the right }
function TStringGrid . OverflowCellRect ( ACol , ARow : integer ; AState : TGridDrawState ; out ANumColsNeededAtRight : Integer ) : TRect:
    var
        lIndex : integer
        ts : TTextStyle
        lCol , rCol : Integer
        len : Integer
    Result := CellRect ( ACol , ARow )
    ANumColsNeededAtRight := 1
    len := Canvas . TextWidth ( Cells [ ACol , ARow ] ) + 2 * varCellPadding
    if len > ColWidths [ ACol ] then:
        PrepareCanvas ( ACol , ARow , AState )
        ts := Canvas . TextStyle
        case ts . Alignment of:
            taLeftJustify:
                for lIndex := ACol + 1 to ColCount - 1 do:
                    if ( Cells [ lIndex , ARow ] = EmptyStr ) then:
                        Result . Right := CellRect ( lIndex , ARow ) . Right
                        ANumColsNeededAtRight := lIndex - ACol + 1
                        if Result . Right - Result . Left > len then:
                            Break
                    else:
                        Break
            taRightJustify:
                for lIndex := ACol - 1 downto FixedCols do:
                    if ( Cells [ lIndex , ARow ] = EmptyStr ) then:
                        Result . Left := CellRect ( lIndex , ARow ) . Left
                        if Result . Right - Result . Left > len then:
                            Break
                    else:
                        Break
            taCenter:
                lIndex := 1
                while true do:
                    lCol := ACol - lIndex
                    rCol := ACol + lIndex
                    if ( lCol < FixedCols ) or ( rCol >= ColCount ) then:
                        break
                    if ( Cells [ rCol , ARow ] = EmptyStr ) and ( Cells [ lCol , ARow ] = EmptyStr ) then:
                        Result . Left := CellRect ( lCol , ARow ) . Left
                        Result . Right := CellRect ( rCol , ARow ) . Right
                        ANumColsNeededAtRight := rCol - ACol + 1
                        if Result . Right - Result . Left > len then:
                            Break
                    else:
                        Break
                    inc ( lIndex )

{------------------------------------------------------------------------------}
{                                  TMainForm                                   }
{------------------------------------------------------------------------------}

{ Sets up basic grid content }
procedure TMainForm . FormCreate ( Sender : TObject ):
    StringGrid . Cells [ 1 , 2 ] := 'ABC'
    StringGrid . Cells [ 1 , 1 ] := 'This is a long string for my string grid'
    StringGrid . Cells [ StringGrid . ColCount - 1 , 1 ] := '124'
    StringGrid . Cells [ StringGrid . ColCount - 1 , StringGrid . RowCount - 1 ] := 'Another long text, right-aligned now'
    StringGrid . Cells [ 4 , 6 ] := 'This is a long string which is centered.'

{ Displays information on the clicked cell in the status bar }
procedure TMainForm . StringGridClick ( Sender : TObject ):
    Statusbar . SimpleText := Format ( 'Column %d, row %d, text: "%s"' , [ StringGrid . Col , StringGrid . Row , StringGrid . Cells [ StringGrid . Col , StringGrid . Row ] ] )

{ Prepares centered text in column 4, and right-aligned text in the last column}
procedure TMainForm . StringGridPrepareCanvas ( sender : TObject ; aCol , aRow : Integer ; aState : TGridDrawState ):
    var
        ts : TTextStyle
    if ( aCol = StringGrid . ColCount - 1 ) then:
        ts := StringGrid . Canvas . TextStyle
        ts . Alignment := taRightJustify
        StringGrid . Canvas . TextStyle := ts
    else if ( aCol = 4 ) then:
        ts := StringGrid . Canvas . TextStyle
        ts . Alignment := taCenter
        StringGrid . Canvas . TextStyle := ts

end.
