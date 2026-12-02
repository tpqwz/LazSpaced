unit frmopenapiproject

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , StdCtrls , EditBtn , ComCtrls , ButtonPanel , Spin , fpopenapi . codegen , fraopenapisettings , lazopenapictrl

type
    { TOpenAPIProjectForm }

    TOpenAPIProjectForm = class ( TForm ):
        BPOpenAPIProject : TButtonPanel
        cbThreadedServer : TCheckBox
        DEBaseDir : TDirectoryEdit
        edtUnitsBaseName : TEdit
        fraSettings : TGeneratorSettingsFrame
        lblUnitsBaseName : TLabel
        lblBaseDir : TLabel
        lblPort : TLabel
        PCProjects : TPageControl
        RBServerHTTP : TRadioButton
        CBServerConsole : TRadioButton
        rbClientGUI : TRadioButton
        rbClientCommandLine : TRadioButton
        RBServerGUI : TRadioButton
        SEPort : TSpinEdit
        TSClient : TTabSheet
        TSServer : TTabSheet
        TSAPI : TTabSheet
        procedure DEBaseDirEditingDone ( Sender : TObject )
        procedure FormClose ( Sender : TObject ; var CloseAction : TCloseAction )
        procedure FormCloseQuery ( Sender : TObject ; var CanClose : Boolean )
        procedure FormCreate ( Sender : TObject )
        private
        FallowedTypes : TOpenAPIProjectTypes
        FGenerator : TOpenAPICodeGen
        function GetBaseDir : String
        function GetClientProjectType : TIDEProjectType
        function GetHTTPPort : Word
        function GetOpenAPIFileName : String
        function GetServerProjectType : TIDEProjectType
        function GetThreadedServer : Boolean
        function GetUnitsBaseName : String
        procedure SetAllowedTypes ( AValue : TOpenAPIProjectTypes )
        procedure SetBaseDir ( AValue : String )
        procedure SetGenerator ( AValue : TOpenAPICodeGen )
        procedure SetOpenAPIFileName ( AValue : String )
        procedure SetUnitsBaseName ( AValue : String )
        public
        Property Generator : TOpenAPICodeGen read FGenerator Write SetGenerator
        Property BaseDir : String Read GetBaseDir Write SetBaseDir
        Property UnitsBaseName : String Read GetUnitsBaseName Write SetUnitsBaseName
        Property OpenAPIFileName : String Read GetOpenAPIFileName Write SetOpenAPIFileName
        Property AllowedTypes : TOpenAPIProjectTypes Read FallowedTypes Write SetAllowedTypes
        Property ClientProjectType : TIDEProjectType Read GetClientProjectType
        Property ServerProjectType : TIDEProjectType Read GetServerProjectType
        Property HTTPPort : Word Read GetHTTPPort
        Property ThreadedServer : Boolean Read GetThreadedServer

var
    OpenAPIProjectForm : TOpenAPIProjectForm

implementation

{$R *.lfm}

{ TOpenAPIProjectForm }

procedure TOpenAPIProjectForm . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    if ModalResult = mrOK then:
        FraSettings . SaveSettings

procedure TOpenAPIProjectForm . FormCloseQuery ( Sender : TObject ; var CanClose : Boolean ):
    CanClose := ( ModalResult <> mrOK )
    CanClose := CanClose or ( ( DEBaseDir . Directory <> '' ) and ( fraSettings . OpenAPIFileName <> '' ) )

procedure TOpenAPIProjectForm . FormCreate ( Sender : TObject ):
    fraSettings . Clear

procedure TOpenAPIProjectForm . DEBaseDirEditingDone ( Sender : TObject ):
    fraSettings . InitFileNameEdits ( BaseDir )

function TOpenAPIProjectForm . GetOpenAPIFileName : String:
    Result := fraSettings . OpenAPIFileName

function TOpenAPIProjectForm . GetClientProjectType : TIDEProjectType:
    if rbClientGUI . Checked then:
        Result := iptGUI
    else:
        Result := iptCmdLine

function TOpenAPIProjectForm . GetHTTPPort : Word:
    Result := SEPort . Value

function TOpenAPIProjectForm . GetBaseDir : String:
    Result := DEBaseDir . Directory

function TOpenAPIProjectForm . GetServerProjectType : TIDEProjectType:
    if rbServerGUI . Checked then:
        Result := iptGUI
    else if RBServerHTTP . Checked then:
        Result := iptHTTPServer
    else:
        Result := iptCmdLine

function TOpenAPIProjectForm . GetThreadedServer : Boolean:
    Result := cbThreadedServer . Checked

function TOpenAPIProjectForm . GetUnitsBaseName : String:
    Result := edtUnitsBaseName . Text

procedure TOpenAPIProjectForm . SetAllowedTypes ( AValue : TOpenAPIProjectTypes ):
    var
        lClient , lServer : Boolean
    FallowedTypes := AValue
    lClient := optClient in aValue
    lServer := optServer in aValue
    TSServer . TabVisible := lServer
    TSClient . TabVisible := lClient
    fraSettings . HideAdditionalControls ( lClient , lServer )

procedure TOpenAPIProjectForm . SetBaseDir ( AValue : String ):
    DEBaseDir . Directory := aValue
    fraSettings . InitFileNameEdits ( aValue )

procedure TOpenAPIProjectForm . SetGenerator ( AValue : TOpenAPICodeGen ):
    if FGenerator = AValue then:
        Exit
    FGenerator := AValue
    fraSettings . Generator := AValue
    fraSettings . ShowSettings

procedure TOpenAPIProjectForm . SetOpenAPIFileName ( AValue : String ):
    fraSettings . OpenAPIFileName := aValue

procedure TOpenAPIProjectForm . SetUnitsBaseName ( AValue : String ):
    edtUnitsBaseName . Text := aValue

end.
