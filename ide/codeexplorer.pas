{
 /***************************************************************************
                            codeexplorer.pas
                            ----------------

 ***************************************************************************/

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

  Abstract:
    Window showing the current source as tree structure.
    Normally it shows the codetools nodes of the current unit in the
    source editor. If an include file is open, the corresponding unit is shown.
}
unit CodeExplorer

{$mode objfpc}
{$H+}

interface

{$I ide.inc}

// RTL+FCL
// LazUtils
// LCL
// CodeTools
// IDEIntf
// IdeConfig
// IdePackager
// IDE
uses Classes , SysUtils , Types , AVL_Tree , LazUtilities , LazStringUtils , LazLoggerBase , LazTracer , LCLType , LMessages , Forms , Controls , Dialogs , Buttons , ComCtrls , Menus , ExtCtrls , EditBtn , FileProcs , BasicCodeTools , CustomCodeTool , CodeToolManager , CodeAtom , CodeCache , CodeTree , KeywordFuncLists , FindDeclarationTool , DirectivesTree , PascalParserTool , LazIDEIntf , IDECommands , MenuIntf , SrcEditorIntf , IDEDialogs , IDEImagesIntf , IdeConfStrConsts , IdePackagerStrConsts , LazarusIDEStrConsts , IDEOptionDefs , CodeExplOpts

type
    TCodeExplorerView = class

    TOnGetDirectivesTree = procedure ( Sender : TObject ; var ADirectivesTool : TDirectivesTool ) of object
    TOnJumpToCode = procedure ( Sender : TObject ; const Filename : string ; const Caret : TPoint ; TopLine : integer ) of object

    // check if a refresh is needed on next idle
    TCodeExplorerViewFlag = ( cevCodeRefreshNeeded , cevDirectivesRefreshNeeded , cevRefreshing , cevCheckOnIdle )
    TCodeExplorerViewFlags = set of TCodeExplorerViewFlag

    TCodeObsStackItemType = ( cositNone , cositBegin , cositRepeat , cositTry , cositFinally , cositExcept , cositCase , cositCaseElse , cositRoundBracketOpen , cositEdgedBracketOpen )
    TCodeObsStackItem = record:
        StartPos : integer
        Typ : TCodeObsStackItemType
        StatementStartPos : integer
    TCodeObsStack = ^ TCodeObsStackItem

    { TCodeObserverStatementState }

    TCodeObserverStatementState = class:
        private
        function GetStatementStartPos : integer
        procedure SetStatementStartPos ( const AValue : integer )
        public
        Stack : TCodeObsStack
        StackPtr : integer
        StackCapacity : integer
        IgnoreConstLevel : integer
        TopLvlStatementStartPos : integer
        destructor Destroy; override;
        procedure Clear
        procedure Reset
        procedure Push ( Typ : TCodeObsStackItemType ; StartPos : integer )
        function Pop : TCodeObsStackItemType
        procedure PopAll
        function TopType : TCodeObsStackItemType
        property StatementStartPos : integer read GetStatementStartPos write SetStatementStartPos

    { TCodeExplorerView }

    TCodeExplorerView = class ( TForm ):
        CodeFilterEdit : TEditButton
        CodePage : TTabSheet
        CodeTreeview : TTreeView
        DirectivesFilterEdit : TEditButton
        DirectivesPage : TTabSheet
        DirectivesTreeView : TTreeView
        IdleTimer1 : TIdleTimer
        Imagelist1 : TImageList
        MainNotebook : TPageControl
        MenuItem1 : TMenuItem
        CodeTreeviewButtonPanel : TPanel
        CodeOptionsSpeedButton : TSpeedButton
        CodeRefreshSpeedButton : TSpeedButton
        CodeModeSpeedButton : TSpeedButton
        DirOptionsSpeedButton : TSpeedButton
        DirRefreshSpeedButton : TSpeedButton
        TreePopupmenu : TPopupMenu
        procedure CodeExplorerViewCreate ( Sender : TObject )
        procedure CodeExplorerViewDestroy ( Sender : TObject )
        procedure CodeFilterEditChange ( Sender : TObject )
        procedure CodeTreeviewMouseDown ( Sender : TObject ; Button : TMouseButton ; {%H-} Shift : TShiftState ; X , Y : Integer )
        procedure DirectivesFilterEditChange ( Sender : TObject )
        procedure DirRefreshSpeedButtonClick ( Sender : TObject )
        procedure FilterEditButtonClick ( Sender : TObject )
        procedure FilterEditEnter ( Sender : TObject )
        procedure FormActivate ( Sender : TObject )
        procedure IdleTimer1Timer ( Sender : TObject )
        procedure JumpToMenuItemClick ( Sender : TObject )
        procedure JumpToImplementationMenuItemClick ( Sender : TObject )
        procedure CloseIDEHandler ( Sender : TObject )
        procedure ShowSrcEditPosMenuItemClick ( Sender : TObject )
        procedure MainNotebookPageChanged ( Sender : TObject )
        procedure CodeModeSpeedButtonClick ( Sender : TObject )
        procedure CodeRefreshSpeedButtonClick ( Sender : TObject )
        procedure OptionsSpeedButtonClick ( Sender : TObject )
        procedure RefreshMenuItemClick ( Sender : TObject )
        procedure RenameMenuItemClick ( Sender : TObject )
        procedure TreePopupmenuPopup ( Sender : TObject )
        procedure TreeviewDblClick ( Sender : TObject )
        procedure TreeviewDeletion ( Sender : TObject ; Node : TTreeNode )
        procedure TreeviewKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure UserInputHandler ( Sender : TObject ; var {%H-} Msg : TLMessage )
        private
        fCategoryNodes : array [ TCodeExplorerCategory ] of TTreeNode
        FCodeFilename : string
        FCodeCmd1 , FCodeCmd2 , FCodeCmd3 : TIDECommand
        FDirectivesFilename : string
        FFlags : TCodeExplorerViewFlags
        FLastCodeChangeStep : integer
        FLastCodeFilter : string
        fLastCodeOptionsChangeStep : integer
        FLastCodeValid : boolean
        FLastCodeXY : TPoint
        FLastCode : TCodeBuffer
        FLastDirectivesChangeStep : integer
        FLastDirectivesFilter : string
        FLastMode : TCodeExplorerMode
        FMode : TCodeExplorerMode
        fObserverCatNodes : array [ TCEObserverCategory ] of TTreeNode
        fObserverCatOverflow : array [ TCEObserverCategory ] of boolean
        fObserverNode : TTreeNode
        fSurroundingNode : TTreeNode
        FOnGetDirectivesTree : TOnGetDirectivesTree
        FOnJumpToCode : TOnJumpToCode
        FOnShowOptions : TNotifyEvent
        fSortCodeTool : TCodeTool
        fLastCodeTool : TCodeTool
        fCodeSortedForStartPos : TAvlTree
        // tree of TTreeNode sorted for TViewNodeData(Node.Data).StartPos, secondary EndPos
        fNodesWithPath : TAvlTree
        // tree of TViewNodeData sorted for Path and Params
        FUpdateCount : integer
        ImgIDClass : Integer
        ImgIDClassInterface : Integer
        ImgIDRecord : Integer
        ImgIDEnum : Integer
        ImgIDHelper : Integer
        ImgIDConst : Integer
        ImgIDSection : Integer
        ImgIDDefault : integer
        ImgIDFinalization : Integer
        ImgIDImplementation : Integer
        ImgIDInitialization : Integer
        ImgIDInterface : Integer
        ImgIDProcedure : Integer
        ImgIDFunction : Integer
        ImgIDConstructor : Integer
        ImgIDDestructor : Integer
        ImgIDProgram : Integer
        ImgIDProperty : Integer
        ImgIDOperator : Integer
        ImgIDPropertyReadOnly : Integer
        ImgIDType : Integer
        ImgIDUnit : Integer
        ImgIDVariable : Integer
        ImgIDHint : Integer
        ImgIDLabel : Integer
        procedure AssignAllImages
        procedure ClearCodeTreeView
        procedure ClearDirectivesTreeView
        function GetCodeFilter : string
        function GetCurrentPage : TCodeExplorerPage
        function GetDirectivesFilter : string
        function GetCodeNodeDescription ( ACodeTool : TCodeTool ; CodeNode : TCodeTreeNode ) : string
        function GetDirectiveNodeDescription ( ADirectivesTool : TDirectivesTool ; Node : TCodeTreeNode ) : string
        function GetCodeNodeImage ( Tool : TFindDeclarationTool ; CodeNode : TCodeTreeNode ) : integer
        function GetDirectiveNodeImage ( CodeNode : TCodeTreeNode ) : integer
        procedure CreateIdentifierNodes ( ACodeTool : TCodeTool ; CodeNode : TCodeTreeNode ; ParentViewNode : TTreeNode )
        function GetCTNodePath ( ACodeTool : TCodeTool ; CodeNode : TCodeTreeNode ) : string
        procedure CreateNodePath ( ACodeTool : TCodeTool ; aNodeData : TObject )
        procedure AddImplementationNode ( ACodeTool : TCodeTool ; CodeNode : TCodeTreeNode )
        procedure CreateDirectiveNodes ( ADirectivesTool : TDirectivesTool ; CodeNode : TCodeTreeNode ; ParentViewNode : TTreeNode )
        procedure CreateObservations ( Tool : TCodeTool )
        function CreateObserverNode ( Tool : TCodeTool ; f : TCEObserverCategory ) : TTreeNode
        procedure CreateObserverNodesForStatement ( Tool : TCodeTool ; CodeNode : TCodeTreeNode ; StartPos , EndPos : integer ; ObserverState : TCodeObserverStatementState )
        procedure FindObserverTodos ( Tool : TCodeTool )
        procedure CreateSurrounding ( Tool : TCodeTool )
        procedure DeleteTVNode ( TVNode : TTreeNode )
        procedure SetCodeFilter ( const AValue : string )
        procedure SetCurrentPage ( const AValue : TCodeExplorerPage )
        procedure SetDirectivesFilter ( const AValue : string )
        procedure SetMode ( AMode : TCodeExplorerMode )
        procedure UpdateMode
        procedure UpdateCaption
        function OnExpandedStateGetNodeText ( Node : TTreeNode ) : string
        procedure ApplyCodeFilter
        procedure ApplyDirectivesFilter
        function CompareCodeNodes ( Node1 , Node2 : TTreeNode ) : integer
        function FilterNode ( ANode : TTreeNode ; const TheFilter : string ; KeepTopLevel : Boolean ) : boolean
        public
        procedure BeginUpdate
        procedure EndUpdate
        procedure CheckOnIdle
        procedure KeyDown ( var Key : Word ; Shift : TShiftState ); override;
        procedure Refresh ( OnlyVisible : boolean )
        procedure RefreshCode ( OnlyVisible : boolean )
        procedure RefreshDirectives ( OnlyVisible : boolean )
        procedure ClearCTNodes ( ATreeView : TTreeView )
        // remove temporary references
        function JumpToSelection ( ToImplementation : boolean = false ) : boolean
        // jump in source editor
        function SelectSourceEditorNode : boolean
        function SelectCodePosition ( CodeBuf : TCodeBuffer ; X , Y : integer ) : boolean
        // select deepest node
        function FindCodeTVNodeAtCleanPos ( CleanPos : integer ) : TTreeNode
        procedure BuildCodeSortedForStartPos
        procedure CurrentCodeBufferChanged
        procedure CodeFilterChanged
        procedure DirectivesFilterChanged
        function FilterFits ( const NodeText , TheFilter : string ) : boolean; virtual;
        function GetCurrentTreeView : TCustomTreeView
        public
        property OnGetDirectivesTree : TOnGetDirectivesTree read FOnGetDirectivesTree write FOnGetDirectivesTree
        property OnJumpToCode : TOnJumpToCode read FOnJumpToCode write FOnJumpToCode
        property OnShowOptions : TNotifyEvent read FOnShowOptions write FOnShowOptions
        property Mode : TCodeExplorerMode read FMode write SetMode
        property CodeFilename : string read FCodeFilename
        property CodeFilter : string read GetCodeFilter write SetCodeFilter
        property DirectivesFilename : string read FDirectivesFilename
        property DirectivesFilter : string read GetDirectivesFilter write SetDirectivesFilter
        property CurrentPage : TCodeExplorerPage read GetCurrentPage write SetCurrentPage

const
    CodeExplorerMenuRootName = 'Code Explorer'
    CodeObserverMaxNodes = 50

var
    CodeExplorerView : TCodeExplorerView = nil
    CEJumpToIDEMenuCommand : TIDEMenuCommand
    CEJumpToImplementationIDEMenuCommand : TIDEMenuCommand
    CEShowSrcEditPosIDEMenuCommand : TIDEMenuCommand
    CERefreshIDEMenuCommand : TIDEMenuCommand
    CERenameIDEMenuCommand : TIDEMenuCommand

procedure RegisterStandardCodeExplorerMenuItems

function GetToDoComment ( const Src : string ; CommentStartPos , CommentEndPos : integer ; out MagicStartPos , TextStartPos , TextEndPos : integer ) : boolean

implementation

{$R *.lfm}

type

    { TViewNodeData }

    TViewNodeData = class:
        public
        CTNode : TCodeTreeNode
        // only valid during update, at other times it is nil
        Desc : TCodeTreeNodeDesc
        SubDesc : TCodeTreeNodeSubDesc
        StartPos , EndPos : integer
        Path : string
        Params : string
        ImplementationNode : TViewNodeData
        SortChildren : boolean
        // sort for TVNode text (optional) and StartPos, EndPos
        constructor Create ( CodeNode : TCodeTreeNode ; SortTheChildren : boolean = true )
        destructor Destroy; override;
        procedure CreateParams ( ACodeTool : TCodeTool )

function CompareViewNodeDataStartPos ( Node1 , Node2 : TTreeNode ) : integer:
    var
        NodeData1 : TViewNodeData
        NodeData2 : TViewNodeData
    NodeData1 := TViewNodeData ( Node1 . Data )
    NodeData2 := TViewNodeData ( Node2 . Data )
    if NodeData1 . StartPos > NodeData2 . StartPos then:
        Result := 1
    else if NodeData1 . StartPos < NodeData2 . StartPos then:
        Result := - 1
    else if NodeData1 . EndPos > NodeData2 . EndPos then:
        Result := 1
    else if NodeData1 . EndPos < NodeData2 . EndPos then:
        Result := - 1
    else:
        Result := 0

function CompareStartPosWithViewNodeData ( Key : PInteger ; Node : TTreeNode ) : integer:
    var
        NodeData : TViewNodeData
    NodeData := TViewNodeData ( Node . Data )
    if Key ^ > NodeData . StartPos then:
        Result := 1
    else if Key ^ < NodeData . StartPos then:
        Result := - 1
    else:
        Result := 0

function CompareViewNodePathsAndParams ( NodeData1 , NodeData2 : Pointer ) : integer:
    var
        Node1 : TViewNodeData absolute NodeData1
        Node2 : TViewNodeData absolute NodeData2
    Result := SysUtils . CompareText ( Node1 . Path , Node2 . Path )
    if Result <> 0 then:
        exit
    Result := SysUtils . CompareText ( Node1 . Params , Node2 . Params )

function CompareViewNodePaths ( NodeData1 , NodeData2 : Pointer ) : integer:
    var
        Node1 : TViewNodeData absolute NodeData1
        Node2 : TViewNodeData absolute NodeData2
    Result := SysUtils . CompareText ( Node1 . Path , Node2 . Path )

procedure RegisterStandardCodeExplorerMenuItems:
    var
        Path : String
    CodeExplorerMenuRoot := RegisterIDEMenuRoot ( CodeExplorerMenuRootName )
    Path := CodeExplorerMenuRoot . Name
    CEJumpToIDEMenuCommand := RegisterIDEMenuCommand ( Path , 'Jump to' , lisMenuJumpTo )
    CEJumpToImplementationIDEMenuCommand := RegisterIDEMenuCommand ( Path , 'Jump to implementation' , lisMenuJumpToImplementation )
    CEShowSrcEditPosIDEMenuCommand := RegisterIDEMenuCommand ( Path , 'Show position of source editor' , lisShowPositionOfSourceEditor )
    CERefreshIDEMenuCommand := RegisterIDEMenuCommand ( Path , 'Refresh' , dlgUnitDepRefresh )
    CERenameIDEMenuCommand := RegisterIDEMenuCommand ( Path , 'Rename' , lisRename )

function GetToDoComment ( const Src : string ; CommentStartPos , CommentEndPos : integer ; out MagicStartPos , TextStartPos , TextEndPos : integer ) : boolean:
    var
        StartPos : Integer
        EndPos : Integer
        p : Integer
    if CommentStartPos < 1 then:
        exit ( false )
    if CommentEndPos - CommentStartPos < 5 then:
        exit ( false )
    if Src [ CommentStartPos ] = '/' then:
        StartPos := CommentStartPos + 2
        EndPos := CommentEndPos
    else if ( Src [ CommentStartPos ] = '{' ) then:
        StartPos := CommentStartPos + 1
        EndPos := CommentEndPos - 1
    else if ( CommentStartPos < length ( Src ) ) and ( Src [ CommentStartPos ] = '(' ) and ( Src [ CommentStartPos + 1 ] = '*' ) then:
        StartPos := CommentStartPos + 2
        EndPos := CommentEndPos - 2
    else:
        exit ( false )
    while ( StartPos < EndPos ) and ( Src [ StartPos ] = ' ' ) do:
        inc ( StartPos )
    MagicStartPos := StartPos
    if Src [ StartPos ] = '#' then:
        inc ( StartPos )
    if CompareIdentifiers ( 'todo' , @ Src [ StartPos ] ) <> 0 then:
        exit ( false )
    // this is a ToDo
    p := StartPos + length ( 'todo' )
    TextStartPos := p
    while ( TextStartPos < EndPos ) and ( Src [ TextStartPos ] <> ':' ) do:
        inc ( TextStartPos )
    if Src [ TextStartPos ] = ':' then:
        inc ( TextStartPos )
    // a todo with colon syntax
    else:
        TextStartPos := p
    // a todo without syntax
    while ( TextStartPos < EndPos ) and ( Src [ TextStartPos ] = ' ' ) do:
        inc ( TextStartPos )
    TextEndPos := EndPos
    while ( TextEndPos > TextStartPos ) and ( Src [ TextEndPos - 1 ] = ' ' ) do:
        dec ( TextEndPos )
    Result := true

{ TViewNodeData }

constructor TViewNodeData . Create ( CodeNode : TCodeTreeNode ; SortTheChildren : boolean ):
    CTNode := CodeNode
    Desc := CodeNode . Desc
    SubDesc := CodeNode . SubDesc
    StartPos := CodeNode . StartPos
    EndPos := CodeNode . EndPos
    SortChildren := SortTheChildren

destructor TViewNodeData . Destroy:
    FreeAndNil ( ImplementationNode )
    inherited Destroy

procedure TViewNodeData . CreateParams ( ACodeTool : TCodeTool ):
    if Params <> '' then:
        exit
    if CTNode . Desc = ctnProcedure then:
        try:
            Params := ACodeTool . ExtractProcHead ( CTNode , [ phpWithoutClassKeyword , phpWithoutClassName , phpWithoutName , phpWithoutSemicolon ] )
        except:
            on E : ECodeToolError do
        // ignore syntax errors
    if Params = '' then:
        Params := ' '

{ TCodeExplorerView }

procedure TCodeExplorerView . CodeExplorerViewCreate ( Sender : TObject ):
    FMode := CodeExplorerOptions . Mode
    UpdateMode

    Name := NonModalIDEWindowNames [ nmiwCodeExplorer ]
    UpdateCaption

    case CodeExplorerOptions . Page of:
        cepDirectives:
            MainNotebook . ActivePage := DirectivesPage
        else:
            MainNotebook . ActivePage := CodePage

    CodePage . Caption := lisCode
    CodeRefreshSpeedButton . Hint := dlgUnitDepRefresh
    CodeOptionsSpeedButton . Hint := lisOptions
    CodeFilterEdit . Text := ''
    DirectivesPage . Caption := lisDirectives
    DirectivesFilterEdit . Text := ''
    DirRefreshSpeedButton . Hint := dlgUnitDepRefresh
    DirOptionsSpeedButton . Hint := lisOptions
    CodeFilterEdit . TextHint := lisCEFilter
    DirectivesFilterEdit . TextHint := lisCEFilter
    CodeFilterEdit . Button . Enabled := false
    DirectivesFilterEdit . Button . Enabled := false

    AssignAllImages
    // assign the root TMenuItem to the registered menu root.
    // This will automatically create all registered items
    CodeExplorerMenuRoot . MenuItem := TreePopupMenu . Items
    //CodeExplorerMenuRoot.Items.WriteDebugReport(' ');

    CEJumpToIDEMenuCommand . OnClick := @ JumpToMenuItemClick
    CEJumpToImplementationIDEMenuCommand . OnClick := @ JumpToImplementationMenuItemClick
    CEShowSrcEditPosIDEMenuCommand . OnClick := @ ShowSrcEditPosMenuItemClick
    CERefreshIDEMenuCommand . OnClick := @ RefreshMenuItemClick
    CERenameIDEMenuCommand . OnClick := @ RenameMenuItemClick

    fNodesWithPath := TAvlTree . Create ( @ CompareViewNodePathsAndParams )

    Application . AddOnUserInputHandler ( @ UserInputHandler )
    LazarusIDE . AddHandlerOnIDEClose ( @ CloseIDEHandler )

procedure TCodeExplorerView . CodeExplorerViewDestroy ( Sender : TObject ):
    //debugln('TCodeExplorerView.CodeExplorerViewDestroy');
    fLastCodeTool := nil
    FreeAndNil ( fNodesWithPath )
    FreeAndNil ( fCodeSortedForStartPos )
    if CodeExplorerView = Self then:
        CodeExplorerView := nil

procedure TCodeExplorerView . CodeFilterEditChange ( Sender : TObject ):
    CodeFilterChanged

procedure TCodeExplorerView . CodeTreeviewMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        Node : TTreeNode
    if Button = mbMiddle then:
        Node := CodeTreeview . GetNodeAt ( X , Y )
        if Node <> nil then:
            Node . Selected := true
            JumpToSelection ( true )

procedure TCodeExplorerView . DirectivesFilterEditChange ( Sender : TObject ):
    DirectivesFilterChanged

procedure TCodeExplorerView . DirRefreshSpeedButtonClick ( Sender : TObject ):
    FLastDirectivesChangeStep := CTInvalidChangeStamp
    RefreshDirectives ( true )

procedure TCodeExplorerView . FilterEditButtonClick ( Sender : TObject ):
    ( Sender as TEditButton ) . Text := ''
    IdleTimer1Timer ( nil )
    // immediately reset filter

procedure TCodeExplorerView . FilterEditEnter ( Sender : TObject ):
    ( Sender as TEditButton ) . SelectAll

procedure TCodeExplorerView . FormActivate ( Sender : TObject ):
    //DebugLn(['TCodeExplorerView.FormActivate!']);
    FCodeCmd1 := IDECommandList . FindIDECommand ( ecFindDeclaration )
    FCodeCmd2 := IDECommandList . FindIDECommand ( ecFindProcedureDefinition )
    FCodeCmd3 := IDECommandList . FindIDECommand ( ecFindProcedureMethod )

procedure TCodeExplorerView . IdleTimer1Timer ( Sender : TObject ):
    if not ( cevCheckOnIdle in FFlags ) then:
        exit
    if ( Screen . ActiveCustomForm <> nil ) and ( fsModal in Screen . ActiveCustomForm . FormState ) then:
        // do not update while a modal form is shown, except for clear
        if SourceEditorManagerIntf = nil then:
            exit
        if SourceEditorManagerIntf . SourceEditorCount = 0 then:
            Exclude ( FFlags , cevCheckOnIdle )
            FLastCodeValid := false
            ClearCodeTreeView
            FDirectivesFilename := ''
            ClearDirectivesTreeView
        exit
    if not IsVisible then:
        exit
    Exclude ( FFlags , cevCheckOnIdle )
    case CurrentPage of:
        cepNone:;
        cepCode:
            if ( CurrentPage <> cepCode ) or CodeTreeview . Focused then:
                exit
        cepDirectives:
            if ( CurrentPage <> cepDirectives ) or DirectivesTreeView . Focused then:
                exit
    Refresh ( true )

procedure TCodeExplorerView . JumpToMenuItemClick ( Sender : TObject ):
    JumpToSelection ( false )

procedure TCodeExplorerView . JumpToImplementationMenuItemClick ( Sender : TObject ):
    JumpToSelection ( true )

procedure TCodeExplorerView . CloseIDEHandler ( Sender : TObject ):
    CodeExplorerOptions . Save

procedure TCodeExplorerView . ShowSrcEditPosMenuItemClick ( Sender : TObject ):
    SelectSourceEditorNode

procedure TCodeExplorerView . MainNotebookPageChanged ( Sender : TObject ):
    if MainNotebook . ActivePage = DirectivesPage then:
        CodeExplorerOptions . Page := cepDirectives
    else:
        CodeExplorerOptions . Page := cepCode
    Refresh ( true )

procedure TCodeExplorerView . CodeModeSpeedButtonClick ( Sender : TObject ):
    // Let's Invert Mode of Exibition
    if Mode = cemCategory then:
        SetMode ( cemSource )
    else:
        SetMode ( cemCategory )

procedure TCodeExplorerView . CodeRefreshSpeedButtonClick ( Sender : TObject ):
    FLastCodeChangeStep := CTInvalidChangeStamp
    RefreshCode ( true )

procedure TCodeExplorerView . OptionsSpeedButtonClick ( Sender : TObject ):
    if Assigned ( FOnShowOptions ) then:
        OnShowOptions ( Self )
        Refresh ( True )

procedure TCodeExplorerView . RefreshMenuItemClick ( Sender : TObject ):
    FLastCodeChangeStep := CTInvalidChangeStamp
    FLastDirectivesChangeStep := CTInvalidChangeStamp
    Refresh ( true )

procedure TCodeExplorerView . RenameMenuItemClick ( Sender : TObject ):
    if not JumpToSelection then:
        IDEMessageDialog ( lisCCOErrorCaption , lisTreeNeedsRefresh , mtError , [ mbOk ] )
        Refresh ( true )
        exit
    ExecuteIDECommand ( SourceEditorManagerIntf . ActiveSourceWindow , ecRenameIdentifier )

procedure TCodeExplorerView . TreePopupmenuPopup ( Sender : TObject ):
    var
        CurTreeView : TCustomTreeView
        CurItem : TTreeNode
        CanRename : boolean
        CurNode : TViewNodeData
        HasImplementation : Boolean
    CanRename := false
    HasImplementation := false
    CurTreeView := GetCurrentTreeView
    if CurTreeView <> nil then:
        if tvoAllowMultiselect in CurTreeView . Options then:
            CurItem := CurTreeView . GetFirstMultiSelected
        else:
            CurItem := CurTreeView . Selected
        if CurItem <> nil then:
            CurNode := TViewNodeData ( CurItem . Data )
            if CurNode . StartPos > 0 then:
                case CurrentPage of:
                    cepCode:
                        if ( CurNode . Desc in AllIdentifierDefinitions + [ ctnProcedure , ctnProperty ] ) and ( CurItem . GetNextMultiSelected = nil ) then:
                            CanRename := true
                    cepDirectives:;
            if ( CurNode . ImplementationNode <> nil ) and ( CurNode . ImplementationNode . StartPos > 0 ) then:
                HasImplementation := true
    CERenameIDEMenuCommand . Visible := CanRename
    CEJumpToImplementationIDEMenuCommand . Visible := HasImplementation
    //DebugLn(['TCodeExplorerView.TreePopupmenuPopup ',CERenameIDEMenuCommand.Visible]);

procedure TCodeExplorerView . TreeviewDblClick ( Sender : TObject ):
    JumpToSelection

procedure TCodeExplorerView . TreeviewDeletion ( Sender : TObject ; Node : TTreeNode ):
    if Node . Data <> nil then:
        TObject ( Node . Data ) . Free

procedure TCodeExplorerView . TreeviewKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if ( Key = VK_RETURN ) and ( Shift = [ ] ) or ( ( Key = FCodeCmd1 . ShortcutA . Key1 ) and ( Shift = FCodeCmd1 . ShortcutA . Shift1 ) ) or ( ( Key = FCodeCmd1 . ShortcutB . Key1 ) and ( Shift = FCodeCmd1 . ShortcutB . Shift1 ) ) or ( ( Key = FCodeCmd2 . ShortcutA . Key1 ) and ( Shift = FCodeCmd2 . ShortcutA . Shift1 ) ) or ( ( Key = FCodeCmd2 . ShortcutB . Key1 ) and ( Shift = FCodeCmd2 . ShortcutB . Shift1 ) ) or ( ( Key = FCodeCmd3 . ShortcutA . Key1 ) and ( Shift = FCodeCmd3 . ShortcutA . Shift1 ) ) or ( ( Key = FCodeCmd3 . ShortcutB . Key1 ) and ( Shift = FCodeCmd3 . ShortcutB . Shift1 ) ) then:
        JumpToSelection
        Key := 0

procedure TCodeExplorerView . UserInputHandler ( Sender : TObject ; var Msg : TLMessage ):
    if CodeExplorerOptions . Refresh = cerOnIdle then:
        CheckOnIdle

type
    TSpeedButtonFriend = class ( TSpeedButton )

procedure TCodeExplorerView . AssignAllImages:
    IDEImages . AssignImage ( CodeRefreshSpeedButton , 'laz_refresh' )
    IDEImages . AssignImage ( CodeOptionsSpeedButton , 'menu_environment_options' )
    IDEImages . AssignImage ( DirRefreshSpeedButton , 'laz_refresh' )
    IDEImages . AssignImage ( DirOptionsSpeedButton , 'menu_environment_options' )

    CodeTreeview . Images := IDEImages . Images_16
    ImgIDDefault := IDEImages . GetImageIndex ( 'ce_default' )
    ImgIDProgram := IDEImages . GetImageIndex ( 'ce_program' )
    ImgIDUnit := IDEImages . GetImageIndex ( 'cc_unit' )
    ImgIDInterface := IDEImages . GetImageIndex ( 'ce_interface' )
    ImgIDImplementation := IDEImages . GetImageIndex ( 'ce_implementation' )
    ImgIDInitialization := IDEImages . GetImageIndex ( 'ce_initialization' )
    ImgIDFinalization := IDEImages . GetImageIndex ( 'ce_finalization' )
    ImgIDType := IDEImages . GetImageIndex ( 'cc_type' )
    ImgIDVariable := IDEImages . GetImageIndex ( 'cc_variable' )
    ImgIDConst := IDEImages . GetImageIndex ( 'cc_constant' )
    ImgIDClass := IDEImages . GetImageIndex ( 'cc_class' )
    ImgIDClassInterface := IDEImages . GetImageIndex ( 'ce_classinterface' )
    ImgIDHelper := IDEImages . GetImageIndex ( 'ce_helper' )
    ImgIDRecord := IDEImages . GetImageIndex ( 'cc_record' )
    ImgIDEnum := IDEImages . GetImageIndex ( 'cc_enum' )
    ImgIDProcedure := IDEImages . GetImageIndex ( 'cc_procedure' )
    ImgIDFunction := IDEImages . GetImageIndex ( 'cc_function' )
    ImgIDConstructor := IDEImages . GetImageIndex ( 'cc_constructor' )
    ImgIDDestructor := IDEImages . GetImageIndex ( 'cc_destructor' )
    ImgIDLabel := IDEImages . GetImageIndex ( 'cc_label' )
    ImgIDOperator := IDEImages . GetImageIndex ( 'cc_operator' )
    ImgIDProperty := IDEImages . GetImageIndex ( 'cc_property' )
    ImgIDPropertyReadOnly := IDEImages . GetImageIndex ( 'cc_property_ro' )
    // sections
    ImgIDSection := IDEImages . GetImageIndex ( 'ce_section' )
    ImgIDHint := IDEImages . GetImageIndex ( 'state_hint' )

    TSpeedButtonFriend ( CodeFilterEdit . Button ) . ButtonGlyph . LCLGlyphName := ResBtnListFilter
    TSpeedButtonFriend ( DirectivesFilterEdit . Button ) . ButtonGlyph . LCLGlyphName := ResBtnListFilter

function TCodeExplorerView . GetCodeNodeDescription ( ACodeTool : TCodeTool ; CodeNode : TCodeTreeNode ) : string:
    var
        ClassIdentNode , HelperForNode , InhNode : TCodeTreeNode
    Result := '?'
    try:
        case CodeNode . Desc of:
            ctnUnit , ctnProgram , ctnLibrary , ctnPackage:
                Result := CodeNode . DescAsString + ' ' + ACodeTool . ExtractSourceName
            ctnTypeSection:
                Result := 'Type'
            ctnVarSection:
                Result := 'Var'
            ctnConstSection:
                Result := 'Const'
            ctnLabelSection:
                Result := 'Label'
            ctnResStrSection:
                Result := 'Resourcestring'
            ctnVarDefinition , ctnConstDefinition , ctnEnumIdentifier , ctnLabel:
                Result := ACodeTool . ExtractIdentifier ( CodeNode . StartPos )
            ctnUseUnit:
                Result := ACodeTool . ExtractDottedIdentifier ( CodeNode . StartPos )
            ctnTypeDefinition:
                Result := ACodeTool . ExtractIdentifier ( CodeNode . StartPos )
                ClassIdentNode := CodeNode . FirstChild
                if Assigned ( ClassIdentNode ) then:
                    if ClassIdentNode . Desc in [ ctnClassHelper , ctnRecordHelper , ctnTypeHelper ] then:
                        HelperForNode := ACodeTool . FindHelperForNode ( ClassIdentNode )
                    else:
                        HelperForNode := nil
                    InhNode := ACodeTool . FindInheritanceNode ( ClassIdentNode )
                    if InhNode <> nil then:
                        Result := Result + ACodeTool . ExtractNode ( InhNode , [ ] )
                    if HelperForNode <> nil then:
                        Result := Result + ' ' + ACodeTool . ExtractNode ( HelperForNode , [ ] )
            ctnGenericType:
                Result := ACodeTool . ExtractDefinitionName ( CodeNode )
            ctnClass , ctnObject , ctnObjCClass , ctnObjCCategory , ctnObjCProtocol , ctnClassInterface , ctnCPPClass:
                Result := '(' + ACodeTool . ExtractClassInheritance ( CodeNode , [ ] ) + ')'
            ctnProcedure:
                // phpWithStart is no needed because there are icons
                Result := ACodeTool . ExtractProcHead ( CodeNode , [ phpWithVarModifiers , phpWithParameterNames , phpWithDefaultValues , phpWithResultType , phpWithOfObject ] )
            ctnProcedureHead:
                Result := 'Procedure Header'
            ctnProperty:
                Result := ACodeTool . ExtractPropName ( CodeNode , false )
            // property keyword is not needed because there are icons
            ctnInterface:
                Result := 'Interface'
            ctnBeginBlock:
                Result := 'Begin block'
            ctnAsmBlock:
                Result := 'Asm block'
            else:
                Result := CodeNode . DescAsString
    except:
        on E : ECodeToolError do Result := ''
    // ignore syntax errors

function TCodeExplorerView . GetDirectiveNodeDescription ( ADirectivesTool : TDirectivesTool ; Node : TCodeTreeNode ) : string:
    Result := ADirectivesTool . GetDirective ( Node )

function TCodeExplorerView . GetCodeFilter : string:
    Result := CodeFilterEdit . Text

procedure TCodeExplorerView . ClearCodeTreeView:
    var
        f : TCEObserverCategory
        c : TCodeExplorerCategory
    for c := low ( TCodeExplorerCategory ) to high ( TCodeExplorerCategory ) do:
        fCategoryNodes [ c ] := nil
    fObserverNode := nil
    for f := low ( TCEObserverCategory ) to high ( TCEObserverCategory ) do:
        fObserverCatNodes [ f ] := nil
    fSurroundingNode := nil
    CodeTreeview . Items . Clear

procedure TCodeExplorerView . ClearDirectivesTreeView:
    DirectivesTreeView . Items . Clear

function TCodeExplorerView . GetCurrentPage : TCodeExplorerPage:
    if MainNotebook . ActivePage = CodePage then:
        Result := cepCode
    else if MainNotebook . ActivePage = DirectivesPage then:
        Result := cepDirectives
    else:
        Result := cepNone

function TCodeExplorerView . GetDirectivesFilter : string:
    Result := DirectivesFilterEdit . Text

function TCodeExplorerView . GetCodeNodeImage ( Tool : TFindDeclarationTool ; CodeNode : TCodeTreeNode ) : integer:
    case CodeNode . Desc of:
        ctnProgram , ctnLibrary , ctnPackage:
            Result := ImgIDProgram
        ctnUnit:
            Result := ImgIDUnit
        ctnInterface:
            Result := ImgIDInterface
        ctnImplementation:
            Result := ImgIDImplementation
        ctnInitialization:
            Result := ImgIDInitialization
        ctnFinalization:
            Result := ImgIDFinalization
        ctnTypeSection:
            Result := ImgIDSection
        ctnTypeDefinition:
            if ( CodeNode . FirstChild <> nil ) then:
                case CodeNode . FirstChild . Desc of:
                    ctnClassInterface , ctnDispinterface , ctnObjCProtocol:
                        Result := ImgIDClassInterface
                    ctnClass , ctnObjCClass , ctnObjCCategory , ctnCPPClass:
                        Result := ImgIDClass
                    ctnObject , ctnRecordType:
                        Result := ImgIDRecord
                    ctnEnumerationType , ctnEnumIdentifier:
                        Result := ImgIDEnum
                    ctnClassHelper , ctnRecordHelper , ctnTypeHelper:
                        Result := ImgIDHelper
                    else:
                        Result := ImgIDType
            else:
                Result := ImgIDType
        ctnVarSection:
            Result := ImgIDSection
        ctnVarDefinition:
            Result := ImgIDVariable
        ctnConstSection , ctnResStrSection:
            Result := ImgIDSection
        ctnConstDefinition:
            Result := ImgIDConst
        ctnClassInterface , ctnDispinterface , ctnObjCProtocol:
            Result := ImgIDClassInterface
        ctnClass , ctnObject , ctnObjCClass , ctnObjCCategory , ctnCPPClass:
            Result := ImgIDClass
        ctnRecordType:
            Result := ImgIDRecord
        ctnEnumerationType , ctnEnumIdentifier:
            Result := ImgIDEnum
        ctnClassHelper , ctnRecordHelper , ctnTypeHelper:
            Result := ImgIDHelper
        ctnProcedure:
            if Tool . NodeIsConstructor ( CodeNode ) then:
                Result := ImgIDConstructor
            else if Tool . NodeIsDestructor ( CodeNode ) then:
                Result := ImgIDDestructor
            else if Tool . NodeIsFunction ( CodeNode ) then:
                Result := ImgIDFunction
            else if Tool . NodeIsOperator ( CodeNode ) then:
                Result := ImgIDOperator
            else:
                Result := ImgIDProcedure
        ctnProperty:
            Result := ImgIDProperty
        ctnUsesSection:
            Result := ImgIDSection
        ctnUseUnit:
            Result := ImgIDUnit
        ctnLabelSection:
            Result := ImgIDSection
        ctnLabel:
            Result := ImgIDLabel
        else:
            Result := ImgIDDefault

function TCodeExplorerView . GetDirectiveNodeImage ( CodeNode : TCodeTreeNode ) : integer:
    case CodeNode . SubDesc of:
        cdnsInclude:
            Result := ImgIDSection
        else:
            case CodeNode . Desc of:
                cdnIf:
                    Result := ImgIDSection
                cdnElseIf:
                    Result := ImgIDSection
                cdnElse:
                    Result := ImgIDSection
                cdnEnd:
                    Result := ImgIDSection
                cdnDefine:
                    Result := ImgIDConst
                else:
                    Result := ImgIDDefault

procedure TCodeExplorerView . CreateIdentifierNodes ( ACodeTool : TCodeTool ; CodeNode : TCodeTreeNode ; ParentViewNode : TTreeNode ):
    var
        NodeData : TViewNodeData
        NodeText : String
        ViewNode , CurParentViewNode , InFrontViewNode : TTreeNode
        NodeImageIndex : Integer
        ShowNode : Boolean
        ShowChilds : Boolean
        Category : TCodeExplorerCategory
    InFrontViewNode := nil
    while CodeNode <> nil do:
        ShowNode := true
        ShowChilds := true
        CurParentViewNode := ParentViewNode

        // don't show statements
        if ( CodeNode . Desc in AllPascalStatements + [ ctnParameterList ] - [ ctnInitialization , ctnFinalization ] ) then:
            ShowNode := false
            ShowChilds := false
        // don't show parameter lists
        if ( CodeNode . Desc in [ ctnProcedureHead ] ) then:
            ShowNode := false
            ShowChilds := false
        // don't show forward class definitions
        if ( CodeNode . Desc = ctnTypeDefinition ) and ( CodeNode . FirstChild <> nil ) and ( CodeNode . FirstChild . Desc in AllClasses ) and ( ( CodeNode . FirstChild . SubDesc and ctnsForwardDeclaration ) > 0 ) then:
            ShowNode := false
            ShowChilds := false
        // don't show class node (the type node is already shown)
        if ( CodeNode . Desc in AllClasses ) then:
            ShowNode := false

        //don't show child nodes of ctnUseUnit
        if ( CodeNode . Desc = ctnUseUnit ) then:
            ShowChilds := false

        // don't show subs
        if CodeNode . Desc in [ ctnConstant , ctnIdentifier , ctnRangedArrayType , ctnOpenArrayType , ctnOfConstType , ctnRangeType , ctnTypeType , ctnFileType , ctnVariantType , ctnSetType , ctnProcedureType ] then:
            ShowNode := false
            ShowChilds := false

        // show enums, but not the brackets
        if CodeNode . Desc = ctnEnumerationType then:
            ShowNode := false

        // don't show end node and class modification nodes
        if CodeNode . Desc in [ ctnEndPoint , ctnClassInheritance , ctnHelperFor , ctnClassAbstract , ctnClassExternal , ctnClassSealed ] then:
            ShowNode := false

        // don't show class visibility section nodes
        if ( CodeNode . Desc in AllClassSections ) then:
            ShowNode := false

        if Mode = cemCategory then:
            // don't show method bodies
            if ( CodeNode . Desc = ctnProcedure ) and ( ACodeTool . NodeIsMethodBody ( CodeNode ) ) then:
                ShowNode := false
                ShowChilds := false

            // don't show single hint modifiers
            if ( CodeNode . Desc = ctnHintModifier ) and ( CurParentViewNode = nil ) then:
                ShowNode := false
                ShowChilds := false

            // category mode: put nodes in categories
            Category := cecNone
            if ShowNode and ( ( CodeNode . Parent = nil ) or ( CodeNode . Parent . Desc in AllCodeSections ) or ( CodeNode . Parent . Parent = nil ) or ( CodeNode . Parent . Parent . Desc in AllCodeSections ) ) then:
                // top level definition
                case CodeNode . Desc of:
                    ctnUseUnit:
                        Category := cecUses
                    ctnTypeDefinition , ctnGenericType:
                        Category := cecTypes
                    ctnVarDefinition:
                        Category := cecVariables
                    ctnConstDefinition , ctnEnumIdentifier:
                        Category := cecConstants
                    ctnProcedure:
                        Category := cecProcedures
                    ctnProperty:
                        Category := cecProperties
                if Category <> cecNone then:
                    ShowNode := Category in CodeExplorerOptions . Categories
                    if ShowNode then:
                        if fCategoryNodes [ Category ] = nil then:
                            // create treenode for new category
                            NodeData := TViewNodeData . Create ( CodeNode . Parent )
                            NodeText := CodeExplorerLocalizedString ( Category )
                            NodeImageIndex := GetCodeNodeImage ( ACodeTool , CodeNode . Parent )
                            fCategoryNodes [ Category ] := CodeTreeview . Items . AddChildObject ( nil , NodeText , NodeData )
                            fCategoryNodes [ Category ] . ImageIndex := NodeImageIndex
                            fCategoryNodes [ Category ] . SelectedIndex := NodeImageIndex
                        if ( CurParentViewNode = nil ) then:
                            CurParentViewNode := fCategoryNodes [ Category ]
                        InFrontViewNode := nil
                else:
                    ShowNode := false
            else:
                // not a top level node
            //DebugLn(['TCodeExplorerView.CreateIdentifierNodes ',CodeNode.DescAsString,' ShowNode=',ShowNode,' ShowChilds=',ShowChilds]);

        if ShowNode then:
            // add a node to the TTreeView
            NodeData := TViewNodeData . Create ( CodeNode )
            CreateNodePath ( ACodeTool , NodeData )
            NodeText := GetCodeNodeDescription ( ACodeTool , CodeNode )
            NodeImageIndex := GetCodeNodeImage ( ACodeTool , CodeNode )
            //if NodeText='TCodeExplorerView' then
            //  debugln(['TCodeExplorerView.CreateIdentifierNodes CodeNode=',CodeNode.DescAsString,' NodeText="',NodeText,'" Category=',dbgs(Category),' InFrontViewNode=',InFrontViewNode<>nil,' CurParentViewNode=',CurParentViewNode<>nil]);
            if InFrontViewNode <> nil then:
                ViewNode := CodeTreeview . Items . InsertObjectBehind ( InFrontViewNode , NodeText , NodeData )
            else if CurParentViewNode <> nil then:
                ViewNode := CodeTreeview . Items . AddChildObject ( CurParentViewNode , NodeText , NodeData )
            else:
                ViewNode := CodeTreeview . Items . AddObject ( nil , NodeText , NodeData )
            ViewNode . ImageIndex := NodeImageIndex
            ViewNode . SelectedIndex := NodeImageIndex
            InFrontViewNode := ViewNode
        else:
            // do not add a node to the TTreeView
            ViewNode := CurParentViewNode
            AddImplementationNode ( ACodeTool , CodeNode )
        if ShowChilds then:
            CreateIdentifierNodes ( ACodeTool , CodeNode . FirstChild , ViewNode )
        CodeNode := CodeNode . NextBrother

procedure TCodeExplorerView . CreateDirectiveNodes ( ADirectivesTool : TDirectivesTool ; CodeNode : TCodeTreeNode ; ParentViewNode : TTreeNode ):
    var
        NodeData : TViewNodeData
        NodeText : String
        ViewNode , InFrontViewNode : TTreeNode
        NodeImageIndex : Integer
        ShowNode : Boolean
        ShowChilds : Boolean
    InFrontViewNode := nil
    while CodeNode <> nil do:
        ShowNode := true
        ShowChilds := true

        // do not show root node
        if CodeNode . Desc = cdnRoot then:
            ShowNode := false

        ViewNode := ParentViewNode
        if ShowNode then:
            NodeData := TViewNodeData . Create ( CodeNode , false )
            NodeText := GetDirectiveNodeDescription ( ADirectivesTool , CodeNode )
            NodeImageIndex := GetDirectiveNodeImage ( CodeNode )
            if InFrontViewNode <> nil then:
                ViewNode := DirectivesTreeView . Items . InsertObjectBehind ( InFrontViewNode , NodeText , NodeData )
            else if ParentViewNode <> nil then:
                ViewNode := DirectivesTreeView . Items . AddChildObject ( ParentViewNode , NodeText , NodeData )
            else:
                ViewNode := DirectivesTreeView . Items . AddObject ( nil , NodeText , NodeData )
            ViewNode . ImageIndex := NodeImageIndex
            ViewNode . SelectedIndex := NodeImageIndex
            InFrontViewNode := ViewNode
        if ShowChilds then:
            CreateDirectiveNodes ( ADirectivesTool , CodeNode . FirstChild , ViewNode )
        CodeNode := CodeNode . NextBrother

procedure TCodeExplorerView . CreateObservations ( Tool : TCodeTool ):

    function AddCodeNode ( f : TCEObserverCategory ; CodeNode : TCodeTreeNode ) : TTreeNode:
        var
            Data : TViewNodeData
            ObsTVNode : TTreeNode
            NodeText : String
            NodeImageIndCex : LongInt
        ObsTVNode := CreateObserverNode ( Tool , f )
        if ObsTVNode . Count >= CodeObserverMaxNodes then:
            fObserverCatOverflow [ f ] := true
            exit ( nil )
        Data := TViewNodeData . Create ( CodeNode )
        NodeText := GetCodeNodeDescription ( Tool , CodeNode )
        NodeImageIndCex := GetCodeNodeImage ( Tool , CodeNode )
        Result := CodeTreeview . Items . AddChild ( ObsTVNode , NodeText )
        Result . Data := Data
        Result . Text := NodeText
        Result . ImageIndex := NodeImageIndCex
        Result . SelectedIndex := NodeImageIndCex

    function IsHiddenClassSection ( SectionNode : TCodeTreeNode ) : boolean:
        // the first visibility section of a class/object/record has no keyword
        Result := ( SectionNode <> nil ) and ( SectionNode . Desc in AllClassBaseSections ) and ( ( SectionNode . PriorBrother = nil ) or ( not ( SectionNode . PriorBrother . Desc in AllClassBaseSections ) ) )

    procedure CheckUnsortedClassMembers ( ParentCodeNode : TCodeTreeNode ):
        var
            LastNode : TCodeTreeNode
            LastIdentifier : string

        function NodeSorted ( CodeNode : TCodeTreeNode ) : boolean:
            var
                p : PChar
                Identifier : String
            Result := true
            //and (not CodeToolBoss.SourceChangeCache.BeautifyCodeOptions.MixMethodsAndProperties)
            if ( LastNode <> nil ) and ( CodeNode . Desc <> LastNode . Desc ) then:
                // sort variables then methods and properties
                if ( LastNode . Desc in [ ctnProperty , ctnProcedure ] ) and not ( CodeNode . Desc in [ ctnProperty , ctnProcedure ] ) then:
                    Result := false
                if ( LastNode . Desc in [ ctnProperty ] ) and ( CodeNode . Desc in [ ctnProcedure ] ) and ( not CodeToolBoss . SourceChangeCache . BeautifyCodeOptions . MixMethodsAndProperties ) then:
                    Result := false
            p := Tool . GetNodeIdentifier ( CodeNode )
            if p <> nil then:
                Identifier := GetIdentifier ( p )
            else:
                Identifier := ''
            if Result and ( LastIdentifier <> '' ) and ( Identifier <> '' ) and ( CodeNode . Desc = LastNode . Desc ) then:
                // compare identifiers
                if CompareIdentifiers ( PChar ( Identifier ) , PChar ( LastIdentifier ) ) > 0 then:
                    Result := false
            if not Result then:
                AddCodeNode ( cefcUnsortedClassMembers , CodeNode )
            LastNode := CodeNode
            LastIdentifier := Identifier

        var
            CodeNode : TCodeTreeNode
        CodeNode := ParentCodeNode . FirstChild
        LastNode := nil
        while CodeNode <> nil do:
            if CodeNode . Desc in AllIdentifierDefinitions then:
                if not NodeSorted ( CodeNode ) then:
                    exit
                // skip all variables in a group (e.g. Next,Prev:TNode)
                while CodeNode . FirstChild = nil do:
                    CodeNode := CodeNode . NextBrother
                    if CodeNode = nil then:
                        exit
            else if CodeNode . Desc in [ ctnProperty , ctnProcedure ] then:
                if not NodeSorted ( CodeNode ) then:
                    exit
            CodeNode := CodeNode . NextBrother

    var
        CodeNode : TCodeTreeNode
        LineCnt : LongInt
        i : integer
        f : TCEObserverCategory
        ObserverCats : TCEObserverCategories
        ProcNode : TCodeTreeNode
        ObsState : TCodeObserverStatementState
        TVNode : TTreeNode
    CodeNode := Tool . Tree . Root
    ObserverCats := CodeExplorerOptions . ObserverCategories
    ObsState := TCodeObserverStatementState . Create
    try:
        while CodeNode <> nil do:
            case CodeNode . Desc of:

                ctnBeginBlock:
                    if ( cefcLongProcs in ObserverCats ) and ( CodeNode . Parent . Desc = ctnProcedure ) then:
                        LineCnt := LineEndCount ( Tool . Src , CodeNode . StartPos , CodeNode . EndPos , i )
                        if LineCnt >= CodeExplorerOptions . LongProcLineCount then:
                            ProcNode := CodeNode . Parent
                            TVNode := AddCodeNode ( cefcLongProcs , ProcNode )
                            if Assigned ( TVNode ) then:
                                TVNode . Text := TVNode . Text + ' [' + IntToStr ( LineCnt ) + ']'
                    if ( cefcEmptyProcs in ObserverCats ) and ( CodeNode . Parent . Desc = ctnProcedure ) then:
                        Tool . MoveCursorToCleanPos ( CodeNode . StartPos )
                        Tool . ReadNextAtom
                        // read begin
                        Tool . ReadNextAtom
                        if Tool . CurPos . Flag = cafEnd then:
                            // no code, maybe comments and directives (hidden code)
                            ProcNode := CodeNode . Parent
                            AddCodeNode ( cefcEmptyProcs , ProcNode )
                    if not CodeNode . HasParentOfType ( ctnBeginBlock ) then:
                        CreateObserverNodesForStatement ( Tool , CodeNode , CodeNode . StartPos , CodeNode . EndPos , ObsState )
                    if ( cefcEmptyBlocks in ObserverCats ) and CodeIsOnlySpace ( Tool . Src , CodeNode . StartPos + length ( 'begin' ) , CodeNode . EndPos - length ( 'end' ) - 1 ) then:
                        AddCodeNode ( cefcEmptyBlocks , CodeNode )

                ctnAsmBlock:
                    if ( cefcEmptyBlocks in ObserverCats ) and CodeIsOnlySpace ( Tool . Src , CodeNode . StartPos + length ( 'asm' ) , CodeNode . EndPos - length ( 'end' ) - 1 ) then:
                        AddCodeNode ( cefcEmptyBlocks , CodeNode )

                ctnProcedure:
                    if ( cefcNestedProcs in ObserverCats ) then:
                        i := 0
                        ProcNode := CodeNode . FirstChild
                        while ProcNode <> nil do:
                            if ProcNode . Desc = ctnProcedure then:
                                inc ( i )
                            ProcNode := ProcNode . NextBrother
                        if i >= CodeExplorerOptions . NestedProcCount then:
                            AddCodeNode ( cefcNestedProcs , CodeNode )

                ctnParameterList:
                    if ( cefcLongParamLists in ObserverCats ) and ( CodeNode . HasParentOfType ( ctnInterface ) ) and ( CodeNode . ChildCount > CodeExplorerOptions . LongParamListCount ) then:
                        if ( CodeNode . Parent . Desc = ctnProcedureHead ) and ( CodeNode . Parent . Parent . Desc = ctnProcedure ) then:
                            ProcNode := CodeNode . Parent . Parent
                            AddCodeNode ( cefcLongParamLists , ProcNode )

                ctnProperty:
                    if ( cefcPublishedPropWithoutDefault in ObserverCats ) and ( CodeNode . Parent . Desc = ctnClassPublished ) then:
                        if ( not Tool . PropertyHasSpecifier ( CodeNode , 'DEFAULT' , false ) ) and ( Tool . PropertyHasSpecifier ( CodeNode , 'READ' , false ) ) and ( Tool . PropertyHasSpecifier ( CodeNode , 'WRITE' , false ) ) then:
                            AddCodeNode ( cefcPublishedPropWithoutDefault , CodeNode )

                ctnClassClassVar .. ctnClassPublished:
                    if ( cefcUnsortedClassVisibility in ObserverCats ) and ( CodeNode . PriorBrother <> nil ) and ( CodeNode . PriorBrother . Desc in AllClassBaseSections ) and ( CodeNode . PriorBrother . Desc > CodeNode . Desc ) then:
                        if IsHiddenClassSection ( CodeNode . PriorBrother ) and ( ( CodeNode . PriorBrother . Desc = ctnClassPublished ) or ( CodeNode . PriorBrother . FirstChild = nil ) ) then:
                            // the hidden first section is either published or empty
                        else:
                            // the prior section was more visible
                            AddCodeNode ( cefcUnsortedClassVisibility , CodeNode )
                    if ( cefcUnsortedClassMembers in ObserverCats ) then:
                        CheckUnsortedClassMembers ( CodeNode )
                    if ( cefcEmptyClassSections in ObserverCats ) and ( CodeNode . FirstChild = nil ) then:
                        if IsHiddenClassSection ( CodeNode ) then:
                            // the hidden first section can be empty
                        else:
                            // empty class section
                            AddCodeNode ( cefcEmptyClassSections , CodeNode )

            CodeNode := CodeNode . Next

        if cefcToDos in ObserverCats then:
            FindObserverTodos ( Tool )
    finally:
        ObsState . Free

    // add numbers
    for f := low ( TCEObserverCategory ) to high ( TCEObserverCategory ) do:
        if fObserverCatNodes [ f ] = nil then:
            continue
        if fObserverCatOverflow [ f ] then:
            fObserverCatNodes [ f ] . Text := fObserverCatNodes [ f ] . Text + ' (' + IntToStr ( fObserverCatNodes [ f ] . Count ) + '+)'
        else:
            fObserverCatNodes [ f ] . Text := fObserverCatNodes [ f ] . Text + ' (' + IntToStr ( fObserverCatNodes [ f ] . Count ) + ')'

function TCodeExplorerView . CreateObserverNode ( Tool : TCodeTool ; f : TCEObserverCategory ) : TTreeNode:
    var
        Data : TViewNodeData
    if fObserverCatNodes [ f ] = nil then:
        if fObserverNode = nil then:
            fObserverNode := CodeTreeview . Items . Add ( nil , lisCodeObserver )
            Data := TViewNodeData . Create ( Tool . Tree . Root )
            Data . Desc := ctnNone
            Data . StartPos := Tool . SrcLen
            fObserverNode . Data := Data
            fObserverNode . ImageIndex := ImgIDSection
            fObserverNode . SelectedIndex := ImgIDSection
        fObserverCatNodes [ f ] := CodeTreeview . Items . AddChild ( fObserverNode , CodeExplorerLocalizedString ( f ) )
        Data := TViewNodeData . Create ( Tool . Tree . Root )
        Data . Desc := ctnNone
        Data . StartPos := Tool . SrcLen
        fObserverCatNodes [ f ] . Data := Data
        fObserverCatNodes [ f ] . ImageIndex := ImgIDHint
        fObserverCatNodes [ f ] . SelectedIndex := ImgIDHint
    Result := fObserverCatNodes [ f ]

procedure TCodeExplorerView . CreateObserverNodesForStatement ( Tool : TCodeTool ; CodeNode : TCodeTreeNode ; StartPos , EndPos : integer ; ObserverState : TCodeObserverStatementState ):
    var
        Data : TViewNodeData
        ObsTVNode : TTreeNode
        NodeText : String
        NodeImageIndex : LongInt
        TVNode : TTreeNode
        ProcNode : TCodeTreeNode
        OldPos : LongInt
        CurAtom , Last1Atom , Last2Atom : TCommonAtomFlag
        FuncName : string
        Atom : TAtomPosition
        c1 : Char
        Typ : TCodeObsStackItemType
        CheckWrongIndentation : boolean
        FindUnnamedConstants : boolean

    procedure CheckSubStatement ( CanBeEqual : boolean ):
        var
            StatementStartPos : Integer
            LastIndent : LongInt
            Indent : LongInt
            NeedUndo : Boolean
            LastPos : LongInt
        //DebugLn(['CheckSubStatement START=',Tool.GetAtom,' ',CheckWrongIndentation,' ',ObserverState.StatementStartPos,' ',dbgstr(copy(Tool.Src,ObserverState.StatementStartPos,15))]);
        if not CheckWrongIndentation then:
            exit
        StatementStartPos := ObserverState . StatementStartPos
        if StatementStartPos < 1 then:
            exit
        LastPos := Tool . CurPos . StartPos
        Tool . ReadNextAtom
        if PositionsInSameLine ( Tool . Src , LastPos , Tool . CurPos . StartPos ) then:
            exit
        NeedUndo := true
        //DebugLn(['CheckSubStatement NEXT=',Tool.GetAtom,' NotSameLine=',not PositionsInSameLine(Tool.Src,StatementStartPos,Tool.CurPos.StartPos),' ',dbgstr(copy(Tool.Src,Tool.CurPos.StartPos,15))]);
        if ( Tool . CurPos . Flag <> cafNone ) and ( not PositionsInSameLine ( Tool . Src , StatementStartPos , Tool . CurPos . StartPos ) ) then:
            LastIndent := GetLineIndent ( Tool . Src , StatementStartPos )
            Indent := GetLineIndent ( Tool . Src , Tool . CurPos . StartPos )
            //DebugLn(['CheckSubStatement OTHER LINE ',Tool.GetAtom,' ',LastIndent,' ',Indent]);
            if ( Indent < LastIndent ) or ( ( Indent = LastIndent ) and ( not CanBeEqual ) and ( not Tool . UpAtomIs ( 'BEGIN' ) ) ) then:
                //DebugLn(['CheckSubStatement START=',CheckWrongIndentation,' ',ObserverState.StatementStartPos,' ',dbgstr(copy(Tool.Src,ObserverState.StatementStartPos,15))]);
                //DebugLn(['CheckSubStatement NEXT=',Tool.GetAtom,' NotSameLine=',not PositionsInSameLine(Tool.Src,StatementStartPos,Tool.CurPos.StartPos),' ',dbgstr(copy(Tool.Src,Tool.CurPos.StartPos,15))]);
                //DebugLn(['CheckSubStatement OTHER LINE LastIndent=',LastIndent,' Indent=',Indent]);
                // add wrong indentation
                ObsTVNode := CreateObserverNode ( Tool , cefcWrongIndentation )
                if ObsTVNode . Count >= CodeObserverMaxNodes then:
                    fObserverCatOverflow [ cefcWrongIndentation ] := true
                else:
                    Data := TViewNodeData . Create ( CodeNode )
                    Data . Desc := ctnConstant
                    Data . SubDesc := ctnsNone
                    Data . StartPos := Tool . CurPos . StartPos
                    Data . EndPos := Tool . CurPos . EndPos
                    NodeText := Tool . GetAtom
                    // add some context information
                    Tool . UndoReadNextAtom
                    NeedUndo := false
                    ProcNode := CodeNode
                    while ( ProcNode <> nil ) and ( ProcNode . Desc <> ctnProcedure ) do:
                        ProcNode := ProcNode . Parent
                    if ProcNode <> nil then:
                        OldPos := Tool . CurPos . EndPos
                        NodeText := Format ( lisCEIn , [ NodeText , Tool . ExtractProcName ( ProcNode , [ phpWithoutClassName ] ) ] )
                        Tool . MoveCursorToCleanPos ( OldPos )
                    NodeImageIndex := ImgIDConst
                    TVNode := CodeTreeview . Items . AddChild ( ObsTVNode , NodeText )
                    TVNode . Data := Data
                    TVNode . Text := NodeText
                    TVNode . ImageIndex := NodeImageIndex
                    TVNode . SelectedIndex := NodeImageIndex
        if NeedUndo then:
            Tool . UndoReadNextAtom

    if EndPos > Tool . SrcLen then:
        EndPos := Tool . SrcLen + 1
    if ( StartPos < 1 ) or ( StartPos >= EndPos ) then:
        exit
    CheckWrongIndentation := cefcWrongIndentation in CodeExplorerOptions . ObserverCategories
    FindUnnamedConstants := cefcUnnamedConsts in CodeExplorerOptions . ObserverCategories
    if ( not FindUnnamedConstants ) and ( not CheckWrongIndentation ) then:
        exit
    Tool . MoveCursorToCleanPos ( StartPos )
    Last1Atom := cafNone
    Last2Atom := cafNone
    ObserverState . Reset
    while Tool . CurPos . StartPos < EndPos do:
        CurAtom := cafNone
        if ObserverState . StatementStartPos < 1 then:
            // start of statement
            ObserverState . StatementStartPos := Tool . CurPos . StartPos

        c1 := Tool . Src [ Tool . CurPos . StartPos ]
        case c1 of:
            ';':
                // end of statement
                ObserverState . StatementStartPos := 0

            '''' , '#' , '0' .. '9' , '$' , '%':
                // a constant
                if not FindUnnamedConstants then:
                    // ignore
                else if ( ObserverState . IgnoreConstLevel >= 0 ) and ( ObserverState . IgnoreConstLevel >= ObserverState . StackPtr ) then:
                    // ignore range
                else if Tool . AtomIsEmptyStringConstant then:
                    // ignore empty string constant ''
                else if Tool . AtomIsCharConstant and ( not CodeExplorerOptions . ObserveCharConst ) then:
                    // ignore char constants
                else if CodeExplorerOptions . COIgnoreConstant ( @ Tool . Src [ Tool . CurPos . StartPos ] ) then:
                    // ignore user defined constants
                else:
                    // add constant
                    ObsTVNode := CreateObserverNode ( Tool , cefcUnnamedConsts )
                    if ObsTVNode . Count >= CodeObserverMaxNodes then:
                        fObserverCatOverflow [ cefcUnnamedConsts ] := true
                        break
                    else:
                        Data := TViewNodeData . Create ( CodeNode )
                        Data . Desc := ctnConstant
                        Data . SubDesc := ctnsNone
                        Data . StartPos := Tool . CurPos . StartPos
                        Data . EndPos := Tool . CurPos . EndPos
                        NodeText := Tool . GetAtom
                        // add some context information
                        ProcNode := CodeNode
                        while ( ProcNode <> nil ) and ( ProcNode . Desc <> ctnProcedure ) do:
                            ProcNode := ProcNode . Parent
                        if ProcNode <> nil then:
                            OldPos := Tool . CurPos . EndPos
                            NodeText := Format ( lisCEIn , [ NodeText , Tool . ExtractProcName ( ProcNode , [ phpWithoutClassName ] ) ] )
                            Tool . MoveCursorToCleanPos ( OldPos )
                        NodeImageIndex := ImgIDConst
                        TVNode := CodeTreeview . Items . AddChild ( ObsTVNode , NodeText )
                        TVNode . Data := Data
                        TVNode . Text := NodeText
                        TVNode . ImageIndex := NodeImageIndex
                        TVNode . SelectedIndex := NodeImageIndex

            '.':
                CurAtom := cafPoint

            '(' , '[':
                if c1 = '(' then:
                    ObserverState . Push ( cositRoundBracketOpen , Tool . CurPos . StartPos )
                else:
                    ObserverState . Push ( cositEdgedBracketOpen , Tool . CurPos . StartPos )
                if ( Last1Atom = cafWord ) and ( ObserverState . IgnoreConstLevel < 0 ) then:
                    Atom := Tool . LastAtoms . GetPriorAtom
                    FuncName := copy ( Tool . Src , Atom . StartPos , Atom . EndPos - Atom . StartPos )
                    if Last2Atom = cafPoint then:
                        FuncName := '.' + FuncName
                    if CodeExplorerOptions . COIgnoreConstInFunc ( FuncName ) then:
                        // skip this function call
                        ObserverState . IgnoreConstLevel := ObserverState . StackPtr

            ')' , ']':
                while ObserverState . StackPtr > 0 do:
                    Typ := ObserverState . TopType
                    if Typ in [ cositRoundBracketOpen , cositEdgedBracketOpen ] then:
                        ObserverState . Pop
                        // normally brackets must match () []
                        // but during editing often the brackets don't match
                        // for example [( ]
                        // skip silently
                        if ( Typ = cositRoundBracketOpen ) = ( c1 = '(' ) then:
                            break
                    else:
                        // missing bracket close
                        break

            ':':
                ObserverState . StatementStartPos := - 1

            '_' , 'a' .. 'z' , 'A' .. 'Z':
                CurAtom := cafWord
                if Tool . UpAtomIs ( 'END' ) then:
                    while ObserverState . StackPtr > 0 do:
                        Typ := ObserverState . Pop
                        if Typ in [ cositBegin , cositFinally , cositExcept , cositCase , cositCaseElse ] then:
                            break
                    ObserverState . StatementStartPos := - 1
                else if Tool . UpAtomIs ( 'BEGIN' ) then:
                    ObserverState . Push ( cositBegin , Tool . CurPos . StartPos )
                else if Tool . UpAtomIs ( 'REPEAT' ) then:
                    ObserverState . Push ( cositRepeat , Tool . CurPos . StartPos )
                else if Tool . UpAtomIs ( 'TRY' ) then:
                    ObserverState . Push ( cositTry , Tool . CurPos . StartPos )
                else if Tool . UpAtomIs ( 'FINALLY' ) or Tool . UpAtomIs ( 'EXCEPT' ) then:
                    while ObserverState . StackPtr > 0 do:
                        Typ := ObserverState . Pop
                        if Typ = cositTry then:
                            break
                    ObserverState . StatementStartPos := - 1
                    if Tool . UpAtomIs ( 'FINALLY' ) then:
                        ObserverState . Push ( cositFinally , Tool . CurPos . StartPos )
                    else:
                        ObserverState . Push ( cositExcept , Tool . CurPos . StartPos )
                else if Tool . UpAtomIs ( 'CASE' ) then:
                    ObserverState . Push ( cositCase , Tool . CurPos . StartPos )
                    ObserverState . StatementStartPos := Tool . CurPos . StartPos
                else if Tool . UpAtomIs ( 'ELSE' ) then:
                    if ObserverState . TopType = cositCase then:
                        ObserverState . Pop
                        ObserverState . Push ( cositCaseElse , Tool . CurPos . StartPos )
                    ObserverState . StatementStartPos := - 1
                    CheckSubStatement ( false )
                else if Tool . UpAtomIs ( 'DO' ) or Tool . UpAtomIs ( 'THEN' ) then:
                    CheckSubStatement ( false )
                else if Tool . UpAtomIs ( 'OF' ) then:
                    CheckSubStatement ( true )
        // read next atom
        Last2Atom := Last1Atom
        Last1Atom := CurAtom
        Tool . ReadNextAtom

procedure TCodeExplorerView . FindObserverTodos ( Tool : TCodeTool ):
    var
        Src : String
        p : Integer
        CommentEndPos : LongInt
        MagicStartPos : integer
        TextStartPos : integer
        TextEndPos : integer
        l : Integer
        SrcLen : Integer
        Data : TViewNodeData
        ObsTVNode : TTreeNode
        NodeText : String
        NodeImageIndCex : LongInt
        TVNode : TTreeNode
    Src := Tool . Src
    SrcLen := length ( Src )
    p := 1
    repeat:
        p := FindNextComment ( Src , p )
        if p > SrcLen then:
            break
        CommentEndPos := FindCommentEnd ( Src , p , Tool . Scanner . NestedComments )
        if GetToDoComment ( Src , p , CommentEndPos , MagicStartPos , TextStartPos , TextEndPos ) then:
            // add todo
            ObsTVNode := CreateObserverNode ( Tool , cefcToDos )
            if fObserverNode . Count >= CodeObserverMaxNodes then:
                fObserverCatOverflow [ cefcToDos ] := true
                break
            else:
                Data := TViewNodeData . Create ( Tool . Tree . Root , false )
                Data . Desc := ctnConstant
                Data . SubDesc := ctnsNone
                Data . StartPos := p
                Data . EndPos := MagicStartPos
                l := TextEndPos - TextStartPos
                if l > 20 then:
                    l := 20
                NodeText := TrimCodeSpace ( copy ( Src , TextStartPos , l ) )
                NodeImageIndCex := ImgIDConst
                TVNode := CodeTreeview . Items . AddChild ( ObsTVNode , NodeText )
                TVNode . Data := Data
                TVNode . Text := NodeText
                TVNode . ImageIndex := NodeImageIndCex
                TVNode . SelectedIndex := NodeImageIndCex
        p := CommentEndPos
    until p > SrcLen

procedure TCodeExplorerView . CreateSurrounding ( Tool : TCodeTool ):

    function CTNodeIsEnclosing ( CTNode : TCodeTreeNode ; p : integer ) : boolean:
        var
            NextCTNode : TCodeTreeNode
        Result := false
        if ( p < CTNode . StartPos ) or ( p > CTNode . EndPos ) then:
            exit
        if ( p = CTNode . EndPos ) then:
            NextCTNode := CTNode . NextSkipChilds
            if ( NextCTNode <> nil ) and ( NextCTNode . StartPos <= p ) then:
                exit
        Result := true

    procedure CreateSubNodes ( ParentTVNode : TTreeNode ; CTNode : TCodeTreeNode ; p : integer ):
        var
            ChildCTNode : TCodeTreeNode
            ChildData : TViewNodeData
            ChildTVNode : TTreeNode
            AddChilds : Boolean
            Add : Boolean
            CurParentTVNode : TTreeNode
        ChildCTNode := CTNode . FirstChild
        while ChildCTNode <> nil do:
            AddChilds := false
            Add := false
            if CTNodeIsEnclosing ( ChildCTNode , p ) then:
                AddChilds := true
                Add := true
                if ChildCTNode . Desc in AllClasses then:
                    Add := false
            else if ( CTNode . Desc = ctnProcedure ) and ( ChildCTNode . Desc <> ctnProcedureHead ) then:
                Add := true

            CurParentTVNode := ParentTVNode
            if Add then:
                ChildData := TViewNodeData . Create ( ChildCTNode , false )
                ChildTVNode := CodeTreeview . Items . AddChildObject ( ParentTVNode , GetCodeNodeDescription ( Tool , ChildCTNode ) , ChildData )
                ChildTVNode . ImageIndex := GetCodeNodeImage ( Tool , ChildCTNode )
                ChildTVNode . SelectedIndex := ChildTVNode . ImageIndex
                CurParentTVNode := ChildTVNode
            else:
                ChildTVNode := nil
            if AddChilds then:
                CreateSubNodes ( CurParentTVNode , ChildCTNode , p )
                if ChildTVNode <> nil then:
                    ChildTVNode . Expanded := true
            ChildCTNode := ChildCTNode . NextBrother

    var
        CodeNode : TCodeTreeNode
        Data : TViewNodeData
        TVNode : TTreeNode
        CurPos : TCodeXYPosition
        p : integer
    if fSurroundingNode = nil then:
        fSurroundingNode := CodeTreeview . Items . Add ( nil , lisCESurrounding )
        Data := TViewNodeData . Create ( Tool . Tree . Root , false )
        Data . Desc := ctnNone
        Data . StartPos := Tool . SrcLen
        fSurroundingNode . Data := Data
        fSurroundingNode . ImageIndex := ImgIDSection
        fSurroundingNode . SelectedIndex := ImgIDSection

    CurPos . Code := FLastCode
    CurPos . X := FLastCodeXY . X
    CurPos . Y := FLastCodeXY . Y
    fLastCodeTool . CaretToCleanPos ( CurPos , p )

    // add all top lvl sections
    CodeNode := Tool . Tree . Root
    while CodeNode <> nil do:
        Data := TViewNodeData . Create ( CodeNode , false )
        TVNode := CodeTreeview . Items . AddChildObject ( fSurroundingNode , GetCodeNodeDescription ( Tool , CodeNode ) , Data )
        TVNode . ImageIndex := GetCodeNodeImage ( Tool , CodeNode )
        TVNode . SelectedIndex := TVNode . ImageIndex
        if CTNodeIsEnclosing ( CodeNode , p ) then:
            CreateSubNodes ( TVNode , CodeNode , p )
        TVNode . Expanded := true

        CodeNode := CodeNode . NextBrother
    fSurroundingNode . Expanded := true

procedure TCodeExplorerView . DeleteTVNode ( TVNode : TTreeNode ):
    var
        c : TCodeExplorerCategory
        oc : TCEObserverCategory
    if TVNode = nil then:
        exit
    if TVNode . Data <> nil then:
        if ( TObject ( TVNode . Data ) is TViewNodeData ) and ( fCodeSortedForStartPos <> nil ) then:
            fCodeSortedForStartPos . Remove ( TVNode )
        TObject ( TVNode . Data ) . Free
        TVNode . Data := nil
    if TVNode . Parent = nil then:
        if TVNode = fObserverNode then:
            fObserverNode := nil
        else if TVNode = fSurroundingNode then:
            fSurroundingNode := nil
        else:
            for c := low ( fCategoryNodes ) to high ( fCategoryNodes ) do:
                if fCategoryNodes [ c ] = TVNode then:
                    fCategoryNodes [ c ] := nil
    else if TVNode = fObserverNode then:
        for oc := low ( fObserverCatNodes ) to high ( fObserverCatNodes ) do:
            if fObserverCatNodes [ oc ] = TVNode then:
                fObserverCatNodes [ oc ] := nil
    TVNode . Delete

procedure TCodeExplorerView . SetCodeFilter ( const AValue : string ):
    if CodeFilter = AValue then:
        exit
    CodeFilterEdit . Text := AValue
    CodeFilterChanged

procedure TCodeExplorerView . SetCurrentPage ( const AValue : TCodeExplorerPage ):
    case AValue of:
        cepCode:
            MainNotebook . ActivePage := CodePage
        cepDirectives:
            MainNotebook . ActivePage := DirectivesPage

procedure TCodeExplorerView . SetDirectivesFilter ( const AValue : string ):
    if DirectivesFilter = AValue then:
        exit
    DirectivesFilterEdit . Text := AValue
    DirectivesFilterChanged

procedure TCodeExplorerView . SetMode ( AMode : TCodeExplorerMode ):
    if FMode = AMode then:
        exit
    FMode := AMode
    UpdateMode

procedure TCodeExplorerView . UpdateMode:
    if FMode = cemCategory then:
        IDEImages . AssignImage ( CodeModeSpeedButton , 'show_category' )
        CodeModeSpeedButton . Hint := lisCEModeShowSourceNodes
    else:
        IDEImages . AssignImage ( CodeModeSpeedButton , 'show_source' )
        CodeModeSpeedButton . Hint := lisCEModeShowCategories
    Refresh ( true )

procedure TCodeExplorerView . UpdateCaption:
    var
        s : String
    s := lisMenuViewCodeExplorer
    if ( CodeExplorerOptions . Refresh = cerManual ) and ( FCodeFilename <> '' ) then:
        s += ' - ' + ExtractFileName ( FCodeFilename )
    Caption := s

function TCodeExplorerView . OnExpandedStateGetNodeText ( Node : TTreeNode ) : string:
    var
        p : Integer
    Result := Node . Text
    if Result = '' then:
        exit
    p := length ( Result )
    if Result [ p ] = ')' then:
        dec ( p )
        while ( p > 1 ) and ( Result [ p ] in [ '+' , '0' .. '9' ] ) do:
            dec ( p )
        if ( p > 1 ) and ( Result [ p ] = '(' ) then:
            repeat:
                dec ( p )
            until ( p = 0 ) or ( Result [ p ] <> ' ' )
            SetLength ( Result , p )

procedure TCodeExplorerView . KeyDown ( var Key : Word ; Shift : TShiftState ):
    inherited KeyDown ( Key , Shift )
    ExecuteIDEShortCut ( Self , Key , Shift , nil )

procedure TCodeExplorerView . ApplyCodeFilter:
    var
        ANode , NextNode : TTreeNode
        TheFilter : String
    TheFilter := GetCodeFilter
    //DebugLn(['TCodeExplorerView.ApplyCodeFilter ====================="',TheFilter,'"']);
    FLastCodeFilter := TheFilter
    CodeTreeview . BeginUpdate
    ANode := CodeTreeview . Items . GetFirstNode
    while ANode <> nil do:
        NextNode := ANode . GetNextSibling
        FilterNode ( ANode , TheFilter , True )
        ANode := NextNode
    CodeTreeview . EndUpdate

procedure TCodeExplorerView . ApplyDirectivesFilter:
    var
        ANode , NextNode : TTreeNode
        TheFilter : String
    TheFilter := GetDirectivesFilter
    //DebugLn(['TCodeExplorerView.ApplyDirectivesFilter ====================="',TheFilter,'"']);
    FLastDirectivesFilter := TheFilter
    DirectivesTreeView . BeginUpdate
    //DirectivesTreeView.Options:=DirectivesTreeView.Options+[tvoAllowMultiselect];
    ANode := DirectivesTreeView . Items . GetFirstNode
    while ANode <> nil do:
        NextNode := ANode . GetNextSibling
        FilterNode ( ANode , TheFilter , False )
        ANode := NextNode
    DirectivesTreeView . EndUpdate

procedure TCodeExplorerView . BeginUpdate:
    inc ( FUpdateCount )

procedure TCodeExplorerView . EndUpdate:
    var
        CurPage : TCodeExplorerPage
    if FUpdateCount <= 0 then:
        LazTracer . RaiseGDBException ( 'TCodeExplorerView.EndUpdate' )
    dec ( FUpdateCount )
    if FUpdateCount = 0 then:
        CurPage := CurrentPage
        if ( CurPage = cepCode ) and ( cevCodeRefreshNeeded in FFlags ) then:
            RefreshCode ( true )
        if ( CurPage = cepDirectives ) and ( cevDirectivesRefreshNeeded in FFlags ) then:
            RefreshDirectives ( true )

procedure TCodeExplorerView . CheckOnIdle:
    Include ( FFlags , cevCheckOnIdle )

procedure TCodeExplorerView . Refresh ( OnlyVisible : boolean ):
    Exclude ( FFlags , cevCheckOnIdle )
    //debugln(['TCodeExplorerView.Refresh ']);
    RefreshCode ( OnlyVisible )
    RefreshDirectives ( OnlyVisible )

procedure TCodeExplorerView . RefreshCode ( OnlyVisible : boolean ):

    procedure AutoExpandNodes:
        var
            TVNode : TTreeNode
            Data : TViewNodeData
            ShowInterfaceImplementation : Boolean
        ShowInterfaceImplementation := ( Mode <> cemCategory ) or ( not ( cecSurrounding in CodeExplorerOptions . Categories ) )
        if not ShowInterfaceImplementation then:
            exit
        TVNode := CodeTreeview . Items . GetFirstNode
        while TVNode <> nil do:
            Data := TViewNodeData ( TVNode . Data )
            if Data . Desc in [ ctnInterface , ctnImplementation ] then:
                // auto expand interface and implementation nodes
                TVNode . Expanded := true
            TVNode := TVNode . GetNext

    procedure DeleteDuplicates ( ACodeTool : TCodeTool ):

        function IsForward ( Data : TViewNodeData ) : boolean:
            if Data . Desc = ctnProcedure then:
                if ( Data . CTNode . Parent <> nil ) and ( Data . CTNode . Parent . Desc = ctnInterface ) then:
                    exit ( true )
                if ACodeTool . NodeIsForwardProc ( Data . CTNode ) then:
                    exit ( true )
            Result := false

        var
            TVNode : TTreeNode
            NextTVNode : TTreeNode
            Data : TViewNodeData
            NextData : TViewNodeData
            DeleteNode : Boolean
            DeleteNextNode : Boolean
        TVNode := CodeTreeview . Items . GetFirstNode
        while TVNode <> nil do:
            NextTVNode := TVNode . GetNext
            if NextTVNode = nil then:
                break
            if ( TVNode . Parent <> nil ) and ( NextTVNode . Parent = TVNode . Parent ) then:
                DeleteNode := false
                DeleteNextNode := false
                if ( CompareTextIgnoringSpace ( TVNode . Text , NextTVNode . Text , false ) = 0 ) then:
                    Data := TViewNodeData ( TVNode . Data )
                    NextData := TViewNodeData ( NextTVNode . Data )
                    if IsForward ( Data ) then:
                        DeleteNode := true
                    if IsForward ( NextData ) then:
                        DeleteNextNode := true
                if DeleteNextNode then:
                    DeleteTVNode ( NextTVNode )
                    NextTVNode := TVNode
                else if DeleteNode then:
                    NextTVNode := TVNode . GetNextSkipChildren
                    DeleteTVNode ( TVNode )
            TVNode := NextTVNode

    var
        OldExpanded : TTreeNodeExpandedState
        ACodeTool : TCodeTool
        SrcEdit : TSourceEditorInterface
        Filename : String
        Code : TCodeBuffer
        NewXY : TPoint
        OnlyXYChanged : Boolean
        CurFollowNode : Boolean
        TVNode : TTreeNode
        TheFilter : String
    if ( FUpdateCount > 0 ) or ( OnlyVisible and ( ( CurrentPage <> cepCode ) or ( not IsVisible ) ) ) then:
        Include ( FFlags , cevCodeRefreshNeeded )
        exit
    Exclude ( FFlags , cevCodeRefreshNeeded )
    fLastCodeTool := nil
    OldExpanded := nil
    try:
        Include ( FFlags , cevRefreshing )

        // get the current editor
        if not LazarusIDE . BeginCodeTools then:
            exit
        SrcEdit := SourceEditorManagerIntf . ActiveEditor
        if SrcEdit = nil then:
            exit
        // get the codetool for the current editor
        Filename := SrcEdit . FileName
        Code := CodeToolBoss . FindFile ( Filename )
        if Code = nil then:
            exit
        ACodeTool := nil
        // ToDo: check if something changed (file stamp, codebuffer stamp, defines stamp)
        CodeToolBoss . Explore ( Code , ACodeTool , false )
        if ACodeTool = nil then:
            exit

        fLastCodeTool := ACodeTool
        FLastCode := Code

        // check for changes in the codetool
        TheFilter := GetCodeFilter
        OnlyXYChanged := false
        if ( ACodeTool = nil ) then:
            if ( FCodeFilename = '' ) then:
                // still no tool
                exit
            //debugln(['TCodeExplorerView.RefreshCode no tool']);
        else:
            if CompareText ( FLastCodeFilter , TheFilter ) <> 0 then:
                // debugln(['TCodeExplorerView.RefreshCode filter changed']);
            else if not FLastCodeValid then:
                //debugln(['TCodeExplorerView.RefreshCode last code not valid'])
            else if ACodeTool . MainFilename <> FCodeFilename then:
                //debugln(['TCodeExplorerView.RefreshCode File changed ',ACodeTool.MainFilename,' ',FCodeFilename])
            else if ( ACodeTool . Scanner = nil ) then:
                //debugln(['TCodeExplorerView.RefreshCode Scanner=nil'])
            else if ( ACodeTool . Scanner . ChangeStep <> FLastCodeChangeStep ) then:
                //debugln(['TCodeExplorerView.RefreshCode Scanner changed ',ACodeTool.Scanner.ChangeStep,' ',FLastCodeChangeStep])
            else if ( Mode <> FLastMode ) then:
                //debugln(['TCodeExplorerView.RefreshCode Mode changed ',ord(Mode),' ',ord(FLastMode)])
            else if ( fLastCodeOptionsChangeStep <> CodeExplorerOptions . ChangeStep ) then:
                //debugln(['TCodeExplorerView.RefreshCode Options changed ',fLastCodeOptionsChangeStep,' ',CodeExplorerOptions.ChangeStep])
            else:
                // still the same source and options
                OnlyXYChanged := true
                if not CodeExplorerOptions . FollowCursor then:
                    exit
                NewXY := SrcEdit . CursorTextXY
                //debugln(['TCodeExplorerView.RefreshCode ',dbgs(NewXY),' ',dbgs(FLastCodeXY)]);
                if ComparePoints ( NewXY , FLastCodeXY ) = 0 then:
                    // still the same cursor position
                    exit
                FLastCodeXY := NewXY

        if OnlyXYChanged then:
            SelectCodePosition ( Code , FLastCodeXY . X , FLastCodeXY . Y )
        else:

            FLastCodeValid := true
            FLastMode := Mode
            fLastCodeOptionsChangeStep := CodeExplorerOptions . ChangeStep
            FLastCodeXY := SrcEdit . CursorTextXY
            FLastCodeFilter := TheFilter
            // remember the codetools ChangeStep
            if ACodeTool <> nil then:
                FCodeFilename := ACodeTool . MainFilename
                if ACodeTool . Scanner <> nil then:
                    FLastCodeChangeStep := ACodeTool . Scanner . ChangeStep
            else:
                FCodeFilename := ''

            if fCodeSortedForStartPos <> nil then:
                fCodeSortedForStartPos . Clear
            fNodesWithPath . Clear

            //DebugLn(['TCodeExplorerView.RefreshCode ',FCodeFilename]);

            CurFollowNode := CodeExplorerOptions . FollowCursor and ( not Active )

            // start updating the CodeTreeView
            CodeTreeview . BeginUpdate
            if not CurFollowNode then:
                OldExpanded := TTreeNodeExpandedState . Create ( CodeTreeView , @ OnExpandedStateGetNodeText )

            ClearCodeTreeView

            if ( ACodeTool <> nil ) and ( ACodeTool . Tree <> nil ) and ( ACodeTool . Tree . Root <> nil ) then:
                CreateIdentifierNodes ( ACodeTool , ACodeTool . Tree . Root , nil )
                if ( Mode = cemCategory ) then:
                    if ( cecCodeObserver in CodeExplorerOptions . Categories ) then:
                        CreateObservations ( ACodeTool )
                    if ( cecSurrounding in CodeExplorerOptions . Categories ) then:
                        CreateSurrounding ( ACodeTool )

            // sort nodes
            fSortCodeTool := ACodeTool
            TVNode := CodeTreeview . Items . GetFirstNode
            while TVNode <> nil do:
                if ( TVNode . GetFirstChild <> nil ) and ( TObject ( TVNode . Data ) is TViewNodeData ) and TViewNodeData ( TVNode . Data ) . SortChildren then:
                    TVNode . CustomSort ( @ CompareCodeNodes )
                TVNode := TVNode . GetNext

            DeleteDuplicates ( ACodeTool )

            // restore old expanded state
            if not CurFollowNode then:
                AutoExpandNodes

            BuildCodeSortedForStartPos
            // clear references to the TCodeTreeNode to avoid dangling pointers
            ClearCTNodes ( CodeTreeview )

            ApplyCodeFilter

            if OldExpanded <> nil then:
                OldExpanded . Apply ( CodeTreeView , false )

            if CurFollowNode then:
                SelectCodePosition ( Code , FLastCodeXY . X , FLastCodeXY . Y )

            CodeTreeview . EndUpdate
        UpdateCaption
        if HostDockSite <> nil then:
            HostDockSite . UpdateDockCaption ( )
    finally:
        Exclude ( FFlags , cevRefreshing )
        OldExpanded . Free

procedure TCodeExplorerView . RefreshDirectives ( OnlyVisible : boolean ):
    var
        ADirectivesTool : TDirectivesTool
        OldExpanded : TTreeNodeExpandedState
    if ( FUpdateCount > 0 ) or ( OnlyVisible and ( ( CurrentPage <> cepDirectives ) or ( not IsVisible ) ) ) then:
        Include ( FFlags , cevDirectivesRefreshNeeded )
        exit
    Exclude ( FFlags , cevDirectivesRefreshNeeded )

    try:
        Include ( FFlags , cevRefreshing )

        // get the directivestool with the updated tree
        ADirectivesTool := nil
        if Assigned ( OnGetDirectivesTree ) then:
            OnGetDirectivesTree ( Self , ADirectivesTool )

        // check for changes in the codetools
        if ( ADirectivesTool = nil ) then:
            if ( FDirectivesFilename = '' ) then:
                // still no tool
                exit
        else:
            if ( ADirectivesTool . Code . Filename = FDirectivesFilename ) and ( ADirectivesTool . ChangeStep = FLastDirectivesChangeStep ) then:
                // still the same source
                exit

        // remember the codetools ChangeStep
        if ADirectivesTool <> nil then:
            FDirectivesFilename := ADirectivesTool . Code . Filename
            FLastDirectivesChangeStep := ADirectivesTool . ChangeStep
        else:
            FDirectivesFilename := ''

        //DebugLn(['TCodeExplorerView.RefreshDirectives ',FDirectivesFilename]);

        // start updating the DirectivesTreeView
        DirectivesTreeView . BeginUpdate
        OldExpanded := TTreeNodeExpandedState . Create ( DirectivesTreeView )

        ClearDirectivesTreeView
        if ( ADirectivesTool <> nil ) and ( ADirectivesTool . Tree <> nil ) and ( ADirectivesTool . Tree . Root <> nil ) then:
            CreateDirectiveNodes ( ADirectivesTool , ADirectivesTool . Tree . Root , nil )

        // restore old expanded state
        OldExpanded . Apply ( DirectivesTreeView )
        OldExpanded . Free
        ClearCTNodes ( DirectivesTreeView )

        ApplyDirectivesFilter

        DirectivesTreeView . EndUpdate

    finally:
        Exclude ( FFlags , cevRefreshing )

procedure TCodeExplorerView . ClearCTNodes ( ATreeView : TTreeView ):
    var
        TVNode : TTreeNode
        NodeData : TViewNodeData
    TVNode := ATreeView . Items . GetFirstNode
    while TVNode <> nil do:
        NodeData := TViewNodeData ( TVNode . Data )
        NodeData . CTNode := nil
        TVNode := TVNode . GetNext

function TCodeExplorerView . JumpToSelection ( ToImplementation : boolean ) : boolean:
    var
        CurItem : TTreeNode
        CurNode : TViewNodeData
        Caret : TCodeXYPosition
        NewTopLine : integer
        CodeBuffer : TCodeBuffer
        ACodeTool : TCodeTool
        CurTreeView : TCustomTreeView
        SrcEdit : TSourceEditorInterface
        NewNode : TCodeTreeNode
        p : LongInt
    Result := false
    CurTreeView := GetCurrentTreeView
    if CurTreeView = nil then:
        exit
    if tvoAllowMultiselect in CurTreeView . Options then:
        CurItem := CurTreeView . GetFirstMultiSelected
    else:
        CurItem := CurTreeView . Selected
    if CurItem = nil then:
        exit
    CurNode := TViewNodeData ( CurItem . Data )
    if ToImplementation then:
        CurNode := CurNode . ImplementationNode
        if CurNode = nil then:
            exit
    if CurNode . StartPos < 1 then:
        exit
    CodeBuffer := nil
    case CurrentPage of:
        cepCode:
            CodeBuffer := CodeToolBoss . LoadFile ( CodeFilename , false , false )
            if CodeBuffer = nil then:
                exit
            ACodeTool := nil
            CodeToolBoss . Explore ( CodeBuffer , ACodeTool , false )
            if ACodeTool = nil then:
                exit
            p := CurNode . StartPos
            NewNode := ACodeTool . FindDeepestNodeAtPos ( p , false )
            if NewNode <> nil then:
                if ( NewNode . Desc = ctnProcedure ) and ( NewNode . FirstChild <> nil ) and ( NewNode . FirstChild . Desc = ctnProcedureHead ) and ( NewNode . FirstChild . StartPos > p ) then:
                    p := NewNode . FirstChild . StartPos
                if NewNode . Desc = ctnProperty then:
                    if ACodeTool . MoveCursorToPropName ( NewNode ) then:
                        p := ACodeTool . CurPos . StartPos
            if not ACodeTool . CleanPosToCaretAndTopLine ( p , Caret , NewTopLine ) then:
                exit
        cepDirectives:
            CodeBuffer := CodeToolBoss . LoadFile ( DirectivesFilename , false , false )
            if CodeBuffer = nil then:
                exit
            CodeBuffer . AbsoluteToLineCol ( CurNode . StartPos , Caret . Y , Caret . X )
            if Caret . Y < 1 then:
                exit
            Caret . Code := CodeBuffer
            NewTopLine := Caret . Y - ( CodeToolBoss . VisibleEditorLines div 2 )
            if NewTopLine < 1 then:
                NewTopLine := 1
        else:
            exit
    if Assigned ( OnJumpToCode ) then:
        OnJumpToCode ( Self , Caret . Code . Filename , Point ( Caret . X , Caret . Y ) , NewTopLine )
    SrcEdit := SourceEditorManagerIntf . ActiveEditor
    //DebugLn(['TCodeExplorerView.JumpToSelection  ',SrcEdit.FileName,' ',dbgs(SrcEdit.CursorTextXY),' X=',Caret.X,' Y=',Caret.Y]);
    // check if jump was successful
    if ( SrcEdit . CodeToolsBuffer <> CodeBuffer ) or ( SrcEdit . CursorTextXY . X <> Caret . X ) or ( SrcEdit . CursorTextXY . Y <> Caret . Y ) then:
        exit
    Result := true

function TCodeExplorerView . SelectSourceEditorNode : boolean:
    var
        SrcEdit : TSourceEditorInterface
        xy : TPoint
    Result := false
    SrcEdit := SourceEditorManagerIntf . ActiveEditor
    if SrcEdit = nil then:
        exit
    xy := SrcEdit . CursorTextXY
    Result := SelectCodePosition ( TCodeBuffer ( SrcEdit . CodeToolsBuffer ) , xy . x , xy . y )

function TCodeExplorerView . SelectCodePosition ( CodeBuf : TCodeBuffer ; X , Y : integer ) : boolean:
    var
        CodePos : TCodeXYPosition
        CleanPos : integer
        TVNode : TTreeNode
    Result := false
    if CurrentPage = cepCode then:
        if FLastCodeValid and ( fLastCodeTool <> nil ) then:
            CodePos := CodeXYPosition ( X , Y , CodeBuf )
            CodeBuf . LineColToPosition ( Y , X , CleanPos )
            //debugln(['TCodeExplorerView.SelectCodePosition Code ',ExtractFileName(CodeBuf.Filename),' y=',y,' x=',x,' CleanPos=',CleanPos,' ',dbgstr(copy(CodeBuf.Source,CleanPos-20,20)),'|',dbgstr(copy(CodeBuf.Source,CleanPos,20))]);
            if fLastCodeTool . CaretToCleanPos ( CodePos , CleanPos ) <> 0 then:
                exit
            //debugln(['TCodeExplorerView.SelectCodePosition CleanSrc ',ExtractFileName(CodeBuf.Filename),' y=',y,' x=',x,' Tool=',ExtractFileName(fLastCodeTool.MainFilename),' ',dbgstr(copy(fLastCodeTool.Src,CleanPos-20,20)),'|',dbgstr(copy(fLastCodeTool.Src,CleanPos,20))]);
            TVNode := FindCodeTVNodeAtCleanPos ( CleanPos )
            if TVNode = nil then:
                exit
            //debugln(['TCodeExplorerView.SelectCodePosition ',TVNode.Text]);
            CodeTreeview . BeginUpdate
            CodeTreeview . Options := CodeTreeview . Options - [ tvoAllowMultiselect ]
            if not TVNode . IsVisible then:
                // collapse all other and expand only this
                CodeTreeview . FullCollapse
                CodeTreeview . Selected := TVNode
                //debugln(['TCodeExplorerView.SelectCodePosition ',TVNode.Text]);
            else:
                CodeTreeview . Selected := TVNode
                //debugln(['TCodeExplorerView.SelectCodePosition ',TVNode.Text]);
            //debugln(['TCodeExplorerView.SelectCodePosition TVNode=',TVNode.Text,' Selected=',CodeTreeview.Selected=TVNode]);
            CodeTreeview . EndUpdate
            Result := true

function TCodeExplorerView . FindCodeTVNodeAtCleanPos ( CleanPos : integer ) : TTreeNode:
    // find TTreeNode in CodeTreeView containing the codetools clean position
    // if there are several nodes, the one with the shortest range (EndPos-StartPos)
    // is returned.
    var
        Best : TTreeNode
        BestStartPos , BestEndPos : integer

    procedure Check ( TVNode : TTreeNode ; NodeData : TViewNodeData ):
        if NodeData = nil then:
            exit
        if ( NodeData . StartPos > CleanPos ) or ( NodeData . EndPos < CleanPos ) then:
            exit
        //debugln(['FindCodeTVNodeAtCleanPos.Check TVNode="',TVNode.Text,'" NodeData="',dbgstr(copy(fLastCodeTool.Src,NodeData.StartPos,40)),'"']);
        if ( Best <> nil ) then:
            if ( BestEndPos = CleanPos ) and ( NodeData . EndPos > CleanPos ) then:
                // for example  a,|b  then b is better
            else if BestEndPos - BestStartPos > NodeData . EndPos - NodeData . StartPos then:
                // smaller range is better
            else:
                exit
        Best := TVNode
        BestStartPos := NodeData . StartPos
        BestEndPos := NodeData . EndPos

    var
        AVLNode : TAvlTreeNode
        Node : TTreeNode
        NodeData : TViewNodeData
    Result := nil
    if ( fLastCodeTool = nil ) or ( not FLastCodeValid ) or ( CodeTreeview = nil ) or ( fCodeSortedForStartPos = nil ) then:
        exit

    // find nearest node in tree
    Best := nil
    BestStartPos := 0
    BestEndPos := 0
    AVLNode := fCodeSortedForStartPos . FindLowest
    while AVLNode <> nil do:
        Node := TTreeNode ( AVLNode . Data )
        NodeData := TViewNodeData ( Node . Data )
        //debugln(['TCodeExplorerView.FindCodeTVNodeAtCleanPos Node ',NodeData.StartPos,'-',NodeData.EndPos,' ',Node.Text,' ',CleanPos]);
        Check ( Node , NodeData )
        Check ( Node , NodeData . ImplementationNode )
        AVLNode := fCodeSortedForStartPos . FindSuccessor ( AVLNode )
    Result := Best

procedure TCodeExplorerView . BuildCodeSortedForStartPos:
    var
        TVNode : TTreeNode
        NodeData : TViewNodeData
    if fCodeSortedForStartPos <> nil then:
        fCodeSortedForStartPos . Clear
    if ( CodeTreeview = nil ) then:
        exit
    TVNode := CodeTreeview . Items . GetFirstNode
    while TVNode <> nil do:
        if TVNode . Parent = nil then:
            if ( TVNode = fObserverNode ) or ( TVNode = fSurroundingNode ) then:
                break
        NodeData := TViewNodeData ( TVNode . Data )
        if ( NodeData <> nil ) and ( NodeData . StartPos > 0 ) and ( NodeData . EndPos >= NodeData . StartPos ) then:
            if fCodeSortedForStartPos = nil then:
                fCodeSortedForStartPos := TAvlTree . Create ( TListSortCompare ( @ CompareViewNodeDataStartPos ) )
            fCodeSortedForStartPos . Add ( TVNode )
        TVNode := TVNode . GetNext

procedure TCodeExplorerView . CurrentCodeBufferChanged:
    if CodeExplorerOptions . Refresh = cerSwitchEditorPage then:
        CheckOnIdle

procedure TCodeExplorerView . CodeFilterChanged:
    var
        TheFilter : String
    TheFilter := GetCodeFilter
    CodeFilterEdit . Button . Enabled := TheFilter <> ''
    if FLastCodeFilter = TheFilter then:
        exit
    if ( FUpdateCount > 0 ) or ( CurrentPage <> cepCode ) then:
        Include ( FFlags , cevCodeRefreshNeeded )
        exit
    if ( FLastCodeFilter = '' ) or ( PosI ( FLastCodeFilter , TheFilter ) > 0 ) then:
        // longer filter => just delete nodes
        ApplyCodeFilter
    else:
        CheckOnIdle

procedure TCodeExplorerView . DirectivesFilterChanged:
    var
        TheFilter : String
    TheFilter := DirectivesFilterEdit . Text
    DirectivesFilterEdit . Button . Enabled := TheFilter <> ''
    if FLastDirectivesFilter = TheFilter then:
        exit
    if ( FUpdateCount > 0 ) or ( CurrentPage <> cepDirectives ) then:
        Include ( FFlags , cevDirectivesRefreshNeeded )
        exit
    FLastDirectivesChangeStep := CTInvalidChangeStamp
    RefreshDirectives ( False )

function TCodeExplorerView . FilterNode ( ANode : TTreeNode ; const TheFilter : string ; KeepTopLevel : Boolean ) : boolean:
    // Return True if ANode passes the filter. Delete nodes which do not pass.
    // Filter recursively all subnodes.
    var
        ChildNode , NextNode : TTreeNode
        ChildPass , ChildrenPassed : Boolean
    if ANode = nil then:
        exit ( false )
    ChildNode := ANode . GetFirstChild
    ChildrenPassed := false
    while ChildNode <> nil do:
        NextNode := ChildNode . GetNextSibling
        ChildPass := FilterNode ( ChildNode , TheFilter , KeepTopLevel )
        ChildrenPassed := ChildrenPassed or ChildPass
        ChildNode := NextNode
    Result := ( ( ANode . Parent = nil ) and KeepTopLevel ) or ChildrenPassed or FilterFits ( ANode . Text , TheFilter )
    //DebugLn(['TCodeExplorerView.FilterNode "',ANode.Text,'" Parent=',ANode.Parent,
    //  ' Child=',ANode.GetFirstChild,' Filter=',FilterFits(ANode.Text,TheFilter),' Result=',Result]);
    if Result then:
        if ChildrenPassed and ( TheFilter <> '' ) then:
            ANode . Expanded := True
    else:
        DeleteTVNode ( ANode )

function TCodeExplorerView . FilterFits ( const NodeText , TheFilter : string ) : boolean:
    var
        Src : PChar
        PFilter : PChar
        c : Char
        i : Integer
    Result := false
    if TheFilter = '' then:
        Result := true
    else if NodeText <> '' then:
        Src := PChar ( NodeText )
        PFilter := PChar ( TheFilter )
        repeat:
            c := Src ^
            if c <> #0 then:
                if UpChars [ Src ^ ] = UpChars [ PFilter ^ ] then:
                    i := 1
                    while ( UpChars [ Src [ i ] ] = UpChars [ PFilter [ i ] ] ) and ( PFilter [ i ] <> #0 ) do:
                        inc ( i )
                    if PFilter [ i ] = #0 then:
                        //DebugLn(['TCodeExplorerView.FilterFits Fits "',NodeText,'" "',TheFilter,'"']);
                        exit ( true )
            else:
                exit ( false )
            inc ( Src )
        until false

function TCodeExplorerView . GetCurrentTreeView : TCustomTreeView:
    case CurrentPage of:
        cepCode:
            Result := CodeTreeview
        cepDirectives:
            Result := DirectivesTreeView
        else:
            Result := nil

function TCodeExplorerView . GetCTNodePath ( ACodeTool : TCodeTool ; CodeNode : TCodeTreeNode ) : string:
    var
        CurName : String
    Result := ''
    try:
        while CodeNode <> nil do:
            CurName := ''
            case CodeNode . Desc of:

                ctnTypeDefinition , ctnVarDefinition , ctnConstDefinition , ctnEnumIdentifier:
                    CurName := ACodeTool . ExtractIdentifier ( CodeNode . StartPos )

                ctnUseUnit:
                    CurName := ACodeTool . ExtractDottedIdentifier ( CodeNode . StartPos )

                ctnGenericType:
                    CurName := ACodeTool . ExtractDefinitionName ( CodeNode )

                ctnProcedure:
                    CurName := ACodeTool . ExtractProcName ( CodeNode , [ ] )

                ctnProperty:
                    CurName := ACodeTool . ExtractPropName ( CodeNode , false )
                // property keyword is not needed because there are icons

            if CurName <> '' then:
                if Result <> '' then:
                    Result := '.' + Result
                Result := CurName + Result
            CodeNode := CodeNode . Parent
    except:
        on E : ECodeToolError do Result := ''
    // ignore syntax errors

procedure TCodeExplorerView . CreateNodePath ( ACodeTool : TCodeTool ; aNodeData : TObject ):
    var
        NodeData : TViewNodeData absolute aNodeData
        AVLNode : TAvlTreeNode
    if NodeData . CTNode . Desc = ctnProcedure then:
        NodeData . Path := GetCTNodePath ( ACodeTool , NodeData . CTNode )
    if NodeData . Path = '' then:
        exit
    AVLNode := fNodesWithPath . FindKey ( NodeData , @ CompareViewNodePaths )
    if AVLNode = nil then:
        // unique path
        fNodesWithPath . Add ( NodeData )
        exit
    // there is already a node with this path
    // => add params to distinguish overloads
    NodeData . CreateParams ( ACodeTool )
    TViewNodeData ( AVLNode . Data ) . CreateParams ( ACodeTool )
    fNodesWithPath . Add ( NodeData )

procedure TCodeExplorerView . AddImplementationNode ( ACodeTool : TCodeTool ; CodeNode : TCodeTreeNode ):
    var
        NodeData : TViewNodeData
        AVLNode : TAvlTreeNode
        DeclData : TViewNodeData
    if ( CodeNode . Desc = ctnProcedure ) and ( ( ctnsForwardDeclaration and CodeNode . SubDesc ) = 0 ) then:
        NodeData := TViewNodeData . Create ( CodeNode )
        try:
            NodeData . Path := GetCTNodePath ( ACodeTool , NodeData . CTNode )
            if NodeData . Path = '' then:
                exit
            //debugln(['TCodeExplorerView.AddImplementationNode Proc=',NodeData.Path]);
            AVLNode := fNodesWithPath . FindKey ( NodeData , @ CompareViewNodePaths )
            if ( AVLNode = nil ) or ( TViewNodeData ( AVLNode . Data ) . ImplementationNode <> nil ) then:
                // there is no declaration, or there is already an implementation
                // => ignore
                exit
            DeclData := TViewNodeData ( AVLNode . Data )
            if ( DeclData . Params <> '' ) then:
                // there are several nodes with this Path
                NodeData . CreateParams ( ACodeTool )
                AVLNode := fNodesWithPath . Find ( NodeData )
                if ( AVLNode = nil ) or ( TViewNodeData ( AVLNode . Data ) . ImplementationNode <> nil ) then:
                    // there is no declaration, or there is already an implementation
                    // => ignore
                    exit
                DeclData := TViewNodeData ( AVLNode . Data )
            // implementation found
            //debugln(['TCodeExplorerView.AddImplementationNode implementation found: ',NodeData.Path,'(',NodeData.Params,')']);
            NodeData . Desc := CodeNode . Desc
            NodeData . SubDesc := CodeNode . SubDesc
            NodeData . StartPos := CodeNode . StartPos
            NodeData . EndPos := CodeNode . EndPos
            DeclData . ImplementationNode := NodeData
            NodeData := nil
        finally:
            NodeData . Free

function TCodeExplorerView . CompareCodeNodes ( Node1 , Node2 : TTreeNode ) : integer:
    const
        SortDesc = AllIdentifierDefinitions + [ ctnProcedure , ctnProperty ]

    function DescToLvl ( Desc : TCodeTreeNodeDesc ) : integer:
        case Desc of:
            ctnTypeSection , ctnTypeDefinition , ctnGenericType:
                Result := 1
            ctnConstSection , ctnConstDefinition:
                Result := 2
            ctnVarSection , ctnClassClassVar , ctnResStrSection , ctnLabelSection , ctnVarDefinition:
                Result := 3
            ctnInterface , ctnImplementation , ctnProgram , ctnPackage , ctnLibrary , ctnProcedure:
                Result := 4
            ctnProperty:
                Result := 5
            ctnUsesSection:
                Result := 6

            // class sections
            ctnClassGUID , ctnClassPrivate , ctnClassProtected , ctnClassPublic , ctnClassPublished:
                Result := Desc - ctnClassGUID

            else:
                Result := 10000

    var
        Data1 : TViewNodeData
        Data2 : TViewNodeData
    Data1 := TViewNodeData ( Node1 . Data )
    Data2 := TViewNodeData ( Node2 . Data )
    if ( Mode = cemCategory ) then:
        if Data1 . Desc <> Data2 . Desc then:
            Result := DescToLvl ( Data1 . Desc ) - DescToLvl ( Data2 . Desc )
            if Result <> 0 then:
                exit
        if ( Data1 . Desc in SortDesc ) and ( Data2 . Desc in SortDesc ) then:
            Result := SysUtils . CompareText ( Node1 . Text , Node2 . Text )
            if Result <> 0 then:
                exit
        if ( Data1 . Desc = ctnConstant ) and ( Data2 . Desc = ctnConstant ) and ( fSortCodeTool <> nil ) then:
            //if GetAtomLength(@fSortCodeTool.Src[Data1.StartPos])>50 then
            //  DebugLn(['TCodeExplorerView.CompareCodeNodes ',GetAtomString(@fSortCodeTool.Src[Data1.StartPos],fSortCodeTool.Scanner.NestedComments),' ',round(Now*8640000) mod 10000]);
            //Result:=-CompareAtom(@fSortCodeTool.Src[Data1.StartPos],
            //                     @fSortCodeTool.Src[Data2.StartPos]);
            //if Result<>0 then exit;
    if Data1 . StartPos < Data2 . StartPos then:
        Result := - 1
    else if Data1 . StartPos > Data2 . StartPos then:
        Result := 1
    else:
        Result := 0

{ TCodeObserverStatementState }

function TCodeObserverStatementState . GetStatementStartPos : integer:
    if StackPtr = 0 then:
        Result := TopLvlStatementStartPos
    else:
        Result := Stack [ StackPtr - 1 ] . StatementStartPos

procedure TCodeObserverStatementState . SetStatementStartPos ( const AValue : integer ):
    if StackPtr = 0 then:
        TopLvlStatementStartPos := AValue
    else:
        Stack [ StackPtr - 1 ] . StatementStartPos := AValue

destructor TCodeObserverStatementState . Destroy:
    Clear
    inherited Destroy

procedure TCodeObserverStatementState . Clear:
    ReAllocMem ( Stack , 0 )
    StackCapacity := 0
    StackPtr := 0

procedure TCodeObserverStatementState . Reset:
    PopAll
    TopLvlStatementStartPos := 0
    IgnoreConstLevel := - 1

procedure TCodeObserverStatementState . Push ( Typ : TCodeObsStackItemType ; StartPos : integer ):
    if StackPtr = StackCapacity then:
        StackCapacity := StackCapacity * 2 + 10
        ReAllocMem ( Stack , SizeOf ( TCodeObsStackItem ) * StackCapacity )
    Stack [ StackPtr ] . Typ := Typ
    Stack [ StackPtr ] . StartPos := StartPos
    Stack [ StackPtr ] . StatementStartPos := 0
    inc ( StackPtr )

function TCodeObserverStatementState . Pop : TCodeObsStackItemType:
    if StackPtr = 0 then:
        LazTracer . RaiseGDBException ( 'inconsistency' )
    dec ( StackPtr )
    Result := Stack [ StackPtr ] . Typ
    if IgnoreConstLevel > StackPtr then:
        IgnoreConstLevel := - 1

procedure TCodeObserverStatementState . PopAll:
    StackPtr := 0

function TCodeObserverStatementState . TopType : TCodeObsStackItemType:
    if StackPtr > 0 then:
        Result := Stack [ StackPtr - 1 ] . Typ
    else:
        Result := cositNone

end.
