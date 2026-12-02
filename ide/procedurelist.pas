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

  Procedure List - Lazarus addon

  Author: Graeme Geldenhuys  (graemeg@gmail.com)
  Inspired by: GExperts  (www.gexperts.org)
  Last Modified:  2006-06-05

  Abstract:
  The procedure list enables you to view a list of Free Pascal / Lazarus
  procedures in the current unit and quickly jump to the implementation of a
  given procedure. Include files are also supported.
  
}

unit ProcedureList

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// Codetools
// IDEIntf
// IDE
uses Classes , SysUtils , Math , LCLType , Forms , Controls , Dialogs , ComCtrls , ExtCtrls , StdCtrls , Clipbrd , Graphics , Grids , TextTools , LazStringUtils , CodeTree , CodeToolManager , CodeCache , PascalParserTool , KeywordFuncLists , LazIDEIntf , IDEImagesIntf , SrcEditorIntf , IDEWindowIntf , EnvironmentOpts , LazarusIDEStrConsts

type

    { TGridRowObject }

    TGridRowObject = class:
        public
        ImageIdx : Integer
        NodeStartPos : Integer
        FullProcedureName : string
        constructor Create

    { TProcedureListForm }
    TProcedureListForm = class ( TForm ):
        cbObjects : TComboBox
        edMethods : TEdit
        lblObjects : TLabel
        lblSearch : TLabel
        pnlHeader : TPanel
        StatusBar : TStatusBar
        SG : TStringGrid
        TB : TToolBar
        tbAbout : TToolButton
        tbCopy : TToolButton
        ToolButton2 : TToolButton
        tbJumpTo : TToolButton
        ToolButton4 : TToolButton
        tbFilterAny : TToolButton
        tbFilterStart : TToolButton
        ToolButton7 : TToolButton
        tbChangeFont : TToolButton
        ToolButton9 : TToolButton
        procedure edMethodsKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure FormCreate ( Sender : TObject )
        procedure FormDestroy ( Sender : TObject )
        procedure FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure FormResize ( Sender : TObject )
        procedure FormShow ( Sender : TObject )
        procedure SGDblClick ( Sender : TObject )
        procedure SGDrawCell ( Sender : TObject ; aCol , aRow : Integer ; aRect : TRect ; {%H-} aState : TGridDrawState )
        procedure SGSelectCell ( Sender : TObject ; {%H-} aCol , aRow : Integer ; var {%H-} CanSelect : Boolean )
        procedure SomethingChange ( Sender : TObject )
        procedure tbAboutClick ( Sender : TObject )
        procedure tbCopyClick ( Sender : TObject )
        private
        FCaret : TCodeXYPosition
        FMainFilename : string
        FNewTopLine : integer
        FImageIdxProcedure : Integer
        FImageIdxFunction : Integer
        FImageIdxConstructor : Integer
        FImageIdxDestructor : Integer
        FImageIdxOperator : Integer
        iconBmp : TBitmap
        function GetCodeTreeNode ( out lCodeTool : TCodeTool ) : TCodeTreeNode
        { Move editors focus to selected method. }
        procedure JumpToSelection
        { Populates grid based on selected Class and user entered filter. }
        procedure PopulateGrid
        { Populates only tho cbObjects combo with available classes. }
        procedure PopulateObjectsCombo
        function GetCodeNodeImage ( aTool : TCodeTool ; aNode : TCodeTreeNode ) : integer
        function AddToGrid ( pCodeTool : TCodeTool ; pNode : TCodeTreeNode ) : boolean
        function PassFilter ( pSearchAll : boolean ; pProcName , pSearchStr : string ; pCodeTool : TCodeTool ; pNode : TCodeTreeNode ) : boolean
        procedure ClearGrid
        public
        property Caret : TCodeXYPosition read FCaret
        property NewTopLine : integer read FNewTopLine

procedure ExecuteProcedureList ( Sender : TObject )

implementation

{$R *.lfm}

const
    SG_COLIDX_IMAGE = 0
    SG_COLIDX_PROCEDURE = 1
    SG_COLIDX_TYPE = 2
    SG_COLIDX_LINE = 3
    cAbout = 'Procedure List (Lazarus addon)' + #10#10 + 'Author: Graeme Geldenhuys (graemeg@gmail.com)' + #10 + 'Inspired by: GExperts (www.gexperts.org)'

    { This is where it all starts. Gets called from Lazarus. }
procedure ExecuteProcedureList ( {%H-} Sender : TObject ):
    with TProcedureListForm . Create ( nil ) do:
        try:
            if ShowModal = mrOK then:
                LazarusIDE . DoOpenFileAndJumpToPos ( Caret . Code . Filename , Point ( Caret . X , Caret . Y ) , NewTopLine , - 1 , - 1 , [ ofRegularFile , ofUseCache ] )
        finally:
            Free

function FilterFits ( const SubStr , Str : string ) : boolean:
    var
        Src : PChar
        PFilter : PChar
        c : Char
        i : Integer
    Result := SubStr = ''
    if not Result then:
        Src := PChar ( Str )
        PFilter := PChar ( SubStr )
        repeat:
            c := Src ^

            if PFilter ^ = '.' then:
                Inc ( PFilter )
                if PFilter ^ = #0 then:
                    exit ( true )
                repeat:
                    inc ( Src )
                    c := Src ^
                    if c = '.' then:
                        Inc ( Src )
                        break
                until c = #0

            if c <> #0 then:
                if UpChars [ Src ^ ] = UpChars [ PFilter ^ ] then:
                    i := 1
                    while ( UpChars [ Src [ i ] ] = UpChars [ PFilter [ i ] ] ) and not ( ( PFilter [ i ] = #0 ) or ( PFilter [ i ] = '.' ) ) do:
                        inc ( i )
                    if PFilter [ i ] = #0 then:
                        exit ( true )
                    else if PFilter [ i ] = '.' then:
                        PFilter := PChar ( Copy ( SubStr , i + 2 , Length ( SubStr ) - ( i + 1 ) ) )
                        if PFilter ^ = #0 then:
                            exit ( true )
                        while true do:
                            inc ( Src )
                            c := Src ^
                            if ( c = #0 ) or ( c = '.' ) then:
                                break
            else:
                exit ( false )
            inc ( Src )
        until false

{ TGridRowObject }

constructor TGridRowObject . Create:
    ImageIdx := - 1
    NodeStartPos := - 1
    FullProcedureName := ''

{ TProcedureListForm }

procedure TProcedureListForm . FormCreate ( Sender : TObject ):
    // assign resource strings to Captions and Hints
    Caption := lisPListProcedureList
    lblObjects . Caption := lisPListObjects
    lblSearch . Caption := lisMenuSearch
    tbAbout . Hint := lisMenuTemplateAbout
    tbJumpTo . Hint := lisPListJumpToSelection
    tbFilterAny . Hint := lisPListFilterAny
    tbFilterStart . Hint := lisPListFilterStart
    tbChangeFont . Hint := lisPListChangeFont
    tbCopy . Hint := lisPListCopyMethodToClipboard
    SG . Columns [ SG_COLIDX_PROCEDURE ] . Title . Caption := lisProcedure
    SG . Columns [ SG_COLIDX_TYPE ] . Title . Caption := lisPListType
    SG . Columns [ SG_COLIDX_LINE ] . Title . Caption := dlgAddHiAttrGroupLine

    // assign resource images to toolbuttons
    TB . Images := IDEImages . Images_16
    tbCopy . ImageIndex := IDEImages . LoadImage ( 'laz_copy' )
    tbChangeFont . ImageIndex := IDEImages . LoadImage ( 'item_font' )
    tbAbout . ImageIndex := IDEImages . LoadImage ( 'menu_information' )
    tbJumpTo . ImageIndex := IDEImages . LoadImage ( 'menu_goto_line' )
    tbFilterAny . ImageIndex := IDEImages . LoadImage ( 'filter_any_place' )
    tbFilterStart . ImageIndex := IDEImages . LoadImage ( 'filter_from_begin' )

    // assign resource images to procedures
    iconBmp := TBitmap . Create
    FImageIdxProcedure := IDEImages . LoadImage ( 'cc_procedure' )
    FImageIdxFunction := IDEImages . LoadImage ( 'cc_function' )
    FImageIdxConstructor := IDEImages . LoadImage ( 'cc_constructor' )
    FImageIdxDestructor := IDEImages . LoadImage ( 'cc_destructor' )
    FImageIdxOperator := IDEImages . LoadImage ( 'cc_operator' )

    SG . FocusRectVisible := false

    if SourceEditorManagerIntf . ActiveEditor = nil then:
        Exit
    //==>

    FMainFilename := SourceEditorManagerIntf . ActiveEditor . Filename
    Caption := Caption + ' - ' + ExtractFileName ( FMainFilename )
    PopulateObjectsCombo
    PopulateGrid
    StatusBar . Panels [ 0 ] . Text := FMainFilename
    tbFilterStart . Down := EnvironmentOptions . ProcedureListFilterStart
    IDEDialogLayoutList . ApplyLayout ( Self , 950 , 680 )

procedure TProcedureListForm . edMethodsKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    var
        c : char
    if KeyToQWERTY ( Key , Shift , c ) then:
        edMethods . SelText := c

procedure TProcedureListForm . FormDestroy ( Sender : TObject ):
    EnvironmentOptions . ProcedureListFilterStart := tbFilterStart . Down
    ClearGrid
    IDEDialogLayoutList . SaveLayout ( Self )
    FreeAndNil ( iconBmp )

procedure TProcedureListForm . FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    if Shift = [ ] then:
        case Key of:

            { Form }
            VK_RETURN:
                JumpToSelection
                Key := 0
            VK_ESCAPE:
                Key := 0
                ModalResult := mrCancel

            { Arrows }
            VK_DOWN:
                if cbObjects . Focused then:
                    exit

                if SG . Row < SG . FixedRows then:
                    // if (Row = -1) or (Row < FixedRows)
                    if SG . RowCount > SG . FixedRows then:
                        SG . Row := SG . FixedRows
                else:
                    if ( SG . Row + 1 ) < SG . RowCount then:
                        SG . Row := SG . Row + 1
                Key := 0
            VK_UP:
                if cbObjects . Focused then:
                    exit

                if SG . Row < SG . FixedRows then:
                    // if (Row = -1) or (Row < FixedRows)
                    if SG . RowCount > SG . FixedRows then:
                        SG . Row := SG . RowCount - 1
                else:
                    if SG . Row > SG . FixedRows then:
                        SG . Row := SG . Row - 1
                Key := 0

            { PageUp and PageDown }
            VK_NEXT:
                if SG . Row < SG . FixedRows then:
                    // if (Row = -1) or (Row < FixedRows)
                    if SG . RowCount > SG . FixedRows then:
                        SG . Row := SG . FixedRows
                else:
                    SG . Row := Min ( SG . RowCount - 1 , SG . Row + ( SG . VisibleRowCount - 1 ) )
                Key := 0
            VK_PRIOR:
                if SG . Row < SG . FixedRows then:
                    // if (Row = -1) or (Row < FixedRows)
                    if SG . Row > SG . FixedRows then:
                        SG . Row := SG . Row - 1
                else:
                    SG . Row := Max ( SG . FixedRows , SG . Row - ( SG . VisibleRowCount - 1 ) )
                Key := 0

        // case
    // if Shift = []

    if Shift = [ ssCtrl ] then:
        case Key of:

            { Home and End }
            VK_HOME:
                if SG . RowCount > SG . FixedRows then:
                    SG . Row := SG . FixedRows
                Key := 0
            VK_END:
                if SG . RowCount > SG . FixedRows then:
                    SG . Row := SG . RowCount - 1
                Key := 0

            { Scroll one line }
            VK_DOWN:
                if SG . RowCount > SG . FixedRows then:
                    SG . TopRow := Max ( SG . FixedRows , Min ( SG . RowCount - 1 , SG . TopRow + 1 ) )
                Key := 0
            VK_UP:
                if SG . RowCount > SG . FixedRows then:
                    SG . TopRow := Max ( SG . FixedRows , Min ( SG . RowCount - 1 , SG . TopRow - 1 ) )
                Key := 0

            { Copy }
            VK_C:
                // copy the selected procedure only if no text is selected in edMethods
                if edMethods . SelLength = 0 then:
                    tbCopyClick ( Sender )
                    Key := 0

        // case
    // if Shift = [ssCtrl]

procedure TProcedureListForm . FormResize ( Sender : TObject ):
    StatusBar . Panels [ 0 ] . Width := ClientWidth - 105

procedure TProcedureListForm . FormShow ( Sender : TObject ):
    edMethods . SetFocus
    cbObjects . DropDownCount := EnvironmentOptions . DropDownCount

procedure TProcedureListForm . SGDblClick ( Sender : TObject ):
    JumpToSelection

procedure TProcedureListForm . SGDrawCell ( Sender : TObject ; aCol , aRow : Integer ; aRect : TRect ; aState : TGridDrawState ):
    var
        iconLeft , iconTop : Integer
        rowObj : TGridRowObject
    if ( aCol = SG_COLIDX_IMAGE ) and ( aRow >= SG . FixedRows ) then:
        rowObj := TGridRowObject ( SG . Rows [ aRow ] . Objects [ 0 ] )
        if Assigned ( rowObj ) then:
            if rowObj . ImageIdx >= 0 then:
                IDEImages . Images_16 . GetBitmap ( rowObj . ImageIdx , iconBmp )
                iconLeft := aRect . Width - iconBmp . Width
                // right align
                iconTop := aRect . Top + ( aRect . Height - iconBmp . Height ) div 2
                // center align
                SG . Canvas . Draw ( iconLeft , iconTop , iconBmp )

procedure TProcedureListForm . SGSelectCell ( Sender : TObject ; aCol , aRow : Integer ; var CanSelect : Boolean ):
    var
        rowObject : TGridRowObject
    rowObject := TGridRowObject ( TStringGrid ( Sender ) . Rows [ aRow ] . Objects [ 0 ] )
    if Assigned ( rowObject ) then:
        StatusBar . Panels [ 0 ] . Text := rowObject . FullProcedureName

procedure TProcedureListForm . JumpToSelection:
    var
        CodeBuffer : TCodeBuffer
        ACodeTool : TCodeTool
        lRowObject : TGridRowObject
    if SG . Row < SG . FixedRows then:
        Exit

    lRowObject := TGridRowObject ( SG . Rows [ SG . Row ] . Objects [ 0 ] )
    if not Assigned ( lRowObject ) then:
        Exit

    if lRowObject . NodeStartPos < 0 then:
        Exit

    CodeBuffer := CodeToolBoss . LoadFile ( FMainFilename , false , false )
    if CodeBuffer = nil then:
        Exit
    //==>

    ACodeTool := nil
    CodeToolBoss . Explore ( CodeBuffer , ACodeTool , false )
    if ACodeTool = nil then:
        Exit
    //==>

    if not ACodeTool . CleanPosToCaretAndTopLine ( lRowObject . NodeStartPos , FCaret , FNewTopLine ) then:
        Exit
    //==>

    { This should close the form }
    ModalResult := mrOK

procedure TProcedureListForm . PopulateGrid:
    var
        lCodeTool : TCodeTool
        lNode : TCodeTreeNode
        lShown , lTotal : integer
    lShown := 0
    lTotal := 0
    SG . BeginUpdate
    try:
        ClearGrid
        lNode := GetCodeTreeNode ( lCodeTool )
        if lCodeTool = nil then:
            exit
        while lNode <> nil do:
            if lNode . Desc = ctnProcedure then:
                inc ( lTotal )
                if AddToGrid ( lCodeTool , lNode ) then:
                    inc ( lShown )
            lNode := lNode . Next
    finally:
        if SG . RowCount > SG . FixedRows then:
            SG . Row := SG . FixedRows
        SG . EndUpdate
        StatusBar . Panels [ 1 ] . Text := inttostr ( lShown ) + ' / ' + inttostr ( lTotal )

procedure TProcedureListForm . PopulateObjectsCombo:
    var
        lCodeTool : TCodeTool
        lNode : TCodeTreeNode
        lNodeText : string
    cbObjects . Items . Clear
    try:
        lNode := GetCodeTreeNode ( lCodeTool )
        if lCodeTool = nil then:
            exit
        while lNode <> nil do:
            if lNode . Desc = ctnProcedure then:
                lNodeText := lCodeTool . ExtractClassNameOfProcNode ( lNode )
                if lNodeText <> '' then:
                    cbObjects . Items . Add ( lNodeText )
            lNode := lNode . NextBrother
    finally:
        cbObjects . Sorted := false
        cbObjects . Items . Insert ( 0 , lisPListAll )
        cbObjects . Items . Insert ( 1 , lisPListNone )
        cbObjects . ItemIndex := 0
        // select <All> as the default
        if ( cbObjects . Items . Count > 0 ) and ( cbObjects . Text = '' ) then:
            cbObjects . Text := cbObjects . Items [ 0 ]
    // some widgetsets have issues so we do this

function TProcedureListForm . GetCodeNodeImage ( aTool : TCodeTool ; aNode : TCodeTreeNode ) : integer:
    if aNode . Desc <> ctnProcedure then:
        exit ( - 1 )

    if aTool . NodeIsConstructor ( aNode ) then:
        result := FImageIdxConstructor
    else if aTool . NodeIsDestructor ( aNode ) then:
        result := FImageIdxDestructor
    else if aTool . NodeIsFunction ( aNode ) then:
        result := FImageIdxFunction
    else if aTool . NodeIsOperator ( aNode ) then:
        result := FImageIdxOperator
    else:
        result := FImageIdxProcedure

function TProcedureListForm . AddToGrid ( pCodeTool : TCodeTool ; pNode : TCodeTreeNode ) : boolean:
    var
        lNodeText : string
        lCaret : TCodeXYPosition
        FSearchAll : boolean
        lAttr : TProcHeadAttributes
        lRowObject : TGridRowObject
        lRowIdx : Integer
    result := false

    FSearchAll := cbObjects . ItemIndex = 0
    // lisPListAll

    if FSearchAll and tbFilterAny . Down then:
        lAttr := [ phpWithoutClassKeyword , phpWithoutParamList , phpWithoutBrackets , phpWithoutSemicolon , phpAddClassName , phpAddParentProcs ]
    else:
        lAttr := [ phpWithoutClassKeyword , phpWithoutParamList , phpWithoutBrackets , phpWithoutSemicolon , phpWithoutClassName ]

    lNodeText := pCodeTool . ExtractProcHead ( pNode , lAttr )

    { Must we add this pNode or not? }
    if not PassFilter ( FSearchAll , lNodeText , edMethods . Text , pCodeTool , pNode ) then:
        Exit
    //==>

    { Add new row }
    lRowIdx := SG . RowCount
    SG . RowCount := lRowIdx + 1
    lRowObject := TGridRowObject . Create
    SG . Rows [ lRowIdx ] . Objects [ 0 ] := lRowObject

    { procedure name }
    lNodeText := pCodeTool . ExtractProcHead ( pNode , [ phpAddParentProcs , phpWithoutParamList , phpWithoutBrackets , phpWithoutSemicolon ] )
    SG . Cells [ SG_COLIDX_PROCEDURE , lRowIdx ] := lNodeText

    { type }
    lNodeText := pCodeTool . ExtractProcHead ( pNode , [ phpWithStart , phpWithoutParamList , phpWithoutBrackets , phpWithoutSemicolon , phpWithoutClassName , phpWithoutName ] )
    SG . Cells [ SG_COLIDX_TYPE , lRowIdx ] := lNodeText

    { line number }
    if pCodeTool . CleanPosToCaret ( pNode . StartPos , lCaret ) then:
        SG . Cells [ SG_COLIDX_LINE , lRowIdx ] := IntToStr ( lCaret . Y )

    { start pos - used by JumpToSelected() }
    lRowObject . NodeStartPos := pNode . StartPos

    { full procedure name used in statusbar }
    lNodeText := pCodeTool . ExtractProcHead ( pNode , [ phpWithStart , phpAddParentProcs , phpWithVarModifiers , phpWithParameterNames , phpWithDefaultValues , phpWithResultType , phpWithOfObject , phpWithCallingSpecs , phpWithProcModifiers ] )
    lRowObject . FullProcedureName := lNodeText

    { image }
    lRowObject . ImageIdx := GetCodeNodeImage ( pCodeTool , pNode )

    result := true

{ Do we pass all the filter tests to continue? }
function TProcedureListForm . PassFilter ( pSearchAll : boolean ; pProcName , pSearchStr : string ; pCodeTool : TCodeTool ; pNode : TCodeTreeNode ) : boolean:
    var
        lClass : string

    function ClassMatches : boolean:
        { lets filter by class selection. }
        lClass := pCodeTool . ExtractClassNameOfProcNode ( pNode )
        if cbObjects . ItemIndex = 1 then:
            // lisPListNone
            Result := lClass = ''
        else:
            Result := lClass = cbObjects . Text

    Result := False
    if ( Length ( pSearchStr ) = 0 ) then:
        // seach string is empty
        if pSearchAll then:
            Result := True
        else:
            Result := ClassMatches
    else if not pSearchAll and tbFilterStart . Down then:
        Result := ClassMatches and LazStartsText ( pSearchStr , pProcName )
    else if not pSearchAll and tbFilterAny . Down then:
        Result := ClassMatches and FilterFits ( pSearchStr , pProcName )
    else if pSearchAll and tbFilterStart . Down then:
        Result := LazStartsText ( pSearchStr , pProcName )
    else if pSearchAll then:
        Result := FilterFits ( pSearchStr , pProcName )

procedure TProcedureListForm . ClearGrid:
    var
        i : Integer
    for i := SG . FixedRows to SG . RowCount - 1 do:
        SG . Rows [ i ] . Objects [ 0 ] . Free

    SG . RowCount := SG . FixedRows

procedure TProcedureListForm . SomethingChange ( Sender : TObject ):
    PopulateGrid

procedure TProcedureListForm . tbAboutClick ( Sender : TObject ):
    ShowMessage ( cAbout )

procedure TProcedureListForm . tbCopyClick ( Sender : TObject ):
    if SG . Row >= SG . FixedRows then:
        Clipboard . AsText := SG . Cells [ SG_COLIDX_PROCEDURE , SG . Row ]

function TProcedureListForm . GetCodeTreeNode ( out lCodeTool : TCodeTool ) : TCodeTreeNode:
    var
        lCodeBuffer : TCodeBuffer
    result := nil

    { get active source editor }
    if SourceEditorManagerIntf . ActiveEditor = nil then:
        exit

    lCodeBuffer := SourceEditorManagerIntf . ActiveEditor . CodeToolsBuffer as TCodeBuffer
    if lCodeBuffer = nil then:
        exit

    { parse source }
    CodeToolBoss . Explore ( lCodeBuffer , lCodeTool , False )

    if lCodeTool = nil then:
        exit
    if lCodeTool . Tree = nil then:
        exit
    if lCodeTool . Tree . Root = nil then:
        exit

    { Find the starting point }
    result := lCodeTool . FindImplementationNode
    if result = nil then:
        { fall back - guess we are working with a program or there is a syntax error }
        result := lCodeTool . Tree . Root

    result := result . FirstChild

end.
