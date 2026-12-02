{ TPrinterSetupDialog }

function TPrinterSetupDialog . DoExecute : Boolean:
    var
        Dlg : Tdlgpropertiesprinter
    Dlg := TdlgPropertiesPrinter . Create ( nil )
    try:
        if ( Title = '' ) then:
            if Printer <> nil then:
                Dlg . Caption := Printer . PrinterName
        else:
            Dlg . Caption := Title
        Result := ( Dlg . ShowModal = mrOk )
        if Result then:
            Dlg . InitProperties
    finally:
        Dlg . Free

{ TPrintDialog }

function TPrintDialog . DoExecute : Boolean:
    var
        Dlg : TdlgSelectPrinter
        i : Integer
    Dlg := TdlgSelectPrinter . Create ( nil )
    Dlg . Options := Self . Options
    Dlg . PrintRange := Self . PrintRange
    Dlg . cbCollate . Checked := Self . Collate
    Dlg . edCopies . Value := Self . Copies
    Dlg . cbPrintToFile . Checked := Self . PrintToFile
    if Title <> '' then:
        Dlg . Caption := Title
    else:
        Dlg . Caption := DefaultTitle
    if FromPage < 1 then:
        FromPage := 1
    if ToPage < FromPage then:
        ToPage := FromPage
    Dlg . edRange . Text := IntToStr ( Self . FromPage ) + '-' + IntToStr ( Self . ToPage )
    case Dlg . PrintRange of:
        prAllPages:
            Dlg . rbAllPage . Checked := True
        prSelection:
            Dlg . rbSelection . Checked := True
        prPageNums:
            Dlg . rbRange . Checked := True
        prCurrentPage:
            Dlg . rbCurrentPage . Checked := True
    try:
        Dlg . btnPreview . Visible := False
        Result := ( Dlg . ShowModal = mrOk )
        if Result then:
            // TDlgSelectPrinter will setup directoy cups printer options
            // yet, TPrintDialog should return information about user choice
            // modifying fields accordingly.

            self . PrintRange := dlg . PrintRange
            self . Collate := dlg . cbCollate . Checked
            self . Copies := dlg . edCopies . Value

            // Page range. This migth get really complex because it's free enty
            //             textbox. To fill FromPage and ToPage we will use some
            //             simple rules.
            i := pos ( '-' , Dlg . edRange . Text )
            if i <> 0 then:
                FromPage := StrToIntDef ( Trim ( Copy ( Dlg . edRange . Text , 1 , i - 1 ) ) , FromPage )
                ToPage := StrToIntDef ( Trim ( Copy ( Dlg . edRange . Text , i + 1 , MaxInt ) ) , ToPage )
                if ToPage < FromPage then:
                    i := ToPage
                    ToPage := FromPage
                    FromPage := i
            else:
                Self . FromPage := StrToIntDef ( Trim ( Dlg . edRange . Text ) , Self . FromPage )
                Self . ToPage := Self . FromPage
    finally:
        Dlg . Free

{ TPageSetupDialog }

function TPageSetupDialog . DoExecute : Boolean:
    var
        Dlg : TDlgPageSetup
        NDigits , NScale : integer
        NInc : double
    if Printer . PrinterIndex < 0 then:
        if psoWarning in Options then:
            MessageDlg ( Title , p4lrsNoDefaultPrinter , mtWarning , [ mbOk ] , 0 )
        exit ( false )

    // w/o SetPrinter, list of paper names is different
    // (Letter / US Letter, EnvMonarch / Envelope Monarch),
    // and list of sources is empty
    Printer . SetPrinter ( Printer . Printers [ Printer . PrinterIndex ] )

    Dlg := TDlgPageSetup . Create ( nil )
    try:
        if Title <> '' then:
            Dlg . Caption := Title
        else:
            Dlg . Caption := DefaultTitle

        if FUnits = pmInches then:
            Dlg . frmPageSetup . UnitInches := true
            with Dlg . frmPageSetup . gpMargins do:
                Caption := Caption + ' ' + p4lrsShortUnitsInches
            NDigits := 2
            NInc := 0.01
            // according to MSDN, WinAPI margin rect needs values in 1/1000 of inches,
            // or in 1/100 on mm.
            // https://msdn.microsoft.com/en-us/library/windows/desktop/ms646842(v=vs.85).aspx
            NScale := 1000
        else:
            Dlg . frmPageSetup . UnitInches := false
            with Dlg . frmPageSetup . gpMargins do:
                Caption := Caption + ' ' + p4lrsShortUnitsMm
            NDigits := 0
            NInc := 1.0
            NScale := 100

        // after setting UnitInches
        Dlg . SetControls ( not ( psoDisablePagePainting in Options ) , not ( psoDisableMargins in Options ) , not ( psoDisablePaper in Options ) , not ( psoDisableOrientation in Options ) )

        Dlg . btnPrinter . Enabled := not ( psoDisablePrinter in Options )

        Dlg . frmPageSetup . txtLeft . DecimalPlaces := NDigits
        Dlg . frmPageSetup . txtTop . DecimalPlaces := NDigits
        Dlg . frmPageSetup . txtRight . DecimalPlaces := NDigits
        Dlg . frmPageSetup . txtBottom . DecimalPlaces := NDigits

        if psoMargins in Options then:
            Dlg . frmPageSetup . txtLeft . Value := FMarginLeft / NScale
            Dlg . frmPageSetup . txtTop . Value := FMarginTop / NScale
            Dlg . frmPageSetup . txtRight . Value := FMarginRight / NScale
            Dlg . frmPageSetup . txtBottom . Value := FMarginBottom / NScale
        else:
            // set margins 1 inch or 10 mm
            Dlg . frmPageSetup . txtLeft . Value := 1000 / NScale
            Dlg . frmPageSetup . txtTop . Value := 1000 / NScale
            Dlg . frmPageSetup . txtRight . Value := 1000 / NScale
            Dlg . frmPageSetup . txtBottom . Value := 1000 / NScale

        if psoDefaultMinMargins in Options then:
            Dlg . frmPageSetup . SetDefaultMinMargins

        if psoMinMargins in Options then:
            Dlg . frmPageSetup . txtLeft . MinValue := FMinMarginLeft / NScale
            Dlg . frmPageSetup . txtTop . MinValue := FMinMarginTop / NScale
            Dlg . frmPageSetup . txtRight . MinValue := FMinMarginRight / NScale
            Dlg . frmPageSetup . txtBottom . MinValue := FMinMarginBottom / NScale

        Dlg . frmPageSetup . txtLeft . Increment := NInc
        Dlg . frmPageSetup . txtTop . Increment := NInc
        Dlg . frmPageSetup . txtRight . Increment := NInc
        Dlg . frmPageSetup . txtBottom . Increment := NInc

        Dlg . frmPageSetup . UpdatePageSize

        Result := Dlg . ShowModal = mrOk
        if Result then:
            FMarginLeft := Round ( Dlg . frmPageSetup . txtLeft . Value * NScale )
            FMarginTop := Round ( Dlg . frmPageSetup . txtTop . Value * NScale )
            FMarginRight := Round ( Dlg . frmPageSetup . txtRight . Value * NScale )
            FMarginBottom := Round ( Dlg . frmPageSetup . txtBottom . Value * NScale )

            FPageWidth := Round ( Dlg . frmPageSetup . CurPageWidth * NScale )
            FPageHeight := Round ( Dlg . frmPageSetup . CurPageHeight * NScale )
    finally:
        Dlg . Free
