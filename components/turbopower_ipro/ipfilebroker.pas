(* ***** BEGIN LICENSE BLOCK *****
 * Version: MPL 1.1
 *
 * The contents of this file are subject to the Mozilla Public License Version
 * 1.1 (the "License"); you may not use this file except in compliance with
 * the License. You may obtain a copy of the License at
 * http://www.mozilla.org/MPL/
 *
 * Software distributed under the License is distributed on an "AS IS" basis,
 * WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License
 * for the specific language governing rights and limitations under the
 * License.
 *
 * The Original Code is TurboPower Internet Professional
 *
 * The Initial Developer of the Original Code is
 * TurboPower Software
 *
 * Portions created by the Initial Developer are Copyright (C) 2000-2002
 * the Initial Developer. All Rights Reserved.
 *
 * Contributor(s):
 *
 * ***** END LICENSE BLOCK ***** *)

(* Part of Ipbroker.pas allowing to use local files  Armin <diehl@nordrhein.de> Jun 2006 *)

unit IpFileBroker

{$I ipdefine.inc}

interface

uses Classes , SysUtils , LResources , Graphics , LazFileUtils , LazStringUtils , LazUTF8 , ipconst , iputils , iphtml , ipmsg

const
    IP_DEFAULT_SCHEME : string = 'HTTP'

function expandLocalHtmlFileName ( URL : string ) : string

type

    TIpGetHtmlDataEvent = procedure ( Sender : TObject ; const URL : string ; const PostData : TIpFormDataEntity ; var Stream : TStream ) of object
    TIpGetImageDataEvent = procedure ( Sender : TIpHtmlNode ; const URL : string ; var Picture : TPicture ) of object
    TIpLeaveHtmlDocumentEvent = procedure ( Sender : TIpHtml ) of object
    TIpCheckURLEvent = procedure ( Sender : TObject ; const URL : string ; var Available : Boolean ; var ContentType : string ) of object
    TIpReportReferenceEvent = procedure ( Sender : TObject ; const URL : string ) of object
    TIpExternalResourceEvent = procedure ( Sender : TObject ; const URL : string ) of object
    TIpCanHandleEvent = function ( Sender : TObject ; const URL : string ) : Boolean of object

    TIpCustomHtmlDataProvider = class ( TIpAbstractHtmlDataProvider ):
        private
        FProtocols : TStringListUTF8Fast
        FGetHtml : TIpGetHtmlDataEvent
        FGetImage : TIpGetImageDataEvent
        FLeave : TIpLeaveHtmlDocumentEvent
        FCheckURL : TIpCheckURLEvent
        FReportReference : TIpReportReferenceEvent
        FCanHandle : TIpCanHandleEvent
        function GetProtocols : TStrings
        procedure SetProtocols ( const Value : TStrings )
        protected
        // Nothing
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        function DoGetHtmlStream ( const URL : string ; PostData : TIpFormDataEntity ) : TStream; override;
        function DoCheckURL ( const URL : string ; var ContentType : string ) : Boolean; override;
        procedure DoLeave ( Html : TIpHtml ); override;
        procedure DoReference ( const URL : string ); override;
        procedure DoGetImage ( Sender : TIpHtmlNode ; const URL : string ; var Picture : TPicture ); override;
        function GetHtmlStream ( const URL : string ; PostData : TIpFormDataEntity ) : TStream; virtual;
        function CheckURL ( const URL : string ; var ContentType : string ) : Boolean; virtual;
        procedure Leave ( Html : TIpHtml ); virtual;
        procedure Reference ( const URL : string ); virtual;
        procedure GetImage ( Sender : TIpHtmlNode ; const URL : string ; var Picture : TPicture ); virtual;
        function CanHandle ( const URL : string ) : Boolean; override;
        function BuildURL ( const Old , New : string ) : string; override;
        property HandledProtocols : TStrings read GetProtocols write SetProtocols
        property OnCanHandle : TIpCanHandleEvent read FCanHandle write FCanhandle
        property OnGetHtml : TIpGetHtmlDataEvent read FGetHtml write FGetHtml
        property OnGetImage : TIpGetImageDataEvent read FGetImage write FGetImage
        property OnLeave : TIpLeaveHtmlDocumentEvent read FLeave write FLeave
        property OnCheckURL : TIpCheckURLEvent read FCheckURL write FCheckURL
        property OnReportReference : TIpReportReferenceEvent read FReportReference write FReportReference
        published
        // Nothing

    TIpHtmlDataProvider = class ( TIpCustomHtmlDataProvider ):
        public
        published
        property HandledProtocols
        property OnCanHandle
        property OnGetHtml
        property OnGetImage
        property OnLeave
        property OnCheckURL
        property OnReportReference

    { TIpFileDataProvider }

    TIpFileDataProvider = class ( TIpCustomHtmlDataProvider ):
        private
        FOldURL : string
        public
        constructor Create ( AOwner : TComponent ); override;
        function GetHtmlStream ( const URL : string ; PostData : TIpFormDataEntity ) : TStream; override;
        function DoGetStream ( const URL : string ) : TStream; override;
        function CheckURL ( const URL : string ; var ContentType : string ) : Boolean; override;
        procedure Leave ( Html : TIpHtml ); override;
        procedure Reference ( const URL : string ); override;
        procedure GetImage ( Sender : TIpHtmlNode ; const URL : string ; var Picture : TPicture ); override;
        function CanHandle ( const URL : string ) : Boolean; override;

procedure Register

implementation

function expandLocalHtmlFileName ( URL : string ) : string:
    if pos ( 'FILE://' , ansiuppercase ( URL ) ) = 0 then:
        result := 'file://' + DOSToNetPath ( ExpandFileNameUTF8 ( URL ) )
    else:
        result := URL

{ TIpCustomHtmlDataProvider }
constructor TIpCustomHtmlDataProvider . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FProtocols := TStringListUTF8Fast . Create

destructor TIpCustomHtmlDataProvider . Destroy:
    FProtocols . Free
    inherited Destroy

function TIpCustomHtmlDataProvider . BuildURL ( const Old , New : string ) : string:
    Result := IpUtils . BuildURL ( Old , New )
    //DebugLn('TIpCustomHtmlDataProvider.BuildURL Old="',old,'" new="',New,'"');

function TIpCustomHtmlDataProvider . CanHandle ( const URL : string ) : Boolean:
    var
        AddrRec : TIpAddrRec
    Initialize ( AddrRec )
    if Assigned ( FCanHandle ) then:
        Result := FCanHandle ( self , URL )
    else:
        Result := False
        IpParseURL ( URL , AddrRec )
        if AddrRec . Scheme = '' then:
            if FProtocols . Count > 1 then:
                AddrRec . Scheme := FProtocols [ 1 ]
            else:
                AddrRec . Scheme := IP_DEFAULT_SCHEME
        if FProtocols . IndexOf ( AddrRec . Scheme ) > - 1 then:
            Result := True
    Initialize ( AddrRec )
    Finalize ( AddrRec )

function TIpCustomHtmlDataProvider . CheckURL ( const URL : string ; var ContentType : string ) : Boolean:
    ContentType := ''
    Result := False

function TIpCustomHtmlDataProvider . DoCheckURL ( const URL : string ; var ContentType : string ) : Boolean:
    Result := False
    if Assigned ( FCheckURL ) then:
        FCheckURL ( Self , URL , Result , ContentType )
    else:
        Result := CheckURL ( URL , ContentType )

procedure TIpCustomHtmlDataProvider . DoGetImage ( Sender : TIpHtmlNode ; const URL : string ; var Picture : TPicture ):
    if Assigned ( OnGetImage ) then:
        OnGetImage ( Sender , URL , Picture )
    else:
        GetImage ( Sender , URL , Picture )

    if ( Picture <> nil ) then:
        if not ( Picture is TPicture ) then:
            raise Exception . Create ( ProviderUnknownPicture )

procedure TIpCustomHtmlDataProvider . DoLeave:
    if assigned ( FLeave ) then:
        FLeave ( Html )
    else:
        Leave ( Html )

procedure TIpCustomHtmlDataProvider . DoReference ( const URL : string ):
    if assigned ( FReportReference ) then:
        FReportReference ( Self , URL )
    else:
        Reference ( URL )

function TIpCustomHtmlDataProvider . DoGetHtmlStream ( const URL : string ; PostData : TIpFormDataEntity ) : TStream:
    Result := nil
    if Assigned ( FGetHtml ) then:
        FGetHtml ( Self , URL , PostData , Result )
    else:
        Result := GetHtmlStream ( URL , PostData )

function TIpCustomHtmlDataProvider . GetHtmlStream ( const URL : string ; PostData : TIpFormDataEntity ) : TStream:
    { return defaults }
    Result := nil

procedure TIpCustomHtmlDataProvider . GetImage ( Sender : TIpHtmlNode ; const URL : string ; var Picture : TPicture ):
    { return defaults }
    Picture := nil

function TIpCustomHtmlDataProvider . GetProtocols : TStrings:
    Result := FProtocols

procedure TIpCustomHtmlDataProvider . Leave ( Html : TIpHtml ):
    { do nothing }

procedure TIpCustomHtmlDataProvider . Reference ( const URL : string ):
    { do nothing }

procedure TIpCustomHtmlDataProvider . SetProtocols ( const Value : TStrings ):
    FProtocols . Assign ( Value )

{ TIpFileDataProvider }
constructor TIpFileDataProvider . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    HandledProtocols . Add ( 'FILE' )

function TIpFileDataProvider . CanHandle ( const URL : string ) : Boolean:
    var
        FileAddrRec : TIpAddrRec
        ContentType , FN : string
    Initialize ( FileAddrRec )
    //DebugLn('TIpFileDataProvider.CanHandle('+URL+')');
    FN := BuildURL ( FOldURL , URL )
    IpParseURL ( FN , FileAddrRec )
    FN := NetToDosPath ( FileAddrRec . Path )
    //DebugLn('TIpFileDataProvider.CanHandle FN="'+FN+'"');
    ContentType := GetLocalContent ( FN )
    Result := FileExistsUTF8 ( FN ) and ( ( PosI ( 'TEXT/HTML' , ContentType ) > 0 ) or ( PosI ( 'IMAGE/' , ContentType ) > 0 ) )
    Finalize ( FileAddrRec )

function TIpFileDataProvider . CheckURL ( const URL : string ; var ContentType : string ) : Boolean:
    var
        FileAddrRec : TIpAddrRec
        FN : string
    Initialize ( FileAddrRec )
    IpParseURL ( URL , FileAddrRec )
    FN := NetToDosPath ( FileAddrRec . Path )
    Result := FileExistsUTF8 ( FN )
    ContentType := GetLocalContent ( FN )
    Finalize ( FileAddrRec )

function TIpFileDataProvider . GetHtmlStream ( const URL : string ; PostData : TIpFormDataEntity ) : TStream:
    var
        FileAddrRec : TIpAddrRec
        FN : string
    Initialize ( FileAddrRec )
    IpParseURL ( URL , FileAddrRec )
    FN := NetToDosPath ( FileAddrRec . Path )
    Result := TMemoryStream . Create
    TMemoryStream ( Result ) . LoadFromFile ( UTF8ToSys ( FN ) )
    FOldURL := URL
    Finalize ( FileAddrRec )

function TIpFileDataProvider . DoGetStream ( const URL : string ) : TStream:
    var
        FileAddrRec : TIpAddrRec
        FN : string
    Initialize ( FileAddrRec )
    IpParseURL ( URL , FileAddrRec )
    FN := NetToDosPath ( FileAddrRec . Path )
    Result := TMemoryStream . Create
    try:
        TMemoryStream ( Result ) . LoadFromFile ( UTF8ToSys ( FN ) )
    except:
        Result . Free
        Result := nil
    Finalize ( FileAddrRec )

procedure TIpFileDataProvider . GetImage ( Sender : TIpHtmlNode ; const URL : string ; var Picture : TPicture ):
    var
        FileAddrRec : TIpAddrRec
        Content , FN : string
    Initialize ( FileAddrRec )
    Picture := nil
    IpParseURL ( URL , FileAddrRec )
    FN := NetToDosPath ( FileAddrRec . Path )
    Content := GetLocalContent ( FN )
    if PosI ( 'IMAGE/' , Content ) > 0 then:
        try:
            Picture := TPicture . Create
            Picture . LoadFromFile ( FN )
        except:
            on EInvalidGraphic do:
                Picture . Free
                Picture := nil
    Finalize ( FileAddrRec )

procedure TIpFileDataProvider . Leave ( Html : TIpHtml ):
    inherited Leave ( Html )
    { Do Nothing }

procedure TIpFileDataProvider . Reference ( const URL : string ):
    inherited Reference ( URL )
    { Do Nothing }

procedure Register:
    RegisterComponents ( 'IPro' , [ TIpFileDataProvider , TIpHTMLDataProvider ] )

end.
