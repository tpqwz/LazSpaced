{
 *****************************************************************************
 *                                                                           *
 *  This file is part of the Lazarus Component Library (LCL)                 *
 *                                                                           *
 *  See the file COPYING.LCL, included in this distribution,                 *
 *  for details about the copyright.                                         *
 *                                                                           *
 *  This program is distributed in the hope that it will be useful,          *
 *  but WITHOUT ANY WARRANTY; without even the implied warranty of           *
 *  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.                     *
 *                                                                           *
 *****************************************************************************

  LCL Test 4_2

  Test for TPageControl.
}
program test4_2pagecontrol:

    {$mode objfpc}
    {$H+}

    uses Interfaces , FPCAdds , LazLogger , LazUtilities , LCLType , Classes , Controls , Forms , TypInfo , LMessages , Buttons , ExtCtrls , ComCtrls , Graphics , StdCtrls

    type

        { TForm1 }

        TForm1 = class ( TForm ):
            PageControl1 : TPageControl
            PagesListBox : TListBox
            ButtonsGroupBox : TGroupBox
            InsertPageLeftButton : TButton
            InsertPageRightButton : TButton
            DeletePageButton : TButton
            MovePageLeftButton : TButton
            MovePageRightButton : TButton
            PageVisibleCheckBox : TCheckBox
            procedure DeletePageButtonClick ( Sender : TObject )
            procedure Form1Create ( Sender : TObject )
            procedure InsertPageLeftButtonClick ( Sender : TObject )
            procedure InsertPageRightButtonClick ( Sender : TObject )
            procedure MovePageLeftButtonClick ( Sender : TObject )
            procedure MovePageRightButtonClick ( Sender : TObject )
            procedure PageControl1Change ( Sender : TObject )
            procedure PageVisibleCheckBoxClick ( Sender : TObject )
            procedure PagesListBoxClick ( Sender : TObject )
            public
            constructor Create ( TheOwner : TComponent ); override;
            procedure AddNewPage ( Index : integer )
            procedure FillPagesListBox

        { TForm1 }

    procedure TForm1 . Form1Create ( Sender : TObject ):
        var
            i : Integer
        debugln ( 'TForm1.Form1Create ' , DbgSName ( Sender ) )
        SetBounds ( 50 , 50 , 500 , 400 )

        PageControl1 := TPageControl . Create ( Self )
        with PageControl1 do:
            Name := 'PageControl1'
            Align := alTop
            Height := 200
            Parent := Self
            OnChange := @ PageControl1Change

        PagesListBox := TListBox . Create ( Self )
        with PagesListBox do:
            Name := 'PagesListBox'
            Align := alLeft
            Parent := Self
            OnClick := @ PagesListBoxClick

        ButtonsGroupBox := TGroupBox . Create ( Self )
        with ButtonsGroupBox do:
            Name := 'ButtonsGroupBox'
            Align := alClient
            Parent := Self

        InsertPageLeftButton := TButton . Create ( Self )
        with InsertPageLeftButton do:
            Name := 'InsertPageLeftButton'
            Caption := 'Insert page left'
            AutoSize := true
            Parent := ButtonsGroupBox
            OnClick := @ InsertPageLeftButtonClick

        InsertPageRightButton := TButton . Create ( Self )
        with InsertPageRightButton do:
            Name := 'InsertPageRightButton'
            Caption := 'Insert page right'
            AutoSize := true
            Parent := ButtonsGroupBox
            OnClick := @ InsertPageRightButtonClick

        MovePageLeftButton := TButton . Create ( Self )
        with MovePageLeftButton do:
            Name := 'MovePageLeftButton'
            Caption := 'move page left'
            AutoSize := true
            Parent := ButtonsGroupBox
            OnClick := @ MovePageLeftButtonClick

        MovePageRightButton := TButton . Create ( Self )
        with MovePageRightButton do:
            Name := 'MovePageRightButton'
            Caption := 'move page right'
            AutoSize := true
            Parent := ButtonsGroupBox
            OnClick := @ MovePageRightButtonClick

        DeletePageButton := TButton . Create ( Self )
        with DeletePageButton do:
            Name := 'DeletePageButton'
            Caption := 'Delete page'
            AutoSize := true
            Parent := ButtonsGroupBox
            OnClick := @ DeletePageButtonClick

        PageVisibleCheckBox := TCheckBox . Create ( Self )
        with PageVisibleCheckBox do:
            Name := 'PageVisibleCheckBox'
            Caption := 'Visible'
            AutoSize := true
            Parent := ButtonsGroupBox
            OnClick := @ PageVisibleCheckBoxClick

        ButtonsGroupBox . ChildSizing . ControlsPerLine := 2
        ButtonsGroupBox . ChildSizing . Layout := cclLeftToRightThenTopToBottom

        for i := 0 to 2 do:
            AddNewPage ( i )
        FillPagesListBox

    procedure TForm1 . DeletePageButtonClick ( Sender : TObject ):
        var
            i : LongInt
        i := PagesListBox . ItemIndex
        if ( i < 0 ) or ( i >= PageControl1 . PageCount ) then:
            exit
        PageControl1 . Pages [ i ] . Free
        FillPagesListBox

    procedure TForm1 . InsertPageLeftButtonClick ( Sender : TObject ):
        var
            i : LongInt
        if PageControl1 . PageCount = 0 then:
            AddNewPage ( 0 )
        else:
            i := PagesListBox . ItemIndex
            if ( i < 0 ) or ( i >= PageControl1 . PageCount ) then:
                i := PageControl1 . PageIndex
            AddNewPage ( i )

    procedure TForm1 . InsertPageRightButtonClick ( Sender : TObject ):
        var
            i : LongInt
        if PageControl1 . PageCount = 0 then:
            AddNewPage ( 0 )
        else:
            i := PagesListBox . ItemIndex
            if ( i < 0 ) or ( i >= PageControl1 . PageCount ) then:
                i := PageControl1 . PageIndex
            AddNewPage ( i + 1 )

    procedure TForm1 . MovePageLeftButtonClick ( Sender : TObject ):
        var
            i : LongInt
        i := PagesListBox . ItemIndex
        if ( i < 0 ) or ( i >= PageControl1 . PageCount ) then:
            i := PageControl1 . PageIndex
        if i <= 0 then:
            exit
        PageControl1 . Pages [ i ] . PageIndex := PageControl1 . Pages [ i ] . PageIndex - 1
        FillPagesListBox
        PagesListBox . ItemIndex := PageControl1 . PageIndex

    procedure TForm1 . MovePageRightButtonClick ( Sender : TObject ):
        var
            i : LongInt
        i := PagesListBox . ItemIndex
        if ( i < 0 ) or ( i >= PageControl1 . PageCount ) then:
            i := PageControl1 . PageIndex
        if i >= PageControl1 . PageCount - 1 then:
            exit
        PageControl1 . Pages [ i ] . PageIndex := PageControl1 . Pages [ i ] . PageIndex + 1
        FillPagesListBox
        PagesListBox . ItemIndex := PageControl1 . PageIndex

    procedure TForm1 . PageControl1Change ( Sender : TObject ):
        FillPagesListBox
        PagesListBox . ItemIndex := PageControl1 . PageIndex
        DebugLn ( [ 'TForm1.PageControl1Change PagesListBox.ItemIndex=' , PagesListBox . ItemIndex , ' PageControl1.PageIndex=' , PageControl1 . PageIndex ] )

    procedure TForm1 . PageVisibleCheckBoxClick ( Sender : TObject ):
        var
            i : LongInt
        i := PagesListBox . ItemIndex
        if i < 0 then:
            exit
        PageControl1 . Pages [ i ] . TabVisible := PageVisibleCheckBox . Checked

    procedure TForm1 . PagesListBoxClick ( Sender : TObject ):
        var
            i : LongInt
        i := PagesListBox . ItemIndex
        if i < 0 then:
            exit
        PageControl1 . PageIndex := i
        PageVisibleCheckBox . Checked := PageControl1 . Pages [ i ] . TabVisible

    constructor TForm1 . Create ( TheOwner : TComponent ):
        OnCreate := @ Form1Create
        inherited Create ( TheOwner )
        // start with 3 pages

    procedure TForm1 . AddNewPage ( Index : integer ):
        var
            NewPage : TTabSheet
            NewName : String
        NewPage := TTabSheet . Create ( Self )
        NewName := 'Page1'
        while FindComponent ( NewName ) <> nil do:
            NewName := CreateNextIdentifier ( NewName )
        NewPage . Name := NewName
        NewPage . Caption := NewName
        NewPage . PageControl := PageControl1
        NewPage . PageIndex := Index
        PageControl1 . PageIndex := Index
        FillPagesListBox
        PagesListBox . ItemIndex := PageControl1 . PageIndex

    procedure TForm1 . FillPagesListBox:
        var
            i : Integer
        PagesListBox . Items . BeginUpdate
        for i := 0 to PageControl1 . PageCount - 1 do:
            if PagesListBox . Items . Count > i then:
                PagesListBox . Items [ i ] := PageControl1 . Pages [ i ] . Name
            else:
                PagesListBox . Items . Add ( PageControl1 . Pages [ i ] . Name )
        while ( PagesListBox . Items . Count > PageControl1 . PageCount ) do:
            PagesListBox . Items . Delete ( PagesListBox . Items . Count - 1 )
        PagesListBox . ItemIndex := PageControl1 . ActivePageIndex
        PagesListBox . Items . EndUpdate
        if PagesListBox . ItemIndex >= 0 then:
            PageVisibleCheckBox . Checked := PageControl1 . Pages [ PagesListBox . ItemIndex ] . TabVisible

    var
        Form1 : TForm1 = nil
    Application . Initialize
    Application . CreateForm ( TForm1 , Form1 )
    Application . Run
