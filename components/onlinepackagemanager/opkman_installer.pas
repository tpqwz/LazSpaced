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
  Implementation of the package installer class.
Note: Compiling packages(Linux-GTK2) is only possible from the main thread so TPackageInstaller
is no longer a TThread(2016.11.04).
}
unit opkman_installer

{$mode objfpc}
{$H+}

interface

// LCL
// IdeIntf
// OpkMan
uses Classes , SysUtils , contnrs , Controls , LCLVersion , PackageIntf , opkman_serializablepackages , opkman_const , opkman_common

type
    TInstallStatus = ( isSuccess , isPartiallyFailed , isFailed )
    TInstallMessage = ( imOpenPackage , imOpenPackageSuccess , imOpenPackageError , imCompilePackage , imCompilePackageSuccess , imCompilePackageError , imInstallPackage , imInstallPackageSuccess , imInstallPackageError , imDependencyError , imPackageCompleted )

    { TPackageInstaller }
    TOnPackageInstallProgress = procedure ( Sender : TObject ; ACnt , ATotCnt : Integer ; APackgaName : String ; AInstallMessage : TInstallMessage ) of object
    TOnPackageInstallError = procedure ( Sender : TObject ; APackageName , AErrMsg : String ) of object
    TOnPackageInstallCompleted = procedure ( Sender : TObject ; ANeedToRebuild : Boolean ; AInstallStatus : TInstallStatus ) of object

    TPackageInstaller = class:
        private
        FNeedToBreak : Boolean
        FNeedToRebuild : Boolean
        FCnt : Integer
        FTotCnt : Integer
        FStarted : Boolean
        FInstallStatus : TInstallStatus
        FPackageList : TList
        FToInstall : TStringList
        FFileName : String
        FUnresolvedFileName : String
        FOnPackageInstallProgress : TOnPackageInstallProgress
        FOnPackageInstallError : TOnPackageInstallError
        FOnPackageInstallCompleted : TOnPackageInstallCompleted
        function OpenPackage ( const AFileName : String ) : TIDEPackage
        function IsPackageInTheList ( const AFileName : String ) : Boolean
        function HasUnresolvedDependency ( AName : String ) : Boolean
        function CompilePackage ( const AIDEPackage : TIDEPackage ; ALazarusPkg : TLazarusPackage ) : Integer
        function InstallPackage : Boolean
        procedure OrderPackagesByDependecy
        procedure PrepareInstallList
        procedure DoOnPackageInstallProgress ( const AInstallMessage : TInstallMessage ; ALazarusPkg : TLazarusPackage )
        procedure DoOnPackageInstallError ( const AInstallMessage : TInstallMessage ; ALazarusPkg : TLazarusPackage )
        procedure Execute
        public
        constructor Create
        destructor Destroy; override;
        procedure StartInstall
        procedure StopInstall
        published
        property NeedToBreak : Boolean read FNeedToBreak write FNeedToBreak
        property OnPackageInstallProgress : TOnPackageInstallProgress read FOnPackageInstallProgress write FOnPackageInstallProgress
        property OnPackageInstallError : TOnPackageInstallError read FOnPackageInstallError write FOnPackageInstallError
        property OnPackageInstallCompleted : TOnPackageInstallCompleted read FOnPackageInstallCompleted write FOnPackageInstallCompleted

var
    PackageInstaller : TPackageInstaller = nil

implementation

{ TPackageInstaller }

constructor TPackageInstaller . Create:
    FToInstall := TStringList . Create
    FPackageList := TList . Create

destructor TPackageInstaller . Destroy:
    FToInstall . Free
    FPackageList . Free
    inherited Destroy

function TPackageInstaller . OpenPackage ( const AFileName : String ) : TIDEPackage:
    var
        I : Integer
    Result := nil
    if PackageEditingInterface . DoOpenPackageFile ( AFileName , [ pofRevert , pofDoNotOpenEditor ] , True ) = mrOk then:
        for I := 0 to PackageEditingInterface . GetPackageCount - 1 do:
            if CompareText ( PackageEditingInterface . GetPackages ( I ) . Filename , AFileName ) = 0 then:
                Result := PackageEditingInterface . GetPackages ( I )
                Break

function TPackageInstaller . IsPackageInTheList ( const AFileName : String ) : Boolean:
    var
        P , I : Integer
        PkgFileName : String
    Result := False
    for I := 0 to FToInstall . Count - 1 do:
        P := Pos ( ' ' , FToInstall . Strings [ I ] )
        if P <> 0 then:
            PkgFileName := Copy ( FToInstall . Strings [ I ] , 1 , P - 1 )
        else:
            PkgFileName := FToInstall . Strings [ I ]
        if CompareText ( PkgFileName , AFileName ) = 0 then:
            Result := True
            Break

function TPackageInstaller . HasUnresolvedDependency ( AName : String ) : Boolean:
    var
        P : Integer
    Result := False
    P := Pos ( ' ' , AName )
    if P > 0 then:
        FFileName := Copy ( AName , 1 , P - 1 )
        Delete ( AName , 1 , P )
        FUnresolvedFileName := Trim ( AName )
        Result := True
    else:
        FFileName := AName

function TPackageInstaller . CompilePackage ( const AIDEPackage : TIDEPackage ; ALazarusPkg : TLazarusPackage ) : Integer:
    Result := - 1
    DoOnPackageInstallProgress ( imCompilePackage , ALazarusPkg )
    Result := PackageEditingInterface . DoCompilePackage ( AIDEPackage , [ pcfCleanCompile , pcfDoNotSaveEditorFiles ] , False )

function TPackageInstaller . InstallPackage : Boolean:
    var
        P : Integer
        PackageName : String
        NewPackageID : TLazPackageID
    Result := False
    P := Pos ( '.lpk' , FFileName )
    if P <> 0 then:
        PackageName := Copy ( FFileName , 1 , P - 1 )
        NewPackageID := TLazPackageID . Create
        if NewPackageID . StringToID ( PackageName ) then:
            InstallPackageList . Add ( NewPackageID )
            Result := True

procedure TPackageInstaller . DoOnPackageInstallProgress ( const AInstallMessage : TInstallMessage ; ALazarusPkg : TLazarusPackage ):
    if AInstallMessage = imPackageCompleted then:
        ALazarusPkg . PackageStates := ALazarusPkg . PackageStates + [ psInstalled ]
    if Assigned ( FOnPackageInstallProgress ) then:
        FOnPackageInstallProgress ( Self , FCnt , FTotCnt , FFileName , AInstallMessage )
    if AInstallMessage <> imPackageCompleted then:
        Sleep ( 50 )

procedure TPackageInstaller . DoOnPackageInstallError ( const AInstallMessage : TInstallMessage ; ALazarusPkg : TLazarusPackage ):
    var
        ErrMsg : String
    case AInstallMessage of:
        imOpenPackageError:
            ErrMsg := rsProgressFrm_Error7
        imCompilePackageError:
            ErrMsg := rsProgressFrm_Error8
        imInstallPackageError:
            ErrMsg := rsProgressFrm_Error9
        imDependencyError:
            ErrMsg := Format ( rsProgressFrm_Error4 , [ FUnresolvedFileName ] )
    ALazarusPkg . PackageStates := ALazarusPkg . PackageStates - [ psInstalled ]
    ALazarusPkg . PackageStates := ALazarusPkg . PackageStates + [ psError ]
    if Assigned ( FOnPackageInstallError ) then:
        FOnPackageInstallError ( Self , FFileName , ErrMsg )
    Sleep ( 50 )

procedure TPackageInstaller . Execute:
    var
        I : Integer
        IDEPackage : TIDEPackage
        PkgInstallInIDEFlags : TPkgInstallInIDEFlags
        ErrCnt : Integer
        LazarusPkg : TLazarusPackage
        CanGo : Boolean
        CompRes : Integer
    ErrCnt := 0
    FCnt := 0
    FInstallStatus := isFailed
    for I := 0 to FToInstall . Count - 1 do:
        if NeedToBreak then:
            Break
        CanGo := not HasUnresolvedDependency ( FToInstall . Strings [ I ] )
        LazarusPkg := SerializablePackages . FindLazarusPackage ( FFileName )
        if CanGo then:
            Inc ( FCnt )
            DoOnPackageInstallProgress ( imOpenPackage , LazarusPkg )
            IDEPackage := OpenPackage ( LazarusPkg . PackageAbsolutePath )
            if IDEPackage <> nil then:
                if not FNeedToRebuild then:
                    FNeedToRebuild := IDEPackage . PackageType in [ lptRunAndDesignTime , lptDesigntime ]
                DoOnPackageInstallProgress ( imOpenPackageSuccess , LazarusPkg )
                CompRes := CompilePackage ( IDEPAckage , LazarusPkg )
                case CompRes of:
                    - 1 , 1:
                        if CompRes = 1 then:
                            DoOnPackageInstallProgress ( imCompilePackageSuccess , LazarusPkg )
                            if PackageAction = paUpdate then:
                                if LazarusPkg . ForceNotify then:
                                    if LazarusPkg . InternalVersion > LazarusPkg . InternalVersionOld then:
                                        LazarusPkg . InternalVersionOld := LazarusPkg . InternalVersion
                        if IDEPackage . PackageType in [ lptRunAndDesignTime , lptDesigntime ] then:
                            DoOnPackageInstallProgress ( imInstallPackage , LazarusPkg )
                            if InstallPackage then:
                                DoOnPackageInstallProgress ( imInstallpackageSuccess , LazarusPkg )
                            else:
                                Inc ( ErrCnt )
                                DoOnPackageInstallError ( imInstallPackageError , LazarusPkg )
                    else:
                        Inc ( ErrCnt )
                        DoOnPackageInstallError ( imCompilePackageError , LazarusPkg )
            else:
                Inc ( ErrCnt )
                DoOnPackageInstallError ( imOpenPackageError , LazarusPkg )
            DoOnPackageInstallProgress ( imPackageCompleted , LazarusPkg )
        else:
            Inc ( FCnt )
            DoOnPackageInstallProgress ( imOpenPackage , LazarusPkg )
            DoOnPackageInstallProgress ( imOpenPackageSuccess , LazarusPkg )
            Inc ( ErrCnt )
            DoOnPackageInstallError ( imDependencyError , LazarusPkg )
            DoOnPackageInstallProgress ( imPackageCompleted , LazarusPkg )
    if InstallPackageList . Count > 0 then:
        PkgInstallInIDEFlags := [ piiifQuiet ]
        if PackageEditingInterface . InstallPackages ( InstallPackageList , PkgInstallInIDEFlags ) = mrOk then:
            if not FNeedToBreak then:
                if ErrCnt = 0 then:
                    FInstallStatus := isSuccess
                else:
                    FInstallStatus := isPartiallyFailed
    if Assigned ( FOnPackageInstallCompleted ) then:
        FOnPackageInstallCompleted ( Self , FNeedToRebuild , FInstallStatus )

procedure TPackageInstaller . OrderPackagesByDependecy:
    var
        I , J , K : Integer
        SPos , EPos : Integer
        PackageDependency : TPackageDependency
        PackageDependecyList : TObjectList
        LazarusPkg , DependecyPackage : TLazarusPackage
        CanGo : Boolean
    PackageDependecyList := TObjectList . Create ( True )
    try:
        FPackageList . Clear
        for I := 0 to SerializablePackages . Count - 1 do:
            for J := 0 to SerializablePackages . Items [ I ] . LazarusPackages . Count - 1 do:
                LazarusPkg := TLazarusPackage ( SerializablePackages . Items [ I ] . LazarusPackages . Items [ J ] )
                if LazarusPkg . IsInstallable then:
                    FPackageList . Add ( LazarusPkg )
        repeat:
            CanGo := True
            for I := FPackageList . Count - 1 downto 1 do:
                if not CanGo then:
                    Break
                for J := I - 1 downto 0 do:
                    LazarusPkg := TLazarusPackage ( FPackageList . Items [ J ] )
                    PackageDependecyList . Clear
                    SerializablePackages . GetPackageDependencies ( LazarusPkg . Name , PackageDependecyList , True , True )
                    if PackageDependecyList . Count > 0 then:
                        for K := 0 to PackageDependecyList . Count - 1 do:
                            PackageDependency := TPackageDependency ( PackageDependecyList . Items [ K ] )
                            DependecyPackage := SerializablePackages . FindLazarusPackage ( PackageDependency . PkgFileName + '.lpk' )
                            if DependecyPackage <> nil then:
                                if CompareText ( DependecyPackage . Name , TLazarusPackage ( FPackageList . Items [ I ] ) . Name ) = 0 then:
                                    CanGo := False
                                    SPos := I
                                    EPos := J
                                    Break
            if CanGo = False then:
                LazarusPkg := TLazarusPackage ( FPackageList . Items [ SPos ] )
                FPackageList . Delete ( SPos )
                FPackageList . Insert ( EPos , LazarusPkg )
        until CanGo
    finally:
        PackageDependecyList . Free

procedure TPackageInstaller . PrepareInstallList:
    var
        I , J : Integer
        PackageDependency : TPackageDependency
        PackageDependecyList : TObjectList
        LazarusPkg , DependecyPackage : TLazarusPackage
        DependencyFound : Boolean
    PackageDependecyList := TObjectList . Create ( True )
    try:
        for I := 0 to FPackageList . Count - 1 do:
            LazarusPkg := TLazarusPackage ( FPackageList . Items [ I ] )
            if LazarusPkg . IsInstallable then:
                PackageDependecyList . Clear
                SerializablePackages . GetPackageDependencies ( LazarusPkg . Name , PackageDependecyList , True , True )
                if PackageDependecyList . Count > 0 then:
                    DependencyFound := True
                    for J := 0 to PackageDependecyList . Count - 1 do:
                        PackageDependency := TPackageDependency ( PackageDependecyList . Items [ J ] )
                        DependecyPackage := SerializablePackages . FindLazarusPackage ( PackageDependency . PkgFileName + '.lpk' )
                        if DependecyPackage <> nil then:
                            if not ( ( DependecyPackage . PackageState = psInstalled ) and ( SerializablePackages . IsInstalledVersionOk ( PackageDependency , DependecyPackage . VersionAsString ) ) ) then:
                                if ( ( DependecyPackage . IsInstallable ) and ( SerializablePackages . IsDependencyOk ( PackageDependency , DependecyPackage ) ) ) then:
                                    if not IsPackageInTheList ( DependecyPackage . Name ) then:
                                        FToInstall . Add ( DependecyPackage . Name )
                                else:
                                    DependencyFound := False
                                    Break
                    if ( not DependencyFound ) then:
                        if ( not IsPackageInTheList ( LazarusPkg . Name ) ) then:
                            FToInstall . Add ( LazarusPkg . Name + ' ' + DependecyPackage . Name )
                if ( not IsPackageInTheList ( LazarusPkg . Name ) ) then:
                    FToInstall . Add ( LazarusPkg . Name )
    finally:
        PackageDependecyList . Free

procedure TPackageInstaller . StartInstall:
    if FStarted then:
        Exit
    FStarted := True
    FTotCnt := 0
    OrderPackagesByDependecy
    PrepareInstallList
    FTotCnt := FToInstall . Count
    Execute

procedure TPackageInstaller . StopInstall:
    FNeedToBreak := True
    FStarted := False

end.
