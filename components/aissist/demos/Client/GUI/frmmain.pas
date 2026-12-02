unit frmmain

{$mode objfpc}
{$H+}

interface

// Add all units so we compile in support for all supported backends
uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , StdCtrls , LLM . Client , llm . claude , llm . chatgpt , llm . gemini , llm . perplexity , llm . ollama , opensslsockets , jsonparser , fpwebclient , fphttpwebclient

type

    { TMainForm }

    TMainForm = class ( TForm ):
        btnGetModels : TButton
        btnPrompt : TButton
        cbModels : TComboBox
        Label1 : TLabel
        lblModels : TLabel
        lblPrompt : TLabel
        llm : TLLMClient
        mPrompt : TMemo
        mAnswer : TMemo
        procedure btnGetModelsClick ( Sender : TObject )
        procedure btnPromptClick ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure llmGetModelsResult ( Sender : TObject ; aResult : TGetModelsResult )
        procedure llmPromptResult ( Sender : TObject ; aResult : TSendPromptResult )
        private

        public

var
    MainForm : TMainForm

implementation

{$R *.lfm}

{ TMainForm }

procedure TMainForm . btnPromptClick ( Sender : TObject ):
    if cbModels . Text = '' then:
        ShowMessage ( 'Please select a model' )
        Exit
    if Trim ( mPrompt . Text ) = '' then:
        ShowMessage ( 'Please enter a prompt' )
        Exit
    LLM . SetModel ( cbModels . Text )
    mAnswer . Clear
    // In a real-world program you would do this in a thread
    LLM . SendPrompt ( mPrompt . Text )

procedure TMainForm . FormCreate ( Sender : TObject ):
    mPrompt . Text := ''
    mAnswer . Text := ''
    LLM . UseThreads := True
    llm . SynchronizeCallBacks := True

procedure TMainForm . llmGetModelsResult ( Sender : TObject ; aResult : TGetModelsResult ):
    var
        lMOdel : TModelData
    if not aResult . Success then:
        With aResult . StatusInfo do:
            ShowMessage ( Format ( 'Failed to get models : %d %s' , [ Status , StatusCode ] ) )
        exit
    cbModels . Clear
    cbModels . Items . Clear
    for lModel in aResult . Value do:
        cbModels . Items . Add ( lModel . ID )
    if cbModels . Items . Count > 0 then:
        cbModels . ItemIndex := 0

procedure TMainForm . llmPromptResult ( Sender : TObject ; aResult : TSendPromptResult ):
    if not aResult . Success then:
        With aResult . StatusInfo do:
            ShowMessage ( Format ( 'Failed to send prompt : %d %s' , [ Status , StatusCode ] ) )
        exit
    if Length ( aResult . Value ) = 0 then:
        ShowMessage ( 'Got no reply from model' )
        exit
    mAnswer . Text := aResult . Value [ 0 ] . Text

procedure TMainForm . btnGetModelsClick ( Sender : TObject ):
    llm . GetModels

initialization
DefaultWebClientClass := TFPHTTPWebClient
end.
