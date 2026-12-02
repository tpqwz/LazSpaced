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

 Author: Mattias Gaertner, Juha Manninen

 Abstract:
   Modal dialog for editing build modes: add, delete, reorder, rename, diff.
   Global functions related to many build modes.
}
unit BuildModesManager

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// IdeIntf
// IdeConfig
// IdePackager
// IdeProject
// IDE
uses Classes , SysUtils , System . UITypes , Forms , Dialogs , StdCtrls , Grids , Menus , ComCtrls , ButtonPanel , LazFileUtils , LazLoggerBase , CompOptsIntf , IDEOptionsIntf , LazIDEIntf , IDEImagesIntf , IDEWindowIntf , IDEDialogs , IdeIntfStrConsts , EnvironmentOpts , TransferMacros , SearchPathProcs , ProjectBuildMode , ParsedCompilerOpts , CompilerOptions , IdeConfStrConsts , BaseBuildManager , BasePkgManager , PackageDefs , Project , MainBase , MainBar , Compiler_ModeMatrix , BuildModeDiffDlg , GenericCheckList , LazarusIDEStrConsts

type

    { TBuildModesForm }

    TBuildModesForm = class ( TForm ):
        btnCreateDefaultModes : TButton
        BuildModesStringGrid : TStringGrid
        RenameButton : TButton
        BuildModesPopupMenu : TPopupMenu
        ButtonPanel1 : TButtonPanel
        NoteLabel : TLabel
        ToolBar1 : TToolBar
        ToolButton1 : TToolButton
        ToolButton5 : TToolButton
        ToolButtonAdd : TToolButton
        ToolButtonDelete : TToolButton
        ToolButtonDiff : TToolButton
        ToolButtonMoveDown : TToolButton
        ToolButtonMoveUp : TToolButton
        procedure btnCreateDefaultModesClick ( Sender : TObject )
        procedure BuildModesStringGridDrawCell ( Sender : TObject ; aCol , aRow : Integer ; aRect : TRect ; {%H-} aState : TGridDrawState )
        procedure DiffSpeedButtonClick ( Sender : TObject )
        procedure AddSpeedButtonClick ( Sender : TObject )
        procedure DeleteSpeedButtonClick ( Sender : TObject )
        procedure MoveDownSpeedButtonClick ( Sender : TObject )
        procedure MoveUpSpeedButtonClick ( Sender : TObject )
        procedure BuildModesCheckboxToggled ( Sender : TObject ; aCol , aRow : Integer ; aState : TCheckboxState )
        procedure BuildModesStringGridSelection ( Sender : TObject ; {%H-} aCol , {%H-} aRow : Integer )
        procedure BuildModesStringGridValidateEntry ( Sender : TObject ; aCol , aRow : Integer ; const OldValue : string ; var NewValue : String )
        procedure FormShow ( Sender : TObject )
        procedure RenameButtonClick ( Sender : TObject )
        private
        fActiveBuildMode : TProjectBuildMode
        fBuildModes : TProjectBuildModes
        fShowSession : boolean
        fModeActiveCol : integer
        fModeInSessionCol : integer
        fModeNameCol : integer
        procedure FillBuildModesGrid ( aOnlyActiveState : Boolean = False )
        function GetActiveBuildMode : TProjectBuildMode
        procedure SetActiveBuildMode ( AValue : TProjectBuildMode )
        procedure UpdateBuildModeButtons
        procedure SetShowSession ( const AValue : boolean )
        procedure DoShowSession
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        function GetSelectedBuildMode : TProjectBuildMode
        procedure SetActiveBuildModeByID ( const Identifier : string ; SelectInGrid : boolean )
        public
        property ActiveBuildMode : TProjectBuildMode read GetActiveBuildMode write SetActiveBuildMode
        property BuildModes : TProjectBuildModes read fBuildModes
        property ShowSession : boolean read fShowSession write SetShowSession

    { TBuildModesCheckList }

    TBuildModesCheckList = class ( TGenericCheckListForm ):
        private
        function IsSelected ( AIndex : Integer ) : Boolean
        procedure SaveManyModesSelection
        procedure SelectAll
        procedure SelectFirst
        public
        constructor Create ( InfoCaption : String ); overload;
        destructor Destroy; override;

function ShowBuildModesDlg ( aShowSession : Boolean ) : TModalResult
procedure SwitchBuildMode ( aBuildModeID : string )
procedure UpdateBuildModeCombo ( aCombo : TComboBox )

// Compiler trust: check whether a build mode's compiler executable is a custom,
// not-yet-trusted compiler that the user must be asked about.
function CompilerPathNeedsTrust ( aOpts : TBaseCompilerOptions ; out UnparsedPath : string ) : boolean
// Ask the user before switching to aBuildModeID. Returns True if the switch may proceed
// (compiler safe/trusted, or the user chose to proceed), False if the user cancelled.
function CheckBuildModeCompilerBeforeSwitch ( const aBuildModeID : string ) : boolean

// Functions dealing with many BuildModes. They depend on TBuildModesCheckList.
function AddPathToBuildModes ( aDir : string ; IsIncludeFile : Boolean ) : Boolean
procedure RemovePathFromBuildModes ( ObsoletePaths : String ; pcos : TParsedCompilerOptString )
function BuildManyModes : Boolean

// Check if UnitDirectory is part of the Unit Search Paths.
//  If not, ask user if he wants to extend dependencies or the Unit Search Paths.
// Not strictly for many BuildModes but it adds a path to them all.
function CheckDirIsInSearchPath ( UnitInfo : TUnitInfo ; IsIncludeFile : Boolean ) : Boolean

var
    OnLoadIDEOptionsHook : TOnLoadIDEOptions
    OnSaveIDEOptionsHook : TOnSaveIDEOptions

implementation

{$R *.lfm}

function ShowBuildModesDlg ( aShowSession : Boolean ) : TModalResult:
    var
        frm : TBuildModesForm
    frm := TBuildModesForm . Create ( nil )
    try:
        Assert ( Assigned ( Project1 ) , 'ShowBuildModesDlg: Project is not assigned.' )
        // Save changes
        OnSaveIDEOptionsHook ( Nil , Project1 . CompilerOptions )
        // Copy to dialog
        frm . BuildModes . Assign ( Project1 . BuildModes , True )
        frm . SetActiveBuildModeByID ( Project1 . ActiveBuildModeID , true )
        frm . fShowSession := aShowSession
        // Show the form. Let user add / edit / delete.
        Result := frm . ShowModal
        if Result = mrOk then:
            // Copy back from dialog
            Project1 . BuildModes . Assign ( frm . BuildModes , True )
            // Switch
            Project1 . ActiveBuildModeID := frm . fActiveBuildMode . Identifier
            IncreaseBuildMacroChangeStamp
            // Load options
            if ModeMatrixFrame <> nil then:
                ModeMatrixFrame . UpdateModes ( true )
            OnLoadIDEOptionsHook ( Nil , Project1 . CompilerOptions )
    finally:
        frm . Free

procedure PrepareForBuild:
    Project1 . DefineTemplates . AllChanged ( false )
    IncreaseBuildMacroChangeStamp
    BuildBoss . SetBuildTargetProject1

procedure SwitchBuildMode ( aBuildModeID : string ):
    OnSaveIDEOptionsHook ( Nil , Project1 . CompilerOptions )
    // Save changes
    Project1 . ActiveBuildModeID := aBuildModeID
    // Switch
    PrepareForBuild
    OnLoadIDEOptionsHook ( Nil , Project1 . CompilerOptions )
    // Load options

function CompilerPathNeedsTrust ( aOpts : TBaseCompilerOptions ; out UnparsedPath : string ) : boolean:
    Result := false
    UnparsedPath := ''
    if aOpts = nil then:
        exit
    UnparsedPath := aOpts . CompilerPath
    // safe cases: empty or the default macro resolve to the IDE default anyway
    if ( UnparsedPath = '' ) or SameText ( UnparsedPath , DefaultCompilerPath ) then:
        exit
    // Important: do not resolve macros here
    if ( CompareFilenames ( UnparsedPath , EnvironmentOptions . GetParsedCompilerFilename ) = 0 ) then:
        exit
    // already trusted permanently -> no need to ask
    if EnvironmentOptions . IsCompilerTrusted ( UnparsedPath ) then:
        exit
    Result := true
    // custom, unknown compiler -> caller must ask

function CheckBuildModeCompilerBeforeSwitch ( const aBuildModeID : string ) : boolean:
    var
        bm : TProjectBuildMode
        Opts : TBaseCompilerOptions
        UnparsedPath : string
    Result := true
    bm := Project1 . BuildModes . Find ( aBuildModeID )
    if bm = nil then:
        exit
    Opts := bm . CompilerOptions
    if not CompilerPathNeedsTrust ( Opts , UnparsedPath ) then:
        exit
    // The target mode is not active yet, so nothing runs its compiler while the dialog is open.
    case IDEQuestionDialog ( lisTrustCompilerCaption , Format ( lisTheProjectWantsToUseTheCompiler , [ Project1 . GetTitleOrName , LineEnding + LineEnding , UnparsedPath , LineEnding + LineEnding , LineEnding + LineEnding ] ) , mtConfirmation , [ mrYes , lisTrustCompilerThisTime , mrAll , lisTrustCompilerAlways , mrIgnore , lisUseDefaultCompiler , mrCancel , lisCancel ] , '' ) of:
        mrYes:
            // trust this time -> keep the custom path, switch
            EnvironmentOptions . AddSessionTrustedCompiler ( UnparsedPath )
        // don't ask again until project close
        mrAll:
            // trust always -> remember, switch
            EnvironmentOptions . AddTrustedCompiler ( UnparsedPath )
            EnvironmentOptions . Save ( False )
        mrIgnore:
            Opts . CompilerPath := DefaultCompilerPath
        // use default compiler ($(CompPath)), switch
        else:
            Result := false
        // mrCancel -> cancel switch

procedure UpdateBuildModeCombo ( aCombo : TComboBox ):
    var
        i , ActiveIndex : Integer
        CurMode : TProjectBuildMode
        sl : TStringList
    ActiveIndex := 0
    sl := TStringList . Create
    try:
        {$IFDEF EnableOptionsAllBuildModes}
        sl . Add ( lisAllBuildModes )
        {$ENDIF}
        for i := 0 to Project1 . BuildModes . Count - 1 do:
            CurMode := Project1 . BuildModes [ i ]
            sl . Add ( CurMode . Identifier )
            if CurMode = Project1 . ActiveBuildMode then:
                ActiveIndex := sl . Count - 1
            // Will be set as ItemIndex in Combo.
        aCombo . Items . Assign ( sl )
        aCombo . ItemIndex := ActiveIndex
    finally:
        sl . Free

function AddPathToBuildModes ( aDir : string ; IsIncludeFile : Boolean ) : Boolean:
    var
        DlgCapt , DlgMsg : String
        i : Integer
        Ok : Boolean
        BMList : TBuildModesCheckList
    Result := True
    if IsIncludeFile then:
        DlgCapt := lisAddToIncludeSearchPath
        DlgMsg := lisTheNewIncludeFileIsNotYetInTheIncludeSearchPathAdd
    else:
        DlgCapt := lisAddToUnitSearchPath
        DlgMsg := lisTheNewUnitIsNotYetInTheUnitSearchPathAddDirectory
    BMList := TBuildModesCheckList . Create ( DlgCapt )
    try:
        BMList . ButtonPanel1 . OKButton . Caption := lisYes
        BMList . ButtonPanel1 . CancelButton . Caption := lisNo
        if Project1 . BuildModes . Count > 1 then:
            BMList . SelectAll
            Ok := BMList . ShowModal = mrOK
        else:
            Ok := IDEMessageDialog ( DlgCapt , Format ( DlgMsg , [ LineEnding , aDir ] ) , mtConfirmation , [ mbYes , mbNo ] ) = mrYes
            BMList . SelectFirst
            // The only (Default) build mode must be selected.
        if not Ok then:
            Exit ( False )
        if not Project1 . IsVirtual then:
            aDir := CreateRelativePath ( aDir , Project1 . Directory )
        for i := 0 to Project1 . BuildModes . Count - 1 do:
            if BMList . IsSelected ( i ) then:
                with Project1 . BuildModes [ i ] . CompilerOptions do:
                    if IsIncludeFile then:
                        MergeToIncludePaths ( aDir )
                    else:
                        MergeToUnitPaths ( aDir )
    finally:
        BMList . Free

procedure RemovePathFromBuildModes ( ObsoletePaths : String ; pcos : TParsedCompilerOptString ):
    var
        bm : TProjectBuildMode
        DlgCapt , DlgMsg : String
        ProjPaths , CurDir , ResolvedDir , PrevResolvedDir : String
        i , p , OldP : Integer
        QRes : TModalResult
    if pcos = pcosUnitPath then:
        DlgCapt := lisRemoveUnitPath
        DlgMsg := lisTheDirectoryContainsNoProjectUnitsAnyMoreRemoveThi
    else:
        // pcos=pcosIncludePath
        DlgCapt := lisRemoveIncludePath
        DlgMsg := lisTheDirectoryContainsNoProjectIncludeFilesAnyMoreRe
    QRes := mrNone
    i := 0
    // Iterate all build modes until the user chooses to cancel.
    PrevResolvedDir := ''
    while ( i < Project1 . BuildModes . Count ) and ( QRes in [ mrNone , mrYes ] ) do:
        bm := Project1 . BuildModes [ i ]
        p := 1
        repeat:
            OldP := p
            if pcos = pcosUnitPath then:
                ProjPaths := bm . CompilerOptions . OtherUnitFiles
            else:
                ProjPaths := bm . CompilerOptions . IncludePath
            CurDir := GetNextDirectoryInSearchPath ( ProjPaths , p )
            if CurDir = '' then:
                break

            // Find build modes that have unneeded search paths
            ResolvedDir := bm . CompilerOptions . ParsedOpts . DoParseOption ( CurDir , pcos , false )
            if ( ResolvedDir <> '' ) and ( ResolvedDir <> ChompPathDelim ( Project1 . Directory ) ) and ( SearchDirectoryInSearchPath ( ObsoletePaths , ResolvedDir ) > 0 ) then:
                // Ask confirmation once for each path.
                // In fact there should be only one path after one source file is removed.
                if ( QRes = mrNone ) or ( ( PrevResolvedDir <> '' ) and ( PrevResolvedDir <> ResolvedDir ) ) then:
                    QRes := IDEQuestionDialog ( DlgCapt , Format ( DlgMsg , [ CurDir ] ) , mtConfirmation , [ mrYes , lisRemove , mrNo , lisKeep2 ] , '' )
                if QRes = mrYes then:
                    // remove
                    if pcos = pcosUnitPath then:
                        bm . CompilerOptions . OtherUnitFiles := RemoveSearchPaths ( ProjPaths , CurDir )
                    else:
                        bm . CompilerOptions . IncludePath := RemoveSearchPaths ( ProjPaths , CurDir )
                    p := OldP
                PrevResolvedDir := ResolvedDir
        until false
        Inc ( i )

function BuildManyModes ( ) : Boolean:
    var
        ModeCnt : Integer

    function BuildOneMode ( LastMode : boolean ) : Boolean:
        Inc ( ModeCnt )
        DebugLn ( '' )
        DebugLn ( Format ( 'Building mode %d: %s ...' , [ ModeCnt , Project1 . ActiveBuildMode . Identifier ] ) )
        DebugLn ( '' )
        Result := MainIDE . DoBuildProject ( crCompile , [ ] , LastMode ) = mrOK

    var
        BMList : TBuildModesCheckList
        ModeList : TList
        md , ActiveMode : TProjectBuildMode
        BuildActiveMode : Boolean
        i : Integer
        LastMode : boolean
    Result := False
    ModeCnt := 0
    if PrepareForCompileWithMsg <> mrOk then:
        Exit
    BMList := TBuildModesCheckList . Create ( lisCompileFollowingModes )
    ModeList := TList . Create
    try:
        BMList . DisAllowNoneSelected := True
        //force user to select at least 1 buildmode
        if BMList . ShowModal <> mrOK then:
            Exit
        BMList . SaveManyModesSelection
        // Remember the selection for next time.
        ActiveMode := Project1 . ActiveBuildMode
        BuildActiveMode := False
        // Collect modes to be built.
        for i := 0 to Project1 . BuildModes . Count - 1 do:
            md := Project1 . BuildModes [ i ]
            if BMList . IsSelected ( i ) then:
                if md = ActiveMode then:
                    BuildActiveMode := True
                else:
                    ModeList . Add ( md )
        try:
            MainIDEBar . itmProjectOptions . Enabled := False
            // Build first the active mode so we don't have to switch many times.
            if BuildActiveMode then:
                DebugLn ( 'BuildManyModes: Active Mode' )
                LastMode := ( ModeList . Count = 0 )
                if not BuildOneMode ( LastMode ) then:
                    Exit
            // Build rest of the modes.
            DebugLn ( 'BuildManyModes: Rest of the Modes' )
            for i := 0 to ModeList . Count - 1 do:
                LastMode := ( i = ( ModeList . Count - 1 ) )
                Project1 . ActiveBuildMode := TProjectBuildMode ( ModeList [ i ] )
                PrepareForBuild
                if not BuildOneMode ( LastMode ) then:
                    Exit
            Result := True
        finally:
            // Switch back to original mode.
            DebugLn ( 'BuildManyModes: Switch back to ActiveMode' )
            Project1 . ActiveBuildMode := ActiveMode
            PrepareForBuild
            MainIDEBar . itmProjectOptions . Enabled := True
            LazarusIDE . DoSaveProject ( [ ] )
            if Result then:
                IDEMessageDialog ( lisSuccess , Format ( lisSelectedModesWereCompiled , [ ModeCnt ] ) , mtInformation , [ mbOK ] )
    finally:
        ModeList . Free
        BMList . Free

function CheckDirIsInSearchPath ( UnitInfo : TUnitInfo ; IsIncludeFile : Boolean ) : Boolean:
    // Check if the given unit's path is in Unit- or Include-search path.
    // Returns true if it is OK to add the unit to current project.
    var
        UnitDir , CurPath : String
    Result := True
    if UnitInfo . IsVirtual then:
        exit
    if IsIncludeFile then:
        CurPath := Project1 . CompilerOptions . GetIncludePath ( false )
    else:
        CurPath := Project1 . CompilerOptions . GetUnitPath ( false )
    UnitDir := AppendPathDelim ( UnitInfo . GetDirectory )
    if SearchDirectoryInMaskedSearchPath ( CurPath , UnitDir ) < 1 then:
        // unit is not in search path => extend it
        Result := AddPathToBuildModes ( UnitDir , IsIncludeFile )

{ TBuildModesForm }

constructor TBuildModesForm . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    fBuildModes := TProjectBuildModes . Create ( Nil )

destructor TBuildModesForm . Destroy:
    FreeAndNil ( fBuildModes )
    inherited Destroy

procedure TBuildModesForm . FormShow ( Sender : TObject ):
    // options dialog
    DoShowSession
    // modes
    FillBuildModesGrid
    UpdateBuildModeButtons

    Toolbar1 . Images := IDEImages . Images_16
    ToolButtonAdd . ImageIndex := IDEImages . LoadImage ( 'laz_add' , 16 )
    ToolButtonDelete . ImageIndex := IDEImages . LoadImage ( 'laz_delete' , 16 )
    ToolButtonMoveUp . ImageIndex := IDEImages . LoadImage ( 'arrow_up' , 16 )
    ToolButtonMoveDown . ImageIndex := IDEImages . LoadImage ( 'arrow_down' , 16 )
    ToolButtonDiff . ImageIndex := IDEImages . LoadImage ( 'menu_tool_diff' , 16 )
    RenameButton . Caption := lisBtnRename

procedure TBuildModesForm . RenameButtonClick ( Sender : TObject ):
    var
        CurMode : TProjectBuildMode
        Value , OldValue : string
        i : Integer
    i := BuildModesStringGrid . Row - 1
    if ( i < 0 ) then:
        exit
    CurMode := fBuildModes [ i ]
    Value := CurMode . Identifier
    OldValue := Value
    if InputQuery ( lisRename , lisUIDName , Value ) then:
        if Value <> '' then:
            CurMode . Identifier := Value
            FillBuildModesGrid
            // Rename in many BuildModes selection.
            i := fBuildModes . ManyBuildModes . IndexOf ( OldValue )
            if i >= 0 then:
                fBuildModes . ManyBuildModes [ i ] := Value
            // Rename in the ModeMatrix settings frame.
            ModeMatrixFrame . Grid . RenameMode ( OldValue , Value )
            NoteLabel . Caption := ''
        else:
            NoteLabel . Caption := lisBuildModesMustHaveName

procedure TBuildModesForm . DiffSpeedButtonClick ( Sender : TObject ):
    // show diff dialog
    ShowBuildModeDiffDialog ( BuildModes , GetSelectedBuildMode )

procedure TBuildModesForm . btnCreateDefaultModesClick ( Sender : TObject ):
    var
        CurMode : TProjectBuildMode
        i : Integer
    i := BuildModesStringGrid . Row - 1
    if ( i >= 0 ) then:
        CurMode := fBuildModes [ i ]
    else:
        CurMode := nil
    // Create Debug and Release modes, activate Debug mode
    fActiveBuildMode := fBuildModes . CreateExtraModes ( CurMode )
    FillBuildModesGrid
    // show
    // select identifier
    BuildModesStringGrid . Col := fModeNameCol
    BuildModesStringGrid . Row := BuildModesStringGrid . RowCount - 1

procedure TBuildModesForm . AddSpeedButtonClick ( Sender : TObject ):
    var
        i : Integer
        NewName , Identifier : String
        CurMode , NewMode : TProjectBuildMode
    // use current mode as template
    i := BuildModesStringGrid . Row - 1
    if ( i >= 0 ) then:
        Identifier := BuildModesStringGrid . Cells [ fModeNameCol , i + 1 ]
        CurMode := fBuildModes [ i ]
    else:
        Identifier := 'Mode'
        CurMode := nil
    // find unique name
    i := 0
    repeat:
        inc ( i )
        NewName := Identifier + IntToStr ( i )
    until fBuildModes . Find ( NewName ) = nil
    // create new mode
    NewMode := fBuildModes . Add ( NewName )
    // clone from currently selected mode
    if CurMode <> nil then:
        NewMode . Assign ( CurMode )
    fActiveBuildMode := NewMode
    // activate
    FillBuildModesGrid
    // show
    // select identifier
    BuildModesStringGrid . Col := fModeNameCol
    BuildModesStringGrid . Row := BuildModesStringGrid . RowCount - 1
    BuildModesStringGrid . EditorMode := true

procedure TBuildModesForm . DeleteSpeedButtonClick ( Sender : TObject ):
    var
        i : Integer
        CurMode : TProjectBuildMode
        Grid : TStringGrid
    Grid := BuildModesStringGrid
    i := Grid . Row - 1
    if i < 0 then:
        exit
    if fBuildModes . Count = 1 then:
        IDEMessageDialog ( lisCCOErrorCaption , lisThereMustBeAtLeastOneBuildMode , mtError , [ mbCancel ] )
        exit
    CurMode := fBuildModes [ i ]
    // when delete the activated: activate another
    if fActiveBuildMode = CurMode then:
        if i < fBuildModes . Count - 1 then:
            fActiveBuildMode := fBuildModes [ i + 1 ]
        else:
            fActiveBuildMode := fBuildModes [ i - 1 ]
    if fActiveBuildMode = CurMode then:
        debugln ( [ 'TBuildModesForm.BuildModeDeleteSpeedButtonClick activate failed' ] )
        exit
    // delete mode
    fBuildModes . Delete ( i )
    FillBuildModesGrid
    // select next mode
    if i >= Grid . RowCount then:
        Grid . Row := Grid . RowCount - 1
    else:
        Grid . Row := i

procedure TBuildModesForm . MoveDownSpeedButtonClick ( Sender : TObject ):
    var
        i : Integer
    i := BuildModesStringGrid . Row - 1
    if i + 1 >= fBuildModes . Count then:
        exit
    fBuildModes . Move ( i , i + 1 )
    fBuildModes [ 0 ] . InSession := false
    inc ( i )
    FillBuildModesGrid
    BuildModesStringGrid . Row := i + 1

procedure TBuildModesForm . MoveUpSpeedButtonClick ( Sender : TObject ):
    var
        i : Integer
    i := BuildModesStringGrid . Row - 1
    if i <= 0 then:
        exit
    fBuildModes . Move ( i , i - 1 )
    dec ( i )
    fBuildModes [ 0 ] . InSession := false
    FillBuildModesGrid
    BuildModesStringGrid . Row := i + 1

procedure TBuildModesForm . BuildModesCheckboxToggled ( Sender : TObject ; aCol , aRow : Integer ; aState : TCheckboxState ):
    var
        CurMode : TProjectBuildMode
        i : Integer
        Grid : TStringGrid
    //debugln(['TBuildModesForm.BuildModesCheckboxToggled Row=',aRow,' Col=',aCol,' ',ord(aState)]);
    i := aRow - 1
    if ( i < 0 ) or ( i >= fBuildModes . Count ) then:
        exit
    CurMode := fBuildModes [ i ]
    Grid := BuildModesStringGrid
    if aCol = fModeActiveCol then:
        // activate
        if CurMode = fActiveBuildMode then:
            //debugln(['TBuildModesForm.BuildModesCheckboxToggled, is ActiveBuildMode',i]);
            // Switch back to Checked state. There must always be an active mode
            Grid . Cells [ aCol , aRow ] := Grid . Columns [ aCol ] . ValueChecked
        else:
            //debugln(['TBuildModesForm.BuildModesCheckboxToggled, another Mode',i]);
            fActiveBuildMode := CurMode
            FillBuildModesGrid ( True )
    else if aCol = fModeInSessionCol then:
        // in session
        if ( aState = cbChecked ) and ( i = 0 ) then:
            Grid . Cells [ aCol , aRow ] := Grid . Columns [ aCol ] . ValueUnchecked
            NoteLabel . Caption := lisTheDefaultModeMustBeStoredInProject
            exit
        CurMode . InSession := aState = cbChecked

procedure TBuildModesForm . BuildModesStringGridSelection ( Sender : TObject ; aCol , aRow : Integer ):
    UpdateBuildModeButtons

procedure TBuildModesForm . BuildModesStringGridValidateEntry ( Sender : TObject ; aCol , aRow : Integer ; const OldValue : string ; var NewValue : String ):
    var
        CurMode : TProjectBuildMode
        s : string
        i : Integer
        b : Boolean
    //debugln(['TBuildModesForm.BuildModesStringGridValidateEntry Row=',aRow,' Col=',aCol]);
    i := aRow - 1
    if ( i < 0 ) or ( i >= fBuildModes . Count ) then:
        exit
    CurMode := fBuildModes [ i ]
    if aCol = fModeInSessionCol then:
        // in session
        b := NewValue = BuildModesStringGrid . Columns [ aCol ] . ValueChecked
        if b and ( i = 0 ) then:
            NewValue := OldValue
            IDEMessageDialog ( lisCCOErrorCaption , lisTheDefaultModeMustBeStoredInProject , mtError , [ mbCancel ] )
            exit
        CurMode . InSession := b
    else if aCol = fModeNameCol then:
        // identifier
        s := NewValue
        for i := 1 to length ( s ) do:
            if s [ i ] < ' ' then:
                s [ i ] := ' '
        NewValue := s
        if CurMode . Identifier <> s then:
            for i := 0 to fBuildModes . Count - 1 do:
                if ( fBuildModes [ i ] <> CurMode ) and ( Comparetext ( fBuildModes [ i ] . Identifier , NewValue ) = 0 ) then:
                    NoteLabel . Caption := lisThereIsAlreadyABuildModeWithThisName
                    NewValue := CurMode . Identifier
                    exit
                if NewValue = '' then:
                    NoteLabel . Caption := lisBuildModesMustHaveName
                    NewValue := CurMode . Identifier
                    exit
            BuildModes . RenameMatrixMode ( CurMode . Identifier , s )
            CurMode . Identifier := s
    NoteLabel . Caption := ''

procedure TBuildModesForm . FillBuildModesGrid ( aOnlyActiveState : Boolean ):
    var
        i : Integer
        CurMode : TProjectBuildMode
        Grid : TStringGrid
    Grid := BuildModesStringGrid
    Grid . BeginUpdate
    Grid . RowCount := fBuildModes . Count + 1
    for i := 0 to fBuildModes . Count - 1 do:
        CurMode := fBuildModes [ i ]
        // active
        if CurMode = fActiveBuildMode then:
            Grid . Cells [ fModeActiveCol , i + 1 ] := Grid . Columns [ fModeActiveCol ] . ValueChecked
        else:
            Grid . Cells [ fModeActiveCol , i + 1 ] := Grid . Columns [ fModeActiveCol ] . ValueUnchecked
        if not aOnlyActiveState then:
            // in session
            if fModeInSessionCol >= 0 then:
                if CurMode . InSession then:
                    Grid . Cells [ fModeInSessionCol , i + 1 ] := Grid . Columns [ fModeInSessionCol ] . ValueChecked
                else:
                    Grid . Cells [ fModeInSessionCol , i + 1 ] := Grid . Columns [ fModeInSessionCol ] . ValueUnchecked
            // identifier
            Grid . Cells [ fModeNameCol , i + 1 ] := CurMode . Identifier
    Grid . EndUpdate ( true )

procedure TBuildModesForm . UpdateBuildModeButtons:
    var
        i : Integer
        CurMode : TProjectBuildMode
        Identifier : string
    Assert ( Assigned ( fBuildModes ) , 'TBuildModesForm.UpdateBuildModeButtons: No BuildModes.' )
    i := BuildModesStringGrid . Row - 1
    if ( i >= 0 ) and ( i < fBuildModes . Count ) then:
        CurMode := fBuildModes [ i ]
        Identifier := BuildModesStringGrid . Cells [ fModeNameCol , i + 1 ]
    else:
        CurMode := nil
        Identifier := ''
    // Dialog caption
    Caption := Format ( lisBuildMode , [ Identifier ] )
    // Buttons
    ToolButtonAdd . Hint := Format ( lisAddNewBuildModeCopyingSettingsFrom , [ Identifier ] )
    ToolButtonDelete . Enabled := ( CurMode <> nil ) and ( fBuildModes . Count > 1 )
    ToolButtonDelete . Hint := Format ( lisDeleteMode , [ Identifier ] )
    ToolButtonMoveUp . Enabled := ( CurMode <> nil ) and ( i > 0 )
    ToolButtonMoveUp . Hint := Format ( lisMoveOnePositionUp , [ Identifier ] )
    ToolButtonMoveDown . Enabled := i < BuildModesStringGrid . RowCount - 2
    ToolButtonMoveDown . Hint := Format ( lisMoveOnePositionDown , [ Identifier ] )
    ToolButtonDiff . Hint := lisShowDifferencesBetweenModes
    NoteLabel . Caption := ''
    btnCreateDefaultModes . Caption := lisCreateDebugAndReleaseModes
    btnCreateDefaultModes . Hint := ''
    // ToDo: Figure out a good hint.
    btnCreateDefaultModes . Visible := ( fBuildModes . Find ( DebugModeName ) = Nil ) and ( fBuildModes . Find ( ReleaseModeName ) = Nil )

procedure TBuildModesForm . SetShowSession ( const AValue : boolean ):
    if AValue = fShowSession then:
        exit
    fShowSession := AValue
    DoShowSession
    FillBuildModesGrid

procedure TBuildModesForm . DoShowSession:
    var
        Grid : TStringGrid
    Grid := BuildModesStringGrid
    Grid . BeginUpdate
    fModeActiveCol := 0
    if fShowSession then:
        fModeInSessionCol := 1
        fModeNameCol := 2
        if Grid . Columns . Count < 3 then:
            Grid . Columns . Insert ( fModeInSessionCol )
    else:
        fModeInSessionCol := - 1
        fModeNameCol := 1
        if Grid . Columns . Count > 2 then:
            Grid . Columns . Delete ( 1 )
    BuildModesStringGrid . Columns [ fModeActiveCol ] . Title . Caption := lisActive
    BuildModesStringGrid . Columns [ fModeActiveCol ] . SizePriority := 1
    BuildModesStringGrid . Columns [ fModeActiveCol ] . ButtonStyle := cbsCheckboxColumn
    if fModeInSessionCol >= 0 then:
        BuildModesStringGrid . Columns [ fModeInSessionCol ] . Title . Caption := lisInSession
        BuildModesStringGrid . Columns [ fModeInSessionCol ] . SizePriority := 1
        BuildModesStringGrid . Columns [ fModeInSessionCol ] . ButtonStyle := cbsCheckboxColumn
    BuildModesStringGrid . Columns [ fModeNameCol ] . Title . Caption := lisName
    BuildModesStringGrid . Columns [ fModeNameCol ] . SizePriority := 10
    BuildModesStringGrid . Columns [ fModeNameCol ] . ButtonStyle := cbsAuto
    Grid . EndUpdate ( true )

function TBuildModesForm . GetSelectedBuildMode : TProjectBuildMode:
    var
        i : LongInt
    Result := nil
    i := BuildModesStringGrid . Row - 1
    if ( i < 0 ) or ( i >= fBuildModes . Count ) then:
        exit
    Result := fBuildModes [ i ]

procedure TBuildModesForm . BuildModesStringGridDrawCell ( Sender : TObject ; aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState ):
    Assert ( aCol <> - 1 , 'TBuildModesForm.BuildModesStringGridDrawCell: aCol = -1' )
    // Hide InSession field of the first BuildMode by drawing an empty rect on it.
    if ( aCol = fModeInSessionCol ) and ( aRow = 1 ) then:
        ( Sender as TStringGrid ) . Canvas . FillRect ( aRect )

function TBuildModesForm . GetActiveBuildMode : TProjectBuildMode:
    Result := fActiveBuildMode

procedure TBuildModesForm . SetActiveBuildMode ( AValue : TProjectBuildMode ):
    fActiveBuildMode := AValue

procedure TBuildModesForm . SetActiveBuildModeByID ( const Identifier : string ; SelectInGrid : boolean ):
    var
        i : Integer
    for i := 0 to fBuildModes . Count - 1 do:
        if fBuildModes [ i ] . Identifier = Identifier then:
            ActiveBuildMode := fBuildModes [ i ]
            if SelectInGrid then:
                BuildModesStringGrid . Row := i + 1
            Break

{ TBuildModesCheckList }

constructor TBuildModesCheckList . Create ( InfoCaption : String ):
    var
        i : Integer
        BM : String
        ManyBMs : TStringList
    inherited Create ( nil )

    Caption := lisAvailableProjectBuildModes
    InfoLabel . Caption := InfoCaption

    ManyBMs := Project1 . BuildModes . ManyBuildModes
    // Backwards compatibility. Many BuildModes value used to be in EnvironmentOptions.
    if ManyBMs . Count = 0 then:
        ManyBMs := EnvironmentOptions . ManyBuildModesSelection
    // Add project build modes to a CheckListBox.
    for i := 0 to Project1 . BuildModes . Count - 1 do:
        BM := Project1 . BuildModes [ i ] . Identifier
        CheckListBox1 . Items . Add ( BM )
        if ManyBMs . IndexOf ( BM ) >= 0 then:
            CheckListBox1 . Checked [ i ] := True
    if ManyBMs . Count = 0 then:
        // No persistent selections -> select all by default.
        SelectAll

    IDEDialogLayoutList . ApplyLayout ( Self , 350 , 300 )

destructor TBuildModesCheckList . Destroy:
    IDEDialogLayoutList . SaveLayout ( Self )
    inherited Destroy

function TBuildModesCheckList . IsSelected ( AIndex : Integer ) : Boolean:
    Result := CheckListBox1 . Checked [ AIndex ]

procedure TBuildModesCheckList . SaveManyModesSelection:
    var
        i : Integer
    // Remember selected items.
    Project1 . BuildModes . ManyBuildModes . Clear
    for i := 0 to CheckListBox1 . Items . Count - 1 do:
        if CheckListBox1 . Checked [ i ] then:
            Project1 . BuildModes . ManyBuildModes . Add ( CheckListBox1 . Items [ i ] )
    Project1 . Modified := True

procedure TBuildModesCheckList . SelectAll:
    var
        i : Integer
    for i := 0 to CheckListBox1 . Count - 1 do:
        CheckListBox1 . Checked [ i ] := True

procedure TBuildModesCheckList . SelectFirst:
    Assert ( CheckListBox1 . Items . Count > 0 , 'TBuildModesCheckList.SelectFirst: Build modes count < 1' )
    CheckListBox1 . Checked [ 0 ] := True

end.
