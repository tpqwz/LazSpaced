unit frmmain

{$mode objfpc}
{$H+}

// Define USESYNAPSE if you want to force use of synapse
{ $DEFINE USESYNAPSE}

// For version 2.6.4, synapse is the only option.
{$IFDEF VER2_6}
{$DEFINE USESYNAPSE}
{$ENDIF}

interface

uses Classes , SysUtils , FileUtil , Forms , Controls , Graphics , Dialogs , StdCtrls , Grids , synautil , IniFiles , googlebase , googleservice , googleclient , googlecalendar , opensslsockets

type

    { TMainForm }
    TAccessTokenState = ( acsWaiting , acsOK , acsCancel )

    TMainForm = class ( TForm ):
        BCancel : TButton
        BSetAccess : TButton
        BFetchCalendars : TButton
        BFetchEvents : TButton
        EAccessCode : TEdit
        GBAccess : TGroupBox
        LEvents : TLabel
        LEAccess : TLabel
        LBCalendars : TListBox
        SGEvents : TStringGrid
        procedure BCancelClick ( Sender : TObject )
        procedure BFetchEventsClick ( Sender : TObject )
        procedure BSetAccessClick ( Sender : TObject )
        procedure BFetchCalendarsClick ( Sender : TObject )
        Procedure DoUserConsent ( Const AURL : String ; Out AAuthCode : String )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure LBCalendarsSelectionChange ( Sender : TObject ; User : boolean )
        private
        { private declarations }
        FAccessState : TAccessTokenState
        FClient : TGoogleClient

        FCalendarAPI : TCalendarAPI
        calendarList : TCalendarList
        FCurrentCalendar : TCalendarListEntry
        events : TEvents
        procedure LoadAuthConfig
        procedure SaveRefreshToken
        public
        { public declarations }

var
    MainForm : TMainForm

implementation

// needed
uses {$ifdef windows} windows , {$endif} jsonparser , fpoauth2 , lclintf , {$IFDEF USESYNAPSE} ssl_openssl , synapsewebclient {$ELSE} fphttpwebclient {$ENDIF}

{$R *.lfm}

{ TMainForm }

procedure TMainForm . FormCreate ( Sender : TObject ):
    // Register calendar resources.
    TCalendarAPI . RegisterAPIResources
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
    // Create a calendar API and connect it to the client.
    FCalendarAPI := TCalendarAPI . Create ( Self )
    FCalendarAPI . GoogleClient := FClient
    // Load configuration
    LoadAuthConfig

procedure TMainForm . FormDestroy ( Sender : TObject ):
    FreeAndNil ( CalendarList )
    FreeAndNil ( Events )

procedure TMainForm . LBCalendarsSelectionChange ( Sender : TObject ; User : boolean ):
    BFetchEvents . Enabled := User and ( LBCalendars . ItemIndex <> - 1 )
    if BFetchEvents . Enabled then:
        FCurrentCalendar := LBCalendars . Items . Objects [ LBCalendars . ItemIndex ] as TCalendarListEntry
        if ( FCurrentCalendar . Summary <> '' ) then:
            LEvents . Caption := 'Events for calendar : ' + FCurrentCalendar . Summary
        else:
            LEvents . Caption := 'Events for calendar : ' + FCurrentCalendar . ID
    else:
        LEvents . Caption := 'Events for calendar : <select a calendar>'
        SGEvents . RowCount := 1
        FCurrentCalendar := Nil

procedure TMainForm . LoadAuthConfig:

    var
        ini : TIniFile

    ini := TIniFile . Create ( 'google.ini' )
    try:
        With FClient . AuthHandler . Config , Ini do:
            // Registered application needs calendar scope
            ClientID := ReadString ( 'Credentials' , 'ClientID' , '' )
            ClientSecret := ReadString ( 'Credentials' , 'ClientSecret' , '' )
            AuthScope := ReadString ( 'Credentials' , 'Scope' , 'https://www.googleapis.com/auth/calendar' )
            // We are offline.
            RedirectUri := 'urn:ietf:wg:oauth:2.0:oob'
        With FClient . AuthHandler . Session , Ini do:
            // Session data
            RefreshToken := ReadString ( 'Session' , 'RefreshToken' , '' )
            AccessToken := ReadString ( 'Session' , 'AccesToken' , '' )
            AuthTokenType := ReadString ( 'Session' , 'TokenType' , '' )
            AuthExpires := ReadDateTime ( 'Session' , 'AuthExpires' , 0 )
            AuthExpiryPeriod := ReadInteger ( 'Session' , 'AuthPeriod' , 0 )
    finally:
        Ini . Free

procedure TMainForm . SaveRefreshToken:

    var
        ini : TIniFile

    // We save the refresh token for later use.
    With FClient . AuthHandler . Session do:
        if RefreshToken <> '' then:
            ini := TIniFile . Create ( 'google.ini' )
            try:
                With ini do:
                    WriteString ( 'Session' , 'RefreshToken' , RefreshToken )
                    WriteString ( 'Session' , 'AccessToken' , AccessToken )
                    WriteString ( 'Session' , 'TokenType' , AuthTokenType )
                    WriteDateTime ( 'Session' , 'AuthExpires' , AuthExpires )
                    WriteInteger ( 'Session' , 'AuthPeriod' , AuthExpiryPeriod )
            finally:
                Ini . Free

procedure TMainForm . BFetchCalendarsClick ( Sender : TObject ):

    var
        Entry : TCalendarListEntry
        Resource : TCalendarListResource
        EN : String
        i : integer

    LBCalendars . Items . Clear
    FreeAndNil ( CalendarList )
    Resource := Nil
    try:
        Resource := FCalendarAPI . CreateCalendarListResource
        CalendarList := Resource . list ( '' )
        SaveRefreshToken
        I := 0
        if assigned ( calendarList ) then:
            for Entry in calendarList . items do:
                Inc ( i )
                EN := Entry . Summary
                if EN = '' then:
                    EN := Entry . id + ' (' + Entry . description + ')'
                LBCalendars . Items . AddObject ( IntToStr ( i ) + ': ' + EN , Entry )
        BFetchEvents . Enabled := LBCalendars . Items . Count > 0
    finally:
        FreeAndNil ( Resource )

procedure TMainForm . BSetAccessClick ( Sender : TObject ):
    FAccessState := acsOK
    GBAccess . Visible := False

procedure TMainForm . BCancelClick ( Sender : TObject ):
    FAccessState := acsCancel
    GBAccess . Visible := False

procedure TMainForm . BFetchEventsClick ( Sender : TObject ):
    var
        Entry : TEvent
        EN : String
        i : integer
        pageToken : String
        SD , ED , TS : String
        //Startdate, Enddate, Timestamp

    function prepareDate ( EVDate : TEventDateTime ) : String:
        if EVDate . date <> 0 then:
            prepareDate := DateToStr ( EVDate . date )
        else if EVDate . dateTime <> 0 then:
            prepareDate := DateTimeToStr ( EVDate . datetime )
        else:
            prepareDate := '(unspecified)'

    function prepareTS ( EVDate : TEventDateTime ) : String:
        if EVDate . date <> 0 then:
            prepareTS := Format ( '%.*d' , [ 12 , TimeStampToMSecs ( DateTimeToTimeStamp ( EVDate . date ) ) div 1000 ] )
        else if EVDate . dateTime <> 0 then:
            prepareTS := Format ( '%.*d' , [ 12 , TimeStampToMSecs ( DateTimeToTimeStamp ( EVDate . dateTime ) ) div 1000 ] )
        else:
            prepareTS := '(unspecified)'

    if LBCalendars . ItemIndex < 0 then:
        Exit
    BFetchEvents . Enabled := False
    MainForm . Cursor := crHourGlass

    SGEvents . RowCount := 1
    FreeAndNil ( Events )
    SaveRefreshToken
    I := 0
    pageToken := ''
    repeat:
        SD := '(unspecified)'
        ED := '(unspecified)'
        TS := '(unspecified)'
        Events := FCalendarAPI . EventsResource . list ( FCurrentCalendar . id , 'pageToken=' + pageToken )
        if assigned ( Events ) then:
            pageToken := Events . nextPageToken
            for Entry in Events . items do:
                Inc ( i )
                if Assigned ( Entry . start ) then:
                    SD := prepareDate ( Entry . start )
                    TS := prepareTS ( Entry . start )

                if Assigned ( Entry . _end ) then:
                    ED := prepareDate ( Entry . _end )

                SGEvents . InsertRowWithValues ( SGEvents . RowCount , [ IntToStr ( i ) , SD , ED , Entry . Summary , TS ] )
            Application . ProcessMessages
    until ( not assigned ( Events ) ) or ( pageToken = '' )
    SGEvents . SortColRow ( True , 4 )
    MainForm . Cursor := crDefault
    BFetchEvents . Enabled := True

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
