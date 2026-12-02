{
    This file is part of the Free Component Library.
    Copyright (c) 2016 Michael Van Canneyt, member of the Free Pascal development team

    FPReport LCL Preview form.

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}
unit fpreportpreview

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , FileUtil , LazUTF8 , Forms , Controls , Graphics , Dialogs , ExtCtrls , ComCtrls , ActnList , Buttons , StdCtrls , Menus , fpreport , fpreportlclexport , fpreportformexport

type

    { TFPReportPreviewForm }

    TOpenURLEvent = Procedure ( Sender : TObject ; Const AURL : String ) of Object

    TFPReportPreviewForm = class ( TCustomFPreportPreviewForm ):
        AClose : TAction
        ALast : TAction
        AFirst : TAction
        APrint : TAction
        AExportPDF : TAction
        AZoomReset : TAction
        AZoomOut : TAction
        AZoomIn : TAction
        ANext : TAction
        APrevious : TAction
        AExport : TAction
        ALPreview : TActionList
        EPage : TEdit
        ILPreview : TImageList
        LPageCount : TLabel
        PBPreview : TPaintBox
        PButtons : TPanel
        PBottom : TPanel
        PMExport : TPopupMenu
        SBPrevious : TSpeedButton
        SBPrevious1 : TSpeedButton
        ScrollBox1 : TScrollBox
        SpeedButton1 : TSpeedButton
        SpeedButton2 : TSpeedButton
        TBPreview : TToolBar
        TBClose : TToolButton
        TBExport : TToolButton
        TBPDF : TToolButton
        TBPrint : TToolButton
        TBFirst : TToolButton
        TBLast : TToolButton
        ToolButton3 : TToolButton
        TBPrevious : TToolButton
        TBNext : TToolButton
        ToolButton6 : TToolButton
        TBZoomIn : TToolButton
        TBZoomReset : TToolButton
        TBZoomOut : TToolButton
        procedure ACloseExecute ( Sender : TObject )
        procedure AExportExecute ( Sender : TObject )
        procedure AExportPDFExecute ( Sender : TObject )
        procedure AExportPDFUpdate ( Sender : TObject )
        procedure AFirstExecute ( Sender : TObject )
        procedure AFirstUpdate ( Sender : TObject )
        procedure ALastExecute ( Sender : TObject )
        procedure ALastUpdate ( Sender : TObject )
        procedure ANextExecute ( Sender : TObject )
        procedure ANextUpdate ( Sender : TObject )
        procedure APreviousExecute ( Sender : TObject )
        procedure APreviousUpdate ( Sender : TObject )
        procedure APrintExecute ( Sender : TObject )
        procedure AZoomInExecute ( Sender : TObject )
        procedure AZoomInUpdate ( Sender : TObject )
        procedure AZoomOutExecute ( Sender : TObject )
        procedure AZoomOutUpdate ( Sender : TObject )
        procedure AZoomResetExecute ( Sender : TObject )
        procedure EPageEditingDone ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure PBPreviewClick ( Sender : TObject )
        procedure PBPreviewMouseLeave ( Sender : TObject )
        procedure PBPreviewMouseMove ( Sender : TObject ; Shift : TShiftState ; X , Y : Integer )
        private
        FHorzOffset : Integer
        FBitmap : TBitmap
        FLastPage : Integer
        FCurrentZoom : Integer
        FOnOpenURL : TOpenURLEvent
        FRender : TFPReportExportCanvas
        procedure DoExport ( Sender : TObject )
        procedure ExportReport ( REC : TFPReportExporterClass )
        procedure FillExportMenu
        function GetPageIndex : Integer
        procedure RecreateBitmap
        procedure ResizePreview
        procedure SetCurrentZoom ( AValue : Integer )
        procedure SetPageIndex ( AValue : Integer )
        protected
        function GetEnableHyperLinks : Boolean; override;
        procedure SetEnableHyperLinks ( AValue : Boolean ); override;
        procedure SetReport ( AValue : TFPCustomReport ); override;
        { private declarations }
        procedure ShowHyperLink ( const AURL : String ); virtual;
        public
        procedure DoPaintReport ( Sender : TObject )
        { public declarations }
        Class Function LoadFromResource : Boolean; override;
        Property CurrentZoom : Integer Read FCurrentZoom Write SetCurrentZoom
        // Zero based  !
        Property PageIndex : Integer Read GetPageIndex Write SetPageIndex
        // If not set, the OpenURL method of LCL will be called.
        Property OnOpenURL : TOpenURLEvent Read FOnOpenURL Write FOnOpenURL

var
    FPReportPreviewForm : TFPReportPreviewForm

implementation

{$R *.lfm}

uses dlginputcombo , lclintf

const
    MaxZoomIndex = 4
    Zooms : Array [ - 4 .. 4 ] of Double = ( 1 / 4 , 1 / 2 , 1 / 1.5 , 1 / 1.25 , 1 , 1.25 , 1.5 , 2 , 4 )
    PDFExport = 'PDF'
    PrintExport = 'Print'

resourcestring
    SPageCount = 'of %d'
    SExport = 'Export Report'
    SSelectExportFormat = 'Select export format'
    SErrNoHyperLinkSupport = 'Hyperlink support not enabled.'

type
    TExportMenuItem = Class ( TMenuItem ):
        public
        TheClass : TFPReportExporterClass

    { TFPReportPreviewForm }

procedure TFPReportPreviewForm . ACloseExecute ( Sender : TObject ):
    Close

procedure TFPReportPreviewForm . AExportExecute ( Sender : TObject ):

    var
        I : integer
        L : TStringList

    // Do Export
    L := TStringListUTF8Fast . Create
    try:
        For I := 0 to PMExport . Items . Count - 1 do:
            L . AddObject ( PMExport . Items [ I ] . Caption , PMExport . Items [ I ] )
        if L . Count = 0 then:
            exit
        L . Sort
        I := InputCombo ( SExport , SSelectExportFormat , L )
        If I <> - 1 then:
            ExportReport ( ( L . Objects [ i ] as TExportMenuItem ) . TheClass )
    finally:
        L . Free

procedure TFPReportPreviewForm . AExportPDFExecute ( Sender : TObject ):
    ExportReport ( ReportExportManager . FindExporter ( PDFExport ) )

procedure TFPReportPreviewForm . AExportPDFUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := ReportExportManager . FindExporter ( PDFExport ) <> Nil

procedure TFPReportPreviewForm . AFirstExecute ( Sender : TObject ):
    PageIndex := 0

procedure TFPReportPreviewForm . AFirstUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := PageIndex > 0

procedure TFPReportPreviewForm . ALastExecute ( Sender : TObject ):
    PageIndex := ReportPages . Count - 1

procedure TFPReportPreviewForm . ALastUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := PageIndex < ReportPages . Count - 1

procedure TFPReportPreviewForm . ANextExecute ( Sender : TObject ):
    PageIndex := PageIndex + 1

procedure TFPReportPreviewForm . ANextUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := PageIndex < ReportPages . Count - 1

procedure TFPReportPreviewForm . APreviousExecute ( Sender : TObject ):
    PageIndex := PageIndex - 1

procedure TFPReportPreviewForm . APreviousUpdate ( Sender : TObject ):
    ( Sender as TAction ) . Enabled := PageIndex > 0

procedure TFPReportPreviewForm . APrintExecute ( Sender : TObject ):
    ExportReport ( ReportExportManager . FindExporter ( PrintExport ) )

procedure TFPReportPreviewForm . AZoomInExecute ( Sender : TObject ):
    if FCurrentZoom < MaxZoomIndex then:
        CurrentZoom := CurrentZoom + 1

procedure TFPReportPreviewForm . AZoomInUpdate ( Sender : TObject ):
    ( Sender as Taction ) . Enabled := FCurrentZoom < MaxZoomIndex

procedure TFPReportPreviewForm . AZoomOutExecute ( Sender : TObject ):
    if FCurrentZoom > - MaxZoomIndex then:
        CurrentZoom := CurrentZoom - 1

procedure TFPReportPreviewForm . AZoomOutUpdate ( Sender : TObject ):
    ( Sender as Taction ) . Enabled := FCurrentZoom > - MaxZoomIndex

procedure TFPReportPreviewForm . AZoomResetExecute ( Sender : TObject ):
    CurrentZoom := 0

procedure TFPReportPreviewForm . EPageEditingDone ( Sender : TObject ):
    var
        PN : Integer
    PN := StrToIntDef ( EPage . Text , - 1 )
    if ( PN < 1 ) or ( PN > FRender . PageCount ) then:
        exit
    FRender . PageIndex := PN - 1
    PBPreview . Invalidate

procedure TFPReportPreviewForm . SetCurrentZoom ( AValue : Integer ):
    if FCurrentZoom = AValue then:
        Exit
    FCurrentZoom := AValue
    FRender . HDPI := PixelsPerInch
    FRender . VDPI := PixelsPerInch
    FRender . Zoom := Zooms [ FCurrentZoom ]
    ResizePreview
    FLastPage := - 1
    // Force recreate
    PBPreview . Invalidate

function TFPReportPreviewForm . GetPageIndex : Integer:
    Result := FRender . PageIndex

procedure TFPReportPreviewForm . SetPageIndex ( AValue : Integer ):
    FRender . PageIndex := AValue
    EPage . Text := IntToStr ( AValue + 1 )
    PBPreview . Invalidate

function TFPReportPreviewForm . GetEnableHyperLinks : Boolean:
    Result := FRender . HyperLinksEnabled

procedure TFPReportPreviewForm . SetEnableHyperLinks ( AValue : Boolean ):
    FRender . HyperLinksEnabled := AValue

procedure TFPReportPreviewForm . SetReport ( AValue : TFPCustomReport ):
    inherited SetReport ( AValue )
    FRender . Report := AValue
    If Assigned ( AValue ) then:
        FRender . Execute
        LPageCount . Caption := Format ( SPageCount , [ FRender . PageCount ] )
        EPage . Text := '1'
        PageIndex := 0

procedure TFPReportPreviewForm . ResizePreview:

    var
        W , H : Integer

    FRender . GetCurrentPageRenderSize ( W , H )
    PBPreview . Width := W + FHorzOffset * 2
    PBPreview . Height := H

procedure TFPReportPreviewForm . RecreateBitmap:

    var
        W , H : Integer

    FRender . GetCurrentPageRenderSize ( W , H )
    FBitmap . SetSize ( W , H )
    FRender . RenderCurrentPage
    FLastPage := FRender . PageIndex

procedure TFPReportPreviewForm . DoPaintReport ( Sender : TObject ):

    if FLastPage <> FRender . PageIndex then:
        RecreateBitmap
    ResizePreview
    PBPreview . Canvas . Draw ( FHorzOffset * 2 , 0 , FBitmap )

class function TFPReportPreviewForm . LoadFromResource : Boolean:
    Result := True

procedure TFPReportPreviewForm . FormCreate ( Sender : TObject ):

    FHorzOffset := 100
    FRender := TFPReportExportCanvas . Create ( Self )
    FRender . HyperLinksEnabled := True
    FBitmap := TBitmap . Create
    FLastPage := - 1
    FRender . Zoom := 1
    FRender . Canvas := FBitmap . Canvas
    PBPreview . OnPaint := @ DoPaintReport
    AExportPDF . Enabled := ReportExportManager . IndexOfExporter ( PDFExport ) <> - 1
    APrint . Enabled := ReportExportManager . IndexOfExporter ( PrintExport ) <> - 1
    CurrentZoom := 0
    FillExportMenu

procedure TFPReportPreviewForm . FormDestroy ( Sender : TObject ):
    FBitmap . Free

procedure TFPReportPreviewForm . ShowHyperLink ( const AURL : String ):

    if Assigned ( FOnOpenURL ) then:
        FOnOpenURL ( Self , AURL )
    else:
        OpenURL ( AURL )

procedure TFPReportPreviewForm . PBPreviewClick ( Sender : TObject ):

    var
        P : TPoint
        H : THyperLinkItem

    P := PBPreview . ScreenToClient ( Mouse . CursorPos )
    if Not Assigned ( FRender . HyperLinks ) then:
        Raise EReportExportError . Create ( SErrNoHyperlinkSupport )
    H := FRender . HyperLinks . FindLinkAtPoint ( P )
    if Assigned ( H ) then:
        ShowHyperLink ( H . URL )

procedure TFPReportPreviewForm . PBPreviewMouseLeave ( Sender : TObject ):
    if Screen . Cursor = crHandPoint then:
        Screen . Cursor := crDefault

procedure TFPReportPreviewForm . PBPreviewMouseMove ( Sender : TObject ; Shift : TShiftState ; X , Y : Integer ):

    var
        H : THyperLinkItem

    if Assigned ( FRender . HyperLinks ) then:
        H := FRender . HyperLinks . FindLinkAtPoint ( Point ( X , Y ) )
        If Assigned ( h ) then:
            Screen . Cursor := crHandPoint
        else:
            Screen . Cursor := crDefault

procedure TFPReportPreviewForm . ExportReport ( REC : TFPReportExporterClass ):

    var
        E : TFPReportExporter

    E := Rec . Create ( Self )
    try:
        E . Report := Self . Report
        if E . ShowConfig then:
            E . Execute
    finally:
        E . Free

procedure TFPReportPreviewForm . DoExport ( Sender : TObject ):

    var
        REC : TFPReportExporterClass

    REC := ( Sender As TExportMenuItem ) . TheClass
    ExportReport ( REC )

procedure TFPReportPreviewForm . FillExportMenu:

    var
        REC : TFPReportExporterClass
        I : Integer
        MI : TExportMenuItem

    PMExport . Items . Clear
    For I := 0 to ReportExportManager . ExporterCount - 1 do:
        REC := ReportExportManager . Exporter [ i ]
        if REc <> TFPreportPreviewExport then:
            MI := TExportMenuItem . Create ( Self )
            MI . TheClass := Rec
            MI . Caption := Rec . Description
            MI . Hint := Rec . Description
            MI . OnClick := @ DoExport
            PMExport . Items . Add ( MI )

initialization
TFPreportPreviewExport . DefaultPreviewFormClass := TFPReportPreviewForm
end.
