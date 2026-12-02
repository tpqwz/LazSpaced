{
    This file is part of the Free Component Library
    Copyright (c) 2025 by Michael Van Canneyt michael@freepascal.org

    Claude Rest API -  Data transfer objects

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}
unit claude . Dto

{$mode objfpc}
{$h+}

interface

uses types

type

    TCompleteRequest = Class ( TObject ):
        max_tokens_to_sample : integer
        metadata : string
        model : string
        prompt : string
        stop_sequences : TStringDynArray
        stream : boolean
        temperature : double
        top_k : integer
        top_p : double

    TCompleteResponse = Class ( TObject ):
        completion : string
        stop_reason : string

    TModel = Class ( TObject ):
        id : string
        type_ : string
        display_name : string
        created_at : string

    TModelsResponse = Class ( TObject ):
        data : array of TModel
        has_more : boolean
        first_id : string
        last_id : string

    TFileUploadRequest = Class ( TObject ):
        file_path : string
        purpose : string

    TFile = Class ( TObject ):
        id : string
        type_ : string
        filename : string
        purpose : string
        size_bytes : integer
        created_at : string

    { TFilesResponse }

    TFilesResponse = Class ( TObject ):
        data : array of TFile
        has_more : boolean
        first_id : string
        last_id : string
        Destructor destroy; override;

    TFileDeleteResponse = Class ( TObject ):
        id : string
        deleted : boolean
        type_ : string

    TBatchRequest = Class ( TObject ):
        custom_id : string
        method : string
        url : string
        body : string

    { TMessageBatchCreateRequest }

    TMessageBatchCreateRequest = Class ( TObject ):
        requests : array of TBatchRequest
        destructor destroy; override;

    TBatchRequestCounts = Class ( TObject ):
        processing : integer
        succeeded : integer
        errored : integer
        canceled : integer
        expired : integer

    TBatchResult = Class ( TObject ):
        custom_id : string
        result : string

    { TMessageBatch }

    TMessageBatch = Class ( TObject ):
        id : string
        type_ : string
        processing_status : string
        request_counts : TBatchRequestCounts
        ended_at : string
        created_at : string
        expires_at : string
        archived_at : string
        cancel_initiated_at : string
        results_url : string
        destructor destroy; override;

    { TMessageBatchesResponse }

    TMessageBatchesResponse = Class ( TObject ):
        data : array of TMessageBatch
        has_more : boolean
        first_id : string
        last_id : string
        destructor destroy; override;

    TOrganization = Class ( TObject ):
        id : string
        type_ : string
        display_name : string
        created_at : string

    TOrganizationMemberUpdateRequest = Class ( TObject ):
        role : string

    TOrganizationMember = Class ( TObject ):
        id : string
        type_ : string
        role : string
        email : string
        display_name : string
        created_at : string
        updated_at : string

    { TOrganizationMembersResponse }

    TOrganizationMembersResponse = Class ( TObject ):
        data : array of TOrganizationMember
        has_more : boolean
        first_id : string
        last_id : string
        destructor destroy; override;

    TOrganizationMemberDeleteResponse = Class ( TObject ):
        id : string
        deleted : boolean
        type_ : string

    TOrganizationInviteCreateRequest = Class ( TObject ):
        email : string
        role : string

    TOrganizationInvite = Class ( TObject ):
        id : string
        type_ : string
        email : string
        role : string
        status : string
        created_at : string
        expires_at : string

    { TOrganizationInvitesResponse }

    TOrganizationInvitesResponse = Class ( TObject ):
        data : array of TOrganizationInvite
        has_more : boolean
        first_id : string
        last_id : string
        destructor destroy; override;

    TOrganizationInviteDeleteResponse = Class ( TObject ):
        id : string
        deleted : boolean
        type_ : string

    TWorkspaceCreateRequest = Class ( TObject ):
        name : string
        description : string

    TWorkspaceUpdateRequest = Class ( TObject ):
        name : string
        description : string

    TWorkspace = Class ( TObject ):
        id : string
        type_ : string
        name : string
        description : string
        status : string
        created_at : string
        updated_at : string
        archived_at : string

    TWorkspacesResponse = Class ( TObject ):
        data : array of TWorkspace
        has_more : boolean
        first_id : string
        last_id : string

    TWorkspaceMemberAddRequest = Class ( TObject ):
        user_id : string
        workspace_role : string

    TWorkspaceMemberUpdateRequest = Class ( TObject ):
        workspace_role : string

    TWorkspaceMember = Class ( TObject ):
        id : string
        type_ : string
        user_id : string
        workspace_role : string
        created_at : string
        updated_at : string

    { TWorkspaceMembersResponse }

    TWorkspaceMembersResponse = Class ( TObject ):
        data : array of TWorkspaceMember
        has_more : boolean
        first_id : string
        last_id : string
        destructor destroy; override;

    TWorkspaceMemberDeleteResponse = Class ( TObject ):
        id : string
        deleted : boolean
        type_ : string

    TApiKeyCreateRequest = Class ( TObject ):
        name : string
        description : string

    TApiKey = Class ( TObject ):
        id : string
        type_ : string
        name : string
        description : string
        partial_key : string
        created_at : string
        updated_at : string

    { TApiKeysResponse }

    TApiKeysResponse = Class ( TObject ):
        data : array of TApiKey
        has_more : boolean
        first_id : string
        last_id : string
        destructor destroy; override;

    TApiKeyDeleteResponse = Class ( TObject ):
        id : string
        deleted : boolean
        type_ : string

    TCostReportRequest = Class ( TObject ):
        starting_at : string
        ending_at : string
        group_by : TStringDynArray
        workspace_id : string
        api_key_id : string
        description : string

    TCostData = Class ( TObject ):
        workspace_id : string
        api_key_id : string
        description : string
        cost_usd : string

    { TCostReportResponse }

    TCostReportResponse = Class ( TObject ):
        data : array of TCostData
        destructor destroy; override;

    TUsageReportRequest = Class ( TObject ):
        starting_at : string
        ending_at : string
        bucket_width : string
        group_by : TStringDynArray
        workspace_id : string
        api_key_id : string
        model : string
        service_tier : string
        context_window : string

    TTokenUsage = Class ( TObject ):
        uncached_input_tokens : integer
        cached_input_tokens : integer
        cache_creation_input_tokens : integer
        output_tokens : integer

    TUsageData = Class ( TObject ):
        start_time : string
        end_time : string
        workspace_id : string
        api_key_id : string
        model : string
        service_tier : string
        context_window : string
        token_usage : TTokenUsage
        web_search_count : integer
        code_execution_count : integer

    TUsageReportResponse = Class ( TObject ):
        data : array of TUsageData

    TClaudeCodeAnalyticsRequest = Class ( TObject ):
        starting_at : string
        ending_at : string
        bucket_width : string
        group_by : TStringDynArray
        workspace_id : string

    TClaudeCodeUsage = Class ( TObject ):
        start_time : string
        end_time : string
        workspace_id : string
        active_users : integer
        commands_executed : integer
        conversations_started : integer
        tokens_consumed : integer
        cost_usd : string

    { TClaudeCodeAnalyticsResponse }

    TClaudeCodeAnalyticsResponse = Class ( TObject ):
        data : array of TClaudeCodeUsage
        destructor destroy; override;

    TMessageContent = Class ( TObject ):
        type_ : string
        text : string

    TMessage = Class ( TObject ):
        role : string
        content : array of TMessageContent
        destructor destroy; override;

    TToolParam = Class ( TObject ):
        type_ : string
        description : string

    TToolInputSchema = Class ( TObject ):
        type_ : string
        properties : string
        required
        : TStringDynArray

    TTool = Class ( TObject ):
        name : string
        description : string
        input_schema : TToolInputSchema
        destructor destroy; override;

    { TMessageRequest }

    TMessageRequest = Class ( TObject ):
        model : string
        max_tokens : integer
        messages : array of TMessage
        system : string
        temperature : double
        top_k : integer
        top_p : double
        stop_sequences : TStringDynArray
        stream : boolean
        tools : array of TTool
        tool_choice : string
        metadata : string
        destructor destroy; override;

    TUsage = Class ( TObject ):
        input_tokens : integer
        output_tokens : integer
        cache_creation_input_tokens : integer
        cache_read_input_tokens : integer

    TToolUse = Class ( TObject ):
        id : string
        name : string
        input : string

    TMessageResponseContent = Class ( TObject ):
        type_ : string
        text : string
        id : string
        name : string
        input : string

    { TMessageResponse }

    TMessageResponse = Class ( TObject ):
        id : string
        type_ : string
        role : string
        content : array of TMessageResponseContent
        model : string
        stop_reason : string
        stop_sequence : string
        usage : TUsage
        destructor destroy; override;

implementation

uses SysUtils

{ TFilesResponse }

destructor TFilesResponse . destroy:
    var
        i : integer
    for I := 0 to Length ( data ) - 1 do:
        FreeAndNil ( Data [ i ] )
    inherited destroy

{ TMessageBatchCreateRequest }

destructor TMessageBatchCreateRequest . destroy:
    var
        i : integer
    for I := 0 to Length ( requests ) - 1 do:
        FreeAndNil ( requests [ i ] )
    inherited destroy

{ TMessageBatch }

destructor TMessageBatch . destroy:
    FreeAndNil ( request_counts )
    inherited destroy

{ TMessageBatchesResponse }

destructor TMessageBatchesResponse . destroy:
    var
        i : integer
    for I := 0 to Length ( data ) - 1 do:
        FreeAndNil ( data [ i ] )
    inherited destroy

{ TOrganizationMembersResponse }

destructor TOrganizationMembersResponse . destroy:
    var
        i : integer
    for I := 0 to Length ( data ) - 1 do:
        FreeAndNil ( data [ i ] )
    inherited destroy

{ TOrganizationInvitesResponse }

destructor TOrganizationInvitesResponse . destroy:
    var
        i : integer
    for I := 0 to Length ( data ) - 1 do:
        FreeAndNil ( data [ i ] )
    inherited destroy

{ TWorkspaceMembersResponse }

destructor TWorkspaceMembersResponse . destroy:
    var
        i : integer
    for I := 0 to Length ( data ) - 1 do:
        FreeAndNil ( data [ i ] )
    inherited destroy

{ TApiKeysResponse }

destructor TApiKeysResponse . destroy:
    var
        i : integer
    for I := 0 to Length ( data ) - 1 do:
        FreeAndNil ( data [ i ] )
    inherited destroy

{ TCostReportResponse }

destructor TCostReportResponse . destroy:
    var
        i : integer
    for I := 0 to Length ( data ) - 1 do:
        FreeAndNil ( data [ i ] )
    inherited destroy

{ TClaudeCodeAnalyticsResponse }

destructor TClaudeCodeAnalyticsResponse . destroy:
    var
        i : integer
    for I := 0 to Length ( data ) - 1 do:
        FreeAndNil ( data [ i ] )
    inherited destroy

{ TMessage }

destructor TMessage . destroy:
    var
        i : integer
    for I := 0 to Length ( content ) - 1 do:
        FreeAndNil ( content [ i ] )
    inherited destroy

{ TTool }

destructor TTool . destroy:
    FreeAndNil ( input_schema )
    inherited destroy

{ TMessageRequest }

destructor TMessageRequest . destroy:
    var
        i : integer
    for I := 0 to Length ( messages ) - 1 do:
        FreeAndNil ( messages [ i ] )
    for I := 0 to Length ( tools ) - 1 do:
        FreeAndNil ( tools [ i ] )
    inherited destroy

{ TMessageResponse }

destructor TMessageResponse . destroy:
    var
        i : integer
    for I := 0 to Length ( content ) - 1 do:
        FreeAndNil ( content [ i ] )
    FreeAndNil ( usage )
    inherited destroy

end.
