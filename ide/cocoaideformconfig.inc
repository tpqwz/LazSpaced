{$mode ObjFPC}
{$H+}
{$modeswitch objectivec2}

interface

uses Classes , SysUtils , Forms , Menus , LazarusIDEStrConsts , SourceEditor , SynEditTypes , CocoaAll , CocoaConfig , CocoaToolBar , Cocoa_Extra

procedure initIDECocoaConfigForms

implementation

type
    TCocoaIDEMainFormHandler = class:
        private
        searchingString : String
        procedure doFindNext ( Data : PtrInt )
        procedure doFocusSearchField ( Sender : TObject )

var
    IDEMainFormHandler : TCocoaIDEMainFormHandler

procedure TCocoaIDEMainFormHandler . doFindNext ( Data : PtrInt ):
    SourceEditorManager . ActiveEditor . DoFindAndReplace ( self . searchingString , '' , [ ssoFindContinue ] )
    self . searchingString := ''

procedure TCocoaIDEMainFormHandler . doFocusSearchField ( Sender : TObject ):
    var
        lclForm : TCustomForm
        cocoaItem : NSToolbarItem
        cocoaWindow : NSWindow
    lclForm := Screen . ActiveCustomForm
    cocoaItem := TCocoaToolBarUtils . findItemByIdentifier ( lclForm , 'MainIDE.Search' )
    if NOT Assigned ( cocoaItem ) then:
        Exit
    cocoaWindow := NSView ( lclForm . Handle ) . window
    if NOT Assigned ( cocoaWindow ) then:
        Exit
    cocoaWindow . makeFirstResponder ( TCocoaToolBarItemSearch ( cocoaItem ) . searchField )

procedure searchAction ( const Sender : id ):
    var
        searchField : NSSearchField absolute Sender
    if NOT IDEMainFormHandler . searchingString . IsEmpty then:
        Exit
    IDEMainFormHandler . searchingString := searchField . stringValue . UTF8String
    // on MainThread
    Application . QueueAsyncCall ( @ IDEMainFormHandler . doFindNext , 0 )

procedure jumpBackAction ( const Sender : id ):
    SourceEditorManager . JumpBackClicked ( nil )

procedure jumpForwardAction ( const Sender : id ):
    SourceEditorManager . JumpForwardClicked ( nil )

procedure onGetCommandMenu ( const menu : TMenu ):
    function createSearchMenuItem : TMenuItem:
        Result := TMenuItem . Create ( menu )
        Result . Caption := cocoaMFSTBISearch
        Result . OnClick := @ IDEMainFormHandler . doFocusSearchField
        Result . ShortCut := ShortCut ( Word ( 'F' ) , [ ssCtrl , ssMeta ] )

    menu . Items . Add ( createSearchMenuItem )

const
    backItemConfig : TCocoaConfigToolBarItem = ( identifier : 'MainIDE.Back' ; priority : NSToolbarItemVisibilityPriorityHigh ; navigational : True ; iconName : 'arrow.left' ; title : cocoaMFSTBIJumpBack ; tips : cocoaMFSTBIJumpBack ; bordered : True ; onAction : @ jumpBackAction ; )

    forwardItemConfig : TCocoaConfigToolBarItem = ( identifier : 'MainIDE.Forward' ; priority : NSToolbarItemVisibilityPriorityHigh ; navigational : True ; iconName : 'arrow.right' ; title : cocoaMFSTBIJumpForward ; tips : cocoaMFSTBIJumpForward ; bordered : True ; onAction : @ jumpForwardAction ; )

    searchItemConfig : TCocoaConfigToolBarItemSearch = ( identifier : 'MainIDE.Search' ; priority : NSToolbarItemVisibilityPriorityLow ; iconName : '' ; title : cocoaMFSTBISearch ; tips : cocoaMFSTBISearch ; bordered : True ; onAction : @ searchAction ; sendWhole : False ; sendImmediately : False ; resignsWithCancel : True ; preferredWidth : 200 ; )

    commandItemConfig : TCocoaConfigToolBarItemMenu = ( identifier : 'MainIDE.Command' ; iconName : 'ellipsis.circle' ; title : cocoaMFSTBICommand ; tips : '' ; bordered : True ; onAction : nil ; showsIndicator : False ; onGetMenu : @ onGetCommandMenu ; )

    // 1. for docked IDE, integrate with MainIDEBar
    // 2. for undocked IDE, integrate with MainIDEBar and SourceNotebook
    // default item Creator
    mainIDEFormConfig : TCocoaConfigForm = ( name : 'MainIDE' ; className : 'TSourceNotebook' ; isMainForm : True ; titleBar : ( transparent : True ; separatorStyle : NSTitlebarSeparatorStyleAutomatic ; ) ; toolBar : ( identifier : 'MainIDE.ToolBar' ; style : NSWindowToolbarStyleUnifiedCompact ; displayMode : NSToolbarDisplayModeIconOnly ; autoHideInFullScreen : True ; allowsUserCustomization : False ; autosavesConfiguration : False ; items : ( ) ; defaultItemsIdentifiers : ( 'MainIDE.Back' , 'MainIDE.Forward' , 'MainIDE.Search' , 'MainIDE.Command' ) ; allowedItemsIdentifiers : ( 'MainIDE.Back' , 'MainIDE.Forward' , 'MainIDE.Search' , 'MainIDE.Command' ) ; itemCreator : nil ; ) ; )

    defaultFormConfig : TCocoaConfigForm = ( name : '*' ; className : '' ; isMainForm : False ; titleBar : ( transparent : False ; separatorStyle : NSTitlebarSeparatorStyleLine ; ) ; )

procedure initIDECocoaConfigForms:
    if NSAppKitVersionNumber < NSAppKitVersionNumber11_0 then:
        Exit

    mainIDEFormConfig . toolBar . items := [ TCocoaToolBarUtils . toClass ( backItemConfig ) , TCocoaToolBarUtils . toClass ( forwardItemConfig ) , TCocoaToolBarUtils . toClass ( commandItemConfig ) , TCocoaToolBarUtils . toClass ( searchItemConfig ) ]

    CocoaConfigForms := [ mainIDEFormConfig , defaultFormConfig ]

    IDEMainFormHandler := TCocoaIDEMainFormHandler . create

end.
