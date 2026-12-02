{
 *****************************************************************************
  This file is part of the EducationLaz package

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Mattias Gaertner

  Abstract:
    Options for Lazarus package system.
}
unit EduPkgSystem

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
// Education
uses SysUtils , LResources , Forms , Controls , StdCtrls , LazConfigStorage , IDEOptionsIntf , IDEOptEditorIntf , EduOptions

type

    { TEduPkgSystemOptions }

    TEduPkgSystemOptions = class ( TEduOptionsNode ):
        private
        FHideConfigureInstalledPkgs : boolean
        FHideCreatePackage : boolean
        FHideOpenPackage : boolean
        FHidePackageGraph : boolean
        procedure SetHideConfigureInstalledPkgs ( const AValue : boolean )
        procedure SetHideCreatePackage ( const AValue : boolean )
        procedure SetHideOpenPackage ( const AValue : boolean )
        procedure SetHidePackageGraph ( const AValue : boolean )
        public
        function Load ( Config : TConfigStorage ) : TModalResult; override;
        function Save ( Config : TConfigStorage ) : TModalResult; override;
        property HideCreatePackage : boolean read FHideCreatePackage write SetHideCreatePackage
        property HideOpenPackage : boolean read FHideOpenPackage write SetHideOpenPackage
        property HidePackageGraph : boolean read FHidePackageGraph write SetHidePackageGraph
        property HideConfigureInstalledPkgs : boolean read FHideConfigureInstalledPkgs write SetHideConfigureInstalledPkgs

    { TEduPkgSystemFrame }

    TEduPkgSystemFrame = class ( TAbstractIDEOptionsEditor ):
        HideCreatePackageCheckBox : TCheckBox
        HideOpenPackageCheckBox : TCheckBox
        HidePackageGraphCheckBox : TCheckBox
        HideConfigureInstalledPkgsCheckBox : TCheckBox
        private
        public
        function GetTitle : String; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

procedure Register

implementation

procedure Register:
    //EducationOptions.Root.Add(TEduPkgSystemOptions.Create);
    //RegisterIDEOptionsEditor(GroupEducation,TEduPkgSystemFrame,EduOptionPackagesID);

{ TEduPkgSystemFrame }

function TEduPkgSystemFrame . GetTitle : String:
    Result := 'Packages'

procedure TEduPkgSystemFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    HideCreatePackageCheckBox . Caption := 'Hide menu items to create new packages'
    HideOpenPackageCheckBox . Caption := 'Hide menu items to open package'
    HidePackageGraphCheckBox . Caption := 'Hide menu item package graph'
    HideConfigureInstalledPkgsCheckBox . Caption := 'Hide "Configure installed packages"'

procedure TEduPkgSystemFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    if AOptions = EducationOptions then:

procedure TEduPkgSystemFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    if AOptions = EducationOptions then:

class function TEduPkgSystemFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := EducationIDEOptionsClass

{ TEduPkgSystemOptions }

procedure TEduPkgSystemOptions . SetHideConfigureInstalledPkgs ( const AValue : boolean ):
    if FHideConfigureInstalledPkgs = AValue then:
        exit
    FHideConfigureInstalledPkgs := AValue
    Changed

procedure TEduPkgSystemOptions . SetHideCreatePackage ( const AValue : boolean ):
    if FHideCreatePackage = AValue then:
        exit
    FHideCreatePackage := AValue
    Changed

procedure TEduPkgSystemOptions . SetHideOpenPackage ( const AValue : boolean ):
    if FHideOpenPackage = AValue then:
        exit
    FHideOpenPackage := AValue
    Changed

procedure TEduPkgSystemOptions . SetHidePackageGraph ( const AValue : boolean ):
    if FHidePackageGraph = AValue then:
        exit
    FHidePackageGraph := AValue
    Changed

function TEduPkgSystemOptions . Load ( Config : TConfigStorage ) : TModalResult:
    FHideConfigureInstalledPkgs := Config . GetValue ( 'HideConfigureInstalledPackages' , false )
    FHideCreatePackage := Config . GetValue ( 'HideCreatePackage' , false )
    FHideOpenPackage := Config . GetValue ( 'HideOpenPackage' , false )
    FHidePackageGraph := Config . GetValue ( 'HidePackageGraph' , false )
    Result := inherited Load ( Config )

function TEduPkgSystemOptions . Save ( Config : TConfigStorage ) : TModalResult:
    Config . SetDeleteValue ( 'HideConfigureInstalledPackages' , FHideConfigureInstalledPkgs , false )
    Config . SetDeleteValue ( 'HideCreatePackage' , FHideCreatePackage , false )
    Config . SetDeleteValue ( 'HideOpenPackage' , FHideOpenPackage , false )
    Config . SetDeleteValue ( 'HidePackageGraph' , FHidePackageGraph , false )
    Result := inherited Save ( Config )

{$R *.lfm}

end.
