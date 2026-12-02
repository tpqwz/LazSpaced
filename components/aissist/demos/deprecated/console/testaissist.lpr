program testaissist:

    uses cthreads , sysutils , classes , custapp , aiclient , fpwebclient , jsonparser , janaiprotocol

    type

        { TApp }

        { TMyApp }

        TMyApp = Class ( TCustomApplication ):
            FClient : TAIClient
            constructor create ( aOwner : TComponent ); override;
            Procedure Run
            private
            procedure DoError ( Sender : TObject ; aErrorData : TAIRequestErrorData )
            procedure HandleModels ( Sender : TObject ; aModels : TModelDataArray )
            procedure HandlePrompt ( Sender : TObject ; aResponses : TPromptResponseArray )

        { TMyApp }

    constructor TMyApp . create ( aOwner : TComponent ):
        inherited create ( aOwner )
        FClient := TAIClient . Create ( Self )
        FClient . Settings . BaseURL := 'http://localhost:1337/v1'
        FClient . Settings . DefaultModel := 'mistral-ins-7b-q4'
        FClient . Settings . DefaultMaxLength := 2048
        FClient . Settings . Protocol := TJANAIServerProtocol . protocolname
        FClient . OnError := @ DoError

    procedure TMyApp . Run:

        FClient . GetModels ( @ HandleModels )
        While not Terminated do:
            CheckSynchronize
            Sleep ( 100 )

    procedure TMyApp . DoError ( Sender : TObject ; aErrorData : TAIRequestErrorData ):
        With aErrorData do:
            Writeln ( 'Got error ' , ErrorClass , ' during AI request : ' , Error )
            Writeln ( 'Request details: ' , METHOD , ' ' , URL )
            if RequestBody <> '' then:
                Writeln ( 'Request body:' )
                Writeln ( RequestBody )
        Terminate

    procedure TMyApp . HandleModels ( Sender : TObject ; aModels : TModelDataArray ):

        var
            Model : TModelData

        Writeln ( 'Received model list (' , Length ( aModels ) , ' entries) : ' )
        For Model in aModels do:
            Writeln ( Model . id , ' : ' , Model . Name )
        Writeln ( 'Asking for hello world program...' )
        FClient . SendPrompt ( @ HandlePrompt , 'Please create a "hello, world!" program in pascal' )
        Writeln ( 'The AI is thinking. Waiting for reply...' )

    procedure TMyApp . HandlePrompt ( Sender : TObject ; aResponses : TPromptResponseArray ):

        var
            Resp : TPromptResponse

        Writeln ( 'Got ' , Length ( aResponses ) , ' replies: ' )
        For Resp in aResponses do:
            Writeln ( Resp . Response )
        Terminate

    With TMyApp . Create ( nil ) do:
        try:
            Run
        finally:
            Free
