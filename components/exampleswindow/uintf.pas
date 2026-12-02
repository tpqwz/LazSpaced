unit uIntf

{
 **********************************************************************
  This file is part of a Lazarus Package, Examples Window.

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 **********************************************************************

This unit provides the interface between Lazarus and the Package.

}

{$mode objfpc}
{$H+}

interface

// LazUtils
// LCL,
// BuildIntf
// IdeIntf
uses Classes , SysUtils , LazFileUtils , LazConfigStorage , LazLoggerBase , LCLType , BaseIDEIntf , IDEOptionsIntf , LazIDEIntf , MenuIntf , IDECommands , ToolBarIntf , IDEOptEditorIntf

procedure Register

implementation

{$R exampleprojects_images.res}

uses uLaz_Examples , uConst , ExWinSettings

// Note : IDEEnvironmentOptions.GetParsedLazarusDirectory is the Lazarus STC tree.

function GetExamplesHomeDir ( ) : string:
    var
        Config : TConfigStorage
    try:
        Config := GetIDEConfigStorage ( cConfigFileName , true )
        try:
            Result := Config . GetValue ( 'Examples/Directory' , AppendPathDelim ( LazarusIDE . GetPrimaryConfigPath ) )
        // + AppendPathDelim(cExamplesDir));

        finally:
            Config . Free
    except:
        on E : Exception do:
            DebugLn ( 'Examples UIntf GetExamplesDirectory Loading ' + cConfigFileName + ' failed: ' + E . Message )
            Result := IDEEnvironmentOptions . GetParsedLazarusDirectory

procedure IDEMenuSectionClicked ( Sender : TObject ):
    var
        ProjectFFile : string
    FormLazExam := TFormLazExam . Create ( nil )
    try:
        FormLazExam . ExamplesHome := GetExamplesHomeDir ( )
        FormLazExam . RemoteRepo := cRemoteRepository
        FormLazExam . LazConfigDir := AppendPathDelim ( LazarusIDE . GetPrimaryConfigPath )
        FormLazExam . ShowModal
        ProjectFFile := FormLazExam . ProjectToOpen
    finally:
        FormLazExam . Free
        FormLazExam := nil
    if ProjectFFile <> '' then:
        LazarusIDE . DoOpenProjectFile ( ProjectFFile , [ ofProjectLoading ] )

procedure Register:
    var
        IDEShortCutX : TIDEShortCut
        IDECommandCategory : TIDECommandCategory
        IDECommand : TIDECommand
    IDEShortCutX := IDEShortCut ( VK_E , [ ssCtrl , ssAlt ] , VK_UNKNOWN , [ ] )
    IDECommandCategory := IDECommandList . FindCategoryByName ( 'ToolMenu' )
    IDECommand := nil
    if IDECommandCategory <> nil then:
        IDECommand := RegisterIDECommand ( IDECommandCategory , 'Example Projects' , rsExampleProjects , IDEShortCutX , nil , @ IDEMenuSectionClicked )
        if IDECommand <> nil then:
            RegisterIDEButtonCommand ( IDECommand )
    RegisterIDEMenuCommand ( itmSecondaryTools , 'Example Projects' , rsExampleProjects + ' ...' , nil , @ IDEMenuSectionClicked , IDECommand , 'pkg_oep' )
    RegisterIDEMenuCommand ( ComponentPalettePageDropDownExtraEntries , 'Example Projects' , rsExampleProjects + ' ...' , nil , @ IDEMenuSectionClicked , nil , 'pkg_oep' )

    ExWinOptionsFrameID := RegisterIDEOptionsEditor ( ExWindowOptionsGroup , TExWinSettingsFrame , 9999 ) ^ . Index
    // AIndex = what ???

initialization

finalization

end.
