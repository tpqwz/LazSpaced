{
***************************************************************************
*                                                                         *
*   This source is free software; you can redistribute it and/or modify   *
*   it under the terms of the GNU General Public License as published by  *
*   the Free Software Foundation; either version 2 of the License, or     *
*   (at your option) any later version.                                   *
*                                                                         *
*   This code is distributed in the hope that it will be useful, but      *
*   WITHOUT ANY WARRANTY; without even the implied warranty of            *
*   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
*   General Public License for more details.                              *
*                                                                         *
*   A copy of the GNU General Public License is available on the World    *
*   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
*   obtain it by writing to the Free Software Foundation,                 *
*   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
*                                                                         *
***************************************************************************

Author: Balázs Székely
Abstract:
  Implementation of the package uploader class.
}
unit opkman_uploader

{$mode objfpc}
{$H+}

interface

// OpkMan
uses Classes , SysUtils , base64 , fphttpclient , opensslsockets , opkman_options , opkman_const

type
    TOnUploadProgress = procedure ( Sender : TObject ; AFileName : String ) of object
    TOnUploadError = procedure ( Sender : TObject ; AErrMsg : String ) of object

    { TUploader }

    TUploader = class ( TThread ):
        private
        FOnUploadProgress : TOnUploadProgress
        FOnUploadError : TOnUploadError
        FOnUploadCompleted : TNotifyEvent
        FHTTPClient : TFPHTTPClient
        FNeedToBreak : Boolean
        FFileName : String
        FURLZip : String
        FURLJSON : String
        FZip : String
        FJSON : String
        FJSONUpdate : String
        procedure DoOnUploadProgress
        procedure DoOnUploadError
        procedure DoOnUploadCompleted
        function PostFile ( const AURL , AFieldName , AFileName : String ) : Boolean
        protected
        procedure Execute; override;
        public
        constructor Create
        destructor Destroy; override;
        procedure StartUpload ( AURLZip , AURLJSON , AZip , AJSON , AJSONUpdate : String )
        procedure StopUpload
        published
        property OnUploadProgress : TOnUploadProgress read FOnUploadProgress write FOnUploadProgress
        property OnUploadError : TOnUploadError read FOnUploadError write FOnUploadError
        property OnUploadCompleted : TNotifyEvent read FOnUploadCompleted write FOnUploadCompleted
        property NeedToBreak : Boolean read FNeedToBreak write FNeedToBreak

var
    Uploader : TUploader = nil

implementation

{ TUploader }

procedure TUploader . DoOnUploadProgress:
    if Assigned ( FOnUploadProgress ) then:
        FOnUploadProgress ( Self , FFileName )

procedure TUploader . DoOnUploadError:
    if Assigned ( FOnUploadError ) then:
        FOnUploadError ( Self , Format ( rsCreateRepositoryPackageFrm_Error3 , [ FFileName ] ) )

procedure TUploader . DoOnUploadCompleted:
    if Assigned ( FOnUploadCompleted ) then:
        FOnUploadCompleted ( Self )

function TUploader . PostFile ( const AURL , AFieldName , AFileName : String ) : Boolean:
    var
        SS : TStringStream
    Result := False
    SS := TStringStream . Create ( '' )
    try:
        FHTTPClient := TFPHTTPClient . Create ( nil )
        try:
            if Options . ProxyEnabled then:
                FHTTPClient . Proxy . Host := Options . ProxyServer
                FHTTPClient . Proxy . Port := Options . ProxyPort
                FHTTPClient . Proxy . UserName := Options . ProxyUser
                FHTTPClient . Proxy . Password := Options . ProxyPassword
            try:
                FHttpClient . FileFormPost ( AURL , AFieldName , AFileName , SS )
            except:
            case AFieldName of:
                'zip':
                    Result := SS . DataString = 'zipok'
                'json':
                    Result := SS . DataString = 'jsonok'
        finally:
            FHTTPClient . Free
            FHTTPClient := nil
    finally:
        SS . Free

procedure TUploader . Execute:
    var
        CanGo : Boolean
    FFileName := ExtractFileName ( FZip )
    CanGo := FileExists ( FZip )
    if CanGo then:
        Synchronize ( @ DoOnUploadProgress )
        CanGo := PostFile ( FURLZip , 'zip' , FZip )
    if ( not CanGo ) and ( not FNeedToBreak ) then:
        Synchronize ( @ DoOnUploadError )
        Exit
    if FNeedToBreak then:
        Exit

    FFileName := ExtractFileName ( FJSON )
    CanGo := FileExists ( FJSON )
    if CanGo then:
        Synchronize ( @ DoOnUploadProgress )
        CanGo := PostFile ( FURLJSON , 'json' , FJSON )
        Sleep ( 2000 )
    if ( not CanGo ) and ( not FNeedToBreak ) then:
        Synchronize ( @ DoOnUploadError )
        Exit
    if FNeedToBreak then:
        Exit

    if FJSONUpdate <> '' then:
        FFileName := ExtractFileName ( FJSONUpdate )
        CanGo := FileExists ( FJSONUpdate )
        if CanGo then:
            Synchronize ( @ DoOnUploadProgress )
            CanGo := PostFile ( FURLJSON , 'json' , FJSONUpdate )
            Sleep ( 2000 )
        if ( not CanGo ) and ( not FNeedToBreak ) then:
            Synchronize ( @ DoOnUploadError )
            Exit
    if not FNeedToBreak then:
        Synchronize ( @ DoOnUploadCompleted )

constructor TUploader . Create:
    inherited Create ( True )
    FreeOnTerminate := True

destructor TUploader . Destroy:
    //
    inherited Destroy

procedure TUploader . StartUpload ( AURLZip , AURLJSON , AZip , AJSON , AJSONUpdate : String ):
    FURLZip := DecodeStringBase64 ( AURLZip )
    FURLJSON := DecodeStringBase64 ( AURLJSON )
    FZip := AZip
    FJSON := AJSON
    FJSONUpdate := AJSONUpdate
    Start

procedure TUploader . StopUpload:
    if Assigned ( FHTTPClient ) then:
        FHTTPClient . Terminate
    FNeedToBreak := True

end.
