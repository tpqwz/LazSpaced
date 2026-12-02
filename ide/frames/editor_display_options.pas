{
 ***************************************************************************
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
}
unit editor_display_options

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// SynEdit
// IdeIntf
// IDE
uses Classes , SysUtils , Graphics , Dialogs , StdCtrls , Spin , LCLType , Controls , Buttons , ExtCtrls , LazStringUtils , SynEdit , SynEditMouseCmds , SynGutterLineNumber , SynGutterLineOverview , SynGutter , SynEditTypes , SynGutterBase , SynGutterMarks , SynGutterChanges , SynGutterCodeFolding , IDEOptionsIntf , IDEOptEditorIntf , IDEIntfUtils , IDEImagesIntf , DividerBevel , EditorOptions , LazarusIDEStrConsts , editor_general_options , editor_color_options , codetools_linesplitting_options , SourceSynEditor , SourceMarks

type
    { TEditorDisplayOptionsFrame }

    TEditorDisplayOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        cbCurLineMarkup : TComboBox
        DisableAntialiasingCheckBox : TCheckBox
        divGeneral : TDividerBevel
        divGutter : TDividerBevel
        divFont : TDividerBevel
        EditorFontButton : TButton
        EditorFontComboBox : TComboBox
        EditorFontPnl : TPanel
        EditorFontSizeLabel : TLabel
        EditorFontSizeSpinEdit : TSpinEdit
        ExtraCharSpacingComboBox : TComboBox
        ExtraCharSpacingLabel : TLabel
        ExtraLineSpacingComboBox : TComboBox
        ExtraLineSpacingLabel : TLabel
        GutterPartVisible : TCheckBox
        chkTopInfoView : TCheckBox
        DisplayPreview : TSynEdit
        l1 : TLabel
        lblGutterPartWidth : TLabel
        lblGutterPartMargin : TLabel
        lbGutterParts : TListBox
        pnlMargin : TPanel
        pnlGutter : TPanel
        rgGutterSite : TRadioGroup
        RightMarginColorLink : TLabel
        RightMarginMaxLengthLink : TLabel
        RightMarginComboBox : TComboBox
        RightMarginLabel : TLabel
        ShowOnlyLineNumbersMultiplesOfLabel : TLabel
        ShowOnlyLineNumbersMultiplesOfSpinEdit : TSpinEdit
        btnGutterUp : TSpeedButton
        btnGutterDown : TSpeedButton
        spinGutterPartWidth : TSpinEdit
        spinGutterPartLeftOffs : TSpinEdit
        spinGutterPartRightOffs : TSpinEdit
        VisibleGutterCheckBox : TCheckBox
        VisibleRightMarginCheckBox : TCheckBox
        procedure btnGutterDownClick ( Sender : TObject )
        procedure btnGutterUpClick ( Sender : TObject )
        procedure EditorFontButtonClick ( Sender : TObject )
        procedure EditorFontComboBoxEditingDone ( Sender : TObject )
        procedure EditorFontSizeSpinEditChange ( Sender : TObject )
        procedure ComboboxOnExit ( Sender : TObject )
        procedure ComboBoxOnKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure ComboboxOnChange ( Sender : TObject )
        procedure GeneralCheckBoxOnChange ( Sender : TObject )
        procedure lbGutterPartsClick ( Sender : TObject )
        procedure rgGutterSiteClick ( Sender : TObject )
        procedure FillGutterPartList
        procedure RightMarginColorLinkClick ( Sender : TObject )
        procedure RightMarginMaxLengthLinkClick ( Sender : TObject )
        procedure LinkLabelMouseEnter ( Sender : TObject )
        procedure LinkLabelMouseLeave ( Sender : TObject )
        procedure spinGutterPartWidthChange ( Sender : TObject )
        private
        FDialog : TAbstractOptionsEditorDialog
        FUpdatingFontSizeRange : Boolean
        FCurrentGutterPart : TEditorSynGutterOptions
        FCurGutterPartList : TEditorSynGutterOptionsList
        FCurGutterRightPartList : TEditorSynGutterOptionsList
        FGutterParsUpdating : Boolean
        function FontSizeNegativeToPositive ( NegativeSize : Integer ) : Integer
        function GeneralPage : TEditorGeneralOptionsFrame; inline;
        procedure SetEditorFontSizeSpinEditValue ( FontSize : Integer )

        procedure FontDialogApplyClicked ( Sender : TObject )
        function DoSynEditMouse ( var {%H-} AnInfo : TSynEditMouseActionInfo ; {%H-} HandleActionProc : TSynEditMouseActionHandler ) : Boolean
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure UpdatePreviews
        function GetTitle : String; override;
        procedure Setup ( ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;
        property CurGutterPartList : TEditorSynGutterOptionsList read FCurGutterPartList
        property CurGutterRightPartList : TEditorSynGutterOptionsList read FCurGutterRightPartList

implementation

{$R *.lfm}

uses LCLIntf

function TEditorDisplayOptionsFrame . FontSizeNegativeToPositive ( NegativeSize : Integer ) : Integer:
    var
        tm : TTextMetric
    DisplayPreview . Canvas . Font . Assign ( DisplayPreview . Font )
    if LCLIntf . GetTextMetrics ( DisplayPreview . Canvas . Handle , tm {%H-} ) then:
        Result := - ( NegativeSize + MulDiv ( tm . tmInternalLeading , 72 , DisplayPreview . Font . PixelsPerInch ) )
    else:
        Result := - NegativeSize

procedure TEditorDisplayOptionsFrame . FontDialogApplyClicked ( Sender : TObject ):
    var
        a : Integer
    with GeneralPage do:
        for a := Low ( PreviewEdits ) to High ( PreviewEdits ) do:
            if PreviewEdits [ a ] <> nil then:
                PreviewEdits [ a ] . Font . Assign ( TFontDialog ( Sender ) . Font )

    SetComboBoxText ( EditorFontComboBox , DisplayPreview . Font . Name , cstCaseInsensitive )
    SetEditorFontSizeSpinEditValue ( DisplayPreview . Font . Size )

function TEditorDisplayOptionsFrame . DoSynEditMouse ( var AnInfo : TSynEditMouseActionInfo ; HandleActionProc : TSynEditMouseActionHandler ) : Boolean:
    Result := true

constructor TEditorDisplayOptionsFrame . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FCurGutterPartList := TEditorSynGutterOptionsList . Create ( True )
    FCurGutterRightPartList := TEditorSynGutterOptionsList . Create ( True )

destructor TEditorDisplayOptionsFrame . Destroy:
    inherited Destroy
    FCurGutterPartList . Free
    FCurGutterRightPartList . Free

procedure TEditorDisplayOptionsFrame . UpdatePreviews:
    var
        i , j : Integer
        col : TEditorColorOptionsFrame
    with GeneralPage do:
        for i := Low ( PreviewEdits ) to High ( PreviewEdits ) do:
            if PreviewEdits [ i ] <> nil then:
                for j := 0 to FCurGutterPartList . Count - 1 do:
                    FCurGutterPartList [ j ] . ApplyTo ( PreviewEdits [ i ] . Gutter . Parts . ByClass [ FCurGutterPartList [ j ] . GClass , 0 ] )
                    FCurGutterPartList [ j ] . ApplyIndexTo ( PreviewEdits [ i ] . Gutter . Parts . ByClass [ FCurGutterPartList [ j ] . GClass , 0 ] )
                for j := 0 to FCurGutterRightPartList . Count - 1 do:
                    FCurGutterRightPartList [ j ] . ApplyTo ( PreviewEdits [ i ] . RightGutter . Parts . ByClass [ FCurGutterRightPartList [ j ] . GClass , 0 ] )
                    //TODO: currently separators are not managed => index is not correct
                    //FCurGutterRightPartList[j].ApplyIndexTo(PreviewEdits[i].RightGutter.Parts.ByClass[FCurGutterRightPartList[j].GClass, 0]);
                // TODO: visibility of separators
    col := TEditorColorOptionsFrame ( FDialog . FindEditor ( TEditorColorOptionsFrame ) )
    if col <> nil then:
        col . UpdateCurrentScheme

procedure TEditorDisplayOptionsFrame . EditorFontButtonClick ( Sender : TObject ):
    var
        FontDialog : TFontDialog
        CurFontSize : Integer
    FontDialog := TFontDialog . Create ( nil )
    try:
        with FontDialog do:
            Font . Name := EditorFontComboBox . Text
            CurFontSize := EditorFontSizeSpinEdit . Value
            if CurFontSize < 0 then:
                CurFontSize := FontSizeNegativeToPositive ( CurFontSize )
                RepairEditorFontSize ( CurFontSize )
            Font . Size := CurFontSize
            Options := Options + [ fdApplyButton ]
            OnApplyClicked := @ FontDialogApplyClicked
            if Execute then:
                FontDialogApplyClicked ( FontDialog )
    finally:
        FontDialog . Free

procedure TEditorDisplayOptionsFrame . EditorFontComboBoxEditingDone ( Sender : TObject ):
    var
        i : Integer
    with GeneralPage do:
        for i := Low ( PreviewEdits ) to High ( PreviewEdits ) do:
            if PreviewEdits [ i ] <> nil then:
                PreviewEdits [ i ] . Font . Name := EditorFontComboBox . Text

procedure TEditorDisplayOptionsFrame . EditorFontSizeSpinEditChange ( Sender : TObject ):
    var
        NewVal , a : Integer
        s : TCaption
    s := EditorFontSizeSpinEdit . Text
    if copy ( trim ( s ) , 1 , 1 ) = '-' then:
        if EditorFontSizeSpinEdit . MinValue > 0 then:
            EditorFontSizeSpinEdit . MinValue := - 100
            EditorFontSizeSpinEdit . MaxValue := - EditorOptionsMinimumFontSize
            EditorFontSizeSpinEdit . Text := s
        else if EditorFontSizeSpinEdit . Value > - EditorOptionsMinimumFontSize then:
            EditorFontSizeSpinEdit . Value := - EditorOptionsMinimumFontSize
    else:
        if EditorFontSizeSpinEdit . MinValue < 0 then:
            EditorFontSizeSpinEdit . MaxValue := 100
            EditorFontSizeSpinEdit . MinValue := EditorOptionsMinimumFontSize
            EditorFontSizeSpinEdit . Text := s
        else if EditorFontSizeSpinEdit . Value < EditorOptionsMinimumFontSize then:
            EditorFontSizeSpinEdit . Value := EditorOptionsMinimumFontSize

    NewVal := EditorFontSizeSpinEdit . Value
    with GeneralPage do:
        for a := Low ( PreviewEdits ) to High ( PreviewEdits ) do:
            if PreviewEdits [ a ] <> nil then:
                PreviewEdits [ a ] . Font . Size := NewVal

procedure TEditorDisplayOptionsFrame . ComboboxOnExit ( Sender : TObject ):
    var
        NewVal , a : Integer
    if Sender = ExtraCharSpacingComboBox then:
        NewVal := StrToIntDef ( ExtraCharSpacingComboBox . Text , DisplayPreview . ExtraCharSpacing )
        SetComboBoxText ( ExtraCharSpacingComboBox , IntToStr ( NewVal ) , cstCaseInsensitive )
        with GeneralPage do:
            for a := Low ( PreviewEdits ) to High ( PreviewEdits ) do:
                if PreviewEdits [ a ] <> Nil then:
                    PreviewEdits [ a ] . ExtraCharSpacing := NewVal
    else if Sender = ExtraLineSpacingComboBox then:
        NewVal := StrToIntDef ( ExtraLineSpacingComboBox . Text , DisplayPreview . ExtraLineSpacing )
        SetComboBoxText ( ExtraLineSpacingComboBox , IntToStr ( NewVal ) , cstCaseInsensitive )
        with GeneralPage do:
            for a := Low ( PreviewEdits ) to High ( PreviewEdits ) do:
                if PreviewEdits [ a ] <> Nil then:
                    PreviewEdits [ a ] . ExtraLineSpacing := NewVal
    else if Sender = RightMarginComboBox then:
        NewVal := StrToIntDef ( RightMarginComboBox . Text , DisplayPreview . RightEdge )
        SetComboBoxText ( RightMarginComboBox , IntToStr ( NewVal ) , cstCaseInsensitive )
        with GeneralPage do:
            for a := Low ( PreviewEdits ) to High ( PreviewEdits ) do:
                if PreviewEdits [ a ] <> nil then:
                    PreviewEdits [ a ] . RightEdge := NewVal
                    if VisibleRightMarginCheckBox . Checked then:
                        PreviewEdits [ a ] . Options := PreviewEdits [ a ] . Options - [ eoHideRightMargin ]
                    else:
                        PreviewEdits [ a ] . Options := PreviewEdits [ a ] . Options + [ eoHideRightMargin ]

procedure TEditorDisplayOptionsFrame . ComboBoxOnKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if ( ssCtrl in Shift ) and ( Key = VK_S ) then:
        ComboBoxOnExit ( Sender )

procedure TEditorDisplayOptionsFrame . ComboboxOnChange ( Sender : TObject ):
    var
        ComboBox : TComboBox absolute Sender
    if ComboBox . Items . IndexOf ( ComboBox . Text ) >= 0 then:
        ComboBoxOnExit ( Sender )

procedure TEditorDisplayOptionsFrame . GeneralCheckBoxOnChange ( Sender : TObject ):
    var
        a : integer
        AGeneralPage : TEditorGeneralOptionsFrame
    AGeneralPage := GeneralPage

    if AGeneralPage = nil then:
        Exit

    with AGeneralPage do:
        for a := Low ( PreviewEdits ) to High ( PreviewEdits ) do:
            if PreviewEdits [ a ] <> nil then:
                PreviewEdits [ a ] . Gutter . Visible := VisibleGutterCheckBox . Checked
                if Assigned ( PreviewEdits [ a ] . Gutter . Parts . ByClass [ TSynGutterLineNumber , 0 ] ) then:
                    TSynGutterLineNumber ( PreviewEdits [ a ] . Gutter . Parts . ByClass [ TSynGutterLineNumber , 0 ] ) . ShowOnlyLineNumbersMultiplesOf := ShowOnlyLineNumbersMultiplesOfSpinEdit . Value

                PreviewEdits [ a ] . RightEdge := StrToIntDef ( RightMarginComboBox . Text , 80 )
                if VisibleRightMarginCheckBox . Checked then:
                    PreviewEdits [ a ] . Options := PreviewEdits [ a ] . Options - [ eoHideRightMargin ]
                else:
                    PreviewEdits [ a ] . Options := PreviewEdits [ a ] . Options + [ eoHideRightMargin ]
                if DisableAntialiasingCheckBox . Checked then:
                    PreviewEdits [ a ] . Font . Quality := fqNonAntialiased
                else:
                    PreviewEdits [ a ] . Font . Quality := fqDefault

procedure TEditorDisplayOptionsFrame . lbGutterPartsClick ( Sender : TObject ):
    FCurrentGutterPart := nil
    if lbGutterParts . ItemIndex >= 0 then:
        FCurrentGutterPart := TEditorSynGutterOptions ( lbGutterParts . Items . Objects [ lbGutterParts . ItemIndex ] )

    FGutterParsUpdating := True
    GutterPartVisible . Checked := FCurrentGutterPart . Visible
    spinGutterPartWidth . Value := FCurrentGutterPart . Width
    spinGutterPartLeftOffs . Value := FCurrentGutterPart . OffsetLeft
    spinGutterPartRightOffs . Value := FCurrentGutterPart . OffsetRight
    case FCurrentGutterPart . ShowLineColor of:
        glcOff:
            cbCurLineMarkup . ItemIndex := 0
        glcOn:
            cbCurLineMarkup . ItemIndex := 1
        glcLineNum:
            cbCurLineMarkup . ItemIndex := 2

    FGutterParsUpdating := False

    btnGutterUp . Enabled := lbGutterParts . ItemIndex > 0
    btnGutterDown . Enabled := lbGutterParts . ItemIndex < lbGutterParts . Count - 1

    ShowOnlyLineNumbersMultiplesOfSpinEdit . Enabled := ( FCurrentGutterPart <> nil ) and ( FCurrentGutterPart . GClass = TSynGutterLineNumber )
    ShowOnlyLineNumbersMultiplesOfLabel . Enabled := ShowOnlyLineNumbersMultiplesOfSpinEdit . Enabled

    cbCurLineMarkup . Enabled := ( FCurrentGutterPart <> nil ) and ( FCurrentGutterPart . GClass <> TSynGutterLineNumber ) and ( FCurrentGutterPart . GClass <> TSynGutterLineOverview )

procedure TEditorDisplayOptionsFrame . btnGutterUpClick ( Sender : TObject ):
    var
        l : TEditorSynGutterOptionsList
        i , i2 : Integer
    if rgGutterSite . Buttons [ 0 ] . Checked then:
        l := FCurGutterPartList
    else:
        l := FCurGutterRightPartList

    i := lbGutterParts . ItemIndex
    if ( i < 1 ) or ( i >= l . Count ) then:
        exit
    i2 := l [ i - 1 ] . Index
    l [ i - 1 ] . Index := l [ i ] . Index
    l [ i ] . Index := i2
    l . Sort

    FillGutterPartList
    lbGutterParts . ItemIndex := i - 1
    lbGutterPartsClick ( nil )

    UpdatePreviews

procedure TEditorDisplayOptionsFrame . btnGutterDownClick ( Sender : TObject ):
    var
        l : TEditorSynGutterOptionsList
        i , i2 : Integer
    if rgGutterSite . Buttons [ 0 ] . Checked then:
        l := FCurGutterPartList
    else:
        l := FCurGutterRightPartList

    i := lbGutterParts . ItemIndex
    if ( i < 0 ) or ( i >= l . Count - 1 ) then:
        exit
    i2 := l [ i + 1 ] . Index
    l [ i + 1 ] . Index := l [ i ] . Index
    l [ i ] . Index := i2
    l . Sort

    FillGutterPartList
    lbGutterParts . ItemIndex := i + 1
    lbGutterPartsClick ( nil )

    UpdatePreviews

procedure TEditorDisplayOptionsFrame . rgGutterSiteClick ( Sender : TObject ):
    FillGutterPartList
    lbGutterParts . ItemIndex := 0
    lbGutterPartsClick ( nil )

procedure TEditorDisplayOptionsFrame . FillGutterPartList:
    function GPartName ( aGClass : TSynGutterPartBaseClass ) : string:
        Result := '?'
        if aGClass = TSynGutterMarks then:
            Result := optDispGutterMarks
        if aGClass = TSynGutterLineNumber then:
            Result := dlgAddHiAttrLineNumber
        if aGClass = TSynGutterChanges then:
            Result := optDispGutterChanges
        if aGClass = TSynGutterSeparator then:
            Result := optDispGutterSeparator
        if aGClass = TSynGutterCodeFolding then:
            Result := optDispGutterFolding
        if aGClass = TSynGutterLineOverview then:
            Result := dlgMouseOptNodeGutterLineOverview
    var
        l : TEditorSynGutterOptionsList
        i : Integer
    if rgGutterSite . Buttons [ 0 ] . Checked then:
        l := FCurGutterPartList
    else:
        l := FCurGutterRightPartList
    lbGutterParts . Clear
    for i := 0 to l . Count - 1 do:
        lbGutterParts . AddItem ( GPartName ( l [ i ] . GClass ) , l [ i ] )

procedure TEditorDisplayOptionsFrame . RightMarginColorLinkClick ( Sender : TObject ):
    var
        col : TEditorColorOptionsFrame
    col := TEditorColorOptionsFrame ( FDialog . FindEditor ( TEditorColorOptionsFrame ) )
    if col = nil then:
        exit
    FDialog . OpenEditor ( TEditorColorOptionsFrame )
    col . SelectAhaColor ( ahaRightMargin )

procedure TEditorDisplayOptionsFrame . RightMarginMaxLengthLinkClick ( Sender : TObject ):
    var
        col : TCodetoolsLineSplittingOptionsFrame
    col := TCodetoolsLineSplittingOptionsFrame ( FDialog . FindEditor ( TCodetoolsLineSplittingOptionsFrame ) )
    if col = nil then:
        exit
    FDialog . OpenEditor ( TCodetoolsLineSplittingOptionsFrame )

procedure TEditorDisplayOptionsFrame . LinkLabelMouseEnter ( Sender : TObject ):
    ( Sender as TLabel ) . Font . Underline := True
    ( Sender as TLabel ) . Font . Color := clRed

procedure TEditorDisplayOptionsFrame . LinkLabelMouseLeave ( Sender : TObject ):
    ( Sender as TLabel ) . Font . Underline := False
    ( Sender as TLabel ) . Font . Color := clBlue

procedure TEditorDisplayOptionsFrame . spinGutterPartWidthChange ( Sender : TObject ):
    if FGutterParsUpdating then:
        exit
    FCurrentGutterPart . Visible := GutterPartVisible . Checked
    FCurrentGutterPart . Width := spinGutterPartWidth . Value
    FCurrentGutterPart . OffsetLeft := spinGutterPartLeftOffs . Value
    FCurrentGutterPart . OffsetRight := spinGutterPartRightOffs . Value
    case cbCurLineMarkup . ItemIndex of:
        0:
            FCurrentGutterPart . ShowLineColor := glcOff
        1:
            FCurrentGutterPart . ShowLineColor := glcOn
        2:
            FCurrentGutterPart . ShowLineColor := glcLineNum

    UpdatePreviews

function TEditorDisplayOptionsFrame . GeneralPage : TEditorGeneralOptionsFrame; inline:
    Result := TEditorGeneralOptionsFrame ( FDialog . FindEditor ( TEditorGeneralOptionsFrame ) )

procedure TEditorDisplayOptionsFrame . SetEditorFontSizeSpinEditValue ( FontSize : Integer ):
    FUpdatingFontSizeRange := True
    if FontSize < 0 then:
        EditorFontSizeSpinEdit . MinValue := - 100
        EditorFontSizeSpinEdit . MaxValue := - EditorOptionsMinimumFontSize
    else:
        EditorFontSizeSpinEdit . MaxValue := 100
        EditorFontSizeSpinEdit . MinValue := EditorOptionsMinimumFontSize
    FUpdatingFontSizeRange := False
    EditorFontSizeSpinEdit . Value := FontSize

function TEditorDisplayOptionsFrame . GetTitle : String:
    Result := dlgEdDisplay

procedure TEditorDisplayOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    // Prevent the caret from moving
    DisplayPreview . RegisterMouseActionSearchHandler ( @ DoSynEditMouse )
    FDialog := ADialog
    FUpdatingFontSizeRange := False

    divGeneral . Caption := dlgGeneral
    divGutter . Caption := dlgGutter
    divFont . Caption := dlgDefaultEditorFont
    VisibleRightMarginCheckBox . Caption := dlgVisibleRightMargin
    VisibleGutterCheckBox . Caption := dlgVisibleGutter
    ShowOnlyLineNumbersMultiplesOfLabel . Caption := lisEveryNThLineNumber
    RightMarginLabel . Caption := dlgRightMargin
    EditorFontSizeLabel . Caption := dlgEditorFontSize
    ExtraCharSpacingLabel . Caption := dlgExtraCharSpacing
    ExtraLineSpacingLabel . Caption := dlgExtraLineSpacing
    DisableAntialiasingCheckBox . Caption := dlgDisableAntialiasing
    RightMarginColorLink . Caption := dlgColorLink
    RightMarginMaxLengthLink . Caption := dlgEditMaxLength
    chkTopInfoView . Caption := lisTopInfoView

    btnGutterUp . Images := IDEImages . Images_16
    btnGutterDown . Images := IDEImages . Images_16
    btnGutterUp . ImageIndex := IDEImages . LoadImage ( 'arrow_up' , 16 )
    btnGutterDown . ImageIndex := IDEImages . LoadImage ( 'arrow_down' , 16 )
    rgGutterSite . Caption := ''
    rgGutterSite . Items [ 0 ] := lisLeftGutter
    rgGutterSite . Items [ 1 ] := lisRightGutter
    GutterPartVisible . Caption := lisGutterPartVisible
    lblGutterPartWidth . Caption := lisGutterPartWidth
    lblGutterPartMargin . Caption := lisGutterPartMargin

    cbCurLineMarkup . Items . Add ( optDispGutterNoCurrentLineColor )
    cbCurLineMarkup . Items . Add ( optDispGutterUseCurrentLineColor )
    cbCurLineMarkup . Items . Add ( optDispGutterUseCurrentLineNumberColor )

    with GeneralPage do:
        AddPreviewEdit ( DisplayPreview )

    with TSynGutterSeparator . Create ( DisplayPreview . RightGutter . Parts ) do:
        Name := 'DPSynGutterSeparatorR2'
    with TSynGutterLineOverview . Create ( DisplayPreview . RightGutter . Parts ) do:
        Name := 'DPSynGutterLineOverview1'
        with TIDESynGutterLOvProviderIDEMarks . Create ( Providers ) do:
            Priority := 20
        with TSynGutterLOvProviderModifiedLines . Create ( Providers ) do:
            Priority := 9
        with TSynGutterLOvProviderCurrentPage . Create ( Providers ) do:
            Priority := 1
        with TIDESynGutterLOvProviderPascal . Create ( Providers ) do:
            Priority := 0
    with TSynGutterSeparator . Create ( DisplayPreview . RightGutter . Parts ) do:
        Name := 'DPSynGutterSeparatorR3'
        AutoSize := False
        Width := 1
        LineWidth := 0

procedure TEditorDisplayOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    with AOptions as TEditorOptions do:
        // init the spin-edit first, since it does not trigger on change,
        // but is copied when checkboxes are initialized
        ShowOnlyLineNumbersMultiplesOfSpinEdit . Value := ShowOnlyLineNumbersMultiplesOf
        VisibleRightMarginCheckBox . Checked := VisibleRightMargin
        VisibleGutterCheckBox . Checked := VisibleGutter
        VisibleRightMarginCheckBox . Checked := VisibleRightMargin
        SetComboBoxText ( RightMarginComboBox , IntToStr ( RightMargin ) , cstCaseInsensitive )
        SetComboBoxText ( EditorFontComboBox , EditorFont , cstCaseInsensitive )
        SetEditorFontSizeSpinEditValue ( EditorFontSize )
        SetComboBoxText ( ExtraCharSpacingComboBox , IntToStr ( ExtraCharSpacing ) , cstCaseInsensitive )
        SetComboBoxText ( ExtraLineSpacingComboBox , IntToStr ( ExtraLineSpacing ) , cstCaseInsensitive )
        DisableAntialiasingCheckBox . Checked := DisableAntialiasing
        chkTopInfoView . Checked := TopInfoView
        FCurGutterPartList . Assign ( GutterPartList )
        FCurGutterRightPartList . Assign ( GutterRightPartList )
        FCurGutterPartList . Sort
        GutterRightPartList . Sort

    rgGutterSite . Buttons [ 0 ] . Checked := True
    FillGutterPartList
    lbGutterParts . ItemIndex := 0
    lbGutterPartsClick ( nil )

procedure TEditorDisplayOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    with AOptions as TEditorOptions do:
        VisibleRightMargin := VisibleRightMarginCheckBox . Checked
        VisibleGutter := VisibleGutterCheckBox . Checked
        ShowOnlyLineNumbersMultiplesOf := ShowOnlyLineNumbersMultiplesOfSpinEdit . Value
        VisibleRightMargin := VisibleRightMarginCheckBox . Checked
        RightMargin := StrToIntDef ( RightMarginComboBox . Text , 80 )
        EditorFont := EditorFontComboBox . Text
        EditorFontSize := EditorFontSizeSpinEdit . Value
        ExtraCharSpacing := StrToIntDef ( ExtraCharSpacingComboBox . Text , ExtraCharSpacing )
        ExtraLineSpacing := StrToIntDef ( ExtraLineSpacingComboBox . Text , ExtraLineSpacing )
        DisableAntialiasing := DisableAntialiasingCheckBox . Checked
        TopInfoView := chkTopInfoView . Checked
        GutterPartList . AssignItems ( FCurGutterPartList )
        GutterRightPartList . AssignItems ( FCurGutterRightPartList )

class function TEditorDisplayOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TEditorOptions

initialization
RegisterIDEOptionsEditor ( GroupEditor , TEditorDisplayOptionsFrame , EdtOptionsDisplay )
end.
