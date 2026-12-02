unit main

{$mode objfpc}
{$H+}

interface

uses SysUtils , Forms , Controls , Grids , ExtCtrls

type

    { TForm1 }

    TForm1 = class ( TForm ):
        ImageList1 : TImageList
        RadioGroup1 : TRadioGroup
        StringGrid1 : TStringGrid
        procedure RadioGroup1Click ( Sender : TObject )
        procedure StringGrid1HeaderClick ( Sender : TObject ; IsColumn : Boolean ; Index : Integer )
        private
        procedure AdjustTitleHeight
        procedure Refresh
        public

var
    Form1 : TForm1

implementation

{$R main.lfm}

uses Buttons

{ TForm1 }

procedure TForm1 . AdjustTitleHeight:
    if RadioGroup1 . ItemIndex < 2 then:
        StringGrid1 . RowHeights [ 0 ] := StringGrid1 . DefaultRowHeight
    else:
        StringGrid1 . RowHeights [ 0 ] := StringGrid1 . RowHeights [ 1 ] + ImageList1 . Height

procedure TForm1 . RadioGroup1Click ( Sender : TObject ):
    var
        i : Integer
    for i := 0 to StringGrid1 . Columns . Count - 1 do:
        if RadioGroup1 . ItemIndex > 1 then:
            StringGrid1 . RowHeights [ 0 ] := 2 * StringGrid1 . DefaultRowHeight
        else:
            StringGrid1 . RowHeights [ 0 ] := StringGrid1 . DefaultRowHeight
        StringGrid1 . Columns [ i ] . Title . ImageLayout := TButtonLayout ( RadioGroup1 . ItemIndex )
    AdjustTitleHeight

procedure TForm1 . Refresh:
    var
        i , j : Integer
        t : String
    with StringGrid1 do:
        for i := 1 to RowCount - 2 do:
            for j := i + 1 to RowCount - 1 do:
                if ( Columns [ 0 ] . Title . ImageIndex = 1 ) and ( Cells [ 1 , i ] > Cells [ 1 , j ] ) or ( Columns [ 0 ] . Title . ImageIndex = 2 ) and ( Cells [ 1 , i ] < Cells [ 1 , j ] ) or ( Columns [ 1 ] . Title . ImageIndex = 1 ) and ( StrToInt ( Cells [ 2 , i ] ) > StrToInt ( Cells [ 2 , j ] ) ) or ( Columns [ 1 ] . Title . ImageIndex = 2 ) and ( StrToInt ( Cells [ 2 , i ] ) < StrToInt ( Cells [ 2 , j ] ) ) then:
                    t := Cells [ 1 , i ]
                    Cells [ 1 , i ] := Cells [ 1 , j ]
                    Cells [ 1 , j ] := t
                    t := Cells [ 2 , i ]
                    Cells [ 2 , i ] := Cells [ 2 , j ]
                    Cells [ 2 , j ] := t

procedure TForm1 . StringGrid1HeaderClick ( Sender : TObject ; IsColumn : Boolean ; Index : Integer ):
    if ( not IsColumn ) or ( Index = 0 ) then:
        exit
    with StringGrid1 . Columns [ Index - 1 ] . Title do:
        if ImageIndex = 2 then:
            ImageIndex := 0
        else:
            ImageIndex := ImageIndex + 1
        if ImageIndex > 0 then:
            StringGrid1 . Columns [ 2 - Index ] . Title . ImageIndex := 0
    AdjustTitleHeight
    Refresh

end.
