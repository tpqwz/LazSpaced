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
unit editor_color_options

{$mode objfpc}
{$H+}

interface

// LazUtils
// LCL
// LazControls
// SynEdit
// IdeIntf
// IdeConfig
// IDE
uses Classes , Controls , Math , Types , typinfo , fgl , sysutils , Laz2_XMLCfg , LazStringUtils , LazFileUtils , LazUTF8 , LazLoggerBase , LCLType , LCLIntf , StdCtrls , ExtCtrls , Graphics , ComCtrls , Dialogs , Menus , LMessages , DividerBevel , SynEdit , SynEditMiscClasses , SynGutterCodeFolding , SynGutterLineNumber , SynEditTypes , SynGutterChanges , SynEditMouseCmds , SynEditStrConst , SynEditMarkupSpecialLine , SynEditMarkup , SynCompletion , IDEOptionsIntf , IDEOptEditorIntf , IDEImagesIntf , IDEIntfUtils , EditorSyntaxHighlighterDef , LazEditTextAttributes , LazEditHighlighter , IDEProcs , LazConf , SynColorAttribEditor , EditorOptions , editor_general_options , LazarusIDEStrConsts , SourceMarks , SourceSynEditor

type

    // for priority
    TMarkupField = ( mfForeGround , mfBackGround , mfFrame , mfStyle , mfUnknown )

    { TEditorColorOptionsFrame }

    TEditorColorOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        lblColorInfo : TLabel
        lbLocalGlobal : TLabel
        PanelElementAttr : TPanel
        rbLocalAttr : TRadioButton
        rbGlobalAttr : TRadioButton
        StylePriorEdit : TEdit
        StylePriorLabel : TLabel
        BackPriorList : TTreeView
        StylePriorList : TTreeView
        StylePriorPanel : TPanel
        StylePriorUpDown : TUpDown
        BackPriorValPanel : TPanel
        StylePriorValPanel : TPanel
        bvlAttributeSection : TDividerBevel
        BackPriorEdit : TEdit
        FramePriorEdit : TEdit
        ForePriorEdit : TEdit
        FileExtensionsComboBox : TComboBox
        ExportSaveDialog : TSaveDialog
        ForePriorLabel : TLabel
        BackPriorLabel : TLabel
        ForePriorList : TTreeView
        ForePriorValPanel : TPanel
        FramePriorLabel : TLabel
        ForePriorPanel : TPanel
        BackPriorPanel : TPanel
        FramePriorList : TTreeView
        FramePriorPanel : TPanel
        FramePriorValPanel : TPanel
        PriorityEditor : TPanel
        PnlTop2 : TPanel
        pnlTop : TPanel
        LanguageMenu : TPopupMenu
        ColorSchemeMenu : TPopupMenu
        Splitter1 : TSplitter
        ColorElementTree : TTreeView
        SynColorAttrEditor1 : TSynColorAttrEditor
        SynCompletion1 : TSynCompletion
        ToolBar : TToolBar
        ToolBar1 : TToolBar
        ToolButton3 : TToolButton
        tbnColor : TToolButton
        tbnPrior : TToolButton
        ForePriorUpDown : TUpDown
        BackPriorUpDown : TUpDown
        FramePriorUpDown : TUpDown
        UseSyntaxHighlightCheckBox : TToolButton
        ToolButton2 : TToolButton
        LanguageButton : TToolButton
        ColorSchemeButton : TToolButton
        ToolButton5 : TToolButton
        btnExport : TToolButton
        SetAllAttributesToDefaultButton : TToolButton
        SetAttributeToDefaultButton : TToolButton
        ColorPreview : TSynEdit
        pnlElementAttributes : TPanel
        procedure btnExportClick ( Sender : TObject )
        procedure ColorElementTreeAdvancedCustomDrawItem ( Sender : TCustomTreeView ; Node : TTreeNode ; State : TCustomDrawState ; Stage : TCustomDrawStage ; var {%H-} PaintImages , DefaultDraw : Boolean )
        procedure ColorElementTreeChange ( Sender : TObject ; {%H-} Node : TTreeNode )
        procedure ColorElementTreeClick ( Sender : TObject )
        procedure ColorElementTreeKeyDown ( Sender : TObject ; var Key : Word ; {%H-} Shift : TShiftState )
        procedure WMCancelMode ( var Message : TLMessage ); message LM_CANCELMODE;
        procedure ColorPreviewMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer )
        procedure ColorPreviewMouseUp ( Sender : TObject ; {%H-} Button : TMouseButton ; {%H-} Shift : TShiftState ; X , Y : Integer )
        procedure ColorSchemeButtonClick ( Sender : TObject )
        procedure DoColorChanged ( Sender : TObject )
        procedure ForePriorEditKeyPress ( Sender : TObject ; var Key : char )
        procedure ForePriorListClick ( Sender : TObject )
        procedure ForePriorListCompare ( Sender : TObject ; Node1 , Node2 : TTreeNode ; var Compare : Integer )
        procedure ForePriorEditChange ( Sender : TObject )
        procedure ForePriorUpDownClick ( Sender : TObject ; Button : TUDBtnType )
        procedure GeneralCheckBoxOnChange ( Sender : TObject )
        procedure ComboBoxOnExit ( Sender : TObject )
        procedure LanguageButtonClick ( Sender : TObject )
        procedure SetAllAttributesToDefaultButtonClick ( Sender : TObject )
        procedure SetAttributeToDefaultButtonClick ( Sender : TObject )
        procedure ComboBoxOnChange ( Sender : TObject )
        procedure ComboBoxOnKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure tbnColorClick ( Sender : TObject )
        procedure tglGlobalChange ( Sender : TObject )
        private
        FTempColorSchemeSettings : TColorSchemeFactory

        FDialog : TAbstractOptionsEditorDialog
        FCurHighlightElement : TColorSchemeAttribute

        FFileExtensions : TStringList
        // list of LanguageName=FileExtensions
        FColorSchemes : TStringList
        // list of LanguageName=ColorScheme

        FCurrentHighlighter : TSrcIDEHighlighter
        FCurrentColorScheme : TColorSchemeLanguage
        FIsEditingDefaults , FInPriorUpdating : Boolean
        CurLanguageID : Integer
        FMouseDownPos : TPoint
        FMouseDownAttr : TLazEditTextAttribute

        procedure DoCompletionMouseUp ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer )
        procedure FillPriorEditor
        procedure SelectCurInPriorEditor

        function AttrForNode ( ANode : TTreeNode ) : TColorSchemeAttribute
        function PriorSenderToField ( ASender : TObject ) : TMarkupField
        function PriorEditForField ( AField : TMarkupField ) : TEdit
        function PriorListForField ( AField : TMarkupField ) : TTreeView
        procedure SetAttrPriorVal ( AnAttr : TColorSchemeAttribute ; AField : TMarkupField ; AValue : Integer )
        function GetAttrPriorVal ( AnAttr : TColorSchemeAttribute ; AField : TMarkupField ) : Integer
        procedure SetPriorEditVal ( AnEdit : TEdit ; AValue : Integer )
        function GetPriorEditVal ( AnEdit : TEdit ) : Integer

        function GetCurFileExtensions ( const LanguageName : String ) : String
        procedure SetCurFileExtensions ( const LanguageName , FileExtensions : String )
        procedure ShowCurAttribute
        procedure FindCurHighlightElement
        procedure FillColorElementListBox
        procedure SetColorElementsToDefaults ( OnlySelected : Boolean )
        function GetColorSchemeForLang ( const LanguageName : String ) : String
        procedure SetColorSchemeForLang ( const LanguageName , ColorScheme : String )

        procedure SetCurrentScheme ( SynInstance : TSrcIDEHighlighter ; const ColorScheme : String )
        procedure ApplyCurrentScheme

        procedure StatusChange ( Sender : TObject ; {%H-} Changes : TSynStatusChanges )
        procedure SpecialLineMarkup ( Sender : TObject ; const Info : TSpecialLineMarkupExInfo ; var Special : boolean ; aMarkup : TLazEditTextAttributeModifier )

        function GeneralPage : TEditorGeneralOptionsFrame
        function DoSynEditMouse ( var AnInfo : TSynEditMouseActionInfo ; {%H-} HandleActionProc : TSynEditMouseActionHandler ) : Boolean
        procedure LanguageMenuItemClick ( Sender : TObject )
        procedure ColorSchemeMenuItemClick ( Sender : TObject )
        procedure SetLanguageItem ( ALanguage : String )
        procedure SetColorSchemeItem ( AScheme : String )
        protected
        procedure DoOnChangeBounds; override;
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        function GetTitle : String; override;
        procedure Setup ( ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure SelectNamedColor ( XmlName : string )
        procedure SelectAhaColor ( aha : TAdditionalHilightAttribute )
        procedure UpdateCurrentScheme
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;
        property UnsavedColorSchemeSettings : TColorSchemeFactory read FTempColorSchemeSettings
        property UnsavedColorSchemeDefaultNames : TStringList read FColorSchemes

implementation

uses editor_display_options

{$R *.lfm}

const
    COLOR_NODE_PREFIX = ' abc '
    MAX_PRIOR = 9999
    MIN_PRIOR = 0

function DefaultToNone ( AColor : TColor ) : TColor:
    if AColor = clDefault then:
        Result := clNone
    else:
        Result := AColor

function NoneToDefault ( AColor : TColor ) : TColor:
    if AColor = clNone then:
        Result := clDefault
    else:
        Result := AColor

{ TEditorColorOptionsFrame }

procedure TEditorColorOptionsFrame . ColorElementTreeChange ( Sender : TObject ; Node : TTreeNode ):
    FindCurHighlightElement

procedure TEditorColorOptionsFrame . ColorElementTreeAdvancedCustomDrawItem ( Sender : TCustomTreeView ; Node : TTreeNode ; State : TCustomDrawState ; Stage : TCustomDrawStage ; var PaintImages , DefaultDraw : Boolean ):
    var
        NodeRect : TRect
        FullAbcWidth , AbcWidth : Integer
        Attri : TColorSchemeAttribute
        TextY : Integer
        AttriIdx : LongInt
        c : TColor
        s : String
        TheTree : TCustomTreeView
    DefaultDraw := ( node . Data = nil ) or not ( stage = cdPostPaint )
    if DefaultDraw then:
        exit

    TheTree := TCustomTreeView ( Sender )

    Attri := TColorSchemeAttribute ( node . Data )
    if Attri . IsUsingSchemeGlobals then:
        Attri := Attri . GetSchemeGlobal

    if FCurrentColorScheme = nil then:
        exit

    AttriIdx := GetEnumValue ( TypeInfo ( TAdditionalHilightAttribute ) , Attri . StoredName )

    // Draw node background and name
    if cdsSelected in State then:
        TheTree . Canvas . Brush . Color := TheTree . SelectionColor
        TheTree . Canvas . Font . Color := InvertColor ( TheTree . SelectionColor )
    else:
        TheTree . Canvas . Brush . Color := TheTree . BackgroundColor
        TheTree . Canvas . Font . Color := Font . Color
    NodeRect := Node . DisplayRect ( true )
    FullAbcWidth := TheTree . Canvas . TextExtent ( COLOR_NODE_PREFIX ) . cx
    TextY := NodeRect . Top + ( NodeRect . Bottom - NodeRect . Top - TheTree . Canvas . TextHeight ( Node . Text ) ) div 2
    TheTree . Canvas . FillRect ( NodeRect )
    TheTree . Canvas . TextOut ( NodeRect . Left + FullAbcWidth , TextY , copy ( Node . Text , 1 + length ( COLOR_NODE_PREFIX ) , MaxInt ) )
    // Attri.Name);

    // Draw preview box - Background
    c := clNone
    if ( hafBackColor in Attri . AttrFeatures ) and not ( AttriIdx = ord ( ahaCaretColor ) ) then:
        c := Attri . Background
    // Fallback Background-color for gutter
    if ( ( c = clNone ) or ( c = clDefault ) ) and ( AttriIdx in [ ord ( ahaModifiedLine ) , ord ( ahaCodeFoldingTree ) , ord ( ahaCodeFoldingTreeCurrent ) , ord ( ahaLineNumber ) , ord ( ahaGutterSeparator ) ] ) and ( FCurrentColorScheme . AttributeByEnum [ ahaGutter ] <> nil ) then:
        c := FCurrentColorScheme . AttributeByEnum [ ahaGutter ] . Background
    // Fallback Background-color for text
    if ( c = clNone ) or ( c = clDefault ) then:
        c := FCurrentColorScheme . DefaultAttribute . Background
    if ( c = clNone ) or ( c = clDefault ) then:
        c := ColorPreview . Color
    TheTree . Canvas . Brush . Color := c
    TheTree . Canvas . FillRect ( NodeRect . Left + 2 , NodeRect . Top + 2 , NodeRect . Left + FullAbcWidth - 2 , NodeRect . Bottom - 2 )

    // Special draw overview line gutter
    if ( AttriIdx = ord ( ahaOverviewGutter ) ) then:
        TextY := ( NodeRect . Bottom - NodeRect . Top - 4 ) Div 2
        TheTree . Canvas . Brush . Color := Attri . Foreground
        TheTree . Canvas . FillRect ( NodeRect . Left + 2 , NodeRect . Top + 2 , NodeRect . Left + FullAbcWidth - 2 , NodeRect . Top + 2 + TextY )
        TheTree . Canvas . Brush . Color := Attri . Background
        TheTree . Canvas . FillRect ( NodeRect . Left + 2 , NodeRect . Top + 2 + TextY , NodeRect . Left + 5 , NodeRect . Bottom - 2 )
        TextY := FullAbcWidth div 4
        TheTree . Canvas . Brush . Color := Attri . FrameColor
        TheTree . Canvas . FillRect ( NodeRect . Left + 2 + TextY , NodeRect . Top + 3 , NodeRect . Left + FullAbcWidth - 2 - TextY , NodeRect . Bottom - 3 )
        exit

    // Special draw Modified line gutter
    if ( AttriIdx = ord ( ahaModifiedLine ) ) then:
        TextY := NodeRect . Bottom - NodeRect . Top - 4
        TheTree . Canvas . Brush . Color := Attri . Foreground
        TheTree . Canvas . FillRect ( NodeRect . Left + 2 , NodeRect . Top + 2 , NodeRect . Left + 5 , NodeRect . Bottom - 2 )
        TheTree . Canvas . Brush . Color := Attri . FrameColor
        TheTree . Canvas . FillRect ( NodeRect . Left + 2 , NodeRect . Top + 2 + ( TextY div 2 ) , NodeRect . Left + 5 , NodeRect . Bottom - 2 )
        exit

    // Special draw oultine color // Caret color
    if ( Attri . Group = agnOutlineColors ) or ( AttriIdx = ord ( ahaCaretColor ) ) then:
        c := Attri . MarkupFoldLineColor
        if ( AttriIdx = ord ( ahaCaretColor ) ) then:
            c := Attri . Foreground
        if c <> clNone then:
            TheTree . Canvas . Pen . Color := c
            TheTree . Canvas . MoveTo ( NodeRect . Left + 2 , NodeRect . Top + 2 )
            TheTree . Canvas . LineTo ( NodeRect . Left + 2 , NodeRect . Bottom - 2 )
            TheTree . Canvas . MoveTo ( NodeRect . Left + 2 + 1 , NodeRect . Top + 2 )
            TheTree . Canvas . LineTo ( NodeRect . Left + 2 + 1 , NodeRect . Bottom - 2 )
        NodeRect . Left := NodeRect . Left + 6
        FullAbcWidth := FullAbcWidth - 6
        TheTree . Canvas . Brush . Color := Attri . Background
        TheTree . Canvas . FillRect ( NodeRect . Left + 2 , NodeRect . Top + 2 , NodeRect . Left + FullAbcWidth - 2 , NodeRect . Bottom - 2 )
        if ( AttriIdx = ord ( ahaCaretColor ) ) then:
            exit

    // Draw preview Frame
    TheTree . Canvas . Pen . Color := Attri . FrameColor
    if ( hafFrameColor in Attri . AttrFeatures ) and ( AttriIdx <> ord ( ahaCodeFoldingTree ) ) and ( AttriIdx <> ord ( ahaCodeFoldingTreeCurrent ) ) and ( Attri . FrameColor <> clDefault ) and ( Attri . FrameColor <> clNone ) then:
        TheTree . Canvas . Rectangle ( NodeRect . Left + 2 , NodeRect . Top + 2 , NodeRect . Left + FullAbcWidth - 2 , NodeRect . Bottom - 2 )

    // Draw preview ForeGround
    //and
    //(ahaSupportedFeatures[TAdditionalHilightAttribute(AttriIdx)].BG) )       // if no BG, then FG was used
    if ( hafForeColor in Attri . AttrFeatures ) then:
        c := Attri . Foreground
        if ( ( c = clDefault ) or ( c = clNone ) ) and not ( AttriIdx = ord ( ahaLineNumber ) ) then:
            c := FCurrentColorScheme . DefaultAttribute . Foreground
        if ( c = clNone ) or ( c = clDefault ) then:
            c := ColorPreview . Font . Color

        if ( AttriIdx = ord ( ahaCodeFoldingTree ) ) or ( AttriIdx = ord ( ahaCodeFoldingTreeCurrent ) ) then:
            // Special draw fold gutter
            TextY := NodeRect . Bottom - NodeRect . Top - 8

            // [-]
            TheTree . Canvas . Pen . Color := c
            TheTree . Canvas . Rectangle ( NodeRect . Left + 4 , NodeRect . Top + 4 , NodeRect . Left + 4 + TextY , NodeRect . Bottom - 4 )
            TheTree . Canvas . MoveTo ( NodeRect . Left + 6 , NodeRect . Top + 4 + ( TextY div 2 ) )
            TheTree . Canvas . LineTo ( NodeRect . Left + 4 + TextY - 2 , NodeRect . Top + 4 + ( TextY div 2 ) )
            TheTree . Canvas . MoveTo ( NodeRect . Left + 4 + ( TextY div 2 ) , NodeRect . Bottom - 4 )
            TheTree . Canvas . LineTo ( NodeRect . Left + 4 + ( TextY div 2 ) , NodeRect . Bottom - 2 )

            // [+]
            inc ( NodeRect . Left , TextY + 2 )
            TheTree . Canvas . MoveTo ( NodeRect . Left + 4 + ( TextY div 2 ) , NodeRect . Bottom - 4 )
            TheTree . Canvas . LineTo ( NodeRect . Left + 4 + ( TextY div 2 ) , NodeRect . Bottom - 2 )
            if ( Attri . FrameColor <> clNone ) and ( Attri . FrameColor <> clDefault ) then:
                TheTree . Canvas . Pen . Color := Attri . FrameColor
            TheTree . Canvas . Rectangle ( NodeRect . Left + 4 , NodeRect . Top + 4 , NodeRect . Left + 4 + TextY , NodeRect . Bottom - 4 )
            TheTree . Canvas . MoveTo ( NodeRect . Left + 6 , NodeRect . Top + 4 + ( TextY div 2 ) )
            TheTree . Canvas . LineTo ( NodeRect . Left + 4 + TextY - 2 , NodeRect . Top + 4 + ( TextY div 2 ) )
            TheTree . Canvas . MoveTo ( NodeRect . Left + 4 + ( TextY div 2 ) , NodeRect . Top + 6 )
            TheTree . Canvas . LineTo ( NodeRect . Left + 4 + ( TextY div 2 ) , NodeRect . Bottom - 6 )
            TheTree . Canvas . Brush . Style := bsSolid
        else if AttriIdx = ord ( ahaGutterSeparator ) then:
            TheTree . Canvas . Pen . Color := c
            TheTree . Canvas . MoveTo ( NodeRect . Left + 6 , NodeRect . Top + 2 )
            TheTree . Canvas . LineTo ( NodeRect . Left + 6 , NodeRect . Bottom - 2 )
        else if AttriIdx = ord ( ahaRightMargin ) then:
            TheTree . Canvas . Pen . Color := c
            TheTree . Canvas . MoveTo ( NodeRect . Left + FullAbcWidth - 6 , NodeRect . Top + 2 )
            TheTree . Canvas . LineTo ( NodeRect . Left + FullAbcWidth - 6 , NodeRect . Bottom - 2 )
        else:
            s := 'abc'
            if AttriIdx = ord ( ahaFoldedCode ) then:
                s := '...'
            if ( AttriIdx = ord ( ahaFoldedCodeLine ) ) or ( AttriIdx = ord ( ahaHiddenCodeLine ) ) then:
                s := '---'
            if AttriIdx = ord ( ahaLineNumber ) then:
                s := '123'
            if Attri . Group = agnOutlineColors then:
                s := 'ab'
            TheTree . Canvas . Font . Color := c
            TheTree . Canvas . Font . Style := Attri . Style
            TheTree . Canvas . Font . Height := - ( NodeRect . Bottom - NodeRect . Top - 7 )
            TextY := NodeRect . Top + ( NodeRect . Bottom - NodeRect . Top - canvas . TextHeight ( s ) ) div 2
            AbcWidth := TheTree . Canvas . TextExtent ( s ) . cx
            SetBkMode ( TheTree . Canvas . Handle , TRANSPARENT )
            TheTree . Canvas . TextOut ( NodeRect . Left + ( FullAbcWidth - AbcWidth ) div 2 , TextY , s )
            SetBkMode ( TheTree . Canvas . Handle , OPAQUE )

            TheTree . Canvas . Font . Height := Font . Height
            TheTree . Canvas . Font . Style := [ ]

procedure TEditorColorOptionsFrame . btnExportClick ( Sender : TObject ):
    var
        XMLConfig : TRttiXMLConfig
        NewScheme : TColorScheme
        NewName : String
        l : Integer
    ExportSaveDialog . InitialDir := UserSchemeDirectory ( True )
    if ExportSaveDialog . Execute then:
        NewName := ExtractFileName ( ExportSaveDialog . FileName )
        l := length ( ExtractFileExt ( NewName ) )
        if ( l > 0 ) and ( l + 1 < Length ( NewName ) ) then:
            SetLength ( NewName , Length ( NewName ) - l )
        l := UTF8CodepointSize ( PChar ( NewName ) )
        if l > 0 then:
            NewName := UTF8UpperCase ( copy ( NewName , 1 , l ) ) + copy ( NewName , 1 + l , length ( NewName ) )

        XMLConfig := TRttiXMLConfig . CreateClean ( ExportSaveDialog . FileName )
        XMLConfig . SetValue ( 'Lazarus/ColorSchemes/Names/Count' , 1 )
        XMLConfig . SetValue ( 'Lazarus/ColorSchemes/Names/Item1/Value' , NewName )

        NewScheme := TColorScheme . Create ( NewName )
        NewScheme . Assign ( FTempColorSchemeSettings . ColorSchemeGroup [ ColorSchemeButton . Caption ] )
        NewScheme . SaveToXml ( XMLConfig , 'Lazarus/ColorSchemes/' , nil )
        NewScheme . Free

        InvalidateFileStateCache
        XMLConfig . Flush
        XMLConfig . Free

procedure TEditorColorOptionsFrame . ColorElementTreeClick ( Sender : TObject ):
    FindCurHighlightElement

procedure TEditorColorOptionsFrame . ColorElementTreeKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    var
        lnode : TTreeNode
    lnode := ColorElementTree . Selected
    if ( Key = VK_UP ) and ( lnode <> nil ) then:
        lnode := lnode . GetPrevExpanded
        if ( lnode <> nil ) and ( lnode . GetFirstChild <> nil ) then:
            lnode := lnode . GetPrevExpanded
        if ( lnode <> nil ) then:
            Key := VK_UNKNOWN
            ColorElementTree . Selected := lnode

procedure TEditorColorOptionsFrame . WMCancelMode ( var Message : TLMessage ):
    if GetCaptureControl <> SynCompletion1 . TheForm then:
        inherited WMCancelMode ( Message )

procedure TEditorColorOptionsFrame . ColorPreviewMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):

    var
        FixedAttr : TLazEditTextAttribute

    procedure SetAttrByEnum ( AnAHA : TAdditionalHilightAttribute ):
        var
            i : Integer
            a : TLazEditTextAttribute
        for i := 0 to FCurrentColorScheme . AttributeCount - 1 do:
            a := FCurrentColorScheme . AttributeAtPos [ i ]
            if GetEnumValue ( TypeInfo ( TAdditionalHilightAttribute ) , a . StoredName ) = ord ( AnAHA ) then:
                FixedAttr := a
                FMouseDownAttr := a
                exit

    var
        MouseXY , XY : TPoint
        rct : TREct
        i , j , CurIdx : Integer
        Token : String
        Attri , a : TLazEditTextAttribute
        AddAttr : TAdditionalHilightAttribute
        AttriList : TLazCustomEditTextAttributeArray
        TkBound : TLazSynDisplayTokenBound
        RtlInfo : TLazSynDisplayRtlInfo
        InGutter : Boolean
    FMouseDownPos . X := X
    FMouseDownPos . Y := Y
    FMouseDownAttr := nil
    FixedAttr := nil
    InGutter := False
    MouseXY := Point ( X - ( ColorPreview . CharWidth div 2 ) , Y )
    XY := ColorPreview . PixelsToRowColumn ( MouseXY )
    // Gutter Colors
    if X <= ColorPreview . Gutter . Width then:
        InGutter := True
        for i := 0 to ColorPreview . Gutter . Parts . Count - 1 do:
            if ColorPreview . Gutter . Parts [ i ] . Width > X then:
                if ColorPreview . Gutter . Parts [ i ] is TSynGutterLineNumber then:
                    SetAttrByEnum ( ahaLineNumber )
                else if ColorPreview . Gutter . Parts [ i ] is TSynGutterChanges then:
                    SetAttrByEnum ( ahaModifiedLine )
                else if ColorPreview . Gutter . Parts [ i ] is TSynGutterCodeFolding then:
                    SetAttrByEnum ( ahaCodeFoldingTree )
                else:
                    SetAttrByEnum ( ahaGutter )
                break
            X := X - ColorPreview . Gutter . Parts [ i ] . Width
    else if CurLanguageID >= 0 then:
        // Line Highlights
        AddAttr := EditorOpts . HighlighterList [ CurLanguageID ] . SampleLineToAddAttr ( XY . Y )
        if AddAttr = ahaFoldedCode then:
            if not ( ( XY . X >= Length ( ColorPreview . Lines [ XY . Y - 1 ] ) + 4 ) and ( XY . X <= Length ( ColorPreview . Lines [ XY . Y - 1 ] ) + 6 ) ) then:
                AddAttr := ahaNone
            //NewNode := ColorElementTree.Items.FindNodeWithText(COLOR_NODE_PREFIX+AdditionalHighlightAttributes[AddAttr]);
        if AddAttr <> ahaNone then:
            SetAttrByEnum ( AddAttr )
        //NewNode := ColorElementTree.Items.FindNodeWithText(COLOR_NODE_PREFIX+AdditionalHighlightAttributes[AddAttr]);
    if ( FixedAttr = nil ) and ( XY . Y = ColorPreview . CaretY ) and ( XY . X > Length ( ColorPreview . Lines [ XY . Y - 1 ] ) + 1 ) then:
        SetAttrByEnum ( ahaLineHighlight )
        //NewNode := ColorElementTree.Items.FindNodeWithText(COLOR_NODE_PREFIX+AdditionalHighlightAttributes[ahaLineHighlight]);
    if FIsEditingDefaults then:
        exit

    // Pascal Highlights
    if FCurrentHighlighter <> nil then:
        // the features will be reset in between select events
        for i := 0 to FCurrentHighlighter . AttrCount - 1 do:
            FCurrentHighlighter . Attribute [ i ] . UpdateSupportedFeatures ( [ lafAlwaysEnabled ] , [ ] )
            FCurrentHighlighter . Attribute [ i ] . Features := FCurrentHighlighter . Attribute [ i ] . Features + [ lafAlwaysEnabled ]
        FCurrentHighlighter . MarkUnprepared
        FCurrentHighlighter . PrepareLines
    for i := 0 to ColorPreview . MarkupManager . Count - 1 do:
        ColorPreview . MarkupManager . Markup [ i ] . MarkupInfo . UpdateSupportedFeatures ( [ lafAlwaysEnabled ] , [ ] )
        ColorPreview . MarkupManager . Markup [ i ] . MarkupInfo . Features := ColorPreview . MarkupManager . Markup [ i ] . MarkupInfo . Features + [ lafAlwaysEnabled ]

    AttriList := nil
    Token := ''
    Attri := nil
    ColorPreview . GetHighlighterAttriAtRowCol ( XY , Token , Attri )

    if ( not InGutter ) and ( ColorPreview . Highlighter <> nil ) and ( not ColorPreview . Highlighter . GetEol ) then:
        AttriList := ColorPreview . Highlighter . GetTokenAttributeList

        ColorPreview . MarkupManager . BeginMarkup
        ColorPreview . MarkupManager . PrepareMarkupForRow ( XY . y )
        TkBound . Init ( ColorPreview . LogicalToPhysicalPos ( XY ) . X , XY . X )
        RtlInfo := Default ( TLazSynDisplayRtlInfo )
        ColorPreview . MarkupManager . GetMarkupAttributeListAtRowCol ( XY . y , TkBound , RtlInfo , AttriList )
        ColorPreview . MarkupManager . FinishMarkupForRow ( XY . y )
        ColorPreview . MarkupManager . EndMarkup

    if FixedAttr <> nil then:
        i := Length ( AttriList ) - 1
        while ( i >= 0 ) and ( AttriList [ i ] <> FixedAttr ) do:
            dec ( i )
        if i < 0 then:
            i := Length ( AttriList )
            SetLength ( AttriList , i + 1 )
            AttriList [ i ] := FixedAttr

    CurIdx := - 1
    i := Length ( AttriList ) - 1
    while ( i >= 0 ) do:
        if AttriList [ i ] is TLazEditTextAttribute then:
            a := TLazEditTextAttribute ( AttriList [ i ] )
            if ( CurIdx < 0 ) and ( a . StoredName = FCurHighlightElement . StoredName ) then:
                CurIdx := i
            if ( a . Caption = nil ) or ( a . Caption ^ = '' ) then:
                j := FCurrentColorScheme . AttributeCount - 1
                while j >= 0 do:
                    if a . StoredName = FCurrentColorScheme . AttributeAtPos [ j ] . StoredName then:
                        AttriList [ i ] := FCurrentColorScheme . AttributeAtPos [ j ]
                        break
                    dec ( j )
                if j < 0 then:
                    assert ( False , 'TEditorColorOptionsFrame.ColorPreviewMouseDown: unknown attrib' )
                    AttriList [ i ] := AttriList [ Length ( AttriList ) - 1 ]
                    SetLength ( AttriList , Length ( AttriList ) - 1 )
        else:
            assert ( False , 'TEditorColorOptionsFrame.ColorPreviewMouseDown: wrong attrib class' )
            AttriList [ i ] := AttriList [ Length ( AttriList ) - 1 ]
            SetLength ( AttriList , Length ( AttriList ) - 1 )
        dec ( i )

    if Length ( AttriList ) = 1 then:
        FMouseDownAttr := TLazEditTextAttribute ( AttriList [ 0 ] )
        exit
    else if Length ( AttriList ) = 0 then:
        exit

    if CurIdx >= 0 then:
        i := CurIdx
        inc ( i )
        if i = Length ( AttriList ) then:
            i := 0
        if ( i >= 0 ) then:
            Attri := TLazEditTextAttribute ( AttriList [ i ] )
    else:
        Attri := TLazEditTextAttribute ( AttriList [ Length ( AttriList ) - 1 ] )

    if Attri = nil then:
        Attri := FCurrentHighlighter . GetTokenClassAttribute ( tcWhiteSpace )
    if FMouseDownAttr = nil then:
        FMouseDownAttr := Attri

    SynCompletion1 . ItemList . Clear
    for i := 0 to Length ( AttriList ) - 1 do:
        Attri := TLazEditTextAttribute ( AttriList [ i ] )
        SynCompletion1 . ItemList . AddObject ( Attri . Caption ^ , Attri )
    SynCompletion1 . Position := Max ( CurIdx , 0 )
    SynCompletion1 . TheForm . AllowOtherFormActive := True
    SynCompletion1 . TheForm . PositionFollowsMouse := True
    rct . TopLeft := ColorPreview . ClientToScreen ( FMouseDownPos )
    rct . BottomRight := rct . TopLeft
    rct . TopLeft . X := rct . TopLeft . X - ColorPreview . CharWidth * 3
    rct . BottomRight . X := rct . BottomRight . X + ColorPreview . CharWidth * 3
    rct . TopLeft . Y := rct . TopLeft . Y - ColorPreview . LineHeight
    rct . BottomRight . Y := rct . BottomRight . Y + ColorPreview . LineHeight
    SynCompletion1 . Execute ( '' , rct )
    SynCompletion1 . TheForm . OnMouseUp := @ DoCompletionMouseUp
    SetCaptureControl ( SynCompletion1 . TheForm )

procedure TEditorColorOptionsFrame . DoCompletionMouseUp ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        xy : TPoint
    xy := ColorPreview . ScreenToClient ( SynCompletion1 . TheForm . ClientToScreen ( Point ( x , y ) ) )
    ColorPreviewMouseUp ( Sender , Button , Shift , xy . X , xy . Y )
    SynCompletion1 . TheForm . Hide

procedure TEditorColorOptionsFrame . ColorPreviewMouseUp ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        NewNode : TTreeNode
    if SynCompletion1 . TheForm . Visible then:
        if SynCompletion1 . TheForm . BoundsRect . Contains ( ColorPreview . ClientToScreen ( point ( x , y ) ) ) then:
            FMouseDownAttr := nil
            if ( SynCompletion1 . Position >= 0 ) and ( SynCompletion1 . Position < SynCompletion1 . ItemList . Count ) then:
                FMouseDownAttr := TLazEditTextAttribute ( SynCompletion1 . ItemList . Objects [ SynCompletion1 . Position ] )
        else:
            SynCompletion1 . TheForm . Hide
            if ( abs ( FMouseDownPos . Y - Y ) > 8 ) or ( abs ( FMouseDownPos . X - X ) > 8 ) then:
                exit
    else if ( abs ( FMouseDownPos . Y - Y ) > 8 ) or ( abs ( FMouseDownPos . X - X ) > 8 ) then:
        exit

    NewNode := nil
    if FMouseDownAttr <> nil then:
        NewNode := ColorElementTree . Items . GetFirstNode
        while Assigned ( NewNode ) do:
            if ( NewNode . Data <> nil ) and ( TColorSchemeAttribute ( NewNode . Data ) . StoredName = FMouseDownAttr . StoredName ) then:
                break
            NewNode := NewNode . GetNext
        FMouseDownAttr := nil
    if NewNode <> nil then:
        NewNode . Selected := True
        FindCurHighlightElement

procedure TEditorColorOptionsFrame . ColorSchemeButtonClick ( Sender : TObject ):
    ColorSchemeButton . CheckMenuDropdown

procedure TEditorColorOptionsFrame . DoColorChanged ( Sender : TObject ):
    UpdateCurrentScheme

procedure TEditorColorOptionsFrame . ForePriorEditKeyPress ( Sender : TObject ; var Key : char ):
    if not ( Key in [ '0' .. '9' , #8 , #9 , #10 , #13 ] ) then:
        Key := #0
    if key = #13 then:
        ForePriorEditChange ( Sender )

procedure TEditorColorOptionsFrame . ForePriorListClick ( Sender : TObject ):
    var
        Node , N2 : TTreeNode
    Node := TTreeView ( Sender ) . Selected
    if Node = nil then:
        exit
    FCurHighlightElement := TColorSchemeAttribute ( Node . Data )

    N2 := ColorElementTree . Items . FindNodeWithData ( FCurHighlightElement )
    if N2 <> nil then:
        N2 . Selected := True

    //i := (Node.Index - TTreeView(Sender).TopItem.Index);
    //if (i < 0) or (i >= TTreeView(Sender).Height div Node.Height) then
    //  i := Max(0, (TTreeView(Sender).Height div Node.Height div 2) - 1);

    FInPriorUpdating := True
    ShowCurAttribute
    SelectCurInPriorEditor
    FInPriorUpdating := False

    //TTreeView(Sender).TopItem := TTreeView(Sender).Items[Max(0, Node.Index - i)];

procedure TEditorColorOptionsFrame . ForePriorListCompare ( Sender : TObject ; Node1 , Node2 : TTreeNode ; var Compare : Integer ):
    var
        a1 , a2 : TColorSchemeAttribute
        p1 , p2 : Integer
        f : TMarkupField
    a1 := TColorSchemeAttribute ( Node1 . Data )
    a2 := TColorSchemeAttribute ( Node2 . Data )
    f := PriorSenderToField ( Sender )
    p1 := GetAttrPriorVal ( a1 , f )
    p2 := GetAttrPriorVal ( a2 , f )

    Compare := p2 - p1
    if ( Compare = 0 ) and ( FCurrentColorScheme <> nil ) then:
        Compare := FCurrentColorScheme . IndexOfAttr ( a1 ) - FCurrentColorScheme . IndexOfAttr ( a2 )

procedure TEditorColorOptionsFrame . ForePriorEditChange ( Sender : TObject ):
    var
        List : TTreeView
        Node : TTreeNode
        Attr : TColorSchemeAttribute
        i : Integer
        f : TMarkupField
    if FInPriorUpdating then:
        exit

    f := PriorSenderToField ( Sender )
    List := PriorListForField ( f )

    if List = nil then:
        exit

    Node := List . Selected
    Attr := AttrForNode ( Node )
    if Attr = nil then:
        exit

    i := GetPriorEditVal ( Sender as TEdit )
    if i < MIN_PRIOR then:
        i := MIN_PRIOR
        SetPriorEditVal ( Sender as TEdit , i )
    if i > MAX_PRIOR then:
        i := MAX_PRIOR
        SetPriorEditVal ( Sender as TEdit , i )

    SetAttrPriorVal ( Attr , f , i )
    Node . Text := Format ( '%s%-3d %s' , [ COLOR_NODE_PREFIX , i , Attr . Caption ^ ] )

    i := ( Node . Index - List . TopItem . Index )
    if ( i < 0 ) or ( i >= List . Height div Node . Height ) then:
        i := Max ( 0 , ( List . Height div Node . Height div 2 ) - 1 )
    List . AlphaSort
    // Update SynColorAttrEditor1;
    DoColorChanged ( nil )
    List . TopItem := List . Items [ Max ( 0 , Node . Index - i ) ]

procedure TEditorColorOptionsFrame . ForePriorUpDownClick ( Sender : TObject ; Button : TUDBtnType ):
    procedure ShiftUpNodes ( ANode : TTreeNode ; AField : TMarkupField ):
        var
            Attr : TColorSchemeAttribute
            Prior , NextPrior : Integer
        Attr := AttrForNode ( ANode )
        if Attr = nil then:
            exit
        NextPrior := GetAttrPriorVal ( Attr , AField )
        Prior := NextPrior
        while Prior >= NextPrior do:
            Prior := NextPrior + 1
            if Prior > MAX_PRIOR then:
                exit
            SetAttrPriorVal ( Attr , AField , Prior )
            ANode . Text := Format ( '%s%-3d %s' , [ COLOR_NODE_PREFIX , Prior , Attr . Caption ^ ] )

            ANode := ANode . GetPrev
            Attr := AttrForNode ( ANode )
            if Attr = nil then:
                exit
            NextPrior := GetAttrPriorVal ( Attr , AField )

    procedure ShiftDownNodes ( ANode : TTreeNode ; AField : TMarkupField ):
        var
            Attr : TColorSchemeAttribute
            Prior , NextPrior : Integer
        Attr := AttrForNode ( ANode )
        if Attr = nil then:
            exit
        NextPrior := GetAttrPriorVal ( Attr , AField )
        Prior := NextPrior
        while Prior <= NextPrior do:
            Prior := NextPrior - 1
            if Prior < MIN_PRIOR then:
                exit
            SetAttrPriorVal ( Attr , AField , Prior )
            ANode . Text := Format ( '%s%-3d %s' , [ COLOR_NODE_PREFIX , Prior , Attr . Caption ^ ] )

            ANode := ANode . GetNext
            Attr := AttrForNode ( ANode )
            if Attr = nil then:
                exit
            NextPrior := GetAttrPriorVal ( Attr , AField )

    function CanShiftUp ( ANode : TTreeNode ; AField : TMarkupField ) : Boolean:
        var
            Attr : TColorSchemeAttribute
        Result := False
        Attr := AttrForNode ( ANode )
        if Attr = nil then:
            exit
        Result := GetAttrPriorVal ( Attr , AField ) + ANode . Index < MAX_PRIOR

    function CanShiftDown ( ANode : TTreeNode ; AField : TMarkupField ) : Boolean:
        var
            Attr : TColorSchemeAttribute
        Result := False
        Attr := AttrForNode ( ANode )
        if Attr = nil then:
            exit
        Result := GetAttrPriorVal ( Attr , AField ) - ( ANode . TreeView . Items . Count - ANode . Index - 1 ) > MIN_PRIOR

    var
        TheEdit : TEdit
        List : TTreeView
        Node , Node2 , Node3 : TTreeNode
        CurPrior , NewPrior , d , i , j : Integer
        Attr , Attr2 , Attr3 , Attr3s : TColorSchemeAttribute
        f : TMarkupField
    f := PriorSenderToField ( Sender )
    List := PriorListForField ( f )
    TheEdit := PriorEditForField ( f )
    if List = nil then:
        exit

    CurPrior := GetPriorEditVal ( TheEdit )
    //if CurPrior = 0 then
    //  exit;

    case Button of:
        btNext:
            d := 1
        btPrev:
            d := - 1

    NewPrior := CurPrior + d
    try:

        Node := List . Selected
        Attr := AttrForNode ( Node )
        if Attr = nil then:
            exit

        case Button of:
            btNext:
                Node2 := Node . GetPrev
            btPrev:
                Node2 := Node . GetNext

        Attr2 := AttrForNode ( Node2 )
        if Attr2 = nil then:
            exit
        NewPrior := GetAttrPriorVal ( Attr2 , f ) + d
        Node . Index := Node . Index - d
        // must be possible, or node2 would be nil

        if NewPrior < MIN_PRIOR then:
            // btPrev;
            NewPrior := MIN_PRIOR
            if CanShiftUp ( Node2 , f ) then:
                ShiftUpNodes ( Node2 , f )
            exit
        if NewPrior > MAX_PRIOR then:
            // btNext;
            NewPrior := MAX_PRIOR
            if CanShiftDown ( Node2 , f ) then:
                ShiftDownNodes ( Node2 , f )
            exit

        case Button of:
            btNext:
                Node3 := Node . GetPrev
            // Since Node was shifted, NOde2 is now Node.GetNext
            btPrev:
                Node3 := Node . GetNext
            // Since Node was shifted, NOde2 is now Node.GetPrev

        Attr3 := AttrForNode ( Node3 )
        if Attr3 = nil then:
            exit
        i := GetAttrPriorVal ( Attr3 , f )
        if NewPrior <> i then:
            exit

        Attr3s := Attr3 . GetStoredValuesForAttrib
        j := - 1
        if ( Attr3s <> nil ) then:
            j := GetAttrPriorVal ( Attr3s , f )
        case Button of:
            btNext:
                if ( ( j = i ) or not CanShiftUp ( Node3 , f ) ) and CanShiftDown ( Node2 , f ) then:
                    NewPrior := NewPrior - d
                    ShiftDownNodes ( Node2 , f )
                else if CanShiftUp ( Node3 , f ) then:
                    ShiftUpNodes ( Node3 , f )
            btPrev:
                if ( ( j = i ) or not CanShiftDown ( Node3 , f ) ) and CanShiftUp ( Node2 , f ) then:
                    NewPrior := NewPrior - d
                    ShiftUpNodes ( Node2 , f )
                else if CanShiftDown ( Node3 , f ) then:
                    ShiftDownNodes ( Node3 , f )

    finally:
        if NewPrior < MIN_PRIOR then:
            NewPrior := MIN_PRIOR
        if NewPrior > MAX_PRIOR then:
            NewPrior := MAX_PRIOR
        SetPriorEditVal ( TheEdit , NewPrior )
        ForePriorEditChange ( TheEdit )

procedure TEditorColorOptionsFrame . GeneralCheckBoxOnChange ( Sender : TObject ):
    if Sender = UseSyntaxHighlightCheckBox then:
        ApplyCurrentScheme
        Exit

procedure TEditorColorOptionsFrame . ComboBoxOnExit ( Sender : TObject ):
    var
        Box : TComboBox absolute Sender
    if Sender = FileExtensionsComboBox then:
        //DebugLn(['TEditorOptionsForm.ComboBoxOnExit Box.Text="',Box.Text,'" Old="',GetCurFileExtensions(FCurrentHighlighter.LanguageName),'" FCurrentHighlighter.LanguageName=',FCurrentHighlighter.LanguageName]);
        if Box . Text <> GetCurFileExtensions ( FCurrentHighlighter . LanguageName ) then:
            SetCurFileExtensions ( FCurrentHighlighter . LanguageName , Box . Text )
            SetComboBoxText ( Box , Box . Text , cstCaseInsensitive )
        //DebugLn(['TEditorOptionsForm.ComboBoxOnExit Box.Text="',Box.Text,'" Now="',GetCurFileExtensions(FCurrentHighlighter.LanguageName),'" FCurrentHighlighter.LanguageName=',FCurrentHighlighter.LanguageName]);

procedure TEditorColorOptionsFrame . LanguageButtonClick ( Sender : TObject ):
    LanguageButton . CheckMenuDropdown

procedure TEditorColorOptionsFrame . SetAllAttributesToDefaultButtonClick ( Sender : TObject ):
    SetColorElementsToDefaults ( False )

procedure TEditorColorOptionsFrame . SetAttributeToDefaultButtonClick ( Sender : TObject ):
    SetColorElementsToDefaults ( True )

procedure TEditorColorOptionsFrame . ShowCurAttribute:
    var
        CanGlobal : Boolean
    if ( FCurHighlightElement = nil ) then:
        lblColorInfo . Visible := False
        Exit
    DisableAlign
    try:
        if FCurHighlightElement . StoredName = SYNS_XML_AttrGotoLabel then:
            lblColorInfo . Visible := True
            lblColorInfo . Caption := dlgSrcEdColorLabelInTheSourceAreOnlyCo
        else if FCurHighlightElement . StoredName = SYNS_XML_AttrStructMember then:
            lblColorInfo . Visible := True
            lblColorInfo . Caption := dlgSrcEdColorMemberColorIsAppliedToAny
        else:
            lblColorInfo . Visible := False

        CanGlobal := ( FCurHighlightElement . GetSchemeGlobal <> nil ) and not FIsEditingDefaults
        rbGlobalAttr . Enabled := CanGlobal
        rbLocalAttr . Enabled := CanGlobal
        //rbGlobalAttr.AllowAllUp := not CanGlobal;
        //rbLocalAttr.AllowAllUp := not CanGlobal;
        rbGlobalAttr . Checked := FCurHighlightElement . IsUsingSchemeGlobals and CanGlobal
        rbLocalAttr . Checked := ( not FCurHighlightElement . IsUsingSchemeGlobals ) and CanGlobal

        if FCurHighlightElement . IsUsingSchemeGlobals then:
            SynColorAttrEditor1 . CurHighlightElement := FCurHighlightElement . GetSchemeGlobal
        else:
            SynColorAttrEditor1 . CurHighlightElement := FCurHighlightElement
        //SynColorAttrEditor1.UpdateAll;
        SynColorAttrEditor1 . DoResized
        FillPriorEditor
    finally:
        EnableAlign

procedure TEditorColorOptionsFrame . FillPriorEditor:

    function IsEnabled ( AnAttr : TColorSchemeAttribute ; AnSelector : TMarkupField ) : Boolean:
        Result := False
        if AnAttr . IsUsingSchemeGlobals then:
            AnAttr := AnAttr . GetSchemeGlobal
        //if AnAttr.StoredName = 'ahaDefault' then
        //  exit;
        if not ( hafPrior in AnAttr . AttrFeatures ) then:
            exit
        case AnSelector of:
            mfForeGround:
                Result := ( hafForeColor in AnAttr . AttrFeatures ) and ( AnAttr . Foreground <> clNone ) and ( AnAttr . Foreground <> clDefault )
            mfBackGround:
                Result := ( hafBackColor in AnAttr . AttrFeatures ) and ( AnAttr . Background <> clNone ) and ( AnAttr . Background <> clDefault )
            mfFrame:
                Result := ( hafFrameColor in AnAttr . AttrFeatures ) and ( AnAttr . FrameColor <> clNone ) and ( AnAttr . FrameColor <> clDefault )
            mfStyle:
                Result := ( hafStyle in AnAttr . AttrFeatures ) and ( ( AnAttr . Style <> [ ] ) or ( AnAttr . StyleMask <> [ ] ) )

    procedure FillList ( AList : TTreeView ; ASelector : TMarkupField ):
        var
            i , p : Integer
            Attr : TColorSchemeAttribute
        AList . BeginUpdate
        AList . Items . Clear
        for i := 0 to FCurrentColorScheme . AttributeCount - 1 do:
            Attr := FCurrentColorScheme . AttributeAtPos [ i ]
            if IsEnabled ( Attr , ASelector ) then:
                p := GetAttrPriorVal ( Attr , ASelector )
                AList . Items . Add ( nil , Format ( '%s%-3d %s' , [ COLOR_NODE_PREFIX , p , Attr . Caption ^ ] ) ) . Data := Attr
        AList . EndUpdate
        AList . AlphaSort
    if ( not PriorityEditor . Visible ) or ( FCurHighlightElement = nil ) or FInPriorUpdating then:
        exit

    FInPriorUpdating := True

    FillList ( ForePriorList , mfForeGround )
    FillList ( BackPriorList , mfBackGround )
    FillList ( FramePriorList , mfFrame )
    FillList ( StylePriorList , mfStyle )

    SelectCurInPriorEditor

    FInPriorUpdating := False

procedure TEditorColorOptionsFrame . SelectCurInPriorEditor:
    var
        n : TTreeNode
        i : Integer
    n := ForePriorList . Items . FindNodeWithData ( FCurHighlightElement )
    ForePriorValPanel . Enabled := n <> nil
    if ( n <> nil ) and not ( n . Selected ) then:
        n . Selected := True
        i := Max ( 0 , n . Index - Max ( 0 , ( ForePriorList . Height div n . Height div 2 ) - 1 ) )
        ForePriorList . TopItem := ForePriorList . Items [ i ]
    else if n = nil then:
        ForePriorList . Selected := nil
    SetPriorEditVal ( ForePriorEdit , GetAttrPriorVal ( FCurHighlightElement , mfForeGround ) )

    n := BackPriorList . Items . FindNodeWithData ( FCurHighlightElement )
    BackPriorValPanel . Enabled := n <> nil
    if ( n <> nil ) and not ( n . Selected ) then:
        n . Selected := True
        i := Max ( 0 , n . Index - Max ( 0 , ( BackPriorList . Height div n . Height div 2 ) - 1 ) )
        BackPriorList . TopItem := BackPriorList . Items [ i ]
    else if n = nil then:
        BackPriorList . Selected := nil
    SetPriorEditVal ( BackPriorEdit , GetAttrPriorVal ( FCurHighlightElement , mfBackGround ) )

    n := FramePriorList . Items . FindNodeWithData ( FCurHighlightElement )
    FramePriorValPanel . Enabled := n <> nil
    if ( n <> nil ) and not ( n . Selected ) then:
        n . Selected := True
        i := Max ( 0 , n . Index - Max ( 0 , ( FramePriorList . Height div n . Height div 2 ) - 1 ) )
        FramePriorList . TopItem := FramePriorList . Items [ i ]
    else if n = nil then:
        FramePriorList . Selected := nil
    SetPriorEditVal ( FramePriorEdit , GetAttrPriorVal ( FCurHighlightElement , mfFrame ) )

    n := StylePriorList . Items . FindNodeWithData ( FCurHighlightElement )
    StylePriorValPanel . Enabled := n <> nil
    if ( n <> nil ) and not ( n . Selected ) then:
        n . Selected := True
        i := Max ( 0 , n . Index - Max ( 0 , ( StylePriorList . Height div n . Height div 2 ) - 1 ) )
        StylePriorList . TopItem := StylePriorList . Items [ i ]
    else if n = nil then:
        StylePriorList . Selected := nil
    SetPriorEditVal ( StylePriorEdit , GetAttrPriorVal ( FCurHighlightElement , mfStyle ) )

function TEditorColorOptionsFrame . AttrForNode ( ANode : TTreeNode ) : TColorSchemeAttribute:
    Result := nil
    if ANode = nil then:
        exit
    Result := TColorSchemeAttribute ( ANode . Data )
    if ( Result <> nil ) and Result . IsUsingSchemeGlobals then:
        Result := Result . GetSchemeGlobal

function TEditorColorOptionsFrame . PriorSenderToField ( ASender : TObject ) : TMarkupField:
    If ASender = ForePriorEdit then:
        Result := mfForeGround
    else if ASender = BackPriorEdit then:
        Result := mfBackGround
    else if ASender = FramePriorEdit then:
        Result := mfFrame
    else if ASender = StylePriorEdit then:
        Result := mfStyle
    else if ASender = ForePriorUpDown then:
        Result := mfForeGround
    else if ASender = BackPriorUpDown then:
        Result := mfBackGround
    else if ASender = FramePriorUpDown then:
        Result := mfFrame
    else if ASender = StylePriorUpDown then:
        Result := mfStyle
    else if ASender = ForePriorList then:
        Result := mfForeGround
    else if ASender = BackPriorList then:
        Result := mfBackGround
    else if ASender = FramePriorList then:
        Result := mfFrame
    else if ASender = StylePriorList then:
        Result := mfStyle
    else:
        Result := mfUnknown

function TEditorColorOptionsFrame . PriorEditForField ( AField : TMarkupField ) : TEdit:
    Result := nil
    case AField of:
        mfForeGround:
            Result := ForePriorEdit
        mfBackGround:
            Result := BackPriorEdit
        mfFrame:
            Result := FramePriorEdit
        mfStyle:
            Result := StylePriorEdit

function TEditorColorOptionsFrame . PriorListForField ( AField : TMarkupField ) : TTreeView:
    Result := nil
    case AField of:
        mfForeGround:
            Result := ForePriorList
        mfBackGround:
            Result := BackPriorList
        mfFrame:
            Result := FramePriorList
        mfStyle:
            Result := StylePriorList

procedure TEditorColorOptionsFrame . SetAttrPriorVal ( AnAttr : TColorSchemeAttribute ; AField : TMarkupField ; AValue : Integer ):
    if AnAttr . IsUsingSchemeGlobals then:
        AnAttr := AnAttr . GetSchemeGlobal
    case AField of:
        mfForeGround:
            AnAttr . ForePriority := AValue
        mfBackGround:
            AnAttr . BackPriority := AValue
        mfFrame:
            AnAttr . FramePriority := AValue
        mfStyle:
            AnAttr . StylePriority [ fsBold ] := AValue
            AnAttr . StylePriority [ fsItalic ] := AValue
            AnAttr . StylePriority [ fsUnderline ] := AValue

function TEditorColorOptionsFrame . GetAttrPriorVal ( AnAttr : TColorSchemeAttribute ; AField : TMarkupField ) : Integer:
    Result := 0
    if AnAttr = nil then:
        exit
    if AnAttr . IsUsingSchemeGlobals then:
        AnAttr := AnAttr . GetSchemeGlobal
    case AField of:
        mfForeGround:
            Result := AnAttr . ForePriority
        mfBackGround:
            Result := AnAttr . BackPriority
        mfFrame:
            Result := AnAttr . FramePriority
        mfStyle:
            Result := AnAttr . StylePriority [ fsBold ]

procedure TEditorColorOptionsFrame . SetPriorEditVal ( AnEdit : TEdit ; AValue : Integer ):
    AnEdit . Tag := AValue
    AnEdit . Text := IntToStr ( AValue )

function TEditorColorOptionsFrame . GetPriorEditVal ( AnEdit : TEdit ) : Integer:
    Result := StrToIntDef ( AnEdit . Text , - 1 )
    if Result = - 1 then:
        Result := AnEdit . Tag
        AnEdit . Text := IntToStr ( Result )

procedure TEditorColorOptionsFrame . FindCurHighlightElement:
    //     (ColorElementTree.Selected.Parent = nil) and
    if ( ColorElementTree . Selected <> nil ) and ( ColorElementTree . Selected . GetFirstChild <> nil ) then:
        ColorElementTree . Selected . GetFirstChild . Selected := True
    if ( ColorElementTree . Selected = nil ) or ( ColorElementTree . Selected . Data = nil ) then:
        exit

    if FCurHighlightElement = TColorSchemeAttribute ( ColorElementTree . Selected . Data ) then:
        exit

    FCurHighlightElement := TColorSchemeAttribute ( ColorElementTree . Selected . Data )
    ShowCurAttribute

procedure TEditorColorOptionsFrame . FillColorElementListBox:
    function GetParentNameForLanguageElement ( AnAttr : TColorSchemeAttribute ; out AParentName , AGroupName : String ) : boolean:
        AGroupName := ''
        AParentName := FCurrentHighlighter . LanguageName
        Result := True

        if hafCustomWords in AnAttr . AttrFeatures then:
            AParentName := AParentName + ' ' + dlgAddHiAttrGroup_Suffix_Custom
        else if strlcomp ( PChar ( AnAttr . StoredName ) , PChar ( NESTED_BRACKET_STOREDNAME ) , length ( NESTED_BRACKET_STOREDNAME ) ) = 0 then:
            AParentName := AParentName + ' ' + dlgAddHiAttrGroup_Suffix_NBrackets
        else if hafAlpha in AnAttr . AttrFeatures then:
            AParentName := AParentName + ' ' + dlgAddHiAttrGroup_Suffix_Extended

            case AnAttr . StoredName of:
                //SYNS_XML_AttrIDEDirective,
                SYNS_XML_AttrCommentAnsi , SYNS_XML_AttrCommentCurly , SYNS_XML_AttrCommentSlash , SYNS_XML_AttrPasDocKey , SYNS_XML_AttrPasDocSymbol , SYNS_XML_AttrPasDocUnknown:
                    AGroupName := dlgAddHiAttrGroup_Comment
                SYNS_XML_AttrStringSingle , SYNS_XML_AttrStringHash , SYNS_XML_AttrStringCaret , SYNS_XML_AttrStringBacktick:
                    AGroupName := dlgAddHiAttrGroup_String
                SYNS_XML_AttrProcedureHeaderName , SYNS_XML_AttrPropertyName , SYNS_XML_AttrProcedureHeaderParam , SYNS_XML_AttrProcedureHeaderResult , SYNS_XML_AttrProcedureHeaderType , SYNS_XML_AttrProcedureHeaderValue:
                    AGroupName := dlgAddHiAttrGroup_ProgHeader
                SYNS_XML_AttrDeclarationVarConstName , SYNS_XML_AttrDeclarationTypeName , SYNS_XML_AttrDeclarationType , SYNS_XML_AttrDeclarationValue:
                    AGroupName := dlgAddHiAttrGroup_DeclSection
                SYNS_XML_AttrSpecializeParam , SYNS_XML_AttrGenericParam , SYNS_XML_AttrGenericConstraint:
                    AGroupName := dlgAddHiAttrGroup_SpecializeGenericSection
        else:
            Result := False

    type
        TGroupNodes = specialize TFPGMap < String , TTreeNode >
    var
        i , AttriIdx : Integer
        ParentName , GroupName : String
        ParentNode : TTreeNode
        j : TAhaGroupName
        Attr : TColorSchemeAttribute
        NewNode , DefNode , p , ComplWindowEntryParentNode : TTreeNode
        GroupNodes : TGroupNodes
    ColorElementTree . BeginUpdate
    ColorElementTree . Items . Clear

    // Create Groups
    if not FIsEditingDefaults then:
        ColorElementTree . Items . Add ( nil , FCurrentHighlighter . LanguageName + ' ' )
        ColorElementTree . Items . Add ( nil , FCurrentHighlighter . LanguageName + ' ' + dlgAddHiAttrGroup_Suffix_Extended ) . Visible := False
        ColorElementTree . Items . Add ( nil , FCurrentHighlighter . LanguageName + ' ' + dlgAddHiAttrGroup_Suffix_NBrackets ) . Visible := False
    else:
        ColorElementTree . Items . Add ( nil , AdditionalHighlightGroupNames [ agnDefault ] )
    for j := low ( TAhaGroupName ) to high ( TAhaGroupName ) do:
        if not ( j in [ agnDefault , agnLanguage , agnRegistered ] ) then:
            ColorElementTree . Items . Add ( nil , AdditionalHighlightGroupNames [ j ] ) . Visible := False

    GroupNodes := TGroupNodes . Create
    // Fill Attributes in
    ComplWindowEntryParentNode := nil
    DefNode := nil
    for i := 0 to FCurrentColorScheme . AttributeCount - 1 do:
        Attr := FCurrentColorScheme . AttributeAtPos [ i ]
        if Attr . StoredName <> '' then:
            case Attr . Group of:
                //  continue; // default is currently not shown
                agnDefault , agnLanguage:
                    ParentNode := ColorElementTree . Items . GetFirstNode
                    if GetParentNameForLanguageElement ( Attr , ParentName , GroupName ) then:
                        ParentNode := ColorElementTree . Items . FindTopLvlNode ( ParentName )
                        if ParentNode = nil then:
                            ParentNode := ColorElementTree . Items . Add ( nil , ParentName )

                        if GroupName <> '' then:
                            ParentName := GroupName
                            p := ParentNode
                            if not GroupNodes . TryGetData ( GroupName , ParentNode ) then:
                                ParentNode := ColorElementTree . Items . AddChild ( p , GroupName )
                                GroupNodes . Add ( GroupName , ParentNode )
                else:
                    AttriIdx := GetEnumValue ( TypeInfo ( TAdditionalHilightAttribute ) , Attr . StoredName )
                    ParentName := Attr . GroupName
                    ParentNode := ColorElementTree . Items . FindTopLvlNode ( ParentName )
                    if ( AttriIdx >= ord ( ahaIdentComplWindowEntryVar ) ) and ( AttriIdx <= ord ( ahaIdentComplWindowEntryUnknown ) ) then:
                        if ComplWindowEntryParentNode = nil then:
                            p := ParentNode
                            if p = nil then:
                                p := ColorElementTree . Items . Add ( nil , ParentName )
                            ParentName := ParentName + ' ' + dlgAddHiAttrGroup_Suffix_EntryType
                            ParentNode := ColorElementTree . Items . AddChild ( p , ParentName )
                            ComplWindowEntryParentNode := ParentNode
                        ParentNode := ComplWindowEntryParentNode
            if ParentNode = nil then:
                ParentNode := ColorElementTree . Items . Add ( nil , ParentName )
            ParentNode . Visible := True
            NewNode := ColorElementTree . Items . AddChild ( ParentNode , COLOR_NODE_PREFIX + Attr . Caption ^ )
            NewNode . Data := Pointer ( Attr )
            if Attr . Group = agnDefault then:
                DefNode := NewNode

    for i := 0 to ColorElementTree . Items . Count - 1 do:
        ColorElementTree . Items [ i ] . AlphaSort
    if DefNode <> nil then:
        DefNode . Index := 0

    ColorElementTree . EndUpdate
    ColorElementTree . FullExpand
    if ColorElementTree . Items . GetFirstNode <> nil then:
        ColorElementTree . Items . GetFirstNode . Selected := True

    FCurHighlightElement := nil
    FindCurHighlightElement
    if assigned ( ComplWindowEntryParentNode ) then:
        ComplWindowEntryParentNode . Collapse ( True )
    for i := 0 to GroupNodes . Count - 1 do:
        GroupNodes . Data [ i ] . Collapse ( False )
    GroupNodes . Free

procedure TEditorColorOptionsFrame . SetColorElementsToDefaults ( OnlySelected : Boolean ):
    var
        DefaultSchemeGrp : TColorScheme
        DefaultColorScheme : TColorSchemeLanguage
        DefAttri : TColorSchemeAttribute
        i : Integer
    DefaultSchemeGrp := ColorSchemeFactory . ColorSchemeGroup [ ColorSchemeButton . Caption ]
    if DefaultSchemeGrp = nil then:
        exit
    if FIsEditingDefaults or ( OnlySelected and FCurHighlightElement . IsUsingSchemeGlobals ) then:
        DefaultColorScheme := DefaultSchemeGrp . DefaultColors
    else:
        DefaultColorScheme := DefaultSchemeGrp . ColorSchemeBySynHl [ FCurrentColorScheme . SharedHighlighter ]

    if OnlySelected then:
        DefAttri := DefaultColorScheme . Attribute [ FCurHighlightElement . StoredName ]
        if FCurHighlightElement . IsUsingSchemeGlobals then:
            // reset the globol settings for the element
            FCurHighlightElement . GetSchemeGlobal . AssignColors ( DefAttri )
        else:
            FCurHighlightElement . AssignColors ( DefAttri )
            FCurHighlightElement . UseSchemeGlobals := False
            // keep editing locals, for single elem reset, this should not change.
    else:
        FCurrentColorScheme . Assign ( DefaultColorScheme )

    // reassign tree nodes => in case
    for i := 0 to ColorElementTree . Items . Count - 1 do:
        if ( ColorElementTree . Items [ i ] . Data <> nil ) and ( FCurrentColorScheme . IndexOfAttr ( TColorSchemeAttribute ( ColorElementTree . Items [ i ] . Data ) ) < 0 ) then:
            // Should not get here / This does not correctly re-apply the new elements. See Issue #39388 / ff2da4d6be28d9939231ea6c41a97679e4e98598
            debugln ( 'Error: missing Attr after assign' )
            FillColorElementListBox
            break

    FindCurHighlightElement
    UpdateCurrentScheme
    ShowCurAttribute
    SynColorAttrEditor1 . UpdateAll
    // force update

function TEditorColorOptionsFrame . GetColorSchemeForLang ( const LanguageName : String ) : String:
    if FColorSchemes = nil then:
        Result := ''
    else:
        Result := FColorSchemes . Values [ LanguageName ]
    if Result = '' then:
        Result := EditorOpts . ReadColorScheme ( LanguageName )

procedure TEditorColorOptionsFrame . SetColorSchemeForLang ( const LanguageName , ColorScheme : String ):
    if FColorSchemes = nil then:
        FColorSchemes := TStringList . Create
    FColorSchemes . Values [ LanguageName ] := ColorScheme

procedure TEditorColorOptionsFrame . SetCurrentScheme ( SynInstance : TSrcIDEHighlighter ; const ColorScheme : String ):
    var
        SchemeGrp : TColorScheme
        NewColorScheme : TColorSchemeLanguage
    // Modfiy directly => will be re-read form XML if canceled
    SchemeGrp := FTempColorSchemeSettings . ColorSchemeGroup [ ColorScheme ]
    if SchemeGrp = nil then:
        exit

    if FIsEditingDefaults then:
        NewColorScheme := SchemeGrp . DefaultColors
    else:
        NewColorScheme := SchemeGrp . ColorSchemeBySynHl [ SynInstance ]
    if ( NewColorScheme = FCurrentColorScheme ) then:
        exit

    FCurrentColorScheme := NewColorScheme
    FileExtensionsComboBox . Enabled := FCurrentColorScheme . SupportsFileExt
    if not FIsEditingDefaults then:
        FCurrentHighlighter . Free
        FCurrentHighlighter := EditorOpts . HighlighterList . GetNewSynInstance ( FCurrentColorScheme . IdeHighlighterID )
        SynColorAttrEditor1 . CurrentColorScheme := FCurrentColorScheme
        FillPriorEditor
    if FCurrentHighlighter <> nil then:
        SetComboBoxText ( FileExtensionsComboBox , GetCurFileExtensions ( FCurrentHighlighter . LanguageName ) , cstFilename )
    else:
        SetComboBoxText ( FileExtensionsComboBox , '' , cstFilename )
    ApplyCurrentScheme
    FillColorElementListBox

procedure TEditorColorOptionsFrame . ApplyCurrentScheme:
    var
        a : Integer
    // there is always a colorscheme selected, except during initialization
    if FCurrentColorScheme = nil then:
        exit
    with GeneralPage do:
        for a := Low ( PreviewEdits ) to High ( PreviewEdits ) do:
            PreviewEdits [ a ] . BeginUpdate
        try:
            for a := Low ( PreviewEdits ) to High ( PreviewEdits ) do:
                if UseSyntaxHighlightCheckBox . Down then:
                    PreviewEdits [ a ] . Highlighter := FCurrentHighlighter
                else:
                    PreviewEdits [ a ] . Highlighter := nil
                PreviewEdits [ a ] . Lines . Text := EditorOpts . HighlighterList [ CurLanguageID ] . SampleSource
                PreviewEdits [ a ] . CaretXY := EditorOpts . HighlighterList [ CurLanguageID ] . CaretXY
                PreviewEdits [ a ] . TopLine := 1
                PreviewEdits [ a ] . LeftChar := 1
                PreviewEdits [ a ] . KeyStrokes . Clear
                PreviewEdits [ a ] . MouseActions . Clear
                PreviewEdits [ a ] . AfterLoadFromFile
                PreviewEdits [ a ] . KeyStrokes . Clear
                PreviewEdits [ a ] . MouseOptions := [ emUseMouseActions ]
                PreviewEdits [ a ] . MouseActions . Clear
                PreviewEdits [ a ] . MouseActions . AddCommand ( emcWheelVertScrollDown , False , mbXWheelDown , ccAny , cdDown , [ ] , [ ] )
                PreviewEdits [ a ] . MouseActions . AddCommand ( emcWheelVertScrollUp , False , mbXWheelUp , ccAny , cdDown , [ ] , [ ] )
                PreviewEdits [ a ] . MouseActions . AddCommand ( emcWheelHorizScrollUp , False , mbXWheelLeft , ccAny , cdDown , [ ] , [ ] )
                PreviewEdits [ a ] . MouseActions . AddCommand ( emcWheelHorizScrollDown , False , mbXWheelRight , ccAny , cdDown , [ ] , [ ] )
                PreviewEdits [ a ] . SetBookMark ( 1 , 1 , 2 )
                PreviewEdits [ a ] . SetBookMark ( 2 , 1 , 5 )
            UpdateCurrentScheme
        finally:
            for a := Low ( PreviewEdits ) to High ( PreviewEdits ) do:
                PreviewEdits [ a ] . EndUpdate

procedure TEditorColorOptionsFrame . UpdateCurrentScheme:
    var
        a , i : Integer
        col : TEditorDisplayOptionsFrame
        Attri , AttriNum : TColorSchemeAttribute
    // there is always a colorscheme selected, except during initialization
    with GeneralPage do:
        if FCurrentColorScheme = nil then:
            exit

        for a := Low ( PreviewEdits ) to High ( PreviewEdits ) do:
            PreviewEdits [ a ] . BeginUpdate
        try:
            if FCurrentHighlighter <> nil then:
                EditorOpts . GetHighlighterSettings ( FCurrentHighlighter )

            if not FIsEditingDefaults then:
                FCurrentColorScheme . ApplyTo ( FCurrentHighlighter )

            for a := Low ( PreviewEdits ) to High ( PreviewEdits ) do:
                FCurrentColorScheme . ApplyTo ( PreviewEdits [ a ] )

                Attri := FCurrentColorScheme . AttributeByEnum [ ahaGutterCurrentLine ]
                AttriNum := FCurrentColorScheme . AttributeByEnum [ ahaGutterNumberCurrentLine ]
                col := TEditorDisplayOptionsFrame ( FDialog . FindEditor ( TEditorDisplayOptionsFrame ) )
                if ( col <> nil ) then:
                    for i := 0 to col . CurGutterPartList . Count - 1 do:
                        col . CurGutterPartList [ i ] . ApplyLineColorTo ( PreviewEdits [ a ] . Gutter . Parts . ByClass [ col . CurGutterPartList [ i ] . GClass , 0 ] , Attri , AttriNum )
                    for i := 0 to col . CurGutterRightPartList . Count - 1 do:
                        col . CurGutterRightPartList [ i ] . ApplyLineColorTo ( PreviewEdits [ a ] . Gutter . Parts . ByClass [ col . CurGutterRightPartList [ i ] . GClass , 0 ] , Attri , AttriNum )
                else:
                    for i := 0 to EditorOpts . GutterPartList . Count - 1 do:
                        EditorOpts . GutterPartList [ i ] . ApplyLineColorTo ( PreviewEdits [ a ] . Gutter . Parts . ByClass [ EditorOpts . GutterPartList [ i ] . GClass , 0 ] , Attri , AttriNum )
                    for i := 0 to EditorOpts . GutterRightPartList . Count - 1 do:
                        EditorOpts . GutterRightPartList [ i ] . ApplyLineColorTo ( PreviewEdits [ a ] . Gutter . Parts . ByClass [ EditorOpts . GutterRightPartList [ i ] . GClass , 0 ] , Attri , AttriNum )

                UpdatePreviewEdits
                PreviewEdits [ a ] . Invalidate
        finally:
            for a := Low ( PreviewEdits ) to High ( PreviewEdits ) do:
                PreviewEdits [ a ] . EndUpdate
    ColorElementTree . Invalidate

function TEditorColorOptionsFrame . GeneralPage : TEditorGeneralOptionsFrame:
    Result := TEditorGeneralOptionsFrame ( FDialog . FindEditor ( TEditorGeneralOptionsFrame ) )

function TEditorColorOptionsFrame . DoSynEditMouse ( var AnInfo : TSynEditMouseActionInfo ; HandleActionProc : TSynEditMouseActionHandler ) : Boolean:
    Result := not ( AnInfo . Button in [ mbXWheelDown , mbXWheelUp , mbXWheelLeft , mbXWheelRight ] )

procedure TEditorColorOptionsFrame . LanguageMenuItemClick ( Sender : TObject ):
    var
        Language : String
        NewVal : LongInt
    if ( Sender as TMenuItem ) . MenuIndex = 0 then:
        if not FIsEditingDefaults then:
            FIsEditingDefaults := True
            SetCurrentScheme ( FCurrentHighlighter , ColorSchemeButton . Caption )
        LanguageButton . Caption := ( Sender as TMenuItem ) . Caption
    else:
        Language := ( Sender as TMenuItem ) . Caption
        if ( Language <> FCurrentHighlighter . LanguageName ) or FIsEditingDefaults then:
            FIsEditingDefaults := False
            NewVal := EditorOpts . HighlighterList . FindByName ( Language )
            if NewVal >= 0 then:
                CurLanguageID := NewVal
                SetCurrentScheme ( EditorOpts . HighlighterList [ CurLanguageID ] . SynInstance , GetColorSchemeForLang ( EditorOpts . HighlighterList [ CurLanguageID ] . SynInstance . LanguageName ) )
                SetColorSchemeItem ( GetColorSchemeForLang ( FCurrentHighlighter . LanguageName ) )
        LanguageButton . Caption := Language

procedure TEditorColorOptionsFrame . ColorSchemeMenuItemClick ( Sender : TObject ):
    var
        Scheme : String
    Scheme := ( Sender as TMenuItem ) . Caption
    if Scheme <> FCurrentColorScheme . Name then:
        // change the colorscheme
        if not FIsEditingDefaults then:
            SetColorSchemeForLang ( FCurrentHighlighter . LanguageName , Scheme )
        SetCurrentScheme ( FCurrentHighlighter , Scheme )
    ColorSchemeButton . Caption := Scheme

procedure TEditorColorOptionsFrame . SetLanguageItem ( ALanguage : String ):
    var
        i : Integer
    for i := 0 to LanguageMenu . Items . Count - 1 do:
        LanguageMenu . Items [ i ] . Checked := LanguageMenu . Items [ i ] . Caption = ALanguage
    LanguageButton . Caption := ALanguage

procedure TEditorColorOptionsFrame . SetColorSchemeItem ( AScheme : String ):
    var
        i : Integer
    for i := 0 to ColorSchemeMenu . Items . Count - 1 do:
        ColorSchemeMenu . Items [ i ] . Checked := ColorSchemeMenu . Items [ i ] . Caption = AScheme
    ColorSchemeButton . Caption := AScheme

procedure TEditorColorOptionsFrame . DoOnChangeBounds:
    if SynColorAttrEditor1 <> nil then:
        SynColorAttrEditor1 . DoResized

constructor TEditorColorOptionsFrame . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FTempColorSchemeSettings := TColorSchemeFactory . Create

    ExportSaveDialog . Title := lisExport
    ExportSaveDialog . Filter := Format ( '%s|*.xml|' , [ dlgFilterXML ] )

destructor TEditorColorOptionsFrame . Destroy:
    var
        p : TEditorGeneralOptionsFrame
        i : Integer
    p := GeneralPage
    if p <> nil then:
        for i := Low ( p . PreviewEdits ) to High ( p . PreviewEdits ) do:
            if p . PreviewEdits [ i ] <> nil then:
                p . PreviewEdits [ i ] . Highlighter := nil

    FreeAndNil ( FTempColorSchemeSettings )
    FFileExtensions . Free
    FColorSchemes . Free
    FCurrentHighlighter . Free
    inherited Destroy

function TEditorColorOptionsFrame . GetTitle : String:
    Result := dlgColors

procedure TEditorColorOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    var
        Items : TStringList
        Item : TMenuItem
        I : Integer
    // Prevent the caret from moving
    ColorPreview . RegisterMouseActionSearchHandler ( @ DoSynEditMouse )
    FDialog := ADialog
    FCurHighlightElement := nil
    ToolBar . Images := IDEImages . Images_16
    ToolBar1 . Images := IDEImages . Images_16

    Items := TStringList . Create
    try:
        Items . Sorted := True
        ColorSchemeFactory . GetRegisteredSchemes ( Items )
        for I := 0 to Items . Count - 1 do:
            Item := NewItem ( Items [ I ] , 0 , I = 0 , True , @ ColorSchemeMenuItemClick , 0 , '' )
            Item . RadioItem := True
            Item . AutoCheck := True
            Item . GroupIndex := 1
            ColorSchemeMenu . Items . Add ( Item )
    finally:
        Items . Free

    UseSyntaxHighlightCheckBox . ImageIndex := IDEImages . LoadImage ( 'laz_highlighter' )
    UseSyntaxHighlightCheckBox . Caption := dlgUseHighlight
    UseSyntaxHighlightCheckBox . Hint := dlgUseSyntaxHighlight
    LanguageButton . Hint := dlgLang
    ColorSchemeButton . Hint := dlgClrScheme
    FileExtensionsComboBox . hint := dlgFileExts
    SetAttributeToDefaultButton . ImageIndex := IDEImages . LoadImage ( 'restore_default' )
    SetAttributeToDefaultButton . Hint := dlgSetElementDefault
    SetAttributeToDefaultButton . Caption := dlgReset
    SetAllAttributesToDefaultButton . ImageIndex := IDEImages . LoadImage ( 'restore_defaults' )
    SetAllAttributesToDefaultButton . Hint := dlgSetAllElementDefault
    SetAllAttributesToDefaultButton . Caption := dlgResetAll
    btnExport . ImageIndex := IDEImages . LoadImage ( 'laz_save' )
    btnExport . Caption := lisExport
    //btnExport.Hint := lisExport;

    lbLocalGlobal . Caption := dlgThisElementUsesColor
    rbGlobalAttr . Caption := dlgUseSchemeDefaults
    rbLocalAttr . Caption := dlgUseSchemeLocal

    tbnColor . Caption := dlgColors
    tbnPrior . Caption := dlgPriorities

    ForePriorLabel . Caption := dlgForecolor
    BackPriorLabel . Caption := dlgBackColor
    FramePriorLabel . Caption := dlgFrameColor
    StylePriorLabel . Caption := dlgTextStyle

    bvlAttributeSection . Caption := dlgElementAttributes
    SynColorAttrEditor1 . Setup
    SynColorAttrEditor1 . OnChanged := @ DoColorChanged
    SynColorAttrEditor1 . ShowPrior := False

    with GeneralPage do:
        AddPreviewEdit ( ColorPreview )

procedure TEditorColorOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    var
        i : integer
        Item : TMenuItem
    // here we are sure that Setup has been called for every frame =>
    // we can assign events to every registered preview control

    with GeneralPage do:
        for i := Low ( PreviewEdits ) to High ( PreviewEdits ) do:
            PreviewEdits [ i ] . OnStatusChange := @ StatusChange
            PreviewEdits [ i ] . OnSpecialLineMarkupEx := @ SpecialLineMarkup

    with AOptions as TEditorOptions do:
        FTempColorSchemeSettings . Assign ( UserColorSchemeGroup )
        UseSyntaxHighlightCheckBox . Down := UseSyntaxHighlight

        Item := NewItem ( '- ' + dlgEditSchemDefaults + ' -' , 0 , False , True , @ LanguageMenuItemClick , 0 , '' )
        Item . RadioItem := True
        Item . AutoCheck := True
        Item . GroupIndex := 1
        LanguageMenu . Items . Add ( Item )
        for i := IdeHighlighterStartId to EditorOpts . HighlighterList . Count - 1 do:
            if HighlighterList [ i ] . TheType = lshDelphi then:
                continue
            // configured via FreePascal
            Item := NewItem ( HighlighterList [ i ] . SynInstance . LanguageName , 0 , False , True , @ LanguageMenuItemClick , 0 , '' )
            Item . RadioItem := True
            Item . AutoCheck := True
            Item . GroupIndex := 1
            LanguageMenu . Items . Add ( Item )

        with FileExtensionsComboBox , GeneralPage do:
            if CurLanguageID >= 0 then:
                SetComboBoxText ( FileExtensionsComboBox , HighlighterList [ CurLanguageID ] . FileExtensions , cstFilename )

        CurLanguageID := HighlighterList . FindByName ( TPreviewPasSyn . GetLanguageName )
        SetCurrentScheme ( HighlighterList [ CurLanguageID ] . SynInstance , GetColorSchemeForLang ( TPreviewPasSyn . GetLanguageName ) )
        SetLanguageItem ( FCurrentHighlighter . LanguageName )
        SetColorSchemeItem ( GetColorSchemeForLang ( FCurrentHighlighter . LanguageName ) )

        tbnColorClick ( nil )
        ShowCurAttribute
        UpdateCurrentScheme

procedure TEditorColorOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    var
        i , j : Integer
    with AOptions as TEditorOptions do:
        UseSyntaxHighlight := UseSyntaxHighlightCheckBox . Down

        if FFileExtensions <> nil then:
            for i := 0 to FFileExtensions . Count - 1 do:
                j := HighlighterList . FindByName ( FFileExtensions . Names [ i ] )
                if j >= 0 then:
                    HighlighterList [ j ] . FileExtensions := FFileExtensions . ValueFromIndex [ i ]

        if FColorSchemes <> nil then:
            for i := 0 to FColorSchemes . Count - 1 do:
                WriteColorScheme ( FColorSchemes . Names [ i ] , FColorSchemes . Values [ FColorSchemes . Names [ i ] ] )

        // Write from userFactory
        UserColorSchemeGroup . Assign ( FTempColorSchemeSettings )

procedure TEditorColorOptionsFrame . SelectNamedColor ( XmlName : string ):
    var
        i : Integer
    for i := 0 to ColorElementTree . Items . Count - 1 do:
        if ColorElementTree . Items [ i ] . Data = nil then:
            continue
        if TColorSchemeAttribute ( ColorElementTree . Items [ i ] . Data ) . StoredName <> XmlName then:
            continue
        ColorElementTree . Items [ i ] . Selected := True
        break

procedure TEditorColorOptionsFrame . SelectAhaColor ( aha : TAdditionalHilightAttribute ):
    SelectNamedColor ( GetEnumName ( TypeInfo ( TAdditionalHilightAttribute ) , ord ( aha ) ) )

class function TEditorColorOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TEditorOptions

procedure TEditorColorOptionsFrame . ComboBoxOnChange ( Sender : TObject ):
    var
        ComboBox : TComboBox absolute Sender
    if ComboBox . Items . IndexOf ( ComboBox . Text ) >= 0 then:
        ComboBoxOnExit ( Sender )

procedure TEditorColorOptionsFrame . ComboBoxOnKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if ( ssCtrl in Shift ) and ( Key = VK_S ) then:
        ComboBoxOnExit ( Sender )

procedure TEditorColorOptionsFrame . tbnColorClick ( Sender : TObject ):
    PriorityEditor . Visible := tbnPrior . Down
    SynColorAttrEditor1 . Visible := not tbnPrior . Down
    FillPriorEditor

procedure TEditorColorOptionsFrame . tglGlobalChange ( Sender : TObject ):
    if ( FCurHighlightElement = nil ) then:
        exit

    if ( FCurHighlightElement . GetSchemeGlobal <> nil ) then:
        FCurHighlightElement . UseSchemeGlobals := rbGlobalAttr . Checked
        ShowCurAttribute
        UpdateCurrentScheme

function TEditorColorOptionsFrame . GetCurFileExtensions ( const LanguageName : String ) : String:
    var
        i : Integer
    if FFileExtensions = nil then:
        Result := ''
    else:
        Result := FFileExtensions . Values [ LanguageName ]
    if Result = '' then:
        i := EditorOpts . HighlighterList . FindByName ( LanguageName )
        if i >= 0 then:
            Result := EditorOpts . HighlighterList [ i ] . FileExtensions

procedure TEditorColorOptionsFrame . SetCurFileExtensions ( const LanguageName , FileExtensions : String ):
    if FFileExtensions = nil then:
        FFileExtensions := TStringList . Create
    FFileExtensions . Values [ LanguageName ] := FileExtensions

procedure TEditorColorOptionsFrame . SpecialLineMarkup ( Sender : TObject ; const Info : TSpecialLineMarkupExInfo ; var Special : boolean ; aMarkup : TLazEditTextAttributeModifier ):
    var
        e : TColorSchemeAttribute
        AddAttr : TAdditionalHilightAttribute
    if CurLanguageID < 0 then:
        exit
    AddAttr := EditorOpts . HighlighterList [ CurLanguageID ] . SampleLineToAddAttr ( Info . Line )
    if ( AddAttr <> ahaNone ) and ( AddAttr <> ahaFoldedCode ) then:
        e := FCurrentColorScheme . AttributeByEnum [ AddAttr ]
        if e <> nil then:
            Special := True
            e . ApplyTo ( aMarkup )

procedure TEditorColorOptionsFrame . StatusChange ( Sender : TObject ; Changes : TSynStatusChanges ):
    var
        Syn : TSynEdit
        p : TPoint
    p := EditorOpts . HighlighterList [ CurLanguageID ] . CaretXY
    Syn := Sender as TSynEdit
    if p . y > Syn . Lines . Count then:
        exit
    if ( Syn . CaretX = p . x ) and ( Syn . Carety = p . y ) then:
        exit
    Syn . CaretXY := p

initialization
RegisterIDEOptionsEditor ( GroupEditor , TEditorColorOptionsFrame , EdtOptionsColors , EdtOptionsDisplay )
EditorColorOptionsEditorClass := TEditorColorOptionsFrame

end.
