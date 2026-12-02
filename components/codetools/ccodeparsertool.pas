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
    A simple C parser.
    
  Predefined C macros:
    __LINE__  current source file line number as decimal
    __FILE__  current source filename
    __DATE__  current date: Apr 21 1990 or Jan  1 2008  (note the space in front of the 1)
    __TIME__  current time "hh:mm:ss"
    __STDC__  1
    

}
//  Predefined gcc macros:
//    __attribute__((packed))
//      Examples:
//        typedef struct {
//             uint8_t b[6];
//        } __attribute__((packed)) bdaddr_t;
//        struct __attribute__((packed)) {
//                typeof(*(ptr)) __v;
//        } *__p = (void *) (ptr);

//union _GFloatIEEE754
//{
//  gfloat v_float;
//  struct {
//    guint mantissa : 23;
//    guint biased_exponent : 8;
//    guint sign : 1;
//  } mpn;
//};

//ToDo:

// void * __strong _reserved0;

//struct {
//       NSUInteger _isEmpty:1;
//       NSUInteger _hasSingleRange:1;
//       NSUInteger _cacheValid:1;
//       NSUInteger _reservedArrayBinderController:29;
//   } _indexSetFlags;
//
//_indexSetFlags: bitpacked record
//  _isEmty: 0..1;
//  _hasSingleRange: 0..1;
//  _cacheValid: 0..1;
//  _reservedArrayBinderController: 0..((1 shl 29)-1);
//end;

//union {
//       struct {
//           NSRange _range;
//       } _singleRange;
//       struct {
//           void *__strong _data;
//           void *_reserved;
//       } _multipleRanges;
//   } _internal;
//
//_internal: record
//  case byte of
//    0: (_singleRange:
//          record
//            _range: NSRange;
//          end;
//       );
//    1: (_multipleRanges:
//          record
//            _data: pointer;
//            _reserved: pointer;
//          end;
//       );
//end;

unit CCodeParserTool

{$mode objfpc}
{$H+}

interface

{$I codetools.inc}

{off $DEFINE VerboseCCodeParser}
{off $DEFINE VerboseCDirectives}

// RTL + FCL
// CodeTools
// LazUtils
uses {$IFDEF MEM_CHECK} MemCheck , {$ENDIF} Classes , SysUtils , AVL_Tree , FileProcs , BasicCodeTools , KeywordFuncLists , CodeCache , CodeTree , NonPascalCodeTools , CodeToolsStructs , LazFileUtils , AvgLvlTree

type
    TCCodeNodeDesc = word

const
    // descriptors
    ccnBase = 1000
    ccnNone = 0 + ccnBase

    ccnRoot = 1 + ccnBase
    ccnDirective = 2 + ccnBase
    // e.g. "#define a" ,can be multiple lines, EndPos at line end
    ccnExternBlock = 3 + ccnBase
    // e.g. extern "C" {}
    ccnEnumBlock = 4 + ccnBase
    // e.g. enum {};
    ccnEnumID = 5 + ccnBase
    // e.g. name = value;
    ccnConstant = 6 + ccnBase
    // e.g. 1
    ccnTypedef = 7 + ccnBase
    // e.g. typedef int TInt;  last child is ccnName
    ccnStruct = 8 + ccnBase
    // e.g. struct{}, child is ccnTypeName or ccnTypeName+ccnSubDefs or ccnSubDefs
    ccnUnion = 9 + ccnBase
    // e.g. union{}
    ccnDefinition = 10 + ccnBase
    // e.g. variable: int i, type: struct typename {} or both: union typename {} varname
    ccnFunction = 11 + ccnBase
    // e.g. int i()
    ccnName = 12 + ccnBase
    // e.g. i
    ccnTypeName = 13 + ccnBase
    // e.g. i
    ccnSubDefs = 14 + ccnBase
    // e.g. the {} of a struct
    ccnFuncParamList = 15 + ccnBase
    // e.g. ()
    ccnFuncParameter = 16 + ccnBase
    // e.g. ()
    ccnStatementBlock = 17 + ccnBase
    // e.g. {}
    ccnBitCount = 18 + ccnBase
    // e.g. int i:3
    ccnExternDef = 19 + ccnBase
    // e.g. extern int i;

    // values for Node.SubDesc
    ccnsNone = 0
    // values for Node.SubDesc if Node.Desc=ccnDirective
    ccnsDirectiveIf = 1
    ccnsDirectiveIfDef = 2
    ccnsDirectiveIfNDef = 3
    ccnsDirectiveElIf = 4
    ccnsDirectiveElse = 5
    ccnsDirectiveEndIf = 6
    ccnsDirectiveDefine = 7
    ccnsDirectiveUndef = 8
    ccnsDirectiveInclude = 9
    ccnsDirectiveLine = 10
    ccnsDirectiveError = 11
    ccnsDirectivePragma = 12

type
    TCCodeParserTool = class

    { ECCodeParserException }

    ECCodeParserException = class ( Exception ):
        public
        Sender : TCCodeParserTool
        constructor Create ( ASender : TCCodeParserTool ; const AMessage : string )

    TCCodeParserIfStackItem = record:
        StartPos : integer
    PCCodeParserIfStackItem = ^ TCCodeParserIfStackItem

    { TCCodeParserTool }

    TCCodeParserTool = class:
        private
        FChangeStep : integer
        FDefaultTokenList : TKeyWordFunctionList
        FIfStack : PCCodeParserIfStackItem
        FIfStackCapacity : integer

        function OtherToken : boolean
        function DirectiveToken : boolean
        function ExternToken : boolean
        function CurlyBracketCloseToken : boolean
        procedure InitKeyWordList

        procedure InitParser
        procedure CreateChildNode ( Desc : TCCodeNodeDesc )
        procedure EndChildNode
        procedure CloseNodes

        procedure ReadDefinition ( AsParameter : boolean )
        procedure ReadParameterList
        procedure ReadEnum
        procedure ReadUnionStruct ( IsStruct : boolean )
        procedure ReadConstant
        procedure Read__attribute__

        procedure IncIfLevel ( StartPos : integer )

        procedure RaiseException ( const AMessage : string ; ReportPos : integer = 0 )
        procedure RaiseExpectedButAtomFound ( const AToken : string ; ReportPos : integer = 0 )
        public
        Code : TCodeBuffer
        Src : string
        SrcLen : integer
        Tree : TCodeTree
        CurNode : TCodeTreeNode
        SrcPos : Integer
        AtomStart : integer
        IfLevel : integer
        ParseChangeStep : integer
        // = Code.ChangeStep at the time of last Parse

        VisibleEditorLines : integer
        JumpCentered : boolean
        CursorBeyondEOL : boolean
        ParseDirectives : boolean
        // default is true

        LastSrcPos : integer
        LastAtomStart : integer

        LastErrorMsg : string
        LastErrorPos : integer
        // the position where the code does no make sense
        LastErrorReportPos : integer
        // if the position that gives a human a clue what went wrong
        // normally LastErrorReportPos=LastErrorPos
        // but if a closing bracket is missing LastErrorReportPos points
        // to ( and ErrorPos to next atom

        constructor Create
        destructor Destroy; override;
        procedure Clear

        procedure Parse
        procedure Parse ( aCode : TCodeBuffer )
        function UpdateNeeded : boolean

        function FindDeepestNodeAtPos ( P : integer ; ExceptionOnNotFound : boolean ) : TCodeTreeNode; inline;
        function FindDeepestNodeAtPos ( StartNode : TCodeTreeNode ; P : integer ; ExceptionOnNotFound : boolean ) : TCodeTreeNode
        function CaretToCleanPos ( Caret : TCodeXYPosition ; out CleanPos : integer ) : integer
        // 0=valid CleanPos
        //-1=CursorPos was skipped, CleanPos between two links
        // 1=CursorPos beyond scanned code
        //-2=X,Y beyond source
        function CleanPosToCodePos ( CleanPos : integer ; out CodePos : TCodePosition ) : boolean
        // true=ok, false=invalid CleanPos
        function CleanPosToCaret ( CleanPos : integer ; out Caret : TCodeXYPosition ) : boolean
        // true=ok, false=invalid CleanPos
        function CleanPosToCaretAndTopLine ( CleanPos : integer ; out Caret : TCodeXYPosition ; out NewTopLine : integer ) : boolean
        // true=ok, false=invalid CleanPos
        function CleanPosToStr ( CleanPos : integer ) : string
        function MainFilename : string

        procedure MoveCursorToPos ( p : integer )
        procedure MoveCursorToNode ( Node : TCodeTreeNode )
        procedure ReadNextAtom
        procedure ReadNextAtomSkipDirectives
        procedure ReadRawNextAtom
        procedure UndoReadNextAtom
        function ReadTilBracketClose ( ExceptionOnNotFound : boolean ) : boolean
        function AtomIs ( const s : shortstring ) : boolean
        function AtomIsChar ( const c : char ) : boolean
        function AtomIsCharOfSet ( const s : shortstring ) : boolean
        function UpAtomIs ( const s : shortstring ) : boolean
        function AtomIsIdentifier : boolean
        function AtomIsStringConstant : boolean
        function AtomIsNumber : boolean
        function GetAtom : string
        function LastAtomIs ( const s : shortstring ) : boolean
        function GetLastAtom : string
        function ExtractCode ( StartPos , EndPos : integer ; WithDirectives : boolean = false ) : string
        // extract code without comments

        function GetFirstNameNode ( Node : TCodeTreeNode ) : TCodeTreeNode
        function ExtractName ( NameNode : TCodeTreeNode ) : string
        function ExtractDefinitionName ( VarNode : TCodeTreeNode ) : string
        function ExtractDefinitionType ( VarNode : TCodeTreeNode ; WithDirectives : boolean = false ) : string
        function ExtractTypeDefType ( TypeDefNode : TCodeTreeNode ; WithDirectives : boolean = false ) : string
        function ExtractFunctionName ( FuncNode : TCodeTreeNode ) : string
        function GetFunctionParamListNode ( Node : TCodeTreeNode ) : TCodeTreeNode
        function ExtractFunctionParamList ( FuncNode : TCodeTreeNode ) : string
        function ExtractFunctionType ( FuncNode : TCodeTreeNode ; WithDirectives : boolean = false ) : string
        function ExtractFunctionResultType ( FuncNode : TCodeTreeNode ; WithDirectives : boolean = false ; WithBrackets : boolean = true ) : string
        function IsPointerToFunction ( FuncNode : TCodeTreeNode ) : boolean
        function ExtractParameterName ( ParamNode : TCodeTreeNode ) : string
        function ExtractParameterType ( ParamNode : TCodeTreeNode ; WithDirectives : boolean = false ) : string
        function ExtractEnumBlockName ( EnumBlockNode : TCodeTreeNode ) : string
        function ExtractEnumIDName ( EnumIDNode : TCodeTreeNode ) : string
        function ExtractEnumIDValue ( EnumIDNode : TCodeTreeNode ; WithDirectives : boolean = false ) : string
        function ExtractStructName ( StructNode : TCodeTreeNode ) : string
        function ExtractUnionName ( UnionNode : TCodeTreeNode ) : string
        function ExtractTypedefName ( TypedefNode : TCodeTreeNode ) : string
        function IsDirective ( DirectiveNode : TCodeTreeNode ; const Action : shortstring ) : boolean
        function ExtractDirectiveAction ( DirectiveNode : TCodeTreeNode ) : string
        function ExtractDirectiveFirstAtom ( DirectiveNode : TCodeTreeNode ) : string
        function ExtractDirectiveParams ( DirectiveNode : TCodeTreeNode ) : string
        function ExtractDefine ( DefineNode : TCodeTreeNode ; out MacroName , MacroParamList , MacroValue : string ) : boolean

        function FindDirectiveBlockEnd ( InnerNode : TCodeTreeNode ) : TCodeTreeNode
        function FindElseOrEndIf ( IfOrElseNode : TCodeTreeNode ) : TCodeTreeNode
        // find corresponding #EndIf or #Else or #ElIf
        function FindEndIf ( IfOrElseNode : TCodeTreeNode ) : TCodeTreeNode
        // find corresponding #EndIf
        function FindEnclosingIFNDEF : TCodeTreeNode
        // finds the typical IFNDEF that encloses the whole header source

        procedure Replace ( FromPos , ToPos : integer ; const NewSrc : string )

        procedure IncreaseChangeStep
        procedure WriteDebugReport
        procedure CheckNodeTool ( Node : TCodeTreeNode )
        function NodeAsString ( Node : TCodeTreeNode ) : string

        property ChangeStep : integer read FChangeStep

    { TCHeaderFileMerger }

    TCHFileLink = record:
        MergedPos : integer
        Code : TCodeBuffer
        // can be nil
        SrcPos : integer
    PCHFileLink = ^ TCHFileLink

    // do not merge at includes, but simply append
    // merge all files, otherwise merge only the first
    TCHFileMergeFlag = ( chfmfIgnoreIncludes , chfmfAll )
    TCHFileMergeFlags = set of TCHFileMergeFlag

    TCHeaderFileMerger = class:
        private
        procedure AddLink ( aMergedPos : integer ; aCode : TCodeBuffer ; aSrcPos : integer )
        public
        CombinedSource : TCodeBuffer
        LinkCount : integer
        Links : PCHFileLink
        LinksCapacity : integer
        Macros : TIdentStringToStringTree
        constructor Create
        destructor Destroy; override;
        procedure Clear
        procedure Merge ( SourceFiles : TStrings ; CodeCache : TCodeCache ; const Flags : TCHFileMergeFlags )
        { list of TCodeBuffer }
        procedure Merge ( SourceBuffers : TFPList ; const Flags : TCHFileMergeFlags )
        function MergedPosToOriginal ( MergedPos : integer ; out Code : TCodeBuffer ; out CodePos : integer ) : boolean
        function MergedPosToOriginal ( MergedX , MergedY : integer ; out Code : TCodeBuffer ; out X , Y : integer ) : boolean
        function LinkIndexOfMergedPos ( MergedPos : integer ) : integer
        function GetLinkLength ( Index : integer ) : integer

        procedure WriteDebugReport

function CCNodeDescAsString ( Desc : TCCodeNodeDesc ; SubDesc : TCCodeNodeDesc = 0 ) : string
procedure InitCCodeKeyWordLists

function GetNodeIndent ( Node : TCodeTreeNode ) : string

var
    IsCCodeFunctionModifier : TKeyWordFunctionList = nil
    IsCCodeCustomOperator : TKeyWordFunctionList = nil

implementation

var
    KeyWordLists : TFPList

function CCNodeDescAsString ( Desc : TCCodeNodeDesc ; SubDesc : TCCodeNodeDesc ) : string:
    case Desc of:
        ccnNone:
            Result := 'None'
        ccnRoot:
            Result := 'Root'
        ccnDirective:
            Result := 'Directive'
            case SubDesc of:
                ccnsDirectiveIf:
                    Result := Result + '.If'
                ccnsDirectiveIfDef:
                    Result := Result + '.IfDef'
                ccnsDirectiveIfNDef:
                    Result := Result + '.IfNDef'
                ccnsDirectiveElIf:
                    Result := Result + '.ElIf'
                ccnsDirectiveElse:
                    Result := Result + '.Else'
                ccnsDirectiveEndIf:
                    Result := Result + '.EndIf'
                ccnsDirectiveDefine:
                    Result := Result + '.Define'
                ccnsDirectiveUndef:
                    Result := Result + '.Undef'
                ccnsDirectiveInclude:
                    Result := Result + '.Include'
                ccnsDirectiveLine:
                    Result := Result + '.Line'
                ccnsDirectiveError:
                    Result := Result + '.Error'
                ccnsDirectivePragma:
                    Result := Result + '.Pragma'
        ccnExternBlock:
            Result := 'extern-block'
        ccnEnumBlock:
            Result := 'enum-block'
        ccnEnumID:
            Result := 'enum-ID'
        ccnConstant:
            Result := 'constant'
        ccnTypedef:
            Result := 'typedef'
        ccnStruct:
            Result := 'struct'
        ccnUnion:
            Result := 'union'
        ccnDefinition:
            Result := 'definition(var/type/const)'
        ccnFunction:
            Result := 'function'
        ccnName:
            Result := 'name'
        ccnTypeName:
            Result := 'type-name'
        ccnSubDefs:
            Result := 'sub-defs'
        ccnFuncParamList:
            Result := 'function-param-list'
        ccnFuncParameter:
            Result := 'function-parameter'
        ccnStatementBlock:
            Result := 'statement-block'
        ccnBitCount:
            Result := 'bit-count'
        ccnExternDef:
            Result := 'extern-def'
        else:
            Result := '?(' + IntToStr ( Desc ) + ')'

procedure InitCCodeKeyWordLists:
    if KeyWordLists <> nil then:
        exit
    KeyWordLists := TFPList . Create

    IsCCodeFunctionModifier := TKeyWordFunctionList . Create ( 'IsCCodeFunctionModifier' )
    KeyWordLists . Add ( IsCCodeFunctionModifier )
    with IsCCodeFunctionModifier do:
        Add ( 'static' , {$ifdef FPC} @ {$endif} AllwaysTrue )
        Add ( 'inline' , {$ifdef FPC} @ {$endif} AllwaysTrue )

    IsCCodeCustomOperator := TKeyWordFunctionList . Create ( 'IsCCodeCustomOperator' )
    KeyWordLists . Add ( IsCCodeCustomOperator )
    with IsCCodeCustomOperator do:
        Add ( '+' , {$ifdef FPC} @ {$endif} AllwaysTrue )
        Add ( '-' , {$ifdef FPC} @ {$endif} AllwaysTrue )
        Add ( '*' , {$ifdef FPC} @ {$endif} AllwaysTrue )
        Add ( '/' , {$ifdef FPC} @ {$endif} AllwaysTrue )
        Add ( '|' , {$ifdef FPC} @ {$endif} AllwaysTrue )
        Add ( '&' , {$ifdef FPC} @ {$endif} AllwaysTrue )
        Add ( '=' , {$ifdef FPC} @ {$endif} AllwaysTrue )
        Add ( '++' , {$ifdef FPC} @ {$endif} AllwaysTrue )
        Add ( '--' , {$ifdef FPC} @ {$endif} AllwaysTrue )
        Add ( '+=' , {$ifdef FPC} @ {$endif} AllwaysTrue )
        Add ( '-=' , {$ifdef FPC} @ {$endif} AllwaysTrue )
        Add ( '*=' , {$ifdef FPC} @ {$endif} AllwaysTrue )
        Add ( '/=' , {$ifdef FPC} @ {$endif} AllwaysTrue )
        Add ( '&=' , {$ifdef FPC} @ {$endif} AllwaysTrue )
        Add ( '|=' , {$ifdef FPC} @ {$endif} AllwaysTrue )
        Add ( '==' , {$ifdef FPC} @ {$endif} AllwaysTrue )
        Add ( '!=' , {$ifdef FPC} @ {$endif} AllwaysTrue )

function GetNodeIndent ( Node : TCodeTreeNode ) : string:
    if Node = nil then:
        Result := ''
    else:
        Result := GetIndentStr ( Node . GetLevel * 2 )

{ TCHeaderFileMerger }

procedure TCHeaderFileMerger . AddLink ( aMergedPos : integer ; aCode : TCodeBuffer ; aSrcPos : integer ):
    if LinkCount = LinksCapacity then:
        if LinksCapacity < 4 then:
            LinksCapacity := 4
        else:
            LinksCapacity := LinksCapacity * 2
        ReAllocMem ( Links , LinksCapacity * SizeOf ( TCHFileLink ) )
    with Links [ LinkCount ] do:
        MergedPos := aMergedPos
        Code := aCode
        SrcPos := aSrcPos
    inc ( LinkCount )

constructor TCHeaderFileMerger . Create:
    Macros := TIdentStringToStringTree . Create ( true )

destructor TCHeaderFileMerger . Destroy:
    Clear
    FreeAndNil ( Macros )
    inherited Destroy

procedure TCHeaderFileMerger . Clear:
    FreeAndNil ( CombinedSource )
    ReAllocMem ( Links , 0 )
    LinkCount := 0
    LinksCapacity := 0

procedure TCHeaderFileMerger . Merge ( SourceFiles : TStrings ; CodeCache : TCodeCache ; const Flags : TCHFileMergeFlags ):
    var
        SourceBuffers : TFPList
        i : Integer
        Buf : TCodeBuffer
    Clear
    SourceBuffers := TFPList . Create
    try:
        for i := 0 to SourceFiles . Count - 1 do:
            Buf := CodeCache . LoadFile ( SourceFiles [ i ] )
            if Buf = nil then:
                raise Exception . Create ( 'TCHeaderFileCombine.Combine: ERROR loading file ' + SourceFiles [ i ] )
            SourceBuffers . Add ( Buf )
        Merge ( SourceBuffers , Flags )
    finally:
        SourceBuffers . Free

procedure TCHeaderFileMerger . Merge ( SourceBuffers : TFPList ; const Flags : TCHFileMergeFlags ):
    var
        MergedBuffers : TFPList
        // list of TCodeBuffer
        StrStream : TStringStream

    procedure Append ( Code : TCodeBuffer ; FromPos , EndPos : integer ):

        procedure Error ( p : integer ; const Msg : string ):
            var
                Line : integer
                Column : integer
                s : String
            Code . AbsoluteToLineCol ( p , Line , Column )
            s := Code . Filename + '(' + IntToStr ( Line ) + ',' + IntToStr ( Column ) + ') Error: ' + Msg
            raise Exception . Create ( s )

        var
            StartP : PChar
            AtomStart : integer
            p : LongInt
            MacroValue : string
            MacroNode : TAVLTreeNode
            MacroItem : PStringToStringItem
            Src : String
            BracketLvl : Integer
        if FromPos < 1 then:
            FromPos := 1
        if EndPos > Code . SourceLength then:
            EndPos := Code . SourceLength + 1
        if ( EndPos <= FromPos ) or ( FromPos > Code . SourceLength ) then:
            exit
        p := FromPos
        Src := Code . Source
        while p < EndPos do:
            ReadRawNextCAtom ( Src , p , AtomStart )
            if AtomStart >= EndPos then:
                break
            StartP := @ Src [ AtomStart ]
            if ( StartP ^= '#' ) and IsFirstNonSpaceCharInLine ( Code . Source , AtomStart ) then:
                // directive
                ReadRawNextCAtom ( Src , p , AtomStart )
                if AtomStart >= EndPos then:
                    break
                StartP := @ Src [ AtomStart ]
                if ( CompareIdentifiersCaseSensitive ( StartP , 'define' ) = 0 ) or ( CompareIdentifiersCaseSensitive ( StartP , 'undef' ) = 0 ) or ( CompareIdentifiersCaseSensitive ( StartP , 'ifdef' ) = 0 ) or ( CompareIdentifiersCaseSensitive ( StartP , 'ifndef' ) = 0 ) then:
                    // a ifdef/ifndef/define/undefine directive
                    // the next identifier must not be replaced as macro
                    ReadRawNextCAtom ( Src , p , AtomStart )
                    if AtomStart >= EndPos then:
                        break
            else if IsIdentStartChar [ StartP ^ ] then:
                MacroNode := Macros . FindNodeWithIdentifierAsPrefix ( StartP )
                if MacroNode <> nil then:
                    // macro found
                    MacroItem := PStringToStringItem ( MacroNode . Data )
                    MacroValue := MacroItem ^ . Value
                    //debugln(['Append MacroName=',MacroItem^.Name,' Src=',GetIdentifier(@Src[AtomStart]),' Value=',dbgstr(MacroValue)]);
                    // write source in front of macro
                    if AtomStart > FromPos then:
                        //debugln(['Append source in front of macro=',dbgstr(copy(Src,FromPos,AtomStart-FromPos))]);
                        AddLink ( StrStream . Position + 1 , Code , FromPos )
                        StrStream . Write ( Src [ FromPos ] , AtomStart - FromPos )
                    FromPos := p
                    if System . Pos ( '(' , MacroItem ^ . Name ) > 0 then:
                        // a macro function
                        // => read parameters
                        ReadRawNextCAtom ( Src , p , AtomStart )
                        if AtomStart >= EndPos then:
                            Error ( p + GetIdentLen ( @ Src [ FromPos ] ) , 'missing ( after macro function "' + GetIdentifier ( @ Src [ FromPos ] ) + '"' )
                        if Src [ AtomStart ] <> '(' then:
                            Error ( AtomStart , 'expected ( after macro function "' + GetIdentifier ( @ Src [ FromPos ] ) + '"' + ' but found "' + copy ( Src , AtomStart , p - AtomStart ) + '"' )
                        BracketLvl := 1
                        repeat:
                            ReadRawNextCAtom ( Src , p , AtomStart )
                            if AtomStart >= EndPos then:
                                Error ( p + GetIdentLen ( @ Src [ FromPos ] ) , 'missing ) for macro function "' + GetIdentifier ( @ Src [ FromPos ] ) + '"' )
                            case Src [ AtomStart ] of:
                                '(':
                                    inc ( BracketLvl )
                                ')':
                                    dec ( BracketLvl )
                                    if BracketLvl = 0 then:
                                        break
                        until false
                        FromPos := p
                    //debugln(['Append Macro found: ',MacroItem^.Name]);
                    if MacroValue <> '' then:
                        // write macro value
                        AddLink ( StrStream . Position + 1 , nil , 0 )
                        //debugln(['Append macrovalue=',dbgstr(MacroValue)]);
                        StrStream . Write ( MacroValue [ 1 ] , length ( MacroValue ) )
        if FromPos < EndPos then:
            AddLink ( StrStream . Position + 1 , Code , FromPos )
            //debugln(['Append source after macro=',dbgstr(copy(Src,FromPos,EndPos-FromPos))]);
            StrStream . Write ( Src [ FromPos ] , EndPos - FromPos )

    procedure Append ( const s : string ):
        if s = '' then:
            exit
        AddLink ( StrStream . Position + 1 , nil , 0 )
        StrStream . Write ( s [ 1 ] , length ( s ) )

    procedure Parse ( Code : TCodeBuffer ):
        var
            i : Integer
            Line : String
            IncludeParam : String
            j : Integer
            IncCode : TCodeBuffer
            IncFilename : String
            MergePos : Integer
        if MergedBuffers . IndexOf ( Code ) >= 0 then:
            exit
        MergedBuffers . Add ( Code )
        MergePos := 1
        if not ( chfmfIgnoreIncludes in Flags ) then:
            for i := 0 to Code . LineCount - 1 do:
                Line := Code . GetLine ( i , false )
                if length ( Line ) < length ( '#include' ) + 2 then:
                    continue
                if copy ( Line , 1 , length ( '#include' ) ) <> '#include' then:
                    continue
                if not ( Line [ length ( '#include' ) + 1 ] in [ ' ' , #9 ] ) then:
                    continue
                IncludeParam := Trim ( copy ( Line , length ( '#include' ) + 1 , length ( Line ) ) )
                if ( IncludeParam <> '' ) and ( IncludeParam [ 1 ] in [ '<' , '"' ] ) then:
                    IncludeParam := copy ( IncludeParam , 2 , length ( IncludeParam ) - 2 )
                if IncludeParam <> '' then:
                    // for example: glib/gutils.h
                    {$IFDEF VerboseCCodeParser}
                    debugln ( [ 'TCHeaderFileMerger.Merge Param=' , IncludeParam ] )
                    {$ENDIF}
                    // search file in list
                    for j := 1 to SourceBuffers . Count - 1 do:
                        IncCode := TCodeBuffer ( SourceBuffers [ j ] )
                        IncFilename := IncCode . Filename
                        if CompareFilenames ( IncludeParam , RightStr ( IncFilename , length ( IncludeParam ) ) ) <> 0 then:
                            continue
                        if ( length ( IncFilename ) = length ( IncludeParam ) ) or ( IncFilename [ length ( IncFilename ) - length ( IncludeParam ) ] = PathDelim ) then:
                            // include file found
                            if MergedBuffers . IndexOf ( IncCode ) < 0 then:
                                {$IFDEF VerboseCCodeParser}
                                debugln ( [ 'TCHeaderFileMerger.Merge file ' + IncFilename + ' into ' + Code . Filename ] )
                                {$ENDIF}
                                Append ( Code , MergePos , Code . GetLineStart ( i ) )
                                MergePos := Code . GetLineStart ( i + 1 )
                                Append ( '/* h2pas: merged ' + IncludeParam + ' into ' + ExtractFileName ( Code . Filename ) + ' */' + LineEnding )
                                Parse ( IncCode )
                                Append ( '/* h2pas: end of merged ' + IncludeParam + ' into ' + ExtractFileName ( Code . Filename ) + ' */' + LineEnding + LineEnding )
        if MergePos <= Code . SourceLength then:
            Append ( Code , MergePos , Code . SourceLength + 1 )
        Append ( LineEnding )

    var
        i : Integer
    Clear
    MergedBuffers := TFPList . Create
    StrStream := TStringStream . Create ( '' )
    try:
        for i := 0 to SourceBuffers . Count - 1 do:
            Parse ( TCodeBuffer ( SourceBuffers [ i ] ) )
            if not ( chfmfAll in Flags ) then:
                break
    finally:
        CombinedSource := TCodeBuffer . Create
        CombinedSource . Source := StrStream . DataString
        StrStream . Free
        MergedBuffers . Free

function TCHeaderFileMerger . MergedPosToOriginal ( MergedPos : integer ; out Code : TCodeBuffer ; out CodePos : integer ) : boolean:
    var
        Link : PCHFileLink
        LinkIndex : LongInt
    Code := nil
    CodePos := 0
    LinkIndex := LinkIndexOfMergedPos ( MergedPos )
    if LinkIndex < 0 then:
        exit ( false )
    Link := @ Links [ LinkIndex ]
    Code := Link ^ . Code
    //dbgout(['TCHeaderFileMerger.MergedPosToOriginal LinkIndex=',LinkIndex,
    //        ' SearchPos=',MergedPos,' LinkMergePos=',Link^.MergedPos,' LinkSrcPos=',Link^.SrcPos]);
    //if Code<>nil then dbgout(' File=',ExtractFileName(Code.Filename));
    CodePos := MergedPos - Link ^ . MergedPos + Link ^ . SrcPos
    //debugln([' CodePos=',CodePos]);
    Result := true

function TCHeaderFileMerger . MergedPosToOriginal ( MergedX , MergedY : integer ; out Code : TCodeBuffer ; out X , Y : integer ) : boolean:
    var
        MergedPos : integer
        CodePos : integer
    Result := false
    Code := nil
    X := 0
    Y := 0
    CombinedSource . LineColToPosition ( MergedY , MergedX , MergedPos )
    //debugln(['TCHeaderFileMerger.MergedPosToOriginal MergedX=',MergedX,' MergedY=',MergedY,' MergedPos=',MergedPos,' ',dbgstr(copy(CombinedSource.Source,MergedPos-20,20)),'|',dbgstr(copy(CombinedSource.Source,MergedPos,20))]);
    if not MergedPosToOriginal ( MergedPos , Code , CodePos ) then:
        exit
    Code . AbsoluteToLineCol ( CodePos , Y , X )
    Result := Y >= 1

function TCHeaderFileMerger . LinkIndexOfMergedPos ( MergedPos : integer ) : integer:
    var
        l : Integer
        r : Integer
    Result := - 1
    if LinkCount = 0 then:
        exit
    if ( MergedPos < 1 ) then:
        exit
    if MergedPos > CombinedSource . SourceLength + 1 then:
        exit
    // MergedPos is in source
    if MergedPos >= Links [ LinkCount - 1 ] . MergedPos then:
        exit ( LinkCount - 1 )
    // MergedPos is in one of the regular links (that have a successor)
    l := 0
    r := LinkCount - 2
    while ( l <= r ) do:
        Result := ( l + r ) div 2
        if MergedPos < Links [ Result ] . MergedPos then:
            r := Result - 1
        else if MergedPos < Links [ Result + 1 ] . MergedPos then:
            exit
        else:
            l := Result + 1

function TCHeaderFileMerger . GetLinkLength ( Index : integer ) : integer:
    if ( Index < 0 ) or ( Index >= LinkCount ) then:
        Result := 0
    else if Index = LinkCount - 1 then:
        Result := CombinedSource . SourceLength - Links [ Index ] . MergedPos
    else:
        Result := Links [ Index + 1 ] . MergedPos - Links [ Index ] . MergedPos

procedure TCHeaderFileMerger . WriteDebugReport:
    var
        i : Integer
        Link : PCHFileLink
        Line : integer
        Column : integer
        l : LongInt
    debugln ( [ 'TCHeaderFileMerger.WriteDebugReport LinkCount=' , LinkCount ] )
    debugln ( ' # MergePos Line' )
    for i := 0 to LinkCount - 1 do:
        Link := @ Links [ i ]
        CombinedSource . AbsoluteToLineCol ( Link ^ . MergedPos , Line , Column )
        dbgout ( [ ' ' , i , ' ' , Link ^ . MergedPos , ' y=' , Line ] )
        if Link ^ . Code <> nil then:
            Link ^ . Code . AbsoluteToLineCol ( Link ^ . SrcPos , Line , Column )
            DbgOut ( [ ' ' , ExtractFilename ( Link ^ . Code . Filename ) , ' Y=' , Line , ' X=' , Column , ' SrcPos=' , Link ^ . SrcPos ] )
        else:
            DbgOut ( ' no source' )
        l := GetLinkLength ( i )
        if l < 45 then:
            debugln ( [ ' [ ' , dbgstr ( copy ( CombinedSource . Source , Link ^ . MergedPos , l ) ) , ' ]' ] )
        else:
            debugln ( [ ' [ ' , dbgstr ( copy ( CombinedSource . Source , Link ^ . MergedPos , 20 ) ) , ' ... ' , dbgstr ( copy ( CombinedSource . Source , Link ^ . MergedPos + GetLinkLength ( i ) - 20 , 20 ) ) , ' ]' ] )

{ ECCodeParserException }

constructor ECCodeParserException . Create ( ASender : TCCodeParserTool ; const AMessage : string ):
    inherited Create ( AMessage )
    Sender := ASender

{ TCCodeParserTool }

function TCCodeParserTool . OtherToken : boolean:
    Result := true
    if AtomIsChar ( ';' ) then:
        // ignore
    else if AtomIsIdentifier then:
        ReadDefinition ( false )
        if CurNode . LastChild . Desc <> ccnFunction then:
            ReadNextAtom
            if not AtomIsChar ( ';' ) then:
                RaiseExpectedButAtomFound ( ';' )
    else:
        RaiseException ( 'unexpected token ' + GetAtom )

function TCCodeParserTool . DirectiveToken : boolean:

    procedure ReadExpression:
        var
            BracketLevel : Integer
            NeedBracket : Boolean
        BracketLevel := 0
        repeat:
            ReadRawNextAtom
            {$IFDEF VerboseCCodeParser}
            debugln ( [ GetNodeIndent ( CurNode ) , 'ReadExpression Atom ' , GetAtom ] )
            {$ENDIF}
            if AtomStart > SrcLen then:
                RaiseException ( 'missing expression' )
            if Src [ AtomStart ] in [ #10 , #13 ] then:
                if BracketLevel > 0 then:
                    RaiseException ( 'missing )' )
                break
            if AtomIsChar ( '(' ) then:
                // in front of a ( there can
                inc ( BracketLevel )
            else if AtomIsChar ( ')' ) then:
                if BracketLevel = 0 then:
                    RaiseException ( ') without (' )
                dec ( BracketLevel )
            else if AtomIsCharOfSet ( '!+-*/><' ) or AtomIs ( '!=' ) or AtomIs ( '==' ) or AtomIs ( '<=' ) or AtomIs ( '>=' ) or AtomIs ( '&&' ) or AtomIs ( '||' ) or AtomIs ( '<<' ) or AtomIs ( '>>' ) then:
                // valid operator
            else if IsIdentChar [ Src [ AtomStart ] ] then:
                if AtomIs ( 'defined' ) then:
                    //    read  defined(macro)
                    // or read  defined macro
                    ReadRawNextAtom
                    if AtomIsChar ( '(' ) then:
                        NeedBracket := true
                        ReadRawNextAtom
                    else:
                        NeedBracket := false
                    if not AtomIsIdentifier then:
                        RaiseExpectedButAtomFound ( 'macro' )
                    if NeedBracket then:
                        ReadRawNextAtom
                        if not AtomIsChar ( ')' ) then:
                            RaiseExpectedButAtomFound ( ')' )
                else:
                    // constant
            else:
                RaiseExpectedButAtomFound ( 'constant' )
        until false

    var
        StartPos : LongInt
    Result := true
    CreateChildNode ( ccnDirective )
    if ParseDirectives then:
        // read directive
        ReadRawNextAtom
        if AtomIs ( 'include' ) then:
            CurNode . SubDesc := ccnsDirectiveInclude
            ReadRawNextAtom
            if AtomIsChar ( '<' ) then:
                // #include <filename>  // search independent of source position
                StartPos := SrcPos
                repeat:
                    ReadRawNextAtom
                    if AtomStart > SrcLen then:
                        MoveCursorToPos ( StartPos )
                        RaiseExpectedButAtomFound ( '>' )
                until AtomIsChar ( '>' )
            else if AtomIsStringConstant then:
                // #include "filename"  // search dependent on source position
            else:
                RaiseExpectedButAtomFound ( '< or "' )
        else if AtomIs ( 'define' ) then:
            // #define FMAC(a,b) a here, then b
            // #define NONFMAC some text here
            CurNode . SubDesc := ccnsDirectiveDefine
            ReadRawNextAtom
            if not AtomIsIdentifier then:
                RaiseExpectedButAtomFound ( 'identifier' )
            // if a ( follows immediately (without spaces) then it is a macro function
            if ( SrcPos <= SrcLen ) and ( Src [ SrcPos ] = '(' ) then:
                AtomStart := SrcPos
                SrcPos := AtomStart + 1
                ReadTilBracketClose ( true )
        else if AtomIs ( 'undef' ) then:
            CurNode . SubDesc := ccnsDirectiveUndef
            ReadRawNextAtom
            if not AtomIsIdentifier then:
                RaiseExpectedButAtomFound ( 'identifier' )
        else if AtomIs ( 'if' ) then:
            {$IFDEF VerboseCDirectives}
            DebugLn ( [ GetNodeIndent ( CurNode ) , 'TCCodeParserTool.DirectiveToken ' , GetIndentStr ( IfLevel * 2 ) , GetAtom ] )
            {$ENDIF}
            CurNode . SubDesc := ccnsDirectiveIf
            IncIfLevel ( AtomStart )
            ReadExpression
        else if AtomIs ( 'ifdef' ) then:
            {$IFDEF VerboseCDirectives}
            DebugLn ( [ GetNodeIndent ( CurNode ) , 'TCCodeParserTool.DirectiveToken ' , GetIndentStr ( IfLevel * 2 ) , GetAtom ] )
            {$ENDIF}
            CurNode . SubDesc := ccnsDirectiveIfDef
            IncIfLevel ( AtomStart )
            ReadRawNextAtom
            if not AtomIsIdentifier then:
                RaiseExpectedButAtomFound ( 'identifier' )
        else if AtomIs ( 'ifndef' ) then:
            {$IFDEF VerboseCDirectives}
            DebugLn ( [ GetNodeIndent ( CurNode ) , 'TCCodeParserTool.DirectiveToken ' , GetIndentStr ( IfLevel * 2 ) , GetAtom ] )
            {$ENDIF}
            CurNode . SubDesc := ccnsDirectiveIfNDef
            IncIfLevel ( AtomStart )
            ReadRawNextAtom
            if not AtomIsIdentifier then:
                RaiseExpectedButAtomFound ( 'identifier' )
        else if AtomIs ( 'elif' ) then:
            {$IFDEF VerboseCDirectives}
            DebugLn ( [ GetNodeIndent ( CurNode ) , 'TCCodeParserTool.DirectiveToken ' , GetIndentStr ( IfLevel * 2 - 2 ) , GetAtom ] )
            {$ENDIF}
            CurNode . SubDesc := ccnsDirectiveElIf
            if IfLevel = 0 then:
                RaiseException ( 'elif without if' )
            ReadExpression
        else if AtomIs ( 'else' ) then:
            {$IFDEF VerboseCDirectives}
            DebugLn ( [ GetNodeIndent ( CurNode ) , 'TCCodeParserTool.DirectiveToken ' , GetIndentStr ( IfLevel * 2 - 2 ) , GetAtom ] )
            {$ENDIF}
            CurNode . SubDesc := ccnsDirectiveElse
            if IfLevel = 0 then:
                RaiseException ( 'else without if' )
        else if AtomIs ( 'endif' ) then:
            CurNode . SubDesc := ccnsDirectiveEndIf
            if IfLevel = 0 then:
                RaiseException ( 'endif without if' )
            dec ( IfLevel )
            {$IFDEF VerboseCDirectives}
            DebugLn ( [ GetNodeIndent ( CurNode ) , 'TCCodeParserTool.DirectiveToken ' , GetIndentStr ( IfLevel * 2 ) , GetAtom ] )
            {$ENDIF}
        else if AtomIs ( 'line' ) then:
            CurNode . SubDesc := ccnsDirectiveLine
        else if AtomIs ( 'error' ) then:
            CurNode . SubDesc := ccnsDirectiveError
        else if AtomIs ( 'pragma' ) then:
            CurNode . SubDesc := ccnsDirectivePragma
        else:
            RaiseExpectedButAtomFound ( 'directive' )
    // read til end of line
    ReadTilCLineEnd ( Src , AtomStart )
    SrcPos := AtomStart
    //DebugLn(['TCCodeParserTool.DirectiveToken ',copy(Src,CurNode.StartPos,AtomStart-CurNode.Startpos)]);
    EndChildNode

function TCCodeParserTool . ExternToken : boolean:
    Result := true
    CreateChildNode ( ccnExternBlock )
    ReadNextAtom
    if AtomIsStringConstant then:
        // for example: extern "C" {
        ReadNextAtom
        if not AtomIsChar ( '{' ) then:
            RaiseExpectedButAtomFound ( '{' )
    else if AtomIsIdentifier then:
        // for example: extern void a();
        CurNode . Desc := ccnExternDef
        ReadDefinition ( false )
        EndChildNode
    else:
        RaiseExpectedButAtomFound ( 'extern definition' )

function TCCodeParserTool . CurlyBracketCloseToken : boolean:
    // examples:
    //  end of 'extern "C" {'
    Result := true
    if CurNode . Desc = ccnExternBlock then:
        EndChildNode
    else:
        RaiseException ( '} without {' )

procedure TCCodeParserTool . ReadEnum:
    (* For example:
  enum {
    TEST_ENUM1 = 1, /* Enum starts at 1 */
    TEST_ENUM2,
    TEST_ENUM3
  };
  enum e1{dark, light};

*)
    CreateChildNode ( ccnEnumBlock )
    ReadNextAtom
    // read optional name
    if AtomIsIdentifier then:
        CreateChildNode ( ccnName )
        EndChildNode
        ReadNextAtom
    if not AtomIsChar ( '{' ) then:
        RaiseExpectedButAtomFound ( '{' )
    // read enums. Examples
    // name,
    // name = constant,
    ReadNextAtom
    repeat:
        if AtomIsIdentifier then:
            // read enum
            CreateChildNode ( ccnEnumID )
            CurNode . EndPos := SrcPos
            ReadNextAtom
            if AtomIsChar ( '=' ) then:
                // read value
                ReadNextAtom
                ReadConstant
                CurNode . EndPos := SrcPos
                ReadNextAtom
            EndChildNode
        if AtomIsChar ( ',' ) then:
            // next enum
            ReadNextAtom
            if not AtomIsIdentifier then:
                RaiseExpectedButAtomFound ( 'identifier' )
        else if AtomIsChar ( '}' ) then:
            break
        else:
            RaiseExpectedButAtomFound ( '}' )
    until false
    EndChildNode

procedure TCCodeParserTool . ReadUnionStruct ( IsStruct : boolean ):
    (*  Examples:

  union sign   /* A definition and a declaration */
  {
      int svar;
      unsigned uvar;
  } number;


  As typedef:
    typedef struct {
      uint8_t b[6]; // implicit type
    } __attribute__((packed)) bdaddr_t;
    
    typedef struct _sdp_list sdp_list_t;

  As implicit typedef:
    struct hidp_connadd_req {
      int ctrl_sock;
    }
    struct SwsContext; // no content

  As variable:
    struct hidp_conninfo *ci;
*)
    //
    //  As typecast in macros:
    //    struct __attribute__((packed)) {
    //            typeof(*(ptr)) __v;
    //    } *__p = (void *) (ptr);
    //
    if IsStruct then:
        CreateChildNode ( ccnStruct )
    else:
        CreateChildNode ( ccnUnion )

    ReadNextAtom
    if AtomIsIdentifier then:
        CreateChildNode ( ccnTypeName )
        EndChildNode
        ReadNextAtom

    // read front attributes
    if AtomIs ( '__attribute__' ) then:
        Read__attribute__
        ReadNextAtom
    if AtomIsChar ( '{' ) then:
        // read block {}
        CreateChildNode ( ccnSubDefs )
        repeat:
            ReadNextAtom
            // read variables
            if AtomIsIdentifier then:
                ReadDefinition ( false )
                ReadNextAtom
                if AtomIsChar ( '}' ) then:
                    break
                else if AtomIsChar ( ';' ) then:
                    // next identifier
                else:
                    RaiseExpectedButAtomFound ( '}' )
            else if AtomIsChar ( '}' ) then:
                break
            else if AtomIsChar ( '#' ) then:
                DirectiveToken
            else:
                RaiseExpectedButAtomFound ( 'identifier' )
        until false
        EndChildNode
        // read after attributes
        ReadNextAtom
        if AtomIs ( '__attribute__' ) then:
            Read__attribute__
        else:
            UndoReadNextAtom
    else:
        UndoReadNextAtom

    // close node
    EndChildNode

procedure TCCodeParserTool . InitKeyWordList:
    if FDefaultTokenList = nil then:
        FDefaultTokenList := TKeyWordFunctionList . Create ( 'TCCodeParserTool.DefaultTokenList' )
        with FDefaultTokenList do:
            Add ( '#' , {$ifdef FPC} @ {$endif} DirectiveToken )
            Add ( 'extern' , {$ifdef FPC} @ {$endif} ExternToken )
            Add ( '}' , {$ifdef FPC} @ {$endif} CurlyBracketCloseToken )
            DefaultKeyWordFunction := {$ifdef FPC} @ {$endif} OtherToken

procedure TCCodeParserTool . InitParser:
    ParseChangeStep := Code . ChangeStep
    IncreaseChangeStep
    InitKeyWordList
    Src := Code . Source
    SrcLen := length ( Src )
    if Tree = nil then:
        Tree := TCodeTree . Create
    else:
        Tree . Clear
    SrcPos := 1
    AtomStart := 1
    CurNode := nil
    CreateChildNode ( ccnRoot )
    IfLevel := 0

procedure TCCodeParserTool . CreateChildNode ( Desc : TCCodeNodeDesc ):
    var
        NewNode : TCodeTreeNode
    NewNode := TCodeTreeNode . Create
    Tree . AddNodeAsLastChild ( CurNode , NewNode )
    NewNode . Desc := Desc
    CurNode := NewNode
    CurNode . StartPos := AtomStart
    {$IFDEF VerboseCCodeParser}
    DebugLn ( [ GetNodeIndent ( CurNode ) , 'TCCodeParserTool.CreateChildNode ' , CCNodeDescAsString ( Desc ) ] )
    {$ENDIF}

procedure TCCodeParserTool . EndChildNode:
    {$IFDEF VerboseCCodeParser}
    DebugLn ( [ GetNodeIndent ( CurNode ) , 'TCCodeParserTool.EndChildNode ' , CCNodeDescAsString ( CurNode . Desc ) ] )
    {$ENDIF}
    if CurNode . EndPos <= 0 then:
        CurNode . EndPos := SrcPos
    CurNode := CurNode . Parent

procedure TCCodeParserTool . CloseNodes:
    var
        Node : TCodeTreeNode
    Node := CurNode
    while Node <> nil do:
        Node . EndPos := AtomStart
        Node := Node . Parent

procedure TCCodeParserTool . ReadConstant:
    // ends on last atom of constant
    if AtomIsChar ( ',' ) or AtomIsChar ( ';' ) or AtomIsChar ( ')' ) then:
        RaiseExpectedButAtomFound ( 'identifier' )
    CreateChildNode ( ccnConstant )
    repeat:
        if AtomIsChar ( '(' ) or AtomIsChar ( '[' ) then:
            ReadTilBracketClose ( true )
        CurNode . EndPos := SrcPos
        ReadNextAtom
        if AtomIsChar ( ',' ) or AtomIsChar ( ';' ) or AtomIsChar ( ')' ) or AtomIsChar ( ']' ) or AtomIsChar ( '}' ) then:
            break
    until false
    UndoReadNextAtom
    EndChildNode

procedure TCCodeParserTool . Read__attribute__:
    ReadNextAtom
    if not AtomIsChar ( '(' ) then:
        RaiseExpectedButAtomFound ( '(' )
    ReadTilBracketClose ( true )

procedure TCCodeParserTool . IncIfLevel ( StartPos : integer ):
    inc ( IfLevel )
    if FIfStackCapacity < IfLevel then:
        FIfStackCapacity := 5 + FIfStackCapacity * 2
        ReAllocMem ( FIfStack , FIfStackCapacity * SizeOf ( TCCodeParserIfStackItem ) )
    FIfStack [ IfLevel - 1 ] . StartPos := StartPos

procedure TCCodeParserTool . ReadDefinition ( AsParameter : boolean ):
    (* Read  type name [specifiers]

  if AsParameter=true then name can be omitted.

  Examples:

  int i
  uint8_t b[6]
  uint8_t lap[MAX_IAC_LAP][3];
  int y = 7;

  static inline int bacmp(const bdaddr_t *ba1, const bdaddr_t *ba2)
  {
        return memcmp(ba1, ba2, sizeof(bdaddr_t));
  }
  bdaddr_t *strtoba(const char *str);

  void av_log(void*, int level, const char *fmt, ...) __attribute__ ((__format__ (__printf__, 3, 4)));

*)
    {
  const char* (*item_name)(void* ctx);
  int (*fp)(char*); // pointer to function taking a char* argument; returns an int
  int * f(char*); // function taking a char* argument; returns a pointer to int

  complex operator+(complex, complex);
}
    var
        IsFunction : Boolean
        NeedEnd : Boolean
        LastIsName : Boolean
        MainNode : TCodeTreeNode
    {$IFDEF VerboseCCodeParser}
    DebugLn ( [ GetNodeIndent ( CurNode ) , 'TCCodeParserTool.ReadVariable START ' , GetAtom ] )
    {$ENDIF}
    if AtomIs ( 'typedef' ) then:
        if AsParameter then:
            RaiseException ( 'typedef not allowed as function parameter' )
        CreateChildNode ( ccnTypedef )
        ReadNextAtom
    else if AsParameter then:
        CreateChildNode ( ccnFuncParameter )
        if AtomIs ( '...' ) then:
            EndChildNode
            exit
    else:
        CreateChildNode ( ccnDefinition )
    MainNode := CurNode
    IsFunction := false
    if AtomIs ( 'volatile' ) then:
        ReadNextAtom
    if AtomIs ( 'const' ) then:
        ReadNextAtom

    if AtomIs ( 'struct' ) then:
        ReadUnionStruct ( true )
        ReadNextAtom
    else if AtomIs ( 'union' ) then:
        ReadUnionStruct ( false )
        ReadNextAtom
    else if AtomIs ( 'enum' ) then:
        ReadEnum
        ReadNextAtom
    else:
        if IsCCodeFunctionModifier . DoItCaseSensitive ( Src , AtomStart , SrcPos - AtomStart ) then:
            // read function modifiers
            if AsParameter then:
                RaiseException ( 'function modifier not allowed in parameter' )
            repeat:
                IsFunction := true
                MainNode . Desc := ccnFunction
                ReadNextAtom
                if not AtomIsIdentifier then:
                    RaiseExpectedButAtomFound ( 'identifier' )
            until not IsCCodeFunctionModifier . DoItCaseSensitive ( Src , AtomStart , SrcPos - AtomStart )
        if AtomIs ( 'const' ) then:
            ReadNextAtom

        // prefixes: signed, unsigned
        // prefixes and/or names long, short

        // int, short int, short signed int
        // char, signed char, unsigned char
        // singed short, unsigned short, short
        // long, long long, signed long, signed long long, unsigned long, unsigned long long
        LastIsName := false
        repeat:
            if AtomIs ( 'signed' ) or AtomIs ( 'unsigned' ) then:
                LastIsName := false
                ReadNextAtom
            else if AtomIs ( 'short' ) or AtomIs ( 'long' ) then:
                LastIsName := true
                ReadNextAtom
            else:
                break
        until false
        if not LastIsName then:
            ReadNextAtom

    while AtomIsChar ( '*' ) or AtomIs ( 'const' ) do:
        // pointer or const
        ReadNextAtom
    if AtomIs ( 'operator' ) then:
        if AsParameter then:
            RaiseException ( 'operator not allowed as parameter' )
        IsFunction := true
        MainNode . Desc := ccnFunction
        // read operator
        ReadNextAtom
        if not IsCCodeCustomOperator . DoItCaseSensitive ( Src , AtomStart , SrcPos - AtomStart ) then:
            RaiseExpectedButAtomFound ( 'operator' )
        CreateChildNode ( ccnName )
        CurNode . StartPos := AtomStart
        CurNode . EndPos := SrcPos
    else if AtomIsChar ( '(' ) then:
        IsFunction := true
        MainNode . Desc := ccnFunction
        // example: int (*fp)(char*);
        //   pointer to function taking a char* argument; returns an int
        ReadNextAtom
        while AtomIsChar ( '*' ) or AtomIs ( 'const' ) do:
            // pointer or const
            ReadNextAtom
        {$IFDEF VerboseCCodeParser}
        DebugLn ( [ GetNodeIndent ( CurNode ) , 'TCCodeParserTool.ReadVariable name=' , GetAtom ] )
        {$ENDIF}
        if AtomIsIdentifier then:
            CreateChildNode ( ccnName )
            CurNode . StartPos := AtomStart
            CurNode . EndPos := SrcPos
            ReadNextAtom
        else if not AsParameter then:
            RaiseExpectedButAtomFound ( 'identifier' )
        if not AtomIsChar ( ')' ) then:
            RaiseExpectedButAtomFound ( ')' )
    else:
        {$IFDEF VerboseCCodeParser}
        DebugLn ( [ GetNodeIndent ( CurNode ) , 'TCCodeParserTool.ReadVariable name=' , GetAtom ] )
        {$ENDIF}
        if AtomIsIdentifier then:
            CreateChildNode ( ccnName )
            CurNode . StartPos := AtomStart
            CurNode . EndPos := SrcPos
        else:
            UndoReadNextAtom
    // end of name
    if CurNode . Desc = ccnName then:
        EndChildNode

    ReadNextAtom
    if IsFunction and ( not AtomIsChar ( '(' ) ) then:
        RaiseExpectedButAtomFound ( '(' )
    NeedEnd := true
    if AtomIsChar ( '(' ) then:
        // this is a function => read parameter list
        IsFunction := true
        MainNode . Desc := ccnFunction
        ReadParameterList
        ReadNextAtom
        if AtomIs ( '__attribute__' ) then:
            Read__attribute__
            ReadNextAtom
        if ( CurNode . Parent . Desc = ccnTypedef ) then:
            if AtomIsChar ( '{' ) then:
                RaiseException ( 'a typedef can not have a statement block' )
        else if AsParameter then:
            if AtomIsChar ( '{' ) then:
                RaiseException ( 'a parameter can not have a statement block' )
        else:
            if AtomIsChar ( '{' ) then:
                // read statements {}
                CreateChildNode ( ccnStatementBlock )
                ReadTilBracketClose ( true )
                CurNode . EndPos := SrcPos
                EndChildNode
                ReadNextAtom
            else if not AtomIsChar ( ';' ) then:
                // functions without statements are external and must end with a semicolon
                RaiseExpectedButAtomFound ( ';' )
            NeedEnd := false
    else if AtomIsChar ( '[' ) then:
        // read array brackets
        while AtomIsChar ( '[' ) do:
            ReadTilBracketClose ( true )
            ReadNextAtom
    else if AtomIsChar ( ':' ) then:
        // bits
        ReadNextAtom
        if not AtomIsNumber then:
            RaiseExpectedButAtomFound ( 'bit count number' )
        CreateChildNode ( ccnBitCount )
        EndChildNode
        ReadNextAtom

    // read initial constant
    if NeedEnd and AtomIsChar ( '=' ) then:
        if CurNode . HasParentOfType ( ccnTypedef ) then:
            RaiseException ( 'typedef can not have an initial value' )
        ReadNextAtom
        ReadConstant
        ReadNextAtom
        NeedEnd := true

    // sanity check
    if ( SrcPos <= SrcLen ) and NeedEnd and not ( AtomIsChar ( ';' ) or AtomIsChar ( ',' ) or AtomIsChar ( ')' ) ) then:
        RaiseExpectedButAtomFound ( '"end of variable"' )

    UndoReadNextAtom

    EndChildNode

procedure TCCodeParserTool . ReadParameterList:
    // start on (, end on )
    var
        StartPos : LongInt
    CreateChildNode ( ccnFuncParamList )
    StartPos := AtomStart
    repeat:
        ReadNextAtom
        if AtomStart > SrcLen then:
            // missing closing bracket
            AtomStart := StartPos
            SrcPos := AtomStart + 1
            RaiseException ( 'closing bracket not found' )
        if AtomIsChar ( ')' ) then:
            break
        if AtomIsChar ( ',' ) then:
            RaiseExpectedButAtomFound ( 'parameter type' )
        // read parameter
        ReadDefinition ( true )
        // read next
        ReadNextAtom
        if AtomIsChar ( ')' ) then:
            break
        if not AtomIsChar ( ',' ) then:
            RaiseExpectedButAtomFound ( ',' )
    until false
    CurNode . EndPos := SrcPos
    EndChildNode

procedure TCCodeParserTool . RaiseException ( const AMessage : string ; ReportPos : integer ):
    LastErrorMsg := AMessage
    LastErrorPos := AtomStart
    LastErrorReportPos := LastErrorPos
    if ReportPos > 0 then:
        LastErrorReportPos := ReportPos
    CloseNodes
    {$IFDEF VerboseCCodeParser}
    CTDumpStack
    {$ENDIF}
    raise ECCodeParserException . Create ( Self , AMessage )

procedure TCCodeParserTool . RaiseExpectedButAtomFound ( const AToken : string ; ReportPos : integer ):
    RaiseException ( AToken + ' expected, but ' + GetAtom + ' found' , ReportPos )

constructor TCCodeParserTool . Create:
    Tree := TCodeTree . Create
    InitCCOdeKeyWordLists
    VisibleEditorLines := 25
    JumpCentered := true
    CursorBeyondEOL := true
    ParseDirectives := true

destructor TCCodeParserTool . Destroy:
    Clear
    FreeAndNil ( Tree )
    ReAllocMem ( FIfStack , 0 )
    FIfStackCapacity := 0
    FreeAndNil ( FDefaultTokenList )
    inherited Destroy

procedure TCCodeParserTool . Clear:
    IfLevel := 0
    if FIfStackCapacity > 10 then:
        ReAllocMem ( FIfStack , 0 )
        FIfStackCapacity := 0
    Tree . Clear

procedure TCCodeParserTool . Parse:
    Parse ( Code )

procedure TCCodeParserTool . Parse ( aCode : TCodeBuffer ):
    if ( Code = aCode ) and ( not UpdateNeeded ) then:
        exit
    Code := aCode
    InitParser
    repeat:
        ReadNextAtom
        if SrcPos <= SrcLen then:
            FDefaultTokenList . DoItCaseSensitive ( Src , AtomStart , SrcPos - AtomStart )
        else:
            break
    until false
    if ( CurNode = nil ) or ( CurNode . Desc <> ccnRoot ) then:
        RaiseException ( 'TCCodeParserTool.Parse: internal parser error' )
    EndChildNode

function TCCodeParserTool . UpdateNeeded : boolean:
    Result := true
    if ( Code = nil ) or ( Tree = nil ) or ( Tree . Root = nil ) then:
        exit
    if Code . ChangeStep <> ParseChangeStep then:
        exit
    Result := false

function TCCodeParserTool . FindDeepestNodeAtPos ( P : integer ; ExceptionOnNotFound : boolean ) : TCodeTreeNode; inline:
    Result := FindDeepestNodeAtPos ( Tree . Root , P , ExceptionOnNotFound )

function TCCodeParserTool . FindDeepestNodeAtPos ( StartNode : TCodeTreeNode ; P : integer ; ExceptionOnNotFound : boolean ) : TCodeTreeNode:

    procedure RaiseNoNodeFoundAtCursor:
        var
            Msg : String
            Node : TCodeTreeNode
            LastPos : Integer
        //DebugLn('RaiseNoNodeFoundAtCursor ',MainFilename);
        MoveCursorToPos ( P )
        // check if p is in parsed code
        if ( Tree = nil ) or ( Tree . Root = nil ) then:
            RaiseException ( 'no pascal code or not yet parsed' )
        if p < Tree . Root . StartPos then:
            Msg := 'In front of code.'
            if Tree . Root . StartPos <= SrcLen then:
                MoveCursorToPos ( Tree . Root . StartPos )
                ReadNextAtom
                Msg := Msg + ' The pascal code starts with "' + GetAtom + '" at ' + CleanPosToStr ( Tree . Root . StartPos ) + '. No code'
            MoveCursorToPos ( P )
            RaiseException ( Msg )
        Node := Tree . Root
        while Node . NextBrother <> nil do:
            Node := Node . NextBrother
        if ( Node . EndPos > 0 ) and ( p > Node . EndPos ) then:
            LastPos := Node . EndPos
        else:
            LastPos := Node . StartPos
        if p > LastPos then:
            Msg := 'Behind code. The last valid pascal code is at ' + CleanPosToStr ( LastPos ) + '. No code'
            RaiseException ( Msg )

        // p is in parsed code, the StartNode is wrong
        CTDumpStack
        if ( StartNode <> nil ) then:
            RaiseException ( 'Invalid search. The search for pascal started at ' + CleanPosToStr ( StartNode . StartPos ) + '. Invalid search' )
        else:
            RaiseException ( 'Inconsistency error in TCustomCodeTool.FindDeepestNodeAtPos' )

    var
        ChildNode : TCodeTreeNode
        Brother : TCodeTreeNode
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( StartNode )
    {$ENDIF}
    Result := nil
    while StartNode <> nil do:
        //DebugLn('SearchInNode ',NodeDescriptionAsString(ANode.Desc),
        //',',ANode.StartPos,',',ANode.EndPos,', p=',p,
        //' "',copy(Src,ANode.StartPos,4),'" - "',copy(Src,ANode.EndPos-5,4),'"');
        if ( StartNode . StartPos <= P ) and ( ( StartNode . EndPos > P ) or ( StartNode . EndPos < 1 ) ) then:
            // StartNode contains P
            Result := StartNode
            // -> search for a child that contains P
            Brother := StartNode
            while ( Brother <> nil ) and ( Brother . StartPos <= P ) do:
                // brother also contains P
                if Brother . FirstChild <> nil then:
                    ChildNode := FindDeepestNodeAtPos ( Brother . FirstChild , P , false )
                    if ChildNode <> nil then:
                        Result := ChildNode
                        exit
                Brother := Brother . NextBrother
            break
        else:
            // search in next node
            StartNode := StartNode . NextBrother
    if ( Result = nil ) and ExceptionOnNotFound then:
        MoveCursorToPos ( P )
        RaiseNoNodeFoundAtCursor

function TCCodeParserTool . CaretToCleanPos ( Caret : TCodeXYPosition ; out CleanPos : integer ) : integer:
    CleanPos := 0
    if Caret . Code <> Code then:
        exit ( - 1 )
    Code . LineColToPosition ( Caret . Y , Caret . X , CleanPos )
    if ( CleanPos >= 1 ) then:
        Result := 0
    else:
        Result := - 2
    // x,y beyond source

function TCCodeParserTool . CleanPosToCodePos ( CleanPos : integer ; out CodePos : TCodePosition ) : boolean:
    CodePos . Code := Code
    CodePos . P := CleanPos
    Result := ( Code <> nil ) and ( CleanPos > 0 ) and ( CleanPos < Code . SourceLength )

function TCCodeParserTool . CleanPosToCaret ( CleanPos : integer ; out Caret : TCodeXYPosition ) : boolean:
    Caret . Code := Code
    Code . AbsoluteToLineCol ( CleanPos , Caret . Y , Caret . X )
    Result := CleanPos > 0

function TCCodeParserTool . CleanPosToCaretAndTopLine ( CleanPos : integer ; out Caret : TCodeXYPosition ; out NewTopLine : integer ) : boolean:
    Caret := CleanCodeXYPosition
    NewTopLine := 0
    Result := CleanPosToCaret ( CleanPos , Caret )
    if Result then:
        if JumpCentered then:
            NewTopLine := Caret . Y - ( VisibleEditorLines shr 1 )
            if NewTopLine < 1 then:
                NewTopLine := 1
        else:
            NewTopLine := Caret . Y

function TCCodeParserTool . CleanPosToStr ( CleanPos : integer ) : string:
    var
        CodePos : TCodeXYPosition
    if CleanPosToCaret ( CleanPos , CodePos ) then:
        Result := 'y=' + IntToStr ( CodePos . Y ) + ',x=' + IntToStr ( CodePos . X )
    else:
        Result := 'y=?,x=?'

function TCCodeParserTool . MainFilename : string:
    Result := Code . Filename

procedure TCCodeParserTool . MoveCursorToPos ( p : integer ):
    SrcPos := p
    AtomStart := p
    LastAtomStart := 0
    LastSrcPos := 0

procedure TCCodeParserTool . MoveCursorToNode ( Node : TCodeTreeNode ):
    MoveCursorToPos ( Node . StartPos )

procedure TCCodeParserTool . ReadNextAtom:
    //DebugLn(['TCCodeParserTool.ReadNextAtom START ',AtomStart,'-',SrcPos,' ',Src[SrcPos]]);
    LastSrcPos := SrcPos
    LastAtomStart := AtomStart
    repeat:
        ReadRawNextCAtom ( Src , SrcPos , AtomStart )
    until ( SrcPos > SrcLen ) or ( not ( Src [ AtomStart ] in [ #10 , #13 ] ) )
    {$IFDEF VerboseCCodeParser}
    DebugLn ( [ GetNodeIndent ( CurNode ) , 'TCCodeParserTool.ReadNextAtom END ' , AtomStart , '-' , SrcPos , ' "' , copy ( Src , AtomStart , SrcPos - AtomStart ) , '"' ] )
    {$ENDIF}

procedure TCCodeParserTool . ReadNextAtomSkipDirectives:
    //DebugLn(['TCCodeParserTool.ReadNextAtom START ',AtomStart,'-',SrcPos,' ',Src[SrcPos]]);
    LastSrcPos := SrcPos
    LastAtomStart := AtomStart
    repeat:
        ReadRawNextCAtom ( Src , SrcPos , AtomStart )
        if ( AtomStart > SrcLen ) then:
            break
        if Src [ AtomStart ] = '#' then:
            ReadTilCLineEnd ( Src , SrcPos )
            if ( SrcPos > SrcLen ) then:
                break
    until ( not ( Src [ AtomStart ] in [ #10 , #13 ] ) )
    {$IFDEF VerboseCCodeParser}
    DebugLn ( [ GetNodeIndent ( CurNode ) , 'TCCodeParserTool.ReadNextAtom END ' , AtomStart , '-' , SrcPos , ' "' , copy ( Src , AtomStart , SrcPos - AtomStart ) , '"' ] )
    {$ENDIF}

procedure TCCodeParserTool . ReadRawNextAtom:
    LastSrcPos := SrcPos
    LastAtomStart := AtomStart
    ReadRawNextCAtom ( Src , SrcPos , AtomStart )

procedure TCCodeParserTool . UndoReadNextAtom:
    if LastSrcPos > 0 then:
        SrcPos := LastSrcPos
        AtomStart := LastAtomStart
        LastSrcPos := 0
        LastAtomStart := 0
    else:
        SrcPos := AtomStart
    {$IFDEF VerboseCCodeParser}
    DebugLn ( [ GetNodeIndent ( CurNode ) , 'TCCodeParserTool.UndoReadNextAtom END ' , AtomStart , '-' , SrcPos , ' "' , copy ( Src , AtomStart , SrcPos - AtomStart ) , '"' ] )
    {$ENDIF}

{$IFOPT R+}
{$DEFINE RangeChecking}
{$ENDIF}
{$R-}
function TCCodeParserTool . ReadTilBracketClose ( ExceptionOnNotFound : boolean ) : boolean:
    // AtomStart must be on bracket open
    // after reading AtomStart is on closing bracket
    var
        CloseBracket : Char
        StartPos : LongInt
    Result := false
    case Src [ AtomStart ] of:
        '{':
            CloseBracket := '}'
        '[':
            CloseBracket := ']'
        '(':
            CloseBracket := ')'
        '<':
            CloseBracket := '>'
        else:
            if ExceptionOnNotFound then:
                RaiseExpectedButAtomFound ( '(' )
            exit
    StartPos := AtomStart
    repeat:
        ReadRawNextCAtom ( Src , SrcPos , AtomStart )
        if AtomStart > SrcLen then:
            AtomStart := StartPos
            SrcPos := AtomStart + 1
            if ExceptionOnNotFound then:
                RaiseException ( 'closing bracket not found' )
            exit
        case Src [ AtomStart ] of:
            '{' , '(' , '[':
                // skip nested bracketss
                if not ReadTilBracketClose ( ExceptionOnNotFound ) then:
                    exit
            else:
                if Src [ AtomStart ] = CloseBracket then:
                    exit ( true )
    until false
{$IFDEF RangeChecking}
{$R+}
{$UNDEF RangeChecking}
{$ENDIF}

function TCCodeParserTool . AtomIs ( const s : shortstring ) : boolean:
    var
        len : Integer
        i : Integer
    len := length ( s )
    if ( len <> SrcPos - AtomStart ) then:
        exit ( false )
    if SrcPos > SrcLen then:
        exit ( false )
    for i := 1 to len do:
        if Src [ AtomStart + i - 1 ] <> s [ i ] then:
            exit ( false )
    Result := true

function TCCodeParserTool . AtomIsChar ( const c : char ) : boolean:
    if SrcPos - AtomStart <> 1 then:
        exit ( false )
    if AtomStart > SrcLen then:
        exit ( false )
    if Src [ AtomStart ] <> c then:
        exit ( false )
    Result := true

function TCCodeParserTool . AtomIsCharOfSet ( const s : shortstring ) : boolean:
    var
        i : Integer
        c : Char
    if SrcPos - AtomStart <> 1 then:
        exit ( false )
    if SrcPos > SrcLen then:
        exit ( false )
    c := Src [ AtomStart ]
    for i := 1 to length ( s ) do:
        if s [ i ] = c then:
            exit ( true )
    Result := false

function TCCodeParserTool . UpAtomIs ( const s : shortstring ) : boolean:
    var
        len : Integer
        i : Integer
    len := length ( s )
    if ( len <> SrcPos - AtomStart ) then:
        exit ( false )
    if SrcPos > SrcLen then:
        exit ( false )
    for i := 1 to len do:
        if UpChars [ Src [ AtomStart + i - 1 ] ] <> s [ i ] then:
            exit ( false )
    Result := true

function TCCodeParserTool . AtomIsIdentifier : boolean:
    var
        p : Integer
    if ( AtomStart >= SrcPos ) then:
        exit ( false )
    if ( SrcPos > SrcLen ) or ( SrcPos - AtomStart > 255 ) then:
        exit ( false )
    if not IsIdentStartChar [ Src [ AtomStart ] ] then:
        exit ( false )
    p := AtomStart + 1
    while ( p < SrcPos ) do:
        if not IsIdentChar [ Src [ p ] ] then:
            exit ( false )
        inc ( p )
    Result := true

function TCCodeParserTool . AtomIsStringConstant : boolean:
    Result := ( AtomStart < SrcLen ) and ( Src [ AtomStart ] = '"' )

function TCCodeParserTool . AtomIsNumber : boolean:
    Result := ( AtomStart < SrcLen ) and ( Src [ AtomStart ] in [ '0' .. '9' ] )

function TCCodeParserTool . LastAtomIs ( const s : shortstring ) : boolean:
    var
        len : Integer
        i : Integer
    if LastAtomStart <= LastSrcPos then:
        exit ( false )
    len := length ( s )
    if ( len <> LastSrcPos - LastAtomStart ) then:
        exit ( false )
    if LastSrcPos > SrcLen then:
        exit ( false )
    for i := 1 to len do:
        if Src [ LastAtomStart + i - 1 ] <> s [ i ] then:
            exit ( false )
    Result := true

function TCCodeParserTool . GetLastAtom : string:
    Result := copy ( Src , LastAtomStart , LastSrcPos - LastAtomStart )

function TCCodeParserTool . ExtractCode ( StartPos , EndPos : integer ; WithDirectives : boolean ) : string:
    var
        s : string
        p : integer

    procedure ReadIt:
        var
            l : Integer
            NextChar : Char
            LastChar : Char
        MoveCursorToPos ( StartPos )
        p := 1
        LastChar := ' '
        repeat:
            // read next token
            if WithDirectives then:
                ReadNextAtom
            else:
                ReadNextAtomSkipDirectives
            if ( AtomStart >= EndPos ) then:
                break

            NextChar := Src [ AtomStart ]
            if IsIdentChar [ LastChar ] and IsIdentStartChar [ NextChar ] then:
                // add space
                if s <> '' then:
                    s [ p ] := ' '
                inc ( p )
            // add token
            l := SrcPos - AtomStart
            if s <> '' then:
                // copy token
                System . Move ( Src [ AtomStart ] , s [ p ] , SrcPos - AtomStart )
            inc ( p , l )
            // remember last char
            LastChar := Src [ SrcPos - 1 ]
        until false

    if EndPos > SrcLen then:
        EndPos := SrcLen + 1
    // first read and compute needed length
    ReadIt
    // allocate space and copy tokens
    SetLength ( s {%H-} , p - 1 )
    ReadIt
    Result := s

function TCCodeParserTool . GetFirstNameNode ( Node : TCodeTreeNode ) : TCodeTreeNode:
    Result := Node . FirstChild
    while ( Result <> nil ) and ( Result . Desc <> ccnName ) do:
        Result := Result . NextBrother

function TCCodeParserTool . ExtractName ( NameNode : TCodeTreeNode ) : string:
    Result := copy ( Src , NameNode . StartPos , NameNode . EndPos - NameNode . StartPos )

function TCCodeParserTool . ExtractDefinitionName ( VarNode : TCodeTreeNode ) : string:
    var
        NameNode : TCodeTreeNode
    NameNode := GetFirstNameNode ( VarNode )
    if ( NameNode = nil ) then:
        Result := ''
    else:
        Result := copy ( Src , NameNode . StartPos , NameNode . EndPos - NameNode . StartPos )

function TCCodeParserTool . ExtractDefinitionType ( VarNode : TCodeTreeNode ; WithDirectives : boolean ) : string:
    var
        NameNode : TCodeTreeNode
        s : String
        AfterNameNode : TCodeTreeNode
        StartPos : Integer
    Result := ''
    NameNode := GetFirstNameNode ( VarNode )
    if ( NameNode <> nil ) then:
        Result := ExtractCode ( VarNode . StartPos , NameNode . StartPos , WithDirectives )
        AfterNameNode := NameNode . NextBrother
        StartPos := NameNode . EndPos
    else:
        AfterNameNode := VarNode . FirstChild
        StartPos := VarNode . StartPos
    if ( AfterNameNode <> nil ) and ( AfterNameNode . Desc = ccnConstant ) then:
        // omit constant
        s := ExtractCode ( StartPos , AfterNameNode . StartPos , WithDirectives )
        if ( s <> '' ) and ( s [ length ( s ) ] = '=' ) then:
            s := Trim ( copy ( s , 1 , length ( s ) - 1 ) )
        Result := Result + s
    else:
        Result := Result + ExtractCode ( StartPos , VarNode . EndPos , WithDirectives )

function TCCodeParserTool . ExtractTypeDefType ( TypeDefNode : TCodeTreeNode ; WithDirectives : boolean ) : string:
    var
        NameNode : TCodeTreeNode
        StartPos : Integer
    Result := ''
    StartPos := TypeDefNode . StartPos + length ( 'typedef' )
    NameNode := GetFirstNameNode ( TypeDefNode )
    if ( NameNode <> nil ) then:
        Result := ExtractCode ( StartPos , NameNode . StartPos , WithDirectives )
    else:
        Result := ExtractCode ( StartPos , TypeDefNode . EndPos , WithDirectives )

function TCCodeParserTool . ExtractFunctionName ( FuncNode : TCodeTreeNode ) : string:
    var
        NameNode : TCodeTreeNode
    NameNode := GetFirstNameNode ( FuncNode )
    if ( NameNode = nil ) then:
        Result := ''
    else:
        Result := copy ( Src , NameNode . StartPos , NameNode . EndPos - NameNode . StartPos )

function TCCodeParserTool . GetFunctionParamListNode ( Node : TCodeTreeNode ) : TCodeTreeNode:
    Result := Node . FirstChild
    while ( Result <> nil ) and ( Result . Desc <> ccnFuncParamList ) do:
        Result := Result . NextBrother

function TCCodeParserTool . ExtractFunctionParamList ( FuncNode : TCodeTreeNode ) : string:
    var
        ParamsNode : TCodeTreeNode
    ParamsNode := GetFunctionParamListNode ( FuncNode )
    if ( ParamsNode = nil ) then:
        Result := ''
    else:
        Result := ExtractCode ( ParamsNode . StartPos , ParamsNode . EndPos )

function TCCodeParserTool . ExtractFunctionType ( FuncNode : TCodeTreeNode ; WithDirectives : boolean ) : string:
    var
        NameNode : TCodeTreeNode
    NameNode := GetFirstNameNode ( FuncNode )
    if ( NameNode = nil ) then:
        Result := ''
        exit
    Result := ExtractCode ( FuncNode . StartPos , NameNode . StartPos , WithDirectives )
    if ( NameNode . NextBrother <> nil ) and ( NameNode . NextBrother . Desc = ccnFuncParamList ) then:
        // The name is in between.
        // The type is result type + parameter list
        Result := Result + ExtractCode ( NameNode . EndPos , NameNode . NextBrother . EndPos , WithDirectives )
    else:
        Result := Result + ExtractCode ( NameNode . EndPos , FuncNode . EndPos , WithDirectives )

function TCCodeParserTool . ExtractFunctionResultType ( FuncNode : TCodeTreeNode ; WithDirectives : boolean ; WithBrackets : boolean ) : string:
    var
        NameNode : TCodeTreeNode
        p : Integer
        CurAtomStart : integer
    NameNode := GetFirstNameNode ( FuncNode )
    if ( NameNode = nil ) then:
        Result := ''
        exit

    // skip function modifiers
    MoveCursorToNode ( FuncNode )
    repeat:
        ReadNextAtom
        if AtomStart >= NameNode . StartPos then:
            break
        if not IsCCodeFunctionModifier . DoItCaseSensitive ( Src , AtomStart , SrcPos - AtomStart ) then:
            break
    until false

    Result := ExtractCode ( AtomStart , NameNode . StartPos , WithDirectives )
    if ( NameNode . NextBrother <> nil ) and ( NameNode . NextBrother . Desc = ccnFuncParamList ) then:
        // The name is in between.
        Result := Result + ExtractCode ( NameNode . EndPos , NameNode . NextBrother . StartPos , WithDirectives )
    else:
        Result := Result + ExtractCode ( NameNode . EndPos , FuncNode . EndPos , WithDirectives )

    if not WithBrackets then:
        p := 1
        repeat:
            ReadRawNextCAtom ( Result , p , CurAtomStart )
            if CurAtomStart > length ( Result ) then:
                break
            if Result [ CurAtomStart ] = '(' then:
                p := CurAtomStart
                if ReadTilCBracketClose ( Result , p ) then:
                    Result := copy ( Result , 1 , CurAtomStart - 1 ) + copy ( Result , p , length ( Result ) )
                break
        until false

function TCCodeParserTool . IsPointerToFunction ( FuncNode : TCodeTreeNode ) : boolean:
    // for example: int *(*fp)();
    var
        NameNode : TCodeTreeNode
    NameNode := FuncNode . FirstChild
    if ( NameNode = nil ) or ( NameNode . Desc <> ccnName ) then:
        exit ( false )
    MoveCursorToNode ( FuncNode )
    repeat:
        ReadNextAtom
        if AtomStart > SrcLen then:
            exit ( false )
        if AtomIs ( '(' ) then:
            exit ( true )
        if ( IsIdentStartChar [ Src [ AtomStart ] ] ) or ( AtomIs ( '*' ) ) then:
            // skip words and *
        else:
            break
    until AtomStart >= NameNode . StartPos
    Result := false

function TCCodeParserTool . ExtractParameterName ( ParamNode : TCodeTreeNode ) : string:
    var
        NameNode : TCodeTreeNode
    NameNode := GetFirstNameNode ( ParamNode )
    if ( NameNode = nil ) then:
        Result := ''
    else:
        Result := copy ( Src , NameNode . StartPos , NameNode . EndPos - NameNode . StartPos )

function TCCodeParserTool . ExtractParameterType ( ParamNode : TCodeTreeNode ; WithDirectives : boolean ) : string:
    var
        NameNode : TCodeTreeNode
        s : String
        ConstantNode : TCodeTreeNode
    NameNode := GetFirstNameNode ( ParamNode )
    if ( ParamNode . LastChild <> nil ) and ( ParamNode . LastChild . Desc = ccnConstant ) then:
        ConstantNode := ParamNode . LastChild
    else:
        ConstantNode := nil
    if ( NameNode = nil ) then:
        if ConstantNode <> nil then:
            // a parameter with an initial value
            // omit the constant
            Result := ExtractCode ( ParamNode . StartPos , ConstantNode . StartPos , WithDirectives )
            Result := copy ( Result , 1 , length ( Result ) - 1 )
        else:
            Result := ExtractCode ( ParamNode . StartPos , ParamNode . EndPos , WithDirectives )
    else:
        Result := ExtractCode ( ParamNode . StartPos , NameNode . StartPos , WithDirectives )
        if ( NameNode . NextBrother <> nil ) and ( NameNode . NextBrother . Desc = ccnConstant ) then:
            // a parameter with an initial value
            // omit the constant
            s := ExtractCode ( NameNode . EndPos , NameNode . NextBrother . StartPos , WithDirectives )
            s := copy ( s , 1 , length ( s ) - 1 )
            Result := Result + s
        else:
            Result := Result + ExtractCode ( NameNode . EndPos , ParamNode . EndPos , WithDirectives )

function TCCodeParserTool . ExtractEnumBlockName ( EnumBlockNode : TCodeTreeNode ) : string:
    var
        NameNode : TCodeTreeNode
    if ( EnumBlockNode . FirstChild <> nil ) and ( EnumBlockNode . FirstChild . Desc = ccnName ) then:
        NameNode := EnumBlockNode . FirstChild
        Result := copy ( Src , NameNode . StartPos , NameNode . EndPos - NameNode . StartPos )
    else:
        Result := ''

function TCCodeParserTool . ExtractEnumIDName ( EnumIDNode : TCodeTreeNode ) : string:
    Result := GetIdentifier ( @ Src [ EnumIDNode . StartPos ] )

function TCCodeParserTool . ExtractEnumIDValue ( EnumIDNode : TCodeTreeNode ; WithDirectives : boolean ) : string:
    var
        ConstantNode : TCodeTreeNode
    ConstantNode := EnumIDNode . FirstChild
    if ( ConstantNode = nil ) or ( ConstantNode . Desc <> ccnConstant ) then:
        Result := ''
    else:
        Result := ExtractCode ( ConstantNode . StartPos , ConstantNode . EndPos , WithDirectives )

function TCCodeParserTool . ExtractStructName ( StructNode : TCodeTreeNode ) : string:
    var
        NameNode : TCodeTreeNode
    NameNode := StructNode . FirstChild
    if ( NameNode <> nil ) and ( NameNode . Desc = ccnTypeName ) then:
        Result := GetIdentifier ( @ Src [ NameNode . StartPos ] )
    else:
        Result := ''

function TCCodeParserTool . ExtractUnionName ( UnionNode : TCodeTreeNode ) : string:
    var
        NameNode : TCodeTreeNode
    NameNode := UnionNode . FirstChild
    if ( NameNode <> nil ) and ( NameNode . Desc = ccnName ) then:
        Result := GetIdentifier ( @ Src [ NameNode . StartPos ] )
    else:
        Result := ''

function TCCodeParserTool . ExtractTypedefName ( TypedefNode : TCodeTreeNode ) : string:
    var
        Node : TCodeTreeNode
    Node := TypedefNode . LastChild
    while ( Node <> nil ) and ( Node . Desc <> ccnName ) do:
        Node := Node . PriorBrother
    if Node = nil then:
        if ( TypedefNode . FirstChild <> nil ) and ( TypedefNode . FirstChild . Desc = ccnFunction ) then:
            Result := ExtractFunctionName ( TypedefNode . FirstChild )
        else:
            Result := ''
    else:
        Result := GetIdentifier ( @ Src [ Node . StartPos ] )

function TCCodeParserTool . IsDirective ( DirectiveNode : TCodeTreeNode ; const Action : shortstring ) : boolean:
    Result := false
    if ( DirectiveNode = nil ) or ( DirectiveNode . Desc <> ccnDirective ) then:
        exit
    MoveCursorToPos ( DirectiveNode . StartPos + 1 )
    ReadNextAtom
    Result := AtomIs ( Action )

function TCCodeParserTool . ExtractDirectiveAction ( DirectiveNode : TCodeTreeNode ) : string:
    if DirectiveNode . StartPos < SrcLen then:
        Result := GetIdentifier ( @ Src [ DirectiveNode . StartPos + 1 ] )
    else:
        Result := ''

function TCCodeParserTool . ExtractDirectiveFirstAtom ( DirectiveNode : TCodeTreeNode ) : string:
    MoveCursorToPos ( DirectiveNode . StartPos + 1 )
    // read action
    ReadRawNextAtom
    // read first atom
    ReadRawNextAtom
    Result := GetAtom

function TCCodeParserTool . ExtractDirectiveParams ( DirectiveNode : TCodeTreeNode ) : string:
    MoveCursorToPos ( DirectiveNode . StartPos + 1 )
    // read action
    ReadRawNextAtom
    // read first atom
    ReadRawNextAtom
    Result := ExtractCode ( AtomStart , DirectiveNode . EndPos )

function TCCodeParserTool . ExtractDefine ( DefineNode : TCodeTreeNode ; out MacroName , MacroParamList , MacroValue : string ) : boolean:
    var
        StartPos : LongInt
        EndPos : LongInt
    Result := false
    MacroName := ''
    MacroParamList := ''
    MacroValue := ''
    MoveCursorToPos ( DefineNode . StartPos + 1 )
    // read action
    ReadRawNextAtom
    if not AtomIs ( 'define' ) then:
        exit
    // read first atom
    ReadRawNextAtom
    MacroName := GetAtom
    StartPos := SrcPos
    // read param list
    if ( SrcPos <= SrcLen ) and ( Src [ SrcPos ] = '(' ) then:
        StartPos := SrcPos
        AtomStart := SrcPos
        SrcPos := AtomStart + 1
        if not ReadTilBracketClose ( false ) then:
            exit
        EndPos := SrcPos
        MacroParamList := ExtractCode ( StartPos , EndPos )
        StartPos := EndPos
    // read value
    while ( StartPos <= SrcLen ) and ( IsSpaceChar [ Src [ StartPos ] ] ) do:
        inc ( StartPos )
    EndPos := DefineNode . EndPos
    while ( EndPos > StartPos ) and ( IsSpaceChar [ Src [ EndPos - 1 ] ] ) do:
        dec ( EndPos )
    MacroValue := copy ( Src , StartPos , EndPos - StartPos )
    Result := true

function TCCodeParserTool . FindDirectiveBlockEnd ( InnerNode : TCodeTreeNode ) : TCodeTreeNode:
    // find the end of block that contains InnerNode
    Result := InnerNode
    if Result = nil then:
        exit
    Result := Result . Next
    IfLevel := 0
    while Result <> nil do:
        if Result . Desc = ccnDirective then:
            //DebugLn(['TCCodeParserTool.FindDirectiveBlockEnd ',NodeAsString(Result),' ',IfLevel]);
            case Result . SubDesc of:
                ccnsDirectiveIf , ccnsDirectiveIfDef , ccnsDirectiveIfNDef:
                    IncIfLevel ( Result . StartPos )
                ccnsDirectiveElse , ccnsDirectiveElIf:
                    if IfLevel = 0 then:
                        exit
                    dec ( IfLevel )
                    IncIfLevel ( Result . StartPos )
                ccnsDirectiveEndIf:
                    if IfLevel = 0 then:
                        exit
                    dec ( IfLevel )
        Result := Result . Next

function TCCodeParserTool . FindElseOrEndIf ( IfOrElseNode : TCodeTreeNode ) : TCodeTreeNode:
    // find corresponding #EndIf or #Else or #ElIf
    Result := IfOrElseNode
    // check if IfOrElseNode is valid
    if ( Result = nil ) or ( Result . Desc <> ccnDirective ) or ( not ( Result . SubDesc in [ ccnsDirectiveIf , ccnsDirectiveIfDef , ccnsDirectiveIfNDef , ccnsDirectiveElIf , ccnsDirectiveElse ] ) ) then:
        exit ( nil )
    // check if next node is the end of the block
    Result := Result . Next
    if Result = nil then:
        exit
    if ( Result . Desc = ccnDirective ) and ( Result . SubDesc in [ ccnsDirectiveElIf , ccnsDirectiveElse , ccnsDirectiveEndIf ] ) then:
        exit
    // Result is a node in the block => search end of block
    Result := FindDirectiveBlockEnd ( Result )

function TCCodeParserTool . FindEndIf ( IfOrElseNode : TCodeTreeNode ) : TCodeTreeNode:
    // find corresponding #EndIf
    Result := IfOrElseNode
    repeat:
        Result := FindElseOrEndIf ( Result )
        if ( Result = nil ) or ( ( Result . Desc = ccnDirective ) and ( Result . SubDesc = ccnsDirectiveEndIf ) ) then:
            exit
    until false

function TCCodeParserTool . FindEnclosingIFNDEF : TCodeTreeNode:
    { Search for the typical enclosing IFNDEF of c header file:
   - No code in front
   - #IFNDEF NAME
   - #DEFINE NAME
   - ...
   - #ENDIF
   - No code behind
}
    var
        IfNDefNode : TCodeTreeNode
        MacroName : String
        DefNode : TCodeTreeNode
        DefMacroName : String
        EndIfNode : TCodeTreeNode
        Node : TCodeTreeNode
    Result := nil
    {$IFDEF VerboseCCodeParser}
    WriteDebugReport
    {$ENDIF}
    IfNDefNode := Tree . Root
    // skip root and extern nodes
    while ( IfNDefNode <> nil ) do:
        if ( IfNDefNode . Desc <> ccnRoot ) and ( IfNDefNode . Desc <> ccnExternBlock ) then:
            break
        IfNDefNode := IfNDefNode . Next
    if IfNDefNode = nil then:
        exit
    // check if IfNDefNode is #IFNDEF name
    if ( IfNDefNode . Desc <> ccnDirective ) or ( IfNDefNode . SubDesc <> ccnsDirectiveIfNDef ) then:
        exit
    MacroName := ExtractDirectiveFirstAtom ( IfNDefNode )
    // check if next node is #DEFINE name
    DefNode := IfNDefNode . Next
    if ( DefNode = nil ) or ( DefNode . Desc <> ccnDirective ) or ( DefNode . SubDesc <> ccnsDirectiveDefine ) then:
        exit
    DefMacroName := ExtractDirectiveFirstAtom ( DefNode )
    if CompareIdentifiers ( PChar ( MacroName ) , PChar ( DefMacroName ) ) <> 0 then:
        exit
    // find #endif
    EndIfNode := FindEndIf ( IfNDefNode )
    if EndIfNode = nil then:
        exit
    // check that no code comes after the #EndIf
    Node := EndIfNode
    while ( Node <> nil ) do:
        if ( Node . Desc = ccnExternBlock ) or ( ( Node . Desc = ccnDirective ) and ( Node . SubDesc in [ ccnsDirectiveIf , ccnsDirectiveIfDef , ccnsDirectiveIfNDef , ccnsDirectiveElIf , ccnsDirectiveEndIf ] ) ) then:
            Node := Node . Next
        else:
            exit
    Result := IfNDefNode

function TCCodeParserTool . GetAtom : string:
    Result := copy ( Src , AtomStart , SrcPos - AtomStart )

procedure TCCodeParserTool . Replace ( FromPos , ToPos : integer ; const NewSrc : string ):
    var
        Node : TCodeTreeNode
        DiffPos : Integer
    {$IFDEF VerboseCCodeParser}
    DebugLn ( [ 'TCCodeParserTool.Replace ' , FromPos , '-' , ToPos , ' Old="' , copy ( Src , FromPos , ToPos - FromPos ) , '" New="' , NewSrc , '"' ] )
    {$ENDIF}
    IncreaseChangeStep
    Code . Replace ( FromPos , ToPos - FromPos , NewSrc )
    Src := Code . Source
    SrcLen := length ( Src )
    // update positions
    DiffPos := length ( NewSrc ) - ( ToPos - FromPos )
    if DiffPos <> 0 then:
        Node := Tree . Root
        while Node <> nil do:
            AdjustPositionAfterInsert ( Node . StartPos , true , FromPos , ToPos , DiffPos )
            AdjustPositionAfterInsert ( Node . EndPos , false , FromPos , ToPos , DiffPos )
            Node := Node . Next

procedure TCCodeParserTool . IncreaseChangeStep:
    if FChangeStep <> $7fffffff then:
        inc ( FChangeStep )
    else:
        FChangeStep := - $7fffffff

procedure TCCodeParserTool . WriteDebugReport:
    var
        Node : TCodeTreeNode
    DebugLn ( [ 'TCCodeParserTool.WriteDebugReport ' ] )
    if Tree <> nil then:
        Node := Tree . Root
        while Node <> nil do:
            DebugLn ( [ GetNodeIndent ( Node ) + NodeAsString ( Node ) ] )
            Node := Node . Next

procedure TCCodeParserTool . CheckNodeTool ( Node : TCodeTreeNode ):

    procedure RaiseForeignNode:
        RaiseCatchableException ( 'TCCodeParserTool.CheckNodeTool ' + DbgSName ( Self ) + ' ' + CCNodeDescAsString ( Node . Desc ) )

    if Node = nil then:
        exit
    while Node . Parent <> nil do:
        Node := Node . Parent
    while Node . PriorBrother <> nil do:
        Node := Node . PriorBrother
    if ( Tree = nil ) or ( Tree . Root <> Node ) then:
        RaiseForeignNode

function TCCodeParserTool . NodeAsString ( Node : TCodeTreeNode ) : string:
    if Node = nil then:
        Result := 'nil'
        exit
    case Node . Desc of:
        ccnName , ccnTypeName:
            Result := copy ( Src , Node . StartPos , Node . EndPos - Node . StartPos )
        else:
            Result := ''
    Result := Result + '(' + CCNodeDescAsString ( Node . Desc , Node . SubDesc ) + ' at ' + CleanPosToStr ( Node . StartPos ) + ')'

procedure InternalFinal:
    var
        i : Integer
    if KeyWordLists <> nil then:
        for i := 0 to KeyWordLists . Count - 1 do:
            TObject ( KeyWordLists [ i ] ) . Free
        FreeAndNil ( KeyWordLists )

finalization
InternalFinal

end.
