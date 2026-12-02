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
    A dialog for adding and editing code templates

}
unit CodeTemplatesDlg

{$mode objfpc}
{$H+}

interface

// LCL
// LazUtils
// synedit
// codetools
// IdeConfig
// IDEIntf
// IDE
uses Classes , SysUtils , RegExpr , Forms , Controls , Dialogs , ClipBrd , StdCtrls , ExtCtrls , Menus , ButtonPanel , EditBtn , LCLType , FileUtil , LazFileUtils , LazLoggerBase , LazStringUtils , LazUtilities , LazTracer , LazUTF8 , SynEdit , SynHighlighterPas , SynEditAutoComplete , SynEditTypes , CodeToolManager , CodeCache , KeywordFuncLists , BasicCodeTools , PascalParserTool , IdeConfStrConsts , SrcEditorIntf , MenuIntf , IDEWindowIntf , LazIDEIntf , IDEDialogs , IdeIntfStrConsts , LazarusIDEStrConsts , EditorOptions , CodeMacroSelect , CodeMacroPrompt

type
    TAutoCompleteOption = ( acoLineBreak , acoSpace , acoTab , acoWordEnd , acoIgnoreForSelection , acoRemoveChar )

const
    // do not add the typed character
    AutoCompleteOptionNames : array [ TAutoCompleteOption ] of shortstring = ( 'AutoOnLineBreak' , 'AutoOnSpace' , 'AutoOnTab' , 'AutoOnWordEnd' , 'IgnoreForSelection' , 'RemoveChar' )

type

    { TCodeTemplateDialog }

    TCodeTemplateDialog = class ( TForm ):
        AddButton : TButton
        ASynPasSyn : TSynFreePascalSyn
        AutoOnOptionsCheckGroup : TCheckGroup
        ButtonPanel : TButtonPanel
        EditTemplateGroupBox : TGroupBox
        FilenameEdit : TFileNameEdit
        InsertMacroButton : TButton
        KeepSubIndentCheckBox : TCheckBox
        OptionsPanel : TPanel
        ControlPanel : TPanel
        Splitter1 : TSplitter
        UseMacrosCheckBox : TCheckBox
        RenameButton : TButton
        DeleteButton : TButton
        TemplateListBox : TListBox
        TemplateSynEdit : TSynEdit
        TemplatesGroupBox : TGroupBox
        FilenameGroupBox : TGroupBox
        MainPopupMenu : TPopupMenu
        procedure AddButtonClick ( Sender : TObject )
        procedure DeleteButtonClick ( Sender : TObject )
        procedure FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState )
        procedure FormShow ( Sender : TObject )
        procedure RenameButtonClick ( Sender : TObject )
        procedure FormClose ( Sender : TObject ; var {%H-} CloseAction : TCloseAction )
        procedure FormCreate ( Sender : TObject )
        procedure InsertMacroButtonClick ( Sender : TObject )
        procedure OkButtonClick ( Sender : TObject )
        procedure TemplateListBoxSelectionChange ( Sender : TObject ; {%H-} User : boolean )
        procedure UseMacrosCheckBoxChange ( Sender : TObject )
        private
        SynAutoComplete : TSynEditAutoComplete
        LastTemplate : integer
        procedure CopyMenuItem ( Sender : TObject )
        procedure CutMenuItem ( Sender : TObject )
        procedure InsertMacroMenuItem ( Sender : TObject )
        procedure PasteMenuItem ( Sender : TObject )
        procedure BuildPopupMenu
        procedure DoInsertMacro
        public
        procedure FillCodeTemplateListBox
        procedure ShowCurCodeTemplate
        procedure SaveCurCodeTemplate

    { TLazCodeMacros }

    TLazCodeMacros = class ( TIDECodeMacros ):
        private
        FItems : TFPList
        // list of TIDECodeMacro
        protected
        function GetItems ( Index : integer ) : TIDECodeMacro; override;
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear
        property Items [ Index : integer ] : TIDECodeMacro read GetItems
        default
        function Count : integer; override;
        function Add ( Macro : TIDECodeMacro ) : integer; override;
        function FindByName ( const AName : string ) : TIDECodeMacro; override;
        function CreateUniqueName ( const AName : string ) : string; override;

function ShowCodeTemplateDialog : TModalResult

function AddCodeTemplate ( ASynAutoComplete : TSynEditAutoComplete ; var AToken , AComment : string ) : TModalResult
function EditCodeTemplate ( ASynAutoComplete : TSynEditAutoComplete ; AIndex : integer ) : TModalResult

procedure CreateStandardCodeMacros

// standard code macros
function CodeMacroUpper ( const Parameter : string ; {%H-} InteractiveValue : TPersistent ; {%H-} SrcEdit : TSourceEditorInterface ; var Value , {%H-} ErrorMsg : string ) : boolean
function CodeMacroLower ( const Parameter : string ; {%H-} InteractiveValue : TPersistent ; {%H-} SrcEdit : TSourceEditorInterface ; var Value , {%H-} ErrorMsg : string ) : boolean
function CodeMacroPaste ( const {%H-} Parameter : string ; {%H-} InteractiveValue : TPersistent ; {%H-} SrcEdit : TSourceEditorInterface ; var Value , {%H-} ErrorMsg : string ) : boolean
function CodeMacroProcedureHead ( const Parameter : string ; {%H-} InteractiveValue : TPersistent ; SrcEdit : TSourceEditorInterface ; var Value , ErrorMsg : string ) : boolean
function CodeMacroProcedureName ( const {%H-} Parameter : string ; InteractiveValue : TPersistent ; SrcEdit : TSourceEditorInterface ; var Value , ErrorMsg : string ) : boolean
function CodeMacroDate ( const Parameter : string ; {%H-} InteractiveValue : TPersistent ; {%H-} SrcEdit : TSourceEditorInterface ; var Value , {%H-} ErrorMsg : string ) : boolean
function CodeMacroTime ( const Parameter : string ; {%H-} InteractiveValue : TPersistent ; {%H-} SrcEdit : TSourceEditorInterface ; var Value , {%H-} ErrorMsg : string ) : boolean
function CodeMacroDateTime ( const Parameter : string ; {%H-} InteractiveValue : TPersistent ; {%H-} SrcEdit : TSourceEditorInterface ; var Value , {%H-} ErrorMsg : string ) : boolean
function CodeMacroAddMissingEnd ( const {%H-} Parameter : string ; {%H-} InteractiveValue : TPersistent ; SrcEdit : TSourceEditorInterface ; var Value , {%H-} ErrorMsg : string ) : boolean
function CodeMacroAddSemicolon ( const {%H-} Parameter : string ; {%H-} InteractiveValue : TPersistent ; SrcEdit : TSourceEditorInterface ; var Value , {%H-} ErrorMsg : string ) : boolean
function CodeMacroOfAll ( const {%H-} Parameter : string ; {%H-} InteractiveValue : TPersistent ; SrcEdit : TSourceEditorInterface ; var Value , ErrorMsg : string ) : boolean
function CodeMacroPrevWord ( const Parameter : string ; {%H-} InteractiveValue : TPersistent ; SrcEdit : TSourceEditorInterface ; var Value , {%H-} ErrorMsg : string ) : boolean
function CodeMacroWordAtCursor ( const {%H-} Parameter : string ; {%H-} InteractiveValue : TPersistent ; SrcEdit : TSourceEditorInterface ; var Value , {%H-} ErrorMsg : string ) : boolean

const
    CodeTemplatesMenuRootName = 'CodeTemplates'

var
    CodeTemplateCopyIDEMenuCommand : TIDEMenuCommand
    CodeTemplateCutIDEMenuCommand : TIDEMenuCommand
    CodeTemplatePasteIDEMenuCommand : TIDEMenuCommand
    CodeTemplateInsertMacroIDEMenuCommand : TIDEMenuCommand

procedure RegisterStandardCodeTemplatesMenuItems

implementation

{$R *.lfm}

function ShowCodeTemplateDialog : TModalResult:
    var
        CodeTemplateDialog : TCodeTemplateDialog
    CodeTemplateDialog := TCodeTemplateDialog . Create ( nil )
    Result := CodeTemplateDialog . ShowModal
    CodeTemplateDialog . Free

function IsCodeTemplateOk ( ASynAutoComplete : TSynEditAutoComplete ; const AToken : string ; ASkipExistCheck : boolean = false ) : boolean:
    var
        i : integer
    result := true

    // empty
    if AToken = '' then:
        IDEMessageDialog ( lisCodeTemplError , lisCodeTemplErrorEmptyName , mtError , [ mbOK ] )
        exit ( false )

    // exists
    if not ASkipExistCheck then:
        if ASynAutoComplete . CodeTemplates . ByKey ( AToken ) <> Nil then:
            IDEMessageDialog ( lisCodeTemplError , lisCodeTemplErrorAlreadyExists , mtError , [ mbOK ] )
            exit ( false )

    // first symbol
    if AToken [ 1 ] in [ '0' .. '9' ] then:
        result := false

    // all symbols
    i := 1
    while ( i <= length ( AToken ) ) and ( result = true ) do:
        if not ( AToken [ i ] in [ '0' .. '9' , 'A' .. 'Z' , 'a' .. 'z' , '_' ] ) then:
            result := false
        inc ( i )

    if result = false then:
        IDEMessageDialog ( lisCodeTemplError , lisCodeTemplErrorInvalidName , mtError , [ mbOK ] )

function AddCodeTemplate ( ASynAutoComplete : TSynEditAutoComplete ; var AToken , AComment : string ) : TModalResult:
    var
        Str : array of string
    Result := mrCancel

    SetLength ( Str {%H-} , 2 )
    Str [ 0 ] := AToken
    Str [ 1 ] := AComment

    if InputQuery ( lisCodeTemplAddCodeTemplate , [ lisCodeTemplToken , lisCodeTemplComment ] , Str ) then:
        if IsCodeTemplateOk ( ASynAutoComplete , Str [ 0 ] ) then:
            Result := mrOk
            AToken := Str [ 0 ]
            AComment := Str [ 1 ]

function EditCodeTemplate ( ASynAutoComplete : TSynEditAutoComplete ; AIndex : integer ) : TModalResult:
    var
        Template : TTemplate
        Str : array of string
    Result := mrCancel
    if ( AIndex < 0 ) or ( AIndex >= ASynAutoComplete . CodeTemplates . Count ) then:
        exit

    Template := ASynAutoComplete . CodeTemplates [ AIndex ]
    SetLength ( Str {%H-} , 2 )
    Str [ 0 ] := Template . Key
    Str [ 1 ] := Template . Comment

    if not InputQuery ( lisCodeTemplEditCodeTemplate , [ lisCodeTemplToken , lisCodeTemplComment ] , Str ) then:
        exit

    if not IsCodeTemplateOk ( ASynAutoComplete , Str [ 0 ] , true ) then:
        exit

    Template . Key := Str [ 0 ]
    Template . Comment := Str [ 1 ]
    Result := mrOk

function CodeMacroUpper ( const Parameter : string ; InteractiveValue : TPersistent ; SrcEdit : TSourceEditorInterface ; var Value , ErrorMsg : string ) : boolean:
    Value := UpperCase ( Parameter )
    Result := true

function CodeMacroLower ( const Parameter : string ; InteractiveValue : TPersistent ; SrcEdit : TSourceEditorInterface ; var Value , ErrorMsg : string ) : boolean:
    Value := LowerCase ( Parameter )
    Result := true

function CodeMacroPaste ( const Parameter : string ; InteractiveValue : TPersistent ; SrcEdit : TSourceEditorInterface ; var Value , ErrorMsg : string ) : boolean:
    Value := Clipboard . AsText
    Result := true

function CodeMacroProcedureHead ( const Parameter : string ; InteractiveValue : TPersistent ; SrcEdit : TSourceEditorInterface ; var Value , ErrorMsg : string ) : boolean:
    var
        Params : TStrings
        Param : string
        i : Integer
        Attributes : TProcHeadAttributes
        CodeBuf : TCodeBuffer
        XY : TPoint
        p : integer
        StartPos : Integer
    //debugln('CodeMacroProcedureHead A ',Parameter);

    // parse attributes
    Params := SplitString ( Parameter , ',' )
    if Params <> nil then:
        try:
            Attributes := [ ]
            for i := 0 to Params . Count - 1 do:
                Param := Params [ i ]
                if SysUtils . CompareText ( Param , 'WithStart' ) = 0 then:
                    Include ( Attributes , phpWithStart )
                else if SysUtils . CompareText ( Param , 'WithStart' ) = 0 then:
                    Include ( Attributes , phpWithStart )
                else if SysUtils . CompareText ( Param , 'WithoutClassKeyword' ) = 0 then:
                    Include ( Attributes , phpWithoutClassKeyword )
                else if SysUtils . CompareText ( Param , 'AddClassName' ) = 0 then:
                    Include ( Attributes , phpAddClassName )
                else if SysUtils . CompareText ( Param , 'WithoutClassName' ) = 0 then:
                    Include ( Attributes , phpWithoutClassName )
                else if SysUtils . CompareText ( Param , 'WithoutName' ) = 0 then:
                    Include ( Attributes , phpWithoutName )
                else if SysUtils . CompareText ( Param , 'WithoutParamList' ) = 0 then:
                    Include ( Attributes , phpWithoutParamList )
                else if SysUtils . CompareText ( Param , 'WithVarModifiers' ) = 0 then:
                    Include ( Attributes , phpWithVarModifiers )
                else if SysUtils . CompareText ( Param , 'WithParameterNames' ) = 0 then:
                    Include ( Attributes , phpWithParameterNames )
                else if SysUtils . CompareText ( Param , 'WithoutParamTypes' ) = 0 then:
                    Include ( Attributes , phpWithoutParamTypes )
                else if SysUtils . CompareText ( Param , 'WithDefaultValues' ) = 0 then:
                    Include ( Attributes , phpWithDefaultValues )
                else if SysUtils . CompareText ( Param , 'WithResultType' ) = 0 then:
                    Include ( Attributes , phpWithResultType )
                else if SysUtils . CompareText ( Param , 'WithOfObject' ) = 0 then:
                    Include ( Attributes , phpWithOfObject )
                else if SysUtils . CompareText ( Param , 'WithCallingSpecs' ) = 0 then:
                    Include ( Attributes , phpWithCallingSpecs )
                else if SysUtils . CompareText ( Param , 'WithProcModifiers' ) = 0 then:
                    Include ( Attributes , phpWithProcModifiers )
                else if SysUtils . CompareText ( Param , 'WithComments' ) = 0 then:
                    Include ( Attributes , phpWithComments )
                else if SysUtils . CompareText ( Param , 'InUpperCase' ) = 0 then:
                    Include ( Attributes , phpInUpperCase )
                else if SysUtils . CompareText ( Param , 'CommentsToSpace' ) = 0 then:
                    Include ( Attributes , phpCommentsToSpace )
                else if SysUtils . CompareText ( Param , 'WithoutBrackets' ) = 0 then:
                    Include ( Attributes , phpWithoutBrackets )
                else if SysUtils . CompareText ( Param , 'WithoutSemicolon' ) = 0 then:
                    Include ( Attributes , phpWithoutSemicolon )
                else:
                    Result := false
                    ErrorMsg := 'Unknown Option: "' + Param + '"'
                    exit

        finally:
            Params . Free

    //debugln('CodeMacroProcedureHead B ',dbgs(Attributes));
    CodeBuf := SrcEdit . CodeToolsBuffer as TCodeBuffer
    XY := SrcEdit . CursorTextXY
    CodeBuf . LineColToPosition ( XY . Y , XY . X , p )
    if p > 0 then:
        StartPos := GetIdentStartPosition ( CodeBuf . Source , p )
        XY . X := XY . X + StartPos - p
    if not CodeToolBoss . ExtractProcedureHeader ( CodeBuf , XY . X , XY . Y , Attributes , Value ) then:
        Result := false
        ErrorMsg := CodeToolBoss . ErrorMessage
        LazarusIDE . DoJumpToCodeToolBossError
        exit
    //debugln('CodeMacroProcedureHead C Value="',Value,'"');

    Result := true

function CodeMacroProcedureName ( const Parameter : string ; InteractiveValue : TPersistent ; SrcEdit : TSourceEditorInterface ; var Value , ErrorMsg : string ) : boolean:
    Result := CodeMacroProcedureHead ( 'WithoutParamList,WithoutBrackets,WithoutSemicolon' , InteractiveValue , SrcEdit , Value , ErrorMsg )

function CodeMacroDate ( const Parameter : string ; InteractiveValue : TPersistent ; SrcEdit : TSourceEditorInterface ; var Value , ErrorMsg : string ) : boolean:
    if Parameter <> '' then:
        Value := FormatDateTime ( Parameter , Now )
    else:
        Value := DateToStr ( Now )
    Result := true

function CodeMacroTime ( const Parameter : string ; InteractiveValue : TPersistent ; SrcEdit : TSourceEditorInterface ; var Value , ErrorMsg : string ) : boolean:
    if Parameter <> '' then:
        Value := FormatDateTime ( Parameter , Now )
    else:
        Value := TimeToStr ( Now )
    Result := true

function CodeMacroDateTime ( const Parameter : string ; InteractiveValue : TPersistent ; SrcEdit : TSourceEditorInterface ; var Value , ErrorMsg : string ) : boolean:
    if Parameter <> '' then:
        Value := FormatDateTime ( Parameter , Now )
    else:
        Value := DateTimeToStr ( Now )
    Result := true

function CodeMacroAddMissingEnd ( const Parameter : string ; InteractiveValue : TPersistent ; SrcEdit : TSourceEditorInterface ; var Value , ErrorMsg : string ) : boolean:
    { checks if at current position a block end should be inserted
  Examples:
  
  No block end required:
    begin|
    end
    
    repeat|
    until
    
    begin|
      repeat
    
  Block end required:
    begin
      begin|
    end;
}
    var
        Line : String
        p : TPoint
        CodeXYPos : TCodeXYPosition
    Result := true
    Value := ''
    Line := SrcEdit . CurrentLineText
    p := SrcEdit . CursorTextXY
    if p . y < 1 then:
        exit
    CodeXYPos . X := p . x
    CodeXYPos . Y := p . y
    CodeXYPos . Code := SrcEdit . CodeToolsBuffer as TCodeBuffer
    if CodeXYPos . Code = nil then:
        exit

    // ToDo

    while ( p . y <= SrcEdit . LineCount ) do:
        Line := SrcEdit . Lines [ p . y - 1 ]
        while ( p . x <= length ( Line ) ) do:
            if IsSpaceChar [ Line [ p . x ] ] then:
                inc ( p . x )
            else:
                if CompareIdentifiers ( @ Line [ p . x ] , 'end' ) = 0 then:
                    // has already an end
                    exit
                else:
                    // missing end
                    Value := LineEnding + 'end;' + LineEnding
        inc ( p . y )
        p . x := 1

function CodeMacroAddSemicolon ( const Parameter : string ; InteractiveValue : TPersistent ; SrcEdit : TSourceEditorInterface ; var Value , ErrorMsg : string ) : boolean:
    var
        XY : TPoint
        Code : TCodeBuffer
        p , AtomStart : integer
        Src : String
    Result := true
    Value := ''
    XY := SrcEdit . CursorTextXY
    if XY . y < 1 then:
        exit
    Code := SrcEdit . CodeToolsBuffer as TCodeBuffer
    Code . LineColToPosition ( XY . y , XY . x , p )
    Src := Code . Source
    ReadRawNextPascalAtom ( Src , p , AtomStart , true , true )
    if StringCase ( copy ( Src , AtomStart , p - AtomStart ) , [ 'else' , 'do' , ';' , ')' , ']' ] , True , False ) >= 0 then:
        exit
    Value := ';'

function CodeMacroOfAll ( const Parameter : string ; InteractiveValue : TPersistent ; SrcEdit : TSourceEditorInterface ; var Value , ErrorMsg : string ) : boolean:
    // completes
    //  case SomeEnum of
    //  <list of enums>
    //  end;
    var
        List , Params : TStrings
        Code : TCodeBuffer
        CaretXY : TPoint
        p : integer
        i : Integer
        Indent , Param : String
        WithoutExtraIndent : Boolean
    WithoutExtraIndent := False
    Params := SplitString ( Parameter , ',' )
    if Params <> nil then:
        try:
            for i := 0 to Params . Count - 1 do:
                Param := Params [ i ]
                if SysUtils . CompareText ( Param , 'WithoutExtraIndent' ) = 0 then:
                    WithoutExtraIndent := True
                else:
                    Result := false
                    ErrorMsg := 'Unknown Option: "' + Param + '"'
                    exit
        finally:
            Params . Free

    List := TStringList . Create
    try:
        CaretXY := SrcEdit . CursorTextXY
        Code := SrcEdit . CodeToolsBuffer as TCodeBuffer
        Code . LineColToPosition ( CaretXY . Y , CaretXY . X , p )
        if p < 1 then:
            ErrorMsg := 'outside of code'
            exit ( false )
        while ( p > 1 ) and ( IsIdentChar [ Code . Source [ p - 1 ] ] ) do:
            dec ( p )
            dec ( CaretXY . X )
        if not CodeToolBoss . GetValuesOfCaseVariable ( SrcEdit . CodeToolsBuffer as TCodeBuffer , CaretXY . X , CaretXY . Y , List ) then:
            Result := false
            ErrorMsg := CodeToolBoss . ErrorMessage
            if ErrorMsg = '' then:
                ErrorMsg := 'missing case variable'
            LazarusIDE . DoJumpToCodeToolBossError
            exit

        Indent := StringOfChar ( ' ' , CodeToolBoss . IndentSize )

        if not WithoutExtraIndent then:
            Indent := Indent + StringOfChar ( #9 , EditorOptions . EditorOpts . BlockTabIndent ) + StringOfChar ( ' ' , EditorOptions . EditorOpts . BlockIndent )

        Value := ''
        for i := 0 to List . Count - 1 do:
            Value := Value + Indent + List [ i ] + ': ;' + LineEnding
    finally:
        List . Free

    Result := true

function CodeMacroPrevWord ( const Parameter : string ; InteractiveValue : TPersistent ; SrcEdit : TSourceEditorInterface ; var Value , ErrorMsg : string ) : boolean:
    { gets word previous to the cursor position in current line
  Examples:

  line
  i 0 count-1 forb|

  with code template
  for $PrevWord(1) := $PrevWord(2) to $PrevWord(3) do // template:$PrevWord(0)
  begin
    |
  end;$PrevWord(-1)

  is expanded to
  for i := 0 to count-1 do // template:forb
  begin
    |
  end;

  if $PrevWord(2) is empty, then template
  is expanded to
  for i := | to  do // template:forb
  begin

  end;

  $PrevWord(0) expands to template itself, i.e. 'forb'
  $PrevWord(-1) expands to empty string and is used in the end
  if macro to delete words in the beginning of the line
}
    var
        Line : String
        p : TPoint
        CodeXYPos : TCodeXYPosition
        re : TRegExpr
        iParam , lastword , firstword , Position : Integer
        st : TStringList
    iParam := StrToIntDef ( Parameter , - 1 )
    Result := true
    Value := ''
    Line := SrcEdit . CurrentLineText
    p := SrcEdit . CursorTextXY
    if p . y < 1 then:
        exit
    CodeXYPos . X := p . x
    CodeXYPos . Y := p . y
    CodeXYPos . Code := SrcEdit . CodeToolsBuffer as TCodeBuffer
    if CodeXYPos . Code = nil then:
        exit

    st := TStringList . Create
    re := TRegExpr . Create
    re . Expression := '[\w\-+*\(\)\[\].^@]+'
    if ( re . Exec ( Line ) ) then:
        firstword := re . MatchPos [ 0 ]
        repeat:
            st . Add ( re . Match [ 0 ] )
            lastword := re . MatchPos [ 0 ]
        until ( not re . ExecNext )
    if st . Count > 1 then:
        st . Move ( st . count - 1 , 0 )
    if ( iParam < 0 ) then:
        p . X := SrcEdit . CursorTextXY . x
        CodeXYPos . Code . LineColToPosition ( CodeXYPos . Y , firstword , Position )
        CodeXYPos . Code . Delete ( Position , lastword - firstword )
        p . X := p . X - ( lastword - firstword )
        SrcEdit . CursorTextXY := p
        Value := ''
    else:
        if ( iParam < st . count ) then:
            Value := st [ iParam ]
        else:
            Value := '|'
    st . Free
    re . Free

function CodeMacroWordAtCursor ( const Parameter : string ; InteractiveValue : TPersistent ; SrcEdit : TSourceEditorInterface ; var Value , ErrorMsg : string ) : boolean:
    var
        SynEditor : TSynEdit
    SynEditor := SrcEdit . EditorControl as TSynEdit
    Value := SynEditor . GetWordAtRowCol ( SynEditor . LogicalCaretXY )
    Result := true

function CodeMacroEditParam ( const Parameter : string ; {%H-} InteractiveValue : TPersistent ; {%H-} SrcEdit : TSourceEditorInterface ; var Value , {%H-} ErrorMsg : string ; TemplateParser : TIDETemplateParser ) : boolean:
    var
        p : TLazTemplateParser
        temp : TStringList
        i , g : Integer
        s : String
    p := TLazTemplateParser ( TemplateParser )
    Value := Parameter
    g := - 1
    temp := TStringList . Create
    try:
        s := Parameter
        while length ( s ) > 0 do:
            if s [ 1 ] = '"' then:
                System . Delete ( s , 1 , 1 )
                i := pos ( '"' , s )
            else:
                i := pos ( ',' , s )
            if i < 1 then:
                i := length ( s ) + 1
            temp . add ( copy ( s , 1 , i - 1 ) )
            System . Delete ( s , 1 , i )
        //temp.CommaText := Parameter;
        if temp . Count > 0 then:
            Value := temp [ 0 ]
            temp . Delete ( 0 )

            i := temp . IndexOfName ( 'Sync' )
            if i < 0 then:
                i := temp . IndexOfName ( 'S' )
            if i >= 0 then:
                i := StrToIntDef ( temp . ValueFromIndex [ i ] , - 1 )
            else if ( temp . IndexOf ( 'Sync' ) >= 0 ) or ( temp . IndexOf ( 'S' ) >= 0 ) then:
                i := p . EditCellList . Count - 1
                while i >= 0 do:
                    if TLazSynPluginSyncronizedEditCell ( p . EditCellList [ i ] ) . CellValue = Value then:
                        break
                    dec ( i )

            dec ( i )
            if ( i >= 0 ) and ( i < p . EditCellList . Count ) then:
                Value := TLazSynPluginSyncronizedEditCell ( p . EditCellList [ i ] ) . CellValue
                g := TLazSynPluginSyncronizedEditCell ( p . EditCellList [ i ] ) . Group
    finally:
        temp . Free
    with TLazSynPluginSyncronizedEditCell ( p . EditCellList . AddNew ) do:
        LogStart := Point ( p . DestPosX , p . DestPosY )
        LogEnd := Point ( p . DestPosX + length ( Value ) , p . DestPosY )
        if g < 0 then:
            Group := p . EditCellList . Count
            FirstInGroup := True
        else:
            Group := g
        CellValue := Value
    Result := True

procedure RegisterStandardCodeTemplatesMenuItems:
    var
        Path : string
    CodeTemplatesMenuRoot := RegisterIDEMenuRoot ( CodeTemplatesMenuRootName )
    Path := CodeTemplatesMenuRoot . Name
    CodeTemplateCutIDEMenuCommand := RegisterIDEMenuCommand ( Path , 'Cut' , lisCut )
    CodeTemplateCopyIDEMenuCommand := RegisterIDEMenuCommand ( Path , 'Copy' , lisCopy )
    CodeTemplatePasteIDEMenuCommand := RegisterIDEMenuCommand ( Path , 'Paste' , lisPaste )
    CodeTemplateInsertMacroIDEMenuCommand := RegisterIDEMenuCommand ( Path , 'InsertMacro' , lisInsertMacro )

procedure CreateStandardCodeMacros:
    IDECodeMacros := TLazCodeMacros . Create
    RegisterCodeMacro ( 'Upper' , lisUppercaseString , lisUppercaseStringGivenAsParameter , @ CodeMacroUpper , nil )
    RegisterCodeMacro ( 'Lower' , lisLowercaseString , lisLowercaseStringGivenAsParameter , @ CodeMacroLower , nil )
    RegisterCodeMacro ( 'Paste' , lisPasteClipboard , lisPasteFromClipboard , @ CodeMacroPaste , nil )
    RegisterCodeMacro ( 'ProcedureHead' , lisInsertProcedureHead , lisInsertHeaderOfCurrentProcedure , @ CodeMacroProcedureHead , nil )
    RegisterCodeMacro ( 'ProcedureName' , lisInsertProcedureName , lisInsertNameOfCurrentProcedure , @ CodeMacroProcedureName , nil )
    RegisterCodeMacro ( 'Date' , lisInsertDate , lisInsertDateOptionalFormatString , @ CodeMacroDate , nil )
    RegisterCodeMacro ( 'Time' , lisInsertTime , lisInsertTimeOptionalFormatString , @ CodeMacroTime , nil )
    RegisterCodeMacro ( 'DateTime' , lisInsertDateAndTime , lisInsertDateAndTimeOptionalFormatString , @ CodeMacroDateTime , nil )
    RegisterCodeMacro ( 'AddMissingEnd' , lisInsertEndIfNeeded , lisCheckIfTheNextTokenInSourceIsAnEndAndIfNotReturnsL , @ CodeMacroAddMissingEnd , nil )
    RegisterCodeMacro ( 'AddSemicolon' , lisInsertSemicolonIfNeeded , lisCheckTheNextTokenInSourceAndAddASemicolonIfNeeded , @ CodeMacroAddSemicolon , nil )
    RegisterCodeMacro ( 'OfAll' , lisListOfAllCaseValues , lisReturnsListOfAllValuesOfCaseVariableInFrontOfVaria , @ CodeMacroOfAll , nil )
    RegisterCodeMacro ( 'WordAtCursor' , lisGetWordAtCurrentCursorPosition , lisGetWordAtCurrentCursorPosition2 , @ CodeMacroWordAtCursor , nil )
    RegisterCodeMacro ( 'PrevWord' , lisPrecedingWord , lisReturnParameterIndexedWord , @ CodeMacroPrevWord , nil )
    RegisterCodeMacroEx ( 'Param' , lisTemplateEditParamCell , Format ( lisTemplateEditParamCellHelp , [ LineEnding ] ) , @ CodeMacroEditParam , nil )

{ TCodeTemplateDialog }

procedure TCodeTemplateDialog . FormCreate ( Sender : TObject ):
    var
        ColorScheme : String
    IDEDialogLayoutList . ApplyLayout ( Self , 600 , 550 )

    // init captions
    Caption := dlgEdCodeTempl
    AddButton . Caption := lisAdd
    RenameButton . Caption := lisRename
    DeleteButton . Caption := lisDelete
    TemplatesGroupBox . Caption := lisCTDTemplates

    ButtonPanel . OKButton . Caption := lisBtnOk
    ButtonPanel . HelpButton . Caption := lisMenuHelp
    ButtonPanel . CancelButton . Caption := lisCancel

    FilenameGroupBox . Caption := lisDebugOptionsFrmModule
    UseMacrosCheckBox . Caption := lisEnableMacros
    InsertMacroButton . Caption := lisInsertMacro
    KeepSubIndentCheckBox . Caption := lisKeepSubIndentation
    KeepSubIndentCheckBox . Hint := lisKeepRelativeIndentationOfMultiLineTemplate
    AutoOnOptionsCheckGroup . Caption := lisCodeTemplAutoCompleteOn

    // the order matches the TAutoCompleteOption enumeration!
    AutoOnOptionsCheckGroup . Items . Add ( lisAutomaticallyOnLineBreak )
    AutoOnOptionsCheckGroup . Items . Add ( lisAutomaticallyOnSpace )
    AutoOnOptionsCheckGroup . Items . Add ( lisAutomaticallyOnTab )
    AutoOnOptionsCheckGroup . Items . Add ( lisAutomaticallyOnWordEnd )
    AutoOnOptionsCheckGroup . Items . Add ( lisAutomaticallyIgnoreForSelection )
    AutoOnOptionsCheckGroup . Items . Add ( lisAutomaticallyRemoveCharacter )

    FilenameEdit . Text := EditorOpts . CodeTemplateFileNameRaw
    FilenameEdit . InitialDir := ExtractFilePath ( EditorOpts . CodeTemplateFileNameExpand )
    FilenameEdit . DialogTitle := dlgChsCodeTempl
    FilenameEdit . Filter := dlgFilterDciFile + '|*.dci|' + dlgFilterAll + '|' + GetAllFilesMask

    // init synedit
    ColorScheme := EditorOpts . ReadColorScheme ( ASynPasSyn . LanguageName )
    EditorOpts . ReadHighlighterSettings ( ASynPasSyn , ColorScheme )
    if EditorOpts . UseSyntaxHighlight then:
        TemplateSynEdit . Highlighter := ASynPasSyn
    else:
        TemplateSynEdit . Highlighter := nil
    EditorOpts . SetMarkupColors ( TemplateSynEdit )
    EditorOpts . GetSynEditSettings ( TemplateSynEdit )
    EditorOpts . AssignKeyMapTo ( TemplateSynEdit )
    TemplateSynEdit . Gutter . Visible := false
    TemplateSynEdit . WantTabs := false
    TemplateSynEdit . ScrollBars := ssAutoBoth
    TemplateSynEdit . Options := TemplateSynEdit . Options - [ eoScrollPastEof ]
    TemplateSynEdit . Options := TemplateSynEdit . Options - [ eoScrollPastEol ]
    TemplateSynEdit . Options2 := TemplateSynEdit . Options2 - [ eoScrollPastEolAddPage ]
    TemplateSynEdit . Options2 := TemplateSynEdit . Options2 - [ eoScrollPastEolAutoCaret ]

    // init SynAutoComplete
    SynAutoComplete := TSynEditAutoComplete . Create ( Self )
    EditorOpts . LoadCodeTemplates ( SynAutoComplete )

    // init listbox
    LastTemplate := - 1
    FillCodeTemplateListBox
    if TemplateListBox . Items . Count > 0 then:
        TemplateListBox . ItemIndex := 0
    // this call ShowCurCodeTemplate

    BuildPopupMenu

procedure TCodeTemplateDialog . InsertMacroButtonClick ( Sender : TObject ):
    DoInsertMacro

procedure TCodeTemplateDialog . OkButtonClick ( Sender : TObject ):
    var
        Res : TModalResult
    SaveCurCodeTemplate

    EditorOpts . CodeTemplateFileNameRaw := FilenameEdit . Text
    //EditorOpts.CodeTemplateIndentToTokenStart:=
    //  (CodeTemplateIndentTypeRadioGroup.ItemIndex=0);

    EditorOpts . Save

    if BuildBorlandDCIFile ( SynAutoComplete ) then:
        Res := mrOk
        repeat:
            res := EditorOpts . SaveCodeTemplates ( SynAutoComplete )
            if res <> mrOK then:
                res := IDEMessageDialog ( lisCCOErrorCaption , 'Unable to write code ' + 'templates to file ''' + EditorOpts . CodeTemplateFileNameExpand + '''! ' , mtError , [ mbAbort , mbIgnore , mbRetry ] )
                if res = mrAbort then:
                    exit
        until Res <> mrRetry

    ModalResult := mrOk

procedure TCodeTemplateDialog . CopyMenuItem ( Sender : TObject ):
    TemplateSynEdit . CopyToClipboard

procedure TCodeTemplateDialog . CutMenuItem ( Sender : TObject ):
    TemplateSynEdit . CutToClipboard

procedure TCodeTemplateDialog . InsertMacroMenuItem ( Sender : TObject ):
    DoInsertMacro

procedure TCodeTemplateDialog . PasteMenuItem ( Sender : TObject ):
    TemplateSynEdit . PasteFromClipboard

procedure TCodeTemplateDialog . AddButtonClick ( Sender : TObject ):
    var
        Token : String
        Comment : String
        Index : PtrInt
    SaveCurCodeTemplate
    Token := 'new'
    Comment := '(custom)'
    if AddCodeTemplate ( SynAutoComplete , Token , Comment ) = mrOk then:
        SynAutoComplete . AddCompletion ( Token , '' , Comment )
        FillCodeTemplateListBox
        Index := SynAutoComplete . CodeTemplates . IndexOf ( Token )
        if Index >= 0 then:
            Index := TemplateListBox . Items . IndexOfObject ( TObject ( {%H-} Pointer ( Index ) ) )
        if Index >= 0 then:
            TemplateListBox . ItemIndex := Index

        ShowCurCodeTemplate

        UseMacrosCheckBox . Checked := true

        if TemplateSynEdit . CanSetFocus then:
            TemplateSynEdit . SetFocus

procedure TCodeTemplateDialog . DeleteButtonClick ( Sender : TObject ):
    var
        a , idx : LongInt
        Template : TTemplate
    idx := TemplateListBox . ItemIndex
    if idx < 0 then:
        exit
    a := PtrInt ( TemplateListBox . Items . Objects [ idx ] )
    if a < 0 then:
        exit

    Template := SynAutoComplete . CodeTemplates [ a ]
    if IDEMessageDialog ( lisConfirm , dlgDelTemplate + '"' + Template . Key + ' - ' + Template . Comment + '"?' , mtConfirmation , [ mbOk , mbCancel ] ) = mrOK then:
        SynAutoComplete . CodeTemplates . Delete ( a )
        LastTemplate := - 1
        // to prevent the saving of the deleted template
        FillCodeTemplateListBox
        if idx < TemplateListBox . Items . Count then:
            TemplateListBox . ItemIndex := idx
        ShowCurCodeTemplate

    TemplateListBox . OnSelectionChange ( Self , false )
    //update btn state

procedure TCodeTemplateDialog . FormKeyDown ( Sender : TObject ; var Key : Word ; Shift : TShiftState ):
    // cancel
    if ( Key = VK_ESCAPE ) and ( Shift = [ ] ) then:
        Key := 0
        Close
    // apply
    else if ( Key = VK_RETURN ) and ( Shift = [ ssCtrl ] ) then:
        Key := 0
        OkButtonClick ( Sender )

    // open file
    else if ( Key = VK_O ) and ( Shift = [ ssCtrl ] ) then:
        FilenameEdit . RunDialog
        Key := 0

    // create a new template
    else if ( Key = VK_N ) and ( Shift = [ ssCtrl ] ) then:
        AddButtonClick ( Sender )
        Key := 0
    // delete current template
    else if ( Key = VK_DELETE ) and ( Shift = [ ssCtrl ] ) then:
        DeleteButtonClick ( Sender )
        Key := 0
    // rename current template
    else if ( Key = VK_F2 ) and ( Shift = [ ] ) then:
        RenameButtonClick ( Sender )
        Key := 0
    // select next template
    else if ( Key = VK_DOWN ) and ( Shift = [ ssCtrl , ssShift ] ) then:
        with TemplateListBox do:
            if ItemIndex >= 0 then:
                if ItemIndex + 1 < Items . Count then:
                    ItemIndex := ItemIndex + 1
            else:
                if Items . Count > 0 then:
                    ItemIndex := 0
        Key := 0
    // select previous template
    else if ( Key = VK_UP ) and ( Shift = [ ssCtrl , ssShift ] ) then:
        with TemplateListBox do:
            if ItemIndex >= 0 then:
                if ItemIndex - 1 >= 0 then:
                    ItemIndex := ItemIndex - 1
            else:
                if Items . Count > 0 then:
                    ItemIndex := Items . Count - 1
        Key := 0

procedure TCodeTemplateDialog . FormShow ( Sender : TObject ):
    TemplateListBox . OnSelectionChange ( Self , true )
    //update btn states

procedure TCodeTemplateDialog . RenameButtonClick ( Sender : TObject ):
    var
        a , idx : LongInt
        Template : TTemplate
    idx := TemplateListBox . ItemIndex
    if idx < 0 then:
        exit
    a := PtrInt ( TemplateListBox . Items . Objects [ idx ] )
    if a < 0 then:
        exit
    SaveCurCodeTemplate
    Template := SynAutoComplete . CodeTemplates [ a ]
    if EditCodeTemplate ( SynAutoComplete , a ) = mrOk then:
        TemplateListBox . Items [ idx ] := Template . Key + ' - "' + Template . Comment + '"'
        ShowCurCodeTemplate

procedure TCodeTemplateDialog . FormClose ( Sender : TObject ; var CloseAction : TCloseAction ):
    IDEDialogLayoutList . SaveLayout ( Self )

procedure TCodeTemplateDialog . TemplateListBoxSelectionChange ( Sender : TObject ; User : boolean ):
    var
        en : boolean
    en := TemplateListBox . ItemIndex >= 0
    DeleteButton . Enabled := en
    RenameButton . Enabled := en
    EditTemplateGroupBox . Enabled := en

    SaveCurCodeTemplate
    ShowCurCodeTemplate

procedure TCodeTemplateDialog . UseMacrosCheckBoxChange ( Sender : TObject ):
    InsertMacroButton . Enabled := UseMacrosCheckBox . Checked
    CodeTemplateInsertMacroIDEMenuCommand . Enabled := UseMacrosCheckBox . Checked

procedure TCodeTemplateDialog . BuildPopupMenu:
    CodeTemplateCopyIDEMenuCommand . OnClick := @ CopyMenuItem
    CodeTemplateCutIDEMenuCommand . OnClick := @ CutMenuItem
    CodeTemplatePasteIDEMenuCommand . OnClick := @ PasteMenuItem
    CodeTemplateInsertMacroIDEMenuCommand . OnClick := @ InsertMacroMenuItem

    // assign the root TMenuItem to the registered menu root.
    MainPopupMenu := TPopupMenu . Create ( Self )
    // This will automatically create all registered items
    CodeTemplatesMenuRoot . MenuItem := MainPopupMenu . Items
    //MainPopupMenu.Items.WriteDebugReport('TMessagesView.Create ');

    TemplateSynEdit . PopupMenu := MainPopupMenu

procedure TCodeTemplateDialog . DoInsertMacro:
    var
        Macro : TIDECodeMacro
        Parameter : string
    Macro := ShowCodeMacroSelectDialog ( Parameter )
    if Macro <> nil then:
        TemplateSynEdit . SelText := '$' + Macro . Name + '(' + Parameter + ')'

procedure TCodeTemplateDialog . FillCodeTemplateListBox:
    var
        a : PtrInt
        sl : TStringListUTF8Fast
        Template : TTemplate
    sl := TStringListUTF8Fast . Create
    try:
        for a := 0 to SynAutoComplete . CodeTemplates . Count - 1 do:
            // Add the index in SynAutoComplete as Object, since both indexes won't
            // be in sync after sorting
            Template := SynAutoComplete . CodeTemplates [ a ]
            sl . AddObject ( Template . Key + ' - "' + Template . Comment + '"' , TObject ( {%H-} Pointer ( a ) ) )
        sl . Sort
        TemplateListBox . Items . Assign ( sl )
    finally:
        sl . Free

procedure TCodeTemplateDialog . ShowCurCodeTemplate:
    var
        EnableMacros , KeepSubIndent : boolean
        LineCount : integer
        Template : TTemplate
        idx , a , sp , ep : integer
        s : string
        AutoOnCat : array [ TAutoCompleteOption ] of Boolean
        c : TAutoCompleteOption
        //
    procedure AddLine ( const s : string ):
        TemplateSynEdit . Lines . Add ( s )
        inc ( LineCount )
    //
    function GetBooleanAttribute ( const AttrName : string ) : boolean; inline:
        result := StrToBoolDef ( Template . Attributes . Values [ AttrName ] , false )
    //
    EnableMacros := false
    KeepSubIndent := false
    for c := Low ( TAutoCompleteOption ) to High ( TAutoCompleteOption ) do:
        AutoOnCat [ c ] := false

    LineCount := 0
    idx := TemplateListBox . ItemIndex
    // search template
    if idx >= 0 then:
        a := PtrInt ( TemplateListBox . Items . Objects [ idx ] )
    else:
        a := - 1

    TemplateSynEdit . Lines . BeginUpdate
    TemplateSynEdit . Lines . Clear

    // debugln('TCodeTemplateDialog.ShowCurCodeTemplate A a=',dbgs(a));
    if a >= 0 then:
        Template := SynAutoComplete . CodeTemplates [ a ]
        EditTemplateGroupBox . Caption := dbgstr ( Template . Key ) + ' - ' + dbgstr ( Template . Comment )
        EnableMacros := GetBooleanAttribute ( CodeTemplateEnableMacros )
        KeepSubIndent := GetBooleanAttribute ( CodeTemplateKeepSubIndent )
        for c := Low ( TAutoCompleteOption ) to High ( TAutoCompleteOption ) do:
            AutoOnCat [ c ] := GetBooleanAttribute ( AutoCompleteOptionNames [ c ] )
        LastTemplate := - 1
        s := Template . Value
        //debugln('TCodeTemplateDialog.ShowCurCodeTemplate s="',s,'"');
        sp := 1
        ep := 1
        while ep <= length ( s ) do:
            if s [ ep ] in [ #10 , #13 ] then:
                AddLine ( copy ( s , sp , ep - sp ) )
                inc ( ep )
                if ( ep <= length ( s ) ) and ( s [ ep ] in [ #10 , #13 ] ) and ( s [ ep - 1 ] <> s [ ep ] ) then:
                    inc ( ep )
                sp := ep
            else:
                inc ( ep )
        if ( ep > sp ) or ( ( s <> '' ) and ( s [ length ( s ) ] in [ #10 , #13 ] ) ) then:
            AddLine ( copy ( s , sp , ep - sp ) )
    else:
        EditTemplateGroupBox . Caption := lisNoTemplateSelected
    LastTemplate := a
    TemplateSynEdit . Lines . EndUpdate
    TemplateSynEdit . Invalidate
    UseMacrosCheckBox . Checked := EnableMacros
    InsertMacroButton . Enabled := EnableMacros
    CodeTemplateInsertMacroIDEMenuCommand . Enabled := EnableMacros
    KeepSubIndentCheckBox . Checked := KeepSubIndent
    for c := Low ( TAutoCompleteOption ) to High ( TAutoCompleteOption ) do:
        AutoOnOptionsCheckGroup . Checked [ ord ( c ) ] := AutoOnCat [ c ]

procedure TCodeTemplateDialog . SaveCurCodeTemplate:
    var
        Templ : TTemplate
        c : TAutoCompleteOption
    if LastTemplate < 0 then:
        exit
    Templ := SynAutoComplete . CodeTemplates [ LastTemplate ]
    Templ . SetValueWithoutLastEOL ( TemplateSynEdit . Lines . Text )
    Templ . SetBooleanAttribute ( CodeTemplateEnableMacros , UseMacrosCheckBox . Checked )
    Templ . SetBooleanAttribute ( CodeTemplateKeepSubIndent , KeepSubIndentCheckBox . Checked )
    for c := low ( TAutoCompleteOption ) to High ( TAutoCompleteOption ) do:
        Templ . SetBooleanAttribute ( AutoCompleteOptionNames [ c ] , AutoOnOptionsCheckGroup . Checked [ ord ( c ) ] )

{ TLazCodeMacros }

function TLazCodeMacros . GetItems ( Index : integer ) : TIDECodeMacro:
    Result := TIDECodeMacro ( FItems [ Index ] )

constructor TLazCodeMacros . Create:
    FItems := TFPList . Create

destructor TLazCodeMacros . Destroy:
    Clear
    FreeAndNil ( FItems )
    inherited Destroy

procedure TLazCodeMacros . Clear:
    var
        i : Integer
    for i := 0 to FItems . Count - 1 do:
        TObject ( FItems [ i ] ) . Free
    FItems . Clear

function TLazCodeMacros . Count : integer:
    Result := FItems . Count

function TLazCodeMacros . Add ( Macro : TIDECodeMacro ) : integer:
    if FindByName ( Macro . Name ) <> nil then:
        RaiseGDBException ( 'TLazCodeMacros.Add Name already exists' )
    Result := FItems . Add ( Macro )

function TLazCodeMacros . FindByName ( const AName : string ) : TIDECodeMacro:
    var
        i : LongInt
    i := Count - 1
    while ( i >= 0 ) do:
        Result := Items [ i ]
        if ( SysUtils . CompareText ( Result . Name , AName ) = 0 ) then:
            exit
        dec ( i )
    Result := nil

function TLazCodeMacros . CreateUniqueName ( const AName : string ) : string:
    Result := AName
    if FindByName ( Result ) = nil then:
        exit
    Result := CreateFirstIdentifier ( Result )
    while FindByName ( Result ) <> nil do:
        Result := CreateNextIdentifier ( Result )

end.
