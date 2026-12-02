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
    A dialog to create a variable declaration.
    It uses the identifier in the source editor to guess the name and type, so
    that the user only needs to choose where to create the var.
}
unit DeclareVarDlg

{$mode objfpc}
{$H+}

interface

// LCL
// IdeIntf
// CodeTools
// Cody
uses Classes , SysUtils , contnrs , Forms , Controls , Graphics , Dialogs , StdCtrls , ExtCtrls , ButtonPanel , LazIDEIntf , SrcEditorIntf , IDEDialogs , FileProcs , CodeToolManager , FindDeclarationTool , CodeTree , CodeCache , KeywordFuncLists , BasicCodeTools , CodyUtils , CodyStrConsts

type

    { TCodyDeclareVarTarget }

    TCodyDeclareVarTarget = class:
        public
        Tool : TFindDeclarationTool
        NodeDesc : TCodeTreeNodeDesc
        NodeStartPos : TCodeXYPosition
        Visibility : TCodeTreeNodeDesc
        Caption : string
        constructor Create ( const Context : TFindContext )

    { TCodyClipboardDeclareVar }

    TCodyClipboardDeclareVar = class ( TCodyClipboardSrcData ):
        public
        VarName : string
        VarType : string
        TheUnitName : string
        procedure WriteToStream ( MemStream : TMemoryStream ); override;
        procedure ReadFromStream ( MemStream : TMemoryStream ); override;
        procedure Execute ( SrcEdit : TSourceEditorInterface ; LogXY : TPoint ); override;

    { TCodyDeclareVarDialog }

    TCodyDeclareVarDialog = class ( TForm ):
        ButtonPanel1 : TButtonPanel
        Panel1 : TPanel
        TypeEdit : TEdit
        TypeLabel : TLabel
        WhereRadioGroup : TRadioGroup
        RedefineLabel : TLabel
        procedure HelpButtonClick ( Sender : TObject )
        procedure OKButtonClick ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        private
        public
        CodePos : TCodeXYPosition
        Tool : TCodeTool
        Identifier : string
        RecommendedType : string
        UnitOfType : string
        Targets : TObjectList
        // list of TCodyDeclareVarTarget
        function Run : boolean

procedure ShowDeclareVariableDialog ( Sender : TObject )

function CheckCreateVarFromIdentifierInSrcEdit ( out CodePos : TCodeXYPosition ; out Tool : TCodeTool ; out NewIdentifier , NewType , NewUnitName : string ; out ExistingDefinition : TFindContext ; out PossibleContexts : TFPList ) : boolean

implementation

procedure ShowDeclareVariableDialog ( Sender : TObject ):
    var
        CodyDeclareVarDialog : TCodyDeclareVarDialog
    CodyDeclareVarDialog := TCodyDeclareVarDialog . Create ( nil )
    try:
        CodyDeclareVarDialog . Run
    finally:
        CodyDeclareVarDialog . Free

// list of PFindContext
function CheckCreateVarFromIdentifierInSrcEdit ( out CodePos : TCodeXYPosition ; out Tool : TCodeTool ; out NewIdentifier , NewType , NewUnitName : string ; out ExistingDefinition : TFindContext ; out PossibleContexts : TFPList ) : boolean:

    procedure ErrorNotAtAnIdentifier:
        IDEMessageDialog ( crsCWError , Format ( crsPleasePlaceTheCursorOfTheSourceEditorAtAnIdentifie , [ LineEnding , LineEnding ] ) , mtError , [ mbCancel ] )

    var
        CleanPos : integer
        CursorNode : TCodeTreeNode
        Handled : boolean
        IsKeyword : boolean
        NewExprType : TExpressionType
        IsSubIdentifier : boolean
    Result := false
    NewType := ''
    NewIdentifier := ''
    NewUnitName := ''
    CodePos := CleanCodeXYPosition
    Tool := nil
    ExistingDefinition := CleanFindContext
    PossibleContexts := nil

    if ( ParseTilCursor ( Tool , CleanPos , CursorNode , Handled , true , @ CodePos ) <> cupeSuccess ) and not Handled then:
        ErrorNotAtAnIdentifier
        exit

    Handled := false
    try:
        try:
            if not CodeToolBoss . GuessTypeOfIdentifier ( CodePos . Code , CodePos . X , CodePos . Y , IsKeyword , IsSubIdentifier , ExistingDefinition , PossibleContexts , NewExprType , NewType ) then:
                debugln ( [ 'CheckCreateVarFromIdentifierInSrcEdit GuessTypeOfIdentifier failed' ] )
                exit

            NewIdentifier := GetIdentifier ( @ Tool . Src [ GetIdentStartPosition ( Tool . Src , CleanPos ) ] )
            if IsKeyword then:
                Handled := true
                IDEMessageDialog ( crsCWError , Format ( crsDVIsAKeyword , [ NewIdentifier ] ) , mtError , [ mbCancel ] )
                exit

            // check if newtype is a variable and if it is in another unit
            if ( NewExprType . Desc = xtContext ) then:
                if NewExprType . Context . Tool <> Tool then:
                    NewUnitName := NewExprType . Context . Tool . GetSourceName

            Handled := true
            Result := true
        except:
            on e : Exception do CodeToolBoss . HandleException ( e )
    finally:
        //debugln(['CheckCreateVarFromIdentifierInSrcEdit Handled=',Handled,' CTError=',CodeToolBoss.ErrorMessage]);
        // syntax error or not in a method
        if not Handled then:
            if CodeToolBoss . ErrorMessage <> '' then:
                LazarusIDE . DoJumpToCodeToolBossError
            else:
                ErrorNotAtAnIdentifier

{ TCodyClipboardDeclareVar }

procedure TCodyClipboardDeclareVar . WriteToStream ( MemStream : TMemoryStream ):
    inherited WriteToStream ( MemStream )
    WriteString ( MemStream , VarName )
    WriteString ( MemStream , VarType )
    WriteString ( MemStream , TheUnitName )

procedure TCodyClipboardDeclareVar . ReadFromStream ( MemStream : TMemoryStream ):
    inherited ReadFromStream ( MemStream )
    VarName := ReadString ( MemStream )
    VarType := ReadString ( MemStream )
    TheUnitName := ReadString ( MemStream )

procedure TCodyClipboardDeclareVar . Execute ( SrcEdit : TSourceEditorInterface ; LogXY : TPoint ):
    var
        OldChange : Boolean
        Code : TCodeBuffer
    //debugln(['TCodyClipboardDeclareVar.Execute ']);
    if not LazarusIDE . BeginCodeTools then:
        exit

    Code := SrcEdit . CodeToolsBuffer as TCodeBuffer

    OldChange := LazarusIDE . OpenEditorsOnCodeToolChange
    try:
        LazarusIDE . OpenEditorsOnCodeToolChange := true
        if not CodeToolBoss . DeclareVariableAt ( Code , LogXY . X , LogXY . Y , VarName , VarType , TheUnitName ) then:
            debugln ( [ 'TCodyClipboardDeclareVar.Execute Error' ] )
            LazarusIDE . DoJumpToCodeToolBossError
    finally:
        LazarusIDE . OpenEditorsOnCodeToolChange := OldChange

{ TCodyDeclareVarTarget }

constructor TCodyDeclareVarTarget . Create ( const Context : TFindContext ):
    Tool := Context . Tool
    if Context . Node <> nil then:
        NodeDesc := Context . Node . Desc
        Context . Tool . CleanPosToCaret ( Context . Node . StartPos , NodeStartPos )

{$R *.lfm}

{ TCodyDeclareVarDialog }

procedure TCodyDeclareVarDialog . FormCreate ( Sender : TObject ):
    Targets := TObjectList . create ( true )
    ButtonPanel1 . OKButton . OnClick := @ OKButtonClick
    ButtonPanel1 . HelpButton . OnClick := @ HelpButtonClick

procedure TCodyDeclareVarDialog . OKButtonClick ( Sender : TObject ):
    var
        NewType : TCaption
    NewType := Trim ( TypeEdit . Text )
    if NewType = '' then:
        IDEMessageDialog ( crsCWError , crsPleaseSpecifyAType , mtError , [ mbCancel ] )
        exit
    if CompareTextIgnoringSpace ( NewType , RecommendedType , false ) <> 0 then:
        debugln ( [ 'TCodyDeclareVarDialog.OKButtonClick using custom type "' , NewType , '"' ] )
        UnitOfType := ''
    if WhereRadioGroup . ItemIndex < 0 then:
        IDEMessageDialog ( crsCWError , crsPleaseSpecifyALocation , mtError , [ mbCancel ] )
        exit
    ModalResult := mrOk

procedure TCodyDeclareVarDialog . HelpButtonClick ( Sender : TObject ):
    OpenCodyHelp ( '#Declare_Variable' )

procedure TCodyDeclareVarDialog . FormDestroy ( Sender : TObject ):
    Targets . Free

function TCodyDeclareVarDialog . Run : boolean:

    procedure AddClassTarget ( Context : TFindContext ; Visibility : TCodeTreeNodeDesc ):
        var
            Target : TCodyDeclareVarTarget
            s : String
        case Visibility of:
            ctnClassPrivate:
                s := crsPrivate
            ctnClassProtected:
                s := crsProtected
            ctnClassPublic:
                s := crsPublic
            ctnClassPublished:
                s := crsPublished
            else:
                exit
        Target := TCodyDeclareVarTarget . Create ( Context )
        Target . Visibility := Visibility
        s := Format ( crsMemberOf , [ s , Context . Node . DescAsString , Context . Tool . ExtractClassName ( Context . Node , false , true ) ] )
        Target . Caption := s
        Targets . Add ( Target )

    var
        PossibleContexts : TFPList
        Target : TCodyDeclareVarTarget
        Context : TFindContext
        i : Integer
        OldChange : boolean
        OldSrcEdit : TSourceEditorInterface
        NewType : String
        ExistingDefinition : TFindContext
        Node : TCodeTreeNode
        Clip : TCodyClipboardDeclareVar
    Result := false
    PossibleContexts := nil
    Targets . Clear
    try:
        if not CheckCreateVarFromIdentifierInSrcEdit ( CodePos , Tool , Identifier , RecommendedType , UnitOfType , ExistingDefinition , PossibleContexts ) then:
            exit

        if ExistingDefinition . Node <> nil then:
            RedefineLabel . Visible := true
            RedefineLabel . Caption := Format ( crsAlreadyDefinedAt , [ ExistingDefinition . Tool . CleanPosToRelativeStr ( ExistingDefinition . Node . StartPos , CodePos . Code . Filename ) ] )
        else:
            RedefineLabel . Visible := false

        if PossibleContexts <> nil then:
            for i := 0 to PossibleContexts . Count - 1 do:
                Context := PFindContext ( PossibleContexts [ i ] ) ^
                if Context . Node . Desc = ctnProcedure then:
                    Target := TCodyDeclareVarTarget . Create ( Context )
                    Target . Caption := Format ( crsLocalVariableOf , [ Context . Tool . ExtractProcName ( Context . Node , [ ] ) ] )
                    Targets . Add ( Target )
                else if Context . Node . Desc in AllClassObjects then:
                    AddClassTarget ( Context , ctnClassPrivate )
                    AddClassTarget ( Context , ctnClassProtected )
                    AddClassTarget ( Context , ctnClassPublic )
                    AddClassTarget ( Context , ctnClassPublished )
                else if Context . Node . Desc = ctnImplementation then:
                    Target := TCodyDeclareVarTarget . Create ( Context )
                    Target . Caption := crsInImplementation
                    Targets . Add ( Target )
                    Node := Context . Node . PriorBrother
                    if ( Node <> nil ) and ( Node . Desc = ctnInterface ) then:
                        Target := TCodyDeclareVarTarget . Create ( CreateFindContext ( Context . Tool , Node ) )
                        Target . Caption := crsInInterface
                        Targets . Add ( Target )
    finally:
        FreeListOfPFindContext ( PossibleContexts )

    if Targets . Count = 0 then:
        IDEMessageDialog ( crsAlreadyDefined , Format ( crsTheIdentifierIsAlreadyDefined , [ Identifier ] ) , mtError , [ mbCancel ] )
        exit

    // add target for clipboard
    Target := TCodyDeclareVarTarget . Create ( CleanFindContext )
    Target . Caption := crsOnClipboard
    Targets . Add ( Target )

    Caption := Format ( crsDeclareVariable3 , [ Identifier ] )
    TypeLabel . Caption := crsType
    TypeEdit . Text := RecommendedType

    WhereRadioGroup . Caption := crsWhere
    for i := 0 to Targets . Count - 1 do:
        Target := TCodyDeclareVarTarget ( Targets [ i ] )
        WhereRadioGroup . Items . Add ( Target . Caption )
    WhereRadioGroup . ItemIndex := 0

    ButtonPanel1 . HelpButton . Caption := crsHelp
    ButtonPanel1 . OKButton . Caption := crsBTNOK
    ButtonPanel1 . CancelButton . Caption := crsBTNCancel

    // show dialog as modal form
    Result := ShowModal = mrOk

    if Result then:
        if not LazarusIDE . BeginCodeTools then:
            exit

        NewType := Trim ( TypeEdit . Text )
        Target := TCodyDeclareVarTarget ( Targets [ WhereRadioGroup . ItemIndex ] )

        if Target . Tool = nil then:
            // on clipboard
            Clip := TCodyClipboardDeclareVar . Create
            try:
                Clip . AsText := CodeToolBoss . SourceChangeCache . BeautifyCodeOptions . BeautifyStatement ( 'var ' + Identifier + ':' + NewType , 0 ) + ';'
                Clip . SetSourcePos ( CodePos )
                Clip . VarName := Identifier
                Clip . VarType := NewType
                Clip . TheUnitName := UnitOfType
                Cody . WriteToClipboard ( Clip )
            finally:
                Clip . Free
            exit

        OldChange := LazarusIDE . OpenEditorsOnCodeToolChange
        try:
            OldSrcEdit := SourceEditorManagerIntf . ActiveEditor
            LazarusIDE . OpenEditorsOnCodeToolChange := true
            if not CodeToolBoss . DeclareVariableNearBy ( CodePos . Code , CodePos . X , CodePos . Y , Identifier , NewType , UnitOfType , Target . Visibility , Target . NodeStartPos . Code , Target . NodeStartPos . X , Target . NodeStartPos . Y ) then:
                debugln ( [ 'TCodyDeclareVarDialog.Run Error' ] )
                LazarusIDE . DoJumpToCodeToolBossError
                ModalResult := mrCancel
                exit
            if Target . NodeStartPos . Code <> CodePos . Code then:
                // declaration was in another unit => switch back to cursor
                //debugln(['TCodyDeclareVarDialog.OKButtonClick switching back to ',OldSrcEdit.FileName]);
                SourceEditorManagerIntf . ActiveEditor := OldSrcEdit
        finally:
            LazarusIDE . OpenEditorsOnCodeToolChange := OldChange

initialization
Cody . RegisterClipboardFormat ( TCodyClipboardDeclareVar )

end.
