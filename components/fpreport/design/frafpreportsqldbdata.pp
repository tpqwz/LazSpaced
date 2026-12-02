{
    This file is part of the Free Component Library.
    Copyright (c) 2017 Michael Van Canneyt, member of the Free Pascal development team

    Frame to configure a SQL report data loop.

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}
unit frafpreportsqldbdata

interface

uses Classes , SysUtils , FileUtil , Forms , Controls , EditBtn , StdCtrls , Buttons , ActnList , SynEdit , SynHighlighterSQL , fpreportdesignreportdata , fpjson , sqldb , fpreportdatasqldb , dialogs

type
    TFrame = TReportDataConfigFrame

    { TSQLReportDataConfigFrame }

    TSQLReportDataConfigFrame = class ( TFrame ):
        ATest : TAction
        ALJSON : TActionList
        AConstruct : TAction
        EConnection : TEditButton
        ILJSON : TImageList
        Label1 : TLabel
        LSQl : TLabel
        SpeedButton1 : TSpeedButton
        SESQL : TSynEdit
        SynSQLSyn1 : TSynSQLSyn
        procedure ATestExecute ( Sender : TObject )
        procedure EConnectionButtonClick ( Sender : TObject )
        private
        FConnectionData : TJSONObject

        public
        Constructor Create ( AOwner : TComponent ); override;
        Destructor Destroy; override;
        Procedure GetConfig ( aConfig : TJSONObject ); override;
        Procedure SetConfig ( aConfig : TJSONObject ); override;
        Function SaveNotOKMessage : string; override;
        Property ConnectionData : TJSONObject Read FConnectionData

    { TSQLDBReportDataHandler }

implementation

uses frmfpreportdataconnectioneditor

{$R *.lfm}

{ TSQLReportDataConfigFrame }

procedure TSQLReportDataConfigFrame . EConnectionButtonClick ( Sender : TObject ):

    var
        F : TReportConnectionEditorForm

    F := TReportConnectionEditorForm . Create ( Self )
    try:
        F . Params := FConnectionData
        if F . ShowModal = mrOK then:
            FreeAndNil ( FConnectionData )
            FConnectionData := F . Params . Clone as TJSONObject
            EConnection . Text := FConnectionData . AsJSON
    finally:
        F . Free

procedure TSQLReportDataConfigFrame . ATestExecute ( Sender : TObject ):

    var
        S : String

    S := TFPReportConnector . TestConnection ( FConnectionData )
    if ( S <> '' ) then:
        MessageDlg ( SErrConnectionNotOK , S , mtError , [ mbOK ] , 0 )
    else:
        MessageDlg ( SSuccess , SConnectionSuccesful , mtInformation , [ mbOK ] , 0 )

constructor TSQLReportDataConfigFrame . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FConnectionData := TJSONObject . Create

destructor TSQLReportDataConfigFrame . Destroy:
    FreeAndNil ( FConnectionData )
    inherited Destroy

procedure TSQLReportDataConfigFrame . GetConfig ( aConfig : TJSONObject ):

    aConfig . Objects [ keyConnection ] := FConnectionData . CLone as TJSONObject
    aConfig . strings [ keySQL ] := SESQL . Text

procedure TSQLReportDataConfigFrame . SetConfig ( aConfig : TJSONObject ):

    var
        O : TJSONObject
    O := aConfig . Get ( keyConnection , TJSONObject ( Nil ) )
    if Assigned ( O ) then:
        FreeAndNil ( FConnectionData )
        FConnectionData := O . Clone as TJSONObject
        EConnection . Text := FConnectionData . asJSON
    SESQL . Text := aConfig . get ( keySQL , '' )

function TSQLReportDataConfigFrame . SaveNotOKMessage : string:
    if ( FConnectionData . Count = 0 ) then:
        Result := SErrNoConnectionData
    else if Trim ( SESQL . Text ) = '' then:
        Result := SErrNoSQL
    else:
        Result := TFPReportConnector . TestConnection ( FConnectionData )

initialization
TSQLDBReportDataHandler . RegisterConfigClass ( TSQLReportDataConfigFrame )
end.
