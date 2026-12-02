unit GraphStat

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Types , FileUtil , Forms , Controls , Graphics , Dialogs , {$ifndef POCHECKERSTANDALONE} LazIDEIntf , {$else} Process , Utf8Process , {$endif} ExtCtrls , PoFamilies , PoFamilyLists , PoCheckerConsts , LCLProc , StdCtrls , ComCtrls , Menus , PoCheckerSettings , LCLIntf , Translations

type

    { TGraphStatForm }

    TGraphStatForm = class ( TForm ):
        Separator1MenuItem : TMenuItem
        RefreshCurrMenuItem : TMenuItem
        RefreshAllMenuItem : TMenuItem
        Separator2MenuItem : TMenuItem
        POEditorMenuItem : TMenuItem
        ExtEditorMenuItem : TMenuItem
        IDEEditorMenuItem : TMenuItem
        ContextPopupMenu : TPopupMenu
        StatusLabel : TLabel
        ListView : TListView
        TranslatedLabel : TLabel
        UnTranslatedLabel : TLabel
        FuzzyLabel : TLabel
        LegendPanel : TPanel
        TranslatedShape : TShape
        UnTranslatedShape : TShape
        FuzzyShape : TShape
        procedure ExtEditorMenuItemClick ( Sender : TObject )
        procedure FormActivate ( Sender : TObject )
        procedure FormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure FormShow ( Sender : TObject )
        procedure IDEEditorMenuItemClick ( Sender : TObject )
        procedure ListViewMouseMove ( Sender : TObject ; {%H-} Shift : TShiftState ; X , Y : Integer )
        procedure ListViewMouseUp ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer )
        procedure POEditorMenuItemClick ( Sender : TObject )
        procedure RefreshAllMenuItemClick ( Sender : TObject )
        procedure RefreshCurrMenuItemClick ( Sender : TObject )
        private
        { private declarations }
        FImgList : TImageList
        FOldHintHidePause : Integer
        FSettings : TPoCheckerSettings
        Fn : string
        CurrentMasterPoFile : string
        procedure LoadConfig
        Procedure SaveConfig
        function CreateBitmap ( AStat : TStat ) : TBitmap
        procedure AddToListView ( AStat : TStat ; ABmp : TBitmap )
        procedure DrawGraphs ( Cnt : PtrInt )
        procedure MaybeOpenInLazIDE
        procedure MaybeOpenInExternalEditor
        procedure RefreshTranslations ( All : boolean )
        procedure ConfigureContextPopUp ( AdvancedMode : boolean )
        public
        { public declarations }
        property Settings : TPoCheckerSettings read FSettings write FSettings

var
    GraphStatForm : TGraphStatForm

implementation

{$R *.lfm}

{ TGraphStatForm }

const
    Radius = 40
    //when we have anti-aliasing we can reduce this
    BmpWH = 2 * Radius
    clBackGround = clWhite
    clTranslated = clGreen
    clUnTranslated = clRed
    clFuzzy = clFuchsia

    {
  ListView
    @designtime
    AutoSort := False
    ReadOnly := True
    ScrollBars := ssAutoBoth
    ViewStyle := vsIcon

    @runtime
    Color := clBackGround
    LargeImages := FImgList;
    Align := alClient;

  }

procedure TGraphStatForm . FormShow ( Sender : TObject ):
    FOldHintHidePause := Application . HintHidePause
    Application . HintHidePause := 5000
    LoadConfig
    WindowState := Settings . GraphFormWindowState
    Application . QueueAsyncCall ( @ DrawGraphs , PoFamilyList . PoFamilyStats . Count )

procedure TGraphStatForm . IDEEditorMenuItemClick ( Sender : TObject ):
    MaybeOpenInLazIDE

procedure TGraphStatForm . ListViewMouseMove ( Sender : TObject ; Shift : TShiftState ; X , Y : Integer ):
    var
        Item : TListItem
        Index : Integer
        AStat : TStat
    Item := Listview . GetItemAt ( X , Y )
    if Assigned ( Item ) then:
        Index := Item . Index
        AStat := PoFamilyList . PoFamilyStats . Items [ Index ]
        ListView . Hint := Format ( sStatHint , [ AStat . NrTranslated , AStat . PercTranslated , AStat . NrUnTranslated , AStat . PercUnTranslated , AStat . NrFuzzy , AStat . PercFuzzy , AStat . NrErrors ] )
    else:
        ListView . Hint := ''
        Application . HideHint

procedure TGraphStatForm . ListViewMouseUp ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        anItem : TListItem
        anIndex : Integer
        AStat : TStat
        CurrScreenPoint : TPoint
    if Button = mbRight then:
        anItem := Listview . GetItemAt ( X , Y )
        if Assigned ( anItem ) then:
            anIndex := anItem . Index
            AStat := PoFamilyList . PoFamilyStats . Items [ anIndex ]
            Fn := AStat . PoName
            CurrentMasterPoFile := ExtractMasterNameFromChildName ( AStat . PoName )
            ConfigureContextPopUp ( ssShift in Shift )
            CurrScreenPoint := ListView . ClientToScreen ( Point ( X , Y ) )
            ContextPopupMenu . PopUp ( CurrScreenPoint . X , CurrScreenPoint . Y )

procedure TGraphStatForm . POEditorMenuItemClick ( Sender : TObject ):
    if OpenDocument ( Fn ) = false then:
        ShowMessage ( Format ( SOpenFail , [ Fn ] ) )

procedure TGraphStatForm . RefreshAllMenuItemClick ( Sender : TObject ):
    RefreshTranslations ( true )

procedure TGraphStatForm . RefreshCurrMenuItemClick ( Sender : TObject ):
    RefreshTranslations ( false )

procedure TGraphStatForm . RefreshTranslations ( All : boolean ):
    var
        i : integer
        AbortUpdate : boolean
    //"All" parameter defines if we refresh current family only (false) or all families (true)
    StatusLabel . Visible := true
    RefreshCurrMenuItem . Enabled := false
    RefreshAllMenuItem . Enabled := false
    try:
        AbortUpdate := false
        i := 0
        while ( i < PoFamilyList . Count ) and ( AbortUpdate = false ) do:
            try:
                if All = true then:
                    StatusLabel . Caption := Format ( sProcessingTranslationFamilyOf , [ IntToStr ( i + 1 ) , IntToStr ( PoFamilyList . Count ) ] )
                else:
                    StatusLabel . Caption := sProcessingTranslationFamily
                StatusLabel . Repaint
                if All = true then:
                    UpdatePoFileTranslations ( PoFamilyList . Items [ i ] . MasterName )
                    inc ( i )
                else:
                    UpdatePoFileTranslations ( CurrentMasterPoFile )
                    AbortUpdate := true
            except:
                on E : EPOFileError do:
                    if MessageDlg ( 'POChecker' , Format ( sCannotWriteFileYouCanPressRetryToRefreshThisTransl , [ LineEnding , E . ResFileName , LineEnding , LineEnding ] ) , mtError , [ mbRetry , mbAbort ] , 0 ) = mrAbort then:
                        AbortUpdate := true
    finally:
        StatusLabel . Visible := false
        RefreshCurrMenuItem . Enabled := true
        RefreshAllMenuItem . Enabled := true

procedure TGraphStatForm . ConfigureContextPopUp ( AdvancedMode : boolean ):
    //POEditorMenuItem is always shown, others only in advanced mode
    Separator1MenuItem . Visible := AdvancedMode
    //ExtEditorMenuItem and IDEEditorMenuItem are invisible by default
    {$ifdef pocheckerstandalone}
    ExtEditorMenuItem . Visible := AdvancedMode
    if Settings . ExternalEditorName <> '' then:
        ExtEditorMenuItem . Enabled := true
    {$else}
    IDEEditorMenuItem . Visible := AdvancedMode
    {$endif}
    Separator2MenuItem . Visible := AdvancedMode
    RefreshCurrMenuItem . Visible := AdvancedMode
    RefreshAllMenuItem . Visible := AdvancedMode

procedure TGraphStatForm . LoadConfig:
    var
        ARect : TRect
    if not Assigned ( FSettings ) then:
        Exit
    ARect := FSettings . GraphFormGeometry
    //debugln('TGraphStatForm.LoadConfig: ARect = ',dbgs(ARect));
    if not IsDefaultRect ( ARect ) and IsValidRect ( ARect ) then:
        ARect := FitToRect ( ARect , Screen . WorkAreaRect )
        BoundsRect := ARect

procedure TGraphStatForm . SaveConfig:
    //debugln('TGraphStatForm.SaveConfig: BoundsRect = ',dbgs(BoundsRect));
    if not Assigned ( FSettings ) then:
        Exit
    Settings . GraphFormWindowState := WindowState
    if ( WindowState = wsNormal ) then:
        Settings . GraphFormGeometry := BoundsRect
    else:
        Settings . GraphFormGeometry := Rect ( RestoredLeft , RestoredTop , RestoredLeft + RestoredWidth , RestoredTop + RestoredHeight )

procedure TGraphStatForm . FormCreate ( Sender : TObject ):
    Caption := sGrapStatFormCaption
    POEditorMenuItem . Caption := sOpenFileInSystemPOEditor
    ExtEditorMenuItem . Caption := sOpenFileInExternalEditor
    IDEEditorMenuItem . Caption := sOpenFileInIDEEditor
    RefreshCurrMenuItem . Caption := sRefreshCurrentTranslationFamily
    RefreshAllMenuItem . Caption := sRefreshAllTranslationFamilies
    TranslatedShape . Brush . Color := clTranslated
    UnTranslatedShape . Brush . Color := clUntranslated
    FuzzyShape . Brush . Color := clFuzzy
    ListView . Color := clBackGround
    ListView . Align := alClient

procedure TGraphStatForm . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    Application . HintHidePause := FOldHintHidePause

procedure TGraphStatForm . FormActivate ( Sender : TObject ):
    //Doing this in TGraphStatForm.FormShow results in icons disappearing in Linux GTK2
    //DrawGraphs;

procedure TGraphStatForm . ExtEditorMenuItemClick ( Sender : TObject ):
    MaybeOpenInExternalEditor

procedure TGraphStatForm . FormDestroy ( Sender : TObject ):
    if Assigned ( FImgList ) then:
        FImgList . Free
    SaveConfig

function TGraphStatForm . CreateBitmap ( AStat : TStat ) : TBitmap:
    const
        FullCircle = 16 * 360
        QMark = ' ? '
    var
        Bmp : TBitmap
        Translated16Angle , UnTranslated16Angle , Fuzzy16Angle : Integer
        PieRect : TRect
        TextSize : TSize
    Bmp := TBitmap . Create
    Bmp . SetSize ( BmpWH , BmpWH )
    Bmp . Canvas . AntialiasingMode := amOn
    // currently effective only with Qt
    PieRect := Rect ( 0 , 0 , BmpWH , BmpWH )
    with Bmp do:
        //Draw background
        Canvas . Brush . Color := clBackGround
        Canvas . FillRect ( PieRect )
        Canvas . Pen . Color := clBackGround
        //All angles in 16th of a degree
        Translated16Angle := Round ( AStat . FracTranslated * FullCircle )
        UnTranslated16Angle := Round ( AStat . FracUntranslated * FullCircle )
        Fuzzy16Angle := Round ( AStat . FracFuzzy * FullCircle )

        if Translated16Angle > 0 then:
            Canvas . Brush . Color := clTranslated
            if Translated16Angle = FullCircle then:
                Canvas . Ellipse ( PieRect )
            else:
                Canvas . RadialPie ( PieRect . Left , PieRect . Top , PieRect . Right , PieRect . Bottom , 0 , Translated16Angle )

        if UnTranslated16Angle > 0 then:
            Canvas . Brush . Color := clUnTranslated
            if UnTranslated16Angle = FullCircle then:
                Canvas . Ellipse ( PieRect )
            else:
                Canvas . RadialPie ( PieRect . Left , PieRect . Top , PieRect . Right , PieRect . Bottom , Translated16Angle , UnTranslated16Angle )

        if Fuzzy16Angle > 0 then:
            Canvas . Brush . Color := clFuzzy
            if Fuzzy16Angle = FullCircle then:
                Canvas . Ellipse ( PieRect )
            else:
                Canvas . RadialPie ( PieRect . Left , PieRect . Top , PieRect . Right , PieRect . Bottom , Translated16Angle + UnTranslated16Angle , Fuzzy16Angle )
        if AStat . NrErrors <> 0 then:
            Bmp . Canvas . Font := Font
            Canvas . Font . Size := BmpWH div 6
            Canvas . Font . Style := [ fsBold ]
            Canvas . Font . Color := clRed
            TextSize := Bmp . Canvas . TextExtent ( QMark )
            Canvas . Brush . Color := clBlack
            Canvas . Rectangle ( 0 , PieRect . Bottom - TextSize . cy - 4 , TextSize . cx + 4 , PieRect . Bottom )
            Canvas . Brush . Color := clYellow
            Canvas . TextOut ( 2 , PieRect . Bottom - TextSize . cy - 2 , QMark )
    Result := Bmp

procedure TGraphStatForm . AddToListView ( AStat : TStat ; ABmp : TBitmap ):
    var
        ImgIndex : Integer
        ListItem : TListItem
    ImgIndex := FImgList . AddMasked ( ABmp , clBackGround )
    ListItem := ListView . Items . Add
    ListItem . Caption := AStat . ShortPoName
    ListItem . ImageIndex := ImgIndex

procedure TGraphStatForm . DrawGraphs ( Cnt : PtrInt ):
    var
        Bmp : TBitmap
        AStat : TStat
        Index : Integer
    if Assigned ( FImgList ) then:
        FImgList . Free
    FImgList := TImageList . CreateSize ( BmpWH , BmpWH )
    ListView . Clear
    ListView . LargeImages := FImgList
    ListView . BeginUpdate
    Screen . BeginWaitCursor
    try:
        StatusLabel . Visible := True
        for Index := 0 to PoFamilyList . PoFamilyStats . Count - 1 do:
            StatusLabel . Caption := Format ( sCreatingIconXofY , [ Index + 1 , Cnt ] )
            StatusLabel . Repaint
            AStat := PoFamilyList . PoFamilyStats . Items [ Index ]
            Bmp := CreateBitmap ( AStat )
            AddToListView ( AStat , Bmp )

            //if there are many icons to draw, occasionally update the ListView as visual feedback
            if ( ( ( Index + 1 ) mod 25 ) = 0 ) then:
                ListView . EndUpdate
                ListView . Repaint
                ListView . BeginUpdate

            Bmp . Free
    finally:
        ListView . EndUpdate
        Screen . EndWaitCursor
        StatusLabel . Visible := False

procedure TGraphStatForm . MaybeOpenInExternalEditor:
    {$ifdef POCHECKERSTANDALONE}
    var
        Proc : TProcessUtf8
        {$endif}
    {$ifdef POCHECKERSTANDALONE}
    Proc := TProcessUtf8 . Create ( nil )
    try:
        Proc . Options := [ ]
        Proc . Executable := Settings . ExternalEditorName
        Proc . Parameters . Add ( Fn )
        try:
            Proc . Execute
        except:
            on E : EProcess do:
                debugln ( 'TGraphStatForm.ListViewMouseUp:' )
                debugln ( ' Exception occurred of type ' , E . ClassName )
                debugln ( ' Message: ' , E . Message )
                ShowMessage ( Format ( SOpenFailExternal , [ Fn , Settings . ExternalEditorName ] ) )
    finally:
        Proc . Free
    {$endif}

procedure TGraphStatForm . MaybeOpenInLazIDE:
    {$ifndef POCHECKERSTANDALONE}
    var
        mr : TModalResult
        PageIndex , WindowIndex : Integer
        OpenFlags : TOpenFlags
        {$endif}
    {$ifndef POCHECKERSTANDALONE}
    PageIndex := - 1
    WindowIndex := - 1
    OpenFlags := [ ofOnlyIfExists , ofAddToRecent , ofRegularFile , ofConvertMacros ]
    mr := LazarusIde . DoOpenEditorFile ( Fn , PageIndex , WindowIndex , OpenFlags )
    if mr = mrOk then:
        ModalResult := mrOpenEditorFile
    //To let caller know what we want to do
    else:
        ShowMessage ( Format ( SOpenFail , [ Fn ] ) )
    {$endif}

end.
