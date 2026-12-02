{
/***************************************************************************
                               SourceEditor.pp
                             -------------------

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
}
{ This unit builds the TSourceNotebook that the editors are held on.
  It also has a class that controls the editors (TSourceEditor)
}
unit SourceEditor

{$mode objfpc}
{$H+}

interface

{$I ide.inc}

{ $DEFINE VerboseIDECompletionBox}

// RTL + FCL
// LCL
// LazControls
// LazUtils
// codetools
// synedit
// LazEdit
// IdeIntf
// DebuggerIntf
// IdeDebugger
// IdeConfig
// IdeProject
// IDE units
uses {$IFDEF IDE_MEM_CHECK} MemCheck , {$ENDIF} SynEditMouseCmds , Classes , SysUtils , StrUtils , Types , Contnrs , Math , fgl , RegExpr , AVL_Tree , Controls , Forms , ComCtrls , StdCtrls , Graphics , Dialogs , Extctrls , Menus , LCLType , LCLIntf , ClipBrd , HelpIntfs , Messages , LMessages , ExtendedNotebook , LConvEncoding , FileUtil , LazFileUtils , LazFileCache , LazUTF8 , LazMethodList , LazLoggerBase , Translations , LazUtilities , LazTracer , LazStringUtils , BasicCodeTools , CodeBeautifier , CodeToolManager , CodeCache , SourceLog , LinkScanner , CodeTree , SourceChanger , IdentCompletionTool , DirectoryCacher , SynEditLines , SynEditStrConst , SynEditTypes , SynEdit , SynEditAutoComplete , SynEditKeyCmds , SynCompletion , SynEditMarkupHighAll , SynEditMarks , SynBeautifier , SynPluginMultiCaret , SynPluginSyncronizedEditBase , SourceSynEditor , SynExportHTML , SynHighlighterPas , SynEditMarkup , SynEditMarkupIfDef , SynBeautifierPascal , SynEditMarkupSpecialLine , LazEditTextAttributes , LazEditHighlighter , SrcEditorIntf , MenuIntf , LazIDEIntf , PackageIntf , IDEHelpIntf , IDEImagesIntf , IDEWindowIntf , ProjectIntf , MacroDefIntf , ToolBarIntf , IDEDialogs , IDECommands , EditorSyntaxHighlighterDef , IdeIntfStrConsts , EditorOptionsIntf , DbgIntfDebuggerBase , LazDebuggerIntfBaseTypes , BaseDebugManager , Debugger , IdeDebuggerStringConstants , EnvironmentOpts , IDEOptionDefs , TransferMacros , IDECmdLine , IDEProcs , IdeConfStrConsts , IdeProjectStrConsts , LazarusIDEStrConsts , EditorOptions , EnvGuiOptions , EditableProject , WordCompletion , FindReplaceDialog , IDEHelpManager , MacroPromptDlg , CodeContextForm , SrcEditHintFrm , etMessagesWnd , etSrcEditMarks , CodeMacroPrompt , CodeTemplatesDlg , CodeToolsOptions , SortSelectionDlg , EncloseSelectionDlg , EncloseIfDef , InvertAssignTool , SourceEditProcs , SourceMarks , SearchFrm , MultiPasteDlg , EditorMacroListViewer , EditorToolbarStatic , editortoolbar_options , InputhistoryWithSearchOpt , FPDocHints , MainIntf , GotoFrm

type
    TSourceNotebook = class
    TSourceEditorManager = class
    TSourceEditor = class

    TNotifyFileEvent = procedure ( Sender : TObject ; Filename : AnsiString ) of object

    TOnProcessUserCommand = procedure ( Sender : TObject ; Command : word ; var Handled : boolean ) of object
    TOnUserCommandProcessed = procedure ( Sender : TObject ; Command : word ; var Handled : boolean ) of object

    TPackageForSourceEditorEvent = function ( out APackage : TIDEPackage ; ASrcEdit : TObject ) : TLazPackageFile of object

    TPlaceBookMarkEvent = procedure ( Sender : TObject ; var Mark : TSynEditMark ) of object
    TPlaceBookMarkIdEvent = procedure ( Sender : TObject ; ID : Integer ) of object
    TBookMarkActionEvent = procedure ( Sender : TObject ; ID : Integer ; Toggle : Boolean ) of object

    TUpdateProjectFileEvent = procedure ( Sender : TObject ; AnUpdates : TSrcEditProjectUpdatesNeeded ) of object

    // for TSourcEditor.CenterCursorHoriz
    // Center X-Caret to exact middle of Screen
    // Center X-Caret to middle of Screen, but keep EOL at right border
    // Soft Center (distance to screen edge) Caret
    // Soft Center (distance to screen edge) Caret, but keep EOL at right border
    TSourceEditHCenterMode = ( hcmCenter , hcmCenterKeepEOL , hcmSoft , hcmSoftKeepEOL )

    TSourceEditCompletionForm = class ( TSynCompletionForm ):
        private
        FTextHighLightColor : TColor
        public
        property TextHighLightColor : TColor read FTextHighLightColor write FTextHighLightColor

    { TSourceEditCompletion }

    TSourceEditCompletion = class ( TSynCompletion ):
        private
        FIdentCompletionJumpToError : boolean
        ccSelection : String
        // colors for the completion form (popup form, e.g. word completion)
        FColors : TSynMarkupIdentComplWindow

        FicPopUpMenu : TPopupMenu
        FicPopUpMenuItems : array [ TIdentComplSortMethod ] of TMenuItem

        procedure ccExecute ( Sender : TObject )
        procedure ccCancel ( Sender : TObject )
        procedure ccComplete ( var Value : string ; SourceValue : string ; var SourceStart , SourceEnd : TPoint ; KeyChar : TUTF8Char ; Shift : TShiftState )
        function SynCompletionPaintItem ( const AKey : string ; ACanvas : TCanvas ; X , Y : integer ; ItemSelected : boolean ; Index : integer ) : boolean
        function SynCompletionMeasureItem ( const AKey : string ; ACanvas : TCanvas ; ItemSelected : boolean ; Index : integer ) : TPoint
        procedure ICPopUpMenuItemClick ( Sender : TObject )
        procedure SynCompletionSearchPosition ( var APosition : integer )
        procedure SynCompletionCompletePrefix ( Sender : TObject )
        procedure SynCompletionNextChar ( Sender : TObject )
        procedure SynCompletionPrevChar ( Sender : TObject )
        procedure SynCompletionKeyPress ( Sender : TObject ; var Key : Char )
        procedure SynCompletionUTF8KeyPress ( Sender : TObject ; var UTF8Key : TUTF8Char )
        procedure SynCompletionPositionChanged ( Sender : TObject )

        function InitIdentCompletionValues ( S : TStrings ) : boolean
        procedure StartShowCodeHelp
        procedure CompletionFormResized ( Sender : TObject )
        protected
        CurrentCompletionType : TCompletionType
        function Manager : TSourceEditorManager
        function GetCompletionFormClass : TSynBaseCompletionFormClass; override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        property IdentCompletionJumpToError : Boolean read FIdentCompletionJumpToError write FIdentCompletionJumpToError

    { TSourceEditorSharedValues }

    TSourceEditorSharedValues = class ( TSourceEditorSharedValuesBase ):
        private
        FSharedEditorList : TFPList
        // list of TSourceEditor sharing one TSynEdit
        function GetOtherSharedEditors ( Caller : TSourceEditor ; Index : Integer ) : TSourceEditor
        function GetSharedEditors ( Index : Integer ) : TSourceEditor
        function SynEditor : TIDESynEditor
        protected
        function GetSharedEditorsBase ( Index : Integer ) : TSourceEditorBase; override;
        public
        procedure AddSharedEditor ( AnEditor : TSourceEditor )
        procedure RemoveSharedEditor ( AnEditor : TSourceEditor )
        procedure SetActiveSharedEditor ( AnEditor : TSourceEditor )
        function SharedEditorCount : Integer; override;
        function OtherSharedEditorCount : Integer
        property SharedEditors [ Index : Integer ] : TSourceEditor read GetSharedEditors
        property OtherSharedEditors [ Caller : TSourceEditor ; Index : Integer ] : TSourceEditor read GetOtherSharedEditors
        private
        FExecutionMark : TSourceMark
        FMarksRequested : Boolean
        FMarklingsValid : boolean
        FMarksRequestedForFile : String
        function GetExecutionLine : Integer
        public
        UpdatingExecutionMark : Integer
        procedure CreateExecutionMark
        property ExecutionLine : Integer read GetExecutionLine
        // write FExecutionLine;
        property ExecutionMark : TSourceMark read FExecutionMark write FExecutionMark
        procedure SetExecutionLine ( NewLine : integer )
        property MarksRequested : Boolean read FMarksRequested write FMarksRequested
        property MarksRequestedForFile : String read FMarksRequestedForFile write FMarksRequestedForFile
        private
        FInGlobalUpdate : Integer
        FModified : boolean
        FModified2 : boolean
        FIgnoreCodeBufferLock : integer
        FEditorStampCommitedToCodetools : int64
        FCodeBuffer : TCodeBuffer
        FLinkScanners : TFPList
        // list of TLinkScanner
        FMainLinkScanner : TLinkScanner
        FLastWarnedMainLinkFilename : string
        function GetModified : Boolean
        function GetModifiedDesign : Boolean
        // pending designer changes
        procedure SetCodeBuffer ( const AValue : TCodeBuffer )
        procedure SetModified ( const AValue : Boolean )
        procedure SetModifiedDesign ( const AValue : Boolean )
        // pending designer changes
        procedure OnCodeBufferChanged ( Sender : TSourceLog ; SrcLogEntry : TSourceLogEntry )
        public
        procedure BeginGlobalUpdate
        procedure EndGlobalUpdate
        property Modified : Boolean read GetModified write SetModified
        property ModifiedDesign : Boolean read GetModifiedDesign write SetModifiedDesign
        // pending designer changes
        property IgnoreCodeBufferLock : Integer read FIgnoreCodeBufferLock
        procedure IncreaseIgnoreCodeBufferLock
        procedure DecreaseIgnoreCodeBufferLock
        function NeedsUpdateCodeBuffer : boolean
        procedure UpdateCodeBuffer
        property CodeBuffer : TCodeBuffer read FCodeBuffer write SetCodeBuffer
        // IfDef nodes
        procedure ConnectScanner ( Scanner : TLinkScanner )
        procedure DisconnectScanner ( Scanner : TLinkScanner )
        function GetMainLinkScanner ( Scan : boolean ) : TLinkScanner
        public
        constructor Create
        destructor Destroy; override;
        function Filename : string; override;

    { TSourceEditor ---
  TSourceEditor is the class that controls access for a single source editor,
  which is part of TSourceNotebook. }

    TSourceEditor = class ( TSourceEditorBase ):
        private
        FAOwner : TSourceNotebook
        FIsLocked : Boolean
        FProjectFileUpdatesNeeded : TSrcEditProjectUpdatesNeeded
        FSharedValues : TSourceEditorSharedValues
        FEditor : TIDESynEditor
        FTempCaret : TPoint
        FTempTopLine : Integer
        FEditPlugin : TETSynPlugin
        // used to update the "Messages Window"
        // when text is inserted/deleted
        FOnIfdefNodeStateRequest : TSynMarkupIfdefStateRequest
        FLastIfDefNodeScannerStep : integer
        FCodeCompletionState : record State : ( ccsReady , ccsCancelled , ccsDot , ccsOnTyping , ccsOnTypingScheduled ) ; LastTokenStartPos : TPoint ; WasDot : Boolean ; end

        FSyncroLockCount : Integer
        FPageName : string

        FPopUpMenu : TPopupMenu
        FMouseActionPopUpMenu : TPopupMenu
        FSyntaxHighlighterId , FDefaultSyntaxHighlighterId : TIdeSyntaxHighlighterID
        FDefaultSyntaxHighlighterIdFilename : string
        FErrorLine : integer
        FErrorColumn : integer
        FLineInfoNotification : TIDELineInfoNotification
        FInEditorChangedUpdating : Boolean

        FOnEditorChange : TStatusChangeEvent
        FVisible : Boolean
        FOnMouseMove : TMouseMoveEvent
        FOnMouseDown : TMouseEvent
        FOnMouseWheel : TMouseWheelEvent
        FOnKeyDown : TKeyEvent
        FOnKeyUp : TKeyEvent

        procedure EditorMouseMoved ( Sender : TObject ; Shift : TShiftState ; X , Y : Integer )
        procedure EditorMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer )
        procedure EditorMouseUp ( Sender : TObject ; {%H-} Button : TMouseButton ; {%H-} Shift : TShiftState ; {%H-} X , {%H-} Y : Integer )
        procedure EditorMouseWheel ( Sender : TObject ; Shift : TShiftState ; WheelDelta : Integer ; MousePos : TPoint ; var Handled : Boolean )
        procedure EditorKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure EditorKeyUp ( {%H-} Sender : TObject ; var {%H-} Key : Word ; {%H-} Shift : TShiftState )
        procedure EditorStatusChanged ( Sender : TObject ; {%H-} Changes : TSynStatusChanges )
        procedure EditorTextChanged ( Sender : TObject )
        procedure EditorPaste ( Sender : TObject ; var AText : String ; var AMode : TSynSelectionMode ; ALogStartPos : TPoint ; var AnAction : TSynCopyPasteAction )
        procedure EditorPlaceBookmark ( Sender : TObject ; var Mark : TSynEditMark )
        procedure EditorClearBookmark ( Sender : TObject ; var Mark : TSynEditMark )
        procedure EditorEnter ( Sender : TObject )
        procedure EditorActivateSyncro ( Sender : TObject )
        procedure EditorDeactivateSyncro ( Sender : TObject )
        procedure EditorChangeUpdating ( {%H-} ASender : TObject ; AnUpdating : Boolean )
        function GetActiveSyntaxHighlighterId : TIdeSyntaxHighlighterID
        procedure ToggleBreakpoint ( ALine : Integer )
        procedure ToggleBreakpointEnabled ( ALine : Integer )
        procedure DoShowBreakpointProps ( ALine : PtrInt )
        procedure ShowBreakpointProps ( ALine : Integer )
        function EditorHandleMouseAction ( AnAction : TSynEditMouseAction ; var {%H-} AnInfo : TSynEditMouseActionInfo ) : Boolean
        function GetCodeBuffer : TCodeBuffer
        function GetExecutionLine : integer
        function GetHasExecutionMarks : Boolean
        function GetSharedEditors ( Index : Integer ) : TSourceEditor
        procedure SetCodeBuffer ( NewCodeBuffer : TCodeBuffer )
        function GetSource : TStrings
        procedure SetIsLocked ( const AValue : Boolean )
        procedure UpdateExecutionSourceMark
        procedure UpdatePageName
        procedure SetSource ( Value : TStrings )
        function GetCurrentCursorXLine : Integer
        procedure SetCurrentCursorXLine ( num : Integer )
        function GetCurrentCursorYLine : Integer
        procedure SetCurrentCursorYLine ( num : Integer )
        Function GetInsertMode : Boolean
        procedure SetPopupMenu ( NewPopupMenu : TPopupMenu )

        function GotoLine ( Value : Integer ) : Integer

        procedure CreateEditor ( AOwner : TSourceNotebook ; AParent : TWinControl ; AReturnUpdating : boolean = False )
        procedure UpdateNoteBook ( const ANewNoteBook : TSourceNotebook ; ANewPage : TTabSheet )
        procedure SetVisible ( Value : boolean )
        procedure UnbindEditor

        procedure UpdateEditorFromCodeTools ( Force : Boolean = False )
        protected
        function GetPageCaption : string; override;
        function GetPageName : string; override;
        procedure SetPageName ( const AValue : string )
        protected
        procedure DoMultiCaretBeforeCommand ( Sender : TObject ; ACommand : TSynEditorCommand ; var AnAction : TSynMultiCaretCommandAction ; var {%H-} AFlags : TSynMultiCaretCommandFlags )
        procedure ProcessCommand ( Sender : TObject ; var Command : TSynEditorCommand ; var AChar : TUTF8Char ; {%H-} Data : pointer )
        procedure ProcessUserCommand ( Sender : TObject ; var Command : TSynEditorCommand ; var AChar : TUTF8Char ; Data : pointer )
        procedure UserCommandProcessed ( Sender : TObject ; var Command : TSynEditorCommand ; var AChar : TUTF8Char ; Data : pointer )
        function AutoCompleteChar ( Char : TUTF8Char ; var AddChar : boolean ; Category : TAutoCompleteOption ) : boolean
        function AutoBlockCompleteChar ( {%H-} Char : TUTF8Char ; var {%H-} AddChar : boolean ; Category : TAutoCompleteOption ; aTextPos : TPoint ; Line : string ) : boolean
        function AutoBlockCompleteChar ( {%H-} Char : TUTF8Char ) : boolean
        procedure AutoCompleteBlock

        procedure FocusEditor
        // called by TSourceNotebook when the Notebook page
        // changes so the editor is focused
        procedure EditorSpecialLineColor ( Sender : TObject ; const Info : TSpecialLineMarkupExInfo ; var Special : boolean ; Markup : TLazEditTextAttributeModifier )
        function RefreshEditorSettings : Boolean
        function GetModified : Boolean; override;
        function GetModifiedDesign : Boolean; override;
        procedure SetModified ( const NewValue : Boolean ); override;
        procedure SetModifiedDesign ( const NewValue : Boolean ); override;
        procedure SetSyntaxHighlighterId ( AHighlighterId : TIdeSyntaxHighlighterID )
        procedure SetSyntaxHighlighterId ( AHighlighterId : TIdeSyntaxHighlighterID ; ASkipEditorOpts : boolean )
        procedure SetErrorLine ( NewLine : integer )
        procedure SetExecutionLine ( NewLine : integer )
        function CheckIdentCompletionValidity : Boolean
        procedure StartIdentCompletionBox ( JumpToError , CanAutoComplete , CheckValidity : Boolean )
        procedure StartWordCompletionBox

        function IsFirstShared ( Sender : TObject ) : boolean

        function GetFilename : string; override;
        function GetEditorControl : TWinControl; override;
        function GetCodeToolsBuffer : TObject; override;
        Function GetReadOnly : Boolean; override;
        procedure SetReadOnly ( const NewValue : boolean ); override;
        function Manager : TSourceEditorManager
        property Visible : Boolean read FVisible write SetVisible default False
        function GetSharedValues : TSourceEditorSharedValuesBase; override;
        function IsSharedWith ( AnOtherEditor : TSourceEditor ) : Boolean
        procedure BeforeCodeBufferReplace
        procedure AfterCodeBufferReplace
        function Close : Boolean
        public
        constructor Create ( AOwner : TSourceNotebook ; AParent : TWinControl ; ASharedEditor : TSourceEditor ; AReturnUpdating : boolean )
        // codebuffer
        destructor Destroy; override;
        procedure BeginUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( ACaller : String = '' ) {$ENDIF}; override;
        procedure EndUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( ACaller : String = '' ) {$ENDIF}; override;
        procedure BeginUpdate; override;
        procedure EndUpdate; override;
        procedure BeginGlobalUpdate
        procedure EndGlobalUpdate
        procedure IncreaseIgnoreCodeBufferLock; override;
        procedure DecreaseIgnoreCodeBufferLock; override;
        // copy the source from EditorComponent
        procedure UpdateCodeBuffer; override;
        function NeedsUpdateCodeBuffer : boolean; override;
        procedure ConnectScanner ( Scanner : TLinkScanner )

        // find
        procedure StartFindAndReplace ( Replace : boolean )
        procedure AskReplace ( Sender : TObject ; const ASearch , AReplace : string ; Line , Column : integer ; out Action : TSrcEditReplaceAction ); override;
        procedure ReplaceTxtHandler ( Sender : TObject ; const ASearch , AReplace : string ; {%H-} Line , {%H-} Column : integer ; var Action : TSynReplaceAction )
        function DoFindAndReplace ( aFindText , aReplaceText : String ; anOptions : TSynSearchOptions ) : Integer
        procedure FindNextUTF8
        procedure FindPrevious
        procedure FindNextWordOccurrence ( DirectionForward : boolean )
        procedure ShowGotoLineDialog

        // dialogs
        procedure GetDialogPosition ( Width , Height : integer ; out Left , Top : integer )
        procedure ActivateHint ( const ClientPos : TPoint ; const ABaseURL , AHint : string ; AAutoShown : Boolean = True ); overload;
        // selections
        procedure ActivateHint ( ClientRect : TRect ; const ABaseURL , AHint : string ; AAutoShown : Boolean ; AMouseOffset : Boolean = True ); overload;
        function SelectionAvailable : boolean; override;
        function GetText ( OnlySelection : boolean ) : string; override;
        procedure SelectText ( const StartPos , EndPos : TPoint ); override;
        procedure InsertLine ( StartLine : Integer ; const NewText : String ; aKeepMarks : Boolean = False ); override;
        procedure ReplaceLines ( StartLine , EndLine : integer ; const NewText : string ; aKeepMarks : Boolean = False ); override;
        procedure EncloseSelection
        procedure UpperCaseSelection
        procedure LowerCaseSelection
        procedure SwapCaseSelection
        procedure TabsToSpacesInSelection
        procedure CommentSelection
        procedure UncommentSelection
        procedure ToggleCommentSelection
        procedure UpdateCommentSelection ( CommentOn , Toggle : Boolean )
        procedure ConditionalSelection
        procedure SortSelection
        procedure BreakLinesInSelection
        procedure InvertAssignment
        procedure SelectToBrace
        procedure SelectWord
        procedure SelectLine
        procedure SelectParagraph
        function CommentText ( const Txt : string ; CommentType : TCommentType ) : string
        procedure InsertCharacterFromMap
        procedure InsertLicenseNotice ( const Notice : string ; CommentType : TCommentType )
        procedure InsertGPLNotice ( CommentType : TCommentType ; Translated : boolean )
        procedure InsertLGPLNotice ( CommentType : TCommentType ; Translated : boolean )
        procedure InsertModifiedLGPLNotice ( CommentType : TCommentType ; Translated : boolean )
        procedure InsertMITNotice ( CommentType : TCommentType ; Translated : boolean )
        procedure InsertUsername
        procedure InsertDateTime
        procedure InsertChangeLogEntry
        procedure InsertCVSKeyword ( const AKeyWord : string )
        procedure InsertGUID
        procedure InsertFilename
        function GetSelEnd : Integer; override;
        function GetSelStart : Integer; override;
        procedure SetSelEnd ( const AValue : Integer ); override;
        procedure SetSelStart ( const AValue : Integer ); override;
        function GetSelection : string; override;
        procedure SetSelection ( const AValue : string ); override;
        procedure CopyToClipboard; override;
        procedure CutToClipboard; override;
        function GetBookMark ( BookMark : Integer ; out X , Y : Integer ) : Boolean; override;
        function GetBookMark ( BookMark : Integer ; out X , Y , ALeft , ATop : Integer ) : Boolean; override;
        procedure SetBookMark ( BookMark : Integer ; X , Y : Integer ; AnLeft : Integer = - 1 ; AnTop : Integer = - 1 ); override;
        procedure ExportAsHtml ( AFileName : String )

        // context help
        procedure FindHelpForSourceAtCursor
        //Smart hint
        procedure ShowSmartHintForSourceAtCursor

        // editor commands
        procedure DoEditorExecuteCommand ( EditorCommand : word ); override;
        procedure MoveToWindow ( AWindowIndex : Integer ); override;
        procedure CopyToWindow ( AWindowIndex : Integer ); override;
        function GetCodeAttributeName ( LogXY : TPoint ) : String

        // used to get the word at the mouse cursor
        function CurrentWordLogStartOrCaret : TPoint
        function GetWordFromCaret ( const ACaretPos : TPoint ) : String
        function GetWordAtCurrentCaret : String
        function GetOperandFromCaret ( const ACaretPos : TPoint ) : String
        function GetOperandAtCurrentCaret : String
        function CaretInSelection ( const ACaretPos : TPoint ) : Boolean

        // cursor
        procedure CenterCursor ( SoftCenter : Boolean = False )
        // vertical
        procedure CenterCursorHoriz ( HCMode : TSourceEditHCenterMode )
        // horiz
        function TextToScreenPosition ( const Position : TPoint ) : TPoint; override;
        function ScreenToTextPosition ( const Position : TPoint ) : TPoint; override;
        function ScreenToPixelPosition ( const Position : TPoint ) : TPoint; override;
        function GetCursorScreenXY : TPoint; override;
        function GetCursorTextXY : TPoint; override;
        procedure SetCursorScreenXY ( const AValue : TPoint ); override;
        procedure SetCursorTextXY ( const AValue : TPoint ); override;
        function GetBlockBegin : TPoint; override;
        function GetBlockEnd : TPoint; override;
        procedure SetBlockBegin ( const AValue : TPoint ); override;
        procedure SetBlockEnd ( const AValue : TPoint ); override;
        function GetLinesInWindow : Integer; override;
        function GetTopLine : Integer; override;
        procedure SetTopLine ( const AValue : Integer ); override;
        function CursorInPixel : TPoint; override;
        function IsCaretOnScreen ( ACaret : TPoint ; UseSoftCenter : Boolean = False ) : Boolean

        // text
        procedure MultiPasteText
        function SearchReplace ( const ASearch , AReplace : string ; SearchOptions : TSrcEditSearchOptions ) : integer; override;
        function GetSourceText : string; override;
        procedure SetSourceText ( const AValue : string ); override;
        function LineCount : Integer; override;
        function WidthInChars : Integer; override;
        function HeightInLines : Integer; override;
        function CharWidth : integer; override;
        function GetLineText : string; override;
        procedure SetLineText ( const AValue : string ); override;
        function GetLines : TStrings; override;
        // context
        procedure SetLines ( const AValue : TStrings ); override;
        function GetProjectFile : TLazProjectFile; override;
        procedure UpdateProjectFile ( AnUpdates : TSrcEditProjectUpdatesNeeded = [ ] ); override;
        function GetDesigner ( LoadForm : boolean ) : TIDesigner; override;
        function CanShowCodeContext : boolean
        procedure SetIfdefNodeState ( ALinePos , AstartPos : Integer ; AState : TSynMarkupIfdefNodeState )

        // notebook
        procedure Activate
        function PageIndex : integer
        function IsActiveOnNoteBook : boolean
        procedure CheckActiveWindow

        // debugging
        procedure DoRequestExecutionMarks ( {%H-} Data : PtrInt )
        procedure FillExecutionMarks
        procedure ClearExecutionMarks
        procedure LineInfoNotificationChange ( const {%H-} ASender : TObject ; const ASource : String )
        function SourceToDebugLine ( aLinePos : Integer ) : Integer
        function DebugToSourceLine ( aLinePos : Integer ) : Integer; override;
        property OnIfdefNodeStateRequest : TSynMarkupIfdefStateRequest read FOnIfdefNodeStateRequest write FOnIfdefNodeStateRequest
        public
        // properties
        property CodeBuffer : TCodeBuffer read GetCodeBuffer write SetCodeBuffer
        property CurrentCursorXLine : Integer read GetCurrentCursorXLine write SetCurrentCursorXLine
        property CurrentCursorYLine : Integer read GetCurrentCursorYLine write SetCurrentCursorYLine
        property EditorComponent : TIDESynEditor read FEditor
        property ErrorLine : integer read FErrorLine write SetErrorLine
        property ExecutionLine : integer read GetExecutionLine write SetExecutionLine
        property HasExecutionMarks : Boolean read GetHasExecutionMarks
        property InsertMode : Boolean read GetInsertmode
        property OnEditorChange : TStatusChangeEvent read FOnEditorChange write FOnEditorChange
        property OnMouseMove : TMouseMoveEvent read FOnMouseMove write FOnMouseMove
        property OnMouseDown : TMouseEvent read FOnMouseDown write FOnMouseDown
        property OnMouseWheel : TMouseWheelEvent read FOnMouseWheel write FOnMouseWheel
        property OnKeyDown : TKeyEvent read FOnKeyDown write FOnKeyDown
        property OnKeyUp : TKeyEvent read FOnKeyUp write FOnKeyUp
        property Owner : TSourceNotebook read FAOwner
        property PageName : string read GetPageName write SetPageName
        property PopupMenu : TPopupMenu read FPopUpMenu write SetPopUpMenu
        property ReadOnly : Boolean read GetReadOnly write SetReadOnly
        property Source : TStrings read GetSource write SetSource
        property SourceNotebook : TSourceNotebook read FAOwner
        property SyntaxHighlighterId : TIdeSyntaxHighlighterID read fSyntaxHighlighterId write SetSyntaxHighlighterId
        property ActiveSyntaxHighlighterId : TIdeSyntaxHighlighterID read GetActiveSyntaxHighlighterId
        procedure UpdateDefaultDefaultSyntaxHighlighterId ( AForce : boolean = False )
        property SyncroLockCount : Integer read FSyncroLockCount
        function SharedEditorCount : Integer
        property SharedEditors [ Index : Integer ] : TSourceEditor read GetSharedEditors
        property SharedValues : TSourceEditorSharedValues read FSharedValues
        property IsLocked : Boolean read FIsLocked write SetIsLocked

    //============================================================================

    { TSourceNotebook }

    TJumpHistoryAction = ( jhaBack , jhaForward , jhaViewWindow )
    TCloseSrcEditorOption = ( ceoCloseOthers , ceoCloseOthersOnRightSide )
    TCloseSrcEditorOptions = set of TCloseSrcEditorOption

    TOnJumpToHistoryPoint = procedure ( out NewCaretXY : TPoint ; out NewTopLine : integer ; out DestEditor : TSourceEditor ; Action : TJumpHistoryAction ) of object
    TOnAddJumpPoint = procedure ( ACaretXY : TPoint ; ATopLine : integer ; AEditor : TSourceEditor ; DeleteForwardHistory : boolean ) of object
    TOnMovingPage = procedure ( Sender : TObject ; OldPageIndex , NewPageIndex : integer ) of object
    TOnCloseSrcEditor = procedure ( Sender : TObject ; ACloseOptions : TCloseSrcEditorOptions ) of object
    TOnShowHintForSource = procedure ( SrcEdit : TSourceEditor ; CaretPos : TPoint ; AutoShown : Boolean ) of object
    TOnInitIdentCompletion = procedure ( Sender : TObject ; JumpToError : boolean ; out Handled , Abort : boolean ) of object
    TSrcEditPopupMenuEvent = procedure ( const AddMenuItemProc : TAddMenuItemProc ) of object
    TOnShowCodeContext = procedure ( JumpToError : boolean ; out Abort : boolean ) of object
    TOnGetIndentEvent = function ( Sender : TObject ; Editor : TSourceEditor ; LogCaret , OldLogCaret : TPoint ; FirstLinePos , LinesCount : Integer ; Reason : TSynEditorCommand ; SetIndentProc : TSynBeautifierSetIndentProc ) : boolean of object

    TSourceNotebookState = ( snIncrementalFind , snWarnedFont , snUpdateStatusBarNeeded , snNotebookPageChangedNeeded )
    TSourceNotebookStates = set of TSourceNotebookState

    TSourceNotebookUpdateFlag = ( ufPageNames , ufTabsAndPage , ufStatusBar , ufProjectFiles , ufFocusEditor , ufActiveEditorChanged , ufPageIndexChanged )
    TSourceNotebookUpdateFlags = set of TSourceNotebookUpdateFlag

    TBrowseEditorTabHistoryDialog = class

    { TSourceEditorStatusPanel }

    TSourceEditorStatusPanel = class ( TSourceEditorStatusPanelInterface ):
        private
        FPanel : TStatusPanel
        FSrcNotebook : TSourceNotebook
        FVisible : Boolean
        FWidth : integer

        procedure SetRealWidth ( AWidth : integer )
        protected
        function GetAlignment : TAlignment; override;
        function GetBevel : TStatusPanelBevel; override;
        function GetBidiMode : TBiDiMode; override;
        function GetHeight : integer; override;
        function GetScreenBounds : TRect; override;
        function GetText : string; override;
        function GetVisible : boolean; override;
        function GetWidth : integer; override;
        procedure SetAlignment ( AValue : TAlignment ); override;
        procedure SetBevel ( AValue : TStatusPanelBevel ); override;
        procedure SetBidiMode ( AValue : TBiDiMode ); override;
        procedure SetText ( AValue : string ); override;
        procedure SetOnDrawPanel ( AValue : TDrawSourceEditPanelEvent ); override;
        procedure SetVisible ( AValue : boolean ); override;
        public
        destructor Destroy; override;
        function RequestWidth ( AWidth : Integer ) : Integer; override;

    { TSourceEditorStatusPanelList }

    TSourceEditorStatusPanelList = class ( specialize TFPGObjectList < TSourceEditorStatusPanel > ):
        public
        function GetItemForPanel ( APanel : TStatusPanel ) : TSourceEditorStatusPanel

    { TSrcEditTabSheet }

    TSrcEditTabSheet = class ( TTabSheet ):
        public
        function IsControlVisible : Boolean; override;

    { TSrcEditExtendedNotebook }

    TSrcEditExtendedNotebook = class ( TExtendedNotebook ):
        protected
        function GetPageClass : TCustomPageClass; override;
        function ChildClassAllowed ( ChildClass : TClass ) : boolean; override;

    { TSourceNotebook }

    TSourceNotebook = class ( TSourceEditorWindowInterface ):
        GoToLineMenuItem : TMenuItem
        CopyFullPathMenuItem : TMenuItem
        OpenFolderMenuItem : TMenuItem
        StatusPopUpMenu : TPopupMenu
        StatusBar : TStatusBar
        procedure FormMouseUp ( Sender : TObject ; {%H-} Button : TMouseButton ; {%H-} Shift : TShiftState ; {%H-} X , {%H-} Y : Integer )
        procedure FormResize ( Sender : TObject )
        procedure GoToLineMenuItemClick ( Sender : TObject )
        procedure CopyFullPathMenuItemClick ( Sender : TObject )
        procedure OpenFolderMenuItemClick ( Sender : TObject )
        procedure StatusBarClick ( Sender : TObject )
        procedure StatusBarDblClick ( Sender : TObject )
        procedure StatusBarContextPopup ( Sender : TObject ; MousePos : TPoint ; var {%H-} Handled : Boolean )
        procedure StatusBarDrawPanel ( {%H-} AStatusBar : TStatusBar ; APanel : TStatusPanel ; const ARect : TRect )
        private
        //procedure CompleteCodeMenuItemClick(Sender: TObject);
        procedure DbgPopUpMenuPopup ( Sender : TObject )
        //procedure EditorLockClicked(Sender: TObject);
        procedure EncodingClicked ( Sender : TObject )
        //procedure ExtractProcMenuItemClick(Sender: TObject);
        //procedure FindOverloadsMenuItemClick(Sender: TObject);
        procedure HighlighterClicked ( Sender : TObject )
        //procedure InsertCharacter(const C: TUTF8Char);
        //procedure InvertAssignmentMenuItemClick(Sender: TObject);
        procedure LineEndingClicked ( Sender : TObject )
        //procedure MakeResourceStringMenuItemClick(Sender: TObject);
        procedure NotebookPageChanged ( Sender : TObject )
        procedure NotebookShowTabHint ( Sender : TObject ; HintInfo : PHintInfo )
        procedure PopupMenuOpenFile ( Sender : TObject )
        procedure PopupOpenPackageFile ( Sender : TObject )
        procedure PopupOpenProjectInsp ( Sender : TObject )
        procedure OpenAtCursorClicked ( Sender : TObject )
        //procedure RenameIdentifierMenuItemClick(Sender: TObject);
        //procedure ShowAbstractMethodsMenuItemClick(Sender: TObject);
        //procedure ShowEmptyMethodsMenuItemClick(Sender: TObject);
        //procedure ShowUnusedUnitsMenuItemClick(Sender: TObject);
        procedure SourceNotebookDropFiles ( Sender : TObject ; const FileNames : array of String )
        procedure SrcEditMenuCopyToExistingWindowClicked ( Sender : TObject )
        procedure SrcEditMenuFindInWindowClicked ( Sender : TObject )
        procedure SrcEditMenuMoveToExistingWindowClicked ( Sender : TObject )
        procedure SrcPopUpMenuPopup ( Sender : TObject )
        procedure TabPopUpMenuPopup ( Sender : TObject )
        private
        FNotebook : TSrcEditExtendedNotebook
        FBaseCaption : String
        FIsClosing : Boolean
        FSrcEditsSortedForFilenames : TAvlTree
        // TSourceEditorInterface sorted for Filename
        TabPopUpMenu , SrcPopUpMenu , DbgPopUpMenu : TPopupMenu

        FStatusPanels : TSourceEditorStatusPanelList
        procedure ApplyPageIndex
        procedure ExecuteEditorItemClick ( Sender : TObject )
        procedure CalculateStatusBarSizes
        public
        procedure DeleteBreakpointClicked ( Sender : TObject )
        procedure ToggleBreakpointClicked ( Sender : TObject )
        procedure ToggleBreakpointEnabledClicked ( Sender : TObject )
        procedure ShowBreakpointPropsClicked ( Sender : TObject )
        private
        FManager : TSourceEditorManager
        FUpdateLock , FFocusLock , fAutoFocusLock : Integer
        FUpdateFlags : TSourceNotebookUpdateFlags
        FPageIndex : Integer
        FIncrementalSearchPos : TPoint
        // last set position
        fIncrementalSearchStartPos : TPoint
        // position where to start searching
        FIncrementalSearchStr , FIncrementalFoundStr : string
        FIncrementalSearchBackwards : Boolean
        FIncrementalSearchEditor : TSourceEditor
        // editor with active search (MWE:shouldnt all FIncrementalSearch vars go to that editor ?)
        FLastCodeBuffer : TCodeBuffer
        FProcessingCommand : boolean
        FSourceEditorList : TFPList
        // list of TSourceEditor
        FHistoryList : TFPList
        // list of TSourceEditor page order for when a window closes
        FHistoryDlg : TBrowseEditorTabHistoryDialog
        FStopBtnIdx : Integer
        FOnEditorPageCaptionUpdate : TMethodList
        private
        FUpdateTabAndPageTimer : TTimer
        FWindowID : Integer
        // PopupMenu
        procedure BuildPopupMenu
        //forwarders to FNoteBook
        function GetNoteBookPage ( Index : Integer ) : TTabSheet
        function GetNotebookPages : TStrings
        function GetPageCount : Integer
        function GetPageIndex : Integer
        procedure SetPageIndex ( AValue : Integer )

        procedure UpdateHighlightMenuItems ( SrcEdit : TSourceEditor )
        procedure UpdateLineEndingMenuItems ( SrcEdit : TSourceEditor )
        procedure UpdateEncodingMenuItems ( SrcEdit : TSourceEditor )
        procedure RemoveUserDefinedMenuItems
        function AddUserDefinedPopupMenuItem ( const NewCaption : string ; const NewEnabled : boolean ; const NewOnClick : TNotifyEvent ) : TIDEMenuItem
        procedure RemoveContextMenuItems
        function AddContextPopupMenuItem ( const NewCaption : string ; const NewEnabled : boolean ; const NewOnClick : TNotifyEvent ) : TIDEMenuItem

        // Incremental Search
        procedure UpdateActiveEditColors ( AEditor : TSynEdit )
        procedure SetIncrementalSearchStr ( const AValue : string )
        procedure IncrementalSearch ( ANext , ABackward : Boolean )
        procedure UpdatePageNames
        procedure UpdateProjectFiles ( ACurrentEditor : TSourceEditor = nil )
        procedure UpdateDefaultDefaultSyntaxHighlighterId

        property NoteBookPage [ Index : Integer ] : TTabSheet read GetNoteBookPage
        procedure NoteBookInsertPage ( Index : Integer ; const S : string )
        procedure NoteBookDeletePage ( APageIndex : Integer )
        procedure UpdateTabsAndPageTitle
        procedure UpdateTabsAndPageTimeReached ( Sender : TObject )
        procedure CallOnEditorPageCaptionUpdate ( Sender : TObject )
        protected
        function NoteBookIndexOfPage ( APage : TTabSheet ) : Integer
        procedure DragOver ( Source : TObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean ); override;
        procedure DragCanceled; override;
        procedure DoActiveEditorChanged
        function GetHistoryDlg : TBrowseEditorTabHistoryDialog
        protected
        States : TSourceNotebookStates
        procedure Activate; override;
        procedure CreateNotebook
        function NewSE ( Pagenum : Integer ; NewPagenum : Integer = - 1 ; ASharedEditor : TSourceEditor = nil ; ATabCaption : String = '' ; AReturnUpdating : boolean = False ) : TSourceEditor
        procedure AcceptEditor ( AnEditor : TSourceEditor ; SendEvent : Boolean = False )
        procedure ReleaseEditor ( AnEditor : TSourceEditor ; SendEvent : Boolean = False )
        procedure EditorChanged ( Sender : TObject ; Changes : TSynStatusChanges )
        procedure DoClose ( var CloseAction : TCloseAction ); override;
        procedure DoShow; override;
        procedure DoHide; override;
        function GetWindowID : Integer; override;
        function GetStatusPanel ( AnOwner : TClass ; AnIdx : integer ) : TSourceEditorStatusPanelInterface; override;
        function GetStatusPanelTagged ( AnOwner : TClass ; ATag : PtrUInt ; AnIdx : integer ) : TSourceEditorStatusPanelInterface; override;
        protected
        function GetActiveCompletionPlugin : TSourceEditorCompletionPlugin; override;
        function GetBaseCaption : String; override;
        function GetCompletionPlugins ( Index : integer ) : TSourceEditorCompletionPlugin; override;
        function CanShowEditorHint : Boolean
        procedure EditorMouseMove ( Sender : TObject ; {%H-} Shift : TShiftstate ; {%H-} X , {%H-} Y : Integer )
        procedure EditorMouseDown ( Sender : TObject ; {%H-} Button : TMouseButton ; {%H-} Shift : TShiftstate ; {%H-} X , {%H-} Y : Integer )
        function EditorGetIndent ( Sender : TObject ; Editor : TObject ; LogCaret , OldLogCaret : TPoint ; FirstLinePos , LastLinePos : Integer ; Reason : TSynEditorCommand ; SetIndentProc : TSynBeautifierSetIndentProc ) : Boolean
        procedure EditorKeyDown ( Sender : TObject ; var {%H-} Key : Word ; {%H-} Shift : TShiftState )
        procedure EditorKeyUp ( Sender : TObject ; var {%H-} Key : Word ; {%H-} Shift : TShiftState )
        procedure EditorMouseWheel ( Sender : TObject ; {%H-} Shift : TShiftState ; {%H-} WheelDelta : Integer ; {%H-} MousePos : TPoint ; var {%H-} Handled : Boolean )

        procedure NotebookMouseDown ( Sender : TObject ; Button : TMouseButton ; {%H-} Shift : TShiftState ; X , Y : Integer )
        procedure NotebookMouseUp ( Sender : TObject ; Button : TMouseButton ; {%H-} Shift : TShiftState ; X , Y : Integer )
        procedure NotebookDragDropEx ( Sender , Source : TObject ; OldIndex , NewIndex : Integer ; CopyDrag : Boolean ; var Done : Boolean )
        procedure NotebookDragOverEx ( Sender , Source : TObject ; OldIndex , NewIndex : Integer ; CopyDrag : Boolean ; var Accept : Boolean )
        procedure NotebookDragOver ( Sender , Source : TObject ; {%H-} X , {%H-} Y : Integer ; State : TDragState ; var Accept : Boolean )
        procedure NotebookEndDrag ( Sender , {%H-} Target : TObject ; {%H-} X , {%H-} Y : Integer )

        procedure OnApplicationDeactivate ( Sender : TObject )
        procedure ShowSynEditHint ( const MousePos : TPoint )

        procedure NextEditor
        procedure PrevEditor
        procedure MoveEditorLeft ( CurrentPageIndex : integer )
        procedure MoveEditorRight ( CurrentPageIndex : integer )
        procedure MoveActivePageLeft
        procedure MoveActivePageRight
        procedure MoveEditorFirst ( CurrentPageIndex : integer )
        procedure MoveEditorLast ( CurrentPageIndex : integer )
        procedure MoveActivePageFirst
        procedure MoveActivePageLast
        procedure GotoNextWindow ( Backward : Boolean = False )
        procedure GotoNextSharedEditor ( Backward : Boolean = False )
        procedure MoveEditorNextWindow ( Backward : Boolean = False ; Copy : Boolean = False )
        procedure CopyEditor ( OldPageIndex , NewWindowIndex , NewPageIndex : integer ; Focus : Boolean = False )

        function GetActiveEditor : TSourceEditorInterface; override;
        procedure SetActiveEditor ( const AValue : TSourceEditorInterface ); override;
        procedure SetBaseCaption ( AValue : String ); override;
        function GetItems ( Index : integer ) : TSourceEditorInterface; override;
        function GetEditors ( Index : integer ) : TSourceEditor

        property Manager : TSourceEditorManager read FManager

        procedure BeginAutoFocusLock
        procedure EndAutoFocusLock
        protected
        procedure CloseTabClicked ( Sender : TObject )
        procedure CloseClicked ( Sender : TObject ; CloseOptions : TCloseSrcEditorOptions = [ ] )
        procedure ToggleFormUnitClicked ( Sender : TObject )
        procedure ToggleObjectInspClicked ( Sender : TObject )

        procedure IncUpdateLockInternal
        procedure DecUpdateLockInternal

        // editor page history
        procedure HistorySetMostRecent ( APage : TTabSheet )
        procedure HistoryRemove ( APage : TTabSheet )
        function HistoryGetTopPageIndex : Integer

        // incremental find
        procedure BeginIncrementalFind
        procedure EndIncrementalFind
        property IncrementalSearchStr : string read FIncrementalSearchStr write SetIncrementalSearchStr

        procedure StartShowCodeContext ( JumpToError : boolean )

        // paste and copy
        procedure CutClicked ( Sender : TObject )
        procedure CopyClicked ( Sender : TObject )
        procedure PasteClicked ( Sender : TObject )

        procedure ReloadEditorOptions
        procedure CheckFont

        public
        procedure AddUpdateEditorPageCaptionHandler ( AEvent : TNotifyEvent ; const AsLast : Boolean = True ); override;
        procedure RemoveUpdateEditorPageCaptionHandler ( AEvent : TNotifyEvent ); override;
        procedure ProcessParentCommand ( Sender : TObject ; var Command : TSynEditorCommand ; var {%H-} AChar : TUTF8Char ; {%H-} Data : pointer ; var Handled : boolean )
        procedure ParentCommandProcessed ( Sender : TObject ; var Command : TSynEditorCommand ; var {%H-} AChar : TUTF8Char ; {%H-} Data : pointer ; var Handled : boolean )
        public
        constructor Create ( AOwner : TComponent ); override; overload;
        constructor Create ( AOwner : TComponent ; AWindowID : Integer ); overload;
        destructor Destroy; override;
        function EditorCount : integer
        function IndexOfEditor ( aEditor : TSourceEditorInterface ) : integer
        function Count : integer; override;
        function SourceEditorIntfWithFilename ( const Filename : string ) : TSourceEditorInterface; override;
        function FindSourceEditorWithPageIndex ( APageIndex : integer ) : TSourceEditor
        function FindPageWithEditor ( ASourceEditor : TSourceEditor ) : integer
        function FindSourceEditorWithEditorComponent ( EditorComp : TComponent ) : TSourceEditor
        function GetActiveSE : TSourceEditor
        { $note deprecate and use SetActiveEditor}
        procedure CheckCurrentCodeBufferChanged
        function IndexOfEditorInShareWith ( AnOtherEditor : TSourceEditorInterface ) : Integer; override;
        procedure MoveEditor ( OldPageIndex , NewPageIndex : integer )
        procedure MoveEditor ( OldPageIndex , NewWindowIndex , NewPageIndex : integer )
        procedure AddControlToEditor ( aSourceEditor : TSourceEditorInterface ; aControl : TControl ; aAlign : TAlign ); override;
        procedure UpdateCaption
        procedure UpdateStatusBar
        function AddStatusPanel ( AnOwner : TClass ; ATag : PtrUInt = 0 ) : TSourceEditorStatusPanelInterface; override;
        function StatusPanelCount ( AnOwner : TClass ) : integer; override;
        function StatusPanelTaggedCount ( AnOwner : TClass ; ATag : PtrUInt ) : integer; override;
        procedure ClearExecutionLines
        procedure ClearExecutionMarks

        // new, close, focus
        function NewFile ( const NewShortName : String ; ASource : TCodeBuffer ; FocusIt : boolean ; AShareEditor : TSourceEditor = nil ) : TSourceEditor
        procedure CloseFile ( APageIndex : integer )
        procedure FocusEditor
        function GetCapabilities : TCTabControlCapabilities
        procedure IncUpdateLock; override;
        procedure DecUpdateLock; override;
        public
        property Editors [ Index : integer ] : TSourceEditor read GetEditors
        // !!! not ordered for PageIndex
        // forwarders to the FNotebook
        property PageIndex : Integer read GetPageIndex write SetPageIndex
        property PageCount : Integer read GetPageCount
        property NotebookPages : TStrings read GetNotebookPages

    { TBrowseEditorTabHistoryDialog }

    TBrowseEditorTabHistoryDialog = class ( TForm ):
        private
        FNotebook : TSourceNotebook
        FEditorList : TListBox

        procedure MoveInList ( aForward : Boolean )
        protected
        procedure KeyDown ( var Key : Word ; Shift : TShiftState ); override;
        procedure KeyUp ( var Key : Word ; Shift : TShiftState ); override;
        procedure DoCreate; override;
        public
        procedure Show ( aForward : Boolean ); reintroduce;

    TSrcEditMangerHandlerType = ( semhtCopyPaste )
    TSrcEditManagerUpdateFlag = ( ufMgrActiveEditorChanged , ufShowWindowOnTop , ufShowWindowOnTopFocus )
    TSrcEditManagerUpdateFlags = set of TSrcEditManagerUpdateFlag

    { TSourceEditorManagerBase }
    (* Implement all Methods with the Interface types *)

    TSourceEditorManagerBase = class ( TSourceEditorManagerInterface ):
        private
        FActiveWindow : TSourceNotebook
        FSourceWindowList : TFPList
        FSourceWindowByFocusList : TFPList
        FUpdateLock : Integer
        FActiveEditorLock : Integer
        FAutoFocusLock : Integer
        FUpdateFlags : TSrcEditManagerUpdateFlags
        FShowTabs : Boolean
        procedure FreeSourceWindows
        function GetActiveSourceWindowIndex : integer
        function GetSourceWindowByLastFocused ( Index : Integer ) : TSourceEditorWindowInterface
        procedure SetActiveSourceWindowIndex ( const AValue : integer )
        protected
        fProducers : TFPList
        // list of TSourceMarklingProducer
        FChangeNotifyLists : Array [ TsemChangeReason ] of TMethodList
        FHandlers : array [ TSrcEditMangerHandlerType ] of TMethodList
        FChangesQueuedForMsgWnd : TETMultiSrcChanges
        // source editor changes waiting to be applied to the Messages window
        function GetActiveSourceWindow : TSourceEditorWindowInterface; override;
        procedure SetActiveSourceWindow ( const AValue : TSourceEditorWindowInterface ); override;
        function GetSourceWindows ( Index : integer ) : TSourceEditorWindowInterface; override;
        procedure DoWindowFocused ( {%H-} AWindow : TSourceNotebook )
        // Includes Focus to ChildControl (aka Activated)
        function GetActiveEditor : TSourceEditorInterface; override;
        procedure SetActiveEditor ( const AValue : TSourceEditorInterface ); override;
        procedure DoActiveEditorChanged
        procedure DoEditorStatusChanged ( AEditor : TSourceEditor )
        procedure DoEditorTextChanged ( AEditor : TSourceEditor )
        function GetSourceEditors ( Index : integer ) : TSourceEditorInterface; override;
        function GetUniqueSourceEditors ( Index : integer ) : TSourceEditorInterface; override;
        function GetMarklingProducers ( Index : integer ) : TSourceMarklingProducer; override;
        procedure SyncMessageWnd ( Sender : TObject )
        procedure DoWindowShow ( AWindow : TSourceNotebook )
        procedure DoWindowHide ( AWindow : TSourceNotebook )
        function GetShowTabs : Boolean; override;
        procedure SetShowTabs ( const AShowTabs : Boolean ); override;
        public
        procedure BeginAutoFocusLock
        procedure EndAutoFocusLock
        function HasAutoFocusLock : Boolean
        // Windows
        function SourceWindowWithEditor ( const AEditor : TSourceEditorInterface ) : TSourceEditorWindowInterface; override;
        function SourceWindowCount : integer; override;
        function IndexOfSourceWindow ( AWindow : TSourceEditorWindowInterface ) : integer
        property ActiveSourceWindowIndex : integer read GetActiveSourceWindowIndex write SetActiveSourceWindowIndex
        function IndexOfSourceWindowByLastFocused ( AWindow : TSourceEditorWindowInterface ) : integer
        property SourceWindowByLastFocused [ Index : Integer ] : TSourceEditorWindowInterface read GetSourceWindowByLastFocused
        // Editors
        function SourceEditorIntfWithFilename ( const Filename : string ) : TSourceEditorInterface; override;
        function SourceEditorCount : integer; override;
        // Settings
        function UniqueSourceEditorCount : integer; override;
        function GetEditorControlSettings ( EditControl : TControl ) : boolean; override;
        function GetHighlighterSettings ( Highlighter : TLazEditCustomHighlighter ) : boolean; override;
        private
        // Completion Plugins
        FCompletionPlugins : TFPList
        FDefaultCompletionForm : TSourceEditCompletion
        FActiveCompletionPlugin : TSourceEditorCompletionPlugin
        function GetDefaultCompletionForm : TSourceEditCompletion
        procedure FreeCompletionPlugins
        function GetScreenRectForToken ( AnEditor : TCustomSynEdit ; PhysColumn , PhysRow , EndColumn : Integer ) : TRect
        protected
        CodeToolsToSrcEditTimer : TTimer
        function GetActiveCompletionPlugin : TSourceEditorCompletionPlugin; override;
        function GetCompletionBoxPosition : integer; override;
        function GetCompletionPlugins ( Index : integer ) : TSourceEditorCompletionPlugin; override;
        function GetDefaultSynCompletionForm : TCustomForm; override;
        function GetSynCompletionLinesInWindow : integer; override;
        procedure SetSynCompletionLinesInWindow ( LineCnt : integer ); override;
        function FindIdentCompletionPlugin ( SrcEdit : TSourceEditor ; JumpToError : boolean ; var s : string ; var BoxX , BoxY : integer ; var UseWordCompletion : boolean ) : boolean
        property DefaultCompletionForm : TSourceEditCompletion read GetDefaultCompletionForm
        public
        // Completion Plugins
        function CompletionPluginCount : integer; override;
        procedure DeactivateCompletionForm; override;
        procedure RegisterCompletionPlugin ( Plugin : TSourceEditorCompletionPlugin ); override;
        procedure UnregisterCompletionPlugin ( Plugin : TSourceEditorCompletionPlugin ); override;
        protected
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        procedure IncUpdateLockInternal
        procedure DecUpdateLockInternal
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure RegisterChangeEvent ( AReason : TsemChangeReason ; AHandler : TNotifyEvent ); override;
        procedure UnRegisterChangeEvent ( AReason : TsemChangeReason ; AHandler : TNotifyEvent ); override;
        procedure RegisterCopyPasteEvent ( AHandler : TSemCopyPasteEvent ); override;
        // producers
        procedure UnRegisterCopyPasteEvent ( AHandler : TSemCopyPasteEvent ); override;
        function MarklingProducerCount : integer; override;
        procedure RegisterMarklingProducer ( aProducer : TSourceMarklingProducer ); override;
        procedure UnregisterMarklingProducer ( aProducer : TSourceMarklingProducer ); override;
        procedure InvalidateMarklingsOfAllFiles ( aProducer : TSourceMarklingProducer ); override;
        procedure InvalidateMarklings ( aProducer : TSourceMarklingProducer ; aFilename : string ); override;
        public
        procedure IncUpdateLock
        procedure DecUpdateLock
        procedure ShowActiveWindowOnTop ( Focus : Boolean = False ); override;
        private
        FMacroRecorder : TIdeEditorMacro
        FOnCurrentCodeBufferChanged : TNotifyEvent
        procedure DoMacroRecorderState ( Sender : TObject )
        public
        // codetools
        property OnCurrentCodeBufferChanged : TNotifyEvent read FOnCurrentCodeBufferChanged write FOnCurrentCodeBufferChanged

    TJumpToSectionType = ( jmpInterface , jmpInterfaceUses , jmpImplementation , jmpImplementationUses , jmpInitialization )
    TJumpToProcedureType = ( jmpHeader , jmpBegin )

    TSourceEditorHintWindowManager = class ( TIDEHintWindowManager ):
        private
        FManager : TSourceEditorManager
        FAutoShown : Boolean
        FAutoHintMousePos : TPoint
        FAutoHintTimer : TIdleTimer
        FAutoHideHintTimer : TTimer
        FLastHint : string
        FScreenRect : TRect

        procedure HintTimer ( Sender : TObject )
        procedure HideHintTimer ( Sender : TObject )
        public
        procedure ActivateHint ( const ScreenRect : TRect ; const ABaseURL , AHint : string ; AAutoShown : Boolean = True ; AMouseOffset : Boolean = True ); overload;
        procedure ActivateHint ( const ScreenPos : TPoint ; const ABaseURL , AHint : string ; AAutoShown : Boolean = True ; AMouseOffset : Boolean = True ); overload;
        procedure HideAutoHintAfterMouseMoved
        procedure HideAutoHint
        procedure UpdateHintTimer
        public
        constructor Create ( AManager : TSourceEditorManager )
        destructor Destroy; override;
        public
        property AutoHintTimer : TIdleTimer read FAutoHintTimer

    { TSourceEditorManager }
    (* Reintroduce all Methods with the final types *)

    TSourceEditorManager = class ( TSourceEditorManagerBase ):
        private
        procedure DoConfigureEditorToolbar ( Sender : TObject )
        function GetActiveSourceNotebook : TSourceNotebook
        function GetActiveSrcEditor : TSourceEditor
        function GetSourceEditorsByPage ( WindowIndex , PageIndex : integer ) : TSourceEditor
        function GetSourceNbByLastFocused ( Index : Integer ) : TSourceNotebook
        function GetSrcEditors ( Index : integer ) : TSourceEditor
        procedure SetActiveSourceNotebook ( const AValue : TSourceNotebook )
        function GetSourceNotebook ( Index : integer ) : TSourceNotebook
        procedure SetActiveSrcEditor ( const AValue : TSourceEditor )
        procedure SrcEditMenuProcedureJumpGetCaption ( Sender : TObject ; var ACaption , {%H-} AHint : string )
        public
        // Windows
        function SourceWindowWithEditor ( const AEditor : TSourceEditorInterface ) : TSourceNotebook; reintroduce;
        property SourceWindows [ Index : integer ] : TSourceNotebook read GetSourceNotebook
        // reintroduce
        property ActiveSourceWindow : TSourceNotebook read GetActiveSourceNotebook write SetActiveSourceNotebook
        // reintroduce
        function ActiveOrNewSourceWindow : TSourceNotebook
        function NewSourceWindow : TSourceNotebook
        procedure CreateSourceWindow ( Sender : TObject ; aFormName : string ; var AForm : TCustomForm ; DoDisableAutoSizing : boolean )
        procedure GetDefaultLayout ( Sender : TObject ; aFormName : string ; out aBounds : TRect ; out DockSibling : string ; out DockAlign : TAlign )
        function SourceWindowWithPage ( const APage : TTabSheet ) : TSourceNotebook
        property SourceWindowByLastFocused [ Index : Integer ] : TSourceNotebook read GetSourceNbByLastFocused
        function IndexOfSourceWindowWithID ( const AnID : Integer ) : Integer; override;
        function SourceWindowWithID ( const AnID : Integer ) : TSourceNotebook
        // Editors
        function SourceEditorCount : integer; override;
        function FirstIndexOfSourceEditor ( AnSrcEditor : TSourceEditor ) : Integer
        function GetActiveSE : TSourceEditor
        { $note deprecate and use ActiveEditor}
        property ActiveEditor : TSourceEditor read GetActiveSrcEditor write SetActiveSrcEditor
        // reintroduced
        property SourceEditors [ Index : integer ] : TSourceEditor read GetSrcEditors
        // reintroduced
        property SourceEditorsByPage [ WindowIndex , PageIndex : integer ] : TSourceEditor read GetSourceEditorsByPage
        procedure SetWindowByIDAndPage ( AWindowID , APageIndex : integer )
        function SourceEditorIntfWithFilename ( const Filename : string ) : TSourceEditor; reintroduce;
        function FindSourceEditorWithEditorComponent ( EditorComp : TComponent ) : TSourceEditor
        // With SynEdit
        procedure UpdateDefaultDefaultSyntaxHighlighterId
        protected
        procedure NewEditorCreated ( AEditor : TSourceEditor )
        procedure EditorRemoved ( AEditor : TSourceEditor )
        procedure SendEditorCreated ( AEditor : TSourceEditor )
        procedure SendEditorDestroyed ( AEditor : TSourceEditor )
        procedure SendEditorMoved ( AEditor : TSourceEditor )
        procedure SendEditorCloned ( AEditor : TSourceEditor )
        procedure SendEditorReconfigured ( AEditor : TSourceEditor )
        procedure Notification ( AComponent : TComponent ; Operation : TOperation ); override;
        procedure RemoveWindow ( AWindow : TSourceNotebook )
        public
        // Forward to all windows
        procedure ClearErrorLines; override;
        procedure ClearExecutionLines
        procedure ClearExecutionMarks
        procedure FillExecutionMarks
        procedure ReloadEditorOptions
        // find / replace text
        function Beautify ( const Src : string ; const Flags : TSemBeautyFlags = [ ] ) : string; override;
        procedure FindClicked ( Sender : TObject )
        procedure FindNextClicked ( Sender : TObject )
        procedure FindPreviousClicked ( Sender : TObject )
        procedure ReplaceClicked ( Sender : TObject )
        procedure IncrementalFindClicked ( Sender : TObject )
        procedure GotoLineClicked ( Sender : TObject )
        procedure JumpBackClicked ( Sender : TObject )
        procedure JumpForwardClicked ( Sender : TObject )
        procedure JumpToNextErrorClicked ( Sender : TObject )
        procedure JumpToPrevErrorClicked ( Sender : TObject )
        procedure AddJumpPointClicked ( Sender : TObject )
        procedure AddCustomJumpPoint ( ACaretXY : TPoint ; ATopLine : integer ; AEditor : TSourceEditor ; DeleteForwardHistory : boolean )
        procedure DeleteLastJumpPointClicked ( Sender : TObject )
        procedure ViewJumpHistoryClicked ( Sender : TObject )
        protected
        // Bookmarks
        procedure BookMarkToggleClicked ( Sender : TObject )
        procedure BookMarkGotoClicked ( Sender : TObject )
        public
        procedure BookMarkNextClicked ( Sender : TObject )
        procedure BookMarkPrevClicked ( Sender : TObject )
        procedure JumpToPos ( FileName : string ; Pos : TCodeXYPosition ; TopLine : Integer )
        procedure JumpToPos ( FileName : string ; Pos : TCodeXYPosition ; TopLine , BlockTopLine , BlockBottomLine : Integer )
        procedure JumpToSection ( JumpType : TJumpToSectionType )
        procedure JumpToInterfaceClicked ( Sender : TObject )
        procedure JumpToInterfaceUsesClicked ( Sender : TObject )
        procedure JumpToImplementationClicked ( Sender : TObject )
        procedure JumpToImplementationUsesClicked ( Sender : TObject )
        procedure JumpToInitializationClicked ( Sender : TObject )
        procedure JumpToProcedure ( const JumpType : TJumpToProcedureType )
        procedure JumpToProcedureHeaderClicked ( Sender : TObject )
        procedure JumpToProcedureBeginClicked ( Sender : TObject )
        protected
        // macros
        function MacroFuncCol ( const {%H-} s : string ; const {%H-} Data : PtrInt ; var {%H-} Abort : boolean ) : string
        function MacroFuncRow ( const {%H-} s : string ; const {%H-} Data : PtrInt ; var {%H-} Abort : boolean ) : string
        function MacroFuncEdFile ( const {%H-} s : string ; const {%H-} Data : PtrInt ; var {%H-} Abort : boolean ) : string
        function MacroFuncCurToken ( const {%H-} s : string ; const {%H-} Data : PtrInt ; var {%H-} Abort : boolean ) : string
        function MacroFuncConfirm ( const s : string ; const {%H-} Data : PtrInt ; var Abort : boolean ) : string
        function MacroFuncPrompt ( const s : string ; const {%H-} Data : PtrInt ; var Abort : boolean ) : string
        function MacroFuncSave ( const {%H-} s : string ; const {%H-} Data : PtrInt ; var Abort : boolean ) : string
        function MacroFuncSaveAll ( const {%H-} s : string ; const {%H-} Data : PtrInt ; var Abort : boolean ) : string
        public
        procedure InitMacros ( AMacroList : TTransferMacroList )
        procedure SetupShortCuts

        function FindUniquePageName ( FileName : string ; IgnoreEditor : TSourceEditor ) : string
        function SomethingModified ( Verbose : boolean = false ) : boolean
        procedure OnIdle ( Sender : TObject ; var {%H-} Done : Boolean )
        procedure OnUserInput ( Sender : TObject ; var Msg : TLMessage )
        procedure LockAllEditorsInSourceChangeCache
        procedure UnlockAllEditorsInSourceChangeCache
        procedure BeginGlobalUpdate
        procedure EndGlobalUpdate
        procedure CloseFile ( AEditor : TSourceEditorInterface )
        procedure HideHint
        // history jumping
        procedure HistoryJump ( Sender : TObject ; JumpAction : TJumpHistoryAction )
        private
        // Hints
        FHints : TSourceEditorHintWindowManager
        procedure ActivateHint ( const ScreenRect : TRect ; const BaseURL , TheHint : string ; AutoShown : Boolean = True ; AMouseOffset : Boolean = True ); overload;
        procedure ActivateHint ( const ScreenPos : TPoint ; const BaseURL , TheHint : string ; AutoShown : Boolean = True ; AMouseOffset : Boolean = True ); overload;
        private
        FCodeTemplateModul : TSynEditAutoComplete
        FGotoDialog : TfrmGoto
        procedure CodeTemplateTokenNotFound ( Sender : TObject ; AToken : string ; AnEditor : TCustomSynEdit ; var Index : integer )
        procedure CodeTemplateExecuteCompletion ( ASynAutoComplete : TCustomSynAutoComplete ; Index : integer )
        protected
        procedure CodeToolsToSrcEditTimerTimer ( Sender : TObject )
        procedure SourceCompletionTimer ( Sender : TObject )
        // marks
        procedure SourceMarksAction ( AMark : TSourceMark ; {%H-} AAction : TMarksAction )
        procedure SourceMarksGetSynEdit ( Sender : TObject ; aFilename : string ; var aSynEdit : TSynEdit )
        // goto dialog
        function GotoDialog : TfrmGoto
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        function CreateNewWindow ( Activate : Boolean = False ; DoDisableAutoSizing : boolean = False ; AnID : Integer = - 1 ) : TSourceNotebook
        function SenderToEditor ( Sender : TObject ) : TSourceEditor
        property CodeTemplateModul : TSynEditAutoComplete read FCodeTemplateModul write FCodeTemplateModul
        private
        // Context-Menu
        procedure CloseOtherPagesClicked ( Sender : TObject )
        procedure CloseOtherPagesClickedAsync ( Sender : PtrInt )
        procedure CloseRightPagesClicked ( Sender : TObject )
        procedure CloseRightPagesClickedAsync ( Sender : PtrInt )
        procedure ReadOnlyClicked ( Sender : TObject )
        procedure ToggleLineNumbersClicked ( Sender : TObject )
        procedure ToggleI18NForLFMClicked ( Sender : TObject )
        procedure ShowUnitInfo ( Sender : TObject )
        procedure CopyFilenameClicked ( Sender : TObject )
        procedure EditorPropertiesClicked ( Sender : TObject )
        private
        FOnAddJumpPoint : TOnAddJumpPoint
        FOnClearBookmark : TPlaceBookMarkEvent
        FOnClearBookmarkId : TPlaceBookMarkIdEvent
        FOnClickLink : TMouseEvent
        FOnCloseClicked : TOnCloseSrcEditor
        FOnDeleteLastJumpPoint : TNotifyEvent
        FOnUpdateProjectFile : TUpdateProjectFileEvent
        FOnFindDeclarationClicked : TNotifyEvent
        FOnGetIndent : TOnGetIndentEvent
        FOnGotoBookmark : TBookMarkActionEvent
        FOnInitIdentCompletion : TOnInitIdentCompletion
        FOnJumpToHistoryPoint : TOnJumpToHistoryPoint
        FOnMouseLink : TSynMouseLinkEvent
        FOnNoteBookCloseQuery : TCloseEvent
        FOnOpenFileAtCursorClicked : TNotifyEvent
        FOnPackageForSourceEditor : TPackageForSourceEditorEvent
        FOnPlaceMark : TPlaceBookMarkEvent
        FOnPopupMenu : TSrcEditPopupMenuEvent
        FOnProcessUserCommand : TOnProcessUserCommand
        fOnReadOnlyChanged : TNotifyEvent
        FOnSetBookmark : TBookMarkActionEvent
        FOnShowCodeContext : TOnShowCodeContext
        FOnShowHintForSource : TOnShowHintForSource
        FOnShowUnitInfo : TNotifyEvent
        FOnToggleFormUnitClicked : TNotifyEvent
        FOnToggleObjectInspClicked : TNotifyEvent
        FOnUserCommandProcessed : TOnUserCommandProcessed
        FOnViewJumpHistory : TNotifyEvent
        public
        property OnAddJumpPoint : TOnAddJumpPoint read FOnAddJumpPoint write FOnAddJumpPoint
        property OnCloseClicked : TOnCloseSrcEditor read FOnCloseClicked write FOnCloseClicked
        property OnClickLink : TMouseEvent read FOnClickLink write FOnClickLink
        property OnMouseLink : TSynMouseLinkEvent read FOnMouseLink write FOnMouseLink
        property OnGetIndent : TOnGetIndentEvent read FOnGetIndent write FOnGetIndent
        property OnDeleteLastJumpPoint : TNotifyEvent read FOnDeleteLastJumpPoint write FOnDeleteLastJumpPoint
        property OnUpdateProjectFile : TUpdateProjectFileEvent read FOnUpdateProjectFile write FOnUpdateProjectFile
        property OnFindDeclarationClicked : TNotifyEvent read FOnFindDeclarationClicked write FOnFindDeclarationClicked
        property OnInitIdentCompletion : TOnInitIdentCompletion read FOnInitIdentCompletion write FOnInitIdentCompletion
        property OnShowCodeContext : TOnShowCodeContext read FOnShowCodeContext write FOnShowCodeContext
        property OnJumpToHistoryPoint : TOnJumpToHistoryPoint read FOnJumpToHistoryPoint write FOnJumpToHistoryPoint
        // Bookmark was placed by SynEdit
        property OnPlaceBookmark : TPlaceBookMarkEvent read FOnPlaceMark write FOnPlaceMark
        // Bookmark was cleared by SynEdit
        property OnClearBookmark : TPlaceBookMarkEvent read FOnClearBookmark write FOnClearBookmark
        property OnClearBookmarkId : TPlaceBookMarkIdEvent read FOnClearBookmarkId write FOnClearBookmarkId
        // request to set a Bookmark
        property OnSetBookmark : TBookMarkActionEvent read FOnSetBookmark write FOnSetBookmark
        // request to go to a Bookmark
        property OnGotoBookmark : TBookMarkActionEvent read FOnGotoBookmark write FOnGotoBookmark
        property OnOpenFileAtCursorClicked : TNotifyEvent read FOnOpenFileAtCursorClicked write FOnOpenFileAtCursorClicked
        property OnProcessUserCommand : TOnProcessUserCommand read FOnProcessUserCommand write FOnProcessUserCommand
        property OnUserCommandProcessed : TOnUserCommandProcessed read FOnUserCommandProcessed write FOnUserCommandProcessed
        property OnReadOnlyChanged : TNotifyEvent read fOnReadOnlyChanged write fOnReadOnlyChanged
        property OnShowHintForSource : TOnShowHintForSource read FOnShowHintForSource write FOnShowHintForSource
        property OnShowUnitInfo : TNotifyEvent read FOnShowUnitInfo write FOnShowUnitInfo
        property OnToggleFormUnitClicked : TNotifyEvent read FOnToggleFormUnitClicked write FOnToggleFormUnitClicked
        property OnToggleObjectInspClicked : TNotifyEvent read FOnToggleObjectInspClicked write FOnToggleObjectInspClicked
        property OnViewJumpHistory : TNotifyEvent read FOnViewJumpHistory write FOnViewJumpHistory
        property OnPopupMenu : TSrcEditPopupMenuEvent read FOnPopupMenu write FOnPopupMenu
        property OnNoteBookCloseQuery : TCloseEvent read FOnNoteBookCloseQuery write FOnNoteBookCloseQuery
        property OnPackageForSourceEditor : TPackageForSourceEditorEvent read FOnPackageForSourceEditor write FOnPackageForSourceEditor

    TSourceEditorWordCompletion = class ( TWordCompletion ):
        private
        type
            TSourceListItem = class:
                Source : TStrings
                IgnoreWordPos : TPoint
        private
        FIncludeWords : TIdentComplIncludeWords
        FSourceList : TObjectList
        procedure ReloadSourceList
        protected
        procedure DoGetSource ( var Source : TStrings ; var {%H-} TopLine , {%H-} BottomLine : Integer ; var IgnoreWordPos : TPoint ; SourceIndex : integer ); override;
        public
        constructor Create
        destructor Destroy; override;
        public
        property IncludeWords : TIdentComplIncludeWords read FIncludeWords write FIncludeWords

//=============================================================================
function SourceEditorManager : TSourceEditorManager; inline;
const
    SourceTabMenuRootName = 'SourceTab'
    SourceEditorMenuRootName = 'SourceEditor'

var
    // Clipboard
    SrcEditMenuCut : TIDEMenuCommand
    SrcEditMenuCopy : TIDEMenuCommand
    SrcEditMenuPaste : TIDEMenuCommand
    SrcEditMenuMultiPaste : TIDEMenuCommand
    SrcEditMenuCopyFilename : TIDEMenuCommand
    SrcEditMenuFindDeclaration : TIDEMenuCommand
    SrcEditMenuSelectAll : TIDEMenuCommand
    // finding / jumping
    SrcEditMenuProcedureJump : TIDEMenuCommand
    SrcEditMenuFindNextWordOccurrence : TIDEMenuCommand
    SrcEditMenuFindPrevWordOccurrence : TIDEMenuCommand
    SrcEditMenuFindinFiles : TIDEMenuCommand
    SrcEditMenuFindIdentifierReferences : TIDEMenuCommand
    SrcEditMenuFindUsedUnitReferences : TIDEMenuCommand
    // open file
    SrcEditMenuOpenFileAtCursor : TIDEMenuCommand
    SrcEditMenuClosePage : TIDEMenuCommand
    SrcEditMenuCloseOtherPages : TIDEMenuCommand
    SrcEditMenuCloseOtherPagesToRight : TIDEMenuCommand
    // bookmarks
    SrcEditMenuNextBookmark : TIDEMenuCommand
    SrcEditMenuPrevBookmark : TIDEMenuCommand
    SrcEditMenuSetFreeBookmark : TIDEMenuCommand
    SrcEditMenuClearFileBookmark : TIDEMenuCommand
    SrcEditMenuClearAllBookmark : TIDEMenuCommand
    SrcEditMenuGotoBookmark : array [ TBookmarkNumRange ] of TIDEMenuCommand
    SrcEditMenuToggleBookmark : array [ TBookmarkNumRange ] of TIDEMenuCommand
    // debugging
    SrcEditMenuToggleBreakpoint : TIDEMenuCommand
    SrcEditMenuStepToCursor : TIDEMenuCommand
    SrcEditMenuRunToCursor : TIDEMenuCommand
    SrcEditMenuEvaluateModify : TIDEMenuCommand
    SrcEditMenuAddWatchAtCursor : TIDEMenuCommand
    SrcEditMenuAddWatchPointAtCursor : TIDEMenuCommand
    SrcEditMenuInspect : TIDEMenuCommand
    SrcEditMenuViewCallStack : TIDEMenuCommand
    // source
    SrcEditMenuEncloseSelection : TIDEMenuCommand
    SrcEditMenuEncloseInIFDEF : TIDEMenuCommand
    SrcEditMenuCompleteCode : TIDEMenuCommand
    SrcEditMenuUseUnit : TIDEMenuCommand
    SrcEditMenuShowUnitInfo : TIDEMenuCommand
    // refactoring
    SrcEditMenuRenameIdentifier : TIDEMenuCommand
    SrcEditMenuExtractProc : TIDEMenuCommand
    SrcEditMenuInvertAssignment : TIDEMenuCommand
    SrcEditMenuShowAbstractMethods : TIDEMenuCommand
    SrcEditMenuShowEmptyMethods : TIDEMenuCommand
    SrcEditMenuShowUnusedUnits : TIDEMenuCommand
    SrcEditMenuFindOverloads : TIDEMenuCommand
    SrcEditMenuMakeResourceString : TIDEMenuCommand
    SrcEditMenuMoveEditorLeft : TIDEMenuCommand
    SrcEditMenuMoveEditorRight : TIDEMenuCommand
    SrcEditMenuMoveEditorFirst : TIDEMenuCommand
    SrcEditMenuMoveEditorLast : TIDEMenuCommand
    SrcEditMenuReadOnly : TIDEMenuCommand
    SrcEditMenuShowLineNumbers : TIDEMenuCommand
    SrcEditMenuDisableI18NForLFM : TIDEMenuCommand
    SrcEditMenuEditorProperties : TIDEMenuCommand
    {$IFnDEF SingleSrcWindow}
    // Multi Window
    // EditorLocks
    SrcEditMenuMoveToNewWindow : TIDEMenuCommand ; SrcEditMenuMoveToOtherWindow : TIDEMenuSection ; SrcEditMenuMoveToOtherWindowNew : TIDEMenuCommand ; SrcEditMenuMoveToOtherWindowList : TIDEMenuSection ; SrcEditMenuCopyToNewWindow : TIDEMenuCommand ; SrcEditMenuCopyToOtherWindow : TIDEMenuSection ; SrcEditMenuCopyToOtherWindowNew : TIDEMenuCommand ; SrcEditMenuCopyToOtherWindowList : TIDEMenuSection ; SrcEditMenuFindInOtherWindow : TIDEMenuSection ; SrcEditMenuFindInOtherWindowList : TIDEMenuSection ; SrcEditMenuEditorLock : TIDEMenuCommand
    {$ENDIF}

function GetIdeCmdAndToolBtn ( ACommand : word ; out ToolButton : TIDEButtonCommand ) : TIDECommand
function GetIdeCmdRegToolBtn ( ACommand : word ) : TIDECommand
procedure RegisterStandardSourceTabMenuItems
procedure RegisterStandardSourceEditorMenuItems
function dbgSourceNoteBook ( snb : TSourceNotebook ) : string
function CompareSrcEditIntfWithFilename ( SrcEdit1 , SrcEdit2 : Pointer ) : integer
function CompareFilenameWithSrcEditIntf ( FilenameStr , SrcEdit : Pointer ) : integer
function FilenameToLazSyntaxHighlighter ( Filename : String ) : TIdeSyntaxHighlighterID
function CompilerModeToPascal ( CompilerMode : TCompilerMode ) : TPascalCompilerMode
function CompilerModeSwitchesToPascal ( CompilerModeSwitches : TCompilerModeSwitches ) : TPascalCompilerModeSwitches

var
    EnglishGPLNotice : string
    EnglishLGPLNotice : string
    EnglishModifiedLGPLNotice : string
    EnglishMITNotice : string

type

    { TToolButton_GotoBookmarks }

    TToolButton_GotoBookmarks = class ( TIDEToolButton_ButtonDrop ):
        protected
        procedure RefreshMenu; override;
        public
        class procedure ShowAloneMenu ( Sender : TObject ); static;

    { TToolButton_ToggleBookmarks }

    TToolButton_ToggleBookmarks = class ( TIDEToolButton_ButtonDrop ):
        protected
        procedure RefreshMenu; override;
        public
        class procedure ShowAloneMenu ( Sender : TObject ); static;

implementation

uses OffsidePascal , OffsideMap

{$R *.lfm}
{$R ../images/bookmark.res}

var
    AWordCompletion : TWordCompletion = nil

var
    SRCED_LOCK , SRCED_OPEN , SRCED_CLOSE , SRCED_PAGES : PLazLoggerLogGroup

const
    (* SoftCenter are the visible Lines in the Editor where the caret can be located,
     without CenterCursor adjusting the topline.
     SoftCenter is defined by the amount of lines on the top/bottom of the editor,
     which are *not* part of it.
  *)
    SoftCenterFactor = 5
    // One fifth of the "LinesInWindow"on each side (top/bottom)
    SoftCenterMinimum = 1
    SoftCenterMaximum = 8

    CStatusPanelXY = 0
    CStatusPanelMacro = 1
    CStatusPanelFileMode = 2
    CStatusPanelCharMode = 3
    CStatusPanelSel = 4
    CStatusPanelFile = 5
    CStatusPanelCustomFirst = 6

var
    AutoStartCompletionBoxTimer : TIdleTimer = nil
    SourceCompletionCaretXY : TPoint
    PasBeautifier : TSynBeautifierPascal

function dbgs ( AFlag : TSourceNotebookUpdateFlag ) : string; overload:
    WriteStr ( Result , AFlag )

function dbgs ( AFlags : TSourceNotebookUpdateFlags ) : string; overload:
    var
        i : TSourceNotebookUpdateFlag
    Result := ''
    for i := low ( TSourceNotebookUpdateFlags ) to high ( TSourceNotebookUpdateFlags ) do:
        if i in AFlags then:
            if Result <> '' then:
                Result := Result + ','
            Result := Result + dbgs ( i )
    Result := '[' + Result + ']'

function GetIdeCmdAndToolBtn ( ACommand : word ; out ToolButton : TIDEButtonCommand ) : TIDECommand:
    // Find and return IDECommand.
    // Register IDEButtonCommand for it, also returned in out param.
    Result := IDECommandList . FindIDECommand ( ACommand )
    if Result <> nil then:
        ToolButton := RegisterIDEButtonCommand ( Result )
    else:
        ToolButton := nil

function GetIdeCmdRegToolBtn ( ACommand : word ) : TIDECommand:
    // Find and return IDECommand. Register IDEButtonCommand for it.
    Result := IDECommandList . FindIDECommand ( ACommand )
    if Result <> nil then:
        RegisterIDEButtonCommand ( Result )

function SourceEditorManager : TSourceEditorManager:
    Result := TSourceEditorManager ( SourceEditorManagerIntf )

procedure ExecuteIdeMenuClick ( Sender : TObject ):
    var
        ActEdit : TSourceEditor
        r : Boolean
    if SourceEditorManager = nil then:
        exit
    if not ( Sender is TIDESpecialCommand ) then:
        exit
    if TIDESpecialCommand ( Sender ) . Command = nil then:
        exit
    ActEdit := SourceEditorManager . ActiveEditor
    if ActEdit = nil then:
        TIDESpecialCommand ( Sender ) . Command . Execute ( Sender )
        exit
    r := TIDESpecialCommand ( Sender ) . Command . OnExecuteProc = @ ExecuteIdeMenuClick
    if r then:
        TIDESpecialCommand ( Sender ) . Command . OnExecuteProc := nil
    // Commands may not work without focusing when anchordocking is installed
    ActEdit . FocusEditor
    ActEdit . DoEditorExecuteCommand ( TIDESpecialCommand ( Sender ) . Command . Command )
    if r then:
        TIDESpecialCommand ( Sender ) . Command . OnExecuteProc := @ ExecuteIdeMenuClick

procedure RegisterStandardSourceTabMenuItems:
    var
        AParent : TIDEMenuSection
    SourceTabMenuRoot := RegisterIDEMenuRoot ( SourceTabMenuRootName )

    {%region *** Pages section ***}
    SrcEditMenuSectionPages := RegisterIDEMenuSection ( SourceTabMenuRoot , 'Pages' )
    AParent := SrcEditMenuSectionPages

    SrcEditMenuClosePage := RegisterIDEMenuCommand ( AParent , 'Close Page' , uemClosePage , nil , @ ExecuteIdeMenuClick , nil , 'menu_close' )
    SrcEditMenuCloseOtherPages := RegisterIDEMenuCommand ( AParent , 'Close All Other Pages' , uemCloseOtherPages , nil , @ ExecuteIdeMenuClick )
    SrcEditMenuCloseOtherPagesToRight := RegisterIDEMenuCommand ( AParent , 'Close Pages To the Right' , uemCloseOtherPagesRight , nil , @ ExecuteIdeMenuClick )

    {$IFnDEF SingleSrcWindow}
    // Lock Editor
    SrcEditMenuEditorLock := RegisterIDEMenuCommand ( AParent , 'LockEditor' , uemLockPage , nil , @ ExecuteIdeMenuClick ) ; SrcEditMenuEditorLock . ShowAlwaysCheckable := True
    // Move to other Window
    SrcEditMenuMoveToNewWindow := RegisterIDEMenuCommand ( AParent , 'MoveToNewWindow' , uemMoveToNewWindow , nil , @ ExecuteIdeMenuClick )

    {%region * Move To Other *}
    SrcEditMenuMoveToOtherWindow := RegisterIDESubMenu ( AParent , 'MoveToOtherWindow' , uemMoveToOtherWindow )
    SrcEditMenuMoveToOtherWindowNew := RegisterIDEMenuCommand ( SrcEditMenuMoveToOtherWindow , 'MoveToOtherWindowNew' , uemMoveToOtherWindowNew , nil , @ ExecuteIdeMenuClick )
    // Section for dynamically created targets
    SrcEditMenuMoveToOtherWindowList := RegisterIDEMenuSection ( SrcEditMenuMoveToOtherWindow , 'MoveToOtherWindowList Section' )
    {%endregion}

    SrcEditMenuCopyToNewWindow := RegisterIDEMenuCommand ( AParent , 'CopyToNewWindow' , uemCopyToNewWindow , nil , @ ExecuteIdeMenuClick )

    {%region * Copy To Other *}
    SrcEditMenuCopyToOtherWindow := RegisterIDESubMenu ( AParent , 'CopyToOtherWindow' , uemCopyToOtherWindow )
    SrcEditMenuCopyToOtherWindowNew := RegisterIDEMenuCommand ( SrcEditMenuCopyToOtherWindow , 'CopyToOtherWindowNew' , uemCopyToOtherWindowNew , nil , @ ExecuteIdeMenuClick )
    // Section for dynamically created targets
    SrcEditMenuCopyToOtherWindowList := RegisterIDEMenuSection ( SrcEditMenuCopyToOtherWindow , 'CopyToOtherWindowList Section' )
    {%endregion}

    SrcEditMenuFindInOtherWindow := RegisterIDESubMenu ( AParent , 'FindInOtherWindow' , uemFindInOtherWindow )
    // Section for dynamically created targets
    SrcEditMenuFindInOtherWindowList := RegisterIDEMenuSection ( SrcEditMenuFindInOtherWindow , 'FindInOtherWindowList Section' )
    {$ENDIF}

    {%region * Move Page (left/right) *}
    SrcEditSubMenuMovePage := RegisterIDESubMenu ( AParent , 'Move Page' , lisMovePage )
    AParent := SrcEditSubMenuMovePage

    SrcEditMenuMoveEditorLeft := RegisterIDEMenuCommand ( AParent , 'MoveEditorLeft' , uemMovePageLeft , nil , @ ExecuteIdeMenuClick )
    SrcEditMenuMoveEditorRight := RegisterIDEMenuCommand ( AParent , 'MoveEditorRight' , uemMovePageRight , nil , @ ExecuteIdeMenuClick )
    SrcEditMenuMoveEditorFirst := RegisterIDEMenuCommand ( AParent , 'MoveEditorLeftmost' , uemMovePageLeftmost , nil , @ ExecuteIdeMenuClick )
    SrcEditMenuMoveEditorLast := RegisterIDEMenuCommand ( AParent , 'MoveEditorRightmost' , uemMovePageRightmost , nil , @ ExecuteIdeMenuClick )
    {%endregion}
    {%endregion}

    {%region *** Editors section ***}
    SrcEditMenuSectionEditors := RegisterIDEMenuSection ( SourceTabMenuRoot , 'Editors' )
    {%endregion}

var
    DbgPopUpStandAlone : TIDEMenuSection = nil

procedure RegisterStandardSourceEditorMenuItems:
    var
        AParent : TIDEMenuSection
        I : Integer
    SourceEditorMenuRoot := RegisterIDEMenuRoot ( SourceEditorMenuRootName )
    AParent := SourceEditorMenuRoot

    // register the first dynamic section for often used context sensitive stuff
    SrcEditMenuSectionFirstDynamic := RegisterIDEMenuSection ( SourceEditorMenuRoot , 'First dynamic section' )

    // Felipe: Please keep "Find Declaration" as the first item
    {%region *** first static section *** }
    SrcEditMenuSectionFirstStatic := RegisterIDEMenuSection ( SourceEditorMenuRoot , 'First static section' )
    AParent := SrcEditMenuSectionFirstStatic

    SrcEditMenuFindDeclaration := RegisterIDEMenuCommand ( AParent , 'Find Declaration' , uemFindDeclaration , nil , @ ExecuteIdeMenuClick )

    {%region *** Submenu: Find Section *** }
    SrcEditSubMenuFind := RegisterIDESubMenu ( AParent , 'Find section' , lisMenuFind , nil , nil , 'menu_search_find' )
    AParent := SrcEditSubMenuFind

    SrcEditMenuProcedureJump := RegisterIDEMenuCommand ( AParent , 'Procedure Jump' , uemProcedureJump , nil , @ ExecuteIdeMenuClick )
    SrcEditMenuFindNextWordOccurrence := RegisterIDEMenuCommand ( AParent , 'Find next word occurrence' , srkmecFindNextWordOccurrence , nil , @ ExecuteIdeMenuClick , nil , 'next_word' )
    SrcEditMenuFindPrevWordOccurrence := RegisterIDEMenuCommand ( AParent , 'Find previous word occurrence' , srkmecFindPrevWordOccurrence , nil , @ ExecuteIdeMenuClick , nil , 'previous_word' )
    SrcEditMenuFindInFiles := RegisterIDEMenuCommand ( AParent , 'Find in files' , srkmecFindInFiles + ' ...' , nil , @ ExecuteIdeMenuClick , nil , 'menu_search_files' )
    SrcEditMenuFindIdentifierReferences := RegisterIDEMenuCommand ( AParent , 'FindIdentifierReferences' , lisMenuFindIdentifierRefs , nil , @ ExecuteIdeMenuClick )
    SrcEditMenuFindUsedUnitReferences := RegisterIDEMenuCommand ( AParent , 'FindUsedUnitReferences' , lisMenuFindReferencesOfUsedUnit , nil , @ ExecuteIdeMenuClick )
    {%endregion}
    {%endregion}

    {%region *** Clipboard section ***}
    SrcEditMenuSectionClipboard := RegisterIDEMenuSection ( SourceEditorMenuRoot , 'Clipboard' )
    AParent := SrcEditMenuSectionClipboard

    SrcEditMenuCut := RegisterIDEMenuCommand ( AParent , 'Cut' , lisCut , nil , nil , nil , 'laz_cut' )
    SrcEditMenuCopy := RegisterIDEMenuCommand ( AParent , 'Copy' , lisCopy , nil , nil , nil , 'laz_copy' )
    SrcEditMenuPaste := RegisterIDEMenuCommand ( AParent , 'Paste' , lisPaste , nil , nil , nil , 'laz_paste' )
    SrcEditMenuMultiPaste := RegisterIDEMenuCommand ( AParent , 'MultiPaste' , lisMenuMultiPaste , nil , nil , nil , 'laz_multipaste' )
    SrcEditMenuSelectAll := RegisterIDEMenuCommand ( AParent , 'SelectAll' , lisMenuSelectAll , nil , nil , nil , 'menu_edit_select_all' )
    SrcEditMenuCopyFilename := RegisterIDEMenuCommand ( AParent , 'Copy filename' , uemCopyFilename )
    {%endregion}

    {%region *** Files section ***}
    SrcEditMenuSectionFiles := RegisterIDEMenuSection ( SourceEditorMenuRoot , 'Files' )

    {%region * sub menu Open File *}
    SrcEditSubMenuOpenFile := RegisterIDESubMenu ( SrcEditMenuSectionFiles , 'Open File' , lisOpenFile , nil , nil , 'laz_open' )
    AParent := SrcEditSubMenuOpenFile

    SrcEditMenuOpenFileAtCursor := RegisterIDEMenuCommand ( AParent , 'Open File At Cursor' , uemOpenFileAtCursor , nil , @ ExecuteIdeMenuClick , nil , 'menu_search_openfile_atcursor' )
    // register the File Specific dynamic section
    SrcEditMenuSectionFileDynamic := RegisterIDEMenuSection ( AParent , 'File dynamic section' )
    {%endregion}

    {%region * sub menu Flags section *}
    SrcEditSubMenuFlags := RegisterIDESubMenu ( SrcEditMenuSectionFiles , 'Flags section' , lisFileSettings )
    AParent := SrcEditSubMenuFlags

    SrcEditMenuReadOnly := RegisterIDEMenuCommand ( AParent , 'ReadOnly' , uemReadOnly )
    SrcEditMenuReadOnly . ShowAlwaysCheckable := true
    SrcEditMenuShowLineNumbers := RegisterIDEMenuCommand ( AParent , 'ShowLineNumbers' , uemShowLineNumbers )
    SrcEditMenuShowLineNumbers . ShowAlwaysCheckable := true
    SrcEditMenuDisableI18NForLFM := RegisterIDEMenuCommand ( AParent , 'DisableI18NForLFM' , lisDisableI18NForLFM )
    SrcEditSubMenuHighlighter := RegisterIDESubMenu ( AParent , 'Highlighter' , uemHighlighter )
    SrcEditSubMenuEncoding := RegisterIDESubMenu ( AParent , 'Encoding' , uemEncoding )
    SrcEditSubMenuLineEnding := RegisterIDESubMenu ( AParent , 'LineEnding' , uemLineEnding )
    {%endregion}
    {%endregion}

    {%region *** Goto Marks section ***}
    SrcEditMenuSectionMarks := RegisterIDEMenuSection ( SourceEditorMenuRoot , 'Marks section' )
    AParent := SrcEditMenuSectionMarks
    // register the Goto Bookmarks Submenu
    SrcEditSubMenuGotoBookmarks := RegisterIDESubMenu ( AParent , 'Goto bookmarks' , uemGotoBookmark , nil , nil , 'menu_goto_bookmarks' )
    AParent := SrcEditSubMenuGotoBookmarks
    for I in TBookmarkNumRange do:
        SrcEditMenuGotoBookmark [ I ] := RegisterIDEMenuCommand ( AParent , 'GotoBookmark' + IntToStr ( I ) , Format ( uemBookmarkNUnSet , [ IntToStr ( I ) ] ) , nil , @ ExecuteIdeMenuClick , nil , 'menu_goto_bookmark' + IntToStr ( I ) )

    AParent := RegisterIDEMenuSection ( AParent , 'Next/Prev Bookmark section' )
    SrcEditMenuNextBookmark := RegisterIDEMenuCommand ( AParent , 'Goto next Bookmark' , uemNextBookmark , nil , @ ExecuteIdeMenuClick , nil , 'menu_search_next_bookmark' )
    SrcEditMenuPrevBookmark := RegisterIDEMenuCommand ( AParent , 'Goto previous Bookmark' , uemPrevBookmark , nil , @ ExecuteIdeMenuClick , nil , 'menu_search_previous_bookmark' )
    {%endregion}

    {%region *** Toggle Bookmarks Submenu ***}
    AParent := SrcEditMenuSectionMarks
    SrcEditSubMenuToggleBookmarks := RegisterIDESubMenu ( AParent , 'Toggle bookmarks' , uemToggleBookmark , nil , nil , 'menu_toggle_bookmarks' )
    AParent := SrcEditSubMenuToggleBookmarks
    for I in TBookmarkNumRange do:
        SrcEditMenuToggleBookmark [ I ] := RegisterIDEMenuCommand ( AParent , 'ToggleBookmark' + IntToStr ( I ) , Format ( uemToggleBookmarkNUnset , [ IntToStr ( I ) ] ) , nil , @ ExecuteIdeMenuClick , nil , 'menu_toggle_bookmark' + IntToStr ( I ) )

    AParent := RegisterIDEMenuSection ( AParent , 'Set Free Bookmark section' )
    SrcEditMenuSetFreeBookmark := RegisterIDEMenuCommand ( AParent , 'Set a free Bookmark' , lisMenuSetFreeBookmark , nil , @ ExecuteIdeMenuClick , nil , 'menu_set_free_bookmark' )

    AParent := RegisterIDEMenuSection ( AParent , 'Clear Bookmarks section' )
    SrcEditMenuClearFileBookmark := RegisterIDEMenuCommand ( AParent , 'Clear Bookmark for current file' , srkmecClearBookmarkForFile , nil , @ ExecuteIdeMenuClick , nil , 'menu_clear_file_bookmarks' )
    SrcEditMenuClearAllBookmark := RegisterIDEMenuCommand ( AParent , 'Clear all Bookmark' , srkmecClearAllBookmark , nil , @ ExecuteIdeMenuClick , nil , 'menu_clear_all_bookmarks' )
    {%endregion}

    {%region *** Debug Section ***}
    // Commands will be assigned by DebugManager
    SrcEditMenuSectionDebug := RegisterIDEMenuSection ( SourceEditorMenuRoot , 'Debug section' )
    // register the Debug submenu
    SrcEditSubMenuDebug := RegisterIDESubMenu ( SrcEditMenuSectionDebug , 'Debug' , uemDebugWord , nil , nil , 'debugger' )

    AParent := SrcEditSubMenuDebug

    // register the Debug submenu items
    SrcEditMenuToggleBreakpoint := RegisterIDEMenuCommand ( AParent , 'Toggle Breakpoint' , uemToggleBreakpoint , nil , @ ExecuteIdeMenuClick , nil , 'ActiveBreakPoint' )
    SrcEditMenuEvaluateModify := RegisterIDEMenuCommand ( AParent , 'Evaluate/Modify...' , uemEvaluateModify , nil , nil , nil , 'debugger_modify' )
    SrcEditMenuEvaluateModify . Enabled := False
    SrcEditMenuAddWatchAtCursor := RegisterIDEMenuCommand ( AParent , 'Add Watch at Cursor' , uemAddWatchAtCursor )
    SrcEditMenuAddWatchPointAtCursor := RegisterIDEMenuCommand ( AParent , 'Add Watch at Cursor' , uemAddWatchPointAtCursor )
    SrcEditMenuInspect := RegisterIDEMenuCommand ( AParent , 'Inspect...' , uemInspect , nil , nil , nil , 'debugger_inspect' )
    SrcEditMenuStepToCursor := RegisterIDEMenuCommand ( AParent , 'Run to cursor' , lisMenuStepToCursor , nil , nil , nil , 'menu_step_cursor' )
    SrcEditMenuRunToCursor := RegisterIDEMenuCommand ( AParent , 'Run to cursor' , lisMenuRunToCursor , nil , nil , nil , 'menu_run_cursor' )
    SrcEditMenuViewCallStack := RegisterIDEMenuCommand ( AParent , 'View Call Stack' , uemViewCallStack , nil , @ ExecuteIdeMenuClick , nil , 'debugger_call_stack' )

    DbgPopUpStandAlone := RegisterIDEMenuRoot ( SourceEditorMenuRootName + 'Dbg' )
    {%endregion}

    {%region *** Source Section ***}
    SrcEditSubMenuSource := RegisterIDESubMenu ( SourceEditorMenuRoot , 'Source' , uemSource , nil , nil , 'item_unit' )
    AParent := SrcEditSubMenuSource
    SrcEditMenuEncloseSelection := RegisterIDEMenuCommand ( AParent , 'EncloseSelection' , lisMenuEncloseSelection , nil , nil , nil , 'menu_source_encloseselection' )
    SrcEditMenuEncloseInIFDEF := RegisterIDEMenuCommand ( AParent , 'itmSourceEncloseInIFDEF' , lisMenuEncloseInIFDEF , nil , nil , nil , 'menu_source_encloseinifdef' )
    SrcEditMenuCompleteCode := RegisterIDEMenuCommand ( AParent , 'CompleteCode' , lisMenuCompleteCode , nil , @ ExecuteIdeMenuClick )
    SrcEditMenuInvertAssignment := RegisterIDEMenuCommand ( AParent , 'InvertAssignment' , uemInvertAssignment , nil , @ ExecuteIdeMenuClick , nil , 'menu_source_invertassignment' )
    SrcEditMenuUseUnit := RegisterIDEMenuCommand ( AParent , 'UseUnit' , lisMenuUseUnit , nil , @ ExecuteIdeMenuClick , nil , 'menu_source_useunit' )
    SrcEditMenuShowUnitInfo := RegisterIDEMenuCommand ( AParent , 'ShowUnitInfo' , lisMenuViewUnitInfo , nil , nil , nil , 'menu_view_unit_info' )
    {%endregion}

    {%region *** Refactoring Section ***}
    SrcEditSubMenuRefactor := RegisterIDESubMenu ( SourceEditorMenuRoot , 'Refactoring' , uemRefactor )
    AParent := SrcEditSubMenuRefactor
    SrcEditMenuRenameIdentifier := RegisterIDEMenuCommand ( AParent , 'RenameIdentifier' , lisMenuRenameIdentifier , nil , @ ExecuteIdeMenuClick )
    SrcEditMenuExtractProc := RegisterIDEMenuCommand ( AParent , 'ExtractProc' , lisMenuExtractProc , nil , @ ExecuteIdeMenuClick )
    SrcEditMenuShowAbstractMethods := RegisterIDEMenuCommand ( AParent , 'ShowAbstractMethods' , srkmecAbstractMethods , nil , @ ExecuteIdeMenuClick )
    SrcEditMenuShowEmptyMethods := RegisterIDEMenuCommand ( AParent , 'ShowEmptyMethods' , srkmecEmptyMethods , nil , @ ExecuteIdeMenuClick )
    SrcEditMenuShowUnusedUnits := RegisterIDEMenuCommand ( AParent , 'ShowUnusedUnits' , srkmecUnusedUnits , nil , @ ExecuteIdeMenuClick )
    SrcEditMenuFindOverloads := RegisterIDEMenuCommand ( AParent , 'FindOverloads' , srkmecFindOverloadsCapt , nil , @ ExecuteIdeMenuClick )
    {$IFnDEF EnableFindOverloads}
    SrcEditMenuFindOverloads . Visible := false
    {$ENDIF}
    SrcEditMenuMakeResourceString := RegisterIDEMenuCommand ( AParent , 'MakeResourceString' , lisMenuMakeResourceString , nil , @ ExecuteIdeMenuClick , nil , 'menu_source_makeresourcestring' )
    {%endregion}

    SrcEditMenuEditorProperties := RegisterIDEMenuCommand ( SourceEditorMenuRoot , 'EditorProperties' , lisMenuGeneralOptions , nil , nil , nil , 'menu_environment_options' )

function dbgSourceNoteBook ( snb : TSourceNotebook ) : string:
    var
        i : Integer
    Result := ''
    if snb = nil then:
        Result := 'nil'
    else if snb . Count = 0 then:
        Result := 'empty'
    else:
        for i := 0 to 4 do:
            if i >= snb . Count then:
                break
            Result += '"' + ExtractFilename ( snb . Items [ i ] . FileName ) + '",'
    if RightStr ( Result , 1 ) = ',' then:
        Result := LeftStr ( Result , length ( Result ) - 1 )
    Result := '[' + Result + ']'

function CompareSrcEditIntfWithFilename ( SrcEdit1 , SrcEdit2 : Pointer ) : integer:
    var
        SE1 : TSourceEditorInterface absolute SrcEdit1
        SE2 : TSourceEditorInterface absolute SrcEdit2
    Result := CompareFilenames ( SE1 . FileName , SE2 . FileName )

function CompareFilenameWithSrcEditIntf ( FilenameStr , SrcEdit : Pointer ) : integer:
    var
        SE1 : TSourceEditorInterface absolute SrcEdit
    Result := CompareFilenames ( AnsiString ( FileNameStr ) , SE1 . FileName )

function FilenameToLazSyntaxHighlighter ( Filename : String ) : TIdeSyntaxHighlighterID:
    var
        CompilerMode : TCompilerMode
    if LazStartsStr ( EditorMacroVirtualDrive , FileName ) then:
        exit ( IdeSyntaxHighlighters . GetIdForLazSyntaxHighlighter ( lshFreePascal ) )

    Result := IdeSyntaxHighlighters . GetIdForFileExtension ( ExtractFileExt ( Filename ) )

    if ( Result > 0 ) and ( IdeSyntaxHighlighters . SharedInstances [ Result ] is TIDESynPasSyn ) then:
        CompilerMode := CodeToolBoss . GetCompilerModeForDirectory ( ExtractFilePath ( Filename ) )
        if CompilerMode in [ cmDELPHI , cmTP ] then:
            Result := IdeSyntaxHighlighters . GetIdForLazSyntaxHighlighter ( lshDelphi )
        else:
            Result := IdeSyntaxHighlighters . GetIdForLazSyntaxHighlighter ( lshFreePascal )

function CompilerModeToPascal ( CompilerMode : TCompilerMode ) : TPascalCompilerMode:
    const
        //cmFPC, cmDELPHI, cmDELPHIUNICODE, cmTP, cmOBJFPC, cmMacPas, cmISO, cmExtPas
        C : array [ TCompilerMode ] of TPascalCompilerMode = ( pcmFPC , pcmDelphi , pcmDelphiUnicode , pcmTP , pcmObjFPC , pcmMacPas , pcmIso , pcmExtPas )
    Result := C [ CompilerMode ]

function CompilerModeSwitchesToPascal ( CompilerModeSwitches : TCompilerModeSwitches ) : TPascalCompilerModeSwitches:
    const
        // pcsNestedComments, pcsTypeHelpers, pcsObjectiveC1, pcsObjectiveC2, pcsFunctionReferences, pcsAnonymousFunctions
        C : array [ TPascalCompilerModeSwitch ] of TCompilerModeSwitch = ( cmsNested_comment , cmsTypeHelpers , cmsObjectiveC1 , cmsObjectiveC2 , cmsFunctionReferences , cmsAnonymousFunctions )
    var
        P : TPascalCompilerModeSwitch
    Result := [ ]
    for P in TPascalCompilerModeSwitch do:
        if C [ P ] in CompilerModeSwitches then:
            Result := Result + [ P ]

function FindReadableEncoding : string:
    // Menuitems under SrcEditSubMenuEncoding have the readable names
    // of supported encodings instead of normalized lowercase names.
    var
        i : Integer
    for i := 0 to SrcEditSubMenuEncoding . Count - 1 do:
        if SrcEditSubMenuEncoding . Items [ i ] . Checked then:
            exit ( SrcEditSubMenuEncoding . Items [ i ] . Caption )
    Result := ''

{ TToolButton_GotoBookmarks }

procedure TToolButton_GotoBookmarks . RefreshMenu:
    MainIDEInterface . UpdateBookmarkCommands ( nil )
    AddMenuItems ( SrcEditMenuGotoBookmark )
    DropdownMenu . Items . AddSeparator
    AddMenuItems ( [ SrcEditMenuPrevBookmark , SrcEditMenuNextBookmark ] )

class procedure TToolButton_GotoBookmarks . ShowAloneMenu ( Sender : TObject ):
    // on shortcuts only
    const
        Btn : TToolButton_GotoBookmarks = nil
        // static var
    if Btn = nil then:
        Btn := TToolButton_GotoBookmarks . Create ( Application )
    Btn . PopUpAloneMenu ( nil )
    // Btn should not be destroyed immediately after PopUp

{ TToolButton_ToggleBookmarks }

procedure TToolButton_ToggleBookmarks . RefreshMenu:
    MainIDEInterface . UpdateBookmarkCommands ( nil )
    AddMenuItems ( SrcEditMenuToggleBookmark )
    DropdownMenu . Items . AddSeparator
    AddMenuItem ( SrcEditMenuSetFreeBookmark )
    DropdownMenu . Items . AddSeparator
    AddMenuItems ( [ SrcEditMenuClearFileBookmark , SrcEditMenuClearAllBookmark ] )

class procedure TToolButton_ToggleBookmarks . ShowAloneMenu ( Sender : TObject ):
    // on shortcuts only
    const
        Btn : TToolButton_ToggleBookmarks = nil
        // static var
    if Btn = nil then:
        Btn := TToolButton_ToggleBookmarks . Create ( Application )
    Btn . PopUpAloneMenu ( nil )
    // Btn should not be destroyed immediately after PopUp

{ TSourceEditorWordCompletion }

constructor TSourceEditorWordCompletion . Create:
    inherited Create

    FSourceList := TObjectList . Create
    FIncludeWords := icwIncludeFromAllUnits

destructor TSourceEditorWordCompletion . Destroy:
    FSourceList . Free

    inherited Destroy

procedure TSourceEditorWordCompletion . DoGetSource ( var Source : TStrings ; var TopLine , BottomLine : Integer ; var IgnoreWordPos : TPoint ; SourceIndex : integer ):
    var
        SourceItem : TSourceListItem
    if SourceIndex = 0 then:
        ReloadSourceList

    if SourceIndex >= FSourceList . Count then:
        Exit

    SourceItem := FSourceList [ SourceIndex ] as TSourceListItem
    Source := SourceItem . Source
    IgnoreWordPos := SourceItem . IgnoreWordPos

procedure TSourceEditorWordCompletion . ReloadSourceList:
    var
        CurEditor , TempEditor : TSourceEditor
        I : integer
        Mng : TSourceEditorManager
        New : TSourceListItem
        AddedFileNames : TStringListUTF8Fast
    FSourceList . Clear
    if FIncludeWords = icwDontInclude then:
        Exit

    Mng := SourceEditorManager
    CurEditor := Mng . GetActiveSE
    if ( CurEditor <> nil ) then:
        New := TSourceListItem . Create
        New . Source := CurEditor . EditorComponent . Lines
        New . IgnoreWordPos := CurEditor . EditorComponent . LogicalCaretXY
        Dec ( New . IgnoreWordPos . Y )
        // LogicalCaretXY starts with 1 as top line
        FSourceList . Add ( New )

    if FIncludeWords = icwIncludeFromAllUnits then:
        AddedFileNames := TStringListUTF8Fast . Create
        try:
            AddedFileNames . Sorted := True
            AddedFileNames . Duplicates := dupIgnore
            for I := 0 to Mng . SourceEditorCount - 1 do:
                TempEditor := Mng . SourceEditors [ I ]
                if ( TempEditor <> CurEditor ) and ( TempEditor . FileName <> CurEditor . FileName ) and ( AddedFileNames . IndexOf ( TempEditor . FileName ) = - 1 ) then:
                    New := TSourceListItem . Create
                    New . Source := TempEditor . EditorComponent . Lines
                    New . IgnoreWordPos := Point ( - 1 , - 1 )
                    FSourceList . Add ( New )
                    AddedFileNames . Add ( TempEditor . FileName )
        finally:
            AddedFileNames . Free

{ TBrowseEditorTabHistoryDialog }

procedure TBrowseEditorTabHistoryDialog . DoCreate:
    inherited DoCreate

    Assert ( Owner is TSourceNotebook )
    FNotebook := TSourceNotebook ( Owner )

    Caption := lisCoolbarSourceTab
    BorderIcons := [ ]
    BorderStyle := bsSizeable
    KeyPreview := True

    FEditorList := TListBox . Create ( Self )
    FEditorList . Parent := Self
    FEditorList . Align := alClient
    {$IFDEF MSWINDOWS}
    //bsNone seems to work on Windows only
    FEditorList . BorderStyle := bsNone
    {$ENDIF}

procedure TBrowseEditorTabHistoryDialog . KeyDown ( var Key : Word ; Shift : TShiftState ):
    function CommandUsed ( Command : TIDECommand ) : Boolean:
        Result := ( ( Command . ShortcutA . Key1 = Key ) and ( Command . ShortcutA . Shift1 = Shift ) ) or ( ( Command . ShortcutA . Key2 = Key ) and ( Command . ShortcutA . Shift2 = Shift ) )
    var
        xPrev , xNext : TIDECommand
    xPrev := IDECommandList . FindIDECommand ( ecPrevEditorInHistory )
    if CommandUsed ( xPrev ) then:
        MoveInList ( True )
        Key := 0
    else:
        xNext := IDECommandList . FindIDECommand ( ecNextEditorInHistory )
        if CommandUsed ( xNext ) then:
            MoveInList ( False )
            Key := 0
    inherited KeyDown ( Key , Shift )

procedure TBrowseEditorTabHistoryDialog . MoveInList ( aForward : Boolean ):
    if aForward then:
        if FEditorList . ItemIndex < FEditorList . Items . Count - 1 then:
            FEditorList . ItemIndex := FEditorList . ItemIndex + 1
        else:
            FEditorList . ItemIndex := 0
    else:
        if FEditorList . ItemIndex > 0 then:
            FEditorList . ItemIndex := FEditorList . ItemIndex - 1
        else:
            FEditorList . ItemIndex := FEditorList . Items . Count - 1

procedure TBrowseEditorTabHistoryDialog . KeyUp ( var Key : Word ; Shift : TShiftState ):
    if Key = VK_CONTROL then:
        Close
        if FEditorList . ItemIndex >= 0 then:
            FNotebook . PageIndex := TCustomPage ( FEditorList . Items . Objects [ FEditorList . ItemIndex ] ) . PageIndex
        if ( FNotebook . ActiveEditor <> nil ) and FNotebook . ActiveEditor . EditorControl . CanSetFocus then:
            FNotebook . ActiveEditor . EditorControl . SetFocus
        Key := 0

    inherited KeyUp ( Key , Shift )

procedure TBrowseEditorTabHistoryDialog . Show ( aForward : Boolean ):
    procedure PlaceMe:
        var
            xWidth , xHeight : Integer
            xTopLeft , xRightBottom : TPoint
        xWidth := Canvas . TextWidth ( 'm' ) * 20
        if FEditorList . ItemHeight > 0 then:
            //ItemHeight can be 0 the first time
            xHeight := Min ( 10 , FEditorList . Items . Count ) * FEditorList . ItemHeight
        else:
            xHeight := 200
        {$IFNDEF MSWINDOWS}
        xHeight := xHeight + GetSystemMetrics ( SM_CYBORDER ) * 2
        {$ENDIF}

        xTopLeft := FNotebook . ClientToScreen ( Point ( 0 , 0 ) )
        xRightBottom := FNotebook . ClientToScreen ( FNotebook . ClientRect . BottomRight )
        SetBounds ( ( xTopLeft . x + xRightBottom . x - xWidth ) div 2 , ( xTopLeft . y + xRightBottom . y - xHeight ) div 2 , xWidth , xHeight )

    var
        I : Integer
        xPage : TCustomPage
        xIndex : TAvlTree
    if FNotebook . PageCount <= 1 then:
        Exit

    FEditorList . Items . BeginUpdate
    xIndex := TAvlTree . Create
    try:
        FEditorList . Items . Clear
        for I := 0 to FNotebook . FHistoryList . Count - 1 do:
            xPage := TCustomPage ( FNotebook . FHistoryList [ I ] )
            FEditorList . Items . AddObject ( xPage . Caption , xPage )
            xIndex . Add ( xPage )

        //add pages not in history to the right of the active page
        for I := FNotebook . PageIndex + 1 to FNotebook . PageCount - 1 do:
            xPage := FNotebook . NoteBookPage [ I ]
            if xIndex . Find ( xPage ) = nil then:
                FEditorList . Items . AddObject ( xPage . Caption , xPage )
        //add pages not in history to the left of the active page
        for I := 0 to FNotebook . PageIndex - 1 do:
            xPage := FNotebook . NoteBookPage [ I ]
            if xIndex . Find ( xPage ) = nil then:
                FEditorList . Items . AddObject ( xPage . Caption , xPage )
    finally:
        xIndex . Free
        FEditorList . Items . EndUpdate

    if aForward then:
        FEditorList . ItemIndex := 1
    else:
        FEditorList . ItemIndex := FEditorList . Count - 1

    PlaceMe
    Visible := True
    PlaceMe
    BringToFront

{ TSourceEditorHintWindowManager }

procedure TSourceEditorHintWindowManager . ActivateHint ( const ScreenPos : TPoint ; const ABaseURL , AHint : string ; AAutoShown : Boolean ; AMouseOffset : Boolean ):
    ActivateHint ( Rect ( ScreenPos . x , ScreenPos . y , ScreenPos . x , ScreenPos . y ) , ABaseURL , AHint , AAutoShown , AMouseOffset )

procedure TSourceEditorHintWindowManager . ActivateHint ( const ScreenRect : TRect ; const ABaseURL , AHint : string ; AAutoShown : Boolean ; AMouseOffset : Boolean ):
    FAutoShown := AAutoShown
    BaseURL := ABaseURL
    FLastHint := AHint
    FScreenRect := ScreenRect
    if AAutoShown then:
        FAutoHintMousePos := Mouse . CursorPos
        if not ( HintIsVisible and ( FLastHint = AHint ) ) then:
            ShowHint ( Point ( ScreenRect . Left , ScreenRect . Bottom ) , AHint , AMouseOffset )
    else:
        if HintIsVisible and ( FLastHint = AHint ) then:
            HideIfVisible
        else:
            ShowHint ( Point ( ScreenRect . Left , ScreenRect . Bottom ) , AHint , AMouseOffset )
    FAutoHideHintTimer . Enabled := AAutoShown

constructor TSourceEditorHintWindowManager . Create ( AManager : TSourceEditorManager ):
    inherited Create

    FManager := AManager
    // HintTimer
    FAutoHintTimer := TIdleTimer . Create ( nil )
    with FAutoHintTimer do:
        Interval := EditorOpts . AutoHintDelayInMSec
        Enabled := False
        AutoEnabled := False
        OnTimer := @ HintTimer
    // Track mouse movements outside the IDE, if hint is visible
    FAutoHideHintTimer := TTimer . Create ( nil )
    with FAutoHideHintTimer do:
        Interval := 500
        Enabled := False
        OnTimer := @ HideHintTimer

destructor TSourceEditorHintWindowManager . Destroy:
    FAutoHintTimer . Free
    FAutoHideHintTimer . Free

    inherited Destroy

procedure TSourceEditorHintWindowManager . HideAutoHint:
    if FAutoHintTimer <> nil then:
        FAutoHintTimer . AutoEnabled := false
        FAutoHintTimer . Enabled := false
    if FAutoHideHintTimer <> nil then:
        FAutoHideHintTimer . Enabled := False
    if AutoStartCompletionBoxTimer <> nil then:
        AutoStartCompletionBoxTimer . Enabled := false
    if ( FManager . ActiveEditor <> nil ) and ( FManager . ActiveEditor . FCodeCompletionState . State in [ ccsDot , ccsOnTyping ] ) then:
        FManager . ActiveEditor . FCodeCompletionState . State := ccsReady
    if FAutoShown then:
        HideHint

procedure TSourceEditorHintWindowManager . HideHintTimer ( Sender : TObject ):
    if HintIsVisible and FAutoShown then:
        if ComparePoints ( FAutoHintMousePos , Mouse . CursorPos ) <> 0 then:
            // TODO: introduce property, to indicate if hint is interactive
            if HintIsComplex or not IsRectEmpty ( FScreenRect ) then:
                HideAutoHintAfterMouseMoved
            else:
                HideAutoHint
    else:
        FAutoHideHintTimer . Enabled := false

procedure TSourceEditorHintWindowManager . HintTimer ( Sender : TObject ):
    var
        MousePos : TPoint
        AControl : TControl
    FAutoHintTimer . Enabled := False
    FAutoHintTimer . AutoEnabled := False
    if not Assigned ( FManager . ActiveSourceWindow ) or not FManager . ActiveSourceWindow . IsVisible then:
        exit
    MousePos := Mouse . CursorPos
    AControl := FindLCLControl ( MousePos )
    if ( AControl = nil ) or ( not FManager . ActiveSourceWindow . ContainsControl ( AControl ) ) then:
        exit
    if AControl is TSynEdit then:
        FManager . ActiveSourceWindow . ShowSynEditHint ( MousePos )

procedure TSourceEditorHintWindowManager . HideAutoHintAfterMouseMoved:
    const
        MaxJitter = 3
    var
        Cur : TPoint
        OkX , OkY : Boolean
        hw : THintWindow
        r : TRect
    if HintIsVisible and not FAutoShown then:
        Exit
    FAutoHideHintTimer . Enabled := False
    if HintIsVisible then:
        Cur := Mouse . CursorPos
        // Desktop coordinates
        if PtInRect ( CurHintWindow . BoundsRect , Cur ) then:
            // above the hint itself
            Exit

        if ( not IsRectEmpty ( FScreenRect ) ) then:
            // Do not close, if mouse still over the same word, that triggered the hint
            r := FScreenRect
            // extend for any gap
            r . Top := min ( r . Top , CurHintWindow . Top + CurHintWindow . Height ) - 1
            r . Bottom := max ( r . Bottom , CurHintWindow . Top ) + 1
            if PtInRect ( r , Cur ) then:
                Exit
        else:
            // Fallback if FScreenRect is empty (for legacy calls)
            hw := CurHintWindow
            OkX := ( ( FAutoHintMousePos . x <= hw . Left ) and ( Cur . x > FAutoHintMousePos . x ) and ( Cur . x <= hw . Left + hw . Width ) ) or ( ( FAutoHintMousePos . x >= hw . Left + hw . Width ) and ( Cur . x < FAutoHintMousePos . x ) and ( Cur . x >= hw . Left ) ) or ( ( Cur . x >= hw . Left ) and ( Cur . x <= hw . Left + hw . Width ) )
            OkY := ( ( FAutoHintMousePos . y <= hw . Top ) and ( Cur . y > FAutoHintMousePos . y ) and ( Cur . y <= hw . Top + hw . Height ) ) or ( ( FAutoHintMousePos . y >= hw . Top + hw . Height ) and ( Cur . y < FAutoHintMousePos . y ) and ( Cur . y >= hw . Top ) ) or ( ( Cur . y >= hw . Top ) and ( Cur . y <= hw . Top + hw . Height ) )

            if OkX then:
                FAutoHintMousePos . x := Cur . x
            if OkY then:
                FAutoHintMousePos . y := Cur . y

            OkX := OkX or ( ( FAutoHintMousePos . x <= hw . Left + MaxJitter ) and ( Cur . x > FAutoHintMousePos . x - MaxJitter ) and ( Cur . x <= hw . Left + hw . Width + MaxJitter ) ) or ( ( FAutoHintMousePos . x >= hw . Left + hw . Width - MaxJitter ) and ( Cur . x < FAutoHintMousePos . x + MaxJitter ) and ( Cur . x >= hw . Left - MaxJitter ) )
            OkY := OkY or ( ( FAutoHintMousePos . y <= hw . Top + MaxJitter ) and ( Cur . y > FAutoHintMousePos . y - MaxJitter ) and ( Cur . y <= hw . Top + hw . Height + MaxJitter ) ) or ( ( FAutoHintMousePos . y >= hw . Top + hw . Height - MaxJitter ) and ( Cur . y < FAutoHintMousePos . y + MaxJitter ) and ( Cur . y >= hw . Top - MaxJitter ) )

            if ( OkX and OkY ) then:
                FAutoHideHintTimer . Enabled := True
                exit
    HideHint

procedure TSourceEditorHintWindowManager . UpdateHintTimer:
    with EditorOpts do:
        if ( MainIDEInterface . ToolStatus = itDebugger ) then:
            FAutoHintTimer . AutoEnabled := AutoToolTipExprEval or AutoToolTipSymbTools
        else:
            FAutoHintTimer . AutoEnabled := AutoToolTipSymbTools

{ TSourceEditCompletion }

procedure TSourceEditCompletion . CompletionFormResized ( Sender : TObject ):
    EnvironmentGuiOpts . Desktop . CompletionWindowWidth := TheForm . Width
    EnvironmentGuiOpts . Desktop . CompletionWindowHeight := TheForm . NbLinesInWindow

function TSourceEditCompletion . GetCompletionFormClass : TSynBaseCompletionFormClass:
    Result := TSourceEditCompletionForm

procedure TSourceEditCompletion . ccExecute ( Sender : TObject ):
    // init completion form
    // called by OnExecute just before showing
    var
        SL : TStrings
        Prefix : String
        I : Integer
        NewStr : String
        Template : TTemplate
        A : TIdentComplSortMethod
        IdentAttr : TLazEditTextAttribute
    {$IFDEF VerboseIDECompletionBox}
    debugln ( [ 'TSourceEditCompletion.ccExecute START' ] )
    {$ENDIF}
    TheForm . Font := Editor . Font
    if FicPopUpMenu = nil then:
        FicPopUpMenu := TPopUpMenu . Create ( TheForm )
        for A in TIdentComplSortMethod do:
            FicPopUpMenuItems [ A ] := TMenuItem . Create ( FicPopUpMenu )
            FicPopUpMenuItems [ A ] . RadioItem := true
            FicPopUpMenuItems [ A ] . GroupIndex := ord ( A )
            FicPopUpMenuItems [ A ] . OnClick := @ ICPopUpMenuItemClick
            case A of:
                icsScopedAlphabetic:
                    NewStr := lisSortOrderScopedAlphabetic
                icsAlphabetic:
                    NewStr := lisSortOrderAlphabetic
                icsScopedDeclaration:
                    NewStr := lisSortOrderDefinition
                else:
                    NewStr := 'Method' + ( ord ( A ) ) . ToString
            FicPopUpMenuItems [ A ] . Caption := NewStr
            FicPopUpMenu . Items . Insert ( ord ( A ) , FicPopUpMenuItems [ A ] )
            FicPopUpMenuItems [ A ] . Checked := CodeToolBoss . IdentifierList . SortMethodForCompletion = A
        FicPopUpMenu . Parent := TheForm
        TheForm . PopupMenu := FicPopUpMenu
        FicPopUpMenu . AutoPopup := true
    else:
        for A in TIdentComplSortMethod do:
            FicPopUpMenuItems [ A ] . Checked := A = CodeToolBoss . IdentifierList . SortMethodForCompletion

    FColors . Clear
    FColors . Color [ ahaIdentComplWindow ] . Foreground := Editor . Font . Color
    FColors . Color [ ahaIdentComplWindow ] . Background := Editor . Color
    FColors . Color [ ahaIdentComplWindowBorder ] . Foreground := RGBToColor ( 200 , 200 , 200 )
    FColors . Color [ ahaIdentComplWindowSelection ] . Foreground := TSynEdit ( Editor ) . SelectedColor . Foreground
    FColors . Color [ ahaIdentComplWindowSelection ] . Background := TSynEdit ( Editor ) . SelectedColor . Background

    if Editor . Highlighter <> nil then:
        IdentAttr := Editor . Highlighter . GetTokenClassAttribute ( tcIdentifier )
        if IdentAttr <> nil then:
            if IdentAttr . ForeGround <> clNone then:
                FColors . Color [ ahaIdentComplWindow ] . Foreground := IdentAttr . ForeGround
            if IdentAttr . BackGround <> clNone then:
                FColors . Color [ ahaIdentComplWindow ] . Background := IdentAttr . BackGround

    if Editor is TIDESynEditor then:
        FColors . Merge ( TIDESynEditor ( Editor ) . MarkupIdentComplWindow )

    SL := TStringList . Create
    try:
        Prefix := CurrentString
        case CurrentCompletionType of:
            ctIdentCompletion:
                if InitIdentCompletionValues ( SL ) then:
                    ToggleReplaceWhole := not CodeToolsOpts . IdentComplReplaceIdentifier
                else:
                    ItemList . Clear
                    exit

            ctWordCompletion:
                ToggleReplaceWhole := not CodeToolsOpts . IdentComplReplaceIdentifier
                ccSelection := ''

            ctTemplateCompletion:
                ccSelection := ''
                with Manager . CodeTemplateModul do:
                    for I := 0 to CodeTemplates . Count - 1 do:
                        Template := CodeTemplates [ I ]
                        NewStr := Template . Key
                        if NewStr <> '' then:
                            NewStr := #3'B' + NewStr + #3'b'
                            while length ( NewStr ) < 10 + 4 do:
                                NewStr := NewStr + ' '
                            NewStr := NewStr + ' ' + Template . Comment
                            SL . Add ( NewStr )

        ItemList := SL
    finally:
        SL . Free
    CurrentString := Prefix
    // set colors
    if ( Editor <> nil ) and ( TheForm <> nil ) then:
        with TheForm as TSourceEditCompletionForm do:
            DrawBorderColor := FColors [ ahaIdentComplWindowBorder ] . Foreground
            BackgroundColor := FColors [ ahaIdentComplWindow ] . Background
            clSelect := FColors [ ahaIdentComplWindowSelection ] . Background
            TextColor := FColors [ ahaIdentComplWindow ] . Foreground
            TextSelectedColor := FColors [ ahaIdentComplWindowSelection ] . Foreground
            TextHighLightColor := FColors [ ahaIdentComplWindowHighlight ] . Foreground
            //debugln('TSourceEditCompletion.ccExecute A Color=',DbgS(Color),
            // ' clSelect=',DbgS(clSelect),
            // ' TextColor=',DbgS(TextColor),
            // ' TextSelectedColor=',DbgS(TextSelectedColor),
            // '');
        {$IFDEF VerboseIDECompletionBox}
        debugln ( [ 'TSourceEditCompletion.ccExecute ' , DbgSName ( SourceEditorManager . ActiveCompletionPlugin ) ] )
        {$ENDIF}
        if ( CurrentCompletionType = ctIdentCompletion ) and ( SourceEditorManager . ActiveCompletionPlugin = nil ) then:
            StartShowCodeHelp
        else if SrcEditHintWindow <> nil then:
            SrcEditHintWindow . HelpEnabled := false
            TheForm . LongLineHintType := EditorOpts . CompletionLongLineHintType

procedure TSourceEditCompletion . ccCancel ( Sender : TObject ):
    // user cancels completion form
    {$IFDEF VerboseIDECompletionBox}
    DebugLnEnter ( [ 'TSourceNotebook.ccCancel START' ] )
    try:
        //debugln(GetStackTrace(true));
        {$ENDIF}
        Manager . DeactivateCompletionForm
    {$IFDEF VerboseIDECompletionBox}
    finally:
        DebugLnExit ( [ 'TSourceNotebook.ccCancel END' ] )
    //debugln(GetStackTrace(true));
    {$ENDIF}

    with Manager . ActiveEditor do:
        FCodeCompletionState . LastTokenStartPos := CurrentWordLogStartOrCaret
        FCodeCompletionState . State := ccsCancelled

procedure TSourceEditCompletion . ccComplete ( var Value : string ; SourceValue : string ; var SourceStart , SourceEnd : TPoint ; KeyChar : TUTF8Char ; Shift : TShiftState ):
    // completion selected -> deactivate completion form
    // Called when user has selected a completion item

    function CharBehindIdent ( const Line : string ; StartPos : integer ) : char:
        while ( StartPos <= length ( Line ) ) and ( Line [ StartPos ] in [ '_' , 'A' .. 'Z' , 'a' .. 'z' ] ) do:
            inc ( StartPos )
        while ( StartPos <= length ( Line ) ) and ( Line [ StartPos ] in [ ' ' , #9 ] ) do:
            inc ( StartPos )
        if StartPos <= length ( Line ) then:
            Result := Line [ StartPos ]
        else:
            Result := #0

    function CharInFrontOfIdent ( const Line : string ; StartPos : integer ) : char:
        while ( StartPos >= 1 ) and ( Line [ StartPos ] in [ '_' , 'A' .. 'Z' , 'a' .. 'z' ] ) do:
            dec ( StartPos )
        if ( StartPos >= 1 ) and ( Line [ StartPos ] = '&' ) then:
            dec ( StartPos )
        while ( StartPos >= 1 ) and ( Line [ StartPos ] in [ ' ' , #9 ] ) do:
            dec ( StartPos )
        if StartPos >= 1 then:
            Result := Line [ StartPos ]
        else:
            Result := #0

    var
        p1 , p2 : integer
        ValueType : TIdentComplValue
        NewCaretXY : TPoint
        CursorToLeft : integer
        NewValue : String
        OldCompletionType : TCompletionType
        prototypeAdded : boolean
        SourceNoteBook : TSourceNotebook
        IdentItem : TIdentifierListItem
    {$IFDEF VerboseIDECompletionBox}
    DebugLnEnter ( [ 'TSourceNotebook.ccComplete START' ] )
    try:
        {$ENDIF}
        prototypeAdded := false
        OldCompletionType := CurrentCompletionType
        case CurrentCompletionType of:

            ctIdentCompletion:
                if Manager . ActiveCompletionPlugin <> nil then:
                    Manager . ActiveCompletionPlugin . Complete ( Value , SourceValue , SourceStart , SourceEnd , KeyChar , Shift )
                    Manager . FActiveCompletionPlugin := nil
                else:
                    IdentItem := CodeToolBoss . IdentifierList . FilteredItems [ Position ]
                    // add to history
                    CodeToolBoss . IdentifierHistory . Add ( IdentItem )
                    if IdentItem is TCodeTemplateIdentifierListItem then:
                        if IdentItem . Identifier <> '' then:
                            Manager . CodeTemplateModul . ExecuteCompletion ( IdentItem . Identifier , Editor )
                    else:
                        // get value
                        NewValue := GetIdentCompletionValue ( Self , KeyChar , ValueType , CursorToLeft )
                        if ValueType = icvIdentifier then:
                        // insert value plus special chars like brackets, semicolons, ...
                        if ValueType <> icvNone then:
                            Editor . TextBetweenPointsEx [ SourceStart , SourceEnd , scamEnd ] := NewValue
                        if ValueType in [ icvProcWithParams , icvIndexedProp ] then:
                            prototypeAdded := true
                        if CursorToLeft > 0 then:
                            NewCaretXY := Editor . CaretXY
                            dec ( NewCaretXY . X , CursorToLeft )
                            Editor . CaretXY := NewCaretXY
                    ccSelection := ''
                    Value := ''
                    SourceEnd := SourceStart

            ctTemplateCompletion:
                // the completion is the bold text between #3'B' and #3'b'
                p1 := Pos ( #3 , Value )
                if p1 >= 0 then:
                    p2 := p1 + 2
                    while ( p2 <= length ( Value ) ) and ( Value [ p2 ] <> #3 ) do:
                        inc ( p2 )
                    Value := copy ( Value , p1 + 2 , p2 - p1 - 2 )
                    // keep parent identifier (in front of '.')
                    p1 := length ( ccSelection )
                    while ( p1 >= 1 ) and ( ccSelection [ p1 ] <> '.' ) do:
                        dec ( p1 )
                    if p1 >= 1 then:
                        Value := copy ( ccSelection , 1 , p1 ) + Value
                ccSelection := ''
                if Value <> '' then:
                    Manager . CodeTemplateModul . ExecuteCompletion ( Value , Editor )
                SourceEnd := SourceStart
                Value := ''

            ctWordCompletion:
                // the completion is already in Value
                ccSelection := ''
                if Value <> '' then:
                    AWordCompletion . AddWord ( Value )

            else:
                Value := ''

        Manager . DeactivateCompletionForm

        //DebugLn(['TSourceNotebook.ccComplete ',KeyChar,' ',OldCompletionType=ctIdentCompletion]);
        Manager . ActiveEditor . FCodeCompletionState . State := ccsReady
        if ( KeyChar = '.' ) and ( OldCompletionType = ctIdentCompletion ) then:
            SourceCompletionCaretXY := Editor . LogicalCaretXY
            AutoStartCompletionBoxTimer . AutoEnabled := true
            Manager . ActiveEditor . FCodeCompletionState . State := ccsDot
        else if prototypeAdded and EditorOpts . AutoDisplayFunctionPrototypes then:
            if Editor . Owner is TSourceNoteBook then:
                SourceNoteBook := Editor . Owner as TSourceNoteBook
                SourceNotebook . StartShowCodeContext ( CodeToolsOpts . IdentComplJumpToError )

    {$IFDEF VerboseIDECompletionBox}
    finally:
        DebugLnExit ( [ 'TSourceNotebook.ccComplete END' ] )
    {$ENDIF}

function TSourceEditCompletion . SynCompletionPaintItem ( const AKey : string ; ACanvas : TCanvas ; X , Y : integer ; ItemSelected : boolean ; Index : integer ) : boolean:
    var
        MaxX : Integer
        t : TCompletionType
        hl : TSrcIDEHighlighter
    try:
        with ACanvas do:
            if ( Editor <> nil ) then:
                Font := Editor . Font
            else:
                Font . Size := EditorOpts . EditorFontSize
                // set Size before name for XLFD !
                Font . Name := EditorOpts . EditorFont
            Font . Style := [ ]

        FColors . UseRecent := ( CurrentCompletionType = ctIdentCompletion ) and ( CodeToolBoss . IdentifierList . SortForHistory ) and ( iliIsRecentItem in CodeToolBoss . IdentifierList . FilteredItems [ Index ] . Flags ) and ( FColors [ ahaIdentComplRecent ] . Foreground <> clNone )

        MaxX := TheForm . ClientWidth
        if ItemSelected then:
            MaxX := MaxInt
        // Might be hint, then it has more space
        t := CurrentCompletionType
        if Manager . ActiveCompletionPlugin <> nil then:
            if Manager . ActiveCompletionPlugin . HasCustomPaint then:
                Manager . ActiveCompletionPlugin . PaintItem ( AKey , ACanvas , X , Y , ItemSelected , Index )
            else:
                t := ctWordCompletion
        hl := nil
        if Editor <> nil then:
            hl := Editor . Highlighter
        PaintCompletionItem ( AKey , ACanvas , X , Y , MaxX , ItemSelected , Index , self , t , hl , FColors )
        Result := true
    except:
        DebugLn ( 'OnSynCompletionPaintItem failed' )
        DumpStack
        Result := false

function TSourceEditCompletion . SynCompletionMeasureItem ( const AKey : string ; ACanvas : TCanvas ; ItemSelected : boolean ; Index : integer ) : TPoint:
    var
        MaxX : Integer
        t : TCompletionType
    try:
        with ACanvas do:
            if ( Editor <> nil ) then:
                Font := Editor . Font
            else:
                Font . Size := EditorOpts . EditorFontSize
                // set Size before name of XLFD !
                Font . Name := EditorOpts . EditorFont
            Font . Style := [ ]
        MaxX := Screen . Width - 20
        t := CurrentCompletionType
        if Manager . ActiveCompletionPlugin <> nil then:
            if Manager . ActiveCompletionPlugin . HasCustomPaint then:
                Manager . ActiveCompletionPlugin . MeasureItem ( AKey , ACanvas , ItemSelected , Index )
            else:
                t := ctWordCompletion
        Result := PaintCompletionItem ( AKey , ACanvas , 0 , 0 , MaxX , ItemSelected , Index , self , t , nil , nil , True )
        Result . Y := FontHeight
    except:
        DebugLn ( 'OnSynCompletionMeasureItem failed' )
        DumpStack
        Result := Point ( FontHeight * length ( AKey ) , FontHeight )

procedure TSourceEditCompletion . SynCompletionSearchPosition ( var APosition : integer ):
    // prefix changed -> filter list
    var
        i , x : integer
        CurStr , s : Ansistring
        SL : TStrings
        ItemCnt : Integer
    case CurrentCompletionType of:

        ctIdentCompletion:
            if Manager . ActiveCompletionPlugin <> nil then:
                // let plugin rebuild completion list
                SL := TStringList . Create
                try:
                    Manager . ActiveCompletionPlugin . PrefixChanged ( CurrentString , APosition , sl )
                    ItemList := SL
                finally:
                    SL . Free
            else:
                // rebuild completion list
                APosition := 0
                CurStr := CurrentString
                CodeToolBoss . IdentifierList . ContainsFilter := CodeToolsOpts . IdentComplUseContainsFilter
                CodeToolBoss . IdentifierList . Prefix := CurStr
                ItemCnt := CodeToolBoss . IdentifierList . GetFilteredCount
                SL := TStringList . Create
                try:
                    sl . Capacity := ItemCnt
                    for i := 0 to ItemCnt - 1 do:
                        SL . Add ( 'Dummy' )
                    // these entries are not shown
                    ItemList := SL
                finally:
                    SL . Free

        ctTemplateCompletion:
            // search CurrentString in bold words (words after #3'B')
            CurStr := CurrentString
            i := 0
            while i < ItemList . Count do:
                s := ItemList [ i ]
                x := 1
                while ( x <= length ( s ) ) and ( s [ x ] <> #3 ) do:
                    inc ( x )
                if x < length ( s ) then:
                    inc ( x , 2 )
                    if AnsiCompareText ( CurStr , copy ( s , x , length ( CurStr ) ) ) = 0 then:
                        APosition := i
                        break
                inc ( i )

        ctWordCompletion:
            // rebuild completion list
            APosition := 0
            CurStr := CurrentString
            SL := TStringList . Create
            try:
                aWordCompletion . GetWordList ( SL , CurStr , CodeToolBoss . IdentifierList . ContainsFilter , false , 100 )
                ItemList := SL
            finally:
                SL . Free

    if SrcEditHintWindow <> nil then:
        SrcEditHintWindow . UpdateHints

procedure TSourceEditCompletion . ICPopUpMenuItemClick ( Sender : TObject ):
    var
        A , B : TIdentComplSortMethod
    //ready to change range of TIdentComplSortMethod
    B := CodeToolBoss . IdentifierList . SortMethodForCompletion
    for A in TIdentComplSortMethod do:
        if Sender = FicPopUpMenuItems [ A ] then:
            FicPopUpMenuItems [ A ] . Checked := true
            CodeToolBoss . IdentifierList . SortMethodForCompletion := A
            CodeToolsOpts . IdentComplSortMethod := A
            //changes global setting
        else:
            FicPopUpMenuItems [ A ] . Checked := false
    if B <> CodeToolsOpts . IdentComplSortMethod then:
        ccExecute ( FicPopUpMenu )

procedure TSourceEditCompletion . SynCompletionCompletePrefix ( Sender : TObject ):
    var
        OldPrefix : String
        NewPrefix : String
        SL : TStringList
        AddPrefix : String
    OldPrefix := CurrentString
    NewPrefix := OldPrefix

    case CurrentCompletionType of:

        ctIdentCompletion:
            if Manager . ActiveCompletionPlugin <> nil then:
                Manager . ActiveCompletionPlugin . CompletePrefix ( NewPrefix )
            else:
                NewPrefix := CodeToolBoss . IdentifierList . CompletePrefix ( OldPrefix )

        ctWordCompletion:
            aWordCompletion . CompletePrefix ( OldPrefix , NewPrefix , false )

    if NewPrefix <> OldPrefix then:
        AddPrefix := copy ( NewPrefix , length ( OldPrefix ) + 1 , length ( NewPrefix ) )
        Editor . InsertTextAtCaret ( AddPrefix )
        if CurrentCompletionType = ctWordCompletion then:
            SL := TStringList . Create
            try:
                aWordCompletion . GetWordList ( SL , NewPrefix , CodeToolBoss . IdentifierList . ContainsFilter , false , 100 )
                ItemList := SL
            finally:
                SL . Free
        CurrentString := NewPrefix

procedure TSourceEditCompletion . SynCompletionNextChar ( Sender : TObject ):
    var
        NewPrefix : String
        Line : String
        LogCaret : TPoint
        CharLen : LongInt
        AddPrefix : String
    if Editor = nil then:
        exit
    LogCaret := Editor . LogicalCaretXY
    if LogCaret . Y > Editor . Lines . Count then:
        exit
    //* LogCaret.Y One Based
    Line := Editor . Lines [ LogCaret . Y - 1 ]
    if LogCaret . X > length ( Line ) then:
        exit
    CharLen := UTF8CodepointSize ( @ Line [ LogCaret . X ] )
    AddPrefix := copy ( Line , LogCaret . X , CharLen )
    if not Editor . IsIdentChar ( AddPrefix ) then:
        exit
    NewPrefix := CurrentString + AddPrefix
    //debugln('TSourceNotebook.OnSynCompletionNextChar NewPrefix="',NewPrefix,'" LogCaret.X=',dbgs(LogCaret.X));
    inc ( LogCaret . X )
    Editor . LogicalCaretXY := LogCaret
    CurrentString := NewPrefix

procedure TSourceEditCompletion . SynCompletionPrevChar ( Sender : TObject ):
    var
        NewPrefix : String
        NewLen : LongInt
    NewPrefix := CurrentString
    if NewPrefix = '' then:
        exit
    if Editor = nil then:
        exit
    Editor . CaretX := Editor . CaretX - 1
    NewLen := UTF8FindNearestCharStart ( PChar ( NewPrefix ) , length ( NewPrefix ) , length ( NewPrefix ) - 1 )
    NewPrefix := copy ( NewPrefix , 1 , NewLen )
    CurrentString := NewPrefix

procedure TSourceEditCompletion . SynCompletionKeyPress ( Sender : TObject ; var Key : Char ):
    if ( System . Pos ( Key , EndOfTokenChr ) > 0 ) then:
        // identifier completed
        //debugln('TSourceNotebook.OnSynCompletionKeyPress A');
        TheForm . OnValidate ( Sender , Key , [ ] )
        //debugln('TSourceNotebook.OnSynCompletionKeyPress B');
        Key := #0

procedure TSourceEditCompletion . SynCompletionUTF8KeyPress ( Sender : TObject ; var UTF8Key : TUTF8Char ):
    if ( length ( UTF8Key ) = 1 ) and ( System . Pos ( UTF8Key [ 1 ] , EndOfTokenChr ) > 0 ) then:
        // identifier completed
        //debugln('TSourceNotebook.OnSynCompletionUTF8KeyPress A');
        TheForm . OnValidate ( Sender , UTF8Key , [ ] )
        //debugln('TSourceNotebook.OnSynCompletionKeyPress B');
        UTF8Key := ''
    //debugln('TSourceNotebook.OnSynCompletionKeyPress B UTF8Key=',dbgstr(UTF8Key));

procedure TSourceEditCompletion . SynCompletionPositionChanged ( Sender : TObject ):
    if Manager . ActiveCompletionPlugin <> nil then:
        Manager . ActiveCompletionPlugin . IndexChanged ( Position )
    if SrcEditHintWindow <> nil then:
        SrcEditHintWindow . UpdateHints

function TSourceEditCompletion . InitIdentCompletionValues ( S : TStrings ) : boolean:
    var
        i : integer
        Handled : boolean
        Abort : boolean
        Prefix : string
        ItemCnt : Integer
    Result := false
    Prefix := CurrentString
    if Manager . ActiveCompletionPlugin <> nil then:
        Result := Manager . ActiveCompletionPlugin . Collect ( S )
    else if Assigned ( Manager . OnInitIdentCompletion ) then:
        Manager . OnInitIdentCompletion ( Self , FIdentCompletionJumpToError , Handled , Abort )
        if Handled then:
            if Abort then:
                exit
            // add one entry per item
            CodeToolBoss . IdentifierList . Prefix := Prefix
            ItemCnt := CodeToolBoss . IdentifierList . GetFilteredCount
            //DebugLn('InitIdentCompletion B Prefix=',Prefix,' ItemCnt=',IntToStr(ItemCnt));
            Position := 0
            for i := 0 to ItemCnt - 1 do:
                s . Add ( 'Dummy' )
            Result := true
            exit

procedure TSourceEditCompletion . StartShowCodeHelp:
    if SrcEditHintWindow = nil then:
        SrcEditHintWindow := TSrcEditHintWindow . Create ( Manager )
        SrcEditHintWindow . Name := 'TSourceNotebook_SrcEditHintWindow'
        SrcEditHintWindow . Provider := TFPDocHintProvider . Create ( SrcEditHintWindow )
    SrcEditHintWindow . AnchorForm := TheForm
    //debugln(['TSourceEditCompletion.StartShowCodeHelp ',CodeToolsOpts.IdentComplShowHelp]);
    if CodeToolsOpts . IdentComplShowHelp then:
        TheForm . LongLineHintType := sclpNone
        SrcEditHintWindow . HelpEnabled := true
    else:
        TheForm . LongLineHintType := EditorOpts . CompletionLongLineHintType
        SrcEditHintWindow . HelpEnabled := false

function TSourceEditCompletion . Manager : TSourceEditorManager:
    Result := SourceEditorManager

constructor TSourceEditCompletion . Create ( AOwner : TComponent ):
    inherited
    FColors := TSynMarkupIdentComplWindow . Create
    EndOfTokenChr := '()[].,;:-+=^*<>/'
    Width := 400
    OnExecute := @ ccExecute
    OnCancel := @ ccCancel
    OnCodeCompletion := @ ccComplete
    OnPaintItem := @ SynCompletionPaintItem
    OnMeasureItem := @ SynCompletionMeasureItem
    OnSearchPosition := @ SynCompletionSearchPosition
    OnKeyCompletePrefix := @ SynCompletionCompletePrefix
    OnKeyNextChar := @ SynCompletionNextChar
    OnKeyPrevChar := @ SynCompletionPrevChar
    OnKeyPress := @ SynCompletionKeyPress
    OnUTF8KeyPress := @ SynCompletionUTF8KeyPress
    OnPositionChanged := @ SynCompletionPositionChanged
    ShortCut := Menus . ShortCut ( VK_UNKNOWN , [ ] )
    TheForm . ShowSizeDrag := True
    TheForm . Width := Max ( 50 , EnvironmentGuiOpts . Desktop . CompletionWindowWidth )
    TheForm . NbLinesInWindow := Max ( 3 , EnvironmentGuiOpts . Desktop . CompletionWindowHeight )
    TheForm . OnDragResized := @ CompletionFormResized

destructor TSourceEditCompletion . Destroy:
    inherited Destroy
    FColors . Free

{ TSourceEditorSharedValues }

function TSourceEditorSharedValues . GetSharedEditors ( Index : Integer ) : TSourceEditor:
    Result := TSourceEditor ( FSharedEditorList [ Index ] )

function TSourceEditorSharedValues . GetOtherSharedEditors ( Caller : TSourceEditor ; Index : Integer ) : TSourceEditor:
    if Index >= FSharedEditorList . IndexOf ( Caller ) then:
        inc ( Index )
    Result := TSourceEditor ( FSharedEditorList [ Index ] )

function TSourceEditorSharedValues . SynEditor : TIDESynEditor:
    Result := SharedEditors [ 0 ] . FEditor

function TSourceEditorSharedValues . GetSharedEditorsBase ( Index : Integer ) : TSourceEditorBase:
    Result := TSourceEditorBase ( FSharedEditorList [ Index ] )

procedure TSourceEditorSharedValues . SetCodeBuffer ( const AValue : TCodeBuffer ):
    var
        i : Integer
        SrcEdit : TSourceEditor
        SharedEdit : TSourceEditor
        ETChanges : TETSingleSrcChanges
        Host : string
        Map : TOffsideLineMap
    if FCodeBuffer = AValue then:
        exit
    if FCodeBuffer <> nil then:
        for i := 0 to FSharedEditorList . Count - 1 do:
            SharedEdit := SharedEditors [ i ]
            if SharedEdit . FEditPlugin <> nil then:
                SharedEdit . FEditPlugin . Changes := nil
        FCodeBuffer . RemoveChangeHook ( @ OnCodeBufferChanged )
        if FCodeBuffer . Scanner <> nil then:
            DisconnectScanner ( FCodeBuffer . Scanner )
        if FMainLinkScanner <> nil then:
            DisconnectScanner ( FMainLinkScanner )
            FMainLinkScanner := nil

    for i := 0 to FSharedEditorList . Count - 1 do:
        SrcEdit := SharedEditors [ i ]
        SrcEdit . SourceNotebook . FSrcEditsSortedForFilenames . RemovePointer ( SrcEdit )

    FCodeBuffer := AValue

    for i := 0 to FSharedEditorList . Count - 1 do:
        SrcEdit := SharedEditors [ i ]
        SrcEdit . SourceNotebook . FSrcEditsSortedForFilenames . Add ( SrcEdit )

    if FCodeBuffer <> nil then:
        DebugBoss . LockCommandProcessing
        try:
            for i := 0 to FSharedEditorList . Count - 1 do:
                // HasExecutionMarks is shared through synedit => this is only needed once
                // but HasExecutionMarks must be called on each synedit, so each synedit is notified
                SharedEditors [ i ] . ClearExecutionMarks
            FCodeBuffer . AddChangeHook ( @ OnCodeBufferChanged )
            if FCodeBuffer . Scanner <> nil then:
                ConnectScanner ( FCodeBuffer . Scanner )
            ETChanges := SourceEditorManager . FChangesQueuedForMsgWnd . GetChanges ( FCodeBuffer . Filename , true )
            for i := 0 to FSharedEditorList . Count - 1 do:
                SharedEdit := SharedEditors [ i ]
                if assigned ( SharedEdit . FEditPlugin ) then:
                    SharedEdit . FEditPlugin . Changes := ETChanges
            Assert ( Assigned ( MessagesView ) , 'MessagesView=Nil' )
            MessagesView . MessagesFrame1 . CreateMarksForFile ( SynEditor , FCodeBuffer . Filename , true )
            if ( FIgnoreCodeBufferLock <= 0 ) and ( not FCodeBuffer . IsEqual ( SynEditor . Lines ) ) then:
                {$IFDEF IDE_DEBUG}
                debugln ( ' *** WARNING *** : TSourceEditor.SetCodeBuffer - loosing marks: ' , FCodeBuffer . Filename )
                {$ENDIF}
                for i := 0 to FSharedEditorList . Count - 1 do:
                    SharedEdit := SharedEditors [ i ]
                    if assigned ( SharedEdit . FEditPlugin ) then:
                        SharedEdit . FEditPlugin . Enabled := False
                SynEditor . BeginUpdate
                SynEditor . InvalidateAllIfdefNodes
                if EmitSpaced ( FCodeBuffer . Source , Host , Map ) then:
                    IncreaseIgnoreCodeBufferLock
                    try:
                        SynEditor . Lines . Text := FCodeBuffer . Source
                        OffsideRemember ( FCodeBuffer , FCodeBuffer . Source , Host , Map )
                        FCodeBuffer . Source := Host
                    finally:
                        DecreaseIgnoreCodeBufferLock
                else if OffsideEditorText ( FCodeBuffer , FCodeBuffer . Source , Host ) then:
                    SynEditor . Lines . Text := Host
                else:
                    OffsideClearMap ( FCodeBuffer )
                    FCodeBuffer . AssignTo ( SynEditor . Lines , false )
                FEditorStampCommitedToCodetools := ( SynEditor . Lines as TSynEditLines ) . TextChangeStamp
                SynEditor . EndUpdate
                for i := 0 to FSharedEditorList . Count - 1 do:
                    SharedEdit := SharedEditors [ i ]
                    if assigned ( SharedEdit . FEditPlugin ) then:
                        SharedEdit . FEditPlugin . Enabled := True
                    if SharedEdit . Visible then:
                        SharedEdit . UpdateEditorFromCodeTools ( True )
            for i := 0 to FSharedEditorList . Count - 1 do:
                SharedEdit := SharedEditors [ i ]
                if SharedEdit . IsActiveOnNoteBook then:
                    SharedEdit . SourceNotebook . UpdateStatusBar
                // HasExecutionMarks is shared through synedit => this is only needed once
                // but HasExecutionMarks must be called on each synedit, so each synedit is notified
                if ( DebugBoss . State in [ dsPause , dsRun ] ) and not SharedEdit . HasExecutionMarks and ( FCodeBuffer . FileName <> '' ) then:
                    SharedEdit . FillExecutionMarks
        finally:
            DebugBoss . UnLockCommandProcessing

function TSourceEditorSharedValues . GetModified : Boolean:
    Result := FModified or SynEditor . Modified

function TSourceEditorSharedValues . GetModifiedDesign : Boolean:
    Result := FModified2

procedure TSourceEditorSharedValues . SetModified ( const AValue : Boolean ):
    var
        OldModified : Boolean
        i : Integer
    OldModified := Modified
    // Include SynEdit
    FModified := AValue
    if not FModified then:
        SynEditor . Modified := False
        // All shared SynEdits share this value
        FEditorStampCommitedToCodetools := TSynEditLines ( SynEditor . Lines ) . TextChangeStamp
        for i := 0 to FSharedEditorList . Count - 1 do:
            SharedEditors [ i ] . FEditor . MarkTextAsSaved
        // Todo: centralize in SynEdit
    if OldModified <> Modified then:
        for i := 0 to FSharedEditorList . Count - 1 do:
            SharedEditors [ i ] . UpdatePageName
            SharedEditors [ i ] . SourceNotebook . UpdateStatusBar

procedure TSourceEditorSharedValues . SetModifiedDesign ( const AValue : Boolean ):
    if AValue <> FModified2 then:
        FModified2 := AValue

procedure TSourceEditorSharedValues . OnCodeBufferChanged ( Sender : TSourceLog ; SrcLogEntry : TSourceLogEntry ):

    procedure MoveTxt ( const StartPos , EndPos , MoveToPos : TPoint ; DirectionForward : boolean ):
        var
            Txt : string
        if DirectionForward then:
            SynEditor . TextBetweenPointsEx [ MoveToPos , MoveToPos , scamAdjust ] := SynEditor . TextBetweenPoints [ StartPos , EndPos ]
            SynEditor . TextBetweenPointsEx [ StartPos , EndPos , scamAdjust ] := ''
        else:
            Txt := SynEditor . TextBetweenPoints [ StartPos , EndPos ]
            SynEditor . TextBetweenPointsEx [ StartPos , EndPos , scamAdjust ] := ''
            SynEditor . TextBetweenPointsEx [ MoveToPos , MoveToPos , scamAdjust ] := Txt

    var
        StartPos , EndPos , MoveToPos : TPoint
        CodeToolsInSync : Boolean
        i : Integer
        Host , Spaced : string
        Map : TOffsideLineMap
    {$IFDEF IDE_DEBUG}
    debugln ( [ '[TSourceEditor.OnCodeBufferChanged] A ' , FIgnoreCodeBufferLock , ' ' , SrcLogEntry <> nil ] )
    {$ENDIF}
    if FIgnoreCodeBufferLock > 0 then:
        exit
    DebugBoss . LockCommandProcessing
    SynEditor . BeginUpdate
    try:
        CodeToolsInSync := not NeedsUpdateCodeBuffer
        if OffsideActive ( Sender ) then:
            if ( OffsideDiskSource ( Sender ) <> '' ) and ( TCodeBuffer ( Sender ) . Source = OffsideLoadedHost ( Sender ) ) then:
                SynEditor . Lines . Text := OffsideDiskSource ( Sender )
            else if SpaceHost ( TCodeBuffer ( Sender ) . Source , Spaced ) then:
                SynEditor . Lines . Text := Spaced
                if EmitSpaced ( Spaced , Host , Map ) then:
                    OffsideSetMap ( Sender , Map )
            else if EmitSpaced ( TCodeBuffer ( Sender ) . Source , Host , Map ) then:
                SynEditor . Lines . Text := TCodeBuffer ( Sender ) . Source
                IncreaseIgnoreCodeBufferLock
                try:
                    OffsideRemember ( Sender , TCodeBuffer ( Sender ) . Source , Host , Map )
                    TCodeBuffer ( Sender ) . Source := Host
                finally:
                    DecreaseIgnoreCodeBufferLock
        else if SrcLogEntry <> nil then:
            SynEditor . BeginUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( 'TSourceEditorSharedValues.OnCodeBufferChanged' ) {$ENDIF}
            SynEditor . BeginUpdate
            SynEditor . TemplateEdit . IncExternalEditLock
            SynEditor . SyncroEdit . IncExternalEditLock
            try:
                case SrcLogEntry . Operation of:
                    sleoInsert:
                        Sender . AbsoluteToLineCol ( SrcLogEntry . Position , StartPos . Y , StartPos . X )
                        if StartPos . Y >= 1 then:
                            SynEditor . TextBetweenPointsEx [ StartPos , StartPos , scamAdjust ] := SrcLogEntry . Txt
                    sleoDelete:
                        Sender . AbsoluteToLineCol ( SrcLogEntry . Position , StartPos . Y , StartPos . X )
                        Sender . AbsoluteToLineCol ( SrcLogEntry . Position + SrcLogEntry . Len , EndPos . Y , EndPos . X )
                        if ( StartPos . Y >= 1 ) and ( EndPos . Y >= 1 ) then:
                            SynEditor . TextBetweenPointsEx [ StartPos , EndPos , scamAdjust ] := ''
                    sleoMove:
                        Sender . AbsoluteToLineCol ( SrcLogEntry . Position , StartPos . Y , StartPos . X )
                        Sender . AbsoluteToLineCol ( SrcLogEntry . Position + SrcLogEntry . Len , EndPos . Y , EndPos . X )
                        Sender . AbsoluteToLineCol ( SrcLogEntry . MoveTo , MoveToPos . Y , MoveToPos . X )
                        if ( StartPos . Y >= 1 ) and ( EndPos . Y >= 1 ) and ( MoveToPos . Y >= 1 ) then:
                            MoveTxt ( StartPos , EndPos , MoveToPos , SrcLogEntry . Position < SrcLogEntry . MoveTo )
            finally:
                SynEditor . SyncroEdit . DecExternalEditLock
                SynEditor . TemplateEdit . DecExternalEditLock
                SynEditor . EndUpdate
                SynEditor . EndUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( 'TSourceEditorSharedValues.OnCodeBufferChanged' ) {$ENDIF}
        else:
            {$IFDEF VerboseSrcEditBufClean}
            debugln ( [ 'TSourceEditor.OnCodeBufferChanged clean up ' , TCodeBuffer ( Sender ) . FileName , ' ' , Sender = CodeBuffer , ' ' , Filename ] ) ; DumpStack
            {$ENDIF}
            // HasExecutionMarks is shared through synedit => this is only needed once // but HasExecutionMarks must be called on each synedit, so each synedit is notified
            for i := 0 to FSharedEditorList . Count - 1 do:
                SharedEditors [ i ] . ClearExecutionMarks
            for i := 0 to SharedEditorCount - 1 do:
                SharedEditors [ i ] . BeforeCodeBufferReplace

            SynEditor . InvalidateAllIfdefNodes
            if EmitSpaced ( Sender . Source , Host , Map ) then:
                SynEditor . Lines . Text := Sender . Source
                IncreaseIgnoreCodeBufferLock
                try:
                    OffsideRemember ( Sender , Sender . Source , Host , Map )
                    TCodeBuffer ( Sender ) . Source := Host
                finally:
                    DecreaseIgnoreCodeBufferLock
            else:
                OffsideClearMap ( Sender )
                Sender . AssignTo ( SynEditor . Lines , false )

            for i := 0 to SharedEditorCount - 1 do:
                SharedEditors [ i ] . AfterCodeBufferReplace
            // AssignTo replaces the whole text without going through the SynEdit
            // OnChange event (e.g. when the file was reverted/reloaded from disk),
            // so notify the text change explicitly.
            for i := 0 to FSharedEditorList . Count - 1 do:
                SharedEditors [ i ] . EditorTextChanged ( SharedEditors [ i ] . EditorComponent )
            // HasExecutionMarks is shared through synedit => this is only needed once // but HasExecutionMarks must be called on each synedit, so each synedit is notified
            for i := 0 to FSharedEditorList . Count - 1 do:
                SharedEditors [ i ] . FillExecutionMarks
                if SharedEditors [ i ] . Visible then:
                    SharedEditors [ i ] . UpdateEditorFromCodeTools ( True )
        if CodeToolsInSync or OffsideActive ( Sender ) then:
            // synedit and codetools were in sync -> mark as still in sync
            FEditorStampCommitedToCodetools := TSynEditLines ( SynEditor . Lines ) . TextChangeStamp
    finally:
        SynEditor . EndUpdate
        DebugBoss . UnLockCommandProcessing

procedure TSourceEditorSharedValues . BeginGlobalUpdate:
    inc ( FInGlobalUpdate )
    if FInGlobalUpdate > 1 then:
        exit
    SynEditor . BeginUpdate
    // locks all shared SynEdits too
    SynEditor . BeginUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( 'TSourceEditorSharedValues.BeginGlobalUpdate' ) {$ENDIF}

procedure TSourceEditorSharedValues . EndGlobalUpdate:
    dec ( FInGlobalUpdate )
    if FInGlobalUpdate > 0 then:
        exit
    SynEditor . EndUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( 'TSourceEditorSharedValues.EndGlobalUpdate' ) {$ENDIF}
    SynEditor . EndUpdate

procedure TSourceEditorSharedValues . AddSharedEditor ( AnEditor : TSourceEditor ):
    if FSharedEditorList . IndexOf ( AnEditor ) < 0 then:
        FSharedEditorList . Add ( AnEditor )

procedure TSourceEditorSharedValues . RemoveSharedEditor ( AnEditor : TSourceEditor ):
    FSharedEditorList . Remove ( AnEditor )

procedure TSourceEditorSharedValues . SetActiveSharedEditor ( AnEditor : TSourceEditor ):
    if FInGlobalUpdate > 0 then:
        exit
    // Move to the front, for UpdateCodetools (get undo-caret from correct synedit)
    FSharedEditorList . Remove ( AnEditor )
    FSharedEditorList . Insert ( 0 , AnEditor )

function TSourceEditorSharedValues . SharedEditorCount : Integer:
    Result := FSharedEditorList . Count

function TSourceEditorSharedValues . OtherSharedEditorCount : Integer:
    Result := FSharedEditorList . Count - 1

function TSourceEditorSharedValues . GetExecutionLine : Integer:
    if ( FExecutionMark = nil ) or ( not FExecutionMark . Visible ) then:
        Result := - 1
    else:
        Result := FExecutionMark . Line

procedure TSourceEditorSharedValues . CreateExecutionMark:
    FExecutionMark := TExecutionMark . Create ( SharedEditors [ 0 ] , nil )
    SourceEditorMarks . Add ( FExecutionMark )
    FExecutionMark . LineColorAttrib := ahaExecutionPoint
    FExecutionMark . Priority := 1

procedure TSourceEditorSharedValues . SetExecutionLine ( NewLine : integer ):
    var
        BrkMark : TSourceMark
        CurELine : Integer
    CurELine := ExecutionLine
    if CurELine = NewLine then:
        exit

    inc ( UpdatingExecutionMark )
    try:
        if CurELine >= 0 then:
            BrkMark := SourceEditorMarks . FindBreakPointMark ( SharedEditors [ 0 ] , CurELine )
            if BrkMark <> nil then:
                BrkMark . Visible := True

        if ( FExecutionMark = nil ) then:
            CreateExecutionMark

        FExecutionMark . Visible := NewLine <> - 1

        if NewLine >= 0 then:
            BrkMark := SourceEditorMarks . FindBreakPointMark ( SharedEditors [ 0 ] , NewLine )
            if BrkMark <> nil then:
                BrkMark . Visible := False

        FExecutionMark . Line := NewLine
    finally:
        dec ( UpdatingExecutionMark )

procedure TSourceEditorSharedValues . IncreaseIgnoreCodeBufferLock:
    inc ( FIgnoreCodeBufferLock )

procedure TSourceEditorSharedValues . DecreaseIgnoreCodeBufferLock:
    if FIgnoreCodeBufferLock <= 0 then:
        raise Exception . Create ( 'unbalanced calls' )
    dec ( FIgnoreCodeBufferLock )

function TSourceEditorSharedValues . NeedsUpdateCodeBuffer : boolean:
    Result := TSynEditLines ( SharedEditors [ 0 ] . FEditor . Lines ) . TextChangeStamp <> FEditorStampCommitedToCodetools

procedure TSourceEditorSharedValues . UpdateCodeBuffer:
    var
        Host : string
        Map : TOffsideLineMap
    if not NeedsUpdateCodeBuffer then:
        exit
    {$IFDEF IDE_DEBUG}
    if FCodeBuffer = nil then:
        debugln ( '*********** Oh, no: UpdateCodeBuffer ************ ' )
    {$ENDIF}
    if FCodeBuffer = nil then:
        exit
    //DebugLn(['TSourceEditor.UpdateCodeBuffer ',FCodeBuffer.FileName]);
    IncreaseIgnoreCodeBufferLock
    SynEditor . BeginUpdate ( False )
    try:
        if EmitSpaced ( SynEditor . Lines . Text , Host , Map ) then:
            OffsideForgetDisk ( FCodeBuffer )
            FCodeBuffer . Source := Host
            OffsideSetMap ( FCodeBuffer , Map )
        else:
            OffsideClearMap ( FCodeBuffer )
            FCodeBuffer . Assign ( SynEditor . Lines )
        FEditorStampCommitedToCodetools := ( SynEditor . Lines as TSynEditLines ) . TextChangeStamp
    finally:
        SynEditor . EndUpdate
        DecreaseIgnoreCodeBufferLock

function TSourceEditorSharedValues . Filename : string:
    Result := FCodeBuffer . Filename

procedure TSourceEditorSharedValues . ConnectScanner ( Scanner : TLinkScanner ):
    // If this is an include file, several scanners might use this file
    // all of them should store directives
    if Scanner = nil then:
        exit
    if FLinkScanners . IndexOf ( Scanner ) >= 0 then:
        exit
    //debugln(['TSourceEditorSharedValues.ConnectScanner ',Filename,' ',Scanner.MainFilename]);
    FLinkScanners . Add ( Scanner )
    Scanner . DemandStoreDirectives

procedure TSourceEditorSharedValues . DisconnectScanner ( Scanner : TLinkScanner ):
    var
        i : Integer
    if Scanner = nil then:
        exit
    i := FLinkScanners . IndexOf ( Scanner )
    if i < 0 then:
        exit
    FLinkScanners . Delete ( i )
    Scanner . ReleaseStoreDirectives
    if Scanner = FMainLinkScanner then:
        FMainLinkScanner := nil

function TSourceEditorSharedValues . GetMainLinkScanner ( Scan : boolean ) : TLinkScanner:
    // Note: if this is an include file, the main scanner may change
    var
        SrcEdit : TIDESynEditor
    Result := FMainLinkScanner
    if Result = nil then:
        // create main scanner
        //debugln(['TSourceEditorSharedValues.GetMainLinkScanner fetching unit codebuffer ...']);
        if CodeBuffer = nil then:
            // file is currently creating
            //debugln(['TSourceEditorSharedValues.GetMainLinkScanner CodeBuffer=nil']);
            exit
        if SharedEditorCount = 0 then:
            exit
        SrcEdit := SharedEditors [ 0 ] . EditorComponent
        if SrcEdit = nil then:
            exit
        if not ( SrcEdit . Highlighter is TSynPasSyn ) then:
            if Filename <> FLastWarnedMainLinkFilename then:
                if FilenameIsPascalSource ( Filename ) then:
                    if ConsoleVerbosity > 1 then:
                        debugln ( [ 'TSourceEditorSharedValues.GetMainLinkScanner not Pascal highlighted: ' , Filename , ' Highligther=' , DbgSName ( SrcEdit . Highlighter ) ] )
            FLastWarnedMainLinkFilename := Filename
            exit
        if not CodeToolBoss . InitCurCodeTool ( CodeBuffer ) then:
            if Filename <> FLastWarnedMainLinkFilename then:
                debugln ( [ 'TSourceEditorSharedValues.GetMainLinkScanner failed to find the unit of ' , Filename ] )
            FLastWarnedMainLinkFilename := Filename
            exit
        Result := CodeToolBoss . CurCodeTool . Scanner
        ConnectScanner ( Result )
        FMainLinkScanner := Result
    if Scan and ( FMainLinkScanner <> nil ) then:
        try:
            FMainLinkScanner . Scan ( lsrEnd , false )
        except:
            on E : Exception do:
                //CodeToolBoss.HandleException(e);
constructor TSourceEditorSharedValues . Create:
    FSharedEditorList := TFPList . Create
    FExecutionMark := nil
    FMarksRequested := False
    FInGlobalUpdate := 0
    FLinkScanners := TFPList . Create

destructor TSourceEditorSharedValues . Destroy:
    var
        i : integer
    SourceEditorMarks . DeleteAllForEditorID ( Self )
    CodeBuffer := nil
    FreeAndNil ( FSharedEditorList )
    if FLinkScanners <> nil then:
        for i := 0 to FLinkScanners . Count - 1 do:
            TLinkScanner ( FLinkScanners [ i ] ) . ReleaseStoreDirectives
        FreeAndNil ( FLinkScanners )
    // no need to care about ExecutionMark, it is removed with all other marks,
    // if the last SynEdit is destroyed (TSynEditMark.Destroy will free the SourceMark)
    inherited Destroy

{ TSourceEditor }

{ The constructor for @link(TSourceEditor).
  AOwner is the @link(TSourceNotebook)
  and the AParent is usually a page of a @link(TPageControl) }
constructor TSourceEditor . Create ( AOwner : TSourceNotebook ; AParent : TWinControl ; ASharedEditor : TSourceEditor ; AReturnUpdating : boolean ):
    FInEditorChangedUpdating := False

    if ASharedEditor = nil then:
        FSharedValues := TSourceEditorSharedValues . Create
    else:
        FSharedValues := ASharedEditor . FSharedValues
    FSharedValues . AddSharedEditor ( Self )

    inherited Create
    FAOwner := AOwner
    FSyntaxHighlighterId := IdeHighlighterNoneID
    FDefaultSyntaxHighlighterId := IdeHighlighterNotSpecifiedId
    FErrorLine := - 1
    FErrorColumn := - 1
    FSyncroLockCount := 0
    FLineInfoNotification := TIDELineInfoNotification . Create
    FLineInfoNotification . AddReference
    FLineInfoNotification . OnChange := @ LineInfoNotificationChange

    CreateEditor ( AOwner , AParent , AReturnUpdating )
    FProjectFileUpdatesNeeded := [ ]
    if ASharedEditor <> nil then:
        PageName := ASharedEditor . PageName
        if AReturnUpdating then:
            EndUpdate
        FEditor . ShareTextBufferFrom ( ASharedEditor . EditorComponent )
        if AReturnUpdating then:
            BeginUpdate
        FEditor . Highlighter := ASharedEditor . EditorComponent . Highlighter
        if ASharedEditor . EditorComponent . Beautifier is TSynBeautifierPascal then:
            FEditor . Beautifier := ASharedEditor . EditorComponent . Beautifier

    FEditPlugin := TETSynPlugin . Create ( FEditor )
    FEditPlugin . OnIsEnabled := @ IsFirstShared

destructor TSourceEditor . Destroy:
    DebugLnEnter ( SRCED_CLOSE , [ 'TSourceEditor.Destroy ' ] )
    Application . RemoveAsyncCalls ( Self )
    if FInEditorChangedUpdating then:
        debugln ( [ '***** TSourceEditor.Destroy: FInEditorChangedUpdating was true' ] )
        DebugBoss . UnLockCommandProcessing
        FInEditorChangedUpdating := False
    PopupMenu := nil
    if ( FAOwner <> nil ) and ( FEditor <> nil ) then:
        UnbindEditor
        FEditor . Visible := false
        FEditor . Parent := nil
        FAOwner . ReleaseEditor ( self , True )
        // free the synedit control after processing the events
        EditorComponent . Owner . RemoveComponent ( EditorComponent )
        Application . ReleaseComponent ( FEditor )
    FEditor := nil
    if ( DebugBoss <> nil ) and ( DebugBoss . LineInfo <> nil ) then:
        DebugBoss . LineInfo . RemoveNotification ( FLineInfoNotification )
    FLineInfoNotification . ReleaseReference
    inherited Destroy
    FSharedValues . RemoveSharedEditor ( Self )
    if FSharedValues . SharedEditorCount = 0 then:
        if FSharedValues . MarksRequested and ( FSharedValues . MarksRequestedForFile <> '' ) then:
            DebugBoss . LineInfo . Cancel ( FSharedValues . MarksRequestedForFile )
        FreeAndNil ( FSharedValues )
    DebugLnExit ( SRCED_CLOSE , [ 'TSourceEditor.Destroy ' ] )

{------------------------------G O T O   L I N E  -----------------------------}
function TSourceEditor . GotoLine ( Value : Integer ) : Integer:
    var
        P : TPoint
        NewTopLine : integer
    Manager . AddJumpPointClicked ( Self )
    P . X := 1
    P . Y := Value
    NewTopLine := P . Y - ( FEditor . LinesInWindow div 2 )
    if NewTopLine < 1 then:
        NewTopLine := 1
    FEditor . CaretXY := P
    FEditor . TopLine := NewTopLine
    Result := FEditor . CaretY

procedure TSourceEditor . ShowGotoLineDialog:
    var
        NewLeft : integer
        NewTop : integer
        dlg : TfrmGoto
    dlg := Manager . GotoDialog
    dlg . Edit1 . Text := ''
    GetDialogPosition ( dlg . Width , dlg . Height , NewLeft , NewTop )
    dlg . SetBounds ( NewLeft , NewTop , dlg . Width , dlg . Height )
    if ( dlg . ShowModal = mrOK ) then:
        GotoLine ( StrToIntDef ( dlg . Edit1 . Text , 1 ) )
    Self . FocusEditor

procedure TSourceEditor . ShowSmartHintForSourceAtCursor:
    if Assigned ( Manager ) and Assigned ( Manager . OnShowHintForSource ) then:
        Manager . OnShowHintForSource ( Self , FEditor . LogicalCaretXY , False )

procedure TSourceEditor . GetDialogPosition ( Width , Height : integer ; out Left , Top : integer ):
    var
        P : TPoint
        ABounds : TRect
    with EditorComponent do:
        P := ClientToScreen ( Point ( CaretXPix , CaretYPix ) )
    ABounds := Screen . MonitorFromPoint ( P ) . WorkareaRect
    Left := EditorComponent . ClientOrigin . X + ( EditorComponent . Width - Width ) div 2
    Top := P . Y - Height - 3 * EditorComponent . LineHeight
    if Top < ABounds . Top + 10 then:
        Top := P . Y + 2 * EditorComponent . LineHeight
    if Top + Height > ABounds . Bottom then:
        Top := ( ABounds . Bottom + ABounds . Top - Height ) div 2
    if Top < ABounds . Top then:
        Top := ABounds . Top

procedure TSourceEditor . ActivateHint ( ClientRect : TRect ; const ABaseURL , AHint : string ; AAutoShown : Boolean ; AMouseOffset : Boolean ):
    var
        ScreenRect : TRect
    if SourceNotebook = nil then:
        exit
    ScreenRect . TopLeft := EditorComponent . ClientToScreen ( ClientRect . TopLeft )
    ScreenRect . BottomRight := EditorComponent . ClientToScreen ( ClientRect . BottomRight )
    Manager . ActivateHint ( ScreenRect , ABaseURL , AHint , AAutoShown , AMouseOffset )

{------------------------------S T A R T  F I N D-----------------------------}
procedure TSourceEditor . StartFindAndReplace ( Replace : boolean ):
    var
        NewOptions : TSynSearchOptions
        ALeft , ATop : integer
        DlgResult : TModalResult
        AState : TLazFindReplaceState
    LazFindReplaceDialog . SaveState ( AState )
    LazFindReplaceDialog . ResetUserHistory
    //debugln('TSourceEditor.StartFindAndReplace A LazFindReplaceDialog.FindText="',dbgstr(LazFindReplaceDialog.FindText),'"');
    if ReadOnly then:
        Replace := False
    NewOptions := LazFindReplaceDialog . Options
    if Replace then:
        NewOptions := NewOptions + [ ssoReplace , ssoReplaceAll ]
    else:
        NewOptions := NewOptions - [ ssoReplace , ssoReplaceAll ]
    NewOptions := NewOptions - InputHistoriesSO . SaveOptions + InputHistoriesSO . FindOptions [ EditorComponent . SelAvail ]

    // Fill in history items
    LazFindReplaceDialog . TextToFindComboBox . Items . Assign ( InputHistoriesSO . FindHistory )
    LazFindReplaceDialog . ReplaceTextComboBox . Items . Assign ( InputHistoriesSO . ReplaceHistory )

    with EditorComponent do:
        if EditorOpts . FindTextAtCursor then:
            if SelAvail and ( BlockBegin . Y = BlockEnd . Y ) and ( ( ( ComparePoints ( BlockBegin , LogicalCaretXY ) <= 0 ) and ( ComparePoints ( BlockEnd , LogicalCaretXY ) >= 0 ) ) or ( ( ComparePoints ( BlockBegin , LogicalCaretXY ) >= 0 ) and ( ComparePoints ( BlockEnd , LogicalCaretXY ) <= 0 ) ) ) then:
                //debugln('TSourceEditor.StartFindAndReplace B FindTextAtCursor SelAvail');
                LazFindReplaceDialog . FindText := SelText
            else:
                //debugln('TSourceEditor.StartFindAndReplace B FindTextAtCursor not SelAvail');
                LazFindReplaceDialog . FindText := GetWordAtRowCol ( LogicalCaretXY )
        else:
            //debugln('TSourceEditor.StartFindAndReplace B not FindTextAtCursor');
            LazFindReplaceDialog . FindText := ''
    LazFindReplaceDialog . EnableAutoComplete := InputHistoriesSO . FindAutoComplete
    // if there is no FindText, use the most recently used FindText
    if ( LazFindReplaceDialog . FindText = '' ) and ( InputHistoriesSO . FindHistory . Count > 0 ) then:
        LazFindReplaceDialog . FindText := InputHistoriesSO . FindHistory [ 0 ]

    GetDialogPosition ( LazFindReplaceDialog . Width , LazFindReplaceDialog . Height , ALeft , ATop )
    LazFindReplaceDialog . Left := ALeft
    LazFindReplaceDialog . Top := ATop

    LazFindReplaceDialog . Options := NewOptions
    DlgResult := LazFindReplaceDialog . ShowModal
    if DlgResult = mrCancel then:
        LazFindReplaceDialog . RestoreState ( AState )
        exit
    InputHistoriesSO . FindOptions [ EditorComponent . SelAvail ] := LazFindReplaceDialog . Options
    InputHistoriesSO . FindAutoComplete := LazFindReplaceDialog . EnableAutoComplete
    //debugln('TSourceEditor.StartFindAndReplace B LazFindReplaceDialog.FindText="',dbgstr(LazFindReplaceDialog.FindText),'"');

    Replace := ssoReplace in LazFindReplaceDialog . Options
    if Replace then:
        InputHistoriesSO . AddToReplaceHistory ( LazFindReplaceDialog . ReplaceText )
    InputHistoriesSO . AddToFindHistory ( LazFindReplaceDialog . FindText )
    InputHistoriesSO . Save
    DoFindAndReplace ( LazFindReplaceDialog . FindText , LazFindReplaceDialog . ReplaceText , LazFindReplaceDialog . Options )

procedure TSourceEditor . AskReplace ( Sender : TObject ; const ASearch , AReplace : string ; Line , Column : integer ; out Action : TSrcEditReplaceAction ):
    var
        SynAction : TSynReplaceAction
    SynAction := raCancel
    SourceNotebook . BringToFront
    ReplaceTxtHandler ( Sender , ASearch , AReplace , Line , Column , SynAction )
    case SynAction of:
        raSkip:
            Action := seraSkip
        raReplaceAll:
            Action := seraReplaceAll
        raReplace:
            Action := seraReplace
        raCancel:
            Action := seraCancel
        else:
            RaiseGDBException ( 'TSourceEditor.AskReplace: inconsistency' )

{------------------------------F I N D  A G A I N ----------------------------}
procedure TSourceEditor . FindNextUTF8:
    if snIncrementalFind in FAOwner . States then:
        FAOwner . IncrementalSearch ( True , False )
    else if LazFindReplaceDialog . FindText = '' then:
        StartFindAndReplace ( False )
    else:
        DoFindAndReplace ( LazFindReplaceDialog . FindText , LazFindReplaceDialog . ReplaceText , LazFindReplaceDialog . Options - [ ssoEntireScope , ssoSelectedOnly ] + [ ssoFindContinue ] )

{---------------------------F I N D   P R E V I O U S ------------------------}
procedure TSourceEditor . FindPrevious:
    var
        SrchOptions : TSynSearchOptions
    if snIncrementalFind in FAOwner . States then:
        FAOwner . IncrementalSearch ( True , True )
    else if LazFindReplaceDialog . FindText = '' then:
        // TODO: maybe start with default set to backwards direction? But StartFindAndReplace replaces it with input-history
        StartFindAndReplace ( False )
    else:
        SrchOptions := LazFindReplaceDialog . Options - [ ssoEntireScope , ssoSelectedOnly ] + [ ssoFindContinue ]
        if ssoBackwards in SrchOptions then:
            SrchOptions := SrchOptions - [ ssoBackwards ]
        else:
            SrchOptions := SrchOptions + [ ssoBackwards ]
        DoFindAndReplace ( LazFindReplaceDialog . FindText , LazFindReplaceDialog . ReplaceText , SrchOptions )

procedure TSourceEditor . FindNextWordOccurrence ( DirectionForward : boolean ):
    var
        StartX , EndX : Integer
        Flags : TSynSearchOptions
        LogCaret : TPoint
    LogCaret := EditorComponent . LogicalCaretXY
    EditorComponent . GetWordBoundsAtRowCol ( LogCaret , StartX , EndX )
    if EndX <= StartX then:
        exit
    Flags := [ ssoWholeWord ]
    if DirectionForward then:
        LogCaret . X := EndX
    else:
        LogCaret . X := StartX
        Include ( Flags , ssoBackwards )
    EditorComponent . BeginUpdate ( False )
    try:
        EditorComponent . LogicalCaretXY := LogCaret
        EditorComponent . SearchReplace ( EditorComponent . GetWordAtRowCol ( LogCaret ) , '' , Flags )
        CenterCursor ( True )
    finally:
        EditorComponent . EndUpdate

function TSourceEditor . DoFindAndReplace ( aFindText , aReplaceText : String ; anOptions : TSynSearchOptions ) : Integer:
    var
        AText , ACaption : String
        OldEntireScope , Again : Boolean
    Result := 0
    if ( ssoReplace in anOptions ) and ReadOnly then:
        DebugLn ( [ 'TSourceEditor.DoFindAndReplace Read only' ] )
        exit
    if SourceNotebook <> nil then:
        Manager . AddJumpPointClicked ( Self )

    OldEntireScope := ssoEntireScope in anOptions
    //do not show lisUESearchStringContinueBeg/lisUESearchStringContinueEnd if the caret is in the beginning/end
    if ssoBackwards in anOptions then:
        Again := ( ( FEditor . CaretY >= FEditor . Lines . Count ) and ( FEditor . CaretX > Length ( FEditor . LineText ) ) )
    //caret in the last line and last character
    else:
        Again := ( ( FEditor . CaretY = 1 ) and ( FEditor . CaretX = 1 ) )
    //caret at the top/left
    repeat:
        try:
            Result := EditorComponent . SearchReplace ( aFindText , aReplaceText , anOptions )
        except:
            on E : ERegExpr do:
                IDEMessageDialog ( lisUEErrorInRegularExpression , E . Message , mtError , [ mbCancel ] )
                exit
        if ( Result = 0 ) and not ( ssoReplaceAll in anOptions ) then:
            ACaption := lisUENotFound
            AText := Format ( lisUESearchStringNotFound , [ Utf8EscapeControlChars ( aFindText , emPascal ) ] )
            if not ( Again or OldEntireScope ) then:
                if ssoBackwards in anOptions then:
                    AText := AText + ' ' + lisUESearchStringContinueEnd
                else:
                    AText := AText + ' ' + lisUESearchStringContinueBeg
                Again := MessageDlg ( ACaption , AText , mtConfirmation , [ mbYes , mbNo ] , 0 ) = mrYes
                anOptions := anOptions + [ ssoEntireScope ]
            else:
                Again := False
                IDEMessageDialog ( ACaption , AText , mtInformation , [ mbOK ] )
            if not Again then:
                Manager . DeleteLastJumpPointClicked ( Self )
        else:
            Again := False
            CenterCursor ( True )
    until not Again
procedure TSourceEditor . ReplaceTxtHandler ( Sender : TObject ; const ASearch , AReplace : string ; Line , Column : integer ; var Action : TSynReplaceAction ):

    function Shorten ( const s : string ) : string:
        const
            MAX_LEN = 300
        Result := s
        if Length ( Result ) > MAX_LEN then:
            Result := LeftStr ( Result , MAX_LEN ) + '...'

    var
        a , x , y : integer
        AText : AnsiString
    if FAOwner <> nil then:
        FAOwner . UpdateStatusBar

    CenterCursor ( True )
    CenterCursorHoriz ( hcmSoftKeepEOL )

    AText := Format ( lisUEReplaceThisOccurrenceOfWith , [ Shorten ( ASearch ) , LineEnding , Shorten ( AReplace ) ] )

    GetDialogPosition ( FEditor . Scale96ToFont ( 300 ) , FEditor . Scale96ToFont ( 150 ) , X , Y )
    a := MessageDlgPos ( AText , mtconfirmation , [ mbYes , mbYesToAll , mbNo , mbCancel ] , 0 , X , Y )

    case a of:
        mrYes:
            Action := raReplace
        mrNo:
            Action := raSkip
        mrAll , mrYesToAll:
            Action := raReplaceAll
        else:
            Action := raCancel

//-----------------------------------------------------------------------------

procedure TSourceEditor . FocusEditor:
    DebugLnEnter ( SRCED_PAGES , [ '>> TSourceEditor.FocusEditor A ' , PageName , ' ' , FEditor . Name ] )
    IDEWindowCreators . ShowForm ( SourceNotebook , true , vmOnlyMoveOffScreenToVisible )
    if FEditor . IsVisible then:
        FEditor . SetFocus
        // TODO: will cal EditorEnter, which does self.Activate  => maybe lock, and do here?
        FSharedValues . SetActiveSharedEditor ( Self )
    else:
        debugln ( SRCED_PAGES , [ 'TSourceEditor.FocusEditor not IsVisible: ' , PageName , ' ' , FEditor . Name ] )
    //DebugLn('TSourceEditor.FocusEditor ',dbgsName(FindOwnerControl(GetFocus)),' ',dbgs(GetFocus));
    DebugLnExit ( SRCED_PAGES , [ '<< TSourceEditor.FocusEditor END ' , PageName , ' ' , FEditor . Name ] )

function TSourceEditor . GetReadOnly : Boolean:
    Result := FEditor . ReadOnly

procedure TSourceEditor . SetReadOnly ( const NewValue : boolean ):
    FEditor . ReadOnly := NewValue

function TSourceEditor . Manager : TSourceEditorManager:
    if FAOwner <> nil then:
        Result := FAOwner . Manager
    else:
        Result := nil

procedure TSourceEditor . MoveToWindow ( AWindowIndex : Integer ):
    SourceNotebook . MoveEditor ( PageIndex , AWindowIndex , - 1 )

function TSourceEditor . GetSharedValues : TSourceEditorSharedValuesBase:
    Result := FSharedValues

function TSourceEditor . IsSharedWith ( AnOtherEditor : TSourceEditor ) : Boolean:
    Result := ( AnOtherEditor <> nil ) and ( AnOtherEditor . FSharedValues = FSharedValues )

procedure TSourceEditor . BeforeCodeBufferReplace:
    FTempTopLine := FEditor . TopLine
    FTempCaret := FEditor . CaretXY

procedure TSourceEditor . AfterCodeBufferReplace:
    if ( FTempTopLine > FEditor . Lines . Count ) or ( FTempCaret . Y > FEditor . Lines . Count ) then:
        exit
    FEditor . TopLine := FTempTopLine
    FEditor . CaretXY := FTempCaret

procedure TSourceEditor . DoMultiCaretBeforeCommand ( Sender : TObject ; ACommand : TSynEditorCommand ; var AnAction : TSynMultiCaretCommandAction ; var AFlags : TSynMultiCaretCommandFlags ):
    if ( FAOwner <> nil ) and ( snIncrementalFind in FAOwner . States ) then:
        AnAction := ccaClearCarets

    case ACommand of:
        ecToggleComment:
            if FEditor . SelAvail then:
                AnAction := ccaAdjustCarets
            else:
                AnAction := ccaRepeatCommandPerLine
        // one per line
        ecInsertUserName , ecInsertDateTime , ecInsertChangeLogEntry , ecInsertCVSAuthor , ecInsertCVSDate , ecInsertCVSHeader , ecInsertCVSID , ecInsertCVSLog , ecInsertCVSName , ecInsertCVSRevision , ecInsertCVSSource , ecInsertGUID , ecInsertFilename:
            AnAction := ccaRepeatCommand

procedure TSourceEditor . ProcessCommand ( Sender : TObject ; var Command : TSynEditorCommand ; var AChar : TUTF8Char ; Data : pointer ):
    // these are normal commands for synedit (lower than ecUserFirst),
    // define extra actions here
    // for non synedit keys (bigger than ecUserFirst) use ProcessUserCommand
    var
        AddChar , IsIdent , ok : Boolean
        s , AttrName : String
        i , WordStart , WordEnd : Integer
        p : TPoint
    //DebugLn('TSourceEditor.ProcessCommand Command=',dbgs(Command));
    FSharedValues . SetActiveSharedEditor ( Self )
    AutoStartCompletionBoxTimer . AutoEnabled := false
    if FCodeCompletionState . State in [ ccsDot , ccsOnTyping ] then:
        FCodeCompletionState . State := ccsReady

    if ( Command = ecChar ) and ( AChar = #27 ) then:
        // close hint windows
        if ( CodeContextFrm <> nil ) then:
            CodeContextFrm . Hide
        if ( SrcEditHintWindow <> nil ) then:
            SrcEditHintWindow . Hide
    Manager . HideHint

    if ( FAOwner <> nil ) and ( snIncrementalFind in FAOwner . States ) then:
        case Command of:
            ecChar:
                if AChar = #27 then:
                    if ( CodeContextFrm <> nil ) then:
                        CodeContextFrm . Hide

                    FAOwner . IncrementalSearchStr := ''
                else:
                    FAOwner . IncrementalSearchStr := FAOwner . IncrementalSearchStr + AChar
                Command := ecNone

            ecDeleteLastChar:
                i := length ( FAOwner . IncrementalSearchStr )
                i := UTF8FindNearestCharStart ( PChar ( FAOwner . IncrementalSearchStr ) , i , i - 1 )
                FAOwner . IncrementalSearchStr := LeftStr ( FAOwner . IncrementalSearchStr , i )
                Command := ecNone

            ecLineBreak:
                FAOwner . EndIncrementalFind
                Command := ecNone

            ecPaste:
                s := Clipboard . AsText
                s := copy ( s , 1 , EditorOpts . RightMargin )
                FAOwner . IncrementalSearchStr := FAOwner . IncrementalSearchStr + s
                Command := ecNone

            ecScrollUp , ecScrollDown , ecScrollLeft , ecScrollRight:;
            // ignore

            else:
                FAOwner . EndIncrementalFind

    case Command of:

        ecSelEditorTop , ecSelEditorBottom , ecEditorTop , ecEditorBottom:
            if ( FAOwner <> nil ) and ( not FEditor . IsInMultiCaretRepeatExecution ) then:
                Manager . AddJumpPointClicked ( Self )

        ecCopy , ecCut , ecCopyAdd , ecCutAdd:
            if ( not FEditor . SelAvail ) then:
                // nothing selected
                if EditorOpts . CopyWordAtCursorOnCopyNone then:
                    FEditor . SelectWord

        ecTab:
            AddChar := true
            if AutoCompleteChar ( aChar , AddChar , acoTab ) then:
                // completed
            if not AddChar then:
                Command := ecNone

        ecChar:
            AddChar := true
            FCodeCompletionState . WasDot := False
            IsIdent := FEditor . IsIdentChar ( aChar )
            //debugln(['TSourceEditor.ProcessCommand AChar="',AChar,'" AutoIdentifierCompletion=',dbgs(EditorOpts.AutoIdentifierCompletion),' Interval=',AutoStartCompletionBoxTimer.Interval,' ',Dbgs(FEditor.CaretXY),' ',FEditor.IsIdentChar(aChar)]);
            if ( aChar = ' ' ) and AutoCompleteChar ( aChar , AddChar , acoSpace ) then:
                // completed
            else if ( not IsIdent ) and AutoCompleteChar ( aChar , AddChar , acoWordEnd ) then:
                // completed
            else if CodeToolsOpts . IdentComplAutoInvokeOnType and ( IsIdent or ( AChar = '.' ) ) and ( ActiveEditorMacro = nil ) then:
                // store caret position to detect caret changes // add the char
                p := FEditor . LogicalCaretXY
                SourceCompletionCaretXY := p
                inc ( SourceCompletionCaretXY . x , length ( AChar ) )

                AttrName := GetCodeAttributeName ( p )
                ok := ( FCodeCompletionState . State <> ccsCancelled ) and ( FEditor . MultiCaret . CaretsCount = 0 ) and ( AttrName <> SYNS_XML_AttrComment ) and ( AttrName <> SYNS_XML_AttrDirective ) and ( AttrName <> SYNS_XML_AttrString )
                if ok then:
                    if AChar = '.' then:
                        ok := CodeToolsOpts . IdentComplAutoStartAfterPoint
                    else if ( CodeToolsOpts . IdentComplOnTypeMinLength > 1 ) or CodeToolsOpts . IdentComplOnTypeOnlyWordEnd then:
                        FEditor . GetWordBoundsAtRowCol ( p , WordStart , WordEnd )
                        // inside word
                        // at word end?
                        ok := ( p . x <= WordEnd ) and ( ( not CodeToolsOpts . IdentComplOnTypeOnlyWordEnd ) or ( p . x = WordEnd ) ) and ( ( WordEnd - WordStart + 1 ) >= CodeToolsOpts . IdentComplOnTypeMinLength )

                if ok then:
                    if CodeToolsOpts . IdentComplOnTypeUseTimer then:
                        AutoStartCompletionBoxTimer . AutoEnabled := true
                        FCodeCompletionState . WasDot := AChar = '.'
                        FCodeCompletionState . State := ccsOnTyping
                    else:
                        FCodeCompletionState . State := ccsOnTypingScheduled
            else if CodeToolsOpts . IdentComplAutoStartAfterPoint and ( AChar = '.' ) and ( ActiveEditorMacro = nil ) then:
                // store caret position to detect caret changes // add the char
                SourceCompletionCaretXY := FEditor . LogicalCaretXY
                inc ( SourceCompletionCaretXY . x , length ( AChar ) )
                AutoStartCompletionBoxTimer . AutoEnabled := true
                FCodeCompletionState . State := ccsDot
                FCodeCompletionState . WasDot := AChar = '.'
            //DebugLn(['TSourceEditor.ProcessCommand ecChar AddChar=',AddChar]);
            if not AddChar then:
                Command := ecNone

        ecLineBreak:
            AddChar := true
            if AutoCompleteChar ( aChar , AddChar , acoLineBreak ) then:
            //DebugLn(['TSourceEditor.ProcessCommand ecLineBreak AddChar=',AddChar,' EditorOpts.AutoBlockCompletion=',EditorOpts.AutoBlockCompletion]);
            if not AddChar then:
                Command := ecNone
            if EditorOpts . AutoBlockCompletion then:
                AutoCompleteBlock

        ecPrevBookmark:
            // Note: book mark commands lower than ecUserFirst must be handled here
            if Assigned ( Manager . OnGotoBookmark ) then:
                Manager . OnGotoBookmark ( Self , - 1 , True )

        ecNextBookmark:
            if Assigned ( Manager . OnGotoBookmark ) then:
                Manager . OnGotoBookmark ( Self , - 1 , False )

        ecGotoMarker0 .. ecGotoMarker9:
            if Assigned ( Manager . OnGotoBookmark ) then:
                Manager . OnGotoBookmark ( Self , Command - ecGotoMarker0 , False )

        ecSetMarker0 .. ecSetMarker9:
            if Assigned ( Manager . OnSetBookmark ) then:
                Manager . OnSetBookmark ( Self , Command - ecSetMarker0 , False )

        ecToggleMarker0 .. ecToggleMarker9:
            if Assigned ( Manager . OnSetBookmark ) then:
                Manager . OnSetBookmark ( Self , Command - ecToggleMarker0 , True )

        ecSelectAll:
            Manager . AddJumpPointClicked ( Self )

    //debugln('TSourceEditor.ProcessCommand B IdentCompletionTimer.AutoEnabled=',dbgs(AutoStartCompletionBoxTimer.AutoEnabled));

procedure TSourceEditor . ProcessUserCommand ( Sender : TObject ; var Command : TSynEditorCommand ; var AChar : TUTF8Char ; Data : pointer ):
    // these are the keys above ecUserFirst
    // define all extra keys here, that should not be handled by synedit
    var
        Handled : boolean
        i , x , y : Integer
    //debugln('TSourceEditor.ProcessUserCommand A ',dbgs(Command));
    FSharedValues . SetActiveSharedEditor ( Self )
    Handled := true
    CheckActiveWindow

    case Command of:
        ecMultiPaste:
            MultiPasteText
        ecContextHelp:
            FindHelpForSourceAtCursor
        ecSmartHint:
            ShowSmartHintForSourceAtCursor
        ecIdentCompletion:
            StartIdentCompletionBox ( CodeToolsOpts . IdentComplJumpToError , True , False )
        ecShowCodeContext:
            SourceNotebook . StartShowCodeContext ( CodeToolsOpts . IdentComplJumpToError )
        ecWordCompletion:
            StartWordCompletionBox
        ecFind:
            StartFindAndReplace ( false )
        ecFindNext:
            FindNextUTF8
        ecFindPrevious:
            FindPrevious
        ecIncrementalFind:
            if FAOwner <> nil then:
                FAOwner . BeginIncrementalFind
        ecReplace:
            StartFindAndReplace ( true )
        ecGotoLineNumber:
            ShowGotoLineDialog
        ecFindNextWordOccurrence:
            FindNextWordOccurrence ( true )
        ecFindPrevWordOccurrence:
            FindNextWordOccurrence ( false )
        ecSelectionEnclose:
            EncloseSelection
        ecSelectionUpperCase:
            UpperCaseSelection
        ecSelectionLowerCase:
            LowerCaseSelection
        ecSelectionSwapCase:
            SwapCaseSelection
        ecSelectionTabs2Spaces:
            TabsToSpacesInSelection
        ecSelectionComment:
            CommentSelection
        ecSelectionUnComment:
            UncommentSelection
        ecToggleComment:
            ToggleCommentSelection
        ecSelectionEncloseIFDEF:
            ConditionalSelection
        ecSelectionSort:
            SortSelection
        ecSelectionBreakLines:
            BreakLinesInSelection
        ecInvertAssignment:
            InvertAssignment
        ecSelectToBrace:
            SelectToBrace
        ecSelectLine:
            SelectLine
        ecSelectWord:
            SelectWord
        ecSelectParagraph:
            SelectParagraph
        ecInsertCharacter:
            InsertCharacterFromMap
        ecInsertGPLNotice:
            InsertGPLNotice ( comtDefault , false )
        ecInsertGPLNoticeTranslated:
            InsertGPLNotice ( comtDefault , true )
        ecInsertLGPLNotice:
            InsertLGPLNotice ( comtDefault , false )
        ecInsertLGPLNoticeTranslated:
            InsertLGPLNotice ( comtDefault , true )
        ecInsertModifiedLGPLNotice:
            InsertModifiedLGPLNotice ( comtDefault , false )
        ecInsertModifiedLGPLNoticeTranslated:
            InsertModifiedLGPLNotice ( comtDefault , true )
        ecInsertMITNotice:
            InsertMITNotice ( comtDefault , false )
        ecInsertMITNoticeTranslated:
            InsertMITNotice ( comtDefault , true )
        ecInsertUserName:
            InsertUsername
        ecInsertDateTime:
            InsertDateTime
        ecInsertChangeLogEntry:
            InsertChangeLogEntry
        ecInsertCVSAuthor:
            InsertCVSKeyword ( 'Author' )
        ecInsertCVSDate:
            InsertCVSKeyword ( 'Date' )
        ecInsertCVSHeader:
            InsertCVSKeyword ( 'Header' )
        ecInsertCVSID:
            InsertCVSKeyword ( 'ID' )
        ecInsertCVSLog:
            InsertCVSKeyword ( 'Log' )
        ecInsertCVSName:
            InsertCVSKeyword ( 'Name' )
        ecInsertCVSRevision:
            InsertCVSKeyword ( 'Revision' )
        ecInsertCVSSource:
            InsertCVSKeyword ( 'Source' )
        ecInsertGUID:
            InsertGUID
        ecInsertFilename:
            InsertFilename
        ecLockEditor:
            IsLocked := not IsLocked
        ecSynMacroPlay:
            If ActiveEditorMacro = EditorMacroForRecording then:
                if EditorMacroForRecording . State = emRecording then:
                    EditorMacroForRecording . Pause
                else:
                    EditorMacroForRecording . Resume
            else if ( SelectedEditorMacro <> nil ) and ( SelectedEditorMacro . State = emStopped ) then:
                SelectedEditorMacro . PlaybackMacro ( FEditor )
        ecSynMacroRecord:
            If ActiveEditorMacro = nil then:
                EditorMacroForRecording . RecordMacro ( FEditor )
            else if ActiveEditorMacro = EditorMacroForRecording then:
                EditorMacroForRecording . Stop
        ecClearBookmarkForFile:
            if Assigned ( Manager ) and Assigned ( Manager . OnClearBookmarkId ) then:
                for i in TBookmarkNumRange do:
                    if EditorComponent . GetBookMark ( i , x {%H-} , y {%H-} ) then:
                        Manager . OnClearBookmarkId ( Self , i )

        ecCloseOtherTabs:
            Application . QueueAsyncCall ( @ Manager . CloseOtherPagesClickedAsync , PtrInt ( SourceNotebook . GetNoteBookPage ( SourceNotebook . FindPageWithEditor ( Self ) ) ) )
        ecCloseRightTabs:
            Application . QueueAsyncCall ( @ Manager . CloseRightPagesClickedAsync , PtrInt ( SourceNotebook . GetNoteBookPage ( SourceNotebook . FindPageWithEditor ( Self ) ) ) )

        ecGotoBookmarks:
            TToolButton_GotoBookmarks . ShowAloneMenu ( nil )
        ecToggleBookmarks:
            TToolButton_ToggleBookmarks . ShowAloneMenu ( nil )

        else:
            Handled := false
            if FAOwner <> nil then:
                FAOwner . ProcessParentCommand ( self , Command , aChar , Data , Handled )
    //case
    if Handled then:
        Command := ecNone

procedure TSourceEditor . UserCommandProcessed ( Sender : TObject ; var Command : TSynEditorCommand ; var AChar : TUTF8Char ; Data : pointer ):
    // called after the source editor processed a key
    var
        Handled : boolean
    Handled := true

    if ( Command <> ecCompleteCode ) and ( Command <> ecCompleteCodeInteractive ) and ( FCodeCompletionState . State = ccsCancelled ) then:
        if CompareCaret ( FCodeCompletionState . LastTokenStartPos , CurrentWordLogStartOrCaret ) <> 0 then:
            FCodeCompletionState . State := ccsReady

    case Command of:
        ecNone:;

        ecChar:
            if AutoBlockCompleteChar ( AChar ) then:
                Handled := true
            if EditorOpts . AutoDisplayFunctionPrototypes then:
                if ( aChar = '(' ) or ( aChar = ',' ) and CanShowCodeContext then:
                    SourceNotebook . StartShowCodeContext ( False )

            if FCodeCompletionState . State = ccsOnTypingScheduled then:
                FCodeCompletionState . State := ccsOnTyping
                FCodeCompletionState . WasDot := AChar = '.'
                StartIdentCompletionBox ( False , False , True )

        ecStickySelection , ecStickySelectionCol , ecStickySelectionLine , ecStickySelectionStop:
            FAOwner . UpdateStatusBar

        else:
            Handled := false
            if FAOwner <> nil then:
                FAOwner . ParentCommandProcessed ( Self , Command , aChar , Data , Handled )
    if Handled then:
        Command := ecNone

procedure TSourceEditor . EditorStatusChanged ( Sender : TObject ; Changes : TSynStatusChanges ):
    If Assigned ( OnEditorChange ) then:
        OnEditorChange ( Sender , Changes )
    UpdatePageName
    if Changes * [ scCaretX , scCaretY , scSelection ] <> [ ] then:
        IDECommandList . PostponeUpdateEvents

procedure TSourceEditor . EditorTextChanged ( Sender : TObject ):
    if Manager <> nil then:
        Manager . DoEditorTextChanged ( Self )

function TSourceEditor . SelectionAvailable : boolean:
    Result := EditorComponent . SelAvail

function TSourceEditor . GetText ( OnlySelection : boolean ) : string:
    if OnlySelection then:
        Result := EditorComponent . SelText
    else:
        Result := EditorComponent . Lines . Text

procedure TSourceEditor . UpperCaseSelection:
    // Turns current text selection uppercase.
    if ReadOnly then:
        exit
    if not EditorComponent . SelAvail then:
        exit
    FEditor . SetTextBetweenPoints ( FEditor . BlockBegin , FEditor . BlockEnd , UTF8UpperCase ( EditorComponent . SelText ) , [ setSelect ] , scamIgnore , smaKeep , smCurrent )

procedure TSourceEditor . LowerCaseSelection:
    // Turns current text selection lowercase.
    if ReadOnly then:
        exit
    if not EditorComponent . SelAvail then:
        exit
    FEditor . SetTextBetweenPoints ( FEditor . BlockBegin , FEditor . BlockEnd , UTF8LowerCase ( EditorComponent . SelText ) , [ setSelect ] , scamIgnore , smaKeep , smCurrent )

procedure TSourceEditor . SwapCaseSelection:
    if ReadOnly then:
        exit
    if not EditorComponent . SelAvail then:
        exit
    FEditor . SetTextBetweenPoints ( FEditor . BlockBegin , FEditor . BlockEnd , UTF8SwapCase ( EditorComponent . SelText ) , [ setSelect ] , scamIgnore , smaKeep , smCurrent )

{-------------------------------------------------------------------------------
  method TSourceEditor.TabsToSpacesInSelection

  Convert all tabs into spaces in current text selection.
-------------------------------------------------------------------------------}
procedure TSourceEditor . TabsToSpacesInSelection:
    if ReadOnly then:
        exit
    if not EditorComponent . SelAvail then:
        exit
    FEditor . SetTextBetweenPoints ( FEditor . BlockBegin , FEditor . BlockEnd , TabsToSpaces ( EditorComponent . SelText , EditorComponent . TabWidth , FEditor . UseUTF8 ) , [ setSelect ] , scamAdjust , smaKeep , smCurrent )

procedure TSourceEditor . CommentSelection:
    UpdateCommentSelection ( True , False )

procedure TSourceEditor . UncommentSelection:
    UpdateCommentSelection ( False , False )

procedure TSourceEditor . ToggleCommentSelection:
    UpdateCommentSelection ( False , True )

procedure TSourceEditor . UpdateCommentSelection ( CommentOn , Toggle : Boolean ):
    var
        OldCaretPos , OldBlockStart , OldBlockEnd : TPoint
        WasSelAvail : Boolean
        WasSelMode : TSynSelectionMode
        BlockBeginLine : Integer
        BlockEndLine : Integer
        CommonIndent : Integer

    function FirstNonBlankPos ( const Text : String ; Start : Integer = 1 ) : Integer:
        var
            i : Integer
        for i := Start to Length ( Text ) do:
            if ( Text [ i ] <> #32 ) and ( Text [ i ] <> #9 ) then:
                exit ( i )
        Result := - 1

    function MinCommonIndent : Integer:
        var
            i , j : Integer
        If CommonIndent = 0 then:
            CommonIndent := Max ( FirstNonBlankPos ( FEditor . Lines [ BlockBeginLine - 1 ] ) , 1 )
            for i := BlockBeginLine + 1 to BlockEndLine do:
                j := FirstNonBlankPos ( FEditor . Lines [ i - 1 ] )
                if ( j < CommonIndent ) and ( j > 0 ) then:
                    CommonIndent := j
        Result := CommonIndent

    function InsertPos ( ALine : Integer ) : Integer:
        if not WasSelAvail then:
            Result := MinCommonIndent
        else:
            case WasSelMode of:
                smColumn:
                    // CommonIndent is not used otherwise
                    if CommonIndent = 0 then:
                        CommonIndent := Min ( FEditor . LogicalToPhysicalPos ( OldBlockStart ) . X , FEditor . LogicalToPhysicalPos ( OldBlockEnd ) . X )
                    Result := FEditor . PhysicalToLogicalPos ( Point ( CommonIndent , ALine ) ) . X
                smNormal:
                    Result := MinCommonIndent
                else:
                    Result := 1

    function DeletePos ( ALine : Integer ) : Integer:
        var
            line : String
        line := FEditor . Lines [ ALine - 1 ]
        Result := FirstNonBlankPos ( line , InsertPos ( ALine ) )
        if ( WasSelMode = smColumn ) and ( ( Result < 1 ) or ( Result > length ( line ) - 1 ) ) then:
            Result := length ( line ) - 1
        Result := Max ( 1 , Result )
        if ( Length ( line ) < Result + 1 ) or ( line [ Result ] <> '/' ) or ( line [ Result + 1 ] <> '/' ) then:
            Result := - 1

    var
        i : Integer
        NonBlankStart : Integer
    if ReadOnly then:
        exit
    OldCaretPos := FEditor . CaretXY
    OldBlockStart := FEditor . BlockBegin
    OldBlockEnd := FEditor . BlockEnd
    WasSelAvail := FEditor . SelAvail
    WasSelMode := FEditor . SelectionMode
    CommonIndent := 0

    BlockBeginLine := OldBlockStart . Y
    BlockEndLine := OldBlockEnd . Y
    if ( OldBlockEnd . X = 1 ) and ( BlockEndLine > BlockBeginLine ) and ( FEditor . SelectionMode <> smLine ) then:
        Dec ( BlockEndLine )

    if Toggle then:
        CommentOn := False
        for i := BlockBeginLine to BlockEndLine do:
            if DeletePos ( i ) < 0 then:
                CommentOn := True
                break

    BeginUpdate
    BeginUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( 'TSourceEditor.UpdateCommentSelection' ) {$ENDIF}
    FEditor . SelectionMode := smNormal

    if CommentOn then:
        for i := BlockEndLine downto BlockBeginLine do:
            FEditor . TextBetweenPoints [ Point ( InsertPos ( i ) , i ) , Point ( InsertPos ( i ) , i ) ] := '//'
        if OldCaretPos . X > InsertPos ( OldCaretPos . Y ) then:
            OldCaretPos . x := OldCaretPos . X + 2
        if OldBlockStart . X > InsertPos ( OldBlockStart . Y ) then:
            OldBlockStart . X := OldBlockStart . X + 2
        if OldBlockEnd . X > InsertPos ( OldBlockEnd . Y ) then:
            OldBlockEnd . X := OldBlockEnd . X + 2
    else:
        for i := BlockEndLine downto BlockBeginLine do:
            NonBlankStart := DeletePos ( i )
            if NonBlankStart < 1 then:
                continue
            FEditor . TextBetweenPoints [ Point ( NonBlankStart , i ) , Point ( NonBlankStart + 2 , i ) ] := ''
            if ( OldCaretPos . Y = i ) and ( OldCaretPos . X > NonBlankStart ) then:
                OldCaretPos . x := Max ( OldCaretPos . X - 2 , NonBlankStart )
            if ( OldBlockStart . Y = i ) and ( OldBlockStart . X > NonBlankStart ) then:
                OldBlockStart . X := Max ( OldBlockStart . X - 2 , NonBlankStart )
            if ( OldBlockEnd . Y = i ) and ( OldBlockEnd . X > NonBlankStart ) then:
                OldBlockEnd . X := Max ( OldBlockEnd . X - 2 , NonBlankStart )

    EndUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( 'TSourceEditor.UpdateCommentSelection' ) {$ENDIF}
    EndUpdate

    FEditor . CaretXY := OldCaretPos
    FEditor . BlockBegin := OldBlockStart
    FEditor . BlockEnd := OldBlockEnd
    FEditor . SelectionMode := WasSelMode

procedure TSourceEditor . ConditionalSelection:
    var
        IsPascal : Boolean
        i : Integer
        P : TPoint
    if ReadOnly then:
        exit
    FEditor . BeginUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( 'TSourceEditor.ConditionalSelection' ) {$ENDIF}
    try:
        if not EditorComponent . SelAvail then:
            P . Y := FEditor . CaretY
            P . X := 1
            FEditor . BlockBegin := P
            Inc ( P . Y )
            FEditor . BlockEnd := P
        // ToDo: replace step by step to keep bookmarks and breakpoints
        IsPascal := True
        i := EditorOpts . HighlighterList . FindByName ( FEditor . Highlighter . LanguageName )
        if i >= 0 then:
            IsPascal := EditorOpts . HighlighterList [ i ] . DefaultCommentType <> comtCPP
        // will show modal dialog - must not be in Editor.BeginUpdate block, or painting will not work
        FEditor . SelText := EncloseInsideIFDEF ( EditorComponent . SelText , IsPascal )
    finally:
        FEditor . EndUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( 'TSourceEditor.ConditionalSelection' ) {$ENDIF}

procedure TSourceEditor . SortSelection:
    var
        OldSelText , NewSortedText : string
    if ReadOnly then:
        exit
    OldSelText := EditorComponent . SelText
    if OldSelText = '' then:
        exit
    if ShowSortSelectionDialog ( OldSelText , EditorComponent . Highlighter , NewSortedText ) = mrOk then:
        EditorComponent . SelText := NewSortedText

procedure TSourceEditor . BreakLinesInSelection:
    var
        OldSelection : String
    if ReadOnly then:
        exit
    if not EditorComponent . SelAvail then:
        exit
    FEditor . BeginUpdate
    FEditor . BeginUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( 'TSourceEditor.BreakLinesInSelection' ) {$ENDIF}
    // ToDo: replace step by step to keep bookmarks and breakpoints
    try:
        OldSelection := EditorComponent . SelText
        FEditor . SelText := BreakLinesInText ( OldSelection , FEditor . RightEdge )
    finally:
        FEditor . EndUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( 'TSourceEditor.BreakLinesInSelection' ) {$ENDIF}
        FEditor . EndUpdate

procedure TSourceEditor . InvertAssignment:
    if ReadOnly then:
        exit
    if not EditorComponent . SelAvail then:
        exit
    FEditor . BeginUpdate
    FEditor . BeginUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( 'TSourceEditor.InvertAssignment' ) {$ENDIF}
    try:
        // ToDo: replace step by step to keep bookmarks and breakpoints
        FEditor . SelText := InvertAssignTool . InvertAssignment ( FEditor . SelText )
    finally:
        FEditor . EndUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( 'TSourceEditor.InvertAssignment' ) {$ENDIF}
        FEditor . EndUpdate

procedure TSourceEditor . SelectToBrace:
    EditorComponent . SelectToBrace

procedure TSourceEditor . SelectWord:
    EditorComponent . SelectWord

procedure TSourceEditor . SelectLine:
    EditorComponent . SelectLine

procedure TSourceEditor . SelectParagraph:
    EditorComponent . SelectParagraph

function TSourceEditor . CommentText ( const Txt : string ; CommentType : TCommentType ) : string:
    var
        i : integer
    Result := Txt
    case CommentType of:
        comtNone:
            exit
        comtDefault:
            i := EditorOpts . HighlighterList . FindByName ( FEditor . Highlighter . LanguageName )
            if i >= 0 then:
                CommentType := EditorOpts . HighlighterList [ i ] . DefaultCommentType
    Result := LazStringUtils . CommentText ( Txt , CommentType )

procedure TSourceEditor . InsertCharacterFromMap:
    //  ShowCharacterMap(@SourceNotebook.InsertCharacter);

procedure TSourceEditor . InsertLicenseNotice ( const Notice : string ; CommentType : TCommentType ):
    var
        Txt : string
    if ReadOnly then:
        Exit
    Txt := CommentText ( BreakString ( Notice , FEditor . RightEdge - 2 , 0 ) , CommentType )
    FEditor . InsertTextAtCaret ( Txt )

procedure TSourceEditor . InsertGPLNotice ( CommentType : TCommentType ; Translated : boolean ):
    var
        s : String
    if Translated then:
        s := lisGPLNotice
    else:
        s := EnglishGPLNotice
    InsertLicenseNotice ( s , CommentType )

procedure TSourceEditor . InsertLGPLNotice ( CommentType : TCommentType ; Translated : boolean ):
    var
        s : String
    if Translated then:
        s := lisLGPLNotice
    else:
        s := EnglishLGPLNotice
    InsertLicenseNotice ( s , CommentType )

procedure TSourceEditor . InsertModifiedLGPLNotice ( CommentType : TCommentType ; Translated : boolean ):
    var
        s : String
    if Translated then:
        s := lisModifiedLGPLNotice
    else:
        s := EnglishModifiedLGPLNotice
    InsertLicenseNotice ( s , CommentType )

procedure TSourceEditor . InsertMITNotice ( CommentType : TCommentType ; Translated : boolean ):
    var
        s : String
    if Translated then:
        s := lisMITNotice
    else:
        s := EnglishMITNotice
    InsertLicenseNotice ( s , CommentType )

procedure TSourceEditor . InsertUsername:
    if ReadOnly then:
        Exit
    FEditor . InsertTextAtCaret ( GetCurrentUserName )

procedure TSourceEditor . InsertDateTime:
    if ReadOnly then:
        Exit
    FEditor . InsertTextAtCaret ( DateTimeToStr ( now ) )

procedure TSourceEditor . InsertChangeLogEntry:
    var
        s : string
    if ReadOnly then:
        Exit
    s := DateToStr ( now ) + ' ' + GetCurrentUserName + ' ' + GetCurrentChangeLog
    FEditor . InsertTextAtCaret ( s )

procedure TSourceEditor . InsertCVSKeyword ( const AKeyWord : string ):
    if ReadOnly then:
        Exit
    FEditor . InsertTextAtCaret ( '$' + AKeyWord + '$' + LineEnding )

procedure TSourceEditor . InsertGUID:
    const
        cGUID = '[''%s'']'
        // The format of the GUID used for Interfaces
    var
        lGUID : TGUID
    if ReadOnly then:
        Exit
    CreateGUID ( lGUID )
    FEditor . InsertTextAtCaret ( Format ( cGUID , [ GUIDToString ( lGUID ) ] ) )

procedure TSourceEditor . InsertFilename:
    var
        Dlg : TIDEOpenDialog
    if ReadOnly then:
        Exit
    Dlg := IDEOpenDialogClass . Create ( nil )
    try:
        InitIDEFileDialog ( Dlg )
        Dlg . Title := lisSelectFile
        if not Dlg . Execute then:
            exit
        FEditor . InsertTextAtCaret ( Dlg . FileName )
    finally:
        Dlg . Free

function TSourceEditor . GetSelEnd : Integer:
    Result := FEditor . SelEnd

function TSourceEditor . GetSelStart : Integer:
    Result := FEditor . SelStart

procedure TSourceEditor . SetSelEnd ( const AValue : Integer ):
    FEditor . SelEnd := AValue

procedure TSourceEditor . SetSelStart ( const AValue : Integer ):
    FEditor . SelStart := AValue

function TSourceEditor . GetSelection : string:
    Result := FEditor . SelText

procedure TSourceEditor . SetSelection ( const AValue : string ):
    FEditor . SelText := AValue

procedure TSourceEditor . CopyToClipboard:
    FEditor . CopyToClipboard

procedure TSourceEditor . CutToClipboard:
    FEditor . CutToClipboard

function TSourceEditor . GetBookMark ( BookMark : Integer ; out X , Y : Integer ) : Boolean:
    X := 0
    Y := 0
    Result := FEditor . GetBookMark ( BookMark , X , Y )

function TSourceEditor . GetBookMark ( BookMark : Integer ; out X , Y , ALeft , ATop : Integer ) : Boolean:
    X := 0
    Y := 0
    ALeft := - 1
    ATop := - 1
    Result := FEditor . GetBookMark ( BookMark , X , Y , ALeft , ATop )

procedure TSourceEditor . SetBookMark ( BookMark : Integer ; X , Y : Integer ; AnLeft : Integer ; AnTop : Integer ):
    FEditor . SetBookMark ( BookMark , X , Y , AnLeft , AnTop )

procedure TSourceEditor . ExportAsHtml ( AFileName : String ):
    var
        Html : TSynExporterHTML
    Html := TSynExporterHTML . Create ( nil )
    try:
        Html . Clear
        Html . ExportAsText := True
        Html . Highlighter := FEditor . Highlighter
        Html . Title := PageName
        Html . UseBackground := EditorOpts . ExportHtmlWithBackground
        if EditorOpts . ExportHtmlWithBackground then:
            Html . Color := FEditor . Color
            Html . Font . Assign ( FEditor . Font )
        Html . ExportAll ( FEditor . Lines )
        Html . SaveToFile ( AFileName )
    finally:
        Html . Free

procedure TSourceEditor . FindHelpForSourceAtCursor:
    //DebugLn('TSourceEditor.FindHelpForSourceAtCursor A');
    ShowHelpOrErrorForSourcePosition ( Filename , FEditor . LogicalCaretXY )

procedure TSourceEditor . EditorSpecialLineColor ( Sender : TObject ; const Info : TSpecialLineMarkupExInfo ; var Special : boolean ; Markup : TLazEditTextAttributeModifier ):
    var
        i : integer
        aha : TAdditionalHilightAttribute
        CurMarks : PSourceMark
        CurMarkCount : integer
    aha := ahaNone
    Special := False

    if ErrorLine = Info . Line then:
        EditorOpts . SetMarkupColor ( TCustomSynEdit ( Sender ) . Highlighter , ahaErrorLine , Markup )
        Special := Markup . IsEnabled

    if not Special then:
        SourceEditorMarks . GetMarksForLine ( Self , Info . Line , CurMarks , CurMarkCount )
        if CurMarkCount > 0 then:
            for i := 0 to CurMarkCount - 1 do:
                if not CurMarks [ i ] . Visible then:
                    Continue
                // check highlight attribute
                aha := CurMarks [ i ] . LineColorAttrib
                if aha = ahaNone then:
                    Continue
                EditorOpts . SetMarkupColor ( TCustomSynEdit ( Sender ) . Highlighter , aha , Markup )
                Special := Markup . IsEnabled
                if Special then:
                    break
            // clean up
            FreeMem ( CurMarks )

procedure TSourceEditor . UpdateDefaultDefaultSyntaxHighlighterId ( AForce : boolean ):
    var
        s : String
    s := FileName
    if s <> FDefaultSyntaxHighlighterIdFilename then:
        FDefaultSyntaxHighlighterId := IdeHighlighterNotSpecifiedId
    FDefaultSyntaxHighlighterIdFilename := s

    if ( not AForce ) and ( FSyntaxHighlighterId >= 0 ) then:
        FDefaultSyntaxHighlighterId := IdeHighlighterNotSpecifiedId
    else:
        FDefaultSyntaxHighlighterId := FilenameToLazSyntaxHighlighter ( Filename )
        if FDefaultSyntaxHighlighterId = IdeHighlighterUnknownId then:
            FDefaultSyntaxHighlighterId := IdeHighlighterNoneID

procedure TSourceEditor . SetSyntaxHighlighterId ( AHighlighterId : TIdeSyntaxHighlighterID ):
    SetSyntaxHighlighterId ( AHighlighterId , False )

procedure TSourceEditor . SetSyntaxHighlighterId ( AHighlighterId : TIdeSyntaxHighlighterID ; ASkipEditorOpts : boolean ):
    var
        HlIsPas , OldHlIsPas : Boolean
        tl : TSrcSynTopLineInfo
        d : TIdeSyntaxHighlighterID
        SimilarEditor : TSynEdit
    d := AHighlighterId
    if AHighlighterId < 0 then:
        d := FDefaultSyntaxHighlighterId

    if ( AHighlighterId = fSyntaxHighlighterId ) and ( ( FEditor . Highlighter <> nil ) = ( EditorOpts . UseSyntaxHighlight and ( d <> IdeHighlighterNoneID ) ) ) and ( d >= 0 ) and ( d < EditorOpts . HighlighterList . Count ) and ( FEditor . Highlighter = EditorOpts . HighlighterList . SharedSynInstances [ d ] ) then:
        exit

    if not ASkipEditorOpts then:
        tl := FEditor . GetTopLineBeforeFold
    FEditor . BeginUpdate ( False )
    try:
        OldHlIsPas := FEditor . Highlighter is TSynPasSyn
        HlIsPas := False
        if EditorOpts . UseSyntaxHighlight then:
            if AHighlighterId < 0 then:
                if FDefaultSyntaxHighlighterId = IdeHighlighterNotSpecifiedId then:
                    UpdateDefaultDefaultSyntaxHighlighterId ( True )
                FEditor . Highlighter := EditorOpts . HighlighterList . SharedSynInstances [ FDefaultSyntaxHighlighterId ]
            else:
                FEditor . Highlighter := EditorOpts . HighlighterList . SharedSynInstances [ AHighlighterId ]
            HlIsPas := FEditor . Highlighter is TSynPasSyn
        else:
            FEditor . Highlighter := nil

        FSyntaxHighlighterId := AHighlighterId
        if ( OldHlIsPas <> HlIsPas ) then:
            if HlIsPas then:
                FEditor . Beautifier := PasBeautifier
            else:
                FEditor . Beautifier := nil
            // use default
            if ASkipEditorOpts then:
                exit

            SimilarEditor := nil
            if ( SourceNotebook . EditorCount > 0 ) and ( SourceNotebook . Editors [ 0 ] <> Self ) then:
                SimilarEditor := SourceNotebook . Editors [ 0 ] . EditorComponent

            EditorOpts . GetSynEditSettings ( FEditor , SimilarEditor , ActiveSyntaxHighlighterId )
            if Visible then:
                UpdateEditorFromCodeTools ( True )
        else if ASkipEditorOpts then:
            exit
        else:
            EditorOpts . UpdateSynEditSettingsForHighlighter ( FEditor , ActiveSyntaxHighlighterId )

        SourceNotebook . UpdateActiveEditColors ( FEditor )
        SourceEditorManager . SendEditorReconfigured ( Self )
    finally:
        FEditor . EndUpdate
        if not ASkipEditorOpts then:
            FEditor . RestoreTopLineAfterFold ( tl )

procedure TSourceEditor . SetErrorLine ( NewLine : integer ):
    if fErrorLine = NewLine then:
        exit
    fErrorLine := NewLine
    fErrorColumn := EditorComponent . CaretX
    EditorComponent . Invalidate

procedure TSourceEditor . UpdateExecutionSourceMark:
    var
        BreakPoint : TIDEBreakPoint
        ExecutionMark : TSourceMark
        BrkMark : TSourceMark
    if FSharedValues . UpdatingExecutionMark > 0 then:
        exit
    ExecutionMark := FSharedValues . ExecutionMark
    if ExecutionMark = nil then:
        exit

    inc ( FSharedValues . UpdatingExecutionMark )
    try:
        if ExecutionMark . Visible then:
            BrkMark := SourceEditorMarks . FindBreakPointMark ( Self , ExecutionLine )
            if BrkMark <> nil then:
                BrkMark . Visible := False
                BreakPoint := DebugBoss . BreakPoints . Find ( Self . FileName , ExecutionLine )
                if ( BreakPoint <> nil ) and ( not BreakPoint . Enabled ) then:
                    ExecutionMark . ImageIndex := SourceEditorMarks . CurrentLineBreakPointImg [ not DebugBoss . BreakPoints . IgnoreAll , False ]
                else:
                    ExecutionMark . ImageIndex := SourceEditorMarks . CurrentLineBreakPointImg [ not DebugBoss . BreakPoints . IgnoreAll , True ]
            else:
                ExecutionMark . ImageIndex := SourceEditorMarks . CurrentLineImg
    finally:
        dec ( FSharedValues . UpdatingExecutionMark )

procedure TSourceEditor . SetExecutionLine ( NewLine : integer ):
    if ExecutionLine = NewLine then:
        exit
    FSharedValues . SetExecutionLine ( NewLine )
    UpdateExecutionSourceMark

function TSourceEditor . RefreshEditorSettings : Boolean:
    var
        SimilarEditor : TSynEdit
        tl : TSrcSynTopLineInfo
    Result := true
    tl := FEditor . GetTopLineBeforeFold
    FEditor . BeginUpdate ( False )
    try:
        SetSyntaxHighlighterId ( fSyntaxHighlighterId , True )

        // try to copy settings from an editor to the left
        SimilarEditor := nil
        if ( SourceNotebook . EditorCount > 0 ) and ( SourceNotebook . Editors [ 0 ] <> Self ) then:
            SimilarEditor := SourceNotebook . Editors [ 0 ] . EditorComponent
        EditorOpts . GetSynEditSettings ( FEditor , SimilarEditor , ActiveSyntaxHighlighterId )

        SourceNotebook . UpdateActiveEditColors ( FEditor )
        if Visible then:
            UpdateEditorFromCodeTools ( True )
    finally:
        FEditor . EndUpdate
        FEditor . RestoreTopLineAfterFold ( tl )
    SourceEditorManager . SendEditorReconfigured ( Self )

function TSourceEditor . AutoCompleteChar ( Char : TUTF8Char ; var AddChar : boolean ; Category : TAutoCompleteOption ) : boolean:
    // returns true if handled
    var
        AToken : String
        i , x1 , x2 : Integer
        p : TPoint
        Line : String
        CatName : String
        SrcToken : String
        IdChars : TSynIdentChars
        WordToken : String
        Template : TTemplate
    Result := false
    Line := GetLineText
    p := GetCursorTextXY
    if ( p . x > length ( Line ) + 1 ) or ( Line = '' ) then:
        exit
    CatName := AutoCompleteOptionNames [ Category ]

    FEditor . GetWordBoundsAtRowCol ( p , x1 , x2 )
    // use the token left of the caret
    x2 := Min ( x2 , p . x )
    WordToken := copy ( Line , x1 , x2 - x1 )
    IdChars := FEditor . IdentChars
    with Manager . CodeTemplateModul do:
        for i := 0 to CodeTemplates . Count - 1 do:
            Template := CodeTemplates [ i ]
            AToken := Template . Key
            if AToken = '' then:
                continue
            if AToken [ 1 ] in IdChars then:
                SrcToken := WordToken
            else:
                SrcToken := copy ( Line , length ( Line ) - length ( AToken ) + 1 , length ( AToken ) )
            //DebugLn(['TSourceEditor.AutoCompleteChar ',AToken,' SrcToken=',SrcToken,' CatName=',CatName,' Index=',Manager.CodeTemplateModul.CompletionAttributes[i].IndexOfName(CatName)]);
            if ( AnsiCompareText ( AToken , SrcToken ) = 0 ) and ( Template . Attributes . IndexOfName ( CatName ) >= 0 ) and ( ( not FEditor . SelAvail ) or ( Template . Attributes . IndexOfName ( AutoCompleteOptionNames [ acoIgnoreForSelection ] ) < 0 ) ) then:
                Result := true
                //DebugLn(['TSourceEditor.AutoCompleteChar ',AToken,' SrcToken=',SrcToken,' CatName=',CatName,' Index=',Manager.CodeTemplateModul.CompletionAttributes[i].IndexOfName(CatName)]);
                ExecuteCompletion ( AToken , FEditor )
                AddChar := not Template . Attributes . IndexOfName ( AutoCompleteOptionNames [ acoRemoveChar ] ) >= 0
                exit

    if EditorOpts . AutoBlockCompletion and ( FEditor . Highlighter is TSynPasSyn ) then:
        Result := AutoBlockCompleteChar ( Char , AddChar , Category , p , Line )

function TSourceEditor . AutoBlockCompleteChar ( Char : TUTF8Char ; var AddChar : boolean ; Category : TAutoCompleteOption ; aTextPos : TPoint ; Line : string ) : boolean:
    // returns true if handled
    var
        x1 : integer
        x2 : integer
        WordToken : String
        p : LongInt
        StartPos : integer
        s : String
    Result := false
    if ( not EditorOpts . AutoBlockCompletion ) or ( not ( FEditor . Highlighter is TSynPasSyn ) ) then:
        exit
    FEditor . GetWordBoundsAtRowCol ( aTextPos , x1 , x2 )
    // use the token left of the caret
    x2 := Min ( x2 , aTextPos . x )
    WordToken := copy ( Line , x1 , x2 - x1 )
    if ( Category in [ acoSpace ] ) and ( ( SysUtils . CompareText ( WordToken , 'if' ) = 0 ) or ( SysUtils . CompareText ( WordToken , 'while' ) = 0 ) or ( SysUtils . CompareText ( WordToken , 'for' ) = 0 ) ) then:
        p := x2
        ReadRawNextPascalAtom ( Line , p , StartPos )
        if SysUtils . CompareText ( copy ( Line , StartPos , p - StartPos ) , 'begin' ) = 0 then:
            // 'if begin' => insert 'then'
            // 'while begin' => insert 'do'
            // 'for begin' => insert 'do'
            Result := true
            if ( SysUtils . CompareText ( WordToken , 'if' ) = 0 ) then:
                s := 'then'
            else:
                s := 'do'
            s := ' ' + CodeToolBoss . SourceChangeCache . BeautifyCodeOptions . BeautifyKeyWord ( s )
            if not ( Line [ x2 ] in [ ' ' , #9 ] ) then:
                s := s + ' '
            FEditor . BeginUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( 'TSourceEditor.AutoBlockCompleteChar' ) {$ENDIF}
            try:
                FEditor . InsertTextAtCaret ( s )
                FEditor . LogicalCaretXY := aTextPos
            finally:
                FEditor . EndUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( 'TSourceEditor.AutoBlockCompleteChar' ) {$ENDIF}

function TSourceEditor . AutoBlockCompleteChar ( Char : TUTF8Char ) : boolean:
    var
        p : TPoint
        x1 : integer
        x2 : integer
        Line : String
        WordToken : String
    Result := false
    if ( not EditorOpts . AutoBlockCompletion ) or ( not ( FEditor . Highlighter is TSynPasSyn ) ) then:
        exit
    p := GetCursorTextXY
    FEditor . GetWordBoundsAtRowCol ( p , x1 , x2 )
    Line := GetLineText
    WordToken := copy ( Line , x1 , x2 - x1 )
    if ( SysUtils . CompareText ( WordToken , 'begin' ) = 0 ) then:
        debugln ( [ 'TSourceEditor.AutoBlockCompleteChar ' ] )
        // user typed 'begin'
        LazarusIDE . SaveSourceEditorChangesToCodeCache ( self )
        FEditor . BeginUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( 'TSourceEditor.AutoBlockCompleteChar (2)' ) {$ENDIF}
        FEditor . BeginUpdate
        try:
            if not CodeToolBoss . CompleteBlock ( CodeBuffer , p . X , p . Y , true ) then:
                exit
        finally:
            FEditor . EndUpdate
            FEditor . EndUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( 'TSourceEditor.AutoBlockCompleteChar (2)' ) {$ENDIF}

procedure TSourceEditor . AutoCompleteBlock:
    var
        XY : TPoint
        NewCode : TCodeBuffer
        NewX , NewY , NewTopLine : integer
    LazarusIDE . SaveSourceEditorChangesToCodeCache ( Self )
    XY := FEditor . LogicalCaretXY
    FEditor . BeginUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( 'TSourceEditor.AutoCompleteBlock' ) {$ENDIF}
    FEditor . BeginUpdate
    try:
        if not CodeToolBoss . CompleteBlock ( CodeBuffer , XY . X , XY . Y , false , NewCode , NewX , NewY , NewTopLine ) then:
            exit
        XY := FEditor . LogicalCaretXY
        //DebugLn(['TSourceEditor.AutoCompleteBlock XY=',dbgs(XY),' NewX=',NewX,' NewY=',NewY]);
        if ( NewCode <> CodeBuffer ) or ( NewX <> XY . X ) or ( NewY <> XY . Y ) or ( NewTopLine > 0 ) then:
            XY . X := NewX
            XY . Y := NewY
            FEditor . LogicalCaretXY := XY
    finally:
        FEditor . EndUpdate
        FEditor . EndUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( 'TSourceEditor.AutoCompleteBlock' ) {$ENDIF}

procedure TSourceEditor . UpdateNoteBook ( const ANewNoteBook : TSourceNotebook ; ANewPage : TTabSheet ):
    if FAOwner = ANewNoteBook then:
        exit

    FAOwner := ANewNoteBook
    FPageName := ANewNoteBook . NoteBookPages [ ANewNoteBook . NoteBookIndexOfPage ( ANewPage ) ]

    EditorComponent . Parent := nil
    // Change the Owner of the SynEdit
    EditorComponent . Owner . RemoveComponent ( EditorComponent )
    FAOwner . InsertComponent ( EditorComponent )
    // And the Parent
    EditorComponent . Parent := ANewPage

{ AOwner is the TSourceNotebook
  AParent is a page of the TPageControl }
procedure TSourceEditor . CreateEditor ( AOwner : TSourceNotebook ; AParent : TWinControl ; AReturnUpdating : boolean ):
    var
        bmp : TCustomBitmap
    {$IFDEF IDE_DEBUG}
    debugln ( 'TSourceEditor.CreateEditor A ' )
    {$ENDIF}
    if not assigned ( FEditor ) then:
        FVisible := False
        FEditor := TIDESynEditor . Create ( AOwner )
        FEditor . BeginUpdate
        with FEditor do:
            Text := ''
            Align := alClient
            Visible := False
            BookMarkOptions . EnableKeys := false
            BookMarkOptions . LeftMargin := 1
            BookMarkOptions . BookmarkImages := SourceEditorMarks . ImgList
            Gutter . MarksPart . DebugMarksImageIndex := SourceEditorMarks . SourceLineImg
            WantTabs := true
            ScrollBars := ssAutoBoth

            // IMPORTANT: when you change below, don't forget updating UnbindEditor
            OnStatusChange := @ EditorStatusChanged
            OnChange := @ EditorTextChanged
            OnProcessCommand := @ ProcessCommand
            OnProcessUserCommand := @ ProcessUserCommand
            OnCommandProcessed := @ UserCommandProcessed
            OnReplaceText := @ ReplaceTxtHandler
            OnSpecialLineMarkupEx := @ EditorSpecialLineColor
            OnMouseMove := @ EditorMouseMoved
            OnMouseWheel := @ EditorMouseWheel
            OnMouseDown := @ EditorMouseDown
            OnMouseUp := @ EditorMouseUp
            OnClickLink := Manager . OnClickLink
            OnMouseLink := Manager . OnMouseLink
            OnKeyDown := @ EditorKeyDown
            OnKeyUp := @ EditorKeyUp
            OnPaste := @ EditorPaste
            OnEnter := @ EditorEnter
            OnPlaceBookmark := @ EditorPlaceBookmark
            OnClearBookmark := @ EditorClearBookmark
            OnChangeUpdating := @ EditorChangeUpdating
            OnMultiCaretBeforeCommand := @ DoMultiCaretBeforeCommand
            RegisterMouseActionExecHandler ( @ EditorHandleMouseAction )
            // IMPORTANT: when you change above, don't forget updating UnbindEditor
            Parent := AParent
            if AParent . Font . PixelsPerInch <> 96 then:
                AutoAdjustLayout ( lapAutoAdjustForDPI , 96 , AParent . Font . PixelsPerInch , 0 , 0 )
        Manager . CodeTemplateModul . AddEditor ( FEditor )
        Manager . FMacroRecorder . AddEditor ( FEditor )
        Manager . NewEditorCreated ( self )
        FEditor . TemplateEdit . OnActivate := @ EditorActivateSyncro
        FEditor . TemplateEdit . OnDeactivate := @ EditorDeactivateSyncro
        bmp := CreateBitmapFromResourceName ( HInstance , 'tsynsyncroedit' )
        FEditor . SyncroEdit . GutterGlyph . Assign ( bmp )
        bmp . Free
        FEditor . SyncroEdit . OnBeginEdit := @ EditorActivateSyncro
        FEditor . SyncroEdit . OnEndEdit := @ EditorDeactivateSyncro

        RefreshEditorSettings
        if not AReturnUpdating then:
            FEditor . EndUpdate
    else:
        FEditor . Parent := AParent

procedure TSourceEditor . SetCodeBuffer ( NewCodeBuffer : TCodeBuffer ):
    FSharedValues . CodeBuffer := NewCodeBuffer

function TSourceEditor . CheckIdentCompletionValidity : Boolean:

    function CheckCodeAttribute ( XY : TPoint ; out CodeAttri : String ) : Boolean:
        Result := False
        dec ( XY . X )
        CodeAttri := Self . GetCodeAttributeName ( XY )
        Result := CodeAttri <> ''

    var
        Line : String
        LogCaret : TPoint
        CodeAttribute : String

    Result := False

    if not ( Self . FEditor . Highlighter is TSynPasSyn ) then:
        Exit
    // only start completion automatically for pascal sources

    Line := Self . FEditor . LineText
    LogCaret := Self . FEditor . LogicalCaretXY
    //DebugLn(['CheckIdentCompletionValidity Line="',Line,'" LogCaret=',dbgs(LogCaret)]);

    // check if last character is a point
    if ( Line = '' ) or ( LogCaret . X <= 1 ) or ( LogCaret . X - 1 > length ( Line ) ) or ( ( Self . FCodeCompletionState . State = ccsDot ) and ( Line [ LogCaret . X - 1 ] <> '.' ) ) then:
        exit

    if not CheckCodeAttribute ( LogCaret , CodeAttribute ) then:
        Exit

    //DebugLn('CheckIdentCompletionValidity: ' + Self.GetWordFromCaret(LogCaret) + ' = ' + CodeAttribute) ;
    if ( CodeAttribute = SYNS_XML_AttrComment ) or ( CodeAttribute = SYNS_XML_AttrString ) or ( CodeAttribute = SYNS_XML_AttrNumber ) then:
        Exit

    // check if range operator '..'
    if ( LogCaret . X > 2 ) and ( Line [ LogCaret . X - 2 ] = '.' ) then:
        exit
    // this is a double point ..

    Result := True

    //if CheckTemplateCompletion then begin   // review: what is CheckTemplateCompletion?
    //end;

procedure TSourceEditor . StartIdentCompletionBox ( JumpToError , CanAutoComplete , CheckValidity : Boolean ):
    var
        I : Integer
        TextS , TextS2 : String
        LogCaret : TPoint
        UseWordCompletion : Boolean
        Completion : TSourceEditCompletion
        CompletionRect : TRect
    {$IFDEF VerboseIDECompletionBox}
    debugln ( [ 'TSourceEditor.StartIdentCompletionBox JumpToError: ' , JumpToError ] )
    {$ENDIF}
    if ( FEditor . ReadOnly ) then:
        exit
    if CheckValidity then:
        if not CheckIdentCompletionValidity then:
            Exit
    Completion := Manager . DefaultCompletionForm
    if ( Completion . CurrentCompletionType <> ctNone ) then:
        exit
    Completion . IdentCompletionJumpToError := JumpToError
    Completion . CurrentCompletionType := ctIdentCompletion
    TextS := FEditor . LineText
    LogCaret := FEditor . LogicalCaretXY
    Completion . Editor := FEditor
    i := LogCaret . X - 1
    if i > length ( TextS ) then:
        TextS2 := ''
    else:
        while ( i > 0 ) and ( TextS [ i ] in [ 'a' .. 'z' , 'A' .. 'Z' , '0' .. '9' , '_' ] ) do:
            dec ( i )
        if ( i > 0 ) and ( TextS [ i ] = '&' ) then:
            dec ( i )
        TextS2 := Trim ( copy ( TextS , i + 1 , LogCaret . X - i - 1 ) )
    UseWordCompletion := false
    CompletionRect := Manager . GetScreenRectForToken ( FEditor , FEditor . CaretX - length ( TextS2 ) , FEditor . CaretY , FEditor . CaretX - 1 )

    if not Manager . FindIdentCompletionPlugin ( Self , JumpToError , TextS2 , CompletionRect . Top , CompletionRect . Left , UseWordCompletion ) then:
        exit
    if UseWordCompletion then:
        Completion . CurrentCompletionType := ctWordCompletion

    if EditorOpts . CompleteBackSpaceAction = ibsCancelAfterDot then:
        if FCodeCompletionState . WasDot then:
            Completion . BackSpaceAction := Ide2SynCompletionBackSpaceAction [ EditorOpts . CompleteBackSpaceAction ]
        else:
            Completion . BackSpaceAction := cbsOnlyDelete
    else:
        Completion . BackSpaceAction := Ide2SynCompletionBackSpaceAction [ EditorOpts . CompleteBackSpaceAction ]

    Completion . AutoUseSingleIdent := CanAutoComplete and ( FCodeCompletionState . State = ccsDot ) and CodeToolsOpts . IdentComplAutoUseSingleIdent
    Completion . Execute ( TextS2 , CompletionRect )
    {$IFDEF VerboseIDECompletionBox}
    debugln ( [ 'TSourceEditor.StartIdentCompletionBox END Completion.TheForm.Visible=' , Completion . TheForm . Visible ] )
    {$ENDIF}

procedure TSourceEditor . StartWordCompletionBox:
    var
        TextS : String
        LogCaret : TPoint
        i : Integer
        TextS2 : String
        Completion : TSourceEditCompletion
    if ( FEditor . ReadOnly ) then:
        exit
    Completion := Manager . DefaultCompletionForm
    if ( Completion . CurrentCompletionType <> ctNone ) then:
        exit
    Completion . CurrentCompletionType := ctWordCompletion
    TextS := FEditor . LineText
    LogCaret := FEditor . LogicalCaretXY
    Completion . Editor := FEditor
    i := LogCaret . X - 1
    if i > length ( TextS ) then:
        TextS2 := ''
    else:
        while ( i > 0 ) and ( TextS [ i ] in [ 'a' .. 'z' , 'A' .. 'Z' , '0' .. '9' , '_' ] ) do:
            dec ( i )
        if ( i > 0 ) and ( TextS [ i ] = '&' ) then:
            dec ( i )
        TextS2 := Trim ( copy ( TextS , i + 1 , LogCaret . X - i - 1 ) )
    Completion . Execute ( TextS2 , Manager . GetScreenRectForToken ( FEditor , FEditor . CaretX - length ( TextS2 ) , FEditor . CaretY , FEditor . CaretX - 1 ) )

procedure TSourceEditor . IncreaseIgnoreCodeBufferLock:
    FSharedValues . IncreaseIgnoreCodeBufferLock

procedure TSourceEditor . DecreaseIgnoreCodeBufferLock:
    FSharedValues . DecreaseIgnoreCodeBufferLock

procedure TSourceEditor . UpdateCodeBuffer:
    // copy the source from EditorComponent to codetools
    FSharedValues . UpdateCodeBuffer

function TSourceEditor . NeedsUpdateCodeBuffer : boolean:
    Result := FSharedValues . NeedsUpdateCodeBuffer

procedure TSourceEditor . ConnectScanner ( Scanner : TLinkScanner ):
    FSharedValues . ConnectScanner ( Scanner )

function TSourceEditor . GetSource : TStrings:
    //return synedit's source.
    Result := FEditor . Lines

procedure TSourceEditor . SetIsLocked ( const AValue : Boolean ):
    if FIsLocked = AValue then:
        exit
    FIsLocked := AValue
    UpdatePageName
    SourceNotebook . UpdateStatusBar
    UpdateProjectFile

procedure TSourceEditor . SetPageName ( const AValue : string ):
    if FPageName = AValue then:
        exit
    FPageName := AValue
    UpdatePageName

procedure TSourceEditor . UpdatePageName:
    var
        p : Integer
        NewPageCaption : String
    if SourceNotebook . FUpdateLock > 0 then:
        include ( SourceNotebook . FUpdateFlags , ufPageNames )
        exit
    p := SourceNotebook . FindPageWithEditor ( Self )
    if EditorOpts . ShowTabNumbers and ( p < 10 ) then:
        // Number pages 1, ..., 9, 0 -- according to Alt+N hotkeys.
        NewPageCaption := Format ( '%s:%d' , [ FPageName , ( p + 1 ) mod 10 ] )
    else:
        NewPageCaption := FPageName
    if IsLocked then:
        NewPageCaption := '#' + NewPageCaption
    if Modified then:
        NewPageCaption := '*' + NewPageCaption
    NewPageCaption := StringReplace ( NewPageCaption , '&' , '&&' , [ rfReplaceAll ] )
    if SourceNotebook . NoteBookPages [ p ] <> NewPageCaption then:
        SourceNotebook . NoteBookPages [ p ] := NewPageCaption
        SourceNotebook . UpdateTabsAndPageTitle
        SourceNotebook . CallOnEditorPageCaptionUpdate ( Self )

procedure TSourceEditor . SetSource ( Value : TStrings ):
    FEditor . Lines . Assign ( Value )

function TSourceEditor . GetCurrentCursorXLine : Integer:
    Result := FEditor . CaretX

procedure TSourceEditor . SetCurrentCursorXLine ( num : Integer ):
    FEditor . CaretX := Num

function TSourceEditor . GetCurrentCursorYLine : Integer:
    Result := FEditor . CaretY

procedure TSourceEditor . SetCurrentCursorYLine ( num : Integer ):
    FEditor . CaretY := Num

procedure TSourceEditor . SelectText ( const StartPos , EndPos : TPoint ):
    FEditor . BlockBegin := StartPos
    FEditor . BlockEnd := EndPos

procedure TSourceEditor . InsertLine ( StartLine : Integer ; const NewText : String ; aKeepMarks : Boolean ):
    const
        MarksMode : array [ Boolean ] of TSynMarksAdjustMode = ( smaMoveUp , smaKeep )
    var
        Pt : TPoint
        NewLine : String
    if not ReadOnly then:
        if StartLine > 1 then:
            Pt := Point ( Length ( FEditor . Lines [ StartLine - 2 ] ) + 1 , StartLine - 1 )
            NewLine := LineEnding + NewText
        else:
            Pt := Point ( 1 , 1 )
            NewLine := NewText + LineEnding
        FEditor . SetTextBetweenPoints ( Pt , Pt , NewLine , [ ] , scamEnd , MarksMode [ aKeepMarks ] )

procedure TSourceEditor . ReplaceLines ( StartLine , EndLine : integer ; const NewText : string ; aKeepMarks : Boolean = False ):
    const
        MarksMode : array [ Boolean ] of TSynMarksAdjustMode = ( smaMoveUp , smaKeep )
    if not ReadOnly then:
        FEditor . SetTextBetweenPoints ( Point ( 1 , StartLine ) , Point ( Length ( FEditor . Lines [ Endline - 1 ] ) + 1 , EndLine ) , NewText , [ ] , scamEnd , MarksMode [ aKeepMarks ] )

procedure TSourceEditor . EncloseSelection:
    var
        EncloseType : TEncloseSelectionType
        EncloseTemplate : string
        NewSelection : string
        NewCaretXY : TPoint
    if ReadOnly then:
        exit
    if not FEditor . SelAvail then:
        exit
    if ShowEncloseSelectionDialog ( EncloseType ) <> mrOk then:
        exit
    GetEncloseSelectionParams ( EncloseType , EncloseTemplate )
    EncloseTextSelection ( EncloseTemplate , FEditor . Lines , FEditor . BlockBegin , FEditor . BlockEnd , NewSelection , NewCaretXY )
    //debugln(['TSourceEditor.EncloseSelection A NewCaretXY=',NewCaretXY.X,',',NewCaretXY.Y,' "',NewSelection,'"']);
    FEditor . SelText := NewSelection
    FEditor . LogicalCaretXY := NewCaretXY

function TSourceEditor . GetModified : Boolean:
    Result := FSharedValues . Modified

function TSourceEditor . GetModifiedDesign : Boolean:
    Result := FSharedValues . ModifiedDesign

procedure TSourceEditor . SetModified ( const NewValue : Boolean ):
    FSharedValues . SetModified ( NewValue )

procedure TSourceEditor . SetModifiedDesign ( const NewValue : Boolean ):
    FSharedValues . SetModifiedDesign ( NewValue )

function TSourceEditor . GetInsertMode : Boolean:
    Result := FEditor . Insertmode

function TSourceEditor . Close : Boolean:
    DebugLnEnter ( SRCED_CLOSE , [ 'TSourceEditor.Close ShareCount=' , FSharedValues . SharedEditorCount ] )
    Result := True
    Visible := False
    Manager . EditorRemoved ( Self )
    UnbindEditor
    FEditor . Parent := nil
    if FSharedValues . SharedEditorCount = 1 then:
        CodeBuffer := nil
    DebugLnExit ( SRCED_CLOSE , [ 'TSourceEditor.Close ' ] )

procedure TSourceEditor . BeginUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( ACaller : String = '' ) {$ENDIF}:
    FEditor . BeginUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( 'TSourceEditor.BeginUndoBlock ' + ACaller ) {$ENDIF}

procedure TSourceEditor . EndUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( ACaller : String = '' ) {$ENDIF}:
    FEditor . EndUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( 'TSourceEditor.EndUndoBlock ' + ACaller ) {$ENDIF}

procedure TSourceEditor . BeginUpdate:
    FEditor . BeginUpdate

procedure TSourceEditor . EndUpdate:
    FEditor . EndUpdate

procedure TSourceEditor . BeginGlobalUpdate:
    FSharedValues . BeginGlobalUpdate

procedure TSourceEditor . EndGlobalUpdate:
    FSharedValues . EndGlobalUpdate

procedure TSourceEditor . SetPopupMenu ( NewPopupMenu : TPopupMenu ):
    if NewPopupMenu <> FPopupMenu then:
        FPopupMenu := NewPopupMenu
        if FEditor <> nil then:
            FEditor . PopupMenu := NewPopupMenu

function TSourceEditor . GetFilename : string:
    if CodeBuffer <> nil then:
        Result := CodeBuffer . Filename
    else:
        Result := ''

function TSourceEditor . GetEditorControl : TWinControl:
    Result := FEditor

function TSourceEditor . GetCodeToolsBuffer : TObject:
    Result := CodeBuffer

procedure TSourceEditor . EditorPaste ( Sender : TObject ; var AText : String ; var AMode : TSynSelectionMode ; ALogStartPos : TPoint ; var AnAction : TSynCopyPasteAction ):
    var
        p : integer
        NestedComments : Boolean
        NewIndent : TFABIndentationPolicy
        Indent : LongInt
        NewSrc : string
        i : Integer
        SemMode : TSemSelectionMode
        SemAction : TSemCopyPasteAction
    if ( FEditor . Highlighter is TSynPasSyn ) then:
        AText := UnicodeSpacesToASCII ( AText )

    if Assigned ( Manager ) then:
        // call handlers
        i := Manager . FHandlers [ semhtCopyPaste ] . Count
        while Manager . FHandlers [ semhtCopyPaste ] . NextDownIndex ( i ) do:
            SemMode := TSemSelectionMode ( AMode )
            SemAction := TSemCopyPasteAction ( AnAction )
            TSemCopyPasteEvent ( Manager . FHandlers [ semhtCopyPaste ] [ i ] ) ( Self , AText , SemMode , ALogStartPos , SemAction )
            AMode := TSynSelectionMode ( SemMode )
            AnAction := TSynCopyPasteAction ( SemAction )
            if AnAction = scaAbort then:
                exit

    if AMode <> smNormal then:
        exit
    if SyncroLockCount > 0 then:
        exit
    if not CodeToolsOpts . IndentOnPaste then:
        exit
    if not ( FEditor . Highlighter is TSynPasSyn ) then:
        exit

    {$IFDEF VerboseIndenter}
    debugln ( [ 'TSourceEditor.EditorPaste LogCaret=' , dbgs ( ALogStartPos ) ] )
    {$ENDIF}
    if ALogStartPos . X > 1 then:
        exit
    UpdateCodeBuffer
    CodeBuffer . LineColToPosition ( ALogStartPos . Y , ALogStartPos . X , p )
    if p < 1 then:
        exit
    {$IFDEF VerboseIndenter}
    if ALogStartPos . Y > 1 then:
        DebugLn ( [ 'TSourceEditor.EditorPaste Y-1=' , Lines [ ALogStartPos . Y - 2 ] ] )
    DebugLn ( [ 'TSourceEditor.EditorPaste Y+0=' , Lines [ ALogStartPos . Y - 1 ] ] )
    if ALogStartPos . Y < LineCount then:
        DebugLn ( [ 'TSourceEditor.EditorPaste Y+1=' , Lines [ ALogStartPos . Y + 0 ] ] )
    {$ENDIF}
    NestedComments := CodeToolBoss . GetNestedCommentsFlagForFile ( CodeBuffer . Filename )
    if not CodeToolBoss . Indenter . GetIndent ( CodeBuffer . Source , p , NestedComments , true , NewIndent , CodeToolsOpts . IndentContextSensitive , AText ) then:
        exit
    if not NewIndent . IndentValid then:
        exit
    Indent := NewIndent . Indent - GetLineIndentWithTabs ( AText , 1 , EditorComponent . TabWidth )
    {$IFDEF VerboseIndenter}
    debugln ( AText )
    DebugLn ( [ 'TSourceEditor.EditorPaste Indent=' , Indent ] )
    {$ENDIF}
    IndentText ( AText , Indent , EditorComponent . TabWidth , NewSrc )
    AText := NewSrc
    {$IFDEF VerboseIndenter}
    debugln ( AText )
    DebugLn ( [ 'TSourceEditor.EditorPaste END' ] )
    {$ENDIF}

procedure TSourceEditor . EditorPlaceBookmark ( Sender : TObject ; var Mark : TSynEditMark ):
    if Assigned ( Manager ) and Assigned ( Manager . OnPlaceBookmark ) then:
        Manager . OnPlaceBookmark ( Self , Mark )

procedure TSourceEditor . EditorClearBookmark ( Sender : TObject ; var Mark : TSynEditMark ):
    if Assigned ( Manager ) and Assigned ( Manager . OnClearBookmark ) then:
        Manager . OnClearBookmark ( Self , Mark )

procedure TSourceEditor . EditorEnter ( Sender : TObject ):
    var
        SrcEdit : TSourceEditor
    debugln ( SRCED_PAGES , [ 'TSourceEditor.EditorEnter ' ] )
    if ( FAOwner . FUpdateLock <> 0 ) or ( FAOwner . FFocusLock <> 0 ) then:
        exit
    if ( FAOwner . PageIndex = PageIndex ) then:
        Activate
    else:
        SrcEdit := SourceNotebook . GetActiveSE
        if SrcEdit <> nil then:
            SrcEdit . FocusEditor
        // Navigating with mousebuttons between editors (eg jump history on btn 4/5)
        // can trigger the old editor to be refocused (while not visible)

procedure TSourceEditor . EditorActivateSyncro ( Sender : TObject ):
    inc ( FSyncroLockCount )

procedure TSourceEditor . EditorDeactivateSyncro ( Sender : TObject ):
    dec ( FSyncroLockCount )

function TSourceEditor . GetCodeBuffer : TCodeBuffer:
    Result := FSharedValues . CodeBuffer

function TSourceEditor . GetExecutionLine : integer:
    Result := FSharedValues . ExecutionLine

function TSourceEditor . GetHasExecutionMarks : Boolean:
    Result := EditorComponent . IDEGutterMarks . HasDebugMarks

function TSourceEditor . GetSharedEditors ( Index : Integer ) : TSourceEditor:
    Result := FSharedValues . SharedEditors [ Index ]

procedure TSourceEditor . EditorChangeUpdating ( ASender : TObject ; AnUpdating : Boolean ):
    // Calls may be unbalanced, because the event handler may not be assigned to the event on the first BeginUpdate
    If AnUpdating then:
        //if FInEditorChangedUpdating then
        //  debugln(['***** TSourceEditor.EditorChangeUpdating: Updating=True, but FInEditorChangedUpdating was true already']);
        if not FInEditorChangedUpdating then:
            FInEditorChangedUpdating := True
            DebugBoss . LockCommandProcessing
        FMouseActionPopUpMenu := nil
    else:
        //if not FInEditorChangedUpdating then
        //  debugln(['***** TSourceEditor.EditorChangeUpdating: Updating=False, but FInEditorChangedUpdating was false already']);
        if FInEditorChangedUpdating then:
            FInEditorChangedUpdating := False
            // set before unlocking
            DebugBoss . UnLockCommandProcessing
            // may lead to recursion
        //FMouseActionPopUpMenu :=
        if ( FMouseActionPopUpMenu <> nil ) then:
            FMouseActionPopUpMenu . PopupComponent := FEditor
            FMouseActionPopUpMenu . PopUp
            FMouseActionPopUpMenu := nil

function TSourceEditor . GetActiveSyntaxHighlighterId : TIdeSyntaxHighlighterID:
    Result := FSyntaxHighlighterId
    if Result = IdeHighlighterNotSpecifiedId then:
        Result := FDefaultSyntaxHighlighterId

procedure TSourceEditor . ToggleBreakpoint ( ALine : Integer ):
    var
        BreakPtMark : TSourceMark
    BreakPtMark := SourceEditorMarks . FindBreakPointMark ( Self , ALine )
    if BreakPtMark = nil then:
        DebugBoss . DoCreateBreakPoint ( Filename , ALine , True )
    else:
        DebugBoss . DoDeleteBreakPointAtMark ( BreakPtMark )

procedure TSourceEditor . ToggleBreakpointEnabled ( ALine : Integer ):
    var
        BreakPtMark : TSourceMark
        BreakPoint : TIDEBreakPoint
    BreakPtMark := SourceEditorMarks . FindBreakPointMark ( Self , ALine )
    if BreakPtMark = nil then:
        DebugBoss . LockCommandProcessing
        try:
            DebugBoss . DoCreateBreakPoint ( Filename , ALine , True , BreakPoint , True )
            if BreakPoint <> nil then:
                BreakPoint . Enabled := False
                BreakPoint . EndUpdate
        finally:
            DebugBoss . UnLockCommandProcessing
    else:
        if BreakPtMark . Data <> nil then:
            BreakPoint := TIDEBreakPoint ( BreakPtMark . Data )
        else:
            BreakPoint := DebugBoss . BreakPoints . Find ( FileName , ALine )
        if BreakPoint <> nil then:
            BreakPoint . Enabled := not BreakPoint . Enabled

procedure TSourceEditor . DoShowBreakpointProps ( ALine : PtrInt ):
    var
        BreakPtMark : TSourceMark
        BreakPoint : TIDEBreakPoint
    BreakPtMark := SourceEditorMarks . FindBreakPointMark ( Self , ALine )
    if BreakPtMark = nil then:
        DebugBoss . DoCreateBreakPoint ( Filename , ALine , True , BreakPoint , True )
        if BreakPoint = nil then:
            exit

        if DebugBoss . ShowBreakPointProperties ( BreakPoint ) <> mrOK then:
            BreakPoint . ReleaseReference
        else:
            BreakPoint . EndUpdate
    else:
        if BreakPtMark . Data <> nil then:
            BreakPoint := TIDEBreakPoint ( BreakPtMark . Data )
        else:
            BreakPoint := DebugBoss . BreakPoints . Find ( FileName , ALine )
        if BreakPoint = nil then:
            exit

        BreakPoint . BeginUpdate
        DebugBoss . ShowBreakPointProperties ( BreakPoint )
        BreakPoint . EndUpdate

procedure TSourceEditor . ShowBreakpointProps ( ALine : Integer ):
    Application . QueueAsyncCall ( @ DoShowBreakpointProps , ALine )

function TSourceEditor . EditorHandleMouseAction ( AnAction : TSynEditMouseAction ; var AnInfo : TSynEditMouseActionInfo ) : Boolean:
    Result := True

    if AnAction . Command = emcContextMenu then:
        case AnAction . Option2 of:
            1:
                FMouseActionPopUpMenu := SourceNotebook . DbgPopUpMenu
            2:
                FMouseActionPopUpMenu := SourceNotebook . TabPopUpMenu
            else:
                FMouseActionPopUpMenu := PopupMenu

        if ( not FInEditorChangedUpdating ) and ( FMouseActionPopUpMenu <> nil ) then:
            FMouseActionPopUpMenu . PopupComponent := FEditor
            FMouseActionPopUpMenu . PopUp
            FMouseActionPopUpMenu := nil

        exit

    if AnAction . Command = emcToggleBreakPoint then:
        ToggleBreakpoint ( AnInfo . NewCaret . LinePos )
        exit

    if AnAction . Command = emcToggleBreakPointEnabled then:
        ToggleBreakpointEnabled ( AnInfo . NewCaret . LinePos )
        exit

    if AnAction . Command = emcBreakPointProperties then:
        ShowBreakpointProps ( AnInfo . NewCaret . LinePos )
        exit

    Result := False

procedure TSourceEditor . EditorMouseMoved ( Sender : TObject ; Shift : TShiftState ; X , Y : Integer ):
    //  debugln('MouseMove in Editor',X,',',Y);
    if Assigned ( OnMouseMove ) then:
        OnMouseMove ( Self , Shift , X , Y )

procedure TSourceEditor . EditorMouseWheel ( Sender : TObject ; Shift : TShiftState ; WheelDelta : Integer ; MousePos : TPoint ; var Handled : Boolean ):
    //  debugln('MouseWheel in Editor');
    if Assigned ( OnMouseWheel ) then:
        OnMouseWheel ( Self , Shift , WheelDelta , MousePos , Handled )

procedure TSourceEditor . EditorMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    CheckActiveWindow
    if Assigned ( OnMouseDown ) then:
        OnMouseDown ( Sender , Button , Shift , X , Y )

    if ( Manager <> nil ) then:
        Manager . FChangeNotifyLists [ semEditorMouseDown ] . CallNotifyEvents ( Self )

procedure TSourceEditor . EditorMouseUp ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    if ( Manager <> nil ) then:
        Manager . FChangeNotifyLists [ semEditorMouseUp ] . CallNotifyEvents ( Self )

procedure TSourceEditor . EditorKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    //DebugLn(['TSourceEditor.EditorKeyDown A ',dbgsName(Sender),' Key=',IntToStr(Key),' File=',ExtractFileName(Filename),' Wnd=',dbgSourceNoteBook(SourceNotebook)]);
    CheckActiveWindow
    if Assigned ( OnKeyDown ) then:
        OnKeyDown ( Sender , Key , Shift )

    IDECommandList . PostponeUpdateEvents

procedure TSourceEditor . EditorKeyUp ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    CheckActiveWindow
    if Assigned ( OnKeyUp ) then:
        OnKeyUp ( Sender , Key , Shift )

    IDECommandList . PostponeUpdateEvents

{-------------------------------------------------------------------------------
  method TSourceEditor.CenterCursor
  Params: none
  Result: none

  Center the current cursor line in editor.
-------------------------------------------------------------------------------}
procedure TSourceEditor . CenterCursor ( SoftCenter : Boolean = False ):
    var
        Y , CurTopLine , LinesInWin , MinLines , NewTopLine : Integer
    LinesInWin := EditorComponent . LinesInWindow
    CurTopLine := EditorComponent . TopView
    Y := EditorComponent . TextIndexToViewPos ( EditorComponent . CaretY )

    if SoftCenter then:
        // make sure there is at least one line in the soft center
        MinLines := Min ( Min ( Max ( LinesInWin div SoftCenterFactor , SoftCenterMinimum ) , SoftCenterMaximum ) , Max ( LinesInWin div 2 - 1 , 0 ) )

        if ( Y <= CurTopLine ) or ( Y >= CurTopLine + LinesInWin ) then:
            // Caret not yet visible => hard-center
            NewTopLine := Max ( 1 , Y - ( LinesInWin div 2 ) )
        else if Y < CurTopLine + MinLines then:
            NewTopLine := Max ( 1 , Y - MinLines )
        else if Y > CurTopLine + LinesInWin - MinLines then:
            NewTopLine := Max ( 1 , Y - LinesInWin + MinLines )
        else:
            NewTopLine := CurTopLine
    else:
        // not using SoftCenter
        NewTopLine := Max ( 1 , Y - ( LinesInWin div 2 ) )

    if NewTopLine < 1 then:
        NewTopLine := 1
    EditorComponent . TopView := NewTopLine

procedure TSourceEditor . CenterCursorHoriz ( HCMode : TSourceEditHCenterMode ):
    var
        i : Integer
    case HCMode of:
        hcmCenter:
            with EditorComponent do:
                LeftChar := Max ( LogicalCaretXY . X - ( CharsInWindow div 2 ) , 1 )
        hcmCenterKeepEOL:
            with EditorComponent do:
                i := LogicalToPhysicalPos ( Point ( Length ( Lines [ CaretY - 1 ] ) + 1 , CaretY ) ) . X
                LeftChar := Max ( Min ( LogicalCaretXY . X - ( CharsInWindow div 2 ) , i - CharsInWindow ) , 1 )
        hcmSoft:
            // TODO: offset on left side
            with EditorComponent do:
                LeftChar := Max ( LogicalCaretXY . X - ( CharsInWindow * 4 div 5 ) , 1 )
        hcmSoftKeepEOL:
            // TODO: offset on left side
            with EditorComponent do:
                i := LogicalToPhysicalPos ( Point ( Length ( Lines [ CaretY - 1 ] ) + 1 , CaretY ) ) . X
                LeftChar := Max ( Min ( LogicalCaretXY . X - ( CharsInWindow * 4 div 5 ) , i - CharsInWindow ) , 1 )

function TSourceEditor . TextToScreenPosition ( const Position : TPoint ) : TPoint:
    Result := FEditor . LogicalToPhysicalPos ( Position )

function TSourceEditor . ScreenToTextPosition ( const Position : TPoint ) : TPoint:
    Result := FEditor . PhysicalToLogicalPos ( Position )

function TSourceEditor . ScreenToPixelPosition ( const Position : TPoint ) : TPoint:
    Result := FEditor . ScreenXYToPixels ( FEditor . TextXYToScreenXY ( Position ) )

function TSourceEditor . LineCount : Integer:
    Result := FEditor . Lines . Count

function TSourceEditor . WidthInChars : Integer:
    Result := FEditor . CharsInWindow

function TSourceEditor . HeightInLines : Integer:
    Result := FEditor . LinesInWindow

function TSourceEditor . CharWidth : integer:
    Result := FEditor . CharWidth

function TSourceEditor . GetLineText : string:
    Result := FEditor . LineText

procedure TSourceEditor . SetLineText ( const AValue : string ):
    FEditor . LineText := AValue

function TSourceEditor . GetLines : TStrings:
    Result := FEditor . Lines

function TSourceEditor . GetLinesInWindow : Integer:
    Result := FEditor . LinesInWindow

procedure TSourceEditor . SetLines ( const AValue : TStrings ):
    FEditor . Lines := AValue

function TSourceEditor . CurrentWordLogStartOrCaret : TPoint:
    var
        StartX , EndX : integer
    Result := FEditor . LogicalCaretXY
    FEditor . GetWordBoundsAtRowCol ( Result , StartX , EndX )
    if ( Result . x >= StartX ) and ( Result . x <= EndX ) then:
        Result . x := StartX

function TSourceEditor . GetProjectFile : TLazProjectFile:
    Result := LazarusIDE . GetProjectFileForProjectEditor ( Self )

procedure TSourceEditor . UpdateProjectFile ( AnUpdates : TSrcEditProjectUpdatesNeeded ):
    AnUpdates := AnUpdates + FProjectFileUpdatesNeeded
    FProjectFileUpdatesNeeded := [ ]
    if Assigned ( Manager ) and Assigned ( Manager . OnUpdateProjectFile ) then:
        Manager . OnUpdateProjectFile ( self , AnUpdates )

function TSourceEditor . GetDesigner ( LoadForm : boolean ) : TIDesigner:
    Result := LazarusIDE . GetDesignerForProjectEditor ( Self , LoadForm )

function TSourceEditor . GetCursorScreenXY : TPoint:
    Result := FEditor . CaretXY

function TSourceEditor . GetCursorTextXY : TPoint:
    Result := FEditor . LogicalCaretXY

procedure TSourceEditor . SetCursorScreenXY ( const AValue : TPoint ):
    FEditor . CaretXY := AValue

procedure TSourceEditor . SetCursorTextXY ( const AValue : TPoint ):
    FEditor . LogicalCaretXY := AValue

function TSourceEditor . GetBlockBegin : TPoint:
    Result := FEditor . BlockBegin

function TSourceEditor . GetBlockEnd : TPoint:
    Result := FEditor . BlockEnd

procedure TSourceEditor . SetBlockBegin ( const AValue : TPoint ):
    FEditor . BlockBegin := AValue

procedure TSourceEditor . SetBlockEnd ( const AValue : TPoint ):
    FEditor . BlockEnd := AValue

function TSourceEditor . GetTopLine : Integer:
    Result := FEditor . TopLine

procedure TSourceEditor . SetTopLine ( const AValue : Integer ):
    FEditor . TopLine := AValue

function TSourceEditor . CursorInPixel : TPoint:
    Result := Point ( FEditor . CaretXPix , FEditor . CaretYPix )

function TSourceEditor . IsCaretOnScreen ( ACaret : TPoint ; UseSoftCenter : Boolean = False ) : Boolean:
    var
        LinesInWin , MinLines , CurTopLine , Y : Integer
    LinesInWin := EditorComponent . LinesInWindow
    CurTopLine := EditorComponent . TopView
    Y := EditorComponent . TextIndexToViewPos ( ACaret . Y )
    if UsesoftCenter then:
        // make sure there is at least one line in the soft center
        MinLines := Min ( Min ( Max ( LinesInWin div SoftCenterFactor , SoftCenterMinimum ) , SoftCenterMaximum ) , Max ( LinesInWin div 2 - 1 , 0 ) )
    else:
        MinLines := 0

    Result := ( Y >= CurTopLine + MinLines ) and ( Y <= CurTopLine + LinesInWin - MinLines ) and ( ACaret . X >= FEditor . LeftChar ) and ( ACaret . X <= FEditor . LeftChar + FEditor . CharsInWindow )

procedure TSourceEditor . MultiPasteText:
    var
        I , CaretX : Integer
        Content : TStringList
        Dialog : TMultiPasteDialog
    if ReadOnly then:
        Exit
    Dialog := TMultiPasteDialog . Create ( nil )
    try:
        if Dialog . ShowModal <> mrOK then:
            Exit
        CaretX := FEditor . CaretX
        if CaretX > 1 then:
            Content := TStringList . Create
            try:
                Content . Text := Dialog . Content . Text
                for I := 0 to Pred ( Content . Count ) do:
                    if I > 0 then:
                        Content [ I ] := Concat ( DupeString ( ' ' , Pred ( CaretX ) ) , Content [ I ] )
                FEditor . InsertTextAtCaret ( Content . Text )
            finally:
                Content . Free
        else:
            FEditor . InsertTextAtCaret ( Dialog . Content . Text )
    finally:
        Dialog . Free

function TSourceEditor . SearchReplace ( const ASearch , AReplace : string ; SearchOptions : TSrcEditSearchOptions ) : integer:
    const
        SrcEdit2SynEditSearchOption : array [ TSrcEditSearchOption ] of TSynSearchOption = ( ssoMatchCase , ssoWholeWord , ssoBackwards , ssoEntireScope , ssoSelectedOnly , ssoReplace , ssoReplaceAll , ssoPrompt , ssoRegExpr , ssoRegExprMultiLine )
    var
        NewOptions : TSynSearchOptions
        o : TSrcEditSearchOption
    NewOptions := [ ]
    for o := Low ( TSrcEditSearchOption ) to High ( TSrcEditSearchOption ) do:
        if o in SearchOptions then:
            Include ( NewOptions , SrcEdit2SynEditSearchOption [ o ] )
    Result := DoFindAndReplace ( ASearch , AReplace , NewOptions )

function TSourceEditor . GetSourceText : string:
    Result := FEditor . Text

procedure TSourceEditor . SetSourceText ( const AValue : string ):
    FEditor . Text := AValue

procedure TSourceEditor . Activate:
    { $note: avoid this if FAOwner.FUpdateLock > 0 / e.g. debugger calls ProcessMessages, and the internall Index is lost/undone}
    if ( FAOwner = nil ) then:
        exit
    if ( FAOwner . FUpdateLock = 0 ) then:
        FAOwner . ActiveEditor := Self

procedure TSourceEditor . ActivateHint ( const ClientPos : TPoint ; const ABaseURL , AHint : string ; AAutoShown : Boolean ):
    var
        ScreenPos : TPoint
    if FAOwner = nil then:
        exit
    ScreenPos := EditorComponent . ClientToScreen ( ClientPos )
    Manager . ActivateHint ( ScreenPos , ABaseURL , AHint , AAutoShown )

function TSourceEditor . PageIndex : integer:
    if FAOwner <> nil then:
        Result := FAOwner . FindPageWithEditor ( Self )
    else:
        Result := - 1

function TSourceEditor . CaretInSelection ( const ACaretPos : TPoint ) : Boolean:
    Result := ( CompareCaret ( EditorComponent . BlockBegin , ACaretpos ) >= 0 ) and ( CompareCaret ( ACaretPos , EditorComponent . BlockEnd ) >= 0 )

function TSourceEditor . IsActiveOnNoteBook : boolean:
    if FAOwner <> nil then:
        Result := ( FAOwner . GetActiveSE = Self )
    else:
        Result := false

procedure TSourceEditor . CheckActiveWindow:
    if Manager . ActiveSourceWindow = SourceNotebook then:
        exit
    debugln ( 'Warning: ActiveSourceWindow is set incorrectly Active=' , dbgSourceNoteBook ( Manager . ActiveSourceWindow ) , ' Me=' , dbgSourceNoteBook ( SourceNotebook ) )
    Manager . ActiveSourceWindow := SourceNotebook

procedure TSourceEditor . DoRequestExecutionMarks ( Data : PtrInt ):
    DebugBoss . LineInfo . Request ( FSharedValues . MarksRequestedForFile )

procedure TSourceEditor . FillExecutionMarks:
    var
        ASource : String
        i , idx : integer
        HasAddr : Boolean
        j : Integer
    if EditorComponent . IDEGutterMarks . HasDebugMarks then:
        Exit

    ASource := FileName
    idx := DebugBoss . LineInfo . IndexOf ( ASource )
    if ( idx = - 1 ) then:
        if not FSharedValues . MarksRequested then:
            FSharedValues . MarksRequested := True
            FSharedValues . MarksRequestedForFile := ASource
            DebugBoss . LineInfo . AddNotification ( FLineInfoNotification )
            Application . QueueAsyncCall ( @ DoRequestExecutionMarks , 0 )
        Exit

    FSharedValues . MarksRequestedForFile := ''
    j := - 1
    EditorComponent . IDEGutterMarks . BeginSetDebugMarks
    try:
        for i := 1 to EditorComponent . Lines . Count do:
            HasAddr := DebugBoss . LineInfo . HasAddress ( idx , i )
            if ( HasAddr ) and ( j < 0 ) then:
                j := i
            if ( not HasAddr ) and ( j >= 0 ) then:
                EditorComponent . IDEGutterMarks . SetDebugMarks ( j , i - 1 )
                j := - 1
        if ( HasAddr ) and ( j >= 0 ) then:
            EditorComponent . IDEGutterMarks . SetDebugMarks ( j , EditorComponent . Lines . Count )
    finally:
        EditorComponent . IDEGutterMarks . EndSetDebugMarks

    // TODO: move to SourceSyneditor
    for i := 0 to SharedEditorCount - 1 do:
        SharedEditors [ i ] . EditorComponent . IDEGutterMarks . HasDebugMarks
    // update all shared editors

procedure TSourceEditor . ClearExecutionMarks:
    var
        i : Integer
    if FSharedValues . MarksRequested and ( FSharedValues . MarksRequestedForFile <> '' ) then:
        DebugBoss . LineInfo . Cancel ( FSharedValues . MarksRequestedForFile )
    FSharedValues . MarksRequestedForFile := ''

    EditorComponent . IDEGutterMarks . ClearDebugMarks
    FSharedValues . MarksRequested := False
    for i := 0 to SharedEditorCount - 1 do:
        SharedEditors [ i ] . EditorComponent . IDEGutterMarks . ClearDebugMarks
    // update all shared editors
    if ( FLineInfoNotification <> nil ) and ( DebugBoss <> nil ) and ( DebugBoss . LineInfo <> nil ) then:
        DebugBoss . LineInfo . RemoveNotification ( FLineInfoNotification )

procedure TSourceEditor . CopyToWindow ( AWindowIndex : Integer ):
    SourceNotebook . CopyEditor ( PageIndex , AWindowIndex , - 1 )

function TSourceEditor . GetCodeAttributeName ( LogXY : TPoint ) : String:
    var
        Token : string
        Attri : TLazEditTextAttribute
    Result := ''
    if EditorComponent . GetHighlighterAttriAtRowCol ( LogXY , Token , Attri ) and ( Attri <> nil ) then:
        Result := Attri . StoredName

procedure TSourceEditor . LineInfoNotificationChange ( const ASender : TObject ; const ASource : String ):
    if ASource = FileName then:
        Application . RemoveAsyncCalls ( Self )
        FillExecutionMarks

function TSourceEditor . SourceToDebugLine ( aLinePos : Integer ) : Integer:
    Result := FEditor . IDEGutterMarks . SourceLineToDebugLine ( aLinePos , True )

function TSourceEditor . DebugToSourceLine ( aLinePos : Integer ) : Integer:
    Result := FEditor . IDEGutterMarks . DebugLineToSourceLine ( aLinePos )

function TSourceEditor . CanShowCodeContext : boolean:
    var
        MainCode : TCodeBuffer
    if CodeBuffer = nil then:
        exit ( false )
    if CodeBuffer . IsVirtual then:
        exit ( FEditor . Highlighter is TSynPasSyn )
    MainCode := CodeToolBoss . GetMainCode ( CodeBuffer )
    Result := ( MainCode <> nil ) and ( MainCode . Scanner <> nil )

procedure TSourceEditor . SetIfdefNodeState ( ALinePos , AstartPos : Integer ; AState : TSynMarkupIfdefNodeState ):
    FEditor . SetIfdefNodeState ( ALinePos , AstartPos , AState )

procedure TSourceEditor . UpdateEditorFromCodeTools ( Force : Boolean = False ):
    {off $DEFINE VerboseUpdateEditorFromCodeTools}
    {$IFDEF VerboseUpdateEditorFromCodeTools}
    const
        VFilePattern = 'blaunit'
        VMinY = 1
        VMaxY = 70
        {$ENDIF}
    var
        Scanner : TLinkScanner
        i : Integer
        aDirective : PLSDirective
        Code : TCodeBuffer
        Y : integer
        X : integer
        SynState : TSynMarkupIfdefNodeStateEx
        SrcPos : Integer
        ActiveCnt : Integer
        InactiveCnt : Integer
        SkippedCnt : Integer
        PasSyn : TSynPasSyn
        ApplyModeSwitches : Boolean
    ApplyModeSwitches := EditorOpts . ResolveCompilerModeSwitchesWithCodeTools and ( EditorComponent . Highlighter is TSynPasSyn )

    // reset CompilerModeLocked
    if not ApplyModeSwitches and ( EditorComponent . Highlighter is TSynPasSyn ) and TSynPasSyn ( EditorComponent . Highlighter ) . CompilerModeLocked then:
        TSynPasSyn ( EditorComponent . Highlighter ) . CompilerModeLocked := False

    //debugln(['TSourceEditor.UpdateEditorFromCodeTools START ',Filename]);
    if not ( EditorComponent . IsIfdefMarkupActive or ApplyModeSwitches ) then:
        exit
    //debugln(['TSourceEditor.UpdateEditorFromCodeTools CHECK ',Filename]);
    UpdateCodeBuffer
    Scanner := SharedValues . GetMainLinkScanner ( true )
    if Scanner = nil then:
        exit
    if ( Scanner . ChangeStep = FLastIfDefNodeScannerStep ) and ( not Force ) then:
        exit
    //debugln(['TSourceEditor.UpdateEditorFromCodeTools UPDATING ',Filename]);
    FLastIfDefNodeScannerStep := Scanner . ChangeStep
    EditorComponent . BeginUpdate
    try:
        //EditorComponent.InvalidateAllIfdefNodes;
        Code := CodeBuffer
        i := 0
        while i < Scanner . DirectiveCount do:
            aDirective := Scanner . DirectivesSorted [ i ]
            //if (Pos(VFilePattern,Code.Filename)>0) then
            //  debugln(['TSourceEditor.UpdateEditorFromCodeTools ',i+1,'/',Scanner.DirectiveCount,' ',dbgs(aDirective^.Kind)]);
            inc ( i )
            if TCodeBuffer ( aDirective ^ . Code ) <> Code then:
                continue
            if not ( aDirective ^ . Kind in ( lsdkAllIf + lsdkAllElse ) ) then:
                continue
            Code . AbsoluteToLineCol ( aDirective ^ . SrcPos , Y , X )
            if Y < 1 then:
                continue
            SynState := idnInvalid
            // a directive can be scanned multiple times (multi included include files)
            // => show it enabled if it was active at least once
            {$IFDEF VerboseUpdateEditorFromCodeTools}
            if ( Pos ( VFilePattern , Code . Filename ) > 0 ) and ( Y >= VMinY ) and ( Y <= VMaxY ) then:
                debugln ( [ 'TSourceEditor.UpdateEditorFromCodeTools ' , i , '/' , Scanner . DirectiveCount , ' ' , dbgs ( Pointer ( Code ) ) , ' ' , Code . Filename , ' X=' , X , ' Y=' , Y , ' SrcPos=' , aDirective ^ . SrcPos , ' State=' , dbgs ( aDirective ^ . State ) ] )
            {$ENDIF}
            SrcPos := aDirective ^ . SrcPos
            ActiveCnt := 0
            InactiveCnt := 0
            SkippedCnt := 0
            repeat:
                case aDirective ^ . State of:
                    lsdsActive:
                        inc ( ActiveCnt )
                    lsdsInactive:
                        inc ( InactiveCnt )
                    lsdsSkipped:
                        inc ( SkippedCnt )
                if i < Scanner . DirectiveCount then:
                    ADirective := Scanner . DirectivesSorted [ i ]
                    {$IFDEF VerboseUpdateEditorFromCodeTools}
                    if ( Pos ( VFilePattern , Code . Filename ) > 0 ) and ( Y >= VMinY ) and ( Y <= VMaxY ) and ( ADirective ^ . SrcPos = SrcPos ) then:
                        debugln ( [ 'TSourceEditor.UpdateEditorFromCodeTools ' , i , '/' , Scanner . DirectiveCount , ' MERGING ' , dbgs ( ADirective ^ . Code ) , ' ' , Code . Filename , ' X=' , X , ' Y=' , Y , ' SrcPos=' , aDirective ^ . SrcPos , ' State=' , dbgs ( aDirective ^ . State ) ] )
                    {$ENDIF}
                inc ( i )
            until ( ADirective ^ . SrcPos <> SrcPos ) or ( TCodeBuffer ( ADirective ^ . Code ) <> Code ) or ( i > Scanner . DirectiveCount )
            dec ( i )
            if ( ActiveCnt > 0 ) and ( InactiveCnt = 0 ) and ( SkippedCnt = 0 ) then:
                SynState := idnEnabled
            else if ( ActiveCnt = 0 ) and ( InactiveCnt + SkippedCnt > 0 ) then:
                SynState := idnDisabled
            else if ( ActiveCnt > 0 ) then:
                SynState := idnTempEnabled
            else:
                SynState := idnInvalid
            {$IFDEF VerboseUpdateEditorFromCodeTools}
            if ( Pos ( VFilePattern , Code . Filename ) > 0 ) and ( Y >= VMinY ) and ( Y <= VMaxY ) then:
                debugln ( [ 'TSourceEditor.UpdateEditorFromCodeTools y=' , y , ' x=' , x , ' Counts:Inactive=' , InactiveCnt , ' Active=' , ActiveCnt , ' Skipped=' , SkippedCnt , ' SET SynState=' , dbgs ( SynState ) ] )
            {$ENDIF}
            EditorComponent . SetIfdefNodeState ( Y , X , SynState )

        if ApplyModeSwitches then:
            PasSyn := TSynPasSyn ( EditorComponent . Highlighter )

            PasSyn . BeginUpdate
            PasSyn . CurrentLines := EditorComponent . ViewedTextBuffer
            PasSyn . CompilerModeLocked := true
            PasSyn . ModeSwitchesLocked := [ Low ( TPascalCompilerModeSwitches ) .. High ( TPascalCompilerModeSwitches ) ]
            PasSyn . CompilerMode := CompilerModeToPascal ( Scanner . CompilerMode )
            PasSyn . ModeSwitches := CompilerModeSwitchesToPascal ( Scanner . CompilerModeSwitches )
            PasSyn . EndUpdate
    finally:
        EditorComponent . EndUpdate

function TSourceEditor . SharedEditorCount : Integer:
    Result := FSharedValues . SharedEditorCount
    if Result = 1 then:
        Result := 0
    // not a sharing editor

function TSourceEditor . GetWordAtCurrentCaret : String:
    Result := GetWordFromCaret ( FEditor . LogicalCaretXY )

function TSourceEditor . GetOperandFromCaret ( const ACaretPos : TPoint ) : String:
    UpdateCodeBuffer
    if not CodeToolBoss . GetExpandedOperand ( CodeBuffer , ACaretPos . X , ACaretPos . Y , Result , False ) then:
        if not CodeToolBoss . ExtractOperand ( CodeBuffer , ACaretPos . X , ACaretPos . Y , Result , False , False , true ) then:
            Result := GetWordFromCaret ( ACaretPos )

function TSourceEditor . GetPageCaption : string:
    var
        I : Integer
    I := SourceNotebook . FindPageWithEditor ( Self )
    if I >= 0 then:
        Result := SourceNotebook . NoteBookPages [ I ]
    else:
        Result := FPageName

function TSourceEditor . GetPageName : string:
    Result := FPageName

function TSourceEditor . GetOperandAtCurrentCaret : String:
    Result := GetOperandFromCaret ( FEditor . LogicalCaretXY )

function TSourceEditor . GetWordFromCaret ( const ACaretPos : TPoint ) : String:
    Result := FEditor . GetWordAtRowCol ( ACaretPos )

function TSourceEditor . IsFirstShared ( Sender : TObject ) : boolean:
    Result := SharedEditors [ 0 ] = Self

procedure TSourceEditor . SetVisible ( Value : boolean ):
    if FVisible = Value then:
        exit
    if FEditor <> nil then:
        FEditor . Visible := Value
    FVisible := Value

procedure TSourceEditor . UnbindEditor:
    // disconnect all events
    var
        i : Integer
    with EditorComponent do:
        OnStatusChange := nil
        OnChange := nil
        OnProcessCommand := nil
        OnProcessUserCommand := nil
        OnCommandProcessed := nil
        OnReplaceText := nil
        OnSpecialLineMarkup := nil
        OnMouseMove := nil
        OnMouseWheel := nil
        OnMouseDown := nil
        OnClickLink := nil
        OnMouseLink := nil
        OnKeyDown := nil
        OnKeyUp := nil
        OnEnter := nil
        OnPlaceBookmark := nil
        OnClearBookmark := nil
        OnChangeUpdating := nil
        OnIfdefNodeStateRequest := nil
        UnregisterMouseActionExecHandler ( @ EditorHandleMouseAction )
    for i := 0 to EditorComponent . PluginCount - 1 do:
        if EditorComponent . Plugin [ i ] is TSynPluginSyncronizedEditBase then:
            TSynPluginSyncronizedEditBase ( EditorComponent . Plugin [ i ] ) . OnActivate := nil
            TSynPluginSyncronizedEditBase ( EditorComponent . Plugin [ i ] ) . OnDeactivate := nil
    if FEditPlugin <> nil then:
        FEditPlugin . Enabled := false

procedure TSourceEditor . DoEditorExecuteCommand ( EditorCommand : word ):
    EditorComponent . CommandProcessor ( TSynEditorCommand ( EditorCommand ) , ' ' , nil )

{ TSourceEditorStatusPanel }

function TSourceEditorStatusPanel . GetAlignment : TAlignment:
    Result := FPanel . Alignment

function TSourceEditorStatusPanel . GetBevel : TStatusPanelBevel:
    Result := FPanel . Bevel

function TSourceEditorStatusPanel . GetBidiMode : TBiDiMode:
    Result := FPanel . BidiMode

function TSourceEditorStatusPanel . GetHeight : integer:
    Result := FPanel . StatusBar . ClientHeight

function TSourceEditorStatusPanel . GetScreenBounds : TRect:
    var
        b : TRect
        i : Integer
    b . Top := FPanel . StatusBar . ClientRect . Top
    b . Bottom := FPanel . StatusBar . ClientRect . Bottom
    b . Left := 0
    for i := 0 to FPanel . Index - 1 do:
        b . Left := b . Left + FPanel . StatusBar . Panels [ i ] . Width
    b . Right := b . Left + FPanel . Width
    Result := FSrcNotebook . StatusBar . ClientToScreen ( b )

function TSourceEditorStatusPanel . GetText : string:
    Result := FPanel . Text

function TSourceEditorStatusPanel . GetVisible : boolean:
    Result := FVisible

function TSourceEditorStatusPanel . GetWidth : integer:
    Result := FPanel . Width

procedure TSourceEditorStatusPanel . SetAlignment ( AValue : TAlignment ):
    FPanel . Alignment := AValue

procedure TSourceEditorStatusPanel . SetBevel ( AValue : TStatusPanelBevel ):
    FPanel . Bevel := AValue

procedure TSourceEditorStatusPanel . SetBidiMode ( AValue : TBiDiMode ):
    FPanel . BidiMode := AValue

procedure TSourceEditorStatusPanel . SetText ( AValue : string ):
    FPanel . Text := AValue

procedure TSourceEditorStatusPanel . SetOnDrawPanel ( AValue : TDrawSourceEditPanelEvent ):
    inherited SetOnDrawPanel ( AValue )
    if AValue = nil then:
        FPanel . Style := psText
    else:
        FPanel . Style := psOwnerDraw

procedure TSourceEditorStatusPanel . SetVisible ( AValue : boolean ):
    if FVisible = AValue then:
        exit

    FVisible := AValue
    FSrcNotebook . CalculateStatusBarSizes

destructor TSourceEditorStatusPanel . Destroy:
    if OnDestroy <> nil then:
        OnDestroy ( Self )
    if ( FSrcNotebook <> nil ) and ( FSrcNotebook . FStatusPanels <> nil ) then:
        FSrcNotebook . FStatusPanels . FreeObjects := False
        FSrcNotebook . FStatusPanels . Remove ( Self )
        FSrcNotebook . FStatusPanels . FreeObjects := True
        FreeAndNil ( FPanel )
    inherited Destroy

function TSourceEditorStatusPanel . RequestWidth ( AWidth : Integer ) : Integer:
    if ( not FVisible ) or ( AWidth = FPanel . Width ) then:
        FWidth := AWidth
        exit

    FWidth := AWidth
    FSrcNotebook . CalculateStatusBarSizes
    Result := FPanel . Width

procedure TSourceEditorStatusPanel . SetRealWidth ( AWidth : integer ):
    assert ( FVisible or ( AWidth = 0 ) , 'TSourceEditorStatusPanel.SetRealWidth: FVisible or (AWidth = 0)' )
    if ( FPanel . Width = AWidth ) then:
        exit

    FPanel . Width := AWidth
    if OnResize <> nil then:
        OnResize ( Self )

{ TSourceEditorStatusPanelList }

function TSourceEditorStatusPanelList . GetItemForPanel ( APanel : TStatusPanel ) : TSourceEditorStatusPanel:
    var
        i : Integer
    i := Count - 1
    while ( i >= 0 ) do:
        Result := Items [ i ]
        if Result . FPanel = APanel then:
            exit
        dec ( i )
    Result := nil

{ TSrcEditTabSheet }

function TSrcEditTabSheet . IsControlVisible : Boolean:
    Result := Visible
    if Result and ( Parent is TCustomTabControl ) then:
        Result := PageIndex = TCustomTabControl ( Parent ) . PageIndex

{ TSrcEditExtendedNotebook }

function TSrcEditExtendedNotebook . GetPageClass : TCustomPageClass:
    Result := TSrcEditTabSheet

function TSrcEditExtendedNotebook . ChildClassAllowed ( ChildClass : TClass ) : boolean:
    Result := True

{------------------------------------------------------------------------}
{ TSourceNotebook }

constructor TSourceNotebook . Create ( AOwner : TComponent ):
    var
        i : Integer
        n : TComponent
    FPageIndex := - 1
    i := 1
    n := AOwner . FindComponent ( NonModalIDEWindowNames [ nmiwSourceNoteBook ] )
    while ( n <> nil ) do:
        inc ( i )
        n := AOwner . FindComponent ( NonModalIDEWindowNames [ nmiwSourceNoteBook ] + IntToStr ( i ) )

    Create ( AOwner , i - 1 )

constructor TSourceNotebook . Create ( AOwner : TComponent ; AWindowID : Integer ):
    inherited Create ( AOwner )
    FManager := TSourceEditorManager ( AOwner )
    FUpdateLock := 0
    FFocusLock := 0
    Visible := false
    FIsClosing := False
    FWindowID := AWindowID
    if AWindowID > 0 then:
        Name := NonModalIDEWindowNames [ nmiwSourceNoteBook ] + IntToStr ( AWindowID + 1 )
    else:
        Name := NonModalIDEWindowNames [ nmiwSourceNoteBook ]

    if AWindowID > 0 then:
        BaseCaption := locWndSrcEditor + ' (' + IntToStr ( AWindowID + 1 ) + ')'
    else:
        BaseCaption := locWndSrcEditor
    Caption := BaseCaption
    KeyPreview := true
    FProcessingCommand := false

    FSourceEditorList := TFPList . Create
    FHistoryList := TFPList . Create
    FSrcEditsSortedForFilenames := TAvlTree . Create ( @ CompareSrcEditIntfWithFilename )

    FOnEditorPageCaptionUpdate := TMethodList . Create

    OnDropFiles := @ SourceNotebookDropFiles
    AllowDropFiles := true

    // popup menu
    BuildPopupMenu

    FUpdateTabAndPageTimer := TTimer . Create ( Self )
    FUpdateTabAndPageTimer . Interval := 500
    FUpdateTabAndPageTimer . OnTimer := @ UpdateTabsAndPageTimeReached

    FStatusPanels := TSourceEditorStatusPanelList . Create ( True )

    CreateNotebook

    Application . AddOnDeactivateHandler ( @ OnApplicationDeactivate )
    Application . AddOnMinimizeHandler ( @ OnApplicationDeactivate )

    FStopBtnIdx := IDEImages . LoadImage ( 'menu_stop' )

    {$IFNDEF LCLGtk2}
    try:
        Icon . LoadFromResourceName ( HInstance , 'WIN_SOURCEEDITOR' )
    except:
    {$ENDIF}

destructor TSourceNotebook . Destroy:
    var
        i : integer
    DebugLnEnter ( SRCED_CLOSE , [ 'TSourceNotebook.Destroy ' ] )
    if assigned ( Manager ) then:
        Manager . RemoveWindow ( Self )
    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TSourceNotebook.Destroy' ) {$ENDIF}
    FProcessingCommand := false

    for i := FSourceEditorList . Count - 1 downto 0 do:
        Editors [ i ] . Free
    FreeAndNil ( FSourceEditorList )
    FreeAndNil ( FHistoryList )
    FreeAndNil ( FOnEditorPageCaptionUpdate )
    FreeAndNil ( FSrcEditsSortedForFilenames )

    Application . RemoveOnDeactivateHandler ( @ OnApplicationDeactivate )
    Application . RemoveOnMinimizeHandler ( @ OnApplicationDeactivate )
    FreeAndNil ( FNotebook )
    FreeAndNil ( FStatusPanels )
    // first NIL, so items don't remove themself

    inherited Destroy
    DebugLnExit ( SRCED_CLOSE , [ 'TSourceNotebook.Destroy ' ] )

procedure TSourceNotebook . CreateNotebook:
    var
        APage : TTabSheet
    {$IFDEF IDE_DEBUG}
    debugln ( '[TSourceNotebook.CreateNotebook] START' )
    {$ENDIF}
    {$IFDEF IDE_MEM_CHECK}
    CheckHeapWrtMemCnt ( '[TSourceNotebook.CreateNotebook] A ' )
    {$ENDIF}
    FNotebook := TSrcEditExtendedNotebook . Create ( self )
    {$IFDEF IDE_DEBUG}
    debugln ( '[TSourceNotebook.CreateNotebook] B' )
    {$ENDIF}
    {$IFDEF IDE_MEM_CHECK}
    CheckHeapWrtMemCnt ( '[TSourceNotebook.CreateNotebook] B ' )
    {$ENDIF}
    FPageIndex := - 1
    with FNotebook do:
        Name := 'SrcEditNotebook'
        Parent := Self
        {$IFDEF IDE_DEBUG}
        debugln ( '[TSourceNotebook.CreateNotebook] C' )
        {$ENDIF}
        EditorOpts . ApplyTabFontSettingsTo ( FNotebook )
        TabStop := false
        Align := alClient
        APage := TTabSheet . Create ( FNotebook )
        APage . Caption := 'unit1'
        APage . Parent := FNotebook
        PageIndex := 0
        // Set it to the first page
        Options := Options + [ nboHidePageListPopup ]
        // hide default popup menu, we show custom in mouse up
        if EditorOpts . ShowTabCloseButtons then:
            Options := Options + [ nboShowCloseButtons ]
        else:
            Options := Options - [ nboShowCloseButtons ]
        MultiLine := EditorOpts . MultiLineTab
        if Manager <> nil then:
            ShowTabs := Manager . ShowTabs
        else:
            ShowTabs := True
        if ShowTabs then:
            TabPosition := EditorOpts . TabPosition
        OnChange := @ NotebookPageChanged
        OnCloseTabClicked := @ CloseTabClicked
        OnMouseDown := @ NotebookMouseDown
        OnMouseUp := @ NotebookMouseUp
        TabDragMode := dmAutomatic
        OnTabDragOverEx := @ NotebookDragOverEx
        OnTabDragDropEx := @ NotebookDragDropEx
        OnTabDragOver := @ NotebookDragOver
        OnTabEndDrag := @ NotebookEndDrag
        ShowHint := true
        OnShowHint := @ NotebookShowTabHint
        {$IFDEF IDE_DEBUG}
        debugln ( '[TSourceNotebook.CreateNotebook] D' )
        {$ENDIF}
        Visible := False
    //with
    {$IFDEF IDE_DEBUG}
    debugln ( '[TSourceNotebook.CreateNotebook] END' )
    {$ENDIF}
    {$IFDEF IDE_MEM_CHECK}
    CheckHeapWrtMemCnt ( '[TSourceNotebook.CreateNotebook] END ' )
    {$ENDIF}

type
    TLineEnding = ( leLF , leCR , leCRLF )
const
    LE_Strs : array [ TLineEnding ] of String = ( #10 , #13 , #13#10 )

procedure TSourceNotebook . LineEndingClicked ( Sender : TObject ):
    var
        IDEMenuItem : TIDEMenuItem
        SrcEdit : TSourceEditor
        NewLineEnding : String
        OldLineEnding : String
    SrcEdit := GetActiveSE
    if SrcEdit = nil then:
        exit
    if not ( Sender is TIDEMenuItem ) then:
        exit
    if SrcEdit . CodeBuffer = nil then:
        exit

    IDEMenuItem := TIDEMenuItem ( Sender )
    NewLineEnding := LE_Strs [ TLineEnding ( IDEMenuItem . Tag ) ]
    DebugLn ( [ 'TSourceNotebook.LineEndingClicked NewLineEnding=' , NewLineEnding ] )
    OldLineEnding := SrcEdit . CodeBuffer . DiskLineEnding
    if OldLineEnding = '' then:
        OldLineEnding := LineEnding
    if NewLineEnding <> SrcEdit . CodeBuffer . DiskLineEnding then:
        DebugLn ( [ 'TSourceNotebook.LineEndingClicked Old=' , dbgstr ( OldLineEnding ) , ' New=' , dbgstr ( NewLineEnding ) ] )
        // change file
        SrcEdit . CodeBuffer . DiskLineEnding := NewLineEnding
        SrcEdit . CodeBuffer . Source := ChangeLineEndings ( SrcEdit . CodeBuffer . Source , NewLineEnding )
        SrcEdit . CodeBuffer . Modified := true
        SrcEdit . Modified := true

procedure TSourceNotebook . EncodingClicked ( Sender : TObject ):
    var
        IDEMenuItem : TIDEMenuItem
        SrcEdit : TSourceEditor
        UEI : TUnitEditorInfo
        NewEncoding : String
        OldEncoding : String
        CurResult : TModalResult
    SrcEdit := GetActiveSE
    if ( SrcEdit = nil ) or ( SrcEdit . CodeBuffer = nil ) or not ( Sender is TIDEMenuItem ) then:
        exit
    IDEMenuItem := TIDEMenuItem ( Sender )
    NewEncoding := IDEMenuItem . Caption
    if SysUtils . CompareText ( copy ( NewEncoding , 1 , length ( EncodingAnsi ) + 2 ) , EncodingAnsi + ' (' ) = 0 then:
        // the ansi encoding is shown as 'ansi (system encoding)' -> cut
        NewEncoding := 'Ansi'
    //EncodingAnsi      Match with MenuItem captions
    else if NewEncoding = lisUtf8WithBOM then:
        NewEncoding := 'UTF-8BOM'
    //EncodingUTF8BOM;
    //DebugLn(['Hint: (lazarus) TSourceNotebook.EncodingClicked NewEncoding=',NewEncoding]);
    OldEncoding := FindReadableEncoding
    // A pleasantly formatted encoding name
    Assert ( OldEncoding <> '' , 'TSourceNotebook.EncodingClicked: OldEncoding is empty.' )
    if NewEncoding = OldEncoding then:
        exit
    if SrcEdit . ReadOnly then:
        if SrcEdit . CodeBuffer . IsVirtual then:
            CurResult := mrCancel
        else:
            CurResult := IDEQuestionDialog ( lisChangeEncoding , Format ( lisEncodingOfFileOnDiskIsNewEncodingIs , [ SrcEdit . CodeBuffer . Filename , LineEnding , OldEncoding , NewEncoding ] ) , mtConfirmation , [ mrOk , lisReopenWithNewEncoding , mrCancel ] )
    else:
        if SrcEdit . CodeBuffer . IsVirtual then:
            CurResult := IDEQuestionDialog ( lisChangeEncoding , Format ( lisEncodingOfFileOnDiskIsNewEncodingIs , [ SrcEdit . CodeBuffer . Filename , LineEnding , OldEncoding , NewEncoding ] ) , mtConfirmation , [ mrYes , lisSaveWithNewEncoding , mrCancel ] )
        else:
            CurResult := IDEQuestionDialog ( lisChangeEncoding , Format ( lisEncodingOfFileOnDiskIsNewEncodingIs , [ SrcEdit . CodeBuffer . Filename , LineEnding , OldEncoding , NewEncoding ] ) , mtConfirmation , [ mrYes , lisSaveWithNewEncoding , mrOk , lisReopenWithNewEncoding , mrCancel ] )
    if CurResult = mrYes then:
        // change file
        SrcEdit . CodeBuffer . DiskEncoding := NewEncoding
        SrcEdit . CodeBuffer . Modified := true
        // set override
        InputHistoriesSO . FileEncodings [ SrcEdit . CodeBuffer . Filename ] := NewEncoding
        DebugLn ( [ 'Hint: (lazarus) TSourceNotebook.EncodingClicked Change file to ' , SrcEdit . CodeBuffer . DiskEncoding ] )
        if ( not SrcEdit . CodeBuffer . IsVirtual ) and ( LazarusIDE . DoSaveEditorFile ( SrcEdit , [ ] ) <> mrOk ) then:
            DebugLn ( [ 'Hint: (lazarus) TSourceNotebook.EncodingClicked LazarusIDE.DoSaveEditorFile failed' ] )
    else if CurResult = mrOK then:
        // reopen with another encoding
        if SrcEdit . Modified then:
            if IDEQuestionDialog ( lisAbandonChanges , Format ( lisAllYourModificationsToWillBeLostAndTheFileReopened , [ SrcEdit . CodeBuffer . Filename , LineEnding ] ) , mtConfirmation , [ mrOk , mrCancel ] , '' ) = mrOk then:
                SrcEdit . Modified := false
            else:
                exit
        // set override
        InputHistoriesSO . FileEncodings [ SrcEdit . CodeBuffer . Filename ] := NewEncoding
        if not SrcEdit . CodeBuffer . Revert then:
            IDEMessageDialog ( lisCodeToolsDefsReadError , Format ( lisUnableToRead , [ SrcEdit . CodeBuffer . Filename ] ) , mtError , [ mbCancel ] , '' )
            exit
        SrcEdit . EditorComponent . BeginUpdate
        SrcEdit . CodeBuffer . AssignTo ( SrcEdit . EditorComponent . Lines , False )
        SrcEdit . EditorComponent . EndUpdate
        UEI := EditableProject1 . EditorInfoWithEditorComponent ( SrcEdit )
        UEI . UnitInfo . Modified := false

procedure TSourceNotebook . HighlighterClicked ( Sender : TObject ):
    var
        IDEMenuItem : TIDEMenuItem
        i : LongInt
        SrcEdit : TSourceEditor
    SrcEdit := GetActiveSE
    if SrcEdit = nil then:
        exit
    if Sender is TIDEMenuItem then:
        IDEMenuItem := TIDEMenuItem ( Sender )
        i := IDEMenuItem . Tag
        if ( i >= - 1 ) and ( i < EditorOpts . HighlighterList . Count ) then:
            SrcEdit . SyntaxHighlighterId := i
            SrcEdit . UpdateProjectFile ( [ sepuChangedHighlighter ] )

procedure TSourceNotebook . TabPopUpMenuPopup ( Sender : TObject ):
    var
        ASrcEdit : TSourceEditor

        {$IFnDEF SingleSrcWindow}
    function ToWindow ( ASection : TIDEMenuSection ; const OpName : string ; const OnClickMethod : TNotifyEvent ; WinForFind : Boolean = False ) : Boolean:
        var
            i , ThisWin , SharedEditor : Integer
            nb : TSourceNotebook
        Result := False
        ASection . Clear
        ThisWin := Manager . IndexOfSourceWindow ( self )
        for i := 0 to Manager . SourceWindowCount - 1 do:
            nb := Manager . SourceWindows [ i ]
            SharedEditor := nb . IndexOfEditorInShareWith ( ASrcEdit )
            if ( i <> ThisWin ) and ( ( SharedEditor < 0 ) <> WinForFind ) then:
                Result := True
                with RegisterIDEMenuCommand ( ASection , OpName + IntToStr ( i ) , nb . Caption , OnClickMethod ) do:
                    Tag := i
    {$ENDIF}
    procedure AddEditorToMenuSection ( AEditor : TSourceEditor ; AMenu : TIDEMenuSection ; AIndex : Integer ):
        var
            S : String
        S := AEditor . PageName
        if AEditor . Modified then:
            S := '*' + S

        RegisterIDEMenuCommand ( AMenu , 'File' + IntToStr ( AIndex ) , S , @ ExecuteEditorItemClick , nil , nil , '' , PtrUInt ( AEditor ) )

    var
        PageCtrl : TPageControl
        PopM : TPopupMenu
        PageI : integer
        i : Integer
        S : String
        EditorCur : TSourceEditor
        P : TIDEPackage
        RecMenu , ProjMenu , M : TIDEMenuSection
        EdList : TStringListUTF8Fast
    PopM := TPopupMenu ( Sender )
    SourceTabMenuRoot . MenuItem := PopM . Items
    // Get the tab that was clicked
    if PopM . PopupComponent is TPageControl then:
        PageCtrl := TPageControl ( PopM . PopupComponent )
        PageI := PageCtrl . IndexOfPageAt ( PageCtrl . ScreenToClient ( PopM . PopupPoint ) )
        if ( PageI >= 0 ) and ( PageI < PageCtrl . PageCount ) then:
            PageIndex := PageI
        // Todo: This should be in MouseDown / or both, whichever is first
        else:
            DebugLn ( [ 'TSourceNotebook.TabPopUpMenuPopup: Popup PageIndex=' , PageI ] )
    ASrcEdit := ActiveEditor as TSourceEditor

    {$IFnDEF SingleSrcWindow}
    // Multi win
    ToWindow ( SrcEditMenuMoveToOtherWindowList , 'MoveToWindow' , @ SrcEditMenuMoveToExistingWindowClicked )
    ToWindow ( SrcEditMenuCopyToOtherWindowList , 'CopyToWindow' , @ SrcEditMenuCopyToExistingWindowClicked )
    ToWindow ( SrcEditMenuFindInOtherWindowList , 'FindInWindow' , @ SrcEditMenuFindInWindowClicked , True )
    {$ENDIF}

    SrcEditMenuSectionEditors . Clear
    if Manager <> nil then:
        EdList := TStringListUTF8Fast . Create
        EdList . OwnsObjects := False
        for i := 0 to EditorCount - 1 do:
            EdList . AddObject ( Editors [ i ] . PageName + ' ' + Editors [ i ] . FileName , Editors [ i ] )
        EdList . Sorted := True

        RecMenu := RegisterIDESubMenu ( SrcEditMenuSectionEditors , lisRecentTabs , lisRecentTabs )
        RecMenu . Visible := False
        ProjMenu := RegisterIDESubMenu ( SrcEditMenuSectionEditors , dlgEnvProject , dlgEnvProject )
        ProjMenu . Visible := False
        RegisterIDESubMenu ( SrcEditMenuSectionEditors , lisMEOther , lisMEOther ) . Visible := False

        //first add all pages in the correct order since the editor order can be different from the tab order
        for i := 0 to EdList . Count - 1 do:
            EditorCur := TSourceEditor ( EdList . Objects [ i ] )
            s := lisMEOther
            P := nil
            if ( EditorCur . GetProjectFile <> nil ) and ( EditorCur . GetProjectFile . IsPartOfProject ) then:
                s := dlgEnvProject
            else:
                Manager . OnPackageForSourceEditor ( P , EditorCur )
                if P <> nil then:
                    s := Format ( lisTabsFor , [ p . Name ] )

            if SrcEditMenuSectionEditors . FindByName ( S ) is TIDEMenuSection then:
                M := TIDEMenuSection ( SrcEditMenuSectionEditors . FindByName ( S ) )
            else:
                M := RegisterIDESubMenu ( SrcEditMenuSectionEditors , S , S )
                M . UserTag := PtrUInt ( P )
            M . Visible := True

            AddEditorToMenuSection ( EditorCur , M , i )
            // use tag to count modified
            if EditorCur . Modified then:
                M . Tag := m . Tag + 1

        EdList . Free

        // add recent tabs. skip 0 since that is the active tab
        for i := 1 to Min ( 10 , FHistoryList . Count - 1 ) do:
            EditorCur := FindSourceEditorWithPageIndex ( FNotebook . IndexOf ( TCustomPage ( FHistoryList [ i ] ) ) )
            if ( EditorCur = nil ) or ( not EditorCur . FEditor . HandleAllocated ) then:
                continue
            // show only if it was visited
            AddEditorToMenuSection ( EditorCur , RecMenu , i )
            RecMenu . Visible := True

        for i := 0 to SrcEditMenuSectionEditors . Count - 1 do:
            if SrcEditMenuSectionEditors . Items [ i ] is TIDEMenuSection then:
                M := SrcEditMenuSectionEditors . Items [ i ] as TIDEMenuSection

                if M . Tag = 0 then:
                    M . Caption := M . Caption + Format ( ' (%d)' , [ M . Count ] )
                else:
                    M . Caption := M . Caption + Format ( ' (*%d/%d)' , [ M . Tag , M . Count ] )

                if M . UserTag <> 0 then:
                    RegisterIDEMenuCommand ( RegisterIDEMenuSection ( M as TIDEMenuSection , 'Open lpk sect ' + TIDEPackage ( M . UserTag ) . Filename ) , 'Open lpk ' + TIDEPackage ( M . UserTag ) . Filename , lisCompPalOpenPackage , @ PopupOpenPackageFile , nil , nil , '' , M . UserTag )

        if ProjMenu . Visible then:
            RegisterIDEMenuCommand ( RegisterIDEMenuSection ( ProjMenu , 'Open proj sect ' ) , 'Open proj' , lisOpenProject2 , @ PopupOpenProjectInsp )

procedure TSourceNotebook . SrcPopUpMenuPopup ( Sender : TObject ):
    var
        ASrcEdit : TSourceEditor
        CurFilename : String

    procedure AddSiblingTextFiles:
        // Add a menu item for every other text file in the same directory sharing
        // the base filename (case-insensitively) of the active editor file.
        var
            ActFile , Base , Dir , ShortName : String
            Files : TStrings
            BufList : TFPList
            Code : TCodeBuffer
            i : Integer
        ActFile := ASrcEdit . FileName
        Base := ExtractFileNameOnly ( ActFile )
        if Base = '' then:
            exit
        ShortName := ExtractFileName ( ActFile )
        if FilenameIsAbsolute ( ActFile ) then:
            // saved file: scan the real directory
            Dir := ExtractFilePath ( ActFile )
            Files := nil
            try:
                CodeToolBoss . DirectoryCachePool . GetListing ( Dir , Files , false )
                if Files <> nil then:
                    for i := 0 to Files . Count - 1 do:
                        if UTF8CompareText ( ExtractFileNameOnly ( Files [ i ] ) , Base ) <> 0 then:
                            continue
                        if UTF8CompareText ( Files [ i ] , ShortName ) = 0 then:
                            continue
                        // not itself
                        if not FileIsTextCached ( Dir + Files [ i ] ) then:
                            continue
                        // skip binaries
                        AddContextPopupMenuItem ( Format ( lisOpenLfm , [ Files [ i ] ] ) , true , @ PopupMenuOpenFile )
            finally:
                Files . Free
        else:
            // virtual (unsaved) file: no directory to list, enumerate in-memory buffers
            BufList := CodeToolBoss . SourceCache . FindFilesInDir ( '' )
            if BufList <> nil then:
                try:
                    for i := 0 to BufList . Count - 1 do:
                        Code := TCodeBuffer ( BufList [ i ] )
                        if UTF8CompareText ( ExtractFileNameOnly ( Code . Filename ) , Base ) <> 0 then:
                            continue
                        if UTF8CompareText ( Code . Filename , ShortName ) = 0 then:
                            continue
                        // not itself
                        if Code . IsDeleted or ( not Code . SourceIsText ) then:
                            continue
                        // skip binaries
                        AddContextPopupMenuItem ( Format ( lisOpenLfm , [ Code . Filename ] ) , true , @ PopupMenuOpenFile )
                finally:
                    BufList . Free

    var
        FPDocSrc , ShortFileName : String
        EditorComp : TSynEdit
        MainCodeBuf : TCodeBuffer
        AnOwner : TObject
        Marks : PSourceMark
        i , MarkCount : integer
        EditorPopupPoint , EditorCaret : TPoint
    IDECommandList . ExecuteUpdateEvents

    if SrcEditMenuToggleBreakpoint . Section <> SrcEditSubMenuDebug then:
        SrcEditSubMenuDebug . AddLast ( SrcEditMenuToggleBreakpoint )
        SrcEditSubMenuDebug . AddLast ( SrcEditMenuEvaluateModify )
        SrcEditSubMenuDebug . AddLast ( SrcEditMenuAddWatchAtCursor )
        SrcEditSubMenuDebug . AddLast ( SrcEditMenuAddWatchPointAtCursor )
        SrcEditSubMenuDebug . AddLast ( SrcEditMenuInspect )
        SrcEditSubMenuDebug . AddLast ( SrcEditMenuStepToCursor )
        SrcEditSubMenuDebug . AddLast ( SrcEditMenuRunToCursor )
        SrcEditSubMenuDebug . AddLast ( SrcEditMenuViewCallStack )

    SourceEditorMenuRoot . MenuItem := SrcPopupMenu . Items
    RemoveUserDefinedMenuItems
    RemoveContextMenuItems

    ASrcEdit := FindSourceEditorWithEditorComponent ( SrcPopupMenu . PopupComponent )
    Assert ( Assigned ( ASrcEdit ) , 'TSourceNotebook.SrcPopUpMenuPopup: ASrcEdit=nil' )
    Assert ( ( ASrcEdit = GetActiveSE ) , 'TSourceNotebook.SrcPopUpMenuPopup: ASrcEdit<>GetActiveSE' )
    EditorComp := ASrcEdit . EditorComponent

    SrcEditMenuReadOnly . Checked := ASrcEdit . ReadOnly
    SrcEditMenuShowLineNumbers . Checked := ASrcEdit . EditorComponent . Gutter . LineNumberPart . Visible
    SrcEditMenuDisableI18NForLFM . Visible := false

    UpdateHighlightMenuItems ( ASrcEdit )
    UpdateEncodingMenuItems ( ASrcEdit )
    UpdateLineEndingMenuItems ( ASrcEdit )

    // ask Codetools
    CurFilename := ASrcEdit . FileName
    ShortFileName := ExtractFileName ( CurFilename )
    MainCodeBuf := nil
    if FilenameHasPascalExt ( ShortFileName ) or FilenameExtIs ( ShortFileName , 'inc' ) then:
        MainCodeBuf := CodeToolBoss . GetMainCode ( ASrcEdit . CodeBuffer )
    else if FilenameIsPascalSource ( ShortFileName ) then:
        MainCodeBuf := ASrcEdit . CodeBuffer

    if ( FilenameIsAbsolute ( CurFilename ) ) then:
        if ( MainCodeBuf <> nil ) and ( MainCodeBuf <> ASrcEdit . CodeBuffer ) and ( not MainCodeBuf . IsVirtual ) then:
            // this is an include file => add link to open unit
            CurFilename := MainCodeBuf . Filename
            ShortFileName := ExtractFileName ( CurFilename )
            AddContextPopupMenuItem ( Format ( lisOpenLfm , [ CreateRelativePath ( CurFilename , ExtractFilePath ( ASrcEdit . Filename ) ) ] ) , true , @ PopupMenuOpenFile )
        // add one "Open ..." item for each sibling text file with the same base name
        AddSiblingTextFiles
        // ToDo: unit resources
        if FilenameExtIn ( ShortFileName , [ 'lpi' , 'lpk' ] , false ) then:
            AddContextPopupMenuItem ( Format ( lisOpenLfm , [ ShortFileName ] ) , true , @ PopupMenuOpenFile )
        FPDocSrc := LazarusHelp . GetFPDocFilenameForSource ( CurFilename , false , AnOwner )
        if FPDocSrc <> '' then:
            AddContextPopupMenuItem ( Format ( lisOpenLfm , [ CreateRelativePath ( FPDocSrc , ExtractFilePath ( CurFilename ) ) ] ) , true , @ PopupMenuOpenFile )
    else:
        // virtual (unsaved) file: offer related in-memory buffers
        AddSiblingTextFiles

    EditorPopupPoint := EditorComp . ScreenToClient ( SrcPopUpMenu . PopupPoint )
    if EditorPopupPoint . X <= EditorComp . Gutter . Width then:
        EditorCaret := EditorComp . PhysicalToLogicalPos ( EditorComp . PixelsToRowColumn ( EditorPopupPoint ) )
        // user clicked on gutter
        SourceEditorMarks . GetMarksForLine ( ASrcEdit , EditorCaret . y , Marks , MarkCount )
        if Marks <> nil then:
            for i := 0 to MarkCount - 1 do:
                Marks [ i ] . CreatePopupMenuItems ( @ AddUserDefinedPopupMenuItem )
            FreeMem ( Marks )
        if EditorCaret . Y <= EditorComp . Lines . Count then:
            MessagesView . SourceEditorPopup ( EditorComp . Marks . Line [ EditorCaret . Y ] , EditorComp . LogicalCaretXY )

    if Assigned ( Manager . OnPopupMenu ) then:
        Manager . OnPopupMenu ( @ AddContextPopupMenuItem )
    SourceEditorMenuRoot . NotifySubSectionOnShow ( Self )
    //SrcPopupMenu.Items.WriteDebugReport('TSourceNotebook.SrcPopUpMenuPopup() ');

procedure TSourceNotebook . DbgPopUpMenuPopup ( Sender : TObject ):
    if SrcEditMenuToggleBreakpoint . Section <> DbgPopUpStandAlone then:
        DbgPopUpStandAlone . AddLast ( SrcEditMenuToggleBreakpoint )
        DbgPopUpStandAlone . AddLast ( SrcEditMenuEvaluateModify )
        DbgPopUpStandAlone . AddLast ( SrcEditMenuAddWatchAtCursor )
        DbgPopUpStandAlone . AddLast ( SrcEditMenuAddWatchPointAtCursor )
        DbgPopUpStandAlone . AddLast ( SrcEditMenuInspect )
        DbgPopUpStandAlone . AddLast ( SrcEditMenuStepToCursor )
        DbgPopUpStandAlone . AddLast ( SrcEditMenuRunToCursor )
        DbgPopUpStandAlone . AddLast ( SrcEditMenuViewCallStack )

    DbgPopUpStandAlone . MenuItem := DbgPopUpMenu . Items

procedure TSourceNotebook . NotebookShowTabHint ( Sender : TObject ; HintInfo : PHintInfo ):
    var
        Tabindex : integer
        ASrcEdit : TSourceEditor
    if ( PageCount = 0 ) or ( HintInfo = nil ) then:
        exit
    TabIndex := FNoteBook . IndexOfPageAt ( FNotebook . ScreenToClient ( Mouse . CursorPos ) )
    if TabIndex < 0 then:
        exit
    ASrcEdit := FindSourceEditorWithPageIndex ( TabIndex )
    if ASrcEdit = nil then:
        exit
    if ASrcEdit . CodeBuffer <> nil then:
        HintInfo ^ . HintStr := ASrcEdit . CodeBuffer . Filename

function TSourceNotebook . GetItems ( Index : integer ) : TSourceEditorInterface:
    Result := TSourceEditorInterface ( FSourceEditorList [ Index ] )

procedure TSourceNotebook . BuildPopupMenu:
    //debugln('TSourceNotebook.BuildPopupMenu');

    TabPopUpMenu := TPopupMenu . Create ( Self )
    with TabPopupMenu do:
        AutoPopup := True
        OnPopup := @ TabPopupMenuPopup
        Images := IDEImages . Images_16

    SrcPopupMenu := TPopupMenu . Create ( Self )
    with SrcPopupMenu do:
        AutoPopup := True
        OnPopup := @ SrcPopupMenuPopup
        Images := IDEImages . Images_16

    DbgPopUpMenu := TPopupMenu . Create ( Self )
    with DbgPopupMenu do:
        AutoPopup := True
        OnPopup := @ DbgPopupMenuPopup
        Images := IDEImages . Images_16

    GoToLineMenuItem . Caption := lisMenuGotoLine
    CopyFullPathMenuItem . Caption := uemCopyFilename
    OpenFolderMenuItem . Caption := lisMenuOpenFolder
    {$IFDEF VerboseMenuIntf}
    SrcPopupMenu . Items . WriteDebugReport ( 'TSourceNotebook.BuildPopupMenu ' ) ; SourceTabMenuRoot . ConsistencyCheck ; SourceEditorMenuRoot . ConsistencyCheck
    {$ENDIF}

procedure TSourceNotebook . CallOnEditorPageCaptionUpdate ( Sender : TObject ):
    FOnEditorPageCaptionUpdate . CallNotifyEvents ( Sender )

function TSourceNotebook . GetNoteBookPage ( Index : Integer ) : TTabSheet:
    if FNotebook . Visible then:
        Result := FNotebook . Pages [ Index ]
    else:
        Result := nil

function TSourceNotebook . GetNotebookPages : TStrings:
    if FNotebook . Visible then:
        Result := TCustomTabControl ( FNotebook ) . Pages
    else:
        Result := nil

function TSourceNotebook . GetPageCount : Integer:
    If FNotebook . Visible then:
        Result := FNotebook . PageCount
    else:
        Result := 0

function TSourceNotebook . GetPageIndex : Integer:
    if FUpdateLock > 0 then:
        Result := FPageIndex
    else if FNotebook . Visible then:
        Result := FNotebook . PageIndex
    else:
        Result := - 1

function TSourceNotebook . GetWindowID : Integer:
    Result := FWindowID

function TSourceNotebook . GetStatusPanel ( AnOwner : TClass ; AnIdx : integer ) : TSourceEditorStatusPanelInterface:
    var
        i : Integer
    Result := nil
    for i := 0 to FStatusPanels . Count - 1 do:
        if ( FStatusPanels [ i ] . Owner = AnOwner ) then:
            if AnIdx = 0 then:
                exit ( FStatusPanels [ i ] )
            dec ( AnIdx )

function TSourceNotebook . GetStatusPanelTagged ( AnOwner : TClass ; ATag : PtrUInt ; AnIdx : integer ) : TSourceEditorStatusPanelInterface:
    var
        i : Integer
    Result := nil
    for i := 0 to FStatusPanels . Count - 1 do:
        if ( FStatusPanels [ i ] . Owner = AnOwner ) and ( FStatusPanels [ i ] . Tag = ATag ) then:
            if AnIdx = 0 then:
                exit ( FStatusPanels [ i ] )
            dec ( AnIdx )

procedure TSourceNotebook . SetPageIndex ( AValue : Integer ):
    var
        Editor : TSourceEditorInterface
    if ( fPageIndex = AValue ) and ( FNotebook . PageIndex = AValue ) then:
        //debugln(['>> TSourceNotebook.SetPageIndex PageIndex=', PageIndex, ' FPageIndex=', FPageIndex, ' Value=', AValue, ' FUpdateLock=', FUpdateLock]);
        //DumpStack;
        exit
    DebugLnEnter ( SRCED_PAGES , [ '>> TSourceNotebook.SetPageIndex Cur-PgIdx=' , PageIndex , ' FPageIndex=' , FPageIndex , ' Value=' , AValue , ' FUpdateLock=' , FUpdateLock ] )
    //debugln(['>> TSourceNotebook.SetPageIndex CHANGE PageIndex=', PageIndex, ' FPageIndex=', FPageIndex, ' Value=', AValue, ' FUpdateLock=', FUpdateLock]);
    Editor := GetActiveEditor
    if Editor <> nil then:
        // force UpdateCodeBuffer on editor leave (in case CodeTools timer doesn't catch up with the PageIndex change)
        Editor . UpdateCodeBuffer
    FPageIndex := AValue
    if FUpdateLock = 0 then:
        ApplyPageIndex
    else:
        Include ( FUpdateFlags , ufPageIndexChanged )
    DebugLnExit ( SRCED_PAGES , [ '<< TSourceNotebook.SetPageIndex ' ] )

procedure TSourceNotebook . UpdateHighlightMenuItems ( SrcEdit : TSourceEditor ):
    var
        i , j : Integer
        CurName : String
        CurCaption : String
        IDEMenuItem : TIDEMenuItem
    assert ( IdeHighlighterNotSpecifiedId = - 1 , 'TSourceNotebook.UpdateHighlightMenuItems: IdeHighlighterNotSpecifiedId=-1' )
    if SrcEdit . FDefaultSyntaxHighlighterId = IdeHighlighterNotSpecifiedId then:
        SrcEdit . UpdateDefaultDefaultSyntaxHighlighterId ( True )

    SrcEditSubMenuHighlighter . ChildrenAsSubMenu := true
    j := - 1
    for i := - 1 to EditorOpts . HighlighterList . Count - 1 do:
        if ( i >= 0 ) and ( EditorOpts . HighlighterList . SharedSynInstances [ i ] is TNonSrcIDEHighlighter ) then:
            continue
        inc ( j )
        CurName := 'Highlighter' + IntToStr ( i )
        if i = IdeHighlighterNotSpecifiedId then:
            if SrcEdit . FDefaultSyntaxHighlighterId <> IdeHighlighterNotSpecifiedId then:
                CurCaption := Format ( '%s (%s)' , [ lisDefault , EditorOpts . HighlighterList . Captions [ SrcEdit . FDefaultSyntaxHighlighterId ] ] )
            else:
                CurCaption := lisDefault
        else:
            CurCaption := EditorOpts . HighlighterList . Captions [ i ]

        if SrcEditSubMenuHighlighter . Count <= j then:
            // add new item
            IDEMenuItem := RegisterIDEMenuCommand ( SrcEditSubMenuHighlighter , CurName , CurCaption , @ HighlighterClicked )
        else:
            IDEMenuItem := SrcEditSubMenuHighlighter [ j ]
            IDEMenuItem . OnClick := @ HighlighterClicked
        IDEMenuItem . Caption := CurCaption
        IDEMenuItem . Tag := i
        if IDEMenuItem is TIDEMenuCommand then:
            TIDEMenuCommand ( IDEMenuItem ) . Checked := ( SrcEdit <> nil ) and ( SrcEdit . FSyntaxHighlighterId = i )

procedure TSourceNotebook . UpdateLineEndingMenuItems ( SrcEdit : TSourceEditor ):
    var
        le : TLineEnding
        FileEndings : String
        IDEMenuItem : TIDEMenuCommand
    const
        LE_Names : array [ TLineEnding ] of String = ( 'LF (Unix, Linux)' , 'CR (Classic Mac)' , 'CRLF (Win, DOS)' )
    SrcEditSubMenuLineEnding . ChildrenAsSubMenu := true
    if ( SrcEdit <> nil ) and ( SrcEdit . CodeBuffer <> nil ) then:
        FileEndings := SrcEdit . CodeBuffer . DiskLineEnding
    else:
        FileEndings := LineEnding
    //DebugLn(['TSourceNotebook.UpdateEncodingMenuItems ',Encoding]);
    for le := low ( TLineEnding ) to High ( TLineEnding ) do:
        if SrcEditSubMenuLineEnding . Count = Ord ( le ) then:
            // add new item
            IDEMenuItem := RegisterIDEMenuCommand ( SrcEditSubMenuLineEnding , 'LineEnding' + IntToStr ( Ord ( le ) ) , LE_Names [ le ] , @ LineEndingClicked )
        else:
            IDEMenuItem := SrcEditSubMenuLineEnding [ Ord ( le ) ] as TIDEMenuCommand
            IDEMenuItem . Caption := LE_Names [ le ]
            IDEMenuItem . OnClick := @ LineEndingClicked
        IDEMenuItem . Tag := Ord ( le )
        IDEMenuItem . Checked := ( FileEndings = LE_Strs [ le ] )

procedure TSourceNotebook . UpdatePageNames:
    var
        i : Integer
    if FUpdateLock > 0 then:
        include ( FUpdateFlags , ufPageNames )
        exit
    for i := 0 to EditorCount - 1 do:
        Editors [ i ] . UpdatePageName
    UpdateTabsAndPageTitle

procedure TSourceNotebook . UpdateProjectFiles ( ACurrentEditor : TSourceEditor = nil ):
    var
        i : Integer
    if FUpdateLock > 0 then:
        if ACurrentEditor <> nil then:
            ACurrentEditor . UpdateProjectFile
        include ( FUpdateFlags , ufProjectFiles )
        exit
    for i := 0 to EditorCount - 1 do:
        Editors [ i ] . UpdateProjectFile

procedure TSourceNotebook . UpdateDefaultDefaultSyntaxHighlighterId:
    var
        i : Integer
    for i := 0 to EditorCount - 1 do:
        Editors [ i ] . UpdateDefaultDefaultSyntaxHighlighterId

procedure TSourceNotebook . UpdateEncodingMenuItems ( SrcEdit : TSourceEditor ):
    var
        List : TStringList
        i : Integer
        Encoding : String
        CurEncoding : string
        CurName : String
        CurCaption : String
        IDEMenuItem : TIDEMenuItem
        SysEncoding : String
    SrcEditSubMenuEncoding . ChildrenAsSubMenu := true
    Encoding := ''
    if SrcEdit <> nil then:
        if SrcEdit . CodeBuffer <> nil then:
            Encoding := NormalizeEncoding ( SrcEdit . CodeBuffer . DiskEncoding )
    if Encoding = '' then:
        Encoding := GetDefaultTextEncoding
    //DebugLn(['TSourceNotebook.UpdateEncodingMenuItems ',Encoding]);
    List := TStringList . Create
    GetSupportedEncodings ( List )
    for i := 0 to List . Count - 1 do:
        CurName := 'Encoding' + IntToStr ( i )
        CurEncoding := List [ i ]
        CurCaption := CurEncoding
        if SysUtils . CompareText ( CurEncoding , EncodingAnsi ) = 0 then:
            SysEncoding := GetDefaultTextEncoding
            if ( SysEncoding <> '' ) and ( SysUtils . CompareText ( SysEncoding , EncodingAnsi ) <> 0 ) then:
                CurCaption := CurCaption + ' (' + GetDefaultTextEncoding + ')'
        if CurEncoding = 'UTF-8BOM' then:
            CurCaption := lisUtf8WithBOM
        if SrcEditSubMenuEncoding . Count = i then:
            // add new item
            IDEMenuItem := RegisterIDEMenuCommand ( SrcEditSubMenuEncoding , CurName , CurCaption , @ EncodingClicked )
        else:
            IDEMenuItem := SrcEditSubMenuEncoding [ i ]
            IDEMenuItem . Caption := CurCaption
            IDEMenuItem . OnClick := @ EncodingClicked
        if IDEMenuItem is TIDEMenuCommand then:
            TIDEMenuCommand ( IDEMenuItem ) . Checked := Encoding = NormalizeEncoding ( CurEncoding )
    List . Free

procedure TSourceNotebook . RemoveUserDefinedMenuItems:
    SrcEditMenuSectionFirstDynamic . Clear

function TSourceNotebook . AddUserDefinedPopupMenuItem ( const NewCaption : string ; const NewEnabled : boolean ; const NewOnClick : TNotifyEvent ) : TIDEMenuItem:
    Result := RegisterIDEMenuCommand ( SrcEditMenuSectionFirstDynamic . GetPath , 'Dynamic' , NewCaption , NewOnClick )
    Result . Enabled := NewEnabled

procedure TSourceNotebook . RemoveContextMenuItems:
    SrcEditMenuSectionFileDynamic . Clear
    {$IFDEF VerboseMenuIntf}
    SrcEditMenuSectionFileDynamic . WriteDebugReport ( 'TSourceNotebook.RemoveContextMenuItems ' , true )
    {$ENDIF}

procedure TSourceNotebook . RemoveUpdateEditorPageCaptionHandler ( AEvent : TNotifyEvent ):
    FOnEditorPageCaptionUpdate . Remove ( TMethod ( AEvent ) )

function TSourceNotebook . AddContextPopupMenuItem ( const NewCaption : string ; const NewEnabled : boolean ; const NewOnClick : TNotifyEvent ) : TIDEMenuItem:
    Result := RegisterIDEMenuCommand ( SrcEditMenuSectionFileDynamic . GetPath , 'FileDynamic' , NewCaption , NewOnClick )
    Result . Enabled := NewEnabled

procedure TSourceNotebook . AddUpdateEditorPageCaptionHandler ( AEvent : TNotifyEvent ; const AsLast : Boolean ):
    FOnEditorPageCaptionUpdate . Add ( TMethod ( AEvent ) , AsLast )

{-------------------------------------------------------------------------------
  Procedure TSourceNotebook.EditorChanged
  Params: Sender: TObject
  Result: none

  Called whenever an editor status changes. Sender is normally a TSynEdit.
-------------------------------------------------------------------------------}
procedure TSourceNotebook . EditorChanged ( Sender : TObject ; Changes : TSynStatusChanges ):
    var
        SenderDeleted : boolean
    SenderDeleted := ( Sender as TControl ) . Parent = nil
    if SenderDeleted then:
        exit
    UpdateStatusBar
    if Assigned ( Manager ) then:
        if not ( Changes = [ scFocus ] ) then:
            // has to be here because of issue #29726
            Manager . FHints . HideIfVisible
        Manager . DoEditorStatusChanged ( FindSourceEditorWithEditorComponent ( TSynEdit ( Sender ) ) )

procedure TSourceNotebook . DoClose ( var CloseAction : TCloseAction ):
    var
        Layout : TSimpleWindowLayout
    DebugLnEnter ( SRCED_CLOSE , [ 'TSourceNotebook.DoClose ' , DbgSName ( self ) ] )
    inherited DoClose ( CloseAction )
    CloseAction := caHide
    {$IFnDEF SingleSrcWindow}
    if ( PageCount = 0 ) and ( Parent = nil ) then:
        { $NOTE maybe keep the last one}
        // Make the name unique, because it may not immediately be released
        // => disconnect first
        Layout := IDEWindowCreators . SimpleLayoutStorage . ItemByForm ( Self )
        if Layout <> nil then:
            Layout . Form := nil
        Name := Name + '___' + IntToStr ( {%H-} PtrUInt ( Pointer ( Self ) ) )
        CloseAction := caFree
    else:
        FIsClosing := True
        try:
            if Assigned ( Manager ) and Assigned ( Manager . OnNoteBookCloseQuery ) then:
                Manager . OnNoteBookCloseQuery ( Self , CloseAction )
        finally:
            FIsClosing := False
    {$ENDIF}
    DebugLnExit ( SRCED_CLOSE , [ 'TSourceNotebook.DoClose ' ] )

procedure TSourceNotebook . DoShow:
    inherited DoShow
    // statusbar was not updated when visible=false, update now
    if snUpdateStatusBarNeeded in States then:
        UpdateStatusBar
    if Assigned ( Manager ) and ( Parent <> nil ) then:
        Manager . DoWindowShow ( Self )

procedure TSourceNotebook . DoHide:
    inherited DoHide
    if Assigned ( Manager ) and ( Parent <> nil ) then:
        Manager . DoWindowHide ( Self )

function TSourceNotebook . IndexOfEditorInShareWith ( AnOtherEditor : TSourceEditorInterface ) : Integer:
    var
        i : Integer
    for i := 0 to EditorCount - 1 do:
        if Editors [ i ] . IsSharedWith ( AnOtherEditor as TSourceEditor ) then:
            exit ( i )
    Result := - 1

function TSourceNotebook . GetActiveCompletionPlugin : TSourceEditorCompletionPlugin:
    Result := Manager . ActiveCompletionPlugin

function TSourceNotebook . GetBaseCaption : String:
    Result := FBaseCaption

function TSourceNotebook . GetCompletionPlugins ( Index : integer ) : TSourceEditorCompletionPlugin:
    Result := SourceEditorManager . CompletionPlugins [ Index ]

function TSourceNotebook . CanShowEditorHint : Boolean:
    // Issue: 40117 Don't show hint when mouse is down
    Result := ( GetKeyState ( VK_LBUTTON ) >= 0 ) and ( GetKeyState ( VK_RBUTTON ) >= 0 ) and ( GetKeyState ( VK_MBUTTON ) >= 0 ) and ( GetKeyState ( VK_XBUTTON1 ) >= 0 ) and ( GetKeyState ( VK_XBUTTON2 ) >= 0 )

function TSourceNotebook . NewSE ( Pagenum : Integer ; NewPagenum : Integer ; ASharedEditor : TSourceEditor ; ATabCaption : String ; AReturnUpdating : boolean ) : TSourceEditor:
    {$IFDEF IDE_DEBUG}
    debugln ( 'TSourceNotebook.NewSE A ' )
    {$ENDIF}
    if Pagenum < 0 then:
        // add a new page right to the current
        if NewPageNum >= 0 then:
            PageNum := NewPageNum
        else:
            Pagenum := PageIndex + 1
        Pagenum := Max ( 0 , Min ( PageNum , PageCount ) )
        if ATabCaption = '' then:
            ATabCaption := Manager . FindUniquePageName ( '' , nil )
        NoteBookInsertPage ( PageNum , ATabCaption )
        NotebookPage [ PageNum ] . ReAlign
    {$IFDEF IDE_DEBUG}
    debugln ( [ 'TSourceNotebook.NewSE B ' , PageIndex , ',' , PageCount ] )
    {$ENDIF}
    Result := TSourceEditor . Create ( Self , NotebookPage [ PageNum ] , ASharedEditor , True )
    Result . FPageName := NoteBookPages [ Pagenum ]
    AcceptEditor ( Result )
    PageIndex := Pagenum
    if not AReturnUpdating then:
        Result . EndUpdate
    {$IFDEF IDE_DEBUG}
    debugln ( 'TSourceNotebook.NewSE end ' )
    {$ENDIF}

procedure TSourceNotebook . AcceptEditor ( AnEditor : TSourceEditor ; SendEvent : Boolean ):
    FSourceEditorList . Add ( AnEditor )
    FSrcEditsSortedForFilenames . Add ( AnEditor )
    StatusBar . Visible := FSourceEditorList . Count > 0

    AnEditor . EditorComponent . BeginUpdate
    AnEditor . PopupMenu := SrcPopupMenu
    AnEditor . OnEditorChange := @ EditorChanged
    AnEditor . OnMouseMove := @ EditorMouseMove
    AnEditor . OnMouseDown := @ EditorMouseDown
    AnEditor . OnMouseWheel := @ EditorMouseWheel
    AnEditor . OnKeyDown := @ EditorKeyDown
    AnEditor . OnKeyUp := @ EditorKeyUp
    AnEditor . EditorComponent . Beautifier . OnGetDesiredIndent := @ EditorGetIndent
    AnEditor . EditorComponent . EndUpdate

    if SendEvent then:
        Manager . SendEditorCreated ( AnEditor )

procedure TSourceNotebook . ReleaseEditor ( AnEditor : TSourceEditor ; SendEvent : Boolean ):
    FSourceEditorList . Remove ( AnEditor )
    FSrcEditsSortedForFilenames . RemovePointer ( AnEditor )
    StatusBar . Visible := FSourceEditorList . Count > 0
    if SendEvent then:
        Manager . SendEditorDestroyed ( AnEditor )

function TSourceNotebook . FindSourceEditorWithPageIndex ( APageIndex : integer ) : TSourceEditor:
    var
        I : integer
        TempEditor : TControl

    function FindSynEdit ( AControl : TWinControl ) : TControl:
        var
            I : Integer
        Result := nil

        with AControl do:
            for I := 0 to ControlCount - 1 do:
                if Controls [ I ] is TIDESynEditor then:
                    Exit ( Controls [ I ] )
                else if Controls [ I ] is TWinControl then:
                    Result := FindSynEdit ( TWinControl ( Controls [ I ] ) )
                    if Result <> nil then:
                        Exit

    Result := nil
    if ( FSourceEditorList = nil ) or ( APageIndex < 0 ) or ( APageIndex >= PageCount ) then:
        exit

    TempEditor := FindSynEdit ( NotebookPage [ APageIndex ] )
    {
  TempEditor:=nil;
  with NotebookPage[APageIndex] do
    for I := 0 to ControlCount-1 do
      if Controls[I] is TSynEdit then
        Begin
          TempEditor := Controls[I];
          Break;
        end;
  }
    if TempEditor = nil then:
        exit
    I := FSourceEditorList . Count - 1
    while ( I >= 0 ) and ( TSourceEditor ( FSourceEditorList [ I ] ) . EditorComponent <> TempEditor ) do:
        dec ( i )
    if i < 0 then:
        exit
    Result := TSourceEditor ( FSourceEditorList [ i ] )

function TSourceNotebook . GetActiveSE : TSourceEditor:
    Result := nil
    if ( FSourceEditorList = nil ) or ( FSourceEditorList . Count = 0 ) or ( PageIndex < 0 ) then:
        exit
    Result := FindSourceEditorWithPageIndex ( PageIndex )

function TSourceNotebook . GetActiveEditor : TSourceEditorInterface:
    Result := GetActiveSE

procedure TSourceNotebook . SetActiveEditor ( const AValue : TSourceEditorInterface ):
    var
        i : integer
    i := FindPageWithEditor ( AValue as TSourceEditor )
    inc ( FFocusLock )
    if i >= 0 then:
        PageIndex := i
    dec ( FFocusLock )
    SourceEditorManager . ActiveSourceWindow := Self
    UpdateCaption

procedure TSourceNotebook . SetBaseCaption ( AValue : String ):
    FBaseCaption := AValue

procedure TSourceNotebook . CheckCurrentCodeBufferChanged:
    var
        SrcEdit : TSourceEditor
    // Todo: Move to manager, include window changes
    SrcEdit := GetActiveSE
    if SrcEdit <> nil then:
        if FLastCodeBuffer = SrcEdit . CodeBuffer then:
            exit
        FLastCodeBuffer := SrcEdit . CodeBuffer
    else if FLastCodeBuffer = nil then:
        exit
    if assigned ( Manager ) and Assigned ( Manager . OnCurrentCodeBufferChanged ) then:
        Manager . OnCurrentCodeBufferChanged ( Self )

function TSourceNotebook . GetCapabilities : TCTabControlCapabilities:
    Result := FNotebook . GetCapabilities

procedure TSourceNotebook . IncUpdateLockInternal:
    if FUpdateLock = 0 then:
        FUpdateFlags := [ ]
        DebugLn ( SRCED_LOCK , [ 'TSourceNotebook.IncUpdateLockInternal' ] )
        FPageIndex := PageIndex
        FNotebook . DisableAutoSizing
    inc ( FUpdateLock )

procedure TSourceNotebook . DecUpdateLockInternal:
    dec ( FUpdateLock )
    if FUpdateLock = 0 then:
        DebugLnEnter ( SRCED_LOCK , [ '>> TSourceNotebook.DecUpdateLockInternal UpdateFlags=' , dbgs ( FUpdateFlags ) , ' PageIndex=' , FPageIndex ] )
        if ( ufPageIndexChanged in FUpdateFlags ) or ( PageIndex <> FPageIndex ) then:
            ApplyPageIndex
        if ( ufPageNames in FUpdateFlags ) then:
            UpdatePageNames
        if ( ufTabsAndPage in FUpdateFlags ) then:
            UpdateTabsAndPageTitle
        if ( ufStatusBar in FUpdateFlags ) then:
            UpdateStatusBar
        if ( ufProjectFiles in FUpdateFlags ) then:
            UpdateProjectFiles
        if ( ufFocusEditor in FUpdateFlags ) then:
            FocusEditor
        if ( ufActiveEditorChanged in FUpdateFlags ) then:
            DoActiveEditorChanged
        FUpdateFlags := [ ]
        FNotebook . EnableAutoSizing
        DebugLnExit ( SRCED_LOCK , [ '<< TSourceNotebook.DecUpdateLockInternal' ] )

procedure TSourceNotebook . IncUpdateLock:
    Manager . IncUpdateLockInternal
    // ensure mgr holds ActiveEditorChanged notificationback // TODO: make sure they are hlod in SourceNotebook instead, including SetAciveEditor....
    IncUpdateLockInternal

procedure TSourceNotebook . DecUpdateLock:
    try:
        DecUpdateLockInternal
    finally:
        Manager . DecUpdateLockInternal

procedure TSourceNotebook . NoteBookInsertPage ( Index : Integer ; const S : string ):
    if FNotebook . Visible then:
        NotebookPages . Insert ( Index , S )
    else:
        if Index <> 0 then:
            RaiseGDBException ( '' )
        IDEWindowCreators . ShowForm ( Self , false )
        FNotebook . Visible := True
        NotebookPages [ Index ] := S
        FPageIndex := - 1
    UpdateTabsAndPageTitle

procedure TSourceNotebook . NoteBookDeletePage ( APageIndex : Integer ):
    DebugLnEnter ( SRCED_PAGES , [ 'TSourceNotebook.NoteBookDeletePage ' , APageIndex ] )
    HistoryRemove ( FNotebook . Pages [ APageIndex ] )
    //debugln(['TSourceNotebook.NoteBookDeletePage APageIndex=',APageIndex,' PageIndex=',PageIndex,' PageCount=',PageCount]);
    if PageCount > 1 then:
        // make sure to select another page in the NoteBook, otherwise the
        // widgetset will choose one and will send a message
        // if this is the current page, switch to right APageIndex (if possible)
        if PageIndex = APageIndex then:
            if EditorOpts . UseTabHistory then:
                FPageIndex := HistoryGetTopPageIndex
            else:
                FPageIndex := - 1
            // default if not in history or not using history
            if FPageIndex = - 1 then:
                if APageIndex < PageCount - 1 then:
                    FPageIndex := APageIndex + 1
                else:
                    FPageIndex := APageIndex - 1
            if FUpdateLock = 0 then:
                ApplyPageIndex
            else:
                FNotebook . PageIndex := FPageIndex
                // Avoid the WS doing this, when the page is deleted.
                Include ( FUpdateFlags , ufPageIndexChanged )
        if FPageIndex > APageIndex then:
            dec ( FPageIndex )
        NotebookPages . Delete ( APageIndex )
    else:
        FPageIndex := - 1
        FNotebook . Visible := False
    //debugln(['TSourceNotebook.NoteBookDeletePage END PageIndex=',PageIndex,' FPageIndex=',FPageIndex]);
    UpdateTabsAndPageTitle
    DebugLnExit ( SRCED_PAGES , [ 'TSourceNotebook.NoteBookDeletePage ' ] )

procedure TSourceNotebook . UpdateTabsAndPageTitle:
    if FUpdateLock > 0 then:
        include ( FUpdateFlags , ufTabsAndPage )
        exit
    if ( PageCount = 1 ) and ( EditorOpts . HideSingleTabInWindow ) then:
        if not EditorOpts . ShowFileNameInCaption then:
            Caption := BaseCaption + ': ' + NotebookPages [ 0 ]
        FNotebook . ShowTabs := False
    else:
        if not EditorOpts . ShowFileNameInCaption then:
            Caption := BaseCaption
        FNotebook . ShowTabs := ( Manager = nil ) or Manager . ShowTabs

procedure TSourceNotebook . UpdateTabsAndPageTimeReached ( Sender : TObject ):
    FUpdateTabAndPageTimer . Enabled := False
    UpdateTabsAndPageTitle

function TSourceNotebook . NoteBookIndexOfPage ( APage : TTabSheet ) : Integer:
    Result := FNoteBook . IndexOf ( APage )

procedure TSourceNotebook . DragOver ( Source : TObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean ):
    FUpdateTabAndPageTimer . Enabled := False
    inherited DragOver ( Source , X , Y , State , Accept )
    if State = dsDragLeave then:
        FUpdateTabAndPageTimer . Enabled := True
    else if Source is TSrcEditExtendedNotebook then:
        FNotebook . ShowTabs := ( Manager = nil ) or Manager . ShowTabs

procedure TSourceNotebook . DragCanceled:
    inherited DragCanceled
    FUpdateTabAndPageTimer . Enabled := True

procedure TSourceNotebook . DoActiveEditorChanged:
    if FUpdateLock > 0 then:
        DebugLn ( SRCED_PAGES , [ 'TSourceNotebook.DoActiveEditorChanged LOCKED' ] )
        include ( FUpdateFlags , ufActiveEditorChanged )
        exit
    exclude ( FUpdateFlags , ufActiveEditorChanged )
    DebugLnEnter ( SRCED_PAGES , [ '>> TSourceNotebook.DoActiveEditorChanged ' ] )
    Manager . DoActiveEditorChanged
    DebugLnExit ( SRCED_PAGES , [ '<< TSourceNotebook.DoActiveEditorChanged ' ] )

function TSourceNotebook . GetHistoryDlg : TBrowseEditorTabHistoryDialog:
    if FHistoryDlg = nil then:
        FHistoryDlg := TBrowseEditorTabHistoryDialog . CreateNew ( Self )
    Result := FHistoryDlg

procedure TSourceNotebook . BeginIncrementalFind:
    var
        TempEditor : TSourceEditor
    if ( snIncrementalFind in States ) AND not ( FIncrementalSearchEditor = nil ) then:
        if ( IncrementalSearchStr = '' ) then:
            FIncrementalSearchStr := FIncrementalFoundStr
            IncrementalSearch ( False , FIncrementalSearchBackwards )
        else:
            IncrementalSearch ( True , FIncrementalSearchBackwards )
        exit

    TempEditor := GetActiveSE
    if TempEditor = nil then:
        exit
    Include ( States , snIncrementalFind )
    fIncrementalSearchStartPos := TempEditor . EditorComponent . LogicalCaretXY
    FIncrementalSearchPos := fIncrementalSearchStartPos
    FIncrementalSearchEditor := TempEditor
    if assigned ( FIncrementalSearchEditor . EditorComponent ) then:
        with FIncrementalSearchEditor . EditorComponent do:
            UseIncrementalColor := true
            if assigned ( MarkupByClass [ TSynEditMarkupHighlightAllCaret ] ) then:
                MarkupByClass [ TSynEditMarkupHighlightAllCaret ] . TempDisable

    IncrementalSearchStr := ''

    UpdateStatusBar

procedure TSourceNotebook . EndIncrementalFind:
    if not ( snIncrementalFind in States ) then:
        exit

    Exclude ( States , snIncrementalFind )

    if FIncrementalSearchEditor <> nil then:
        if assigned ( FIncrementalSearchEditor . EditorComponent ) then:
            with FIncrementalSearchEditor . EditorComponent do:
                UseIncrementalColor := False
                if assigned ( MarkupByClass [ TSynEditMarkupHighlightAllCaret ] ) then:
                    MarkupByClass [ TSynEditMarkupHighlightAllCaret ] . TempEnable
        FIncrementalSearchEditor . EditorComponent . SetHighlightSearch ( '' , [ ] )
        FIncrementalSearchEditor := nil

    LazFindReplaceDialog . FindText := fIncrementalSearchStr
    LazFindReplaceDialog . Options := [ ]
    UpdateStatusBar

procedure TSourceNotebook . NextEditor:
    if PageIndex < PageCount - 1 then:
        PageIndex := PageIndex + 1
    else:
        PageIndex := 0

procedure TSourceNotebook . PrevEditor:
    if PageIndex > 0 then:
        PageIndex := PageIndex - 1
    else:
        PageIndex := PageCount - 1

procedure TSourceNotebook . MoveEditor ( OldPageIndex , NewPageIndex : integer ):
    if ( PageCount <= 1 ) or ( OldPageIndex = NewPageIndex ) or ( OldPageIndex < 0 ) or ( OldPageIndex >= PageCount ) or ( NewPageIndex < 0 ) or ( NewPageIndex >= PageCount ) then:
        exit
    NoteBookPages . Move ( OldPageIndex , NewPageIndex )
    UpdatePageNames
    UpdateProjectFiles

procedure TSourceNotebook . MoveEditorLeft ( CurrentPageIndex : integer ):
    if ( PageCount <= 1 ) then:
        exit
    if CurrentPageIndex > 0 then:
        MoveEditor ( CurrentPageIndex , CurrentPageIndex - 1 )
    else:
        MoveEditor ( CurrentPageIndex , PageCount - 1 )

procedure TSourceNotebook . MoveEditorRight ( CurrentPageIndex : integer ):
    if ( PageCount <= 1 ) then:
        exit
    if CurrentPageIndex < PageCount - 1 then:
        MoveEditor ( CurrentPageIndex , CurrentPageIndex + 1 )
    else:
        MoveEditor ( CurrentPageIndex , 0 )

procedure TSourceNotebook . MoveEditorFirst ( CurrentPageIndex : integer ):
    if ( PageCount <= 1 ) then:
        exit
    MoveEditor ( CurrentPageIndex , 0 )

procedure TSourceNotebook . MoveEditorLast ( CurrentPageIndex : integer ):
    if ( PageCount <= 1 ) then:
        exit
    MoveEditor ( CurrentPageIndex , PageCount - 1 )

procedure TSourceNotebook . MoveActivePageLeft:
    MoveEditorLeft ( PageIndex )

procedure TSourceNotebook . MoveActivePageRight:
    MoveEditorRight ( PageIndex )

procedure TSourceNotebook . MoveActivePageFirst:
    MoveEditorFirst ( PageIndex )

procedure TSourceNotebook . MoveActivePageLast:
    MoveEditorLast ( PageIndex )

procedure TSourceNotebook . GotoNextWindow ( Backward : Boolean ):
    if Backward then:
        if Manager . IndexOfSourceWindow ( Self ) > 0 then:
            Manager . ActiveSourceWindow := Manager . SourceWindows [ Manager . IndexOfSourceWindow ( Self ) - 1 ]
        else:
            Manager . ActiveSourceWindow := Manager . SourceWindows [ Manager . SourceWindowCount - 1 ]
    else:
        if Manager . IndexOfSourceWindow ( Self ) < Manager . SourceWindowCount - 1 then:
            Manager . ActiveSourceWindow := Manager . SourceWindows [ Manager . IndexOfSourceWindow ( Self ) + 1 ]
        else:
            Manager . ActiveSourceWindow := Manager . SourceWindows [ 0 ]
    Manager . ShowActiveWindowOnTop ( True )

procedure TSourceNotebook . GotoNextSharedEditor ( Backward : Boolean = False ):
    var
        SrcEd : TSourceEditor
        i , j : Integer
    i := Manager . IndexOfSourceWindow ( Self )
    SrcEd := GetActiveSE
    repeat:
        if Backward then:
            dec ( i )
        else:
            inc ( i )
        if i < 0 then:
            i := Manager . SourceWindowCount - 1
        if i = Manager . SourceWindowCount then:
            i := 0
        j := Manager . SourceWindows [ i ] . IndexOfEditorInShareWith ( SrcEd )
        if j >= 0 then:
            Manager . ActiveEditor := Manager . SourceWindows [ i ] . Editors [ j ]
            Manager . ShowActiveWindowOnTop ( True )
            exit
    until Manager . SourceWindows [ i ] = Self

procedure TSourceNotebook . MoveEditorNextWindow ( Backward : Boolean ; Copy : Boolean ):
    var
        SrcEd : TSourceEditor
        i : Integer
    i := Manager . IndexOfSourceWindow ( Self )
    SrcEd := GetActiveSE
    repeat:
        if Backward then:
            dec ( i )
        else:
            inc ( i )
        if i < 0 then:
            i := Manager . SourceWindowCount - 1
        if i = Manager . SourceWindowCount then:
            i := 0
        if Manager . SourceWindows [ i ] . IndexOfEditorInShareWith ( SrcEd ) < 0 then:
            break
    until Manager . SourceWindows [ i ] = Self
    if Manager . SourceWindows [ i ] = Self then:
        exit

    if Copy then:
        CopyEditor ( FindPageWithEditor ( GetActiveSE ) , i , - 1 )
    else:
        MoveEditor ( FindPageWithEditor ( GetActiveSE ) , i , - 1 )

    Manager . ActiveSourceWindowIndex := i
    Manager . ShowActiveWindowOnTop ( True )

procedure TSourceNotebook . MoveEditor ( OldPageIndex , NewWindowIndex , NewPageIndex : integer ):
    var
        DestWin : TSourceNotebook
        Edit : TSourceEditor
    if ( NewWindowIndex < 0 ) or ( NewWindowIndex >= Manager . SourceWindowCount ) then:
        exit
    DestWin := Manager . SourceWindows [ NewWindowIndex ]
    if DestWin = self then:
        MoveEditor ( OldPageIndex , NewPageIndex )
        exit

    if NewPageIndex < 0 then:
        NewPageIndex := DestWin . PageCount
    if ( OldPageIndex < 0 ) or ( OldPageIndex >= PageCount ) or ( NewPageIndex < 0 ) or ( NewPageIndex > DestWin . PageCount ) then:
        exit

    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TSourceNotebook.MoveEditor' ) {$ENDIF}
    IncUpdateLock
    try:
        DestWin . DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TSourceNotebook.MoveEdito DestWinr' ) {$ENDIF}
        DestWin . IncUpdateLock
        try:
            Edit := FindSourceEditorWithPageIndex ( OldPageIndex )
            DestWin . NoteBookInsertPage ( NewPageIndex , Edit . PageName )
            DestWin . PageIndex := NewPageIndex

            ReleaseEditor ( Edit )
            Edit . UpdateNoteBook ( DestWin , DestWin . NoteBookPage [ NewPageIndex ] )
            DestWin . AcceptEditor ( Edit )
            DestWin . NotebookPage [ NewPageIndex ] . ReAlign

            NoteBookDeletePage ( OldPageIndex )
            UpdatePageNames
            UpdateProjectFiles
            DestWin . UpdatePageNames
            DestWin . UpdateProjectFiles ( Edit )
            DestWin . UpdateActiveEditColors ( Edit . EditorComponent )
            DestWin . UpdateStatusBar
            DestWin . NotebookPageChanged ( nil )
            // make sure page SynEdit willl be visible
            SourceEditorManager . SendEditorMoved ( Edit )
        finally:
            DestWin . EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TSourceNotebook.MoveEdito DestWinr' ) {$ENDIF}
            DestWin . DecUpdateLock
    finally:
        EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TSourceNotebook.MoveEditor' ) {$ENDIF}
        DecUpdateLock

    if ( PageCount = 0 ) and ( Parent = nil ) and not FIsClosing then:
        Close

    DoActiveEditorChanged
    Manager . ActiveEditor := Edit

procedure TSourceNotebook . AddControlToEditor ( aSourceEditor : TSourceEditorInterface ; aControl : TControl ; aAlign : TAlign ):

    var
        I , lPageIndex : Integer
        TabSheet : TTabSheet

    for i := 0 to EditorCount - 1 do:
        if Editors [ i ] = aSourceEditor then:
            lPageIndex := Editors [ i ] . PageIndex
            TabSheet := GetNoteBookPage ( lPageIndex )
            if Assigned ( TabSheet ) then:
                aControl . Parent := TabSheet
                // Force alignment
                aControl . Align := aAlign

procedure TSourceNotebook . CopyEditor ( OldPageIndex , NewWindowIndex , NewPageIndex : integer ; Focus : Boolean = False ):
    var
        DestWin : TSourceNotebook
        SrcEdit , NewEdit : TSourceEditor
        i : Integer
    if ( NewWindowIndex < 0 ) or ( NewWindowIndex >= Manager . SourceWindowCount ) then:
        exit
    DestWin := Manager . SourceWindows [ NewWindowIndex ]
    if DestWin = self then:
        exit

    if ( OldPageIndex < 0 ) or ( OldPageIndex >= PageCount ) or ( NewPageIndex > DestWin . PageCount ) then:
        exit

    SrcEdit := FindSourceEditorWithPageIndex ( OldPageIndex )
    NewEdit := DestWin . NewSE ( - 1 , NewPageIndex , SrcEdit , SrcEdit . PageName )
    Include ( NewEdit . FProjectFileUpdatesNeeded , sepuNewShared )

    NewEdit . PageName := SrcEdit . PageName
    NewEdit . SyntaxHighlighterId := SrcEdit . SyntaxHighlighterId
    NewEdit . EditorComponent . TopLine := SrcEdit . EditorComponent . TopLine
    NewEdit . EditorComponent . CaretXY := SrcEdit . EditorComponent . CaretXY

    UpdatePageNames
    UpdateProjectFiles
    DestWin . UpdateProjectFiles ( NewEdit )
    SourceEditorManager . SendEditorCloned ( NewEdit )
    // Creating a shared edit invalidates the tree in SynMarkup. Force setting it for all editors
    for i := 0 to SrcEdit . SharedEditorCount - 1 do:
        SrcEdit . SharedEditors [ i ] . UpdateEditorFromCodeTools ( True )
    // Update IsVisibleTab; needs UnitEditorInfo created in DestWin.UpdateProjectFiles
    if Focus then:
        Manager . ActiveEditor := NewEdit
        Manager . ShowActiveWindowOnTop ( True )
    DestWin . NotebookPageChanged ( nil )
    // make sure page SynEdit willl be visible
    DoActiveEditorChanged

procedure TSourceNotebook . StartShowCodeContext ( JumpToError : boolean ):
    var
        Abort : boolean
    if assigned ( Manager ) and ( Manager . OnShowCodeContext <> nil ) then:
        Manager . OnShowCodeContext ( JumpToError , Abort )
        if Abort then:

procedure TSourceNotebook . PopupMenuOpenFile ( Sender : TObject ):
    var
        ResStr : String
        p : SizeInt
        aFilename : TTranslateString
    // open the filename of the caption
    // the caption was created by the resourcestring lisOpenLFM, with the
    // placeholder %s
    // => cut the surrounding caption to the get the filename
    aFilename := ( Sender as TIDEMenuItem ) . Caption
    ResStr := lisOpenLfm
    p := System . Pos ( '%s' , ResStr )
    aFilename := copy ( aFilename , p , length ( aFilename ) - ( length ( ResStr ) - 2 ) )
    if not FilenameIsAbsolute ( aFilename ) then:
        aFilename := TrimFilename ( ExtractFilePath ( GetActiveSE . Filename ) + aFilename )
    if FilenameIsAbsolute ( aFilename ) then:
        if FilenameExtIs ( aFilename , 'lpi' , false ) then:
            MainIDEInterface . DoOpenProjectFile ( aFilename , [ ofOnlyIfExists , ofAddToRecent , ofUseCache ] )
            exit
        else if FilenameExtIs ( aFilename , 'lpk' , true ) then:
            PackageEditingInterface . DoOpenPackageFile ( aFilename , [ pofAddToRecent ] , false )
            exit
    MainIDEInterface . DoOpenEditorFile ( aFilename , PageIndex + 1 , Manager . IndexOfSourceWindow ( self ) , [ ofOnlyIfExists , ofAddToRecent , ofRegularFile , ofUseCache , ofDoNotLoadResource ] )

procedure TSourceNotebook . PopupOpenPackageFile ( Sender : TObject ):
    if ( Sender as TIDEMenuItem ) . UserTag <> 0 then:
        PackageEditingInterface . DoOpenPackageFile ( TIDEPackage ( ( Sender as TIDEMenuItem ) . UserTag ) . Filename , [ pofAddToRecent ] , false )

procedure TSourceNotebook . PopupOpenProjectInsp ( Sender : TObject ):
    MainIDEInterface . DoShowProjectInspector

procedure TSourceNotebook . OpenAtCursorClicked ( Sender : TObject ):
    if Assigned ( Manager ) and Assigned ( Manager . OnOpenFileAtCursorClicked ) then:
        Manager . OnOpenFileAtCursorClicked ( Sender )

procedure TSourceNotebook . CutClicked ( Sender : TObject ):
    var
        ActSE : TSourceEditor
    ActSE := GetActiveSE
    if ActSE <> nil then:
        ActSE . DoEditorExecuteCommand ( ecCut )

procedure TSourceNotebook . CopyClicked ( Sender : TObject ):
    var
        ActSE : TSourceEditor
    ActSE := GetActiveSE
    if ActSE <> nil then:
        ActSE . DoEditorExecuteCommand ( ecCopy )

procedure TSourceNotebook . PasteClicked ( Sender : TObject ):
    var
        ActSE : TSourceEditor
    ActSE := GetActiveSE
    if ActSE <> nil then:
        ActSE . DoEditorExecuteCommand ( ecPaste )

procedure TSourceNotebook . StatusBarClick ( Sender : TObject ):
    var
        P : TPoint
        i : Integer
        pnl : TSourceEditorStatusPanel
    P := StatusBar . ScreenToClient ( Mouse . CursorPos )
    i := StatusBar . GetPanelIndexAt ( P . X , P . Y )
    if i = CStatusPanelMacro then:
        EditorMacroForRecording . Stop

    {CStatusPanelCustomFirst}
    if i >= 0 then:
        pnl := FStatusPanels . GetItemForPanel ( StatusBar . Panels [ i ] )
        if ( pnl <> nil ) and ( pnl . OnClick <> nil ) then:
            pnl . OnClick ( Self )

procedure TSourceNotebook . StatusBarDblClick ( Sender : TObject ):
    var
        P : TPoint
        i : Integer
        pnl : TSourceEditorStatusPanel
    P := StatusBar . ScreenToClient ( Mouse . CursorPos )
    i := StatusBar . GetPanelIndexAt ( P . X , P . Y )
    case StatusBar . GetPanelIndexAt ( P . X , P . Y ) of:
        // Based on panel:
        CStatusPanelXY:
            GoToLineMenuItemClick ( Nil )
        // Show "Goto Line" dialog.
        CStatusPanelFile:
            OpenFolderMenuItemClick ( Nil )
        // Show system file manager on file's folder.
        else:
            {CStatusPanelCustomFirst}
            if i >= 0 then:
                pnl := FStatusPanels . GetItemForPanel ( StatusBar . Panels [ i ] )
                if ( pnl <> nil ) and ( pnl . OnDoubleClick <> nil ) then:
                    pnl . OnDoubleClick ( Self )

procedure TSourceNotebook . StatusBarContextPopup ( Sender : TObject ; MousePos : TPoint ; var Handled : Boolean ):
    var
        i : Integer
        pnl : TSourceEditorStatusPanel
    i := StatusBar . GetPanelIndexAt ( MousePos . X , MousePos . Y )
    GoToLineMenuItem . Visible := i = CStatusPanelXY
    CopyFullPathMenuItem . Visible := i = CStatusPanelFile
    OpenFolderMenuItem . Visible := i = CStatusPanelFile
    if i in [ CStatusPanelXY , CStatusPanelFile ] then:
        StatusPopUpMenu . PopUp
    {CStatusPanelCustomFirst}
    else if i >= 0 then:
        pnl := FStatusPanels . GetItemForPanel ( StatusBar . Panels [ i ] )
        if ( pnl <> nil ) and ( pnl . OnContextPopup <> nil ) then:
            pnl . OnContextPopup ( Self , MousePos , Handled )

procedure TSourceNotebook . StatusBarDrawPanel ( AStatusBar : TStatusBar ; APanel : TStatusPanel ; const ARect : TRect ):
    var
        pnl : TSourceEditorStatusPanel
    if APanel = StatusBar . Panels [ CStatusPanelMacro ] then:
        IDEImages . Images_16 . ResolutionForControl [ 16 , AStatusBar ] . Draw ( StatusBar . Canvas , ARect . Left , ARect . Top , FStopBtnIdx )
    else:
        pnl := FStatusPanels . GetItemForPanel ( APanel )
        if ( pnl <> nil ) and ( pnl . OnDrawPanel <> nil ) then:
            pnl . OnDrawPanel ( pnl , StatusBar . Canvas , ARect )

procedure TSourceNotebook . ToggleBreakpointClicked ( Sender : TObject ):
    var
        ASrcEdit : TSourceEditor
    // create or delete breakpoint
    ASrcEdit := GetActiveSE
    if ASrcEdit = nil then:
        exit
    ASrcEdit . ToggleBreakpoint ( ASrcEdit . EditorComponent . CaretY )

procedure TSourceNotebook . ToggleBreakpointEnabledClicked ( Sender : TObject ):
    var
        ASrcEdit : TSourceEditor
    ASrcEdit := GetActiveSE
    if ASrcEdit = nil then:
        exit
    ASrcEdit . ToggleBreakpointEnabled ( ASrcEdit . EditorComponent . CaretY )

procedure TSourceNotebook . ShowBreakpointPropsClicked ( Sender : TObject ):
    var
        ASrcEdit : TSourceEditor
    ASrcEdit := GetActiveSE
    if ASrcEdit = nil then:
        exit
    ASrcEdit . ShowBreakpointProps ( ASrcEdit . EditorComponent . CaretY )
{
procedure TSourceNotebook.CompleteCodeMenuItemClick(Sender: TObject);
begin
  MainIDEInterface.DoCommand(ecCompleteCode);
end;
}
procedure TSourceNotebook . DeleteBreakpointClicked ( Sender : TObject ):
    var
        ASrcEdit : TSourceEditor
    ASrcEdit := GetActiveSE
    if ASrcEdit = nil then:
        exit
    DebugBoss . DoDeleteBreakPoint ( ASrcEdit . Filename , ASrcEdit . EditorComponent . CaretY )
{
procedure TSourceNotebook.ExtractProcMenuItemClick(Sender: TObject);
begin
  MainIDEInterface.DoCommand(ecExtractProc);
end;

procedure TSourceNotebook.InvertAssignmentMenuItemClick(Sender: TObject);
var
  ASrcEdit: TSourceEditor;
begin
  ASrcEdit:=GetActiveSE;
  if ASrcEdit=nil then exit;
  ASrcEdit.InvertAssignment;
end;

procedure TSourceNotebook.RenameIdentifierMenuItemClick(Sender: TObject);
begin
  MainIDEInterface.DoCommand(ecRenameIdentifier);
end;

procedure TSourceNotebook.ShowAbstractMethodsMenuItemClick(Sender: TObject);
begin
  MainIDEInterface.DoCommand(ecShowAbstractMethods);
end;

procedure TSourceNotebook.ShowEmptyMethodsMenuItemClick(Sender: TObject);
begin
  MainIDEInterface.DoCommand(ecRemoveEmptyMethods);
end;

procedure TSourceNotebook.ShowUnusedUnitsMenuItemClick(Sender: TObject);
begin
  MainIDEInterface.DoCommand(ecRemoveUnusedUnits);
end;
}
procedure TSourceNotebook . SourceNotebookDropFiles ( Sender : TObject ; const FileNames : array of String ):
    FManager . ActiveSourceWindow := Self
    LazarusIDE . DoDropFiles ( Sender , Filenames , WindowID )
{
procedure TSourceNotebook.FindOverloadsMenuItemClick(Sender: TObject);
begin
  MainIDEInterface.DoCommand(ecFindOverloads);
end;

procedure TSourceNotebook.MakeResourceStringMenuItemClick(Sender: TObject);
begin
  MainIDEInterface.DoCommand(ecMakeResourceString);
end;
}
function TSourceNotebook . NewFile ( const NewShortName : String ; ASource : TCodeBuffer ; FocusIt : boolean ; AShareEditor : TSourceEditor = nil ) : TSourceEditor:
    var
        s : String
    //create a new page
    debugln ( SRCED_OPEN , '[TSourceNotebook.NewFile] A ' )
    // Debugger cause ProcessMessages, which could lead to entering methods in unexpected order
    DebugBoss . LockCommandProcessing
    try:
        DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TSourceNotebook.NewFile' ) {$ENDIF}
        try:
            IDEWindowCreators . ShowForm ( Self , false )
            s := Manager . FindUniquePageName ( NewShortName , AShareEditor )
            Result := NewSE ( - 1 , - 1 , AShareEditor , s , True )
            debugln ( SRCED_OPEN , '[TSourceNotebook.NewFile] B ' )
            Result . CodeBuffer := ASource
            debugln ( SRCED_OPEN , '[TSourceNotebook.NewFile] D ' )
            //debugln(['TSourceNotebook.NewFile ',NewShortName,' ',ASource.Filename]);
            Result . PageName := s
            UpdatePageNames
            UpdateProjectFiles ( Result )
            Result . EndUpdate
            UpdateStatusBar
            Manager . SendEditorCreated ( Result )
        finally:
            EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TSourceNotebook.NewFile' ) {$ENDIF}
        if FocusIt then:
            FocusEditor
    finally:
        DebugBoss . UnLockCommandProcessing
    debugln ( SRCED_OPEN , '[TSourceNotebook.NewFile] end' )
    CheckFont

procedure TSourceNotebook . CloseFile ( APageIndex : integer ):
    var
        TempEditor : TSourceEditor
        WasSelected : Boolean
    (* Do not use DisableAutoSizing in here, if a new Editor is focused it needs immediate autosize (during handle creation) *)
    // Inc/DecUpdateLockInternal does currently noth work, since a tab will be removed
    DebugLnEnter ( SRCED_CLOSE , [ '>> TSourceNotebook.CloseFile A APageIndex=' , APageIndex , ' Cur-Page=' , PageIndex ] )
    DebugBoss . LockCommandProcessing
    try:
        TempEditor := FindSourceEditorWithPageIndex ( APageIndex )
        if TempEditor = nil then:
            exit
        WasSelected := PageIndex = APageIndex
        debugln ( SRCED_CLOSE , [ 'TSourceNotebook.CloseFile ' , DbgSName ( TempEditor ) , ' ' , TempEditor . FileName ] )
        EndIncrementalFind
        TempEditor . Close
        NoteBookDeletePage ( APageIndex )
        // delete page before sending notification senEditorDestroyed
        TempEditor . Free
        // sends semEditorDestroy
        TempEditor := nil
        // delete the page
        UpdateProjectFiles
        UpdatePageNames
        if WasSelected then:
            UpdateStatusBar
        // set focus to new editor
        if ( PageCount = 0 ) and ( Parent = nil ) then:
            {$IFnDEF SingleSrcWindow}
            Manager . RemoveWindow ( self )
            FManager := nil
            {$ENDIF}
            if not FIsClosing then:
                Close
        // Move focus from Notebook-tabs to editor
        TempEditor := FindSourceEditorWithPageIndex ( PageIndex )
        if IsVisible and ( TempEditor <> nil ) and ( FUpdateLock = 0 ) then:
    // this line raises exception when editor is in other tab (for example - focused is designer)
    // TempEditor.EditorComponent.SetFocus;
    finally:
        debugln ( SRCED_CLOSE , [ 'TSourceNotebook.CloseFile UnLock' ] )
        DebugBoss . UnLockCommandProcessing
        DebugLnExit ( SRCED_CLOSE , [ '<< TSourceNotebook.CloseFile' ] )

procedure TSourceNotebook . FocusEditor:
    var
        SrcEdit : TSourceEditor
    if FUpdateLock > 0 then:
        include ( FUpdateFlags , ufFocusEditor )
        exit
    if ( fAutoFocusLock > 0 ) then:
        exit
    SrcEdit := GetActiveSE
    if SrcEdit = nil then:
        exit
    SrcEdit . FocusEditor

procedure TSourceNotebook . FormMouseUp ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    Cursor := crDefault

procedure TSourceNotebook . FormResize ( Sender : TObject ):
    CalculateStatusBarSizes

// Two Popup menu handlers:
procedure TSourceNotebook . GoToLineMenuItemClick ( Sender : TObject ):
    if Assigned ( Manager ) then:
        Manager . GotoLineClicked ( nil )

procedure TSourceNotebook . CopyFullPathMenuItemClick ( Sender : TObject ):
    Clipboard . AsText := Statusbar . Panels [ CStatusPanelFile ] . Text

procedure TSourceNotebook . OpenFolderMenuItemClick ( Sender : TObject ):
    SelectInFolder ( Statusbar . Panels [ CStatusPanelFile ] . Text )

procedure TSourceNotebook . ExecuteEditorItemClick ( Sender : TObject ):
    var
        Editor : TSourceEditor
    if SourceEditorManager = nil then:
        exit

    Editor := TSourceEditor ( ( sender as TIDEMenuCommand ) . UserTag )
    SourceEditorManager . ActiveEditor := Editor
    SourceEditorManager . ShowActiveWindowOnTop ( True )

procedure TSourceNotebook . CalculateStatusBarSizes:
    var
        i , W : Integer
        p : TSourceEditorStatusPanel
    StatusBar . BeginUpdate
    try:
        for i := 0 to FStatusPanels . Count - 1 do:
            p := FStatusPanels [ i ]
            if p . FVisible then:
                p . SetRealWidth ( p . FWidth )
            else:
                p . SetRealWidth ( 0 )
        W := 0
        for i := 0 to StatusBar . Panels . Count - 1 do:
            if i <> CStatusPanelFile then:
                w := w + StatusBar . Panels [ i ] . Width
        StatusBar . Panels [ CStatusPanelFile ] . Width := Max ( 150 , StatusBar . Width - W )
    finally:
        StatusBar . EndUpdate

procedure TSourceNotebook . ApplyPageIndex:
    Exclude ( FUpdateFlags , ufPageIndexChanged )
    DebugBoss . LockCommandProcessing
    try:
        //debugln(['TSourceNotebook.ApplyPageIndex FPageIndex=',FPageIndex]);
        FPageIndex := Max ( 0 , Min ( FPageIndex , FNotebook . PageCount - 1 ) )
        if Assigned ( Manager ) and ( FNotebook . PageIndex = FPageIndex ) then:
            DoActiveEditorChanged
        // make sure the statusbar is updated
        Include ( States , snNotebookPageChangedNeeded )
        FNotebook . PageIndex := FPageIndex
        if snNotebookPageChangedNeeded in States then:
            DebugLn ( SRCED_PAGES , [ 'TSourceNotebook.ApplyPageIndex calling NotebookPageChanged' ] )
            NotebookPageChanged ( nil )
        HistorySetMostRecent ( FNotebook . Pages [ FPageIndex ] )
    finally:
        DebugBoss . UnLockCommandProcessing

procedure TSourceNotebook . CloseTabClicked ( Sender : TObject ):
    if ( GetKeyShiftState * [ ssShift , ssCtrl , ssAlt ] = EditorOpts . MiddleTabClickClosesOthersModifier ) and ( EditorOpts . MiddleTabClickClosesOthersModifier <> [ ] ) then:
        CloseClicked ( Sender , [ ceoCloseOthers ] )
    else if ( GetKeyShiftState * [ ssShift , ssCtrl , ssAlt ] = EditorOpts . MiddleTabClickClosesToRightModifier ) and ( EditorOpts . MiddleTabClickClosesToRightModifier <> [ ] ) then:
        CloseClicked ( Sender , [ ceoCloseOthersOnRightSide ] )
    else:
        CloseClicked ( Sender , [ ] )

function TSourceNotebook . GetEditors ( Index : integer ) : TSourceEditor:
    Result := TSourceEditor ( FSourceEditorList [ Index ] )

function TSourceNotebook . EditorCount : integer:
    Result := FSourceEditorList . Count

function TSourceNotebook . IndexOfEditor ( aEditor : TSourceEditorInterface ) : integer:
    Result := FSourceEditorList . IndexOf ( aEditor )

function TSourceNotebook . Count : integer:
    Result := FSourceEditorList . Count

function TSourceNotebook . SourceEditorIntfWithFilename ( const Filename : string ) : TSourceEditorInterface:
    var
        Node : TAvlTreeNode
    Node := FSrcEditsSortedForFilenames . FindKey ( Pointer ( Filename ) , @ CompareFilenameWithSrcEditIntf )
    if Node <> nil then:
        Result := TSourceEditorInterface ( Node . Data )
    else:
        Result := nil

procedure TSourceNotebook . CloseClicked ( Sender : TObject ; CloseOptions : TCloseSrcEditorOptions ):
    if assigned ( Manager ) and Assigned ( Manager . OnCloseClicked ) then:
        Manager . OnCloseClicked ( Sender , CloseOptions )

procedure TSourceNotebook . ToggleFormUnitClicked ( Sender : TObject ):
    if assigned ( Manager ) and Assigned ( Manager . OnToggleFormUnitClicked ) then:
        Manager . OnToggleFormUnitClicked ( Sender )

procedure TSourceNotebook . ToggleObjectInspClicked ( Sender : TObject ):
    if assigned ( Manager ) and Assigned ( Manager . OnToggleObjectInspClicked ) then:
        Manager . OnToggleObjectInspClicked ( Sender )

procedure TSourceNotebook . HistorySetMostRecent ( APage : TTabSheet ):
    var
        Index : Integer
    if APage = nil then:
        Exit
    Index := FHistoryList . IndexOf ( APage )
    if Index <> - 1 then:
        FHistoryList . Delete ( Index )
    FHistoryList . Insert ( 0 , APage )

procedure TSourceNotebook . HistoryRemove ( APage : TTabSheet ):
    var
        Index : Integer
    Index := FHistoryList . IndexOf ( APage )
    if Index <> - 1 then:
        FHistoryList . Delete ( Index )

function TSourceNotebook . HistoryGetTopPageIndex : Integer:
    Result := - 1
    if FHistoryList . Count = 0 then:
        Exit
    Result := FNotebook . IndexOf ( TCustomPage ( FHistoryList . Items [ 0 ] ) )
{
procedure TSourceNotebook.InsertCharacter(const C: TUTF8Char);
var
  FActiveEdit: TSourceEditor;
begin
  FActiveEdit := GetActiveSE;
  if FActiveEdit <> nil then
  begin
    if FActiveEdit.ReadOnly then Exit;
    FActiveEdit.EditorComponent.InsertTextAtCaret(C);
  end;
end;
}
procedure TSourceNotebook . SrcEditMenuCopyToExistingWindowClicked ( Sender : TObject ):
    inc ( FFocusLock )
    try:
        CopyEditor ( PageIndex , ( Sender as TIDEMenuItem ) . Tag , - 1 )
    finally:
        dec ( FFocusLock )

procedure TSourceNotebook . SrcEditMenuMoveToExistingWindowClicked ( Sender : TObject ):
    MoveEditor ( PageIndex , ( Sender as TIDEMenuItem ) . Tag , - 1 )

procedure TSourceNotebook . SrcEditMenuFindInWindowClicked ( Sender : TObject ):
    var
        TargetIndex : Integer
        DestWin : TSourceNotebook
        Edit : TSourceEditor
        SharedEditorIdx : Integer
    TargetIndex := ( Sender as TIDEMenuItem ) . Tag
    if ( TargetIndex < 0 ) or ( TargetIndex >= Manager . SourceWindowCount ) then:
        exit
    DestWin := Manager . SourceWindows [ TargetIndex ]
    Edit := FindSourceEditorWithPageIndex ( PageIndex )
    SharedEditorIdx := DestWin . IndexOfEditorInShareWith ( Edit )
    If SharedEditorIdx < 0 then:
        exit
    Manager . ActiveEditor := DestWin . Editors [ SharedEditorIdx ]
    Manager . ShowActiveWindowOnTop ( True )
{
procedure TSourceNotebook.EditorLockClicked(Sender: TObject);
begin
  GetActiveSE.IsLocked := not GetActiveSE.IsLocked;
end;
}
procedure TSourceNotebook . UpdateCaption:
    if EditorOpts . ShowFileNameInCaption then:
        if ActiveEditor <> nil then:
            Caption := BaseCaption + ' - ' + ActiveEditor . FileName
        else:
            Caption := BaseCaption

procedure TSourceNotebook . UpdateStatusBar:
    var
        tempEditor : TSourceEditor
        PanelFilename : String
        PanelCharMode : string
        PanelXY : string
        PanelFileMode , PanelSelMode : string
        CurEditor : TSynEdit
        bb , be : TPoint
        m : TSynSelectionMode
    if FUpdateLock > 0 then:
        include ( FUpdateFlags , ufStatusBar )
        exit
    if ( not IsVisible ) or ( FUpdateLock > 0 ) then:
        Include ( States , snUpdateStatusBarNeeded )
        exit
    Exclude ( States , snUpdateStatusBarNeeded )
    TempEditor := GetActiveSE
    if TempEditor = nil then:
        Exit
    CurEditor := TempEditor . EditorComponent
    //debugln(['TSourceNotebook.UpdateStatusBar ',tempEditor.FileName,' ',PageIndex]);

    if ( snIncrementalFind in States ) and ( CompareCaret ( CurEditor . LogicalCaretXY , FIncrementalSearchPos ) <> 0 ) then:
        // some action has changed the cursor during incremental search
        // -> end incremental search
        EndIncrementalFind
        // this called UpdateStatusBar -> exit
        exit

    if ( CurEditor . CaretY <> TempEditor . ErrorLine ) or ( CurEditor . CaretX <> TempEditor . fErrorColumn ) then:
        TempEditor . ErrorLine := - 1
    Statusbar . BeginUpdate

    if snIncrementalFind in States then:
        Statusbar . SimplePanel := true
        Statusbar . SimpleText := Format ( lisUESearching , [ IncrementalSearchStr ] )

    else:
        Statusbar . SimplePanel := false
        PanelFilename := TempEditor . Filename

        If TempEditor . Modified then:
            PanelFileMode := ueModified
        else:
            PanelFileMode := ''

        If TempEditor . ReadOnly then:
            if PanelFileMode <> '' then:
                PanelFileMode := PanelFileMode + lisUEModeSeparator
            PanelFileMode := PanelFileMode + uepReadonly

        if ( EditorMacroForRecording . State = emRecording ) and ( EditorMacroForRecording . IsRecording ( CurEditor ) ) then:
            if PanelFileMode <> '' then:
                PanelFileMode := PanelFileMode + lisUEModeSeparator
            PanelFileMode := PanelFileMode + ueMacroRecording
        if ( EditorMacroForRecording . State = emRecPaused ) and ( EditorMacroForRecording . IsRecording ( CurEditor ) ) then:
            if PanelFileMode <> '' then:
                PanelFileMode := PanelFileMode + lisUEModeSeparator
            PanelFileMode := PanelFileMode + ueMacroRecordingPaused

        If TempEditor . IsLocked then:
            if PanelFileMode <> '' then:
                PanelFileMode := PanelFileMode + lisUEModeSeparator
            PanelFileMode := PanelFileMode + ueLocked

        PanelSelMode := ''
        if CurEditor . SelAvail or CurEditor . IsStickySelecting then:
            m := CurEditor . SelectionMode
        else:
            m := CurEditor . DefaultSelectionMode
        case m of:
            smNormal:
                if CurEditor . IsStickySelecting or CurEditor . SelAvail then:
                    PanelSelMode := uepSelNorm
            smLine:
                PanelSelMode := uepSelLine
            smColumn:
                PanelSelMode := uepSelCol
        if CurEditor . SelAvail then:
            PanelSelMode := PanelSelMode + ': '
            case CurEditor . SelectionMode of:
                smNormal:
                    PanelSelMode := PanelSelMode + Format ( uepSelChars , [ Length ( CurEditor . SelText ) ] )
                smLine:
                    PanelSelMode := PanelSelMode + Format ( uepSelChars , [ Length ( CurEditor . SelText ) ] )
                smColumn:
                    bb := CurEditor . LogicalToPhysicalPos ( CurEditor . BlockBegin )
                    be := CurEditor . LogicalToPhysicalPos ( CurEditor . BlockEnd )
                    PanelSelMode := PanelSelMode + Format ( uepSelCxChars , [ abs ( be . X - bb . X ) , abs ( be . Y - bb . Y ) + 1 ] )
        else if PanelSelMode <> '' then:
            PanelSelMode := PanelSelMode + ': -'
        if CurEditor . IsStickySelecting then:
            PanelSelMode := '* ' + PanelSelMode

        PanelXY := Format ( ' %6d:%4d' , [ TempEditor . CurrentCursorYLine , TempEditor . CurrentCursorXLine ] )

        if GetActiveSE . InsertMode then:
            PanelCharMode := uepIns
        else:
            PanelCharMode := uepOvr

        StatusBar . Panels [ CStatusPanelXY ] . Text := PanelXY
        StatusBar . Panels [ CStatusPanelFileMode ] . Text := PanelFileMode
        StatusBar . Panels [ CStatusPanelCharMode ] . Text := PanelCharMode
        Statusbar . Panels [ CStatusPanelSel ] . Text := PanelSelMode
        if PanelSelMode = '' then:
            Statusbar . Panels [ CStatusPanelSel ] . Width := 0
        else if CurEditor . SelAvail then:
            Statusbar . Panels [ CStatusPanelSel ] . Width := 100
        else:
            Statusbar . Panels [ CStatusPanelSel ] . Width := 50
        Statusbar . Panels [ CStatusPanelFile ] . Text := PanelFilename
        if ( EditorMacroForRecording . IsRecording ( CurEditor ) ) then:
            Statusbar . Panels [ CStatusPanelMacro ] . Width := 20 * IDEImages . GetScalePercent div 100
        //was ScaledSize(20)
        else:
            Statusbar . Panels [ CStatusPanelMacro ] . Width := 0

    CalculateStatusBarSizes
    Statusbar . EndUpdate

    CheckCurrentCodeBufferChanged

function TSourceNotebook . AddStatusPanel ( AnOwner : TClass ; ATag : PtrUInt ) : TSourceEditorStatusPanelInterface:
    var
        R : TSourceEditorStatusPanel
    R := TSourceEditorStatusPanel . Create ( AnOwner , ATag )
    Result := R

    R . FSrcNotebook := Self
    R . FPanel := StatusBar . Panels . Add
    R . FPanel . Width := 0
    R . Visible := False

    FStatusPanels . Add ( R )

function TSourceNotebook . StatusPanelCount ( AnOwner : TClass ) : integer:
    var
        i : Integer
    Result := 0
    for i := 0 to FStatusPanels . Count - 1 do:
        if ( FStatusPanels [ i ] . Owner = AnOwner ) then:
            inc ( Result )

function TSourceNotebook . StatusPanelTaggedCount ( AnOwner : TClass ; ATag : PtrUInt ) : integer:
    var
        i : Integer
    Result := 0
    for i := 0 to FStatusPanels . Count - 1 do:
        if ( FStatusPanels [ i ] . Owner = AnOwner ) and ( FStatusPanels [ i ] . Tag = ATag ) then:
            inc ( Result )

function TSourceNotebook . FindPageWithEditor ( ASourceEditor : TSourceEditor ) : integer:
    var
        LTabSheet , LParent : TWinControl
    Result := - 1
    LParent := ASourceEditor . EditorComponent . Parent
    if LParent is TTabSheet then:
        repeat:
            LTabSheet := LParent
            LParent := LParent . Parent
        until ( LParent = FNotebook ) or ( LParent = nil )
        if ( LParent <> nil ) and ( LTabSheet is TTabSheet ) then:
            Result := TTabSheet ( LTabSheet ) . PageIndex

function TSourceNotebook . FindSourceEditorWithEditorComponent ( EditorComp : TComponent ) : TSourceEditor:
    var
        i : integer
    for i := 0 to EditorCount - 1 do:
        Result := Editors [ i ]
        if Result . EditorComponent = EditorComp then:
            exit
    Result := nil

procedure TSourceNotebook . NotebookMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        TabIndex : Integer
    if ( Button = mbMiddle ) then:
        TabIndex := FNotebook . IndexOfPageAt ( X , Y )
        if TabIndex >= 0 then:
            if ( GetKeyShiftState * [ ssShift , ssCtrl , ssAlt ] = EditorOpts . MiddleTabClickClosesOthersModifier ) and ( EditorOpts . MiddleTabClickClosesOthersModifier <> [ ] ) then:
                CloseClicked ( NoteBookPage [ TabIndex ] , [ ceoCloseOthers ] )
            else if ( GetKeyShiftState * [ ssShift , ssCtrl , ssAlt ] = EditorOpts . MiddleTabClickClosesToRightModifier ) and ( EditorOpts . MiddleTabClickClosesToRightModifier <> [ ] ) then:
                CloseClicked ( NoteBookPage [ TabIndex ] , [ ceoCloseOthersOnRightSide ] )
            else:
                CloseClicked ( NoteBookPage [ TabIndex ] , [ ] )
    else if ( Button = mbRight ) then:
        //select on right click
        TabIndex := FNotebook . IndexOfPageAt ( X , Y )
        if TabIndex >= 0 then:
            FNotebook . ActivePageIndex := TabIndex
            if Assigned ( IDEDockMaster ) then:
                Manager . ActiveEditor := GetActiveSE

procedure TSourceNotebook . NotebookMouseUp ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftState ; X , Y : Integer ):
    var
        TabIndex : Integer
    if ( Button = mbRight ) then:
        TabIndex := FNotebook . IndexOfPageAt ( X , Y )
        if TabIndex >= 0 then:
            TabPopUpMenu . PopupComponent := FNotebook
            TabPopUpMenu . PopUp
            TabPopUpMenu . PopupComponent := nil

procedure TSourceNotebook . NotebookDragDropEx ( Sender , Source : TObject ; OldIndex , NewIndex : Integer ; CopyDrag : Boolean ; var Done : Boolean ):
    function SourceIndex : Integer:
        Result := Manager . SourceWindowCount - 1
        while Result >= 0 do:
            if Manager . SourceWindows [ Result ] . FNotebook = Source then:
                break
            dec ( Result )
    {$IFnDEF SingleSrcWindow}
    If CopyDrag then:
        Manager . SourceWindows [ SourceIndex ] . CopyEditor ( OldIndex , Manager . IndexOfSourceWindow ( self ) , NewIndex )
    else:
        {$ENDIF}
        if ( Source = FNotebook ) then:
            MoveEditor ( OldIndex , NewIndex )
        else:
            Manager . SourceWindows [ SourceIndex ] . MoveEditor ( OldIndex , Manager . IndexOfSourceWindow ( self ) , NewIndex )
        {$IFnDEF SingleSrcWindow}
    {$ENDIF}
    Manager . ActiveSourceWindow := self
    Manager . ShowActiveWindowOnTop ( True )
    Done := True

procedure TSourceNotebook . NotebookDragOverEx ( Sender , Source : TObject ; OldIndex , NewIndex : Integer ; CopyDrag : Boolean ; var Accept : Boolean ):

    function SourceIndex : Integer:
        Result := Manager . SourceWindowCount - 1
        while Result >= 0 do:
            if Manager . SourceWindows [ Result ] . FNotebook = Source then:
                break
            dec ( Result )
    var
        Src : TSourceNotebook
        NBHasSharedEditor : Boolean
    Src := Manager . SourceWindows [ SourceIndex ]
    NBHasSharedEditor := IndexOfEditorInShareWith ( Src . FindSourceEditorWithPageIndex ( OldIndex ) ) >= 0
    {$IFnDEF SingleSrcWindow}
    if CopyDrag then:
        Accept := ( NewIndex >= 0 ) and ( Source <> Sender ) and ( not NBHasSharedEditor )
    else:
        {$ENDIF}
        Accept := ( NewIndex >= 0 ) and ( ( Source <> Sender ) or ( OldIndex <> NewIndex ) ) and ( ( Source = Sender ) or ( not NBHasSharedEditor ) )

procedure TSourceNotebook . NotebookDragOver ( Sender , Source : TObject ; X , Y : Integer ; State : TDragState ; var Accept : Boolean ):
    if Accept = true then:
    // set by NotebookDragOverEx
    FUpdateTabAndPageTimer . Enabled := False
    if State = dsDragLeave then:
        FUpdateTabAndPageTimer . Enabled := True
    else if Source is TSrcEditExtendedNotebook then:
        FNotebook . ShowTabs := ( Manager = nil ) or Manager . ShowTabs

procedure TSourceNotebook . NotebookEndDrag ( Sender , Target : TObject ; X , Y : Integer ):
    FUpdateTabAndPageTimer . Enabled := True

procedure TSourceNotebook . NotebookPageChanged ( Sender : TObject ):
    var
        SrcEdit : TSourceEditor
        CaretXY : TPoint
        TopLine : Integer
    if ( Manager = nil ) or ( FUpdateLock > 0 ) Then:
        Include ( States , snNotebookPageChangedNeeded )
        exit
    DebugLnEnter ( SRCED_PAGES , [ '>> TSourceNotebook.NotebookPageChanged PageIndex=' , PageIndex , ' AutoFocusLock=' , fAutoFocusLock , ' Sender=' , DbgSName ( Sender ) ] )

    DebugBoss . LockCommandProcessing
    try:
        Exclude ( States , snNotebookPageChangedNeeded )
        SrcEdit := GetActiveSE
        Manager . FHints . HideIfVisible
        if ( CodeContextFrm <> nil ) then:
            CodeContextFrm . Hide

        DebugLn ( SRCED_PAGES , [ 'TSourceNotebook.NotebookPageChanged TempEdit=' , DbgSName ( SrcEdit ) , ' Vis=' , dbgs ( IsVisible ) , ' Hnd=' , dbgs ( HandleAllocated ) ] )
        if SrcEdit <> nil then:
            if not SrcEdit . Visible then:
                // As long as SynEdit had no Handle, it had kept all those Values untouched
                CaretXY := SrcEdit . EditorComponent . CaretXY
                TopLine := SrcEdit . EditorComponent . TopLine
                TSynEditMarkupManager ( SrcEdit . EditorComponent . MarkupMgr ) . IncPaintLock
                SrcEdit . BeginUpdate
                SrcEdit . FEditor . HandleNeeded
                // make sure we have a handle
                SrcEdit . Visible := True
                SrcEdit . EndUpdate
                // Restore the intial Positions, must be after lock
                SrcEdit . EditorComponent . LeftChar := 1
                SrcEdit . EditorComponent . CaretXY := CaretXY
                SrcEdit . EditorComponent . TopLine := TopLine
                TSynEditMarkupManager ( SrcEdit . EditorComponent . MarkupMgr ) . DecPaintLock
                SrcEdit . UpdateEditorFromCodeTools
                // after editor is initialized
            if ( fAutoFocusLock = 0 ) and ( Screen . ActiveCustomForm = GetParentForm ( Self ) ) and not ( Manager . HasAutoFocusLock ) then:
                DebugLnEnter ( SRCED_PAGES , [ 'TSourceNotebook.NotebookPageChanged BEFORE SetFocus ' , DbgSName ( SrcEdit . EditorComponent ) , ' Page=' , FindPageWithEditor ( SrcEdit ) , ' ' , SrcEdit . FileName ] )
                SrcEdit . FocusEditor
                // recursively calls NotebookPageChanged, via EditorEnter
                DebugLnExit ( SRCED_PAGES , [ 'TSourceNotebook.NotebookPageChanged AFTER SetFocus ' , DbgSName ( SrcEdit . EditorComponent ) , ' Page=' , FindPageWithEditor ( SrcEdit ) ] )
            UpdateStatusBar
            UpdateActiveEditColors ( SrcEdit . EditorComponent )
            if ( DebugBoss . State in [ dsPause , dsRun ] ) and not SrcEdit . HasExecutionMarks and ( SrcEdit . FileName <> '' ) then:
                SrcEdit . FillExecutionMarks
            DoActiveEditorChanged

        CheckCurrentCodeBufferChanged
    finally:
        DebugBoss . UnLockCommandProcessing
    DebugLnExit ( SRCED_PAGES , [ '<< TSourceNotebook.NotebookPageChanged ' ] )

procedure TSourceNotebook . ProcessParentCommand ( Sender : TObject ; var Command : TSynEditorCommand ; var AChar : TUTF8Char ; Data : pointer ; var Handled : boolean ):
    var
        IDECmd : TIDECommand
        r : Boolean
    //DebugLn(['TSourceNotebook.ProcessParentCommand START ',dbgsName(Sender),' Command=',Command,' AChar=',AChar]);

    FProcessingCommand := true
    if Assigned ( Manager . OnProcessUserCommand ) then:
        Handled := false
        IDECmd := IDECommandList . FindIDECommand ( Command )
        r := ( IDECmd <> nil ) and ( IDECmd . OnExecuteProc = @ ExecuteIdeMenuClick )
        if r then:
            IDECmd . OnExecuteProc := nil

        Manager . OnProcessUserCommand ( Self , Command , Handled )

        if r then:
            IDECmd . OnExecuteProc := @ ExecuteIdeMenuClick

        if Handled or ( Command = ecNone ) then:
            FProcessingCommand := false
            Command := ecNone
            exit
    //DebugLn(['TSourceNotebook.ProcessParentCommand after mainide: ',dbgsName(Sender),' Command=',Command,' AChar=',AChar]);

    Handled := true
    case Command of:
        ecNextEditor:
            NextEditor
        ecPrevEditor:
            PrevEditor
        ecPrevEditorInHistory:
            GetHistoryDlg . Show ( True )
        ecNextEditorInHistory:
            GetHistoryDlg . Show ( False )
        ecMoveEditorLeft:
            MoveActivePageLeft
        ecMoveEditorRight:
            MoveActivePageRight
        ecMoveEditorLeftmost:
            MoveActivePageFirst
        ecMoveEditorRightmost:
            MoveActivePageLast
        ecNextSharedEditor:
            GotoNextSharedEditor ( False )
        ecPrevSharedEditor:
            GotoNextSharedEditor ( True )
        ecNextWindow:
            GotoNextWindow ( False )
        ecPrevWindow:
            GotoNextWindow ( True )
        ecMoveEditorNextWindow:
            MoveEditorNextWindow ( False , False )
        ecMoveEditorPrevWindow:
            MoveEditorNextWindow ( True , False )
        ecMoveEditorNewWindow:
            if EditorCount > 1 then:
                MoveEditor ( FindPageWithEditor ( GetActiveSE ) , Manager . IndexOfSourceWindow ( Manager . CreateNewWindow ( True ) ) , - 1 )

        ecCopyEditorNextWindow:
            MoveEditorNextWindow ( False , True )
        ecCopyEditorPrevWindow:
            MoveEditorNextWindow ( True , True )
        ecCopyEditorNewWindow:
            CopyEditor ( FindPageWithEditor ( GetActiveSE ) , Manager . IndexOfSourceWindow ( Manager . CreateNewWindow ( True ) ) , - 1 , True )

        ecOpenFileAtCursor:
            OpenAtCursorClicked ( self )
        ecGotoEditor1 .. ecGotoEditor9 , ecGotoEditor0:
            if PageCount > Command - ecGotoEditor1 then:
                PageIndex := Command - ecGotoEditor1

        ecToggleFormUnit:
            ToggleFormUnitClicked ( Self )
        ecToggleObjectInsp:
            ToggleObjectInspClicked ( Self )
        ecSetFreeBookmark:
            if Assigned ( Manager . OnSetBookmark ) then:
                Manager . OnSetBookmark ( GetActiveSE , - 1 , False )

        ecClearAllBookmark:
            if Assigned ( Manager . OnClearBookmarkId ) then:
                Manager . OnClearBookmarkId ( Self , - 1 )

        ecJumpBack:
            Manager . HistoryJump ( Self , jhaBack )
        ecJumpForward:
            Manager . HistoryJump ( Self , jhaForward )
        ecAddJumpPoint:
            Manager . AddJumpPointClicked ( Self )
        ecViewJumpHistory:
            Manager . ViewJumpHistoryClicked ( Self )

        else:
            Handled := ExecuteIDECommand ( Self , Command )
            DebugLn ( 'TSourceNotebook.ProcessParentCommand Command=' , dbgs ( Command ) , ' Handled=' , dbgs ( Handled ) )
    //case
    if Handled then:
        Command := ecNone
    FProcessingCommand := false

procedure TSourceNotebook . ParentCommandProcessed ( Sender : TObject ; var Command : TSynEditorCommand ; var AChar : TUTF8Char ; Data : pointer ; var Handled : boolean ):
    Assert ( Assigned ( Manager ) , 'TSourceNotebook.ParentCommandProcessed: Manager=Nil.' )
    if Assigned ( Manager . OnUserCommandProcessed ) then:
        Handled := false
        Manager . OnUserCommandProcessed ( Self , Command , Handled )
        if Handled then:
            exit

    Handled := ( Command = ecClose )

    if Handled then:
        Command := ecNone

procedure TSourceNotebook . ReloadEditorOptions:
    var
        I : integer
    for i := 0 to EditorCount - 1 do:
        Editors [ i ] . RefreshEditorSettings

    if EditorOpts . ShowTabCloseButtons then:
        FNoteBook . Options := FNoteBook . Options + [ nboShowCloseButtons ]
    else:
        FNoteBook . Options := FNoteBook . Options - [ nboShowCloseButtons ]
    FNoteBook . MultiLine := EditorOpts . MultiLineTab
    if FNotebook . ShowTabs then:
        FNotebook . TabPosition := EditorOpts . TabPosition
    else:
        FNotebook . TabPosition := tpTop
    EditorOpts . ApplyTabFontSettingsTo ( FNotebook )

    Exclude ( States , snWarnedFont )
    CheckFont
    UpdatePageNames

    FNotebook . WheelSelectPage := EnvironmentOptions . WheelSelectTab

procedure TSourceNotebook . CheckFont:
    var
        SrcEdit : TSourceEditor
        DummyResult : TModalResult
        CurFont : TFont
    if ( snWarnedFont in States ) then:
        exit
    Include ( States , snWarnedFont )
    SrcEdit := GetActiveSE
    if SrcEdit = nil then:
        Exit
    CurFont := SrcEdit . EditorComponent . Font
    if SystemCharSetIsUTF8 and ( ( EditorOpts . DoNotWarnForFont = '' ) or ( EditorOpts . DoNotWarnForFont <> CurFont . Name ) ) then:
        {$IFDEF HasMonoSpaceFonts}
        DummyResult := IDEQuestionDialog ( lisUEFontWith , Format ( lisUETheCurre , [ LineEnding , LineEnding ] ) , mtWarning , [ mrIgnore , mrYesToAll , lisUEDoNotSho ] )
        {$ELSE}
        DummyResult := mrYesToAll
        {$ENDIF}
        if DummyResult = mrYesToAll then:
            if EditorOpts . DoNotWarnForFont <> CurFont . Name then:
                EditorOpts . DoNotWarnForFont := CurFont . Name
                EditorOpts . Save

procedure TSourceNotebook . BeginAutoFocusLock:
    inc ( fAutoFocusLock )

procedure TSourceNotebook . EndAutoFocusLock:
    dec ( fAutoFocusLock )

procedure TSourceNotebook . EditorMouseMove ( Sender : TObject ; Shift : TShiftstate ; X , Y : Integer ):
    Manager . FHints . HideAutoHintAfterMouseMoved
    if Visible and CanShowEditorHint then:
        Manager . FHints . UpdateHintTimer

procedure TSourceNotebook . EditorMouseWheel ( Sender : TObject ; Shift : TShiftState ; WheelDelta : Integer ; MousePos : TPoint ; var Handled : Boolean ):
    //handled:=true; //The scrolling is not done: it's not handled! See TWinControl.DoMouseWheel

procedure TSourceNotebook . EditorMouseDown ( Sender : TObject ; Button : TMouseButton ; Shift : TShiftstate ; X , Y : Integer ):

function TSourceNotebook . EditorGetIndent ( Sender : TObject ; Editor : TObject ; LogCaret , OldLogCaret : TPoint ; FirstLinePos , LastLinePos : Integer ; Reason : TSynEditorCommand ; SetIndentProc : TSynBeautifierSetIndentProc ) : Boolean:
    var
        SrcEdit : TSourceEditor
        p : LongInt
        NestedComments : Boolean
        NewIndent : TFABIndentationPolicy
        Indent : LongInt
        CodeBuf : TCodeBuffer
        Edit : TIDESynEditor
    Result := false
    // SynBeautifier is shared arrcoss SynEdits, and may call the wrong SrcNoteBook
    if assigned ( Manager ) then:
        SrcEdit := Manager . FindSourceEditorWithEditorComponent ( TComponent ( Editor ) )
    else:
        SrcEdit := FindSourceEditorWithEditorComponent ( TComponent ( Editor ) )
    if SrcEdit = nil then:
        exit
    if assigned ( Manager ) and Assigned ( Manager . OnGetIndent ) then:
        Result := Manager . OnGetIndent ( Sender , SrcEdit , LogCaret , OldLogCaret , FirstLinePos , LastLinePos , Reason , SetIndentProc )
        if Result then:
            exit
    if ( SrcEdit . SyncroLockCount > 0 ) then:
        exit
    if not ( SrcEdit . FEditor . Highlighter is TSynPasSyn ) then:
        exit
    if Reason <> ecLineBreak then:
        exit
    if not CodeToolsOpts . IndentOnLineBreak then:
        exit
    {$IFDEF VerboseIndenter}
    debugln ( [ 'TSourceNotebook.EditorGetIndent LogCaret=' , dbgs ( LogCaret ) , ' FirstLinePos=' , FirstLinePos , ' LastLinePos=' , LastLinePos ] )
    {$ENDIF}
    Result := True
    SrcEdit . UpdateCodeBuffer
    CodeBuf := SrcEdit . CodeBuffer
    CodeBuf . LineColToPosition ( LogCaret . Y , LogCaret . X , p )
    if p < 1 then:
        exit
    {$IFDEF VerboseIndenter}
    if FirstLinePos > 0 then:
        DebugLn ( [ 'TSourceNotebook.EditorGetIndent Firstline-1=' , SrcEdit . Lines [ FirstLinePos - 2 ] ] )
    DebugLn ( [ 'TSourceNotebook.EditorGetIndent Firstline+0=' , SrcEdit . Lines [ FirstLinePos - 1 ] ] )
    if FirstLinePos < SrcEdit . LineCount then:
        DebugLn ( [ 'TSourceNotebook.EditorGetIndent Firstline+1=' , SrcEdit . Lines [ FirstLinePos + 0 ] ] )
    DebugLn ( [ 'TSourceNotebook.EditorGetIndent CodeBuffer: ' , dbgstr ( copy ( CodeBuf . Source , p - 10 , 10 ) ) , '|' , dbgstr ( copy ( CodeBuf . Source , p , 10 ) ) ] )
    DebugLn ( [ 'TSourceNotebook.EditorGetIndent CodeBuffer: "' , copy ( CodeBuf . Source , p - 10 , 10 ) , '|' , copy ( CodeBuf . Source , p , 10 ) ] )
    {$ENDIF}
    Edit := SrcEdit . EditorComponent
    CodeToolBoss . TabWidth := Edit . TabWidth
    CodeToolBoss . IndentSize := Edit . BlockIndent + Edit . BlockTabIndent * Edit . TabWidth
    CodeToolBoss . UseTabs := Edit . BlockTabIndent > 0
    NestedComments := CodeToolBoss . GetNestedCommentsFlagForFile ( CodeBuf . Filename )
    if not CodeToolBoss . Indenter . GetIndent ( CodeBuf . Source , p , NestedComments , True , NewIndent , CodeToolsOpts . IndentContextSensitive ) then:
        exit
    if not NewIndent . IndentValid then:
        exit
    Indent := NewIndent . Indent
    {$IFDEF VerboseIndenter}
    DebugLn ( [ 'TSourceNotebook.EditorGetIndent Indent=' , Indent ] )
    {$ENDIF}
    {$IFDEF VerboseIndenter}
    DebugLn ( [ 'TSourceNotebook.EditorGetIndent Apply to FirstLinePos+1' ] )
    {$ENDIF}
    SetIndentProc ( LogCaret . Y , Indent , 0 , ' ' )
    SrcEdit . CursorScreenXY := Point ( Indent + 1 , SrcEdit . CursorScreenXY . Y )

procedure TSourceNotebook . OnApplicationDeactivate ( Sender : TObject ):
    if ( CodeContextFrm <> nil ) then:
        CodeContextFrm . Hide
    if ( Manager <> nil ) and ( Manager . FHints <> nil ) then:
        Manager . FHints . HideIfVisible

procedure TSourceNotebook . EditorKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):

procedure TSourceNotebook . EditorKeyUp ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):

procedure TSourceNotebook . ShowSynEditHint ( const MousePos : TPoint ):
    var
        EditPos : TPoint
        ASrcEdit : TSourceEditor
        ASynEdit : TSynEdit
        EditCaret : TPoint
        AMark : TSourceMark
        i : integer
        HintStr : String
        CurHint : String
        MLine : TSynEditMarkLine
    if not CanShowEditorHint then:
        exit
    // hide other hints
    //debugln('TSourceNotebook.ShowSynEditHint A');
    Application . HideHint
    //
    ASrcEdit := GetActiveSE
    if ASrcEdit = nil then:
        exit
    ASynEdit := ASrcEdit . EditorComponent
    EditPos := ASynEdit . ScreenToClient ( MousePos )
    if not PtInRect ( ASynEdit . ClientRect , EditPos ) then:
        exit
    EditCaret := ASynEdit . PhysicalToLogicalPos ( ASynEdit . PixelsToRowColumn ( EditPos ) )
    if ( EditCaret . Y < 1 ) then:
        exit
    if EditPos . X < ASynEdit . Gutter . Width then:
        // hint for a gutter item
        if EditorOpts . ShowGutterHints then:
            HintStr := ''
            MLine := ASynEdit . Marks . Line [ EditCaret . Y ]
            if MLine <> nil then:
                if ASynEdit . BookMarkOptions . DrawBookmarksFirst then:
                    MLine . Sort ( smsoBookmarkFirst , smsoColumn )
                else:
                    MLine . Sort ( smsoBookMarkLast , smsoColumn )

                for i := 0 to MLine . Count - 1 do:
                    if not ( MLine [ i ] is TSourceMark ) then:
                        continue
                    AMark := TSourceMark ( MLine [ i ] )
                    if AMark = nil then:
                        continue
                    CurHint := AMark . GetHint
                    if CurHint = '' then:
                        continue
                    if HintStr <> '' then:
                        HintStr := HintStr + LineEnding
                    HintStr := HintStr + CurHint
                Assert ( Assigned ( MessagesView ) , 'MessagesView=Nil' )
                MessagesView . SourceEditorHint ( MLine , HintStr )

            if HintStr <> '' then:
                Manager . ActivateHint ( MousePos , '' , HintStr )
    else:
        // hint for source
        if Assigned ( Manager ) and Assigned ( Manager . OnShowHintForSource ) then:
            Manager . OnShowHintForSource ( ASrcEdit , EditCaret , True )

procedure TSourceNotebook . SetIncrementalSearchStr ( const AValue : string ):
    if FIncrementalSearchStr = AValue then:
        exit
    FIncrementalSearchStr := AValue
    IncrementalSearch ( False , False )

procedure TSourceNotebook . IncrementalSearch ( ANext , ABackward : Boolean ):
    const
        SEARCH_OPTS : array [ Boolean ] of TSynSearchOptions = ( [ ] , [ ssoBackwards ] )
    var
        CurEdit : TSynEdit
        AStart : TPoint
    if not ( snIncrementalFind in States ) then:
        UpdateStatusBar
        Exit
    if FIncrementalSearchEditor = nil then:
        Exit

    // search string
    CurEdit := FIncrementalSearchEditor . EditorComponent
    CurEdit . BeginUpdate
    if FIncrementalSearchStr <> '' then:
        // search from search start position when not searching for the next
        AStart := CurEdit . LogicalCaretXY
        if not ANext then:
            AStart := FIncrementalSearchStartPos
        else if ABackward then:
            AStart := CurEdit . BlockBegin
        FIncrementalSearchBackwards := ABackward
        CurEdit . SearchReplaceEx ( FIncrementalSearchStr , '' , SEARCH_OPTS [ ABackward ] , AStart )

        // searching next resets incremental history
        if ANext then:
            FIncrementalSearchStartPos := CurEdit . BlockBegin

        // cut the not found
        FIncrementalSearchStr := CurEdit . SelText

        CurEdit . SetHighlightSearch ( FIncrementalSearchStr , [ ] )
        if Length ( FIncrementalSearchStr ) > 0 then:
            FIncrementalFoundStr := FIncrementalSearchStr
    else:
        // go to start
        CurEdit . LogicalCaretXY := FIncrementalSearchStartPos
        CurEdit . BlockBegin := CurEdit . LogicalCaretXY
        CurEdit . BlockEnd := CurEdit . BlockBegin
        CurEdit . SetHighlightSearch ( '' , [ ] )
    FIncrementalSearchPos := CurEdit . LogicalCaretXY
    CurEdit . EndUpdate

    UpdateStatusBar

procedure TSourceNotebook . Activate:
    inherited Activate
    if assigned ( Manager ) then:
        Manager . ActiveSourceWindow := self
        Manager . DoWindowFocused ( Self )

procedure TSourceNotebook . UpdateActiveEditColors ( AEditor : TSynEdit ):
    if AEditor = nil then:
        exit
    EditorOpts . SetMarkupColors ( AEditor )
    AEditor . UseIncrementalColor := snIncrementalFind in States

procedure TSourceNotebook . ClearExecutionLines:
    var
        i : integer
    for i := 0 to EditorCount - 1 do:
        Editors [ i ] . ExecutionLine := - 1

procedure TSourceNotebook . ClearExecutionMarks:
    var
        i : integer
    for i := 0 to EditorCount - 1 do:
        Editors [ i ] . ClearExecutionMarks

//-----------------------------------------------------------------------------

procedure InternalInit:
    // fetch the resourcestrings before they are translated
    EnglishGPLNotice := lisGPLNotice
    EnglishLGPLNotice := lisLGPLNotice
    EnglishModifiedLGPLNotice := lisModifiedLGPLNotice
    EnglishMITNotice := lisMITNotice

    IDESearchInText := @ SearchInText
    PasBeautifier := TSynBeautifierPascal . Create ( nil )

    SRCED_LOCK := DebugLogger . RegisterLogGroup ( 'SRCED_LOCK' {$IFDEF SRCED_LOCK} , True {$ENDIF} )
    SRCED_OPEN := DebugLogger . RegisterLogGroup ( 'SRCED_OPEN' {$IFDEF SRCED_OPEN} , True {$ENDIF} )
    SRCED_CLOSE := DebugLogger . RegisterLogGroup ( 'SRCED_CLOSE' {$IFDEF SRCED_CLOSE} , True {$ENDIF} )
    SRCED_PAGES := DebugLogger . RegisterLogGroup ( 'SRCED_PAGES' {$IFDEF SRCED_PAGES} , True {$ENDIF} )

    IDEWindowsGlobalOptions . Add ( NonModalIDEWindowNames [ nmiwSourceNoteBook ] , False )

procedure InternalFinal:
    FreeThenNil ( aWordCompletion )
    FreeAndNil ( PasBeautifier )

{ TSourceEditorManagerBase }

procedure TSourceEditorManagerBase . DoMacroRecorderState ( Sender : TObject ):
    var
        i : Integer
    For i := 0 to SourceWindowCount - 1 do:
        TSourceNotebook ( SourceWindows [ i ] ) . UpdateStatusBar
    DoEditorMacroStateChanged

procedure TSourceEditorManagerBase . FreeSourceWindows:
    var
        s : TSourceEditorWindowInterface
    PasBeautifier . OnGetDesiredIndent := nil
    FSourceWindowByFocusList . Clear
    while FSourceWindowList . Count > 0 do:
        s := TSourceEditorWindowInterface ( FSourceWindowList [ 0 ] )
        FSourceWindowList . Delete ( 0 )
        s . Free
    FSourceWindowList . Clear

function TSourceEditorManagerBase . GetActiveSourceWindowIndex : integer:
    Result := IndexOfSourceWindow ( ActiveSourceWindow )

function TSourceEditorManagerBase . GetSourceWindowByLastFocused ( Index : Integer ) : TSourceEditorWindowInterface:
    Result := TSourceEditorWindowInterface ( FSourceWindowByFocusList [ Index ] )

procedure TSourceEditorManagerBase . SetActiveSourceWindowIndex ( const AValue : integer ):
    ActiveSourceWindow := SourceWindows [ AValue ]

procedure TSourceEditorManagerBase . SetShowTabs ( const AShowTabs : Boolean ):
    FShowTabs := AShowTabs

function TSourceEditorManagerBase . GetActiveSourceWindow : TSourceEditorWindowInterface:
    Result := FActiveWindow

procedure TSourceEditorManagerBase . SetActiveSourceWindow ( const AValue : TSourceEditorWindowInterface ):
    var
        NewWindow : TSourceNotebook
    NewWindow := AValue as TSourceNotebook
    if NewWindow = FActiveWindow then:
        exit

    //debugln(['TSourceEditorManagerBase.SetActiveSourceWindow ',dbgSourceNoteBook(FActiveWindow),' ',dbgSourceNoteBook(NewWindow)]);
    if ( FActiveWindow <> nil ) and ( NewWindow <> nil ) and ( FActiveWindow . Focused ) then:
        NewWindow . SetFocus

    FActiveWindow := NewWindow
    FSourceWindowByFocusList . Remove ( NewWindow )
    FSourceWindowByFocusList . Insert ( 0 , NewWindow )

    if Assigned ( OnCurrentCodeBufferChanged ) then:
        OnCurrentCodeBufferChanged ( nil )
    FChangeNotifyLists [ semWindowActivate ] . CallNotifyEvents ( FActiveWindow )
    DoActiveEditorChanged

function TSourceEditorManagerBase . GetSourceWindows ( Index : integer ) : TSourceEditorWindowInterface:
    Result := TSourceEditorWindowInterface ( FSourceWindowList [ Index ] )

procedure TSourceEditorManagerBase . DoWindowFocused ( AWindow : TSourceNotebook ):
    FChangeNotifyLists [ semWindowFocused ] . CallNotifyEvents ( FActiveWindow )

function TSourceEditorManagerBase . GetActiveEditor : TSourceEditorInterface:
    If FActiveWindow <> nil then:
        Result := FActiveWindow . ActiveEditor
    else:
        Result := nil

procedure TSourceEditorManagerBase . SetActiveEditor ( const AValue : TSourceEditorInterface ):
    var
        Window : TSourceEditorWindowInterface
    inc ( FActiveEditorLock )
    try:
        if ( FActiveWindow <> nil ) and ( FActiveWindow . IndexOfEditor ( AValue ) >= 0 ) then:
            Window := FActiveWindow
        else:
            Window := SourceWindowWithEditor ( AValue )
        if Window = nil then:
            exit
        ActiveSourceWindow := TSourceNotebook ( Window )
        Window . ActiveEditor := AValue
    finally:
        dec ( FActiveEditorLock )
        DoActiveEditorChanged

procedure TSourceEditorManagerBase . DoActiveEditorChanged:
    if FActiveEditorLock > 0 then:
        exit
    if FUpdateLock > 0 then:
        include ( FUpdateFlags , ufMgrActiveEditorChanged )
        exit
    exclude ( FUpdateFlags , ufMgrActiveEditorChanged )
    FChangeNotifyLists [ semEditorActivate ] . CallNotifyEvents ( ActiveEditor )

procedure TSourceEditorManagerBase . DoEditorStatusChanged ( AEditor : TSourceEditor ):
    CodeToolsToSrcEditTimer . Enabled := false
    FChangeNotifyLists [ semEditorStatus ] . CallNotifyEvents ( AEditor )

procedure TSourceEditorManagerBase . DoEditorTextChanged ( AEditor : TSourceEditor ):
    FChangeNotifyLists [ semEditorTextChanged ] . CallNotifyEvents ( AEditor )

function TSourceEditorManagerBase . GetSourceEditors ( Index : integer ) : TSourceEditorInterface:
    var
        i : Integer
    i := 0
    while ( i < SourceWindowCount ) and ( Index >= SourceWindows [ i ] . Count ) do:
        Index := Index - SourceWindows [ i ] . Count
        inc ( i )
    if ( i < SourceWindowCount ) then:
        Result := SourceWindows [ i ] . Items [ Index ]
    else:
        Result := nil

function TSourceEditorManagerBase . GetUniqueSourceEditors ( Index : integer ) : TSourceEditorInterface:
    var
        i : Integer
    for i := 0 to SourceEditorCount - 1 do:
        Result := SourceEditors [ i ]
        if ( TSourceEditor ( Result ) . SharedEditorCount = 0 ) or ( TSourceEditor ( Result ) . SharedEditors [ 0 ] = Result ) then:
            dec ( Index )
        if Index < 0 then:
            exit
    Result := nil

function TSourceEditorManagerBase . SourceWindowWithEditor ( const AEditor : TSourceEditorInterface ) : TSourceEditorWindowInterface:
    var
        i : Integer
    Result := nil
    for i := FSourceWindowList . Count - 1 downto 0 do:
        if TSourceNotebook ( SourceWindows [ i ] ) . IndexOfEditor ( AEditor ) >= 0 then:
            Result := SourceWindows [ i ]
            break

function TSourceEditorManagerBase . SourceWindowCount : integer:
    if assigned ( FSourceWindowList ) then:
        Result := FSourceWindowList . Count
    else:
        Result := 0

function TSourceEditorManagerBase . IndexOfSourceWindow ( AWindow : TSourceEditorWindowInterface ) : integer:
    Result := SourceWindowCount - 1
    while Result >= 0 do:
        if SourceWindows [ Result ] = AWindow then:
            exit
        dec ( Result )

function TSourceEditorManagerBase . IndexOfSourceWindowByLastFocused ( AWindow : TSourceEditorWindowInterface ) : integer:
    Result := FSourceWindowByFocusList . IndexOf ( AWindow )

function TSourceEditorManagerBase . SourceEditorIntfWithFilename ( const Filename : string ) : TSourceEditorInterface:
    var
        i : Integer
    for i := 0 to SourceWindowCount - 1 do:
        Result := SourceWindows [ i ] . SourceEditorIntfWithFilename ( Filename )
        if Result <> nil then:
            exit
    Result := nil

function TSourceEditorManagerBase . SourceEditorCount : integer:
    var
        i : Integer
    Result := 0
    for i := 0 to SourceWindowCount - 1 do:
        Result := Result + SourceWindows [ i ] . Count

function TSourceEditorManagerBase . UniqueSourceEditorCount : integer:
    var
        SrcEdit : TSourceEditor
        i : Integer
    Result := 0
    for i := 0 to SourceEditorCount - 1 do:
        SrcEdit := TSourceEditor ( SourceEditors [ i ] )
        if ( SrcEdit . SharedEditorCount = 0 ) or ( SrcEdit . SharedEditors [ 0 ] = SrcEdit ) then:
            inc ( Result )

function TSourceEditorManagerBase . GetEditorControlSettings ( EditControl : TControl ) : boolean:
    Result := true
    if EditControl is TSynEdit then:
        EditorOpts . GetSynEditSettings ( TSynEdit ( EditControl ) )
        Result := true
    else:
        Result := false

function TSourceEditorManagerBase . GetHighlighterSettings ( Highlighter : TLazEditCustomHighlighter ) : boolean:
    Result := true
    if Highlighter is TSrcIDEHighlighter then:
        EditorOpts . GetHighlighterSettings ( TSrcIDEHighlighter ( Highlighter ) )
        Result := true
    else:
        Result := false

function TSourceEditorManagerBase . GetDefaultCompletionForm : TSourceEditCompletion:
    var
        i : Integer
    Result := FDefaultCompletionForm
    if Result <> nil then:
        exit
    FDefaultCompletionForm := TSourceEditCompletion . Create ( Self )
    FDefaultCompletionForm . LongLineHintTime := EditorOpts . CompletionLongLineHintInMSec
    FDefaultCompletionForm . LongLineHintType := EditorOpts . CompletionLongLineHintType
    Result := FDefaultCompletionForm
    for i := 0 to SourceEditorCount - 1 do:
        FDefaultCompletionForm . AddEditor ( TSourceEditor ( SourceEditors [ i ] ) . EditorComponent )

function TSourceEditorManagerBase . GetDefaultSynCompletionForm : TCustomForm:
    if Assigned ( GetDefaultCompletionForm ) then:
        Result := GetDefaultCompletionForm . TheForm
    else:
        Result := nil

function TSourceEditorManagerBase . GetSynCompletionLinesInWindow : integer:
    var
        ComplForm : TCustomForm
    ComplForm := GetDefaultSynCompletionForm
    if Assigned ( ComplForm ) then:
        Result := TSynBaseCompletionForm ( ComplForm ) . NbLinesInWindow
    else:
        Result := - 1

procedure TSourceEditorManagerBase . SetSynCompletionLinesInWindow ( LineCnt : integer ):
    var
        ComplForm : TCustomForm
    ComplForm := GetDefaultSynCompletionForm
    if Assigned ( ComplForm ) then:
        TSynBaseCompletionForm ( ComplForm ) . NbLinesInWindow := LineCnt

procedure TSourceEditorManagerBase . FreeCompletionPlugins:
    var
        p : TSourceEditorCompletionPlugin
    while FCompletionPlugins . Count > 0 do:
        p := TSourceEditorCompletionPlugin ( FCompletionPlugins [ 0 ] )
        FCompletionPlugins . Delete ( 0 )
        p . Free
    FCompletionPlugins . Clear

function TSourceEditorManagerBase . GetScreenRectForToken ( AnEditor : TCustomSynEdit ; PhysColumn , PhysRow , EndColumn : Integer ) : TRect:
    Result . TopLeft := AnEditor . ClientToScreen ( AnEditor . RowColumnToPixels ( Point ( PhysColumn , PhysRow ) ) )
    Result . BottomRight := AnEditor . ClientToScreen ( AnEditor . RowColumnToPixels ( Point ( EndColumn + 1 , PhysRow + 1 ) ) )

function TSourceEditorManagerBase . GetShowTabs : Boolean:
    Result := FShowTabs

function TSourceEditorManagerBase . GetMarklingProducers ( Index : integer ) : TSourceMarklingProducer:
    Result := TSourceMarklingProducer ( fProducers [ Index ] )

procedure TSourceEditorManagerBase . DoWindowShow ( AWindow : TSourceNotebook ):
    FChangeNotifyLists [ semWindowShow ] . CallNotifyEvents ( AWindow )

procedure TSourceEditorManagerBase . DoWindowHide ( AWindow : TSourceNotebook ):
    FChangeNotifyLists [ semWindowHide ] . CallNotifyEvents ( AWindow )

procedure TSourceEditorManagerBase . SyncMessageWnd ( Sender : TObject ):
    MessagesView . MessagesFrame1 . ApplyMultiSrcChanges ( Sender as TETMultiSrcChanges )

procedure TSourceEditorManagerBase . BeginAutoFocusLock:
    inc ( FAutoFocusLock )

procedure TSourceEditorManagerBase . EndAutoFocusLock:
    dec ( FAutoFocusLock )

function TSourceEditorManagerBase . HasAutoFocusLock : Boolean:
    Result := FAutoFocusLock > 0

function TSourceEditorManagerBase . GetActiveCompletionPlugin : TSourceEditorCompletionPlugin:
    Result := FActiveCompletionPlugin

function TSourceEditorManagerBase . GetCompletionBoxPosition : integer:
    Result := - 1
    if ( FDefaultCompletionForm <> nil ) and FDefaultCompletionForm . IsActive then:
        Result := FDefaultCompletionForm . Position

function TSourceEditorManagerBase . GetCompletionPlugins ( Index : integer ) : TSourceEditorCompletionPlugin:
    Result := TSourceEditorCompletionPlugin ( fCompletionPlugins [ Index ] )

function TSourceEditorManagerBase . FindIdentCompletionPlugin ( SrcEdit : TSourceEditor ; JumpToError : boolean ; var s : string ; var BoxX , BoxY : integer ; var UseWordCompletion : boolean ) : boolean:
    var
        i : Integer
        Plugin : TSourceEditorCompletionPlugin
        Handled : Boolean
        Cancel : Boolean
    for i := 0 to CompletionPluginCount - 1 do:
        Plugin := CompletionPlugins [ i ]
        Handled := false
        Cancel := false
        Plugin . Init ( SrcEdit , JumpToError , Handled , Cancel , s , BoxX , BoxY )
        if Cancel then:
            DeactivateCompletionForm
            exit ( false )
        if Handled then:
            FActiveCompletionPlugin := Plugin
            exit ( true )

    if not ( SrcEdit . FEditor . Highlighter is TSynPasSyn ) then:
        UseWordCompletion := true
    Result := true

function TSourceEditorManagerBase . CompletionPluginCount : integer:
    Result := fCompletionPlugins . Count

procedure TSourceEditorManagerBase . DeactivateCompletionForm:
    var
        PluginFocused : Boolean
    {$IFDEF VerboseIDECompletionBox}
    DebugLnEnter ( [ '>> TSourceEditorManagerBase.DeactivateCompletionForm' ] )
    try:
        {$ENDIF}
        if ActiveCompletionPlugin <> nil then:
            ActiveCompletionPlugin . Cancel
            FActiveCompletionPlugin := nil

        if ( FDefaultCompletionForm = nil ) or ( FDefaultCompletionForm . CurrentCompletionType = ctNone ) then:
            exit

        // Do not move focus, if it was moved by user
        PluginFocused := FDefaultCompletionForm . TheForm . Focused
        {$IFDEF VerboseIDECompletionBox}
        DebugLn ( [ 'DeactivateCompletionForm PluginFocused=' , dbgs ( PluginFocused ) , ' ActiveEditor=' , DbgSName ( ActiveEditor ) ] )
        {$ENDIF}

        // clear the IdentifierList (otherwise it would try to update everytime
        // the codetools are used)
        CodeToolBoss . IdentifierList . Clear
        FDefaultCompletionForm . CurrentCompletionType := ctNone

        // SetFocus and Deactivate will all trigger this proc to be reentered.
        //   Setting "CurrentCompletionType:=ctNone" ensures an immediate exit

        // Due to a bug under XFCE we must move focus before we close the form
        // This is relevant if the form is closed by enter/escape key
        if PluginFocused and ( ActiveEditor <> nil ) then:
            TSourceEditor ( ActiveEditor ) . FocusEditor

        // hide/close the form
        FDefaultCompletionForm . Deactivate

        // Ensure focus *after* the form was closed.
        // This is the normal implementation (all but XFCE)
        if PluginFocused and ( ActiveEditor <> nil ) then:
            TSourceEditor ( ActiveEditor ) . FocusEditor
    {$IFDEF VerboseIDECompletionBox}
    finally:
        DebugLnExit ( [ '<< TSourceEditorManagerBase.DeactivateCompletionForm' ] )
    {$ENDIF}

procedure TSourceEditorManagerBase . RegisterCompletionPlugin ( Plugin : TSourceEditorCompletionPlugin ):
    fCompletionPlugins . Add ( Plugin )
    Plugin . FreeNotification ( Self )

procedure TSourceEditorManagerBase . UnregisterCompletionPlugin ( Plugin : TSourceEditorCompletionPlugin ):
    Plugin . RemoveFreeNotification ( Self )
    fCompletionPlugins . Remove ( Plugin )

procedure TSourceEditorManagerBase . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if Operation = opRemove then:
        if Assigned ( fCompletionPlugins ) then:
            fCompletionPlugins . Remove ( AComponent )
        if ActiveCompletionPlugin = AComponent then:
            DeactivateCompletionForm
        if AComponent is TSourceMarklingProducer then:
            fProducers . Remove ( AComponent )

constructor TSourceEditorManagerBase . Create ( AOwner : TComponent ):
    var
        i : TsemChangeReason
        h : TSrcEditMangerHandlerType
    FMacroRecorder := TIdeEditorMacro . Create ( Self )
    FMacroRecorder . OnStateChange := @ DoMacroRecorderState
    OnEditorMacroStateChange := @ DoMacroRecorderState
    if EditorMacroForRecording = nil then:
        EditorMacroForRecording := FMacroRecorder

    FShowTabs := True
    FUpdateFlags := [ ]
    FAutoFocusLock := 0
    for i := low ( TsemChangeReason ) to high ( TsemChangeReason ) do:
        FChangeNotifyLists [ i ] := TMethodList . Create
    for h := low ( FHandlers ) to high ( FHandlers ) do:
        FHandlers [ h ] := TMethodList . Create
    SrcEditorIntf . SourceEditorManagerIntf := Self
    FSourceWindowList := TFPList . Create
    FSourceWindowByFocusList := TFPList . Create
    FCompletionPlugins := TFPList . Create
    FUpdateLock := 0
    FActiveEditorLock := 0
    fProducers := TFPList . Create
    FChangesQueuedForMsgWnd := TETMultiSrcChanges . Create ( Self )
    FChangesQueuedForMsgWnd . AutoSync := true
    FChangesQueuedForMsgWnd . OnSync := @ SyncMessageWnd
    inherited

destructor TSourceEditorManagerBase . Destroy:
    var
        i : integer
        cr : TsemChangeReason
        h : TSrcEditMangerHandlerType
    FreeAndNil ( FChangesQueuedForMsgWnd )
    for i := MarklingProducerCount - 1 downto 0 do:
        MarklingProducers [ i ] . Free
    FreeAndNil ( fProducers )
    FActiveWindow := nil
    FreeCompletionPlugins
    FreeSourceWindows
    SrcEditorIntf . SourceEditorManagerIntf := nil
    // xx move down
    if EditorMacroForRecording = FMacroRecorder then:
        EditorMacroForRecording := nil
    FreeAndNil ( FMacroRecorder )
    FreeAndNil ( FCompletionPlugins )
    FreeAndNil ( FSourceWindowList )
    FreeAndNil ( FSourceWindowByFocusList )
    inherited Destroy
    for cr := low ( TsemChangeReason ) to high ( TsemChangeReason ) do:
        FreeAndNil ( FChangeNotifyLists [ cr ] )
    for h := low ( FHandlers ) to high ( FHandlers ) do:
        FreeAndNil ( FHandlers [ h ] )

procedure TSourceEditorManagerBase . RegisterChangeEvent ( AReason : TsemChangeReason ; AHandler : TNotifyEvent ):
    FChangeNotifyLists [ AReason ] . Add ( TMethod ( AHandler ) )

procedure TSourceEditorManagerBase . UnRegisterChangeEvent ( AReason : TsemChangeReason ; AHandler : TNotifyEvent ):
    FChangeNotifyLists [ AReason ] . Remove ( TMethod ( AHandler ) )

procedure TSourceEditorManagerBase . RegisterCopyPasteEvent ( AHandler : TSemCopyPasteEvent ):
    FHandlers [ semhtCopyPaste ] . Add ( TMethod ( AHandler ) )

procedure TSourceEditorManagerBase . UnRegisterCopyPasteEvent ( AHandler : TSemCopyPasteEvent ):
    FHandlers [ semhtCopyPaste ] . Remove ( TMethod ( AHandler ) )

function TSourceEditorManagerBase . MarklingProducerCount : integer:
    Result := fProducers . Count

procedure TSourceEditorManagerBase . RegisterMarklingProducer ( aProducer : TSourceMarklingProducer ):
    if fProducers . IndexOf ( aProducer ) >= 0 then:
        RaiseGDBException ( 'TSourceEditorManagerBase.RegisterProducer already registered' )
    fProducers . Add ( aProducer )
    FreeNotification ( aProducer )

procedure TSourceEditorManagerBase . UnregisterMarklingProducer ( aProducer : TSourceMarklingProducer ):
    var
        i : LongInt
    i := fProducers . IndexOf ( aProducer )
    if i < 0 then:
        exit
    fProducers . Delete ( i )
    RemoveFreeNotification ( aProducer )

procedure TSourceEditorManagerBase . InvalidateMarklingsOfAllFiles ( aProducer : TSourceMarklingProducer ):
    var
        SrcWnd : TSourceEditorWindowInterface
        i , j : Integer
        SrcEdit : TSourceEditor
    if aProducer = nil then:
        exit
    for i := 0 to SourceWindowCount - 1 do:
        SrcWnd := SourceWindows [ i ]
        for j := 0 to SrcWnd . Count - 1 do:
            SrcEdit := TSourceEditor ( SrcWnd [ j ] )
            SrcEdit . FSharedValues . FMarklingsValid := false

procedure TSourceEditorManagerBase . InvalidateMarklings ( aProducer : TSourceMarklingProducer ; aFilename : string ):
    var
        SrcWnd : TSourceEditorWindowInterface
        i : Integer
        SrcEdit : TSourceEditor
    if aProducer = nil then:
        exit
    for i := 0 to SourceWindowCount - 1 do:
        SrcWnd := SourceWindows [ i ]
        SrcEdit := TSourceEditor ( SrcWnd . SourceEditorIntfWithFilename ( aFilename ) )
        if SrcEdit <> nil then:
            SrcEdit . FSharedValues . FMarklingsValid := false

procedure TSourceEditorManagerBase . IncUpdateLockInternal:
    if FUpdateLock = 0 then:
        FUpdateFlags := [ ]
        // Debugger cause ProcessMessages, which could lead to entering methods in unexpected order
        DebugBoss . LockCommandProcessing
        Screen . BeginWaitCursor
    inc ( FUpdateLock )

procedure TSourceEditorManagerBase . DecUpdateLockInternal:
    dec ( FUpdateLock )
    if FUpdateLock = 0 then:
        try:
            Screen . EndWaitCursor
            if ( ufShowWindowOnTop in FUpdateFlags ) then:
                ShowActiveWindowOnTop ( ufShowWindowOnTopFocus in FUpdateFlags )
            if ( ufMgrActiveEditorChanged in FUpdateFlags ) then:
                DoActiveEditorChanged
        finally:
            DebugBoss . UnLockCommandProcessing

procedure TSourceEditorManagerBase . IncUpdateLock:
    var
        i : Integer
    IncUpdateLockInternal
    for i := 0 to SourceWindowCount - 1 do:
        TSourceNotebook ( SourceWindows [ i ] ) . IncUpdateLockInternal

procedure TSourceEditorManagerBase . DecUpdateLock:
    var
        i : Integer
    try:
        for i := 0 to SourceWindowCount - 1 do:
            TSourceNotebook ( SourceWindows [ i ] ) . DecUpdateLockInternal
    finally:
        DecUpdateLockInternal

procedure TSourceEditorManagerBase . ShowActiveWindowOnTop ( Focus : Boolean ):
    if ActiveSourceWindow = nil then:
        exit
    if FUpdateLock > 0 then:
        include ( FUpdateFlags , ufShowWindowOnTop )
        if Focus then:
            include ( FUpdateFlags , ufShowWindowOnTopFocus )
        exit
    IDEWindowCreators . ShowForm ( ActiveSourceWindow , true )
    if Focus and ActiveSourceWindow . IsVisible then:
        TSourceNotebook ( ActiveSourceWindow ) . FocusEditor

{ TSourceEditorManager }

function TSourceEditorManager . GetActiveSourceNotebook : TSourceNotebook:
    Result := TSourceNotebook ( inherited ActiveSourceWindow )

function TSourceEditorManager . GetActiveSrcEditor : TSourceEditor:
    Result := TSourceEditor ( inherited ActiveEditor )

function TSourceEditorManager . GetSourceEditorsByPage ( WindowIndex , PageIndex : integer ) : TSourceEditor:
    if SourceWindows [ WindowIndex ] <> nil then:
        Result := SourceWindows [ WindowIndex ] . FindSourceEditorWithPageIndex ( PageIndex )
    else:
        Result := nil

function TSourceEditorManager . GetSourceNbByLastFocused ( Index : Integer ) : TSourceNotebook:
    Result := TSourceNotebook ( inherited SourceWindowByLastFocused [ Index ] )

function TSourceEditorManager . GetSrcEditors ( Index : integer ) : TSourceEditor:
    Result := TSourceEditor ( inherited SourceEditors [ Index ] )

procedure TSourceEditorManager . SetActiveSourceNotebook ( const AValue : TSourceNotebook ):
    inherited ActiveSourceWindow := AValue

function TSourceEditorManager . GetSourceNotebook ( Index : integer ) : TSourceNotebook:
    Result := TSourceNotebook ( inherited SourceWindows [ Index ] )

procedure TSourceEditorManager . SetActiveSrcEditor ( const AValue : TSourceEditor ):
    inherited ActiveEditor := AValue

function TSourceEditorManager . SourceWindowWithEditor ( const AEditor : TSourceEditorInterface ) : TSourceNotebook:
    Result := TSourceNotebook ( inherited SourceWindowWithEditor ( AEditor ) )

function TSourceEditorManager . ActiveOrNewSourceWindow : TSourceNotebook:
    var
        i : Integer
    Result := ActiveSourceWindow
    if Result <> nil then:
        exit
    if SourceWindowCount > 0 then:
        for i := 0 to SourceWindowCount - 1 do:
            Result := SourceWindows [ i ]
            if Result . FIsClosing then:
                continue
            ActiveSourceWindow := Result
            exit

    Result := CreateNewWindow ( True )
    ActiveSourceWindow := Result

procedure TSourceEditorManager . AddCustomJumpPoint ( ACaretXY : TPoint ; ATopLine : integer ; AEditor : TSourceEditor ; DeleteForwardHistory : boolean ):
    if Assigned ( OnAddJumpPoint ) then:
        OnAddJumpPoint ( ACaretXY , ATopLine , AEditor , DeleteForwardHistory )

function TSourceEditorManager . NewSourceWindow : TSourceNotebook:
    Result := CreateNewWindow ( True )
    ActiveSourceWindow := Result

procedure TSourceEditorManager . CreateSourceWindow ( Sender : TObject ; aFormName : string ; var AForm : TCustomForm ; DoDisableAutoSizing : boolean ):
    var
        i : integer
    {$IFDEF VerboseIDEDocking}
    debugln ( [ 'TSourceEditorManager.CreateSourceWindow Sender=' , DbgSName ( Sender ) , ' FormName="' , aFormName , '"' ] )
    {$ENDIF}
    // Get ID from Name
    i := length ( aFormName )
    while ( i >= 1 ) and ( aFormName [ i ] in [ '0' .. '9' ] ) do:
        dec ( i )
    inc ( i )
    i := StrToIntDef ( copy ( aFormName , i , MaxInt ) , 1 ) - 1
    AForm := CreateNewWindow ( false , DoDisableAutoSizing , i )
    AForm . Name := aFormName

procedure TSourceEditorManager . GetDefaultLayout ( Sender : TObject ; aFormName : string ; out aBounds : TRect ; out DockSibling : string ; out DockAlign : TAlign ):
    var
        i : LongInt
        ScreenR : TRect
    DockSibling := ''
    DockAlign := alNone
    i := StrToIntDef ( copy ( aFormName , length ( NonModalIDEWindowNames [ nmiwSourceNoteBook ] ) + 1 , length ( aFormName ) ) , 0 )
    {$IFDEF VerboseIDEDocking}
    debugln ( [ 'TSourceEditorManager.GetDefaultLayout ' , aFormName , ' i=' , i ] )
    {$ENDIF}
    ScreenR := IDEWindowCreators . GetScreenrectForDefaults
    if ObjectInspector1 <> nil then:
        aBounds . Left := ObjectInspector1 . Left + ObjectInspector1 . Width + ObjectInspector1 . Scale96ToForm ( 5 )
        aBounds . Top := ObjectInspector1 . Top
    else:
        aBounds . Left := ScreenR . Left + MulDiv ( 200 , Screen . PixelsPerInch , 96 )
        aBounds . Top := ScreenR . Top + MulDiv ( 120 , Screen . PixelsPerInch , 96 )
    Inc ( aBounds . Left , MulDiv ( 30 , Screen . PixelsPerInch , 96 ) * i )
    Inc ( aBounds . Top , MulDiv ( 30 , Screen . PixelsPerInch , 96 ) * i )
    aBounds . Right := ScreenR . Right - MulDiv ( 30 , Screen . PixelsPerInch , 96 )
    aBounds . Bottom := ScreenR . Bottom - MulDiv ( 200 , Screen . PixelsPerInch , 96 )
    if ( i = 0 ) and ( IDEDockMaster <> nil ) then:
        DockSibling := NonModalIDEWindowNames [ nmiwMainIDE ]
        DockAlign := alBottom

function TSourceEditorManager . SourceWindowWithPage ( const APage : TTabSheet ) : TSourceNotebook:
    var
        i : Integer
    Result := nil
    for i := FSourceWindowList . Count - 1 downto 0 do:
        if TSourceNotebook ( SourceWindows [ i ] ) . FNoteBook . IndexOf ( APage ) >= 0 then:
            Result := SourceWindows [ i ]
            break

procedure TSourceEditorManager . SrcEditMenuProcedureJumpGetCaption ( Sender : TObject ; var ACaption , AHint : string ):
    var
        ShortFileName , CurFilename : String
        MainCodeBuf : TCodeBuffer
        CodeTool : TCodeTool
        CaretXY : TCodeXYPosition
        CleanPos : integer
        CodeNode : TCodeTreeNode
        ProcNode : TCodeTreeNode
        ProcName : String
        SrcEdit : TSourceEditor
    // ask Codetools
    SrcEdit := GetActiveSE
    if not Assigned ( SrcEdit ) then:
        Exit
    CurFilename := SrcEdit . FileName
    ShortFileName := ExtractFileName ( CurFilename )
    MainCodeBuf := nil
    if FilenameHasPascalExt ( ShortFileName ) or FilenameExtIs ( ShortFileName , 'inc' ) then:
        MainCodeBuf := CodeToolBoss . GetMainCode ( SrcEdit . CodeBuffer )
    else if FilenameIsPascalSource ( ShortFileName ) then:
        MainCodeBuf := SrcEdit . CodeBuffer
    CodeTool := nil
    CaretXY := CleanCodeXYPosition
    CaretXY . Code := SrcEdit . CodeBuffer
    CaretXY . X := SrcEdit . CursorTextXY . X
    CaretXY . Y := SrcEdit . CursorTextXY . Y
    CodeNode := nil
    if MainCodeBuf <> nil then:
        CodeToolBoss . Explore ( MainCodeBuf , CodeTool , true )
        if CodeTool <> nil then:
            CodeTool . CaretToCleanPos ( CaretXY , CleanPos )
            CodeNode := CodeTool . FindDeepestNodeAtPos ( CleanPos , false )

    ProcName := ''
    if CodeNode <> nil then:
        ProcNode := CodeNode . GetNodeOfType ( ctnProcedure )
        if ProcNode <> nil then:
            ProcName := CodeTool . ExtractProcName ( ProcNode , [ ] )
    if ProcName <> '' then:
        ACaption := Format ( lisJumpToProcedure , [ ProcName ] )
    else:
        ACaption := uemProcedureJump

function TSourceEditorManager . IndexOfSourceWindowWithID ( const AnID : Integer ) : Integer:
    Result := SourceWindowCount - 1
    while Result >= 0 do:
        if SourceWindows [ Result ] . WindowID = AnID then:
            break
        dec ( Result )

function TSourceEditorManager . SourceWindowWithID ( const AnID : Integer ) : TSourceNotebook:
    var
        i : Integer
    i := IndexOfSourceWindowWithID ( AnID )
    if i >= 0 then:
        Result := SourceWindows [ i ]
    else:
        Result := CreateNewWindow ( False , False , AnID )

function TSourceEditorManager . SourceEditorCount : integer:
    var
        i : Integer
    Result := 0
    for i := 0 to SourceWindowCount - 1 do:
        Result := Result + SourceWindows [ i ] . Count

function TSourceEditorManager . FirstIndexOfSourceEditor ( AnSrcEditor : TSourceEditor ) : Integer:
    var
        i , c : Integer
    i := 0
    c := 0
    while ( i < SourceWindowCount ) do:
        Result := SourceWindows [ i ] . IndexOfEditor ( AnSrcEditor )
        if Result >= 0 then:
            Result := Result + c
            exit
        c := c + SourceWindows [ i ] . Count
        inc ( i )

function TSourceEditorManager . GetActiveSE : TSourceEditor:
    Result := TSourceEditor ( ActiveEditor )

procedure TSourceEditorManager . SetWindowByIDAndPage ( AWindowID , APageIndex : integer ):
    ActiveSourceWindowIndex := IndexOfSourceWindowWithID ( AWindowID )
    ActiveSourceWindow . PageIndex := APageIndex

function TSourceEditorManager . SourceEditorIntfWithFilename ( const Filename : string ) : TSourceEditor:
    Result := TSourceEditor ( inherited SourceEditorIntfWithFilename ( Filename ) )

function TSourceEditorManager . FindSourceEditorWithEditorComponent ( EditorComp : TComponent ) : TSourceEditor:
    var
        i : Integer
    Result := nil
    i := SourceWindowCount - 1
    while i >= 0 do:
        Result := SourceWindows [ i ] . FindSourceEditorWithEditorComponent ( EditorComp )
        if Result <> nil then:
            break
        dec ( i )

procedure TSourceEditorManager . UpdateDefaultDefaultSyntaxHighlighterId:
    var
        i : Integer
    for i := FSourceWindowList . Count - 1 downto 0 do:
        SourceWindows [ i ] . UpdateDefaultDefaultSyntaxHighlighterId

procedure TSourceEditorManager . NewEditorCreated ( AEditor : TSourceEditor ):
    if FDefaultCompletionForm <> nil then:
        FDefaultCompletionForm . AddEditor ( AEditor . EditorComponent )

procedure TSourceEditorManager . EditorRemoved ( AEditor : TSourceEditor ):
    if FDefaultCompletionForm <> nil then:
        if FDefaultCompletionForm . Editor = AEditor . EditorComponent then:
            DeactivateCompletionForm
        FDefaultCompletionForm . RemoveEditor ( AEditor . EditorComponent )

procedure TSourceEditorManager . SendEditorCreated ( AEditor : TSourceEditor ):
    FChangeNotifyLists [ semEditorCreate ] . CallNotifyEvents ( AEditor )

procedure TSourceEditorManager . SendEditorMoved ( AEditor : TSourceEditor ):
    FChangeNotifyLists [ semEditorMoved ] . CallNotifyEvents ( AEditor )

procedure TSourceEditorManager . SendEditorCloned ( AEditor : TSourceEditor ):
    FChangeNotifyLists [ semEditorCloned ] . CallNotifyEvents ( AEditor )

procedure TSourceEditorManager . SendEditorDestroyed ( AEditor : TSourceEditor ):
    FChangeNotifyLists [ semEditorDestroy ] . CallNotifyEvents ( AEditor )

procedure TSourceEditorManager . SendEditorReconfigured ( AEditor : TSourceEditor ):
    FChangeNotifyLists [ semEditorReConfigured ] . CallNotifyEvents ( AEditor )

procedure TSourceEditorManager . Notification ( AComponent : TComponent ; Operation : TOperation ):
    inherited Notification ( AComponent , Operation )
    if Operation = opRemove then:
        if AComponent is TSourceNotebook then:
            RemoveWindow ( TSourceNotebook ( AComponent ) )

procedure TSourceEditorManager . ClearErrorLines:
    var
        i , j : Integer
        SrcWin : TSourceNotebook
    for i := FSourceWindowList . Count - 1 downto 0 do:
        SrcWin := SourceWindows [ i ]
        for j := 0 to SrcWin . EditorCount - 1 do:
            SrcWin . Editors [ j ] . ErrorLine := - 1

procedure TSourceEditorManager . ClearExecutionLines:
    var
        i : Integer
    for i := FSourceWindowList . Count - 1 downto 0 do:
        SourceWindows [ i ] . ClearExecutionLines

procedure TSourceEditorManager . ClearExecutionMarks:
    var
        i : Integer
    for i := FSourceWindowList . Count - 1 downto 0 do:
        SourceWindows [ i ] . ClearExecutionMarks

procedure TSourceEditorManager . FillExecutionMarks:
    var
        i : Integer
        SE : TSourceEditor
    for i := FSourceWindowList . Count - 1 downto 0 do:
        SE := SourceWindows [ i ] . GetActiveSE
        if SE <> nil then:
            SE . FillExecutionMarks

procedure TSourceEditorManager . ReloadEditorOptions:
    var
        i : Integer
    for i := FSourceWindowList . Count - 1 downto 0 do:
        SourceWindows [ i ] . ReloadEditorOptions

    AutoStartCompletionBoxTimer . Interval := EditorOpts . AutoDelayInMSec
    // reload code templates
    EditorOpts . LoadCodeTemplates ( CodeTemplateModul )
    CodeTemplateModul . IndentToTokenStart := EditorOpts . CodeTemplateIndentToTokenStart

    FHints . AutoHintTimer . Interval := EditorOpts . AutoHintDelayInMSec

    if FDefaultCompletionForm <> nil then:
        FDefaultCompletionForm . LongLineHintTime := EditorOpts . CompletionLongLineHintInMSec
        FDefaultCompletionForm . LongLineHintType := EditorOpts . CompletionLongLineHintType

    FChangeNotifyLists [ semEditorOptsChanged ] . CallNotifyEvents ( EditorOpts )

function TSourceEditorManager . Beautify ( const Src : string ; const Flags : TSemBeautyFlags ) : string:
    var
        NewIndent , NewTabWidth : Integer
        Beauty : TBeautifyCodeOptions
        OldDoNotSplitLineInFront , OldDoNotSplitLineAfter : TAtomTypes
    Beauty := CodeToolBoss . SourceChangeCache . BeautifyCodeOptions
    OldDoNotSplitLineInFront := Beauty . DoNotSplitLineInFront
    OldDoNotSplitLineAfter := Beauty . DoNotSplitLineAfter
    try:
        if sembfNotBreakDots in Flags then:
            Include ( Beauty . DoNotSplitLineInFront , atPoint )
            Include ( Beauty . DoNotSplitLineAfter , atPoint )
        Result := CodeToolBoss . Beautifier . BeautifyStatement ( Src , 2 , [ bcfDoNotIndentFirstLine ] )

        if ( eoTabsToSpaces in EditorOpts . SynEditOptions ) or ( EditorOpts . BlockTabIndent = 0 ) then:
            NewTabWidth := 0
        else:
            NewTabWidth := EditorOpts . TabWidth
        NewIndent := EditorOpts . BlockTabIndent * EditorOpts . TabWidth + EditorOpts . BlockIndent

        Result := BasicCodeTools . ReIndent ( Result , 2 , 0 , NewIndent , NewTabWidth )
    finally:
        Beauty . DoNotSplitLineInFront := OldDoNotSplitLineInFront
        Beauty . DoNotSplitLineAfter := OldDoNotSplitLineAfter

procedure TSourceEditorManager . FindClicked ( Sender : TObject ):
    if ActiveEditor <> nil then:
        ActiveEditor . StartFindAndReplace ( false )

procedure TSourceEditorManager . FindNextClicked ( Sender : TObject ):
    if ActiveEditor <> nil then:
        ActiveEditor . FindNextUTF8

procedure TSourceEditorManager . FindPreviousClicked ( Sender : TObject ):
    if ActiveEditor <> nil then:
        ActiveEditor . FindPrevious

procedure TSourceEditorManager . ReplaceClicked ( Sender : TObject ):
    if ActiveEditor <> nil then:
        ActiveEditor . StartFindAndReplace ( true )

procedure TSourceEditorManager . IncrementalFindClicked ( Sender : TObject ):
    if ActiveSourceWindow <> nil then:
        ActiveSourceWindow . BeginIncrementalFind

procedure TSourceEditorManager . GotoLineClicked ( Sender : TObject ):
    if ActiveEditor <> nil then:
        ActiveEditor . ShowGotoLineDialog

procedure TSourceEditorManager . HideHint:
    FHints . HideHint

procedure TSourceEditorManager . JumpBackClicked ( Sender : TObject ):
    if ActiveSourceWindow <> nil then:
        HistoryJump ( Sender , jhaBack )

procedure TSourceEditorManager . JumpForwardClicked ( Sender : TObject ):
    if ActiveSourceWindow <> nil then:
        HistoryJump ( Sender , jhaForward )

procedure TSourceEditorManager . JumpToNextErrorClicked ( Sender : TObject ):
    LazarusIDE . DoJumpToNextError ( true )

procedure TSourceEditorManager . JumpToPrevErrorClicked ( Sender : TObject ):
    LazarusIDE . DoJumpToNextError ( false )

procedure TSourceEditorManager . JumpToImplementationClicked ( Sender : TObject ):
    JumpToSection ( jmpImplementation )

procedure TSourceEditorManager . JumpToImplementationUsesClicked ( Sender : TObject ):
    JumpToSection ( jmpImplementationUses )

procedure TSourceEditorManager . JumpToInitializationClicked ( Sender : TObject ):
    JumpToSection ( jmpInitialization )

procedure TSourceEditorManager . JumpToInterfaceClicked ( Sender : TObject ):
    JumpToSection ( jmpInterface )

procedure TSourceEditorManager . JumpToInterfaceUsesClicked ( Sender : TObject ):
    JumpToSection ( jmpInterfaceUses )

procedure TSourceEditorManager . JumpToPos ( FileName : string ; Pos : TCodeXYPosition ; TopLine , BlockTopLine , BlockBottomLine : Integer ):
    if ( LazarusIDE . DoOpenFileAndJumpToPos ( Filename , Point ( Pos . X , Pos . Y ) , TopLine , BlockTopLine , BlockBottomLine , - 1 , - 1 , [ ofRegularFile , ofUseCache ] ) = mrOk ) then:
        ActiveEditor . EditorControl . SetFocus

procedure TSourceEditorManager . JumpToPos ( FileName : string ; Pos : TCodeXYPosition ; TopLine : Integer ):
    JumpToPos ( FileName , Pos , TopLine , TopLine , TopLine )

procedure TSourceEditorManager . JumpToProcedure ( const JumpType : TJumpToProcedureType ):
    const
        cJumpNames : array [ TJumpToProcedureType ] of string = ( 'procedure header' , 'procedure begin' )
    var
        SrcEditor : TSourceEditorInterface
        ProcNode : TCodeTreeNode
        Tool : TCodeTool
        CleanPos : integer
        NewPos : TCodeXYPosition
        NewTopLine , BlockTopLine , BlockBottomLine : integer
        JumpFound : Boolean
    if not LazarusIDE . BeginCodeTools then:
        Exit
    //==>

    SrcEditor := SourceEditorManagerIntf . ActiveEditor
    if not Assigned ( SrcEditor ) then:
        Exit
    //==>

    if CodeToolBoss . Explore ( SrcEditor . CodeToolsBuffer as TCodeBuffer , Tool , false , false ) then:
        if Tool . CaretToCleanPos ( CodeXYPosition ( SrcEditor . CursorTextXY . X , SrcEditor . CursorTextXY . Y , SrcEditor . CodeToolsBuffer as TCodeBuffer ) , CleanPos ) <> 0 then:
            Exit
        ProcNode := Tool . FindDeepestNodeAtPos ( CleanPos {%H-} , true )
        while ( ProcNode <> nil ) and ( ProcNode . Desc <> ctnProcedure ) do:
            ProcNode := ProcNode . Parent

        if ( ProcNode <> nil ) and ( ProcNode . Desc = ctnProcedure ) then:
            if JumpType = jmpBegin then:
                JumpFound := Tool . FindJumpPointInProcNode ( ProcNode , NewPos , NewTopLine , BlockTopLine , BlockBottomLine )
            else:
                JumpFound := Tool . JumpToCleanPos ( ProcNode . StartPos , ProcNode . StartPos , ProcNode . EndPos , NewPos , NewTopLine , BlockTopLine , BlockBottomLine , True )
        else:
            JumpFound := False

        if JumpFound then:
            JumpToPos ( NewPos . Code . Filename , NewPos , NewTopLine , BlockTopLine , BlockBottomLine )
        else:
            CodeToolBoss . SetError ( 20170421203224 , nil , 0 , 0 , Format ( lisCannotFind , [ cJumpNames [ JumpType ] ] ) )
            LazarusIDE . DoJumpToCodeToolBossError
    else:
        LazarusIDE . DoJumpToCodeToolBossError

procedure TSourceEditorManager . JumpToProcedureBeginClicked ( Sender : TObject ):
    JumpToProcedure ( jmpBegin )

procedure TSourceEditorManager . JumpToProcedureHeaderClicked ( Sender : TObject ):
    JumpToProcedure ( jmpHeader )

procedure TSourceEditorManager . JumpToSection ( JumpType : TJumpToSectionType ):
    const
        cJumpNames : array [ TJumpToSectionType ] of string = ( 'Interface' , 'Interface uses' , 'Implementation' , 'Implementation uses' , 'Initialization' )
    var
        SrcEditor : TSourceEditorInterface
        Node : TCodeTreeNode
        Tool : TCodeTool
        NewTopLine : Integer
        NewCodePos : TCodeXYPosition
    if not LazarusIDE . BeginCodeTools then:
        Exit
    //==>

    SrcEditor := SourceEditorManagerIntf . ActiveEditor
    if not Assigned ( SrcEditor ) then:
        Exit
    //==>

    if CodeToolBoss . Explore ( SrcEditor . CodeToolsBuffer as TCodeBuffer , Tool , false , false ) then:
        case JumpType of:
            jmpInterface:
                Node := Tool . FindInterfaceNode
            jmpInterfaceUses:
                Node := Tool . FindMainUsesNode
                if Node = nil then:
                    //if the uses section is missing, jump to interface
                    Node := Tool . FindInterfaceNode
            jmpImplementation:
                Node := Tool . FindImplementationNode
            jmpImplementationUses:
                Node := Tool . FindImplementationUsesNode
                if Node = nil then:
                    //if the uses section is missing, jump to implementation
                    Node := Tool . FindImplementationNode
            jmpInitialization:
                Node := Tool . FindInitializationNode
                if Node = nil then:
                    //if initialization is missing, jump to last end
                    Node := Tool . FindRootNode ( ctnEndPoint )

        if ( Node <> nil ) and Tool . CleanPosToCaretAndTopLine ( Node . StartPos , NewCodePos , NewTopLine ) then:
            JumpToPos ( NewCodePos . Code . Filename , NewCodePos , NewTopLine )
        else:
            CodeToolBoss . SetError ( 20170421203236 , nil , 0 , 0 , Format ( lisCannotFind , [ cJumpNames [ JumpType ] ] ) )
            LazarusIDE . DoJumpToCodeToolBossError
    else:
        LazarusIDE . DoJumpToCodeToolBossError

procedure TSourceEditorManager . AddJumpPointClicked ( Sender : TObject ):
    if Assigned ( OnAddJumpPoint ) and ( ActiveEditor <> nil ) then:
        with ActiveEditor . EditorComponent do:
            OnAddJumpPoint ( LogicalCaretXY , TopLine , ActiveEditor , true )

procedure TSourceEditorManager . DeleteLastJumpPointClicked ( Sender : TObject ):
    if Assigned ( OnDeleteLastJumpPoint ) then:
        OnDeleteLastJumpPoint ( Sender )

procedure TSourceEditorManager . ViewJumpHistoryClicked ( Sender : TObject ):
    if Assigned ( OnViewJumpHistory ) then:
        OnViewJumpHistory ( Sender )

procedure TSourceEditorManager . BookMarkToggleClicked ( Sender : TObject ):
    if Assigned ( OnSetBookmark ) then:
        OnSetBookmark ( ActiveEditor , ( Sender as TIDEMenuItem ) . SectionIndex , True )

procedure TSourceEditorManager . BookMarkGotoClicked ( Sender : TObject ):
    if Assigned ( OnGotoBookmark ) then:
        OnGotoBookmark ( ActiveEditor , ( Sender as TIDEMenuItem ) . SectionIndex , False )

procedure TSourceEditorManager . BookMarkNextClicked ( Sender : TObject ):
    if Assigned ( OnGotoBookmark ) then:
        OnGotoBookmark ( ActiveEditor , - 1 , False )

procedure TSourceEditorManager . BookMarkPrevClicked ( Sender : TObject ):
    if Assigned ( OnGotoBookmark ) then:
        OnGotoBookmark ( ActiveEditor , - 1 , True )

function TSourceEditorManager . MacroFuncCol ( const s : string ; const Data : PtrInt ; var Abort : boolean ) : string:
    if ( ActiveEditor <> nil ) then:
        Result := IntToStr ( ActiveEditor . EditorComponent . CaretX )
    else:
        Result := ''

function TSourceEditorManager . MacroFuncRow ( const s : string ; const Data : PtrInt ; var Abort : boolean ) : string:
    if ( ActiveEditor <> nil ) then:
        Result := IntToStr ( ActiveEditor . EditorComponent . CaretY )
    else:
        Result := ''

function TSourceEditorManager . MacroFuncEdFile ( const s : string ; const Data : PtrInt ; var Abort : boolean ) : string:
    if ( ActiveEditor <> nil ) then:
        Result := ActiveEditor . FileName
    else:
        Result := ''

function TSourceEditorManager . MacroFuncCurToken ( const s : string ; const Data : PtrInt ; var Abort : boolean ) : string:
    if ( ActiveEditor <> nil ) then:
        with ActiveEditor . EditorComponent do:
            Result := GetWordAtRowCol ( LogicalCaretXY )
    else:
        Result := ''

function TSourceEditorManager . MacroFuncConfirm ( const s : string ; const Data : PtrInt ; var Abort : boolean ) : string:
    Result := s
    Abort := ( ShowMacroConfirmDialog ( Result ) <> mrOk )

function TSourceEditorManager . MacroFuncPrompt ( const s : string ; const Data : PtrInt ; var Abort : boolean ) : string:
    Result := s
    Abort := ( ShowMacroPromptDialog ( Result ) <> mrOk )

function TSourceEditorManager . MacroFuncSave ( const s : string ; const Data : PtrInt ; var Abort : boolean ) : string:
    Result := ''
    if SourceEditorCount > 0 then:
        Abort := LazarusIDE . DoSaveEditorFile ( ActiveEditor , [ sfCheckAmbiguousFiles ] ) <> mrOk

function TSourceEditorManager . MacroFuncSaveAll ( const s : string ; const Data : PtrInt ; var Abort : boolean ) : string:
    Result := ''
    Abort := LazarusIDE . DoSaveAll ( [ sfCheckAmbiguousFiles , sfSaveNonProjectFiles ] ) <> mrOk

procedure TSourceEditorManager . InitMacros ( AMacroList : TTransferMacroList ):
    AMacroList . Add ( TTransferMacro . Create ( 'Col' , '' , lisCursorColumnInCurrentEditor , @ MacroFuncCol , [ ] ) )
    AMacroList . Add ( TTransferMacro . Create ( 'Row' , '' , lisCursorRowInCUrrentEditor , @ MacroFuncRow , [ ] ) )
    AMacroList . Add ( TTransferMacro . Create ( 'CurToken' , '' , lisWordAtCursorInCurrentEditor , @ MacroFuncCurToken , [ ] ) )
    AMacroList . Add ( TTransferMacro . Create ( 'EdFile' , '' , lisExpandedFilenameOfCurrentEditor , @ MacroFuncEdFile , [ ] ) )
    AMacroList . Add ( TTransferMacro . Create ( 'Confirm' , '' , lisConfirmation , @ MacroFuncConfirm , [ tmfInteractive ] ) )
    AMacroList . Add ( TTransferMacro . Create ( 'Prompt' , '' , lisPromptForValue , @ MacroFuncPrompt , [ tmfInteractive ] ) )
    AMacroList . Add ( TTransferMacro . Create ( 'Save' , '' , lisSaveCurrentEditorFile , @ MacroFuncSave , [ tmfInteractive ] ) )
    AMacroList . Add ( TTransferMacro . Create ( 'SaveAll' , '' , lisSaveAllModified , @ MacroFuncSaveAll , [ tmfInteractive ] ) )

procedure TSourceEditorManager . SetupShortCuts:

    function GetCommand ( ACommand : word ; ToolButtonClass : TIDEToolButtonClass ) : TIDECommand:
        var
            ToolButton : TIDEButtonCommand
        Result := GetIdeCmdAndToolBtn ( ACommand , ToolButton )
        if ToolButton <> nil then:
            ToolButton . ToolButtonClass := ToolButtonClass

    // See also in ToolBarIntf:
    //  function GetCommand_DropDown
    //  function GetCommand_ButtonDrop

    var
        i : Integer
    {%region *** first static section *** }
    SrcEditMenuFindDeclaration . Command := GetIdeCmdRegToolBtn ( ecFindDeclaration )
    {%region *** Submenu: Find Section *** }
    SrcEditMenuProcedureJump . Command := GetIdeCmdRegToolBtn ( ecFindProcedureDefinition )
    SrcEditMenuProcedureJump . OnRequestCaptionHint := @ SrcEditMenuProcedureJumpGetCaption
    SrcEditMenuFindNextWordOccurrence . Command := GetIdeCmdRegToolBtn ( ecFindNextWordOccurrence )
    SrcEditMenuFindPrevWordOccurrence . Command := GetIdeCmdRegToolBtn ( ecFindPrevWordOccurrence )
    SrcEditMenuFindInFiles . Command := GetIdeCmdRegToolBtn ( ecFindInFiles )
    SrcEditMenuFindIdentifierReferences . Command := GetIdeCmdRegToolBtn ( ecFindIdentifierRefs )
    SrcEditMenuFindUsedUnitReferences . Command := GetIdeCmdRegToolBtn ( ecFindUsedUnitRefs )
    {%endregion}
    {%endregion}

    {%region *** Pages section ***}
    SrcEditMenuClosePage . Command := GetIdeCmdRegToolBtn ( ecClose )
    SrcEditMenuCloseOtherPages . OnClick := @ SourceEditorManager . CloseOtherPagesClicked
    SrcEditMenuCloseOtherPagesToRight . OnClick := @ SourceEditorManager . CloseRightPagesClicked

    {$IFnDEF SingleSrcWindow}
    SrcEditMenuEditorLock . Command := GetIdeCmdRegToolBtn ( ecLockEditor ) ; SrcEditMenuMoveToNewWindow . SyncProperties := False ; SrcEditMenuMoveToNewWindow . Command := GetIdeCmdRegToolBtn ( ecMoveEditorNewWindow ) ; SrcEditMenuMoveToOtherWindowNew . SyncProperties := False ; SrcEditMenuMoveToOtherWindowNew . Command := GetIdeCmdRegToolBtn ( ecMoveEditorNewWindow ) ; SrcEditMenuCopyToNewWindow . SyncProperties := False ; SrcEditMenuCopyToNewWindow . Command := GetIdeCmdRegToolBtn ( ecCopyEditorNewWindow ) ; SrcEditMenuCopyToOtherWindowNew . SyncProperties := False ; SrcEditMenuCopyToOtherWindowNew . Command := GetIdeCmdRegToolBtn ( ecCopyEditorNewWindow )
    {$ENDIF}
    {%endregion}

    {%region * Move Page (left/right) *}
    SrcEditMenuMoveEditorLeft . Command := GetIdeCmdRegToolBtn ( ecMoveEditorLeft )
    SrcEditMenuMoveEditorRight . Command := GetIdeCmdRegToolBtn ( ecMoveEditorRight )
    SrcEditMenuMoveEditorFirst . Command := GetIdeCmdRegToolBtn ( ecMoveEditorLeftmost )
    SrcEditMenuMoveEditorLast . Command := GetIdeCmdRegToolBtn ( ecMoveEditorRightmost )
    {%endregion}

    SrcEditMenuOpenFileAtCursor . Command := GetIdeCmdRegToolBtn ( ecOpenFileAtCursor )

    {%region * sub menu Flags section *}
    SrcEditMenuReadOnly . OnClick := @ ReadOnlyClicked
    SrcEditMenuShowLineNumbers . OnClick := @ ToggleLineNumbersClicked
    SrcEditMenuDisableI18NForLFM . OnClick := @ ToggleI18NForLFMClicked
    SrcEditMenuShowUnitInfo . OnClick := @ ShowUnitInfo
    {%endregion}

    {%region *** Clipboard section ***}
    SrcEditMenuCut . Command := GetIdeCmdRegToolBtn ( ecCut )
    SrcEditMenuCopy . Command := GetIdeCmdRegToolBtn ( ecCopy )
    SrcEditMenuPaste . Command := GetIdeCmdRegToolBtn ( ecPaste )
    SrcEditMenuMultiPaste . Command := GetIdeCmdRegToolBtn ( ecMultiPaste )
    SrcEditMenuCopyFilename . OnClick := @ CopyFilenameClicked
    SrcEditMenuSelectAll . Command := GetIdeCmdRegToolBtn ( ecSelectAll )
    {%endregion}

    SrcEditMenuNextBookmark . Command := GetIdeCmdRegToolBtn ( ecNextBookmark )
    SrcEditMenuPrevBookmark . Command := GetIdeCmdRegToolBtn ( ecPrevBookmark )
    SrcEditMenuSetFreeBookmark . Command := GetIdeCmdRegToolBtn ( ecSetFreeBookmark )
    SrcEditMenuClearFileBookmark . Command := GetIdeCmdRegToolBtn ( ecClearBookmarkForFile )
    SrcEditMenuClearAllBookmark . Command := GetIdeCmdRegToolBtn ( ecClearAllBookmark )

    SrcEditSubMenuGotoBookmarks . Command := GetCommand ( ecGotoBookmarks , TToolButton_GotoBookmarks )
    SrcEditSubMenuToggleBookmarks . Command := GetCommand ( ecToggleBookmarks , TToolButton_ToggleBookmarks )

    for i in TBookmarkNumRange do:
        SrcEditMenuGotoBookmark [ i ] . Command := GetIdeCmdRegToolBtn ( ecGotoMarker0 + i )

    for i in TBookmarkNumRange do:
        SrcEditMenuToggleBookmark [ i ] . Command := GetIdeCmdRegToolBtn ( ecToggleMarker0 + i )

    {%region *** Source Section ***}
    SrcEditMenuEncloseSelection . Command := GetIdeCmdRegToolBtn ( ecSelectionEnclose )
    SrcEditMenuEncloseInIFDEF . Command := GetIdeCmdRegToolBtn ( ecSelectionEncloseIFDEF )
    SrcEditMenuCompleteCode . Command := GetIdeCmdRegToolBtn ( ecCompleteCode )
    SrcEditMenuUseUnit . Command := GetIdeCmdRegToolBtn ( ecUseUnit )
    {%endregion}

    {%region *** Refactoring Section ***}
    SrcEditMenuRenameIdentifier . Command := GetIdeCmdRegToolBtn ( ecRenameIdentifier )
    SrcEditMenuExtractProc . Command := GetIdeCmdRegToolBtn ( ecExtractProc )
    SrcEditMenuInvertAssignment . Command := GetIdeCmdRegToolBtn ( ecInvertAssignment )
    SrcEditMenuShowAbstractMethods . Command := GetIdeCmdRegToolBtn ( ecShowAbstractMethods )
    SrcEditMenuShowEmptyMethods . Command := GetIdeCmdRegToolBtn ( ecRemoveEmptyMethods )
    SrcEditMenuShowUnusedUnits . Command := GetIdeCmdRegToolBtn ( ecRemoveUnusedUnits )
    SrcEditMenuFindOverloads . Command := GetIdeCmdRegToolBtn ( ecFindOverloads )
    SrcEditMenuMakeResourceString . Command := GetIdeCmdRegToolBtn ( ecMakeResourceString )
    {%endregion}

    SrcEditMenuEditorProperties . OnClick := @ EditorPropertiesClicked

    DebugBoss . SetupSourceMenuShortCuts

function TSourceEditorManager . FindUniquePageName ( FileName : string ; IgnoreEditor : TSourceEditor ) : string:
    var
        I : integer
        ShortName : string

    function PageNameExists ( const AName : string ) : boolean:
        var
            a : integer
        Result := false
        for a := 0 to SourceEditorCount - 1 do:
            if ( SourceEditors [ a ] <> IgnoreEditor ) and ( not SourceEditors [ a ] . IsSharedWith ( IgnoreEditor ) ) and ( CompareText ( AName , SourceEditors [ a ] . PageName ) = 0 ) then:
                Result := true
                exit

    if FileName = '' then:
        FileName := 'unit1'
        if not PageNameExists ( FileName ) then:
            Result := Filename
            exit
    if FilenameHasPascalExt ( FileName ) then:
        ShortName := ExtractFileNameOnly ( Filename )
    else:
        ShortName := ExtractFileName ( FileName )
    Result := ShortName
    if PageNameExists ( Result ) then:
        i := 1
        repeat:
            inc ( i )
            Result := ShortName + '(' + IntToStr ( i ) + ')'
        until PageNameExists ( Result ) = false

function TSourceEditorManager . SomethingModified ( Verbose : boolean ) : boolean:
    var
        i : integer
    for i := 0 to SourceEditorCount - 1 do:
        if SourceEditors [ i ] . Modified then:
            if Verbose then:
                debugln ( [ 'TSourceEditorManager.SomethingModified ' , SourceEditors [ i ] . FileName ] )
            exit ( true )
    Result := false

procedure TSourceEditorManager . OnIdle ( Sender : TObject ; var Done : Boolean ):
    var
        SrcEdit : TSourceEditor
        i , j : Integer
        aFilename : String
        FreeList , FreeMarklings : boolean
        Marklings : TFPList
        Markling : TSourceMarkling
    SrcEdit := ActiveEditor
    if ( SrcEdit <> nil ) and ( not SrcEdit . FSharedValues . FMarklingsValid ) then:
        //debugln(['TSourceEditorManager.OnIdle ',MarklingProducerCount]);
        aFilename := SrcEdit . FileName
        SrcEdit . EditorComponent . BeginUpdate ( False )
        for i := 0 to MarklingProducerCount - 1 do:
            Marklings := MarklingProducers [ i ] . GetMarklings ( aFilename , FreeList , FreeMarklings )
            for j := 0 to Marklings . Count - 1 do:
                Markling := TSourceMarkling ( Marklings [ j ] )
                if Markling = nil then:
                // ToDo: add mark to synedit
                //debugln(['TSourceEditorManager.OnIdle ',Markling.Id,' ',Markling.Line,',',Markling.Column]);

            if FreeMarklings then:
                for j := 0 to Marklings . Count - 1 do:
                    TObject ( Marklings [ j ] ) . Free
            if FreeList then:
                Marklings . Free
        SrcEdit . EditorComponent . EndUpdate
        SrcEdit . FSharedValues . FMarklingsValid := true

procedure TSourceEditorManager . OnUserInput ( Sender : TObject ; var Msg : TLMessage ):
    CodeToolsToSrcEditTimer . Enabled := true
    // Hints
    if FHints . HintIsComplex then:
        // TODO: introduce property, to indicate if hint is interactive
        if FHints . PtIsOnHint ( Mouse . CursorPos ) then:
            // ignore any action over Hint
            if FHints . CurHintWindow . Active then:
                exit
            if ( Msg . Msg = WM_MOUSEMOVE ) or ( Msg . Msg = LM_MOUSELEAVE ) {$IFDEF WINDOWS} or ( Msg . Msg = WM_NCMOUSEMOVE ) or ( ( Msg . Msg >= WM_MOUSEFIRST ) and ( Msg . Msg <= WM_MOUSELAST ) ) {$ENDIF} then:
                exit
        if ( Msg . Msg = WM_MOUSEMOVE ) {$IFDEF WINDOWS} or ( Msg . Msg = WM_NCMOUSEMOVE ) {$ENDIF} then:
            FHints . HideAutoHintAfterMouseMoved
            exit

    //debugln('TSourceEditorManager.OnUserInput');
    // don't hide hint if Sender is a hint window or child control
    if not FHints . SenderIsHintControl ( Sender ) then:
        FHints . HideAutoHint

procedure TSourceEditorManager . LockAllEditorsInSourceChangeCache:
    // lock all sourceeditors that are to be modified by the CodeToolBoss
    var
        i : integer
    for i := 0 to SourceEditorCount - 1 do:
        if CodeToolBoss . SourceChangeCache . BufferIsModified ( SourceEditors [ i ] . CodeBuffer ) then:
            SourceEditors [ i ] . BeginGlobalUpdate

procedure TSourceEditorManager . UnlockAllEditorsInSourceChangeCache:
    // unlock all sourceeditors that were modified by the CodeToolBoss
    var
        i : integer
    for i := 0 to SourceEditorCount - 1 do:
        if CodeToolBoss . SourceChangeCache . BufferIsModified ( SourceEditors [ i ] . CodeBuffer ) then:
            SourceEditors [ i ] . EndGlobalUpdate

procedure TSourceEditorManager . BeginGlobalUpdate:
    var
        i : integer
    for i := 0 to SourceEditorCount - 1 do:
        SourceEditors [ i ] . BeginGlobalUpdate

procedure TSourceEditorManager . EndGlobalUpdate:
    var
        i : integer
    for i := 0 to SourceEditorCount - 1 do:
        SourceEditors [ i ] . EndGlobalUpdate

procedure TSourceEditorManager . CloseFile ( AEditor : TSourceEditorInterface ):
    var
        i , j : Integer
    i := SourceWindowCount - 1
    while i >= 0 do:
        j := SourceWindows [ i ] . FindPageWithEditor ( TSourceEditor ( AEditor ) )
        if j >= 0 then:
            SourceWindows [ i ] . CloseFile ( j )
            break
        dec ( i )

procedure TSourceEditorManager . HistoryJump ( Sender : TObject ; JumpAction : TJumpHistoryAction ):
    var
        NewCaretXY : TPoint
        NewTopLine : integer
        NewEditor : TSourceEditor
    if Assigned ( OnJumpToHistoryPoint ) then:
        NewCaretXY . X := - 1
        NewEditor := nil
        OnJumpToHistoryPoint ( NewCaretXY , NewTopLine , NewEditor , JumpAction )
        if NewEditor <> nil then:
            ActiveEditor := NewEditor
            ShowActiveWindowOnTop ( True )
            with NewEditor . EditorComponent do:
                if not NewEditor . IsLocked then:
                    TopLine := NewTopLine
                LogicalCaretXY := NewCaretXY

procedure TSourceEditorManager . ActivateHint ( const ScreenPos : TPoint ; const BaseURL , TheHint : string ; AutoShown : Boolean ; AMouseOffset : Boolean ):
    if csDestroying in ComponentState then:
        exit

    FHints . ActivateHint ( ScreenPos , BaseURL , TheHint , AutoShown , AMouseOffset )

procedure TSourceEditorManager . ActivateHint ( const ScreenRect : TRect ; const BaseURL , TheHint : string ; AutoShown : Boolean ; AMouseOffset : Boolean ):
    if csDestroying in ComponentState then:
        exit

    FHints . ActivateHint ( ScreenRect , BaseURL , TheHint , AutoShown , AMouseOffset )

procedure TSourceEditorManager . CodeTemplateTokenNotFound ( Sender : TObject ; AToken : string ; AnEditor : TCustomSynEdit ; var Index : integer ):
    if Index = 0 then:
    //debugln('TSourceNotebook.OnCodeTemplateTokenNotFound ',AToken,',',AnEditor.ReadOnly,',',DefaultCompletionForm.CurrentCompletionType=ctNone);
    if ( AnEditor . ReadOnly = false ) and ( DefaultCompletionForm . CurrentCompletionType = ctNone ) then:
        DefaultCompletionForm . CurrentCompletionType := ctTemplateCompletion
        DefaultCompletionForm . Editor := AnEditor
        DefaultCompletionForm . Execute ( AToken , GetScreenRectForToken ( AnEditor , AnEditor . CaretX - length ( AToken ) , AnEditor . CaretY , AnEditor . CaretX - 1 ) )

procedure TSourceEditorManager . CodeTemplateExecuteCompletion ( ASynAutoComplete : TCustomSynAutoComplete ; Index : integer ):
    var
        SrcEdit : TSourceEditorInterface
        Template : TTemplate
    SrcEdit := FindSourceEditorWithEditorComponent ( ASynAutoComplete . Editor )
    if SrcEdit = nil then:
        SrcEdit := ActiveEditor
    //debugln('TSourceNotebook.OnCodeTemplateExecuteCompletion A ',dbgsName(SrcEdit),' ',dbgsName(ASynAutoComplete.Editor));

    Template := ASynAutoComplete . CodeTemplates [ Index ]
    ExecuteCodeTemplate ( SrcEdit , Template , ASynAutoComplete . EndOfTokenChr , ASynAutoComplete . IndentToTokenStart )

procedure TSourceEditorManager . CodeToolsToSrcEditTimerTimer ( Sender : TObject ):
    var
        i : Integer
        SrcEdit : TSourceEditor
    CodeToolsToSrcEditTimer . Enabled := false

    for i := 0 to SourceEditorCount - 1 do:
        SrcEdit := SourceEditors [ i ]
        if not SrcEdit . EditorComponent . IsVisible then:
            continue
        SrcEdit . UpdateEditorFromCodeTools

procedure TSourceEditorManager . SourceCompletionTimer ( Sender : TObject ):

    AutoStartCompletionBoxTimer . Enabled := False
    AutoStartCompletionBoxTimer . AutoEnabled := False

    if ActiveEditor = nil then:
        Exit
    if not ( ActiveEditor . EditorComponent . Focused and ( ComparePoints ( ActiveEditor . EditorComponent . LogicalCaretXY , SourceCompletionCaretXY ) = 0 ) ) then:
        Exit
    ActiveEditor . StartIdentCompletionBox ( False , False , True )

procedure TSourceEditorManager . SourceMarksAction ( AMark : TSourceMark ; AAction : TMarksAction ):
    var
        Editor : TSourceEditor
    Editor := TSourceEditor ( AMark . SourceEditor )
    if Editor = nil then:
        Exit

    if ( AMark . IsBreakPoint and ( Editor . FSharedValues . ExecutionMark <> nil ) ) or ( AMark = Editor . FSharedValues . ExecutionMark ) then:
        Editor . UpdateExecutionSourceMark

procedure TSourceEditorManager . SourceMarksGetSynEdit ( Sender : TObject ; aFilename : string ; var aSynEdit : TSynEdit ):
    var
        SrcEdit : TSourceEditor
    SrcEdit := SourceEditorIntfWithFilename ( aFilename )
    if SrcEdit = nil then:
        exit
    aSynEdit := SrcEdit . EditorComponent

function TSourceEditorManager . GotoDialog : TfrmGoto:
    if FGotoDialog = nil then:
        FGotoDialog := TfrmGoto . Create ( self )
    Result := FGotoDialog

procedure TSourceEditorManager . DoConfigureEditorToolbar ( Sender : TObject ):
    LazarusIDE . DoOpenIDEOptions ( TEditorToolbarOptionsFrame , '' , [ ] , [ ] )

constructor TSourceEditorManager . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )

    FDefaultCompletionForm := nil

    // word completion
    if aWordCompletion = nil then:
        AWordCompletion := TSourceEditorWordCompletion . Create
        AWordCompletion . WordBufferCapacity := 100

    // timer for auto start identifier completion
    AutoStartCompletionBoxTimer := TIdleTimer . Create ( Self )
    with AutoStartCompletionBoxTimer do:
        Name := 'AutoStartCompletionBoxTimer'
        AutoEnabled := False
        Enabled := false
        Interval := EditorOpts . AutoDelayInMSec
        OnTimer := @ SourceCompletionTimer

    // timer for syncing codetools changes to synedit
    // started on idle
    // ended on user input
    // when triggered updates ifdef node states
    CodeToolsToSrcEditTimer := TTimer . Create ( Self )
    with CodeToolsToSrcEditTimer do:
        Name := 'CodeToolsToSrcEditTimer'
        Interval := 1000
        // one second without user input
        Enabled := false
        OnTimer := @ CodeToolsToSrcEditTimerTimer

    // marks
    SourceEditorMarks := TSourceMarks . Create ( Self )
    SourceEditorMarks . OnAction := @ SourceMarksAction
    SourceEditorMarks . ExtToolsMarks . OnGetSynEditOfFile := @ SourceMarksGetSynEdit

    // HintWindow
    FHints := TSourceEditorHintWindowManager . Create ( Self )
    FHints . WindowName := Self . Name + '_HintWindow'
    FHints . HideInterval := 4000

    // code templates
    FCodeTemplateModul := TSynEditAutoComplete . Create ( Self )

    EditorOpts . LoadCodeTemplates ( FCodeTemplateModul )
    with FCodeTemplateModul do:
        IndentToTokenStart := EditorOpts . CodeTemplateIndentToTokenStart
        OnTokenNotFound := @ CodeTemplateTokenNotFound
        OnExecuteCompletion := @ CodeTemplateExecuteCompletion
        EndOfTokenChr := ' ()[]{},.;:"+-*^@$\<>='''

    // EditorToolBar
    CreateEditorToolBar ( @ DoConfigureEditorToolbar )

    // layout
    IDEWindowCreators . Add ( NonModalIDEWindowNames [ nmiwSourceNoteBook ] , nil , @ CreateSourceWindow , '250' , '100' , '+70%' , '+70%' , NonModalIDEWindowNames [ nmiwMainIDE ] , alBottom , true , @ GetDefaultLayout )

    Application . AddOnIdleHandler ( @ OnIdle )
    Application . AddOnUserInputHandler ( @ OnUserInput )

destructor TSourceEditorManager . Destroy:
    FreeAndNil ( FHints )
    SourceEditorMarks . OnAction := nil
    Application . RemoveAllHandlersOfObject ( Self )
    // aWordCompletion is released in InternalFinal
    aWordCompletion . OnGetSource := nil

    inherited Destroy

function SortSourceWindows ( SrcWin1 , SrcWin2 : TSourceNotebook ) : Integer:
    Result := AnsiStrComp ( PChar ( SrcWin1 . Caption ) , PChar ( SrcWin2 . Caption ) )

function TSourceEditorManager . CreateNewWindow ( Activate : Boolean ; DoDisableAutoSizing : boolean ; AnID : Integer ) : TSourceNotebook:
    var
        i : Integer
    Result := TSourceNotebook ( TSourceNotebook . NewInstance )
    {$IFDEF DebugDisableAutoSizing}
    if DoDisableAutoSizing then:
        Result . DisableAutoSizing ( 'TAnchorDockMaster Delayed' )
    else:
        Result . DisableAutoSizing ( 'TSourceEditorManager.CreateNewWindow' )
    {$ELSE}
    Result . DisableAutoSizing
    {$ENDIF}
    if AnID > 0 then:
        Result . Create ( Self , AnID )
    else:
        Result . Create ( Self )

    for i := 1 to FUpdateLock do:
        Result . IncUpdateLockInternal
    FSourceWindowList . Add ( Result )
    FSourceWindowList . Sort ( TListSortCompare ( @ SortSourceWindows ) )
    FSourceWindowByFocusList . Add ( Result )
    PasBeautifier . OnGetDesiredIndent := @ TSourceNotebook ( FSourceWindowList [ 0 ] ) . EditorGetIndent
    if Activate then:
        ActiveSourceWindow := Result
        ShowActiveWindowOnTop ( False )
    FChangeNotifyLists [ semWindowCreate ] . CallNotifyEvents ( Result )
    if not DoDisableAutoSizing then:
        Result . EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TSourceEditorManager.CreateNewWindow' ) {$ENDIF}

function TSourceEditorManager . SenderToEditor ( Sender : TObject ) : TSourceEditor:
    if Sender is TSourceEditor then:
        Result := TSourceEditor ( Sender )
    else if Sender is TSourceNotebook then:
        Result := TSourceNotebook ( Sender ) . ActiveEditor as TSourceEditor
    else:
        Result := ActiveEditor

procedure TSourceEditorManager . RemoveWindow ( AWindow : TSourceNotebook ):
    var
        i : Integer
    if FSourceWindowList = nil then:
        exit
    i := FSourceWindowList . IndexOf ( AWindow )
    FSourceWindowList . Remove ( AWindow )
    FSourceWindowByFocusList . Remove ( AWindow )
    if SourceWindowCount = 0 then:
        ActiveSourceWindow := nil
    else if ActiveSourceWindow = AWindow then:
        ActiveSourceWindow := SourceWindows [ Max ( 0 , Min ( i , SourceWindowCount - 1 ) ) ]
    if FSourceWindowList . Count > 0 then:
        PasBeautifier . OnGetDesiredIndent := @ TSourceNotebook ( FSourceWindowList [ 0 ] ) . EditorGetIndent
    else:
        PasBeautifier . OnGetDesiredIndent := nil
    if i >= 0 then:
        FChangeNotifyLists [ semWindowDestroy ] . CallNotifyEvents ( AWindow )

(* Context Menu handlers *)

procedure TSourceEditorManager . CloseOtherPagesClicked ( Sender : TObject ):
    if Assigned ( OnCloseClicked ) then:
        OnCloseClicked ( Sender , [ ceoCloseOthers ] )

procedure TSourceEditorManager . CloseOtherPagesClickedAsync ( Sender : PtrInt ):
    CloseOtherPagesClicked ( TObject ( Sender ) )

procedure TSourceEditorManager . CloseRightPagesClicked ( Sender : TObject ):
    if Assigned ( OnCloseClicked ) then:
        OnCloseClicked ( Sender , [ ceoCloseOthersOnRightSide ] )

procedure TSourceEditorManager . CloseRightPagesClickedAsync ( Sender : PtrInt ):
    CloseRightPagesClicked ( TObject ( Sender ) )

procedure TSourceEditorManager . ReadOnlyClicked ( Sender : TObject ):
    var
        ActEdit : TSourceEditor
    ActEdit := ActiveEditor
    if ActEdit = nil then:
        exit

    if ActEdit . ReadOnly and ( ActEdit . CodeBuffer <> nil ) and ( not ActEdit . CodeBuffer . IsVirtual ) and ( not FileIsWritable ( ActEdit . CodeBuffer . Filename ) ) then:
        IDEMessageDialog ( ueFileROCap , ueFileROText1 + ActEdit . CodeBuffer . Filename + ueFileROText2 , mtError , [ mbCancel ] )
        exit
    ActEdit . EditorComponent . ReadOnly := not ( ActEdit . EditorComponent . ReadOnly )
    if Assigned ( OnReadOnlyChanged ) then:
        OnReadOnlyChanged ( Self )
    ActEdit . SourceNotebook . UpdateStatusBar

procedure TSourceEditorManager . ToggleLineNumbersClicked ( Sender : TObject ):
    var
        MenuITem : TIDESpecialCommand
        ActEdit : TSourceEditor
        i : integer
        ShowLineNumbers : boolean
    MenuItem := Sender as TIDESpecialCommand
    ActEdit := ActiveEditor
    if ActEdit = nil then:
        exit

    MenuItem . Checked := not EditorOpts . GutterPartLine . Visible
    ShowLineNumbers := MenuItem . Checked

    for i := 0 to SourceEditorCount - 1 do:
        SourceEditors [ i ] . EditorComponent . Gutter . LineNumberPart . Visible := ShowLineNumbers
    EditorOpts . GutterPartLine . Visible := ShowLineNumbers
    EditorOpts . Save

procedure TSourceEditorManager . ToggleI18NForLFMClicked ( Sender : TObject ):
    //

procedure TSourceEditorManager . ShowUnitInfo ( Sender : TObject ):
    if Assigned ( OnShowUnitInfo ) then:
        OnShowUnitInfo ( Sender )

procedure TSourceEditorManager . CopyFilenameClicked ( Sender : TObject ):
    var
        ActSE : TSourceEditor
    ActSE := GetActiveSE
    if ActSE <> nil then:
        Clipboard . AsText := ActSE . FileName

procedure TSourceEditorManager . EditorPropertiesClicked ( Sender : TObject ):
    LazarusIDE . DoOpenIDEOptions ( nil , '' , [ TIDEEditorOptions , TCodeToolsOptions ] , [ ] )

initialization
InternalInit

finalization
InternalFinal
end.
