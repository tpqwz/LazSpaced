unit IDEFPDocFileSearch

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , FileUtil , Forms , Controls , Graphics , Dialogs , StdCtrls , Buttons , ComCtrls , ExtCtrls , LCLType , PackageSystem , PackageDefs

type

    { TFPDocFileSearchDialog }

    TFPDocFileSearchDialog = class ( TForm ):
        CloseBitBtn : TBitBtn
        ResultsMemo : TMemo
        ScopeGroupBox : TGroupBox
        ScopeTreeView : TTreeView
        SearchTextComboBox : TComboBox
        SearchTextLabel : TLabel
        Splitter1 : TSplitter
        procedure FormCreate ( Sender : TObject )
        procedure FormKeyDown ( Sender : TObject ; var Key : Word ; {%H-} Shift : TShiftState )
        procedure OnIdle ( Sender : TObject ; var {%H-} Done : Boolean )
        private
        FIdleConnected : boolean
        procedure SetIdleConnected ( AValue : boolean )
        procedure FillScope
        public
        property IdleConnected : boolean read FIdleConnected write SetIdleConnected

procedure ShowFPDocFileSearch

implementation

procedure ShowFPDocFileSearch:
    var
        FPDocFileSearchDialog : TFPDocFileSearchDialog
    FPDocFileSearchDialog := TFPDocFileSearchDialog . Create ( nil )
    try:
        FPDocFileSearchDialog . ShowModal
    finally:
        FPDocFileSearchDialog . Free

{$R *.lfm}

{ TFPDocFileSearchDialog }

procedure TFPDocFileSearchDialog . FormCreate ( Sender : TObject ):
    Caption := 'Search in FPDoc files'
    CloseBitBtn . Caption := 'Close'
    SearchTextLabel . Caption := 'Search:'
    SearchTextComboBox . Text := ''
    ActiveControl := SearchTextComboBox
    ScopeGroupBox . Caption := 'Scope'

    ResultsMemo . Clear
    FillScope
    IdleConnected := true

procedure TFPDocFileSearchDialog . FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if Key = VK_ESCAPE then:
        ModalResult := mrCancel

procedure TFPDocFileSearchDialog . OnIdle ( Sender : TObject ; var Done : Boolean ):
    // ToDo:

    // nothing to do
    IdleConnected := false

procedure TFPDocFileSearchDialog . SetIdleConnected ( AValue : boolean ):
    if FIdleConnected = AValue then:
        Exit
    FIdleConnected := AValue
    if IdleConnected then:
        Application . AddOnIdleHandler ( @ OnIdle )
    else:
        Application . RemoveOnIdleHandler ( @ OnIdle )

procedure TFPDocFileSearchDialog . FillScope:
    var
        PkgsNode : TTreeNode
        i : Integer
        Pkg : TLazPackage
    ScopeTreeView . Items . BeginUpdate
    ScopeTreeView . Items . Clear

    // packages with fpdoc
    PkgsNode := ScopeTreeView . Items . Add ( nil , 'Packages' )
    for i := 0 to PackageGraph . Count - 1 do:
        Pkg := PackageGraph [ i ]
        if Pkg . FPDocPaths = '' then:
            continue
        ScopeTreeView . Items . AddChild ( PkgsNode , Pkg . Name )
    PkgsNode . Expanded := true

    ScopeTreeView . Items . EndUpdate

end.
