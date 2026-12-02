unit frmrpcmoduleoptions

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , FileUtil , LResources , Forms , Controls , Graphics , Dialogs , ButtonPanel , StdCtrls , fpWebStrConsts

type

    { TJSONRPCModuleOptionsForm }

    TJSONRPCModuleOptionsForm = class ( TForm ):
        ButtonPanel1 : TButtonPanel
        CBRegisterHandlers : TCheckBox
        CBRegisterModule : TCheckBox
        ERegModuleClassName : TEdit
        ERegModuleName : TEdit
        Label1 : TLabel
        Label2 : TLabel
        procedure CBRegisterHandlersChange ( Sender : TObject )
        procedure CBRegisterModuleChange ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        private
        function GetHP : String
        function GetJC : String
        function GetRH : Boolean
        function GetRM : Boolean
        procedure SetHP ( const AValue : String )
        procedure SetJC ( const AValue : String )
        public
        Property RegisterHandlers : Boolean Read GetRH
        Property RegisterModule : Boolean Read GetRM
        Property JSONRPCClass : String Read GetJC Write SetJC
        Property HTTPPath : String Read GetHP Write SetHP

var
    JSONRPCModuleOptionsForm : TJSONRPCModuleOptionsForm

implementation

{$R *.lfm}

{ TJSONRPCModuleOptionsForm }

procedure TJSONRPCModuleOptionsForm . CBRegisterHandlersChange ( Sender : TObject ):
    ERegModuleCLassName . Enabled := CBRegisterHandlers . Checked

procedure TJSONRPCModuleOptionsForm . CBRegisterModuleChange ( Sender : TObject ):
    ERegModuleName . Enabled := CBRegisterModule . Checked

procedure TJSONRPCModuleOptionsForm . FormCreate ( Sender : TObject ):
    Caption := sCaption
    CBRegisterHandlers . Caption := sRegisterJSON
    CBRegisterModule . Caption := sRegisterWebM
    Label1 . Caption := sJSONClass
    Label2 . Caption := sHTTPPath

function TJSONRPCModuleOptionsForm . GetHP : String:
    Result := ERegModuleName . Text

function TJSONRPCModuleOptionsForm . GetJC : String:
    Result := ERegModuleClassName . Text

function TJSONRPCModuleOptionsForm . GetRH : Boolean:
    Result := CBRegisterHandlers . Checked

function TJSONRPCModuleOptionsForm . GetRM : Boolean:
    Result := CBRegisterModule . Checked

procedure TJSONRPCModuleOptionsForm . SetHP ( const AValue : String ):
    ERegModuleName . Text := AValue

procedure TJSONRPCModuleOptionsForm . SetJC ( const AValue : String ):
    ERegModuleClassName . Text := AValue

end.
