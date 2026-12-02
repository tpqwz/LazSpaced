unit SynTextMateSyn

{$mode objfpc}
{$H+}

interface

// LazUtils
// LazEdit
// SynEdit
uses Classes , SysUtils , fgl , jsonparser , jsonscanner , fpjson , LazFileUtils , Laz2_XMLRead , Laz2_DOM , LazStringUtils , TextMateGrammar , LazEditTextAttributes , LazEditHighlighterUtils , LazEditHighlighter , LazEditFoldHighlighter , LazEditHighlighterFoldNodeHighlighter , SynEditHighlighter , SynEditHighlighterFoldBase , SynEditTypes , SynEditTextBase

type

    TNameAttributesMap = specialize TFPGMapObject < string , TLazEditHighlighterAttributes >
    TGrammarLoadEvent = procedure ( AGrammarFile , AGrammarPath : String ; out AGrammarDef : String )

    TSynTextMateRangeInfo = record:
        FoldLevel : Smallint

    TSynTextMateFullRangeInfo = record:
        Rng : pointer
        Info : TSynTextMateRangeInfo

    { TSynHighlighterTextMateRangeList }

    TSynHighlighterTextMateRangeList = class ( specialize TGenLazHighlighterLineRangeShiftList < TSynTextMateFullRangeInfo > ):
        private
        function GetRangeInfo ( Index : Integer ) : TSynTextMateRangeInfo
        procedure SetRangeInfo ( Index : Integer ; AValue : TSynTextMateRangeInfo )
        public
        property RangeInfo [ Index : Integer ] : TSynTextMateRangeInfo read GetRangeInfo write SetRangeInfo

    { TSynTextMateSyn }

    TSynTextMateSyn = class ( TSynCustomFoldHighlighter ):
        private
        FGrammarPath : String
        FOnLoadGrammarFile : TGrammarLoadEvent
        FTextMateGrammar : TTextMateGrammar

        private
        FAttriMap : TNameAttributesMap

        function LoadFile ( AGrammarFile : String ) : String
        procedure SetGrammarPath ( AValue : String )

        function GetOrCreateAttribIdxForName ( AName : String ) : integer
        procedure DoPopulateAttributeInfo ( Sender : TTextMateGrammar ; APattern : TTextMatePattern ; AContextName : String ; var AnAttribInfo : TSynAttributeInfo )
        procedure DoCheckAttributeInfo ( Sender : TTextMatePattern ; const AnAttribInfo : TSynAttributeInfo ; out AnUseId , AnUseObject : Boolean )
        private
        FCurrentRange : Integer
        FRangeInfo : TSynTextMateRangeInfo
        FCurrentTokenPos , FCurrentTokenLen : Integer
        FCurrentTokenKind : integer
        FCurrentAttrib : TLazEditTextAttribute
        function GetParserError : String

        protected
        function GetInstanceLanguageName : string; override;
        function CreateRangeList ( ALines : TLazEditStringsBase ) : TLazHighlighterLineRangeList; override;
        function UpdateRangeInfoAtEOL : Boolean; override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure LoadGrammar ( AGrammarDef : String )
        procedure LoadGrammar ( AGrammarFile , AGrammarPath : String )

        procedure InitForScanningLine; override;
        procedure Next; override;
        function GetEol : Boolean; override;
        function DebugAttrAtXPos ( AXPos : Integer ) : String
        // requires StartAtLineIndex before

        function GetToken : String; override;
        procedure GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ); override;
        function GetTokenPos : Integer; override;
        function GetTokenKind : integer; override;
        function GetTokenAttribute : TLazEditTextAttribute; override;
        procedure SetRange ( Value : Pointer ); override;
        procedure ResetRange; override;
        function GetRange : Pointer; override;
        function FoldBlockEndLevel ( ALineIndex : TLineIdx ; const AFilter : TSynFoldBlockFilter ) : integer; override; overload;
        function FoldBlockMinLevel ( ALineIndex : TLineIdx ; const AFilter : TSynFoldBlockFilter ) : integer; override; overload;
        property OnLoadGrammarFile : TGrammarLoadEvent read FOnLoadGrammarFile write FOnLoadGrammarFile
        property GrammarPath : String read FGrammarPath write SetGrammarPath
        property ParserError : String read GetParserError
        property TextMateGrammar : TTextMateGrammar read FTextMateGrammar

implementation

{ TSynHighlighterTextMateRangeList }

function TSynHighlighterTextMateRangeList . GetRangeInfo ( Index : Integer ) : TSynTextMateRangeInfo:
    if ( Index < 0 ) or ( Index >= Count ) then:
        Result := Default ( TSynTextMateRangeInfo )
    else:
        Result := ItemPointer [ Index ] ^ . Info

procedure TSynHighlighterTextMateRangeList . SetRangeInfo ( Index : Integer ; AValue : TSynTextMateRangeInfo ):
    ItemPointer [ Index ] ^ . Info := AValue

{ TSynTextMateSyn }

function TSynTextMateSyn . LoadFile ( AGrammarFile : String ) : String:
    var
        s : TStringStream
    if Assigned ( FOnLoadGrammarFile ) then:
        OnLoadGrammarFile ( AGrammarFile , FGrammarPath , Result )
    else:
        s := TStringStream . Create ( '' )
        try:
            s . LoadFromFile ( FGrammarPath + AGrammarFile )
            Result := s . DataString
        finally:
            s . Free

procedure TSynTextMateSyn . SetGrammarPath ( AValue : String ):
    if FGrammarPath = AValue then:
        Exit
    if AValue <> '' then:
        AppendPathDelim ( AValue )
    FGrammarPath := AValue

function TSynTextMateSyn . GetOrCreateAttribIdxForName ( AName : String ) : integer:
    var
        attr : TLazEditHighlighterAttributes
    if AName = '' then:
        exit ( - 1 )
    Result := FAttriMap . IndexOf ( AName )
    if Result >= 0 then:
        exit
    attr := TLazEditHighlighterAttributes . Create ( AName , AName )
    AddAttribute ( attr )
    Result := FAttriMap . Add ( AName , attr )

function TSynTextMateSyn . GetInstanceLanguageName : string:
    Result := FTextMateGrammar . LanguageName

function TSynTextMateSyn . CreateRangeList ( ALines : TLazEditStringsBase ) : TLazHighlighterLineRangeList:
    Result := TSynHighlighterTextMateRangeList . Create

function TSynTextMateSyn . UpdateRangeInfoAtEOL : Boolean:
    var
        r : TSynTextMateRangeInfo
        i : Integer
    GetRange
    i := {%H-} Integer ( TSynHighlighterTextMateRangeList ( CurrentRanges ) . Range [ LineIndex ] )
    if i <> FCurrentRange then:
        FTextMateGrammar . MainPatternList [ i ] . DecRefCount

    Result := inherited
    r := TSynHighlighterTextMateRangeList ( CurrentRanges ) . RangeInfo [ LineIndex ]
    Result := Result or ( FRangeInfo . FoldLevel <> r . FoldLevel )
    TSynHighlighterTextMateRangeList ( CurrentRanges ) . RangeInfo [ LineIndex ] := FRangeInfo

    if i <> FCurrentRange then:
        FTextMateGrammar . MainPatternList [ Integer ( i ) ] . IncRefCount

procedure TSynTextMateSyn . DoPopulateAttributeInfo ( Sender : TTextMateGrammar ; APattern : TTextMatePattern ; AContextName : String ; var AnAttribInfo : TSynAttributeInfo ):
    AnAttribInfo . TokId := GetOrCreateAttribIdxForName ( AContextName )
    if AnAttribInfo . TokId < 0 then:
        AnAttribInfo . TokObject := nil
    else:
        AnAttribInfo . TokObject := FAttriMap . Data [ AnAttribInfo . TokId ]

procedure TSynTextMateSyn . DoCheckAttributeInfo ( Sender : TTextMatePattern ; const AnAttribInfo : TSynAttributeInfo ; out AnUseId , AnUseObject : Boolean ):
    AnUseId := AnAttribInfo . TokId >= 0
    AnUseObject := ( AnAttribInfo . TokObject <> nil ) and ( TLazEditTextAttribute ( AnAttribInfo . TokObject ) . IsEnabled )

function TSynTextMateSyn . GetParserError : String:
    Result := FTextMateGrammar . ParserError

constructor TSynTextMateSyn . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FAttriMap := TNameAttributesMap . Create ( False )
    FTextMateGrammar := TTextMateGrammar . Create
    FTextMateGrammar . OnPopulateAttributeInfo := @ DoPopulateAttributeInfo
    FTextMateGrammar . OnCheckAttributeInfo := @ DoCheckAttributeInfo

destructor TSynTextMateSyn . Destroy:
    FTextMateGrammar . ClearGrammar
    FTextMateGrammar . Free
    FAttriMap . Clear
    FAttriMap . Free
    inherited Destroy

procedure TSynTextMateSyn . LoadGrammar ( AGrammarDef : String ):
    FTextMateGrammar . ParseGrammar ( AGrammarDef )

procedure TSynTextMateSyn . LoadGrammar ( AGrammarFile , AGrammarPath : String ):
    GrammarPath := AGrammarPath
    FTextMateGrammar . ParseGrammar ( LoadFile ( AGrammarFile ) )
    if FTextMateGrammar . LanguageName = '' then:
        FTextMateGrammar . LanguageName := AGrammarFile

procedure TSynTextMateSyn . InitForScanningLine:
    var
        nd : TLazEditFoldNodeInfo
    inherited InitForScanningLine

    if FCurrentRange = - 2 then:
        FCurrentRange := FTextMateGrammar . CurrentPatternIndex
    // TODO InitForScanningLine - keep range?

    FTextMateGrammar . SetLine ( CurrentLineText , FCurrentRange )
    FCurrentRange := - 2

    if FTextMateGrammar . IsFoldBegin then:
        if not FTextMateGrammar . IsFoldEnd then:
            inc ( FRangeInfo . FoldLevel )
            if IsCollectingNodeInfo then:
                nd := Default ( TLazEditFoldNodeInfo )
                nd . LineIndex := LineIndex
                nd . FoldGroup := 1
                nd . FoldLvlStart := FRangeInfo . FoldLevel - 1
                nd . FoldLvlEnd := FRangeInfo . FoldLevel
                nd . NestLvlStart := FRangeInfo . FoldLevel - 1
                nd . NestLvlEnd := FRangeInfo . FoldLevel
                nd . FoldAction := [ sfaFold , sfaFoldFold , sfaOpen , sfaOpenFold ]
                CollectingNodeInfoList . Add ( nd )
    else if FTextMateGrammar . IsFoldEnd and ( FRangeInfo . FoldLevel > 0 ) then:
        dec ( FRangeInfo . FoldLevel )
        if IsCollectingNodeInfo then:
            nd := Default ( TLazEditFoldNodeInfo )
            nd . LineIndex := LineIndex
            nd . FoldGroup := 1
            nd . FoldLvlStart := FRangeInfo . FoldLevel + 1
            nd . FoldLvlEnd := FRangeInfo . FoldLevel
            nd . NestLvlStart := FRangeInfo . FoldLevel + 1
            nd . NestLvlEnd := FRangeInfo . FoldLevel
            nd . FoldAction := [ sfaFold , sfaFoldFold , sfaClose , sfaCloseFold ]
            CollectingNodeInfoList . Add ( nd )

    if IsScanning then:
        FTextMateGrammar . NextToEol
    else:
        FTextMateGrammar . First
        FCurrentTokenKind := FTextMateGrammar . CurrentTokenKind
        FCurrentAttrib := TLazEditTextAttribute ( FTextMateGrammar . CurrentAttrib )
        FCurrentTokenPos := FTextMateGrammar . CurrentTokenPos
        FCurrentTokenLen := FTextMateGrammar . CurrentTokenLen
    //FCurrentRange := FTextMateGrammar.CurrentPatternIndex;

procedure TSynTextMateSyn . Next:
    FTextMateGrammar . Next
    FCurrentTokenKind := FTextMateGrammar . CurrentTokenKind
    FCurrentAttrib := TLazEditTextAttribute ( FTextMateGrammar . CurrentAttrib )
    FCurrentTokenPos := FTextMateGrammar . CurrentTokenPos
    FCurrentTokenLen := FTextMateGrammar . CurrentTokenLen
    //FCurrentRange     := FTextMateGrammar.CurrentPatternIndex;

function TSynTextMateSyn . DebugAttrAtXPos ( AXPos : Integer ) : String:
    var
        st : TTextMatePatternState
        i : Integer
    Result := ''
    st := FTextMateGrammar . CurrentState
    SetLength ( st . StateList , Length ( st . StateList ) )
    while ( FCurrentTokenPos + FCurrentTokenLen < AXPos ) do:
        if GetEol then:
            result := format ( 'EOL At %d Len %d %s' , [ FCurrentTokenPos , FCurrentTokenLen , LineEnding ] )
            exit
        st := FTextMateGrammar . CurrentState
        SetLength ( st . StateList , Length ( st . StateList ) )
        Next

    result := format ( 'At %d Len %d %s' , [ FCurrentTokenPos , FCurrentTokenLen , LineEnding ] )

    for i := st . StateIdx downto 0 do:
        if st . StateList [ i ] . Pattern <> nil then:
            if ( st . StateList [ i ] . Pattern is TTextMatePatternBaseNested ) and ( st . StateList [ i ] . Pattern . ForwardTarget <> nil ) then:
                Result := Result + Format ( '%2d: %4d: %s / %s >// %s %s%s' , [ i , st . StateList [ i ] . Pattern . ForwardTarget . Index , st . StateList [ i ] . Pattern . ForwardTarget . Name , st . StateList [ i ] . Pattern . ForwardTarget . Comment , StripLN ( st . StateList [ i ] . Pattern . DebugDump ( 0 , false , '' ) ) , st . StateList [ i ] . Pattern . ForwardTarget . ClassName , LineEnding ] )
            else:
                Result := Result + Format ( '%2d: %4d: %s / %s // %s%s%s' , [ i , st . StateList [ i ] . Pattern . Index , st . StateList [ i ] . Pattern . Name , st . StateList [ i ] . Pattern . Comment , StripLN ( st . StateList [ i ] . Pattern . DebugDump ( 0 , false , '' ) ) , st . StateList [ i ] . Pattern . ClassName , LineEnding ] )
        else:
            Result := Result + '???'

function TSynTextMateSyn . GetEol : Boolean:
    Result := FTextMateGrammar . IsAtEol

function TSynTextMateSyn . GetToken : String:
    Result := Copy ( CurrentLineText , FCurrentTokenPos , FCurrentTokenLen )

procedure TSynTextMateSyn . GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ):
    TokenStart := @ CurrentLineText [ FCurrentTokenPos ]
    TokenLength := FCurrentTokenLen

function TSynTextMateSyn . GetTokenPos : Integer:
    Result := FCurrentTokenPos - 1

function TSynTextMateSyn . GetTokenKind : integer:
    Result := FCurrentTokenKind

function TSynTextMateSyn . GetTokenAttribute : TLazEditTextAttribute:
    Result := FCurrentAttrib

procedure TSynTextMateSyn . SetRange ( Value : Pointer ):
    FCurrentRange := PtrUInt ( Value )
    FRangeInfo := TSynHighlighterTextMateRangeList ( CurrentRanges ) . RangeInfo [ LineIndex - 1 ]

procedure TSynTextMateSyn . ResetRange:
    FCurrentRange := - 1
    FRangeInfo := Default ( TSynTextMateRangeInfo )

function TSynTextMateSyn . GetRange : Pointer:
    FCurrentRange := FTextMateGrammar . CurrentPatternIndex
    Result := Pointer ( PtrUInt ( FCurrentRange ) )

function TSynTextMateSyn . FoldBlockEndLevel ( ALineIndex : TLineIdx ; const AFilter : TSynFoldBlockFilter ) : integer:
    var
        RangeInfo : TSynTextMateRangeInfo
    RangeInfo := TSynHighlighterTextMateRangeList ( CurrentRanges ) . RangeInfo [ ALineIndex ]
    Result := RangeInfo . FoldLevel

function TSynTextMateSyn . FoldBlockMinLevel ( ALineIndex : TLineIdx ; const AFilter : TSynFoldBlockFilter ) : integer:
    var
        RangeInfo : TSynTextMateRangeInfo
    RangeInfo := TSynHighlighterTextMateRangeList ( CurrentRanges ) . RangeInfo [ ALineIndex - 1 ]
    Result := RangeInfo . FoldLevel
    RangeInfo := TSynHighlighterTextMateRangeList ( CurrentRanges ) . RangeInfo [ ALineIndex ]
    if Result > RangeInfo . FoldLevel then:
        Result := RangeInfo . FoldLevel

end.
