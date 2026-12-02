{
    This file is part of the Free Component Library
    Copyright (c) 2025 by Michael Van Canneyt michael@freepascal.org

    ChatGPT Rest API -  Data transfer objects

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}
unit chatgpt . Dto

{$mode objfpc}
{$h+}

interface

uses types

type

    stringArray = Array of string

    TCompletionRequest = Class ( TObject ):
        best_of : integer
        echo : boolean
        frequency_penalty : double
        logit_bias : string
        logprobs : integer
        max_tokens : integer
        model : string
        n : integer
        presence_penalty : double
        prompt : string
        stop : string
        stream : boolean
        suffix : string
        temperature : double
        top_p : double
        user : string

    TNested_choices_items = Class ( TObject ):
        text : string
        index : integer
        logprobs : string
        finish_reason : string
    TNested_choices_itemsArray = Array of TNested_choices_items

    TCompletionResponse_usage = Class ( TObject ):
        prompt_tokens : integer
        completion_tokens : integer
        total_tokens : integer

    { TCompletionResponse }

    TCompletionResponse = Class ( TObject ):
        choices : TNested_choices_itemsArray
        created : integer
        id : string
        model : string
        object_ : string
        usage : TCompletionResponse_usage
        destructor destroy; override;

    TCreateImagesRequest = Class ( TObject ):
        n : integer
        prompt : string
        response_format : string
        size : string
        user : string

    TDeleteFileResponse = Class ( TObject ):
        deleted : boolean
        id : string
        object_ : string

    TDeleteFineTuneResponse = Class ( TObject ):
        deleted : boolean
        id : string
        object_ : string

    TEditRequest = Class ( TObject ):
        input : string
        instruction : string
        model : string
        n : integer
        temperature : double
        top_p : double

    TEditResponse_usage = Class ( TObject ):
        prompt_tokens : integer
        completion_tokens : integer
        total_tokens : integer

    { TEditResponse }

    TEditResponse = Class ( TObject ):
        choices : TNested_choices_itemsArray
        created : integer
        object_ : string
        usage : TEditResponse_usage
        destructor destroy; override;

    TEmbeddingsRequest = Class ( TObject ):
        input : TStringDynArray
        model : string
        user : string

    TNested_data_items = Class ( TObject ):
        url : string
    TNested_data_itemsArray = Array of TNested_data_items

    TEmbeddingsResponse_usage = Class ( TObject ):
        prompt_tokens : integer
        total_tokens : integer

    { TEmbeddingsResponse }

    TEmbeddingsResponse = Class ( TObject ):
        data : TNested_data_itemsArray
        model : string
        object_ : string
        usage : TEmbeddingsResponse_usage
        destructor destroy; override;

    TError_error = Class ( TObject ):
        message : string
        type_ : string
        param : string
        code : string

    { TError }

    TError = Class ( TObject ):
        error : TError_error
        destructor destroy; override;

    { TFileResponse }

    TFileResponse = Class ( TObject ):
        data : TNested_data_itemsArray
        object_ : string
        destructor Destroy; override;

    { TFineTuneEventsResponse }

    TFineTuneEventsResponse = Class ( TObject ):
        data : TNested_data_itemsArray
        object_ : string
        destructor Destroy; override;

    TFineTunesRequest = Class ( TObject ):
        batch_size : integer
        classification_betas : TDoubleDynArray
        classification_n_classes : integer
        classification_positive_class : string
        compute_classification_metrics : boolean
        learning_rate_multiplier : double
        model : string
        n_epochs : integer
        prompt_loss_weight : double
        suffix : string
        training_file : string
        validation_file : string

    TNested_events_items = Class ( TObject ):
        object_ : string
        created_at : integer
        level : string
        message : string

    TNested_events_itemsArray = Array of TNested_events_items
    TFineTunesResponse_hyperparams = Class ( TObject ):
        batch_size : integer
        learning_rate_multiplier : double
        n_epochs : integer
        prompt_loss_weight : double

    TNested_training_files_items = Class ( TObject ):
        id : string
        object_ : string
        bytes : integer
        created_at : integer
        filename : string
        purpose : string
    TNested_training_files_itemsArray = Array of TNested_training_files_items

    { TFineTunesResponse }

    TFineTunesResponse = Class ( TObject ):
        created_at : integer
        events : TNested_events_itemsArray
        fine_tuned_model : string
        hyperparams : TFineTunesResponse_hyperparams
        id : string
        model : string
        object_ : string
        organization_id : string
        result_files : stringArray
        status : string
        training_files : TNested_training_files_itemsArray
        updated_at : integer
        validation_files : stringArray
        destructor destroy; override;

    TGetFineTuneResponse_hyperparams = Class ( TObject ):
        batch_size : integer
        learning_rate_multiplier : double
        n_epochs : integer
        prompt_loss_weight : double

    TNested_result_files_items = Class ( TObject ):
        id : string
        object_ : string
        bytes : integer
        created_at : integer
        filename : string
        purpose : string
    TNested_result_files_itemsArray = Array of TNested_result_files_items

    { TGetFineTuneResponse }

    TGetFineTuneResponse = Class ( TObject ):
        created_at : integer
        events : TNested_events_itemsArray
        fine_tuned_model : string
        hyperparams : TGetFineTuneResponse_hyperparams
        id : string
        model : string
        object_ : string
        organization_id : string
        result_files : TNested_result_files_itemsArray
        status : string
        training_files : TNested_training_files_itemsArray
        updated_at : integer
        validation_files : stringArray
        destructor destroy; override;

    { TGetFineTunesResponse }

    TGetFineTunesResponse = Class ( TObject ):
        data : TNested_data_itemsArray
        object_ : string
        destructor destroy; override;

    TImageEditRequest = Class ( TObject ):
        image : string
        mask : string
        n : integer
        prompt : string
        response_format : string
        size : string
        user : string

    { TImagesResponse }

    TImagesResponse = Class ( TObject ):
        created : integer
        data : TNested_data_itemsArray
        destructor destroy; override;

    TImageValidationRequest = Class ( TObject ):
        image : string
        n : integer
        response_format : string
        size : string
        user : string

    TNested_permission_items = Class ( TObject ):
        id : string
        object_ : string
        created : double
        allow_create_engine : boolean
        allow_sampling : boolean
        allow_logprobs : boolean
        allow_search_indices : boolean
        allow_view : boolean
        allow_fine_tuning : boolean
        organization : string
        group : string
        is_blocking : boolean
    TNested_permission_itemsArray = Array of TNested_permission_items

    { TModel }

    TModel = Class ( TObject ):
        created : double
        id : string
        object_ : string
        owned_by : string
        parent : string
        permission : TNested_permission_itemsArray
        root : string
        destructor Destroy; override;
    TModelArray = Array of TModel

    { TModels }

    TModels = Class ( TObject ):
        data : TModelArray
        object_ : string
        destructor Destroy; override;

    TModerationRequest = Class ( TObject ):
        input : string
        model : string

    T_Nested_results_items__categories = Class ( TObject ):
        hate : boolean
        hate_threatening : boolean
        self_harm : boolean
        sexual : boolean
        sexual_minors : boolean
        violence : boolean
        violence_graphic : boolean

    T_Nested_results_items__category_scores = Class ( TObject ):
        hate : double
        hate_threatening : double
        self_harm : double
        sexual : double
        sexual_minors : double
        violence : double
        violence_graphic : double

    { TNested_results_items }

    TNested_results_items = Class ( TObject ):
        categories : T_Nested_results_items__categories
        category_scores : T_Nested_results_items__category_scores
        flagged : boolean
        destructor destroy; override;

    TNested_results_itemsArray = Array of TNested_results_items

    { TModerationResponse }

    TModerationResponse = Class ( TObject ):
        id : string
        model : string
        results : TNested_results_itemsArray
        destructor destroy; override;

    TRetrieveFileResponse = Class ( TObject ):
        bytes : integer
        created_at : integer
        filename : string
        id : string
        object_ : string
        purpose : string

    TUploadFileRequest = Class ( TObject ):
        file_ : string
        purpose : string

    TUploadFileResponse = Class ( TObject ):
        bytes : integer
        created_at : integer
        filename : string
        id : string
        object_ : string
        purpose : string

implementation

uses sysutils

{ TCompletionResponse }

destructor TCompletionResponse . destroy:
    var
        i : Integer
    for I := 0 to Length ( Choices ) - 1 do:
        FreeAndNil ( Choices [ i ] )
    FreeAndNil ( usage )
    inherited destroy

{ TEditResponse }

destructor TEditResponse . destroy:
    var
        i : Integer
    for I := 0 to Length ( Choices ) - 1 do:
        FreeAndNil ( Choices [ i ] )
    FreeAndNil ( usage )
    inherited destroy

{ TEmbeddingsResponse }

destructor TEmbeddingsResponse . destroy:
    var
        i : Integer
    for I := 0 to Length ( data ) - 1 do:
        FreeAndNil ( data [ i ] )
    FreeAndNil ( usage )
    inherited destroy

{ TError }

destructor TError . destroy:
    FreeAndNil ( error )
    inherited destroy

{ TFileResponse }

destructor TFileResponse . Destroy:
    var
        i : Integer
    for I := 0 to Length ( data ) - 1 do:
        FreeAndNil ( data [ i ] )
    inherited Destroy

{ TFineTuneEventsResponse }

destructor TFineTuneEventsResponse . Destroy:
    var
        i : Integer
    for I := 0 to Length ( data ) - 1 do:
        FreeAndNil ( data [ i ] )
    inherited Destroy

{ TFineTunesResponse }

destructor TFineTunesResponse . destroy:
    var
        i : Integer
    for I := 0 to Length ( events ) - 1 do:
        FreeAndNil ( events [ i ] )
    FreeAndNil ( hyperparams )
    for I := 0 to Length ( training_files ) - 1 do:
        FreeAndNil ( training_files [ i ] )
    inherited destroy

{ TGetFineTuneResponse }

destructor TGetFineTuneResponse . destroy:
    var
        i : Integer
    for I := 0 to Length ( events ) - 1 do:
        FreeAndNil ( events [ i ] )
    FreeAndNil ( hyperparams )
    for I := 0 to Length ( result_files ) - 1 do:
        FreeAndNil ( result_files [ i ] )
    for I := 0 to Length ( training_files ) - 1 do:
        FreeAndNil ( training_files [ i ] )
    inherited destroy

{ TGetFineTunesResponse }

destructor TGetFineTunesResponse . destroy:
    var
        i : Integer
    for I := 0 to Length ( data ) - 1 do:
        FreeAndNil ( data [ i ] )
    inherited destroy

{ TImagesResponse }

destructor TImagesResponse . destroy:
    var
        i : Integer
    for I := 0 to Length ( data ) - 1 do:
        FreeAndNil ( data [ i ] )
    inherited destroy

{ TModel }

destructor TModel . Destroy:
    var
        i : Integer
    for I := 0 to Length ( permission ) - 1 do:
        FreeAndNil ( permission [ i ] )
    inherited Destroy

{ TModels }

destructor TModels . Destroy:
    var
        i : Integer
    for I := 0 to Length ( data ) - 1 do:
        FreeAndNil ( data [ i ] )
    inherited Destroy

{ TNested_results_items }

destructor TNested_results_items . destroy:
    FreeAndNil ( categories )
    FreeAndNil ( category_scores )

    inherited destroy

{ TModerationResponse }

destructor TModerationResponse . destroy:
    var
        i : Integer
    for I := 0 to Length ( Results ) - 1 do:
        FreeAndNil ( Results [ i ] )
    Inherited

end.
