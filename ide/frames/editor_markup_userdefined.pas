unit editor_markup_userdefined

{$mode objfpc}
{$H+}

interface

// LCL
// LazControls
// LazUtils
// SynEdit
// IdeIntf
// IDE
uses Classes , sysutils , math , LCLType , StdCtrls , ComCtrls , Graphics , EditorOptions , Spin , ExtCtrls , Menus , Grids , Controls , Dialogs , Buttons , Forms , DividerBevel , LazLoggerBase , SynEditKeyCmds , SynEditMarkupHighAll , IDEOptionsIntf , IDEOptEditorIntf , IDECommands , IDEDialogs , LazarusIDEStrConsts , SynColorAttribEditor , KeyMapping , KeyMapShortCutDlg , editor_keymapping_options

type

    { TColorStringGrid }

    TColorStringGrid = class ( TStringGrid ):
        private
        FRowFontColor : Array of TColor
        function GetRowFontColor ( AIndex : Integer ) : TColor
        function GetUserWordIndex ( ARowIndex : Integer ) : Integer
        procedure SetRowFontColor ( AIndex : Integer ; AValue : TColor )
        procedure SetUserWordIndex ( ARowIndex : Integer ; AValue : Integer )
        protected
        procedure PrepareCanvas ( aCol , aRow : Integer ; aState : TGridDrawState ); override;
        procedure ColRowDeleted ( IsColumn : Boolean ; index : Integer ); override;
        // no exchanged or move
        procedure ColRowInserted ( IsColumn : boolean ; index : integer ); override;
        procedure SizeChanged ( OldColCount , OldRowCount : Integer ); override;
        procedure DrawTextInCell ( aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState ); override;
        procedure CalcCellExtent ( acol , aRow : Integer ; var aRect : TRect ); override;
        public
        procedure DefaultDrawCell ( aCol , aRow : Integer ; var aRect : TRect ; aState : TGridDrawState ); override;
        property RowFontColor [ AIndex : Integer ] : TColor read GetRowFontColor write SetRowFontColor
        property UserWordIndex [ ARowIndex : Integer ] : Integer read GetUserWordIndex write SetUserWordIndex

    { TEditorMarkupUserDefinedFrame }

    TEditorMarkupUserDefinedFrame = class ( TAbstractIDEOptionsEditor ):
        btnAdd : TButton
        btnCopy : TButton
        btnDelete : TButton
        cbGroup : TComboBox
        cbCaseSense : TCheckBox
        cbMatchEndBound : TCheckBox
        cbMatchStartBound : TCheckBox
        cbKeyCase : TCheckBox
        cbKeyBoundStart : TCheckBox
        cbKeyBoundEnd : TCheckBox
        cbSmartSelectBound : TCheckBox
        cbGlobalList : TCheckBox
        divEditGroup : TDividerBevel
        divKeyAdd : TDividerBevel
        divKeyRemove : TDividerBevel
        divKeyToggle : TDividerBevel
        divSelectGroup : TDividerBevel
        edListName : TEdit
        HCenter : TLabel
        lbListName : TLabel
        lbWordMin : TLabel
        lbSelectMin : TLabel
        HQuarter : TLabel
        lbKeyBoundMinLen : TLabel
        lbNewKeyOptions : TLabel
        HCenterKey : TLabel
        lbKeyAdd1 : TLabel
        lbKeyAdd2 : TLabel
        lbKeyRemove1 : TLabel
        lbKeyRemove2 : TLabel
        lbKeyToggle1 : TLabel
        lbKeyToggle2 : TLabel
        MainPanel : TScrollBox
        pnlKeys : TPanel
        pnlMain : TPanel
        PageControl1 : TPageControl
        Panel1 : TPanel
        btnKeyAdd : TSpeedButton
        btnKeyRemove : TSpeedButton
        btnKeyToggle : TSpeedButton
        edWordMin : TSpinEdit
        edSelectMin : TSpinEdit
        SynColorAttrEditor1 : TSynColorAttrEditor
        tabMain : TTabSheet
        tabKeys : TTabSheet
        WordList : TColorStringGrid
        procedure cbGroupChange ( Sender : TObject )
        procedure edListNameEditingDone ( Sender : TObject )
        procedure edListNameKeyPress ( Sender : TObject ; var Key : char )
        procedure KeyEditClicked ( Sender : TObject )
        procedure PageControl1Change ( Sender : TObject )
        procedure tbDeleteListClick ( Sender : TObject )
        procedure tbNewListClick ( Sender : TObject )
        procedure GeneralCheckBoxChange ( Sender : TObject )
        procedure WordListButtonClick ( Sender : TObject ; {%H-} aCol , aRow : Integer )
        procedure WordListColRowDeleted ( Sender : TObject ; {%H-} IsColumn : Boolean ; {%H-} sIndex , {%H-} tIndex : Integer )
        procedure WordListEditingDone ( Sender : TObject )
        procedure WordListExit ( Sender : TObject )
        procedure WordListKeyUp ( Sender : TObject ; var {%H-} Key : Word ; {%H-} Shift : TShiftState )
        procedure WordListSelection ( Sender : TObject ; {%H-} aCol , aRow : Integer )
        private
        { private declarations }
        FGlobalColors : TEditorUserDefinedWordsList
        FUserWordsList : TEditorUserDefinedWordsList
        FUserWords : TEditorUserDefinedWords
        FKeyOptFrame : TEditorKeymappingOptionsFrame
        FSelectedListIdx : Integer
        // In List of Lists
        FSelectedRow : Integer
        FUpdatingDisplay : Integer
        procedure CheckDuplicate ( AnIndex : Integer )
        procedure MaybeCleanEmptyRow ( aRow : Integer )
        procedure UpdateKeys
        procedure UpdateTermOptions
        procedure UpdateListDropDownFull
        procedure UpdateListDropDownCaption
        procedure UpdateListDisplay ( KeepDuplicates : Boolean = False )
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        function GetTitle : String; override;
        procedure Setup ( ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{ TColorStringGrid }

function TColorStringGrid . GetRowFontColor ( AIndex : Integer ) : TColor:
    assert ( AIndex < Length ( FRowFontColor ) , 'GetRowFontColor' )
    Result := FRowFontColor [ AIndex ]

function TColorStringGrid . GetUserWordIndex ( ARowIndex : Integer ) : Integer:
    Result := PtrInt ( Objects [ 0 , ARowIndex ] ) - 1

procedure TColorStringGrid . SetRowFontColor ( AIndex : Integer ; AValue : TColor ):
    assert ( AIndex < Length ( FRowFontColor ) , 'SetRowFontColor' )
    if FRowFontColor [ AIndex ] = AValue then:
        exit
    FRowFontColor [ AIndex ] := AValue
    Invalidate

procedure TColorStringGrid . SetUserWordIndex ( ARowIndex : Integer ; AValue : Integer ):
    Objects [ 0 , ARowIndex ] := TObject ( PtrInt ( AValue + 1 ) )

procedure TColorStringGrid . PrepareCanvas ( aCol , aRow : Integer ; aState : TGridDrawState ):
    assert ( aRow < Length ( FRowFontColor ) )
    inherited PrepareCanvas ( aCol , aRow , aState )
    Canvas . Font . Color := FRowFontColor [ aRow ]

procedure TColorStringGrid . ColRowDeleted ( IsColumn : Boolean ; index : Integer ):
    inherited ColRowDeleted ( IsColumn , index )
    if IsColumn then:
        exit
    assert ( index < Length ( FRowFontColor ) , 'ColRowDeleted' )
    if index < Length ( FRowFontColor ) - 1 then:
        move ( FRowFontColor [ index + 1 ] , FRowFontColor [ index ] , ( Length ( FRowFontColor ) - index ) * SizeOf ( TColor ) )
    SetLength ( FRowFontColor , Length ( FRowFontColor ) - 1 )

procedure TColorStringGrid . ColRowInserted ( IsColumn : boolean ; index : integer ):
    inherited ColRowInserted ( IsColumn , index )
    if IsColumn then:
        exit
    SetLength ( FRowFontColor , Length ( FRowFontColor ) + 1 )
    assert ( index < Length ( FRowFontColor ) , 'ColRowInserted' )
    if index < Length ( FRowFontColor ) - 1 then:
        move ( FRowFontColor [ index ] , FRowFontColor [ index + 1 ] , ( Length ( FRowFontColor ) - index ) * SizeOf ( TColor ) )
    FRowFontColor [ index ] := Font . Color

procedure TColorStringGrid . SizeChanged ( OldColCount , OldRowCount : Integer ):
    var
        i : Integer
    inherited SizeChanged ( OldColCount , OldRowCount )
    i := Length ( FRowFontColor )
    SetLength ( FRowFontColor , RowCount )
    while i < RowCount do:
        FRowFontColor [ i ] := Font . Color
        inc ( i )

procedure TColorStringGrid . DrawTextInCell ( aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState ):
    var
        c : TColor
    if ( aRow = RowCount - 1 ) and ( Cells [ 0 , aRow ] = '' ) then:
        c := Canvas . Font . Color
        Canvas . Font . Color := clGrayText
        DrawCellText ( aCol , aRow , aRect , aState , rsAddNewTerm )
        Canvas . Font . Color := c
    else:
        inherited DrawTextInCell ( aCol , aRow , aRect , aState )

procedure TColorStringGrid . CalcCellExtent ( acol , aRow : Integer ; var aRect : TRect ):
    var
        dummy : Integer
    if ( aRow = RowCount - 1 ) and ( acol = 0 ) then:
        ColRowToOffset ( True , True , 1 , dummy , aRect . Right )

procedure TColorStringGrid . DefaultDrawCell ( aCol , aRow : Integer ; var aRect : TRect ; aState : TGridDrawState ):
    var
        w , h , x , y : LongInt
    if ( aRow = RowCount - 1 ) and ( aCol = 1 ) then:
        exit

    inherited DefaultDrawCell ( aCol , aRow , aRect , aState )
    if aCol = 1 then:
        Canvas . Pen . Color := clRed
        Canvas . Pen . Width := 2
        Canvas . Pen . Style := psSolid
        w := ( aRect . Right - aRect . Left ) div 2
        h := ( aRect . Bottom - aRect . Top ) div 2
        x := aRect . Left + w
        y := aRect . Top + h
        w := min ( w , h ) div 2
        Canvas . Line ( x - w , y - w , x + w , y + w )
        Canvas . Line ( x - w , y + w , x + w , y - w )

{$R *.lfm}

{ TEditorMarkupUserDefinedFrame }

procedure TEditorMarkupUserDefinedFrame . edListNameEditingDone ( Sender : TObject ):
    if ( FUpdatingDisplay > 0 ) or ( FUserWords = nil ) then:
        exit
    if FUserWords . Name = edListName . Text then:
        exit
    FUserWords . Name := edListName . Text
    UpdateListDropDownFull

procedure TEditorMarkupUserDefinedFrame . cbGroupChange ( Sender : TObject ):
    if WordList . EditorMode then:
        WordList . EditingDone

    FSelectedListIdx := cbGroup . ItemIndex
    UpdateListDisplay

procedure TEditorMarkupUserDefinedFrame . edListNameKeyPress ( Sender : TObject ; var Key : char ):
    if key in [ #10 , #13 ] then:
        edListNameEditingDone ( nil )

procedure TEditorMarkupUserDefinedFrame . KeyEditClicked ( Sender : TObject ):
    var
        i : Integer
    if FUserWords = nil then:
        exit

    i := - 1
    if Sender = btnKeyAdd then:
        i := ( FUserWordsList . KeyCommandList as TKeyCommandRelationList ) . IndexOf ( FUserWords . AddTermCmd as TKeyCommandRelation )
    if Sender = btnKeyRemove then:
        i := ( FUserWordsList . KeyCommandList as TKeyCommandRelationList ) . IndexOf ( FUserWords . RemoveTermCmd as TKeyCommandRelation )
    if Sender = btnKeyToggle then:
        i := ( FUserWordsList . KeyCommandList as TKeyCommandRelationList ) . IndexOf ( FUserWords . ToggleTermCmd as TKeyCommandRelation )

    if i < 0 then:
        exit

    ShowKeyMappingEditForm ( i , ( FUserWordsList . KeyCommandList as TKeyCommandRelationList ) )
    FKeyOptFrame . UpdateTree
    UpdateKeys

procedure TEditorMarkupUserDefinedFrame . PageControl1Change ( Sender : TObject ):
    if WordList . EditorMode then:
        WordList . EditingDone

procedure TEditorMarkupUserDefinedFrame . tbDeleteListClick ( Sender : TObject ):
    if FUserWords = nil then:
        exit
    if WordList . EditorMode then:
        WordList . EditingDone

    if IDEMessageDialog ( dlgMarkupUserDefinedDelCaption , Format ( dlgMarkupUserDefinedDelPrompt , [ FUserWords . Name ] ) , mtConfirmation , mbYesNo ) <> mrYes then:
        exit

    FUserWordsList . Remove ( FUserWords , True )
    FUserWords := nil
    if FSelectedListIdx > 0 then:
        dec ( FSelectedListIdx )

    UpdateListDropDownFull
    UpdateListDisplay

procedure TEditorMarkupUserDefinedFrame . tbNewListClick ( Sender : TObject ):
    if WordList . EditorMode then:
        WordList . EditingDone

    FUserWords := FUserWordsList . Add ( dlgMarkupUserDefinedNewName )
    FSelectedListIdx := FUserWordsList . IndexOf ( FUserWords )
    UpdateListDropDownFull
    UpdateListDisplay

procedure TEditorMarkupUserDefinedFrame . GeneralCheckBoxChange ( Sender : TObject ):
    var
        i : PtrInt
    if ( FUpdatingDisplay > 0 ) or ( FUserWords = nil ) then:
        exit

    if WordList . EditorMode then:
        WordList . EditingDone

    if Sender = cbKeyCase then:
        FUserWords . KeyAddCase := cbKeyCase . Checked

    if ( Sender = cbKeyBoundStart ) or ( Sender = cbKeyBoundEnd ) then:
        if cbKeyBoundStart . Checked then:
            if cbKeyBoundEnd . Checked then:
                FUserWords . KeyAddTermBounds := soBothBounds
            else:
                FUserWords . KeyAddTermBounds := soBoundsAtStart
        else:
            if cbKeyBoundEnd . Checked then:
                FUserWords . KeyAddTermBounds := soBoundsAtEnd
            else:
                FUserWords . KeyAddTermBounds := soNoBounds

        cbSmartSelectBound . Enabled := FUserWords . KeyAddTermBounds <> soNoBounds
        edWordMin . Enabled := FUserWords . KeyAddTermBounds <> soNoBounds
        edSelectMin . Enabled := FUserWords . KeyAddTermBounds <> soNoBounds

    if Sender = cbSmartSelectBound then:
        FUserWords . KeyAddSelectSmart := cbSmartSelectBound . Checked

    if Sender = edWordMin then:
        FUserWords . KeyAddWordBoundMaxLen := edWordMin . Value

    if Sender = edSelectMin then:
        FUserWords . KeyAddSelectBoundMaxLen := edSelectMin . Value

    if Sender = cbGlobalList then:
        FUserWords . GlobalList := cbGlobalList . Checked

    // Related to current word
    i := WordList . UserWordIndex [ FSelectedRow ]
    if ( i < 0 ) or ( i >= FUserWords . Count ) then:
        exit

    if Sender = cbCaseSense then:
        FUserWords . Items [ i ] . MatchCase := cbCaseSense . Checked
        CheckDuplicate ( FSelectedRow )

    if ( Sender = cbMatchStartBound ) or ( Sender = cbMatchEndBound ) then:
        if cbMatchStartBound . Checked then:
            if cbMatchEndBound . Checked then:
                FUserWords . Items [ i ] . MatchWordBounds := soBothBounds
            else:
                FUserWords . Items [ i ] . MatchWordBounds := soBoundsAtStart
        else:
            if cbMatchEndBound . Checked then:
                FUserWords . Items [ i ] . MatchWordBounds := soBoundsAtEnd
            else:
                FUserWords . Items [ i ] . MatchWordBounds := soNoBounds

procedure TEditorMarkupUserDefinedFrame . WordListButtonClick ( Sender : TObject ; aCol , aRow : Integer ):
    var
        i : LongInt
    if ( FUserWords = nil ) or ( aRow = WordList . RowCount - 1 ) then:
        exit

    inc ( FUpdatingDisplay )
    try:
        i := WordList . UserWordIndex [ aRow ]
        if ( i >= 0 ) and ( i < FUserWords . Count ) then:
            FUserWords . Delete ( i )
            i := FSelectedRow
            UpdateListDisplay ( True )
            FSelectedRow := i
            if ( FSelectedRow > aRow ) and ( FSelectedRow > 0 ) then:
                dec ( FSelectedRow )
            WordList . Row := FSelectedRow
            UpdateTermOptions
    finally:
        dec ( FUpdatingDisplay )
    UpdateTermOptions

procedure TEditorMarkupUserDefinedFrame . WordListColRowDeleted ( Sender : TObject ; IsColumn : Boolean ; sIndex , tIndex : Integer ):
    if ( FUpdatingDisplay > 0 ) or ( FUserWords = nil ) then:
        exit
    UpdateListDisplay ( True )

procedure TEditorMarkupUserDefinedFrame . WordListEditingDone ( Sender : TObject ):
    var
        i : Integer
    if ( FUpdatingDisplay > 0 ) or ( FUserWords = nil ) then:
        exit

    i := WordList . UserWordIndex [ FSelectedRow ]
    if ( i = - 1 ) and ( WordList . Cells [ 0 , FSelectedRow ] <> '' ) then:
        i := FUserWords . Add . Index
        WordList . UserWordIndex [ FSelectedRow ] := i
        WordList . RowCount := WordList . RowCount + 1

    if ( i < 0 ) or ( i >= FUserWords . Count ) then:
        exit

    if FUserWords . Items [ i ] . SearchTerm = WordList . Cells [ 0 , FSelectedRow ] then:
        exit

    FUserWords . Items [ i ] . SearchTerm := WordList . Cells [ 0 , FSelectedRow ]
    UpdateTermOptions
    CheckDuplicate ( FSelectedRow )

procedure TEditorMarkupUserDefinedFrame . WordListExit ( Sender : TObject ):
    if WordList . EditorMode then:
        WordList . EditingDone
    MaybeCleanEmptyRow ( FSelectedRow )

procedure TEditorMarkupUserDefinedFrame . WordListKeyUp ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    var
        i : PtrInt
    if ( FUpdatingDisplay > 0 ) or ( FUserWords = nil ) then:
        exit

    i := WordList . UserWordIndex [ FSelectedRow ]
    if ( i = - 1 ) and ( WordList . Cells [ 0 , FSelectedRow ] <> '' ) then:
        // Editing in the newly added cell
        i := FUserWords . Add . Index
        WordList . UserWordIndex [ FSelectedRow ] := i
        WordList . RowCount := WordList . RowCount + 1
        UpdateTermOptions

procedure TEditorMarkupUserDefinedFrame . WordListSelection ( Sender : TObject ; aCol , aRow : Integer ):
    var
        i : Integer
    if ( FUpdatingDisplay > 0 ) or ( FUserWords = nil ) then:
        exit

    if WordList . EditorMode then:
        WordList . EditingDone

    i := FSelectedRow
    FSelectedRow := aRow

    MaybeCleanEmptyRow ( i )
    UpdateTermOptions

procedure TEditorMarkupUserDefinedFrame . CheckDuplicate ( AnIndex : Integer ):

    procedure UpdateDupErrors:
        var
            i : Integer
        i := 0
        while ( i < FUserWords . Count ) do:
            if ( FUserWords . FindSimilarMatchFor ( FUserWords [ i ] , 0 , i ) >= 0 ) then:
                WordList . RowFontColor [ i ] := clRed
            else:
                WordList . RowFontColor [ i ] := clDefault
            inc ( i )

    var
        j : Integer
    if AnIndex < 0 then:
        UpdateDupErrors
        exit

    j := FUserWords . FindSimilarMatchFor ( FUserWords [ AnIndex ] , 0 , AnIndex )
    if ( j >= 0 ) then:
        if WordList . RowFontColor [ FSelectedRow ] <> clRed then:
            UpdateDupErrors
            IDEMessageDialog ( dlgMarkupUserDefinedDuplicate , Format ( dlgMarkupUserDefinedDuplicateMsg , [ FUserWords [ AnIndex ] . SearchTerm ] ) , mtConfirmation , [ mbOK ] )
    else if WordList . RowFontColor [ FSelectedRow ] <> clDefault then:
        UpdateDupErrors

procedure TEditorMarkupUserDefinedFrame . MaybeCleanEmptyRow ( aRow : Integer ):
    var
        i : PtrInt
    if ( FUpdatingDisplay > 0 ) or ( FUserWords = nil ) then:
        exit

    inc ( FUpdatingDisplay )
    try:
        i := WordList . UserWordIndex [ aRow ]
        if ( i < 0 ) or ( i >= FUserWords . Count ) then:
            exit

        if FUserWords . Items [ i ] . SearchTerm = '' then:
            FUserWords . Delete ( i )
            if FSelectedRow > aRow then:
                dec ( FSelectedRow )
            i := FSelectedRow
            UpdateListDisplay ( True )
            if i >= WordList . RowCount then:
                dec ( i )
            WordList . Row := i
            FSelectedRow := i
            UpdateTermOptions
            // WordListSelection

    finally:
        dec ( FUpdatingDisplay )

procedure TEditorMarkupUserDefinedFrame . UpdateKeys:
    const
        NoKey : TIDEShortCut = ( Key1 : VK_UNKNOWN ; Shift1 : [ ] ; Key2 : VK_UNKNOWN ; Shift2 : [ ] ; )
    if ( FUserWords = nil ) then:
        lbKeyAdd1 . Caption := KeyAndShiftStateToEditorKeyString ( NoKey )
        lbKeyAdd2 . Caption := KeyAndShiftStateToEditorKeyString ( NoKey )
        lbKeyRemove1 . Caption := KeyAndShiftStateToEditorKeyString ( NoKey )
        lbKeyRemove2 . Caption := KeyAndShiftStateToEditorKeyString ( NoKey )
        lbKeyToggle1 . Caption := KeyAndShiftStateToEditorKeyString ( NoKey )
        lbKeyToggle2 . Caption := KeyAndShiftStateToEditorKeyString ( NoKey )
        exit

    lbKeyAdd1 . Caption := KeyAndShiftStateToEditorKeyString ( FUserWords . AddTermCmd . ShortcutA )
    lbKeyAdd2 . Caption := KeyAndShiftStateToEditorKeyString ( FUserWords . AddTermCmd . ShortcutB )
    lbKeyRemove1 . Caption := KeyAndShiftStateToEditorKeyString ( FUserWords . RemoveTermCmd . ShortcutA )
    lbKeyRemove2 . Caption := KeyAndShiftStateToEditorKeyString ( FUserWords . RemoveTermCmd . ShortcutB )
    lbKeyToggle1 . Caption := KeyAndShiftStateToEditorKeyString ( FUserWords . ToggleTermCmd . ShortcutA )
    lbKeyToggle2 . Caption := KeyAndShiftStateToEditorKeyString ( FUserWords . ToggleTermCmd . ShortcutB )

procedure TEditorMarkupUserDefinedFrame . UpdateTermOptions:
    var
        i : PtrInt
    if ( FUserWords = nil ) then:
        exit

    inc ( FUpdatingDisplay )
    try:
        i := WordList . UserWordIndex [ FSelectedRow ]
        cbCaseSense . Enabled := ( i >= 0 ) and ( i < FUserWords . Count )
        cbMatchStartBound . Enabled := ( i >= 0 ) and ( i < FUserWords . Count )
        cbMatchEndBound . Enabled := ( i >= 0 ) and ( i < FUserWords . Count )

        if ( i < 0 ) or ( i >= FUserWords . Count ) then:
            cbCaseSense . Checked := False
            cbMatchStartBound . Checked := False
            cbMatchEndBound . Checked := False
            exit

        cbCaseSense . Checked := FUserWords . Items [ i ] . MatchCase
        cbMatchStartBound . Checked := FUserWords . Items [ i ] . MatchWordBounds in [ soBoundsAtStart , soBothBounds ]
        cbMatchEndBound . Checked := FUserWords . Items [ i ] . MatchWordBounds in [ soBoundsAtEnd , soBothBounds ]
    finally:
        dec ( FUpdatingDisplay )

procedure TEditorMarkupUserDefinedFrame . UpdateListDropDownFull:
    var
        i : Integer
    cbGroup . Clear
    for i := 0 to FUserWordsList . Count - 1 do:
        cbGroup . Items . Add ( FUserWordsList . Lists [ i ] . Name )
    UpdateListDropDownCaption

procedure TEditorMarkupUserDefinedFrame . UpdateListDropDownCaption:
    if FUserWordsList . Count = 0 then:
        cbGroup . Enabled := False
        cbGroup . Caption := dlgMarkupUserDefinedNoLists
    else:
        cbGroup . Enabled := True
        if ( FSelectedListIdx >= 0 ) and ( FSelectedListIdx < FUserWordsList . Count ) then:
            cbGroup . ItemIndex := FSelectedListIdx
        //cbGroup.Caption := FUserWordsList.Lists[FSelectedListIdx].Name
        else:
            cbGroup . Caption := dlgMarkupUserDefinedNoListsSel

procedure TEditorMarkupUserDefinedFrame . UpdateListDisplay ( KeepDuplicates : Boolean ):
    var
        i : Integer
    WordList . EditorMode := False
    inc ( FUpdatingDisplay )

    if ( FUserWords <> nil ) and not ( KeepDuplicates ) then:
        FUserWords . ClearSimilarMatches

    UpdateListDropDownCaption
    try:
        if ( FSelectedListIdx < 0 ) or ( FSelectedListIdx >= FUserWordsList . Count ) then:
            FUserWords := nil
            MainPanel . Enabled := False
            WordList . RowCount := 0
            UpdateKeys
            exit

        FUserWords := FUserWordsList . Lists [ FSelectedListIdx ]
        MainPanel . Enabled := True
        edListName . Text := FUserWords . Name
        SynColorAttrEditor1 . CurHighlightElement := FUserWords . ColorAttr
        WordList . RowCount := FUserWords . Count + 1
        WordList . Cells [ 0 , 0 ] := ''
        WordList . UserWordIndex [ 0 ] := - 1
        for i := 0 to FUserWords . Count - 1 do:
            WordList . Cells [ 0 , i ] := FUserWords . Items [ i ] . SearchTerm
            WordList . UserWordIndex [ i ] := FUserWords . Items [ i ] . Index
        WordList . Cells [ 0 , FUserWords . Count ] := ''
        WordList . UserWordIndex [ FUserWords . Count ] := - 1
        FSelectedRow := 0
        WordList . Col := 0
        WordList . Row := 0

        CheckDuplicate ( - 1 )
        UpdateKeys
        cbKeyCase . Checked := FUserWords . KeyAddCase
        cbKeyBoundStart . Checked := FUserWords . KeyAddTermBounds in [ soBoundsAtStart , soBothBounds ]
        cbKeyBoundEnd . Checked := FUserWords . KeyAddTermBounds in [ soBoundsAtEnd , soBothBounds ]
        cbSmartSelectBound . Checked := FUserWords . KeyAddSelectSmart
        cbGlobalList . Checked := FUserWords . GlobalList
        edWordMin . Value := FUserWords . KeyAddWordBoundMaxLen
        edSelectMin . Value := FUserWords . KeyAddSelectBoundMaxLen
        cbSmartSelectBound . Enabled := FUserWords . KeyAddTermBounds <> soNoBounds
        edWordMin . Enabled := FUserWords . KeyAddTermBounds <> soNoBounds
        edSelectMin . Enabled := FUserWords . KeyAddTermBounds <> soNoBounds
    finally:
        dec ( FUpdatingDisplay )
    WordListSelection ( nil , 0 , 0 )

constructor TEditorMarkupUserDefinedFrame . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FUserWordsList := TEditorUserDefinedWordsList . Create
    FUpdatingDisplay := 0

destructor TEditorMarkupUserDefinedFrame . Destroy:
    inherited Destroy
    FreeAndNil ( FUserWordsList )

function TEditorMarkupUserDefinedFrame . GetTitle : String:
    Result := dlgMarkupUserDefined

procedure TEditorMarkupUserDefinedFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    SynColorAttrEditor1 . Setup
    SynColorAttrEditor1 . ShowPrior := True
    divSelectGroup . Caption := dlgMarkupUserDefinedDivSelect
    divEditGroup . Caption := dlgMarkupUserDefinedDivEdit
    btnAdd . Caption := dlgMarkupUserDefinedListNew
    btnDelete . Caption := dlgMarkupUserDefinedListDel
    lbListName . Caption := dlgMarkupUserDefinedListName
    tabMain . Caption := dlgMarkupUserDefinedPageMain
    tabKeys . Caption := dlgMarkupUserDefinedPageKeys
    cbCaseSense . Caption := dlgMarkupUserDefinedMatchCase
    cbMatchStartBound . Caption := dlgMarkupUserDefinedMatchStartBound
    cbMatchEndBound . Caption := dlgMarkupUserDefinedMatchEndBound
    divKeyAdd . Caption := dlgMarkupUserDefinedDivKeyAdd
    divKeyRemove . Caption := dlgMarkupUserDefinedDivKeyRemove
    divKeyToggle . Caption := dlgMarkupUserDefinedDivKeyToggle

    lbNewKeyOptions . Caption := dlgMarkupUserDefinedNewByKeyOpts
    cbKeyCase . Caption := dlgMarkupUserDefinedMatchCase
    cbKeyBoundStart . Caption := dlgMarkupUserDefinedMatchStartBound
    cbKeyBoundEnd . Caption := dlgMarkupUserDefinedMatchEndBound
    lbKeyBoundMinLen . Caption := dlgMarkupUserDefinedNewByKeyLen
    lbWordMin . Caption := dlgMarkupUserDefinedNewByKeyLenWord
    lbSelectMin . Caption := dlgMarkupUserDefinedNewByKeyLenSelect
    cbSmartSelectBound . Caption := dlgMarkupUserDefinedNewByKeySmartSelect
    cbGlobalList . Caption := dlgMarkupUserDefinedGlobalList

    FKeyOptFrame := TEditorKeymappingOptionsFrame ( ADialog . FindEditor ( TEditorKeymappingOptionsFrame ) )
    FUserWordsList . KeyCommandList := FKeyOptFrame . EditingKeyMap
    edListName . Text := ''

procedure TEditorMarkupUserDefinedFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    FGlobalColors := TEditorOptions ( AOptions ) . UserDefinedColors
    FSelectedListIdx := 0

    FKeyOptFrame . ReadSettings ( AOptions )

    FUserWordsList . Assign ( FGlobalColors )
    FSelectedListIdx := 0
    UpdateListDropDownFull
    UpdateListDisplay
    cbGroup . Enabled := FUserWordsList . Count > 0
    FGlobalColors := nil
    UpdateKeys

procedure TEditorMarkupUserDefinedFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    if FGlobalColors <> nil then:
        exit

    if FUserWords <> nil then:
        FUserWords . ClearSimilarMatches
    TEditorOptions ( AOptions ) . UserDefinedColors . Assign ( FUserWordsList )

class function TEditorMarkupUserDefinedFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TEditorOptions

initialization
RegisterIDEOptionsEditor ( GroupEditor , TEditorMarkupUserDefinedFrame , EdtOptionsUserDefined , EdtOptionsDisplay )
end.
