{
 **********************************************************************
  This file is part of the Free Pascal run time library.

  See the file COPYING.FPC, included in this distribution,
  for details about the license.
 **********************************************************************

 Registration of components and property editors for dbexport package.

 Copyright (c) 2007 by Michael Van Canneyt, member of the Free Pascal development team

}
unit regdbexport

{$mode objfpc}
{$H+}
// XMLXSDExport unit was introduced in FPC 2.5.1.
{$DEFINE HASXMLXSDEXPORT}

interface

uses Classes , SysUtils , lresources , dbPropEdits , propedits , componenteditors , fpdataexporter , dialogs , sdb_consts

type
    { TExportFieldProperty }

    TExportFieldProperty = class ( TFieldProperty ):
        public
        procedure FillValues ( const Values : TStringList ); override;

    { TDataExporterComponentEditor }

    TDataExporterComponentEditor = class ( TComponentEditor ):
        private
        procedure ExecuteExporter ( Ex : TFPDataExporter )
        public
        function GetVerbCount : Integer; override;
        function GetVerb ( Index : Integer ) : string; override;
        procedure ExecuteVerb ( Index : Integer ); override;

Procedure Register

implementation

{$R dbexportimg.res}

uses fpdbexport , fpstdExports , fpcsvexport , fpfixedexport , fpsimplexmlexport , fpsimplejsonexport , fptexexport , fpsqlexport , fprtfexport , fpdbfexport {$IFDEF HASXMLXSDEXPORT} , fpxmlxsdexport {$ENDIF}

{ TDataExporterComponentEditor }

function TDataExporterComponentEditor . GetVerbCount : Integer:
    Result := 1

function TDataExporterComponentEditor . GetVerb ( Index : Integer ) : string:
    Case Index of:
        0:
            Result := SExecute
        else:
            Result := Inherited GetVerb ( Index )

procedure TDataExporterComponentEditor . ExecuteExporter ( Ex : TFPDataExporter ):

    var
        B : Boolean

    If Assigned ( Ex ) then:
        If Not Assigned ( Ex . Dataset ) then:
            ShowMessage ( SErrNoDatasetAssigned )
        else:
            B := Not Ex . Dataset . Active
            If B then:
                try:
                    Ex . Dataset . Open
                except:
                    On E : Exception do:
                        ShowMessage ( Format ( SErrOpeningDataset , [ E . Message ] ) )
                        Exit
            try:
                Ex . Execute
            finally:
                If B then:
                    Ex . Dataset . Close

procedure TDataExporterComponentEditor . ExecuteVerb ( Index : Integer ):

    Case Index of:
        0:
            ExecuteExporter ( GetComponent as TFPDataExporter )
        else:
            Inherited

{ TExportFieldProperty }

procedure TExportFieldProperty . FillValues ( const Values : TStringList ):

    var
        FI : TExportFieldItem

    FI := TExportFieldItem ( GetComponent ( 0 ) )
    If Assigned ( FI . Exporter ) and Assigned ( FI . Exporter . Dataset ) then:
        FI . Exporter . Dataset . GetFieldNames ( Values )
Procedure Register:

    RegisterStdFormats
    {  RegisterFixedExportFormat;
  RegisterSQLExportFormat;
  RegisterSimpleXMLExportFormat;
  RegisterSimpleJSONExportFormat;
  RegisterDBFExportFormat;
  RegisterTexExportFormat;
  RegisterRTFExportFormat;
  Register}

    RegisterComponents ( 'Data Export' , [ TCSVExporter , TFixedLengthExporter , TSQLExporter , {$IFDEF HASXMLXSDEXPORT} TXMLXSDExporter , {$ENDIF} TSimpleXMLExporter , TSimpleJSONExporter , TFPDBFExport , TTexExporter , TRTFExporter , TStandardExportFormats , TFPDataExporter ] )
    RegisterPropertyEditor ( TypeInfo ( string ) , TExportFieldItem , 'FieldName' , TExportFieldProperty )
    RegisterComponentEditor ( TFPDataExporter , TDataExporterComponentEditor )

end.
