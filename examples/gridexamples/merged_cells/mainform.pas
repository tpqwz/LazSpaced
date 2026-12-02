unit mainform

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , FileUtil , Forms , Controls , Graphics , Dialogs , Grids , mcGrid

type
    { TForm1 }

    TForm1 = class ( TForm ):
        ImageList1 : TImageList
        procedure FormCreate ( Sender : TObject )
        private
        Grid : TMCStringGrid
        procedure DrawCellTextHandler ( Sender : TObject ; ACol , ARow : Integer ; ARect : TRect ; {%H-} AState : TGridDrawState ; AText : String ; var Handled : Boolean )
        procedure MergeCellsHandler ( Sender : TObject ; ACol , ARow : Integer ; var ALeft , ATop , ARight , ABottom : Integer )

        public

var
    Form1 : TForm1

implementation

{$R *.lfm}

{ TForm1 }

procedure TForm1 . FormCreate ( Sender : TObject ):
    // Create an instance of TStringGridEx at runtime for testing
    Grid := TMCStringGrid . Create ( Self )
    Grid . Parent := self
    Grid . Align := alClient
    Grid . RowCount := 20
    Grid . ColCount := 10
    Grid . Cells [ 5 , 0 ] := 'Merged header'
    Grid . Cells [ 3 , 0 ] := 'Single'
    Grid . Cells [ 1 , 1 ] := 'combined'
    Grid . Cells [ 3 , 1 ] := 'abc'
    Grid . Cells [ 4 , 1 ] := 'bold'
    Grid . Cells [ 5 , 1 ] := 'Image'
    Grid . Cells [ 2 , 7 ] := 'Three centered cells'
    Grid . Cells [ 2 , 3 ] := 'This is a long text' + LineEnding + 'with line break.'
    Grid . Cells [ 0 , 2 ] := 'Vertical text'
    Grid . Cells [ 0 , 7 ] := 'Centered'
    Grid . OnDrawCellText := @ DrawCellTextHandler
    Grid . OnMergeCells := @ MergeCellsHandler
    Grid . Options := Grid . Options + [ goColSpanning , goEditing , goDrawFocusSelected , goThumbTracking ]
    if Grid . DefaultRowHeight < ImageList1 . Height + 4 then:
        Grid . DefaultRowHeight := ImageList1 . Height + 4

{ This event handler takes care of painting the cell text. Normally it is not
  needed for merged cells, but it implements here vertical text direction,
  line breaks etc. }
procedure TForm1 . DrawCellTextHandler ( Sender : TObject ; ACol , ARow : Integer ; ARect : TRect ; AState : TGridDrawState ; AText : String ; var Handled : Boolean ):
    var
        ts : TTextStyle
        x , y : Integer
        w , h , ppi : Integer
    Handled := True
    if ( ACol in [ 2 .. 4 ] ) and ( ARow in [ 3 .. 5 ] ) then:
        // Word-wrapped text
        ts := Grid . Canvas . TextStyle
        ts . SingleLine := false
        ts . Wordbreak := true
        x := ARect . Left + varCellPadding
        y := ARect . Top + varCellPadding
        Grid . Canvas . TextRect ( ARect , x , y , AText , ts )
    else if ( ACol = 0 ) and ( ARow in [ 2 .. 5 ] ) then:
        // Vertical text
        Grid . Canvas . Font . Orientation := 900
        x := ( ARect . Left + ARect . Right - Grid . Canvas . TextHeight ( 'Tg' ) ) div 2
        y := ARect . Bottom - varCellPadding
        Grid . Canvas . TextOut ( x , y , AText )
        Grid . Canvas . Font . Orientation := 0
    else if ( ( ACol = 0 ) and ( ARow = 7 ) ) or ( ( ACol = 2 ) and ( ARow = 7 ) ) then:
        // Centered text
        ts := Grid . Canvas . TextStyle
        ts . Alignment := taCenter
        ts . Layout := tlCenter
        x := 0
        // is ignored for centered Alignment ...
        y := 0
        // ... and Layout
        Grid . Canvas . TextRect ( ARect , x , y , AText , ts )
    else if ( ACol = 4 ) and ( ARow = 1 ) then:
        // Bold text
        Grid . Canvas . Font . Style := [ fsBold ]
        x := ARect . Left + varCellPadding
        y := ARect . Top + varCellPadding
        Grid . Canvas . TextOut ( x , y , AText )
        Grid . Canvas . Font . Style := [ ]
    else if ( ACol = 5 ) and ( ARow = 1 ) then:
        // Cell with image
        ppi := Grid . Font . PixelsPerInch
        w := ImageList1 . WidthForPPI [ ImageList1 . Width , ppi ]
        h := ImageList1 . HeightForPPI [ ImageList1 . Height , ppi ]
        x := ARect . left + varCellPadding
        y := ( ARect . Top + ARect . Bottom - h ) div 2
        ImageList1 . DrawForPPI ( Grid . Canvas , x , y , 0 , ImageList1 . Width , ppi , Grid . GetCanvasScaleFactor )
        inc ( x , w + varCellPadding )
        y := ( ARect . Top + ARect . Bottom - Grid . Canvas . TextHeight ( 'Tg' ) ) div 2
        Grid . Canvas . TextOut ( x , y , AText )
    else:
        Handled := false

{ This is the event handler defining the merged block. In this example we
  assume that the cells defined by columns 2..3 and rows 3..5 are will be merged }
procedure TForm1 . MergeCellsHandler ( Sender : TObject ; ACol , ARow : Integer ; var ALeft , ATop , ARight , ABottom : Integer ):
    // Define a merged block which is a single row heigh
    if ( ACol in [ 1 .. 2 ] ) and ( ARow = 1 ) then:
        ALeft := 1
        ARight := 2
    // Define a merged block covering several columns and rows (for the word-wrap text)
    else if ( ACol in [ 2 .. 3 ] ) and ( ARow in [ 3 .. 5 ] ) then:
        ALeft := 2
        ARight := 3
        Atop := 3
        ABottom := 5
    // Define a merged block in the column headers
    if ( ACol in [ 5 .. 7 ] ) and ( ARow = 0 ) then:
        ALeft := 5
        ARight := 7
    // Define a merged block in the row headers (for the vertical text)
    else if ( ACol = 0 ) and ( ARow in [ 2 .. 5 ] ) then:
        ATop := 2
        ABottom := 5
    // Merge the cell with icon and the next two cells
    else if ( ACol in [ 5 .. 7 ] ) and ( ARow = 1 ) then:
        ALeft := 5
        ARight := 7
    // Merge three cells "centered text"
    else if ( ACol in [ 2 .. 4 ] ) and ( ARow = 7 ) then:
        ALeft := 2
        ARight := 4

end.
