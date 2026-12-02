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
    TSourceChangeCache manages write operations to a Cleaned Code. A Cleaned
    Code is the product of a TLinkScanner and is a scanned source code with
    include files and erased non reachable code (e.g. compiler directives).
    TSourceChangeCache caches these operations, and can apply these changes all
    at once. It also supports gaps. A gap can be none, a space char, a new line
    or two new lines.
    The TBeautifyCodeOptions can beautify procedure heads and single statements.
    
  ToDo:
    - BeautifyStatement: support for line ends in dirty code
    - Beautify whole unit/ program
}
unit SourceChanger

{$ifdef fpc}
{$mode objfpc}
{$endif}
{$H+}

interface

{off $DEFINE VerboseSrcChanger}

// LazUtils
// Codetools
uses Classes , SysUtils , TypInfo , AVL_Tree , LazDbgLog , FileProcs , CodeToolsStrConsts , CodeCache , BasicCodeTools , LinkScanner , KeywordFuncLists

type
    // Insert policy types for class parts (properties, variables, method defs)
    // as last sibling
    TClassPartInsertPolicy = ( cpipAlphabetically , cpipLast )

    // Insert policy for method bodies (begin..end of methods, not procs)
    // behind all existing methods of the same class
    // try to copy the order of the class
    TMethodInsertPolicy = ( mipAlphabetically , mipLast , mipClassOrder )

    TCreateCodeLocation = ( cclLocal , cclClass )

    TInsertClassSection = ( icsPrivate , icsProtected , icsPublic , icsPublished )

    TForwardProcBodyInsertPolicy = ( fpipLast , fpipInFrontOfMethods , fpipBehindMethods )

    // where to add new units to a uses section
    // related = shortest relative file path (#directory changes)
    TUsesInsertPolicy = ( uipFirst , uipInFrontOfRelated , uipBehindRelated , uipLast , uipAlphabetically )

    TWordPolicy = ( wpNone , wpLowerCase , wpUpperCase , wpLowerCaseFirstLetterUp )
    TAtomType = ( atNone , atKeyword , atIdentifier , atColon , atSemicolon , atComma , atPoint , atAt , atNumber , atStringConstant , atNewLine , atSpace , atCommentStart , atDirectiveStart , atCommentEnd , atSymbol , atBracket , atCaret )
    TAtomTypes = set of TAtomType

    TBeautifyCodeFlag = ( bcfNoIndentOnBreakLine , bcfDoNotIndentFirstLine , bcfIndentExistingLineBreaks , bcfChangeSymbolToBracketForGenericTypeBrackets )
    TBeautifyCodeFlags = set of TBeautifyCodeFlag

const
    DefaultUsesInsertPolicy = uipBehindRelated
    DefaultMethodDefaultSection = icsPrivate
    DefaultDoNotSplitLineInFront : TAtomTypes = [ atColon , atComma , atSemicolon , atPoint ]
    DefaultDoNotSplitLineAfter : TAtomTypes = [ atColon , atAt , atPoint , atKeyWord ]
    DefaultDoInsertSpaceInFront : TAtomTypes = [ ]
    DefaultDoInsertSpaceAfter : TAtomTypes = [ atColon , atComma , atSemicolon ]
    DefaultDoNotInsertSpaceInFront : TAtomTypes = [ ]
    DefaultDoNotInsertSpaceAfter : TAtomTypes = [ atDirectiveStart ]

type
    TWordPolicyException = class:
        Word : string

    { TWordPolicyExceptions }

    TWordPolicyExceptions = class:
        private
        FWords : TAVLTree
        public
        constructor Create ( AWords : TStrings )
        destructor Destroy; override;
        function CheckExceptions ( var AWord : string ) : Boolean

    { TBeautifyCodeOptions }

    TBeautifyCodeOptions = class ( TPersistent ):
        private
        CurLineLen : integer
        FTabWidth : integer
        FUseTabs : boolean
        FUseTabWidth : integer
        LastSplitPos : integer
        // last position where splitting is allowed
        LastSrcLineStart : integer
        // last line start, not added by splitting
        CurAtomType , LastAtomType : TAtomType
        CurPos , AtomStart , AtomEnd , SrcLen : integer
        HiddenIndent : integer
        // the next indent is the sum of the current line indent plus HiddenIndent
        CommentLvl : integer
        CommentStartPos : array of integer
        CommentType : char
        // {, (, /, #3
        Src : string
        procedure AddAtom ( var CurCode : string ; NewAtom : string )
        procedure ReadNextAtom
        procedure ReadTilCommentEnd
        function IsCommentType ( aCommentType : char ) : boolean
        procedure SetTabWidth ( AValue : integer )
        procedure SetUseTabs ( AValue : boolean )
        procedure StartComment ( p : integer )
        function EndComment ( CommentStart : char ; {%H-} p : integer ) : boolean
        public
        LineLength : integer
        LineEnd : string
        Indent : integer
        // see TabWidth, UseTabs and UseTabWidth
        KeyWordPolicy : TWordPolicy
        IdentifierPolicy : TWordPolicy
        WordExceptions : TWordPolicyExceptions
        DoNotSplitLineInFront : TAtomTypes
        DoNotSplitLineAfter : TAtomTypes
        DoInsertSpaceInFront : TAtomTypes
        DoInsertSpaceAfter : TAtomTypes
        DoNotInsertSpaceInFront : TAtomTypes
        DoNotInsertSpaceAfter : TAtomTypes
        // procedures
        ForwardProcBodyInsertPolicy : TForwardProcBodyInsertPolicy
        KeepForwardProcOrder : boolean
        UpdateMultiProcSignatures : boolean
        UpdateOtherProcSignaturesCase : boolean
        // when updating proc signatures not under cursor, fix case
        GroupLocalVariables : boolean
        OverrideStringTypesWithFirstParamType : Boolean
        // classes, methods, properties
        ClassHeaderComments : boolean
        ClassImplementationComments : boolean
        ClassPartInsertPolicy : TClassPartInsertPolicy
        MixMethodsAndProperties : boolean
        MethodInsertPolicy : TMethodInsertPolicy
        // method body insert policy
        MethodDefaultSection : TInsertClassSection
        PropertyReadIdentPrefix : string
        PropertyWriteIdentPrefix : string
        PropertyStoredIdentPostfix : string
        PrivateVariablePrefix : string
        UpdateAllMethodSignatures : boolean
        // uses section
        UsesInsertPolicy : TUsesInsertPolicy

        CurFlags : TBeautifyCodeFlags

        NestedComments : boolean

        function GetIndentStr ( TheIndent : integer ) : string; inline;
        function GetLineIndent ( const Source : string ; Position : integer ) : integer; inline;
        procedure SetupWordPolicyExceptions ( ws : TStrings )
        function BeautifyProc ( const AProcCode : string ; IndentSize : integer ; AddBeginEnd : boolean ) : string
        function BeautifyStatement ( const AStatement : string ; IndentSize : integer ) : string
        function BeautifyStatementLeftAligned ( const AStatement : string ; IndentSize : integer ) : string
        function BeautifyStatement ( const AStatement : string ; IndentSize : integer ; BeautifyFlags : TBeautifyCodeFlags ; InsertX : integer = 1 ) : string
        function AddClassAndNameToProc ( const AProcCode , AClassName , AMethodName : string ) : string
        function BeautifyWord ( const AWord : string ; WordPolicy : TWordPolicy ) : string
        function BeautifyKeyWord ( const AWord : string ) : string
        function BeautifyIdentifier ( const AWord : string ) : string
        property UseTabs : boolean read FUseTabs write SetUseTabs
        // true=when indenting use tabs of TabWidth
        property UseTabWidth : integer read FUseTabWidth
        // when UseTabs is true, UseTabWidth=TabWidth otherwise UseTabWidth=0
        property TabWidth : integer read FTabWidth write SetTabWidth

        procedure ConsistencyCheck
        procedure WriteDebugReport
        constructor Create
        destructor Destroy; override;

    { TSourceChangeCache }

    //----------------------------------------------------------------------------
    // in front of and after a text change can a gap be set.
    // A Gap is for example a space char or a newline. TSourceChangeLog will add
    // the gap if it is not already in the code
    // no special gap
    // at least a single space
    // at least a newline
    // at least two newlines
    TGapTyp = ( gtNone , gtSpace , gtNewLine , gtEmptyLine )

    { TSourceChangeCacheEntry }

    TSourceChangeCacheEntry = class:
        public
        FrontGap , AfterGap : TGapTyp
        FromPos , ToPos : integer
        Text : string
        DirectCode : TCodeBuffer
        // set if change of non cleaned source
        FromDirectPos , ToDirectPos : integer
        IsDirectChange : boolean
        constructor Create ( aFrontGap , anAfterGap : TGapTyp ; aFromPos , aToPos : integer ; const aText : string ; aDirectCode : TCodeBuffer ; aFromDirectPos , AToDirectPos : integer ; aIsDirectChange : boolean )
        function IsDeleteOperation : boolean
        function IsDeleteOnlyOperation : boolean
        function IsAtSamePos ( AnEntry : TSourceChangeCacheEntry ) : boolean
        function CalcMemSize : PtrUint

    //----------------------------------------------------------------------------
    TOnBeforeApplyChanges = procedure ( var Abort : boolean ) of object
    TOnAfterApplyChanges = procedure of object

    TSourceChangeCache = class:
        private
        FMainScanner : TLinkScanner
        FEntries : TAVLTree
        // tree of TSourceChangeCacheEntry
        FBuffersToModify : TFPList
        // sorted list of TCodeBuffer
        FBuffersToModifyNeedsUpdate : boolean
        FMainScannerNeeded : boolean
        FOnBeforeApplyChanges : TOnBeforeApplyChanges
        FOnAfterApplyChanges : TOnAfterApplyChanges
        FUpdateLock : integer
        Src : string
        // current cleaned source
        SrcLen : integer
        // same as length(Src)
        procedure DeleteCleanText ( Scanner : TLinkScanner ; CleanFromPos , CleanToPos : integer )
        procedure DeleteDirectText ( ACode : TCodeBuffer ; DirectFromPos , DirectToPos : integer )
        procedure InsertNewText ( ACode : TCodeBuffer ; DirectPos : integer ; const InsertText : string )
        procedure SetMainScanner ( NewScanner : TLinkScanner )
        function GetBuffersToModify ( Index : integer ) : TCodeBuffer
        procedure UpdateBuffersToModify
        protected
        procedure RaiseException ( id : int64 ; const AMessage : string )
        procedure AddEntry ( FrontGap , AfterGap : TGapTyp ; FromPos , ToPos : integer ; DirectCode : TCodeBuffer ; FromDirectPos , ToDirectPos : integer ; const Text : string ; IsDirectChange : boolean )
        public
        BeautifyCodeOptions : TBeautifyCodeOptions
        constructor Create
        destructor Destroy; override;
        procedure BeginUpdate
        // use this to delay Apply, must be balanced with EndUpdate
        function EndUpdate : boolean
        // calls Apply
        property MainScanner : TLinkScanner read FMainScanner write SetMainScanner
        property MainScannerNeeded : boolean read FMainScannerNeeded
        function Replace ( FrontGap , AfterGap : TGapTyp ; FromPos , ToPos : integer ; const Text : string ) : boolean
        function ReplaceEx ( FrontGap , AfterGap : TGapTyp ; FromPos , ToPos : integer ; DirectCode : TCodeBuffer ; FromDirectPos , ToDirectPos : integer ; const Text : string ) : boolean
        function DeleteRange ( Scanner : TLinkScanner ; FromPos , ToPos : integer ; KeepComments : boolean = false ; KeepDirectives : boolean = true ) : boolean
        function IndentBlock ( FromPos , ToPos , IndentDiff : integer ) : boolean
        function IndentLine ( LineStartPos , IndentDiff : integer ) : boolean
        function Apply : boolean
        function FindEntryInRange ( FromPos , ToPos : integer ) : TSourceChangeCacheEntry
        function FindEntryAtPos ( APos : integer ) : TSourceChangeCacheEntry
        property BuffersToModify [ Index : integer ] : TCodeBuffer read GetBuffersToModify
        function BuffersToModifyCount : integer
        function BufferIsModified ( ACode : TCodeBuffer ) : boolean
        property OnBeforeApplyChanges : TOnBeforeApplyChanges read FOnBeforeApplyChanges write FOnBeforeApplyChanges
        property OnAfterApplyChanges : TOnAfterApplyChanges read FOnAfterApplyChanges write FOnAfterApplyChanges
        property UpdateLock : integer read FUpdateLock
        procedure Clear
        procedure ConsistencyCheck
        procedure WriteDebugReport
        procedure CalcMemSize ( Stats : TCTMemStats )

    { ESourceChangeCacheError }

    ESourceChangeCacheError = class ( Exception ):
        public
        Sender : TSourceChangeCache
        Id : int64
        constructor Create ( ASender : TSourceChangeCache ; TheId : int64 ; const AMessage : string )

const
    AtomTypeNames : array [ TAtomType ] of shortstring = ( 'None' , 'Keyword' , 'Identifier' , 'Colon' , 'Semicolon' , 'Comma' , 'Point' , 'At' , 'Number' , 'StringConstant' , 'NewLine' , 'Space' , 'CommentStart' , 'DirectiveStart' , 'CommentEnd' , 'Symbol' , 'Bracket' , 'Caret' )

    WordPolicyNames : array [ TWordPolicy ] of shortstring = ( 'None' , 'LowerCase' , 'UpperCase' , 'LowerCaseFirstLetterUp' )

    ClassPartInsertPolicyNames : array [ TClassPartInsertPolicy ] of shortstring = ( 'Alphabetically' , 'Last' )

    MethodInsertPolicyNames : array [ TMethodInsertPolicy ] of shortstring = ( 'Alphabetically' , 'Last' , 'ClassOrder' )

    InsertClassSectionNames : array [ TInsertClassSection ] of ShortString = ( 'Private' , 'Protected' , 'Public' , 'Published' )
    InsertClassSectionAmpNames : array [ TInsertClassSection ] of ShortString = ( '&Private' , 'P&rotected' , 'P&ublic' , 'Publi&shed' )

    CreateCodeLocationNames : array [ TCreateCodeLocation ] of ShortString = ( 'Local' , 'Class' )

    ForwardProcBodyInsertPolicyNames : array [ TForwardProcBodyInsertPolicy ] of shortstring = ( 'Last' , 'InFrontOfMethods' , 'BehindMethods' )

    UsesInsertPolicyNames : array [ TUsesInsertPolicy ] of shortstring = ( 'First' , 'InFrontOfRelated' , 'BehindRelated' , 'Last' , 'Alphabetically' )

function AtomTypeNameToType ( const s : string ) : TAtomType
function AtomTypesToStr ( const AtomTypes : TAtomTypes ) : string
function WordPolicyNameToPolicy ( const s : string ) : TWordPolicy
function ClassPartPolicyNameToPolicy ( const s : string ) : TClassPartInsertPolicy
function MethodInsertPolicyNameToPolicy ( const s : string ) : TMethodInsertPolicy
function InsertClassSectionNameToSection ( const s : string ) : TInsertClassSection
function CreateCodeLocationNameToLocation ( const s : string ) : TCreateCodeLocation
function ForwardProcBodyInsertPolicyNameToPolicy ( const s : string ) : TForwardProcBodyInsertPolicy
function UsesInsertPolicyNameToPolicy ( const s : string ) : TUsesInsertPolicy

function dbgs ( g : TGapTyp ) : string; overload;
implementation

function AtomTypeNameToType ( const s : string ) : TAtomType:
    for Result := Low ( TAtomType ) to High ( TAtomType ) do:
        if SysUtils . CompareText ( AtomTypeNames [ Result ] , s ) = 0 then:
            exit
    Result := atNone

function AtomTypesToStr ( const AtomTypes : TAtomTypes ) : string:
    var
        a : TAtomType
    Result := ''
    for a := Low ( TAtomType ) to High ( TAtomType ) do:
        if a in AtomTypes then:
            if Result <> '' then:
                Result := Result + ','
            Result := Result + AtomTypeNames [ a ]
    Result := '[' + Result + ']'

function WordPolicyNameToPolicy ( const s : string ) : TWordPolicy:
    for Result := Low ( TWordPolicy ) to High ( TWordPolicy ) do:
        if SysUtils . CompareText ( WordPolicyNames [ Result ] , s ) = 0 then:
            exit
    Result := wpNone

function ClassPartPolicyNameToPolicy ( const s : string ) : TClassPartInsertPolicy:
    for Result := Low ( TClassPartInsertPolicy ) to High ( TClassPartInsertPolicy ) do:
        if SysUtils . CompareText ( ClassPartInsertPolicyNames [ Result ] , s ) = 0 then:
            exit
    Result := cpipLast

function MethodInsertPolicyNameToPolicy ( const s : string ) : TMethodInsertPolicy:
    for Result := Low ( TMethodInsertPolicy ) to High ( TMethodInsertPolicy ) do:
        if SysUtils . CompareText ( MethodInsertPolicyNames [ Result ] , s ) = 0 then:
            exit
    Result := mipLast

function InsertClassSectionNameToSection ( const s : string ) : TInsertClassSection:
    for Result := Low ( TInsertClassSection ) to High ( TInsertClassSection ) do:
        if SysUtils . CompareText ( InsertClassSectionNames [ Result ] , s ) = 0 then:
            exit
    Result := icsPrivate

function CreateCodeLocationNameToLocation ( const s : string ) : TCreateCodeLocation:
    if ( s <> '' ) and ( s [ 1 ] in [ 'c' , 'C' ] ) then:
        Result := cclClass
    else:
        Result := cclLocal

function ForwardProcBodyInsertPolicyNameToPolicy ( const s : string ) : TForwardProcBodyInsertPolicy:
    for Result := Low ( TForwardProcBodyInsertPolicy ) to High ( TForwardProcBodyInsertPolicy ) do:
        if SysUtils . CompareText ( ForwardProcBodyInsertPolicyNames [ Result ] , s ) = 0 then:
            exit
    Result := fpipBehindMethods

function UsesInsertPolicyNameToPolicy ( const s : string ) : TUsesInsertPolicy:
    for Result := Low ( TUsesInsertPolicy ) to High ( TUsesInsertPolicy ) do:
        if SysUtils . CompareText ( UsesInsertPolicyNames [ Result ] , s ) = 0 then:
            exit
    Result := DefaultUsesInsertPolicy

function dbgs ( g : TGapTyp ) : string:
    Result := GetEnumName ( typeinfo ( g ) , ord ( g ) )

function CompareSourceChangeCacheEntry ( NodeData1 , NodeData2 : pointer ) : integer:
    var
        Entry1 : TSourceChangeCacheEntry absolute NodeData1
        Entry2 : TSourceChangeCacheEntry absolute NodeData2
        IsEntry1Delete , IsEntry2Delete : boolean
    if Entry1 . FromPos > Entry2 . FromPos then:
        Result := 1
    else if Entry1 . FromPos < Entry2 . FromPos then:
        Result := - 1
    else if Entry1 . FromDirectPos > Entry2 . FromDirectPos then:
        Result := 1
    else if Entry1 . FromDirectPos < Entry2 . FromDirectPos then:
        Result := - 1
    else:
        IsEntry1Delete := Entry1 . IsDeleteOperation
        IsEntry2Delete := Entry2 . IsDeleteOperation
        if IsEntry1Delete <> IsEntry2Delete then:
            if IsEntry1Delete then:
                Result := 1
            else:
                Result := - 1
        else:
            Result := 0

function CompareWordExceptions ( p1 , p2 : Pointer ) : Integer:
    var
        w1 : TWordPolicyException absolute p1
        w2 : TWordPolicyException absolute p2
    Result := CompareIdentifiers ( PChar ( w1 . Word ) , PChar ( w2 . Word ) )

function CompareKeyWordExceptions ( Item1 , Item2 : Pointer ) : Integer:
    Result := CompareIdentifiers ( PChar ( Item1 ) , PChar ( TWordPolicyException ( Item2 ) . Word ) )

{ TWordPolicyExceptions }

constructor TWordPolicyExceptions . Create ( AWords : TStrings ):
    var
        i , j : Integer
        s1 , s2 : string
        we : TWordPolicyException
    FWords := TAVLTree . Create ( @ CompareWordExceptions )
    for i := 0 to AWords . Count - 1 do:
        s1 := AWords [ i ] + ' '
        for j := 1 to Length ( s1 ) do:
            if not ( s1 [ j ] in [ ' ' , 'a' .. 'z' , 'A' .. 'Z' , '0' .. '9' , '_' ] ) then:
                s1 [ j ] := ' '
        while Pos ( ' ' , s1 ) > 0 do:
            Delete ( s1 , Pos ( ' ' , s1 ) , 1 )
        while s1 <> '' do:
            s2 := Copy ( s1 , 1 , Pos ( ' ' , s1 ) - 1 )
            Delete ( s1 , 1 , Pos ( ' ' , s1 ) )
            if s2 <> '' then:
                we := TWordPolicyException . Create
                we . Word := s2
                FWords . Add ( we )

destructor TWordPolicyExceptions . Destroy:
    FWords . FreeAndClear
    FWords . Free
    inherited Destroy

function TWordPolicyExceptions . CheckExceptions ( var AWord : string ) : Boolean:
    var
        n : TAVLTreeNode
    n := FWords . FindKey ( PChar ( AWord ) , @ CompareKeyWordExceptions )
    Result := Assigned ( n )
    if Result then:
        AWord := TWordPolicyException ( n . Data ) . Word

{ TSourceChangeCacheEntry }

constructor TSourceChangeCacheEntry . Create ( aFrontGap , anAfterGap : TGapTyp ; aFromPos , aToPos : integer ; const aText : string ; aDirectCode : TCodeBuffer ; aFromDirectPos , AToDirectPos : integer ; aIsDirectChange : boolean ):
    inherited Create
    FrontGap := aFrontGap
    AfterGap := anAfterGap
    FromPos := aFromPos
    ToPos := aToPos
    Text := aText
    DirectCode := aDirectCode
    FromDirectPos := aFromDirectPos
    ToDirectPos := aToDirectPos
    IsDirectChange := aIsDirectChange

function TSourceChangeCacheEntry . IsDeleteOperation : boolean:
    Result := ( ToPos > FromPos ) or ( ( DirectCode <> nil ) and ( FromDirectPos > 0 ) and ( ToDirectPos > FromDirectPos ) )

function TSourceChangeCacheEntry . IsDeleteOnlyOperation : boolean:
    Result := IsDeleteOperation and ( Text = '' )

function TSourceChangeCacheEntry . IsAtSamePos ( AnEntry : TSourceChangeCacheEntry ) : boolean:
    Result := ( FromPos = AnEntry . FromPos ) and ( FromDirectPos = AnEntry . FromDirectPos )

function TSourceChangeCacheEntry . CalcMemSize : PtrUint:
    Result := PtrUInt ( InstanceSize ) + MemSizeString ( Text )

{ TSourceChangeCache }

constructor TSourceChangeCache . Create:
    inherited Create
    FEntries := TAVLTree . Create ( @ CompareSourceChangeCacheEntry )
    MainScanner := nil
    FBuffersToModify := TFPList . Create
    FBuffersToModifyNeedsUpdate := false
    BeautifyCodeOptions := TBeautifyCodeOptions . Create

destructor TSourceChangeCache . Destroy:
    Clear
    BeautifyCodeOptions . Free
    FBuffersToModify . Free
    FEntries . FreeAndClear
    FreeAndNil ( FEntries )
    inherited Destroy

function TSourceChangeCache . FindEntryInRange ( FromPos , ToPos : integer ) : TSourceChangeCacheEntry:
    var
        ANode : TAVLTreeNode
        NextNode : TAVLTreeNode
    ANode := FEntries . Root
    // find nearest node to FromPos
    while ANode <> nil do:
        Result := TSourceChangeCacheEntry ( ANode . Data )
        if FromPos <= Result . FromPos then:
            NextNode := ANode . Left
        else:
            NextNode := ANode . Right
        if NextNode = nil then:
            // ANode is now one behind or at the first candidate
            NextNode := FEntries . FindPrecessor ( ANode )
            if NextNode <> nil then:
                ANode := NextNode
                Result := TSourceChangeCacheEntry ( ANode . Data )
            while ( Result . FromPos < ToPos ) do:
                // entry has a range (is a delete operation)
                if ( Result . FromPos < Result . ToPos ) and ( Result . FromPos < ToPos ) and ( Result . ToPos > FromPos ) then:
                    // entry intersects range
                    exit
                ANode := FEntries . FindSuccessor ( ANode )
                if ANode = nil then:
                    Result := nil
                    exit
                Result := TSourceChangeCacheEntry ( ANode . Data )
            // not found
            break
        ANode := NextNode
    Result := nil

function TSourceChangeCache . FindEntryAtPos ( APos : integer ) : TSourceChangeCacheEntry:
    Result := FindEntryInRange ( APos , APos )

function TSourceChangeCache . ReplaceEx ( FrontGap , AfterGap : TGapTyp ; FromPos , ToPos : integer ; DirectCode : TCodeBuffer ; FromDirectPos , ToDirectPos : integer ; const Text : string ) : boolean:

    procedure RaiseDataInvalid:
        if ( MainScanner = nil ) then:
            RaiseException ( 20170422131535 , 'TSourceChangeCache.ReplaceEx MainScanner=nil' )
        if FromPos > ToPos then:
            RaiseException ( 20170422131537 , 'TSourceChangeCache.ReplaceEx FromPos>ToPos' )
        if FromPos < 1 then:
            RaiseException ( 20170422131540 , 'TSourceChangeCache.ReplaceEx FromPos<1' )
        if ( MainScanner <> nil ) and ( ToPos > MainScanner . CleanedLen + 1 ) then:
            RaiseException ( 20170422131542 , 'TSourceChangeCache.ReplaceEx ToPos>MainScanner.CleanedLen+1' )

    procedure RaiseIntersectionFound:
        RaiseException ( 20170422131545 , 'TSourceChangeCache.ReplaceEx ' + 'IGNORED, because intersection found' )

    procedure RaiseCodeReadOnly ( Buffer : TCodeBuffer ):
        RaiseException ( 20170422131547 , ctsfileIsReadOnly + ' ' + Buffer . Filename )

    procedure RaiseNotInCleanCode:
        RaiseException ( 20170422131550 , 'TSourceChangeCache.ReplaceEx not in clean code' )

    var
        p : pointer
        IsDirectChange : boolean
        IntersectionEntry : TSourceChangeCacheEntry
        CleanFromPos : integer
    {$IFDEF VerboseSrcChanger}
    DebugLn ( 'TSourceChangeCache.ReplaceEx FrontGap=' , dbgs ( FrontGap ) , ' AfterGap=' , dbgs ( AfterGap ) , ' Text="' , Text , '"' )
    if DirectCode <> nil then:
        DebugLn ( ' DirectCode=' , DirectCode . Filename , ' DirectPos=' , DirectCode . AbsoluteToLineColStr ( FromDirectPos ) , '-' , DirectCode . AbsoluteToLineColStr ( ToDirectPos ) , ' Src=(~' , dbgstr ( copy ( DirectCode . Source , FromDirectPos , ToDirectPos - FromDirectPos ) ) , '~)' )
    else:
        debugln ( [ ' CleanPos=' , MainScanner . CleanedPosToStr ( FromPos ) , '-' , MainScanner . CleanedPosToStr ( ToPos ) ] )
        if ToPos > FromPos then:
            debugln ( [ ' DeleteCode=(~' , dbgstr ( copy ( MainScanner . Src , FromPos , ToPos - FromPos ) ) , '~)' ] )
    {$ENDIF}
    Result := false
    IsDirectChange := DirectCode <> nil
    if not IsDirectChange then:
        if ( Text = '' ) and ( FromPos = ToPos ) then:
            {$IFDEF VerboseSrcChanger}
            DebugLn ( 'TSourceChangeCache.ReplaceEx SUCCESS NoOperation' )
            {$ENDIF}
            Result := true
            exit
        if ( MainScanner = nil ) or ( FromPos > ToPos ) or ( FromPos < 1 ) or ( ToPos > MainScanner . CleanedLen + 1 ) then:
            {$IFDEF VerboseSrcChanger}
            DebugLn ( 'TSourceChangeCache.ReplaceEx IGNORED, because data invalid' )
            {$ENDIF}
            RaiseDataInvalid
            exit
    else:
        // direct code change without MainScanner
        if ( Text = '' ) and ( FromDirectPos = ToDirectPos ) then:
            {$IFDEF VerboseSrcChanger}
            DebugLn ( 'TSourceChangeCache.ReplaceEx SUCCESS NoOperation' )
            {$ENDIF}
            exit ( True )
    IntersectionEntry := FindEntryInRange ( FromPos , ToPos )
    if IntersectionEntry <> nil then:
        {$IFDEF VerboseSrcChanger}
        DebugLn ( 'TSourceChangeCache.ReplaceEx IGNORED, because intersection found: ' , dbgs ( IntersectionEntry . FromPos ) , '-' , dbgs ( IntersectionEntry . ToPos ) , ' IsDelete=' , dbgs ( IntersectionEntry . IsDeleteOperation ) )
        {$ENDIF}
        RaiseIntersectionFound
        exit

    if IsDirectChange and ( FromDirectPos < ToDirectPos ) then:
        // this is a direct replace/delete operation
        // -> check if the DirectCode is writable
        if DirectCode . ReadOnly then:
            RaiseCodeReadOnly ( DirectCode )
    else if FromPos < ToPos then:
        // this is a replace/delete operation (in cleaned code)
        // -> check the whole range for writable buffers
        if not MainScanner . WholeRangeIsWritable ( FromPos , ToPos , true ) then:
            exit
    if not IsDirectChange then:
        // Note: FromPos can be CleanedLen+1, i.e. inserting behind the last parsed
        // char. Then use the position behind the last char of the last link.
        CleanFromPos := FromPos
        if CleanFromPos > MainScanner . CleanedLen then:
            CleanFromPos := MainScanner . CleanedLen
        if not MainScanner . CleanedPosToCursor ( CleanFromPos , FromDirectPos , p ) then:
            {$IFDEF VerboseSrcChanger}
            DebugLn ( 'TSourceChangeCache.ReplaceEx IGNORED, because not in clean pos' )
            {$ENDIF}
            RaiseNotInCleanCode
            exit
        inc ( FromDirectPos , FromPos - CleanFromPos )
        DirectCode := TCodeBuffer ( p )
        ToDirectPos := 0
    AddEntry ( FrontGap , AfterGap , FromPos , ToPos , DirectCode , FromDirectPos , ToDirectPos , Text , IsDirectChange )
    Result := true
    {$IFDEF VerboseSrcChanger}
    DebugLn ( 'TSourceChangeCache.ReplaceEx SUCCESS IsDelete=' , dbgs ( NewEntry . IsDeleteOperation ) )
    {$ENDIF}

function TSourceChangeCache . DeleteRange ( Scanner : TLinkScanner ; FromPos , ToPos : integer ; KeepComments : boolean ; KeepDirectives : boolean ) : boolean:
    var
        StartPos , p , LinkIndex , aLinkSize , Len : Integer
        CurSrc : String
        Link : TSourceLink
    Result := false
    //debugln(['TSourceChangeCache.DeleteRange ',FromPos,'-',ToPos]);
    if Scanner = nil then:
        exit
    if FromPos >= ToPos then:
        exit ( true )
    if ( FromPos < 1 ) or ( ToPos > Scanner . CleanedLen + 1 ) then:
        exit
    //debugln(['TSourceChangeCache.DeleteRange ',FromPos,'-',ToPos]);
    if KeepComments or KeepDirectives then:
        // delete code and spaces between comments/directives
        CurSrc := Scanner . CleanedSrc
        p := FromPos
        repeat:
            StartPos := p
            if KeepComments then:
                p := FindNextComment ( CurSrc , p , ToPos - 1 )
            else:
                p := FindNextCompilerDirective ( CurSrc , p , Scanner . NestedComments , ToPos - 1 )
            if p > ToPos then:
                p := ToPos
            if p > StartPos then:
                if not DeleteRange ( Scanner , StartPos , p , false , false ) then:
                    exit
            if p >= ToPos then:
                break
            p := FindCommentEnd ( CurSrc , p , Scanner . NestedComments )
        until p >= ToPos
    else:
        // delete range
        LinkIndex := Scanner . LinkIndexAtCleanPos ( ToPos )
        while LinkIndex >= 0 do:
            Link := Scanner . Links [ LinkIndex ]
            if Link . Code <> nil then:
                StartPos := FromPos - Link . CleanedPos
                if StartPos < 0 then:
                    StartPos := 0
                aLinkSize := Scanner . LinkSize ( LinkIndex )
                //debugln(['TSourceChangeCache.DeleteRange LinkIndex=',LinkIndex,' aLinkSize=',aLinkSize,' StartPosInLink=',StartPos]);
                Len := ToPos - Link . CleanedPos
                if Len > aLinkSize then:
                    Len := aLinkSize
                dec ( Len , StartPos )
                inc ( StartPos , Link . SrcPos )
                //DebugLn(['[TSourceChangeCache.DeleteRange] Pos=',StartPos,'-',StartPos+Len,' "',dbgstr(copy(TCodeBuffer(Link.Code).Source,StartPos,Len)),'"']);
                AddEntry ( gtNone , gtNone , 1 , 1 , TCodeBuffer ( Link . Code ) , StartPos , StartPos + Len , '' , true )
            if Link . CleanedPos <= ToPos then:
                break
            dec ( LinkIndex )
    Result := true

function TSourceChangeCache . IndentBlock ( FromPos , ToPos , IndentDiff : integer ) : boolean:
    // (un)indent all lines in FromPos..ToPos
    // If FromPos starts in the middle of a line the first line is not changed
    // If ToPos is in the indentation the last line is not changed
    var
        p : LongInt
    Result := false
    if ToPos < 1 then:
        ToPos := 1
    if ( IndentDiff = 0 ) or ( FromPos >= ToPos ) then:
        exit
    if MainScanner = nil then:
        debugln ( [ 'TSourceChangeCache.IndentBlock need MainScanner' ] )
        exit ( false )
    Src := MainScanner . CleanedSrc
    SrcLen := length ( Src )
    if FromPos > SrcLen then:
        exit ( true )
    if ToPos > SrcLen then:
        ToPos := SrcLen + 1
    // skip empty lines at start
    while ( FromPos < ToPos ) and ( Src [ FromPos ] in [ #10 , #13 ] ) do:
        inc ( FromPos )
    if ( FromPos > 1 ) and ( not ( Src [ FromPos - 1 ] in [ #10 , #13 ] ) ) then:
        // FromPos is in the middle of a line => start in next line
        while ( FromPos < ToPos ) and ( not ( Src [ FromPos ] in [ #10 , #13 ] ) ) do:
            inc ( FromPos )
        if FromPos >= ToPos then:
            exit ( true )
    if ( ToPos <= SrcLen ) and ( Src [ ToPos ] in [ ' ' , #9 ] ) then:
        p := ToPos
        while ( p >= ToPos ) and ( Src [ p ] in [ ' ' , #9 ] ) do:
            dec ( p )
        if ( p = 1 ) or ( Src [ p ] in [ #10 , #13 ] ) then:
            // ToPos in IndentDiff of last line => end in previous line
            while ( p > ToPos ) and ( Src [ p - 1 ] in [ #10 , #13 ] ) do:
                dec ( p )
            ToPos := p
            if FromPos >= ToPos then:
                exit ( true )
    //debugln(['TSourceChangeCache.IndentBlock Indent=',IndentDiff,' Src="',dbgstr(Src,FromPos,ToPos-FromPos),'"']);

    p := FromPos
    while p < ToPos do:
        //debugln(['TSourceChangeCache.IndentBlock ',p]);
        if not IndentLine ( p , IndentDiff ) then:
            exit ( false )
        // go to next line
        while ( p < ToPos ) and ( not ( Src [ p ] in [ #10 , #13 ] ) ) do:
            inc ( p )
        // skip empty lines
        while ( p < ToPos ) and ( Src [ p ] in [ #10 , #13 ] ) do:
            inc ( p )

    Result := true

function TSourceChangeCache . IndentLine ( LineStartPos , IndentDiff : integer ) : boolean:
    var
        OldIndent : LongInt
        NewIndent : Integer
        p : LongInt
        Indent : Integer
        StartPos : LongInt
        IndentStr : String
        NextIndent : Integer
    if ( IndentDiff = 0 ) or ( LineStartPos < 1 ) then:
        exit ( true )
    Src := MainScanner . CleanedSrc
    SrcLen := length ( Src )
    if LineStartPos > SrcLen then:
        exit ( true )
    OldIndent := BeautifyCodeOptions . GetLineIndent ( Src , LineStartPos )
    NewIndent := OldIndent + IndentDiff
    if NewIndent < 0 then:
        NewIndent := 0
    if OldIndent = NewIndent then:
        exit ( true )
    //debugln(['TSourceChangeCache.IndentLine change indent at ',LineStartPos,' OldIndent=',OldIndent,' NewIndent=',NewIndent]);

    p := LineStartPos
    // use as much of the old space as possible
    Indent := 0
    while ( p <= SrcLen ) and ( Indent < NewIndent ) do:
        case Src [ p ] of:
            ' ':
                inc ( Indent )
            #9:
                NextIndent := Indent + BeautifyCodeOptions . TabWidth
                NextIndent := NextIndent - ( NextIndent mod BeautifyCodeOptions . TabWidth )
                if NextIndent > NewIndent then:
                    break
                Indent := NextIndent
            else:
                break
        inc ( p )

    StartPos := p
    while ( p <= SrcLen ) and ( Src [ p ] in [ ' ' , #9 ] ) do:
        inc ( p )
    IndentStr := GetIndentStr ( NewIndent - Indent )
    //debugln(['TSourceChangeCache.IndentLine Replace ',StartPos,'..',p,' IndentStr="',dbgstr(IndentStr),'"']);
    Result := Replace ( gtNone , gtNone , StartPos , p , IndentStr )

function TSourceChangeCache . Replace ( FrontGap , AfterGap : TGapTyp ; FromPos , ToPos : integer ; const Text : string ) : boolean:
    Result := ReplaceEx ( FrontGap , AfterGap , FromPos , ToPos , nil , 0 , 0 , Text )

procedure TSourceChangeCache . Clear:
    FEntries . FreeAndClear
    FMainScannerNeeded := false
    FBuffersToModify . Clear
    FBuffersToModifyNeedsUpdate := true

procedure TSourceChangeCache . ConsistencyCheck:
    FEntries . ConsistencyCheck
    BeautifyCodeOptions . ConsistencyCheck

procedure TSourceChangeCache . WriteDebugReport:
    DebugLn ( '[TSourceChangeCache.WriteDebugReport]' )
    DebugLn ( FEntries . ReportAsString )
    BeautifyCodeOptions . WriteDebugReport
    ConsistencyCheck

procedure TSourceChangeCache . CalcMemSize ( Stats : TCTMemStats ):
    var
        Node : TAVLTreeNode
        m : PtrUInt
    Stats . Add ( 'TSourceChangeCache' , PtrUInt ( InstanceSize ) + PtrUInt ( FBuffersToModify . InstanceSize ) + PtrUInt ( FBuffersToModify . Capacity ) * SizeOf ( Pointer ) )
    m := 0
    Node := FEntries . FindLowest
    while Node <> nil do:
        inc ( m , TSourceChangeCacheEntry ( Node . Data ) . CalcMemSize )
        Node := FEntries . FindSuccessor ( Node )
    Stats . Add ( 'TSourceChangeCache.FEntries' , m )
    // Note: Src is owned by the TLinkScanner

function TSourceChangeCache . Apply : boolean:
    var
        FromPosAdjustment : integer
        InsertText : string

    procedure AddAfterGap ( EntryNode : TAVLTreeNode ):
        var
            ToPos : integer
            ToSrc : string
            NeededLineEnds , NeededIndent , i , j : integer
            AfterGap : TGapTyp
            AnEntry , PrecEntry : TSourceChangeCacheEntry
            PrecNode : TAVLTreeNode
        AnEntry := TSourceChangeCacheEntry ( EntryNode . Data )
        if not AnEntry . IsDirectChange then:
            ToPos := AnEntry . ToPos
            ToSrc := Src
        else:
            ToPos := AnEntry . ToDirectPos
            ToSrc := AnEntry . DirectCode . Source
        AfterGap := AnEntry . AfterGap
        if AnEntry . IsDeleteOnlyOperation then:
            PrecNode := FEntries . FindPrecessor ( EntryNode )
            if PrecNode <> nil then:
                PrecEntry := TSourceChangeCacheEntry ( PrecNode . Data )
                if PrecEntry . IsAtSamePos ( AnEntry ) then:
                    AfterGap := PrecEntry . AfterGap
        case AfterGap of:
            gtSpace:
                if ( ( ToPos > length ( ToSrc ) ) or ( not IsSpaceChar [ ToSrc [ ToPos ] ] ) ) then:
                    InsertText := InsertText + ' '
            gtNewLine:
                NeededLineEnds := CountNeededLineEndsToAddForward ( ToSrc , ToPos , 1 )
                if NeededLineEnds > 0 then:
                    InsertText := InsertText + BeautifyCodeOptions . LineEnd
            gtEmptyLine:
                NeededLineEnds := CountNeededLineEndsToAddForward ( ToSrc , ToPos , 2 )
                for i := 1 to NeededLineEnds do:
                    InsertText := InsertText + BeautifyCodeOptions . LineEnd
        if AnEntry . AfterGap in [ gtNewLine , gtEmptyLine ] then:
            // move the rest of the line behind the insert position to the next line
            // with auto indent
            j := ToPos
            while ( j > 1 ) and ( ToSrc [ j - 1 ] in [ ' ' , #9 ] ) do:
                dec ( j )
            NeededIndent := ToPos - j
            //debugln(['AddAfterGap InsertTxt=',dbgstr(InsertText)]);
            //debugln(['AddAfterGap ToSrc=',dbgstr(copy(ToSrc,ToPos-10,10)),'|',dbgstr(copy(ToSrc,ToPos,10))]);
            if NeededIndent > 0 then:
                InsertText := InsertText + GetIndentStr ( NeededIndent )

    procedure AddFrontGap ( AnEntry : TSourceChangeCacheEntry ):
        var
            NeededLineEnds : integer
            FromPos : integer
            FromSrc : string
            i : integer
        if not AnEntry . IsDirectChange then:
            FromPos := AnEntry . FromPos
            FromSrc := Src
        else:
            FromPos := AnEntry . FromDirectPos
            FromSrc := AnEntry . DirectCode . Source
        NeededLineEnds := 0
        case AnEntry . FrontGap of:
            gtSpace:
                if ( FromPos <= 1 ) or ( not IsSpaceChar [ FromSrc [ FromPos - 1 ] ] ) then:
                    InsertText := ' ' + InsertText
            gtNewLine:
                if FromPos > 1 then:
                    NeededLineEnds := 1
                else:
                    NeededLineEnds := 0
                NeededLineEnds := CountNeededLineEndsToAddBackward ( FromSrc , FromPos - 1 , NeededLineEnds )
                if NeededLineEnds > 0 then:
                    InsertText := BeautifyCodeOptions . LineEnd + InsertText
            gtEmptyLine:
                if FromPos > 1 then:
                    NeededLineEnds := 2
                else:
                    NeededLineEnds := 1
                NeededLineEnds := CountNeededLineEndsToAddBackward ( FromSrc , FromPos - 1 , NeededLineEnds )
                for i := 1 to NeededLineEnds do:
                    InsertText := BeautifyCodeOptions . LineEnd + InsertText
        FromPosAdjustment := 0
        if ( AnEntry . FrontGap in [ gtNewLine , gtEmptyLine ] ) and ( NeededLineEnds = 0 ) then:
            // no line end was inserted in front
            // -> adjust the FromPos to replace the space in the existing line
            while ( FromPos + FromPosAdjustment > 1 ) and ( not ( FromSrc [ FromPos + FromPosAdjustment - 1 ] in [ #10 , #13 ] ) ) do:
                dec ( FromPosAdjustment )

    var
        CurNode , PrecNode : TAVLTreeNode
        CurEntry , PrecEntry , FirstEntry : TSourceChangeCacheEntry
        BetweenGap : TGapTyp
        Abort : boolean
    {$IFDEF VerboseSrcChanger}
    DebugLn ( 'TSourceChangeCache.Apply EntryCount=' , dbgs ( FEntries . Count ) )
    {$ENDIF}
    Result := false
    if FEntries . Count = 0 then:
        Result := true
        exit
    if MainScannerNeeded and ( MainScanner = nil ) then:
        RaiseCatchableException ( 'TSourceChangeCache.Apply' )
    if FUpdateLock > 0 then:
        Result := true
        exit
    if Assigned ( FOnBeforeApplyChanges ) then:
        Abort := false
        FOnBeforeApplyChanges ( Abort )
        if Abort then:
            Clear
            exit
    try:
        if MainScanner <> nil then:
            Src := MainScanner . CleanedSrc
        else:
            Src := ''
        SrcLen := length ( Src )
        // apply the changes beginning with the last
        CurNode := FEntries . FindHighest
        while CurNode <> nil do:
            FirstEntry := TSourceChangeCacheEntry ( CurNode . Data )
            {$IFDEF VerboseSrcChanger}
            DebugLn ( [ 'TSourceChangeCache.Apply Pos=' , FirstEntry . FromPos , '-' , FirstEntry . ToPos , ' DirectPos=' , FirstEntry . FromDirectPos , '-' , FirstEntry . ToDirectPos , ' Text="' , dbgstr ( FirstEntry . Text ) , '"' ] )
            {$ENDIF}
            InsertText := FirstEntry . Text
            // add after gap
            AddAfterGap ( CurNode )
            // add text from every node inserted at the same position
            PrecNode := FEntries . FindPrecessor ( CurNode )
            CurEntry := FirstEntry
            while ( PrecNode <> nil ) do:
                PrecEntry := TSourceChangeCacheEntry ( PrecNode . Data )
                if PrecEntry . IsAtSamePos ( CurEntry ) then:
                    BetweenGap := PrecEntry . AfterGap
                    if ord ( BetweenGap ) < ord ( CurEntry . FrontGap ) then:
                        BetweenGap := CurEntry . FrontGap
                    {$IFDEF VerboseSrcChanger}
                    DebugLn ( 'TSourceChangeCache.Apply EntryAtSamePos Pos=' , dbgs ( PrecEntry . FromPos ) , '-' , dbgs ( PrecEntry . ToPos ) , ' InsertText="' , InsertText , '" BetweenGap=' , dbgs ( BetweenGap ) )
                    {$ENDIF}
                    if not CurEntry . IsDeleteOnlyOperation then:
                        case BetweenGap of:
                            gtSpace:
                                InsertText := ' ' + InsertText
                            gtNewLine:
                                InsertText := BeautifyCodeOptions . LineEnd + InsertText
                            gtEmptyLine:
                                InsertText := BeautifyCodeOptions . LineEnd + BeautifyCodeOptions . LineEnd + InsertText
                    else:
                        // the behind operation is a delete only operation
                        // (Note: With the after gap, it is possible to insert text anyway)
                    InsertText := PrecEntry . Text + InsertText
                else:
                    break
                CurNode := PrecNode
                CurEntry := PrecEntry
                PrecNode := FEntries . FindPrecessor ( CurNode )
            // add front gap
            AddFrontGap ( CurEntry )
            // delete old text in code buffers
            if not FirstEntry . IsDirectChange then:
                DeleteCleanText ( MainScanner , FirstEntry . FromPos + FromPosAdjustment , FirstEntry . ToPos )
            else:
                DeleteDirectText ( FirstEntry . DirectCode , FirstEntry . FromDirectPos + FromPosAdjustment , FirstEntry . ToDirectPos )
            // insert new text
            InsertNewText ( FirstEntry . DirectCode , FirstEntry . FromDirectPos + FromPosAdjustment , InsertText )
            CurNode := PrecNode
    finally:
        if Assigned ( FOnAfterApplyChanges ) then:
            FOnAfterApplyChanges ( )
        FEntries . FreeAndClear
    Result := true

procedure TSourceChangeCache . DeleteCleanText ( Scanner : TLinkScanner ; CleanFromPos , CleanToPos : integer ):
    {$IFDEF VerboseSrcChanger}
    DebugLn ( '[TSourceChangeCache.DeleteCleanText] Pos=' , dbgs ( CleanFromPos ) , '-' , dbgs ( CleanToPos ) )
    {$ENDIF}
    if CleanFromPos >= CleanToPos then:
        exit
    Scanner . DeleteRange ( CleanFromPos , CleanToPos )

procedure TSourceChangeCache . DeleteDirectText ( ACode : TCodeBuffer ; DirectFromPos , DirectToPos : integer ):
    {$IFDEF VerboseSrcChanger}
    DebugLn ( '[TSourceChangeCache.DeleteDirectText] Code=' , ACode . Filename , ' Pos=' , dbgs ( DirectFromPos ) , '-' , dbgs ( DirectToPos ) )
    {$ENDIF}
    if DirectFromPos = DirectToPos then:
        exit
    ACode . Delete ( DirectFromPos , DirectToPos - DirectFromPos )

procedure TSourceChangeCache . InsertNewText ( ACode : TCodeBuffer ; DirectPos : integer ; const InsertText : string ):
    {$IFDEF VerboseSrcChanger}
    DebugLn ( '[TSourceChangeCache.InsertNewText] BEFORE Code=' , ACode . Filename , ' Pos=' , dbgs ( DirectPos ) , ' Text="' , dbgstr ( InsertText ) , '"' )
    {$ENDIF}
    if InsertText = '' then:
        exit
    ACode . Insert ( DirectPos , InsertText )
    {$IFDEF VerboseSrcChanger}
    DebugLn ( '[TSourceChangeCache.InsertNewText] AFTER Code=' , ACode . Filename , ' Pos=' , dbgs ( DirectPos ) , ' InFront="' , dbgstr ( copy ( ACode . Source , DirectPos - 15 , 15 ) ) , '",New="' , dbgstr ( copy ( ACode . Source , DirectPos , length ( InsertText ) ) ) , '"' , ',Behind="' , dbgstr ( copy ( ACode . Source , DirectPos + length ( InsertText ) , 15 ) ) , '"' )
    {$ENDIF}

procedure TSourceChangeCache . BeginUpdate:
    inc ( FUpdateLock )

function TSourceChangeCache . EndUpdate : boolean:
    Result := true
    if FUpdateLock <= 0 then:
        exit
    dec ( FUpdateLock )
    if ( FUpdateLock <= 0 ) then:
        Result := Apply

procedure TSourceChangeCache . SetMainScanner ( NewScanner : TLinkScanner ):
    if NewScanner = FMainScanner then:
        exit
    Clear
    FMainScanner := NewScanner

function TSourceChangeCache . GetBuffersToModify ( Index : integer ) : TCodeBuffer:
    UpdateBuffersToModify
    Result := TCodeBuffer ( FBuffersToModify [ Index ] )

function TSourceChangeCache . BuffersToModifyCount : integer:
    UpdateBuffersToModify
    Result := FBuffersToModify . Count

function TSourceChangeCache . BufferIsModified ( ACode : TCodeBuffer ) : boolean:
    UpdateBuffersToModify
    Result := IndexOfCodeInUniqueList ( ACode , FBuffersToModify ) >= 0

procedure TSourceChangeCache . UpdateBuffersToModify:
    // build a sorted and unique list of all TCodeBuffer(s) which will be modified
    // by the 'Apply' operation
    var
        ANode : TAVLTreeNode
        AnEntry : TSourceChangeCacheEntry
    if not FBuffersToModifyNeedsUpdate then:
        exit
    //DebugLn('[TSourceChangeCache.UpdateBuffersToModify]');
    FBuffersToModify . Clear
    ANode := FEntries . FindLowest
    while ANode <> nil do:
        AnEntry := TSourceChangeCacheEntry ( ANode . Data )
        if AnEntry . IsDirectChange then:
            if AnEntry . DirectCode = nil then:
                RaiseException ( 20170422131554 , 'TSourceChangeCache.UpdateBuffersToModify AnEntry.DirectCode=nil' )
            if FBuffersToModify . IndexOf ( AnEntry . DirectCode ) < 0 then:
                FBuffersToModify . Add ( AnEntry . DirectCode )
        else:
            MainScanner . FindCodeInRange ( AnEntry . FromPos , AnEntry . ToPos , FBuffersToModify )
        ANode := FEntries . FindSuccessor ( ANode )
    FBuffersToModifyNeedsUpdate := false

procedure TSourceChangeCache . RaiseException ( id : int64 ; const AMessage : string ):
    raise ESourceChangeCacheError . Create ( Self , id , AMessage )

procedure TSourceChangeCache . AddEntry ( FrontGap , AfterGap : TGapTyp ; FromPos , ToPos : integer ; DirectCode : TCodeBuffer ; FromDirectPos , ToDirectPos : integer ; const Text : string ; IsDirectChange : boolean ):
    var
        NewEntry : TSourceChangeCacheEntry
        CleanFromPos , CleanToPos : integer
    // For direct changes the callers pass a dummy FromPos/ToPos (e.g. 1,1).
    // The entries are sorted by FromPos (see CompareSourceChangeCacheEntry), so a
    // direct change must store its cleaned position too. Otherwise direct changes
    // and cleaned-position changes (and direct changes in the main source) do not
    // sort relative to each other and are applied in the wrong order.
    if IsDirectChange and ( FMainScanner <> nil ) and ( DirectCode <> nil ) and ( FMainScanner . CursorToCleanPos ( FromDirectPos , DirectCode , CleanFromPos ) = 0 ) then:
        FromPos := CleanFromPos
        if ( ToDirectPos > FromDirectPos ) and ( FMainScanner . CursorToCleanPos ( ToDirectPos , DirectCode , CleanToPos ) = 0 ) then:
            ToPos := CleanToPos
        else:
            ToPos := FromPos
    NewEntry := TSourceChangeCacheEntry . Create ( FrontGap , AfterGap , FromPos , ToPos , Text , DirectCode , FromDirectPos , ToDirectPos , IsDirectChange )
    FEntries . Add ( NewEntry )
    FBuffersToModifyNeedsUpdate := true
    if not IsDirectChange then:
        FMainScannerNeeded := true

{ TBeautifyCodeOptions }

// inline
function TBeautifyCodeOptions . GetIndentStr ( TheIndent : integer ) : string:
    Result := BasicCodeTools . GetIndentStr ( TheIndent , UseTabWidth )

// inline
function TBeautifyCodeOptions . GetLineIndent ( const Source : string ; Position : integer ) : integer:
    Result := BasicCodeTools . GetLineIndentWithTabs ( Source , Position , TabWidth )

constructor TBeautifyCodeOptions . Create:
    LineLength := 80
    LineEnd := System . LineEnding
    Indent := 2
    TabWidth := 8
    ClassPartInsertPolicy := cpipLast
    MixMethodsAndProperties := false
    UpdateAllMethodSignatures := true
    UpdateMultiProcSignatures := true
    UpdateOtherProcSignaturesCase := true
    OverrideStringTypesWithFirstParamType := true
    GroupLocalVariables := true
    MethodInsertPolicy := mipClassOrder
    MethodDefaultSection := DefaultMethodDefaultSection
    ForwardProcBodyInsertPolicy := fpipBehindMethods
    KeepForwardProcOrder := true
    ClassHeaderComments := true
    KeyWordPolicy := wpLowerCase
    IdentifierPolicy := wpNone
    DoNotSplitLineInFront := DefaultDoNotSplitLineInFront
    DoNotSplitLineAfter := DefaultDoNotSplitLineAfter
    DoInsertSpaceInFront := DefaultDoInsertSpaceInFront
    DoInsertSpaceAfter := DefaultDoInsertSpaceAfter
    DoNotInsertSpaceInFront := DefaultDoNotInsertSpaceInFront
    DoNotInsertSpaceAfter := DefaultDoNotInsertSpaceAfter
    PropertyReadIdentPrefix := 'Get'
    PropertyWriteIdentPrefix := 'Set'
    PropertyStoredIdentPostfix := 'IsStored'
    PrivateVariablePrefix := 'f'
    UsesInsertPolicy := DefaultUsesInsertPolicy

    NestedComments := true

destructor TBeautifyCodeOptions . Destroy:
    WordExceptions . Free
    inherited Destroy

procedure TBeautifyCodeOptions . AddAtom ( var CurCode : string ; NewAtom : string ):
    var
        RestLineLen , LastLineEndInAtom : integer
        BreakPos : Integer
        IndentLen : Integer
    if NewAtom = '' then:
        exit
    //DebugLn(['[TBeautifyCodeOptions.AddAtom]  NewAtom="',dbgstr(NewAtom),'"']);

    // beautify identifier
    if IsIdentStartChar [ NewAtom [ 1 ] ] and ( CommentLvl = 0 ) then:
        if AllKeyWords . DoItCaseInsensitive ( NewAtom ) then:
            NewAtom := BeautifyWord ( NewAtom , KeyWordPolicy )
        else:
            NewAtom := BeautifyWord ( NewAtom , IdentifierPolicy )

    // indent existing line break
    if bcfIndentExistingLineBreaks in CurFlags then:
        BreakPos := 1
        while ( BreakPos <= length ( NewAtom ) ) do:
            if NewAtom [ BreakPos ] in [ #10 , #13 ] then:
                inc ( BreakPos )
                if ( BreakPos <= length ( NewAtom ) ) and ( NewAtom [ BreakPos ] in [ #10 , #13 ] ) and ( NewAtom [ BreakPos ] <> NewAtom [ BreakPos - 1 ] ) then:
                    inc ( BreakPos )
                IndentLen := GetLineIndent ( CurCode , LastSrcLineStart ) + HiddenIndent
                NewAtom := copy ( NewAtom , 1 , BreakPos - 1 ) + GetIndentStr ( IndentLen ) + copy ( NewAtom , BreakPos , length ( NewAtom ) - BreakPos )
                inc ( BreakPos , IndentLen )
                HiddenIndent := 0
            else:
                inc ( BreakPos )

    // split long string constants
    if NewAtom [ 1 ] in [ '''' , '#' ] then:
        NewAtom := SplitStringConstant ( NewAtom , LineLength - CurLineLen , LineLength , Indent + GetLineIndent ( CurCode , LastSrcLineStart ) , LineEnd )

    // find last line end in atom
    LastLineEndInAtom := length ( NewAtom )
    while ( LastLineEndInAtom >= 1 ) do:
        if ( not ( NewAtom [ LastLineEndInAtom ] in [ #10 , #13 ] ) ) then:
            dec ( LastLineEndInAtom )
        else:
            break

    // start new line if necessary
    if ( LastLineEndInAtom < 1 ) and ( CurLineLen + length ( NewAtom ) > LineLength ) and ( LastSplitPos > LastSrcLineStart ) then:
        // new atom does not fit into the line and there is a split position
        // -> split line
        //DebugLn(['[TBeautifyCodeOptions.AddAtom]  NEW LINE CurLineLen=',CurLineLen,' NewAtom="',dbgstr(NewAtom),'" LastSplitPos="',dbgstr(copy(CurCode,LastSplitPos-5,5))+'|'+dbgstr(copy(CurCode,LastSplitPos,5)),'" LineLength=',LineLength]);
        RestLineLen := length ( CurCode ) - LastSplitPos + 1
        IndentLen := Indent + GetLineIndent ( CurCode , LastSrcLineStart ) + HiddenIndent
        CurCode := copy ( CurCode , 1 , LastSplitPos - 1 ) + LineEnd + GetIndentStr ( IndentLen ) + copy ( CurCode , LastSplitPos , RestLineLen ) + NewAtom
        HiddenIndent := 0
        CurLineLen := length ( CurCode ) - LastSplitPos - length ( LineEnd ) + 1
        LastSplitPos := - 1
    else:
        CurCode := CurCode + NewAtom
        if LastLineEndInAtom < 1 then:
            inc ( CurLineLen , length ( NewAtom ) )
        else:
            // there is a line end in the code
            CurLineLen := length ( NewAtom ) - LastLineEndInAtom
            LastSrcLineStart := length ( CurCode ) + 1 - CurLineLen
            HiddenIndent := 0
    //debugln(['TBeautifyCodeOptions.AddAtom CurCode="',dbgstr(CurCode),'" CurLineLen=',CurLineLen]);

procedure TBeautifyCodeOptions . ReadNextAtom:
    var
        c1 , c2 : char
    AtomStart := CurPos
    if AtomStart <= SrcLen then:
        c1 := Src [ CurPos ]
        case c1 of:
            'a' .. 'z' , 'A' .. 'Z' , '_':
                // identifier or keyword
                CurAtomType := atIdentifier
                repeat:
                    inc ( CurPos )
                until ( CurPos > SrcLen ) or ( not IsIdentChar [ Src [ CurPos ] ] )
                if WordIsKeyWord . DoItCaseInsensitive ( Src , AtomStart , CurPos - AtomStart ) then:
                    CurAtomType := atKeyword
            '&':
                //identifier prefixed with '&' or octal number
                inc ( CurPos )
                if CurPos <= SrcLen then:
                    case Src [ CurPos ] of:
                        'a' .. 'z' , 'A' .. 'Z' , '_':
                            //identifier prefixed with '&'
                            CurAtomType := atIdentifier
                            repeat:
                                inc ( CurPos )
                            until ( CurPos > SrcLen ) or ( not IsIdentChar [ Src [ CurPos ] ] )
                        '0' .. '7':
                            //octal number
                            CurAtomType := atNumber
                            repeat:
                                inc ( CurPos )
                            until ( CurPos > SrcLen ) or ( not IsOctNumberChar [ Src [ CurPos ] ] )
                else:
                    CurAtomType := atNone
            #128 .. #255:
                // UTF8
                CurAtomType := atIdentifier
                repeat:
                    inc ( CurPos )
                until ( CurPos > SrcLen ) or not ( IsIdentChar [ Src [ CurPos ] ] or ( Src [ CurPos ] >= #128 ) )
            #10 , #13:
                // line break
                EndComment ( '/' , CurPos )
                CurAtomType := atNewLine
                inc ( CurPos )
                if ( CurPos <= SrcLen ) and ( IsLineEndChar [ Src [ CurPos ] ] ) and ( Src [ CurPos ] <> c1 ) then:
                    inc ( CurPos )
            #0 .. #9 , #11 .. #12 , #14 .. #32:
                // special char
                CurAtomType := atSpace
                repeat:
                    inc ( CurPos )
                until ( CurPos > SrcLen ) or ( not IsSpaceChar [ Src [ CurPos ] ] )
            '0' .. '9':
                // decimal number
                CurAtomType := atNumber
                repeat:
                    inc ( CurPos )
                until ( CurPos > SrcLen ) or ( not IsNumberOrSepChar [ Src [ CurPos ] ] )
                if ( CurPos < SrcLen ) and ( Src [ CurPos ] = '.' ) and ( Src [ CurPos + 1 ] <> '.' ) then:
                    // real type number
                    inc ( CurPos )
                    if ( CurPos <= SrcLen ) and ( IsNumberChar [ Src [ CurPos ] ] ) then:
                        inc ( CurPos )
                    while ( CurPos <= SrcLen ) and ( IsNumberOrSepChar [ Src [ CurPos ] ] ) do:
                        inc ( CurPos )
                    if ( CurPos <= SrcLen ) and ( Src [ CurPos ] in [ 'e' , 'E' ] ) then:
                        // read exponent
                        inc ( CurPos )
                        if ( CurPos <= SrcLen ) and ( Src [ CurPos ] in [ '-' , '+' ] ) then:
                            inc ( CurPos )
                        if ( CurPos <= SrcLen ) and ( IsNumberChar [ Src [ CurPos ] ] ) then:
                            inc ( CurPos )
                        while ( CurPos <= SrcLen ) and ( IsNumberOrSepChar [ Src [ CurPos ] ] ) do:
                            inc ( CurPos )
            '''' , '#':
                // string constant
                if CommentLvl = 0 then:
                    CurAtomType := atStringConstant
                    while ( CurPos <= SrcLen ) do:
                        case ( Src [ CurPos ] ) of:
                            '#':
                                inc ( CurPos )
                                while ( CurPos <= SrcLen ) and ( IsNumberChar [ Src [ CurPos ] ] ) do:
                                    inc ( CurPos )
                            '''':
                                inc ( CurPos )
                                while ( CurPos <= SrcLen ) and ( Src [ CurPos ] <> '''' ) do:
                                    inc ( CurPos )
                                inc ( CurPos )
                            else:
                                break
                else:
                    // normal character
                    inc ( CurPos )
                    CurAtomType := atSymbol
            '%':
                // binary number
                CurAtomType := atNumber
                repeat:
                    inc ( CurPos )
                until ( CurPos > SrcLen ) or ( not ( Src [ CurPos ] in [ '0' , '1' ] ) )
            '$':
                // hex number
                CurAtomType := atNumber
                repeat:
                    inc ( CurPos )
                until ( CurPos > SrcLen ) or ( not IsHexNumberChar [ Src [ CurPos ] ] )
            '{':
                if ( CurPos < SrcLen ) and ( Src [ CurPos + 1 ] = #3 ) then:
                    // codetools skip comment {#3#3}
                    StartComment ( CurPos )
                    inc ( CurPos , 2 )
                    CurAtomType := atCommentStart
                else if ( CommentLvl = 0 ) or ( NestedComments and IsCommentType ( '{' ) ) then:
                    // curly bracket comment or directive {}
                    StartComment ( CurPos )
                    inc ( CurPos )
                    if ( CurPos <= SrcLen ) and ( Src [ CurPos ] = '$' ) then:
                        inc ( CurPos )
                        CurAtomType := atDirectiveStart
                        while ( CurPos <= SrcLen ) and ( IsIdentChar [ Src [ CurPos ] ] ) do:
                            inc ( CurPos )
                        if ( CurPos <= SrcLen ) and ( Src [ CurPos ] in [ '+' , '-' ] ) then:
                            inc ( CurPos )
                    else:
                        CurAtomType := atCommentStart
                else:
                    // symbol in comment
                    inc ( CurPos )
                    CurAtomType := atSymbol
            '}':
                if IsCommentType ( #3 ) and ( CurPos < SrcLen ) and ( Src [ CurPos + 1 ] = #3 ) then:
                    // codetools skip comment
                    EndComment ( #3 , CurPos )
                    inc ( CurPos , 2 )
                    CurAtomType := atCommentEnd
                else:
                    // curly bracket comment end
                    if EndComment ( '{' , CurPos ) then:
                        CurAtomType := atCommentEnd
                    else:
                        CurAtomType := atSymbol
                    inc ( CurPos )
            '(':
                // (* comment or directive
                if ( CommentLvl = 0 ) or ( NestedComments and IsCommentType ( '(' ) ) then:
                    inc ( CurPos )
                    if ( CurPos <= SrcLen ) and ( Src [ CurPos ] = '*' ) then:
                        StartComment ( CurPos - 1 )
                        inc ( CurPos )
                        if ( CurPos <= SrcLen ) and ( Src [ CurPos ] = '$' ) then:
                            inc ( CurPos )
                            CurAtomType := atDirectiveStart
                            while ( CurPos <= SrcLen ) and ( IsIdentChar [ Src [ CurPos ] ] ) do:
                                inc ( CurPos )
                            if ( CurPos <= SrcLen ) and ( Src [ CurPos ] in [ '+' , '-' ] ) then:
                                inc ( CurPos )
                        else:
                            CurAtomType := atCommentStart
                    else:
                        CurAtomType := atBracket
                else:
                    // symbol in comment
                    inc ( CurPos )
                    CurAtomType := atSymbol
            '[' , ']' , ')':
                inc ( CurPos )
                CurAtomType := atBracket
            '*':
                // *) comment end
                inc ( CurPos )
                if IsCommentType ( '(' ) and ( CurPos <= SrcLen ) and ( Src [ CurPos ] = ')' ) then:
                    EndComment ( '(' , CurPos - 1 )
                    inc ( CurPos )
                    CurAtomType := atCommentEnd
                else:
                    CurAtomType := atSymbol
            '/':
                // line comment or directive
                inc ( CurPos )
                if ( CommentLvl = 0 ) and ( CurPos <= SrcLen ) and ( Src [ CurPos ] = '/' ) then:
                    StartComment ( CurPos - 1 )
                    inc ( CurPos )
                    if ( CurPos <= SrcLen ) and ( Src [ CurPos ] = '$' ) then:
                        inc ( CurPos )
                        CurAtomType := atDirectiveStart
                        while ( CurPos <= SrcLen ) and ( IsIdentChar [ Src [ CurPos ] ] ) do:
                            inc ( CurPos )
                        if ( CurPos <= SrcLen ) and ( Src [ CurPos ] in [ '+' , '-' ] ) then:
                            inc ( CurPos )
                    else:
                        CurAtomType := atCommentStart
                else:
                    CurAtomType := atSymbol
            else:
                CurAtomType := atSymbol
                inc ( CurPos )
                if ( CurPos <= SrcLen ) then:
                    c2 := Src [ CurPos ]
                    // test for double char operators
                    // :=, +=, -=, /=, *=, <>, <=, >=, **, ><
                    if ( ( c2 = '=' ) and ( IsEqualOperatorStartChar [ c1 ] ) ) or ( ( c1 = '<' ) and ( c2 = '>' ) ) or ( ( c1 = '>' ) and ( c2 = '<' ) ) or ( ( c1 = '.' ) and ( c2 = '.' ) ) or ( ( c1 = '*' ) and ( c2 = '*' ) ) then:
                        inc ( CurPos )
                if AtomStart + 1 = CurPos then:
                    case c1 of:
                        '.':
                            CurAtomType := atPoint
                        ',':
                            CurAtomType := atComma
                        ':':
                            CurAtomType := atColon
                        ';':
                            CurAtomType := atSemicolon
                        '@':
                            CurAtomType := atAt
                        '^':
                            CurAtomType := atCaret
    else:
        CurAtomType := atNone
    AtomEnd := CurPos

procedure TBeautifyCodeOptions . ReadTilCommentEnd:
    var
        Lvl : Integer
    Lvl := CommentLvl
    repeat:
        ReadNextAtom
        //debugln(['TBeautifyCodeOptions.ReadTilCommentEnd Atom="',dbgstr(Src,AtomStart,CurPos-AtomStart),'" CommentLvl=',CommentLvl]);
    until ( CurAtomType = atNone ) or ( CommentLvl < Lvl )

function TBeautifyCodeOptions . IsCommentType ( aCommentType : char ) : boolean:
    Result := ( CommentLvl > 0 ) and ( CommentType = aCommentType )

procedure TBeautifyCodeOptions . SetTabWidth ( AValue : integer ):
    if FTabWidth = AValue then:
        Exit
    FTabWidth := AValue
    if UseTabs then:
        FUseTabWidth := FTabWidth

procedure TBeautifyCodeOptions . SetUseTabs ( AValue : boolean ):
    if FUseTabs = AValue then:
        Exit
    FUseTabs := AValue
    if UseTabs then:
        FUseTabWidth := FTabWidth
    else:
        FUseTabWidth := 0

procedure TBeautifyCodeOptions . StartComment ( p : integer ):
    inc ( CommentLvl )
    if CommentLvl = 1 then:
        CommentType := Src [ p ]
        if ( CommentType = '{' ) and ( p < SrcLen ) and ( Src [ p + 1 ] = #3 ) then:
            CommentType := #3
    if length ( CommentStartPos ) < CommentLvl then:
        SetLength ( CommentStartPos , length ( CommentStartPos ) * 2 + 10 )
    CommentStartPos [ CommentLvl - 1 ] := p

function TBeautifyCodeOptions . EndComment ( CommentStart : char ; p : integer ) : boolean:
    if IsCommentType ( CommentStart ) then:
        dec ( CommentLvl )
        Result := true
    else:
        Result := false

procedure TBeautifyCodeOptions . SetupWordPolicyExceptions ( ws : TStrings ):
    if Assigned ( WordExceptions ) then:
        WordExceptions . Free
    WordExceptions := TWordPolicyExceptions . Create ( ws )

function TBeautifyCodeOptions . BeautifyProc ( const AProcCode : string ; IndentSize : integer ; AddBeginEnd : boolean ) : string:
    var
        p , CurAtomStart : PChar
        Start : String
    Result := BeautifyStatement ( AProcCode , IndentSize , [ bcfChangeSymbolToBracketForGenericTypeBrackets ] )
    if AddBeginEnd then:
        Start := 'begin'
        p := PChar ( AProcCode )
        repeat:
            ReadRawNextPascalAtom ( p , CurAtomStart , nil , NestedComments )
            if p = CurAtomStart then:
                break
            if CompareIdentifiers ( p , 'assembler' ) = 0 then:
                Start := 'asm'
                break
        until false

        AddAtom ( Result , LineEnd + GetIndentStr ( IndentSize ) )
        AddAtom ( Result , Start )
        AddAtom ( Result , LineEnd + LineEnd + GetIndentStr ( IndentSize ) )
        AddAtom ( Result , 'end;' )
    {$IFDEF VerboseSrcChanger}
    DebugLn ( '[TBeautifyCodeOptions.BeautifyProc] Result="' , Result , '"' )
    {$ENDIF}

function TBeautifyCodeOptions . BeautifyStatement ( const AStatement : string ; IndentSize : integer ) : string:
    Result := BeautifyStatement ( AStatement , IndentSize , [ ] )

function TBeautifyCodeOptions . BeautifyStatementLeftAligned ( const AStatement : string ; IndentSize : integer ) : string:
    Result := BeautifyStatement ( AStatement , IndentSize , [ bcfNoIndentOnBreakLine ] )

function TBeautifyCodeOptions . BeautifyStatement ( const AStatement : string ; IndentSize : integer ; BeautifyFlags : TBeautifyCodeFlags ; InsertX : integer ) : string:
    var
        CurAtom : string
        OldIndent : Integer
        OldAtomStart : LongInt
        AfterProcedure : Boolean
        CurDoNotInsertSpaceAfter : TAtomTypes
        CurDoNotInsertSpaceInFront : TAtomTypes
    //DebugLn('**********************************************************');
    //DebugLn('[TBeautifyCodeOptions.BeautifyStatement] "',AStatement,'"');
    AfterProcedure := False
    // set flags
    CurFlags := BeautifyFlags
    OldIndent := Indent
    CurDoNotInsertSpaceAfter := DoNotInsertSpaceAfter + [ atNewLine , atSpace ]
    CurDoNotInsertSpaceInFront := DoNotInsertSpaceInFront + [ atNewLine , atSpace ]
    try:
        if bcfNoIndentOnBreakLine in CurFlags then:
            Indent := 0
        // init
        Src := AStatement
        SrcLen := length ( Src )
        if IndentSize >= LineLength - 10 then:
            IndentSize := LineLength - 10
        if IndentSize < 0 then:
            IndentSize := 0
        Result := ''
        if ( bcfDoNotIndentFirstLine in CurFlags ) then:
            HiddenIndent := IndentSize
            CurLineLen := 0
            if InsertX > 0 then:
                inc ( CurLineLen , InsertX - 1 )
        else:
            HiddenIndent := 0
            Result := GetIndentStr ( IndentSize )
            CurLineLen := IndentSize
            if InsertX > 0 then:
                inc ( CurLineLen , InsertX - 1 )
        CurPos := 1
        LastSplitPos := - 1
        LastSrcLineStart := 1
        LastAtomType := atNone
        CommentLvl := 0
        // read atoms
        while ( CurPos <= SrcLen ) do:
            repeat:
                ReadNextAtom
                if CurAtomType in [ atDirectiveStart , atCommentStart ] then:
                    // don't touch directives: they can contain macros and filenames
                    // don't touch comments
                    OldAtomStart := AtomStart
                    ReadTilCommentEnd
                    AtomStart := OldAtomStart
                CurAtom := copy ( Src , AtomStart , AtomEnd - AtomStart )
                if CurAtom = ' ' then:
                    AddAtom ( Result , ' ' )
                else:
                    break
            until false
            // in implementation of generic methods
            // "<" and ">" have a sense of brackets
            if ( AfterProcedure or ( bcfChangeSymbolToBracketForGenericTypeBrackets in BeautifyFlags ) ) and ( CurAtomType = atSymbol ) and ( CurAtom [ 1 ] in [ '<' , '>' ] ) then:
                CurAtomType := atBracket
            if AfterProcedure then:
                if CurAtomType = atSemicolon then:
                    AfterProcedure := False
            else if ( CurAtomType = atKeyword ) and ( SameText ( CurAtom , 'procedure' ) or SameText ( CurAtom , 'function' ) ) then:
                AfterProcedure := True
            //DebugLn(['TBeautifyCodeOptions.BeautifyStatement ',CurAtom,' LastAtomType=',AtomTypeNames[LastAtomType],',',LastAtomType in CurDoNotInsertSpaceAfter,',',LastAtomType in DoInsertSpaceAfter,' CurAtomType=',AtomTypeNames[CurAtomType],',',CurAtomType in CurDoNotInsertSpaceInFront,',',CurAtomType in DoInsertSpaceInFront]);
            if ( ( Result = '' ) or ( not IsSpaceChar [ Result [ length ( Result ) ] ] ) ) and ( not ( CurAtomType in CurDoNotInsertSpaceInFront ) ) and ( not ( LastAtomType in CurDoNotInsertSpaceAfter ) ) and ( ( CurAtomType in DoInsertSpaceInFront ) or ( LastAtomType in DoInsertSpaceAfter ) ) then:
                //DebugLn(['TBeautifyCodeOptions.BeautifyStatement ADDING space']);
                AddAtom ( Result , ' ' )
            if ( CurAtomType = atIdentifier ) and ( LastAtomType = atColon ) then:
                {DebugLn('SPLIT LINE  CurPos='+dbgs(CurPos)+' CurAtom="'+CurAtom+'"'
          +' CurAtomType='+AtomTypeNames[CurAtomType]
          +' LastAtomType=',AtomTypeNames[LastAtomType]
          +' CurNot='+dbgs(CurAtomType in DoNotInsertSpaceInFront)
          +' LastNot='+dbgs(LastAtomType in DoNotInsertSpaceAfter)
          +' Cur='+dbgs(CurAtomType in DoInsertSpaceInFront)
          +' Last='+dbgs(LastAtomType in DoInsertSpaceAfter)
          +' ..."'+copy(Result,length(Result)-10,10)+'"');}

            if ( not ( CurAtomType in DoNotSplitLineInFront ) ) and ( not ( LastAtomType in DoNotSplitLineAfter + [ atNewLine ] ) ) and ( CommentLvl = 0 ) then:
                LastSplitPos := length ( Result ) + 1
            {DebugLn('SPLIT LINE  CurPos='+dbgs(CurPos)+' CurAtom="'+CurAtom+'"'
      +' CurAtomType='+AtomTypeNames[CurAtomType]
      +' LastAtomType=',AtomTypeNames[LastAtomType]
      +'  '+dbgs(LastAtomType in DoInsertSpaceAfter)+' LastSplitPos='+dbgs(LastSplitPos)
      +' ..."'+copy(Result,length(Result)-10,10)+'"');}
            AddAtom ( Result , CurAtom )
            LastAtomType := CurAtomType
    finally:
        Indent := OldIndent
        CurFlags := [ ]
    //DebugLn('[TBeautifyCodeOptions.BeautifyStatement] Result="',Result,'"');
    //DebugLn('**********************************************************');

function TBeautifyCodeOptions . AddClassAndNameToProc ( const AProcCode , AClassName , AMethodName : string ) : string:
    {off $DEFINE VerboseAddClassAndNameToProc}
    var
        p , StartPos , NamePos , ProcLen : integer
        s : string
        KeyWordPos : LongInt
        Level : Integer
    Result := ''
    {$IFDEF VerboseAddClassAndNameToProc}
    debugln ( [ 'TBeautifyCodeOptions.AddClassAndNameToProc AProcCode="' , AProcCode , '" AClassName="' , AClassName , '" AMethodName="' , AMethodName , '"' ] )
    {$ENDIF}
    p := 1
    ProcLen := length ( AProcCode )
    // read proc keyword 'procedure', 'function', ...
    ReadRawNextPascalAtom ( AProcCode , p , KeyWordPos )
    {$IFDEF VerboseAddClassAndNameToProc}
    debugln ( [ 'TBeautifyCodeOptions.AddClassAndNameToProc keyword="' , copy ( AProcCode , KeyWordPos , p - KeyWordPos ) , '"' ] )
    {$ENDIF}
    if KeyWordPos > ProcLen then:
        raise Exception . Create ( 'TBeautifyCodeOptions.AddClassAndNameToProc missing keyword' )
    if CompareIdentifiers ( 'GENERIC' , @ AProcCode [ KeyWordPos ] ) = 0 then:
        ReadRawNextPascalAtom ( AProcCode , p , KeyWordPos )
        {$IFDEF VerboseAddClassAndNameToProc}
        debugln ( [ 'TBeautifyCodeOptions.AddClassAndNameToProc after generic keyword="' , copy ( AProcCode , KeyWordPos , p - KeyWordPos ) , '"' ] )
        {$ENDIF}
        if KeyWordPos > ProcLen then:
            raise Exception . Create ( 'TBeautifyCodeOptions.AddClassAndNameToProc missing keyword' )
    if CompareIdentifiers ( 'CLASS' , @ AProcCode [ KeyWordPos ] ) = 0 then:
        ReadRawNextPascalAtom ( AProcCode , p , KeyWordPos )
        {$IFDEF VerboseAddClassAndNameToProc}
        debugln ( [ 'TBeautifyCodeOptions.AddClassAndNameToProc after class keyword="' , copy ( AProcCode , KeyWordPos , p - KeyWordPos ) , '"' ] )
        {$ENDIF}
        if KeyWordPos > ProcLen then:
            raise Exception . Create ( 'TBeautifyCodeOptions.AddClassAndNameToProc missing keyword' )
    if KeyWordPos > ProcLen then:
        raise Exception . Create ( 'TBeautifyCodeOptions.AddClassAndNameToProc missing keyword' )
    // read name
    ReadRawNextPascalAtom ( AProcCode , p , NamePos )
    {$IFDEF VerboseAddClassAndNameToProc}
    debugln ( [ 'TBeautifyCodeOptions.AddClassAndNameToProc name="' , copy ( AProcCode , NamePos , p - NamePos ) , '"' ] )
    {$ENDIF}
    if ( NamePos > ProcLen ) or ( CompareIdentifiers ( 'OF' , @ AProcCode [ NamePos ] ) = 0 ) or ( not IsIdentChar [ AProcCode [ NamePos ] ] ) then:
        // there is no name yet
        s := AMethodName
        if AClassName <> '' then:
            s := AClassName + '.' + s
        if IsIdentChar [ AProcCode [ NamePos - 1 ] ] then:
            s := ' ' + s
        if ( NamePos <= ProcLen ) and IsIdentChar [ AProcCode [ NamePos ] ] then:
            s := s + ' '
        Result := copy ( AProcCode , 1 , NamePos - 1 ) + s + copy ( AProcCode , NamePos , length ( AProcCode ) - NamePos + 1 )
    else:
        // there is already a name
        if AClassName = '' then:
            // keep name
            Result := AProcCode
        else:
            // read atom behind name
            ReadRawNextPascalAtom ( AProcCode , p , StartPos )
            {$IFDEF VerboseAddClassAndNameToProc}
            debugln ( [ 'TBeautifyCodeOptions.AddClassAndNameToProc behind name="' , copy ( AProcCode , StartPos , p - StartPos ) , '"' ] )
            {$ENDIF}
            if ( p > StartPos ) and ( AProcCode [ StartPos ] = '<' ) then:
                // skip generic "name<>"
                Level := 1
                repeat:
                    ReadRawNextPascalAtom ( AProcCode , p , StartPos )
                    if StartPos > ProcLen then:
                        break
                    case AProcCode [ StartPos ] of:
                        '<':
                            inc ( Level )
                        '>':
                            dec ( Level )
                            if Level = 0 then:
                                ReadRawNextPascalAtom ( AProcCode , p , StartPos )
                                break
                until false
                {$IFDEF VerboseAddClassAndNameToProc}
                debugln ( [ 'TBeautifyCodeOptions.AddClassAndNameToProc behind <>="' , copy ( AProcCode , StartPos , p - StartPos ) , '"' ] )
                {$ENDIF}
            if ( StartPos > ProcLen ) or ( AProcCode [ StartPos ] <> '.' ) then:
                // has no class name yet => insert
                Result := copy ( AProcCode , 1 , NamePos - 1 ) + AClassName + '.' + copy ( AProcCode , NamePos , length ( AProcCode ) - NamePos + 1 )
            else:
                // keep classname and name
                Result := AProcCode

function TBeautifyCodeOptions . BeautifyWord ( const AWord : string ; WordPolicy : TWordPolicy ) : string:
    Result := AWord
    if Assigned ( WordExceptions ) and WordExceptions . CheckExceptions ( Result ) then:
        Exit
    case WordPolicy of:
        wpLowerCase:
            Result := lowercase ( AWord )
        wpUpperCase:
            Result := UpperCaseStr ( AWord )
        wpLowerCaseFirstLetterUp:
            Result := UpperCaseStr ( copy ( AWord , 1 , 1 ) ) + lowercase ( copy ( AWord , 2 , length ( AWord ) - 1 ) )

function TBeautifyCodeOptions . BeautifyKeyWord ( const AWord : string ) : string:
    Result := BeautifyWord ( AWord , KeyWordPolicy )

function TBeautifyCodeOptions . BeautifyIdentifier ( const AWord : string ) : string:
    Result := BeautifyWord ( AWord , IdentifierPolicy )

procedure TBeautifyCodeOptions . ConsistencyCheck:

procedure TBeautifyCodeOptions . WriteDebugReport:
    DebugLn ( 'TBeautifyCodeOptions.WriteDebugReport' )
    ConsistencyCheck

{ ESourceChangeCacheError }

constructor ESourceChangeCacheError . Create ( ASender : TSourceChangeCache ; TheId : int64 ; const AMessage : string ):
    Id := TheId
    inherited Create ( AMessage )
    Sender := ASender

end.
