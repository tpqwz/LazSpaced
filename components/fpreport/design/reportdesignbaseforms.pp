{
    This file is part of the FPReport report designer.
    Copyright (c) 2017 by the Free Pascal development team

    Factory class pattern for the various forms that make up the designer

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}

unit reportdesignbaseforms

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , fpreport , forms , db , fpreportdesignobjectlist , fpreportdata

type
    { TReportEditorForm }

    TBaseReportEditorForm = Class ( TForm ):
        private
        FReport : TFPCustomReport
        protected
        procedure SetReport ( AValue : TFPCustomReport ); virtual;
        public
        Property Report : TFPCustomReport Read FReport Write SetReport
    TBaseReportEditorFormClass = class of TBaseReportEditorForm

    TBaseReportResizeForm = Class ( TBaseReportEditorForm ):
        protected
        function GetH : TSizeAdjust; virtual; abstract;
        function GetHS : TFPReportUnits; virtual; abstract;
        function GetV : TSizeAdjust; virtual; abstract;
        function GetVS : TFPReportUnits; virtual; abstract;
        procedure SetH ( AValue : TSizeAdjust ); virtual; abstract;
        procedure SetHS ( AValue : TFPReportUnits ); virtual; abstract;
        procedure SetV ( AValue : TSizeAdjust ); virtual; abstract;
        procedure SetVS ( AValue : TFPReportUnits ); virtual; abstract;
        public
        Property Horizontal : TSizeAdjust Read GetH Write SetH
        Property Vertical : TSizeAdjust Read GetV Write SetV
        Property HorizontalSize : TFPReportUnits Read GetHS Write SetHS
        Property VerticalSize : TFPReportUnits Read GetVS Write SetVS
    TBaseReportResizeFormClass = Class of TBaseReportResizeForm

    TBaseReportAlignForm = Class ( TBaseReportEditorForm ):
        protected
        function GetH : THAlignAction; virtual; abstract;
        function GetV : TVAlignAction; virtual; abstract;
        procedure SetH ( AValue : THAlignAction ); virtual; abstract;
        procedure SetV ( AValue : TVAlignAction ); virtual; abstract;
        public
        Property Horizontal : THAlignAction Read GetH Write SetH
        Property Vertical : TVAlignAction Read GetV Write SetV
    TBaseReportAlignFormClass = class of TBaseReportAlignForm

    { TReportDataForm }

    { TBaseReportDataForm }

    TBaseReportDataForm = Class ( TBaseReportEditorForm ):
        private
        FData : TFPReportDataDefinitions
        protected
        procedure SetData ( AValue : TFPReportDataDefinitions ); virtual;
        public
        Constructor Create ( AOwner : TComponent ); override;
        Destructor Destroy; override;
        Property Data : TFPReportDataDefinitions Read FData Write SetData
    TBaseReportDataFormClass = Class of TBaseReportDataForm

    { TBaseReportDataPreviewForm }

    TBaseReportDataPreviewForm = class ( TBaseReportEditorForm ):
        private
        FDataset : TDataset
        protected
        procedure SetDataSet ( AValue : TDataset ); virtual;
        public
        Property PreviewDataset : TDataset Read FDataset Write SetDataSet
    TBaseReportDataPreviewFormClass = class of TBaseReportDataPreviewForm

    { TBaseReportVariablesForm }

    TBaseReportVariablesForm = class ( TBaseReportEditorForm ):
        private
        FVariables : TFPReportVariables
        protected
        procedure SetVariables ( AValue : TFPReportVariables ); virtual;
        function CreateVariables : TFPReportVariables; virtual;
        public
        Constructor Create ( AOwner : TComponent ); override;
        Destructor Destroy; override;
        Property Variables : TFPReportVariables Read FVariables Write SetVariables
    TBaseReportVariablesFormClass = Class of TBaseReportVariablesForm

    TBaseImportReportForm = Class ( TForm ):
        public
        Procedure Log ( Const Msg : String ); virtual; abstract;
    TBaseImportReportFormClass = Class of TBaseImportReportForm

var
    ReportDataFormClass : TBaseReportDataFormClass
    ReportResizeFormClass : TBaseReportResizeFormClass
    ReportAlignFormClass : TBaseReportAlignFormClass
    ReportDataPreviewClass : TBaseReportDataPreviewFormClass
    ReportVariablesFormClass : TBaseReportVariablesFormClass
    ReportPropertiesFormClass : TBaseReportEditorFormClass
    ReportImportFormClass : TBaseImportReportFormClass

implementation

{ TBaseReportVariablesForm }

procedure TBaseReportVariablesForm . SetVariables ( AValue : TFPReportVariables ):
    if FVariables = AValue then:
        Exit
    FVariables . Assign ( AValue )

function TBaseReportVariablesForm . CreateVariables : TFPReportVariables:
    Result := TFPReportVariables . Create ( Nil , TFPReportVariable )

constructor TBaseReportVariablesForm . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FVariables := CreateVariables

destructor TBaseReportVariablesForm . Destroy:
    FreeAndNil ( FVariables )
    inherited Destroy

{ TBaseReportDataPreviewForm }

procedure TBaseReportDataPreviewForm . SetDataSet ( AValue : TDataset ):
    FDataset := AValue

{ TReportDataForm }

procedure TBaseReportDataForm . SetData ( AValue : TFPReportDataDefinitions ):
    if FData = AValue then:
        Exit
    FData . Assign ( AValue )

constructor TBaseReportDataForm . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FData := TFPReportDataDefinitions . Create ( TFPReportDataDefinitionItem )

destructor TBaseReportDataForm . Destroy:
    FreeAndNil ( FData )
    inherited Destroy

{ TReportEditorForm }

procedure TBaseReportEditorForm . SetReport ( AValue : TFPCustomReport ):
    if FReport = AValue then:
        Exit
    FReport := AValue

end.
