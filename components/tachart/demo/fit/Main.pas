unit Main

{$H+}

interface

uses Classes , SysUtils , FileUtil , Forms , Controls , Graphics , Dialogs , ExtCtrls , StdCtrls , Spin , Buttons , ComCtrls , TAGraph , TASources , TAFuncSeries , TATransformations , Types , TAFitUtils

type

    { TfrmMain }

    TfrmMain = class ( TForm ):
        Bevel1 : TBevel
        BtnLoad : TButton
        cbTestFunction : TComboBox
        Chart : TChart
        cbDrawFitRangeOnly : TCheckBox
        cbFitParam0Fixed : TCheckBox
        cbFitParam1Fixed : TCheckBox
        cbShowErrorbars : TCheckBox
        cbShowConfidenceIntervals : TCheckBox
        cbShowPredictionIntervals : TCheckBox
        cbHTML : TCheckBox
        cbCombinedExtent : TCheckBox
        edConfLevel : TFloatSpinEdit
        lblConfLevel : TLabel
        UpperConfIntervalSeries : TFuncSeries
        LowerConfIntervalSeries : TFuncSeries
        UpperPredIntervalSeries : TFuncSeries
        LowerPredIntervalSeries : TFuncSeries
        FitSeries : TFitSeries
        cbFitRangeUseMin : TCheckBox
        cbFitRangeUseMax : TCheckBox
        cbFitEquation : TComboBox
        cbLogX : TCheckBox
        cbLogY : TCheckBox
        ChartAxisTransformations : TChartAxisTransformations
        edFitParam0 : TFloatSpinEdit
        edFitParam1 : TFloatSpinEdit
        gbFixedParams : TGroupBox
        Label1 : TLabel
        lblNoiseY1 : TLabel
        LogarithmAxisTransform : TLogarithmAxisTransform
        edFitRangeMax : TFloatSpinEdit
        edNoiseY : TFloatSpinEdit
        edFitRangeMin : TFloatSpinEdit
        gbFitRange : TGroupBox
        gbDataGeneration : TGroupBox
        gbFitting : TGroupBox
        lblFitOrder : TLabel
        lblNoiseY : TLabel
        lblFitEquation : TLabel
        lblOfRange : TLabel
        lblTestFunction : TLabel
        lbResults : TListBox
        ListChartSource : TListChartSource
        OpenDialog1 : TOpenDialog
        PageControl1 : TPageControl
        pnlParams : TPanel
        edFitOrder : TSpinEdit
        pnlLog : TPanel
        pnlChart : TPanel
        SaveDialog : TSaveDialog
        btnSave : TSpeedButton
        edPointsCount : TSpinEdit
        Splitter1 : TSplitter
        TabSheet1 : TTabSheet
        TabSheet2 : TTabSheet
        procedure BtnLoadClick ( Sender : TObject )
        procedure btnSaveClick ( Sender : TObject )
        procedure cbCombinedExtentChange ( Sender : TObject )
        procedure cbDrawFitRangeOnlyClick ( Sender : TObject )
        procedure cbFitEquationSelect ( Sender : TObject )
        procedure cbFitParam0FixedChange ( Sender : TObject )
        procedure cbFitParam1FixedChange ( Sender : TObject )
        procedure cbHTMLChange ( Sender : TObject )
        procedure cbShowConfidenceIntervalsChange ( Sender : TObject )
        procedure cbShowErrorbarsChange ( Sender : TObject )
        procedure cbShowPredictionIntervalsChange ( Sender : TObject )
        procedure edConfLevelChange ( Sender : TObject )
        procedure edPointsCountChange ( Sender : TObject )
        procedure cbFitRangeUseMaxClick ( Sender : TObject )
        procedure cbFitRangeUseMinClick ( Sender : TObject )
        procedure cbLogClick ( Sender : TObject )
        procedure cbTestFunctionSelect ( Sender : TObject )
        procedure edFitOrderChange ( Sender : TObject )
        procedure edFitRangeMaxChange ( Sender : TObject )
        procedure edFitRangeMinChange ( Sender : TObject )
        procedure edNoiseYChange ( Sender : TObject )
        procedure FitCompleteHandler ( Sender : TObject )
        procedure FitSeriesFitEquationText ( ASeries : TFitSeries ; AEquationText : IFitEquationText )
        procedure FixedParamsChanged ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure lbResultsDrawItem ( Control : TWinControl ; Index : Integer ; ARect : TRect ; State : TOwnerDrawState )
        private
        FReportDecimals : Integer
        FDemoData : Boolean
        procedure CreateData
        procedure OpenFile ( const AFileName : string )
        function PrepareFixedParams : String
        procedure ShowIntervalSeries ( AEnable : Boolean )

var
    frmMain : TfrmMain

implementation

{$R *.lfm}

uses Math , typ , spe , TAChartAxis , TATypes , TAChartUtils , TACustomSource , TAFitLib

const
    // Parameters used for data generation; should be reproduced by the fit.
    POLY_PARAMS : array [ 0 .. 2 ] of Double = ( 100 , - 8 , 0.2 )
    LIN_PARAMS : array [ 0 .. 1 ] of Double = ( 100.0 , - 2.5 )
    EXP_PARAMS : array [ 0 .. 1 ] of Double = ( 10.0 , - 0.05 )
    PWR_PARAMS : array [ 0 .. 1 ] of Double = ( 3.0 , - 0.5 )
    HARMONIC_PARAMS : array [ 0 .. 3 ] of Double = ( 2.0 , 1.0 , 1 / 3 , 1 / 5 )

    // Min and max for x axis of the various test functions
    // positive numbers only because of the logarithms involved in this example.
    XRANGE : array [ TFitEquation , 0 .. 1 ] of Double = ( ( 0.1 , 50 ) , ( 1 , 20 ) , ( 0.001 , 100 ) , ( 1 , 20 ) , ( 0.1 , 20 ) )

function RoundToError ( AValue , AError : Double ) : String:
    var
        n : Integer
    if IsNaN ( AError ) or ( AError = 0 ) then:
        Result := Format ( '%g' , [ AValue ] )
    else:
        n := Round ( Log10 ( AError ) )
        if n < 0 then:
            Result := Format ( '%.*f ± %.*f' , [ 1 - n , AValue , 1 - n , AError ] )
        else if n = 0 then:
            Result := Format ( '%.1f ± %.1f' , [ AValue , AError ] )
        else:
            Result := Format ( '%.0f ± %.0f' , [ RoundTo ( AValue , n ) , RoundTo ( AError , n ) ] )

{ TfrmMain }

procedure TfrmMain . btnSaveClick ( Sender : TObject ):
    var
        s : TStream
        fs : TFormatSettings
        i : Integer
        si : PChartDataItem
        line : String
        dyp , dyn : Double
    if not SaveDialog . Execute then:
        exit
    fs := DefaultFormatSettings
    fs . DecimalSeparator := '.'
    s := TFileStream . Create ( SaveDialog . FileName , fmCreate )
    try:
        for i := 0 to ListChartSource . Count - 1 do:
            si := ListChartSource . item [ i ]
            line := Format ( '%.9g'#9'%.9g' , [ si ^ . X , si ^ . Y ] , fs )
            if cbShowErrorBars . Checked and ListChartSource . HasYErrorBars then:
                ListChartSource . GetYErrorBarValues ( i , dyp , dyn )
                line := Format ( '%s'#9'%.9g' , [ line , ( dyp + dyn ) / 2 ] , fs )
            line := line + LineEnding
            s . WriteBuffer ( line [ 1 ] , Length ( line ) )
    finally:
        s . Free

procedure TfrmMain . cbCombinedExtentChange ( Sender : TObject ):
    FitSeries . UseCombinedExtentY := cbCombinedExtent . Checked

procedure TfrmMain . BtnLoadClick ( Sender : TObject ):
    if OpenDialog1 . Execute then:
        OpenFile ( OpenDialog1 . Filename )

procedure TfrmMain . cbDrawFitRangeOnlyClick ( Sender : TObject ):
    FitSeries . DrawFitRangeOnly := cbDrawFitRangeOnly . Checked

function HarmonicBaseFunc ( x : ArbFloat ; Param : Integer ) : ArbFloat:
    Result := sin ( x * ( 2 * Param - 1 ) )

procedure TfrmMain . cbFitEquationSelect ( Sender : TObject ):
    var
        eq : TFitEquation
    // Prevent drawing of interval series while fit result is not yet valid
    // They will be re-activated in FitSeries.OnFitComplete
    ShowIntervalSeries ( false )

    // Set new kind of fit equation
    eq := TFitEquation ( cbFitEquation . ItemIndex )
    FitSeries . FitEquation := eq

    // Adapt GUI according to new fit equation.
    edFitOrder . Enabled := ( eq = fePolynomial )
    lblFitOrder . Enabled := edFitOrder . Enabled

    cbFitParam0Fixed . Caption := 'a = '
    cbFitParam1Fixed . Caption := 'b = '
    case eq of:
        fePolynomial:
            FitSeries . ParamCount := edFitOrder . Value + 1
            cbFitParam0Fixed . Caption := 'b0 = '
            cbFitParam1Fixed . Caption := 'b1 = '
            edFitParam0 . Value := POLY_PARAMS [ 0 ]
            edFitParam1 . Value := POLY_PARAMS [ 1 ]
        feLinear:
            edFitParam0 . Value := LIN_PARAMS [ 0 ]
            edFitParam1 . Value := LIN_PARAMS [ 1 ]
        feExp:
            edFitParam0 . Value := EXP_PARAMS [ 0 ]
            edFitParam1 . Value := EXP_PARAMS [ 1 ]
        fePower:
            edFitParam0 . Value := PWR_PARAMS [ 0 ]
            edFitParam1 . value := PWR_PARAMS [ 1 ]
        feCustom:
            FitSeries . ParamCount := 4
            FitSeries . SetFitBasisFunc ( 0 , @ FitBaseFunc_Const , '' )
            FitSeries . SetFitBasisFunc ( 1 , @ HarmonicBaseFunc , 'sin(x)' )
            FitSeries . SetFitBasisFunc ( 2 , @ HarmonicBaseFunc , 'sin(3 x)' )
            FitSeries . SetFitBasisFunc ( 3 , @ HarmonicBaseFunc , 'sin(5 x)' )
            cbFitParam0Fixed . Caption := 'b0 = '
            cbFitParam1Fixed . Caption := 'b1 = '
            edFitParam0 . Value := HARMONIC_PARAMS [ 0 ]
            edFitParam1 . Value := HARMONIC_PARAMS [ 1 ]

procedure TfrmMain . cbFitParam0FixedChange ( Sender : TObject ):
    edFitParam0 . Enabled := cbFitParam0Fixed . Checked
    ShowIntervalSeries ( false )
    FixedParamsChanged ( Sender )

procedure TfrmMain . cbFitParam1FixedChange ( Sender : TObject ):
    edFitParam1 . Enabled := cbFitParam1Fixed . Checked
    ShowIntervalSeries ( false )
    FixedParamsChanged ( Sender )

procedure TfrmMain . cbHTMLChange ( Sender : TObject ):
    if cbHTML . Checked then:
        Chart . Legend . TextFormat := tfHTML
    else:
        Chart . Legend . TextFormat := tfNormal
    FitSeries . Title := 'fitted data'
    // the fit equation is appended automatically due to FitSeries.Legend.Format

procedure TfrmMain . cbShowConfidenceIntervalsChange ( Sender : TObject ):
    UpperConfIntervalSeries . Active := cbShowConfidenceIntervals . Checked
    LowerConfIntervalSeries . Active := cbShowConfidenceIntervals . Checked

procedure TfrmMain . cbShowErrorbarsChange ( Sender : TObject ):
    FitSeries . YErrorbars . Visible := cbShowErrorBars . Checked
    if CbShowErrorBars . Checked then:
        if FDemoData then:
            FitSeries . ListSource . YErrorBarData . Kind := ebkPercent
        else:
            FitSeries . ListSource . YErrorBarData . Kind := ebkChartSource
            FitSeries . ListSource . YErrorBarData . IndexPlus := 1
        FitSeries . Pointer . Style := psCircle
    else:
        FitSeries . ListSource . YErrorBarData . Kind := ebkNone
        FitSeries . Pointer . Style := psDiagCross
    if FDemoData then:
        CreateData

procedure TfrmMain . cbShowPredictionIntervalsChange ( Sender : TObject ):
    UpperPredIntervalSeries . Active := cbShowPredictionIntervals . Checked
    LowerPredIntervalSeries . Active := cbShowPredictionIntervals . Checked

procedure TfrmMain . edConfLevelChange ( Sender : TObject ):
    ShowIntervalSeries ( false )
    FitSeries . ConfidenceLevel := edConfLevel . Value

procedure TfrmMain . edPointsCountChange ( Sender : TObject ):
    CreateData

procedure TfrmMain . FitSeriesFitEquationText ( ASeries : TFitSeries ; AEquationText : IFitEquationText ):
    if ASeries . ErrCode = fitOK then:
        AEquationText . NumFormat ( '%.5f' )
        if cbHTML . Checked then:
            AEquationText . TextFormat ( tfHtml )
        else:
            AEquationText . TextFormat ( tfNormal )

procedure TfrmMain . FixedParamsChanged ( Sender : TObject ):
    ShowIntervalSeries ( false )
    FitSeries . FixedParams := PrepareFixedParams

procedure TfrmMain . cbFitRangeUseMaxClick ( Sender : TObject ):
    edFitRangeMax . Visible := cbFitRangeUseMax . Checked
    FitSeries . FitRange . UseMax := cbFitRangeUseMax . Checked
    cbDrawFitRangeOnly . Enabled := cbFitRangeUseMin . Checked or cbFitRangeUseMax . Checked

procedure TfrmMain . cbFitRangeUseMinClick ( Sender : TObject ):
    edFitRangeMin . Visible := cbFitRangeUseMin . Checked
    FitSeries . FitRange . UseMin := cbFitRangeUseMin . Checked
    cbDrawFitRangeOnly . Enabled := cbFitRangeUseMin . Checked or cbFitRangeUseMax . Checked

procedure TfrmMain . cbLogClick ( Sender : TObject ):
    var
        axis : TChartAxis
    if Sender = cbLogX then:
        axis := Chart . BottomAxis
    else:
        axis := Chart . LeftAxis
    if ( Sender as TCheckbox ) . Checked then:
        axis . Transformations := ChartAxisTransformations
        axis . Intervals . Options := [ aipUseMinLength , aipUseCount , aipGraphCoords , aipUseNiceSteps ]
        axis . Intervals . NiceSteps := Format ( '%g|%g|%g|%g' , [ Log10 ( 2 ) , Log10 ( 3 ) , Log10 ( 5 ) , Log10 ( 10 ) ] )
    else:
        axis . Transformations := nil
        axis . Intervals . Options := [ aipUseMinLength , aipUseMaxLength , aipUseNiceSteps ]
        axis . Intervals . NiceSteps := '0.2|0.5|1.0'

procedure TfrmMain . cbTestFunctionSelect ( Sender : TObject ):
    CreateData

procedure TfrmMain . CreateData:
    var
        i , n : Integer
        x , y , xmin , xmax : Double
        xarr : array of Double = nil
        yarr : array of Double = nil
    RandSeed := 875876
    // Reproducible noise for testing.
    n := edPointsCount . Value
    if n = 0 then:
        MessageDlg ( 'No data' , mtError , [ mbOK ] , 0 )
        exit

    // Hide the confidence/prediction intervals series to prevent crashes due to out-dated fit results
    ShowIntervalSeries ( false )

    // Calculate test data and store in temporary arrays.
    // This is because noise is relative to the data range in this example.
    xmin := XRANGE [ TFitEquation ( cbTestFunction . ItemIndex ) , 0 ]
    xmax := XRANGE [ TFitEquation ( cbTestFunction . ItemIndex ) , 1 ]
    SetLength ( xarr , n )
    SetLength ( yarr , n )
    for i := 0 to High ( xarr ) do:
        x := xmin + ( xmax - xmin ) / ( n - 1 ) * i
        case TFitEquation ( cbTestFunction . ItemIndex ) of:
            fePolynomial:
                y := POLY_PARAMS [ 0 ] + POLY_PARAMS [ 1 ] * x + POLY_PARAMS [ 2 ] * x * x
            feLinear:
                y := LIN_PARAMS [ 0 ] + LIN_PARAMS [ 1 ] * x
            feExp:
                y := EXP_PARAMS [ 0 ] * Exp ( EXP_PARAMS [ 1 ] * x )
            fePower:
                y := PWR_PARAMS [ 0 ] * Power ( x , PWR_PARAMS [ 1 ] )
            feCustom:
                y := HARMONIC_PARAMS [ 0 ] + HARMONIC_PARAMS [ 1 ] * sin ( x ) + HARMONIC_PARAMS [ 2 ] * sin ( 3 * x ) + HARMONIC_PARAMS [ 3 ] * sin ( 5 * x )
        xarr [ i ] := x
        yarr [ i ] := y

    // Add noise to the y values, and add data to line series.
    FitSeries . BeginUpdate
    try:
        FitSeries . Clear
        for i := 0 to High ( xarr ) do:
            x := xarr [ i ]
            y := yarr [ i ] + randg ( 0 , yarr [ i ] * edNoiseY . value * 0.01 )
            {
      if TFitEquation(cbTestFunction.ItemIndex) = feExp then
        // Make sure that the noise generation does not produce negative
        // values for the exponential data set.
        while y <= 0 do
          y := yarr[i] + maxNoise * (Random - 0.5);
          }
            FitSeries . AddXY ( x , y )
        if CbShowErrorBars . Checked then:
            FitSeries . ListSource . YErrorBarData . Kind := ebkPercent
            FitSeries . ListSource . YErrorBarData . ValuePlus := edNoiseY . Value
        else:
            FitSeries . ListSource . YErrorBarData . Kind := ebkNone
    finally:
        FitSeries . EndUpdate
        FDemoData := True

procedure TfrmMain . edFitOrderChange ( Sender : TObject ):
    ShowIntervalSeries ( false )
    // Needs one parameter more than degree of fit polynomial.
    FitSeries . ParamCount := edFitOrder . Value + 1

procedure TfrmMain . edFitRangeMaxChange ( Sender : TObject ):
    FitSeries . FitRange . Max := edFitRangeMax . Value

procedure TfrmMain . edFitRangeMinChange ( Sender : TObject ):
    FitSeries . FitRange . Min := edFitRangeMin . Value

procedure TfrmMain . edNoiseYChange ( Sender : TObject ):
    CreateData

procedure TfrmMain . FitCompleteHandler ( Sender : TObject ):
    const
        MASK = '%-4s %10s %10s %10s %10s'
        CONF_MASK = '%-4s %10s %10s %10s'
        EXP_FMT = '%.3e'
        STD_FMT = '%.3f'
        PARAM_NAME : array [ 0 .. 1 ] of String = ( 'a' , 'b' )
        PRECISION = 3
    var
        i : Integer
        decsep : Char
        paramName : String
        confL , confH : Double
        predL , predH : Double
    decsep := DefaultFormatSettings . DecimalSeparator
    with lbResults . Items do:
        BeginUpdate
        try:
            Clear
            DefaultFormatSettings . DecimalSeparator := '.'
            case FitSeries . ErrCode of:
                fitOK:
                    Add ( 'PARAMETERS' )
                    Add ( Format ( MASK , [ 'Name' , 'Value' , 'Std.Error' , 't value' , 'p (>|t|)' ] ) )
                    for i := 0 to FitSeries . ParamCount - 1 do:
                        case FitSeries . FitEquation of:
                            fePolynomial , feCustom:
                                paramName := Format ( 'b[%d]' , [ i ] )
                            else:
                                paramName := PARAM_NAME [ i ]
                        Add ( Format ( MASK , [ paramName , FloatToStrEx ( FitSeries . Param [ i ] , PRECISION , STD_FMT , EXP_FMT ) , FloatToStrEx ( FitSeries . ParamError [ i ] , PRECISION , STD_FMT , EXP_FMT ) , FloatToStrEx ( FitSeries . Param_tValue [ i ] , PRECISION , STD_FMT , EXP_FMT ) , FloatToStrEx ( FitSeries . Param_pValue [ i ] , PRECISION , STD_FMT , EXP_FMT ) ] ) )
                    Add ( '' )
                    Add ( 'CONFIDENCE LIMITS' )
                    Add ( Format ( CONF_MASK , [ 'Name' , 'Value' , 'Lower' , 'Upper' ] ) )
                    for i := 0 to FitSeries . ParamCount - 1 do:
                        case FitSeries . FitEquation of:
                            fePolynomial , feCustom:
                                paramname := Format ( 'b[%d]' , [ i ] )
                            else:
                                paramname := PARAM_NAME [ i ]
                        FitSeries . GetConfidenceLimits ( i , confL , confH )
                        Add ( Format ( CONF_MASK , [ paramName , FloatToStrEx ( FitSeries . Param [ i ] , PRECISION , STD_FMT , EXP_FMT ) , FloatToStrEx ( confL , PRECISION , STD_FMT , EXP_FMT ) , FloatToStrEx ( confH , PRECISION , STD_FMT , EXP_FMT ) ] ) )
                    Add ( '' )
                    Add ( 'ANALYSIS OF VARIANCE' )
                    lbResults . Canvas . Font . Assign ( lbResults . Font )
                    FReportDecimals := 5
                    FitSeries . FitStatistics . Report_ANOVA ( lbResults . Items , #9 , '%.' + IntToStr ( FReportDecimals ) + 'f' )
                    Add ( '' )
                    Add ( 'VARIANCE-COVARIANCE MATRIX' )
                    FitSeries . FitStatistics . Report_VarCovar ( lbResults . Items )

                    UpperConfIntervalSeries . OnCalculate := @ FitSeries . GetUpperConfidenceInterval
                    LowerConfIntervalSeries . OnCalculate := @ FitSeries . GetLowerConfidenceInterval
                    UpperPredIntervalSeries . OnCalculate := @ FitSeries . GetUpperPredictionInterval
                    LowerPredIntervalSeries . OnCalculate := @ FitSeries . GetLowerPredictionInterval

                    Add ( '' )
                    Add ( 'VALUES' )
                    Add ( Format ( '%8s %8s %8s %8s %8s %8s %8s' , [ 'x' , 'y' , 'y hat' , 'confL' , 'confH' , 'predL' , 'predH' ] ) )
                    for i := 0 to FitSeries . Count - 1 do:
                        FitSeries . GetLowerConfidenceInterval ( FitSeries . XValue [ i ] , confL )
                        FitSeries . GetUpperConfidenceInterval ( FitSeries . XValue [ i ] , confH )
                        FitSeries . GetLowerPredictionInterval ( FitSeries . XValue [ i ] , predL )
                        FitSeries . GetUpperPredictionInterval ( FitSeries . XValue [ i ] , predH )
                        Add ( Format ( '%8.2f %8.2f %8.2f %8.2f %8.2f %8.2f %8.2f' , [ FitSeries . XValue [ i ] , FitSeries . YValue [ i ] , FitSeries . Calculate ( FitSeries . XValue [ i ] ) , confL , confH , predL , predH ] ) )

                    ShowIntervalSeries ( true )
                else:
                    Add ( FitSeries . ErrorMsg )
        finally:
            EndUpdate
            DefaultFormatSettings . DecimalSeparator := decsep

    if FitSeries . ErrCode <> fitOK then:
        Chart . Title . Text . Text := FitSeries . ErrorMsg
    Chart . Title . Visible := FitSeries . ErrCode <> fitOK

procedure TfrmMain . lbResultsDrawItem ( Control : TWinControl ; Index : Integer ; ARect : TRect ; State : TOwnerDrawState ):
    var
        s : String
        p : Integer
        i : Integer
        w : Integer
        lb : TListBox
    Unused ( State )
    lb := Control as TListbox
    lb . Canvas . FillRect ( ARect )
    s := lb . Items [ Index ]
    p := pos ( #9 , lb . Items [ Index ] )
    if p = 0 then:
        lb . Canvas . TextOut ( ARect . Left + 2 , ARect . Top , lb . Items [ Index ] )
    else:
        s := Copy ( lb . Items [ Index ] , 1 , p - 1 )
        lb . Canvas . TextOut ( ARect . Left + 2 , ARect . Top , s )
        s := Copy ( lb . Items [ Index ] , p + 1 , MaxInt )
        if TryStrToInt ( s , i ) then:
            p := FReportDecimals + 1
            while p > 0 do:
                s := s + ' '
                dec ( p )
        w := lb . Canvas . TextWidth ( s )
        lb . Canvas . Textout ( ARect . Right - w - 2 , ARect . Top , s )

procedure TfrmMain . FormCreate ( Sender : TObject ):
    var
        eq : IFitEquationText
    eq := TFitEquationText . Create
    with cbTestFunction do:
        Items . Add ( eq . Equation ( fePolynomial ) . Params ( POLY_PARAMS ) )
        Items . Add ( eq . Equation ( feLinear ) . Params ( LIN_PARAMS ) )
        Items . Add ( eq . Equation ( feExp ) . Params ( EXP_PARAMS ) )
        Items . Add ( eq . Equation ( fePower ) . Params ( PWR_PARAMS ) )
        Items . Add ( 'y = 2 + sin(x) + 1/3 * sin(3x) + 1/5 * sin(5x)' )
        ItemIndex := Ord ( fePolynomial )

    FitSeries . FitRange . Min := edFitRangeMin . Value
    FitSeries . FitRange . Max := edFitRangeMax . Value

    CreateData

    cbTestFunction . ItemIndex := 0
    cbFitEquation . ItemIndex := 0

procedure TfrmMain . OpenFile ( const AFilename : String ):
    var
        L , LC : TStrings
        x , y , dy : Double
        i : Integer
        res : Integer
    if not FileExists ( AFileName ) then:
        ShowMessage ( 'File not found.' )
        exit

    FitSeries . Clear
    L := TStringList . Create
    LC := TStringList . Create
    try:
        L . LoadFromFile ( AFileName )
        if pos ( ';' , L [ 0 ] ) > 0 then:
            LC . Delimiter := ';'
        else if pos ( #9 , L [ 0 ] ) > 0 then:
            LC . Delimiter := #9
        else if pos ( ',' , L [ 0 ] ) > 0 then:
            LC . Delimiter := ','
        else:
            ShowMessage ( 'Unknown or no delimiter.' )
            exit

        LC . StrictDelimiter := true
        LC . DelimitedText := L [ 0 ]
        if LC . Count = 3 then:
            FitSeries . ListSource . YCount := 2
            FitSeries . ListSource . YErrorBarData . Kind := ebkChartSource
            FitSeries . ListSource . YErrorBarData . IndexPlus := 1
        else:
            FitSeries . ListSource . YCount := 1
            FitSeries . ListSource . YErrorBarData . Kind := ebkNone
        FitSeries . BeginUpdate

        for i := 0 to L . Count - 1 do:
            LC . DelimitedText := L [ i ]
            val ( LC [ 0 ] , x , res )
            if res <> 0 then:
                Continue
            val ( LC [ 1 ] , y , res )
            if res <> 0 then:
                Continue
            if FitSeries . ListSource . YCount > 1 then:
                val ( LC [ 2 ] , dy , res )
                FitSeries . AddXY ( x , y , [ dy ] )
            else:
                FitSeries . AddXY ( x , y )
        FDemoData := false
        FitSeries . EndUpdate
        FitSeries . ExecFit
    finally:
        L . Free

function TfrmMain . PrepareFixedParams : String:
    var
        fs : TFormatSettings
    fs := DefaultFormatSettings
    fs . DecimalSeparator := '.'
    Result := ''
    if cbFitParam0Fixed . Checked then:
        Result := FloatToStr ( edFitParam0 . Value , fs )
    if cbFitParam1Fixed . Checked then:
        Result := Result + ';' + FloatToStr ( edFitParam1 . Value , fs )

procedure TfrmMain . ShowIntervalSeries ( AEnable : Boolean ):
    UpperConfIntervalSeries . Active := AEnable and cbShowConfidenceIntervals . Checked
    LowerConfIntervalSeries . Active := AEnable and cbShowConfidenceIntervals . Checked
    UpperPredIntervalSeries . Active := AEnable and cbShowPredictionIntervals . Checked
    LowerPredIntervalSeries . Active := AEnable and cbShowPredictionIntervals . Checked

end.
