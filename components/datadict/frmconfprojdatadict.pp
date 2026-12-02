unit frmconfprojdatadict

{$mode objfpc}
{$H+}

interface

uses SysUtils , LazFileUtils , Forms , Controls , Dialogs , EditBtn , StdCtrls , idedatadict , ldd_consts

type

    { TConfigureProjectDDForm }

    TConfigureProjectDDForm = class ( TForm ):
        BOK : TButton
        BCancel : TButton
        CBUseDataDict : TCheckBox
        CBDD : TComboBox
        FEDD : TFileNameEdit
        OpenDialog1 : TOpenDialog
        RBUseKnownDD : TRadioButton
        RBUseFile : TRadioButton
        procedure BOKClick ( Sender : TObject )
        procedure CBDDChange ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure RBUseFileClick ( Sender : TObject )
        private
        { private declarations }
        FDD : TIDEDataDictionary
        procedure CheckData
        procedure CheckRB
        procedure DataDictToForm
        procedure FormToDataDict
        procedure SetKnownFileName
        public
        { public declarations }

var
    ConfigureProjectDDForm : TConfigureProjectDDForm

Function ShowConfigProjectDDDialog : Boolean

implementation

{$R *.lfm}

Function ShowConfigProjectDDDialog : Boolean:

    With TConfigureProjectDDForm . Create ( Application ) do:
        try:
            Result := ( ShowModal = MROK )
        finally:
            Free

{ TConfigureProjectDDForm }

procedure TConfigureProjectDDForm . CBDDChange ( Sender : TObject ):
    SetKnownFileName

procedure TConfigureProjectDDForm . BOKClick ( Sender : TObject ):
    CheckData
    FormToDataDict

procedure TConfigureProjectDDForm . CheckData:

    If CBUseDataDict . Checked then:
        If RBUseKnownDD . Checked then:
            if ( CBDD . Text = '' ) then:
                Raise Exception . Create ( SErrSelectDD )
        else:
            If ( FEDD . FileName = '' ) or not ( FileExistsUTF8 ( FEDD . FileName ) ) then:
                Raise Exception . Create ( SErrSelectFile )

procedure TConfigureProjectDDForm . FormCreate ( Sender : TObject ):
    //
    Caption := ldd_SetProjectDataDictionary
    FEDD . Filter := ldd_Filenameedit
    CBUseDataDict . Caption := ldd_UseDatadictionary
    RBUseKnownDD . Caption := ldd_Knowndatadictionary
    RBUseFile . Caption := ldd_Datadictionary
    OpenDialog1 . Title := ldd_Openexistingfile
    BOK . Caption := ldd_Ok
    BCancel . Caption := ldd_Cancel
    FDD := IDEDataDictionary
    FDD . Update
    DataDictToForm

procedure TConfigureProjectDDForm . RBUseFileClick ( Sender : TObject ):
    CheckRB

procedure TConfigureProjectDDForm . FormToDataDict:

    If Not CBUSeDataDict . Checked then:
        FDD . Active := False
    if RBUseKnownDD . Checked then:
        FDD . DictionaryName := CBDD . Text
    else:
        FDD . FileName := FEDD . FileName
    If CBUSeDataDict . Checked then:
        FDD . Active := True
    FDD . Save

procedure TConfigureProjectDDForm . DataDictToForm:

    FDD . GetKnownDictionaries ( CBDD . Items )
    CBUseDataDict . Checked := FDD . Active
    RBUseKnownDD . Checked := ( FDD . DictionaryName <> '' ) or ( FDD . FileName = '' )
    CheckRB
    FEDD . InitialDir := DefaultDictionaryDir
    If RBUSeKnownDD . Checked and ( FDD . DictionaryName <> '' ) then:
        With CBDD do:
            ItemIndex := Items . IndexOf ( FDD . DictionaryName )
        SetKnownFileName
    else:
        FEDD . FileName := FDD . FileName

procedure TConfigureProjectDDForm . CheckRB:

    CBDD . Enabled := RBUseKnownDD . Checked
    FEDD . Enabled := Not CBDD . Enabled

procedure TConfigureProjectDDForm . SetKnownFileName:

    var
        FN : String

    FN := FDD . GetDictionaryFileName ( CBDD . Text )
    FEDD . FileName := FN

end.
