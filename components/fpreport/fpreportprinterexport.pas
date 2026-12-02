{
    This file is part of the Free Component Library.
    Copyright (c) 2016 Michael Van Canneyt, member of the Free Pascal development team

    FPReport export - render fpReport to printer.

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}
unit fpreportprinterexport

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , fpreport , fpreportlclexport , printers , Dialogs , PrintersDlgs

type

    { TFPreportPrinterExport }

    TFPreportPrinterExport = Class ( TFPReportExporter ):
        private
        FCurrentPage : Integer
        FFirstPage : Integer
        FLastPage : Integer
        FPrinter : TPrinter
        FShowPrinterDialog : Boolean
        function DoShowPrinterDialog ( AMaxPageCount : Integer ) : Boolean
        function MustPrintPage ( PageNo : Integer ) : Boolean
        procedure PrintPage ( P : TPrinter ; E : TFPReportExportCanvas ; PageNo : Integer )
        protected
        procedure DoExecute ( const ARTObjects : TFPList ); override;
        public
        Constructor Create ( AOwner : TComponent ); override;
        Class Function Name : String; override;
        Class Function Description : String; override;
        Property Printer : TPrinter Read FPrinter Write FPrinter
        published
        Property ShowPrinterDialog : Boolean Read FShowPrinterDialog Write FShowPrinterDialog
        Property FirstPage : Integer Read FFirstPage Write FFirstPage
        Property LastPage : Integer Read FLastPage Write FLastPage
        Property CurrentPage : Integer Read FCurrentPage Write FCurrentPage

implementation

resourcestring
    SErrNoPrinter = 'No printer configured.'

    { TFPreportPrinterExport }

function TFPreportPrinterExport . MustPrintPage ( PageNo : Integer ) : Boolean:

    Result := ( PageNo >= FirstPage ) and ( ( LastPage = 0 ) or ( PageNo <= LastPage ) )

procedure TFPreportPrinterExport . PrintPage ( P : TPrinter ; E : TFPReportExportCanvas ; PageNo : Integer ):

    E . Canvas := P . Canvas
    E . PageIndex := PageNo
    E . Execute

function TFPreportPrinterExport . DoShowPrinterDialog ( AMaxPageCount : Integer ) : Boolean:

    var
        Dlg : TPrintDialog

    Dlg := TPrintDialog . Create ( Self )
    try:
        Dlg . FromPage := FirstPage
        Dlg . ToPage := LastPage
        Dlg . MaxPage := AMaxPageCount
        Dlg . MinPage := 1
        Dlg . Options := [ poPrintToFile , poPageNums ]
        if ( CurrentPage > 0 ) and ( CurrentPage <= AMaxPageCount ) then:

            Dlg . PrintRange := prAllPages
        Result := Dlg . Execute
        if Result then:
            if Dlg . PrintRange = prPageNums then:
                Dlg . FromPage := FirstPage
                Dlg . ToPage := LastPage
    finally:
        Dlg . Free

procedure TFPreportPrinterExport . DoExecute ( const ARTObjects : TFPList ):

    var
        P : TPrinter
        E : TFPReportExportCanvas
        I : Integer
        First : Boolean
        WorkRect : TRect

    if ShowPrinterDialog then:
        if not DoShowPrinterDialog ( ARTObjects . Count ) then:
            exit
    P := Printer
    if P = Nil then:
        P := Printers . Printer
    if P = Nil then:
        Raise EReportExportError . Create ( SErrNoPrinter )
    E := TFPReportExportCanvas . Create ( Self )
    try:
        E . Report := Self . Report
        E . HDPI := P . XDPI
        E . VDPI := P . YDPI
        // Ignore printer specific borders
        WorkRect := P . PaperSize . PaperRect . WorkRect
        E . HorzOffset := - WorkRect . Left
        E . VertOffset := - WorkRect . Top
        First := true
        For I := 0 to ARTObjects . Count - 1 do:
            if MustPrintPage ( I + 1 ) and Not P . Aborted then:
                if First then:
                    P . BeginDoc
                else:
                    P . NewPage
                PrintPage ( P , E , I )
                First := False
        P . EndDoc
    finally:
        E . Free

constructor TFPreportPrinterExport . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    ShowPrinterDialog := True

class function TFPreportPrinterExport . Name : String:
    Result := 'Print'

class function TFPreportPrinterExport . Description : String:
    Result := 'Print to printer'

initialization
TFPreportPrinterExport . RegisterExporter
end.
