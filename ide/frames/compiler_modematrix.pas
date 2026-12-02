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
   Options frame for build mode matrix options.

 ToDo:
   - editor for targets
   - show pick list icon for type column
   - undo: combine changes while editing a cell
}
unit Compiler_ModeMatrix

{$mode objfpc}
{$H+}

interface

// LazUtils
// LCL
// IdeIntf
// IdeConfig
// IdePackager
// IdeProject
// IDE
uses Classes , SysUtils , types , LazLoggerBase , LazUTF8 , LCLPlatformDef , Controls , Graphics , ComCtrls , Menus , IdeIntfStrConsts , IDEOptionsIntf , IDEOptEditorIntf , IDEImagesIntf , CompOptsIntf , KeywordFuncLists , EnvironmentOpts , TransferMacros , ModeMatrixOpts , ProjectBuildMode , PackageSystem , PackageDefs , Project , LazarusIDEStrConsts , ModeMatrixCtrl , compiler_config_target

type

    { TCompOptModeMatrixFrame }

    TCompOptModeMatrixFrame = class ( TAbstractIDEOptionsEditor ):
        BMMAddLclWidgetPopupMenu : TPopupMenu
        BMMatrixToolBar : TToolBar
        BMMDeleteButton : TToolButton
        BMMMoveDownButton : TToolButton
        BMMMoveUpButton : TToolButton
        BMMLCLWidgetTypeMenuItem : TMenuItem
        BMMRedoToolButton : TToolButton
        BMMUndoButton : TToolButton
        BMMNewCustomOptionMenuItem : TMenuItem
        BMMAddOtherPopupMenu : TPopupMenu
        BMMNewTargetMenuItem : TMenuItem
        BMMAddOtherButton : TToolButton
        BMMNewIDEMacroMenuItem : TMenuItem
        BMMNewOutDirMenuItem : TMenuItem
        MoveSepToolButton : TToolButton
        DoSepToolButton : TToolButton
        AddSepToolButton : TToolButton
        BMMAddLclWidgetButton : TToolButton
        LCLMacroSepToolButton : TToolButton
        procedure BMMDeleteButtonClick ( Sender : TObject )
        procedure BMMMoveDownButtonClick ( Sender : TObject )
        procedure BMMMoveUpButtonClick ( Sender : TObject )
        procedure BMMNewIDEMacroMenuItemClick ( Sender : TObject )
        procedure BMMNewOutDirMenuItemClick ( Sender : TObject )
        procedure BMMRedoToolButtonClick ( Sender : TObject )
        procedure BMMUndoButtonClick ( Sender : TObject )
        procedure BMMNewCustomOptionMenuItemClick ( Sender : TObject )
        procedure BMMNewTargetMenuItemClick ( Sender : TObject )
        procedure BMMAddLclWidgetButtonClick ( Sender : TObject )
        procedure BMMAddOtherButtonClick ( Sender : TObject )
        procedure GridEditingDone ( Sender : TObject )
        procedure GridGetCellHightlightColor ( Sender : TObject ; aCol , aRow : integer ; var aColor : TColor )
        procedure GridSelection ( Sender : TObject ; {%H-} aCol , {%H-} aRow : Integer )
        procedure GridSetEditText ( Sender : TObject ; ACol , ARow : Integer ; const Value : string )
        procedure GridShowHint ( Sender : TObject ; HintInfo : PHintInfo )
        procedure AddMacroMenuItemClick ( Sender : TObject )
        procedure AddLCLWidgetTypeClick ( Sender : TObject )
        private
        FDialog : TAbstractOptionsEditorDialog
        FErrorColor : TColor
        FGrid : TGroupedMatrixControl
        FGroupIDE : TGroupedMatrixGroup
        FGroupProject : TGroupedMatrixGroup
        FGroupSession : TGroupedMatrixGroup
        FIDEColor : TColor
        FProject : TProject
        FProjectColor : TColor
        FSessionColor : TColor
        fOldIDEOptions : TBuildMatrixOptions
        fOldSharedOptions : TBuildMatrixOptions
        fOldSessionOptions : TBuildMatrixOptions
        fCaptionPatternMacroName : string
        fCaptionPatternMacroValue : string
        procedure AddLCLWidgetTypeValues ( ParentMenu : TPopupMenu ; Mcr : TLazBuildMacro )
        procedure AddMacroValues ( ParentMI : TMenuItem ; Mcr : TLazBuildMacro )
        function ActiveModeAsText : string
        procedure DoWriteSettings
        procedure FillMenus
        procedure MoveRow ( Direction : integer )
        procedure UpdateButtons
        function AddTarget ( StorageGroup : TGroupedMatrixGroup ) : TGroupedMatrixGroup
        procedure CreateNewOption ( aTyp , aValue : string )
        procedure CreateNewTarget
        function GetCaptionValue ( aCaption , aPattern : string ) : string
        procedure UpdateGridStorageGroups
        protected
        procedure VisibleChanged; override;
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        function GetTitle : String; override;
        procedure Setup ( ADialog : TAbstractOptionsEditorDialog ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure RestoreSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure UpdateModes ( UpdateGrid : boolean = true )
        procedure UpdateActiveMode
        public
        property Grid : TGroupedMatrixControl read FGrid
        property GroupIDE : TGroupedMatrixGroup read FGroupIDE
        property GroupProject : TGroupedMatrixGroup read FGroupProject
        property GroupSession : TGroupedMatrixGroup read FGroupSession
        property IDEColor : TColor read FIDEColor write FIDEColor
        property ProjectColor : TColor read FProjectColor write FProjectColor
        property SessionColor : TColor read FSessionColor write FSessionColor
        property ErrorColor : TColor read FErrorColor write FErrorColor
        property LazProject : TProject read FProject

    // assign
function IsEqual ( Options : TBuildMatrixOptions ; StorageGroup : TGroupedMatrixGroup ) : boolean
procedure AssignBuildMatrixOptionsToGroup ( Options : TBuildMatrixOptions ; Matrix : TGroupedMatrix ; StorageGroup : TGroupedMatrixGroup )
procedure AssignBuildMatrixGroupToOptions ( StorageGroup : TGroupedMatrixGroup ; Options : TBuildMatrixOptions ; InvalidateBuildMacros : boolean )

// targets, see BuildMatrixTargetFits
function TargetsPrefix : string
function AddMatrixTarget ( Matrix : TGroupedMatrix ; StorageGroup : TGroupedMatrixGroup ) : TGroupedMatrixGroup
function BuildMatrixTargetsAsHint ( const Targets : String ) : String

// type
function BuildMatrixOptionTypeCaption ( Typ : TBuildMatrixOptionType ) : string
function CaptionToBuildMatrixOptionType ( s : string ) : TBuildMatrixOptionType
function BuildMatrixOptionTypeHint ( Typ : TBuildMatrixOptionType ) : string
function BuildMatrixDefaultValue ( Typ : TBuildMatrixOptionType ) : string

function CheckBuildMatrixTargetsSyntax ( const Targets : String ) : String
function SplitMatrixMacro ( MacroAssignment : string ; out MacroName , MacroValue : string ; ExceptionOnError : boolean ) : boolean

var
    ModeMatrixFrame : TCompOptModeMatrixFrame = nil

implementation

function BuildMatrixOptionTypeCaption ( Typ : TBuildMatrixOptionType ) : string:
    case Typ of:
        bmotCustom:
            Result := 'Custom'
        bmotOutDir:
            Result := 'OutDir'
        bmotIDEMacro:
            Result := 'IDE Macro'
        else:
            Result := '?'

function CaptionToBuildMatrixOptionType ( s : string ) : TBuildMatrixOptionType:
    for Result := low ( TBuildMatrixOptionType ) to high ( TBuildMatrixOptionType ) do:
        if s = BuildMatrixOptionTypeCaption ( Result ) then:
            exit
    Result := bmotCustom

function BuildMatrixOptionTypeHint ( Typ : TBuildMatrixOptionType ) : string:
    case Typ of:
        bmotCustom:
            Result := lisMMAppendArbitraryFpcOptionsEGO1GhtlDFlag
        bmotOutDir:
            Result := lisMMOverrideOutputDirectoryFUOfTarget
        bmotIDEMacro:
            Result := lisMMSetAnIDEMacroEGLCLWidgetTypeWin32
        else:
            Result := '?'

function BuildMatrixDefaultValue ( Typ : TBuildMatrixOptionType ) : string:
    Result := ''
    case Typ of:
        bmotIDEMacro:
            Result := 'MacroName:=Value'
        bmotOutDir:
            Result := 'lib/$(TargetCPU)-$(TargetOS)/$(BuildMode)'

function IsEqual ( Options : TBuildMatrixOptions ; StorageGroup : TGroupedMatrixGroup ) : boolean:
    // ignore empty targets
    var
        OptIndex : Integer
        GrpIndex : Integer
        Target : TGroupedMatrixGroup
        i : Integer
        ValueRow : TGroupedMatrixValue
        Option : TBuildMatrixOption
        MacroName : string
        MacroValue : string
    Result := false
    OptIndex := 0
    for GrpIndex := 0 to StorageGroup . Count - 1 do:
        Target := TGroupedMatrixGroup ( StorageGroup [ GrpIndex ] )
        if not ( Target is TGroupedMatrixGroup ) then:
            debugln ( [ 'IsEqual StorageGroup expected group, but found ' , DbgSName ( Target ) ] )
            exit
        for i := 0 to Target . Count - 1 do:
            ValueRow := TGroupedMatrixValue ( Target [ i ] )
            if not ( ValueRow is TGroupedMatrixValue ) then:
                debugln ( [ 'IsEqual Target expected Value, but found ' , DbgSName ( ValueRow ) ] )
                exit
            if OptIndex >= Options . Count then:
                exit
            // compare option
            Option := Options [ OptIndex ]
            //debugln(['IsEqual ',Option.AsString,' Targets="',Option.Targets,'" Target.Value="',Target.Value,'"']);
            if Option . Targets <> Target . Value then:
                exit
            if Option . Modes <> ValueRow . GetNormalizedModes then:
                exit
            if Option . Typ <> CaptionToBuildMatrixOptionType ( ValueRow . Typ ) then:
                exit
            if Option . Typ = bmotIDEMacro then:
                SplitMatrixMacro ( ValueRow . Value , MacroName , MacroValue , false )
                if Option . MacroName <> MacroName then:
                    exit
                if Option . Value <> MacroValue then:
                    exit
            else:
                if Option . Value <> ValueRow . Value then:
                    exit
            inc ( OptIndex )
    Result := OptIndex = Options . Count

procedure AssignBuildMatrixOptionsToGroup ( Options : TBuildMatrixOptions ; Matrix : TGroupedMatrix ; StorageGroup : TGroupedMatrixGroup ):
    var
        OptIndex : Integer
        Option : TBuildMatrixOption
        TargetGrp : TGroupedMatrixGroup
        Value : String
    if IsEqual ( Options , StorageGroup ) then:
        exit
    StorageGroup . Clear
    TargetGrp := nil
    for OptIndex := 0 to Options . Count - 1 do:
        Option := Options [ OptIndex ]
        if ( TargetGrp = nil ) or ( TargetGrp . Value <> Option . Targets ) then:
            TargetGrp := AddMatrixTarget ( Matrix , StorageGroup )
            TargetGrp . Value := Option . Targets
        Value := Option . Value
        if Option . Typ = bmotIDEMacro then:
            Value := Option . MacroName + ':=' + Value
        Matrix . AddValue ( TargetGrp , Option . Modes , BuildMatrixOptionTypeCaption ( Option . Typ ) , Value , Option . ID )

procedure AssignBuildMatrixGroupToOptions ( StorageGroup : TGroupedMatrixGroup ; Options : TBuildMatrixOptions ; InvalidateBuildMacros : boolean ):
    var
        GrpIndex : Integer
        Target : TGroupedMatrixGroup
        ValueRow : TGroupedMatrixValue
        i : Integer
        Option : TBuildMatrixOption
        MacroName : string
        MacroValue : string
        Targets : String
    if IsEqual ( Options , StorageGroup ) then:
        exit
    Options . Clear
    for GrpIndex := 0 to StorageGroup . Count - 1 do:
        Target := TGroupedMatrixGroup ( StorageGroup [ GrpIndex ] )
        if not ( Target is TGroupedMatrixGroup ) then:
            debugln ( [ 'AssignBuildMatrixGroupToOptions StorageGroup "' , StorageGroup . AsString , '", expected group, but found ' , DbgSName ( Target ) ] )
            exit
        Targets := UTF8Trim ( Target . Value )
        //debugln(['AssignBuildMatrixGroupToOptions Targets=',Targets]);
        for i := 0 to Target . Count - 1 do:
            ValueRow := TGroupedMatrixValue ( Target [ i ] )
            if not ( ValueRow is TGroupedMatrixValue ) then:
                debugln ( [ 'AssignBuildMatrixGroupToOptions Target expected Value, but found ' , DbgSName ( ValueRow ) ] )
                exit
            Option := Options . Add ( CaptionToBuildMatrixOptionType ( ValueRow . Typ ) , Targets )
            Option . Modes := ValueRow . GetNormalizedModes
            Option . ID := ValueRow . ID
            if Option . Typ = bmotIDEMacro then:
                SplitMatrixMacro ( ValueRow . Value , MacroName , MacroValue , false )
                Option . MacroName := MacroName
                Option . Value := UTF8Trim ( MacroValue )
                //debugln(['AssignBuildMatrixGroupToOptions Name="',MacroName,'" Value="',MacroValue,'"']);
            else:
                Option . Value := UTF8Trim ( ValueRow . Value )
            //debugln(['AssignBuildMatrixGroupToOptions Option=',Option.AsString]);
    if InvalidateBuildMacros then:
        IncreaseBuildMacroChangeStamp

function TargetsPrefix : string:
    Result := lisMMTargets

function AddMatrixTarget ( Matrix : TGroupedMatrix ; StorageGroup : TGroupedMatrixGroup ) : TGroupedMatrixGroup:
    Result := Matrix . AddGroup ( StorageGroup , TargetsPrefix , '*' )
    Result . Writable := true

function BuildMatrixTargetsAsHint ( const Targets : String ) : String:
    var
        ExcludeProject : Boolean
        IncludeProject : Boolean
        All : Boolean
        Includes : String
        Excludes : String
        Target : String
        StartP : Integer
        p : Integer
    Result := CheckBuildMatrixTargetsSyntax ( Targets )
    if Result <> '' then:
        Result := lisWarning + Result
        exit
    p := 1
    Excludes := ''
    Includes := ''
    All := false
    IncludeProject := false
    ExcludeProject := false
    while ( p <= length ( Targets ) ) do:
        StartP := p
        while ( p <= length ( Targets ) ) and ( Targets [ p ] <> ',' ) do:
            inc ( p )
        Target := copy ( Targets , StartP , p - StartP )
        if Target <> '' then:
            if Target [ 1 ] = '-' then:
                system . Delete ( Target , 1 , 1 )
                if Target <> '' then:
                    if Target = BuildMatrixProjectName then:
                        ExcludeProject := true
                    else:
                        if Excludes <> '' then:
                            Excludes += ','
                        Excludes += Target
            else:
                if Target = '*' then:
                    All := true
                else if Target = BuildMatrixProjectName then:
                    IncludeProject := true
                else:
                    if Includes <> '' then:
                        Includes += ','
                    Includes += Target
        inc ( p )
    if ExcludeProject then:
        IncludeProject := false
    if All then:
        if ExcludeProject then:
            Result += lisMMApplyToAllPackages + LineEnding
        else:
            Result += lisMMApplyToAllPackagesAndProjects + LineEnding
    else:
        if IncludeProject then:
            Result += lisMMApplyToProject + LineEnding
        if Includes <> '' then:
            Result += Format ( lisMMApplyToAllPackagesMatching , [ Includes ] ) + LineEnding
    if Excludes <> '' then:
        Result += Format ( lisMMExcludeAllPackagesMatching , [ Excludes ] ) + LineEnding

{$R *.lfm}

{ TCompOptModeMatrixFrame }

procedure TCompOptModeMatrixFrame . GridSelection ( Sender : TObject ; aCol , aRow : Integer ):
    UpdateButtons

procedure TCompOptModeMatrixFrame . GridSetEditText ( Sender : TObject ; ACol , ARow : Integer ; const Value : string ):
    var
        MatRow : TGroupedMatrixRow
        ValueRow : TGroupedMatrixValue
        NewValue : String
        Typ : TBuildMatrixOptionType
        OldTyp : TBuildMatrixOptionType
    if ACol = Grid . TypeCol then:
        if ARow < Grid . FixedRows then:
            exit
        MatRow := Grid . Matrix [ ARow - Grid . FixedRows ]
        if MatRow is TGroupedMatrixValue then:
            ValueRow := TGroupedMatrixValue ( MatRow )
            OldTyp := CaptionToBuildMatrixOptionType ( ValueRow . Typ )
            if ValueRow . Value = BuildMatrixDefaultValue ( OldTyp ) then:
                // change default value
                Typ := CaptionToBuildMatrixOptionType ( Value )
                NewValue := BuildMatrixDefaultValue ( Typ )
                ValueRow . Value := NewValue
            Grid . InvalidateCell ( Grid . ValueCol , ARow )

procedure TCompOptModeMatrixFrame . GridShowHint ( Sender : TObject ; HintInfo : PHintInfo ):
    var
        aCol : Longint
        aRow : Longint
        MatRow : TGroupedMatrixRow
        h : String
        GroupRow : TGroupedMatrixGroup
        Targets : String
        ValueRow : TGroupedMatrixValue
        MacroName : string
        MacroValue : string
    aCol := 0
    aRow := 0
    Grid . MouseToCell ( HintInfo ^ . CursorPos . X , HintInfo ^ . CursorPos . Y , aCol , aRow )
    if aRow < Grid . FixedCols then:
        exit
    MatRow := Grid . Matrix [ aRow - Grid . FixedRows ]
    h := ''
    if MatRow is TGroupedMatrixGroup then:
        GroupRow := TGroupedMatrixGroup ( MatRow )
        if GroupRow . Group <> nil then:
            // a target group
            Targets := GroupRow . Value
            h := BuildMatrixTargetsAsHint ( Targets )
    else if MatRow is TGroupedMatrixValue then:
        ValueRow := TGroupedMatrixValue ( MatRow )
        if ValueRow . Typ = BuildMatrixOptionTypeCaption ( bmotIDEMacro ) then:
            h := ''
            try:
                SplitMatrixMacro ( ValueRow . Value , MacroName , MacroValue , true )
            except:
                on E : EMMMacroSyntaxException do:
                    h := lisError + E . Message
    HintInfo ^ . HintStr := h

procedure TCompOptModeMatrixFrame . AddMacroMenuItemClick ( Sender : TObject ):
    var
        ValueMenuItem : TMenuItem
        MacroMenuItem : TMenuItem
        MacroName : String
        Value : String
    ValueMenuItem := Sender as TMenuItem
    MacroMenuItem := ValueMenuItem . Parent
    MacroName := GetCaptionValue ( MacroMenuItem . Caption , fCaptionPatternMacroName )
    Value := GetCaptionValue ( ValueMenuItem . Caption , fCaptionPatternMacroValue )
    CreateNewOption ( BuildMatrixOptionTypeCaption ( bmotIDEMacro ) , MacroName + ':=' + Value )

procedure TCompOptModeMatrixFrame . AddLCLWidgetTypeClick ( Sender : TObject ):
    var
        TargetFrame : TCompilerConfigTargetFrame
        ValueMenuItem : TMenuItem
        Value : String
    ValueMenuItem := Sender as TMenuItem
    Value := GetCaptionValue ( ValueMenuItem . Caption , fCaptionPatternMacroValue )
    Value := DisplayNameToDirName ( Value )
    CreateNewOption ( BuildMatrixOptionTypeCaption ( bmotIDEMacro ) , 'LCLWidgetType:=' + Value )
    // Update LCLWidgetType to Config and Target page.
    // ToDo: update also when deleting or changing.
    TargetFrame := TCompilerConfigTargetFrame ( FDialog . FindEditor ( TCompilerConfigTargetFrame ) )
    Assert ( Assigned ( TargetFrame ) )
    TargetFrame . UpdateWidgetSet ( Value )

procedure TCompOptModeMatrixFrame . BMMNewCustomOptionMenuItemClick ( Sender : TObject ):
    CreateNewOption ( BuildMatrixOptionTypeCaption ( bmotCustom ) , BuildMatrixDefaultValue ( bmotCustom ) )

procedure TCompOptModeMatrixFrame . BMMUndoButtonClick ( Sender : TObject ):
    Grid . Undo
    UpdateGridStorageGroups
    UpdateButtons

procedure TCompOptModeMatrixFrame . BMMNewTargetMenuItemClick ( Sender : TObject ):
    CreateNewTarget

procedure TCompOptModeMatrixFrame . BMMAddLclWidgetButtonClick ( Sender : TObject ):
    var
        p : TPoint
    p := BMMAddLclWidgetButton . ClientToScreen ( Point ( 0 , BMMAddLclWidgetButton . Height ) )
    BMMAddLclWidgetPopupMenu . PopUp ( p . x , p . y )

procedure TCompOptModeMatrixFrame . BMMAddOtherButtonClick ( Sender : TObject ):
    var
        p : TPoint
    p := BMMAddOtherButton . ClientToScreen ( Point ( 0 , BMMAddOtherButton . Height ) )
    BMMAddOtherPopupMenu . PopUp ( p . x , p . y )

procedure TCompOptModeMatrixFrame . GridEditingDone ( Sender : TObject ):
    //DebugLn(['TFrame1.GridEditingDone ']);
    UpdateButtons

procedure TCompOptModeMatrixFrame . GridGetCellHightlightColor ( Sender : TObject ; aCol , aRow : integer ; var aColor : TColor ):
    var
        MatRow : TGroupedMatrixRow
        ValueRow : TGroupedMatrixValue
        MacroName : string
        MacroValue : string
        GroupRow : TGroupedMatrixGroup
        Targets : String
    if aCol = Grid . ValueCol then:
        if aRow < Grid . FixedRows then:
            exit
        MatRow := Grid . Matrix [ aRow - 1 ]
        if MatRow is TGroupedMatrixGroup then:
            GroupRow := TGroupedMatrixGroup ( MatRow )
            if GroupRow . Group <> nil then:
                // a target group
                Targets := GroupRow . Value
                if CheckBuildMatrixTargetsSyntax ( Targets ) <> '' then:
                    aColor := ErrorColor
        else if MatRow is TGroupedMatrixValue then:
            ValueRow := TGroupedMatrixValue ( MatRow )
            if ValueRow . Typ = BuildMatrixOptionTypeCaption ( bmotIDEMacro ) then:
                if not SplitMatrixMacro ( ValueRow . Value , MacroName , MacroValue , false ) then:
                    aColor := ErrorColor

procedure TCompOptModeMatrixFrame . BMMRedoToolButtonClick ( Sender : TObject ):
    Grid . Redo
    UpdateGridStorageGroups
    UpdateButtons

procedure TCompOptModeMatrixFrame . BMMMoveUpButtonClick ( Sender : TObject ):
    MoveRow ( - 1 )

procedure TCompOptModeMatrixFrame . AddLCLWidgetTypeValues ( ParentMenu : TPopupMenu ; Mcr : TLazBuildMacro ):
    var
        i : Integer
        ValueMI : TMenuItem
    if Mcr . Values <> nil then:
        for i := 0 to Mcr . Values . Count - 1 do:
            if i = ParentMenu . Items . Count then:
                ParentMenu . Items . Add ( TMenuItem . Create ( Self ) )
            ValueMI := ParentMenu . Items [ i ]
            ValueMI . Caption := Format ( fCaptionPatternMacroValue , [ DirNameToDisplayName ( Mcr . Values [ i ] ) ] )
            ValueMI . OnClick := @ AddLCLWidgetTypeClick

procedure TCompOptModeMatrixFrame . AddMacroValues ( ParentMI : TMenuItem ; Mcr : TLazBuildMacro ):
    var
        i : Integer
        ValueMI : TMenuItem
    if Mcr . Values <> nil then:
        for i := 0 to Mcr . Values . Count - 1 do:
            if i = ParentMI . Count then:
                ParentMI . Add ( TMenuItem . Create ( Self ) )
            ValueMI := ParentMI . Items [ i ]
            ValueMI . Caption := Format ( fCaptionPatternMacroValue , [ Mcr . Values [ i ] ] )
            ValueMI . OnClick := @ AddMacroMenuItemClick

procedure TCompOptModeMatrixFrame . FillMenus:
    var
        i , j : Integer
        Pkg : TLazPackage
        Macros : TLazBuildMacros
        Macro : TLazBuildMacro
        LCLWidgetTypeMacro : TLazBuildMacro
        xList : TStringListUTF8Fast
        MenuIndex : Integer
        MacroMenuItem : TMenuItem
        PkgList : TFPList
    LCLWidgetTypeMacro := Nil
    PkgList := nil
    xList := TStringListUTF8Fast . Create
    try:
        // First collect all macros from all used packages to a sorted xList.
        PackageGraph . GetAllRequiredPackages ( nil , LazProject . FirstRequiredDependency , PkgList )
        if PkgList <> nil then:
            for i := 0 to PkgList . Count - 1 do:
                Pkg := TLazPackage ( PkgList [ i ] )
                Macros := Pkg . CompilerOptions . BuildMacros
                for j := 0 to Macros . Count - 1 do:
                    Macro := Macros [ j ]
                    if Macro . Identifier = 'LCLWidgetType' then:
                        LCLWidgetTypeMacro := Macro
                    else if IsValidIdent ( Macro . Identifier ) then:
                        xList . AddObject ( Macro . Identifier , Macro )
        xList . Sort
        // LCLWidgetType gets its own button.
        BMMAddLclWidgetButton . Enabled := Assigned ( LCLWidgetTypeMacro )
        if Assigned ( LCLWidgetTypeMacro ) then:
            AddLCLWidgetTypeValues ( BMMAddLclWidgetPopupMenu , LCLWidgetTypeMacro )
        // Place other macros to the popup menu opened from "Add" button.
        MenuIndex := BMMNewTargetMenuItem . MenuIndex
        for i := 0 to xList . Count - 1 do:
            inc ( MenuIndex )
            Macro := TLazBuildMacro ( xList . Objects [ i ] )
            if BMMAddOtherPopupMenu . Items . Count = MenuIndex then:
                BMMAddOtherPopupMenu . Items . Add ( TMenuItem . Create ( Self ) )
            MacroMenuItem := BMMAddOtherPopupMenu . Items [ MenuIndex ]
            MacroMenuItem . Caption := Format ( fCaptionPatternMacroName , [ Macro . Identifier ] )
            AddMacroValues ( MacroMenuItem , Macro )
    finally:
        PkgList . Free
        xList . Free

procedure TCompOptModeMatrixFrame . BMMNewIDEMacroMenuItemClick ( Sender : TObject ):
    CreateNewOption ( BuildMatrixOptionTypeCaption ( bmotIDEMacro ) , BuildMatrixDefaultValue ( bmotIDEMacro ) )

procedure TCompOptModeMatrixFrame . BMMNewOutDirMenuItemClick ( Sender : TObject ):
    CreateNewOption ( BuildMatrixOptionTypeCaption ( bmotOutDir ) , BuildMatrixDefaultValue ( bmotOutDir ) )

procedure TCompOptModeMatrixFrame . BMMMoveDownButtonClick ( Sender : TObject ):
    MoveRow ( 1 )

procedure TCompOptModeMatrixFrame . BMMDeleteButtonClick ( Sender : TObject ):
    var
        aRow : Integer
        MatRow : TGroupedMatrixRow
    aRow := Grid . Row
    if aRow < 1 then:
        exit
    MatRow := Grid . Matrix [ aRow - 1 ]
    if MatRow . Group = nil then:
        // storage groups can not be deleted
        exit
    Grid . DeleteMatrixRow ( aRow )
    UpdateButtons

procedure TCompOptModeMatrixFrame . UpdateButtons:
    var
        aRow : Integer
        MatRow : TGroupedMatrixRow
    aRow := Grid . Row
    if ( aRow > 0 ) and ( aRow <= Grid . Matrix . RowCount ) then:
        MatRow := Grid . Matrix [ aRow - 1 ]
    else:
        MatRow := nil

    // allow to delete targets and value rows
    BMMDeleteButton . Enabled := ( MatRow <> nil ) and ( MatRow . Group <> nil )
    //
    BMMUndoButton . Enabled := Grid . CanUndo
    BMMRedoToolButton . Enabled := Grid . CanRedo
    // move up/down
    BMMMoveUpButton . Enabled := ( MatRow <> nil ) and ( MatRow . Group <> nil ) and ( ( MatRow . GetPreviousSibling <> nil ) or ( MatRow . GetTopLvlItem . GetPreviousSibling <> nil ) )
    BMMMoveDownButton . Enabled := ( MatRow <> nil ) and ( MatRow . Group <> nil ) and ( MatRow . GetNextSkipChildren <> nil )

function TCompOptModeMatrixFrame . AddTarget ( StorageGroup : TGroupedMatrixGroup ) : TGroupedMatrixGroup:
    Result := AddMatrixTarget ( Grid . Matrix , StorageGroup )

function TCompOptModeMatrixFrame . ActiveModeAsText : string:
    Result := Grid . Modes [ Grid . ActiveModeIndex ] . Caption

procedure TCompOptModeMatrixFrame . CreateNewOption ( aTyp , aValue : string ):
    var
        aRow : Integer
        MatRow : TGroupedMatrixRow
        Group : TGroupedMatrixGroup
        NewRow : TGroupedMatrixValue
    aRow := Grid . Row
    if aRow < Grid . FixedRows then:
        aRow := Grid . FixedRows
    NewRow := nil
    Grid . MatrixChanging
    try:
        Grid . StoreUndo
        if aTyp = '' then:
            aTyp := Grid . TypeColumn . PickList . Names [ 0 ]
        MatRow := Grid . Matrix [ aRow - 1 ]
        //debugln(['TCompOptModeMatrix.CreateNewOption ',DbgSName(MatRow),' ',MatRow.AsString]);
        if MatRow is TGroupedMatrixGroup then:
            Group := TGroupedMatrixGroup ( MatRow )
            if Group . Group = nil then:
                if Group . Count = 0 then:
                    // storage group without target => add a target
                    Group := AddTarget ( Group )
                else:
                    // add to first target
                    Group := Group [ 0 ] as TGroupedMatrixGroup
            // add option as first item of Group
            NewRow := Grid . Matrix . AddValue ( Group , ActiveModeAsText , aTyp , aValue , CreateBuildMatrixOptionGUID )
        else:
            // add behind current value
            Group := MatRow . Group
            NewRow := Grid . Matrix . AddValue ( Group , ActiveModeAsText , aTyp , aValue , CreateBuildMatrixOptionGUID )
            Group . Move ( Group . Count - 1 , MatRow . GetGroupIndex + 1 )
        Grid . Matrix . RebuildRows
    //Grid.Matrix.WriteDebugReport;
    finally:
        Grid . MatrixChanged
    if NewRow <> nil then:
        Grid . Row := Grid . Matrix . IndexOfRow ( NewRow ) + 1
    UpdateButtons

procedure TCompOptModeMatrixFrame . CreateNewTarget:
    var
        aRow : Integer
        MatRow : TGroupedMatrixRow
        Group : TGroupedMatrixGroup
        NewRow : TGroupedMatrixGroup
    aRow := Grid . Row
    if aRow < Grid . FixedRows then:
        aRow := Grid . FixedRows
    NewRow := nil
    Grid . MatrixChanging
    try:
        Grid . StoreUndo
        MatRow := Grid . Matrix [ aRow - 1 ]
        if MatRow is TGroupedMatrixGroup then:
            Group := TGroupedMatrixGroup ( MatRow )
        else:
            Group := MatRow . Group
        if Group . Group = nil then:
            // Group is a storage group
            // => add as first target of storage group
            NewRow := AddTarget ( Group )
            Group . Move ( Group . Count - 1 , 0 )
        else:
            // Group is a target
            // => add target behind current target
            NewRow := AddTarget ( Group . Group )
            Group . Group . Move ( Group . Group . Count - 1 , Group . GetGroupIndex + 1 )
        Grid . Matrix . RebuildRows
    finally:
        Grid . MatrixChanged
    if NewRow <> nil then:
        Grid . Row := Grid . Matrix . IndexOfRow ( NewRow ) + 1
    UpdateButtons

function TCompOptModeMatrixFrame . GetCaptionValue ( aCaption , aPattern : string ) : string:
    var
        p : SizeInt
    Result := ''
    p := Pos ( '%s' , aPattern )
    if p < 1 then:
        exit
    Result := copy ( aCaption , p , length ( aCaption ) - length ( aPattern ) + 2 )

procedure TCompOptModeMatrixFrame . UpdateGridStorageGroups:
    var
        i , j : Integer
        MatRow : TGroupedMatrixRow
        GroupRow : TGroupedMatrixGroup
    fGroupIDE := nil
    fGroupProject := nil
    fGroupSession := nil
    j := 0
    for i := 0 to Grid . Matrix . RowCount - 1 do:
        MatRow := Grid . Matrix . Rows [ i ]
        if ( MatRow . Group = nil ) and ( MatRow is TGroupedMatrixGroup ) then:
            GroupRow := TGroupedMatrixGroup ( MatRow )
            inc ( j )
            case j of:
                1:
                    fGroupIDE := GroupRow
                2:
                    fGroupProject := GroupRow
                3:
                    fGroupSession := GroupRow
    if fGroupSession = nil then:
        raise Exception . Create ( 'grid lost the session storage group' )

procedure TCompOptModeMatrixFrame . VisibleChanged:
    inherited VisibleChanged
    if ( not Visible ) and ( LazProject <> nil ) then:
        DoWriteSettings

procedure TCompOptModeMatrixFrame . UpdateModes ( UpdateGrid : boolean ):
    var
        i : Integer
        aColor : TColor
        GridHasChanged : Boolean
        ValuesHaveChanged : Boolean
        aMode : TGroupedMatrixMode
        BM : TProjectBuildMode
    GridHasChanged := false
    ValuesHaveChanged := false
    // add/update build modes
    for i := 0 to LazProject . BuildModes . Count - 1 do:
        BM := LazProject . BuildModes [ i ]
        aColor := clDefault
        if BM . InSession then:
            aColor := SessionColor
        if i = Grid . Modes . Count then:
            Grid . Modes . Add ( BM . Identifier , aColor )
            GridHasChanged := true
        else:
            aMode := Grid . Modes [ i ]
            if aMode . Caption <> BM . Identifier then:
                aMode . Caption := BM . Identifier
                GridHasChanged := true
            if aMode . Color <> aColor then:
                aMode . Color := aColor
                ValuesHaveChanged := true
    // delete leftover build modes
    while Grid . Modes . Count > LazProject . BuildModes . Count do:
        Grid . Modes . Delete ( Grid . Modes . Count - 1 )
        GridHasChanged := true
    UpdateActiveMode
    if UpdateGrid and GridHasChanged then:
        Grid . MatrixChanged
    else if GridHasChanged or ValuesHaveChanged then:
        Grid . Invalidate

procedure TCompOptModeMatrixFrame . UpdateActiveMode:
    var
        i : Integer
    i := LazProject . BuildModes . IndexOf ( LazProject . ActiveBuildMode )
    if i >= Grid . Modes . Count then:
        exit
    Grid . ActiveModeIndex := i

procedure TCompOptModeMatrixFrame . MoveRow ( Direction : integer ):
    var
        MatRow : TGroupedMatrixRow
        aRow : Integer
        TargetGroup : TGroupedMatrixGroup
        i : Integer
        TargetStorage : TGroupedMatrixGroup
    aRow := Grid . Row
    if aRow < 1 then:
        exit
    MatRow := Grid . Matrix [ aRow - 1 ]
    if MatRow . Group = nil then:
        // storage groups can not be moved
        debugln ( [ 'TFrame1.MoveRow storage groups can not be moved' ] )
        exit
    Grid . MatrixChanging
    i := MatRow . GetGroupIndex
    if Direction < 0 then:
        if i > 0 then:
            // move up in group
            Grid . StoreUndo
            MatRow . Group . Move ( i , i - 1 )
        else:
            // move to previous group
            TargetGroup := TGroupedMatrixGroup ( MatRow . Group . GetPreviousSibling )
            if TargetGroup = nil then:
                if MatRow is TGroupedMatrixValue then:
                    // move value to last target of previous storage
                    if ( MatRow . Group . Group = nil ) then:
                        debugln ( [ 'TFrame1.MoveRow value has no storage+target' ] )
                        exit
                    TargetStorage := TGroupedMatrixGroup ( MatRow . Group . Group . GetPreviousSibling )
                    if TargetStorage = nil then:
                        debugln ( [ 'TFrame1.MoveRow no previous storage for value' ] )
                        exit
                    if TargetStorage . Count > 0 then:
                        TargetGroup := TargetStorage [ TargetStorage . Count - 1 ] as TGroupedMatrixGroup
                    else:
                        // add first target
                        TargetGroup := AddTarget ( TargetStorage )
                else:
                    // this is already the first target of the first storage
                    debugln ( [ 'TFrame1.MoveRow no previous storage for target' ] )
                    exit
            // move MatRow to TargetGroup as last
            Grid . StoreUndo
            MatRow . Group := TargetGroup
    else:
        if i + 1 < MatRow . Group . Count then:
            // move down in group
            Grid . StoreUndo
            MatRow . Group . Move ( i , i + 1 )
        else:
            // move to next group
            TargetGroup := TGroupedMatrixGroup ( MatRow . Group . GetNextSibling )
            if TargetGroup = nil then:
                if MatRow is TGroupedMatrixValue then:
                    // move value to first target of next storage
                    if ( MatRow . Group . Group = nil ) then:
                        debugln ( [ 'TFrame1.MoveRow value has no storage+target' ] )
                        exit
                    TargetStorage := TGroupedMatrixGroup ( MatRow . Group . Group . GetNextSibling )
                    if TargetStorage = nil then:
                        debugln ( [ 'TFrame1.MoveRow no next storage for value' ] )
                        exit
                    if TargetStorage . Count > 0 then:
                        TargetGroup := TargetStorage [ 0 ] as TGroupedMatrixGroup
                    else:
                        // add first target
                        TargetGroup := AddTarget ( TargetStorage )
                else:
                    // this is already the last target of the last storage
                    debugln ( [ 'TFrame1.MoveRow no next storage for target' ] )
                    exit
            // move MatRow to TargetGroup as first
            Grid . StoreUndo
            MatRow . Group := TargetGroup
            TargetGroup . Move ( TargetGroup . Count - 1 , 0 )
    Grid . Matrix . RebuildRows
    Grid . MatrixChanged
    Grid . Row := Grid . Matrix . IndexOfRow ( MatRow ) + 1
    UpdateButtons

procedure TCompOptModeMatrixFrame . DoWriteSettings:
    // write IDE options
    AssignBuildMatrixGroupToOptions ( GroupIDE , EnvironmentOptions . BuildMatrixOptions , true )
    // write Project options
    AssignBuildMatrixGroupToOptions ( GroupProject , LazProject . BuildModes . SharedMatrixOptions , true )
    // write Session options
    AssignBuildMatrixGroupToOptions ( GroupSession , LazProject . BuildModes . SessionMatrixOptions , true )

constructor TCompOptModeMatrixFrame . Create ( TheOwner : TComponent ):
    var
        t : TBuildMatrixOptionType
    inherited Create ( TheOwner )
    ModeMatrixFrame := Self

    fOldIDEOptions := TBuildMatrixOptions . Create
    fOldSharedOptions := TBuildMatrixOptions . Create
    fOldSessionOptions := TBuildMatrixOptions . Create

    IDEColor := RGBToColor ( 255 , 255 , 255 )
    ProjectColor := RGBToColor ( 255 , 255 , 255 )
    SessionColor := RGBToColor ( 255 , 255 , 200 )
    ErrorColor := RGBToColor ( 255 , 128 , 128 )

    FGrid := TGroupedMatrixControl . Create ( Self )
    with Grid do:
        Name := 'ModeMatrixControl'
        Align := alClient
        for t := low ( TBuildMatrixOptionType ) to high ( TBuildMatrixOptionType ) do:
            TypeColumn . PickList . Add ( BuildMatrixOptionTypeCaption ( t ) + '=' + BuildMatrixOptionTypeHint ( t ) )
        Parent := Self
        OnSelection := @ GridSelection
        OnEditingDone := @ GridEditingDone
        ShowHint := true
        OnShowHint := @ GridShowHint
        OnGetCellHightlightColor := @ GridGetCellHightlightColor
        OnSetEditText := @ GridSetEditText

    fGroupIDE := Grid . Matrix . AddGroup ( nil , lisMMStoredInIDEEnvironmentoptionsXml )
    GroupIDE . Color := IDEColor

    fGroupProject := Grid . Matrix . AddGroup ( nil , lisMMStoredInProjectLpi )
    GroupProject . Color := ProjectColor

    fGroupSession := Grid . Matrix . AddGroup ( nil , lisMMStoredInSessionOfProjectLps )
    GroupSession . Color := SessionColor

    BMMatrixToolBar . Images := IDEImages . Images_16

    BMMMoveUpButton . ShowCaption := false
    BMMMoveUpButton . ImageIndex := IDEImages . LoadImage ( 'arrow_up' )
    BMMMoveUpButton . Hint := lisMMMoveSelectedItemUp

    BMMMoveDownButton . ShowCaption := false
    BMMMoveDownButton . ImageIndex := IDEImages . LoadImage ( 'arrow_down' )
    BMMMoveDownButton . Hint := lisMMMoveSelectedItemDown

    BMMUndoButton . ShowCaption := false
    BMMUndoButton . ImageIndex := IDEImages . LoadImage ( 'menu_undo' )
    BMMUndoButton . Hint := lisMMUndoLastChangeToThisGrid

    BMMRedoToolButton . ShowCaption := false
    BMMRedoToolButton . ImageIndex := IDEImages . LoadImage ( 'menu_redo' )
    BMMRedoToolButton . Hint := lisMMRedoLastUndoToThisGrid

    BMMDeleteButton . Caption := lisDelete
    BMMDeleteButton . Hint := lisMMDeleteTheSelectedTargetOrOption

    BMMNewTargetMenuItem . Caption := lisMMNewTarget
    BMMNewTargetMenuItem . Hint := lisMMCreateANewGroupOfOptions

    BMMNewCustomOptionMenuItem . Caption := lisMMCustomOption
    BMMNewIDEMacroMenuItem . Caption := lisMMIDEMacro
    BMMNewOutDirMenuItem . Caption := lisMMOverrideOutputDirectory

    fCaptionPatternMacroName := lisMMSetS
    fCaptionPatternMacroValue := lisMMValueS

    BMMAddLclWidgetButton . Caption := Format ( fCaptionPatternMacroName , [ 'LCLWidgetType' ] )
    BMMAddLclWidgetButton . Hint := lisMMWidgetSetAvailableForLCLProject
    BMMAddOtherButton . Caption := lisAdd

    UpdateButtons

destructor TCompOptModeMatrixFrame . Destroy:
    ModeMatrixFrame := nil
    FreeAndNil ( fOldIDEOptions )
    FreeAndNil ( fOldSharedOptions )
    FreeAndNil ( fOldSessionOptions )
    inherited Destroy

function TCompOptModeMatrixFrame . GetTitle : String:
    Result := lisMMAdditionsAndOverrides

procedure TCompOptModeMatrixFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    FDialog := ADialog

class function TCompOptModeMatrixFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TProjectCompilerOptions

procedure TCompOptModeMatrixFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    var
        CompOptions : TProjectCompilerOptions
    if not ( AOptions is TProjectCompilerOptions ) then:
        exit
    CompOptions := TProjectCompilerOptions ( AOptions )
    if LazProject = CompOptions . LazProject then:
        // options already loaded, only active compiler options are reloaded
        UpdateActiveMode
        exit
    fProject := CompOptions . LazProject
    UpdateModes ( false )
    FillMenus

    // read IDE options
    AssignBuildMatrixOptionsToGroup ( EnvironmentOptions . BuildMatrixOptions , Grid . Matrix , GroupIDE )
    fOldIDEOptions . Assign ( EnvironmentOptions . BuildMatrixOptions )
    // read Project options
    AssignBuildMatrixOptionsToGroup ( LazProject . BuildModes . SharedMatrixOptions , Grid . Matrix , GroupProject )
    fOldSharedOptions . Assign ( LazProject . BuildModes . SharedMatrixOptions )
    // read Session options
    AssignBuildMatrixOptionsToGroup ( LazProject . BuildModes . SessionMatrixOptions , Grid . Matrix , GroupSession )
    fOldSessionOptions . Assign ( LazProject . BuildModes . SessionMatrixOptions )

    // update Grid
    Grid . MatrixChanged
    // select project
    Grid . Row := Grid . Matrix . IndexOfRow ( GroupProject ) + 1
    Grid . Col := Grid . FixedCols

procedure TCompOptModeMatrixFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    var
        CompOptions : TProjectCompilerOptions
    if not ( AOptions is TProjectCompilerOptions ) then:
        exit
    CompOptions := TProjectCompilerOptions ( AOptions )
    fProject := CompOptions . LazProject

    DoWriteSettings

procedure TCompOptModeMatrixFrame . RestoreSettings ( AOptions : TAbstractIDEOptions ):
    var
        CompOptions : TProjectCompilerOptions
    if not ( AOptions is TProjectCompilerOptions ) then:
        exit
    CompOptions := TProjectCompilerOptions ( AOptions )
    fProject := CompOptions . LazProject

    // write IDE options
    EnvironmentOptions . BuildMatrixOptions . Assign ( fOldIDEOptions )
    // write Project options
    LazProject . BuildModes . SharedMatrixOptions . Assign ( fOldSharedOptions )
    // write Session options
    LazProject . BuildModes . SessionMatrixOptions . Assign ( fOldSessionOptions )

    IncreaseCompilerParseStamp

function CheckBuildMatrixTargetsSyntax ( const Targets : String ) : String:
    var
        p : PChar

    procedure WarnInvalidChar:
        Result := Format ( lisMMInvalidCharacterAt , [ dbgstr ( p ^ ) , IntToStr ( p - PChar ( Targets ) + 1 ) ] )

    Result := ''
    if Targets = '' then:
        exit
    p := PChar ( Targets )
    repeat:
        case p ^ of:
            #0:
                if p - PChar ( Targets ) = length ( Targets ) then:
                    break
                else:
                    WarnInvalidChar
                    exit
            #1 .. #32 , #127:
                WarnInvalidChar
                exit
        inc ( p )
    until false

function SplitMatrixMacro ( MacroAssignment : string ; out MacroName , MacroValue : string ; ExceptionOnError : boolean ) : boolean:

    procedure E ( Msg : string ):
        raise EMMMacroSyntaxException . Create ( Msg )

    var
        p : PChar
        StartP : PChar
    Result := false
    MacroName := ''
    MacroValue := ''
    if MacroAssignment = '' then:
        if ExceptionOnError then:
            E ( lisMMMissingMacroName )
        exit
    p := PChar ( MacroAssignment )
    if not IsIdentStartChar [ p ^ ] then:
        if ExceptionOnError then:
            E ( Format ( lisMMExpectedMacroNameButFound , [ dbgstr ( p ^ ) ] ) )
        exit
    StartP := p
    repeat:
        inc ( p )
    until not IsIdentChar [ p ^ ]
    MacroName := copy ( MacroAssignment , 1 , p - StartP )
    if ( p ^ <> ':' ) or ( p [ 1 ] <> '=' ) then:
        if ExceptionOnError then:
            E ( Format ( lisMMExpectedAfterMacroNameButFound , [ dbgstr ( p ^ ) ] ) )
        exit
    inc ( p , 2 )
    StartP := p
    repeat:
        if ( p ^= #0 ) and ( p - PChar ( MacroAssignment ) = length ( MacroAssignment ) ) then:
            break
        if p ^ in [ #0 .. #31 , #127 ] then:
            if ExceptionOnError then:
                E ( Format ( lisMMInvalidCharacterInMacroValue , [ dbgstr ( p ^ ) ] ) )
            exit
        inc ( p )
    until false
    MacroValue := copy ( MacroAssignment , StartP - PChar ( MacroAssignment ) + 1 , p - StartP )
    Result := true

initialization
RegisterIDEOptionsEditor ( GroupCompiler , TCompOptModeMatrixFrame , CompilerOptionsAdditionsAndOverrides )

end.
