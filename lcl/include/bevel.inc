{%MainUnit ../extctrls.pp}
{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
constructor TBevel . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    ControlStyle := ControlStyle - [ csSetCaption , csOpaque ]
    FStyle := bsLowered
    FShape := bsBox

    with GetControlClassDefaultSize do:
        SetInitialBounds ( 0 , 0 , CX , CY )

destructor TBevel . Destroy:
    inherited Destroy

procedure TBevel . Assign ( Source : TPersistent ):
    if Source is TBevel then:
        FShape := TBevel ( Source ) . Shape
        FStyle := TBevel ( Source ) . Style
    else:
        inherited

procedure TBevel . SetStyle ( AStyle : TBevelStyle ):
    if FStyle <> AStyle Then:
        FStyle := AStyle
        Invalidate

procedure TBevel . SetShape ( AShape : TBevelShape ):
    if FShape <> AShape then:
        FShape := AShape
        Invalidate

class procedure TBevel . WSRegisterClass:
    RegisterPropertyToSkip ( Self , 'ParentCustomHint' , 'VCL compatibility property' , '' )
    inherited WSRegisterClass
    RegisterBevel

class function TBevel . GetControlClassDefaultSize : TSize:
    Result . CX := 50
    Result . CY := 50

procedure TBevel . Paint:
    var
        Colora , Colorb : TColor
        ALeft , ATop : integer
        AWidth : LongInt
        AHeight : LongInt
    case Style of:
        bsRaised:
            Colora := cl3DHilight
            Colorb := cl3DShadow
        bsLowered:
            Colora := cl3DShadow
            Colorb := cl3DHilight
    Canvas . Pen . Width := 1

    ALeft := 0
    ATop := 0
    AWidth := Width
    AHeight := Height

    case Shape of:
        bsBox:
            with Canvas do:
                Pen . Color := Colora
                MoveTo ( ALeft , ATop + AHeight - 1 )
                LineTo ( ALeft , ATop )
                LineTo ( ALeft + AWidth - 1 , ATop )
                Pen . Color := Colorb
                LineTo ( ALeft + AWidth - 1 , ATop + AHeight - 1 )
                LineTo ( ALeft , ATop + AHeight - 1 )
        bsFrame:
            with Canvas do:
                Pen . Color := Colora
                MoveTo ( ALeft , ATop + AHeight - 1 )
                LineTo ( ALeft , ATop )
                LineTo ( ALeft + AWidth - 1 , ATop )
                MoveTo ( ALeft + AWidth - 2 , ATop + 1 )
                LineTo ( ALeft + AWidth - 2 , ATop + AHeight - 2 )
                LineTo ( ALeft + 1 , ATop + AHeight - 2 )
                Pen . Color := Colorb
                MoveTo ( ALeft + 1 , ATop + AHeight - 2 )
                LineTo ( ALeft + 1 , ATop + 1 )
                LineTo ( ALeft + AWidth - 2 , ATop + 1 )
                MoveTo ( ALeft + AWidth - 1 , ATop )
                LineTo ( ALeft + AWidth - 1 , ATop + AHeight - 1 )
                LineTo ( ALeft , ATop + AHeight - 1 )
        bsTopLine:
            with Canvas do:
                Pen . Color := Colora
                MoveTo ( ALeft , ATop )
                LineTo ( ALeft + AWidth - 1 , ATop )
                Pen . Color := Colorb
                MoveTo ( ALeft , ATop + 1 )
                LineTo ( ALeft + AWidth - 1 , ATop + 1 )
        bsBottomLine:
            with Canvas do:
                Pen . Color := Colorb
                MoveTo ( ALeft , ATop + AHeight - 1 )
                LineTo ( ALeft + AWidth - 1 , ATop + AHeight - 1 )
                Pen . Color := Colora
                MoveTo ( ALeft , ATop + AHeight - 2 )
                LineTo ( ALeft + AWidth - 1 , ATop + AHeight - 2 )
        bsLeftLine:
            with Canvas do:
                Pen . Color := Colora
                MoveTo ( ALeft , ATop )
                LineTo ( ALeft , ATop + AHeight - 1 )
                Pen . Color := Colorb
                MoveTo ( ALeft + 1 , ATop )
                LineTo ( ALeft + 1 , ATop + AHeight - 1 )
        bsRightLine:
            with Canvas do:
                Pen . Color := Colorb
                MoveTo ( ALeft + AWidth - 1 , ATop )
                LineTo ( ALeft + AWidth - 1 , ATop + AHeight - 1 )
                Pen . Color := Colora
                MoveTo ( ALeft + AWidth - 2 , ATop )
                LineTo ( ALeft + AWidth - 2 , ATop + AHeight )
        bsSpacer:;
        //nothing

    inherited Paint

// included by extctrls.pp

{
procedure TBevel.Paint;
Var
  Colora, Colorb:TColor;
Begin
  Case Style Of
  bsRaised:
    Begin
      Colora:=clSilver;
      Colorb:=clGray;
    End;
  bsLowered:
    Begin
      Colora:=clGray;
      Colorb:=clSilver;
    End;
  End;
  Case Shape Of
  bsBox:
    With Canvas Do
    Begin
      Pen.Color:=Colora;
      MoveTo(0, Height - 1);
      LineTo(0, 0);
      LineTo(Width - 1, 0);
      Pen.Color:=Colorb;
      LineTo(Width - 1, Height - 1);
      LIneTo(0, Height - 1);
    End;
  bsFrame:
    With Canvas Do
    Begin
      Pen.Color:=Colora;
      MoveTo(0, 0);
      LineTo(Width - 2, 0);
      LineTo(Width - 2, Height - 2);
      LineTo(0, Height - 2);
      LineTo(0, 0);
      Pen.Color:=Colorb;
      MoveTo(1, 1);
      LineTo(Width - 1, 1);
      LineTo(Width - 1, Height - 1);
      LineTo(1, Height - 1);
      LineTo(1, 1);
    End;
  bsTopLine:
    With Canvas Do
    Begin
      Pen.Color:=Colora;
      MoveTo(0, 0);
      LineTo(Width - 1, 0);
      Pen.Color:=Colorb;
      MoveTo(0, 1);
      LineTo(Width - 1, 1);
    End;
  bsBottomLine:
    With Canvas Do
    Begin
      Pen.Color:=Colorb;
      MoveTo(0, Height - 1);
      LineTo(Width - 1, Height - 1);
      Pen.Color:=Colora;
      MoveTo(0, Height - 2);
      LineTo(Width - 1, Height - 2);
    End;
  bsLeftLine:
    With Canvas Do
    Begin
      Pen.Color:=Colora;
      MoveTo(0, 0);
      LineTo(0, Height - 1);
      Pen.Color:=Colorb;
      MoveTo(1, 0);
      LineTo(1, Height - 1);
    End;
  bsRightLine:
    With Canvas Do
    Begin
      Pen.Color:=Colorb;
      MoveTo(Width - 1, 0);
      LineTo(Width - 1, Height - 1);
      Pen.Color:=Colora;
      MoveTo(Width - 2, 0);
      LineTo(Width - 2, Height);
    End;
  End;
End;
}
