unit rptfrma

interface

uses Types , SysUtils , Classes , Controls , Menus , StdCtrls , ComCtrls , ExtCtrls , Forms , Graphics , Dialogs , Buttons , Printers , PrintersDlgs

type

    TDrawPanel = class ( TPanel ):
        public
        constructor Create ( AOwner : TComponent ); override;
        procedure Paint; override;
        property Canvas

    TViewMode = ( vmCustom = - 1 , vm200 , vm150 , vm100 , vm75 , vm50 , vm25 , vm10 , vmPageWidth , vmFullPage )

    { TRptFormA }

    TRptFormA = class ( TForm ):
        sbxMain : TScrollBox
        tbrMain : TToolBar
        imlMain : TImageList
        tbtPrint : TToolButton
        tbtPrintDialog : TToolButton
        pnlShadow : TPanel
        tbtPrinterSetupDialog : TToolButton
        tbtPrevPage : TToolButton
        tbtNextPage : TToolButton
        stbMain : TStatusBar
        ilSmall : TImageList
        cbxScale : TComboBox
        ToolButton1 : TToolButton
        btnRefresh : TButton
        PrinterSetupDialog : TPrinterSetupDialog
        PrintDialog : TPrintDialog
        ToolButton2 : TToolButton
        ToolButton3 : TToolButton
        ckbGridPrint : TCheckBox
        procedure btnRefreshClick ( Sender : TObject )
        procedure ckbGridPrintChange ( Sender : TObject )
        procedure mniScaleClick ( Sender : TObject )
        procedure FormResize ( Sender : TObject )
        procedure sbxMainResize ( Sender : TObject )
        procedure tbtPrintDialogClick ( Sender : TObject )
        procedure tbtPrintClick ( Sender : TObject )
        procedure tbtPrinterSetupDialogClick ( Sender : TObject )
        procedure tbtPrevPageClick ( Sender : TObject )
        procedure tbtNextPageClick ( Sender : TObject )
        procedure sbxMainMouseWheel ( Sender : TObject ; Shift : TShiftState ; WheelDelta : Integer ; MousePos : TPoint ; var Handled : Boolean )
        procedure cbxScaleKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure FormDestroy ( Sender : TObject )
        procedure FormShow ( Sender : TObject )
        procedure ckbGridPrintClick ( Sender : TObject )
        private
        FDrawPanel : TDrawPanel
        FViewMode : TViewMode
        FPageCount : Integer
        fCurrPage : integer
        fnLastPage : integer

        fSpecialMode : boolean
        fImages : TList
        function GetImage ( ndx : integer ) : TGraphic
        procedure SetViewMode ( Value : TViewMode )
        procedure SetPageCount ( Value : Integer )
        procedure SetCurrPage ( Value : Integer )
        procedure DoPrint
        procedure GenerateExamplePage

        procedure DisplayPage ( ACanvas : TCanvas ; ARect : TRect ; Page : Integer )
        procedure PrintMetafile ( const ARect : types . TRect ; AMetaFile : TGraphic )
        procedure PrintRange ( const nFrom , nTo : Integer )
        procedure UpdatePageSetup
        procedure UpdatePreview
        property PageCount : Integer read FPageCount write SetPageCount
        property Images [ index : integer ] : TGraphic read GetImage
        public

        { Public declarations }
        constructor Create ( AOwner : TComponent ); override;
        property ViewMode : TViewMode read FViewMode write SetViewMode
        property CurrPage : integer read fCurrPage write SetCurrpage

var
    RptFormA : TRptFormA

implementation

{$R *.lfm}

uses lresources , lmf

const
    reportDPI = 1200

function mm ( val : double ) : longint:
    Result := round ( val / 25.4 * reportDPI )

constructor TDrawPanel . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    Color := clWhite
    Visible := False
    // this is XP fix
    {$IFDEF VCL}
    BorderStyle := bsNone
    BevelInner := bvNone
    BevelOuter := bvNone
    {$ENDIF}
    TabStop := true
    Self . OnMouseWheel := TForm ( Owner ) . OnMouseWheel

procedure TDrawPanel . Paint:
    var
        frm : TRptFormA
    if not Assigned ( owner ) then:
        exit

    frm := TRptFormA ( Owner )
    frm . DisplayPage ( Canvas , Self . BoundsRect , frm . CurrPage - 1 )

constructor TRptFormA . Create ( AOwner : TComponent ):
    var
        img : TGraphic
    inherited Create ( AOwner )
    FViewMode := vmFullPage
    FPageCount := 1
    FCurrPage := 1
    fImages := TList . Create
    // fQR:=TQReport.Create(nil);
    // load the image

    GenerateExamplePage

    img := TlmfImage . Create
    img . LoadFromFile ( 'page.lmf' )
    // image knows its size

    fImages . Add ( img )

    img := TlmfImage . Create
    img . LoadFromFile ( 'page0.lmf' )
    fImages . Add ( img )

    PageCount := 3
    CurrPage := 1

    FDrawPanel := TDrawPanel . Create ( Self )
    with FDrawPanel do:
        Parent := sbxMain
        BorderStyle := bsNone
        Left := 8
        Top := 8

procedure TRptFormA . DisplayPage ( ACanvas : TCanvas ; ARect : TRect ; Page : Integer ):
    var
        // p : TPoint;
        // Sc : Single;
        r : TRect
        i , j , k , AWidth , AHeight , w4 , h4 : integer
        mf1 : TGraphic
    if ( Page >= 0 ) and ( Page < PageCount ) then:
        AWidth := ARect . Right - ARect . Left
        AHeight := ARect . Bottom - ARect . Top
        //  Sc := AWidth / PageSize.X;
        ACanvas . Pen . Width := 1
        ACanvas . Pen . Color := clBlack
        ACanvas . Rectangle ( 0 , 0 , AWidth , AHeight )

        ACanvas . FillRect ( Types . Rect ( 1 , 1 , AWidth - 2 , AHeight - 2 ) )

        r . left := 0
        r . top := 0

        r . Right := r . Left + AWidth
        r . Bottom := r . Top + AHeight

        if fSpecialMode then:
            w4 := AWidth div 2
            h4 := AHeight div 2
            k := Page
            for i := 0 to 1 do:
                for j := 0 to 1 do:
                    r . Left := w4 * i
                    r . Right := w4 * ( i + 1 )
                    r . Top := h4 * j
                    r . Bottom := h4 * ( j + 1 )
                    mf1 := Images [ k ]
                    if Assigned ( mf1 ) then:
                        ACanvas . StretchDraw ( r , mf1 )
                    inc ( k )
        else:
            ACanvas . StretchDraw ( r , Images [ Page ] )

procedure TRptFormA . GenerateExamplePage:
    var
        img : TlmfImage
        cnv : TCanvas
        bmp : TBitmap
    img := TlmfImage . Create
    fImages . Add ( img )
    // A4 with 1200 dpi resolution (see "reportDPI" at the top)
    img . Width := mm ( 210 )
    img . Height := mm ( 297 )

    cnv := TlmfCanvas . Create ( img )
    try:
        cnv . Font . Name := 'Sans'
        cnv . Font . Height := round ( 32 / 72 * ReportDPI )
        cnv . TextOut ( mm ( 30 ) , mm ( 30 ) , 'Hello, Vector world!' )
        cnv . font . Color := clNavy
        cnv . Font . Height := round ( 20 / 72 * ReportDPI )
        cnv . TextOut ( mm ( 35 ) , mm ( 40 ) , 'See other pages using blue arrows in the toolbar' )

        // 10 mm from page border with 1 mm thick line
        cnv . Pen . Width := mm ( 1 )
        cnv . Rectangle ( mm ( 10 ) , mm ( 10 ) , mm ( 210 - 10 ) , mm ( 297 - 10 ) )

        // polygon
        cnv . Pen . Width := 0
        cnv . Brush . Color := $e0c000
        cnv . Brush . Style := bsSolid
        cnv . Polygon ( [ Point ( mm ( 15 ) , mm ( 50 ) ) , Point ( mm ( 50 ) , mm ( 50 ) ) , Point ( mm ( 60 ) , mm ( 70 ) ) , Point ( mm ( 50 ) , mm ( 90 ) ) ] )

        // ellipse
        cnv . Pen . Width := mm ( 1 )
        cnv . Brush . Color := $f00080
        cnv . Brush . Style := bsSolid
        cnv . Ellipse ( mm ( 25 ) , mm ( 185 ) , mm ( 75 ) , mm ( 235 ) )

        // ellipse
        cnv . Pen . Width := 0
        cnv . Pen . Color := $00c000
        cnv . Brush . Color := $00e0f0
        cnv . Brush . Style := bsSolid
        cnv . Ellipse ( mm ( 95 ) , mm ( 195 ) , mm ( 115 ) , mm ( 225 ) )

        bmp := TBitmap . Create
        imlMain . GetBitmap ( 0 , bmp )
        cnv . StretchDraw ( Rect ( mm ( 110 ) , mm ( 50 ) , mm ( 150 ) , mm ( 90 ) ) , bmp )

        cnv . Brush . Style := bsClear
        cnv . Font . Color := $00c000
        cnv . Font . Style := [ fsBold ]
        cnv . Font . Quality := fqAntialiased

        cnv . TextOut ( mm ( 35 ) , mm ( 95 ) , 'LMF - Lazarus metafile. True X-Platform' )
        cnv . Font . Color := clNavy
        cnv . Font . Style := [ ]

        cnv . TextOut ( mm ( 35 ) , mm ( 120 ) , 'The same image scaled and drawn below' )
        cnv . TextOut ( mm ( 35 ) , mm ( 125 ) , 'Except the part containing small image' )
        cnv . TextOut ( mm ( 35 ) , mm ( 130 ) , 'Guess why :)?' )

        img . Draw ( cnv , Rect ( mm ( 20 ) , mm ( 140 ) , mm ( 50 ) , mm ( 180 ) ) )
        { cnv.StretchDraw(Rect(mm(20),mm(140),mm(50),mm(180)), img);}

        img . Draw ( cnv , Rect ( mm ( 110 ) , mm ( 140 ) , mm ( 194 ) , mm ( 256 ) ) )

    {cnv.StretchDraw(Rect(mm(120),mm(140),mm(204),mm(256)), img);}

    finally:
        cnv . Free
        bmp . free

procedure TRptFormA . UpdatePageSetup:
    var
        Scaling , r : Integer
        PageWidth , PageHeight : integer
    pnlShadow . Visible := False
    if not Assigned ( fDrawpanel ) then:
        exit

    PageWidth := Printer . PageWidth
    PageHeight := Printer . PageHeight

    FDrawPanel . Visible := False
    case FViewMode of:
        vmCustom:
            Scaling := 100
            Val ( cbxScale . Text , Scaling , r )
        vm200:
            Scaling := 200
        vm150:
            Scaling := 150
        vm100:
            Scaling := 100
        vm75:
            Scaling := 75
        vm50:
            Scaling := 50
        vm25:
            Scaling := 25
        vm10:
            Scaling := 10
        vmPageWidth:
            // ïî øèðèíå ñòðàíèöû
            with sbxMain do:
                VertScrollBar . Position := 0
                HorzScrollBar . Position := 0
            Scaling := 1
            FDrawPanel . Left := 8
            FDrawPanel . Top := 8
            FDrawPanel . Width := sbxMain . ClientWidth - 16 - 17
            //GetSystemMetrics(sm_CXVScroll);
            FDrawPanel . Height := FDrawPanel . Width * PageHeight div PageWidth
            {GetDeviceCaps(Printer.Handle,VertSize) div
        GetDeviceCaps(Printer.Handle,HorzSize)}
            with sbxMain do:
                VertScrollBar . Range := FDrawPanel . Height + 16
                HorzScrollBar . Range := 0
        vmFullPage:
            // ñòðàíèöà öåëèêîì
            Scaling := 1
            with sbxMain do:
                VertScrollBar . Range := 0
                HorzScrollBar . Range := 0
                VertScrollBar . Position := 0
                HorzScrollBar . Position := 0
            FDrawPanel . Height := sbxMain . ClientHeight - 16
            FDrawPanel . Width := FDrawPanel . Height * PageWidth div PageHeight
            if FDrawPanel . Width > sbxMain . ClientWidth - 16 then:
                FDrawPanel . Width := sbxMain . ClientWidth - 16
                FDrawPanel . Height := FDrawPanel . Width * PageHeight div PageWidth
            FDrawPanel . Left := ( sbxMain . ClientWidth - FDrawPanel . Width ) div 2
            FDrawPanel . Top := ( sbxMain . ClientHeight - FDrawPanel . Height ) div 2
        else:
            Scaling := 1
    case FViewMode of:
        vmCustom , vm200 .. vm10:
            with sbxMain do:
                VertScrollBar . Position := 0
                HorzScrollBar . Position := 0
            FDrawPanel . Left := 8
            FDrawPanel . Top := 8
            FDrawPanel . Width := Scaling * PageWidth * Screen . PixelsPerInch div Printer . XDPI div 100
            FDrawPanel . Height := Scaling * PageHeight * Screen . PixelsPerInch div Printer . YDPI div 100

            with sbxMain do:
                VertScrollBar . Range := FDrawPanel . Height + 16
                HorzScrollBar . Range := FDrawPanel . Width + 16

    {$ifndef LINUX}
    FDrawPanel . Visible := True
    {$endif}

    with pnlShadow do:
        Left := FDrawPanel . Left + 4
        Top := FDrawPanel . Top + 4
        Width := FDrawPanel . Width
        Height := FDrawPanel . Height
        {$ifdef VCL}
        ParentBackground := false
        {$endif}
        ParentColor := false
        Color := $4b4b4b
        Visible := True
    {$ifdef LINUX}
    FDrawPanel . Visible := True
    {$endif}

procedure TRptFormA . UpdatePreview:
    with FDrawPanel do:
        Hide
        Show

procedure TRptFormA . SetViewMode ( Value : TViewMode ):
    if Value <> FViewMode then:
        FViewMode := Value
        UpdatePageSetup

const
    sPageFrom = 'Page %d from %d'

procedure TRptFormA . SetPageCount ( Value : Integer ):
    if Value < 1 then:
        Value := 1
    if Value <> PageCount then:
        FPageCount := Value
    if fCurrPage > PageCount then:
        fCurrPage := PageCount
    if ( PageCount > 1 ) and not stbMain . Visible then:
        Height := Height + stbMain . Height
    else if ( PageCount = 1 ) and stbMain . Visible then:
        Height := Height - stbMain . Height
    tbtPrevPage . Visible := PageCount > 1
    tbtNextPage . Visible := PageCount > 1
    stbMain . Visible := PageCount > 1
    tbtPrevPage . Enabled := CurrPage > 1
    tbtNextPage . Enabled := CurrPage < PageCount
    stbMain . SimpleText := Format ( sPageFrom , [ CurrPage , PageCount ] )
    UpdatePageSetup

procedure TRptFormA . SetCurrPage ( Value : Integer ):
    if Value < 1 then:
        Value := 1
    if Value > PageCount then:
        Value := PageCount
    if Value <> FCurrPage then:
        FCurrPage := Value
        tbtPrevPage . Enabled := CurrPage > 1
        tbtNextPage . Enabled := CurrPage < PageCount
        stbMain . SimpleText := Format ( sPageFrom , [ CurrPage , PageCount ] )
        with sbxMain do:
            VertScrollBar . Position := 0
            HorzScrollBar . Position := 0
        UpdatePreview

procedure TRptFormA . FormResize ( Sender : TObject ):
    UpdatePageSetup

procedure TRptFormA . sbxMainResize ( Sender : TObject ):
    UpdatePageSetup

procedure TRptFormA . mniScaleClick ( Sender : TObject ):
    var
        ndx : integer
    ndx := - 1
    begin:
        if Sender is TmenuItem then:
            TmenuItem ( Sender ) . Checked := True
            ndx := TComponent ( Sender ) . Tag
            cbxScale . ItemIndex := ndx
        else if Sender is TComboBox then:
            ndx := TComboBox ( Sender ) . ItemIndex

        // if ndx<0 then exit;

        FViewMode := TViewMode ( ndx )

        if fViewMode = vmCustom then:
            exit

        UpdatePageSetup

procedure TRptFormA . ckbGridPrintChange ( Sender : TObject ):
    fSpecialMode := ckbGridPrint . Checked

procedure TRptFormA . btnRefreshClick ( Sender : TObject ):
    UpdatePageSetup
    sbxMain . Refresh

procedure TRptFormA . tbtPrintDialogClick ( Sender : TObject ):
    fnLastPage := CurrPage
    PrintDialog . MinPage := 1
    PrintDialog . MaxPage := fImages . Count
    PrintDialog . FromPage := fnLastPage
    PrintDialog . ToPage := fImages . Count
    if PrintDialog . Execute then:
        UpdatePageSetup

        DoPrint

procedure TRptFormA . tbtPrinterSetupDialogClick ( Sender : TObject ):
    if Printer . Printing then:
        if not Printer . Aborted then:
            Printer . Abort
        // abort the prev job
        //Printer.EndDoc; // finish the doc

    {$IFDEF CLX}
    if Printer . ExecuteSetup then:
        {$ELSE}
        if PrinterSetupDialog . Execute then:
            {$ENDIF}
            begin:
                UpdatePageSetup

procedure TRptFormA . tbtPrintClick ( Sender : TObject ):
    if Printer . Printing then:
        if not Printer . Aborted then:
            Printer . Abort
        // abort the prev job
        //Printer.EndDoc; // finish the doc
    DoPrint

procedure TRptFormA . tbtPrevPageClick ( Sender : TObject ):
    CurrPage := Pred ( CurrPage )

procedure TRptFormA . tbtNextPageClick ( Sender : TObject ):
    CurrPage := Succ ( CurrPage )

procedure TRptFormA . sbxMainMouseWheel ( Sender : TObject ; Shift : TShiftState ; WheelDelta : Integer ; MousePos : TPoint ; var Handled : Boolean ):
    sbxMain . VertScrollBar . Position := sbxMain . VertScrollBar . Position - WheelDelta
    handled := true

procedure TRptFormA . DoPrint:
    PrintRange ( 1 , fImages . Count )

procedure TRptFormA . PrintRange ( const nFrom , nTo : Integer ):
    var
        i , j , k , w4 , h4 , AWidth , Aheight : integer
        doNewPage : boolean
        APage , r : types . TRect
        mf1 : TGraphic
    if ( nFrom > 0 ) and ( nFrom <= PageCount ) and ( nTo > 0 ) and ( nTo <= PageCount ) then:
        Printer . Title := 'LMF Report'
        Printer . BeginDoc
        doNewPage := false
        try:
            APage := Types . Rect ( 0 , 0 , Printer . PageWidth , Printer . PageHeight )

            AWidth := Printer . PageWidth
            AHeight := Printer . PageHeight

            w4 := AWidth div 2
            h4 := AHeight div 2

            if fSpecialMode then:
                k := nFrom
                while k <= nTo do:
                    // across pages
                    if doNewPage then:
                        Printer . NewPage
                    for i := 0 to 1 do:
                        // accross rows
                        for j := 0 to 1 do:
                            // across columns
                            r . Left := w4 * i
                            r . Right := w4 * ( i + 1 )
                            r . Top := h4 * j
                            r . Bottom := h4 * ( j + 1 )
                            mf1 := Images [ k - 1 ]
                            if Assigned ( mf1 ) then:
                                PrintMetafile ( r , mf1 )
                            inc ( k )
                    donewPage := true
            else:
                for i := nFrom to nTo do:
                    if doNewPage then:
                        Printer . NewPage
                    Self . PrintMetafile ( APage , Images [ i - 1 ] )
                    // page painted, on next pass do the NePage
                    doNewPage := true
        finally:
            Printer . EndDoc

procedure TRptFormA . PrintMetafile ( const ARect : types . TRect ; AmetaFile : TGraphic ):
    {$ifdef LCL}
    TlmfImage ( AMetafile ) . Draw ( Printer . Canvas , ARect ) ; {$else} Printer . Canvas . StretchDraw ( ARect , AMetafile )
    {$endif}

procedure TRptFormA . cbxScaleKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if key = 13 then:
        UpdatePageSetup
        key := 0

procedure TRptFormA . FormDestroy ( Sender : TObject ):
    var
        i : integer
    for i := 0 to fImages . Count - 1 do:
        TObject ( Images [ i ] ) . Free
    fImages . Free

procedure TRptFormA . FormShow ( Sender : TObject ):
    UpdatePageSetup

procedure TRptFormA . ckbGridPrintClick ( Sender : TObject ):
    fSpecialMode := ckbGridPrint . Checked

function TRptFormA . GetImage ( ndx : integer ) : TGraphic:
    if ( ndx >= 0 ) and ( ndx < fImages . Count ) then:
        Result := TGraphic ( fImages [ ndx ] )
    else:
        Result := nil

end.
