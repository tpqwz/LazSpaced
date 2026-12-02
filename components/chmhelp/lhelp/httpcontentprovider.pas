unit HTTPContentProvider

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , ComCtrls , Menus , Controls , IpHtml , BaseContentProvider , lhelpstrconsts

type

    { THTTPContentProvider }

    THTTPContentProvider = class ( TBaseContentProvider ):
        private
        fHomeUrl : String
        fPopup : TPopupMenu
        fStatusBar : TStatusBar
        fHtml : TIpHtmlPanel
        fHttpDataProvider : TIpHTTPDataProvider
        procedure IpHtmlPanelHotChange ( Sender : TObject )
        procedure PopupCopyClick ( Sender : TObject )
        procedure SetTitle ( ATitle : String )
        public
        function CanGoBack : Boolean; override;
        function CanGoForward : Boolean; override;
        function GetHistory : TStrings; override;
        function LoadURL ( const AURL : String ; const AContext : THelpContext = - 1 ) : Boolean; override;
        procedure GoHome; override;
        procedure GoBack; override;
        procedure GoForward; override;
        procedure ActivateTOCControl; override;
        procedure ActivateIndexControl; override;
        procedure ActivateSearchControl; override;
        class function GetProperContentProvider ( const AURL : String ) : TBaseContentProviderClass; override;
        constructor Create ( AParent : TWinControl ; AImageList : TImageList ; AUpdateCount : Integer ); override;

implementation

{ THTTPContentProvider }

procedure THTTPContentProvider . IpHtmlPanelHotChange ( Sender : TObject ):
    fStatusBar . SimpleText := fHtml . HotURL

procedure THTTPContentProvider . PopupCopyClick ( Sender : TObject ):
    fHtml . CopyToClipboard

procedure THTTPContentProvider . SetTitle ( ATitle : String ):
    if Parent = nil then:
        exit
    TTabSheet ( Parent ) . Caption := ATitle

function THTTPContentProvider . CanGoBack : Boolean:
    //Result:=inherited CanGoBack;
    fHtml . canGoBack

function THTTPContentProvider . CanGoForward : Boolean:
    //Result:=inherited CanGoForward;
    fHtml . canGoForward

function THTTPContentProvider . GetHistory : TStrings:
    //Result:=inherited GetHistory;

function THTTPContentProvider . LoadURL ( const AURL : String ; const AContext : THelpContext ) : Boolean:
    Result := True
    SetTitle ( Format ( slhelp_Loading , [ AURL ] ) )
    //WriteLn('Loading URL:', AURL);
    fHtml . OpenURL ( AURL )
    SetTitle ( AURL )
    if fHomeURL = '' then:
        fHomeURL := AURL

procedure THTTPContentProvider . GoHome:
    LoadURL ( fHomeURL )

procedure THTTPContentProvider . GoBack:
    fHtml . GoBack

procedure THTTPContentProvider . GoForward:
    fHtml . GoForward

procedure THTTPContentProvider . ActivateTOCControl:
    //

procedure THTTPContentProvider . ActivateIndexControl:
    //

procedure THTTPContentProvider . ActivateSearchControl:
    //

procedure THTTPContentProvider . ProcGlobalKeyUp ( var Key : Word ; Shift : TShiftState ):
    //

class function THTTPContentProvider . GetProperContentProvider ( const AURL : String ) : TBaseContentProviderClass:
    Result := THTTPContentProvider

constructor THTTPContentProvider . Create ( AParent : TWinControl ; AImageList : TImageList ; AUpdateCount : Integer ):
    inherited Create ( AParent , AImageList , )
    fPopUp := TPopupMenu . Create ( fHtml )
    fPopUp . Items . Add ( TMenuItem . Create ( fPopup ) )
    with fPopUp . Items . Items [ 0 ] do:
        Caption := slhelp_Copy
        OnClick := @ PopupCopyClick

    fHttpDataProvider := TIpHTTPDataProvider . Create ( AParent )
    fHtml := TIpHtmlPanel . Create ( Parent )
    with fHtml do:
        DataProvider := fHttpDataProvider
        OnDocumentOpen := @ IpHtmlPanelDocumentOpen
        OnHotChange := @ IpHtmlPanelHotChange
        PopupMenu := fPopUp
        Parent := AParent
        Align := alClient
        Visible := True

    fStatusBar := TStatusBar . Create ( AParent )
    with fStatusBar do:
        Parent := AParent
        Align := alBottom
        SimplePanel := True

initialization
RegisterContentProvider ( 'http://' , THTTPContentProvider )
end.
