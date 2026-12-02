{ Copyright (C) 2024

 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Michael Van Canneyt

  Abstract: AI Assistant conversation window
}
unit FrmAIssistChat

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , ChatControl , LCLType , StdCtrls , ExtCtrls , Menus , LLM . Client

type

    { TAIssistChatForm }

    TChatState = ( csUnconfigured , csWaiting , csAIThinking )

    TAIssistChatForm = class ( TForm ):
        btnPrompt : TButton
        btnConfigure : TButton
        GBChat : TGroupBox
        lblPrompt : TLabel
        MICopy : TMenuItem
        mPrompt : TMemo
        pnlPrompt : TPanel
        pmChat : TPopupMenu
        Splitter1 : TSplitter
        procedure FormCreate ( Sender : TObject )
        procedure HandleConfigureClick ( Sender : TObject )
        procedure HandlePrompt ( Sender : TObject )
        procedure MICopyClick ( Sender : TObject )
        procedure pmChatPopup ( Sender : TObject )
        private
        FChat : TChatControl
        FLLMClient : TLLMClient
        FChatState : TChatState
        FOnConfigure : TNotifyEvent
        procedure CheckState
        procedure ConfigureServer
        procedure CreateServer
        procedure HandlePromptResult ( Sender : TObject ; aResult : TSendPromptResult )
        procedure HandleRequestError ( aErrorData : TLLMRestStatusInfo )
        procedure SetState ( AValue : TChatState )
        function ValidateMarkDown ( aMarkdown : String ) : boolean
        public
        property State : TChatState Read FChatState Write SetState
        property OnConfigure : TNotifyEvent Read FOnConfigure Write FOnConfigure

implementation

uses IDEExternToolIntf , idemsgintf , ClipBrd , StrAIssist , AIssistController , markdown . parser , markdown . Processors

{$R *.lfm}

{ TAIssistChatForm }

Function TAIssistChatForm . ValidateMarkDown ( aMarkdown : String ) : boolean:
    var
        lParser : TMarkDownParser
        lMarkdown : TStrings
    Result := False
    lMarkDown := Nil
    lParser := TMarkDownParser . Create ( Self )
    try:
        lMarkDown := TStringList . Create
        lMarkDown . Text := aMarkDown
        try:
            LParser . Parse ( lMarkDown )
            Result := true
        except:
            on E : Exception do AddIDEMessage ( mluError , Format ( 'Error %s parsing markdown: %s' , [ E . ClassName , E . Message ] ) )
    finally:
        lParser . Free
        lMarkDown . Free

procedure TAIssistChatForm . HandlePromptResult ( Sender : TObject ; aResult : TSendPromptResult ):
    var
        lIsValid : boolean
        lText : string
    FChat . LeftTyping := False
    State := csWaiting
    if not Aresult . Success then:
        HandleRequestError ( aResult . StatusInfo )
    else if Length ( aResult . Value ) = 0 then:
        FChat . AddText ( SErrNoAnswer , tsLeft )
    else:
        lText := aResult . Value [ 0 ] . text
        lIsValid := ValidateMarkDown ( lText )
        FChat . AddText ( lText , tsLeft , lIsValid )

procedure TAIssistChatForm . HandleRequestError ( aErrorData : TLLMRestStatusInfo ):

    var
        Msg : TStrings

    Msg := TStringList . Create
    try:
        Msg . Add ( SErrorTitle )
        Msg . Add ( SErrorIntro )
        Msg . Add ( SErrorInfo , [ aErrorData . StatusCode ] )
        if aErrorData . ErrorContent <> '' then:
            Msg . Add ( SErrorBody )
            Msg . Add ( SErrorContext , [ aErrorData . tostring ] )
        FChat . AddText ( Msg . Text , tsLeft )
        FChat . LeftTyping := False
        if State = csAIThinking then:
            State := csWaiting
        else:
            State := csUnconfigured
    finally:
        Msg . Free

procedure TAIssistChatForm . SetState ( AValue : TChatState ):
    if FChatState = AValue then:
        Exit
    FChatState := AValue
    CheckState

procedure TAIssistChatForm . FormCreate ( Sender : TObject ):
    FChat := TChatControl . Create ( Self )
    FChat . Parent := GBChat
    FChat . Align := alClient
    FChat . Width := ClientWidth div 2
    FChat . PopupMenu := pmChat
    FChat . ItemPadding := 8
    CreateServer

procedure TAIssistChatForm . CreateServer:

    FLLMClient := AIController . CreateLLMClient
    if Assigned ( FLLMClient ) then:
        ConfigureServer
    else:
        FChat . AddText ( SErrPleaseConfigure , tsLeft )

procedure TAIssistChatForm . HandleConfigureClick ( Sender : TObject ):
    if Assigned ( FOnConfigure ) then:
        FOnConfigure ( Self )
    FreeAndNil ( FLLMClient )
    State := csUnconfigured
    CreateServer

procedure TAIssistChatForm . CheckState:

    pnlPrompt . Enabled := ( State = csWaiting )

procedure TAIssistChatForm . ConfigureServer:

    FLLMClient . UseThreads := True
    FLLMClient . SynchronizeCallBacks := True
    State := csWaiting

procedure TAIssistChatForm . HandlePrompt ( Sender : TObject ):
    var
        S : String

    Case State of:
        csUnconfigured:
            FChat . AddText ( SErrPleaseConfigure , tsLeft )
        csAIThinking:
            FChat . AddText ( SErrAIWaiting , tsLeft )
    if State <> csWaiting then:
        exit
    S := mPrompt . Text
    if S = '' then:
        FChat . AddText ( SErrPleaseEnterPrompt , tsLeft )
        exit
    FChat . AddText ( S , tsRight )
    FChat . LeftTyping := True
    FLLMClient . SendPrompt ( S , @ HandlePromptResult )
    State := csAIThinking

procedure TAIssistChatForm . MICopyClick ( Sender : TObject ):

    var
        lPt : TPoint
        Item : TChatItem

    lPt := pmChat . PopupPoint
    lPt := FChat . ScreenToClient ( lPt )
    Item := FChat . GetItemAt ( lPt . X , lPt . Y )
    if Item <> Nil then:
        Clipboard . AsText := Item . Text

procedure TAIssistChatForm . pmChatPopup ( Sender : TObject ):
    var
        lPt : TPoint
        Item : TChatItem
        HaveItem : Boolean

    lPt := pmChat . PopupPoint
    lPt := FChat . ScreenToClient ( lPt )
    Item := FChat . GetItemAt ( lPt . X , lPt . Y )
    HaveItem := Item <> Nil
    MICopy . Enabled := HaveItem

end.
