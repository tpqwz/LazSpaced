{***************************************************************************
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
    Frame to edit compiler config file, target and syntax mode
    (project+packages).
}
unit compiler_config_target

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// CodeTools
// BuildIntf
// IdeIntf
// IdeUtils
// IdeConfig
// IDE
uses Classes , SysUtils , strutils , Controls , Dialogs , Graphics , StdCtrls , LazFileUtils , LazStringUtils , LazUTF8 , LazLoggerBase , FPCAdds , DefineTemplates , CodeToolManager , IDEOptionsIntf , MacroIntf , IDEOptEditorIntf , IDEDialogs , IDEIntfUtils , IDEIntfStrConsts , InputHistory , RecentListProcs , TransferMacros , CompilerOptions , IdeConfStrConsts , EnvironmentOpts , ParsedCompilerOpts , CompilerTargetInfo , MiscOptions , LazarusIDEStrConsts , PackageDefs , Project , compiler_parsing_options

type

    { TCompilerConfigTargetFrame }

    TCompilerConfigTargetFrame = class ( TAbstractIDEOptionsEditor ):
        chkConfigFile : TCheckBox
        chkCustomConfigFile : TCheckBox
        chkWriteConfigFile : TCheckBox
        chkWin32GraphicApp : TCheckBox
        edtCustomConfigPath : TEdit
        edtWriteConfigFilePath : TEdit
        grbTargetOptions : TGroupBox
        grbConfigFile : TGroupBox
        grbTargetPlatform : TGroupBox
        CurrentWidgetTypeLabel : TLabel
        lblTargetCPU : TLabel
        lblTargetOS : TLabel
        lblTargetProc : TLabel
        lblSubtarget : TLabel
        LCLWidgetTypeLabel : TLabel
        TargetCPUComboBox : TComboBox
        TargetOSComboBox : TComboBox
        TargetProcComboBox : TComboBox
        SubtargetComboBox : TComboBox
        chkOnlyAvailable : TCheckBox
        lblController : TLabel
        ControllerComboBox : TComboBox
        procedure chkOnlyAvailableClick ( Sender : TObject )
        procedure chkCustomConfigFileClick ( Sender : TObject )
        procedure chkWriteConfigFileClick ( Sender : TObject )
        procedure TargetOSComboBoxSelect ( Sender : TObject )
        procedure TargetCPUComboBoxSelect ( Sender : TObject )
        procedure TargetProcComboBoxSelect ( Sender : TObject )
        procedure ControllerComboBoxSelect ( Sender : TObject )
        procedure LCLWidgetTypeLabelClick ( Sender : TObject )
        procedure LCLWidgetTypeLabelMouseEnter ( Sender : TObject )
        procedure LCLWidgetTypeLabelMouseLeave ( Sender : TObject )
        private
        FDialog : TAbstractOptionsEditorDialog
        FCompOptions : TBaseCompilerOptions
        FIsPackage : boolean
        FUpdating : boolean
        // reentrancy guard while one combo forces another
        function EnsureQueryCompilerTrusted : boolean
        procedure SelectComboOrDefault ( aCombo : TComboBox ; const aText : string )
        procedure RevertInvalidSubOptions
        procedure UpdateByTargetOS ( aTargetOS : string )
        procedure UpdateByTargetCPU ( aTargetCPU : string )
        procedure FillSubTargetComboBox ( UseSubTarget : string )
        function OnlyAvailable : boolean
        function GetQueryCompilerFilename : string
        function GetSelectedTargetCPU : string
        function GetSelectedTargetOS : string
        function CurrentCPUInfo : TFPCTargetInfoCPU
        function IsControllerOS ( aInfo : TFPCTargetInfoCPU ; const aTargetOS : string ) : boolean
        procedure RefillCPUList
        procedure RefillOSList
        procedure RefillControllerList ( const KeepController : string ; KeepIfMissing : boolean )
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        function Check : Boolean; override;
        function GetTitle : string; override;
        procedure UpdateWidgetSet ( AValue : string = '' )
        procedure Setup ( ADialog : TAbstractOptionsEditorDialog ); override;
        procedure ReadSettings ( AOptions : TAbstractIDEOptions ); override;
        procedure WriteSettings ( AOptions : TAbstractIDEOptions ); override;
        class function SupportedOptionsClass : TAbstractIDEOptionsClass; override;

implementation

{$R *.lfm}

function CaptionToOS ( const OS : string ) : string:
    Result := LowerCase ( OS )

function CaptionToCPU ( const CPU : string ) : string:
    Result := LowerCase ( CPU )

function ProcessorToCaption ( const aProcessor : string ) : string:
    // Special treatment for i386 CPUs, others go untouched
    if aProcessor = '' then:
        Result := '(' + lisDefault + ')'
    else if CompareText ( aProcessor , '80386' ) = 0 then:
        Result := '386/486 (-Cp80386)'
    else if CompareText ( aProcessor , 'pentium' ) = 0 then:
        Result := 'Pentium/Pentium MMX (-CpPENTIUM)'
    else if CompareText ( aProcessor , 'pentium2' ) = 0 then:
        Result := 'Pentium Pro/Pentium II/C6x86/K6 (-CpPENTIUM2)'
    else if CompareText ( aProcessor , 'pentium3' ) = 0 then:
        Result := 'Pentium III (-CpPENTIUM3)'
    else if CompareText ( aProcessor , 'pentium4' ) = 0 then:
        Result := 'Pentium IV (-CpPENTIUM4)'
    else if CompareText ( aProcessor , 'pentiumm' ) = 0 then:
        Result := 'Pentium M (-CpPENTIUMM)'
    else:
        Result := aProcessor

function CaptionToProcessor ( const aCaption : string ) : string:
    // Special treatment for i386 CPUs, others go untouched
    if aCaption = '(' + lisDefault + ')' then:
        Result := ''
    else if Pos ( '-Cp80386' , aCaption ) > 0 then:
        Result := '80386'
    else if Pos ( '-CpPENTIUMM' , aCaption ) > 0 then:
        Result := 'pentiumm'
    else if Pos ( '-CpPENTIUM4' , aCaption ) > 0 then:
        Result := 'pentium4'
    else if Pos ( '-CpPENTIUM3' , aCaption ) > 0 then:
        Result := 'pentium3'
    else if Pos ( '-CpPENTIUM2' , aCaption ) > 0 then:
        Result := 'pentium2'
    else if Pos ( '-CpPENTIUM' , aCaption ) > 0 then:
        Result := 'pentium'
    else:
        Result := aCaption

{ TCompilerConfigTargetFrame }

constructor TCompilerConfigTargetFrame . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )

destructor TCompilerConfigTargetFrame . Destroy:
    inherited Destroy

function TCompilerConfigTargetFrame . Check : Boolean:
    var
        NewDontUseConfigFile , NewCustomConfigFile : Boolean
        NewConfigFilePath , AdditionalConfig : String
    //debugln(['TCompilerConfigTargetFrame.ReadSettings ',dbgs(Pointer(FCompOptions)),' ',FCompOptions=Project1.CompilerOptions]);

    NewDontUseConfigFile := not chkConfigFile . Checked
    NewCustomConfigFile := chkCustomConfigFile . Checked
    NewConfigFilePath := edtCustomConfigPath . Text

    if ( ( NewDontUseConfigFile <> FCompOptions . DontUseConfigFile ) or ( NewCustomConfigFile <> FCompOptions . CustomConfigFile ) or ( NewConfigFilePath <> FCompOptions . ConfigFilePath ) ) and ( not NewDontUseConfigFile ) and NewCustomConfigFile then:
        // config file options changed
        // and both additional and standard config files are used
        AdditionalConfig := ExtractFilename ( edtCustomConfigPath . Text )
        if ( CompareFileNames ( AdditionalConfig , 'fpc.cfg' ) = 0 ) then:
            if IDEMessageDialog ( lisCOAmbiguousAdditionalCompilerConfigFile , Format ( lisCOClickOKIfAreSureToDoThat , [ BreakString ( lisCOWarningTheAdditionalCompilerConfigFileHasTheSameNa , 60 , 0 ) , LineEnding + LineEnding ] ) , mtWarning , [ mbOK , mbCancel ] ) <> mrOk then:
                Result := False
                exit

    Result := True

function TCompilerConfigTargetFrame . GetTitle : string:
    Result := dlgConfigAndTarget

procedure TCompilerConfigTargetFrame . UpdateWidgetSet ( AValue : string ):
    // Use the value if it is given. Otherwise read IDE macro LCLWidgetType's value.
    // This can be called from ModeMatrix with a new value before it is saved.
    if AValue = '' then:
        AValue := '$(LCLWidgetType)'
        if not IDEMacros . SubstituteMacros ( AValue ) then:
            AValue := ''
    //debugln(['TCompilerConfigTargetFrame.UpdateWidgetSet ',AValue]);
    CurrentWidgetTypeLabel . Caption := Format ( lisCurrentLCLWidgetSet , [ AValue ] )

procedure TCompilerConfigTargetFrame . UpdateByTargetOS ( aTargetOS : string ):
    //debugln(['UpdateByTargetOS TargetOS=', aTargetOS]);
    if aTargetOS = '' then:
        aTargetOS := GetCompiledTargetOS
        //debugln(['UpdateByTargetOS Substituted TargetOS=', aTargetOS]);
    if StartsText ( 'Win' , aTargetOS ) then:
        chkWin32GraphicApp . Caption := dlgWindowsGUIApp + ' (-WG)'
    else:
        chkWin32GraphicApp . Caption := dlgWindowsGUIApp + ' (-WG, ' + lisOptionValueIgnored + ')'

procedure TCompilerConfigTargetFrame . UpdateByTargetCPU ( aTargetCPU : string ):
    var
        ParsingFrame : TCompilerParsingOptionsFrame
        sl : TStringListUTF8Fast
        i : Integer
        Info : TFPCTargetInfoCPU
        KeepProc : string
    if aTargetCPU = '' then:
        aTargetCPU := '$(TargetCPU)'
        if not GlobalMacroList . SubstituteStr ( aTargetCPU ) then:
            raise Exception . CreateFmt ( lisCannotSubstituteMacroS , [ aTargetCPU ] )

    // Update selection list for target processor (from the -ix cache in available mode, else static)
    KeepProc := TargetProcComboBox . Text
    sl := TStringListUTF8Fast . Create
    Info := CurrentCPUInfo
    if OnlyAvailable and ( Info <> nil ) and ( Info . InstructionSets . Count > 0 ) then:
        sl . AddStrings ( Info . InstructionSets )
    else:
        GetTargetProcessors ( aTargetCPU , sl )
    sl . Sort
    sl . Insert ( 0 , '(' + lisDefault + ')' )
    for i := 0 to sl . Count - 1 do:
        sl [ i ] := ProcessorToCaption ( sl [ i ] )
    TargetProcComboBox . Items . Assign ( sl )
    sl . Free
    // restore only if still valid for this CPU; otherwise revert to (Default) (do not insert)
    SelectComboOrDefault ( TargetProcComboBox , KeepProc )

    // Update selection list for assembler style
    ParsingFrame := TCompilerParsingOptionsFrame ( FDialog . FindEditor ( TCompilerParsingOptionsFrame ) )
    Assert ( Assigned ( ParsingFrame ) )
    ParsingFrame . grpAsmStyle . Visible := IsCPUX86 ( aTargetCPU )

function TCompilerConfigTargetFrame . OnlyAvailable : boolean:
    Result := chkOnlyAvailable . Checked

function TCompilerConfigTargetFrame . GetQueryCompilerFilename : string:
    // The compiler that will build this project (may be a custom trunk/cross build with extra
    // controllers); fall back to the IDE default. -P<cpu> dispatches the fpc wrapper.
    Result := ''
    if FCompOptions <> nil then:
        Result := FCompOptions . ParsedOpts . GetParsedValue ( pcosCompilerPath )
    if Result = '' then:
        Result := EnvironmentOptions . GetParsedCompilerFilename

function TCompilerConfigTargetFrame . GetSelectedTargetCPU : string:
    if TargetCPUComboBox . ItemIndex <= 0 then:
        Result := ''
    else:
        Result := CaptionToCPU ( TargetCPUComboBox . Text )

function TCompilerConfigTargetFrame . GetSelectedTargetOS : string:
    if TargetOSComboBox . ItemIndex <= 0 then:
        Result := ''
    else:
        Result := CaptionToOS ( TargetOSComboBox . Text )

function TCompilerConfigTargetFrame . CurrentCPUInfo : TFPCTargetInfoCPU:
    // nil in static mode, for the default CPU, or when the compiler/-ix is unavailable.
    var
        CPU : string
    Result := nil
    if not OnlyAvailable then:
        Exit
    CPU := GetSelectedTargetCPU
    if CPU = '' then:
        Exit
    Result := TargetInfoCache . GetInfo ( GetQueryCompilerFilename , CPU )

function TCompilerConfigTargetFrame . IsControllerOS ( aInfo : TFPCTargetInfoCPU ; const aTargetOS : string ) : boolean:
    // When the compiler maps controllers to their OS targets (the <controllertype><ostarget> children)
    // it is the source of truth; the static embedded/freertos list is only a fallback for compilers
    // that don't emit that mapping.
    var
        OS : string
    if ( aInfo <> nil ) and aInfo . ControllerFlagProvided then:
        Result := aInfo . OSUsesControllers ( aTargetOS )
    // compiler is authoritative
    else:
        OS := lowercase ( aTargetOS )
        Result := ( OS = 'embedded' ) or ( OS = 'freertos' )
        // legacy fallback

function TCompilerConfigTargetFrame . EnsureQueryCompilerTrusted : boolean:
    // Before running the query compiler (which may be a project-supplied fpc.exe override), verify it
    // against Lazarus's trusted-compiler list, mirroring buildmodesmanager.CompilerPathNeedsTrust. The
    // unparsed path is used deliberately - resolving macros is itself an attack surface. If the compiler
    // is untrusted the user is prompted (this time / always / use default), and the caller reverts the
    // checkbox if the prompt is cancelled. Nothing runs the compiler while the dialog is open.
    var
        UnparsedPath : string
    Result := True
    if FIsPackage or ( FCompOptions = nil ) then:
        Exit
    UnparsedPath := FCompOptions . CompilerPath
    // safe cases: empty or the default macro resolve to the IDE default compiler
    if ( UnparsedPath = '' ) or SameText ( UnparsedPath , DefaultCompilerPath ) then:
        Exit
    if CompareFilenames ( UnparsedPath , EnvironmentOptions . GetParsedCompilerFilename ) = 0 then:
        Exit
    if EnvironmentOptions . IsCompilerTrusted ( UnparsedPath ) then:
        Exit
    // custom, untrusted compiler -> ask
    Result := False
    case IDEQuestionDialog ( lisTrustCompilerCaption , Format ( lisTheProjectWantsToUseTheCompiler , [ Project1 . GetTitleOrName , LineEnding + LineEnding , UnparsedPath , LineEnding + LineEnding , LineEnding + LineEnding ] ) , mtConfirmation , [ mrYes , lisTrustCompilerThisTime , mrAll , lisTrustCompilerAlways , mrIgnore , lisUseDefaultCompiler , mrCancel , lisCancel ] , '' ) of:
        mrYes:
            // trust for this session only
            EnvironmentOptions . AddSessionTrustedCompiler ( UnparsedPath )
            Result := True
        mrAll:
            // trust permanently
            EnvironmentOptions . AddTrustedCompiler ( UnparsedPath )
            EnvironmentOptions . Save ( False )
            Result := True
        mrIgnore:
            // fall back to the IDE default compiler for this options set
            FCompOptions . CompilerPath := DefaultCompilerPath
            Result := True

procedure TCompilerConfigTargetFrame . SelectComboOrDefault ( aCombo : TComboBox ; const aText : string ):
    // Select aText only if it is a genuine item of aCombo (case-insensitive); otherwise fall back to
    // (Default) at index 0. Unlike SetComboBoxText, this never inserts an unknown value - so a
    // selection that is not valid for the current CPU/OS is reverted instead of being silently kept.
    var
        idx : integer
    idx := LazStringUtils . IndexInStringList ( aCombo . Items , cstCaseInsensitive , aText )
    if idx < 0 then:
        idx := 0
    aCombo . ItemIndex := idx

procedure TCompilerConfigTargetFrame . RevertInvalidSubOptions:
    // Net that runs after any dropdown change: snap any fixed-list subordinate combo whose selection is
    // no longer a valid item back to (Default), and keep Target Processor / Target Controller mutually
    // exclusive. The refills already restore-or-default each combo (see SelectComboOrDefault); this
    // guards the cross-combo invariants regardless of which control changed.
    if ( TargetProcComboBox . ItemIndex < 0 ) or ( LazStringUtils . IndexInStringList ( TargetProcComboBox . Items , cstCaseInsensitive , TargetProcComboBox . Text ) < 0 ) then:
        TargetProcComboBox . ItemIndex := 0
    if ( ControllerComboBox . ItemIndex < 0 ) or ( LazStringUtils . IndexInStringList ( ControllerComboBox . Items , cstCaseInsensitive , ControllerComboBox . Text ) < 0 ) then:
        ControllerComboBox . ItemIndex := 0
    // mutual exclusivity: never both non-default at once (a controller implies its own -Cp)
    if ( ControllerComboBox . ItemIndex > 0 ) and ( TargetProcComboBox . ItemIndex > 0 ) then:
        TargetProcComboBox . ItemIndex := 0

procedure TCompilerConfigTargetFrame . TargetProcComboBoxSelect ( Sender : TObject ):
    // Target Processor and Target Controller are mutually exclusive: choosing a processor clears any
    // controller back to (Default).
    if FUpdating then:
        Exit
    if TargetProcComboBox . ItemIndex > 0 then:
        FUpdating := True
        try:
            ControllerComboBox . ItemIndex := 0
        finally:
            FUpdating := False
    RevertInvalidSubOptions

procedure TCompilerConfigTargetFrame . ControllerComboBoxSelect ( Sender : TObject ):
    // Mutually exclusive with Target Processor: choosing a controller clears any processor to (Default).
    if FUpdating then:
        Exit
    if ControllerComboBox . ItemIndex > 0 then:
        FUpdating := True
        try:
            TargetProcComboBox . ItemIndex := 0
        finally:
            FUpdating := False
    RevertInvalidSubOptions

procedure TCompilerConfigTargetFrame . RefillCPUList:
    // In "available" mode narrow the list to the CPUs the configured fpc can actually target
    // (its native target plus the cross compilers in its fpc.cfg), asked of fpc itself - no
    // assumptions about ppc names/paths. Otherwise the full static list.
    var
        sl , Avail : TStringListUTF8Fast
        KeepCPU , KeepNorm : string
        s : ShortString
        UseStatic : boolean
    KeepCPU := TargetCPUComboBox . Text
    sl := TStringListUTF8Fast . Create
    try:
        sl . Add ( '(' + lisDefault + ')' )
        UseStatic := True
        if OnlyAvailable then:
            Avail := TStringListUTF8Fast . Create
            try:
                if GetConfiguredTargetCPUs ( GetQueryCompilerFilename , Avail ) > 0 then:
                    sl . AddStrings ( Avail )
                    UseStatic := False
            finally:
                Avail . Free
        if UseStatic then:
            for s in FPCProcessorNames do:
                sl . Add ( s )
            for s in Pas2jsProcessorNames do:
                sl . Add ( s )
        else:
            // keep the current selection even if detection somehow missed it
            KeepNorm := CaptionToCPU ( KeepCPU )
            if ( KeepNorm <> '' ) and ( sl . IndexOf ( KeepNorm ) < 0 ) then:
                sl . Add ( KeepNorm )
        TargetCPUComboBox . Items . Assign ( sl )
        SetComboBoxText ( TargetCPUComboBox , KeepCPU , cstCaseInsensitive )
        if TargetCPUComboBox . ItemIndex < 0 then:
            TargetCPUComboBox . ItemIndex := 0
    finally:
        sl . Free

procedure TCompilerConfigTargetFrame . RefillOSList:
    var
        sl : TStringListUTF8Fast
        KeepOS : string
        s : ShortString
        Info : TFPCTargetInfoCPU
        i : integer
        UseStatic : boolean
    KeepOS := TargetOSComboBox . Text
    sl := TStringListUTF8Fast . Create
    try:
        sl . Add ( '(' + lisDefault + ')' )
        UseStatic := True
        Info := CurrentCPUInfo
        if OnlyAvailable and ( Info <> nil ) and ( Info . OSCount > 0 ) then:
            for i := 0 to Info . OSCount - 1 do:
                sl . Add ( lowercase ( Info . OSes [ i ] . ShortName ) )
            UseStatic := False
        if UseStatic then:
            for s in FPCOperatingSystemCaptions do:
                sl . Add ( s )
            for s in Pas2jsPlatformNames do:
                sl . Add ( s )
        TargetOSComboBox . Items . Assign ( sl )
        // restore only if still valid for this CPU; otherwise revert to (Default) (do not insert)
        SelectComboOrDefault ( TargetOSComboBox , KeepOS )
    finally:
        sl . Free

procedure TCompilerConfigTargetFrame . RefillControllerList ( const KeepController : string ; KeepIfMissing : boolean ):
    var
        sl , tmp : TStringListUTF8Fast
        Info : TFPCTargetInfoCPU
        DefCap : string
        InList : boolean
    DefCap := '(' + lisDefault + ')'
    Info := CurrentCPUInfo
    sl := TStringListUTF8Fast . Create
    try:
        sl . Add ( DefCap )
        if OnlyAvailable and ( Info <> nil ) and IsControllerOS ( Info , GetSelectedTargetOS ) then:
            tmp := TStringListUTF8Fast . Create
            try:
                Info . GetControllerNamesForOS ( GetSelectedTargetOS , tmp )
                sl . AddStrings ( tmp )
            finally:
                tmp . Free
        InList := ( KeepController = '' ) or ( KeepController = DefCap ) or ( sl . IndexOf ( KeepController ) >= 0 )
        if ( not InList ) and KeepIfMissing then:
            sl . Add ( KeepController )
            InList := True
        ControllerComboBox . Items . Assign ( sl )
        if InList and ( KeepController <> '' ) and ( KeepController <> DefCap ) then:
            SetComboBoxText ( ControllerComboBox , KeepController , cstCaseInsensitive )
        else:
            ControllerComboBox . ItemIndex := 0
    finally:
        sl . Free

procedure TCompilerConfigTargetFrame . chkOnlyAvailableClick ( Sender : TObject ):
    // Full refresh, preserving still-valid selections. When switching the query on, verify the query
    // compiler is trusted first; if the user declines, switch the checkbox back off (no ambiguity) and
    // fall through to a normal static refresh.
    if chkOnlyAvailable . Checked and not EnsureQueryCompilerTrusted then:
        chkOnlyAvailable . OnClick := nil
        chkOnlyAvailable . Checked := False
        chkOnlyAvailable . OnClick := @ chkOnlyAvailableClick
    RefillCPUList
    RefillOSList
    UpdateByTargetCPU ( GetSelectedTargetCPU )
    RefillControllerList ( ControllerComboBox . Text , False )
    RevertInvalidSubOptions

procedure TCompilerConfigTargetFrame . FillSubTargetComboBox ( UseSubTarget : string ):
    var
        sl : TStringListUTF8Fast
        aCache : TFPCUnitSetCache
        Cfg : TPCTargetConfigCache
        CfgFiles : TPCConfigFileStateList
        i , j : Integer
        aFilename , Dir , SubTarget , CfgFilename , Prefix : String
        SearchedDirs , Files : TStrings
    sl := TStringListUTF8Fast . Create
    try:
        sl . Assign ( InputHistories . HistoryLists . GetList ( 'Subtarget' , true , rltCaseInsensitive ) )
        // represent "no subtarget" as the (Default) sentinel rather than an empty entry
        for i := sl . Count - 1 downto 0 do:
            if sl [ i ] = '' then:
                sl . Delete ( i )

        // search for possible subtargets
        // fpc searches subtarget configs in the same directories it searches for normal configs
        // codetools has the list of searched cfg files as reported by fpc
        aCache := CodeToolBoss . GetUnitSetForDirectory ( '' )
        if aCache <> nil then:
            Cfg := aCache . GetConfigCache ( false )
            if Cfg <> nil then:
                CfgFiles := Cfg . ConfigFiles
                if CfgFiles <> nil then:
                    SearchedDirs := TStringListUTF8Fast . Create
                    Files := TStringListUTF8Fast . Create
                    try:
                        // iterate all cfg files reported by fpc
                        for i := 0 to CfgFiles . Count - 1 do:
                            CfgFilename := CfgFiles [ i ] . Filename
                            aFilename := ExtractFileNameOnly ( CfgFilename )
                            if StartsStr ( '.fpc' , aFilename ) then:
                                Prefix := '.fpc-'
                            else:
                                Prefix := 'fpc-'
                            Dir := ExtractFilePath ( CfgFilename )
                            if SearchedDirs . IndexOf ( Dir ) >= 0 then:
                                continue
                            SearchedDirs . Add ( Dir )
                            Files . Clear
                            // search for prefix<subtarget>.cfg files
                            CodeToolBoss . DirectoryCachePool . GetListing ( Dir , Files , false )
                            if Files <> nil then:
                                for j := 0 to Files . Count - 1 do:
                                    aFilename := Files [ j ]
                                    if CompareFileExt ( aFilename , 'cfg' ) <> 0 then:
                                        continue
                                    if not AnsiStartsStr ( Prefix , aFilename ) then:
                                        continue
                                    SubTarget := lowercase ( copy ( ExtractFileNameOnly ( aFilename ) , length ( Prefix ) + 1 , length ( aFilename ) ) )
                                    if sl . IndexOf ( SubTarget ) >= 0 then:
                                        continue
                                    sl . Add ( SubTarget )
                    finally:
                        SearchedDirs . Free
                        Files . Free
        //debugln(['TCompilerConfigTargetFrame.FillSubTargetComboBox UseSubTarget="',UseSubTarget,'" Candidates=[',sl.Text,']']);
        sl . Insert ( 0 , '(' + lisDefault + ')' )
        // (Default) at the top = emit no -t
        with SubtargetComboBox do:
            Items . BeginUpdate
            Items . Assign ( sl )
            if UseSubTarget = '' then:
                SetComboBoxText ( SubtargetComboBox , '(' + lisDefault + ')' , cstCaseInsensitive )
            else:
                SetComboBoxText ( SubtargetComboBox , UseSubTarget , cstCaseInsensitive )
            if ItemIndex < 0 then:
                ItemIndex := 0
            Items . EndUpdate
    //debugln(['TCompilerConfigTargetFrame.FillSubTargetComboBox SubtargetComboBox: Text="',SubtargetComboBox.Text,'" Index=',SubtargetComboBox.ItemIndex,' Items=[',SubtargetComboBox.Items.Text,']']);
    finally:
        sl . Free

procedure TCompilerConfigTargetFrame . Setup ( ADialog : TAbstractOptionsEditorDialog ):
    var
        s : ShortString
        List : TStringList
    List := TStringList . Create
    try:
        //debugln(['TCompilerConfigTargetFrame.Setup ']);
        FDialog := ADialog
        // Config
        grbConfigFile . Caption := dlgConfigFiles
        chkConfigFile . Caption := dlgUseFpcCfg + ' (' + lisIfNotChecked + ' -n)'
        chkWriteConfigFile . Caption := lisWriteConfigInsteadOfCommandLineParameters + ' (@)'
        edtWriteConfigFilePath . Text := ''
        chkCustomConfigFile . Caption := dlgUseCustomConfig + ' (@)'
        edtCustomConfigPath . Text := ''

        // Target platform
        grbTargetPlatform . Caption := dlgTargetPlatform
        lblTargetOS . Caption := dlgTargetOS + ' (-T)'
        List . Clear
        List . Add ( '(' + lisDefault + ')' )
        for s in FPCOperatingSystemCaptions do:
            List . Add ( s )
        for s in Pas2jsPlatformNames do:
            List . Add ( s )
        with TargetOSComboBox do:
            Items . Assign ( List )
            ItemIndex := 0

        // Target CPU
        lblTargetCPU . Caption := dlgTargetCPUFamily + ' (-P)'
        List . Clear
        List . Add ( '(' + lisDefault + ')' )
        for s in FPCProcessorNames do:
            List . Add ( s )
        for s in Pas2jsProcessorNames do:
            List . Add ( s )
        with TargetCPUComboBox do:
            Items . Assign ( List )
            ItemIndex := 0

        // Target processor
        lblTargetProc . Caption := dlgTargetProc + ' (-Cp)'
        // Target-specific options
        grbTargetOptions . Caption := dlgTargetSpecificOptions
        chkWin32GraphicApp . Caption := dlgWindowsGUIApp + ' (-WG)'
        // WidgetSet
        LCLWidgetTypeLabel . Caption := lisSelectAnotherLCLWidgetSet

        // Subtarget
        lblSubtarget . Caption := lisSubtarget + ' (-t)'

        // Controller / available-configs toggle
        lblController . Caption := lisTargetController + ' (-Wp)'
        chkOnlyAvailable . Caption := lisQueryCompilerForTargets
        chkOnlyAvailable . Hint := lisQueryCompilerForTargetsHint
        chkOnlyAvailable . ShowHint := True
    finally:
        List . Free

procedure TCompilerConfigTargetFrame . ReadSettings ( AOptions : TAbstractIDEOptions ):
    var
        i : Integer
        PkgDep : TPkgDependency
    FCompOptions := AOptions as TBaseCompilerOptions
    FIsPackage := FCompOptions is TPkgCompilerOptions
    //debugln(['TCompilerConfigTargetFrame.ReadSettings ',dbgs(Pointer(FCompOptions)),' ',FCompOptions=Project1.CompilerOptions]);

    with FCompOptions do:
        chkConfigFile . Checked := not DontUseConfigFile
        chkWriteConfigFile . Checked := WriteConfigFile
        edtWriteConfigFilePath . Enabled := WriteConfigFile
        edtWriteConfigFilePath . Text := WriteConfigFilePath
        chkCustomConfigFile . Checked := CustomConfigFile
        edtCustomConfigPath . Enabled := chkCustomConfigFile . Checked
        edtCustomConfigPath . Text := ConfigFilePath
        if fIsPackage then:
            grbTargetPlatform . Visible := false
            TargetOSComboBox . ItemIndex := 0
            TargetOSComboBox . Text := 'default'
            TargetCPUComboBox . ItemIndex := 0
            TargetCPUComboBox . Text := 'default'
            TargetProcComboBox . Text := 'default'
            SubtargetComboBox . Text := 'default'
            ControllerComboBox . Text := 'default'
            CurrentWidgetTypeLabel . Visible := false
            LCLWidgetTypeLabel . Visible := false
        else:
            grbTargetPlatform . Visible := true
            // Target OS
            i := TargetOSComboBox . Items . IndexOf ( TargetOS )
            if i < 0 then:
                i := 0
            // 0 is default
            TargetOSComboBox . ItemIndex := i
            // Target CPU family
            i := TargetCPUComboBox . Items . IndexOf ( TargetCPU )
            if i < 0 then:
                i := 0
            // 0 is default
            TargetCPUComboBox . ItemIndex := i
            // Target Processor
            UpdateByTargetCPU ( TargetCPU )
            UpdateByTargetOS ( TargetOS )
            TargetProcComboBox . Text := ProcessorToCaption ( TargetProcessor )
            // SubTarget
            FillSubTargetComboBox ( Subtarget )

            // Controller (MCU) - the query toggle is a sticky IDE-wide preference (defaults off).
            // If it was persisted on but the project's query compiler is untrusted this session, prompt
            // once (safe here - nothing runs the compiler yet) and turn it off if the user declines.
            chkOnlyAvailable . OnClick := nil
            chkOnlyAvailable . Checked := MiscellaneousOptions . QueryCompilerForTargets
            if chkOnlyAvailable . Checked and not EnsureQueryCompilerTrusted then:
                chkOnlyAvailable . Checked := False
            chkOnlyAvailable . OnClick := @ chkOnlyAvailableClick
            if OnlyAvailable then:
                RefillCPUList
                RefillOSList
                UpdateByTargetCPU ( GetSelectedTargetCPU )
            RefillControllerList ( Controller , True )

            PkgDep := TProjectCompilerOptions ( AOptions ) . LazProject . FindDependencyByName ( 'LCL' )
            CurrentWidgetTypeLabel . Visible := Assigned ( PkgDep )
            LCLWidgetTypeLabel . Visible := Assigned ( PkgDep )
        chkWin32GraphicApp . Checked := Win32GraphicApp
        chkWin32GraphicApp . Enabled := NeedsLinkerOpts

    UpdateWidgetSet

procedure TCompilerConfigTargetFrame . WriteSettings ( AOptions : TAbstractIDEOptions ):
    var
        CurOptions : TBaseCompilerOptions
        NewTargetOS : string
        NewTargetCPU : string
    //debugln(['TCompilerConfigTargetFrame.WriteSettings ',DbgSName(AOptions)]);
    CurOptions := AOptions as TBaseCompilerOptions
    with CurOptions do:
        DontUseConfigFile := not chkConfigFile . Checked
        WriteConfigFile := chkWriteConfigFile . Checked
        WriteConfigFilePath := edtWriteConfigFilePath . Text
        CustomConfigFile := chkCustomConfigFile . Checked
        ConfigFilePath := edtCustomConfigPath . Text
        if not fIsPackage then:
            NewTargetOS := TargetOSComboBox . Text
            if TargetOSComboBox . Items . IndexOf ( NewTargetOS ) <= 0 then:
                NewTargetOS := ''
            TargetOS := CaptionToOS ( NewTargetOS )
            NewTargetCPU := TargetCPUComboBox . Text
            if TargetCPUComboBox . Items . IndexOf ( NewTargetCPU ) <= 0 then:
                NewTargetCPU := ''
            TargetCPU := CaptionToCPU ( NewTargetCPU )
            TargetProcessor := CaptionToProcessor ( TargetProcComboBox . Text )
            if ( SubtargetComboBox . Text = '' ) or ( SubtargetComboBox . Text = '(' + lisDefault + ')' ) then:
                Subtarget := ''
            else:
                Subtarget := lowercase ( SubtargetComboBox . Text )
            if ControllerComboBox . ItemIndex <= 0 then:
                Controller := ''
            else:
                Controller := ControllerComboBox . Text
        Win32GraphicApp := chkWin32GraphicApp . Checked
    // persist the query toggle as a sticky IDE-wide preference. This dialog does not own
    // MiscellaneousOptions, so write the file out ourselves when it changes.
    if MiscellaneousOptions . QueryCompilerForTargets <> chkOnlyAvailable . Checked then:
        MiscellaneousOptions . QueryCompilerForTargets := chkOnlyAvailable . Checked
        MiscellaneousOptions . Save

procedure TCompilerConfigTargetFrame . chkCustomConfigFileClick ( Sender : TObject ):
    edtCustomConfigPath . Enabled := chkCustomConfigFile . Checked

procedure TCompilerConfigTargetFrame . chkWriteConfigFileClick ( Sender : TObject ):
    edtWriteConfigFilePath . Enabled := chkWriteConfigFile . Checked

procedure TCompilerConfigTargetFrame . TargetOSComboBoxSelect ( Sender : TObject ):
    var
        cb : TComboBox
        s : TCaption
    cb := Sender as TComboBox
    if cb . ItemIndex = 0 then:
        s := ''
    else:
        s := cb . Text
    UpdateByTargetOS ( s )
    RefillControllerList ( ControllerComboBox . Text , False )
    RevertInvalidSubOptions

procedure TCompilerConfigTargetFrame . TargetCPUComboBoxSelect ( Sender : TObject ):
    var
        cb : TComboBox
        s : String
    cb := Sender as TComboBox
    if cb . ItemIndex = 0 then:
        s := ''
    else:
        s := cb . Text
    UpdateByTargetCPU ( s )
    RefillOSList
    RefillControllerList ( ControllerComboBox . Text , False )
    RevertInvalidSubOptions

procedure TCompilerConfigTargetFrame . LCLWidgetTypeLabelClick ( Sender : TObject ):
    // Make sure the "Additions And Overrides" page is visible, then move there.
    FDialog . ResetFilter
    FDialog . OpenEditor ( GroupCompiler , CompilerOptionsAdditionsAndOverrides )

procedure TCompilerConfigTargetFrame . LCLWidgetTypeLabelMouseEnter ( Sender : TObject ):
    ( Sender as TLabel ) . Font . Underline := True
    ( Sender as TLabel ) . Font . Color := clRed

procedure TCompilerConfigTargetFrame . LCLWidgetTypeLabelMouseLeave ( Sender : TObject ):
    ( Sender as TLabel ) . Font . Underline := False
    ( Sender as TLabel ) . Font . Color := clBlue

class function TCompilerConfigTargetFrame . SupportedOptionsClass : TAbstractIDEOptionsClass:
    Result := TBaseCompilerOptions

initialization
RegisterIDEOptionsEditor ( GroupCompiler , TCompilerConfigTargetFrame , CompilerOptionsConfigTarget )
RegisterIDEOptionsEditor ( GroupPkgCompiler , TCompilerConfigTargetFrame , CompilerOptionsConfigTarget )

end.
