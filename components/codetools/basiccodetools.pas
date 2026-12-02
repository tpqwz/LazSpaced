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
    Basic pascal code functions. Many of the functions have counterparts in the
    code tools, which are faster, more flexible and aware of compiler settings
    and directives.
}
unit BasicCodeTools

{$ifdef FPC}
{$mode objfpc}
{$else}
{$ifdef MSWindows}
{$define Windows}
{$endif}
{$endif}
{$H+}
{$inline on}

interface

// LazUtils
// Codetools
uses Classes , SysUtils , StrUtils , AVL_Tree , LazFileUtils , LazStringUtils , LazUTF8 , SourceLog , KeywordFuncLists , FileProcs

//----------------------------------------------------------------------------
{ These functions are used by the codetools }

// comments
function FindNextNonSpace ( const ASource : string ; StartPos : integer ) : integer
function FindPrevNonSpace ( const ASource : string ; StartPos : integer ) : integer
function FindCommentEnd ( const ASource : string ; StartPos : integer ; NestedComments : boolean ) : integer; overload;
function FindCommentEnd ( Src : PChar ; NestedComments : boolean ) : PChar; overload;
function IsCommentEnd ( const ASource : string ; EndPos : integer ) : boolean
function FindNextComment ( const ASource : string ; StartPos : integer ; MaxPos : integer = 0 ) : integer
procedure FindCommentsInRange ( const Src : string ; StartPos , EndPos : integer ; out FirstCommentStart , FirstAtomStart , LastCommentEnd , LastAtomEnd : integer ; NestedComments : boolean = false )
function FindNextCompilerDirective ( const ASource : string ; StartPos : integer ; NestedComments : boolean ; MaxPos : integer = - 1 ) : integer
function FindNextCompilerDirectiveWithName ( const ASource : string ; StartPos : integer ; const DirectiveName : string ; NestedComments : boolean ; out ParamPos : integer ) : integer
function FindNextIncludeDirective ( const ASource : string ; StartPos : integer ; NestedComments : boolean ; out FilenameStartPos , FileNameEndPos , CommentStartPos , CommentEndPos : integer ) : integer
function FindNextIDEDirective ( const ASource : string ; StartPos : integer ; NestedComments : boolean ; EndPos : integer = 0 ) : integer
function CleanCodeFromComments ( const Src : string ; NestedComments : boolean ; KeepDirectives : boolean = false ; KeepVerbosityDirectives : boolean = false ) : string
function ExtractCommentContent ( const ASource : string ; CommentStart : integer ; NestedComments : boolean ; TrimStart : boolean = false ; TrimEnd : boolean = false ; TrimPasDoc : boolean = false ) : string
function FindMainUnitHint ( const ASource : string ; out Filename : string ) : boolean
function InEmptyLine ( const ASource : string ; StartPos : integer ) : boolean
function SkipResourceDirective ( const ASource : string ; StartPos , EndPos : integer ; NestedComments : boolean ) : integer

// indent
function GetLineIndent ( const Source : string ; Position : integer ) : integer
function GetLineIndentWithTabs ( const Source : string ; Position : integer ; TabWidth : integer ) : integer
function GetPosInLine ( const Source : string ; Position : integer ) : integer
// 0 based
function GetBlockMinIndent ( const Source : string ; StartPos , EndPos : integer ) : integer
function GetIndentStr ( Indent : integer ; TabWidth : integer = 0 ) : string
procedure IndentText ( const Source : string ; Indent , TabWidth : integer ; out NewSource : string )
function FindFirstNonSpaceCharInLine ( const Source : string ; Position : integer ) : integer
function IsFirstNonSpaceCharInLine ( const Source : string ; Position : integer ) : boolean
procedure GuessIndentSize ( const Source : string ; var IndentSize : integer ; TabWidth : integer = 2 ; MaxLineCount : integer = 10000 )
function ReIndent ( const Source : string ; OldIndent , OldTabWidth , NewIndent , NewTabWidth : integer ) : string

// identifiers
procedure GetIdentStartEndAtPosition ( const Source : string ; Position : integer ; out IdentStart , IdentEnd : integer )
function GetIdentStartPosition ( const Source : string ; Position : integer ) : integer
function GetIdentLen ( Identifier : PChar ) : integer
function GetIdentifier ( Identifier : PChar ; aSkipAmp : Boolean = True ; IsDottedIdent : Boolean = False ) : string
function FindNextIdentifier ( const Source : string ; StartPos , MaxPos : integer ) : integer
function FindNextIdentifierSkipStrings ( const Source : string ; StartPos , MaxPos : integer ) : integer
function IsValidDottedIdent ( const Ident : string ; AllowDots : Boolean = True ) : Boolean
// as sysutils.IsValidIdent, but faster and supports &
function IsValidIdentPair ( const NamePair : string ) : boolean
// true if exactly two identifiers separated by a dot
function IsValidIdentPair ( const NamePair : string ; out First , Second : string ) : boolean
function ExtractPasIdentifier ( const Ident : string ; AllowDots : Boolean ) : string
// removes non identifier chars

// line/code ends
function SrcPosToLineCol ( const s : string ; Position : integer ; out Line , Col : integer ) : boolean
procedure GetLineStartEndAtPosition ( const Source : string ; Position : integer ; out LineStart , LineEnd : integer )
// LineEnd at first line break character
function GetLineStartPosition ( const Source : string ; Position : integer ) : integer
function GetLineInSrc ( const Source : string ; Position : integer ) : string
function LineEndCount ( const Txt : string ) : integer; inline;
function LineEndCount ( const Txt : string ; out LengthOfLastLine : integer ) : integer; inline;
function LineEndCount ( const Txt : string ; StartPos , EndPos : integer ; out LengthOfLastLine : integer ) : integer
function EmptyCodeLineCount ( const Source : string ; StartPos , EndPos : integer ; NestedComments : boolean ) : integer
function PositionsInSameLine ( const Source : string ; Pos1 , Pos2 : integer ) : boolean
function FindLineEndOrCodeInFrontOfPosition ( const Source : string ; Position , MinPosition : integer ; NestedComments : boolean ; StopAtDirectives : boolean = true ; SkipSemicolonComma : boolean = true ; SkipEmptyLines : boolean = false ) : integer
function FindLineEndOrCodeAfterPosition ( const Source : string ; Position , MaxPosition : integer ; NestedComments : boolean ; StopAtDirectives : boolean = true ; SkipEmptyLines : boolean = false ; IncludeLineEnd : boolean = false ) : integer
function FindFirstLineEndInFrontOfInCode ( const Source : string ; Position , MinPosition : integer ; NestedComments : boolean ) : integer
function FindFirstLineEndAfterInCode ( const Source : string ; Position , MaxPosition : integer ; NestedComments : boolean ) : integer
function ChompLineEndsAtEnd ( const s : string ) : string
function ChompOneLineEndAtEnd ( const s : string ) : string
function TrimLineEnds ( const s : string ; TrimStart , TrimEnd : boolean ) : string

// brackets
function GetBracketLvl ( const Src : string ; StartPos , EndPos : integer ; NestedComments : boolean ) : integer

// replacements
function ReplacementNeedsLineEnd ( const Source : string ; FromPos , ToPos , NewLength , MaxLineLength : integer ) : boolean
function CountNeededLineEndsToAddForward ( const Src : string ; StartPos , MinLineEnds : integer ) : integer
function CountNeededLineEndsToAddBackward ( const Src : string ; StartPos , MinLineEnds : integer ) : integer
procedure AdjustPositionAfterInsert ( var p : integer ; IsStart : boolean ; FromPos , ToPos , DiffPos : integer )

// comparison
function CompareText ( Txt1 : PChar ; Len1 : integer ; Txt2 : PChar ; Len2 : integer ; CaseSensitive : boolean ) : integer; overload;
function CompareTextCT ( const Txt1 , Txt2 : string ; CaseSensitive : boolean = false ) : integer; overload;
function CompareText ( Txt1 : PChar ; Len1 : integer ; Txt2 : PChar ; Len2 : integer ; CaseSensitive , IgnoreSpace : boolean ) : integer; overload;
function CompareTextIgnoringSpace ( const Txt1 , Txt2 : string ; CaseSensitive : boolean ) : integer
function CompareTextIgnoringSpace ( Txt1 : PChar ; Len1 : integer ; Txt2 : PChar ; Len2 : integer ; CaseSensitive : boolean ) : integer
function CompareAnsiStringIgnoringSpaceIgnoreCase ( Txt1 , Txt2 : pointer ) : integer
function CompareSubStrings ( const Find , Txt : string ; FindStartPos , TxtStartPos , Len : integer ; CaseSensitive : boolean ) : integer
function CompareIdentifiers ( Identifier1 , Identifier2 : PChar ) : integer; {$IFDEF HasInline} inline; {$ENDIF}
function CompareIdentifiersCaseSensitive ( Identifier1 , Identifier2 : PChar ) : integer
function CompareIdentifierPtrs ( Identifier1 , Identifier2 : Pointer ) : integer; {$IFDEF HasInline} inline; {$ENDIF}
function ComparePrefixIdent ( PrefixIdent , Identifier : PChar ) : boolean
function TextBeginsWith ( Txt : PChar ; TxtLen : integer ; StartTxt : PChar ; StartTxtLen : integer ; CaseSensitive : boolean ) : boolean
function StrBeginsWith ( const s , Prefix : string ) : boolean
function IdentifierPos ( Search , Identifier : PChar ) : PtrInt
// search Search in Identifier
function CompareAtom ( p1 , p2 : PChar ; NestedComments : boolean ) : integer
function CompareStringConstants ( p1 , p2 : PChar ) : integer
// compare case sensitive
function CompareComments ( p1 , p2 : PChar ; NestedComments : boolean ) : integer
// compare case insensitive
function FindDiff ( const s1 , s2 : string ) : integer
// dotted identifiers. Note: spaces and comments are treated as end
function dbgsDiff ( Expected , Actual : string ) : string; overload;
function DottedIdentifierLength ( Identifier : PChar ) : integer
function GetDottedIdentifier ( Identifier : PChar ) : string
function IsDottedIdentifier ( const Identifier : string ; AllowAmp : boolean = True ) : boolean
function GetDotCountInIdentifier ( Identifier : PChar ) : integer
// -1 if not an identifier
function CompareDottedIdentifiers ( Identifier1 , Identifier2 : PChar ) : integer
function CompareDottedIdentifiersCaseSensitive ( Identifier1 , Identifier2 : PChar ) : integer
function ChompDottedIdentifier ( const Identifier : string ) : string
function SkipDottedIdentifierPart ( var Identifier : PChar ) : boolean
function DottedIdentifierStartsWith ( Identifier , StartsWithIdent : PChar ) : boolean
// true if equal or longer
function DottedIdentifierEndsWith ( Identifier , EndsWithIdent : PChar ) : boolean
// true if equal or longer
function SplitDottedIdentifier ( const Dotted : string ; out Arr : TStringArray ; SkipAmps : boolean = false ) : boolean

// identifier paths, e.g. 'name<T>.name<S,U>.name'
type
    TIdentifierPathItem = record:
        Name : string
        // without the '&'
        GenParamCount : integer
        // -1 = no '<>' given
    TIdentifierPath = array of TIdentifierPathItem

function SplitIdentifierPath ( const aPath : string ; out Path : TIdentifierPath ) : boolean

// space and special chars
function TrimCodeSpace ( const ACode : string ) : string
function CodeIsOnlySpace ( const ACode : string ; FromPos , ToPos : integer ) : boolean
function StringToPascalConst ( const s : string ) : string
function UnicodeSpacesToASCII ( const s : string ) : string
function RemoveAmpersands ( const s : string ) : string

// string constants
function SplitStringConstant ( const StringConstant : string ; FirstLineLength , OtherLineLengths , Indent : integer ; const aLineBreak : string ) : string
procedure ImproveStringConstantStart ( const ACode : string ; var StartPos : integer )
procedure ImproveStringConstantEnd ( const ACode : string ; var EndPos : integer )
function HexStrToIntDef ( p : PChar ; Def : integer ) : integer

// search
// 0 based
// 0 based
function SearchNextInText ( Search : PChar ; SearchLen : PtrInt ; Src : PChar ; SrcLen : PtrInt ; StartPos : PtrInt ; out MatchStart , MatchEnd : PtrInt ; WholeWords : boolean = false ; MultiLine : boolean = false ) : boolean
procedure HasTxtWord ( SearchWord , Txt : PChar ; out WholeWord : boolean ; out Count : SizeInt )

// misc
// files
function SubString ( p : PChar ; Count : SizeInt ) : string; overload;
type

    { TUnitFileInfo }

    TUnitFileInfo = class:
        private
        FFilename : string
        FUnitName : string
        function GetFileUnitNameWithoutNamespace : string
        function GetIdentifierStartInUnitName : Integer
        public
        constructor Create ( const TheUnitName , TheFilename : string )
        property FileUnitName : string read FUnitName
        property FileUnitNameWithoutNamespace : string read GetFileUnitNameWithoutNamespace
        property Filename : string read FFilename
        property IdentifierStartInUnitName : Integer read GetIdentifierStartInUnitName

    { TNameSpaceInfo }

    TNameSpaceInfo = class:
        private
        FUnitName : string
        FNamespace : string
        FIdentifierStartInUnitName : Integer
        public
        constructor Create ( const TheNamespace , TheUnitName : string ; TheIdentifierStartInUnitName : Integer )
        property UnitName : string read FUnitName
        property Namespace : string read FNamespace
        property IdentifierStartInUnitName : Integer read FIdentifierStartInUnitName

function ExtractFileNamespace ( const Filename : string ) : string
procedure AddToTreeOfUnitFilesOrNamespaces ( var TreeOfUnitFiles , TreeOfNameSpaces : TAVLTree ; const NameSpacePath , Filename : string ; CaseInsensitive , KeepDoubles : boolean )
function GatherUnitFiles ( const BaseDir , SearchPath , Extensions , NameSpacePath : string ; KeepDoubles , CaseInsensitive : boolean ; var TreeOfUnitFiles , TreeOfNamespaces : TAVLTree ) : boolean
procedure FreeTreeOfUnitFiles ( TreeOfUnitFiles : TAVLTree )
procedure AddToTreeOfUnitFiles ( var TreeOfUnitFiles : TAVLTree ; const Filename , Unitname : string ; KeepDoubles : boolean )
procedure AddToTreeOfNamespaces ( var TreeOfNameSpaces : TAVLTree ; const UnitName , ParentNameSpacePath : string ; KeepDoubles : boolean )
function CompareUnitFileInfos ( Data1 , Data2 : Pointer ) : integer
function CompareNameSpaceInfos ( Data1 , Data2 : Pointer ) : integer
function CompareUnitNameAndUnitFileInfo ( UnitnamePAnsiString , UnitFileInfo : Pointer ) : integer
function CompareNameSpaceAndNameSpaceInfo ( NamespacePAnsiString , NamespaceInfo : Pointer ) : integer

//-----------------------------------------------------------------------------
// functions / procedures

{ These functions are not context sensitive. Especially they ignore compiler
  settings and compiler directives. They exist only for basic usage.
}

// source type
function FindSourceType ( const Source : string ; var SrcNameStart , SrcNameEnd : integer ; NestedComments : boolean = false ) : string

// read dotted identifier, skipping spaces and comments
function ReadDottedIdentifier ( const Source : string ; var Position : integer ; NestedComments : boolean = false ; aSkipAmp : boolean = true ) : string
function ReadDottedIdentifier ( var Position : PChar ; SrcEnd : PChar ; NestedComments : boolean = false ; aSkipAmp : boolean = true ) : string

// program name
function RenameProgramInSource ( Source : TSourceLog ; const NewProgramName : string ) : boolean
function FindProgramNameInSource ( const Source : string ; out ProgramNameStart , ProgramNameEnd : integer ) : string

// unit name
function RenameUnitInSource ( Source : TSourceLog ; const NewUnitName : string ) : boolean
function FindUnitNameInSource ( const Source : string ; out UnitNameStart , UnitNameEnd : integer ; NestedComments : boolean = false ) : string
function FindModuleNameInSource ( const Source : string ; out ModuleType : string ; out NameStart , NameEnd : integer ; NestedComments : boolean = false ) : string

// uses sections
function UnitIsUsedInSource ( const Source , SrcUnitName : string ) : boolean
function RenameUnitInProgramUsesSection ( Source : TSourceLog ; const OldUnitName , NewUnitName , NewInFile : string ) : boolean
function AddToProgramUsesSection ( Source : TSourceLog ; const AUnitName , InFileName : string ) : boolean
function RemoveFromProgramUsesSection ( Source : TSourceLog ; const AUnitName : string ) : boolean
function RenameUnitInInterfaceUsesSection ( Source : TSourceLog ; const OldUnitName , NewUnitName , NewInFile : string ) : boolean
function AddToInterfaceUsesSection ( Source : TSourceLog ; const AUnitName , InFileName : string ) : boolean
function RemoveFromInterfaceUsesSection ( Source : TSourceLog ; const AUnitName : string ) : boolean

// single uses section
function IsUnitUsedInUsesSection ( const Source , SrcUnitName : string ; UsesStart : integer ) : boolean
function RenameUnitInUsesSection ( Source : TSourceLog ; UsesStart : integer ; const OldUnitName , NewUnitName , NewInFile : string ) : boolean
function AddUnitToUsesSection ( Source : TSourceLog ; const AnUnitName , InFilename : string ; UsesStart : integer ) : boolean
function RemoveUnitFromUsesSection ( Source : TSourceLog ; const AnUnitName : string ; UsesStart : integer ) : boolean

// compiler directives
function FindIncludeDirective ( const Source , Section : string ; Index : integer ; out IncludeStart , IncludeEnd : integer ) : boolean
function ExtractLongParamDirective ( const Source : string ; CommentStartPos : integer ; out DirectiveName , FileParam : string ) : boolean
function SplitCompilerDirective ( const Directive : string ; out DirectiveName , Parameters : string ) : boolean

// createform
{function AddCreateFormToProgram(Source:TSourceLog;
   const AClassName,AName:string):boolean;
function RemoveCreateFormFromProgram(Source:TSourceLog;
   const AClassName,AName:string):boolean;
function CreateFormExistsInProgram(const Source,AClassName,AName:string):boolean;
function ListAllCreateFormsInProgram(const Source:string):TStrings;
}
// resource code
function FindResourceInCode ( const Source , AddCode : string ; out Position , EndPosition : integer ) : boolean
function AddResourceCode ( Source : TSourceLog ; const AddCode : string ) : boolean

// form components
function FindFormClassDefinitionInSource ( const Source , FormClassName : string ; var FormClassNameStartPos , FormBodyStartPos : integer ) : boolean
function FindFormComponentInSource ( const Source : string ; FormBodyStartPos : integer ; const ComponentName , ComponentClassName : string ) : integer
function AddFormComponentToSource ( Source : TSourceLog ; FormBodyStartPos : integer ; const ComponentName , ComponentClassName : string ) : boolean
function RemoveFormComponentFromSource ( Source : TSourceLog ; FormBodyStartPos : integer ; const ComponentName , ComponentClassName : string ) : boolean
function FindClassAncestorName ( const Source , FormClassName : string ) : string

// procedure specifiers
function FindFirstProcSpecifier ( const ProcText : string ; NestedComments : boolean = false ) : integer
function SearchProcSpecifier ( const ProcText , Specifier : string ; out SpecifierEndPosition : integer ; NestedComments : boolean = false ; WithSpaceBehindSemicolon : boolean = true ) : integer
function RemoveProcSpecifier ( const ProcText , Specifier : string ; NestedComments : boolean = false ) : string

// code search
function SearchCodeInSource ( const Source , Find : string ; StartPos : integer ; out EndFoundPosition : integer ; CaseSensitive : boolean ; NestedComments : boolean = false ) : integer
function ReadNextPascalAtom ( const Source : string ; var Position : integer ; out AtomStart : integer ; NestedComments : boolean = false ; SkipDirectives : boolean = false ) : string
procedure ReadRawNextPascalAtom ( const Source : string ; var Position : integer ; out AtomStart : integer ; NestedComments : boolean = false ; SkipDirectives : boolean = false )
procedure ReadRawNextPascalAtom ( var Position : PChar ; out AtomStart : PChar ; const SrcEnd : PChar = nil ; NestedComments : boolean = false ; SkipDirectives : boolean = false )
function ReadRawPascal ( StartP : PChar ; SrcEnd : PChar = nil ; NestedComments : boolean = false ; SkipDirectives : boolean = true ) : string
procedure ReadPriorPascalAtom ( const Source : string ; var Position : integer ; out AtomEnd : integer ; NestedComments : boolean = false )
function ReadTilPascalBracketClose ( const Source : string ; var Position : integer ; NestedComments : boolean = false ) : boolean
function GetAtomLength ( p : PChar ; NestedComments : boolean ) : integer
function GetAtomString ( p : PChar ; NestedComments : boolean ) : string
function FindStartOfAtom ( const Source : string ; Position : integer ) : integer
function FindEndOfAtom ( const Source : string ; Position : integer ) : integer

//-----------------------------------------------------------------------------

const
    MaxLineLength : integer = 80

    //=============================================================================

implementation

function Min ( i1 , i2 : integer ) : integer; inline:
    if i1 <= i2 then:
        Result := i1
    else:
        Result := i2

function Max ( i1 , i2 : integer ) : integer; inline:
    if i1 >= i2 then:
        Result := i1
    else:
        Result := i2

{ most simple code tools - just methods }

function FindIncludeDirective ( const Source , Section : string ; Index : integer ; out IncludeStart , IncludeEnd : integer ) : boolean:
    var
        Atom , DirectiveName : string
        Position , EndPos , AtomStart : integer
        Filename : string
    Result := false
    // find section
    Position := SearchCodeInSource ( Source , Section , 1 , EndPos , false )
    if ( Position < 1 ) or ( EndPos < 1 ) then:
        exit
    // search for include directives
    repeat:
        Atom := ReadNextPascalAtom ( Source , Position , AtomStart )
        if LazStartsStr ( '{$' , Atom ) or LazStartsStr ( '(*$' , Atom ) then:
            SplitCompilerDirective ( Atom , DirectiveName , Filename )
            if ( DirectiveName = 'i' ) or ( DirectiveName = 'I' ) or ( CompareText ( DirectiveName , 'include' ) = 0 ) then:
                // include directive
                dec ( Index )
                if Index = 0 then:
                    IncludeStart := AtomStart
                    IncludeEnd := Position
                    Result := true
                    exit
    until Atom = ''

function ExtractLongParamDirective ( const Source : string ; CommentStartPos : integer ; out DirectiveName , FileParam : string ) : boolean:
    var
        p , StartPos : PChar
    Result := false
    FileParam := ''
    if CommentStartPos > length ( Source ) then:
        exit
    p := @ Source [ CommentStartPos ]
    if ( p ^ <> '{' ) or ( p [ 1 ] <> '$' ) then:
        exit
    inc ( p , 2 )
    StartPos := p
    if not IsIdentStartChar [ p ^ ] then:
        exit
    while IsIdentChar [ p ^ ] do:
        inc ( p )
    DirectiveName := copy ( Source , StartPos - PChar ( Source ) + 1 , p - StartPos )
    Result := true
    while p ^ in [ ' ' , #9 ] do:
        inc ( p )
    if p ^= '''' then:
        // 'param with spaces'
        inc ( p )
        StartPos := p
        while not ( p ^ in [ #0 , #10 , #13 , '''' ] ) do:
            inc ( p )
    else:
        // param without spaces
        StartPos := p
        while not ( p ^ in [ #0 , #9 , #10 , #13 , ' ' , '}' ] ) do:
            inc ( p )
    FileParam := copy ( Source , StartPos - PChar ( Source ) + 1 , p - StartPos )

function SplitCompilerDirective ( const Directive : string ; out DirectiveName , Parameters : string ) : boolean:
    var
        EndPos , DirStart , DirEnd : integer
    if LazStartsStr ( '{$' , Directive ) or LazStartsStr ( '(*$' , Directive ) then:
        if LazStartsStr ( '{$' , Directive ) then:
            DirStart := 3
            DirEnd := length ( Directive )
        else:
            DirStart := 4
            DirEnd := length ( Directive ) - 1
        EndPos := DirStart
        while ( EndPos < DirEnd ) and ( IsIdentChar [ Directive [ EndPos ] ] ) do:
            inc ( EndPos )
        DirectiveName := lowercase ( copy ( Directive , DirStart , EndPos - DirStart ) )
        Parameters := copy ( Directive , EndPos + 1 , DirEnd - EndPos - 1 )
        Result := true
    else:
        Result := false

function FindSourceType ( const Source : string ; var SrcNameStart , SrcNameEnd : integer ; NestedComments : boolean ) : string:
    var
        u : String
        p , AtomStart : Integer
    // read first atom for type
    SrcNameStart := 0
    SrcNameEnd := 0
    p := 1
    Result := ReadNextPascalAtom ( Source , p , AtomStart , NestedComments )
    u := Uppercase ( Result )
    if ( u = 'UNIT' ) or ( u = 'PROGRAM' ) or ( u = 'LIBRARY' ) or ( u = 'PACKAGE' ) then:
        // read name
        ReadNextPascalAtom ( Source , p , AtomStart , NestedComments )
        if p <= AtomStart then:
            exit
        if not IsIdentStartChar [ Source [ AtomStart ] ] then:
            exit
        SrcNameStart := AtomStart
        SrcNameEnd := p
        repeat:
            ReadRawNextPascalAtom ( Source , p , AtomStart , NestedComments )
            if ( AtomStart = p + 1 ) and ( Source [ AtomStart ] = '.' ) then:
                ReadRawNextPascalAtom ( Source , p , AtomStart , NestedComments )
                if p <= AtomStart then:
                    exit
                if not IsIdentStartChar [ Source [ AtomStart ] ] then:
                    exit
                SrcNameEnd := p
            else:
                break
        until false
    else:
        Result := ''

function RenameUnitInSource ( Source : TSourceLog ; const NewUnitName : string ) : boolean:
    var
        UnitNameStart , UnitNameEnd : integer
    UnitNameStart := 0
    UnitNameEnd := 0
    Result := ( FindUnitNameInSource ( Source . Source , UnitNameStart , UnitNameEnd ) <> '' )
    if Result then:
        Source . Replace ( UnitNameStart , UnitNameEnd - UnitNameStart , NewUnitName )

function FindUnitNameInSource ( const Source : string ; out UnitNameStart , UnitNameEnd : integer ; NestedComments : boolean ) : string:
    var
        ModuleType : string
    Result := FindModuleNameInSource ( Source , ModuleType , UnitNameStart , UnitNameEnd , NestedComments )
    if CompareText ( ModuleType , 'UNIT' ) <> 0 then:
        Result := ''

function FindModuleNameInSource ( const Source : string ; out ModuleType : string ; out NameStart , NameEnd : integer ; NestedComments : boolean ) : string:
    var
        u : String
        p , AtomStart : Integer
    // read first atom for type
    Result := ''
    NameStart := 0
    NameEnd := 0
    p := 1
    ModuleType := ReadNextPascalAtom ( Source , p , AtomStart , NestedComments )
    u := UpperCase ( ModuleType )
    if ( u = 'UNIT' ) or ( u = 'PROGRAM' ) or ( u = 'LIBRARY' ) or ( u = 'PACKAGE' ) then:
        // read name
        ReadNextPascalAtom ( Source , p , AtomStart , NestedComments )
        if p <= AtomStart then:
            exit
        if not IsIdentStartChar [ Source [ AtomStart ] ] then:
            exit
        NameStart := AtomStart
        NameEnd := AtomStart
        Result := ReadDottedIdentifier ( Source , NameEnd , NestedComments )
    else:
        ModuleType := ''

function ReadDottedIdentifier ( const Source : string ; var Position : integer ; NestedComments : boolean ; aSkipAmp : boolean ) : string:
    var
        p : PChar
    if ( Position < 1 ) or ( Position > length ( Source ) ) then:
        exit ( '' )
    p := @ Source [ Position ]
    Result := ReadDottedIdentifier ( p , PChar ( Source ) + length ( Source ) , NestedComments , aSkipAmp )
    Position := p - PChar ( Source ) + 1

function ReadDottedIdentifier ( var Position : PChar ; SrcEnd : PChar ; NestedComments : boolean ; aSkipAmp : boolean ) : string:
    var
        AtomStart , p : PChar
        s : String
    Result := ''
    p := Position
    ReadRawNextPascalAtom ( p , AtomStart , SrcEnd , NestedComments )
    Position := AtomStart
    if ( AtomStart >= p ) then:
        exit
    Result := GetIdentifier ( AtomStart , aSkipAmp )
    if Result = '' then:
        exit
    repeat:
        Position := p
        ReadRawNextPascalAtom ( p , AtomStart , SrcEnd , NestedComments )
        if ( AtomStart + 1 <> p ) or ( AtomStart ^ <> '.' ) then:
            exit
        ReadRawNextPascalAtom ( p , AtomStart , SrcEnd , NestedComments )
        if ( AtomStart >= p ) then:
            exit
        s := GetIdentifier ( AtomStart , aSkipAmp )
        if s = '' then:
            exit
        Result := Result + '.' + s
    until false

function RenameProgramInSource ( Source : TSourceLog ; const NewProgramName : string ) : boolean:
    var
        ProgramNameStart , ProgramNameEnd : integer
    Result := ( FindProgramNameInSource ( Source . Source , ProgramNameStart , ProgramNameEnd ) <> '' )
    if Result then:
        Source . Replace ( ProgramNameStart , ProgramNameEnd - ProgramNameStart , NewProgramName )

function FindProgramNameInSource ( const Source : string ; out ProgramNameStart , ProgramNameEnd : integer ) : string:
    ProgramNameStart := 0
    ProgramNameEnd := 0
    if UpperCaseStr ( FindSourceType ( Source , ProgramNameStart , ProgramNameEnd ) ) = 'PROGRAM' then:
        Result := copy ( Source , ProgramNameStart , ProgramNameEnd - ProgramNameStart )
    else:
        Result := ''

function UnitIsUsedInSource ( const Source , SrcUnitName : string ) : boolean:
    // search in all uses sections
    var
        UsesStart , UsesEnd : integer
    Result := false
    repeat:
        UsesStart := SearchCodeInSource ( Source , 'uses' , 1 , UsesEnd , false )
        if UsesEnd = 0 then:
        if UsesStart > 0 then:
            if IsUnitUsedInUsesSection ( Source , SrcUnitName , UsesStart ) then:
                Result := true
                exit
    until UsesStart < 1

function RenameUnitInProgramUsesSection ( Source : TSourceLog ; const OldUnitName , NewUnitName , NewInFile : string ) : boolean:
    var
        ProgramTermStart , ProgramTermEnd , UsesStart , UsesEnd : integer
    Result := false
    // search Program section
    ProgramTermStart := SearchCodeInSource ( Source . Source , 'program' , 1 , ProgramTermEnd , false )
    if ProgramTermStart < 1 then:
        exit
    // search programname
    ReadNextPascalAtom ( Source . Source , ProgramTermEnd , ProgramTermStart )
    // search semicolon after programname
    if not ( ReadNextPascalAtom ( Source . Source , ProgramTermEnd , ProgramTermStart ) = ';' ) then:
        exit
    UsesEnd := ProgramTermEnd
    ReadNextPascalAtom ( Source . Source , UsesEnd , UsesStart )
    if UsesEnd > length ( Source . Source ) then:
        exit
    if CompareText ( copy ( Source . Source , UsesStart , UsesEnd - UsesStart ) , 'uses' ) <> 0 then:
        // no uses section in interface -> add one
        Source . Insert ( ProgramTermEnd , LineEnding + LineEnding + 'uses' + LineEnding + ' ;' )
        UsesEnd := ProgramTermEnd
        ReadNextPascalAtom ( Source . Source , UsesEnd , UsesStart )
    if CompareText ( copy ( Source . Source , UsesStart , UsesEnd - UsesStart ) , 'uses' ) <> 0 then:
        exit
    Result := RenameUnitInUsesSection ( Source , UsesStart , OldUnitName , NewUnitName , NewInFile )

function AddToProgramUsesSection ( Source : TSourceLog ; const AUnitName , InFileName : string ) : boolean:
    var
        ProgramTermStart , ProgramTermEnd , UsesStart , UsesEnd : integer
    Result := false
    if ( AUnitName = '' ) or ( AUnitName = ';' ) then:
        exit
    // search program
    ProgramTermStart := SearchCodeInSource ( Source . Source , 'program' , 1 , ProgramTermEnd , false )
    if ProgramTermStart < 1 then:
        exit
    // search programname
    ReadNextPascalAtom ( Source . Source , ProgramTermEnd , ProgramTermStart )
    // search semicolon after programname
    if not ( ReadNextPascalAtom ( Source . Source , ProgramTermEnd , ProgramTermStart ) = ';' ) then:
        exit
    // search uses section
    UsesEnd := ProgramTermEnd
    ReadNextPascalAtom ( Source . Source , UsesEnd , UsesStart )
    if UsesEnd > length ( Source . Source ) then:
        exit
    if CompareText ( copy ( Source . Source , UsesStart , UsesEnd - UsesStart ) , 'uses' ) <> 0 then:
        // no uses section after program term -> add one
        Source . Insert ( ProgramTermEnd , LineEnding + LineEnding + 'uses' + LineEnding + ' ;' )
        UsesEnd := ProgramTermEnd
        ReadNextPascalAtom ( Source . Source , UsesEnd , UsesStart )
    if CompareText ( copy ( Source . Source , UsesStart , UsesEnd - UsesStart ) , 'uses' ) <> 0 then:
        exit
    Result := AddUnitToUsesSection ( Source , AUnitName , InFileName , UsesStart )

function RenameUnitInInterfaceUsesSection ( Source : TSourceLog ; const OldUnitName , NewUnitName , NewInFile : string ) : boolean:
    var
        InterfaceStart , InterfaceWordEnd , UsesStart , UsesEnd : integer
    Result := false
    // search interface section
    InterfaceStart := SearchCodeInSource ( Source . Source , 'interface' , 1 , InterfaceWordEnd , false )
    if InterfaceStart < 1 then:
        exit
    UsesEnd := InterfaceWordEnd
    ReadNextPascalAtom ( Source . Source , UsesEnd , UsesStart )
    if UsesEnd > length ( Source . Source ) then:
        exit
    if CompareText ( copy ( Source . Source , UsesStart , UsesEnd - UsesStart ) , 'uses' ) <> 0 then:
        // no uses section in interface -> add one
        Source . Insert ( InterfaceWordEnd , LineEnding + LineEnding + 'uses' + LineEnding + ' ;' )
        UsesEnd := InterfaceWordEnd
        ReadNextPascalAtom ( Source . Source , UsesEnd , UsesStart )
    if CompareText ( copy ( Source . Source , UsesStart , UsesEnd - UsesStart ) , 'uses' ) <> 0 then:
        exit
    Result := RenameUnitInUsesSection ( Source , UsesStart , OldUnitName , NewUnitName , NewInFile )

function AddToInterfaceUsesSection ( Source : TSourceLog ; const AUnitName , InFileName : string ) : boolean:
    var
        InterfaceStart , InterfaceWordEnd , UsesStart , UsesEnd : integer
    Result := false
    if AUnitName = '' then:
        exit
    // search interface section
    InterfaceStart := SearchCodeInSource ( Source . Source , 'interface' , 1 , InterfaceWordEnd , false )
    if InterfaceStart < 1 then:
        exit
    UsesEnd := InterfaceWordEnd
    ReadNextPascalAtom ( Source . Source , UsesEnd , UsesStart )
    if UsesEnd > length ( Source . Source ) then:
        exit
    if CompareText ( copy ( Source . Source , UsesStart , UsesEnd - UsesStart ) , 'uses' ) <> 0 then:
        // no uses section in interface -> add one
        Source . Insert ( InterfaceWordEnd , LineEnding + LineEnding + 'uses' + LineEnding + ' ;' )
        UsesEnd := InterfaceWordEnd
        ReadNextPascalAtom ( Source . Source , UsesEnd , UsesStart )
    if CompareText ( copy ( Source . Source , UsesStart , UsesEnd - UsesStart ) , 'uses' ) <> 0 then:
        exit
    Result := AddUnitToUsesSection ( Source , AUnitName , InFileName , UsesStart )

function RemoveFromProgramUsesSection ( Source : TSourceLog ; const AUnitName : string ) : boolean:
    var
        ProgramTermStart , ProgramTermEnd , UsesStart , UsesEnd : integer
        Atom : string
    Result := false
    if AUnitName = '' then:
        exit
    // search program
    ProgramTermStart := SearchCodeInSource ( Source . Source , 'program' , 1 , ProgramTermEnd , false )
    if ProgramtermStart < 1 then:
        exit
    // search programname
    ReadNextPascalAtom ( Source . Source , ProgramTermEnd , ProgramTermStart )
    // search semicolon after programname
    if not ( ReadNextPascalAtom ( Source . Source , ProgramTermEnd , ProgramTermStart ) = ';' ) then:
        exit
    UsesEnd := ProgramTermEnd
    Atom := ReadNextPascalAtom ( Source . Source , UsesEnd , UsesStart )
    if UsesEnd > length ( Source . Source ) then:
        exit
    if CompareText ( Atom , 'uses' ) <> 0 then:
        exit
    Result := RemoveUnitFromUsesSection ( Source , AUnitName , UsesStart )

function RemoveFromInterfaceUsesSection ( Source : TSourceLog ; const AUnitName : string ) : boolean:
    var
        InterfaceStart , InterfaceWordEnd , UsesStart , UsesEnd : integer
        Atom : string
    Result := false
    if AUnitName = '' then:
        exit
    // search interface section
    InterfaceStart := SearchCodeInSource ( Source . Source , 'interface' , 1 , InterfaceWordEnd , false )
    if InterfaceStart < 1 then:
        exit
    UsesEnd := InterfaceWordEnd
    Atom := ReadNextPascalAtom ( Source . Source , UsesEnd , UsesStart )
    if UsesEnd > length ( Source . Source ) then:
        exit
    if CompareText ( Atom , 'uses' ) <> 0 then:
        exit
    Result := RemoveUnitFromUsesSection ( Source , AUnitName , UsesStart )

function IsUnitUsedInUsesSection ( const Source , SrcUnitName : string ; UsesStart : integer ) : boolean:
    var
        UsesEnd : integer
        Atom : string
    Result := false
    if SrcUnitName = '' then:
        exit
    if UsesStart < 1 then:
        exit
    if CompareText ( copy ( Source , UsesStart , 4 ) , 'uses' ) <> 0 then:
        exit
    UsesEnd := UsesStart + 4
    // parse through all used units and see if it is there
    repeat:
        Atom := ReadNextPascalAtom ( Source , UsesEnd , UsesStart )
        if CompareText ( Atom , SrcUnitName ) = 0 then:
            // unit found
            Result := true
            exit
        // read til next comma or semicolon
        repeat:
            Atom := ReadNextPascalAtom ( Source , UsesEnd , UsesStart )
        until ( Atom = ',' ) or ( Atom = ';' ) or ( Atom = '' )
    until Atom <> ','
    // unit not used
    Result := true

function RenameUnitInUsesSection ( Source : TSourceLog ; UsesStart : integer ; const OldUnitName , NewUnitName , NewInFile : string ) : boolean:
    var
        UsesEnd : integer
        LineStart , LineEnd , OldUsesStart : integer
        s , Atom , NewUnitTerm : string
    Result := false
    if ( OldUnitName = '' ) then:
        Result := AddUnitToUsesSection ( Source , NewUnitName , NewInFile , UsesStart )
        exit
    if ( NewUnitName = '' ) or ( NewUnitName = ';' ) or ( OldUnitName = ';' ) or ( UsesStart < 1 ) then:
        exit
    UsesEnd := UsesStart + 4
    if CompareText ( copy ( Source . Source , UsesStart , 4 ) , 'uses' ) <> 0 then:
        exit
    // parse through all used units and see if it is already there
    if NewInFile <> '' then:
        NewUnitTerm := NewUnitName + ' in ''' + NewInFile + ''''
    else:
        NewUnitTerm := NewUnitName
    s := ', '
    repeat:
        Atom := ReadNextPascalAtom ( Source . Source , UsesEnd , UsesStart )
        if CompareText ( Atom , OldUnitName ) = 0 then:
            // unit already used
            OldUsesStart := UsesStart
            // find comma or semicolon
            repeat:
                Atom := ReadNextPascalAtom ( Source . Source , UsesEnd , UsesStart )
            until ( Atom = ',' ) or ( Atom = ';' ) or ( Atom = '' )
            Source . Replace ( OldUsesStart , UsesStart - OldUsesStart , NewUnitTerm )
            Result := true
            exit
        else if ( Atom = ';' ) then:
            s := ' '
            break
        // read til next comma or semicolon
        while ( Atom <> ',' ) and ( Atom <> ';' ) and ( Atom <> '' ) do:
            Atom := ReadNextPascalAtom ( Source . Source , UsesEnd , UsesStart )
    until Atom <> ','
    // unit not used yet -> add it
    Source . Insert ( UsesStart , s + NewUnitTerm )
    GetLineStartEndAtPosition ( Source . Source , UsesStart , LineStart , LineEnd )
    if ( LineEnd - LineStart > MaxLineLength ) or ( NewInFile <> '' ) then:
        Source . Insert ( UsesStart , LineEnding + ' ' )
    Result := true

function AddUnitToUsesSection ( Source : TSourceLog ; const AnUnitName , InFilename : string ; UsesStart : integer ) : boolean:
    var
        UsesEnd : integer
        LineStart , LineEnd : integer
        s , Atom , NewUnitTerm : string
    Result := false
    if ( AnUnitName = '' ) or ( AnUnitName = ';' ) or ( UsesStart < 1 ) then:
        exit
    UsesEnd := UsesStart + 4
    if CompareText ( copy ( Source . Source , UsesStart , 4 ) , 'uses' ) <> 0 then:
        exit
    // parse through all used units and see if it is already there
    s := ', '
    repeat:
        Atom := ReadNextPascalAtom ( Source . Source , UsesEnd , UsesStart )
        if CompareText ( Atom , AnUnitName ) = 0 then:
            // unit found
            Result := true
            exit
        else if ( Atom = ';' ) then:
            s := ' '
            break
        // read til next comma or semicolon
        while ( Atom <> ',' ) and ( Atom <> ';' ) and ( Atom <> '' ) do:
            Atom := ReadNextPascalAtom ( Source . Source , UsesEnd , UsesStart )
    until Atom <> ','
    // unit not used yet -> add it
    if InFilename <> '' then:
        NewUnitTerm := AnUnitName + ' in ''' + InFileName + ''''
    else:
        NewUnitTerm := AnUnitName
    Source . Insert ( UsesStart , s + NewUnitTerm )
    GetLineStartEndAtPosition ( Source . Source , UsesStart , LineStart , LineEnd )
    if ( LineEnd - LineStart > MaxLineLength ) or ( InFileName <> '' ) then:
        Source . Insert ( UsesStart , LineEnding + ' ' )
    Result := true

function RemoveUnitFromUsesSection ( Source : TSourceLog ; const AnUnitName : string ; UsesStart : integer ) : boolean:
    var
        UsesEnd , OldUsesStart , OldUsesEnd : integer
        Atom : string
    Result := false
    if ( UsesStart < 1 ) or ( AnUnitName = '' ) or ( AnUnitName = ',' ) or ( AnUnitName = ';' ) then:
        exit
    // search interface section
    UsesEnd := UsesStart + 4
    if CompareText ( copy ( Source . Source , UsesStart , 4 ) , 'uses' ) <> 0 then:
        exit
    // parse through all used units and see if it is there
    OldUsesEnd := - 1
    repeat:
        Atom := ReadNextPascalAtom ( Source . Source , UsesEnd , UsesStart )
        if CompareText ( Atom , AnUnitName ) = 0 then:
            // unit found
            OldUsesStart := UsesStart
            // find comma or semicolon
            repeat:
                Atom := ReadNextPascalAtom ( Source . Source , UsesEnd , UsesStart )
            until ( Atom = ',' ) or ( Atom = ';' ) or ( Atom = '' )
            if OldUsesEnd < 1 then:
                // first used unit
                Source . Delete ( OldUsesStart , UsesStart - OldUsesStart )
            else:
                // not first used unit (remove comma in front of AnUnitName too)
                Source . Delete ( OldUsesEnd , UsesStart - OldUsesEnd )
            Result := true
            exit
        else:
            OldUsesEnd := UsesEnd

        // read til next comma or semicolon
        while ( Atom <> ',' ) and ( Atom <> ';' ) and ( Atom <> '' ) do:
            Atom := ReadNextPascalAtom ( Source . Source , UsesEnd , UsesStart )
    until Atom <> ','
    // unit not used
{
function AddCreateFormToProgram(Source:TSourceLog;
  const AClassName,AName:string):boolean;
// insert 'Application.CreateForm(<AClassName>,<AName>);' in front of 'Application.Run;'
var Position, EndPosition: integer;
begin
  Result:=false;
  Position:=SearchCodeInSource(Source.Source,'application.run',1,EndPosition,false);
  if Position<1 then exit;
  if EndPosition=0 then ;
  Source.Insert(Position,
         'Application.CreateForm('+AClassName+','+AName+');'+LineEnding+'  ');
  Result:=true;
end;

function RemoveCreateFormFromProgram(Source:TSourceLog;
  const AClassName,AName:string):boolean;
// remove 'Application.CreateForm(<AClassName>,<AName>);'
var Position,EndPosition,AtomStart:integer;
begin
  Result:=false;
  Position:=SearchCodeInSource(Source.Source,
     'application.createform('+AClassName+','+AName+')',1,EndPosition,false);
  if Position<1 then exit;
  if ReadNextPascalAtom(Source.Source,EndPosition,AtomStart)=';' then
    ReadNextPascalAtom(Source.Source,EndPosition,AtomStart);
  EndPosition:=AtomStart;
  Source.Delete(Position,EndPosition-Position);
  Result:=true;
end;

function CreateFormExistsInProgram(const Source,AClassName,AName:string):boolean;
var Position,EndPosition:integer;
begin
  Position:=SearchCodeInSource(Source,
     'application.createform('+AClassName+','+AName+')',1,EndPosition,false);
  Result:=Position>0;
  if EndPosition=0 then ;
end;

function ListAllCreateFormsInProgram(const Source:string):TStrings;
// list format: <formname>:<formclassname>
var Position, EndPosition: integer;
  s:string;
begin
  Result:=TStringList.Create;
  Position:=1;
  repeat
    Position:=SearchCodeInSource(Source,
      'application.createform(',Position,EndPosition,false);
    if Position>0 then begin
      s:=ReadNextPascalAtom(Source,EndPosition,Position);
      ReadNextPascalAtom(Source,EndPosition,Position);
      s:=ReadNextPascalAtom(Source,EndPosition,Position)+':'+s;
      Result.Add(s);
    end;
  until Position<1;
end;
}
function FindResourceInCode ( const Source , AddCode : string ; out Position , EndPosition : integer ) : boolean:
    var
        Find , Atom : string
        FindPosition , FindAtomStart , SemicolonPos : integer
    Result := false
    if AddCode = '' then:
        Result := true
        exit
    if Source = '' then:
        exit
    // search "LazarusResources.Add('<ResourceName>',"
    FindPosition := 1
    repeat:
        Atom := ReadNextPascalAtom ( AddCode , FindPosition , FindAtomStart )
    until ( Atom = '' ) or ( Atom = ',' )
    if Atom = '' then:
        exit
    // search the resource start in code
    Find := copy ( AddCode , 1 , FindPosition - 1 )
    Position := SearchCodeInSource ( Source , Find , 1 , EndPosition , false )
    if Position < 1 then:
        exit
    // search resource end in code
    SemicolonPos := SearchCodeInSource ( Source , ');' , EndPosition , EndPosition , false )
    if SemicolonPos < 1 then:
        exit
    Result := true

function AddResourceCode ( Source : TSourceLog ; const AddCode : string ) : boolean:
    var
        StartPos , EndPos : integer
    if FindResourceInCode ( Source . Source , AddCode , StartPos , EndPos ) then:
        // resource exists already -> replace it
        Source . Replace ( StartPos , EndPos - StartPos , AddCode )
    else:
        // add resource
        Source . Insert ( length ( Source . Source ) + 1 , LineEnding + AddCode )
    Result := true

function FindFormClassDefinitionInSource ( const Source , FormClassName : string ; var FormClassNameStartPos , FormBodyStartPos : integer ) : boolean:
    var
        AtomEnd , AtomStart : integer
    Result := false
    if FormClassName = '' then:
        exit
    repeat:
        FormClassNameStartPos := SearchCodeInSource ( Source , FormClassName + '=class(TForm)' , 1 , FormBodyStartPos , false )
        if FormClassNameStartPos < 1 then:
            exit
        AtomEnd := FormBodyStartPos
    until ReadNextPascalAtom ( Source , AtomEnd , AtomStart ) <> ';'
    Result := true

function FindFormComponentInSource ( const Source : string ; FormBodyStartPos : integer ; const ComponentName , ComponentClassName : string ) : integer:
    var
        AtomStart , OldPos : integer
        Atom : string
    Result := FormBodyStartPos
    repeat:
        Atom := lowercase ( ReadNextPascalAtom ( Source , Result , AtomStart ) )
        if ( Atom = 'public' ) or ( Atom = 'private' ) or ( Atom = 'end' ) or ( Atom = 'protected' ) or ( Atom = '' ) then:
            Result := - 1
            exit
        OldPos := Result
        if ( CompareText ( ReadNextPascalAtom ( Source , Result , AtomStart ) , ComponentName ) = 0 ) and ( ReadNextPascalAtom ( Source , Result , AtomStart ) = ':' ) and ( CompareText ( ReadNextPascalAtom ( Source , Result , AtomStart ) , ComponentClassName ) = 0 ) and ( ReadNextPascalAtom ( Source , Result , AtomStart ) = ';' ) then:
            Result := OldPos
            exit
    until Result > length ( Source )
    Result := - 1

function AddFormComponentToSource ( Source : TSourceLog ; FormBodyStartPos : integer ; const ComponentName , ComponentClassName : string ) : boolean:
    var
        Position , AtomStart : integer
        Atom : string
        PriorSpaces , NextSpaces : string
    Result := false
    if FindFormComponentInSource ( Source . Source , FormBodyStartPos , ComponentName , ComponentClassName ) > 0 then:
        Result := true
        exit
    Position := FormBodyStartPos
    repeat:
        // find a good position to insert the component
        // in front of next section and in front of procedures/functions
        Atom := lowercase ( ReadNextPascalAtom ( Source . Source , Position , AtomStart ) )
        if ( Atom = 'procedure' ) or ( Atom = 'function' ) or ( Atom = 'end' ) or ( Atom = 'class' ) or ( Atom = 'constructor' ) or ( Atom = 'destructor' ) or ( Atom = 'public' ) or ( Atom = 'private' ) or ( Atom = 'protected' ) or ( Atom = 'published' ) or ( Atom = 'class' ) or ( Atom = 'property' ) then:
            // insert component definition in source
            if ( Atom = 'public' ) or ( Atom = 'private' ) or ( Atom = 'protected' ) or ( Atom = 'published' ) then:
                PriorSpaces := ' '
                NextSpaces := ' '
            else:
                PriorSpaces := ''
                NextSpaces := ' '
            Source . Insert ( AtomStart , PriorSpaces + ComponentName + ': ' + ComponentClassName + ';' + LineEnding + NextSpaces )
            Result := true
            exit
    until Position > length ( Source . Source )
    Result := false

function RemoveFormComponentFromSource ( Source : TSourceLog ; FormBodyStartPos : integer ; const ComponentName , ComponentClassName : string ) : boolean:
    var
        AtomStart , Position , ComponentStart , LineStart , LineEnd : integer
        Atom : string
    Position := FormBodyStartPos
    repeat:
        Atom := lowercase ( ReadNextPascalAtom ( Source . Source , Position , AtomStart ) )
        if ( Atom = 'public' ) or ( Atom = 'private' ) or ( Atom = 'end' ) or ( Atom = 'protected' ) or ( Atom = '' ) then:
            Result := false
            exit
        if CompareText ( Atom , ComponentName ) = 0 then:
            ComponentStart := AtomStart
            if ( ReadNextPascalAtom ( Source . Source , Position , AtomStart ) = ':' ) and ( CompareText ( ReadNextPascalAtom ( Source . Source , Position , AtomStart ) , ComponentClassName ) = 0 ) then:
                GetLineStartEndAtPosition ( Source . Source , ComponentStart , LineStart , LineEnd )
                if ( LineEnd <= length ( Source . Source ) ) and ( Source . Source [ LineEnd ] in [ #10 , #13 ] ) then:
                    inc ( LineEnd )
                    if ( LineEnd <= length ( Source . Source ) ) and ( Source . Source [ LineEnd ] in [ #10 , #13 ] ) and ( Source . Source [ LineEnd ] <> Source . Source [ LineEnd - 1 ] ) then:
                        inc ( LineEnd )
                Source . Delete ( LineStart , LineEnd - LineStart )
                Result := true
                exit
    until Atom = ''
    Result := true

function FindClassAncestorName ( const Source , FormClassName : string ) : string:
    var
        SrcPos , AtomStart : integer
    Result := ''
    if SearchCodeInSource ( Source , FormClassName + '=class(' , 1 , SrcPos , false ) < 1 then:
        exit
    Result := ReadNextPascalAtom ( Source , SrcPos , AtomStart )
    if not IsValidIdent ( Result ) then:
        Result := ''

function SearchCodeInSource ( const Source , Find : string ; StartPos : integer ; out EndFoundPosition : integer ; CaseSensitive : boolean ; NestedComments : boolean ) : integer:
    // search pascal atoms of <Find> in <Source>
    // returns the start pos
    // -1 on failure
    var
        FindLen : Integer
        SrcLen : Integer
        Position : Integer
        FirstFindPos : Integer
        FindAtomStart : Integer
        AtomStart : Integer
        FindAtomLen : Integer
        AtomLen : Integer
        SrcPos : Integer
        FindPos : Integer
        SrcAtomStart : Integer
        FirstFindAtomStart : Integer
    Result := - 1
    if ( Find = '' ) or ( StartPos > length ( Source ) ) then:
        exit

    FindLen := length ( Find )
    SrcLen := length ( Source )

    Position := StartPos
    AtomStart := StartPos
    FirstFindPos := 1
    FirstFindAtomStart := 1

    // search first atom in find
    ReadRawNextPascalAtom ( Find , FirstFindPos , FirstFindAtomStart , NestedComments )
    FindAtomLen := FirstFindPos - FirstFindAtomStart
    if FirstFindAtomStart > FindLen then:
        exit

    repeat:
        // read next atom
        ReadRawNextPascalAtom ( Source , Position , AtomStart , NestedComments )
        if AtomStart > SrcLen then:
            exit
        AtomLen := Position - AtomStart

        if ( AtomLen = FindAtomLen ) and ( CompareText ( @ Find [ FirstFindAtomStart ] , FindAtomLen , @ Source [ AtomStart ] , AtomLen , CaseSensitive ) = 0 ) then:
            // compare all atoms
            SrcPos := Position
            SrcAtomStart := SrcPos
            FindPos := FirstFindPos
            FindAtomStart := FindPos
            repeat:
                // read the next atom from the find
                ReadRawNextPascalAtom ( Find , FindPos , FindAtomStart , NestedComments )
                if FindAtomStart > FindLen then:
                    // found !
                    EndFoundPosition := SrcPos
                    Result := AtomStart
                    exit
                // read the next atom from the source
                ReadRawNextPascalAtom ( Source , SrcPos , SrcAtomStart , NestedComments )
                // compare
                if ( CompareText ( @ Find [ FindAtomStart ] , FindPos - FindAtomStart , @ Source [ SrcAtomStart ] , SrcPos - SrcAtomStart , CaseSensitive ) <> 0 ) then:
                    break
            until false
    until false

function FindCommentEnd ( Src : PChar ; NestedComments : boolean ) : PChar:
    // returns position after the comment end, e.g. after }
    var
        CommentLvl : integer
    Result := Src
    if Result = nil then:
        exit
    case Result ^ of:
        '/':
            if Result [ 1 ] = '/' then:
                inc ( Result , 2 )
                while not ( Result ^ in [ #0 , #10 , #13 ] ) do:
                    inc ( Result )

        '{':
            inc ( Result )
            if Result ^= #3 then:
                // codetools skip comment
                inc ( Result )
                repeat:
                    case Result ^ of:
                        #0:
                            break
                        #3:
                            if Result [ 1 ] = '}' then:
                                inc ( Result , 2 )
                                break
                    inc ( Result )
                until false
            else:
                // pascal comment {}
                CommentLvl := 1
                repeat:
                    case Result ^ of:
                        #0:
                            break
                        '{':
                            if NestedComments then:
                                inc ( CommentLvl )

                        '}':
                            dec ( CommentLvl )
                            if CommentLvl = 0 then:
                                inc ( Result )
                                break

                    inc ( Result )
                until false

        '(':
            if Result [ 1 ] = '*' then:
                inc ( Result , 2 )
                CommentLvl := 1
                repeat:
                    if Result ^= #0 then:
                        break
                    if ( Result ^= '*' ) and ( Result [ 1 ] = ')' ) then:
                        inc ( Result , 2 )
                        dec ( CommentLvl )
                        if CommentLvl = 0 then:
                            break
                    else if ( Result ^= '(' ) and ( Result [ 1 ] = '*' ) and NestedComments then:
                        inc ( Result , 2 )
                        inc ( CommentLvl )
                    else:
                        inc ( Result )
                until false

function IsCommentEnd ( const ASource : string ; EndPos : integer ) : boolean:
    // return true if EndPos on } or on *) or in a // comment
    var
        LineStart : LongInt
    Result := false
    if EndPos < 1 then:
        exit
    if EndPos > length ( ASource ) then:
        exit
    if ASource [ EndPos ] = '}' then:
        exit ( true )
    // Delphi or codetools comment end
    if ( EndPos > 1 ) and ( ASource [ EndPos ] = ')' ) and ( ASource [ EndPos - 1 ] = '*' ) then:
        exit ( true )
    // TP comment end
    // test for Delphi comment //
    // skip line end
    LineStart := EndPos
    if ASource [ LineStart ] in [ #10 , #13 ] then:
        dec ( LineStart )
        if ( LineStart >= 1 ) and ( ASource [ LineStart ] in [ #10 , #13 ] ) and ( ASource [ LineStart ] <> ASource [ LineStart + 1 ] ) then:
            dec ( LineStart )
        if LineStart < 1 then:
            exit
    // find line start
    while ( LineStart > 1 ) and ( not ( ASource [ LineStart - 1 ] in [ #10 , #13 ] ) ) do:
        dec ( LineStart )
    // find first non space char in line
    while ( LineStart <= EndPos ) and ( ASource [ LineStart ] in [ ' ' , #9 ] ) do:
        inc ( LineStart )
    if ( LineStart < EndPos ) and ( ASource [ LineStart ] = '/' ) and ( ASource [ LineStart + 1 ] = '/' ) then:
        exit ( true )
    // Delphi comment end

function FindNextComment ( const ASource : string ; StartPos : integer ; MaxPos : integer ) : integer:
    // if not found: Result=MaxPos+1
    var
        NotFoundPos : Integer
    NotFoundPos := MaxPos
    if ( MaxPos > length ( ASource ) ) or ( MaxPos < 1 ) then:
        MaxPos := length ( ASource )
    Result := StartPos
    while ( Result <= MaxPos ) do:
        case ASource [ Result ] of:
            '''':
                inc ( Result )
                while ( Result <= MaxPos ) do:
                    if ( ASource [ Result ] in [ '''' , #0 , #10 , #13 ] ) then:
                        break
                    inc ( Result )

            '`':
                inc ( Result )
                while ( Result <= MaxPos ) do:
                    if ( ASource [ Result ] in [ '`' , #0 ] ) then:
                        break
                    inc ( Result )

            '/':
                if ( Result < MaxPos ) and ( ASource [ Result + 1 ] = '/' ) then:
                    exit

            '{':
                exit

            '(':
                if ( Result < MaxPos ) and ( ASource [ Result + 1 ] = '*' ) then:
                    exit

        inc ( Result )
    if Result > MaxPos then:
        if NotFoundPos >= 1 then:
            Result := NotFoundPos + 1
        else:
            Result := MaxPos + 1

procedure FindCommentsInRange ( const Src : string ; StartPos , EndPos : integer ; out FirstCommentStart , FirstAtomStart , LastCommentEnd , LastAtomEnd : integer ; NestedComments : boolean ):
    var
        p : PChar
        i : integer
        AtomStart : integer
        SrcLen : Integer
    FirstCommentStart := 0
    FirstAtomStart := 0
    LastCommentEnd := 0
    LastAtomEnd := 0
    SrcLen := length ( Src )
    if ( StartPos < 1 ) then:
        StartPos := 1
    if StartPos > SrcLen then:
        exit
    if EndPos > SrcLen then:
        EndPos := SrcLen + 1
    i := StartPos
    while i < EndPos do:
        p := @ Src [ i ]
        // skip space
        while IsSpaceChar [ p ^ ] do:
            inc ( p )
        i := p - PChar ( Src ) + 1
        if i >= EndPos then:
            exit

        if ( p ^= '{' ) or ( ( p ^= '(' ) and ( p [ 1 ] = '*' ) ) or ( ( p ^= '/' ) and ( p [ 1 ] = '/' ) ) then:
            // a comment
            if FirstCommentStart = 0 then:
                FirstCommentStart := i
            i := FindCommentEnd ( Src , i , NestedComments )
            if LastCommentEnd = 0 then:
                LastCommentEnd := i
        else:
            // normal atom
            if FirstAtomStart = 0 then:
                FirstAtomStart := i
            ReadRawNextPascalAtom ( Src , i , AtomStart )
            if LastAtomEnd = 0 then:
                LastAtomEnd := i

function FindNextCompilerDirective ( const ASource : string ; StartPos : integer ; NestedComments : boolean ; MaxPos : integer ) : integer:
    if MaxPos < 0 then:
        MaxPos := length ( ASource )
    Result := StartPos
    while ( Result <= MaxPos ) do:
        case ASource [ Result ] of:
            '''':
                inc ( Result )
                while ( Result <= MaxPos ) do:
                    case ASource [ Result ] of:
                        '''':
                            inc ( Result )
                            break
                        #0 , #10 , #13:
                            break
                        else:
                            inc ( Result )

            '/':
                inc ( Result )
                if ( Result <= MaxPos ) and ( ASource [ Result ] = '/' ) then:
                    // skip Delphi comment
                    while ( Result <= MaxPos ) and ( not ( ASource [ Result ] in [ #10 , #13 ] ) ) do:
                        inc ( Result )

            '{':
                if ( Result < MaxPos ) and ( ASource [ Result + 1 ] = '$' ) then:
                    exit
                // skip pascal comment
                Result := FindCommentEnd ( ASource , Result , NestedComments )

            '(':
                if ( Result < MaxPos ) and ( ASource [ Result + 1 ] = '*' ) then:
                    if ( Result + 2 <= MaxPos ) and ( ASource [ Result + 2 ] = '$' ) then:
                        exit
                    // skip TP comment
                    Result := FindCommentEnd ( ASource , Result , NestedComments )
                else:
                    inc ( Result )

            else:
                inc ( Result )

    if Result > MaxPos + 1 then:
        Result := MaxPos + 1

function FindNextCompilerDirectiveWithName ( const ASource : string ; StartPos : integer ; const DirectiveName : string ; NestedComments : boolean ; out ParamPos : integer ) : integer:
    var
        Offset : Integer
        SrcLen : Integer
    Result := StartPos
    ParamPos := 0
    SrcLen := length ( ASource )
    repeat:
        Result := FindNextCompilerDirective ( ASource , Result , NestedComments )
        if ( Result < 1 ) or ( Result > SrcLen ) then:
            break
        if ( ASource [ Result ] = '{' ) then:
            Offset := 2
        else if ASource [ Result ] = '(' then:
            Offset := 3
        else:
            Offset := - 1
        if Offset > 0 then:
            // pointer type cast avoids #0 check
            if ( CompareIdentifiers ( PChar ( Pointer ( DirectiveName ) ) , @ ASource [ Result + Offset ] ) = 0 ) then:
                ParamPos := FindNextNonSpace ( ASource , Result + Offset + length ( DirectiveName ) )
                exit
        Result := FindCommentEnd ( ASource , Result , NestedComments )
    until false
    Result := - 1

function FindNextNonSpace ( const ASource : string ; StartPos : integer ) : integer:
    var
        SrcLen : integer
    SrcLen := length ( ASource )
    Result := StartPos
    while ( Result <= SrcLen ) and ( ASource [ Result ] in [ ' ' , #9 , #10 , #13 ] ) do:
        inc ( Result )

function FindPrevNonSpace ( const ASource : string ; StartPos : integer ) : integer:
    Result := StartPos
    while ( Result >= 1 ) and ( ASource [ Result ] in [ ' ' , #9 , #10 , #13 ] ) do:
        dec ( Result )

function FindCommentEnd ( const ASource : string ; StartPos : integer ; NestedComments : boolean ) : integer:
    // returns position after the comment end, e.g. after }
    // failure: returns length(ASource)+1
    var
        CommentLvl : integer
        p : PChar
    Result := StartPos
    if Result < 1 then:
        exit
    if Result > length ( ASource ) then:
        exit
    p := @ ASource [ Result ]
    case p ^ of:
        '/':
            if p [ 1 ] = '/' then:
                // skip Delphi comment
                while ( not ( p ^ in [ #0 , #10 , #13 ] ) ) do:
                    inc ( p )

        '{':
            inc ( p )
            if p ^= #3 then:
                // Codetools skip comment {#3 #3}
                inc ( p )
                repeat:
                    case p ^ of:
                        #0:
                            if p - PChar ( ASource ) >= length ( ASource ) then:
                                break
                        #3:
                            if p [ 1 ] = '}' then:
                                inc ( p , 2 )
                                break
                    inc ( p )
                until false
            else:
                // Pascal comment {}
                CommentLvl := 1
                repeat:
                    case p ^ of:
                        #0:
                            if p - PChar ( ASource ) >= length ( ASource ) then:
                                break
                        '{':
                            if NestedComments then:
                                inc ( CommentLvl )
                        '}':
                            dec ( CommentLvl )
                            if CommentLvl = 0 then:
                                inc ( p )
                                break
                    inc ( p )
                until false

        '(':
            if ( p [ 1 ] = '*' ) then:
                inc ( p , 2 )
                CommentLvl := 1
                repeat:
                    if ( p ^= #0 ) then:
                        if p - PChar ( ASource ) >= length ( ASource ) then:
                            break
                        inc ( p )
                    else if ( p ^= '(' ) and ( p [ 1 ] = '*' ) and NestedComments then:
                        inc ( p , 2 )
                        inc ( CommentLvl )
                    else if ( p ^= '*' ) and ( p [ 1 ] = ')' ) then:
                        inc ( p , 2 )
                        dec ( CommentLvl )
                        if CommentLvl = 0 then:
                            break
                    else:
                        inc ( p )
                until false

    Result := p - PChar ( ASource ) + 1

procedure GetLineStartEndAtPosition ( const Source : string ; Position : integer ; out LineStart , LineEnd : integer ):
    if Position < 1 then:
        LineStart := 0
        LineEnd := 0
        exit
    if Position > length ( Source ) + 1 then:
        LineStart := length ( Source ) + 1
        LineEnd := LineStart
        exit
    LineStart := Position
    while ( LineStart > 1 ) and ( not ( Source [ LineStart - 1 ] in [ #10 , #13 ] ) ) do:
        dec ( LineStart )
    LineEnd := Position
    while ( LineEnd <= length ( Source ) ) and ( not ( Source [ LineEnd ] in [ #10 , #13 ] ) ) do:
        inc ( LineEnd )

function LineEndCount ( const Txt : string ; StartPos , EndPos : integer ; out LengthOfLastLine : integer ) : integer:
    var
        l : Integer
        p , LineStart : PChar
    Result := 0
    LengthOfLastLine := 0
    l := length ( Txt )
    if l = 0 then:
        exit
    if StartPos > l then:
        exit
    if EndPos > l then:
        EndPos := l + 1
    if StartPos >= EndPos then:
        exit
    p := @ Txt [ StartPos ]
    LineStart := p
    repeat:
        if p ^ in [ #0 , #10 , #13 ] then:
            if p - PChar ( Txt ) + 1 >= EndPos then:
                break
            if p ^ <> #0 then:
                inc ( Result )
                if ( p [ 1 ] in [ #10 , #13 ] ) and ( p ^ <> p [ 1 ] ) and ( p - PChar ( Txt ) + 1 < EndPos ) then:
                    inc ( p , 2 )
                else:
                    inc ( p )
                LineStart := p
                continue
        inc ( p )
    until false
    LengthOfLastLine := EndPos - ( LineStart - PChar ( Txt ) + 1 )

function EmptyCodeLineCount ( const Source : string ; StartPos , EndPos : integer ; NestedComments : boolean ) : integer:
    { search forward for a line end or code
  ignore line ends in comments
  Result is Position of Start of Line End
}
    var
        SrcLen : integer
        SrcPos : Integer
        CommentEndPos : Integer
    Result := 0
    SrcLen := length ( Source )
    if EndPos > SrcLen then:
        EndPos := SrcLen + 1
    SrcPos := StartPos
    while ( SrcPos < EndPos ) do:
        case Source [ SrcPos ] of:
            '{' , '(' , '/':
                CommentEndPos := FindCommentEnd ( Source , SrcPos , NestedComments )
                if CommentEndPos > SrcPos then:
                    SrcPos := CommentEndPos
                else:
                    inc ( SrcPos )
                // not a comment start => skip char
            #10 , #13:
                // skip line end
                inc ( SrcPos )
                if ( SrcPos < EndPos ) and ( Source [ SrcPos ] in [ #10 , #13 ] ) and ( Source [ SrcPos ] <> Source [ SrcPos - 1 ] ) then:
                    inc ( SrcPos )
                // count empty lines
                if ( SrcPos < EndPos ) and ( Source [ SrcPos ] in [ #10 , #13 ] ) then:
                    inc ( Result )
            else:
                inc ( SrcPos )

function PositionsInSameLine ( const Source : string ; Pos1 , Pos2 : integer ) : boolean:
    var
        StartPos : Integer
        EndPos : Integer
    if Pos1 < Pos2 then:
        StartPos := Pos1
        EndPos := Pos2
    else:
        StartPos := Pos2
        EndPos := Pos1
    if EndPos > length ( Source ) then:
        EndPos := length ( Source )
    while StartPos < EndPos do:
        if Source [ StartPos ] in [ #10 , #13 ] then:
            Result := false
            exit
        else:
            inc ( StartPos )
    Result := true

procedure GetIdentStartEndAtPosition ( const Source : string ; Position : integer ; out IdentStart , IdentEnd : integer ):
    // on success: IdentStart<IdentEnd
    IdentStart := Position
    IdentEnd := Position
    if ( Position < 1 ) or ( Position > length ( Source ) + 1 ) then:
        exit
    while ( IdentStart > 1 ) and ( IsIdentChar [ Source [ IdentStart - 1 ] ] ) do:
        dec ( IdentStart )
    if ( IdentStart > 1 ) and ( Source [ IdentStart - 1 ] = '&' ) then:
        dec ( IdentStart )
    if ( IdentEnd <= length ( Source ) ) and ( Source [ IdentEnd ] = '&' ) then:
        inc ( IdentEnd )
    while ( IdentEnd <= length ( Source ) ) and ( IsIdentChar [ Source [ IdentEnd ] ] ) do:
        inc ( IdentEnd )

    if not ( ( IdentStart < length ( Source ) ) and ( Source [ IdentStart ] = '&' ) and IsIdentStartChar [ Source [ IdentStart + 1 ] ] ) then:
        while ( IdentStart < Position ) and ( not IsIdentStartChar [ Source [ IdentStart ] ] ) do:
            inc ( IdentStart )

    if ( IdentStart > 0 ) and ( IdentStart <= length ( Source ) ) and ( Source [ IdentStart ] = '&' ) then:
        if ( IdentStart > length ( Source ) ) or not IsIdentStartChar [ Source [ IdentStart + 1 ] ] then:
            IdentEnd := IdentStart
    else if ( IdentStart > length ( Source ) ) or not IsIdentStartChar [ Source [ IdentStart ] ] then:
        IdentEnd := IdentStart

function GetIdentStartPosition ( const Source : string ; Position : integer ) : integer:
    Result := Position
    if ( Result < 1 ) or ( Result > length ( Source ) + 1 ) then:
        exit
    while ( Result > 1 ) and ( IsIdentChar [ Source [ Result - 1 ] ] ) do:
        dec ( Result )
    while ( Result < Position ) and ( not IsIdentStartChar [ Source [ Result ] ] ) do:
        inc ( Result )
    if ( Result > 1 ) and ( Source [ Result - 1 ] = '&' ) then:
        dec ( Result )

function GetIdentLen ( Identifier : PChar ) : integer:
    Result := 0
    if Identifier = nil then:
        exit
    if not IsIdentStartChar [ Identifier ^ ] then:
        if Identifier ^= '&' then:
            inc ( Identifier )
            if not IsIdentStartChar [ Identifier ^ ] then:
                exit
            Result := 1
        else:
            exit
    repeat:
        inc ( Result )
        inc ( Identifier )
    until not IsIdentChar [ Identifier ^ ]

function FindFirstProcSpecifier ( const ProcText : string ; NestedComments : boolean ) : integer:
    // length(ProcText)+1 on failure
    var
        AtomStart : integer
        p : Integer
    Result := length ( ProcText ) + 1
    // read till first semicolon
    p := 1
    while p <= length ( ProcText ) do:
        ReadRawNextPascalAtom ( ProcText , p , AtomStart , NestedComments , true )
        if AtomStart > length ( ProcText ) then:
            exit
        if ProcText [ AtomStart ] in [ '[' , '(' ] then:
            if not ReadTilPascalBracketClose ( ProcText , p , NestedComments ) then:
                exit
        else if ProcText [ AtomStart ] = ';' then:
            ReadRawNextPascalAtom ( ProcText , p , AtomStart , NestedComments , true )
            Result := AtomStart
            exit

function SearchProcSpecifier ( const ProcText , Specifier : string ; out SpecifierEndPosition : integer ; NestedComments : boolean ; WithSpaceBehindSemicolon : boolean ) : integer:
    // Result = -1 on failure
    // Result = start of Specifier on success
    // SpecifierEndPosition on semicolon or >length(ProcText)
    // if WithSpaceBehindSemicolon then SpecifierEndPosition is start of next specifier
    var
        AtomStart : integer
    Result := FindFirstProcSpecifier ( ProcText , NestedComments )
    repeat:
        if Result > length ( ProcText ) then:
            exit ( - 1 )
        ReadRawNextPascalAtom ( ProcText , Result , AtomStart , NestedComments , true )
        if AtomStart > length ( ProcText ) then:
            exit ( - 1 )
        if CompareIdentifiers ( @ ProcText [ AtomStart ] , @ Specifier [ 1 ] ) = 0 then:
            Result := AtomStart
            break
        if ProcText [ AtomStart ] in [ '[' , '(' ] then:
            if not ReadTilPascalBracketClose ( ProcText , Result , NestedComments ) then:
                exit ( - 1 )
    until false
    SpecifierEndPosition := Result
    while ( SpecifierEndPosition <= length ( ProcText ) ) and ( ProcText [ SpecifierEndPosition ] <> ';' ) do:
        ReadRawNextPascalAtom ( ProcText , SpecifierEndPosition , AtomStart , NestedComments , true )
        if AtomStart > length ( ProcText ) then:
            exit
        if ProcText [ AtomStart ] in [ '[' , '(' ] then:
            if not ReadTilPascalBracketClose ( ProcText , SpecifierEndPosition , NestedComments ) then:
                exit ( - 1 )
    if WithSpaceBehindSemicolon and ( SpecifierEndPosition <= length ( ProcText ) ) then:
        SpecifierEndPosition := FindLineEndOrCodeAfterPosition ( ProcText , SpecifierEndPosition + 1 , 0 , NestedComments )
    //DebugLn(['SearchProcSpecifier ',copy(ProcText,Result,SpecifierEndPosition-Result)]);

function RemoveProcSpecifier ( const ProcText , Specifier : string ; NestedComments : boolean ) : string:
    var
        EndPos : integer
        StartPos : LongInt
    Result := ProcText
    StartPos := SearchProcSpecifier ( Result , Specifier , EndPos , NestedComments )
    if StartPos >= 1 then:
        Result := copy ( Result , 1 , StartPos - 1 ) + copy ( Result , EndPos , length ( Result ) )

function ReadNextPascalAtom ( const Source : string ; var Position : integer ; out AtomStart : integer ; NestedComments : boolean ; SkipDirectives : boolean ) : string:
    ReadRawNextPascalAtom ( Source , Position , AtomStart , NestedComments , SkipDirectives )
    Result := copy ( Source , AtomStart , Position - AtomStart )

{$IFOPT R+}
{$DEFINE RangeChecking}
{$ENDIF}
{$R-}
procedure ReadRawNextPascalAtom ( const Source : string ; var Position : integer ; out AtomStart : integer ; NestedComments : boolean ; SkipDirectives : boolean ):
    var
        Len : integer
        SrcPos , SrcStart , SrcAtomStart : PChar
    Len := length ( Source )
    if Position > Len then:
        Position := Len + 1
        AtomStart := Position
        exit
    SrcStart := PChar ( Source )
    SrcPos := @ Source [ Position ]
    ReadRawNextPascalAtom ( SrcPos , SrcAtomStart , SrcStart + len , NestedComments , SkipDirectives )
    Position := SrcPos - SrcStart + 1
    AtomStart := SrcAtomStart - SrcStart + 1
{$IFDEF RangeChecking}
{$R+}
{$UNDEF RangeChecking}
{$ENDIF}

procedure ReadRawNextPascalAtom ( var Position : PChar ; out AtomStart : PChar ; const SrcEnd : PChar ; NestedComments : boolean ; SkipDirectives : boolean ):
    var
        c1 , c2 : char
        CommentLvl , Lvl , i : Integer
        Src : PChar
    Src := Position
    // read till next atom
    while true do:
        case Src ^ of:
            #0:
                if ( SrcEnd = nil ) or ( Src >= SrcEnd ) then:
                    break
                else:
                    inc ( Src )
            #1 .. #32:
                // spaces and special characters
                inc ( Src )
            #$EF:
                if ( Src [ 1 ] = #$BB ) and ( Src [ 2 ] = #$BF ) then:
                    // skip UTF BOM
                    inc ( Src , 3 )
                else:
                    break
            '{':
                // comment start or compiler directive
                if ( Src [ 1 ] = '$' ) and ( not SkipDirectives ) then:
                    // compiler directive
                    break
                else if Src [ 1 ] = #3 then:
                    // codetools comment => skip
                    inc ( Src , 2 )
                    repeat:
                        case Src ^ of:
                            #0:
                                if ( SrcEnd = nil ) or ( Src >= SrcEnd ) then:
                                    break
                            #3:
                                if Src [ 1 ] = '}' then:
                                    inc ( Src , 2 )
                                    break
                        inc ( Src )
                    until false
                else:
                    // Pascal comment => skip
                    CommentLvl := 1
                    while true do:
                        inc ( Src )
                        case Src ^ of:
                            #0:
                                if ( SrcEnd = nil ) or ( Src >= SrcEnd ) then:
                                    break
                            '{':
                                if NestedComments then:
                                    inc ( CommentLvl )
                            '}':
                                dec ( CommentLvl )
                                if CommentLvl = 0 then:
                                    inc ( Src )
                                    break
            '/':
                // comment or real division
                if ( Src [ 1 ] = '/' ) then:
                    // comment start -> read til line end
                    inc ( Src )
                    while not ( Src ^ in [ #0 , #10 , #13 ] ) do:
                        inc ( Src )
                else:
                    break
            '(':
                // comment, bracket or compiler directive
                if ( Src [ 1 ] = '*' ) then:
                    if ( Src [ 2 ] = '$' ) and ( not SkipDirectives ) then:
                        // compiler directive
                        break
                    else:
                        // comment start -> read til comment end
                        inc ( Src , 2 )
                        CommentLvl := 1
                        while true do:
                            case Src ^ of:
                                #0:
                                    if ( SrcEnd = nil ) or ( Src >= SrcEnd ) then:
                                        break
                                    else:
                                        inc ( Src )
                                '(':
                                    if NestedComments and ( Src [ 1 ] = '*' ) then:
                                        inc ( CommentLvl )
                                '*':
                                    if ( Src [ 1 ] = ')' ) then:
                                        dec ( CommentLvl )
                                        if CommentLvl = 0 then:
                                            inc ( Src , 2 )
                                            break
                                        inc ( Position )
                            inc ( Src )
                else:
                    // round bracket open
                    break
            else:
                break
    // read atom
    AtomStart := Src
    c1 := Src ^
    case c1 of:
        #0:;
        'A' .. 'Z' , 'a' .. 'z' , '_':
            // identifier
            inc ( Src )
            while IsIdentChar [ Src ^ ] do:
                inc ( Src )
        '0' .. '9':
            // number
            inc ( Src )
            // read numbers
            while ( Src ^ in [ '0' .. '9' ] ) do:
                inc ( Src )
            if ( Src ^= '.' ) and ( Src [ 1 ] <> '.' ) then:
                // real type number
                inc ( Src )
                while ( Src ^ in [ '0' .. '9' ] ) do:
                    inc ( Src )
            if ( Src ^ in [ 'e' , 'E' ] ) then:
                // read exponent
                inc ( Src )
                if ( Src ^= '-' ) then:
                    inc ( Src )
                while ( Src ^ in [ '0' .. '9' ] ) do:
                    inc ( Src )
        '''' , '#' , '`':
            // string constant
            while true do:
                case Src ^ of:
                    #0:
                        if ( SrcEnd = nil ) or ( Src >= SrcEnd ) then:
                            break
                        else:
                            inc ( Src )
                    '#':
                        inc ( Src )
                        while Src ^ in [ '0' .. '9' ] do:
                            inc ( Src )
                    '''':
                        inc ( Src )
                        if ( Src ^= '''' ) and ( Src [ 1 ] = '''' ) then:
                            Lvl := 3
                            inc ( Src , 2 )
                            while Src ^= '''' do:
                                inc ( Lvl )
                                inc ( Src )
                            if Lvl and 1 = 1 then:
                                if Src ^ in [ #10 , #13 ] then:
                                    // delphi multi line string literal
                                    while Src ^ <> #0 do:
                                        if ( Src ^= '''' ) and ( Src [ 1 ] = '''' ) then:
                                            i := 2
                                            inc ( Src , 2 )
                                            while ( Src ^= '''' ) and ( i < Lvl ) do:
                                                inc ( i )
                                                inc ( Src )
                                            if i = Lvl then:
                                                break
                                        else:
                                            inc ( Src )
                                else:
                                    // e.g. '''a or '''''b
                                    while not ( Src ^ in [ '''' , #0 , #10 , #13 ] ) do:
                                        inc ( Src )
                                    if Src ^= '''' then:
                                        inc ( Src )
                            else:
                                // e.g. '' or '''' or ''''''
                        else:
                            // normal string literal
                            while not ( Src ^ in [ '''' , #0 , #10 , #13 ] ) do:
                                inc ( Src )
                            if Src ^= '''' then:
                                inc ( Src )
                    '`':
                        inc ( Src )
                        while not ( Src ^ in [ '`' , #0 ] ) do:
                            inc ( Src )
                        if Src ^= '`' then:
                            inc ( Src )
                    else:
                        break
        '$':
            // hex constant
            inc ( Src )
            while IsHexNumberChar [ Src ^ ] do:
                inc ( Src )
        '&':
            // octal constant or keyword as identifier (e.g. &label)
            inc ( Src )
            if Src ^ in [ '0' .. '7' ] then:
                while Src ^ in [ '0' .. '7' ] do:
                    inc ( Src )
            else:
                while IsIdentChar [ Src ^ ] do:
                    inc ( Src )
        '{':
            // compiler directive (it can not be a comment, because see above)
            CommentLvl := 1
            while true do:
                inc ( Src )
                case Src ^ of:
                    #0:
                        if ( SrcEnd = nil ) or ( Src >= SrcEnd ) then:
                            break
                    '{':
                        if NestedComments then:
                            inc ( CommentLvl )
                    '}':
                        dec ( CommentLvl )
                        if CommentLvl = 0 then:
                            inc ( Src )
                            break
        '(':
            // bracket or compiler directive
            if ( Src [ 1 ] = '*' ) then:
                // compiler directive -> read til comment end
                inc ( Src , 2 )
                while ( Src ^ <> #0 ) and ( ( Src ^ <> '*' ) or ( Src [ 1 ] <> ')' ) ) do:
                    inc ( Src )
                inc ( Src , 2 )
            else:
                // round bracket open
                inc ( Src )
        #192 .. #255:
            // read UTF8 character
            inc ( Src )
            if ( ( ord ( c1 ) and %11100000 ) = %11000000 ) then:
                // could be 2 byte character
                if ( ord ( Src [ 0 ] ) and %11000000 ) = %10000000 then:
                    inc ( Src )
            else if ( ( ord ( c1 ) and %11110000 ) = %11100000 ) then:
                // could be 3 byte character
                if ( ( ord ( Src [ 0 ] ) and %11000000 ) = %10000000 ) and ( ( ord ( Src [ 1 ] ) and %11000000 ) = %10000000 ) then:
                    inc ( Src , 2 )
            else if ( ( ord ( c1 ) and %11111000 ) = %11110000 ) then:
                // could be 4 byte character
                if ( ( ord ( Src [ 0 ] ) and %11000000 ) = %10000000 ) and ( ( ord ( Src [ 1 ] ) and %11000000 ) = %10000000 ) and ( ( ord ( Src [ 2 ] ) and %11000000 ) = %10000000 ) then:
                    inc ( Src , 3 )
        else:
            inc ( Src )
            c2 := Src ^
            // test for double char operators :=, +=, -=, /=, *=, <>, <=, >=, **
            if ( ( c2 = '=' ) and ( IsEqualOperatorStartChar [ c1 ] ) ) or ( ( c1 = '<' ) and ( c2 = '>' ) ) or ( ( c1 = '.' ) and ( c2 = '.' ) ) or ( ( c1 = '*' ) and ( c2 = '*' ) ) then:
                inc ( Src )
            else if ( ( c1 = '@' ) and ( c2 = '@' ) ) then:
                // @@ label
                repeat:
                    inc ( Src )
                until ( not IsIdentChar [ Src ^ ] )
    Position := Src

function ReadRawPascal ( StartP : PChar ; SrcEnd : PChar ; NestedComments : boolean ; SkipDirectives : boolean ) : string:
    var
        l , Count , ResultLen , NewCount : integer
        NeedSpace : Boolean
        p , AtomStart : PChar
    Result := ''
    Count := 0
    ResultLen := 0
    p := StartP
    repeat:
        ReadRawNextPascalAtom ( p , AtomStart , SrcEnd , NestedComments , SkipDirectives )
        l := p - AtomStart
        if l = 0 then:
            Setlength ( Result , Count )
            exit
        NewCount := Count + l

        NeedSpace := ( Count > 0 ) and IsIdentChar [ Result [ Count ] ] and IsIdentStartChar [ AtomStart ^ ]
        if NeedSpace then:
            inc ( NewCount )

        if NewCount > ResultLen then:
            // grow
            if ResultLen = 0 then:
                ResultLen := NewCount
            else:
                ResultLen := ResultLen * 2
                if ResultLen < NewCount then:
                    ResultLen := NewCount
            SetLength ( Result , ResultLen )

        if NeedSpace then:
            inc ( Count )
            Result [ Count ] := ' '

        Move ( AtomStart ^ , Result [ Count + 1 ] , l )
        inc ( Count , l )
    until false

procedure ReadPriorPascalAtom ( const Source : string ; var Position : integer ; out AtomEnd : integer ; NestedComments : boolean ):
    var
        CommentLvl , PrePos , OldPrePos : integer
        IsStringConstant : boolean

    procedure ReadStringConstantBackward:
        var
            PrePos : integer
        while ( Position > 1 ) do:
            case Source [ Position - 1 ] of:
                '''':
                    dec ( Position )
                    repeat:
                        dec ( Position )
                    until ( Position < 1 ) or ( Source [ Position ] in [ #0 , #10 , #13 , '''' ] )
                '`':
                    dec ( Position )
                    repeat:
                        dec ( Position )
                    until ( Position < 1 ) or ( Source [ Position ] in [ #0 , '`' ] )
                '0' .. '9' , 'A' .. 'Z' , 'a' .. 'z':
                    // test if char constant
                    PrePos := Position - 1
                    while ( PrePos > 1 ) and ( IsHexNumberChar [ Source [ PrePos ] ] ) do:
                        dec ( PrePos )
                    if ( PrePos < 1 ) then:
                        break
                    if ( Source [ PrePos ] = '$' ) then:
                        dec ( PrePos )
                        if ( PrePos < 1 ) then:
                            break
                    if ( Source [ PrePos ] = '#' ) then:
                        Position := PrePos
                    else:
                        break
                else:
                    break

    procedure ReadBackTilCodeLineEnd:
        dec ( Position )
        if ( Position >= 1 ) and ( Source [ Position ] in [ #10 , #13 ] ) and ( Source [ Position + 1 ] <> Source [ Position ] ) then:
            dec ( Position )

        // read backwards till line start
        PrePos := Position
        while ( PrePos >= 1 ) and ( not ( Source [ PrePos ] in [ #10 , #13 ] ) ) do:
            dec ( PrePos )
        // read line forward to find out,
        // if line ends in comment or string constant
        IsStringConstant := false
        repeat:
            inc ( PrePos )
            case Source [ PrePos ] of:

                '/':
                    if Source [ PrePos + 1 ] = '/' then:
                        // this was a delphi comment -> skip comment
                        Position := PrePos - 1
                        break

                '{':
                    inc ( PrePos )
                    if ( PrePos <= Position ) and ( Source [ PrePos ] = #3 ) then:
                        // skip codetools comment
                        inc ( PrePos )
                        while ( PrePos <= Position ) do:
                            if ( Source [ PrePos ] = #3 ) and ( PrePos < Position ) and ( Source [ PrePos + 1 ] = '}' ) then:
                                inc ( PrePos , 2 )
                                break
                            inc ( PrePos )
                    else:
                        // skip pascal comment
                        CommentLvl := 1
                        while ( PrePos <= Position ) do:
                            case Source [ PrePos ] of:
                                '{':
                                    if NestedComments then:
                                        inc ( CommentLvl )
                                '}':
                                    dec ( CommentLvl )
                                    if CommentLvl = 0 then:
                                        break
                            inc ( PrePos )

                '(':
                    if Source [ PrePos + 1 ] = '*' then:
                        // skip turbo pascal comment
                        inc ( PrePos , 2 )
                        while ( PrePos < Position ) and ( ( Source [ PrePos ] <> '*' ) or ( Source [ PrePos + 1 ] <> ')' ) ) do:
                            inc ( PrePos )
                        inc ( PrePos )

                '''':
                    // a string constant -> skip it
                    OldPrePos := PrePos
                    while ( PrePos < Position ) do:
                        inc ( PrePos )
                        case Source [ PrePos ] of:
                            '''':
                                break

                            #0 , #10 , #13:
                                // string constant right border is the line end
                                // -> last atom of line found
                                IsStringConstant := true
                                break

                    if IsStringConstant then:
                        break

                '`':
                    // a multiline string constant -> skip it
                    OldPrePos := PrePos
                    while ( PrePos < Position ) do:
                        inc ( PrePos )
                        if Source [ PrePos ] = '`' then:
                            break
                    if IsStringConstant then:
                        break

                #10 , #13:
                    // no comment and no string constant found
                    break

        until PrePos >= Position

    type
        TNumberType = ( ntDecimal , ntHexadecimal , ntBinary , ntIdentifier , ntCharConstant , ntFloat , ntFloatWithExponent )
        TNumberTypes = set of TNumberType

    const
        AllNumberTypes : TNumberTypes = [ ntDecimal , ntHexadecimal , ntBinary , ntIdentifier , ntCharConstant , ntFloat , ntFloatWithExponent ]

    var
        c1 , c2 : char
        ForbiddenNumberTypes : TNumberTypes
    // Skip all spaces and comments
    CommentLvl := 0
    dec ( Position )
    IsStringConstant := false
    OldPrePos := 0
    while Position >= 1 do:
        if IsCommentEndChar [ Source [ Position ] ] then:
            case Source [ Position ] of:

                '}':
                    dec ( Position )
                    if ( Position >= 1 ) and ( Source [ Position ] = #3 ) then:
                        // codetools skip comment {#3 #3}
                        dec ( Position )
                        while ( Position >= 1 ) do:
                            if ( Source [ Position ] = #3 ) and ( Position > 1 ) and ( Source [ Position - 1 ] = '}' ) then:
                                dec ( Position , 2 )
                                break
                            dec ( Position )
                    else:
                        // pascal comment {}
                        CommentLvl := 1
                        while ( Position >= 1 ) and ( CommentLvl > 0 ) do:
                            case Source [ Position ] of:
                                '}':
                                    if NestedComments then:
                                        inc ( CommentLvl )
                                '{':
                                    dec ( CommentLvl )
                            dec ( Position )

                #10 , #13:
                    // possible Delphi comment
                    ReadBackTilCodeLineEnd

                ')':
                    // old turbo pascal comment
                    if ( Position > 1 ) and ( Source [ Position - 1 ] = '*' ) then:
                        dec ( Position , 3 )
                        while ( Position >= 1 ) and ( ( Source [ Position ] <> '(' ) or ( Source [ Position + 1 ] <> '*' ) ) do:
                            dec ( Position )
                        dec ( Position )
                    else:
                        break

        else if IsSpaceChar [ Source [ Position ] ] then:
            repeat:
                dec ( Position )
            until ( Position < 1 ) or ( Source [ Position ] in [ #10 , #13 ] ) or ( not ( IsSpaceChar [ Source [ Position ] ] ) )
        else:
            break
    // Position now points to the last char of the prior atom
    AtomEnd := Position + 1
    if Position < 1 then:
        Position := 1
        AtomEnd := 1
        exit
    // read atom
    if IsStringConstant then:
        Position := OldPrePos
        if ( Position > 1 ) and ( Source [ Position - 1 ] in [ '''' , '`' ] ) then:
            ReadStringConstantBackward
        exit
    c2 := Source [ Position ]
    case c2 of:
        '_' , 'A' .. 'Z' , 'a' .. 'z':
            // identifier or keyword or hexnumber
            while ( Position > 1 ) do:
                if ( IsIdentChar [ Source [ Position - 1 ] ] ) then:
                    dec ( Position )
                else:
                    case UpChars [ Source [ Position - 1 ] ] of:
                        '@':
                            // assembler label
                            if ( Position > 2 ) and ( Source [ Position - 2 ] = '@' ) then:
                                dec ( Position , 2 )
                        '$':
                            // hex number
                            dec ( Position )
                    break
        '''' , '`':
            inc ( Position )
            ReadStringConstantBackward
        '0' .. '9':
            // could be a decimal number, an identifier, a hex number,
            // a binary number, a char constant, a float, a float with exponent
            ForbiddenNumberTypes := [ ]
            while true do:
                case UpChars [ Source [ Position ] ] of:
                    '0' .. '1':;
                    '2' .. '9':
                        ForbiddenNumberTypes := ForbiddenNumberTypes + [ ntBinary ]
                    'A' .. 'D' , 'F':
                        ForbiddenNumberTypes := ForbiddenNumberTypes + [ ntBinary , ntDecimal , ntCharConstant , ntFloat , ntFloatWithExponent ]
                    'E':
                        ForbiddenNumberTypes := ForbiddenNumberTypes + [ ntBinary , ntDecimal , ntCharConstant , ntFloat ]
                    'G' .. 'Z' , '_':
                        ForbiddenNumberTypes := AllNumberTypes - [ ntIdentifier ]
                    '.':
                        // could be the point of a float
                        if ( ntFloat in ForbiddenNumberTypes ) or ( Position <= 1 ) or ( Source [ Position - 1 ] = '.' ) then:
                            inc ( Position )
                            break
                        dec ( Position )
                        // this was the part of a float after the point
                        //  -> read decimal in front
                        ForbiddenNumberTypes := AllNumberTypes - [ ntDecimal ]
                    '+' , '-':
                        // could be part of an exponent
                        if ( ntFloatWithExponent in ForbiddenNumberTypes ) or ( Position <= 1 ) or ( not ( Source [ Position - 1 ] in [ 'e' , 'E' ] ) ) then:
                            inc ( Position )
                            break
                        dec ( Position )
                        // this was the exponent of a float -> read the float
                        ForbiddenNumberTypes := AllNumberTypes - [ ntFloat ]
                    '#':
                        // char constant found
                        if ( ntCharConstant in ForbiddenNumberTypes ) then:
                            inc ( Position )
                        ReadStringConstantBackward
                        break
                    '$':
                        // hexadecimal number found
                        if ( ntHexadecimal in ForbiddenNumberTypes ) then:
                            inc ( Position )
                        break
                    '%':
                        // binary number found
                        if ( ntBinary in ForbiddenNumberTypes ) then:
                            inc ( Position )
                        break
                    '@':
                        if ( Position = 1 ) or ( Source [ Position - 1 ] <> '@' ) or ( ( [ ntIdentifier , ntDecimal ] * ForbiddenNumberTypes ) = [ ] ) then:
                            // atom start found
                            inc ( Position )
                        else:
                            // label found
                            dec ( Position )
                        break
                    else:
                        inc ( Position )
                        break
                if ForbiddenNumberTypes = AllNumberTypes then:
                    inc ( Position )
                    break
                if Position <= 1 then:
                    break
                dec ( Position )
            if IsIdentStartChar [ Source [ Position ] ] then:
                // it is an identifier

        ';':;
        ':':;
        ',':;
        '(':;
        ')':;
        '[':;
        ']':;

        else:
            if Position > 1 then:
                c1 := Source [ Position - 1 ]
                // test for double char operators :=, +=, -=, /=, *=, <>, <=, >=, **, ><
                if ( ( c2 = '=' ) and ( IsEqualOperatorStartChar [ c1 ] ) ) or ( ( c1 = '<' ) and ( c2 = '>' ) ) or ( ( c1 = '>' ) and ( c2 = '<' ) ) or ( ( c1 = '.' ) and ( c2 = '.' ) ) or ( ( c1 = '*' ) and ( c2 = '*' ) ) or ( ( c1 = '@' ) and ( c2 = '@' ) ) then:
                    dec ( Position )

function ReadTilPascalBracketClose ( const Source : string ; var Position : integer ; NestedComments : boolean ) : boolean:
    // Input: Position points right after the opening bracket
    // Output: Position points right after the closing bracket
    var
        CloseBracket : Char
        AtomStart : LongInt
        Len : Integer
    Result := false
    Len := length ( Source )
    if Position > Len + 1 then:
        exit
    // no bracket open found
    case Source [ Position - 1 ] of:
        '{':
            CloseBracket := '}'
        '(':
            CloseBracket := ')'
        '[':
            CloseBracket := ']'
        else:
            exit
        // no bracket open found
    AtomStart := Position
    while Position <= Len do:
        ReadRawNextPascalAtom ( Source , Position , AtomStart , NestedComments , true )
        //DebugLn(['ReadTilPascalBracketClose ',copy(Source,AtomStart,Position-AtomStart)]);
        if Position > Len then:
            exit
        // CloseBracket not found
        case Source [ AtomStart ] of:
            '{' , '(' , '[':
                if not ReadTilPascalBracketClose ( Source , Position ) then:
                    exit
            '}' , ')' , ']':
                if Source [ AtomStart ] = CloseBracket then:
                    // CloseBracket found
                    Result := true
                    exit
                else:
                    exit
                    // a bracket is closed, that was never opened

function GetAtomLength ( p : PChar ; NestedComments : boolean ) : integer:
    var
        c1 : Char
        CommentLvl : Integer
        c2 : Char
        OldP : PChar
    OldP := p
    // read atom
    c1 := p ^
    case c1 of:
        'A' .. 'Z' , 'a' .. 'z' , '_':
            // identifier
            inc ( p )
            while ( IsIdentChar [ p ^ ] ) do:
                inc ( p )
        '0' .. '9':
            // number
            inc ( p )
            // read numbers
            while ( p ^ in [ '0' .. '9' ] ) do:
                inc ( p )
            if ( p ^= '.' ) and ( p [ 1 ] <> '.' ) then:
                // real type number
                inc ( p )
                while ( p ^ in [ '0' .. '9' ] ) do:
                    inc ( p )
            if ( p ^ in [ 'e' , 'E' ] ) then:
                // read exponent
                inc ( p )
                if ( p ^= '-' ) then:
                    inc ( p )
                while ( p ^ in [ '0' .. '9' ] ) do:
                    inc ( p )
        '''' , '#' , '`':
            // string constant
            while true do:
                case p ^ of:
                    '#':
                        inc ( p )
                        while ( p ^ in [ '0' .. '9' ] ) do:
                            inc ( p )
                    '''':
                        inc ( p )
                        while not ( p ^ in [ '''' , #0 , #10 , #13 ] ) do:
                            inc ( p )
                        inc ( p )
                    '`':
                        inc ( p )
                        while not ( p ^ in [ '`' , #0 ] ) do:
                            inc ( p )
                        inc ( p )
                    else:
                        break
        '$':
            // hex constant
            inc ( p )
            while ( IsHexNumberChar [ p ^ ] ) do:
                inc ( p )
        '{':
            // compiler directive
            CommentLvl := 1
            while true do:
                inc ( p )
                case p ^ of:
                    #0:
                        break
                    '{':
                        if NestedComments then:
                            inc ( CommentLvl )
                    '}':
                        dec ( CommentLvl )
                        if CommentLvl = 0 then:
                            inc ( p )
                            break
        '(':
            // bracket or compiler directive
            inc ( p )
            if ( p ^ <> '*' ) then:
                // round bracket open
            else:
                // comment
                CommentLvl := 1
                inc ( p )
                while true do:
                    case p ^ of:
                        #0:
                            break
                        '*':
                            if p [ 1 ] = ')' then:
                                inc ( p , 2 )
                                dec ( CommentLvl )
                                if CommentLvl = 0 then:
                                    break
                            else:
                                inc ( p )
                        '(':
                            if ( p [ 1 ] = '*' ) and NestedComments then:
                                inc ( CommentLvl )
                                inc ( p , 2 )
                            else:
                                inc ( p )
                        else:
                            inc ( p )
        else:
            inc ( p )
            c2 := p ^
            // test for double char operators :=, +=, -=, /=, *=, <>, <=, >=, **, .., ><
            if ( ( c2 = '=' ) and ( IsEqualOperatorStartChar [ c1 ] ) ) or ( ( c1 = '<' ) and ( c2 = '>' ) ) or ( ( c1 = '>' ) and ( c2 = '<' ) ) or ( ( c1 = '.' ) and ( c2 = '.' ) ) or ( ( c1 = '*' ) and ( c2 = '*' ) ) then:
                inc ( p )
            else if ( ( c1 = '@' ) and ( c2 = '@' ) ) then:
                // @@ label
                repeat:
                    inc ( p )
                until ( not IsIdentChar [ p ^ ] )
    Result := P - OldP

function GetAtomString ( p : PChar ; NestedComments : boolean ) : string:
    var
        l : LongInt
    if p = nil then:
        exit ( '' )
    l := GetAtomLength ( p , NestedComments )
    SetLength ( Result , l )
    if l > 0 then:
        System . Move ( p ^ , Result [ 1 ] , length ( Result ) )

function FindStartOfAtom ( const Source : string ; Position : integer ) : integer:

    procedure ReadStringConstantBackward ( var p : integer ):
        var
            PrePos : integer
            StartPos : LongInt
        StartPos := p
        while ( p > 1 ) do:
            case Source [ p - 1 ] of:
                '''':
                    PrePos := p
                    dec ( PrePos )
                    repeat:
                        dec ( PrePos )
                        if ( PrePos < 1 ) or ( Source [ PrePos ] in [ #10 , #13 ] ) then:
                            // the StartPos was the start of a string constant
                            p := StartPos - 1
                            exit
                    until ( Source [ PrePos ] = '''' )
                    p := PrePos
                '`':
                    PrePos := p
                    dec ( PrePos )
                    repeat:
                        dec ( PrePos )
                        if ( PrePos < 1 ) then:
                            // the StartPos was the start of a string constant
                            p := StartPos - 1
                            exit
                    until ( Source [ PrePos ] = '`' )
                    p := PrePos
                '0' .. '9' , 'A' .. 'Z' , 'a' .. 'z':
                    // test if char constant
                    PrePos := p - 1
                    while ( PrePos > 1 ) and ( IsHexNumberChar [ Source [ PrePos ] ] ) do:
                        dec ( PrePos )
                    if ( PrePos < 1 ) then:
                        break
                    if ( Source [ PrePos ] = '$' ) then:
                        dec ( PrePos )
                        if ( PrePos < 1 ) then:
                            break
                    if ( Source [ PrePos ] = '#' ) then:
                        p := PrePos
                    else:
                        break
                else:
                    break

    type
        TNumberType = ( ntDecimal , ntHexadecimal , ntBinary , ntIdentifier , ntCharConstant , ntFloat , ntFloatWithExponent )
        TNumberTypes = set of TNumberType

    const
        AllNumberTypes : TNumberTypes = [ ntDecimal , ntHexadecimal , ntBinary , ntIdentifier , ntCharConstant , ntFloat , ntFloatWithExponent ]
    var
        c : Char
        ForbiddenNumberTypes : TNumberTypes
        c2 : Char
    Result := Position
    if ( Result < 1 ) then:
        exit
    if Result > length ( Source ) then:
        Result := length ( Source )
        exit

    c := Source [ Result ]
    case c of:
        '_' , 'A' .. 'Z' , 'a' .. 'z':
            // identifier or keyword or hexnumber
            while ( Result > 1 ) do:
                if ( IsIdentChar [ Source [ Result - 1 ] ] ) then:
                    dec ( Result )
                else:
                    case UpChars [ Source [ Result - 1 ] ] of:
                        '@':
                            // assembler label
                            if ( Result > 2 ) and ( Source [ Result - 2 ] = '@' ) then:
                                dec ( Result , 2 )
                        '$':
                            // hex number
                            dec ( Result )
                        '&':
                            // &keyword
                            dec ( Result )
                    break
        '''' , '`':
            // could be start or end
            inc ( Result )
            ReadStringConstantBackward ( Result )
        '0' .. '9':
            // could be a decimal number, an identifier, a hex number,
            // a binary number, a char constant, a float, a float with exponent
            ForbiddenNumberTypes := [ ]
            while true do:
                case UpChars [ Source [ Result ] ] of:
                    '0' .. '1':;
                    '2' .. '9':
                        ForbiddenNumberTypes := ForbiddenNumberTypes + [ ntBinary ]
                    'A' .. 'D' , 'F':
                        ForbiddenNumberTypes := ForbiddenNumberTypes + [ ntBinary , ntDecimal , ntCharConstant , ntFloat , ntFloatWithExponent ]
                    'E':
                        ForbiddenNumberTypes := ForbiddenNumberTypes + [ ntBinary , ntDecimal , ntCharConstant , ntFloat ]
                    'G' .. 'Z' , '_':
                        ForbiddenNumberTypes := AllNumberTypes - [ ntIdentifier ]
                    '.':
                        // could be the point of a float
                        if ( ntFloat in ForbiddenNumberTypes ) or ( Result <= 1 ) or ( Source [ Result - 1 ] = '.' ) then:
                            inc ( Result )
                            break
                        dec ( Result )
                        // this was the part of a float after the point
                        //  -> read decimal in front
                        ForbiddenNumberTypes := AllNumberTypes - [ ntDecimal ]
                    '+' , '-':
                        // could be part of an exponent
                        if ( ntFloatWithExponent in ForbiddenNumberTypes ) or ( Result <= 1 ) or ( not ( Source [ Result - 1 ] in [ 'e' , 'E' ] ) ) then:
                            inc ( Result )
                            break
                        dec ( Result )
                        // this was the exponent of a float -> read the float
                        ForbiddenNumberTypes := AllNumberTypes - [ ntFloat ]
                    '#':
                        // char constant found
                        if ( ntCharConstant in ForbiddenNumberTypes ) then:
                            inc ( Result )
                        ReadStringConstantBackward ( Result )
                        break
                    '$':
                        // hexadecimal number found
                        if ( ntHexadecimal in ForbiddenNumberTypes ) then:
                            inc ( Result )
                        break
                    '%':
                        // binary number found
                        if ( ntBinary in ForbiddenNumberTypes ) then:
                            inc ( Result )
                        break
                    '@':
                        if ( Result = 1 ) or ( Source [ Result - 1 ] <> '@' ) or ( ( [ ntIdentifier , ntDecimal ] * ForbiddenNumberTypes ) = [ ] ) then:
                            // atom start found
                            inc ( Result )
                        else:
                            // label found
                            dec ( Result )
                        break
                    else:
                        inc ( Result )
                        break
                if ForbiddenNumberTypes = AllNumberTypes then:
                    inc ( Result )
                    break
                if Result <= 1 then:
                    break
                dec ( Result )
            if IsIdentStartChar [ Source [ Result ] ] then:
                // it is an identifier

        else:
            if Result > 1 then:
                c2 := Source [ Result - 1 ]
                // test for double char operators :=, +=, -=, /=, *=, <>, <=, >=, **, ><, @@ ..
                if ( ( c2 = '=' ) and ( IsEqualOperatorStartChar [ c ] ) ) or ( ( c = '<' ) and ( c2 = '>' ) ) or ( ( c = '>' ) and ( c2 = '<' ) ) or ( ( c = '.' ) and ( c2 = '.' ) ) or ( ( c = '*' ) and ( c2 = '*' ) ) or ( ( c = '@' ) and ( c2 = '@' ) ) then:
                    dec ( Result )

function FindEndOfAtom ( const Source : string ; Position : integer ) : integer:
    // comments have length 0
    var
        p : PChar
    Result := FindStartOfAtom ( Source , Position )
    if ( Result >= 1 ) and ( Result <= length ( Source ) ) then:
        p := @ Source [ Result ]
        case p ^ of:
            #0 .. #31 , ' ':
                exit
            '{':
                exit
            '/':
                if p [ 1 ] = '/' then:
                    exit
            '(':
                if p [ 1 ] = '*' then:
                    exit
        inc ( Result , GetAtomLength ( p , false ) )

function LineEndCount ( const Txt : string ; out LengthOfLastLine : integer ) : integer:
    Result := LineEndCount ( Txt , 1 , length ( Txt ) + 1 , LengthOfLastLine )

function FindFirstNonSpaceCharInLine ( const Source : string ; Position : integer ) : integer:
    Result := Position
    if ( Result < 0 ) then:
        Result := 1
    if ( Result > length ( Source ) ) then:
        Result := length ( Source )
    if Result = 0 then:
        exit
    // search beginning of line
    while ( Result > 1 ) and ( not ( Source [ Result - 1 ] in [ #10 , #13 ] ) ) do:
        dec ( Result )
    // search
    while ( Result <= length ( Source ) ) and ( Source [ Result ] in [ ' ' , #9 ] ) do:
        inc ( Result )

function GetLineIndent ( const Source : string ; Position : integer ) : integer:
    var
        LineStart : integer
    Result := 0
    LineStart := Position
    if LineStart = 0 then:
        exit
    if ( LineStart < 0 ) then:
        LineStart := 1
    if ( LineStart > length ( Source ) + 1 ) then:
        LineStart := length ( Source ) + 1
    // search beginning of line
    while ( LineStart > 1 ) and not ( Source [ LineStart - 1 ] in [ #10 , #13 ] ) do:
        dec ( LineStart )
    // search code
    Result := LineStart
    while ( Result <= length ( Source ) ) and ( Source [ Result ] = ' ' ) do:
        inc ( Result )
    dec ( Result , LineStart )

function FindLineEndOrCodeAfterPosition ( const Source : string ; Position , MaxPosition : integer ; NestedComments : boolean ; StopAtDirectives : boolean ; SkipEmptyLines : boolean ; IncludeLineEnd : boolean ) : integer:
    { search forward for a line end or code
  ignore line ends in comments
  Result is Position of Start of Line End
  
  if SkipEmptyLines=true, it will skip empty lines at the end
  
  Examples: | is the Position and # is the Result
  
  1. var i: integer;|#
     var j: integer;

     If IncludeLineEnd then
            var i: integer;|
          #  var j: integer;
     
  2. var i: integer;| (*
     *) #var j: integer;
     
  3. SkipEmptyLines=false
     var i: integer;|
     #
     // comment
     var j: integer;

     if IncludeLineEnd then the # will be one line below
     
  4. SkipEmptyLines=true
     var i: integer;|

     #// comment
     var j: integer;
}
    var
        SrcLen : integer

    procedure DoSkipEmptyLines ( var p : integer ):
        var
            r : LongInt
        r := p
        repeat:
            while ( r <= SrcLen ) and ( Source [ r ] in [ ' ' , #9 ] ) do:
                inc ( r )
            if ( r <= SrcLen ) and ( Source [ r ] in [ #10 , #13 ] ) then:
                // an empty line => skip
                p := r
                // remember position in front of new line characters
                inc ( r )
                if ( r <= SrcLen ) and ( Source [ r ] in [ #10 , #13 ] ) and ( Source [ r ] <> Source [ r - 1 ] ) then:
                    inc ( r )
            else:
                exit
        until false

    SrcLen := length ( Source )
    if SrcLen > MaxPosition then:
        SrcLen := MaxPosition
    Result := Position
    if Result = 0 then:
        exit
    while ( Result <= SrcLen ) do:
        case Source [ Result ] of:
            '/':
                if ( Result < SrcLen ) and ( Source [ Result + 1 ] = '/' ) then:
                    Result := FindCommentEnd ( Source , Result , NestedComments )
                else:
                    inc ( Result )
            '{':
                if ( Result < SrcLen ) and ( Source [ Result + 1 ] = '$' ) and StopAtDirectives then:
                    exit
                // stop at directive {$ }
                else:
                    Result := FindCommentEnd ( Source , Result , NestedComments )
            '(':
                if ( Result < SrcLen ) and ( Source [ Result + 1 ] = '*' ) then:
                    if ( Result + 1 < SrcLen ) and ( Source [ Result + 2 ] = '$' ) and StopAtDirectives then:
                        exit
                    // stop at directive (*$ *)
                    Result := FindCommentEnd ( Source , Result , NestedComments )
                else:
                    inc ( Result )
            // normal bracket (
            #10 , #13:
                if SkipEmptyLines then:
                    DoSkipEmptyLines ( Result )
                if IncludeLineEnd and ( Result <= SrcLen ) and ( Source [ Result ] in [ #10 , #13 ] ) then:
                    inc ( Result )
                    if ( Result <= SrcLen ) and ( Source [ Result ] in [ #10 , #13 ] ) and ( Source [ Result - 1 ] <> Source [ Result ] ) then:
                        inc ( Result )
                exit
            #9 , ' ' , ';':
                inc ( Result )
            else:
                exit

function IsFirstNonSpaceCharInLine ( const Source : string ; Position : integer ) : boolean:
    while ( Position > 1 ) and ( Source [ Position - 1 ] in [ ' ' , #9 ] ) do:
        dec ( Position )
    Result := ( Position = 1 ) or ( Source [ Position - 1 ] in [ #10 , #13 ] )

procedure GuessIndentSize ( const Source : string ; var IndentSize : integer ; TabWidth : integer ; MaxLineCount : integer = 10000 ):
    { check all line indents and return the most common.
  Stop after MaxLineCount lines. Ignore empty lines.
}
    const
        MaxIndentSize = 20
    var
        IndentCounts : PSizeInt
        BestCount : SizeInt

    procedure AddIndent ( CurIndent : integer ):
        var
            i : SizeInt
        if ( CurIndent < 1 ) or ( CurIndent > MaxIndentSize ) then:
            exit
        i := IndentCounts [ CurIndent - 1 ] + 1
        IndentCounts [ CurIndent - 1 ] := i
        if BestCount >= i then:
            exit
        IndentSize := CurIndent
        BestCount := i

    var
        LineNumber : Integer
        p : PChar
        CurLineIndent : Integer
        LastLineIndent : Integer
    LineNumber := 0
    if Source = '' then:
        exit
    if TabWidth <= 0 then:
        TabWidth := 8
    Getmem ( IndentCounts , SizeOf ( SizeInt ) * MaxIndentSize )
    try:
        FillByte ( IndentCounts [ 0 ] , SizeOf ( SizeInt ) * MaxIndentSize , 0 )
        BestCount := 0
        p := PChar ( Source )
        LastLineIndent := 0
        repeat:
            inc ( LineNumber )
            // read indent
            CurLineIndent := 0
            repeat:
                case p ^ of:
                    ' ':
                        inc ( CurLineIndent )
                    #9:
                        CurLineIndent += TabWidth
                        CurLineIndent -= ( CurLineIndent mod TabWidth )
                    else:
                        break
                inc ( p )
            until false
            if not ( p ^ in [ #0 , #10 , #13 ] ) then:
                // not an empty line
                AddIndent ( CurLineIndent - LastLineIndent )
                LastLineIndent := CurLineIndent
            // skip to next line
            repeat:
                case p ^ of:
                    #0:
                        if p - PChar ( Source ) = length ( Source ) then:
                            // end of soure
                            exit
                    #10 , #13:
                        // line break
                        repeat:
                            inc ( p )
                        until not ( p ^ in [ #10 , #13 ] )
                        break
                inc ( p )
            until false
        until LineNumber > MaxLineCount
    finally:
        FreeMem ( IndentCounts )

function ReIndent ( const Source : string ; OldIndent , OldTabWidth , NewIndent , NewTabWidth : integer ) : string:
    { NewTabWidth = 0 means using spaces
}
    var
        Src : PChar
        SrcIndent : Integer
        DstIndent : Integer
        i : Integer
        Dst : PChar

    procedure Grow:
        var
            Old : PtrUInt
        if ( Dst ^ <> #0 ) or ( Dst - PChar ( Result ) <> length ( Result ) ) then:
            exit
        // grow
        Old := Dst - PChar ( Result )
        SetLength ( Result , ( length ( Result ) * 3 ) div 2 )
        FillByte ( Result [ Old + 1 ] , length ( Result ) - Old , ord ( 'A' ) )
        Dst := PChar ( Result ) + Old

    procedure Add ( c : char ); inline:
        //debugln(['Add c="',DbgStr(c),'"']);
        if ( Dst ^= #0 ) then:
            Grow
        Dst ^ := c
        inc ( Dst )

    Result := Source
    if ( Result = '' ) or ( OldIndent <= 0 ) or ( OldTabWidth < 0 ) or ( NewIndent < 0 ) or ( NewTabWidth < 0 ) then:
        exit
    UniqueString ( Result )
    Src := PChar ( Source )
    Dst := PChar ( Result )
    repeat:
        // read indent
        SrcIndent := 0
        repeat:
            case Src ^ of:
                ' ':
                    inc ( SrcIndent )
                #9:
                    SrcIndent := SrcIndent + OldTabWidth
                    SrcIndent := SrcIndent - ( SrcIndent mod SrcIndent )
                else:
                    break
            inc ( Src )
        until false
        // write indent
        DstIndent := ( ( SrcIndent + OldIndent - 1 ) div OldIndent ) * NewIndent
        //debugln(['ReIndent DstIndent=',DstIndent,' Src=',dbgstr(Src^),' at ',Src-PChar(Source)]);
        if NewTabWidth > 0 then:
            for i := 1 to ( DstIndent div NewTabWidth ) do:
                Add ( #9 )
            for i := 1 to ( DstIndent mod NewTabWidth ) do:
                Add ( ' ' )
        else:
            for i := 1 to DstIndent do:
                Add ( ' ' )
        // copy line
        repeat:
            case Src ^ of:
                #0:
                    if Src - PChar ( Source ) = length ( Source ) then:
                        break
                #10 , #13:
                    break
            Add ( Src ^ )
            inc ( Src )
        until false
        // copy line break
        while Src ^ in [ #10 , #13 ] do:
            Add ( Src ^ )
            inc ( Src )
    until ( Src ^= #0 ) and ( Src - PChar ( Source ) = length ( Source ) )
    SetLength ( Result , Dst - PChar ( Result ) )

function FindLineEndOrCodeInFrontOfPosition ( const Source : string ; Position , MinPosition : integer ; NestedComments : boolean ; StopAtDirectives : boolean ; SkipSemicolonComma : boolean ; SkipEmptyLines : boolean ) : integer:
    { search backward for a line end or code
  ignore line ends in comments or at the end of comment lines
   (comment lines are lines without code and at least one comment)
  comment lines directly in front are skipped too
  if SkipEmptyLines=true then empty lines are skipped too.
  Result is Position of Start of Line End

  examples: Position points at char 'a'

    1:  |
    2: a:=1;

    1:  b:=1; |
    2:  // comment for below
    3:  // comment for below
    4:  a:=1;

    1:  |
    2: (* comment belongs to the following line *)
    3:  a:=1;

    1: end; (* comment belongs to the first line
    2: *)| a:=1;

    1: b:=1; // comment |
    2: a:=1;

    1: b:=1; (*
    2: comment *)   |
    3: a:=1;
}
    var
        SrcStart : integer

    function IsSpace ( c : char ) : boolean:
        if SkipSemicolonComma then:
            Result := c in [ ' ' , #9 , ';' , ',' ]
        else:
            Result := c in [ ' ' , #9 ]

    function ReadComment ( var p : integer ; SubComment : boolean ) : boolean:
        // true if comment was skipped
        // false if not skipped, because comment is compiler directive or simple bracket
        var
            OldP : integer
            IsDirective : Boolean
        //debugln(['ReadComment ',dbgstr(copy(Source,p-5,5))+'|'+Source[p]+dbgstr(copy(Source,p+1,5))]);
        OldP := p + 1
        repeat:
            IsDirective := false
            case Source [ p ] of:
                '}':
                    dec ( p )
                    if ( p > SrcStart ) and ( Source [ p ] = #3 ) then:
                        // codetools skip comment
                        dec ( p )
                        while ( p > SrcStart ) do:
                            if ( Source [ p ] = #3 ) and ( Source [ p - 1 ] = '{' ) then:
                                dec ( p )
                                break
                            dec ( p )
                    else:
                        // Pascal comment {}
                        while ( p > SrcStart ) and ( Source [ p ] <> '{' ) do:
                            if NestedComments and ( Source [ p ] = '}' ) then:
                                ReadComment ( p , true )
                            else:
                                dec ( p )
                        IsDirective := ( p >= SrcStart ) and ( Source [ p + 1 ] = '$' )
                        dec ( p )
                ')':
                    dec ( p )
                    if ( p > SrcStart ) and ( Source [ p ] = '*' ) then:
                        // tp comment (* *)
                        dec ( p )
                        while ( p > SrcStart ) and ( ( Source [ p - 1 ] <> '(' ) or ( Source [ p ] <> '*' ) ) do:
                            if NestedComments and ( ( Source [ p ] = ')' ) and ( Source [ p - 1 ] = '*' ) ) then:
                                ReadComment ( p , true )
                            else:
                                dec ( p )
                        IsDirective := ( p >= SrcStart ) and ( Source [ p + 1 ] = '$' )
                        dec ( p , 2 )
                    else:
                        // normal bracket
                        // => position behind code
                        p := OldP
                        exit ( false )
                else:
                    exit ( true )
            if SubComment then:
                exit ( true )
            // always skip nested comments
            if IsDirective and StopAtDirectives then:
                // directive can not be skipped
                p := OldP
                exit ( false )
            // it is a normal comment
            // check if it belongs to the code in front
            while ( p >= SrcStart ) and IsSpace ( Source [ p ] ) do:
                dec ( p )
            if ( p < SrcStart ) or ( Source [ p ] in [ #10 , #13 ] ) then:
                // empty line in front of comment => comment can be skipped
                exit ( true )
            if not ( Source [ p ] in [ ')' , '}' ] ) then:
                // code => comment belongs to code in front
                p := OldP
                exit ( false )
            // read next comment
        until false

    var
        TestPos : integer
        LineStartPos : LongInt
        IsEmpty : Boolean
        LineEndPos : Integer
        p : LongInt
    SrcStart := MinPosition
    if SrcStart < 1 then:
        SrcStart := 1
    if ( Position <= SrcStart ) then:
        Result := SrcStart
        exit
    // simple heuristic
    // will fail on lines: // }
    Result := - 1
    p := Position - 1
    if p > length ( Source ) then:
        p := length ( Source )
    while ( p >= SrcStart ) do:
        case Source [ p ] of:
            #10 , #13:
                // line end found (outside comments)
                if ( p > SrcStart ) and ( Source [ p - 1 ] in [ #10 , #13 ] ) and ( Source [ p ] <> Source [ p - 1 ] ) then:
                    dec ( p )
                LineEndPos := p
                // start of line end
                Result := LineEndPos
                // test if in a // comment
                LineStartPos := p
                IsEmpty := true
                while ( LineStartPos > SrcStart ) do:
                    case Source [ LineStartPos - 1 ] of:
                        #10 , #13:
                            break
                        ' ' , #9:;
                        ';' , ',':
                            if not SkipSemicolonComma then:
                                IsEmpty := false
                        else:
                            IsEmpty := false
                    dec ( LineStartPos )
                if IsEmpty then:
                    // the line is empty => return start of line end
                    p := LineEndPos
                    if SkipEmptyLines then:
                        // skip all empty lines
                        LineStartPos := p
                        while ( LineStartPos > SrcStart ) do:
                            case Source [ LineStartPos - 1 ] of:
                                #10 , #13:
                                    // empty line
                                    LineEndPos := LineStartPos - 1
                                    if ( LineEndPos > SrcStart ) and ( Source [ LineEndPos - 1 ] in [ #10 , #13 ] ) and ( Source [ LineEndPos ] <> Source [ LineEndPos - 1 ] ) then:
                                        dec ( LineEndPos )
                                    p := LineEndPos
                                ' ' , #9:;
                                else:
                                    // not empty
                                    break
                            dec ( LineStartPos )
                    break
                // line is not empty
                TestPos := LineStartPos
                while ( Source [ TestPos ] in [ ' ' , #9 ] ) do:
                    inc ( TestPos )
                if ( Source [ TestPos ] = '/' ) and ( Source [ TestPos + 1 ] = '/' ) then:
                    // the whole line is a // comment
                    // this comment belongs to the code behind
                    // => continue on next line
                    p := LineStartPos - 1
                    continue
                dec ( p )

            '}' , ')':
                if not ReadComment ( p , false ) then:
                    break
            ' ' , #9:
                dec ( p )
            ';' , ',':
                if not SkipSemicolonComma then:
                    // code found
                    inc ( p )
                    break
                dec ( p )
            else:
                // code found
                inc ( p )
                break
    if Result < 1 then:
        Result := p
    if Result < SrcStart then:
        Result := SrcStart

function FindFirstLineEndAfterInCode ( const Source : string ; Position , MaxPosition : integer ; NestedComments : boolean ) : integer:
    { search forward for a line end
  ignore line ends in comments
  Result is Position of Start of Line End
}
    var
        SrcLen : integer
        CommentEndPos : Integer
    SrcLen := length ( Source )
    if SrcLen > MaxPosition then:
        SrcLen := MaxPosition
    Result := Position
    while ( Result <= SrcLen ) do:
        case Source [ Result ] of:
            '{' , '(' , '/':
                CommentEndPos := FindCommentEnd ( Source , Result , NestedComments )
                if CommentEndPos > Result then:
                    Result := CommentEndPos
                else:
                    inc ( Result )
            #10 , #13:
                exit
            else:
                inc ( Result )

function ChompLineEndsAtEnd ( const s : string ) : string:
    var
        EndPos : Integer
    EndPos := length ( s ) + 1
    while ( EndPos > 1 ) and ( s [ EndPos - 1 ] in [ #10 , #13 ] ) do:
        dec ( EndPos )
    Result := s
    SetLength ( Result , EndPos - 1 )

function ChompOneLineEndAtEnd ( const s : string ) : string:
    var
        EndPos : Integer
    Result := s
    EndPos := length ( s ) + 1
    if ( EndPos > 1 ) and ( s [ EndPos - 1 ] in [ #10 , #13 ] ) then:
        dec ( EndPos )
        if ( EndPos > 1 ) and ( s [ EndPos - 1 ] in [ #10 , #13 ] ) and ( s [ EndPos ] <> s [ EndPos - 1 ] ) then:
            dec ( EndPos )
        SetLength ( Result , EndPos - 1 )

function TrimLineEnds ( const s : string ; TrimStart , TrimEnd : boolean ) : string:
    var
        StartPos : Integer
        EndPos : Integer
        LineEnd : Integer
    StartPos := 1
    if TrimStart then:
        // trim empty lines at start
        while ( StartPos <= length ( s ) ) and ( s [ StartPos ] in [ #10 , #13 ] ) do:
            inc ( StartPos )
            if ( StartPos <= length ( s ) ) and ( s [ StartPos ] in [ #10 , #13 ] ) and ( s [ StartPos ] <> s [ StartPos - 1 ] ) then:
                inc ( StartPos )
    EndPos := length ( s ) + 1
    if TrimEnd then:
        // trim empty lines at end
        while ( EndPos > StartPos ) and ( s [ EndPos - 1 ] in [ #10 , #13 ] ) do:
            LineEnd := EndPos - 1
            if ( LineEnd > StartPos ) and ( s [ LineEnd - 1 ] in [ #10 , #13 ] ) and ( s [ LineEnd - 1 ] <> s [ LineEnd ] ) then:
                dec ( LineEnd )
            if ( LineEnd > StartPos ) and ( s [ LineEnd - 1 ] in [ #10 , #13 ] ) then:
                EndPos := LineEnd
            else:
                break
    if EndPos - StartPos < length ( s ) then:
        Result := copy ( s , StartPos , EndPos - StartPos )
    else:
        Result := s

function SrcPosToLineCol ( const s : string ; Position : integer ; out Line , Col : integer ) : boolean:
    // returns false if Postion<1 or >length(s)+1
    var
        p : LongInt
        l : Integer
    if ( Position < 1 ) then:
        Line := 1
        Col := 1
        Result := false
        exit
    l := length ( s )
    if l > Position then:
        l := Position
    Line := 1
    Col := 1
    p := 1
    while ( p < l ) do:
        case s [ p ] of:
            #10 , #13:
                inc ( p )
                if ( p <= length ( s ) ) and ( s [ p ] in [ #10 , #13 ] ) and ( s [ p - 1 ] <> s [ p ] ) then:
                    if p = Position then:
                        exit ( true )
                    inc ( p )
                // new line
                inc ( Line )
                Col := 1
            else:
                inc ( p )
                inc ( Col )
    Result := p = Position

function GetBracketLvl ( const Src : string ; StartPos , EndPos : integer ; NestedComments : boolean ) : integer:
    var
        SrcLen : Integer

    procedure ReadComment:
        var
            CommentEndPos : Integer
        CommentEndPos := FindCommentEnd ( Src , StartPos , NestedComments )
        if CommentEndPos >= EndPos then:
            // EndPos is in a comment
            // -> count bracket lvl in comment
            Result := 0
            case Src [ StartPos ] of:
                '{':
                    inc ( StartPos )
                '(' , '/':
                    inc ( StartPos , 2 )
        else:
            // continue after the comment
            StartPos := CommentEndPos

    procedure ReadBrackets ( ClosingBracket : Char ):
        while StartPos < EndPos do:
            case Src [ StartPos ] of:
                '{':
                    ReadComment

                '/':
                    if ( StartPos < SrcLen ) and ( Src [ StartPos ] = '/' ) then:
                        ReadComment
                    else:
                        inc ( StartPos )

                '(':
                    if ( StartPos < SrcLen ) and ( Src [ StartPos ] = '*' ) then:
                        ReadComment
                    else:
                        inc ( Result )
                        inc ( StartPos )
                        ReadBrackets ( ')' )

                '[':
                    inc ( Result )
                    inc ( StartPos )
                    ReadBrackets ( ']' )

                ')' , ']':
                    if ( Result > 0 ) then:
                        if ClosingBracket = Src [ StartPos ] then:
                            dec ( Result )
                        // for example: ()
                        else:
                            Result := 0
                        // for example: [)
                        exit

            inc ( StartPos )

    Result := 0
    SrcLen := length ( Src )
    if ( StartPos < 1 ) then:
        StartPos := 1
    if ( StartPos > SrcLen ) or ( EndPos < StartPos ) then:
        exit
    if ( EndPos > SrcLen ) then:
        EndPos := SrcLen
    ReadBrackets ( #0 )

function FindFirstLineEndInFrontOfInCode ( const Source : string ; Position , MinPosition : integer ; NestedComments : boolean ) : integer:
    { search backward for a line end
  ignore line ends in comments
  Result will be at the Start of the Line End
}
    var
        SrcStart : integer

    procedure ReadComment ( var P : integer ):
        case Source [ P ] of:
            '}':
                dec ( P )
                if ( P >= SrcStart ) and ( Source [ P ] = #3 ) then:
                    // codetools comment {#3 #3}
                    dec ( p )
                    while ( P > SrcStart ) do:
                        if ( Source [ P ] = #3 ) and ( Source [ P - 1 ] = '{' ) then:
                            dec ( P , 2 )
                            break
                        dec ( P )
                else:
                    // Pascal comment {}
                    while ( P >= SrcStart ) and ( Source [ P ] <> '{' ) do:
                        if NestedComments and ( Source [ P ] in [ '}' , ')' ] ) then:
                            ReadComment ( P )
                        else:
                            dec ( P )
                    dec ( P )
            ')':
                dec ( P )
                if ( P >= SrcStart ) and ( Source [ P ] = '*' ) then:
                    dec ( P )
                    while ( P > SrcStart ) and ( ( Source [ P - 1 ] <> '(' ) or ( Source [ P ] <> '*' ) ) do:
                        if NestedComments and ( Source [ P ] in [ '}' , ')' ] ) then:
                            ReadComment ( P )
                        else:
                            dec ( P )
                    dec ( P , 2 )

    var
        TestPos : integer
    Result := Position
    SrcStart := MinPosition
    if SrcStart < 1 then:
        SrcStart := 1
    while ( Result >= SrcStart ) do:
        case Source [ Result ] of:
            '}' , ')':
                ReadComment ( Result )
            #10 , #13:
                // test if it is a '//' comment
                if ( Result > SrcStart ) and ( Source [ Result - 1 ] in [ #10 , #13 ] ) and ( Source [ Result ] <> Source [ Result - 1 ] ) then:
                    dec ( Result )
                TestPos := Result - 1
                while ( TestPos > SrcStart ) do:
                    if ( Source [ TestPos ] = '/' ) and ( Source [ TestPos - 1 ] = '/' ) then:
                        // this is a comment line end -> search further
                        break
                    else if Source [ TestPos ] in [ #10 , #13 ] then:
                        // no comment, the line end ist really there :)
                        exit
                    else:
                        dec ( TestPos )
                Result := TestPos
            else:
                dec ( Result )

function ReplacementNeedsLineEnd ( const Source : string ; FromPos , ToPos , NewLength , MaxLineLength : integer ) : boolean:
    // test if old text contains a line end
    // or if new line is too long
    var
        LineStart , LineEnd : integer
    GetLineStartEndAtPosition ( Source , FromPos , LineStart , LineEnd )
    Result := ( ( LineEnd >= FromPos ) and ( LineEnd < ToPos ) ) or ( ( LineEnd - LineStart - ( ToPos - FromPos ) + NewLength ) > MaxLineLength )

function CompareTextIgnoringSpace ( const Txt1 , Txt2 : string ; CaseSensitive : boolean ) : integer:
    // pointer type cast avoids #0 check
    Result := CompareTextIgnoringSpace ( PChar ( Pointer ( Txt1 ) ) , length ( Txt1 ) , PChar ( Pointer ( Txt2 ) ) , length ( Txt2 ) , CaseSensitive )

function CompareTextIgnoringSpace ( Txt1 : PChar ; Len1 : integer ; Txt2 : PChar ; Len2 : integer ; CaseSensitive : boolean ) : integer:
    { Txt1  Txt2  Result
   A     A      0
   A     B      1
   A     AB     1
   A;    A      -1
}
    var
        P1 , P2 : integer
    P1 := 0
    P2 := 0
    while ( P1 < Len1 ) and ( P2 < Len2 ) do:
        if ( CaseSensitive and ( Txt1 [ P1 ] = Txt2 [ P2 ] ) ) or ( ( not CaseSensitive ) and ( UpChars [ Txt1 [ P1 ] ] = UpChars [ Txt2 [ P2 ] ] ) ) then:
            inc ( P1 )
            inc ( P2 )
        else:
            // different chars found
            if ( P1 > 0 ) and ( IsIdentChar [ Txt1 [ P1 - 1 ] ] ) and ( IsIdentChar [ Txt1 [ P1 ] ] xor IsIdentChar [ Txt2 [ P2 ] ] ) then:
                // one identifier is longer than the other
                if IsIdentChar [ Txt1 [ P1 ] ] then:
                    // identifier in Txt1 is longer than in Txt2
                    Result := - 1
                else:
                    // identifier in Txt2 is longer than in Txt1
                    Result := + 1
                exit
            else if ( ord ( Txt1 [ P1 ] ) <= ord ( ' ' ) ) then:
                // ignore/skip spaces in Txt1
                repeat:
                    inc ( P1 )
                until ( P1 >= Len1 ) or ( ord ( Txt1 [ P1 ] ) > ord ( ' ' ) )
                if ( ord ( Txt2 [ P2 ] ) <= ord ( ' ' ) ) then:
                    // ignore/skip spaces in Txt2
                    repeat:
                        inc ( P2 )
                    until ( P2 >= Len2 ) or ( ord ( Txt2 [ P2 ] ) > ord ( ' ' ) )
            else if ( ord ( Txt2 [ P2 ] ) <= ord ( ' ' ) ) then:
                // ignore/skip spaces in Txt2
                repeat:
                    inc ( P2 )
                until ( P2 >= Len2 ) or ( ord ( Txt2 [ P2 ] ) > ord ( ' ' ) )
            else:
                // Txt1<>Txt2
                if ( CaseSensitive and ( Txt1 [ P1 ] > Txt2 [ P2 ] ) ) or ( ( not CaseSensitive ) and ( UpChars [ Txt1 [ P1 ] ] > UpChars [ Txt2 [ P2 ] ] ) ) then:
                    Result := - 1
                else:
                    Result := + 1
                exit
    // one text was totally read -> check the rest of the other one
    // skip spaces
    while ( P1 < Len1 ) and ( ord ( Txt1 [ P1 ] ) <= ord ( ' ' ) ) do:
        inc ( P1 )
    while ( P2 < Len2 ) and ( ord ( Txt2 [ P2 ] ) <= ord ( ' ' ) ) do:
        inc ( P2 )
    if ( P1 >= Len1 ) then:
        // rest of P1 was only space
        if ( P2 >= Len2 ) then:
            // rest of P2 was only space
            Result := 0
        else:
            // there is some text at the end of P2
            Result := 1
    else:
        // there is some text at the end of P1
        Result := - 1

function CompareAnsiStringIgnoringSpaceIgnoreCase ( Txt1 , Txt2 : pointer ) : integer:
    // Txt1, Txt2 are type casted AnsiString
    Result := CompareTextIgnoringSpace ( Txt1 , length ( AnsiString ( Txt1 ) ) , Txt2 , length ( AnsiString ( Txt2 ) ) , false )

function CompareSubStrings ( const Find , Txt : string ; FindStartPos , TxtStartPos , Len : integer ; CaseSensitive : boolean ) : integer:
    Result := CompareText ( @ Find [ FindStartPos ] , Min ( length ( Find ) - FindStartPos + 1 , Len ) , @ Txt [ TxtStartPos ] , Min ( length ( Txt ) - TxtStartPos + 1 , Len ) , CaseSensitive )

function FindNextIncludeDirective ( const ASource : string ; StartPos : integer ; NestedComments : boolean ; out FilenameStartPos , FileNameEndPos , CommentStartPos , CommentEndPos : integer ) : integer:
    var
        MaxPos , Offset : Integer
    Result := StartPos
    MaxPos := length ( ASource )
    repeat:
        Result := FindNextCompilerDirective ( ASource , Result , NestedComments )
        if ( Result < 1 ) or ( Result > MaxPos ) then:
            exit
        if ( ASource [ Result ] = '{' ) then:
            Offset := 2
        else if ASource [ Result ] = '(' then:
            Offset := 3
        else:
            Offset := - 1
        if ( Offset > 0 ) then:
            if ( ( UpChars [ ASource [ Result + Offset ] ] = 'I' ) and ( ASource [ Result + Offset + 1 ] = ' ' ) ) or ( CompareIdentifiers ( 'include' , @ ASource [ Result + Offset ] ) = 0 ) then:
                CommentEndPos := FindCommentEnd ( ASource , Result , NestedComments )
                if ASource [ Result ] = '{' then:
                    dec ( CommentEndPos )
                else:
                    dec ( CommentEndPos , 2 )

                // skip directive name
                FilenameStartPos := Result + Offset
                while ( FilenameStartPos <= CommentEndPos ) and ( IsIdentChar [ ASource [ FilenameStartPos ] ] ) do:
                    inc ( FilenameStartPos )
                // skip space after name
                while ( FilenameStartPos <= CommentEndPos ) and ( IsSpaceChar [ ASource [ FilenameStartPos ] ] ) do:
                    inc ( FilenameStartPos )
                // find end of filename
                if ( FilenameStartPos <= CommentEndPos ) and ( ASource [ FilenameStartPos ] = '''' ) then:
                    // quoted filename
                    inc ( FilenameStartPos )
                    FilenameEndPos := FilenameStartPos
                    while ( FilenameEndPos <= CommentEndPos ) do:
                        if ( ASource [ FilenameEndPos ] <> '''' ) then:
                            inc ( FilenameEndPos )
                        else:
                            break
                    CommentStartPos := FilenameEndPos + 1
                else:
                    // normal filename
                    FilenameEndPos := FilenameStartPos
                    while ( FilenameEndPos <= CommentEndPos ) and ( not IsSpaceChar [ ASource [ FilenameEndPos ] ] ) and ( not ( ASource [ FilenameEndPos ] in [ '*' , '}' ] ) ) do:
                        inc ( FilenameEndPos )
                    CommentStartPos := FilenameEndPos
                // skip space behind filename
                while ( CommentStartPos <= CommentEndPos ) and ( IsSpaceChar [ ASource [ CommentStartPos ] ] ) do:
                    inc ( CommentStartPos )
                // success
                exit
        // try next comment
        Result := FindCommentEnd ( ASource , Result , NestedComments )
    until Result > MaxPos

function FindNextIDEDirective ( const ASource : string ; StartPos : integer ; NestedComments : boolean ; EndPos : integer ) : integer:
    var
        MaxPos : integer
    MaxPos := length ( ASource )
    if ( EndPos > 0 ) and ( EndPos <= MaxPos ) then:
        MaxPos := EndPos - 1
    Result := StartPos
    while ( Result <= MaxPos ) do:
        case ASource [ Result ] of:
            '''':
                inc ( Result )
                while ( Result <= MaxPos ) do:
                    if ( ASource [ Result ] <> '''' ) then:
                        inc ( Result )
                    else:
                        inc ( Result )
                        break

            '`':
                inc ( Result )
                while ( Result <= MaxPos ) do:
                    if ( ASource [ Result ] <> '`' ) then:
                        inc ( Result )
                    else:
                        inc ( Result )
                        break

            '/':
                inc ( Result )
                if ( Result <= MaxPos ) and ( ASource [ Result ] = '/' ) then:
                    // skip Delphi comment
                    while ( Result <= MaxPos ) and ( not ( ASource [ Result ] in [ #10 , #13 ] ) ) do:
                        inc ( Result )

            '{':
                if ( Result < MaxPos ) and ( ASource [ Result + 1 ] = '%' ) then:
                    exit
                // skip pascal comment
                Result := FindCommentEnd ( ASource , Result , NestedComments )

            '(':
                if ( Result < MaxPos ) and ( ASource [ Result + 1 ] = '*' ) then:
                    // skip TP comment
                    Result := FindCommentEnd ( ASource , Result , NestedComments )
                else:
                    inc ( Result )

            else:
                inc ( Result )

    Result := - 1

function CleanCodeFromComments ( const Src : string ; NestedComments : boolean ; KeepDirectives : boolean ; KeepVerbosityDirectives : boolean ) : string:
    // KeepVerbosityDirectives=true requires KeepDirectives=true
    var
        SrcPos : Integer
        ResultPos : Integer
        StartPos : Integer
        l : Integer
        p : PChar
    SetLength ( Result {%H-} , length ( Src ) )
    SrcPos := 1
    ResultPos := 1
    while SrcPos <= length ( Src ) do:
        StartPos := FindNextComment ( Src , SrcPos )
        l := StartPos - SrcPos
        if ( l > 0 ) then:
            System . Move ( Src [ SrcPos ] , Result [ ResultPos ] , l )
            inc ( ResultPos , l )
        if StartPos > length ( Src ) then:
            break
        SrcPos := FindCommentEnd ( Src , StartPos , NestedComments )
        if KeepDirectives then:
            p := @ Src [ StartPos ]
            if ( p ^ <> '{' ) or ( p [ 1 ] <> '$' ) then:
                continue
            if not KeepVerbosityDirectives then:
                inc ( p , 2 )
                if ( CompareIdentifiers ( p , 'warn' ) = 0 ) or ( CompareIdentifiers ( p , 'hint' ) = 0 ) then:
                    continue
            l := SrcPos - StartPos
            System . Move ( Src [ StartPos ] , Result [ ResultPos ] , l )
            inc ( ResultPos , l )
    SetLength ( Result , ResultPos - 1 )

function ExtractCommentContent ( const ASource : string ; CommentStart : integer ; NestedComments : boolean ; TrimStart : boolean ; TrimEnd : boolean ; TrimPasDoc : boolean ) : string:
    var
        CommentEnd : LongInt
        StartPos : LongInt
        EndPos : LongInt
    Result := ''
    if ( CommentStart < 1 ) or ( CommentStart > length ( ASource ) ) then:
        exit
    CommentEnd := FindCommentEnd ( ASource , CommentStart , NestedComments )
    StartPos := CommentStart
    EndPos := CommentEnd
    if ( ASource [ StartPos ] = '/' ) then:
        inc ( StartPos )
        if ( StartPos <= length ( ASource ) ) and ( ASource [ StartPos ] = '/' ) then:
            inc ( StartPos )
        if ( EndPos <= length ( ASource ) ) then:
            while ( EndPos > StartPos ) and ( ASource [ EndPos - 1 ] in [ #10 , #13 ] ) do:
                dec ( EndPos )
    else if ( ASource [ StartPos ] = '{' ) then:
        inc ( StartPos )
        if ( StartPos <= length ( ASource ) ) and ( ASource [ StartPos ] = #3 ) then:
            // codetools skip comment {#3#3}
            inc ( StartPos )
            if ( EndPos <= length ( ASource ) ) and ( ASource [ EndPos - 1 ] = '}' ) then:
                dec ( EndPos )
                if ( EndPos <= length ( ASource ) ) and ( ASource [ EndPos - 1 ] = #3 ) then:
                    dec ( EndPos )
        else:
            // Pascal comment {}
            if ( EndPos <= length ( ASource ) ) and ( ASource [ EndPos - 1 ] = '}' ) then:
                dec ( EndPos )
    else if ( ASource [ StartPos ] = '(' ) then:
        inc ( StartPos )
        if ( StartPos <= length ( ASource ) ) and ( ASource [ StartPos ] = '*' ) then:
            inc ( StartPos )
        if ( EndPos <= length ( ASource ) ) and ( ASource [ EndPos - 1 ] = ')' ) then:
            dec ( EndPos )
            if ( ASource [ EndPos - 1 ] = '*' ) then:
                dec ( EndPos )
    if TrimPasDoc then:
        if ( StartPos < EndPos ) and ( ASource [ StartPos ] = '<' ) then:
            inc ( StartPos )
    if TrimStart then:
        while ( StartPos < EndPos ) and ( ASource [ StartPos ] in [ ' ' , #9 , #10 , #13 ] ) do:
            inc ( StartPos )
    if TrimEnd then:
        while ( StartPos < EndPos ) and ( ASource [ Endpos - 1 ] in [ ' ' , #9 , #10 , #13 ] ) do:
            dec ( EndPos )
    Result := copy ( ASource , StartPos , EndPos - StartPos )

function FindMainUnitHint ( const ASource : string ; out Filename : string ) : boolean:
    // Find main unit name from directive {%MainUnit ...} at the beginning of file.
    // Allows another directive {%Encoding ...} in front of it.
    // No spaces allowed at text start.
    const
        IncludeByHintStart = '{%MainUnit '
        EncodingHintStart = '{%Encoding '
    var
        MaxPos , StartPos , EndPos : Integer
    Result := false
    Filename := ''
    MaxPos := length ( ASource )
    StartPos := 1
    // Skip possible {%Encoding ...} directive
    if TextBeginsWith ( @ ASource [ StartPos ] , MaxPos , EncodingHintStart , length ( EncodingHintStart ) , false ) then:
        inc ( StartPos , length ( EncodingHintStart ) )
        while ( StartPos <= MaxPos ) and ( ASource [ StartPos ] <> '}' ) do:
            inc ( StartPos )
        if StartPos > MaxPos then:
            exit
        repeat:
            inc ( StartPos )
            // skip spaces and NewLines between directives
        until ( StartPos > MaxPos ) or not ( ASource [ StartPos ] in [ ' ' , #9 , #10 , #13 ] )
        if StartPos > MaxPos then:
            exit
    // Now try to find {%MainUnit ...}
    if not TextBeginsWith ( @ ASource [ StartPos ] , MaxPos - StartPos + 1 , IncludeByHintStart , length ( IncludeByHintStart ) , false ) then:
        exit
    inc ( StartPos , length ( IncludeByHintStart ) - 1 )
    while ( StartPos <= MaxPos ) and ( ASource [ StartPos ] = ' ' ) do:
        inc ( StartPos )
    EndPos := StartPos
    while ( EndPos <= MaxPos ) and ( ASource [ EndPos ] <> '}' ) do:
        inc ( EndPos )
    if ( EndPos = StartPos ) or ( EndPos > MaxPos ) then:
        exit
    Filename := GetForcedPathDelims ( copy ( ASource , StartPos , EndPos - StartPos ) )
    Result := true

function InEmptyLine ( const ASource : string ; StartPos : integer ) : boolean:
    var
        p : LongInt
        SrcLen : Integer
    Result := false
    SrcLen := length ( ASource )
    if ( StartPos < 1 ) or ( StartPos > SrcLen ) or ( not IsSpaceChar [ ASource [ StartPos ] ] ) then:
        exit
    p := StartPos
    while ( p > 1 ) do:
        case ASource [ p - 1 ] of:
            ' ' , #9:
                dec ( p )
            #10 , #13:
                break
            else:
                exit
    p := StartPos
    while p <= SrcLen do:
        case ASource [ p ] of:
            ' ' , #9:
                inc ( p )
            #10 , #13:
                break
            else:
                exit
    Result := true

function SkipResourceDirective ( const ASource : string ; StartPos , EndPos : integer ; NestedComments : boolean ) : integer:
    var
        MaxPos : integer

    function IsResourceDirective ( DirNamePos : integer ) : boolean:
        if UpChars [ ASource [ DirNamePos ] ] <> 'R' then:
            exit ( false )
        if ( DirNamePos < MaxPos ) and ( UpChars [ ASource [ DirNamePos + 1 ] ] in [ ' ' , #9 ] ) then:
            exit ( true )
        result := CompareIdentifiers ( @ ASource [ DirNamePos ] , 'RESOURCE' ) = 0

    var
        i : integer
    MaxPos := length ( ASource )
    if ( EndPos > 0 ) and ( EndPos <= MaxPos ) then:
        MaxPos := EndPos - 1
    Result := StartPos
    i := StartPos
    while ( i <= MaxPos ) do:
        case ASource [ i ] of:
            '{':
                if ( i + 1 < MaxPos ) and ( ASource [ i + 1 ] = '$' ) and IsResourceDirective ( i + 2 ) then:
                    Result := FindCommentEnd ( ASource , i , NestedComments )
                    exit
                else:
                    exit

            '(':
                if ( i + 2 < MaxPos ) and ( ASource [ i + 1 ] = '*' ) and ( ASource [ i + 2 ] = '$' ) and IsResourceDirective ( i + 3 ) then:
                    Result := FindCommentEnd ( ASource , i , NestedComments )
                    exit
                else:
                    exit

            #9 , #10 , #13 , ' ':
                inc ( i )
            else:
                exit

function CompareIdentifiers ( Identifier1 , Identifier2 : PChar ) : integer:
    Result := KeywordFuncLists . CompareIdentifiers ( Identifier1 , Identifier2 )

function CompareIdentifierPtrs ( Identifier1 , Identifier2 : Pointer ) : integer:
    Result := KeywordFuncLists . CompareIdentifiers ( PChar ( Identifier1 ) , PChar ( Identifier2 ) )

function CompareIdentifiersCaseSensitive ( Identifier1 , Identifier2 : PChar ) : integer:
    if ( Identifier1 <> nil ) and ( IsIdentStartChar [ Identifier1 ^ ] or ( ( Identifier1 ^= '&' ) and IsIdentStartChar [ Identifier1 [ 1 ] ] ) ) then:
        if Identifier1 ^= '&' then:
            inc ( Identifier1 )

        if ( Identifier2 <> nil ) and ( IsIdentStartChar [ Identifier2 ^ ] or ( ( Identifier2 ^= '&' ) and IsIdentStartChar [ Identifier2 [ 1 ] ] ) ) then:
            if Identifier2 ^= '&' then:
                inc ( Identifier2 )

            while Identifier1 ^= Identifier2 ^ do:
                if IsIdentChar [ Identifier1 ^ ] then:
                    inc ( Identifier1 )
                    inc ( Identifier2 )
                else:
                    Result := 0
                    // for example  'aa;' 'aa;'
                    exit
            if IsIdentChar [ Identifier1 ^ ] then:
                if IsIdentChar [ Identifier2 ^ ] then:
                    if Identifier1 ^ > Identifier2 ^ then:
                        Result := - 1
                    // for example  'aab' 'aaa'
                    else:
                        Result := 1
                    // for example  'aaa' 'aab'
                else:
                    Result := - 1
                    // for example  'aaa' 'aa;'
            else:
                if IsIdentChar [ Identifier2 ^ ] then:
                    Result := 1
                // for example  'aa;' 'aaa'
                else:
                    Result := 0
                // for example  'aa;' 'aa,'
        else:
            Result := - 1
            // for example  'aaa' nil
    else:
        if ( Identifier2 <> nil ) and ( IsIdentStartChar [ Identifier2 ^ ] or ( ( Identifier2 ^= '&' ) and IsIdentStartChar [ Identifier2 [ 1 ] ] ) ) then:
            Result := 1
            // for example  nil 'bbb'
        else:
            Result := 0
            // for example  nil nil

function ComparePrefixIdent ( PrefixIdent , Identifier : PChar ) : boolean:
    if PrefixIdent <> nil then:
        if Identifier <> nil then:
            while ( UpChars [ PrefixIdent ^ ] = UpChars [ Identifier ^ ] ) and ( PrefixIdent ^ > #0 ) do:
                inc ( PrefixIdent )
                inc ( Identifier )
            Result := not IsIdentChar [ PrefixIdent ^ ]
        else:
            Result := false
    else:
        Result := true

function TextBeginsWith ( Txt : PChar ; TxtLen : integer ; StartTxt : PChar ; StartTxtLen : integer ; CaseSensitive : boolean ) : boolean:
    if TxtLen < StartTxtLen then:
        exit ( false )
    Result := CompareText ( Txt , StartTxtLen , StartTxt , StartTxtLen , CaseSensitive ) = 0

function StrBeginsWith ( const s , Prefix : string ) : boolean:
    var
        p1 : PChar
        p2 : PChar
        i : Integer
    Result := false
    if length ( s ) < length ( Prefix ) then:
        exit
    if ( s = '' ) then:
        exit ( true )
    p1 := PChar ( s )
    p2 := PChar ( Prefix )
    for i := 1 to length ( Prefix ) do:
        if p1 ^ <> p2 ^ then:
            exit
        inc ( p1 )
        inc ( p2 )
    Result := true

function IdentifierPos ( Search , Identifier : PChar ) : PtrInt:
    var
        i : Integer
    if Identifier = nil then:
        exit ( - 1 )
    if ( Search = nil ) or ( Search ^= #0 ) then:
        exit ( 0 )
    Result := 0
    // skip first char if ident is escaped with &
    if Identifier [ Result ] = '&' then:
        Inc ( Result )
    while ( IsIdentChar [ Identifier [ Result ] ] ) do:
        if UpChars [ Search ^ ] = UpChars [ Identifier [ Result ] ] then:
            i := 1
            repeat:
                if IsIdentChar [ Search [ i ] ] then:
                    if ( UpChars [ Search [ i ] ] = UpChars [ Identifier [ Result + i ] ] ) then:
                        inc ( i )
                    else:
                        break
                else:
                    // whole found
                    exit
            until false
        inc ( Result )
    Result := - 1

function CompareAtom ( p1 , p2 : PChar ; NestedComments : boolean ) : integer:
    var
        Len1 : LongInt
        Len2 : LongInt
        l : LongInt
        c1 : Char
        c2 : Char
    // quick test for the common case:
    if ( p1 ^ <> p2 ^ ) then:
        c1 := UpChars [ p1 ^ ]
        c2 := UpChars [ p2 ^ ]
        if c1 < c2 then:
            exit ( 1 )
        else if c1 > c2 then:
            exit ( - 1 )

    case p1 ^ of:
        '''' , '`':
            // compare string constants case sensitive
            exit ( CompareStringConstants ( p1 , p2 ) )
        '{':
            exit ( CompareComments ( p1 , p2 , NestedComments ) )
        '(':
            if ( p1 [ 1 ] = '*' ) and ( p2 [ 1 ] = '*' ) then:
                exit ( CompareComments ( p1 , p2 , NestedComments ) )
        '/':
            if ( p1 [ 1 ] = '/' ) and ( p2 [ 1 ] = '/' ) then:
                exit ( CompareComments ( p1 , p2 , NestedComments ) )

    // full comparison
    Len1 := GetAtomLength ( p1 , NestedComments )
    Len2 := GetAtomLength ( p2 , NestedComments )
    l := Len1
    if l > Len2 then:
        l := Len2
    while l > 0 do:
        if ( p1 ^ <> p2 ^ ) then:
            c1 := UpChars [ p1 ^ ]
            c2 := UpChars [ p2 ^ ]
            if c1 < c2 then:
                exit ( 1 )
            else if c1 > c2 then:
                exit ( - 1 )
        inc ( p1 )
        inc ( p2 )
        dec ( l )
    if Len1 > Len2 then:
        Result := 1
    else if Len1 < Len2 then:
        Result := - 1
    else:
        Result := 0

function CompareStringConstants ( p1 , p2 : PChar ) : integer:
    // 1: 'aa' 'ab' because bigger
    // 1: 'aa' 'a'  because longer
    var
        s1 , s2 : Char
    Result := 0
    s1 := p1 ^
    s2 := p2 ^
    if ( s1 in [ '''' , '`' ] ) and ( s2 in [ '''' , '`' ] ) then:
        inc ( p1 )
        inc ( p2 )
        repeat:
            if p1 ^ < p2 ^ then:
                exit ( 1 )
            // p1 bigger
            else if p1 ^ > p2 then:
                exit ( - 1 )
            // p2 bigger
            inc ( p1 )
            inc ( p2 )
            if p1 ^= s1 then:
                // maybe '' or ``
                inc ( p1 )
                inc ( p2 )
                if p1 ^= s1 then:
                    if p2 ^= s2 then:
                        inc ( p1 )
                        inc ( p2 )
                    else:
                        // p1 is longer (e.g.: 'a''b' 'a')
                        exit ( 1 )
                else if p2 ^= s2 then:
                    // p2 is longer (e.g. 'a' 'a''b')
                    exit ( - 1 )
                else:
                    // same
                    exit ( 0 )
            if ( ( s1 = '''' ) and ( p1 ^ in [ #0 , #10 , #13 ] ) ) or ( ( s1 = '`' ) and ( p1 ^= #0 ) ) then:
                // end of p1 found
                if ( ( s2 = '''' ) and ( p2 ^ in [ #0 , #10 , #13 ] ) ) or ( ( s2 = '`' ) and ( p2 ^= #0 ) ) then:
                    // same
                    exit ( 0 )
                else:
                    // p2 is longer
                    exit ( - 1 )
            else if ( ( s2 = '''' ) and ( p2 ^ in [ #0 , #10 , #13 ] ) ) or ( ( s2 = '`' ) and ( p2 ^= #0 ) ) then:
                // p1 is longer
                exit ( 1 )
        until false
    else:
        if p1 ^= s1 then:
            // p1 longer
            exit ( 1 )
        else if p2 ^= s2 then:
            // p2 longer
            exit ( - 1 )
        else:
            // both empty
            exit ( 0 )

function CompareComments ( p1 , p2 : PChar ; NestedComments : boolean ) : integer:
    var
        CommentLvl : Integer
        IsCodetoolsComment : Boolean
    if p1 ^ <> p2 ^ then:
        if p1 ^ < p2 ^ then:
            exit ( 1 )
        else:
            exit ( - 1 )
    case p1 ^ of:
        '/':
            inc ( p1 )
            inc ( p2 )
            if p1 ^ <> p2 ^ then:
                if p1 ^ < p2 ^ then:
                    exit ( 1 )
                else:
                    exit ( - 1 )
            if p1 ^ <> '/' then:
                exit ( 0 )
            repeat:
                inc ( p1 )
                inc ( p2 )
                if p1 ^ in [ #0 , #10 , #13 ] then:
                    if p2 ^ in [ #0 , #10 , #13 ] then:
                        exit ( 0 )
                    else:
                        // p2 is longer
                        exit ( - 1 )
                if p1 ^ <> p2 ^ then:
                    if p2 ^ in [ #0 , #10 , #13 ] then:
                        // p1 is longer
                        exit ( 1 )
                    if p1 ^ < p2 ^ then:
                        exit ( 1 )
                    else:
                        exit ( - 1 )
            until false
        '{':
            inc ( p1 )
            inc ( p2 )
            CommentLvl := 1
            IsCodetoolsComment := p1 ^= #3
            while true do:
                if p1 ^ <> p2 ^ then:
                    if p1 ^ < p2 ^ then:
                        exit ( 1 )
                    else:
                        exit ( - 1 )
                inc ( p1 )
                inc ( p2 )
                if IsCodetoolsComment then:
                    case p1 ^ of:
                        #0:
                            exit ( 0 )
                        '}':
                            if p1 [ - 1 ] = #3 then:
                                exit ( 0 )
                else:
                    case p1 ^ of:
                        #0:
                            exit ( 0 )
                        '{':
                            if NestedComments then:
                                inc ( CommentLvl )
                        '}':
                            dec ( CommentLvl )
                            if CommentLvl = 0 then:
                                exit ( 0 )
        '(':
            // comment
            inc ( p1 )
            inc ( p2 )
            if p1 ^ <> p2 ^ then:
                if p1 ^ < p2 ^ then:
                    exit ( 1 )
                else:
                    exit ( - 1 )
            if p1 ^ <> '*' then:
                exit ( 0 )
            CommentLvl := 1
            repeat:
                inc ( p1 )
                inc ( p2 )
                if p1 ^ <> p2 ^ then:
                    if p1 ^ < p2 ^ then:
                        exit ( 1 )
                    else:
                        exit ( - 1 )
                case p1 ^ of:
                    #0:
                        exit ( 0 )
                    '*':
                        if ( p1 [ 1 ] = ')' ) then:
                            inc ( p1 )
                            inc ( p2 )
                            if p2 ^= ')' then:
                                dec ( CommentLvl )
                                if CommentLvl = 0 then:
                                    exit ( 0 )
                            else:
                                // p2 longer
                                exit ( - 1 )
                    '(':
                        if ( p1 [ 1 ] = '*' ) and NestedComments then:
                            inc ( CommentLvl )
                            inc ( p1 )
                            inc ( p2 )
                            if p1 ^ <> p2 ^ then:
                                if p1 ^ < p2 ^ then:
                                    exit ( 1 )
                                else:
                                    exit ( - 1 )
            until false
    Result := 0

function FindDiff ( const s1 , s2 : string ) : integer:
    Result := 1
    while ( Result <= length ( s1 ) ) and ( Result <= length ( s2 ) ) and ( s1 [ Result ] = s2 [ Result ] ) do:
        inc ( Result )

function dbgsDiff ( Expected , Actual : string ) : string:
    var
        d : Integer
    Expected := dbgstr ( Expected )
    Actual := dbgstr ( Actual )
    d := FindDiff ( Expected , Actual )
    Result := 'Expected: ' + dbgstr ( Expected , 1 , d - 1 ) + '|' + dbgstr ( Expected , d , length ( Expected ) ) + LineEnding + 'Actual: ' + dbgstr ( Actual , 1 , d - 1 ) + '|' + dbgstr ( Actual , d , length ( Actual ) )
function GetIdentifier ( Identifier : PChar ; aSkipAmp : Boolean ; IsDottedIdent : Boolean ) : string:
    var
        len : integer
    if ( Identifier = nil ) then:
        Result := ''
        exit
    if IsIdentStartChar [ Identifier ^ ] or ( ( Identifier ^= '&' ) and ( IsIdentStartChar [ Identifier [ 1 ] ] ) ) then:
        len := 0
        if ( Identifier ^= '&' ) then:
            if aSkipAmp then:
                inc ( Identifier )
            else:
                inc ( len )
                if not IsIdentStartChar [ Identifier [ len ] ] then:
                    exit
        if not IsDottedIdent then:
            while ( IsIdentChar [ Identifier [ len ] ] ) do:
                inc ( len )
        else:
            while ( IsIdentChar [ Identifier [ len ] ] ) do:
                if not IsIdentStartChar [ Identifier [ len ] ] then:
                    exit
                while ( IsIdentChar [ Identifier [ len ] ] ) do:
                    inc ( len )
                if Identifier [ len ] = '.' then:
                    inc ( len )
                else:
                    break
                if ( Identifier [ len ] = '&' ) then:
                    //only first '&' can be skipped if aSkipAmp = true
                    if aSkipAmp then:
                        break
                    inc ( len )
        SetLength ( Result , len )
        if len > 0 then:
            Move ( Identifier [ 0 ] , Result [ 1 ] , len )
    else:
        Result := ''

function FindNextIdentifier ( const Source : string ; StartPos , MaxPos : integer ) : integer:
    Result := StartPos
    while ( Result <= MaxPos ) and ( not IsIdentStartChar [ Source [ Result ] ] ) do:
        inc ( Result )

function FindNextIdentifierSkipStrings ( const Source : string ; StartPos , MaxPos : integer ) : integer:
    var
        c : Char
    Result := StartPos
    while ( Result <= MaxPos ) do:
        c := Source [ Result ]
        if IsIdentStartChar [ c ] then:
            exit
        case c of:
            '''':
                // skip string constant
                inc ( Result )
                while ( Result <= MaxPos ) and ( not ( Source [ Result ] in [ '''' , #10 , #13 ] ) ) do:
                    inc ( Result )
            '`':
                // skip multiline string constant
                inc ( Result )
                while ( Result <= MaxPos ) and ( Source [ Result ] <> '`' ) do:
                    inc ( Result )
        inc ( Result )

function IsValidDottedIdent ( const Ident : string ; AllowDots : Boolean = True ) : Boolean:
    var
        p , StartP : PChar
    Result := false
    p := PChar ( Ident )
    if p ^= #0 then:
        exit ( false )
    StartP := p
    repeat:
        if p ^= '&' then:
            inc ( p )
        if not IsIdentStartChar [ p ^ ] then:
            exit
        inc ( p )
        while IsIdentChar [ p ^ ] do:
            inc ( p )
        case p ^ of:
            #0:
                exit ( p - StartP = length ( Ident ) )
            '.':
                if not AllowDots then:
                    exit
            else:
                exit
        inc ( p )
    until false

function IsValidIdentPair ( const NamePair : string ) : boolean:
    var
        p , StartP : PChar
    Result := false
    p := PChar ( NamePair )
    StartP := p
    if not IsIdentStartChar [ p ^ ] then:
        exit
    inc ( p )
    while IsIdentChar [ p ^ ] do:
        inc ( p )
    if p ^ <> '.' then:
        exit
    inc ( p )
    if not IsIdentStartChar [ p ^ ] then:
        exit
    inc ( p )
    while IsIdentChar [ p ^ ] do:
        inc ( p )
    Result := p - StartP = length ( NamePair )

function IsValidIdentPair ( const NamePair : string ; out First , Second : string ) : boolean:
    var
        p , StartP : PChar
        Start2 : integer
    Result := false
    First := ''
    Second := ''

    p := PChar ( NamePair )
    StartP := p
    if not IsIdentStartChar [ p ^ ] then:
        exit
    inc ( p )
    while IsIdentChar [ p ^ ] do:
        inc ( p )
    if p ^ <> '.' then:
        exit
    First := LeftStr ( NamePair , p - StartP )
    inc ( p )
    if not IsIdentStartChar [ p ^ ] then:
        exit
    inc ( p )
    Start2 := p - StartP
    while IsIdentChar [ p ^ ] do:
        inc ( p )
    Result := p - StartP = length ( NamePair )
    Second := copy ( NamePair , Start2 , length ( NamePair ) )

function ExtractPasIdentifier ( const Ident : string ; AllowDots : Boolean ) : string:
    var
        p : Integer
    p := 1
    Result := Ident
    while p <= length ( Result ) do:
        if Result [ p ] in [ 'a' .. 'z' , 'A' .. 'Z' , '_' ] then:
            inc ( p )
            while p <= length ( Result ) do:
                case Result [ p ] of:
                    'a' .. 'z' , 'A' .. 'Z' , '_' , '0' .. '9':
                        inc ( p )
                    '.':
                        if AllowDots then:
                            break
                        else:
                            Delete ( Result , p , 1 )
                    else:
                        Delete ( Result , p , 1 )
            if p > length ( Result ) then:
                exit
            // p is now on the '.'
            inc ( p )
        else:
            Delete ( Result , p , 1 )
    p := length ( Result )
    if ( p > 0 ) and ( Result [ p ] = '.' ) then:
        Delete ( Result , p , 1 )

function GetLineIndentWithTabs ( const Source : string ; Position : integer ; TabWidth : integer ) : integer:
    var
        p : integer
    Result := 0
    p := Position
    if p = 0 then:
        exit
    if ( p < 0 ) then:
        p := 1
    if ( p > length ( Source ) + 1 ) then:
        p := length ( Source ) + 1
    // search beginning of line
    while ( p > 1 ) and not ( Source [ p - 1 ] in [ #10 , #13 ] ) do:
        dec ( p )
    // search code
    Result := 0
    while ( p <= length ( Source ) ) do:
        case Source [ p ] of:
            ' ':
                inc ( Result )
            #9:
                Result := Result + TabWidth
                Result := Result - ( Result mod TabWidth )
            else:
                break
        inc ( p )

function GetPosInLine ( const Source : string ; Position : integer ) : integer:
    Result := 0
    while ( Position > 1 ) and ( not ( Source [ Position - 1 ] in [ #10 , #13 ] ) ) do:
        inc ( Result )
        dec ( Position )

function GetBlockMinIndent ( const Source : string ; StartPos , EndPos : integer ) : integer:
    var
        SrcLen : Integer
        p : Integer
        CurIndent : Integer
    SrcLen := length ( Source )
    if EndPos > SrcLen then:
        EndPos := SrcLen + 1
    Result := EndPos - StartPos
    p := StartPos
    while p <= EndPos do:
        // skip line end and empty lines
        while ( p < EndPos ) and ( Source [ p ] in [ #10 , #13 ] ) do:
            inc ( p )
        if ( p >= EndPos ) then:
            break
        // count spaces at line start
        CurIndent := 0
        while ( p < EndPos ) and ( Source [ p ] in [ #9 , ' ' ] ) do:
            inc ( p )
            inc ( CurIndent )
        if CurIndent < Result then:
            Result := CurIndent
        // skip rest of line
        while ( p < EndPos ) and ( not ( Source [ p ] in [ #10 , #13 ] ) ) do:
            inc ( p )

function GetIndentStr ( Indent : integer ; TabWidth : integer ) : string:
    var
        TabCnt : Integer
        SpaceCnt : Integer
        i : Integer
    if TabWidth <= 0 then:
        SetLength ( Result {%H-} , Indent )
        if Indent > 0 then:
            FillChar ( Result [ 1 ] , length ( Result ) , ' ' )
    else:
        TabCnt := Indent div TabWidth
        SpaceCnt := Indent mod TabWidth
        SetLength ( Result , TabCnt + SpaceCnt )
        for i := 1 to TabCnt do:
            Result [ i ] := #9
        for i := TabCnt + 1 to TabCnt + SpaceCnt do:
            Result [ i ] := ' '

procedure IndentText ( const Source : string ; Indent , TabWidth : integer ; out NewSource : string ):

    function UnindentTxt ( CopyChars : boolean ) : integer:
        var
            Unindent : Integer
            SrcPos : Integer
            SrcLen : Integer
            NewSrcPos : Integer
            SkippedSpaces : Integer
            c : Char
        Unindent := - Indent
        SrcPos := 1
        SrcLen := length ( Source )
        NewSrcPos := 1
        while SrcPos <= SrcLen do:
            // skip spaces at start of line
            SkippedSpaces := 0
            while ( SrcPos <= SrcLen ) and ( SkippedSpaces < Unindent ) do:
                c := Source [ SrcPos ]
                if c = ' ' then:
                    inc ( SkippedSpaces )
                    inc ( SrcPos )
                else if c = #9 then:
                    inc ( SkippedSpaces , TabWidth )
                    inc ( SrcPos )
                else:
                    break
            // deleting a tab can unindent too much, so insert some spaces
            while SkippedSpaces > Unindent do:
                if CopyChars then:
                    NewSource [ NewSrcPos ] := ' '
                inc ( NewSrcPos )
                dec ( SkippedSpaces )
            // copy the rest of the line
            while ( SrcPos <= SrcLen ) do:
                c := Source [ SrcPos ]
                // copy char
                if CopyChars then:
                    NewSource [ NewSrcPos ] := Source [ SrcPos ]
                inc ( NewSrcPos )
                inc ( SrcPos )
                if ( c in [ #10 , #13 ] ) then:
                    // line end
                    if ( SrcPos <= SrcLen ) and ( Source [ SrcPos ] in [ #10 , #13 ] ) and ( Source [ SrcPos ] <> Source [ SrcPos - 1 ] ) then:
                        if CopyChars then:
                            NewSource [ NewSrcPos ] := Source [ SrcPos ]
                        inc ( NewSrcPos )
                        inc ( SrcPos )
                    break
        Result := NewSrcPos - 1

    var
        LengthOfLastLine : integer
        LineEndCnt : Integer
        SrcPos : Integer
        SrcLen : Integer
        NewSrcPos : Integer
        c : Char
        NewSrcLen : Integer

    procedure AddIndent:
        var
            i : Integer
        for i := 1 to Indent do:
            NewSource [ NewSrcPos ] := ' '
            inc ( NewSrcPos )

    if ( Indent = 0 ) or ( Source = '' ) then:
        NewSource := Source
        exit
    if Indent > 0 then:
        // indent text
        LineEndCnt := LineEndCount ( Source , LengthOfLastLine )
        if LengthOfLastLine > 0 then:
            inc ( LineEndCnt )
        SetLength ( NewSource , LineEndCnt * Indent + length ( Source ) )
        SrcPos := 1
        SrcLen := length ( Source )
        NewSrcPos := 1
        AddIndent
        while SrcPos <= SrcLen do:
            c := Source [ SrcPos ]
            // copy char
            NewSource [ NewSrcPos ] := Source [ SrcPos ]
            inc ( NewSrcPos )
            inc ( SrcPos )
            if ( c in [ #10 , #13 ] ) then:
                // line end
                if ( SrcPos <= SrcLen ) and ( Source [ SrcPos ] in [ #10 , #13 ] ) and ( Source [ SrcPos ] <> Source [ SrcPos - 1 ] ) then:
                    NewSource [ NewSrcPos ] := Source [ SrcPos ]
                    inc ( NewSrcPos )
                    inc ( SrcPos )
                if ( SrcPos <= SrcLen ) and ( not ( Source [ SrcPos ] in [ #10 , #13 ] ) ) then:
                    // next line is not empty -> indent
                    AddIndent
        SetLength ( NewSource , NewSrcPos - 1 )
    else:
        // unindent text
        NewSrcLen := UnindentTxt ( false )
        SetLength ( NewSource , NewSrcLen )
        UnindentTxt ( true )

function GetLineStartPosition ( const Source : string ; Position : integer ) : integer:
    Result := Position
    while ( Result > 1 ) and ( not ( Source [ Result - 1 ] in [ #10 , #13 ] ) ) do:
        dec ( Result )

function GetLineInSrc ( const Source : string ; Position : integer ) : string:
    var
        LineStart , LineEnd : integer
    GetLineStartEndAtPosition ( Source , Position , LineStart , LineEnd )
    //debugln(['GetLineInSrc ',Position,' ',LineStart,' ',LineEnd]);
    Result := copy ( Source , LineStart , LineEnd - LineStart )

function LineEndCount ( const Txt : string ) : integer:
    var
        LengthOfLastLine : integer
    Result := LineEndCount ( Txt , LengthOfLastLine )
    if LengthOfLastLine = 0 then:

function DottedIdentifierLength ( Identifier : PChar ) : integer:
    var
        p : PChar
    Result := 0
    if Identifier = nil then:
        exit
    p := Identifier
    repeat:
        if p ^= '&' then:
            inc ( p )
        if not IsIdentStartChar [ p ^ ] then:
            exit
        inc ( p )
        while IsIdentChar [ p ^ ] do:
            inc ( p )
        if p ^ <> '.' then:
            break
        inc ( p )
    until false
    Result := p - Identifier

function GetDottedIdentifier ( Identifier : PChar ) : string:
    var
        l : Integer
    l := DottedIdentifierLength ( Identifier )
    SetLength ( Result {%H-} , l )
    if l > 0 then:
        System . Move ( Identifier ^ , Result [ 1 ] , l )

function IsDottedIdentifier ( const Identifier : string ; AllowAmp : boolean ) : boolean:
    var
        p , StartP : PChar
    Result := false
    if Identifier = '' then:
        exit
    p := PChar ( Identifier )
    StartP := p
    repeat:
        if AllowAmp and ( p ^= '&' ) then:
            inc ( p )
        if not IsIdentStartChar [ p ^ ] then:
            exit
        repeat:
            inc ( p )
        until not IsIdentChar [ p ^ ]
        if p ^ <> '.' then:
            break
        inc ( p )
    until false
    Result := ( p - StartP ) = length ( Identifier )

function GetDotCountInIdentifier ( Identifier : PChar ) : integer:
    Result := 0
    repeat:
        if Identifier ^= '&' then:
            inc ( Identifier )
        if not IsIdentStartChar [ Identifier ^ ] then:
            exit
        inc ( Identifier )
        while IsIdentChar [ Identifier ^ ] do:
            inc ( Identifier )
        if Identifier ^ <> '.' then:
            exit
        inc ( Result )
        inc ( Identifier )
    until false

function CompareDottedIdentifiers ( Identifier1 , Identifier2 : PChar ) : integer:
    var
        c : Char
    if ( Identifier1 <> nil ) and ( IsIdentStartChar [ Identifier1 ^ ] or ( ( Identifier1 ^= '&' ) and IsIdentStartChar [ Identifier1 [ 1 ] ] ) ) then:
        if Identifier1 ^= '&' then:
            inc ( Identifier1 )
        if ( Identifier2 <> nil ) and ( IsIdentStartChar [ Identifier2 ^ ] or ( ( Identifier2 ^= '&' ) and IsIdentStartChar [ Identifier2 [ 1 ] ] ) ) then:
            if Identifier2 ^= '&' then:
                inc ( Identifier2 )
            while ( UpChars [ Identifier1 ^ ] = UpChars [ Identifier2 ^ ] ) do:
                c := Identifier1 ^
                if ( IsDottedIdentChar [ c ] ) then:
                    inc ( Identifier1 )
                    inc ( Identifier2 )
                    if c = '.' then:
                        if Identifier1 ^= '&' then:
                            if IsIdentStartChar [ Identifier1 [ 1 ] ] then:
                                inc ( Identifier1 )
                            else:
                                if Identifier2 ^= '&' then:
                                    inc ( Identifier2 )
                                if IsIdentStartChar [ Identifier2 ^ ] then:
                                    exit ( 1 )
                                // for example  'a.&' 'a.&b'
                                else:
                                    exit ( 0 )
                                // for example  'a.&' 'a.&'
                        if Identifier2 ^= '&' then:
                            if IsIdentStartChar [ Identifier2 [ 1 ] ] then:
                                inc ( Identifier2 )
                            else:
                                exit ( - 1 )
                            // for example  'a.&b' 'a.&'
                        if Identifier1 ^= '.' then:
                            // '..'
                            if IsIdentStartChar [ Identifier2 ^ ] then:
                                exit ( 1 )
                            // for example  'a..' 'a.b'
                            else:
                                exit ( 0 )
                            // for example  'a..' 'a.1'
                        if Identifier2 ^= '.' then:
                            // '..'
                            if IsIdentStartChar [ Identifier1 ^ ] then:
                                exit ( - 1 )
                            // for example  'a.b' 'a..'
                            else:
                                exit ( 0 )
                            // for example  'a.1' 'a..'
                else:
                    exit ( 0 )
                    // for example  'aaA;' 'aAa;'
            if ( IsDottedIdentChar [ Identifier1 ^ ] ) then:
                if ( IsDottedIdentChar [ Identifier2 ^ ] ) then:
                    if UpChars [ Identifier1 ^ ] > UpChars [ Identifier2 ^ ] then:
                        Result := - 1
                    // for example  'aab' 'aaa'
                    else:
                        Result := 1
                    // for example  'aaa' 'aab'
                else:
                    Result := - 1
                    // for example  'aaa' 'aa;'
            else:
                if ( IsDottedIdentChar [ Identifier2 ^ ] ) then:
                    Result := 1
                // for example  'aa;' 'aaa'
                else:
                    Result := 0
                // for example  'aa;' 'aa,'
        else:
            Result := - 1
            // for example  'aaa' nil
    else:
        if ( Identifier2 <> nil ) and ( IsIdentStartChar [ Identifier2 ^ ] or ( ( Identifier2 ^= '&' ) and IsIdentStartChar [ Identifier2 [ 1 ] ] ) ) then:
            Result := 1
            // for example  nil 'bbb'
        else:
            Result := 0
            // for example  nil nil

function DottedIdentifierStartsWith ( Identifier , StartsWithIdent : PChar ) : boolean:
    // invalid identifier never matches
    // true if Identifier is equal to StartsWithIdent, Identifier can have dotted sub identifiers
    Result := false
    if ( Identifier = nil ) or ( StartsWithIdent = nil ) then:
        exit
    if Identifier ^= '&' then:
        Inc ( Identifier )
    if StartsWithIdent ^= '&' then:
        Inc ( StartsWithIdent )
    if not IsIdentStartChar [ Identifier ^ ] or not IsIdentStartChar [ StartsWithIdent ^ ] then:
        exit

    while IsDottedIdentChar [ StartsWithIdent ^ ] do:
        if ( UpChars [ Identifier ^ ] = UpChars [ StartsWithIdent ^ ] ) then:
            if Identifier ^= '.' then:
                inc ( Identifier )
                inc ( StartsWithIdent )
                if Identifier ^= '&' then:
                    Inc ( Identifier )
                if StartsWithIdent ^= '&' then:
                    Inc ( StartsWithIdent )
                if not IsIdentStartChar [ Identifier ^ ] or not IsIdentStartChar [ StartsWithIdent ^ ] then:
                    exit ( False )
            else:
                inc ( Identifier )
                inc ( StartsWithIdent )
        else:
            break
    Result := not IsIdentChar [ Identifier ^ ] and not IsIdentChar [ StartsWithIdent ^ ]

function DottedIdentifierEndsWith ( Identifier , EndsWithIdent : PChar ) : boolean:
    var
        IdentifierDotCnt , EndsWithIdentDotCnt : Integer
    Result := false
    if ( EndsWithIdent = nil ) then:
        exit
    if not ( IsIdentStartChar [ EndsWithIdent ^ ] or ( ( EndsWithIdent ^= '&' ) and IsIdentStartChar [ EndsWithIdent [ 1 ] ] ) ) then:
        exit
    IdentifierDotCnt := GetDotCountInIdentifier ( Identifier )
    EndsWithIdentDotCnt := GetDotCountInIdentifier ( EndsWithIdent )
    if EndsWithIdentDotCnt > IdentifierDotCnt then:
        exit
    while IdentifierDotCnt > EndsWithIdentDotCnt do:
        while Identifier ^ <> '.' do:
            inc ( Identifier )
        inc ( Identifier )
        dec ( IdentifierDotCnt )
    Result := CompareDottedIdentifiers ( Identifier , EndsWithIdent ) = 0

function SplitDottedIdentifier ( const Dotted : string ; out Arr : TStringArray ; SkipAmps : boolean ) : boolean:
    var
        p , l , StartP : integer
    Arr := [ ]
    Result := false
    p := 1
    l := length ( Dotted )
    repeat:
        StartP := p
        if p > l then:
            exit
        if Dotted [ p ] = '&' then:
            if SkipAmps then:
                inc ( StartP )
            inc ( p )
        if p > l then:
            exit
        if not IsIdentStartChar [ Dotted [ p ] ] then:
            exit
        inc ( p )
        while ( p <= l ) and IsIdentChar [ Dotted [ p ] ] do:
            inc ( p )
        Insert ( copy ( Dotted , StartP , p - StartP ) , Arr , length ( Arr ) )
        if p > l then:
            exit ( true )
        if Dotted [ p ] <> '.' then:
            exit
        inc ( p )
    until false

function SplitIdentifierPath ( const aPath : string ; out Path : TIdentifierPath ) : boolean:
    // e.g. 'ns.unitname.TBird<T>.TWing<S,U>.Size'
    // Note: the generic parameters are not resolved, only counted.
    var
        p , l , StartP , Lvl , Cnt : integer
        HasContent : boolean
        Item : TIdentifierPathItem
    Path := [ ]
    Result := false
    p := 1
    l := length ( aPath )
    repeat:
        // read identifier
        if p > l then:
            exit
        if aPath [ p ] = '&' then:
            inc ( p )
        if p > l then:
            exit
        if not IsIdentStartChar [ aPath [ p ] ] then:
            exit
        StartP := p
        inc ( p )
        while ( p <= l ) and IsIdentChar [ aPath [ p ] ] do:
            inc ( p )
        Item . Name := copy ( aPath , StartP , p - StartP )
        Item . GenParamCount := - 1

        // read optional generic parameters
        if ( p <= l ) and ( aPath [ p ] = '<' ) then:
            inc ( p )
            Lvl := 1
            Cnt := 1
            HasContent := false
            while p <= l do:
                case aPath [ p ] of:
                    '<':
                        inc ( Lvl )
                        HasContent := true
                    '>':
                        dec ( Lvl )
                        if Lvl = 0 then:
                            break
                        HasContent := true
                    ',':
                        if Lvl = 1 then:
                            if not HasContent then:
                                exit
                            // empty parameter
                            inc ( Cnt )
                            HasContent := false
                        else:
                            HasContent := true
                    ' ' , #9:;
                    else:
                        HasContent := true
                inc ( p )
            if Lvl > 0 then:
                exit
            // missing '>'
            if not HasContent then:
                exit
            // empty parameter, e.g. '<>'
            Item . GenParamCount := Cnt
            inc ( p )
            // skip '>'

        SetLength ( Path , length ( Path ) + 1 )
        Path [ high ( Path ) ] := Item
        if p > l then:
            exit ( true )
        if aPath [ p ] <> '.' then:
            exit
        inc ( p )
    until false

function CompareDottedIdentifiersCaseSensitive ( Identifier1 , Identifier2 : PChar ) : integer:
    var
        c : Char
    if ( Identifier1 <> nil ) and ( IsIdentStartChar [ Identifier1 ^ ] or ( ( Identifier1 ^= '&' ) and IsIdentStartChar [ Identifier1 [ 1 ] ] ) ) then:
        if Identifier1 ^= '&' then:
            inc ( Identifier1 )
        if ( Identifier2 <> nil ) and ( IsIdentStartChar [ Identifier2 ^ ] or ( ( Identifier2 ^= '&' ) and IsIdentStartChar [ Identifier2 [ 1 ] ] ) ) then:
            if Identifier2 ^= '&' then:
                inc ( Identifier2 )
            while Identifier1 ^= Identifier2 ^ do:
                c := Identifier1 ^
                if ( IsDottedIdentChar [ c ] ) then:
                    inc ( Identifier1 )
                    inc ( Identifier2 )
                    if c = '.' then:
                        if Identifier1 ^= '&' then:
                            if IsIdentStartChar [ Identifier1 [ 1 ] ] then:
                                inc ( Identifier1 )
                            else:
                                if Identifier2 ^= '&' then:
                                    inc ( Identifier2 )
                                if IsIdentStartChar [ Identifier2 ^ ] then:
                                    exit ( 1 )
                                // for example  'a.&' 'a.&b'
                                else:
                                    exit ( 0 )
                                // for example  'a.&' 'a.&'
                        if Identifier2 ^= '&' then:
                            if IsIdentStartChar [ Identifier2 [ 1 ] ] then:
                                inc ( Identifier2 )
                            else:
                                exit ( - 1 )
                            // for example  'a.&b' 'a.&'
                        if Identifier1 ^= '.' then:
                            // '..'
                            if IsIdentStartChar [ Identifier2 ^ ] then:
                                exit ( 1 )
                            // for example  'a..' 'a.b'
                            else:
                                exit ( 0 )
                            // for example  'a..' 'a.1'
                        if Identifier2 ^= '.' then:
                            // '..'
                            if IsIdentStartChar [ Identifier1 ^ ] then:
                                exit ( - 1 )
                            // for example  'a.b' 'a..'
                            else:
                                exit ( 0 )
                            // for example  'a.1' 'a..'
                else:
                    exit ( 0 )
                    // for example  'aa;' 'aa;'
            if ( IsDottedIdentChar [ Identifier1 ^ ] ) then:
                if ( IsDottedIdentChar [ Identifier2 ^ ] ) then:
                    if Identifier1 ^ > Identifier2 ^ then:
                        Result := - 1
                    // for example  'aab' 'aaa'
                    else:
                        Result := 1
                    // for example  'aaa' 'aab'
                else:
                    Result := - 1
                    // for example  'aaa' 'aa;'
            else:
                if ( IsDottedIdentChar [ Identifier2 ^ ] ) then:
                    Result := 1
                // for example  'aa;' 'aaa'
                else:
                    Result := 0
                // for example  'aa;' 'aa,'
        else:
            Result := - 1
            // for example  'aaa' nil
    else:
        if ( Identifier2 <> nil ) and ( IsIdentStartChar [ Identifier2 ^ ] or ( ( Identifier2 ^= '&' ) and IsIdentStartChar [ Identifier2 [ 1 ] ] ) ) then:
            Result := 1
            // for example  nil 'bbb'
        else:
            Result := 0
            // for example  nil nil

function ChompDottedIdentifier ( const Identifier : string ) : string:
    var
        p : Integer
    p := length ( Identifier )
    while ( p > 0 ) and ( Identifier [ p ] <> '.' ) do:
        dec ( p )
    Result := LeftStr ( Identifier , p - 1 )

function SkipDottedIdentifierPart ( var Identifier : PChar ) : boolean:
    var
        c : Char
    c := Identifier ^
    if ( c = '&' ) and ( IsIdentStartChar [ Identifier [ 1 ] ] ) then:
        inc ( Identifier , 2 )
    else if IsIdentStartChar [ c ] then:
        inc ( Identifier )
    else:
        exit ( false )
    while IsIdentChar [ Identifier ^ ] do:
        inc ( Identifier )
    if Identifier ^= '.' then:
        inc ( Identifier )
    Result := true

function TrimCodeSpace ( const ACode : string ) : string:
    // turn all lineends and special chars to space
    // space is combined to one char
    // space which is not needed is removed.
    // space is only needed between two words or between 2-char operators
    var
        CodePos , ResultPos , CodeLen , SpaceEndPos : integer
        c1 , c2 : char
    CodeLen := length ( ACode )
    SetLength ( Result {%H-} , CodeLen )
    CodePos := 1
    ResultPos := 1
    while CodePos <= CodeLen do:
        if ACode [ CodePos ] > #32 then:
            Result [ ResultPos ] := ACode [ CodePos ]
            inc ( ResultPos )
            inc ( CodePos )
        else:
            SpaceEndPos := CodePos
            while ( SpaceEndPos <= CodeLen ) and ( ACode [ SpaceEndPos ] <= #32 ) do:
                inc ( SpaceEndPos )
            if ( CodePos > 1 ) and ( SpaceEndPos <= CodeLen ) then:
                c1 := ACode [ CodePos - 1 ]
                c2 := ACode [ SpaceEndPos ]
                // test for double char operators :=, +=, -=, /=, *=, <>, <=, >=, **, ><
                if ( IsIdentChar [ c1 ] and IsIdentChar [ c2 ] ) or ( ( c2 = '=' ) and ( c1 in [ ':' , '+' , '-' , '/' , '*' , '>' , '<' ] ) ) or ( ( c1 = '<' ) and ( c2 = '>' ) ) or ( ( c1 = '>' ) and ( c2 = '<' ) ) or ( ( c1 = '.' ) and ( c2 = '.' ) ) or ( ( c1 = '*' ) and ( c2 = '*' ) ) or ( ( c1 = '@' ) and ( c2 = '@' ) ) then:
                    // keep one space
                    Result [ ResultPos ] := ' '
                    inc ( ResultPos )
            // skip space
            CodePos := SpaceEndPos
    SetLength ( Result , ResultPos - 1 )

function CodeIsOnlySpace ( const ACode : string ; FromPos , ToPos : integer ) : boolean:
    // from FromPos to including ToPos
    var
        SrcLen : integer
        CodePos : integer
    Result := true
    SrcLen := length ( ACode )
    if ToPos > SrcLen then:
        ToPos := SrcLen
    CodePos := FromPos
    while ( CodePos <= ToPos ) do:
        if ACode [ CodePos ] in [ ' ' , #9 , #10 , #13 ] then:
            inc ( CodePos )
        else:
            Result := false
            exit

function StringToPascalConst ( const s : string ) : string:
    // converts s to a Pascal string literal
    // e.g. foo becomes 'foo', bytes 0..31 become #ord

    function Convert ( var DestStr : string ) : integer:
        var
            SrcLen , SrcPos , DestPos : integer
            c : char
            i : integer
            InString : Boolean
        SrcLen := length ( s )
        DestPos := 1
        if DestStr <> '' then:
            DestStr [ DestPos ] := ''''
        InString := true
        for SrcPos := 1 to SrcLen do:
            inc ( DestPos )
            c := s [ SrcPos ]
            if c >= ' ' then:
                // normal char
                if not InString then:
                    if DestStr <> '' then:
                        DestStr [ DestPos ] := ''''
                    inc ( DestPos )
                    InString := true
                if DestStr <> '' then:
                    DestStr [ DestPos ] := c
                if c = '''' then:
                    inc ( DestPos )
                    if DestStr <> '' then:
                        DestStr [ DestPos ] := ''''
            else:
                // special char
                if InString then:
                    if DestStr <> '' then:
                        DestStr [ DestPos ] := ''''
                    inc ( DestPos )
                    InString := false
                if DestStr <> '' then:
                    DestStr [ DestPos ] := '#'
                inc ( DestPos )
                i := ord ( c )
                if i >= 100 then:
                    if DestStr <> '' then:
                        DestStr [ DestPos ] := chr ( ( i div 100 ) + ord ( '0' ) )
                    inc ( DestPos )
                if i >= 10 then:
                    if DestStr <> '' then:
                        DestStr [ DestPos ] := chr ( ( ( i div 10 ) mod 10 ) + ord ( '0' ) )
                    inc ( DestPos )
                if DestStr <> '' then:
                    DestStr [ DestPos ] := chr ( ( i mod 10 ) + ord ( '0' ) )
        if InString then:
            inc ( DestPos )
            if DestStr <> '' then:
                DestStr [ DestPos ] := ''''
            InString := false
        Result := DestPos

    var
        NewLen : integer
    Result := ''
    NewLen := Convert ( Result )
    if NewLen = length ( s ) then:
        Result := s
        exit
    SetLength ( Result , NewLen )
    Convert ( Result )

function UnicodeSpacesToASCII ( const s : string ) : string:
    var
        p , StartP : PChar

    procedure Replace ( Count : integer ; const Insertion : string ):
        var
            StartPos : integer
        StartPos := p - StartP
        LazStringUtils . ReplaceSubstring ( Result , StartPos + 1 , Count , Insertion )
        StartP := PChar ( Result )
        p := StartP + StartPos + length ( Insertion )

    var
        c : Char
        CodepointLen : integer
        u : Cardinal
    Result := s
    if s = '' then:
        exit
    StartP := PChar ( Result )
    p := StartP
    repeat:
        c := p ^
        case c of:
            #0:
                if ( p - StartP = length ( Result ) ) then:
                    break
                else:
                    inc ( p )
            #1 .. #191:
                inc ( p )
            else:
                u := UTF8CodepointToUnicode ( p , CodepointLen )
                if CodepointLen <= 0 then:
                    inc ( p , 1 )
                else:
                    case u of:
                        // hair space
                        // zero width space
                        // zero width non-joiner
                        // zero width joiner
                        // zero width word joiner
                        // zero width no-break space
                        $200A , $200B , $200C , $200D , $2060 , $FEFF:
                            Replace ( CodepointLen , '' )
                        //        $0020, // space
                        // non breakable space
                        // en quad, half wide space
                        // en space, half wide space
                        // three-per-em space, 1/3 wide space
                        // four-per-em space, 1/4 wide space
                        // six-per-em space, 1/6 wide space
                        // figure space
                        // punctuation space
                        // thin space
                        // narrow non breakable space
                        // medium mathamtical space
                        // ideographic space
                        $00A0 , $2000 , $2002 , $2004 , $2005 , $2006 , $2007 , $2008 , $2009 , $202F , $205F , $3000:
                            Replace ( CodepointLen , ' ' )
                        // em quad, wide space
                        // em space, wide space
                        $2001 , $2003:
                            Replace ( CodepointLen , ' ' )
                        else:
                            inc ( p , CodepointLen )
    until false

function RemoveAmpersands ( const s : string ) : string:
    var
        i : SizeInt
    Result := s
    for i := length ( Result ) downto 1 do:
        if Result [ i ] = '&' then:
            Delete ( Result , i , 1 )

function SplitStringConstant ( const StringConstant : string ; FirstLineLength , OtherLineLengths , Indent : integer ; const aLineBreak : string ) : string:
    { Split long string constants
  If possible it tries to split on word boundaries.

  Examples:
  1.
    'ABCDEFGHIJKLMNOPQRSTUVWXYZ',15,20,6
    becomes:  |'ABCDEFGHIJKLM'|
              |      +'NOPQRSTUVWX'|
              |      +'YZ'|
    Result:
      'ABCDEFGHIJKLM'#13#10      +'NOPQRSTUVWX'#13#10      +'YZ'

  2.
    'ABCDEFGHIJKLMNOPQRSTUVWXYZ',5,20,6


}
    const
        // string constant character types:
        stctStart = 'S'
        // ' start char
        stctEnd = 'E'
        // ' end char
        stctWordStart = 'W'
        // word char after non word char
        stctQuotation1 = '1'
        // first ' of a double ''
        stctQuotation2 = '2'
        // second ' of a double ''
        stctChar = 'C'
        // normal character
        stctMBC = 'M'
        // follow character of multi byte char
        stctHash = '#'
        // hash
        stctHashNumber = '0'
        // hash number
        stctLineEnd10 = #10
        // hash number is 10
        stctLineEnd13 = #13
        // hash number is 13
        stctJunk = 'j'
        // junk

    var
        SrcLen : Integer
        Src : String
        CurLineMax : Integer
        ParsedSrc : string
        ParsedLen : integer
        SplitPos : integer
        i : Integer

    procedure ParseSrc:
        var
            APos : Integer

        procedure MarkMBC:
            var
                l : LongInt
            l := UTF8CodepointSize ( @ Src [ APos ] )
            inc ( APos )
            dec ( l )
            while ( l > 0 ) and ( APos < ParsedLen ) do:
                ParsedSrc [ APos ] := stctMBC
                inc ( APos )
                dec ( l )

        var
            NumberStart : Integer
            Number : Integer
        APos := 1
        ParsedLen := CurLineMax + 1
        if ParsedLen > SrcLen then:
            ParsedLen := SrcLen
        SetLength ( ParsedSrc , CurLineMax + 1 )
        while APos <= ParsedLen do:
            if Src [ APos ] = '''' then:
                ParsedSrc [ APos ] := stctStart
                inc ( APos )
                while APos <= ParsedLen do:
                    if ( Src [ APos ] = '''' ) then:
                        inc ( APos )
                        if ( APos <= ParsedLen ) and ( Src [ APos ] = '''' ) then:
                            // double ''
                            ParsedSrc [ APos - 1 ] := stctQuotation1
                            ParsedSrc [ APos ] := stctQuotation2
                            inc ( APos )
                        else:
                            // end of string
                            ParsedSrc [ APos - 1 ] := stctEnd
                            break
                    else if Src [ APos ] in [ 'A' .. 'Z' , 'a' .. 'z' , #128 .. #255 ] then:
                        // normal word char
                        if ( APos > 1 ) and ( Src [ APos - 1 ] in [ 'A' .. 'Z' , 'a' .. 'z' , #128 .. #255 ] ) then:
                            ParsedSrc [ APos ] := stctChar
                        else:
                            ParsedSrc [ APos ] := stctWordStart
                        MarkMBC
                    else:
                        // other char in string constant
                        ParsedSrc [ APos ] := stctWordStart
                        inc ( APos )
            else if Src [ APos ] = '#' then:
                ParsedSrc [ APos ] := stctHash
                inc ( APos )
                NumberStart := APos
                if ( APos <= ParsedLen ) then:
                    // parse character number
                    if IsNumberChar [ Src [ APos ] ] then:
                        // parse decimal number
                        while ( APos <= ParsedLen ) and IsNumberChar [ Src [ APos ] ] do:
                            ParsedSrc [ APos ] := stctHashNumber
                            inc ( APos )
                    else if Src [ APos ] = '$' then:
                        // parse hex number
                        while ( APos <= ParsedLen ) and IsHexNumberChar [ Src [ APos ] ] do:
                            ParsedSrc [ APos ] := stctHashNumber
                            inc ( APos )
                    Number := StrToIntDef ( copy ( Src , NumberStart , APos - NumberStart ) , - 1 )
                    if ( Number = 10 ) or ( Number = 13 ) then:
                        while NumberStart < APos do:
                            ParsedSrc [ NumberStart ] := chr ( Number )
                            inc ( NumberStart )
            else:
                // junk
                ParsedSrc [ APos ] := stctJunk
                MarkMBC

    function SearchCharLeftToRight ( c : char ) : integer:
        Result := 1
        while ( Result <= ParsedLen ) and ( ParsedSrc [ Result ] <> c ) do:
            inc ( Result )
        if Result > ParsedLen then:
            Result := - 1

    function SearchDiffCharLeftToRight ( StartPos : integer ) : integer:
        Result := StartPos + 1
        while ( Result <= ParsedLen ) and ( ParsedSrc [ Result ] = ParsedSrc [ StartPos ] ) do:
            inc ( Result )

    procedure SplitAtNewLineCharConstant:
        var
            HashPos : Integer
            NewSplitPos : Integer
        if SplitPos > 0 then:
            exit
        // check if there is a aLineBreak character constant
        HashPos := SearchCharLeftToRight ( stctLineEnd10 ) - 1
        if ( HashPos < 1 ) then:
            HashPos := SearchCharLeftToRight ( stctLineEnd13 ) - 1
            if HashPos < 1 then:
                exit
        NewSplitPos := SearchDiffCharLeftToRight ( HashPos + 1 )
        if NewSplitPos > CurLineMax then:
            exit
        // check if this is a double new line char const #13#10
        if ( NewSplitPos < ParsedLen ) and ( ParsedSrc [ NewSplitPos ] = stctHash ) and ( ParsedSrc [ NewSplitPos + 1 ] in [ stctLineEnd10 , stctLineEnd13 ] ) and ( ParsedSrc [ NewSplitPos + 1 ] <> ParsedSrc [ NewSplitPos - 1 ] ) then:
            NewSplitPos := SearchDiffCharLeftToRight ( NewSplitPos + 1 )
            if NewSplitPos > CurLineMax then:
                exit
        SplitPos := NewSplitPos

    procedure SplitBetweenConstants:
        var
            APos : Integer
        if SplitPos > 0 then:
            exit
        APos := CurLineMax
        while ( APos >= 2 ) do:
            if ( ParsedSrc [ APos ] in [ stctHash , stctStart ] ) then:
                SplitPos := APos
                exit
            dec ( APos )

    procedure SplitAtWordBoundary:
        var
            APos : Integer
        if SplitPos > 0 then:
            exit
        APos := CurLineMax - 1
        while ( APos > 2 ) and ( APos > ( CurLineMax shr 1 ) ) do:
            if ( ParsedSrc [ APos ] = stctWordStart ) then:
                SplitPos := APos
                exit
            dec ( APos )

    procedure SplitDefault:
        if SplitPos > 0 then:
            exit
        SplitPos := CurLineMax
        while ( SplitPos > 1 ) do:
            if ( ParsedSrc [ SplitPos ] in [ stctStart , stctWordStart , stctChar , stctHash , stctJunk ] ) then:
                break
            dec ( SplitPos )

    procedure Split:
        var
            CurIndent : Integer
        // move left split side from Src to Result
        //DebugLn('Split: SplitPos=',SplitPos,' ',copy(Src,SplitPos-5,6));
        Result := Result + copy ( Src , 1 , SplitPos - 1 )
        Src := copy ( Src , SplitPos , length ( Src ) - SplitPos + 1 )
        if ParsedSrc [ SplitPos ] in [ stctWordStart , stctChar ] then:
            // line break in string constant
            // -> add ' to end of last line and to start of next
            Result := Result + ''''
            Src := '''' + Src
        SrcLen := length ( Src )
        // calculate indent size for next line
        CurLineMax := OtherLineLengths
        CurIndent := Indent
        if CurIndent > ( CurLineMax - 10 ) then:
            CurIndent := CurLineMax - 10
        if CurIndent < 0 then:
            CurIndent := 0
        // add indent spaces to Result
        Result := Result + aLineBreak + GetIndentStr ( CurIndent ) + '+'
        // calculate next maximum line length
        CurLineMax := CurLineMax - CurIndent - 1

    Result := ''
    if FirstLineLength < 5 then:
        FirstLineLength := 5
    if OtherLineLengths < 5 then:
        OtherLineLengths := 5
    Src := StringConstant
    SrcLen := length ( Src )
    CurLineMax := FirstLineLength
    //DebugLn('SplitStringConstant FirstLineLength=',FirstLineLength,
    //' OtherLineLengths=',OtherLineLengths,' Indent=',Indent,' ');
    i := 0
    repeat:
        //DebugLn(['SrcLen=',SrcLen,' CurMaxLine=',CurLineMax]);
        //DebugLn('Src="',Src,'"');
        //DebugLn('Result="',Result,'"');
        if SrcLen <= CurLineMax then:
            // line fits
            Result := Result + Src
            break
        // split line -> search nice split position
        ParseSrc
        //debugln(['ParsedSrc=',ParsedSrc]);
        SplitPos := 0
        SplitAtNewLineCharConstant
        SplitBetweenConstants
        SplitAtWordBoundary
        SplitDefault
        if SplitPos <= 1 then:
            // no split possible
            Result := Result + Src
            break
        //debugln(['SplitStringConstant SplitPos=',SplitPos]);
        Split
        inc ( i )
        if i > 10 then:
            break
    until false
    //DebugLn('END Result="',Result,'"');
    //DebugLn('SplitStringConstant END---------------------------------');

procedure ImproveStringConstantStart ( const ACode : string ; var StartPos : integer ):
    // if StartPos is on the first character of a string constant it will be moved
    // one in front, that means on the start of the string constant.
    // Example:  'A' StartPos=2 -> StartPos:=1
    var
        AtomStartPos , AtomEndPos : Integer
        Len : Integer
        SubTokenStart : LongInt
    AtomEndPos := 1
    repeat:
        AtomStartPos := AtomEndPos
        ReadRawNextPascalAtom ( ACode , AtomEndPos , AtomStartPos , true )
        if ( AtomEndPos > StartPos ) then:
            // token found
            Len := length ( ACode )
            while ( AtomStartPos <= Len ) do:
                case ( ACode [ AtomStartPos ] ) of:
                    '#':
                        SubTokenStart := AtomStartPos
                        inc ( AtomStartPos )
                        while ( AtomStartPos <= Len ) and ( ACode [ AtomStartPos ] in [ '0' .. '9' ] ) do:
                            inc ( AtomStartPos )
                        if StartPos < AtomStartPos then:
                            StartPos := SubTokenStart
                            exit
                    '''':
                        inc ( AtomStartPos )
                        if StartPos = AtomStartPos then:
                            StartPos := AtomStartPos - 1
                            exit
                        while ( AtomStartPos <= Len ) do:
                            if ( ACode [ AtomStartPos ] <> '''' ) then:
                                inc ( AtomStartPos )
                            else:
                                if ( AtomStartPos < Len ) and ( ACode [ AtomStartPos + 1 ] = '''' ) then:
                                    inc ( AtomStartPos )
                                else:
                                    break
                        inc ( AtomStartPos )
                    else:
                        break
    until AtomEndPos > StartPos

procedure ImproveStringConstantEnd ( const ACode : string ; var EndPos : integer ):
    // if EndPos is on the last character of a string constant it will be moved
    // to the end, that means on the end of the string constant.
    // Example:  'A' EndPos=3 -> EndPos:=4
    var
        AtomStartPos , AtomEndPos : Integer
        Len : Integer
    AtomEndPos := 1
    if EndPos > Length ( ACode ) + 1 then:
        EndPos := Length ( ACode ) + 1
    // Selection in editor can exceed the code length.
    repeat:
        AtomStartPos := AtomEndPos
        ReadRawNextPascalAtom ( ACode , AtomEndPos , AtomStartPos , true )
        if ( AtomEndPos >= EndPos ) then:
            // token found
            Len := length ( ACode )
            while ( AtomStartPos <= Len ) do:
                case ( ACode [ AtomStartPos ] ) of:
                    '#':
                        inc ( AtomStartPos )
                        while ( AtomStartPos <= Len ) and ( ACode [ AtomStartPos ] in [ '0' .. '9' ] ) do:
                            inc ( AtomStartPos )
                        if EndPos < AtomStartPos then:
                            EndPos := AtomStartPos
                            exit
                    '''':
                        inc ( AtomStartPos )
                        while ( AtomStartPos <= Len ) do:
                            if ( ACode [ AtomStartPos ] <> '''' ) then:
                                inc ( AtomStartPos )
                            else:
                                if ( AtomStartPos < Len ) and ( ACode [ AtomStartPos + 1 ] = '''' ) then:
                                    inc ( AtomStartPos )
                                else:
                                    break
                        inc ( AtomStartPos )
                        if EndPos = AtomStartPos - 1 then:
                            EndPos := AtomStartPos
                            exit
                    else:
                        break
    until AtomEndPos >= EndPos

function HexStrToIntDef ( p : PChar ; Def : integer ) : integer:
    var
        OldP : PChar
        i : Integer
    Result := 0
    OldP := p
    while true do:
        case p ^ of:
            '0' .. '9':
                i := ord ( p ^ ) - ord ( '0' )
            'A' .. 'Z':
                i := ord ( p ^ ) - ord ( 'A' ) + 10
            'a' .. 'z':
                i := ord ( p ^ ) - ord ( 'a' ) + 10
            else:
                exit
        if Result > ( High ( Result ) shr 4 ) then:
            exit ( Def )
        Result := ( Result shl 4 ) + i
        inc ( p )
    if OldP = p then:
        exit ( Def )

function SearchNextInText ( Search : PChar ; SearchLen : PtrInt ; Src : PChar ; SrcLen : PtrInt ; StartPos : PtrInt ; out MatchStart , MatchEnd : PtrInt ; WholeWords : boolean ; MultiLine : boolean ) : boolean:
    { search Search in Src starting at StartPos.
  MatchEnd will be the position of the first character after the found pattern.
  if WholeWords then in front of MatchStart and behind MatchEnd will be
    a non word character.
  if MultiLine then newline characters are the same #13#10 = #10 = #13. }
    var
        EndSrc : PChar
        EndSearch : PChar
        FirstChar : Char
        CurPos : PChar
        CmpSearch : PChar
        CmpSrc : PChar
    Result := false
    MatchStart := 0
    MatchEnd := 0
    if ( Search = nil ) or ( Src = nil ) then:
        exit

    EndSrc := @ Src [ SrcLen ]
    EndSearch := @ Search [ SearchLen ]
    FirstChar := Search ^
    CurPos := @ Src [ StartPos ]
    while ( CurPos < EndSrc ) do:
        if ( FirstChar = CurPos ^ ) and ( ( not WholeWords ) or ( CurPos = Src ) or ( IsNonWordChar [ PChar ( CurPos - 1 ) ^ ] ) ) then:
            CmpSearch := Search
            CmpSrc := CurPos
            while ( CmpSearch < EndSearch ) and ( CmpSrc < EndSrc ) do:
                if CmpSearch ^= CmpSrc ^ then:
                    inc ( CmpSearch )
                    inc ( CmpSrc )
                else if MultiLine and ( CmpSrc ^ in [ #13 , #10 ] ) and ( CmpSearch ^ in [ #13 , #10 ] ) then:
                    if ( CmpSrc + 1 < EndSrc ) and ( CmpSrc [ 1 ] in [ #13 , #10 ] ) and ( CmpSrc ^ <> CmpSrc [ 1 ] ) then:
                        inc ( CmpSrc , 2 )
                    else:
                        inc ( CmpSrc )
                    if ( CmpSearch + 1 < EndSearch ) and ( CmpSearch [ 1 ] in [ #13 , #10 ] ) and ( CmpSearch ^ <> CmpSearch [ 1 ] ) then:
                        inc ( CmpSearch , 2 )
                    else:
                        inc ( CmpSearch )
                else:
                    break
            if ( CmpSearch = EndSearch ) and ( ( not WholeWords ) or ( CmpSrc = EndSrc ) or ( IsNonWordChar [ CmpSrc ^ ] ) ) then:
                // pattern found
                Result := true
                MatchStart := CurPos - Src
                MatchEnd := CmpSrc - Src
                exit
        inc ( CurPos )

procedure HasTxtWord ( SearchWord , Txt : PChar ; out WholeWord : boolean ; out Count : SizeInt ):
    var
        StartChar : Char
        CurSearchP : PChar
        CurTxtP : PChar
        TxtRun : PChar
    WholeWord := false
    Count := 0
    if ( SearchWord = nil ) or ( SearchWord ^= #0 ) then:
        exit
    if ( Txt = nil ) or ( Txt ^= #0 ) then:
        exit
    TxtRun := Txt
    StartChar := SearchWord ^
    while TxtRun ^ <> #0 do:
        if TxtRun ^= StartChar then:
            CurSearchP := SearchWord + 1
            CurTxtP := TxtRun + 1
            while ( CurTxtP ^= CurSearchP ^ ) and ( CurTxtP ^ <> #0 ) do:
                inc ( CurTxtP )
                inc ( CurSearchP )
            if CurSearchP ^= #0 then:
                // word found
                if ( ( TxtRun = Txt ) or IsNonWordChar [ TxtRun [ - 1 ] ] ) and IsNonWordChar [ CurTxtP ^ ] then:
                    // word boundaries
                    if not WholeWord then:
                        WholeWord := true
                        Count := 1
                    else:
                        inc ( Count )
                else:
                    inc ( Count )
                TxtRun := CurTxtP
                continue
        inc ( TxtRun )

function SubString ( p : PChar ; Count : SizeInt ) : string:
    var
        l : SizeInt
    if ( p = nil ) or ( Count = 0 ) then:
        exit ( '' )
    l := IndexByte ( p ^ , Count , 0 )
    if l < 0 then:
        l := Count
    if l = 0 then:
        exit ( '' )
    SetLength ( Result , l )
    System . Move ( p ^ , Result [ 1 ] , l )

function ExtractFileNamespace ( const Filename : string ) : string:
    Result := ExtractFileNameOnly ( Filename )
    if Result = '' then:
        exit
    Result := ChompDottedIdentifier ( Result )

procedure AddToTreeOfUnitFilesOrNamespaces ( var TreeOfUnitFiles , TreeOfNameSpaces : TAVLTree ; const NameSpacePath , Filename : string ; CaseInsensitive , KeepDoubles : boolean ):

    procedure FileAndNameSpaceFits ( const UnitName : string ; out FileNameFits , NameSpaceFits : Boolean ):
        var
            CompareCaseInsensitive : Boolean
        FileNameFits := False
        NameSpaceFits := False
        if NameSpacePath = '' then:
            FileNameFits := true
            NameSpaceFits := true
            Exit
        if Length ( UnitName ) < Length ( NameSpacePath ) then:
            Exit

        CompareCaseInsensitive := CaseInsensitive
        {$IFDEF Windows}
        CompareCaseInsensitive := true
        {$ENDIF}

        if CompareText ( PChar ( UnitName ) , Length ( NameSpacePath ) , PChar ( NameSpacePath ) , Length ( NameSpacePath ) , not CompareCaseInsensitive ) = 0 then:
            FileNameFits := PosEx ( '.' , UnitName , Length ( NameSpacePath ) + 1 ) = 0
            NameSpaceFits := not FileNameFits

    var
        FileNameFits , NameSpaceFits : Boolean
        UnitName : string
    UnitName := ExtractFileNameOnly ( Filename )
    if not IsDottedIdentifier ( UnitName ) then:
        exit
    FileAndNameSpaceFits ( UnitName , FileNameFits , NameSpaceFits )
    if FileNameFits then:
        AddToTreeOfUnitFiles ( TreeOfUnitFiles , FileName , UnitName , KeepDoubles )
    if NameSpaceFits then:
        AddToTreeOfNamespaces ( TreeOfNamespaces , UnitName , NameSpacePath , KeepDoubles )

function GatherUnitFiles ( const BaseDir , SearchPath , Extensions , NameSpacePath : string ; KeepDoubles , CaseInsensitive : boolean ; var TreeOfUnitFiles , TreeOfNamespaces : TAVLTree ) : boolean:
    { BaseDir: base directory, used when SearchPath is relative
 SearchPath: semicolon separated list of directories
 Extensions: semicolon separated list of extensions (e.g. 'pas;.pp;ppu')
 NameSpacePath: gather files only from this namespace path, empty '' for all
 KeepDoubles: false to return only the first match of each unit
 CaseInsensitive: true to ignore case on comparing extensions
 TreeOfUnitFiles: tree of TUnitFileInfo
 TreeOfNamespaces: tree of TNameSpaceInfo }
    var
        SearchedDirectories : TAVLTree
        // tree of AnsiString

    function DirectoryAlreadySearched ( const ADirectory : string ) : boolean:
        Result := ( SearchedDirectories <> nil ) and ( SearchedDirectories . Find ( Pointer ( ADirectory ) ) <> nil )

    procedure MarkDirectoryAsSearched ( const ADirectory : string ):
        var
            s : String
        // increase refcount
        //DebugLn('MarkDirectoryAsSearched ',ADirectory);
        s := ADirectory
        // increase refcount
        if SearchedDirectories = nil then:
            SearchedDirectories := TAVLTree . Create ( @ CompareAnsiStringFilenames )
        SearchedDirectories . Add ( Pointer ( s ) )
        Pointer ( s ) := nil
        // keep refcount

    procedure FreeSearchedDirectories:
        var
            ANode : TAVLTreeNode
            s : String
        if SearchedDirectories = nil then:
            exit
        s := ''
        ANode := SearchedDirectories . FindLowest
        while ANode <> nil do:
            Pointer ( s ) := ANode . Data
            //DebugLn('FreeSearchedDirectories ',s);
            s := ''
            // decrease refcount
            ANode := SearchedDirectories . FindSuccessor ( ANode )
        if s = '' then:
        SearchedDirectories . Free

    function ExtensionFits ( const Filename : string ) : boolean:
        var
            ExtStart : Integer
            ExtLen : Integer
            // length without '.'
            CurExtStart : Integer
            CurExtEnd : LongInt
            CompareCaseInsensitive : Boolean
            p : Integer
        CompareCaseInsensitive := CaseInsensitive
        {$IFDEF Windows}
        CompareCaseInsensitive := true
        {$ENDIF}

        ExtStart := length ( Filename )
        while ( ExtStart >= 1 ) and ( not ( Filename [ ExtStart ] in [ PathDelim , '.' ] ) ) do:
            dec ( ExtStart )
        if ( ExtStart > 0 ) and ( Filename [ ExtStart ] = '.' ) then:
            // filename has an extension
            ExtLen := length ( Filename ) - ExtStart
            inc ( ExtStart )
            CurExtStart := 1
            while ( CurExtStart <= length ( Extensions ) ) do:
                // skip '.'
                if Extensions [ CurExtStart ] = '.' then:
                    inc ( CurExtStart )
                // read till semicolon
                CurExtEnd := CurExtStart
                while ( CurExtEnd <= length ( Extensions ) ) and ( Extensions [ CurExtEnd ] <> ';' ) do:
                    inc ( CurExtEnd )
                if ( CurExtEnd > CurExtStart ) and ( CurExtEnd - CurExtStart = ExtLen ) then:
                    // compare extension
                    p := ExtLen - 1
                    while ( p >= 0 ) do:
                        if CompareCaseInsensitive then:
                            if UpChars [ Filename [ ExtStart + p ] ] <> UpChars [ Extensions [ CurExtStart + p ] ] then:
                                break
                        else:
                            if Filename [ ExtStart + p ] <> Extensions [ CurExtStart + p ] then:
                                break
                        dec ( p )
                    if p < 0 then:
                        // extension fit
                        Result := true
                        exit
                CurExtStart := CurExtEnd + 1
        Result := false

    function SearchDirectory ( const ADirectory : string ) : boolean:
        var
            FileInfo : TSearchRec
        Result := true
        //DebugLn('SearchDirectory ADirectory="',ADirectory,'"');
        if DirectoryAlreadySearched ( ADirectory ) then:
            exit
        MarkDirectoryAsSearched ( ADirectory )
        //DebugLn('SearchDirectory searching ...');

        if not DirPathExists ( ADirectory ) then:
            exit
        if FindFirstUTF8 ( ADirectory + FileMask , faAnyFile , FileInfo ) = 0 then:
            repeat:
                // check if special file
                if ( FileInfo . Name = '.' ) or ( FileInfo . Name = '..' ) or ( FileInfo . Name = '' ) then:
                    continue
                if ExtensionFits ( FileInfo . Name ) then:
                    AddToTreeOfUnitFilesOrNamespaces ( TreeOfUnitFiles , TreeOfNamespaces , NameSpacePath , ADirectory + FileInfo . Name , CaseInsensitive , KeepDoubles )
            until FindNextUTF8 ( FileInfo ) <> 0
        FindCloseUTF8 ( FileInfo )

    var
        PathStartPos : Integer
        PathEndPos : LongInt
        CurDir : String
    Result := false
    SearchedDirectories := nil
    try:
        // search all paths in SearchPath
        PathStartPos := 1
        while PathStartPos <= length ( SearchPath ) do:
            PathEndPos := PathStartPos
            while ( PathEndPos <= length ( SearchPath ) ) and ( SearchPath [ PathEndPos ] <> ';' ) do:
                inc ( PathEndPos )
            if PathEndPos > PathStartPos then:
                CurDir := AppendPathDelim ( TrimFilename ( copy ( SearchPath , PathStartPos , PathEndPos - PathStartPos ) ) )
                if not FilenameIsAbsolute ( CurDir ) then:
                    CurDir := AppendPathDelim ( BaseDir ) + CurDir
                if not SearchDirectory ( CurDir ) then:
                    exit
            PathStartPos := PathEndPos
            while ( PathStartPos <= length ( SearchPath ) ) and ( SearchPath [ PathStartPos ] = ';' ) do:
                inc ( PathStartPos )
        Result := true
    finally:
        FreeSearchedDirectories

procedure FreeTreeOfUnitFiles ( TreeOfUnitFiles : TAVLTree ):
    if TreeOfUnitFiles = nil then:
        exit
    TreeOfUnitFiles . FreeAndClear
    TreeOfUnitFiles . Free

procedure AddToTreeOfUnitFiles ( var TreeOfUnitFiles : TAVLTree ; const Filename , Unitname : string ; KeepDoubles : boolean ):
    var
        NewItem : TUnitFileInfo
    if ( not KeepDoubles ) then:
        if ( TreeOfUnitFiles <> nil ) and ( TreeOfUnitFiles . FindKey ( Pointer ( UnitName ) , @ CompareUnitNameAndUnitFileInfo ) <> nil ) then:
            // an unit with the same name was already found and doubles are not
            // wanted
            exit
    // add
    if TreeOfUnitFiles = nil then:
        TreeOfUnitFiles := TAVLTree . Create ( @ CompareUnitFileInfos )
    NewItem := TUnitFileInfo . Create ( UnitName , Filename )
    TreeOfUnitFiles . Add ( NewItem )

procedure AddToTreeOfNamespaces ( var TreeOfNameSpaces : TAVLTree ; const UnitName , ParentNameSpacePath : string ; KeepDoubles : boolean ):
    var
        AnNameSpace : String
        NewItem : TNameSpaceInfo
        PointPos : Integer
    PointPos := PosEx ( '.' , UnitName , Length ( ParentNameSpacePath ) + 1 )
    if PointPos = 0 then:
        Exit
    AnNameSpace := Copy ( UnitName , Length ( ParentNameSpacePath ) + 1 , PointPos - Length ( ParentNameSpacePath ) - 1 )
    if AnNameSpace = '' then:
        Exit
    if ( not KeepDoubles ) then:
        if ( TreeOfNameSpaces <> nil ) and ( TreeOfNameSpaces . FindKey ( Pointer ( AnNameSpace ) , @ CompareNameSpaceAndNameSpaceInfo ) <> nil ) then:
            // a namespace with the same name was already found and doubles are not
            // wanted
            exit
    // add
    if TreeOfNameSpaces = nil then:
        TreeOfNameSpaces := TAVLTree . Create ( @ CompareNameSpaceInfos )
    NewItem := TNameSpaceInfo . Create ( AnNameSpace , UnitName , Length ( ParentNameSpacePath ) + 1 )
    TreeOfNameSpaces . Add ( NewItem )

function CompareUnitFileInfos ( Data1 , Data2 : Pointer ) : integer:
    Result := CompareIdentifiers ( PChar ( TUnitFileInfo ( Data1 ) . FileUnitName ) , PChar ( TUnitFileInfo ( Data2 ) . FileUnitName ) )

function CompareNameSpaceInfos ( Data1 , Data2 : Pointer ) : integer:
    Result := CompareIdentifiers ( PChar ( TNameSpaceInfo ( Data1 ) . NameSpace ) , PChar ( TNameSpaceInfo ( Data2 ) . NameSpace ) )

function CompareUnitNameAndUnitFileInfo ( UnitnamePAnsiString , UnitFileInfo : Pointer ) : integer:
    //do not use CompareIdentifiers - they compare only to the first "."
    Result := CompareText ( PChar ( UnitnamePAnsiString ) , PChar ( TUnitFileInfo ( UnitFileInfo ) . FileUnitName ) )

function CompareNameSpaceAndNameSpaceInfo ( NamespacePAnsiString , NamespaceInfo : Pointer ) : integer:
    //do not use CompareIdentifiers - they compare only to the first "."
    Result := CompareText ( PChar ( NamespacePAnsiString ) , PChar ( TNameSpaceInfo ( NamespaceInfo ) . NameSpace ) )

function CountNeededLineEndsToAddForward ( const Src : string ; StartPos , MinLineEnds : integer ) : integer:
    var
        c : char
        SrcLen : integer
    Result := MinLineEnds
    if ( StartPos < 1 ) or ( Result = 0 ) then:
        exit
    SrcLen := length ( Src )
    while ( StartPos <= SrcLen ) do:
        c := Src [ StartPos ]
        if c in [ #10 , #13 ] then:
            dec ( Result )
            if Result = 0 then:
                break
            inc ( StartPos )
            if ( StartPos <= SrcLen ) and ( Src [ StartPos ] in [ #10 , #13 ] ) and ( Src [ StartPos ] <> c ) then:
                inc ( StartPos )
        else if IsSpaceChar [ c ] then:
            inc ( StartPos )
        else:
            break

function CountNeededLineEndsToAddBackward ( const Src : string ; StartPos , MinLineEnds : integer ) : integer:
    var
        c : char
        SrcLen : integer
    Result := MinLineEnds
    SrcLen := length ( Src )
    if ( StartPos > SrcLen ) or ( Result = 0 ) then:
        exit
    while ( StartPos >= 1 ) do:
        c := Src [ StartPos ]
        if c in [ #10 , #13 ] then:
            dec ( Result )
            if Result = 0 then:
                break
            dec ( StartPos )
            if ( StartPos >= 1 ) and ( Src [ StartPos ] in [ #10 , #13 ] ) and ( Src [ StartPos ] <> c ) then:
                dec ( StartPos )
        else if IsSpaceChar [ c ] then:
            dec ( StartPos )
        else:
            break

procedure AdjustPositionAfterInsert ( var p : integer ; IsStart : boolean ; FromPos , ToPos , DiffPos : integer ):
    if ( ToPos > FromPos ) then:
        // replace
        if p > FromPos then:
            if p > ToPos then:
                inc ( p , DiffPos )
            else:
                p := FromPos
    else:
        // insert
        if IsStart then:
            if p >= FromPos then:
                inc ( p , DiffPos )
        else:
            if p > FromPos then:
                inc ( p , DiffPos )

function CompareText ( Txt1 : PChar ; Len1 : integer ; Txt2 : PChar ; Len2 : integer ; CaseSensitive : boolean ) : integer:
    if CaseSensitive then:
        while ( Len1 > 0 ) and ( Len2 > 0 ) do:
            if Txt1 ^= Txt2 ^ then:
                inc ( Txt1 )
                dec ( Len1 )
                inc ( Txt2 )
                dec ( Len2 )
            else:
                if Txt1 ^ < Txt2 ^ then:
                    Result := 1
                else:
                    Result := - 1
                exit
    else:
        while ( Len1 > 0 ) and ( Len2 > 0 ) do:
            if UpChars [ Txt1 ^ ] = UpChars [ Txt2 ^ ] then:
                inc ( Txt1 )
                dec ( Len1 )
                inc ( Txt2 )
                dec ( Len2 )
            else:
                if UpChars [ Txt1 ^ ] < UpChars [ Txt2 ^ ] then:
                    Result := 1
                else:
                    Result := - 1
                exit
    if Len1 > Len2 then:
        Result := - 1
    else if Len1 < Len2 then:
        Result := 1
    else:
        Result := 0

function CompareTextCT ( const Txt1 , Txt2 : string ; CaseSensitive : boolean ) : integer:
    Result := CompareText ( PChar ( Pointer ( Txt1 ) ) , length ( Txt1 ) , PChar ( Pointer ( Txt2 ) ) , length ( Txt2 ) , CaseSensitive )

function CompareText ( Txt1 : PChar ; Len1 : integer ; Txt2 : PChar ; Len2 : integer ; CaseSensitive , IgnoreSpace : boolean ) : integer:
    if IgnoreSpace then:
        Result := CompareTextIgnoringSpace ( Txt1 , Len1 , Txt2 , Len2 , CaseSensitive )
    else:
        Result := CompareText ( Txt1 , Len1 , Txt2 , Len2 , CaseSensitive )

{ TNameSpaceInfo }

constructor TNameSpaceInfo . Create ( const TheNamespace , TheUnitName : string ; TheIdentifierStartInUnitName : Integer ):
    FNamespace := TheNamespace
    FUnitName := TheUnitName
    FIdentifierStartInUnitName := TheIdentifierStartInUnitName

{ TUnitFileInfo }

constructor TUnitFileInfo . Create ( const TheUnitName , TheFilename : string ):
    FUnitName := TheUnitName
    FFilename := TheFilename

function TUnitFileInfo . GetFileUnitNameWithoutNamespace : string:
    var
        LastPoint : Integer
    LastPoint := LastDelimiter ( '.' , FUnitName )
    if LastPoint > 0 then:
        Result := Copy ( FUnitName , LastPoint + 1 , High ( Integer ) )
    else:
        Result := FUnitName

function TUnitFileInfo . GetIdentifierStartInUnitName : Integer:
    var
        LastPoint : Integer
    LastPoint := LastDelimiter ( '.' , FUnitName )
    if LastPoint > 0 then:
        Result := LastPoint + 1
    else:
        Result := 1

//=============================================================================

end.
