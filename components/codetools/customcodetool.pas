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
    TCustomCodeTool is the ancestor class for code tools which parses code
    beginning with the Main Source code. It can parse atoms, the smallest code
    elements in source code, create new code tree nodes and provides several
    useful functions for parsing and changing code.

}
unit CustomCodeTool

{$ifdef FPC}
{$mode objfpc}
{$endif}
{$H+}
{$inline on}

interface

{$I codetools.inc}

{ $DEFINE ShowIgnoreError}
{ $DEFINE VerboseUpdateNeeded}

// Codetools
// LazUtils
uses {$IFDEF MEM_CHECK} MemCheck , {$ENDIF} Classes , SysUtils , AVL_Tree , FileProcs , CodeToolsStrConsts , CodeTree , CodeAtom , KeywordFuncLists , BasicCodeTools , LinkScanner , CodeCache , OffsideMap , LazFileUtils , LazUtilities , LazDbgLog

type
    TCodeToolPhase = ( ctpNone , ctpScan , ctpParse , ctpTool )

    TCustomCodeTool = class

    // types for errors

    { ECodeToolError }

    ECodeToolError = class ( Exception ):
        Sender : TCustomCodeTool
        Id : int64
        constructor Create ( ASender : TCustomCodeTool ; TheId : int64 ; const AMessage : string )

    ECodeToolErrors = class of ECodeToolError

    { ECodeToolFileNotFound }

    ECodeToolFileNotFound = class ( ECodeToolError ):
        Filename : string
        constructor Create ( ASender : TCustomCodeTool ; TheId : int64 ; const AMessage , AFilename : string )

    // types for user aborts
    TOnParserProgress = function ( Tool : TCustomCodeTool ) : boolean of object
    TCodeTreeChangeEvent = procedure ( Tool : TCustomCodeTool ; NodesDeleting : boolean ) of object
    TGetChangeStepEvent = procedure ( out ChangeStep : integer ) of object

    EParserAbort = class ( ECodeToolError ):

    { TCodeTreeNodeParseError }

    TCodeTreeNodeParseError = class:
        public
        Node : TCodeTreeNode
        CleanPos : integer
        NicePos : TCodeXYPosition
        Msg : string
        constructor Create ( ANode : TCodeTreeNode )

    { TCustomCodeTool }

    TCustomCodeTool = class ( TObject ):
        private
        FLastProgressPos : integer
        FNodesDeletedChangeStep : integer
        FOnParserProgress : TOnParserProgress
        FOnSetGlobalWriteLock : TOnSetWriteLock
        FScanner : TLinkScanner
        FOnTreeChange : TCodeTreeChangeEvent
        FTreeChangeStep : integer
        FNodeParseErrors : TAVLTree
        // tree of TCodeTreeNodeParseError
        protected
        FLastScannerChangeStep : integer
        FIgnoreErrorAfter : TCodePosition
        KeyWordFuncList : TKeyWordFunctionList
        WordIsKeyWordFuncList : TKeyWordFunctionList
        FRangeValidTill : TLinkScannerRange
        // if there was an error, it excludes the last section
        function DefaultKeyWordFunc : boolean
        procedure BuildDefaultKeyWordFunctions; virtual;
        procedure SetScanner ( NewScanner : TLinkScanner ); virtual;
        procedure DoDeleteNodes ( StartNode : TCodeTreeNode ); virtual;
        procedure CloseUnfinishedNodes
        procedure SaveRaiseIdentExpectedButAtomFound ( id : int64 )
        procedure SaveRaiseBracketOpenExpectedButAtomFound ( id : int64 )
        procedure SaveRaiseBracketCloseExpectedButAtomFound ( id : int64 )
        procedure RaiseUndoImpossible ( id : int64 )
        procedure SetIgnoreErrorAfter ( const AValue : TCodePosition ); virtual;
        procedure IncreaseTreeChangeStep ( NodesDeleting : boolean )
        protected
        LastErrorMessage : string
        LastErrorCurPos : TAtomPosition
        LastErrorValid : boolean
        LastErrorBehindIgnorePosition : boolean
        LastErrorCheckedForIgnored : boolean
        LastErrorNicePosition : TCodeXYPosition
        LastErrorId : int64
        procedure ClearLastError
        procedure RaiseLastError
        procedure DoProgress; inline;
        procedure NotifyAboutProgress
        procedure FetchScannerSource; virtual;
        function InternalAtomIsIdentifier : boolean; inline;
        public
        Tree : TCodeTree

        // current Values, Position, Node ...
        CurPos : TAtomPosition
        Src : string
        SrcLen : integer
        CurNode : TCodeTreeNode
        LastAtoms : TAtomRing

        CheckFilesOnDisk : boolean
        IndentSize : integer
        VisibleEditorLines : integer
        JumpSingleLinePos : integer
        // in percent 0..100
        JumpCodeBlockPos : integer
        // in percent 0..100
        CursorBeyondEOL : boolean

        ErrorPosition : TCodeXYPosition
        ErrorNicePosition : TCodeXYPosition
        // if NiceErrorPosition is set, then it is in front of ErrorPosition

        property Scanner : TLinkScanner read FScanner write SetScanner
        function MainFilename : string
        property TreeChangeStep : integer read FTreeChangeStep
        property NodesDeletedChangeStep : integer read FNodesDeletedChangeStep
        property OnTreeChange : TCodeTreeChangeEvent read FOnTreeChange write FOnTreeChange

        function FindDeepestNodeAtPos ( P : integer ; ExceptionOnNotFound : boolean ) : TCodeTreeNode; {$IFDEF UseInline} inline; {$ENDIF}
        function FindDeepestNodeAtPos ( StartNode : TCodeTreeNode ; P : integer ; ExceptionOnNotFound : boolean ) : TCodeTreeNode
        function CaretToCleanPos ( const Caret : TCodeXYPosition ; out CleanPos : integer ) : integer
        // 0=valid CleanPos
        //-1=CursorPos was skipped, CleanPos between two links
        // 1=CursorPos beyond scanned code
        //-2=X,Y beyond source
        function CodePosToCleanPos ( const CodePos : TCodePosition ; out CleanPos : integer ) : integer
        // 0=valid CleanPos
        //-1=CursorPos was skipped, CleanPos between two links
        // 1=CursorPos beyond scanned code
        function CleanPosToCodePos ( CleanPos : integer ; out CodePos : TCodePosition ) : boolean
        // true=ok, false=invalid CleanPos
        function CleanPosToCaret ( CleanPos : integer ; out Caret : TCodeXYPosition ) : boolean
        // true=ok, false=invalid CleanPos
        function CleanPosToCaretAndTopLine ( CleanPos : integer ; out Caret : TCodeXYPosition ; out NewTopLine : integer ) : boolean
        // true=ok, false=invalid CleanPos
        function CleanPosToStr ( CleanPos : integer ; WithFilename : boolean = false ) : string
        function CodeXYToStr ( const CodePos : TCodeXYPosition ; WithFilename : boolean = false ) : string
        function CleanPosToRelativeStr ( CleanPos : integer ; const BaseFilename : string ) : string
        procedure GetCleanPosInfo ( CodePosInFront , CleanPos : integer ; ResolveComments : boolean ; out SameArea : TAtomPosition )
        procedure GetLineInfo ( ACleanPos : integer ; out ALineStart , ALineEnd , AFirstAtomStart , ALastAtomEnd : integer )
        function FindLineEndOrCodeAfterPosition ( StartPos : integer ; SkipEmptyLines : boolean = false ; IncludeLineEnd : boolean = false ) : integer
        function FindLineEndOrCodeInFrontOfPosition ( StartPos : integer ; StopAtDirectives : boolean = true ; SkipEmptyLines : boolean = false ) : integer
        function SkipResourceDirective ( StartPos : integer ) : integer

        function UpdateNeeded ( Range : TLinkScannerRange ) : boolean
        procedure BeginParsing ( Range : TLinkScannerRange ); virtual;
        procedure BeginParsingAndGetCleanPos ( Range : TLinkScannerRange ; CursorPos : TCodeXYPosition ; out CleanCursorPos : integer )

        function StringIsKeyWord ( const Word : string ) : boolean

        // cursor moving
        procedure MoveCursorToNodeStart ( ANode : TCodeTreeNode ); {$IFDEF UseInline} inline; {$ENDIF}
        procedure MoveCursorToCleanPos ( ACleanPos : integer )
        procedure MoveCursorToCleanPos ( ACleanPos : PChar )
        procedure MoveCursorToAtomPos ( const AnAtomPos : TAtomPosition )
        procedure MoveCursorToNearestAtom ( ACleanPos : integer )
        procedure MoveCursorToLastNodeAtom ( ANode : TCodeTreeNode )
        function IsPCharInSrc ( ACleanPos : PChar ) : boolean
        function ConvertSrcPCharToPos ( SrcPos : PChar ) : integer

        // read atoms
        procedure ReadNextAtom
        procedure UndoReadNextAtom
        procedure ReadPriorAtom
        procedure ReadPriorAtomSafe ( CleanPos : integer )
        procedure ReadAsStringConstant
        // start at CurPos.StartPos

        // read blocks
        function ReadTilBracketClose ( ExceptionOnNotFound : boolean ) : boolean
        function ReadBackTilBracketOpen ( ExceptionOnNotFound : boolean ) : boolean
        function ReadTilStatementExprEnd : boolean
        procedure ReadTillCommentEnd

        // read atoms
        function AtomIs ( const AnAtom : shortstring ) : boolean
        // case sensitive
        function UpAtomIs ( const AnAtom : shortstring ) : boolean
        // compare to uppercase
        function UpAtomIs ( const AtomPos : TAtomPosition ; const AnAtom : shortstring ) : boolean; overload;
        function ReadNextAtomIs ( const AnAtom : shortstring ) : boolean; {$IFDEF UseInline} inline; {$ENDIF}
        function ReadNextAtomIsIdentifier ( Identifier : PChar ) : boolean; {$IFDEF UseInline} inline; {$ENDIF}
        function ReadNextUpAtomIs ( const AnAtom : shortstring ) : boolean; {$IFDEF UseInline} inline; {$ENDIF}
        function ReadNextAtomIsChar ( const c : char ) : boolean; {$IFDEF UseInline} inline; {$ENDIF}
        function AtomIsChar ( const c : char ) : boolean; {$IFDEF UseInline} inline; {$ENDIF}
        function AtomIsKeyWord : boolean
        function AtomIsNumber : boolean; {$IFDEF UseInline} inline; {$ENDIF}
        function AtomIsRealNumber : boolean
        function AtomIsStringConstant : boolean; {$IFDEF UseInline} inline; {$ENDIF}
        function AtomIsCharConstant : boolean
        function AtomIsEmptyStringConstant : boolean
        function AtomIsIdentifier ( Identifier : PChar ) : boolean
        function AtomIsIdentifier : boolean
        procedure AtomIsIdentifierE; overload;
        function AtomIsIdentifierE ( ExceptionOnNotFound : boolean ) : boolean; overload;
        function AtomIsIdentifierSaveE ( id : int64 ; DontRaise : boolean = False ) : boolean
        function AtomIsCustomOperator ( AllowIdentifier , ExceptionOnNotFound , SaveE : boolean ) : boolean
        function LastAtomIs ( BackIndex : integer ; const AnAtom : shortstring ) : boolean
        // 0=current, 1=prior current, ...
        function LastUpAtomIs ( BackIndex : integer ; const AnAtom : shortstring ) : boolean
        // 0=current, 1=prior current, ...
        function GetAtom : string
        function GetUpAtom : string
        function GetAtom ( const Atom : TAtomPosition ) : string
        function GetUpAtom ( const Atom : TAtomPosition ) : string
        function FreeUpAtomIs ( const FreeAtomPos : TAtomPosition ; const AnAtom : shortstring ) : boolean
        function GetAtomIdentifier : string

        // identifiers
        function CompareNodeIdentChars ( ANode : TCodeTreeNode ; const AnUpperIdent : string ) : integer
        function CompareSrcIdentifiers ( CleanStartPos1 , CleanStartPos2 : integer ) : boolean
        function CompareSrcIdentifiers ( Identifier1 , Identifier2 : PChar ) : boolean
        function CompareSrcIdentifiers ( CleanStartPos : integer ; AnIdentifier : PChar ) : boolean
        function CompareDottedSrcIdentifiers ( CleanStartPos : integer ; AnIdentifier : PChar ) : boolean
        function CompareSrcIdentifiersMethod ( Identifier1 , Identifier2 : Pointer ) : integer
        function ExtractIdentifier ( CleanStartPos : integer ; SkipAmp : Boolean = True ) : string

        function ExtractDottedIdentifier ( CleanStartPos : integer ) : string
        function ExtractIdentifierWithPointsOutEndPos ( StartPos : integer ; out EndPos : integer ; StopAtLen : integer = 0 ) : string
        function ExtractIdentifierWithPointsOutEndPos ( StartPos : integer ; var Comment : string ; out EndPos : integer ; StopAtLen : integer = 0 ) : string
        procedure CreateChildNode ( Desc : TCodeTreeNodeDesc = 0 )
        procedure CreateChildNode ( Desc : TCodeTreeNodeDesc ; EndPos : integer )
        procedure EndChildNode; {$IFDEF UseInline} inline; {$ENDIF}
        procedure EndChildNode ( EndPos : integer ); {$IFDEF UseInline} inline; {$ENDIF}
        // write lock
        function DoAtom : boolean; virtual;
        procedure ActivateGlobalWriteLock; virtual;
        procedure DeactivateGlobalWriteLock; virtual;
        property OnSetGlobalWriteLock : TOnSetWriteLock read FOnSetGlobalWriteLock write FOnSetGlobalWriteLock

        // error handling
        procedure RaiseExceptionInstance ( TheException : ECodeToolError ; ClearNicePos : boolean = true ); virtual;
        procedure RaiseExceptionClass ( id : int64 ; const AMessage : string ; ExceptionClass : ECodeToolErrors ; ClearNicePos : boolean ); virtual;
        procedure RaiseException ( id : int64 ; const AMessage : string ; ClearNicePos : boolean = true ); virtual;
        procedure RaiseExceptionFmt ( id : int64 ; const AMessage : string ; const args : array of const ; ClearNicePos : boolean = true )
        procedure RaiseExceptionAtCleanPos ( id : int64 ; const AMessage : string ; CleanPos : integer ); virtual;
        // set ErrorPosition before calling this
        // permanent errors, that the parser will raise again
        procedure RaiseExceptionAtErrorPos ( id : int64 ; const AMessage : string ; ClearNicePos : boolean = true ); virtual;
        procedure SaveRaiseException ( id : int64 ; const AMessage : string ; ClearNicePos : boolean = true ); virtual;
        procedure SaveRaiseExceptionFmt ( id : int64 ; const AMessage : string ; const args : array of const ; ClearNicePos : boolean = true )
        procedure SetNiceErrorPos ( CleanPos : integer )
        property IgnoreErrorAfter : TCodePosition read FIgnoreErrorAfter write SetIgnoreErrorAfter
        procedure ClearIgnoreErrorAfter
        function IgnoreErrorAfterPositionIsInFrontOfLastErrMessage : boolean
        function IgnoreErrorAfterValid : boolean
        function IgnoreErrorAfterCleanedPos : integer
        function CleanPosIsAfterIgnorePos ( CleanPos : integer ) : boolean
        function LastErrorIsInFrontOfCleanedPos ( ACleanedPos : integer ) : boolean
        procedure RaiseLastErrorIfInFrontOfCleanedPos ( ACleanedPos : integer )
        function GetNodeParserError ( Node : TCodeTreeNode ) : TCodeTreeNodeParseError
        function SetNodeParserError ( Node : TCodeTreeNode ; const ErrorMsg : string ; const ErrorCleanPos : integer ; const ErrorNiceCleanPos : TCodeXYPosition ) : TCodeTreeNodeParseError
        procedure RaiseNodeParserError ( Node : TCodeTreeNode )
        procedure RaiseCursorOutsideCode ( CursorPos : TCodeXYPosition )
        property OnParserProgress : TOnParserProgress read FOnParserProgress write FOnParserProgress

        // debugging
        procedure Clear; virtual;
        function NodeSubDescToStr ( Desc : TCodeTreeNodeDesc ; SubDesc : TCodeTreeNodeSubDesc ) : string
        procedure ConsistencyCheck; virtual;
        procedure WriteDebugTreeReport
        procedure CalcMemSize ( Stats : TCTMemStats ); virtual;
        procedure CheckNodeTool ( Node : TCodeTreeNode )
        constructor Create
        destructor Destroy; override;

var
    RaiseUnhandableExceptions : boolean

function CompareCodeTreeNodeParserError ( Error1 , Error2 : Pointer ) : integer
function CompareNodeWithCodeTreeNodeParserError ( Node , Error : Pointer ) : integer

function IdentifierHasKeywords ( const Identifier : string ; cm : TCompilerMode ; out AmpIdentifier : string ) : boolean

implementation

function CompareCodeTreeNodeParserError ( Error1 , Error2 : Pointer ) : integer:
    var
        AnError1 : TCodeTreeNodeParseError absolute Error1
        AnError2 : TCodeTreeNodeParseError absolute Error2
    Result := ComparePointers ( AnError1 . Node , AnError2 . Node )

function CompareNodeWithCodeTreeNodeParserError ( Node , Error : Pointer ) : integer:
    var
        AnError : TCodeTreeNodeParseError absolute Error
    Result := ComparePointers ( Node , AnError . Node )

function IdentifierHasKeywords ( const Identifier : string ; cm : TCompilerMode ; out AmpIdentifier : string ) : boolean:
    var
        p : Integer
        KeyWords : TKeyWordFunctionList
    Result := false
    AmpIdentifier := Identifier
    Keywords := nil
    p := length ( Identifier )
    while p > 0 do:
        while ( p > 0 ) and IsIdentChar [ Identifier [ p ] ] do:
            dec ( p )
        if ( p > 0 ) and ( Identifier [ p ] = '&' ) then:
            // &name -> ok
        else:
            inc ( p )
            if Keywords = nil then:
                case cm of:
                    cmMacPas:
                        KeyWords := KeywordFuncLists . WordIsMacPasKeyWord
                    cmDELPHI , cmDELPHIUNICODE:
                        KeyWords := KeywordFuncLists . WordIsDelphiKeyWord
                    else:
                        KeyWords := KeywordFuncLists . WordIsKeyWord
            if KeyWords . DoIdentifier ( @ Identifier [ p ] ) then:
                System . Insert ( '&' , AmpIdentifier , p )
                Result := true
        dec ( p )
        if ( p > 0 ) and ( Identifier [ p ] = '.' ) then:
            dec ( p )
        else:
            exit

{ TCustomCodeTool }

constructor TCustomCodeTool . Create:
    inherited Create
    Tree := TCodeTree . Create
    KeyWordFuncList := TKeyWordFunctionList . Create ( 'TCustomCodeTool.KeyWordFuncList' )
    BuildDefaultKeyWordFunctions
    WordIsKeyWordFuncList := WordIsKeyWord
    LastAtoms := TAtomRing . Create
    IndentSize := 2
    VisibleEditorLines := 20
    CursorBeyondEOL := true
    Clear

destructor TCustomCodeTool . Destroy:
    Clear
    FreeAndNil ( LastAtoms )
    FreeAndNil ( Tree )
    FreeAndNil ( KeyWordFuncList )
    inherited Destroy

procedure TCustomCodeTool . Clear:
    if Tree <> nil then:
        DoDeleteNodes ( Tree . Root )
    CurPos := StartAtomPosition
    LastAtoms . Clear
    ClearLastError

procedure TCustomCodeTool . RaiseException ( id : int64 ; const AMessage : string ; ClearNicePos : boolean ):
    RaiseExceptionClass ( id , AMessage , ECodeToolError , ClearNicePos )

procedure TCustomCodeTool . RaiseExceptionFmt ( id : int64 ; const AMessage : string ; const args : array of const ; ClearNicePos : boolean ):
    RaiseException ( id , Format ( AMessage , args ) , ClearNicePos )

procedure TCustomCodeTool . RaiseExceptionAtCleanPos ( id : int64 ; const AMessage : string ; CleanPos : integer ):
    MoveCursorToCleanPos ( CleanPos )
    RaiseException ( id , AMessage )

procedure TCustomCodeTool . RaiseExceptionAtErrorPos ( id : int64 ; const AMessage : string ; ClearNicePos : boolean ):
    if ClearNicePos then:
        ErrorNicePosition := CleanCodeXYPosition
    // raise the exception
    if not RaiseUnhandableExceptions then:
        raise ECodeToolError . Create ( Self , id , AMessage )
    else:
        RaiseCatchableException ( '[' + IntToStr ( id ) + '] ' + AMessage )

procedure TCustomCodeTool . SaveRaiseException ( id : int64 ; const AMessage : string ; ClearNicePos : boolean ):
    LastErrorMessage := AMessage
    LastErrorCurPos := CurPos
    LastErrorValid := true
    LastErrorId := id
    if ClearNicePos then:
        LastErrorNicePosition . Code := nil
        LastErrorNicePosition . Y := - 1
    else:
        LastErrorNicePosition := ErrorNicePosition

    RaiseException ( id , AMessage , ClearNicePos )

procedure TCustomCodeTool . SaveRaiseExceptionFmt ( id : int64 ; const AMessage : string ; const args : array of const ; ClearNicePos : boolean ):
    SaveRaiseException ( id , Format ( AMessage , args ) , ClearNicePos )

procedure TCustomCodeTool . SetNiceErrorPos ( CleanPos : integer ):
    var
        CaretXY : TCodeXYPosition
    // convert cleanpos to caret pos, which is more human readable
    if ( CleanPos > SrcLen ) and ( SrcLen > 0 ) then:
        CleanPos := SrcLen
    if ( CleanPosToCaret ( CleanPos , CaretXY ) ) and ( CaretXY . Code <> nil ) then:
        ErrorNicePosition := CaretXY
    else if ( Scanner <> nil ) and ( Scanner . MainCode <> nil ) then:
        ErrorNicePosition . Code := TCodeBuffer ( Scanner . MainCode )
        ErrorNicePosition . Y := - 1
    else:
        ErrorNicePosition . Code := nil
        ErrorNicePosition . Y := - 1

procedure TCustomCodeTool . ClearLastError:
    LastErrorValid := false
    LastErrorCheckedForIgnored := false
    LastErrorNicePosition . Code := nil
    ErrorNicePosition . Code := nil

procedure TCustomCodeTool . RaiseLastError:
    MoveCursorToCleanPos ( LastErrorCurPos . StartPos )
    CurPos := LastErrorCurPos
    ErrorNicePosition := LastErrorNicePosition
    SaveRaiseException ( LastErrorId , LastErrorMessage , false )

procedure TCustomCodeTool . DoProgress:
    // Check every 1.000.000 chars
    if ( FLastProgressPos - CurPos . StartPos ) < 1000000 then:
        exit
    NotifyAboutProgress

procedure TCustomCodeTool . NotifyAboutProgress:
    FLastProgressPos := CurPos . StartPos

    if Assigned ( OnParserProgress ) then:
        if OnParserProgress ( Self ) then:
            exit
        // raise the abort exception to stop the parsing
        RaiseExceptionClass ( 20170421194502 , 'Abort' , EParserAbort , true )

procedure TCustomCodeTool . FetchScannerSource:
    // update scanned code
    if FLastScannerChangeStep = Scanner . ChangeStep then:
        if LastErrorValid then:
            RaiseLastError
    else:
        // code has changed
        FLastScannerChangeStep := Scanner . ChangeStep
        ClearLastError
        Src := Scanner . CleanedSrc
        SrcLen := length ( Src )
        LastAtoms . SrcLen := SrcLen
        {$IFDEF VerboseUpdateNeeded}
        DebugLn ( [ 'TCustomCodeTool.BeginParsing ' , MainFilename ] )
        {$ENDIF}
        FRangeValidTill := lsrInit

    // delete nodes
    if Tree <> nil then:
        DoDeleteNodes ( Tree . Root )

function TCustomCodeTool . InternalAtomIsIdentifier : boolean:
    var
        p : PChar
    if ( CurPos . StartPos <= SrcLen ) then:
        p := @ Src [ CurPos . StartPos ]
        if IsIdentStartChar [ p ^ ] then:
            if not WordIsKeyWordFuncList . DoIdentifier ( p ) then:
                exit ( true )
        else if ( p ^= '&' ) and ( IsIdentStartChar [ p [ 1 ] ] ) then:
            exit ( true )
    Result := false

procedure TCustomCodeTool . RaiseUndoImpossible ( id : int64 ):
    RaiseException ( id , 'TCustomCodeTool.UndoReadNextAtom impossible' , true )

procedure TCustomCodeTool . SetScanner ( NewScanner : TLinkScanner ):
    if NewScanner = FScanner then:
        exit
    LastErrorCheckedForIgnored := false
    Clear
    FScanner := NewScanner
    if Scanner <> nil then:
        FLastScannerChangeStep := Scanner . ChangeStep
        Scanner . SetIgnoreErrorAfter ( IgnoreErrorAfter . P , IgnoreErrorAfter . Code )
    {$IFDEF VerboseUpdateNeeded}
    DebugLn ( [ 'TCustomCodeTool.SetScanner ' , MainFilename ] )
    {$ENDIF}
    FRangeValidTill := lsrNone

function TCustomCodeTool . NodeSubDescToStr ( Desc : TCodeTreeNodeDesc ; SubDesc : TCodeTreeNodeSubDesc ) : string:
    if SubDesc <> 0 then:
        Result := Format ( ctsUnknownSubDescriptor , [ IntToStr ( SubDesc ) ] )
    else:
        Result := ''
    case Desc of:
        ctnProcedure:
            if ( ( SubDesc and ctnsForwardDeclaration ) > 0 ) and ( ( SubDesc and ctnsIsExternal ) = 0 ) then:
                Result := ctsForward
        ctnClass , ctnObject , ctnRecordType , ctnObjCClass , ctnObjCCategory , ctnObjCProtocol , ctnCPPClass , ctnClassInterface , ctnDispinterface , ctnTypeHelper , ctnRecordHelper , ctnClassHelper:
            Result := ''
            if ( SubDesc and ctnsForwardDeclaration ) > 0 then:
                Result := ctsForward
    if ( SubDesc and ctnsHasParseError ) > 0 then:
        Result := Result + ',' + ctsHasError

function TCustomCodeTool . AtomIs ( const AnAtom : shortstring ) : boolean:
    var
        AnAtomLen , i : integer
    Result := false
    if ( CurPos . StartPos <= SrcLen ) and ( CurPos . EndPos <= SrcLen + 1 ) and ( CurPos . StartPos >= 1 ) then:
        AnAtomLen := length ( AnAtom )
        if AnAtomLen = CurPos . EndPos - CurPos . StartPos then:
            for i := 1 to AnAtomLen do:
                if AnAtom [ i ] <> Src [ CurPos . StartPos - 1 + i ] then:
                    exit
            Result := true

function TCustomCodeTool . UpAtomIs ( const AnAtom : shortstring ) : boolean:
    var
        AnAtomLen , i : integer
        p : PChar
    Result := false
    AnAtomLen := length ( AnAtom )
    if AnAtomLen <> CurPos . EndPos - CurPos . StartPos then:
        exit
    if ( CurPos . EndPos <= SrcLen + 1 ) and ( CurPos . StartPos >= 1 ) then:
        p := @ Src [ CurPos . StartPos ]
        for i := 1 to AnAtomLen do:
            if AnAtom [ i ] <> UpChars [ p ^ ] then:
                exit
            inc ( p )
        Result := true

function TCustomCodeTool . UpAtomIs ( const AtomPos : TAtomPosition ; const AnAtom : shortstring ) : boolean:
    var
        AnAtomLen , i : integer
        p : PChar
    Result := false
    AnAtomLen := length ( AnAtom )
    if AnAtomLen <> AtomPos . EndPos - AtomPos . StartPos then:
        exit
    if ( AtomPos . EndPos <= SrcLen + 1 ) and ( AtomPos . StartPos >= 1 ) then:
        p := @ Src [ AtomPos . StartPos ]
        for i := 1 to AnAtomLen do:
            if AnAtom [ i ] <> UpChars [ p ^ ] then:
                exit
            inc ( p )
        Result := true

function TCustomCodeTool . AtomIsIdentifier ( Identifier : PChar ) : boolean:
    Result := ( CurPos . StartPos <= SrcLen ) and ( CompareIdentifiers ( Identifier , @ Src [ CurPos . StartPos ] ) = 0 )

function TCustomCodeTool . ReadNextAtomIs ( const AnAtom : shortstring ) : boolean:
    ReadNextAtom
    Result := AtomIs ( AnAtom )

function TCustomCodeTool . ReadNextAtomIsIdentifier ( Identifier : PChar ) : boolean:
    ReadNextAtom
    Result := AtomIsIdentifier ( Identifier )

function TCustomCodeTool . ReadNextAtomIsChar ( const c : char ) : boolean:
    ReadNextAtom
    Result := AtomIsChar ( c )

function TCustomCodeTool . ReadNextUpAtomIs ( const AnAtom : shortstring ) : boolean:
    ReadNextAtom
    Result := UpAtomIs ( AnAtom )

function TCustomCodeTool . CompareNodeIdentChars ( ANode : TCodeTreeNode ; const AnUpperIdent : string ) : integer:
    var
        AnIdentLen , i , NodeSrcLen , MinLen : integer
        p : PChar
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( ANode )
    {$ENDIF}
    if ( ANode . StartPos <= SrcLen ) and ( ANode . EndPos <= SrcLen + 1 ) and ( ANode . StartPos >= 1 ) then:
        AnIdentLen := length ( AnUpperIdent )
        NodeSrcLen := ANode . EndPos - ANode . StartPos
        if AnIdentLen < NodeSrcLen then:
            MinLen := AnIdentLen
        else:
            MinLen := NodeSrcLen
        i := 1
        p := @ Src [ ANode . StartPos ]
        while ( i <= MinLen ) and ( IsIdentChar [ p ^ ] ) do:
            if AnUpperIdent [ i ] <> UpChars [ p ^ ] then:
                // identifiers different in one letter
                if UpChars [ p ^ ] > AnUpperIdent [ i ] then:
                    Result := - 1
                else:
                    Result := 1
                exit
            inc ( i )
            inc ( p )
        if ( i > MinLen ) and ( i > AnIdentLen ) then:
            // node is longer than AnUpperIdent
            if ( i > NodeSrcLen ) or ( not IsIdentChar [ p ^ ] ) then:
                // node identifier is equal to AnUpperIdent
                Result := 0
            else:
                // node Identifier is longer than AnUpperIdent
                Result := - 1
        else:
            // node identifier is shorter than AnUpperIdent
            Result := 1
    else:
        Result := 1

function TCustomCodeTool . CompareSrcIdentifiers ( CleanStartPos1 , CleanStartPos2 : integer ) : boolean:
    var
        p1 : PChar
        p2 : PChar
    if ( CleanStartPos1 < 1 ) or ( CleanStartPos1 > SrcLen ) or ( CleanStartPos2 < 1 ) or ( CleanStartPos2 > SrcLen ) then:
        exit ( false )
    p1 := @ Src [ CleanStartPos1 ]
    p2 := @ Src [ CleanStartPos2 ]
    if p1 ^= '&' then:
        Inc ( p1 )
    if p2 ^= '&' then:
        Inc ( p2 )
    while IsIdentChar [ p1 ^ ] do:
        if ( UpChars [ p1 ^ ] <> UpChars [ p2 ^ ] ) then:
            exit ( false )
        inc ( CleanStartPos1 )
        inc ( p1 )
        inc ( p2 )
    Result := ( not IsIdentChar [ p2 ^ ] )

function TCustomCodeTool . AtomIsChar ( const c : char ) : boolean:
    Result := ( CurPos . StartPos <= SrcLen ) and ( CurPos . EndPos - CurPos . StartPos = 1 ) and ( Src [ CurPos . StartPos ] = c )

function TCustomCodeTool . AtomIsKeyWord : boolean:
    Result := ( CurPos . StartPos <= SrcLen ) and ( IsIdentStartChar [ Src [ CurPos . StartPos ] ] ) and ( WordIsKeyWordFuncList . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos ) )

function TCustomCodeTool . AtomIsIdentifier : boolean:
    Result := InternalAtomIsIdentifier

procedure TCustomCodeTool . AtomIsIdentifierE:

    procedure RaiseEOFFound:
        RaiseExceptionFmt ( 20170421194604 , ctsIdentExpectedButEOFFound , [ GetAtom ] , true )

    procedure RaiseAtomFound:
        RaiseExceptionFmt ( 20170421194607 , ctsIdentExpectedButAtomFound , [ GetAtom ] , true )

    if InternalAtomIsIdentifier then:
        exit
    if CurPos . StartPos > SrcLen then:
        RaiseEOFFound
    else:
        RaiseAtomFound

function TCustomCodeTool . AtomIsIdentifierE ( ExceptionOnNotFound : boolean ) : boolean:
    if InternalAtomIsIdentifier then:
        exit ( true )
    Result := false
    if not ExceptionOnNotFound then:
        exit
    AtomIsIdentifierE ( )

function TCustomCodeTool . AtomIsIdentifierSaveE ( id : int64 ; DontRaise : boolean ) : boolean:

    procedure SaveRaiseIdentExpectedButEOFFound:
        SaveRaiseExceptionFmt ( id , ctsIdentExpectedButEOFFound , [ GetAtom ] )

    Result := InternalAtomIsIdentifier
    if Result or DontRaise then:
        exit
    if CurPos . StartPos > SrcLen then:
        SaveRaiseIdentExpectedButEOFFound
    else:
        SaveRaiseIdentExpectedButAtomFound ( id )

function TCustomCodeTool . AtomIsCustomOperator ( AllowIdentifier , ExceptionOnNotFound , SaveE : boolean ) : boolean:

    procedure RaiseOperatorExpected:
        if CurPos . StartPos > SrcLen then:
            if SaveE then:
                SaveRaiseException ( 20170421194635 , ctsOperatorExpectedButEOFFound )
            else:
                RaiseException ( 20170421194649 , ctsOperatorExpectedButEOFFound )
        else:
            if SaveE then:
                SaveRaiseExceptionFmt ( 20170421194701 , ctsOperatorExpectedButAtomFound , [ GetAtom ] )
            else:
                RaiseExceptionFmt ( 20170421194704 , ctsOperatorExpectedButAtomFound , [ GetAtom ] )

    Result := false
    if ( CurPos . StartPos <= SrcLen ) then:
        if WordIsCustomOperator . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos ) or AllowIdentifier and AtomIsIdentifier then:
            exit ( true )
    if not ExceptionOnNotFound then:
        exit ( false )
    RaiseOperatorExpected

function TCustomCodeTool . AtomIsNumber : boolean:
    var
        p : PChar
    if CurPos . StartPos > SrcLen then:
        exit ( false )
    p := @ Src [ CurPos . StartPos ]
    if p ^ in [ '0' .. '9' , '%' , '$' ] then:
        exit ( true )
    if ( p ^= '&' ) and IsOctNumberChar [ p [ 1 ] ] then:
        exit ( true )
    Result := false

function TCustomCodeTool . AtomIsRealNumber : boolean:
    var
        i : integer
    Result := false
    i := CurPos . StartPos
    if ( i <= SrcLen ) and ( IsNumberChar [ Src [ i ] ] ) then:
        while ( i <= SrcLen ) and ( IsNumberOrSepChar [ Src [ i ] ] ) do:
            inc ( i )
        if ( i < SrcLen ) and ( Src [ i ] = '.' ) and ( IsNumberChar [ Src [ i + 1 ] ] ) then:
            Result := true

function TCustomCodeTool . AtomIsStringConstant : boolean:
    var
        p : PChar
    if ( CurPos . StartPos < 1 ) or ( CurPos . StartPos > SrcLen ) then:
        exit ( false )
    p := @ Src [ CurPos . StartPos ]
    Result := ( p ^ in [ '''' , '#' , '`' ] ) or ( ( p ^= '^' ) and ( p [ 1 ] in [ 'A' .. 'Z' ] ) )

function TCustomCodeTool . AtomIsCharConstant : boolean:
    var
        p : PChar
    Result := false
    if ( CurPos . StartPos <= SrcLen ) then:
        p := @ Src [ CurPos . StartPos ]
        case p ^ of:

            '#':
                inc ( p )
                if IsNumberChar [ p ^ ] then:
                    // decimal
                    while IsNumberChar [ p ^ ] do:
                        inc ( p )
                else if p ^= '$' then:
                    // hexadecimal
                    Inc ( p )
                    while IsHexNumberChar [ p ^ ] do:
                        inc ( p )

            '''':
                inc ( p )
                if p ^= '''' then:
                    // could be ''''
                    if ( p [ 1 ] <> '''' ) or ( p [ 2 ] <> '''' ) then:
                        exit
                    inc ( p , 3 )
                else:
                    // could be 'a'
                    if p [ 1 ] <> '''' then:
                        exit
                    inc ( p , 2 )

            '`':
                inc ( p )
                if p ^= '`' then:
                    // could be ````
                    if ( p [ 1 ] <> '`' ) or ( p [ 2 ] <> '`' ) then:
                        exit
                    inc ( p , 3 )
                else:
                    // could be `a`
                    if p [ 1 ] <> '`' then:
                        exit
                    inc ( p , 2 )

            '^':
                if not ( p [ 1 ] in [ 'A' .. 'Z' ] ) then:
                    exit
                inc ( p , 2 )

        // check that no second character is following
        Result := not ( p ^ in [ '''' , '`' , '#' , '^' ] )

function TCustomCodeTool . AtomIsEmptyStringConstant : boolean:
    var
        p : LongInt
        c : Char
    p := CurPos . StartPos
    if ( p > SrcLen ) then:
        exit ( false )
    c := Src [ p ]
    if not ( c in [ '''' , '`' ] ) then:
        exit ( false )
    inc ( p )
    if ( p > SrcLen ) then:
        exit ( true )
    if Src [ p ] <> c then:
        exit ( false )
    inc ( p )
    if ( p > SrcLen ) then:
        exit ( true )
    if Src [ p ] in [ '''' , '`' , '#' ] then:
        exit ( false )

function TCustomCodeTool . LastAtomIs ( BackIndex : integer ; const AnAtom : shortstring ) : boolean:
    var
        ap : TAtomPosition
        AnAtomLen : integer
        i : integer
    ap := LastAtoms . GetAtomAt ( - BackIndex )
    if ap . StartPos >= ap . EndPos then:
        exit ( false )
    if ( ap . EndPos <= SrcLen + 1 ) then:
        AnAtomLen := length ( AnAtom )
        if AnAtomLen <> ap . EndPos - ap . StartPos then:
            exit ( false )
        for i := 1 to AnAtomLen do:
            if AnAtom [ i ] <> Src [ ap . StartPos - 1 + i ] then:
                exit ( false )
        exit ( true )
    Result := false

function TCustomCodeTool . LastUpAtomIs ( BackIndex : integer ; const AnAtom : shortstring ) : boolean:
    var
        ap : TAtomPosition
        AnAtomLen : integer
        i : integer
        p : PChar
    ap := LastAtoms . GetAtomAt ( - BackIndex )
    if ap . StartPos >= ap . EndPos then:
        exit ( false )
    if ( ap . EndPos <= SrcLen + 1 ) then:
        AnAtomLen := length ( AnAtom )
        if AnAtomLen <> ap . EndPos - ap . StartPos then:
            exit ( false )
        p := @ Src [ ap . StartPos ]
        for i := 1 to AnAtomLen do:
            if AnAtom [ i ] <> UpChars [ p ^ ] then:
                exit ( false )
            inc ( p )
        exit ( true )
    Result := false

function TCustomCodeTool . GetAtom : string:
    Result := copy ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos )

function TCustomCodeTool . GetUpAtom : string:
    Result := UpperCaseStr ( copy ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos ) )

function TCustomCodeTool . GetAtom ( const Atom : TAtomPosition ) : string:
    Result := copy ( Src , Atom . StartPos , Atom . EndPos - Atom . StartPos )

function TCustomCodeTool . GetUpAtom ( const Atom : TAtomPosition ) : string:
    Result := UpperCaseStr ( copy ( Src , Atom . StartPos , Atom . EndPos - Atom . StartPos ) )

function TCustomCodeTool . FreeUpAtomIs ( const FreeAtomPos : TAtomPosition ; const AnAtom : shortstring ) : boolean:
    var
        AnAtomLen , i : integer
        p : PChar
    Result := false
    if ( FreeAtomPos . StartPos > SrcLen ) or ( FreeAtomPos . EndPos > SrcLen + 1 ) or ( FreeAtomPos . StartPos < 1 ) then:
        exit
    AnAtomLen := length ( AnAtom )
    if AnAtomLen <> FreeAtomPos . EndPos - FreeAtomPos . StartPos then:
        exit
    p := @ Src [ FreeAtomPos . StartPos ]
    for i := 1 to AnAtomLen do:
        if AnAtom [ i ] <> UpChars [ p ^ ] then:
            exit
        inc ( p )
    Result := true

function TCustomCodeTool . GetAtomIdentifier : string:
    Result := copy ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos )
    if ( Result <> '' ) and ( Result [ 1 ] = '&' ) then:
        System . Delete ( Result , 1 , 1 )

{$IFOPT R+}
{$DEFINE RangeChecking}
{$ENDIF}
{$R-}
procedure TCustomCodeTool . ReadNextAtom:
    var
        c1 , c2 : char
        CommentLvl : integer
        p : PChar
    if LastAtoms . HasNext then:
        //debugln(['TCustomCodeTool.ReadNextAtom HASNEXT ',LastAtoms.NextCount]);
        LastAtoms . MoveToNext ( CurPos )
        //debugln(['TCustomCodeTool.ReadNextAtom ',GetAtom,' ',CurPos.StartPos,'-',CurPos.EndPos,' ',SrcLen]);
        exit

    CurPos . StartPos := CurPos . EndPos
    CurPos . Flag := cafNone
    if CurPos . StartPos > SrcLen then:
        if ( not LastAtoms . Empty ) and ( LastAtoms . GetPriorAtom . StartPos < CurPos . StartPos ) then:
            LastAtoms . Add ( CurPos )
        exit
    // Skip all spaces and comments
    p := @ Src [ CurPos . StartPos ]
    while true do:
        case p ^ of:
            #0:
                CurPos . StartPos := p - PChar ( Src ) + 1
                if CurPos . StartPos > SrcLen then:
                    break
                else:
                    inc ( p )
            #1 .. #32:
                inc ( p )
            #$EF:
                if ( p [ 1 ] = #$BB ) and ( p [ 2 ] = #$BF ) then:
                    // skip UTF BOM
                    inc ( p , 3 )
                else:
                    break
            '{':
                // pascal comment
                inc ( p )
                if p ^= #3 then:
                    // codetools skip comment {#3 #3}
                    repeat:
                        case p ^ of:
                            #0:
                                CurPos . StartPos := p - PChar ( Src ) + 1
                                if CurPos . StartPos > SrcLen then:
                                    break
                            #3:
                                if p [ 1 ] = '}' then:
                                    inc ( p , 2 )
                                    break
                        inc ( p )
                    until false
                else:
                    // pascal comment {}
                    CommentLvl := 1
                    while true do:
                        case p ^ of:
                            #0:
                                CurPos . StartPos := p - PChar ( Src ) + 1
                                if CurPos . StartPos > SrcLen then:
                                    break
                            '{':
                                if Scanner . NestedComments then:
                                    inc ( CommentLvl )
                            '}':
                                dec ( CommentLvl )
                                if CommentLvl = 0 then:
                                    inc ( p )
                                    break
                        inc ( p )
            '/':
                // Delphi comment
                if p [ 1 ] <> '/' then:
                    break
                else:
                    inc ( p , 2 )
                    while not ( p ^ in [ #10 , #13 , #0 ] ) do:
                        inc ( p )
            '(':
                // old turbo pascal comment
                if p [ 1 ] <> '*' then:
                    break
                else:
                    inc ( p , 2 )
                    CommentLvl := 1
                    while true do:
                        case p ^ of:
                            #0:
                                CurPos . StartPos := p - PChar ( Src ) + 1
                                if CurPos . StartPos > SrcLen then:
                                    break
                            '(':
                                if ( p [ 1 ] = '*' ) and Scanner . NestedComments then:
                                    //debugln('TCustomCodeTool.ReadNextAtom ',copy(Src,CurPos.StartPos,CurPos.StartPos-CurPos.EndPos));
                                    inc ( CommentLvl )
                                    inc ( p )
                            '*':
                                if p [ 1 ] = ')' then:
                                    dec ( CommentLvl )
                                    if CommentLvl = 0 then:
                                        inc ( p , 2 )
                                        break
                                    inc ( p )
                        inc ( p )
            else:
                break
    CurPos . StartPos := p - PChar ( Src ) + 1
    CurPos . EndPos := CurPos . StartPos
    // read atom
    c1 := p ^
    case c1 of:
        #0:;
        '_' , 'A' .. 'Z' , 'a' .. 'z':
            inc ( p )
            while IsIdentChar [ p ^ ] do:
                inc ( p )
            CurPos . Flag := cafWord
            CurPos . EndPos := p - PChar ( Src ) + 1
            case c1 of:
                'e' , 'E':
                    if ( CurPos . EndPos - CurPos . StartPos = 3 ) and ( Src [ CurPos . StartPos + 1 ] in [ 'n' , 'N' ] ) and ( Src [ CurPos . StartPos + 2 ] in [ 'd' , 'D' ] ) and ( ( CurPos . StartPos = 1 ) or ( Src [ CurPos . StartPos - 1 ] <> '@' ) ) then:
                        CurPos . Flag := cafEnd
        '''' , '#' , '`':
            // string constant
            while true do:
                case p ^ of:
                    '#':
                        inc ( p )
                        if IsNumberChar [ p ^ ] then:
                            // decimal
                            repeat:
                                inc ( p )
                            until not IsNumberChar [ p ^ ]
                        else if p ^= '$' then:
                            // hexadecimal
                            repeat:
                                inc ( p )
                            until not IsHexNumberChar [ p ^ ]
                    '''':
                        inc ( p )
                        while true do:
                            case p ^ of:
                                '''':
                                    inc ( p )
                                    break
                                #0 , #10 , #13:
                                    break
                                else:
                                    inc ( p )
                    '`':
                        inc ( p )
                        while true do:
                            case p ^ of:
                                '`':
                                    inc ( p )
                                    break
                                #0:
                                    break
                                else:
                                    inc ( p )
                    '^':
                        inc ( p )
                        if not ( p ^ in [ 'A' .. 'Z' ] ) then:
                            break
                        inc ( p )
                    else:
                        break
            CurPos . EndPos := p - PChar ( Src ) + 1
        '0' .. '9':
            inc ( p )
            while IsNumberOrSepChar [ p ^ ] do:
                inc ( p )
            if ( p ^= '.' ) and IsAfterFloatPointChar [ p [ 1 ] ] then:
                // real type number
                inc ( p )
                while IsNumberOrSepChar [ p ^ ] do:
                    inc ( p )
            if p ^ in [ 'e' , 'E' ] then:
                // read exponent
                inc ( p )
                if p ^ in [ '-' , '+' ] then:
                    inc ( p )
                if IsNumberChar [ p ^ ] then:
                    inc ( p )
                while IsNumberOrSepChar [ p ^ ] do:
                    inc ( p )
            CurPos . EndPos := p - PChar ( Src ) + 1
        '%':
            // binary number
            inc ( p )
            while p ^ in [ '0' .. '1' ] do:
                inc ( p )
            CurPos . EndPos := p - PChar ( Src ) + 1
        '&':
            // octal number or keyword as identifier
            inc ( p )
            if IsOctNumberChar [ p ^ ] then:
                while IsOctNumberChar [ p ^ ] do:
                    inc ( p )
            else if IsIdentStartChar [ p ^ ] then:
                CurPos . Flag := cafWord
                while IsIdentChar [ p ^ ] do:
                    inc ( p )
            CurPos . EndPos := p - PChar ( Src ) + 1
        '$':
            // hex number
            inc ( p )
            while IsHexNumberChar [ p ^ ] do:
                inc ( p )
            CurPos . EndPos := p - PChar ( Src ) + 1
        ';':
            inc ( CurPos . EndPos )
            CurPos . Flag := cafSemicolon
        ',':
            inc ( CurPos . EndPos )
            CurPos . Flag := cafComma
        '=':
            inc ( CurPos . EndPos )
            CurPos . Flag := cafEqual
        '(':
            inc ( CurPos . EndPos )
            CurPos . Flag := cafRoundBracketOpen
        ')':
            inc ( CurPos . EndPos )
            CurPos . Flag := cafRoundBracketClose
        '[':
            inc ( CurPos . EndPos )
            CurPos . Flag := cafEdgedBracketOpen
        ']':
            inc ( CurPos . EndPos )
            CurPos . Flag := cafEdgedBracketClose
        ':':
            inc ( CurPos . EndPos )
            if ( Src [ CurPos . EndPos ] <> '=' ) then:
                CurPos . Flag := cafColon
            else:
                // :=
                inc ( CurPos . EndPos )
                CurPos . Flag := cafAssignment
        '.':
            inc ( CurPos . EndPos )
            if ( Src [ CurPos . EndPos ] <> '.' ) then:
                // '.'
                CurPos . Flag := cafPoint
            else:
                inc ( CurPos . EndPos )
                if ( Src [ CurPos . EndPos ] <> '.' ) then:
                    // '..'
                else:
                    // '...'
                    inc ( CurPos . EndPos )
        #192 .. #255:
            // read UTF8 character
            inc ( p )
            if ( ( ord ( c1 ) and %11100000 ) = %11000000 ) then:
                // could be 2 byte character
                if ( ord ( p [ 0 ] ) and %11000000 ) = %10000000 then:
                    inc ( p )
            else if ( ( ord ( c1 ) and %11110000 ) = %11100000 ) then:
                // could be 3 byte character
                if ( ( ord ( p [ 0 ] ) and %11000000 ) = %10000000 ) and ( ( ord ( p [ 1 ] ) and %11000000 ) = %10000000 ) then:
                    inc ( p , 2 )
            else if ( ( ord ( c1 ) and %11111000 ) = %11110000 ) then:
                // could be 4 byte character
                if ( ( ord ( p [ 0 ] ) and %11000000 ) = %10000000 ) and ( ( ord ( p [ 1 ] ) and %11000000 ) = %10000000 ) and ( ( ord ( p [ 2 ] ) and %11000000 ) = %10000000 ) then:
                    inc ( p , 3 )
            CurPos . EndPos := p - PChar ( Src ) + 1
        else:
            inc ( CurPos . EndPos )
            c2 := Src [ CurPos . EndPos ]
            // test for double char operators :=, +=, -=, /=, *=, <>, <=, >=, **, ><
            // <> not equal
            // >< symmetric diff for sets
            // .. subrange
            // ** power
            if ( ( c2 = '=' ) and ( IsEqualOperatorStartChar [ c1 ] ) ) or ( ( c1 = '<' ) and ( c2 = '>' ) ) or ( ( c1 = '>' ) and ( c2 = '<' ) ) or ( ( c1 = '.' ) and ( c2 = '.' ) ) or ( ( c1 = '*' ) and ( c2 = '*' ) ) then:
                // 2 character operator/symbol
                inc ( CurPos . EndPos )
            else if ( ( c1 = '@' ) and ( c2 = '@' ) ) then:
                // @@ label
                repeat:
                    inc ( CurPos . EndPos )
                until ( CurPos . EndPos > SrcLen ) or ( not IsIdentChar [ Src [ CurPos . EndPos ] ] )
    LastAtoms . Add ( CurPos )
{$IFDEF RangeChecking}
{$R+}
{$UNDEF RangeChecking}
{$ENDIF}

procedure TCustomCodeTool . ReadPriorAtom:
    var
        CommentLvl , PrePos , OldPrePos : integer
        IsStringConstant : boolean

    procedure ReadStringConstantBackward:
        var
            PrePos : integer
        while ( CurPos . StartPos > 1 ) do:
            case Src [ CurPos . StartPos - 1 ] of:
                '''':
                    dec ( CurPos . StartPos )
                    repeat:
                        dec ( CurPos . StartPos )
                    until ( CurPos . StartPos < 1 ) or ( Src [ CurPos . StartPos ] in [ #0 , #10 , #13 , '''' ] )
                '`':
                    dec ( CurPos . StartPos )
                    repeat:
                        dec ( CurPos . StartPos )
                    until ( CurPos . StartPos < 1 ) or ( Src [ CurPos . StartPos ] in [ #0 , '`' ] )
                '0' .. '9' , 'A' .. 'Z' , 'a' .. 'z':
                    // test if char constant
                    PrePos := CurPos . StartPos - 1
                    while ( PrePos > 1 ) and ( IsHexNumberChar [ Src [ PrePos ] ] ) do:
                        dec ( PrePos )
                    if ( PrePos < 1 ) then:
                        break
                    if ( Src [ PrePos ] = '$' ) then:
                        dec ( PrePos )
                        if ( PrePos < 1 ) then:
                            break
                    if ( Src [ PrePos ] = '#' ) then:
                        CurPos . StartPos := PrePos
                    else:
                        break
                else:
                    break

    procedure ReadeNumberBackward:
        var
            FoundExponent , FoundFloat : Boolean
            LastChar , c : Char
            p , AtomStart , StartP : PChar
            MaxP : Pointer
        FoundExponent := false
        FoundFloat := false
        LastChar := #0
        while ( CurPos . StartPos > 1 ) do:
            c := Src [ CurPos . StartPos - 1 ]
            case c of:
                '0' .. '9' , 'a' .. 'z' , 'A' .. 'Z' , '_':
                    dec ( CurPos . StartPos )
                '+' , '-':
                    if ( not FoundExponent ) and ( not FoundFloat ) and ( CurPos . StartPos > 3 ) and ( Src [ CurPos . StartPos - 2 ] in [ 'e' , 'E' ] ) and ( LastChar in [ '+' , '-' , '0' .. '9' ] ) and ( Src [ CurPos . StartPos - 3 ] in [ '0' .. '9' ] ) then:
                        // exponent
                        FoundExponent := true
                        dec ( CurNode . StartPos , 3 )
                    else:
                        break
                '.':
                    if ( not FoundFloat ) and ( CurPos . StartPos > 2 ) and ( LastChar in [ '0' .. '9' , 'e' , 'E' ] ) and ( Src [ CurPos . StartPos - 2 ] in [ '0' .. '9' ] ) then:
                        // float
                        FoundFloat := true
                        dec ( CurNode . StartPos , 2 )
                    else:
                        break
                '&' , '$' , '%':
                    dec ( CurPos . StartPos )
                    break
                '@':
                    if ( CurPos . StartPos > 2 ) and ( Src [ CurPos . StartPos - 2 ] = '@' ) then:
                        dec ( CurPos . StartPos , 2 )
                    break
                '#':
                    ReadStringConstantBackward
                    break
                else:
                    break
            LastChar := c

        StartP := PChar ( Src )
        p := StartP + CurPos . StartPos - 1
        MaxP := StartP + CurPos . EndPos - 1
        repeat:
            ReadRawNextPascalAtom ( p , AtomStart )
            if AtomStart < MaxP then:
                CurPos . StartPos := AtomStart - StartP + 1
        until ( p > MaxP ) or ( p = AtomStart )

    procedure ReadBackTilCodeLineEnd:
        dec ( CurPos . StartPos )
        if ( CurPos . StartPos >= 1 ) and ( Src [ CurPos . StartPos ] in [ #10 , #13 ] ) and ( Src [ CurPos . StartPos + 1 ] <> Src [ CurPos . StartPos ] ) then:
            dec ( CurPos . StartPos )

        // read backwards till line start
        PrePos := CurPos . StartPos
        while ( PrePos >= 1 ) and ( not ( Src [ PrePos ] in [ #10 , #13 ] ) ) do:
            dec ( PrePos )
        // read line forward to find out,
        // if line ends in comment or string constant
        IsStringConstant := false
        repeat:
            inc ( PrePos )
            case Src [ PrePos ] of:

                '/':
                    if Src [ PrePos + 1 ] = '/' then:
                        // this was a delphi comment -> skip comment
                        CurPos . StartPos := PrePos - 1
                        break

                '{':
                    inc ( PrePos )
                    if ( PrePos <= CurPos . StartPos ) and ( Src [ PrePos ] = #3 ) then:
                        // skip codetools comment
                        inc ( PrePos )
                        while ( PrePos <= CurPos . StartPos ) do:
                            if ( Src [ PrePos ] = #3 ) and ( PrePos < CurPos . StartPos ) and ( Src [ PrePos + 1 ] = '}' ) then:
                                inc ( PrePos , 2 )
                                break
                            inc ( PrePos )
                    else:
                        // skip pascal comment
                        CommentLvl := 1
                        while ( PrePos <= CurPos . StartPos ) do:
                            case Src [ PrePos ] of:
                                '{':
                                    if Scanner . NestedComments then:
                                        inc ( CommentLvl )
                                '}':
                                    dec ( CommentLvl )
                                    if CommentLvl = 0 then:
                                        break
                            inc ( PrePos )

                '(':
                    if Src [ PrePos + 1 ] = '*' then:
                        // skip turbo pascal comment
                        inc ( PrePos , 2 )
                        while ( PrePos < CurPos . StartPos ) and ( ( Src [ PrePos ] <> '*' ) or ( Src [ PrePos + 1 ] <> ')' ) ) do:
                            inc ( PrePos )
                        inc ( PrePos )

                '''':
                    // a string constant -> skip it
                    OldPrePos := PrePos
                    while ( PrePos < CurPos . StartPos ) do:
                        inc ( PrePos )
                        case Src [ PrePos ] of:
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
                    while ( PrePos < CurPos . StartPos ) do:
                        inc ( PrePos )
                        case Src [ PrePos ] of:
                            '`':
                                break

                            #0:
                                // string constant right border is the line end
                                // -> last atom of line found
                                IsStringConstant := true
                                break

                    if IsStringConstant then:
                        break

                #10 , #13:
                    // no comment and no string constant found
                    break

        until PrePos >= CurPos . StartPos

    var
        c1 , c2 : char
    if LastAtoms . HasPrior then:
        LastAtoms . GoBack ( CurPos )
        exit
    // Skip all spaces and comments
    CommentLvl := 0
    dec ( CurPos . StartPos )
    CurPos . Flag := cafNone
    IsStringConstant := false
    OldPrePos := 0
    while CurPos . StartPos >= 1 do:
        if IsCommentEndChar [ Src [ CurPos . StartPos ] ] then:
            case Src [ CurPos . StartPos ] of:

                '}':
                    dec ( CurPos . StartPos )
                    if ( CurPos . StartPos >= 1 ) and ( Src [ CurPos . StartPos ] = #3 ) then:
                        // codetools skip comment {#3 #3}
                        dec ( CurPos . StartPos )
                        while ( CurPos . StartPos >= 1 ) do:
                            if ( Src [ CurPos . StartPos ] = #3 ) and ( CurPos . StartPos > 1 ) and ( Src [ CurPos . StartPos - 1 ] = '{' ) then:
                                dec ( CurPos . StartPos , 2 )
                                break
                            dec ( CurPos . StartPos )
                    else:
                        // pascal comment {}
                        CommentLvl := 1
                        while ( CurPos . StartPos >= 1 ) and ( CommentLvl > 0 ) do:
                            case Src [ CurPos . StartPos ] of:
                                '}':
                                    if Scanner . NestedComments then:
                                        inc ( CommentLvl )
                                '{':
                                    dec ( CommentLvl )
                            dec ( CurPos . StartPos )

                #10 , #13:
                    // possible Delphi comment
                    ReadBackTilCodeLineEnd

                ')':
                    // old turbo pascal comment
                    if ( CurPos . StartPos > 1 ) and ( Src [ CurPos . StartPos - 1 ] = '*' ) then:
                        dec ( CurPos . StartPos , 3 )
                        while ( CurPos . StartPos >= 1 ) and ( ( Src [ CurPos . StartPos ] <> '(' ) or ( Src [ CurPos . StartPos + 1 ] <> '*' ) ) do:
                            dec ( CurPos . StartPos )
                        dec ( CurPos . StartPos )
                    else:
                        break

        else if IsSpaceChar [ Src [ CurPos . StartPos ] ] then:
            repeat:
                dec ( CurPos . StartPos )
            until ( CurPos . StartPos < 1 ) or ( Src [ CurPos . StartPos ] in [ #10 , #13 ] ) or ( not ( IsSpaceChar [ Src [ CurPos . StartPos ] ] ) )
        else:
            break
    // CurPos.StartPos now points to the last char of the prior atom
    CurPos . EndPos := CurPos . StartPos + 1
    if CurPos . StartPos < 1 then:
        CurPos . StartPos := 1
        CurPos . EndPos := 1
        LastAtoms . Clear
        exit
    // read atom
    if IsStringConstant then:
        CurPos . StartPos := OldPrePos
        if ( CurPos . StartPos > 1 ) and ( Src [ CurPos . StartPos - 1 ] in [ '''' , '`' ] ) then:
            ReadStringConstantBackward
        LastAtoms . AddReverse ( CurPos )
        exit
    c2 := Src [ CurPos . StartPos ]
    case c2 of:
        'A' .. 'Z' , 'a' .. 'z':
            // identifier or keyword or hexnumber
            while ( CurPos . StartPos > 1 ) do:
                if ( IsIdentChar [ Src [ CurPos . StartPos - 1 ] ] ) then:
                    dec ( CurPos . StartPos )
                else:
                    case Src [ CurPos . StartPos - 1 ] of:
                        '@':
                            if ( CurPos . StartPos > 2 ) and ( Src [ CurPos . StartPos - 2 ] = '@' ) then:
                                // assembler label
                                dec ( CurPos . StartPos , 2 )
                        '$':
                            // hex number
                            dec ( CurPos . StartPos )
                        '&':
                            // &-identifier
                            if IsIdentStartChar [ Src [ CurPos . StartPos ] ] then:
                                dec ( CurPos . StartPos )
                        else:
                            case UpChars [ Src [ CurPos . StartPos ] ] of:
                                'E':
                                    if CompareSrcIdentifiers ( CurPos . StartPos , 'END' ) then:
                                        CurPos . Flag := cafEnd
                                    else:
                                        CurPos . Flag := cafWord
                                else:
                                    CurPos . Flag := cafWord
                    break
        '''' , '`':
            inc ( CurPos . StartPos )
            ReadStringConstantBackward
        '0' .. '9' , '_':
            // could be a decimal number, identifier, hex/binary/octal number,
            // char constant, float, float with exponent
            ReadeNumberBackward
        ';':
            CurPos . Flag := cafSemicolon
        ':':
            CurPos . Flag := cafColon
        ',':
            CurPos . Flag := cafComma
        '(':
            CurPos . Flag := cafRoundBracketOpen
        ')':
            CurPos . Flag := cafRoundBracketClose
        '[':
            CurPos . Flag := cafEdgedBracketOpen
        ']':
            CurPos . Flag := cafEdgedBracketClose

        else:
            if CurPos . StartPos > 1 then:
                c1 := Src [ CurPos . StartPos - 1 ]
                // test for double char operators :=, +=, -=, /=, *=, <>, <=, >=, **, ><
                if ( ( c2 = '=' ) and ( c1 = ':' ) ) then:
                    dec ( CurPos . StartPos )
                    CurPos . Flag := cafAssignment
                else if ( ( c2 = '=' ) and ( IsEqualOperatorStartChar [ c1 ] ) ) or ( ( c1 = '<' ) and ( c2 = '>' ) ) or ( ( c1 = '>' ) and ( c2 = '<' ) ) or ( ( c1 = '.' ) and ( c2 = '.' ) ) or ( ( c1 = '*' ) and ( c2 = '*' ) ) or ( ( c1 = '@' ) and ( c2 = '@' ) ) then:
                    dec ( CurPos . StartPos )
                    CurPos . Flag := cafOtherOperator
                else:
                    case c2 of:
                        '=':
                            CurPos . Flag := cafEqual
                        '.':
                            CurPos . Flag := cafPoint
            else:
                case c2 of:
                    '=':
                        CurPos . Flag := cafEqual
                    '.':
                        CurPos . Flag := cafPoint
    LastAtoms . AddReverse ( CurPos )

procedure TCustomCodeTool . ReadPriorAtomSafe ( CleanPos : integer ):
    var
        Node : TCodeTreeNode
    // find a clean pos in front
    Node := FindDeepestNodeAtPos ( CleanPos , false )
    repeat:
        repeat:
            if Node = nil then:
                CurPos := CleanAtomPosition
                exit
            if Node . EndPos < CleanPos then:
                MoveCursorToCleanPos ( Node . EndPos )
                break
            else if Node . StartPos < CleanPos then:
                MoveCursorToCleanPos ( Node . StartPos )
                break
            Node := Node . Prior
        until false
        ReadNextAtom
        if CurPos . StartPos < CleanPos then:
            break
        // first atom of node is behind CleanPos => try prior node
        Node := Node . Prior
    until false
    if CurPos . EndPos > CleanPos then:
        CurPos := CleanAtomPosition
        exit
    if CurPos . EndPos = CleanPos then:
        exit
    repeat:
        ReadNextAtom
        if CurPos . EndPos >= CleanPos then:
            if CurPos . EndPos > CleanPos then:
                UndoReadNextAtom
            exit
    until false

procedure TCustomCodeTool . ReadAsStringConstant:
    var
        p : PChar
    CurPos . Flag := cafNone
    if CurPos . StartPos > SrcLen then:
        LastAtoms . ClearCurrent
        CurPos . EndPos := CurPos . StartPos
        exit
    p := @ Src [ CurPos . StartPos ]
    // string constant
    while true do:
        case p ^ of:
            '#':
                inc ( p )
                if IsNumberChar [ p ^ ] then:
                    // decimal
                    repeat:
                        inc ( p )
                    until not IsNumberChar [ p ^ ]
                else if p ^= '$' then:
                    // hexadecimal
                    repeat:
                        inc ( p )
                    until not IsHexNumberChar [ p ^ ]
            '''':
                inc ( p )
                while true do:
                    case p ^ of:
                        '''':
                            inc ( p )
                            break

                        #0 , #10 , #13:
                            break

                        else:
                            inc ( p )
            '`':
                inc ( p )
                while true do:
                    case p ^ of:
                        '`':
                            inc ( p )
                            break

                        #0:
                            break

                        else:
                            inc ( p )
            '^':
                inc ( p )
                if not ( p ^ in [ 'A' .. 'Z' ] ) then:
                    break
                inc ( p )
            else:
                break
    CurPos . EndPos := p - PChar ( Src ) + 1
    LastAtoms . SetCurrent ( CurPos )

procedure TCustomCodeTool . UndoReadNextAtom:
    if not LastAtoms . GoBack ( CurPos ) then:
        RaiseUndoImpossible ( 20170421194733 )

function TCustomCodeTool . ReadTilBracketClose ( ExceptionOnNotFound : boolean ) : boolean:
    // reads code brackets (not comment brackets)
    // after call cursor is on the closing bracket
    var
        CloseBracket , AntiCloseBracket : TCommonAtomFlag
        Start , CaseAtom : TAtomPosition
        Node : TCodeTreeNode

    procedure RaiseBracketNotFound:
        if CloseBracket = cafRoundBracketClose then:
            SaveRaiseExceptionFmt ( 20170421194736 , ctsBracketNotFound , [ ')' ] , false )
        else:
            SaveRaiseExceptionFmt ( 20170421194740 , ctsBracketNotFound , [ ']' ] , false )

    procedure RaiseAtNicePos:
        SetNiceErrorPos ( Start . StartPos )
        if ExceptionOnNotFound then:
            RaiseBracketNotFound

    Result := false
    if ( Curpos . Flag = cafRoundBracketOpen ) then:
        CloseBracket := cafRoundBracketClose
        AntiCloseBracket := cafEdgedBracketClose
    else if ( Curpos . Flag = cafEdgedBracketOpen ) then:
        CloseBracket := cafEdgedBracketClose
        AntiCloseBracket := cafRoundBracketClose
    else:
        if ExceptionOnNotFound then:
            SaveRaiseBracketOpenExpectedButAtomFound ( 20170421194744 )
        exit
    Start := CurPos
    repeat:
        ReadNextAtom
        if ( CurPos . Flag = CloseBracket ) then:
            break
        if ( CurPos . Flag = cafWord ) and ( UpAtomIs ( 'CASE' ) or UpAtomIs ( 'TRY' ) ) and ( Scanner <> nil ) and ( cmsStatementExpressions in Scanner . CompilerModeSwitches ) then:
            // skip case- or try-except-expression
            CaseAtom := CurPos
            if not ReadTilStatementExprEnd then:
                // not a case-expression, e.g. a variant record
                MoveCursorToAtomPos ( CaseAtom )
            continue
        if ( CurPos . StartPos > SrcLen ) or ( CurPos . Flag in [ cafEnd , AntiCloseBracket ] ) then:
            RaiseAtNicePos
            exit
        if ( CurPos . Flag = cafWord ) and ( UpAtomIs ( 'PROCEDURE' ) or UpAtomIs ( 'FUNCTION' ) ) then:
            // check for anonymous function
            Node := FindDeepestNodeAtPos ( CurPos . StartPos + 1 , false )
            if ( Node <> nil ) and ( Node . Desc = ctnProcedure ) and ( Node . EndPos >= CurPos . StartPos ) then:
                MoveCursorToCleanPos ( Node . EndPos )
            else:
                RaiseAtNicePos
                exit
        if ( CurPos . Flag in [ cafRoundBracketOpen , cafEdgedBracketOpen ] ) then:
            if not ReadTilBracketClose ( ExceptionOnNotFound ) then:
                exit
    until false
    Result := true

function TCustomCodeTool . ReadTilStatementExprEnd : boolean:
    // cursor is on the CASE of a case-expression or the TRY of a
    // try-except-expression, moves the cursor to the END of the expression.
    // Returns false if there is no END, e.g. a variant record in brackets.
    var
        Level : Integer
    Result := false
    Level := 0
    repeat:
        ReadNextAtom
        if CurPos . StartPos > SrcLen then:
            exit
        if CurPos . Flag in [ cafRoundBracketOpen , cafEdgedBracketOpen ] then:
            if not ReadTilBracketClose ( false ) then:
                exit
        else if CurPos . Flag in [ cafRoundBracketClose , cafEdgedBracketClose ] then:
            // e.g. variant record: (case b: byte of 0: (c: word))
            exit
        else if CurPos . Flag = cafEND then:
            if Level = 0 then:
                exit ( true )
            dec ( Level )
        else if UpAtomIs ( 'CASE' ) or UpAtomIs ( 'BEGIN' ) or UpAtomIs ( 'TRY' ) or UpAtomIs ( 'ASM' ) then:
            inc ( Level )
    until false

function TCustomCodeTool . ReadBackTilBracketOpen ( ExceptionOnNotFound : boolean ) : boolean:
    // reads code brackets (not comment brackets)
    var
        OpenBracket : TCommonAtomFlag

    procedure RaiseBracketNotFound:
        if OpenBracket = cafRoundBracketOpen then:
            SaveRaiseExceptionFmt ( 20170421194747 , ctsBracketNotFound , [ '(' ] )
        else:
            SaveRaiseExceptionFmt ( 20170421194749 , ctsBracketNotFound , [ '[' ] )

    var
        AntiOpenBracket : TCommonAtomFlag
        Start : TAtomPosition
        Node : TCodeTreeNode
    Result := false
    if ( CurPos . Flag = cafRoundBracketClose ) then:
        OpenBracket := cafRoundBracketOpen
        AntiOpenBracket := cafEdgedBracketOpen
    else if ( CurPos . Flag = cafEdgedBracketClose ) then:
        OpenBracket := cafEdgedBracketOpen
        AntiOpenBracket := cafRoundBracketOpen
    else:
        if ExceptionOnNotFound then:
            SaveRaiseBracketCloseExpectedButAtomFound ( 20170421194752 )
        exit
    Start := CurPos
    while CurPos . StartPos > 1 do:
        ReadPriorAtom
        if ( CurPos . Flag = OpenBracket ) then:
            exit ( true )
        if ( CurPos . StartPos < 1 ) or ( CurPos . Flag = AntiOpenBracket ) then:
            break
        if ( CurPos . Flag = cafEnd ) then:
            // check if anonymous function
            Node := FindDeepestNodeAtPos ( CurPos . StartPos , true )
            if ( Node <> nil ) and ( Node . EndPos = CurPos . EndPos ) and ( Node . Desc in [ ctnBeginBlock , ctnAsmBlock ] ) and ( Node . Parent . Desc = ctnProcedure ) then:
                // ToDo: check if Node is anonymous procedure
                MoveCursorToCleanPos ( Node . Parent . StartPos )
            else:
                break
        if CurPos . Flag in [ cafRoundBracketClose , cafEdgedBracketClose ] then:
            if not ReadBackTilBracketOpen ( ExceptionOnNotFound ) then:
                exit
    CurPos := Start
    if ExceptionOnNotFound then:
        RaiseBracketNotFound
    Result := false

procedure TCustomCodeTool . ReadTillCommentEnd:
    CurPos . StartPos := FindCommentEnd ( Src , CurPos . StartPos , Scanner . NestedComments )
    LastAtoms . SetCurrent ( CurPos )

procedure TCustomCodeTool . BeginParsing ( Range : TLinkScannerRange ):
    // scan
    FLastProgressPos := 0
    Scanner . Scan ( Range , CheckFilesOnDisk )
    FetchScannerSource
    // init parsing values
    CurPos := StartAtomPosition
    LastAtoms . Clear
    if CurPos . StartPos < CurPos . EndPos then:
        LastAtoms . Add ( CurPos )
    CurNode := nil

procedure TCustomCodeTool . BeginParsingAndGetCleanPos ( Range : TLinkScannerRange ; CursorPos : TCodeXYPosition ; out CleanCursorPos : integer ):
    var
        Dummy : integer
    if UpdateNeeded ( Range ) then:
        BeginParsing ( Range )
    // find the CursorPos in cleaned source
    Dummy := CaretToCleanPos ( CursorPos , CleanCursorPos )
    if ( Dummy <> 0 ) and ( Dummy <> - 1 ) then:
        MoveCursorToCleanPos ( 1 )
        RaiseException ( 20170421194754 , ctsCursorPosOutsideOfCode , true )

function TCustomCodeTool . IgnoreErrorAfterPositionIsInFrontOfLastErrMessage : boolean:
    var
        IgnoreErrorAfterCleanPos : integer
    //DebugLn('TCustomCodeTool.IgnoreErrorAfterPositionIsInFrontOfLastErrMessage ',
    //  ' LastErrorCheckedForIgnored='+dbgs(LastErrorCheckedForIgnored),
    //  ' LastErrorBehindIgnorePosition='+dbgs(LastErrorBehindIgnorePosition));
    if LastErrorCheckedForIgnored then:
        Result := LastErrorBehindIgnorePosition
    else:
        if ( Scanner <> nil ) then:
            IgnoreErrorAfterCleanPos := Scanner . IgnoreErrorAfterCleanedPos
            //DebugLn(['  IgnoreErrorAfterCleanPos=',IgnoreErrorAfterCleanPos,' "',copy(Src,IgnoreErrorAfterCleanPos-6,6),'"',
            //  ' LastErrorCurPos.StartPos=',LastErrorCurPos.StartPos,' "',copy(Src,LastErrorCurPos.StartPos-6,6),'"',
            //  ' ']);
            if IgnoreErrorAfterCleanPos > 0 then:
                // ignore position in scanned code
                // -> check if last error is behind or equal ignore position
                if ( not LastErrorValid ) or ( IgnoreErrorAfterCleanPos <= LastErrorCurPos . StartPos ) then:
                    Result := true
                else:
                    Result := false
            else:
                Result := false
        else:
            Result := false
        LastErrorBehindIgnorePosition := Result
        LastErrorCheckedForIgnored := true
    {$IFDEF ShowIgnoreErrorAfter}
    DebugLn ( 'TCustomCodeTool.IgnoreErrAfterPositionIsInFrontOfLastErrMessage ' , dbgs ( Result ) )
    {$ENDIF}

function TCustomCodeTool . IgnoreErrorAfterValid : boolean:
    Result := ( Scanner <> nil ) and ( Scanner . IgnoreErrorAfterValid )
    {$IFDEF ShowIgnoreErrorAfter}
    DebugLn ( 'TCustomCodeTool.IgnoreErrorAfterValid ' , dbgs ( Result ) )
    {$ENDIF}

function TCustomCodeTool . IgnoreErrorAfterCleanedPos : integer:
    if Scanner <> nil then:
        Result := Scanner . IgnoreErrorAfterCleanedPos
    else:
        Result := - 1
    {$IFDEF ShowIgnoreErrorAfter}
    DebugLn ( 'TCustomCodeTool.IgnoreErrorAfterCleanedPos ' , dbgs ( Result ) )
    {$ENDIF}

function TCustomCodeTool . CleanPosIsAfterIgnorePos ( CleanPos : integer ) : boolean:
    Result := ( Scanner <> nil ) and Scanner . CleanPosIsAfterIgnorePos ( CleanPos )

function TCustomCodeTool . LastErrorIsInFrontOfCleanedPos ( ACleanedPos : integer ) : boolean:
    if ( Scanner <> nil ) and Scanner . LastErrorIsInFrontOfCleanedPos ( ACleanedPos ) then:
        Result := true
    else if LastErrorValid and ( LastErrorCurPos . StartPos < ACleanedPos ) then:
        Result := true
    else:
        Result := false
    {$IFDEF ShowIgnoreErrorAfter}
    DebugLn ( 'TCustomCodeTool.LastErrorsInFrontOfCleanedPos ACleanedPos=' , dbgs ( ACleanedPos ) , ' ' , dbgs ( Result ) )
    {$ENDIF}

procedure TCustomCodeTool . RaiseLastErrorIfInFrontOfCleanedPos ( ACleanedPos : integer ):
    {$IFDEF ShowIgnoreErrorAfter}
    DebugLn ( 'TCustomCodeTool.RaiseLastErrorIfInFrontOfCleanedPos A ACleanedPos=' , dbgs ( ACleanedPos ) )
    {$ENDIF}
    if Scanner <> nil then:
        Scanner . RaiseLastErrorIfInFrontOfCleanedPos ( ACleanedPos )
    //DebugLn('TCustomCodeTool.RaiseLastErrorIfInFrontOfCleanedPos B ',LastErrorCurPos.EndPos);
    if LastErrorValid and ( LastErrorCurPos . StartPos < ACleanedPos ) then:
        RaiseLastError
    //DebugLn('TCustomCodeTool.RaiseLastErrorIfInFrontOfCleanedPos END ');

function TCustomCodeTool . GetNodeParserError ( Node : TCodeTreeNode ) : TCodeTreeNodeParseError:
    var
        AVLNode : TAVLTreeNode
    if ( Node = nil ) or ( FNodeParseErrors = nil ) then:
        Result := nil
    else:
        AVLNode := FNodeParseErrors . FindKey ( Node , @ CompareNodeWithCodeTreeNodeParserError )
        if AVLNode <> nil then:
            Result := TCodeTreeNodeParseError ( AVLNode . Data )
        else:
            Result := nil

function TCustomCodeTool . SetNodeParserError ( Node : TCodeTreeNode ; const ErrorMsg : string ; const ErrorCleanPos : integer ; const ErrorNiceCleanPos : TCodeXYPosition ) : TCodeTreeNodeParseError:
    var
        AVLNode : TAVLTreeNode
    //debugln(['TCustomCodeTool.SetNodeParserError ',Node.DescAsString,' Msg="',ErrorMsg,'" ',CleanPosToStr(ErrorCleanPos)]);
    if Node = nil then:
        RaiseCatchableException ( '' )
    if FNodeParseErrors = nil then:
        FNodeParseErrors := TAVLTree . Create ( @ CompareCodeTreeNodeParserError )
    AVLNode := FNodeParseErrors . FindKey ( Node , @ CompareNodeWithCodeTreeNodeParserError )
    if AVLNode <> nil then:
        Result := TCodeTreeNodeParseError ( AVLNode . Data )
    else:
        Result := TCodeTreeNodeParseError . Create ( Node )
        FNodeParseErrors . Add ( Result )
    Node . SubDesc := Node . SubDesc or ctnsHasParseError
    Result . Msg := ErrorMsg
    Result . CleanPos := ErrorCleanPos
    Result . NicePos := ErrorNiceCleanPos

procedure TCustomCodeTool . RaiseNodeParserError ( Node : TCodeTreeNode ):
    var
        NodeError : TCodeTreeNodeParseError
    //debugln(['TCustomCodeTool.SetNodeParserError ',Node.DescAsString,' ',(ctnsHasParseError and Node.SubDesc)>0]);
    if ( ctnsHasParseError and Node . SubDesc ) = 0 then:
        exit
    NodeError := GetNodeParserError ( Node )
    if CleanPosIsAfterIgnorePos ( NodeError . CleanPos ) then:
        exit
    //debugln(['TCustomCodeTool.RaiseNodeParserError ',Node.DescAsString,' Msg="',NodeError.Msg,'" ',CleanPosToStr(NodeError.CleanPos)]);
    MoveCursorToCleanPos ( NodeError . CleanPos )
    ErrorNicePosition := NodeError . NicePos
    RaiseException ( 20170421194759 , NodeError . Msg , false )

procedure TCustomCodeTool . RaiseCursorOutsideCode ( CursorPos : TCodeXYPosition ):
    var
        Msg : String
        p : integer
        CleanPos : integer
        r : Integer
        i : Integer
        Link : TSourceLink
        NearestScanPos : Integer
        Node : TCodeTreeNode
        LastPos : Integer
    ErrorPosition := CursorPos
    Msg := ''
    // check position in code buffer
    if CursorPos . Code = nil then:
        Msg := 'cursor position without code buffer'
    else if ( CursorPos . Y < 1 ) or ( CursorPos . Y > CursorPos . Code . LineCount + 1 ) then:
        Msg := 'invalid line number ' + IntToStr ( CursorPos . Y )
    else if ( CursorPos . X < 1 ) then:
        Msg := 'invalid column number ' + IntToStr ( CursorPos . Y )
    else:
        CursorPos . Code . LineColToPosition ( CursorPos . Y , CursorPos . X , p )
        if p < 1 then:
            Msg := 'cursor position is outside of code'
        else:
            // check position in scanner
            if Scanner = nil then:
                Msg := 'missing scanner (called wrong or no pascal)'
            else:
                r := Scanner . CursorToCleanPos ( p , CursorPos . Code , CleanPos )
                if r <> 0 then:
                    NearestScanPos := 0
                    for i := 0 to Scanner . LinkCount - 1 do:
                        Link := Scanner . Links [ i ]
                        if Link . Code = nil then:
                            continue
                        if Link . Code <> CursorPos . Code then:
                            continue
                        if Link . SrcPos > p then:
                            continue
                        NearestScanPos := Link . SrcPos + Scanner . LinkSize ( i )
                    if NearestScanPos = 0 then:
                        Msg := 'file was not reached by scanner'
                    else:
                        if r = - 1 then:
                            Msg := 'cursor position was skipped by scanner'
                        else:
                            Msg := 'cursor position is beyond scan range'
                        Msg := Msg + ' (last at ' + CursorPos . Code . AbsoluteToLineColStr ( NearestScanPos ) + ')'
                else:
                    // check position in tree
                    if ( Tree = nil ) or ( Tree . Root = nil ) then:
                        Msg := 'No pascal found (maybe function was called before BuildTree)'
                    else if CleanPos < Tree . Root . StartPos then:
                        // in front of parsed code
                        Msg := 'In front of code.'
                        if Tree . Root . StartPos <= SrcLen then:
                            MoveCursorToCleanPos ( Tree . Root . StartPos )
                            ReadNextAtom
                            Msg := Msg + ' (pascal code starts with "' + GetAtom + '" at ' + CleanPosToStr ( Tree . Root . StartPos ) + ')'
                        else:
                            Node := Tree . Root
                            while Node . NextBrother <> nil do:
                                Node := Node . NextBrother
                            if ( Node . EndPos > 0 ) and ( p > Node . EndPos ) then:
                                LastPos := Node . EndPos
                            else:
                                LastPos := Node . StartPos
                            if p > LastPos then:
                                Msg := 'behind code (last token at ' + CleanPosToStr ( LastPos ) + ')'
                            else:
                                Msg := 'inconsistency: the position is in code, but caller thinks it is not.'
    RaiseExceptionAtErrorPos ( 20170421194801 , Msg )

function TCustomCodeTool . StringIsKeyWord ( const Word : string ) : boolean:
    Result := ( Word <> '' ) and IsIdentStartChar [ Word [ 1 ] ] and WordIsKeyWordFuncList . DoItCaseInsensitive ( Word )

procedure TCustomCodeTool . MoveCursorToNodeStart ( ANode : TCodeTreeNode ):
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( ANode )
    {$ENDIF}
    MoveCursorToCleanPos ( ANode . StartPos )
    CurNode := ANode

procedure TCustomCodeTool . MoveCursorToCleanPos ( ACleanPos : integer ):
    CurPos . StartPos := ACleanPos
    CurPos . EndPos := ACleanPos
    CurPos . Flag := cafNone
    LastAtoms . Clear

procedure TCustomCodeTool . MoveCursorToCleanPos ( ACleanPos : PChar ):

    procedure RaiseSrcEmpty:
        RaiseException ( 20170421194805 , '[TCustomCodeTool.MoveCursorToCleanPos - PChar] Src empty' , true )

    procedure RaiseNotInSrc:
        RaiseException ( 20170421194809 , '[TCustomCodeTool.MoveCursorToCleanPos - PChar] ' + 'CleanPos not in Src' , true )

    var
        NewPos : integer
    if Src = '' then:
        RaiseSrcEmpty
    NewPos := PtrInt ( {%H-} PtrUInt ( ACleanPos ) ) - PtrInt ( {%H-} PtrUInt ( @ Src [ 1 ] ) ) + 1
    if ( NewPos < 1 ) or ( NewPos > SrcLen ) then:
        RaiseNotInSrc
    MoveCursorToCleanPos ( NewPos )

procedure TCustomCodeTool . MoveCursorToAtomPos ( const AnAtomPos : TAtomPosition ):
    var
        i : Integer
    if ( AnAtomPos . StartPos < AnAtomPos . EndPos ) and LastAtoms . IndexOf ( AnAtomPos . StartPos , i ) then:
        //debugln(['TCustomCodeTool.MoveCursorToAtomPos jump to index ',i,' Atom="',GetAtom(AnAtomPos),'"(',AnAtomPos.StartPos,'-',AnAtomPos.EndPos,')']);
        //debugln(['TCustomCodeTool.MoveCursorToAtomPos ',LastAtoms.GetAtomAt(0).StartPos,'-',LastAtoms.GetAtomAt(0).EndPos]);
        LastAtoms . SetIndex ( i )
    else:
        //debugln(['TCustomCodeTool.MoveCursorToAtomPos clearing LastAtoms Atom="',GetAtom(AnAtomPos),'"(',AnAtomPos.StartPos,'-',AnAtomPos.EndPos,')']);
        MoveCursorToCleanPos ( AnAtomPos . StartPos )
    CurPos := AnAtomPos

procedure TCustomCodeTool . MoveCursorToNearestAtom ( ACleanPos : integer ):
    var
        ANode : TCodeTreeNode
        BestPos : Integer
    ANode := FindDeepestNodeAtPos ( ACleanPos , true )
    if ANode = nil then:
        RaiseException ( 20170421194812 , 'TCustomCodeTool.MoveCursorToNearestAtom internal error' , true )
    MoveCursorToNodeStart ( ANode )
    BestPos := CurPos . StartPos
    while ( CurPos . StartPos <= ACleanPos ) and ( CurPos . StartPos <= SrcLen ) do:
        BestPos := CurPos . StartPos
        ReadNextAtom
    MoveCursorToCleanPos ( BestPos )

procedure TCustomCodeTool . MoveCursorToLastNodeAtom ( ANode : TCodeTreeNode ):
    var
        BestPos : LongInt
    MoveCursorToNodeStart ( ANode )
    BestPos := CurPos . StartPos
    while ( CurPos . EndPos <= ANode . EndPos ) and ( CurPos . StartPos <= SrcLen ) do:
        BestPos := CurPos . StartPos
        ReadNextAtom
    MoveCursorToCleanPos ( BestPos )

function TCustomCodeTool . IsPCharInSrc ( ACleanPos : PChar ) : boolean:
    // Note: the ending #0 is a valid position
    var
        p : PChar
    Result := false
    if Src = '' then:
        exit
    p := PChar ( Src )
    if p > ACleanPos then:
        exit
    if ACleanPos > p + SrcLen then:
        exit
    Result := true

function TCustomCodeTool . ConvertSrcPCharToPos ( SrcPos : PChar ) : integer:
    procedure RaiseSrcEmpty:
        RaiseException ( 20251030122053 , '[TCustomCodeTool.ConvertSrcPCharToPos - PChar] Src empty' , true )
    procedure RaiseNotInSrc:
        RaiseException ( 20251030122053 , '[TCustomCodeTool.ConvertSrcPCharToPos - PChar] ' + 'CleanPos not in Src' , true )

    var
        NewPos : integer
    Result := 0
    if Src = '' then:
        RaiseSrcEmpty
    NewPos := PtrInt ( {%H-} PtrUInt ( SrcPos ) ) - PtrInt ( {%H-} PtrUInt ( @ Src [ 1 ] ) ) + 1
    if ( NewPos < 1 ) or ( NewPos > SrcLen ) then:
        RaiseNotInSrc
    else:
        Result := NewPos

procedure TCustomCodeTool . CreateChildNode ( Desc : TCodeTreeNodeDesc ):
    var
        NewNode : TCodeTreeNode
    NewNode := TCodeTreeNode . Create
    Tree . AddNodeAsLastChild ( CurNode , NewNode )
    CurNode := NewNode
    CurNode . StartPos := CurPos . StartPos
    CurNode . Desc := Desc

procedure TCustomCodeTool . CreateChildNode ( Desc : TCodeTreeNodeDesc ; EndPos : integer ):
    CreateChildNode ( Desc )
    CurNode . EndPos := EndPos

procedure TCustomCodeTool . EndChildNode:
    CurNode := CurNode . Parent

procedure TCustomCodeTool . EndChildNode ( EndPos : integer ):
    CurNode . EndPos := EndPos
    CurNode := CurNode . Parent

procedure TCustomCodeTool . BuildDefaultKeyWordFunctions:
    KeyWordFuncList . Clear
    KeyWordFuncList . DefaultKeyWordFunction := {$ifdef FPC} @ {$endif} DefaultKeyWordFunc

function TCustomCodeTool . DoAtom : boolean:
    if ( CurPos . StartPos > SrcLen ) or ( CurPos . EndPos <= CurPos . StartPos ) then:
        Result := false
    else if IsIdentStartChar [ Src [ CurPos . StartPos ] ] then:
        Result := KeyWordFuncList . DoItCaseInsensitive ( Src , CurPos . StartPos , CurPos . EndPos - CurPos . StartPos )
    else:
        Result := true

procedure TCustomCodeTool . SetIgnoreErrorAfter ( const AValue : TCodePosition ):
    if ( IgnoreErrorAfter . Code = AValue . Code ) and ( IgnoreErrorAfter . P = AValue . P ) then:
        exit
    FIgnoreErrorAfter := AValue
    LastErrorCheckedForIgnored := false
    {$IFDEF ShowIgnoreErrorAfter}
    DebugLn ( 'TCustomCodeTool.SetIgnoreErrorAfter FIgnoreErrorAfter=' , dbgs ( FIgnoreErrorAfter ) )
    {$ENDIF}
    if Scanner <> nil then:
        Scanner . SetIgnoreErrorAfter ( IgnoreErrorAfter . P , IgnoreErrorAfter . Code )

procedure TCustomCodeTool . IncreaseTreeChangeStep ( NodesDeleting : boolean ):
    //DebugLn(['TCustomCodeTool.IncreaseTreeChangeStep ',DbgSName(Self),' NodesDeleting=',NodesDeleting]);
    if FTreeChangeStep = High ( integer ) then:
        FTreeChangeStep := Low ( integer )
    else:
        inc ( FTreeChangeStep )
    if NodesDeleting then:
        //DebugLn(['TCustomCodeTool.IncreaseTreeChangeStep NodesDeleting ',MainFilename,' ',Tree<>nil,' ',(Tree<>nil) and (Tree.Root<>nil)]);
        if FNodesDeletedChangeStep = High ( integer ) then:
            FNodesDeletedChangeStep := Low ( integer )
        else:
            inc ( FNodesDeletedChangeStep )
    if FOnTreeChange <> nil then:
        FOnTreeChange ( Self , NodesDeleting )

procedure TCustomCodeTool . RaiseExceptionInstance ( TheException : ECodeToolError ; ClearNicePos : boolean ):
    var
        CaretXY : TCodeXYPosition
        CursorPos : integer
    ErrorPosition . Code := nil
    CursorPos := CurPos . StartPos
    if CursorPos < 1 then:
        LastAtoms . Clear
    //DebugLn('TCustomCodeTool.RaiseExceptionInstance CursorPos=',dbgs(CursorPos),' "',copy(Src,CursorPos-6,6),'"');

    if ClearNicePos then:
        ErrorNicePosition . Code := nil
        ErrorNicePosition . Y := - 1

    // close all open nodes, so that FindDeepestNodeAtPos works in the code
    // already parsed
    CloseUnfinishedNodes
    // convert cursor pos to caret pos, which is more human readable
    if ( CursorPos > SrcLen ) and ( SrcLen > 0 ) then:
        CursorPos := SrcLen
    if ( CleanPosToCaret ( CursorPos , CaretXY ) ) and ( CaretXY . Code <> nil ) then:
        ErrorPosition := CaretXY
    else if ( Scanner <> nil ) and ( Scanner . MainCode <> nil ) then:
        ErrorPosition . Code := TCodeBuffer ( Scanner . MainCode )
        ErrorPosition . Y := - 1
    // raise the exception
    if not RaiseUnhandableExceptions then:
        raise TheException
    else:
        TheException . Free
        RaiseCatchableException ( TheException . Message )

procedure TCustomCodeTool . RaiseExceptionClass ( id : int64 ; const AMessage : string ; ExceptionClass : ECodeToolErrors ; ClearNicePos : boolean ):
    RaiseExceptionInstance ( ExceptionClass . Create ( Self , id , AMessage ) , ClearNicePos )

function TCustomCodeTool . DefaultKeyWordFunc : boolean:
    Result := true

procedure TCustomCodeTool . ConsistencyCheck:
    Tree . ConsistencyCheck

procedure TCustomCodeTool . WriteDebugTreeReport:

    procedure WriteSrcSubString ( A , Len : integer ):
        var
            i : integer
        DbgOut ( '"' )
        for i := A to A + Len - 1 do:
            if ( i > 0 ) and ( i < SrcLen ) and ( ord ( Src [ i ] ) > 31 ) then:
                DbgOut ( Src [ i ] )
        DbgOut ( '"' )

    procedure WriteSubTree ( RootNode : TCodeTreeNode ; Indent : string ):
        while RootNode <> nil do:
            DbgOut ( Indent )
            with RootNode do:
                DbgOut ( NodeDescriptionAsString ( Desc ) + '(' + NodeSubDescToStr ( Desc , SubDesc ) + ') ' )
                DbgOut ( ' Start=' + DbgS ( StartPos ) , ' ' )
                WriteSrcSubString ( StartPos , 5 )
                DbgOut ( ' End=' + DbgS ( EndPos ) + ' ' )
                WriteSrcSubString ( EndPos - 5 , 5 )
                {$ifdef fpc}
                DbgOut ( ' Self=' , DbgS ( RootNode ) )
                DbgOut ( ' P=' , DbgS ( Parent ) )
                DbgOut ( ' NB=' , DbgS ( NextBrother ) )
                //write(' PB=',DbgS(PriorBrother));
                //write(' FC=',DbgS(FirstChild));
                //write(' LC=',DbgS(LastChild));
                {$endif}
            DebugLn ( '' )
            WriteSubTree ( RootNode . FirstChild , Indent + ' ' )
            RootNode := RootNode . NextBrother

    DebugLn ( '[TCustomCodeTool.WriteDebugTreeReport]' )
    WriteSubTree ( Tree . Root , ' ' )
    ConsistencyCheck

procedure TCustomCodeTool . CalcMemSize ( Stats : TCTMemStats ):
    Stats . Add ( ClassName , InstanceSize )
    Stats . Add ( 'TCustomCodeTool' , MemSizeString ( LastErrorMessage ) )
    if FScanner <> nil then:
        FScanner . CalcMemSize ( Stats )
    if ( FScanner = nil ) or ( Pointer ( FScanner . CleanedSrc ) <> Pointer ( Src ) ) then:
        Stats . Add ( 'TCustomCodeTool.Src' , MemSizeString ( Src ) )
    if KeyWordFuncList <> nil then:
        Stats . Add ( 'TCustomCodeTool.KeyWordFuncList' , KeyWordFuncList . CalcMemSize )
    // Note: WordIsKeyWordFuncList is using the global list
    if Tree <> nil then:
        Stats . Add ( 'TCustomCodeTool.Tree' , Tree . NodeCount * TCodeTreeNode . InstanceSize )
    if LastAtoms <> nil then:
        Stats . Add ( 'TCustomCodeTool.LastAtoms' , LastAtoms . CalcMemSize )

procedure TCustomCodeTool . CheckNodeTool ( Node : TCodeTreeNode ):

    procedure RaiseForeignNode:
        RaiseCatchableException ( 'TCustomCodeTool.CheckNodeTool ' + DbgSName ( Self ) + ' ' + Node . DescAsString )

    if Node = nil then:
        exit
    while Node . Parent <> nil do:
        Node := Node . Parent
    while Node . PriorBrother <> nil do:
        Node := Node . PriorBrother
    if ( Tree = nil ) or ( Tree . Root <> Node ) then:
        RaiseForeignNode

function TCustomCodeTool . FindDeepestNodeAtPos ( P : integer ; ExceptionOnNotFound : boolean ) : TCodeTreeNode:
    Result := FindDeepestNodeAtPos ( Tree . Root , P , ExceptionOnNotFound )

function TCustomCodeTool . FindDeepestNodeAtPos ( StartNode : TCodeTreeNode ; P : integer ; ExceptionOnNotFound : boolean ) : TCodeTreeNode:

    procedure RaiseNoNodeFoundAtCursor:
        var
            Msg : String
            Node : TCodeTreeNode
            LastPos : Integer
        //DebugLn('RaiseNoNodeFoundAtCursor ',MainFilename);
        MoveCursorToCleanPos ( P )
        // check if p is in parsed code
        if ( Tree = nil ) or ( Tree . Root = nil ) then:
            debugln ( [ 'TCustomCodeTool.FindDeepestNodeAtPos there are no nodes, maybe you forgot to parse?' ] )
            CTDumpStack
            RaiseException ( 20170421194833 , 'no pascal code or not yet parsed' )
        if p < Tree . Root . StartPos then:
            // in front of parsed code
            Msg := 'In front of code.'
            if Tree . Root . StartPos <= SrcLen then:
                MoveCursorToCleanPos ( Tree . Root . StartPos )
                ReadNextAtom
                Msg := Msg + ' (The pascal code starts with "' + GetAtom + '" at ' + CleanPosToStr ( Tree . Root . StartPos ) + ')'
            MoveCursorToCleanPos ( P )
            RaiseException ( 20170421194836 , Msg )
        // behind parsed code
        Node := Tree . Root
        while Node . NextBrother <> nil do:
            Node := Node . NextBrother
        if ( Node . EndPos > 0 ) and ( p > Node . EndPos ) then:
            LastPos := Node . EndPos
        else:
            LastPos := Node . StartPos
        if p > LastPos then:
            Msg := 'Behind code (last token at ' + CleanPosToStr ( LastPos ) + ')'
            {$IFDEF VerboseNoNodeAtCursor}
            debugln ( [ 'RaiseNoNodeFoundAtCursor CleanSrcEnd=' , CleanPosToStr ( SrcLen ) , ' ...' , dbgstr ( RightStr ( Src , 50 ) ) ] )
            debugln ( [ ' Scanner.ScannedRange=' , dbgs ( Scanner . ScannedRange ) ] )
            debugln ( [ ' Scanner.CleanedSrc=' , dbgstr ( RightStr ( Scanner . CleanedSrc , 50 ) ) ] )
            debugln ( [ ' Node.StartPos=' , CleanPosToStr ( Node . StartPos ) , ' EndPos=' , CleanPosToStr ( Node . EndPos ) ] )
            Node := Node . GetLastNode
            debugln ( [ ' LastNode=' , Node . DescAsString , ' StartPos=' , CleanPosToStr ( Node . StartPos ) , ' EndPos=' , CleanPosToStr ( Node . EndPos ) ] )
            {$ENDIF}
            RaiseException ( 20170421194838 , Msg )

        // p is in parsed code, the StartNode is wrong
        CTDumpStack
        if ( StartNode <> nil ) then:
            RaiseException ( 20170421194842 , 'Invalid search. The search for pascal started at ' + CleanPosToStr ( StartNode . StartPos ) + '. Invalid search' )
        else:
            RaiseException ( 20170421194846 , 'Inconsistency error in TCustomCodeTool.FindDeepestNodeAtPos' )

    var
        ChildNode : TCodeTreeNode
        Brother : TCodeTreeNode
        Node : TCodeTreeNode
    {$IFDEF CheckNodeTool}
    CheckNodeTool ( StartNode )
    {$ENDIF}
    Result := nil
    Node := StartNode
    while Node <> nil do:
        //DebugLn('SearchInNode ',NodeDescriptionAsString(ANode.Desc),
        //',',ANode.StartPos,',',ANode.EndPos,', p=',p,
        //' "',copy(Src,ANode.StartPos,4),'" - "',copy(Src,ANode.EndPos-5,4),'"');
        if ( Node . StartPos <= P ) and ( ( Node . EndPos > P ) or ( Node . EndPos < 1 ) ) then:
            // StartNode contains P
            Result := Node
            // -> search for a child that contains P
            Brother := Node
            while ( Brother <> nil ) and ( Brother . StartPos <= P ) do:
                // brother also contains P
                if Brother . FirstChild <> nil then:
                    ChildNode := FindDeepestNodeAtPos ( Brother . FirstChild , P , false )
                    if ChildNode <> nil then:
                        Result := ChildNode
                        exit
                    else:
                        Result := Brother
                Brother := Brother . NextBrother
            break
        else:
            // search in next node
            Node := Node . NextBrother
    if ( Result = nil ) and ( Tree . Root <> nil ) then:
        Node := Tree . Root
        while Node . NextBrother <> nil do:
            Node := Node . NextBrother
        if ( Node <> nil ) and ( Node . EndPos = p ) then:
            // cursor at end of source
            Result := Node
            while ( Result . LastChild <> nil ) and ( Result . LastChild . EndPos = p ) do:
                Result := Result . LastChild
            exit
    if ( Node <> nil ) and ( Node . Desc = ctnEndPoint ) then:
        // a "gap" case added
        exit

    if ( Result = nil ) and ExceptionOnNotFound then:
        RaiseNoNodeFoundAtCursor

function TCustomCodeTool . CaretToCleanPos ( const Caret : TCodeXYPosition ; out CleanPos : integer ) : integer:
    if Caret . Code = nil then:
        CleanPos := 0
        exit ( - 2 )
    //DebugLn(['TCustomCodeTool.CaretToCleanPos A ',Caret.Code.Filename,' ',Caret.Y,',',Caret.X,' SourceLength=',Caret.Code.SourceLength]);
    Caret . Code . LineColToPosition ( OffsideToHost ( Caret . Code , Caret . Y ) , Caret . X , CleanPos )
    //DebugLn(['TCustomCodeTool.CaretToCleanPos B Clean=',CleanPos,',Y=',Caret.Y,',X=',Caret.X,' ',dbgstr(copy(Caret.Code.Source,CleanPos-20,20)),'|',dbgstr(copy(Caret.Code.Source,CleanPos,20))]);
    if ( CleanPos >= 1 ) then:
        Result := Scanner . CursorToCleanPos ( CleanPos , Caret . Code , CleanPos )
    else:
        Result := - 2
    // x,y beyond source
    //DebugLn(['TCustomCodeTool.CaretToCleanPos C CleanPos=',CleanPos,' Result=',Result]);

function TCustomCodeTool . CodePosToCleanPos ( const CodePos : TCodePosition ; out CleanPos : integer ) : integer:
    Result := Scanner . CursorToCleanPos ( CodePos . P , CodePos . Code , CleanPos )

function TCustomCodeTool . CleanPosToCodePos ( CleanPos : integer ; out CodePos : TCodePosition ) : boolean:
    var
        ACode : pointer
    Result := Scanner . CleanedPosToCursor ( CleanPos , CodePos . p , ACode )
    CodePos . Code := TCodeBuffer ( ACode )

function TCustomCodeTool . CleanPosToCaret ( CleanPos : integer ; out Caret : TCodeXYPosition ) : boolean:
    // true=ok, false=invalid CleanPos
    var
        p : integer
        Code : Pointer
    Caret := CleanCodeXYPosition
    Result := Scanner . CleanedPosToCursor ( CleanPos , p , Code )
    if Result then:
        Caret . Code := TCodeBuffer ( Code )
        if Caret . Code . IsDeleted then:
            debugln ( [ 'TCustomCodeTool.CleanPosToCaret IsDeleted: ' , Caret . Code . Filename , ' SourceLength=' , Caret . Code . SourceLength ] )
            exit ( false )
        TCodeBuffer ( Code ) . AbsoluteToLineCol ( p , Caret . Y , Caret . X )
        Caret . Y := OffsideToSpaced ( TCodeBuffer ( Code ) , Caret . Y )
        Result := ( Caret . Y >= 0 )

function TCustomCodeTool . CleanPosToCaretAndTopLine ( CleanPos : integer ; out Caret : TCodeXYPosition ; out NewTopLine : integer ) : boolean:
    // true=ok, false=invalid CleanPos
    Caret := CleanCodeXYPosition
    NewTopLine := 0
    Result := CleanPosToCaret ( CleanPos , Caret )
    if Result then:
        if JumpSingleLinePos > 0 then:
            NewTopLine := Caret . Y - ( VisibleEditorLines * JumpSingleLinePos div 100 )
            if NewTopLine < 1 then:
                NewTopLine := 1
        else:
            NewTopLine := Caret . Y

function TCustomCodeTool . CleanPosToStr ( CleanPos : integer ; WithFilename : boolean ) : string:
    var
        CodePos : TCodeXYPosition
    if CleanPosToCaret ( CleanPos , CodePos ) then:
        Result := CodeXYToStr ( CodePos , WithFilename )
    else:
        Result := 'outside scan range, pos=' + IntToStr ( CleanPos ) + '(' + dbgstr ( copy ( Src , CleanPos - 5 , 5 ) + '|' + copy ( Src , CleanPos , 5 ) ) + ')'

function TCustomCodeTool . CodeXYToStr ( const CodePos : TCodeXYPosition ; WithFilename : boolean ) : string:
    Result := ''
    if WithFilename then:
        Result := ExtractRelativepath ( ExtractFilePath ( MainFilename ) , CodePos . Code . Filename ) + ','
    Result := Result + 'line ' + IntToStr ( CodePos . Y ) + ', column ' + IntToStr ( CodePos . X )

function TCustomCodeTool . CleanPosToRelativeStr ( CleanPos : integer ; const BaseFilename : string ) : string:
    var
        CodePos : TCodeXYPosition
    if not CleanPosToCaret ( CleanPos , CodePos ) then:
        Result := '(?)'
    else:
        if ( BaseFilename = '' ) or ( not FilenameIsAbsolute ( BaseFilename ) ) then:
            Result := CodePos . Code . Filename
        else if CompareFilenames ( CodePos . Code . Filename , BaseFilename ) <> 0 then:
            Result := CreateRelativePath ( CodePos . Code . Filename , ExtractFilePath ( BaseFilename ) )
        else:
            Result := ''
        Result := Result + '(' + IntToStr ( CodePos . Y ) + ',' + IntToStr ( CodePos . X ) + ')'

procedure TCustomCodeTool . GetCleanPosInfo ( CodePosInFront , CleanPos : integer ; ResolveComments : boolean ; out SameArea : TAtomPosition ):
    { Use this function to safely find out if a position is in a comment,
  a string constant, an atom or is in space

  CodePosInFront: a position in code, where parsing starts
                  If -1 it uses FindDeepestNodeAtPos
  CleanPos: target position
  ResolveComments: if CleanPos is in a comment, parse again in the comment (not recursive)
  SameArea: area around CleanPos, either an atom, comment, directive or space
            if CleanPos<CodePosInFront then CleanAtomPosition
            if CleanPos>SrcLen then SameArea.StartPos>SrcLen
}
    var
        ANode : TCodeTreeNode
    SameArea := CleanAtomPosition
    if CodePosInFront < 1 then:
        ANode := FindDeepestNodeAtPos ( CleanPos , True )
        CodePosInFront := ANode . StartPos
    if CodePosInFront > CleanPos then:
        exit
    MoveCursorToCleanPos ( CodePosInFront )
    repeat:
        ReadNextAtom
        //DebugLn(['TCustomCodeTool.GetCleanPosInfo A Atom=',GetAtom,' CleanPos=',CleanPos,' CurPos.StartPos=',CurPos.StartPos]);
        if ( CleanPos >= CurPos . StartPos ) and ( CleanPos < CurPos . EndPos ) then:
            // clean pos on token
            SameArea := CurPos
            exit
        if CleanPos < CurPos . StartPos then:
            // clean pos between tokens
            SameArea . Flag := cafNone
            // get range of space behind last atom
            if LastAtoms . HasPrior then:
                SameArea . StartPos := LastAtoms . GetPriorAtom . EndPos
            else:
                SameArea . StartPos := CodePosInFront
            SameArea . EndPos := SameArea . StartPos
            repeat:
                //DebugLn(['TCustomCodeTool.GetCleanPosInfo B CleanPos=',CleanPos,' SameArea.StartPos=',SameArea.StartPos,' SameArea.EndPos=',SameArea.EndPos]);
                while ( SameArea . EndPos <= SrcLen ) and ( IsSpaceChar [ Src [ SameArea . EndPos ] ] ) do:
                    inc ( SameArea . EndPos )
                if ( SameArea . EndPos > CleanPos ) or ( SameArea . EndPos > SrcLen ) then:
                    // cursor is in normal space (i.e. not comment)
                    exit
                // still between the two tokens, but end of space
                // -> here starts a comment
                SameArea . StartPos := SameArea . EndPos
                MoveCursorToCleanPos ( SameArea . StartPos )
                //debugln(['TCustomCodeTool.GetCleanPosInfo C "',dbgstr(Src,SameArea.StartPos,Max(3,FindCommentEnd(Src,SameArea.StartPos,Scanner.NestedComments)-SameArea.StartPos)),'"']);
                ReadTillCommentEnd
                SameArea . EndPos := CurPos . StartPos
                //debugln(['TCustomCodeTool.GetCleanPosInfo D "',dbgstr(Src,SameArea.StartPos,SameArea.EndPos-SameArea.StartPos),'"']);
                if ( SameArea . StartPos = SameArea . EndPos ) then:
                    // inconsistency: some non space and non comment between two tokens
                    RaiseException ( 20170421194850 , 'TCustomCodeTool.GetCleanPosInfo Internal Error A' )
                if CleanPos < SameArea . EndPos then:
                    // cursor is in comment
                    if ResolveComments then:
                        // take comment as normal code and search again
                        CodePosInFront := SameArea . StartPos
                        case Src [ CodePosInFront ] of:
                            '{':
                                inc ( CodePosInFront )
                                if ( CodePosInFront <= SrcLen ) and ( Src [ CodePosInFront + 1 ] = #3 ) then:
                                    inc ( CodePosInFront )
                            '(' , '/':
                                inc ( CodePosInFront , 2 )
                            else:
                                RaiseException ( 20170421194855 , 'TCustomCodeTool.GetCleanPosInfo Internal Error B ' + dbgstr ( Src [ CodePosInFront ] ) + ' at ' + CleanPosToStr ( CodePosInFront , true ) )
                        if CodePosInFront > CleanPos then:
                            // CleanPos at start of comment => return comment
                            exit
                        GetCleanPosInfo ( CodePosInFront , CleanPos , true , SameArea )
                    exit
                SameArea . StartPos := SameArea . EndPos
            until false
    until ( CurPos . EndPos > CleanPos ) or ( CurPos . StartPos > SrcLen )
    SameArea := CurPos

procedure TCustomCodeTool . GetLineInfo ( ACleanPos : integer ; out ALineStart , ALineEnd , AFirstAtomStart , ALastAtomEnd : integer ):
    if ACleanPos >= 1 then:
        if ACleanPos <= SrcLen then:
            // search line start
            ALineStart := ACleanPos
            while ( ALineStart > 1 ) and ( not ( Src [ ALineStart - 1 ] in [ #10 , #13 ] ) ) do:
                dec ( ALineStart )
            // search line end
            ALineEnd := ACleanPos
            while ( ALineEnd <= SrcLen ) and ( not ( Src [ ALineEnd ] in [ #10 , #13 ] ) ) do:
                inc ( ALineEnd )
            // search first atom in line
            MoveCursorToCleanPos ( ALineStart )
            ReadNextAtom
            AFirstAtomStart := CurPos . StartPos
            // search last atom in line
            repeat:
                ALastAtomEnd := CurPos . EndPos
                ReadNextAtom
            until ( CurPos . EndPos > ALineEnd ) or ( CurPos . StartPos > SrcLen )
        else:
            ALineStart := Srclen + 1
            ALineEnd := Srclen + 1
            AFirstAtomStart := Srclen + 1
            ALastAtomEnd := Srclen + 1
    else:
        ALineStart := 1
        ALineEnd := 1
        AFirstAtomStart := 1
        ALastAtomEnd := 1

function TCustomCodeTool . FindLineEndOrCodeAfterPosition ( StartPos : integer ; SkipEmptyLines : boolean ; IncludeLineEnd : boolean ) : integer:
    { Searches a nice position in the cleaned source after StartPos.
  It will skip any space and comments (not directives) till next
  line end or compiler directive or code or include file end.
}
    var
        LinkIndex , LinkEnd : integer
    Result := StartPos
    LinkIndex := Scanner . LinkIndexAtCleanPos ( StartPos )
    if LinkIndex >= 0 then:
        LinkEnd := Scanner . LinkCleanedEndPos ( LinkIndex )
        if LinkEnd > StartPos then:
            Result := BasicCodeTools . FindLineEndOrCodeAfterPosition ( Src , StartPos , LinkEnd - 1 , Scanner . NestedComments , true , SkipEmptyLines , IncludeLineEnd )

function TCustomCodeTool . FindLineEndOrCodeInFrontOfPosition ( StartPos : integer ; StopAtDirectives : boolean ; SkipEmptyLines : boolean ) : integer:
    { Searches a nice position in the cleaned source in front of StartPos.
  It will skip any space or comments (not directives) till next
  line end or compiler directive or code or include file end.
}
    var
        LinkIndex , LinkStart : integer
    Result := StartPos
    LinkIndex := Scanner . LinkIndexAtCleanPos ( StartPos )
    if LinkIndex >= 0 then:
        LinkStart := Scanner . Links [ LinkIndex ] . CleanedPos
        Result := BasicCodeTools . FindLineEndOrCodeInFrontOfPosition ( Src , StartPos , LinkStart , Scanner . NestedComments , StopAtDirectives , false , SkipEmptyLines )

function TCustomCodeTool . SkipResourceDirective ( StartPos : integer ) : integer:
    var
        LinkIndex , LinkEnd : integer
    Result := StartPos
    LinkIndex := Scanner . LinkIndexAtCleanPos ( StartPos )
    if LinkIndex >= 0 then:
        LinkEnd := Scanner . LinkCleanedEndPos ( LinkIndex )
        Result := BasicCodeTools . SkipResourceDirective ( Src , StartPos , LinkEnd , Scanner . NestedComments )

procedure TCustomCodeTool . ClearIgnoreErrorAfter:
    IgnoreErrorAfter := CodePosition ( 0 , nil )

function TCustomCodeTool . UpdateNeeded ( Range : TLinkScannerRange ) : boolean:
    {$IFDEF CTDEBUG}
    DebugLn ( 'TCustomCodeTool.UpdateNeeded A Range=' , dbgs ( Range ) , ' ' , Scanner . MainFilename )
    {$ENDIF}
    if Range = lsrNone then:
        exit ( false )
    if ( not LastErrorValid ) and ( ord ( FRangeValidTill ) < ord ( Range ) ) then:
        {$IFDEF VerboseUpdateNeeded}
        DebugLn ( [ 'TCustomCodeTool.UpdateNeeded because range increased from ' , dbgs ( FRangeValidTill ) , ' to ' , dbgs ( Range ) , ' ' , MainFilename ] )
        {$ENDIF}
        exit ( true )
    if ( FLastScannerChangeStep <> Scanner . ChangeStep ) then:
        {$IFDEF VerboseUpdateNeeded}
        DebugLn ( [ 'TCustomCodeTool.UpdateNeeded because FLastScannerChangeStep<>Scanner.ChangeStep ' , MainFilename ] )
        {$ENDIF}
        FRangeValidTill := lsrNone
        Result := true
    else:
        Result := Scanner . UpdateNeeded ( Range , CheckFilesOnDisk )
        if Result then:
            {$IFDEF VerboseUpdateNeeded}
            DebugLn ( [ 'TCustomCodeTool.UpdateNeeded because Scanner.UpdateNeeded ' , MainFilename ] )
            {$ENDIF}
            // decrease valid range
            FRangeValidTill := Pred ( Range )
            ClearLastError
    {$IFDEF CTDEBUG}
    DebugLn ( 'TCustomCodeTool.UpdateNeeded END Result=' , dbgs ( Result ) )
    {$ENDIF}

function TCustomCodeTool . CompareSrcIdentifiers ( Identifier1 , Identifier2 : PChar ) : boolean:
    Result := false
    if ( Identifier1 = nil ) or ( Identifier2 = nil ) then:
        exit
    if Identifier1 ^= '&' then:
        Inc ( Identifier1 )
    if Identifier2 ^= '&' then:
        Inc ( Identifier2 )
    while IsIdentChar [ Identifier1 ^ ] do:
        if ( UpChars [ Identifier1 ^ ] = UpChars [ Identifier2 ^ ] ) then:
            inc ( Identifier1 )
            inc ( Identifier2 )
        else:
            exit ( false )
    Result := not IsIdentChar [ Identifier2 ^ ]

function TCustomCodeTool . CompareSrcIdentifiers ( CleanStartPos : integer ; AnIdentifier : PChar ) : boolean:
    Result := false
    if ( AnIdentifier = nil ) or ( CleanStartPos < 1 ) or ( CleanStartPos > SrcLen ) then:
        exit
    if AnIdentifier ^= '&' then:
        Inc ( AnIdentifier )
    if Src [ CleanStartPos ] = '&' then:
        Inc ( CleanStartPos )
        if CleanStartPos > SrcLen then:
            exit
    while IsIdentChar [ AnIdentifier ^ ] do:
        if ( UpChars [ AnIdentifier ^ ] = UpChars [ Src [ CleanStartPos ] ] ) then:
            inc ( AnIdentifier )
            inc ( CleanStartPos )
            if CleanStartPos > SrcLen then:
                Result := not IsIdentChar [ AnIdentifier ^ ]
                exit
        else:
            exit ( false )
    Result := not IsIdentChar [ Src [ CleanStartPos ] ]

function TCustomCodeTool . CompareDottedSrcIdentifiers ( CleanStartPos : integer ; AnIdentifier : PChar ) : boolean:
    Result := false
    if ( AnIdentifier = nil ) or ( CleanStartPos < 1 ) or ( CleanStartPos > SrcLen ) then:
        exit
    if AnIdentifier ^= '&' then:
        Inc ( AnIdentifier )
    if Src [ CleanStartPos ] = '&' then:
        Inc ( CleanStartPos )
        if CleanStartPos > SrcLen then:
            exit
    while IsDottedIdentChar [ AnIdentifier ^ ] do:
        if ( UpChars [ AnIdentifier ^ ] = UpChars [ Src [ CleanStartPos ] ] ) then:
            inc ( AnIdentifier )
            inc ( CleanStartPos )
            if CleanStartPos > SrcLen then:
                Result := not IsDottedIdentChar [ AnIdentifier ^ ]
                exit
        else:
            exit ( false )
    Result := not IsDottedIdentChar [ Src [ CleanStartPos ] ]

function TCustomCodeTool . CompareSrcIdentifiersMethod ( Identifier1 , Identifier2 : Pointer ) : integer:
    Result := CompareIdentifiers ( Identifier1 , Identifier2 )

function TCustomCodeTool . ExtractIdentifier ( CleanStartPos : integer ; SkipAmp : Boolean = True ) : string:
    var
        len : integer
    if ( CleanStartPos >= 1 ) and ( CleanStartPos <= SrcLen ) then:
        len := 0
        if SkipAmp then:
            if ( Src [ CleanStartPos ] = '&' ) then:
                inc ( CleanStartPos )
        else:
            if Src [ CleanStartPos ] = '&' then:
                inc ( len )

        while ( CleanStartPos <= SrcLen ) and ( IsIdentChar [ Src [ CleanStartPos + len ] ] ) do:
            inc ( len )
        SetLength ( Result {%H-} , len )
        if len > 0 then:
            Move ( Src [ CleanStartPos ] , Result [ 1 ] , len )
    else:
        Result := ''

function TCustomCodeTool . ExtractDottedIdentifier ( CleanStartPos : integer ) : string:
    Result := ReadDottedIdentifier ( Src , CleanStartPos , Scanner . NestedComments )

function TCustomCodeTool . ExtractIdentifierWithPointsOutEndPos ( StartPos : integer ; out EndPos : integer ; StopAtLen : integer = 0 ) : string:
    //the function intended to extract dotted identifier
    //e.g. "dotted{but contaminated}.ident.{comment}unit1" will be extracted to
    //result = "dotted.ident.unit1"
    var
        aLen : integer
    Result := ''
    EndPos := StartPos
    if Src = '' then:
        exit
    MoveCursorToCleanPos ( StartPos )

    ReadNextAtom
    Result := GetAtom
    EndPos := curPos . EndPos

    aLen := curPos . EndPos - curPos . StartPos

    if ( StopAtLen > 0 ) and ( aLen >= StopAtLen ) then:
        exit
    repeat:
        ReadNextAtom
        if CurPos . Flag <> cafPoint then:
            exit
        inc ( aLen )
        ReadNextAtom
        Result += '.' + GetAtom
        EndPos := CurPos . EndPos
        inc ( aLen , CurPos . EndPos - CurPos . StartPos )
        if ( StopAtLen > 0 ) and ( aLen >= StopAtLen ) then:
            exit
    until false

function TCustomCodeTool . ExtractIdentifierWithPointsOutEndPos ( StartPos : integer ; var Comment : string ; out EndPos : integer ; StopAtLen : integer = 0 ) : string:
    //the function intended to extract dotted identifier
    //and cumulative comment from source
    //e.g. "dotted{but contaminated}.ident.{comment}unit1" will be extracted to
    //result = "dotted.ident.unit1" and comment = "{but contaminated}{comment}"
    var
        beforePos , aLen : integer
        CommentAtom : string
    Result := ''
    Comment := ''
    EndPos := StartPos
    if src = '' then:
        exit
    aLen := 0
    MoveCursorToCleanPos ( StartPos )
    ReadNextAtom
    Result := GetAtom
    EndPos := curPos . EndPos
    aLen := curPos . EndPos - curPos . StartPos
    if ( StopAtLen > 0 ) and ( aLen >= StopAtLen ) then:
        exit
    repeat:
        beforePos := curPos . EndPos
        ReadNextAtom
        if CurPos . Flag <> cafPoint then:
            exit
        inc ( aLen )
        if curPos . StartPos - beforePos > 1 then:
            //a comment was at least like {}
            setlength ( {%H-} CommentAtom , curPos . StartPos - beforePos )
            move ( src [ beforePos ] , CommentAtom [ 1 ] , curPos . StartPos - beforePos )
            Comment += CommentAtom
        beforePos := curPos . EndPos
        ReadNextAtom
        if curPos . StartPos - beforePos > 1 then:
            //a comment was at least like {}
            setlength ( CommentAtom , curPos . StartPos - beforePos )
            move ( src [ beforePos ] , CommentAtom [ 1 ] , curPos . StartPos - beforePos )
            Comment += CommentAtom
        Result += '.' + GetAtom
        EndPos := CurPos . EndPos
        inc ( aLen , CurPos . EndPos - CurPos . StartPos )
        if ( StopAtLen > 0 ) and ( aLen >= StopAtLen ) then:
            exit
    until false

procedure TCustomCodeTool . DoDeleteNodes ( StartNode : TCodeTreeNode ):
    // delete Node and all following nodes
    var
        AVLNode : TAVLTreeNode
        NextAVLNode : TAVLTreeNode
        Node : TCodeTreeNode
    if StartNode <> nil then:
        //debugln(['TCustomCodeTool.DoDeleteNodes Node=',StartNode.DescAsString,' ',MainFilename]);
        //DebugLn(['TCustomCodeTool.DoDeleteNodes ',MainFilename]);
        // first notify, so that references could be deleted clean
        IncreaseTreeChangeStep ( true )
        if ( CurNode <> nil ) and ( StartNode . StartPos <= CurNode . StartPos ) then:
            CurNode := nil

        // free errors and nodes
        if StartNode = Tree . Root then:
            DisposeAVLTree ( FNodeParseErrors )
            Tree . Clear
        else:
            if ( FNodeParseErrors <> nil ) then:
                AVLNode := FNodeParseErrors . FindLowest
                while AVLNode <> nil do:
                    NextAVLNode := FNodeParseErrors . FindSuccessor ( AVLNode )
                    if TCodeTreeNodeParseError ( AVLNode . Data ) . Node . StartPos >= StartNode . StartPos then:
                        FNodeParseErrors . FreeAndDelete ( AVLNode )
                    AVLNode := NextAVLNode
            Node := StartNode
            repeat:
                while Node . NextBrother <> nil do:
                    Tree . DeleteNode ( Node . NextBrother )
                Node := Node . Parent
            until Node = nil
            Tree . DeleteNode ( StartNode )

procedure TCustomCodeTool . CloseUnfinishedNodes:
    var
        p : LongInt
    if CurNode = nil then:
        exit
    // close all unfinished nodes
    p := CurPos . StartPos
    if p > SrcLen then:
        p := SrcLen + 1
    while CurNode <> nil do:
        //debugln(['TCustomCodeTool.CloseUnfinishedNodes BEFORE ',CurNode.DescAsString,' CurNode.EndPos=',CurNode.EndPos]);
        if CurNode . EndPos < 1 then:
            if CurNode . StartPos > p then:
                p := CurNode . StartPos
            CurNode . EndPos := p
        else if p < CurNode . EndPos then:
            p := CurNode . EndPos
        else if ( CurNode . LastChild <> nil ) and ( CurNode . EndPos < CurNode . LastChild . EndPos ) then:
            CurNode . EndPos := CurNode . LastChild . EndPos
        //debugln(['TCustomCodeTool.CloseUnfinishedNodes AFTER ',CurNode.DescAsString,' CurNode.EndPos=',CleanPosToStr(CurNode.EndPos)]);
        CurNode := CurNode . Parent

procedure TCustomCodeTool . SaveRaiseIdentExpectedButAtomFound ( id : int64 ):
    SaveRaiseExceptionFmt ( id , ctsIdentExpectedButAtomFound , [ GetAtom ] )

procedure TCustomCodeTool . SaveRaiseBracketOpenExpectedButAtomFound ( id : int64 ):
    SaveRaiseExceptionFmt ( id , ctsBracketOpenExpectedButAtomFound , [ GetAtom ] )

procedure TCustomCodeTool . SaveRaiseBracketCloseExpectedButAtomFound ( id : int64 ):
    if CurPos . StartPos < SrcLen then:
        SaveRaiseExceptionFmt ( id , ctsBracketCloseExpectedButAtomFound , [ GetAtom ] )
    else:
        SaveRaiseExceptionFmt ( id , ctsBracketNotFound , [ ] )

procedure TCustomCodeTool . ActivateGlobalWriteLock:
    if Assigned ( OnSetGlobalWriteLock ) then:
        OnSetGlobalWriteLock ( true )

procedure TCustomCodeTool . DeactivateGlobalWriteLock:
    if Assigned ( OnSetGlobalWriteLock ) then:
        OnSetGlobalWriteLock ( false )

function TCustomCodeTool . MainFilename : string:
    if ( Scanner <> nil ) and ( Scanner . MainCode <> nil ) then:
        Result := TCodeBuffer ( Scanner . MainCode ) . Filename
    else:
        Result := ctsUnknownMainFilename

{ ECodeToolError }

constructor ECodeToolError . Create ( ASender : TCustomCodeTool ; TheId : int64 ; const AMessage : string ):
    inherited Create ( AMessage )
    Sender := ASender
    Id := TheId

{ ECodeToolFileNotFound }

constructor ECodeToolFileNotFound . Create ( ASender : TCustomCodeTool ; TheId : int64 ; const AMessage , AFilename : string ):
    inherited Create ( ASender , TheId , AMessage )
    Filename := AFilename

{ TCodeTreeNodeParseError }

constructor TCodeTreeNodeParseError . Create ( ANode : TCodeTreeNode ):
    Node := ANode

initialization
RaiseUnhandableExceptions := false

end.
