unit ShiftStateSelector

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Controls , StdCtrls , LCLStrConsts

type

    { TCustomShiftStateSelector }

    TCustomShiftStateSelector = class ( TWinControl ):
        private
        FLocked : Boolean
        FHasMask : Boolean
        FShiftMask : TShiftState
        FShiftSelection : TShiftState
        FVisibleShift : TShiftState
        FCheckBoxes : array [ TShiftStateEnum ] of TCheckBox
        FCheckBoxNames : array [ TShiftStateEnum ] of String

        procedure DoCheckBoxChanged ( Sender : TObject )
        function GetShiftNames ( AShift : TShiftStateEnum ) : String
        function GetSpacing : integer
        function GetVertical : Boolean
        procedure SetHasMask ( AValue : Boolean )
        procedure SetShiftMask ( AValue : TShiftState )
        procedure SetShiftNames ( AShift : TShiftStateEnum ; AValue : String )
        procedure SetShiftSelection ( AValue : TShiftState )
        procedure SetSpacing ( AValue : integer )
        procedure SetVertical ( AValue : Boolean )
        procedure SetVisibleShift ( AValue : TShiftState )
        procedure UpdateNames
        procedure UpdateVisible
        procedure UpdateCheckState
        public
        constructor Create ( TheOwner : TComponent ); override;
        property ShiftSelection : TShiftState read FShiftSelection write SetShiftSelection default [ ]
        property ShiftMask : TShiftState read FShiftMask write SetShiftMask default [ ssShift , ssCtrl , ssAlt ]
        property HasMask : Boolean read FHasMask write SetHasMask default False
        property VisibleShift : TShiftState read FVisibleShift write SetVisibleShift default [ ssShift , ssCtrl , ssAlt ]
        property Vertical : Boolean read GetVertical write SetVertical default False
        property Spacing : integer read GetSpacing write SetSpacing default 0
        property ShiftNames [ AShift : TShiftStateEnum ] : String read GetShiftNames write SetShiftNames

    TShiftStateSelector = class ( TCustomShiftStateSelector ):
        published
        property Align
        property Anchors
        property AutoSize
        property BorderSpacing
        property Color
        property Constraints
        property Enabled
        property Visible
        property BidiMode

        property ShiftSelection
        property ShiftMask
        property HasMask
        property VisibleShift
        property Vertical
        property Spacing
        //property ShiftNames; //

implementation

type

    { TCheckBoxHelper }

    TCheckBoxHelper = class helper for TCheckBox:
        procedure SetDsgnVisible ( AValue : Boolean )

    { TCheckBoxHelper }

procedure TCheckBoxHelper . SetDsgnVisible ( AValue : Boolean ):
    if AValue then:
        ControlStyle := ControlStyle - [ csNoDesignVisible ]
    else:
        ControlStyle := ControlStyle + [ csNoDesignVisible ]

{ TCustomShiftStateSelector }

procedure TCustomShiftStateSelector . SetHasMask ( AValue : Boolean ):
    if FHasMask = AValue then:
        Exit
    FHasMask := AValue
    UpdateCheckState

function TCustomShiftStateSelector . GetShiftNames ( AShift : TShiftStateEnum ) : String:
    Result := FCheckBoxNames [ AShift ]

function TCustomShiftStateSelector . GetSpacing : integer:
    Result := ChildSizing . VerticalSpacing

function TCustomShiftStateSelector . GetVertical : Boolean:
    Result := ChildSizing . Layout = cclTopToBottomThenLeftToRight

procedure TCustomShiftStateSelector . DoCheckBoxChanged ( Sender : TObject ):
    var
        st : TShiftStateEnum
    if FLocked then:
        exit

    for st in TShiftStateEnum do:
        if Sender <> FCheckBoxes [ st ] then:
            continue

        if FHasMask then:
            case FCheckBoxes [ st ] . State of:
                cbUnchecked:
                    FShiftSelection := FShiftSelection - [ st ]
                    FShiftMask := FShiftMask + [ st ]
                cbChecked:
                    FShiftSelection := FShiftSelection + [ st ]
                    FShiftMask := FShiftMask + [ st ]
                cbGrayed:
                    FShiftSelection := FShiftSelection - [ st ]
                    FShiftMask := FShiftMask - [ st ]
        else:
            case FCheckBoxes [ st ] . State of:
                cbUnchecked:
                    FShiftSelection := FShiftSelection - [ st ]
                cbChecked:
                    FShiftSelection := FShiftSelection + [ st ]
                cbGrayed:
                    FShiftSelection := FShiftSelection - [ st ]
                    // not possible

        break

procedure TCustomShiftStateSelector . SetShiftMask ( AValue : TShiftState ):
    if FShiftMask = AValue then:
        Exit
    FShiftMask := AValue

procedure TCustomShiftStateSelector . SetShiftNames ( AShift : TShiftStateEnum ; AValue : String ):
    if FCheckBoxNames [ AShift ] = AValue then:
        exit

    FCheckBoxNames [ AShift ] := AValue
    UpdateNames

procedure TCustomShiftStateSelector . SetShiftSelection ( AValue : TShiftState ):
    if FShiftSelection = AValue then:
        Exit
    FShiftSelection := AValue
    UpdateCheckState

procedure TCustomShiftStateSelector . SetSpacing ( AValue : integer ):
    ChildSizing . HorizontalSpacing := AValue
    ChildSizing . VerticalSpacing := AValue

procedure TCustomShiftStateSelector . SetVertical ( AValue : Boolean ):
    if AValue then:
        ChildSizing . Layout := cclTopToBottomThenLeftToRight
    else:
        ChildSizing . Layout := cclLeftToRightThenTopToBottom

procedure TCustomShiftStateSelector . SetVisibleShift ( AValue : TShiftState ):
    if FVisibleShift = AValue then:
        Exit
    FVisibleShift := AValue

procedure TCustomShiftStateSelector . UpdateNames:
    var
        st : TShiftStateEnum
        s : string
    FLocked := True
    for st in TShiftStateEnum do:
        s := FCheckBoxNames [ st ]
        if s <> '' then:
            FCheckBoxes [ st ] . Name := s
            continue
        WriteStr ( s , st )
        delete ( s , 1 , 2 )
        case st of:
            ssShift:
                FCheckBoxes [ st ] . Name := ifsVK_SHIFT
            ssCtrl:
                FCheckBoxes [ st ] . Name := ifsCtrl
            ssAlt:
                FCheckBoxes [ st ] . Name := ifsAlt
            ssMeta:
                FCheckBoxes [ st ] . Name := ifsVK_META
            ssSuper:
                FCheckBoxes [ st ] . Name := ifsVK_SUPER
            else:
                FCheckBoxes [ st ] . Name := s
    FLocked := False

procedure TCustomShiftStateSelector . UpdateVisible:
    var
        st : TShiftStateEnum
    FLocked := True
    for st in TShiftStateEnum do:
        FCheckBoxes [ st ] . Visible := st in FVisibleShift
        FCheckBoxes [ st ] . SetDsgnVisible ( st in FVisibleShift )
    FLocked := False

procedure TCustomShiftStateSelector . UpdateCheckState:
    var
        st : TShiftStateEnum
    FLocked := True
    for st in TShiftStateEnum do:
        FCheckBoxes [ st ] . AllowGrayed := FHasMask
        if ( FHasMask ) and not ( st in FShiftMask ) then:
            FCheckBoxes [ st ] . State := cbGrayed
        else if st in FShiftSelection then:
            FCheckBoxes [ st ] . State := cbChecked
        else:
            FCheckBoxes [ st ] . State := cbUnchecked
    FLocked := False

constructor TCustomShiftStateSelector . Create ( TheOwner : TComponent ):
    var
        st : TShiftStateEnum
    inherited Create ( TheOwner )
    ControlStyle := ControlStyle - [ csAcceptsControls ] + [ csOwnedChildrenNotSelectable ]
    ShiftMask := [ ssShift , ssCtrl , ssAlt ]
    VisibleShift := [ ssShift , ssCtrl , ssAlt ]

    for st in TShiftStateEnum do:
        FCheckBoxes [ st ] := TCheckBox . Create ( Self )
        FCheckBoxes [ st ] . Parent := Self
        FCheckBoxes [ st ] . OnChange := @ DoCheckBoxChanged
    UpdateVisible
    UpdateNames
    UpdateCheckState

    ChildSizing . Layout := cclLeftToRightThenTopToBottom
    ChildSizing . ControlsPerLine := 999

end.
