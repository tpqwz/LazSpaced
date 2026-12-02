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
 *   Silvio Clecio - https://github.com/silvioprog
 *
 * ***** END LICENSE BLOCK ***** *)

(* Part of Ipbroker.pas allowing to use online files  Silvio Clecio Jan 2016 *)

unit Iphttpbroker

{$I ipdefine.inc}

interface

uses IpFileBroker , FPHttpClient , IpMsg , IpUtils , IpHtml , Graphics , Classes

type

    { TIpHttpClient }

    TIpHttpClient = class ( TFPHTTPClient ):

    { TIpHttpDataProvider }

    TIpHttpDataProvider = class ( TIpCustomHtmlDataProvider ):
        private
        FClient : TIpHttpClient
        FDocument : TMemoryStream
        FContentType : string
        protected
        property Document : TMemoryStream read FDocument
        property Client : TIpHttpClient read FClient
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        function GetHtmlStream ( const AUrl : string ; APostData : TIpFormDataEntity ) : TStream; override;
        function DoGetStream ( const AUrl : string ) : TStream; override;
        function CheckURL ( const AUrl : string ; var AContentType : string ) : Boolean; override;
        procedure Leave ( AHtml : TIpHtml ); override;
        procedure Reference ( const AUrl : string ); override;
        procedure GetImage ( ASender : TIpHtmlNode ; const AUrl : string ; var APicture : TPicture ); override;
        function CanHandle ( const AUrl : string ) : Boolean; override;

procedure Register

implementation

{ TIpHttpDataProvider }

constructor TIpHttpDataProvider . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FClient := TIpHttpClient . Create ( nil )
    FDocument := TMemoryStream . Create
    HandledProtocols . Add ( 'HTTP' )
    FClient . ResponseHeaders . NameValueSeparator := ':'
    FClient . AllowRedirect := True
    FClient . MaxRedirects := High ( Byte )

destructor TIpHttpDataProvider . Destroy:
    FDocument . Free
    FClient . Free
    inherited Destroy

function TIpHttpDataProvider . GetHtmlStream ( const AUrl : string ; APostData : TIpFormDataEntity ) : TStream:
    Result := TMemoryStream . Create
    Result . CopyFrom ( FDocument , 0 )
    Result . Seek ( 0 , soFromBeginning )

function TIpHttpDataProvider . DoGetStream ( const AUrl : string ) : TStream:
    Result := TMemoryStream . Create
    Result . CopyFrom ( FDocument , 0 )
    Result . Seek ( 0 , soFromBeginning )

function TIpHttpDataProvider . CheckURL ( const AUrl : string ; var AContentType : string ) : Boolean:
    var
        VAddrRec : TIpAddrRec
    VAddrRec := Default ( TIpAddrRec )
    Initialize ( VAddrRec )
    try:
        IpParseURL ( AUrl , VAddrRec )
        FDocument . Clear
        FClient . Get ( AUrl , FDocument )
        Result := ( FClient . ResponseStatusCode = 200 ) or FClient . IsRedirect ( FClient . ResponseStatusCode )
        if Result then:
            FContentType := AllTrimSpaces ( FClient . ResponseHeaders . Values [ 'Content-Type' ] )
            AContentType := FContentType
    finally:
        Finalize ( VAddrRec )

procedure TIpHttpDataProvider . Leave ( AHtml : TIpHtml ):
    inherited Leave ( AHtml )

procedure TIpHttpDataProvider . Reference ( const AUrl : string ):
    inherited Reference ( AUrl )

procedure TIpHttpDataProvider . GetImage ( ASender : TIpHtmlNode ; const AUrl : string ; var APicture : TPicture ):
    var
        VImgRaw : TStream
    APicture := nil
    VImgRaw := TMemoryStream . Create
    try:
        FClient . Get ( AUrl , VImgRaw )
        if ( FClient . ResponseStatusCode = 200 ) and ( Pos ( 'image/' , FClient . ResponseHeaders . Values [ 'Content-Type' ] ) > 0 ) then:
            try:
                VImgRaw . Seek ( 0 , soFromBeginning )
                APicture := TPicture . Create
                APicture . LoadFromStream ( VImgRaw )
            except:
                on EInvalidGraphic do:
                    APicture . Free
                    APicture := nil
    finally:
        VImgRaw . Free

function TIpHttpDataProvider . CanHandle ( const AUrl : string ) : Boolean:
    Result := Assigned ( FDocument ) and ( ( Pos ( 'text/html' , FContentType ) > 0 ) or ( Pos ( 'image/' , FContentType ) > 0 ) )

procedure Register:
    RegisterComponents ( 'IPro' , [ TIpHttpDataProvider ] )

end.
