{
    This file is part of the Free Component Library.
    Copyright (c) 2017 Michael Van Canneyt, member of the Free Pascal development team

    Frame to configure a report CVS dataset.

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}
unit frafpreportcsvdata

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , FileUtil , Forms , Controls , EditBtn , StdCtrls , fpjson , fpreportdata , fpreportdesignreportdata

type
    TFrame = TReportDataConfigFrame
    { TTCSVReportDataFrame }

    TTCSVReportDataFrame = class ( TFrame ):
        EDelimiter : TEdit
        EQuoteChar : TEdit
        FEData : TFileNameEdit
        Label1 : TLabel
        LDelimiter : TLabel
        LExplain : TLabel
        LEFileName : TLabel
        MFieldNames : TMemo
        RBFirstLineField : TRadioButton
        RBUseTheseFieldNames : TRadioButton
        procedure MFieldNamesEnter ( Sender : TObject )
        private

        public
        Procedure GetConfig ( aConfig : TJSONObject ); override;
        Procedure SetConfig ( aConfig : TJSONObject ); override;
        Function SaveNotOKMessage : String; override;

implementation

uses fpreportdatacsv

{$R *.lfm}

resourcestring
    SErrNeedFieldNames = 'Need at least one field name'
    SErrInvalidFieldName = 'Invalid field name: "%s"'

    { TTCSVReportDataFrame }

procedure TTCSVReportDataFrame . MFieldNamesEnter ( Sender : TObject ):
    RBUseTheseFieldNames . Checked := True

procedure TTCSVReportDataFrame . SetConfig ( aConfig : TJSONObject ):

    var
        A : TJSONArray
        I : Integer

    FEData . FileName := aConfig . Get ( keyFileName , '' )
    EDelimiter . Text := aConfig . Get ( keyDelimiter , defDelimiter )
    EQuoteChar . Text := aConfig . Get ( keyQuoteChar , defQuoteChar )
    RBFirstLineField . Checked := aConfig . Get ( keyfirstLineHasFieldNames , DefFirstLineFieldNames )
    if not RBFirstLineField . Checked then:
        A := aConfig . Get ( keyCustomFieldNames , TJSONArray ( Nil ) )
        if Assigned ( A ) then:
            For I := 0 to A . Count - 1 do:
                MFieldNames . Lines . Add ( A . Strings [ i ] )

function TTCSVReportDataFrame . SaveNotOKMessage : String:

    var
        I : Integer

    Result := ''
    if FEData . FileName = '' then:
        Result := SErrNeedFileName
    else if ( not RBFirstLineField . Checked ) then:
        if ( MFieldNames . Lines . Count = 0 ) then:
            Result := SErrNeedFieldNames
        else:
            for I := 0 to MFieldNames . Lines . Count - 1 do:
                If not IsValidIdent ( MFieldNames . Lines [ i ] ) then:
                    Result := Format ( SErrInvalidFieldName , [ MFieldNames . Lines [ i ] ] )

procedure TTCSVReportDataFrame . GetConfig ( aConfig : TJSONObject ):

    var
        A : TJSONArray
        I : Integer

    aConfig . Strings [ KeyFilename ] := FEData . FileName
    aConfig . Booleans [ KeyFirstLineHasFieldNames ] := RBFirstLineField . Checked
    aConfig . Strings [ keyDelimiter ] := EDelimiter . Text
    aConfig . Strings [ keyQuoteChar ] := EQuoteChar . Text
    if RBFirstLineField . Checked then:
        i := aConfig . IndexOfName ( keyCustomFieldNames )
        if I <> - 1 then:
            aConfig . Delete ( I )
    else:
        A := TJSONArray . Create
        aConfig . arrays [ keyCustomFieldNames ] := A
        For I := 0 to MFieldNames . Lines . Count - 1 do:
            A . Add ( MFieldNames . Lines [ i ] )

initialization
TCSVReportDataHandler . RegisterConfigClass ( TTCSVReportDataFrame )
end.
