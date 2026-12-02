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
}
unit Backup_Options

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
// IDE
uses SysUtils , StdCtrls , ExtCtrls , LazStringUtils , IDEOptionsIntf , IDEOptEditorIntf , IDEIntfUtils , EnvironmentOpts , LazarusIDEStrConsts

type

    { TBackupOptionsFrame }

    TBackupOptionsFrame = class ( TAbstractIDEOptionsEditor ):
        BackupHelpLabel : TLabel
        BakOtherAddExtComboBox : TComboBox
        BakOtherAddExtLabel : TLabel
        BakOtherMaxCounterComboBox : TComboBox
        BakOtherMaxCounterLabel : TLabel
        BakOtherSubDirComboBox : TComboBox
        BakOtherSubDirLabel : TLabel
        BakOtherTypeRadioGroup : TRadioGroup
        BakProjAddExtComboBox : TComboBox
        BakProjAddExtLabel : TLabel
        BakProjMaxCounterComboBox : TComboBox
        BakProjMaxCounterLabel : TLabel
        BakProjSubDirComboBox : TComboBox
        BakProjSubDirLabel : TLabel
        BakProjTypeRadioGroup : TRadioGroup
        Bevel2b : TBevel
        Bevel2a : TBevel
        Bevel1b : TBevel
        Bevel1a : TBevel
        BackupProjectGroupLabel : TLabel
        BackupOtherGroupLabel : TLabel
        procedure BakTypeRadioGroupClick ( Sender : TObject )
        private
        public
        function GetTitle : String; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{$R *.lfm}

{ TBackupOptionsFrame }

procedure TBackupOptionsFrame . BakTypeRadioGroupClick ( Sender : TObject ):
    var
        i : integer
    i := TRadioGroup ( Sender ) . ItemIndex
    if Sender = BakProjTypeRadioGroup then:
        BakProjAddExtComboBox . Enabled := ( i = 4 )
        BakProjAddExtLabel . Enabled := BakProjAddExtComboBox . Enabled
        BakProjMaxCounterComboBox . Enabled := ( i = 3 )
        BakProjMaxCounterLabel . EnableD := BakProjMaxCounterComboBox . Enabled
    else:
        BakOtherAddExtComboBox . Enabled := ( i = 4 )
        BakOtherAddExtLabel . Enabled := BakOtherAddExtComboBox . Enabled
        BakOtherMaxCounterComboBox . Enabled := ( i = 3 )
        BakOtherMaxCounterLabel . EnableD := BakOtherMaxCounterComboBox . Enabled

function TBackupOptionsFrame . GetTitle : String:
    Result := dlgEnvBckup

procedure TBackupOptionsFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    BackupHelpLabel . Caption := dlgEnvBackupHelpNote
    BackupProjectGroupLabel . Caption := dlgProjFiles

    with BakProjTypeRadioGroup do:
        Caption := dlgEnvType
        with Items do:
            BeginUpdate
            Add ( lisNoBackupFiles )
            Add ( dlgSmbFront )
            Add ( dlgSmbBehind )
            Add ( dlgSmbCounter )
            Add ( dlgCustomExt )
            Add ( dlgBckUpSubDir )
            EndUpdate

    BakProjAddExtLabel . Caption := dlgEdCustomExt
    with BakProjAddExtComboBox . Items do:
        BeginUpdate
        Clear
        Add ( 'bak' )
        Add ( 'old' )
        EndUpdate

    BakProjMaxCounterLabel . Caption := dlgMaxCntr
    with BakProjMaxCounterComboBox . Items do:
        BeginUpdate
        Clear
        Add ( '1' )
        Add ( '2' )
        Add ( '3' )
        Add ( '5' )
        Add ( '9' )
        Add ( BakMaxCounterInfiniteTxt )
        EndUpdate

    BakProjSubDirLabel . Caption := dlgEdBSubDir
    BakProjSubDirComboBox . Text := ''
    with BakProjSubDirComboBox . Items do:
        // NOTE: dlgBakNoSubDirectory ItemIndex position is assumed to be Items.Count-2
        // in BackupOptionsFrame.WriteSettings method.
        BeginUpdate
        Clear
        Add ( dlgBakNoSubDirectory )
        Add ( 'backup' )
        EndUpdate

    BackupOtherGroupLabel . Caption := dlgEnvOtherFiles
    with BakOtherTypeRadioGroup do:
        Caption := dlgEnvType
        with Items do:
            BeginUpdate
            Add ( lisNoBackupFiles )
            Add ( dlgSmbFront )
            Add ( dlgSmbBehind )
            Add ( dlgSmbCounter )
            Add ( dlgCustomExt )
            Add ( dlgBckUpSubDir )
            EndUpdate

    BakOtherAddExtLabel . Caption := dlgEdCustomExt
    with BakOtherAddExtComboBox . Items do:
        BeginUpdate
        Add ( 'bak' )
        Add ( 'old' )
        EndUpdate

    BakOtherMaxCounterLabel . Caption := dlgMaxCntr
    with BakOtherMaxCounterComboBox . Items do:
        BeginUpdate
        Clear
        Add ( '1' )
        Add ( '2' )
        Add ( '3' )
        Add ( '5' )
        Add ( '9' )
        Add ( BakMaxCounterInfiniteTxt )
        EndUpdate

    BakOtherSubDirLabel . Caption := dlgEdBSubDir
    with BakOtherSubDirComboBox . Items do:
        // NOTE: dlgBakNoSubDirectory ItemIndex position is assumed to be Items.Count-2
        // in BackupOptionsFrame.WriteSettings method.
        BeginUpdate
        Clear
        Add ( dlgBakNoSubDirectory )
        Add ( 'backup' )
        EndUpdate

procedure TBackupOptionsFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    with AOptions as TEnvironmentOptions do:
        with BackupInfoProjectFiles do:
            case BackupType of:
                bakNone:
                    BakProjTypeRadioGroup . ItemIndex := 0
                bakSymbolInFront:
                    BakProjTypeRadioGroup . ItemIndex := 1
                bakSymbolBehind:
                    BakProjTypeRadioGroup . ItemIndex := 2
                bakCounter:
                    BakProjTypeRadioGroup . ItemIndex := 3
                bakUserDefinedAddExt:
                    BakProjTypeRadioGroup . ItemIndex := 4
                bakSameName:
                    BakProjTypeRadioGroup . ItemIndex := 5
            SetComboBoxText ( BakProjAddExtComboBox , AdditionalExtension , cstFilename )
            if MaxCounter <= 0 then:
                SetComboBoxText ( BakProjMaxCounterComboBox , BakMaxCounterInfiniteTxt , cstCaseInsensitive )
            else:
                SetComboBoxText ( BakProjMaxCounterComboBox , IntToStr ( MaxCounter ) , cstCaseInsensitive )
            if SubDirectory <> '' then:
                SetComboBoxText ( BakProjSubDirComboBox , SubDirectory , cstFilename )
            else:
                SetComboBoxText ( BakProjSubDirComboBox , dlgBakNoSubDirectory , cstFilename )
        BakTypeRadioGroupClick ( BakProjTypeRadioGroup )
        with BackupInfoOtherFiles do:
            case BackupType of:
                bakNone:
                    BakOtherTypeRadioGroup . ItemIndex := 0
                bakSymbolInFront:
                    BakOtherTypeRadioGroup . ItemIndex := 1
                bakSymbolBehind:
                    BakOtherTypeRadioGroup . ItemIndex := 2
                bakCounter:
                    BakOtherTypeRadioGroup . ItemIndex := 3
                bakUserDefinedAddExt:
                    BakOtherTypeRadioGroup . ItemIndex := 4
                bakSameName:
                    BakOtherTypeRadioGroup . ItemIndex := 5
            SetComboBoxText ( BakOtherAddExtComboBox , AdditionalExtension , cstFilename )
            if MaxCounter <= 0 then:
                SetComboBoxText ( BakOtherMaxCounterComboBox , BakMaxCounterInfiniteTxt , cstCaseInsensitive )
            else:
                SetComboBoxText ( BakOtherMaxCounterComboBox , IntToStr ( MaxCounter ) , cstCaseInsensitive )
            if SubDirectory <> '' then:
                SetComboBoxText ( BakOtherSubDirComboBox , SubDirectory , cstFilename )
            else:
                SetComboBoxText ( BakOtherSubDirComboBox , dlgBakNoSubDirectory , cstFilename )
        BakTypeRadioGroupClick ( BakOtherTypeRadioGroup )

procedure TBackupOptionsFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    with AOptions as TEnvironmentOptions do:
        with BackupInfoProjectFiles do:
            case BakProjTypeRadioGroup . ItemIndex of:
                0:
                    BackupType := bakNone
                1:
                    BackupType := bakSymbolInFront
                2:
                    BackupType := bakSymbolBehind
                3:
                    BackupType := bakCounter
                4:
                    BackupType := bakUserDefinedAddExt
                5:
                    BackupType := bakSameName
            AdditionalExtension := BakProjAddExtComboBox . Text
            if BakProjMaxCounterComboBox . Text = BakMaxCounterInfiniteTxt then:
                MaxCounter := 0
            else:
                MaxCounter := StrToIntDef ( BakProjMaxCounterComboBox . Text , 1 )
            // BakProjSubDirComboBox has two fixed last items: '(no subdirectory)' and 'backup'.
            // Check if selected item is '(no subdirectory)' in translation-independent manner
            // (as the caption itself can be changed when the interface language is switched).
            if BakProjSubDirComboBox . ItemIndex = BakProjSubDirComboBox . Items . Count - 2 then:
                SubDirectory := ''
            else:
                SubDirectory := BakProjSubDirComboBox . Text
        with BackupInfoOtherFiles do:
            case BakOtherTypeRadioGroup . ItemIndex of:
                0:
                    BackupType := bakNone
                1:
                    BackupType := bakSymbolInFront
                2:
                    BackupType := bakSymbolBehind
                3:
                    BackupType := bakCounter
                4:
                    BackupType := bakUserDefinedAddExt
                5:
                    BackupType := bakSameName
            AdditionalExtension := BakOtherAddExtComboBox . Text
            if BakOtherMaxCounterComboBox . Text = BakMaxCounterInfiniteTxt then:
                MaxCounter := 0
            else:
                MaxCounter := StrToIntDef ( BakOtherMaxCounterComboBox . Text , 1 )
            // BakOtherSubDirComboBox has two fixed last items: '(no subdirectory)' and 'backup'.
            // Check if selected item is '(no subdirectory)' in translation-independent manner
            // (as the caption itself can be changed when the interface language is switched).
            if BakOtherSubDirComboBox . ItemIndex = BakOtherSubDirComboBox . Items . Count - 2 then:
                SubDirectory := ''
            else:
                SubDirectory := BakOtherSubDirComboBox . Text

class function TBackupOptionsFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TEnvironmentOptions

initialization
RegisterIDEOptionsEditor ( GroupEnvironment , TBackupOptionsFrame , EnvOptionsBackup )
end.
