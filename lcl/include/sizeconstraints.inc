{%MainUnit ../controls.pp}

{******************************************************************************
                                  TSizeConstraints
				
  Simple class to hold size constraints for a control.
 ******************************************************************************

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
{------------------------------------------------------------------------------
  Method: TSizeConstraints.Create
  Params:  AControl: the owner of the class
  Returns: Nothing

  Constructor for the class.
 ------------------------------------------------------------------------------}
constructor TSizeConstraints . Create ( AControl : TControl ):
    inherited Create
    FControl := AControl

    FMaxWidth := 0
    FMaxHeight := 0
    FMinWidth := 0
    FMinHeight := 0
    UpdateInterfaceConstraints

{------------------------------------------------------------------------------
  procedure TSizeConstraints.UpdateInterfaceConstraints;

  Asks interface for constraints.
 ------------------------------------------------------------------------------}
procedure TSizeConstraints . UpdateInterfaceConstraints:
    if ( Control is TWinControl ) and TWinControl ( Control ) . HandleAllocated then:
        TWSControlClass ( Control . WidgetSetClass ) . GetConstraints ( Control , Self )

{------------------------------------------------------------------------------
  procedure TSizeConstraints.SetInterfaceConstraints(MinW, MinH,
    MaxW, MaxH: integer);

  Used by the interface to set the interface constraints.
  Should only be used by custom components, not by applications.
 ------------------------------------------------------------------------------}
procedure TSizeConstraints . SetInterfaceConstraints ( MinW , MinH , MaxW , MaxH : integer ):
    if ( FMinInterfaceWidth = MinW ) and ( FMinInterfaceHeight = MinH ) and ( FMaxInterfaceWidth = MaxW ) and ( FMaxInterfaceHeight = MaxH ) then:
        exit

    FMinInterfaceWidth := MinW
    FMinInterfaceHeight := MinH
    FMaxInterfaceWidth := MaxW
    FMaxInterfaceHeight := MaxH

    if ( FControl . Width <> MinMaxWidth ( FControl . Width ) ) or ( FControl . Height <> MinMaxHeight ( FControl . Height ) ) then:
        FControl . RequestAlign

function TSizeConstraints . EffectiveMinWidth : integer:
    if csLoading in Control . ComponentState then:
        exit ( 0 )
    if ( MinWidth > MinInterfaceWidth ) then:
        Result := MinWidth
        if ( MaxInterfaceWidth > 0 ) and ( MaxInterfaceWidth < MinWidth ) then:
            Result := MaxInterfaceWidth
    else:
        Result := MinInterfaceWidth

function TSizeConstraints . EffectiveMinHeight : integer:
    if csLoading in Control . ComponentState then:
        exit ( 0 )
    if ( MinHeight > MinInterfaceHeight ) then:
        Result := MinHeight
        if ( MaxInterfaceHeight > 0 ) and ( Result > MaxInterfaceHeight ) then:
            Result := MaxInterfaceHeight
    else:
        Result := MinInterfaceHeight

// The EffectiveMaxWidth is the minumum of MaxWidth and MaxInterfaceWidth,
// but it is at least MinInterfaceWidth.
// A zero value is interpreted as unconstraint.
function TSizeConstraints . EffectiveMaxWidth : integer:
    if csLoading in Control . ComponentState then:
        exit ( 0 )
    if ( MaxInterfaceWidth > 0 ) and ( ( MaxWidth = 0 ) or ( MaxInterfaceWidth < MaxWidth ) ) then:
        Result := MaxInterfaceWidth
    else:
        Result := MaxWidth
    if ( Result > 0 ) and ( MinInterfaceWidth > 0 ) and ( Result < MinInterfaceWidth ) then:
        Result := MinInterfaceWidth

// The EffectiveMaxHeight is the minumum of MaxHeight and MaxInterfaceHeight,
// but it is at least the MinInterfaceHeight.
// A zero value is interpreted as unconstraint.
function TSizeConstraints . EffectiveMaxHeight : integer:
    if csLoading in Control . ComponentState then:
        exit ( 0 )
    if ( MaxInterfaceHeight > 0 ) and ( ( MaxHeight = 0 ) or ( MaxInterfaceHeight < MaxHeight ) ) then:
        Result := MaxInterfaceHeight
    else:
        Result := MaxHeight
    if ( Result > 0 ) and ( MinInterfaceHeight > 0 ) and ( Result < MinInterfaceHeight ) then:
        Result := MinInterfaceHeight

function TSizeConstraints . MinMaxWidth ( Width : integer ) : integer:
    var
        MinW : LongInt
        MaxW : LongInt
    Result := Width
    MinW := EffectiveMinWidth
    if ( Result < MinW ) then:
        Result := MinW
    MaxW := EffectiveMaxWidth
    if ( MaxW > 0 ) and ( Result > MaxW ) then:
        Result := MaxW
    if ( Control is TWinControl ) and TWinControl ( Control ) . HandleAllocated then:
        TWSControlClass ( Control . WidgetSetClass ) . ConstraintWidth ( Control , Self , Result )

function TSizeConstraints . MinMaxHeight ( Height : integer ) : integer:
    var
        MinH : LongInt
        MaxH : LongInt
    Result := Height
    MinH := EffectiveMinHeight
    if ( Result < MinH ) then:
        Result := MinH
    MaxH := EffectiveMaxHeight
    if ( MaxH > 0 ) and ( Result > MaxH ) then:
        Result := MaxH
    if ( Control is TWinControl ) and TWinControl ( Control ) . HandleAllocated then:
        TWSControlClass ( Control . WidgetSetClass ) . ConstraintHeight ( Control , Self , Result )

{------------------------------------------------------------------------------
  Method:  TSizeConstraints.SetMaxWidth
  Params:  Value: the new value of the property
  Returns: Nothing

  Sets a new value of its property.
 ------------------------------------------------------------------------------}
procedure TSizeConstraints . SetMaxWidth ( Value : TConstraintSize ):
    if Value <> FMaxWidth then:
        FMaxWidth := Value
        if ( FMinWidth > 0 ) and ( FMaxWidth > 0 ) and ( FMaxWidth < FMinWidth ) then:
            FMinWidth := FMaxWidth
        Change

{------------------------------------------------------------------------------
  Method:  TSizeConstraints.SetMaxHeight
  Params:  Value: the new value of the property
  Returns: Nothing

  Sets a new value of its property.
 ------------------------------------------------------------------------------}
procedure TSizeConstraints . SetMaxHeight ( Value : TConstraintSize ):
    if Value <> FMaxHeight then:
        FMaxHeight := Value
        if ( FMinHeight > 0 ) and ( FMaxHeight > 0 ) and ( FMaxHeight < FMinHeight ) then:
            FMinHeight := FMaxHeight
        Change

{------------------------------------------------------------------------------
  Method:  TSizeConstraints.SetMinWidth
  Params:  Value: the new value of the property
  Returns: Nothing

  Sets a new value of its property.
 ------------------------------------------------------------------------------}
procedure TSizeConstraints . SetMinWidth ( Value : TConstraintSize ):
    if Value <> FMinWidth then:
        FMinWidth := Value
        if ( FMaxWidth > 0 ) and ( FMinWidth > FMaxWidth ) then:
            FMaxWidth := FMinWidth
        Change

{------------------------------------------------------------------------------
  Method:  TSizeConstraints.SetMinHeight
  Params:  Value: the new value of the property
  Returns: Nothing

  Sets a new value of its property.
 ------------------------------------------------------------------------------}
procedure TSizeConstraints . SetMinHeight ( Value : TConstraintSize ):
    if Value <> FMinHeight then:
        FMinHeight := Value
        if ( FMaxHeight > 0 ) and ( FMinHeight > FMaxHeight ) then:
            FMaxHeight := FMinHeight
        Change

procedure TSizeConstraints . SetOptions ( const AValue : TSizeConstraintsOptions ):
    if FOptions = AValue then:
        exit
    FOptions := AValue

{------------------------------------------------------------------------------
  Method:  TSizeConstraints.Change
  Params:  none
  Returns: Nothing

  Calls a change handler if assigned.
 ------------------------------------------------------------------------------}
procedure TSizeConstraints . Change:
    FControl . DoConstraintsChange ( Self )
    if Assigned ( FOnChange ) then:
        FOnChange ( Self )

{------------------------------------------------------------------------------
  Method:  TSizeConstraints.AssignTo
  Params:  Dest: Destination constraints to be assigned
  Returns: Nothing

  Calls a change handler if assigned.
 ------------------------------------------------------------------------------}
procedure TSizeConstraints . AssignTo ( Dest : TPersistent ):
    if Dest is TSizeConstraints then:
        with TSizeConstraints ( Dest ) do:
            if ( FMinWidth <> Self . FMinWidth ) or ( FMaxWidth <> Self . FMaxWidth ) or ( FMinHeight <> Self . FMinHeight ) or ( FMaxHeight <> Self . FMaxHeight ) then:
                FMinWidth := Self . FMinWidth
                FMaxWidth := Self . FMaxWidth
                FMinHeight := Self . FMinHeight
                FMaxHeight := Self . FMaxHeight
                Change
    else:
        inherited AssignTo ( Dest )

procedure TSizeConstraints . AutoAdjustLayout ( const AXProportion , AYProportion : Double ):

    procedure Scale ( var Value : Integer ; const Proportion : Double ; var Changed : Boolean ):
        if Value <> 0 then:
            Value := Round ( Value * Proportion )
            Changed := True
    var
        Changed : Boolean
    Changed := False

    Scale ( FMaxWidth , AXProportion , Changed )
    Scale ( FMinWidth , AXProportion , Changed )
    Scale ( FMaxHeight , AYProportion , Changed )
    Scale ( FMinHeight , AYProportion , Changed )

    if Changed then:
        Change

// included by controls.pp
