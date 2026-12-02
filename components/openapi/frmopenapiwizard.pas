unit frmopenapiwizard

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , ButtonPanel , ExtCtrls , EditBtn , StdCtrls , fraopenapisettings , fpopenapi . codegen

type

    { TOpenapiWizardForm }

    TOpenapiWizardForm = class ( TForm ):
        bpOpenAPICodegen : TButtonPanel
        edtBaseFileName : TFileNameEdit
        fraSettings : TGeneratorSettingsFrame
        lblBaseOutput : TLabel
        pnlBottom : TPanel
        procedure FormClose ( Sender : TObject ; var CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        private
        FGenerator : TOpenAPICodeGen
        function GetAddToProject : Boolean
        function GetBaseFileName : String
        function GetOpenAPIFileName : String
        function GetOpenGeneratedFiles : Boolean
        procedure SetBaseFileName ( AValue : String )
        procedure SetGenerator ( AValue : TOpenAPICodeGen )
        procedure SetOpenAPIFileName ( AValue : String )
        public
        procedure InitFileNameEdits ( const aBaseDir : String )
        Property Generator : TOpenAPICodeGen read FGenerator Write SetGenerator
        Property BaseFileName : String Read GetBaseFileName Write SetBaseFileName
        Property OpenAPIFileName : String Read GetOpenAPIFileName Write SetOpenAPIFileName
        Property OpenGeneratedFiles : Boolean Read GetOpenGeneratedFiles
        Property AddToProject : Boolean Read GetAddToProject

var
    OpenapiWizardForm : TOpenapiWizardForm

implementation

{$R *.lfm}

{ TOpenapiWizardForm }

procedure TOpenapiWizardForm . FormCreate ( Sender : TObject ):
    OpenAPIFileName := ''
    BaseFileName := ''

procedure TOpenapiWizardForm . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    if ModalResult = mrOK then:
        FraSettings . SaveSettings

function TOpenapiWizardForm . GetBaseFileName : String:
    Result := edtBaseFileName . FileName

function TOpenapiWizardForm . GetAddToProject : Boolean:
    Result := fraSettings . AddFilesToProject

function TOpenapiWizardForm . GetOpenAPIFileName : String:
    Result := fraSettings . OpenAPIFileName

function TOpenapiWizardForm . GetOpenGeneratedFiles : Boolean:
    Result := fraSettings . OpenGeneratedFiles

procedure TOpenapiWizardForm . SetBaseFileName ( AValue : String ):
    edtBaseFileName . FileName := aValue

procedure TOpenapiWizardForm . SetGenerator ( AValue : TOpenAPICodeGen ):
    if FGenerator = AValue then:
        Exit
    FGenerator := AValue
    fraSettings . Generator := AValue
    fraSettings . ShowSettings

procedure TOpenapiWizardForm . SetOpenAPIFileName ( AValue : String ):
    fraSettings . OpenAPIFileName := aValue

procedure TOpenapiWizardForm . InitFileNameEdits ( const aBaseDir : String ):
    fraSettings . InitFileNameEdits ( aBaseDir )
    edtBaseFileName . InitialDir := aBaseDir

end.
