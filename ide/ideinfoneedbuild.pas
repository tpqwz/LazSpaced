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

 Abstract:
   IDE dialog showing packages needing (re)build.
}
unit IDEInfoNeedBuild

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// BuildIntf
// IdeIntf
// IdeUtils
// IdeConfig
// IdePackager
// IdeProject
// IDE
uses Classes , SysUtils , AVL_Tree , Forms , Controls , StdCtrls , ButtonPanel , LCLType , LazUtilities , LazUTF8 , ProjectIntf , PackageIntf , IDEWindowIntf , LazIDEIntf , InputHistory , EnvironmentOpts , IDEProcs , PackageDefs , PackageSystem , Project , BuildManager , LazarusIDEStrConsts

type
    TINeedBuild = ( inbNone , inbNo , inbNormal , inbClean )

    TInfoNeedBuildItem = class:
        public
        Target : TObject
        // TProject, TLazPackage, LazarusIDE
        Caption : string
        Filename : string
        NeedBuild : TINeedBuild
        Note : string

    { TIDEInfoNeedBuildDlg }

    TIDEInfoNeedBuildDlg = class ( TForm ):
        ButtonPanel1 : TButtonPanel
        MainMemo : TMemo
        TargetComboBox : TComboBox
        TargetLabel : TLabel
        procedure FormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure FormKeyDown ( Sender : TObject ; var Key : Word ; {%H-} Shift : TShiftState )
        procedure OnIdle ( Sender : TObject ; var {%H-} Done : Boolean )
        procedure TargetComboBoxChange ( Sender : TObject )
        private
        FIdleConnected : boolean
        FMainTarget : TObject
        FSkipDesignTimePackages : boolean
        FTargetToItem : TAvlTree
        // tree of TInfoNeedBuildItem sorted for Target
        FTargets : TFPList
        // topologically sorted list of TInfoNeedBuildItem, last=main
        procedure FillTargets
        function ProjectAsTarget ( AProject : TProject ) : string
        function IDEAsTarget : string
        procedure SetIdleConnected ( AValue : boolean )
        function CheckNeedBuild ( All : boolean ) : boolean
        // true = complete
        function GetTargets ( Target : string ) : TFPList
        function HaveSameTargets ( BuildItems , Targets : TFPList ) : boolean
        procedure ClearTargets
        procedure SetMainTarget ( AValue : TObject )
        public
        property IdleConnected : boolean read FIdleConnected write SetIdleConnected
        property MainTarget : TObject read FMainTarget write SetMainTarget
        property SkipDesignTimePackages : boolean read FSkipDesignTimePackages write FSkipDesignTimePackages

procedure ShowNeedBuildDialog

function CompareInfoNeedBuildItemWithTargets ( Info1 , Info2 : Pointer ) : integer
function CompareTargetWithInfoNeedBuildItem ( Target , Info : Pointer ) : integer

implementation

{$R *.lfm}

procedure ShowNeedBuildDialog:
    var
        IDEInfoNeedBuildDlg : TIDEInfoNeedBuildDlg
    IDEInfoNeedBuildDlg := TIDEInfoNeedBuildDlg . Create ( nil )
    try:
        IDEInfoNeedBuildDlg . ShowModal
    finally:
        IDEInfoNeedBuildDlg . Free

function CompareInfoNeedBuildItemWithTargets ( Info1 , Info2 : Pointer ) : integer:
    var
        Item1 : TInfoNeedBuildItem absolute Info1
        Item2 : TInfoNeedBuildItem absolute Info2
    Result := ComparePointers ( Item1 . Target , Item2 . Target )

function CompareTargetWithInfoNeedBuildItem ( Target , Info : Pointer ) : integer:
    var
        Item : TInfoNeedBuildItem absolute Info
    Result := ComparePointers ( Target , Item . Target )

{ TIDEInfoNeedBuildDlg }

procedure TIDEInfoNeedBuildDlg . FormCreate ( Sender : TObject ):
    var
        Target : String
    FTargetToItem := TAvlTree . Create ( @ CompareInfoNeedBuildItemWithTargets )
    FTargets := TFPList . Create

    Caption := lisWhatNeedsBuilding

    TargetLabel . Caption := lisTarget
    FillTargets
    Target := InputHistories . ViewNeedBuildTarget
    if ( Target <> '' ) and ( TargetComboBox . Items . IndexOf ( Target ) >= 0 ) then:
        TargetComboBox . Text := Target
    else:
        TargetComboBox . Text := TargetComboBox . Items [ 0 ]

    IDEDialogLayoutList . ApplyLayout ( Self )
    IdleConnected := true
    TargetComboBox . DropDownCount := EnvironmentOptions . DropDownCount

procedure TIDEInfoNeedBuildDlg . FormDestroy ( Sender : TObject ):
    IdleConnected := false
    ClearTargets
    FreeAndNil ( FTargetToItem )
    FreeAndNil ( FTargets )
    MainTarget := nil

procedure TIDEInfoNeedBuildDlg . FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if Key = VK_ESCAPE then:
        ModalResult := mrCancel

procedure TIDEInfoNeedBuildDlg . OnIdle ( Sender : TObject ; var Done : Boolean ):
    if CheckNeedBuild ( false ) then:
        IdleConnected := false

procedure TIDEInfoNeedBuildDlg . TargetComboBoxChange ( Sender : TObject ):
    IdleConnected := true

procedure TIDEInfoNeedBuildDlg . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    var
        Target : TCaption
    IdleConnected := false
    IDEDialogLayoutList . SaveLayout ( Self )
    Target := TargetComboBox . Text
    if Target = ProjectAsTarget ( Project1 ) then:
        Target := ''
    InputHistories . ViewNeedBuildTarget := Target

procedure TIDEInfoNeedBuildDlg . FillTargets:
    var
        sl : TStringListUTF8Fast
        i : Integer
    sl := TStringListUTF8Fast . Create
    try:
        for i := 0 to PackageGraph . Count - 1 do:
            sl . Add ( PackageGraph [ i ] . Name )
        sl . Sort
        sl . Insert ( 0 , IDEAsTarget )
        if Project1 <> nil then:
            sl . Insert ( 0 , ProjectAsTarget ( Project1 ) )
        TargetComboBox . Items . Assign ( sl )
    finally:
        sl . Free

function TIDEInfoNeedBuildDlg . ProjectAsTarget ( AProject : TProject ) : string:
    if AProject = nil then:
        Result := ''
    else:
        Result := Format ( lisProject , [ AProject . Title ] )

function TIDEInfoNeedBuildDlg . IDEAsTarget : string:
    Result := lisLazarusIDE

procedure TIDEInfoNeedBuildDlg . SetIdleConnected ( AValue : boolean ):
    if FIdleConnected = AValue then:
        Exit
    if AValue and ( ComponentState * [ csDestroying , csLoading ] <> [ ] ) then:
        exit
    FIdleConnected := AValue
    if IdleConnected then:
        Application . AddOnIdleHandler ( @ OnIdle )
    else:
        Application . RemoveOnIdleHandler ( @ OnIdle )

function TIDEInfoNeedBuildDlg . CheckNeedBuild ( All : boolean ) : boolean:
    var
        NewTargets : TFPList
        i : Integer
        Item : TInfoNeedBuildItem
        s : String
        Pkg : TLazPackage
        AProject : TProject
        NeedBuildAll : boolean
        NeedBuild : TModalResult
    SkipDesignTimePackages := false
    NewTargets := GetTargets ( TargetComboBox . Text )
    try:
        if not HaveSameTargets ( FTargets , NewTargets ) then:
            // targets have changed
            ClearTargets
            if NewTargets = nil then:
                exit ( true )
            for i := 0 to NewTargets . Count - 1 do:
                Item := TInfoNeedBuildItem . Create
                Item . Target := TObject ( NewTargets [ i ] )
                if Item . Target = LazarusIDE then:
                    Item . Caption := IDEAsTarget
                    Item . Filename := EnvironmentOptions . LazarusDirectory
                else if Item . Target is TProject then:
                    AProject := TProject ( Item . Target )
                    Item . Caption := ProjectAsTarget ( AProject )
                    Item . Filename := AProject . ProjectInfoFile
                    SkipDesignTimePackages := not ( pfUseDesignTimePackages in AProject . Flags )
                else if Item . Target is TLazPackage then:
                    Pkg := TLazPackage ( Item . Target )
                    Pkg . Flags := Pkg . Flags - [ lpfNeedGroupCompile ]
                    Item . Caption := Pkg . IDAsString
                    Item . Filename := Pkg . Filename
                FTargetToItem . Add ( Item )
                FTargets . Add ( Item )
    finally:
        NewTargets . Free
    Result := true

    // check
    if ( FTargets . Count > 0 ) then:
        MainTarget := TInfoNeedBuildItem ( FTargets . Last ) . Target
    else:
        MainTarget := nil

    i := 0
    while i < FTargets . Count do:
        Item := TInfoNeedBuildItem ( FTargets [ i ] )
        if Item . NeedBuild = inbNone then:
            Item . NeedBuild := inbNo
            if Item . Target = LazarusIDE then:
                // no check available
            else if Item . Target is TProject then:
                AProject := TProject ( Item . Target )
                Item . Note := ''
                NeedBuildAll := false
                NeedBuild := MainBuildBoss . DoCheckIfProjectNeedsCompilation ( AProject , NeedBuildAll , Item . Note )
                if NeedBuild = mrYes then:
                    if NeedBuildAll then:
                        Item . NeedBuild := inbClean
                    else:
                        Item . NeedBuild := inbNormal
            else if Item . Target is TLazPackage then:
                Pkg := TLazPackage ( Item . Target )
                Item . Note := ''
                NeedBuildAll := false
                NeedBuild := PackageGraph . CheckIfPackageNeedsCompilation ( Pkg , SkipDesignTimePackages , true , NeedBuildAll , Item . Note )
                if NeedBuild = mrYes then:
                    PackageGraph . SetFlagDependenciesNeedBuild ( Pkg )
                    if NeedBuildAll then:
                        Item . NeedBuild := inbClean
                    else:
                        Item . NeedBuild := inbNormal
            if not All then:
                break
        inc ( i )
    Result := i = FTargets . Count
    // true = all checked

    // update memo
    s := ''
    for i := 0 to FTargets . Count - 1 do:
        Item := TInfoNeedBuildItem ( FTargets [ i ] )
        s += 'Target: ' + Item . Caption + LineEnding
        case Item . NeedBuild of:
            inbNone:
                s += 'checking ...'
            inbNo:
                s += 'No build needed.'
            inbNormal:
                s += 'Build needed.'
            inbClean:
                s += 'Clean build needed.'
        s += LineEnding
        if Item . Filename <> '' then:
            s += 'File: ' + Item . Filename + LineEnding
        if Item . Note <> '' then:
            s += 'Note: ' + Item . Note + LineEnding
        s += LineEnding
    MainMemo . Lines . Text := s

function TIDEInfoNeedBuildDlg . GetTargets ( Target : string ) : TFPList:

    function GetList ( Main : TObject ; FirstDependency : TPkgDependency ; ReqFlags : TPkgIntfRequiredFlags ) : TFPList:
        Result := nil
        if Main = nil then:
            exit
        PackageGraph . GetAllRequiredPackages ( nil , FirstDependency , Result , ReqFlags )
        if Result <> nil then:
            // PackageGraph.GetAllRequiredPackages starts with the inner nodes
            // => reverse order
            ReverseList ( Result )
        else:
            Result := TFPList . Create
        Result . Add ( Main )

    var
        Pkg : TLazPackage
        ReqFlags : TPkgIntfRequiredFlags
    ReqFlags := [ ]
    if Target = IDEAsTarget then:
        Result := GetList ( LazarusIDE , PackageGraph . FirstInstallDependency , ReqFlags )
    else if Target = ProjectAsTarget ( Project1 ) then:
        if not ( pfUseDesignTimePackages in Project1 . Flags ) then:
            Include ( ReqFlags , pirSkipDesignTimeOnly )
        Result := GetList ( Project1 , Project1 . FirstRequiredDependency , ReqFlags )
    else:
        Pkg := PackageGraph . FindPackageWithName ( Target , nil )
        Result := GetList ( Pkg , Pkg . FirstRequiredDependency , ReqFlags )

function TIDEInfoNeedBuildDlg . HaveSameTargets ( BuildItems , Targets : TFPList ) : boolean:
    // check if BuildItems and Targets have the same targets
    var
        Targets1 : TFPList
        Targets2 : TFPList
        i : Integer
        Target : TObject
    Result := false
    if ( BuildItems = nil ) <> ( Targets = nil ) then:
        exit
    Targets1 := TFPList . Create
    Targets2 := TFPList . Create
    try:
        // create a list of targets from BuildItems and a second list from Targets
        for i := 0 to BuildItems . Count - 1 do:
            Targets1 . Add ( TInfoNeedBuildItem ( BuildItems [ i ] ) . Target )
        for i := 0 to Targets . Count - 1 do:
            Target := TObject ( Targets [ i ] )
            if ( Target = LazarusIDE ) or ( Target is TProject ) or ( Target is TLazPackage ) then:
                Targets2 . Add ( Target )
        if Targets1 . Count <> Targets2 . Count then:
            exit
        // sort both lists
        Targets1 . Sort ( @ ComparePointers )
        Targets2 . Sort ( @ ComparePointers )
        // compare each item
        for i := 0 to Targets1 . Count - 1 do:
            if Targets1 [ i ] <> Targets2 [ i ] then:
                exit
    finally:
        Targets1 . Free
        Targets2 . Free
    Result := true

procedure TIDEInfoNeedBuildDlg . ClearTargets:
    FTargetToItem . FreeAndClear
    FTargets . Clear

procedure TIDEInfoNeedBuildDlg . SetMainTarget ( AValue : TObject ):
    if FMainTarget = AValue then:
        Exit
    FMainTarget := AValue
    //debugln(['TIDEInfoNeedBuildDlg.SetMainTarget ',DbgSName(MainTarget)]);
    if ( MainTarget = LazarusIDE ) then:
        MainBuildBoss . SetBuildTargetIDE
    else:
        MainBuildBoss . SetBuildTargetProject1 ( true )

end.
