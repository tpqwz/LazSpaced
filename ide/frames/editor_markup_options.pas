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
unit editor_markup_options

{$mode objfpc}
{$H+}

interface

// LCL
// LazControls
// IDEIntf
// SynEdit
// IDE
uses Classes , sysutils , LCLType , CheckLst , Controls , StdCtrls , ComCtrls , Graphics , Spin , DividerBevel , EditorSyntaxHighlighterDef , IDEOptionsIntf , IDEOptEditorIntf , IDECommands , SynEdit , SynHighlighterPas , SynEditKeyCmds , SynEditHighlighterFoldBase , EditorOptions , LazarusIDEStrConsts , SourceMarks , KeyMapping , SynEditMarkupBracket , SynEditTypes , LazEditFoldHighlighter , editor_color_options , editor_general_options , editor_keymapping_options , editor_codefolding_options

type
    { TEditorMarkupOptionsFrame }

    TEditorMarkupOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        BracketCombo : TComboBox
        BracketLabel : TLabel
        BracketLink : TLabel
        cbMarkup : TCheckBox
        cbOutline : TCheckBox
        cbMarkupWordBracket : TCheckBox
        cbMarkupOutline : TCheckBox
        chkKWGroups : TCheckListBox
        divKeyWordGroups : TDividerBevel
        divMatchingBrackets : TDividerBevel
        divWordGroup : TDividerBevel
        MarkupCurrentWordKeys : TLabel
        lbMarkupWarnNoColor : TLabel
        LanguageComboBox : TComboBox
        LanguageLabel : TLabel
        MarkupColorLink : TLabel
        MarkupKeyLink : TLabel
        MarkupWordDelayLabel : TLabel
        MarkupWordByTimerCheckBox : TCheckBox
        MarkupWordFullLenSpin : TSpinEdit
        MarkupWordFullLenLabel : TLabel
        MarkupWordNoKeyword : TCheckBox
        MarkupWordTrim : TCheckBox
        MarkupWordTimeTrackBar : TTrackBar
        procedure AutoDelayTrackBarChange ( Sender : TObject )
        procedure BracketComboChange ( Sender : TObject )
        procedure BracketComboExit ( Sender : TObject )
        procedure BracketComboKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure BracketLinkClick ( Sender : TObject )
        procedure BracketLinkMouseEnter ( Sender : TObject )
        procedure BracketLinkMouseLeave ( Sender : TObject )
        procedure cbMarkupChange ( Sender : TObject )
        procedure cbMarkupOutlineChange ( Sender : TObject )
        procedure cbMarkupWordBracketChange ( Sender : TObject )
        procedure chkKWGroupsClick ( Sender : TObject )
        procedure chkKWGroupsClickCheck ( Sender : TObject )
        procedure chkKWGroupsKeyUp ( Sender : TObject ; var {%H-} Key : Word ; {%H-} Shift : TShiftState )
        function GeneralPage : TEditorGeneralOptionsFrame; inline;
        function FoldPage : TEditorCodefoldingOptionsFrame; inline;
        procedure LanguageComboBoxChange ( Sender : TObject )
        procedure LanguageComboBoxExit ( Sender : TObject )
        procedure LanguageComboBoxKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure MarkupColorLinkClick ( Sender : TObject )
        procedure MarkupKeyLinkClick ( Sender : TObject )
        private
        { private declarations }
        FDialog : TAbstractOptionsEditorDialog
        FModeLock : Boolean
        FCurHighlighter : TSrcIDEHighlighter
        FCurFoldInfo : TEditorOptionsFoldRecord
        FUseMarkupWordBracket : Boolean
        FUseMarkupOutline : Boolean
        function GetHighlighter ( SynType : TLazSyntaxHighlighter ; CreateIfNotExists : Boolean ) : TSrcIDEHighlighter
        procedure UpdateMarkupCheckBoxes
        procedure UpdateOutlineColorWarning
        procedure UpdateMarkupCurrentWordKeyCombo
        protected
        procedure VisibleChanged; override;
        public
        function GetTitle : String; override;
        procedure UpdatePreviews
        procedure Setup ( ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{$R *.lfm}

{ TEditorMarkupOptionsFrame }

procedure TEditorMarkupOptionsFrame . BracketComboChange ( Sender : TObject ):
    if BracketCombo . Items . IndexOf ( BracketCombo . Text ) >= 0 then:
        BracketComboExit ( Sender )

procedure TEditorMarkupOptionsFrame . AutoDelayTrackBarChange ( Sender : TObject ):
    MarkupWordDelayLabel . Caption := Format ( dlgMarkupCurrentWordDelayInSec , [ FormatFloat ( '0.00' , MarkupWordTimeTrackBar . Position / 1000 ) ] )

procedure TEditorMarkupOptionsFrame . BracketComboExit ( Sender : TObject ):
    UpdatePreviews

procedure TEditorMarkupOptionsFrame . BracketComboKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if ( ssCtrl in Shift ) and ( Key = VK_S ) then:
        BracketComboExit ( Sender )

procedure TEditorMarkupOptionsFrame . BracketLinkClick ( Sender : TObject ):
    var
        col : TEditorColorOptionsFrame
    col := TEditorColorOptionsFrame ( FDialog . FindEditor ( TEditorColorOptionsFrame ) )
    if col = nil then:
        exit
    FDialog . OpenEditor ( TEditorColorOptionsFrame )
    col . SelectAhaColor ( ahaBracketMatch )

procedure TEditorMarkupOptionsFrame . BracketLinkMouseEnter ( Sender : TObject ):
    ( Sender as TLabel ) . Font . Underline := True
    ( Sender as TLabel ) . Font . Color := clRed

procedure TEditorMarkupOptionsFrame . BracketLinkMouseLeave ( Sender : TObject ):
    ( Sender as TLabel ) . Font . Underline := False
    ( Sender as TLabel ) . Font . Color := clBlue

procedure TEditorMarkupOptionsFrame . cbMarkupChange ( Sender : TObject ):
    var
        Hl : TSynCustomFoldHighlighter
        Modes : TSynCustomFoldConfigModes
        i : LongInt
    if FModeLock then:
        exit
    if not ( assigned ( FCurHighlighter ) and ( FCurHighlighter is TSynCustomFoldHighlighter ) ) then:
        exit

    i := chkKWGroups . ItemIndex
    if i < 0 then:
        exit
    i := PtrUInt ( chkKWGroups . Items . Objects [ i ] )
    i := FCurFoldInfo . Info [ i ] . Index
    Hl := TSynCustomFoldHighlighter ( FCurHighlighter )

    Modes := [ fmMarkup ]
    if Sender = cbOutline then:
        Modes := [ fmOutline ]

    if TCheckBox ( Sender ) . Checked then:
        Hl . FoldConfig [ i ] . Modes := Hl . FoldConfig [ i ] . Modes + Modes
    else:
        Hl . FoldConfig [ i ] . Modes := Hl . FoldConfig [ i ] . Modes - Modes

    chkKWGroups . Checked [ chkKWGroups . ItemIndex ] := cbMarkup . Checked or cbOutline . Checked

procedure TEditorMarkupOptionsFrame . cbMarkupOutlineChange ( Sender : TObject ):
    FUseMarkupOutline := cbMarkupOutline . Checked
    LanguageComboBoxExit ( nil )

procedure TEditorMarkupOptionsFrame . cbMarkupWordBracketChange ( Sender : TObject ):
    FUseMarkupWordBracket := cbMarkupWordBracket . Checked
    LanguageComboBoxExit ( nil )

procedure TEditorMarkupOptionsFrame . chkKWGroupsClick ( Sender : TObject ):
    UpdateMarkupCheckBoxes

procedure TEditorMarkupOptionsFrame . chkKWGroupsClickCheck ( Sender : TObject ):
    var
        i , j , idx , i1 : Integer
        Hl : TSynCustomFoldHighlighter
        FMask : TSynCustomFoldConfigModes
    if not ( assigned ( FCurHighlighter ) and ( FCurHighlighter is TSynCustomFoldHighlighter ) ) then:
        exit
    Hl := TSynCustomFoldHighlighter ( FCurHighlighter )
    FMask := [ fmMarkup , fmOutline ]
    if not FUseMarkupWordBracket then:
        FMask := FMask - [ fmMarkup ]
    if not FUseMarkupOutline then:
        FMask := FMask - [ fmOutline ]

    j := 0
    for i1 := 0 to chkKWGroups . Count - 1 do:
        i := PtrUInt ( chkKWGroups . Items . Objects [ i1 ] )
        idx := FCurFoldInfo . Info [ i ] . Index
        if Hl . FoldConfig [ idx ] . SupportedModes * [ fmMarkup , fmOutline ] <> [ ] then:
            if not chkKWGroups . Checked [ j ] then:
                Hl . FoldConfig [ idx ] . Modes := Hl . FoldConfig [ idx ] . Modes - FMask
            else if Hl . FoldConfig [ idx ] . Modes * FMask = [ ] then:
                Hl . FoldConfig [ idx ] . Modes := Hl . FoldConfig [ idx ] . Modes + FMask
            inc ( j )

    UpdateMarkupCheckBoxes

procedure TEditorMarkupOptionsFrame . chkKWGroupsKeyUp ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    chkKWGroupsClickCheck ( nil )

function TEditorMarkupOptionsFrame . GeneralPage : TEditorGeneralOptionsFrame; inline:
    Result := TEditorGeneralOptionsFrame ( FDialog . FindEditor ( TEditorGeneralOptionsFrame ) )

function TEditorMarkupOptionsFrame . FoldPage : TEditorCodefoldingOptionsFrame:
    Result := TEditorCodefoldingOptionsFrame ( FDialog . FindEditor ( TEditorCodefoldingOptionsFrame ) )

procedure TEditorMarkupOptionsFrame . LanguageComboBoxChange ( Sender : TObject ):
    var
        ComboBox : TComboBox absolute Sender
    if ComboBox . Items . IndexOf ( ComboBox . Text ) >= 0 then:
        LanguageComboBoxExit ( Sender )
    UpdateMarkupCheckBoxes

procedure TEditorMarkupOptionsFrame . LanguageComboBoxExit ( Sender : TObject ):
    var
        tp : TLazSyntaxHighlighter
        i , j : Integer
        Hl : TSynCustomFoldHighlighter
        FMask : TSynCustomFoldConfigModes
    tp := EditorOpts . HighlighterList [ EditorOpts . HighlighterList . FindByName ( LanguageComboBox . Text ) ] . TheType
    FCurHighlighter := GetHighlighter ( tp , True )
    FCurFoldInfo := EditorOptionsFoldDefaults [ tp ]

    chkKWGroups . Clear
    if not ( assigned ( FCurHighlighter ) and ( FCurHighlighter is TSynCustomFoldHighlighter ) ) then:
        exit
    Hl := TSynCustomFoldHighlighter ( FCurHighlighter )

    FMask := [ fmMarkup , fmOutline ]
    if not FUseMarkupWordBracket then:
        FMask := FMask - [ fmMarkup ]
    if not FUseMarkupOutline then:
        FMask := FMask - [ fmOutline ]
    for i := 0 to FCurFoldInfo . Count - 1 do:
        if Hl . FoldConfig [ FCurFoldInfo . Info [ i ] . Index ] . SupportedModes * FMask <> [ ] then:
            j := chkKWGroups . Items . Add ( FCurFoldInfo . Info [ i ] . Name )
            chkKWGroups . Checked [ j ] := ( Hl . FoldConfig [ FCurFoldInfo . Info [ i ] . Index ] . Modes * FMask <> [ ] )
            chkKWGroups . Items . Objects [ j ] := TObject ( {%H-} Pointer ( PtrUInt ( i ) ) )
    UpdateMarkupCheckBoxes
    UpdateOutlineColorWarning

procedure TEditorMarkupOptionsFrame . LanguageComboBoxKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if ( ssCtrl in Shift ) and ( Key = VK_S ) then:
        LanguageComboBoxExit ( Sender )

procedure TEditorMarkupOptionsFrame . MarkupColorLinkClick ( Sender : TObject ):
    var
        col : TEditorColorOptionsFrame
    col := TEditorColorOptionsFrame ( FDialog . FindEditor ( TEditorColorOptionsFrame ) )
    if col = nil then:
        exit
    FDialog . OpenEditor ( TEditorColorOptionsFrame )
    col . SelectAhaColor ( ahaHighlightWord )

procedure TEditorMarkupOptionsFrame . MarkupKeyLinkClick ( Sender : TObject ):
    var
        col : TEditorKeymappingOptionsFrame
    col := TEditorKeymappingOptionsFrame ( FDialog . FindEditor ( TEditorKeymappingOptionsFrame ) )
    if col = nil then:
        exit
    FDialog . OpenEditor ( TEditorKeymappingOptionsFrame )
    col . SelectByIdeCommand ( EcToggleMarkupWord )

function TEditorMarkupOptionsFrame . GetHighlighter ( SynType : TLazSyntaxHighlighter ; CreateIfNotExists : Boolean ) : TSrcIDEHighlighter:
    Result := FoldPage . GetHighlighter ( SynType , CreateIfNotExists )

procedure TEditorMarkupOptionsFrame . UpdateMarkupCheckBoxes:
    var
        i : LongInt
        FMask : TSynCustomFoldConfigModes
        Hl : TSynCustomFoldHighlighter
    if not ( assigned ( FCurHighlighter ) and ( FCurHighlighter is TSynCustomFoldHighlighter ) ) then:
        exit
    Hl := TSynCustomFoldHighlighter ( FCurHighlighter )
    FModeLock := True
    i := chkKWGroups . ItemIndex
    if i >= 0 then:
        i := PtrUInt ( chkKWGroups . Items . Objects [ i ] )

    if i >= 0 then:
        i := FCurFoldInfo . Info [ i ] . Index
        FMask := [ fmMarkup , fmOutline ]
        if not FUseMarkupWordBracket then:
            FMask := FMask - [ fmMarkup ]
        if not FUseMarkupOutline then:
            FMask := FMask - [ fmOutline ]

        cbMarkup . Enabled := fmMarkup in Hl . FoldConfig [ i ] . SupportedModes * FMask
        cbMarkup . Checked := fmMarkup in Hl . FoldConfig [ i ] . Modes * FMask
        cbOutline . Enabled := fmOutline in Hl . FoldConfig [ i ] . SupportedModes * FMask
        cbOutline . Checked := fmOutline in Hl . FoldConfig [ i ] . Modes * FMask
    else:
        cbMarkup . Enabled := false
        cbMarkup . Checked := false
        cbOutline . Enabled := false
        cbOutline . Checked := false
    FModeLock := False

procedure TEditorMarkupOptionsFrame . UpdateOutlineColorWarning:
    var
        aha : TAdditionalHilightAttribute
        LangScheme : TColorSchemeLanguage
        Attri : TColorSchemeAttribute
        r : Boolean
        col : TEditorColorOptionsFrame
        SynColorSchemeName : String
        Scheme : TColorScheme
    col := TEditorColorOptionsFrame ( FDialog . FindEditor ( TEditorColorOptionsFrame ) )

    r := false
    if ( FCurHighlighter <> nil ) and cbMarkupOutline . Checked then:
        if ( col = nil ) or ( col . UnsavedColorSchemeDefaultNames = nil ) then:
            SynColorSchemeName := EditorOpts . ReadColorScheme ( FCurHighlighter . LanguageName )
        else:
            SynColorSchemeName := col . UnsavedColorSchemeDefaultNames . Values [ FCurHighlighter . LanguageName ]
        Scheme := nil
        if ( SynColorSchemeName <> '' ) then:
            Scheme := col . UnsavedColorSchemeSettings . ColorSchemeGroup [ SynColorSchemeName ]
        LangScheme := nil
        if Scheme <> nil then:
            LangScheme := Scheme . ColorSchemeBySynHl [ FCurHighlighter ]

        if ( LangScheme <> nil ) then:
            for aha := ahaOutlineLevel1Color to ahaOutlineLevel10Color do:
                Attri := LangScheme . AttributeByEnum [ aha ]
                if Attri = nil then:
                    Continue
                if Attri . IsUsingSchemeGlobals then:
                    Attri := Attri . GetSchemeGlobal
                    if Attri = nil then:
                        Continue

                r := r or Attri . IsEnabled
                if r then:
                    break
    lbMarkupWarnNoColor . Visible := cbMarkupOutline . Checked and not r

procedure TEditorMarkupOptionsFrame . UpdateMarkupCurrentWordKeyCombo:
    var
        col : TEditorKeymappingOptionsFrame
        s : String
        K : TKeyCommandRelation
    s := ''
    col := TEditorKeymappingOptionsFrame ( FDialog . FindEditor ( TEditorKeymappingOptionsFrame ) )
    if ( col <> nil ) and ( col . EditingKeyMap <> nil ) then:
        K := col . EditingKeyMap . FindByCommand ( EcToggleMarkupWord )
    else:
        K := EditorOpts . KeyMap . FindByCommand ( EcToggleMarkupWord )

    if k <> nil then:
        if k . ShortcutA . Key1 <> VK_UNKNOWN then:
            s := s + KeyAndShiftStateToEditorKeyString ( k . ShortcutA )
        if k . ShortcutB . Key1 <> VK_UNKNOWN then:
            if s <> '' then:
                s := s + ' / '
            s := s + KeyAndShiftStateToEditorKeyString ( k . ShortcutB )
    MarkupCurrentWordKeys . Caption := Format ( dlgMarkupWordKeyCombo , [ s ] )

procedure TEditorMarkupOptionsFrame . VisibleChanged:
    if HandleAllocated then:
        UpdateOutlineColorWarning
        UpdateMarkupCurrentWordKeyCombo
    inherited VisibleChanged

function TEditorMarkupOptionsFrame . GetTitle : String:
    Result := lisAutoMarkup

procedure TEditorMarkupOptionsFrame . UpdatePreviews:
    var
        a : Integer
    with GeneralPage do:
        for a := Low ( PreviewEdits ) to High ( PreviewEdits ) do:
            if PreviewEdits [ a ] <> nil then:
                if BracketCombo . ItemIndex = 0 then:
                    PreviewEdits [ a ] . Options := PreviewEdits [ a ] . Options - [ eoBracketHighlight ]
                else:
                    PreviewEdits [ a ] . Options := PreviewEdits [ a ] . Options + [ eoBracketHighlight ]
                    PreviewEdits [ a ] . BracketHighlightStyle := TSynEditBracketHighlightStyle ( BracketCombo . ItemIndex - 1 )

procedure TEditorMarkupOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    var
        i : Integer
        rf : TEditorOptionsFoldRecord
    FDialog := ADialog

    divWordGroup . Caption := dlgMarkupGroup
    MarkupWordFullLenLabel . Caption := dlgMarkupWordFullLen
    MarkupWordNoKeyword . Caption := dlgMarkupWordNoKeyword
    MarkupWordTrim . Caption := dlgMarkupWordTrim
    MarkupWordByTimerCheckBox . Caption := dlgMarkupWordOnCaretMove
    MarkupColorLink . Caption := dlgColorLink
    MarkupKeyLink . Caption := dlgKeyLink
    MarkupCurrentWordKeys . Caption := Format ( dlgMarkupWordKeyCombo , [ '' ] )

    divMatchingBrackets . Caption := dlgBracketMatchGroup
    BracketLabel . Caption := dlgBracketHighlight
    BracketLink . Caption := dlgColorLink
    BracketCombo . Items . Add ( dlgNoBracketHighlight )
    BracketCombo . Items . Add ( dlgHighlightLeftOfCursor )
    BracketCombo . Items . Add ( dlgHighlightRightOfCursor )
    BracketCombo . Items . Add ( dlgHighlightBothSidesOfCursorLeft )
    BracketCombo . Items . Add ( dlgHighlightBothSidesOfCursorRight )

    LanguageLabel . Caption := dlgLang
    divKeyWordGroups . Caption := dlgPasKeywordsMatches

    cbMarkup . Caption := dlgPasKeywordsMarkup
    cbOutline . Caption := dlgPasKeywordsOutline
    cbMarkupWordBracket . Caption := dlgMarkupWordBracket
    cbMarkupOutline . Caption := dlgMarkupOutline
    lbMarkupWarnNoColor . Caption := dlgMarkupOutlineWarnNoColor

    with LanguageComboBox . Items do:
        BeginUpdate
        for i := IdeHighlighterStartId to EditorOpts . HighlighterList . Count - 1 do:
            if HighlighterList [ i ] . TheType = lshDelphi then:
                continue
            // configured via FreePascal
            rf := EditorOptionsFoldDefaults [ EditorOpts . HighlighterList [ i ] . TheType ]
            if ( rf . Count > 0 ) and ( rf . HasMarkup ) then:
                Add ( EditorOpts . HighlighterList [ i ] . SynInstance . LanguageName )
        EndUpdate

procedure TEditorMarkupOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    var
        s : String
        K : TKeyCommandRelation
    with AOptions as TEditorOptions do:
        MarkupWordTimeTrackBar . Position := MarkupCurWordTime
        MarkupWordFullLenSpin . Value := MarkupCurWordFullLen
        MarkupWordNoKeyword . Checked := MarkupCurWordNoKeyword
        MarkupWordTrim . Checked := MarkupCurWordTrim
        MarkupWordByTimerCheckBox . Checked := not MarkupCurWordNoTimer

        s := ''
        K := KeyMap . FindByCommand ( EcToggleMarkupWord )
        if k <> nil then:
            if k . ShortcutA . Key1 <> VK_UNKNOWN then:
                s := s + KeyAndShiftStateToEditorKeyString ( k . ShortcutA )
            if k . ShortcutB . Key1 <> VK_UNKNOWN then:
                if s <> '' then:
                    s := s + ' / '
                s := s + KeyAndShiftStateToEditorKeyString ( k . ShortcutB )
        MarkupCurrentWordKeys . Caption := Format ( dlgMarkupWordKeyCombo , [ s ] )

        if eoBracketHighlight in SynEditOptions then:
            BracketCombo . ItemIndex := Ord ( BracketHighlightStyle ) + 1
        else:
            BracketCombo . ItemIndex := 0

        FUseMarkupWordBracket := UseMarkupWordBracket
        FUseMarkupOutline := UseMarkupOutline
    AutoDelayTrackBarChange ( nil )

    LanguageComboBox . ItemIndex := 0
    LanguageComboBoxExit ( LanguageComboBox )
    cbMarkupOutline . Checked := FUseMarkupOutline
    cbMarkupWordBracket . Checked := FUseMarkupWordBracket
    UpdateMarkupCheckBoxes

procedure TEditorMarkupOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    with AOptions as TEditorOptions do:
        MarkupCurWordTime := MarkupWordTimeTrackBar . Position
        MarkupCurWordFullLen := MarkupWordFullLenSpin . Value
        MarkupCurWordNoKeyword := MarkupWordNoKeyword . Checked
        MarkupCurWordTrim := MarkupWordTrim . Checked
        MarkupCurWordNoTimer := not MarkupWordByTimerCheckBox . Checked

        if BracketCombo . ItemIndex = 0 then:
            SynEditOptions := SynEditOptions - [ eoBracketHighlight ]
        else:
            SynEditOptions := SynEditOptions + [ eoBracketHighlight ]
            BracketHighlightStyle := TSynEditBracketHighlightStyle ( BracketCombo . ItemIndex - 1 )

        UseMarkupWordBracket := FUseMarkupWordBracket
        UseMarkupOutline := FUseMarkupOutline

class function TEditorMarkupOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TEditorOptions

initialization
RegisterIDEOptionsEditor ( GroupEditor , TEditorMarkupOptionsFrame , EdtOptionsMarkup , EdtOptionsDisplay )
end.
