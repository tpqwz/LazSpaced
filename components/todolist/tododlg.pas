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
(*
Modified by Gerard Visent <gerardusmercator@gmail.com> on 5/11/2007
- Extended to allow adding Owner, Category and priority
Modified by Kevin Jesshope <KevinOfOz@gmail.com> 15 Mar 2020
- See ToDoListCore for details
*)

unit ToDoDlg

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// BuildIntf
// IdeIntf
// TodoList
uses Classes , SysUtils , LCLType , Forms , Controls , Graphics , Dialogs , StdCtrls , ExtCtrls , Buttons , ButtonPanel , Menus , Spin , XMLPropStorage , LazFileUtils , LazLoggerBase , PackageIntf , IDECommands , MenuIntf , ToolBarIntf , SrcEditorIntf , IDEWindowIntf , LazIDEIntf , SynEdit , ToDoList , ToDoListStrConsts , ToDoListCore , TodoSynMarkup

type

    { TTodoDialog }

    TTodoDialog = class ( TForm ):
        BtnPanel : TButtonPanel
        chkAlternateTokens : TCheckBox
        grpboxToDoType : TGroupBox
        OwnerEdit : TEdit
        CategoryEdit : TEdit
        CategoryLabel : TLabel
        IssueEdit : TEdit
        IssueLabel : TLabel
        PriorityEdit : TSpinEdit
        PriorityLabel : TLabel
        OwnerLabel : TLabel
        rdoToDo : TRadioButton
        rdoFixme : TRadioButton
        rdoDone : TRadioButton
        rdoNote : TRadioButton
        TodoLabel : TLabel
        TodoMemo : TMemo
        XMLPropStorage : TXMLPropStorage
        procedure FormCloseQuery ( Sender : TObject ; var {%H-} CanClose : Boolean )
        procedure FormCreate ( Sender : TObject )
        procedure FormShow ( Sender : TObject )
        procedure rdoToDoTypeChange ( Sender : TObject )

var
    InsertToDoCmd : TIDECommand
    ViewToDoListCmd : TIDECommand
    ProjectToDoListCmd : TIDECommand
    SrcEditMenuCmd : TIDEMenuCommand
    // MenuItem in Source editor popup menu.
    IdeSourceMenuCmd : TIDEMenuCommand
    // MenuItem in IDE's Source menu.
    IdeViewMenuCmd : TIDEMenuCommand
    // MenuItem in IDE's View menu.
    IdeProjectMenuCmd : TIDEMenuCommand
    // MenuItem in IDE's Project menu.
    IdePackageMenuCmd : TIDEMenuCommand
    // MenuItem in Package Editor menu.
    InsertToDoBtnCmd : TIDEButtonCommand
    // Toolbar button for insert to-do.
    ViewToDoBtnCmd : TIDEButtonCommand
    // Toolbar button for view to-do.
    ProjectToDoBtnCmd : TIDEButtonCommand
    // Toolbar button for view project to-do.

procedure Register
// ToDo List
procedure ViewToDoList ( Sender : TObject )
procedure CreateIDEToDoWindow ( Sender : TObject ; aFormName : string ; var AForm : TCustomForm ; DoDisableAutoSizing : boolean )
// ToDo Dialog
function ExecuteTodoDialog ( const aCaption : string ; var aTodoItem : TTodoItem ) : TModalResult
procedure InsertToDo ( aSrcEdit : TSourceEditorInterface )
procedure EditToDo ( aTodoItem : TTodoItem ; aSrcEdit : TSourceEditorInterface )
procedure InsertOrEditToDo ( Sender : TObject )

implementation

{$R *.lfm}

type
    // For an event handler that needs a class instance.
    TToDoManager = class:
        procedure DecideMenuCaption ( Sender : TObject ; var ACaption , AHint : string )

const
    DefaultTodoListCfgFile = 'todolistdialogoptions.xml'

var
    ToDoManager : TToDoManager
    TodoItemToEdit : TTodoItem

    // TODO: move icon resource item_todo to package
procedure Register:
    var
        Cat : TIDECommandCategory
    ToDoManager := TToDoManager . Create

    // register IDE command for insert todo (and shortcut)
    Cat := IDECommandList . FindCategoryByName ( CommandCategoryTextEditingName )
    InsertToDoCmd := RegisterIDECommand ( Cat , 'InsertToDo' , lisTDDInsertToDo , IDEShortCut ( VK_T , [ ssCtrl , ssShift ] , VK_UNKNOWN , [ ] ) , nil , @ InsertOrEditToDo )

    // register a popup menu item in the Source Editor
    SrcEditMenuCmd := RegisterIDEMenuCommand ( SrcEditMenuSectionFirstStatic , 'InsertToDo' , lisTDDInsertToDo , nil , nil , InsertToDoCmd , 'item_todo' )

    // register a menu item in the Source menu
    IdeSourceMenuCmd := RegisterIDEMenuCommand ( itmSourceInsertions , 'itmSourceInsertTodo' , lisTDDInsertToDo , nil , nil , InsertToDoCmd , 'item_todo' )
    // register toolbar
    InsertToDoBtnCmd := RegisterIDEButtonCommand ( InsertToDoCmd )
    InsertToDoBtnCmd . ImageIndex := IdeSourceMenuCmd . ImageIndex
    SrcEditMenuCmd . OnRequestCaptionHint := @ ToDoManager . DecideMenuCaption
    IdeSourceMenuCmd . OnRequestCaptionHint := @ ToDoManager . DecideMenuCaption

    // register IDE command for open window
    Cat := IDECommandList . FindCategoryByName ( CommandCategoryViewName )
    ViewToDoListCmd := RegisterIDECommand ( Cat , 'View ToDo list' , lisViewToDoList , CleanIDEShortCut , nil , @ ViewToDoList )

    // register IDE command for open project list
    Cat := IDECommandList . FindCategoryByName ( 'ProjectMenu' )
    ProjectToDoListCmd := RegisterIDECommand ( Cat , 'View ToDo list of Project' , lisToDoListOfProject , CleanIDEShortCut , nil , @ ViewToDoList )

    // register a menu item in the View menu
    IdeViewMenuCmd := RegisterIDEMenuCommand ( itmViewMainWindows , 'ViewToDoList' , lisToDoList , nil , nil , ViewToDoListCmd , 'menu_view_todo' )
    // register toolbar
    ViewToDoBtnCmd := RegisterIDEButtonCommand ( ViewToDoListCmd )
    ViewToDoBtnCmd . ImageIndex := IdeViewMenuCmd . ImageIndex

    // register a menu item in the Project menu
    IdeProjectMenuCmd := RegisterIDEMenuCommand ( itmProjectAddRemoveSection , 'ViewProjectToDoList' , lisToDoList , nil , nil , ViewToDoListCmd , 'menu_view_todo' )
    // register toolbar
    ProjectToDoBtnCmd := RegisterIDEButtonCommand ( ProjectToDoListCmd )
    ProjectToDoBtnCmd . ImageIndex := IdeProjectMenuCmd . ImageIndex

    // register a menu item in the Package Editor
    IdePackageMenuCmd := RegisterIDEMenuCommand ( PkgEditMenuSectionMisc , 'ViewPkgToDoList' , lisToDoList , nil , nil , ViewToDoListCmd , 'menu_view_todo' )

    // register window creator
    IDEWindowCreators . Add ( ToDoWindowName , @ CreateIDEToDoWindow , nil , '250' , '250' , '' , '' )

// common handler for IDE commands, menu items and toolbar buttons
procedure ViewToDoList ( Sender : TObject ):
    var
        Pkg : TIDEPackage
    IDEWindowCreators . ShowForm ( ToDoWindowName , true )
    if IDETodoWindow = nil then:
        exit

    Pkg := PackageEditingInterface . GetPackageOfEditorItem ( Sender )
    if Pkg <> nil then:
        IDETodoWindow . ProjPack := Pkg
    else:
        // menu item
        // IDE command
        // toolbar button
        if ( IDETodoWindow . ProjPack = nil ) or ( Sender = IdeProjectMenuCmd ) or ( Sender = ProjectToDoListCmd ) or ( Sender = ProjectToDoBtnCmd ) then:
            IDETodoWindow . ProjPack := LazarusIDE . ActiveProject

procedure CreateIDEToDoWindow ( Sender : TObject ; aFormName : string ; var AForm : TCustomForm ; DoDisableAutoSizing : boolean ):
    Assert ( aFormName = ToDoWindowName , 'CreateIDEToDoWindow: aFormName<>ToDoWindowName' )
    IDEWindowCreators . CreateForm ( IDETodoWindow , TIDETodoWindow , DoDisableAutoSizing , LazarusIDE . OwningComponent )
    IDETodoWindow . OnEditItem := @ EditToDo
    // Edit the selected ToDo item.
    AForm := IDETodoWindow

function ExecuteTodoDialog ( const aCaption : string ; var aTodoItem : TTodoItem ) : TModalResult:
    var
        aTodoDialog : TTodoDialog
    aTodoDialog := TTodoDialog . Create ( nil )
    aTodoDialog . Caption := aCaption
    if Assigned ( aTodoItem ) then:
        aTodoDialog . TodoMemo . Text := aTodoItem . Text
        aTodoDialog . PriorityEdit . Value := aTodoItem . Priority
        aTodoDialog . OwnerEdit . Text := aTodoItem . Owner
        aTodoDialog . IssueEdit . Text := aTodoItem . IssueID
        aTodoDialog . CategoryEdit . Text := aTodoItem . Category
        aTodoDialog . grpboxToDoType . Tag := PtrInt ( aTodoItem . ToDoType )
        case aTodoItem . ToDoType of:
            tdToDo:
                aTodoDialog . rdoToDo . Checked := True
            tdFixMe:
                aTodoDialog . rdoFixme . Checked := True
            tdDone:
                aTodoDialog . rdoDone . Checked := True
            tdNote:
                aTodoDialog . rdoNote . Checked := True
        aTodoDialog . chkAlternateTokens . Checked := aTodoItem . TokenStyle = tsAlternate
    aTodoDialog . ShowModal
    Result := aTodoDialog . ModalResult
    if Result = mrOk then:
        if aTodoItem = nil then:
            aTodoItem := TTodoItem . Create
            aTodoItem . CommentType := '{'
            aTodoItem . HasColon := True
        aTodoItem . Text := aTodoDialog . TodoMemo . Text
        aTodoItem . Priority := aTodoDialog . PriorityEdit . Value
        aTodoItem . Owner := aTodoDialog . OwnerEdit . Text
        aTodoItem . IssueID := aTodoDialog . IssueEdit . Text
        aTodoItem . Category := aTodoDialog . CategoryEdit . Text
        aTodoItem . ToDoType := TToDoType ( aTodoDialog . grpboxToDoType . Tag )
        if aTodoDialog . chkAlternateTokens . Checked then:
            aTodoItem . TokenStyle := tsAlternate
        else:
            aTodoItem . TokenStyle := tsNormal
    aTodoDialog . Free

procedure InsertToDo ( aSrcEdit : TSourceEditorInterface ):
    var
        TodoItem : TTodoItem
    TodoItem := nil
    if ExecuteTodoDialog ( lisTDDInsertToDoDlgCaption , TodoItem ) <> mrOK then:
        exit
    try:
        if Assigned ( TodoItem ) then:
            aSrcEdit . Selection := TodoItem . AsComment
    finally:
        TodoItem . Free
    if Assigned ( IDETodoWindow ) then:
        IDETodoWindow . UpdateTodos

procedure EditToDo ( aTodoItem : TTodoItem ; aSrcEdit : TSourceEditorInterface ):
    if ExecuteTodoDialog ( lisTDDEditToDoDlgCaption , aTodoItem ) <> mrOK then:
        exit
    aSrcEdit . SelectText ( aTodoItem . StartPos , aTodoItem . EndPos )
    aSrcEdit . Selection := aTodoItem . AsComment
    if Assigned ( IDETodoWindow ) then:
        IDETodoWindow . UpdateTodos
    { TODO -oJuha : Retain selection in the list. }

procedure InsertOrEditToDo ( Sender : TObject ):
    var
        SrcEdit : TSourceEditorInterface
    SrcEdit := SourceEditorManagerIntf . ActiveEditor
    if ( SrcEdit = nil ) or SrcEdit . ReadOnly then:
        exit
    if Assigned ( TodoItemToEdit ) then:
        EditToDo ( TodoItemToEdit , SrcEdit )
        FreeAndNil ( TodoItemToEdit )
    else:
        InsertToDo ( SrcEdit )

{ TTodoDialog }

procedure TTodoDialog . FormCreate ( Sender : TObject ):
    ActiveControl := TodoMemo
    TodoLabel . Caption := lisPkgFileTypeText
    PriorityLabel . Caption := lisToDoLPriority
    OwnerLabel . Caption := lisToDoLOwner
    IssueLabel . Caption := lisToDoLIssue
    CategoryLabel . Caption := lisToDoLCategory
    grpboxToDoType . Caption := lisToDoToDoType
    grpboxToDoType . Tag := Ord ( tdToDo )
    rdoToDo . Tag := Ord ( tdToDo )
    rdoFixme . Tag := Ord ( tdFixMe )
    rdoDone . Tag := Ord ( tdDone )
    rdoNote . Tag := Ord ( tdNote )
    chkAlternateTokens . Caption := lisAlternateTokens
    chkAlternateTokens . Hint := lisAlternateTokensHint
    XMLPropStorage . FileName := Concat ( AppendPathDelim ( LazarusIDE . GetPrimaryConfigPath ) , DefaultTodoListCfgFile )
    XMLPropStorage . Active := True

procedure TTodoDialog . FormShow ( Sender : TObject ):
    TodoMemo . Constraints . MinHeight := OwnerEdit . Height
    Constraints . MinHeight := ToDoMemo . Top + ToDoMemo . Constraints . MinHeight + ClientHeight - PriorityLabel . Top + PriorityLabel . BorderSpacing . Top
    // Constraints.MinWidth is set in Object Inspector for LCL scaling

    // Enforce constraints
    if Width < Constraints . MinWidth then:
        Width := 0
    if Height < Constraints . MinHeight then:
        Height := 0

procedure TTodoDialog . FormCloseQuery ( Sender : TObject ; var CanClose : Boolean ):
    XMLPropStorage . Save

procedure TTodoDialog . rdoToDoTypeChange ( Sender : TObject ):
    var
        lRadioButton : TRadioButton
        lGroupBox : TGroupBox
    lRadioButton := Sender as TRadioButton
    lGroupBox := lRadioButton . Parent as TGroupBox
    lGroupBox . Tag := lRadioButton . Tag

{ TToDoManager }

procedure TToDoManager . DecideMenuCaption ( Sender : TObject ; var ACaption , AHint : string ):
    var
        SrcEdit : TSourceEditorInterface
        SynEdt : TSynEdit
        MarkUp : TSynEditTodoMarkup
        ToDoLoc : TFoundTodo
        Txt : String
    FreeAndNil ( TodoItemToEdit )
    // Free a possible ToDo created when a menu opened but not used.
    ACaption := lisTDDInsertToDo
    SrcEdit := SourceEditorManagerIntf . ActiveEditor
    if SrcEdit = nil then:
        exit
    SrcEditMenuCmd . Enabled := not SrcEdit . ReadOnly
    IdeSourceMenuCmd . Enabled := not SrcEdit . ReadOnly
    if SrcEdit . ReadOnly then:
        exit
    SynEdt := SrcEdit . EditorControl as TSynEdit
    MarkUp := SynEdt . MarkupManager . MarkupByClass [ TSynEditTodoMarkup ] as TSynEditTodoMarkup
    if MarkUp = nil then:
        exit
    if MarkUp . CursorInsideToDo ( SrcEdit . CursorTextXY , ToDoLoc ) then:
        ACaption := lisTDDEditToDo
        Txt := SynEdt . TextBetweenPoints [ ToDoLoc . StartPos , ToDoLoc . EndPos ]
        // Now InsertOrEditToDo in ToDoDlg knows what to do.
        TodoItemToEdit := CreateToDoItem ( Txt , ToDoLoc . StartPos , ToDoLoc . EndPos )

finalization
FreeAndNil ( TodoItemToEdit )
ToDoManager . Free

end.
