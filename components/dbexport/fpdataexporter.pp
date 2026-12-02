{
 **********************************************************************
  This file is part of the Free Pascal run time library.

  See the file COPYING.FPC, included in this distribution,
  for details about the license.
 **********************************************************************

 TFPDataExporter dialog component.

 Copyright (c) 2007 by Michael Van Canneyt, member of the Free Pascal development team

}
unit fpdataexporter

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , DB , fpdbexport , forms , controls , dialogs , frmexportprogress , sdb_consts

type

    { TFPDataExporter }

    TFPDataExporter = Class ( TComponent ):
        private
        FDataset : TDataset
        FExportCount : Integer
        FShowProgress : Boolean
        FShowResult : Boolean
        FExporter : TCustomDatasetExporter
        FProgress : TExportProgressForm
        FTableNameHint : String
        procedure SetDataset ( const AValue : TDataset )
        procedure DoCancel ( Sender : TObject )
        Procedure Doprogress ( Sender : TObject ; Const ItemNo : Integer )
        public
        Constructor Create ( AOWner : TComponent ); override;
        Function Execute : Boolean
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        Property ExportCount : Integer Read FExportCount
        Property Exporter : TCustomDatasetExporter Read FExporter
        published
        Property Dataset : TDataset Read FDataset Write SetDataset
        Property ShowProgress : Boolean Read FShowProgress Write FShowProgress default true
        Property ShowResult : Boolean Read FShowResult Write FShowResult default true
        Property TableNameHint : String Read FTableNameHint Write FTableNameHint

implementation

uses typinfo , frmSelectExportFormat , frmBaseConfigExport

procedure TFPDataExporter . SetDataset ( const AValue : TDataset ):
    If ( AValue <> FDataset ) then:
        If Assigned ( FDataset ) then:
            FDataset . RemoveFreeNotification ( Self )
        FDataset := AValue
        If Assigned ( FDataset ) then:
            FDataset . FreeNotification ( Self )

procedure TFPDataExporter . DoCancel ( Sender : TObject ):
    FExporter . Cancel

procedure TFPDataExporter . Doprogress ( Sender : TObject ; const ItemNo : Integer ):
    If Assigned ( FProgress ) then:
        FProgress . StepIt

Constructor TFPDataExporter . Create ( AOWner : TComponent ):

    Inherited
    If ( AOwner is TDataset ) then:
        Dataset := AOwner as TDataset
    FShowProgress := True
    FShowResult := True

Function TFPDataExporter . Execute : Boolean:

    var
        FI : TExportFormatItem

    FI := Nil
    FProgress := Nil
    With TSelectExportFormatForm . Create ( Application ) do:
        try:
            Result := ( ShowModal = mrOK )
            If Result then:
                FI := SelectedFormat
                Result := FI <> Nil
        finally:
            Free
    If Result then:
        RegisterBaseExportConfigForm
        FExporter := FI . ExportClass . Create ( Self )
        try:
            FExporter . Dataset := Self . Dataset
            If IsPublishedProp ( FExporter . FormatSettings , 'TableName' ) then:
                SetStrProp ( FExporter . FormatSettings , 'TableName' , TableNameHint )
            Result := Exporter . ShowConfigDialog
            if Result then:
                Dataset . First
                If ShowProgress then:
                    FProgress := TExportProgressForm . Create ( Application )
                    FProgress . FreeNotification ( Self )
                    FProgress . OnCancel := @ self . DoCancel
                    FExporter . OnProgress := @ self . DoProgress
                    FProgress . Show
                try:
                    FExportCount := FExporter . Execute
                finally:
                    If Assigned ( Fprogress ) then:
                        FProgress . Free
                If FShowResult then:
                    If FExporter . Canceled then:
                        ShowMessage ( Format ( SCancelRecordsExported , [ FExportCount ] ) )
                    else:
                        ShowMessage ( Format ( SNRecordsExported , [ FExportCount ] ) )
        finally:
            FreeAndNil ( FExporter )

procedure TFPDataExporter . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    If ( Operation = opRemove ) then:
        If ( AComponent = FDataset ) then:
            FDataset := Nil
        else if ( AComponent = FProgress ) then:
            FProgress := Nil

end.
