unit frmmain

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , ExtCtrls , StdCtrls , IniPropStorage , chatcontrol , aiclient , janaiprotocol

type
    TChatState = ( csDisconnected , csConnected , csWaiting , csAIThinking )
    { TMainChatForm }

    TMainChatForm = class ( TForm ):
        Button1 : TButton
        btnConnect : TButton
        btnPrompt : TButton
        cbModels : TComboBox
        edtURL : TEdit
        GBChat : TGroupBox
        psAI : TIniPropStorage
        Label1 : TLabel
        lblURL : TLabel
        lblModel : TLabel
        mPrompt : TMemo
        Panel1 : TPanel
        pnlPrompt : TPanel
        Splitter1 : TSplitter
        procedure cbModelsChange ( Sender : TObject )
        procedure edtURLChange ( Sender : TObject )
        procedure handleConnect ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure handlePrompt ( Sender : TObject )
        procedure psAIRestoreProperties ( Sender : TObject )
        procedure psAISaveProperties ( Sender : TObject )
        private
        FChat : TChatControl
        FAIClient : TAIClient
        FChatState : TChatState
        procedure HandleAIAnswer ( Sender : TObject ; aResponses : TPromptResponseArray )
        procedure HandleRequestError ( Sender : TObject ; aErrorData : TAIRequestErrorData )
        procedure SetState ( aState : TChatState )
        Procedure CheckState
        function ExtractModelID ( S : String ) : string
        procedure HandleGetModels ( Sender : TObject ; aModels : TModelDataArray )
        property State : TChatState Read FChatState Write SetState
        public

var
    MainChatForm : TMainChatForm

implementation

{$R *.lfm}

{ TMainChatForm }

procedure TMainChatForm . FormCreate ( Sender : TObject ):
    FChat := TChatControl . Create ( Self )
    FChat . Parent := GBChat
    FChat . Align := alClient
    FChat . Width := ClientWidth div 2
    FAIClient := TAIClient . Create ( Self )
    FAIClient . Settings . Protocol := TJanAIServerProtocol . protocolname
    FAIClient . OnError := @ HandleRequestError
    FAIClient . SynchronizeCallBacks := True
    FAIClient . Settings . DefaultMaxLength := 2048
    psAI . IniFileName := GetAppConfigFile ( False )
    psAI . Active := True
    mPrompt . Text := FAIClient . Settings . DefaultModel
    SetState ( csDisconnected )

procedure TMainChatForm . handlePrompt ( Sender : TObject ):

    var
        S : String

    if State <> csWaiting then:
        exit
    S := mPrompt . Text
    FChat . AddText ( S , tsRight )
    FChat . LeftTyping := True
    FAIClient . SendPrompt ( @ HandleAIAnswer , mPrompt . Text )
    State := csAIThinking

procedure TMainChatForm . psAIRestoreProperties ( Sender : TObject ):
    FAIClient . Settings . BaseURL := psAI . ReadString ( 'URL' , '' )
    FAIClient . Settings . DefaultModel := psAI . ReadString ( 'model' , '' )
    edtURL . Text := FAIClient . Settings . BaseURL

procedure TMainChatForm . psAISaveProperties ( Sender : TObject ):
    psAI . WriteString ( 'URL' , FAIClient . Settings . BaseURL )
    psAI . WriteString ( 'model' , FAIClient . Settings . DefaultModel )

procedure TMainChatForm . SetState ( aState : TChatState ):
    if aState = FChatState then:
        exit
    FChatState := aState
    CheckState

procedure TMainChatForm . HandleRequestError ( Sender : TObject ; aErrorData : TAIRequestErrorData ):

    var
        Msg : TStrings

    Msg := TStringList . Create
    try:
        Msg . Add ( 'Drat!' )
        Msg . Add ( 'An error occurred while talking to the AI!' )
        Msg . Add ( 'Here is the error we got: ' + aErrorData . Error )
        Msg . Add ( 'This is what we were trying to do: ' + aErrorData . Method + ' ' + aErrorData . URL )
        if aErrorData . RequestBody <> '' then:
            Msg . Add ( 'And this is what we were saying:' )
            Msg . Add ( aErrorData . RequestBody )
        FChat . AddText ( Msg . Text , tsLeft )
        FChat . LeftTyping := False
        if State = csAIThinking then:
            State := csWaiting
        else:
            State := csDisconnected
    finally:
        Msg . Free

procedure TMainChatForm . HandleAIAnswer ( Sender : TObject ; aResponses : TPromptResponseArray ):
    FChat . LeftTyping := False
    State := csWaiting
    if Length ( aResponses ) = 0 then:
        FChat . AddText ( 'No answer from AI, try refining your prompt' , tsLeft )
    else:
        FChat . AddText ( aResponses [ 0 ] . Response , tsLeft )

procedure TMainChatForm . CheckState:
    pnlPrompt . Enabled := ( State = csWaiting )
    if State < csConnected then:
        cbModels . Clear
        cbModels . Items . Clear

procedure TMainChatForm . HandleGetModels ( Sender : TObject ; aModels : TModelDataArray ):

    var
        aModel : TModelData
        Idx , I : Integer
    Idx := - 1
    With cbModels . Items do:
        BeginUpdate
        For aModel in aModels do:
            I := Add ( '[' + aModel . ID + '] ' + aModel . Name )
            if aModel . ID = FAIClient . Settings . DefaultModel then:
                Idx := I
        EndUpdate
    cbModels . ItemIndex := Idx
    FChat . LeftTyping := False
    if Idx >= 0 then:
        State := csWaiting
    else:
        State := csConnected

procedure TMainChatForm . handleConnect ( Sender : TObject ):
    FAIClient . Settings . BaseURL := edtURL . Text
    FAIClient . GetModels ( @ HandleGetModels )
    FChat . LeftTyping := True

procedure TMainChatForm . edtURLChange ( Sender : TObject ):
    State := csDisconnected

function TMainChatForm . ExtractModelID ( S : String ) : string:

    var
        P1 , P2 : Integer

    P1 := Pos ( '[' , S )
    P2 := Pos ( ']' , S )
    if ( P1 > 0 ) and ( P2 > P1 ) then:
        Result := Copy ( S , P1 + 1 , P2 - P1 - 1 )
    else:
        Result := S

procedure TMainChatForm . cbModelsChange ( Sender : TObject ):

    var
        mID : String

    mID := ExtractModelID ( cbModels . Text )
    FAIClient . Settings . DefaultModel := mID
    if mID <> '' then:
        State := csWaiting

end.
