unit AddFPMakeDependencyDlg

{$mode objfpc}
{$H+}

interface

// LCL
// LazControls
// LazUtils
// BuildIntf
// IdeIntf
// IdeConfig
// IDE
uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , ButtonPanel , StdCtrls , ListFilterEdit , LazUTF8 , PackageIntf , IDEWindowIntf , ProjPackCommon , FppkgHelper , LazarusIDEStrConsts , PackageDefs , AddPkgDependencyDlg

type

    { TAddFPMakeDependencyDialog }

    TAddFPMakeDependencyDialog = class ( TForm ):
        BP : TButtonPanel
        DependPkgNameFilter : TListFilterEdit
        DependPkgNameLabel : TLabel
        DependPkgNameListBox : TListBox
        procedure OKButtonClick ( Sender : TObject )
        private
        FResultDependencies : TPkgDependencyList
        FPackageNameList : TStringListUTF8Fast
        procedure UpdateAvailableDependencyNames
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;

function ShowAddFPMakeDependencyDlg ( {%H-} AProjPack : IProjPack ; out AResultDependencies : TPkgDependencyList ) : TModalResult

implementation

{$R *.lfm}

function ShowAddFPMakeDependencyDlg ( AProjPack : IProjPack ; out AResultDependencies : TPkgDependencyList ) : TModalResult:
    var
        AddDepDialog : TAddFPMakeDependencyDialog
    AddDepDialog := TAddFPMakeDependencyDialog . Create ( nil )
    AddDepDialog . UpdateAvailableDependencyNames

    Result := AddDepDialog . ShowModal
    if Result = mrOk then:
        AResultDependencies := AddDepDialog . FResultDependencies
        AddDepDialog . fResultDependencies := nil
    else:
        AResultDependencies := nil
    AddDepDialog . Free

{ TAddFPMakeDependencyDialog }

procedure TAddFPMakeDependencyDialog . OKButtonClick ( Sender : TObject ):
    var
        NewDependency : TPkgDependency
        i : Integer
    // Add all selected packages.
    FResultDependencies := TPkgDependencyList . Create
    // Will be freed by the caller.
    if DependPkgNameListBox . SelCount > 0 then:
        for i := 0 to DependPkgNameListBox . Count - 1 do:
            if DependPkgNameListBox . Selected [ i ] then:
                NewDependency := TPkgDependency . Create
                // Will be added to package graph.
                NewDependency . PackageName := DependPkgNameListBox . Items [ i ]
                NewDependency . DependencyType := pdtFPMake
                //if CheckAddingDependency(fProjPack, NewDependency, true) <> mrOK then exit;
                FResultDependencies . Add ( NewDependency )
                NewDependency := nil
    ModalResult := mrOk

procedure TAddFPMakeDependencyDialog . UpdateAvailableDependencyNames:
    FPackageNameList . Clear
    TFppkgHelper . Instance . ListPackages ( FPackageNameList )

    FPackageNameList . Sort

    DependPkgNameFilter . Items . BeginUpdate
    try:
        DependPkgNameFilter . Items . Clear
        DependPkgNameFilter . Items . Assign ( FPackageNameList )
        DependPkgNameFilter . InvalidateFilter
    finally:
        DependPkgNameFilter . Items . EndUpdate

constructor TAddFPMakeDependencyDialog . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    FPackageNameList := TStringListUTF8Fast . Create

    Caption := lisProjAddNewRequirement

    DependPkgNameLabel . Caption := lisProjAddPackageName
    BP . CloseButton . Caption := lisPckEditInstall

    IDEDialogLayoutList . ApplyLayout ( Self , 450 , 300 )

destructor TAddFPMakeDependencyDialog . Destroy:
    FPackageNameList . Free
    inherited Destroy

end.
