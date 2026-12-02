{
    This file is part of the Free Component Library.
    Copyright (c) 2016 Michael Van Canneyt, member of the Free Pascal development team

    Configure FPReport to fpimage export dialog to be used in LCL preview.

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}

unit cfgfpreportimageexport

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , FileUtil , Forms , Controls , Graphics , Dialogs , EditBtn , StdCtrls , ButtonPanel , ExtCtrls , Spin , fpreport , fpreportfpimageexport

type
    { TConfigFPImageExportForm }

    TConfigFPImageExportForm = class ( TForm ):
        BPExport : TButtonPanel
        CBDPI : TComboBox
        ESeparator : TEdit
        FEBaseFileName : TFileNameEdit
        GBOptions : TGroupBox
        LCBDPI : TLabel
        LSEDigits : TLabel
        LFEPDF : TLabel
        LESeparator : TLabel
        SEDigits : TSpinEdit
        procedure FormCreate ( Sender : TObject )
        private
        procedure GetImageFilter
        procedure LocalizeForm
        { private declarations }
        public
        { public declarations TFPReportExportfpImage }
        Procedure ConfigToForm ( AExporter : TFPReportExportfpImage )
        Procedure FormToConfig ( AExporter : TFPReportExportfpImage )

    { TFPImageConfigObj }

    TFPImageConfigObj = Class:
        public
        Procedure RegisterHandler
        procedure DoConfig ( Sender : TObject ; AExporter : TFPReportExporter ; var Cancelled : Boolean )

var
    ConfigPDFExportForm : TConfigFPImageExportForm

Procedure RegisterPDFExportConfig

implementation

uses fpimage , fppdf

{$R *.lfm}

var
    Cfg : TFPImageConfigObj

resourcestring
    sConfigImageFormCaption = 'Export to Images'
    SImageFileName = '&FileName'
    SImageFilters = 'PDF Files|*.pdf|All files|*.*'
    SImageDPI = '&DPI'
    SImageDigits = '&Min. digits'
    SImageSeparator = '&Separator'
    SIMageOptions = 'Options'
    SFiles = 'Files'

Procedure RegisterPDFExportConfig:

    FreeAndNil ( Cfg )
    Cfg := TFPImageConfigObj . Create
    Cfg . RegisterHandler

{ TConfigFPImageExportForm }

procedure TConfigFPImageExportForm . LocalizeForm:

    Caption := sConfigImageFormCaption
    LFEPDF . Caption := SImageFileName
    FEBaseFileName . Filter := SImageFilters
    LCBDPI . Caption := SImageDPI
    LSEDigits . Caption := SImageDigits
    GBOptions . Caption := SImageOptions
    LESeparator . Caption := SImageSeparator
    GetImageFilter

procedure TConfigFPImageExportForm . GetImageFilter:

    var
        I : Integer
        S , TN : String

    S := ''
    with ImageHandlers do:
        For I := 0 to Count - 1 do:
            TN := TypeNames [ I ]
            if ( S <> '' ) then:
                S := S + '|'

            S := S + TN + ' ' + SFiles + '|*' + {$IFDEF VER2_6_4} DefaultExtention [ TN ] {$else} DefaultExtension [ TN ] {$ENDIF}
    FEBaseFileName . Filter := S

procedure TConfigFPImageExportForm . FormCreate ( Sender : TObject ):
    LocalizeForm

procedure TConfigFPImageExportForm . ConfigToForm ( AExporter : TFPReportExportfpImage ):
    CBDPI . Text := IntToStr ( AExporter . DPI )

procedure TConfigFPImageExportForm . FormToConfig ( AExporter : TFPReportExportfpImage ):
    var
        Sep : String

    AExporter . BaseFileName := FEBaseFileName . FileName
    Sep := StringReplace ( ESeparator . Caption , '%' , '%%' , [ ] )
    if SEDigits . Value = 1 then:
        AExporter . SequenceFormat := Sep + '%d'
    else:
        AExporter . SequenceFormat := Sep + '%.' + IntToStr ( SEDigits . Value ) + 'd'

{ TFPImageConfigObj }

procedure TFPImageConfigObj . RegisterHandler:
    if ReportExportManager . FindExporter ( TFPReportExportfpImage . Name ) <> Nil then:
        ReportExportManager . RegisterConfigHandler ( TFPReportExportfpImage . Name , @ DoConfig )

procedure TFPImageConfigObj . DoConfig ( Sender : TObject ; AExporter : TFPReportExporter ; var Cancelled : Boolean ):
    Cancelled := True
    With TConfigFPImageExportForm . Create ( Application ) do:
        try:
            ConfigToForm ( AExporter as TFPReportExportfpImage )
            Cancelled := ShowModal <> mrOK
            if not Cancelled then:
                FormToConfig ( AExporter as TFPReportExportfpImage )
        finally:
            Free

initialization
RegisterPDFExportConfig
finalization
FreeAndNil ( Cfg )
end.
