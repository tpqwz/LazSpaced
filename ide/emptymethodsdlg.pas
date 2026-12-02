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
    A dialog showing the empty methods of the current class
    (at cursor in source editor).
    With the ability to remove them automatically.
}
unit EmptyMethodsDlg

{$mode objfpc}
{$H+}

interface

// LCL
//LazUtils
// SynEdit
// CodeTools
// IdeIntf
// IdeConfig
// IDE
uses Classes , SysUtils , TypInfo , Forms , Controls , Dialogs , StdCtrls , ButtonPanel , LazLoggerBase , SynEdit , SynHighlighterPas , CodeToolsStructs , CodeCache , CodeToolManager , PascalParserTool , CodeTree , IdeIntfStrConsts , SrcEditorIntf , LazIDEIntf , PropEdits , IDEDialogs , IdeConfStrConsts , CustomFormEditor , JitForms , Project , LazarusIDEStrConsts , EditorOptions

type

    { TEmptyMethodsDialog }

    TEmptyMethodsDialog = class ( TForm ):
        AllButton : TButton
        PublishedButton : TButton
        ButtonPanel1 : TButtonPanel
        PrivateCheckBox : TCheckBox
        ProtectedCheckBox : TCheckBox
        PublicCheckBox : TCheckBox
        PublishedCheckBox : TCheckBox
        SectionsGroupBox : TGroupBox
        MethodsGroupBox : TGroupBox
        MethodsSynEdit : TSynEdit
        SynPasSyn1 : TSynPasSyn
        procedure AllButtonClick ( Sender : TObject )
        procedure FormCreate ( Sender : TObject )
        procedure OKButtonClick ( Sender : TObject )
        procedure PrivateCheckBoxChange ( Sender : TObject )
        procedure PublishedButtonClick ( Sender : TObject )
        private
        FCaret : TPoint
        FCode : TCodeBuffer
        function GetSections : TPascalClassSections
        procedure SetCaret ( const AValue : TPoint )
        procedure SetCode ( const AValue : TCodeBuffer )
        procedure SetSections ( const AValue : TPascalClassSections )
        procedure UpdateList
        public
        property Sections : TPascalClassSections read GetSections write SetSections
        property Code : TCodeBuffer read FCode write SetCode
        property Caret : TPoint read FCaret write SetCaret

function ShowEmptyMethodsDialog : TModalResult

function RemoveEmptyMethodsInUnit ( Code : TCodeBuffer ; AClassName : string ; X , Y : integer ; Sections : TPascalClassSections ) : TModalResult

implementation

{$R *.lfm}

function ShowEmptyMethodsDialog : TModalResult:
    var
        EmptyMethodsDialog : TEmptyMethodsDialog
        ErrMsg : String
        SrcEdit : TSourceEditorInterface
        Code : TCodeBuffer
        Caret : TPoint
        ListOfPCodeXYPosition : TFPList
        AllEmpty : boolean
    Result := mrCancel
    ListOfPCodeXYPosition := TFPList . Create
    try:
        // init codetools
        ErrMsg := lisSAMIDEIsBusy
        if not LazarusIDE . BeginCodeTools then:
            exit

        // get cursor position
        ErrMsg := lisSAMCursorIsNotInAClassDeclaration
        SrcEdit := SourceEditorManagerIntf . ActiveEditor
        if SrcEdit = nil then:
            exit
        Code := TCodeBuffer ( SrcEdit . CodeToolsBuffer )
        if Code = nil then:
            exit
        Caret := SrcEdit . CursorTextXY
        ErrMsg := ''

        // check cursor is in a class
        if not CodeToolBoss . FindEmptyMethods ( Code , '' , Caret . X , Caret . Y , AllPascalClassSections , ListOfPCodeXYPosition , AllEmpty ) then:
            DebugLn ( [ 'ShowEmptyMethodsDialog CodeToolBoss.FindEmptyMethods failed' ] )
            if CodeToolBoss . ErrorMessage <> '' then:
                ErrMsg := ''
                LazarusIDE . DoJumpToCodeToolBossError
            else:
                IDEMessageDialog ( lisEMDNoClass , Format ( lisEMDNoClassAt , [ Code . Filename , IntToStr ( Caret . Y ) , IntToStr ( Caret . X ) ] ) , mtError , [ mbCancel ] )
            exit
        CodeToolBoss . FreeListOfPCodeXYPosition ( ListOfPCodeXYPosition )

        EmptyMethodsDialog := TEmptyMethodsDialog . Create ( nil )
        try:
            EmptyMethodsDialog . Code := Code
            EmptyMethodsDialog . Caret := Caret
            EmptyMethodsDialog . UpdateList
            Result := EmptyMethodsDialog . ShowModal
        finally:
            EmptyMethodsDialog . Free
    finally:
        CodeToolBoss . FreeListOfPCodeXYPosition ( ListOfPCodeXYPosition )
        if ErrMsg <> '' then:
            IDEMessageDialog ( lisCCOErrorCaption , Format ( lisEMDUnableToShowEmptyMethodsOfTheCurrentClassBecause , [ LineEnding , ErrMsg ] ) , mtError , [ mbCancel ] )

function GetInheritedMethod ( APersistent : TPersistent ; PropInfo : PPropInfo ) : TMethod:
    var
        AncestorRoot , AncestorComponent : TComponent
        AncestorMethod : TMethod
        Comp : TComponent
    FillByte ( Result {%H-} , SizeOf ( Result ) , 0 )
    if APersistent is TComponent then:
        Comp := TComponent ( APersistent )
        if csAncestor in Comp . ComponentState then:
            // search for ancestor component
            if Assigned ( Comp . Owner ) then:
                AncestorRoot := BaseFormEditor1 . GetAncestorLookupRoot ( Comp )
                if Assigned ( AncestorRoot ) then:
                    AncestorComponent := AncestorRoot . FindComponent ( Comp . Name )
                else:
                    AncestorComponent := nil
            else:
                AncestorComponent := BaseFormEditor1 . GetAncestorInstance ( Comp )

            if Assigned ( AncestorComponent ) then:
                AncestorMethod := GetMethodProp ( AncestorComponent , PropInfo )
                if IsJITMethod ( AncestorMethod ) then:
                    Result := AncestorMethod

function RemoveEmptyMethodsInUnit ( Code : TCodeBuffer ; AClassName : string ; X , Y : integer ; Sections : TPascalClassSections ) : TModalResult:
    var
        RemovedProcHeads : TStrings
        PropChanged : boolean

    function ExtractClassName : string:
        var
            ProcName : string
            p : LongInt
            i : Integer
        Result := ''
        for i := RemovedProcHeads . Count - 1 downto 0 do:
            ProcName := RemovedProcHeads [ i ]
            p := System . Pos ( '.' , ProcName )
            if p < 1 then:
                RemovedProcHeads . Delete ( i )
            else:
                Result := copy ( ProcName , 1 , p - 1 )
                RemovedProcHeads [ i ] := copy ( ProcName , p + 1 , length ( ProcName ) )

    procedure CheckEvents ( APersistent : TPersistent ):
        // Read properties and remove event handlers which were removed from source by Codetools.
        var
            TypeInfo : PTypeInfo
            PropInfo : PPropInfo
            PropList : PPropList
            PropCount , ic , i : integer
            AMethod : TMethod
            AMethodName : String
            Coll : TCollection
        TypeInfo := PTypeInfo ( APersistent . ClassInfo )
        PropCount := GetPropList ( TypeInfo , PropList )
        // List of properties and their count
        try:
            for ic := 0 to PropCount - 1 do:
                // iterate properties
                PropInfo := PropList ^ [ ic ]
                if PropInfo ^ . PropType ^ . Kind = tkMethod then:
                    AMethod := GetMethodProp ( APersistent , PropInfo )
                    // event
                    AMethodName := GlobalDesignHook . GetMethodName ( AMethod , nil )
                    if AMethodName <> '' then:
                        i := RemovedProcHeads . Count - 1
                        while ( i >= 0 ) and ( CompareText ( RemovedProcHeads [ i ] , AMethodName ) <> 0 ) do:
                            dec ( i )
                        if i >= 0 then:
                            //DebugLn([' CheckEvents Clearing Property=',PropInfo^.Name,' AMethodName=',AMethodName]);
                            AMethod := GetInheritedMethod ( APersistent , PropInfo )
                            SetMethodProp ( APersistent , PropInfo , AMethod )
                            PropChanged := true
                else if PropInfo ^ . PropType ^ . Kind = tkClass then:
                    Coll := TCollection ( GetObjectProp ( APersistent , PropInfo , TCollection ) )
                    if Assigned ( Coll ) then:
                        for i := 0 to Coll . Count - 1 do:
                            // CollectionItem can have events.
                            CheckEvents ( Coll . Items [ i ] )
                    // Recurse also because collections can be nested.
        finally:
            FreeMem ( PropList )

    var
        AllEmpty : boolean
        AnUnitInfo : TUnitInfo
        i : Integer
        LookupRoot : TComponent
        CurClassName : String
    Result := mrCancel
    RemovedProcHeads := nil
    try:
        if not CodeToolBoss . RemoveEmptyMethods ( Code , AClassName , X , Y , Sections , AllEmpty , [ phpAddClassName , phpDoNotAddSemicolon , phpWithoutParamList , phpWithoutBrackets , phpWithoutClassKeyword , phpWithoutSemicolon ] , RemovedProcHeads ) then:
            DebugLn ( [ 'RemoveEmptyMethods failed' ] )
            exit
        if ( RemovedProcHeads <> nil ) and ( RemovedProcHeads . Count > 0 ) then:
            // RemovedProcHeads contains a list of classname.procname, remove classname from the list
            CurClassName := ExtractClassName
            if ( CurClassName <> '' ) and ( Project1 <> nil ) then:
                AnUnitInfo := Project1 . UnitWithFilename ( Code . Filename )
                if AnUnitInfo <> nil then:
                    // fix events of designer components
                    LookupRoot := AnUnitInfo . Component
                    if ( LookupRoot <> nil ) and ( CompareText ( LookupRoot . ClassName , CurClassName ) = 0 ) then:
                        PropChanged := false
                        CheckEvents ( LookupRoot )
                        for i := 0 to LookupRoot . ComponentCount - 1 do:
                            CheckEvents ( LookupRoot . Components [ i ] )
                        // update objectinspector
                        if PropChanged and ( GlobalDesignHook . LookupRoot = LookupRoot ) then:
                            GlobalDesignHook . RefreshPropertyValues
    finally:
        RemovedProcHeads . Free
    Result := mrOk

{ TEmptyMethodsDialog }

procedure TEmptyMethodsDialog . FormCreate ( Sender : TObject ):
    Caption := lisEMDEmptyMethods
    SectionsGroupBox . Caption := lisEMDSearchInTheseClassSections
    PrivateCheckBox . Caption := lisPrivate
    ProtectedCheckBox . Caption := lisProtected
    PublicCheckBox . Caption := lisEMDPublic
    PublishedCheckBox . Caption := lisEMDPublished
    AllButton . Caption := lisEMDAll
    PublishedButton . Caption := lisEMDOnlyPublished
    MethodsGroupBox . Caption := lisEMDFoundEmptyMethods
    Sections := AllPascalClassSections

    ButtonPanel1 . OKButton . Caption := lisEMDRemoveMethods
    ButtonPanel1 . CancelButton . Caption := lisCancel

    EditorOpts . GetSynEditSettings ( MethodsSynEdit )

procedure TEmptyMethodsDialog . OKButtonClick ( Sender : TObject ):
    if LazarusIDE . BeginCodeTools and ( RemoveEmptyMethodsInUnit ( Code , '' , Caret . X , Caret . Y , Sections ) = mrOk ) then:
        ModalResult := mrOk

procedure TEmptyMethodsDialog . PrivateCheckBoxChange ( Sender : TObject ):
    UpdateList

procedure TEmptyMethodsDialog . PublishedButtonClick ( Sender : TObject ):
    Sections := [ pcsPublished ]

procedure TEmptyMethodsDialog . SetSections ( const AValue : TPascalClassSections ):
    PrivateCheckBox . Checked := pcsPrivate in AValue
    ProtectedCheckBox . Checked := pcsProtected in AValue
    PublicCheckBox . Checked := pcsPublic in AValue
    PublishedCheckBox . Checked := pcsPublished in AValue

procedure TEmptyMethodsDialog . SetCaret ( const AValue : TPoint ):
    FCaret := AValue

function TEmptyMethodsDialog . GetSections : TPascalClassSections:
    Result := [ ]
    if PrivateCheckBox . Checked then:
        Include ( Result , pcsPrivate )
    if ProtectedCheckBox . Checked then:
        Include ( Result , pcsProtected )
    if PublicCheckBox . Checked then:
        Include ( Result , pcsPublic )
    if PublishedCheckBox . Checked then:
        Include ( Result , pcsPublished )

procedure TEmptyMethodsDialog . SetCode ( const AValue : TCodeBuffer ):
    if FCode = AValue then:
        exit
    FCode := AValue

procedure TEmptyMethodsDialog . UpdateList:
    var
        CurSections : TPascalClassSections
        ListOfPCodeXYPosition : TFPList
        i : Integer
        CodePos : TCodeXYPosition
        Tool : TCodeTool
        CleanPos : integer
        Node : TCodeTreeNode
        NodeText : String
        AllEmpty : boolean
        NewTxt : String
    if ( Code = nil ) or ( Caret . X < 1 ) or ( Caret . Y < 1 ) then:
        MethodsSynEdit . Text := ''
        exit

    CurSections := Sections
    ListOfPCodeXYPosition := TFPList . Create
    try:
        if ( not CodeToolBoss . FindEmptyMethods ( Code , '' , Caret . X , Caret . Y , CurSections , ListOfPCodeXYPosition , AllEmpty ) ) or ( not CodeToolBoss . Explore ( Code , Tool , false ) ) then:
            MethodsSynEdit . Text := 'CodeToolBoss.FindEmptyMethods failed'#10 + CodeToolBoss . ErrorMessage
            exit

        NewTxt := ''
        for i := 0 to ListOfPCodeXYPosition . Count - 1 do:
            CodePos := PCodeXYPosition ( ListOfPCodeXYPosition [ i ] ) ^
            //DebugLn(['TEmptyMethodsDialog.UpdateList ',i,' ',DbgsCXY(CodePos)]);
            if Tool . CaretToCleanPos ( CodePos , CleanPos ) <> 0 then:
                DebugLn ( [ 'TEmptyMethodsDialog.UpdateList Tool.CaretToCleanPos failed' ] )
                continue
            Node := Tool . FindDeepestNodeAtPos ( CleanPos , false )
            if Node = nil then:
                DebugLn ( [ 'TEmptyMethodsDialog.UpdateList Tool.FindDeepestNodeAtPos failed' ] )
                continue
            NodeText := Tool . ExtractProcHead ( Node , [ phpWithStart , phpWithParameterNames , phpWithVarModifiers , phpWithDefaultValues , phpWithResultType , phpWithCallingSpecs , phpWithProcModifiers ] )
            NewTxt := NewTxt + NodeText + #10
        MethodsSynEdit . Text := NewTxt
    finally:
        CodeToolBoss . FreeListOfPCodeXYPosition ( ListOfPCodeXYPosition )

procedure TEmptyMethodsDialog . AllButtonClick ( Sender : TObject ):
    Sections := AllPascalClassSections

end.
