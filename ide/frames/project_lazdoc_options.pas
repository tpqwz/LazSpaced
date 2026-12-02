unit project_lazdoc_options

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
// IDE
uses SysUtils , Forms , Dialogs , StdCtrls , Buttons , EditBtn , LazStringUtils , IDEOptionsIntf , IDEOptEditorIntf , IDEImagesIntf , Project , LazarusIDEStrConsts , CodeHelp

type

    { TProjectFPDocOptionsFrame }

    TProjectFPDocOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        AddPathButton : TBitBtn
        DeletePathButton : TBitBtn
        FPDocPackageNameEdit : TEdit
        FPDocPackageNameLabel : TLabel
        PathEdit : TDirectoryEdit
        PathsListBox : TListBox
        SearchPathsGroupBox : TGroupBox
        procedure AddPathButtonClick ( Sender : TObject )
        procedure DeletePathButtonClick ( Sender : TObject )
        procedure PathsListBoxSelectionChange ( Sender : TObject ; {%H-} User : boolean )
        procedure PathEditChange ( Sender : TObject )
        private
        function GetFPDocPkgNameEditValue : string
        public
        function GetTitle : string; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{$R *.lfm}

{ TProjectFPDocOptionsFrame }

function TProjectFPDocOptionsFrame . GetTitle : string:
    Result := lisFPDocEditor

procedure TProjectFPDocOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    FPDocPackageNameEdit . Hint := lisFPDocPackageNameDefaultIsProjectFileName
    FPDocPackageNameLabel . Caption := lisFPDocPackageName
    SearchPathsGroupBox . Caption := lisSearchPaths2
    AddPathButton . Caption := lisCodeHelpAddPathButton
    DeletePathButton . Caption := lisCodeHelpDeletePathButton
    IDEImages . AssignImage ( DeletePathButton , 'laz_delete' )
    IDEImages . AssignImage ( AddPathButton , 'laz_add' )

    PathEdit . Clear

procedure TProjectFPDocOptionsFrame . AddPathButtonClick ( Sender : TObject ):
    if PathEdit . Text <> '' then:
        PathsListBox . Items . Add ( PathEdit . Text )
        PathEdit . Text := ''

procedure TProjectFPDocOptionsFrame . DeletePathButtonClick ( Sender : TObject ):
    if ( PathsListBox . ItemIndex >= 0 ) then:
        PathsListBox . Items . Delete ( PathsListBox . ItemIndex )
        PathsListBoxSelectionChange ( PathsListBox , True )

procedure TProjectFPDocOptionsFrame . PathsListBoxSelectionChange ( Sender : TObject ; User : boolean ):
    DeletePathButton . Enabled := ( Sender as TListBox ) . ItemIndex <> - 1

procedure TProjectFPDocOptionsFrame . PathEditChange ( Sender : TObject ):
    AddPathButton . Enabled := PathEdit . Text <> ''

function TProjectFPDocOptionsFrame . GetFPDocPkgNameEditValue : string:
    Result := MakeValidFPDocPackageName ( FPDocPackageNameEdit . Text )

procedure TProjectFPDocOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    with ( AOptions as TProjectIDEOptions ) . Project do:
        SplitString ( FPDocPaths , ';' , PathsListBox . Items , True )
        FPDocPackageNameEdit . TextHint := lisDefaultPlaceholder
        FPDocPackageNameEdit . Text := FPDocPackageName

procedure TProjectFPDocOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    with ( AOptions as TProjectIDEOptions ) . Project do:
        FPDocPaths := StringListToText ( PathsListBox . Items , ';' , True )
        FPDocPackageName := GetFPDocPkgNameEditValue

class function TProjectFPDocOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TProjectIDEOptions

initialization
RegisterIDEOptionsEditor ( GroupProject , TProjectFPDocOptionsFrame , ProjectOptionsLazDoc )

end.
