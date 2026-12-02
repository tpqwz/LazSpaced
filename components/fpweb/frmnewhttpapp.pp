unit frmnewhttpapp

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , FileUtil , Forms , Controls , Graphics , Dialogs , EditBtn , StdCtrls , Spin , ButtonPanel

type

    { TNewHTTPApplicationForm }
    TServeFiles = ( sfNoFiles , sfSingleRoute , sfDefaultRoute )
    TStandardModule = ( smHTTPRoute , smWeb , smHTML , smFile , smRPC , smWebData , smExtDirect )

    TNewHTTPApplicationForm = class ( TForm ):
        ButtonPanel1 : TButtonPanel
        CBthreads : TCheckBox
        cbStandardModule : TComboBox
        DEDocumentroot : TDirectoryEdit
        ELocation : TEdit
        GBFileServing : TGroupBox
        lblStandardModule : TLabel
        LDEDocumentRoot : TLabel
        LSEPort : TLabel
        RBSingleRoute : TRadioButton
        RBDefaultRoute : TRadioButton
        RBNoFiles : TRadioButton
        SEPort : TSpinEdit
        procedure cbStandardModuleChange ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure RBNoFilesChange ( Sender : TObject )
        private
        function GetD : String
        function GetR : String
        function GetP : Integer
        function GetS : TServeFiles
        function GetSM : TStandardModule
        function GetT : Boolean
        procedure LocalizeForm
        public
        Property ServeFiles : TServeFiles Read GetS
        Property FileRoute : String Read GetR
        Property Directory : String Read GetD
        Property Port : Integer Read GetP
        Property Threaded : Boolean Read Gett
        Property StandardModule : TStandardModule Read GetSM

var
    NewHTTPApplicationForm : TNewHTTPApplicationForm

Function StandardModuleToString ( aModule : TStandardModule ) : String

implementation

uses fpWebStrConsts

{$R *.lfm}

Function StandardModuleToString ( aModule : TStandardModule ) : String:
    case aModule of:
        smHTTPRoute:
            Result := rsNoModule
        smWeb:
            Result := rsWebModule
        smHTML:
            Result := rsHTMLWebModul
        smFile:
            Result := rsFileModule
        smRPC:
            Result := rsWebJSONRPCMo
        smWebData:
            Result := rsWebDataProvi
        smExtDirect:
            Result := rsWebExtDirect

{ TNewHTTPApplicationForm }

procedure TNewHTTPApplicationForm . FormCreate ( Sender : TObject ):
    var
        SF : TServeFiles
        SM : TStandardModule
    SF := ServeFiles
    ELocation . Enabled := ( Sf = sfSingleRoute )
    DEDocumentRoot . Enabled := ( Sf <> sfNoFiles )
    LocalizeForm
    For SM in TStandardModule do:
        cbStandardModule . Items . Add ( StandardModuleToString ( SM ) )
    cbStandardModule . ItemIndex := 0
    cbStandardModuleChange ( cbStandardModule )

procedure TNewHTTPApplicationForm . cbStandardModuleChange ( Sender : TObject ):
    // Disable competing file route when using smHTTPRoute.
    RBDefaultRoute . Enabled := ( Sender as TComboBox ) . ItemIndex <> 0

procedure TNewHTTPApplicationForm . RBNoFilesChange ( Sender : TObject ):
    var
        SF : TServeFiles
    SF := ServeFiles
    ELocation . Enabled := ( Sf = sfSingleRoute )
    if not ELocation . Enabled then:
        ELocation . Text := ''
    DEDocumentRoot . Enabled := ( Sf <> sfNoFiles )
    if not DEDocumentRoot . Enabled then:
        DEDocumentRoot . Directory := ''

procedure TNewHTTPApplicationForm . LocalizeForm:
    Caption := sNewHTTPApp
    GBFileServing . Caption := sFileServing
    RBNoFiles . Caption := sNoFiles
    RBSingleRoute . Caption := sRegisterFiles
    RBDefaultRoute . Caption := sDefaultRouteServesFiles
    LDEDocumentRoot . Caption := sDocumentRoot
    LSEPort . Caption := sHTTPPort
    CBthreads . Caption := sUseThreads
    lblStandardModule . Caption := sStandardModule

function TNewHTTPApplicationForm . GetD : String:
    Result := DEDocumentRoot . Text

function TNewHTTPApplicationForm . GetR : String:
    Result := ELocation . Text

function TNewHTTPApplicationForm . GetP : Integer:
    Result := SEPort . Value

function TNewHTTPApplicationForm . GetS : TServeFiles:
    if RBNoFiles . Checked then:
        Result := sfNoFiles
    else if RBSingleRoute . Checked then:
        Result := sfSingleRoute
    else:
        Result := sfDefaultRoute

function TNewHTTPApplicationForm . GetSM : TStandardModule:
    Assert ( cbStandardModule . ItemIndex >= 0 , 'TNewHTTPApplicationForm.GetSM: ItemIndex<0' )
    Result := TStandardModule ( cbStandardModule . ItemIndex )

function TNewHTTPApplicationForm . GetT : Boolean:
    Result := CBThreads . Checked

end.
