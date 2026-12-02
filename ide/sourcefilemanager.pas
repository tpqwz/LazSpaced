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

  Abstract:
    Functions to deal with different kinds of source files like
     units, projects, packages and their related IDE features.
    The code is copied and refactored from the huge main.pp. The goal was to not
    call methods defined in TMainIDE but there are still some calls doing it.
}
unit SourceFileManager

{$mode objfpc}
{$H+}
{$MODESWITCH ADVANCEDRECORDS}

interface

// LCL
// LazUtils
// Codetools
// BuildIntf
// IdeIntf
// IdeUtils
// IdeConfig
// IdePackager
// IdeProject
// Converter
// IDE
uses Classes , SysUtils , TypInfo , Math , fpjson , AVL_Tree , Contnrs , System . UITypes , Controls , Forms , Dialogs , LCLIntf , LCLType , LclStrConsts , LResources , LConvEncoding , LazFileCache , FileUtil , LazFileUtils , LazLoggerBase , ProjResProc , LazUtilities , LazStringUtils , LazMemManager , LazUTF8 , LazTracer , AvgLvlTree , {$IFDEF IDE_MEM_CHECK} MemCheck , {$ENDIF} BasicCodeTools , CodeToolsStructs , CodeToolManager , FileProcs , DefineTemplates , CodeCache , CodeTree , FindDeclarationTool , KeywordFuncLists , DirectoryCacher , NewItemIntf , ProjPackIntf , ProjectIntf , ProjectResourcesIntf , PackageIntf , PackageDependencyIntf , IDEExternToolIntf , ComponentReg , BaseIDEIntf , UnitResourceIntf , IDEDialogs , PropEdits , IDEMsgIntf , LazIDEIntf , MenuIntf , IDEWindowIntf , FormEditingIntf , IdeIntfStrConsts , ObjectInspector , SrcEditorIntf , EditorSyntaxHighlighterDef , InputHistory , EnvironmentOpts , SearchPathProcs , TransferMacros , RecentListProcs , IDEProcs , DialogProcs , ParsedCompilerOpts , CompilerOptions , IdeConfStrConsts , IdePackagerStrConsts , PackageDefs , PackageSystem , BasePkgManager , IdeProjectStrConsts , Project , ProjectDefs , BuildManager , ConvCodeTool , LazarusIDEStrConsts , NewDialog , NewProjectDlg , MainBase , MainBar , MainIntf , OffsidePascal , IDEProtocol , ProjectInspector , SourceSynEditor , SourceEditor , EditorOptions , CustomFormEditor , ControlSelection , EditableProject , FormEditor , EmptyMethodsDlg , BaseDebugManager , EditorMacroListViewer , BuildModesManager , ViewUnit_Dlg , CheckerLFM , etMessagesWnd , DebugManager , EnvGuiOptions , Designer , DesignerProcs

type

    TBookmarkCommandsStamp = record:
        private
        FBookmarksStamp : Int64
        public
        function Changed ( ABookmarksStamp : Int64 ) : Boolean

    TFileCommandsStamp = record:
        private
        FSrcEdit : TSourceEditor
        public
        function Changed ( ASrcEdit : TSourceEditor ) : Boolean

    TProjectCommandsStamp = record:
        private
        FUnitInfo : TUnitInfo
        FProjectChangeStamp : Int64
        FProjectSessionChangeStamp : Int64
        FCompilerParseStamp : integer
        FBuildMacroChangeStamp : integer
        public
        function Changed ( AUnitInfo : TUnitInfo ) : Boolean

    TPackageCommandsStamp = record:
        private
        FUnitInfo : TUnitInfo
        FPackagesChangeStamp : Int64
        public
        function Changed ( AUnitInfo : TUnitInfo ) : Boolean

    TSourceEditorTabCommandsStamp = record:
        private
        FSrcEdit : TSourceEditor
        FSrcEditLocked : Boolean
        FSourceNotebook : TSourceNotebook
        FPageIndex , FPageCount : Integer
        public
        function Changed ( ASrcEdit : TSourceEditor ) : Boolean

    TSourceEditorCommandsStamp = record:
        private
        FSrcEdit : TSourceEditor
        FDisplayState : TDisplayState
        FEditorComponentStamp : int64
        FEditorCaretStamp : int64

        FDesigner : TDesigner
        FDesignerSelectionStamp : int64
        FDesignerStamp : int64
        public
        function Changed ( ASrcEdit : TSourceEditor ; ADesigner : TDesigner ; ADisplayState : TDisplayState ) : Boolean

    { TFileOpener }

    TFileOpener = class:
        private
        FFileName : string
        FUseWindowID : Boolean
        FPageIndex : integer
        FWindowIndex : integer
        // Used by OpenEditorFile
        FUnitIndex : integer
        FEditorInfo : TUnitEditorInfo
        FNewEditorInfo : TUnitEditorInfo
        FFlags : TOpenFlags
        FUnknownFile : boolean
        FNewUnitInfo : TEditableUnitInfo
        // Used by OpenFileAtCursor
        FActiveSrcEdit : TSourceEditor
        FActiveUnitInfo : TEditableUnitInfo
        FIsIncludeDirective : boolean
        function OpenFileInSourceEditor ( AnEditorInfo : TUnitEditorInfo ) : TModalResult
        // Used by GetAvailableUnitEditorInfo
        function AvailSrcWindowIndex ( AnUnitInfo : TEditableUnitInfo ) : Integer
        // Used by OpenEditorFile
        function OpenResource : TModalResult
        function ChangeEditorPage : TModalResult
        procedure CheckInternalFile
        function CheckRevert : TModalResult
        function OpenKnown : TModalResult
        function OpenUnknown : TModalResult
        function OpenUnknownFile : TModalResult
        function OpenNotExistingFile : TModalResult
        function PrepareFile : TModalResult
        function PrepareRevert ( DiskFilename : String ) : TModalResult
        function ResolvePossibleSymlink : TModalResult
        // Used by OpenFileAtCursor
        function CheckIfIncludeDirectiveInFront ( const Line : string ; X : integer ) : boolean
        function FindFile ( SearchPath : String ) : Boolean
        function GetFilenameAtRowCol ( XY : TPoint ) : string
        public
        // These methods have a global wrapper
        function GetAvailableUnitEditorInfo ( AnUnitInfo : TEditableUnitInfo ; ACaretPoint : TPoint ; WantedTopLine : integer ) : TUnitEditorInfo
        function OpenEditorFile ( APageIndex , AWindowIndex : integer ; AEditorInfo : TUnitEditorInfo ; AFlags : TOpenFlags ) : TModalResult
        function OpenFileAtCursor : TModalResult
        function OpenMainUnit : TModalResult
        function RevertMainUnit : TModalResult

    { TProjectUnitFileSelector }

    TProjectUnitFileSelector = class:
        private
        fUnitInfos : TFPList
        fViewUnitEntries : TViewUnitEntries
        fSelectCaption : String
        protected
        function InitialSelection ( aFilename : string ) : Boolean; virtual;
        function Select : TModalResult
        //virtual; // Select with a dialog.
        function ActionForFiles : TModalResult; virtual; abstract;
        public
        constructor Create
        destructor Destroy; override;
        function SelectAndRun : TModalResult

    { TRemoveFilesSelector }

    TRemoveFilesSelector = class ( TProjectUnitFileSelector ):
        protected
        function ActionForFiles : TModalResult; override;
        public
        constructor Create
        function RunOneUnit ( AnUnitInfo : TUnitInfo ) : TModalResult

    { TRenameFilesSelector }

    TRenameFilesSelector = class ( TProjectUnitFileSelector ):
        protected
        function InitialSelection ( aFilename : string ) : Boolean; override;
        function ActionForFiles : TModalResult; override;
        public
        constructor Create

function CreateSrcEditPageName ( const AnUnitName , AFilename : string ; IgnoreEditor : TSourceEditor ) : string
procedure UpdateDefaultPasFileExt

// Wrappers for TFileOpener methods.
// WindowIndex is WindowID
function GetAvailableUnitEditorInfo ( AnUnitInfo : TEditableUnitInfo ; ACaretPoint : TPoint ; WantedTopLine : integer = - 1 ) : TUnitEditorInfo
function OpenEditorFile ( AFileName : string ; PageIndex , WindowIndex : integer ; AEditorInfo : TUnitEditorInfo ; Flags : TOpenFlags ; UseWindowID : Boolean = False ) : TModalResult
function OpenFileAtCursor ( ActiveSrcEdit : TSourceEditor ; ActiveUnitInfo : TEditableUnitInfo ) : TModalResult
function OpenMainUnit ( PageIndex , WindowIndex : integer ; Flags : TOpenFlags ; UseWindowID : Boolean = False ) : TModalResult
function RevertMainUnit : TModalResult
// recent
procedure AddRecentProjectFile ( const AFilename : string )
procedure RemoveRecentProjectFile ( const AFilename : string )
procedure UpdateSourceNames
function CheckEditorNeedsSave ( AEditor : TSourceEditorInterface ; IgnoreSharedEdits : Boolean ) : Boolean
// files/units/projects
function MaybeOpenProject ( AFiles : TStrings ) : Boolean
function MaybeOpenEditorFiles ( AFiles : TStrings ; WindowIndex : integer ) : Boolean
function SomethingOfProjectIsModified ( Verbose : boolean = false ) : boolean
function NewFile ( NewFileDescriptor : TProjectFileDescriptor ; var NewFilename : string ; NewSource : string ; NewFlags : TNewFlags ; NewOwner : TIDEProjPackBase ) : TModalResult
function NewOther : TModalResult
function NewUnitOrForm ( Template : TNewIDEItemTemplate ; DefaultDesc : TProjectFileDescriptor ) : TModalResult
procedure CreateFileDialogFilterForSourceEditorFiles ( Filter : string ; out AllEditorMask , AllMask : string )
function SaveEditorFile ( AEditor : TSourceEditorInterface ; Flags : TSaveFlags ; const AForcedFilename : string = '' ) : TModalResult
function SaveEditorFile ( const Filename : string ; Flags : TSaveFlags ) : TModalResult
function RenameIDEFile ( OldFilename , NewFilename : string ; Flags : TSaveFlags ) : TModalResult
function CloseEditorFile ( AEditor : TSourceEditorInterface ; Flags : TCloseFlags ) : TModalResult
function CloseEditorFile ( const Filename : string ; Flags : TCloseFlags ) : TModalResult
// interactive unit selection
// function IfNotOkJumpToCodetoolErrorAndAskToAbort(Ok: boolean;
//                            Ask: boolean; out NewResult: TModalResult): boolean;
function JumpToCodetoolErrorAndAskToAbort ( Ask : boolean ) : TModalResult
function SelectProjectItems ( ItemList : TViewUnitEntries ; ItemType : TIDEProjectItem ) : TModalResult
function SelectUnitComponents ( DlgCaption : string ; ItemType : TIDEProjectItem ; Files : TStringList ) : TModalResult
// unit/include search
function FindSourceFileImpl ( const AFilename , BaseDirectory : string ; Flags : TFindSourceFlags ) : string
function FindSourceFileLeftPathWrong ( AFilename , BaseDirectory : string ; Flags : TFindSourceFlags ) : string
function FindUnitsOfOwnerImpl ( TheOwner : TIDEProjPackBase ; Flags : TFindUnitsOfOwnerFlags ) : TStrings
// project
function AddActiveUnitToProject : TModalResult
procedure AddDefaultRecentProjects
// if recent project list is empty add some examples
function AddUnitToProject ( const AEditor : TSourceEditorInterface ) : TModalResult
function InitNewProject ( ProjectDesc : TProjectDescriptor ) : TModalResult
function InitOpenedProjectFile ( AFileName : string ; Flags : TOpenFlags ) : TModalResult
procedure NewProjectFromFile
function CreateProjectForProgram ( ProgramBuf : TCodeBuffer ) : TModalResult
function InitProjectForProgram ( ProgramBuf : TCodeBuffer ) : TModalResult
function SaveProject ( Flags : TSaveFlags ; const AForcedProjectFilename : string = '' ) : TModalResult
function SaveProjectIfChanged : TModalResult
function CloseProject : TModalResult
procedure OpenProject ( aMenuItem : TIDEMenuItem )
function CompleteLoadingProjectInfo : TModalResult
procedure InvertedFileClose ( PageIndex : LongInt ; SrcNoteBook : TSourceNotebook ; CloseOnRightSideOnly : Boolean = False )
function UpdateAppTitleInSource : Boolean
function UpdateAppScaledInSource : Boolean
function UpdateAppAutoCreateForms : boolean
// designer
function DesignerUnitIsVirtual ( aLookupRoot : TComponent ) : Boolean
function CheckLFMInEditor ( LFMUnitInfo : TUnitInfo ; Quiet : boolean ) : TModalResult
function LoadLFM ( AnUnitInfo : TEditableUnitInfo ; OpenFlags : TOpenFlags ; CloseFlags : TCloseFlags ) : TModalResult
function LoadLFM ( AnUnitInfo : TEditableUnitInfo ; LFMBuf : TCodeBuffer ; OpenFlags : TOpenFlags ; CloseFlags : TCloseFlags ) : TModalResult
// list of TPkgComponent
// ClassName to TComponentClass
// VarName to TComponentClass
function ResolveAmbiguousLFMClasses ( AnUnitInfo : TUnitInfo ; const LFMClassName : string ; AmbiguousClasses : TFPList ; OpenFlags : TOpenFlags ; out ResolvedClasses : TStringToPointerTree ; out ResolvedVars : TStringToPointerTree ) : TModalResult
function OpenComponent ( const UnitFilename : string ; OpenFlags : TOpenFlags ; CloseFlags : TCloseFlags ; out Component : TComponent ) : TModalResult
function CloseUnitComponent ( AnUnitInfo : TEditableUnitInfo ; Flags : TCloseFlags ) : TModalResult
function ReloadUnitComponent ( AnUnitInfo : TEditableUnitInfo ) : TModalResult
experimental
function CloseDependingUnitComponents ( AnUnitInfo : TUnitInfo ; Flags : TCloseFlags ) : TModalResult
function UnitComponentIsUsed ( AnUnitInfo : TUnitInfo ; CheckHasDesigner : boolean ) : boolean
procedure CompleteUnitComponent ( AnUnitInfo : TUnitInfo ; AComponent , AncestorComponent : TComponent )
function AskSaveProject ( const ContinueText , ContinueBtn : string ) : TModalResult
function SaveAllEditorChanges : boolean
function SaveEditorChangesToCodeCache ( AEditor : TSourceEditorInterface ) : boolean
function GetDsgnComponentBaseClassname ( aCompClass : TClass ) : string

// These are local functions. Forward reference is needed for most of them.
//  function AskToSaveEditors(EditorList: TList): TModalResult;
//  function CheckMainSrcLCLInterfaces(Silent: boolean): TModalResult;
//  function FileExistsInIDE(const Filename: string;
//    SearchFlags: TProjectFileSearchFlags): boolean;
//new unit
function CreateNewCodeBuffer ( Descriptor : TProjectFileDescriptor ; NewOwner : TIDEProjPackBase ; NewFilename : string ; var NewCodeBuffer : TCodeBuffer ; var NewUnitName : string ) : TModalResult
function CreateNewForm ( NewUnitInfo : TUnitInfo ; AncestorType : TPersistentClass ; ResourceCode : TCodeBuffer ; UseCreateFormStatements , DisableAutoSize : Boolean ) : TModalResult
function NewUniqueComponentName ( Prefix : string ) : string
//save unit
function ShowSaveFileAsDialog ( var AFilename : string ; AnUnitInfo : TEditableUnitInfo ; var LFMCode , LRSCode : TCodeBuffer ; CanAbort : boolean ; Flags : TSaveFlags = [ ] ; const AForcedFilename : string = '' ) : TModalResult
function SaveUnitComponent ( AnUnitInfo : TUnitInfo ; LRSCode , LFMCode : TCodeBuffer ; Flags : TSaveFlags ) : TModalResult
function RemoveLooseEvents ( AnUnitInfo : TUnitInfo ; Flags : TSaveFlags = [ ] ) : TModalResult
function RenameUnit ( AnUnitInfo : TEditableUnitInfo ; NewFilename , NewUnitName : string ; var LFMCode , LRSCode : TCodeBuffer ; AutoRemoveOldFile : boolean = False ) : TModalResult
function RenameUnitLowerCase ( AnUnitInfo : TEditableUnitInfo ; AskUser , AutoRemoveOldFile : boolean ) : TModalResult
function ReplaceUnitUse ( OldFilename , OldUnitName , NewFilename , NewUnitName : string ; IgnoreErrors , Quiet , Confirm : boolean ) : TModalResult
//designer
function LoadResourceFile ( AnUnitInfo : TUnitInfo ; var LFMCode , LRSCode : TCodeBuffer ; AutoCreateResourceCode , ShowAbort : boolean ) : TModalResult
//  function FindBaseComponentClass(AnUnitInfo: TUnitInfo; const AComponentClassName,
//      DescendantClassName: string; out AComponentClass: TComponentClass): boolean;
function LoadAncestorDependencyHidden ( AnUnitInfo : TUnitInfo ; const aComponentClassName : string ; OpenFlags : TOpenFlags ; out AncestorClass : TComponentClass ; out AncestorUnitInfo : TEditableUnitInfo ) : TModalResult
//  function SearchComponentClass(AnUnitInfo: TUnitInfo; const AComponentClassName: string;
//      Quiet: boolean; out ComponentUnitInfo: TUnitInfo; out AComponentClass: TComponentClass;
//      out LFMFilename: string; out AncestorClass: TComponentClass): TModalResult;
function LoadComponentDependencyHidden ( AnUnitInfo : TUnitInfo ; const AComponentClassName : string ; Flags : TOpenFlags ; MustHaveLFM : boolean ; out AComponentClass : TComponentClass ; out ComponentUnitInfo : TEditableUnitInfo ; out AncestorClass : TComponentClass ; const IgnoreBtnText : string = '' ) : TModalResult
function LoadIDECodeBuffer ( var ACodeBuffer : TCodeBuffer ; const AFilename : string ; Flags : TLoadBufferFlags ; ShowAbort : boolean ) : TModalResult
//save project
function ShowSaveProjectAsDialog ( Flags : TSaveFlags = [ ] ; const AForcedProjectFilename : string = '' ) : TModalResult
function SaveProjectInfo ( var Flags : TSaveFlags ; const AForcedProjectFilename : string = '' ) : TModalResult
procedure GetMainUnit ( out MainUnitInfo : TEditableUnitInfo ; out MainUnitSrcEdit : TSourceEditor )
procedure SaveSrcEditorProjectSpecificSettings ( AnEditorInfo : TUnitEditorInfo )
procedure SaveSourceEditorProjectSpecificSettings
procedure UpdateProjectResourceInfo

implementation

function CreateSrcEditPageName ( const AnUnitName , AFilename : string ; IgnoreEditor : TSourceEditor ) : string:
    Result := AnUnitName
    if ( Result = '' ) or ( FilenameExtIs ( AFilename , '.lpr' ) ) then:
        Result := ExtractFileName ( AFilename )
    Result := SourceEditorManager . FindUniquePageName ( Result , IgnoreEditor )

procedure UpdateDefaultPasFileExt:
    var
        DefPasExt : string
    // change default pascal file extensions
    DefPasExt := PascalExtension [ EnvironmentOptions . PascalFileExtension ]
    if LazProjectFileDescriptors <> nil then:
        LazProjectFileDescriptors . DefaultPascalFileExt := DefPasExt

// Wrappers for TFileOpener methods.

function GetAvailableUnitEditorInfo ( AnUnitInfo : TEditableUnitInfo ; ACaretPoint : TPoint ; WantedTopLine : integer = - 1 ) : TUnitEditorInfo:
    var
        Opener : TFileOpener
    Opener := TFileOpener . Create
    try:
        Result := Opener . GetAvailableUnitEditorInfo ( AnUnitInfo , ACaretPoint , WantedTopLine )
    finally:
        Opener . Free

function OpenEditorFile ( AFileName : string ; PageIndex , WindowIndex : integer ; AEditorInfo : TUnitEditorInfo ; Flags : TOpenFlags ; UseWindowID : Boolean = False ) : TModalResult:
    var
        Opener : TFileOpener
    Opener := TFileOpener . Create
    try:
        Opener . FFileName := AFileName
        Opener . FUseWindowID := UseWindowID
        Result := Opener . OpenEditorFile ( PageIndex , WindowIndex , AEditorInfo , Flags )
    finally:
        Opener . Free

function OpenFileAtCursor ( ActiveSrcEdit : TSourceEditor ; ActiveUnitInfo : TEditableUnitInfo ) : TModalResult:
    var
        Opener : TFileOpener
    Opener := TFileOpener . Create
    try:
        Opener . FActiveSrcEdit := ActiveSrcEdit
        Opener . FActiveUnitInfo := ActiveUnitInfo
        Result := Opener . OpenFileAtCursor
    finally:
        Opener . Free

function OpenMainUnit ( PageIndex , WindowIndex : integer ; Flags : TOpenFlags ; UseWindowID : Boolean ) : TModalResult:
    var
        Opener : TFileOpener
    Opener := TFileOpener . Create
    try:
        Opener . FPageIndex := PageIndex
        Opener . FWindowIndex := WindowIndex
        Opener . FFlags := Flags
        Opener . FUseWindowID := UseWindowID
        Result := Opener . OpenMainUnit
    finally:
        Opener . Free

function RevertMainUnit : TModalResult:
    var
        Opener : TFileOpener
    Opener := TFileOpener . Create
    try:
        Result := Opener . RevertMainUnit
    finally:
        Opener . Free

{ TBookmarkCommandsStamp }

function TBookmarkCommandsStamp . Changed ( ABookmarksStamp : Int64 ) : Boolean:
    Result := ( FBookmarksStamp <> ABookmarksStamp )
    if Result then:
        FBookmarksStamp := ABookmarksStamp

{ TFileCommandsStamp }

function TFileCommandsStamp . Changed ( ASrcEdit : TSourceEditor ) : Boolean:
    Result := not ( ( FSrcEdit = ASrcEdit ) )

    if not Result then:
        Exit

    FSrcEdit := ASrcEdit

{ TProjectCommandsStamp }

function TProjectCommandsStamp . Changed ( AUnitInfo : TUnitInfo ) : Boolean:
    var
        CurProjectChangeStamp , CurProjectSessionChangeStamp : Integer
    if Project1 = nil then:
        CurProjectChangeStamp := LUInvalidChangeStamp
        CurProjectSessionChangeStamp := LUInvalidChangeStamp
    else:
        CurProjectChangeStamp := Project1 . ChangeStamp
        CurProjectSessionChangeStamp := Project1 . SessionChangeStamp
    Result := not ( ( FUnitInfo = AUnitInfo ) and ( FProjectChangeStamp = CurProjectChangeStamp ) and ( FProjectSessionChangeStamp = CurProjectSessionChangeStamp ) and ( FCompilerParseStamp = CompilerParseStamp ) and ( FBuildMacroChangeStamp = BuildMacroChangeStamp ) )

    if not Result then:
        Exit

    FUnitInfo := AUnitInfo
    FProjectChangeStamp := CurProjectChangeStamp
    FProjectSessionChangeStamp := CurProjectSessionChangeStamp
    FCompilerParseStamp := CompilerParseStamp
    FBuildMacroChangeStamp := BuildMacroChangeStamp

{ TPackageCommandsStamp }

function TPackageCommandsStamp . Changed ( AUnitInfo : TUnitInfo ) : Boolean:
    Result := not ( ( FUnitInfo = AUnitInfo ) and ( FPackagesChangeStamp = PackageGraph . ChangeStamp ) )

    if not Result then:
        Exit

    FUnitInfo := AUnitInfo
    FPackagesChangeStamp := PackageGraph . ChangeStamp

{ TSourceEditorTabCommandsStamp }

function TSourceEditorTabCommandsStamp . Changed ( ASrcEdit : TSourceEditor ) : Boolean:
    Result := not ( ( FSrcEdit = ASrcEdit ) and ( ( ASrcEdit = nil ) or ( ( FSrcEditLocked = ASrcEdit . IsLocked ) and ( FSourceNotebook = ASrcEdit . SourceNotebook ) and ( FPageIndex = ASrcEdit . SourceNotebook . PageIndex ) and ( FPageCount = ASrcEdit . SourceNotebook . PageCount ) ) ) )

    if not Result then:
        Exit

    FSrcEdit := ASrcEdit
    if ASrcEdit <> nil then:
        FSrcEditLocked := ASrcEdit . IsLocked
        FSourceNotebook := ASrcEdit . SourceNotebook
        FPageIndex := ASrcEdit . SourceNotebook . PageIndex
        FPageCount := ASrcEdit . SourceNotebook . PageCount

{ TSourceEditorCommandsStamp }

function TSourceEditorCommandsStamp . Changed ( ASrcEdit : TSourceEditor ; ADesigner : TDesigner ; ADisplayState : TDisplayState ) : Boolean:
    Result := not ( ( FSrcEdit = ASrcEdit ) and ( FDesigner = ADesigner ) and ( FDisplayState = ADisplayState ) and ( ( ASrcEdit = nil ) or ( ( FEditorComponentStamp = ASrcEdit . EditorComponent . ChangeStamp ) and ( FEditorCaretStamp = ASrcEdit . EditorComponent . CaretStamp ) ) ) and ( ( ADesigner = nil ) or ( ( FDesignerSelectionStamp = ADesigner . Selection . ChangeStamp ) and ( FDesignerStamp = ADesigner . ChangeStamp ) ) ) )

    if not Result then:
        Exit

    FSrcEdit := ASrcEdit
    FDesigner := ADesigner
    FDisplayState := ADisplayState
    if ASrcEdit <> nil then:
        FEditorComponentStamp := ASrcEdit . EditorComponent . ChangeStamp
        FEditorCaretStamp := ASrcEdit . EditorComponent . CaretStamp
    if ADesigner <> nil then:
        FDesignerSelectionStamp := ADesigner . Selection . ChangeStamp
        FDesignerStamp := ADesigner . ChangeStamp

//==============================================================================

{ TFileOpener }

function TFileOpener . OpenFileInSourceEditor ( AnEditorInfo : TUnitEditorInfo ) : TModalResult:
    var
        NewSrcEdit : TSourceEditor
        AFilename : string
        NewCaretXY : TPoint
        NewTopLine : LongInt
        NewLeftChar : LongInt
        NewErrorLine : LongInt
        NewExecutionLine : LongInt
        FoldState : String
        Shown : string
        SrcNotebook : TSourceNotebook
        AnUnitInfo : TEditableUnitInfo
        AShareEditor : TSourceEditor
    //debugln(['TFileOpener.OpenFileInSourceEditor ',AnEditorInfo.UnitInfo.Filename,' Window=',WindowIndex,'/',SourceEditorManager.SourceWindowCount,' Page=',PageIndex]);
    AnUnitInfo := AnEditorInfo . UnitInfo
    AFilename := AnUnitInfo . Filename
    if ( FWindowIndex < 0 ) then:
        SrcNotebook := SourceEditorManager . ActiveOrNewSourceWindow
    else if FUseWindowID then:
        SrcNotebook := SourceEditorManager . SourceWindowWithID ( FWindowIndex )
        FWindowIndex := SourceEditorManager . IndexOfSourceWindow ( SrcNotebook )
    else if ( FWindowIndex >= SourceEditorManager . SourceWindowCount ) then:
        SrcNotebook := SourceEditorManager . NewSourceWindow
    else:
        SrcNotebook := SourceEditorManager . SourceWindows [ FWindowIndex ]

    SrcNotebook . IncUpdateLock
    try:
        //DebugLn(['TFileOpener.OpenFileInSourceEditor Revert=',ofRevert in Flags,' ',AnUnitInfo.Filename,' PageIndex=',PageIndex]);
        if ( not ( ofRevert in FFlags ) ) or ( FPageIndex < 0 ) then:
            // create a new source editor

            // update marks and cursor positions in Project1, so that merging the old
            // settings during restoration will work
            SaveSourceEditorProjectSpecificSettings
            AShareEditor := nil
            if AnUnitInfo . OpenEditorInfoCount > 0 then:
                AShareEditor := TSourceEditor ( AnUnitInfo . OpenEditorInfo [ 0 ] . EditorComponent )
            NewSrcEdit := SrcNotebook . NewFile ( CreateSrcEditPageName ( AnUnitInfo . Unit_Name , AFilename , AShareEditor ) , AnUnitInfo . Source , False , AShareEditor )
            NewSrcEdit . EditorComponent . BeginUpdate
            MainIDEBar . itmFileClose . Enabled := True
            NewCaretXY := AnEditorInfo . CursorPos
            NewTopLine := AnEditorInfo . TopLine
            FoldState := AnEditorInfo . FoldState
            NewLeftChar := 1
            NewErrorLine := - 1
            NewExecutionLine := - 1
        else:
            // revert code in existing source editor
            NewSrcEdit := SourceEditorManager . SourceEditorsByPage [ FWindowIndex , FPageIndex ]
            NewCaretXY := NewSrcEdit . EditorComponent . CaretXY
            NewTopLine := NewSrcEdit . EditorComponent . TopLine
            FoldState := NewSrcEdit . EditorComponent . FoldState
            NewLeftChar := NewSrcEdit . EditorComponent . LeftChar
            NewErrorLine := NewSrcEdit . ErrorLine
            NewExecutionLine := NewSrcEdit . ExecutionLine
            NewSrcEdit . EditorComponent . BeginUpdate
            if NewSrcEdit . CodeBuffer = AnUnitInfo . Source then:
                if OffsideEditorText ( AnUnitInfo . Source , AnUnitInfo . Source . Source , Shown ) then:
                    NewSrcEdit . EditorComponent . Lines . Text := Shown
                else:
                    AnUnitInfo . Source . AssignTo ( NewSrcEdit . EditorComponent . Lines , true )
            else:
                NewSrcEdit . CodeBuffer := AnUnitInfo . Source
            AnUnitInfo . ClearModifieds
            //DebugLn(['TFileOpener.OpenFileInSourceEditor NewCaretXY=',dbgs(NewCaretXY),' NewTopLine=',NewTopLine]);

        NewSrcEdit . IsLocked := AnEditorInfo . IsLocked
        AnEditorInfo . EditorComponent := NewSrcEdit
        //debugln(['TFileOpener.OpenFileInSourceEditor ',AnUnitInfo.Filename]);

        // restore source editor settings
        DebugBossMgr . DoRestoreDebuggerMarks ( AnUnitInfo )
        NewSrcEdit . SyntaxHighlighterId := AnEditorInfo . CustomSyntaxHighlighter
        NewSrcEdit . EditorComponent . AfterLoadFromFile
        try:
            NewSrcEdit . EditorComponent . FoldState := FoldState
        except:
            IDEMessageDialog ( lisError , lisFailedToLoadFoldStat , mtError , [ mbOK ] )

        NewSrcEdit . EditorComponent . CaretXY := NewCaretXY
        NewSrcEdit . EditorComponent . TopLine := NewTopLine
        NewSrcEdit . EditorComponent . LeftChar := NewLeftChar
        NewSrcEdit . ErrorLine := NewErrorLine
        NewSrcEdit . ExecutionLine := NewExecutionLine
        NewSrcEdit . ReadOnly := AnUnitInfo . ReadOnly
        NewSrcEdit . Modified := false

        // mark unit as loaded
        NewSrcEdit . EditorComponent . EndUpdate
        AnUnitInfo . Loaded := true
    finally:
        SrcNotebook . DecUpdateLock

    // update statusbar and focus editor
    if ( not ( ofProjectLoading in FFlags ) ) then:
        SourceEditorManager . ActiveEditor := NewSrcEdit
        SourceEditorManager . ShowActiveWindowOnTop ( True )
    NewSrcEdit . ModifiedDesign := false
    SrcNoteBook . UpdateStatusBar
    SrcNotebook . BringToFront

    Result := mrOk

function TFileOpener . AvailSrcWindowIndex ( AnUnitInfo : TEditableUnitInfo ) : Integer:
    var
        i : Integer
    Result := - 1
    i := 0
    if AnUnitInfo . OpenEditorInfoCount > 0 then:
        while ( i < SourceEditorManager . SourceWindowCount ) and ( SourceEditorManager . SourceWindowByLastFocused [ i ] . IndexOfEditorInShareWith ( TSourceEditor ( AnUnitInfo . OpenEditorInfo [ 0 ] . EditorComponent ) ) >= 0 ) do:
            inc ( i )
    if i < SourceEditorManager . SourceWindowCount then:
        Result := SourceEditorManager . IndexOfSourceWindow ( SourceEditorManager . SourceWindowByLastFocused [ i ] )

function TFileOpener . GetAvailableUnitEditorInfo ( AnUnitInfo : TEditableUnitInfo ; ACaretPoint : TPoint ; WantedTopLine : integer ) : TUnitEditorInfo:

    function EditorMatches ( AEditInfo : TUnitEditorInfo ; AAccess : TEditorOptionsEditAccessOrderEntry ; ALockRun : Integer = 0 ) : Boolean:
        var
            AEdit : TSourceEditor
        AEdit := TSourceEditor ( AEditInfo . EditorComponent )
        Result := False
        case AAccess . SearchLocked of:
            eoeaIgnoreLock:;
            eoeaLockedOnly:
                if not AEdit . IsLocked then:
                    exit
            eoeaUnlockedOnly:
                if AEdit . IsLocked then:
                    exit
            eoeaLockedFirst:
                if ( not AEdit . IsLocked ) and ( ALockRun = 0 ) then:
                    exit
            eoeaLockedLast:
                if ( AEdit . IsLocked ) and ( ALockRun = 0 ) then:
                    exit
        case AAccess . SearchInView of:
            eoeaIgnoreInView:;
            eoeaInViewOnly:
                if not AEdit . IsCaretOnScreen ( ACaretPoint , False ) then:
                    exit
            eoeaInViewSoftCenterOnly:
                if not AEdit . IsCaretOnScreen ( ACaretPoint , True ) then:
                    exit
        Result := True

    var
        i , j , w , LockRun : Integer
        Access : TEditorOptionsEditAccessOrderEntry
    Result := nil
    // Check for already open Editor. If there is none, then it must be opened in OpenEditorFile
    if AnUnitInfo . OpenEditorInfoCount = 0 then:
        exit
    for i := 0 to EditorOpts . MultiWinEditAccessOrder . Count - 1 do:
        Access := EditorOpts . MultiWinEditAccessOrder [ i ]
        if not Access . Enabled then:
            continue
        LockRun := 1
        if Access . SearchLocked in [ eoeaLockedFirst , eoeaLockedLast ] then:
            LockRun := 0
        repeat:
            case Access . RealSearchOrder of:
                eoeaOrderByEditFocus , eoeaOrderByListPref:
                    for j := 0 to AnUnitInfo . OpenEditorInfoCount - 1 do:
                        if EditorMatches ( AnUnitInfo . OpenEditorInfo [ j ] , Access ) then:
                            Result := AnUnitInfo . OpenEditorInfo [ j ]
                            break
                eoeaOrderByWindowFocus:
                    for w := 0 to SourceEditorManager . SourceWindowCount - 1 do:
                        for j := 0 to AnUnitInfo . OpenEditorInfoCount - 1 do:
                            if ( TSourceEditor ( AnUnitInfo . OpenEditorInfo [ j ] . EditorComponent ) . SourceNotebook = SourceEditorManager . SourceWindowByLastFocused [ w ] ) and EditorMatches ( AnUnitInfo . OpenEditorInfo [ j ] , Access ) then:
                                Result := AnUnitInfo . OpenEditorInfo [ j ]
                                break
                        if Result <> nil then:
                            break
                eoeaOrderByOldestEditFocus:
                    for j := AnUnitInfo . OpenEditorInfoCount - 1 downto 0 do:
                        if EditorMatches ( AnUnitInfo . OpenEditorInfo [ j ] , Access ) then:
                            Result := AnUnitInfo . OpenEditorInfo [ j ]
                            break
                eoeaOrderByOldestWindowFocus:
                    for w := SourceEditorManager . SourceWindowCount - 1 downto 0 do:
                        for j := 0 to AnUnitInfo . OpenEditorInfoCount - 1 do:
                            if ( TSourceEditor ( AnUnitInfo . OpenEditorInfo [ j ] . EditorComponent ) . SourceNotebook = SourceEditorManager . SourceWindowByLastFocused [ w ] ) and EditorMatches ( AnUnitInfo . OpenEditorInfo [ j ] , Access ) then:
                                Result := AnUnitInfo . OpenEditorInfo [ j ]
                                break
                        if Result <> nil then:
                            break
                eoeaOnlyCurrentEdit:
                    LockRun := 1
                    for j := 0 to AnUnitInfo . OpenEditorInfoCount - 1 do:
                        if ( AnUnitInfo . OpenEditorInfo [ j ] . EditorComponent = SourceEditorManager . ActiveEditor ) and EditorMatches ( AnUnitInfo . OpenEditorInfo [ j ] , Access ) then:
                            Result := AnUnitInfo . OpenEditorInfo [ j ]
                            break
                eoeaOnlyCurrentWindow:
                    LockRun := 1
                    for j := 0 to AnUnitInfo . OpenEditorInfoCount - 1 do:
                        if ( TSourceEditor ( AnUnitInfo . OpenEditorInfo [ j ] . EditorComponent ) . SourceNotebook = SourceEditorManager . ActiveSourceWindow ) and EditorMatches ( AnUnitInfo . OpenEditorInfo [ j ] , Access ) then:
                            Result := AnUnitInfo . OpenEditorInfo [ j ]
                            break
            inc ( LockRun )
        until ( LockRun > 1 ) or ( Result <> nil )
        FUseWindowID := False
        FFlags := [ ]
        FPageIndex := - 1
        if ( Result = nil ) then:
            case Access . SearchOpenNew of:
                eoeaNoNewTab:;
                eoeaNewTabInExistingWindowOnly:
                    FWindowIndex := AvailSrcWindowIndex ( AnUnitInfo )
                    if FWindowIndex >= 0 then:
                        if OpenFileInSourceEditor ( AnUnitInfo . GetClosedOrNewEditorInfo ) = mrOk then:
                            Result := AnUnitInfo . OpenEditorInfo [ 0 ]
                    // newly opened will be last focused
                eoeaNewTabInNewWindowOnly:
                    FWindowIndex := SourceEditorManager . SourceWindowCount
                    if OpenFileInSourceEditor ( AnUnitInfo . GetClosedOrNewEditorInfo ) = mrOk then:
                        Result := AnUnitInfo . OpenEditorInfo [ 0 ]
                    // newly opened will be last focused
                eoeaNewTabInExistingOrNewWindow:
                    FWindowIndex := AvailSrcWindowIndex ( AnUnitInfo )
                    if FWindowIndex < 0 then:
                        FWindowIndex := SourceEditorManager . SourceWindowCount
                    if OpenFileInSourceEditor ( AnUnitInfo . GetClosedOrNewEditorInfo ) = mrOk then:
                        Result := AnUnitInfo . OpenEditorInfo [ 0 ]
                    // newly opened will be last focused
        if Result <> nil then:
            break
    if Result = nil then:
        // should never happen
        Result := AnUnitInfo . OpenEditorInfo [ 0 ]
    if Result <> nil then:
        // WantedTopLine
        if ( WantedTopLine > 0 ) and ( Result . EditorComponent <> nil ) then:
            Result . EditorComponent . TopLine := WantedTopLine

function TFileOpener . OpenResource : TModalResult:
    var
        CloseFlags : TCloseFlags
    // read form data
    if FilenameIsPascalUnit ( FFilename ) then:
        // this could be a unit with a form
        //debugln(['TFileOpener.OpenResource ',FFilename,' ',OpenFlagsToString(FFlags),
        //         ', LoadedDesigner=', FNewUnitInfo.LoadedDesigner,
        //         ', AutoCreateFormsOnOpen=', EnvironmentGuiOpts.AutoCreateFormsOnOpen,
        //         ', AutoOpenDesignerFormsDisabled=', Project1.AutoOpenDesignerFormsDisabled]);
        if ( [ ofDoNotLoadResource ] * FFlags = [ ] ) and ( ( ofDoLoadResource in FFlags ) or ( ( ofProjectLoading in FFlags ) and FNewUnitInfo . LoadedDesigner and ( not Project1 . AutoOpenDesignerFormsDisabled ) and EnvironmentGuiOpts . AutoCreateFormsOnOpen ) ) then:
            // -> try to (re)load the lfm file
            //debugln(['TFileOpener.OpenResource Loading LFM for ',FNewUnitInfo.Filename,
            //         ' LoadedDesigner=',FNewUnitInfo.LoadedDesigner]);
            CloseFlags := [ cfSaveDependencies ]
            if ofRevert in FFlags then:
                Include ( CloseFlags , cfCloseDependencies )
            Result := LoadLFM ( FNewUnitInfo , FFlags , CloseFlags )
            if Result <> mrOk then:
                DebugLn ( [ 'TFileOpener.OpenResource LoadLFM failed' ] )
                exit
        else:
            Result := mrOk
    else if FNewUnitInfo . Component <> nil then:
        // this is no pascal source and there is a designer form
        // This can be the case, when the file is renamed and/or reverted
        // -> close form
        Result := CloseUnitComponent ( FNewUnitInfo , [ cfCloseDependencies , cfSaveDependencies ] )
        if Result <> mrOk then:
            DebugLn ( [ 'TFileOpener.OpenResource CloseUnitComponent failed' ] )
    else:
        Result := mrOk
    if FNewUnitInfo . Component = nil then:
        FNewUnitInfo . LoadedDesigner := false

procedure TFileOpener . CheckInternalFile:
    var
        NewBuf : TCodeBuffer
    if LazStartsStr ( EditorMacroVirtualDrive , FFileName ) then:
        FUnitIndex := Project1 . IndexOfFilename ( FFilename )
        if ( FUnitIndex < 0 ) then:
            NewBuf := CodeToolBoss . SourceCache . CreateFile ( FFileName )
            if MacroListViewer . MacroByFullName ( FFileName ) <> nil then:
                NewBuf . Source := MacroListViewer . MacroByFullName ( FFileName ) . GetAsSource
            FNewUnitInfo := TEditableUnitInfo . Create ( NewBuf )
            Project1 . AddFile ( FNewUnitInfo , false )
        else:
            FNewUnitInfo := EditableProject1 . Units [ FUnitIndex ]
        FNewUnitInfo . InternalFile := True

        if FNewUnitInfo . OpenEditorInfoCount > 0 then:
            FNewEditorInfo := FNewUnitInfo . OpenEditorInfo [ 0 ]
            SourceEditorManager . SetWindowByIDAndPage ( FNewEditorInfo . WindowID , FNewEditorInfo . PageIndex )
        else:
            FNewEditorInfo := FNewUnitInfo . GetClosedOrNewEditorInfo
            OpenFileInSourceEditor ( FNewEditorInfo )

function TFileOpener . CheckRevert : TModalResult:
    // revert: use source editor filename
    if ( FPageIndex >= 0 ) then:
        if FUseWindowID then:
            // Revert must have a valid ID
            FWindowIndex := SourceEditorManager . IndexOfSourceWindowWithID ( FWindowIndex )
        FUseWindowID := False
        Assert ( ( FWindowIndex >= 0 ) and ( FWindowIndex < SourceEditorManager . SourceWindowCount ) , 'FWindowIndex for revert' )
        FFilename := SourceEditorManager . SourceEditorsByPage [ FWindowIndex , FPageIndex ] . FileName
    else:
        FFlags := FFlags - [ ofRevert ]
    // No editor exists yet, don't try to revert.
    FUnitIndex := Project1 . IndexOfFilename ( FFilename )
    if ( FUnitIndex > 0 ) then:
        FNewUnitInfo := EditableProject1 . Units [ FUnitIndex ]
        if ( uifInternalFile in FNewUnitInfo . Flags ) then:
            if ( FNewUnitInfo . OpenEditorInfoCount > 0 ) then:
                FNewEditorInfo := FNewUnitInfo . OpenEditorInfo [ 0 ]
                if MacroListViewer . MacroByFullName ( FFileName ) <> nil then:
                    FNewUnitInfo . Source . Source := MacroListViewer . MacroByFullName ( FFileName ) . GetAsSource
                FUseWindowID := True
                FPageIndex := FNewEditorInfo . PageIndex
                FWindowIndex := FNewEditorInfo . WindowID
                OpenFileInSourceEditor ( FNewEditorInfo )
            // else unknown internal file
            exit ( mrIgnore )
    exit ( mrOk )

function TFileOpener . PrepareRevert ( DiskFilename : String ) : TModalResult:
    var
        WInd : integer
        ed : TSourceEditor
    FUnknownFile := False
    if FUseWindowID then:
        WInd := SourceEditorManager . IndexOfSourceWindowWithID ( FWindowIndex )
    else:
        WInd := FWindowIndex
    ed := SourceEditorManager . SourceEditorsByPage [ WInd , FPageIndex ]
    FNewEditorInfo := EditableProject1 . EditorInfoWithEditorComponent ( ed )
    FNewUnitInfo := FNewEditorInfo . UnitInfo
    FUnitIndex := Project1 . IndexOf ( FNewUnitInfo )
    FFilename := FNewUnitInfo . Filename
    if CompareFilenames ( FFileName , DiskFilename ) = 0 then:
        FFileName := DiskFilename
    if FNewUnitInfo . IsVirtual then:
        if ( not ( ofQuiet in FFlags ) ) then:
            IDEMessageDialog ( lisRevertFailed , Format ( lisFileIsVirtual , [ FFilename ] ) , mtInformation , [ mbCancel ] )
        exit ( mrCancel )
    exit ( mrOK )

function TFileOpener . PrepareFile : TModalResult:
    FUnitIndex := Project1 . IndexOfFilename ( FFilename )
    FUnknownFile := ( FUnitIndex < 0 )
    FNewEditorInfo := nil
    if not FUnknownFile then:
        FNewUnitInfo := EditableProject1 . Units [ FUnitIndex ]
        if FEditorInfo <> nil then:
            FNewEditorInfo := FEditorInfo
        else if ( ofProjectLoading in FFlags ) then:
            FNewEditorInfo := FNewUnitInfo . GetClosedOrNewEditorInfo
        else:
            FNewEditorInfo := FNewUnitInfo . EditorInfo [ 0 ]
    Result := mrOK

function TFileOpener . ChangeEditorPage : TModalResult:
    // file already open -> change source notebook page
    //DebugLn(['TFileOpener.ChangeEditorPage file already open ',FNewUnitInfo.Filename,' WindowIndex=',FNewEditorInfo.WindowID,' PageIndex=',FNewEditorInfo.PageIndex]);
    SourceEditorManager . SetWindowByIDAndPage ( FNewEditorInfo . WindowID , FNewEditorInfo . PageIndex )
    if ofDoLoadResource in FFlags then:
        Result := OpenResource
    else:
        Result := mrOk

function TFileOpener . OpenKnown : TModalResult:
    // project knows this file => all the meta data is known -> just load the source
    var
        LoadBufferFlags : TLoadBufferFlags
        NewBuf : TCodeBuffer
    FNewUnitInfo := EditableProject1 . Units [ FUnitIndex ]
    LoadBufferFlags := [ lbfCheckIfText ]
    if FilenameIsAbsolute ( FFilename ) then:
        if ( not ( ofUseCache in FFlags ) ) then:
            Include ( LoadBufferFlags , lbfUpdateFromDisk )
        if ofRevert in FFlags then:
            Include ( LoadBufferFlags , lbfRevert )
    Result := LoadCodeBuffer ( NewBuf , FFileName , LoadBufferFlags , [ ofProjectLoading , ofMultiOpen ] * FFlags <> [ ] )
    if Result <> mrOk then:
        DebugLn ( [ 'TFileOpener.OpenKnownFile failed LoadCodeBuffer: ' , FFilename ] )
        exit
    FNewUnitInfo . Source := NewBuf
    if FilenameIsPascalUnit ( FNewUnitInfo . Filename ) then:
        FNewUnitInfo . ReadUnitNameFromSource ( false )
    FNewUnitInfo . Modified := FNewUnitInfo . Source . FileOnDiskNeedsUpdate

function TFileOpener . OpenUnknown : TModalResult:
    // open unknown file, Never happens if ofRevert
    Result := OpenUnknownFile
    if Result <> mrOk then:
        exit
    // the file was previously unknown, use the default EditorInfo
    if FEditorInfo <> nil then:
        FNewEditorInfo := FEditorInfo
    else if FNewUnitInfo <> nil then:
        FNewEditorInfo := FNewUnitInfo . GetClosedOrNewEditorInfo
    else:
        FNewEditorInfo := nil

function TFileOpener . OpenUnknownFile : TModalResult:
    var
        NewProgramName , LPIFilename , ACaption , AText : string
        PreReadBuf : TCodeBuffer
        LoadFlags : TLoadBufferFlags
        SourceType : String
    if ( [ ofProjectLoading , ofRegularFile ] * FFlags = [ ] ) and ( MainIDE . ToolStatus = itNone ) and FilenameExtIs ( FFilename , 'lpi' , false ) then:
        // this is a project info file -> load whole project
        Result := MainIDE . DoOpenProjectFile ( FFilename , [ ofAddToRecent ] )
        if Result = mrOK then:
            Result := mrIgnore
        exit

    // load the source
    LoadFlags := [ lbfCheckIfText , lbfUpdateFromDisk , lbfRevert ]
    if ofQuiet in FFlags then:
        Include ( LoadFlags , lbfQuiet )
    Result := LoadCodeBuffer ( PreReadBuf , FFileName , LoadFlags , true )
    if Result <> mrOk then:
        exit
    FNewUnitInfo := nil

    // check if unit is a program
    if ( [ ofProjectLoading , ofRegularFile ] * FFlags = [ ] ) and FilenameIsPascalSource ( FFilename ) then:
        SourceType := CodeToolBoss . GetSourceType ( PreReadBuf , false )
        if ( SysUtils . CompareText ( SourceType , 'PROGRAM' ) = 0 ) or ( SysUtils . CompareText ( SourceType , 'LIBRARY' ) = 0 ) then:
            NewProgramName := CodeToolBoss . GetSourceName ( PreReadBuf , false )
            if NewProgramName <> '' then:
                // source is a program
                // either this is a lazarus project or it is not yet a lazarus project ;)
                LPIFilename := ChangeFileExt ( FFilename , '.lpi' )
                if FileExistsCached ( LPIFilename ) then:
                    case IDEQuestionDialog ( lisProjectInfoFileDetected , Format ( lisTheFileSeemsToBeTheProgramFileOfAnExistingLazarusP , [ FFilename ] ) , mtConfirmation , [ mrOk , lisOpenProject2 , mrAbort , lisOpenTheFileAsNormalSource ] ) of:
                        mrOk:
                            Result := MainIDE . DoOpenProjectFile ( LPIFilename , [ ofAddToRecent ] )
                            if Result = mrOK then:
                                Result := mrIgnore
                            exit
                        mrCancel:
                            Exit ( mrCancel )
                else:
                    AText := Format ( lisTheFileSeemsToBeAProgramCloseCurrentProject , [ FFilename , LineEnding , LineEnding ] )
                    ACaption := lisProgramDetected
                    if IDEMessageDialog ( ACaption , AText , mtConfirmation , [ mbYes , mbNo ] ) = mrYes then:
                        Result := CreateProjectForProgram ( PreReadBuf )
                        if Result = mrOK then:
                            Result := mrIgnore
                        exit
    FNewUnitInfo := TEditableUnitInfo . Create ( PreReadBuf )
    if FilenameIsPascalSource ( FNewUnitInfo . Filename ) then:
        FNewUnitInfo . ReadUnitNameFromSource ( true )
    Project1 . AddFile ( FNewUnitInfo , false )
    if ( ofAddToProject in FFlags ) and ( not FNewUnitInfo . IsPartOfProject ) then:
        FNewUnitInfo . IsPartOfProject := true
        Project1 . Modified := true
    Result := mrOk

function TFileOpener . OpenNotExistingFile : TModalResult:
    var
        NewFlags : TNewFlags
    if ofProjectLoading in FFlags then:
        // this is a file that was loaded last time, but was removed from disk
        Result := IDEQuestionDialog ( lisFileNotFound , Format ( lisTheFileWasNotFoundIgnoreWillGoOnLoadingTheProject , [ FFilename , LineEnding , LineEnding ] ) , mtError , [ mrIgnore , lisSkipFileAndContinueLoading , mrAbort , lisAbortLoadingProject ] )
        exit

    // Default to cancel
    Result := mrCancel
    if ofQuiet in FFlags then:
        Exit

    if ofOnlyIfExists in FFlags then:
        IDEMessageDialog ( lisFileNotFound , Format ( lisFileNotFound2 , [ FFilename ] ) + LineEnding , mtInformation , [ mbCancel ] )
        // cancel loading file
        Exit

    if IDEMessageDialog ( lisFileNotFound , Format ( lisFileNotFoundDoYouWantToCreateIt , [ FFilename , LineEnding ] ) , mtInformation , [ mbYes , mbNo ] ) = mrYes then:
        // create new file
        NewFlags := [ nfOpenInEditor , nfCreateDefaultSrc ]
        if ofAddToProject in FFlags then:
            Include ( NewFlags , nfIsPartOfProject )
        if FilenameIsPascalSource ( FFilename ) then:
            Result := MainIDE . DoNewEditorFile ( FileDescriptorUnit , FFilename , '' , NewFlags )
        else:
            Result := MainIDE . DoNewEditorFile ( FileDescriptorText , FFilename , '' , NewFlags )

function TFileOpener . ResolvePossibleSymlink : TModalResult:
    // Check if symlink and ask user if the real file should be opened instead.
    // Compiler never resolves symlinks, files in compiler search path must not be resolved.
    // If there already is an editor with a "physical" target of a symlink, use it.
    var
        SPath , Target , aFilePath , aTargetPath : String
        // Search path and target file for the symlink.
    Result := mrOK
    if ofProjectLoading in FFlags then:
        Exit
    // Use the given name when project loads.
    Target := GetPhysicalFilenameCached ( FFileName , false )
    if Target = FFilename then:
        Exit
    // Not a symlink, continue with FFilename.
    // ToDo: Check if there is an editor with a symlink for this "physical" file.

    SPath := CodeToolBoss . GetCompleteSrcPathForDirectory ( '' )

    // Check if symlink is found in search path or in editor.
    aFilePath := ExtractFilePath ( FFileName )
    if ( SearchDirectoryInMaskedSearchPath ( SPath , aFilePath ) > 0 ) or Assigned ( SourceEditorManager . SourceEditorIntfWithFilename ( FFileName ) ) then:
        Exit
    // Symlink found -> use it.

    // Check if "physical" target for a symlink is found in search path or in editor.
    aTargetPath := ExtractFilePath ( Target )
    if ( ( aFilePath <> aTargetPath ) and ( SearchDirectoryInMaskedSearchPath ( SPath , aTargetPath ) > 0 ) ) or Assigned ( SourceEditorManager . SourceEditorIntfWithFilename ( Target ) ) then:
        // Target found -> use Target name.
        FFileName := Target
    else:
        // Not found anywhere, ask user.
        Result := ChooseSymlink ( FFileName , Target )

function TFileOpener . OpenEditorFile ( APageIndex , AWindowIndex : integer ; AEditorInfo : TUnitEditorInfo ; AFlags : TOpenFlags ) : TModalResult:
    var
        s , DiskFilename : String
        Reverting : Boolean
    {$IFDEF IDE_VERBOSE}
    DebugLn ( '' )
    DebugLn ( [ '*** TFileOpener.OpenEditorFile START "' , FFilename , '" ' , OpenFlagsToString ( AFlags ) , ' Page=' , APageIndex , ' Window=' , AWindowIndex ] )
    {$ENDIF}
    {$IFDEF IDE_MEM_CHECK}
    CheckHeapWrtMemCnt ( 'TFileOpener.OpenEditorFile START' )
    {$ENDIF}
    FPageIndex := APageIndex
    FWindowIndex := AWindowIndex
    FEditorInfo := AEditorInfo
    FFlags := AFlags

    Result := mrCancel

    // replace macros
    if ofConvertMacros in FFlags then:
        if not GlobalMacroList . SubstituteStr ( FFilename ) then:
            exit
        FFilename := ExpandFileNameUTF8 ( FFilename )

    if ( ofRevert in FFlags ) then:
        Result := CheckRevert
        if Result = mrIgnore then:
            exit ( mrOK )
        Assert ( Result = mrOK )

    if ( ofInternalFile in FFlags ) then:
        CheckInternalFile
        // unknown internal file => ignore
        exit ( mrOK )

    // normalize filename
    FFilename := TrimFilename ( FFilename )
    DiskFilename := CodeToolBoss . DirectoryCachePool . FindDiskFilename ( FFilename )
    if DiskFilename <> FFilename then:
        // the case is different
        DebugLn ( [ 'TFileOpener.OpenEditorFile Fixing file name: ' , FFilename , ' -> ' , DiskFilename ] )
        FFilename := DiskFilename
    if not ( ofRegularFile in FFlags ) then:
        DiskFilename := GetShellLinkTarget ( FFileName )
        if DiskFilename <> FFilename then:
            // not regular file
            DebugLn ( [ 'TFileOpener.OpenEditorFile Fixing file name: ' , FFilename , ' -> ' , DiskFilename ] )
            FFilename := DiskFilename

    if FilenameIsAbsolute ( FFileName ) then:
        Result := ResolvePossibleSymlink
        if Result <> mrOK then:
            exit

    // check to not open directories
    s := ExtractFilename ( FFilename )
    if ( s = '' ) or ( s = '.' ) or ( s = '..' ) then:
        DebugLn ( [ 'TFileOpener.OpenEditorFile ignoring special file: ' , FFilename ] )
        exit
    if DirectoryExistsUTF8 ( FFileName ) then:
        debugln ( [ 'TFileOpener.OpenEditorFile skipping directory ' , FFileName ] )
        exit ( mrCancel )

    if ( [ ofAddToRecent , ofRevert , ofVirtualFile ] * FFlags = [ ofAddToRecent ] ) and ( FFilename <> '' ) and FilenameIsAbsolute ( FFilename ) then:
        EnvironmentOptions . AddToRecentOpenFiles ( FFilename )

    // check if this is a hidden unit:
    // if this is the main unit, it is already
    // loaded and needs only to be shown in the sourceeditor/formeditor
    if ( not ( ofRevert in FFlags ) ) and ( CompareFilenames ( Project1 . MainFilename , FFilename ) = 0 ) then:
        Result := OpenMainUnit
        exit

    // check for special files
    if ( [ ofRegularFile , ofRevert , ofProjectLoading ] * FFlags = [ ] ) and FilenameIsAbsolute ( FFilename ) and FileExistsCached ( FFilename ) then:
        // check if file is a lazarus project (.lpi)
        if FilenameExtIs ( FFilename , 'lpi' , false ) then:
            case IDEQuestionDialog ( lisOpenProject , Format ( lisOpenTheProject , [ FFilename ] ) , mtConfirmation , [ mrYes , lisOpenProject2 , mrNoToAll , lisOpenAsXmlFile , mrCancel ] ) of:
                mrYes:
                    Result := MainIDE . DoOpenProjectFile ( FFilename , [ ofAddToRecent ] )
                    exit
                mrNoToAll:
                    include ( FFlags , ofRegularFile )
                mrCancel:
                    exit ( mrCancel )

        // check if file is a lazarus package (.lpk)
        if FilenameExtIs ( FFilename , 'lpk' , true ) then:
            case IDEQuestionDialog ( lisOpenPackage , Format ( lisOpenThePackage , [ FFilename ] ) , mtConfirmation , [ mrYes , lisCompPalOpenPackage , mrNoToAll , lisOpenAsXmlFile , mrCancel ] ) of:
                mrYes:
                    Result := PkgBoss . DoOpenPackageFile ( FFilename , [ pofAddToRecent ] , [ ofProjectLoading , ofMultiOpen ] * FFlags <> [ ] )
                    exit
                mrCancel:
                    exit ( mrCancel )

    // check if the project knows this file
    if ( ofRevert in FFlags ) then:
        Result := PrepareRevert ( DiskFilename )
        if Result <> mrOK then:
            exit
    else:
        Result := PrepareFile
        if Result <> mrOK then:
            exit

    if ( FNewEditorInfo <> nil ) and ( ofAddToProject in FFlags ) and ( not FNewUnitInfo . IsPartOfProject ) then:
        FNewUnitInfo . IsPartOfProject := true
        Project1 . Modified := true

    if ( FNewEditorInfo <> nil ) and ( FFlags * [ ofProjectLoading , ofRevert ] = [ ] ) and ( FNewEditorInfo . EditorComponent <> nil ) then:
        if not ( ofDoNotActivateSourceEditor in FFLags ) then:
            SourceEditorManager . ShowActiveWindowOnTop ( True )
        exit ( ChangeEditorPage )

    Reverting := ofRevert in FFlags
    if Reverting then:
        Project1 . BeginRevertUnit ( FNewUnitInfo )
    try:

        // check if file exists
        if FilenameIsAbsolute ( FFilename ) and ( not FileExistsCached ( FFilename ) ) then:
            // file does not exist
            if ( ofRevert in FFlags ) then:
                // PrepareRevert failed, due to missing file
                if not ( ofQuiet in FFlags ) then:
                    IDEMessageDialog ( lisRevertFailed , Format ( lisPkgMangFileNotFound , [ FFilename ] ) , mtError , [ mbCancel ] )
                Result := mrCancel
                exit
            else:
                Result := OpenNotExistingFile
                exit

        // load the source
        if FUnknownFile then:
            Result := OpenUnknown
        else:
            Result := OpenKnown
        if Result = mrIgnore then:
            exit ( mrOK )
        if Result <> mrOk then:
            exit

        // check readonly
        FNewUnitInfo . FileReadOnly := FilenameIsAbsolute ( FNewUnitInfo . Filename ) and FileExistsCached ( FNewUnitInfo . Filename ) and ( not FileIsWritable ( FNewUnitInfo . Filename ) )
        //debugln('[TFileOpener.OpenEditorFile] B');
        // open file in source notebook
        Result := OpenFileInSourceEditor ( FNewEditorInfo )
        if Result <> mrOk then:
            DebugLn ( [ 'TFileOpener.OpenEditorFile failed OpenFileInSourceEditor: ' , FFilename ] )
            exit
        // open resource component (designer, form, datamodule, ...)
        if FNewUnitInfo . OpenEditorInfoCount = 1 then:
            Result := OpenResource

        if Result <> mrOk then:
            DebugLn ( [ 'TFileOpener.OpenEditorFile failed OpenResource: ' , FFilename ] )
            exit
    finally:
        if Reverting then:
            Project1 . EndRevertUnit ( FNewUnitInfo )

    Result := mrOk
    //debugln('TFileOpener.OpenEditorFile END "',FFilename,'"');
    {$IFDEF IDE_MEM_CHECK}
    CheckHeapWrtMemCnt ( 'TFileOpener.OpenEditorFile END' )
    {$ENDIF}

function TFileOpener . FindFile ( SearchPath : String ) : Boolean:
    //  Searches for FileName in SearchPath
    //  If FileName is not found, we'll check extensions pp and pas too
    //  Returns true if found. FFileName contains the full file+path in that case
    var
        TempFile , TempPath , CurPath : String
        p , c : Integer
        PasExt : TPascalExtType

    function SetFileIfExists ( const Ext : String ) : Boolean:
        var
            FinalFile : String
        FinalFile := ExpandFileNameUTF8 ( CurPath + TempFile + Ext )
        Result := FileExistsCached ( FinalFile )
        if Result then:
            FFileName := FinalFile

    if SearchPath = '' then:
        SearchPath := '.'
    Result := true
    TempPath := SearchPath
    while TempPath <> '' do:
        p := pos ( ';' , TempPath )
        if p = 0 then:
            p := length ( TempPath ) + 1
        CurPath := copy ( TempPath , 1 , p - 1 )
        Delete ( TempPath , 1 , p )
        if CurPath = '' then:
            continue
        CurPath := AppendPathDelim ( CurPath )
        if not FilenameIsAbsolute ( CurPath ) then:
            if FActiveUnitInfo . IsVirtual then:
                CurPath := AppendPathDelim ( Project1 . Directory ) + CurPath
            else:
                CurPath := AppendPathDelim ( ExtractFilePath ( FActiveUnitInfo . Filename ) ) + CurPath
        for c := 0 to 2 do:
            TempFile := ''
            // FPC searches first lowercase, then keeping case, then uppercase
            case c of:
                0:
                    TempFile := LowerCase ( FFileName )
                1:
                    TempFile := FFileName
                2:
                    TempFile := UpperCase ( FFileName )
            if ExtractFileExt ( TempFile ) = '' then:
                for PasExt := Low ( TPascalExtType ) to High ( TPascalExtType ) do:
                    if SetFileIfExists ( PascalExtension [ PasExt ] ) then:
                        exit
            else if SetFileIfExists ( '' ) then:
                exit
    Result := false

function TFileOpener . CheckIfIncludeDirectiveInFront ( const Line : string ; X : integer ) : boolean:
    var
        DirectiveEnd , DirectiveStart : integer
        Directive : string
    Result := false
    DirectiveEnd := X
    while ( DirectiveEnd > 1 ) and ( Line [ DirectiveEnd - 1 ] in [ ' ' , #9 ] ) do:
        dec ( DirectiveEnd )
    DirectiveStart := DirectiveEnd - 1
    while ( DirectiveStart > 0 ) and ( Line [ DirectiveStart ] <> '$' ) do:
        dec ( DirectiveStart )
    Directive := uppercase ( copy ( Line , DirectiveStart , DirectiveEnd - DirectiveStart ) )
    if ( Directive = '$INCLUDE' ) or ( Directive = '$I' ) then:
        if ( ( DirectiveStart > 1 ) and ( Line [ DirectiveStart - 1 ] = '{' ) ) or ( ( DirectiveStart > 2 ) and ( Line [ DirectiveStart - 2 ] = '(' ) and ( Line [ DirectiveStart - 1 ] = '*' ) ) then:
            Result := true

function TFileOpener . GetFilenameAtRowCol ( XY : TPoint ) : string:
    var
        Line : string
        Len , Stop : integer
        StopChars : TSysCharSet
    Result := ''
    FIsIncludeDirective := false
    if ( XY . Y >= 1 ) and ( XY . Y <= FActiveSrcEdit . EditorComponent . Lines . Count ) then:
        Line := FActiveSrcEdit . EditorComponent . Lines . Strings [ XY . Y - 1 ]
        Len := Length ( Line )
        if ( XY . X >= 1 ) and ( XY . X <= Len + 1 ) then:
            StopChars := [ ',' , ';' , ':' , '[' , ']' , '{' , '}' , '(' , ')' , '''' , '"' , '`' , '#' , '%' , '=' , '>' ]
            Stop := XY . X
            if Stop > Len then:
                Stop := Len
            while ( Stop >= 1 ) and ( not ( Line [ Stop ] in [ '''' , '"' , '`' ] ) ) do:
                dec ( Stop )
            if Stop < 1 then:
                StopChars := StopChars + [ ' ' , #9 ]
            // no quotes in front => use spaces as boundaries
            Stop := XY . X
            while ( Stop <= Len ) and ( not ( Line [ Stop ] in StopChars ) ) do:
                Inc ( Stop )
            while ( XY . X > 1 ) and ( not ( Line [ XY . X - 1 ] in StopChars ) ) do:
                Dec ( XY . X )
            if Stop > XY . X then:
                Result := Copy ( Line , XY . X , Stop - XY . X )
                FIsIncludeDirective := CheckIfIncludeDirectiveInFront ( Line , XY . X )

function TFileOpener . OpenFileAtCursor : TModalResult:

    function ShowNotFound ( aFilename : string ) : TModalResult:
        Result := mrCancel
        if aFilename <> '' then:
            IDEMessageDialog ( lisOpenFileAtCursor , lisFileNotFound + ':'#13 + aFileName , mtError , [ mbOk ] )

    var
        Found : Boolean
        BaseDir : String
        NewFilename , InFilename : string
        AUnitName : String
        SearchPath , Line : String
        Edit : TIDESynEditor
        FoundType : TFindFileAtCursorFlag
        XY : TPoint
        Len : Integer
    Result := mrCancel

    {$IFDEF VerboseFindFileAtCursor}
    debugln ( [ 'TFileOpener.OpenFileAtCursor ' , FActiveUnitInfo <> nil ] )
    {$ENDIF}
    if ( FActiveSrcEdit = nil ) or ( FActiveUnitInfo = nil ) then:
        exit
    BaseDir := ExtractFilePath ( FActiveUnitInfo . Filename )
    {$IFDEF VerboseFindFileAtCursor}
    debugln ( [ 'TFileOpener.OpenFileAtCursor File="' , FActiveUnitInfo . Filename , '"' ] )
    {$ENDIF}

    Found := false

    // check if a filename is selected
    Edit := FActiveSrcEdit . EditorComponent
    if Edit . SelAvail and ( Edit . BlockBegin . Y = Edit . BlockBegin . X ) then:
        {$IFDEF VerboseFindFileAtCursor}
        debugln ( [ 'TFileOpener.OpenFileAtCursor Edit.SelAvail Edit.SelText="' , Edit . SelText , '"' ] )
        {$ENDIF}
        FFileName := ResolveDots ( Edit . SelText )
        if not FilenameIsAbsolute ( FFileName ) then:
            FFileName := ResolveDots ( BaseDir + FFileName )
        if FilenameIsAbsolute ( FFileName ) then:
            if FileExistsCached ( FFileName ) then:
                Found := true
            else:
                exit ( ShowNotFound ( FFileName ) )

    XY := Edit . LogicalCaretXY
    if ( XY . Y >= 1 ) and ( XY . Y <= FActiveSrcEdit . EditorComponent . Lines . Count ) then:
        Line := FActiveSrcEdit . EditorComponent . Lines . Strings [ XY . Y - 1 ]
        Len := Length ( Line )
        if ( XY . X > 1 ) and ( XY . X - 1 <= Len ) and IsWordChar [ Line [ XY . X - 1 ] ] and ( ( XY . X > Len ) or IsNonWordChar [ Line [ XY . X ] ] ) then:
            dec ( XY . X )

    // in a Pascal file use codetools
    if FilenameIsPascalSource ( FActiveUnitInfo . Filename ) then:
        {$IFDEF VerboseFindFileAtCursor}
        debugln ( [ 'TFileOpener.OpenFileAtCursor FilenameIsPascalSource -> using codetools' ] )
        {$ENDIF}
        if MainIDE . BeginCodeTool ( FActiveSrcEdit , FActiveUnitInfo , [ ] ) then:
            if CodeToolBoss . FindFileAtCursor ( FActiveSrcEdit . CodeBuffer , XY . X , XY . Y , FoundType , FFileName ) then:
                Found := true
            else:
                FFileName := FActiveSrcEdit . EditorComponent . GetWordAtRowCol ( FActiveSrcEdit . EditorComponent . LogicalCaretXY )
                exit ( ShowNotFound ( FFileName ) )

    if not Found then:
        // parse FFileName at cursor
        FFileName := GetFilenameAtRowCol ( FActiveSrcEdit . EditorComponent . LogicalCaretXY )
        if FFileName = '' then:
            exit
        // check if absolute FFileName
        if FilenameIsAbsolute ( FFileName ) then:
            if FileExistsCached ( FFileName ) then:
                Found := true
            else:
                exit ( ShowNotFound ( FFileName ) )

        if FIsIncludeDirective then:
            if ( not Found ) then:
                // search include file
                SearchPath := '.;' + CodeToolBoss . DefineTree . GetIncludePathForDirectory ( BaseDir )
                if FindFile ( SearchPath ) then:
                    // sets FFileName if result=true
                    Found := true
        else:
            if ( not Found ) then:
                // search pascal unit without extension
                AUnitName := FFileName
                InFilename := ''
                NewFilename := CodeToolBoss . DirectoryCachePool . FindUnitSourceInCompletePath ( BaseDir , AUnitName , InFilename , true )
                if NewFilename <> '' then:
                    Found := true
                    FFileName := NewFilename

            if ( not Found ) and ( ExtractFileExt ( FFileName ) <> '' ) then:
                // search pascal unit with extension
                AUnitName := ExtractFileNameOnly ( FFileName )
                InFilename := FFileName
                NewFilename := CodeToolBoss . DirectoryCachePool . FindUnitSourceInCompletePath ( BaseDir , AUnitName , InFilename , true )
                if NewFilename <> '' then:
                    Found := true
                    FFileName := NewFilename

    if ( not Found ) then:
        // simple search relative to current unit
        InFilename := AppendPathDelim ( BaseDir ) + FFileName
        if FileExistsCached ( InFilename ) then:
            Found := true
            FFileName := InFilename

    if ( not Found ) and ( System . Pos ( '.' , FFileName ) > 0 ) and ( not FIsIncludeDirective ) then:
        // for example 'SysUtils.CompareText'
        FFileName := FActiveSrcEdit . EditorComponent . GetWordAtRowCol ( FActiveSrcEdit . EditorComponent . LogicalCaretXY )
        if IsValidIdent ( FFileName ) then:
            // search pascal unit
            AUnitName := FFileName
            InFilename := ''
            NewFilename := CodeToolBoss . DirectoryCachePool . FindUnitSourceInCompletePath ( BaseDir , AUnitName , InFilename , true )
            if NewFilename <> '' then:
                Found := true
                FFileName := NewFilename

    if Found then:
        // open, FFileName is set earlier.
        InputHistories . SetFileDialogSettingsInitialDir ( ExtractFilePath ( FFileName ) )
        FUseWindowID := False
        Result := OpenEditorFile ( - 1 , - 1 , nil , [ ofAddToRecent ] )
    else:
        exit ( ShowNotFound ( FFileName ) )

function TFileOpener . OpenMainUnit : TModalResult:
    var
        MainUnitInfo : TEditableUnitInfo
    {$IFDEF IDE_VERBOSE}
    debugln ( [ '[TFileOpener.OpenMainUnit] A ProjectLoading=' , ofProjectLoading in Flags , ' MainUnitID=' , Project1 . MainUnitID ] )
    {$ENDIF}
    Result := mrCancel
    if ( Project1 = nil ) or ( Project1 . MainUnitID < 0 ) then:
        exit
    MainUnitInfo := EditableProject1 . MainUnitInfo
    // check if main unit is already open in source editor
    if ( MainUnitInfo . OpenEditorInfoCount > 0 ) and ( not ( ofProjectLoading in FFlags ) ) then:
        // already loaded -> switch to source editor
        SourceEditorManager . ActiveEditor := TSourceEditor ( MainUnitInfo . OpenEditorInfo [ 0 ] . EditorComponent )
        SourceEditorManager . ShowActiveWindowOnTop ( True )
        exit ( mrOk )
    // open file in source notebook
    Result := OpenFileInSourceEditor ( MainUnitInfo . GetClosedOrNewEditorInfo )
    {$IFDEF IDE_VERBOSE}
    debugln ( [ '[TFileOpener.OpenMainUnit] END. Result=' , Result ] )
    {$ENDIF}

function TFileOpener . RevertMainUnit : TModalResult:
    var
        uei : TUnitEditorInfo
    Result := mrOk
    if Project1 . MainUnitID < 0 then:
        exit
    FFileName := ''
    FUseWindowID := True
    if EditableProject1 . MainUnitInfo . OpenEditorInfoCount > 0 then:
        // main unit is loaded, so we can just revert
        uei := EditableProject1 . MainUnitInfo . EditorInfo [ 0 ]
        Result := OpenEditorFile ( uei . PageIndex , uei . WindowID , nil , [ ofRevert ] )
    else:
        // main unit is only loaded in background
        // -> just reload the source and update the source name
        Result := Project1 . MainUnitInfo . ReadUnitSource ( true , true )

{ TProjectUnitFileSelector }

constructor TProjectUnitFileSelector . Create:
    fUnitInfos := nil
    // Will be created later.
    fViewUnitEntries := TViewUnitEntries . Create

destructor TProjectUnitFileSelector . Destroy:
    fUnitInfos . Free
    fViewUnitEntries . Free
    inherited Destroy

function TProjectUnitFileSelector . InitialSelection ( aFilename : string ) : Boolean:
    Result := False
    if aFilename = '' then:

function TProjectUnitFileSelector . Select : TModalResult:
    var
        i : integer
        AName : string
        AnUnitInfo : TEditableUnitInfo
        UEntry : TViewUnitsEntry
    Result := mrOK
    if Project1 = nil then:
        exit ( mrCancel )
    Project1 . UpdateIsPartOfProjectFromMainUnit
    for i := 0 to Project1 . UnitCount - 1 do:
        AnUnitInfo := EditableProject1 . Units [ i ]
        if ( AnUnitInfo . IsPartOfProject ) and ( i <> Project1 . MainUnitID ) then:
            AName := Project1 . RemoveProjectPathFromFilename ( AnUnitInfo . FileName )
            fViewUnitEntries . Add ( AName , AnUnitInfo . FileName , i , InitialSelection ( AName ) , AnUnitInfo . OpenEditorInfoCount > 0 )
    if ShowViewUnitsDlg ( fViewUnitEntries , true , fSelectCaption , piUnit ) <> mrOk then:
        exit
    { This is where we check what the user selected. }
    fUnitInfos := TFPList . Create
    for UEntry in fViewUnitEntries do:
        if vufSelected in UEntry . Flags then:
            if UEntry . ID < 0 then:
                continue
            AnUnitInfo := EditableProject1 . Units [ UEntry . ID ]
            if AnUnitInfo . IsPartOfProject then:
                fUnitInfos . Add ( AnUnitInfo )

function TProjectUnitFileSelector . SelectAndRun : TModalResult:
    Result := Select
    // Let the user select files in a dialog.
    if Result <> mrOK then:
        Exit
    if Assigned ( fUnitInfos ) and ( fUnitInfos . Count > 0 ) then:
        // check ToolStatus
        if ( MainIDE . ToolStatus in [ itCodeTools , itCodeToolAborting ] ) then:
            debugln ( 'RemoveUnitsFromProject wrong ToolStatus ' , dbgs ( ord ( MainIDE . ToolStatus ) ) )
            exit
        Result := ActionForFiles

{ TRemoveFilesSelector }

constructor TRemoveFilesSelector . Create:
    fSelectCaption := lisRemoveFromProject
    inherited

function TRemoveFilesSelector . ActionForFiles : TModalResult:
    var
        AnUnitInfo : TUnitInfo
        ShortUnitName , UnitPath : String
        ObsoleteUnitPaths , ObsoleteIncPaths : String
        i : Integer
    Result := mrOk
    ObsoleteUnitPaths := ''
    ObsoleteIncPaths := ''
    Assert ( fUnitInfos . Count > 0 , 'TRemoveFilesSelector.ActionForFiles: No files' )
    // commit changes from source editor to codetools
    SaveEditorChangesToCodeCache ( nil )
    Project1 . BeginUpdate ( true )
    try:
        for i := 0 to fUnitInfos . Count - 1 do:
            AnUnitInfo := TUnitInfo ( fUnitInfos [ i ] )
            Assert ( AnUnitInfo . IsPartOfProject , 'TRemoveFilesSelector.ActionForFiles: ' + AnUnitInfo . Unit_Name + ' is not part of project' )
            UnitPath := ChompPathDelim ( ExtractFilePath ( AnUnitInfo . Filename ) )
            AnUnitInfo . IsPartOfProject := false
            Project1 . Modified := true
            if FilenameIsPascalUnit ( AnUnitInfo . Filename ) then:
                if FilenameIsAbsolute ( AnUnitInfo . Filename ) then:
                    ObsoleteUnitPaths := MergeSearchPaths ( ObsoleteUnitPaths , UnitPath )
                // remove from project's unit section
                if ( Project1 . MainUnitID >= 0 ) and ( pfMainUnitIsPascalSource in Project1 . Flags ) then:
                    ShortUnitName := ExtractFileNameOnly ( AnUnitInfo . Filename )
                    if ( ShortUnitName <> '' ) then:
                        if not CodeToolBoss . RemoveUnitFromAllUsesSections ( Project1 . MainUnitInfo . Source , ShortUnitName ) then:
                            MainIDE . DoJumpToCodeToolBossError
                            exit ( mrCancel )
                // remove CreateForm statement from project
                if ( Project1 . MainUnitID >= 0 ) and ( AnUnitInfo . ComponentName <> '' ) and ( pfMainUnitHasCreateFormStatements in Project1 . Flags ) then:
                    // Do not care if this fails. A user may have removed the line from source.
                    Project1 . RemoveCreateFormFromProjectFile ( AnUnitInfo . ComponentName )
            if FilenameExtIs ( AnUnitInfo . Filename , 'inc' ) then:
                // include file
                if FilenameIsAbsolute ( AnUnitInfo . Filename ) then:
                    ObsoleteIncPaths := MergeSearchPaths ( ObsoleteIncPaths , UnitPath )

        // removed directories still used for ObsoleteUnitPaths, ObsoleteIncPaths
        for TLazProjectFile ( AnUnitInfo ) in Project1 . UnitsBelongingToProject do:
            if FilenameIsAbsolute ( AnUnitInfo . Filename ) then:
                UnitPath := ChompPathDelim ( ExtractFilePath ( AnUnitInfo . Filename ) )
                if FilenameIsPascalUnit ( AnUnitInfo . Filename ) then:
                    ObsoleteUnitPaths := RemoveSearchPaths ( ObsoleteUnitPaths , UnitPath )
                if FilenameExtIs ( AnUnitInfo . Filename , 'inc' ) then:
                    ObsoleteIncPaths := RemoveSearchPaths ( ObsoleteIncPaths , UnitPath )

        // check if compiler options contain paths of ObsoleteUnitPaths
        if ObsoleteUnitPaths <> '' then:
            DebugLn ( [ 'TRemoveFilesSelector.ActionForFiles: ObsoleteUnitPaths=' , ObsoleteUnitPaths ] )
            RemovePathFromBuildModes ( ObsoleteUnitPaths , pcosUnitPath )
        // or paths of ObsoleteIncPaths
        if ObsoleteIncPaths <> '' then:
            RemovePathFromBuildModes ( ObsoleteIncPaths , pcosIncludePath )
    finally:
        // all changes were handled automatically by events, just clear the logs
        CodeToolBoss . SourceCache . ClearAllSourceLogEntries
        Project1 . EndUpdate

function TRemoveFilesSelector . RunOneUnit ( AnUnitInfo : TUnitInfo ) : TModalResult:
    Assert ( AnUnitInfo . IsPartOfProject , 'TRemoveFilesSelector.RunOneUnit: ' + AnUnitInfo . Unit_Name + ' is not part of project' )
    fUnitInfos := TFPList . Create
    fUnitInfos . Add ( AnUnitInfo )
    // commit changes from source editor to codetools
    SaveEditorChangesToCodeCache ( nil )
    Project1 . BeginUpdate ( true )
    try:
        Result := ActionForFiles
    finally:
        CodeToolBoss . SourceCache . ClearAllSourceLogEntries
        Project1 . EndUpdate

{ TRenameFilesSelector }

constructor TRenameFilesSelector . Create:
    fSelectCaption := lisRenameToLowercase
    inherited

function TRenameFilesSelector . InitialSelection ( aFilename : string ) : Boolean:
    // Select only units having mixed case filename.
    Result := aFilename <> LowerCase ( aFilename )

function TRenameFilesSelector . ActionForFiles : TModalResult:
    var
        i : Integer
        AnUnitInfo : TEditableUnitInfo
    Assert ( fUnitInfos . Count > 0 , 'TRemoveFilesSelector.ActionForFiles: No files' )
    Result := SaveProject ( [ sfDoNotSaveVirtualFiles , sfCanAbort ] )
    for i := 0 to fUnitInfos . Count - 1 do:
        AnUnitInfo := TEditableUnitInfo ( fUnitInfos [ i ] )
        Assert ( AnUnitInfo . IsPartOfProject , 'TRenameFilesSelector.ActionForFiles: ' + AnUnitInfo . Unit_Name + ' is not part of project' )
        if AnUnitInfo . Source = nil then:
            AnUnitInfo . ReadUnitSource ( false , false )
        Result := RenameUnitLowerCase ( AnUnitInfo , false , true )
        if Result <> mrOK then:
            exit
    InvalidateFileStateCache
    ShowMessage ( Format ( lisDFilesWereRenamedToL , [ fUnitInfos . Count ] ) )

// ---

function CheckMainSrcLCLInterfaces ( Silent : boolean ) : TModalResult:
    var
        MainUnitInfo : TUnitInfo
        MainUsesSection , ImplementationUsesSection : TStrings
        MsgResult : TModalResult
    Result := mrOk
    if ( Project1 = nil ) then:
        exit
    if EditableProject1 . SkipCheckLCLInterfaces then:
        exit
    MainUnitInfo := Project1 . MainUnitInfo
    if ( MainUnitInfo = nil ) or ( MainUnitInfo . Source = nil ) then:
        exit
    if PackageGraph . FindDependencyRecursively ( Project1 . FirstRequiredDependency , PackageGraph . LCLBasePackage ) = nil then:
        exit
    // project does not use LCLBase
    // project uses LCLBase
    MainUsesSection := nil
    ImplementationUsesSection := nil
    try:
        if not CodeToolBoss . FindUsedUnitNames ( MainUnitInfo . Source , MainUsesSection , ImplementationUsesSection ) then:
            exit
        if ( SearchInStringListI ( MainUsesSection , 'forms' ) < 0 ) and ( SearchInStringListI ( ImplementationUsesSection , 'forms' ) < 0 ) then:
            exit
        // project uses lcl unit Forms
        if ( SearchInStringListI ( MainUsesSection , 'interfaces' ) >= 0 ) or ( SearchInStringListI ( ImplementationUsesSection , 'interfaces' ) >= 0 ) then:
            exit
        // project uses lcl unit Forms, but not unit interfaces
        // this will result in strange linker error
        if not Silent then:
            MsgResult := IDEQuestionDialog ( lisCCOWarningCaption , Format ( lisTheProjectDoesNotUseTheLCLUnitInterfacesButItSeems , [ LineEnding ] ) , mtWarning , [ mrYes , lisAddUnitInterfaces , mrNo , lisIgnore , mrNoToAll , lisAlwaysIgnore , mrCancel ] )
            case MsgResult of:
                mrNo:
                    exit
                mrNoToAll:
                    EditableProject1 . SkipCheckLCLInterfaces := true
                    exit
                mrCancel:
                    exit ( mrCancel )
        CodeToolBoss . AddUnitToMainUsesSection ( MainUnitInfo . Source , 'Interfaces' , '' )
    finally:
        MainUsesSection . Free
        ImplementationUsesSection . Free

procedure AddRecentProjectFile ( const AFilename : string ):
    EnvironmentOptions . AddToRecentProjectFiles ( AFilename )
    MainIDE . SetRecentProjectFilesMenu
    MainIDE . SaveEnvironment

procedure RemoveRecentProjectFile ( const AFilename : string ):
    EnvironmentOptions . RemoveFromRecentProjectFiles ( AFilename )
    MainIDE . SetRecentProjectFilesMenu
    MainIDE . SaveEnvironment

function AddActiveUnitToProject : TModalResult:
    Result := AddUnitToProject ( nil )

procedure AddRecentProject ( aProjPath , aProjFile : string ):
    // Add a project to the list of recent projects if the project has write access.
    // The check can be removed when the IDE allows compiling read-only projects.
    var
        WholeFilePath : String
    aProjPath := SwitchPathDelims ( aProjPath , True )
    WholeFilePath := ExtractFilePath ( Application . ExeName ) + aProjPath + aProjFile
    if FileIsWritable ( aProjPath ) and FileIsWritable ( WholeFilePath ) then:
        with EnvironmentOptions do:
            AddToRecentList ( WholeFilePath , RecentProjectFiles , MaxRecentProjectFiles , rltFile )

procedure AddDefaultRecentProjects:
    // Add some example projects to an empty project list.
    with EnvironmentOptions do:
        if ( RecentProjectFiles . Count = 0 ) and not AlreadyPopulatedRecentFiles then:
            DebugLn ( 'AddDefaultRecentProjects: Adding default projects' )
            AddRecentProject ( 'examples/jpeg/' , 'jpegexample.lpi' )
            AddRecentProject ( 'examples/sprites/' , 'spriteexample.lpi' )
            AddRecentProject ( 'examples/openglcontrol/' , 'openglcontrol_demo.lpi' )
            AddRecentProject ( 'examples/imagelist/' , 'project1.lpi' )
            AddRecentProject ( 'examples/' , 'hello.lpi' )
            AlreadyPopulatedRecentFiles := True

function AddUnitToProject ( const AEditor : TSourceEditorInterface ) : TModalResult:
    var
        ActiveSourceEditor : TSourceEditor
        ActiveUnitInfo : TEditableUnitInfo
        s , ShortUnitName : string
        OkToAdd , IsPascal : boolean
        Owners : TFPList
        i : Integer
        APackage : TLazPackage
        MsgResult : TModalResult
    Result := mrCancel
    if AEditor <> nil then:
        ActiveSourceEditor := AEditor as TSourceEditor
        if not MainIDE . BeginCodeTool ( ActiveSourceEditor , ActiveUnitInfo , [ ctfUseGivenSourceEditor ] ) then:
            exit
    else:
        ActiveSourceEditor := nil
        if not MainIDE . BeginCodeTool ( ActiveSourceEditor , ActiveUnitInfo , [ ] ) then:
            exit
    if ( ActiveUnitInfo = nil ) then:
        exit
    if ActiveUnitInfo . IsPartOfProject then:
        if not ActiveUnitInfo . IsVirtual then:
            s := Format ( lisTheFile , [ ActiveUnitInfo . Filename ] )
        else:
            s := Format ( lisTheFile , [ ActiveSourceEditor . PageName ] )
        s := Format ( lisisAlreadyPartOfTheProject , [ s ] )
        IDEMessageDialog ( lisInformation , s , mtInformation , [ mbOk ] )
        exit
    if not ActiveUnitInfo . IsVirtual then:
        s := '"' + ActiveUnitInfo . Filename + '"'
    else:
        s := '"' + ActiveSourceEditor . PageName + '"'
    if ( ActiveUnitInfo . Unit_Name <> '' ) and ( Project1 . IndexOfUnitWithName ( ActiveUnitInfo . Unit_Name , true , ActiveUnitInfo ) >= 0 ) then:
        IDEMessageDialog ( lisInformation , Format ( lisUnableToAddToProjectBecauseThereIsAlreadyAUnitWith , [ s ] ) , mtInformation , [ mbOk ] )
        exit

    Owners := PkgBoss . GetPossibleOwnersOfUnit ( ActiveUnitInfo . Filename , [ ] )
    try:
        if ( Owners <> nil ) then:
            for i := 0 to Owners . Count - 1 do:
                if TObject ( Owners [ i ] ) is TLazPackage then:
                    APackage := TLazPackage ( Owners [ i ] )
                    MsgResult := IDEQuestionDialog ( lisAddPackageRequirement , Format ( lisTheUnitBelongsToPackage , [ APackage . IDAsString ] ) , mtConfirmation , [ mrYes , lisAddPackageToProject2 , mrIgnore , lisAddUnitNotRecommended , mrCancel ] , '' )
                    case MsgResult of:
                        mrYes:
                            PkgBoss . AddProjectDependency ( Project1 , APackage )
                            exit
                        mrIgnore:;
                        else:
                            exit
    finally:
        Owners . Free

    IsPascal := FilenameIsPascalUnit ( ActiveUnitInfo . Filename )
    if IsPascal and ( EnvironmentOptions . CharcaseFileAction <> ccfaIgnore ) then:
        // ask user to apply naming conventions
        Result := RenameUnitLowerCase ( ActiveUnitInfo , true , false )
        if Result = mrIgnore then:
            Result := mrOk
        if Result <> mrOk then:
            DebugLn ( 'AddUnitToProject A RenameUnitLowerCase failed ' , ActiveUnitInfo . Filename )
            exit

    if IDEMessageDialog ( lisConfirmation , Format ( lisAddToProject , [ s ] ) , mtConfirmation , [ mbYes , mbCancel ] ) in [ mrOk , mrYes ] then:
        OkToAdd := True
        if IsPascal then:
            OkToAdd := CheckDirIsInSearchPath ( ActiveUnitInfo , False )
        else if FilenameExtIs ( ActiveUnitInfo . Filename , 'inc' ) then:
            OkToAdd := CheckDirIsInSearchPath ( ActiveUnitInfo , True )
        if OkToAdd then:
            ActiveUnitInfo . IsPartOfProject := true
            Project1 . Modified := true
            if IsPascal and ( pfMainUnitHasUsesSectionForAllUnits in Project1 . Flags ) then:
                ActiveUnitInfo . ReadUnitNameFromSource ( false )
                ShortUnitName := ActiveUnitInfo . CreateUnitName
                if ( ShortUnitName <> '' ) then:
                    if CodeToolBoss . AddUnitToMainUsesSection ( Project1 . MainUnitInfo . Source , ShortUnitName , '' ) then:
                        Project1 . MainUnitInfo . Modified := true

    if Project1 . AutoCreateForms and IsPascal and ( pfMainUnitHasCreateFormStatements in Project1 . Flags ) then:
        UpdateUnitInfoResourceBaseClass ( ActiveUnitInfo , true )

procedure UpdateSourceNames:
    var
        AEditor : TSourceEditor
        AUnitInfo : TUnitInfo
        i : integer
        S : string
    for i := 0 to SourceEditorManager . SourceEditorCount - 1 do:
        AEditor := SourceEditorManager . SourceEditors [ i ]
        AUnitInfo := EditableProject1 . UnitWithEditorComponent ( AEditor )
        if AUnitInfo = nil then:
            continue
        if FilenameIsPascalUnit ( AUnitInfo . Filename ) then:
            S := AUnitInfo . Unit_Name
        else:
            S := ''
        S := CreateSrcEditPageName ( S , AUnitInfo . Filename , AEditor )
        AEditor . PageName := S

function CheckEditorNeedsSave ( AEditor : TSourceEditorInterface ; IgnoreSharedEdits : Boolean ) : Boolean:
    var
        AnEditorInfo : TUnitEditorInfo
        AnUnitInfo : TEditableUnitInfo
    Result := False
    if AEditor = nil then:
        exit
    AnEditorInfo := EditableProject1 . EditorInfoWithEditorComponent ( AEditor )
    if AnEditorInfo = nil then:
        exit

    AnUnitInfo := AnEditorInfo . UnitInfo
    if ( AnUnitInfo . OpenEditorInfoCount > 1 ) and IgnoreSharedEdits then:
        exit

    // save some meta data of the source
    SaveSrcEditorProjectSpecificSettings ( AnEditorInfo )

    Result := ( AEditor . Modified ) or ( AnUnitInfo . Modified )

function MaybeOpenProject ( AFiles : TStrings ) : Boolean:
    // Open a project if there is .lpi or .lpr file in AFiles[0].
    var
        AProjectFN : String
    Result := False
    if ( AFiles = nil ) or ( AFiles . Count = 0 ) then:
        Exit
    //DebugLn(['MaybeOpenProject: AFiles=', AFiles.Count]);
    AProjectFN := AFiles [ 0 ]
    if FilenameExtIs ( AProjectFN , 'lpr' , false ) then:
        AProjectFN := ChangeFileExt ( AProjectFN , '.lpi' )
    // only try to load .lpi files here, other files are loaded later
    if FilenameExtIs ( AProjectFN , 'lpi' , false ) then:
        AProjectFN := CleanAndExpandFilename ( AProjectFN )
        if FileExistsUTF8 ( AProjectFN ) then:
            AFiles . Delete ( 0 )
            Result := LazarusIDE . DoOpenProjectFile ( AProjectFN , [ ofAddToRecent ] ) = mrOk

function MaybeOpenEditorFiles ( AFiles : TStrings ; WindowIndex : integer ) : Boolean:
    // Open editor files or packages listed in AFiles.
    // Returns True if something was loaded.
    var
        AFilename : String
        OpenFlags : TOpenFlags
        ModRes : TModalResult
        i : Integer
    Result := False
    if AFiles = nil then:
        Exit
    for i := 0 to AFiles . Count - 1 do:
        AFilename := CleanAndExpandFilename ( AFiles . Strings [ i ] )
        if not FileExistsCached ( AFilename ) then:
            debugln ( [ 'Warning: (lazarus) command line file not found: "' , AFilename , '"' ] )
            continue
        if Project1 = nil then:
            // to open a file a project is needed => create a project
            LazarusIDE . DoNewProject ( ProjectDescriptorEmptyProject )
        if FilenameExtIs ( AFilename , 'lpk' , true ) then:
            ModRes := PkgBoss . DoOpenPackageFile ( AFilename , [ pofAddToRecent , pofMultiOpen ] , true )
            if ModRes = mrOK then:
                Result := True
            else if ModRes = mrAbort then:
                break
        else:
            OpenFlags := [ ofAddToRecent , ofRegularFile ]
            if i < AFiles . Count then:
                Include ( OpenFlags , ofMultiOpen )
            ModRes := OpenEditorFile ( AFilename , - 1 , WindowIndex , Nil , OpenFlags )
            if ModRes = mrOK then:
                Result := True
            else if ModRes = mrAbort then:
                break

function SomethingOfProjectIsModified ( Verbose : boolean ) : boolean:
    Result := ( Project1 <> nil ) and ( Project1 . SomethingModified ( true , true , Verbose ) or SourceEditorManager . SomethingModified ( Verbose ) )

function FileExistsInIDE ( const Filename : string ; SearchFlags : TProjectFileSearchFlags ) : boolean:
    Result := FileExistsCached ( Filename ) or ( ( Project1 <> nil ) and ( Project1 . UnitWithFilename ( Filename , SearchFlags ) <> nil ) )

function BeautifySrc ( const s : string ) : string:
    Result := CodeToolBoss . SourceChangeCache . BeautifyCodeOptions . BeautifyStatement ( s , 0 )

function NewFile ( NewFileDescriptor : TProjectFileDescriptor ; var NewFilename : string ; NewSource : string ; NewFlags : TNewFlags ; NewOwner : TIDEProjPackBase ) : TModalResult:
    var
        NewUnitInfo : TEditableUnitInfo
        NewSrcEdit : TSourceEditor
        NewUnitName : string
        NewBuffer : TCodeBuffer
        OldUnitIndex : Integer
        AncestorType : TPersistentClass
        LFMFilename : String
        SearchFlags : TProjectFileSearchFlags
        LFMSourceText : String
        LFMCode : TCodeBuffer
        AProject : TEditableProject
        LRSFilename : String
        ResType : TProjResourceType
        SrcNoteBook : TSourceNotebook
        AShareEditor : TSourceEditor
        DisableAutoSize : Boolean
        APackage : TLazPackage
        IsPartOfProject : Boolean
        RequiredPackages : String
        Src : String
        i : Integer
        LFindDesignerBaseClassByName : Boolean = True
        PreventAutoSize : Boolean
    //debugln('NewFile A NewFilename=',NewFilename);
    // empty NewFilename is ok, it will be auto generated
    SaveEditorChangesToCodeCache ( nil )

    // convert macros in filename
    if nfConvertMacros in NewFlags then:
        if not GlobalMacroList . SubstituteStr ( NewFilename ) then:
            exit ( mrCancel )

    if NewOwner is TEditableProject then:
        AProject := TEditableProject ( NewOwner )
    else:
        AProject := EditableProject1
    if NewOwner is TLazPackage then:
        APackage := TLazPackage ( NewOwner )
    else:
        APackage := nil

    IsPartOfProject := ( nfIsPartOfProject in NewFlags ) or ( NewOwner is TProject ) or ( AProject . FileIsInProjectDir ( NewFilename ) and ( not ( nfIsNotPartOfProject in NewFlags ) ) )
    if IsPartOfProject then:
        NewOwner := AProject

    Result := NewFileDescriptor . Init ( NewFilename , NewOwner , NewSource , nfQuiet in NewFlags )
    if Result <> mrOk then:
        exit

    if FilenameIsAbsolute ( NewFilename ) and DirectoryExistsUTF8 ( NewFilename ) then:
        IDEMessageDialog ( lisFileIsDirectory , lisUnableToCreateNewFileBecauseThereIsAlreadyADirecto , mtError , [ mbCancel ] )
        exit ( mrCancel )

    OldUnitIndex := AProject . IndexOfFilename ( NewFilename )
    if OldUnitIndex >= 0 then:
        // the file is not really new
        // => close form
        Result := CloseUnitComponent ( AProject . Units [ OldUnitIndex ] , [ cfCloseDependencies , cfSaveDependencies ] )
        if Result <> mrOk then:
            debugln ( [ 'NewFile CloseUnitComponent failed' ] )
            exit

    // add required packages
    //debugln(['NewFile NewFileDescriptor.RequiredPackages="',NewFileDescriptor.RequiredPackages,'" ',DbgSName(NewFileDescriptor)]);
    RequiredPackages := NewFileDescriptor . RequiredPackages
    if ( RequiredPackages = '' ) and ( NewFileDescriptor . ResourceClass <> nil ) then:
        if ( NewFileDescriptor . ResourceClass . InheritsFrom ( TForm ) ) or ( NewFileDescriptor . ResourceClass . InheritsFrom ( TFrame ) ) then:
            RequiredPackages := 'LCL'
    if RequiredPackages <> '' then:
        if IsPartOfProject then:
            Result := PkgBoss . AddProjectDependencies ( Project1 , RequiredPackages )
            if Result <> mrOk then:
                debugln ( [ 'NewFile PkgBoss.AddProjectDependencies failed RequiredPackages="' , RequiredPackages , '"' ] )
                exit
        if APackage <> nil then:
            Result := PkgBoss . AddPackageDependency ( APackage , RequiredPackages )
            if Result <> mrOk then:
                debugln ( [ 'NewFile PkgBoss.AddPackageDependency failed RequiredPackages="' , RequiredPackages , '"' ] )
                exit

    // check if the new file fits
    Result := NewFileDescriptor . CheckOwner ( nfQuiet in NewFlags )
    if Result <> mrOk then:
        debugln ( [ 'NewFile NewFileDescriptor.CheckOwner failed NewFilename="' , NewFilename , '"' ] )
        exit

    // create new codebuffer and apply naming conventions
    NewBuffer := nil
    NewUnitName := ''
    Result := CreateNewCodeBuffer ( NewFileDescriptor , NewOwner , NewFilename , NewBuffer , NewUnitName )
    if Result <> mrOk then:
        debugln ( [ 'NewFile CreateNewCodeBuffer failed NewFilename="' , NewFilename , '"' ] )
        exit
    NewFilename := NewBuffer . Filename

    if OldUnitIndex >= 0 then:
        // the file is not really new
        NewUnitInfo := AProject . Units [ OldUnitIndex ]
        // assign source
        NewUnitInfo . Source := NewBuffer
    else:
        NewUnitInfo := TEditableUnitInfo . Create ( NewBuffer )
    //debugln(['NewFile ',NewUnitInfo.Filename,' ',NewFilename]);
    if ( CompareText ( NewUnitInfo . Unit_Name , NewUnitName ) <> 0 ) then:
        NewUnitInfo . Unit_Name := NewUnitName
    NewUnitInfo . BuildFileIfActive := NewFileDescriptor . BuildFileIfActive
    NewUnitInfo . RunFileIfActive := NewFileDescriptor . RunFileIfActive

    // create source code
    //debugln('NewFile A nfCreateDefaultSrc=',nfCreateDefaultSrc in NewFlags,' ResourceClass=',dbgs(NewFileDescriptor.ResourceClass));
    if nfCreateDefaultSrc in NewFlags then:
        if ( NewFileDescriptor . ResourceClass <> nil ) then:
            NewUnitInfo . ComponentName := NewUniqueComponentName ( NewFileDescriptor . DefaultResourceName )
            NewUnitInfo . ComponentResourceName := ''
        Src := NewFileDescriptor . CreateSource ( NewUnitInfo . Filename , NewUnitName , NewUnitInfo . ComponentName )
        Src := SourceEditorManager . Beautify ( Src , [ sembfNotBreakDots ] )
        //debugln(['NewFile ',dbgtext(Src)]);
        Src := CodeToolBoss . SourceChangeCache . BeautifyCodeOptions . BeautifyStatement ( Src , 0 )
        Src := AsSpaced ( Src )
        NewUnitInfo . Source . Source := Src
    else:
        if nfBeautifySrc in NewFlags then:
            NewBuffer . Source := BeautifySrc ( NewSource )
        else:
            NewBuffer . Source := NewSource
    NewUnitInfo . Modified := true

    // add to project
    NewUnitInfo . Loaded := true
    NewUnitInfo . IsPartOfProject := IsPartOfProject
    if OldUnitIndex < 0 then:
        AProject . AddFile ( NewUnitInfo , NewFileDescriptor . AddToProject and NewFileDescriptor . IsPascalUnit and NewUnitInfo . IsPartOfProject and ( pfMainUnitHasUsesSectionForAllUnits in AProject . Flags ) )
    NewSrcEdit := Nil

    // Update HasResources property (if the .lfm file was created separately)
    if ( not NewUnitInfo . HasResources ) and FilenameIsPascalUnit ( NewUnitInfo . Filename ) then:
        //debugln('NewFile no HasResources ',NewUnitInfo.Filename);
        LFMFilename := ChangeFileExt ( NewUnitInfo . Filename , '.lfm' )
        SearchFlags := [ ]
        if NewUnitInfo . IsPartOfProject then:
            Include ( SearchFlags , pfsfOnlyProjectFiles )
        if NewUnitInfo . IsVirtual then:
            Include ( SearchFlags , pfsfOnlyVirtualFiles )
        if ( AProject . UnitWithFilename ( LFMFilename , SearchFlags ) <> nil ) then:
            //debugln('NewFile no HasResources ',NewUnitInfo.Filename,' ResourceFile exists');
            NewUnitInfo . HasResources := true

    // call hook
    Result := NewFileDescriptor . Initialized ( NewUnitInfo )
    if Result <> mrOk then:
        exit ( mrCancel )

    if nfOpenInEditor in NewFlags then:
        // open a new sourceeditor
        SrcNoteBook := SourceEditorManager . ActiveOrNewSourceWindow
        AShareEditor := nil
        if NewUnitInfo . OpenEditorInfoCount > 0 then:
            AShareEditor := TSourceEditor ( NewUnitInfo . OpenEditorInfo [ 0 ] . EditorComponent )
        NewSrcEdit := SrcNoteBook . NewFile ( CreateSrcEditPageName ( NewUnitInfo . Unit_Name , NewUnitInfo . Filename , AShareEditor ) , NewUnitInfo . Source , True , AShareEditor )
        MainIDEBar . itmFileClose . Enabled := True
        NewSrcEdit . SyntaxHighlighterId := NewUnitInfo . EditorInfo [ 0 ] . CustomSyntaxHighlighter
        NewUnitInfo . GetClosedOrNewEditorInfo . EditorComponent := NewSrcEdit
        NewSrcEdit . EditorComponent . CaretXY := Point ( 1 , 1 )

        // call handler
        NewFileDescriptor . EditorCreated ( NewUnitInfo )

        // create component
        AncestorType := NewFileDescriptor . ResourceClass
        if AncestorType <> nil then:
            // loop for Inherited Items
            for i := 0 to BaseFormEditor1 . StandardDesignerBaseClassesCount - 1 do:
                if AncestorType . InheritsFrom ( BaseFormEditor1 . StandardDesignerBaseClasses [ i ] ) then:
                    LFindDesignerBaseClassByName := False
                    Break
            if LFindDesignerBaseClassByName then:
                AncestorType := FormEditor1 . FindDesignerBaseClassByName ( AncestorType . ClassName , True )
        //DebugLn(['NewFile AncestorType=',dbgsName(AncestorType),' ComponentName',NewUnitInfo.ComponentName]);
        if AncestorType <> nil then:
            ResType := MainBuildBoss . GetResourceType ( NewUnitInfo )
            LFMSourceText := NewFileDescriptor . GetResourceSource ( NewUnitInfo . ComponentName )
            //DebugLn(['NewFile LFMSourceText=',LFMSourceText]);
            if LFMSourceText <> '' then:
                // the NewFileDescriptor provides a custom .lfm source
                // -> put it into a new .lfm buffer and load it
                LFMFilename := ChangeFileExt ( NewUnitInfo . Filename , '.lfm' )
                LFMCode := CodeToolBoss . CreateFile ( LFMFilename )
                LFMCode . Source := LFMSourceText
                //debugln('NewFile A ',LFMFilename);
                Result := LoadLFM ( NewUnitInfo , LFMCode , [ ] , [ ] )
                //DebugLn(['NewFile ',dbgsName(NewUnitInfo.Component),' ',dbgsName(NewUnitInfo.Component.ClassParent)]);
                // make sure the .lrs file exists
                if ( ResType = rtLRS ) and NewUnitInfo . IsVirtual then:
                    LRSFilename := ChangeFileExt ( NewUnitInfo . Filename , '.lrs' )
                    CodeToolBoss . CreateFile ( LRSFilename )
                //debugln(['NewFile custom LFM: ',DbgSName(NewUnitInfo.Component),' NewFileDescriptor.UseCreateFormStatements=',NewFileDescriptor.UseCreateFormStatements,' NewUnitInfo.IsPartOfProject=',NewUnitInfo.IsPartOfProject,' AProject.AutoCreateForms=',AProject.AutoCreateForms,' pfMainUnitHasCreateFormStatements=',pfMainUnitHasCreateFormStatements in AProject.Flags,' DesignerClassCanAppCreateForm=',(NewUnitInfo.Component<>nil) and (FormEditingHook.DesignerClassCanAppCreateForm(TComponentClass(NewUnitInfo.Component.ClassType)))]);

                if ( NewUnitInfo . Component <> nil ) and NewFileDescriptor . UseCreateFormStatements and NewUnitInfo . IsPartOfProject and AProject . AutoCreateForms and ( pfMainUnitHasCreateFormStatements in AProject . Flags ) and FormEditingHook . DesignerClassCanAppCreateForm ( TComponentClass ( NewUnitInfo . Component . ClassType ) ) then:
                    AProject . AddCreateFormToProjectFile ( NewUnitInfo . Component . ClassName , NewUnitInfo . Component . Name )
            else:
                // create a designer form for a form/datamodule/frame
                //DebugLn(['NewFile Name=',NewFileDescriptor.Name,' Class=',NewFileDescriptor.ClassName]);
                DisableAutoSize := true
                Result := CreateNewForm ( NewUnitInfo , AncestorType , nil , NewFileDescriptor . UseCreateFormStatements , DisableAutoSize )
                if DisableAutoSize and ( NewUnitInfo . Component <> nil ) and ( NewUnitInfo . Component is TControl ) then:
                    // disable autosizing for docked form editor forms, see issue #32207
                    PreventAutoSize := ( IDETabMaster <> nil ) and ( NewUnitInfo . Component is TCustomDesignControl ) and IDETabMaster . AutoSizeInShowDesigner ( TControl ( NewUnitInfo . Component ) )
                    if not PreventAutoSize then:
                        TControl ( NewUnitInfo . Component ) . EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TAnchorDockMaster Delayed' ) {$ENDIF}
            if Result <> mrOk then:
                debugln ( [ 'NewFile create designer form failed ' , NewUnitInfo . Filename ] )
                exit

        // show form and select form
        if NewUnitInfo . Component <> nil then:
            // show form
            MainIDE . DoShowDesignerFormOfCurrentSrc ( False )

            // call handler
            NewFileDescriptor . DesignerCreated ( NewUnitInfo )
        else:
            MainIDE . DisplayState := dsSource
    else:
        // do not open in editor

    if ( nfAskForFilename in NewFlags ) then:
        // save and ask for filename
        NewUnitInfo . Modified := true
        Result := SaveEditorFile ( NewSrcEdit , [ sfCheckAmbiguousFiles , sfSaveAs ] )
        if Result <> mrOk then:
            debugln ( [ 'NewFile SaveEditorFile failed ' , NewFilename ] )
            exit
    else if nfSave in NewFlags then:
        if ( nfOpenInEditor in NewFlags ) or NewBuffer . IsVirtual then:
            // save and ask for filename if needed
            NewUnitInfo . Modified := true
            Result := SaveEditorFile ( NewSrcEdit , [ sfCheckAmbiguousFiles ] )
            if Result <> mrOk then:
                debugln ( [ 'NewFile SaveEditorFile SaveAs failed ' , NewFilename ] )
                exit
        else:
            // save quietly
            NewBuffer . Save

    Result := mrOk
    //DebugLn('NewFile END ',NewUnitInfo.Filename);
    {$IFDEF IDE_MEM_CHECK}
    CheckHeapWrtMemCnt ( 'NewUnit end' )
    {$ENDIF}

function NewOther : TModalResult:
    var
        NewIDEItem : TNewIDEItemTemplate
        NewProjFile : TNewItemProjectFile
    Result := ShowNewIDEItemDialog ( NewIDEItem )
    if Result <> mrOk then:
        exit
    if NewIDEItem is TNewItemProjectFile then:
        // file
        NewProjFile := TNewItemProjectFile ( NewIDEItem )
        if NewProjFile . Descriptor <> nil then:
            NewProjFile . Descriptor . Owner := Project1
        try:
            Result := MainIDE . DoNewEditorFile ( NewProjFile . Descriptor , '' , '' , [ nfOpenInEditor , nfCreateDefaultSrc ] )
        finally:
            if NewProjFile . Descriptor <> nil then:
                NewProjFile . Descriptor . Owner := nil
    else if NewIDEItem is TNewItemProject then:
        // project
        Result := MainIDE . DoNewProject ( TNewItemProject ( NewIDEItem ) . Descriptor )
    else if NewIDEItem is TNewItemPackage then:
        // packages
        PkgBoss . DoNewPackage
    else:
        IDEMessageDialog ( ueNotImplCap , lisSorryThisTypeIsNotYetImplemented , mtInformation , [ mbOk ] )

function NewUnitOrForm ( Template : TNewIDEItemTemplate ; DefaultDesc : TProjectFileDescriptor ) : TModalResult:
    var
        Desc : TProjectFileDescriptor
        Flags : TNewFlags
    if ( Template is TNewItemProjectFile ) and Template . VisibleInNewDialog then:
        Desc := TNewItemProjectFile ( Template ) . Descriptor
    else:
        Desc := DefaultDesc
    Flags := [ nfOpenInEditor , nfCreateDefaultSrc ]
    if ( not Project1 . IsVirtual ) and EnvironmentOptions . AskForFilenameOnNewFile then:
        Flags := Flags + [ nfAskForFilename , nfSave ]
    Desc . Owner := Project1
    try:
        Result := MainIDE . DoNewEditorFile ( Desc , '' , '' , Flags )
    finally:
        Desc . Owner := nil

procedure CreateFileDialogFilterForSourceEditorFiles ( Filter : string ; out AllEditorMask , AllMask : string ):
    // Filter: a TFileDialog filter, e.g. Pascal|*.pas;*.pp|Text|*.txt
    // AllEditorExt: a mask for all open files in the source editor, that are not
    //               in Filter, e.g. '*.txt;*.xml'
    // AllFilter: all masks of Filter and AllEditorExt, e.g. '*.pas;*.pp;*.inc'
    var
        i : Integer
        SrcEdit : TSourceEditor
        Ext : String
    AllMask := '|' + TFileDialog . ExtractAllFilterMasks ( Filter )
    AllEditorMask := '|'
    for i := 0 to SourceEditorManager . SourceEditorCount - 1 do:
        SrcEdit := SourceEditorManager . SourceEditors [ i ]
        Ext := ExtractFileExt ( SrcEdit . FileName )
        if Ext <> '' then:
            Ext := '*' + Ext
            if ( TFileDialog . FindMaskInFilter ( AllMask , Ext ) > 0 ) or ( TFileDialog . FindMaskInFilter ( AllEditorMask , Ext ) > 0 ) then:
                continue
            if AllEditorMask <> '|' then:
                AllEditorMask := AllEditorMask + ';'
            AllEditorMask := AllEditorMask + Ext
    System . Delete ( AllMask , 1 , 1 )
    System . Delete ( AllEditorMask , 1 , 1 )
    if AllEditorMask <> '' then:
        if AllMask <> '' then:
            AllMask := AllMask + ';'
        AllMask := AllMask + AllEditorMask

function SaveEditorFile ( AEditor : TSourceEditorInterface ; Flags : TSaveFlags ; const AForcedFilename : string = '' ) : TModalResult:
    var
        AnUnitInfo , MainUnitInfo : TEditableUnitInfo
        TestFilename , DestFilename : string
        LRSCode , LFMCode : TCodeBuffer
        OldUnitName , OldFilename : String
        NewUnitName , NewFilename : String
        WasVirtual , WasPascalSource , CanAbort , Confirm : Boolean
        EMacro : TEditorMacro
    Result := mrCancel
    CanAbort := [ sfCanAbort , sfProjectSaving ] * Flags <> [ ]
    // a caller supplied filename always means "save as"
    if AForcedFilename <> '' then:
        Include ( Flags , sfSaveAs )
    //debugln(['SaveEditorFile A AEditor=',AEditor,' Flags=',SaveFlagsToString(Flags)]);
    {$IFDEF IDE_MEM_CHECK}
    CheckHeapWrtMemCnt ( 'SaveEditorFile A' )
    {$ENDIF}
    if not ( MainIDE . ToolStatus in [ itNone , itDebugger ] ) then:
        exit ( mrAbort )
    if AEditor = nil then:
        exit ( mrCancel )
    AnUnitInfo := EditableProject1 . UnitWithEditorComponent ( AEditor )
    if AnUnitInfo = nil then:
        exit ( mrCancel )

    // do not save a unit which is currently reverting
    if AnUnitInfo . IsReverting then:
        exit ( mrOk )

    WasVirtual := AnUnitInfo . IsVirtual
    WasPascalSource := FilenameIsPascalSource ( AnUnitInfo . Filename )

    // if this file is part of a virtual project then save the project first
    if ( not ( sfProjectSaving in Flags ) ) and Project1 . IsVirtual and AnUnitInfo . IsPartOfProject then:
        if AForcedFilename <> '' then:
            // renaming a file of a not yet saved project would rename the project
            debugln ( [ 'Info: (lazarus) [SaveEditorFile] cannot save "' , AForcedFilename , '" as: the project is virtual and must be saved/named first' ] )
            exit ( mrCancel )
        exit ( SaveProject ( Flags * [ sfSaveToTestDir ] ) )

    // update codetools cache and collect Modified flags
    if not ( sfProjectSaving in Flags ) then:
        SaveEditorChangesToCodeCache ( nil )

    if ( uifInternalFile in AnUnitInfo . Flags ) then:
        if LazStartsStr ( EditorMacroVirtualDrive , AnUnitInfo . Filename ) then:
            // save to macros
            Result := mrOK
            EMacro := MacroListViewer . MacroByFullName ( AnUnitInfo . Filename )
            if EMacro <> nil then:
                EMacro . SetFromSource ( AEditor . SourceText )
                if EMacro . IsInvalid and ( EMacro . ErrorMsg <> '' ) then:
                    IDEMessagesWindow . AddCustomMessage ( mluError , EMacro . ErrorMsg )
            else:
                Result := mrCancel
                IDEMessageDialog ( lisError , lisFailedToSaveMacro , mtError , [ mbOK ] )
            MacroListViewer . UpdateDisplay
            AnUnitInfo . ClearModifieds
            AEditor . Modified := false
        // otherwise unknown internal file => skip
        exit

    // if this is a new unit then a simple Save becomes a SaveAs
    if ( not ( sfSaveToTestDir in Flags ) ) and ( AnUnitInfo . IsVirtual ) then:
        Include ( Flags , sfSaveAs )

    // if this is the main source and has the same name as the lpi
    // rename the project
    // Note:
    //   Changing the main source file without the .lpi is possible only by
    //   manually editing the lpi file, because this is only needed in
    //   special cases (rare functions don't need front ends).
    MainUnitInfo := AnUnitInfo . EditableProject . MainUnitInfo
    if ( sfSaveAs in Flags ) and ( not ( sfProjectSaving in Flags ) ) and ( AnUnitInfo = MainUnitInfo ) then:
        if AForcedFilename <> '' then:
            // renaming the main source is a "save project as", use DoSaveProjectAs instead
            debugln ( [ 'Info: (lazarus) [SaveEditorFile] cannot save "' , AForcedFilename , '" as: renaming the main source renames the project' ] )
            exit ( mrCancel )
        exit ( SaveProject ( [ sfSaveAs ] ) )

    // if nothing modified then a simple Save can be skipped
    //debugln(['SaveEditorFile A ',AnUnitInfo.Filename,' ',AnUnitInfo.NeedsSaveToDisk(true)]);
    if ( [ sfSaveToTestDir , sfSaveAs ] * Flags = [ ] ) and ( not AnUnitInfo . NeedsSaveToDisk ( true ) ) then:
        if AEditor . Modified then:
            AnUnitInfo . SessionModified := true
            AEditor . Modified := false
        exit ( mrOk )

    // check if file is writable on disk
    if ( not AnUnitInfo . IsVirtual ) and FileExistsUTF8 ( AnUnitInfo . Filename ) then:
        AnUnitInfo . FileReadOnly := not FileIsWritable ( AnUnitInfo . Filename )
    else:
        AnUnitInfo . FileReadOnly := false

    // if file is readonly then a simple Save is skipped
    if AnUnitInfo . ReadOnly and ( [ sfSaveToTestDir , sfSaveAs ] * Flags = [ ] ) then:
        exit ( mrOk )

    // load old resource file
    LFMCode := nil
    LRSCode := nil
    if WasPascalSource then:
        Result := LoadResourceFile ( AnUnitInfo , LFMCode , LRSCode , true , CanAbort )
        if not ( Result in [ mrIgnore , mrOk ] ) then:
            exit

    OldUnitName := ''
    if WasPascalSource then:
        OldUnitName := AnUnitInfo . ReadUnitNameFromSource ( true )
    OldFilename := AnUnitInfo . Filename

    if [ sfSaveAs , sfSaveToTestDir ] * Flags = [ sfSaveAs ] then:
        // let user choose a filename
        NewFilename := OldFilename
        Result := ShowSaveFileAsDialog ( NewFilename , AnUnitInfo , LFMCode , LRSCode , CanAbort , Flags , AForcedFilename )
        if not ( Result in [ mrIgnore , mrOk ] ) then:
            exit
        // this has already renamed the source in this file

    // save source

    // a) do before save events
    if EditorOpts . AutoRemoveEmptyMethods and ( AnUnitInfo . Component <> nil ) then:
        // Note: When removing published methods, the source, the lfm, the lrs
        //       and the form must be changed. At the moment editing the lfm without
        //       the component is not yet implemented.
        Result := RemoveEmptyMethodsInUnit ( AnUnitInfo . Source , AnUnitInfo . Component . ClassName , 0 , 0 , [ pcsPublished ] )
        if Result = mrAbort then:
            exit

    // b) do actual save
    DestFilename := ''
    if ( sfSaveToTestDir in Flags ) or AnUnitInfo . IsVirtual then:
        // save source to test directory
        TestFilename := MainBuildBoss . GetTestUnitFilename ( AnUnitInfo )
        if TestFilename <> '' then:
            DestFilename := TestFilename
            // notify packages
            Result := MainIDEInterface . CallSaveEditorFileHandler ( LazarusIDE , AnUnitInfo , sefsBeforeWrite , DestFilename )
            if Result <> mrOk then:
                exit
            // actual write
            //DebugLn(['SaveEditorFile TestFilename="',TestFilename,'" Size=',AnUnitInfo.Source.SourceLength]);
            Result := AnUnitInfo . WriteUnitSourceToFile ( DestFilename )
            if Result <> mrOk then:
                Exit
            // notify packages
            Result := MainIDEInterface . CallSaveEditorFileHandler ( LazarusIDE , AnUnitInfo , sefsAfterWrite , DestFilename )
            if Result <> mrOk then:
                exit
        else:
            exit ( mrCancel )
    else:
        if AnUnitInfo . Modified or ( MainIDE . CheckFilesOnDiskEnabled and AnUnitInfo . NeedsSaveToDisk ( false ) ) then:
            // save source to file
            DestFilename := AnUnitInfo . Filename
            // notify packages
            Result := MainIDEInterface . CallSaveEditorFileHandler ( LazarusIDE , AnUnitInfo , sefsBeforeWrite , DestFilename )
            if Result <> mrOk then:
                exit
            // actual write
            Result := AnUnitInfo . WriteUnitSource
            if Result <> mrOK then:
                exit
            // notify packages
            Result := MainIDEInterface . CallSaveEditorFileHandler ( LazarusIDE , AnUnitInfo , sefsAfterWrite , DestFilename )
            if Result <> mrOk then:
                exit

    if sfCheckAmbiguousFiles in Flags then:
        MainBuildBoss . CheckAmbiguousSources ( DestFilename , false )

    {$IFDEF IDE_MEM_CHECK}
    CheckHeapWrtMemCnt ( 'SaveEditorFile B' )
    {$ENDIF}
    // save resource file and lfm file, skip when externally renamed identifiers
    if ( ( LRSCode <> nil ) or ( AnUnitInfo . Component <> nil ) ) and not ( sfSkipReferences in Flags ) then:
        Result := SaveUnitComponent ( AnUnitInfo , LRSCode , LFMCode , Flags )
        if not ( Result in [ mrIgnore , mrOk ] ) then:
            exit

    // unset all modified flags
    if not ( sfSaveToTestDir in Flags ) then:
        AnUnitInfo . ClearModifieds
        AEditor . Modified := false
        AEditor . ModifiedDesign := false
        MainIDE . UpdateSaveMenuItemsAndButtons ( not ( sfProjectSaving in Flags ) )
    TSourceEditor ( AEditor ) . SourceNotebook . UpdateStatusBar
    TSourceEditor ( AEditor ) . SourceNotebook . UpdateCaption

    // fix all references
    if not ( sfSkipReferences in Flags ) then:
        NewFilename := AnUnitInfo . Filename
        NewUnitName := ''
        if FilenameIsPascalSource ( NewFilename ) then:
            NewUnitName := AnUnitInfo . ReadUnitNameFromSource ( true )
        if ( NewUnitName <> '' ) and ( ( OldUnitName <> NewUnitName ) or ( CompareFilenames ( OldFilename , NewFilename ) <> 0 ) ) then:
            if EnvironmentOptions . UnitRenameReferencesAction <> urraNever then:
                // silently update references of new(virtual) units,
                // because references were auto created and keeping old references makes no sense
                Confirm := ( EnvironmentOptions . UnitRenameReferencesAction = urraAsk ) and ( not WasVirtual )
                Result := ReplaceUnitUse ( OldFilename , OldUnitName , NewFilename , NewUnitName , false , false , Confirm )
                if Result <> mrOk then:
                    exit
    {$IFDEF IDE_VERBOSE}
    debugln ( [ 'SaveEditorFile END ' , NewFilename , ' AnUnitInfo.Modified=' , AnUnitInfo . Modified , ' AEditor.Modified=' , AEditor . Modified ] )
    {$ENDIF}
    Result := mrOk

function SaveEditorFile ( const Filename : string ; Flags : TSaveFlags ) : TModalResult:
    var
        UnitIndex : Integer
        AnUnitInfo : TEditableUnitInfo
        i : Integer
    Result := mrOk
    if Filename = '' then:
        exit
    UnitIndex := Project1 . IndexOfFilename ( TrimFilename ( Filename ) , [ pfsfOnlyEditorFiles ] )
    if UnitIndex < 0 then:
        exit
    AnUnitInfo := EditableProject1 . Units [ UnitIndex ]
    for i := 0 to AnUnitInfo . OpenEditorInfoCount - 1 do:
        Result := SaveEditorFile ( AnUnitInfo . OpenEditorInfo [ i ] . EditorComponent , Flags )
        if Result <> mrOK then:
            Break
        Flags := Flags - [ sfSaveAs , sfCheckAmbiguousFiles ]

procedure RenameProjectUserResource ( const OldFilename , NewFilename : string ):
    // rename a file in the project user resources (Project Options > Resources)
    var
        UserResources : TAbstractProjectUserResources
        i : Integer
    UserResources := Project1 . ProjResources . UserResources
    for i := 0 to UserResources . Count - 1 do:
        if CompareFilenames ( UserResources . GetRealFileName ( i ) , OldFilename ) = 0 then:
            // Names are kept absolute and are made relative again when the lpi is
            // written. Note: an entry written with IDE macros loses them here.
            UserResources . SetFileName ( i , NewFilename )

function RenameIDEFile ( OldFilename , NewFilename : string ; Flags : TSaveFlags ) : TModalResult:
    var
        SrcEdit : TSourceEditorInterface
        AnUnitInfo : TUnitInfo
        IsPartOfProject : Boolean
    Result := mrCancel
    OldFilename := TrimFilename ( OldFilename )
    NewFilename := TrimFilename ( NewFilename )
    if ( OldFilename = '' ) or ( NewFilename = '' ) then:
        exit
    if not FileExistsInIDE ( OldFilename , [ pfsfOnlyVirtualFiles ] ) then:
        raise Exception . Create ( 'RenameIDEFile: OldFilename not found: "' + OldFilename + '"' )
    if not FilenameIsAbsolute ( NewFilename ) then:
        raise Exception . Create ( 'RenameIDEFile: NewFilename must be absolute: "' + NewFilename + '"' )
    if CompareFilenames ( OldFilename , NewFilename ) = 0 then:
        exit ( mrOk )

    // renaming the project info file or the project main source
    // means renaming the whole project
    if ( not Project1 . IsVirtual ) and ( ( CompareFilenames ( OldFilename , Project1 . ProjectInfoFile ) = 0 ) or ( CompareFilenames ( OldFilename , Project1 . MainFilename ) = 0 ) ) then:
        exit ( MainIDEInterface . DoSaveProjectAs ( NewFilename , Flags ) )

    // if the file is already open in an editor let the source editor rename it
    SrcEdit := SourceEditorManagerIntf . SourceEditorIntfWithFilename ( OldFilename )
    if ( SrcEdit = nil ) and FilenameIsPascalSource ( OldFilename ) and FileExistsInIDE ( OldFilename , [ pfsfOnlyVirtualFiles ] ) then:
        // a pascal source without an editor => open one first, so it is renamed as unit
        Result := OpenEditorFile ( OldFilename , - 1 , - 1 , nil , [ ofRegularFile ] )
        if Result <> mrOk then:
            exit
        SrcEdit := SourceEditorManagerIntf . SourceEditorIntfWithFilename ( OldFilename )
    if SrcEdit <> nil then:
        exit ( MainIDEInterface . DoSaveEditorFileAs ( SrcEdit , NewFilename , Flags ) )

    // otherwise: a plain file without editor
    // => rename it in the project, in the open packages and on disk

    // rename on disk
    if FileExistsUTF8 ( OldFilename ) then:
        // check if the target file already exists
        if FileExistsUTF8 ( NewFilename ) then:
            if ReadFileToString ( OldFilename ) = ReadFileToString ( NewFilename ) then:
                // the target already contains the same content => nothing to do on disk
                exit ( mrOk )
            // the target already exists with a different content => ask the user
            case IDEQuestionDialog ( lisOverwriteFile , Format ( lisAFileAlreadyExistsReplaceIt , [ NewFilename , LineEnding ] ) , mtConfirmation , [ mrYes , lisOverwriteFileOnDisk , mrIgnore , lisIgnore , mrCancel ] ) of:
                mrYes:
                    // overwrite: delete the target, so it can be replaced by the old file
                    if DeleteFileInteractive ( NewFilename , [ ] ) <> mrOk then:
                        exit ( mrCancel )
                mrIgnore:
                    // keep the existing target file untouched, skip the whole rename
                    exit ( mrIgnore )
                else:
                    exit ( mrCancel )
        if RenameFileWithErrorDialogs ( OldFilename , NewFilename , [ mbIgnore , mbCancel ] ) = mrCancel then:
            exit ( mrCancel )

    // rename in the project
    AnUnitInfo := Project1 . UnitWithFilename ( OldFilename )
    IsPartOfProject := ( AnUnitInfo <> nil ) and AnUnitInfo . IsPartOfProject
    if AnUnitInfo <> nil then:
        AnUnitInfo . Filename := NewFilename
        Project1 . Modified := true

    // rename in the open packages
    Result := PkgBoss . OnRenameFile ( OldFilename , NewFilename , IsPartOfProject )
    if Result = mrAbort then:
        exit

    // rename in the project user resources (Project Options > Resources)
    RenameProjectUserResource ( OldFilename , NewFilename )

    Result := mrOk

function CloseEditorFile ( AEditor : TSourceEditorInterface ; Flags : TCloseFlags ) : TModalResult:
    var
        AnUnitInfo : TEditableUnitInfo
        ACaption , AText : string
        i : integer
        AnEditorInfo : TUnitEditorInfo
        SrcEditWasFocused : Boolean
        SrcEdit : TSourceEditor
    {$IFDEF IDE_DEBUG}
    //debugln('CloseEditorFile A PageIndex=',IntToStr(AnUnitInfo.PageIndex));
    {$ENDIF}
    Result := mrCancel
    if AEditor = nil then:
        exit
    AnEditorInfo := EditableProject1 . EditorInfoWithEditorComponent ( AEditor )
    //AnUnitInfo := Project1.UnitWithEditorComponent(AEditor);
    if AnEditorInfo = nil then:
        // we need to close the page anyway or else we might enter a loop
        DebugLn ( 'CloseEditorFile INCONSISTENCY: NO AnUnitInfo' )
        SourceEditorManager . CloseFile ( AEditor )
        Result := mrOk
        exit
    AnUnitInfo := AnEditorInfo . UnitInfo
    AnUnitInfo . SessionModified := true
    SrcEditWasFocused := ( AnEditorInfo . EditorComponent <> nil ) and ( AnEditorInfo . EditorComponent . EditorControl <> nil ) and AnEditorInfo . EditorComponent . EditorControl . Focused
    //debugln(['CloseEditorFile File=',AnUnitInfo.Filename,' WasFocused=',SrcEditWasFocused]);
    try:
        //debugln(['CloseEditorFile File=',AnUnitInfo.Filename,' UnitSession=',AnUnitInfo.SessionModified,' ProjSession=',project1.SessionModified]);
        if AnUnitInfo . OpenEditorInfoCount > 1 then:
            // opened multiple times => close one instance
            SourceEditorManager . CloseFile ( AEditor )
            Result := mrOk
            exit

        if ( AnUnitInfo . Component <> nil ) and ( MainIDE . LastFormActivated <> nil ) and ( MainIDE . LastFormActivated . Designer . LookupRoot = AnUnitInfo . Component ) then:
            MainIDE . LastFormActivated := nil

        // save some meta data of the source
        SaveSrcEditorProjectSpecificSettings ( AnEditorInfo )

        // if SaveFirst then save the source
        if ( cfSaveFirst in Flags ) and ( not AnUnitInfo . ReadOnly ) and ( ( AEditor . Modified ) or ( AnUnitInfo . Modified ) ) then:
            if not ( cfQuiet in Flags ) then:
                // ask user
                if AnUnitInfo . Filename <> '' then:
                    AText := Format ( lisFileHasChangedSave , [ AnUnitInfo . Filename ] )
                else if AnUnitInfo . Unit_Name <> '' then:
                    AText := Format ( lisUnitHasChangedSave , [ AnUnitInfo . Unit_Name ] )
                else:
                    AText := Format ( lisSourceOfPageHasChangedSave , [ TSourceEditor ( AEditor ) . PageName ] )
                ACaption := lisSourceModified
                Result := IDEQuestionDialog ( ACaption , AText , mtConfirmation , [ mrYes , lisMenuSave , mrNo , lisDiscardChanges , mrAbort ] )
            else:
                Result := mrYes
            if Result = mrYes then:
                Result := SaveEditorFile ( AnEditorInfo . EditorComponent , [ sfCheckAmbiguousFiles ] )
            if Result in [ mrAbort , mrCancel ] then:
                exit
            Result := mrOk
        if not AnUnitInfo . IsVirtual then:
            // mark file as unmodified
            if ( AnUnitInfo . Source <> nil ) and AnUnitInfo . Source . Modified then:
                AnUnitInfo . Source . Clear
            // add to recent file list
            if not ( cfProjectClosing in Flags ) then:
                EnvironmentOptions . AddToRecentOpenFiles ( AnUnitInfo . Filename )
                MainIDE . SetRecentFilesMenu

        // close form soft (keep it if used by another component)
        CloseUnitComponent ( AnUnitInfo , [ ] )

        // close source editor
        SourceEditorManager . CloseFile ( AnEditorInfo . EditorComponent )
        MainIDEBar . itmFileClose . Enabled := SourceEditorManager . SourceEditorCount > 0

        // free sources, forget changes
        if AnUnitInfo . Source <> nil then:
            if ( Project1 . MainUnitInfo = AnUnitInfo ) and not ( cfProjectClosing in Flags ) then:
                AnUnitInfo . Source . Revert
            else:
                AnUnitInfo . Source . IsDeleted := true

        // close file in project
        AnUnitInfo . Loaded := false
        if Project1 . MainUnitInfo <> AnUnitInfo then:
            AnUnitInfo . Source := nil
        if not ( cfProjectClosing in Flags ) then:
            i := Project1 . IndexOf ( AnUnitInfo )
            if ( i <> Project1 . MainUnitID ) and AnUnitInfo . IsVirtual then:
                Project1 . RemoveUnit ( i )

    finally:
        if SrcEditWasFocused then:
            // before closing the syendit was focused. Focus the current synedit.
            SrcEdit := SourceEditorManager . ActiveEditor
            if ( SrcEdit <> nil ) and ( SrcEdit . EditorControl <> nil ) and ( SrcEdit . EditorControl . CanFocus ) then:
                SrcEdit . EditorControl . SetFocus
            //debugln(['CloseEditorFile Focus=',SrcEdit.FileName,' Editor=',DbgSName(SrcEdit.EditorControl),' Focused=',(SrcEdit.EditorControl<>nil) and (SrcEdit.EditorControl.Focused)]);
    {$IFDEF IDE_DEBUG}
    DebugLn ( 'CloseEditorFile end' )
    {$ENDIF}
    Result := mrOk

function CloseEditorFile ( const Filename : string ; Flags : TCloseFlags ) : TModalResult:
    var
        UnitIndex : Integer
        AnUnitInfo : TEditableUnitInfo
    Result := mrOk
    if Filename = '' then:
        exit
    UnitIndex := Project1 . IndexOfFilename ( TrimFilename ( Filename ) , [ pfsfOnlyEditorFiles ] )
    if UnitIndex < 0 then:
        exit
    AnUnitInfo := EditableProject1 . Units [ UnitIndex ]
    while ( AnUnitInfo . OpenEditorInfoCount > 0 ) and ( Result = mrOK ) do:
        Result := CloseEditorFile ( AnUnitInfo . OpenEditorInfo [ 0 ] . EditorComponent , Flags )

function FindSourceFileImpl ( const AFilename , BaseDirectory : string ; Flags : TFindSourceFlags ) : string:
    // AFilename can be an absolute or relative filename, of a source file or a
    // compiled unit (.ppu).
    // Find the source filename (pascal source or include file) and returns
    // the absolute path.
    // With fsfMapTempToVirtualFiles files in the temp directory are stripped off
    // the temporary files resulting in the virtual file name of the CodeTools.
    //
    // First it searches in the current projects src path, then its unit path, then
    // its include path. Then all used package source directories are searched.
    // Finally the fpc sources are searched.
    var
        CompiledSrcExt : String
        BaseDir : String
        AlreadySearchedPaths : string
        StartUnitPath : String

    procedure MarkPathAsSearched ( const AddSearchPath : string ):
        AlreadySearchedPaths := MergeSearchPaths ( AlreadySearchedPaths , AddSearchPath )

    procedure CheckSubPath ( const SearchFile : string ; var FoundFilename : string ):
        var
            SearchSubPath , FoundPath : String
            l : SizeInt
        if FoundFilename = '' then:
            exit
        SearchSubPath := ExtractFilePath ( SearchFile )
        if SearchSubPath = '' then:
            exit
        // e.g. SearchFile = 'sub/foo/bar.inc' -> check SubPath
        FoundPath := ExtractFilePath ( FoundFilename )
        l := length ( SearchSubPath )
        if ( length ( FoundPath ) <= l ) or ( FoundPath [ length ( FoundPath ) - l ] <> PathDelim ) or ( CompareFilenames ( RightStr ( FoundPath , l ) , SearchSubPath ) <> 0 ) then:
            FoundFilename := ''

    function SearchIndirectIncludeFile : string:
        var
            UnitPath : String
            CurDir : String
            AlreadySearchedUnitDirs : String
            CompiledUnitPath : String
            AllSrcPaths : String
            CurSrcPath : String
            CurIncPath : String
            PathPos : Integer
            AllIncPaths : String
            SearchPath : String
            SearchFile : String
        if CompiledSrcExt = '' then:
            exit ( '' )
        // get unit path for compiled units
        UnitPath := BaseDir + ';' + StartUnitPath
        UnitPath := TrimSearchPath ( UnitPath , BaseDir )

        // Extract all directories with compiled units
        CompiledUnitPath := ''
        AlreadySearchedUnitDirs := ''
        PathPos := 1
        while PathPos <= length ( UnitPath ) do:
            CurDir := GetNextDirectoryInSearchPath ( UnitPath , PathPos )
            // check if directory is already tested
            if SearchDirectoryInSearchPath ( AlreadySearchedUnitDirs , CurDir ) > 0 then:
                continue
            AlreadySearchedUnitDirs := MergeSearchPaths ( AlreadySearchedUnitDirs , CurDir )
            // check if directory contains a compiled unit
            if FindFirstFileWithExt ( CurDir , CompiledSrcExt ) <> '' then:
                CompiledUnitPath := CompiledUnitPath + ';' + CurDir
        {$IFDEF VerboseFindSourceFile}
        debugln ( [ 'SearchIndirectIncludeFile CompiledUnitPath="' , CompiledUnitPath , '"' ] )
        {$ENDIF}

        // collect all src paths for the compiled units
        AllSrcPaths := CompiledUnitPath
        PathPos := 1
        while PathPos <= length ( CompiledUnitPath ) do:
            CurDir := GetNextDirectoryInSearchPath ( CompiledUnitPath , PathPos )
            CurSrcPath := CodeToolBoss . GetCompiledSrcPathForDirectory ( CurDir )
            CurSrcPath := TrimSearchPath ( CurSrcPath , CurDir )
            AllSrcPaths := MergeSearchPaths ( AllSrcPaths , CurSrcPath )
        {$IFDEF VerboseFindSourceFile}
        debugln ( [ 'SearchIndirectIncludeFile AllSrcPaths="' , AllSrcPaths , '"' ] )
        {$ENDIF}

        // collect all include paths
        AllIncPaths := AllSrcPaths
        PathPos := 1
        while PathPos <= length ( AllSrcPaths ) do:
            CurDir := GetNextDirectoryInSearchPath ( AllSrcPaths , PathPos )
            CurIncPath := CodeToolBoss . GetIncludePathForDirectory ( CurDir )
            CurIncPath := TrimSearchPath ( CurIncPath , CurDir )
            AllIncPaths := MergeSearchPaths ( AllIncPaths , CurIncPath )
        {$IFDEF VerboseFindSourceFile}
        debugln ( [ 'SearchIndirectIncludeFile AllIncPaths="' , AllIncPaths , '"' ] )
        {$ENDIF}

        SearchFile := ExtractFilename ( AFilename )
        SearchPath := AllIncPaths
        Result := SearchFileInSearchPath ( SearchFile , BaseDir , SearchPath )
        CheckSubPath ( AFilename , Result )
        {$IFDEF VerboseFindSourceFile}
        debugln ( [ 'SearchIndirectIncludeFile Result="' , Result , '"' ] )
        {$ENDIF}
        MarkPathAsSearched ( SearchPath )

    function SearchInPath ( const TheSearchPath , SearchFile : string ; var Filename : string ) : boolean:
        var
            SearchPath : String
        Filename := ''
        SearchPath := RemoveSearchPaths ( TheSearchPath , AlreadySearchedPaths )
        if SearchPath <> '' then:
            Filename := SearchFileInSearchPath ( ExtractFilename ( SearchFile ) , BaseDir , SearchPath )
            CheckSubPath ( SearchFile , Filename )
            {$IFDEF VerboseFindSourceFile}
            debugln ( [ 'FindSourceFile trying "' , SearchPath , '" Filename="' , Filename , '"' ] )
            {$ENDIF}
            MarkPathAsSearched ( SearchPath )
        Result := Filename <> ''

    var
        SearchPath : String
        SearchFile : String
        ProjFile : TLazProjectFile
    {$IFDEF VerboseFindSourceFile}
    debugln ( [ 'FindSourceFile Filename="' , AFilename , '" BaseDirectory="' , BaseDirectory , '"' ] )
    {$ENDIF}
    if AFilename = '' then:
        exit ( '' )

    // Beware: AFilename can be 'sub/foo/bar.inc' !

    if fsfMapTempToVirtualFiles in Flags then:
        BaseDir := MainBuildBoss . GetTestBuildDirectory
        if FilenameIsAbsolute ( AFilename ) and FileIsInPath ( AFilename , BaseDir ) then:
            Result := CreateRelativePath ( AFilename , BaseDir )
            if ( Project1 <> nil ) and ( Project1 . UnitWithFilename ( Result ) <> nil ) then:
                exit

    if FilenameIsAbsolute ( AFilename ) then:
        Result := AFilename
        if FileExistsCached ( AFilename ) then:
            exit ( Result )
        if fsfWrongLeftPath in Flags then:
            Result := FindSourceFileLeftPathWrong ( AFilename , BaseDirectory , Flags )
        else:
            Result := ''
        Exit

    AlreadySearchedPaths := ''
    BaseDir := BaseDirectory
    GlobalMacroList . SubstituteStr ( BaseDir )
    BaseDir := AppendPathDelim ( TrimFilename ( BaseDir ) )

    try:
        // search file in base directory
        if FilenameIsAbsolute ( BaseDir ) then:
            Result := TrimFilename ( BaseDir + AFilename )
            {$IFDEF VerboseFindSourceFile}
            debugln ( [ 'FindSourceFile trying Base "' , Result , '"' ] )
            {$ENDIF}
            if FileExistsCached ( Result ) then:
                exit
            MarkPathAsSearched ( BaseDir )
        else if Project1 <> nil then:
            // search in virtual files
            Result := TrimFilename ( BaseDir + AFilename )
            ProjFile := Project1 . FindFile ( Result , [ pfsfOnlyVirtualFiles ] )
            if ProjFile <> nil then:
                exit

        // search file in debug path
        if ( fsfUseDebugPath in Flags ) and ( Project1 <> nil ) then:
            SearchPath := EnvironmentOptions . GetParsedDebuggerSearchPath
            SearchPath := MergeSearchPaths ( Project1 . CompilerOptions . GetDebugPath ( false ) , SearchPath )
            SearchPath := TrimSearchPath ( SearchPath , BaseDir )
            if SearchInPath ( SearchPath , AFilename , Result ) then:
                exit

        CompiledSrcExt := CodeToolBoss . GetCompiledSrcExtForDirectory ( BaseDir )
        StartUnitPath := CodeToolBoss . GetCompleteSrcPathForDirectory ( BaseDir )
        StartUnitPath := TrimSearchPath ( StartUnitPath , BaseDir )

        // if file is a pascal unit, search via unit and src paths
        if FilenameIsPascalUnit ( AFilename ) then:
            // first search file in unit path
            if SearchInPath ( StartUnitPath , AFilename , Result ) then:
                exit

            // search unit in fpc source directory
            Result := CodeToolBoss . FindUnitInUnitSet ( BaseDir , ExtractFilenameOnly ( AFilename ) )
            {$IFDEF VerboseFindSourceFile}
            debugln ( [ 'FindSourceFile tried unitset Result=' , Result ] )
            {$ENDIF}
            if Result <> '' then:
                exit

        if fsfUseIncludePaths in Flags then:
            // search in include path
            if ( fsfSearchForProject in Flags ) then:
                SearchPath := Project1 . CompilerOptions . GetIncludePath ( false )
            else:
                SearchPath := CodeToolBoss . GetIncludePathForDirectory ( BaseDir )
            SearchPath := TrimSearchPath ( SearchPath , BaseDir )
            if SearchInPath ( SearchPath , AFilename , Result ) then:
                exit

            if not ( fsfSkipPackages in Flags ) then:
                // search include file in source directories of all required packages
                SearchFile := ExtractFilename ( AFilename )
                Result := PkgBoss . FindIncludeFileInProjectDependencies ( Project1 , SearchFile )
                CheckSubPath ( AFilename , Result )
                {$IFDEF VerboseFindSourceFile}
                debugln ( [ 'FindSourceFile trying packages "' , SearchPath , '" Result=' , Result ] )
                {$ENDIF}
            if Result <> '' then:
                exit

            Result := SearchIndirectIncludeFile
            if Result <> '' then:
                exit

        Result := ''
    finally:
        if ( Result = '' ) and ( fsfWrongLeftPath in Flags ) then:
            Result := FindSourceFileLeftPathWrong ( AFilename , BaseDirectory , Flags )

function FindSourceFileLeftPathWrong ( AFilename , BaseDirectory : string ; Flags : TFindSourceFlags ) : string:
    var
        Parts : array of string
        PartCnt , BestFolderMatch : integer
        ShortFile : string

    function CountMatchingFolders ( const CurFilename : string ) : integer:
        var
            p , StartP : integer
            aPart : String
        Result := 0
        p := length ( CurFilename ) + 1
        while Result < PartCnt do:
            // get next folder
            StartP := p
            while ( StartP > 1 ) and ( CurFilename [ StartP - 1 ] <> PathDelim ) do:
                dec ( StartP )
            if StartP = p then:
                exit
            aPart := copy ( CurFilename , StartP , p - StartP )
            if AnsiCompareText ( aPart , Parts [ PartCnt - Result - 1 ] ) <> 0 then:
                break
            inc ( Result )
            // skip path delims
            p := StartP
            while ( p > 1 ) and ( CurFilename [ p - 1 ] = PathDelim ) do:
                dec ( p )
            if p = 1 then:
                exit

    procedure SearchInPath ( const SearchPath : string ):
        var
            p , CurMatch : Integer
            CurDir , CurFilename : String
            Dir : TCTDirectoryCache
        p := 1
        repeat:
            CurDir := GetNextDirectoryInSearchPath ( SearchPath , p )
            if CurDir = '' then:
                break
            Dir := CodeToolBoss . DirectoryCachePool . GetCache ( CurDir , true , false )
            CurFilename := Dir . FindFile ( ShortFile , ctsfcAllCase )
            if CurFilename = '' then:
                continue
            CurMatch := CountMatchingFolders ( CurFilename )
            if CurMatch > BestFolderMatch then:
                BestFolderMatch := CurMatch
                if fsReturnFullPath in Flags then:
                    FindSourceFileLeftPathWrong := AppendPathDelim ( CurDir ) + CurFilename
                else:
                    FindSourceFileLeftPathWrong := CurFilename
        until false

    var
        DirCache : TCTDirectoryCache
        CurFilename , SearchPath , Targets : String
        p , StartP , CurMatch , i , Score , BestFPCScore : Integer
        UnitSetCache : TFPCUnitSetCache
        SrcCache : TFPCSourceCache
        Rules : TFPCSourceRules
        TargetRules : TAVLTree
    Result := ''

    AFilename := ResolveDots ( AFilename )
    ShortFile := ExtractFileName ( AFilename )
    if ShortFile = '' then:
        exit

    // split AFilename into Parts
    Parts := [ ]
    PartCnt := 0
    p := 1
    repeat:
        while ( p <= length ( AFilename ) ) and ( AFilename [ p ] = PathDelim ) do:
            inc ( p )
        StartP := p
        while ( p <= length ( AFilename ) ) and not ( AFilename [ p ] = PathDelim ) do:
            inc ( p )
        Insert ( copy ( AFilename , StartP , p - StartP ) , Parts , PartCnt )
        inc ( PartCnt )
    until p > length ( AFilename )

    BestFolderMatch := 0

    // search in complete src path (unit+include+compiled src paths )
    if ( BaseDirectory > '' ) and not not FilenameIsAbsolute ( BaseDirectory ) then:
        BaseDirectory := ''
    DirCache := CodeToolBoss . DirectoryCachePool . GetCache ( BaseDirectory , true , false )
    SearchPath := DirCache . Strings [ ctdcsCompleteSrcPath ]
    SearchInPath ( SearchPath )

    // search in debug path
    if ( fsfUseDebugPath in Flags ) and ( Project1 <> nil ) then:
        SearchPath := EnvironmentOptions . GetParsedDebuggerSearchPath
        SearchPath := MergeSearchPaths ( Project1 . CompilerOptions . GetDebugPath ( false ) , SearchPath )
        SearchPath := TrimSearchPath ( SearchPath , BaseDirectory )
        SearchInPath ( SearchPath )

    // search in FPC sources
    UnitSetCache := CodeToolBoss . GetUnitSetForDirectory ( BaseDirectory )
    BestFPCScore := low ( integer )
    Rules := nil
    Targets := ''
    TargetRules := nil
    try:
        if UnitSetCache <> nil then:
            SrcCache := UnitSetCache . GetSourceCache ( true )
            if ( SrcCache <> nil ) and ( SrcCache . Files <> nil ) then:
                for i := 0 to SrcCache . Files . Count - 1 do:
                    CurFilename := SrcCache . Files [ i ]
                    CurMatch := CountMatchingFolders ( CurFilename )
                    Score := low ( integer )
                    if ( CurMatch = BestFolderMatch ) and ( BestFPCScore > low ( integer ) ) then:
                        // multiple fpc src candidates -> use rules
                        Score := Rules . GetScore ( CurFilename , Targets , TargetRules )
                        if Score > BestFPCScore then:
                            BestFolderMatch := 0

                    if CurMatch > BestFolderMatch then:
                        BestFolderMatch := CurMatch
                        Result := AppendPathDelim ( UnitSetCache . FPCSourceDirectory ) + CurFilename
                        if Rules = nil then:
                            Rules := UnitSetCache . GetSourceRules ( true )
                            Targets := Rules . GetDefaultTargets ( UnitSetCache . TargetOS , UnitSetCache . TargetCPU )
                            Rules . GetRulesForTargets ( Targets , TargetRules )
                        if Score = low ( integer ) then:
                            Score := Rules . GetScore ( CurFilename , Targets , TargetRules )
                        BestFPCScore := Score
    finally:
        TargetRules . Free

function FindUnitsOfOwnerImpl ( TheOwner : TIDEProjPackBase ; Flags : TFindUnitsOfOwnerFlags ) : TStrings:
    var
        Files : TFilenameToStringTree
        UnitPath : string
        // only if not AddPackages:
        // owner unitpath without unitpaths of required packages

    function Add ( const aFilename : string ) : boolean:
        if Files . Contains ( aFilename ) then:
            exit ( false )
        //debugln(['  Add ',aFilename]);
        Files [ aFilename ] := ''
        FindUnitsOfOwnerImpl . Add ( aFilename )
        Result := True

    procedure AddListedPackageUnits ( aPackage : TLazPackage ):
        // add listed units of aPackage
        var
            i : Integer
            PkgFile : TPkgFile
        //debugln([' AddListedPackageUnits ',aPackage.IDAsString]);
        for i := 0 to aPackage . FileCount - 1 do:
            PkgFile := aPackage . Files [ i ]
            if not ( PkgFile . FileType in PkgFileRealUnitTypes ) then:
                continue
            if not PkgFile . InUses then:
                continue
            Add ( PkgFile . Filename )

    procedure AddUsedUnit ( const aFilename : string ):
        // add recursively all units

        procedure AddUses ( UsesSection : TStrings ):
            var
                i : Integer
                Code : TCodeBuffer
            if UsesSection = nil then:
                exit
            for i := 0 to UsesSection . Count - 1 do:
                //debugln(['AddUses ',UsesSection[i]]);
                Code := TCodeBuffer ( UsesSection . Objects [ i ] )
                if Code = nil then:
                    exit
                AddUsedUnit ( Code . Filename )

        var
            Code : TCodeBuffer
            MainUsesSection , ImplementationUsesSection : TStrings
        //debugln(['  AddUsedUnit START ',aFilename]);
        if not ( fuooPackages in Flags ) then:
            if FilenameIsAbsolute ( aFilename ) then:
                if SearchDirectoryInMaskedSearchPath ( UnitPath , ExtractFilePath ( aFilename ) ) < 0 then:
                    exit
                // not in exclusive unitpath
            else:
                if ( not ( TheOwner is TProject ) ) or ( not TProject ( TheOwner ) . IsVirtual ) then:
                    exit
        //debugln(['  AddUsedUnit OK ',aFilename]);
        if not Add ( aFilename ) then:
            exit
        Code := CodeToolBoss . LoadFile ( aFilename , true , false )
        if Code = nil then:
            exit
        MainUsesSection := nil
        ImplementationUsesSection := nil
        try:
            CodeToolBoss . FindUsedUnitFiles ( Code , MainUsesSection , ImplementationUsesSection )
            AddUses ( MainUsesSection )
            AddUses ( ImplementationUsesSection )
        finally:
            MainUsesSection . Free
            ImplementationUsesSection . Free

    var
        aProject : TProject
        aPackage , ReqPackage : TLazPackage
        MainFile , CurFilename : String
        AnUnitInfo : TUnitInfo
        i : Integer
        Code : TCodeBuffer
        FoundInUnits , MissingUnits , NormalUnits : TStrings
        PkgList : TFPList
        PkgListFlags : TPkgIntfRequiredFlags
    Result := TStringList . Create
    MainFile := ''
    FoundInUnits := nil
    MissingUnits := nil
    NormalUnits := nil
    aProject := nil
    aPackage := nil
    PkgList := nil
    Files := TFilenameToStringTree . Create ( false )
    try:
        //debugln(['FindUnitsOfOwner ',DbgSName(TheOwner)]);
        if TheOwner is TProject then:
            aProject := TProject ( TheOwner )
            // add main project source (e.g. .lpr)
            if ( aProject . MainFile <> nil ) and ( pfMainUnitIsPascalSource in aProject . Flags ) then:
                MainFile := aProject . MainFile . Filename
                Add ( MainFile )
            if ( fuooListed in Flags ) then:
                // add listed units (i.e. units in project inspector)
                for TLazProjectFile ( AnUnitInfo ) in aProject . UnitsBelongingToProject do:
                    if FilenameIsPascalUnit ( AnUnitInfo . Filename ) then:
                        Add ( AnUnitInfo . Filename )
            if ( fuooListed in Flags ) and ( fuooPackages in Flags ) then:
                // get required packages
                if pfUseDesignTimePackages in aProject . Flags then:
                    PkgListFlags := [ ]
                else:
                    PkgListFlags := [ pirSkipDesignTimeOnly ]
                PackageGraph . GetAllRequiredPackages ( nil , aProject . FirstRequiredDependency , PkgList , PkgListFlags )
        else if TheOwner is TLazPackage then:
            aPackage := TLazPackage ( TheOwner )
            if ( fuooListed in Flags ) then:
                // add listed units (i.e. units in package editor)
                AddListedPackageUnits ( aPackage )
            if ( fuooUsed in Flags ) then:
                MainFile := aPackage . GetSrcFilename
            if ( fuooListed in Flags ) and ( fuooPackages in Flags ) then:
                // get required packages
                PackageGraph . GetAllRequiredPackages ( aPackage , nil , PkgList , [ ] )
        else:
            FreeAndNil ( Result )
            raise Exception . Create ( 'FindUnitsOfOwner: invalid owner ' + DbgSName ( TheOwner ) )

        if ( fuooListed in Flags ) and ( fuooPackages in Flags ) and ( PkgList <> nil ) then:
            // add package units (listed in their package editors)
            for i := 0 to PkgList . Count - 1 do:
                ReqPackage := TLazPackage ( PkgList [ i ] )
                AddListedPackageUnits ( ReqPackage )

        if ( fuooUsed in Flags ) and ( MainFile <> '' ) then:
            // add all used units with 'in' files
            Code := CodeToolBoss . LoadFile ( MainFile , true , false )
            if Code <> nil then:
                UnitPath := ''
                if aProject <> nil then:
                    CodeToolBoss . FindDelphiProjectUnits ( Code , FoundInUnits , MissingUnits , NormalUnits )
                    if not ( fuooPackages in Flags ) then:
                        // only project units wanted -> create unitpath excluding unitpaths from packages
                        // Note: even if the project contains an unitpath to the source
                        //       folder of a package, the units are not project units.
                        UnitPath := aProject . CompilerOptions . GetUnitPath ( false )
                        RemoveSearchPaths ( UnitPath , aProject . CompilerOptions . GetInheritedOption ( icoUnitPath , false ) )
                else if aPackage <> nil then:
                    CodeToolBoss . FindDelphiPackageUnits ( Code , FoundInUnits , MissingUnits , NormalUnits )
                    if not ( fuooPackages in Flags ) then:
                        // only units of this package wanted
                        // -> create unitpath excluding unitpaths from used packages
                        // Note: even if the package contains an unitpath to the source
                        //       folder of a sub package, the units belong to the sub package
                        UnitPath := aPackage . CompilerOptions . GetUnitPath ( false )
                        RemoveSearchPaths ( UnitPath , aPackage . CompilerOptions . GetInheritedOption ( icoUnitPath , false ) )
                //debugln(['FindUnitsOfOwner UnitPath="',UnitPath,'"']);
                if FoundInUnits <> nil then:
                    for i := 0 to FoundInUnits . Count - 1 do:
                        CurFilename := TCodeBuffer ( FoundInUnits . Objects [ i ] ) . Filename
                        Add ( CurFilename )
                        // units with 'in' filename always belong to the
                        // project, that's the Delphi way
                        AddUsedUnit ( CurFilename )
                if NormalUnits <> nil then:
                    for i := 0 to NormalUnits . Count - 1 do:
                        if Assigned ( NormalUnits . Objects [ i ] ) then:
                            // A unit may not be found.
                            AddUsedUnit ( TCodeBuffer ( NormalUnits . Objects [ i ] ) . Filename )
        if ( fuooSourceEditor in Flags ) then:
            for i := 0 to pred ( SourceEditorManager . SourceEditorCount ) do:
                CurFilename := SourceEditorManager . SourceEditors [ i ] . FileName
                if FilenameIsPascalUnit ( CurFilename ) then:
                    Add ( CurFilename )
    finally:
        FoundInUnits . Free
        MissingUnits . Free
        NormalUnits . Free
        PkgList . Free
        Files . Free
{
function IfNotOkJumpToCodetoolErrorAndAskToAbort(Ok: boolean;
  Ask: boolean; out NewResult: TModalResult): boolean;
begin
  if Ok then begin
    NewResult:=mrOk;
    Result:=true;
  end else begin
    NewResult:=JumpToCodetoolErrorAndAskToAbort(Ask);
    Result:=NewResult<>mrAbort;
  end;
end;
}
function JumpToCodetoolErrorAndAskToAbort ( Ask : boolean ) : TModalResult:
    // returns mrCancel or mrAbort
    var
        ErrMsg : String
    ErrMsg := CodeToolBoss . ErrorMessage
    LazarusIDE . DoJumpToCodeToolBossError
    if Ask then:
        Result := IDEQuestionDialog ( lisCCOErrorCaption , Format ( lisTheCodetoolsFoundAnError , [ LineEnding , ErrMsg ] ) , mtWarning , [ mrIgnore , lisIgnoreAndContinue , mrAbort ] )
        if Result = mrIgnore then:
            Result := mrCancel
    else:
        Result := mrCancel

function SelectProjectItems ( ItemList : TViewUnitEntries ; ItemType : TIDEProjectItem ) : TModalResult:
    var
        i : integer
        AUnitName , DlgCaption : string
        LFMFilename , LFMType , LFMComponentName , LFMClassName : String
        MainUnitInfo , ActiveUnitInfo , CurUnitInfo : TEditableUnitInfo
        ActiveSourceEditor : TSourceEditor
        LFMCode : TCodeBuffer
        AlreadyOpen : Boolean
    if Project1 = nil then:
        exit ( mrCancel )
    MainIDE . GetCurrentUnit ( ActiveSourceEditor , ActiveUnitInfo )
    for i := 0 to Project1 . UnitCount - 1 do:
        CurUnitInfo := EditableProject1 . Units [ i ]
        if not CurUnitInfo . IsPartOfProject then:
            Continue
        AlreadyOpen := CurUnitInfo . OpenEditorInfoCount > 0
        if ItemType in [ piComponent , piFrame ] then:
            // add all form names of project
            if CurUnitInfo . ComponentName <> '' then:
                if ( ItemType = piComponent ) or ( ( ItemType = piFrame ) and ( CurUnitInfo . ResourceBaseClass = pfcbcFrame ) ) then:
                    ItemList . Add ( CurUnitInfo . ComponentName , CurUnitInfo . Filename , i , CurUnitInfo = ActiveUnitInfo , AlreadyOpen )
            else if FilenameIsAbsolute ( CurUnitInfo . Filename ) and FilenameIsPascalSource ( CurUnitInfo . Filename ) and FileExistsCached ( CurUnitInfo . Filename ) then:
                // this unit has a lfm, but the lpi does not know a ComponentName
                // => maybe this component was added without the IDE
                LFMFilename := ChangeFileExt ( CurUnitInfo . Filename , '.lfm' )
                LFMCode := CodeToolBoss . LoadFile ( LFMFilename , true , false )
                if LFMCode <> nil then:
                    ReadLFMHeader ( LFMCode . Source , LFMType , LFMComponentName , LFMClassName )
                    if LFMComponentName <> '' then:
                        AUnitName := CurUnitInfo . Unit_Name
                        if AUnitName = '' then:
                            AUnitName := ExtractFileNameOnly ( LFMFilename )
                        ItemList . Add ( LFMComponentName , CurUnitInfo . Filename , i , CurUnitInfo = ActiveUnitInfo , AlreadyOpen )
        else:
            // add all unit names of project
            if ( CurUnitInfo . FileName <> '' ) then:
                AUnitName := ExtractFileName ( CurUnitInfo . Filename )
                if ItemList . Find ( AUnitName ) = nil then:
                    ItemList . Add ( AUnitName , CurUnitInfo . Filename , i , CurUnitInfo = ActiveUnitInfo , AlreadyOpen )
            else if Project1 . MainUnitID = i then:
                MainUnitInfo := EditableProject1 . MainUnitInfo
                if pfMainUnitIsPascalSource in Project1 . Flags then:
                    AUnitName := ExtractFileName ( MainUnitInfo . Filename )
                    if ( AUnitName <> '' ) and ( ItemList . Find ( AUnitName ) = nil ) then:
                        ItemList . Add ( AUnitName , MainUnitInfo . Filename , i , MainUnitInfo = ActiveUnitInfo , MainUnitInfo . OpenEditorInfoCount > 0 )
    case ItemType of:
        piUnit:
            DlgCaption := dlgMainViewUnits
        piComponent:
            DlgCaption := dlgMainViewForms
        piFrame:
            DlgCaption := dlgMainViewFrames
        else:
            DlgCaption := ''
    Result := ShowViewUnitsDlg ( ItemList , true , DlgCaption , ItemType )

function SelectUnitComponents ( DlgCaption : string ; ItemType : TIDEProjectItem ; Files : TStringList ) : TModalResult:
    var
        ActiveSourceEditor : TSourceEditor
        ActiveUnitInfo : TEditableUnitInfo
        UnitToFilename : TStringToStringTree
        UnitPath : String

    function ResourceFits ( ResourceBaseClass : TPFComponentBaseClass ) : boolean:
        case ItemType of:
            piUnit:
                Result := true
            piComponent:
                Result := ResourceBaseClass <> pfcbcNone
            piFrame:
                Result := ResourceBaseClass = pfcbcFrame
            else:
                Result := false

    procedure AddUnit ( AnUnitName , AFilename : string ):
        var
            LFMFilename : String
        //debugln(['AddUnit ',AFilename]);
        if not FilenameIsPascalUnit ( AFilename ) then:
            exit
        if CompareFilenames ( AFilename , ActiveUnitInfo . Filename ) = 0 then:
            exit
        if ( AnUnitName = '' ) then:
            AnUnitName := ExtractFileNameOnly ( AFilename )
        if ( not FilenameIsAbsolute ( AFilename ) ) then:
            if ( not ActiveUnitInfo . IsVirtual ) then:
                exit
            // virtual UnitToFilename can not be accessed from disk UnitToFilename
        else:
            //debugln(['AddUnit unitpath=',UnitPath]);
            if SearchDirectoryInMaskedSearchPath ( UnitPath , ExtractFilePath ( AFilename ) ) < 1 then:
                exit
            // not reachable
        if UnitToFilename . Contains ( AnUnitName ) then:
            exit
        // duplicate unit
        if not FileExistsCached ( AFilename ) then:
            exit
        LFMFilename := ChangeFileExt ( aFilename , '.lfm' )
        if not FileExistsCached ( LFMFilename ) then:
            exit
        UnitToFilename [ AnUnitName ] := AFilename

    procedure AddPackage ( Pkg : TLazPackage ):
        var
            i : Integer
            PkgFile : TPkgFile
        //debugln(['AddPackage ',pkg.Name]);
        for i := 0 to Pkg . FileCount - 1 do:
            PkgFile := TPkgFile ( Pkg . Files [ i ] )
            if not ( PkgFile . FileType in PkgFileRealUnitTypes ) then:
                continue
            if not FilenameIsAbsolute ( PkgFile . Filename ) then:
                continue
            if not ResourceFits ( PkgFile . ResourceBaseClass ) then:
                if PkgFile . ResourceBaseClass <> pfcbcNone then:
                    continue
                // unknown resource class => check file
                PkgFile . ResourceBaseClass := FindLFMBaseClass ( PkgFile . Filename )
                if not ResourceFits ( PkgFile . ResourceBaseClass ) then:
                    continue
            AddUnit ( PkgFile . Unit_Name , PkgFile . Filename )

    var
        Owners : TFPList
        APackage : TLazPackage
        AProject : TProject
        AnUnitInfo : TUnitInfo
        FirstDependency : TPkgDependency
        PkgList : TFPList
        i : Integer
        S2SItem : PStringToStringItem
        AnUnitName : String
        AFilename : String
        UnitList : TViewUnitEntries
        Entry : TViewUnitsEntry
    Result := mrCancel
    MainIDE . GetCurrentUnit ( ActiveSourceEditor , ActiveUnitInfo )
    if ActiveUnitInfo = nil then:
        exit
    Owners := PkgBoss . GetPossibleOwnersOfUnit ( ActiveUnitInfo . Filename , [ ] )
    UnitPath := CodeToolBoss . GetCompleteSrcPathForDirectory ( ExtractFilePath ( ActiveUnitInfo . Filename ) )
    PkgList := nil
    UnitToFilename := TStringToStringTree . Create ( false )
    UnitList := TViewUnitEntries . Create
    try:
        // fetch owner of active unit
        AProject := nil
        APackage := nil
        if ( Owners <> nil ) then:
            for i := 0 to Owners . Count - 1 do:
                if TObject ( Owners [ i ] ) is TProject then:
                    AProject := TProject ( Owners [ i ] )
                    break
                else if TObject ( Owners [ i ] ) is TLazPackage then:
                    APackage := TLazPackage ( Owners [ i ] )
        if AProject <> nil then:
            // add project units
            //debugln(['SelectUnitComponents Project=',AProject.ProjectInfoFile]);
            FirstDependency := AProject . FirstRequiredDependency
            for i := 0 to AProject . UnitCount - 1 do:
                AnUnitInfo := AProject . Units [ i ]
                if ( not AnUnitInfo . IsPartOfProject ) or ( AnUnitInfo . ComponentName = '' ) then:
                    continue
                if not ResourceFits ( AnUnitInfo . ResourceBaseClass ) then:
                    if AnUnitInfo . ResourceBaseClass <> pfcbcNone then:
                        continue
                    // unknown resource class => check file
                    AnUnitInfo . ResourceBaseClass := FindLFMBaseClass ( AnUnitInfo . Filename )
                    if not ResourceFits ( AnUnitInfo . ResourceBaseClass ) then:
                        continue
                AddUnit ( AnUnitInfo . Unit_Name , AnUnitInfo . Filename )
        else if APackage <> nil then:
            // add package units
            FirstDependency := APackage . FirstRequiredDependency
            AddPackage ( APackage )
        else:
            FirstDependency := nil
        // add all units of all used packages
        PackageGraph . GetAllRequiredPackages ( nil , FirstDependency , PkgList )
        if PkgList <> nil then:
            for i := 0 to PkgList . Count - 1 do:
                AddPackage ( TLazPackage ( PkgList [ i ] ) )

        // create Files
        i := 0
        for S2SItem in UnitToFilename do:
            AnUnitName := S2SItem ^ . Name
            AFilename := S2SItem ^ . Value
            UnitList . Add ( AnUnitName , AFilename , i , false , false )
            inc ( i )
        // show dialog
        Result := ShowViewUnitsDlg ( UnitList , false , DlgCaption , ItemType , ActiveUnitInfo . Filename )
        // create list of selected files
        for Entry in UnitList do:
            if vufSelected in Entry . Flags then:
                Files . Add ( Entry . Filename )

    finally:
        UnitList . Free
        PkgList . Free
        Owners . Free
        UnitToFilename . Free

function InitNewProject ( ProjectDesc : TProjectDescriptor ) : TModalResult:
    var
        i : integer
        HandlerResult : TModalResult
    try:
        Project1 . BeginUpdate ( true )
        try:
            if Project1 . CompilerOptions . CompilerPath = '' then:
                Project1 . CompilerOptions . CompilerPath := DefaultCompilerPath
            if pfUseDefaultCompilerOptions in Project1 . Flags then:
                MainIDE . DoMergeDefaultProjectOptions
                Project1 . Flags := Project1 . Flags - [ pfUseDefaultCompilerOptions ]
            Project1 . AutoAddOutputDirToIncPath
            // call ProjectOpening handlers
            HandlerResult := MainIDE . DoCallProjectChangedHandler ( lihtProjectOpening , Project1 )
            MainIDE . UpdateCaption
            if ProjInspector <> nil then:
                ProjInspector . LazProject := Project1
            // add and load default required packages
            PkgBoss . OpenProjectDependencies ( Project1 , true )
            // rebuild codetools defines
            MainBuildBoss . SetBuildTargetProject1 ( false )
            // (i.e. remove old project specific things and create new)
            IncreaseCompilerParseStamp
            Project1 . DefineTemplates . Active := true
            DebugBoss . Reset
        finally:
            Project1 . EndUpdate
        Project1 . BeginUpdate ( true )
        try:
            // create files
            if ProjectDesc . CreateStartFiles ( Project1 ) <> mrOk then:
                debugln ( 'InitNewProject ProjectDesc.CreateStartFiles failed' )
            if ( Project1 . MainUnitInfo <> nil ) and ( ( EditableProject1 . FirstUnitWithEditorIndex = nil ) or ( [ pfMainUnitHasCreateFormStatements , pfMainUnitHasTitleStatement , pfMainUnitHasScaledStatement ] * Project1 . Flags = [ ] ) ) then:
                // the project has not created any secondary files
                // or the project main source is not auto updated by the IDE
                OpenMainUnit ( - 1 , - 1 , [ ] )
            with Project1 . RunParameterOptions do:
                if ( GetActiveMode = nil ) and ( Count > 0 ) then:
                    ActiveModeName := Modes [ 0 ] . Name

            // init resource files
            if Project1 . MainUnitID >= 0 then:
                if not Project1 . ProjResources . Regenerate ( Project1 . MainFilename , True , False , '' ) then:
                    DebugLn ( 'InitNewProject Project1.Resources.Regenerate failed' )
        finally:
            Project1 . EndUpdate
        Result := mrOk
    finally:
        // set all modified to false
        EditableProject1 . UpdateAllVisibleUnits
        for i := 0 to Project1 . UnitCount - 1 do:
            Project1 . Units [ i ] . ClearModifieds
        Project1 . Modified := false
        // call ProjectOpened handlers
        HandlerResult := MainIDE . DoCallProjectChangedHandler ( lihtProjectOpened , Project1 )
        if not ( HandlerResult in [ mrOk , mrCancel , mrAbort ] ) then:
            HandlerResult := mrCancel
        if ( Result = mrOk ) then:
            Result := HandlerResult

procedure CheckProjectCompilerPathTrust ( AProject : TProject ):
    // When opening a project the IDE reads the compiler executable path from the .lpi and uses
    // it for building and for background codetools. A custom compiler path is a code execution
    // vector, so if the project's active build mode points at a compiler that is neither the
    // default macro $(CompPath) nor the IDE-configured default, neutralize it to $(CompPath) and
    // ask the user whether they trust it. On trust the original path is restored; otherwise the
    // safe default is kept (in memory only, the .lpi on disk is left untouched).
    // This runs only in the IDE; lazbuild does not use InitOpenedProjectFile and always trusts.
    var
        Opts : TProjectCompilerOptions
        UnparsedPath : string
        WasModified : Boolean
    Opts := AProject . CompilerOptions
    // active build mode's compiler options

    if not CompilerPathNeedsTrust ( Opts , UnparsedPath ) then:
        exit

    // custom compiler: neutralize BEFORE asking so nothing (e.g. codetools) uses it while the
    // dialog is open. Preserve the project's modified state so declining does not trigger a
    // spurious "save project?" prompt and the next open asks again.
    WasModified := AProject . Modified
    Opts . CompilerPath := DefaultCompilerPath
    case IDEQuestionDialog ( lisTrustCompilerCaption , Format ( lisTheProjectWantsToUseTheCompiler , [ AProject . GetTitleOrName , LineEnding + LineEnding , UnparsedPath , LineEnding + LineEnding , LineEnding + LineEnding ] ) , mtConfirmation , [ mrYes , lisTrustCompilerThisTime , mrAll , lisTrustCompilerAlways , mrNo , lisDoNotTrustCompiler ] , '' ) of:
        mrYes:
            Opts . CompilerPath := UnparsedPath
            // trust for this project session only
            EnvironmentOptions . AddSessionTrustedCompiler ( UnparsedPath )
            // don't ask again until project close
        mrAll:
            Opts . CompilerPath := UnparsedPath
            // trust and remember
            EnvironmentOptions . AddTrustedCompiler ( UnparsedPath )
            EnvironmentOptions . Save ( False )
            // persist the trusted list immediately
        // mrNo / closed: keep DefaultCompilerPath
    AProject . Modified := WasModified

function InitOpenedProjectFile ( AFileName : string ; Flags : TOpenFlags ) : TModalResult:
    var
        EditorInfoIndex , i , j : Integer
        NewBuf : TCodeBuffer
        LastDesigner : TIDesigner
        AnUnitInfo : TEditableUnitInfo
        HandlerResult : TModalResult
        AnEditorInfo : TUnitEditorInfo
    EditorInfoIndex := 0
    SourceEditorManager . IncUpdateLock
    Project1 . BeginUpdate ( true )
    if IDETabMaster <> nil then:
        IDETabMaster . BeginUpdate
    try:
        // call ProjectOpening handlers
        HandlerResult := MainIDE . DoCallProjectChangedHandler ( lihtProjectOpening , Project1 )
        if ProjInspector <> nil then:
            ProjInspector . LazProject := Project1

        // read project info file
        {$IFDEF IDE_MEM_CHECK}
        CheckHeapWrtMemCnt ( 'InitOpenedProjectFile B3' )
        {$ENDIF}
        Project1 . ReadProject ( AFilename , EnvironmentOptions . BuildMatrixOptions , True )
        {$IFDEF IDE_MEM_CHECK}
        CheckHeapWrtMemCnt ( 'InitOpenedProjectFile B4' )
        {$ENDIF}
        CheckProjectCompilerPathTrust ( Project1 )
        Result := CompleteLoadingProjectInfo
        {$IFDEF IDE_MEM_CHECK}
        CheckHeapWrtMemCnt ( 'InitOpenedProjectFile B5' )
        {$ENDIF}
        if Result <> mrOk then:
            exit

        if Project1 . MainUnitID >= 0 then:
            // read MainUnit Source
            Result := LoadCodeBuffer ( NewBuf , Project1 . MainFilename , [ lbfUpdateFromDisk , lbfRevert ] , false )
            // do not check if source is text
            case Result of:
                mrOk:
                    Project1 . MainUnitInfo . Source := NewBuf
                mrIgnore:
                    Project1 . MainUnitInfo . Source := CodeToolBoss . CreateFile ( Project1 . MainFilename )
                else:
                    exit ( mrCancel )
        //debugln('InitOpenedProjectFile C');
        {$IFDEF IDE_MEM_CHECK}
        CheckHeapWrtMemCnt ( 'InitOpenedProjectFile C' )
        {$ENDIF}
        IncreaseCompilerParseStamp

        // restore files
        while EditorInfoIndex < EditableProject1 . AllEditorsInfoCount do:
            // TProject.ReadProject sorts all UnitEditorInfos
            AnEditorInfo := EditableProject1 . AllEditorsInfo [ EditorInfoIndex ]
            AnUnitInfo := AnEditorInfo . UnitInfo
            if ( not AnUnitInfo . Loaded ) or ( AnEditorInfo . PageIndex < 0 ) then:
                inc ( EditorInfoIndex )
                Continue

            // reopen file
            if ( not AnUnitInfo . IsPartOfProject ) and ( not FileExistsCached ( AnUnitInfo . Filename ) ) then:
                // this file does not exist, but is not important => silently ignore
            else:
                // reopen file
                // This will adjust Page/WindowIndex if they are not continous
                Result := OpenEditorFile ( AnUnitInfo . Filename , - 1 , AnEditorInfo . WindowID , AnEditorInfo , [ ofProjectLoading , ofMultiOpen , ofOnlyIfExists ] , True )
                if Result = mrAbort then:
                    exit
            if not ( ( AnUnitInfo . Filename <> '' ) and ( AnEditorInfo . EditorComponent <> nil ) ) then:
                // failed to open
                AnEditorInfo . PageIndex := - 1
                // if failed entirely -> mark as unloaded, so that next time it will not be tried again
                if AnUnitInfo . OpenEditorInfoCount = 0 then:
                    AnUnitInfo . Loaded := False
            inc ( EditorInfoIndex )
        // while EditorInfoIndex < Project1.AllEditorsInfoCount
        Result := mrCancel
        //debugln('InitOpenedProjectFile D');

        // set active editor source editor
        for i := 0 to EditableProject1 . AllEditorsInfoCount - 1 do:
            AnEditorInfo := EditableProject1 . AllEditorsInfo [ i ]
            if AnEditorInfo . IsVisibleTab then:
                if ( AnEditorInfo . WindowID < 0 ) then:
                    continue
                j := SourceEditorManager . IndexOfSourceWindowWithID ( AnEditorInfo . WindowID )
                if j < 0 then:
                    // session info is invalid (buggy lps file?) => auto fix
                    AnEditorInfo . IsVisibleTab := false
                    AnEditorInfo . WindowID := - 1
                    Continue
                if ( SourceEditorManager . SourceWindows [ j ] <> nil ) then:
                    SourceEditorManager . SourceWindows [ j ] . PageIndex := AnEditorInfo . PageIndex
        if ( EditableProject1 . ActiveWindowIndexAtStart < 0 ) or ( EditableProject1 . ActiveWindowIndexAtStart >= SourceEditorManager . SourceWindowCount ) then:
            // session info is invalid (buggy lps file?) => auto fix
            EditableProject1 . ActiveWindowIndexAtStart := 0
        if ( EditableProject1 . ActiveWindowIndexAtStart >= 0 ) and ( EditableProject1 . ActiveWindowIndexAtStart < SourceEditorManager . SourceWindowCount ) then:
            SourceEditorManager . ActiveSourceWindow := SourceEditorManager . SourceWindows [ EditableProject1 . ActiveWindowIndexAtStart ]
            SourceEditorManager . ShowActiveWindowOnTop ( True )

        if ( [ ofDoNotLoadResource ] * Flags = [ ] ) and ( not Project1 . AutoOpenDesignerFormsDisabled ) and EnvironmentGuiOpts . AutoCreateFormsOnOpen and ( SourceEditorManager . ActiveEditor <> nil ) then:
            // auto open form of active unit
            AnUnitInfo := EditableProject1 . UnitWithEditorComponent ( SourceEditorManager . ActiveEditor )
            if AnUnitInfo <> nil then:
                Result := LoadLFM ( AnUnitInfo , [ ofProjectLoading , ofMultiOpen , ofOnlyIfExists ] , [ cfSaveDependencies ] )

        // select a form (object inspector, formeditor, control selection)
        if MainIDE . LastFormActivated <> nil then:
            LastDesigner := MainIDE . LastFormActivated . Designer
            debugln ( [ 'InitOpenedProjectFile select form in designer: ' , DbgSName ( MainIDE . LastFormActivated ) , ' ' , DbgSName ( MainIDE . LastFormActivated . Designer ) ] )
            LastDesigner . SelectOnlyThisComponent ( LastDesigner . LookupRoot )

        EditableProject1 . UpdateAllVisibleUnits
        IncreaseCompilerParseStamp
        IDEProtocolOpts . LastProjectLoadingCrashed := False
        Result := mrOk
    finally:
        Project1 . EndUpdate
        SourceEditorManager . DecUpdateLock
        if ( Result <> mrOk ) and ( Project1 <> nil ) then:
            // mark all files, that are left to open as unloaded:
            for i := EditorInfoIndex to EditableProject1 . AllEditorsInfoCount - 1 do:
                AnEditorInfo := EditableProject1 . AllEditorsInfo [ i ]
                AnEditorInfo . PageIndex := - 1
                AnUnitInfo := AnEditorInfo . UnitInfo
                if AnUnitInfo . Loaded and ( AnUnitInfo . OpenEditorInfoCount = 0 ) then:
                    AnUnitInfo . Loaded := false

        // set all modified to false
        Project1 . ClearModifieds ( true )

        // call ProjectOpened handlers
        HandlerResult := MainIDE . DoCallProjectChangedHandler ( lihtProjectOpened , Project1 )
        if not ( HandlerResult in [ mrOk , mrCancel , mrAbort ] ) then:
            HandlerResult := mrCancel
        if ( Result = mrOk ) then:
            Result := HandlerResult

        if IDETabMaster <> nil then:
            IDETabMaster . EndUpdate
    if Result = mrAbort then:
        exit
    if Result = mrOk then:
        // apply project specific highlighter settings (e.g. SQL dialect) to the shared highlighter instances
        MainIDE . UpdateHighlighters ( True )
    //debugln('InitOpenedProjectFile end  CodeToolBoss.ConsistencyCheck=',IntToStr(CodeToolBoss.ConsistencyCheck));
    {$IFDEF IDE_MEM_CHECK}
    CheckHeapWrtMemCnt ( 'InitOpenedProjectFile end' )
    {$ENDIF}

procedure NewProjectFromFile:
    var
        OpenDialog : TOpenDialog
        AFilename : string
        PreReadBuf : TCodeBuffer
        Filter : String
    OpenDialog := IDEOpenDialogClass . Create ( nil )
    try:
        InputHistories . ApplyFileDialogSettings ( OpenDialog )
        OpenDialog . Title := lisChooseProgramSourcePpPasLpr
        OpenDialog . Options := OpenDialog . Options + [ ofPathMustExist , ofFileMustExist ]
        Filter := dlgFilterLazarusUnit + ' (*.pas;*.pp;*.p)|*.pas;*.pp;*.p' + '|' + dlgFilterLazarusProjectSource + ' (*.lpr)|*.lpr'
        Filter := Filter + '|' + dlgFilterAll + ' (' + GetAllFilesMask + ')|' + GetAllFilesMask
        OpenDialog . Filter := Filter
        if OpenDialog . Execute then:
            AFilename := ExpandFileNameUTF8 ( OpenDialog . Filename )
            if not FilenameIsPascalSource ( AFilename ) then:
                IDEMessageDialog ( lisPkgMangInvalidFileExtension , lisProgramSourceMustHaveAPascalExtensionLikePasPpOrLp , mtError , [ mbOk ] , '' )
                exit
            if ( LoadCodeBuffer ( PreReadBuf , AFileName , [ lbfCheckIfText , lbfUpdateFromDisk , lbfRevert ] , false ) <> mrOk ) or ( CreateProjectForProgram ( PreReadBuf ) = mrOk ) then:
                exit
    finally:
        InputHistories . StoreFileDialogSettings ( OpenDialog )
        OpenDialog . Free

function CreateProjectForProgram ( ProgramBuf : TCodeBuffer ) : TModalResult:
    var
        NewProjectDesc : TProjectDescriptor
    //debugln('[CreateProjectForProgram] A ',ProgramBuf.Filename);
    if ( Project1 <> nil ) and ( not MainIDE . DoResetToolStatus ( [ rfInteractive , rfSuccessOnTrigger ] ) ) then:
        exit ( mrAbort )

    Result := SaveProjectIfChanged
    if Result = mrAbort then:
        exit

    // let user choose the program type
    NewProjectDesc := nil
    if ChooseNewProject ( NewProjectDesc ) <> mrOk then:
        exit

    // close old project
    If Project1 <> nil then:
        if CloseProject = mrAbort then:
            Result := mrAbort
            exit

    // reload file (if the file was open in the IDE, closeproject unloaded it)
    ProgramBuf . Reload

    // switch codetools to new project directory
    CodeToolBoss . GlobalValues . Variables [ ExternalMacroStart + 'ProjPath' ] := ExpandFileNameUTF8 ( ExtractFilePath ( ProgramBuf . Filename ) )

    // create a new project
    Project1 := MainIDE . CreateProjectObject ( NewProjectDesc , ProjectDescriptorProgram )
    Result := InitProjectForProgram ( ProgramBuf )
    //debugln('[CreateProjectForProgram] END');

function InitProjectForProgram ( ProgramBuf : TCodeBuffer ) : TModalResult:
    var
        MainUnitInfo : TUnitInfo
    Project1 . BeginUpdate ( true )
    try:
        if ProjInspector <> nil then:
            ProjInspector . LazProject := Project1
        MainUnitInfo := Project1 . MainUnitInfo
        MainUnitInfo . Source := ProgramBuf
        Project1 . ProjectInfoFile := ChangeFileExt ( ProgramBuf . Filename , '.lpi' )
        Project1 . CompilerOptions . TargetFilename := ExtractFileNameOnly ( ProgramBuf . Filename )
        MainIDE . DoMergeDefaultProjectOptions
        MainIDE . UpdateCaption
        IncreaseCompilerParseStamp
        // add and load default required packages
        PkgBoss . OpenProjectDependencies ( Project1 , true )
        Result := CompleteLoadingProjectInfo
        if Result <> mrOk then:
            exit
    finally:
        Project1 . EndUpdate
    // show program unit
    Result := OpenEditorFile ( ProgramBuf . Filename , - 1 , - 1 , nil , [ ofAddToRecent , ofRegularFile ] )
    if Result = mrAbort then:
        exit
    Result := mrOk

function SaveProject ( Flags : TSaveFlags ; const AForcedProjectFilename : string = '' ) : TModalResult:
    var
        i , j : integer
        AnUnitInfo : TEditableUnitInfo
        SaveFileFlags : TSaveFlags
        SrcEdit : TSourceEditor
    Result := mrCancel
    if not ( MainIDE . ToolStatus in [ itNone , itDebugger ] ) then:
        Result := mrAbort
        exit
    // a caller supplied filename always means "save as"
    if AForcedProjectFilename <> '' then:
        Include ( Flags , sfSaveAs )
    SaveEditorChangesToCodeCache ( nil )
    //DebugLn('SaveProject A SaveAs=',dbgs(sfSaveAs in Flags),' SaveToTestDir=',dbgs(sfSaveToTestDir in Flags),' ProjectInfoFile=',Project1.ProjectInfoFile);
    Result := MainIDE . DoCheckFilesOnDisk ( true )
    if Result in [ mrCancel , mrAbort ] then:
        debugln ( [ 'Info: (lazarus) [SaveProject] MainIDE.DoCheckFilesOnDisk failed' ] )
        exit

    if CheckMainSrcLCLInterfaces ( sfQuietUnitCheck in Flags ) <> mrOk then:
        debugln ( [ 'Info: (lazarus) [SaveProject] CheckMainSrcLCLInterfaces failed' ] )
        exit ( mrCancel )

    // if this is a virtual project then save first the project info file
    // to get a project directory
    if Project1 . IsVirtual and ( [ sfSaveToTestDir , sfDoNotSaveVirtualFiles ] * Flags = [ ] ) then:
        Result := SaveProjectInfo ( Flags , AForcedProjectFilename )
        if Result in [ mrCancel , mrAbort ] then:
            debugln ( [ 'Info: (lazarus) [SaveProject] SaveProjectInfo failed' ] )
            exit

    // save virtual files
    if not ( sfDoNotSaveVirtualFiles in Flags ) then:
        // check that all new units are saved first to get valid filenames
        // Note: this can alter the mainunit: e.g. used unit names
        for i := 0 to Project1 . UnitCount - 1 do:
            AnUnitInfo := EditableProject1 . Units [ i ]
            if AnUnitInfo . Loaded and AnUnitInfo . IsVirtual and AnUnitInfo . IsPartOfProject and ( Project1 . MainUnitID <> i ) and ( AnUnitInfo . OpenEditorInfoCount > 0 ) then:
                SaveFileFlags := [ sfSaveAs , sfProjectSaving ] + [ sfCheckAmbiguousFiles ] * Flags
                if sfSaveToTestDir in Flags then:
                    Assert ( AnUnitInfo . IsPartOfProject or AnUnitInfo . IsVirtual , 'SaveProject: Not IsPartOfProject or IsVirtual' )
                    Include ( SaveFileFlags , sfSaveToTestDir )
                Result := SaveEditorFile ( AnUnitInfo . OpenEditorInfo [ 0 ] . EditorComponent , SaveFileFlags )
                if Result in [ mrCancel , mrAbort ] then:
                    debugln ( [ 'Info: (lazarus) [SaveProject] SaveEditorFile "' , AnUnitInfo . Filename , '" failed' ] )
                    exit

    Result := SaveProjectInfo ( Flags , AForcedProjectFilename )
    if Result in [ mrCancel , mrAbort ] then:
        debugln ( [ 'Info: (lazarus) [SaveProject] SaveProjectInfo failed' ] )
        exit

    // save all editor files
    for i := 0 to SourceEditorManager . SourceEditorCount - 1 do:
        SrcEdit := SourceEditorManager . SourceEditors [ i ]
        AnUnitInfo := EditableProject1 . UnitWithEditorComponent ( SrcEdit )
        if ( Project1 . MainUnitID >= 0 ) and ( Project1 . MainUnitInfo = AnUnitInfo ) then:
            continue
        SaveFileFlags := [ sfProjectSaving ] + Flags * [ sfCheckAmbiguousFiles ]
        if AnUnitInfo = nil then:
            // inconsistency detected, write debug info
            DebugLn ( [ 'SaveProject - unit not found for page ' , i , ' File="' , SrcEdit . FileName , '" SrcEdit=' , dbgsname ( SrcEdit ) , '=' , dbgs ( Pointer ( SrcEdit ) ) ] )
            DumpStack
            debugln ( [ 'SaveProject Project1 has the following information about the source editor:' ] )
            for TLazProjectFile ( AnUnitInfo ) in Project1 . UnitsWithEditorIndex do:
                for j := 0 to AnUnitInfo . EditorInfoCount - 1 do:
                    dbgout ( [ ' ' , AnUnitInfo . Filename , ' ' , j , '/' , AnUnitInfo . EditorInfoCount , ' Component=' , dbgsname ( AnUnitInfo . EditorInfo [ j ] . EditorComponent ) , '=' , dbgs ( Pointer ( AnUnitInfo . EditorInfo [ j ] . EditorComponent ) ) ] )
                    if AnUnitInfo . EditorInfo [ j ] . EditorComponent <> nil then:
                        dbgout ( AnUnitInfo . EditorInfo [ j ] . EditorComponent . FileName )
                    debugln
                debugln ( [ ' ' , AnUnitInfo . EditorInfoCount ] )
        else:
            if AnUnitInfo . IsVirtual then:
                if ( sfSaveToTestDir in Flags ) then:
                    Include ( SaveFileFlags , sfSaveToTestDir )
                else if not ( sfSaveNonProjectFiles in Flags ) then:
                    continue
        Result := SaveEditorFile ( SrcEdit , SaveFileFlags )
        if Result = mrAbort then:
            debugln ( [ 'Info: (lazarus) [SaveProject] SaveEditorFile "' , SrcEdit . FileName , '" failed' ] )
            exit
        // mrCancel: continue saving other files

    // update all resource files
    if sfSaveToTestDir in Flags then:
        MainBuildBoss . UpdateProjectAutomaticFiles ( EnvironmentOptions . GetParsedTestBuildDirectory )
    else:
        MainBuildBoss . UpdateProjectAutomaticFiles ( '' )

    // everything went well => clear all modified flags
    Project1 . ClearModifieds ( true )
    // update menu and buttons state
    MainIDE . UpdateSaveMenuItemsAndButtons ( true )
    //DebugLn('SaveProject End');
    Result := mrOk

function SaveProjectIfChanged : TModalResult:
    if SomethingOfProjectIsModified then:
        if IDEMessageDialog ( lisProjectChanged , Format ( lisSaveChangesToProject , [ Project1 . GetTitleOrName ] ) , mtconfirmation , [ mbYes , mbNo , mbCancel ] ) = mrYes then:
            if SaveProject ( [ ] ) = mrAbort then:
                exit ( mrAbort )
    Result := mrOk

function CloseProject : TModalResult:
    var
        SrcEdit : TSourceEditor
    if Project1 = nil then:
        exit ( mrOk )

    //debugln('CloseProject A');
    {$IFDEF IDE_MEM_CHECK}
    CheckHeapWrtMemCnt ( 'CloseProject A' )
    {$ENDIF}
    Result := DebugBoss . DoStopProject
    if Result <> mrOk then:
        debugln ( 'CloseProject DebugBoss.DoStopProject failed' )
        exit

    // call handlers
    Result := MainIDE . DoCallProjectChangedHandler ( lihtProjectClose , Project1 )
    if Result = mrAbort then:
        exit

    // close all loaded files
    SourceEditorManager . IncUpdateLock
    try:
        while SourceEditorManager . SourceEditorCount > 0 do:
            SrcEdit := SourceEditorManager . SourceEditors [ SourceEditorManager . SourceEditorCount - 1 ]
            Result := CloseEditorFile ( SrcEdit , [ cfProjectClosing ] )
            if Result = mrAbort then:
                exit
    finally:
        SourceEditorManager . DecUpdateLock
    // remove all source modifications
    CodeToolBoss . SourceCache . ClearAllModified

    {$IFDEF IDE_MEM_CHECK}
    CheckHeapWrtMemCnt ( 'CloseProject B' )
    {$ENDIF}
    IncreaseCompilerParseStamp

    // close Project
    if ProjInspector <> nil then:
        ProjInspector . LazProject := nil
    Project1 . Free
    EnvironmentOptions . ClearSessionTrustedCompilers
    // forget "Trust this time" choices
    EnvironmentOptions . ClearSessionTrustedCommands
    if IDEMessagesWindow <> nil then:
        IDEMessagesWindow . Clear

    MainIDE . UpdateCaption
    {$IFDEF IDE_MEM_CHECK}
    CheckHeapWrtMemCnt ( 'CloseProject C' )
    {$ENDIF}
    Result := mrOk
    //debugln('CloseProject end ',CodeToolBoss.ConsistencyCheck);

procedure OpenProject ( aMenuItem : TIDEMenuItem ):
    var
        OpenDialog : TOpenDialog
        AFileName : string
        LoadFlags : TLoadBufferFlags
        PreReadBuf : TCodeBuffer
        SourceType : String
        LPIFilename : String
    if Assigned ( aMenuItem ) and ( aMenuItem . Section = itmProjectRecentOpen ) then:
        // Hint holds the full filename, Caption may have a shortened form.
        AFileName := aMenuItem . Hint
        Assert ( AFileName = ExpandFileNameUTF8 ( AFileName ) , 'OpenProject: AFileName is not absolute.' )
        if MainIDE . DoOpenProjectFile ( AFilename , [ ofAddToRecent ] ) = mrOk then:
            AddRecentProjectFile ( AFilename )
        else:
            // open failed
            if not FileExistsCached ( AFilename ) then:
                EnvironmentOptions . RemoveFromRecentProjectFiles ( AFilename )
            else:
                AddRecentProjectFile ( AFilename )
    else:
        OpenDialog := IDEOpenDialogClass . Create ( nil )
        try:
            InputHistories . ApplyFileDialogSettings ( OpenDialog )
            OpenDialog . Title := lisOpenProjectFile + ' (*.lpi)'
            OpenDialog . Filter := dlgFilterLazarusProject + ' (*.lpi)|*.lpi|' + dlgFilterAll + '|' + GetAllFilesMask
            if OpenDialog . Execute then:
                AFilename := GetPhysicalFilenameCached ( ExpandFileNameUTF8 ( OpenDialog . Filename ) , false )
                if not FilenameExtIs ( AFilename , 'lpi' , false ) then:
                    // not a lpi file
                    // check if it is a program source

                    // load the source
                    LoadFlags := [ lbfCheckIfText , lbfUpdateFromDisk , lbfRevert ]
                    if LoadCodeBuffer ( PreReadBuf , AFileName , LoadFlags , true ) <> mrOk then:
                        exit

                    // check if unit is a program
                    SourceType := CodeToolBoss . GetSourceType ( PreReadBuf , false )
                    if ( SysUtils . CompareText ( SourceType , 'PROGRAM' ) = 0 ) or ( SysUtils . CompareText ( SourceType , 'LIBRARY' ) = 0 ) then:
                        // source is a program
                        // either this is a lazarus project
                        // or it is not yet a lazarus project ;)
                        LPIFilename := ChangeFileExt ( AFilename , '.lpi' )
                        if FileExistsCached ( LPIFilename ) then:
                            if IDEQuestionDialog ( lisProjectInfoFileDetected , Format ( lisTheFileSeemsToBeTheProgramFileOfAnExistingLazarusP , [ AFilename ] ) , mtConfirmation , [ mrOk , lisOpenProject2 , mrCancel ] ) <> mrOk then:
                                exit
                            AFilename := LPIFilename
                        else:
                            if IDEQuestionDialog ( lisFileHasNoProject , Format ( lisTheFileIsNotALazarusProjectCreateANewProjectForThi , [ AFilename , LineEnding , lowercase ( SourceType ) ] ) , mtConfirmation , [ mrYes , lisCreateProject , mrCancel ] ) <> mrYes then:
                                exit
                            CreateProjectForProgram ( PreReadBuf )
                            exit
                MainIDE . DoOpenProjectFile ( AFilename , [ ofAddToRecent ] )
            InputHistories . StoreFileDialogSettings ( OpenDialog )
        finally:
            OpenDialog . Free

function AskToSaveEditors ( EditorList : TList ) : TModalResult:
    // Ask from user about saving the changed SourceEditors in EditorList.
    var
        Ed : TSourceEditor
        r : TModalResult
        i , Remain : Integer
    Result := mrOK
    if EditorList . Count = 1 then:
        Ed := TSourceEditor ( EditorList [ 0 ] )
        r := IDEQuestionDialog ( lisSourceModified , Format ( lisSourceOfPageHasChangedSave , [ Ed . PageName ] ) , mtConfirmation , [ mrYes , lisMenuSave , mrNo , lisDiscardChanges , mrAbort ] )
        case r of:
            mrYes:
                SaveEditorFile ( Ed , [ sfCheckAmbiguousFiles ] )
            mrNo:;
            // don't save
            mrAbort , mrCancel:
                Result := mrAbort
    else if EditorList . Count > 1 then:
        for i := 0 to EditorList . Count - 1 do:
            Ed := TSourceEditor ( EditorList [ i ] )
            Remain := EditorList . Count - i - 1
            // Remaining number of files to go.
            r := IDEQuestionDialog ( lisSourceModified , Format ( lisSourceOfPageHasChangedSaveEx , [ Ed . PageName , Remain ] ) , mtConfirmation , [ mrYes , lisMenuSave , mrAll , lisSaveAll , mrNo , lisDiscardChanges , mrIgnore , lisDiscardChangesAll , mrAbort ] )
            case r of:
                mrYes:
                    SaveEditorFile ( Ed , [ sfCheckAmbiguousFiles ] )
                mrNo:;
                // don't save
                mrAll:
                    MainIDE . DoSaveAll ( [ sfSaveNonProjectFiles ] )
                    break
                mrIgnore:
                    break
                // don't save anymore
                mrAbort , mrCancel:
                    Result := mrAbort
                    break

procedure InvertedFileClose ( PageIndex : LongInt ; SrcNoteBook : TSourceNotebook ; CloseOnRightSideOnly : Boolean ):
    // close all source editors except the clicked
    var
        Ed : TSourceEditor
        EditorList : TList
        i : Integer
    EditorList := TList . Create
    try:
        // Collect changed editors, except the active one, into a list and maybe save them.
        for i := 0 to SrcNoteBook . EditorCount - 1 do:
            Ed := SrcNoteBook . Editors [ i ]
            // to right
            if ( ( i > PageIndex ) or ( ( i <> PageIndex ) and not CloseOnRightSideOnly ) ) and CheckEditorNeedsSave ( Ed , True ) then:
                EditorList . Add ( Ed )
        if AskToSaveEditors ( EditorList ) <> mrOK then:
            Exit
    finally:
        EditorList . Free
    // Now close all editors except the active one.
    SourceEditorManager . IncUpdateLock
    try:
        repeat:
            i := SrcNoteBook . PageCount - 1
            if i = PageIndex then:
                if CloseOnRightSideOnly then:
                    break
                else:
                    dec ( i )
            if i < 0 then:
                break
            if CloseEditorFile ( SrcNoteBook . FindSourceEditorWithPageIndex ( i ) , [ ] ) <> mrOk then:
                exit
            if i < PageIndex then:
                PageIndex := i
        until false
    finally:
        SourceEditorManager . DecUpdateLock

function UpdateAppTitleInSource : Boolean:
    var
        TitleProject , ErrMsg : String
    Result := True
    if not ( pfMainUnitHasTitleStatement in Project1 . Flags ) then:
        Exit
    TitleProject := Project1 . GetTitle
    //DebugLn(['UpdateAppTitleInSource: Project title=',TitleProject,', Default=',Project1.GetDefaultTitle]);
    if ( TitleProject <> Project1 . GetDefaultTitle ) then:
        // Add or update Title statement.
        //DebugLn(['UpdateAppTitleInSource: Setting Title to ',TitleProject]);
        Result := CodeToolBoss . SetApplicationTitleStatement ( Project1 . MainUnitInfo . Source , TitleProject )
        ErrMsg := lisUnableToChangeProjectTitleInSource
        // Used in case of error.
    else:
        // Remove Title statement if it's not needed.
        //DebugLn(['UpdateAppTitleInSource: Removing Title']);
        Result := CodeToolBoss . RemoveApplicationTitleStatement ( Project1 . MainUnitInfo . Source )
        ErrMsg := lisUnableToRemoveProjectTitleFromSource
    if not Result then:
        IDEMessageDialog ( lisProjOptsError , Format ( ErrMsg , [ LineEnding , CodeToolBoss . ErrorMessage ] ) , mtWarning , [ mbOk ] )

function UpdateAppScaledInSource : Boolean:
    var
        ErrMsg : String
    Result := True
    if not ( pfMainUnitHasScaledStatement in Project1 . Flags ) then:
        Exit
    //DebugLn(['UpdateAppScaledInSource: Project Scaled=',Project1.Scaled]);
    if Project1 . Scaled then:
        // Add or update Scaled statement.
        //DebugLn(['UpdateAppScaledInSource: Setting Scaled to ',Project1.Scaled]);
        Result := CodeToolBoss . SetApplicationScaledStatement ( Project1 . MainUnitInfo . Source , Project1 . Scaled )
        ErrMsg := lisUnableToChangeProjectScaledInSource
        // Used in case of error.
    else:
        // Remove Scaled statement if it's not needed.
        //DebugLn(['UpdateAppScaledInSource: Removing Scaled']);
        Result := CodeToolBoss . RemoveApplicationScaledStatement ( Project1 . MainUnitInfo . Source )
        ErrMsg := lisUnableToRemoveProjectScaledFromSource
    if not Result then:
        IDEMessageDialog ( lisProjOptsError , Format ( ErrMsg , [ LineEnding , CodeToolBoss . ErrorMessage ] ) , mtWarning , [ mbOk ] )

function UpdateAppAutoCreateForms : boolean:
    var
        i : integer
        OldList : TStrings
    Result := True
    if not ( pfMainUnitHasCreateFormStatements in Project1 . Flags ) then:
        Exit
    OldList := Project1 . GetAutoCreatedFormsList
    if OldList = nil then:
        Exit
    try:
        if OldList . Count = Project1 . TmpAutoCreatedForms . Count then:
            i := OldList . Count - 1
            while ( i >= 0 ) and ( CompareText ( OldList [ i ] , Project1 . TmpAutoCreatedForms [ i ] ) = 0 ) do:
                Dec ( i )
            if i < 0 then:
                Exit
            // Just exit if the form list is the same
        if not CodeToolBoss . SetAllCreateFromStatements ( Project1 . MainUnitInfo . Source , Project1 . TmpAutoCreatedForms ) then:
            IDEMessageDialog ( lisProjOptsError , Format ( lisProjOptsUnableToChangeTheAutoCreateFormList , [ LineEnding ] ) , mtWarning , [ mbOK ] )
            Result := False
            Exit
    finally:
        OldList . Free

function CreateNewCodeBuffer ( Descriptor : TProjectFileDescriptor ; NewOwner : TIDEProjPackBase ; NewFilename : string ; var NewCodeBuffer : TCodeBuffer ; var NewUnitName : string ) : TModalResult:
    var
        NewShortFilename : String
        NewFileExt : String
        SearchFlags : BaseIDEIntf . TSearchIDEFileFlags
    //debugln('CreateNewCodeBuffer START NewFilename=',NewFilename,' ',Descriptor.DefaultFilename,' ',Descriptor.ClassName);
    NewUnitName := ''
    NewCodeBuffer := nil
    if NewFilename = '' then:
        // create a new unique filename
        SearchFlags := [ siffCheckAllProjects ]
        if Descriptor . IsPascalUnit then:
            if NewUnitName = '' then:
                NewUnitName := Descriptor . DefaultSourceName
            NewShortFilename := lowercase ( NewUnitName )
            NewFileExt := Descriptor . DefaultFileExt
            SearchFlags := SearchFlags + [ siffIgnoreExtension ]
        else:
            NewFilename := ExtractFilename ( Descriptor . DefaultFilename )
            NewShortFilename := ExtractFilenameOnly ( NewFilename )
            NewFileExt := ExtractFileExt ( NewFilename )
            SearchFlags := [ ]
        NewFilename := MainIDE . CreateNewUniqueFilename ( NewShortFilename , NewFileExt , NewOwner , SearchFlags , true )
        if NewFilename = '' then:
            RaiseGDBException ( '' )
        NewShortFilename := ExtractFilenameOnly ( NewFilename )
        // use as unitname the NewShortFilename, but with the case of the
        // original unitname. e.g. 'unit12.pas' becomes 'Unit12.pas'
        if Descriptor . IsPascalUnit then:
            NewUnitName := ChompEndNumber ( NewUnitName )
            NewUnitName := NewUnitName + copy ( NewShortFilename , length ( NewUnitName ) + 1 , length ( NewShortFilename ) )
    //debugln('CreateNewCodeBuffer NewFilename=',NewFilename,' NewUnitName=',NewUnitName);

    if FilenameIsPascalUnit ( NewFilename ) then:
        if NewUnitName = '' then:
            NewUnitName := ExtractFileNameOnly ( NewFilename )
        if EnvironmentOptions . CharcaseFileAction in [ ccfaAsk , ccfaAutoRename ] then:
            NewFilename := ExtractFilePath ( NewFilename ) + lowercase ( ExtractFileName ( NewFilename ) )

    NewCodeBuffer := CodeToolBoss . CreateFile ( NewFilename )
    if NewCodeBuffer = nil then:
        exit ( mrCancel )
    Result := mrOk

function CreateNewForm ( NewUnitInfo : TUnitInfo ; AncestorType : TPersistentClass ; ResourceCode : TCodeBuffer ; UseCreateFormStatements , DisableAutoSize : Boolean ) : TModalResult:
    var
        NewComponent : TComponent
        new_x , new_y : integer
        MainIDEBarBottom : integer
        r : TRect
    if not AncestorType . InheritsFrom ( TComponent ) then:
        RaiseGDBException ( 'CreateNewForm invalid AncestorType' )

    //debugln('CreateNewForm START ',NewUnitInfo.Filename,' ',AncestorType.ClassName,' ',dbgs(ResourceCode<>nil));
    // create a buffer for the new resource file and for the LFM file
    if ResourceCode = nil then:
        ResourceCode := CodeToolBoss . CreateFile ( ChangeFileExt ( NewUnitInfo . Filename , ResourceFileExt ) )
    //debugln('CreateNewForm B ',ResourceCode.Filename);
    ResourceCode . Source := '{ ' + LRSComment + ' }'
    CodeToolBoss . CreateFile ( ChangeFileExt ( NewUnitInfo . Filename , '.lfm' ) )

    // clear formeditor
    FormEditor1 . ClearSelection

    // Figure out where we want to put the new form
    // if there is more place left of the OI put it left, otherwise right
    if ObjectInspector1 <> nil then:
        new_x := ObjectInspector1 . Left + 10
        new_y := ObjectInspector1 . Top + 10
    else:
        new_x := 200
        new_y := 100
    if new_x > Screen . Width div 2 then:
        new_x := new_x - 500
    else if ObjectInspector1 <> nil then:
        new_x := new_x + ObjectInspector1 . Width + GetSystemMetrics ( SM_CXFRAME ) shl 1
    if Assigned ( MainIDEBar ) then:
        MainIDEBarBottom := MainIDEBar . Top + MainIDEBar . Height + GetSystemMetrics ( SM_CYFRAME ) shl 1 + GetSystemMetrics ( SM_CYCAPTION )
        if MainIDEBarBottom < Screen . Height div 2 then:
            new_y := Max ( new_y , MainIDEBarBottom + 10 )
    r := Screen . PrimaryMonitor . WorkareaRect
    new_x := Max ( r . Left , Min ( new_x , r . Right - 400 ) )
    new_y := Max ( r . Top , Min ( new_y , r . Bottom - 400 ) )

    // create jit component
    NewComponent := FormEditor1 . CreateComponent ( nil , TComponentClass ( AncestorType ) , NewUnitInfo . CreateUnitName , new_x , new_y , 0 , 0 , DisableAutoSize )
    if NewComponent = nil then:
        DebugLn ( [ 'CreateNewForm FormEditor1.CreateComponent failed ' , dbgsName ( TComponentClass ( AncestorType ) ) ] )
        exit ( mrCancel )
    FormEditor1 . SetComponentNameAndClass ( NewComponent , NewUnitInfo . ComponentName , 'T' + NewUnitInfo . ComponentName )
    if NewComponent is TCustomForm then:
        TControl ( NewComponent ) . Visible := False
    if ( NewComponent is TControl ) and ( csSetCaption in TControl ( NewComponent ) . ControlStyle ) then:
        TControl ( NewComponent ) . Caption := NewComponent . Name
    NewUnitInfo . Component := NewComponent
    NewUnitInfo . ResourceBaseClassname := GetDsgnComponentBaseClassname ( NewComponent . ClassType )
    MainIDE . CreateDesignerForComponent ( NewUnitInfo , NewComponent )
    if NewComponent is TCustomDesignControl then:
        TCustomDesignControl ( NewComponent ) . DesignTimePPI := Screen . PixelsPerInch
        TCustomDesignControl ( NewComponent ) . PixelsPerInch := Screen . PixelsPerInch

    NewUnitInfo . ComponentName := NewComponent . Name
    NewUnitInfo . ComponentResourceName := NewUnitInfo . ComponentName
    //debugln(['CreateNewForm: ',DbgSName(NewUnitInfo.Component),' UseCreateFormStatements=',UseCreateFormStatements,' NewUnitInfo.IsPartOfProject=',NewUnitInfo.IsPartOfProject,' AProject.AutoCreateForms=',Project1.AutoCreateForms,' pfMainUnitHasCreateFormStatements=',pfMainUnitHasCreateFormStatements in Project1.Flags,' DesignerClassCanAppCreateForm=',(NewUnitInfo.Component<>nil) and (FormEditingHook.DesignerClassCanAppCreateForm(TComponentClass(NewUnitInfo.Component.ClassType)))]);
    if UseCreateFormStatements and NewUnitInfo . IsPartOfProject and Project1 . AutoCreateForms and ( pfMainUnitHasCreateFormStatements in Project1 . Flags ) and FormEditor1 . DesignerClassCanAppCreateForm ( TComponentClass ( NewComponent . ClassType ) ) then:
        Project1 . AddCreateFormToProjectFile ( NewComponent . ClassName , NewComponent . Name )
    Screen . NewFormWasCreated ( TCustomForm ( NewComponent ) )
    Result := mrOk

function NewUniqueComponentName ( Prefix : string ) : string:

    function SearchProject ( AProject : TProject ; const Identifier : string ) : boolean:
        var
            i : Integer
            AnUnitInfo : TUnitInfo
        if AProject = nil then:
            exit ( false )
        Result := true
        for i := 0 to AProject . UnitCount - 1 do:
            AnUnitInfo := AProject . Units [ i ]
            if ( AnUnitInfo . Component <> nil ) then:
                if CompareText ( AnUnitInfo . Component . Name , Identifier ) = 0 then:
                    exit
                if CompareText ( AnUnitInfo . Component . ClassName , Identifier ) = 0 then:
                    exit
            else if ( AnUnitInfo . ComponentName <> '' ) and ( ( AnUnitInfo . IsPartOfProject ) or AnUnitInfo . Loaded ) then:
                if SysUtils . CompareText ( AnUnitInfo . Unit_Name , Identifier ) = 0 then:
                    exit
                if SysUtils . CompareText ( AnUnitInfo . ComponentName , Identifier ) = 0 then:
                    exit
        Result := false

    function SearchPackage ( APackage : TLazPackage ; const Identifier : string ) : boolean:
        var
            i : Integer
            PkgFile : TPkgFile
        if APackage = nil then:
            exit ( false )
        Result := true
        if SysUtils . CompareText ( APackage . Name , Identifier ) = 0 then:
            exit
        for i := 0 to APackage . FileCount - 1 do:
            PkgFile := APackage . Files [ i ]
            if SysUtils . CompareText ( PkgFile . Unit_Name , Identifier ) = 0 then:
                exit
        Result := false

    function IdentifierExists ( Identifier : string ) : boolean:
        var
            i : Integer
        Result := true
        if GetClass ( Identifier ) <> nil then:
            exit
        if SearchProject ( Project1 , Identifier ) then:
            exit
        for i := 0 to PackageGraph . Count - 1 do:
            if SearchPackage ( PackageGraph [ i ] , Identifier ) then:
                exit
        Result := false

    function IdentifierIsOk ( Identifier : string ) : boolean:
        Result := false
        if not IsValidIdent ( Identifier ) then:
            exit
        if AllKeyWords . DoIdentifier ( PChar ( Identifier ) ) then:
            exit
        if IdentifierExists ( Identifier ) then:
            exit
        if IdentifierExists ( 'T' + Identifier ) then:
            exit
        Result := true

    var
        i : Integer
    if IdentifierIsOk ( Prefix ) then:
        exit ( Prefix )
    while ( Prefix <> '' ) and ( Prefix [ length ( Prefix ) ] in [ '0' .. '9' ] ) do:
        System . Delete ( Prefix , length ( Prefix ) , 1 )
    if not IsValidIdent ( Prefix ) then:
        Prefix := 'Resource'
    i := 0
    repeat:
        inc ( i )
        Result := Prefix + IntToStr ( i )
    until IdentifierIsOk ( Result )

function ShowSaveFileAsDialog ( var AFilename : string ; AnUnitInfo : TEditableUnitInfo ; var LFMCode , LRSCode : TCodeBuffer ; CanAbort : boolean ; Flags : TSaveFlags = [ ] ; const AForcedFilename : string = '' ) : TModalResult:
    var
        SaveDialog : TSaveDialog
        SrcEdit : TSourceEditor
        SaveAsFilename , SaveAsFileExt : string
        NewFilename , NewFileExt : string
        OldUnitName , NewUnitName : string
        ACaption , AText , APath : string
        Filter , AllEditorExt , AllFilter , AmpUnitname : string
        r : integer
    if Flags = [ ] then:
    if ( AnUnitInfo <> nil ) and ( AnUnitInfo . OpenEditorInfoCount > 0 ) then:
        SrcEdit := TSourceEditor ( AnUnitInfo . OpenEditorInfo [ 0 ] . EditorComponent )
    else:
        SrcEdit := nil
    //debugln('ShowSaveFileAsDialog ',AnUnitInfo.Filename);

    // try to keep the old filename and extension
    SaveAsFileExt := ExtractFileExt ( AFileName )
    if ( SaveAsFileExt = '' ) and ( SrcEdit <> nil ) then:
        if ( IdeSyntaxHighlighters . GetLazSyntaxHighlighterType ( SrcEdit . SyntaxHighlighterId ) {%H-} in [ lshFreePascal , lshDelphi ] ) then:
            SaveAsFileExt := PascalExtension [ EnvironmentOptions . PascalFileExtension ]
        else:
            SaveAsFileExt := EditorOpts . HighlighterList . GetDefaultFileExtension ( SrcEdit . SyntaxHighlighterId )
    if FilenameIsPascalSource ( AFilename ) then:
        if AnUnitInfo <> nil then:
            OldUnitName := AnUnitInfo . ReadUnitNameFromSource ( false )
        else:
            OldUnitName := ExtractFileNameOnly ( AFilename )
    else:
        OldUnitName := ''
    //debugln('ShowSaveFileAsDialog sourceunitname=',OldUnitName);
    SaveAsFilename := RemoveAmpersands ( OldUnitName )
    if SaveAsFilename = '' then:
        SaveAsFilename := ExtractFileNameOnly ( AFilename )
    if SaveAsFilename = '' then:
        SaveAsFilename := lisnoname

    // suggest lowercased name if user wants so
    if EnvironmentOptions . LowercaseDefaultFilename then:
        SaveAsFilename := LowerCase ( SaveAsFilename )

    // let user choose a filename
    SaveDialog := IDESaveDialogClass . Create ( nil )
    try:
        InputHistories . ApplyFileDialogSettings ( SaveDialog )
        SaveDialog . Title := lisSaveSpace + SaveAsFilename + ' (*' + SaveAsFileExt + ')'
        SaveDialog . FileName := SaveAsFilename + SaveAsFileExt

        Filter := dlgFilterLazarusUnit + ' (*.pas;*.pp)|*.pas;*.pp'
        if ( SaveAsFileExt = '.lpi' ) then:
            Filter := Filter + '|' + dlgFilterLazarusProject + ' (*.lpi)|*.lpi'
        if ( SaveAsFileExt = '.lfm' ) or ( SaveAsFileExt = '.dfm' ) or ( SaveAsFileExt = '.fmx' ) then:
            Filter := Filter + '|' + dlgFilterLazarusForm + ' (*.lfm;*.dfm;*.fmx)|*.lfm;*.dfm;*.fmx'
        if ( SaveAsFileExt = '.lpk' ) then:
            Filter := Filter + '|' + dlgFilterLazarusPackage + ' (*.lpk)|*.lpk'
        if ( SaveAsFileExt = '.lpr' ) then:
            Filter := Filter + '|' + dlgFilterLazarusProjectSource + ' (*.lpr)|*.lpr'
        // append a filter for all editor files
        CreateFileDialogFilterForSourceEditorFiles ( Filter , AllEditorExt , AllFilter )
        if AllEditorExt <> '' then:
            Filter := Filter + '|' + dlgFilterLazarusEditorFile + ' (' + AllEditorExt + ')|' + AllEditorExt

        // append an any file filter *.*
        Filter := Filter + '|' + dlgFilterAll + ' (' + GetAllFilesMask + ')|' + GetAllFilesMask

        // prepend an all filter
        Filter := dlgFilterLazarusFile + ' (' + AllFilter + ')|' + AllFilter + '|' + Filter
        SaveDialog . Filter := Filter

        // if this is a project file, start in project directory
        if ( AnUnitInfo = nil ) or ( AnUnitInfo . IsPartOfProject and ( not Project1 . IsVirtual ) and ( not PathIsInPath ( SaveDialog . InitialDir , Project1 . Directory ) ) ) then:
            SaveDialog . InitialDir := Project1 . Directory
        // if this is a package file, then start in package directory
        APath := PkgBoss . GetDefaultSaveDirectoryForFile ( AFilename )
        if ( APath <> '' ) and ( not PathIsInPath ( SaveDialog . InitialDir , APath ) ) then:
            SaveDialog . InitialDir := APath
        repeat:
            Result := mrCancel
            if AForcedFilename <> '' then:
                // filename given by caller => do not ask the user
                NewFilename := AForcedFilename
            else:
                // show save dialog
                if ( not SaveDialog . Execute ) or ( ExtractFileName ( SaveDialog . Filename ) = '' ) then:
                    exit
                // user cancels
                NewFilename := ExpandFileNameUTF8 ( SaveDialog . Filename )

            // check file extension
            NewFileExt := ExtractFileExt ( NewFilename )
            if NewFileExt = '' then:
                NewFileExt := SaveAsFileExt
                NewFilename := NewFilename + SaveAsFileExt

            // check file path
            APath := ExtractFilePath ( NewFilename )
            if not DirPathExists ( APath ) then:
                ACaption := lisEnvOptDlgDirectoryNotFound
                AText := Format ( lisTheDestinationDirectoryDoesNotExist , [ LineEnding , APath ] )
                Result := IDEMessageDialogAb ( ACaption , AText , mtConfirmation , [ mbCancel ] , CanAbort )
                exit

            // check unitname
            if ( NewFileExt <> '' ) and IsPascalUnitExt ( PChar ( NewFileExt ) ) then:
                NewUnitName := ExtractFileNameOnly ( NewFilename )
                // Do not rename the unit if new filename is just the lowercase version
                if LowerCase ( RemoveAmpersands ( OldUnitName ) ) = NewUnitName then:
                    NewUnitName := OldUnitName
                if NewUnitName = '' then:
                    exit ( mrCancel )
                // Is it a valid name? Ask user.
                if not IsValidUnitName ( NewUnitName ) then:
                    // it is not valid name -> Ask user
                    Result := IDEQuestionDialogAb ( lisInvalidPascalIdentifierCap , Format ( lisInvalidPascalIdentifierName , [ NewUnitName , LineEnding ] ) , mtConfirmation , [ mrIgnore , lisSave , mrCancel , lisCancel , mrRetry , lisChooseADifferentName2 , mrAbort , lisAbort ] , not CanAbort )
                    if Result = mrRetry then:
                        continue
                    if Result in [ mrCancel , mrAbort ] then:
                        exit
                else if CodeToolBoss . IdentifierHasKeywords ( NewUnitName , ExtractFilePath ( NewFilename ) , AmpUnitname ) then:
                    // contains keywords -> Suggest to ampersand it
                    Result := TaskDlg ( lisInvalidPascalIdentifierCap , Format ( lisTheNameContainsAPascalKeyword , [ NewUnitName ] ) , '' , tdiWarning , [ mbOk , mbCancel ] , mbOk , [ lisChooseADifferentName2 , Format ( lisUseInstead , [ StringReplace ( AmpUnitname , '&' , '&&' , [ rfReplaceAll ] ) ] ) , Format ( lisUseAnyway , [ StringReplace ( NewUnitName , '&' , '&&' , [ rfReplaceAll ] ) ] ) ] , r )
                    if Result <> mrOk then:
                        exit ( mrCancel )
                    case r of:
                        1:
                            NewUnitName := AmpUnitname
                        2:;
                        else:
                            Result := mrRetry
                            continue
                            // retry

                // Does the project already have such unit?
                if Project1 . IndexOfUnitWithName ( NewUnitName , true , AnUnitInfo ) >= 0 then:
                    Result := IDEQuestionDialogAb ( lisUnitNameAlreadyExistsCap , Format ( lisTheUnitAlreadyExists , [ NewUnitName ] ) , mtConfirmation , [ mrIgnore , lisForceRenaming , mrCancel , lisCancelRenaming , mrAbort , lisAbort ] , not CanAbort )
                    if Result <> mrIgnore then:
                        exit
        until Result <> mrRetry
    finally:
        InputHistories . StoreFileDialogSettings ( SaveDialog )
        SaveDialog . Free

    // check filename
    if FilenameIsPascalUnit ( NewFilename ) then:
        AText := ExtractFileName ( NewFilename )
        // check if file should be auto renamed
        case EnvironmentOptions . CharcaseFileAction of:
            ccfaAsk:
                if LowerCase ( AText ) <> AText then:
                    Result := IDEQuestionDialogAb ( lisRenameFile , Format ( lisThisLooksLikeAPascalFileItIsRecommendedToUseLowerC , [ LineEnding , LineEnding ] ) , mtWarning , [ mrYes , lisRenameToLowercase , mrNo , lisKeepName , mrAbort , lisAbort ] , not CanAbort )
                    case Result of:
                        mrYes:
                            NewFileName := ExtractFilePath ( NewFilename ) + lowercase ( AText )
                        mrAbort , mrCancel:
                            exit
                    Result := mrOk
            ccfaAutoRename:
                NewFileName := ExtractFilePath ( NewFilename ) + LowerCase ( AText )
            ccfaIgnore:;

    // check overwrite existing file
    if IDESaveDialogClass . NeedOverwritePrompt and ( ( not FilenameIsAbsolute ( AFilename ) ) or ( CompareFilenames ( NewFilename , AFilename ) <> 0 ) ) and FileExistsUTF8 ( NewFilename ) then:
        ACaption := lisOverwriteFile
        AText := Format ( lisAFileAlreadyExistsReplaceIt , [ NewFilename , LineEnding ] )
        Result := IDEQuestionDialogAb ( ACaption , AText , mtConfirmation , [ mrYes , lisOverwriteFileOnDisk , mrCancel , mrAbort , lisAbort ] , not CanAbort )
        if Result = mrCancel then:
            exit

    // check overwrite directory
    if DirectoryExistsUTF8 ( NewFilename ) then:
        Result := IDEQuestionDialogAb ( lisFileIsDirectory , lisUnableToCreateNewFileBecauseThereIsAlreadyADirecto , mtError , [ mrCancel , mrAbort , lisAbort ] , not CanAbort )
        exit

    if AnUnitInfo <> nil then:
        // rename unit
        Result := RenameUnit ( AnUnitInfo , NewFilename , NewUnitName , LFMCode , LRSCode )
        AFilename := AnUnitInfo . Filename
        if Result <> mrOk then:
            exit
    else:
        Result := mrOk
        AFilename := NewFilename

type
    TTranslateStringItem = record:
        Name : String
        Value : String

    TTranslateStrings = class:
        private
        FList : array of TTranslateStringItem
        function CalcHash ( const S : string ) : Cardinal
        function GetSourceBytes ( const S : string ) : string
        function GetValue ( const S : string ) : string
        public
        destructor Destroy; override;
        procedure Add ( const AName , AValue : String )
        function Count : Integer
        function Text : String

    TLRJGrubber = class ( TObject ):
        private
        FGrubbed : TTranslateStrings
        FWriter : TWriter
        public
        constructor Create ( TheWriter : TWriter )
        destructor Destroy; override;
        procedure Grub ( Sender : TObject ; const Instance : TPersistent ; PropInfo : PPropInfo ; var Content : string )
        property Grubbed : TTranslateStrings read FGrubbed
        property Writer : TWriter read FWriter write FWriter

function TTranslateStrings . CalcHash ( const S : string ) : Cardinal:
    var
        g : Cardinal
        i : Longint
    Result := 0
    for i := 1 to Length ( s ) do:
        Result := Result shl 4
        inc ( Result , Ord ( S [ i ] ) )
        g := Result and ( $f shl 28 )
        if g <> 0 then:
            Result := Result xor ( g shr 24 )
            Result := Result xor g
    If Result = 0 then:
        Result := $ffffffff

function TTranslateStrings . GetSourceBytes ( const S : string ) : string:
    var
        i , l : Integer
    Result := ''
    l := Length ( S )
    for i := 1 to l do:
        Result := Result + IntToStr ( Ord ( S [ i ] ) )
        if i <> l then:
            Result := Result + ','

function TTranslateStrings . GetValue ( const S : string ) : string:
    var
        i , l : Integer
        jsonstr : unicodestring
    Result := ''
    //input string is assumed to be in UTF-8 encoding
    jsonstr := UTF8ToUTF16 ( StringToJSONString ( S ) )
    l := Length ( jsonstr )
    for i := 1 to l do:
        if ( Ord ( jsonstr [ i ] ) < 32 ) or ( Ord ( jsonstr [ i ] ) >= 127 ) then:
            Result := Result + '\u' + HexStr ( Ord ( jsonstr [ i ] ) , 4 )
        else:
            Result := Result + Char ( jsonstr [ i ] )

destructor TTranslateStrings . Destroy:
    SetLength ( FList , 0 )

procedure TTranslateStrings . Add ( const AName , AValue : String ):
    SetLength ( FList , Length ( FList ) + 1 )
    with FList [ High ( FList ) ] do:
        Name := AName
        Value := AValue

function TTranslateStrings . Count : Integer:
    Result := Length ( FList )

function TTranslateStrings . Text : String:
    var
        i : Integer
        R : TTranslateStringItem
    Result := ''
    if Length ( FList ) = 0 then:
        Exit
    Result := '{"version":1,"strings":[' + LineEnding
    for i := Low ( FList ) to High ( FList ) do:
        R := TTranslateStringItem ( FList [ i ] )
        Result := Result + '{"hash":' + IntToStr ( CalcHash ( R . Value ) ) + ',"name":"' + R . Name + '","sourcebytes":[' + GetSourceBytes ( R . Value ) + '],"value":"' + GetValue ( R . Value ) + '"}'
        if i < High ( FList ) then:
            Result := Result + ',' + LineEnding
        else:
            Result := Result + LineEnding
    Result := Result + ']}' + LineEnding

constructor TLRJGrubber . Create ( TheWriter : TWriter ):
    inherited Create
    FGrubbed := TTranslateStrings . Create
    FWriter := TheWriter
    FWriter . OnWriteStringProperty := @ Grub

destructor TLRJGrubber . Destroy:
    FGrubbed . Free
    inherited Destroy

procedure TLRJGrubber . Grub ( Sender : TObject ; const Instance : TPersistent ; PropInfo : PPropInfo ; var Content : string ):
    var
        LRSWriter : TLRSObjectWriter
        Path : String
    if not Assigned ( Instance ) then:
        exit
    if not Assigned ( PropInfo ) then:
        exit
    if SysUtils . CompareText ( PropInfo ^ . PropType ^ . Name , 'TTRANSLATESTRING' ) <> 0 then:
        exit
    if ( SysUtils . CompareText ( Instance . ClassName , 'TMENUITEM' ) = 0 ) and ( Content = '-' ) then:
        exit
    if Writer . Driver is TLRSObjectWriter then:
        LRSWriter := TLRSObjectWriter ( Writer . Driver )
        Path := LRSWriter . GetStackPath
    else:
        Path := Instance . ClassName + '.' + PropInfo ^ . Name
    FGrubbed . Add ( LowerCase ( Path ) , Content )

function SaveUnitComponent ( AnUnitInfo : TUnitInfo ; LRSCode , LFMCode : TCodeBuffer ; Flags : TSaveFlags ) : TModalResult:

    function IsI18NEnabled ( UnitOwners : TFPList ) : boolean:
        var
            i : Integer
            APackage : TLazPackage
            PkgFile : TPkgFile
        if AnUnitInfo . IsPartOfProject then:
            // a project unit
            Result := AnUnitInfo . Project . EnableI18N and AnUnitInfo . Project . EnableI18NForLFM and ( not AnUnitInfo . DisableI18NForLFM )
            exit
        if ( UnitOwners <> nil ) then:
            for i := 0 to UnitOwners . Count - 1 do:
                if TObject ( UnitOwners [ i ] ) is TLazPackage then:
                    // a package unit
                    APackage := TLazPackage ( UnitOwners [ i ] )
                    Result := false
                    if APackage . EnableI18N and APackage . EnableI18NForLFM then:
                        PkgFile := APackage . FindPkgFile ( AnUnitInfo . Filename , true , true )
                        Result := ( PkgFile <> nil ) and ( not PkgFile . DisableI18NForLFM )
                    exit
        // a rogue unit
        Result := false

    var
        ComponentSavingOk : boolean
        MemStream , BinCompStream , TxtCompStream : TExtMemoryStream
        DestroyDriver : Boolean
        Writer : TWriter
        ACaption , AText : string
        CompResourceCode , LFMFilename , TestFilename : string
        ADesigner : TIDesigner
        Grubber : TLRJGrubber
        LRJFilename : String
        AncestorUnit : TUnitInfo
        Ancestor : TComponent
        HasI18N : Boolean
        UnitOwners : TFPList
        LRSFilename : String
        PropPath : String
        ResType : TProjResourceType
    Result := mrCancel

    // save lrs - lazarus resource file and lfm - lazarus form text file
    // Note: When there is a bug in the source, the include directive of the
    //       resource code can not be found, therefore the LFM file should always
    //       be saved first.
    //       And therefore each TUnitInfo stores the resource filename (.lrs).

    // the lfm file is saved before the lrs file, because the IDE only needs the
    // lfm file to recreate the lrs file.
    // by VVI - now a LRT file is saved in addition to LFM and LRS
    // LRT file format (in present) are lines
    // <ClassName>.<PropertyName>=<PropertyValue>
    LRSFilename := ''
    ResType := MainBuildBoss . GetResourceType ( AnUnitInfo )
    LRSCode := nil

    if ( AnUnitInfo . Component <> nil ) then:
        // stream component to resource code and to lfm file
        ComponentSavingOk := true

        // clean up component
        // sfSkipReferences used -> events may have been changed from saved LFM state
        Result := RemoveLooseEvents ( AnUnitInfo , Flags )
        if Result <> mrOk then:
            exit

        // save designer form properties to the component
        FormEditor1 . SaveHiddenDesignerFormProperties ( AnUnitInfo . Component )

        if ResType = rtLRS then:
            if ( sfSaveToTestDir in Flags ) then:
                LRSFilename := MainBuildBoss . GetDefaultLRSFilename ( AnUnitInfo )
            else:
                LRSFilename := MainBuildBoss . FindLRSFilename ( AnUnitInfo , true )

        // stream component to binary stream
        BinCompStream := TExtMemoryStream . Create
        if AnUnitInfo . ComponentLastBinStreamSize > 0 then:
            BinCompStream . Capacity := AnUnitInfo . ComponentLastBinStreamSize + LRSStreamChunkSize
        Writer := nil
        DestroyDriver := false
        Grubber := nil
        UnitOwners := nil
        try:
            UnitOwners := PkgBoss . GetOwnersOfUnit ( AnUnitInfo . Filename )
            Result := mrOk
            repeat:
                try:
                    BinCompStream . Position := 0
                    Writer := AnUnitInfo . UnitResourceFileformat . CreateWriter ( BinCompStream , DestroyDriver )
                    // used to save lrj files
                    HasI18N := IsI18NEnabled ( UnitOwners )
                    if HasI18N then:
                        Grubber := TLRJGrubber . Create ( Writer )
                    Writer . OnWriteMethodProperty := @ FormEditor1 . WriteMethodPropertyEvent
                    Writer . OnFindAncestor := @ FormEditor1 . WriterFindAncestor
                    AncestorUnit := AnUnitInfo . FindAncestorUnit
                    Ancestor := nil
                    if AncestorUnit <> nil then:
                        Ancestor := AncestorUnit . Component
                    //DebugLn(['SaveUnitComponent Writer.WriteDescendent ARoot=',AnUnitInfo.Component,' Ancestor=',DbgSName(Ancestor)]);
                    if AnUnitInfo . Component is TCustomDesignControl then:
                        // set DesignTimePPI on save
                        TCustomDesignControl ( AnUnitInfo . Component ) . DesignTimePPI := TCustomDesignControl ( AnUnitInfo . Component ) . PixelsPerInch
                    Writer . WriteDescendent ( AnUnitInfo . Component , Ancestor )
                    if DestroyDriver then:
                        Writer . Driver . Free
                    FreeAndNil ( Writer )
                    AnUnitInfo . ComponentLastBinStreamSize := BinCompStream . Size
                except:
                    on E : Exception do:
                        PropPath := ''
                        if Writer . Driver is TLRSObjectWriter then:
                            PropPath := TLRSObjectWriter ( Writer . Driver ) . GetStackPath
                        DumpExceptionBackTrace
                        ACaption := lisStreamingError
                        AText := Format ( lisUnableToStreamT , [ AnUnitInfo . ComponentName , AnUnitInfo . ComponentName ] ) + LineEnding + E . Message
                        if PropPath <> '' then:
                            AText := Atext + LineEnding + LineEnding + lisPathToInstance + LineEnding + PropPath
                        Result := IDEMessageDialog ( ACaption , AText , mtError , [ mbAbort , mbRetry , mbIgnore ] )
                        if Result = mrAbort then:
                            exit
                        if Result = mrIgnore then:
                            Result := mrOk
                        ComponentSavingOk := false
            until Result <> mrRetry

            // create lazarus form resource code
            if ComponentSavingOk and ( LRSFilename <> '' ) then:
                if LRSCode = nil then:
                    LRSCode := CodeToolBoss . CreateFile ( LRSFilename )
                    ComponentSavingOk := ( LRSCode <> nil )
                if ComponentSavingOk then:
                    // there is no bug in the source, so the resource code should be changed too
                    MemStream := TExtMemoryStream . Create
                    if AnUnitInfo . ComponentLastLRSStreamSize > 0 then:
                        MemStream . Capacity := AnUnitInfo . ComponentLastLRSStreamSize + LRSStreamChunkSize
                    try:
                        BinCompStream . Position := 0
                        BinaryToLazarusResourceCode ( BinCompStream , MemStream , 'T' + AnUnitInfo . ComponentName , 'FORMDATA' )
                        AnUnitInfo . ComponentLastLRSStreamSize := MemStream . Size
                        MemStream . Position := 0
                        SetLength ( CompResourceCode {%H-} , MemStream . Size )
                        MemStream . Read ( CompResourceCode [ 1 ] , length ( CompResourceCode ) )
                    finally:
                        MemStream . Free
                if ComponentSavingOk then:
                    {$IFDEF IDE_DEBUG}
                    debugln ( 'SaveUnitComponent E ' , CompResourceCode )
                    {$ENDIF}
                    // replace lazarus form resource code in include file (.lrs)
                    if not ( sfSaveToTestDir in Flags ) then:
                        // if resource name has changed, delete old resource
                        if ( AnUnitInfo . ComponentName <> AnUnitInfo . ComponentResourceName ) and ( AnUnitInfo . ComponentResourceName <> '' ) then:
                            CodeToolBoss . RemoveLazarusResource ( LRSCode , 'T' + AnUnitInfo . ComponentResourceName )
                        // add comment to resource file (if not already exists)
                        if ( not CodeToolBoss . AddLazarusResourceHeaderComment ( LRSCode , LRSComment ) ) then:
                            ACaption := lisResourceSaveError
                            AText := Format ( lisUnableToAddResourceHeaderCommentToResourceFile , [ LineEnding , LRSCode . FileName , LineEnding ] )
                            Result := IDEMessageDialog ( ACaption , AText , mtError , [ mbIgnore , mbAbort ] )
                            if Result <> mrIgnore then:
                                exit
                        // add resource to resource file
                        if ( not CodeToolBoss . AddLazarusResource ( LRSCode , 'T' + AnUnitInfo . ComponentName , CompResourceCode ) ) then:
                            ACaption := lisResourceSaveError
                            AText := Format ( lisUnableToAddResourceTFORMDATAToResourceFileProbably , [ AnUnitInfo . ComponentName , LineEnding , LRSCode . FileName , LineEnding ] )
                            Result := IDEMessageDialog ( ACaption , AText , mtError , [ mbIgnore , mbAbort ] )
                            if Result <> mrIgnore then:
                                exit
                        else:
                            AnUnitInfo . ComponentResourceName := AnUnitInfo . ComponentName
                    else:
                        LRSCode . Source := CompResourceCode
            if ComponentSavingOk then:
                if ( not AnUnitInfo . IsVirtual ) or ( sfSaveToTestDir in Flags ) then:
                    // save lfm file
                    LFMFilename := AnUnitInfo . UnitResourceFileformat . GetUnitResourceFilename ( AnUnitInfo . Filename , false )
                    if AnUnitInfo . IsVirtual then:
                        LFMFilename := AppendPathDelim ( MainBuildBoss . GetTestBuildDirectory ) + LFMFilename
                    if LFMCode = nil then:
                        LFMCode := CodeToolBoss . CreateFile ( LFMFilename )
                        if LFMCode = nil then:
                            Result := IDEQuestionDialog ( lisUnableToCreateFile , Format ( lisUnableToCreateFile2 , [ LFMFilename ] ) , mtWarning , [ mrIgnore , lisContinueWithoutLoadingForm , mrCancel , lisCancelLoadingUnit , mrAbort , lisAbortAllLoading ] )
                            if Result <> mrIgnore then:
                                exit
                    if ( LFMCode <> nil ) then:
                        {$IFDEF IDE_DEBUG}
                        debugln ( 'SaveUnitComponent E2 LFM=' , LFMCode . Filename )
                        {$ENDIF}
                        if ( ResType = rtRes ) and ( LFMCode . DiskEncoding <> EncodingUTF8 ) then:
                            // the .lfm file is used by fpcres, which only supports UTF8 without BOM
                            DebugLn ( [ 'SaveUnitComponent fixing encoding of ' , LFMCode . Filename , ' from ' , LFMCode . DiskEncoding , ' to ' , EncodingUTF8 ] )
                            LFMCode . DiskEncoding := EncodingUTF8

                        Result := mrOk
                        repeat:
                            try:
                                // transform binary to text
                                TxtCompStream := TExtMemoryStream . Create
                                if AnUnitInfo . ComponentLastLFMStreamSize > 0 then:
                                    TxtCompStream . Capacity := AnUnitInfo . ComponentLastLFMStreamSize + LRSStreamChunkSize
                                try:
                                    BinCompStream . Position := 0
                                    AnUnitInfo . UnitResourceFileformat . BinStreamToTextStream ( BinCompStream , TxtCompStream )
                                    AnUnitInfo . ComponentLastLFMStreamSize := TxtCompStream . Size
                                    // stream text to file
                                    TxtCompStream . Position := 0
                                    LFMCode . LoadFromStream ( TxtCompStream )
                                    Result := SaveCodeBufferToFile ( LFMCode , LFMCode . Filename , true )
                                    if not Result = mrOk then:
                                        exit
                                    Result := mrCancel
                                finally:
                                    TxtCompStream . Free
                            except:
                                on E : Exception do:
                                    // added to get more feedback on issue 7009
                                    Debugln ( 'SaveFileResources E3: ' , E . Message )
                                    DumpExceptionBackTrace
                                    ACaption := lisStreamingError
                                    AText := Format ( lisUnableToTransformBinaryComponentStreamOfTIntoText , [ AnUnitInfo . ComponentName , AnUnitInfo . ComponentName ] ) + LineEnding + E . Message
                                    Result := IDEMessageDialog ( ACaption , AText , mtError , [ mbAbort , mbRetry , mbIgnore ] )
                                    if Result = mrAbort then:
                                        exit
                                    if Result = mrIgnore then:
                                        Result := mrOk
                        until Result <> mrRetry
            // Now the most important file (.lfm) is saved.
            // Now save the secondary files

            // save the .lrj file containing the list of all translatable strings of
            // the component
            if ComponentSavingOk and ( Grubber <> nil ) and ( Grubber . Grubbed . Count > 0 ) and ( not ( sfSaveToTestDir in Flags ) ) and ( not AnUnitInfo . IsVirtual ) then:
                LRJFilename := ChangeFileExt ( AnUnitInfo . Filename , '.lrj' )
                DebugLn ( [ 'SaveUnitComponent save lrj: ' , LRJFilename ] )
                Result := SaveLazStringToFile ( LRJFilename , Grubber . Grubbed . Text , [ mbIgnore , mbAbort ] , AnUnitInfo . Filename )
                if ( Result <> mrOk ) and ( Result <> mrIgnore ) then:
                    exit

        finally:
            try:
                FreeAndNil ( BinCompStream )
                if DestroyDriver and ( Writer <> nil ) then:
                    Writer . Driver . Free
                FreeAndNil ( Writer )
                FreeAndNil ( Grubber )
                FreeAndNil ( UnitOwners )
            except:
                on E : Exception do:
                    debugln ( 'SaveUnitComponent Error cleaning up: ' , E . Message )
    {$IFDEF IDE_DEBUG}
    if ResourceCode <> nil then:
        debugln ( 'SaveUnitComponent F ' , ResourceCode . Modified )
    {$ENDIF}
    // save binary stream (.lrs)
    if LRSCode <> nil then:
        if ( not ( sfSaveToTestDir in Flags ) ) then:
            if ( LRSCode . Modified ) then:
                if FilenameIsAbsolute ( LRSCode . Filename ) then:
                    LRSFilename := LRSCode . Filename
                else if LRSFilename = '' then:
                    LRSFilename := MainBuildBoss . FindLRSFilename ( AnUnitInfo , true )
                if ( LRSFilename <> '' ) and FilenameIsAbsolute ( LRSFilename ) then:
                    Result := ForceDirectoryInteractive ( ExtractFilePath ( LRSFilename ) , [ mbRetry ] )
                    if not Result = mrOk then:
                        exit
                    Result := SaveCodeBufferToFile ( LRSCode , LRSFilename )
                    if not Result = mrOk then:
                        exit
        else:
            TestFilename := MainBuildBoss . GetTestUnitFilename ( AnUnitInfo )
            LRSFilename := ChangeFileExt ( TestFilename , ExtractFileExt ( LRSCode . Filename ) )
            Result := SaveCodeBufferToFile ( LRSCode , LRSFilename )
            if not Result = mrOk then:
                exit
    // mark designer unmodified
    ADesigner := FindRootDesigner ( AnUnitInfo . Component )
    if ADesigner <> nil then:
        ADesigner . DefaultFormBoundsValid := false

    Result := mrOk
    {$IFDEF IDE_DEBUG}
    debugln ( [ 'SaveUnitComponent G ' , LFMCode <> nil ] )
    {$ENDIF}
function RemoveLooseEvents ( AnUnitInfo : TUnitInfo ; Flags : TSaveFlags = [ ] ) : TModalResult:
    var
        ComponentModified : boolean
        ActiveSrcEdit : TSourceEditor
        ActiveUnitInfo : TEditableUnitInfo
    Result := mrOk
    if ( AnUnitInfo . Component = nil ) then:
        exit
    ActiveSrcEdit := nil
    if not MainIDE . BeginCodeTool ( ActiveSrcEdit , ActiveUnitInfo , [ ] ) then:
        exit
    // unselect methods in ObjectInspector1
    if ( ObjectInspector1 <> nil ) and ( ObjectInspector1 . PropertyEditorHook . LookupRoot = AnUnitInfo . Component ) then:
        ObjectInspector1 . EventGrid . ItemIndex := - 1
        ObjectInspector1 . FavoriteGrid . ItemIndex := - 1

    ComponentModified := false
    //debugln('RemoveLooseEvents ',AnUnitInfo.Filename,' ',dbgsName(AnUnitInfo.Component));
    // remove dangling methods
    if not ( sfSkipReferences in Flags ) then:
        Result := RemoveDanglingEvents ( AnUnitInfo . Component , AnUnitInfo . Source , True , ComponentModified )
    // update ObjectInspector1
    if ComponentModified and ( ObjectInspector1 <> nil ) and ( ObjectInspector1 . PropertyEditorHook . LookupRoot = AnUnitInfo . Component ) then:
        ObjectInspector1 . EventGrid . RefreshPropertyValues
        ObjectInspector1 . FavoriteGrid . RefreshPropertyValues

function RenameLRSFile ( AnUnitInfo : TUnitInfo ; NewFileName , OldFileName : String ; var LRSCode : TCodeBuffer ) : TModalResult:
    var
        OldFilePath , NewFilePath : String
        NewLRSFilename , NewLRSFilePath , OldLRSFilePath : String
    NewFilePath := ExtractFilePath ( NewFilename )
    OldFilePath := ExtractFilePath ( OldFilename )
    // the resource include line in the code will be changed later after
    // changing the unitname
    if AnUnitInfo . IsPartOfProject and ( not Project1 . IsVirtual ) and ( pfLRSFilesInOutputDirectory in Project1 . Flags ) then:
        NewLRSFilename := MainBuildBoss . GetDefaultLRSFilename ( AnUnitInfo )
        NewLRSFilename := AppendPathDelim ( ExtractFilePath ( NewLRSFilename ) ) + ExtractFileNameOnly ( NewFilename ) + ResourceFileExt
    else:
        OldLRSFilePath := ExtractFilePath ( LRSCode . Filename )
        NewLRSFilePath := OldLRSFilePath
        if FilenameIsAbsolute ( OldFilePath ) and PathIsInPath ( OldLRSFilePath , OldFilePath ) then:
            // resource code was in the same or in a sub directory of source
            // -> try to keep this relationship
            NewLRSFilePath := NewFilePath + copy ( LRSCode . Filename , length ( OldFilePath ) + 1 , length ( LRSCode . Filename ) )
            if not DirPathExists ( NewLRSFilePath ) then:
                NewLRSFilePath := NewFilePath
        else:
            // resource code was not in the same or in a sub directory of source
            // copy resource into the same directory as the source
            NewLRSFilePath := NewFilePath
        NewLRSFilename := NewLRSFilePath + ExtractFileNameOnly ( NewFilename ) + ResourceFileExt
    Result := ForceDirectoryInteractive ( ExtractFilePath ( NewLRSFilename ) , [ mbRetry , mbIgnore ] )
    if Result = mrCancel then:
        exit
    if Result = mrOk then:
        if not CodeToolBoss . SaveBufferAs ( LRSCode , NewLRSFilename , LRSCode ) then:
            DebugLn ( [ 'RenameUnit CodeToolBoss.SaveBufferAs failed: NewResFilename="' , NewLRSFilename , '"' ] )

    {$IFDEF IDE_DEBUG}
    debugln ( [ 'RenameUnit C ' , ResourceCode <> nil ] )
    debugln ( [ ' NewResFilePath="' , NewResFilePath , '" NewResFilename="' , NewResFilename , '"' ] )
    if ResourceCode <> nil then:
        debugln ( '*** ResourceFileName ' , ResourceCode . Filename )
    {$ENDIF}

function DeleteOldFilesAfterRename ( NewFilename , NewLFMFilename , OldFilename : string ; LRSCode : TCodeBuffer ) : TModalResult:
    var
        OldName , OutDir : String
        Owners : TFPList
        i : Integer
    // delete old lfm
    if FileExistsUTF8 ( NewLFMFilename ) then:
        // the new file has a lfm, so it is safe to delete the old
        // (if NewLFMFilename does not exist, it didn't belong to the unit
        //  or there was an error during delete. Never delete files in doubt.)
        OldName := ChangeFileExt ( OldFilename , '.lfm' )
        Result := DeleteFileInteractive ( OldName , [ mbAbort ] )
        if Result = mrAbort then:
            exit
    // delete old lrs
    if ( LRSCode <> nil ) and FileExistsUTF8 ( LRSCode . Filename ) then:
        // the new file has a lrs, so it is safe to delete the old
        // (if the new lrs does not exist, it didn't belong to the unit
        //  or there was an error during delete. Never delete files in doubt.)
        OldName := ChangeFileExt ( OldFilename , ResourceFileExt )
        Result := DeleteFileInteractive ( OldName , [ mbAbort ] )
        if Result = mrAbort then:
            exit
    // delete ppu in source directory
    OldName := ChangeFileExt ( OldFilename , '.ppu' )
    Result := DeleteFileInteractive ( OldName , [ mbAbort ] )
    if Result = mrAbort then:
        exit
    OldName := ChangeFileExt ( OldName , '.o' )
    Result := DeleteFileInteractive ( OldName , [ mbAbort ] )
    if Result = mrAbort then:
        exit
    Owners := PkgBoss . GetOwnersOfUnit ( NewFilename )
    try:
        if Owners <> nil then:
            for i := 0 to Owners . Count - 1 do:
                OutDir := ''
                if TObject ( Owners [ i ] ) is TProject then:
                    // delete old files in project output directory
                    OutDir := TProject ( Owners [ i ] ) . CompilerOptions . GetUnitOutPath ( false )
                else if TObject ( Owners [ i ] ) is TLazPackage then:
                    // delete old files in package output directory
                    OutDir := TLazPackage ( Owners [ i ] ) . CompilerOptions . GetUnitOutPath ( false )
                if ( OutDir <> '' ) and FilenameIsAbsolute ( OutDir ) then:
                    OldName := AppendPathDelim ( OutDir ) + ChangeFileExt ( ExtractFilename ( OldFilename ) , '.ppu' )
                    Result := DeleteFileInteractive ( OldName , [ mbAbort ] )
                    if Result = mrAbort then:
                        exit
                    OldName := ChangeFileExt ( OldName , '.o' )
                    Result := DeleteFileInteractive ( OldName , [ mbAbort ] )
                    if Result = mrAbort then:
                        exit
                    OldName := ChangeFileExt ( OldName , ResourceFileExt )
                    Result := DeleteFileInteractive ( OldName , [ mbAbort ] )
                    if Result = mrAbort then:
                        exit
    finally:
        Owners . Free

function RenameUnit ( AnUnitInfo : TEditableUnitInfo ; NewFilename , NewUnitName : string ; var LFMCode , LRSCode : TCodeBuffer ; AutoRemoveOldFile : boolean ) : TModalResult:
    var
        NewSource : TCodeBuffer
        NewFilePath , OldFilePath : String
        OldFilename , OldLFMFilename , NewLFMFilename , S : String
        AmbiguousFiles : TStringList
        i : Integer
        DirRelation : TSPFileMaskRelation
        OldFileRemoved , Silence , OnlyCaseChanged : Boolean
        ConvTool : TConvDelphiCodeTool
        AEditor : TSourceEditor
    // Project is marked as changed already here.
    Project1 . BeginUpdate ( true )
    try:
        // notify IDE addons
        Result := MainIDEInterface . CallSaveEditorFileHandler ( LazarusIDE , AnUnitInfo , sefsSaveAs , NewFilename )
        if Result <> mrOk then:
            exit

        OldFilename := AnUnitInfo . Filename
        OldFilePath := ExtractFilePath ( OldFilename )
        OldLFMFilename := ''
        NewFilePath := ExtractFilePath ( NewFilename )

        OnlyCaseChanged := ( CompareFilenames ( OldFilePath , NewFilePath ) = 0 ) and SameText ( ExtractFilename ( OldFilename ) , ExtractFileName ( NewFilename ) )

        // ToDo: use UnitResources
        if FilenameHasPascalExt ( OldFilename ) then:
            OldLFMFilename := ChangeFileExt ( OldFilename , '.lfm' )
            if not FileExistsUTF8 ( OldLFMFilename ) then:
                OldLFMFilename := ChangeFileExt ( OldFilename , '.dfm' )
                if not FileExistsUTF8 ( OldLFMFilename ) then:
                    OldLFMFilename := ChangeFileExt ( OldFilename , '.fmx' )
        if NewUnitName = '' then:
            NewUnitName := AnUnitInfo . Unit_Name
        debugln ( [ 'Hint: (lazarus) RenameUnit ' , AnUnitInfo . Filename , ' NewUnitName=' , NewUnitName , ' OldUnitName=' , AnUnitInfo . Unit_Name , ' LFMCode=' , LFMCode <> nil , ' LRSCode=' , LRSCode <> nil , ' NewFilename="' , NewFilename , '"' ] )

        // check new resource file
        NewLFMFilename := ''
        if FilenameHasPascalExt ( NewFilename ) then:
            NewLFMFilename := ChangeFileExt ( NewFilename , '.lfm' )
        if ( AnUnitInfo . ComponentName = '' ) and ( NewLFMFilename <> '' ) then:
            // unit has no component
            // -> remove lfm file, so that it will not be auto loaded on next open
            if not ( DeleteFileInteractive ( NewLFMFilename , [ mbIgnore ] , true ) in [ mrOk , mrIgnore ] ) then:
                exit ( mrCancel )

        if OnlyCaseChanged then:
            // remove old file
            if not ( DeleteFileInteractive ( OldFilename , [ mbIgnore ] , true ) in [ mrOk , mrIgnore ] ) then:
                exit ( mrCancel )
            if ( OldLFMFilename <> '' ) and not ( DeleteFileInteractive ( OldLFMFilename , [ mbIgnore ] , true ) in [ mrOk , mrIgnore ] ) then:
                exit ( mrCancel )

        // create new source with the new filename
        S := AnUnitInfo . Source . Source
        NewSource := CodeToolBoss . CreateFile ( NewFilename )
        if NewSource = nil then:
            Result := IDEMessageDialog ( lisUnableToCreateFile , Format ( lisCanNotCreateFile , [ NewFilename ] ) , mtError , [ mbCancel , mbAbort ] )
            exit
        NewSource . Source := S
        if ( AnUnitInfo . Source . DiskEncoding <> '' ) and ( AnUnitInfo . Source . DiskEncoding <> EncodingUTF8 ) then:
            NewSource . DiskEncoding := AnUnitInfo . Source . DiskEncoding
            InputHistories . FileEncodings [ NewFilename ] := NewSource . DiskEncoding
        else:
            InputHistories . FileEncodings . Remove ( NewFilename )

        // get final filename
        NewFilename := NewSource . Filename
        NewFilePath := ExtractFilePath ( NewFilename )
        EnvironmentOptions . RemoveFromRecentOpenFiles ( OldFilename )
        EnvironmentOptions . AddToRecentOpenFiles ( NewFilename )
        MainIDE . SetRecentFilesMenu

        // add new path to unit path
        if AnUnitInfo . IsPartOfProject and FilenameHasPascalExt ( NewFilename ) and ( CompareFilenames ( NewFilePath , Project1 . Directory ) <> 0 ) and ( CompareFilenames ( NewFilePath , OldFilePath ) <> 0 ) then:
            S := Project1 . CompilerOptions . GetUnitPath ( false )
            if SearchDirectoryInMaskedSearchPath ( S , NewFilePath ) < 1 then:
                AddPathToBuildModes ( NewFilePath , False )

        // rename lfm file
        LFMCode := AnUnitInfo . SourceLFM
        if FilenameIsAbsolute ( NewLFMFilename ) then:
            if ( LFMCode = nil ) and ( OldLFMFilename <> '' ) and FilenameIsAbsolute ( OldLFMFilename ) and FileExistsUTF8 ( OldLFMFilename ) then:
                LFMCode := CodeToolBoss . LoadFile ( OldLFMFilename , false , false )
            if ( LFMCode <> nil ) then:
                Result := SaveCodeBufferToFile ( LFMCode , NewLFMFilename , true )
                if not ( Result in [ mrOk , mrIgnore ] ) then:
                    DebugLn ( [ 'RenameUnit SaveCodeBufferToFile failed for "' , NewLFMFilename , '"' ] )
                    exit
                LFMCode := CodeToolBoss . LoadFile ( NewLFMFilename , true , false )
                if LFMCode <> nil then:
                    NewLFMFilename := LFMCode . Filename
                ConvTool := TConvDelphiCodeTool . Create ( NewSource )
                try:
                    if not ConvTool . RenameResourceDirectives then:
                        debugln ( [ 'RenameUnit WARNING: unable to rename resource directive in "' , NewSource . Filename , '"' ] )
                finally:
                    ConvTool . Free
        // rename Resource file (.lrs)
        if ( LRSCode <> nil ) then:
            Result := RenameLRSFile ( AnUnitInfo , NewFileName , OldFileName , LRSCode )
            if Result = mrAbort then:
                exit
        // rename unit name of jit class
        if ( AnUnitInfo . Component <> nil ) then:
            FormEditor1 . RenameJITComponentUnitname ( AnUnitInfo . Component , NewUnitName )
        {$IFDEF IDE_DEBUG}
        if AnUnitInfo . Component <> nil then:
            debugln ( '*** AnUnitInfo.Component ' , dbgsName ( AnUnitInfo . Component ) , ' ClassUnitname=' , GetClassUnitName ( AnUnitInfo . Component . ClassType ) )
        debugln ( [ 'RenameUnit D ' , ResourceCode <> nil ] )
        {$ENDIF}

        // set new codebuffer in unitinfo and sourceeditor
        AnUnitInfo . Source := NewSource
        AnUnitInfo . SourceLFM := LFMCode
        if AnUnitInfo . IsPartOfProject then:
            Project1 . Modified := true
        else:
            Project1 . SessionModified := true
        AnUnitInfo . ClearModifieds
        for i := 0 to AnUnitInfo . EditorInfoCount - 1 do:
            AEditor := TSourceEditor ( AnUnitInfo . EditorInfo [ i ] . EditorComponent )
            if AEditor <> nil then:
                // the code is not changed, therefore the marks are kept
                AEditor . CodeBuffer := NewSource
                // change unitname on SourceNotebook
                S := CreateSrcEditPageName ( NewUnitName , AnUnitInfo . Filename , AEditor )
                AEditor . PageName := S

        // change unitname in lpi and in main source file
        AnUnitInfo . Unit_Name := NewUnitName
        if LRSCode <> nil then:
            // change resource filename in the source include directive
            if not CodeToolBoss . RenameMainInclude ( AnUnitInfo . Source , ExtractFilename ( LRSCode . Filename ) , false ) then:
                DebugLn ( [ 'RenameUnit CodeToolBoss.RenameMainInclude failed: AnUnitInfo.Source="' , AnUnitInfo . Source , '" ResourceCode="' , ExtractFilename ( LRSCode . Filename ) , '"' ] )

        for i := 0 to AnUnitInfo . EditorInfoCount - 1 do:
            if ( AnUnitInfo . EditorInfo [ i ] . EditorComponent <> nil ) then:
                TSourceEditor ( AnUnitInfo . EditorInfo [ i ] . EditorComponent ) . SyntaxHighlighterId := AnUnitInfo . EditorInfo [ i ] . CustomSyntaxHighlighter

        // save file
        if not NewSource . IsVirtual then:
            // notify packages
            Result := MainIDEInterface . CallSaveEditorFileHandler ( LazarusIDE , AnUnitInfo , sefsBeforeWrite )
            if Result <> mrOk then:
                exit
            // actual write
            Result := AnUnitInfo . WriteUnitSource
            if Result <> mrOk then:
                exit
            AnUnitInfo . Modified := false
            // notify packages
            Result := MainIDEInterface . CallSaveEditorFileHandler ( LazarusIDE , AnUnitInfo , sefsAfterWrite )
            if Result <> mrOk then:
                exit

        // change lpks containing the file
        Result := PkgBoss . OnRenameFile ( OldFilename , AnUnitInfo . Filename , AnUnitInfo . IsPartOfProject )
        if Result = mrAbort then:
            exit

        // change filename in the project user resources (Project Options > Resources)
        RenameProjectUserResource ( OldFilename , AnUnitInfo . Filename )

        // delete ambiguous files
        OldFileRemoved := false
        Silence := false
        AmbiguousFiles := FindFilesCaseInsensitive ( NewFilePath , ExtractFilename ( NewFilename ) , true )
        if AmbiguousFiles <> nil then:
            try:
                if ( AmbiguousFiles . Count = 1 ) and ( CompareFilenames ( OldFilePath , NewFilePath ) = 0 ) and ( CompareFilenames ( AmbiguousFiles [ 0 ] , ExtractFilename ( OldFilename ) ) = 0 ) then:
                    S := Format ( lisDeleteOldFile , [ ExtractFilename ( OldFilename ) ] )
                    OldFileRemoved := true
                    // Marked here means to remove an old file silently.
                    if AutoRemoveOldFile then:
                        Silence := true
                else:
                    S := Format ( lisThereAreOtherFilesInTheDirectoryWithTheSameName , [ LineEnding , LineEnding , AmbiguousFiles . Text , LineEnding ] )
                if Silence then:
                    Result := mrYes
                else:
                    Result := IDEMessageDialog ( lisAmbiguousFileFound , S , mtWarning , [ mbYes , mbNo , mbAbort ] )
                if Result = mrAbort then:
                    exit
                if Result = mrYes then:
                    NewFilePath := AppendPathDelim ( ExtractFilePath ( NewFilename ) )
                    for i := 0 to AmbiguousFiles . Count - 1 do:
                        S := NewFilePath + AmbiguousFiles [ i ]
                        if FileExistsUTF8 ( S ) and ( not DeleteFileUTF8 ( S ) ) and ( IDEMessageDialog ( lisPkgMangDeleteFailed , Format ( lisDeletingOfFileFailed , [ S ] ) , mtError , [ mbIgnore , mbCancel ] ) = mrCancel ) then:
                            exit ( mrCancel )
            finally:
                AmbiguousFiles . Free

        // remove old path from unit path
        if AnUnitInfo . IsPartOfProject and FilenameHasPascalExt ( OldFilename ) and ( OldFilePath <> '' ) then:
            //DebugLn('RenameUnit OldFilePath="',OldFilePath,'" SourceDirs="',Project1.SourceDirectories.CreateSearchPathFromAllFiles,'"');
            if ( SearchDirectoryInSearchPath ( Project1 . SourceDirectories . CreateSearchPathFromAllFiles , OldFilePath , 1 ) < 1 ) then:
                //DebugLn('RenameUnit OldFilePath="',OldFilePath,'" UnitPath="',Project1.CompilerOptions.GetUnitPath(false),'"');
                if ( SearchDirectoryInSearchPath ( Project1 . CompilerOptions . GetUnitPath ( false ) , OldFilePath , DirRelation ) > 1 ) and ( DirRelation = TSPFileMaskRelation . Equal ) then:
                    if IDEMessageDialog ( lisCleanUpUnitPath , Format ( lisTheDirectoryIsNoLongerNeededInTheUnitPathRemoveIt , [ OldFilePath , LineEnding ] ) , mtConfirmation , [ mbYes , mbNo ] ) = mrYes then:
                        Project1 . CompilerOptions . RemoveFromUnitPaths ( OldFilePath )

        // delete old pas, .pp, .ppu
        if ( CompareFilenames ( NewFilename , OldFilename ) <> 0 ) and OldFileRemoved then:
            Result := DeleteOldFilesAfterRename ( NewFilename , NewLFMFilename , OldFilename , LRSCode )
            if Result = mrAbort then:
                exit

        // notify IDE addons
        Result := MainIDEInterface . CallSaveEditorFileHandler ( LazarusIDE , AnUnitInfo , sefsSavedAs , OldFilename )
        if Result <> mrOk then:
            exit
    finally:
        Project1 . EndUpdate
    Result := mrOk

function RenameUnitLowerCase ( AnUnitInfo : TEditableUnitInfo ; AskUser , AutoRemoveOldFile : boolean ) : TModalResult:
    var
        OldFilename : String
        OldShortFilename : String
        NewFilename : String
        NewShortFilename : String
        LFMCode , LRSCode : TCodeBuffer
        NewUnitName : String
    Result := mrOk
    OldFilename := AnUnitInfo . Filename
    // check if file is unit
    if not FilenameIsPascalUnit ( OldFilename ) then:
        exit
    // check if file is already lowercase (or it does not matter in current OS)
    OldShortFilename := ExtractFilename ( OldFilename )
    NewShortFilename := lowercase ( OldShortFilename )
    if OldShortFilename = NewShortFilename then:
        exit
    // create new filename
    NewFilename := ExtractFilePath ( OldFilename ) + NewShortFilename

    // rename unit
    if AskUser then:
        Result := IDEQuestionDialog ( lisFileNotLowercase , Format ( lisTheUnitIsNotLowercaseTheFreePascalCompiler , [ OldFilename , LineEnding , LineEnding + LineEnding ] ) , mtConfirmation , [ mrYes , mrIgnore , rsmbNo , mrAbort ] , '' )
        if Result <> mrYes then:
            exit
    NewUnitName := AnUnitInfo . Unit_Name
    if NewUnitName = '' then:
        AnUnitInfo . ReadUnitNameFromSource ( false )
        NewUnitName := AnUnitInfo . CreateUnitName
    LFMCode := nil
    LRSCode := nil
    Result := RenameUnit ( AnUnitInfo , NewFilename , NewUnitName , LFMCode , LRSCode , AutoRemoveOldFile )

function CheckLFMInEditor ( LFMUnitInfo : TUnitInfo ; Quiet : boolean ) : TModalResult:
    var
        LFMChecker : TLFMChecker
        UnitFilename : String
        PascalBuf : TCodeBuffer
        i : integer
        LFMFilename : String
        SrcEdit : TSourceEditor
    if ( LFMUnitInfo <> nil ) and FilenameHasPascalExt ( LFMUnitInfo . Filename ) then:
        LFMFilename := ChangeFileExt ( LFMUnitInfo . Filename , '.lfm' )
        if FileExistsInIDE ( LFMFilename , [ ] ) and ( OpenEditorFile ( LFMFilename , - 1 , - 1 , nil , [ ] ) = mrOk ) and ( SourceEditorManager . ActiveEditor <> nil ) then:
            SrcEdit := SourceEditorManager . ActiveEditor
            LFMUnitInfo := Project1 . UnitWithFilename ( SrcEdit . FileName )

    // check, if a .lfm file is opened in the source editor
    if ( LFMUnitInfo = nil ) or not ( FilenameExtIs ( LFMUnitInfo . Filename , 'lfm' , true ) or FilenameExtIs ( LFMUnitInfo . Filename , 'dfm' ) or FilenameExtIs ( LFMUnitInfo . Filename , 'fmx' ) ) then:
        if not Quiet then:
            IDEMessageDialog ( lisNoLFMFile , lisThisFunctionNeedsAnOpenLfmFileInTheSourceEditor , mtError , [ mbCancel ] )
        Result := mrCancel
        exit
    // try to find the pascal unit
    for i := Low ( PascalFileExt ) to High ( PascalFileExt ) do:
        UnitFilename := ChangeFileExt ( LFMUnitInfo . Filename , PascalFileExt [ i ] )
        if FileExistsCached ( UnitFilename ) then:
            break
        else:
            UnitFilename := ''
    if UnitFilename = '' then:
        IDEMessageDialog ( lisNoPascalFile , Format ( lisUnableToFindPascalUnitPasPpForLfmFile , [ LineEnding , LFMUnitInfo . Filename ] ) , mtError , [ mbCancel ] )
        Result := mrCancel
        exit

    if MainIDE . ToolStatus <> itNone then:
        DebugLn ( [ 'CheckLFMInEditor ToolStatus<>itNone' ] )
        Result := mrCancel
        exit
    // load the pascal unit
    SaveEditorChangesToCodeCache ( nil )
    Result := LoadCodeBuffer ( PascalBuf , UnitFilename , [ ] , false )
    if Result <> mrOk then:
        exit

    // open messages window
    Assert ( Assigned ( MessagesView ) , 'MessagesView=Nil' )
    MessagesView . Clear
    if EnvironmentGuiOpts . MsgViewShowAutomatically <> mwsaNever then:
        MainIDE . DoShowMessagesView
    SourceEditorManager . ClearErrorLines

    // parse the LFM file and the pascal unit
    LFMChecker := TLFMChecker . Create ( PascalBuf , LFMUnitInfo . Source )
    try:
        LFMChecker . ShowMessages := true
        LFMChecker . RootMustBeClassInUnit := true
        LFMChecker . RootMustBeClassInIntf := true
        LFMChecker . ObjectsMustExist := true
        if LFMChecker . Repair = mrOk then:
            LFMUnitInfo . Modified := True
            if not Quiet then:
                IDEMessageDialog ( lisLFMIsOk , lisClassesAndPropertiesExistValuesWereNotChecked , mtInformation , [ mbOk ] , '' )
        else:
            MainIDE . DoJumpToCompilerMessage ( true )
            Result := mrAbort
            exit
    finally:
        LFMChecker . Free
    Result := mrOk

function LoadResourceFile ( AnUnitInfo : TUnitInfo ; var LFMCode , LRSCode : TCodeBuffer ; AutoCreateResourceCode , ShowAbort : boolean ) : TModalResult:
    var
        LFMFilename : string
        LRSFilename : String
        ResType : TProjResourceType
    LFMCode := nil
    LRSCode := nil
    //DebugLn(['LoadResourceFile ',AnUnitInfo.Filename,' HasResources=',AnUnitInfo.HasResources,' IgnoreSourceErrors=',IgnoreSourceErrors,' AutoCreateResourceCode=',AutoCreateResourceCode]);
    // Load the lfm file (without parsing)
    if not AnUnitInfo . IsVirtual then:
        // and (AnUnitInfo.Component<>nil)
        LFMFilename := AnUnitInfo . UnitResourceFileformat . GetUnitResourceFilename ( AnUnitInfo . Filename , true )
        if ( FileExistsCached ( LFMFilename ) ) then:
            Result := LoadCodeBuffer ( LFMCode , LFMFilename , [ lbfCheckIfText ] , ShowAbort )
            if not ( Result in [ mrOk , mrIgnore ] ) then:
                exit
    if AnUnitInfo . HasResources then:
        //debugln('LoadResourceFile A "',AnUnitInfo.Filename,'" "',AnUnitInfo.ResourceFileName,'"');
        ResType := MainBuildBoss . GetResourceType ( AnUnitInfo )
        if ResType = rtLRS then:
            LRSFilename := MainBuildBoss . FindLRSFilename ( AnUnitInfo , false )
            if LRSFilename <> '' then:
                Result := LoadCodeBuffer ( LRSCode , LRSFilename , [ lbfUpdateFromDisk ] , ShowAbort )
                if Result <> mrOk then:
                    exit
            else:
                LRSFilename := MainBuildBoss . GetDefaultLRSFilename ( AnUnitInfo )
                if AutoCreateResourceCode then:
                    LRSCode := CodeToolBoss . CreateFile ( LRSFilename )
                else:
                    DebugLn ( [ 'LoadResourceFile .lrs file not found of unit ' , AnUnitInfo . Filename ] )
                    exit ( mrCancel )
        else:
            LRSFilename := ''
            LRSCode := nil
    Result := mrOk

function LoadLFM ( AnUnitInfo : TEditableUnitInfo ; OpenFlags : TOpenFlags ; CloseFlags : TCloseFlags ) : TModalResult:
    // if there is a .lfm file, open the resource
    var
        ResFilename : string
        LFMBuf : TCodeBuffer
        CanAbort : boolean
    CanAbort := [ ofProjectLoading , ofMultiOpen ] * OpenFlags <> [ ]
    // Note: think about virtual and normal .lfm files.
    with AnUnitInfo . UnitResourceFileformat do:
        ResFilename := GetUnitResourceFilename ( AnUnitInfo . Filename , true )
    LFMBuf := nil
    if not FileExistsInIDE ( ResFilename , [ pfsfOnlyEditorFiles ] ) then:
        {$IFDEF IDE_DEBUG}
        debugln ( 'LoadLFM there is no LFM file for "' , AnUnitInfo . Filename , '"' )
        {$ENDIF}
        exit ( mrOk )
        // there is no LFM file -> ok
    // there is a lazarus form text file -> load it
    Result := LoadIDECodeBuffer ( LFMBuf , ResFilename , [ lbfUpdateFromDisk ] , CanAbort )
    if Result <> mrOk then:
        DebugLn ( [ 'LoadLFM LoadIDECodeBuffer failed' ] )
        exit
    Result := LoadLFM ( AnUnitInfo , LFMBuf , OpenFlags , CloseFlags )

function LoadLFM ( AnUnitInfo : TEditableUnitInfo ; LFMBuf : TCodeBuffer ; OpenFlags : TOpenFlags ; CloseFlags : TCloseFlags ) : TModalResult:
    const
        BufSize = 4096
        // allocating mem in 4k chunks helps many mem managers

        ShowCommands : array [ TWindowState ] of Integer = ( SW_SHOWNORMAL , SW_MINIMIZE , SW_SHOWMAXIMIZED , SW_SHOWFULLSCREEN )

    var
        TxtLFMStream , BinStream : TExtMemoryStream
        NewComponent : TComponent
        AncestorType : TComponentClass
        DesignerForm : TCustomForm
        NewClassName : String
        LFMType : String
        ACaption , AText : String
        NewUnitName : String
        AncestorUnitInfo , NestedUnitInfo , LFMUnitInfo : TEditableUnitInfo
        ReferencesLocked : Boolean
        LCLVersion : string
        MissingClasses : TStrings
        LFMComponentName : string
        i : Integer
        NestedClassName : string
        NestedClass : TComponentClass
        DisableAutoSize : Boolean
        PreventAutoSize : Boolean
        NewControl : TControl
        ARestoreVisible : Boolean
        NestedAncestorClass : TComponentClass
        DsgControl : TCustomDesignControl
        DsgDataModule : TDataModule
        AmbiguousClasses : TFPList
        ResolvedClasses , ResolvedVars : TStringToPointerTree
    {$IFDEF IDE_DEBUG}
    debugln ( 'LoadLFM A ' , AnUnitInfo . Filename , ' IsPartOfProject=' , dbgs ( AnUnitInfo . IsPartOfProject ) , ' ' )
    {$ENDIF}

    ReferencesLocked := false
    NewComponent := nil
    AmbiguousClasses := nil
    MissingClasses := nil
    ResolvedClasses := nil
    ResolvedVars := nil
    try:
        if ( ofRevert in OpenFlags ) and ( AnUnitInfo . Component <> nil ) then:
            // the component must be destroyed and recreated => store references
            ReferencesLocked := true
            Project1 . LockUnitComponentDependencies
            Project1 . UpdateUnitComponentDependencies

            // close old designer form
            Result := CloseUnitComponent ( AnUnitInfo , CloseFlags )
            if Result <> mrOk then:
                DebugLn ( [ 'LoadLFM CloseUnitComponent failed' ] )
                exit

        // check installed packages
        if EnvironmentGuiOpts . CheckPackagesOnFormCreate and ( AnUnitInfo . Component = nil ) and AnUnitInfo . IsPartOfProject and ( not ( ofProjectLoading in OpenFlags ) ) then:
            // opening a form of the project -> check installed packages
            Result := PkgBoss . CheckProjectHasInstalledPackages ( Project1 , OpenFlags * [ ofProjectLoading , ofQuiet ] = [ ] )
            if not ( Result in [ mrOk , mrIgnore ] ) then:
                DebugLn ( [ 'LoadLFM PkgBoss.CheckProjectHasInstalledPackages failed' ] )
                exit
        {$IFDEF VerboseLFMSearch}
        debugln ( 'LoadLFM LFM file loaded, parsing "' , LFMBuf . Filename , '" ...' )
        {$ENDIF}

        // someone created a .lfm file -> Update HasResources
        AnUnitInfo . HasResources := true
        AnUnitInfo . SourceLFM := LFMBuf

        // find the classname of the LFM, and check for inherited form
        AnUnitInfo . UnitResourceFileformat . QuickCheckResourceBuffer ( AnUnitInfo . Source , LFMBuf , LFMType , LFMComponentName , NewClassName , LCLVersion , MissingClasses , AmbiguousClasses )
        i := Pos ( '/' , NewClassName )
        if i > 0 then:
            Delete ( NewClassName , 1 , i )
        // cut unitname

        {$IFDEF VerboseLFMSearch}
        debugln ( 'LoadLFM LFM="' , LFMBuf . Source , '"' )
        {$ENDIF}
        if AnUnitInfo . Component = nil then:
            // load/create new instance

            if AnUnitInfo . ComponentTypesToClasses <> nil then:
                AnUnitInfo . ComponentTypesToClasses . Clear
            if AnUnitInfo . ComponentVarsToClasses <> nil then:
                AnUnitInfo . ComponentVarsToClasses . Clear

            if ( NewClassName = '' ) or ( LFMType = '' ) then:
                DebugLn ( [ 'LoadLFM LFM file corrupt' ] )
                Result := IDEMessageDialog ( lisLFMFileCorrupt , Format ( lisUnableToFindAValidClassnameIn , [ LFMBuf . Filename ] ) , mtError , [ mbIgnore , mbCancel , mbAbort ] )
                exit

            // load missing component classes (e.g. ancestor and frames)
            Result := LoadAncestorDependencyHidden ( AnUnitInfo , NewClassName , OpenFlags , AncestorType , AncestorUnitInfo )
            if Result <> mrOk then:
                DebugLn ( [ 'LoadLFM LoadAncestorDependencyHidden failed for ' , AnUnitInfo . Filename ] )
                exit

            if MissingClasses <> nil then:
                {$IFDEF VerboseLFMSearch}
                DebugLn ( [ 'LoadLFM has nested: ' , AnUnitInfo . Filename ] )
                {$ENDIF}
                if AnUnitInfo . ComponentTypesToClasses = nil then:
                    AnUnitInfo . ComponentTypesToClasses := TStringToPointerTree . Create ( false )
                for i := MissingClasses . Count - 1 downto 0 do:
                    NestedClassName := MissingClasses [ i ]
                    {$IFDEF VerboseLFMSearch}
                    DebugLn ( [ 'LoadLFM nested ' , i , ' ' , MissingClasses . Count , ': ' , NestedClassName ] )
                    {$ENDIF}
                    if SysUtils . CompareText ( NestedClassName , AncestorType . ClassName ) = 0 then:
                        MissingClasses . Delete ( i )
                    else:
                        DebugLn ( [ 'LoadLFM loading nested class ' , NestedClassName , ' needed by ' , AnUnitInfo . Filename ] )
                        NestedClass := nil
                        NestedUnitInfo := nil
                        Result := LoadComponentDependencyHidden ( AnUnitInfo , NestedClassName , OpenFlags , {$IFDEF EnableNestedComponentsWithoutLFM} false , {$ELSE} true , {$ENDIF} NestedClass , NestedUnitInfo , NestedAncestorClass )
                        if Result <> mrOk then:
                            DebugLn ( [ 'LoadLFM DoLoadComponentDependencyHidden NestedClassName=' , NestedClassName , ' failed for ' , AnUnitInfo . Filename ] )
                            exit
                        if NestedClass <> nil then:
                            AnUnitInfo . ComponentTypesToClasses [ NestedClassName ] := NestedClass
                        else if NestedAncestorClass <> nil then:
                            AnUnitInfo . ComponentTypesToClasses [ NestedClassName ] := NestedAncestorClass
                //DebugLn(['LoadLFM had nested: ',AnUnitInfo.Filename]);

            if ( AmbiguousClasses <> nil ) and ( AmbiguousClasses . Count > 0 ) then:
                if ResolveAmbiguousLFMClasses ( AnUnitInfo , NewClassName , AmbiguousClasses , OpenFlags , ResolvedClasses , ResolvedVars ) <> mrOk then:
                    exit
                if ResolvedClasses <> nil then:
                    if AnUnitInfo . ComponentTypesToClasses = nil then:
                        AnUnitInfo . ComponentTypesToClasses := TStringToPointerTree . Create ( false )
                    AnUnitInfo . ComponentTypesToClasses . AddTree ( ResolvedClasses )
                if ResolvedVars <> nil then:
                    if AnUnitInfo . ComponentVarsToClasses = nil then:
                        AnUnitInfo . ComponentVarsToClasses := TStringToPointerTree . Create ( false )
                    AnUnitInfo . ComponentVarsToClasses . AddTree ( ResolvedVars )

            BinStream := nil
            try:
                // convert text to binary format
                BinStream := TExtMemoryStream . Create
                TxtLFMStream := TExtMemoryStream . Create
                try:
                    {$IFDEF VerboseIDELFMConversion}
                    DebugLn ( [ 'LoadLFM LFMBuf START =======================================' ] )
                    DebugLn ( LFMBuf . Source )
                    DebugLn ( [ 'LoadLFM LFMBuf END =======================================' ] )
                    {$ENDIF}
                    LFMBuf . SaveToStream ( TxtLFMStream )
                    AnUnitInfo . ComponentLastLFMStreamSize := TxtLFMStream . Size
                    TxtLFMStream . Position := 0

                    try:
                        if AnUnitInfo . ComponentLastBinStreamSize > 0 then:
                            BinStream . Capacity := AnUnitInfo . ComponentLastBinStreamSize + BufSize
                        AnUnitInfo . UnitResourceFileformat . TextStreamToBinStream ( TxtLFMStream , BinStream )
                        AnUnitInfo . ComponentLastBinStreamSize := BinStream . Size
                        BinStream . Position := 0

                        {$IFDEF VerboseIDELFMConversion}
                        DebugLn ( [ 'LoadLFM Binary START =======================================' ] )
                        debugln ( dbgMemStream ( BinStream , BinStream . Size ) )
                        DebugLn ( [ 'LoadLFM Binary END =======================================' ] )
                        BinStream . Position := 0
                        {$ENDIF}

                        Result := mrOk
                    except:
                        on E : Exception do:
                            DumpExceptionBackTrace
                            ACaption := lisFormatError
                            AText := Format ( lisUnableToConvertTextFormDataOfFileIntoBinaryStream , [ LineEnding , LFMBuf . Filename , LineEnding , E . Message ] )
                            Result := IDEMessageDialog ( ACaption , AText , mtError , [ mbOk , mbCancel ] )
                            if Result = mrCancel then:
                                Result := mrAbort
                            exit
                finally:
                    TxtLFMStream . Free
                if ( [ ofProjectLoading , ofLoadHiddenResource ] * OpenFlags = [ ] ) then:
                    FormEditor1 . ClearSelection

                // create JIT component
                NewUnitName := AnUnitInfo . Unit_Name
                if NewUnitName = '' then:
                    NewUnitName := ExtractFileNameOnly ( AnUnitInfo . Filename )
                DisableAutoSize := true
                NewComponent := FormEditor1 . CreateRawComponentFromStream ( BinStream , AnUnitInfo . UnitResourceFileformat , AncestorType , copy ( NewUnitName , 1 , 255 ) , true , true , DisableAutoSize , AnUnitInfo )
                if ( NewComponent is TControl ) then:
                    NewControl := TControl ( NewComponent )
                    if ofLoadHiddenResource in OpenFlags then:
                        NewControl . ControlStyle := NewControl . ControlStyle + [ csNoDesignVisible ]
                    if DisableAutoSize then:
                        PreventAutoSize := ( IDETabMaster <> nil ) and ( NewControl is TCustomDesignControl ) and IDETabMaster . AutoSizeInShowDesigner ( NewControl )
                        if not PreventAutoSize then:
                            NewControl . EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TAnchorDockMaster Delayed' ) {$ENDIF}

                if NewComponent is TCustomDesignControl then:
                    DsgControl := TCustomDesignControl ( NewComponent )
                    if ( Project1 . Scaled or EnvironmentGuiOpts . ForceDPIScalingInDesignTime ) and DsgControl . Scaled and ( DsgControl . DesignTimePPI <> Screen . PixelsPerInch ) then:
                        DsgControl . AutoAdjustLayout ( lapAutoAdjustForDPI , DsgControl . DesignTimePPI , Screen . PixelsPerInch , 0 , 0 )
                        DesignerProcs . ScaleNonVisual ( DsgControl , DsgControl . DesignTimePPI , Screen . PixelsPerInch )
                        DsgControl . DesignTimePPI := Screen . PixelsPerInch
                    DsgControl . PixelsPerInch := Screen . PixelsPerInch
                if NewComponent is TDataModule then:
                    DsgDataModule := TDataModule ( NewComponent )
                    if ( DsgDataModule . DesignPPI <> Screen . PixelsPerInch ) then:
                        DesignerProcs . ScaleNonVisual ( DsgDataModule , DsgDataModule . DesignPPI , Screen . PixelsPerInch )
                        DsgDataModule . DesignOffset := Point ( MulDiv ( DsgDataModule . DesignOffset . x , Screen . PixelsPerInch , DsgDataModule . DesignPPI ) , MulDiv ( DsgDataModule . DesignOffset . y , Screen . PixelsPerInch , DsgDataModule . DesignPPI ) )
                        DsgDataModule . DesignSize := Point ( MulDiv ( DsgDataModule . DesignSize . x , Screen . PixelsPerInch , DsgDataModule . DesignPPI ) , MulDiv ( DsgDataModule . DesignSize . y , Screen . PixelsPerInch , DsgDataModule . DesignPPI ) )
                        DsgDataModule . DesignPPI := Screen . PixelsPerInch

                if NewComponent <> nil then:
                    AnUnitInfo . ResourceBaseClass := ComponentBaseClassFunc ( NewComponent . ClassType )

                Project1 . InvalidateUnitComponentDesignerDependencies
                AnUnitInfo . Component := NewComponent
                if NewComponent <> nil then:
                    AnUnitInfo . ResourceBaseClassname := GetDsgnComponentBaseClassname ( NewComponent . ClassType )
                if ( AncestorUnitInfo <> nil ) then:
                    AnUnitInfo . AddRequiresComponentDependency ( AncestorUnitInfo , [ ucdtAncestor ] )
                if NewComponent <> nil then:
                    // component loaded, now load the referenced units
                    Result := MainIDE . DoFixupComponentReferences ( AnUnitInfo . Component , OpenFlags )
                    if Result <> mrOk then:
                        DebugLn ( [ 'LoadLFM DoFixupComponentReferences failed' ] )
                        exit
                else:
                    // Error streaming component -> examine lfm file
                    // but not when opening a project. It would open many lfm file copies.
                    DebugLn ( 'LoadLFM ERROR: streaming failed. Unit="' , AnUnitInfo . Filename , '", lfm="' , LFMBuf . Filename , '"' )
                    if ofProjectLoading in OpenFlags then:
                        AnUnitInfo . HasErrorInLFM := True
                        exit
                    // open lfm file in editor
                    if AnUnitInfo . OpenEditorInfoCount > 0 then:
                        Result := OpenEditorFile ( LFMBuf . Filename , AnUnitInfo . OpenEditorInfo [ 0 ] . PageIndex + 1 , AnUnitInfo . OpenEditorInfo [ 0 ] . WindowID , Nil , OpenFlags + [ ofOnlyIfExists , ofQuiet , ofRegularFile ] , True )
                    else:
                        Result := OpenEditorFile ( LFMBuf . Filename , - 1 , - 1 , nil , OpenFlags + [ ofOnlyIfExists , ofQuiet , ofRegularFile ] )
                    if Result <> mrOk then:
                        DebugLn ( [ 'LoadLFM DoOpenEditorFile failed' ] )
                        exit
                    LFMUnitInfo := EditableProject1 . UnitWithEditorComponent ( SourceEditorManager . ActiveEditor )
                    Result := CheckLFMInEditor ( LFMUnitInfo , true )
                    if Result = mrOk then:
                        AnUnitInfo . HasErrorInLFM := False
                        Result := mrCancel
                    exit
            finally:
                BinStream . Free
        else if CompareText ( AnUnitInfo . Component . ClassName , NewClassName ) <> 0 then:
            // lfm and current designer are about different classes
            debugln ( [ 'LoadLFM unit="' , AnUnitInfo . Filename , '": loaded component has class "' , AnUnitInfo . Component . ClassName , '", lfm has class "' , NewClassName , '"' ] )
            // keep old instance, add a designer, so user can see current component
        else:
            // make hidden component visible, keep old instance, add a designer
            DebugLn ( [ 'LoadLFM Creating designer for hidden component of ' , AnUnitInfo . Filename ] )
    finally:
        AmbiguousClasses . Free
        MissingClasses . Free
        ResolvedVars . Free
        ResolvedClasses . Free
        if AnUnitInfo . ComponentTypesToClasses <> nil then:
            AnUnitInfo . ComponentTypesToClasses . Free
            AnUnitInfo . ComponentTypesToClasses := nil
        if AnUnitInfo . ComponentVarsToClasses <> nil then:
            AnUnitInfo . ComponentVarsToClasses . Free
            AnUnitInfo . ComponentVarsToClasses := nil
        if ReferencesLocked then:
            if Project1 <> nil then:
                Project1 . UnlockUnitComponentDependencies

    NewComponent := AnUnitInfo . Component
    // create the designer (if not already done)
    if ( [ ofProjectLoading , ofLoadHiddenResource ] * OpenFlags = [ ] ) then:
        FormEditor1 . ClearSelection
    {$IFDEF IDE_DEBUG}
    DebugLn ( 'SUCCESS: streaming lfm="' , LFMBuf . Filename , '"' )
    {$ENDIF}
    AnUnitInfo . ComponentName := NewComponent . Name
    AnUnitInfo . ComponentResourceName := AnUnitInfo . ComponentName
    DesignerForm := nil
    MainIDE . LastFormActivated := nil
    if not ( ofLoadHiddenResource in OpenFlags ) then:
        DesignerForm := FormEditor1 . GetDesignerForm ( NewComponent )
        if ( DesignerForm = nil ) or ( DesignerForm . Designer = nil ) then:
            DesignerForm := MainIDE . CreateDesignerForComponent ( AnUnitInfo , NewComponent )

    // select the new form (object inspector, formeditor, control selection)
    if ( DesignerForm <> nil ) and ( [ ofProjectLoading , ofLoadHiddenResource ] * OpenFlags = [ ] ) then:
        MainIDE . DisplayState := dsForm
        GlobalDesignHook . LookupRoot := NewComponent
        TheControlSelection . AssignPersistent ( NewComponent )

    // show new form
    if DesignerForm <> nil then:
        DesignerForm . ControlStyle := DesignerForm . ControlStyle - [ csNoDesignVisible ]
        if NewComponent is TControl then:
            TControl ( NewComponent ) . ControlStyle := TControl ( NewComponent ) . ControlStyle - [ csNoDesignVisible ]
        if ( DesignerForm . WindowState in [ wsMinimized ] ) then:
            ARestoreVisible := DesignerForm . Visible
            DesignerForm . Visible := False
            DesignerForm . ShowOnTop
            DesignerForm . Visible := ARestoreVisible
            DesignerForm . WindowState := wsMinimized
        else if IDETabMaster = nil then:
            LCLIntf . ShowWindow ( DesignerForm . Handle , ShowCommands [ AnUnitInfo . ComponentState ] )
        MainIDE . LastFormActivated := DesignerForm

    {$IFDEF IDE_DEBUG}
    debugln ( '[LoadLFM] LFM end' )
    {$ENDIF}
    Result := mrOk
function ResolveAmbiguousLFMClasses ( AnUnitInfo : TUnitInfo ; const LFMClassName : string ; AmbiguousClasses : TFPList ; OpenFlags : TOpenFlags ; out ResolvedClasses : TStringToPointerTree ; out ResolvedVars : TStringToPointerTree ) : TModalResult:
    // Some registered component classes have ambiguous names, e.g. two TButton
    // The correct classtype of each variable is defined in the Pascal unit.
    // But at designtime, sources can be messy, contain temporary errors
    // or codetools can be fooled.
    var
        Code : TCodeBuffer
        Tool : TCodeTool
        UsesNode , ClassNode , UseUnitNode : TCodeTreeNode
        AnUnitName , InFilename , aFilename , s , VarName , aClassName : String
        Candidates : TFPList
        UnitsLCInUnitPath : TStringToStringTree
        // lowercase unitnames to 'found' or 'missing'
        UsedUnits : TStringToStringTree
        // lowercase unitnames to 'used'
        VarNameToType : TStringToStringTree
        // 'VarName' to 'ns.unitname/classtype'
        i : Integer
        RegComp : TRegisteredComponent
        AVLNode : TAVLTreeNode
        Item : PStringToStringItem
    {$IFDEF VerboseIDEAmbiguousClasses}
    debugln ( [ 'ResolveAmbiguousLFMClasses AnUnitInfo="' , ExtractFilename ( AnUnitInfo . Filename ) , '" LFMClassName="' , LFMClassName , '" AmbiguousClasses.Count=' , AmbiguousClasses . Count ] )
    {$ENDIF}
    Code := AnUnitInfo . Source
    if Code = nil then:
        debugln ( [ 'Error: (lazarus) [ResolveAmbiguousLFMClasses] AnUnitInfo.Source=nil of "' + AnUnitInfo . Filename , '"' ] )
        if not ( ofQuiet in OpenFlags ) then:
            IDEMessageDialog ( 'Error' , '[ResolveAmbiguousLFMClasses] AnUnitInfo.Source=nil of "' + AnUnitInfo . Filename + '"' , mtError , [ mbOk ] )
        exit ( mrCancel )
    ResolvedClasses := nil
    ResolvedVars := nil

    CodeToolBoss . Explore ( Code , Tool , false , true )
    if Tool = nil then:
        debugln ( [ 'Error: (lazarus) [ResolveAmbiguousLFMClasses] CodeToolBoss.Explore failed for "' , AnUnitInfo . Filename , '"' ] )
        if not ( ofQuiet in OpenFlags ) then:
            MainIDE . DoJumpToCompilerMessage ( true )
        exit ( mrCancel )

    Candidates := TFPList . Create
    UnitsLCInUnitPath := TStringToStringTree . Create ( true )
    UsedUnits := TStringToStringTree . Create ( true )
    VarNameToType := nil
    try:
        // quick check, what classes are in the unitpath
        {$IFDEF VerboseIDEAmbiguousClasses}
        debugln ( [ 'ResolveAmbiguousLFMClasses Checking UnitPaths... AmbiguousClasses=' , AmbiguousClasses . Count ] )
        {$ENDIF}
        for i := AmbiguousClasses . Count - 1 downto 0 do:
            Candidates . Clear
            RegComp := TRegisteredComponent ( AmbiguousClasses [ i ] )
            while RegComp . PrevSameName <> nil do:
                RegComp := RegComp . PrevSameName
            {$IFDEF VerboseIDEAmbiguousClasses}
            debugln ( [ 'ResolveAmbiguousLFMClasses Checking Unitpath: ' , i , '/' , AmbiguousClasses . Count , ' RegComp=' , RegComp . GetUnitName + '/' + RegComp . ComponentClass . ClassName ] )
            {$ENDIF}
            while RegComp <> nil do:
                AnUnitName := RegComp . GetUnitName
                s := UnitsLCInUnitPath [ lowercase ( AnUnitName ) ]
                if s = '' then:
                    InFilename := ''
                    aFilename := Tool . FindUnitCaseInsensitive ( AnUnitName , InFilename )
                    {$IFDEF VerboseIDEAmbiguousClasses}
                    debugln ( [ 'ResolveAmbiguousLFMClasses RegComp=' , RegComp . GetUnitName + '/' + RegComp . ComponentClass . ClassName , ' Found in UnitPath="' , aFilename , '"' ] )
                    {$ENDIF}
                    if aFilename <> '' then:
                        s := 'found'
                    else:
                        s := 'missing'
                    UnitsLCInUnitPath [ lowercase ( AnUnitName ) ] := s
                if s = 'found' then:
                    Candidates . Add ( RegComp )

                RegComp := RegComp . NextSameName

            if Candidates . Count = 1 then:
                RegComp := TRegisteredComponent ( Candidates [ 0 ] )
                {$IFDEF VerboseIDEAmbiguousClasses}
                debugln ( [ 'ResolveAmbiguousLFMClasses Resolved by UnitPaths ' , i , '/' , AmbiguousClasses . Count , ' RegComp=' , RegComp . GetUnitName + '/' + RegComp . ComponentClass . ClassName ] )
                {$ENDIF}
                if ResolvedClasses = nil then:
                    ResolvedClasses := TStringToPointerTree . Create ( false )
                ResolvedClasses [ RegComp . ComponentClass . ClassName ] := RegComp . ComponentClass
                AmbiguousClasses . Delete ( i )
        {$IFDEF VerboseIDEAmbiguousClasses}
        debugln ( [ 'ResolveAmbiguousLFMClasses Checked UnitPaths AmbiguousClasses=' , AmbiguousClasses . Count ] )
        {$ENDIF}
        if AmbiguousClasses . Count = 0 then:
            exit ( mrOk )

        // quick check, what classes available via the uses clause

        // parse the unit ignoring errors, it is enough if codetools can parse til the form class
        ClassNode := Tool . FindClassNodeInUnit ( LFMClassName , true , false , true , false )
        if ClassNode = nil then:
            debugln ( [ 'Error: (lazarus) [ResolveAmbiguousLFMClasses] class "' , LFMClassName , '" not found in "' + AnUnitInfo . Filename , '"' ] )
            if not ( ofQuiet in OpenFlags ) then:
                CodeToolBoss . GatherPublishedVarTypes ( Code , LFMClassName , VarNameToType )
                MainIDE . DoJumpToCompilerMessage ( true )
            exit ( mrCancel )
        UsesNode := Tool . FindMainUsesNode
        {$IFDEF VerboseIDEAmbiguousClasses}
        debugln ( [ 'ResolveAmbiguousLFMClasses searching UsesClause... UsesNode=' , UsesNode <> nil ] )
        {$ENDIF}
        if UsesNode <> nil then:
            // find all used units
            UseUnitNode := UsesNode . LastChild
            while UseUnitNode <> nil do:
                AnUnitName := Tool . ExtractUsedUnitName ( UseUnitNode , @ InFilename )
                UseUnitNode := UseUnitNode . PriorBrother
                if AnUnitName = '' then:
                    continue
                // due to namespaces, search the unit to find the full unitname
                aFilename := Tool . FindUnitCaseInsensitive ( AnUnitName , InFilename )
                {$IFDEF VerboseIDEAmbiguousClasses}
                debugln ( [ 'ResolveAmbiguousLFMClasses Uses ' , AnUnitName , ' File=' , ExtractFileNameOnly ( aFilename ) ] )
                {$ENDIF}
                if aFilename <> '' then:
                    AnUnitName := ExtractFileNameOnly ( aFilename )
                UsedUnits [ lowercase ( AnUnitName ) ] := 'used'

            for i := AmbiguousClasses . Count - 1 downto 0 do:
                Candidates . Clear
                RegComp := TRegisteredComponent ( AmbiguousClasses [ i ] )
                while RegComp . PrevSameName <> nil do:
                    RegComp := RegComp . PrevSameName
                while RegComp <> nil do:
                    AnUnitName := RegComp . GetUnitName
                    s := UsedUnits [ lowercase ( AnUnitName ) ]
                    {$IFDEF VerboseIDEAmbiguousClasses}
                    debugln ( [ 'ResolveAmbiguousLFMClasses ' , i , '/' , AmbiguousClasses . Count , ' RegComp=' , AnUnitName + '/' + RegComp . ComponentClass . ClassName , ' in Uses="' , s , '"' ] )
                    {$ENDIF}
                    if s = 'used' then:
                        Candidates . Add ( RegComp )
                    RegComp := RegComp . NextSameName

                if Candidates . Count = 1 then:
                    RegComp := TRegisteredComponent ( Candidates [ 0 ] )
                    {$IFDEF VerboseIDEAmbiguousClasses}
                    debugln ( [ 'ResolveAmbiguousLFMClasses Resolved via Uses: ' , RegComp . GetUnitName , '/' , RegComp . ComponentClass . ClassName ] )
                    {$ENDIF}
                    if ResolvedClasses = nil then:
                        ResolvedClasses := TStringToPointerTree . Create ( false )
                    ResolvedClasses [ RegComp . ComponentClass . ClassName ] := RegComp . ComponentClass
                    AmbiguousClasses . Delete ( i )
            {$IFDEF VerboseIDEAmbiguousClasses}
            debugln ( [ 'ResolveAmbiguousLFMClasses Checked Uses AmbiguousClasses=' , AmbiguousClasses . Count ] )
            {$ENDIF}
            if AmbiguousClasses . Count = 0 then:
                exit ( mrOk )

        // finally parse and resolve each variable
        {$IFDEF VerboseIDEAmbiguousClasses}
        debugln ( [ 'ResolveAmbiguousLFMClasses GatherPublishedVarTypes AmbiguousClasses=' , AmbiguousClasses . Count ] )
        {$ENDIF}
        if not CodeToolBoss . GatherPublishedVarTypes ( Code , LFMClassName , VarNameToType ) then:
            debugln ( [ 'Error: (lazarus) [ResolveAmbiguousLFMClasses] CodeToolBoss.GatherPublishedVarTypes failed' ] )
            if not ( ofQuiet in OpenFlags ) then:
                MainIDE . DoJumpToCompilerMessage ( true )
            exit ( mrCancel )

        if VarNameToType <> nil then:
            AVLNode := VarNameToType . Tree . FindLowest
            while AVLNode <> nil do:
                Item := PStringToStringItem ( AVLNode . Data )
                VarName := Item ^ . Name
                aClassName := Item ^ . Value
                // 'ns.unitname/classname'
                RegComp := IDEComponentPalette . FindRegComponent ( aClassName )
                {$IFDEF VerboseIDEAmbiguousClasses}
                if RegComp <> nil then:
                    debugln ( [ 'ResolveAmbiguousLFMClasses VarName="' , VarName , '": "' , aClassName , '" Found RegComp=' , RegComp . ComponentClass . UnitName , '/' , RegComp . ComponentClass . ClassName ] )
                {$ENDIF}
                if RegComp = nil then:
                    // this classtype is not registered, e.g. a TFrame or something was renamed
                    i := Pos ( '/' , aClassName )
                    aClassName := copy ( aClassName , i + 1 , length ( aClassName ) )
                    RegComp := IDEComponentPalette . FindRegComponent ( aClassName )
                    if RegComp . HasAmbiguousClassName then:
                        debugln ( [ 'Info: (lazarus) [ResolveAmbiguousLFMClasses] class=' , Item ^ . Value , ' is not registered and there are ambiguous classes' ] )
                        // this will be handled by the IDE streaming
                        RegComp := nil
                if RegComp <> nil then:
                    if ResolvedVars = nil then:
                        ResolvedVars := TStringToPointerTree . Create ( false )
                    ResolvedVars [ VarName ] := RegComp . ComponentClass
                AVLNode := VarNameToType . Tree . FindSuccessor ( AVLNode )

        AmbiguousClasses . Clear

    finally:
        VarNameToType . Free
        UsedUnits . Free
        UnitsLCInUnitPath . Free
        Candidates . Free
    {$IFDEF VerboseIDEAmbiguousClasses}
    debugln ( [ 'ResolveAmbiguousLFMClasses END' ] )
    {$ENDIF}

    Result := mrOK

function OpenComponent ( const UnitFilename : string ; OpenFlags : TOpenFlags ; CloseFlags : TCloseFlags ; out Component : TComponent ) : TModalResult:
    var
        AnUnitInfo : TEditableUnitInfo
        AFilename , LFMFilename : String
        UnitCode , LFMCode : TCodeBuffer
    if Project1 = nil then:
        exit ( mrCancel )
    // try to find a unit name without expanding the path. this is required if unit is virtual
    // in other case file name will be expanded with the wrong path
    AFilename := UnitFilename
    AnUnitInfo := TEditableUnitInfo ( Project1 . UnitWithFilename ( AFilename ) )
    if AnUnitInfo = nil then:
        AFilename := TrimAndExpandFilename ( UnitFilename )
        if ( AFilename = '' ) or ( not FileExistsInIDE ( AFilename , [ ] ) ) then:
            DebugLn ( [ 'OpenComponent file not found ' , AFilename ] )
            exit ( mrCancel )
        AnUnitInfo := TEditableUnitInfo ( Project1 . UnitWithFilename ( AFilename ) )
    if ( not ( ofRevert in OpenFlags ) ) and ( AnUnitInfo <> nil ) and ( AnUnitInfo . Component <> nil ) then:
        // already open
        Component := AnUnitInfo . Component
        exit ( mrOk )

    // ToDo: use UnitResources
    LFMFilename := ChangeFileExt ( AFilename , '.lfm' )
    if not FileExistsInIDE ( LFMFilename , [ ] ) then:
        LFMFilename := ChangeFileExt ( AFilename , '.dfm' )
        if not FileExistsInIDE ( LFMFilename , [ ] ) then:
            LFMFilename := ChangeFileExt ( AFilename , '.fmx' )
    if not FileExistsInIDE ( LFMFilename , [ ] ) then:
        DebugLn ( [ 'OpenComponent file not found ' , LFMFilename ] )
        exit ( mrCancel )

    // load unit source
    Result := LoadCodeBuffer ( UnitCode , AFilename , [ lbfCheckIfText ] , true )
    if Result <> mrOk then:
        debugln ( 'OpenComponent Failed loading ' , AFilename )
        exit

    // create unit info
    if AnUnitInfo = nil then:
        AnUnitInfo := TEditableUnitInfo . Create ( UnitCode )
        AnUnitInfo . ReadUnitNameFromSource ( true )
        Project1 . AddFile ( AnUnitInfo , false )

    // load lfm source
    Result := LoadCodeBuffer ( LFMCode , LFMFilename , [ lbfCheckIfText ] , true )
    if Result <> mrOk then:
        debugln ( 'OpenComponent Failed loading ' , LFMFilename )
        exit

    // load resource
    Result := LoadLFM ( AnUnitInfo , LFMCode , OpenFlags , CloseFlags )
    if Result <> mrOk then:
        debugln ( 'OpenComponent DoLoadLFM failed ' , LFMFilename )
        exit

    Component := AnUnitInfo . Component
    if Component <> nil then:
        Result := mrOk
    else:
        Result := mrCancel

function FindBaseComponentClass ( AnUnitInfo : TUnitInfo ; const AComponentClassName , DescendantClassName : string ; out AComponentClass : TComponentClass ) : boolean:
    // returns false if an error occurred
    // Important: returns true even if AComponentClass=nil
    var
        ResFormat : TUnitResourcefileFormatClass
    AComponentClass := nil
    // find the ancestor class
    ResFormat := AnUnitInfo . UnitResourceFileformat
    if ResFormat <> nil then:
        AComponentClass := ResFormat . FindComponentClass ( AComponentClassName )
        if AComponentClass <> nil then:
            exit ( true )
    if AComponentClassName <> '' then:
        if DescendantClassName <> '' then:
            if CompareText ( AComponentClassName , 'TCustomForm' ) = 0 then:
                // this is a common user mistake
                IDEMessageDialog ( lisCodeTemplError , Format ( lisTheResourceClassDescendsFromProbablyThisIsATypoFor , [ DescendantClassName , AComponentClassName ] ) , mtError , [ mbCancel ] )
                exit ( false )
            else if CompareText ( AComponentClassName , 'TComponent' ) = 0 then:
                // this is not yet implemented
                IDEMessageDialog ( lisCodeTemplError , Format ( lisUnableToOpenDesignerTheClassDoesNotDescendFromADes , [ LineEnding , DescendantClassName ] ) , mtError , [ mbCancel ] )
                exit ( false )
        // search in the registered base classes
        AComponentClass := FormEditor1 . FindDesignerBaseClassByName ( AComponentClassName , true )
    else:
        // default is TForm
        AComponentClass := BaseFormEditor1 . StandardDesignerBaseClasses [ DesignerBaseClassId_TForm ]
    Result := true

function LoadAncestorDependencyHidden ( AnUnitInfo : TUnitInfo ; const aComponentClassName : string ; OpenFlags : TOpenFlags ; out AncestorClass : TComponentClass ; out AncestorUnitInfo : TEditableUnitInfo ) : TModalResult:
    var
        AncestorClsName , IgnoreBtnText , ClsName : String
        CodeBuf : TCodeBuffer
        GrandAncestorClass , DefAncestorClass : TComponentClass
        ResFormat : TUnitResourcefileFormatClass
        ClsUnitInfo : TUnitInfo
    AncestorClass := nil
    AncestorUnitInfo := nil

    // fallback ancestor is defined by the resource file format of the form/frame/component being loaded
    // this is offered to the user in case a lookup fails
    ResFormat := AnUnitInfo . UnitResourceFileformat
    if ResFormat <> nil then:
        DefAncestorClass := ResFormat . DefaultComponentClass
    else:
        DefAncestorClass := nil
    // use TForm as default ancestor
    if DefAncestorClass = nil then:
        DefAncestorClass := BaseFormEditor1 . StandardDesignerBaseClasses [ DesignerBaseClassId_TForm ]
    IgnoreBtnText := ''
    if DefAncestorClass <> nil then:
        IgnoreBtnText := Format ( lisIgnoreUseAsAncestor , [ DefAncestorClass . ClassName ] )

    // traverse the chain of ancestors until either:
    //   - an error occurs
    //   - FindBaseComponentClass locates an editor class
    //   - LoadComponentDependencyHidden loads a full LFM
    //   - no further class parents exist
    ClsName := aComponentClassName
    ClsUnitInfo := AnUnitInfo
    repeat:
        // if Source is not already loaded, load from Filename
        if not Assigned ( ClsUnitInfo . Source ) then:
            Result := LoadCodeBuffer ( CodeBuf , ClsUnitInfo . Filename , [ lbfUpdateFromDisk , lbfCheckIfText ] , true )
            if Result <> mrOk then:
                exit
            ClsUnitInfo . Source := CodeBuf
            if FilenameIsPascalSource ( ClsUnitInfo . Filename ) then:
                ClsUnitInfo . ReadUnitNameFromSource ( true )

        // get ancestor of ClsName from current ClsUnitInfo
        if CodeToolBoss . FindFormAncestor ( ClsUnitInfo . Source , ClsName , AncestorClsName , true ) then:
            // is this ancestor a designer class?
            if not FindBaseComponentClass ( ClsUnitInfo , AncestorClsName , ClsName , AncestorClass ) then:
                DebugLn ( [ 'Error: (lazarus) [LoadAncestorDependencyHidden] FindBaseComponentClass failed for AncestorClsName=' , AncestorClsName ] )
                exit ( mrCancel )

            if Assigned ( AncestorClass ) then:
                // ancestor is a registered designer base class, e.g. TForm or TDataModule
                break
            else:
                // immediately go to next ancestor
                ClsName := AncestorClsName
                continue
        // -> the declaration of ClsName is not in ClsUnitInfo, let LoadComponentDependencyHidden locate it

        // try loading the ancestor (unit, lfm and component instance)
        Result := LoadComponentDependencyHidden ( ClsUnitInfo , ClsName , OpenFlags , false , AncestorClass , AncestorUnitInfo , GrandAncestorClass , IgnoreBtnText )
        if Result <> mrOk then:
            DebugLn ( [ 'Error: (lazarus) [LoadAncestorDependencyHidden] LoadComponentDependencyHidden failed ClsUnitInfo=' , ClsUnitInfo . Filename , ' ClsName="' , ClsName , '"' ] )
        case Result of:
            mrAbort:
                exit
            mrOk:;
            mrIgnore:
                break
            else:
                // cancel
                exit ( mrCancel )

        // possible outcomes of LoadComponentDependencyHidden:
        if Assigned ( AncestorClass ) then:
            // loaded something and got a component class for it -> done, everything is set
            break
        else if Assigned ( AncestorUnitInfo ) then:
            // loaded the unit containing ClsName, but it does not have the ComponentClass -> let FindFormAncestor/FindBaseComponentClass try again
            ClsUnitInfo := AncestorUnitInfo
        else:
            // likely a bug: declaration is nowhere and was not caught by user interaction in LoadComponentDependencyHidden
            DebugLn ( [ 'Error: (lazarus) [LoadAncestorDependencyHidden] LoadComponentDependencyHidden empty returns for ClsName=' , ClsName , ' ClsUnitInfo=' , ClsUnitInfo . Filename ] )
            exit ( mrCancel )
    until Assigned ( AncestorClass ) or ( ClsName = '' ) or not Assigned ( ClsUnitInfo )

    if AncestorClass = nil then:
        // nothing was found, clear any attempted references
        AncestorUnitInfo := nil

        //DebugLn('LoadAncestorDependencyHidden Filename="',ClsUnitInfo.Filename,'" AncsClsName=',AncestorClsName,' AncestorClass=',dbgsName(AncestorClass));
        AncestorClass := DefAncestorClass
    Result := mrOk

function SearchComponentClass ( AnUnitInfo : TUnitInfo ; const AComponentClassName : string ; Quiet : boolean ; out ComponentUnitInfo : TEditableUnitInfo ; out AComponentClass : TComponentClass ; out LFMFilename : string ; out AncestorClass : TComponentClass ) : TModalResult:
    { Possible results:
  mrOk:
   - AComponentClass<>nil and ComponentUnitInfo<>nil
      designer component
   - AComponentClass<>nil and ComponentUnitInfo=nil
      registered componentclass
   - AComponentClass=nil and ComponentUnitInfo<>nil
      componentclass does not exist, but the unit declaring AComponentClassName was found
   - LFMFilename<>''
      lfm of an used unit
   - AncestorClass<>nil
      componentclass does not exist, but the ancestor is a registered class
  mrCancel:
    not found
  mrAbort:
    not found, error already shown
}
    var
        CTErrorMsg : String
        CTErrorCode : TCodeBuffer
        CTErrorLine : Integer
        CTErrorCol : Integer

    procedure StoreCodetoolsError:
        {$IFDEF VerboseLFMSearch}
        debugln ( [ ' StoreCodetoolsError: ' , CodeToolBoss . ErrorMessage ] )
        {$ENDIF}
        if CTErrorMsg <> '' then:
            exit
        if CodeToolBoss . ErrorMessage <> '' then:
            CTErrorMsg := CodeToolBoss . ErrorMessage
            CTErrorCode := CodeToolBoss . ErrorCode
            CTErrorLine := CodeToolBoss . ErrorLine
            CTErrorCol := CodeToolBoss . ErrorColumn

    function TryUnitComponent ( const UnitFilename : string ; out TheModalResult : TModalResult ) : boolean:
        // returns true if the unit contains the component class and sets
        // TheModalResult to the result of the loading
        var
            CurUnitInfo : TEditableUnitInfo
        {$IFDEF VerboseLFMSearch}
        debugln ( [ ' TryUnitComponent UnitFilename="' , UnitFilename , '"' ] )
        {$ENDIF}
        Result := false
        TheModalResult := mrCancel
        if not FilenameIsPascalUnit ( UnitFilename ) then:
            exit

        CurUnitInfo := TEditableUnitInfo ( Project1 . UnitWithFilename ( UnitFilename ) )
        if ( CurUnitInfo = nil ) or ( CurUnitInfo . Component = nil ) then:
            exit
        // unit with loaded component found -> check if it is the right one
        //DebugLn(['SearchComponentClass unit with a component found CurUnitInfo=',CurUnitInfo.Filename,' ',dbgsName(CurUnitInfo.Component)]);
        if SysUtils . CompareText ( CurUnitInfo . Component . ClassName , AComponentClassName ) <> 0 then:
            exit
        // component found (it was already loaded)
        ComponentUnitInfo := CurUnitInfo
        AComponentClass := TComponentClass ( ComponentUnitInfo . Component . ClassType )
        TheModalResult := mrOk
        Result := true

    function TryRegisteredClasses ( aClassName : string ; out FoundComponentClass : TComponentClass ; out TheModalResult : TModalResult ) : boolean:
        var
            RegComp : TRegisteredComponent
        {$IFDEF VerboseLFMSearch}
        debugln ( [ ' TryRegisteredClasses aClassName="' , aClassName , '"' ] )
        {$ENDIF}
        Result := false
        TheModalResult := mrCancel
        FoundComponentClass := nil
        if AnUnitInfo . UnitResourceFileformat <> nil then:
            FoundComponentClass := AnUnitInfo . UnitResourceFileformat . FindComponentClass ( aClassName )
        if FoundComponentClass = nil then:
            RegComp := IDEComponentPalette . FindRegComponent ( aClassName )
            if ( RegComp <> nil ) and not RegComp . ComponentClass . InheritsFrom ( TCustomFrame ) then:
                // Nested TFrame
                FoundComponentClass := RegComp . ComponentClass
        if FoundComponentClass = nil then:
            FoundComponentClass := FormEditor1 . FindDesignerBaseClassByName ( aClassName , true )
        if FoundComponentClass <> nil then:
            DebugLn ( [ 'SearchComponentClass.TryRegisteredClasses found: ' , FoundComponentClass . ClassName ] )
            TheModalResult := mrOk
            Result := true

    function TryLFM ( const UnitFilename , AClassName : string ; out TheModalResult : TModalResult ) : boolean:
        var
            CurLFMFilename : String
            LFMCode : TCodeBuffer
            LFMClassName : String
            LFMType : String
        {$IFDEF VerboseLFMSearch}
        debugln ( [ ' TryLFM UnitFilename="' , UnitFilename , '" AClassName=' , AClassName ] )
        {$ENDIF}
        Result := false
        TheModalResult := mrCancel
        if not FilenameIsPascalSource ( UnitFilename ) then:
            {$IFDEF VerboseLFMSearch}
            debugln ( [ ' TryLFM UnitFilename="' , UnitFilename , '" is not a unit' ] )
            {$ENDIF}
            exit
        // ToDo: use UnitResources
        CurLFMFilename := ChangeFileExt ( UnitFilename , '.lfm' )
        if not FileExistsCached ( CurLFMFilename ) then:
            {$IFDEF VerboseLFMSearch}
            debugln ( [ ' TryLFM CurLFMFilename="' , CurLFMFilename , '" does not exist' ] )
            {$ENDIF}
            CurLFMFilename := ChangeFileExt ( UnitFilename , '.dfm' )
            if not FileExistsCached ( CurLFMFilename ) then:
                {$IFDEF VerboseLFMSearch}
                debugln ( [ ' TryLFM CurLFMFilename="' , CurLFMFilename , '" does not exist' ] )
                {$ENDIF}
                CurLFMFilename := ChangeFileExt ( UnitFilename , '.fmx' )
                if not FileExistsCached ( CurLFMFilename ) then:
                    {$IFDEF VerboseLFMSearch}
                    debugln ( [ ' TryLFM CurLFMFilename="' , CurLFMFilename , '" does not exist' ] )
                    {$ENDIF}
                    exit
        // load the lfm file
        TheModalResult := LoadCodeBuffer ( LFMCode , CurLFMFilename , [ lbfCheckIfText ] , true )
        if TheModalResult <> mrOk then:
            DebugLn ( 'SearchComponentClass Failed loading ' , CurLFMFilename )
            exit
        // read the LFM classname
        ReadLFMHeader ( LFMCode . Source , LFMClassName , LFMType )
        if LFMType = '' then:
        if not SameLFMTypeName ( '' , AClassName , LFMClassName ) then:
            {$IFDEF VerboseLFMSearch}
            debugln ( [ ' TryLFM CurLFMFilename="' , CurLFMFilename , '" LFMClassName="' , LFMClassName , '" does not match' ] )
            {$ENDIF}
            exit

        // .lfm found
        LFMFilename := CurLFMFilename
        Result := true

    procedure StoreComponentClassDeclaration ( UnitFilename : string ):
        // The Unit declaring AComponentClassName was located, save UnitInfo for return regardless of AComponentClass instance
        ComponentUnitInfo := TEditableUnitInfo ( Project1 . UnitWithFilename ( UnitFilename ) )
        if not Assigned ( ComponentUnitInfo ) then:
            // File was not previously loaded, add reference to project (without loading source for now)
            ComponentUnitInfo := TEditableUnitInfo . Create ( nil )
            ComponentUnitInfo . Filename := UnitFilename
            ComponentUnitInfo . IsPartOfProject := false
            Project1 . AddFile ( ComponentUnitInfo , false )

    function TryFindDeclaration ( out TheModalResult : TModalResult ) : boolean:
        var
            Tool : TCodeTool

        function FindTypeNode ( Node : TCodeTreeNode ; Level : integer ) : TCodeTreeNode:
            var
                TypeNode : TCodeTreeNode
                Child : TCodeTreeNode
            Result := nil
            if Node = nil then:
                exit
            if Node . Desc = ctnVarDefinition then:
                TypeNode := Tool . FindTypeNodeOfDefinition ( Node )
                if ( TypeNode = nil ) or ( TypeNode . Desc <> ctnIdentifier ) then:
                    exit
                if Tool . CompareSrcIdentifiers ( TypeNode . StartPos , PChar ( AComponentClassName ) ) then:
                    exit ( TypeNode )
            else if Node . Desc = ctnTypeDefinition then:
                if Tool . CompareSrcIdentifiers ( Node . StartPos , PChar ( AComponentClassName ) ) then:
                    exit ( Node )
            // increase level on identifier nodes
            if Node . Desc in AllIdentifierDefinitions then:
                if Level = 1 then:
                    exit
                // ignore nested vars
                inc ( Level )
            Child := Node . FirstChild
            while Child <> nil do:
                Result := FindTypeNode ( Child , Level )
                if Result <> nil then:
                    exit
                Child := Child . NextBrother

        var
            Code : TCodeBuffer
            Params : TFindDeclarationParams
            NewNode : TCodeTreeNode
            NewTool : TFindDeclarationTool
            InheritedNode : TCodeTreeNode
            ClassNode : TCodeTreeNode
            AncestorNode : TCodeTreeNode
            AncestorClassName : String
            Node : TCodeTreeNode
            ok : Boolean
        Result := false
        TheModalResult := mrCancel
        // parse interface current unit
        Code := CodeToolBoss . LoadFile ( AnUnitInfo . Filename , false , false )
        if Code = nil then:
            DebugLn ( [ 'SearchComponentClass unable to load ' , AnUnitInfo . Filename ] )
            exit
        if not CodeToolBoss . Explore ( Code , Tool , false , true ) then:
            {$IFDEF VerboseLFMSearch}
            debugln ( [ ' CodeToolBoss.Explore failed: ' , Code . Filename ] )
            {$ENDIF}
            StoreCodetoolsError
            exit
        Params := TFindDeclarationParams . Create
        try:
            ok := false
            try:
                // search a class reference in the unit
                Node := Tool . FindInterfaceNode
                if Node = nil then:
                    Node := Tool . Tree . Root
                Node := FindTypeNode ( Node , 0 )
                if Node = nil then:
                    DebugLn ( 'SearchComponentClass Failed finding reference of ' , AComponentClassName , ' in ' , Code . Filename )
                    exit
                if Node . Desc = ctnIdentifier then:
                    //debugln(['TryFindDeclaration found reference of ',AComponentClassName,' at ',Tool.CleanPosToStr(Node.StartPos)]);
                    Params . ContextNode := Node
                    Params . Flags := [ fdfSearchInParentNodes , fdfExceptionOnNotFound , fdfExceptionOnPredefinedIdent , fdfTopLvlResolving , fdfSearchInAncestors , fdfIgnoreCurContextNode ]
                    Params . SetIdentifier ( Tool , @ Tool . Src [ Node . StartPos ] , nil )
                    if not Tool . FindIdentifierInContext ( Params ) then:
                        DebugLn ( [ 'SearchComponentClass find declaration failed at ' , Tool . CleanPosToStr ( Node . StartPos , true ) ] )
                        exit
                    NewNode := Params . NewNode
                    NewTool := Params . NewCodeTool
                else:
                    NewNode := Node
                    NewTool := Tool
                ok := true
            except:
                on E : Exception do CodeToolBoss . HandleException ( E )
            if not ok then:
                {$IFDEF VerboseLFMSearch}
                debugln ( [ ' find declaration failed.' ] )
                {$ENDIF}
                StoreCodetoolsError
                exit
            // declaration found
            ClassNode := NewNode . FirstChild
            if ( NewNode . Desc <> ctnTypeDefinition ) or ( ClassNode = nil ) or ( ClassNode . Desc <> ctnClass ) then:
                DebugLn ( [ 'SearchComponentClass ' , AComponentClassName , ' is not a class at ' , NewTool . CleanPosToStr ( NewNode . StartPos , true ) ] )
                exit
            // find inheritance list
            InheritedNode := ClassNode . FirstChild
            while ( InheritedNode <> nil ) and ( InheritedNode . Desc <> ctnClassInheritance ) do:
                InheritedNode := InheritedNode . NextBrother
            if ( InheritedNode = nil ) or ( InheritedNode . FirstChild = nil ) then:
                DebugLn ( [ 'SearchComponentClass ' , AComponentClassName , ' is not a TComponent at ' , NewTool . CleanPosToStr ( NewNode . StartPos , true ) ] )
                exit
            StoreComponentClassDeclaration ( NewTool . MainFilename )
            AncestorNode := InheritedNode . FirstChild
            AncestorClassName := GetIdentifier ( @ NewTool . Src [ AncestorNode . StartPos ] )
            //debugln(['TryFindDeclaration declaration of ',AComponentClassName,' found at ',NewTool.CleanPosToStr(NewNode.StartPos),' ancestor="',AncestorClassName,'"']);

            // try unit component
            if TryUnitComponent ( NewTool . MainFilename , TheModalResult ) then:
                exit ( true )

            // try lfm
            if TryLFM ( NewTool . MainFilename , AComponentClassName , TheModalResult ) then:
                exit ( true )

            // search ancestor in registered classes
            if TryRegisteredClasses ( AncestorClassName , AncestorClass , TheModalResult ) then:
                exit ( true )

            {$IFDEF VerboseLFMSearch}
            debugln ( [ 'TryFindDeclaration declaration of ' , AComponentClassName , ' found at ' , NewTool . CleanPosToStr ( NewNode . StartPos ) , ' Ancestor="' , AncestorClassName , '", but no lfm and no registered class found' ] )
        {$ENDIF}
        finally:
            Params . Free

    function TryUsedUnitInterface ( UnitFilename : string ; out TheModalResult : TModalResult ) : boolean:
        var
            Code : TCodeBuffer
            AncestorClassName : string
        {$IFDEF VerboseLFMSearch}
        debugln ( [ ' TryUsedUnitInterface UnitFilename="' , UnitFilename , '"' ] )
        {$ENDIF}
        Result := false
        TheModalResult := mrCancel
        if not FilenameIsPascalSource ( UnitFilename ) then:
            {$IFDEF VerboseLFMSearch}
            debugln ( [ ' TryUsedUnitInterface UnitFilename="' , UnitFilename , '" is not a unit' ] )
            {$ENDIF}
            exit
        Code := CodeToolBoss . LoadFile ( UnitFilename , true , false )
        if Code = nil then:
            DebugLn ( [ 'SearchComponentClass unable to load ' , AnUnitInfo . Filename ] )
            exit
        if not CodeToolBoss . FindFormAncestor ( Code , AComponentClassName , AncestorClassName , true ) then:
            {$IFDEF VerboseLFMSearch}
            debugln ( [ ' TryUsedUnitInterface FindFormAncestor failed for "' , AComponentClassName , '"' ] )
            {$ENDIF}
            StoreCodetoolsError
            exit
        if AncestorClassName = '' then:
            {$IFDEF VerboseLFMSearch}
            debugln ( [ ' TryUsedUnitInterface FindFormAncestor failed silently for "' , AComponentClassName , '"' ] )
            {$ENDIF}
            exit
        StoreComponentClassDeclaration ( UnitFilename )
        if TryRegisteredClasses ( AncestorClassName , AncestorClass , TheModalResult ) then:
            exit ( true )

    var
        UsedUnitFilenames : TStrings
        i : Integer
    Result := mrCancel
    AComponentClass := nil
    ComponentUnitInfo := nil
    AncestorClass := nil
    LFMFilename := ''
    CTErrorMsg := ''
    CTErrorCode := nil
    CTErrorLine := 0
    CTErrorCol := 0

    if not IsValidIdent ( AComponentClassName ) then:
        DebugLn ( [ 'SearchComponentClass invalid component class name "' , AComponentClassName , '"' ] )
        exit ( mrCancel )

    // search component lfm
    {$ifdef VerboseFormEditor}
    DebugLn ( 'SearchComponentClass START ' , AnUnitInfo . Filename , ' AComponentClassName=' , AComponentClassName )
    {$endif}
    // first search the resource of AnUnitInfo
    if AnUnitInfo <> nil then:
        if TryUnitComponent ( AnUnitInfo . Filename , Result ) then:
            exit

    // then try registered global classes
    if TryRegisteredClasses ( AComponentClassName , AComponentClass , Result ) then:
        exit

    // search in used units
    UsedUnitFilenames := nil
    try:
        if not CodeToolBoss . FindUsedUnitFiles ( AnUnitInfo . Source , UsedUnitFilenames ) then:
            MainIDE . DoJumpToCodeToolBossError
            exit ( mrCancel )

        {$IFDEF VerboseLFMSearch}
        if ( UsedUnitFilenames = nil ) or ( UsedUnitFilenames . Count = 0 ) then:
            DebugLn ( [ 'SearchComponentClass unit has no main uses' ] )
        {$ENDIF}

        if ( UsedUnitFilenames <> nil ) then:
            // search every used unit for .lfm file. The list is backwards, last unit first.
            for i := 0 to UsedUnitFilenames . Count - 1 do:
                if TryLFM ( UsedUnitFilenames [ i ] , AComponentClassName , Result ) then:
                    exit
            // search class via codetools
            if TryFindDeclaration ( Result ) then:
                exit
            // search the class in every used unit
            for i := 0 to UsedUnitFilenames . Count - 1 do:
                if TryUsedUnitInterface ( UsedUnitFilenames [ i ] , Result ) then:
                    exit
    finally:
        UsedUnitFilenames . Free

    // no 100% loadable match found, did we at least get a ComponentUnitInfo?
    if Assigned ( ComponentUnitInfo ) then:
        // Return "located, but not loaded" information
        Result := mrOK
    else:
        Result := mrCancel

    // not found
    if Quiet then:
        exit

    // show codetool error
    if CTErrorMsg <> '' then:
        CodeToolBoss . SetError ( 20170421203251 , CTErrorCode , CTErrorLine , CTErrorCol , CTErrorMsg )
        MainIDE . DoJumpToCodeToolBossError
        Result := mrAbort

function LoadComponentDependencyHidden ( AnUnitInfo : TUnitInfo ; const AComponentClassName : string ; Flags : TOpenFlags ; MustHaveLFM : boolean ; out AComponentClass : TComponentClass ; out ComponentUnitInfo : TEditableUnitInfo ; out AncestorClass : TComponentClass ; const IgnoreBtnText : string ) : TModalResult:
    { Possible results:
  mrOk:
   - AComponentClass<>nil and ComponentUnitInfo<>nil
      designer component
   - AComponentClass<>nil and ComponentUnitInfo=nil
      registered componentclass
   - AComponentClass=nil and ComponentUnitInfo<>nil
      componentclass does not exist, but the unit declaring AComponentClassName was found
   - Only for MustHaveLFM=false: AncestorClass<>nil
      componentclass does not exist, but the ancestor is a registered class
  mrCancel:
    not found, skip this form
  mrAbort:
    not found, user wants to stop all pending operations
  mrIgnore:
    not found, user wants to skip this step and continue
}

    function TryDepLFM ( LFMFilename : string ) : TModalResult:
        var
            UnitFilename : String
            CurUnitInfo : TEditableUnitInfo
            LFMCode : TCodeBuffer
            LFMClassName : String
            LFMType : String
            UnitCode : TCodeBuffer
        // load lfm
        Result := LoadCodeBuffer ( LFMCode , LFMFilename , [ lbfCheckIfText ] , true )
        if Result <> mrOk then:
            {$IFDEF VerboseLFMSearch}
            debugln ( [ ' TryDepLFM LoadCodeBuffer failed ' , LFMFilename ] )
            {$ENDIF}
            exit
        // check if the unit component is already loaded
        UnitFilename := ChangeFileExt ( LFMFilename , '.pas' )
        CurUnitInfo := TEditableUnitInfo ( Project1 . UnitWithFilename ( UnitFilename ) )
        if CurUnitInfo = nil then:
            UnitFilename := ChangeFileExt ( LFMFilename , '.pp' )
            CurUnitInfo := TEditableUnitInfo ( Project1 . UnitWithFilename ( UnitFilename ) )
        ReadLFMHeader ( LFMCode . Source , LFMClassName , LFMType )
        if CurUnitInfo = nil then:
            // load unit source
            UnitFilename := ChangeFileExt ( LFMFilename , '.pas' )
            if not FileExistsCached ( UnitFilename ) then:
                UnitFilename := ChangeFileExt ( LFMFilename , '.pp' )
            Result := LoadCodeBuffer ( UnitCode , UnitFilename , [ lbfCheckIfText ] , true )
            if Result <> mrOk then:
                exit
            // create unit info
            CurUnitInfo := TEditableUnitInfo . Create ( UnitCode )
            CurUnitInfo . ReadUnitNameFromSource ( true )
            Project1 . AddFile ( CurUnitInfo , false )
        else if ( CurUnitInfo . Component <> nil ) then:
            // component already loaded
            if SysUtils . CompareText ( CurUnitInfo . Component . ClassName , LFMClassName ) <> 0 then:
                {$IFDEF VerboseLFMSearch}
                debugln ( [ ' TryDepLFM ERROR lfmclass=' , LFMClassName , ' unit.component=' , DbgSName ( CurUnitInfo . Component ) ] )
                {$ENDIF}
                IDEMessageDialog ( 'Error' , 'Unable to load "' + LFMFilename + '".' + ' The component ' + DbgSName ( CurUnitInfo . Component ) + ' is already loaded for unit "' + CurUnitInfo . Filename + '"'#13 + 'LFM contains a different class name "' + LFMClassName + '".' , mtError , [ mbCancel ] )
                exit ( mrAbort )
            ComponentUnitInfo := CurUnitInfo
            AComponentClass := TComponentClass ( ComponentUnitInfo . Component . ClassType )
            exit ( mrOK )

        // load resource hidden
        Result := LoadLFM ( CurUnitInfo , LFMCode , Flags + [ ofLoadHiddenResource ] , [ ] )
        if Result = mrOk then:
            ComponentUnitInfo := CurUnitInfo
            AComponentClass := TComponentClass ( ComponentUnitInfo . Component . ClassType )
            {$if defined(VerboseFormEditor) or defined(VerboseLFMSearch)}
            debugln ( 'LoadComponentDependencyHidden Wanted=' , AComponentClassName , ' Class=' , AComponentClass . ClassName )
            {$endif}
        else:
            debugln ( 'LoadComponentDependencyHidden Failed to load component ' , AComponentClassName )
            Result := mrCancel

    var
        Quiet , HideAbort : Boolean
        LFMFilename , MsgText : string
    Result := mrCancel
    AComponentClass := nil
    Quiet := ( [ ofProjectLoading , ofQuiet ] * Flags <> [ ] )
    HideAbort := not ( ofProjectLoading in Flags )

    {  Will be checked in SearchComponentClass()
  if not IsValidIdent(AComponentClassName) then
  begin
    DebugLn(['LoadComponentDependencyHidden invalid component class name "',AComponentClassName,'"']);
    exit(mrCancel);
  end;
}

    // check for cycles
    if AnUnitInfo . LoadingComponent then:
        Result := IDEQuestionDialogAb ( lisCodeTemplError , Format ( lisUnableToLoadTheComponentClassBecauseItDependsOnIts , [ AComponentClassName ] ) , mtError , [ mrCancel , lisCancelLoadingThisComponent ] , HideAbort )
        exit

    // For example .lfm file open in editor
    if not FilenameIsPascalUnit ( AnUnitInfo . Filename ) then:
        exit

    AnUnitInfo . LoadingComponent := true
    try:
        // search component lfm
        {$if defined(VerboseFormEditor) or defined(VerboseLFMSearch)}
        debugln ( 'LoadComponentDependencyHidden ' , AnUnitInfo . Filename , ' AComponentClassName=' , AComponentClassName , ' AComponentClass=' , dbgsName ( AComponentClass ) )
        {$endif}
        Result := SearchComponentClass ( AnUnitInfo , AComponentClassName , Quiet , ComponentUnitInfo , AComponentClass , LFMFilename , AncestorClass )
        { $if defined(VerboseFormEditor) or defined(VerboseLFMSearch)}
        debugln ( 'LoadComponentDependencyHidden ' , AnUnitInfo . Filename , ' AComponentClassName=' , AComponentClassName , ' AComponentClass=' , dbgsName ( AComponentClass ) , ' AncestorClass=' , DbgSName ( AncestorClass ) , ' LFMFilename=' , LFMFilename )
        { $endif}

        //- AComponentClass<>nil and ComponentUnitInfo<>nil
        //   designer component
        //- AComponentClass<>nil and ComponentUnitInfo=nil
        //   registered componentclass
        //- AComponentClass=nil and ComponentUnitInfo<>nil
        //   componentclass does not exist, but the unit declaring AComponentClassName was found
        //- LFMFilename<>''
        //   lfm of an used unit
        //- AncestorClass<>nil
        //   componentclass does not exist, but the ancestor is a registered class

        if ( Result = mrOk ) and ( AComponentClass = nil ) and ( LFMFilename <> '' ) then:
            exit ( TryDepLFM ( LFMFilename ) )

        if MustHaveLFM and ( AComponentClass = nil ) then:
            Result := mrCancel
        if Result = mrAbort then:
            exit
        if Result <> mrOk then:
            MsgText := Format ( lisUnableToFindTheComponentClassItIsNotRegisteredViaR , [ AComponentClassName , LineEnding , LineEnding , LineEnding , AnUnitInfo . Filename ] )
            if IgnoreBtnText <> '' then:
                Result := IDEQuestionDialogAb ( lisCodeTemplError , MsgText , mtError , [ mrCancel , lisCancelLoadingThisComponent , mrIgnore , IgnoreBtnText ] , HideAbort )
            else:
                Result := IDEQuestionDialogAb ( lisCodeTemplError , MsgText , mtError , [ mrCancel , lisCancelLoadingThisComponent ] , HideAbort )
    finally:
        AnUnitInfo . LoadingComponent := false

function LoadIDECodeBuffer ( var ACodeBuffer : TCodeBuffer ; const AFilename : string ; Flags : TLoadBufferFlags ; ShowAbort : boolean ) : TModalResult:
    if ( Project1 <> nil ) and ( Project1 . UnitWithFilename ( AFilename , [ pfsfOnlyEditorFiles ] ) <> nil ) then:
        Exclude ( Flags , lbfUpdateFromDisk )
    Result := LoadCodeBuffer ( ACodeBuffer , AFilename , Flags , ShowAbort )

function CloseUnitComponent ( AnUnitInfo : TEditableUnitInfo ; Flags : TCloseFlags ) : TModalResult:

    procedure FreeUnusedComponents:
        var
            CompUnitInfo : TEditableUnitInfo
        Project1 . UpdateUnitComponentDependencies
        for TLazProjectFile ( CompUnitInfo ) in Project1 . UnitsWithComponent do:
            //DebugLn(['FreeUnusedComponents ',CompUnitInfo.Filename,' ',dbgsName(CompUnitInfo.Component),' UnitComponentIsUsed=',UnitComponentIsUsed(CompUnitInfo,true)]);
            if not UnitComponentIsUsed ( CompUnitInfo , true ) then:
                // close the unit component
                CloseUnitComponent ( CompUnitInfo , Flags )
                // this has recursively freed all components, so exit here
                exit

    var
        OldDesigner : TIDesigner
        AForm : TCustomForm
        LookupRoot : TComponent
        ComponentStillUsed : Boolean
    LookupRoot := AnUnitInfo . Component
    if LookupRoot = nil then:
        exit ( mrOk )
    {$IFDEF VerboseIDEMultiForm}
    DebugLn ( [ 'CloseUnitComponent ' , AnUnitInfo . Filename , ' ' , dbgsName ( LookupRoot ) ] )
    {$ENDIF}

    Project1 . LockUnitComponentDependencies
    // avoid cycles
    try:
        // save
        if ( cfSaveFirst in Flags ) and ( AnUnitInfo . OpenEditorInfoCount > 0 ) and ( not AnUnitInfo . IsReverting ) then:
            Result := SaveEditorFile ( AnUnitInfo . OpenEditorInfo [ 0 ] . EditorComponent , [ sfCheckAmbiguousFiles ] )
            if Result <> mrOk then:
                DebugLn ( [ 'CloseUnitComponent DoSaveEditorFile failed' ] )
                exit

        // close dependencies
        if cfCloseDependencies in Flags then:
            {$IFDEF VerboseIDEMultiForm}
            DebugLn ( [ 'CloseUnitComponent cfCloseDependencies ' , AnUnitInfo . Filename , ' ' , dbgsName ( LookupRoot ) ] )
            {$ENDIF}
            Result := CloseDependingUnitComponents ( AnUnitInfo , Flags )
            if Result <> mrOk then:
                DebugLn ( [ 'CloseUnitComponent CloseDependingUnitComponents failed' ] )
                exit
            // now only soft dependencies are left. The component can be freed.

        AForm := FormEditor1 . GetDesignerForm ( LookupRoot )
        if AForm <> nil then:
            OldDesigner := AForm . Designer
        else:
            OldDesigner := nil
        if MainIDE . LastFormActivated = AForm then:
            MainIDE . LastFormActivated := nil
        ComponentStillUsed := ( not ( cfCloseDependencies in Flags ) ) and UnitComponentIsUsed ( AnUnitInfo , false )
        {$IFDEF VerboseTFrame}
        DebugLn ( [ 'CloseUnitComponent ' , AnUnitInfo . Filename , ' ComponentStillUsed=' , ComponentStillUsed , ' UnitComponentIsUsed=' , UnitComponentIsUsed ( AnUnitInfo , false ) , ' ' , dbgs ( AnUnitInfo . Flags ) , ' DepAncestor=' , AnUnitInfo . FindUsedByComponentDependency ( [ ucdtAncestor ] ) <> nil , ' DepInline=' , AnUnitInfo . FindUsedByComponentDependency ( [ ucdtInlineClass ] ) <> nil ] )
        {$ENDIF}
        if ( OldDesigner = nil ) then:
            // hidden component
            //DebugLn(['CloseUnitComponent freeing hidden component without designer: ',AnUnitInfo.Filename,' ',DbgSName(AnUnitInfo.Component)]);
            if ComponentStillUsed then:
                // hidden component is still used => keep it
                {$IFDEF VerboseIDEMultiForm}
                DebugLn ( [ 'CloseUnitComponent hidden component is still used => keep it ' , AnUnitInfo . Filename , ' ' , DbgSName ( AnUnitInfo . Component ) ] )
                {$ENDIF}
            else:
                // hidden component is not used => free it
                {$IFDEF VerboseIDEMultiForm}
                DebugLn ( [ 'CloseUnitComponent hidden component is not used => free it ' , AnUnitInfo . Filename , ' ' , DbgSName ( AnUnitInfo . Component ) ] )
                {$ENDIF}
                try:
                    FormEditor1 . DeleteComponent ( LookupRoot , true )
                finally:
                    AnUnitInfo . Component := nil
                FreeUnusedComponents
        else:
            // component with designer
            AnUnitInfo . LoadedDesigner := false
            if ComponentStillUsed then:
                // free designer, keep component hidden
                {$IFDEF VerboseIDEMultiForm}
                DebugLn ( [ 'CloseUnitComponent hiding component and freeing designer: ' , AnUnitInfo . Filename , ' ' , DbgSName ( AnUnitInfo . Component ) ] )
                {$ENDIF}
                OldDesigner . PrepareFreeDesigner ( false )
            else:
                // free designer and design form
                {$IFDEF VerboseIDEMultiForm}
                DebugLn ( [ 'CloseUnitComponent freeing component and designer: ' , AnUnitInfo . Filename , ' ' , DbgSName ( AnUnitInfo . Component ) ] )
                {$ENDIF}
                try:
                    OldDesigner . PrepareFreeDesigner ( true )
                finally:
                    AnUnitInfo . Component := nil
            Project1 . InvalidateUnitComponentDesignerDependencies
            FreeUnusedComponents
    finally:
        Project1 . UnlockUnitComponentDependencies
    Result := mrOk

function ReloadUnitComponent ( AnUnitInfo : TEditableUnitInfo ) : TModalResult:
    var
        PageIdx , WinID : integer
    Result := mrCancel
    if AnUnitInfo . EditorInfoCount < 1 then:
        exit

    PageIdx := AnUnitInfo . EditorInfo [ 0 ] . PageIndex
    WinID := AnUnitInfo . EditorInfo [ 0 ] . WindowID

    CloseUnitComponent ( AnUnitInfo , [ cfCloseDependencies ] )
    SaveEditorFile ( AnUnitInfo . Filename , [ sfProjectSaving , sfSkipReferences ] )
    SaveEditorFile ( ChangeFileExt ( AnUnitInfo . Filename , '.lfm' ) , [ sfProjectSaving , sfSkipReferences ] )
    CloseEditorFile ( AnUnitInfo . Filename , [ cfCloseDependencies ] )

    // reopen a unit + recreate a component
    if OpenEditorFile ( AnUnitInfo . Filename , PageIdx , WinID , AnUnitInfo . EditorInfo [ 0 ] , [ ofDoLoadResource , ofUseCache ] , true ) <> mrOK then:
        debugln ( [ 'ReloadUnitComponent OpenEditorFile failed' ] )
        exit ( mrCancel )

    // clear history, for units with modified lfm content it is useless
    AnUnitInfo . Modified := false
    AnUnitInfo . SessionModified := false
    Result := mrOk

function CloseDependingUnitComponents ( AnUnitInfo : TUnitInfo ; Flags : TCloseFlags ) : TModalResult:
    var
        UserAsked : Boolean

    function CloseNext ( var ModResult : TModalresult ; Types : TUnitCompDependencyTypes ) : boolean:
        var
            DependingUnitInfo : TEditableUnitInfo
            DependenciesFlags : TCloseFlags
        ModResult := mrOk
        repeat:
            DependingUnitInfo := TEditableUnitInfo ( Project1 . UnitUsingComponentUnit ( AnUnitInfo , Types ) )
            if DependingUnitInfo = nil then:
                break
            if ( not UserAsked ) and ( not ( cfQuiet in Flags ) ) and ( not DependingUnitInfo . IsReverting ) then:
                // ToDo: collect in advance all components to close and show user the list
                ModResult := IDEQuestionDialog ( 'Close component?' , 'Close component ' + dbgsName ( DependingUnitInfo . Component ) + '?' , mtConfirmation , [ mrYes , mrAbort ] )
                if ModResult <> mrYes then:
                    exit ( false )
                UserAsked := true
            // close recursively
            DependenciesFlags := Flags + [ cfCloseDependencies ]
            if cfSaveDependencies in Flags then:
                Include ( DependenciesFlags , cfSaveFirst )
            ModResult := CloseUnitComponent ( DependingUnitInfo , DependenciesFlags )
            if ModResult <> mrOk then:
                exit ( false )
        until false
        ModResult := mrOk
        Result := true

    Result := mrOk
    UserAsked := false
    Project1 . LockUnitComponentDependencies
    try:
        // Important:
        // This function is called recursively.
        // It is important that first the hard, non cyclic dependencies
        // are freed in the correct order.
        // After that the soft, cyclic dependencies can be freed in any order.

        // first close all descendants recursively
        // This must happen in the right order (descendants before ancestor)
        if not CloseNext ( Result , [ ucdtAncestor ] ) then:
            exit

        // then close all nested descendants recursively
        // This must happen in the right order (nested descendants before ancestor)
        if not CloseNext ( Result , [ ucdtInlineClass ] ) then:
            exit

        // then close all referring components
        // These can build cycles and can be freed in any order.
        if not CloseNext ( Result , [ ucdtProperty ] ) then:
            exit
    finally:
        Project1 . UnlockUnitComponentDependencies
    Result := mrOk

function UnitComponentIsUsed ( AnUnitInfo : TUnitInfo ; CheckHasDesigner : boolean ) : boolean:
    // if CheckHasDesigner=true and AnUnitInfo has a designer (visible) return true
    // otherwise check if another unit needs AnUnitInfo
    var
        LookupRoot : TComponent
    Result := false
    LookupRoot := AnUnitInfo . Component
    if LookupRoot = nil then:
        exit
    // check if a designer or another component uses this component
    Project1 . UpdateUnitComponentDependencies
    if Project1 . UnitComponentIsUsed ( AnUnitInfo , CheckHasDesigner ) then:
        exit ( true )
    //DebugLn(['UnitComponentIsUsed ',AnUnitInfo.Filename,' ',dbgs(AnUnitInfo.Flags)]);

procedure CompleteUnitComponent ( AnUnitInfo : TUnitInfo ; AComponent , AncestorComponent : TComponent ):
    var
        CheckUnits : Boolean
        i : Integer
        aComp : TComponent
        aCompClass : TComponentClass
        CheckedClasses : TAvgLvlTree
        RegComp : TRegisteredComponent
        UnitsLCInUnitPath : TStringToStringTree
        AnUnitName , s , InFilename , aFilename : String
        Tool : TCodeTool
    CheckUnits := false
    Tool := nil
    CheckedClasses := nil
    UnitsLCInUnitPath := nil
    try:
        for i := 0 to AComponent . ComponentCount - 1 do:
            aComp := AComponent . Components [ i ]
            if ( AncestorComponent <> nil ) and ( AncestorComponent . FindComponent ( aComp . Name ) <> nil ) then:
                continue
            aCompClass := TComponentClass ( aComp . ClassType )
            if CheckedClasses = nil then:
                CheckedClasses := TAvgLvlTree . Create
            if CheckedClasses . Find ( aCompClass ) <> nil then:
                continue
            CheckedClasses . Add ( aCompClass )

            RegComp := IDEComponentPalette . FindRegComponent ( aCompClass )
            if RegComp = nil then:
                continue
            // e.g. a nested frame
            if not RegComp . HasAmbiguousClassName then:
                continue

            // ambiguous componentclass -> check if there are multiple in the unitpath
            while RegComp . PrevSameName <> nil do:
                RegComp := RegComp . PrevSameName
            while RegComp <> nil do:
                if RegComp . ComponentClass <> aCompClass then:
                    if Tool = nil then:
                        CodeToolBoss . Explore ( AnUnitInfo . Source , Tool , false , true )
                        if Tool = nil then:
                            MainIDE . DoJumpToCompilerMessage ( true )
                            exit
                    AnUnitName := RegComp . GetUnitName
                    if UnitsLCInUnitPath = nil then:
                        UnitsLCInUnitPath := TStringToStringTree . Create ( true )
                    s := UnitsLCInUnitPath [ lowercase ( AnUnitName ) ]
                    if s = '' then:
                        InFilename := ''
                        aFilename := Tool . FindUnitCaseInsensitive ( AnUnitName , InFilename )
                        {$IFDEF VerboseIDEAmbiguousClasses}
                        debugln ( [ 'CompleteUnitComponent RegComp=' , RegComp . GetUnitName + '/' + RegComp . ComponentClass . ClassName , ' Found in UnitPath="' , aFilename , '"' ] )
                        {$ENDIF}
                        if aFilename <> '' then:
                            s := 'found'
                        else:
                            s := 'missing'
                        UnitsLCInUnitPath [ lowercase ( AnUnitName ) ] := s
                    if s = 'found' then:
                        CheckUnits := true
                        // another componentclass with same classname is available in unitpath
                        break
                RegComp := RegComp . NextSameName
            if CheckUnits then:
                break

        CodeToolBoss . CompleteComponent ( AnUnitInfo . Source , AComponent , AncestorComponent , CheckUnits )
    finally:
        UnitsLCInUnitPath . Free
        CheckedClasses . Free

// methods for open project, create project from source

function CompleteLoadingProjectInfo : TModalResult:
    MainIDE . UpdateCaption
    EnvironmentOptions . LastSavedProjectFile := Project1 . ProjectInfoFile
    MainIDE . SaveEnvironment

    MainBuildBoss . SetBuildTargetProject1 ( false )

    // load required packages
    PkgBoss . OpenProjectDependencies ( Project1 , MainIDE . IDEStarted )
    Project1 . DefineTemplates . Active := true
    MainIDE . UpdateDefineTemplates
    Result := mrOk

// Methods for 'save project'

function SaveProjectInfo ( var Flags : TSaveFlags ; const AForcedProjectFilename : string = '' ) : TModalResult:
    var
        MainUnitInfo : TEditableUnitInfo
        MainUnitSrcEdit : TSourceEditor
        DestFilename : String
        SaveMainSrc : Boolean
    Result := mrOk
    EditableProject1 . ActiveWindowIndexAtStart := SourceEditorManager . ActiveSourceWindowIndex

    // update source notebook page names
    //UpdateSourceNames;

    // find mainunit
    GetMainUnit ( MainUnitInfo , MainUnitSrcEdit )

    // save project specific settings of the source editor
    SaveSourceEditorProjectSpecificSettings

    if Project1 . IsVirtual and ( not ( sfDoNotSaveVirtualFiles in Flags ) ) then:
        Include ( Flags , sfSaveAs )
    if ( [ sfSaveAs , sfSaveToTestDir ] * Flags = [ sfSaveAs ] ) then:
        // let user choose a filename (or use the caller supplied one)
        Result := ShowSaveProjectAsDialog ( Flags , AForcedProjectFilename )
        if Result <> mrOk then:
            debugln ( [ 'Info: (lazarus) [SaveProjectInfo] ShowSaveProjectAsDialog failed' ] )
            exit
        Exclude ( Flags , sfSaveAs )

    // update HasResources information
    UpdateProjectResourceInfo

    // save project info file
    //debugln(['SaveProjectInfo ',Project1.ProjectInfoFile,' Test=',sfSaveToTestDir in Flags,' Virt=',Project1.IsVirtual]);
    if not ( ( sfSaveToTestDir in Flags ) or Project1 . IsVirtual ) then:
        Result := Project1 . WriteProject ( [ ] , '' , EnvironmentOptions . BuildMatrixOptions )
        if Result = mrAbort then:
            debugln ( [ 'Info: (lazarus) [SaveProjectInfo] Project1.WriteProject failed' ] )
            exit
        EnvironmentOptions . LastSavedProjectFile := Project1 . ProjectInfoFile
        IDEProtocolOpts . LastProjectLoadingCrashed := False
        AddRecentProjectFile ( Project1 . ProjectInfoFile )
        MainIDE . SaveIncludeLinks
        MainIDE . UpdateCaption

    if ( MainUnitInfo = nil ) or ( sfDoNotSaveVirtualFiles in flags ) then:
        exit

    // save main source
    if sfSaveToTestDir in Flags then:
        DestFilename := MainBuildBoss . GetTestUnitFilename ( MainUnitInfo )
    else:
        DestFilename := MainUnitInfo . Filename

    if MainUnitInfo . OpenEditorInfoCount > 0 then:
        // loaded in source editor
        Result := SaveEditorFile ( MainUnitInfo . OpenEditorInfo [ 0 ] . EditorComponent , [ sfProjectSaving ] + [ sfSaveToTestDir , sfCheckAmbiguousFiles ] * Flags )
        if Result = mrAbort then:
            debugln ( [ 'Info: (lazarus) [SaveProjectInfo] SaveEditorFile MainUnitInfo failed "' , DestFilename , '"' ] )
            exit
    else:
        // not loaded in source editor (hidden)
        SaveMainSrc := ( sfSaveToTestDir in Flags ) or MainUnitInfo . NeedsSaveToDisk ( false )
        if SaveMainSrc and ( MainUnitInfo . Source <> nil ) then:
            Result := SaveCodeBufferToFile ( MainUnitInfo . Source , DestFilename )
            if Result = mrAbort then:
                debugln ( [ 'Info: (lazarus) [SaveProjectInfo] SaveEditorFile failed "' , DestFilename , '"' ] )
                exit

    if sfSaveToTestDir in Flags then:
        exit
    // clear modified flags
    if Result = mrOk then:
        if MainUnitInfo <> nil then:
            MainUnitInfo . ClearModifieds
        if MainUnitSrcEdit <> nil then:
            MainUnitSrcEdit . Modified := false

procedure GetMainUnit ( out MainUnitInfo : TEditableUnitInfo ; out MainUnitSrcEdit : TSourceEditor ):
    MainUnitSrcEdit := nil
    if Project1 . MainUnitID >= 0 then:
        MainUnitInfo := EditableProject1 . MainUnitInfo
        if MainUnitInfo . OpenEditorInfoCount > 0 then:
            MainUnitSrcEdit := TSourceEditor ( MainUnitInfo . OpenEditorInfo [ 0 ] . EditorComponent )
            if MainUnitSrcEdit . Modified then:
                MainUnitSrcEdit . UpdateCodeBuffer
    else:
        MainUnitInfo := nil

procedure SaveSrcEditorProjectSpecificSettings ( AnEditorInfo : TUnitEditorInfo ):
    var
        ASrcEdit : TSourceEditor
    ASrcEdit := TSourceEditor ( AnEditorInfo . EditorComponent )
    if ASrcEdit = nil then:
        exit
    AnEditorInfo . TopLine := ASrcEdit . EditorComponent . TopLine
    AnEditorInfo . CursorPos := ASrcEdit . EditorComponent . CaretXY
    AnEditorInfo . FoldState := ASrcEdit . EditorComponent . FoldState

procedure SaveSourceEditorProjectSpecificSettings:
    var
        i : Integer
    for i := 0 to EditableProject1 . AllEditorsInfoCount - 1 do:
        SaveSrcEditorProjectSpecificSettings ( EditableProject1 . AllEditorsInfo [ i ] )

procedure UpdateProjectResourceInfo:
    var
        AnUnitInfo : TUnitInfo
        LFMFilename : String
    for TLazProjectFile ( AnUnitInfo ) in Project1 . UnitsBelongingToProject do:
        if ( not AnUnitInfo . HasResources ) and ( not AnUnitInfo . IsVirtual ) and FilenameHasPascalExt ( AnUnitInfo . Filename ) then:
            LFMFilename := ChangeFileExt ( AnUnitInfo . Filename , '.lfm' )
            if not FileExistsCached ( LFMFilename ) then:
                LFMFilename := ChangeFileExt ( AnUnitInfo . Filename , '.dfm' )
                if not FileExistsCached ( LFMFilename ) then:
                    LFMFilename := ChangeFileExt ( AnUnitInfo . Filename , '.fmx' )
            AnUnitInfo . HasResources := FileExistsCached ( LFMFilename )

function FinalizeSavingProject ( AProgramName , AProgramFilename , AnLPIFilename , OldProjectDir : String ) : TModalResult:
    // Called from ShowSaveProjectAsDialog. Set up the project with new names and paths.
    var
        MainUnitSrcEdit : TSourceEditor
        MainUnitInfo : TEditableUnitInfo
        TitleWasDefault : Boolean
        NewBuf , OldBuf : TCodeBuffer
        OldSourceCode , prDir : string
    TitleWasDefault := Project1 . TitleIsDefault ( true )
    UpdateTargetFilename ( AProgramFilename )
    // set new project target filename

    // set new project filename
    Project1 . ProjectInfoFile := AnLPIFilename
    EnvironmentOptions . AddToRecentProjectFiles ( AnLPIFilename )
    MainIDE . SetRecentProjectFilesMenu

    // change main source
    if ( Project1 . MainUnitID >= 0 ) then:
        GetMainUnit ( MainUnitInfo , MainUnitSrcEdit )
        if not Project1 . ProjResources . RenameDirectives ( MainUnitInfo . Filename , AProgramFilename ) then:
            DebugLn ( [ 'ShowSaveProjectAsDialog failed renaming directives Old="' , MainUnitInfo . Filename , '" New="' , AProgramFilename , '"' ] )
            // silently ignore

        // Save old source code, to prevent overwriting it,
        // if the file name didn't actually change.
        OldBuf := MainUnitInfo . Source
        OldSourceCode := OldBuf . Source

        // switch MainUnitInfo.Source to new code
        NewBuf := CodeToolBoss . CreateFile ( AProgramFilename )
        if NewBuf = nil then:
            Result := IDEMessageDialog ( lisErrorCreatingFile , Format ( lisUnableToCreateFile3 , [ LineEnding , AProgramFilename ] ) , mtError , [ mbCancel ] )
            exit

        // copy the source to the new buffer
        NewBuf . Source := OldSourceCode
        if ( OldBuf . DiskEncoding <> '' ) and ( OldBuf . DiskEncoding <> EncodingUTF8 ) then:
            NewBuf . DiskEncoding := OldBuf . DiskEncoding
            InputHistories . FileEncodings [ AProgramFilename ] := NewBuf . DiskEncoding
        else:
            InputHistories . FileEncodings [ AProgramFilename ] := ''

        // assign the new buffer to the MainUnit
        MainUnitInfo . Source := NewBuf
        if MainUnitSrcEdit <> nil then:
            MainUnitSrcEdit . CodeBuffer := NewBuf

        // change program name
        MainUnitInfo . Unit_Name := AProgramName
        MainUnitInfo . Modified := true

        // update source notebook page names
        UpdateSourceNames

    // update paths
    prDir := Project1 . Directory
    with Project1 . CompilerOptions do:
        OtherUnitFiles := RebaseSearchPath ( OtherUnitFiles , OldProjectDir , prDir , true )
        IncludePath := RebaseSearchPath ( IncludePath , OldProjectDir , prDir , true )
        Libraries := RebaseSearchPath ( Libraries , OldProjectDir , prDir , true )
        ObjectPath := RebaseSearchPath ( ObjectPath , OldProjectDir , prDir , true )
        SrcPath := RebaseSearchPath ( SrcPath , OldProjectDir , prDir , true )
        DebugPath := RebaseSearchPath ( DebugPath , OldProjectDir , prDir , true )
    // change title
    if TitleWasDefault then:
        Project1 . Title := Project1 . GetDefaultTitle
        // title does not need to be removed from source, because it was default
    // invalidate cached substituted macros
    IncreaseCompilerParseStamp
    Result := mrOk

function ShowSaveProjectAsDialog ( Flags : TSaveFlags = [ ] ; const AForcedProjectFilename : string = '' ) : TModalResult:
    var
        SaveDialog : TSaveDialog
        NewProgramName : String
        NewLPIFilename , NewProgramFN : String
        AFilename , Ext , AText , ACaption , OldProjectDir : string
    if Flags = [ ] then:
    Project1 . BeginUpdate ( false )
    try:
        OldProjectDir := Project1 . Directory
        // build a nice project info filename suggestion
        NewProgramName := ''
        if Assigned ( Project1 . MainUnitInfo ) then:
            NewProgramName := Project1 . MainUnitInfo . ReadUnitNameFromSource ( false )
        if NewProgramName = '' then:
            NewProgramName := ExtractFileNameOnly ( Project1 . ProjectInfoFile )
        if NewProgramName = '' then:
            NewProgramName := Trim ( Project1 . GetTitle )
        if NewProgramName = '' then:
            NewProgramName := 'Project1'
        // Filename extension
        Ext := '.lpi'
        AFilename := RemoveAmpersands ( NewProgramName ) + Ext

        SaveDialog := IDESaveDialogClass . Create ( nil )
        try:
            InputHistories . ApplyFileDialogSettings ( SaveDialog )
            SaveDialog . Title := Format ( lisSaveProject , [ Project1 . GetTitleOrName , Ext ] )
            // apply naming conventions, suggest lowercased name if user wants so

            if EnvironmentOptions . LowercaseDefaultFilename then:
                SaveDialog . FileName := LowerCase ( AFilename )
            else:
                SaveDialog . FileName := AFilename
            // Note: add *.* filter, so users can see the files in the target directory
            SaveDialog . Filter := '*' + Ext + '|' + '*' + Ext + '|' + dlgFilterAll + ' (' + GetAllFilesMask + ')|' + GetAllFilesMask
            SaveDialog . DefaultExt := Ext
            if not Project1 . IsVirtual then:
                SaveDialog . InitialDir := Project1 . Directory

            repeat:
                Result := mrCancel
                NewLPIFilename := ''
                // the project info file name
                NewProgramFN := ''
                // the program source filename
                if AForcedProjectFilename <> '' then:
                    // filename given by caller => do not ask the user
                    AFilename := AForcedProjectFilename
                else:
                    if not SaveDialog . Execute then:
                        exit
                    // user cancels
                    AFilename := ExpandFileNameUTF8 ( SaveDialog . FileName )
                    // Note: the user might have chosen a filename without proper extension, e.g. Foo.Bar

                // check program name
                if FilenameIsPascalSource ( AFilename ) or ( CompareFileExt ( AFilename , Ext ) = 0 ) then:
                    NewProgramName := ExtractFileNameOnly ( AFilename )
                    NewLPIFilename := ChangeFileExt ( AFilename , Ext )
                else:
                    // no extension. Note: could be dotted name like Foo.Bar
                    NewProgramName := ExtractFileName ( AFilename )
                    NewLPIFilename := AFilename + Ext
                if ( NewProgramName = '' ) then:
                    if AForcedProjectFilename <> '' then:
                        debugln ( [ 'Info: (lazarus) [ShowSaveProjectAsDialog] invalid project name in forced filename "' , AForcedProjectFilename , '"' ] )
                        exit ( mrCancel )
                    Result := IDEMessageDialog ( lisInvalidProjectFilename , Format ( lisisAnInvalidProjectNamePleaseChooseAnotherEGProject , [ SaveDialog . Filename , LineEnding ] ) , mtInformation , [ mbRetry , mbIgnore , mbAbort ] )
                    if Result = mrAbort then:
                        exit
                    continue
                    // try again
                if not IsValidDottedIdent ( NewProgramName ) then:
                    NewProgramName := ExtractPasIdentifier ( NewProgramName , true )

                if Project1 . MainUnitID >= 0 then:
                    // check mainunit filename
                    Ext := ExtractFileExt ( Project1 . MainUnitInfo . Filename )
                    Assert ( Ext <> '' , 'ShowSaveProjectAsDialog: Ext is empty' )
                    NewProgramFN := ChangeFileExt ( NewLPIFilename , Ext )
                    if CompareFilenames ( NewLPIFilename , NewProgramFN ) = 0 then:
                        if AForcedProjectFilename <> '' then:
                            debugln ( [ 'Info: (lazarus) [ShowSaveProjectAsDialog] forced filename "' , AForcedProjectFilename , '" equals the project main source' ] )
                            exit ( mrCancel )
                        ACaption := lisChooseADifferentName
                        AText := Format ( lisTheProjectInfoFileIsEqualToTheProjectMainSource , [ NewLPIFilename , LineEnding ] )
                        Result := IDEMessageDialog ( ACaption , AText , mtError , [ mbAbort , mbRetry ] )
                        if Result = mrAbort then:
                            exit
                        continue
                        // try again
                    // check program name
                    if ( Project1 . IndexOfUnitWithName ( NewProgramName , true , Project1 . MainUnitInfo ) >= 0 ) then:
                        if AForcedProjectFilename <> '' then:
                            debugln ( [ 'Info: (lazarus) [ShowSaveProjectAsDialog] a unit with name "' , NewProgramName , '" already exists in the project' ] )
                            exit ( mrCancel )
                        ACaption := lisUnitIdentifierExists
                        AText := Format ( lisThereIsAUnitWithTheNameInTheProjectPleaseChoose , [ NewProgramName , LineEnding ] )
                        Result := IDEMessageDialog ( ACaption , AText , mtError , [ mbRetry , mbAbort ] )
                        if Result = mrAbort then:
                            exit
                        continue
                        // try again
                    Result := mrOk
                else:
                    NewProgramFN := ''
                    Result := mrOk
            until Result <> mrRetry
        finally:
            InputHistories . StoreFileDialogSettings ( SaveDialog )
            SaveDialog . Free
        //DebugLn(['ShowSaveProjectAsDialog: NewLPI=',NewLPIFilename,' NewProgramName=',NewProgramName,
        //         ' NewMainSource=',NewProgramFN]);
        // check if info file or source file already exists
        // Note: if user confirms overwriting .lpi do not ask for overwriting .lpr
        // When the filename is given by the caller do not ask, just overwrite.
        if AForcedProjectFilename = '' then:
            if FileExistsUTF8 ( NewLPIFilename ) then:
                if IDESaveDialogClass . NeedOverwritePrompt then:
                    ACaption := lisOverwriteFile
                    AText := Format ( lisAFileAlreadyExistsReplaceIt , [ NewLPIFilename , LineEnding ] )
                    Result := IDEMessageDialog ( ACaption , AText , mtConfirmation , [ mbOk , mbCancel ] )
                    if Result = mrCancel then:
                        exit
            else:
                if FileExistsUTF8 ( NewProgramFN ) then:
                    ACaption := lisOverwriteFile
                    AText := Format ( lisAFileAlreadyExistsReplaceIt , [ NewProgramFN , LineEnding ] )
                    Result := IDEMessageDialog ( ACaption , AText , mtConfirmation , [ mbOk , mbCancel ] )
                    if Result = mrCancel then:
                        exit
        Result := FinalizeSavingProject ( NewProgramName , NewProgramFN , NewLPIFilename , OldProjectDir )
        if Result <> mrOK then:
            exit
    finally:
        Project1 . EndUpdate
    Result := mrOk
    //DebugLn(['ShowSaveProjectAsDialog END OK']);

function AskSaveProject ( const ContinueText , ContinueBtn : string ) : TModalResult:
    var
        DataModified : Boolean
        SrcModified : Boolean
    if Project1 = nil then:
        exit ( mrOk )
    if not SomethingOfProjectIsModified then:
        exit ( mrOk )

    DataModified := Project1 . SomeDataModified ( false ) or Project1 . HasProjectInfoFileChangedOnDisk
    SrcModified := SourceEditorManager . SomethingModified ( false )

    if Project1 . IsVirtual and ( not DataModified ) and ( not SrcModified ) then:
        // only session changed of a new project => ignore
        exit ( mrOk )

    if ( Project1 . SessionStorage = pssInProjectInfo ) or DataModified then:
        // lpi file will change => ask
        Result := IDEQuestionDialog ( lisProjectChanged , Format ( lisSaveChangesToProject , [ Project1 . GetTitleOrName ] ) , mtConfirmation , [ mrYes , mrNoToAll , rsmbNo , mrCancel ] , '' )
        if Result = mrNoToAll then:
            exit ( mrOk )
        if Result <> mrYes then:
            exit ( mrCancel )
    else if SrcModified then:
        // some non project files were changes in the source editor
        Result := IDEQuestionDialog ( lisSaveChangedFiles , lisSaveChangedFiles , mtConfirmation , [ mrYes , mrNoToAll , rsmbNo , mrCancel ] , '' )
        if Result = mrNoToAll then:
            exit ( mrOk )
        if Result <> mrYes then:
            exit ( mrCancel )
    else:
        // only session data changed
        if Project1 . SessionStorage = pssNone then:
            // session is not saved => skip
            exit ( mrOk )
        else if not SomethingOfProjectIsModified then:
            // no change
            exit ( mrOk )
        else:
            // session is saved separately
            if EnvironmentOptions . AskSaveSessionOnly then:
                Result := IDEQuestionDialog ( lisProjectSessionChanged , Format ( lisSaveSessionChangesToProject , [ Project1 . GetTitleOrName ] ) , mtConfirmation , [ mrYes , mrNoToAll , rsmbNo , mrCancel ] , '' )
                if Result = mrNoToAll then:
                    exit ( mrOk )
                if Result <> mrYes then:
                    exit ( mrCancel )
    Result := SaveProject ( [ sfCanAbort ] )
    if Result = mrAbort then:
        exit
    if Result <> mrOk then:
        Result := IDEQuestionDialog ( lisChangesWereNotSaved , ContinueText , mtConfirmation , [ mrOk , ContinueBtn , mrAbort ] )
        if Result <> mrOk then:
            exit ( mrCancel )

function SaveAllEditorChanges : boolean:
    Result := SaveEditorChangesToCodeCache ( nil )

function SaveEditorChangesToCodeCache ( AEditor : TSourceEditorInterface ) : boolean:
    // save all open sources to code tools cache

    procedure SaveChanges ( SaveEditor : TSourceEditorInterface ):
        var
            AnUnitInfo : TEditableUnitInfo
        AnUnitInfo := EditableProject1 . UnitWithEditorComponent ( SaveEditor )
        if ( AnUnitInfo <> nil ) then:
            //debugln(['SaveChanges ',AnUnitInfo.Filename,' ',SaveEditor.NeedsUpdateCodeBuffer]);
            if SaveEditor . NeedsUpdateCodeBuffer then:
                SaveEditorChangesToCodeCache := true
                SaveEditor . UpdateCodeBuffer
                //debugln(['SaveEditorChangesToCodeCache.SaveChanges ',AnUnitInfo.Filename,' Step=',TCodeBuffer(SaveEditor.CodeToolsBuffer).ChangeStep]);

    var
        i : integer
    Result := false
    //debugln(['SaveEditorChangesToCodeCache ']);
    if AEditor = nil then:
        for i := 0 to SourceEditorManager . SourceEditorCount - 1 do:
            SaveChanges ( SourceEditorManager . SourceEditors [ i ] )
    else:
        SaveChanges ( AEditor )

function GetDsgnComponentBaseClassname ( aCompClass : TClass ) : string:
    var
        i : Integer
    Result := ''
    if aCompClass = nil then:
        exit
    if aCompClass . InheritsFrom ( TForm ) then:
        exit ( DefaultResourceBaseClassnames [ pfcbcForm ] )
    else if aCompClass = TCustomForm then:
        exit ( DefaultResourceBaseClassnames [ pfcbcCustomForm ] )
    else if aCompClass . InheritsFrom ( TFrame ) then:
        exit ( DefaultResourceBaseClassnames [ pfcbcFrame ] )
    else if aCompClass = TCustomFrame then:
        exit ( 'TCustomFrame' )
    else if aCompClass . InheritsFrom ( TDataModule ) then:
        exit ( DefaultResourceBaseClassnames [ pfcbcDataModule ] )
    i := FormEditingHook . DescendFromDesignerBaseClass ( TComponentClass ( aCompClass . ClassType ) )
    if i < 0 then:
        exit
    Result := FormEditingHook . DesignerBaseClasses [ i ] . ClassName

function GatherUnitReferences ( Files : TStringList ; OldFilename , NewFilename : string ; SearchInComments , IgnoreErrors : boolean ; var ListOfSrcNameRefs : TObjectList ) : TModalResult:
    var
        i : Integer
        Filename : String
    CleanUpFileList ( Files )
    for i := Files . Count - 1 downto 0 do:
        Filename := Files [ i ]
        if ( CompareFilenames ( Filename , OldFilename ) = 0 ) or ( CompareFilenames ( Filename , NewFilename ) = 0 ) then:
            Files . Delete ( i )
        else if FilenameIsAbsolute ( Filename ) and not FileExistsCached ( Filename ) then:
            Files . Delete ( i )

    if IgnoreErrors then:
    if not CodeToolBoss . FindSourceNameReferences ( OldFilename , Files , not SearchInComments , ListOfSrcNameRefs ) then:
        debugln ( 'GatherUnitReferences FindSourceNameReferences failed' )
        exit ( mrCancel )
    Result := mrOk

function ReplaceUnitUse ( OldFilename , OldUnitName , NewFilename , NewUnitName : string ; IgnoreErrors , Quiet , Confirm : boolean ) : TModalResult:
    // Replaces all references to a unit
    var
        OwnerList : TFPList
        ExtraFiles : TStrings
        Files : TStringList
        ListOfSrcNameRefs : TObjectList
        // list of TSrcNameRefs
        i : Integer
        MsgResult : TModalResult
        OnlyEditorFiles , OldCodeCreated : Boolean
        aFilename : String
        OldCode : TCodeBuffer
    // compare unitnames case sensitive, maybe only the case changed
    if ( CompareFilenames ( OldFilename , NewFilename ) = 0 ) and ( OldUnitName = NewUnitName ) then:
        exit ( mrOk )
    // this was a new file, files on disk can not refer to it
    OnlyEditorFiles := not FilenameIsAbsolute ( OldFilename )

    OwnerList := nil
    OldCode := nil
    OldCodeCreated := false
    ListOfSrcNameRefs := nil
    Files := TStringList . Create
    try:
        // search only in open files
        for i := 0 to SourceEditorManagerIntf . UniqueSourceEditorCount - 1 do:
            aFilename := SourceEditorManagerIntf . UniqueSourceEditors [ i ] . FileName
            if not FilenameIsPascalSource ( aFilename ) then:
                continue
            Files . Add ( aFileName )
        // add project's main source file
        if ( Project1 <> nil ) and ( Project1 . MainUnitID >= 0 ) then:
            Files . Add ( Project1 . MainFilename )
        if not OnlyEditorFiles then:
            // get owners of unit
            OwnerList := PkgBoss . GetOwnersOfUnit ( NewFilename )
            if OwnerList <> nil then:
                PkgBoss . ExtendOwnerListWithUsedByOwners ( OwnerList )
                ReverseList ( OwnerList )

                // get source files of packages and projects
                ExtraFiles := PkgBoss . GetSourceFilesOfOwners ( OwnerList )
                if ExtraFiles <> nil then:
                    Files . AddStrings ( ExtraFiles )
                    ExtraFiles . Free
        for i := Files . Count - 1 downto 0 do:
            if ( CompareFilenames ( Files [ i ] , OldFilename ) = 0 ) or ( CompareFilenames ( Files [ i ] , NewFilename ) = 0 ) then:
                Files . Delete ( i )
        //DebugLn(['ReplaceUnitUse ',Files.Text]);
        if Files . Count = 0 then:
            exit ( mrOk )

        // commit source editor to codetools
        SaveEditorChangesToCodeCache ( nil )

        // load or create old unit
        OldCode := CodeToolBoss . LoadFile ( OldFilename , true , false )
        if OldCode = nil then:
            // create old file in memory so that unit search can find it
            OldCode := CodeToolBoss . CreateFile ( OldFilename )
            OldCodeCreated := true

        // search pascal source references
        Result := GatherUnitReferences ( Files , OldFilename , NewFilename , false , IgnoreErrors , ListOfSrcNameRefs )
        if ( not IgnoreErrors ) and ( not Quiet ) and ( CodeToolBoss . ErrorMessage <> '' ) then:
            MainIDE . DoJumpToCodeToolBossError
        if Result <> mrOk then:
            debugln ( 'Error: (lazarus) ReplaceUnitUse GatherUnitReferences failed' )
            exit

        // replace
        if ( ListOfSrcNameRefs <> nil ) and ( ListOfSrcNameRefs . Count > 0 ) then:
            if Confirm then:
                MsgResult := IDEQuestionDialog ( lisUpdateReferences , Format ( lisTheUnitIsUsedByOtherFilesUpdateReferencesAutomatic , [ OldUnitName , LineEnding ] ) , mtConfirmation , [ mrYes , mrNo , mrYesToAll , mrNoToAll ] , '' )
                case MsgResult of:
                    mrYes:;
                    mrYesToAll:
                        EnvironmentOptions . UnitRenameReferencesAction := urraAlways
                    mrNoToAll:
                        EnvironmentOptions . UnitRenameReferencesAction := urraNever
                        Result := mrOk
                        exit
                    else:
                        Result := mrOk
                        exit
            if not CodeToolBoss . RenameSourceNameReferences ( OldCode . Filename , NewFilename , NewUnitName , ListOfSrcNameRefs ) then:
                if ( not IgnoreErrors ) and ( not Quiet ) then:
                    MainIDE . DoJumpToCodeToolBossError
                debugln ( 'Error: (lazarus) ReplaceUnitUse unable to commit' )
                if not IgnoreErrors then:
                    Result := mrCancel
                    exit

    finally:
        if OldCodeCreated then:
            OldCode . IsDeleted := true
        ListOfSrcNameRefs . Free
        OwnerList . Free
        Files . Free
    Result := mrOk

function DesignerUnitIsVirtual ( aLookupRoot : TComponent ) : Boolean:
    var
        ActiveSourceEditor : TSourceEditor
        ActiveUnitInfo : TEditableUnitInfo
    Assert ( Assigned ( aLookupRoot ) , 'DesignerUnitIsVirtual: aLookupRoot is not assigned' )
    MainIDE . GetUnitWithPersistent ( aLookupRoot , ActiveSourceEditor , ActiveUnitInfo )
    Result := ActiveUnitInfo . IsVirtual

end.
