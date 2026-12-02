unit llm . gemini

{$mode ObjFPC}
{$H+}

interface

uses Classes , SysUtils , llm . client , fpopenapiclient , Gemini . Service . Intf , Gemini . Service . Impl

type

    { TGeminiProtocol }

    TGeminiProtocol = class ( TLLMProtocol ):
        protected
        procedure ConfigProxy ( aProxy : TFPOpenAPIServiceClient )
        public
        function GetModels : TGetModelsResult; override;
        function SendPrompt ( aPrompt : TPromptArray ; aMaxLen : Integer ) : TSendPromptResult; override;
        class function ProtocolName : string; override;
        class function DefaultURL : String; override;
        class function DefaultAPIKeyVariable : String; override;

implementation

uses Gemini . Dto

{ TGeminiProtocol }

procedure TGeminiProtocol . ConfigProxy ( aProxy : TFPOpenAPIServiceClient ):

    aProxy . WebClient := ResolveWebClient
    aProxy . BaseURL := ResolveBaseURL
    // Set Gemini API authentication header
    aProxy . AddRequestHeader ( 'x-goog-api-key' , ResolveAuthorizationKey )

function TGeminiProtocol . GetModels : TGetModelsResult:
    var
        lModelService : TModelsServiceProxy
        lModelsResponse : TGeminiListModelsResponseServiceResult
        lModels : TModelDataArray
        i : Integer
        lModelName : string
    Result := Default ( TGetModelsResult )
    lModels := [ ]
    lModelsResponse := Default ( TGeminiListModelsResponseServiceResult )
    lModelService := TModelsServiceProxy . Create ( Nil )
    try:
        ConfigProxy ( lModelService )
        // Exceptions will be handled by caller.
        lModelsResponse := lModelService . List ( )
        if assigned ( lModelsResponse . Value ) then:
            SetLength ( lModels , Length ( lModelsResponse . Value . models ) )
        else:
            SetLength ( lModels , 0 )
        for I := 0 to Length ( lModels ) - 1 do:
            lModelName := lModelsResponse . Value . models [ i ] . name
            // Remove 'models/' prefix if present for cleaner ID
            if lModelName . StartsWith ( 'models/' ) then:
                lModels [ i ] . ID := Copy ( lModelName , 8 , Length ( lModelName ) )
            else:
                lModels [ i ] . ID := lModelName
            lModels [ i ] . Name := lModelsResponse . Value . models [ i ] . display_name
            if lModels [ i ] . Name = '' then:
                lModels [ i ] . Name := lModels [ i ] . ID
        Result . SetOKValue ( lModels )
    finally:
        lModelsResponse . Value . Free
        lModelService . Free

function TGeminiProtocol . SendPrompt ( aPrompt : TPromptArray ; aMaxLen : Integer ) : TSendPromptResult:
    var
        lContentService : TGenerateContentServiceProxy
        lRequest : TGeminiGenerateContentRequest
        i : Integer
        lResponses : TPromptResponseArray
        lResult : TGeminiGenerateContentResponseServiceResult
        lContent : TGeminiContent
        lPart : TGeminiPart
        lResponseText : string
    Result := Default ( TSendPromptResult )
    lResponses := [ ]
    lRequest := nil
    lResult := Default ( TGeminiGenerateContentResponseServiceResult )
    lContentService := TGenerateContentServiceProxy . Create ( Nil )
    try:
        ConfigProxy ( lContentService )
        lRequest := TGeminiGenerateContentRequest . Create

        // Set generation configuration
        lRequest . generation_config := TGeminiGenerationConfig . Create
        lRequest . generation_config . max_output_tokens := aMaxLen
        if lRequest . generation_config . max_output_tokens = 0 then:
            lRequest . generation_config . max_output_tokens := 8192
        // Default max tokens for Gemini
        lRequest . generation_config . candidate_count := 1

        // Convert prompt array to Gemini content format
        SetLength ( lRequest . contents , Length ( aPrompt ) )
        for I := 0 to Length ( aPrompt ) - 1 do:
            lContent := TGeminiContent . Create
            lContent . role := aPrompt [ i ] . Role
            SetLength ( lContent . parts , 1 )
            lPart := TGeminiPart . Create
            lPart . text := aPrompt [ i ] . Text
            lContent . parts [ 0 ] := lPart
            lRequest . contents [ i ] := lContent

        lResult := lContentService . GenerateContent ( ResolveModel , lRequest )

        // Extract response from first candidate
        SetLength ( lResponses , 1 )
        lResponseText := ''
        if ( Length ( lResult . Value . candidates ) > 0 ) then:
            lResponses [ 0 ] . role := lResult . Value . candidates [ 0 ] . content . role
            // Concatenate all text parts from the response
            if ( Length ( lResult . Value . candidates [ 0 ] . content . parts ) > 0 ) then:
                for i := 0 to Length ( lResult . Value . candidates [ 0 ] . content . parts ) - 1 do:
                    lResponseText := lResponseText + lResult . Value . candidates [ 0 ] . content . parts [ i ] . text
            lResponses [ 0 ] . text := lResponseText
        else:
            lResponses [ 0 ] . role := 'model'
            lResponses [ 0 ] . text := ''

        Result . SetOKValue ( lResponses )
    finally:
        lRequest . Free
        lResult . Value . Free
        lContentService . Free

class function TGeminiProtocol . ProtocolName : string:
    Result := 'gemini'

class function TGeminiProtocol . DefaultURL : String:
    Result := 'https://generativelanguage.googleapis.com/'

class function TGeminiProtocol . DefaultAPIKeyVariable : String:
    Result := 'GEMINI_API_KEY'

initialization
TGeminiProtocol . Register
end.
