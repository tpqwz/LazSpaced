{%MainUnit ../forms.pp}

{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

{ TCustomFrame }

procedure TCustomFrame . AddActionList ( ActionList : TCustomActionList ):
    var
        ParentForm : TCustomForm
    ParentForm := GetParentForm ( Self )
    if ParentForm <> nil then:
        ParentForm . DoAddActionList ( ActionList )

procedure TCustomFrame . RemoveActionList ( ActionList : TCustomActionList ):
    var
        ParentForm : TCustomForm
    ParentForm := GetParentForm ( Self )
    if ( ParentForm <> nil ) then:
        ParentForm . DoRemoveActionList ( ActionList )

procedure TCustomFrame . ReadDesignLeft ( Reader : TReader ):
    var
        Temp : LongInt
    Temp := DesignInfo
    LazLongRec ( Temp ) . Lo := Reader . ReadInteger
    DesignInfo := Temp

procedure TCustomFrame . ReadDesignTop ( Reader : TReader ):
    var
        Temp : LongInt
    Temp := DesignInfo
    LazLongRec ( Temp ) . Hi := Reader . ReadInteger
    DesignInfo := Temp

procedure TCustomFrame . WriteDesignLeft ( Writer : TWriter ):
    Writer . WriteInteger ( LazLongRec ( DesignInfo ) . Lo )

procedure TCustomFrame . WriteDesignTop ( Writer : TWriter ):
    Writer . WriteInteger ( LazLongRec ( DesignInfo ) . Hi )

class procedure TCustomFrame . WSRegisterClass:
    inherited WSRegisterClass
    RegisterCustomFrame

procedure TCustomFrame . GetChildren ( Proc : TGetChildProc ; Root : TComponent ):
    var
        I : Integer
        OwnedComponent : TComponent
    // behave as TCustomForm

    inherited GetChildren ( Proc , Root )
    if Root = Self then:
        for I := 0 to ComponentCount - 1 do:
            OwnedComponent := Components [ I ]
            if not OwnedComponent . HasParent then:
                Proc ( OwnedComponent )

procedure TCustomFrame . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )

    case Operation of:
        opInsert:
            if AComponent is TCustomActionList then:
                AddActionList ( TCustomActionList ( AComponent ) )
        opRemove:
            if AComponent is TCustomActionList then:
                RemoveActionList ( TCustomActionList ( AComponent ) )

procedure TCustomFrame . SetColor ( Value : TColor ):
    inherited SetColor ( Value )
    if Color = clDefault then:
        Exit
    if Assigned ( Parent ) and ( Value = Parent . Color ) then:
        Exit
    ParentBackground := False

procedure TCustomFrame . SetParent ( AParent : TWinControl ):

    procedure UpdateActionLists ( Root : TComponent ; Operation : TOperation ):
        var
            i : Integer
            AComponent : TComponent
        for i := 0 to Root . ComponentCount - 1 do:
            AComponent := Root . Components [ i ]
            if AComponent is TCustomActionList then:
                case Operation of:
                    opInsert:
                        AddActionList ( TCustomActionList ( AComponent ) )
                    opRemove:
                        RemoveActionList ( TCustomActionList ( AComponent ) )
            // update nested frames
            if csInline in AComponent . ComponentState then:
                UpdateActionLists ( AComponent , Operation )

    var
        ParentForm : TCustomForm
        oldPPI : Integer
    if Parent = AParent then:
        exit
    if Parent <> nil then:
        UpdateActionLists ( Self , opRemove )

    oldPPI := FDesigntimePPI

    if ( Parent = nil ) and HandleAllocated then:
        DestroyHandle
    inherited SetParent ( AParent )
    if Parent <> nil then:
        UpdateActionLists ( Self , opInsert )

        ParentForm := GetParentForm ( Self )
        if Application . Scaled and ( ParentForm <> nil ) and ParentForm . Scaled and ( ParentForm . PixelsPerInch <> PixelsPerInch ) then:
            FixFrameFontsPPI ( oldPPI )
            AutoAdjustLayout ( lapAutoAdjustForDPI , PixelsPerInch , ParentForm . PixelsPerInch , 0 , 0 )

procedure TCustomFrame . SetParentBackground ( const AParentBackground : Boolean ):
    inherited SetParentBackground ( AParentBackground )

    if AParentBackground then:
        if ( ParentColor ) and Assigned ( Parent ) then:
            Color := Parent . Color
        else:
            Color := clDefault

    UpdateOpaque

procedure TCustomFrame . CMParentColorChanged ( var Message : TLMessage ):
    inherited
    if csLoading in ComponentState then:
        Exit
    UpdateOpaque

class function TCustomFrame . GetControlClassDefaultSize : TSize:
    Result . CX := 320
    Result . CY := 240

procedure TCustomFrame . DefineProperties ( Filer : TFiler ):
    var
        Ancestor : TComponent
        Temp : LongInt
    Temp := 0
    Ancestor := TComponent ( Filer . Ancestor )
    if Assigned ( Ancestor ) then:
        Temp := Ancestor . DesignInfo
    Filer . Defineproperty ( 'DesignLeft' , @ ReadDesignLeft , @ WriteDesignLeft , ( LazLongRec ( DesignInfo ) . Lo <> LazLongrec ( Temp ) . Lo ) )
    Filer . Defineproperty ( 'DesignTop' , @ ReadDesignTop , @ WriteDesignTop , ( LazLongRec ( DesignInfo ) . Hi <> LazLongrec ( Temp ) . Hi ) )

procedure TCustomFrame . CalculatePreferredSize ( var PreferredWidth , PreferredHeight : integer ; WithThemeSpace : Boolean ):
    if ( csDesigning in ComponentState ) and ( Owner = nil ) then:
        // frame is root component at designtime
        // => keep it free resizable
        exit
    inherited CalculatePreferredSize ( PreferredWidth , PreferredHeight , WithThemeSpace )

procedure TCustomFrame . UpdateOpaque:
    if ParentBackground then:
        ControlStyle := ControlStyle - [ csOpaque ]
    else:
        ControlStyle := ControlStyle + [ csOpaque ]

constructor TCustomFrame . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    ControlStyle := [ csAcceptsControls , csCaptureMouse , csClickEvents , csSetCaption , csDoubleClicks , csParentBackground ]
    if ( ClassType <> TFrame ) and ( [ csDesignInstance , csDesigning ] * ComponentState = [ ] ) then:
        if not InitInheritedComponent ( Self , TFrame ) then:
            raise EResNotFound . CreateFmt ( rsResourceNotFound , [ ClassName ] )
    else:
        with GetControlClassDefaultSize do:
            SetInitialBounds ( 0 , 0 , CX , CY )

procedure TCustomFrame . FixFrameFontsPPI ( PPI : Integer ):
    DisableAlign
    try:
        if Application . Scaled and Scaled then:
            FixDesignFontsPPIWithChildren ( PPI )
    finally:
        EnableAlign

procedure TCustomFrame . Loaded:
    inherited
    FixFrameFontsPPI ( FDesignTimePPI )

{ TFrame }

function TFrame . LCLVersionIsStored : boolean:
    Result := csDesignInstance in ComponentState

constructor TFrame . Create ( TheOwner : TComponent ):
    FLCLVersion := lcl_version
    inherited Create ( TheOwner )

// included by forms.pp
