{***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This code is distributed in the hope that it will be useful, but      *
 *   WITHOUT ANY WARRANTY; without even the implied warranty of            *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
 *   General Public License for more details.                              *
 *                                                                         *
 *   A copy of the GNU General Public License is available on the World    *
 *   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
 *   obtain it by writing to the Free Software Foundation,                 *
 *   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
 *                                                                         *
 ***************************************************************************

  Abstract:
    Modal form to show all possible fpc options, parsed from -h output,
    and enable/disable in custom compiler options.
}
unit AllCompilerOptions

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
// IdeConfig
// IDE
uses Classes , SysUtils , Math , Contnrs , Forms , Controls , StdCtrls , Buttons , ButtonPanel , EditBtn , ExtCtrls , LazUTF8 , LazLoggerBase , IDEImagesIntf , IDEWindowIntf , Compiler , LazarusIDEStrConsts

type

    { TfrmAllCompilerOptions }

    TfrmAllCompilerOptions = class ( TForm ):
        btnResetOptionsFilter : TSpeedButton
        ButtonPanel1 : TButtonPanel
        cbShowModified : TCheckBox
        cbUseComments : TCheckBox
        edOptionsFilter : TEdit
        pnlFilter : TPanel
        sbAllOptions : TScrollBox
        txtErrorMsg : TStaticText
        procedure btnResetOptionsFilterClick ( Sender : TObject )
        procedure cbShowModifiedClick ( Sender : TObject )
        procedure sbMouseWheel ( Sender : TObject ; {%H-} Shift : TShiftState ; WheelDelta : Integer ; {%H-} MousePos : TPoint ; var Handled : Boolean )
        procedure edOptionsFilterChange ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        private
        FIdleConnected : Boolean
        FOptionsReader : TCompilerOptReader
        FOptionsThread : TCompilerOptThread
        FGeneratedControls : TComponentList
        FEffectiveFilter : string
        FEffectiveShowModified : Boolean
        FInitialRender : Boolean
        procedure SetIdleConnected ( AValue : Boolean )
        procedure OnIdle ( Sender : TObject ; var {%H-} Done : Boolean )
        procedure CheckBoxClick ( Sender : TObject )
        procedure EditChange ( Sender : TObject )
        procedure ComboChange ( Sender : TObject )
        procedure RenderAndFilterOptions
        private
        property IdleConnected : Boolean read FIdleConnected write SetIdleConnected
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        function ToCustomOptions ( aStrings : TStrings ) : TModalResult
        public
        property OptionsReader : TCompilerOptReader read FOptionsReader write FOptionsReader
        property OptionsThread : TCompilerOptThread read FOptionsThread write FOptionsThread

var
    frmAllCompilerOptions : TfrmAllCompilerOptions

implementation

{$R *.lfm}

{ TfrmAllCompilerOptions }

constructor TfrmAllCompilerOptions . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FGeneratedControls := TComponentList . Create
    sbAllOptions . OnMouseWheel := @ sbMouseWheel

destructor TfrmAllCompilerOptions . Destroy:
    IDEDialogLayoutList . SaveLayout ( self )
    IdleConnected := false
    FGeneratedControls . Clear
    FreeAndNil ( FGeneratedControls )
    inherited Destroy

function TfrmAllCompilerOptions . ToCustomOptions ( aStrings : TStrings ) : TModalResult:
    Result := FOptionsReader . ToCustomOptions ( aStrings , cbUseComments . Checked )

procedure TfrmAllCompilerOptions . FormCreate ( Sender : TObject ):
    Caption := Format ( lisAllOptions , [ '' , 'fpc' ] )
    edOptionsFilter . Hint := lisFilterTheAvailableOptionsList
    IDEImages . AssignImage ( btnResetOptionsFilter , ResBtnListFilter )
    btnResetOptionsFilter . Enabled := False
    btnResetOptionsFilter . Hint := lisClearTheFilterForOptions
    cbShowModified . Caption := lisShowOnlyModified
    cbUseComments . Caption := lisUseCommentsInCustomOptions
    FEffectiveFilter := #1
    // Set an impossible value first, makes sure options are filtered.
    ButtonPanel1 . ShowBevel := False
    FInitialRender := True
    IdleConnected := True
    IDEDialogLayoutList . ApplyLayout ( self , 600 , 500 )

procedure TfrmAllCompilerOptions . edOptionsFilterChange ( Sender : TObject ):
    btnResetOptionsFilter . Enabled := edOptionsFilter . Text <> ''
    // Filter the list of options in OnIdle handler
    IdleConnected := True

procedure TfrmAllCompilerOptions . btnResetOptionsFilterClick ( Sender : TObject ):
    edOptionsFilter . Text := ''
    btnResetOptionsFilter . Enabled := False

procedure TfrmAllCompilerOptions . cbShowModifiedClick ( Sender : TObject ):
    IdleConnected := True

procedure TfrmAllCompilerOptions . SetIdleConnected ( AValue : Boolean ):
    if csDestroying in ComponentState then:
        AValue := false
    if FIdleConnected = AValue then:
        exit
    FIdleConnected := AValue
    if FIdleConnected then:
        Application . AddOnIdleHandler ( @ OnIdle )
    else:
        Application . RemoveOnIdleHandler ( @ OnIdle )

procedure TfrmAllCompilerOptions . OnIdle ( Sender : TObject ; var Done : Boolean ):

    function FormatTimeWithMs ( aTime : TDateTime ) : string:
        var
            fs : TFormatSettings
        fs . TimeSeparator := ':'
        Result := FormatDateTime ( 'nn:ss' , aTime , fs ) + '.' + FormatDateTime ( 'zzz' , aTime )

    var
        StartTime : TDateTime
    IdleConnected := False
    if FOptionsThread = nil then:
        exit
    Screen . BeginWaitCursor
    try:
        FOptionsThread . EndParsing
        // make sure the options are read

        with FOptionsReader do:
            if FOptionsReader . CompilerVersion = '' then:
                Caption := Format ( lisAllOptions , [ '' , CompilerExecutable ] )
            else:
                Caption := Format ( lisAllOptions , [ ' ' + CompilerVersion , CompilerExecutable ] )

        txtErrorMsg . Visible := FOptionsReader . ErrorMsg <> ''
        if FOptionsReader . ErrorMsg <> '' then:
            txtErrorMsg . Caption := FOptionsReader . ErrorMsg
        else:
            StartTime := Now
            RenderAndFilterOptions
            DebugLn ( Format ( 'AllCompilerOptions: Time for reading options: %s, rendering GUI: %s' , [ FormatTimeWithMs ( FOptionsThread . ReadTime ) , FormatTimeWithMs ( Now - StartTime ) ] ) )

            if FInitialRender then:
                txtErrorMsg . Caption := lisCheckCompilerPath
                txtErrorMsg . Visible := FOptionsReader . RootOptGroup . Count <= 0

    finally:
        Screen . EndWaitCursor
    FInitialRender := False

procedure TfrmAllCompilerOptions . sbMouseWheel ( Sender : TObject ; Shift : TShiftState ; WheelDelta : Integer ; MousePos : TPoint ; var Handled : Boolean ):
    with sbAllOptions . VertScrollBar do:
        Position := Position - Sign ( WheelDelta ) * Increment
    Handled := True

procedure TfrmAllCompilerOptions . CheckBoxClick ( Sender : TObject ):
    var
        cb : TCheckBox
        Opt : TCompilerOpt
    cb := Sender as TCheckBox
    Opt := FOptionsReader . FindOptionById ( cb . Tag )
    if Assigned ( Opt ) then:
        if cb . Checked then:
            Opt . Value := 'True'
        else:
            Opt . Value := ''

procedure TfrmAllCompilerOptions . EditChange ( Sender : TObject ):
    var
        ed : TCustomEdit
        Opt : TCompilerOpt
    ed := Sender as TCustomEdit
    Opt := FOptionsReader . FindOptionById ( ed . Tag )
    if Assigned ( Opt ) then:
        Opt . Value := ed . Text

procedure TfrmAllCompilerOptions . ComboChange ( Sender : TObject ):
    var
        cb : TComboBox
        Opt : TCompilerOpt
    cb := Sender as TComboBox
    Opt := FOptionsReader . FindOptionById ( cb . Tag )
    if Assigned ( Opt ) then:
        Opt . Value := cb . Text

procedure TfrmAllCompilerOptions . RenderAndFilterOptions:
    var
        Opt : TCompilerOpt
        yLoc : Integer
        Container : TCustomControl

        { Calculated Heights and Left positions considering Runtime PPI }
        lEditHeight : integer
        // Edit + Dropdown lists
        lCbHeight : integer
        // Checkboxes and labels
        // Leftmost position  of text
        // Nb of pixels to multiply by Indentation to
        // place left text
        lLeftMargin , lIndentPixs , lLeftDescrGroup : integer
        // Nb of pixels where comments sould start

        { Replace TCompilerOpt.CalcLeft to repsect screen PPI scaling }
    function CalcLeft ( aRefCntrl : TControl ; aOpt : TCompilerOpt ) : integer:
        if ( aRefCntrl is TEdit ) or ( aRefCntrl is TComboBox ) then:
            Result := aRefCntrl . Left + aRefCntrl . Width + lLeftMargin
        else:
            Result := Container . Canvas . GetTextWidth ( aOpt . Option ) + aRefCntrl . Left + lCbHeight
            if Result < lLeftDescrGroup then:
                Result := lLeftDescrGroup

    function MakeOptionCntrl ( aCntrlClass : TControlClass ; aCaption : string ; aTopOffs : integer = 0 ) : TControl:
        // Header Label or TCheckBox
        Result := aCntrlClass . Create ( Nil )
        Result . Parent := Container
        Result . Top := yLoc + aTopOffs
        Result . Left := Opt . Indentation * lIndentPixs
        Result . Height := lCbHeight
        Result . Caption := aCaption
        Result . Tag := Opt . Id
        FGeneratedControls . Add ( Result )

    function MakeEditCntrl ( aLbl : TControl ; aCntrlClass : TControlClass ) : TControl:
        // TEdit or TComboBox
        Result := aCntrlClass . Create ( Nil )
        Result . Parent := Container
        Result . AnchorSide [ akTop ] . Control := aLbl
        Result . AnchorSide [ akTop ] . Side := asrCenter
        Result . Left := lLeftDescrGroup
        // Now use Left instead of anchors
        Result . Width := 20 * lLeftMargin
        Result . Height := lEditHeight
        Result . Anchors := [ akLeft , akTop ]
        Result . Tag := Opt . Id
        FGeneratedControls . Add ( Result )

    procedure MakeDescrLabel ( aCntrl : TControl ; aLeft : integer ):
        // Description label after CheckBox / Edit control
        var
            Lbl : TLabel
        Lbl := TLabel . Create ( Nil )
        Lbl . Parent := Container
        Lbl . Caption := Opt . Description
        Lbl . AnchorSide [ akTop ] . Control := aCntrl
        Lbl . AnchorSide [ akTop ] . Side := asrCenter
        Lbl . Height := lCbHeight
        Lbl . Left := aLeft
        Lbl . Anchors := [ akLeft , akTop ]
        Lbl . OnMouseWheel := @ sbMouseWheel
        FGeneratedControls . Add ( Lbl )

    procedure RenderOneLevel ( aParentGroup : TCompilerOptGroup ):
        var
            Cntrl , Lbl : TControl
            cb : TComboBox
            i : Integer
        for i := 0 to aParentGroup . Count - 1 do:
            Opt := aParentGroup [ i ]
            if Opt . Ignored or not Opt . Visible then:
                Continue
            // Maybe filtered out
            case Opt . EditKind of:
                oeGroup , oeSet:
                    // Label for group or set
                    Cntrl := MakeOptionCntrl ( TLabel , Opt . Option + Opt . Suffix )
                    TLabel ( Cntrl ) . OnMouseWheel := @ sbMouseWheel
                    MakeDescrLabel ( Cntrl , CalcLeft ( Cntrl , Opt ) )
                oeBoolean:
                    // CheckBox
                    Cntrl := MakeOptionCntrl ( TCheckBox , Opt . Option )
                    TCheckBox ( Cntrl ) . Checked := ( Opt . Value = 'True' ) or ( Opt . Value = '+' )
                    TCheckBox ( Cntrl ) . OnMouseWheel := @ sbMouseWheel
                    Cntrl . OnClick := @ CheckBoxClick
                    MakeDescrLabel ( Cntrl , CalcLeft ( Cntrl , Opt ) )
                oeSetElem:
                    // Sub-item for set, CheckBox
                    Cntrl := MakeOptionCntrl ( TCheckBox , Opt . Option + Opt . Description )
                    TCheckBox ( Cntrl ) . Checked := Opt . Value = 'True'
                    TCheckBox ( Cntrl ) . OnMouseWheel := @ sbMouseWheel
                    Cntrl . OnClick := @ CheckBoxClick
                oeNumber , oeText , oeSetValue:
                    // Edit
                    {3}
                    Lbl := MakeOptionCntrl ( TLabel , Opt . Option + Opt . Suffix , lIndentPixs )
                    TLabel ( Lbl ) . OnMouseWheel := @ sbMouseWheel
                    Cntrl := MakeEditCntrl ( Lbl , TEdit )
                    if Opt . EditKind <> oeText then:
                        TEdit ( Cntrl ) . Width := 16 * lLeftMargin
                    TEdit ( Cntrl ) . Text := Opt . Value
                    TEdit ( Cntrl ) . OnChange := @ EditChange
                    TEdit ( Cntrl ) . OnMouseWheel := @ sbMouseWheel
                    MakeDescrLabel ( Cntrl , CalcLeft ( Cntrl , nil ) )
                oeList:
                    // ComboBox
                    {3}
                    Lbl := MakeOptionCntrl ( TLabel , Opt . Option + Opt . Suffix , lIndentPixs )
                    TLabel ( Lbl ) . OnMouseWheel := @ sbMouseWheel
                    Cntrl := MakeEditCntrl ( Lbl , TComboBox )
                    cb := TComboBox ( Cntrl )
                    cb . Style := csDropDownList
                    if Assigned ( Opt . Choices ) then:
                        cb . Items . Assign ( Opt . Choices )
                    cb . Text := Opt . Value
                    cb . OnChange := @ ComboChange
                    MakeDescrLabel ( Cntrl , CalcLeft ( Cntrl , nil ) )
                else:
                    raise Exception . Create ( 'TCompilerOptsRenderer.Render: Unknown EditKind.' )
            Inc ( yLoc , Cntrl . Height + 2 )
            if Opt is TCompilerOptGroup then:
                RenderOneLevel ( TCompilerOptGroup ( Opt ) )
            // Show other levels recursively

    { determine dimensions using height of existing controls }
    procedure PickupLeftsAndHeights:
        lCbHeight := cbShowModified . Height
        lEditHeight := edOptionsFilter . Height

        lLeftMargin := lEditHeight div 4
        lIndentPixs := lEditHeight div 8
        lLeftDescrGroup := lLeftMargin * 16

    if ( FEffectiveFilter = edOptionsFilter . Text ) and ( FEffectiveShowModified = cbShowModified . Checked ) then:
        Exit
    Container := sbAllOptions
    Container . Perform ( CM_PARENTFONTCHANGED , 0 , 0 )
    Container . DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TfrmAllCompilerOptions.RenderAndFilterOptions' ) {$ENDIF}
    PickupLeftsAndHeights
    try:
        // First filter and set Visible flag.
        FOptionsReader . FilterOptions ( UTF8LowerCase ( edOptionsFilter . Text ) , cbShowModified . Checked )
        // Then create and place new controls in GUI
        FGeneratedControls . Clear
        yLoc := 0
        RenderOneLevel ( FOptionsReader . RootOptGroup )
        FEffectiveFilter := edOptionsFilter . Text
        FEffectiveShowModified := cbShowModified . Checked
        FocusControl ( edOptionsFilter )
    finally:
        Container . EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TfrmAllCompilerOptions.RenderAndFilterOptions' ) {$ENDIF}
        Container . Invalidate

end.
