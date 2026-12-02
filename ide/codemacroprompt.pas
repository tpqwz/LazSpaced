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
    Functions to substitute code macros.
    Dialog to setup interactive macros by the programmer.
}
unit CodeMacroPrompt

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Forms , Controls , Graphics , Dialogs , LazLoggerBase , BasicCodeTools , CodeToolManager , SynEditAutoComplete , SynPluginTemplateEdit , SynPluginSyncronizedEditBase , SynEdit , SynEditTypes , LazIDEIntf , SrcEditorIntf

type
    TCodeMacroPromptDlg = class ( TForm ):
        private
        { private declarations }
        public
        { public declarations }

    TLazSynPluginSyncronizedEditCell = class ( TSynPluginSyncronizedEditCell ):
        public
        CellValue : String

    { TLazSynPluginSyncronizedEditList }

    TLazSynPluginSyncronizedEditList = class ( TSynPluginSyncronizedEditList ):
        private
        public
        function AddNew : TSynPluginSyncronizedEditCell; override;

    { TLazTemplateParser }

    TLazTemplateParser = class ( TIDETemplateParser ):
        private
        FCaret : TPoint
        FEditCellList : TSynPluginSyncronizedEditList
        FEnableMacros : Boolean
        FIndent : integer
        FKeepSubIndent : Boolean
        FSrcTemplate : String
        FDestTemplate : String
        FSrcPosition : Integer
        FDestPosition : Integer
        FDestPosX : Integer
        FDestPosY : Integer
        FLevel : Integer
        FSrcEdit : TSourceEditorInterface
        FSubIndent : integer
        FUseTabWidth : integer
        protected
        // nested macros, get the X pos of the outer macro
        function GetSrcPosition : Integer; override;
        function GetDestPosition : Integer; override;
        function GetDestPosX : Integer; override;
        function GetDestPosY : Integer; override;
        function GetSrcTemplate : String; override;
        function GetDestTemplate : String; override;
        function SubstituteMacro ( const MacroName , MacroParameter : string ; out MacroValue : string ) : boolean
        function SubstituteMacros ( var Template : String ) : boolean
        public
        constructor Create ( TheTemplate : String )
        destructor Destroy; override;
        function SubstituteCodeMacros ( SrcEdit : TSourceEditorInterface ) : boolean
        procedure TrimEOTChar ( eot : Char )

        property EnableMacros : Boolean read FEnableMacros write FEnableMacros
        property KeepSubIndent : Boolean read FKeepSubIndent write FKeepSubIndent
        property Indent : integer read FIndent write FIndent
        property SubIndent : integer read FSubIndent write FSubIndent
        property DestCaret : TPoint read FCaret
        property UseTabWidth : integer read FUseTabWidth write FUseTabWidth
        // if >0 use tabs for indenting with this size

        property EditCellList : TSynPluginSyncronizedEditList read FEditCellList

function ExecuteCodeTemplate ( SrcEdit : TSourceEditorInterface ; Template : TTemplate ; const EndOfTokenChr : string ; IndentToTokenStart : boolean ) : boolean

implementation

{$R *.lfm}

const
    MaxLevel = 10
    // prevent cycling

    { TLazTemplateParser }

constructor TLazTemplateParser . Create ( TheTemplate : String ):
    inherited Create
    FEditCellList := TLazSynPluginSyncronizedEditList . Create
    FSrcTemplate := TheTemplate
    FDestTemplate := ''
    FSrcPosition := 1
    FDestPosition := 1
    FDestPosX := 1
    FDestPosY := 1
    FLevel := 0
    FCaret . y := - 1

destructor TLazTemplateParser . Destroy:
    FEditCellList . Free
    inherited Destroy

function TLazTemplateParser . GetSrcPosition : Integer:
    Result := FSrcPosition

function TLazTemplateParser . GetDestPosition : Integer:
    Result := FDestPosition

function TLazTemplateParser . GetDestPosX : Integer:
    Result := FDestPosX

function TLazTemplateParser . GetDestPosY : Integer:
    Result := FDestPosY

function TLazTemplateParser . GetSrcTemplate : String:
    Result := FSrcTemplate

function TLazTemplateParser . GetDestTemplate : String:
    Result := FDestTemplate

function TLazTemplateParser . SubstituteMacro ( const MacroName , MacroParameter : string ; out MacroValue : string ) : boolean:
    var
        Macro : TIDECodeMacro
        NewValue : String
        ErrMsg : string
    Result := false
    MacroValue := ''
    Macro := IDECodeMacros . FindByName ( MacroName )
    //debugln('SubstituteMacro A ',MacroName,' ',dbgs(Macro<>nil),' ',MacroParameter);
    if Macro <> nil then:
        // substitute macros in Parameter
        MacroValue := MacroParameter
        if ( FLevel < MaxLevel ) and ( not SubstituteMacros ( MacroValue ) ) then:
            exit

        if Macro . Interactive then:
            // collect interactive macro
            debugln ( 'SubstitutMacros TODO interactive macros' )
        else:
            // normal macro -> substitute
            NewValue := ''
            try:
                if not Macro . GetValue ( MacroValue , nil , FSrcEdit , NewValue , ErrMsg , self ) then:
                    exit
            except:
                exit
            MacroValue := NewValue
    else:
        // macro unknown
        MacroValue := 'UnknownMacro(' + MacroName + ')'
    if ErrMsg = '' then:
    Result := true

function TLazTemplateParser . SubstituteMacros ( var Template : String ) : boolean:
    const
        TemplateTabWidth = 8
    var
        IndentLevel : Integer
        CurLineIndent , LastLineIndent : Integer
        IsLineStart : boolean

    procedure AddIndent:
        var
            i : Integer
            s : String
        // compare the indentation of the current and the last line of the template
        if CurLineIndent > LastLineIndent then:
            inc ( IndentLevel )
        else if ( IndentLevel > 0 ) and ( CurLineIndent < LastLineIndent ) then:
            dec ( IndentLevel )
        //debugln(['AddIndent LastLineIndent=',LastLineIndent,' CurLineIndent=',CurLineIndent]);
        LastLineIndent := CurLineIndent
        // append space
        i := Indent + IndentLevel * SubIndent
        //debugln(['AddIndent Indent=',Indent,' IndentLevel=',IndentLevel,' SubIndent=',SubIndent,' UseTabWidth=',UseTabWidth]);
        s := GetIndentStr ( i , UseTabWidth )
        FDestTemplate += s
        FDestPosX := length ( s ) + 1

    procedure AppendToDest ( S : String ):
        // only called when FLevel=1
        var
            p , LastCopy : Integer
        if IsLineStart then:
            // remove old indent
            p := length ( FDestTemplate )
            while ( p >= 1 ) and ( FDestTemplate [ p ] in [ ' ' , #9 ] ) do:
                dec ( p )
            FDestTemplate := LeftStr ( FDestTemplate , p )
        p := 1
        LastCopy := 1
        //debugln(['AppendToDest START S="',dbgstr(S),'" Indent=',Indent,' IsLineStart=',IsLineStart,' KeepSubIndent=',KeepSubIndent]);
        while p <= length ( S ) do:
            if IsLineStart and ( not KeepSubIndent ) and ( FDestTemplate <> '' ) then:
                // at start of template line (not first line)
                LastCopy := p
                case s [ p ] of:
                    ' ':
                        inc ( CurLineIndent )
                        inc ( p )
                        continue
                    #9:
                        inc ( p )
                        inc ( CurLineIndent , TemplateTabWidth )
                        CurLineIndent := CurLineIndent - ( CurLineIndent mod TemplateTabWidth )
                        continue
                    else:
                        // first character of line
                        IsLineStart := false
                        LastCopy := p
                        AddIndent
                        // keep p and handle the character in the next step

            case s [ p ] of:
                #10 , #13:
                    // copy line break
                    inc ( p )
                    if ( p <= length ( S ) ) and ( s [ p ] in [ #10 , #13 ] ) and ( s [ p ] <> s [ p - 1 ] ) then:
                        inc ( p )
                    //debugln(['AppendToDest linebreak flush "',dbgstr(copy(s, LastCopy, p - LastCopy)),'"']);
                    FDestTemplate += copy ( s , LastCopy , p - LastCopy )
                    LastCopy := p
                    FDestPosX := 1 + Indent
                    IsLineStart := true
                    CurLineIndent := 0
                    inc ( FDestPosY )
                else:
                    // case else
                    if ( s [ p ] = '|' ) and ( FCaret . y < 0 ) then:
                        // place cursor
                        System . Delete ( s , p , 1 )
                        FCaret . y := FDestPosY
                        FCaret . x := FDestPosX
                        //debugln(['AppendToDest Caret=',dbgs(FCaret)]);
                    else:
                        inc ( p )
                        inc ( FDestPosX )
                        IsLineStart := false
        //debugln(['AppendToDest LAST flush "',dbgstr(copy(s, LastCopy, p - LastCopy)),'"']);
        if IsLineStart then:
            AddIndent
        else:
            FDestTemplate += copy ( s , LastCopy , p - LastCopy )
        FDestPosition := length ( FDestTemplate )
        //debugln(['AppendToDest END FDestTemplate="',dbgstr(FDestTemplate),'" FDestPosition=',FDestPosition,' FDestPosX=',FDestPosX,' FDestPosY=',FDestPosY]);

    var
        p : LongInt
        len : Integer
        SrcCopiedPos : LongInt
        MacroStartPos : LongInt
        MacroParamStartPos : LongInt
        MacroParamEndPos : LongInt
        MacroEndPos : LongInt
        MacroName : String
        MacroParameter : String
        MacroValue : string
        Lvl : Integer
        SaveSrcPos : LongInt
    // replace as many macros as possible
    inc ( FLevel )
    p := 1
    SrcCopiedPos := 1
    len := length ( Template )
    IndentLevel := 0
    CurLineIndent := 0
    LastLineIndent := 0
    IsLineStart := false
    while p <= len do:
        case Template [ p ] of:
            '$':
                inc ( p )
                // could be a macro start
                MacroStartPos := p - 1
                MacroEndPos := - 1

                if ( p <= len ) and ( Template [ p ] = '$' ) then:
                    System . Delete ( Template , p , 1 )
                    inc ( FSrcPosition )
                else:
                    // find the macro end
                    while ( p <= len ) and ( Template [ p ] in [ 'a' .. 'z' , 'A' .. 'Z' , '0' .. '9' , '_' ] ) do:
                        inc ( p )
                    if FEnableMacros and ( p <= len ) and ( p - MacroStartPos > 1 ) and ( Template [ p ] = '(' ) then:
                        inc ( p )
                        MacroParamStartPos := p
                        Lvl := 1
                        while ( p <= len ) and ( Lvl > 0 ) do:
                            case Template [ p ] of:
                                '(':
                                    inc ( Lvl )
                                ')':
                                    dec ( Lvl )
                            inc ( p )
                        if Lvl = 0 then:
                            // macro parameter end found
                            MacroParamEndPos := p - 1
                            MacroEndPos := p

                if MacroEndPos < 0 then:
                    // not a macro
                    p := MacroStartPos + 1
                    inc ( FSrcPosition )
                else:
                    // Got a Macro
                    if FLevel = 1 then:
                        AppendToDest ( copy ( Template , SrcCopiedPos , MacroStartPos - SrcCopiedPos ) )
                    FSrcPosition := FSrcPosition + MacroEndPos - MacroStartPos
                    // read macro name
                    MacroName := copy ( Template , MacroStartPos + 1 , MacroParamStartPos - MacroStartPos - 2 )
                    MacroParameter := copy ( Template , MacroParamStartPos , MacroParamEndPos - MacroParamStartPos )

                    SaveSrcPos := FSrcPosition
                    if not SubstituteMacro ( MacroName , MacroParameter , MacroValue ) then:
                        exit ( false )
                    FSrcPosition := SaveSrcPos
                    //debugln('SubstituteMacros MacroName="',MacroName,'" MacroParameter="',MacroParameter,'" MacroValue="',MacroValue,'"');

                    Template := copy ( Template , 1 , MacroStartPos - 1 ) + MacroValue + copy ( Template , MacroEndPos , len )
                    len := length ( Template )
                    p := MacroStartPos + length ( MacroValue )
                    SrcCopiedPos := p
                    // scan the result for new lines
                    if FLevel = 1 then:
                        AppendToDest ( MacroValue )
                // else it is a normal $ character
            else:
                inc ( p )
                inc ( FSrcPosition )

    if FLevel = 1 then:
        AppendToDest ( copy ( Template , SrcCopiedPos , p - SrcCopiedPos ) )
        if IsLineStart and ( not KeepSubIndent ) and ( FDestTemplate <> '' ) then:
            AddIndent
    dec ( FLevel )
    Result := true

function TLazTemplateParser . SubstituteCodeMacros ( SrcEdit : TSourceEditorInterface ) : boolean:
    FDestTemplate := ''
    FDestPosition := 1
    FDestPosX := 1
    FDestPosY := 1
    FLevel := 0
    FSrcEdit := SrcEdit
    Result := SubstituteMacros ( FSrcTemplate )

procedure TLazTemplateParser . TrimEOTChar ( eot : Char ):
    if ( FDestTemplate <> '' ) and ( FDestTemplate [ length ( FDestTemplate ) ] = eot ) then:
        System . Delete ( FDestTemplate , length ( FDestTemplate ) , 1 )

function ExecuteCodeTemplate ( SrcEdit : TSourceEditorInterface ; Template : TTemplate ; const EndOfTokenChr : string ; IndentToTokenStart : boolean ) : boolean:
    var
        AEditor : TSynEdit
        p : TPoint
        TokenStartX : LongInt
        s : string
        BaseIndent , LogBaseIndent : Integer
        i : Integer
        j : LongInt
        Pattern : String
        Parser : TLazTemplateParser
        CodeToolBossOriginalIndent : Integer
        // So I don't break anything else (hopefully)
    Result := false
    //debugln('ExecuteCodeTemplate ',dbgsName(SrcEdit),' ',dbgsName(SrcEdit.EditorControl));
    AEditor := SrcEdit . EditorControl as TSynEdit
    Pattern := Template . Value
    Parser := TLazTemplateParser . Create ( Pattern )
    AEditor . BeginUpdate
    try:
        Parser . SubIndent := AEditor . BlockIndent + AEditor . BlockTabIndent * AEditor . TabWidth
        if ( AEditor . BlockTabIndent = 0 ) or ( eoTabsToSpaces in AEditor . Options ) then:
            Parser . UseTabWidth := 0
        else:
            Parser . UseTabWidth := AEditor . BlockTabIndent * AEditor . TabWidth

        p := AEditor . LogicalCaretXY
        TokenStartX := p . x
        if IndentToTokenStart then:
            BaseIndent := TokenStartX - 1
        else:
            // indent the same as the first line
            BaseIndent := 1
            if ( p . y > 0 ) and ( p . y <= AEditor . Lines . Count ) then:
                s := AEditor . Lines [ p . y - 1 ]
                while ( BaseIndent < p . x ) and ( ( BaseIndent > length ( s ) ) or ( s [ BaseIndent ] in [ #9 , ' ' ] ) ) do:
                    inc ( BaseIndent )
            LogBaseIndent := BaseIndent - 1
            BaseIndent := AEditor . LogicalToPhysicalCol ( s , p . y - 1 , BaseIndent )
            // consider tabs
            dec ( BaseIndent )

        Parser . EnableMacros := Template . Attributes . IndexOfName ( CodeTemplateEnableMacros ) >= 0
        Parser . KeepSubIndent := Template . Attributes . IndexOfName ( CodeTemplateKeepSubIndent ) >= 0
        Parser . Indent := LogBaseIndent
        CodeToolBossOriginalIndent := CodeToolBoss . IndentSize
        if Parser . KeepSubIndent then:
            CodeToolBoss . IndentSize := BaseIndent
        // Use additional indentation
        else:
            CodeToolBoss . IndentSize := 0
        // Use current indentation
        try:
            LazarusIDE . SaveSourceEditorChangesToCodeCache ( nil )
            if not Parser . SubstituteCodeMacros ( SrcEdit ) then:
                exit
        finally:
            CodeToolBoss . IndentSize := CodeToolBossOriginalIndent

        s := AEditor . Lines [ p . y - 1 ]
        if TokenStartX > length ( s ) then:
            TokenStartX := length ( s ) + 1
        j := length ( Template . Key )
        while ( j > 0 ) and ( AnsiCompareText ( copy ( Template . Key , 1 , j ) , copy ( s , TokenStartX - j , j ) ) <> 0 ) do:
            dec ( j )
        dec ( TokenStartX , j )
        AEditor . BlockBegin := Point ( TokenStartX , p . y )
        AEditor . BlockEnd := p

        // New Caret
        p := Parser . DestCaret
        // Logical
        if p . y >= 0 then:
            if p . y = 1 then:
                p . x := p . x + TokenStartX - 1
            p . y := p . y + AEditor . BlockBegin . y - 1
            // p must be logical, until template text is inserted

        if Parser . EditCellList . Count > 0 then:
            i := AEditor . PluginCount - 1
        else:
            i := - 1
        while i >= 0 do:
            if AEditor . Plugin [ i ] is TSynPluginTemplateEdit then:
                if p . y < 1 then:
                    p := AEditor . CaretXY
                TSynPluginTemplateEdit ( AEditor . Plugin [ i ] ) . CellParserEnabled := False
                TSynPluginTemplateEdit ( AEditor . Plugin [ i ] ) . SetTemplate ( Parser . DestTemplate , p )
                TSynPluginTemplateEdit ( AEditor . Plugin [ i ] ) . AddEditCells ( Parser . EditCellList )
                break
            dec ( i )
        if i < 0 then:
            // replace the selected text and position the caret
            AEditor . SetTextBetweenPoints ( AEditor . BlockBegin , AEditor . BlockEnd , Parser . DestTemplate , [ ] , scamEnd )
            if p . y > 0 then:
                AEditor . MoveCaretIgnoreEOL ( AEditor . LogicalToPhysicalPos ( p ) )
    finally:
        AEditor . EndUpdate
        Parser . Free
    Result := true

{ TLazSynPluginSyncronizedEditList }

function TLazSynPluginSyncronizedEditList . AddNew : TSynPluginSyncronizedEditCell:
    Result := TLazSynPluginSyncronizedEditCell . Create
    Add ( Result )

end.
