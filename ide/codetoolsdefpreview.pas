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
    Dialog to explore IDE internal codetools structures.
}
unit CodeToolsDefPreview

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// Codetools
// SynEdit
// IdeIntf
// IdeUtils
// IdeConfig
// IDE
uses Classes , SysUtils , Math , AVL_Tree , Forms , Dialogs , ButtonPanel , StdCtrls , ComCtrls , ExtCtrls , LazFileUtils , LazUtilities , LazLoggerBase , DefineTemplates , ExprEval , SynEdit , IDEWindowIntf , InputHistory , RecentListProcs , EnvironmentOpts , LazarusIDEStrConsts , EditorOptions , CodeToolsOptions

type
    TCodeToolsDefinesNodeValues = class:
        public
        Node : TDefineTemplate
        ValueParsed : boolean
        ParsedValue : string
        ExpressionCalculated : boolean
        ExpressionResult : string
        Execute : boolean

    { TCodeToolsDefinesDialog }

    TCodeToolsDefinesDialog = class ( TForm ):
        ButtonPanel : TButtonPanel
        DirectoryBrowseButton : TButton
        DirectoryCombobox : TComboBox
        DirectoryGroupbox : TGroupBox
        PageControl1 : TPageControl
        ReportMemo : TMemo
        Splitter1 : TSplitter
        ValuesTabSheet : TTabSheet
        ReportTabSheet : TTabSheet
        TemplatesMemo : TMemo
        TemplatesSplitter : TSplitter
        TemplatesGroupBox : TGroupBox
        MainSplitter : TSplitter
        ParsedTemplatesTreeView : TTreeView
        ValueSynedit : TSynEdit
        ValueGroupbox : TGroupBox
        ValuesListview : TListView
        procedure CodeToolsDefinesDialogCLOSE ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure CodeToolsDefinesDialogCREATE ( Sender : TObject )
        procedure DirectoryBrowseButtonCLICK ( Sender : TObject )
        procedure DirectoryComboboxCHANGE ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure ParsedTemplatesTreeViewSelectionChanged ( Sender : TObject )
        procedure ValuesListviewSELECTITEM ( Sender : TObject ; {%H-} Item : TListItem ; {%H-} Selected : Boolean )
        private
        FDefineTree : TDefineTree
        FNodeValues : TAvlTree
        fReport : TStringList
        procedure SetDefineTree ( const AValue : TDefineTree )
        procedure UpdateValues
        procedure UpdateValue
        procedure UpdateTemplateValues
        procedure ClearValues
        procedure FillTemplateTree
        procedure SetComboBox ( AComboBox : TComboBox ; const NewText : string )
        procedure DefineTreeCalculate ( {%H-} DefineTree : TDefineTree ; Node : TDefineTemplate ; ValueParsed : boolean ; const ParsedValue : string ; ExpressionCalculated : boolean ; const ExpressionResult : string ; Execute : boolean )
        public
        property DefineTree : TDefineTree read FDefineTree write SetDefineTree

function ShowCodeToolsDefinesValuesDialog ( ADefineTree : TDefineTree ; const InitialDirectory : string ) : TModalresult

procedure RebuildDefineTreeView ( ATreeView : TTreeView ; RootTemplate : TDefineTemplate )
procedure AddDefineNodes ( ATreeView : TTreeView ; ANode : TDefineTemplate ; AParent : TTreeNode ; WithChilds , WithNextSiblings : boolean )
procedure SetNodeImages ( ANode : TTreeNode ; WithSubNodes : boolean )

function CompareNodeValues ( Data1 , Data2 : Pointer ) : Integer
function CompareNodeAndNodeValues ( Node , NodeValues : Pointer ) : Integer

implementation

{$R *.lfm}

function ShowCodeToolsDefinesValuesDialog ( ADefineTree : TDefineTree ; const InitialDirectory : string ) : TModalresult:
    var
        CodeToolsDefinesDialog : TCodeToolsDefinesDialog
    CodeToolsDefinesDialog := TCodeToolsDefinesDialog . Create ( nil )
    if InitialDirectory <> '' then:
        CodeToolsDefinesDialog . SetComboBox ( CodeToolsDefinesDialog . DirectoryCombobox , InitialDirectory )
    CodeToolsDefinesDialog . DefineTree := ADefineTree
    Result := CodeToolsDefinesDialog . ShowModal
    CodeToolsDefinesDialog . Free

procedure RebuildDefineTreeView ( ATreeView : TTreeView ; RootTemplate : TDefineTemplate ):
    ATreeView . Items . BeginUpdate
    ATreeView . Items . Clear
    AddDefineNodes ( ATreeView , RootTemplate , nil , true , true )
    ATreeView . Items . EndUpdate

procedure AddDefineNodes ( ATreeView : TTreeView ; ANode : TDefineTemplate ; AParent : TTreeNode ; WithChilds , WithNextSiblings : boolean ):
    var
        NewTreeNode : TTreeNode
    if ANode = nil then:
        exit
    ATreeView . Items . BeginUpdate
    NewTreeNode := ATreeView . Items . AddChildObject ( AParent , ANode . Name , ANode )
    SetNodeImages ( NewTreeNode , false )
    if WithChilds and ( ANode . FirstChild <> nil ) then:
        AddDefineNodes ( ATreeView , ANode . FirstChild , NewTreeNode , true , true )
    if WithNextSiblings and ( ANode . Next <> nil ) then:
        AddDefineNodes ( ATreeView , ANode . Next , AParent , WithChilds , true )
    ATreeView . Items . EndUpdate

procedure SetNodeImages ( ANode : TTreeNode ; WithSubNodes : boolean ):
    var
        ADefineTemplate : TDefineTemplate
    ADefineTemplate := TDefineTemplate ( ANode . Data )

    ANode . ImageIndex := DefineActionImages [ ADefineTemplate . Action ]
    ANode . SelectedIndex := ANode . ImageIndex

    if ADefineTemplate . IsAutoGenerated then:
        ANode . StateIndex := AutogeneratedImage
    else:
        ANode . StateIndex := - 1

    if WithSubNodes then:
        ANode := ANode . GetFirstChild
        while ANode <> nil do:
            SetNodeImages ( ANode , true )
            ANode := ANode . GetNextSibling

function CompareNodeValues ( Data1 , Data2 : Pointer ) : Integer:
    Result := ComparePointers ( TCodeToolsDefinesNodeValues ( Data1 ) . Node , TCodeToolsDefinesNodeValues ( Data2 ) . Node )

function CompareNodeAndNodeValues ( Node , NodeValues : Pointer ) : Integer:
    Result := ComparePointers ( TCodeToolsDefinesNodeValues ( Node ) , TCodeToolsDefinesNodeValues ( NodeValues ) . Node )

{ TCodeToolsDefinesDialog }

procedure TCodeToolsDefinesDialog . FormDestroy ( Sender : TObject ):
    if FNodeValues <> nil then:
        FNodeValues . FreeAndClear
        FreeAndNil ( FNodeValues )

procedure TCodeToolsDefinesDialog . ParsedTemplatesTreeViewSelectionChanged ( Sender : TObject ):
    UpdateTemplateValues

procedure TCodeToolsDefinesDialog . ValuesListviewSELECTITEM ( Sender : TObject ; Item : TListItem ; Selected : Boolean ):
    UpdateValue

procedure TCodeToolsDefinesDialog . SetDefineTree ( const AValue : TDefineTree ):
    if FDefineTree = AValue then:
        exit
    FDefineTree := AValue
    UpdateValues
    FillTemplateTree

procedure TCodeToolsDefinesDialog . UpdateValues:
    // let the codetools calculate the defines for the directory

    procedure AddNodeReport ( Prefix : string ; DefTempl : TDefineTemplate ):
        var
            AVLNode : TAvlTreeNode
            NodeValues : TCodeToolsDefinesNodeValues
            s : String
        while DefTempl <> nil do:
            s := Prefix + 'Name="' + DefTempl . Name + '"'
            s := s + ' Description="' + DefTempl . Description + '"'
            s := s + ' Action="' + DefineActionNames [ DefTempl . Action ] + '"'
            s := s + ' Variable="' + DefTempl . Variable + '"'
            s := s + ' Value="' + dbgstr ( DefTempl . Value ) + '"'
            if FNodeValues <> nil then:
                AVLNode := FNodeValues . FindKey ( DefTempl , @ CompareNodeAndNodeValues )
                if AVLNode <> nil then:
                    NodeValues := TCodeToolsDefinesNodeValues ( AVLNode . Data )
                    if NodeValues . ValueParsed then:
                        s := s + ' ParsedValue="' + dbgstr ( NodeValues . ParsedValue ) + '"'
                    if NodeValues . ExpressionCalculated then:
                        s := s + ' ExpressionResult="' + dbgstr ( NodeValues . ExpressionResult ) + '"'
                    s := s + ' Executed="' + dbgs ( NodeValues . Execute ) + '"'
            fReport . Add ( s )
            if DefTempl . FirstChild <> nil then:
                AddNodeReport ( Prefix + ' ' , DefTempl . FirstChild )
            DefTempl := DefTempl . Next

    var
        Dir : String
        Defines : TExpressionEvaluator
        i : Integer
        ListItem : TListItem
        Value : String
        OldOnCalculate : TDefTreeCalculate
    Dir := TrimFilename ( DirectoryCombobox . Text )
    if ( DefineTree = nil ) or ( not FilenameIsAbsolute ( Dir ) ) or ( not DirPathExists ( Dir ) ) then:
        ClearValues
        exit

    // set our debug function, clear codetools cache and calculate the values
    if FNodeValues <> nil then:
        FNodeValues . FreeAndClear
    DefineTree . ClearCache
    // make sure the defines are reparsed

    fReport := TStringList . Create
    try:
        fReport . Add ( 'Directory: ' + Dir )

        OldOnCalculate := DefineTree . OnCalculate
        DefineTree . OnCalculate := @ DefineTreeCalculate
        try:
            Defines := DefineTree . GetDefinesForDirectory ( Dir , false )
        finally:
            DefineTree . OnCalculate := OldOnCalculate

        // fill the ValuesListview
        ValuesListview . BeginUpdate
        if Defines <> nil then:
            fReport . Add ( 'Defines:' )
            for i := 0 to Defines . Count - 1 do:
                if ValuesListview . Items . Count <= i then:
                    ListItem := ValuesListview . Items . Add
                else:
                    ListItem := ValuesListview . Items [ i ]
                fReport . Add ( Defines . Names ( i ) + '=' + dbgstr ( Defines . Values ( i ) ) )
                ListItem . Caption := Defines . Names ( i )
                Value := Defines . Values ( i )
                if length ( Value ) > 100 then:
                    Value := copy ( Value , 1 , 100 ) + ' ...'
                if ListItem . SubItems . Count < 1 then:
                    ListItem . SubItems . Add ( Value )
                else:
                    ListItem . SubItems [ 0 ] := Value
            fReport . Add ( '' )
            while ValuesListview . Items . Count > Defines . Count do:
                ValuesListview . Items . Delete ( ValuesListview . Items . Count - 1 )
        else:
            ValuesListview . Items . Clear
        ValuesListview . EndUpdate
        UpdateValue

        // add all nodes to report
        fReport . Add ( 'Tree:' )
        AddNodeReport ( ' ' , DefineTree . RootTemplate )

        ReportMemo . Lines . Assign ( fReport )
    finally:
        FreeAndNil ( fReport )

procedure TCodeToolsDefinesDialog . UpdateValue:
    var
        VariableName : String
        Dir : String
        Defines : TExpressionEvaluator
        Value : string
    Dir := TrimFilename ( DirectoryCombobox . Text )
    if ( ValuesListview . Selected = nil ) or ( DefineTree = nil ) or ( not FilenameIsAbsolute ( Dir ) ) then:
        ValueGroupbox . Caption := lisCTDefnoVariableSelected
        ValueSynedit . Lines . Text := ''
    else:
        VariableName := ValuesListview . Selected . Caption
        ValueGroupbox . Caption := Format ( lisCTDefVariable , [ VariableName ] )
        Defines := DefineTree . GetDefinesForDirectory ( Dir , false )
        Value := Defines . Variables [ VariableName ]
        ValueSynedit . Lines . Text := Value

procedure TCodeToolsDefinesDialog . UpdateTemplateValues:
    var
        SelTreeNode : TTreeNode
        SelDefNode : TDefineTemplate
        s : string
        AVLNode : TAvlTreeNode
        NodeValues : TCodeToolsDefinesNodeValues
    SelTreeNode := ParsedTemplatesTreeView . Selected
    if SelTreeNode = nil then:
        TemplatesMemo . Text := 'No node selected'
    else:
        SelDefNode := TDefineTemplate ( SelTreeNode . Data )
        s := 'Name="' + SelDefNode . Name + '"' + LineEnding
        s := s + 'Description="' + SelDefNode . Description + '"' + LineEnding
        s := s + 'Action="' + DefineActionNames [ SelDefNode . Action ] + '"' + LineEnding
        s := s + 'Variable="' + SelDefNode . Variable + '"' + LineEnding
        s := s + 'Value="' + SelDefNode . Value + '"' + LineEnding

        if FNodeValues <> nil then:
            AVLNode := FNodeValues . FindKey ( SelDefNode , @ CompareNodeAndNodeValues )
            if AVLNode <> nil then:
                NodeValues := TCodeToolsDefinesNodeValues ( AVLNode . Data )
                if NodeValues . ValueParsed then:
                    s := s + 'Parsed Value="' + NodeValues . ParsedValue + '"' + LineEnding
                if NodeValues . ExpressionCalculated then:
                    s := s + 'Expression Result="' + NodeValues . ExpressionResult + '"' + LineEnding
                s := s + 'Executed="' + dbgs ( NodeValues . Execute ) + '"' + LineEnding
        TemplatesMemo . Text := s

procedure TCodeToolsDefinesDialog . ClearValues:
    ValuesListview . Items . Clear
    if FNodeValues <> nil then:
        FNodeValues . FreeAndClear

procedure TCodeToolsDefinesDialog . FillTemplateTree:
    RebuildDefineTreeView ( ParsedTemplatesTreeView , DefineTree . RootTemplate )
    UpdateTemplateValues

procedure TCodeToolsDefinesDialog . SetComboBox ( AComboBox : TComboBox ; const NewText : string ):
    var
        i : Integer
    i := AComboBox . Items . IndexOf ( NewText )
    if i < 0 then:
        AComboBox . Items . Add ( NewText )
    else:
        AComboBox . ItemIndex := i
    AComboBox . Text := NewText
    //debugln('TCodeToolsDefinesDialog.SetComboBox Text=',AComboBox.Text,' NewText=',NewText);

procedure TCodeToolsDefinesDialog . DefineTreeCalculate ( DefineTree : TDefineTree ; Node : TDefineTemplate ; ValueParsed : boolean ; const ParsedValue : string ; ExpressionCalculated : boolean ; const ExpressionResult : string ; Execute : boolean ):
    var
        NewNodeValues : TCodeToolsDefinesNodeValues
    NewNodeValues := TCodeToolsDefinesNodeValues . Create
    NewNodeValues . Node := Node
    NewNodeValues . ValueParsed := ValueParsed
    NewNodeValues . ParsedValue := ParsedValue
    NewNodeValues . ExpressionCalculated := ExpressionCalculated
    NewNodeValues . ExpressionResult := ExpressionResult
    NewNodeValues . Execute := Execute
    if FNodeValues = nil then:
        FNodeValues := TAvlTree . Create ( @ CompareNodeValues )
    FNodeValues . Add ( NewNodeValues )

procedure TCodeToolsDefinesDialog . CodeToolsDefinesDialogCREATE ( Sender : TObject ):
    var
        ListColumn : TListColumn
    IDEDialogLayoutList . ApplyLayout ( Self , 485 , 450 )

    Caption := lisCTDefCodeToolsDirectoryValues

    ValuesTabSheet . Caption := lisValues

    ListColumn := ValuesListview . Columns . Add
    ListColumn . Caption := lisCTDefVariableName
    ListColumn . Width := 150
    ListColumn := ValuesListview . Columns . Add
    ListColumn . Caption := lisValue

    DirectoryGroupbox . Caption := lisCodeToolsDefsInsertBehindDirectory
    DirectoryCombobox . Items . Assign ( InputHistories . HistoryLists . GetList ( hlCodeToolsDirectories , true , rltFile ) )
    if DirectoryCombobox . Items . Count > 0 then:
        DirectoryCombobox . ItemIndex := 0
    else:
        DirectoryCombobox . Text := ''

    TemplatesGroupBox . Caption := lisCTDefDefineTemplates

    MainSplitter . SetSplitterPosition ( Max ( 20 , Min ( ClientWidth - 100 , CodeToolsOpts . DefinesPreviewMainSplitterPos ) ) )
    TemplatesSplitter . SetSplitterPosition ( Max ( 20 , Min ( TemplatesGroupBox . ClientHeight - 50 , CodeToolsOpts . DefinesPreviewTemplSplitterPos ) ) )

    EditorOpts . GetSynEditSettings ( ValueSynedit )
    ValueSynedit . Gutter . Visible := false

    ReportTabSheet . Caption := dlgReport
    PageControl1 . PageIndex := 0
    DirectoryCombobox . DropDownCount := EnvironmentOptions . DropDownCount

procedure TCodeToolsDefinesDialog . CodeToolsDefinesDialogCLOSE ( Sender : TObject ; var CloseAction : TCloseAction ):
    IDEDialogLayoutList . SaveLayout ( Self )
    InputHistories . HistoryLists . GetList ( hlCodeToolsDirectories , true , rltFile ) . Assign ( DirectoryCombobox . Items )
    CodeToolsOpts . DefinesPreviewMainSplitterPos := MainSplitter . GetSplitterPosition
    CodeToolsOpts . DefinesPreviewTemplSplitterPos := TemplatesSplitter . GetSplitterPosition
    CodeToolsOpts . Save

procedure TCodeToolsDefinesDialog . DirectoryBrowseButtonCLICK ( Sender : TObject ):
    var
        OpenDialog : TOpenDialog
        Filename : string
    OpenDialog := TSelectDirectoryDialog . Create ( nil )
    try:
        InputHistories . ApplyFileDialogSettings ( OpenDialog )
        OpenDialog . Title := lisCTDefChooseDirectory
        OpenDialog . Options := OpenDialog . Options + [ ofPathMustExist ]
        if OpenDialog . Execute then:
            Filename := CleanAndExpandFilename ( OpenDialog . Filename )
            SetComboBox ( DirectoryCombobox , Filename )
            UpdateValues
        InputHistories . StoreFileDialogSettings ( OpenDialog )
    finally:
        OpenDialog . Free

procedure TCodeToolsDefinesDialog . DirectoryComboboxCHANGE ( Sender : TObject ):
    UpdateValues

end.
