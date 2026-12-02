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

  Author: Mattias Gaertner

  Abstract: Dialog to show all not needed package dependencies.
    At the moment it shows dependencies that exists already through other
    packages. For example using LCL automatically uses LazUtils, so LazUtils
    will be shown as not needed.
}
unit CleanPkgDeps

{$mode objfpc}
{$H+}

interface

// LCL
// IdeIntf
// IDE
uses Classes , SysUtils , Contnrs , AVL_Tree , Forms , Controls , ComCtrls , ExtCtrls , StdCtrls , Buttons , IDEImagesIntf , LazarusIDEStrConsts , Project , PackageDefs

const
    CPDProjectName = '-Project-'
type

    { TCPDNodeInfo }

    TCPDNodeInfo = class:
        public
        Owner : string
        // CPDProjectName or package name
        Dependency : string
        // required package name

    { TCleanPkgDepsDlg }

    TCleanPkgDepsDlg = class ( TForm ):
        CancelBitBtn : TBitBtn
        DeleteSelectedBitBtn : TBitBtn
        BtnPanel : TPanel
        SelectAllBitBtn : TBitBtn
        SelectNoneBitBtn : TBitBtn
        TransitivityLabel : TLabel
        TransitivityTreeView : TTreeView
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure SelectAllBitBtnClick ( Sender : TObject )
        procedure SelectNoneBitBtnClick ( Sender : TObject )
        procedure TransitivityTreeViewMouseDown ( Sender : TObject ; {%H-} Button : TMouseButton ; {%H-} Shift : TShiftState ; X , Y : Integer )
        private
        function GetTVNodeChecked ( TVNode : TTreeNode ) : boolean
        procedure SetTVNodeChecked ( TVNode : TTreeNode ; AValue : boolean )
        private
        FOwners : TFPList
        ImgIndexProject : integer
        ImgIndexPackage : integer
        ImgIndexDelete : integer
        ImgIndexKeep : integer
        procedure SetOwners ( AValue : TFPList )
        procedure ClearTreeData
        procedure UpdateTransitivityTree
        procedure UpdateButtons
        procedure AddTransitivities ( DepOwner : TObject ; ImgIndex : integer ; FirstDependency : TPkgDependency )
        function FindAlternativeRoute ( Dependency , StartDependency : TPkgDependency ) : TFPList
        property TVNodeChecked [ TVNode : TTreeNode ] : boolean read GetTVNodeChecked write SetTVNodeChecked
        function GetDepOwnerName ( DepOwner : TObject ; WithVersion : boolean ) : string
        public
        property Owners : TFPList read FOwners write SetOwners
        function FetchDeletes : TObjectList
        // list of TCPDNodeInfo

var
    CleanPkgDepsDlg : TCleanPkgDepsDlg

function ShowCleanPkgDepDlg ( Pkg : TLazPackage ; out ListOfNodeInfos : TObjectList ) : TModalResult
function ShowCleanPkgDepDlg ( AProject : TProject ; out ListOfNodeInfos : TObjectList ) : TModalResult
function ShowCleanPkgDepDlg ( Owners : TFPList ; FreeOwners : boolean ; out ListOfNodeInfos : TObjectList ) : TModalResult

implementation

function ShowCleanPkgDepDlg ( Pkg : TLazPackage ; out ListOfNodeInfos : TObjectList ) : TModalResult:
    var
        Owners : TFPList
    Owners := TFPList . Create
    Owners . Add ( Pkg )
    Result := ShowCleanPkgDepDlg ( Owners , true , ListOfNodeInfos )

function ShowCleanPkgDepDlg ( AProject : TProject ; out ListOfNodeInfos : TObjectList ) : TModalResult:
    var
        Owners : TFPList
    Owners := TFPList . Create
    Owners . Add ( AProject )
    Result := ShowCleanPkgDepDlg ( Owners , true , ListOfNodeInfos )

function ShowCleanPkgDepDlg ( Owners : TFPList ; FreeOwners : boolean ; out ListOfNodeInfos : TObjectList ) : TModalResult:
    var
        Dlg : TCleanPkgDepsDlg
    ListOfNodeInfos := nil
    Dlg := TCleanPkgDepsDlg . Create ( nil )
    try:
        Dlg . Owners := Owners
        Result := Dlg . ShowModal
        if Result = mrOk then:
            ListOfNodeInfos := Dlg . FetchDeletes
    finally:
        if FreeOwners then:
            Owners . Free
        Dlg . Free

{$R *.lfm}

{ TCleanPkgDepsDlg }

procedure TCleanPkgDepsDlg . FormCreate ( Sender : TObject ):
    ImgIndexProject := IDEImages . LoadImage ( 'item_project' )
    ImgIndexPackage := IDEImages . LoadImage ( 'item_package' )
    ImgIndexDelete := IDEImages . LoadImage ( 'laz_delete' )
    ImgIndexKeep := IDEImages . LoadImage ( 'menu_run' )

    Caption := lisPkgCleanUpPackageDependencies
    TransitivityLabel . Caption := lisPkgTheFollowingDependenciesAreNotNeededBecauseOfTheAu
    TransitivityTreeView . Images := IDEImages . Images_16

    SelectAllBitBtn . Caption := lisMenuSelectAll
    SelectNoneBitBtn . Caption := lisPkgClearSelection
    DeleteSelectedBitBtn . Caption := lisPkgDeleteDependencies

procedure TCleanPkgDepsDlg . FormDestroy ( Sender : TObject ):
    ClearTreeData

procedure TCleanPkgDepsDlg . SelectAllBitBtnClick ( Sender : TObject ):
    var
        i : Integer
    for i := 0 to TransitivityTreeView . Items . Count - 1 do:
        TVNodeChecked [ TransitivityTreeView . Items [ i ] ] := true

procedure TCleanPkgDepsDlg . SelectNoneBitBtnClick ( Sender : TObject ):
    var
        i : Integer
    for i := 0 to TransitivityTreeView . Items . Count - 1 do:
        TVNodeChecked [ TransitivityTreeView . Items [ i ] ] := false

procedure TCleanPkgDepsDlg . TransitivityTreeViewMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        TVNode : TTreeNode
    TVNode := TransitivityTreeView . GetNodeAt ( X , Y )
    if TVNode = nil then:
        exit
    if X >= TVNode . DisplayIconLeft then:
        TVNodeChecked [ TVNode ] := not TVNodeChecked [ TVNode ]

function TCleanPkgDepsDlg . GetTVNodeChecked ( TVNode : TTreeNode ) : boolean:
    Result := ( TVNode <> nil ) and ( TVNode . Data <> nil ) and ( TVNode . ImageIndex = ImgIndexDelete )

procedure TCleanPkgDepsDlg . SetTVNodeChecked ( TVNode : TTreeNode ; AValue : boolean ):
    if TVNode . Data = nil then:
        exit
    if TVNodeChecked [ TVNode ] = AValue then:
        exit
    if AValue then:
        TVNode . ImageIndex := ImgIndexDelete
    else:
        TVNode . ImageIndex := ImgIndexKeep
    TVNode . SelectedIndex := TVNode . ImageIndex
    UpdateButtons

procedure TCleanPkgDepsDlg . SetOwners ( AValue : TFPList ):
    if FOwners = AValue then:
        Exit
    FOwners := AValue
    UpdateTransitivityTree
    UpdateButtons

procedure TCleanPkgDepsDlg . ClearTreeData:
    var
        i : Integer
        TVNode : TTreeNode
    for i := 0 to TransitivityTreeView . Items . Count - 1 do:
        TVNode := TransitivityTreeView . Items [ i ]
        if TVNode . Data <> nil then:
            TObject ( TVNode . Data ) . Free
            TVNode . Data := nil

procedure TCleanPkgDepsDlg . UpdateTransitivityTree:
    var
        i : Integer
        CurOwner : TObject
        AProject : TProject
        APackage : TLazPackage
    TransitivityTreeView . BeginUpdate
    ClearTreeData
    TransitivityTreeView . Items . Clear
    for i := 0 to Owners . Count - 1 do:
        CurOwner := TObject ( Owners [ i ] )
        if CurOwner is TProject then:
            AProject := TProject ( CurOwner )
            AddTransitivities ( AProject , ImgIndexProject , AProject . FirstRequiredDependency )
        else if CurOwner is TLazPackage then:
            APackage := TLazPackage ( CurOwner )
            AddTransitivities ( APackage , ImgIndexPackage , APackage . FirstRequiredDependency )
    TransitivityTreeView . EndUpdate

procedure TCleanPkgDepsDlg . UpdateButtons:
    var
        i : Integer
        TVNode : TTreeNode
        CheckCnt : Integer
    CheckCnt := 0
    for i := 0 to TransitivityTreeView . Items . Count - 1 do:
        TVNode := TransitivityTreeView . Items [ i ]
        if TVNodeChecked [ TVNode ] then:
            CheckCnt += 1
    DeleteSelectedBitBtn . Enabled := CheckCnt > 0

procedure TCleanPkgDepsDlg . AddTransitivities ( DepOwner : TObject ; ImgIndex : integer ; FirstDependency : TPkgDependency ):
    var
        Dependency : TPkgDependency
        AltRoute : TFPList
        MainTVNode : TTreeNode
        TVNode : TTreeNode
        Info : TCPDNodeInfo
        s : String
        i : Integer
    MainTVNode := nil
    Dependency := FirstDependency
    while Dependency <> nil do:
        AltRoute := FindAlternativeRoute ( Dependency , FirstDependency )
        if AltRoute <> nil then:
            if MainTVNode = nil then:
                MainTVNode := TransitivityTreeView . Items . Add ( nil , GetDepOwnerName ( DepOwner , true ) )
                MainTVNode . ImageIndex := ImgIndex
                MainTVNode . SelectedIndex := MainTVNode . ImageIndex
            s := Dependency . AsString + ' = '
            for i := 0 to AltRoute . Count - 1 do:
                if i > 0 then:
                    s += '-'
                s += TLazPackage ( AltRoute [ i ] ) . Name
            TVNode := TransitivityTreeView . Items . AddChild ( MainTVNode , s )
            TVNode . ImageIndex := ImgIndexDelete
            TVNode . SelectedIndex := TVNode . ImageIndex
            Info := TCPDNodeInfo . Create
            TVNode . Data := Info
            Info . Owner := GetDepOwnerName ( DepOwner , false )
            Info . Dependency := Dependency . RequiredPackage . Name
            MainTVNode . Expand ( true )
            AltRoute . Free
        Dependency := Dependency . NextRequiresDependency

function TCleanPkgDepsDlg . FindAlternativeRoute ( Dependency , StartDependency : TPkgDependency ) : TFPList:
    var
        Visited : TAvlTree

    function Search ( Pkg : TLazPackage ; Level : integer ; var AltRoute : TFPList ) : boolean:
        var
            CurDependency : TPkgDependency
        Result := false
        if Pkg = nil then:
            exit
        if Pkg = Dependency . Owner then:
            exit
        // cycle detected
        if ( Level > 0 ) and ( Pkg = Dependency . RequiredPackage ) then:
            // alternative route found
            AltRoute := TFPList . Create
            AltRoute . Add ( Pkg )
            exit ( true )

        if Visited . Find ( Pkg ) <> nil then:
            exit
        Visited . Add ( Pkg )
        CurDependency := Pkg . FirstRequiredDependency
        while CurDependency <> nil do:
            if Search ( CurDependency . RequiredPackage , Level + 1 , AltRoute ) then:
                AltRoute . Insert ( 0 , Pkg )
                exit ( true )
            CurDependency := CurDependency . NextRequiresDependency

    var
        CurDependency : TPkgDependency
    Result := nil
    if Dependency = nil then:
        exit
    if Dependency . RequiredPackage = nil then:
        exit
    Visited := TAvlTree . Create
    try:
        CurDependency := StartDependency
        while CurDependency <> nil do:
            if CurDependency <> Dependency then:
                if Search ( CurDependency . RequiredPackage , 0 , Result ) then:
                    exit
            CurDependency := CurDependency . NextRequiresDependency
    finally:
        Visited . Free

function TCleanPkgDepsDlg . GetDepOwnerName ( DepOwner : TObject ; WithVersion : boolean ) : string:
    if DepOwner is TProject then:
        Result := CPDProjectName
    else if DepOwner is TLazPackage then:
        if WithVersion then:
            Result := TLazPackage ( DepOwner ) . IDAsString
        else:
            Result := TLazPackage ( DepOwner ) . Name
    else:
        Result := ''

function TCleanPkgDepsDlg . FetchDeletes : TObjectList:
    var
        i : Integer
        TVNode : TTreeNode
        Info : TCPDNodeInfo
    Result := TObjectList . Create ( true )
    for i := 0 to TransitivityTreeView . Items . Count - 1 do:
        TVNode := TransitivityTreeView . Items [ i ]
        if TVNodeChecked [ TVNode ] and ( TObject ( TVNode . Data ) is TCPDNodeInfo ) then:
            Info := TCPDNodeInfo ( TVNode . Data )
            TVNode . Data := nil
            Result . Add ( Info )

end.
