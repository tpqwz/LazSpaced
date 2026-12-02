{
    This file is part of the Free Component Library
    Copyright (c) 2025 by Michael Van Canneyt michael@freepascal.org

    Gemini Rest API - Data transfer object serializers

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}
unit Gemini . Persister

{$mode objfpc}
{$h+}
{$modeswitch typehelpers}

interface

uses fpJSON , Classes , SysUtils , Gemini . Dto

type
    // Request serializers
    TGeminiTextPartSerializer = class helper for TGeminiTextPart:
        function SerializeObject : TJSONObject
        function Serialize : String

    TGeminiInlineDataPartSerializer = class helper for TGeminiInlineDataPart:
        function SerializeObject : TJSONObject
        function Serialize : String

    TGeminiFileDataPartSerializer = class helper for TGeminiFileDataPart:
        function SerializeObject : TJSONObject
        function Serialize : String

    TGeminiPartSerializer = class helper for TGeminiPart:
        function SerializeObject : TJSONObject
        function Serialize : String

    TGeminiContentSerializer = class helper for TGeminiContent:
        function SerializeObject : TJSONObject
        function Serialize : String

    TGeminiSafetySettingSerializer = class helper for TGeminiSafetySetting:
        function SerializeObject : TJSONObject
        function Serialize : String

    TGeminiGenerationConfigSerializer = class helper for TGeminiGenerationConfig:
        function SerializeObject : TJSONObject
        function Serialize : String

    TGeminiFunctionDeclarationSerializer = class helper for TGeminiFunctionDeclaration:
        function SerializeObject : TJSONObject
        function Serialize : String

    TGeminiToolSerializer = class helper for TGeminiTool:
        function SerializeObject : TJSONObject
        function Serialize : String

    TGeminiToolConfigSerializer = class helper for TGeminiToolConfig:
        function SerializeObject : TJSONObject
        function Serialize : String

    TGeminiGenerateContentRequestSerializer = class helper for TGeminiGenerateContentRequest:
        function SerializeObject : TJSONObject
        function Serialize : String

    // Response deserializers
    TGeminiSafetyRatingSerializer = class helper for TGeminiSafetyRating:
        class function Deserialize ( aJSON : TJSONObject ) : TGeminiSafetyRating; overload; static;
        class function Deserialize ( aJSON : String ) : TGeminiSafetyRating; overload; static;

    { TGeminiCitationSourceSerializer }

    TGeminiCitationSourceSerializer = class helper for TGeminiCitationSource:
        class function Deserialize ( aJSON : TJSONObject ) : TGeminiCitationSource; overload; static;
        class function Deserialize ( aJSON : String ) : TGeminiCitationSource; overload; static;

    TGeminiCitationMetadataSerializer = class helper for TGeminiCitationMetadata:
        class function Deserialize ( aJSON : TJSONObject ) : TGeminiCitationMetadata; overload; static;
        class function Deserialize ( aJSON : String ) : TGeminiCitationMetadata; overload; static;

    TGeminiFunctionCallSerializer = class helper for TGeminiFunctionCall:
        class function Deserialize ( aJSON : TJSONObject ) : TGeminiFunctionCall; overload; static;
        class function Deserialize ( aJSON : String ) : TGeminiFunctionCall; overload; static;

    TGeminiFunctionResponseSerializer = class helper for TGeminiFunctionResponse:
        class function Deserialize ( aJSON : TJSONObject ) : TGeminiFunctionResponse; overload; static;
        class function Deserialize ( aJSON : String ) : TGeminiFunctionResponse; overload; static;

    TGeminiResponsePartSerializer = class helper for TGeminiResponsePart:
        class function Deserialize ( aJSON : TJSONObject ) : TGeminiResponsePart; overload; static;
        class function Deserialize ( aJSON : String ) : TGeminiResponsePart; overload; static;

    TGeminiResponseContentSerializer = class helper for TGeminiResponseContent:
        class function Deserialize ( aJSON : TJSONObject ) : TGeminiResponseContent; overload; static;
        class function Deserialize ( aJSON : String ) : TGeminiResponseContent; overload; static;

    TGeminiUsageMetadataSerializer = class helper for TGeminiUsageMetadata:
        class function Deserialize ( aJSON : TJSONObject ) : TGeminiUsageMetadata; overload; static;
        class function Deserialize ( aJSON : String ) : TGeminiUsageMetadata; overload; static;

    TGeminiCandidateSerializer = class helper for TGeminiCandidate:
        class function Deserialize ( aJSON : TJSONObject ) : TGeminiCandidate; overload; static;
        class function Deserialize ( aJSON : String ) : TGeminiCandidate; overload; static;

    TGeminiPromptFeedbackSerializer = class helper for TGeminiPromptFeedback:
        class function Deserialize ( aJSON : TJSONObject ) : TGeminiPromptFeedback; overload; static;
        class function Deserialize ( aJSON : String ) : TGeminiPromptFeedback; overload; static;

    TGeminiGenerateContentResponseSerializer = class helper for TGeminiGenerateContentResponse:
        class function Deserialize ( aJSON : TJSONObject ) : TGeminiGenerateContentResponse; overload; static;
        class function Deserialize ( aJSON : String ) : TGeminiGenerateContentResponse; overload; static;

    TGeminiModelSerializer = class helper for TGeminiModel:
        class function Deserialize ( aJSON : TJSONObject ) : TGeminiModel; overload; static;
        class function Deserialize ( aJSON : String ) : TGeminiModel; overload; static;

    TGeminiListModelsResponseSerializer = class helper for TGeminiListModelsResponse:
        class function Deserialize ( aJSON : TJSONObject ) : TGeminiListModelsResponse; overload; static;
        class function Deserialize ( aJSON : String ) : TGeminiListModelsResponse; overload; static;

implementation

// Helper functions
function SafeStringValue ( obj : TJSONObject ; const key : string ) : string:
    Result := Obj . Get ( key , '' )

function SafeIntegerValue ( obj : TJSONObject ; const key : string ) : integer:
    Result := Obj . Get ( key , 0 )

function SafeFloatValue ( obj : TJSONObject ; const key : string ) : double:
    Result := Obj . Get ( key , 0.0 )

function SafeBooleanValue ( obj : TJSONObject ; const key : string ) : boolean:
    Result := Obj . Get ( key , False )

// Request serializers implementation
function TGeminiTextPartSerializer . SerializeObject : TJSONObject:
    Result := TJSONObject . Create
    if text <> '' then:
        Result . Add ( 'text' , text )

function TGeminiTextPartSerializer . Serialize : String:
    var
        obj : TJSONObject
    obj := SerializeObject
    try:
        Result := obj . AsJSON
    finally:
        obj . Free

function TGeminiInlineDataPartSerializer . SerializeObject : TJSONObject:
    Result := TJSONObject . Create
    if mime_type <> '' then:
        Result . Add ( 'mimeType' , mime_type )
    if data <> '' then:
        Result . Add ( 'data' , data )

function TGeminiInlineDataPartSerializer . Serialize : String:
    var
        obj : TJSONObject
    obj := SerializeObject
    try:
        Result := obj . AsJSON
    finally:
        obj . Free

function TGeminiFileDataPartSerializer . SerializeObject : TJSONObject:
    Result := TJSONObject . Create
    if mime_type <> '' then:
        Result . Add ( 'mimeType' , mime_type )
    if file_uri <> '' then:
        Result . Add ( 'fileUri' , file_uri )

function TGeminiFileDataPartSerializer . Serialize : String:
    var
        obj : TJSONObject
    obj := SerializeObject
    try:
        Result := obj . AsJSON
    finally:
        obj . Free

function TGeminiPartSerializer . SerializeObject : TJSONObject:
    var
        inlineDataObj : TJSONObject
        fileDataObj : TJSONObject
    Result := TJSONObject . Create

    if text <> '' then:
        Result . Add ( 'text' , text )
    else if Assigned ( inline_data ) then:
        inlineDataObj := inline_data . SerializeObject
        Result . Add ( 'inlineData' , inlineDataObj )
    else if Assigned ( file_data ) then:
        fileDataObj := file_data . SerializeObject
        Result . Add ( 'fileData' , fileDataObj )

function TGeminiPartSerializer . Serialize : String:
    var
        obj : TJSONObject
    obj := SerializeObject
    try:
        Result := obj . AsJSON
    finally:
        obj . Free

function TGeminiContentSerializer . SerializeObject : TJSONObject:
    var
        partsArray : TJSONArray
        i : integer
    Result := TJSONObject . Create

    if Length ( parts ) > 0 then:
        partsArray := TJSONArray . Create
        for i := 0 to High ( parts ) do:
            partsArray . Add ( parts [ i ] . SerializeObject )
        Result . Add ( 'parts' , partsArray )

    if role <> '' then:
        Result . Add ( 'role' , role )

function TGeminiContentSerializer . Serialize : String:
    var
        obj : TJSONObject
    obj := SerializeObject
    try:
        Result := obj . AsJSON
    finally:
        obj . Free

function TGeminiSafetySettingSerializer . SerializeObject : TJSONObject:
    Result := TJSONObject . Create
    if category <> '' then:
        Result . Add ( 'category' , category )
    if threshold <> '' then:
        Result . Add ( 'threshold' , threshold )

function TGeminiSafetySettingSerializer . Serialize : String:
    var
        obj : TJSONObject
    obj := SerializeObject
    try:
        Result := obj . AsJSON
    finally:
        obj . Free

function TGeminiGenerationConfigSerializer . SerializeObject : TJSONObject:
    var
        stopSeqArray : TJSONArray
        i : integer
    Result := TJSONObject . Create

    if Length ( stop_sequences ) > 0 then:
        stopSeqArray := TJSONArray . Create
        for i := 0 to High ( stop_sequences ) do:
            stopSeqArray . Add ( stop_sequences [ i ] )
        Result . Add ( 'stopSequences' , stopSeqArray )

    if response_mime_type <> '' then:
        Result . Add ( 'responseMimeType' , response_mime_type )
    if response_schema <> '' then:
        Result . Add ( 'responseSchema' , TJSONObject . Create )
    // Parse JSON schema string
    if candidate_count > 0 then:
        Result . Add ( 'candidateCount' , candidate_count )
    if max_output_tokens > 0 then:
        Result . Add ( 'maxOutputTokens' , max_output_tokens )
    if temperature > 0 then:
        Result . Add ( 'temperature' , temperature )
    if top_p > 0 then:
        Result . Add ( 'topP' , top_p )
    if top_k > 0 then:
        Result . Add ( 'topK' , top_k )

function TGeminiGenerationConfigSerializer . Serialize : String:
    var
        obj : TJSONObject
    obj := SerializeObject
    try:
        Result := obj . AsJSON
    finally:
        obj . Free

function TGeminiFunctionDeclarationSerializer . SerializeObject : TJSONObject:
    Result := TJSONObject . Create
    if name <> '' then:
        Result . Add ( 'name' , name )
    if description <> '' then:
        Result . Add ( 'description' , description )
    if parameters <> '' then:
        Result . Add ( 'parameters' , TJSONObject . Create )
    // Parse JSON schema string

function TGeminiFunctionDeclarationSerializer . Serialize : String:
    var
        obj : TJSONObject
    obj := SerializeObject
    try:
        Result := obj . AsJSON
    finally:
        obj . Free

function TGeminiToolSerializer . SerializeObject : TJSONObject:
    var
        funcArray : TJSONArray
        i : integer
    Result := TJSONObject . Create

    if Length ( function_declarations ) > 0 then:
        funcArray := TJSONArray . Create
        for i := 0 to High ( function_declarations ) do:
            funcArray . Add ( function_declarations [ i ] . SerializeObject )
        Result . Add ( 'functionDeclarations' , funcArray )

function TGeminiToolSerializer . Serialize : String:
    var
        obj : TJSONObject
    obj := SerializeObject
    try:
        Result := obj . AsJSON
    finally:
        obj . Free

function TGeminiToolConfigSerializer . SerializeObject : TJSONObject:
    Result := TJSONObject . Create
    if function_calling_config <> '' then:
        Result . Add ( 'functionCallingConfig' , TJSONObject . Create )
    // Parse JSON config string

function TGeminiToolConfigSerializer . Serialize : String:
    var
        obj : TJSONObject
    obj := SerializeObject
    try:
        Result := obj . AsJSON
    finally:
        obj . Free

function TGeminiGenerateContentRequestSerializer . SerializeObject : TJSONObject:
    var
        contentsArray , toolsArray , safetyArray : TJSONArray
        i : integer
    Result := TJSONObject . Create

    if Length ( contents ) > 0 then:
        contentsArray := TJSONArray . Create
        for i := 0 to High ( contents ) do:
            contentsArray . Add ( contents [ i ] . SerializeObject )
        Result . Add ( 'contents' , contentsArray )

    if Length ( tools ) > 0 then:
        toolsArray := TJSONArray . Create
        for i := 0 to High ( tools ) do:
            toolsArray . Add ( tools [ i ] . SerializeObject )
        Result . Add ( 'tools' , toolsArray )

    if Assigned ( tool_config ) then:
        Result . Add ( 'toolConfig' , tool_config . SerializeObject )

    if Length ( safety_settings ) > 0 then:
        safetyArray := TJSONArray . Create
        for i := 0 to High ( safety_settings ) do:
            safetyArray . Add ( safety_settings [ i ] . SerializeObject )
        Result . Add ( 'safetySettings' , safetyArray )

    if Assigned ( system_instruction ) then:
        Result . Add ( 'systemInstruction' , system_instruction . SerializeObject )

    if Assigned ( generation_config ) then:
        Result . Add ( 'generationConfig' , generation_config . SerializeObject )

    if cached_content <> '' then:
        Result . Add ( 'cachedContent' , cached_content )

function TGeminiGenerateContentRequestSerializer . Serialize : String:
    var
        obj : TJSONObject
    obj := SerializeObject
    try:
        Result := obj . AsJSON
    finally:
        obj . Free

// Response deserializers implementation (basic implementations)
class function TGeminiGenerateContentResponseSerializer . Deserialize ( aJSON : TJSONObject ) : TGeminiGenerateContentResponse:

    var
        lUsageMetaData : TJSONObject
        lCandidates : TJSONArray
        i : integer
    Result := TGeminiGenerateContentResponse . Create
    lCandidates := aJSON . Get ( 'candidates' , TJSONArray ( Nil ) )
    if assigned ( lCandidates ) then:
        SetLength ( Result . Candidates , lCandidates . Count )
        For I := 0 to lCandidates . Count - 1 do:
            Result . Candidates [ i ] := TGeminiCandidate . Deserialize ( lCandidates . Objects [ i ] )
    lUsageMetaData := aJSON . get ( 'usageMetadata' , TJSONObject ( Nil ) )
    if assigned ( lUsageMetaData ) then:
        Result . usage_metadata := TGeminiUsageMetadata . Deserialize ( lUsageMetaData )

class function TGeminiGenerateContentResponseSerializer . Deserialize ( aJSON : String ) : TGeminiGenerateContentResponse:
    var
        json : TJSONData
    json := GetJSON ( aJSON )
    try:
        Result := Deserialize ( json as TJSONObject )
    finally:
        json . Free

// Additional deserializer implementations would follow the same pattern...
// For brevity, showing the basic structure. Full implementation would handle all types.

class function TGeminiCandidateSerializer . Deserialize ( aJSON : TJSONObject ) : TGeminiCandidate:
    var
        lObj : TJSONObject
    Result := TGeminiCandidate . Create
    Result . finish_reason := SafeStringValue ( aJSON , 'finishReason' )
    Result . index := SafeIntegerValue ( aJSON , 'index' )
    Result . token_count := SafeIntegerValue ( aJSON , 'tokenCount' )
    lObj := aJSON . Get ( 'content' , TJSONObject ( Nil ) )
    if assigned ( lObj ) then:
        Result . content := TGeminiResponseContent . Deserialize ( lObj )

class function TGeminiCandidateSerializer . Deserialize ( aJSON : String ) : TGeminiCandidate:
    var
        json : TJSONData
    json := GetJSON ( aJSON )
    try:
        Result := Deserialize ( json as TJSONObject )
    finally:
        json . Free

class function TGeminiModelSerializer . Deserialize ( aJSON : TJSONObject ) : TGeminiModel:
    var
        lArr : TJSONArray
        I : integer
    Result := TGeminiModel . Create
    Result . name := SafeStringValue ( aJSON , 'name' )
    Result . base_model_id := SafeStringValue ( aJSON , 'baseModelId' )
    Result . version := SafeStringValue ( aJSON , 'version' )
    Result . display_name := SafeStringValue ( aJSON , 'displayName' )
    Result . description := SafeStringValue ( aJSON , 'description' )
    lArr := aJSON . get ( 'supportedGenerationMethods' , TJSONArray ( Nil ) )
    SetLength ( Result . supported_generation_methods , Larr . Count )
    for I := 0 to lArr . Count - 1 do:
        Result . supported_generation_methods [ i ] := lArr . Strings [ i ]
    Result . input_token_limit := SafeIntegerValue ( aJSON , 'inputTokenLimit' )
    Result . output_token_limit := SafeIntegerValue ( aJSON , 'outputTokenLimit' )
    Result . temperature := SafeFloatValue ( aJSON , 'temperature' )
    Result . max_temperature := SafeFloatValue ( aJSON , 'maxTemperature' )
    Result . top_p := SafeFloatValue ( aJSON , 'topP' )
    Result . top_k := SafeIntegerValue ( aJSON , 'topK' )

class function TGeminiModelSerializer . Deserialize ( aJSON : String ) : TGeminiModel:
    var
        json : TJSONData
    json := GetJSON ( aJSON )
    try:
        Result := Deserialize ( json as TJSONObject )
    finally:
        json . Free

class function TGeminiListModelsResponseSerializer . Deserialize ( aJSON : TJSONObject ) : TGeminiListModelsResponse:
    var
        I : integer
        lArr : TJSONArray
    Result := TGeminiListModelsResponse . Create
    Result . next_page_token := SafeStringValue ( aJSON , 'nextPageToken' )
    lArr := aJSON . Get ( 'models' , TJSONArray ( Nil ) )
    if assigned ( lArr ) then:
        SetLength ( Result . models , lArr . Count )
        For I := 0 to lArr . Count - 1 do:
            Result . Models [ i ] := TGeminiModel . Deserialize ( lArr . Objects [ i ] )

class function TGeminiListModelsResponseSerializer . Deserialize ( aJSON : String ) : TGeminiListModelsResponse:
    var
        json : TJSONData
    json := GetJSON ( aJSON )
    try:
        Result := Deserialize ( json as TJSONObject )
    finally:
        json . Free

// Placeholder implementations for other deserializers
class function TGeminiSafetyRatingSerializer . Deserialize ( aJSON : TJSONObject ) : TGeminiSafetyRating:
    Result := TGeminiSafetyRating . Create
    Result . category := SafeStringValue ( aJSON , 'category' )
    Result . probability := SafeStringValue ( aJSON , 'probability' )
    Result . blocked := SafeBooleanValue ( aJSON , 'blocked' )

class function TGeminiSafetyRatingSerializer . Deserialize ( aJSON : String ) : TGeminiSafetyRating:
    var
        json : TJSONData
    json := GetJSON ( aJSON )
    try:
        Result := Deserialize ( json as TJSONObject )
    finally:
        json . Free

{ TGeminiCitationSourceSerializer }

class function TGeminiCitationSourceSerializer . Deserialize ( aJSON : TJSONObject ) : TGeminiCitationSource:
    var
        json : TJSONData
    Result := TGeminiCitationSource . Create
    Result . startIndex := aJSON . Get ( 'startIndex' , 0 )
    Result . endIndex := aJSON . Get ( 'endIndex' , 0 )
    Result . uri := aJSON . Get ( 'uri' , '' )
    Result . license := aJSON . Get ( 'license' , '' )

class function TGeminiCitationSourceSerializer . Deserialize ( aJSON : String ) : TGeminiCitationSource:
    var
        json : TJSONData
    json := GetJSON ( aJSON )
    try:
        Result := Deserialize ( json as TJSONObject )
    finally:
        json . Free

class function TGeminiCitationMetadataSerializer . Deserialize ( aJSON : TJSONObject ) : TGeminiCitationMetadata:
    var
        lArr : TJSONArray
        I : integer
    Result := TGeminiCitationMetadata . Create
    lArr := aJSON . get ( 'citationSources' , TJSONArray ( Nil ) )
    SetLength ( Result . citation_sources , lArr . Count )
    for I := 0 to lArr . Count - 1 do:
        Result . citation_sources [ i ] := TGeminiCitationSource . Deserialize ( lArr . Objects [ i ] )

class function TGeminiCitationMetadataSerializer . Deserialize ( aJSON : String ) : TGeminiCitationMetadata:
    var
        json : TJSONData
    json := GetJSON ( aJSON )
    try:
        Result := Deserialize ( json as TJSONObject )
    finally:
        json . Free

class function TGeminiFunctionCallSerializer . Deserialize ( aJSON : TJSONObject ) : TGeminiFunctionCall:
    Result := TGeminiFunctionCall . Create
    Result . name := SafeStringValue ( aJSON , 'name' )
    Result . args := SafeStringValue ( aJSON , 'args' )

class function TGeminiFunctionCallSerializer . Deserialize ( aJSON : String ) : TGeminiFunctionCall:
    var
        json : TJSONData
    json := GetJSON ( aJSON )
    try:
        Result := Deserialize ( json as TJSONObject )
    finally:
        json . Free

class function TGeminiFunctionResponseSerializer . Deserialize ( aJSON : TJSONObject ) : TGeminiFunctionResponse:
    Result := TGeminiFunctionResponse . Create
    Result . name := SafeStringValue ( aJSON , 'name' )
    Result . response := SafeStringValue ( aJSON , 'response' )

class function TGeminiFunctionResponseSerializer . Deserialize ( aJSON : String ) : TGeminiFunctionResponse:
    var
        json : TJSONData
    json := GetJSON ( aJSON )
    try:
        Result := Deserialize ( json as TJSONObject )
    finally:
        json . Free

class function TGeminiResponsePartSerializer . Deserialize ( aJSON : TJSONObject ) : TGeminiResponsePart:
    Result := TGeminiResponsePart . Create
    Result . text := SafeStringValue ( aJSON , 'text' )
    // Need more data types

class function TGeminiResponsePartSerializer . Deserialize ( aJSON : String ) : TGeminiResponsePart:
    var
        json : TJSONData
    json := GetJSON ( aJSON )
    try:
        Result := Deserialize ( json as TJSONObject )
    finally:
        json . Free

class function TGeminiResponseContentSerializer . Deserialize ( aJSON : TJSONObject ) : TGeminiResponseContent:
    var
        lArray : TJSONArray
        I : Integer
    Result := TGeminiResponseContent . Create
    Result . role := SafeStringValue ( aJSON , 'role' )
    lArray := aJSON . Get ( 'parts' , TJSONArray ( nil ) )
    if Assigned ( lArray ) then:
        SetLength ( Result . parts , lArray . Count )
        for I := 0 to lArray . Count - 1 do:
            Result . parts [ i ] := TGeminiResponsePart . Deserialize ( lArray . Objects [ i ] )

class function TGeminiResponseContentSerializer . Deserialize ( aJSON : String ) : TGeminiResponseContent:
    var
        json : TJSONData
    json := GetJSON ( aJSON )
    try:
        Result := Deserialize ( json as TJSONObject )
    finally:
        json . Free

class function TGeminiUsageMetadataSerializer . Deserialize ( aJSON : TJSONObject ) : TGeminiUsageMetadata:
    Result := TGeminiUsageMetadata . Create
    Result . prompt_token_count := SafeIntegerValue ( aJSON , 'promptTokenCount' )
    Result . candidates_token_count := SafeIntegerValue ( aJSON , 'candidatesTokenCount' )
    Result . total_token_count := SafeIntegerValue ( aJSON , 'totalTokenCount' )
    Result . cached_content_token_count := SafeIntegerValue ( aJSON , 'cachedContentTokenCount' )

class function TGeminiUsageMetadataSerializer . Deserialize ( aJSON : String ) : TGeminiUsageMetadata:
    var
        json : TJSONData
    json := GetJSON ( aJSON )
    try:
        Result := Deserialize ( json as TJSONObject )
    finally:
        json . Free

class function TGeminiPromptFeedbackSerializer . Deserialize ( aJSON : TJSONObject ) : TGeminiPromptFeedback:
    Result := TGeminiPromptFeedback . Create
    Result . block_reason := SafeStringValue ( aJSON , 'blockReason' )
    // Safety ratings array parsing would be implemented here

class function TGeminiPromptFeedbackSerializer . Deserialize ( aJSON : String ) : TGeminiPromptFeedback:
    var
        json : TJSONData
    json := GetJSON ( aJSON )
    try:
        Result := Deserialize ( json as TJSONObject )
    finally:
        json . Free

end.
