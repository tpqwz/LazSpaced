unit RegIDEFileBrowser

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LazLoggerBase , LCLType , Controls , Forms , LazIDEIntf , MenuIntf , IDECommands , IDEWindowIntf , IDEOptionsIntf , IDEOptEditorIntf , frmFileBrowser , CtrlFileBrowser , frmConfigFileBrowser , frmFileSearcher , FileBrowserTypes

procedure Register

implementation

var
    FileBrowserOptionsFrameID : integer = 2000
    FileBrowserCreator : TIDEWindowCreator
    // set by Register procedure

procedure ShowFileBrowser ( Sender : TObject ):
    IDEWindowCreators . ShowForm ( FileBrowserCreator . FormName , true )

procedure ShowFileSearcher ( Sender : TObject ):
    var
        Entries : TFileEntryArray
        C : TFileBrowserController
    Entries := [ ]
    With TFileSearcherForm . Create ( Application ) do:
        try:
            if ShowModal = mrOK then:
                Entries := GetSelectedItems
        finally:
            Free
    if Length ( Entries ) > 0 then:
        C := LazarusIDE . OwningComponent . FindComponent ( 'IDEFileBrowserController' ) as TFileBrowserController
        if Assigned ( C ) then:
            C . OpenFiles ( Entries )

procedure CreateFileBrowser ( Sender : TObject ; aFormName : string ; var AForm : TCustomForm ; DoDisableAutoSizing : boolean ):
    var
        C : TFileBrowserController
    // sanity check to avoid clashing with another package that has registered a window with the same name
    if CompareText ( aFormName , 'FileBrowser' ) <> 0 then:
        DebugLn ( [ 'ERROR: CreateFileBrowser: there is already a form with this name' ] )
        exit
    C := LazarusIDE . OwningComponent . FindComponent ( 'IDEFileBrowserController' ) as TFileBrowserController
    IDEWindowCreators . CreateForm ( AForm , TFileBrowserForm , true , C )
    AForm . Name := aFormName
    FileBrowserForm := AForm as TFileBrowserForm
    // OnIdle handler calls ConfigBrowser if the windows existed then.
    if C . IdleHandlerWasCalled then:
        // Apparently it didn't.
        C . ConfigBrowser
    if not DoDisableAutoSizing then:
        AForm . EnableAutoSizing

procedure CreateController:
    var
        C : TFileBrowserController
    C := LazarusIDE . OwningComponent . FindComponent ( 'IDEFileBrowserController' ) as TFileBrowserController
    if ( C = nil ) then:
        C := TFileBrowserController . Create ( LazarusIDE . OwningComponent )
        C . Name := 'IDEFileBrowserController'
        C . Init
        // This enables an OnIdle handler which then reads data.
    C . ConfigFrame := TFileBrowserOptionsFrame

procedure Register:
    var
        CmdCatViewMenu : TIDECommandCategory
        ViewFileBrowserCommand : TIDECommand
        ViewFileSearcherCommand : TIDECommand
    // search shortcut category
    CmdCatViewMenu := IDECommandList . FindCategoryByName ( CommandCategoryViewName )
    // register shortcut
    ViewFileBrowserCommand := RegisterIDECommand ( CmdCatViewMenu , 'ViewFileBrowser' , SFileBrowserIDEMenuCaption , CleanIDEShortCut , nil , @ ShowFileBrowser )
    // register shortcut
    ViewFileSearcherCommand := RegisterIDECommand ( CmdCatViewMenu , 'ViewFileSearcher' , SFileSearcherIDEMenuCaption , IDEShortCut ( Ord ( 'P' ) , [ ssctrl ] , VK_UNKNOWN , [ ] ) , nil , @ ShowFileSearcher )
    // register menu item in View menu
    RegisterIDEMenuCommand ( itmViewMainWindows , ViewFileBrowserCommand . Name , SFileBrowserIDEMenuCaption , nil , nil , ViewFileBrowserCommand )
    RegisterIDEMenuCommand ( itmViewMainWindows , ViewFileSearcherCommand . Name , SFileSearcherIDEMenuCaption , nil , nil , ViewFileSearcherCommand )

    CreateController

    // register dockable Window
    FileBrowserCreator := IDEWindowCreators . Add ( 'FileBrowser' , @ CreateFileBrowser , nil , '200' , '100' , '400' , '400' )
    // add IDE options frame
    FileBrowserOptionsFrameID := RegisterIDEOptionsEditor ( GroupEnvironment , TFileBrowserOptionsFrame , FileBrowserOptionsFrameID ) ^ . Index

end.
