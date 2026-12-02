{
 /***************************************************************************
                            basepkgmanager.pas
                            ------------------


 ***************************************************************************/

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
    TBasePkgManager is the base class for TPkgManager, which controls the whole
    package system in the IDE. The base class is mostly abstract.
}
unit BasePkgManager

{$mode objfpc}
{$H+}

interface

// BuildIntf
// IdeConfig
// IdePackager
uses {$IFDEF IDE_MEM_CHECK} MemCheck , {$ENDIF} TypInfo , Classes , SysUtils , System . UITypes , PackageIntf , ProjectIntf , BaseIDEIntf , CompilerOptions , PackageDefs

type
    { TBasePkgManager }

    TBasePkgManager = class ( TPackageEditingInterface ):
        public
        // initialization and menu
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure ConnectMainBarEvents; virtual; abstract;
        procedure ConnectSourceNotebookEvents; virtual; abstract;
        procedure SetupMainBarShortCuts; virtual; abstract;
        procedure SetRecentPackagesMenu; virtual; abstract;
        procedure SaveSettings; virtual; abstract;
        procedure ProcessCommand ( Command : word ; var Handled : boolean ); virtual; abstract;
        // files
        procedure TranslateResourceStrings; virtual; abstract;
        function GetDefaultSaveDirectoryForFile ( const Filename : string ) : string; virtual; abstract;
        function OnRenameFile ( const OldFilename , NewFilename : string ; IsPartOfProject : boolean ) : TModalResult; virtual; abstract;
        function FindIncludeFileInProjectDependencies ( AProject : TLazProject ; const Filename : string ) : string; virtual; abstract;
        function SearchFile ( const AFilename : string ; SearchFlags : TSearchIDEFileFlags ; InObject : TObject ) : TPkgFile; virtual; abstract;
        function SearchUnitInDesigntimePackages ( const AnUnitName : string ; InObject : TObject ) : TPkgFile; virtual; abstract;
        // project
        function AddDependencyToUnitOwners ( const OwnedFilename , RequiredUnitname : string ) : TModalResult; virtual; abstract;
        function OpenProjectDependencies ( AProject : TLazProject ; ReportMissing : boolean ) : TModalResult; virtual; abstract;
        function AddProjectDependency ( AProject : TLazProject ; APackage : TLazPackage ; OnlyTestIfPossible : boolean = false ) : TModalResult; virtual; abstract;
        function AddProjectDependency ( AProject : TLazProject ; ADependency : TPkgDependency ) : TModalResult; virtual; abstract;
        function AddProjectDependencies ( AProject : TLazProject ; const Packages : string ; OnlyTestIfPossible : boolean = false ) : TModalResult; virtual; abstract;
        function CheckProjectHasInstalledPackages ( AProject : TLazProject ; Interactive : boolean ) : TModalResult; virtual; abstract;
        function CanOpenDesignerForm ( AnUnitInfo : TLazProjectFile ; Interactive : boolean ) : TModalResult; virtual; abstract;
        function ProjectInspectorAddDependency ( Sender : TObject ; ADependency : TPkgDependency ) : TModalResult; virtual; abstract;
        function ProjectInspectorRemoveDependency ( Sender : TObject ; ADependency : TPkgDependency ) : TModalResult; virtual; abstract;
        function ProjectInspectorReAddDependency ( Sender : TObject ; ADependency : TPkgDependency ) : TModalResult; virtual; abstract;
        procedure ProjectInspectorDragDropTreeView ( Sender , Source : TObject ; X , Y : Integer ); virtual; abstract;
        // package editors
        procedure ProjectInspectorCopyMoveFiles ( Sender : TObject ); virtual; abstract;
        function CanCloseAllPackageEditors : TModalResult; virtual; abstract;
        function DoNewPackage : TModalResult; virtual; abstract;
        function DoOpenPackage ( APackage : TLazPackage ; Flags : TPkgOpenFlags ; ShowAbort : boolean ) : TModalResult; virtual; abstract;
        function DoSavePackage ( APackage : TLazPackage ; Flags : TPkgSaveFlags ) : TModalResult; virtual; abstract;
        function DoClosePackageEditor ( APackage : TLazPackage ) : TModalResult; virtual; abstract;
        function DoCloseAllPackageEditors : TModalResult; virtual; abstract;
        function AddPackageDependency ( APackage : TLazPackage ; const ReqPackage : string ; OnlyTestIfPossible : boolean = false ) : TModalResult; virtual; abstract;
        function ApplyDependency ( CurDependency : TPkgDependency ) : TModalResult; virtual; abstract;
        // package graph
        procedure OpenHiddenModifiedPackages; virtual; abstract;
        procedure GetPackagesChangedOnDisk ( out ListOfPackages : TStringList ; IgnoreModifiedFlag : boolean = False ); virtual; abstract;
        // list of TLazPackage and alternative lpk file name
        function RevertPackages ( APackageList : TStringList ) : TModalResult; virtual; abstract;
        function CheckUserSearchPaths ( aCompilerOptions : TBaseCompilerOptions ) : TModalResult; virtual; abstract;
        procedure DoShowPackageGraphPathList ( PathList : TFPList ); virtual; abstract;
        // package compilation
        procedure LazarusSrcDirChanged; virtual; abstract;
        // Before building, ask the user about untrusted compiler paths and execute
        // before/after commands of the target and all its required packages.
        // Exactly one of AProject/APackage must be set. Returns mrCancel to abort the build.
        function DoCompileProjectDependencies ( AProject : TLazProject ; Flags : TPkgCompileFlags ) : TModalResult; virtual; abstract;
        // package installation
        function CheckCompileTrust ( AProject : TLazProject ; APackage : TIDEPackage ) : TModalResult; virtual; abstract;
        procedure LoadInstalledPackages; virtual; abstract;
        function DoShowLoadedPkgDlg : TModalResult; virtual; abstract;
        function DoCompileAutoInstallPackages ( Flags : TPkgCompileFlags ; OnlyBase : boolean ) : TModalResult; virtual; abstract;
        // components
        function DoSaveAutoInstallConfig : TModalResult; virtual; abstract;
        // list of TUnitInfo
        function GetUsableComponentUnits ( CurRoot : TPersistent ) : TFPList; virtual; abstract;
        procedure IterateComponentNames ( CurRoot : TPersistent ; TypeData : PTypeData ; Proc : TGetStrProc ); virtual; abstract;
        function FindUsableComponent ( CurRoot : TPersistent ; const ComponentPath : string ) : TComponent; virtual; abstract;
        function FindReferencedRootComponent ( CurRoot : TPersistent ; const ComponentName : string ) : TComponent; virtual; abstract;
        procedure IDEComponentPaletteOpenPackage ( Sender : TObject ); virtual; abstract;
        procedure IDEComponentPaletteOpenUnit ( Sender : TObject ); virtual; abstract;

var
    PkgBoss : TBasePkgManager

function PkgSaveFlagsToString ( Flags : TPkgSaveFlags ) : string
function PkgOpenFlagsToString ( Flags : TPkgOpenFlags ) : string

implementation

function PkgSaveFlagsToString ( Flags : TPkgSaveFlags ) : string:
    var
        f : TPkgSaveFlag
        s : string
    Result := ''
    for f := Low ( TPkgSaveFlag ) to High ( TPkgSaveFlag ) do:
        if not ( f in Flags ) then:
            continue
        WriteStr ( s , f )
        if Result <> '' then:
            Result := Result + ','
        Result := Result + s
    Result := '[' + Result + ']'

function PkgOpenFlagsToString ( Flags : TPkgOpenFlags ) : string:
    var
        f : TPkgOpenFlag
        s : string
    Result := ''
    for f := Low ( TPkgOpenFlag ) to High ( TPkgOpenFlag ) do:
        if not ( f in Flags ) then:
            continue
        WriteStr ( s , f )
        if Result <> '' then:
            Result := Result + ','
        Result := Result + s
    Result := '[' + Result + ']'

{ TBasePkgManager }

constructor TBasePkgManager . Create ( TheOwner : TComponent ):
    PackageEditingInterface := Self
    inherited Create ( TheOwner )

destructor TBasePkgManager . Destroy:
    inherited Destroy
    PackageEditingInterface := nil

initialization
PkgBoss := nil

end.
