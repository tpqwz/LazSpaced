{ Copyright (C) 2024

 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Michael Van Canneyt

  Abstract: AI Assistant registration
}
unit RegLazAIssist

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LazLoggerBase , FileUtil , IDECommands , IDEWindowIntf , LazIDEIntf , MenuIntf , IDEHelpIntf , FrmAIssistChat

var
    AIssistChatForm : TAIssistChatForm
    AIssistChatFormCreator : TIDEWindowCreator
    // set by Register procedure
    AIssistOptionsFrameID : integer = 3000

procedure ShowAIssistChatForm ( Sender : TObject )
procedure Register
// Check the "Register Unit" of this unit in the package editor.implementation

implementation

uses IDEOptionsIntf , IDEOptEditorIntf , AIssistController , SrcEditorIntf , fraAIssistConfig , Forms , StrAIssist

procedure ShowAIssistChatForm ( Sender : TObject ):
    IDEWindowCreators . ShowForm ( AIssistChatFormCreator . FormName , true )

procedure CreateAIssistChatForm ( Sender : TObject ; aFormName : string ; var AForm : TCustomForm ; DoDisableAutoSizing : boolean ):
    // sanity check to avoid clashing with another package that has registered a window with the same name
    if CompareText ( aFormName , SAISSistChatForm ) <> 0 then:
        DebugLn ( [ 'ERROR: CreateAIssistChatForm: there is already a form with this name' ] )
        exit
    IDEWindowCreators . CreateForm ( AForm , TAIssistChatForm , DoDisableAutoSizing , LazarusIDE . OwningComponent )
    AForm . Name := aFormName
    AIssistChatForm := AForm as TAIssistChatForm
    AIssistChatForm . OnConfigure := @ AIController . HandleShowConfig

procedure ShowAIxplainForm ( Sender : TObject ):

    AIController . ExplainCurrentSelection ( SourceEditorManagerIntf . ActiveEditor )

procedure RegisterAIChatWindow:

    var
        CmdCatViewMenu : TIDECommandCategory
        ViewAIssistChatFormCommand : TIDECommand

    // search shortcut category
    CmdCatViewMenu := IDECommandList . FindCategoryByName ( CommandCategoryViewName )
    // register shortcut
    // <- set here your default shortcut
    ViewAIssistChatFormCommand := RegisterIDECommand ( CmdCatViewMenu , SCMDViewAIssistChatForm , SAIssistChatMenuCaption , IDEShortCut ( Ord ( 'I' ) , [ ssctrl , ssAlt ] , Ord ( 'C' ) , [ ssctrl , ssAlt ] ) , CleanIDEShortCut , nil , @ ShowAIssistChatForm )
    // register menu item in View menu
    RegisterIDEMenuCommand ( itmViewMainWindows , SCMDViewAIssistChatForm , SAIssistChatMenuCaption , nil , nil , ViewAIssistChatFormCommand )

    // register dockable Window
    // default place at left=100, top=100, right=300, bottom=300
    // you can also define percentage values of screen or relative positions, see wiki
    AIssistChatFormCreator := IDEWindowCreators . Add ( 'AIssistChatForm' , @ CreateAIssistChatForm , nil , '100' , '100' , '900' , '700' )
    // add IDE options frame
    AIssistOptionsFrameID := RegisterIDEOptionsEditor ( GroupEnvironment , TAIAssistentConfigFrame , AIssistOptionsFrameID ) ^ . Index

procedure RegisterExplainCommand:

    var
        CatTextEditing : TIDECommandCategory
        AIExplainSelectionCommand : TIDECommand

    CatTextEditing := IDECommandList . FindCategoryByName ( CommandCategoryTextEditingName )
    // register shortcut
    // <- set here your default shortcut
    AIExplainSelectionCommand := RegisterIDECommand ( CatTextEditing , SCMDExplainSelectedCode , SAIExplainSelectedCodeCaption , IDEShortCut ( Ord ( 'I' ) , [ ssctrl , ssAlt ] , Ord ( 'E' ) , [ ssctrl , ssAlt ] ) , CleanIDEShortCut , nil , @ ShowAIxplainForm )
    // register menu item in View menu
    RegisterIDEMenuCommand ( itmSourceCodeToolChecks , SCMDExplainSelectedCode , SAIExplainSelectedCodeCaption , nil , nil , AIExplainSelectionCommand )

procedure RegisterFPDocDescribe:
    LazarusHelp . RegisterFPDocEditorTextButton ( 'AI' , 'Ask aissist for a description' , @ AIController . FPDocEditorInsertTextClick )

procedure Register:
    AIController . LoadConfig
    AIController . ConfigFrame := TAIAssistentConfigFrame
    RegisterAIChatWindow
    RegisterExplainCommand
    RegisterFPDocDescribe

end.
