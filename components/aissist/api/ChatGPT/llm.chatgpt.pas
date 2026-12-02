unit llm . chatgpt

{$mode ObjFPC}
{$H+}

interface

uses Classes , SysUtils , llm . client , fpopenapiclient , chatgpt . Service . Intf , chatgpt . Service . Impl

type

    { TChatGPTProtocol }

    TChatGPTProtocol = class ( TLLMProtocol ):
        protected
        procedure ConfigProxy ( aProxy : TFPOpenAPIServiceClient ); virtual;
        function ConvertPromptArrayToString ( aPrompt : TPromptArray ) : string; virtual;
        public
        function GetModels : TGetModelsResult; override;
        function SendPrompt ( aPrompt : TPromptArray ; aMaxLen : Integer ) : TSendPromptResult; override;
        class function ProtocolName : string; override;
        class function DefaultURL : String; override;
        class function DefaultAPIKeyVariable : String; override;

implementation

uses chatgpt . Dto

{ TChatGPTProtocol }

procedure TChatGPTProtocol . ConfigProxy ( aProxy : TFPOpenAPIServiceClient ):

    aProxy . WebClient := ResolveWebClient
    aProxy . BaseURL := ResolveBaseURL
    // Set OpenAI API authentication header
    aProxy . AddRequestHeader ( 'Authorization' , 'Bearer ' + ResolveAuthorizationKey )

function TChatGPTProtocol . ConvertPromptArrayToString ( aPrompt : TPromptArray ) : string:
    var
        i : Integer
        lPromptText : string
    lPromptText := ''
    for i := 0 to Length ( aPrompt ) - 1 do:
        if aPrompt [ i ] . Role = 'user' then:
            lPromptText := lPromptText + 'Human: ' + aPrompt [ i ] . Text + #10
        else if aPrompt [ i ] . Role = 'assistant' then:
            lPromptText := lPromptText + 'Assistant: ' + aPrompt [ i ] . Text + #10
        else if aPrompt [ i ] . Role = 'system' then:
            lPromptText := lPromptText + aPrompt [ i ] . Text + #10
        else:
            lPromptText := lPromptText + aPrompt [ i ] . Text + #10

    // Add prompt for assistant response if the last role wasn't assistant
    if ( Length ( aPrompt ) > 0 ) and ( aPrompt [ Length ( aPrompt ) - 1 ] . Role <> 'assistant' ) then:
        lPromptText := lPromptText + 'Assistant:'

    Result := lPromptText

function TChatGPTProtocol . GetModels : TGetModelsResult:
    var
        lModelService : TModelsServiceProxy
        lModelsResponse : TModelsServiceResult
        lModels : TModelDataArray
        i : Integer
    Result := Default ( TGetModelsResult )
    lModels := [ ]
    lModelsResponse := Default ( TModelsServiceResult )
    lModelService := TModelsServiceProxy . Create ( Nil )
    try:
        ConfigProxy ( lModelService )
        // Exceptions will be handled by caller.
        lModelsResponse := lModelService . Get_models ( )
        if Assigned ( lModelsResponse . Value ) then:
            SetLength ( lModels , Length ( lModelsResponse . Value . data ) )
            for I := 0 to Length ( lModels ) - 1 do:
                lModels [ i ] . ID := lModelsResponse . Value . data [ i ] . id
                lModels [ i ] . Name := lModelsResponse . Value . data [ i ] . id
                // Use ID as name since no display name field
        Result . SetOKValue ( lModels )
    finally:
        lModelsResponse . Value . Free
        lModelService . Free

function TChatGPTProtocol . SendPrompt ( aPrompt : TPromptArray ; aMaxLen : Integer ) : TSendPromptResult:
    var
        lCompletionService : TCompletionsServiceProxy
        lRequest : TCompletionRequest
        lResponses : TPromptResponseArray
        lResult : TCompletionResponseServiceResult
    Result := Default ( TSendPromptResult )
    lResponses := [ ]
    lRequest := nil
    lResult := Default ( TCompletionResponseServiceResult )
    lCompletionService := TCompletionsServiceProxy . Create ( Nil )
    try:
        ConfigProxy ( lCompletionService )
        lRequest := TCompletionRequest . Create

        lRequest . model := ResolveModel
        lRequest . prompt := ConvertPromptArrayToString ( aPrompt )
        lRequest . max_tokens := aMaxLen
        if lRequest . max_tokens = 0 then:
            lRequest . max_tokens := 2048
        // Default max tokens for ChatGPT
        lRequest . temperature := 0.7
        // Default temperature
        lRequest . top_p := 1.0
        // Default top_p
        lRequest . n := 1
        // Number of completions
        lRequest . stream := False
        // Non-streaming response

        lResult := lCompletionService . Post_completions ( lRequest )

        // Extract response from first choice
        SetLength ( lResponses , 1 )
        if ( Length ( lResult . Value . choices ) > 0 ) then:
            lResponses [ 0 ] . role := 'assistant'
            lResponses [ 0 ] . text := lResult . Value . choices [ 0 ] . text
        else:
            lResponses [ 0 ] . role := 'assistant'
            lResponses [ 0 ] . text := ''

        Result . SetOKValue ( lResponses )
    finally:
        lRequest . Free
        lResult . Value . Free
        lCompletionService . Free

class function TChatGPTProtocol . ProtocolName : string:
    Result := 'chatgpt'

class function TChatGPTProtocol . DefaultURL : String:
    Result := 'https://api.openai.com/v1/'

class function TChatGPTProtocol . DefaultAPIKeyVariable : String:
    Result := 'OPENAI_API_KEY'

initialization
TChatGPTProtocol . Register
end.
