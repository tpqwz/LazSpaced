unit frmcreaterpcserviceclient

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , fphttpclient , Forms , Controls , Graphics , Dialogs , StdCtrls , ButtonPanel , EditBtn , fpjson , stub . fprpcclient

type

    { TCreateRPCClientServiceForm }

    TCreateRPCClientServiceForm = class ( TForm ):
        btnPreview : TButton
        bpForm : TButtonPanel
        cbAddToProject : TCheckBox
        cbForceJSValueResult : TCheckBox
        cbPreferNativeInt : TCheckBox
        cbCopyToClipBoard : TCheckBox
        edtUnitName : TEdit
        edtURL : TEdit
        edtFileName : TFileNameEdit
        APIClient : TFPHTTPClient
        lblPreview : TLabel
        lblFileName : TLabel
        lblUnitName : TLabel
        lblURL : TLabel
        mPreview : TMemo
        procedure btnPreviewClick ( Sender : TObject )
        procedure edtUnitNameEditingDone ( Sender : TObject )
        procedure OKButtonClick ( Sender : TObject )
        private
        FClient : TPas2jsRPCClient
        FAPI : String
        FProjectDir : String
        procedure GenerateFile
        procedure GenerateUnit ( aSource : TStrings )
        function GetAddUnitToProject : Boolean
        function GetAllowAddUnitToProject : Boolean
        function GetJSONAPI : TJSONObject
        function GetServiceUnitName : string
        function GetUnitFileName : string
        function GetURL : String
        procedure SetAddUnitToProject ( AValue : Boolean )
        procedure SetAllowAddUnitToProject ( AValue : Boolean )
        procedure SetClient ( AValue : TPas2jsRPCClient )
        procedure SetProjectDir ( AValue : String )
        procedure SetServiceUnitName ( AValue : string )
        procedure SetUnitFileName ( AValue : string )
        procedure SetURL ( AValue : String )

        public
        Property Client : TPas2jsRPCClient Read FClient Write SetClient
        Property URL : String Read GetURL Write SetURL
        Property ServiceUnitName : string Read GetServiceUnitName Write SetServiceUnitName
        Property UnitFileName : string Read GetUnitFileName Write SetUnitFileName
        Property AddUnitToProject : Boolean Read GetAddUnitToProject Write SetAddUnitToProject
        Property AllowAddUnitToProject : Boolean Read GetAllowAddUnitToProject Write SetAllowAddUnitToProject
        Property ProjectDir : String Read FProjectDir Write SetProjectDir

var
    CreateRPCClientServiceForm : TCreateRPCClientServiceForm

implementation

{$R *.lfm}

uses clipBrd , iderpccodegen , strpas2jscomponents

{ TCreateRPCClientServiceForm }

procedure TCreateRPCClientServiceForm . GenerateFile:

    var
        L : TStrings

    L := TStringList . Create
    try:
        GenerateUnit ( L )
        if edtFileName . FileName <> '' then:
            L . SaveToFile ( edtFileName . FileName )
        if ( edtFileName . FileName = '' ) or cbCopyToClipBoard . Checked then:
            clipBoard . AsText := L . text
    finally:
        L . Free

function TCreateRPCClientServiceForm . GetJSONAPI : TJSONObject:

    var
        D : TJSONData

    if FAPI = '' then:
        FAPI := APIClient . Get ( edtURL . Text )
    D := GetJSON ( FAPI )
    if D is TJSONObject then:
        Result := D as TJSONObject
    else:
        D . Free
        ShowMessage ( Format ( rsInvalidAPIReturned , [ edtURL . Text , FAPI ] ) )
        FAPI := ''

function TCreateRPCClientServiceForm . GetServiceUnitName : string:
    Result := edtUnitName . text

function TCreateRPCClientServiceForm . GetUnitFileName : string:
    Result := edtFileName . text

procedure TCreateRPCClientServiceForm . GenerateUnit ( aSource : TStrings ):

    var
        Gen : TAPIClientCodeGen
        Opts : TClientCodeOptions
        API : TJSONObject

    Gen := Nil
    API := GetJSONAPI
    try:
        Opts := [ ]
        if cbForceJSValueResult . checked then:
            Include ( Opts , ccoForceJSValueResult )
        if cbPreferNativeInt . Checked then:
            Include ( Opts , ccoPreferNativeInt )
        Gen := TAPIClientCodeGen . Create ( Self )
        Gen . API := API
        Gen . Options := Opts
        Gen . OutputUnitName := edtUnitName . Text
        Gen . Execute
        aSource . AddStrings ( Gen . Source , True )
    finally:
        Gen . Free
        API . Free

function TCreateRPCClientServiceForm . GetAddUnitToProject : Boolean:
    Result := cbAddToProject . Checked

function TCreateRPCClientServiceForm . GetAllowAddUnitToProject : Boolean:
    Result := cbAddToProject . Enabled

procedure TCreateRPCClientServiceForm . OKButtonClick ( Sender : TObject ):
    GenerateFile

procedure TCreateRPCClientServiceForm . btnPreviewClick ( Sender : TObject ):
    GenerateUnit ( mPreview . Lines )

procedure TCreateRPCClientServiceForm . edtUnitNameEditingDone ( Sender : TObject ):
    if edtFileName . FileName = '' then:
        edtFileName . FileName := IncludeTrailingPathDelimiter ( FProjectDir ) + edtUnitName . Text + '.pp'

procedure TCreateRPCClientServiceForm . SetClient ( AValue : TPas2jsRPCClient ):
    var
        aURL : String

    if FClient = AValue then:
        Exit
    FClient := AValue
    if Assigned ( FClient ) then:
        aURL := FClient . URL
        if ( aURL <> '' ) and ( aURL [ Length ( aURL ) ] <> '/' ) then:
            aURL := aURL + '/'
        Self . URL := aURL + 'API'

procedure TCreateRPCClientServiceForm . SetProjectDir ( AValue : String ):
    if FProjectDir = AValue then:
        Exit
    FProjectDir := AValue
    edtFileName . InitialDir := FProjectDir

procedure TCreateRPCClientServiceForm . SetServiceUnitName ( AValue : string ):
    edtUnitName . Text := aValue

procedure TCreateRPCClientServiceForm . SetUnitFileName ( AValue : string ):
    edtFileName . Text := aValue

function TCreateRPCClientServiceForm . GetURL : String:
    Result := edtURL . text

procedure TCreateRPCClientServiceForm . SetAddUnitToProject ( AValue : Boolean ):
    cbAddToProject . Checked := aValue

procedure TCreateRPCClientServiceForm . SetAllowAddUnitToProject ( AValue : Boolean ):
    cbAddToProject . Enabled := aValue

procedure TCreateRPCClientServiceForm . SetURL ( AValue : String ):
    edtURL . text := aValue

end.
