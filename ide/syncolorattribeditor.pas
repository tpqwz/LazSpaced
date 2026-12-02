unit SynColorAttribEditor

{$mode objfpc}
{$H+}

interface

// LCL
// IdeIntf
// SynEdit
// IdeConfig
// IDE
uses Classes , Controls , sysutils , types , typinfo , math , FPCanvas , LCLIntf , Forms , StdCtrls , ExtCtrls , Graphics , GraphUtil , ColorBox , Dialogs , Menus , Spin , EditorSyntaxHighlighterDef , SynEditTypes , SynHighlighterPas , LazEditTextAttributes , EnvironmentOpts , EditorOptions , SourceMarks , LazarusIDEStrConsts

type

    { TSynColorAttrEditor }

    TSynColorAttrEditor = class ( TFrame ):
        BackPriorLabel : TLabel
        BackPriorSpin : TSpinEdit
        BackGroundColorBox : TColorBox
        BackGroundLabel : TLabel
        ColorDialog1 : TColorDialog
        FeaturePastEOLCheckBox : TCheckBox
        dropCustomWordKind : TComboBox
        ForePriorLabel : TLabel
        ForePriorSpin : TSpinEdit
        lbFiller1 : TLabel
        lbCustomWords : TLabel
        lbFiller10 : TLabel
        lbFiller2 : TLabel
        lbFiller3 : TLabel
        lbFiller4 : TLabel
        lbFiller5 : TLabel
        lbFiller6 : TLabel
        lbFiller7 : TLabel
        lbFiller8 : TLabel
        lbFiller9 : TLabel
        lblInfo : TLabel
        MarkupFoldStyleBox : TComboBox
        MarkupFoldAlphaSpin : TSpinEdit
        MarkupFoldAlphaLabel : TLabel
        MarkupFoldColorUseDefaultCheckBox : TCheckBox
        MarkupFoldColorBox : TColorBox
        FramePriorSpin : TSpinEdit
        FramePriorLabel : TLabel
        FrameStyleBox : TComboBox
        FrameEdgesBox : TComboBox
        FrameColorBox : TColorBox
        BackGroundUseDefaultCheckBox : TCheckBox
        FrameColorUseDefaultCheckBox : TCheckBox
        ForegroundColorBox : TColorBox
        ForeAlphaLabel : TLabel
        BackAlphaLabel : TLabel
        FrameAlphaLabel : TLabel
        edCustomWord : TMemo
        Panel1 : TPanel
        Panel10 : TPanel
        Panel11 : TPanel
        Panel12 : TPanel
        Panel13 : TPanel
        Panel14 : TPanel
        Panel15 : TPanel
        Panel16 : TPanel
        Panel17 : TPanel
        Panel18 : TPanel
        Panel19 : TPanel
        Panel2 : TPanel
        Panel20 : TPanel
        Panel21 : TPanel
        Panel22 : TPanel
        PnlFeaturePastEOL : TPanel
        pnlWords : TPanel
        Panel3 : TPanel
        Panel4 : TPanel
        Panel5 : TPanel
        Panel6 : TPanel
        Panel7 : TPanel
        Panel8 : TPanel
        Panel9 : TPanel
        pnlFrameHost2 : TPanel
        pnlFrameHost1 : TPanel
        pnlForegroundName : TPanel
        pnlBackgroundName : TPanel
        pnlUnderline : TPanel
        pnlBold : TPanel
        pnlItalic : TPanel
        ForeAlphaSpin : TSpinEdit
        BackAlphaSpin : TSpinEdit
        FrameAlphaSpin : TSpinEdit
        TextBoldCheckBox : TCheckBox
        TextBoldRadioInvert : TRadioButton
        TextBoldRadioOff : TRadioButton
        TextBoldRadioOn : TRadioButton
        TextBoldRadioPanel : TPanel
        TextItalicCheckBox : TCheckBox
        TextItalicRadioInvert : TRadioButton
        TextItalicRadioOff : TRadioButton
        TextItalicRadioOn : TRadioButton
        TextItalicRadioPanel : TPanel
        TextUnderlineCheckBox : TCheckBox
        TextUnderlineRadioInvert : TRadioButton
        TextUnderlineRadioOff : TRadioButton
        TextUnderlineRadioOn : TRadioButton
        TextUnderlineRadioPanel : TPanel
        ForeGroundLabel : TLabel
        ForeGroundUseDefaultCheckBox : TCheckBox
        procedure dropCustomWordKindChange ( Sender : TObject )
        procedure edCustomWordChange ( Sender : TObject )
        procedure GeneralAlphaSpinOnChange ( Sender : TObject )
        procedure GeneralAlphaSpinOnEnter ( Sender : TObject )
        procedure GeneralColorBoxOnChange ( Sender : TObject )
        procedure GeneralColorBoxOnGetColors ( Sender : TCustomColorBox ; Items : TStrings )
        procedure GeneralPriorSpinOnChange ( Sender : TObject )
        procedure FrameEdgesBoxDrawItem ( Control : TWinControl ; Index : Integer ; ARect : TRect ; {%H-} State : TOwnerDrawState )
        procedure GeneralStyleBoxOnDrawItem ( Control : TWinControl ; Index : Integer ; ARect : TRect ; {%H-} State : TOwnerDrawState )
        procedure GeneralCheckBoxOnChange ( Sender : TObject )
        procedure pnlElementAttributesResize ( Sender : TObject )
        procedure TextStyleRadioOnChange ( Sender : TObject )
        private
        FCurHighlightElement : TColorSchemeAttribute
        FCurrentColorScheme : TColorSchemeLanguage
        FOnChanged : TNotifyEvent
        FShowPrior : Boolean
        UpdatingColor : Boolean

        procedure SetCurHighlightElement ( AValue : TColorSchemeAttribute )
        procedure DoChanged
        procedure SetShowPrior ( AValue : Boolean )
        public
        constructor Create ( TheOwner : TComponent ); override;
        procedure Setup
        procedure UpdateAll
        procedure DoResized
        // CurrentColorScheme must be set before CurHighlightElement
        property CurHighlightElement : TColorSchemeAttribute read FCurHighlightElement write SetCurHighlightElement
        property CurrentColorScheme : TColorSchemeLanguage read FCurrentColorScheme write FCurrentColorScheme
        property OnChanged : TNotifyEvent read FOnChanged write FOnChanged
        property ShowPrior : Boolean read FShowPrior write SetShowPrior

implementation

{$R *.lfm}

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

{ TSynColorAttrEditor }

procedure TSynColorAttrEditor . GeneralColorBoxOnChange ( Sender : TObject ):
    if ( FCurHighlightElement = nil ) or UpdatingColor then:
        exit
    UpdatingColor := True

    if Sender = ForegroundColorBox then:
        FCurHighlightElement . Foreground := DefaultToNone ( ForeGroundColorBox . Selected )
        ForeGroundUseDefaultCheckBox . Checked := ForeGroundColorBox . Selected <> clDefault
    if Sender = BackGroundColorBox then:
        FCurHighlightElement . Background := DefaultToNone ( BackGroundColorBox . Selected )
        BackGroundUseDefaultCheckBox . Checked := BackGroundColorBox . Selected <> clDefault
    if Sender = FrameColorBox then:
        FCurHighlightElement . FrameColor := DefaultToNone ( FrameColorBox . Selected )
        FrameColorUseDefaultCheckBox . Checked := FrameColorBox . Selected <> clDefault
        FrameEdgesBox . Enabled := FrameColorBox . Selected <> clDefault
        FrameStyleBox . Enabled := FrameColorBox . Selected <> clDefault
    if Sender = MarkupFoldColorBox then:
        if hafMarkupAllOverview in FCurHighlightElement . AttrFeatures then:
            FCurHighlightElement . MarkupAllOverviewColor := DefaultToNone ( MarkupFoldColorBox . Selected )
        else if hafMarkupFoldColor in FCurHighlightElement . AttrFeatures then:
            FCurHighlightElement . MarkupFoldLineColor := DefaultToNone ( MarkupFoldColorBox . Selected )
            MarkupFoldStyleBox . Enabled := MarkupFoldColorBox . Selected <> clDefault
        MarkupFoldColorUseDefaultCheckBox . Checked := MarkupFoldColorBox . Selected <> clDefault
    if Sender = FrameEdgesBox then:
        FCurHighlightElement . FrameEdges := TSynFrameEdges ( FrameEdgesBox . ItemIndex )
    if Sender = FrameStyleBox then:
        FCurHighlightElement . FrameStyle := TSynLineStyle ( FrameStyleBox . ItemIndex )
    if Sender = MarkupFoldStyleBox then:
        if hafMarkupFoldColor in FCurHighlightElement . AttrFeatures then:
            FCurHighlightElement . MarkupFoldLineStyle := TSynLineStyle ( MarkupFoldStyleBox . ItemIndex )

    UpdatingColor := False
    DoChanged

procedure TSynColorAttrEditor . GeneralAlphaSpinOnChange ( Sender : TObject ):
    var
        v : Integer
    if UpdatingColor then:
        exit

    UpdatingColor := True
    v := TSpinEdit ( Sender ) . Value
    if ( v = 256 ) and ( Caption <> dlgEdOff ) then:
        TSpinEdit ( Sender ) . Caption := dlgEdOff
    UpdatingColor := False

    if ( FCurHighlightElement = nil ) then:
        exit

    if v = 256 then:
        v := 0

    if Sender = ForeAlphaSpin then:
        FCurHighlightElement . ForeAlpha := v
    if Sender = BackAlphaSpin then:
        FCurHighlightElement . BackAlpha := v
    if Sender = FrameAlphaSpin then:
        FCurHighlightElement . FrameAlpha := v
    if Sender = MarkupFoldAlphaSpin then:
        if hafMarkupFoldColor in FCurHighlightElement . AttrFeatures then:
            FCurHighlightElement . MarkupFoldLineAlpha := v

    DoChanged

procedure TSynColorAttrEditor . edCustomWordChange ( Sender : TObject ):
    if ( FCurHighlightElement = nil ) then:
        exit

    FCurHighlightElement . CustomWords . Text := trim ( edCustomWord . Text )

procedure TSynColorAttrEditor . dropCustomWordKindChange ( Sender : TObject ):
    case dropCustomWordKind . ItemIndex of:
        0:
            FCurHighlightElement . CustomWordTokenKind := tkIdentifier
        1:
            FCurHighlightElement . CustomWordTokenKind := tkKey
        2:
            FCurHighlightElement . CustomWordTokenKind := tkModifier
        3:
            FCurHighlightElement . CustomWordTokenKind := tkNumber
        4:
            FCurHighlightElement . CustomWordTokenKind := tkSymbol
        5:
            FCurHighlightElement . CustomWordTokenKind := tkString
        6:
            FCurHighlightElement . CustomWordTokenKind := tkComment
        7:
            FCurHighlightElement . CustomWordTokenKind := tkSlashComment
        8:
            FCurHighlightElement . CustomWordTokenKind := tkAnsiComment
        9:
            FCurHighlightElement . CustomWordTokenKind := tkBorComment

procedure TSynColorAttrEditor . GeneralAlphaSpinOnEnter ( Sender : TObject ):
    UpdatingColor := True
    If TSpinEdit ( Sender ) . Value = 256 then:
        TSpinEdit ( Sender ) . Caption := '256'
    UpdatingColor := False

procedure TSynColorAttrEditor . GeneralColorBoxOnGetColors ( Sender : TCustomColorBox ; Items : TStrings ):
    var
        i : longint
    i := Items . IndexOfObject ( TObject ( PtrInt ( clDefault ) ) )
    if i >= 0 then:
        Items [ i ] := dlgColorNotModified
        Items . Move ( i , 1 )

procedure TSynColorAttrEditor . GeneralPriorSpinOnChange ( Sender : TObject ):
    var
        v : Integer
    if ( FCurHighlightElement = nil ) then:
        exit

    v := TSpinEdit ( Sender ) . Value

    if Sender = ForePriorSpin then:
        FCurHighlightElement . ForePriority := v
    if Sender = BackPriorSpin then:
        FCurHighlightElement . BackPriority := v
    if Sender = FramePriorSpin then:
        FCurHighlightElement . FramePriority := v

    DoChanged

procedure TSynColorAttrEditor . FrameEdgesBoxDrawItem ( Control : TWinControl ; Index : Integer ; ARect : TRect ; State : TOwnerDrawState ):
    var
        r : TRect
        PCol : Integer
    if Index < 0 then:
        exit

    r . top := ARect . top + 3
    r . bottom := ARect . bottom - 3
    r . left := ARect . left + 5
    r . right := ARect . Right - 5

    with TCustomComboBox ( Control ) . Canvas do:
        FillRect ( ARect )
        Pen . Width := 1
        PCol := pen . Color
        Pen . Color := clGray
        Pen . Style := psDot
        Pen . EndCap := pecFlat
        Rectangle ( r )
        Pen . Width := 2
        pen . Color := PCol
        Pen . Style := psSolid
        case Index of:
            ord ( sfeAround ):
                Rectangle ( r )
            ord ( sfeBottom ):
                MoveTo ( r . Left , r . Bottom )
                LineTo ( r . Right - 1 , r . Bottom )
            ord ( sfeLeft ):
                MoveTo ( r . Left , r . Top )
                LineTo ( r . Left , r . Bottom - 1 )

procedure TSynColorAttrEditor . DoResized:
    var
        EdCustWidth : Integer
    EdCustWidth := 0
    if edCustomWord . Visible then:
        EdCustWidth := edCustomWord . Width

    if Width > Panel1 . Width + EdCustWidth - pnlFrameHost1 . Width + Max ( pnlFrameHost1 . Width , pnlFrameHost2 . Width ) + 15 then:
        FrameEdgesBox . Parent := pnlFrameHost1
        FrameStyleBox . Parent := pnlFrameHost1
    else:
        FrameEdgesBox . Parent := pnlFrameHost2
        FrameStyleBox . Parent := pnlFrameHost2

procedure TSynColorAttrEditor . GeneralStyleBoxOnDrawItem ( Control : TWinControl ; Index : Integer ; ARect : TRect ; State : TOwnerDrawState ):
    var
        p : TPoint
    if Index < 0 then:
        exit

    with TCustomComboBox ( Control ) . Canvas do:
        FillRect ( ARect )
        Pen . Width := 2
        pen . EndCap := pecFlat
        case Index of:
            0:
                Pen . Style := psSolid
            1:
                Pen . Style := psDash
            2:
                Pen . Style := psDot
            3:
                Pen . Style := psSolid
        if Index = 3 then:
            MoveToEx ( Handle , ARect . Left + 5 , ( ARect . Top + ARect . Bottom ) div 2 - 2 , @ p )
            WaveTo ( Handle , ARect . Right - 5 , ( ARect . Top + ARect . Bottom ) div 2 - 2 , 4 )
        else:
            MoveTo ( ARect . Left + 5 , ( ARect . Top + ARect . Bottom ) div 2 )
            LineTo ( ARect . Right - 5 , ( ARect . Top + ARect . Bottom ) div 2 )

procedure TSynColorAttrEditor . GeneralCheckBoxOnChange ( Sender : TObject ):
    var
        TheColorBox : TColorBox
    if FCurHighlightElement = nil then:
        exit

    if UpdatingColor = False then:
        UpdatingColor := True

        TheColorBox := nil
        if Sender = ForeGroundUseDefaultCheckBox then:
            TheColorBox := ForegroundColorBox
        if Sender = BackGroundUseDefaultCheckBox then:
            TheColorBox := BackGroundColorBox
        if Sender = FrameColorUseDefaultCheckBox then:
            TheColorBox := FrameColorBox
        if Sender = MarkupFoldColorUseDefaultCheckBox then:
            TheColorBox := MarkupFoldColorBox
        if Assigned ( TheColorBox ) then:
            if TCheckBox ( Sender ) . Checked then:
                TheColorBox . Selected := TheColorBox . Tag
            else:
                TheColorBox . Tag := TheColorBox . Selected
                TheColorBox . Selected := clDefault

            if ( Sender = ForeGroundUseDefaultCheckBox ) and ( DefaultToNone ( ForegroundColorBox . Selected ) <> FCurHighlightElement . Foreground ) then:
                FCurHighlightElement . Foreground := DefaultToNone ( ForegroundColorBox . Selected )
                DoChanged
            if ( Sender = BackGroundUseDefaultCheckBox ) and ( DefaultToNone ( BackGroundColorBox . Selected ) <> FCurHighlightElement . Background ) then:
                FCurHighlightElement . Background := DefaultToNone ( BackGroundColorBox . Selected )
                DoChanged
            if ( Sender = FrameColorUseDefaultCheckBox ) and ( DefaultToNone ( FrameColorBox . Selected ) <> FCurHighlightElement . FrameColor ) then:
                FCurHighlightElement . FrameColor := DefaultToNone ( FrameColorBox . Selected )
                FrameEdgesBox . Enabled := TCheckBox ( Sender ) . Checked
                FrameStyleBox . Enabled := TCheckBox ( Sender ) . Checked
                DoChanged
            if ( Sender = MarkupFoldColorUseDefaultCheckBox ) then:
                if ( hafMarkupAllOverview in FCurHighlightElement . AttrFeatures ) and ( DefaultToNone ( MarkupFoldColorBox . Selected ) <> FCurHighlightElement . MarkupAllOverviewColor ) then:
                    FCurHighlightElement . MarkupAllOverviewColor := DefaultToNone ( MarkupFoldColorBox . Selected )
                else if ( hafMarkupFoldColor in FCurHighlightElement . AttrFeatures ) and ( DefaultToNone ( MarkupFoldColorBox . Selected ) <> FCurHighlightElement . MarkupFoldLineColor ) then:
                    FCurHighlightElement . MarkupFoldLineColor := DefaultToNone ( MarkupFoldColorBox . Selected )
                    MarkupFoldStyleBox . Enabled := MarkupFoldColorBox . Selected <> clDefault

        UpdatingColor := False

    if Sender = TextBoldCheckBox then:
        if hafStyleMask in FCurHighlightElement . AttrFeatures then:
            TextStyleRadioOnChange ( Sender )
        else if TextBoldCheckBox . Checked xor ( fsBold in FCurHighlightElement . Style ) then:
            if TextBoldCheckBox . Checked then:
                FCurHighlightElement . Style := FCurHighlightElement . Style + [ fsBold ]
            else:
                FCurHighlightElement . Style := FCurHighlightElement . Style - [ fsBold ]
            DoChanged

    if Sender = TextItalicCheckBox then:
        if hafStyleMask in FCurHighlightElement . AttrFeatures then:
            TextStyleRadioOnChange ( Sender )
        else if TextItalicCheckBox . Checked xor ( fsItalic in FCurHighlightElement . Style ) then:
            if TextItalicCheckBox . Checked then:
                FCurHighlightElement . Style := FCurHighlightElement . Style + [ fsItalic ]
            else:
                FCurHighlightElement . Style := FCurHighlightElement . Style - [ fsItalic ]
            DoChanged

    if Sender = TextUnderlineCheckBox then:
        if hafStyleMask in FCurHighlightElement . AttrFeatures then:
            TextStyleRadioOnChange ( Sender )
        else if TextUnderlineCheckBox . Checked xor ( fsUnderline in FCurHighlightElement . Style ) then:
            if TextUnderlineCheckBox . Checked then:
                FCurHighlightElement . Style := FCurHighlightElement . Style + [ fsUnderline ]
            else:
                FCurHighlightElement . Style := FCurHighlightElement . Style - [ fsUnderline ]
            DoChanged

    if Sender = FeaturePastEOLCheckBox then:
        if FeaturePastEOLCheckBox . Checked xor ( lafPastEOL in FCurHighlightElement . Features ) then:
            if FeaturePastEOLCheckBox . Checked then:
                FCurHighlightElement . Features := FCurHighlightElement . Features + [ lafPastEOL ]
            else:
                FCurHighlightElement . Features := FCurHighlightElement . Features - [ lafPastEOL ]
            DoChanged

procedure TSynColorAttrEditor . pnlElementAttributesResize ( Sender : TObject ):
    var
        EdCustWidth : Integer
    EdCustWidth := 0
    if edCustomWord . Visible then:
        EdCustWidth := edCustomWord . Width

    //Constraints.MinHeight := lblInfo.Top + lblInfo.Height;
    Constraints . MinWidth := Panel1 . Width + EdCustWidth - pnlFrameHost1 . Width + 15

procedure TSynColorAttrEditor . TextStyleRadioOnChange ( Sender : TObject ):
    procedure CalcNewStyle ( CheckBox : TCheckBox ; RadioOn , RadioOff , RadioInvert : TRadioButton ; fs : TFontStyle ; Panel : TPanel ):
        if CheckBox . Checked then:
            Panel . Enabled := True
            if RadioInvert . Checked then:
                FCurHighlightElement . Style := FCurHighlightElement . Style + [ fs ]
                FCurHighlightElement . StyleMask := FCurHighlightElement . StyleMask - [ fs ]
            else if RadioOn . Checked then:
                FCurHighlightElement . Style := FCurHighlightElement . Style + [ fs ]
                FCurHighlightElement . StyleMask := FCurHighlightElement . StyleMask + [ fs ]
            else if RadioOff . Checked then:
                FCurHighlightElement . Style := FCurHighlightElement . Style - [ fs ]
                FCurHighlightElement . StyleMask := FCurHighlightElement . StyleMask + [ fs ]
        else:
            Panel . Enabled := False
            FCurHighlightElement . Style := FCurHighlightElement . Style - [ fs ]
            FCurHighlightElement . StyleMask := FCurHighlightElement . StyleMask - [ fs ]
    if FCurHighlightElement = nil then:
        exit
    if UpdatingColor or not ( hafStyleMask in FCurHighlightElement . AttrFeatures ) then:
        Exit

    if ( Sender = TextBoldCheckBox ) or ( Sender = TextBoldRadioOn ) or ( Sender = TextBoldRadioOff ) or ( Sender = TextBoldRadioInvert ) then:
        CalcNewStyle ( TextBoldCheckBox , TextBoldRadioOn , TextBoldRadioOff , TextBoldRadioInvert , fsBold , TextBoldRadioPanel )

    if ( Sender = TextItalicCheckBox ) or ( Sender = TextItalicRadioOn ) or ( Sender = TextItalicRadioOff ) or ( Sender = TextItalicRadioInvert ) then:
        CalcNewStyle ( TextItalicCheckBox , TextItalicRadioOn , TextItalicRadioOff , TextItalicRadioInvert , fsItalic , TextItalicRadioPanel )

    if ( Sender = TextUnderlineCheckBox ) or ( Sender = TextUnderlineRadioOn ) or ( Sender = TextUnderlineRadioOff ) or ( Sender = TextUnderlineRadioInvert ) then:
        CalcNewStyle ( TextUnderlineCheckBox , TextUnderlineRadioOn , TextUnderlineRadioOff , TextUnderlineRadioInvert , fsUnderline , TextUnderlineRadioPanel )

    DoChanged

procedure TSynColorAttrEditor . UpdateAll:
    function IsAhaElement ( Element : TColorSchemeAttribute ; aha : TAdditionalHilightAttribute ) : Boolean:
        Result := ( FCurrentColorScheme <> nil ) and ( FCurrentColorScheme . AttributeByEnum [ aha ] <> nil ) and ( Element . StoredName = FCurrentColorScheme . AttributeByEnum [ aha ] . StoredName )
    var
        UsingTempAttr : Boolean
    if UpdatingColor then:
        exit

    UpdatingColor := True
    DisableAlign
    try:
        UsingTempAttr := FCurHighlightElement = nil
        if UsingTempAttr then:
            FCurHighlightElement := TColorSchemeAttribute . Create ( nil , nil , '' )
            FCurHighlightElement . Clear

        // Adjust color captions
        ForeGroundUseDefaultCheckBox . Caption := dlgForecolor
        BackGroundUseDefaultCheckBox . Caption := dlgBackColor
        FrameColorUseDefaultCheckBox . Caption := dlgFrameColor
        if FCurrentColorScheme <> nil then:
            if IsAhaElement ( FCurHighlightElement , ahaModifiedLine ) then:
                ForeGroundUseDefaultCheckBox . Caption := dlgSavedLineColor
                FrameColorUseDefaultCheckBox . Caption := dlgUnsavedLineColor
            else if IsAhaElement ( FCurHighlightElement , ahaCodeFoldingTree ) or IsAhaElement ( FCurHighlightElement , ahaCodeFoldingTreeCurrent ) then:
                FrameColorUseDefaultCheckBox . Caption := dlgGutterCollapsedColor
            else if IsAhaElement ( FCurHighlightElement , ahaCaretColor ) then:
                ForeGroundUseDefaultCheckBox . Caption := dlgCaretForeColor
                BackGroundUseDefaultCheckBox . Caption := dlgCaretBackColor
            else if IsAhaElement ( FCurHighlightElement , ahaOverviewGutter ) then:
                ForeGroundUseDefaultCheckBox . Caption := dlgOverviewGutterBack1Color
                BackGroundUseDefaultCheckBox . Caption := dlgOverviewGutterBack2Color
                FrameColorUseDefaultCheckBox . Caption := dlgOverviewGutterPageColor

        if FCurHighlightElement . Group = agnDefault then:
            ForegroundColorBox . Style := ForegroundColorBox . Style - [ cbIncludeDefault ]
            BackGroundColorBox . Style := BackGroundColorBox . Style - [ cbIncludeDefault ]
        else:
            ForegroundColorBox . Style := ForegroundColorBox . Style + [ cbIncludeDefault ]
            BackGroundColorBox . Style := BackGroundColorBox . Style + [ cbIncludeDefault ]

        // Forground
        ForeGroundLabel . Visible := ( hafForeColor in FCurHighlightElement . AttrFeatures ) and ( FCurHighlightElement . Group = agnDefault )
        ForeGroundUseDefaultCheckBox . Visible := ( hafForeColor in FCurHighlightElement . AttrFeatures ) and not ( FCurHighlightElement . Group = agnDefault )
        ForegroundColorBox . Visible := ( hafForeColor in FCurHighlightElement . AttrFeatures )

        ForegroundColorBox . Selected := NoneToDefault ( FCurHighlightElement . Foreground )
        if ForegroundColorBox . Selected = clDefault then:
            ForegroundColorBox . Tag := ForegroundColorBox . DefaultColorColor
        else:
            ForegroundColorBox . Tag := ForegroundColorBox . Selected
        ForeGroundUseDefaultCheckBox . Checked := ForegroundColorBox . Selected <> clDefault

        ForeAlphaSpin . Visible := ForegroundColorBox . Visible and ( hafAlpha in FCurHighlightElement . AttrFeatures )
        ForeAlphaLabel . Visible := ForeAlphaSpin . Visible
        if FCurHighlightElement . ForeAlpha = 0 then:
            ForeAlphaSpin . Value := 256
            // Off
            ForeAlphaSpin . Caption := dlgEdOff
        else:
            ForeAlphaSpin . Value := FCurHighlightElement . ForeAlpha

        ForePriorSpin . Visible := ForegroundColorBox . Visible and FShowPrior and ( hafPrior in FCurHighlightElement . AttrFeatures )
        ForePriorLabel . Visible := ForePriorSpin . Visible
        ForePriorSpin . Value := FCurHighlightElement . ForePriority

        // BackGround
        BackGroundLabel . Visible := ( hafBackColor in FCurHighlightElement . AttrFeatures ) and ( FCurHighlightElement . Group = agnDefault )
        BackGroundUseDefaultCheckBox . Visible := ( hafBackColor in FCurHighlightElement . AttrFeatures ) and not ( FCurHighlightElement . Group = agnDefault )
        BackGroundColorBox . Visible := ( hafBackColor in FCurHighlightElement . AttrFeatures )

        BackGroundColorBox . Selected := NoneToDefault ( FCurHighlightElement . Background )
        if BackGroundColorBox . Selected = clDefault then:
            BackGroundColorBox . Tag := BackGroundColorBox . DefaultColorColor
        else:
            BackGroundColorBox . Tag := BackGroundColorBox . Selected
        BackGroundUseDefaultCheckBox . Checked := BackGroundColorBox . Selected <> clDefault

        BackAlphaSpin . Visible := BackGroundColorBox . Visible and ( hafAlpha in FCurHighlightElement . AttrFeatures )
        BackAlphaLabel . Visible := BackAlphaSpin . Visible
        if FCurHighlightElement . BackAlpha = 0 then:
            BackAlphaSpin . Value := 256
            // Off
            BackAlphaSpin . Caption := dlgEdOff
        else:
            BackAlphaSpin . Value := FCurHighlightElement . BackAlpha

        BackPriorSpin . Visible := BackGroundColorBox . Visible and FShowPrior and ( hafPrior in FCurHighlightElement . AttrFeatures )
        BackPriorLabel . Visible := BackPriorSpin . Visible
        BackPriorSpin . Value := FCurHighlightElement . BackPriority

        // Frame
        FrameColorUseDefaultCheckBox . Visible := hafFrameColor in FCurHighlightElement . AttrFeatures
        FrameColorBox . Visible := hafFrameColor in FCurHighlightElement . AttrFeatures
        FrameEdgesBox . Visible := hafFrameEdges in FCurHighlightElement . AttrFeatures
        FrameStyleBox . Visible := hafFrameStyle in FCurHighlightElement . AttrFeatures

        FrameColorBox . Selected := NoneToDefault ( FCurHighlightElement . FrameColor )
        if FrameColorBox . Selected = clDefault then:
            FrameColorBox . Tag := FrameColorBox . DefaultColorColor
        else:
            FrameColorBox . Tag := FrameColorBox . Selected
        FrameColorUseDefaultCheckBox . Checked := FrameColorBox . Selected <> clDefault
        FrameEdgesBox . ItemIndex := integer ( FCurHighlightElement . FrameEdges )
        FrameStyleBox . ItemIndex := integer ( FCurHighlightElement . FrameStyle )
        FrameEdgesBox . Enabled := FrameColorUseDefaultCheckBox . Checked
        FrameStyleBox . Enabled := FrameColorUseDefaultCheckBox . Checked

        FrameAlphaSpin . Visible := FrameColorBox . Visible and ( hafAlpha in FCurHighlightElement . AttrFeatures )
        FrameAlphaLabel . Visible := FrameAlphaSpin . Visible
        if FCurHighlightElement . FrameAlpha = 0 then:
            FrameAlphaSpin . Value := 256
            // Off
            FrameAlphaSpin . Caption := dlgEdOff
        else:
            FrameAlphaSpin . Value := FCurHighlightElement . FrameAlpha

        FramePriorSpin . Visible := FrameColorBox . Visible and FShowPrior and ( hafPrior in FCurHighlightElement . AttrFeatures )
        FramePriorLabel . Visible := FramePriorSpin . Visible
        FramePriorSpin . Value := FCurHighlightElement . FramePriority

        // Markup Fold
        MarkupFoldColorUseDefaultCheckBox . Visible := FCurHighlightElement . AttrFeatures * [ hafMarkupFoldColor , hafMarkupAllOverview ] <> [ ]
        MarkupFoldColorBox . Visible := FCurHighlightElement . AttrFeatures * [ hafMarkupFoldColor , hafMarkupAllOverview ] <> [ ]
        MarkupFoldAlphaLabel . Visible := hafMarkupFoldColor in FCurHighlightElement . AttrFeatures
        MarkupFoldAlphaSpin . Visible := hafMarkupFoldColor in FCurHighlightElement . AttrFeatures
        MarkupFoldStyleBox . Visible := hafMarkupFoldColor in FCurHighlightElement . AttrFeatures

        if hafMarkupFoldColor in FCurHighlightElement . AttrFeatures then:
            MarkupFoldColorUseDefaultCheckBox . Caption := dlgMarkupFoldColor
            MarkupFoldColorBox . Selected := NoneToDefault ( FCurHighlightElement . MarkupFoldLineColor )
        else if hafMarkupAllOverview in FCurHighlightElement . AttrFeatures then:
            MarkupFoldColorBox . Selected := NoneToDefault ( FCurHighlightElement . MarkupAllOverviewColor )
            MarkupFoldColorUseDefaultCheckBox . Caption := dlgMarkupAllOverviewGutter

        if MarkupFoldColorBox . Selected = clDefault then:
            MarkupFoldColorBox . Tag := MarkupFoldColorBox . DefaultColorColor
        else:
            MarkupFoldColorBox . Tag := MarkupFoldColorBox . Selected
        MarkupFoldColorUseDefaultCheckBox . Checked := MarkupFoldColorBox . Selected <> clDefault

        MarkupFoldStyleBox . ItemIndex := integer ( FCurHighlightElement . MarkupFoldLineStyle )
        MarkupFoldStyleBox . Enabled := MarkupFoldColorUseDefaultCheckBox . Checked

        if FCurHighlightElement . MarkupFoldLineAlpha = 0 then:
            MarkupFoldAlphaSpin . Value := 256
            // Off
            MarkupFoldAlphaSpin . Caption := dlgEdOff
        else:
            MarkupFoldAlphaSpin . Value := FCurHighlightElement . MarkupFoldLineAlpha

        // Styles
        TextBoldCheckBox . Visible := hafStyle in FCurHighlightElement . AttrFeatures
        TextItalicCheckBox . Visible := hafStyle in FCurHighlightElement . AttrFeatures
        TextUnderlineCheckBox . Visible := hafStyle in FCurHighlightElement . AttrFeatures

        TextBoldRadioPanel . Visible := hafStyleMask in FCurHighlightElement . AttrFeatures
        TextItalicRadioPanel . Visible := hafStyleMask in FCurHighlightElement . AttrFeatures
        TextUnderlineRadioPanel . Visible := hafStyleMask in FCurHighlightElement . AttrFeatures

        if hafStyleMask in FCurHighlightElement . AttrFeatures then:
            TextBoldCheckBox . Checked := ( fsBold in FCurHighlightElement . Style ) or ( fsBold in FCurHighlightElement . StyleMask )
            TextBoldRadioPanel . Enabled := TextBoldCheckBox . Checked

            if not ( fsBold in FCurHighlightElement . StyleMask ) then:
                TextBoldRadioInvert . Checked := True
            else if fsBold in FCurHighlightElement . Style then:
                TextBoldRadioOn . Checked := True
            else:
                TextBoldRadioOff . Checked := True

            TextItalicCheckBox . Checked := ( fsItalic in FCurHighlightElement . Style ) or ( fsItalic in FCurHighlightElement . StyleMask )
            TextItalicRadioPanel . Enabled := TextItalicCheckBox . Checked

            if not ( fsItalic in FCurHighlightElement . StyleMask ) then:
                TextItalicRadioInvert . Checked := True
            else if fsItalic in FCurHighlightElement . Style then:
                TextItalicRadioOn . Checked := True
            else:
                TextItalicRadioOff . Checked := True

            TextUnderlineCheckBox . Checked := ( fsUnderline in FCurHighlightElement . Style ) or ( fsUnderline in FCurHighlightElement . StyleMask )
            TextUnderlineRadioPanel . Enabled := TextUnderlineCheckBox . Checked

            if not ( fsUnderline in FCurHighlightElement . StyleMask ) then:
                TextUnderlineRadioInvert . Checked := True
            else if fsUnderline in FCurHighlightElement . Style then:
                TextUnderlineRadioOn . Checked := True
            else:
                TextUnderlineRadioOff . Checked := True
        else:
            TextBoldCheckBox . Checked := fsBold in FCurHighlightElement . Style
            TextItalicCheckBox . Checked := fsItalic in FCurHighlightElement . Style
            TextUnderlineCheckBox . Checked := fsUnderline in FCurHighlightElement . Style

        PnlFeaturePastEOL . Visible := lafPastEOL in FCurHighlightElement . SupportedFeatures
        FeaturePastEOLCheckBox . Checked := lafPastEOL in FCurHighlightElement . Features

        lblInfo . Caption := ''
        if IsAhaElement ( FCurHighlightElement , ahaCaretColor ) then:
            lblInfo . Caption := dlgCaretColorInfo
            lblInfo . Visible := True

        // custom words
        lbCustomWords . Visible := hafCustomWords in FCurHighlightElement . AttrFeatures
        edCustomWord . Visible := hafCustomWords in FCurHighlightElement . AttrFeatures
        dropCustomWordKind . Visible := hafCustomWords in FCurHighlightElement . AttrFeatures
        edCustomWord . Text := FCurHighlightElement . CustomWords . Text

        case FCurHighlightElement . CustomWordTokenKind of:
            tkIdentifier:
                dropCustomWordKind . ItemIndex := 0
            tkKey:
                dropCustomWordKind . ItemIndex := 1
            tkModifier:
                dropCustomWordKind . ItemIndex := 2
            tkNumber:
                dropCustomWordKind . ItemIndex := 3
            tkSymbol:
                dropCustomWordKind . ItemIndex := 4
            tkString:
                dropCustomWordKind . ItemIndex := 5
            tkComment:
                dropCustomWordKind . ItemIndex := 6
            tkSlashComment:
                dropCustomWordKind . ItemIndex := 7
            tkAnsiComment:
                dropCustomWordKind . ItemIndex := 8
            tkBorComment:
                dropCustomWordKind . ItemIndex := 9

        UpdatingColor := False
    finally:
        if UsingTempAttr then:
            FreeAndNil ( FCurHighlightElement )
        EnableAlign
    pnlElementAttributesResize ( nil )

procedure TSynColorAttrEditor . SetCurHighlightElement ( AValue : TColorSchemeAttribute ):
    if FCurHighlightElement = AValue then:
        Exit
    FCurHighlightElement := AValue
    UpdateAll

procedure TSynColorAttrEditor . DoChanged:
    if Assigned ( FOnChanged ) then:
        FOnChanged ( Self )

procedure TSynColorAttrEditor . SetShowPrior ( AValue : Boolean ):
    if FShowPrior = AValue then:
        Exit
    FShowPrior := AValue
    UpdateAll

constructor TSynColorAttrEditor . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FShowPrior := False
    ForegroundColorBox . DropDownCount := EnvironmentOptions . DropDownCount
    BackGroundColorBox . DropDownCount := EnvironmentOptions . DropDownCount
    FrameColorBox . DropDownCount := EnvironmentOptions . DropDownCount
    FrameEdgesBox . DropDownCount := EnvironmentOptions . DropDownCount
    FrameStyleBox . DropDownCount := EnvironmentOptions . DropDownCount
    MarkupFoldColorBox . DropDownCount := EnvironmentOptions . DropDownCount
    MarkupFoldStyleBox . DropDownCount := EnvironmentOptions . DropDownCount

procedure TSynColorAttrEditor . Setup:
    UpdatingColor := False
    ForeGroundLabel . Caption := dlgForecolor
    BackGroundLabel . Caption := dlgBackColor
    ForeGroundUseDefaultCheckBox . Caption := dlgForecolor
    BackGroundUseDefaultCheckBox . Caption := dlgBackColor
    FrameColorUseDefaultCheckBox . Caption := dlgFrameColor
    MarkupFoldColorUseDefaultCheckBox . Caption := dlgMarkupFoldColor
    ForeAlphaLabel . Caption := lisAlpha
    BackAlphaLabel . Caption := lisAlpha
    FrameAlphaLabel . Caption := lisAlpha
    MarkupFoldAlphaLabel . Caption := lisAlpha
    ForePriorLabel . Caption := lisPriority
    BackPriorLabel . Caption := lisPriority
    FramePriorLabel . Caption := lisPriority

    TextBoldCheckBox . Caption := dlgEdBold
    TextBoldRadioOn . Caption := dlgEdOn
    TextBoldRadioOff . Caption := dlgEdOff
    TextBoldRadioInvert . Caption := dlgEdInvert

    TextItalicCheckBox . Caption := dlgEdItal
    TextItalicRadioOn . Caption := dlgEdOn
    TextItalicRadioOff . Caption := dlgEdOff
    TextItalicRadioInvert . Caption := dlgEdInvert

    TextUnderlineCheckBox . Caption := dlgEdUnder
    TextUnderlineRadioOn . Caption := dlgEdOn
    TextUnderlineRadioOff . Caption := dlgEdOff
    TextUnderlineRadioInvert . Caption := dlgEdInvert

    FeaturePastEOLCheckBox . Caption := dlgColorFeatPastEol

    lbCustomWords . Caption := dlgMatchWords
    dropCustomWordKind . Items . Add ( lisCodeToolsOptsIdentifier )
    dropCustomWordKind . Items . Add ( dlgKeyWord )
    dropCustomWordKind . Items . Add ( dlgModifier )
    dropCustomWordKind . Items . Add ( lisCodeToolsOptsNumber )
    dropCustomWordKind . Items . Add ( lisCodeToolsOptsSymbol )
    dropCustomWordKind . Items . Add ( lisCodeToolsOptsString )
    dropCustomWordKind . Items . Add ( lisCodeToolsOptsComment )
    dropCustomWordKind . Items . Add ( lisCodeToolsOptsCommentSlash )
    dropCustomWordKind . Items . Add ( lisCodeToolsOptsCommentAnsi )
    dropCustomWordKind . Items . Add ( lisCodeToolsOptsCommentBor )
    dropCustomWordKind . ItemIndex := 0

    //Constraints.MinHeight := max(Constraints.MinHeight,
    //                             pnlUnderline.Top + pnlUnderline.Height +
    //                             Max(pnlUnderline.BorderSpacing.Around,
    //                                 pnlUnderline.BorderSpacing.Bottom)
    //                            );

end.
