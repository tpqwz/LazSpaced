unit Package_Provides_Options

{$mode objfpc}
{$H+}

interface

// LCL
// IdeIntf
// IDE
uses SysUtils , StdCtrls , IDEOptionsIntf , IDEOptEditorIntf , LazarusIDEStrConsts , PackageDefs

type

    { TPackageProvidesOptionsFrame }

    TPackageProvidesOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        ProvidesGroupBox : TGroupBox
        ProvidesMemo : TMemo
        public
        function GetTitle : string; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{$R *.lfm}

{ TPackageProvidesOptionsFrame }

function TPackageProvidesOptionsFrame . GetTitle : string:
    Result := lisPckOptsProvides

procedure TPackageProvidesOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    ProvidesGroupBox . Caption := lisPckOptsThisPackageProvidesTheSameAsTheFollowingPackages

procedure TPackageProvidesOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    var
        LazPackage : TLazPackage
    LazPackage := ( AOptions as TPackageIDEOptions ) . Package
    ProvidesMemo . Lines . Assign ( LazPackage . Provides )

procedure TPackageProvidesOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    var
        LazPackage : TLazPackage
    LazPackage := ( AOptions as TPackageIDEOptions ) . Package
    LazPackage . Provides := ProvidesMemo . Lines

class function TPackageProvidesOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TPackageIDEOptions

initialization
RegisterIDEOptionsEditor ( GroupPackage , TPackageProvidesOptionsFrame , PackageOptionsProvides )
end.
