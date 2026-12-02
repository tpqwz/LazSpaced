{
 *****************************************************************************
  This file is part of the LazEdit package from the Lazarus IDE.

  This content of this file is licensed: Modified LGPL-2
  Or at the users choice: Modified LGPL-3
  See the file COPYING.modifiedLGPL.txt, included in the Lazarus distribution,
  for details about the license.

  Alternatively, the contents of this file may be used under the terms of the
  Mozilla Public License Version 1.1 or 2.0 http://www.mozilla.org/MPL/

  A copy used under either License can have the other Licenses removed from this
  header. A note should be added that the original file is available with the
  above choice of License.
  Used units may have to be amended according to the choice.
 *****************************************************************************
}
unit LazEditHighlighter

{$mode objfpc}
{$H+}

interface

// LazEdit
uses Classes , fgl , SysUtils , math , LazEditTextAttributes , LazEditLineItemLists , LazEditHighlighterUtils , LazClasses , LazEditTypes , LazEditMiscProcs

type

    TLazEditHighlighterAttributes = class ( TLazEditTextAttribute ):
        published
        property Foreground
        property Background
        property FrameColor

        property ForePriority
        property BackPriority
        property FramePriority

        property FrameStyle
        property FrameEdges

        property Style
        property BoldPriority
        property ItalicPriority
        property UnderlinePriority
        property StrikeOutPriority

        property OnChange
    TLazEditHighlighterAttributesClass = class of TLazEditHighlighterAttributes

    TLazEditHighlighterAttributesModifier = class ( TLazEditTextAttributeModifier ):
        published
        property Foreground
        property Background
        property FrameColor

        property ForePriority
        property BackPriority
        property FramePriority

        property FrameStyle
        property FrameEdges

        property Style
        property BoldPriority
        property ItalicPriority
        property UnderlinePriority
        property StrikeOutPriority

        property OnChange
        published
        property BackAlpha
        property ForeAlpha
        property FrameAlpha

        property StyleMask
    TLazEditHighlighterAttributesModifierClass = class of TLazEditHighlighterAttributesModifier

    TLazEditHighlighterAttributes_Eol = class ( TLazEditHighlighterAttributes ):
        published
        property ExtendPastEol

    TLazEditHighlighterAttributesModifier_Eol = class ( TLazEditHighlighterAttributesModifier ):
        published
        property ExtendPastEol

    { TLazEditStringsBase }

    TLazEditStringsBase = class ( specialize TFreeNotifyingGeneric < TStrings > ):
        protected
        function GetRange ( Index : Pointer ) : TLazEditLineItems; virtual; abstract;
        procedure PutRange ( Index : Pointer ; const ARange : TLazEditLineItems ); virtual; abstract;
        public
        destructor Destroy; override;
        procedure SendHighlightChanged ( aIndex , aCount : Integer ); virtual; abstract;
        procedure SendHighlightAttributeChanged; virtual; abstract;
        procedure SendHighlightRescanNeeded; virtual; abstract;
        function GetPChar ( ALineIndex : Integer ) : PChar
        // experimental
        // experimental
        function GetPChar ( ALineIndex : Integer ; out ALen : Integer ) : PChar; virtual; abstract;
        property Ranges [ Index : Pointer ] : TLazEditLineItems read GetRange write PutRange

    // If absent, then close
    // no open/close, e.g. quote
    // NestLevel is not known, the field in Info will be used as variable to count
    // bracket but match is missing
    // match must be on same line
    // e.g. in comment or text, higher likelihood of being unbalanced
    // Set by FindBracketPos if it knows the token can not be found on further lines
    TLazEditBracketInfoFlag = ( bfOpen , bfUniform , bfUnknownNestLevel , bfNotNestable , bfUnmatched , bfSingleLine , bfNoLanguageContext , bfForceStopSearch )
    TLazEditBracketInfoFlags = set of TLazEditBracketInfoFlag

    (* TLazEditTokenClass, TLazEditTokenDetails
     - This info is optional for Highlighters to provide.
     - TLazEditTokenDetails: absence of a detail is only meaningful if the detail
                             appears in the mask.
                           Otherwise, it simple mean: no info available on the detail.
     - GetTokenDetailsMask: A HL may provide different masks for different tokens.
     - GetTokenClassAttribute[Ex]: may ignore details
  *)
    TLazEditTokenClass = ( tcUnknown , tcWhiteSpace , tcSymbol , tcDirective , tcNumber , tcString , tcComment , tcIdentifier , tcKeyword , tcVariable , tcHeader , tcError , tcEmbedded )
    // tcWhiteSpace
    // e.g. indent in Python
    // tcIdentifier, tcKeyword
    // Word is defined in the language (e.g. Keyword "begin", or non-keyword "stdcall", "break")
    // Usually any Keyword, hardcoded in the language
    // tcSymbol
    // tcSymbol, tcIdentifier, tcKeyword
    // can be together with tdOperator: either both, or not known which
    // tcString, tcComment
    TLazEditTokenDetail = ( tdFunctionalSpace , tdKnownWord , tdReservedWord , tdBracket , tdOperator , tdAssignment , tdMultiLine )
    TLazEditTokenDetails = set of TLazEditTokenDetail

    TCharSet = set of char

    { TLazEditCustomHighlighter }
    {$WriteableConst off}

    TLazEditCustomHighlighter = class ( TLazEditAttributeOwner ):
        private
        type
            TLazEditHlUpdateFlag = ( ufConfigChanged , ufAttribChanged , ufRescanNeeded )
            TLazEditHlUpdateFlags = set of TLazEditHlUpdateFlag
        protected
        type
            TLazEditHighlighterAttachedLines = specialize TFPGList < TLazEditStringsBase >
        private
        const BRACKET_KIND_TOKEN_COUNT = 5
        BRACKET_KIND_TOKEN_QUOTE_START = 3
        BRACKET_KIND_TOKENS : array [ Boolean , 0 .. BRACKET_KIND_TOKEN_COUNT - 1 ] of string = ( ( ')' , ']' , '}' , '"' , '''' ) , ( '(' , '[' , '{' , '"' , '''' ) )
        IDENTIFIER_CHARS = TCharSet ( [ 'A' .. 'Z' , 'a' .. 'z' , '0' .. '9' , '_' ] )
        WORD_BREAK_CHARS = TCharSet ( [ #33 .. #127 ] - IDENTIFIER_CHARS - [ '#' , '$' ] )
        strict private
        FUpdateLock : integer
        FUpdateFlags : TLazEditHlUpdateFlags

        FAttachedLines : TLazEditHighlighterAttachedLines
        FCurrentLines : TLazEditStringsBase

        private
        FLineIndex : TLineIdx
        strict private
        FLineText : String
        FLinePtr : Pchar
        F_IsInNextToEOL : Boolean

        FTokenAttributeMergeResult : TLazEditTextAttributeMergeResult
        FTokenAttributeList : TLazCustomEditTextAttributeArray

        FDefaultFileFilterMask : string

        function GetIsUpdating : boolean; inline;
        procedure InternalEndUpdate

        function IsFilterFilterMaskStored : Boolean
        protected
        function __OLD_FileFilterDefaultMask : string; virtual; deprecated 'to be removed in 5.99';
        private
        procedure SetCurrentLines ( AValue : TLazEditStringsBase ); virtual;
        procedure DoAttachedLinesFreed ( Sender : TObject )
        procedure SendRescanNeededNotification; virtual;
        procedure DoStartAtLine; virtual;
        protected
        procedure DoBeginUpdate; virtual;
        procedure DoEndUpdate; virtual;
        protected
        (* ------------------ *
     * Lines / RangesList *
     * ------------------ *)
        procedure DoAttachedToLines ( Lines : TLazEditStringsBase ); virtual;
        procedure DoDetachingFromLines ( Lines : TLazEditStringsBase ); virtual;
        procedure DoCurrentLinesChanged; virtual;
        procedure RequestFullRescan

        property AttachedLines : TLazEditHighlighterAttachedLines read FAttachedLines

        (* ------------------ *
     * Current Line       *
     * ------------------ *)
        procedure InitForScanningLine; virtual;
        property CurrentLineText : string read FLineText
        property LinePtr : Pchar read FLinePtr

        property FIsInNextToEOL : Boolean read F_IsInNextToEOL
        deprecated 'use IsInNextToEOL / to be removed in 5.99'
        property IsInNextToEOL : Boolean read F_IsInNextToEOL write F_IsInNextToEOL

        protected
        (* ------------------ *
     * Token / Attributes *
     * ------------------ *)
        procedure SendAttributeChangeNotification
        procedure DoConfigChanged; virtual;
        procedure DefHighlightChange ( Sender : TObject )

        procedure MergeModifierToTokenAttribute ( var ACurrentResultAttrib : TLazCustomEditTextAttribute ; AModifierAttrib : TLazCustomEditTextAttribute ; AModifierLeftCol : integer = - 2 ; AModifierRightCol : integer = - 2 ; ASkipResultBounds : boolean = False )

        function GetDrawDivider ( Index : integer ) : TLazEditDividerDrawConfigSetting; virtual;
        function GetDividerDrawConfig ( Index : Integer ) : TLazEditDividerDrawConfig; virtual;
        (* ------------------ *
     * Brackets           *
     * ------------------ *)
        // *** CurrentLines may NOT be set for BracketKinds ***
        function GetDividerDrawConfigCount : Integer; virtual;
        function GetBracketKinds ( AnIndex : integer ; AnOpeningToken : boolean ) : String; virtual;
        protected
        (* ------------------ *
     * Language info      *
     * ------------------ *)
        function GetInstanceLanguageName : string; virtual;
        function GetInitialDefaultFileFilterMask : string; virtual;
        function GetIdentChars : TCharSet; virtual;
        function GetSampleSource : string; virtual;
        function GetWordBreakChars : TCharSet; virtual;
        public
        constructor Create ( AnOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Assign ( ASource : TPersistent ); override;
        procedure BeginUpdate; inline;
        procedure EndUpdate; inline;
        property IsUpdating : boolean read GetIsUpdating

        procedure ConfigChanged

        (* ------------------ *
     * Lines / RangesList *
     * ------------------ *)

        procedure AttachToLines ( ALines : TLazEditStringsBase ); virtual;
        procedure DetachFromLines ( ALines : TLazEditStringsBase ); virtual;
        property CurrentLines : TLazEditStringsBase read FCurrentLines write SetCurrentLines

        public
        (* ------------------ *
     * Current Line       *
     * ------------------ *)
        procedure StartAtLineIndex ( ALineIdx : TLineIdx )
        // 0 based
        procedure ContinueNextLine
        // To be called at EOL; does not read the range
        procedure SetAlternativeLineTextForGetTokens ( const AnInjectedText : String ; ALineIdx : TLineIdx )
        experimental
        property LineIndex : TLineIdx read FLineIndex

        procedure Next; virtual; abstract;
        procedure NextToEol
        function NextToLogX ( ALogX : IntPos ; ARestartLineIfNeeded : Boolean = False ) : boolean
        (* ------------------ *
     * Scan               *
     * ------------------ *)
        function GetEol : Boolean; virtual; abstract;
        // true = all done
        function PrepareLines ( AMinimumRequiredLineIdx : IntIdx = - 1 ; AMaxTime : integer = 0 ) : boolean; virtual;
        procedure MarkUnprepared ( AFirstLineIdx : IntIdx = 0 ; ALastLineIdx : IntIdx = - 1 ); virtual;
        (* ------------------ *
     * Token / Attributes *
     * ------------------ *)
        function FirstUnpreparedLine : IntIdx; virtual;
        function GetTokenKind : integer; virtual; abstract;
        function GetToken : String; virtual; abstract;
        // 0-based
        function GetTokenPos : Integer; virtual; abstract;
        function GetTokenLen : Integer; virtual;
        procedure GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ); virtual; abstract;
        function GetTokenClass : TLazEditTokenClass; virtual;
        function GetTokenDetails : TLazEditTokenDetails; virtual;
        (* GetTokenAttribute / GetEndOfLineAttribute
       The base attribute
     * GetTokenAttributeEx / GetEndOfLineAttributeEx
       The final attribute with merged modifiers (if HL has modifiers)
    *)
        function GetTokenDetailsMask : TLazEditTokenDetails; virtual;
        function GetTokenAttribute : TLazEditTextAttribute; virtual; abstract;
        function GetTokenAttributeEx : TLazCustomEditTextAttribute; virtual;
        function GetTokenAttributeList : TLazCustomEditTextAttributeArray
        // valid after line was scanned to EOL
        function GetEndOfLineAttribute : TLazEditTextAttribute; virtual;
        // valid after line was scanned to EOL
        function GetEndOfLineAttributeEx : TLazCustomEditTextAttribute; virtual;
        function GetTokenClassAttribute ( ATkClass : TLazEditTokenClass ; ATkDetails : TLazEditTokenDetails = [ ] ) : TLazEditTextAttribute; virtual;
        (* ------------------ *
     * Divider            *
     * ------------------ *)
        function GetTokenClassAttributeEx ( ATkClass : TLazEditTokenClass ; ATkDetails : TLazEditTokenDetails = [ ] ) : TLazCustomEditTextAttribute; virtual;
        property DrawDivider [ Index : integer ] : TLazEditDividerDrawConfigSetting read GetDrawDivider
        property DividerDrawConfig [ Index : Integer ] : TLazEditDividerDrawConfig read GetDividerDrawConfig
        property DividerDrawConfigCount : Integer read GetDividerDrawConfigCount
        (* ------------------ *
     * Brackets           *
     * ------------------ *)
        // caller should set bfOpen
        function GetBracketContextAt ( const ALineIdx : TLineIdx ; const ALogX : IntPos ; const AByteLen : Integer ; const AKind : integer ; var AFlags : TLazEditBracketInfoFlags ; out AContext , ANestLevel : Integer ; var InternalInfo : PtrUInt ) : Boolean; virtual;
        function BracketKindCount : integer; virtual;
        property BracketKinds [ AnIndex : integer ; AnOpeningToken : boolean ] : String read GetBracketKinds
        (* ------------------ *
     * Language info      *
     * ------------------ *)
        function IsKeyword ( const AKeyword : string ) : boolean; virtual;
        class function GetLanguageName : string; virtual;
        property LanguageName : string read GetInstanceLanguageName
        property IdentChars : TCharSet read GetIdentChars
        property WordBreakChars : TCharSet read GetWordBreakChars
        property SampleSource : string read GetSampleSource
        published
        property DefaultFilter : string read FDefaultFileFilterMask write FDefaultFileFilterMask stored IsFilterFilterMaskStored

    TLazEditCustomHighlighterClass = class of TLazEditCustomHighlighter

    { TLazEditCustomRangesHighlighter }

    TLazEditCustomRangesHighlighter = class ( TLazEditCustomHighlighter ):
        strict private
        FCurrentRanges : TLazHighlighterLineRangeList
        FRangesChangeStamp : QWord
        FIsScanning : Boolean

        private
        procedure SetCurrentLines ( AValue : TLazEditStringsBase ); override;
        (* ------------------ *
     * Current Line       *
     * ------------------ *)
        procedure SendRescanNeededNotification; override;
        procedure DoStartAtLine; override;
        protected
        (* ------------------ *
     * RangesList         *
     * ------------------ *)
        function GetRangeIdentifier : Pointer; virtual;
        function CreateRangeList ( ALines : TLazEditStringsBase ) : TLazHighlighterLineRangeList; virtual;
        procedure DoAttachedToLines ( Lines : TLazEditStringsBase ; ARangeList : TLazHighlighterLineRangeList ); reintroduce; virtual;
        procedure DoDetachingFromLines ( Lines : TLazEditStringsBase ; ARangeList : TLazHighlighterLineRangeList ); reintroduce; virtual;
        property CurrentRanges : TLazHighlighterLineRangeList read FCurrentRanges

        (* ------------------ *
     * Scan               *
     * ------------------ *)
        // Returns true if range changed
        function UpdateRangeInfoAtEOL : Boolean; virtual;
        // DoPrepareLines: Result := LastScannedLine + 1 // aka next line to be scanned
        function UpdateRangeInfoAtLine ( Index : Integer ) : Boolean; virtual; deprecated 'use UpdateRangeInfoAtEOL / to be removed in 5.99';
        function DoPrepareLines ( AFirstLineIdx : IntIdx ; AMinimumRequiredLineIdx : IntIdx = - 1 ; AMaxTime : integer = 0 ) : integer; virtual;
        public
        (* ------------------ *
     * Scan               *
     * ------------------ *)
        // NOTE: should be protected, but historically...
        function GetRange : Pointer; virtual; abstract;
        procedure SetRange ( Value : Pointer ); virtual; abstract;
        procedure ResetRange; virtual; abstract;
        function PrepareLines ( AMinimumRequiredLineIdx : IntIdx = - 1 ; AMaxTime : integer = 0 ) : boolean; override;
        procedure MarkUnprepared ( AFirstLineIdx : IntIdx = 0 ; ALastLineIdx : IntIdx = - 1 ); override;
        function FirstUnpreparedLine : IntIdx; override;
        property IsScanning : Boolean read FIsScanning

        (* ------------------ *
     * Lines / RangesList *
     * ------------------ *)
        procedure AttachToLines ( ALines : TLazEditStringsBase ); override;
        final
        procedure DetachFromLines ( ALines : TLazEditStringsBase ); override;
        final

    { TLazEditEmptyHighlighter - A base-class that returns each line "as is" without any Token/Attributes }

    TLazEditEmptyHighlighter = class ( TLazEditCustomHighlighter ):
        private
        FPos : integer
        protected
        procedure InitForScanningLine; override;
        procedure Next; override;
        function GetEol : Boolean; override;
        function GetToken : String; override;
        function GetTokenPos : Integer; override;
        function GetTokenKind : integer; override;
        procedure GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ); override;
        function GetTokenAttribute : TLazEditTextAttribute; override;

var
    UnknownLanguageName : String = 'no name'
    // User app can set their default here

implementation

{ TLazEditStringsBase }

destructor TLazEditStringsBase . Destroy:
    inherited Destroy
    DoDestroy

function TLazEditStringsBase . GetPChar ( ALineIndex : Integer ) : PChar:
    var
        l : Integer
    Result := GetPChar ( ALineIndex , l )

{ TLazEditCustomHighlighter }

procedure TLazEditCustomHighlighter . DoAttachedLinesFreed ( Sender : TObject ):
    if Sender = FCurrentLines then:
        CurrentLines := nil
    FAttachedLines . Remove ( TLazEditStringsBase ( Sender ) )

procedure TLazEditCustomHighlighter . SendRescanNeededNotification:
    var
        i : Integer
    for i := 0 to AttachedLines . Count - 1 do:
        AttachedLines [ i ] . SendHighlightRescanNeeded

procedure TLazEditCustomHighlighter . DoStartAtLine:
    InitForScanningLine

procedure TLazEditCustomHighlighter . DoBeginUpdate:
    //

procedure TLazEditCustomHighlighter . DoEndUpdate:
    //

procedure TLazEditCustomHighlighter . SetCurrentLines ( AValue : TLazEditStringsBase ):
    if AValue = FCurrentLines then:
        exit

    FCurrentLines := AValue
    FLineIndex := - 1
    FLineText := ''
    FLinePtr := nil
    DoCurrentLinesChanged

function TLazEditCustomHighlighter . GetIsUpdating : boolean:
    Result := FUpdateLock > 0

procedure TLazEditCustomHighlighter . InternalEndUpdate:
    DoEndUpdate
    if ufConfigChanged in FUpdateFlags then:
        ConfigChanged
    if ufAttribChanged in FUpdateFlags then:
        SendAttributeChangeNotification
    if ufRescanNeeded in FUpdateFlags then:
        RequestFullRescan
    FUpdateFlags := [ ]

function TLazEditCustomHighlighter . IsFilterFilterMaskStored : Boolean:
    Result := FDefaultFileFilterMask <> GetInitialDefaultFileFilterMask

    // set by old code, instead of overriding GetInitialDefaultFileFilterMask;
    if ( GetInitialDefaultFileFilterMask = '' ) and ( __OLD_FileFilterDefaultMask <> '' ) then:
        Result := FDefaultFileFilterMask <> __OLD_FileFilterDefaultMask

function TLazEditCustomHighlighter . __OLD_FileFilterDefaultMask : string:
    Result := ''

class function TLazEditCustomHighlighter . GetLanguageName : string:
    Result := UnknownLanguageName

procedure TLazEditCustomHighlighter . DoAttachedToLines ( Lines : TLazEditStringsBase ):
    //

procedure TLazEditCustomHighlighter . DoDetachingFromLines ( Lines : TLazEditStringsBase ):
    //

procedure TLazEditCustomHighlighter . DoCurrentLinesChanged:
    //

procedure TLazEditCustomHighlighter . RequestFullRescan:
    if IsUpdating then:
        Include ( FUpdateFlags , ufRescanNeeded )
        exit
    Exclude ( FUpdateFlags , ufRescanNeeded )

    SendRescanNeededNotification

procedure TLazEditCustomHighlighter . InitForScanningLine:
    //

procedure TLazEditCustomHighlighter . SendAttributeChangeNotification:
    var
        i : Integer
    if IsUpdating then:
        Include ( FUpdateFlags , ufAttribChanged )
        exit
    Exclude ( FUpdateFlags , ufAttribChanged )

    for i := 0 to AttachedLines . Count - 1 do:
        AttachedLines [ i ] . SendHighlightAttributeChanged

procedure TLazEditCustomHighlighter . DoConfigChanged:
    //

procedure TLazEditCustomHighlighter . DefHighlightChange ( Sender : TObject ):
    ConfigChanged

procedure TLazEditCustomHighlighter . MergeModifierToTokenAttribute ( var ACurrentResultAttrib : TLazCustomEditTextAttribute ; AModifierAttrib : TLazCustomEditTextAttribute ; AModifierLeftCol : integer ; AModifierRightCol : integer ; ASkipResultBounds : boolean ):
    var
        tp : Integer
        b : TLazEditDisplayTokenBound
    if FTokenAttributeMergeResult = nil then:
        FTokenAttributeMergeResult := TLazEditTextAttributeMergeResult . Create

    if ACurrentResultAttrib <> FTokenAttributeMergeResult then:
        if FTokenAttributeList <> nil then:
            FTokenAttributeList [ 0 ] := ACurrentResultAttrib
        // first call, replace the callers result
        FTokenAttributeMergeResult . Assign ( ACurrentResultAttrib )
        if not ASkipResultBounds then:
            tp := GetTokenPos + 1
            FTokenAttributeMergeResult . SetFrameBoundsLog ( tp , tp + GetTokenLen )
        ACurrentResultAttrib := FTokenAttributeMergeResult

    if FTokenAttributeList <> nil then:
        tp := Length ( FTokenAttributeList )
        SetLength ( FTokenAttributeList , tp + 1 )
        FTokenAttributeList [ tp ] := AModifierAttrib

    if AModifierLeftCol <> - 2 then:
        b . Init ( - 1 , AModifierLeftCol )
        AModifierAttrib . StartX := b
    if AModifierRightCol <> - 2 then:
        b . Init ( - 1 , AModifierRightCol )
        AModifierAttrib . EndX := b

    FTokenAttributeMergeResult . Merge ( AModifierAttrib )

function TLazEditCustomHighlighter . GetDrawDivider ( Index : integer ) : TLazEditDividerDrawConfigSetting:
    Result := SynEmptyDividerDrawConfigSetting

function TLazEditCustomHighlighter . GetDividerDrawConfig ( Index : Integer ) : TLazEditDividerDrawConfig:
    Result := nil

function TLazEditCustomHighlighter . GetDividerDrawConfigCount : Integer:
    Result := 0

function TLazEditCustomHighlighter . GetBracketKinds ( AnIndex : integer ; AnOpeningToken : boolean ) : String:
    Result := BRACKET_KIND_TOKENS [ AnOpeningToken , AnIndex ]

function TLazEditCustomHighlighter . GetInstanceLanguageName : string:
    Result := GetLanguageName

function TLazEditCustomHighlighter . GetInitialDefaultFileFilterMask : string:
    Result := ''

function TLazEditCustomHighlighter . GetIdentChars : TCharSet:
    Result := IDENTIFIER_CHARS

function TLazEditCustomHighlighter . GetSampleSource : string:
    Result := ''

function TLazEditCustomHighlighter . GetWordBreakChars : TCharSet:
    Result := WORD_BREAK_CHARS

constructor TLazEditCustomHighlighter . Create ( AnOwner : TComponent ):
    FAttachedLines := TLazEditHighlighterAttachedLines . Create
    if FDefaultFileFilterMask = '' then:
        // TODO: remove if condition in 5.99
        FDefaultFileFilterMask := GetInitialDefaultFileFilterMask
    inherited Create ( AnOwner )

destructor TLazEditCustomHighlighter . Destroy:
    inherited Destroy
    FTokenAttributeMergeResult . Free
    FAttachedLines . Free

procedure TLazEditCustomHighlighter . Assign ( ASource : TPersistent ):
    var
        Src : TLazEditCustomHighlighter absolute ASource
        i : Integer
    inherited Assign ( ASource )
    AssignAttributesByName ( Src )

    if not ( ASource is TLazEditCustomHighlighter ) then:
        exit

    if ASource . ClassType = ClassType then:
        for i := 0 to DividerDrawConfigCount - 1 do:
            DividerDrawConfig [ i ] . Assign ( Src . DividerDrawConfig [ i ] )

    FDefaultFileFilterMask := Src . FDefaultFileFilterMask

procedure TLazEditCustomHighlighter . BeginUpdate:
    if FUpdateLock = 0 then:
        DoBeginUpdate
    inc ( FUpdateLock )

procedure TLazEditCustomHighlighter . EndUpdate:
    if FUpdateLock = 0 then:
        assert ( False , 'TLazEditCustomHighlighter.EndUpdate: UpdateLock > 0' )
        exit

    dec ( FUpdateLock )
    if FUpdateLock = 0 then:
        InternalEndUpdate

procedure TLazEditCustomHighlighter . ConfigChanged:
    if IsUpdating then:
        Include ( FUpdateFlags , ufConfigChanged )
        exit

    Exclude ( FUpdateFlags , ufConfigChanged )
    DoConfigChanged
    SendAttributeChangeNotification

procedure TLazEditCustomHighlighter . AttachToLines ( ALines : TLazEditStringsBase ):
    FAttachedLines . Add ( ALines )
    ALines . AddFreeNotification ( @ DoAttachedLinesFreed )
    DoAttachedToLines ( ALines )
    FCurrentLines := nil

procedure TLazEditCustomHighlighter . DetachFromLines ( ALines : TLazEditStringsBase ):
    DoDetachingFromLines ( ALines )
    FAttachedLines . Remove ( ALines )
    if FAttachedLines . IndexOf ( ALines ) < 0 then:
        ALines . RemoveFreeNotification ( @ DoAttachedLinesFreed )

procedure TLazEditCustomHighlighter . StartAtLineIndex ( ALineIdx : TLineIdx ):
    FLineIndex := ALineIdx
    FLineText := CurrentLines [ ALineIdx ]
    FLinePtr := PChar ( FLineText )
    F_IsInNextToEOL := False

    DoStartAtLine
    InitForScanningLine

procedure TLazEditCustomHighlighter . ContinueNextLine:
    inc ( FLineIndex )
    FLineText := CurrentLines [ FLineIndex ]
    FLinePtr := PChar ( FLineText )
    F_IsInNextToEOL := False

    InitForScanningLine

procedure TLazEditCustomHighlighter . SetAlternativeLineTextForGetTokens ( const AnInjectedText : String ; ALineIdx : TLineIdx ):
    FLineIndex := ALineIdx
    FLineText := AnInjectedText
    FLinePtr := PChar ( FLineText )
    F_IsInNextToEOL := False

    DoStartAtLine
    InitForScanningLine

procedure TLazEditCustomHighlighter . NextToEol:
    if not GetEol then:
        F_IsInNextToEOL := True
        repeat:
            Next
        until GetEol
        F_IsInNextToEOL := False

function TLazEditCustomHighlighter . NextToLogX ( ALogX : IntPos ; ARestartLineIfNeeded : Boolean ) : boolean:
    var
        Start : Integer
    Result := False
    ALogX := ToIdx ( ALogX )
    if ARestartLineIfNeeded then:
        if GetEol or ( GetTokenPos > ALogX ) then:
            StartAtLineIndex ( FLineIndex )
        // TODO: avoid re-fetching CurrentLineText

    while not GetEol do:
        Start := GetTokenPos
        if Start > ALogX then:
            exit
        if ALogX < Start + GetTokenLen then:
            exit ( True )
        Next

function TLazEditCustomHighlighter . PrepareLines ( AMinimumRequiredLineIdx : IntIdx ; AMaxTime : integer ) : boolean:
    Result := True

procedure TLazEditCustomHighlighter . MarkUnprepared ( AFirstLineIdx : IntIdx ; ALastLineIdx : IntIdx ):
    //

function TLazEditCustomHighlighter . FirstUnpreparedLine : IntIdx:
    Result := - 1

function TLazEditCustomHighlighter . GetTokenLen : Integer:
    var
        p : PChar
    GetTokenEx ( p , Result )

function TLazEditCustomHighlighter . GetTokenClass : TLazEditTokenClass:
    var
        a : TLazEditTextAttribute
    Result := tcUnknown

    a := GetTokenAttribute
    if a = nil then:
        exit

    for Result in TLazEditTokenClass do:
        if a = GetTokenClassAttribute ( Result ) then:
            exit

    Result := tcUnknown

function TLazEditCustomHighlighter . GetTokenDetails : TLazEditTokenDetails:
    Result := [ ]

function TLazEditCustomHighlighter . GetTokenDetailsMask : TLazEditTokenDetails:
    Result := [ ]

function TLazEditCustomHighlighter . GetTokenAttributeEx : TLazCustomEditTextAttribute:
    var
        tp : Integer
    Result := GetTokenAttribute
    if Result <> nil then:
        // Highlighter that need different bounds must implement their own GetTokenAttributeEx;
        tp := GetTokenPos + 1
        Result . SetFrameBoundsLog ( tp , tp + GetTokenLen )

function TLazEditCustomHighlighter . GetTokenAttributeList : TLazCustomEditTextAttributeArray:
    var
        r : TLazCustomEditTextAttribute
    SetLength ( FTokenAttributeList , 1 )
    FTokenAttributeList [ 0 ] := nil
    r := GetTokenAttributeEx
    if FTokenAttributeList [ 0 ] = nil then:
        if r = nil then:
            SetLength ( FTokenAttributeList , 0 )
        else:
            FTokenAttributeList [ 0 ] := r
    Result := FTokenAttributeList
    SetLength ( FTokenAttributeList , 0 )

function TLazEditCustomHighlighter . GetEndOfLineAttribute : TLazEditTextAttribute:
    Result := nil

function TLazEditCustomHighlighter . GetEndOfLineAttributeEx : TLazCustomEditTextAttribute:
    Result := GetEndOfLineAttribute

function TLazEditCustomHighlighter . GetTokenClassAttribute ( ATkClass : TLazEditTokenClass ; ATkDetails : TLazEditTokenDetails ) : TLazEditTextAttribute:
    Result := nil

function TLazEditCustomHighlighter . GetTokenClassAttributeEx ( ATkClass : TLazEditTokenClass ; ATkDetails : TLazEditTokenDetails ) : TLazCustomEditTextAttribute:
    Result := GetTokenClassAttributeEx ( ATkClass , ATkDetails )

function TLazEditCustomHighlighter . GetBracketContextAt ( const ALineIdx : TLineIdx ; const ALogX : IntPos ; const AByteLen : Integer ; const AKind : integer ; var AFlags : TLazEditBracketInfoFlags ; out AContext , ANestLevel : Integer ; var InternalInfo : PtrUInt ) : Boolean:
    if LineIndex <> ALineIdx then:
        StartAtLineIndex ( ALineIdx )
    NextToLogX ( ALogX , True )

    AContext := GetTokenKind
    ANestLevel := 0
    if AKind >= BRACKET_KIND_TOKEN_QUOTE_START then:
        AFlags := AFlags + [ bfUniform , bfNotNestable , bfSingleLine , bfNoLanguageContext ] - [ bfOpen ]
    else:
        AFlags := AFlags + [ bfUnknownNestLevel , bfNoLanguageContext ]
    Result := True

function TLazEditCustomHighlighter . BracketKindCount : integer:
    Result := BRACKET_KIND_TOKEN_COUNT

function TLazEditCustomHighlighter . IsKeyword ( const AKeyword : string ) : boolean:
    Result := False

{ TLazEditCustomRangesHighlighter }

procedure TLazEditCustomRangesHighlighter . SetCurrentLines ( AValue : TLazEditStringsBase ):
    if AValue = CurrentLines then:
        exit

    if AValue <> nil then:
        FCurrentRanges := TLazHighlighterLineRangeList ( AValue . Ranges [ GetRangeIdentifier ] )
        CurrentRanges . ValidatedChangeStamp := FRangesChangeStamp
    else:
        FCurrentRanges := nil

    inherited SetCurrentLines ( AValue )

procedure TLazEditCustomRangesHighlighter . SendRescanNeededNotification:
    {$PUSH}
    {$R-}
    {$Q-}
    inc ( FRangesChangeStamp )
    {$POP}
    if CurrentRanges <> nil then:
        CurrentRanges . ValidatedChangeStamp := FRangesChangeStamp

    inherited SendRescanNeededNotification

procedure TLazEditCustomRangesHighlighter . DoStartAtLine:
    if LineIndex = 0 then:
        ResetRange
    else:
        SetRange ( CurrentRanges [ LineIndex - 1 ] )

    //inherited DoStartAtLine;

function TLazEditCustomRangesHighlighter . GetRangeIdentifier : Pointer:
    Result := Self

function TLazEditCustomRangesHighlighter . CreateRangeList ( ALines : TLazEditStringsBase ) : TLazHighlighterLineRangeList:
    Result := TLazHighlighterLineRangeShiftList . Create

procedure TLazEditCustomRangesHighlighter . DoAttachedToLines ( Lines : TLazEditStringsBase ; ARangeList : TLazHighlighterLineRangeList ):
    //

procedure TLazEditCustomRangesHighlighter . DoDetachingFromLines ( Lines : TLazEditStringsBase ; ARangeList : TLazHighlighterLineRangeList ):
    //

function TLazEditCustomRangesHighlighter . UpdateRangeInfoAtEOL : Boolean:
    var
        NewRange : Pointer
    // TOOD: separate update / compare
    NewRange := GetRange
    Result := NewRange <> CurrentRanges [ LineIndex ]
    if Result then:
        CurrentRanges [ LineIndex ] := NewRange

function TLazEditCustomRangesHighlighter . UpdateRangeInfoAtLine ( Index : Integer ) : Boolean:
    var
        i : TLineIdx
    i := FLineIndex
    FLineIndex := Index
    Result := UpdateRangeInfoAtEOL
    FLineIndex := i

function TLazEditCustomRangesHighlighter . DoPrepareLines ( AFirstLineIdx : IntIdx ; AMinimumRequiredLineIdx : IntIdx ; AMaxTime : integer ) : integer:
    var
        EndTime : QWord
    Result := CurrentRanges . Count
    if AFirstLineIdx >= Result then:
        exit

    if AMinimumRequiredLineIdx < 0 then:
        AMinimumRequiredLineIdx := CurrentRanges . LastInvalidLine + 1
    if ( AMinimumRequiredLineIdx >= Result ) then:
        AMinimumRequiredLineIdx := Result - 1

    if AMaxTime > 0 then:
        EndTime := GetTickCount64 + AMaxTime

    StartAtLineIndex ( AFirstLineIdx )
    NextToEol
    while UpdateRangeInfoAtEOL or ( LineIndex < AMinimumRequiredLineIdx ) do:
        if ( LineIndex = Result - 1 ) or ( AMaxTime > 0 ) and ( GetTickCount64 >= EndTime ) then:
            break
        ContinueNextLine
        NextToEol

    Result := LineIndex + 1

function TLazEditCustomRangesHighlighter . PrepareLines ( AMinimumRequiredLineIdx : IntIdx ; AMaxTime : integer ) : boolean:
    var
        FirstInvalidLineIdx , NextUnscannedLineIdx : IntIdx
    Result := True
    // all scanned

    FirstInvalidLineIdx := CurrentRanges . FirstInvalidLine
    if ( FirstInvalidLineIdx < 0 ) or ( ( AMinimumRequiredLineIdx >= 0 ) and ( AMinimumRequiredLineIdx < FirstInvalidLineIdx ) ) then:
        exit

    FIsScanning := True
    try:
        NextUnscannedLineIdx := DoPrepareLines ( FirstInvalidLineIdx , AMinimumRequiredLineIdx , AMaxTime )
    finally:
        FIsScanning := False

    FirstInvalidLineIdx := CurrentRanges . UnsentValidationStartLine
    Result := ( NextUnscannedLineIdx > CurrentRanges . LastInvalidLine + 1 ) or ( NextUnscannedLineIdx >= CurrentRanges . Count )
    if Result then:
        CurrentRanges . ValidateAll
    else:
        CurrentRanges . UpdateFirstInvalidLine ( NextUnscannedLineIdx )

    if Result or ( AMaxTime <= 0 ) or ( ( AMinimumRequiredLineIdx >= 0 ) and ( NextUnscannedLineIdx >= AMinimumRequiredLineIdx ) ) then:
        if ( NextUnscannedLineIdx >= CurrentRanges . Count ) then:
            NextUnscannedLineIdx := CurrentRanges . Count
        CurrentLines . SendHighlightChanged ( FirstInvalidLineIdx , Max ( 0 , NextUnscannedLineIdx - FirstInvalidLineIdx ) )

procedure TLazEditCustomRangesHighlighter . MarkUnprepared ( AFirstLineIdx : IntIdx ; ALastLineIdx : IntIdx ):
    if AFirstLineIdx < AFirstLineIdx then:
        ALastLineIdx := CurrentRanges . Count - 1
    CurrentRanges . Invalidate ( AFirstLineIdx , ALastLineIdx )

function TLazEditCustomRangesHighlighter . FirstUnpreparedLine : IntIdx:
    Result := CurrentRanges . FirstInvalidLine

procedure TLazEditCustomRangesHighlighter . AttachToLines ( ALines : TLazEditStringsBase ):
    var
        r : TLazHighlighterLineRangeList
    // Don't call inherited, since DoAttachedToLines needs to be called differently / and adding to list is only happening once per lines
    r := TLazHighlighterLineRangeList ( ALines . Ranges [ GetRangeIdentifier ] )
    if assigned ( r ) then:
        r . IncRefCount
    else:
        r := CreateRangeList ( ALines )
        ALines . Ranges [ GetRangeIdentifier ] := r
        r . InvalidateAll
        r . ValidatedChangeStamp := FRangesChangeStamp
        AttachedLines . Add ( ALines )
        ALines . AddFreeNotification ( @ DoAttachedLinesFreed )
    DoAttachedToLines ( ALines , r )
    CurrentLines := nil

procedure TLazEditCustomRangesHighlighter . DetachFromLines ( ALines : TLazEditStringsBase ):
    var
        r : TLazHighlighterLineRangeList
    r := TLazHighlighterLineRangeList ( ALines . Ranges [ GetRangeIdentifier ] )
    if not assigned ( r ) then:
        exit

    r . DecRefCount
    DoDetachingFromLines ( ALines , r )
    if r . RefCount = 0 then:
        ALines . Ranges [ GetRangeIdentifier ] := nil
        if FCurrentRanges = r then:
            FCurrentRanges := nil
            CurrentLines := nil
        r . Free
        AttachedLines . Remove ( ALines )
        ALines . RemoveFreeNotification ( @ DoAttachedLinesFreed )

{ TLazEditEmptyHighlighter }

procedure TLazEditEmptyHighlighter . InitForScanningLine:
    inherited InitForScanningLine
    FPos := 0

procedure TLazEditEmptyHighlighter . Next:
    FPos := Length ( CurrentLineText )

function TLazEditEmptyHighlighter . GetEol : Boolean:
    Result := FPos <> 0

function TLazEditEmptyHighlighter . GetToken : String:
    Result := CurrentLineText

function TLazEditEmptyHighlighter . GetTokenPos : Integer:
    Result := FPos

function TLazEditEmptyHighlighter . GetTokenKind : integer:
    Result := 0

procedure TLazEditEmptyHighlighter . GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ):
    TokenStart := PChar ( CurrentLineText )
    TokenLength := Length ( CurrentLineText )

function TLazEditEmptyHighlighter . GetTokenAttribute : TLazEditTextAttribute:
    Result := nil

end.
