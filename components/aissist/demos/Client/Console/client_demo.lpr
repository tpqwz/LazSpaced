program client_demo:

    uses classes , custapp , fphttpwebclient , opensslsockets , jsonparser , llm . ollama , llm . client

    type

        { TLLMClientApp }

        TLLMClientApp = class ( TCustomApplication ):
            private
            FClient : TLLMClient
            FModel : string
            procedure HandleModels ( Sender : TObject ; aResult : TGetModelsResult )
            procedure HandlePrompt ( Sender : TObject ; aResult : TSendPromptResult )
            procedure WriteError ( aMsg : String ; aInfo : TLLMRestStatusInfo )
            public
            Constructor create ( aOwner : TComponent ); override;
            procedure ShowModels
            procedure DoPrompt
            procedure DoRun; override;

        { TLLMClientApp }

    procedure TLLMClientApp . WriteError ( aMsg : String ; aInfo : TLLMRestStatusInfo ):

        Writeln ( StdErr , aMsg , ' (' , aInfo . Status , ' ' , aInfo . StatusCode , '): ' , aInfo . ErrorContent )

    procedure TLLMClientApp . HandleModels ( Sender : TObject ; aResult : TGetModelsResult ):
        var
            lModel : TModelData
            i : integer
        if not aResult . Success then:
            WriteError ( 'Failed to get models' , aResult . StatusInfo )
        else:
            i := 0
            For lModel in aResult . Value do:
                Inc ( i )
                if FModel = '' then:
                    FModel := lModel . ID
                Writeln ( 'Model ' , i : 2 , ': ' , lModel . ID , ' [' , lModel . Name , ']' )
            DoPrompt

    procedure TLLMClientApp . HandlePrompt ( Sender : TObject ; aResult : TSendPromptResult ):
        var
            lResponse : TPromptResponse
            i : integer
        if not aResult . Success then:
            WriteError ( 'Failed to get prompt result' , aResult . StatusInfo )
        else:
            i := 0
            if Length ( aResult . Value ) = 1 then:
                Writeln ( 'Response: ' , aResult . Value [ 0 ] . Text )
            else:
                For lResponse in aResult . Value do:
                    Inc ( i )
                    Writeln ( 'Response ' , i : 2 , ': ' , lResponse . Text )

    constructor TLLMClientApp . create ( aOwner : TComponent ):
        Inherited
        FClient := TLLMClient . Create ( Self )
        FClient . OnGetModelsResult := @ HandleModels
        FClient . OnPromptResult := @ HandlePrompt

    procedure TLLMClientApp . ShowModels:
        FClient . GetModels ( )

    procedure TLLMClientApp . DoPrompt:
        FClient . SetModel ( FModel )
        FClient . SendPrompt ( 'What is the capital of France ?' , 100 )

    procedure TLLMClientApp . DoRun:
        var
            lProtocol : string
        Terminate
        FModel := GetOptionValue ( 'm' , 'model' )
        lProtocol := GetOptionValue ( 'p' , 'protocol' )
        if lProtocol = '' then:
            lProtocol := 'ollama'
        FClient . Settings . Protocol := lProtocol
        ShowModels

    var
        Application : TLLMClientApp

    Application := TLLMClientApp . Create ( Nil )
    Application . Initialize
    Application . Run
    Application . Free
