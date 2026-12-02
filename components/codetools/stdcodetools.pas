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
    TStandardCodeTool enhances TIdentCompletionTool with many standard code
    editing functions for the following categories:
      - source name
      - uses sections
      - lazarus resources
      - Application.CreateForm statements
      - published variables
      - resource strings
      - compiler and IDE directives
      - code exploring
      - code blocks
}
unit StdCodeTools

{$ifdef FPC}
{$mode objfpc}
{$endif}
{$H+}

interface

{$I codetools.inc}

{ $DEFINE VerboseGetStringConstBounds}
{ $DEFINE VerboseCompleteBlock}
{ $DEFINE VerboseCheckLFM}
{ $DEFINE VerboseFindUnusedUnits}

// Codetools
// LazUtils
uses {$IFDEF MEM_CHECK} MemCheck , {$ENDIF} Classes , SysUtils , TypInfo , AVL_Tree , CodeToolsStrConsts , FileProcs , CodeTree , CodeAtom , FindDeclarationTool , IdentCompletionTool , PascalReaderTool , PascalParserTool , ExprEval , KeywordFuncLists , BasicCodeTools , LinkScanner , CodeCache , LFMTrees , SourceChanger , CustomCodeTool , CodeToolsStructs , LazFileUtils , LazFileCache , LazUTF8 , AvgLvlTree

type
    TStandardCodeTool = class

    TInsertStatementPosDescription = class:
        public
        InsertPos : integer
        Indent : integer
        CodeXYPos : TCodeXYPosition
        FrontGap , AfterGap : TGapTyp
        Description : string

    TUsesSection = ( usMain , usImplementation )
    TAddUsesFlag = ( aufLast , aufNotCheckSpecialUnit )
    TAddUsesFlags = set of TAddUsesFlag

    TOnFindDefinePropertyForContext = procedure ( Sender : TObject ; const ClassContext , AncestorClassContext : TFindContext ; LFMNode : TLFMTreeNode ; const IdentName : string ; var IsDefined : boolean ) of object
    TOnIDEDirectiveFilter = function ( Tool : TStandardCodeTool ; StartPos , EndPos : integer ) : boolean of object
    // true = use

    { TStandardCodeTool }

    TStandardCodeTool = class ( TIdentCompletionTool ):
        private
        function ReadTilGuessedUnclosedBlock ( MinCleanPos : integer ; ReadOnlyOneBlock : boolean ) : boolean
        function ReadForwardTilAnyBracketClose : boolean
        function ReadBackwardTilAnyBracketClose : boolean
        function FindApplicationStatement ( const APropertyUpCase : string ; out StartPos , ConstStartPos , EndPos : integer ) : boolean
        function SetApplicationStatement ( const APropertyName , NewCode : string ; SourceChangeCache : TSourceChangeCache ) : boolean
        function RemoveApplicationStatement ( const APropertyUpCase : string ; SourceChangeCache : TSourceChangeCache ) : boolean
        // LFM -> pascal resolution, see FindLFMDeclaration
        function FindLFMIdentifierInClass ( LFMNode : TLFMTreeNode ; const IdentName : string ; const ClassContext : TFindContext ; out IdentContext : TFindContext ) : boolean
        function FindLFMBaseType ( const aContext : TFindContext ) : TFindContext
        function FindLFMTypeContext ( LFMObject : TLFMObjectNode ) : TFindContext
        function FindLFMRootContext ( LFMObject : TLFMObjectNode ) : TFindContext
        function FindLFMObjectNameContext ( LFMObject : TLFMObjectNode ) : TFindContext
        function FindLFMObjectClassContext ( LFMObject : TLFMObjectNode ) : TFindContext
        function FindLFMObjectTypeUnitContext ( LFMObject : TLFMObjectNode ) : TFindContext
        function FindLFMPropertyContext ( LFMProperty : TLFMPropertyNode ; PartIndex : integer ) : TFindContext
        function FindLFMValuePropContext ( LFMNode : TLFMTreeNode ) : TFindContext
        function FindLFMSymbolContext ( ValueNode : TLFMValueNodeSymbol ; p : integer ) : TFindContext
        function FindLFMEnumContext ( EnumNode : TLFMEnumNode ) : TFindContext
        function FindLFMObjectContext ( LFMObject : TLFMObjectNode ; p : integer ) : TFindContext
        public
        // explore the code
        function Explore ( WithStatements : boolean ; Range : TLinkScannerRange ) : boolean
        function Explore ( WithStatements : boolean ; OnlyInterface : boolean = false ) : boolean

        // source name  e.g. 'unit UnitName;'
        function GetCachedSourceName : string
        function RenameSource ( const NewName : string ; SourceChangeCache : TSourceChangeCache ) : boolean

        // uses sections
        function RenameUsedUnit ( const OldUnitName , NewUnitName , NewUnitInFile : string ; SourceChangeCache : TSourceChangeCache ) : boolean
        // ToDo: dotted
        function ReplaceUsedUnits ( UnitNamePairs : TStringToStringTree ; SourceChangeCache : TSourceChangeCache ) : boolean
        function AddUnitToUsesSection ( UsesNode : TCodeTreeNode ; const NewUnitName , NewUnitInFile : string ; SourceChangeCache : TSourceChangeCache ; const Flags : TAddUsesFlags = [ ] ) : boolean
        function AddUnitToSpecificUsesSection ( UsesSection : TUsesSection ; const NewUnitName , NewUnitInFile : string ; SourceChangeCache : TSourceChangeCache ; const Flags : TAddUsesFlags = [ ] ) : boolean
        function AddUnitToMainUsesSection ( const NewUnitName , NewUnitInFile : string ; SourceChangeCache : TSourceChangeCache ; const Flags : TAddUsesFlags = [ ] ) : boolean
        function AddUnitToImplementationUsesSection ( const NewUnitName , NewUnitInFile : string ; SourceChangeCache : TSourceChangeCache ; const Flags : TAddUsesFlags = [ ] ) : boolean
        function UnitExistsInUsesSection ( UsesSection : TUsesSection ; const AnUnitName : string ) : boolean
        function UnitExistsInUsesSection ( UsesNode : TCodeTreeNode ; const AnUnitName : string ) : boolean
        function RemoveUnitFromUsesSection ( UsesNode : TCodeTreeNode ; const AnUnitName : string ; SourceChangeCache : TSourceChangeCache ) : boolean
        function RemoveUnitFromAllUsesSections ( const AnUnitName : string ; SourceChangeCache : TSourceChangeCache ) : boolean
        function FixUsedUnitCase ( SourceChangeCache : TSourceChangeCache ) : boolean
        function FixUsedUnitCaseInUsesSection ( UsesNode : TCodeTreeNode ; SourceChangeCache : TSourceChangeCache ) : boolean
        function FindUsedUnitNames ( var MainUsesSection , ImplementationUsesSection : TStrings ) : boolean
        function FindUsedDottedUnitNames ( var MainUsesSection , ImplementationUsesSection : TStrings ) : boolean; deprecated 'use FindUsedUnitNames instead';
        function FindUsedUnitNames ( var List : TStringToStringTree ) : boolean
        function FindUsedUnitFiles ( var MainUsesSection : TStrings ) : boolean
        function FindUsedUnitFiles ( var MainUsesSection , ImplementationUsesSection : TStrings ) : boolean
        function FindDelphiProjectUnits ( out FoundInUnits , MissingInUnits , NormalUnits : TStrings ; UseContainsSection : boolean = false ; IgnoreNormalUnits : boolean = false ) : boolean
        function UsesSectionToFilenames ( UsesNode : TCodeTreeNode ) : TStrings
        function UsesSectionToUnitnames ( UsesNode : TCodeTreeNode ) : TStrings
        // as written in uses section
        function UsesSectionToDottedUnitnames ( UsesNode : TCodeTreeNode ) : TStrings; deprecated 'use UsesSectionToUnitnames instead';
        function FindMissingUnits ( var MissingUnits : TStrings ; FixCase : boolean ; SearchImplementation : boolean ; SourceChangeCache : TSourceChangeCache ) : boolean
        function CommentUnitsInUsesSection ( MissingUnits : TStrings ; SourceChangeCache : TSourceChangeCache ; UsesNode : TCodeTreeNode ) : boolean
        function CommentUnitsInUsesSections ( MissingUnits : TStrings ; SourceChangeCache : TSourceChangeCache ) : boolean
        function FindUnusedUnits ( Units : TStrings ) : boolean

        // lazarus resources
        function FindNextIncludeInInitialization ( var LinkIndex : integer ) : TCodeBuffer
        function FindLazarusResourceInBuffer ( ResourceCode : TCodeBuffer ; const ResourceName : string ) : TAtomPosition
        function FindLazarusResource ( const ResourceName : string ) : TAtomPosition
        function AddLazarusResource ( ResourceCode : TCodeBuffer ; const ResourceName , ResourceData : string ; SourceChangeCache : TSourceChangeCache ) : boolean
        function RemoveLazarusResource ( ResourceCode : TCodeBuffer ; const ResourceName : string ; SourceChangeCache : TSourceChangeCache ) : boolean
        function RenameInclude ( LinkIndex : integer ; const NewFilename : string ; KeepPath : boolean ; SourceChangeCache : TSourceChangeCache ) : boolean
        function CheckLFM ( LFMBuf : TCodeBuffer ; out LFMTree : TLFMTree ; const OnFindDefineProperty : TOnFindDefinePropertyForContext ; RootMustBeClassInUnit : boolean ; RootMustBeClassInIntf : boolean ; ObjectsMustExist : boolean ) : boolean
        function GatherReferencesInLFM ( LFMBuffer : TCodeBuffer ; out LFMTree : TLFMTree ; const OnFindDefineProperty : TOnFindDefinePropertyForContext ; const Identifier : string ; DeclTool : TStandardCodeTool ; DeclNode : TCodeTreeNode ; ListOfReferences : TCodeXYPositions ; const Flags : TFindRefsFlags ; RootMustBeClassInUnit : boolean ; RootMustBeClassInIntf : boolean ; ObjectsMustExist : boolean ) : boolean
        function FindLFMDeclaration ( LFMCode : TCodeBuffer ; X , Y : integer ) : TFindContext

        // Application.Createform statements
        function FindCreateFormStatement ( StartPos : integer ; const AClassName , AVarName : string ; out Position : TAtomPosition ) : integer
        // 0=found, -1=not found, 1=found, but wrong classname
        function AddCreateFormStatement ( const AClassName , AVarName : string ; SourceChangeCache : TSourceChangeCache ) : boolean
        function RemoveCreateFormStatement ( const AVarName : string ; SourceChangeCache : TSourceChangeCache ) : boolean
        function ChangeCreateFormStatement ( StartPos : integer ; const OldClassName , OldVarName : string ; const NewClassName , NewVarName : string ; OnlyIfExists : boolean ; SourceChangeCache : TSourceChangeCache ) : boolean
        function ListAllCreateFormStatements : TStrings
        function SetAllCreateFromStatements ( List : TStrings ; SourceChangeCache : TSourceChangeCache ) : boolean

        // Application.Title:=<string const> statements
        function FindApplicationTitleStatement ( out StartPos , StringConstStartPos , EndPos : integer ) : boolean
        function GetApplicationTitleStatement ( StringConstStartPos , EndPos : integer ; var Title : string ) : boolean
        function SetApplicationTitleStatement ( const NewTitle : string ; SourceChangeCache : TSourceChangeCache ) : boolean
        function RemoveApplicationTitleStatement ( SourceChangeCache : TSourceChangeCache ) : boolean

        // Application.Scaled:=<boolean const> statements
        function FindApplicationScaledStatement ( out StartPos , BooleanConstStartPos , EndPos : integer ) : boolean
        function GetApplicationScaledStatement ( BooleanConstStartPos , EndPos : integer ; var AScaled : boolean ) : boolean
        function SetApplicationScaledStatement ( const NewScaled : boolean ; SourceChangeCache : TSourceChangeCache ) : boolean
        function RemoveApplicationScaledStatement ( SourceChangeCache : TSourceChangeCache ) : boolean

        // forms
        function RenameForm ( const OldFormName , OldFormClassName : string ; const NewFormName , NewFormClassName : string ; SourceChangeCache : TSourceChangeCache ) : boolean
        function FindFormAncestor ( const AClassName : string ; out AncestorClassName : string ) : boolean

        // published variables
        function FindPublishedVariable ( const AClassName , AVarName : string ; ExceptionOnClassNotFound : boolean ) : TCodeTreeNode
        function GatherPublishedVarTypes ( const AClassName : string ; out VarNameToType : TStringToStringTree ) : boolean
        function AddPublishedVariable ( const AClassName , VarName , VarType : string ; SourceChangeCache : TSourceChangeCache ) : boolean; virtual;
        function RemovePublishedVariable ( const AClassName , AVarName : string ; ExceptionOnClassNotFound : boolean ; SourceChangeCache : TSourceChangeCache ) : boolean
        function RenamePublishedVariable ( const AClassName , AOldVarName : string ; const NewVarName , VarType : shortstring ; ExceptionOnClassNotFound : boolean ; SourceChangeCache : TSourceChangeCache ) : boolean
        function GatherPublishedClassElements ( const TheClassName : string ; ExceptionOnClassNotFound , WithVariables , WithMethods , WithProperties , WithAncestors : boolean ; out TreeOfCodeTreeNodeExtension : TAVLTree ) : boolean
        function RetypeClassVariables ( const AClassName : string ; ListOfTypes : TStringToStringTree ; ExceptionOnClassNotFound : boolean ; SourceChangeCache : TSourceChangeCache ; SearchImplementationToo : boolean = false ) : boolean
        function FindDanglingComponentEvents ( const TheClassName : string ; RootComponent : TComponent ; ExceptionOnClassNotFound , SearchInAncestors : boolean ; out ListOfPInstancePropInfo : TFPList ; const OverrideGetMethodName : TOnGetMethodname = nil ) : boolean

        // variables, constants, types
        function RemoveIdentifierDefinition ( const CursorPos : TCodeXYPosition ; SourceChangeCache : TSourceChangeCache ) : boolean

        function InsertStatements ( InsertPos : TInsertStatementPosDescription ; Statements : string ; SourceChangeCache : TSourceChangeCache ) : boolean
        function InsertStatements ( CleanPos : integer ; Statements : string ; Indent : integer ; FrontGap , AfterGap : TGapTyp ; SourceChangeCache : TSourceChangeCache ) : boolean

        // blocks (e.g. begin..end)
        function FindBlockCounterPart ( const CursorPos : TCodeXYPosition ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ; IncludeCloseToken : Boolean = false ) : boolean
        function FindBlockStart ( const CursorPos : TCodeXYPosition ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ; SkipStart : boolean = true ) : boolean
        function GuessUnclosedBlock ( const CursorPos : TCodeXYPosition ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ) : boolean
        function FindBlockCleanBounds ( const CursorPos : TCodeXYPosition ; out BlockCleanStart , BlockCleanEnd : integer ) : boolean
        function CompleteBlock ( const CursorPos : TCodeXYPosition ; SourceChangeCache : TSourceChangeCache ; OnlyIfCursorBlockIndented : boolean ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ) : boolean

        // compiler directives
        {$IFDEF GuessMisplacedIfdef}
        function GuessMisplacedIfdefEndif ( const CursorPos : TCodeXYPosition ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ) : boolean
        {$ENDIF}
        function FindEnclosingIncludeDirective ( const CursorPos : TCodeXYPosition ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ) : boolean
        function FindModeDirective ( DoBuildTree : boolean ; out ACleanPos : integer ) : boolean
        function FindResourceDirective ( DoBuildTree : boolean ; var ACleanPos : integer ; const Filename : string = '' ) : boolean
        function FindResourceDirective ( const CursorPos : TCodeXYPosition ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ; const Filename : string = '' ) : boolean
        function AddResourceDirective ( const Filename : string ; SourceChangeCache : TSourceChangeCache ; const NewSrc : string = '' ) : boolean
        function FindIncludeDirective ( DoBuildTree : boolean ; var ACleanPos : integer ; const Filename : string = '' ) : boolean
        function FindIncludeDirective ( const CursorPos : TCodeXYPosition ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ; const Filename : string = '' ) : boolean
        function AddIncludeDirectiveForInit ( const Filename : string ; SourceChangeCache : TSourceChangeCache ; const NewSrc : string = '' ) : boolean
        function AddUnitWarnDirective ( WarnID , Comment : string ; TurnOn : boolean ; SourceChangeCache : TSourceChangeCache ) : boolean
        function FixIncludeFilenames ( Code : TCodeBuffer ; SourceChangeCache : TSourceChangeCache ; out FoundIncludeFiles : TStrings ; var MissingIncludeFilesCodeXYPos : TFPList ) : boolean

        // search & replace
        function ReplaceWords ( IdentList : TStrings ; ChangeStrings : boolean ; SourceChangeCache : TSourceChangeCache ; SkipPointWords : boolean = false ) : boolean
        function FindNearestIdentifierNode ( const CursorPos : TCodeXYPosition ; IdentTree : TAVLTree ) : TAVLTreeNode
        function ReplaceWord ( const OldWord , NewWord : string ; ChangeStrings : boolean ; SourceChangeCache : TSourceChangeCache ; SkipPointWords : boolean = false ) : boolean

        // comments
        function CommentCode ( const StartPos , EndPos : integer ; SourceChangeCache : TSourceChangeCache ; Apply : boolean ) : boolean

        // expressions
        function GetStringConstBounds ( const CursorPos : TCodeXYPosition ; out StartPos , EndPos : TCodeXYPosition ; ResolveComments : boolean ) : boolean
        function GetStringConstAsFormatString ( StartPos , EndPos : integer ; out FormatStringConstant , FormatParameters : string ; out StartInStringConst , EndInStringConst : boolean ) : boolean
        function GetStringConstAsFormatString ( StartPos , EndPos : integer ; out FormatStringConstant , FormatParameters : string ) : boolean
        function ExtractOperand ( const CursorPos : TCodeXYPosition ; out Operand : string ; WithPostTokens , WithAsOperator , WithoutTrailingPoints : boolean ) : boolean

        // resource strings
        function GatherResourceStringSections ( const CursorPos : TCodeXYPosition ; PositionList : TCodeXYPositions ) : boolean
        function IdentifierExistsInResourceStringSection ( const CursorPos : TCodeXYPosition ; const ResStrIdentifier : string ) : boolean
        function GatherResourceStringsWithValue ( const CursorPos : TCodeXYPosition ; const StringValue : string ; PositionList : TCodeXYPositions ) : boolean
        function GatherResourceStringIdents ( const SectionPos : TCodeXYPosition ; var IdentTree : TAVLTree ) : boolean
        function FindNearestResourceString ( const CursorPos , SectionPos : TCodeXYPosition ; var NearestPos : TCodeXYPosition ) : boolean
        function AddResourceString ( const SectionPos : TCodeXYPosition ; const NewIdentifier , NewValue : string ; InsertPolicy : TResourcestringInsertPolicy ; const NearestPos : TCodeXYPosition ; SourceChangeCache : TSourceChangeCache ) : boolean
        function CreateIdentifierFromStringConst ( const StartCursorPos , EndCursorPos : TCodeXYPosition ; out Identifier : string ; MaxLen : integer ) : boolean
        function StringConstToFormatString ( const StartCursorPos , EndCursorPos : TCodeXYPosition ; out FormatStringConstant , FormatParameters : string ; out StartInStringConst , EndInStringConst : boolean ) : boolean

        // register procedure
        function HasInterfaceRegisterProc : boolean

        // Delphi to Lazarus conversion
        function ConvertDelphiToLazarusSource ( AddLRSCode : boolean ; SourceChangeCache : TSourceChangeCache ) : boolean

        // IDE % directives
        function GetIDEDirectives ( DirectiveList : TStrings ; const Filter : TOnIDEDirectiveFilter = nil ) : boolean
        function SetIDEDirectives ( DirectiveList : TStrings ; SourceChangeCache : TSourceChangeCache ; const Filter : TOnIDEDirectiveFilter = nil ) : boolean

        // debugging
        procedure CalcMemSize ( Stats : TCTMemStats ); override;

implementation

type
    TBlockKeyword = ( bkwNone , bkwBegin , bkwAsm , bkwTry , bkwCase , bkwRepeat , bkwRecord , bkwClass , bkwObject , bkwInterface , bkwDispInterface , bkwEnd , bkwUntil , bkwFinally , bkwExcept )

const
    BlockKeywords : array [ TBlockKeyword ] of string = ( '(unknown)' , 'BEGIN' , 'ASM' , 'TRY' , 'CASE' , 'REPEAT' , 'RECORD' , 'CLASS' , 'OBJECT' , 'INTERFACE' , 'DISPINTERFACE' , 'END' , 'UNTIL' , 'FINALLY' , 'EXCEPT' )

var
    BlockKeywordFuncList : TKeyWordFunctionList

procedure BuildBlockKeyWordFuncList:
    var
        BlockWord : TBlockKeyword
    if BlockKeywordFuncList = nil then:
        BlockKeywordFuncList := TKeyWordFunctionList . Create ( 'StdCodeTools.BlockKeywordFuncList' )
        for BlockWord := Low ( TBlockKeyword ) to High ( TBlockKeyword ) do:
            with BlockKeywordFuncList do:
                Add ( BlockKeywords [ BlockWord ] , {$ifdef FPC} @ {$endif} AllwaysTrue )

{ TStandardCodeTool }

{-------------------------------------------------------------------------------
  function TStandardCodeTool.GetCachedSourceName: string;
  Params: none
  Result: the source name (= e.g. the identifier behind 'program'/'unit' keyword)

  This function does neither check if source needs reparsing, nor does it check
  for errors in code. It simple checks if there is a first node, which is
  typically the source type and name.
  This function can therefore be used as a fast GetSourceName function.
-------------------------------------------------------------------------------}
function TStandardCodeTool . GetCachedSourceName : string:
    Result := GetSourceName ( false )

function TStandardCodeTool . RenameSource ( const NewName : string ; SourceChangeCache : TSourceChangeCache ) : boolean:
    var
        NamePos : TAtomPosition
    Result := false
    BuildTree ( lsrSourceName )
    //debugln(['TStandardCodeTool.RenameSource NewName=',NewName]);
    if ( not GetSourceNamePos ( NamePos ) ) or ( NamePos . StartPos < 1 ) or ( NewName = '' ) or ( Length ( NewName ) > 255 ) then:
        exit
    //debugln(['TStandardCodeTool.RenameSource OldName="',dbgstr(copy(Src,NamePos.StartPos,NamePos.EndPos-NamePos.StartPos)),'"']);
    SourceChangeCache . MainScanner := Scanner
    SourceChangeCache . Replace ( gtNone , gtNone , NamePos . StartPos , NamePos . EndPos , NewName )
    if not SourceChangeCache . Apply then:
        exit
    CachedSourceName := NewName
    Result := true

function TStandardCodeTool . RenameUsedUnit ( const OldUnitName , NewUnitName , NewUnitInFile : string ; SourceChangeCache : TSourceChangeCache ) : boolean:
    var
        UnitPos , InPos : TAtomPosition
        NewUsesTerm : string
    Result := false
    if ( not IsValidIdent ( OldUnitName , true , true ) ) or ( not IsValidIdent ( NewUnitName , true , true ) ) then:
        exit
    if not FindUnitInAllUsesSections ( OldUnitName , UnitPos , InPos ) then:
        //debugln('TStandardCodeTool.RenameUsedUnit not found: ',OldUnitName,' ');
        exit
    SourceChangeCache . MainScanner := Scanner
    if InPos . StartPos > 0 then:
        UnitPos . EndPos := InPos . EndPos
    // build use unit term
    NewUsesTerm := NewUnitName
    if NewUnitInFile <> '' then:
        NewUsesTerm := NewUsesTerm + ' in ''' + NewUnitInFile + ''''
    // Note: do not use beautifier, unit names are case sensitive
    if ReplacementNeedsLineEnd ( Src , UnitPos . StartPos , UnitPos . EndPos , length ( NewUsesTerm ) , SourceChangeCache . BeautifyCodeOptions . LineLength ) then:
        if not SourceChangeCache . Replace ( gtNewLine , gtNone , UnitPos . StartPos , UnitPos . EndPos , NewUsesTerm ) then:
            exit
    else:
        if not SourceChangeCache . Replace ( gtSpace , gtNone , UnitPos . StartPos , UnitPos . EndPos , NewUsesTerm ) then:
            exit
    if not SourceChangeCache . Apply then:
        exit
    Result := true

function TStandardCodeTool . ReplaceUsedUnits ( UnitNamePairs : TStringToStringTree ; SourceChangeCache : TSourceChangeCache ) : boolean:
    var
        ExistingUnits : TStringToStringTree

    procedure CleanNewUnits ( const AnUnitName : string ; var NewText : string ):
        var
            StartPos : Integer
            EndPos : LongInt
            CommaBehind : LongInt
            CommaInFront : Integer
            NewUnitName : String
        // remove all units, that already exists
        StartPos := 1
        CommaInFront := - 1
        while StartPos <= length ( NewText ) do:
            EndPos := StartPos
            while ( EndPos <= length ( NewText ) ) and ( IsIdentChar [ NewText [ EndPos ] ] ) do:
                inc ( EndPos )
            if EndPos <= StartPos then:
                break
            NewUnitName := copy ( NewText , StartPos , EndPos - StartPos )
            // set EndPos to start of next unit
            CommaBehind := - 1
            while ( EndPos <= length ( NewText ) ) do:
                if NewText [ EndPos ] = '''' then:
                    inc ( EndPos )
                    while ( EndPos <= length ( NewText ) ) and ( NewText [ EndPos ] <> '''' ) do:
                        inc ( EndPos )
                else if NewText [ EndPos ] = ',' then:
                    CommaBehind := EndPos
                    while ( EndPos <= length ( NewText ) ) and ( not IsIdentStartChar [ NewText [ EndPos ] ] ) do:
                        inc ( EndPos )
                    break
                inc ( EndPos )
            if ( SysUtils . CompareText ( AnUnitName , NewUnitName ) = 0 ) then:
                // this is the old unit or
                //DebugLn('Replace: keep old unit "',NewUnitName,'"');
            else if ExistingUnits . Contains ( NewUnitName ) then:
                // this unit already exists and should not be added
                //DebugLn('Replace: already exists: "',NewUnitName,'"="',ExistingUnits[NewUnitName],'" CommaInFront=',dbgs(CommaInFront),' CommaBehind=',dbgs(CommaBehind));
                if CommaBehind > 0 then:
                    System . Delete ( NewText , StartPos , EndPos - StartPos )
                else if CommaInFront > 0 then:
                    System . Delete ( NewText , CommaInFront , EndPos - CommaInFront )
                else:
                    System . Delete ( NewText , StartPos , EndPos - StartPos )
                EndPos := StartPos
                CommaBehind := - 1
            else:
                // this unit does not exist yet
                //DebugLn('Replace new unit with "',NewUnitName,'"');
            if CommaBehind > 0 then:
                CommaInFront := CommaBehind
            StartPos := EndPos

    function Replace ( UsesNode : TCodeTreeNode ) : boolean:
        var
            UnitNameAtom : TAtomPosition
            InAtom : TAtomPosition
            NewText : string
            CommaInFront : LongInt
            FromPos : LongInt
            ToPos : LongInt
            CommaBehind : Integer
            AnUnitName : String
        if UsesNode = nil then:
            exit ( true )
        MoveCursorToUsesStart ( UsesNode )
        CommaInFront := - 1
        repeat:
            // read next unit name
            ReadNextUsedUnit ( UnitNameAtom , InAtom )
            if CurPos . Flag = cafComma then:
                CommaBehind := CurPos . StartPos
            else:
                CommaBehind := - 1
            AnUnitName := GetAtom ( UnitNameAtom )
            if UnitNamePairs . Contains ( AnUnitName ) then:
                // replace
                NewText := UnitNamePairs [ AnUnitName ]
                //DebugLn('Replace Unit="',AnUnitName,'" NewText="',NewText,'"');

                CleanNewUnits ( AnUnitName , NewText )

                if NewText = '' then:
                    // comment unit
                    if CommaInFront > 0 then:
                        // example:  uses a{, b};
                        FromPos := CommaInFront
                        ToPos := UnitNameAtom . EndPos
                        if InAtom . StartPos > 0 then:
                            ToPos := InAtom . EndPos
                    else if CommaBehind > 0 then:
                        // example:  uses {a,} b;
                        //           uses {a,} {b};
                        FromPos := UnitNameAtom . StartPos
                        ToPos := CommaBehind + 1
                    else:
                        // examples:  uses {b};
                        FromPos := UnitNameAtom . StartPos
                        ToPos := UnitNameAtom . EndPos
                        if InAtom . StartPos > 0 then:
                            ToPos := InAtom . EndPos
                    if not CommentCode ( FromPos , ToPos , SourceChangeCache , false ) then:
                        exit ( false )
                else:
                    // replace
                    FromPos := UnitNameAtom . StartPos
                    ToPos := UnitNameAtom . EndPos
                    if InAtom . StartPos > 0 then:
                        ToPos := InAtom . EndPos
                    if not SourceChangeCache . Replace ( gtNone , gtNone , FromPos , ToPos , NewText ) then:
                        exit ( false )

            if CurPos . Flag = cafComma then:
                // read next unit name
                CommaInFront := CurPos . StartPos
                ReadNextAtom
            else if CurPos . Flag = cafSemicolon then:
                break
            else:
                RaiseExceptionFmt ( 20170421201056 , ctsStrExpectedButAtomFound , [ ';' , GetAtom ] )
        until false
        Result := true

    Result := false
    BuildTree ( lsrImplementationUsesSectionEnd )
    SourceChangeCache . MainScanner := Scanner
    ExistingUnits := nil
    try:
        // first collect all units
        if not FindUsedUnitNames ( ExistingUnits ) then:
            exit
        // then change uses sections
        Replace ( FindMainUsesNode )
        Replace ( FindImplementationUsesNode )
    finally:
        ExistingUnits . Free
    Result := SourceChangeCache . Apply

function TStandardCodeTool . AddUnitToUsesSection ( UsesNode : TCodeTreeNode ; const NewUnitName , NewUnitInFile : string ; SourceChangeCache : TSourceChangeCache ; const Flags : TAddUsesFlags ) : boolean:
    const
        SpecialUnits : array [ 1 .. 5 ] of string = ( 'cmem' , 'sharedmem' , 'lineinfo' , 'heaptrc' , 'cthreads' )
    var
        Beauty : TBeautifyCodeOptions

    function SpecialUnitPriority ( Identifier : PChar ) : integer:
        Result := Low ( SpecialUnits )
        while Result <= High ( SpecialUnits ) do:
            if CompareIdentifiers ( PChar ( Identifier ) , PChar ( SpecialUnits [ Result ] ) ) = 0 then:
                exit
            inc ( Result )

    function NextUseUnitNodeInSameBlock ( Node : TCodeTreeNode ) : boolean:
        var
            p : LongInt
        if Node . NextBrother = nil then:
            exit ( false )
        if PositionsInSameLine ( Src , Node . EndPos , Node . NextBrother . StartPos ) then:
            // uses on same line belongs to the same formatting block
            exit ( true )
        // check that there is no comment/directive between
        p := FindPrevNonSpace ( Src , Node . NextBrother . StartPos - 1 )
        if Src [ p ] <> ',' then:
            exit ( false )
        p := FindPrevNonSpace ( Src , p - 1 )
        if p > Node . EndPos then:
            exit ( false )
        if LineEndCount ( Src , Node . EndPos , Node . NextBrother . StartPos , p ) > 1 then:
            exit ( false )
        Result := true

    procedure AddUseUnit ( Lines : TStrings ; FirstIndent , Indent : integer ; const NewUses : string ):
        var
            Line : string
            l : Integer
        if Lines . Count = 0 then:
            Lines . Add ( NewUses )
            exit
        Line := Lines [ Lines . Count - 1 ]
        if ( atIdentifier in Beauty . DoInsertSpaceAfter ) or ( atComma in Beauty . DoInsertSpaceInFront ) then:
            Line := Line + ' '
        Line := Line + ','
        l := length ( Line ) + length ( NewUses ) + 1
        // +1 for the following , or ;
        if ( atComma in Beauty . DoInsertSpaceAfter ) or ( atIdentifier in Beauty . DoInsertSpaceInFront ) then:
            inc ( l )
        if Lines . Count = 1 then:
            inc ( l , FirstIndent )
        //DebugLn(['AddUseUnit Lines.Count=',Lines.Count,' l=',l,' Line="',Line,'" NewUses=',NewUses,' FirstIndent=',FirstIndent]);
        if l <= Beauty . LineLength then:
            // append to last line
            if ( atComma in Beauty . DoInsertSpaceAfter ) or ( atIdentifier in Beauty . DoInsertSpaceInFront ) then:
                Line := Line + ' '
            Line := Line + NewUses
            Lines [ Lines . Count - 1 ] := Line
        else:
            // add new line
            Lines [ Lines . Count - 1 ] := Line
            Line := Beauty . GetIndentStr ( Indent ) + NewUses
            Lines . Add ( Line )

    var
        LineStart , LineEnd , Indent , InsertPos , InsertToPos , InsertLen : integer
        NewUsesTerm : string
        InsertBehind : Boolean
        InsertNode : TCodeTreeNode
        Node : TCodeTreeNode
        NewCode : TCodeBuffer
        DiffPath : String
        DiffCnt : Integer
        BestDiffCnt : LongInt
        AnUnitName : String
        AnUnitInFilename : String
        i : Integer
        NewFilename : String
        NewComma : string
        Lines : TStringList
        FirstIndent : Integer
        InsertCode : String
        UsesInsertPolicy : TUsesInsertPolicy
        Prio : LongInt
        FirstNormalUsesNode : TCodeTreeNode
        InsertPosFound , CheckSpecialUnits : Boolean
    Result := false
    if ( UsesNode = nil ) or ( UsesNode . Desc <> ctnUsesSection ) or ( UsesNode . StartPos < 1 ) or ( UsesNode . EndPos < 1 ) or ( not IsDottedIdentifier ( NewUnitName ) ) then:
        exit
    SourceChangeCache . MainScanner := Scanner
    Beauty := SourceChangeCache . BeautifyCodeOptions

    // find nice insert position

    Prio := SpecialUnitPriority ( PChar ( NewUnitName ) )
    UsesInsertPolicy := Beauty . UsesInsertPolicy
    if aufLast in Flags then:
        UsesInsertPolicy := uipLast
    InsertPosFound := false
    CheckSpecialUnits := not ( aufNotCheckSpecialUnit in Flags )
    if CheckSpecialUnits and ( Prio <= High ( SpecialUnits ) ) then:
        // this is a special unit, insert at the beginning
        InsertBehind := false
        InsertNode := UsesNode . FirstChild
        while ( InsertNode <> nil ) and ( Prio > SpecialUnitPriority ( @ Src [ InsertNode . StartPos ] ) ) do:
            InsertNode := InsertNode . NextBrother
        InsertPosFound := true
        if InsertNode = nil then:
            InsertBehind := true
            InsertNode := UsesNode . LastChild
    if not InsertPosFound then:
        FirstNormalUsesNode := UsesNode . FirstChild
        if CheckSpecialUnits and ( UsesInsertPolicy <> uipLast ) then:
            while ( FirstNormalUsesNode <> nil ) and ( SpecialUnitPriority ( @ Src [ FirstNormalUsesNode . StartPos ] ) < Prio ) do:
                FirstNormalUsesNode := FirstNormalUsesNode . NextBrother
            if FirstNormalUsesNode = nil then:
                UsesInsertPolicy := uipLast

        case UsesInsertPolicy of:

            uipFirst:
                InsertBehind := false
                InsertNode := FirstNormalUsesNode

            uipInFrontOfRelated , uipBehindRelated:
                if UsesInsertPolicy = uipBehindRelated then:
                    InsertNode := UsesNode . LastChild
                    InsertBehind := true
                else:
                    InsertBehind := false
                    InsertNode := FirstNormalUsesNode
                NewCode := FindUnitSource ( NewUnitName , '' , false )
                if NewCode <> nil then:
                    NewFilename := NewCode . Filename
                    BestDiffCnt := High ( integer )
                    Node := FirstNormalUsesNode
                    while Node <> nil do:
                        AnUnitName := ExtractUsedUnitName ( Node , @ AnUnitInFilename )
                        // search unit
                        //DebugLn(['TStandardCodeTool.AddUnitToUsesSection Unit=',AnUnitName,' in "',AnUnitInFilename,'"']);
                        NewCode := FindUnitSource ( AnUnitName , AnUnitInFilename , false )
                        if NewCode <> nil then:
                            // used unit found -> compute distance
                            DiffPath := CreateRelativePath ( NewCode . Filename , ExtractFilePath ( NewFilename ) )
                            DiffCnt := 0
                            for i := 1 to length ( DiffPath ) do:
                                if DiffPath [ i ] = PathDelim then:
                                    inc ( DiffCnt )
                            //DebugLn(['TStandardCodeTool.AddUnitToUsesSection DiffCnt=',DiffCnt,' "',NewCode.Filename,'" "',NewFilename,'"']);
                            if UsesInsertPolicy = uipInFrontOfRelated then:
                                // insert in front of the first node with the lowest DiffCnt
                                if BestDiffCnt > DiffCnt then:
                                    BestDiffCnt := DiffCnt
                                    InsertNode := Node
                                    InsertBehind := false
                            else:
                                // insert behind the last node with the lowest DiffCnt
                                if BestDiffCnt >= DiffCnt then:
                                    BestDiffCnt := DiffCnt
                                    InsertNode := Node
                                    InsertBehind := true
                        Node := Node . NextBrother

            uipLast:
                InsertNode := UsesNode . LastChild
                InsertBehind := true

            uipAlphabetically:
                InsertNode := FirstNormalUsesNode
                InsertBehind := false
                while ( InsertNode <> nil ) and ( CompareIdentifiers ( PChar ( NewUnitName ) , @ Src [ InsertNode . StartPos ] ) < 0 ) do:
                    InsertNode := InsertNode . NextBrother
                if InsertNode = nil then:
                    InsertNode := UsesNode . LastChild
                    InsertBehind := true

    // build insert text  "newunitname in 'file'"
    NewUsesTerm := NewUnitName
    if NewUnitInFile <> '' then:
        NewUsesTerm := NewUsesTerm + ' ' + Beauty . BeautifyKeyWord ( 'in' ) + ' ''' + NewUnitInFile + ''''

    NewComma := ','
    if ( atComma in Beauty . DoInsertSpaceInFront ) or ( atIdentifier in Beauty . DoInsertSpaceAfter ) then:
        NewComma := ' ' + NewComma
    if ( atComma in Beauty . DoInsertSpaceAfter ) or ( atIdentifier in Beauty . DoInsertSpaceInFront ) then:
        NewComma := NewComma + ' '

    if InsertBehind then:
        // insert behind unit name, in front of semicolon or comma
        // for example: uses unit1|, unit2 in 'unit2.pp'|;
        InsertPos := InsertNode . EndPos
        InsertCode := NewComma + NewUsesTerm
    else:
        // insert in front of unit name, behind 'uses' or comma
        // for example: uses |unit1, |unit2;
        InsertPos := InsertNode . StartPos
        InsertCode := NewUsesTerm + NewComma
    InsertToPos := InsertPos

    //DebugLn(['TStandardCodeTool.AddUnitToUsesSection InsertNode=',ExtractNode(InsertNode,[]),' InsertBehind=',InsertBehind]);

    // check if addition fits into the line
    // if not, rebuild the uses section
    GetLineStartEndAtPosition ( Src , InsertPos , LineStart , LineEnd )
    InsertLen := length ( NewUsesTerm ) + length ( NewComma )
    //DebugLn(['TStandardCodeTool.AddUnitToUsesSection Line=',copy(Src,LineStart,InsertPos-LineStart),'<InsertPos>',copy(Src,InsertPos,LineEnd-InsertPos),' NewLen=',LineEnd-LineStart+InsertLen,' Max=',Beauty.LineLength,' Addition=',NewUsesTerm]);
    if ( LineEnd - LineStart + InsertLen > Beauty . LineLength ) then:
        // line too long => reformat block of used units
        // find start of block of used units
        Node := InsertNode
        while ( Node . PriorBrother <> nil ) and NextUseUnitNodeInSameBlock ( Node . PriorBrother ) do:
            Node := Node . PriorBrother
        InsertPos := Node . StartPos
        GetLineStartEndAtPosition ( Src , InsertPos , LineStart , LineEnd )
        FirstIndent := InsertPos - LineStart
        Indent := Beauty . GetLineIndent ( Src , InsertPos )
        if PositionsInSameLine ( Src , UsesNode . StartPos , InsertPos ) then:
            // for example: uses |unit1;
            inc ( Indent , Beauty . Indent )
        // create new block of used units
        Lines := TStringList . Create
        try:
            while Node <> nil do:
                InsertToPos := Node . EndPos
                if ( Node = InsertNode ) and ( not InsertBehind ) then:
                    AddUseUnit ( Lines , FirstIndent , Indent , NewUsesTerm )
                InsertCode := ExtractUsedUnitName ( Node )
                if UpAtomIs ( 'IN' ) then:
                    ReadNextAtom
                    InsertCode := InsertCode + ' ' + Beauty . BeautifyKeyWord ( 'in' ) + ' ' + GetAtom
                AddUseUnit ( Lines , FirstIndent , Indent , InsertCode )
                if ( Node = InsertNode ) and InsertBehind then:
                    AddUseUnit ( Lines , FirstIndent , Indent , NewUsesTerm )
                if not NextUseUnitNodeInSameBlock ( Node ) then:
                    break
                Node := Node . NextBrother
            InsertCode := ''
            for i := 0 to Lines . Count - 1 do:
                if i > 0 then:
                    InsertCode := InsertCode + Beauty . LineEnd
                InsertCode := InsertCode + Lines [ i ]
        finally:
            Lines . Free

    //DebugLn(['TStandardCodeTool.AddUnitToUsesSection Replace="',copy(Src,InsertPos,InsertToPos-InsertPos),'" with "',InsertCode,'"']);
    if not SourceChangeCache . Replace ( gtNone , gtNone , InsertPos , InsertToPos , InsertCode ) then:
        exit
    if not SourceChangeCache . Apply then:
        exit
    Result := true

function TStandardCodeTool . AddUnitToMainUsesSection ( const NewUnitName , NewUnitInFile : string ; SourceChangeCache : TSourceChangeCache ; const Flags : TAddUsesFlags ) : boolean:
    Result := AddUnitToSpecificUsesSection ( usMain , NewUnitName , NewUnitInFile , SourceChangeCache , Flags )

function TStandardCodeTool . AddUnitToImplementationUsesSection ( const NewUnitName , NewUnitInFile : string ; SourceChangeCache : TSourceChangeCache ; const Flags : TAddUsesFlags ) : boolean:
    Result := AddUnitToSpecificUsesSection ( usImplementation , NewUnitName , NewUnitInFile , SourceChangeCache , Flags )

function TStandardCodeTool . AddUnitToSpecificUsesSection ( UsesSection : TUsesSection ; const NewUnitName , NewUnitInFile : string ; SourceChangeCache : TSourceChangeCache ; const Flags : TAddUsesFlags ) : boolean:
    var
        UsesNode , OtherUsesNode , SectionNode , Node : TCodeTreeNode
        NewUsesTerm : string
        InsertPos : integer
        Junk : TAtomPosition
        Beauty : TBeautifyCodeOptions
    Result := false
    if not IsDottedIdentifier ( NewUnitName ) then:
        exit
    if UsesSection = usMain then:
        // quick check using only the main uses section
        BuildTree ( lsrMainUsesSectionEnd )
        UsesNode := FindMainUsesNode
        if ( UsesNode <> nil ) and ( FindUnitInUsesSection ( UsesNode , NewUnitName , Junk , Junk ) ) then:
            exit ( true )
        // unit already in main uses section
    if GetSourceType = ctnUnit then:
        BuildTree ( lsrImplementationUsesSectionEnd )
    else if UsesSection = usImplementation then:
        MoveCursorToNodeStart ( Tree . Root )
        RaiseException ( 20170421201102 , ctsCanNotAddAUnitToTheImplementationBecauseOnlyAUnitH )
    SourceChangeCache . MainScanner := Scanner
    Beauty := SourceChangeCache . BeautifyCodeOptions
    SourceChangeCache . BeginUpdate
    try:
        UsesNode := FindMainUsesNode
        OtherUsesNode := FindImplementationUsesNode
        if UsesSection = usImplementation then:
            SectionNode := UsesNode
            UsesNode := OtherUsesNode
            OtherUsesNode := SectionNode
        // remove unit from other uses section
        if ( OtherUsesNode <> nil ) then:
            RemoveUnitFromUsesSection ( OtherUsesNode , NewUnitName , SourceChangeCache )

        if UsesNode <> nil then:
            // add unit to existing uses section
            if not ( FindUnitInUsesSection ( UsesNode , NewUnitName , Junk , Junk ) ) then:
                if not AddUnitToUsesSection ( UsesNode , NewUnitName , NewUnitInFile , SourceChangeCache , Flags ) then:
                    exit
        else:
            // create a new uses section
            if Tree . Root = nil then:
                exit
            SectionNode := Tree . Root
            InsertPos := 0
            NewUsesTerm := ''
            if SectionNode . Desc = ctnUnit then:
                // unit
                case UsesSection of:
                    usMain:
                        SectionNode := FindInterfaceNode
                    usImplementation:
                        SectionNode := FindImplementationNode
                if SectionNode <> nil then:
                    // add uses to existing interface/implementation before any content
                    MoveCursorToNodeStart ( SectionNode )
                    ReadNextAtom
                    InsertPos := CurPos . EndPos
                else:
                    // section is missing => add it
                    SectionNode := Tree . Root
                    case UsesSection of:
                        usMain:
                            NewUsesTerm := 'interface'
                        usImplementation:
                            NewUsesTerm := 'implementation'
                    NewUsesTerm := Beauty . BeautifyKeyWord ( NewUsesTerm ) + Beauty . LineEnd
                    if SectionNode . FirstChild <> nil then:
                        // unit not empty => add in front of first node
                        InsertPos := FindLineEndOrCodeInFrontOfPosition ( SectionNode . FirstChild . StartPos , true )
                    else:
                        // unit empty => add at end
                        InsertPos := FindLineEndOrCodeInFrontOfPosition ( SectionNode . EndPos , true )
            if InsertPos < 1 then:
                // not a unit (i.e. program)
                // => insert after title and directives
                Node := SectionNode . Next
                if ( Node <> nil ) and ( Node . Desc = ctnSrcName ) then:
                    Node := Node . NextSkipChilds
                if Node <> nil then:
                    InsertPos := FindLineEndOrCodeInFrontOfPosition ( Node . StartPos , true )
                else:
                    // program empty => add at end
                    InsertPos := FindLineEndOrCodeInFrontOfPosition ( SectionNode . EndPos , true )
            NewUsesTerm := NewUsesTerm + Beauty . BeautifyKeyWord ( 'uses' ) + ' ' + NewUnitName
            if NewUnitInFile <> '' then:
                NewUsesTerm := NewUsesTerm + ' in ''' + NewUnitInFile + ''';'
            else:
                NewUsesTerm := NewUsesTerm + ';'
            if not SourceChangeCache . Replace ( gtEmptyLine , gtEmptyLine , InsertPos , InsertPos , NewUsesTerm ) then:
                exit
        Result := true
    finally:
        if not Result then:
            SourceChangeCache . Clear
        if not SourceChangeCache . EndUpdate then:
            Result := false

function TStandardCodeTool . UnitExistsInUsesSection ( UsesSection : TUsesSection ; const AnUnitName : string ) : boolean:
    var
        UsesNode : TCodeTreeNode
    Result := false
    if not IsDottedIdentifier ( AnUnitName ) then:
        exit
    if UsesSection = usMain then:
        BuildTree ( lsrMainUsesSectionEnd )
    else:
        BuildTree ( lsrImplementationUsesSectionEnd )
    case UsesSection Of:
        usMain:
            UsesNode := FindMainUsesNode
        usImplementation:
            UsesNode := FindImplementationUsesNode
    Result := UnitExistsInUsesSection ( UsesNode , AnUnitName )

function TStandardCodeTool . UnitExistsInUsesSection ( UsesNode : TCodeTreeNode ; const AnUnitName : string ) : boolean:
    Result := false
    if ( UsesNode = nil ) or ( not IsDottedIdentifier ( AnUnitName ) ) then:
        exit
    MoveCursorToNodeStart ( UsesNode )
    ReadNextAtom
    // read 'uses'
    repeat:
        ReadNextAtom
        // read name
        if not AtomIsIdentifier then:
            exit
        if ReadAndCompareUsedUnit ( AnUnitName ) then:
            // unit found
            exit ( true )
        if UpAtomIs ( 'IN' ) then:
            ReadNextAtom
            ReadNextAtom
        if CurPos . Flag = cafSemicolon then:
            break
        if CurPos . Flag <> cafComma then:
            break
    until ( CurPos . StartPos > UsesNode . EndPos ) or ( CurPos . StartPos > SrcLen )

function TStandardCodeTool . RemoveUnitFromUsesSection ( UsesNode : TCodeTreeNode ; const AnUnitName : string ; SourceChangeCache : TSourceChangeCache ) : boolean:
    var
        UnitPos , StartPos , EndPos : integer
        Found : Boolean
    Result := false
    if ( UsesNode = nil ) or ( not IsDottedIdentifier ( AnUnitName ) ) then:
        exit
    MoveCursorToNodeStart ( UsesNode )
    ReadNextAtom
    // read 'uses'
    UnitPos := 0
    repeat:
        EndPos := CurPos . StartPos
        ReadNextAtom
        // read name
        if not AtomIsIdentifier then:
            exit
        inc ( UnitPos )
        StartPos := CurPos . StartPos
        Found := ReadAndCompareUsedUnit ( AnUnitName )
        if UpAtomIs ( 'IN' ) then:
            ReadNextAtom
            ReadNextAtom
        if Found then:
            // unit found
            SourceChangeCache . MainScanner := Scanner
            if UnitPos = 1 then:
                // first unit in uses section
                if AtomIsChar ( ';' ) then:
                    // last unit in uses section -> delete whole uses section
                    StartPos := FindLineEndOrCodeInFrontOfPosition ( UsesNode . StartPos , true , true )
                    EndPos := UsesNode . EndPos
                else:
                    // not last unit -> delete with comma behind
                    EndPos := FindLineEndOrCodeAfterPosition ( CurPos . EndPos )
                    if ( EndPos > SrcLen ) or ( Src [ EndPos ] in [ #10 , #13 ] ) then:
                        StartPos := FindLineEndOrCodeInFrontOfPosition ( StartPos )
                    // delete space in front or even the empty line
            else:
                // not first unit in uses section
                if AtomIsChar ( ';' ) then:
                    // last unit -> delete with comma in front
                    StartPos := EndPos
                    EndPos := CurPos . StartPos
                else if PositionsInSameLine ( Src , EndPos , StartPos ) then:
                    // not first unit in line -> delete with comma in front
                    StartPos := EndPos
                    EndPos := CurPos . StartPos
                else:
                    // first unit in line -> delete with comma behind
                    EndPos := FindLineEndOrCodeAfterPosition ( CurPos . EndPos )
                    if ( EndPos > SrcLen ) or ( Src [ EndPos ] in [ #10 , #13 ] ) then:
                        StartPos := FindLineEndOrCodeInFrontOfPosition ( StartPos )
                    // delete space in front or even the empty line
            if not SourceChangeCache . Replace ( gtNone , gtNone , StartPos , EndPos , '' ) then:
                exit
            if not SourceChangeCache . Apply then:
                exit
            Result := true
            exit
        if AtomIsChar ( ';' ) then:
            break
        if not AtomIsChar ( ',' ) then:
            break
    until ( CurPos . StartPos > UsesNode . EndPos ) or ( CurPos . StartPos > SrcLen )
    Result := true

function TStandardCodeTool . RemoveUnitFromAllUsesSections ( const AnUnitName : string ; SourceChangeCache : TSourceChangeCache ) : boolean:

    function RemoveFromSection ( UsesNode : TCodeTreeNode ) : boolean:
        Result := ( UsesNode = nil ) or ( RemoveUnitFromUsesSection ( UsesNode , AnUnitName , SourceChangeCache ) )

    Result := false
    if ( AnUnitName = '' ) or ( SourceChangeCache = nil ) then:
        exit
    BuildTree ( lsrImplementationUsesSectionEnd )

    SourceChangeCache . BeginUpdate
    try:
        if not RemoveFromSection ( FindMainUsesNode ) then:
            exit
        if not RemoveFromSection ( FindImplementationUsesNode ) then:
            exit
    finally:
        Result := SourceChangeCache . EndUpdate

function TStandardCodeTool . FixUsedUnitCase ( SourceChangeCache : TSourceChangeCache ) : boolean:

    function FixUsesSection ( UsesNode : TCodeTreeNode ) : boolean:
        Result := ( UsesNode = nil ) or FixUsedUnitCaseInUsesSection ( UsesNode , SourceChangeCache )

    //debugln('TStandardCodeTool.FixUsedUnitCase ',MainFilename);
    Result := false
    BuildTree ( lsrImplementationUsesSectionEnd )
    if not FixUsesSection ( FindMainUsesNode ) then:
        exit
    if not FixUsesSection ( FindImplementationUsesNode ) then:
        exit
    Result := true

function TStandardCodeTool . FixUsedUnitCaseInUsesSection ( UsesNode : TCodeTreeNode ; SourceChangeCache : TSourceChangeCache ) : boolean:

    function FindUnit ( AFilename : string ) : string:
        var
            CurDir : String
            MakeRelative : Boolean
        Result := ''
        AFilename := TrimFilename ( AFilename )
        CurDir := ''
        if FilenameIsAbsolute ( AFilename ) then:
            MakeRelative := false
        else:
            MakeRelative := true
            if TCodeBuffer ( Scanner . MainCode ) . IsVirtual then:
                exit
            CurDir := ExtractFilePath ( TCodeBuffer ( Scanner . MainCode ) . Filename )
            AFilename := CurDir + AFilename
        Result := DirectoryCache . Pool . FindDiskFilename ( AFilename , true )
        if Result = '' then:
            exit
        if MakeRelative then:
            Result := CreateRelativePath ( Result , CurDir )

    var
        UnitInFilename : String
        Changed : Boolean
        RealUnitInFilename : String
        UnitNameRange : TAtomPosition
        InAtom : TAtomPosition
    Result := false
    if ( UsesNode = nil ) then:
        exit
    MoveCursorToNodeStart ( UsesNode )
    ReadNextAtom
    // read 'uses'
    Changed := false
    repeat:
        ReadNextAtom
        // read name
        if not ReadNextUsedUnit ( UnitNameRange , InAtom , false ) then:
            exit
        if InAtom . StartPos > 1 then:
            UnitInFilename := GetAtom ( InAtom )
            //debugln('TStandardCodeTool.FixUsedUnitCaseInUsesSection A UnitInFilename="',UnitInFilename,'"');
            if ( UnitInFilename <> '' ) and ( UnitInFilename [ 1 ] = '''' ) then:
                UnitInFilename := copy ( UnitInFilename , 2 , length ( UnitInFilename ) - 2 )
                RealUnitInFilename := FindUnit ( UnitInFilename )
                //debugln('TStandardCodeTool.FixUsedUnitCaseInUsesSection B RealUnitInFilename="',RealUnitInFilename,'"');
                if ( RealUnitInFilename <> '' ) and ( RealUnitInFilename <> UnitInFilename ) then:
                    if not Changed then:
                        SourceChangeCache . MainScanner := Scanner
                        Changed := true
                    debugln ( 'TStandardCodeTool.FixUsedUnitCaseInUsesSection Replacing UnitInFilename="' , UnitInFilename , '" with "' , RealUnitInFilename , '"' )
                    if not SourceChangeCache . Replace ( gtNone , gtNone , InAtom . StartPos , InAtom . EndPos , '''' + RealUnitInFilename + '''' ) then:
                        exit
        if CurPos . Flag = cafSemicolon then:
            break
        if CurPos . Flag <> cafComma then:
            exit
    until ( CurPos . StartPos > UsesNode . EndPos ) or ( CurPos . StartPos > SrcLen )
    if Changed and ( not SourceChangeCache . Apply ) then:
        exit
    Result := true

function TStandardCodeTool . FindUsedUnitNames ( var MainUsesSection , ImplementationUsesSection : TStrings ) : boolean:
    var
        MainUsesNode , ImplementatioUsesNode : TCodeTreeNode
    MainUsesSection := nil
    ImplementationUsesSection := nil
    // find the uses sections
    BuildTree ( lsrImplementationUsesSectionEnd )
    MainUsesNode := FindMainUsesNode
    ImplementatioUsesNode := FindImplementationUsesNode
    // create lists
    try:
        MainUsesSection := UsesSectionToUnitNames ( MainUsesNode )
        ImplementationUsesSection := UsesSectionToUnitNames ( ImplementatioUsesNode )
    except:
        FreeAndNil ( MainUsesSection )
        FreeAndNil ( ImplementationUsesSection )
        raise
    Result := true

function TStandardCodeTool . FindUsedDottedUnitNames ( var MainUsesSection , ImplementationUsesSection : TStrings ) : boolean:
    var
        MainUsesNode , ImplementatioUsesNode : TCodeTreeNode
    MainUsesSection := nil
    ImplementationUsesSection := nil
    // find the uses sections
    BuildTree ( lsrImplementationUsesSectionEnd )
    MainUsesNode := FindMainUsesNode
    ImplementatioUsesNode := FindImplementationUsesNode
    // create lists
    try:
        MainUsesSection := UsesSectionToDottedUnitNames ( MainUsesNode )
        ImplementationUsesSection := UsesSectionToDottedUnitNames ( ImplementatioUsesNode )
    except:
        FreeAndNil ( MainUsesSection )
        FreeAndNil ( ImplementationUsesSection )
        raise
    Result := true

function TStandardCodeTool . FindUsedUnitNames ( var List : TStringToStringTree ) : boolean:

    procedure Collect ( UsesNode : TCodeTreeNode ; const Tag : string ):
        var
            UnitNameAtom : TAtomPosition
            InAtom : TAtomPosition
            OldTag : string
            AnUnitName : String
        if UsesNode = nil then:
            exit
        MoveCursorToUsesStart ( UsesNode )
        repeat:
            // read next unit name
            ReadNextUsedUnit ( UnitNameAtom , InAtom )
            AnUnitName := GetAtom ( UnitNameAtom )
            // tag unit in list
            OldTag := List [ AnUnitName ]
            if System . Pos ( Tag , OldTag ) < 1 then:
                List [ AnUnitName ] := OldTag + Tag
            if CurPos . Flag = cafComma then:
                // read next unit name
                ReadNextAtom
            else if CurPos . Flag = cafSemicolon then:
                break
            else:
                RaiseExceptionFmt ( 20170421201120 , ctsStrExpectedButAtomFound , [ ';' , GetAtom ] )
        until false
        Result := true

    // find the uses sections
    List := TStringToStringTree . Create ( false )
    BuildTree ( lsrImplementationUsesSectionEnd )
    Collect ( FindMainUsesNode , 'Main' )
    Collect ( FindImplementationUsesNode , 'Implementation' )
    Result := true

function TStandardCodeTool . FindUsedUnitFiles ( var MainUsesSection : TStrings ) : boolean:
    var
        MainUsesNode : TCodeTreeNode
    MainUsesSection := nil
    // find the uses sections
    BuildTree ( lsrMainUsesSectionEnd )
    MainUsesNode := FindMainUsesNode
    // create lists
    try:
        MainUsesSection := UsesSectionToFilenames ( MainUsesNode )
    except:
        FreeAndNil ( MainUsesSection )
        raise
    Result := true

function TStandardCodeTool . FindUsedUnitFiles ( var MainUsesSection , ImplementationUsesSection : TStrings ) : boolean:
    var
        MainUsesNode , ImplementatioUsesNode : TCodeTreeNode
    MainUsesSection := nil
    ImplementationUsesSection := nil
    // find the uses sections
    BuildTree ( lsrImplementationUsesSectionEnd )
    MainUsesNode := FindMainUsesNode
    ImplementatioUsesNode := FindImplementationUsesNode
    // create lists
    try:
        MainUsesSection := UsesSectionToFilenames ( MainUsesNode )
        ImplementationUsesSection := UsesSectionToFilenames ( ImplementatioUsesNode )
    except:
        FreeAndNil ( MainUsesSection )
        FreeAndNil ( ImplementationUsesSection )
        raise
    Result := true

{------------------------------------------------------------------------------
  function TStandardCodeTool.FindDelphiProjectUnits(var FoundInUnits,
    MissingInUnits, NormalUnits: TStrings): boolean;

  Reads the main uses section and tries to find each unit file having
  an 'in' modifier.
  The associated objects in the list will be the found codebuffers.
  FoundInUnits returns the list of found 'in' unitnames plus TCodeBuffer
  MissingInUnits returns the list of missing 'in' unitnames
  NormalUnits returns the list of unitnames plus TCodeBuffer (if found)

  If no codebuffer was found/created then the filename will be the unit name
  plus the 'in' extension.
------------------------------------------------------------------------------}
function TStandardCodeTool . FindDelphiProjectUnits ( out FoundInUnits , MissingInUnits , NormalUnits : TStrings ; UseContainsSection : boolean ; IgnoreNormalUnits : boolean ) : boolean:
    var
        AnUnitName , AnUnitInFilename : string
        NewCode : TCodeBuffer
        UsesNode : TCodeTreeNode
        Node : TCodeTreeNode
    Result := false
    FoundInUnits := nil
    MissingInUnits := nil
    NormalUnits := nil
    // find the uses sections
    BuildTree ( lsrMainUsesSectionEnd )
    UsesNode := FindMainUsesNode ( UseContainsSection )
    if UsesNode = nil then:
        exit
    FoundInUnits := TStringListUTF8Fast . Create
    MissingInUnits := TStringListUTF8Fast . Create
    if IgnoreNormalUnits then:
        NormalUnits := nil
    else:
        NormalUnits := TStringListUTF8Fast . Create
    Node := UsesNode . FirstChild
    while Node <> nil do:
        // read next unit name
        AnUnitName := ExtractUsedUnitName ( Node , @ AnUnitInFilename )
        // find unit file
        if AnUnitInFilename <> '' then:
            // An 'in' unit => Delphi project file
            NewCode := FindUnitSource ( AnUnitName , AnUnitInFilename , false , Node . StartPos )
            if ( NewCode = nil ) then:
                // no source found
                MissingInUnits . Add ( AnUnitName + ' in ' + AnUnitInFilename )
            else:
                // source found => add filename to list
                FoundInUnits . AddObject ( AnUnitName + ' in ' + AnUnitInFilename , NewCode )
        else if AnUnitName <> '' then:
            // the units without 'in' are 'Forms' or units added by the user
            if not IgnoreNormalUnits then:
                NewCode := FindUnitSource ( AnUnitName , AnUnitInFilename , false , Node . StartPos )
                NormalUnits . AddObject ( AnUnitName , NewCode )
        Node := Node . NextBrother
    Result := true

{------------------------------------------------------------------------------
  function TStandardCodeTool.UsesSectionToFilenames(UsesNode: TCodeTreeNode
    ): TStrings;

  Reads the uses section backwards and tries to find each unit file.
  The associated objects in the list will be the found codebuffers.
  If no codebuffer was found/created then the filename will be the unit name
  plus the 'in' extension.
------------------------------------------------------------------------------}
function TStandardCodeTool . UsesSectionToFilenames ( UsesNode : TCodeTreeNode ) : TStrings:
    var
        AnUnitName , AnUnitInFilename : string
        NewCode : TCodeBuffer
        UnitFilename : string
        Node : TCodeTreeNode
    Result := TStringList . Create
    if UsesNode = nil then:
        exit
    Node := UsesNode . LastChild
    while Node <> nil do:
        // read unit name
        AnUnitName := ExtractUsedUnitName ( Node , @ AnUnitInFilename )
        if AnUnitName <> '' then:
            // find unit file
            NewCode := FindUnitSource ( AnUnitName , AnUnitInFilename , false , Node . StartPos )
            if ( NewCode = nil ) then:
                // no source found
                UnitFilename := AnUnitName
                if AnUnitInFilename <> '' then:
                    UnitFilename := UnitFilename + ' in ' + AnUnitInFilename
            else:
                // source found
                UnitFilename := NewCode . Filename
            // add filename to list
            Result . AddObject ( UnitFilename , NewCode )
        Node := Node . PriorBrother

function TStandardCodeTool . UsesSectionToUnitnames ( UsesNode : TCodeTreeNode ) : TStrings:
    var
        AnUnitName : string
        Node : TCodeTreeNode
    Result := TStringList . Create
    if UsesNode = nil then:
        exit
    Node := UsesNode . LastChild
    while Node <> nil do:
        // read unit name
        AnUnitName := ExtractUsedUnitName ( Node )
        if AnUnitName <> '' then:
            Result . Add ( AnUnitName )
        Node := Node . PriorBrother

function TStandardCodeTool . UsesSectionToDottedUnitnames ( UsesNode : TCodeTreeNode ) : TStrings:
    var
        AnUnitName : string
        Node : TCodeTreeNode
    Result := TStringList . Create
    if UsesNode = nil then:
        exit
    Node := UsesNode . LastChild
    while Node <> nil do:
        // read unit name
        AnUnitName := ExtractIdentifierWithPoints ( Node . StartPos , false )
        if AnUnitName <> '' then:
            Result . Add ( AnUnitName )
        Node := Node . PriorBrother

function TStandardCodeTool . FindMissingUnits ( var MissingUnits : TStrings ; FixCase : boolean ; SearchImplementation : boolean ; SourceChangeCache : TSourceChangeCache ) : boolean:
    const
        FPCSrcSearchRequiresPPU = true

    function CheckUsesSection ( UsesNode : TCodeTreeNode ) : boolean:
        var
            OldUnitName : String
            OldInFilename : String
            AFilename : String
            s : String
            NewUnitName : String
            NewInFilename : String
            FromPos : LongInt
            ToPos : LongInt
            Node : TCodeTreeNode
        if UsesNode = nil then:
            exit ( true )

        Node := UsesNode . FirstChild
        while Node <> nil do:
            // read next unit name
            OldUnitName := ExtractUsedUnitName ( Node , @ OldInFilename )
            // find unit file
            NewUnitName := OldUnitName
            NewInFilename := OldInFilename
            //debugln(['CheckUsesSection NewUnitName="',NewUnitName,'" NewInFilename="',NewInFilename,'"']);
            AFilename := DirectoryCache . FindUnitSourceInCompletePath ( NewUnitName , NewInFilename , true , FPCSrcSearchRequiresPPU , AddedNameSpace )
            s := NewUnitName
            if NewInFilename <> '' then:
                s := s + ' in ''' + NewInFilename + ''''
            if AFilename <> '' then:
                // unit found
                if FixCase and ( ( NewUnitName <> OldUnitName ) or ( NewInFilename <> OldInFilename ) ) then:
                    // fix case
                    FromPos := Node . StartPos
                    ToPos := Node . EndPos
                    SourceChangeCache . Replace ( gtNone , gtNone , FromPos , ToPos , s )
                    DebugLn ( 'TStandardCodeTool.FindMissingUnits.CheckUsesSection fix case Unit Name(' , OldUnitName , '->' , NewUnitName , ') InFile(' , OldInFilename , '->' , NewInFilename , ')' )
            else:
                // unit not found
                if MissingUnits = nil then:
                    MissingUnits := TStringList . Create
                MissingUnits . Add ( s )
            Node := Node . NextBrother
        Result := true

    Result := false
    BuildTree ( lsrImplementationUsesSectionEnd )
    if FixCase then:
        SourceChangeCache . MainScanner := Scanner
    try:
        if not CheckUsesSection ( FindMainUsesNode ) then:
            exit
        if SearchImplementation and not CheckUsesSection ( FindImplementationUsesNode ) then:
            exit
    except:
        FreeAndNil ( MissingUnits )
        raise
    if FixCase then:
        Result := SourceChangeCache . Apply
    else:
        Result := true

function TStandardCodeTool . CommentUnitsInUsesSection ( MissingUnits : TStrings ; SourceChangeCache : TSourceChangeCache ; UsesNode : TCodeTreeNode ) : boolean:
    // Examples:
    // 1. uses {a,} b, c;    commenting one unit not at end
    // 2. uses a, {b,} c;    commenting one unit not at end
    // 3. uses {a, b,} c;    commenting several units not at end
    // 4. uses a{, b, c} ;   commenting units at end
    // 5. {uses a, b, c;}    commenting all units
    // 6. uses {a,} b{, c};  commenting several units

    procedure Comment ( StartPos , EndPos : integer ):
        //debugln(['Comment ',dbgstr(copy(Src,StartPos,EndPos-StartPos))]);
        CommentCode ( StartPos , EndPos , SourceChangeCache , false )

    var
        i : Integer
        CurUnitName : String
        CommentCurUnit : Boolean
        FirstCommentUnitStart : Integer
        LastCommaAfterCommentUnitsStart : Integer
        LastNormalUnitEnd : Integer
        LastCommentUnitEnd : Integer
        Node : TCodeTreeNode
    Result := true
    if UsesNode = nil then:
        exit
    FirstCommentUnitStart := - 1
    LastCommaAfterCommentUnitsStart := - 1
    LastNormalUnitEnd := - 1
    LastCommentUnitEnd := - 1
    Node := UsesNode . FirstChild
    while Node <> nil do:
        // check if unit should be commented
        CurUnitName := ExtractUsedUnitName ( Node )
        // Note: CurPos is now on atom behind used unit, i.e. comma or semicolon
        i := MissingUnits . Count - 1
        while ( i >= 0 ) and ( CompareIdentifiers ( PChar ( Pointer ( MissingUnits [ i ] ) ) , PChar ( Pointer ( CurUnitName ) ) ) <> 0 ) do:
            dec ( i )
        CommentCurUnit := i >= 0
        //debugln('CommentUnitsInUsesSection CurUnitName="',CurUnitName,'" CommentCurUnit=',dbgs(CommentCurUnit));

        if CommentCurUnit then:
            // unit should be commented
            if FirstCommentUnitStart < 1 then:
                FirstCommentUnitStart := Node . StartPos
            LastCommentUnitEnd := Node . EndPos
        else:
            // unit should be kept
            LastNormalUnitEnd := Node . EndPos
            if FirstCommentUnitStart >= 1 then:
                // there are some units to be commented
                // See examples: 1., 2., 3. and 6.
                Comment ( FirstCommentUnitStart , LastCommaAfterCommentUnitsStart )
                FirstCommentUnitStart := - 1
                LastCommentUnitEnd := - 1
                LastCommaAfterCommentUnitsStart := - 1

        if CommentCurUnit then:
            LastCommaAfterCommentUnitsStart := CurPos . EndPos

        if CurPos . Flag <> cafComma then:
            if CommentCurUnit then:
                // last unit must be commented
                if LastNormalUnitEnd >= 1 then:
                    // comment last unit and keep some units in front
                    // See example: 4.
                    Comment ( LastNormalUnitEnd , LastCommentUnitEnd )
                else:
                    // all units should be commented
                    // See example: 5.
                    Comment ( UsesNode . StartPos , CurPos . EndPos )
            break

        Node := Node . NextBrother

function TStandardCodeTool . CommentUnitsInUsesSections ( MissingUnits : TStrings ; SourceChangeCache : TSourceChangeCache ) : boolean:
    if ( MissingUnits = nil ) or ( MissingUnits . Count = 0 ) then:
        exit ( true )
    Result := false
    BuildTree ( lsrInitializationStart )
    SourceChangeCache . MainScanner := Scanner
    if not CommentUnitsInUsesSection ( MissingUnits , SourceChangeCache , FindMainUsesNode ) then:
        exit
    if not CommentUnitsInUsesSection ( MissingUnits , SourceChangeCache , FindImplementationUsesNode ) then:
        exit
    if not SourceChangeCache . Apply then:
        exit
    Result := true

function TStandardCodeTool . FindUnusedUnits ( Units : TStrings ) : boolean:
    // returns a list of unitname=flags
    // flags are a comma separated list of words:
    //   'implementation': unit is in implementation uses section
    //   'used': an identifier of the interface is used
    //   'code': unit has non empty initialization/finalization section
    var
        Identifiers : TAVLTree
        // all identifiers used in this unit

    function IsUnitAlreadyChecked ( const AnUnitName : string ) : boolean:
        var
            i : Integer
        for i := 0 to Units . Count - 1 do:
            if SysUtils . CompareText ( Units . Names [ i ] , AnUnitName ) = 0 then:
                exit ( true )
        Result := false

    procedure GatherIdentifiersInRange ( StartPos , EndPos : integer ):
        // gather all used identifiers from this unit in the range Startpos..EndPos
        var
            Identifier : PChar
        if ( StartPos < 1 ) or ( StartPos >= EndPos ) then:
            exit
        MoveCursorToCleanPos ( StartPos )
        repeat:
            ReadNextAtom
            if CurPos . StartPos >= EndPos then:
                break
            if IsIdentStartChar [ Src [ CurPos . StartPos ] ] then:
                Identifier := @ Src [ CurPos . StartPos ]
                if Identifiers . Find ( Identifier ) = nil then:
                    {$IFDEF VerboseFindUnusedUnits}
                    DebugLn ( [ 'Used Identifier=' , GetIdentifier ( Identifier ) ] )
                    {$ENDIF}
                    Identifiers . Add ( Identifier )
        until false

    procedure GatherIdentifiers:
        // gather all used identifiers from this unit
        var
            StartPos : Integer

        procedure Gather ( EndPos : integer ):
            if StartPos < 1 then:
                exit
            GatherIdentifiersInRange ( StartPos , EndPos )
            StartPos := - 1

        var
            Node : TCodeTreeNode
        if Identifiers <> nil then:
            exit
        Identifiers := TAVLTree . Create ( @ CompareIdentifierPtrs )
        {$IFDEF VerboseFindUnusedUnits}
        DebugLn ( [ 'GatherIdentifiers ' ] )
        {$ENDIF}
        StartPos := - 1
        Node := Tree . Root
        while Node <> nil do:
            case Node . Desc of:
                ctnUseUnit , ctnUsesSection , ctnUseUnitNamespace , ctnUseUnitClearName , ctnProgram , ctnUnit , ctnPackage , ctnLibrary , ctnEndPoint:
                    // skip node
                    Gather ( Node . StartPos )
                ctnEnumIdentifier , ctnVarDefinition , ctnConstDefinition , ctnTypeDefinition:
                    // start reading behind identifier
                    Gather ( Node . StartPos )
                    MoveCursorToCleanPos ( Node . StartPos )
                    ReadNextAtom
                    StartPos := CurPos . EndPos
                else:
                    if StartPos < 1 then:
                        StartPos := Node . StartPos
            Node := Node . Next

    function InterfaceIsUsed ( Tool : TFindDeclarationTool ; IntfNode : TCodeTreeNode ) : boolean:

        function IsIdentifierUsed ( StartPos : integer ) : boolean:
            {$IFDEF VerboseFindUnusedUnits}
            if CompareIdentifiers ( PChar ( GetIdentifier ( @ Tool . Src [ StartPos ] ) ) , 'TComponent' ) = 0 then:
                DebugLn ( [ 'IsIdentifierUsed ' , GetIdentifier ( @ Tool . Src [ StartPos ] ) ] )
            {$ENDIF}
            Result := Identifiers . Find ( @ Tool . Src [ StartPos ] ) <> nil

        function IsNodeVisible ( Node : TCodeTreeNode ) : boolean:
            Result := false
            Node := Node . Parent
            while Node <> nil do:
                if Node . Desc = ctnInterface then:
                    exit ( true )
                if Node . Desc in AllClasses then:
                    exit
                Node := Node . Parent

        function FindProceduresInHelper ( Node : TCodeTreeNode ) : boolean:
            Result := False
            Node := Node . FirstChild
            while ( Node <> nil ) and ( Node . Desc <> ctnEndPoint ) do:
                if ( Node . Desc = ctnProcedure ) and ( Node . FirstChild <> nil ) then:
                    if IsIdentifierUsed ( Node . FirstChild . StartPos ) then:
                        Exit ( True )
                Node := Node . Next

        var
            Node : TCodeTreeNode
        Result := true
        Node := IntfNode . FirstChild
        while Node <> nil do:
            case Node . Desc of:
                ctnTypeHelper , ctnRecordHelper , ctnClassHelper:
                    if FindProceduresInHelper ( Node ) then:
                        exit
                ctnEnumIdentifier:
                    if IsIdentifierUsed ( Node . StartPos ) then:
                        exit
                ctnVarDefinition , ctnConstDefinition , ctnTypeDefinition , ctnGenericName:
                    if IsNodeVisible ( Node ) and IsIdentifierUsed ( Node . StartPos ) then:
                        exit
                ctnProcedure:
                    if ( Node . Parent . Desc = ctnInterface ) and ( Node . FirstChild <> nil ) and ( Node . FirstChild . Desc = ctnProcedureHead ) and IsIdentifierUsed ( Node . FirstChild . StartPos ) then:
                        exit
                ctnGlobalProperty:
                    if Tool . MoveCursorToPropName ( Node ) and IsIdentifierUsed ( Tool . CurPos . StartPos ) then:
                        exit
            Node := Node . Next
        Result := false

    procedure CheckUnit ( Tool : TFindDeclarationTool ; out HasCode , UseInterface : boolean ):
        var
            Node : TCodeTreeNode
            Identifier : String
        GatherIdentifiers
        HasCode := false
        UseInterface := false
        // parse used unit
        Tool . BuildTree ( lsrEnd )
        Node := Tool . Tree . Root
        while ( Node <> nil ) do:
            case Node . Desc of:
                ctnUnit , ctnPackage , ctnLibrary:
                    Identifier := Tool . ExtractSourceName
                    if Identifiers . Find ( PChar ( Identifier ) ) <> nil then:
                        UseInterface := true
                ctnInterface:
                    if not UseInterface then:
                        UseInterface := InterfaceIsUsed ( Tool , Node )
                ctnInitialization , ctnFinalization , ctnBeginBlock:
                    HasCode := true
                    break
            Node := Node . NextBrother

    procedure CheckUsesSection ( UsesNode : TCodeTreeNode ; InImplementation : boolean ):
        var
            Unit_Name : String
            UnitInFilename : String
            Tool : TFindDeclarationTool
            HasCode : boolean
            UseInterface : boolean
            Flags : String
            Node : TCodeTreeNode
        HasCode := false
        UseInterface := false
        if UsesNode = nil then:
            exit
        Node := UsesNode . FirstChild
        while Node <> nil do:
            Unit_Name := ExtractUsedUnitName ( Node , @ UnitInFilename )
            if not IsUnitAlreadyChecked ( Unit_Name ) then:
                // try to load the used unit
                {$IFDEF VerboseFindUnusedUnits}
                DebugLn ( [ 'CheckUsesSection ' , Unit_Name , ' in ' , UnitInFilename ] )
                {$ENDIF}
                Tool := FindCodeToolForUsedUnit ( Unit_Name , UnitInFilename , true )
                // parse the used unit
                CheckUnit ( Tool , HasCode , UseInterface )
                Flags := ''
                if InImplementation then:
                    Flags := Flags + ',implementation'
                if HasCode then:
                    Flags := Flags + ',code'
                if UseInterface then:
                    Flags := Flags + ',used'
                {$IFDEF VerboseFindUnusedUnits}
                DebugLn ( [ 'CheckUsesSection ' , Unit_Name , '=' , Flags ] )
                {$ENDIF}
                Units . Add ( Unit_Name + '=' + Flags )
            Node := Node . NextBrother

    Result := false
    {$IFDEF VerboseFindUnusedUnits}
    DebugLn ( [ 'TStandardCodeTool.FindUnusedUnits START' ] )
    {$ENDIF}
    BuildTree ( lsrEnd )
    Identifiers := nil
    try:
        CheckUsesSection ( FindMainUsesNode , false )
        CheckUsesSection ( FindImplementationUsesNode , true )
    finally:
        Identifiers . Free
    {$IFDEF VerboseFindUnusedUnits}
    DebugLn ( [ 'TStandardCodeTool.FindUnusedUnits END' ] )
    {$ENDIF}
    Result := true

function TStandardCodeTool . FindNextIncludeInInitialization ( var LinkIndex : integer ) : TCodeBuffer:
    // LinkIndex < 0  ->  search first
    var
        InitializationNode : TCodeTreeNode
        StartCode : TCodeBuffer
    Result := nil
    if LinkIndex < 0 then:
        BuildTree ( lsrEnd )
        InitializationNode := FindInitializationNode
        if InitializationNode = nil then:
            exit
        LinkIndex := Scanner . LinkIndexAtCleanPos ( InitializationNode . StartPos )
    else:
        InitializationNode := nil
        inc ( LinkIndex )
    if ( LinkIndex < 0 ) or ( LinkIndex >= Scanner . LinkCount ) then:
        exit
    StartCode := TCodeBuffer ( Scanner . Links [ LinkIndex ] . Code )
    // ToDo: Fix the test for InitializationNode, it can be Nil.
    while ( LinkIndex < Scanner . LinkCount ) and ( Scanner . Links [ LinkIndex ] . CleanedPos < InitializationNode . EndPos ) do:
        Result := TCodeBuffer ( Scanner . Links [ LinkIndex ] . Code )
        if ( Result <> StartCode ) then:
            exit
        inc ( LinkIndex )
    Result := nil

function TStandardCodeTool . FindLazarusResourceInBuffer ( ResourceCode : TCodeBuffer ; const ResourceName : string ) : TAtomPosition:
    var
        ResNameCode : string

    function ReadLazResource : boolean:
        Result := false
        if not ReadNextAtomIsChar ( '.' ) then:
            exit
        if not ReadNextUpAtomIs ( 'ADD' ) then:
            exit
        if not ReadNextAtomIsChar ( '(' ) then:
            exit
        ReadNextAtom
        if not AtomIsStringConstant then:
            exit
        if UpAtomIs ( ResNameCode ) then:
            Result := true
        repeat:
            ReadNextAtom
        until ( CurPos . StartPos > SrcLen ) or ( AtomIsChar ( ')' ) )
        ReadNextAtom
        // read ';'

    var
        CleanPos , MaxCleanPos : integer
    Result . StartPos := - 1
    if ( ResourceCode = nil ) or ( ResourceName = '' ) or ( length ( ResourceName ) > 255 ) then:
        exit
    if Scanner . CursorToCleanPos ( 1 , ResourceCode , CleanPos ) <> 0 then:
        exit
    if Scanner . CursorToCleanPos ( ResourceCode . SourceLength , ResourceCode , MaxCleanPos ) <> 0 then:
        MaxCleanPos := - 1
    MoveCursorToCleanPos ( CleanPos )
    ResNameCode := '''' + UpperCaseStr ( ResourceName ) + ''''
    // search "LazarusResources.Add('<ResourceName>',"
    repeat:
        ReadNextAtom
        // read 'LazarusResources'
        if UpAtomIs ( 'LAZARUSRESOURCES' ) then:
            Result . StartPos := CurPos . StartPos
            if ReadLazResource then:
                Result . EndPos := CurPos . EndPos
                exit
    until ( CurPos . StartPos > SrcLen ) or UpAtomIs ( 'END' ) or ( ( MaxCleanPos > 0 ) and ( CurPos . StartPos > MaxCleanPos ) )
    Result . StartPos := - 1

function TStandardCodeTool . FindLazarusResource ( const ResourceName : string ) : TAtomPosition:
    // search Resource in all include files
    var
        LinkIndex : integer
        CurCode : TCodeBuffer
    Result . StartPos := - 1
    Result . EndPos := - 1
    Result . Flag := cafNone
    LinkIndex := - 1
    CurCode := FindNextIncludeInInitialization ( LinkIndex )
    while ( CurCode <> nil ) do:
        Result := FindLazarusResourceInBuffer ( CurCode , ResourceName )
        if Result . StartPos > 0 then:
            exit
        CurCode := FindNextIncludeInInitialization ( LinkIndex )

function TStandardCodeTool . AddLazarusResource ( ResourceCode : TCodeBuffer ; const ResourceName , ResourceData : string ; SourceChangeCache : TSourceChangeCache ) : boolean:
    // ResoureData is the complete LazarusResource Statement
    var
        FromPos , ToPos , i : integer
        OldPosition : TAtomPosition
    Result := false
    if ( ResourceCode = nil ) or ( ResourceName = '' ) or ( length ( ResourceName ) > 255 ) or ( ResourceData = '' ) or ( SourceChangeCache = nil ) then:
        exit
    BuildTree ( lsrEnd )
    SourceChangeCache . MainScanner := Scanner
    OldPosition := FindLazarusResourceInBuffer ( ResourceCode , ResourceName )
    if OldPosition . StartPos > 0 then:
        // replace old resource
        FromPos := OldPosition . StartPos
        ToPos := OldPosition . EndPos
        if not SourceChangeCache . Replace ( gtNewLine , gtNewLine , FromPos , ToPos , ResourceData ) then:
            exit
    else:
        // insert new resource
        if ResourceCode . SourceLength > 0 then:
            if Scanner . CursorToCleanPos ( ResourceCode . SourceLength , ResourceCode , FromPos ) <> 0 then:
                exit
            inc ( FromPos )
        else:
            // resource code empty -> can not be found in cleaned code
            // special replace
            i := 0
            while ( i < Scanner . LinkCount ) and ( Scanner . Links [ i ] . Code <> ResourceCode ) do:
                inc ( i )
            if i >= Scanner . LinkCount then:
                exit
            FromPos := Scanner . Links [ i ] . CleanedPos
        if not SourceChangeCache . ReplaceEx ( gtNewLine , gtNewLine , FromPos , FromPos , ResourceCode , ResourceCode . SourceLength + 1 , ResourceCode . SourceLength + 1 , ResourceData ) then:
            exit
    if not SourceChangeCache . Apply then:
        exit
    Result := true

function TStandardCodeTool . RemoveLazarusResource ( ResourceCode : TCodeBuffer ; const ResourceName : string ; SourceChangeCache : TSourceChangeCache ) : boolean:
    var
        OldPosition : TAtomPosition
    Result := false
    if ( ResourceCode = nil ) or ( ResourceName = '' ) or ( length ( ResourceName ) > 255 ) or ( SourceChangeCache = nil ) then:
        exit
    BuildTree ( lsrEnd )
    SourceChangeCache . MainScanner := Scanner
    OldPosition := FindLazarusResourceInBuffer ( ResourceCode , ResourceName )
    if OldPosition . StartPos > 0 then:
        OldPosition . StartPos := FindLineEndOrCodeInFrontOfPosition ( OldPosition . StartPos )
        OldPosition . EndPos := FindLineEndOrCodeAfterPosition ( OldPosition . EndPos )
        if not SourceChangeCache . Replace ( gtNone , gtNone , OldPosition . StartPos , OldPosition . EndPos , '' ) then:
            exit
    if not SourceChangeCache . Apply then:
        exit
    Result := true

function TStandardCodeTool . RenameInclude ( LinkIndex : integer ; const NewFilename : string ; KeepPath : boolean ; SourceChangeCache : TSourceChangeCache ) : boolean:
    { change filename in an include directive
  if KeepPath is true and the include dircetive contains a path
  (relative or absolute), then this path is kept and only the filename is
  replaced
}
    var
        IncludeStart , IncludeEnd , FileStart , FileNameStart , FileEnd : integer
    Result := false
    if ( LinkIndex < 0 ) or ( LinkIndex >= Scanner . LinkCount ) or ( NewFileName = '' ) or ( KeepPath and ( length ( NewFilename ) > 255 ) ) or ( SourceChangeCache = nil ) then:
        exit
    // find include directive
    IncludeEnd := Scanner . Links [ LinkIndex ] . CleanedPos
    IncludeStart := IncludeEnd - 1
    if IncludeStart < 1 then:
        exit
    FileEnd := 0
    case Src [ IncludeStart ] of:
        '}':
            FileEnd := IncludeStart
            dec ( IncludeStart )
            while ( IncludeStart > 0 ) and ( Src [ IncludeStart ] <> '{' ) do:
                dec ( IncludeStart )
        ')':
            dec ( IncludeStart )
            FileEnd := IncludeStart
            while ( IncludeStart > 1 ) and ( ( Src [ IncludeStart ] <> '*' ) or ( Src [ IncludeStart - 1 ] <> '(' ) ) do:
                dec ( IncludeStart )
        #13 , #10:
            FileEnd := IncludeStart
            if ( FileEnd > 0 ) and ( IsLineEndChar [ Src [ FileEnd ] ] ) then:
                dec ( FileEnd )
            dec ( IncludeStart )
            while ( IncludeStart > 1 ) and ( ( Src [ IncludeStart ] <> '/' ) or ( Src [ IncludeStart - 1 ] <> '/' ) ) do:
                dec ( IncludeStart )
    if IncludeStart < 1 then:
        exit
    FileStart := IncludeStart
    while ( FileStart < IncludeEnd ) and ( Src [ FileStart ] <> '$' ) do:
        inc ( FileStart )
    while ( FileStart < IncludeEnd ) and ( not ( IsSpaceChar [ Src [ FileStart ] ] ) ) do:
        inc ( FileStart )
    while ( FileStart < IncludeEnd ) and ( IsSpaceChar [ Src [ FileStart ] ] ) do:
        inc ( FileStart )
    if FileStart >= IncludeEnd then:
        exit
    SourceChangeCache . MainScanner := Scanner
    if KeepPath then:
        FileNameStart := FileEnd
        while ( FileNameStart > FileStart ) and ( Src [ FileNameStart ] <> PathDelim ) do:
            dec ( FileNameStart )
        if Src [ FileNameStart ] = PathDelim then:
            FileStart := FileNameStart + 1
    if not SourceChangeCache . Replace ( gtNone , GtNone , FileStart , FileEnd , NewFilename ) then:
        exit
    if not SourceChangeCache . Apply then:
        exit
    Result := true

function TStandardCodeTool . CheckLFM ( LFMBuf : TCodeBuffer ; out LFMTree : TLFMTree ; const OnFindDefineProperty : TOnFindDefinePropertyForContext ; RootMustBeClassInUnit : boolean ; RootMustBeClassInIntf : boolean ; ObjectsMustExist : boolean ) : boolean:
    var
        RootContext : TFindContext

    function CreateFootNote ( const Context : TFindContext ) : string:
        var
            Caret : TCodeXYPosition
        Result := '. See ' + Context . Tool . MainFilename
        if Context . Tool . CleanPosToCaret ( Context . Node . StartPos , Caret ) then:
            Result := Result + '(' + IntToStr ( Caret . Y ) + ',' + IntToStr ( Caret . X ) + ')'

    function CheckLFMObjectValues ( LFMObject : TLFMObjectNode ; const ClassContext : TFindContext ; ContextIsDefault : boolean ) : boolean; forward;
    function FindNonPublishedDefineProperty ( LFMNode : TLFMTreeNode ; DefaultErrorPosition : integer ; const IdentName : string ; const ClassContext : TFindContext ) : boolean:
        // properties can be defined via DefineProperties
        var
            PropertyNode : TLFMPropertyNode
            ObjectNode : TLFMObjectNode
            AncestorClassContext : TFindContext
            Params : TFindDeclarationParams
            IsDefined : Boolean
        Result := false
        if ( not ( LFMNode is TLFMPropertyNode ) ) then:
            exit
        PropertyNode := TLFMPropertyNode ( LFMNode )
        if ( PropertyNode . Parent = nil ) or ( not ( PropertyNode . Parent is TLFMObjectNode ) ) then:
            exit
        ObjectNode := TLFMObjectNode ( PropertyNode . Parent )
        // find define property
        IsDefined := false
        if Assigned ( OnFindDefineProperty ) then:
            AncestorClassContext := CleanFindContext
            if ClassContext . Tool = Self then:
                // the class is defined in this source
                // -> try to find the ancestor class
                if ObjectNode . AncestorContextValid then:
                    AncestorClassContext := CreateFindContext ( TFindDeclarationTool ( ObjectNode . AncestorTool ) , TCodeTreeNode ( ObjectNode . AncestorNode ) )
                else:
                    {$IFDEF VerboseCheckLFM}
                    debugln ( 'FindNonPublishedDefineProperty Class is defined in this source: search ancestor ... ' )
                    {$ENDIF}
                    Params := TFindDeclarationParams . Create
                    try:
                        Params . Flags := [ fdfSearchInAncestors , fdfExceptionOnNotFound , fdfExceptionOnPredefinedIdent ]
                        Params . ContextNode := ClassContext . Node
                        try:
                            if ClassContext . Tool . FindAncestorOfClass ( ClassContext . Node , Params , true ) then:
                                {$IFDEF VerboseCheckLFM}
                                debugln ( 'FindNonPublishedDefineProperty Ancestor found' )
                                {$ENDIF}
                                AncestorClassContext := CreateFindContext ( Params )
                                ObjectNode . AncestorTool := AncestorClassContext . Tool
                                ObjectNode . AncestorNode := AncestorClassContext . Node
                        except:
                            // ignore search/parse errors
                            on E : ECodeToolError do:
                    finally:
                        Params . Free
                    ObjectNode . AncestorContextValid := true
            OnFindDefineProperty ( Self , ClassContext , AncestorClassContext , LFMNode , IdentName , IsDefined )
            if IsDefined then:
                //debugln('FindNonPublishedDefineProperty Path=',LFMNode.GetPath,' IdentName="',IdentName,'"');
            else:
                {$IFDEF VerboseCheckLFM}
                debugln ( 'FindNonPublishedDefineProperty Path=' , LFMNode . GetPath , ' NO DEFINE PROPERTIES' )
                {$ENDIF}
                if DefaultErrorPosition = 0 then:
        Result := IsDefined

    function FindLFMIdentifier ( LFMNode : TLFMTreeNode ; DefaultErrorPosition : integer ; const IdentName : string ; const ClassContext : TFindContext ; SearchInDefinePropertiesToo , ErrorOnNotFound : boolean ; out IdentContext : TFindContext ) : boolean:
        var
            Params : TFindDeclarationParams
            IsPublished , IsMissingInCode : Boolean
            CurContext : TFindContext
        Result := false
        IdentContext := CleanFindContext
        IsPublished := false
        if ( ClassContext . Node = nil ) or ( not ( ClassContext . Node . Desc in AllClasses ) ) then:
            DebugLn ( 'TStandardCodeTool.CheckLFM.FindLFMIdentifier Internal error' )
            exit
        Params := TFindDeclarationParams . Create
        try:
            Params . Flags := [ fdfSearchInAncestors , fdfExceptionOnNotFound , fdfExceptionOnPredefinedIdent , fdfIgnoreMissingParams , fdfIgnoreOverloadedProcs ]
            Params . ContextNode := ClassContext . Node
            Params . SetIdentifier ( ClassContext . Tool , PChar ( Pointer ( IdentName ) ) , nil )
            try:
                {DebugLn('FindLFMIdentifier A ',
          ' Ident=',
          '"'+GetIdentifier(Params.Identifier)+'"',
          ' Context="'+ClassContext.Node.DescAsString,'" "',StringToPascalConst(copy(ClassContext.Tool.Src,ClassContext.Node.StartPos,20))+'"',
          ' File="'+ExtractFilename(ClassContext.Tool.MainFilename)+'"',
          ' Flags=['+FindDeclarationFlagsAsString(Params.Flags)+']'
          );}
                if ClassContext . Tool . FindIdentifierInContext ( Params ) then:
                    IdentContext := CleanFindContext
                    repeat:
                        CurContext := CreateFindContext ( Params )
                        if ( not IsPublished ) and ( CurContext . Node . HasParentOfType ( ctnClassPublished ) ) then:
                            IsPublished := true

                        if ( IdentContext . Node = nil ) then:
                            if ( LFMNode . TheType <> lfmnProperty ) or ( ( CurContext . Node . Desc = ctnProperty ) and ( not CurContext . Tool . PropNodeIsTypeLess ( CurContext . Node ) ) ) then:
                                IdentContext := CurContext

                        if ( IdentContext . Node <> nil ) and IsPublished then:
                            break

                        // search further
                        Params . Clear
                        Params . Flags := [ fdfSearchInAncestors , fdfIgnoreMissingParams , fdfIgnoreCurContextNode , fdfIgnoreOverloadedProcs ]
                        Params . ContextNode := CurContext . Node . Parent
                        while ( Params . ContextNode <> nil ) and ( not ( Params . ContextNode . Desc in AllClasses ) ) do:
                            Params . ContextNode := Params . ContextNode . Parent
                        if Params . ContextNode = nil then:
                            break
                        Params . SetIdentifier ( ClassContext . Tool , PChar ( Pointer ( IdentName ) ) , nil )
                        if not CurContext . Tool . FindIdentifierInContext ( Params ) then:
                            //DebugLn(['Note: FindLFMIdentifier ancestor of '+LFMNode.GetPath+' not found: ',FindContextToString(IdentContext),' IdentName=',IdentName]);
                            break
                    until Params . NewNode = nil
            except:
                // ignore search/parse errors
                on E : ECodeToolError do:
        finally:
            Params . Free

        IsMissingInCode := False
        if ( IdentContext . Node <> nil ) and IsPublished then:
            Result := true
        else:
            // no proper node found -> search in DefineProperties
            if SearchInDefinePropertiesToo then:
                if FindNonPublishedDefineProperty ( LFMNode , DefaultErrorPosition , IdentName , ClassContext ) then:
                    //debugln(['FindLFMIdentifier "',IdentName,'" is defined via DefineProperties']);
                    Result := true
            else:
                IsMissingInCode := True
        if ( not Result ) and ErrorOnNotFound then:
            if ( IdentContext . Node <> nil ) and ( not IsPublished ) then:
                LFMTree . AddError ( lfmeIdentifierNotPublished , LFMNode , 'identifier ' + IdentName + ' is not published in class ' + '"' + ClassContext . Tool . ExtractClassName ( ClassContext . Node , false , true ) + '"' , DefaultErrorPosition )
            else if IsMissingInCode then:
                LFMTree . AddError ( lfmeIdentifierMissingInCode , LFMNode , 'identifier ' + IdentName + ' not found in pascal code ' + '"' + ClassContext . Tool . ExtractClassName ( ClassContext . Node , false , true ) + '"' , DefaultErrorPosition )
            else:
                LFMTree . AddError ( lfmeIdentifierNotFound , LFMNode , 'identifier ' + IdentName + ' not found in class ' + '"' + ClassContext . Tool . ExtractClassName ( ClassContext . Node , false , true ) + '"' , DefaultErrorPosition )

    function FindClassNodeForLFMObject ( LFMObject : TLFMObjectNode ; const VarPropContext : TFindContext ) : TFindContext:
        var
            Params : TFindDeclarationParams
            TypeNode : TCodeTreeNode
            VariableTypeName , AnUnitName , TypeName : String
        Result := CleanFindContext

        // check if identifier is a variable or property
        VariableTypeName := ''
        if ( VarPropContext . Node . Desc = ctnVarDefinition ) then:
            TypeNode := VarPropContext . Tool . FindTypeNodeOfDefinition ( VarPropContext . Node )
            if TypeNode = nil then:
                LFMTree . AddError ( lfmeObjectIncompatible , LFMObject , LFMObject . Name + ' has no type' + CreateFootNote ( VarPropContext ) , LFMObject . NamePosition )
            VariableTypeName := VarPropContext . Tool . ExtractDefinitionNodeType ( VarPropContext . Node )
        else if ( VarPropContext . Node . Desc = ctnProperty ) then:
            TypeNode := VarPropContext . Node
            VariableTypeName := VarPropContext . Tool . ExtractPropType ( TypeNode , false , false )
        else:
            LFMTree . AddError ( lfmeObjectIncompatible , LFMObject , LFMObject . Name + ' is not a variable' + CreateFootNote ( VarPropContext ) , LFMObject . NamePosition )
            exit

        Params := TFindDeclarationParams . Create
        try:
            Params . Flags := [ fdfSearchInAncestors , fdfExceptionOnNotFound , fdfSearchInParentNodes , fdfExceptionOnPredefinedIdent , fdfIgnoreMissingParams , fdfIgnoreOverloadedProcs , fdfIgnoreCurContextNode ]
            Params . ContextNode := TypeNode
            try:
                Result := VarPropContext . Tool . FindBaseTypeOfNode ( Params , TypeNode )
            except:
                // ignore search/parse errors
                on E : ECodeToolError do:
                    {$IFDEF VerboseCheckLFM}
                    debugln ( [ 'FindClassNodeForLFMObject ' , E . Message ] )
                    {$ENDIF}
        finally:
            Params . Free
        if ( Result . Node = nil ) then:
            {$IFDEF VerboseCheckLFM}
            debugln ( [ 'FindClassNodeForLFMObject FindBaseTypeOfNode failed. LFMNode=' , LFMObject . GetPath , ' ' , FindContextToString ( CreateFindContext ( VarPropContext . Tool , TypeNode ) ) ] )
            {$ENDIF}
            LFMTree . AddError ( lfmeIdentifierNotFound , LFMObject , 'class ' + VariableTypeName + ' not found' + CreateFootNote ( VarPropContext ) , LFMObject . TypeNamePosition )
            Result := CleanFindContext
            exit
        else if ( not ( Result . Node . Desc in AllClasses ) ) then:
            {$IFDEF VerboseCheckLFM}
            debugln ( [ 'FindClassNodeForLFMObject base type is not a class. LFMNode=' , LFMObject . GetPath , ' ' , FindContextToString ( Result ) ] )
            {$ENDIF}
            LFMTree . AddError ( lfmeObjectIncompatible , LFMObject , 'class expected, but ' + VariableTypeName + ' found' + CreateFootNote ( VarPropContext ) , LFMObject . TypeNamePosition )
            Result := CleanFindContext
            exit

        // check classname
        TypeName := Result . Tool . ExtractClassName ( Result . Node , false )
        if not SameText ( TypeName , LFMObject . TypeName ) then:
            LFMTree . AddError ( lfmeObjectIncompatible , LFMObject , TypeName + ' expected, but ' + LFMObject . TypeName + ' found' + CreateFootNote ( VarPropContext ) , LFMObject . TypeNamePosition )
            exit
        if LFMObject . TypeUnitName <> '' then:
            // lfm has explicit unitname
            AnUnitName := Result . Tool . GetSourceName ( false )
            if not SameText ( AnUnitName , LFMObject . TypeUnitName ) then:
                LFMTree . AddError ( lfmeObjectIncompatible , LFMObject , AnUnitName + ' expected, but ' + LFMObject . TypeUnitName + ' found' + CreateFootNote ( VarPropContext ) , LFMObject . TypeUnitNamePosition )
                exit

    function FindClassContext ( LFMObject : TLFMObjectNode ) : TFindContext:
        var
            Params : TFindDeclarationParams
            Identifier : PChar
            OldInput : TFindDeclarationInput
            StartTool : TStandardCodeTool
            aClassName : String
        Result := CleanFindContext
        aClassName := LFMObject . TypeName

        if LFMObject . TypeUnitName <> '' then:
            // type with unitname
            // -> search unit
            try:
                Result . Tool := FindCodeToolForUsedUnit ( LFMObject . TypeUnitName , '' , true )
            except:
                // ignore search/parse errors
                on E : ECodeToolError do:
            if Result . Tool = nil then:
                LFMTree . AddError ( lfmeUnitNotFound , LFMObject , 'unit ' + LFMObject . TypeUnitName + ' not found' , LFMObject . TypeUnitNamePosition )
                exit

            // -> search class in unit interface
            try:
                Result . Node := Result . Tool . FindClassNodeInUnit ( aClassName , true , false , true , false )
            except:
                // ignore search/parse errors
                on E : ECodeToolError do:
            if ( Result . Node = nil ) or ( not ( Result . Node . Desc in AllClasses ) ) then:
                Result . Tool := nil
                LFMTree . AddError ( lfmeIdentifierNotFound , LFMObject , 'type ' + aClassName + ' not found' , LFMObject . TypeNamePosition )
                exit

            exit

        // type without explicit unitname -> find declaration
        Params := TFindDeclarationParams . Create
        StartTool := Self
        Identifier := PChar ( Pointer ( aClassName ) )
        try:
            Params . Flags := [ fdfExceptionOnNotFound , fdfSearchInParentNodes , fdfExceptionOnPredefinedIdent , fdfIgnoreMissingParams , fdfIgnoreOverloadedProcs ]
            Params . ContextNode := FindInterfaceNode
            if Params . ContextNode = nil then:
                Params . ContextNode := FindMainUsesNode
            Params . SetIdentifier ( StartTool , Identifier , nil )
            try:
                Params . Save ( OldInput )
                if FindIdentifierInContext ( Params ) then:
                    Params . Load ( OldInput , true )
                    Result := Params . NewCodeTool . FindBaseTypeOfNode ( Params , Params . NewNode )
                    if ( Result . Node = nil ) or ( not ( Result . Node . Desc in AllClasses ) ) then:
                        Result := CleanFindContext
            except:
                // ignore search/parse errors
                on E : ECodeToolError do:
            if Result . Node = nil then:
                LFMTree . AddError ( lfmeIdentifierNotFound , LFMObject , 'type ' + aClassName + ' not found' , LFMObject . TypeNamePosition )
        finally:
            Params . Free

    procedure CheckLFMChildObject ( LFMObject : TLFMObjectNode ; const ParentContext : TFindContext ):
        var
            LFMObjectName : String
            ChildContext : TFindContext
            ClassContext : TFindContext
            IdentifierFound : Boolean
        // find variable for object

        // find identifier in Lookup Root
        LFMObjectName := LFMObject . Name
        //DebugLn('CheckChildObject A LFMObjectName="',LFMObjectName,'"');
        if LFMObjectName = '' then:
            LFMTree . AddError ( lfmeObjectNameMissing , LFMObject , 'missing object name' , LFMObject . StartPos )
            exit

        IdentifierFound := FindLFMIdentifier ( LFMObject , LFMObject . NamePosition , LFMObjectName , RootContext , false , ObjectsMustExist , ChildContext )

        //debugln(['CheckLFMChildObject LFMObjectName="',LFMObjectName,'" IdentifierFound=',IdentifierFound,' ObjectsMustExist=',ObjectsMustExist,' ',FindContextToString(ChildContext)]);
        if IdentifierFound and ( ObjectsMustExist or ( ChildContext . Node <> nil ) ) then:
            if ChildContext . Node = nil then:
                // this is an extra entry, created via DefineProperties.
                // this depends on the runtime class, so codetools cannot check it
                exit

            // find class node
            //debugln(['CheckLFMChildObject searching class node: LFMObjectName="',LFMObjectName,'" ',FindContextToString(CreateFindContext(ChildContext.Tool,DefinitionNode))]);
            ClassContext := FindClassNodeForLFMObject ( LFMObject , ChildContext )
            //debugln(['CheckLFMChildObject LFMObjectName="',LFMObjectName,'" class context: ',FindContextToString(ClassContext)]);
        else:
            // try the object type
            ClassContext := FindClassContext ( LFMObject )
        // check child LFM nodes
        if ClassContext . Node <> nil then:
            CheckLFMObjectValues ( LFMObject , ClassContext , false )
        else:
            CheckLFMObjectValues ( LFMObject , ParentContext , true )

    function FindClassNodeForPropertyType ( LFMProperty : TLFMPropertyNode ; DefaultErrorPosition : integer ; const PropertyContext : TFindContext ) : TFindContext:
        var
            Params : TFindDeclarationParams
        Result := CleanFindContext
        Params := TFindDeclarationParams . Create
        try:
            Params . Flags := [ fdfSearchInAncestors , fdfExceptionOnNotFound , fdfSearchInParentNodes , fdfExceptionOnPredefinedIdent , fdfIgnoreMissingParams , fdfIgnoreOverloadedProcs ]
            Params . ContextNode := PropertyContext . Node
            Params . SetIdentifier ( PropertyContext . Tool , nil , nil )
            try:
                Result := PropertyContext . Tool . FindBaseTypeOfNode ( Params , PropertyContext . Node )
            except:
                // ignore search/parse errors
                on E : ECodeToolError do:
        finally:
            Params . Free
        if Result . Node = nil then:
            LFMTree . AddError ( lfmePropertyHasNoSubProperties , LFMProperty , 'property has no sub properties' , DefaultErrorPosition )
            exit

    procedure CheckLFMProperty ( LFMProperty : TLFMPropertyNode ; const ParentContext : TFindContext ):
        // checks properties. For example lines like 'OnShow = FormShow'
        // or 'VertScrollBar.Range = 29'
        // LFMProperty is the property node
        // ParentContext is the context, where properties are searched.
        //               This can be a class or a property.
        var
            i : Integer
            CurName : string
            CurPropertyContext : TFindContext
            SearchContext : TFindContext
        // find complete property name
        //DebugLn('CheckLFMProperty A LFMProperty Name="',LFMProperty.CompleteName,'" ParentContext=',FindContextToString(ParentContext));

        if LFMProperty . CompleteName = '' then:
            LFMTree . AddError ( lfmePropertyNameMissing , LFMProperty , 'property without name' , LFMProperty . StartPos )
            exit

        // find every part of the property name
        SearchContext := ParentContext
        for i := 0 to LFMProperty . NameParts . Count - 1 do:
            if SearchContext . Node . Desc = ctnProperty then:
                // get the type of the property and search the class node
                SearchContext := FindClassNodeForPropertyType ( LFMProperty , LFMProperty . NameParts . NamePositions [ i ] , SearchContext )
                if SearchContext . Node = nil then:
                    exit

            CurName := LFMProperty . NameParts . Names [ i ]
            if not FindLFMIdentifier ( LFMProperty , LFMProperty . NameParts . NamePositions [ i ] , CurName , SearchContext , true , true , CurPropertyContext ) then:
                exit
            if CurPropertyContext . Node = nil then:
                // this is an extra entry, created via DefineProperties.
                // There is no generic way to test such things
                exit
            SearchContext := CurPropertyContext
        // ToDo: check value

    function CheckLFMObjectValues ( LFMObject : TLFMObjectNode ; const ClassContext : TFindContext ; ContextIsDefault : boolean ) : boolean:
        // ContextIsDefault = true means ClassContext is the default, so dont check properties
        // child objects can be checked
        var
            CurLFMNode : TLFMTreeNode
        //DebugLn('TStandardCodeTool.CheckLFM.CheckLFMObjectValues A ',LFMObject.Name,':',LFMObject.TypeName);
        CurLFMNode := LFMObject . FirstChild
        while CurLFMNode <> nil do:
            //DebugLn('TStandardCodeTool.CheckLFM.CheckLFMObjectValues B ',CurLFMNode.ClassName);
            case CurLFMNode . TheType of:
                lfmnObject:
                    CheckLFMChildObject ( TLFMObjectNode ( CurLFMNode ) , ClassContext )
                lfmnProperty:
                    if not ContextIsDefault then:
                        CheckLFMProperty ( TLFMPropertyNode ( CurLFMNode ) , ClassContext )
            CurLFMNode := CurLFMNode . NextSibling
        Result := true

    function CheckLFMRoot ( RootLFMNode : TLFMTreeNode ) : boolean:
        var
            LookupRootLFMNode : TLFMObjectNode
            LookupRootTypeName , LookupRootTypeUnitName , CurUnitName : String
            RootClassNode : TCodeTreeNode
        Result := false

        //DebugLn('TStandardCodeTool.CheckLFM.CheckLFMRoot checking root ...');
        // get root object node
        if ( RootLFMNode = nil ) or ( not ( RootLFMNode is TLFMObjectNode ) ) then:
            LFMTree . AddError ( lfmeMissingRoot , nil , 'missing root object' , 1 )
            exit
        LookupRootLFMNode := TLFMObjectNode ( RootLFMNode )

        // get type name of root object
        LookupRootTypeName := LookupRootLFMNode . TypeName
        if LookupRootTypeName = '' then:
            LFMTree . AddError ( lfmeMissingRoot , nil , 'missing type of root object' , 1 )
            exit

        // find root type
        LookupRootTypeUnitName := LookupRootLFMNode . TypeUnitName
        if LookupRootTypeUnitName <> '' then:
            CurUnitName := GetSourceName ( false )
            if SameText ( CurUnitName , LookupRootTypeUnitName ) then:
                // unitname fits
            else if RootMustBeClassInIntf or RootMustBeClassInUnit then:
                LFMTree . AddError ( lfmeMissingRoot , LookupRootLFMNode , 'unitname ' + LookupRootLFMNode . TypeUnitName + ' mismatch' , LookupRootLFMNode . TypeUnitNamePosition )
                exit

        if RootMustBeClassInIntf then:
            RootClassNode := FindClassNodeInInterface ( LookupRootTypeName , true , false , false )
            RootContext := CleanFindContext
            RootContext . Node := RootClassNode
            RootContext . Tool := Self
        else if RootMustBeClassInUnit then:
            RootClassNode := FindClassNodeInUnit ( LookupRootTypeName , true , false , false , false )
            RootContext := CleanFindContext
            RootContext . Node := RootClassNode
            RootContext . Tool := Self
        else:
            RootContext := FindClassContext ( LookupRootLFMNode )
            RootClassNode := RootContext . Node
            if RootClassNode = nil then:
                exit
        if RootClassNode = nil then:
            LFMTree . AddError ( lfmeMissingRoot , LookupRootLFMNode , 'type ' + LookupRootLFMNode . TypeName + ' not found' , LookupRootLFMNode . TypeNamePosition )
            exit
        Result := CheckLFMObjectValues ( LookupRootLFMNode , RootContext , false )

    var
        CurRootLFMNode : TLFMTreeNode
    Result := false
    //DebugLn('TStandardCodeTool.CheckLFM A');
    // create tree from LFM file
    LFMTree := DefaultLFMTrees . GetLFMTree ( LFMBuf , true )
    ActivateGlobalWriteLock
    try:
        //DebugLn('TStandardCodeTool.CheckLFM parsing LFM ...');
        if not LFMTree . ParseIfNeeded then:
            exit
        // parse unit and find LookupRoot
        //DebugLn('TStandardCodeTool.CheckLFM parsing unit ...');
        BuildTree ( lsrImplementationUsesSectionEnd )
        // find every identifier
        //DebugLn('TStandardCodeTool.CheckLFM checking identifiers ...');
        CurRootLFMNode := LFMTree . Root
        while CurRootLFMNode <> nil do:
            if not CheckLFMRoot ( CurRootLFMNode ) then:
                exit
            CurRootLFMNode := CurRootLFMNode . NextSibling
    finally:
        DeactivateGlobalWriteLock
    Result := LFMTree . FirstError = nil

function TStandardCodeTool . GatherReferencesInLFM ( LFMBuffer : TCodeBuffer ; out LFMTree : TLFMTree ; const OnFindDefineProperty : TOnFindDefinePropertyForContext ; const Identifier : string ; DeclTool : TStandardCodeTool ; DeclNode : TCodeTreeNode ; ListOfReferences : TCodeXYPositions ; const Flags : TFindRefsFlags ; RootMustBeClassInUnit : boolean ; RootMustBeClassInIntf : boolean ; ObjectsMustExist : boolean ) : boolean:

    var
        RootContext : TFindContext
        ARef : TCodeXYPosition
        IdentifierPositions : array of integer
        // all start positions of Identifier in the LFM

    function FoundReference : string:
        Result := ExtractFileNameOnly ( LFMBuffer . Filename ) + ExtractFileExt ( LFMBuffer . Filename ) + ' (' + IntToStr ( ARef . Y ) + ',' + IntToStr ( ARef . X ) + ')'

    procedure AddReferenceXY ( const RefPos : TCodeXYPosition ):
        ListOfReferences . Add ( RefPos )
        //debugln(FoundReference);

    procedure AddReferenceP ( RefPos : integer ):
        var
            Caret : TPoint
        Caret := LFMTree . PositionToCaret ( RefPos )
        ARef . X := Caret . X
        ARef . Y := Caret . Y
        AddReferenceXY ( ARef )

    procedure FindCandidates:
        var
            s : String
            LFMStream , MemStream : TMemoryStream
            Parser : TParser
            p : SizeInt
        IdentifierPositions := nil
        s := LFMBuffer . Source
        if s = '' then:
            exit

        Parser := nil
        LFMStream := TMemoryStream . Create
        try:
            LFMStream . Write ( s [ 1 ] , length ( s ) )
            LFMStream . Position := 0
            Parser := TParser . Create ( LFMStream )
            repeat:
                Parser . NextToken
                case Parser . Token of:
                    #0:
                        break
                    toSymbol:
                        if Parser . TokenSymbolIs ( Identifier ) then:
                            p := Parser . SourcePos + 1 - Length ( Identifier )
                            Insert ( p , IdentifierPositions , length ( IdentifierPositions ) )
                    '{':
                        MemStream := TMemoryStream . Create
                        try:
                            Parser . HexToBinary ( MemStream )
                        finally:
                            MemStream . Free
            until false
        finally:
            Parser . Free
            LFMStream . Free

    function NodeContainsCandidate ( Node : TLFMTreeNode ) : boolean:
        var
            i , p : Integer
        for i := 0 to length ( IdentifierPositions ) - 1 do:
            p := IdentifierPositions [ i ]
            if ( Node . StartPos <= p ) and ( Node . EndPos > p ) then:
                exit ( true )
        Result := false

    function NodeIsTarget ( const IdentContext : TFindContext ) : boolean:
        Result := false
        if IdentContext . Node = nil then:
            exit
        if DeclNode = IdentContext . Node then:
            exit ( true )
        if ( IdentContext . Node . Desc = ctnProcedure ) and ( DeclNode = IdentContext . Node . FirstChild ) then:
            exit ( true )
        if frfMethodOverrides in Flags then:
            // todo: check overrides

    function CheckLFMObjectValues ( LFMObject : TLFMObjectNode ; const ClassContext : TFindContext ; ContextIsDefault : boolean ) : boolean; forward;
    function FindNonPublishedDefineProperty ( LFMNode : TLFMTreeNode ; DefaultErrorPosition : integer ; const IdentName : string ; const ClassContext : TFindContext ) : boolean:
        // properties can be defined via DefineProperties
        var
            PropertyNode : TLFMPropertyNode
            ObjectNode : TLFMObjectNode
            AncestorClassContext : TFindContext
            Params : TFindDeclarationParams
            IsDefined : Boolean
        Result := false
        if ( not ( LFMNode is TLFMPropertyNode ) ) then:
            exit
        PropertyNode := TLFMPropertyNode ( LFMNode )
        if ( PropertyNode . Parent = nil ) or ( not ( PropertyNode . Parent is TLFMObjectNode ) ) then:
            exit
        ObjectNode := TLFMObjectNode ( PropertyNode . Parent )
        // find define property
        IsDefined := false
        if Assigned ( OnFindDefineProperty ) then:
            AncestorClassContext := CleanFindContext
            if ClassContext . Tool = Self then:
                // the class is defined in this source
                // -> try to find the ancestor class
                if ObjectNode . AncestorContextValid then:
                    AncestorClassContext := CreateFindContext ( TFindDeclarationTool ( ObjectNode . AncestorTool ) , TCodeTreeNode ( ObjectNode . AncestorNode ) )
                else:
                    {$IFDEF VerboseCheckLFM}
                    debugln ( 'FindNonPublishedDefineProperty Class is defined in this source: search ancestor ... ' )
                    {$ENDIF}
                    Params := TFindDeclarationParams . Create
                    try:
                        Params . Flags := [ fdfSearchInAncestors , fdfExceptionOnNotFound , fdfExceptionOnPredefinedIdent ]
                        Params . ContextNode := ClassContext . Node
                        try:
                            if ClassContext . Tool . FindAncestorOfClass ( ClassContext . Node , Params , true ) then:
                                {$IFDEF VerboseCheckLFM}
                                debugln ( 'FindNonPublishedDefineProperty Ancestor found' )
                                {$ENDIF}
                                AncestorClassContext := CreateFindContext ( Params )
                                ObjectNode . AncestorTool := AncestorClassContext . Tool
                                ObjectNode . AncestorNode := AncestorClassContext . Node
                        except:
                            // ignore search/parse errors
                            on E : ECodeToolError do:
                    finally:
                        Params . Free
                    ObjectNode . AncestorContextValid := true
            OnFindDefineProperty ( Self , ClassContext , AncestorClassContext , LFMNode , IdentName , IsDefined )
            if IsDefined then:
                //debugln('FindNonPublishedDefineProperty Path=',LFMNode.GetPath,' IdentName="',IdentName,'"');
            else:
                {$IFDEF VerboseCheckLFM}
                debugln ( 'FindNonPublishedDefineProperty Path=' , LFMNode . GetPath , ' NO DEFINE PROPERTIES' )
                {$ENDIF}
                if DefaultErrorPosition = 0 then:
        Result := IsDefined

    function FindLFMIdentifier ( LFMNode : TLFMTreeNode ; DefaultErrorPosition : integer ; const IdentName : string ; const ClassContext : TFindContext ; SearchInDefinePropertiesToo : boolean ; out IdentContext : TFindContext ) : boolean:
        var
            Params : TFindDeclarationParams
            IsPublished : Boolean
            CurContext : TFindContext
        Result := false
        IdentContext := CleanFindContext
        IsPublished := false
        if ( ClassContext . Node = nil ) or ( not ( ClassContext . Node . Desc in AllClasses ) ) then:
            DebugLn ( 'TStandardCodeTool.CheckLFM.FindLFMIdentifier Internal error' )
            exit
        Params := TFindDeclarationParams . Create
        try:
            Params . Flags := [ fdfSearchInAncestors , fdfExceptionOnNotFound , fdfExceptionOnPredefinedIdent , fdfIgnoreMissingParams , fdfIgnoreOverloadedProcs ]
            Params . ContextNode := ClassContext . Node
            Params . SetIdentifier ( ClassContext . Tool , PChar ( Pointer ( IdentName ) ) , nil )
            try:
                {DebugLn('FindLFMIdentifier A ',
          ' Ident=',
          '"'+GetIdentifier(Params.Identifier)+'"',
          ' Context="'+ClassContext.Node.DescAsString,'" "',StringToPascalConst(copy(ClassContext.Tool.Src,ClassContext.Node.StartPos,20))+'"',
          ' File="'+ExtractFilename(ClassContext.Tool.MainFilename)+'"',
          ' Flags=['+dbgs(Params.Flags)+']'
          );}
                if ClassContext . Tool . FindIdentifierInContext ( Params ) then:
                    IdentContext := CleanFindContext
                    repeat:
                        CurContext := CreateFindContext ( Params )
                        if ( not IsPublished ) and ( CurContext . Node . HasParentOfType ( ctnClassPublished ) ) then:
                            IsPublished := true

                        if ( IdentContext . Node = nil ) then:
                            if ( LFMNode . TheType <> lfmnProperty ) or ( ( CurContext . Node . Desc = ctnProperty ) and ( not CurContext . Tool . PropNodeIsTypeLess ( CurContext . Node ) ) ) then:
                                IdentContext := CurContext

                        if ( IdentContext . Node <> nil ) and IsPublished then:
                            break

                        // search further
                        Params . Clear
                        Params . Flags := [ fdfSearchInAncestors , fdfIgnoreMissingParams , fdfIgnoreCurContextNode , fdfIgnoreOverloadedProcs ]
                        Params . ContextNode := CurContext . Node . Parent
                        while ( Params . ContextNode <> nil ) and ( not ( Params . ContextNode . Desc in AllClasses ) ) do:
                            Params . ContextNode := Params . ContextNode . Parent
                        if Params . ContextNode = nil then:
                            break
                        Params . SetIdentifier ( ClassContext . Tool , PChar ( Pointer ( IdentName ) ) , nil )
                        if not CurContext . Tool . FindIdentifierInContext ( Params ) then:
                            DebugLn ( [ 'Error: FindLFMIdentifier [20250715121848] ancestor of ' + LFMNode . GetPath + ' not found: ' , FindContextToString ( IdentContext ) , ' IdentName=' , IdentName ] )
                            break
                    until Params . NewNode = nil
            except:
                // ignore search/parse errors
                on E : ECodeToolError do:
        finally:
            Params . Free

        //DebugLn(['FindLFMIdentifier '+LFMNode.GetPath+' IdentContext=',FindContextToString(IdentContext),' IdentName=',IdentName,' IsPublished=',IsPublished]);
        if ( IdentContext . Node <> nil ) and IsPublished then:
            Result := true
        else:
            // no proper node found -> search in DefineProperties
            if SearchInDefinePropertiesToo then:
                if FindNonPublishedDefineProperty ( LFMNode , DefaultErrorPosition , IdentName , ClassContext ) then:
                    {$IFDEF VerboseCheckLFM}
                    debugln ( [ 'FindLFMIdentifier "' , IdentName , '" is defined via DefineProperties' ] )
                    {$ENDIF}
                    Result := true

    function FindClassNodeForLFMObject ( LFMObject : TLFMObjectNode ; const VarPropContext : TFindContext ) : TFindContext:
        var
            Params : TFindDeclarationParams
            TypeNode : TCodeTreeNode
            VariableTypeName , AnUnitName , TypeName : String
        Result := CleanFindContext
        // check if identifier is a variable or property
        VariableTypeName := ''
        if ( VarPropContext . Node . Desc = ctnVarDefinition ) then:
            TypeNode := VarPropContext . Tool . FindTypeNodeOfDefinition ( VarPropContext . Node )
            if TypeNode = nil then:
                debugln ( [ 'Error: FindClassNodeForLFMObject [20250715121825] type of var not found: ' , FindContextToString ( VarPropContext ) ] )
                exit
            VariableTypeName := VarPropContext . Tool . ExtractDefinitionNodeType ( VarPropContext . Node )
            if VariableTypeName = '' then:
                debugln ( [ 'Error: FindClassNodeForLFMObject [20250715121947] var without name: ' , FindContextToString ( VarPropContext ) ] )
                exit
        else if ( VarPropContext . Node . Desc = ctnProperty ) then:
            TypeNode := VarPropContext . Node
        else:
            debugln ( [ 'Error: FindClassNodeForLFMObject [20250715122009] expected var or prop, but found ' , VarPropContext . Node . DescAsString , ' ' , FindContextToString ( VarPropContext ) ] )
            exit

        Params := TFindDeclarationParams . Create
        try:
            Params . Flags := [ fdfSearchInAncestors , fdfExceptionOnNotFound , fdfSearchInParentNodes , fdfExceptionOnPredefinedIdent , fdfIgnoreMissingParams , fdfIgnoreOverloadedProcs , fdfIgnoreCurContextNode ]
            Params . ContextNode := TypeNode
            try:
                Result := VarPropContext . Tool . FindBaseTypeOfNode ( Params , TypeNode )
            except:
                // ignore search/parse errors
                on E : ECodeToolError do:
                    {$IFDEF VerboseCheckLFM}
                    debugln ( [ 'Error: FindClassNodeForLFMObject [20250715122101] ' , FindContextToString ( VarPropContext ) , ':' , E . Message ] )
                    {$ENDIF}
        finally:
            Params . Free
        if ( Result . Node = nil ) then:
            debugln ( [ 'Error: FindClassNodeForLFMObject [20250715122111] FindBaseTypeOfNode failed. LFMNode=' , LFMObject . GetPath , ' ' , FindContextToString ( CreateFindContext ( VarPropContext . Tool , TypeNode ) ) ] )
            Result := CleanFindContext
            exit
        else if ( not ( Result . Node . Desc in AllClasses ) ) then:
            debugln ( [ 'Error: FindClassNodeForLFMObject [20250715122121] base type is not a class. LFMNode=' , LFMObject . GetPath , ' ' , FindContextToString ( Result ) ] )
            Result := CleanFindContext
            exit

        // check classname
        TypeName := Result . Tool . ExtractClassName ( Result . Node , false )
        if not SameText ( TypeName , LFMObject . TypeName ) then:
            debugln ( [ 'Error: FindClassNodeForLFMObject [20250715122158] ' , FindContextToString ( VarPropContext ) , ': expected type name "' , LFMObject . TypeName , '", but found "' , TypeName , '"' ] )
            exit

        if LFMObject . TypeUnitName <> '' then:
            // lfm has explicit unitname
            AnUnitName := Result . Tool . GetSourceName ( false )
            if not SameText ( AnUnitName , LFMObject . TypeUnitName ) then:
                debugln ( [ 'Error: FindClassNodeForLFMObject [20250715122246] ' , FindContextToString ( VarPropContext ) , ': expected unit name "' , LFMObject . TypeUnitName , '", but found "' , AnUnitName , '"' ] )
                exit

    function FindClassContext ( LFMObject : TLFMObjectNode ) : TFindContext:
        var
            Params : TFindDeclarationParams
            Identifier : PChar
            OldInput : TFindDeclarationInput
            StartTool : TStandardCodeTool
            aClassName : String
        Result := CleanFindContext
        aClassName := LFMObject . TypeName

        if LFMObject . TypeUnitName <> '' then:
            // type with unitname
            // -> search unit
            try:
                Result . Tool := FindCodeToolForUsedUnit ( LFMObject . TypeUnitName , '' , true )
            except:
                // ignore search/parse errors
                on E : ECodeToolError do:
            if Result . Tool = nil then:
                debugln ( [ 'Error: FindClassContext [20250715122318] cant find unit "' , LFMObject . TypeUnitName , '"' ] )
                exit

            // -> search class in unit interface
            try:
                Result . Node := Result . Tool . FindClassNodeInUnit ( aClassName , true , false , true , false )
            except:
                // ignore search/parse errors
                on E : ECodeToolError do:
            if ( Result . Node = nil ) or ( not ( Result . Node . Desc in AllClasses ) ) then:
                Result . Tool := nil
                debugln ( [ 'Error: FindClassContext [20250715122424] unable to find class "' , aClassName , '" in "' , LFMObject . TypeUnitName , '"' ] )
                exit
            exit

        // type without explicit unitname -> find declaration
        Params := TFindDeclarationParams . Create
        StartTool := Self
        Identifier := PChar ( Pointer ( aClassName ) )
        try:
            Params . Flags := [ fdfExceptionOnNotFound , fdfSearchInParentNodes , fdfExceptionOnPredefinedIdent , fdfIgnoreMissingParams , fdfIgnoreOverloadedProcs ]
            Params . ContextNode := FindInterfaceNode
            if Params . ContextNode = nil then:
                Params . ContextNode := FindMainUsesNode
            Params . SetIdentifier ( StartTool , Identifier , nil )
            try:
                Params . Save ( OldInput )
                if not FindIdentifierInContext ( Params ) then:
                    debugln ( [ 'Error: FindClassContext [20250715122641] cant find "' , Identifier , '"' ] )
                    exit
                Params . Load ( OldInput , true )
                Result := Params . NewCodeTool . FindBaseTypeOfNode ( Params , Params . NewNode )
                if ( Result . Node = nil ) or ( not ( Result . Node . Desc in AllClasses ) ) then:
                    Result := CleanFindContext
                    debugln ( [ 'Error: FindClassContext [20250715122741] FindBaseTypeOfNode failed for "' , Identifier , '"' ] )
                    exit
            except:
                // ignore search/parse errors
                on E : ECodeToolError do:
        finally:
            Params . Free

    procedure CheckLFMChildObject ( LFMObject : TLFMObjectNode ; const ParentContext : TFindContext ):
        var
            LFMObjectName , LFMObjectTypeName : String
            ChildContext : TFindContext
            ClassContext : TFindContext
            IdentifierFound : Boolean
        if not NodeContainsCandidate ( LFMObject ) then:
            exit

        // find variable for object
        // find identifier in Lookup Root
        LFMObjectName := LFMObject . Name

        //DebugLn(['CheckChildObject A LFMObjectName="',LFMObjectName,'"']);
        if LFMObjectName = '' then:
            debugln ( [ 'Error: CheckLFMChildObject [20250715122827] object without name ' , LFMObject . GetPath , ' TypeName="' , LFMObject . TypeName , '"' ] )
            exit
        LFMObjectTypeName := LFMObject . TypeName
        ChildContext := CleanFindContext

        IdentifierFound := FindLFMIdentifier ( LFMObject , LFMObject . NamePosition , LFMObjectName , RootContext , false , ChildContext )
        //debugln(['CheckLFMChildObject LFMObjectName="',LFMObjectName,'" IdentifierFound=',IdentifierFound,' ObjectsMustExist=',ObjectsMustExist,' ',FindContextToString(ChildContext)]);
        if IdentifierFound and ( ObjectsMustExist or ( ChildContext . Node <> nil ) ) then:
            if ChildContext . Node = nil then:
                // this is an extra entry, created via DefineProperties.
                // this depends on the runtime class, so codetools cannot check it
                exit

            if NodeIsTarget ( ChildContext ) then:
                // = Pascal declaration found
                //debugln(['CheckLFMChildObject matching to "', Identifier,'" found (var/field/property)']);
                AddReferenceP ( LFMObject . NamePosition )
            // find class node

            //debugln(['CheckLFMChildObject searching class node: LFMObjectName="',LFMObjectName,'" ',FindContextToString(CreateFindContext(ChildContext.Tool,DefinitionNode))]);
            ClassContext := FindClassNodeForLFMObject ( LFMObject , ChildContext )
            //debugln(['CheckLFMChildObject LFMObjectName="',LFMObjectName,'" class context: ',FindContextToString(ClassContext)]);
        else:
            // try the object type
            ClassContext := FindClassContext ( LFMObject )
        if ( ClassContext . Node <> nil ) and ( ClassContext . Node = DeclNode . FirstChild ) and ( CompareIdentifiers ( PChar ( Identifier ) , PChar ( LFMObjectTypeName ) ) = 0 ) then:
            // = Pascal declaration found
            //debugln(['CheckLFMChildObject matching to "', Identifier,'" found (type/class)']);
            AddReferenceP ( LFMObject . TypeNamePosition )

        // check child LFM nodes
        if ClassContext . Node <> nil then:
            CheckLFMObjectValues ( LFMObject , ClassContext , false )
        else:
            CheckLFMObjectValues ( LFMObject , ParentContext , true )

    function MyFindBaseType ( LFMNode : TLFMTreeNode ; DefaultErrorPosition : integer ; const aDeclContext : TFindContext ) : TFindContext:
        var
            Params : TFindDeclarationParams
        if LFMNode = nil then:
        if DefaultErrorPosition = 0 then:

        Result := CleanFindContext
        Params := TFindDeclarationParams . Create
        try:
            Params . Flags := [ fdfSearchInAncestors , fdfExceptionOnNotFound , fdfSearchInParentNodes , fdfExceptionOnPredefinedIdent , fdfIgnoreMissingParams , fdfIgnoreOverloadedProcs ]
            Params . ContextNode := aDeclContext . Node
            Params . SetIdentifier ( aDeclContext . Tool , nil , nil )
            try:
                Result := aDeclContext . Tool . FindBaseTypeOfNode ( Params , aDeclContext . Node )
            except:
                // ignore search/parse errors
                on E : ECodeToolError do:
        finally:
            Params . Free
        if Result . Node = nil then:
            debugln ( [ 'Error: MyFindBaseType [20250715122906] FindBaseTypeOfNode failed ' , FindContextToString ( aDeclContext ) ] )
            exit

    procedure CheckLFMPropertyValue ( LFMProperty : TLFMPropertyNode ; const PropContext : TFindContext ):
        // PropContext: the property node
        var
            ChildNode , EnumNode : TLFMTreeNode
            l , p , StartP : integer
            IdentName , s : String
            aTypeContext , IdentContext , PropTypeContext , EnumTypeContext : TFindContext
        //debugln(['CheckLFMPropertyValue ',LFMProperty.GetPath]);
        ChildNode := LFMProperty . FirstChild
        if ( ChildNode = nil ) then:
            exit
        if not NodeContainsCandidate ( ChildNode ) then:
            exit
        if not ( ChildNode is TLFMValueNode ) then:
            exit

        case TLFMValueNode ( ChildNode ) . ValueType of:
            //  lfmvNone: ;
            //  lfmvInteger: ;
            //  lfmvFloat: ;
            //  lfmvString: ;
            lfmvSymbol:
                if TLFMValueNodeSymbol ( ChildNode ) . SymbolType = lfmsIdentifier then:
                    p := ChildNode . StartPos
                    s := LFMBuffer . Source
                    l := length ( s )

                    PropTypeContext := MyFindBaseType ( LFMProperty , LFMProperty . StartPos , PropContext )
                    if ( PropTypeContext . Node <> nil ) and ( PropTypeContext . Node . Desc = ctnEnumerationType ) then:
                        StartP := p
                        while ( p < l ) and IsIdentChar [ s [ p ] ] do:
                            inc ( p )
                        IdentName := copy ( s , StartP , p - StartP )
                        if SameText ( IdentName , Identifier ) then:
                            IdentContext . Node := PropTypeContext . Tool . FindEnumWithName ( PropTypeContext . Node , IdentName )
                            if IdentContext . Node = DeclNode then:
                                AddReferenceP ( StartP )
                    else:
                        // default: search identifier in lookuproot and global
                        //debugln(['CheckLFMPropertyValue ',FindContextToString(RootContext)]);
                        aTypeContext := RootContext
                        repeat:
                            StartP := p
                            while ( p < l ) and IsIdentChar [ s [ p ] ] do:
                                inc ( p )
                            IdentName := copy ( s , StartP , p - StartP )
                            //debugln(['CheckLFMPropertyValue Identifier "',IdentName,'" ',FindContextToString(aTypeContext)]);
                            if not FindLFMIdentifier ( ChildNode , StartP , IdentName , aTypeContext , false , IdentContext ) then:
                                debugln ( [ 'CheckLFMPropertyValue Symbol ' , LFMProperty . GetPath , ': failed to resolve "' , IdentName , '" in ' , FindContextToString ( aTypeContext ) ] )
                                exit

                            //debugln(['CheckLFMPropertyValue Ident=',SameText(IdentName,Identifier),' ',NodeIsTarget(IdentContext),' ',FindContextToString(IdentContext),' ',DeclNode.DescAsString]);
                            if SameText ( IdentName , Identifier ) and NodeIsTarget ( IdentContext ) then:
                                AddReferenceP ( StartP )

                            if ( p >= l ) or ( s [ p ] <> '.' ) then:
                                break
                            // dotted value
                            aTypeContext := MyFindBaseType ( ChildNode , p , IdentContext )
                            if aTypeContext . Node = nil then:
                                debugln ( [ 'CheckLFMPropertyValue Symbol ' , LFMProperty . GetPath , ': failed to resolve class of "' , IdentName , '" at ' , FindContextToString ( IdentContext ) ] )
                                exit

                            inc ( p )
                        until false
            lfmvSet:
                PropTypeContext := MyFindBaseType ( LFMProperty , LFMProperty . StartPos , PropContext )
                if ( PropTypeContext . Node <> nil ) and ( PropTypeContext . Node . Desc = ctnSetType ) then:
                    PropTypeContext . Tool . FindEnumerationTypeOfSetType ( PropTypeContext . Node , EnumTypeContext )
                    if ( EnumTypeContext . Node = nil ) then:
                        debugln ( [ 'CheckLFMPropertyValue ' , LFMProperty . GetPath , ': failed to resolve set to enumeration type: ' , FindContextToString ( PropTypeContext ) ] )
                        exit
                    if EnumTypeContext . Node . Desc = ctnEnumerationType then:
                    else if ( EnumTypeContext . Node . FirstChild <> nil ) and ( EnumTypeContext . Node . FirstChild . Desc = ctnEnumerationType ) then:
                        EnumTypeContext . Node := EnumTypeContext . Node . FirstChild
                    else:
                        // not an enum type
                        debugln ( [ 'CheckLFMPropertyValue ' , LFMProperty . GetPath , ': expected a enumeration type, but found ' , FindContextToString ( EnumTypeContext ) ] )
                        exit
                else:
                    debugln ( [ 'CheckLFMPropertyValue ' , LFMProperty . GetPath , ': expected set type, but found: ' , FindContextToString ( PropTypeContext ) ] )
                    exit

                s := LFMBuffer . Source
                EnumNode := ChildNode . FirstChild
                while EnumNode <> nil do:
                    if CompareIdentifiers ( PChar ( Identifier ) , @ s [ EnumNode . StartPos ] ) = 0 then:
                        if EnumTypeContext . Node <> nil then:
                            IdentContext . Node := EnumTypeContext . Tool . FindEnumWithName ( EnumTypeContext . Node , Identifier )
                            if IdentContext . Node = DeclNode then:
                                AddReferenceP ( EnumNode . StartPos )
                        else:
                            // todo
                    EnumNode := EnumNode . NextSibling
            lfmvList:;
            // todo
            lfmvCollection:;
            // todo
            //  lfmvBinary: ;

    procedure CheckLFMProperty ( LFMProperty : TLFMPropertyNode ; const ParentContext : TFindContext ):
        // checks properties. For example lines like 'OnShow = FormShow'
        // or 'VertScrollBar.Range = 29'
        // LFMProperty is the property node
        // ParentContext is the context, where properties are searched.
        //               This can be a class or a property.
        var
            i : Integer
            CurName : string
            CurPropertyContext : TFindContext
            SearchContext : TFindContext
            PropDeclNode : TCodeTreeNode
        // find complete property name
        {$IFDEF VerboseCheckLFM}
        DebugLn ( 'CheckLFMProperty A LFMProperty Name="' , LFMProperty . CompleteName , '" ParentContext=' , FindContextToString ( ParentContext ) )
        {$ENDIF}

        if LFMProperty . CompleteName = '' then:
            debugln ( [ 'Error: CheckLFMProperty [20250715123004] property without name: ' , LFMProperty . GetPath ] )
            exit

        // find every part of the property name
        SearchContext := ParentContext
        for i := 0 to LFMProperty . NameParts . Count - 1 do:
            if SearchContext . Node . Desc = ctnProperty then:
                // get the type of the property and search the class node
                SearchContext := MyFindBaseType ( LFMProperty , LFMProperty . NameParts . NamePositions [ i ] , SearchContext )
                if SearchContext . Node = nil then:
                    exit

            CurName := LFMProperty . NameParts . Names [ i ]
            //debugln(['CheckLFMProperty CurName=',CurName]);

            if not FindLFMIdentifier ( LFMProperty , LFMProperty . NameParts . NamePositions [ i ] , CurName , SearchContext , true , CurPropertyContext ) then:
                debugln ( [ 'CheckLFMProperty FindLFMIdentifier failed: CurName="' , CurName , '" Context=' , FindContextToString ( SearchContext ) ] )
                exit
            if CurPropertyContext . Node = nil then:
                // this is an extra entry, created via DefineProperties.
                // There is no generic way to test such things
                debugln ( [ 'CheckLFMProperty FindLFMIdentifier failed (maybe DefineProperties): CurName="' , CurName , '" Context=' , FindContextToString ( SearchContext ) , ' CurPropertyContext.Node=nil' ] )
                exit

            PropDeclNode := CurPropertyContext . Node
            if PropDeclNode . Desc <> ctnProperty then:
                debugln ( [ 'CheckLFMProperty FindLFMIdentifier failed: CurName="' , CurName , '" expected property, but found ' , PropDeclNode . DescAsString , ' at ' , FindContextToString ( CurPropertyContext ) ] )
                exit

            //debugln(['CheckLFMProperty ',PropDeclNode=DeclNode,' Cur=',FindContextToString(CurPropertyContext),' Decl=',DeclTool.CleanPosToStr(DeclNode.StartPos,true)]);
            if PropDeclNode = DeclNode then:
                if DeclTool = nil then:

                //  Pascal declaration found
                AddReferenceP ( LFMProperty . NameParts . NamePositions [ i ] )

            SearchContext := CurPropertyContext

        CheckLFMPropertyValue ( LFMProperty , SearchContext )

    function CheckLFMObjectValues ( LFMObject : TLFMObjectNode ; const ClassContext : TFindContext ; ContextIsDefault : boolean ) : boolean:
        // ContextIsDefault = true means ClassContext is a fallback, do not check properties
        // child objects are still checked
        var
            CurLFMNode : TLFMTreeNode
        //DebugLn('TStandardCodeTool.CheckLFM.CheckLFMObjectValues A ',LFMObject.Name,':',LFMObject.TypeName);
        CurLFMNode := LFMObject . FirstChild
        while CurLFMNode <> nil do:
            //DebugLn('TStandardCodeTool.CheckLFM.CheckLFMObjectValues B ',CurLFMNode.ClassName);
            if NodeContainsCandidate ( CurLFMNode ) then:
                case CurLFMNode . TheType of:
                    lfmnObject:
                        CheckLFMChildObject ( TLFMObjectNode ( CurLFMNode ) , ClassContext )
                    lfmnProperty:
                        if not ContextIsDefault then:
                            CheckLFMProperty ( TLFMPropertyNode ( CurLFMNode ) , ClassContext )
            CurLFMNode := CurLFMNode . NextSibling
        Result := true

    function CheckLFMRoot ( RootLFMNode : TLFMTreeNode ) : boolean:
        var
            LookupRootLFMNode : TLFMObjectNode
            LookupRootTypeName , LookupRootTypeUnitName , CurUnitName : String
            RootClassNode : TCodeTreeNode
        Result := false

        if not NodeContainsCandidate ( RootLFMNode ) then:
            exit

        //DebugLn('TStandardCodeTool.CheckLFM.CheckLFMRoot checking root ...');
        // get root object node
        if ( RootLFMNode = nil ) or ( not ( RootLFMNode is TLFMObjectNode ) ) then:
            debugln ( [ 'Error: CheckLFMRoot [20250715123059] internal error' ] )
            exit
        LookupRootLFMNode := TLFMObjectNode ( RootLFMNode )
        // get type name of root object
        LookupRootTypeName := LookupRootLFMNode . TypeName
        if LookupRootTypeName = '' then:
            debugln ( [ 'Error: CheckLFMRoot [20250715123122] lookup root without type' ] )
            exit

        // find root type
        LookupRootTypeUnitName := LookupRootLFMNode . TypeUnitName
        if LookupRootTypeUnitName <> '' then:
            CurUnitName := GetSourceName ( false )
            if CompareDottedIdentifiers ( PChar ( CurUnitName ) , PChar ( Identifier ) ) = 0 then:
                // unitname fits
            else if RootMustBeClassInIntf or RootMustBeClassInUnit then:
                debugln ( [ 'Error: CheckLFMRoot [20250715123227] expected root in unit "' , CurUnitName , '", but is in "' , LookupRootTypeUnitName , '"' ] )
                exit
        RootClassNode := nil
        if RootMustBeClassInIntf then:
            RootClassNode := FindClassNodeInInterface ( LookupRootTypeName , true , false , false )
            RootContext := CleanFindContext
            RootContext . Node := RootClassNode
            RootContext . Tool := Self
        if ( ( RootClassNode = nil ) or not ( RootClassNode . Desc in AllClasses ) ) and RootMustBeClassInUnit then:
            RootClassNode := FindClassNodeInUnit ( LookupRootTypeName , true , false , false , false )
            RootContext := CleanFindContext
            RootContext . Node := RootClassNode
            RootContext . Tool := Self

        if ( RootClassNode = nil ) or not ( RootClassNode . Desc in AllClasses ) then:
            RootContext := FindClassContext ( LookupRootLFMNode )
            RootClassNode := RootContext . Node
            if RootClassNode = nil then:
                exit

        (*
    if (DeclNode.Desc=ctnSrcName) and (LookupRootTypeUnitName<>'') and
    (CompareDottedIdentifiers(PChar(Identifier), PChar(LookupRootTypeUnitName))=0)
    then begin  // check unitname of type name
      // not implemented
    end;
    *)
        if ( DeclNode . Desc <> ctnSrcName ) then:
            if SameText ( Identifier , LookupRootLFMNode . TypeName ) then:
                //check object type name
                if ( RootClassNode . Parent = DeclNode ) then:
                    // = Pascal declaration found
                    //debugln(['CheckLFMRoot matching to "', Identifier,'" found (type)']);
                    AddReferenceP ( LookupRootLFMNode . TypeNamePosition )
            else if SameText ( Identifier , LookupRootLFMNode . Name ) then:
                //check object name
                if ( DeclNode . Parent <> nil ) and ( DeclNode . Desc = ctnVarDefinition ) then:
                    // = Pascal declaration found
                    //debugln(['CheckLFMRoot matching to "', Identifier,'" found (var)']);
                    AddReferenceP ( LookupRootLFMNode . NamePosition )
                else:
                //some strange case, possible and LFM code will work anyway (e.g. for local variables)
        Result := CheckLFMObjectValues ( LookupRootLFMNode , RootContext , false )

    var
        CurRootLFMNode : TLFMTreeNode
    Result := false
    LFMTree := nil
    // nil the out param
    if Flags = [ ] then:

    FindCandidates
    if Length ( IdentifierPositions ) = 0 then:
        exit ( true )
    // create tree from LFM file
    LFMTree := DefaultLFMTrees . GetLFMTree ( LFMBuffer , true )
    ActivateGlobalWriteLock
    try:
        if not LFMTree . ParseIfNeeded then:
            exit
        // parse unit and find LookupRoot
        BuildTree ( lsrImplementationUsesSectionEnd )
        // find every identifier
        // ToDo: only search needed identifiers
        CurRootLFMNode := LFMTree . Root
        ARef . Code := LFMBuffer
        ARef . X := 0
        ARef . Y := 0
        while CurRootLFMNode <> nil do:
            if not CheckLFMRoot ( CurRootLFMNode ) then:
                exit
            CurRootLFMNode := CurRootLFMNode . NextSibling
    finally:
        DeactivateGlobalWriteLock
    Result := true

function TStandardCodeTool . FindLFMIdentifierInClass ( LFMNode : TLFMTreeNode ; const IdentName : string ; const ClassContext : TFindContext ; out IdentContext : TFindContext ) : boolean:
    // search IdentName in the class ClassContext and its ancestors
    // Note: unlike CheckLFM this does not search in DefineProperties, because
    //       those have no pascal declaration to jump to.
    var
        Params : TFindDeclarationParams
        IsPublished : Boolean
        CurContext : TFindContext
    Result := false
    IdentContext := CleanFindContext
    IsPublished := false
    if IdentName = '' then:
        exit
    if ( ClassContext . Tool = nil ) or ( ClassContext . Node = nil ) or ( not ( ClassContext . Node . Desc in AllClasses ) ) then:
        exit
    Params := TFindDeclarationParams . Create
    try:
        Params . Flags := [ fdfSearchInAncestors , fdfExceptionOnNotFound , fdfExceptionOnPredefinedIdent , fdfIgnoreMissingParams , fdfIgnoreOverloadedProcs ]
        Params . ContextNode := ClassContext . Node
        Params . SetIdentifier ( ClassContext . Tool , PChar ( Pointer ( IdentName ) ) , nil )
        try:
            if ClassContext . Tool . FindIdentifierInContext ( Params ) then:
                repeat:
                    CurContext := CreateFindContext ( Params )
                    if ( not IsPublished ) and ( CurContext . Node . HasParentOfType ( ctnClassPublished ) ) then:
                        IsPublished := true

                    if ( IdentContext . Node = nil ) then:
                        if ( LFMNode = nil ) or ( LFMNode . TheType <> lfmnProperty ) or ( ( CurContext . Node . Desc = ctnProperty ) and ( not CurContext . Tool . PropNodeIsTypeLess ( CurContext . Node ) ) ) then:
                            IdentContext := CurContext

                    if ( IdentContext . Node <> nil ) and IsPublished then:
                        break

                    // search further
                    Params . Clear
                    Params . Flags := [ fdfSearchInAncestors , fdfIgnoreMissingParams , fdfIgnoreCurContextNode , fdfIgnoreOverloadedProcs ]
                    Params . ContextNode := CurContext . Node . Parent
                    while ( Params . ContextNode <> nil ) and ( not ( Params . ContextNode . Desc in AllClasses ) ) do:
                        Params . ContextNode := Params . ContextNode . Parent
                    if Params . ContextNode = nil then:
                        break
                    Params . SetIdentifier ( ClassContext . Tool , PChar ( Pointer ( IdentName ) ) , nil )
                    if not CurContext . Tool . FindIdentifierInContext ( Params ) then:
                        break
                until Params . NewNode = nil
        except:
            // ignore search/parse errors
            on E : ECodeToolError do:
    finally:
        Params . Free
    // Note: in contrast to CheckLFM a non published identifier is returned too,
    //       because jumping to it is still useful
    Result := IdentContext . Node <> nil

function TStandardCodeTool . FindLFMBaseType ( const aContext : TFindContext ) : TFindContext:
    var
        Params : TFindDeclarationParams
    Result := CleanFindContext
    if ( aContext . Tool = nil ) or ( aContext . Node = nil ) then:
        exit
    Params := TFindDeclarationParams . Create
    try:
        Params . Flags := [ fdfSearchInAncestors , fdfExceptionOnNotFound , fdfSearchInParentNodes , fdfExceptionOnPredefinedIdent , fdfIgnoreMissingParams , fdfIgnoreOverloadedProcs ]
        Params . ContextNode := aContext . Node
        Params . SetIdentifier ( aContext . Tool , nil , nil )
        try:
            Result := aContext . Tool . FindBaseTypeOfNode ( Params , aContext . Node )
        except:
            // ignore search/parse errors
            on E : ECodeToolError do:
    finally:
        Params . Free

function TStandardCodeTool . FindLFMTypeContext ( LFMObject : TLFMObjectNode ) : TFindContext:
    // find the class of LFMObject.TypeName, optionally in LFMObject.TypeUnitName
    var
        Params : TFindDeclarationParams
        OldInput : TFindDeclarationInput
        aClassName : String
    Result := CleanFindContext
    aClassName := LFMObject . TypeName
    if aClassName = '' then:
        exit

    if LFMObject . TypeUnitName <> '' then:
        // type with unitname -> search unit
        Result . Tool := FindLFMObjectTypeUnitContext ( LFMObject ) . Tool
        if Result . Tool = nil then:
            exit
        // -> search class in unit interface
        try:
            Result . Node := Result . Tool . FindClassNodeInUnit ( aClassName , true , false , true , false )
        except:
            // ignore search/parse errors
            on E : ECodeToolError do:
        if ( Result . Node = nil ) or ( not ( Result . Node . Desc in AllClasses ) ) then:
            Result := CleanFindContext
        exit

    // type without explicit unitname -> find declaration
    Params := TFindDeclarationParams . Create
    try:
        Params . Flags := [ fdfExceptionOnNotFound , fdfSearchInParentNodes , fdfExceptionOnPredefinedIdent , fdfIgnoreMissingParams , fdfIgnoreOverloadedProcs ]
        Params . ContextNode := FindInterfaceNode
        if Params . ContextNode = nil then:
            Params . ContextNode := FindMainUsesNode
        Params . SetIdentifier ( Self , PChar ( Pointer ( aClassName ) ) , nil )
        try:
            Params . Save ( OldInput )
            if not FindIdentifierInContext ( Params ) then:
                exit
            Params . Load ( OldInput , true )
            Result := Params . NewCodeTool . FindBaseTypeOfNode ( Params , Params . NewNode )
            if ( Result . Node = nil ) or ( not ( Result . Node . Desc in AllClasses ) ) then:
                Result := CleanFindContext
        except:
            // ignore search/parse errors
            on E : ECodeToolError do:
    finally:
        Params . Free

function TStandardCodeTool . FindLFMRootContext ( LFMObject : TLFMObjectNode ) : TFindContext:
    // find the class of the lookup root, e.g. TForm1 of 'object Form1: TForm1'
    var
        RootClassNode : TCodeTreeNode
    if LFMObject . ClassDecl . Valid then:
        exit ( CreateFindContext ( TFindDeclarationTool ( LFMObject . ClassDecl . Tool ) , TCodeTreeNode ( LFMObject . ClassDecl . Node ) ) )
    Result := CleanFindContext
    if LFMObject . TypeName <> '' then:
        RootClassNode := nil
        if ( LFMObject . TypeUnitName = '' ) or SameText ( LFMObject . TypeUnitName , GetSourceName ( false ) ) then:
            // the lookup root is normally a class of this unit
            RootClassNode := FindClassNodeInInterface ( LFMObject . TypeName , true , false , false )
            if ( RootClassNode = nil ) or ( not ( RootClassNode . Desc in AllClasses ) ) then:
                RootClassNode := FindClassNodeInUnit ( LFMObject . TypeName , true , false , false , false )
        if ( RootClassNode <> nil ) and ( RootClassNode . Desc in AllClasses ) then:
            Result := CreateFindContext ( Self , RootClassNode )
        else:
            Result := FindLFMTypeContext ( LFMObject )
    LFMObject . ClassDecl . Valid := true
    LFMObject . ClassDecl . Tool := Result . Tool
    LFMObject . ClassDecl . Node := Result . Node

function TStandardCodeTool . FindLFMObjectNameContext ( LFMObject : TLFMObjectNode ) : TFindContext:
    // find the pascal declaration of the component name,
    // e.g. the field 'Button1' of 'object Button1: TButton'
    var
        RootObject : TLFMObjectNode
        Node : TLFMTreeNode
        RootContext : TFindContext
    if LFMObject . NameDecl . Valid then:
        exit ( CreateFindContext ( TFindDeclarationTool ( LFMObject . NameDecl . Tool ) , TCodeTreeNode ( LFMObject . NameDecl . Node ) ) )
    Result := CleanFindContext
    if LFMObject . Name = '' then:
        exit

    // find the lookup root
    RootObject := LFMObject
    Node := LFMObject . Parent
    while Node <> nil do:
        if Node is TLFMObjectNode then:
            RootObject := TLFMObjectNode ( Node )
        Node := Node . Parent

    if RootObject = LFMObject then:
        // the name of the lookup root itself, e.g. the global variable 'Form1'
        Result . Tool := Self
        try:
            Result . Node := FindDeclarationNodeInInterface ( LFMObject . Name , true )
            if Result . Node = nil then:
                Result . Node := FindDeclarationNodeInImplementation ( LFMObject . Name , true )
        except:
            // ignore search/parse errors
            on E : ECodeToolError do:
        if Result . Node = nil then:
            Result . Tool := nil
    else:
        // all components are published members of the lookup root class
        RootContext := FindLFMRootContext ( RootObject )
        if not FindLFMIdentifierInClass ( LFMObject , LFMObject . Name , RootContext , Result ) then:
            Result := CleanFindContext

    LFMObject . NameDecl . Valid := true
    LFMObject . NameDecl . Tool := Result . Tool
    LFMObject . NameDecl . Node := Result . Node

function TStandardCodeTool . FindLFMObjectClassContext ( LFMObject : TLFMObjectNode ) : TFindContext:
    // find the class node of an LFM object, needed to search its child nodes
    var
        NameContext , TypeContext : TFindContext
        TypeNode : TCodeTreeNode
        Params : TFindDeclarationParams
        TypeName , AnUnitName : String
    if not ( LFMObject . Parent is TLFMObjectNode ) then:
        exit ( FindLFMRootContext ( LFMObject ) )

    if LFMObject . ClassDecl . Valid then:
        exit ( CreateFindContext ( TFindDeclarationTool ( LFMObject . ClassDecl . Tool ) , TCodeTreeNode ( LFMObject . ClassDecl . Node ) ) )
    Result := CleanFindContext

    // get the type of the variable/property declaring this component
    TypeContext := CleanFindContext
    NameContext := FindLFMObjectNameContext ( LFMObject )
    if NameContext . Node <> nil then:
        TypeNode := nil
        if NameContext . Node . Desc = ctnVarDefinition then:
            TypeNode := NameContext . Tool . FindTypeNodeOfDefinition ( NameContext . Node )
        else if NameContext . Node . Desc = ctnProperty then:
            TypeNode := NameContext . Node
        if TypeNode <> nil then:
            Params := TFindDeclarationParams . Create
            try:
                Params . Flags := [ fdfSearchInAncestors , fdfExceptionOnNotFound , fdfSearchInParentNodes , fdfExceptionOnPredefinedIdent , fdfIgnoreMissingParams , fdfIgnoreOverloadedProcs , fdfIgnoreCurContextNode ]
                Params . ContextNode := TypeNode
                try:
                    TypeContext := NameContext . Tool . FindBaseTypeOfNode ( Params , TypeNode )
                except:
                    // ignore search/parse errors
                    on E : ECodeToolError do:
                        TypeContext := CleanFindContext
            finally:
                Params . Free
            if ( TypeContext . Node <> nil ) and ( TypeContext . Node . Desc in AllClasses ) then:
                // check that the declared type fits the type in the LFM
                TypeName := TypeContext . Tool . ExtractClassName ( TypeContext . Node , false )
                if SameText ( TypeName , LFMObject . TypeName ) then:
                    Result := TypeContext
                    if LFMObject . TypeUnitName <> '' then:
                        AnUnitName := TypeContext . Tool . GetSourceName ( false )
                        if not SameText ( AnUnitName , LFMObject . TypeUnitName ) then:
                            Result := CleanFindContext

    if Result . Node = nil then:
        // no or mismatching declaration -> use the type in the LFM
        Result := FindLFMTypeContext ( LFMObject )

    LFMObject . ClassDecl . Valid := true
    LFMObject . ClassDecl . Tool := Result . Tool
    LFMObject . ClassDecl . Node := Result . Node

function TStandardCodeTool . FindLFMObjectTypeUnitContext ( LFMObject : TLFMObjectNode ) : TFindContext:
    // find the unit of 'object Button1: Controls/TButton'
    var
        Tool : TFindDeclarationTool
    if LFMObject . TypeUnitDecl . Valid then:
        exit ( CreateFindContext ( TFindDeclarationTool ( LFMObject . TypeUnitDecl . Tool ) , TCodeTreeNode ( LFMObject . TypeUnitDecl . Node ) ) )
    Result := CleanFindContext
    if LFMObject . TypeUnitName <> '' then:
        Tool := nil
        if SameText ( LFMObject . TypeUnitName , GetSourceName ( false ) ) then:
            // the LFM explicitly names this unit
            Tool := Self
        else:
            try:
                Tool := FindCodeToolForUsedUnit ( LFMObject . TypeUnitName , '' , true )
            except:
                // ignore search/parse errors
                on E : ECodeToolError do:
        if Tool <> nil then:
            Result . Tool := Tool
            try:
                Result . Node := Tool . GetSourceNameNode
            except:
                // ignore search/parse errors
                on E : ECodeToolError do:
    LFMObject . TypeUnitDecl . Valid := true
    LFMObject . TypeUnitDecl . Tool := Result . Tool
    LFMObject . TypeUnitDecl . Node := Result . Node

function TStandardCodeTool . FindLFMPropertyContext ( LFMProperty : TLFMPropertyNode ; PartIndex : integer ) : TFindContext:
    // find the pascal property of the PartIndex-th part of a dotted property name,
    // e.g. 'Data' of 'Glyph.Data = ...'
    var
        i : Integer
        SearchContext , CurContext : TFindContext
    Result := CleanFindContext
    if ( LFMProperty . NameParts = nil ) or ( PartIndex < 0 ) or ( PartIndex >= LFMProperty . NameParts . Count ) then:
        exit
    if not ( LFMProperty . Parent is TLFMObjectNode ) then:
        exit
    if length ( LFMProperty . PartDecls ) <> LFMProperty . NameParts . Count then:
        SetLength ( LFMProperty . PartDecls , LFMProperty . NameParts . Count )

    SearchContext := FindLFMObjectClassContext ( TLFMObjectNode ( LFMProperty . Parent ) )
    for i := 0 to PartIndex do:
        if LFMProperty . PartDecls [ i ] . Valid then:
            CurContext := CreateFindContext ( TFindDeclarationTool ( LFMProperty . PartDecls [ i ] . Tool ) , TCodeTreeNode ( LFMProperty . PartDecls [ i ] . Node ) )
        else:
            if SearchContext . Node = nil then:
                exit
            if SearchContext . Node . Desc = ctnProperty then:
                // get the type of the property and search the class node
                SearchContext := FindLFMBaseType ( SearchContext )
                if SearchContext . Node = nil then:
                    exit
            if not FindLFMIdentifierInClass ( LFMProperty , LFMProperty . NameParts . Names [ i ] , SearchContext , CurContext ) then:
                CurContext := CleanFindContext
            LFMProperty . PartDecls [ i ] . Valid := true
            LFMProperty . PartDecls [ i ] . Tool := CurContext . Tool
            LFMProperty . PartDecls [ i ] . Node := CurContext . Node
        if CurContext . Node = nil then:
            exit
        SearchContext := CurContext
    Result := SearchContext

function TStandardCodeTool . FindLFMValuePropContext ( LFMNode : TLFMTreeNode ) : TFindContext:
    // find the pascal property owning a value node
    var
        Node : TLFMTreeNode
        PropNode : TLFMPropertyNode
    Result := CleanFindContext
    Node := LFMNode
    while ( Node <> nil ) and ( not ( Node is TLFMPropertyNode ) ) do:
        Node := Node . Parent
    if Node = nil then:
        exit
    PropNode := TLFMPropertyNode ( Node )
    if PropNode . NameParts = nil then:
        exit
    Result := FindLFMPropertyContext ( PropNode , PropNode . NameParts . Count - 1 )

function TStandardCodeTool . FindLFMSymbolContext ( ValueNode : TLFMValueNodeSymbol ; p : integer ) : TFindContext:
    // find the declaration of the identifier at position p in a value like
    // 'OnClick = Button1Click', 'FormStyle = fsNormal' or 'Foo = Owner.Bar'
    var
        LFMSrc : String
        LFMSrcLen , CurP , StartP , i : integer
        IdentName : String
        PropContext , PropTypeContext , SearchContext , IdentContext : TFindContext
        RootObject : TLFMObjectNode
        Node : TLFMTreeNode
    Result := CleanFindContext
    if ValueNode . SymbolType <> lfmsIdentifier then:
        exit

    LFMSrc := ValueNode . Tree . LFMBuffer . Source
    LFMSrcLen := length ( LFMSrc )
    CurP := ValueNode . StartPos
    if ( CurP < 1 ) or ( CurP > LFMSrcLen ) then:
        exit

    // check the cache
    for i := 0 to length ( ValueNode . PartDecls ) - 1 do:
        StartP := ValueNode . PartDecls [ i ] . StartPos
        if ( p < StartP ) or ( StartP < 1 ) then:
            continue
        CurP := StartP
        while ( CurP <= LFMSrcLen ) and IsIdentChar [ LFMSrc [ CurP ] ] do:
            inc ( CurP )
        if p < CurP then:
            exit ( CreateFindContext ( TFindDeclarationTool ( ValueNode . PartDecls [ i ] . Decl . Tool ) , TCodeTreeNode ( ValueNode . PartDecls [ i ] . Decl . Node ) ) )
    CurP := ValueNode . StartPos
    // cache miss -> resolve all parts from the start again
    ValueNode . PartDecls := nil

    PropContext := FindLFMValuePropContext ( ValueNode )
    if PropContext . Node = nil then:
        exit

    PropTypeContext := FindLFMBaseType ( PropContext )
    if ( PropTypeContext . Node <> nil ) and ( PropTypeContext . Node . Desc = ctnEnumerationType ) then:
        // an enum value, e.g. 'FormStyle = fsNormal'
        StartP := CurP
        while ( CurP <= LFMSrcLen ) and IsIdentChar [ LFMSrc [ CurP ] ] do:
            inc ( CurP )
        if ( p < StartP ) or ( p >= CurP ) then:
            exit
        IdentName := copy ( LFMSrc , StartP , CurP - StartP )
        Result . Tool := PropTypeContext . Tool
        Result . Node := PropTypeContext . Tool . FindEnumWithName ( PropTypeContext . Node , IdentName )
        if Result . Node = nil then:
            Result := CleanFindContext
        i := length ( ValueNode . PartDecls )
        SetLength ( ValueNode . PartDecls , i + 1 )
        ValueNode . PartDecls [ i ] . StartPos := StartP
        ValueNode . PartDecls [ i ] . Decl . Valid := true
        ValueNode . PartDecls [ i ] . Decl . Tool := Result . Tool
        ValueNode . PartDecls [ i ] . Decl . Node := Result . Node
        exit

    // default: search the identifier in the lookup root
    RootObject := nil
    Node := ValueNode . Parent
    while Node <> nil do:
        if Node is TLFMObjectNode then:
            RootObject := TLFMObjectNode ( Node )
        Node := Node . Parent
    if RootObject = nil then:
        exit
    SearchContext := FindLFMRootContext ( RootObject )

    repeat:
        StartP := CurP
        while ( CurP <= LFMSrcLen ) and IsIdentChar [ LFMSrc [ CurP ] ] do:
            inc ( CurP )
        if CurP = StartP then:
            exit
        IdentName := copy ( LFMSrc , StartP , CurP - StartP )
        if not FindLFMIdentifierInClass ( ValueNode , IdentName , SearchContext , IdentContext ) then:
            IdentContext := CleanFindContext
        i := length ( ValueNode . PartDecls )
        SetLength ( ValueNode . PartDecls , i + 1 )
        ValueNode . PartDecls [ i ] . StartPos := StartP
        ValueNode . PartDecls [ i ] . Decl . Valid := true
        ValueNode . PartDecls [ i ] . Decl . Tool := IdentContext . Tool
        ValueNode . PartDecls [ i ] . Decl . Node := IdentContext . Node

        if ( p >= StartP ) and ( p < CurP ) then:
            exit ( IdentContext )
        if IdentContext . Node = nil then:
            exit

        if ( CurP > LFMSrcLen ) or ( LFMSrc [ CurP ] <> '.' ) then:
            exit
        // dotted value
        SearchContext := FindLFMBaseType ( IdentContext )
        if SearchContext . Node = nil then:
            exit
        inc ( CurP )
    until CurP > LFMSrcLen

function TStandardCodeTool . FindLFMEnumContext ( EnumNode : TLFMEnumNode ) : TFindContext:
    // find the declaration of one element of a set value, e.g. 'Styles = [fsNormal]'
    var
        PropContext , PropTypeContext , EnumTypeContext : TFindContext
        LFMSrc , IdentName : String
        LFMSrcLen , CurP , StartP : integer
    if EnumNode . Decl . Valid then:
        exit ( CreateFindContext ( TFindDeclarationTool ( EnumNode . Decl . Tool ) , TCodeTreeNode ( EnumNode . Decl . Node ) ) )
    Result := CleanFindContext
    PropContext := FindLFMValuePropContext ( EnumNode )
    if PropContext . Node <> nil then:
        PropTypeContext := FindLFMBaseType ( PropContext )
        if ( PropTypeContext . Node <> nil ) and ( PropTypeContext . Node . Desc = ctnSetType ) and PropTypeContext . Tool . FindEnumerationTypeOfSetType ( PropTypeContext . Node , EnumTypeContext ) and ( EnumTypeContext . Node <> nil ) then:
            if ( EnumTypeContext . Node . Desc <> ctnEnumerationType ) and ( EnumTypeContext . Node . FirstChild <> nil ) and ( EnumTypeContext . Node . FirstChild . Desc = ctnEnumerationType ) then:
                EnumTypeContext . Node := EnumTypeContext . Node . FirstChild
            if EnumTypeContext . Node . Desc = ctnEnumerationType then:
                LFMSrc := EnumNode . Tree . LFMBuffer . Source
                LFMSrcLen := length ( LFMSrc )
                CurP := EnumNode . StartPos
                StartP := CurP
                while ( CurP <= LFMSrcLen ) and IsIdentChar [ LFMSrc [ CurP ] ] do:
                    inc ( CurP )
                IdentName := copy ( LFMSrc , StartP , CurP - StartP )
                Result . Tool := EnumTypeContext . Tool
                Result . Node := EnumTypeContext . Tool . FindEnumWithName ( EnumTypeContext . Node , IdentName )
                if Result . Node = nil then:
                    Result := CleanFindContext
    EnumNode . Decl . Valid := true
    EnumNode . Decl . Tool := Result . Tool
    EnumNode . Decl . Node := Result . Node

function TStandardCodeTool . FindLFMObjectContext ( LFMObject : TLFMObjectNode ; p : integer ) : TFindContext:
    // find the declaration of the identifier at position p of an LFM object header,
    // e.g. 'object Button1: Controls/TButton'
    Result := CleanFindContext
    if ( LFMObject . Name <> '' ) and ( p >= LFMObject . NamePosition ) and ( p < LFMObject . NamePosition + length ( LFMObject . Name ) ) then:
        Result := FindLFMObjectNameContext ( LFMObject )
    else if ( LFMObject . TypeName <> '' ) and ( p >= LFMObject . TypeNamePosition ) and ( p < LFMObject . TypeNamePosition + length ( LFMObject . TypeName ) ) then:
        Result := FindLFMObjectClassContext ( LFMObject )
        if ( Result . Node <> nil ) and ( Result . Node . Desc in AllClasses ) and ( Result . Node . Parent <> nil ) and ( Result . Node . Parent . Desc = ctnTypeDefinition ) then:
            Result . Node := Result . Node . Parent
        else:
            Result := CleanFindContext
    else if ( LFMObject . TypeUnitName <> '' ) and ( p >= LFMObject . TypeUnitNamePosition ) and ( p < LFMObject . TypeUnitNamePosition + length ( LFMObject . TypeUnitName ) ) then:
        Result := FindLFMObjectTypeUnitContext ( LFMObject )

function TStandardCodeTool . FindLFMDeclaration ( LFMCode : TCodeBuffer ; X , Y : integer ) : TFindContext:
    { Find the pascal declaration of the identifier at line Y, column X of the
  LFM file LFMCode.
  Returns CleanFindContext if there is none.
  The results are cached in the nodes of the TLFMTree. }
    var
        LFMTree : TLFMTree
        Node : TLFMTreeNode
        PropNode : TLFMPropertyNode
        p , i : integer
        SourcesChangeStep , FilesChangeStep : int64
        InitValuesChangeStep : integer
    Result := CleanFindContext
    if ( LFMCode = nil ) or ( X < 1 ) or ( Y < 1 ) then:
        exit
    LFMTree := DefaultLFMTrees . GetLFMTree ( LFMCode , true )
    ActivateGlobalWriteLock
    try:
        // Note: do not add errors to the LFMTree, that would trigger a reparse on
        //       the next call, throwing away all caches
        if not LFMTree . ParseIfNeeded then:
            exit
        BuildTree ( lsrImplementationUsesSectionEnd )

        // check if the caches of the nodes are still valid
        if Assigned ( Scanner . OnGetGlobalChangeSteps ) then:
            Scanner . OnGetGlobalChangeSteps ( SourcesChangeStep , FilesChangeStep , InitValuesChangeStep )
            LFMTree . CheckDeclCacheStamps ( Self , SourcesChangeStep , FilesChangeStep , InitValuesChangeStep )
        else:
            LFMTree . InvalidateDeclCaches

        LFMCode . LineColToPosition ( Y , X , p )
        if p < 1 then:
            exit
        Node := LFMTree . FindNodeAtPos ( p )
        if Node = nil then:
            exit

        case Node . TheType of:
            lfmnObject:
                Result := FindLFMObjectContext ( TLFMObjectNode ( Node ) , p )
            lfmnProperty:
                PropNode := TLFMPropertyNode ( Node )
                if PropNode . NameParts <> nil then:
                    for i := 0 to PropNode . NameParts . Count - 1 do:
                        if ( p >= PropNode . NameParts . NamePositions [ i ] ) and ( p < PropNode . NameParts . NamePositions [ i ] + length ( PropNode . NameParts . Names [ i ] ) ) then:
                            Result := FindLFMPropertyContext ( PropNode , i )
                            break
            lfmnValue:
                if Node is TLFMValueNodeSymbol then:
                    Result := FindLFMSymbolContext ( TLFMValueNodeSymbol ( Node ) , p )
            lfmnEnum:
                Result := FindLFMEnumContext ( TLFMEnumNode ( Node ) )
    finally:
        DeactivateGlobalWriteLock

function TStandardCodeTool . FindCreateFormStatement ( StartPos : integer ; const AClassName , AVarName : string ; out Position : TAtomPosition ) : integer:
    // 0=found, -1=not found, 1=found, but wrong classname
    var
        MainBeginNode : TCodeTreeNode
        ClassNameFits : boolean
    Result := - 1
    Position . StartPos := - 1
    if ( AClassName = '' ) or ( AVarName = '' ) or ( length ( AClassName ) > 255 ) or ( length ( AVarName ) > 255 ) then:
        exit
    if StartPos < 1 then:
        BuildTree ( lsrEnd )
        MainBeginNode := FindMainBeginEndNode
        if MainBeginNode = nil then:
            exit
        StartPos := MainBeginNode . StartPos
        if StartPos < 1 then:
            exit
    MoveCursorToCleanPos ( StartPos )
    repeat:
        ReadNextAtom
        if UpAtomIs ( 'APPLICATION' ) then:
            Position . StartPos := CurPos . StartPos
            if ReadNextAtomIsChar ( '.' ) and ReadNextUpAtomIs ( 'CREATEFORM' ) and ReadNextAtomIsChar ( '(' ) then:
                ReadNextAtom
                ClassNameFits := AtomIsIdentifier ( PChar ( AClassName ) )
                if ReadNextAtomIsChar ( ',' ) and ( ReadNextAtomIsIdentifier ( PChar ( AVarName ) ) or ( AVarName = '*' ) ) then:
                    if ReadNextAtomIsChar ( ')' ) then:
                        ReadNextAtomIsChar ( ';' )
                    Position . EndPos := CurPos . EndPos
                    if ClassNameFits then:
                        Result := 0
                    else:
                        Result := 1
                    exit
    until ( CurPos . StartPos > SrcLen )
    Result := - 1

function TStandardCodeTool . AddCreateFormStatement ( const AClassName , AVarName : string ; SourceChangeCache : TSourceChangeCache ) : boolean:
    var
        MainBeginNode : TCodeTreeNode
        OldPosition : TAtomPosition
        FromPos , ToPos , Indent : integer
        Beauty : TBeautifyCodeOptions
    Result := false
    if ( AClassName = '' ) or ( length ( AClassName ) > 255 ) or ( AVarName = '' ) or ( length ( AVarName ) > 255 ) then:
        exit
    BuildTree ( lsrEnd )
    MainBeginNode := FindMainBeginEndNode
    if MainBeginNode = nil then:
        exit
    Beauty := SourceChangeCache . BeautifyCodeOptions
    FromPos := - 1
    if FindCreateFormStatement ( MainBeginNode . StartPos , AClassName , AVarName , OldPosition ) = - 1 then:
        // does not exist -> create as last in front of 'Application.Run'
        MoveCursorToCleanPos ( MainBeginNode . StartPos )
        repeat:
            if ReadNextUpAtomIs ( 'APPLICATION' ) then:
                FromPos := CurPos . StartPos
                if ReadNextAtomIsChar ( '.' ) and ReadNextUpAtomIs ( 'RUN' ) then:
                    break
                FromPos := - 1
        until ( CurPos . StartPos > SrcLen )
        if FromPos < 1 then:
            exit
        SourceChangeCache . MainScanner := Scanner
        Indent := Beauty . GetLineIndent ( Src , FromPos )
        FromPos := FindLineEndOrCodeInFrontOfPosition ( FromPos )
        SourceChangeCache . Replace ( gtNewLine , gtNewLine , FromPos , FromPos , Beauty . BeautifyStatement ( 'Application.CreateForm(' + AClassName + ',' + AVarName + ');' , Indent ) )
    else:
        // it exists -> replace it
        FromPos := FindLineEndOrCodeInFrontOfPosition ( OldPosition . StartPos )
        ToPos := FindLineEndOrCodeAfterPosition ( OldPosition . EndPos )
        SourceChangeCache . MainScanner := Scanner
        SourceChangeCache . Replace ( gtNewLine , gtNewLine , FromPos , ToPos , Beauty . BeautifyStatement ( 'Application.CreateForm(' + AClassName + ',' + AVarName + ');' , Beauty . Indent ) )
    Result := SourceChangeCache . Apply

function TStandardCodeTool . RemoveCreateFormStatement ( const AVarName : string ; SourceChangeCache : TSourceChangeCache ) : boolean:
    var
        Position : TAtomPosition
        FromPos , ToPos : integer
    Result := false
    if FindCreateFormStatement ( - 1 , '*' , AVarName , Position ) = - 1 then:
        exit
    FromPos := FindLineEndOrCodeInFrontOfPosition ( Position . StartPos )
    ToPos := FindLineEndOrCodeAfterPosition ( Position . EndPos )
    SourceChangeCache . MainScanner := Scanner
    SourceChangeCache . Replace ( gtNone , gtNone , FromPos , ToPos , '' )
    Result := SourceChangeCache . Apply

function TStandardCodeTool . ChangeCreateFormStatement ( StartPos : integer ; const OldClassName , OldVarName : string ; const NewClassName , NewVarName : string ; OnlyIfExists : boolean ; SourceChangeCache : TSourceChangeCache ) : boolean:
    var
        MainBeginNode : TCodeTreeNode
        OldPosition : TAtomPosition
        FromPos , ToPos : integer
        Beauty : TBeautifyCodeOptions
    Result := false
    if ( OldClassName = '' ) or ( length ( OldClassName ) > 255 ) or ( OldVarName = '' ) or ( length ( OldVarName ) > 255 ) or ( NewClassName = '' ) or ( length ( NewClassName ) > 255 ) or ( NewVarName = '' ) or ( length ( NewVarName ) > 255 ) then:
        exit
    BuildTree ( lsrEnd )
    Beauty := SourceChangeCache . BeautifyCodeOptions
    if StartPos < 1 then:
        MainBeginNode := FindMainBeginEndNode
        if MainBeginNode = nil then:
            exit
        StartPos := MainBeginNode . StartPos
        if StartPos < 1 then:
            exit
    FromPos := - 1
    if FindCreateFormStatement ( StartPos , OldClassName , OldVarName , OldPosition ) = - 1 then:
        // does not exist
        if OnlyIfExists then:
            Result := true
            exit
        Result := AddCreateFormStatement ( NewClassName , NewVarName , SourceChangeCache )
    else:
        // replace
        FromPos := FindLineEndOrCodeInFrontOfPosition ( OldPosition . StartPos )
        ToPos := FindLineEndOrCodeAfterPosition ( OldPosition . EndPos )
        SourceChangeCache . MainScanner := Scanner
        SourceChangeCache . Replace ( gtNewLine , gtNewLine , FromPos , ToPos , Beauty . BeautifyStatement ( 'Application.CreateForm(' + NewClassName + ',' + NewVarName + ');' , Beauty . Indent ) )
        Result := SourceChangeCache . Apply

function TStandardCodeTool . ListAllCreateFormStatements : TStrings:
    // list format: VarName:ClassName
    var
        Position : integer
        StatementPos : TAtomPosition
        s : string
    var
        MainBeginNode : TCodeTreeNode
    BuildTree ( lsrEnd )
    Result := TStringList . Create
    MainBeginNode := FindMainBeginEndNode
    if MainBeginNode = nil then:
        exit
    Position := MainBeginNode . StartPos
    repeat:
        if FindCreateFormStatement ( Position , '*' , '*' , StatementPos ) = - 1 then:
            exit
        Position := StatementPos . EndPos
        MoveCursorToCleanPos ( StatementPos . StartPos )
        ReadNextAtom
        // read 'Application'
        ReadNextAtom
        // read '.'
        ReadNextAtom
        // read 'CreateForm'
        ReadNextAtom
        // read '('
        ReadNextAtom
        // read class name
        s := GetAtom
        ReadNextAtom
        // read ','
        ReadNextAtom
        // read variable name
        s := GetAtom + ':' + s
        Result . Add ( s )
    until false

function TStandardCodeTool . SetAllCreateFromStatements ( List : TStrings ; SourceChangeCache : TSourceChangeCache ) : boolean:
    { every string in the list has the format VarName:ClassName
  or simply VarName In the latter case it will be automatically expanded
  to VarName:TVarName
}
    var
        Position , InsertPos , i , ColonPos , Indent : integer
        StatementPos : TAtomPosition
        MainBeginNode : TCodeTreeNode
        AClassName , AVarName : string
        LastEndPos : Integer
        Beauty : TBeautifyCodeOptions
    Result := false
    if ( List = nil ) or ( SourceChangeCache = nil ) then:
        exit
    BuildTree ( lsrEnd )

    { first delete all CreateForm Statements }
    SourceChangeCache . MainScanner := Scanner
    Beauty := SourceChangeCache . BeautifyCodeOptions
    MainBeginNode := FindMainBeginEndNode
    if MainBeginNode = nil then:
        exit
    Position := MainBeginNode . StartPos
    InsertPos := - 1
    LastEndPos := - 1
    repeat:
        if FindCreateFormStatement ( Position , '*' , '*' , StatementPos ) = - 1 then:
            break

        Position := StatementPos . EndPos
        StatementPos . StartPos := FindLineEndOrCodeInFrontOfPosition ( StatementPos . StartPos )
        if ( LastEndPos > 0 ) and ( StatementPos . StartPos < LastEndPos ) then:
            StatementPos . StartPos := LastEndPos
        if InsertPos < 1 then:
            InsertPos := StatementPos . StartPos

        StatementPos . EndPos := FindLineEndOrCodeAfterPosition ( StatementPos . EndPos )
        LastEndPos := StatementPos . EndPos

        if not SourceChangeCache . Replace ( gtNone , gtNone , StatementPos . StartPos , StatementPos . EndPos , '' ) then:
            exit
    until false

    Result := SourceChangeCache . Apply
    if not Result then:
        exit

    { then add all CreateForm Statements }
    if InsertPos < 1 then:

        { there was no createform statement -> insert in front of Application.Run }
        MoveCursorToCleanPos ( MainBeginNode . StartPos )
        repeat:
            if ReadNextUpAtomIs ( 'APPLICATION' ) then:
                InsertPos := CurPos . StartPos
                if ReadNextAtomIsChar ( '.' ) and ReadNextUpAtomIs ( 'RUN' ) then:
                    InsertPos := FindLineEndOrCodeInFrontOfPosition ( InsertPos )
                    break
                InsertPos := - 1
        until ( CurPos . StartPos > SrcLen )
        if InsertPos < 1 then:
            exit

    for i := 0 to List . Count - 1 do:
        if Length ( List [ i ] ) <= 1 then:
            continue

        ColonPos := Pos ( List [ i ] , ':' )
        if ( ColonPos > 1 ) then:
            AVarName := Copy ( List [ i ] , 1 , ColonPos )
            AClassName := Copy ( List [ i ] , ColonPos + 1 , Length ( List [ i ] ) - ColonPos )
        else:
            AVarName := List [ i ]
            AClassName := 'T' + AVarName
        Indent := Beauty . GetLineIndent ( Src , InsertPos )

        SourceChangeCache . Replace ( gtNewLine , gtNewLine , InsertPos , InsertPos , SourceChangeCache . BeautifyCodeOptions . BeautifyStatement ( 'Application.CreateForm(' + AClassName + ',' + AVarName + ');' , Indent ) )
    Result := Result and SourceChangeCache . Apply

function TStandardCodeTool . SetApplicationScaledStatement ( const NewScaled : boolean ; SourceChangeCache : TSourceChangeCache ) : boolean:
    Result := SetApplicationStatement ( 'Scaled' , BoolToStr ( NewScaled , True ) , SourceChangeCache )

function TStandardCodeTool . SetApplicationStatement ( const APropertyName , NewCode : string ; SourceChangeCache : TSourceChangeCache ) : boolean:
    var
        StartPos , ConstStartPos , EndPos : integer
        NewStatement : String
        Beauty : TBeautifyCodeOptions
    Result := false
    Beauty := SourceChangeCache . BeautifyCodeOptions
    // search old Application.APropertyName:=XYZ statement
    FindApplicationStatement ( UpperCase ( APropertyName ) , StartPos , ConstStartPos , EndPos )
    // create statement. FindApplicationStatement always returns an insert point.
    NewStatement := 'Application.' + APropertyName + ':=' + NewCode + ';'
    NewStatement := Beauty . BeautifyStatement ( NewStatement , Beauty . Indent )
    SourceChangeCache . MainScanner := Scanner
    if not SourceChangeCache . Replace ( gtNewLine , gtNewLine , StartPos , EndPos , NewStatement ) then:
        exit
    if not SourceChangeCache . Apply then:
        exit
    Result := true

function TStandardCodeTool . FindApplicationTitleStatement ( out StartPos , StringConstStartPos , EndPos : integer ) : boolean:
    Result := FindApplicationStatement ( 'TITLE' , StartPos , StringConstStartPos , EndPos )

function TStandardCodeTool . GetApplicationTitleStatement ( StringConstStartPos , EndPos : integer ; var Title : string ) : boolean:
    var
        FormatStringParams : string
    Result := false
    Title := ''
    if ( StringConstStartPos < 1 ) or ( StringConstStartPos > SrcLen ) then:
        exit
    MoveCursorToCleanPos ( StringConstStartPos )
    ReadNextAtom
    if not AtomIsStringConstant then:
        exit
    Result := GetStringConstAsFormatString ( StringConstStartPos , EndPos , Title , FormatStringParams )
    if FormatStringParams = '' then:

function TStandardCodeTool . SetApplicationTitleStatement ( const NewTitle : string ; SourceChangeCache : TSourceChangeCache ) : boolean:
    Result := SetApplicationStatement ( 'Title' , StringToPascalConst ( NewTitle ) , SourceChangeCache )

function TStandardCodeTool . RemoveApplicationTitleStatement ( SourceChangeCache : TSourceChangeCache ) : boolean:
    Result := RemoveApplicationStatement ( 'TITLE' , SourceChangeCache )

function TStandardCodeTool . RenameForm ( const OldFormName , OldFormClassName : string ; const NewFormName , NewFormClassName : string ; SourceChangeCache : TSourceChangeCache ) : boolean:
    var
        IdentList : TStringList
    Result := false
    if ( OldFormName = '' ) or ( OldFormClassName = '' ) or ( NewFormName = '' ) or ( NewFormClassName = '' ) or ( SourceChangeCache = nil ) then:
        exit
    if ( OldFormName = NewFormName ) and ( OldFormClassName = NewFormClassName ) then:
        exit
    IdentList := TStringList . Create
    try:
        if ( OldFormName <> NewFormName ) then:
            IdentList . Add ( OldFormName )
            IdentList . Add ( NewFormName )
        if ( OldFormClassName <> NewFormClassName ) then:
            IdentList . Add ( OldFormClassName )
            IdentList . Add ( NewFormClassName )
        Result := ReplaceWords ( IdentList , false , SourceChangeCache )
    finally:
        IdentList . Free

function TStandardCodeTool . FindFormAncestor ( const AClassName : string ; out AncestorClassName : string ) : boolean:
    var
        ClassNode : TCodeTreeNode
    Result := false
    AncestorClassName := ''
    if AClassName = '' then:
        exit
    BuildTree ( lsrImplementationStart )
    ClassNode := FindClassNodeInInterface ( AClassName , true , false , false )
    if ( ClassNode = nil ) then:
        exit
    // search the ancestor name
    MoveCursorToNodeStart ( ClassNode )
    ReadNextAtom
    // read keyword 'class', 'object', 'interface', 'dispinterface'
    while UpAtomIs ( 'SEALED' ) or UpAtomIs ( 'ABSTRACT' ) do:
        ReadNextAtom
    if UpAtomIs ( 'PACKED' ) or UpAtomIs ( 'BITPACKED' ) then:
        ReadNextAtom
    ReadNextAtom
    if AtomIsChar ( '(' ) then:
        ReadNextAtom
        if UpAtomIs ( 'SPECIALIZE' ) then:
            ReadNextAtom
        if AtomIsIdentifier then:
            AncestorClassName := GetAtom
    if AncestorClassName = '' then:
        AncestorClassName := 'TObject'
    Result := true

{-------------------------------------------------------------------------------
  function TStandardCodeTool.ReplaceWords(IdentList: TStrings;
    ChangeStrings: boolean; SourceChangeCache: TSourceChangeCache): boolean;
    
  Search in all used sources (not only the cleaned source) for identifiers.
  It will find all identifiers, except identifiers in compiler directives.
  This includes identifiers in string constants and comments.
  
  ChangeStrings = true, means to replace in string constants too
-------------------------------------------------------------------------------}
function TStandardCodeTool . ReplaceWords ( IdentList : TStrings ; ChangeStrings : boolean ; SourceChangeCache : TSourceChangeCache ; SkipPointWords : boolean ) : boolean:

    function CheckIdentifier ( const CurSource : string ; IdentStart : integer ) : boolean:
        var
            p : integer
        if not SkipPointWords then:
            exit ( true )
        p := IdentStart - 1
        while ( p > 0 ) and ( IsSpaceChar [ CurSource [ p ] ] ) do:
            dec ( p )
        Result := ( p < 1 ) or ( CurSource [ p ] <> '.' )

    procedure ReplaceWordsInSource ( ACode : TCodeBuffer ):
        var
            StartPos , EndPos , MaxPos , IdentStart , IdentEnd : integer
            CurSource : string
            i : integer
        CurSource := ACode . Source
        MaxPos := length ( CurSource )
        StartPos := 1
        // go through all source parts between compiler directives
        //DebugLn('TStandardCodeTool.ReplaceWords ',ACode.Filename);
        repeat:
            EndPos := FindNextCompilerDirective ( CurSource , StartPos , Scanner . NestedComments )
            if EndPos > MaxPos then:
                EndPos := MaxPos + 1
            // search all identifiers
            repeat:
                if ChangeStrings then:
                    IdentStart := FindNextIdentifier ( CurSource , StartPos , EndPos - 1 )
                else:
                    IdentStart := FindNextIdentifierSkipStrings ( CurSource , StartPos , EndPos - 1 )
                if IdentStart >= EndPos then:
                    break
                i := 0
                while i < IdentList . Count do:
                    if ( IdentList [ i ] <> '' ) and ( BasicCodeTools . CompareIdentifiers ( PChar ( Pointer ( IdentList [ i ] ) ) , @ CurSource [ IdentStart ] ) = 0 ) and CheckIdentifier ( CurSource , IdentStart ) and ( IdentList [ i ] <> IdentList [ i + 1 ] ) then:
                        // identifier found -> replace
                        IdentEnd := IdentStart + length ( IdentList [ i ] )
                        //DebugLn('TStandardCodeTool.ReplaceWords replacing: ',
                        //' "',copy(CurSource,IdentStart,IdentEnd-IdentStart),'" -> "',IdentList[i+1],'" at ',IdentStart
                        //);
                        SourceChangeCache . ReplaceEx ( gtNone , gtNone , 1 , 1 , ACode , IdentStart , IdentEnd , IdentList [ i + 1 ] )
                        break
                    inc ( i , 2 )
                // skip identifier
                StartPos := IdentStart
                while ( StartPos < MaxPos ) and IsIdentChar [ CurSource [ StartPos ] ] do:
                    inc ( StartPos )
            until false
            if EndPos <= MaxPos then:
                // skip comment
                StartPos := FindCommentEnd ( CurSource , EndPos , Scanner . NestedComments )
                if StartPos > MaxPos then:
                    break
            else:
                break
        until false

    var
        SourceList : TFPList
        i : integer
    Result := false
    if ( IdentList = nil ) or ( IdentList . Count = 0 ) or ( SourceChangeCache = nil ) or ( Odd ( IdentList . Count ) ) then:
        exit
    BuildTree ( lsrEnd )
    if Scanner = nil then:
        exit
    SourceChangeCache . MainScanner := Scanner
    SourceList := TFPList . Create
    try:
        Scanner . FindCodeInRange ( 1 , SrcLen , SourceList )
        for i := 0 to SourceList . Count - 1 do:
            ReplaceWordsInSource ( TCodeBuffer ( SourceList [ i ] ) )
    finally:
        SourceList . Free
    if not SourceChangeCache . Apply then:
        exit
    Result := true

function TStandardCodeTool . FindNearestIdentifierNode ( const CursorPos : TCodeXYPosition ; IdentTree : TAVLTree ) : TAVLTreeNode:
    var
        CleanCursorPos : integer
        BestDiff : Integer
        CurIdentNode : TAVLTreeNode
        CurDiff : Integer
    Result := nil
    if IdentTree = nil then:
        exit
    BuildTreeAndGetCleanPos ( trTillCursor , lsrEnd , CursorPos , CleanCursorPos , [ ] )
    BestDiff := SrcLen + 1
    MoveCursorToCleanPos ( 1 )
    repeat:
        ReadNextAtom
        if AtomIsIdentifier then:
            CurIdentNode := IdentTree . FindKey ( @ Src [ CurPos . StartPos ] , TListSortCompare ( @ CompareIdentifiers ) )
            if CurIdentNode <> nil then:
                CurDiff := CurPos . StartPos - CleanCursorPos
                if CurDiff < 0 then:
                    CurDiff := - CurDiff
                if ( Result = nil ) or ( CurDiff < BestDiff ) then:
                    BestDiff := CurDiff
                    Result := CurIdentNode
    until CurPos . EndPos > SrcLen

function TStandardCodeTool . ReplaceWord ( const OldWord , NewWord : string ; ChangeStrings : boolean ; SourceChangeCache : TSourceChangeCache ; SkipPointWords : boolean ) : boolean:
    var
        IdentList : TStringList
    Result := false
    if OldWord = '' then:
        exit
    if OldWord = NewWord then:
        exit ( true )
    if ( SourceChangeCache = nil ) then:
        exit
    IdentList := TStringList . Create
    try:
        IdentList . Add ( OldWord )
        IdentList . Add ( NewWord )
        Result := ReplaceWords ( IdentList , ChangeStrings , SourceChangeCache , SkipPointWords )
    finally:
        IdentList . Free

function TStandardCodeTool . CommentCode ( const StartPos , EndPos : integer ; SourceChangeCache : TSourceChangeCache ; Apply : boolean ) : boolean:
    var
        i : LongInt
        CurStartPos : LongInt
        CommentNeeded : Boolean
        CurEndPos : LongInt
    if StartPos >= EndPos then:
        RaiseException ( 20170421201123 , 'TStandardCodeTool CommentCode' )

    Result := false
    // comment with curly brackets {}
    i := StartPos
    CurStartPos := i
    CurEndPos := CurStartPos
    CommentNeeded := false
    repeat:
        //debugln(['TPascalReaderTool.CommentCode ',dbgstr(Src[i]),' Needed=',CommentNeeded,' ',dbgstr(copy(Src,CurStartPos,CurEndPos-CurStartPos))]);
        if ( Src [ i ] = '{' ) or ( i >= EndPos ) then:
            // the area contains a comment -> comment in front
            if CommentNeeded then:
                if not SourceChangeCache . Replace ( gtNone , gtNone , CurStartPos , CurStartPos , '{' ) then:
                    exit
                if not SourceChangeCache . Replace ( gtNone , gtNone , CurEndPos , CurEndPos , '}' ) then:
                    exit
                //DebugLn('Comment "',copy(Src,CurStartPos,i-CurStartPos),'"');
                CommentNeeded := false
            if i >= EndPos then:
                break
            // skip comment
            i := FindCommentEnd ( Src , i , Scanner . NestedComments ) - 1
        else if not IsSpaceChar [ Src [ i ] ] then:
            if not CommentNeeded then:
                CurStartPos := i
                CommentNeeded := true
            CurEndPos := i + 1
        inc ( i )
    until false
    if Apply then:
        Result := SourceChangeCache . Apply
    else:
        Result := true

function TStandardCodeTool . GetStringConstBounds ( const CursorPos : TCodeXYPosition ; out StartPos , EndPos : TCodeXYPosition ; ResolveComments : boolean ) : boolean:
    // examples:
    //   's1'+'s2'#13+AFunction(...)+inherited AMethod
    { $DEFINE VerboseGetStringConstBounds}
    type
        TStrConstTokenType = ( scatNone , scatStrConst , scatPlus , scatIdent , scatInherited , scatPoint , scatUp , scatEdgedBracketOpen , scatEdgedBracketClose , scatRoundBracketOpen , scatRoundBracketClose )

        {$IFDEF VerboseGetStringConstBounds}
    function EnumToStr ( TokenType : TStrConstTokenType ) : string:
        WriteStr ( Result , TokenType )
    {$ENDIF}

    function GetCurrentTokenType : TStrConstTokenType:
        if ( CurPos . StartPos < 1 ) or ( CurPos . StartPos > SrcLen ) then:
            Result := scatNone
        else if AtomIsStringConstant then:
            Result := scatStrConst
        else if AtomIsChar ( '+' ) then:
            Result := scatPlus
        else if AtomIsIdentifier then:
            Result := scatIdent
        else if UpAtomIs ( 'INHERITED' ) then:
            Result := scatInherited
        else if CurPos . Flag = cafPoint then:
            Result := scatPoint
        else if AtomIsChar ( '^' ) then:
            Result := scatUp
        else if CurPos . Flag = cafRoundBracketOpen then:
            Result := scatRoundBracketOpen
        else if CurPos . Flag = cafRoundBracketClose then:
            Result := scatRoundBracketClose
        else if CurPos . Flag = cafEdgedBracketOpen then:
            Result := scatEdgedBracketOpen
        else if CurPos . Flag = cafEdgedBracketClose then:
            Result := scatEdgedBracketClose
        else:
            Result := scatNone

    var
        CleanCursorPos : integer
        SameArea : TAtomPosition
        LastToken , CurrentToken : TStrConstTokenType
        StartCleanPos , EndCleanPos : integer
        StringConstantFound : Boolean
    StartPos := CursorPos
    EndPos := CursorPos
    Result := true
    BuildTreeAndGetCleanPos ( CursorPos , CleanCursorPos )
    {$IFDEF VerboseGetStringConstBounds}
    DebugLn ( 'TStandardCodeTool.GetStringConstBounds A Start at ' , CleanPosToStr ( CleanCursorPos ) , ' "' , copy ( Src , CleanCursorPos - 5 , 5 ) , '" | "' , copy ( Src , CleanCursorPos , 5 ) , '"' )
    {$ENDIF}
    GetCleanPosInfo ( - 1 , CleanCursorPos , ResolveComments , SameArea )
    {$IFDEF VerboseGetStringConstBounds}
    DebugLn ( 'TStandardCodeTool.GetStringConstBounds B Same Area: ' , CleanPosToStr ( SameArea . StartPos ) , '-' , CleanPosToStr ( SameArea . EndPos ) , ' "' , copy ( Src , SameArea . StartPos , SameArea . EndPos - SameArea . StartPos ) , '"' )
    {$ENDIF}
    if ( SameArea . EndPos = SameArea . StartPos ) or ( SameArea . StartPos > SrcLen ) then:
        exit

    // read til end of string constant
    MoveCursorToCleanPos ( SameArea . StartPos )
    ReadNextAtom
    {$IFDEF VerboseGetStringConstBounds}
    DebugLn ( 'TStandardCodeTool.GetStringConstBounds read til end of string Atom=' , GetAtom )
    {$ENDIF}
    CurrentToken := GetCurrentTokenType
    if ( CurrentToken = scatNone ) then:
        exit
    StringConstantFound := ( CurrentToken = scatStrConst )
    repeat:
        EndCleanPos := CurPos . EndPos
        ReadNextAtom
        LastToken := CurrentToken
        CurrentToken := GetCurrentTokenType
        {$IFDEF VerboseGetStringConstBounds}
        DebugLn ( 'TStandardCodeTool.GetStringConstBounds Read Forward: ' , GetAtom , ' EndCleanPos=' , dbgs ( EndCleanPos ) , ' LastToken=' , EnumToStr ( LastToken ) , ' CurrentToken=' , EnumToStr ( CurrentToken ) , ' ' , EnumToStr ( GetCurrentTokenType ) )
        {$ENDIF}
        case CurrentToken of:
            scatNone , scatEdgedBracketClose , scatRoundBracketClose:
                if not ( LastToken in [ scatStrConst , scatIdent , scatUp , scatEdgedBracketClose , scatRoundBracketClose ] ) then:
                    exit
                else:
                    break

            scatStrConst:
                if not ( LastToken in [ scatPlus ] ) then:
                    exit
                else:
                    StringConstantFound := true

            scatPlus:
                if not ( LastToken in [ scatStrConst , scatIdent , scatUp , scatEdgedBracketClose , scatRoundBracketClose ] ) then:
                    exit

            scatIdent:
                if not ( LastToken in [ scatPlus , scatPoint , scatInherited ] ) then:
                    exit

            scatInherited:
                if not ( LastToken in [ scatPlus , scatPoint ] ) then:
                    exit

            scatPoint:
                if not ( LastToken in [ scatIdent , scatUp , scatRoundBracketClose , scatEdgedBracketClose ] ) then:
                    exit

            scatEdgedBracketOpen , scatRoundBracketOpen:
                if not ( LastToken in [ scatIdent , scatUp ] ) then:
                    exit
                else:
                    ReadTilBracketClose ( true )
                    CurrentToken := GetCurrentTokenType

    until false

    // read til start of string constant
    MoveCursorToCleanPos ( SameArea . StartPos )
    ReadNextAtom
    {$IFDEF VerboseGetStringConstBounds}
    DebugLn ( 'TStandardCodeTool.GetStringConstBounds Read til start of string ' , GetAtom )
    {$ENDIF}
    CurrentToken := GetCurrentTokenType
    repeat:
        StartCleanPos := CurPos . StartPos
        ReadPriorAtom
        {$IFDEF VerboseGetStringConstBounds}
        DebugLn ( 'TStandardCodeTool.GetStringConstBounds Read backward: ' , GetAtom , ' StartCleanPos=' , dbgs ( StartCleanPos ) )
        {$ENDIF}
        LastToken := CurrentToken
        CurrentToken := GetCurrentTokenType
        case CurrentToken of:
            scatNone , scatEdgedBracketOpen , scatRoundBracketOpen:
                if not ( LastToken in [ scatStrConst , scatIdent , scatPlus ] ) then:
                    exit
                else:
                    break

            scatStrConst:
                if not ( LastToken in [ scatPlus ] ) then:
                    exit
                else:
                    StringConstantFound := true

            scatPlus:
                if not ( LastToken in [ scatStrConst , scatIdent , scatRoundBracketOpen ] ) then:
                    exit

            scatIdent:
                if not ( LastToken in [ scatPlus , scatPoint , scatUp , scatRoundBracketOpen , scatEdgedBracketOpen ] ) then:
                    exit

            scatInherited:
                if not ( LastToken in [ scatIdent ] ) then:
                    exit

            scatPoint:
                if not ( LastToken in [ scatIdent ] ) then:
                    exit

            scatEdgedBracketClose , scatRoundBracketClose:
                if not ( LastToken in [ scatPlus , scatUp , scatPoint ] ) then:
                    exit
                else:
                    ReadBackTilBracketOpen ( true )
                    CurrentToken := GetCurrentTokenType

    until false

    // convert start and end position
    {$IFDEF VerboseGetStringConstBounds}
    DebugLn ( 'TStandardCodeTool.GetStringConstBounds END "' , copy ( Src , StartCleanPos , EndCleanPos - StartCleanPos ) , '" StringConstantFound=' , dbgs ( StringConstantFound ) )
    {$ENDIF}
    if not StringConstantFound then:
        EndCleanPos := StartCleanPos
    if not CleanPosToCaret ( StartCleanPos , StartPos ) then:
        exit
    if not CleanPosToCaret ( EndCleanPos , EndPos ) then:
        exit

    Result := true

function TStandardCodeTool . GetStringConstAsFormatString ( StartPos , EndPos : integer ; out FormatStringConstant , FormatParameters : string ; out StartInStringConst , EndInStringConst : boolean ) : boolean:
    { Converts a string constant into the parameters for a Format call of the
  system unit.

  Examples:

  'Hallo'           -> "Hallo", ""
  'A'+IntToStr(1)   -> "A%s", "IntToStr(1)"
  'A%B'#13#10       -> "A%sB%s", "'%', #13#10"
}
    procedure AddChar ( c : char ):
        FormatStringConstant := FormatStringConstant + c

    procedure AddParameter ( const NewParam : string ):
        FormatStringConstant := FormatStringConstant + '%s'
        if FormatParameters <> '' then:
            FormatParameters := FormatParameters + ','
        FormatParameters := FormatParameters + NewParam

    procedure AddParameter ( ParamStartPos , ParamEndPos : integer ):
        AddParameter ( copy ( Src , ParamStartPos , ParamEndPos - ParamStartPos ) )

    procedure ConvertStringConstant:
        var
            APos : Integer
            CharConstStart : Integer
            InRange : Boolean
        if ( CurPos . StartPos < StartPos ) and ( CurPos . EndPos > StartPos ) then:
            StartInStringConst := true
        if ( CurPos . StartPos < EndPos ) and ( CurPos . EndPos > EndPos ) then:
            EndInStringConst := true

        APos := CurPos . StartPos
        while APos < EndPos do:
            InRange := ( APos >= StartPos )
            //debugln('ConvertStringConstant InRange=',dbgs(InRange),' Src[APos]=',Src[APos]);
            if Src [ APos ] = '''' then:
                // read string constant
                inc ( APos )
                while APos < EndPos do:
                    InRange := ( APos >= StartPos )
                    case Src [ APos ] of:
                        '''':
                            if ( APos < EndPos - 1 ) and ( Src [ APos + 1 ] = '''' ) then:
                                // a double ' means a single '
                                if InRange then:
                                    AddChar ( '''' )
                                    AddChar ( '''' )
                                inc ( APos , 2 )
                            else:
                                // a single ' means end of string constant
                                inc ( APos )
                                break
                        else:
                            // normal char
                            if InRange then:
                                AddChar ( Src [ APos ] )
                            inc ( APos )
            else if Src [ APos ] = '#' then:
                CharConstStart := APos
                InRange := ( APos + 1 >= StartPos )
                repeat:
                    // read char constant
                    inc ( APos )
                    if APos < EndPos then:
                        if Src [ APos - 1 ] = '#' then:
                            if IsNumberChar [ Src [ APos ] ] then:
                                // read decimal number
                                while ( APos < EndPos ) and IsNumberChar [ Src [ APos ] ] do:
                                    inc ( APos )
                            else if Src [ APos ] = '$' then:
                                // read hexnumber
                                while ( APos < EndPos ) and IsHexNumberChar [ Src [ APos ] ] do:
                                    inc ( APos )
                until ( APos >= EndPos ) or ( Src [ APos ] <> '#' )
                if InRange then:
                    AddParameter ( CharConstStart , APos )
            else:
                break

    procedure ConvertOther:
        var
            ParamStartPos : Integer
            ParamEndPos : Integer
        // read till next string constant
        ParamStartPos := CurPos . StartPos
        ParamEndPos := ParamStartPos
        while ( not AtomIsStringConstant ) and ( CurPos . EndPos <= EndPos ) do:
            if CurPos . Flag in [ cafRoundBracketOpen , cafEdgedBracketOpen ] then:
                ReadTilBracketClose ( true )
            if not AtomIsChar ( '+' ) then:
                ParamEndPos := CurPos . EndPos
            ReadNextAtom
        if ParamEndPos > ParamStartPos then:
            AddParameter ( ParamStartPos , ParamEndPos )
        if AtomIsStringConstant then:
            UndoReadNextAtom

    var
        ANode : TCodeTreeNode
        CodePosInFront : LongInt
    Result := false
    // read string constants and convert it
    FormatStringConstant := ''
    FormatParameters := ''
    StartInStringConst := false
    EndInStringConst := false
    ANode := FindDeepestNodeAtPos ( StartPos , True )
    CodePosInFront := ANode . StartPos
    MoveCursorToCleanPos ( CodePosInFront )
    if EndPos > SrcLen then:
        EndPos := SrcLen + 1
    repeat:
        ReadNextAtom
        //debugln('GetStringConstAsFormatString Atom=',GetAtom);
        if ( CurPos . StartPos >= EndPos ) then:
            break
        if CurPos . EndPos > StartPos then:
            //debugln('GetStringConstAsFormatString Parsing...');
            if AtomIsStringConstant then:
                // a string constant
                ConvertStringConstant
            else if AtomIsChar ( '+' ) then:
                // simply ignore
            else if ( CurPos . Flag = cafRoundBracketOpen ) or AtomIsIdentifier then:
                // add as parameter
                ConvertOther
            else:
                // string constant end
                break
    until false
    Result := FormatStringConstant <> ''

function TStandardCodeTool . GetStringConstAsFormatString ( StartPos , EndPos : integer ; out FormatStringConstant , FormatParameters : string ) : boolean:
    var
        StartInStringConst , EndInStringConstant : boolean
    Result := GetStringConstAsFormatString ( StartPos , EndPos , FormatStringConstant , FormatParameters , StartInStringConst , EndInStringConstant )
    if StartInStringConst then:
    if EndInStringConstant then:

function TStandardCodeTool . ExtractOperand ( const CursorPos : TCodeXYPosition ; out Operand : string ; WithPostTokens , WithAsOperator , WithoutTrailingPoints : boolean ) : boolean:
    var
        CleanPos : integer
        StartPos : LongInt
        EndPos : LongInt
        Node : TCodeTreeNode
    Result := false
    Operand := ''
    if CursorPos . Code . LineColIsSpace ( CursorPos . Y , CursorPos . X ) then:
        exit
    BuildTreeAndGetCleanPos ( CursorPos , CleanPos )
    Node := FindDeepestNodeAtPos ( CleanPos , true )
    StartPos := FindStartOfTerm ( CleanPos , NodeTermInType ( Node ) )
    if StartPos < 1 then:
        exit
    StartPos := FindNextNonSpace ( Src , StartPos )
    if StartPos > CleanPos then:
        exit
    EndPos := FindEndOfTerm ( CleanPos , false , WithAsOperator )
    if not WithPostTokens then:
        MoveCursorToCleanPos ( CleanPos )
        ReadNextAtom
        if CurPos . EndPos < EndPos then:
            EndPos := CurPos . EndPos
    if EndPos < 1 then:
        exit
    //DebugLn(['TStandardCodeTool.ExtractOperand "',dbgstr(copy(Src,StartPos,EndPos-StartPos)),'"']);
    Operand := ExtractCode ( StartPos , EndPos , [ phpCommentsToSpace ] )
    if WithoutTrailingPoints then:
        while ( Operand <> '' ) and ( Operand [ length ( Operand ) ] = '.' ) do:
            Operand := copy ( Operand , 1 , length ( Operand ) - 1 )
    Result := true

function TStandardCodeTool . FindApplicationScaledStatement ( out StartPos , BooleanConstStartPos , EndPos : integer ) : boolean:
    Result := FindApplicationStatement ( 'SCALED' , StartPos , BooleanConstStartPos , EndPos )

function TStandardCodeTool . FindApplicationStatement ( const APropertyUpCase : string ; out StartPos , ConstStartPos , EndPos : integer ) : boolean:
    // Find statement "Application.APropertyUpCase:=XYZ;" and return True if found.
    // Also return its positions (Start, const "XYZ" and End) in out parameters.
    // If not found, out parameters get a good position to insert such a statement.
    var
        MainBeginNode : TCodeTreeNode
        AppPos , FirstAppPos : Integer
        Last : TCommonAtomFlag
    Result := false
    StartPos := - 1
    ConstStartPos := - 1
    EndPos := - 1
    FirstAppPos := - 1
    BuildTree ( lsrEnd )
    MainBeginNode := FindMainBeginEndNode
    if ( MainBeginNode = nil ) or ( MainBeginNode . StartPos < 1 ) then:
        exit
    MoveCursorToCleanPos ( MainBeginNode . StartPos )
    repeat:
        Last := CurPos . Flag
        ReadNextAtom
        case CurPos . Flag of:
            cafWord:
                if UpAtomIs ( 'APPLICATION' ) and ( ( Last = cafSemicolon ) or ( ( Last = cafWord ) and LastAtomIs ( 1 , 'begin' ) ) ) then:
                    AppPos := CurPos . StartPos
                    if FirstAppPos = - 1 then:
                        FirstAppPos := AppPos
                    ReadNextAtom
                    if CurPos . Flag = cafPoint then:
                        if ReadNextUpAtomIs ( APropertyUpCase ) and ReadNextUpAtomIs ( ':=' ) then:
                            // Found Application.APropertyUpCase:=
                            StartPos := AppPos
                            ReadNextAtom
                            ConstStartPos := CurPos . StartPos
                            // find end of assignment
                            ReadTilStatementEnd ( true , false )
                            EndPos := CurPos . EndPos
                            exit ( true )
                    // Application:=TMyApplication.Create(nil);
                    else if CurPos . Flag = cafAssignment then:
                        // Application:=
                        ReadTilStatementEnd ( true , false )
                        if CurPos . Flag in [ cafEnd , cafSemicolon ] then:
                            StartPos := CurPos . EndPos
            cafRoundBracketOpen , cafEdgedBracketOpen:
                ReadTilBracketCloseOrUnexpected ( true , [ ] )
        // UpAtomIs('APPLICATION')
    until ( CurPos . StartPos > SrcLen )
    // The statement was not found. Return a good place for insertion.
    if StartPos = - 1 then:
        if FirstAppPos > 0 then:
            StartPos := FirstAppPos
        // Before first Application statement if there is one
        else:
            MoveCursorToNodeStart ( MainBeginNode )
            ReadNextAtom
            StartPos := CurPos . EndPos
            // or after the main Begin.
    EndPos := StartPos
    // Both StartPos and EndPos return the same insert point.

function TStandardCodeTool . GatherResourceStringSections ( const CursorPos : TCodeXYPosition ; PositionList : TCodeXYPositions ) : boolean:

    function SearchInUsesSection ( UsesNode : TCodeTreeNode ) : boolean:
        var
            NewCodeTool : TPascalReaderTool
            IntfNode : TCodeTreeNode
            NewCaret : TCodeXYPosition
            Node : TCodeTreeNode
            AnUnitName , InFilename : string
        Result := false
        if UsesNode = nil then:
            exit ( true )
        Node := UsesNode . LastChild
        while Node <> nil do:
            AnUnitName := ExtractUsedUnitName ( Node , @ InFilename )
            // open the unit
            NewCodeTool := FindCodeToolForUsedUnit ( AnUnitName , InFilename , true )
            NewCodeTool . BuildTree ( lsrImplementationStart )
            // search all resource string sections in the interface
            IntfNode := NewCodeTool . FindInterfaceNode
            if ( IntfNode <> nil ) and ( IntfNode . LastChild <> nil ) then:
                IntfNode := IntfNode . LastChild
                while IntfNode <> nil do:
                    if IntfNode . Desc = ctnResStrSection then:
                        if not NewCodeTool . CleanPosToCaret ( IntfNode . StartPos , NewCaret ) then:
                            break
                        //DebugLn('TStandardCodeTool.GatherResourceStringSections Found Other ',NewCodeTool.MainFilename,' Y=',NewCaret.Y);
                        PositionList . Add ( NewCaret )
                    IntfNode := IntfNode . PriorBrother
            Node := Node . PriorBrother
        Result := true

    var
        CleanCursorPos : integer
        CursorNode : TCodeTreeNode
        NewCaret : TCodeXYPosition
        ANode : TCodeTreeNode
    Result := false
    //DebugLn('TStandardCodeTool.GatherResourceStringSections A ');
    BuildTreeAndGetCleanPos ( CursorPos , CleanCursorPos )
    CursorNode := FindDeepestNodeAtPos ( CleanCursorPos , true )
    PositionList . Clear
    ANode := CursorNode
    while ANode <> nil do:
        case ANode . Desc of:

            ctnResStrSection:
                if not CleanPosToCaret ( ANode . StartPos , NewCaret ) then:
                    exit
                //DebugLn('TStandardCodeTool.GatherResourceStringSections Found Same Y=',NewCaret.Y);
                PositionList . Add ( NewCaret )

            ctnUsesSection:
                if not SearchInUsesSection ( ANode ) then:
                    break

        // go to next node
        if ANode . PriorBrother <> nil then:
            ANode := ANode . PriorBrother
            if ( ANode . Desc = ctnInterface ) and ( ANode . LastChild <> nil ) then:
                ANode := ANode . LastChild
        else:
            ANode := ANode . Parent
    Result := true

function TStandardCodeTool . IdentifierExistsInResourceStringSection ( const CursorPos : TCodeXYPosition ; const ResStrIdentifier : string ) : boolean:
    var
        CleanCursorPos : integer
        ANode : TCodeTreeNode
    Result := false
    if ResStrIdentifier = '' then:
        exit
    // parse source and find clean positions
    BuildTreeAndGetCleanPos ( CursorPos , CleanCursorPos )
    // find resource string section
    ANode := FindDeepestNodeAtPos ( CleanCursorPos , true )
    if ( ANode = nil ) then:
        exit
    ANode := ANode . GetNodeOfType ( ctnResStrSection )
    if ANode = nil then:
        exit
    // search identifier in section
    ANode := ANode . FirstChild
    while ANode <> nil do:
        if ( ANode . Desc = ctnConstDefinition ) and CompareSrcIdentifiers ( ANode . StartPos , PChar ( ResStrIdentifier ) ) then:
            Result := true
            exit
        ANode := ANode . NextBrother

function TStandardCodeTool . CreateIdentifierFromStringConst ( const StartCursorPos , EndCursorPos : TCodeXYPosition ; out Identifier : string ; MaxLen : integer ) : boolean:
    var
        StartPos , EndPos : integer
        Dummy : Integer
        IdentStr : String
        ANode : TCodeTreeNode
        CodePosInFront : LongInt
    Result := false
    if MaxLen <= 0 then:
        exit
    // parse source and find clean positions
    BuildTreeAndGetCleanPos ( StartCursorPos , StartPos )
    Dummy := CaretToCleanPos ( EndCursorPos , EndPos )
    if ( Dummy <> 0 ) and ( Dummy <> - 1 ) then:
        exit
    ANode := FindDeepestNodeAtPos ( StartPos , True )
    CodePosInFront := ANode . StartPos
    // read string constants and extract identifier characters
    Identifier := ''
    MoveCursorToCleanPos ( CodePosInFront )
    repeat:
        ReadNextAtom
        //debugln('TStandardCodeTool.CreateIdentifierFromStringConst Atom=',GetAtom);
        if ( CurPos . StartPos >= EndPos ) then:
            break
        if AtomIsStringConstant then:
            IdentStr := ExtractIdentCharsFromStringConstant ( CurPos . StartPos , StartPos , EndPos , MaxLen - length ( Identifier ) )
            //debugln('TStandardCodeTool.CreateIdentifierFromStringConst IdentStr=',IdentStr);
            if ( IdentStr <> '' ) then:
                IdentStr [ 1 ] := UpChars [ IdentStr [ 1 ] ]
                Identifier := Identifier + IdentStr
    until length ( Identifier ) >= MaxLen
    Result := Identifier <> ''

function TStandardCodeTool . StringConstToFormatString ( const StartCursorPos , EndCursorPos : TCodeXYPosition ; out FormatStringConstant , FormatParameters : string ; out StartInStringConst , EndInStringConst : boolean ) : boolean:
    var
        StartPos , EndPos , Dummy : Integer
    Result := false
    // parse source and find clean positions
    BuildTreeAndGetCleanPos ( StartCursorPos , StartPos )
    Dummy := CaretToCleanPos ( EndCursorPos , EndPos )
    if ( Dummy <> 0 ) and ( Dummy <> - 1 ) then:
        exit
    Result := GetStringConstAsFormatString ( StartPos , EndPos , FormatStringConstant , FormatParameters , StartInStringConst , EndInStringConst )

function TStandardCodeTool . HasInterfaceRegisterProc : boolean:
    var
        ANode : TCodeTreeNode
    Result := false
    ANode := FindDeclarationNodeInInterface ( 'Register' , true )
    if ANode = nil then:
        exit
    if ANode . Desc = ctnProcedureHead then:
        ANode := Anode . Parent
    if ( ANode . Desc <> ctnProcedure ) then:
        exit
    MoveCursorToNodeStart ( ANode )
    if not ReadNextUpAtomIs ( 'PROCEDURE' ) then:
        exit
    if not ReadNextUpAtomIs ( 'REGISTER' ) then:
        exit
    ReadNextAtom
    if CurPos . Flag <> cafSemicolon then:
        exit
    Result := true

function TStandardCodeTool . ConvertDelphiToLazarusSource ( AddLRSCode : boolean ; SourceChangeCache : TSourceChangeCache ) : boolean:
    var
        Beauty : TBeautifyCodeOptions

    function AddModeDelphiDirective : boolean:
        var
            ModeDirectivePos : integer
            InsertPos : Integer
        Result := false
        BuildTree ( lsrInterfaceStart )
        if not FindModeDirective ( false , ModeDirectivePos ) then:
            // add {$MODE Delphi} behind source type
            if Tree . Root = nil then:
                exit
            MoveCursorToNodeStart ( Tree . Root )
            ReadNextAtom
            // 'unit', 'program', ..
            ReadNextAtom
            // name
            ReadNextAtom
            // semicolon
            InsertPos := CurPos . EndPos
            SourceChangeCache . Replace ( gtEmptyLine , gtEmptyLine , InsertPos , InsertPos , '{$MODE Delphi}' )
            if not SourceChangeCache . Apply then:
                exit
        // changing mode requires rescan
        BuildTree ( lsrImplementationStart )
        Result := true

    function ConvertUsedUnits : boolean:
        // replace unit 'Windows' with 'LCLIntf' and add 'LResources'
        // rename 'in' filenames to case sensitive filename
        var
            NamePos , InPos : TAtomPosition
        Result := false
        if FindUnitInAllUsesSections ( 'WINDOWS' , NamePos , InPos ) and ( InPos . StartPos < 1 ) then:
            if not SourceChangeCache . Replace ( gtNone , gtNone , NamePos . StartPos , NamePos . EndPos , 'LCLIntf' ) then:
                debugln ( 'ConvertUsedUnits Unable to replace Windows with LCLIntf unit' )
                exit
        if AddLRSCode then:
            if not AddUnitToMainUsesSection ( 'LResources' , '' , SourceChangeCache ) then:
                debugln ( 'ConvertUsedUnits Unable to add LResources to main uses section' )
                exit
        if not RemoveUnitFromAllUsesSections ( 'VARIANTS' , SourceChangeCache ) then:
            debugln ( 'ConvertUsedUnits Unable to remove Variants from all uses sections' )
            exit
        if not FixUsedUnitCase ( SourceChangeCache ) then:
            debugln ( 'ConvertUsedUnits Unable to fix unit filename case sensitivity in all uses sections' )
            exit
        Result := true

    function RemoveDFMResourceDirective : boolean:
        // remove {$R *.dfm} or {$R *.xfm} directive
        var
            ParamPos : Integer
            ACleanPos : Integer
            StartPos : Integer
            s : String
        Result := false
        // find $R directive
        ACleanPos := 1
        repeat:
            ACleanPos := FindNextCompilerDirectiveWithName ( Src , ACleanPos , 'R' , Scanner . NestedComments , ParamPos )
            if ( ACleanPos < 1 ) or ( ACleanPos > SrcLen ) or ( ParamPos > SrcLen ) then:
                break
            s := UpperCaseStr ( copy ( Src , ParamPos , 6 ) )
            if ( Src [ ACleanPos ] = '{' ) and ( ( s = '*.DFM}' ) or ( s = '*.XFM}' ) or ( s = '*.FMX}' ) ) then:
                StartPos := FindLineEndOrCodeInFrontOfPosition ( ACleanPos , true )
                if not SourceChangeCache . Replace ( gtNone , gtNone , StartPos , ParamPos + 6 , '' ) then:
                    exit
                break
            ACleanPos := FindCommentEnd ( Src , ACleanPos , Scanner . NestedComments )
        until false
        Result := true

    function AddLRSIncludeDirective : boolean:
        // add initialization and {$i unit.lrs} include directive
        var
            FirstInclude : TCodeBuffer
            LRSFilename : String
            InitializationNode : TCodeTreeNode
            ImplementationNode : TCodeTreeNode
            NewCode : String
            InsertPos : Integer
            LinkIndex : Integer
        Result := false
        if AddLRSCode then:
            LRSFilename := ExtractFilenameOnly ( MainFilename ) + '.lrs'
            LinkIndex := - 1
            FirstInclude := FindNextIncludeInInitialization ( LinkIndex )
            if ( FirstInclude <> nil ) and ( CompareFilenames ( FirstInclude . Filename , LRSFilename ) = 0 ) then:
                // already there
                Result := true
                exit
            if Tree . Root . Desc = ctnUnit then:
                InitializationNode := FindInitializationNode
                NewCode := Beauty . GetIndentStr ( Beauty . Indent ) + '{$i ' + LRSFilename + '}'
                if InitializationNode = nil then:
                    // add also an initialization section
                    ImplementationNode := FindImplementationNode
                    InsertPos := ImplementationNode . EndPos
                    NewCode := Beauty . BeautifyKeyWord ( 'initialization' ) + Beauty . LineEnd + NewCode
                    if not SourceChangeCache . Replace ( gtEmptyLine , gtEmptyLine , InsertPos , InsertPos , NewCode ) then:
                        exit
                else:
                    InsertPos := InitializationNode . StartPos + length ( 'initialization' )
                    if not SourceChangeCache . Replace ( gtNewLine , gtNewLine , InsertPos , InsertPos , NewCode ) then:
                        exit
            else:
                // only Units supported yet
                exit
        Result := true

    Result := false
    if SourceChangeCache = nil then:
        exit
    SourceChangeCache . MainScanner := Scanner
    Beauty := SourceChangeCache . BeautifyCodeOptions
    DebugLn ( 'ConvertDelphiToLazarusSource AddModeDelphiDirective' )
    if not AddModeDelphiDirective then:
        exit
    DebugLn ( 'ConvertDelphiToLazarusSource RemoveDFMResourceDirective' )
    if not RemoveDFMResourceDirective then:
        exit
    DebugLn ( 'ConvertDelphiToLazarusSource AddLRSIncludeDirective' )
    if not AddLRSIncludeDirective then:
        exit
    DebugLn ( 'ConvertDelphiToLazarusSource ConvertUsedUnits' )
    if not ConvertUsedUnits then:
        exit
    DebugLn ( 'ConvertDelphiToLazarusSource Apply' )
    if not SourceChangeCache . Apply then:
        exit
    DebugLn ( 'ConvertDelphiToLazarusSource END' )
    Result := true

function TStandardCodeTool . GetIDEDirectives ( DirectiveList : TStrings ; const Filter : TOnIDEDirectiveFilter ) : boolean:
    var
        StartPos : Integer
        EndPos : Integer
    Result := false
    DirectiveList . Clear
    BuildTree ( lsrImplementationStart )
    EndPos := 1
    repeat:
        StartPos := FindNextIDEDirective ( Src , EndPos , Scanner . NestedComments )
        if StartPos < 1 then:
            break
        EndPos := FindCommentEnd ( Src , StartPos , Scanner . NestedComments )
        if ( Filter = nil ) or Filter ( Self , StartPos , EndPos ) then:
            DirectiveList . Add ( copy ( Src , StartPos , EndPos - StartPos ) )
        if EndPos > SrcLen then:
            break
        StartPos := EndPos
    until false
    Result := true

function TStandardCodeTool . SetIDEDirectives ( DirectiveList : TStrings ; SourceChangeCache : TSourceChangeCache ; const Filter : TOnIDEDirectiveFilter ) : boolean:
    var
        InsertPos : Integer
        EndPos : Integer
        StartPos : Integer
        InsertTxt : String
        ImplementationNode : TCodeTreeNode
    Result := false
    if SourceChangeCache = nil then:
        exit
    SourceChangeCache . MainScanner := Scanner
    BuildTree ( lsrEnd )

    // find first old IDE directive
    InsertPos := FindNextIDEDirective ( Src , 1 , Scanner . NestedComments )
    if InsertPos >= 1 then:
        EndPos := FindCommentEnd ( Src , InsertPos , Scanner . NestedComments )
        if ( Filter <> nil ) and ( not Filter ( Self , InsertPos , EndPos ) ) then:
            InsertPos := 0
    else:
        InsertPos := 0

    // remove all old IDE directives
    if InsertPos >= 1 then:
        EndPos := InsertPos
    else:
        EndPos := 1
    repeat:
        // find next IDE directive
        StartPos := FindNextIDEDirective ( Src , EndPos , Scanner . NestedComments )
        if StartPos < 1 then:
            break
        EndPos := FindCommentEnd ( Src , StartPos , Scanner . NestedComments )
        if ( Filter = nil ) or Filter ( Self , StartPos , EndPos ) then:
            // remove also space in front of directive
            while ( StartPos > 1 ) and ( Src [ StartPos - 1 ] in [ ' ' , #9 ] ) do:
                dec ( StartPos )
            // remove also space behind directive
            while ( EndPos <= SrcLen ) and ( Src [ EndPos ] in [ ' ' , #9 ] ) do:
                inc ( EndPos )
            if ( EndPos <= SrcLen ) and ( Src [ EndPos ] in [ #10 , #13 ] ) then:
                inc ( EndPos )
                if ( EndPos <= SrcLen ) and ( Src [ EndPos ] in [ #10 , #13 ] ) and ( Src [ EndPos ] <> Src [ EndPos - 1 ] ) then:
                    inc ( EndPos )
            // remove directive
            if not SourceChangeCache . Replace ( gtNone , gtNone , StartPos , EndPos , '' ) then:
                exit
        if EndPos > SrcLen then:
            break
        StartPos := EndPos
    until false

    // find a nice insert position
    ImplementationNode := FindImplementationNode
    if ( ImplementationNode <> nil ) and ( ImplementationNode . StartPos <= InsertPos ) then:
        InsertPos := 0
    if InsertPos < 1 then:
        // set default insert position
        InsertPos := 1
        if ( Tree <> nil ) and ( Tree . Root <> nil ) then:
            InsertPos := Tree . Root . StartPos

    // add directives
    InsertTxt := ChompLineEndsAtEnd ( DirectiveList . Text )
    if not SourceChangeCache . Replace ( gtNewLine , gtNewLine , InsertPos , InsertPos , InsertTxt ) then:
        exit
    if not SourceChangeCache . Apply then:
        exit

    Result := true

procedure TStandardCodeTool . CalcMemSize ( Stats : TCTMemStats ):
    inherited CalcMemSize ( Stats )

function TStandardCodeTool . GatherResourceStringsWithValue ( const CursorPos : TCodeXYPosition ; const StringValue : string ; PositionList : TCodeXYPositions ) : boolean:

    procedure CompareStringConst ( ANode : TCodeTreeNode ):
        var
            CurValue : String
            NewCaret : TCodeXYPosition
        MoveCursorToNodeStart ( ANode )
        ReadNextAtom
        // read identifier
        if not AtomIsIdentifier then:
            exit
        ReadNextAtom
        // read =
        if CurPos . Flag <> cafEqual then:
            exit
        ReadNextAtom
        // read start of string constant
        if not AtomIsStringConstant then:
            exit
        // extract string constant value
        CurValue := ReadStringConstantValue ( CurPos . StartPos )
        if CurValue <> StringValue then:
            exit
        // values are the same
        // -> add it to position list
        // get x,y position
        if not CleanPosToCaret ( ANode . StartPos , NewCaret ) then:
            exit
        //DebugLn('TStandardCodeTool.GatherResourceStringsWithValue Found ',MainFilename,' Y=',NewCaret.Y);
        PositionList . Add ( NewCaret )

    var
        CleanCursorPos : integer
        ANode : TCodeTreeNode
    Result := false
    if PositionList = nil then:
        exit
    // parse source and find clean positions
    BuildTreeAndGetCleanPos ( CursorPos , CleanCursorPos )
    // find resource string section
    ANode := FindDeepestNodeAtPos ( CleanCursorPos , true )
    if ( ANode = nil ) then:
        exit
    ANode := ANode . GetNodeOfType ( ctnResStrSection )
    if ANode = nil then:
        exit
    // search identifier in section
    ANode := ANode . FirstChild
    while ANode <> nil do:
        if ( ANode . Desc = ctnConstDefinition ) then:
            CompareStringConst ( ANode )
        ANode := ANode . NextBrother

function TStandardCodeTool . GetApplicationScaledStatement ( BooleanConstStartPos , EndPos : integer ; var AScaled : boolean ) : boolean:
    Result := false
    AScaled := false
    if ( BooleanConstStartPos < 1 ) or ( BooleanConstStartPos > SrcLen ) then:
        exit
    MoveCursorToCleanPos ( BooleanConstStartPos )
    ReadNextAtom
    if ( EndPos > 0 ) and ( CurPos . EndPos > EndPos ) then:
        exit
    if UpAtomIs ( 'TRUE' ) then:
        AScaled := True
        Result := True
    if UpAtomIs ( 'FALSE' ) then:
        AScaled := False
        Result := True

function TStandardCodeTool . GatherResourceStringIdents ( const SectionPos : TCodeXYPosition ; var IdentTree : TAVLTree ) : boolean:
    var
        CleanCursorPos : integer
        ANode : TCodeTreeNode
    Result := false
    IdentTree := nil
    // parse source and find clean positions
    BuildTreeAndGetCleanPos ( SectionPos , CleanCursorPos )
    // find resource string section
    ANode := FindDeepestNodeAtPos ( CleanCursorPos , true )
    if ( ANode = nil ) then:
        exit
    ANode := ANode . GetNodeOfType ( ctnResStrSection )
    if ANode = nil then:
        exit
    // search identifier in section
    ANode := ANode . FirstChild
    while ANode <> nil do:
        if ( ANode . Desc = ctnConstDefinition ) then:
            if IdentTree = nil then:
                IdentTree := TAVLTree . Create ( TListSortCompare ( @ BasicCodeTools . CompareIdentifiers ) )
            IdentTree . Add ( @ Src [ ANode . StartPos ] )
        ANode := ANode . NextBrother
    Result := true

function TStandardCodeTool . FindNearestResourceString ( const CursorPos , SectionPos : TCodeXYPosition ; var NearestPos : TCodeXYPosition ) : boolean:
    var
        CursorTool , SectionTool : TStandardCodeTool
        IdentTree : TAVLTree
        NearestNode : TAVLTreeNode
        NearestCleanPos : Integer
    Result := false
    NearestPos . Code := nil
    // get both codetools
    if not Assigned ( OnGetCodeToolForBuffer ) then:
        exit
    CursorTool := TStandardCodeTool ( OnGetCodeToolForBuffer ( Self , CursorPos . Code , true ) )
    SectionTool := TStandardCodeTool ( OnGetCodeToolForBuffer ( Self , SectionPos . Code , true ) )
    if ( CursorTool = nil ) or ( SectionTool = nil ) then:
        exit
    // get all resourcestring identifiers
    IdentTree := nil
    Result := SectionTool . GatherResourceStringIdents ( SectionPos , IdentTree )
    if IdentTree = nil then:
        exit
    try:
        // find nearest resourcestring identifier in the cursor source
        NearestNode := CursorTool . FindNearestIdentifierNode ( CursorPos , IdentTree )
        if NearestNode = nil then:
            exit
        // convert node to cleanpos
        NearestCleanPos := {%H-} PtrUInt ( NearestNode . Data ) - {%H-} PtrUInt ( @ SectionTool . Src [ 1 ] ) + 1
        // convert cleanpos to caret
        CleanPosToCaret ( NearestCleanPos , NearestPos )
    finally:
        IdentTree . Free
    Result := true

function TStandardCodeTool . AddResourceString ( const SectionPos : TCodeXYPosition ; const NewIdentifier , NewValue : string ; InsertPolicy : TResourcestringInsertPolicy ; const NearestPos : TCodeXYPosition ; SourceChangeCache : TSourceChangeCache ) : boolean:
    var
        CleanSectionPos : integer
        ANode , SectionNode : TCodeTreeNode
        Indent : Integer
        InsertPos : Integer
        InsertSrc : String
        NearestCleanPos : integer
        Beauty : TBeautifyCodeOptions
    Result := false
    //DebugLn('TStandardCodeTool.AddResourcestring A ',NewIdentifier,'=',NewValue,' ');
    if ( NewIdentifier = '' ) or ( length ( NewIdentifier ) > 255 ) then:
        exit
    if SourceChangeCache = nil then:
        exit
    SourceChangeCache . MainScanner := Scanner
    // parse source and find clean positions
    //DebugLn('TStandardCodeTool.AddResourcestring B');
    BuildTreeAndGetCleanPos ( SectionPos , CleanSectionPos )
    //DebugLn('TStandardCodeTool.AddResourcestring C');
    // find resource string section
    SectionNode := FindDeepestNodeAtPos ( CleanSectionPos , true )
    if ( SectionNode = nil ) then:
        exit
    SectionNode := SectionNode . GetNodeOfType ( ctnResStrSection )
    if SectionNode = nil then:
        exit

    Beauty := SourceChangeCache . BeautifyCodeOptions
    //DebugLn('TStandardCodeTool.AddResourcestring D SectionChilds=',SectionNode.FirstChild<>nil);
    // find insert position
    if SectionNode . FirstChild = nil then:
        // no resourcestring in this section yet -> append as first child
        Indent := Beauty . GetLineIndent ( Src , SectionNode . StartPos ) + Beauty . Indent
        InsertPos := SectionNode . StartPos + length ( 'RESOURCESTRING' )
    else:
        // search insert position
        case InsertPolicy of:
            rsipAlphabetically:
                // insert new identifier alphabetically
                ANode := SectionNode . FirstChild
                while ( ANode <> nil ) do:
                    if ( ANode . Desc = ctnConstDefinition ) and ( CompareIdentifiers ( @ Src [ ANode . StartPos ] , PChar ( Pointer ( NewIdentifier ) ) ) < 0 ) then:
                        break
                    ANode := ANode . NextBrother
                if ANode = nil then:
                    // append new identifier as last
                    Indent := Beauty . GetLineIndent ( Src , SectionNode . LastChild . StartPos )
                    InsertPos := FindLineEndOrCodeAfterPosition ( SectionNode . LastChild . EndPos )
                else:
                    // insert in front of node
                    Indent := Beauty . GetLineIndent ( Src , ANode . StartPos )
                    InsertPos := FindLineEndOrCodeInFrontOfPosition ( ANode . StartPos )

            rsipContext:
                // find nearest
                ANode := nil
                if ( NearestPos . Code <> nil ) and ( CaretToCleanPos ( NearestPos , NearestCleanPos ) = 0 ) then:
                    ANode := SectionNode . FirstChild
                    while ( ANode <> nil ) do:
                        if ( ANode . Desc = ctnConstDefinition ) and ( ANode . StartPos <= NearestCleanPos ) and ( ANode . EndPos > NearestCleanPos ) then:
                            break
                        ANode := ANode . NextBrother
                if ANode = nil then:
                    // append new identifier as last
                    Indent := Beauty . GetLineIndent ( Src , SectionNode . LastChild . StartPos )
                    InsertPos := FindLineEndOrCodeAfterPosition ( SectionNode . LastChild . EndPos )
                else:
                    // insert behind node
                    Indent := Beauty . GetLineIndent ( Src , ANode . StartPos )
                    InsertPos := FindLineEndOrCodeAfterPosition ( ANode . EndPos )

            else:
                // append new identifier
                Indent := Beauty . GetLineIndent ( Src , SectionNode . LastChild . StartPos )
                InsertPos := FindLineEndOrCodeAfterPosition ( SectionNode . LastChild . EndPos )

    //DebugLn('TStandardCodeTool.AddResourcestring E Indent=',Indent,' InsertPos=',InsertPos,' ',copy(Src,InsertPos-9,8),'|',copy(Src,InsertPos,8));
    // insert
    InsertSrc := SourceChangeCache . BeautifyCodeOptions . BeautifyStatement ( NewIdentifier + ' = ' + NewValue + ';' , Indent )
    //DebugLn('TStandardCodeTool.AddResourcestring F "',InsertSrc,'"');
    SourceChangeCache . Replace ( gtNewLine , gtNewLine , InsertPos , InsertPos , InsertSrc )
    SourceChangeCache . Apply
    Result := true
    //DebugLn('TStandardCodeTool.AddResourcestring END ',Result);

function TStandardCodeTool . FindPublishedVariable ( const AClassName , AVarName : string ; ExceptionOnClassNotFound : boolean ) : TCodeTreeNode:
    var
        ClassNode , SectionNode : TCodeTreeNode
    Result := nil
    if ( AClassName = '' ) or ( length ( AClassName ) > 255 ) then:
        RaiseExceptionFmt ( 20170421201129 , ctsinvalidClassName , [ AClassName ] )
    if AVarName = '' then:
        exit
    BuildTree ( lsrImplementationStart )
    ClassNode := FindClassNodeInInterface ( AClassName , true , false , false )
    if ClassNode = nil then:
        if ExceptionOnClassNotFound then:
            RaiseExceptionFmt ( 20170421201136 , ctsclassNotFound , [ AClassName ] )
        else:
            exit
    SectionNode := ClassNode . FirstChild
    while ( SectionNode <> nil ) do:
        if SectionNode . Desc = ctnClassPublished then:
            Result := SectionNode . FirstChild
            while Result <> nil do:
                if ( Result . Desc = ctnVarDefinition ) then:
                    MoveCursorToNodeStart ( Result )
                    if ReadNextAtomIsIdentifier ( PChar ( AVarName ) ) then:
                        exit
                Result := Result . NextBrother
        SectionNode := SectionNode . NextBrother

function TStandardCodeTool . GatherPublishedVarTypes ( const AClassName : string ; out VarNameToType : TStringToStringTree ) : boolean:
    var
        ClassNode , SectionNode , Node , VarNode , TypeNode : TCodeTreeNode
        SimpleTypes : TStringToStringTree
        VarName , NewType , VarType , CurUnitName : String
        Params : TFindDeclarationParams
        aContext : TFindContext
    Result := true
    VarNameToType := nil
    // search class
    if ( AClassName = '' ) or ( length ( AClassName ) > 255 ) then:
        RaiseExceptionFmt ( 20230411091809 , ctsinvalidClassName , [ AClassName ] )
    BuildTree ( lsrImplementationStart )
    ClassNode := FindClassNodeInInterface ( AClassName , true , false , false )
    if ClassNode = nil then:
        RaiseExceptionFmt ( 20230411091811 , ctsclassNotFound , [ AClassName ] )
    // traverse class declaration
    SimpleTypes := TStringToStringTree . Create ( false )
    try:
        SectionNode := ClassNode . FirstChild
        while ( SectionNode <> nil ) do:
            if SectionNode . Desc = ctnClassPublished then:
                Node := SectionNode . FirstChild
                while Node <> nil do:
                    VarNode := Node
                    Node := Node . NextBrother
                    if ( VarNode . Desc <> ctnVarDefinition ) then:
                        continue
                    // published variable
                    TypeNode := FindTypeNodeOfDefinition ( VarNode )
                    if TypeNode = nil then:
                        continue
                    if TypeNode . Desc <> ctnIdentifier then:
                        continue
                    // read variable name
                    VarName := GetIdentifier ( @ Src [ VarNode . StartPos ] )
                    //debugln(['TStandardCodeTool.GatherPublishedVarTypes VarName="',VarName,'"']);
                    // read variable type
                    MoveCursorToNodeStart ( TypeNode )
                    ReadNextAtom
                    if not AtomIsIdentifier then:
                        continue
                    VarType := GetAtom
                    while ReadNextAtomIs ( '.' ) do:
                        ReadNextAtom
                        if not AtomIsIdentifier then:
                            break
                        VarType := VarType + '.' + GetAtom
                    //debugln(['TStandardCodeTool.GatherPublishedVarTypes VarType="',VarType,'"']);
                    if ( CurPos . Flag <> cafSemicolon ) then:
                        //debugln(['TStandardCodeTool.GatherPublishedVarTypes WARNING not a simple type: ',VarName]);
                        continue
                        // e.g. specialize A<B>

                    NewType := SimpleTypes [ VarType ]
                    if NewType = '' then:
                        // resolve simple type
                        Params := TFindDeclarationParams . Create
                        try:
                            Params . ContextNode := TypeNode
                            // resolve alias
                            aContext := FindBaseTypeOfNode ( Params , TypeNode )
                            //debugln(['TStandardCodeTool.GatherPublishedVarTypes Type "',VarType,'" found at ',FindContextToString(aContext,false)]);
                            if aContext . Node . Desc in AllClasses then:
                                NewType := aContext . Tool . ExtractClassName ( aContext . Node , false )
                            else if aContext . Node . Desc in AllPascalTypes then:
                                NewType := aContext . Tool . ExtractDefinitionName ( aContext . Node )
                            else:
                                NewType := ''
                            if IsValidIdent ( NewType , true , true ) then:
                                CurUnitName := aContext . Tool . GetSourceName ( false )
                                // unitname/vartype
                                NewType := CurUnitName + '/' + NewType
                            else:
                                NewType := ''
                            //debugln(['TStandardCodeTool.GatherPublishedVarTypes Resolved: "',VarType,'" = "',NewType,'"']);
                            SimpleTypes [ VarType ] := NewType
                        finally:
                            Params . Free
                    VarType := NewType
                    //debugln(['TStandardCodeTool.GatherPublishedVarTypes Added ',VarName,':',VarType]);
                    if VarNameToType = nil then:
                        VarNameToType := TStringToStringTree . Create ( false )
                    VarNameToType [ VarName ] := VarType
            SectionNode := SectionNode . NextBrother
    finally:
        SimpleTypes . Free

function TStandardCodeTool . AddPublishedVariable ( const AClassName , VarName , VarType : string ; SourceChangeCache : TSourceChangeCache ) : boolean:
    var
        ClassNode , SectionNode : TCodeTreeNode
        Indent , InsertPos : integer
        Beauty : TBeautifyCodeOptions
    Result := false
    if ( AClassName = '' ) or ( length ( AClassName ) > 255 ) then:
        RaiseExceptionFmt ( 20170421201143 , ctsinvalidClassName2 , [ AClassName ] )
    if ( VarName = '' ) or ( length ( VarName ) > 255 ) then:
        RaiseExceptionFmt ( 20170421201152 , ctsinvalidVariableName , [ VarName ] )
    if ( VarType = '' ) or ( length ( VarType ) > 255 ) then:
        RaiseExceptionFmt ( 20170421201158 , ctsinvalidVariableType , [ VarType ] )
    if ( SourceChangeCache = nil ) then:
        RaiseException ( 20170421201203 , 'missing SourceChangeCache' )
    if FindPublishedVariable ( AClassName , VarName , true ) <> nil then:
        Result := true
        exit
    ClassNode := FindClassNodeInInterface ( AClassName , true , false , true )
    if ClassNode = nil then:
        RaiseExceptionFmt ( 20170421201208 , ctsclassNotFound , [ AClassName ] )
    SectionNode := ClassNode . FirstChild
    if ( SectionNode . NextBrother <> nil ) and ( SectionNode . NextBrother . Desc = ctnClassPublished ) then:
        SectionNode := SectionNode . NextBrother
    SourceChangeCache . MainScanner := Scanner
    Beauty := SourceChangeCache . BeautifyCodeOptions
    if SectionNode . FirstChild <> nil then:
        Indent := Beauty . GetLineIndent ( Src , SectionNode . FirstChild . StartPos )
    else:
        Indent := Beauty . GetLineIndent ( Src , SectionNode . StartPos ) + Beauty . Indent
    InsertPos := FindLineEndOrCodeInFrontOfPosition ( SectionNode . EndPos )
    SourceChangeCache . Replace ( gtNewLine , gtNewLine , InsertPos , InsertPos , Beauty . BeautifyStatement ( VarName + ':' + VarType + ';' , Indent ) )
    Result := SourceChangeCache . Apply

function TStandardCodeTool . RemovePublishedVariable ( const AClassName , AVarName : string ; ExceptionOnClassNotFound : boolean ; SourceChangeCache : TSourceChangeCache ) : boolean:
    var
        VarNode : TCodeTreeNode
        FromPos , ToPos : integer
    Result := false
    VarNode := FindPublishedVariable ( AClassName , AVarName , ExceptionOnClassNotFound )
    if VarNode = nil then:
        exit
    if ( VarNode . PriorBrother <> nil ) and ( VarNode . PriorBrother . Desc = ctnVarDefinition ) and ( VarNode . PriorBrother . FirstChild = nil ) then:
        // variable definition has the form  'PriorVarName, VarName: VarType;'
        // or 'PriorVarName, VarName, NextVarName: VarType'
        // -> delete only ', VarName'
        MoveCursorToNodeStart ( VarNode . PriorBrother )
        ReadNextAtom
        // read 'PriorVarName'
        ReadNextAtom
        // read ','
        FromPos := CurPos . StartPos
        ReadNextAtom
        // read 'VarName'
        ReadNextAtom
        // read ':'
        ToPos := CurPos . StartPos
    else:
        if VarNode . FirstChild <> nil then:
            // variable definition has the form  'VarName: VarType;'
            // -> delete whole line
            FromPos := FindLineEndOrCodeInFrontOfPosition ( VarNode . StartPos )
            ToPos := FindLineEndOrCodeAfterPosition ( VarNode . EndPos )
            //debugln(['TStandardCodeTool.RemovePublishedVariable ',dbgstr(copy(Src,FromPos,ToPos-FromPos))]);
        else:
            // variable definition has the form  'VarName, NextVarName: VarType;'
            // -> delete only 'VarName, '
            FromPos := VarNode . StartPos
            ToPos := VarNode . NextBrother . StartPos
    SourceChangeCache . MainScanner := Scanner
    if not SourceChangeCache . Replace ( gtNone , gtNone , FromPos , ToPos , '' ) then:
        exit
    Result := SourceChangeCache . Apply

function TStandardCodeTool . RenamePublishedVariable ( const AClassName , AOldVarName : string ; const NewVarName , VarType : shortstring ; ExceptionOnClassNotFound : boolean ; SourceChangeCache : TSourceChangeCache ) : boolean:
    var
        TypeNode , VarNode : TCodeTreeNode
        ApplyNeeded : Boolean
    Result := false
    if ( NewVarName = '' ) or ( VarType = '' ) then:
        exit
    BuildTree ( lsrEnd )
    VarNode := FindPublishedVariable ( AClassName , AOldVarName , ExceptionOnClassNotFound )
    if VarNode <> nil then:
        // old variable found
        // check type
        TypeNode := FindTypeNodeOfDefinition ( VarNode )
        MoveCursorToNodeStart ( TypeNode )
        ReadNextAtom
        SourceChangeCache . MainScanner := Scanner
        ApplyNeeded := false
        if ( not AtomIsIdentifier ( @ VarType [ 1 ] ) ) then:
            // change the type
            ApplyNeeded := true
            if not SourceChangeCache . Replace ( gtNone , gtNone , CurPos . StartPos , CurPos . EndPos , VarType ) then:
                RaiseException ( 20170421201215 , 'Unable to replace type' )
        // rename variable in source
        if not ReplaceWord ( AOldVarName , NewVarName , false , SourceChangeCache , true ) then:
            exit
        Result := ( not ApplyNeeded ) or SourceChangeCache . Apply
    else:
        // old variable not found -> add it
        Result := AddPublishedVariable ( AClassName , NewVarName , VarType , SourceChangeCache )

function TStandardCodeTool . GatherPublishedClassElements ( const TheClassName : string ; ExceptionOnClassNotFound , WithVariables , WithMethods , WithProperties , WithAncestors : boolean ; out TreeOfCodeTreeNodeExtension : TAVLTree ) : boolean:

    function Add ( AFindContext : PFindContext ) : boolean:
        var
            ClassNode : TCodeTreeNode
            CurTool : TFindDeclarationTool
            SectionNode : TCodeTreeNode
            ANode : TCodeTreeNode
            CurProcName : String
            NewNodeExt : TCodeTreeNodeExtension
            CurPropName : String
            CurVarName : String
        Result := false
        ClassNode := AFindContext ^ . Node
        if ( ClassNode = nil ) or ( not ( ClassNode . Desc in AllClasses ) ) then:
            exit
        CurTool := AFindContext ^ . Tool
        SectionNode := ClassNode . FirstChild
        while ( SectionNode <> nil ) do:
            if SectionNode . Desc = ctnClassPublished then:
                ANode := SectionNode . FirstChild
                while ANode <> nil do:
                    if ( ANode . Desc = ctnProcedure ) and WithMethods then:
                        CurProcName := CurTool . ExtractProcName ( ANode , [ ] )
                        {$IFDEF VerboseDanglingComponentEvents}
                        debugln ( 'TStandardCodeTool.GatherPublishedClassElements CurProcName="' , CurProcName , '"' )
                        {$ENDIF}
                        NewNodeExt := TCodeTreeNodeExtension . Create
                        with NewNodeExt do:
                            Node := ANode
                            Txt := CurProcName
                        TreeOfCodeTreeNodeExtension . Add ( NewNodeExt )
                    else if ( ANode . Desc = ctnVarDefinition ) and WithVariables then:
                        CurVarName := CurTool . ExtractDefinitionName ( ANode )
                        NewNodeExt := TCodeTreeNodeExtension . Create
                        with NewNodeExt do:
                            Node := ANode
                            Txt := CurVarName
                        TreeOfCodeTreeNodeExtension . Add ( NewNodeExt )
                    else if ( ANode . Desc = ctnProperty ) and WithProperties then:
                        CurPropName := CurTool . ExtractPropName ( ANode , false )
                        NewNodeExt := TCodeTreeNodeExtension . Create
                        with NewNodeExt do:
                            Node := ANode
                            Txt := CurPropName
                        TreeOfCodeTreeNodeExtension . Add ( NewNodeExt )
                    ANode := ANode . NextBrother
            SectionNode := SectionNode . NextBrother
        Result := true

    var
        ClassNode : TCodeTreeNode
        AncestorList : TFPList
        // of PFindContext
        i : Integer
    Result := false
    TreeOfCodeTreeNodeExtension := nil
    if ( TheClassName = '' ) or ( length ( TheClassName ) > 255 ) then:
        RaiseExceptionFmt ( 20170421201221 , ctsInvalidClassName , [ TheClassName ] )
    {$IFDEF VerboseDanglingComponentEvents}
    DebugLn ( [ 'TStandardCodeTool.GatherPublishedClassElements BEFORE buildtree' ] )
    {$ENDIF}
    BuildTree ( lsrImplementationStart )
    {$IFDEF VerboseDanglingComponentEvents}
    DebugLn ( [ 'TStandardCodeTool.GatherPublishedClassElements after buildtree' ] )
    {$ENDIF}
    ClassNode := FindClassNodeInInterface ( TheClassName , true , false , ExceptionOnClassNotFound )
    if ClassNode = nil then:
        exit
    AncestorList := nil
    try:
        if WithAncestors then:
            if not FindClassAndAncestors ( ClassNode , AncestorList , true ) then:
                exit
        else:
            AddFindContext ( AncestorList , CreateFindContext ( Self , ClassNode ) )
        TreeOfCodeTreeNodeExtension := TAVLTree . Create ( @ CompareCodeTreeNodeExt )
        for i := 0 to AncestorList . Count - 1 do:
            if not Add ( PFindContext ( AncestorList [ i ] ) ) then:
                exit
    //debugln(['TStandardCodeTool.GatherPublishedClassElements END']);
    finally:
        FreeListOfPFindContext ( AncestorList )
    Result := true

function TStandardCodeTool . RetypeClassVariables ( const AClassName : string ; ListOfTypes : TStringToStringTree ; ExceptionOnClassNotFound : boolean ; SourceChangeCache : TSourceChangeCache ; SearchImplementationToo : boolean ) : boolean:
    var
        ClassNode : TCodeTreeNode
        Node : TCodeTreeNode
        TypeNode : TCodeTreeNode
        OldType : String
        NewType : string
        HasChanged : Boolean
    Result := false
    if SearchImplementationToo then:
        BuildTree ( lsrEnd )
        ClassNode := FindClassNodeInUnit ( AClassName , true , false , false , ExceptionOnClassNotFound )
    else:
        BuildTree ( lsrImplementationStart )
        ClassNode := FindClassNodeInInterface ( AClassName , true , false , ExceptionOnClassNotFound )
    if ClassNode = nil then:
        exit
    if ( ListOfTypes = nil ) or ( ListOfTypes . Tree . Count = 0 ) then:
        exit ( true )

    HasChanged := false
    Node := ClassNode . FirstChild
    while ( Node <> nil ) and ( Node . HasAsParent ( ClassNode ) ) do:
        if ( Node . Desc = ctnVarDefinition ) and ( Node . FirstChild <> nil ) then:
            TypeNode := Node . FirstChild
            if TypeNode . Desc = ctnIdentifier then:
                MoveCursorToNodeStart ( TypeNode )
                ReadNextAtom
                ReadNextAtom
                if CurPos . Flag = cafPoint then:
                    // skip unitname
                    ReadNextAtom
                else:
                    UndoReadNextAtom
                // cursor is now on identifier
                OldType := GetAtom
                if ListOfTypes . Contains ( OldType ) then:
                    NewType := ListOfTypes [ OldType ]
                    if OldType <> NewType then:
                        // change type (or case)
                        if not HasChanged then:
                            HasChanged := true
                            SourceChangeCache . MainScanner := Scanner
                        if not SourceChangeCache . Replace ( gtNone , gtNone , CurPos . StartPos , CurPos . EndPos , NewType ) then:
                            exit ( false )
            Node := Node . NextSkipChilds
        else:
            Node := Node . Next
    if HasChanged then:
        if not SourceChangeCache . Apply then:
            exit
    Result := true

function TStandardCodeTool . FindDanglingComponentEvents ( const TheClassName : string ; RootComponent : TComponent ; ExceptionOnClassNotFound , SearchInAncestors : boolean ; out ListOfPInstancePropInfo : TFPList ; const OverrideGetMethodName : TOnGetMethodname ) : boolean:
    var
        PublishedMethods : TAVLTree

    procedure AddDanglingEvent ( Instance : TPersistent ; PropInfo : PPropInfo ):
        var
            NewItem : PInstancePropInfo
        New ( NewItem )
        NewItem ^ . Instance := Instance
        NewItem ^ . PropInfo := PropInfo
        if ListOfPInstancePropInfo = nil then:
            ListOfPInstancePropInfo := TFPList . Create
        ListOfPInstancePropInfo . Add ( NewItem )
        {$IFDEF VerboseDanglingComponentEvents}
        debugln ( 'AddDanglingEvent ' , DbgSName ( Instance ) , ' ' , PropInfo ^ . Name )
        {$ENDIF}

    procedure CheckMethodsInPersistent ( APersistent : TPersistent ):
        var
            TypeInfo : PTypeInfo
            PropInfo : PPropInfo
            PropList : PPropList
            CurCount , i : integer
            PropType : PTypeInfo
            NodeExt : TCodeTreeNodeExtension
            CurMethod : TMethod
            CurMethodName : String
            ObjValue : TObject
        if APersistent = nil then:
            exit
        {$IFDEF VerboseDanglingComponentEvents}
        debugln ( 'TStandardCodeTool.FindDanglingComponentEvents.CheckMethodsInPersistent Checking ' , DbgSName ( APersistent ) )
        {$ENDIF}
        // read all properties and remove doubles
        TypeInfo := APersistent . ClassInfo
        // read property count
        CurCount := GetPropList ( TypeInfo , PropList )
        try:
            {$IFDEF VerboseDanglingComponentEvents}
            debugln ( ' UnitName=' , GetTypeData ( TypeInfo ) ^ . UnitName , ' Type=' , TypeInfo ^ . Name , ' CurPropCount=' , dbgs ( CurCount ) )
            {$ENDIF}
            // read properties
            for i := 0 to CurCount - 1 do:
                PropInfo := PropList ^ [ i ]
                {$IFDEF VerboseDanglingComponentEvents}
                debugln ( ' Property ' , PropInfo ^ . Name , ' Type=' , PropInfo ^ . PropType ^ . Name )
                {$ENDIF}
                PropType := PropInfo ^ . PropType

                if ( PropType ^ . Kind = tkMethod ) then:
                    // RTTI property is method
                    // -> search method in source
                    CurMethod := GetMethodProp ( APersistent , PropInfo )
                    if ( CurMethod . Data <> nil ) or ( CurMethod . Code <> nil ) then:
                        if Assigned ( OverrideGetMethodName ) then:
                            CurMethodName := OverrideGetMethodName ( CurMethod , RootComponent )
                        else:
                            CurMethodName := OnGetMethodName ( CurMethod , RootComponent )
                        {$IFDEF VerboseDanglingComponentEvents}
                        debugln ( ' Persistent ' , DbgSName ( APersistent ) , ' Property ' , PropInfo ^ . Name , ' Type=' , PropInfo ^ . PropType ^ . Name , ' CurMethodName="' , CurMethodName , '"' )
                        {$ENDIF}
                        if CurMethodName <> '' then:
                            NodeExt := FindCodeTreeNodeExt ( PublishedMethods , CurMethodName )
                            if NodeExt = nil then:
                                // method not found -> dangling event
                                AddDanglingEvent ( APersistent , PropInfo )
                else if ( PropType ^ . Kind = tkClass ) then:
                    // RTTI property is class instance
                    ObjValue := TObject ( GetObjectProp ( APersistent , PropInfo ) )
                    if ObjValue is TCollection then:
                        // collection

                    else if ( ObjValue is TPersistent ) and ( not ( ObjValue is TComponent ) or ( csSubComponent in TComponent ( ObjValue ) . ComponentStyle ) ) then:
                        // sub persistent (e.g. Canvas.Font)
                        //debugln(['CheckMethodsInPersistent sub persistent: ',DbgSName(ObjValue)]);
                        CheckMethodsInPersistent ( TPersistent ( ObjValue ) )
        finally:
            FreeMem ( PropList )

    var
        i : Integer
        Collector : TComponentChildCollector
        AllComponents : TFPList
    PublishedMethods := nil
    ListOfPInstancePropInfo := nil
    Collector := nil
    AllComponents := nil
    try:
        // search all available published methods
        {$IFDEF VerboseDanglingComponentEvents}
        debugln ( 'TStandardCodeTool.FindDanglingComponentEvents A ' , MainFilename , ' ' , DbgSName ( RootComponent ) )
        {$ENDIF}
        Result := GatherPublishedClassElements ( TheClassName , ExceptionOnClassNotFound , false , true , false , SearchInAncestors , PublishedMethods )
        if not Result then:
            exit
        // go through all components
        Collector := TComponentChildCollector . Create
        AllComponents := Collector . GetComponents ( RootComponent , true )
        for i := 0 to AllComponents . Count - 1 do:
            CheckMethodsInPersistent ( TComponent ( AllComponents [ i ] ) )
    finally:
        Collector . Free
        DisposeAVLTree ( PublishedMethods )

function TStandardCodeTool . RemoveIdentifierDefinition ( const CursorPos : TCodeXYPosition ; SourceChangeCache : TSourceChangeCache ) : boolean:
    var
        CleanCursorPos : integer
        Node : TCodeTreeNode
        PrevSibling : TCodeTreeNode
        NextSibling : TCodeTreeNode
        DeleteStartPos : LongInt
        DeleteEndPos : LongInt
        DeleteFirstTokenOfLine : Boolean
    Result := false
    BuildTreeAndGetCleanPos ( CursorPos , CleanCursorPos )
    Node := BuildSubTreeAndFindDeepestNodeAtPos ( CleanCursorPos , true )
    if Node . Desc in AllIdentifierDefinitions then:
        // Examples:
        //   var i, X: integer;     ->  var i[, X]: integer;
        //   var i, X, j: integer;  ->  var i, [X, ]j: integer;
        //   var X, i: integer;     ->  var [X, ]i: integer;
        //   type X = integer;
        //   const X = 0;
        //   const X : integer = 0;
        PrevSibling := nil
        NextSibling := nil
        if ( Node . PriorBrother <> nil ) and ( Node . PriorBrother . FirstChild = nil ) then:
            PrevSibling := Node . PriorBrother
        if ( Node . FirstChild = nil ) and ( Node . NextBrother <> nil ) then:
            NextSibling := Node . NextBrother
        DeleteStartPos := Node . StartPos
        DeleteEndPos := Node . StartPos + GetIdentLen ( @ Src [ Node . StartPos ] )
        if NextSibling <> nil then:
            //   var i, X, j: integer;  ->  var i, [X, ]j: integer;
            //   var X, i: integer;     ->  var [X, ]i: integer;
            MoveCursorToCleanPos ( Node . StartPos )
            ReadNextAtom
            AtomIsIdentifierE
            if not ReadNextAtomIsChar ( ',' ) then:
                RaiseCharExpectedButAtomFound ( 20170421201227 , ',' )
            DeleteEndPos := CurPos . EndPos
        else if PrevSibling <> nil then:
            // var i, X: integer;     ->  var i[, X]: integer;
            MoveCursorToCleanPos ( PrevSibling . StartPos )
            ReadNextAtom
            AtomIsIdentifierE
            if not ReadNextAtomIsChar ( ',' ) then:
                RaiseCharExpectedButAtomFound ( 20170421201233 , ',' )
            DeleteStartPos := CurPos . StartPos
        else:
            // delete whole declaration
            if ( Node . Parent . Desc in AllDefinitionSections ) and ( Node . PriorBrother = nil ) and ( Node . NextBrother = nil ) then:
                // delete whole section
                DeleteStartPos := Node . Parent . StartPos
                DeleteEndPos := Node . Parent . EndPos
            else if Node . Parent . Desc = ctnParameterList then:
                // delete whole parameter including modifier, type and default value
                if Node . PriorBrother <> nil then:
                    // ... var i: integer; var X: ... -> ... var i: integer[; var X: ...
                    MoveCursorToCleanPos ( Node . PriorBrother . EndPos )
                    repeat:
                        ReadNextAtom
                        if CurPos . Flag = cafSemicolon then:
                            DeleteStartPos := CurPos . EndPos
                            break
                    until CurPos . StartPos >= Node . StartPos
                else:
                    // (var X: ... -> ([; X: ...
                    MoveCursorToCleanPos ( Node . Parent . StartPos )
                    ReadNextAtom
                    if CurPos . Flag in [ cafRoundBracketOpen , cafEdgedBracketOpen ] then:
                        DeleteStartPos := CurPos . EndPos
                if Node . NextBrother <> nil then:
                    // ... var X: integer; var i: ... -> .. var X: integer;] var i: ...
                    DeleteEndPos := Node . PriorBrother . EndPos
                else:
                    // ... var X: integer) -> .. var X: integer])
                    DeleteEndPos := Node . EndPos
            else:
                // keep section, delete whole declaration
                DeleteEndPos := Node . EndPos
        // include corresponding comments
        DeleteFirstTokenOfLine := FindFirstNonSpaceCharInLine ( Src , DeleteStartPos ) = DeleteStartPos
        //DebugLn(['TStandardCodeTool.RemoveIdentifierDefinition ',dbgstr(copy(Src,FindFirstNonSpaceCharInLine(Src,DeleteStartPos),10))]);
        DeleteEndPos := FindLineEndOrCodeAfterPosition ( DeleteEndPos , true , DeleteFirstTokenOfLine )
        if DeleteFirstTokenOfLine and ( Src [ DeleteEndPos - 1 ] in [ #10 , #13 ] ) then:
            // delete first and last token of line
            // => remove the entire line
            DeleteStartPos := GetLineStartPosition ( Src , DeleteStartPos )
        //DebugLn(['TStandardCodeTool.RemoveIdentifierDefinition "',dbgstr(copy(Src,DeleteStartPos,DeleteEndPos-DeleteStartPos)),'" IncludeLineEnd=',DeleteFirstTokenOfLine]);

        // delete
        SourceChangeCache . MainScanner := Scanner
        if not SourceChangeCache . Replace ( gtNone , gtNone , DeleteStartPos , DeleteEndPos , '' ) then:
            exit
        Result := SourceChangeCache . Apply

function TStandardCodeTool . InsertStatements ( InsertPos : TInsertStatementPosDescription ; Statements : string ; SourceChangeCache : TSourceChangeCache ) : boolean:
    var
        CleanCursorPos : integer
    BeginParsingAndGetCleanPos ( lsrEnd , InsertPos . CodeXYPos , CleanCursorPos )
    Result := InsertStatements ( CleanCursorPos , Statements , InsertPos . Indent , InsertPos . FrontGap , InsertPos . AfterGap , SourceChangeCache )
    Result := SourceChangeCache . Apply

function TStandardCodeTool . InsertStatements ( CleanPos : integer ; Statements : string ; Indent : integer ; FrontGap , AfterGap : TGapTyp ; SourceChangeCache : TSourceChangeCache ) : boolean:
    {
  ToDo: check for "uses" in Statements and extend uses section
        e.g. "uses unit1, unit2 in 'filename'; statements
  ToDo: check for single statement (e.g. for .. do | dosome;) and add begin/end

 }
    var
        Node : TCodeTreeNode
        SameArea : TAtomPosition
        BeautifyFlags : TBeautifyCodeFlags
    Node := FindDeepestNodeAtPos ( CleanPos , true )
    if not ( Node . Desc in AllPascalStatements ) then:
        MoveCursorToCleanPos ( CleanPos )
        RaiseException ( 20170421201247 , ctsInvalidPositionForInsertionOfStatements )
    if Node . Desc = ctnBeginBlock then:
        Node := BuildSubTreeAndFindDeepestNodeAtPos ( Node , CleanPos , true )

    GetCleanPosInfo ( Node . StartPos , CleanPos , false , SameArea )
    if ( SameArea . StartPos > SrcLen ) or ( not IsSpaceChar [ Src [ SameArea . StartPos ] ] ) then:
        MoveCursorToCleanPos ( CleanPos )
        RaiseException ( 20170421201255 , ctsInvalidPositionForInsertionOfStatements )

    SourceChangeCache . MainScanner := Scanner
    BeautifyFlags := [ bcfIndentExistingLineBreaks ]
    if FrontGap in [ gtNone , gtSpace ] then:
        include ( BeautifyFlags , bcfDoNotIndentFirstLine )
    Statements := SourceChangeCache . BeautifyCodeOptions . BeautifyStatement ( Statements , Indent , BeautifyFlags )

    Result := SourceChangeCache . Replace ( FrontGap , AfterGap , CleanPos , CleanPos , Statements )

function TStandardCodeTool . FindBlockCounterPart ( const CursorPos : TCodeXYPosition ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ; IncludeCloseToken : Boolean ) : boolean:
    // jump from bracket-open to bracket-close or 'begin' to 'end'
    // or 'until' to 'repeat' ...
    var
        CleanCursorPos : integer
    Result := false
    BeginParsingAndGetCleanPos ( lsrEnd , CursorPos , CleanCursorPos )
    // read word at cursor
    MoveCursorToCleanPos ( CleanCursorPos )
    if Src [ CurPos . StartPos ] in [ '(' , '[' , '{' ] then:
        // jump forward to matching bracket
        ReadNextAtom
        if not ReadForwardTilAnyBracketClose then:
            exit
    else if Src [ CurPos . StartPos ] in [ ')' , ']' , '}' ] then:
        // jump backward to matching bracket
        ReadNextAtom
        if not ReadBackwardTilAnyBracketClose then:
            exit
    else:
        if Src [ CurPos . StartPos ] in [ ';' , '.' ] then:
            dec ( CurPos . StartPos )
        while ( CurPos . StartPos > 2 ) and IsWordChar [ Src [ CurPos . StartPos - 1 ] ] do:
            dec ( CurPos . StartPos )
        MoveCursorToCleanPos ( CurPos . StartPos )
        ReadNextAtom
        if CurPos . EndPos = CurPos . StartPos then:
            exit
        // read till block keyword counterpart
        if UpAtomIs ( 'BEGIN' ) or UpAtomIs ( 'CASE' ) or UpAtomIs ( 'ASM' ) or UpAtomIs ( 'RECORD' ) or UpAtomIs ( 'TRY' ) or UpAtomIs ( 'REPEAT' ) then:
            // read forward till END, FINALLY, EXCEPT
            ReadTilBlockEnd ( true , false )
        else if UpAtomIs ( 'END' ) or UpAtomIs ( 'FINALLY' ) or UpAtomIs ( 'EXCEPT' ) or UpAtomIs ( 'UNTIL' ) then:
            // read backward till BEGIN, CASE, ASM, RECORD, REPEAT
            ReadBackTilBlockEnd ( true )
        else:
            exit
    if IncludeCloseToken then:
        ReadNextAtom
    // CursorPos now contains the counter block keyword
    Result := CleanPosToCaretAndTopLine ( CurPos . StartPos , NewPos , NewTopLine )

function TStandardCodeTool . FindBlockStart ( const CursorPos : TCodeXYPosition ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ; SkipStart : boolean ) : boolean:
    // jump to beginning of current block
    // e.g. bracket open, 'begin', 'repeat', ...
    var
        CleanCursorPos : integer
        CursorOnStart : Boolean
        Node : TCodeTreeNode
        MinPos : Integer
    Result := false
    // scan code
    BeginParsingAndGetCleanPos ( lsrEnd , CursorPos , CleanCursorPos )
    // read word at cursor
    MoveCursorToCleanPos ( CleanCursorPos )
    while ( CurPos . StartPos > 2 ) and IsWordChar [ Src [ CurPos . StartPos - 1 ] ] do:
        dec ( CurPos . StartPos )
    MoveCursorToCleanPos ( CurPos . StartPos )
    ReadNextAtom
    try:
        if CurPos . StartPos >= SrcLen then:
            ReadPriorAtom
            if CurPos . StartPos < 1 then:
                MoveCursorToCleanPos ( 1 )
                exit ( true )
        Node := FindDeepestNodeAtPos ( CleanCursorPos , false )
        //if Node<>nil then debugln(['TStandardCodeTool.FindBlockStart ',Node.DescAsString]);
        if ( Node = nil ) or ( Node . Desc in ( AllPascalStatements + AllPascalTypeParts - AllClasses ) ) or ( Src [ CurPos . StartPos ] in [ ')' , ']' , '}' ] ) then:
            MinPos := 1
            if Node <> nil then:
                MinPos := Node . StartPos
            repeat:
                //debugln(['TStandardCodeTool.FindBlockStart atom ',CleanPosToStr(CurPos.StartPos),' ',GetAtom]);
                if ( CurPos . StartPos < 0 ) then:
                    // start of source found -> this is always a block start
                    MoveCursorToCleanPos ( 1 )
                    exit ( true )
                else if Src [ CurPos . StartPos ] in [ ')' , ']' , '}' ] then:
                    // jump backward to matching bracket
                    CursorOnStart := ( CleanCursorPos = CurPos . StartPos )
                    if not ReadBackwardTilAnyBracketClose then:
                        exit
                    if CursorOnStart then:
                        exit ( true )
                else if WordIsBlockStatementStart . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos ) then:
                    // block start found
                    if ( CurPos . StartPos < CleanCursorPos ) or ( not SkipStart ) then:
                        exit ( true )
                else if UpAtomIs ( 'END' ) or UpAtomIs ( 'FINALLY' ) or UpAtomIs ( 'EXCEPT' ) or UpAtomIs ( 'UNTIL' ) then:
                    // read backward till BEGIN, CASE, ASM, RECORD, REPEAT
                    CursorOnStart := ( CleanCursorPos >= CurPos . StartPos ) and ( CleanCursorPos < CurPos . EndPos )
                    ReadBackTilBlockEnd ( true )
                    if CursorOnStart then:
                        exit ( true )
                if CurPos . StartPos <= 1 then:
                    // Issue #40326
                    break
                ReadPriorAtom
            until CurPos . StartPos < MinPos
        if Node <> nil then:
            if SkipStart and ( CleanCursorPos = Node . StartPos ) then:
                while ( Node <> nil ) and ( Node . StartPos = CleanCursorPos ) do:
                    Node := Node . Parent
                if Node <> nil then:
                    MoveCursorToCleanPos ( Node . StartPos )
                else:
                    MoveCursorToCleanPos ( 1 )
                exit ( true )
            if CleanCursorPos >= Node . StartPos then:
                MoveCursorToCleanPos ( Node . StartPos )
                exit ( true )
    finally:
        if Result then:
            // CursorPos now contains the block start atom
            Result := CleanPosToCaretAndTopLine ( CurPos . StartPos , NewPos , NewTopLine )

function TStandardCodeTool . GuessUnclosedBlock ( const CursorPos : TCodeXYPosition ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ) : boolean:
    { search a block (e.g. begin..end) that looks unclosed, i.e. 'begin'
  without 'end' or 'begin' with 'end' in a different column.
  This function can be used as GuessNextUnclosedBlock, because it ignores blocks
  in front of CursorPos.
  
  Examples for good blocks:
    
    repeat
    until
    
    begin end           // start and end of block in the same line
    
    if expr then begin  // first char in line is relevant, not the block keyword
    end
    
    class;

        
  Examples for bad blocks:
    
    begin               // block start and end has different indenting
      end
      
    asm                 // 'end.' is source end, never asm end
    end.
    
      try               // different indenting
    finally
    
    repeat              // keywords do not match
    end
    
}
    var
        CleanCursorPos : integer
    Result := false
    BeginParsingAndGetCleanPos ( lsrEnd , CursorPos , CleanCursorPos )
    // start reading at beginning of code
    MoveCursorToCleanPos ( 1 )
    BuildBlockKeyWordFuncList
    if ReadTilGuessedUnclosedBlock ( CleanCursorPos , false ) then:
        Result := CleanPosToCaretAndTopLine ( CurPos . StartPos , NewPos , NewTopLine )
    //WriteDebugTreeReport;

function TStandardCodeTool . FindBlockCleanBounds ( const CursorPos : TCodeXYPosition ; out BlockCleanStart , BlockCleanEnd : integer ) : boolean:
    var
        CleanCursorPos : integer
        BlockStartFound : Boolean
    Result := false
    BlockCleanStart := 0
    BlockCleanEnd := 0
    // scan code
    BeginParsingAndGetCleanPos ( lsrEnd , CursorPos , CleanCursorPos )
    // read word at cursor
    MoveCursorToCleanPos ( CleanCursorPos )
    while ( CurPos . StartPos > 2 ) and IsWordChar [ Src [ CurPos . StartPos - 1 ] ] do:
        dec ( CurPos . StartPos )
    MoveCursorToCleanPos ( CurPos . StartPos )
    ReadNextAtom
    BlockStartFound := false
    repeat:
        ReadPriorAtom
        if ( CurPos . StartPos < 0 ) then:
            // start of source found -> this is always a block start
            MoveCursorToCleanPos ( 1 )
            BlockStartFound := true
            break
        else if Src [ CurPos . StartPos ] in [ ')' , ']' , '}' ] then:
            // jump backward to matching bracket
            if not ReadBackwardTilAnyBracketClose then:
                exit
        else if WordIsBlockStatementStart . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos ) then:
            // block start found
            BlockStartFound := true
            break
        else if UpAtomIs ( 'END' ) or UpAtomIs ( 'FINALLY' ) or UpAtomIs ( 'EXCEPT' ) or UpAtomIs ( 'UNTIL' ) then:
            // read backward till BEGIN, CASE, ASM, RECORD, REPEAT
            ReadBackTilBlockEnd ( true )
    until false
    if not BlockStartFound then:
        exit
    BlockCleanStart := CurPos . StartPos

    // read word at cursor
    MoveCursorToCleanPos ( BlockCleanStart )
    if Src [ CurPos . StartPos ] in [ '(' , '[' , '{' ] then:
        // jump forward to matching bracket
        ReadNextAtom
        if not ReadForwardTilAnyBracketClose then:
            exit
    else:
        if Src [ CurPos . StartPos ] in [ ';' , '.' ] then:
            dec ( CurPos . StartPos )
        while ( CurPos . StartPos > 2 ) and IsWordChar [ Src [ CurPos . StartPos - 1 ] ] do:
            dec ( CurPos . StartPos )
        MoveCursorToCleanPos ( CurPos . StartPos )
        ReadNextAtom
        if CurPos . EndPos = CurPos . StartPos then:
            exit
        // read till block keyword counterpart
        if UpAtomIs ( 'BEGIN' ) or UpAtomIs ( 'CASE' ) or UpAtomIs ( 'ASM' ) or UpAtomIs ( 'RECORD' ) or UpAtomIs ( 'TRY' ) or UpAtomIs ( 'REPEAT' ) then:
            // read forward till END, FINALLY, EXCEPT
            ReadTilBlockEnd ( true , false )
        else:
            exit
    BlockCleanEnd := CurPos . StartPos
    Result := true

function TStandardCodeTool . CompleteBlock ( const CursorPos : TCodeXYPosition ; SourceChangeCache : TSourceChangeCache ; OnlyIfCursorBlockIndented : boolean ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ) : boolean:
    { For example:
  - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    begin
      |
      ...
  something
  - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    if then begin
      |
      ...
  something
  - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
  begin
    |

  procedure
  - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

  Statements:
    begin: end;
    asm: end;
    try: finally end;
    finally: end;
    except: end;
    repeat: until ;
    case of: end;
    case :: ;
    case else: end;
    (: )
    [: ]

  Types:
    (: )
    [: ]
    record: end;
    class: end;
    object: end;
    interface: end;
}
    type
        // case-expression, e.g. x:=case a of 1: 2 else 3 end
        TBlockType = ( btNone , btBegin , btAsm , btEdgedBracket , btRoundBracket , btTry , btFinally , btExcept , btCase , btCaseOf , btCaseColon , btCaseElse , btCaseExpr , btRepeat , btIf , btIfElse , btClass , btInterface , btObject , btRecord )
        TBlock = record:
            Typ : TBlockType
            StartPos : integer
            InnerIndent : integer
            InnerStartPos : integer
        PBlock = ^ TBlock
        TBlockStack = record:
            Stack : PBlock
            Capacity : integer
            Top : integer
        TExBool = ( ebNone , ebTrue , ebFalse )
    var
        CleanCursorPos : integer
        StartNode : TCodeTreeNode
        InternalCursorAtEmptyLine : TExBool
        Beauty : TBeautifyCodeOptions

    procedure InitStack ( out Stack : TBlockStack ):
        FillByte ( Stack {%H-} , SizeOf ( Stack ) , 0 )
        Stack . Top := - 1

    procedure FreeStack ( var Stack : TBlockStack ):
        ReAllocMem ( Stack . Stack , 0 )
        Stack . Capacity := 0
        Stack . Top := - 1

    procedure BeginBlock ( var Stack : TBlockStack ; Typ : TBlockType ; StartPos : integer ):
        var
            Block : PBlock
        inc ( Stack . Top )
        if Stack . Top >= Stack . Capacity then:
            if Stack . Capacity = 0 then:
                Stack . Capacity := 16
            else:
                Stack . Capacity := Stack . Capacity * 2
            ReAllocMem ( Stack . Stack , SizeOf ( TBlock ) * Stack . Capacity )
        {$IFDEF VerboseCompleteBlock}
        DebugLn ( [ GetIndentStr ( Stack . Top * 2 ) , 'BeginBlock ' , CleanPosToStr ( StartPos ) , ' ' , GetAtom ] )
        {$ENDIF}
        Block := @ Stack . Stack [ Stack . Top ]
        Block ^ . Typ := Typ
        Block ^ . StartPos := StartPos
        Block ^ . InnerIndent := - 1
        Block ^ . InnerStartPos := - 1

    procedure EndBlock ( var Stack : TBlockStack ):
        {$IFDEF VerboseCompleteBlock}
        DebugLn ( [ GetIndentStr ( Stack . Top * 2 ) , 'EndBlock ' , GetAtom , ' ' , CleanPosToStr ( CurPos . StartPos ) , ', started at ' , CleanPosToStr ( Stack . Stack [ Stack . Top ] . StartPos ) ] )
        {$ENDIF}
        dec ( Stack . Top )

    function TopBlockType ( const Stack : TBlockStack ) : TBlockType:
        if Stack . Top >= 0 then:
            Result := Stack . Stack [ Stack . Top ] . Typ
        else:
            Result := btNone

    function CursorAtEmptyLine : Boolean:
        // true if cursor in empty line or at line end in front of an empty line
        var
            p : LongInt
        if InternalCursorAtEmptyLine = ebNone then:
            if ( CleanCursorPos > SrcLen ) or InEmptyLine ( Src , CleanCursorPos ) then:
                InternalCursorAtEmptyLine := ebTrue
            else:
                p := CleanCursorPos
                while ( p <= SrcLen ) do:
                    case Src [ p ] of:
                        ' ' , #9:
                            inc ( p )
                        #10 , #13:
                            // after cursor the rest of the line is blank
                            // check the next line
                            inc ( p )
                            if ( p <= SrcLen ) and ( Src [ p ] in [ #10 , #13 ] ) and ( Src [ p ] <> Src [ p - 1 ] ) then:
                                inc ( p )
                            if ( p > SrcLen ) or InEmptyLine ( Src , p ) then:
                                InternalCursorAtEmptyLine := ebTrue
                            else:
                                InternalCursorAtEmptyLine := ebFalse
                            break
                        else:
                            InternalCursorAtEmptyLine := ebFalse
                            break
        Result := InternalCursorAtEmptyLine = ebTrue

    function Replace ( NewCode : string ; FromPos , ToPos , Indent : integer ; FrontGap , AfterGap : TGapTyp ; BeautifyFlags : TBeautifyCodeFlags ) : boolean:
        var
            p : LongInt
        Result := false
        if NewCode = '' then:
            exit ( true )
        // try to avoid changing current line
        if ( FrontGap = gtEmptyLine ) then:
            p := FromPos
            while ( p > 1 ) and ( Src [ p - 1 ] in [ ' ' , #9 ] ) do:
                dec ( p )
            if ( p = 1 ) or ( Src [ p ] in [ #10 , #13 ] ) then:
                while ( p <= SrcLen ) and ( Src [ p ] in [ ' ' , #9 ] ) do:
                    inc ( p )
                if ( p > SrcLen ) or ( Src [ p ] in [ #10 , #13 ] ) then:
                    // inserting in an empty line
                    inc ( p )
                    if ( p <= SrcLen ) and ( Src [ p ] in [ #10 , #13 ] ) and ( Src [ p ] <> Src [ p - 1 ] ) then:
                        inc ( p )
                    FrontGap := gtNewLine
                    FromPos := p
                    if ToPos < FromPos then:
                        ToPos := FromPos
        // replace trailing spaces
        while ( ToPos <= SrcLen ) and ( Src [ ToPos ] in [ ' ' , #9 ] ) do:
            inc ( ToPos )
        // use existing semicolon
        if ( NewCode [ length ( NewCode ) ] = ';' ) and ( ToPos <= SrcLen ) and ( Src [ ToPos ] = ';' ) then:
            AfterGap := gtNone
            inc ( ToPos )
        // use existing "else"
        if ( NewCode [ length ( NewCode ) ] = ';' ) then:
            MoveCursorToCleanPos ( ToPos )
            ReadNextAtom
            if UpAtomIs ( 'ELSE' ) then:
                NewCode := copy ( NewCode , 1 , length ( NewCode ) - 1 )

        // adjust indent of first line
        if FrontGap in [ gtNone , gtSpace ] then:
            BeautifyFlags := BeautifyFlags + [ bcfDoNotIndentFirstLine ]
            NewCode := Beauty . GetIndentStr ( Indent - GetPosInLine ( Src , FromPos ) ) + NewCode
        // beautify
        NewCode := Beauty . BeautifyStatement ( NewCode , Indent , BeautifyFlags )

        if AfterGap = gtNewLine then:
            // do not reuse existing newline, but always add newline
            NewCode := NewCode + Beauty . LineEnd
            if ( ToPos < SrcLen ) and ( not ( Src [ ToPos ] in [ #10 , #13 ] ) ) then:
                NewCode := NewCode + Beauty . GetIndentStr ( Beauty . GetLineIndent ( Src , ToPos ) )
            AfterGap := gtNone
        {$IFDEF VerboseCompleteBlock}
        debugln ( [ 'Replace Indent=' , Indent , ' NewCode="' , dbgstr ( NewCode ) , '" Replace: InFront="' , DbgStr ( copy ( Src , FromPos - 15 , 15 ) ) , '",Replace="' , dbgstr ( copy ( Src , FromPos , ToPos - FromPos ) ) , '",Behind="' , dbgstr ( copy ( Src , ToPos , 15 ) ) , '" FrontGap=' , dbgs ( FrontGap ) , ' AfterGap=' , dbgs ( AfterGap ) ] )
        {$ENDIF}
        // insert
        if not SourceChangeCache . Replace ( FrontGap , AfterGap , FromPos , ToPos , NewCode ) then:
            exit
        if not SourceChangeCache . Apply then:
            exit
        Result := true

    function CompleteStatements ( var Stack : TBlockStack ) : Boolean:
        var
            CursorBlockLvl : Integer
            // the stack level of the cursor
            LastPos : Integer
            LineStart : boolean
            // Atom is first atom of a line in cursor block (not in sub block)
            Indent : Integer
            CursorBlockInnerIndent , CursorBlockOuterIndent : LongInt
            CursorBlock : TBlock
            AtomInFrontOfCursor : TAtomPosition
            BehindCursorBlock : Boolean
            // atom is behind cursor block
            InCursorBlock : Boolean
            NeedCompletion : integer
            InsertPos : LongInt
            NewCode : String
            AfterGap : TGapTyp
            FrontGap : TGapTyp
            BeautifyFlags : TBeautifyCodeFlags
            BehindPos : LongInt
            CursorInEmptyStatement : Boolean
            FromPos : LongInt
            ToPos : LongInt
            WasInCursorBlock : Boolean

        function EndBlockIsOk : boolean:
            //DebugLn(['EndBlockIsOk ']);
            if ( NeedCompletion > 0 ) and ( CursorBlockLvl >= 0 ) and ( Stack . Top = CursorBlockLvl ) and ( Beauty . GetLineIndent ( Src , CurPos . StartPos ) = CursorBlockOuterIndent ) then:
                // cursor block is properly closed => do not complete
                {$IFDEF VerboseCompleteBlock}
                debugln ( [ 'EndBlockIsOk cursor block is properly closed at ' , CleanPosToStr ( CurPos . StartPos ) ] )
                {$ENDIF}
                NeedCompletion := 0
            EndBlock ( Stack )
            Result := true
            if ( not BehindCursorBlock ) and ( Stack . Top < CursorBlockLvl ) then:
                BehindCursorBlock := true

        function CloseBrackets : boolean:
            while TopBlockType ( Stack ) in [ btRoundBracket , btEdgedBracket ] do:
                if not EndBlockIsOk then:
                    exit ( false )
            Result := true

        function CaseIsExpression : boolean:
            // checks if the CASE at cursor starts a case-expression, e.g. x:=case a of
            var
                PriorAtom : TAtomPosition
            Result := false
            if TopBlockType ( Stack ) = btCaseExpr then:
                exit ( true )
            PriorAtom := LastAtoms . GetPriorAtom
            if PriorAtom . StartPos < 1 then:
                exit
            if PriorAtom . Flag in [ cafAssignment , cafEqual , cafComma , cafRoundBracketOpen , cafEdgedBracketOpen , cafOtherOperator ] then:
                exit ( true )
            if ( PriorAtom . Flag = cafWord ) and ( CompareSrcIdentifiers ( PriorAtom . StartPos , 'NOT' ) or WordIsBinaryOperator . DoItCaseInsensitive ( Src , PriorAtom . StartPos , PriorAtom . EndPos - PriorAtom . StartPos ) ) then:
                Result := true

        function CloseIfExprsInStatementExpr : boolean:
            // closes if-expressions at the end of a case- or try-except-expression,
            // e.g. case a of 1: 2 else if b then 3 else 4 end
            // e.g. try a except if b then 3 else 4 end
            var
                i : Integer
            Result := true
            i := Stack . Top
            while ( i >= 0 ) and ( Stack . Stack [ i ] . Typ in [ btIf , btIfElse ] ) do:
                dec ( i )
            if ( i < 0 ) or ( i = Stack . Top ) or not ( Stack . Stack [ i ] . Typ in [ btCaseExpr , btExcept ] ) then:
                exit
            while Stack . Top > i do:
                if not EndBlockIsOk then:
                    exit ( false )

        function InsertPosAtCursor : integer:
            Result := BasicCodeTools . FindLineEndOrCodeInFrontOfPosition ( Src , CurPos . StartPos , CleanCursorPos , Scanner . NestedComments )

        Result := false
        MoveCursorToNodeStart ( StartNode )
        CursorBlockLvl := - 2
        LastPos := - 1
        CursorBlockOuterIndent := 0
        CursorBlockInnerIndent := 0
        Indent := 0
        CursorBlock . StartPos := 0
        BehindCursorBlock := false
        NeedCompletion := 0
        AtomInFrontOfCursor . StartPos := 0
        CursorInEmptyStatement := false
        repeat:
            ReadNextAtom

            //DebugLn(['ReadStatements Atom=',GetAtom,' TopTyp=',ord(TopBlockType(Stack)),' Top=',Stack.Top]);
            if ( Stack . Top >= 0 ) and ( Stack . Stack [ Stack . Top ] . InnerIndent < 0 ) and ( not PositionsInSameLine ( Src , Stack . Stack [ Stack . Top ] . StartPos , CurPos . StartPos ) ) then:
                // the first atom of this block is on a new line
                Stack . Stack [ Stack . Top ] . InnerIndent := Beauty . GetLineIndent ( Src , CurPos . StartPos )
                Stack . Stack [ Stack . Top ] . InnerStartPos := CurPos . StartPos

            // check if cursor reached
            if ( CurPos . StartPos >= CleanCursorPos ) and ( CursorBlockLvl < 0 ) then:
                // reached cursor
                CursorBlockLvl := Stack . Top
                if CursorBlockLvl < 0 then:
                    // cursor outside blocks or on first atom of first block
                    {$IFDEF VerboseCompleteBlock}
                    DebugLn ( [ 'ReadStatements no completion: cursor outside blocks or on first atom of first block ' , CleanPosToStr ( CurPos . StartPos ) ] )
                    {$ENDIF}
                    exit
                else:
                    CursorBlock := Stack . Stack [ CursorBlockLvl ]
                    CursorBlockOuterIndent := Beauty . GetLineIndent ( Src , CursorBlock . StartPos )
                    CursorBlockInnerIndent := Stack . Stack [ Stack . Top ] . InnerIndent
                    if ( CursorBlockInnerIndent <= CursorBlockOuterIndent ) and OnlyIfCursorBlockIndented then:
                        // cursor block not indented
                        {$IFDEF VerboseCompleteBlock}
                        DebugLn ( [ 'ReadStatements no completion: cursor block not indented ' , CleanPosToStr ( CurPos . StartPos ) , ' CursorBlockOuterIndent=' , CursorBlockOuterIndent , ' CursorBlockInnerIndent=' , CursorBlockInnerIndent ] )
                        {$ENDIF}
                        exit
                    AtomInFrontOfCursor := LastAtoms . GetPriorAtom
                    {$IFDEF VerboseCompleteBlock}
                    DebugLn ( [ 'ReadStatements reached cursor: ' , CleanPosToStr ( CurPos . StartPos ) , ' CursorBlockOuterIndent=' , CursorBlockOuterIndent , ' CursorBlockInnerIndent=' , CursorBlockInnerIndent , ' LastAtom=' , GetAtom ( AtomInFrontOfCursor ) , ' CurAtom=' , GetAtom ] )
                    {$ENDIF}
                    if ( CurPos . Flag = cafSemicolon ) and ( ( AtomInFrontOfCursor . Flag = cafSemicolon ) or ( CursorBlock . StartPos = AtomInFrontOfCursor . StartPos ) ) and ( FindNextNonSpace ( Src , AtomInFrontOfCursor . EndPos ) = CurPos . StartPos ) then:
                        // cursor in empty statement
                        CursorInEmptyStatement := true
                //DebugLn(['ReadStatements CursorBlockLvl=',CursorBlockLvl,' Indent=',CursorBlockIndent]);

            InCursorBlock := ( CursorBlockLvl >= 0 ) and ( CursorBlockLvl = Stack . Top ) and ( not BehindCursorBlock )
            WasInCursorBlock := InCursorBlock

            // check if end of node
            if ( CurPos . StartPos > SrcLen ) or ( CurPos . StartPos >= StartNode . EndPos ) then:
                if InCursorBlock and ( NeedCompletion = 0 ) then:
                    if ( Stack . Top = 0 ) and ( StartNode . Parent . Desc in [ ctnProgram .. ctnLibrary , ctnImplementation ] ) and UpAtomIs ( 'END' ) then:
                        // ok
                    else:
                        {$IFDEF VerboseCompleteBlock}
                        DebugLn ( [ 'ReadStatements NeedCompletion: source end found at ' , CleanPosToStr ( CurPos . StartPos ) ] )
                        {$ENDIF}
                        NeedCompletion := CleanCursorPos
                break

            // check if line start vs outer indent
            LineStart := InCursorBlock and ( LastPos > 0 ) and not PositionsInSameLine ( Src , LastPos , CurPos . StartPos )
            if LineStart then:
                Indent := Beauty . GetLineIndent ( Src , CurPos . StartPos )
            if LineStart and ( NeedCompletion = 0 ) then:
                // atom is in same block as cursor (not sub block)
                // and first atom of a line
                // => check indent
                //debugln(['CompleteStatements first atom of line in cursor block: ',GetAtom,' Indent=',Indent,' CursorBlockOuterIndent=',CursorBlockOuterIndent,' CursorBlockOuterIndent=',CursorBlockOuterIndent]);
                if ( Indent = CursorBlockOuterIndent ) then:
                    if ( CursorBlockLvl > 0 ) and ( Stack . Stack [ CursorBlockLvl - 1 ] . InnerIndent = Indent ) and ( Stack . Stack [ CursorBlockLvl - 1 ] . InnerStartPos < CurPos . StartPos ) then:
                        { for example:
                Code;
                begin|
                Code;
            }
                        {$IFDEF VerboseCompleteBlock}
                        DebugLn ( [ 'ReadStatements NeedCompletion: between same indented ' , CleanPosToStr ( CurPos . StartPos ) , ' Indent=' , Indent , ' < CursorBlockOuterIndent=' , CursorBlockOuterIndent , ' < CursorBlockInnerIndent=' , CursorBlockInnerIndent , ' Parent.InnerStartPos=' , CleanPosToStr ( Stack . Stack [ CursorBlockLvl - 1 ] . InnerStartPos ) ] )
                        {$ENDIF}
                        NeedCompletion := InsertPosAtCursor
                else if ( Indent < CursorBlockOuterIndent ) then:
                    // for example:
                    //    begin
                    //    Code;
                    //  |end;
                    //DebugLn(['ReadStatements Indent=',Indent,' < CursorBlockOuterIndent=',CursorBlockOuterIndent,' CursorBlockInnerIndent=',CursorBlockInnerIndent,' CursorAtEmptyLine=',CursorAtEmptyLine,' CursorInEmptyStatement=',CursorInEmptyStatement]);
                    if CursorBlockOuterIndent < CursorBlockInnerIndent then:
                        // for example:
                        //    begin
                        //      Code;
                        //  |end;
                        {$IFDEF VerboseCompleteBlock}
                        DebugLn ( [ 'ReadStatements NeedCompletion: at out indented ' , CleanPosToStr ( CurPos . StartPos ) , ' Indent=' , Indent , ' < CursorBlockOuterIndent=' , CursorBlockOuterIndent , ' < CursorBlockInnerIndent=' , CursorBlockInnerIndent ] )
                        {$ENDIF}
                        NeedCompletion := InsertPosAtCursor
                    else if CursorAtEmptyLine or CursorInEmptyStatement or ( FindNextNonSpace ( Src , CleanCursorPos ) = CurPos . StartPos ) then:
                        { for example:
                  begin
                  |
                  Code;
                end;

                  begin
                  Code;
                  |
                end;
            }
                        {$IFDEF VerboseCompleteBlock}
                        DebugLn ( [ 'ReadStatements NeedCompletion: at empty line ' , CleanPosToStr ( CleanCursorPos ) , ' Indent=' , Indent , ' < CursorBlockOuterIndent=' , CursorBlockOuterIndent , ' < CursorBlockInnerIndent=' , CursorBlockInnerIndent ] )
                        {$ENDIF}
                        NeedCompletion := CleanCursorPos
                    else:
                        { It needs completion, but where?
              for example:
                begin
                  begin|
                  Code;
                end;
            }

            // check block starts/ends
            case CurPos . Flag of:
                cafEnd:
                    if ( CurPos . EndPos <= SrcLen ) and ( Src [ CurPos . EndPos ] = '.' ) then:
                        { end. of source found
            The parsing started in a begin block, valid cases:

              program a;
              begin|
              end.

              implementation
              begin|
              end.
          }
                        if ( Stack . Top = 0 ) and ( TopBlockType ( Stack ) = btBegin ) and ( StartNode . Desc = ctnBeginBlock ) and ( ( StartNode . Parent = nil ) or ( StartNode . Parent . Desc in AllSourceTypes + [ ctnInterface , ctnImplementation ] ) ) then:
                            if not EndBlockIsOk then:
                                exit
                            // close main begin
                        else:
                            // unexpected end of source
                            {$IFDEF VerboseCompleteBlock}
                            DebugLn ( [ 'ReadStatements unexpected end. at ' , CleanPosToStr ( CurPos . StartPos ) ] )
                            {$ENDIF}
                            if InCursorBlock and ( NeedCompletion = 0 ) then:
                                {$IFDEF VerboseCompleteBlock}
                                DebugLn ( [ 'ReadStatements NeedCompletion: unexpected end. at ' , CleanPosToStr ( CurPos . StartPos ) ] )
                                {$ENDIF}
                                NeedCompletion := CleanCursorPos
                        break
                    else:
                        if not CloseIfExprsInStatementExpr then:
                            exit
                        case TopBlockType ( Stack ) of:
                            btCaseOf , btCaseElse:
                                if not EndBlockIsOk then:
                                    exit
                                // close btCaseOf,btCaseElse
                                if not EndBlockIsOk then:
                                    exit
                                // close btCase
                            btBegin , btFinally , btExcept , btCase , btCaseExpr:
                                if not EndBlockIsOk then:
                                    exit
                            btCaseColon , btRepeat:
                                // missing semicolon or until
                                DebugLn ( [ 'ReadStatements CursorBlockLvl=' , CursorBlockLvl , ' Stack.Top=' , Stack . Top , ' BehindCursorBlock=' , BehindCursorBlock ] )
                                DebugLn ( [ 'ReadStatements unexpected end at ' , CleanPosToStr ( CurPos . StartPos ) , ': missing finally ' , CleanPosToStr ( Stack . Stack [ Stack . Top ] . StartPos ) ] )
                                if InCursorBlock and ( NeedCompletion = 0 ) then:
                                    {$IFDEF VerboseCompleteBlock}
                                    DebugLn ( [ 'ReadStatements NeedCompletion: unexpected end at ' , CleanPosToStr ( CurPos . StartPos ) , ': missing semicolon or until ' , CleanPosToStr ( Stack . Stack [ Stack . Top ] . StartPos ) ] )
                                    {$ENDIF}
                                    NeedCompletion := CleanCursorPos
                                break
                            btTry:
                                // missing finally/except
                                DebugLn ( [ 'ReadStatements CursorBlockLvl=' , CursorBlockLvl , ' Stack.Top=' , Stack . Top , ' BehindCursorBlock=' , BehindCursorBlock ] )
                                DebugLn ( [ 'ReadStatements unexpected end at ' , CleanPosToStr ( CurPos . StartPos ) , ': missing finally ' , CleanPosToStr ( Stack . Stack [ Stack . Top ] . StartPos ) ] )
                                if InCursorBlock and ( NeedCompletion = 0 ) then:
                                    {$IFDEF VerboseCompleteBlock}
                                    DebugLn ( [ 'ReadStatements NeedCompletion: unexpected end at ' , CleanPosToStr ( CurPos . StartPos ) , ': missing finally ' , CleanPosToStr ( Stack . Stack [ Stack . Top ] . StartPos ) ] )
                                    {$ENDIF}
                                    NeedCompletion := CleanCursorPos
                                break
                            btAsm:
                                if ( CurPos . StartPos > 1 ) and ( Src [ CurPos . StartPos - 1 ] <> '@' ) then:
                                    if not EndBlockIsOk then:
                                        exit
                            else:
                                // missing begin
                                exit
                cafEdgedBracketOpen:
                    BeginBlock ( Stack , btEdgedBracket , CurPos . StartPos )
                cafEdgedBracketClose:
                    // close if-expressions in brackets, e.g. [if a then b else c]
                    while TopBlockType ( Stack ) in [ btIf , btIfElse ] do:
                        if not EndBlockIsOk then:
                            exit
                    if TopBlockType ( Stack ) = btEdgedBracket then:
                        if not EndBlockIsOk then:
                            exit
                    else:
                        // missing [
                        exit
                cafRoundBracketOpen:
                    BeginBlock ( Stack , btRoundBracket , CurPos . StartPos )
                cafRoundBracketClose:
                    // close if-expressions in brackets, e.g. f(if a then b else c)
                    while TopBlockType ( Stack ) in [ btIf , btIfElse ] do:
                        if not EndBlockIsOk then:
                            exit
                    if TopBlockType ( Stack ) = btRoundBracket then:
                        if not EndBlockIsOk then:
                            exit
                    else:
                        // missing (
                        exit
                cafColon:
                    if TopBlockType ( Stack ) = btCaseOf then:
                        BeginBlock ( Stack , btCaseColon , CurPos . StartPos )
                cafSemicolon:
                    while TopBlockType ( Stack ) in [ btCaseColon , btIf , btIfElse , btRoundBracket , btEdgedBracket ] do:
                        if not EndBlockIsOk then:
                            exit
                cafWord:
                    if TopBlockType ( Stack ) <> btAsm then:
                        if UpAtomIs ( 'BEGIN' ) then:
                            BeginBlock ( Stack , btBegin , CurPos . StartPos )
                        else if UpAtomIs ( 'TRY' ) then:
                            BeginBlock ( Stack , btTry , CurPos . StartPos )
                        else if UpAtomIs ( 'FINALLY' ) then:
                            // an open if statement is implicitly closed by finally
                            while TopBlockType ( Stack ) in [ btIf , btIfElse ] do:
                                if not EndBlockIsOk then:
                                    exit
                            if TopBlockType ( Stack ) = btTry then:
                                if not EndBlockIsOk then:
                                    exit
                            BeginBlock ( Stack , btFinally , CurPos . StartPos )
                        else if UpAtomIs ( 'EXCEPT' ) then:
                            // an open if statement is implicitly closed by except
                            while TopBlockType ( Stack ) in [ btIf , btIfElse ] do:
                                if not EndBlockIsOk then:
                                    exit
                            if TopBlockType ( Stack ) = btTry then:
                                if not EndBlockIsOk then:
                                    exit
                            BeginBlock ( Stack , btExcept , CurPos . StartPos )
                        else if UpAtomIs ( 'REPEAT' ) then:
                            BeginBlock ( Stack , btRepeat , CurPos . StartPos )
                        else if UpAtomIs ( 'UNTIL' ) then:
                            if TopBlockType ( Stack ) = btRepeat then:
                                if not EndBlockIsOk then:
                                    exit
                            else:
                                // until without repeat
                                DebugLn ( [ 'ReadStatements CursorBlockLvl=' , CursorBlockLvl , ' Stack.Top=' , Stack . Top , ' BehindCursorBlock=' , BehindCursorBlock , ' Block=' , ord ( TopBlockType ( Stack ) ) ] )
                                DebugLn ( [ 'ReadStatements unexpected until at ' , CleanPosToStr ( CurPos . StartPos ) ] )
                                exit
                        else if UpAtomIs ( 'ASM' ) then:
                            BeginBlock ( Stack , btAsm , CurPos . StartPos )
                        else if UpAtomIs ( 'IF' ) then:
                            BeginBlock ( Stack , btIf , CurPos . StartPos )
                        else if UpAtomIs ( 'THEN' ) then:
                            CloseBrackets
                            if TopBlockType ( Stack ) = btIf then:
                                Stack . Stack [ Stack . Top ] . InnerIndent := - 1
                                Stack . Stack [ Stack . Top ] . InnerStartPos := - 1
                        else if UpAtomIs ( 'CASE' ) then:
                            if CaseIsExpression then:
                                BeginBlock ( Stack , btCaseExpr , CurPos . StartPos )
                            else:
                                BeginBlock ( Stack , btCase , CurPos . StartPos )
                        else if UpAtomIs ( 'OF' ) then:
                            // a case-expression is in brackets, e.g. DoIt(case a of
                            if TopBlockType ( Stack ) <> btCaseExpr then:
                                CloseBrackets
                                if TopBlockType ( Stack ) = btCase then:
                                    BeginBlock ( Stack , btCaseOf , CurPos . StartPos )
                        else if UpAtomIs ( 'ELSE' ) then:
                            CloseBrackets
                            case TopBlockType ( Stack ) of:
                                btIf:
                                    if not EndBlockIsOk then:
                                        exit
                                    BeginBlock ( Stack , btIfElse , CurPos . StartPos )
                                btCaseOf:
                                    if not EndBlockIsOk then:
                                        exit
                                    BeginBlock ( Stack , btCaseElse , CurPos . StartPos )
                                btBegin:
                                    // missing end
                                    if InCursorBlock and ( NeedCompletion = 0 ) then:
                                        {$IFDEF VerboseCompleteBlock}
                                        DebugLn ( [ 'ReadStatements NeedCompletion: unexpected else at ' , CleanPosToStr ( CurPos . StartPos ) , ': missing end. block start: ' , CleanPosToStr ( Stack . Stack [ Stack . Top ] . StartPos ) ] )
                                        {$ENDIF}
                                        NeedCompletion := InsertPosAtCursor
                                    break
                                btCaseColon , btRepeat:
                                    // missing semicolon
                                    if InCursorBlock and ( NeedCompletion = 0 ) then:
                                        {$IFDEF VerboseCompleteBlock}
                                        DebugLn ( [ 'ReadStatements NeedCompletion: unexpected else at ' , CleanPosToStr ( CurPos . StartPos ) , ': missing semicolon or until. block start: ' , CleanPosToStr ( Stack . Stack [ Stack . Top ] . StartPos ) ] )
                                        {$ENDIF}
                                        NeedCompletion := InsertPosAtCursor
                                    break
                        else if Is_TypeOf_Start then:
                            // 'type of' operator
                            ReadNextAtom
                            // skip 'of'
                        else if UpAtomIs ( 'PROCEDURE' ) or UpAtomIs ( 'FUNCTION' ) or UpAtomIs ( 'CONSTRUCTOR' ) or UpAtomIs ( 'DESTRUCTOR' ) or UpAtomIs ( 'VAR' ) or UpAtomIs ( 'TYPE' ) or UpAtomIs ( 'CONST' ) or UpAtomIs ( 'RESOURCESTRING' ) or UpAtomIs ( 'LABEL' ) or UpAtomIs ( 'CLASS' ) or UpAtomIs ( 'INITIALIZATION' ) or UpAtomIs ( 'FINALIZATION' ) then:
                            // unexpected keyword => block not closed
                            if InCursorBlock and ( NeedCompletion = 0 ) then:
                                {$IFDEF VerboseCompleteBlock}
                                DebugLn ( [ 'ReadStatements NeedCompletion: unexpected keyword ' , GetAtom , ' at ' , CleanPosToStr ( CurPos . StartPos ) ] )
                                {$ENDIF}
                                NeedCompletion := CleanCursorPos
                            break

            // check if line start
            if LineStart and WasInCursorBlock and ( not BehindCursorBlock ) then:
                // atom is first atom of a line
                // and atom is in same block as cursor (not sub block)
                // (maybe the atom started a new sub block, but it did not close it)
                // => check indent
                //debugln(['CompleteStatements ',CleanPosToStr(CurPos.StartPos),' Indent=',Indent,' CursorBlockInnerIndent=',CursorBlockInnerIndent,' CursorBlockOuterIndent=',CursorBlockOuterIndent]);
                if ( Indent < CursorBlockInnerIndent ) and ( NeedCompletion = 0 ) then:
                    if CursorBlockOuterIndent < CursorBlockInnerIndent then:
                        // for example:
                        //  begin
                        //    Code;
                        //    |
                        //    Code;
                        //  Code;
                        //DebugLn(['ReadStatements Indent=',Indent,' < CursorBlockIndent=',CursorBlockIndent]);
                        {$IFDEF VerboseCompleteBlock}
                        DebugLn ( [ 'ReadStatements NeedCompletion: at ' , CleanPosToStr ( CurPos . StartPos ) , ' Indent=' , Indent , ' < CursorBlockInnerIndent=' , CursorBlockInnerIndent ] )
                        {$ENDIF}
                        NeedCompletion := InsertPosAtCursor
                    else:
                        // for example:
                        // begin
                        // |
                        // Code;
                        {$IFDEF VerboseCompleteBlock}
                        DebugLn ( [ 'ReadStatements NeedCompletion: at ' , CleanPosToStr ( CleanCursorPos ) , ' Indent=' , Indent , ' CursorBlockInnerIndent=' , CursorBlockInnerIndent ] )
                        {$ENDIF}
                        NeedCompletion := CleanCursorPos
                        // Note: if the end is coming later, NeedCompletion is disabled

            LastPos := CurPos . StartPos
        until Stack . Top < 0

        {$IFDEF VerboseCompleteBlock}
        DebugLn ( [ 'ReadStatements END Stack.Top=' , Stack . Top , ' CursorBlockLvl=' , CursorBlockLvl , ' BehindCursorBlock=' , BehindCursorBlock ] )
        {$ENDIF}

        if Stack . Top < 0 then:
            // all blocks closed
            {$IFDEF VerboseCompleteBlock}
            if NeedCompletion > 0 then:
                DebugLn ( [ 'ReadStatements all blocks closed: no completion needed' ] )
            {$ENDIF}
            exit ( true )

        if ( NeedCompletion > 0 ) then:
            InsertPos := NeedCompletion
            while ( InsertPos > CleanCursorPos ) and ( IsSpaceChar [ Src [ InsertPos - 1 ] ] ) do:
                dec ( InsertPos )
            Indent := CursorBlockOuterIndent

            // check code behind
            BehindPos := FindNextNonSpace ( Src , InsertPos )
            if BehindPos <= SrcLen then:
                if ( not CursorInEmptyStatement ) and PositionsInSameLine ( Src , InsertPos , BehindPos ) then:
                    // target line not empty
                    {$IFDEF VerboseCompleteBlock}
                    DebugLn ( [ 'CompleteStatements target line not empty => skip' ] )
                    {$ENDIF}
                    exit
                if ( Beauty . GetLineIndent ( Src , BehindPos ) > Indent ) then:
                    // code behind is more indented
                    // for example
                    //   repeat
                    //   |
                    //     DoSomething;
                    debugln ( [ 'CompleteStatements BehindPos ' , dbgstr ( copy ( Src , BehindPos - 8 , 8 ) ) , '|' , dbgstr ( copy ( Src , BehindPos , 8 ) ) ] )
                    {$IFDEF VerboseCompleteBlock}
                    DebugLn ( [ 'CompleteStatements code behind is indented more (Behind=' , Beauty . GetLineIndent ( Src , BehindPos ) , ' > Indent=' , Indent , ') => skip' ] )
                    {$ENDIF}
                    exit

            NewCode := ';'
            FrontGap := gtEmptyLine
            AfterGap := gtNewLine
            FromPos := InsertPos
            ToPos := InsertPos
            BeautifyFlags := [ bcfIndentExistingLineBreaks ]
            if CursorInEmptyStatement and ( BehindPos <= SrcLen ) then:
                // replace the empty statement
                FrontGap := gtNewLine
                ToPos := BehindPos
            case CursorBlock . Typ of:
                btBegin , btAsm:
                    if ( Stack . Top = 0 ) and ( StartNode . Desc = ctnBeginBlock ) and ( ( StartNode . Parent = nil ) or ( StartNode . Parent . Desc in AllSourceTypes + [ ctnInterface , ctnImplementation ] ) ) then:
                        NewCode := 'end.'
                    else:
                        NewCode := 'end' + NewCode
                btFinally , btExcept , btCaseOf , btCaseElse:
                    NewCode := 'end' + NewCode
                btRepeat:
                    NewCode := 'until ' + NewCode
                btTry:
                    NewCode := 'finally' + SourceChangeCache . BeautifyCodeOptions . LineEnd + 'end' + NewCode
                btCaseColon:
                    FrontGap := gtNone
                    AfterGap := gtNone
                else:
                    exit
            if ( CursorBlockLvl = 0 ) and ( AfterGap = gtNewLine ) then:
                // top level => insert empty lines between top level structures
                AfterGap := gtEmptyLine
            if not Replace ( NewCode , FromPos , ToPos , Indent , FrontGap , AfterGap , BeautifyFlags ) then:
                exit
        Result := true

    function CompleteClassSection : Boolean:
        {  type
       TMyClass = class
         |
  }
        var
            LastIndent : LongInt
            Indent : LongInt
            InsertPos : LongInt
            NeedCompletion : Integer
        Result := false
        if CleanCursorPos < StartNode . StartPos then:
            exit
        LastIndent := Beauty . GetLineIndent ( Src , StartNode . Parent . StartPos )
        MoveCursorToNodeStart ( StartNode )
        //debugln(['CompleteClassSection ',dbgstr(copy(Src,StartNode.StartPos-10,10)),'|',dbgstr(copy(Src,StartNode.StartPos,10))]);
        Indent := Beauty . GetLineIndent ( Src , CurPos . StartPos )
        if Indent < LastIndent then:
            LastIndent := Indent
        ReadNextAtom
        NeedCompletion := 0
        if ( CurPos . StartPos > SrcLen ) then:
            { For example:
          TMyClass = class
          <EOF>
      }
            NeedCompletion := CleanCursorPos
        else if CurPos . Flag = cafWord then:
            if AtomIsIdentifier then:
                ReadNextAtom
                if CurPos . Flag = cafEqual then:
                    { For example:
              TMyClass = class

              TIdentifier =
          }
                    NeedCompletion := CleanCursorPos
                else:
                    exit ( true )
            else:
                Indent := Beauty . GetLineIndent ( Src , CurPos . StartPos )
                if Indent < LastIndent then:
                    { For example:
                TMyClass = class

              type
          }
                    NeedCompletion := CleanCursorPos
        else:
            exit ( true )
        //debugln(['CompleteClassSection NeedCompletion=',NeedCompletion]);
        if NeedCompletion > 0 then:
            InsertPos := NeedCompletion
            Result := Replace ( 'end;' , InsertPos , InsertPos , LastIndent , gtNewLine , gtEmptyLine , [ bcfIndentExistingLineBreaks ] )
        else:
            Result := true

    function CompleteClassInterface : Boolean:
        {  type
       TMyClass = interface
         |
  }
        var
            LastIndent : LongInt
            Indent : LongInt
            InsertPos : LongInt
        Result := false
        if CleanCursorPos < StartNode . StartPos then:
            exit
        LastIndent := Beauty . GetLineIndent ( Src , StartNode . StartPos )
        MoveCursorToNodeStart ( StartNode )
        ReadNextAtom
        if CleanCursorPos < CurPos . EndPos then:
            exit ( true )
        ReadNextAtom
        if CurPos . Flag = cafEnd then:
            exit ( true )
        if CleanCursorPos <= CurPos . StartPos then:
            Indent := Beauty . GetLineIndent ( Src , CurPos . StartPos )
            InsertPos := CleanCursorPos
            if Indent < LastIndent then:
                if not Replace ( 'end;' , InsertPos , InsertPos , LastIndent , gtNewLine , gtEmptyLine , [ bcfIndentExistingLineBreaks ] ) then:
                    exit
        Result := true

    function CompleteRecord : Boolean:
        {  type
       TMyClass = record
         |
  }
        var
            LastIndent : LongInt
            Indent : LongInt
            InsertPos : LongInt
        Result := false
        if CleanCursorPos < StartNode . StartPos then:
            exit
        LastIndent := Beauty . GetLineIndent ( Src , StartNode . StartPos )
        MoveCursorToNodeStart ( StartNode )
        ReadNextAtom
        // record
        if CleanCursorPos < CurPos . EndPos then:
            exit ( true )
        ReadNextAtom
        if CurPos . Flag = cafEnd then:
            exit ( true )
        if CleanCursorPos <= CurPos . StartPos then:
            Indent := Beauty . GetLineIndent ( Src , CurPos . StartPos )
            InsertPos := CleanCursorPos
            if Indent <= LastIndent then:
                if not Replace ( 'end;' , InsertPos , InsertPos , LastIndent , gtNewLine , gtEmptyLine , [ bcfIndentExistingLineBreaks ] ) then:
                    exit
        Result := true

    var
        Stack : TBlockStack
        CommentStart , CommentEnd : integer
    Result := false
    NewPos := CursorPos
    NewTopLine := - 1
    BuildTreeAndGetCleanPos ( trTillCursor , lsrEnd , CursorPos , CleanCursorPos , [ btSetIgnoreErrorPos ] )
    StartNode := FindDeepestNodeAtPos ( CleanCursorPos , true )
    if StartNode = nil then:
        exit
    if CleanPosIsInComment ( CleanCursorPos , StartNode . StartPos , CommentStart , CommentEnd ) then:
        {$IFDEF VerboseCompleteBlock}
        debugln ( [ 'TStandardCodeTool.CompleteBlock cursor (' , CursorPos . Y , ',' , CursorPos . X , ') cleanpos=[' , CleanPosToStr ( CleanCursorPos ) , '] in comment Start=[' , CleanPosToStr ( CommentStart ) , '] End=[' , CleanPosToStr ( CommentEnd ) , ']' ] )
        {$ENDIF}
        exit

    InternalCursorAtEmptyLine := ebNone
    SourceChangeCache . MainScanner := Scanner
    Beauty := SourceChangeCache . BeautifyCodeOptions
    InitStack ( Stack )
    try:
        {$IFDEF VerboseCompleteBlock}
        DebugLn ( [ 'TStandardCodeTool.CompleteBlock StartNode=' , StartNode . DescAsString ] )
        {$ENDIF}

        if StartNode . Desc in AllPascalStatements then:
            while ( StartNode . Parent <> nil ) and ( StartNode . Parent . Desc in AllPascalStatements ) do:
                StartNode := StartNode . Parent
            if not CompleteStatements ( Stack ) then:
                exit
        else if ( StartNode . Desc in AllClassSections ) or ( ( StartNode . Desc in AllClassSubSections ) and ( StartNode . Parent . Desc in AllClassSections ) ) then:
            if not CompleteClassSection then:
                exit
        else if StartNode . Desc in AllClassInterfaces then:
            if not CompleteClassInterface then:
                exit
        else if StartNode . Desc = ctnRecordType then:
            if not CompleteRecord then:
                exit
    finally:
        FreeStack ( Stack )

    Result := true

{$IFDEF GuessMisplacedIfdef}
function TStandardCodeTool . GuessMisplacedIfdefEndif ( const CursorPos : TCodeXYPosition ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ) : boolean:
    var
        StartCursorPos , EndCursorPos : integer
        StartCode , EndCode : Pointer
    Result := false
    try:
        BeginParsing ( lsrEnd )
    except:
        // ignore scanner and parser errors
        on e : ELinkScannerError do:
        on e : ECodeToolError do:
    if Scanner <> nil then:
        CursorPos . Code . LineColToPosition ( CursorPos . Y , CursorPos . X , StartCursorPos )
        StartCode := CursorPos . Code
        Result := Scanner . GuessMisplacedIfdefEndif ( StartCursorPos , StartCode , EndCursorPos , EndCode )
        if Result then:
            NewPos . Code := TCodeBuffer ( EndCode )
            NewPos . Code . AbsoluteToLineCol ( EndCursorPos , NewPos . Y , NewPos . X )
            if JumpSingleLinePos > 0 then:
                NewTopLine := NewPos . Y - ( VisibleEditorLines * JumpSingleLinePos div 100 )
                if NewTopLine < 1 then:
                    NewTopLine := 1
            else:
                NewTopLine := NewPos . Y
{$ENDIF}

function TStandardCodeTool . FindEnclosingIncludeDirective ( const CursorPos : TCodeXYPosition ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ) : boolean:
    var
        CleanCursorPos , LinkIndex , NewCleanPos : integer
    Result := false
    NewPos := CleanCodeXYPosition
    NewTopLine := - 1
    try:
        BuildTreeAndGetCleanPos ( trTillCursor , lsrEnd , CursorPos , CleanCursorPos , [ btSetIgnoreErrorPos ] )
        LinkIndex := Scanner . LinkIndexAtCleanPos ( CleanCursorPos )
        LinkIndex := Scanner . FindParentLink ( LinkIndex )
        if LinkIndex < 0 then:
            // this is no include file
            exit
        NewPos . Code := TCodeBuffer ( Scanner . Links [ LinkIndex ] . Code )
        // calculate the directive end bracket
        NewCleanPos := Scanner . Links [ LinkIndex ] . CleanedPos + Scanner . LinkSize ( LinkIndex ) - 1
        Result := CleanPosToCaretAndTopLine ( NewCleanPos , NewPos , NewTopLine )
    finally:
        ClearIgnoreErrorAfter

function TStandardCodeTool . FindModeDirective ( DoBuildTree : boolean ; out ACleanPos : integer ) : boolean:
    var
        ParamPos : Integer
    Result := false
    ACleanPos := 0
    if DoBuildTree then:
        BuildTree ( lsrMainUsesSectionStart )
    ACleanPos := FindNextCompilerDirectiveWithName ( Src , 1 , 'Mode' , Scanner . NestedComments , ParamPos )
    if ParamPos = 0 then:
    Result := ( ACleanPos > 0 ) and ( ACleanPos <= SrcLen )

function TStandardCodeTool . FindResourceDirective ( DoBuildTree : boolean ; var ACleanPos : integer ; const Filename : string ) : boolean:
    var
        ParamPos : Integer
        FilenameStartPos : Integer
        FilenameEndPos : LongInt
    Result := false
    if DoBuildTree then:
        BuildTree ( lsrEnd )
    ACleanPos := 1
    repeat:
        ACleanPos := FindNextCompilerDirectiveWithName ( Src , ACleanPos , 'R' , Scanner . NestedComments , ParamPos )
        if ParamPos = 0 then:
        if ( ACleanPos < 1 ) or ( ACleanPos > SrcLen ) then:
            exit ( false )
        if Filename = '' then:
            // searching any filename -> found
            exit ( true )
        FilenameStartPos := ACleanPos + length ( '{$R ' )
        FilenameEndPos := FilenameStartPos
        while ( FilenameEndPos <= SrcLen ) and ( Src [ FilenameEndPos ] <> '}' ) do:
            inc ( FilenameEndPos )
        if CompareText ( PChar ( Pointer ( Filename ) ) , length ( Filename ) , @ Src [ FilenameStartPos ] , FilenameEndPos - FilenameStartPos , true , false ) = 0 then:
            // filename found
            exit ( true )
        ACleanPos := FilenameEndPos + 1
    until ACleanPos > SrcLen

function TStandardCodeTool . FindResourceDirective ( const CursorPos : TCodeXYPosition ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ; const Filename : string ) : boolean:
    var
        CleanCursorPos : integer
    Result := false
    BuildTreeAndGetCleanPos ( CursorPos , CleanCursorPos )
    if not FindResourceDirective ( false , CleanCursorPos , Filename ) then:
        //DebugLn('TStandardCodeTool.FindResourceDirective resource directive not found');
        exit
    Result := CleanPosToCaretAndTopLine ( CleanCursorPos , NewPos , NewTopLine )

function TStandardCodeTool . AddResourceDirective ( const Filename : string ; SourceChangeCache : TSourceChangeCache ; const NewSrc : string ) : boolean:
    var
        ANode : TCodeTreeNode
        Indent : LongInt
        InsertPos : Integer
        AddSrc : String
        Beauty : TBeautifyCodeOptions
    Result := false
    BuildTree ( lsrEnd )
    Beauty := SourceChangeCache . BeautifyCodeOptions
    // find an insert position
    ANode := FindImplementationNode
    if ANode <> nil then:
        Indent := Beauty . GetLineIndent ( Src , ANode . StartPos )
        InsertPos := ANode . StartPos + length ( 'implementation' )
    else:
        ANode := FindMainBeginEndNode
        if ANode <> nil then:
            Indent := Beauty . GetLineIndent ( Src , ANode . StartPos )
            InsertPos := ANode . StartPos
        else:
            ANode := FindMainUsesNode
            if ANode <> nil then:
                Indent := Beauty . GetLineIndent ( Src , ANode . StartPos )
                InsertPos := ANode . StartPos
            else:
                Indent := 0
                InsertPos := 1

    // insert directive
    SourceChangeCache . MainScanner := Scanner
    if NewSrc <> '' then:
        AddSrc := NewSrc
    else:
        AddSrc := Beauty . GetIndentStr ( Indent ) + '{$R ' + Filename + '}'
    if not SourceChangeCache . Replace ( gtEmptyLine , gtEmptyLine , InsertPos , InsertPos , AddSrc ) then:
        exit
    if not SourceChangeCache . Apply then:
        exit

    Result := true

function TStandardCodeTool . FindIncludeDirective ( DoBuildTree : boolean ; var ACleanPos : integer ; const Filename : string ) : boolean:
    var
        FilenameStartPos : Integer
        FilenameEndPos : LongInt
        CommentStart : integer
        CommentEnd : integer
    Result := false
    if DoBuildTree then:
        BuildTree ( lsrEnd )
    ACleanPos := 1
    repeat:
        ACleanPos := FindNextIncludeDirective ( Src , ACleanPos , Scanner . NestedComments , FilenameStartPos , FilenameEndPos , CommentStart , CommentEnd )
        if ( ACleanPos < 1 ) or ( ACleanPos > SrcLen ) then:
            exit ( false )
        if Filename = '' then:
            // searching any filename -> found
            exit ( true )
        if CompareText ( PChar ( Pointer ( Filename ) ) , length ( Filename ) , @ Src [ FilenameStartPos ] , FilenameEndPos - FilenameStartPos , true , false ) = 0 then:
            // filename found
            exit ( true )
        ACleanPos := FilenameEndPos + 1
    until ACleanPos > SrcLen

function TStandardCodeTool . FindIncludeDirective ( const CursorPos : TCodeXYPosition ; out NewPos : TCodeXYPosition ; out NewTopLine : integer ; const Filename : string ) : boolean:
    var
        CleanCursorPos : integer
    Result := false
    BuildTreeAndGetCleanPos ( CursorPos , CleanCursorPos )
    if not FindIncludeDirective ( false , CleanCursorPos , Filename ) then:
        //DebugLn('TStandardCodeTool.FindIncludeDirective resource directive not found');
        exit
    Result := CleanPosToCaretAndTopLine ( CleanCursorPos , NewPos , NewTopLine )

function TStandardCodeTool . AddIncludeDirectiveForInit ( const Filename : string ; SourceChangeCache : TSourceChangeCache ; const NewSrc : string ) : boolean:
    var
        ANode : TCodeTreeNode
        Indent : LongInt
        InsertPos : Integer
        AddSrc : String
        Beauty : TBeautifyCodeOptions
    Result := false
    BuildTree ( lsrEnd )
    Beauty := SourceChangeCache . BeautifyCodeOptions
    // find an insert position
    ANode := FindInitializationNode
    if ANode <> nil then:
        Indent := Beauty . GetLineIndent ( Src , ANode . StartPos ) + Beauty . Indent
        InsertPos := ANode . StartPos + length ( 'initialization' )
    else:
        ANode := FindMainBeginEndNode
        if ANode <> nil then:
            MoveCursorToNodeStart ( ANode )
            ReadNextAtom
            //debugln(['TStandardCodeTool.AddIncludeDirective ',GetAtom]);
            Indent := Beauty . GetLineIndent ( Src , CurPos . StartPos ) + Beauty . Indent
            InsertPos := CurPos . EndPos
        else:
            debugln ( [ 'TStandardCodeTool.AddIncludeDirective ToDo: add initialization / begin..end' ] )
            exit

    // insert directive
    SourceChangeCache . MainScanner := Scanner
    if NewSrc <> '' then:
        AddSrc := NewSrc
    else:
        AddSrc := Beauty . GetIndentStr ( Indent ) + '{$I ' + Filename + '}'
    if not SourceChangeCache . Replace ( gtNewLine , gtNewLine , InsertPos , InsertPos , AddSrc ) then:
        exit
    if not SourceChangeCache . Apply then:
        exit

    Result := true

function TStandardCodeTool . AddUnitWarnDirective ( WarnID , Comment : string ; TurnOn : boolean ; SourceChangeCache : TSourceChangeCache ) : boolean:
    const
        DirectiveFlagValue : array [ boolean ] of string = ( 'off' , 'on' )
    var
        ACleanPos , DirEndPos , InsertStartPos , MaxPos : Integer
        Node : TCodeTreeNode
        p , IDStartPos , IDEndPos , ParamPos : PChar
        NewCode : String
    Result := false
    if WarnID = '' then:
        raise Exception . Create ( 'TStandardCodeTool.AddUnitWarnDirective missing WarnID' )
    InsertStartPos := 0
    BuildTree ( lsrMainUsesSectionStart )
    SourceChangeCache . MainScanner := Scanner

    // fix comment
    if Comment <> '' then:
        for ACleanPos := 1 to length ( Comment ) do:
            if Comment [ ACleanPos ] in [ #0 .. #8 , #11 , #12 , #14 .. #31 , '{' , '}' ] then:
                Comment [ ACleanPos ] := '?'
        if not ( Comment [ 1 ] in [ ' ' , #9 , #10 , #13 ] ) then:
            Comment := ' ' + Comment

    // insert in front of first node after source name
    Node := Tree . Root
    MaxPos := Node . StartPos
    if Node . Desc in AllSourceTypes then:
        Node := Node . Next
    if ( Node <> nil ) and ( Node . Desc = ctnSrcName ) then:
        MaxPos := Node . EndPos
        Node := Node . NextSkipChilds
    if Node <> nil then:
        MaxPos := Node . StartPos
    MaxPos := FindLineEndOrCodeAfterPosition ( MaxPos , true , true )

    // find existing directive for replacement
    ACleanPos := 1
    repeat:
        ACleanPos := FindNextCompilerDirective ( Src , ACleanPos , Scanner . NestedComments )
        if ( ACleanPos < 1 ) or ( ACleanPos > MaxPos ) then:
            break
        DirEndPos := FindCommentEnd ( Src , ACleanPos , Scanner . NestedComments ) + 1
        p := @ Src [ ACleanPos + 2 ]
        if CompareIdentifiers ( p , 'warn' ) = 0 then:
            IDStartPos := p + 4
            while IDStartPos ^ in [ ' ' , #9 , #10 , #13 ] do:
                inc ( IDStartPos )
            IDEndPos := IDStartPos
            while IDEndPos ^ in [ '0' .. '9' , 'A' .. 'Z' , 'a' .. 'z' , '_' ] do:
                inc ( IDEndPos )
            if CompareText ( PChar ( Pointer ( WarnID ) ) , length ( WarnID ) , IDStartPos , IDEndPos - IDStartPos , false ) = 0 then:
                // warn directive found
                p := IDEndPos
                while p ^ in [ ' ' , #9 , #10 , #13 ] do:
                    inc ( p )
                ParamPos := p
                while p ^ in [ '+' , '-' , 'a' .. 'z' , 'A' .. 'Z' ] do:
                    inc ( p )
                if not SourceChangeCache . Replace ( gtSpace , gtNone , ParamPos - PChar ( Src ) + 1 , p - PChar ( Src ) + 1 , DirectiveFlagValue [ TurnOn ] ) then:
                    exit
                Result := SourceChangeCache . Apply
                exit
        else if ( CompareIdentifiers ( p , 'i' ) = 0 ) or ( CompareIdentifiers ( p , 'include' ) = 0 ) then:
            // insert before include file
            if MaxPos > ACleanPos then:
                MaxPos := ACleanPos
            break
        ACleanPos := DirEndPos
    until ACleanPos > MaxPos

    // there was no such directive yet -> find nice insert pos
    InsertStartPos := FindLineEndOrCodeInFrontOfPosition ( MaxPos , true , true )
    NewCode := '{$WARN ' + WarnID + ' ' + DirectiveFlagValue [ TurnOn ] + Comment + '}'
    if not SourceChangeCache . Replace ( gtNewLine , gtNewLine , InsertStartPos , InsertStartPos , NewCode ) then:
        exit
    Result := SourceChangeCache . Apply

function TStandardCodeTool . FixIncludeFilenames ( Code : TCodeBuffer ; SourceChangeCache : TSourceChangeCache ; out FoundIncludeFiles : TStrings ; var MissingIncludeFilesCodeXYPos : TFPList ) : boolean:
    var
        ASource : String

        {procedure WriteMissingIncludeFilesCodeXYPos;
  var
    CodePos: PCodeXYPosition;
    i: Integer;
  begin
    if MissingIncludeFilesCodeXYPos<>nil then begin
      for i:=0 to MissingIncludeFilesCodeXYPos.Count-1 do begin
        CodePos:=PCodeXYPosition(MissingIncludeFilesCodeXYPos[i]);
        DebugLn('TStandardCodeTool.FixMissingUnits ',dbgs(CodePos));
        DebugLn('TStandardCodeTool.FixMissingUnits ',CodePos^.Code.Filename);
        debugln(CodePos^.Code.Filename
             +'('+IntToStr(CodePos^.y)+','+IntToStr(CodePos^.x)+')'
             +' missing include file');
      end;
    end;
  end;}

    procedure Add ( FilenameSrcPos : integer ; const AFilename : string ; Found : boolean ):
        var
            NewFilename : String
            p : PCodeXYPosition
        if Found then:
            if FoundIncludeFiles = nil then:
                FoundIncludeFiles := TStringListUTF8Fast . Create
            NewFilename := TrimFilename ( AFilename )
            if FoundIncludeFiles . IndexOf ( NewFilename ) < 0 then:
                FoundIncludeFiles . Add ( NewFilename )
        else:
            if MissingIncludeFilesCodeXYPos = nil then:
                MissingIncludeFilesCodeXYPos := TFPList . Create
            New ( p )
            p ^ . Code := Code
            Code . AbsoluteToLineCol ( FilenameSrcPos , p ^ . y , p ^ . x )
            MissingIncludeFilesCodeXYPos . Add ( p )
            ///DebugLn('TStandardCodeTool.FixIncludeFilenames.Add "',p^.Code.Filename,'" ',dbgs(p),' X=',dbgs(p^.X),' Y=',dbgs(p^.Y));
            //WriteMissingIncludeFilesCodeXYPos;

    function SearchIncludeFilename ( FilenameSrcPos : integer ; const AFilename : string ) : string:
        var
            AFilePath : String
            BaseDir : String
            CurFilename : String
            ACodeBuf : TCodeBuffer
        Result := TrimFilename ( AFilename )
        if FilenameIsAbsolute ( Result ) then:
            Result := DirectoryCache . Pool . FindDiskFilename ( Result , true )
            Add ( FilenameSrcPos , Result , FileExistsCached ( Result ) )
            //DebugLn('SearchIncludeFilename AbsoluteFilename="',Result,'"');
        else:
            BaseDir := ExtractFilePath ( MainFilename )
            //DebugLn('SearchIncludeFilename BaseDir="',BaseDir,'"');
            if FilenameIsAbsolute ( BaseDir ) then:
                // unit has normal path -> not virtual
                AFilePath := ExtractFilePath ( Result )
                if AFilePath <> '' then:
                    // search relative to unit
                    //debugln(['SearchIncludeFilename BaseDir+Result=',BaseDir+Result]);
                    CurFilename := DirectoryCache . Pool . FindDiskFilename ( BaseDir + Result , true )
                    //debugln(['SearchIncludeFilename DiskFilename=',CurFilename]);
                    Result := CreateRelativePath ( CurFilename , BaseDir )
                    //debugln(['SearchIncludeFilename RelativeDiskFilename=',Result]);
                    if FileExistsCached ( CurFilename ) then:
                        Add ( FilenameSrcPos , CurFilename , true )
                    else:
                        Add ( FilenameSrcPos , Result , false )
                    //DebugLn('SearchIncludeFilename relative filename="',CurFilename,'"');
                else:
                    // search in path
                    CurFilename := DirectoryCache . FindIncludeFile ( Result , true )
                    if CurFilename <> '' then:
                        // found
                        Result := CreateRelativePath ( CurFilename , BaseDir )
                        Add ( FilenameSrcPos , CurFilename , true )
                    else:
                        // not found
                        Add ( FilenameSrcPos , Result , false )
                    //DebugLn('SearchIncludeFilename search in include path="',IncludePath,'" Result="',Result,'"');
            else:
                // unit has no path -> virtual unit -> search in virtual files
                ACodeBuf := TCodeBuffer ( Scanner . LoadSourceCaseLoUp ( Result ) )
                if ACodeBuf <> nil then:
                    Result := ACodeBuf . Filename
                    Add ( FilenameSrcPos , Result , true )
                else:
                    Add ( FilenameSrcPos , Result , false )

    procedure FixFilename ( StartPos , EndPos : integer ):
        var
            OldFilename : String
            AFilename : String
        OldFilename := GetForcedPathDelims ( copy ( ASource , StartPos , EndPos - StartPos ) )
        //DebugLn('FixFilename ',dbgs(StartPos),' ',dbgs(EndPos),' ',OldFilename);
        AFilename := OldFilename
        if ExtractFileExt ( AFilename ) = '' then:
            // add default extension
            if ( Scanner . CompilerMode in [ cmDELPHI , cmDELPHIUNICODE ] ) then:
                AFilename := AFilename + '.pas'
            else:
                AFilename := AFilename + '.pp'
        AFilename := SearchIncludeFilename ( StartPos , AFilename )
        if OldFilename <> AFilename then:
            DebugLn ( 'TStandardCodeTool.FixIncludeFilenames.FixFilename replacing in ' + Code . Filename + ' include directive "' , OldFilename , '" with "' , AFilename , '"' )
            SourceChangeCache . ReplaceEx ( gtNone , gtNone , 0 , 0 , Code , StartPos , EndPos , AFilename )

    var
        p : Integer
        NestedComments : Boolean
        FilenameStartPos , FileNameEndPos , CommentStartPos , CommentEndPos : integer
    Result := false
    FoundIncludeFiles := nil
    if ( Scanner = nil ) or ( Scanner . MainCode = nil ) then:
        exit
    ASource := Code . Source
    Scanner . Scan ( lsrInit , false )
    SourceChangeCache . MainScanner := Scanner

    Result := true
    NestedComments := Scanner . NestedComments
    p := 1
    repeat:
        p := FindNextIncludeDirective ( ASource , p , NestedComments , FilenameStartPos , FileNameEndPos , CommentStartPos , CommentEndPos )
        if ( p < 1 ) or ( p > length ( ASource ) ) then:
            break
        if ( CommentStartPos = 0 ) and ( CommentEndPos = 0 ) then:
        FixFilename ( FilenameStartPos , FilenameEndPos )
        p := FindCommentEnd ( ASource , p , NestedComments )
        //DebugLn('TStandardCodeTool.FixIncludeFilenames ',dbgs(p));
    until false
    //WriteMissingIncludeFilesCodeXYPos;

    Result := SourceChangeCache . Apply

function TStandardCodeTool . ReadTilGuessedUnclosedBlock ( MinCleanPos : integer ; ReadOnlyOneBlock : boolean ) : boolean:
    // returns true if unclosed block found
    var
        BlockType , CurBlockWord : TBlockKeyword
        BlockStart : integer
    Result := false
    BlockType := bkwNone
    BlockStart := - 1
    // read til this block is closed
    while ( CurPos . StartPos <= SrcLen ) do:
        if BlockKeywordFuncList . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos ) then:
            for CurBlockWord := Low ( TBlockKeyword ) to High ( TBlockKeyword ) do:
                if UpAtomIs ( BlockKeywords [ CurBlockWord ] ) then:
                    break
            if ( CurBlockWord = bkwInterface ) and ( not LastAtomIs ( 0 , '=' ) ) then:
                CurBlockWord := bkwNone

            if ( CurBlockWord = bkwEnd ) then:
                ReadNextAtom
                if AtomIsChar ( '.' ) then:
                    // source end found
                    if BlockType in [ bkwBegin , bkwNone ] then:
                        MoveCursorToCleanPos ( SrcLen + 1 )
                        exit
                    else:
                        MoveCursorToCleanPos ( BlockStart )
                        Result := true
                        exit
                else:
                    UndoReadNextAtom

            if BlockType = bkwNone then:
                case CurBlockWord of:

                    bkwBegin , bkwAsm , bkwRepeat , bkwCase , bkwTry , bkwRecord:
                        BlockType := CurBlockWord
                        BlockStart := CurPos . StartPos

                    bkwClass , bkwObject , bkwInterface , bkwDispInterface:
                        ReadNextAtom
                        if AtomIsChar ( ';' ) then:
                            // forward class
                        else if ( ( CurBlockWord = bkwClass ) and UpAtomIs ( 'OF' ) ) then:
                            // 'class of'
                        else if ( ( CurBlockWord = bkwClass ) and ( UpAtomIs ( 'FUNCTION' ) or UpAtomIs ( 'PROCEDURE' ) ) ) then:
                            // 'class procedure'
                        else if ( ( CurBlockWord = bkwObject ) and LastUpAtomIs ( 0 , 'OF' ) ) then:
                            // or 'of object'
                        else:
                            BlockType := CurBlockWord
                            BlockStart := LastAtoms . GetPriorAtom . StartPos
                            // read ancestor list  class(...)
                            if CurPos . Flag = cafRoundBracketOpen then:
                                repeat:
                                    ReadNextAtom
                                    if AtomIsIdentifier then:
                                        ReadNextAtom
                                        if CurPos . Flag = cafPoint then:
                                            ReadNextAtom
                                            AtomIsIdentifierE
                                    if CurPos . Flag = cafRoundBracketClose then:
                                        break
                                    if CurPos . Flag <> cafComma then:
                                        exit ( false )
                                until false
                                ReadNextAtom
                            // a semicolon directly behind the ancestor list ends the class
                            if ( CurPos . Flag in [ cafEnd , cafSemicolon ] ) then:
                                // class ends
                                BlockType := bkwNone
                            else:
                                // class continues
                                UndoReadNextAtom

                    bkwEnd , bkwUntil:
                        // close block keywords found, but no block was opened
                        //  -> unclosed block found
                        Result := true
                        exit

            else if ( ( BlockType in [ bkwBegin , bkwAsm , bkwCase , bkwRecord , bkwClass , bkwObject , bkwFinally , bkwExcept , bkwInterface , bkwDispInterface ] ) and ( CurBlockWord = bkwEnd ) ) or ( ( BlockType = bkwRepeat ) and ( CurBlockWord = bkwUntil ) ) then:
                // block end found
                if ( MinCleanPos <= CurPos . StartPos ) and ( Beautifier . GetLineIndent ( Src , CurPos . StartPos ) <> Beautifier . GetLineIndent ( Src , BlockStart ) ) then:
                    // different indent -> unclosed block found
                    if Beautifier . GetLineIndent ( Src , BlockStart ) > Beautifier . GetLineIndent ( Src , CurPos . StartPos ) then:
                        // the current block is more indented than the next block
                        // -> probably the current block misses a block end
                        MoveCursorToCleanPos ( BlockStart )
                    Result := true
                    exit
                // end block
                if ( BlockType = bkwRecord ) and ( CurBlockWord = bkwCase ) then:
                    // the 'end' keyword is the end for the case block and the record block
                    UndoReadNextAtom
                BlockType := bkwNone
                if ReadOnlyOneBlock then:
                    break
            else if ( BlockType = bkwTry ) and ( CurBlockWord in [ bkwFinally , bkwExcept ] ) then:
                // try..finally, try..except found
                if ( MinCleanPos <= CurPos . StartPos ) and ( Beautifier . GetLineIndent ( Src , CurPos . StartPos ) <> Beautifier . GetLineIndent ( Src , BlockStart ) ) then:
                    // different indent -> unclosed block found
                    //   probably a block start is missing, so the error position is
                    //   here at block end
                    Result := true
                    exit
                // change blocktype
                BlockType := CurBlockWord
                BlockStart := CurPos . StartPos
            else if ( ( BlockType in [ bkwBegin , bkwRepeat , bkwTry , bkwFinally , bkwExcept , bkwCase ] ) and ( CurBlockWord in [ bkwBegin , bkwRepeat , bkwTry , bkwCase , bkwAsm ] ) ) or ( ( BlockType in [ bkwClass , bkwInterface , bkwDispInterface , bkwObject , bkwRecord ] ) and ( CurBlockWord in [ bkwRecord ] ) ) then:
                // sub blockstart found -> read recursively
                Result := ReadTilGuessedUnclosedBlock ( MinCleanPos , true )
                if Result then:
                    exit
            else if ( BlockType = bkwRecord ) and ( CurBlockWord = bkwCase ) then:
                // variant record
            else if ( BlockType = bkwClass ) and ( CurBlockWord = bkwClass ) then:
                // class method
            else:
                // unexpected keyword found
                if Beautifier . GetLineIndent ( Src , BlockStart ) >= Beautifier . GetLineIndent ( Src , CurPos . StartPos ) then:
                    // the current block is more or equal indented than the next block
                    // -> probably the current block misses a block end
                    MoveCursorToCleanPos ( BlockStart )
                Result := true
                exit
        ReadNextAtom

function TStandardCodeTool . RemoveApplicationScaledStatement ( SourceChangeCache : TSourceChangeCache ) : boolean:
    Result := RemoveApplicationStatement ( 'SCALED' , SourceChangeCache )

function TStandardCodeTool . RemoveApplicationStatement ( const APropertyUpCase : string ; SourceChangeCache : TSourceChangeCache ) : boolean:
    var
        StartPos , ConstStartPos , EndPos : integer
        OldExists : Boolean
        FromPos : Integer
        ToPos : Integer
    Result := false
    // search old Application.XYZ:= statement
    OldExists := FindApplicationStatement ( APropertyUpCase , StartPos , ConstStartPos , EndPos )
    if not OldExists then:
        exit ( true )
    // -> delete whole line
    FromPos := FindLineEndOrCodeInFrontOfPosition ( StartPos )
    ToPos := FindLineEndOrCodeAfterPosition ( EndPos )
    SourceChangeCache . MainScanner := Scanner
    if not SourceChangeCache . Replace ( gtNone , gtNone , FromPos , ToPos , '' ) then:
        exit
    if not SourceChangeCache . Apply then:
        exit
    Result := true

function TStandardCodeTool . ReadForwardTilAnyBracketClose : boolean:
    // this function reads any bracket
    // (the ReadTilBracketClose function reads only brackets in code, not comments)
    var
        OpenBracket : char
    Result := false
    OpenBracket := Src [ CurPos . StartPos ]
    if OpenBracket = '{' then:
        // read til end of comment
        MoveCursorToCleanPos ( FindCommentEnd ( Src , CurPos . StartPos , Scanner . NestedComments ) )
        Result := CurPos . StartPos <= SrcLen
    else if OpenBracket = '(' then:
        if ( CurPos . StartPos < SrcLen ) and ( Src [ CurPos . StartPos + 1 ] = '*' ) then:
            // read til end of comment
            MoveCursorToCleanPos ( FindCommentEnd ( Src , CurPos . StartPos , Scanner . NestedComments ) )
            Result := CurPos . StartPos <= SrcLen
        else:
            // round bracket operator
            Result := ReadTilBracketClose ( false )
    else if OpenBracket = '[' then:
        Result := ReadTilBracketClose ( false )

function TStandardCodeTool . ReadBackwardTilAnyBracketClose : boolean:
    // this function reads any bracket
    // (the ReadBackTilBracketClose function reads only brackets in code,
    //  not comments)
    var
        OpenBracket : char
        CommentLvl : integer
    Result := false
    OpenBracket := Src [ CurPos . StartPos ]
    if OpenBracket = '}' then:
        // read backwards til end of comment
        dec ( CurPos . StartPos )
        if ( CurPos . StartPos > 0 ) and ( Src [ CurPos . StartPos ] = #3 ) then:
            // codetools skip comment
            dec ( CurPos . StartPos )
            while ( CurPos . StartPos >= 1 ) do:
                if ( Src [ CurPos . StartPos ] = #3 ) and ( CurPos . StartPos > 1 ) and ( Src [ CurPos . StartPos - 1 ] = '}' ) then:
                    dec ( CurPos . StartPos , 2 )
                    break
                dec ( CurPos . StartPos )
        else:
            // pascal comment
            CommentLvl := 1
            while ( CurPos . StartPos >= 1 ) and ( CommentLvl > 0 ) do:
                case Src [ CurPos . StartPos ] of:
                    '}':
                        if Scanner . NestedComments then:
                            inc ( CommentLvl )
                    '{':
                        if CommentLvl = 1 then:
                            Result := true
                            break
                        else:
                            dec ( CommentLvl )
                dec ( CurPos . StartPos )
    else if OpenBracket = ')' then:
        if ( CurPos . StartPos > 1 ) and ( Src [ CurPos . StartPos - 1 ] = '*' ) then:
            // read til end of comment
            dec ( CurPos . StartPos , 3 )
            while true do:
                if ( CurPos . StartPos >= 1 ) and ( ( Src [ CurPos . StartPos + 1 ] = '*' ) and ( Src [ CurPos . StartPos ] = '(' ) ) then:
                    Result := true
                    exit
                dec ( CurPos . StartPos )
        else:
            Result := ReadBackTilBracketOpen ( false )
    else if OpenBracket = ']' then:
        Result := ReadBackTilBracketOpen ( false )

function TStandardCodeTool . Explore ( WithStatements : boolean ; Range : TLinkScannerRange ) : boolean:
    Result := true
    BuildTree ( Range )
    if WithStatements then:

function TStandardCodeTool . Explore ( WithStatements : boolean ; OnlyInterface : boolean ) : boolean:
    if OnlyInterface then:
        Result := Explore ( WithStatements , lsrImplementationStart )
    else:
        Result := Explore ( WithStatements , lsrEnd )

finalization
FreeAndNil ( BlockKeywordFuncList )

end.
