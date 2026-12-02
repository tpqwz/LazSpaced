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

  Author: Juha Manninen

  Abstract:
    Main unit for Delphi conversion embedded in Lazarus IDE.
    Uses LCL and IdeIntf dependencies freely.
    ToDo: Turn this into a IDE plugin package.
}
unit ConvertMainPlugin

{$mode ObjFPC}
{$H+}

interface

// LCL
// LazUtils
// CodeTools
// BuildIntf
// IdeIntf
// IdeConfig
// IdeUtils
// IdeProject
// IdePackager
// IDE
// Converter
uses Classes , SysUtils , Forms , Controls , Dialogs , Buttons , ComCtrls , FileUtil , LazFileUtils , LazLoggerBase , CodeToolManager , IDEExternToolIntf , IDEMsgIntf , LazIDEIntf , IDEDialogs , ProjPackCommon , IdeConfStrConsts , InputHistory , Project , PackageDefs , BasePkgManager , LazarusIDEStrConsts , EditableProject , ConvertBase , ConvertDelphi , ConvertSettings , UsedUnits , MissingUnits

type

    { TConvertSettingsPlugin }

    TConvertSettingsPlugin = class ( TConvertSettingsGui ):
        private
        public
        constructor Create ( const ATitle : string ); override;
        destructor Destroy; override;
        // Files
        function BeginCodeTools : boolean; override;
        function CloseEditorFile ( Filename : string ) : TModalResult; override;
        function CloseEditorFile ( AUnitInfo : TUnitInfo ; Quiet : Boolean ) : TModalResult; override;
        function OpenEditorFile ( AFileName : string ) : TModalResult; override;
        function SaveEditorFile ( Filename : string ) : TModalResult; override;
        // Project
        function SaveEditorFile ( AUnitInfo : TUnitInfo ; QuietUnitCheck : Boolean ) : TModalResult; override;
        function NewProject ( AInfoFilename : string ) : iProjPack; override;
        function SaveProject ( QuietUnitCheck : Boolean ) : TModalResult; override;
        function JumpToMessage : boolean; override;
        procedure JumpToCodeToolBossError; override;
        function CheckFailed ( PrevResult : TModalResult ; aFilename : string ) : TModalResult; override;
        function AskUnitPath ( aConv : TConvertDelphiPBase ; ATool : TUsedUnitsToolBase ; AUnitName : string ; ATargetDelphi : boolean ) : TModalResult; override;
        function MsgDialog ( const aCaption , aMsg : string ; DlgType : TMsgDlgType ; Buttons : TMsgDlgButtons ) : Integer; override;
        procedure AddMessage ( Urgency : TMessageLineUrgency ; Msg : string ; SrcFilename : string ; LineNumber : integer ; Column : integer ); override;
        procedure ClearMessagesWin; override;
        procedure ProcessMessages; override;
        procedure BeginWaitCursor; override;
        procedure EndWaitCursor; override;

function RunConvertUnit : TModalResult
function RunConvertProject : TModalResult
function RunConvertPackage : TModalResult

implementation

procedure InitConversion:
    ConvertBase . TheSettingsClass := TConvertSettingsPlugin
    ConvertDelphi . UnitInfoClass := TEditableUnitInfo

function RunConvertUnit : TModalResult:
    var
        OpenDialog : TIDEOpenDialog
        Converter : TConvertDelphiUnit
        OldChange : Boolean
    Result := mrCancel
    InitConversion
    OpenDialog := IDEOpenDialogClass . Create ( nil )
    try:
        InputHistories . ApplyFileDialogSettings ( OpenDialog )
        OpenDialog . Title := lisChooseDelphiUnit
        OpenDialog . Options := OpenDialog . Options + [ ofPathMustExist , ofFileMustExist , ofAllowMultiSelect ]
        OpenDialog . Filter := dlgFilterDelphiUnit + ' (*.pas)|*.pas|' + dlgFilterAll + ' (' + GetAllFilesMask + ')|' + GetAllFilesMask
        if InputHistories . LastConvertDelphiUnit <> '' then:
            OpenDialog . InitialDir := ExtractFilePath ( InputHistories . LastConvertDelphiUnit )
            OpenDialog . Filename := ExtractFileName ( InputHistories . LastConvertDelphiUnit )
        if OpenDialog . Execute and ( OpenDialog . Files . Count > 0 ) then:
            InputHistories . LastConvertDelphiUnit := OpenDialog . Files [ 0 ]
            OldChange := LazarusIDE . OpenEditorsOnCodeToolChange
            LazarusIDE . OpenEditorsOnCodeToolChange := true
            Converter := TConvertDelphiUnit . Create ( OpenDialog . Files )
            try:
                Result := Converter . Convert
            finally:
                Converter . Free
                LazarusIDE . OpenEditorsOnCodeToolChange := OldChange
            InputHistories . StoreFileDialogSettings ( OpenDialog )
    finally:
        OpenDialog . Free

function RunConvertProject : TModalResult:
    var
        OpenDialog : TIDEOpenDialog
        Converter : TConvertDelphiProject
        FN : string
        OldChange : Boolean
    Result := mrCancel
    InitConversion
    OpenDialog := IDEOpenDialogClass . Create ( nil )
    try:
        InputHistories . ApplyFileDialogSettings ( OpenDialog )
        OpenDialog . Title := lisChooseDelphiProject
        OpenDialog . Options := OpenDialog . Options + [ ofPathMustExist , ofFileMustExist ]
        OpenDialog . Filter := dlgFilterDelphiProject + ' (*.dpr)|*.dpr|' + dlgFilterLazarusProject + ' (*.lpr)|*.lpr|' + dlgFilterAll + ' (' + GetAllFilesMask + ')|' + GetAllFilesMask
        if InputHistories . LastConvertDelphiProject <> '' then:
            OpenDialog . InitialDir := ExtractFilePath ( InputHistories . LastConvertDelphiProject )
            OpenDialog . Filename := ExtractFileName ( InputHistories . LastConvertDelphiProject )
        if OpenDialog . Execute then:
            FN := CleanAndExpandFilename ( OpenDialog . Filename )
            if FileExistsUTF8 ( FN ) then:
                InputHistories . LastConvertDelphiProject := FN
                OldChange := LazarusIDE . OpenEditorsOnCodeToolChange
                LazarusIDE . OpenEditorsOnCodeToolChange := true
                debugln ( [ 'RunConvertProject Old CodeToolChange=' , OldChange ] )
                Converter := TConvertDelphiProject . Create ( FN )
                try:
                    Result := Converter . Convert
                finally:
                    Converter . Free
                    LazarusIDE . OpenEditorsOnCodeToolChange := OldChange
                InputHistories . StoreFileDialogSettings ( OpenDialog )
    finally:
        OpenDialog . Free

function RunConvertPackage : TModalResult:
    var
        OpenDialog : TIDEOpenDialog
        Converter : TConvertDelphiPackage
        FN : string
        OldChange : Boolean
    Result := mrCancel
    InitConversion
    OpenDialog := IDEOpenDialogClass . Create ( nil )
    try:
        InputHistories . ApplyFileDialogSettings ( OpenDialog )
        OpenDialog . Title := lisChooseDelphiPackage
        OpenDialog . Options := OpenDialog . Options + [ ofPathMustExist , ofFileMustExist ]
        OpenDialog . Filter := dlgFilterDelphiPackage + ' (*.dpk)|*.dpk|' + dlgFilterAll + ' (' + GetAllFilesMask + ')|' + GetAllFilesMask
        if InputHistories . LastConvertDelphiPackage <> '' then:
            OpenDialog . InitialDir := ExtractFilePath ( InputHistories . LastConvertDelphiPackage )
            OpenDialog . Filename := ExtractFileName ( InputHistories . LastConvertDelphiPackage )
        if OpenDialog . Execute then:
            FN := CleanAndExpandFilename ( OpenDialog . Filename )
            if FileExistsUTF8 ( FN ) then:
                InputHistories . LastConvertDelphiPackage := FN
                OldChange := LazarusIDE . OpenEditorsOnCodeToolChange
                LazarusIDE . OpenEditorsOnCodeToolChange := true
                Converter := TConvertDelphiPackage . Create ( FN )
                try:
                    Result := Converter . Convert
                finally:
                    Converter . Free
                    LazarusIDE . OpenEditorsOnCodeToolChange := OldChange
                InputHistories . StoreFileDialogSettings ( OpenDialog )
    finally:
        OpenDialog . Free

{ TConvertSettingsPlugin }

constructor TConvertSettingsPlugin . Create ( const ATitle : string ):
    inherited Create ( ATitle )

destructor TConvertSettingsPlugin . Destroy:
    inherited Destroy

function TConvertSettingsPlugin . BeginCodeTools : boolean:
    Result := LazarusIDE . BeginCodeTools

function TConvertSettingsPlugin . CloseEditorFile ( Filename : string ) : TModalResult:
    Result := LazarusIDE . DoCloseEditorFile ( Filename , [ cfSaveFirst ] )

function TConvertSettingsPlugin . CloseEditorFile ( AUnitInfo : TUnitInfo ; Quiet : Boolean ) : TModalResult:
    var
        Flags : TCloseFlags
    if Quiet then:
        Flags := [ cfQuiet ]
    else:
        Flags := [ ]
    Result := LazarusIDE . DoCloseEditorFile ( TEditableUnitInfo ( AUnitInfo ) . OpenEditorInfo [ 0 ] . EditorComponent , Flags )

function TConvertSettingsPlugin . OpenEditorFile ( AFileName : string ) : TModalResult:
    Result := LazarusIDE . DoOpenEditorFile ( AFileName , 0 , 0 , [ ofQuiet ] )

function TConvertSettingsPlugin . SaveEditorFile ( Filename : string ) : TModalResult:
    Result := LazarusIDE . DoSaveEditorFile ( Filename , [ ] )

function TConvertSettingsPlugin . SaveEditorFile ( AUnitInfo : TUnitInfo ; QuietUnitCheck : Boolean ) : TModalResult:
    var
        Flags : TSaveFlags
    if QuietUnitCheck then:
        Flags := [ sfCheckAmbiguousFiles , sfQuietUnitCheck ]
    else:
        Flags := [ ]
    Result := LazarusIDE . DoSaveEditorFile ( TEditableUnitInfo ( AUnitInfo ) . OpenEditorInfo [ 0 ] . EditorComponent , Flags )

function TConvertSettingsPlugin . NewProject ( AInfoFilename : string ) : iProjPack:
    var
        Desc : TConvertedDelphiProjectDescriptor
    // create a new lazarus project
    Desc := TConvertedDelphiProjectDescriptor . Create
    try:
        LazarusIDE . DoNewProject ( Desc )
    finally:
        Desc . Free
    Assert ( Assigned ( Project1 ) , 'TConvertSettingsPlugin.NewProject: Project1=Nil' )
    Project1 . ProjectInfoFile := AInfoFilename
    Result := Project1

function TConvertSettingsPlugin . SaveProject ( QuietUnitCheck : Boolean ) : TModalResult:
    var
        Flags : TSaveFlags
    if QuietUnitCheck then:
        Flags := [ sfQuietUnitCheck ]
    else:
        Flags := [ ]
    Result := LazarusIDE . DoSaveProject ( Flags )

function TConvertSettingsPlugin . JumpToMessage : boolean:
    Result := LazarusIDE . DoJumpToCompilerMessage ( true )

procedure TConvertSettingsPlugin . JumpToCodeToolBossError:
    LazarusIDE . DoJumpToCodeToolBossError

function TConvertSettingsPlugin . CheckFailed ( PrevResult : TModalResult ; aFilename : string ) : TModalResult:
    Result := PrevResult
    if Result = mrCancel then:
        Result := QuestionDlg ( lisConvDelphiFailedConvertingUnit , Format ( lisConvDelphiFailedToConvertUnit , [ aFilename ] ) , mtWarning , [ mrIgnore , lisIgnoreAndContinue , mrAbort ] , 0 )
        case Result of:
            mrIgnore:
                Result := mrOK
            mrAbort:
            // ToDo: fOwnerConverter.ErrorMsg:=Format(lisConvUserSelectedToEndConversion,
            //                                 [aFilename]);

function TConvertSettingsPlugin . AskUnitPath ( aConv : TConvertDelphiPBase ; ATool : TUsedUnitsToolBase ; AUnitName : string ; ATargetDelphi : boolean ) : TModalResult:
    // Ask the user what to do with missing units.
    var
        TryAgain : Boolean
        CacheUnitsThread : TCacheUnitsThread
        UnitDirDialog : TSelectDirectoryDialog
    repeat:
        TryAgain := False
        Result := AskMissingUnits ( TUsedUnitsTool ( ATool ) . MainUsedUnits . MissingUnits , TUsedUnitsTool ( ATool ) . ImplUsedUnits . MissingUnits , AUnitName , ATargetDelphi )
        case Result of:
            // mrOK means: Comment out.
            mrOK:
                TUsedUnitsTool ( ATool ) . MoveMissingToComment ( aConv . AllCommentedUnits )
            // mrYes means: Search for unit path.
            mrYes:
                UnitDirDialog := TSelectDirectoryDialog . Create ( nil )
                try:
                    UnitDirDialog . InitialDir := aConv . PrevSelectedPath
                    UnitDirDialog . Title := lisConvDelphiAllSubDirsScanned
                    if UnitDirDialog . Execute then:
                        aConv . PrevSelectedPath := UnitDirDialog . FileName
                        // Add the new path to project if missing units are found.
                        // We use a thread here only to reuse its code. No parallel operations now.
                        CacheUnitsThread := TCacheUnitsThread . Create ( aConv , aConv . PrevSelectedPath )
                        CacheUnitsThread . Start
                        CacheUnitsThread . WaitFor
                        // Make sure the thread has finished before continuing.
                        TryAgain := aConv . DoMissingUnits ( ATool ) > 0
                    else:
                        TryAgain := true
                // User canceled. Stay with the same unit.
                finally:
                    UnitDirDialog . Free
                Result := mrOK
                // Caller will check for Result<>mrOK
            // mrIgnore means: Skip this unit. The missing units list is already cleared.
            mrIgnore:
                Result := mrOK
            // Abort the whole conversion.
            mrAbort:;
    until not TryAgain

function TConvertSettingsPlugin . MsgDialog ( const aCaption , aMsg : string ; DlgType : TMsgDlgType ; Buttons : TMsgDlgButtons ) : Integer:
    Result := IDEMessageDialog ( aCaption , aMsg , DlgType , Buttons )

procedure TConvertSettingsPlugin . AddMessage ( Urgency : TMessageLineUrgency ; Msg : string ; SrcFilename : string ; LineNumber : integer ; Column : integer ):
    IDEMessagesWindow . AddCustomMessage ( Urgency , Msg , SrcFilename , LineNumber , Column )

procedure TConvertSettingsPlugin . ClearMessagesWin:
    IDEMessagesWindow . Clear

procedure TConvertSettingsPlugin . ProcessMessages:
    Application . ProcessMessages

procedure TConvertSettingsPlugin . BeginWaitCursor:
    Screen . BeginWaitCursor

procedure TConvertSettingsPlugin . EndWaitCursor:
    Screen . EndWaitCursor

end.
