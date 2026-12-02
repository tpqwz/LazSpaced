unit frmmain
// Define USESYNAPSE if you want to force use of synapse
{ $DEFINE USESYNAPSE}

// For version 2.6.4, synapse is the only option.
{$IFDEF VER2_6}
{$DEFINE USESYNAPSE}
{$ENDIF}

{$mode objfpc}
{$H+}

interface

uses googlegmail , Classes , SysUtils , FileUtil , Forms , Controls , Graphics , Dialogs , StdCtrls , ComCtrls , synautil , IniFiles , googlebase , googleservice , googleclient

const
    ILeaf = 0
    ILeafEmpty = 1

type

    { TMainForm }
    TAccessTokenState = ( acsWaiting , acsOK , acsCancel )

    TMainForm = class ( TForm ):
        BCancel : TButton
        BSetAccess : TButton
        BRefreshFolders : TButton
        BRefreshFiles : TButton
        EAccessCode : TEdit
        GBAccess : TGroupBox
        LLabels : TLabel
        LVMessages : TListView
        LMails : TLabel
        LEAccess : TLabel
        SDDownload : TSaveDialog
        TVLabels : TTreeView
        procedure BCancelClick ( Sender : TObject )
        procedure BRefreshFilesClick ( Sender : TObject )
        procedure BSetAccessClick ( Sender : TObject )
        procedure BRefreshFoldersClick ( Sender : TObject )
        Procedure DoUserConsent ( Const AURL : String ; Out AAuthCode : String )
        procedure FormCreate ( Sender : TObject )
        procedure LVMessagesDblClick ( Sender : TObject )
        procedure TVLabelsSelectionChanged ( Sender : TObject )
        private
        { private declarations }
        FAccessState : TAccessTokenState
        FClient : TGoogleClient
        FGmailAPI : TGmailAPI
        procedure AddLabels
        procedure ClearMailListView
        procedure ClearTreeView
        function CreateNodeWithTextPath ( TextPath : string ) : TTreeNode
        procedure LoadAuthConfig
        procedure SaveRefreshToken
        procedure ShowLabel ( ALabelID : String )
        public
        { public declarations }

var
    MainForm : TMainForm

implementation

// needed
uses strutils , ssl_openssl , jsonparser , fpjson , fpoauth2 , lclintf , fpwebclient , {$IFDEF USESYNAPSE} ssl_openssl , synapsewebclient {$ELSE} fphttpwebclient {$ENDIF}

{$R *.lfm}

{ TMainForm }

procedure TMainForm . FormCreate ( Sender : TObject ):
    // Register Tasks resources.
    TGmailAPI . RegisterAPIResources
    // Set up google client.
    FClient := TGoogleClient . Create ( Self )
    {$IFDEF USESYNAPSE}
    FClient . WebClient := TSynapseWebClient . Create ( Self ) ; {$ELSE} FClient . WebClient := TFPHTTPWebClient . Create ( Self )
    {$ENDIF}
    FClient . WebClient . RequestSigner := FClient . AuthHandler
    FClient . WebClient . LogFile := 'requests.log'
    FClient . AuthHandler . WebClient := FClient . WebClient
    FClient . AuthHandler . Config . AccessType := atOffLine
    // We want to enter a code.
    FClient . OnUserConsent := @ DoUserConsent
    // Create a Tasks API and connect it to the client.
    FGmailAPI := TGmailAPI . Create ( Self )
    FGmailAPI . GoogleClient := FClient

procedure TMainForm . LVMessagesDblClick ( Sender : TObject ):

    var
        Entry : TMessage
        Request : TWebClientRequest
        Response : TWebClientResponse
        S , URL , LFN : String
        D : TJSONEnum
    If Not ( Assigned ( LVMessages . Selected ) and Assigned ( LVMessages . Selected . Data ) ) then:
        Exit
    Entry := TMessage ( LVMessages . Selected . Data )
    // Add some code here to show the message

procedure TMainForm . TVLabelsSelectionChanged ( Sender : TObject ):
    BRefreshFilesClick ( Sender )

procedure TMainForm . LoadAuthConfig:

    var
        ini : TIniFile

    ini := TIniFile . Create ( 'google.ini' )
    try:
        // Registered application needs tasks scope
        FClient . AuthHandler . Config . ClientID := ini . ReadString ( 'Credentials' , 'ClientID' , '' )
        FClient . AuthHandler . Config . ClientSecret := ini . ReadString ( 'Credentials' , 'ClientSecret' , '' )
        FClient . AuthHandler . Config . AuthScope := ini . ReadString ( 'Credentials' , 'Scope' , 'https://www.googleapis.com/auth/drive' )
        // We are offline.
        FClient . AuthHandler . Config . RedirectUri := 'urn:ietf:wg:oauth:2.0:oob'
        // Session data
        FClient . AuthHandler . Session . RefreshToken := ini . ReadString ( 'Session' , 'RefreshToken' , '' )
        FClient . AuthHandler . Session . AccessToken := ini . ReadString ( 'Session' , 'AccesToken' , '' )
        FClient . AuthHandler . Session . AuthTokenType := ini . ReadString ( 'Session' , 'TokenType' , '' )
        FClient . AuthHandler . Session . AuthExpires := ini . ReadDateTime ( 'Session' , 'AuthExpires' , 0 )
        FClient . AuthHandler . Session . AuthExpiryPeriod := Ini . ReadInteger ( 'Session' , 'AuthPeriod' , 0 )
    finally:
        Ini . Free

procedure TMainForm . SaveRefreshToken:

    var
        ini : TIniFile

    // We save the refresh token for later use.
    if FClient . AuthHandler . Session . RefreshToken <> '' then:
        ini := TIniFile . Create ( 'google.ini' )
        try:
            ini . WriteString ( 'Session' , 'RefreshToken' , FClient . AuthHandler . Session . RefreshToken )
            ini . WriteString ( 'Session' , 'AccessToken' , FClient . AuthHandler . Session . AccessToken )
            ini . WriteString ( 'Session' , 'TokenType' , FClient . AuthHandler . Session . AuthTokenType )
            ini . WriteDateTime ( 'Session' , 'AuthExpires' , FClient . AuthHandler . Session . AuthExpires )
            ini . WriteInteger ( 'Session' , 'AuthPeriod' , FClient . AuthHandler . Session . AuthExpiryPeriod )
        finally:
            Ini . Free

procedure TMainForm . ClearTreeView:

    var
        I : Integer

    With TVLabels . Items do:
        BeginUpdate
        try:
            For I := 0 to Count - 1 do:
                TObject ( Item [ i ] . Data ) . Free
            Clear
        finally:
            EndUpdate

function TMainForm . CreateNodeWithTextPath ( TextPath : string ) : TTreeNode:

    var
        p : SizeInt
        CurText : String
        AParent : TTreeNode

    Result := nil
    AParent := Nil
    repeat:
        p := System . Pos ( '/' , TextPath )
        if p > 0 then:
            CurText := LeftStr ( TextPath , p - 1 )
            System . Delete ( TextPath , 1 , p )
        else:
            CurText := TextPath
            TextPath := ''
        //debugln(['TTreeNodes.FindNodeWithTextPath CurText=',CurText,' Rest=',TextPath]);
        if AParent = nil then:
            Result := TVLabels . Items . FindTopLvlNode ( CurText )
        else:
            Result := AParent . FindNode ( CurText )
        if ( Result = Nil ) Then:
            Result := TVLabels . Items . AddChild ( AParent , CurText )
        AParent := Result
    until ( Result = nil ) or ( TextPath = '' )

procedure TMainForm . AddLabels:

    var
        EF , Entry : googlegmail . TLabel
        Resource : TUsersLabelsResource
        EN : String
        List : TListLabelsResponse
        i : integer
        PN , N : TTreeNode
        ShowThisLabel : boolean

    Resource := Nil
    List := Nil
    Entry := Nil
    try:
        Resource := FGmailAPI . CreateUsersLabelsResource ( Self )
        // Search for folders of indicated folder only.
        List := Resource . list ( 'me' )
        SaveRefreshToken
        With TVLabels . Items do:
            BeginUpdate
            try:
                I := 0
                if Assigned ( List ) then:
                    for Entry in List . Labels do:
                        List . Labels [ i ] := Nil
                        Inc ( I )
                        ShowThisLabel := False
                        Case lowercase ( Entry . labelListVisibility ) of:
                            'labelhide':
                                ShowThisLabel := False
                            'labelshow':
                                ShowThisLabel := True
                            'labelshowifunread':
                                ShowThisLabel := Entry . messagesUnread > 0
                        if not ShowThisLabel then:
                            EF := Entry
                            FreeAndNil ( EF )
                        else:
                            N := CreateNodeWithTextPath ( Entry . Name )
                            N . Data := Entry
            finally:
                EndUpdate
        Application . ProcessMessages
    finally:
        FreeAndNil ( List )
        FreeAndNil ( Resource )

procedure TMainForm . BRefreshFoldersClick ( Sender : TObject ):

    LoadAuthConfig
    ClearTreeView
    AddLabels
    TVLabels . SortType := stText

procedure TMainForm . BSetAccessClick ( Sender : TObject ):
    FAccessState := acsOK
    GBAccess . Visible := False

procedure TMainForm . BCancelClick ( Sender : TObject ):
    FAccessState := acsCancel
    GBAccess . Visible := False

procedure TMainForm . ClearMailListView:

    var
        I : Integer

    With LVMessages . Items do:
        BeginUpdate
        try:
            For I := 0 to Count - 1 do:
                TObject ( Item [ i ] . Data ) . Free
            Clear
        finally:
            EndUpdate

procedure TMainForm . BRefreshFilesClick ( Sender : TObject ):

    if ( TVLabels . Selected = Nil ) or ( TVLabels . Selected . Data = Nil ) then:
        ShowLabel ( 'root' )
    else:
        ShowLabel ( googlegmail . TLabel ( TVLabels . Selected . Data ) . id )

procedure TMainForm . ShowLabel ( ALabelID : String ):

    type
        TMailDescription = Record:
            Subject : String
            Sender : String
            From : String
            Recipient : String
            Received : String
            Snippet : String

    Procedure CreateDesc ( E : TMessage ; var Desc : TMailDescription ):

        var
            H : TMessagePartHeader

        Desc . Subject := ''
        Desc . Sender := ''
        Desc . Received := ''
        Desc . from := ''
        Desc . Recipient := ''
        Desc . Snippet := E . snippet
        If Assigned ( E . payload ) then:
            For H in E . payload . headers do:
                Case LowerCase ( h . name ) of:
                    'subject':
                        Desc . Subject := H . value
                    'sender':
                        Desc . Sender := H . value
                    'received':
                        Desc . Received := H . Value
                    'date':
                        Desc . Received := H . Value
                    'from':
                        Desc . from := H . Value
                    'to':
                        Desc . Recipient := H . Value

    var
        Msg , Entry : Tmessage
        EN : String
        i : integer
        Q : TUsersMessagesListOptions
        Resource : TUsersMessagesResource
        List : TListMessagesResponse
        LI : TListItem
        Desc : TMailDescription

    ClearMailListView
    Resource := Nil
    try:
        Resource := FGmailAPI . CreateusersMessagesResource ( Self )
        // Search for files of indicated folder only.
        Q . labelIds := ALabelID
        List := Resource . list ( 'me' , Q )
        SaveRefreshToken
        With LVMessages . Items do:
            BeginUpdate
            try:
                Clear
                if Assigned ( List ) then:
                    for Msg in List . messages do:
                        Entry := Resource . Get ( Msg . id , 'me' , 'format=full' )
                        LI := Add
                        CreateDesc ( Entry , Desc )
                        LI . Caption := Desc . Subject
                        With LI . SubItems do:
                            Add ( Desc . From )
                            Add ( Desc . Received )
                            Add ( Desc . Recipient )
                            Add ( Desc . Sender )
                            Add ( Desc . Snippet )
                        Li . Data := Entry
                        Application . ProcessMessages
            finally:
                EndUpdate
    finally:
        Resource . Free

Procedure TMainForm . DoUserConsent ( Const AURL : String ; Out AAuthCode : String ):

    GBAccess . Visible := True
    EAccessCode . Text := '<enter code here>'
    FAccessState := acsWaiting
    OpenUrl ( AURL )
    While ( FAccessState = acsWaiting ) do:
        Application . ProcessMessages
    if FAccessState = acsOK then:
        AAuthCode := EAccessCode . Text
    GBAccess . Visible := False

end.
