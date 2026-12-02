unit package_i18n_options

{$mode objfpc}
{$H+}

interface

// LazUtils
// LCL
// BuildIntf
// IdeIntf
// IDE
uses SysUtils , FileUtil , Forms , StdCtrls , EditBtn , IDEOptionsIntf , IDEOptEditorIntf , IDEImagesIntf , IDEDialogs , LazarusIDEStrConsts , PackageDefs

type

    { TPackageI18NOptionsFrame }

    TPackageI18NOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        EnableI18NCheckBox : TCheckBox
        I18NGroupBox : TGroupBox
        POOutDirEdit : TEditButton
        PoOutDirLabel : TLabel
        PoForFormsCheckBox : TCheckBox
        procedure EnableI18NCheckBoxChange ( Sender : TObject )
        procedure POOutDirButtonClick ( Sender : TObject )
        private
        FLazPackage : TLazPackage
        public
        function GetTitle : string; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{$R *.lfm}

{ TPackageI18NOptionsFrame }

procedure TPackageI18NOptionsFrame . EnableI18NCheckBoxChange ( Sender : TObject ):
    I18NGroupBox . Enabled := EnableI18NCheckBox . Checked

procedure TPackageI18NOptionsFrame . POOutDirButtonClick ( Sender : TObject ):
    var
        NewDirectory : string
    NewDirectory := LazSelectDirectory ( lisPOChoosePoFileDirectory , FLazPackage . Directory )
    if NewDirectory = '' then:
        exit
    FLazPackage . ShortenFilename ( NewDirectory , True )
    POOutDirEdit . Text := NewDirectory

function TPackageI18NOptionsFrame . GetTitle : string:
    Result := dlgPOI18n

procedure TPackageI18NOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    EnableI18NCheckBox . Caption := rsEnableI18n
    I18NGroupBox . Caption := rsI18nOptions
    PoOutDirlabel . Caption := rsPOOutputDirectory
    PoForFormsCheckBox . Caption := lisCreateUpdatePoFileWhenSavingALfmFile
    PoForFormsCheckBox . Hint := lisYouCanDisableThisForIndividualFormsViaThePackageEd

procedure TPackageI18NOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    FLazPackage := ( AOptions as TPackageIDEOptions ) . Package
    EnableI18NCheckBox . Checked := FLazPackage . EnableI18N
    I18NGroupBox . Enabled := FLazPackage . EnableI18N
    POOutDirEdit . Text := FLazPackage . POOutputDirectory
    PoForFormsCheckBox . Checked := FLazPackage . EnableI18NForLFM

    IDEImages . AssignImage ( POOutDirEdit . Button , ResBtnSelDir )
    //DirectoryEdit

procedure TPackageI18NOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    var
        LazPackage : TLazPackage
    LazPackage := ( AOptions as TPackageIDEOptions ) . Package
    LazPackage . EnableI18N := EnableI18NCheckBox . Checked
    LazPackage . POOutputDirectory := POOutDirEdit . Text
    LazPackage . EnableI18NForLFM := PoForFormsCheckBox . Checked

class function TPackageI18NOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TPackageIDEOptions

initialization
RegisterIDEOptionsEditor ( GroupPackage , TPackageI18NOptionsFrame , PackageOptionsI18N )
end.
