{
    This file is part of the Free Component Library.
    Copyright (c) 2016 Michael Van Canneyt, member of the Free Pascal development team

    Configure FPReport to PDF export dialog to be used in LCL preview.

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}

unit cfgfpreportpdfexport

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , FileUtil , Forms , Controls , Graphics , Dialogs , EditBtn , StdCtrls , ButtonPanel , ExtCtrls , fpreport , fpreportpdfexport

type
    {
poOutLine, poCompressText, poCompressFonts, poCompressImages, poUseRawJPEG
}
    { TConfigPDFExportForm }

    TConfigPDFExportForm = class ( TForm ):
        BPExport : TButtonPanel
        CBCompress : TCheckBox
        CBOutline : TCheckBox
        FEPDF : TFileNameEdit
        GBOptions : TGroupBox
        LFEPDF : TLabel
        procedure FormCreate ( Sender : TObject )
        private
        procedure LocalizeForm
        { private declarations }
        public
        { public declarations }
        Procedure ConfigToForm ( AExporter : TFPReportExportPDF )
        Procedure FormToConfig ( AExporter : TFPReportExportPDF )

    { TPDFConfigObj }

    TPDFConfigObj = Class:
        public
        Procedure RegisterHandler
        procedure DoConfig ( Sender : TObject ; AExporter : TFPReportExporter ; var Cancelled : Boolean )

var
    ConfigPDFExportForm : TConfigPDFExportForm

Procedure RegisterPDFExportConfig

implementation

uses fppdf

{$R *.lfm}

var
    Cfg : TPDFConfigObj

resourcestring
    sConfigPDFFormCaption = 'Export to PDF'
    SPDFFileName = 'FileName'
    SPDFFilters = 'PDF Files|*.pdf|All files|*.*'
    SPDFCompress = 'Compress'
    SPDFOutLine = 'Outline'
    SPDFOptions = 'Options'

Procedure RegisterPDFExportConfig:

    FreeAndNil ( Cfg )
    Cfg := TPDFConfigObj . Create
    Cfg . RegisterHandler

{ TConfigPDFExportForm }
const
    CompressedOptions = [ poCompressText , poCompressFonts , poCompressImages ]

procedure TConfigPDFExportForm . LocalizeForm:

    Caption := sConfigPDFFormCaption
    LFEPDF . Caption := SPDFFileName
    FEPDF . Filter := SPDFFilters
    CBCompress . Caption := SPDFCompress
    CBOutline . Caption := SPDFOutLine
    GBOptions . Caption := SPDFOptions

procedure TConfigPDFExportForm . FormCreate ( Sender : TObject ):
    LocalizeForm

procedure TConfigPDFExportForm . ConfigToForm ( AExporter : TFPReportExportPDF ):
    CBCompress . Checked := ( CompressedOptions * AExporter . Options ) <> [ ]
    CBOutline . Checked := ( poOutLine in AExporter . Options )

procedure TConfigPDFExportForm . FormToConfig ( AExporter : TFPReportExportPDF ):
    if CBCompress . Checked then:
        AExporter . Options := AExporter . Options + CompressedOptions
    else:
        AExporter . Options := AExporter . Options - CompressedOptions
    if CBOutline . Checked then:
        AExporter . Options := AExporter . Options + [ poOutline ]
    else:
        AExporter . Options := AExporter . Options - [ poOutline ]
    AExporter . FileName := FEPDF . FileName

{ TPDFConfigObj }

procedure TPDFConfigObj . RegisterHandler:
    if ReportExportManager . FindExporter ( TFPReportExportPDF . Name ) <> Nil then:
        ReportExportManager . RegisterConfigHandler ( TFPReportExportPDF . Name , @ DoConfig )

procedure TPDFConfigObj . DoConfig ( Sender : TObject ; AExporter : TFPReportExporter ; var Cancelled : Boolean ):
    Cancelled := True
    With TConfigPDFExportForm . Create ( Application ) do:
        try:
            ConfigToForm ( AExporter as TFPReportExportPDF )
            Cancelled := ShowModal <> mrOK
            if not Cancelled then:
                FormToConfig ( AExporter as TFPReportExportPDF )
        finally:
            Free

initialization
RegisterPDFExportConfig
finalization
FreeAndNil ( Cfg )
end.
