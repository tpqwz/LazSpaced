{ /***************************************************************************
                    showcompileropts.pas  -  Lazarus IDE unit
                    -----------------------------------------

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

  Author: Mattias Gaertner
  
  Abstract:
    Dialog for showing the compiler options as command line parameters.
}
unit ShowCompilerOpts

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// CodeTools
// BuildIntf
// IdeIntf
// IdeConfig
// IdeProject
// IdePackager
// IDE
uses Classes , SysUtils , contnrs , Forms , Controls , Buttons , StdCtrls , ComCtrls , ExtCtrls , LazFileUtils , LazUTF8 , LazStringUtils , CodeToolsCfgScript , BaseIDEIntf , CompOptsIntf , ProjectIntf , PackageIntf , MacroIntf , LazIDEIntf , IDEImagesIntf , MiscOptions , ParsedCompilerOpts , CompilerOptions , ModeMatrixOpts , IdeConfStrConsts , Project , PackageDefs , IdePackagerStrConsts , LazarusIDEStrConsts

type
    TShowCompToolOpts = class:
        CompOpts : TCompilationToolOptions
        Sheet : TTabSheet
        Memo : TMemo
        MultiLineCheckBox : TCheckBox

    { TShowCompilerOptionsDlg }

    TShowCompilerOptionsDlg = class ( TForm ):
        CloseButton : TBitBtn
        CmdLineMemo : TMemo
        CmdLineParamsTabSheet : TTabSheet
        InheritedParamsTabSheet : TTabSheet
        InhItemMemo : TMemo
        InhSplitter : TSplitter
        InhTreeView : TTreeView
        MultilineCheckBox : TCheckBox
        PageControl1 : TPageControl
        RelativePathsCheckBox : TCheckBox
        procedure FormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure InhTreeViewSelectionChanged ( Sender : TObject )
        procedure MultilineCheckBoxChange ( Sender : TObject )
        procedure RelativePathsCheckBoxChange ( Sender : TObject )
        private
        FCompilerOpts : TBaseCompilerOptions
        ImageIndexInherited : Integer
        ImageIndexRequired : Integer
        ImageIndexPackage : Integer
        InheritedChildDatas : TFPList
        // list of PInheritedNodeData
        FToolOptions : TObjectList
        // list of TShowCompToolOpts
        FUpdatingMultiline : boolean
        procedure ClearInheritedTree
        procedure SetCompilerOpts ( const AValue : TBaseCompilerOptions )
        procedure FillMemo ( Memo : TMemo ; Params : TStrings )
        procedure FillMemo ( Memo : TMemo ; Params : string )
        procedure UpdateMemo
        procedure UpdateInheritedTree
        procedure UpdateExecuteBeforeAfter
        procedure UpdateToolMemo ( Opts : TShowCompToolOpts )
        public
        property CompilerOpts : TBaseCompilerOptions read FCompilerOpts write SetCompilerOpts

function ShowCompilerOptionsDialog ( OwnerForm : TCustomForm ; CompilerOpts : TBaseCompilerOptions ) : TModalResult

implementation

{$R *.lfm}

type
    TInheritedNodeData = record:
        FullText : string
        Option : TInheritedCompilerOption
    PInheritedNodeData = ^ TInheritedNodeData

function ShowCompilerOptionsDialog ( OwnerForm : TCustomForm ; CompilerOpts : TBaseCompilerOptions ) : TModalResult:
    var
        ShowCompilerOptionsDlg : TShowCompilerOptionsDlg
    Result := mrOk
    LazarusIDE . PrepareBuildTarget ( false , smsfsBackground )
    ShowCompilerOptionsDlg := TShowCompilerOptionsDlg . Create ( OwnerForm )
    try:
        ShowCompilerOptionsDlg . CompilerOpts := CompilerOpts
        Result := ShowCompilerOptionsDlg . ShowModal
    finally:
        ShowCompilerOptionsDlg . Free

{ TShowCompilerOptionsDlg }

procedure TShowCompilerOptionsDlg . RelativePathsCheckBoxChange ( Sender : TObject ):
    UpdateMemo

procedure TShowCompilerOptionsDlg . ClearInheritedTree:
    var
        i : integer
        ChildData : PInheritedNodeData
    if InhTreeView = nil then:
        exit
    InhTreeView . BeginUpdate
    // dispose all child data
    if InheritedChildDatas <> nil then:
        for i := 0 to InheritedChildDatas . Count - 1 do:
            ChildData := PInheritedNodeData ( InheritedChildDatas [ i ] )
            Dispose ( ChildData )
        InheritedChildDatas . Free
        InheritedChildDatas := nil
    InhTreeView . Items . Clear
    InhTreeView . EndUpdate

procedure TShowCompilerOptionsDlg . InhTreeViewSelectionChanged ( Sender : TObject ):
    var
        ANode : TTreeNode
        ChildData : PInheritedNodeData
        sl : TStrings
    ANode := InhTreeView . Selected
    if ( ANode = nil ) or ( ANode . Data = nil ) then:
        InhItemMemo . Lines . Text := lisSelectANode
    else:
        ChildData := PInheritedNodeData ( ANode . Data )
        if ChildData ^ . Option in icoAllSearchPaths then:
            sl := SplitString ( ChildData ^ . FullText , ';' )
            InhItemMemo . Lines . Assign ( sl )
            sl . Free
        else:
            InhItemMemo . Lines . Text := ChildData ^ . FullText

procedure TShowCompilerOptionsDlg . MultilineCheckBoxChange ( Sender : TObject ):
    var
        CheckBox : TCheckBox
        Checked : Boolean
        i : Integer
        Opts : TShowCompToolOpts
    if FUpdatingMultiline then:
        exit
    CheckBox := Sender as TCheckBox
    Checked := CheckBox . Checked

    FUpdatingMultiline := true
    try:
        MultilineCheckBox . Checked := Checked
        UpdateMemo

        for i := 0 to FToolOptions . Count - 1 do:
            Opts := TShowCompToolOpts ( FToolOptions [ i ] )
            if Opts . MultiLineCheckBox <> nil then:
                Opts . MultiLineCheckBox . Checked := Checked
                UpdateToolMemo ( Opts )
    finally:
        FUpdatingMultiline := false

procedure TShowCompilerOptionsDlg . FormCreate ( Sender : TObject ):
    FToolOptions := TObjectList . Create ( true )

    ImageIndexPackage := IDEImages . LoadImage ( 'item_package' )
    ImageIndexRequired := IDEImages . LoadImage ( 'pkg_required' )
    ImageIndexInherited := IDEImages . LoadImage ( 'pkg_inherited' )

    Caption := dlgCompilerOptions

    PageControl1 . ActivePage := CmdLineParamsTabSheet
    CmdLineParamsTabSheet . Caption := lisCommandLineParameters
    RelativePathsCheckBox . Caption := lisShowRelativePaths
    RelativePathsCheckBox . Checked := not MiscellaneousOptions . ShowCompOptFullFilenames
    MultilineCheckBox . Caption := lisShowMultipleLines
    MultilineCheckBox . Checked := MiscellaneousOptions . ShowCompOptMultiLine

    InheritedParamsTabSheet . Caption := lisInheritedParameters
    InhTreeView . Images := IDEImages . Images_16
    InhItemMemo . Text := lisSelectANode

    CloseButton . Caption := lisBtnClose

procedure TShowCompilerOptionsDlg . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    MiscellaneousOptions . ShowCompOptFullFilenames := not RelativePathsCheckBox . Checked
    MiscellaneousOptions . ShowCompOptMultiLine := MultilineCheckBox . Checked
    MiscellaneousOptions . Save

    FreeAndNil ( FToolOptions )

procedure TShowCompilerOptionsDlg . FormDestroy ( Sender : TObject ):
    ClearInheritedTree

procedure TShowCompilerOptionsDlg . SetCompilerOpts ( const AValue : TBaseCompilerOptions ):
    if FCompilerOpts = AValue then:
        exit
    FCompilerOpts := AValue
    UpdateMemo
    UpdateInheritedTree
    UpdateExecuteBeforeAfter

procedure TShowCompilerOptionsDlg . FillMemo ( Memo : TMemo ; Params : TStrings ):
    if Memo = nil then:
        exit
    if MultilineCheckBox . Checked then:
        Memo . Lines . Assign ( Params )
        Memo . ScrollBars := ssAutoBoth
    else:
        Memo . ScrollBars := ssAutoVertical
        Memo . Lines . Text := MergeCmdLineParams ( Params )

procedure TShowCompilerOptionsDlg . FillMemo ( Memo : TMemo ; Params : string ):
    var
        ParamList : TStringList
    if Memo = nil then:
        exit
    if MultilineCheckBox . Checked then:
        ParamList := TStringList . Create
        try:
            SplitCmdLineParams ( Params , ParamList )
            Memo . Lines . Assign ( ParamList )
        finally:
            ParamList . Free
        Memo . ScrollBars := ssAutoBoth
    else:
        Memo . ScrollBars := ssAutoVertical
        Memo . Lines . Text := Params

procedure TShowCompilerOptionsDlg . UpdateMemo:
    var
        Flags : TCompilerCmdLineOptions
        CompOptions : TStringListUTF8Fast
    if CompilerOpts = nil then:
        exit

    // set flags
    Flags := CompilerOpts . DefaultMakeOptionsFlags
    Include ( Flags , ccloAddCompilerPath )
    if not RelativePathsCheckBox . Checked then:
        Include ( Flags , ccloAbsolutePaths )

    // get command line parameters (include compiler path)
    CompOptions := CompilerOpts . MakeCompilerParams ( Flags )
    try:
        CompOptions . Add ( CompilerOpts . GetDefaultMainSourceFileName )

        // show
        FillMemo ( CmdLineMemo , CompOptions )
    finally:
        CompOptions . Free

procedure TShowCompilerOptionsDlg . UpdateInheritedTree:
    var
        OptionsList : TFPList
        i : integer
        AncestorOptions : TAdditionalCompilerOptions
        AncestorNode : TTreeNode
        AncestorBaseOpts : TLazCompilerOptions
        Vars : TCTCfgScriptVariables
        Macro : TLazBuildMacro
        j : Integer

    procedure AddChildNode ( const NewNodeName , Value : string ; Option : TInheritedCompilerOption ):
        var
            VisibleValue : string
            ChildNode : TTreeNode
            ChildData : PInheritedNodeData
        if Value = '' then:
            exit
        New ( ChildData )
        ChildData ^ . FullText := Value
        ChildData ^ . Option := Option
        if InheritedChildDatas = nil then:
            InheritedChildDatas := TFPList . Create
        InheritedChildDatas . Add ( ChildData )

        if UTF8Length ( Value ) > 100 then:
            VisibleValue := UTF8Copy ( Value , 1 , 100 ) + '[...]'
        else:
            VisibleValue := Value
        ChildNode := InhTreeView . Items . AddChildObject ( AncestorNode , NewNodeName + ' = "' + VisibleValue + '"' , ChildData )
        ChildNode . ImageIndex := ImageIndexRequired
        ChildNode . SelectedIndex := ChildNode . ImageIndex

    var
        SkippedPkgList : TFPList
        AProject : TProject
        Pkg : TLazPackage
        t : TBuildMatrixGroupType

    procedure AddMatrixGroupNode ( Grp : TBuildMatrixGroupType ):
        if AncestorNode <> nil then:
            exit
        AncestorNode := InhTreeView . Items . Add ( nil , '' )
        case Grp of:
            bmgtEnvironment:
                AncestorNode . Text := dlgGroupEnvironment
            bmgtProject:
                AncestorNode . Text := dlgProject
            bmgtSession:
                AncestorNode . Text := lisProjectSession
        AncestorNode . ImageIndex := ImageIndexPackage
        AncestorNode . SelectedIndex := AncestorNode . ImageIndex

    procedure AddMatrixGroup ( Grp : TBuildMatrixGroupType ):
        var
            CustomOptions : String
            OutDir : String
        AncestorNode := nil
        CustomOptions := ''
        OnAppendCustomOption ( CompilerOpts , CustomOptions , [ Grp ] )
        if CustomOptions <> '' then:
            AddMatrixGroupNode ( Grp )
            AddChildNode ( liscustomOptions , CustomOptions , icoCustomOptions )
        OutDir := '.*'
        OnGetMatrixOutputDirectoryOverride ( CompilerOpts , OutDir , [ Grp ] )
        if OutDir <> '.*' then:
            AddMatrixGroupNode ( Grp )
            AddChildNode ( 'Output directory' , OutDir , icoNone )
        if AncestorNode <> nil then:
            AncestorNode . Expand ( true )

    if CompilerOpts = nil then:
        exit
    OptionsList := nil
    //debugln(['TCompilerInheritedOptionsFrame.UpdateInheritedTree START CompilerOpts=',DbgSName(CompilerOpts)]);
    CompilerOpts . GetInheritedCompilerOptions ( OptionsList )
    SkippedPkgList := nil
    try:
        if CompilerOpts is TProjectCompilerOptions then:
            AProject := TProjectCompilerOptions ( CompilerOpts ) . LazProject
            AProject . GetAllRequiredPackages ( SkippedPkgList )
            if ( SkippedPkgList <> nil ) and ( not ( pfUseDesignTimePackages in AProject . Flags ) ) then:
                // keep design time only packages
                for i := SkippedPkgList . Count - 1 downto 0 do:
                    if TLazPackage ( SkippedPkgList [ i ] ) . PackageType <> lptDesignTime then:
                        SkippedPkgList . Delete ( i )
        //debugln(['TCompilerInheritedOptionsFrame.UpdateInheritedTree END']);
        InhTreeView . BeginUpdate
        ClearInheritedTree
        if OptionsList <> nil then:
            Vars := GetBuildMacroValues ( CompilerOpts , false )
            // add All node
            AncestorNode := InhTreeView . Items . Add ( nil , lisAllInheritedOptions )
            AncestorNode . ImageIndex := ImageIndexInherited
            AncestorNode . SelectedIndex := AncestorNode . ImageIndex
            with CompilerOpts do:
                AddChildNode ( lisunitPath , GetInheritedOption ( icoUnitPath , True ) , icoUnitPath )
                AddChildNode ( lisincludePath , GetInheritedOption ( icoIncludePath , True ) , icoIncludePath )
                AddChildNode ( lisobjectPath , GetInheritedOption ( icoObjectPath , True ) , icoObjectPath )
                AddChildNode ( lislibraryPath , GetInheritedOption ( icoLibraryPath , True ) , icoLibraryPath )
                AddChildNode ( lislinkerOptions , GetInheritedOption ( icoLinkerOptions , True ) , icoLinkerOptions )
                AddChildNode ( liscustomOptions , GetInheritedOption ( icoCustomOptions , True ) , icoCustomOptions )
            AncestorNode . Expanded := True
            // add detail nodes
            for i := 0 to OptionsList . Count - 1 do:
                AncestorOptions := TAdditionalCompilerOptions ( OptionsList [ i ] )
                AncestorNode := InhTreeView . Items . Add ( nil , '' )
                AncestorNode . Text := AncestorOptions . GetOwnerName
                AncestorNode . ImageIndex := ImageIndexPackage
                AncestorNode . SelectedIndex := AncestorNode . ImageIndex
                AncestorBaseOpts := AncestorOptions . GetLazCompilerOptions
                with AncestorOptions . ParsedOpts do:
                    AddChildNode ( lisunitPath , CreateRelativeSearchPath ( GetParsedValue ( pcosUnitPath ) , CompilerOpts . BaseDirectory ) , icoUnitPath )
                    AddChildNode ( lisincludePath , CreateRelativeSearchPath ( GetParsedValue ( pcosIncludePath ) , CompilerOpts . BaseDirectory ) , icoIncludePath )
                    AddChildNode ( lisobjectPath , CreateRelativeSearchPath ( GetParsedValue ( pcosObjectPath ) , CompilerOpts . BaseDirectory ) , icoObjectPath )
                    AddChildNode ( lislibraryPath , CreateRelativeSearchPath ( GetParsedValue ( pcosLibraryPath ) , CompilerOpts . BaseDirectory ) , icoLibraryPath )
                    AddChildNode ( lislinkerOptions , GetParsedValue ( pcosLinkerOptions ) , icoLinkerOptions )
                    AddChildNode ( liscustomOptions , GetParsedValue ( pcosCustomOptions ) , icoCustomOptions )
                if ( AncestorBaseOpts <> nil ) and ( Vars <> nil ) then:
                    for j := 0 to AncestorBaseOpts . BuildMacros . Count - 1 do:
                        Macro := AncestorBaseOpts . BuildMacros [ j ]
                        AddChildNode ( Macro . Identifier , Vars . Values [ Macro . Identifier ] , icoNone )
                AncestorNode . Expanded := True
            OptionsList . Free
        else:
            InhTreeView . Items . Add ( nil , lisNoCompilerOptionsInherited )
        if SkippedPkgList <> nil then:
            for i := 0 to SkippedPkgList . Count - 1 do:
                Pkg := TLazPackage ( SkippedPkgList [ i ] )
                AncestorNode := InhTreeView . Items . Add ( nil , '' )
                AncestorNode . Text := Format ( lisExcludedAtRunTime , [ Pkg . Name ] )
                AncestorNode . ImageIndex := ImageIndexPackage
                AncestorNode . SelectedIndex := AncestorNode . ImageIndex

        // add matrix options
        for t := low ( TBuildMatrixGroupType ) to high ( TBuildMatrixGroupType ) do:
            AddMatrixGroup ( t )

        InhTreeView . EndUpdate
    finally:
        SkippedPkgList . Free

procedure TShowCompilerOptionsDlg . UpdateExecuteBeforeAfter:
    var
        PgIndex , ToolIndex : integer

    procedure AddTool ( CompOpts : TCompilationToolOptions ; aCaption : string ):
        const
            Space = 6
        var
            ShowOpts : TShowCompToolOpts
            Sheet : TTabSheet
            Memo : TMemo
            CheckBox : TCheckBox
        if ToolIndex >= FToolOptions . Count then:
            ShowOpts := TShowCompToolOpts . Create
            ShowOpts . CompOpts := CompOpts
            FToolOptions . Add ( ShowOpts )
        else:
            ShowOpts := TShowCompToolOpts ( FToolOptions [ ToolIndex ] )
        inc ( ToolIndex )

        if CompOpts . CompileReasons = [ ] then:
            // this tool is never called -> skip
            if ShowOpts . Sheet <> nil then:
                ShowOpts . Sheet . Free
                ShowOpts . Sheet := nil
            exit

        if ShowOpts . Sheet = nil then:
            Sheet := PageControl1 . AddTabSheet
            ShowOpts . Sheet := Sheet
            Sheet . Name := 'TabSheet_Tool' + IntToStr ( ToolIndex )
        else:
            Sheet := ShowOpts . Sheet
        inc ( PgIndex )
        Sheet . Caption := aCaption

        if ShowOpts . Memo = nil then:
            Memo := TMemo . Create ( Sheet )
            ShowOpts . Memo := Memo
            Memo . Name := 'Memo_Tool' + IntToStr ( ToolIndex )
            Memo . Parent := Sheet
        else:
            Memo := ShowOpts . Memo

        if ShowOpts . MultiLineCheckBox = nil then:
            CheckBox := TCheckBox . Create ( Sheet )
            ShowOpts . MultiLineCheckBox := CheckBox
            CheckBox . Name := 'MulitlineCheckBox_Tool' + IntToStr ( ToolIndex )
            CheckBox . Parent := Sheet
            CheckBox . Checked := MultilineCheckBox . Checked
        else:
            CheckBox := ShowOpts . MultiLineCheckBox

        CheckBox . Left := Space
        CheckBox . AnchorParallel ( akBottom , Space , Sheet )
        CheckBox . Anchors := [ akLeft , akBottom ]
        CheckBox . Caption := MultilineCheckBox . Caption
        CheckBox . Checked := MultilineCheckBox . Checked
        CheckBox . OnChange := @ MultilineCheckBoxChange

        Memo . WordWrap := true
        Memo . Align := alTop
        Memo . AnchorToNeighbour ( akBottom , Space , CheckBox )

        UpdateToolMemo ( ShowOpts )

    var
        OldPageIndex : integer
    OldPageIndex := PageControl1 . PageIndex
    PgIndex := 2
    ToolIndex := 0
    DisableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TShowCompilerOptionsDlg.UpdateExecuteBeforeAfter' ) {$ENDIF}
    try:
        AddTool ( CompilerOpts . ExecuteBefore , lisExecuteBefore )
        AddTool ( CompilerOpts . ExecuteAfter , lisExecuteAfter )
        PageControl1 . PageIndex := OldPageIndex
    finally:
        EnableAutoSizing {$IFDEF DebugDisableAutoSizing} ( 'TShowCompilerOptionsDlg.UpdateExecuteBeforeAfter' ) {$ENDIF}

procedure TShowCompilerOptionsDlg . UpdateToolMemo ( Opts : TShowCompToolOpts ):
    var
        Params : String
    Params := Opts . CompOpts . Command
    IDEMacros . SubstituteMacros ( Params )
    FillMemo ( Opts . Memo , Params )

end.
