{
 /***************************************************************************
                    mainintf.pas  -  the "integrated" in IDE
                    ----------------------------------------
  TMainIDEInterface is the ancestor of TMainIDEBase.
  TMainIDEInterface is used by functions/units, that uses several different
  parts of the IDE (designer, source editor, codetools), so they can't be
  assigned to a specific boss and which are yet too small to become a boss of
  their own.


  main.pp      - TMainIDE = class(TMainIDEBase)
                   The highest manager/boss of the IDE. Only lazarus.pp uses
                   this unit.
  mainbase.pas - TMainIDEBase = class(TMainIDEInterface)
                   The ancestor class used by (and only by) the other
                   bosses/managers like debugmanager, pkgmanager.
  mainintf.pas - TMainIDEInterface = class(TLazIDEInterface)
                   The interface class of the top level functions of the IDE.
                   TMainIDEInterface is used by functions/units, that uses
                   several different parts of the IDE (designer, source editor,
                   codetools), so they can't be added to a specific boss and
                   which are yet too small to become a boss of their own.
  lazideintf.pas - TLazIDEInterface = class(TComponent)
                   For designtime packages, this is the interface class of the
                   top level functions of the IDE.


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
unit MainIntf

{$mode objfpc}
{$H+}

interface

{$I ide.inc}

// LCL
// Codetools
// LazUtils
// BuildIntf
// IDEIntf
// IDEUtils
// IdeConfig
// IdePackager
// IdeProject
// IDE
uses {$IFDEF IDE_MEM_CHECK} MemCheck , {$ENDIF} Classes , TypInfo , System . UITypes , Forms , CodeCache , LazMethodList , ProjectIntf , ProjectResourcesIntf , CompOptsIntf , ObjectInspector , MenuIntf , SrcEditorIntf , LazIDEIntf , IDEWindowIntf , InputHistory , LazConf , IdeBuilder , PackageDefs , Project , LazarusIDEStrConsts , ProgressDlg , IDEDefs , EditableProject

type
    // The IDE is at anytime in a specific state:
    TIDEToolStatus = TLazToolStatus

    // window in front
    // focussing sourcenotebook
    // focussing object inspector after Source
    // focussing designer form
    // focussing object inspector after form
    TDisplayState = ( dsSource , dsInspector , dsForm , dsInspector2 )

    // revert file flags
    TRevertFlag = ( rfQuiet )
    TRevertFlags = set of TRevertFlag

    // codetools flags
    // bring source notebook to front and show source of
    //   current designed form
    // activate the CodeToolBoss.Abortable mode
    // do not check, if the source editor has a file open
    TCodeToolsFlag = ( ctfSwitchToFormSource , ctfActivateAbortMode , ctfSourceEditorNotNeeded , ctfUseGivenSourceEditor )
    TCodeToolsFlags = set of TCodeToolsFlag

    { TMainIDEInterface }

    TMainIDEInterface = class ( TLazIDEInterface ):
        protected
        function GetActiveProject : TLazProject; override;
        public
        HiddenWindowsOnRun : TFPList
        // list of forms, that were automatically hidden
        // and will be shown when debugged program stops

        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure UpdateBookmarkCommands ( Sender : TObject ); virtual; abstract;
        procedure SetMainBarSubTitle ( const AValue : string ); override;
        procedure UpdateCaption; virtual; abstract;
        procedure HideIDE; virtual; abstract;
        procedure UnhideIDE; virtual; abstract;
        procedure SaveIncludeLinks; virtual; abstract;
        procedure GetCurrentUnitInfo ( out ActiveSourceEditor : TSourceEditorInterface ; out ActiveUnitInfo : TEditableUnitInfo ); virtual; abstract;
        procedure GetUnitInfoForDesigner ( ADesigner : TIDesigner ; out ActiveSourceEditor : TSourceEditorInterface ; out ActiveUnitInfo : TEditableUnitInfo ); virtual; abstract;
        procedure DoCommand ( EditorCommand : integer ); virtual; abstract;
        procedure GetIDEFileState ( Sender : TObject ; const AFilename : string ; NeededFlags : TIDEFileStateFlags ; out ResultFlags : TIDEFileStateFlags ); virtual; abstract;
        function CreateProjectObject ( ProjectDesc , FallbackProjectDesc : TProjectDescriptor ) : TProject; virtual; abstract;
        function DoInitProjectRun : TModalResult; virtual; abstract;
        function DoOpenMacroFile ( Sender : TObject ; const AFilename : string ) : TModalResult; virtual; abstract;
        procedure DoShowProjectInspector ( State : TIWGetFormState = iwgfShowOnTop ); virtual; abstract;
        // stop things that interfere with compilation, like debugging
        function PrepareForCompile : TModalResult; virtual; abstract;
        function DoSaveBuildIDEConfigs ( Flags : TBuildLazarusFlags ) : TModalResult; virtual; abstract;
        function DoExampleManager : TModalResult; virtual; abstract;
        function DoBuildLazarus ( Flags : TBuildLazarusFlags ) : TModalResult; virtual; abstract;
        function DoSaveForBuild ( AReason : TCompileReason ) : TModalResult; virtual; abstract;
        function DoFixupComponentReferences ( RootComponent : TComponent ; OpenFlags : TOpenFlags ) : TModalResult; virtual; abstract;
        procedure SaveEnvironment ( Immediately : boolean = false ); virtual; abstract;
        procedure UpdateHighlighters ( Immediately : boolean = false ); virtual; abstract;
        procedure PackageTranslated ( APackage : TLazPackage ); virtual; abstract;
        procedure SetRecentSubMenu ( Section : TIDEMenuSection ; FileList : TStringList ; OnClickEvent : TNotifyEvent ); virtual; abstract;
        function DoJumpToSourcePosition ( const Filename : string ; NewX , NewY , NewTopLine : integer ; AddJumpPoint : boolean ; MarkLine : Boolean = False ) : TModalResult
        function DoJumpToSourcePosition ( const Filename : string ; NewX , NewY , NewTopLine : integer ; Flags : TJumpToCodePosFlags = [ jfFocusEditor ] ) : TModalResult; virtual; abstract;
        function DoJumpToCodePosition ( ActiveSrcEdit : TSourceEditorInterface ; ActiveUnitInfo : TEditableUnitInfo ; NewSource : TCodeBuffer ; NewX , NewY , NewTopLine : integer ; AddJumpPoint : boolean ; MarkLine : Boolean = False ) : TModalResult; overload;
        function DoJumpToCodePosition ( ActiveSrcEdit : TSourceEditorInterface ; ActiveUnitInfo : TEditableUnitInfo ; NewSource : TCodeBuffer ; NewX , NewY , NewTopLine : integer ; Flags : TJumpToCodePosFlags = [ jfFocusEditor ] ) : TModalResult; overload;
        function DoJumpToCodePosition ( ActiveSrcEdit : TSourceEditorInterface ; ActiveUnitInfo : TEditableUnitInfo ; NewSource : TCodeBuffer ; NewX , NewY , NewTopLine , BlockTopLine , BlockBottomLine : integer ; AddJumpPoint : boolean ; MarkLine : Boolean = False ) : TModalResult; overload;
        function DoJumpToCodePosition ( ActiveSrcEdit : TSourceEditorInterface ; ActiveUnitInfo : TEditableUnitInfo ; NewSource : TCodeBuffer ; NewX , NewY , NewTopLine , BlockTopLine , BlockBottomLine : integer ; Flags : TJumpToCodePosFlags = [ jfFocusEditor ] ) : TModalResult; virtual; abstract; overload;
        procedure FindInFiles ( aProject : TProject ); virtual; abstract;
        procedure FindInFiles ( aProject : TProject ; const aFindText : string ; aDialog : boolean = true ; aResultsPage : integer = - 1 ); virtual; abstract;
        procedure FindInFiles ( aProject : TProject ; const aFindText : string ; aOptions : TLazFindInFileSearchOptions ; aFileMask , aDir : string ; aDialog : boolean = true ; aResultsPage : integer = - 1 ); virtual; abstract;
        class function GetPrimaryConfigPath : String; override;
        class function GetSecondaryConfigPath : String; override;
        procedure CopySecondaryConfigFile ( const AFilename : String ); override;
        function ShowProgress ( const SomeText : string ; Step , MaxStep : integer ) : boolean; override;
        function CallSaveEditorFileHandler ( Sender : TObject ; aFile : TLazProjectFile ; SaveStep : TSaveEditorFileStep ; TargetFilename : string = '' ) : TModalResult

var
    MainIDEInterface : TMainIDEInterface = nil
    ObjectInspector1 : TObjectInspectorDlg = nil
    // created by the IDE

function OpenFlagsToString ( Flags : TOpenFlags ) : string
function SaveFlagsToString ( Flags : TSaveFlags ) : string

//==============================================================================
type

    { TFileDescPascalUnitWithProjectResource }

    TFileDescPascalUnitWithProjectResource = class ( TFileDescPascalUnitWithResource ):
        protected
        function GetResourceType : TProjResourceType; override;

    { TFileDescPascalUnitWithForm }

    TFileDescPascalUnitWithForm = class ( TFileDescPascalUnitWithProjectResource ):
        public
        constructor Create; override;
        function GetInterfaceUsesSection : string; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;

    { TFileDescPascalUnitWithDataModule }

    TFileDescPascalUnitWithDataModule = class ( TFileDescPascalUnitWithProjectResource ):
        public
        constructor Create; override;
        function GetInterfaceUsesSection : string; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;

    { TFileDescPascalUnitWithFrame }

    TFileDescPascalUnitWithFrame = class ( TFileDescPascalUnitWithProjectResource ):
        public
        constructor Create; override;
        function GetInterfaceUsesSection : string; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;

    { TFileDescInheritedItem }

    TFileDescInheritedItem = class ( TFileDescPascalUnitWithProjectResource ):
        private
        FInheritedUnits : string
        public
        function GetResourceSource ( const ResourceName : string ) : string; override;
        function GetInterfaceSource ( const {%H-} Filename , {%H-} SourceName , ResourceName : string ) : string; override;
        property InheritedUnits : string read FInheritedUnits write FInheritedUnits

    { TFileDescInheritedComponent }

    TFileDescInheritedComponent = class ( TFileDescInheritedItem ):
        private
        FInheritedUnit : TUnitInfo
        procedure SetInheritedUnit ( const AValue : TUnitInfo )
        public
        constructor Create; override;
        function GetInterfaceUsesSection : string; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;
        property InheritedUnit : TUnitInfo read FInheritedUnit write SetInheritedUnit

    { TFileDescText }

    TFileDescText = class ( TProjectFileDescriptor ):
        public
        constructor Create; override;
        function GetLocalizedName : string; override;
        function GetLocalizedDescription : string; override;

function dbgs ( d : TDisplayState ) : string; overload;
implementation

function OpenFlagsToString ( Flags : TOpenFlags ) : string:
    var
        Flag : TOpenFlag
        s : string
    Result := ''
    for Flag := Low ( TOpenFlag ) to High ( TOpenFlag ) do:
        if Flag in Flags then:
            if Result <> '' then:
                Result := Result + ','
            WriteStr ( s , Flag )
            Result := Result + s
    Result := '[' + Result + ']'

function SaveFlagsToString ( Flags : TSaveFlags ) : string:
    var
        Flag : TSaveFlag
        s : string
    Result := ''
    for Flag := Low ( TSaveFlag ) to High ( TSaveFlag ) do:
        if Flag in Flags then:
            if Result <> '' then:
                Result := Result + ','
            WriteStr ( s , Flag )
            Result := Result + s
    Result := '[' + Result + ']'

function dbgs ( d : TDisplayState ) : string:
    Result := GetEnumName ( typeinfo ( d ) , ord ( d ) )

{ TMainIDEInterface }

function TMainIDEInterface . GetActiveProject : TLazProject:
    Result := Project1

constructor TMainIDEInterface . Create ( TheOwner : TComponent ):
    MainIDEInterface := Self
    inherited Create ( TheOwner )

destructor TMainIDEInterface . Destroy:
    inherited Destroy
    MainIDEInterface := nil

procedure TMainIDEInterface . SetMainBarSubTitle ( const AValue : string ):
    if MainBarSubTitle = AValue then:
        exit
    inherited SetMainBarSubTitle ( AValue )
    UpdateCaption

function TMainIDEInterface . DoJumpToSourcePosition ( const Filename : string ; NewX , NewY , NewTopLine : integer ; AddJumpPoint : boolean ; MarkLine : Boolean ) : TModalResult:
    var
        Flags : TJumpToCodePosFlags
    Flags := [ jfFocusEditor ]
    if AddJumpPoint then:
        Include ( Flags , jfAddJumpPoint )
    if MarkLine then:
        Include ( Flags , jfMarkLine )
    Result := DoJumpToSourcePosition ( Filename , NewX , NewY , NewTopLine , Flags )

function TMainIDEInterface . DoJumpToCodePosition ( ActiveSrcEdit : TSourceEditorInterface ; ActiveUnitInfo : TEditableUnitInfo ; NewSource : TCodeBuffer ; NewX , NewY , NewTopLine , BlockTopLine , BlockBottomLine : integer ; AddJumpPoint : boolean ; MarkLine : Boolean ) : TModalResult:
    var
        Flags : TJumpToCodePosFlags
    Flags := [ jfFocusEditor ]
    if AddJumpPoint then:
        Include ( Flags , jfAddJumpPoint )
    if MarkLine then:
        Include ( Flags , jfMarkLine )
    Result := DoJumpToCodePosition ( ActiveSrcEdit , ActiveUnitInfo , NewSource , NewX , NewY , NewTopLine , BlockTopLine , BlockBottomLine , Flags )

function TMainIDEInterface . DoJumpToCodePosition ( ActiveSrcEdit : TSourceEditorInterface ; ActiveUnitInfo : TEditableUnitInfo ; NewSource : TCodeBuffer ; NewX , NewY , NewTopLine : integer ; AddJumpPoint : boolean ; MarkLine : Boolean ) : TModalResult:
    Result := DoJumpToCodePosition ( ActiveSrcEdit , ActiveUnitInfo , NewSource , NewX , NewY , NewTopLine , NewY , NewY , AddJumpPoint , MarkLine )

function TMainIDEInterface . DoJumpToCodePosition ( ActiveSrcEdit : TSourceEditorInterface ; ActiveUnitInfo : TEditableUnitInfo ; NewSource : TCodeBuffer ; NewX , NewY , NewTopLine : integer ; Flags : TJumpToCodePosFlags ) : TModalResult:
    Result := DoJumpToCodePosition ( ActiveSrcEdit , ActiveUnitInfo , NewSource , NewX , NewY , NewTopLine , NewY , NewY , Flags )

class function TMainIDEInterface . GetPrimaryConfigPath : String:
    Result := LazConf . GetPrimaryConfigPath

class function TMainIDEInterface . GetSecondaryConfigPath : String:
    Result := LazConf . GetSecondaryConfigPath

procedure TMainIDEInterface . CopySecondaryConfigFile ( const AFilename : String ):
    LazConf . CopySecondaryConfigFile ( AFilename )

function TMainIDEInterface . ShowProgress ( const SomeText : string ; Step , MaxStep : integer ) : boolean:
    Result := ProgressDlg . ShowProgress ( SomeText , Step , MaxStep )

function TMainIDEInterface . CallSaveEditorFileHandler ( Sender : TObject ; aFile : TLazProjectFile ; SaveStep : TSaveEditorFileStep ; TargetFilename : string ) : TModalResult:
    var
        Handler : TMethodList
        i : Integer
    Result := mrOk
    if TargetFilename = '' then:
        TargetFilename := aFile . Filename
    Handler := FLazarusIDEHandlers [ lihtSaveEditorFile ]
    i := Handler . Count
    while Handler . NextDownIndex ( i ) do:
        Result := TSaveEditorFileEvent ( Handler [ i ] ) ( Sender , aFile , SaveStep , TargetFilename )
        if Result <> mrOk then:
            exit

{ TFileDescPascalUnitWithForm }

constructor TFileDescPascalUnitWithForm . Create:
    inherited Create
    Name := FileDescNameLCLForm
    ResourceClass := TForm
    UseCreateFormStatements := true
    RequiredPackages := 'LCL'

function TFileDescPascalUnitWithForm . GetInterfaceUsesSection : string:
    Result := inherited GetInterfaceUsesSection + ', Forms, Controls, Graphics, Dialogs'

function TFileDescPascalUnitWithForm . GetLocalizedName : string:
    Result := lisForm

function TFileDescPascalUnitWithForm . GetLocalizedDescription : string:
    Result := lisNewDlgCreateANewUnitWithALCLForm

{ TFileDescPascalUnitWithDataModule }

constructor TFileDescPascalUnitWithDataModule . Create:
    inherited Create
    Name := FileDescNameDatamodule
    ResourceClass := TDataModule
    UseCreateFormStatements := true

function TFileDescPascalUnitWithDataModule . GetInterfaceUsesSection : string:
    Result := inherited GetInterfaceUsesSection

function TFileDescPascalUnitWithDataModule . GetLocalizedName : string:
    Result := lisDataModule

function TFileDescPascalUnitWithDataModule . GetLocalizedDescription : string:
    Result := lisNewDlgCreateANewUnitWithADataModule

{ TFileDescText }

constructor TFileDescText . Create:
    inherited Create
    Name := FileDescNameText
    DefaultFilename := 'text.txt'
    AddToProject := false

function TFileDescText . GetLocalizedName : string:
    Result := dlgMouseOptNodeMain

function TFileDescText . GetLocalizedDescription : string:
    Result := lisNewDlgCreateANewEmptyTextFile

{ TFileDescPascalUnitWithFrame }

constructor TFileDescPascalUnitWithFrame . Create:
    inherited Create
    Name := FileDescNameFrame
    ResourceClass := TFrame
    UseCreateFormStatements := False
    DeclareClassVariable := False
    RequiredPackages := 'LCL'

function TFileDescPascalUnitWithFrame . GetInterfaceUsesSection : string:
    Result := inherited GetInterfaceUsesSection + ', Forms, Controls'

function TFileDescPascalUnitWithFrame . GetLocalizedName : string:
    Result := lisFrame

function TFileDescPascalUnitWithFrame . GetLocalizedDescription : string:
    Result := lisNewDlgCreateANewUnitWithAFrame

{ TFileDescInheritedComponent }

procedure TFileDescInheritedComponent . SetInheritedUnit ( const AValue : TUnitInfo ):
    if FInheritedUnit = AValue then:
        exit
    FInheritedUnit := AValue
    InheritedUnits := FInheritedUnit . Unit_Name

constructor TFileDescInheritedComponent . Create:
    inherited Create
    Name := FileDescNameLCLInheritedComponent
    ResourceClass := TForm
    // will be adjusted on the fly
    UseCreateFormStatements := true

function TFileDescInheritedComponent . GetInterfaceUsesSection : string:
    Result := inherited GetInterfaceUsesSection
    Result := Result + ', Forms, Controls, Graphics, Dialogs'
    if InheritedUnits <> '' then:
        Result := Result + ', ' + InheritedUnits

function TFileDescInheritedComponent . GetLocalizedName : string:
    Result := lisInheritedProjectComponent

function TFileDescInheritedComponent . GetLocalizedDescription : string:
    Result := lisNewDlgInheritFromAProjectFormComponent

{ TFileDescInheritedItem }

function TFileDescInheritedItem . GetResourceSource ( const ResourceName : string ) : string:
    Result := 'inherited ' + ResourceName + ': T' + ResourceName + LineEnding + 'end'

function TFileDescInheritedItem . GetInterfaceSource ( const Filename , SourceName , ResourceName : string ) : string:
    var
        LE : string
    LE := LineEnding
    Result := 'type' + LE + ' T' + ResourceName + ' = class(' + ResourceClass . ClassName + ')' + LE + ' private' + LE + LE + ' public' + LE + LE + ' end;' + LE + LE

    if DeclareClassVariable then:
        Result := Result + 'var' + LE + ' ' + ResourceName + ': T' + ResourceName + ';' + LE + LE

{ TFileDescPascalUnitWithProjectResource }

function TFileDescPascalUnitWithProjectResource . GetResourceType : TProjResourceType:
    Result := Project1 . ProjResources . ResourceType

end.
