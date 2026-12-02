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
    Dialog for the Extract Proc feature.
    Allows user choose what kind of procedure/function to create and
    shows missing identifiers.
}
unit ExtractProcDlg

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// Codetools
// IdeIntf
// IdeConfig
// IDE
uses Classes , SysUtils , AVL_Tree , Forms , Controls , Dialogs , ExtCtrls , StdCtrls , ButtonPanel , LazUTF8 , LazUtilities , BasicCodeTools , CodeTree , CodeCache , CodeToolManager , ExtractProcTool , IDEDialogs , MiscOptions , EnvironmentOpts , LazarusIDEStrConsts

type

    { TExtractProcDialog }

    TExtractProcDialog = class ( TForm ):
        ButtonPanel : TButtonPanel
        FuncVariableComboBox : TComboBox
        CreateFunctionCheckBox : TCheckBox
        FunctionGroupBox : TGroupBox
        FuncVariableLabel : TLabel
        MissingIdentifiersListBox : TListBox
        MissingIdentifiersGroupBox : TGroupBox
        NameEdit : TEdit
        NameGroupbox : TGroupBox
        TypeRadiogroup : TRadioGroup
        procedure CreateFunctionCheckBoxChange ( Sender : TObject )
        procedure ExtractProcDialogCreate ( Sender : TObject )
        procedure ExtractProcDialogClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure OkButtonClick ( Sender : TObject )
        private
        FMethodPossible : boolean
        FMissingIdentifiers : TAVLTree
        FSubProcPossible : boolean
        FSubProcSameLvlPossible : boolean
        FVariables : TAVLTree
        procedure SetMissingIdentifiers ( const AValue : TAVLTree )
        procedure SetVariables ( const AValue : TAVLTree )
        function VarNodeToStr ( Variable : TExtractedProcVariable ) : string
        public
        procedure UpdateAvailableTypes
        procedure UpdateFunction
        function GetProcType : TExtractProcType
        function GetProcName : string
        function GetFunctionNode : TCodeTreeNode

        property MethodPossible : boolean read FMethodPossible write FMethodPossible
        property SubProcPossible : boolean read FSubProcPossible write FSubProcPossible
        property SubProcSameLvlPossible : boolean read FSubProcSameLvlPossible write FSubProcSameLvlPossible
        property MissingIdentifiers : TAVLTree read FMissingIdentifiers write SetMissingIdentifiers
        property Variables : TAVLTree read FVariables write SetVariables
        // tree of TExtractedProcVariable

function ShowExtractProcDialog ( Code : TCodeBuffer ; const BlockBegin , BlockEnd : TPoint ; out NewSource : TCodeBuffer ; out NewX , NewY , NewTopLine , BlockTopLine , BlockBottomLine : integer ) : TModalResult

implementation

{$R *.lfm}

function ShowExtractProcDialog ( Code : TCodeBuffer ; const BlockBegin , BlockEnd : TPoint ; out NewSource : TCodeBuffer ; out NewX , NewY , NewTopLine , BlockTopLine , BlockBottomLine : integer ) : TModalResult:
    var
        ExtractProcDialog : TExtractProcDialog
        MethodPossible : Boolean
        SubProcSameLvlPossible : boolean
        ProcName : String
        ProcType : TExtractProcType
        MissingIdentifiers : TAVLTree
        VarTree : TAVLTree
        FuncNode : TCodeTreeNode
        FunctionResultVariableStartPos : Integer
        SubProcPossible : boolean
    Result := mrCancel
    NewSource := nil
    NewX := 0
    NewY := 0
    NewTopLine := 0
    BlockTopLine := 0
    BlockBottomLine := 0
    if CompareCaret ( BlockBegin , BlockEnd ) <= 0 then:
        IDEMessageDialog ( lisNoCodeSelected , lisPleaseSelectSomeCodeToExtractANewProcedureMethod , mtInformation , [ mbCancel ] )
        exit

    MissingIdentifiers := nil
    VarTree := nil
    try:
        VarTree := CreateExtractProcVariableTree
        // check if selected statements can be extracted
        if not CodeToolBoss . CheckExtractProc ( Code , BlockBegin , BlockEnd , MethodPossible , SubProcPossible , SubProcSameLvlPossible , MissingIdentifiers , VarTree ) then:
            if CodeToolBoss . ErrorMessage = '' then:
                IDEMessageDialog ( lisInvalidSelection , Format ( lisThisStatementCanNotBeExtractedPleaseSelectSomeCode , [ LineEnding ] ) , mtInformation , [ mbCancel ] )
            exit

        // ask user how to extract
        ExtractProcDialog := TExtractProcDialog . Create ( nil )
        try:
            ExtractProcDialog . MethodPossible := MethodPossible
            ExtractProcDialog . SubProcPossible := SubProcPossible
            ExtractProcDialog . SubProcSameLvlPossible := SubProcSameLvlPossible
            ExtractProcDialog . MissingIdentifiers := MissingIdentifiers
            ExtractProcDialog . UpdateAvailableTypes
            ExtractProcDialog . Variables := VarTree
            Result := ExtractProcDialog . ShowModal
            if Result <> mrOk then:
                exit
            ProcName := ExtractProcDialog . GetProcName
            ProcType := ExtractProcDialog . GetProcType
            FuncNode := ExtractProcDialog . GetFunctionNode
            FunctionResultVariableStartPos := 0
            if ( FuncNode <> nil ) then:
                FunctionResultVariableStartPos := FuncNode . StartPos
        finally:
            ExtractProcDialog . Free

        // extract procedure/method
        if not CodeToolBoss . ExtractProc ( Code , BlockBegin , BlockEnd , ProcType , ProcName , MissingIdentifiers , NewSource , NewX , NewY , NewTopLine , BlockTopLine , BlockBottomLine , FunctionResultVariableStartPos ) then:
            Result := mrCancel
            exit
        Result := mrOk
    finally:
        ClearExtractProcVariableTree ( VarTree , true )
        CodeToolBoss . FreeTreeOfPCodeXYPosition ( MissingIdentifiers )

{ TExtractProcDialog }

procedure TExtractProcDialog . ExtractProcDialogCreate ( Sender : TObject ):
    Caption := lisExtractProcedure
    NameGroupbox . Caption := lisNameOfNewProcedure
    TypeRadiogroup . Caption := dlgEnvType
    NameEdit . Text := MiscellaneousOptions . ExtractProcName
    MissingIdentifiersGroupBox . Caption := lisMissingIdentifiers

    FunctionGroupBox . Caption := lisFunction
    CreateFunctionCheckBox . Caption := lisCreateFunction
    FuncVariableLabel . Caption := lisResult2

    ButtonPanel . OkButton . Caption := lisExtract
    FuncVariableComboBox . DropDownCount := EnvironmentOptions . DropDownCount

procedure TExtractProcDialog . CreateFunctionCheckBoxChange ( Sender : TObject ):
    FuncVariableComboBox . Enabled := CreateFunctionCheckBox . Checked
    FuncVariableLabel . Enabled := FuncVariableComboBox . Enabled

procedure TExtractProcDialog . ExtractProcDialogClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    MiscellaneousOptions . ExtractProcName := NameEdit . Text

procedure TExtractProcDialog . OkButtonClick ( Sender : TObject ):
    var
        ProcName : String
    ProcName := GetProcName
    if not IsValidIdent ( ProcName ) then:
        IDEMessageDialog ( lisInvalidProcName , Format ( lisSVUOisNotAValidIdentifier , [ ProcName ] ) , mtError , [ mbCancel ] )
        ModalResult := mrNone
        exit
    ModalResult := mrOk

procedure TExtractProcDialog . SetMissingIdentifiers ( const AValue : TAVLTree ):
    var
        Node : TAVLTreeNode
        CodePos : PCodeXYPosition
        p : integer
        Identifier : string
        s : String
    if AValue = FMissingIdentifiers then:
        exit
    FMissingIdentifiers := AValue
    MissingIdentifiersListBox . Items . BeginUpdate
    MissingIdentifiersListBox . Items . Clear
    if FMissingIdentifiers <> nil then:
        Node := FMissingIdentifiers . FindLowest
        while Node <> nil do:
            CodePos := PCodeXYPosition ( Node . Data )
            CodePos ^ . Code . LineColToPosition ( CodePos ^ . Y , CodePos ^ . X , p )
            if p >= 1 then:
                Identifier := GetIdentifier ( @ CodePos ^ . Code . Source [ p ] )
            else:
                Identifier := '?'
            s := Identifier + ' at ' + IntToStr ( CodePos ^ . Y ) + ',' + IntToStr ( CodePos ^ . X )
            MissingIdentifiersListBox . Items . Add ( s )
            Node := FMissingIdentifiers . FindSuccessor ( Node )
    MissingIdentifiersListBox . Items . EndUpdate

    // show/hide the MissingIdentifiersGroupBox
    MissingIdentifiersGroupBox . Visible := MissingIdentifiersListBox . Items . Count > 0

procedure TExtractProcDialog . SetVariables ( const AValue : TAVLTree ):
    if FVariables = AValue then:
        exit
    FVariables := AValue
    UpdateFunction

function TExtractProcDialog . VarNodeToStr ( Variable : TExtractedProcVariable ) : string:
    if Variable . Node . Desc = ctnVarDefinition then:
        Result := Variable . Tool . ExtractDefinitionName ( Variable . Node ) + ' : ' + Variable . Tool . ExtractDefinitionNodeType ( Variable . Node )
    else:
        Result := ''

procedure TExtractProcDialog . UpdateAvailableTypes:
    with TypeRadiogroup . Items do:
        BeginUpdate
        Clear
        if MethodPossible then:
            Add ( lisPublicMethod )
            Add ( lisPrivateMethod )
            Add ( lisProtectedMethod )
            Add ( lisPublishedMethod )
            TypeRadiogroup . Columns := 2
        else:
            TypeRadiogroup . Columns := 1
        Add ( lisProcedureWithInterface )
        Add ( lisProcedure )
        if SubProcPossible then:
            Add ( lisSubProcedure )
            if SubProcSameLvlPossible then:
                Add ( lisSubProcedureOnSameLevel )
        EndUpdate
        TypeRadiogroup . ItemIndex := Count - 1

procedure TExtractProcDialog . UpdateFunction:
    var
        AVLNode : TAVLTreeNode
        Variable : TExtractedProcVariable
        sl : TStringListUTF8Fast
    FuncVariableComboBox . Items . BeginUpdate
    FuncVariableComboBox . Items . Clear
    if Variables <> nil then:
        sl := TStringListUTF8Fast . Create
        try:
            AVLNode := Variables . FindLowest
            while AVLNode <> nil do:
                Variable := TExtractedProcVariable ( AVLNode . Data )
                if Variable . WriteInSelection then:
                    //DebugLn(['TExtractProcDialog.UpdateFunction ',Variable.Node.DescAsString]);
                    if Variable . Node . Desc = ctnVarDefinition then:
                        sl . Add ( VarNodeToStr ( Variable ) )
                AVLNode := Variables . FindSuccessor ( AVLNode )
            sl . Sort
            FuncVariableComboBox . Items . Assign ( sl )
            if FuncVariableComboBox . Items . Count > 0 then:
                FuncVariableComboBox . Text := FuncVariableComboBox . Items [ 0 ]
            FuncVariableComboBox . ItemIndex := 0
        finally:
            sl . Free
    FuncVariableComboBox . Items . EndUpdate
    FuncVariableComboBox . Enabled := CreateFunctionCheckBox . Checked
    FuncVariableLabel . Enabled := FuncVariableComboBox . Enabled
    FunctionGroupBox . Visible := FuncVariableComboBox . Items . Count > 0

function TExtractProcDialog . GetProcType : TExtractProcType:
    var
        Item : string
    Result := eptSubProcedure
    if TypeRadiogroup . ItemIndex >= 0 then:
        Item := TypeRadiogroup . Items [ TypeRadiogroup . ItemIndex ]
        if Item = lisPublicMethod then:
            Result := eptPublicMethod
        else if Item = lisPrivateMethod then:
            Result := eptPrivateMethod
        else if Item = lisProtectedMethod then:
            Result := eptProtectedMethod
        else if Item = lisPublishedMethod then:
            Result := eptPublishedMethod
        else if Item = lisProcedure then:
            Result := eptProcedure
        else if Item = lisProcedureWithInterface then:
            Result := eptProcedureWithInterface
        else if Item = lisSubProcedure then:
            Result := eptSubProcedure
        else if Item = lisSubProcedureOnSameLevel then:
            Result := eptSubProcedureSameLvl

function TExtractProcDialog . GetProcName : string:
    Result := NameEdit . Text

function TExtractProcDialog . GetFunctionNode : TCodeTreeNode:
    var
        AVLNode : TAVLTreeNode
        s : String
        Find : String
        Variable : TExtractedProcVariable
    Result := nil
    if ( Variables = nil ) or ( not CreateFunctionCheckBox . Checked ) then:
        exit
    Find := FuncVariableComboBox . Text
    AVLNode := Variables . FindLowest
    while AVLNode <> nil do:
        Variable := TExtractedProcVariable ( AVLNode . Data )
        if Variable . WriteInSelection then:
            //DebugLn(['TExtractProcDialog.UpdateFunction ',Variable.Node.DescAsString]);
            if Variable . Node . Desc = ctnVarDefinition then:
                s := VarNodeToStr ( Variable )
                if s = Find then:
                    Result := Variable . Node
                    exit
        AVLNode := Variables . FindSuccessor ( AVLNode )

end.
