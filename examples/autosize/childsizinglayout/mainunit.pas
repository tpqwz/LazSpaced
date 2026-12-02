{ Copyright (C) 2005 Mattias Gaertner

  This source is free software; you can redistribute it and/or modifyit under
  the terms of the GNU General Public License as published bythe Free Software
  Foundation; either version 2 of the License, or(at your option) any later
  version.

  This code is distributed in the hope that it will be useful, butWITHOUT ANY
  WARRANTY; without even the implied warranty ofMERCHANTABILITY or FITNESS FOR
  A PARTICULAR PURPOSE.  See the GNUGeneral Public License for more details.

  A copy of the GNU General Public License is available on the WorldWide Web
  at <http://www.gnu.org/copyleft/gpl.html>. You can alsoobtain it by writing
  to the Free Software Foundation,Inc., 51 Franklin Street - Fifth Floor,
  Boston, MA 02110-1335, USA.

  ---------------------------------------------------------------------------
  Abstract:
    Demonstrates LCL TWinControl.ChildSizing.Layout property.
}
unit MainUnit

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , StdCtrls , Buttons , RTTICtrls , ExtCtrls , RTTIGrids

type

    { TChildsizingLayoutDemoForm }

    TChildsizingLayoutDemoForm = class ( TForm ):
        ChildSizingGroupBox : TGroupBox
        LayoutGroupBox : TGroupBox
        LayoutLabel : TLabel
        LayoutTIRadioGroup : TTIRadioGroup
        ButtonCountRadioGroup : TRadioGroup
        ControlsPerLineTIRadioGroup : TTIRadioGroup
        ChildSizingTIPropertyGrid : TTIPropertyGrid
        procedure ButtonCountRadioGroupClick ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        private
        public
        procedure SetButtonCount ( NewCount : integer )

var
    ChildsizingLayoutDemoForm : TChildsizingLayoutDemoForm

implementation

{$R *.lfm}

{ TChildsizingLayoutDemoForm }

procedure TChildsizingLayoutDemoForm . FormCreate ( Sender : TObject ):
    LayoutTIRadioGroup . Link . SetObjectAndProperty ( LayoutGroupBox . ChildSizing , 'Layout' )
    ControlsPerLineTIRadioGroup . Link . SetObjectAndProperty ( LayoutGroupBox . ChildSizing , 'ControlsPerLine' )
    ChildSizingTIPropertyGrid . TIObject := LayoutGroupBox . ChildSizing

    SetButtonCount ( 3 )

procedure TChildsizingLayoutDemoForm . SetButtonCount ( NewCount : integer ):
    var
        i : Integer
        x : Integer
    if NewCount = LayoutGroupBox . ControlCount then:
        exit
    if ButtonCountRadioGroup . Items . IndexOf ( IntToStr ( NewCount ) ) < 0 then:
        NewCount := StrToIntDef ( ButtonCountRadioGroup . Items [ 2 ] , 3 )

    LayoutGroupBox . DisableAlign
    // create buttons
    for i := 0 to NewCount - 1 do:
        if LayoutGroupBox . ControlCount = i then:
            with TButton . Create ( Self ) do:
                if LayoutGroupBox . ChildSizing . Layout = cclNone then:
                    x := i * 20
                    SetBounds ( x , x , Width , Height )
                Name := 'Button' + IntToStr ( i )
                Parent := LayoutGroupBox
        // set a caption of various length
        LayoutGroupBox . Controls [ i ] . Caption := copy ( LayoutGroupBox . Controls [ i ] . Name , 1 , ( i mod 5 ) + 3 )
    // free unneeded buttons
    while LayoutGroupBox . ControlCount > NewCount do:
        LayoutGroupBox . Controls [ LayoutGroupBox . ControlCount - 1 ] . Free
    LayoutGroupBox . EnableAlign

    // make sure ButtonCountRadioGroup shows the correct count
    ButtonCountRadioGroup . ItemIndex := ButtonCountRadioGroup . Items . IndexOf ( IntToStr ( NewCount ) )

procedure TChildsizingLayoutDemoForm . ButtonCountRadioGroupClick ( Sender : TObject ):
    SetButtonCount ( StrToIntDef ( ButtonCountRadioGroup . Items [ ButtonCountRadioGroup . ItemIndex ] , 3 ) )

end.
