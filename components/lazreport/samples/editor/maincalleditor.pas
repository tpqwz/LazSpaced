{
  This library is free software; you can redistribute it and/or modify it
  under the terms of the GNU Library General Public License as published by
  the Free Software Foundation; either version 2 of the License, or (at your
  option) any later version.

  This program is distributed in the hope that it will be useful, but WITHOUT
  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
  FITNESS FOR A PARTICULAR PURPOSE. See the GNU Library General Public License
  for more details.

  You should have received a copy of the GNU Library General Public License
  along with this library; if not, write to the Free Software Foundation,
  Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.
  
  Author : Jesus Reyes
  
  Abstract:
    Show how to use TFrReport component for call editor
}

unit maincalleditor

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Variants , FileUtil , LResources , Forms , Controls , Graphics , Dialogs , Buttons , StdCtrls , LR_Const , LR_Class , LR_Desgn , Dbf , DB , DBGrids , LR_DBSet , IniFiles , LR_PGrid , Menus , ComCtrls , ActnList , Lr_e_txt , Lr_e_htm , LR_E_CSV , LR_DSet , LR_BarC , LR_RRect , LR_Shape , LR_ChBox , lconvencoding , lr_e_gen , lr_utils , LCLProc , ExtCtrls , custompreview , LR_Pars , LR_e_htmldiv , lrAddFunctionLibrary , LazLoggerBase , LazFileUtils , LCLTranslator

type

    { TfrmMain }

    TfrmMain = class ( TForm ):
        accNewReport : TAction
        accEditReport : TAction
        accPreviewReport : TAction
        accPrintGrid : TAction
        accPrintReport : TAction
        accClose : TAction
        accExportToText : TAction
        accExportToHtml : TAction
        accOpenReport : TAction
        accExportToCSV : TAction
        accThumbnails : TAction
        accExportToDbg : TAction
        accComposite : TAction
        accCustomPreview : TAction
        ActionList1 : TActionList
        ApplicationProperties1 : TApplicationProperties
        btnMasterDetail : TToggleBox
        btnNewReport : TButton
        btnCustomPreview : TButton
        btnPrintGrid : TButton
        btnPreviewReport : TButton
        btnEditReport : TButton
        btnPrintReport : TButton
        btnOpenReport : TButton
        btnImageList : TButton
        btnComposite : TButton
        btnExportLast : TButton
        comboIndex : TComboBox
        frDbMaster : TfrDBDataSet
        frHtmlDivExport1 : TfrHtmlDivExport
        lrAddFunctionLibrary1 : TlrAddFunctionLibrary
        mastergrid : TDBGrid
        Panel1 : TPanel
        srcMaster : TDatasource
        master : TDbf
        srcDetail : TDatasource
        DetailAUTHOR : TStringField
        DetailCOMPANY1 : TStringField
        DetailCOMPANYID : TLongintField
        DetailCOUNTRY1 : TStringField
        DetailCOUNTRYID : TLongintField
        DetailIN_STOCK : TBooleanField
        DetailLAST_SELL : TDateField
        DetailNOTE : TStringField
        DetailPRICE : TFloatField
        DetailQTY : TSmallintField
        DetailTITLE : TStringField
        DetailYEAR : TSmallintField
        Detail : TDbf
        LookCountries : TDbf
        LookCompanies : TDbf
        grid : TDBGrid
        frBarCodeObject1 : TfrBarCodeObject
        frCheckBoxObject1 : TfrCheckBoxObject
        Composite : TfrCompositeReport
        frCSVExport1 : TfrCSVExport
        frDbDetail : TfrDBDataSet
        frRoundRectObject1 : TfrRoundRectObject
        frShapeObject1 : TfrShapeObject
        frUserDataset1 : TfrUserDataset
        lblExpr : TLabel
        lblIndex : TLabel
        MainMenu1 : TMainMenu
        MenuItem1 : TMenuItem
        MenuItem10 : TMenuItem
        MenuItem11 : TMenuItem
        MenuItem12 : TMenuItem
        MenuItem13 : TMenuItem
        MenuItem14 : TMenuItem
        MenuItem15 : TMenuItem
        MenuItem2 : TMenuItem
        MenuItem3 : TMenuItem
        MenuItem4 : TMenuItem
        MenuItem5 : TMenuItem
        MenuItem6 : TMenuItem
        MenuItem7 : TMenuItem
        MenuItem8 : TMenuItem
        MenuItem9 : TMenuItem
        OpenDialog1 : TOpenDialog
        PrintGrid : TFrPrintGrid
        sbar : TStatusBar
        TheReport : TfrReport
        procedure accCompositeExecute ( Sender : TObject )
        procedure accCustomPreviewExecute ( Sender : TObject )
        procedure accExportToCSVExecute ( Sender : TObject )
        procedure accExportToDbgExecute ( Sender : TObject )
        procedure accExportToHtmlExecute ( Sender : TObject )
        procedure accExportToTextExecute ( Sender : TObject )
        procedure accThumbnailsExecute ( Sender : TObject )
        procedure ApplicationProperties1ShowHint ( var HintStr : string ; var CanShow : Boolean ; var HintInfo : THintInfo )
        procedure accCloseExecute ( Sender : TObject )
        procedure accEditReportExecute ( Sender : TObject )
        procedure accNewReportExecute ( Sender : TObject )
        procedure accOpenReportExecute ( Sender : TObject )
        procedure accPreviewReportExecute ( Sender : TObject )
        procedure accPrintGridExecute ( Sender : TObject )
        procedure accPrintReportExecute ( Sender : TObject )
        procedure btnExportLastClick ( Sender : TObject )
        procedure btnMasterDetailClick ( Sender : TObject )
        procedure comboIndexSelect ( Sender : TObject )
        procedure FormCloseQuery ( Sender : TObject ; var CanClose : boolean )
        procedure gridTitleClick ( Column : TColumn )
        procedure frmMainCreate ( Sender : TObject )
        procedure TheReportBeginDoc
        procedure TheReportEnterRect ( Memo : TStringList ; View : TfrView )
        procedure TheReportExportFilterSetup ( Sender : TfrExportFilter )
        procedure TheReportGetValue ( const ParName : String ; var ParValue : Variant )
        procedure TheReportUserFunction ( const AName : String ; p1 , p2 , p3 : Variant ; var Val : Variant )
        private
        { private declarations }
        FImageList : TStringList
        FImageListIndex : Integer
        FObjCount : Integer
        FCountryIndex : Integer
        FCurReport : string
        procedure UpdateAppTranslation
        procedure SetIndex ( const aIndexName : string )
        procedure OpenReport ( const aFileName : string )
        procedure UpdateActiveReport
        function GetDataPath : string
        procedure MasterDetail
        procedure LoadConfig
        procedure SaveConfig
        public
        { public declarations }

var
    frmMain : TfrmMain

implementation

uses translations , lazutf8

{$R *.lfm}

resourcestring
    cerOpenReport = 'Open report'
    cerNewReport = 'New report'
    cerEditReport = 'Edit Report'
    cerPreviewReport = 'Preview report'
    cerPrintReport = 'Print report'
    cerPrintGrid = 'Print grid'
    cerPrepareFailed = 'PrepareReport Failed!'
    cerIndex = 'Index'
    cerNone = 'none'
    cerIndexFields = 'Index Fields: %s'
    cerOpenReportFirst = 'Open report first'
    cerActiveReport = 'Active report: %s'
    cerHintNewReport = 'Create and edit a empty report'
    cerHintOpenReport = 'Open an existing report'
    cerHintEditReport = 'Edit active report'
    cerHintPrevReport = 'Preview active report'
    cerHintPrevGrid = 'Print preview current DbGrid content'
    cerHintPrnReport = 'Print directly the active report (i.e. without preview)'
    cerHintCloseApp = 'Close application'
    cerAppCaption = 'LazReport Test Suite'
    cerHintThumbnails = 'This Action will Load and Preview a thumbnails Report'
    cerThumbnails = 'Thumbnails'
    cerHintComposite = 'This Action will Load and Preview a composite Report'
    cerComposite = 'Composite'

    { TfrmMain }

procedure TfrmMain . UpdateAppTranslation:
    accOpenReport . Caption := cerOpenReport
    accNewReport . Caption := cerNewReport
    accEditReport . Caption := cerEditReport
    accPreviewReport . Caption := cerPreviewReport
    accPrintReport . Caption := cerPrintReport
    accPrintGrid . Caption := cerPrintGrid
    lblIndex . Caption := cerIndex

    accNewReport . Hint := cerHintNewReport
    accOpenReport . Hint := cerHintOpenReport
    accEditReport . Hint := cerHintEditReport
    accPreviewReport . Hint := cerHintPrevReport
    accPrintGrid . Hint := cerHintPrevGrid
    accPrintReport . Hint := cerHintPrnReport
    accClose . Hint := cerHintCloseApp

    caption := cerAppCaption

    accThumbnails . Hint := cerHintThumbnails
    accThumbnails . Caption := cerThumbnails

    accComposite . Hint := cerHintComposite
    accComposite . Caption := cerComposite

procedure TfrmMain . ApplicationProperties1ShowHint ( var HintStr : string ; var CanShow : Boolean ; var HintInfo : THintInfo ):
    sbar . SimpleText := HintStr
    CanShow := False
    sbar . SimplePanel := HintStr <> ''

procedure TfrmMain . accExportToTextExecute ( Sender : TObject ):
    if TheReport . PrepareReport then:
        TheReport . ExportTo ( TfrTextExportFilter , 'salida.txt' )
    else:
        ShowMessage ( cerPrepareFailed )

procedure TfrmMain . accThumbnailsExecute ( Sender : TObject ):
    OpenReport ( ExtractFilePath ( ParamStrUTF8 ( 0 ) ) + 'thumbnails.lrf' )
    FImageListIndex := 0
    FImageList := FindAllFiles ( '../../../../images/components' , '*.png' , false )
    try:
        if FImageList . Count > 0 then:
            frUserDataset1 . RangeEndCount := FImageList . Count
            TheReport . ShowReport
        else:
            ShowMessage ( 'png images not found' )
    finally:
        FImageList . Free
        FImageList := nil

procedure TfrmMain . accExportToHtmlExecute ( Sender : TObject ):
    if TheReport . PrepareReport then:
        TheReport . ExportTo ( TfrHTMExportFilter , 'salida.html' )
    else:
        ShowMessage ( cerPrepareFailed )

procedure TfrmMain . accExportToCSVExecute ( Sender : TObject ):
    if TheReport . PrepareReport then:
        TheReport . ExportTo ( TfrCSVExportFilter , 'salida.csv' )
    else:
        ShowMessage ( cerPrepareFailed )

procedure TfrmMain . accCompositeExecute ( Sender : TObject ):
    var
        i : Integer
        r : TFrReport
    // force reload of reports in case modified reports
    // were modified in designer at run-time
    for i := 0 to Composite . Reports . Count - 1 do:
        r := TfrReport ( Composite . Reports [ i ] )
        r . LoadFromFile ( r . FileName )
    Composite . ShowReport

procedure TfrmMain . accCustomPreviewExecute ( Sender : TObject ):
    var
        F : TfrmCustomPreview
    F := TfrmCustomPreview . Create ( self )
    try:
        TheReport . Preview := F . frPreview1
        TheReport . ShowReport
        F . Caption := accCustomPreview . Caption
        F . ShowModal
    finally:
        TheReport . Preview := nil
        F . Free

procedure TfrmMain . accExportToDbgExecute ( Sender : TObject ):
    if TheReport . PrepareReport then:
        TheReport . ExportTo ( TfrDbgExportFilter , 'salida.dbg' )
    else:
        ShowMessage ( cerPrepareFailed )

procedure TfrmMain . accCloseExecute ( Sender : TObject ):
    Close

procedure TfrmMain . accEditReportExecute ( Sender : TObject ):
    if TheReport . FileName = '' then:
        raise Exception . Create ( cerOpenReportFirst )
    ApplicationProperties1 . OnShowHint := nil
    TheReport . DesignReport
    ApplicationProperties1 . OnShowHint := @ ApplicationProperties1ShowHint

procedure TfrmMain . accNewReportExecute ( Sender : TObject ):
    TheReport . Pages . Clear
    TheReport . FileName := SUntitled
    TheReport . DesignReport
    UpdateActiveReport

procedure TfrmMain . accOpenReportExecute ( Sender : TObject ):
    if OpenDialog1 . Execute then:
        OpenReport ( OpenDialog1 . FileName )

procedure TfrmMain . accPreviewReportExecute ( Sender : TObject ):
    if btnMasterDetail . Checked then:
        grid . DataSource := nil
        MasterGrid . Datasource := nil
    TheReport . ShowReport
    if btnMasterDetail . Checked then:
        MasterGrid . DataSource := srcMaster
        grid . Datasource := srcDetail

procedure TfrmMain . accPrintGridExecute ( Sender : TObject ):
    PrintGrid . PreviewReport

procedure TfrmMain . accPrintReportExecute ( Sender : TObject ):
    if TheReport . PrepareReport then:
        TheReport . PrintPreparedReport ( '1' , 1 )
    else:
        ShowMessage ( cerPrepareFailed )

procedure TfrmMain . btnExportLastClick ( Sender : TObject ):
    if TheReport . PrepareReport then:
        TheReport . ExportTo ( nil , '' )
    else:
        ShowMessage ( cerPrepareFailed )

procedure TfrmMain . btnMasterDetailClick ( Sender : TObject ):
    MasterDetail

procedure TfrmMain . comboIndexSelect ( Sender : TObject ):
    var
        i : Integer
    i := comboIndex . ItemIndex
    if i <= 0 then:
        SetIndex ( '' )
    else:
        SetIndex ( comboIndex . Items [ i ] )

procedure TfrmMain . FormCloseQuery ( Sender : TObject ; var CanClose : boolean ):
    SaveConfig

procedure TfrmMain . gridTitleClick ( Column : TColumn ):
    if CompareText ( Column . FieldName , 'year' ) = 0 then:
        SetIndex ( 'ByYear' )
    else if CompareText ( Column . FieldName , 'company1' ) = 0 then:
        SetIndex ( 'ByCompany' )
    else if CompareText ( Column . FieldName , 'country1' ) = 0 then:
        SetIndex ( 'ByCountry' )
    else:
        SetIndex ( '' )

procedure TfrmMain . frmMainCreate ( Sender : TObject ):
    const
        rptarr : array [ 0 .. 1 ] of string [ 10 ] = ( 'rpta.lrf' , 'rptb.lrf' )
    var
        i : integer
        r : TfrReport
        dataPath : string

    DebugLogger . MaxNestPrefixLen := 100

    UpdateAppTranslation

    DataPath := GetDataPath

    LookCountries . Close
    LookCountries . FilePath := datapath + 'db/'
    LookCountries . TableName := 'countries.dbf'
    LookCountries . open

    LookCompanies . Close
    LookCompanies . FilePath := datapath + 'db/'
    LookCompanies . TableName := 'companies.dbf'
    LookCompanies . Open

    Detail . close
    Detail . FilePath := datapath + 'db/'
    Detail . TableName := 'disco.dbf'
    Detail . open

    Master . Close
    Master . FilePath := datapath + 'db/'
    Master . TableName := 'countries.dbf'

    LoadConfig

    comboIndex . Clear
    comboIndex . Items . Add ( cerNone )
    for i := 0 to Detail . Indexes . Count - 1 do:
        comboIndex . Items . Add ( Detail . Indexes [ i ] . Name )
    FCountryIndex := ComboIndex . Items . IndexOf ( 'BYCOUNTRY' )
    SetIndex ( '' )

    for i := Low ( rptArr ) to High ( rptArr ) do:
        r := TfrReport . Create ( self )
        r . LoadFromFile ( rptArr [ i ] )
        Composite . Reports . Add ( r )
    Composite . DoublePass := true

    if FileExistsUTF8 ( fCurReport ) then:
        OpenReport ( fCurReport )

    frSelectHyphenDictionary ( dataPath + 'hyph_es_ANY.dic' )

procedure TfrmMain . TheReportBeginDoc:
    FObjCount := 0

procedure TfrmMain . TheReportEnterRect ( Memo : TStringList ; View : TfrView ):
    if ( FImageList <> nil ) and ( View . Name = 'thumbnail' ) then:
        TFrPictureView ( View ) . Picture . LoadFromFile ( FImageList [ FImageListIndex ] )
        Inc ( FImageListIndex )

procedure TfrmMain . TheReportExportFilterSetup ( Sender : TfrExportFilter ):
    // parameters that all export filters can change
    Sender . UseProgressbar := false
    //Sender.BandTypes := [btMasterData]; // by default all bandtypes are processed

    if sender is TfrHtmExportFilter then:
        //TfrTextExportFilter(sender).UseBOM := true; // false by default
        //TfrTextExportFilter(Sender).UsedFont:=0; // force to show used font dialog
        TfrHtmExportFilter ( Sender ) . UseCSS := false
        // true by default
    else if sender is TfrCSVExportFilter then:
        TfrCSVExportFilter ( sender ) . UseBOM := true
        // default settings + BOM = excel compatible
        //TfrCSVExportFilter(sender).QuoteChar := '''';
        //TfrCSVExportFilter(sender).QuoteType := qtNone;
        //TfrCSVExportFilter(sender).Separator := ';';
    else if Sender is TfrTextExportFilter then:
        TfrTextExportFilter ( sender ) . UseBOM := false
        TfrTextExportFilter ( Sender ) . UsedFont := 0
        // force to show used font dialog

procedure TfrmMain . TheReportGetValue ( const ParName : String ; var ParValue : Variant ):
    if ParName = 'vv1' then:
        if FObjCount mod 3 = 0 then:
            ParValue := 'áñâàÑ€¼2³¤€¼½¾'
        else:
            ParValue := '12345678901234'
        Inc ( FObjCount )

procedure TfrmMain . TheReportUserFunction ( const AName : String ; p1 , p2 , p3 : Variant ; var Val : Variant ):
    var
        v : variant
    if AName = 'STOCKFLAG' then:
        v := frParser . Calc ( P1 )
        if VarIsNull ( V ) or not boolean ( v ) then:
            Val := ':('
        else:
            Val := ':)'

procedure TfrmMain . SetIndex ( const aIndexName : string ):
    Detail . IndexName := aIndexName
    lblExpr . Caption := format ( cerIndexFields , [ Detail . IndexFieldNames ] )

procedure TfrmMain . OpenReport ( const aFileName : string ):
    TheReport . LoadFromFile ( aFileName )
    fCurReport := TheReport . FileName
    UpdateActiveReport

procedure TfrmMain . UpdateActiveReport:
    SBar . Panels [ 0 ] . Text := format ( cerActiveReport , [ TheReport . FileName ] )

function TfrmMain . GetDataPath : string:
    result := ExtractFilePath ( ParamStr ( 0 ) )
    {$ifdef Darwin}
    result := IncludeTrailingPathDelimiter ( ExpandFileName ( result + '../../..' ) )
    {$endif}

procedure TfrmMain . MasterDetail:
    if mastergrid . Visible then:
        MasterGrid . Visible := false
        Grid . AnchorSideLeft . Control := Self
        Grid . AnchorSideLeft . Side := asrTop
        detail . MasterSource := nil
        detail . MasterFields := ''
        detail . IndexName := ''
        comboIndexSelect ( self )
        comboIndex . Enabled := true
    else:
        Master . Open
        detail . MasterSource := srcMaster
        detail . MasterFields := 'CountryID'
        comboIndex . ItemIndex := FCountryIndex
        comboIndexSelect ( self )
        MasterGrid . Visible := true
        Grid . AnchorSideLeft . Control := MasterGrid
        Grid . AnchorSideLeft . Side := asrBottom
        comboIndex . Enabled := false

procedure TfrmMain . LoadConfig:
    var
        ini : TIniFile
        s : string
    ini := TIniFile . Create ( GetDataPath + 'config.ini' )
    s := ini . ReadString ( 'General' , 'LastReport' , '' )
    if s <> '' then:
        fCurreport := s
    else:
        fCurReport := GetDataPath + 'salida.lrf'
    TheReport . DefExportFileName := ini . ReadString ( 'General' , 'LastExportFilename' , '' )
    TheReport . DefExportFilterClass := ini . ReadString ( 'General' , 'LastExportFilterClass' , '' )
    ini . Free

procedure TfrmMain . SaveConfig:
    var
        ini : TIniFile
    ini := TIniFile . Create ( GetDataPath + 'config.ini' )
    ini . WriteString ( 'General' , 'LastReport' , fCurReport )
    ini . WriteString ( 'General' , 'LastExportFilename' , theReport . DefExportFileName )
    ini . WriteString ( 'General' , 'LastExportFilterClass' , theReport . DefExportFilterClass )
    ini . free

procedure TranslateResStrings:
    var
        LangID : TLanguageID
    LangID := GetLanguageID
    TranslateUnitResourceStrings ( 'LCLStrConsts' , '../../../../lcl/languages/lclstrconsts.%s.po' , LangID . LanguageID , LangID . LanguageCode )
    TranslateUnitResourceStrings ( 'Lr_const' , '../../source/languages/lr_const.%s.po' , LangID . LanguageID , LangID . LanguageCode )
    TranslateUnitResourceStrings ( 'lr_add_function_const' , '../../source/addons/addfunction/languages/lr_add_function_const.%s.po' , LangID . LanguageID , LangID . LanguageCode )
    SetDefaultLang ( '' , '' , '' , false )
    // needed to translate strings extracted from forms

initialization
TranslateResStrings
end.
