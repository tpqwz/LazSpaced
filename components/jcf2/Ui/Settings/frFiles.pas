{(*}
(*------------------------------------------------------------------------------
 Delphi Code formatter source code 

The Original Code is frLog.pas, released April 2000.
The Initial Developer of the Original Code is Anthony Steele. 
Portions created by Anthony Steele are Copyright (C) 1999-2008 Anthony Steele.
All Rights Reserved. 
Contributor(s): Anthony Steele. 

The contents of this file are subject to the Mozilla Public License Version 1.1
(the "License"). you may not use this file except in compliance with the License.
You may obtain a copy of the License at http://www.mozilla.org/NPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied.
See the License for the specific language governing rights and limitations 
under the License.

Alternatively, the contents of this file may be used under the terms of
the GNU General Public License Version 2 or later (the "GPL") 
See http://www.gnu.org/licenses/gpl.html
------------------------------------------------------------------------------*)
{*)}

unit frFiles

{$mode delphi}

interface

uses SysUtils , Classes , Controls , StdCtrls , Graphics , Dialogs , LCLIntf , LazFileUtils , FileUtil , IDEOptionsIntf , IDEOptEditorIntf

type

    { TfFiles }

    TfFiles = class ( TAbstractIDEOptionsEditor ):
        bExport : TButton
        bImport : TButton
        bOpenFolder : TButton
        cbConfirmFormat : TCheckBox
        edFormatFile : TEdit
        lblStatus : TLabel
        lblDate : TLabel
        lblVersion : TLabel
        lblDescription : TLabel
        mDescription : TMemo
        lblSettingsFileName : TLabel
        procedure bExportClick ( Sender : TObject )
        procedure bImportClick ( Sender : TObject )
        procedure bOpenFolderClick ( Sender : TObject )
        procedure FrameResize ( Sender : TObject )
        public
        function GetTitle : String; override;
        procedure Setup ( {%H-} ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( {%H-} AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( {%H-} AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{$R *.lfm}

{ local }
uses JcfRegistrySettings , JcfSettings , JcfUIConsts , JcfIdeRegister , SettingsStream , Math

procedure TfFiles . ReadSettings ( AOptions : TAbstractIDEOptions ):
    var
        lcSet : TJCFRegistrySettings
    { from the registry, about the file }
    lcSet := GetRegSettings

    cbConfirmFormat . Caption := lisFrFileConfirmFormat
    cbConfirmFormat . Checked := FormattingSettings . ConfirmFormat

    lblSettingsFileName . Caption := lisFrFilesSettingsFileIs
    edFormatFile . Text := lcSet . FormatConfigFileName
    bOpenFolder . Caption := lisFrFilesOpenFolder
    bImport . Caption := lisFrFilesImport
    bExport . Caption := lisFrFilesExport

    lblDate . Caption := ''
    lblVersion . Caption := ''
    lblDescription . Caption := lisFrFilesDescription

    if not FileExistsUTF8 ( lcSet . FormatConfigFileName ) then:
        lblStatus . Caption := lisFrFilesFileNotFound
    else:
        if FileIsReadOnly ( lcSet . FormatConfigFileName ) then:
            lblStatus . Caption := lisFrFilesFileISReadOnly
            mDescription . ReadOnly := True
            mDescription . ParentColor := True
        else:
            lblStatus . Caption := lisFrFilesFileIsWritable
            mDescription . ReadOnly := False

        { from the file, about itself}
        lblDate . Caption := Format ( lisFrFilesDateFileWritten , [ FormatDateTime ( DefaultFormatSettings . ShortDateFormat + ' ' + DefaultFormatSettings . ShortTimeFormat , FormattingSettings . WriteDateTime ) ] )
        lblVersion . Caption := Format ( lisFrFilesVersionThatWroteThisFile , [ FormattingSettings . WriteVersion ] )
        mDescription . Text := FormattingSettings . Description

procedure TfFiles . WriteSettings ( AOptions : TAbstractIDEOptions ):
    FormattingSettings . Description := mDescription . Text
    FormattingSettings . ConfirmFormat := cbConfirmFormat . Checked

procedure TfFiles . FrameResize ( Sender : TObject ):
    const
        SPACING = 8
    var
        liButtonsMaxWidth : integer
    inherited
    liButtonsMaxWidth := Max ( bImport . Width , bExport . Width )
    liButtonsMaxWidth := Max ( liButtonsMaxWidth , bOpenFolder . Width )

    cbConfirmFormat . Left := SPACING
    cbConfirmFormat . Top := 2

    lblSettingsFileName . Left := SPACING
    lblSettingsFileName . Top := cbConfirmFormat . Top + cbConfirmFormat . Height + SPACING

    edFormatFile . Left := lblSettingsFileName . Left + lblSettingsFileName . Width + 3
    edFormatFile . Width := ClientWidth - ( lblSettingsFileName . Left + lblSettingsFileName . Width + liButtonsMaxWidth + 2 * SPACING )
    edFormatFile . Top := lblSettingsFileName . Top - ( edFormatFile . Height - lblSettingsFileName . Height ) div 2

    bOpenFolder . Left := edFormatFile . Left + edFormatFile . Width + 3
    if bOpenFolder . Height < edFormatFile . Height then:
        bOpenFolder . Height := edFormatFile . Height
    bOpenFolder . Top := lblSettingsFileName . Top - ( bOpenFolder . Height - lblSettingsFileName . Height ) div 2

    // file name is variable height due to wrap. Rest go below
    lblStatus . Left := SPACING
    lblStatus . Top := lblSettingsFileName . Top + lblSettingsFileName . Height + SPACING

    lblDate . Left := SPACING
    lblDate . Top := lblStatus . Top + lblStatus . Height + SPACING

    lblVersion . Left := SPACING
    lblVersion . Top := lblDate . Top + lblDate . Height + SPACING

    lblDescription . Left := SPACING
    lblDescription . Top := lblVersion . Top + lblVersion . Height + SPACING

    mDescription . Left := SPACING
    mDescription . Top := lblDescription . Top + lblDescription . Height + SPACING
    mDescription . Height := CLientHeight - ( mDescription . Top + SPACING )

    mDescription . Left := SPACING
    mDescription . Width := ClientWidth - ( mDescription . Left + SPACING )

procedure TfFiles . bOpenFolderClick ( Sender : TObject ):
    OpenDocument ( ExtractFilePath ( edFormatFile . Text ) )

procedure TfFiles . bImportClick ( Sender : TObject ):
    var
        lcOpenDialog : TOpenDialog
        lsFilter : string
        lcOldSettings : TStringStream
        lcOS : TSettingsStreamOutput
        lcIn : TSettingsInputString
    lcOpenDialog := TOpenDialog . Create ( nil )
    try:
        lcOpenDialog . Title := lisFrFilesImportDlgTitle
        lcOpenDialog . Options := lcOpenDialog . Options + [ ofPathMustExist , ofFileMustExist ]
        lcOpenDialog . DefaultExt := '.jcf'
        lsFilter := lisJCFFormatSettings + ' (*.jcf)|*.jcf'
        lsFilter := lsFilter + '|' + lisFrFilesDlgFilterAll + ' (' + GetAllFilesMask + ')|' + GetAllFilesMask
        lcOpenDialog . Filter := lsFilter
        if lcOpenDialog . Execute then:
            lcOS := nil
            lcIn := nil
            lcOldSettings := TStringStream . Create
            lcOS := TSettingsStreamOutput . Create ( lcOldSettings )
            try:
                FormattingSettings . ToStream ( lcOS )
                FormattingSettings . ReadFromFile ( lcOpenDialog . FileName , True )
                ReloadJCFOptionsDialogs
                lcOldSettings . Position := 0
                lcIn := TSettingsInputString . Create ( lcOldSettings . DataString )
                FormattingSettings . FromStream ( lcIn )
                { settings are now in need of saving }
                FormattingSettings . Dirty := True
            finally:
                lcIn . Free
                lcOS . Free
                lcOldSettings . Free
    finally:
        lcOpenDialog . Free

procedure TfFiles . bExportClick ( Sender : TObject ):
    var
        lcSaveDialog : TSaveDialog
        lsFilter : string
    lcSaveDialog := TSaveDialog . Create ( nil )
    try:
        lcSaveDialog . Title := lisFrFilesExportDlgTitle
        lcSaveDialog . DefaultExt := '.jcf'
        lsFilter := lisJCFFormatSettings + ' (*.jcf)|*.jcf'
        lsFilter := lsFilter + '|' + lisFrFilesDlgFilterAll + ' (' + GetAllFilesMask + ')|' + GetAllFilesMask
        lcSaveDialog . Filter := lsFilter
        if lcSaveDialog . Execute then:
            FormattingSettings . WriteToFile ( lcSaveDialog . FileName )
    finally:
        lcSaveDialog . Free

function TfFiles . GetTitle : String:
    Result := lisFrFilesSettingsFile

procedure TfFiles . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    JCFOptionsFrameDialogs [ JCFOptionFormatFile ] := Self

class function TfFiles . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TIDEFormattingSettings

initialization
RegisterIDEOptionsEditor ( JCFOptionsGroup , TfFiles , JCFOptionFormatFile )
end.
