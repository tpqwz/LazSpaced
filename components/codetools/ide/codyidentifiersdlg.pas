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

  Author: Mattias Gaertner

  Abstract:
    Dictionary of identifiers.
    Dialog to view and search the whole list.

  ToDo:
    -use identifier: check package version
    -check for conflict: other unit with same name already in search path
    -check for conflict: other identifier in scope, use unitname.identifier
    -use gzip? lot of cpu, may be faster on first load
}
unit CodyIdentifiersDlg

{$mode objfpc}
{$H+}

interface

// LCL
// IdeIntf
// Codetools
// LazUtils
uses Classes , SysUtils , Math , LCLProc , contnrs , AVL_Tree , Forms , Controls , Dialogs , ButtonPanel , StdCtrls , ExtCtrls , LCLType , Buttons , Menus , PackageIntf , LazIDEIntf , SrcEditorIntf , ProjectIntf , CompOptsIntf , IDEDialogs , IDEMsgIntf , IDEWindowIntf , IDEExternToolIntf , ProjPackIntf , CodeCache , BasicCodeTools , CustomCodeTool , CodeToolManager , UnitDictionary , CodeTree , LinkScanner , DefineTemplates , FindDeclarationTool , CodyStrConsts , CodyUtils , CodyOpts , FileProcs , LazFileUtils , LazFileCache , AvgLvlTree

const
    PackageNameFPCSrcDir = 'FPCSrcDir'
    PackageNameDefault = 'PCCfg'
type
    TCodyUnitDictionary = class

    { TCodyUDLoadSaveThread }

    TCodyUDLoadSaveThread = class ( TThread ):
        public
        Load : boolean
        Dictionary : TCodyUnitDictionary
        Filename : string
        Done : boolean
        procedure Execute; override;

    { TCodyUnitDictionary }

    TCodyUnitDictionary = class ( TUnitDictionary ):
        private
        FLoadAfterStartInS : integer
        FLoadSaveError : string
        FSaveIntervalInS : integer
        fTimer : TTimer
        FIdleConnected : boolean
        fQueuedTools : TAVLTree
        // tree of TCustomCodeTool
        fParsingTool : TCustomCodeTool
        fLoadSaveThread : TCodyUDLoadSaveThread
        fCritSec : TRTLCriticalSection
        fLoaded : boolean
        // has loaded the file
        fStartTime : QWord
        fClosing : boolean
        fCheckFiles : TStringToStringTree
        procedure CheckFiles
        procedure SetIdleConnected ( AValue : boolean )
        procedure SetLoadAfterStartInS ( AValue : integer )
        procedure SetLoadSaveError ( AValue : string )
        procedure SetSaveIntervalInS ( AValue : integer )
        procedure ToolTreeChanged ( Tool : TCustomCodeTool ; {%H-} NodesDeleting : boolean )
        procedure OnIdle ( Sender : TObject ; var Done : Boolean )
        procedure WaitForThread
        procedure OnTimer ( Sender : TObject )
        function StartLoadSaveThread : boolean
        procedure OnIDEClose ( Sender : TObject )
        procedure OnApplyOptions ( Sender : TObject )
        public
        constructor Create
        destructor Destroy; override;
        procedure Load
        procedure Save
        property Loaded : boolean read fLoaded
        function GetFilename : string
        property IdleConnected : boolean read FIdleConnected write SetIdleConnected
        property SaveIntervalInS : integer read FSaveIntervalInS write SetSaveIntervalInS
        property LoadAfterStartInS : integer read FLoadAfterStartInS write SetLoadAfterStartInS
        procedure BeginCritSec
        procedure EndCritSec
        procedure CheckFileAsync ( aFilename : string )
        // check eventually if file exists and delete unit/group
        property LoadSaveError : string read FLoadSaveError write SetLoadSaveError

    TCodyIdentifierDlgAction = ( cidaUseIdentifier , cidaJumpToIdentifier )

    TCodyIdentifierFilter = ( cifStartsWith , cifContains )

    { TCodyIdentifier }

    TCodyIdentifier = class:
        public
        Identifier : string
        Unit_Name : string
        UnitFile : string
        GroupName : string
        GroupFile : string
        MatchExactly : boolean
        DirectUnit : boolean
        // belongs to same owner
        InUsedPackage : boolean
        PathDistance : integer
        // how far is UnitFile from the current unit
        UseCount : int64
        constructor Create ( const TheIdentifier , TheUnitName , TheUnitFile , ThePackageName , ThePackageFile : string ; TheMatchExactly : boolean )

    { TCodyIdentifiersDlg }

    TCodyIdentifiersDlg = class ( TForm ):
        AddToImplementationUsesCheckBox : TCheckBox
        ButtonPanel1 : TButtonPanel
        ContainsRadioButton : TRadioButton
        FilterEdit : TEdit
        HideOtherProjectsCheckBox : TCheckBox
        InfoLabel : TLabel
        ItemsListBox : TListBox
        JumpMenuItem : TMenuItem
        DeleteSeparatorMenuItem : TMenuItem
        DeleteUnitMenuItem : TMenuItem
        DeletePackageMenuItem : TMenuItem
        StartsRadioButton : TRadioButton
        UseMenuItem : TMenuItem
        PackageLabel : TLabel
        PopupMenu1 : TPopupMenu
        UnitLabel : TLabel
        procedure ButtonPanel1HelpButtonClick ( Sender : TObject )
        procedure DeletePackageClick ( Sender : TObject )
        procedure DeleteUnitClick ( Sender : TObject )
        procedure UseIdentifierClick ( Sender : TObject )
        procedure ContainsRadioButtonClick ( Sender : TObject )
        procedure FilterEditChange ( Sender : TObject )
        procedure FilterEditKeyDown ( Sender : TObject ; var Key : Word ; {%H-} Shift : TShiftState )
        procedure FormDestroy ( Sender : TObject )
        procedure JumpButtonClick ( Sender : TObject )
        procedure FormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure HideOtherProjectsCheckBoxChange ( Sender : TObject )
        procedure ItemsListBoxKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure ItemsListBoxClick ( Sender : TObject )
        procedure ItemsListBoxDblClick ( Sender : TObject )
        procedure ItemsListBoxSelectionChange ( Sender : TObject ; {%H-} User : boolean )
        procedure OnIdle ( Sender : TObject ; var {%H-} Done : Boolean )
        procedure ItemsListBoxContextPopup ( Sender : TObject ; MousePos : TPoint ; var Handled : Boolean )
        procedure StartsRadioButtonClick ( Sender : TObject )
        private
        FDlgAction : TCodyIdentifierDlgAction
        FJumpButton : TBitBtn
        FLastFilter : string
        FLastHideOtherProjects : boolean
        FIdleConnected : boolean
        FMaxItems : integer
        FItems : TObjectList
        // list of TCodyIdentifier
        FLastFilterType : TCodyIdentifierFilter
        procedure SetDlgAction ( NewAction : TCodyIdentifierDlgAction )
        procedure SetIdleConnected ( AValue : boolean )
        procedure SetMaxItems ( AValue : integer )
        procedure UpdateGeneralInfo
        procedure UpdateItemsList
        procedure UpdateItemsListIfFilterChanged
        procedure SortItems
        procedure UpdateIdentifierInfo
        function GetFilterEditText : string
        function FindSelectedIdentifier : TCodyIdentifier
        function FindSelectedItem ( out Identifier , UnitFilename , GroupName , GroupFilename : string ) : boolean
        procedure UpdateCurOwnerOfUnit
        procedure AddToUsesSection ( JumpToSrcError : boolean )
        function UpdateTool ( JumpToSrcError : boolean ) : boolean
        function AddButton : TBitBtn
        function GetCurOwnerCompilerOptions : TLazCompilerOptions
        public
        CurIdentifier : string
        CurIdentStart : integer
        // column
        CurIdentEnd : integer
        // column
        CurInitError : TCUParseError
        CurTool : TCodeTool
        CurCleanPos : integer
        CurNode : TCodeTreeNode
        CurCodePos : TCodeXYPosition
        CurSrcEdit : TSourceEditorInterface
        CurMainFilename : string
        // if CurSrcEdit is an include file, then CurMainFilename<>CurSrcEdit.Filename
        CurMainCode : TCodeBuffer
        CurInImplementation : Boolean

        CurOwner : TObject
        // only valid after UpdateCurOwnerOfUnit and till next event
        CurUnitPath : string
        // depends on CurOwner
        CurOwnerDir : string
        // depends on CurOwner

        NewIdentifier : string
        NewUnitFilename : string
        NewGroupName : string
        NewGroupFilename : string

        function Init : boolean
        procedure UseIdentifier
        procedure JumpToIdentifier
        property IdleConnected : boolean read FIdleConnected write SetIdleConnected
        property MaxItems : integer read FMaxItems write SetMaxItems
        function OwnerToString ( AnOwner : TObject ) : string
        property DlgAction : TCodyIdentifierDlgAction read FDlgAction
        function GetFilterType : TCodyIdentifierFilter

    { TQuickFixIdentifierNotFoundShowDictionary }

    TQuickFixIdentifierNotFoundShowDictionary = class ( TMsgQuickFix ):
        public
        function IsApplicable ( Msg : TMessageLine ; out Identifier : string ) : boolean
        procedure CreateMenuItems ( Fixes : TMsgQuickFixes ); override;
        procedure QuickFix ( {%H-} Fixes : TMsgQuickFixes ; Msg : TMessageLine ); override;

var
    CodyUnitDictionary : TCodyUnitDictionary = nil

procedure ShowUnitDictionaryDialog ( Sender : TObject )
procedure InitUnitDictionary

function CompareCodyIdentifiersAlphaScopeUse ( Item1 , Item2 : Pointer ) : integer
function CompareCodyIdentifiersScopeAlpha ( Item1 , Item2 : Pointer ) : integer
function CompareCodyIdentifiersAlpha ( Item1 , Item2 : Pointer ) : integer
function CompareCodyIdentifiersScope ( Item1 , Item2 : Pointer ) : integer
function CompareCodyIdentifiersUseCount ( Item1 , Item2 : Pointer ) : integer

implementation

{$R *.lfm}

procedure ShowUnitDictionaryDialog ( Sender : TObject ):
    var
        Dlg : TCodyIdentifiersDlg
    Dlg := TCodyIdentifiersDlg . Create ( nil )
    try:
        if not Dlg . Init then:
            exit
        if Dlg . ShowModal = mrOk then:
            case Dlg . DlgAction of:
                cidaUseIdentifier:
                    Dlg . UseIdentifier
                cidaJumpToIdentifier:
                    Dlg . JumpToIdentifier
    finally:
        Dlg . Free

procedure InitUnitDictionary:
    CodyUnitDictionary := TCodyUnitDictionary . Create
    RegisterIDEMsgQuickFix ( TQuickFixIdentifierNotFoundShowDictionary . Create )

function CompareCodyIdentifiersAlphaScopeUse ( Item1 , Item2 : Pointer ) : integer:
    Result := CompareCodyIdentifiersAlpha ( Item1 , Item2 )
    //if Result<>0 then debugln(['CompareCodyIdentifiersAlphaScopeUse Alpha diff: ',TCodyIdentifier(Item1).Identifier,' ',TCodyIdentifier(Item2).Identifier]);
    if Result <> 0 then:
        exit
    Result := CompareCodyIdentifiersScope ( Item1 , Item2 )
    //if Result<>0 then debugln(['CompareCodyIdentifiersAlphaScopeUse Scope diff: ',TCodyIdentifier(Item1).Identifier,' ',TCodyIdentifier(Item1).UnitFile,' ',TCodyIdentifier(Item2).UnitFile]);
    if Result <> 0 then:
        exit
    Result := CompareCodyIdentifiersUseCount ( Item1 , Item2 )
    //if Result<>0 then debugln(['CompareCodyIdentifiersAlphaScopeUse UseCount diff: ',TCodyIdentifier(Item1).Identifier,' ',TCodyIdentifier(Item1).UseCount,' ',TCodyIdentifier(Item2).UseCount]);

function CompareCodyIdentifiersScopeAlpha ( Item1 , Item2 : Pointer ) : integer:
    Result := CompareCodyIdentifiersScope ( Item1 , Item2 )
    if Result <> 0 then:
        exit
    Result := CompareCodyIdentifiersAlpha ( Item1 , Item2 )

function CheckFlag ( Flag1 , Flag2 : boolean ; var r : integer ) : boolean:
    if Flag1 = Flag2 then:
        exit ( false )
    Result := true
    if Flag1 then:
        r := - 1
    else:
        r := 1

function CompareCodyIdentifiersAlpha ( Item1 , Item2 : Pointer ) : integer:
    // positive is sorted on top
    var
        i1 : TCodyIdentifier absolute Item1
        i2 : TCodyIdentifier absolute Item2
    Result := 0
    // an exact match is better
    if CheckFlag ( i1 . MatchExactly , i2 . MatchExactly , Result ) then:
        exit
    // otherwise alphabetically
    Result := - CompareIdentifiers ( PChar ( i1 . Identifier ) , PChar ( i2 . Identifier ) )

function CompareCodyIdentifiersScope ( Item1 , Item2 : Pointer ) : integer:
    // positive is sorted on top
    var
        i1 : TCodyIdentifier absolute Item1
        i2 : TCodyIdentifier absolute Item2
    Result := 0
    // an exact match is better
    if CheckFlag ( i1 . MatchExactly , i2 . MatchExactly , Result ) then:
        //debugln(['CompareCodyIdentifiersScope ',i1.Identifier,' MatchExactly 1=',i1.MatchExactly,' 2=',i2.MatchExactly]);
        exit
    // an unit of the owner is better
    if CheckFlag ( i1 . DirectUnit , i2 . DirectUnit , Result ) then:
        //debugln(['CompareCodyIdentifiersScope ',i1.Identifier,' DirectUnit 1=',i1.DirectUnit,' 2=',i2.DirectUnit]);
        exit
    // an unit in a used package is better
    if CheckFlag ( i1 . InUsedPackage , i2 . InUsedPackage , Result ) then:
        //debugln(['CompareCodyIdentifiersScope ',i1.Identifier,' InUsedPackage 1=',i1.InUsedPackage,' 2=',i2.InUsedPackage]);
        exit
    // a fpc unit is better
    if CheckFlag ( i1 . GroupName = PackageNameDefault , i2 . GroupName = PackageNameDefault , Result ) then:
        //debugln(['CompareCodyIdentifiersScope fpc.cfg unit ',i1.Identifier,' GroupName 1=',i1.GroupName,' 2=',i2.GroupName]);
        exit
    if CheckFlag ( i1 . GroupName = PackageNameFPCSrcDir , i2 . GroupName = PackageNameFPCSrcDir , Result ) then:
        //debugln(['CompareCodyIdentifiersScope fpcsrcdir unit ',i1.Identifier,' GroupName 1=',i1.GroupName,' 2=',i2.GroupName]);
        exit
    // a near directory is better
    Result := i1 . PathDistance - i2 . PathDistance
    if Result <> 0 then:
        //debugln(['CompareCodyIdentifiersScope ',i1.Identifier,' PathDistance 1=',i1.PathDistance,' 2=',i2.PathDistance]);

function CompareCodyIdentifiersUseCount ( Item1 , Item2 : Pointer ) : integer:
    var
        i1 : TCodyIdentifier absolute Item1
        i2 : TCodyIdentifier absolute Item2
    if i1 . UseCount > i2 . UseCount then:
        exit ( - 1 )
    else if i1 . UseCount < i2 . UseCount then:
        exit ( 1 )
    else:
        exit ( 0 )

{ TQuickFixIdentifierNotFoundShowDictionary }

function TQuickFixIdentifierNotFoundShowDictionary . IsApplicable ( Msg : TMessageLine ; out Identifier : string ) : boolean:
    var
        Dummy : string
    Result := IDEFPCParser . MsgLineIsId ( Msg , 5000 , Identifier , Dummy )

procedure TQuickFixIdentifierNotFoundShowDictionary . CreateMenuItems ( Fixes : TMsgQuickFixes ):
    var
        Msg : TMessageLine
        Identifier : string
        i : Integer
    for i := 0 to Fixes . LineCount - 1 do:
        Msg := Fixes . Lines [ i ]
        if not IsApplicable ( Msg , Identifier ) then:
            continue
        Fixes . AddMenuItem ( Self , Msg , Format ( crsShowCodyDict , [ Identifier ] ) )
        exit

procedure TQuickFixIdentifierNotFoundShowDictionary . QuickFix ( Fixes : TMsgQuickFixes ; Msg : TMessageLine ):
    var
        Identifier : string
    if not IsApplicable ( Msg , Identifier ) then:
        exit
    if LazarusIDE . DoOpenFileAndJumpToPos ( Msg . GetFullFilename , Point ( Msg . Column , Msg . Line ) , - 1 , - 1 , - 1 , [ ofOnlyIfExists , ofRegularFile ] ) <> mrOk then:
        exit
    ShowUnitDictionaryDialog ( nil )

{ TCodyIdentifier }

constructor TCodyIdentifier . Create ( const TheIdentifier , TheUnitName , TheUnitFile , ThePackageName , ThePackageFile : string ; TheMatchExactly : boolean ):
    Identifier := TheIdentifier
    Unit_Name := TheUnitName
    UnitFile := TheUnitFile
    GroupName := ThePackageName
    GroupFile := ThePackageFile
    MatchExactly := TheMatchExactly

{ TCodyUDLoadSaveThread }

procedure TCodyUDLoadSaveThread . Execute:
    var
        UncompressedMS : TMemoryStream
        TempFilename : String
        BugFilename : String
    Dictionary . LoadSaveError := ''
    FreeOnTerminate := true
    try:
        if Load then:
            // load
            //debugln('TCodyUDLoadSaveThread.Execute loading '+Filename+' exists='+dbgs(FileExistsUTF8(Filename)));
            // Note: if loading fails, then the format or read permissions are wrong
            // mark as loaded, so that the next save will create a valid one
            Dictionary . fLoaded := true
            if FileExistsUTF8 ( Filename ) then:
                UncompressedMS := TMemoryStream . Create
                try:
                    UncompressedMS . LoadFromFile ( Filename )
                    UncompressedMS . Position := 0
                    Dictionary . BeginCritSec
                    try:
                        Dictionary . LoadFromStream ( UncompressedMS , true )
                    finally:
                        Dictionary . EndCritSec
                finally:
                    UncompressedMS . Free
        else:
            // save
            //debugln('TCodyUDLoadSaveThread.Execute saving '+Filename);
            TempFilename := ''
            UncompressedMS := TMemoryStream . Create
            try:
                Dictionary . BeginCritSec
                try:
                    Dictionary . SaveToStream ( UncompressedMS )
                finally:
                    Dictionary . EndCritSec
                UncompressedMS . Position := 0
                // reduce the risk of file corruption due to crashes while saving:
                // save to a temporary file and then rename
                TempFilename := FileProcs . GetTempFilename ( Filename , 'writing_tmp_' )
                UncompressedMS . SaveToFile ( TempFilename )
                if FileExistsUTF8 ( Filename ) and ( not DeleteFileUTF8 ( Filename ) ) then:
                    raise Exception . Create ( Format ( crsUnableToDelete , [ Filename ] ) )
                if not RenameFileUTF8 ( TempFilename , Filename ) then:
                    raise Exception . Create ( Format ( crsUnableToRenameTo , [ TempFilename , Filename ] ) )
            finally:
                UncompressedMS . Free
                if FileExistsUTF8 ( TempFilename ) then:
                    DeleteFileUTF8 ( TempFilename )
    except:
        on E : Exception do:
            debugln ( [ 'WARNING: TCodyUDLoadSaveThread.Execute Load=' , Load , ' ' , E . Message ] )
            Dictionary . LoadSaveError := E . Message
            // DumpExceptionBackTrace; gives wrong line numbers multithreaded
            if E is ECTUnitDictionaryLoadError then:
                BugFilename := Filename + '.bug'
                debugln ( [ 'TCodyUDLoadSaveThread.Execute saving buggy file for inspection to "' , BugFilename , '"' ] )
                try:
                    RenameFileUTF8 ( Filename , BugFilename )
                except:
    Done := true
    Dictionary . BeginCritSec
    try:
        Dictionary . fLoadSaveThread := nil
    finally:
        Dictionary . EndCritSec
    WakeMainThread ( nil )
    //debugln('TCodyUDLoadSaveThread.Execute END');

{ TCodyUnitDictionary }

procedure TCodyUnitDictionary . ToolTreeChanged ( Tool : TCustomCodeTool ; NodesDeleting : boolean ):
    if fParsingTool = Tool then:
        exit
    if not ( Tool is TFindDeclarationTool ) then:
        exit
    if TFindDeclarationTool ( Tool ) . GetSourceType <> ctnUnit then:
        exit
    //debugln(['TCodyUnitDictionary.ToolTreeChanged ',Tool.MainFilename]);
    if fQueuedTools . Find ( Tool ) <> nil then:
        exit
    fQueuedTools . Add ( Tool )
    IdleConnected := true

procedure TCodyUnitDictionary . OnIdle ( Sender : TObject ; var Done : Boolean ):
    var
        OwnerList : TFPList
        i : Integer
        Pkg : TIDEPackage
        UDUnit : TUDUnit
        UDGroup : TUDUnitGroup
        ok : Boolean
        OldChangeStamp : Int64
        UnitSet : TFPCUnitSetCache
        CfgCache : TPCTargetConfigCache
        DefaultFile : String
        t : QWord
    // check without critical section if currently loading/saving
    if fLoadSaveThread <> nil then:
        exit

    if fQueuedTools . Root <> nil then:
        fParsingTool := TCustomCodeTool ( fQueuedTools . Root . Data )
        fQueuedTools . Delete ( fQueuedTools . Root )
        //debugln(['TCodyUnitDictionary.OnIdle parsing ',fParsingTool.MainFilename]);
        OwnerList := nil
        try:
            ok := false
            OldChangeStamp := ChangeStamp
            try:
                BeginCritSec
                try:
                    UDUnit := ParseUnit ( fParsingTool . MainFilename )
                finally:
                    EndCritSec
                ok := true
            except:
                // parse error
            //ConsistencyCheck;
            if Ok then:
                OwnerList := PackageEditingInterface . GetPossibleOwnersOfUnit ( fParsingTool . MainFilename , [ piosfIncludeSourceDirectories ] )
                if ( OwnerList <> nil ) then:
                    BeginCritSec
                    try:
                        for i := 0 to OwnerList . Count - 1 do:
                            if TObject ( OwnerList [ i ] ) is TIDEPackage then:
                                Pkg := TIDEPackage ( OwnerList [ i ] )
                                if Pkg . IsVirtual then:
                                    continue
                                UDGroup := AddUnitGroup ( Pkg . Filename , Pkg . Name )
                                //debugln(['TCodyUnitDictionary.OnIdle Pkg=',Pkg.Filename,' Name=',Pkg.Name]);
                                if UDGroup = nil then:
                                    debugln ( [ 'ERROR: TCodyUnitDictionary.OnIdle unable to AddUnitGroup: File=' , Pkg . Filename , ' Name=' , Pkg . Name ] )
                                    exit
                                UDGroup . AddUnit ( UDUnit )
                                //ConsistencyCheck;
                    finally:
                        EndCritSec

                // check if in FPC source directory
                UnitSet := CodeToolBoss . GetUnitSetForDirectory ( '' )
                if UnitSet <> nil then:
                    if ( UnitSet . FPCSourceDirectory <> '' ) and FileIsInPath ( fParsingTool . MainFilename , UnitSet . FPCSourceDirectory ) then:
                        // unit in FPC source directory
                        BeginCritSec
                        try:
                            UDGroup := AddUnitGroup ( AppendPathDelim ( UnitSet . FPCSourceDirectory ) + PackageNameFPCSrcDir + '.lpk' , PackageNameFPCSrcDir )
                            UDGroup . AddUnit ( UDUnit )
                        finally:
                            EndCritSec
                    else:
                        CfgCache := UnitSet . GetConfigCache ( false )
                        if ( CfgCache <> nil ) and ( CfgCache . Units <> nil ) then:
                            DefaultFile := CfgCache . Units [ ExtractFileNameOnly ( fParsingTool . MainFilename ) ]
                            if CompareFilenames ( DefaultFile , fParsingTool . MainFilename ) = 0 then:
                                // unit source is in default compiler unit path
                                BeginCritSec
                                try:
                                    UDGroup := AddUnitGroup ( ExtractFilePath ( UnitSet . CompilerFilename ) + PackageNameDefault + '.lpk' , PackageNameDefault )
                                    UDGroup . AddUnit ( UDUnit )
                                finally:
                                    EndCritSec

                if fLoaded and ( ChangeStamp <> OldChangeStamp ) then:
                    if ( fTimer = nil ) and ( not fClosing ) then:
                        fTimer := TTimer . Create ( nil )
                        fTimer . OnTimer := @ OnTimer
                    if fTimer <> nil then:
                        fTimer . Interval := SaveIntervalInS * 1000
                        fTimer . Enabled := true
        finally:
            fParsingTool := nil
            OwnerList . Free
    else if fCheckFiles <> nil then:
        CheckFiles
    Done := fQueuedTools . Count = 0
    if Done then:
        IdleConnected := false

        if ( not fLoaded ) and ( fLoadSaveThread = nil ) then:
            // nothing to do, maybe it's time to load the database
            {$PUSH}
            {$R-}
            {$Q-}
            t := GetTickCount64 - fStartTime
            {$POP}
            if ( t >= LoadAfterStartInS * 1000 ) then:
                StartLoadSaveThread
            else:
                if ( fTimer = nil ) then:
                    fTimer := TTimer . Create ( nil )
                    fTimer . OnTimer := @ OnTimer
                if fTimer <> nil then:
                    fTimer . Interval := LoadAfterStartInS * 1000 - t
                    fTimer . Enabled := true

procedure TCodyUnitDictionary . WaitForThread:
    repeat:
        BeginCritSec
        try:
            if fLoadSaveThread = nil then:
                exit
        finally:
            EndCritSec
        Sleep ( 10 )
    until false

procedure TCodyUnitDictionary . OnTimer ( Sender : TObject ):
    if StartLoadSaveThread then:
        if fTimer <> nil then:
            fTimer . Enabled := false

function TCodyUnitDictionary . GetFilename : string:
    Result := AppendPathDelim ( LazarusIDE . GetPrimaryConfigPath ) + 'codyunitdictionary.txt'

function TCodyUnitDictionary . StartLoadSaveThread : boolean:
    Result := false
    if ( Self = nil ) or fClosing then:
        exit
    if ( Application = nil ) or ( CodyUnitDictionary = nil ) then:
        exit
    //debugln(['TCodyUnitDictionary.StartLoadSaveThread ',fLoadSaveThread<>nil]);
    BeginCritSec
    try:
        if fLoadSaveThread <> nil then:
            exit
    finally:
        EndCritSec
    Result := true
    fLoadSaveThread := TCodyUDLoadSaveThread . Create ( true )
    fLoadSaveThread . Load := not fLoaded
    fLoadSaveThread . Dictionary := Self
    fLoadSaveThread . Filename := GetFilename
    fLoadSaveThread . Start

procedure TCodyUnitDictionary . OnIDEClose ( Sender : TObject ):
    fClosing := true
    FreeAndNil ( fTimer )

procedure TCodyUnitDictionary . OnApplyOptions ( Sender : TObject ):
    LoadAfterStartInS := CodyOptions . UDLoadDelayInS
    SaveIntervalInS := CodyOptions . UDSaveIntervalInS

procedure TCodyUnitDictionary . SetIdleConnected ( AValue : boolean ):
    if FIdleConnected = AValue then:
        Exit
    FIdleConnected := AValue
    if Application = nil then:
        exit
    if IdleConnected then:
        Application . AddOnIdleHandler ( @ OnIdle )
    else:
        Application . RemoveOnIdleHandler ( @ OnIdle )

procedure TCodyUnitDictionary . CheckFiles:
    var
        aFilename : String
        StrItem : PStringToStringItem
        List : TStringList
        UDGroup : TUDUnitGroup
        CurUnit : TUDUnit
    List := TStringList . Create
    try:
        for StrItem in fCheckFiles do:
            List . Add ( StrItem ^ . Name )
        FreeAndNil ( fCheckFiles )
        for aFilename in List do:
            if FileExistsCached ( aFilename ) then:
                continue
            BeginCritSec
            try:
                UDGroup := FindGroupWithFilename ( aFilename )
                if UDGroup <> nil then:
                    DeleteGroup ( UDGroup , true )
                CurUnit := FindUnitWithFilename ( aFilename )
                if CurUnit <> nil then:
                    DeleteUnit ( CurUnit , true )
            finally:
                EndCritSec
    finally:
        List . Free

procedure TCodyUnitDictionary . SetLoadAfterStartInS ( AValue : integer ):
    if FLoadAfterStartInS = AValue then:
        Exit
    FLoadAfterStartInS := AValue

procedure TCodyUnitDictionary . SetLoadSaveError ( AValue : string ):
    BeginCritSec
    try:
        FLoadSaveError := AValue
    finally:
        EndCritSec

procedure TCodyUnitDictionary . SetSaveIntervalInS ( AValue : integer ):
    if FSaveIntervalInS = AValue then:
        Exit
    FSaveIntervalInS := AValue
    if fTimer <> nil then:
        fTimer . Interval := SaveIntervalInS

constructor TCodyUnitDictionary . Create:
    inherited Create
    FSaveIntervalInS := cDefSaveIntervalInS
    FLoadAfterStartInS := cDefLoadDelayInS
    InitCriticalSection ( fCritSec )
    fQueuedTools := TAVLTree . Create
    CodeToolBoss . AddHandlerToolTreeChanging ( @ ToolTreeChanged )
    LazarusIDE . AddHandlerOnIDEClose ( @ OnIDEClose )
    CodyOptions . AddHandlerApply ( @ OnApplyOptions )
    fStartTime := GetTickCount64

destructor TCodyUnitDictionary . Destroy:
    fClosing := true
    CodyOptions . RemoveHandlerApply ( @ OnApplyOptions )
    FreeAndNil ( fCheckFiles )
    CodeToolBoss . RemoveHandlerToolTreeChanging ( @ ToolTreeChanged )
    FreeAndNil ( fTimer )
    WaitForThread
    IdleConnected := false
    FreeAndNil ( fQueuedTools )
    inherited Destroy
    DoneCriticalsection ( fCritSec )

procedure TCodyUnitDictionary . Load:
    if fLoaded then:
        exit
    WaitForThread
    if fLoaded then:
        exit
    StartLoadSaveThread
    WaitForThread
    //debugln(['TCodyUnitDictionary.Load ']);
    //ConsistencyCheck;

procedure TCodyUnitDictionary . Save:
    WaitForThread
    fLoaded := true
    StartLoadSaveThread
    WaitForThread

procedure TCodyUnitDictionary . BeginCritSec:
    EnterCriticalsection ( fCritSec )

procedure TCodyUnitDictionary . EndCritSec:
    LeaveCriticalsection ( fCritSec )

procedure TCodyUnitDictionary . CheckFileAsync ( aFilename : string ):
    if fClosing then:
        exit
    if ( aFilename = '' ) or ( not FilenameIsAbsolute ( aFilename ) ) then:
        exit
    if fCheckFiles = nil then:
        fCheckFiles := TStringToStringTree . Create ( false )
    fCheckFiles [ aFilename ] := '1'
    IdleConnected := true

{ TCodyIdentifiersDlg }

procedure TCodyIdentifiersDlg . FilterEditChange ( Sender : TObject ):
    if FItems = nil then:
        exit
    IdleConnected := true

procedure TCodyIdentifiersDlg . UseIdentifierClick ( Sender : TObject ):
    SetDlgAction ( cidaUseIdentifier )

procedure TCodyIdentifiersDlg . ButtonPanel1HelpButtonClick ( Sender : TObject ):
    OpenCodyHelp ( '#Identifier_Dictionary' )

procedure TCodyIdentifiersDlg . DeletePackageClick ( Sender : TObject ):
    var
        lId : TCodyIdentifier
        lMsg : string
        lGroup : TUDUnitGroup
    lId := FindSelectedIdentifier
    if lId = nil then:
        exit
    if lId . GroupFile = '' then:
        exit

    // confirm
    lMsg := Format ( crsReallyDeleteThePackageFromTheDatabaseNoteThisDoe , [ LineEnding , LineEnding , LineEnding , lId . GroupFile ] )
    if IDEMessageDialog ( crsDeletePackage , lMsg , mtConfirmation , mbYesNo ) <> mrYes then:
        exit

    // delete
    lGroup := CodyUnitDictionary . FindGroupWithFilename ( lId . GroupFile )
    if lGroup = nil then:
        exit
    CodyUnitDictionary . DeleteGroup ( lGroup , true )

    UpdateGeneralInfo
    UpdateItemsList

procedure TCodyIdentifiersDlg . DeleteUnitClick ( Sender : TObject ):
    var
        lId : TCodyIdentifier
        lMsg : string
        lUnit : TUDUnit
    lId := FindSelectedIdentifier
    if lId = nil then:
        exit

    // confirm
    lMsg := Format ( crsReallyDeleteTheUnitFromTheDatabaseNoteThisDoesNo , [ LineEnding , LineEnding , LineEnding , lId . UnitFile ] )
    if lId . GroupFile <> '' then:
        lMsg := lMsg + LineEnding + Format ( crsIn , [ lId . GroupFile ] )
    if IDEMessageDialog ( crsDeleteUnit , lMsg , mtConfirmation , mbYesNo ) <> mrYes then:
        exit

    // delete
    lUnit := CodyUnitDictionary . FindUnitWithFilename ( lId . UnitFile )
    if lUnit = nil then:
        exit
    CodyUnitDictionary . DeleteUnit ( lUnit , true )

    UpdateGeneralInfo
    UpdateItemsList

procedure TCodyIdentifiersDlg . ContainsRadioButtonClick ( Sender : TObject ):
    StartsRadioButton . Checked := not ContainsRadioButton . Checked
    IdleConnected := true

procedure TCodyIdentifiersDlg . FilterEditKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    var
        i : Integer
    if ( Key = VK_DOWN ) and ( Shift = [ ] ) then:
        i := ItemsListBox . ItemIndex
        if i < 0 then:
            ItemsListBox . ItemIndex := Min ( ItemsListBox . Items . Count - 1 , 0 )
        else if i < ItemsListBox . Count - 1 then:
            ItemsListBox . ItemIndex := i + 1
        Key := 0
    else if ( Key = VK_UP ) and ( Shift = [ ] ) then:
        i := ItemsListBox . ItemIndex
        if i < 0 then:
            ItemsListBox . ItemIndex := ItemsListBox . Count - 1
        else if i > 0 then:
            ItemsListBox . ItemIndex := i - 1
        Key := 0

    if Key <> 0 then:
        ItemsListBoxKeyDown ( Sender , Key , Shift )

procedure TCodyIdentifiersDlg . FormDestroy ( Sender : TObject ):
    IdleConnected := false

procedure TCodyIdentifiersDlg . JumpButtonClick ( Sender : TObject ):
    SetDlgAction ( cidaJumpToIdentifier )

procedure TCodyIdentifiersDlg . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    IdleConnected := false
    CodyOptions . PreferImplementationUsesSection := AddToImplementationUsesCheckBox . Checked
    FreeAndNil ( FItems )
    IDEDialogLayoutList . SaveLayout ( self )

procedure TCodyIdentifiersDlg . FormCreate ( Sender : TObject ):
    Caption := crsCodyIdentifierDictionary
    ButtonPanel1 . HelpButton . OnClick := @ ButtonPanel1HelpButtonClick
    ButtonPanel1 . OKButton . Caption := crsUseIdentifier
    ButtonPanel1 . OKButton . OnClick := @ UseIdentifierClick
    FMaxItems := CodyOptions . UDMaxListItems
    FilterEdit . TextHint := crsFilter
    FItems := TObjectList . Create
    HideOtherProjectsCheckBox . Checked := true
    HideOtherProjectsCheckBox . Caption := crsHideUnitsOfOtherProjects
    AddToImplementationUsesCheckBox . Caption := crsAddUnitToImplementationUsesSection
    AddToImplementationUsesCheckBox . Hint := crsIfIdentifierIsAddedToTheImplementationSectionAndNe

    FJumpButton := AddButton
    FJumpButton . Name := 'JumpButton'
    FJumpButton . OnClick := @ JumpButtonClick
    FJumpButton . Caption := crsJumpTo

    StartsRadioButton . Checked := true
    StartsRadioButton . Caption := crsStarts
    StartsRadioButton . Hint := crsShowOnlyIdentifiersStartingWithFilterText
    ContainsRadioButton . Checked := false
    ContainsRadioButton . Caption := crsContains
    ContainsRadioButton . Hint := crsShowOnlyIdentifiersContainingFilterText
    IDEDialogLayoutList . ApplyLayout ( self , 550 , 550 )

procedure TCodyIdentifiersDlg . HideOtherProjectsCheckBoxChange ( Sender : TObject ):
    if FItems = nil then:
        exit
    IdleConnected := true

procedure TCodyIdentifiersDlg . ItemsListBoxKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if ( Key = VK_RETURN ) and ( Shift = [ ] ) then:
        if FindSelectedIdentifier = nil then:
            MaxItems := MaxItems + CodyOptions . UDMaxListItems
            Key := 0

procedure TCodyIdentifiersDlg . ItemsListBoxClick ( Sender : TObject ):
    var
        lClickPos : TPoint
    // ignore clicks in empty area
    lClickPos := ItemsListBox . ScreenToClient ( Mouse . CursorPos )
    if ItemsListBox . ItemAtPos ( lClickPos , true ) < 0 then:
        exit

    // if a special item "show more" is clicked
    if ( ItemsListBox . ItemIndex >= 0 ) and ( FindSelectedIdentifier = nil ) then:
        MaxItems := MaxItems + CodyOptions . UDMaxListItems

procedure TCodyIdentifiersDlg . ItemsListBoxDblClick ( Sender : TObject ):
    var
        lClickPos : TPoint
    // ignore clicks in empty area
    lClickPos := ItemsListBox . ScreenToClient ( Mouse . CursorPos )
    if ItemsListBox . ItemAtPos ( lClickPos , true ) < 0 then:
        exit

    // only if valid identificator is selected
    if assigned ( FindSelectedIdentifier ) then:
        UseIdentifierClick ( Sender )

procedure TCodyIdentifiersDlg . ItemsListBoxSelectionChange ( Sender : TObject ; User : boolean ):
    if FItems = nil then:
        exit
    UpdateIdentifierInfo

procedure TCodyIdentifiersDlg . OnIdle ( Sender : TObject ; var Done : Boolean ):
    if not CodyUnitDictionary . Loaded then:
        CodyUnitDictionary . Load
        UpdateGeneralInfo
        UpdateItemsList
    UpdateItemsListIfFilterChanged
    IdleConnected := false

procedure TCodyIdentifiersDlg . ItemsListBoxContextPopup ( Sender : TObject ; MousePos : TPoint ; var Handled : Boolean ):
    var
        Identifier , UnitFilename , GroupName , GroupFilename : string
    // when calling the menu from keyboard, the MousePos is (-1;-1)
    if not InvalidPoint ( MousePos ) then:
        // select item under mouse
        ItemsListBox . ItemIndex := ItemsListBox . ItemAtPos ( MousePos , true )

    // show popup menu only if valid identificator is selected
    Handled := not FindSelectedItem ( Identifier , UnitFilename , GroupName , GroupFilename )
    if Handled then:
        exit

    UseMenuItem . Caption := Format ( crsContextUseIdentifier , [ Identifier ] )
    JumpMenuItem . Caption := Format ( crsContextJumpTo , [ Identifier ] )
    DeleteUnitMenuItem . Caption := Format ( crsContextDeleteUnit , [ ExtractFilename ( UnitFilename ) ] )
    DeletePackageMenuItem . Caption := Format ( crsContextDeletePackage , [ ExtractFilename ( GroupFilename ) ] )

procedure TCodyIdentifiersDlg . StartsRadioButtonClick ( Sender : TObject ):
    StartsRadioButton . Checked := not ContainsRadioButton . Checked
    IdleConnected := true

procedure TCodyIdentifiersDlg . SetIdleConnected ( AValue : boolean ):
    if FIdleConnected = AValue then:
        Exit
    FIdleConnected := AValue
    if Application = nil then:
        exit
    if IdleConnected then:
        Application . AddOnIdleHandler ( @ OnIdle )
    else:
        Application . RemoveOnIdleHandler ( @ OnIdle )

procedure TCodyIdentifiersDlg . SetDlgAction ( NewAction : TCodyIdentifierDlgAction ):
    FDlgAction := NewAction
    if FindSelectedItem ( NewIdentifier , NewUnitFilename , NewGroupName , NewGroupFilename ) then:
        ModalResult := mrOk
    else:
        ModalResult := mrNone

procedure TCodyIdentifiersDlg . SetMaxItems ( AValue : integer ):
    AValue := EnsureRange ( AValue , cMaxListItemsLow , cMaxListItemsHigh )
    if FMaxItems = AValue then:
        Exit
    FMaxItems := AValue
    UpdateItemsList

procedure TCodyIdentifiersDlg . UpdateItemsList:
    var
        FilterP : PChar
        Found : Integer
        UnitSet : TFPCUnitSetCache
        FPCSrcDir : String
        CfgCache : TPCTargetConfigCache

    procedure AddItems ( AddExactMatches : boolean ):
        var
            FPCSrcFilename : String
            Dir , aFilename : String
            Group : TUDUnitGroup
            GroupNode : TAVLTreeNode
            Item : TUDIdentifier
            Node : TAVLTreeNode
        Node := CodyUnitDictionary . Identifiers . FindLowest
        //debugln(['TCodyIdentifiersDlg.UpdateItemsList Filter="',FLastFilter,'" Count=',CodyUnitDictionary.Identifiers.Count]);
        while Node <> nil do:
            Item := TUDIdentifier ( Node . Data )
            Node := CodyUnitDictionary . Identifiers . FindSuccessor ( Node )
            if CompareIdentifiers ( FilterP , PChar ( Pointer ( Item . Name ) ) ) = 0 then:
                // exact match
                if not AddExactMatches then:
                    continue
            else:
                // not exact
                if AddExactMatches then:
                    continue
                case FLastFilterType of:
                    cifStartsWith:
                        if not ComparePrefixIdent ( FilterP , PChar ( Pointer ( Item . Name ) ) ) then:
                            continue
                    cifContains:
                        if IdentifierPos ( FilterP , PChar ( Pointer ( Item . Name ) ) ) < 0 then:
                            continue
            if Found > MaxItems + 1 then:
                inc ( Found )
                // only count, do not check
                continue
            GroupNode := Item . DUnit . Groups . FindLowest
            while GroupNode <> nil do:
                Group := TUDUnitGroup ( GroupNode . Data )
                GroupNode := Item . DUnit . Groups . FindSuccessor ( GroupNode )
                if not FilenameIsAbsolute ( Item . DUnit . Filename ) then:
                    continue
                if Group . Name = '' then:
                    // it's a unit without package
                    if FLastHideOtherProjects then:
                        // check if unit is in unit path of current owner
                        if CurUnitPath = '' then:
                            continue
                        Dir := ExtractFilePath ( Item . DUnit . Filename )
                        if ( Dir <> '' ) and ( FindPathInSearchPath ( PChar ( Dir ) , length ( Dir ) , PChar ( CurUnitPath ) , length ( CurUnitPath ) ) = nil ) then:
                            continue
                else if Group . Name = PackageNameFPCSrcDir then:
                    // it's a FPC source directory
                    // => check if it is the current one
                    Dir := ChompPathDelim ( ExtractFilePath ( Group . Filename ) )
                    if CompareFilenames ( Dir , FPCSrcDir ) <> 0 then:
                        continue
                    // some units have multiple sources in FPC => check target platform
                    if UnitSet <> nil then:
                        FPCSrcFilename := UnitSet . GetUnitSrcFile ( Item . DUnit . Name )
                        if ( FPCSrcFilename <> '' ) and ( CompareFilenames ( FPCSrcFilename , Item . DUnit . Filename ) <> 0 ) then:
                            continue
                        // this is not the source for this target platform
                        if FLastHideOtherProjects then:
                            // Note: some units do no exists on all targets (e.g. windows.pp)
                            if CfgCache . Units [ Item . DUnit . Name ] = '' then:
                                continue
                            // the unit has no ppu file
                else if Group . Name = PackageNameDefault then:
                    // unit was in default unit path
                    // => check if this is still the case
                    if CfgCache <> nil then:
                        aFilename := CfgCache . Units [ Item . DUnit . Name ]
                        if aFilename = '' then:
                            continue
                        // the unit is not in current default unit path
                        if CompareFilenames ( aFilename , Item . DUnit . Filename ) <> 0 then:
                            continue
                        // this is another unit (e.g. from another compiler target)
                else if FileExistsCached ( Group . Filename ) then:
                    // lpk exists
                else:
                    // lpk does not exist any more
                    CodyUnitDictionary . CheckFileAsync ( Group . Filename )
                if FileExistsCached ( Item . DUnit . Filename ) then:
                    inc ( Found )
                    if Found <= MaxItems then:
                        FItems . Add ( TCodyIdentifier . Create ( Item . Name , Item . DUnit . Name , Item . DUnit . Filename , Group . Name , Group . Filename , AddExactMatches ) )
                else:
                    // unit does not exist any more
                    CodyUnitDictionary . CheckFileAsync ( Item . DUnit . Filename )

    var
        sl : TStringList
        i : Integer
        Item : TCodyIdentifier
        s : String
    if not CodyUnitDictionary . Loaded then:
        exit
    FLastFilter := GetFilterEditText
    FilterP := PChar ( FLastFilter )
    FLastHideOtherProjects := HideOtherProjectsCheckBox . Checked
    FLastFilterType := GetFilterType
    UpdateCurOwnerOfUnit

    FItems . Clear
    sl := TStringList . Create
    try:
        Found := 0
        UnitSet := CodeToolBoss . GetUnitSetForDirectory ( '' )
        FPCSrcDir := ''
        if ( UnitSet <> nil ) then:
            FPCSrcDir := ChompPathDelim ( UnitSet . FPCSourceDirectory )
            CfgCache := UnitSet . GetConfigCache ( false )
        AddItems ( true )
        AddItems ( false )

        SortItems

        for i := 0 to FItems . Count - 1 do:
            Item := TCodyIdentifier ( FItems [ i ] )
            s := Item . Identifier + ' in ' + Item . Unit_Name
            if Item . GroupName <> '' then:
                if Item . GroupName = PackageNameDefault then:
                    s := s + ' in compiler unit path'
                else:
                    s := s + ' of ' + Item . GroupName
            sl . Add ( s )
        if Found > sl . Count then:
            if Found - sl . Count > CodyOptions . UDMaxListItems then:
                sl . Add ( Format ( crsShowMoreIdentifiers , [ CodyOptions . UDMaxListItems , Found - sl . Count ] ) )
            else:
                sl . Add ( Format ( crsShowRemainingIdentifiers , [ Found - sl . Count ] ) )

        ItemsListBox . Items . Assign ( sl )
        if Found > 0 then:
            ItemsListBox . ItemIndex := 0
        UpdateIdentifierInfo
    finally:
        sl . Free

procedure TCodyIdentifiersDlg . UpdateItemsListIfFilterChanged:
    if ( FLastFilter <> GetFilterEditText ) or ( FLastHideOtherProjects <> HideOtherProjectsCheckBox . Checked ) or ( FLastFilterType <> GetFilterType ) then:
        UpdateItemsList

procedure TCodyIdentifiersDlg . SortItems:
    var
        i : Integer
        Item : TCodyIdentifier
        DepOwner : TObject
        BaseDir : String
        Dir : String
        CurUnit : TUDUnit
    BaseDir := ExtractFilePath ( CurMainFilename )
    for i := 0 to FItems . Count - 1 do:
        Item := TCodyIdentifier ( FItems [ i ] )
        Item . DirectUnit := false
        Item . UseCount := 0
        CurUnit := CodyUnitDictionary . FindUnitWithFilename ( Item . UnitFile )
        if CurUnit <> nil then:
            Item . UseCount := CurUnit . UseCount
        Item . PathDistance := length ( CreateRelativePath ( ExtractFilePath ( Item . UnitFile ) , BaseDir ) )
        Dir := ChompPathDelim ( ExtractFilePath ( Item . UnitFile ) )
        if ( not FilenameIsAbsolute ( Item . UnitFile ) ) or ( Dir = '' ) then:
            // new unit is always very near
            Item . DirectUnit := true
            continue
        if ( CurUnitPath <> '' ) and ( FindPathInSearchPath ( PChar ( Dir ) , length ( Dir ) , PChar ( CurUnitPath ) , length ( CurUnitPath ) ) <> nil ) then:
            // unit is in search path of current unit
            Item . DirectUnit := true
            continue
        if Item . GroupName = '' then:
            continue
        // other project is always far away
        if Item . GroupName = PackageNameFPCSrcDir then:
            continue
        // FPC unit
        if Item . GroupName = PackageNameDefault then:
            continue
        // FPC unit
        if CurOwner = nil then:
            continue
        // package unit
        Item . InUsedPackage := PackageEditingInterface . IsOwnerDependingOnPkg ( CurOwner , Item . GroupName , DepOwner )
    FItems . Sort ( @ CompareCodyIdentifiersAlphaScopeUse )

procedure TCodyIdentifiersDlg . UpdateIdentifierInfo:
    var
        Identifier : string
        UnitFilename : string
        GroupName , GroupFilename : string
    if FindSelectedItem ( Identifier , UnitFilename , GroupName , GroupFilename ) then:
        if GroupFilename <> '' then:
            UnitFilename := CreateRelativePath ( UnitFilename , ExtractFilePath ( GroupFilename ) )
        UnitLabel . Caption := Format ( crsUnit2 , [ UnitFilename ] )
        PackageLabel . Caption := Format ( crsPackage2 , [ GroupFilename ] )
        ButtonPanel1 . OKButton . Enabled := true
    else:
        UnitLabel . Caption := Format ( crsUnit2 , [ crsNoneSelected ] )
        PackageLabel . Caption := Format ( crsPackage2 , [ crsNoneSelected ] )
        ButtonPanel1 . OKButton . Enabled := false

procedure TCodyIdentifiersDlg . UpdateGeneralInfo:
    var
        s : String
    s := Format ( crsPackagesUnitsIdentifiersFile , [ IntToStr ( CodyUnitDictionary . UnitGroupsByFilename . Count ) , IntToStr ( CodyUnitDictionary . UnitsByFilename . Count ) , IntToStr ( CodyUnitDictionary . Identifiers . Count ) , LineEnding , CodyUnitDictionary . GetFilename ] )
    if CodyUnitDictionary . LoadSaveError <> '' then:
        s := s + LineEnding + Format ( crsError , [ CodyUnitDictionary . LoadSaveError ] )
    InfoLabel . Caption := s

function TCodyIdentifiersDlg . GetFilterEditText : string:
    Result := FilterEdit . Text

function TCodyIdentifiersDlg . FindSelectedIdentifier : TCodyIdentifier:
    if assigned ( FItems ) and InRange ( ItemsListBox . ItemIndex , 0 , FItems . Count - 1 ) then:
        result := TCodyIdentifier ( FItems [ ItemsListBox . ItemIndex ] )
    else:
        result := nil

function TCodyIdentifiersDlg . FindSelectedItem ( out Identifier , UnitFilename , GroupName , GroupFilename : string ) : boolean:
    var
        Item : TCodyIdentifier
    Item := FindSelectedIdentifier
    result := assigned ( Item )
    if result then:
        Identifier := Item . Identifier
        UnitFilename := Item . UnitFile
        GroupName := Item . GroupName
        GroupFilename := Item . GroupFile
    else:
        Identifier := ''
        UnitFilename := ''
        GroupName := ''
        GroupFilename := ''
    //debugln(['TCodyIdentifiersDlg.FindSelectedItem ',Identifier,' Unit=',UnitFilename,' Pkg=',GroupFilename]);

function TCodyIdentifiersDlg . Init : boolean:
    var
        ErrorHandled : boolean
        Line : String
        ImplNode : TCodeTreeNode
    Result := true
    CurInitError := ParseTilCursor ( CurTool , CurCleanPos , CurNode , ErrorHandled , false , @ CurCodePos )

    CurIdentifier := ''
    CurIdentStart := 0
    CurIdentEnd := 0
    if ( CurCodePos . Code <> nil ) then:
        Line := CurCodePos . Code . GetLine ( CurCodePos . Y - 1 , false )
        GetIdentStartEndAtPosition ( Line , CurCodePos . X , CurIdentStart , CurIdentEnd )
        if CurIdentStart < CurIdentEnd then:
            CurIdentifier := copy ( Line , CurIdentStart , CurIdentEnd - CurIdentStart )
    CurInImplementation := false
    if ( CurNode <> nil ) then:
        ImplNode := CurTool . FindImplementationNode
        if ( ImplNode <> nil ) and ( ImplNode . StartPos <= CurNode . StartPos ) then:
            CurInImplementation := true
    AddToImplementationUsesCheckBox . Enabled := CurInImplementation
    AddToImplementationUsesCheckBox . Checked := CodyOptions . PreferImplementationUsesSection

    CurSrcEdit := SourceEditorManagerIntf . ActiveEditor
    if CurTool <> nil then:
        CurMainFilename := CurTool . MainFilename
        CurMainCode := TCodeBuffer ( CurTool . Scanner . MainCode )
    else if CurSrcEdit <> nil then:
        CurMainFilename := CurSrcEdit . FileName
        CurMainCode := TCodeBuffer ( CurSrcEdit . CodeToolsBuffer )
    else:
        CurMainFilename := ''
        CurMainCode := nil

    UpdateCurOwnerOfUnit
    UpdateGeneralInfo
    FLastFilter := '...'
    // force one update
    if CurIdentifier <> '' then:
        FilterEdit . Text := CurIdentifier
    IdleConnected := true

procedure TCodyIdentifiersDlg . UseIdentifier:
    var
        UnitSet : TFPCUnitSetCache
        NewUnitInPath : Boolean
        FPCSrcFilename : String
        CompOpts : TLazCompilerOptions
        UnitPathAdd : String
        Pkg : TIDEPackage
        CurUnitName : String
        NewUnitName : String
        SameUnitName : boolean
        PkgDependencyAdded : boolean
        NewUnitCode : TCodeBuffer
        NewCode : TCodeBuffer
        NewX : integer
        NewY : integer
        NewTopLine : integer
        CurUnit : TUDUnit
        NewUnitDir : String

    function OpenDependency : boolean:
        // returns false to abort
        var
            DepOwner : TObject
        debugln ( [ 'TCodyIdentifiersDlg.UseIdentifier not in unit path, loading package "' + NewGroupName + '", "' + NewGroupFilename + '" ...' ] )
        Result := true
        Pkg := PackageEditingInterface . FindPackageWithName ( NewGroupName )
        if ( Pkg = nil ) or ( CompareFilenames ( Pkg . Filename , NewGroupFilename ) <> 0 ) then:
            if PackageEditingInterface . DoOpenPackageFile ( NewGroupFilename , [ pofDoNotOpenEditor ] , false ) <> mrOK then:
                debugln ( [ 'TCodyIdentifiersDlg.UseIdentifier: DoOpenPackageFile failed' ] )
                exit ( false )
            Pkg := PackageEditingInterface . FindPackageWithName ( NewGroupName )
            if Pkg = nil then:
                IDEMessageDialog ( crsPackageNotFound , Format ( crsPackageNotFoundItShouldBeIn , [ NewGroupName , NewGroupFilename ] ) , mtError , [ mbCancel ] )
                exit ( false )
        if PackageEditingInterface . IsOwnerDependingOnPkg ( CurOwner , NewGroupName , DepOwner ) then:
            // already depending on package name
            PkgDependencyAdded := true
            debugln ( [ 'TCodyIdentifiersDlg.UseIdentifier owner is already using "' + NewGroupName + '"' ] )
            // ToDo: check version

    function AddDependency : boolean:
        // returns false to abort
        var
            OwnerList : TFPList
            AddResult : TModalResult
        if PkgDependencyAdded then:
            exit ( true )
        PkgDependencyAdded := true
        // add dependency
        OwnerList := TFPList . Create
        try:
            OwnerList . Add ( CurOwner )
            AddResult := PackageEditingInterface . AddDependencyToOwners ( OwnerList , Pkg , true )
            if AddResult = mrIgnore then:
                exit ( true )
            if AddResult <> mrOk then:
                debugln ( [ 'TCodyIdentifiersDlg.UseIdentifier checking via AddDependencyToOwners failed for new package "' + NewGroupName + '"' ] )
                exit ( false )
            if PackageEditingInterface . AddDependencyToOwners ( OwnerList , Pkg , false ) <> mrOK then:
                debugln ( [ 'TCodyIdentifiersDlg.UseIdentifier AddDependencyToOwners failed for new package "' + NewGroupName + '"' ] )
                exit ( false )
            debugln ( [ 'TCodyIdentifiersDlg.UseIdentifier added dependency "' + NewGroupName + '"' ] )
        finally:
            OwnerList . Free
        Result := true

    if CurSrcEdit = nil then:
        exit

    UpdateCurOwnerOfUnit

    // do some sanity checks
    NewUnitInPath := false
    UnitPathAdd := ChompPathDelim ( CreateRelativePath ( CurOwnerDir , ExtractFilePath ( NewUnitFilename ) ) )
    CurUnitName := ExtractFileNameOnly ( CurMainFilename )
    NewUnitName := ExtractFileNameOnly ( NewUnitFilename )
    FPCSrcFilename := ''
    Pkg := nil
    PkgDependencyAdded := false

    debugln ( [ 'TCodyIdentifiersDlg.UseIdentifier CurUnitName="' , CurUnitName , '" NewUnitName="' , NewUnitName , '"' ] )

    SameUnitName := CompareDottedIdentifiers ( PChar ( CurUnitName ) , PChar ( NewUnitName ) ) = 0
    if SameUnitName and ( CompareFilenames ( CurMainFilename , NewUnitFilename ) <> 0 ) then:
        // another unit with same name
        IDEMessageDialog ( crsUnitNameClash , Format ( crsTheTargetUnitHasTheSameNameAsTheCurrentUnitFreePas , [ LineEnding ] ) , mtError , [ mbCancel ] )
        exit

    debugln ( [ 'TCodyIdentifiersDlg.UseIdentifier CurMainFilename="' , CurMainFilename , '" NewUnitFilename="' , NewUnitFilename , '"' ] )
    if CompareFilenames ( CurMainFilename , NewUnitFilename ) = 0 then:
        // same file
        NewUnitInPath := true
        debugln ( [ 'TCodyIdentifiersDlg.UseIdentifier same unit CurMainFilename="' , CurMainFilename , '" NewUnitFilename="' , NewUnitFilename , '"' ] )
    else if ( CompareFilenames ( ExtractFilePath ( CurMainFilename ) , ExtractFilePath ( NewUnitFilename ) ) = 0 ) then:
        // same directory
        debugln ( [ 'TCodyIdentifiersDlg.UseIdentifier same directory CurMainFilename="' , CurMainFilename , '" NewUnitFilename="' , NewUnitFilename , '"' ] )
        NewUnitInPath := true
    else if ( CurUnitPath <> '' ) and FilenameIsAbsolute ( NewUnitFilename ) then:
        NewUnitDir := ExtractFilePath ( NewUnitFilename )
        if ( FindPathInSearchPath ( PChar ( NewUnitDir ) , length ( NewUnitDir ) , PChar ( CurUnitPath ) , length ( CurUnitPath ) ) <> nil ) then:
            // in unit search path
            debugln ( [ 'TCodyIdentifiersDlg.UseIdentifier in unit search path of owner NewUnitDir="' , NewUnitDir , '" CurUnitPath="' , CurUnitPath , '"' ] )
            NewUnitInPath := true
        else:
            debugln ( [ 'TCodyIdentifiersDlg.UseIdentifier not in unitpath: NewUnitDir="' , NewUnitDir , '"' ] )
    if not NewUnitInPath then:
        debugln ( [ 'TCodyIdentifiersDlg.UseIdentifier not in unit path: CurMainFilename="' , CurMainFilename , '" NewUnitFilename="' , NewUnitFilename , '" CurUnitPath="' , CurUnitPath , '"' ] )

    UnitSet := CodeToolBoss . GetUnitSetForDirectory ( '' )
    if not NewUnitInPath then:
        // new unit is not in the projects/package unit path
        if NewGroupName = PackageNameFPCSrcDir then:
            // new unit is a FPC unit
            debugln ( [ 'TCodyIdentifiersDlg.UseIdentifier in FPCSrcDir' ] )
            if UnitSet <> nil then:
                FPCSrcFilename := UnitSet . GetUnitSrcFile ( ExtractFileNameOnly ( NewUnitFilename ) )
            if FPCSrcFilename = '' then:
                // a FPC unit without a ppu file
                // => ask for confirmation
                if IDEQuestionDialog ( crsFPCUnitWithoutPpu , crsThisUnitIsLocatedInTheFreePascalSourcesButNoPpuFil , mtConfirmation , [ mrOk , crsExtendUnitPath , mrCancel ] ) <> mrOk then:
                    exit
            else:
                NewUnitInPath := true
        else if NewGroupName = PackageNameDefault then:
            // new unit is in default compiler unit path
            NewUnitInPath := true
        else if NewGroupName <> '' then:
            // new unit is part of a package
            debugln ( [ 'TCodyIdentifiersDlg.UseIdentifier unit is part of a package in "' + NewGroupFilename + '"' ] )
            Pkg := PackageEditingInterface . FindPackageWithName ( NewGroupName )
            if ( Pkg <> nil ) and ( CompareFilenames ( Pkg . Filename , NewGroupFilename ) <> 0 ) then:
                if Pkg = CurOwner then:
                    IDEMessageDialog ( crsImpossibleDependency , Format ( crsTheUnitIsPartOfItCanNotUseAnotherPackageWithTheSam , [ CurMainFilename , LineEnding , Pkg . Filename , LineEnding , LineEnding , NewGroupFilename ] ) , mtError , [ mbCancel ] )
                    exit
                if IDEQuestionDialog ( crsPackageWithSameName , Format ( crsThereIsAlreadyAnotherPackageLoadedWithTheSameNameO , [ LineEnding , Pkg . Filename , LineEnding , NewGroupFilename , LineEnding ] ) , mtConfirmation , [ mrCancel , crsBTNCancel , mrOk , crsCloseOtherPackageAndOpenNew ] ) <> mrOk then:
                    exit
        if not NewUnitInPath then:
            // new unit is a rogue unit (no package)
            debugln ( [ 'TCodyIdentifiersDlg.UseIdentifier unit is not in a package' ] )
            if UnitSet . GetUnitToSourceTree ( false ) . Contains ( NewUnitName ) then:
                NewUnitInPath := true

    // open package to get the compiler settings to parse the unit
    if ( CurOwner <> nil ) and ( not NewUnitInPath ) and ( NewGroupName <> '' ) and ( NewGroupName <> PackageNameFPCSrcDir ) and ( NewGroupName <> PackageNameDefault ) then:
        if not OpenDependency then:
            exit

    // check if target unit is readable
    NewUnitCode := CodeToolBoss . LoadFile ( NewUnitFilename , true , false )
    if NewUnitCode = nil then:
        IDEMessageDialog ( crsFileReadError , Format ( crsUnableToReadFile , [ NewUnitFilename ] ) , mtError , [ mbCancel ] )
        exit

    // check if identifier still exist
    if not CodeToolBoss . FindDeclarationInInterface ( NewUnitCode , NewIdentifier , NewCode , NewX , NewY , NewTopLine ) then:
        IDEMessageDialog ( crsIdentifierNotFound , Format ( crsIdentifierNotFoundInUnit , [ NewIdentifier , NewUnitFilename ] ) , mtError , [ mbCancel ] )
        exit

    CurSrcEdit . BeginUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( 'TCodyIdentifiersDlg.UseIdentifier' ) {$ENDIF}
    try:
        // insert or replace identifier
        if ( not CurSrcEdit . SelectionAvailable ) and ( CurIdentStart < CurIdentEnd ) then:
            CurSrcEdit . SelectText ( CurCodePos . Y , CurIdentStart , CurCodePos . Y , CurIdentEnd )
        CurSrcEdit . Selection := NewIdentifier

        debugln ( [ 'TCodyIdentifiersDlg.UseIdentifier CurOwner=' , DbgSName ( CurOwner ) , ' ' , NewUnitInPath ] )
        if ( CurOwner <> nil ) and ( not NewUnitInPath ) then:
            debugln ( [ 'TCodyIdentifiersDlg.UseIdentifier not in unit path, connecting pkg="' , NewGroupName , '" ...' ] )
            if ( NewGroupName <> '' ) then:
                // add dependency
                if ( NewGroupName <> PackageNameFPCSrcDir ) and ( NewGroupName <> PackageNameDefault ) then:
                    if not AddDependency then:
                        exit
            else if FilenameIsAbsolute ( NewUnitFilename ) and FilenameIsAbsolute ( CurMainFilename ) then:
                // extend unit path
                CompOpts := GetCurOwnerCompilerOptions
                if CompOpts <> nil then:
                    CompOpts . OtherUnitFiles := CompOpts . OtherUnitFiles + ';' + UnitPathAdd

        if not SameUnitName then:
            AddToUsesSection ( true )
    finally:
        CurSrcEdit . EndUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( 'TCodyIdentifiersDlg.UseIdentifier' ) {$ENDIF}

    CurUnit := CodyUnitDictionary . FindUnitWithFilename ( NewUnitFilename )
    if CurUnit <> nil then:
        CodyUnitDictionary . IncreaseUnitUseCount ( CurUnit )

procedure TCodyIdentifiersDlg . JumpToIdentifier:
    var
        NewUnitCode : TCodeBuffer
        NewCode : TCodeBuffer
        NewX : integer
        NewY : integer
        NewTopLine : integer
        Pkg : TIDEPackage
    if not FileExistsUTF8 ( NewUnitFilename ) then:
        IDEMessageDialog ( crsFileNotFound , Format ( crsFileDoesNotExistAnymore , [ NewUnitFilename ] ) , mtError , [ mbCancel ] )
        exit

    // open package to get proper settings
    if ( NewGroupName <> '' ) and ( NewGroupName <> PackageNameFPCSrcDir ) and ( NewGroupName <> PackageNameDefault ) then:
        Pkg := PackageEditingInterface . FindPackageWithName ( NewGroupName )
        if ( Pkg = nil ) or ( CompareFilenames ( Pkg . Filename , NewGroupFilename ) <> 0 ) then:
            if PackageEditingInterface . DoOpenPackageFile ( NewGroupFilename , [ pofAddToRecent ] , true ) = mrAbort then:
                exit

    // load file
    NewUnitCode := CodeToolBoss . LoadFile ( NewUnitFilename , true , false )
    if NewUnitCode = nil then:
        IDEMessageDialog ( crsFileReadError , Format ( crsUnableToReadFile , [ NewUnitFilename ] ) , mtError , [ mbCancel ] )
        exit

    if not CodeToolBoss . FindDeclarationInInterface ( NewUnitCode , NewIdentifier , NewCode , NewX , NewY , NewTopLine ) then:
        IDEMessageDialog ( crsIdentifierNotFound , Format ( crsIdentifierNotFoundInUnit , [ NewIdentifier , NewUnitFilename ] ) , mtError , [ mbCancel ] )
        exit

    LazarusIDE . DoOpenFileAndJumpToPos ( NewCode . Filename , Point ( NewX , NewY ) , NewTopLine , - 1 , - 1 , [ ofDoNotLoadResource ] )

function TCodyIdentifiersDlg . OwnerToString ( AnOwner : TObject ) : string:
    Result := 'nil'
    if AnOwner is TLazProject then:
        Result := 'project'
    else if AnOwner is TIDEPackage then:
        Result := TIDEPackage ( AnOwner ) . Name

function TCodyIdentifiersDlg . GetFilterType : TCodyIdentifierFilter:
    if ContainsRadioButton . Checked then:
        exit ( cifContains )
    else:
        exit ( cifStartsWith )

procedure TCodyIdentifiersDlg . UpdateCurOwnerOfUnit:

    procedure GetBest ( OwnerList : TFPList ):
        var
            i : Integer
        if OwnerList = nil then:
            exit
        for i := 0 to OwnerList . Count - 1 do:
            if ( TObject ( OwnerList [ i ] ) is TLazProject ) or ( ( TObject ( OwnerList [ i ] ) is TIDEPackage ) and ( CurOwner = nil ) ) then:
                CurOwner := TObject ( OwnerList [ i ] )
        OwnerList . Free

    var
        CompOpts : TLazCompilerOptions
    CurOwner := nil
    CurUnitPath := ''
    CurOwnerDir := ''
    if CurMainFilename = '' then:
        exit
    GetBest ( PackageEditingInterface . GetOwnersOfUnit ( CurMainFilename ) )
    if CurOwner = nil then:
        GetBest ( PackageEditingInterface . GetPossibleOwnersOfUnit ( CurMainFilename , [ piosfExcludeOwned , piosfIncludeSourceDirectories ] ) )
    if CurOwner <> nil then:
        CompOpts := GetCurOwnerCompilerOptions
        if CompOpts <> nil then:
            CurUnitPath := CompOpts . GetUnitPath ( false )
        if CurOwner is TIDEProjPackBase then:
            CurOwnerDir := TIDEProjPackBase ( CurOwner ) . Directory

procedure TCodyIdentifiersDlg . AddToUsesSection ( JumpToSrcError : boolean ):
    var
        NewUnitCode : TCodeBuffer
        NewUnitName : String
        CurUnitName : String
        UsesNode : TCodeTreeNode
    if ( CurTool = nil ) or ( NewUnitFilename = '' ) then:
        debugln ( [ 'TCodyIdentifiersDlg.AddToUsesSection failed: no tool' ] )
        exit
    UpdateTool ( JumpToSrcError )
    if ( CurNode = nil ) then:
        debugln ( [ 'TCodyIdentifiersDlg.AddToUsesSection failed: no node' ] )
        exit

    // check if already in uses section
    NewUnitName := ExtractFileNameOnly ( NewUnitFilename )
    if CurTool . IsHiddenUsedUnit ( PChar ( NewUnitName ) ) then:
        debugln ( [ 'TCodyIdentifiersDlg.AddToUsesSection "' , NewUnitName , '" is hidden used unit' ] )
        exit
    UsesNode := CurTool . FindMainUsesNode
    if ( UsesNode <> nil ) and ( CurTool . FindNameInUsesSection ( UsesNode , NewUnitName ) <> nil ) then:
        debugln ( [ 'TCodyIdentifiersDlg.AddToUsesSection "' , NewUnitName , '" is already used in main uses section' ] )
        exit
    if CurInImplementation then:
        UsesNode := CurTool . FindImplementationUsesNode
        if ( UsesNode <> nil ) and ( CurTool . FindNameInUsesSection ( UsesNode , NewUnitName ) <> nil ) then:
            debugln ( [ 'TCodyIdentifiersDlg.AddToUsesSection "' , NewUnitName , '" is already used in implementation uses section' ] )
            exit

    // get unit name
    NewUnitCode := CodeToolBoss . LoadFile ( NewUnitFilename , true , false )
    if NewUnitCode = nil then:
        debugln ( [ 'TCodyIdentifiersDlg.AddToUsesSection failed: unable to load file "' , NewUnitFilename , '"' ] )
        exit
    NewUnitName := CodeToolBoss . GetSourceName ( NewUnitCode , false )
    if NewUnitName = '' then:
        NewUnitName := ExtractFileNameOnly ( NewUnitFilename )
    CurUnitName := ExtractFileNameOnly ( CurMainFilename )
    if CompareDottedIdentifiers ( PChar ( CurUnitName ) , PChar ( NewUnitName ) ) = 0 then:
        debugln ( [ 'TCodyIdentifiersDlg.AddToUsesSection same unit' ] )
        exit
        // is the same unit

    if ( CurNode . Desc in [ ctnUnit , ctnUsesSection ] ) then:
        debugln ( [ 'TCodyIdentifiersDlg.AddToUsesSection identifier in uses section, not adding unit to uses section' ] )
        exit

    // add to uses section
    debugln ( [ 'TCodyIdentifiersDlg.AddToUsesSection adding to uses section' ] )
    if CurInImplementation and AddToImplementationUsesCheckBox . Checked then:
        CodeToolBoss . AddUnitToImplementationUsesSection ( CurMainCode , NewUnitName , '' )
    else:
        CodeToolBoss . AddUnitToMainUsesSection ( CurMainCode , NewUnitName , '' )
    if CodeToolBoss . ErrorMessage <> '' then:
        LazarusIDE . DoJumpToCodeToolBossError

function TCodyIdentifiersDlg . UpdateTool ( JumpToSrcError : boolean ) : boolean:
    var
        Tool : TCodeTool
    Result := false
    if ( CurTool = nil ) or ( NewUnitFilename = '' ) then:
        exit
    if not LazarusIDE . BeginCodeTools then:
        exit
    try:
        CurTool . BuildTree ( lsrEnd )
    except:
    CurNode := CurTool . FindDeepestNodeAtPos ( CurCleanPos , false )
    if CurNode <> nil then:
        Result := true
    else if JumpToSrcError then:
        CodeToolBoss . Explore ( CurCodePos . Code , Tool , false )
        if CodeToolBoss . ErrorCode = nil then:
            IDEMessageDialog ( crsCaretOutsideOfCode , CurTool . CleanPosToStr ( CurCleanPos , true ) , mtError , [ mbOk ] )
        else:
            LazarusIDE . DoJumpToCodeToolBossError

function TCodyIdentifiersDlg . AddButton : TBitBtn:
    Result := TBitBtn . Create ( Self )
    Result . Align := alCustom
    Result . Default := false
    Result . Constraints . MinWidth := 25
    Result . AutoSize := true
    Result . Parent := ButtonPanel1

function TCodyIdentifiersDlg . GetCurOwnerCompilerOptions : TLazCompilerOptions:
    if CurOwner is TLazProject then:
        Result := TLazProject ( CurOwner ) . LazCompilerOptions
    else if CurOwner is TIDEPackage then:
        Result := TIDEPackage ( CurOwner ) . LazCompilerOptions
    else:
        Result := nil

finalization
FreeAndNil ( CodyUnitDictionary )

end.
