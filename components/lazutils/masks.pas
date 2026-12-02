{
 *****************************************************************************
  This file is part of LazUtils.

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

 Implement TMask and related classes.
 It is fast and optimized, and fully supports Unicode. Also supports
  DOS/Windows compatible mask which behaves differently from standard mask.

 Author: José Mejuto
 Changes and improvements by Juha Manninen and Bart Broersma
}
unit Masks

{$T-}
// TODO: Fix compilation with -Sy.
{$mode objfpc}
{$H+}
{.$define debug_maskcompiled}
{.$define debug_anycharornone}

interface

// LazUtils
uses Classes , SysUtils , Contnrs , LazUtilsStrConsts , LazUTF8

type
    { EMaskError }

    EMaskError = class ( EConvertError ):
        public
        type
            TMaskExceptionCode = ( mecInternalError , mecInvalidCharMask , mecMissingClose , mecIncompleteMask , mecInvalidEscapeChar , mecInvalidUTF8Sequence )
        protected
        FCode : TMaskExceptionCode
        public
        constructor Create ( const msg : string ; aCode : TMaskExceptionCode )
        constructor CreateFmt ( const msg : string ; args : array of const ; aCode : TMaskExceptionCode )
        property Code : TMaskExceptionCode read FCode

    //treat ? as a wildcard to match exactly one char
    //treat [?] to match any char or the absence of a char
    //treat * as a wildcard to mach zero or any mumber of chars
    //treat [a-c] to match either 'a', 'b' or 'c'. '-' is always treated as a range indicator.
    //to have a literal '-' in a range, you must escape it with EscapeChar (defaults to '\'): [+-\-] matches '+', ',', or '-'.
    //treat [a-c] to match either 'a', '-' or 'c'
    //treat [!a-c] to not match 'a', 'b', or 'c', but match any other char. Requires mocRange and/or mocSet
    //treat EscapeChar (defaults to '\') to take the next char as a literal, so '\*' is treated as a literal '*'.
    TMaskOpCode = ( mocAnyChar , mocAnyCharOrNone , mocAnyText , mocRange , mocSet , mocNegateGroup , mocEscapeChar )
    TMaskOpCodes = set of TMaskOpCode

const
    AllMaskOpCodes = [ mocAnyChar , mocAnyCharOrNone , mocAnyText , mocRange , mocSet , mocNegateGroup , mocEscapeChar ]

    // Match [x] literally, not as a range.
    // Leave out mocAnyCharOrNone, mocRange and mocSet.
    MaskOpCodesDisableRange = [ mocAnyChar , mocAnyText , mocNegateGroup , mocEscapeChar ]

    // Interpret [?] as literal question mark instead of 0..1 chars wildcard.
    // Disable backslash escaping characters like "\?".
    // Leave out mocAnyCharOrNone and mocEscapeChar
    MaskOpCodesNoEscape = [ mocAnyChar , mocAnyText , mocRange , mocSet , mocNegateGroup ]

    DefaultMaskOpCodes = MaskOpCodesNoEscape

    (*
    Windows mask works in a different mode than regular mask, it has too many
    quirks and corner cases inherited from CP/M, then adapted to DOS (8.3) file
    names and adapted again for long file names.

    Anyth?ng.abc    = "?" matches exactly 1 char
    Anyth*ng.abc    = "*" matches 0 or more of chars

    ------- Quirks -------
   *)
type
    // Anything*.*     : ".*" is removed. Also makes "foo.*" match "foo"
    // Anything??.abc  : "?" matches 1 or 0 chars (except '.')
    // (Not the same as "Anything*.abc", but the same
    // as regex "Anything.{0,2}\.abc")
    // Internally converted to "Anything[??].abc"
    // Anything.abc    : Matches "Anything.abc" but also "Anything.abc*" (3 char extension)
    // Anything.ab     : Matches "Anything.ab" and never "anything.abcd"
    // *.pas           : Matches "Unit1.pas.bak". Not good.
    // ""              : Empty string matches anything "*"
    // .abc            : Runs as "*.abc" (Not in use anymore)
    TWindowsQuirk = ( wqAnyExtension , wqFilenameEnd , wqExtension3More , wqEmptyIsAny , wqAllByExtension , wqNoExtension )
    // Anything*.      : Matches "Anything*" without extension
    TWindowsQuirks = set of TWindowsQuirk

const
    AllWindowsQuirks = [ wqAnyExtension , wqFilenameEnd , wqExtension3More , wqEmptyIsAny , wqAllByExtension , wqNoExtension ]

    // Leave out wqExtension3More and wqAllByExtension
    DefaultWindowsQuirks = [ wqAnyExtension , wqEmptyIsAny , wqNoExtension ]

type

    // Backwards compatible options.
    TMaskOption = ( moCaseSensitive , moDisableSets )
    TMaskOptions = set of TMaskOption

    { TMaskBase }

    TMaskBase = class:
        private
        procedure SetAutoReverseRange ( AValue : Boolean )
        procedure SetCaseSensitive ( AValue : Boolean )
        procedure SetMaskEscapeChar ( AValue : Char )
        procedure SetMaskOpCodesAllowed ( AValue : TMaskOpCodes )
        protected
        // Literal = It must match
        // Range = Match any char in the range
        // Negate = Negate match in a group
        // AnyChar = It matches any char, but one must match
        // AnyCharOrNone = Matches one or none char (only in a group)
        // AnyCharToNext = Matches any chars amount, if fail, restart in the
        //                 next position up to finish the mask or the matched string
        // OptionalChar = Optional char
        // CharsGroupBegin = Begin optional chars or ranges "["
        // CharsGroupEnd = End optional chars or ranges "]"
        type
            TMaskParsedCode = ( Literal = 0 , Range = 1 , Negate = 2 , AnyChar = 3 , AnyCharOrNone = 4 , AnyCharToNext = 5 , OptionalChar = 6 , CharsGroupBegin = 10 , CharsGroupEnd = 11 )
            TMaskFailCause = ( mfcSuccess , mfcMatchStringExhausted , mfcMaskExhausted , mfcMaskNotMatch , mfcUnexpectedEnd )
        const GROW_BY = 100
        DefaultSpecialChars = [ '*' , '?' , '[' ]
        procedure Add ( aLength : integer ; aData : PBYTE )
        procedure Add ( aValue : integer )
        procedure Add ( aValue : TMaskParsedCode )
        procedure IncrementLastCounterBy ( aOpcode : TMaskParsedCode ; aValue : integer )
        protected
        fCaseSensitive : Boolean
        fAutoReverseRange : Boolean
        // If enabled, range [z-a] is interpreted as [a-z]
        fMaskIsCompiled : Boolean
        fMaskCompiled : TBytes
        fMaskCompiledIndex : integer
        fMaskCompiledAllocated : integer
        fMaskCompiledLimit : integer
        fMaskLimit : integer
        fMatchStringLimit : integer
        fMatchMinimumLiteralBytes : SizeInt
        fMatchMaximumLiteralBytes : SizeInt
        fMaskOpcodesAllowed : TMaskOpCodes
        // EscapeChar forces next char to be a literal one, not a wildcard.
        fMaskEscapeChar : Char
        procedure PrepareCompile
        class procedure Exception_InvalidCharMask ( const aMaskChar : string ; aOffset : integer = - 1 ); static;
        class procedure Exception_MissingCloseChar ( const aMaskChar : string ; aOffset : integer = - 1 ); static;
        class procedure Exception_IncompleteMask ( ); static;
        class procedure Exception_InvalidEscapeChar ( ); static;
        procedure Exception_InternalError ( )
        //function intfMatches(aMatchOffset: integer; aMaskIndex: integer): TMaskFailCause; virtual; abstract;
        public
        constructor Create ( aCaseSensitive : Boolean = False ; aOpcodesAllowed : TMaskOpCodes = DefaultMaskOpCodes )
        constructor Create ( aOptions : TMaskOptions )
        public
        property CaseSensitive : Boolean read fCaseSensitive write SetCaseSensitive
        property AutoReverseRange : Boolean read fAutoReverseRange write SetAutoReverseRange
        property EscapeChar : Char read fMaskEscapeChar write SetMaskEscapeChar
        //Must be lower ASCII (#0-#127)
        property MaskOpCodes : TMaskOpCodes read fMaskOpcodesAllowed write SetMaskOpCodesAllowed

    { TMaskUTF8 }

    TMaskUTF8 = class ( TMaskBase ):
        private
        fMatchString : String
        // Used by Compile.
        fMaskInd : Integer
        fCPLength : integer
        // Size of codepoint.
        fLastOC : TMaskParsedCode
        // Last OpCode.
        fMask : String
        procedure AddAnyChar
        procedure AddLiteral
        procedure AddRange ( lFirstRange , lSecondRange : Integer )
        procedure AddRangeReverse ( lFirstRange , lSecondRange : Integer )
        procedure CompileRange
        procedure CompileEscapeCharPlusLiteral
        procedure CompileSpecialChars
        procedure CompileAnyCharOrNone ( QChar : Char ; BracketsRequired : Boolean )
        function GetMask : String; virtual;
        procedure SetMask ( AValue : String ); virtual;
        protected
        fOriginalMask : String
        function IsSpecialChar ( {%H-} AChar : Char ) : Boolean; virtual;
        procedure CompileOtherSpecialChars; virtual;
        class function CompareUTF8Sequences ( const P1 , P2 : PChar ) : integer; static;
        function intfMatches ( aMatchOffset : integer ; aMaskIndex : integer ) : TMaskFailCause
        //override;
        public
        {$IFDEF debug_maskcompiled}
        procedure DumpMaskCompiled
        {$ENDIF}
        constructor Create ( const aMask : String ); overload;
        constructor Create ( const aMask : String ; aCaseSensitive : Boolean ); overload;
        constructor Create ( const aMask : String ; aCaseSensitive : Boolean ; aOpcodesAllowed : TMaskOpCodes ); virtual; overload;
        procedure Compile; virtual;
        function Matches ( const aStringToMatch : String ) : Boolean; virtual;
        public
        property Mask : String read GetMask write SetMask

    TMask = class ( TMaskUTF8 )

    { TWindowsMaskUTF8 }

    TWindowsMaskUTF8 = class ( TMask ):
        private
        procedure SetMask ( AValue : String ); override;
        function GetMask : String; override;
        procedure SetWindowsQuirkAllowed ( AValue : TWindowsQuirks )
        protected
        fWindowsQuirkAllowed : TWindowsQuirks
        fWindowsQuirkInUse : TWindowsQuirks
        fWindowsMask : String
        procedure CompileOtherSpecialChars; override;
        function IsSpecialChar ( AChar : Char ) : Boolean; override;
        class procedure SplitFileNameExtension ( const aSourceFileName : String ; out aFileName : String ; out aExtension : String ; aIsMask : Boolean = False ); static;
        public
        constructor Create ( const aMask : String ; aCaseSensitive : Boolean ; aOpcodesAllowed : TMaskOpCodes ); override;
        constructor Create ( const aMask : String ; aCaseSensitive : Boolean ; aOpcodesAllowed : TMaskOpCodes ; aWindowsQuirksAllowed : TWindowsQuirks )

        procedure Compile; override;
        function Matches ( const aFileName : String ) : Boolean; override;
        public
        property Quirks : TWindowsQuirks read fWindowsQuirkAllowed write SetWindowsQuirkAllowed

    TWindowsMask = class ( TWindowsMaskUTF8 )

    TMaskClass = class of TMaskUtf8

    { TParseStringList }

    TParseStringList = class ( TStringList ):
        public
        constructor Create ( const AText , ASeparators : String )

    { TMaskList }

    TMaskList = class:
        private
        fAutoReverseRange : Boolean
        fMasks : TObjectList
        FMaskClass : TMaskClass
        fMask : String
        fSeparator : Char
        fCaseSensitive : Boolean
        fMaskOpcodes : TMaskOpcodes
        function GetCount : Integer
        function GetItem ( Index : Integer ) : TMask
        procedure SetAutoReverseRange ( AValue : Boolean )
        procedure SetCaseSensitive ( AValue : Boolean )
        procedure SetMask ( AValue : String ); virtual;
        procedure SetMaskOpCodes ( AValue : TMaskOpCodes )
        protected
        function GetMaskClass : TMaskClass; virtual;
        procedure AddMasksToList ( const aValue : String ; aSeparator : Char ; CaseSensitive : Boolean ; aOpcodesAllowed : TMaskOpCodes ); virtual;
        public
        constructor Create ( const aValue : String ; aSeparator : Char = ';' ; CaseSensitive : Boolean = False ; aOpcodesAllowed : TMaskOpCodes = DefaultMaskOpCodes ); virtual;
        destructor Destroy; override;
        function Matches ( const AFileName : String ) : Boolean

        property Count : Integer read GetCount
        property Items [ Index : Integer ] : TMask read GetItem
        property Mask : String read fMask write SetMask
        property MaskOpCodes : TMaskOpCodes read fMaskOpCodes write SetMaskOpCodes
        property AutoReverseRange : Boolean read fAutoReverseRange write SetAutoReverseRange
        property CaseSensitive : Boolean read fCaseSensitive write SetCaseSensitive

    { TWindowsMaskList }

    TWindowsMaskList = class ( TMaskList ):
        private
        fWindowsQuirks : TWindowsQuirks
        procedure SetQuirks ( AValue : TWindowsQuirks )
        protected
        function GetMaskClass : TMaskClass; override;
        procedure AddMasksToList ( const aValue : String ; aSeparator : Char ; aCaseSensitive : Boolean ; aOpcodesAllowed : TMaskOpCodes ); override;
        public
        constructor Create ( const aValue : String ; aSeparator : Char = ';' ; aCaseSensitive : Boolean = False ; aOpcodesAllowed : TMaskOpCodes = DefaultMaskOpCodes ); override;
        {=';'}
        {=False}
        {=DefaultMaskOpCodes}
        {=DefaultWindowsQuirks}
        constructor Create ( const aValue : String ; aSeparator : Char ; aCaseSensitive : Boolean ; aOpcodesAllowed : TMaskOpCodes ; aWindowsQuirksAllowed : TWindowsQuirks ); overload;
        property Quirks : TWindowsQuirks read fWindowsQuirks write SetQuirks

    TMaskListClass = class of TMaskList

function MatchesMask ( const FileName , Mask : String ; CaseSensitive : Boolean = False ; aOpcodesAllowed : TMaskOpCodes = DefaultMaskOpCodes ) : Boolean

function MatchesWindowsMask ( const FileName , Mask : String ; CaseSensitive : Boolean = False ; aOpcodesAllowed : TMaskOpCodes = DefaultMaskOpCodes ; aWindowsQuirksAllowed : TWindowsQuirks = DefaultWindowsQuirks ) : Boolean
function MatchesWindowsMask ( const FileName , Mask : String ; Options : TMaskOptions ) : Boolean

function MatchesMaskList ( const FileName , Mask : String ; Separator : Char = ';' ; CaseSensitive : Boolean = False ; aOpcodesAllowed : TMaskOpCodes = DefaultMaskOpCodes ) : Boolean

function MatchesWindowsMaskList ( const FileName , Mask : String ; Separator : Char = ';' ; CaseSensitive : Boolean = False ; aOpcodesAllowed : TMaskOpCodes = DefaultMaskOpCodes ; aWindowsQuirksAllowed : TWindowsQuirks = DefaultWindowsQuirks ) : Boolean

function DbgS ( O : TMaskOpCodes ) : String; overload;
function DbgS ( Q : TWindowsQuirks ) : String; overload;
implementation

function DbgS ( O : TMaskOpCodes ) : String:
    var
        S : String
        Op : TMaskOpcode
    Result := '['
    for Op in O do:
        WriteStr ( S , Op )
        Result := Result + S + ','
    if ( Result [ Length ( Result ) ] = ',' ) then:
        System . Delete ( Result , Length ( Result ) , 1 )
    Result := Result + ']'

function DbgS ( Q : TWindowsQuirks ) : String:
    var
        S : String
        Quirk : TWindowsQuirk
    Result := '['
    for Quirk in Q do:
        WriteStr ( S , Quirk )
        Result := Result + S + ','
    if ( Result [ Length ( Result ) ] = ',' ) then:
        System . Delete ( Result , Length ( Result ) , 1 )
    Result := Result + ']'

function EncodeDisableRange ( Options : TMaskOptions ) : TMaskOpCodes:
    // Encode the Disable Range option from legacy TMaskOptions.
    if moDisableSets in Options then:
        Result := MaskOpCodesDisableRange
    else:
        // Disable '\' escaping for legacy code.
        Result := MaskOpCodesNoEscape
    //DefaultMaskOpCodes;

function MatchesMask ( const FileName , Mask : String ; CaseSensitive : Boolean ; aOpcodesAllowed : TMaskOpCodes ) : Boolean:
    var
        AMask : TMask
    AMask := TMask . Create ( Mask , CaseSensitive , aOpcodesAllowed )
    try:
        Result := AMask . Matches ( FileName )
    finally:
        AMask . Free

function MatchesWindowsMask ( const FileName , Mask : String ; CaseSensitive : Boolean ; aOpcodesAllowed : TMaskOpCodes ; aWindowsQuirksAllowed : TWindowsQuirks ) : Boolean:
    var
        AMask : TWindowsMask
    AMask := TWindowsMask . Create ( Mask , CaseSensitive , aOpcodesAllowed , aWindowsQuirksAllowed )
    try:
        Result := AMask . Matches ( FileName )
    finally:
        AMask . Free

function MatchesWindowsMask ( const FileName , Mask : String ; Options : TMaskOptions ) : Boolean:
    Result := MatchesWindowsMask ( FileName , Mask , moCaseSensitive in Options , EncodeDisableRange ( Options ) )

function MatchesMaskList ( const FileName , Mask : String ; Separator : Char ; CaseSensitive : Boolean ; aOpcodesAllowed : TMaskOpCodes ) : Boolean:
    var
        AMaskList : TMaskList
    AMaskList := TMaskList . Create ( Mask , Separator , CaseSensitive , aOpcodesAllowed )
    try:
        Result := AMaskList . Matches ( FileName )
    finally:
        AMaskList . Free

function MatchesWindowsMaskList ( const FileName , Mask : String ; Separator : Char ; CaseSensitive : Boolean ; aOpcodesAllowed : TMaskOpCodes ; aWindowsQuirksAllowed : TWindowsQuirks ) : Boolean:
    var
        AMaskList : TWindowsMaskList
    AMaskList := TWindowsMaskList . Create ( Mask , Separator , CaseSensitive , aOpcodesAllowed , aWindowsQuirksAllowed )
    try:
        Result := AMaskList . Matches ( FileName )
    finally:
        AMaskList . Free

{ TWindowsMaskList }

procedure TWindowsMaskList . SetQuirks ( AValue : TWindowsQuirks ):
    var
        i : Integer
    if fWindowsQuirks = AValue then:
        Exit
    fWindowsQuirks := AValue
    //if (wqFilenameEnd in fWindowsQuirks) then
    //  Include(fMaskOpcodes, mocAnyCharOrNone);
    for i := 0 to fMasks . Count - 1 do:
        TWindowsMask ( fMasks . Items [ i ] ) . Quirks := FWindowsQuirks
        TWindowsMask ( fMasks . Items [ i ] ) . MaskOpCodes := fMaskOpcodes
        //TWindowsMask(fMasks.Items[i]).Compile; //to apply Quirks
    //fMasks.Clear;
    //AddMasksToList(fMask, fSeparator, fCaseSensitive, fMaskOpCodes);

function TWindowsMaskList . GetMaskClass : TMaskClass:
    Result := TWindowsMask

procedure TWindowsMaskList . AddMasksToList ( const aValue : String ; aSeparator : Char ; aCaseSensitive : Boolean ; aOpcodesAllowed : TMaskOpCodes ):
    var
        i : Integer
    inherited AddMasksToList ( aValue , aSeparator , aCaseSensitive , aOpcodesAllowed )
    if ( FWindowsQuirks <> DefaultWindowsQuirks ) then:
        //inherited did not pass Quirks to the constructor
        for i := 0 to fMasks . Count - 1 do:
            TWindowsMask ( fMasks . Items [ i ] ) . fWindowsQuirkAllowed := FWindowsQuirks
            //TWindowsMask(fMasks.Items[i]).Compile; //to apply Quirks

constructor TWindowsMaskList . Create ( const aValue : String ; aSeparator : Char ; aCaseSensitive : Boolean ; aOpcodesAllowed : TMaskOpCodes ):
    Create ( aValue , aSeparator , aCaseSensitive , aOpcodesAllowed , DefaultWindowsQuirks )

constructor TWindowsMaskList . Create ( const aValue : String ; aSeparator : Char ; aCaseSensitive : Boolean ; aOpcodesAllowed : TMaskOpCodes ; aWindowsQuirksAllowed : TWindowsQuirks ):
    fWindowsQuirks := aWindowsQuirksAllowed
    //if (wqFilenameEnd in aWindowsQuirksAllowed) then
    //  Include(aOpcodesAllowed, mocAnyCharOrNone);
    inherited Create ( aValue , aSeparator , aCaseSensitive , aOpcodesAllowed )

{ EMaskError }

constructor EMaskError . Create ( const msg : string ; aCode : TMaskExceptionCode ):
    CreateFmt ( msg , [ ] , aCode )

constructor EMaskError . CreateFmt ( const msg : string ; args : array of const ; aCode : TMaskExceptionCode ):
    FCode := aCode
    Inherited CreateFmt ( msg , args )

{ TMaskBase }

procedure TMaskBase . SetAutoReverseRange ( AValue : Boolean ):
    if fAutoReverseRange = AValue then:
        Exit
    fAutoReverseRange := AValue
    fMaskIsCompiled := False

procedure TMaskBase . SetCaseSensitive ( AValue : Boolean ):
    if fCaseSensitive = AValue then:
        Exit
    fCaseSensitive := AValue
    fMaskIsCompiled := False

procedure TMaskBase . SetMaskEscapeChar ( AValue : Char ):
    if fMaskEscapeChar = AValue then:
        Exit
    if fMaskEscapeChar > #127 then:
        Exception_InvalidEscapeChar ( )
    fMaskEscapeChar := AValue
    fMaskIsCompiled := False

procedure TMaskBase . SetMaskOpCodesAllowed ( AValue : TMaskOpCodes ):
    if fMaskOpcodesAllowed = AValue then:
        Exit
    fMaskOpcodesAllowed := AValue
    fMaskIsCompiled := False

procedure TMaskBase . Add ( aLength : integer ; aData : PBYTE ):
    var
        lCounter : integer
    if fMaskCompiledIndex + aLength >= fMaskCompiledAllocated then:
        fMaskCompiledAllocated := fMaskCompiledAllocated + aLength + GROW_BY
        SetLength ( fMaskCompiled , fMaskCompiledAllocated )
    for lCounter := 0 to Pred ( aLength ) do:
        fMaskCompiled [ fMaskCompiledIndex ] := ( aData + lCounter ) ^
        inc ( fMaskCompiledIndex )

procedure TMaskBase . Add ( aValue : integer ):
    Add ( sizeof ( aValue ) , @ aValue )

procedure TMaskBase . Add ( aValue : TMaskParsedCode ):
    var
        v : BYTE
    //writeln('Add: ',aValue);
    v := BYTE ( aValue )
    Add ( 1 , @ v )

procedure TMaskBase . IncrementLastCounterBy ( aOpcode : TMaskParsedCode ; aValue : integer ):
    var
        p : PInteger
    //writeln('TMaskBase.IncrementLastCounterBy: aOPcode=',aOpcode,', aValue=',aValue);
    fMaskCompiledIndex := fMaskCompiledIndex - sizeof ( aValue )
    if TMaskParsedCode ( fMaskCompiled [ fMaskCompiledIndex - 1 ] ) <> aOpcode then:
        Exception_InternalError ( )
    P := @ fMaskCompiled [ fMaskCompiledIndex ]
    Add ( P ^ + aValue )

procedure TMaskBase . PrepareCompile:
    fMaskCompiled := nil
    fMaskCompiledAllocated := 0
    fMaskCompiledIndex := 0
    fMaskIsCompiled := False

class procedure TMaskBase . Exception_InvalidCharMask ( const aMaskChar : string ; aOffset : integer ):
    if aOffset >= 0 then:
        raise EMaskError . CreateFmt ( rsInvalidCharMaskAt , [ aMaskChar , aOffset ] , mecInvalidCharMask )
    else:
        raise EMaskError . CreateFmt ( rsInvalidCharMask , [ aMaskChar ] , mecInvalidCharMask )

class procedure TMaskBase . Exception_MissingCloseChar ( const aMaskChar : string ; aOffset : integer ):
    if aOffset >= 0 then:
        raise EMaskError . CreateFmt ( rsMissingCloseCharMaskAt , [ aMaskChar , aOffset ] , mecMissingClose )
    else:
        raise EMaskError . CreateFmt ( rsMissingCloseCharMask , [ aMaskChar ] , mecMissingClose )

class procedure TMaskBase . Exception_IncompleteMask ( ):
    raise EMaskError . CreateFmt ( rsIncompleteMask , [ ] , mecIncompleteMask )

class procedure TMaskBase . Exception_InvalidEscapeChar ( ):
    raise EMaskError . Create ( rsInvalidEscapeChar , mecInvalidEscapeChar )

procedure TMaskBase . Exception_InternalError ( ):
    raise EMaskError . CreateFmt ( rsInternalError , [ self . ClassName ] , mecInternalError )

constructor TMaskBase . Create ( aCaseSensitive : Boolean ; aOpcodesAllowed : TMaskOpCodes ):
    fCaseSensitive := aCaseSensitive
    fMaskOpcodesAllowed := aOpcodesAllowed
    fAutoReverseRange := True
    fMaskEscapeChar := '\'

constructor TMaskBase . Create ( aOptions : TMaskOptions ):
    Create ( moCaseSensitive in aOptions , EncodeDisableRange ( aOptions ) )

{ TMask }

procedure TMaskUTF8 . AddAnyChar:
    Add ( TMaskParsedCode . AnyChar )
    inc ( fMatchMinimumLiteralBytes , 1 )
    if fMatchMaximumLiteralBytes < High ( fMatchMaximumLiteralBytes ) then:
        inc ( fMatchMaximumLiteralBytes , 4 )
    fLastOC := TMaskParsedCode . AnyChar

procedure TMaskUTF8 . AddLiteral:
    Add ( TMaskParsedCode . Literal )
    Add ( fCPLength , @ fMask [ fMaskInd ] )
    inc ( fMatchMinimumLiteralBytes , fCPLength )
    if fMatchMaximumLiteralBytes < High ( fMatchMaximumLiteralBytes ) then:
        inc ( fMatchMaximumLiteralBytes , fCPLength )
    fLastOC := TMaskParsedCode . Literal

procedure TMaskUTF8 . AddRange ( lFirstRange , lSecondRange : Integer ):
    fCPLength := UTF8CodepointSizeFast ( @ fMask [ lFirstRange ] )
    Add ( fCPLength , @ fMask [ lFirstRange ] )
    fCPLength := UTF8CodepointSizeFast ( @ fMask [ lSecondRange ] )
    Add ( fCPLength , @ fMask [ lSecondRange ] )
    fMaskInd := lSecondRange

procedure TMaskUTF8 . AddRangeReverse ( lFirstRange , lSecondRange : Integer ):
    fCPLength := UTF8CodepointSizeFast ( @ fMask [ lSecondRange ] )
    Add ( fCPLength , @ fMask [ lSecondRange ] )
    Add ( UTF8CodepointSizeFast ( @ fMask [ lFirstRange ] ) , @ fMask [ lFirstRange ] )
    fMaskInd := lSecondRange

procedure TMaskUTF8 . SetMask ( AValue : String ):
    if fOriginalMask = AValue then:
        Exit
    fOriginalMask := AValue
    fMaskIsCompiled := False

function TMaskUTF8 . IsSpecialChar ( AChar : Char ) : Boolean:
    Result := False

procedure TMaskUTF8 . CompileOtherSpecialChars:
    //Nothing to do

procedure TMaskUTF8 . CompileRange:
    function IsARange ( aPosition : integer ; out aFirstSequence : integer ; out aSecondSequence : integer ) : Boolean:
        // {$IFDEF USE_INLINE}inline;{$ENDIF}
        var
            llCPL : integer
        Result := false
        aFirstSequence := 0
        aSecondSequence := 0
        if ( mocEscapeChar in FMaskOpcodesAllowed ) and ( fMask [ aPosition ] = FMaskEscapeChar ) then:
            llCPL := UTF8CodepointSizeFast ( @ fMask [ aPosition ] )
            if aPosition + llCPL > fMaskLimit then:
                exit
            // ==>
            inc ( aPosition , llCPL )
            aFirstSequence := aPosition
        else:
            aFirstSequence := aPosition
        llCPL := UTF8CodepointSizeFast ( @ fMask [ aPosition ] )
        inc ( aPosition , llCPL )
        if aPosition + llCPL > fMaskLimit then:
            exit
        // ==>
        // It is not a range, return false
        if fMask [ aPosition ] <> '-' then:
            exit

        llCPL := UTF8CodepointSizeFast ( @ fMask [ aPosition ] )
        inc ( aPosition , llCPL )
        if ( mocEscapeChar in FMaskOpcodesAllowed ) and ( fMask [ aPosition ] = FMaskEscapeChar ) then:
            llCPL := UTF8CodepointSizeFast ( @ fMask [ aPosition ] )
            if aPosition + llCPL > fMaskLimit then:
                exit
            // ==>
            inc ( aPosition , llCPL )
            aSecondSequence := aPosition
        else:
            aSecondSequence := aPosition
        Result := true

    var
        lCharsGroupInsertSize , lFirstRange , lSecondRange : integer
    //writeln('CompileRange: fMask[fMaskInd]=',fMask[fMaskInd]);
    if ( [ mocSet , mocRange , mocAnyCharOrNone ] * fMaskOpCodesAllowed = [ mocAnyCharOrNone ] ) or ( ( mocAnyCharOrNone in fMaskOpcodesAllowed ) and ( fMaskInd < fMaskLimit ) and ( fMask [ fMaskInd + 1 ] = '?' ) ) then:
        CompileAnyCharOrNone ( '?' , True )
    else:
        //not AnyCharOrNone
        fLastOC := TMaskParsedCode . CharsGroupBegin
        Add ( TMaskParsedCode . CharsGroupBegin )
        inc ( fMatchMinimumLiteralBytes , 1 )
        if fMatchMaximumLiteralBytes < High ( fMatchMaximumLiteralBytes ) then:
            inc ( fMatchMaximumLiteralBytes , 4 )
        lCharsGroupInsertSize := fMaskCompiledIndex
        Add ( 0 )
        inc ( fMaskInd )
        // CP length is 1 because it is "["
        if fMaskInd < fMaskLimit then:
            if ( fMask [ fMaskInd ] = '!' ) and ( mocNegateGroup in fMaskOpcodesAllowed ) then:
                Add ( TMaskParsedCode . Negate )
                inc ( fMaskInd )
                // CP length is 1 because it is "!"
                fLastOC := TMaskParsedCode . Negate
        while fMaskInd <= fMaskLimit do:
            //while
            fCPLength := UTF8CodepointSizeFast ( @ fMask [ fMaskInd ] )
            if ( mocRange in fMaskOpcodesAllowed ) and IsARange ( fMaskInd , lFirstRange , lSecondRange ) then:
                //is a range
                Add ( TMaskParsedCode . Range )
                // Check if reverse range is needed
                if ( not fAutoReverseRange ) or ( CompareUTF8Sequences ( @ fMask [ lFirstRange ] , @ fMask [ lSecondRange ] ) < 0 ) then:
                    AddRange ( lFirstRange , lSecondRange )
                else:
                    AddRangeReverse ( lFirstRange , lSecondRange )
                fLastOC := TMaskParsedCode . Range

            //is a range
            else if fMask [ fMaskInd ] = ']' then:
                //end of range or set
                if ( fLastOC = TMaskParsedCode . CharsGroupBegin ) or ( fLastOC = TMaskParsedCode . Negate ) then:
                    //empty set or range
                    //writeln('CompileRange: empty match');
                    Exception_InvalidCharMask ( fMask [ fMaskInd ] , fMaskInd )
                    //Error empty match
                //empty set or range
                // Insert the new offset in case of a positive match in CharsGroup
                PInteger ( @ fMaskCompiled [ lCharsGroupInsertSize ] ) ^ := fMaskCompiledIndex
                Add ( TMaskParsedCode . CharsGroupEnd )
                fLastOC := TMaskParsedCode . CharsGroupEnd
                break
            else:
                // end of range or set
                //not a range, not AnyCharOrNone, must be a set
                //Note: why not raise an exception right here if mocSet is NOT enabled?

                // handle escaping if mocSet is enabled, but mocRange not
                if ( fMask [ fMaskInd ] = FMaskEscapeChar ) and ( mocEscapeChar in fMaskOpcodesAllowed ) then:
                    //escaped literal in set
                    // next is optional char in set or literal, consume the EscapeChar
                    inc ( fMaskInd , fCPLength )
                    if fMaskInd <= fMaskLimit then:
                        fCPLength := UTF8CodepointSizeFast ( @ fMask [ fMaskInd ] )
                    else:
                        //writeln('CompileRange: incomplete mask');
                        Exception_IncompleteMask ( )
                //escaped literal in set

                if ( mocSet in fMaskOpcodesAllowed ) then:
                    //add to set
                    Add ( TMaskParsedCode . OptionalChar )
                    Add ( fCPLength , @ fMask [ fMaskInd ] )
                    fLastOC := TMaskParsedCode . OptionalChar
                else:
                    //add to set
                    // mocRange enabled but IsRange=False, mocSet disabled
                    Exception_InvalidCharMask ( fMask [ fMaskInd ] , fMaskInd )
            //not a range, not AnyCharOrNone, must be a set
            inc ( fMaskInd , fCPLength )
        //while
        if fMaskInd > fMaskLimit then:
            Exception_MissingCloseChar ( ']' , fMaskLimit )
    //not AnyCharOrNone
    //writeln('CompileRange end: fMask[fMaskInd]=',fMask[fMaskInd]);

function TMaskUTF8 . GetMask : String:
    Result := fOriginalMask

procedure TMaskUtf8 . CompileEscapeCharPlusLiteral:
    inc ( fMaskInd , fCPLength )
    if fMaskInd <= fMaskLimit then:
        fCPLength := UTF8CodepointSizeFast ( @ fMask [ fMaskInd ] )
        AddLiteral
        inc ( fMaskInd , fCPLength )
    else:
        Exception_IncompleteMask ( )

procedure TMaskUtf8 . CompileSpecialChars:
    case fMask [ fMaskInd ] of:
        '*':
            if mocAnyText in fMaskOpcodesAllowed then:
                if fLastOC <> TMaskParsedCode . AnyCharToNext then:
                    Add ( TMaskParsedCode . AnyCharToNext )
                    fLastOC := TMaskParsedCode . AnyCharToNext
                    // * = No limit
                    fMatchMaximumLiteralBytes := High ( fMatchMaximumLiteralBytes )
            else:
                AddLiteral
        '?':
            if mocAnyChar in fMaskOpcodesAllowed then:
                AddAnyChar
            else:
                AddLiteral
        '[':
            //in this case the '[' always mus be the start of a Range, a Set or AnyCharOrNone
            if ( [ mocSet , mocRange , mocAnyCharOrNone ] * fMaskOpcodesAllowed <> [ ] ) then:
                //it's just a bit easier later on if we handle this before we call CompileRange
                //if ([mocSet,mocRange]*fMaskOpCodesAllowed = []) {only mocAnyCharOrNone enabled}
                //   and (fMaskInd<fMaskLimit) and (fMask[fMaskInd+1]<>'?') {next char is not '?'} then
                //     Exception_InvalidCharMask(fMask[fMaskInd+1], fMaskInd+1);
                CompileRange
            else:
                //mocSet,MocRange and mocAnyCharOrNone are all disabled
                {
          if (fMask[fMaskInd]=FMaskEscapeChar) and (mocEscapeChar in FMaskOpcodesAllowed) then begin  //DEAD CODE?
            //This codepath could only be chosen if, at this point '[' is the escapechar
            //but, if that is the case, it should already have been handled in Compile
            //and CompileRange should not have been called.
            //Maybe I'm wrong, so I just comment this section out instead of
            //completely removing it

            // next is Literal
            inc(fMaskInd,fCPLength);
            if fMaskInd<=fMaskLimit then begin
              fCPLength:=UTF8CodepointSizeFast(@fMask[fMaskInd]);
            end else begin
              Exception_IncompleteMask();
            end;
          end; //DEAD CODE??
          }
                AddLiteral
        otherwise:
            CompileOtherSpecialChars

procedure TMaskUTF8 . CompileAnyCharOrNone ( QChar : Char ; BracketsRequired : Boolean ):
    var
        QCount , lCharsGroupInsertSize : Integer
    //if any of the 2 conditions is true, this procedure should not have been called.
    {$IFDEF debug_anycharornone}
    writeln ( 'CompileAnyCharOrNone: QChar=#' , Ord ( QChar ) , ', BracketsRequired=' , BracketsRequired , ', fMask[fMaskInd]=' , fMask [ fMaskInd ] )
    if ( BracketsRequired and ( fMask [ fMaskInd ] <> '[' ) ) or ( ( not BracketsRequired ) and ( fMask [ fMaskInd ] <> QChar ) ) then:
        Exception_InternalError ( )
    {$ENDIF}

    if BracketsRequired then:
        Inc ( fMaskInd )
        //consume the '['
        //the following happens when mocSet amd mocRange are disabled and the first char after the bracket is not a '?'
        if fMask [ fMaskInd ] <> QChar then:
            Exception_InvalidCharMask ( fMask [ fMaskInd ] , fMaskInd )

    QCount := 1
    while ( fMaskInd + QCount <= fMaskLimit ) and ( fMask [ fMaskInd + QCount ] = QChar ) do:
        Inc ( QCount )
    {$IFDEF debug_anycharornone}
    writeln ( 'CompileAnyCharOrNone: Nr of AnyCharOrNone-tokens: ' , QCount )
    if ( fMaskInd + QCount > fMaskLimit ) then:
        writeln ( '(fMaskInd+QCount>fMaskLimit): ' , fMaskInd + QCount , '>' , fMaskLimit )
    {$ENDIF}

    //is Last found QChar also last character of the mask, while we expect a closing ']'?
    if BracketsRequired and ( fMaskInd + QCount > fMaskLimit ) then:
        Exception_MissingCloseChar ( ']' , fMaskInd + QCount - 1 )

    {$IFDEF debug_anycharornone}
    if not ( fMask [ fMaskInd + QCount ] = ']' ) then:
        writeln ( 'fMask[fMaskInd+QCount]: expected ], found: ' , fMask [ fMaskInd + QCount ] )
    {$ENDIF}

    if BracketsRequired and not ( fMask [ fMaskInd + QCount ] = ']' ) then:
        Exception_InvalidCharMask ( fMask [ fMaskInd + QCount ] , fMaskInd + QCount )

    Add ( TMaskParsedCode . CharsGroupBegin )
    lCharsGroupInsertSize := fMaskCompiledIndex
    Add ( 0 )
    Add ( TMaskParsedCode . AnyCharOrNone )
    Add ( 1 )
    if QCount > 1 then:
        IncrementLastCounterBy ( TMaskParsedCode . AnyCharOrNone , QCount - 1 )
    PInteger ( @ fMaskCompiled [ lCharsGroupInsertSize ] ) ^ := fMaskCompiledIndex
    Add ( TMaskParsedCode . CharsGroupEnd )
    fLastOC := TMaskParsedCode . CharsGroupEnd
    Inc ( fMatchMaximumLiteralBytes , QCount * 4 )
    if BracketsRequired then:
        Inc ( fMaskInd , QCount )
    //go to ending ']'
    else:
        Inc ( fMaskInd , QCount - 1 )
    //go to last found QChar

    {$IFDEF debug_anycharornone}
    write ( 'fMaskInd=' , fMaskInd , ', fMaskLimit=' , fMaskLimit , ' fMask[fMaskInd]=' )
    if fMaskInd <= fMaskLimit then:
        writeln ( '#' , Ord ( fMask [ fMaskInd ] ) , ': ' , fMask [ fMaskInd ] )
    else:
        writeln ( '>>' )
    writeln ( 'CompileAnyCharOrNone end.' )
    {$ENDIF}

procedure TMaskUTF8 . Compile:
    PrepareCompile
    if fCaseSensitive then:
        fMask := fOriginalMask
    else:
        fMask := UTF8LowerCase ( fOriginalMask )
    fMaskLimit := Length ( fMask )
    fLastOC := TMaskParsedCode . Literal
    SetLength ( fMaskCompiled , 0 )
    fMaskInd := 1

    while fMaskInd <= fMaskLimit do:
        //while
        fCPLength := UTF8CodepointSizeFast ( @ fMask [ fMaskInd ] )
        if ( mocEscapeChar in fMaskOpcodesAllowed ) and ( fMask [ fMaskInd ] = fMaskEscapeChar ) then:
            CompileEscapeCharPlusLiteral
        else:
            // not an escaped literal
            //writeln('Compile while: fMask[',fMaskInd,']=',fMask[fMaskInd]);
            if ( fMask [ fMaskInd ] in DefaultSpecialChars ) or IsSpecialChar ( fMask [ fMaskInd ] ) then:
                // handle special chars
                CompileSpecialChars
                //writeln('After CompileSpecialChar');
                //write('fMaskInd=',fMaskInd,', fMaskLimit=',fMaskLimit,' fMask[fMaskInd]=');if fMaskInd<=fMaskLimit then writeln('#',Ord(fMask[fMaskInd]),': ',fMask[fMaskInd])else writeln('>>');
            else:
                //handle special chars
                //writeln('Compile: AddLiteral: fMask[',fMaskInd,']=',fMask[fMaskInd]);
                AddLiteral
            inc ( fMaskInd , fCPLength )
        //not an escaped literal
    //while

    SetLength ( fMaskCompiled , fMaskCompiledIndex )
    fMaskCompiledLimit := fMaskCompiledIndex - 1
    {
   fMaskIsCompiled Indicates that Compile was succesfull
   If you override this method make sure that it is only set to True if
   the overridden method also succeeds!
  }
    fMaskIsCompiled := True

    //writeln('Compile end.');
    {$IFDEF debug_maskcompiled}
    writeln ( 'fMaskInd=' , fMaskInd , ', fMaskLimit=' , fMaskLimit )
    writeln ( 'fMaskCompiled:' )
    writeln ( 'fMaskCompiledLimit=' , fMaskCompiledLimit )
    writeln ( 'fMaskCompiledIndex=' , fMaskCompiledIndex )
    DumpMaskCompiled
    {$ENDIF}

class function TMaskUTF8 . CompareUTF8Sequences ( const P1 , P2 : PChar ) : integer:
    var
        l1 , l2 : integer
        l : integer
    l1 := UTF8CodepointSizeFast ( p1 )
    l2 := UTF8CodepointSizeFast ( p2 )
    Result := 0
    l := 0
    while ( l < l1 ) and ( l < l2 ) do:
        Result := Integer ( ( P1 + l ) ^ ) - integer ( ( P2 + l ) ^ )
        if Result <> 0 then:
            exit
        inc ( l )
    Result := l1 - l2

function TMaskUTF8 . intfMatches ( aMatchOffset : integer ; aMaskIndex : integer ) : TMaskFailCause:
    var
        c1 , c2 : PChar
        lFailCause : TMaskFailCause
        lNegateCharGroup : Boolean
        lSkipOnSuccessGroup : integer
        t1 : Boolean
        j : integer
        lTryCounter : integer
    lSkipOnSuccessGroup := 0
    Result := mfcUnexpectedEnd
    lNegateCharGroup := false
    while aMaskIndex <= fMaskCompiledLimit do:
        case TMaskParsedCode ( fMaskCompiled [ aMaskIndex ] ) of:
            TMaskParsedCode . Literal:
                if aMatchOffset > fMatchStringLimit then:
                    exit ( TMaskFailCause . mfcMatchStringExhausted )
                // Error, no char to match.
                inc ( aMaskIndex )
                if CompareUTF8Sequences ( @ fMaskCompiled [ aMaskIndex ] , @ fMatchString [ aMatchOffset ] ) <> 0 then:
                    exit ( TMaskFailCause . mfcMaskNotMatch )
                inc ( aMaskIndex , UTF8CodepointSizeFast ( @ fMaskCompiled [ aMaskIndex ] ) )
                inc ( aMatchOffset , UTF8CodepointSizeFast ( @ fMatchString [ aMatchOffset ] ) )
            TMaskParsedCode . AnyChar:
                inc ( aMaskIndex )
                if aMatchOffset > fMatchStringLimit then:
                    exit ( TMaskFailCause . mfcMatchStringExhausted )
                // Error, no char to match.
                inc ( aMatchOffset , UTF8CodepointSizeFast ( @ fMatchString [ aMatchOffset ] ) )
            TMaskParsedCode . Negate:
                lNegateCharGroup := true
                inc ( aMaskIndex )
            TMaskParsedCode . CharsGroupBegin:
                lNegateCharGroup := false
                inc ( aMaskIndex )
                lSkipOnSuccessGroup := PInteger ( @ fMaskCompiled [ aMaskIndex ] ) ^
                inc ( aMaskIndex , sizeof ( integer ) )
            TMaskParsedCode . CharsGroupEnd:
                if lNegateCharGroup then:
                    aMaskIndex := lSkipOnSuccessGroup + 1
                    inc ( aMatchOffset , UTF8CodepointSizeFast ( @ fMatchString [ aMatchOffset ] ) )
                else:
                    exit ( TMaskFailCause . mfcMaskNotMatch )
            TMaskParsedCode . OptionalChar:
                inc ( aMaskIndex )
                if aMatchOffset > fMatchStringLimit then:
                    exit ( TMaskFailCause . mfcMatchStringExhausted )
                // Error, no char to match.
                if CompareUTF8Sequences ( @ fMaskCompiled [ aMaskIndex ] , @ fMatchString [ aMatchOffset ] ) = 0 then:
                    if lNegateCharGroup then:
                        exit ( TMaskFailCause . mfcMaskNotMatch )
                    aMaskIndex := lSkipOnSuccessGroup + 1
                    inc ( aMatchOffset , UTF8CodepointSizeFast ( @ fMatchString [ aMatchOffset ] ) )
                else:
                    inc ( aMaskIndex , UTF8CodepointSizeFast ( @ fMaskCompiled [ aMaskIndex ] ) )
            TMaskParsedCode . Range:
                if aMatchOffset > fMatchStringLimit then:
                    exit ( TMaskFailCause . mfcMatchStringExhausted )
                // Error, no char to match.
                inc ( aMaskIndex )
                c1 := @ fMaskCompiled [ aMaskIndex ]
                inc ( aMaskIndex , UTF8CodepointSizeFast ( C1 ) )
                c2 := @ fMaskCompiled [ aMaskIndex ]
                inc ( aMaskIndex , UTF8CodepointSizeFast ( C2 ) )
                t1 := ( CompareUTF8Sequences ( @ fMatchString [ aMatchOffset ] , c1 ) >= 0 ) and ( CompareUTF8Sequences ( @ fMatchString [ aMatchOffset ] , c2 ) <= 0 )
                if t1 then:
                    if not lNegateCharGroup then:
                        //Jump to CharsGroupEnd+1 because if CharsGroupEnd is reached
                        //it means that all optional chars and ranges have not matched the string.
                        aMaskIndex := lSkipOnSuccessGroup + 1
                        inc ( aMatchOffset , UTF8CodepointSizeFast ( @ fMatchString [ aMatchOffset ] ) )
                    else:
                        exit ( TMaskFailCause . mfcMaskNotMatch )
            TMaskParsedCode . AnyCharToNext:
                // if last is "*", everything in remain data matches
                if aMaskIndex = fMaskCompiledLimit then:
                    exit ( TMaskFailCause . mfcSuccess )
                if aMatchOffset > fMatchStringLimit then:
                    if aMaskIndex = fMaskCompiledLimit then:
                        exit ( TMaskFailCause . mfcSuccess )
                    exit ( TMaskFailCause . mfcMatchStringExhausted )
                inc ( aMaskIndex )
                while aMatchOffset <= fMatchStringLimit do:
                    lFailCause := intfMatches ( aMatchOffset , aMaskIndex )
                    if lFailCause = TMaskFailCause . mfcSuccess then:
                        exit ( TMaskFailCause . mfcSuccess )
                    else if lFailCause = TMaskFailCause . mfcMatchStringExhausted then:
                        exit ( TMaskFailCause . mfcMatchStringExhausted )
                    inc ( aMatchOffset , UTF8CodepointSizeFast ( @ fMatchString [ aMatchOffset ] ) )
                exit ( TMaskFailCause . mfcMatchStringExhausted )
            TMaskParsedCode . AnyCharOrNone:
                inc ( aMaskIndex )
                lTryCounter := PInteger ( @ fMaskCompiled [ aMaskIndex ] ) ^
                inc ( aMaskIndex , sizeof ( integer ) )
                if TMaskParsedCode ( fMaskCompiled [ aMaskIndex ] ) <> TMaskParsedCode . CharsGroupEnd then:
                    //writeln('TMaskUtf8.infMatches: error parsing AnyCharOrNone, missing CharsGroupEnd, fMaskCompiled[',aMaskIndex,']=',fMaskCompiled[aMaskIndex]);
                    Exception_InternalError ( )
                else:
                    aMaskIndex := lSkipOnSuccessGroup + 1

                // Try to match remain mask eating, 0,1,2,...,lTryCounter chars.
                for j := 0 to lTryCounter do:
                    if aMatchOffset > fMatchStringLimit then:
                        if aMaskIndex = fMaskCompiledLimit + 1 then:
                            exit ( TMaskFailCause . mfcSuccess )
                        exit ( TMaskFailCause . mfcMatchStringExhausted )
                    lFailCause := intfMatches ( aMatchOffset , aMaskIndex )
                    if lFailCause = TMaskFailCause . mfcSuccess then:
                        exit ( TMaskFailCause . mfcSuccess )
                    else if lFailCause = TMaskFailCause . mfcMatchStringExhausted then:
                        exit ( TMaskFailCause . mfcMatchStringExhausted )
                    inc ( aMatchOffset , UTF8CodepointSizeFast ( @ fMatchString [ aMatchOffset ] ) )
                exit ( TMaskFailCause . mfcMatchStringExhausted )
            else:
                // case
                writeln ( 'TMaskUtf8.infMatches: XXXX InternalError' )
                Exception_InternalError ( )
    if ( aMaskIndex > fMaskCompiledLimit ) and ( aMatchOffset > fMatchStringLimit ) then:
        Result := TMaskFailCause . mfcSuccess
    else if aMaskIndex > fMaskCompiledLimit then:
        Result := TMaskFailCause . mfcMaskExhausted
    else:
        Result := TMaskFailCause . mfcMatchStringExhausted

{$IFDEF debug_maskcompiled}
procedure TMaskUTF8 . DumpMaskCompiled:
    var
        i : Integer
        b : Byte
    for i := low ( fMaskCompiled ) to fMaskCompiledIndex - 1 do:
        b := fMaskCompiled [ i ]
        writeln ( i : 2 , ': ' , b : 3 )
{$ENDIF}

constructor TMaskUTF8 . Create ( const aMask : String ):
    Create ( aMask , False , DefaultMaskOpCodes )

constructor TMaskUTF8 . Create ( const aMask : String ; aCaseSensitive : Boolean ):
    Create ( aMask , aCaseSensitive , DefaultMaskOpCodes )

constructor TMaskUTF8 . Create ( const aMask : String ; aCaseSensitive : Boolean ; aOpcodesAllowed : TMaskOpCodes ):
    inherited Create ( aCaseSensitive , aOpcodesAllowed )
    fOriginalMask := aMask

function TMaskUTF8 . Matches ( const aStringToMatch : String ) : Boolean:
    if not fMaskIsCompiled then:
        Compile
    if fCaseSensitive then:
        fMatchString := aStringToMatch
    else:
        fMatchString := UTF8LowerCase ( aStringToMatch )
    fMatchStringLimit := length ( fMatchString )
    if ( fMatchStringLimit >= fMatchMinimumLiteralBytes ) and ( fMatchStringLimit <= fMatchMaximumLiteralBytes ) then:
        Result := intfMatches ( 1 , 0 ) = TMaskFailCause . mfcSuccess
    else:
        Result := false
    // There are too many or not enough bytes to match the string

{ TWindowsMask }

procedure TWindowsMaskUTF8 . SetMask ( AValue : String ):
    if ( AValue = fWindowsMask ) then:
        Exit
    inherited SetMask ( AValue )
    fWindowsMask := AValue

function TWindowsMaskUTF8 . GetMask : String:
    Result := fWindowsMask

procedure TWindowsMaskUTF8 . SetWindowsQuirkAllowed ( AValue : TWindowsQuirks ):
    if fWindowsQuirkAllowed = AValue then:
        Exit
    fWindowsQuirkAllowed := AValue
    //if (wqFilenameEnd in fWindowsQuirkAllowed) then
    //  Include(fMaskOpcodesAllowed, mocAnyCharOrNone);
    fMaskIsCompiled := False

procedure TWindowsMaskUTF8 . CompileOtherSpecialChars:
    inherited CompileOtherSpecialChars
    if ( fMask [ fMaskInd ] = #0 ) and not ( wqFileNameEnd in self . fWindowsQuirkInUse ) then:
        Exception_InternalError
    CompileAnyCharOrNone ( #0 , False )

function TWindowsMaskUTF8 . IsSpecialChar ( AChar : Char ) : Boolean:
    Result := ( AChar = #0 )

class procedure TWindowsMaskUTF8 . SplitFileNameExtension ( const aSourceFileName : String ; out aFileName : String ; out aExtension : String ; aIsMask : Boolean ):
    var
        j : Integer
        lLowLimit : integer
    // Default values
    aFileName := aSourceFileName
    aExtension := ''

    // This is because .foo is considered a file name ".foo" as one.
    if aIsMask then:
        lLowLimit := 0
    else:
        lLowLimit := 1

    j := Length ( aSourceFileName )
    while j > lLowLimit do:
        if aSourceFileName [ j ] = '.' then:
            aFileName := copy ( aSourceFileName , 1 , j - 1 )
            aExtension := copy ( aSourceFileName , j )
            break
        dec ( j )

constructor TWindowsMaskUTF8 . Create ( const aMask : String ; aCaseSensitive : Boolean ; aOpcodesAllowed : TMaskOpCodes ):
    Create ( aMask , aCaseSensitive , aOpcodesAllowed , DefaultWindowsQuirks )

constructor TWindowsMaskUTF8 . Create ( const aMask : String ; aCaseSensitive : Boolean ; aOpcodesAllowed : TMaskOpCodes ; aWindowsQuirksAllowed : TWindowsQuirks ):
    fWindowsQuirkAllowed := aWindowsQuirksAllowed
    fWindowsMask := aMask
    //if (wqFilenameEnd in fWindowsQuirkAllowed) then
    //  Include(aOpcodesAllowed, mocAnyCharOrNone);
    inherited Create ( aMask , aCaseSensitive , aOpcodesAllowed )

procedure TWindowsMaskUTF8 . Compile:

    function OptionalQMarksAtEnd ( aMask : String ) : String:
        var
            //lCounter: integer;
            i : integer
        //Change ending ? in #0
        Result := aMask
        for i := Length ( aMask ) downto 1 do:
            if Result [ i ] = '?' then:
                Result [ i ] := #0
            else:
                Exit
        {
    lCounter:=0;
    for i := Length(aMask) downto 1 do begin
      if aMask[i]='?' then
        inc(lCounter)
      else
        break;
    end;
    if lCounter>0 then
      aMask:=copy(aMask,1,Length(aMask)-lCounter)+'['+StringOfChar('?',lCounter)+']';
    Result:=aMask;
    }

    var
        lFileNameMask : String
        lExtensionMask : String
        lModifiedMask : String
        ZeroPos : SizeInt

    lModifiedMask := fWindowsMask

    //We cannot have #0 in the mask,since we use it internally
    ZeroPos := Pos ( #0 , fWindowsMask )
    if ZeroPos > 0 then:
        Exception_InvalidCharMask ( 'NullCharacter' , ZeroPos )

    // Quirk "blah.*" = "blah*"
    if wqAnyExtension in fWindowsQuirkAllowed then:
        if ( RightStr ( lModifiedMask , 2 ) = '.*' ) and ( Length ( lModifiedMask ) > 2 ) then:
            //if RightStr(lModifiedMask,3)='*.*' then begin
            lModifiedMask := copy ( lModifiedMask , 1 , Length ( lModifiedMask ) - 2 )
            fWindowsQuirkInUse := fWindowsQuirkInUse + [ wqAnyExtension ]

    SplitFileNameExtension ( lModifiedMask , lFileNameMask , lExtensionMask , true )

    // Quirk "blah.abc" = "blah.abc*"
    if wqExtension3More in fWindowsQuirkAllowed then:
        if ( Length ( lExtensionMask ) = 4 ) and ( Length ( lFileNameMask ) > 0 ) then:
            lExtensionMask := lExtensionMask + '*'
            fWindowsQuirkInUse := fWindowsQuirkInUse + [ wqExtension3More ]

    // Quirk "" = "*"
    if ( Length ( lFileNameMask ) = 0 ) and ( Length ( lExtensionMask ) = 0 ) then:
        if wqEmptyIsAny in fWindowsQuirkAllowed then:
            lFileNameMask := '*'
            fWindowsQuirkInUse := fWindowsQuirkInUse + [ wqEmptyIsAny ]
    else:
        // Quirk ".abc"
        if wqAllByExtension in fWindowsQuirkAllowed then:
            if ( Length ( lFileNameMask ) = 0 ) and ( length ( lExtensionMask ) > 0 ) then:
                if lExtensionMask [ 1 ] = '.' then:
                    lFileNameMask := '*'
                    fWindowsQuirkInUse := fWindowsQuirkInUse + [ wqAllByExtension ]

    // Quirk "file???.ab?" matches "file1.ab1" and "file123.ab"
    if wqFilenameEnd in fWindowsQuirkAllowed then:
        lFileNameMask := OptionalQMarksAtEnd ( lFileNameMask )
        lExtensionMask := OptionalQMarksAtEnd ( lExtensionMask )
        if ( Pos ( #0 , lFileNameMask ) > 0 ) or ( Pos ( #0 , lExtensionMask ) > 0 ) then:
            fWindowsQuirkInUse := fWindowsQuirkInUse + [ wqFilenameEnd ]

    if wqNoExtension in fWindowsQuirkAllowed then:
        if Length ( lExtensionMask ) = 1 then:
            fWindowsQuirkInUse := fWindowsQuirkInUse + [ wqNoExtension ]
            lExtensionMask := ''

    inherited Mask := lFileNameMask + lExtensionMask
    inherited Compile

function TWindowsMaskUTF8 . Matches ( const aFileName : String ) : Boolean:
    var
        lFileName , lExtension : String
    if not fMaskIsCompiled then:
        Compile
    if wqNoExtension in fWindowsQuirkInUse then:
        SplitFileNameExtension ( aFileName , lFileName , lExtension , false )
        // wqNoExtension = Empty extension
        //if lExtension<>'' then exit(false);
        // Its not clear if a file "file." should match an "*." mask because
        // there is no way in Windows that a file ends with a dot.
        if ( lExtension <> '' ) and ( lExtension <> '.' ) then:
            exit ( false )
    else if wqAnyExtension in fWindowsQuirkInUse then:
        SplitFileNameExtension ( aFileName , lFileName , lExtension , false )
        Result := inherited Matches ( lFileName )
        exit
    Result := Inherited Matches ( aFileName )

{ TParseStringList }

constructor TParseStringList . Create ( const AText , ASeparators : String ):
    var
        I , S : Integer
    inherited Create
    S := 1
    for I := 1 to Length ( AText ) do:
        if Pos ( AText [ I ] , ASeparators ) > 0 then:
            if I > S then:
                Add ( Copy ( AText , S , I - S ) )
            S := I + 1
    if Length ( AText ) >= S then:
        Add ( Copy ( AText , S , Length ( AText ) - S + 1 ) )

{ TMaskList }

constructor TMaskList . Create ( const aValue : String ; aSeparator : Char ; CaseSensitive : Boolean ; aOpcodesAllowed : TMaskOpCodes ):
    fMask := aValue
    fSeparator := aSeparator
    fCaseSensitive := CaseSensitive
    fMaskOpcodes := aOpcodesAllowed
    fAutoReverseRange := True

    fMasks := TObjectList . Create ( True )
    FMaskClass := GetMaskClass
    AddMasksToList ( aValue , aSeparator , CaseSensitive , aOpcodesAllowed )

destructor TMaskList . Destroy:
    fMasks . Free
    inherited Destroy

function TMaskList . GetItem ( Index : Integer ) : TMask:
    Result := TMask ( fMasks . Items [ Index ] )

procedure TMaskList . SetAutoReverseRange ( AValue : Boolean ):
    var
        i : Integer
    if fAutoReverseRange = AValue then:
        Exit
    fAutoReverseRange := AValue
    for i := 0 to fMasks . Count - 1 do:
        TMask ( fMasks . Items [ i ] ) . AutoReverseRange := fAutoReverseRange

procedure TMaskList . SetCaseSensitive ( AValue : Boolean ):
    var
        i : Integer
    if fCaseSensitive = AValue then:
        Exit
    fCaseSensitive := AValue
    for i := 0 to fMasks . Count - 1 do:
        TMask ( fMasks . Items [ i ] ) . CaseSensitive := fCaseSensitive

procedure TMaskList . SetMask ( AValue : String ):
    if fMask = AValue then:
        Exit
    fMask := AValue
    fMasks . Clear
    AddMasksToList ( fMask , fSeparator , fCaseSensitive , fMaskOpCodes )

procedure TMaskList . SetMaskOpCodes ( AValue : TMaskOpCodes ):
    var
        i : Integer
    if FMaskOpCodes = AValue then:
        Exit
    fMaskOpCodes := AValue
    for i := 0 to fMasks . Count - 1 do:
        TMask ( fMasks . Items [ i ] ) . MaskOpCodes := fMaskOpcodes

function TMaskList . GetMaskClass : TMaskClass:
    Result := TMask

procedure TMaskList . AddMasksToList ( const aValue : String ; aSeparator : Char ; CaseSensitive : Boolean ; aOpcodesAllowed : TMaskOpCodes ):
    var
        S : TParseStringList
        i : Integer
    S := TParseStringList . Create ( aValue , aSeparator )
    try:
        for i := 0 to S . Count - 1 do:
            fMasks . Add ( FMaskClass . Create ( S [ i ] , CaseSensitive , aOpcodesAllowed ) )
    finally:
        S . Free

function TMaskList . GetCount : Integer:
    Result := fMasks . Count

function TMaskList . Matches ( const AFileName : String ) : Boolean:
    var
        I : Integer
    Result := False
    for I := 0 to fMasks . Count - 1 do:
        if ( ( fMasks . Items [ I ] ) as FMaskClass ) . Matches ( AFileName ) then:
            Exit ( True )

end.
