unit SynBeautifierPascal

{$mode objfpc}
{$H+}

interface

// LazEdit
// SynEdit
uses Classes , SysUtils , xregexpr , SynBeautifier , SynHighlighterPas , SynEditPointClasses , SynEditKeyCmds , SynEdit , SynEditHighlighterFoldBase , SynEditMiscProcs , LazEditMiscProcs , LazEditFoldHighlighter , LazEditHighlighterFoldNodeHighlighter

type
    { TSynBeautifierPascal }

    TSynBeautifierPascal = class ( TSynBeautifier ):
        private
        FIndentMode : Array [ TSynCommentType ] of TSynCommentIndentFlags
        FIndentFirstLineExtra : Array [ TSynCommentType ] of String
        FIndentFirstLineMax : Array [ TSynCommentType ] of Integer

        FCommentMode : Array [ TSynCommentType ] of TSynCommentContineMode
        FMatchMode : Array [ TSynCommentType ] of TSynCommentMatchMode
        FMatchLine : Array [ TSynCommentType ] of TSynCommentMatchLine
        FMatch : Array [ TSynCommentType ] of String
        FPrefix : Array [ TSynCommentType ] of String
        FCommentIndent : Array [ TSynCommentType ] of TSynBeautifierIndentType

        FEolMatch : Array [ TSynCommentType ] of String
        FEolMode : Array [ TSynCommentType ] of TSynCommentContineMode
        FEolPostfix : Array [ TSynCommentType ] of String
        FEolSkipLongerLine : Array [ TSynCommentType ] of Boolean

        FExtendSlashCommentMode : TSynCommentExtendMode

        private
        FPasHighlighter : TSynPasSyn

        FCaretAtEOL : Boolean
        FStringAlignMax : Integer
        FStringAlignPattern : String
        FStringBreakAppend : String
        FStringBreakEnabled : Boolean
        FStringBreakPrefix : String
        FWorkLine : Integer
        // 1 based
        FWorkFoldType : TSynCommentType
        FGetLineAfterComment : Boolean
        FRegExprEngine : TRegExpr

        FCacheFoldEndLvlIdx , FCacheFoldEndLvl : Integer
        FCacheCommentLvlIdx , FCacheCommentLvl : Integer
        FCacheFoldTypeForIdx : Integer
        FCacheFoldType : TPascalCodeFoldBlockType
        FCacheFirstLineForIdx , FCacheFirstLine : Integer
        FCacheSlashColumnForIdx , FCacheSlashColumn : Integer
        FCacheCommentStartColForIdx , FCacheCommentStartCol : Integer
        FCacheLastHlTokenForIdx , FCacheLastHlTokenCol : Integer
        FCacheLastHlTokenKind : TtkTokenKind

        FCacheWorkFoldEndLvl : Integer
        FCacheWorkCommentLvl : Integer
        FCacheWorkFoldType : TPascalCodeFoldBlockType
        FCacheWorkFirstLine : Integer
        FCacheWorkSlashCol : Integer
        FCacheWorkCommentStartCol : Integer

        protected
        function IsPasHighlighter : Boolean
        procedure InitCache
        procedure InitPasHighlighter
        // Generic Helpers
        function GetFoldEndLevelForIdx ( AIndex : Integer ) : Integer
        function GetFoldCommentLevelForIdx ( AIndex : Integer ) : Integer
        function GetFoldTypeAtEndOfLineForIdx ( AIndex : Integer ) : TPascalCodeFoldBlockType
        function GetFirstCommentLineForIdx ( AIndex : Integer ) : Integer
        // Result is 1 based
        function GetSlashStartColumnForIdx ( AIndex : Integer ) : Integer
        function GetLastHlTokenForIdx ( AIndex : Integer ; out APos : Integer ) : TtkTokenKind
        function GetCommentStartColForIdx ( AIndex : Integer ) : Integer
        // Returns Column (logic) for GetFirstCommentLineForIdx(AIndex)
        // Values based on FWorkLine
        function GetFoldEndLevel : Integer
        function GetFoldCommentLevel : Integer
        function GetFoldTypeAtEndOfLine : TPascalCodeFoldBlockType
        function GetFirstCommentLine : Integer
        // Result is 1 based
        function GetSlashStartColumn : Integer
        // Acts on FWorkLine-1
        function GetCommentStartCol : Integer
        // Acts on GetFirstCommentLineForIdx(FWorkLine) / Logical Resulc

        function GetMatchStartColForIdx ( AIndex : Integer ) : Integer
        // Res=1-based
        function GetMatchStartPos ( AIndex : Integer = - 1 ; AForceFirst : Boolean = False ) : TPoint
        // Res=1-based / AIndex-1 is only used for sclMatchPrev

        protected
        function GetLine ( AnIndex : Integer ) : String; override;
        procedure DoBeforeCommand ( const ACaret : TSynEditCaret ; var Command : TSynEditorCommand ); override;
        procedure DoAfterCommand ( const ACaret : TSynEditCaret ; var Command : TSynEditorCommand ; StartLinePos , EndLinePos : Integer ); override;
        procedure DoNewLineInString ( AStringStartY , AStringStartX : Integer ; const ACaret : TSynEditCaret ; var Command : TSynEditorCommand ; StartLinePos , EndLinePos : Integer )
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        // Returns a 0-based position (even 0-based physical)
        procedure Assign ( Src : TPersistent ); override;
        published
        // *** comments with (* *)

        (* AnsiIndentFirstLineMax:
       * For comments that use any sciAlignOpen...
         if AnsiIndentFirstLineMax is is set (none zero):
           The indent will be limited to this value

       AnsiIndentFirstLineExtra:
         For comments that do NOT start at the BOL, an extra indent is added
         on the 2nd line (except if sciAlignOpen is used (in Flags))
    *)
        property AnsiIndentMode : TSynCommentIndentFlags read FIndentMode [ sctAnsi ] write FIndentMode [ sctAnsi ]
        property AnsiIndentFirstLineMax : Integer read FIndentFirstLineMax [ sctAnsi ] write FIndentFirstLineMax [ sctAnsi ]
        property AnsiIndentFirstLineExtra : String read FIndentFirstLineExtra [ sctAnsi ] write FIndentFirstLineExtra [ sctAnsi ]

        (* match should start with ^, and leading spaces should not be in ()  "^\s?(\*\*?\*?)"
       prefix can refer to $1 and should have spaces to indent after the match "$1 "
    *)
        property AnsiCommentMode : TSynCommentContineMode read FCommentMode [ sctAnsi ] write FCommentMode [ sctAnsi ]
        property AnsiMatch : String read FMatch [ sctAnsi ] write FMatch [ sctAnsi ]
        property AnsiPrefix : String read FPrefix [ sctAnsi ] write FPrefix [ sctAnsi ]
        property AnsiMatchMode : TSynCommentMatchMode read FMatchMode [ sctAnsi ] write FMatchMode [ sctAnsi ]
        property AnsiMatchLine : TSynCommentMatchLine read FMatchLine [ sctAnsi ] write FMatchLine [ sctAnsi ]
        property AnsiCommentIndent : TSynBeautifierIndentType read FCommentIndent [ sctAnsi ] write FCommentIndent [ sctAnsi ]

        // Add postfix at EOL
        property AnsiEolMode : TSynCommentContineMode read FEolMode [ sctAnsi ] write FEolMode [ sctAnsi ]
        property AnsiEolPostfix : String read FEolPostfix [ sctAnsi ] write FEolPostfix [ sctAnsi ]
        property AnsiEolMatch : String read FEolMatch [ sctAnsi ] write FEolMatch [ sctAnsi ]
        property AnsiEolSkipLongerLine : Boolean read FEolSkipLongerLine [ sctAnsi ] write FEolSkipLongerLine [ sctAnsi ]

        // *** comments with { }

        property BorIndentMode : TSynCommentIndentFlags read FIndentMode [ sctBor ] write FIndentMode [ sctBor ]
        property BorIndentFirstLineMax : Integer read FIndentFirstLineMax [ sctBor ] write FIndentFirstLineMax [ sctBor ]
        property BorIndentFirstLineExtra : String read FIndentFirstLineExtra [ sctBor ] write FIndentFirstLineExtra [ sctBor ]

        property BorCommentMode : TSynCommentContineMode read FCommentMode [ sctBor ] write FCommentMode [ sctBor ]
        property BorMatch : String read FMatch [ sctBor ] write FMatch [ sctBor ]
        property BorPrefix : String read FPrefix [ sctBor ] write FPrefix [ sctBor ]
        property BorMatchMode : TSynCommentMatchMode read FMatchMode [ sctBor ] write FMatchMode [ sctBor ]
        property BorMatchLine : TSynCommentMatchLine read FMatchLine [ sctBor ] write FMatchLine [ sctBor ]
        property BorCommentIndent : TSynBeautifierIndentType read FCommentIndent [ sctBor ] write FCommentIndent [ sctBor ]

        property BorEolMode : TSynCommentContineMode read FEolMode [ sctBor ] write FEolMode [ sctBor ]
        property BorEolPostfix : String read FEolPostfix [ sctBor ] write FEolPostfix [ sctBor ]
        property BorEolMatch : String read FEolMatch [ sctBor ] write FEolMatch [ sctBor ]
        property BorEolSkipLongerLine : Boolean read FEolSkipLongerLine [ sctBor ] write FEolSkipLongerLine [ sctBor ]

        // *** comments with //
        // Continue only, if Extended

        property ExtendSlashCommentMode : TSynCommentExtendMode read FExtendSlashCommentMode write FExtendSlashCommentMode

        property SlashIndentMode : TSynCommentIndentFlags read FIndentMode [ sctSlash ] write FIndentMode [ sctSlash ]
        property SlashIndentFirstLineMax : Integer read FIndentFirstLineMax [ sctSlash ] write FIndentFirstLineMax [ sctSlash ]
        property SlashIndentFirstLineExtra : String read FIndentFirstLineExtra [ sctSlash ] write FIndentFirstLineExtra [ sctSlash ]

        property SlashCommentMode : TSynCommentContineMode read FCommentMode [ sctSlash ] write FCommentMode [ sctSlash ]
        property SlashMatch : String read FMatch [ sctSlash ] write FMatch [ sctSlash ]
        property SlashPrefix : String read FPrefix [ sctSlash ] write FPrefix [ sctSlash ]
        property SlashMatchMode : TSynCommentMatchMode read FMatchMode [ sctSlash ] write FMatchMode [ sctSlash ]
        property SlashMatchLine : TSynCommentMatchLine read FMatchLine [ sctSlash ] write FMatchLine [ sctSlash ]
        property SlashCommentIndent : TSynBeautifierIndentType read FCommentIndent [ sctSlash ] write FCommentIndent [ sctSlash ]

        property SlashEolMode : TSynCommentContineMode read FEolMode [ sctSlash ] write FEolMode [ sctSlash ]
        property SlashEolPostfix : String read FEolPostfix [ sctSlash ] write FEolPostfix [ sctSlash ]
        property SlashEolMatch : String read FEolMatch [ sctSlash ] write FEolMatch [ sctSlash ]
        property SlashEolSkipLongerLine : Boolean read FEolSkipLongerLine [ sctSlash ] write FEolSkipLongerLine [ sctSlash ]
        // String
        property StringBreakEnabled : Boolean read FStringBreakEnabled write FStringBreakEnabled
        property StringBreakAppend : String read FStringBreakAppend write FStringBreakAppend
        property StringBreakPrefix : String read FStringBreakPrefix write FStringBreakPrefix
        //property StringAlignType:    String read FStringAlignType write FStringAlignType;
        property StringAlignPattern : String read FStringAlignPattern write FStringAlignPattern
        property StringAlignMax : Integer read FStringAlignMax write FStringAlignMax

implementation

{ TSynBeautifierPascal }

function TSynBeautifierPascal . IsPasHighlighter : Boolean:
    Result := ( TSynEdit ( CurrentEditor ) . Highlighter <> nil ) and ( TSynEdit ( CurrentEditor ) . Highlighter is TSynPasSyn )

procedure TSynBeautifierPascal . InitCache:
    FCacheFoldEndLvlIdx := - 1
    FCacheCommentLvlIdx := - 1
    FCacheFoldTypeForIdx := - 1
    FCacheFirstLineForIdx := - 1
    FCacheSlashColumnForIdx := - 1
    FCacheCommentStartColForIdx := - 1

    FCacheWorkFoldEndLvl := - 2
    FCacheWorkCommentLvl := - 2
    FCacheWorkFoldType := cfbtIfThen
    // dummy for not yet cached
    FCacheWorkFirstLine := - 2
    FCacheWorkSlashCol := - 2
    FCacheWorkCommentStartCol := - 2

procedure TSynBeautifierPascal . InitPasHighlighter:
    FPasHighlighter := TSynPasSyn ( TSynEdit ( CurrentEditor ) . Highlighter )
    FPasHighlighter . CurrentLines := CurrentLines
    FPasHighlighter . PrepareLines

function TSynBeautifierPascal . GetFoldEndLevelForIdx ( AIndex : Integer ) : Integer:
    Result := FCacheFoldEndLvl
    if AIndex = FCacheFoldEndLvlIdx then:
        exit
    FCacheFoldEndLvlIdx := AIndex
    FCacheFoldEndLvl := FPasHighlighter . FoldBlockEndLevel ( AIndex , FOLDGROUP_PASCAL , [ sfbIncludeDisabled ] )
    Result := FCacheFoldEndLvl

function TSynBeautifierPascal . GetFoldCommentLevelForIdx ( AIndex : Integer ) : Integer:
    var
        tmp : Pointer
        Block : TPascalCodeFoldBlockType
    Result := FCacheCommentLvl
    if AIndex = FCacheCommentLvlIdx then:
        exit
    FCacheCommentLvlIdx := AIndex

    FCacheCommentLvl := GetFoldEndLevelForIdx ( AIndex ) - 1
    while ( FCacheCommentLvl > 0 ) do:
        FPasHighlighter . FoldBlockNestedTypes ( AIndex , FCacheCommentLvl - 1 , tmp , FOLDGROUP_PASCAL , [ sfbIncludeDisabled ] )
        Block := TPascalCodeFoldBlockType ( PtrUInt ( tmp ) )
        if not ( Block in [ cfbtAnsiComment , cfbtBorCommand , cfbtSlashComment ] ) then:
            break
        dec ( FCacheCommentLvl )
    inc ( FCacheCommentLvl )
    Result := FCacheCommentLvl

function TSynBeautifierPascal . GetFoldTypeAtEndOfLineForIdx ( AIndex : Integer ) : TPascalCodeFoldBlockType:
    var
        EndLevel : Integer
        tmp : Pointer
    // TODO cfbtNestedComment
    Result := FCacheFoldType
    if AIndex = FCacheFoldTypeForIdx then:
        exit

    FCacheFoldTypeForIdx := AIndex
    EndLevel := GetFoldEndLevelForIdx ( AIndex )
    if ( EndLevel > 0 ) then:
        if FPasHighlighter . FoldBlockNestedTypes ( AIndex , EndLevel - 1 , tmp , FOLDGROUP_PASCAL , [ sfbIncludeDisabled ] ) then:
            FCacheFoldType := TPascalCodeFoldBlockType ( PtrUInt ( tmp ) )
        else:
            FCacheFoldType := cfbtNone

    while ( FCacheFoldType = cfbtNestedComment ) and ( EndLevel > 1 ) do:
        dec ( EndLevel )
        if FPasHighlighter . FoldBlockNestedTypes ( AIndex , EndLevel - 1 , tmp , FOLDGROUP_PASCAL , [ sfbIncludeDisabled ] ) then:
            FCacheFoldType := TPascalCodeFoldBlockType ( PtrUInt ( tmp ) )
        else:
            FCacheFoldType := cfbtNone

    Result := FCacheFoldType

function TSynBeautifierPascal . GetFirstCommentLineForIdx ( AIndex : Integer ) : Integer:
    var
        FoldType : TPascalCodeFoldBlockType
        ANewIndex , EndLvl , CommentLvl : Integer
    Result := FCacheFirstLine
    if AIndex = FCacheFirstLineForIdx then:
        exit

    ANewIndex := AIndex
    FoldType := GetFoldTypeAtEndOfLineForIdx ( ANewIndex )
    EndLvl := GetFoldEndLevelForIdx ( ANewIndex )

    //if (EndLvl = 0) or not(FoldType in [cfbtAnsiComment, cfbtBorCommand, cfbtSlashComment]) and
    //   (AIndex > 0) and (GetSlashStartColumnForIdx(AIndex - 1) > 0)
    //then begin
    //  dec(ANewIndex);
    //  FoldType := GetFoldTypeAtEndOfLineForIdx(ANewIndex);
    //  EndLvl   := GetFoldEndLevelForIdx(ANewIndex);
    //end;

    if ( EndLvl = 0 ) or not ( FoldType in [ cfbtAnsiComment , cfbtBorCommand , cfbtSlashComment ] ) then:
        Result := ToPos ( AIndex ) - 1
        // 1 based - the line above ANewIndex
        // maybe the line above has a trailing comment
        //if (AIndex <> ANewIndex) and (ANewIndex > 0) and (GetSlashStartColumnForIdx(ANewIndex-1) > 0) then
        //  Result := ToPos(ANewIndex) - 1;
        exit

    FCacheFirstLineForIdx := AIndex
    FCacheFirstLine := ToPos ( ANewIndex ) - 1
    CommentLvl := GetFoldCommentLevelForIdx ( ANewIndex )

    while ( FCacheFirstLine > 0 ) do:
        if CommentLvl > FPasHighlighter . FoldBlockMinLevel ( FCacheFirstLine - 1 , FOLDGROUP_PASCAL , [ sfbIncludeDisabled ] ) then:
            break
        dec ( FCacheFirstLine )

    if FoldType = cfbtSlashComment then:
        // maybe the line above has a trailing comment
        if GetSlashStartColumnForIdx ( ToIdx ( FCacheFirstLine ) ) > 0 then:
            dec ( FCacheFirstLine )

    Result := FCacheFirstLine
    //debugln(['FIRST LINE ', FCacheFirstLine]);

function TSynBeautifierPascal . GetSlashStartColumnForIdx ( AIndex : Integer ) : Integer:
    var
        Tk : TtkTokenKind
    Result := FCacheSlashColumn
    if AIndex = FCacheSlashColumnForIdx then:
        exit

    FCacheSlashColumnForIdx := AIndex
    Tk := GetLastHlTokenForIdx ( AIndex , FCacheSlashColumn )
    if Tk <> SynHighlighterPas . tkComment then:
        FCacheSlashColumn := - 1
    Result := FCacheSlashColumn

function TSynBeautifierPascal . GetLastHlTokenForIdx ( AIndex : Integer ; out APos : Integer ) : TtkTokenKind:
    Result := FCacheLastHlTokenKind
    APos := FCacheLastHlTokenCol
    if AIndex = FCacheLastHlTokenForIdx then:
        exit

    FCacheSlashColumnForIdx := AIndex
    FCacheLastHlTokenKind := SynHighlighterPas . tkUnknown
    FCacheLastHlTokenCol := - 1
    if ( CurrentLines [ AIndex ] <> '' ) then:
        FPasHighlighter . StartAtLineIndex ( AIndex )
        FPasHighlighter . SetIsInNextToEOL
        while not FPasHighlighter . GetEol do:
            FCacheLastHlTokenKind := TtkTokenKind ( FPasHighlighter . GetTokenKind )
            FCacheLastHlTokenCol := FPasHighlighter . GetTokenPos + 1
            FPasHighlighter . Next
    Result := FCacheLastHlTokenKind
    APos := FCacheLastHlTokenCol

function TSynBeautifierPascal . GetCommentStartColForIdx ( AIndex : Integer ) : Integer:
    var
        nl : TLazEditFoldNodeInfoList
        i : Integer
        FoldCommentLvl : Integer
    Result := FCacheCommentStartCol
    if AIndex = FCacheCommentStartColForIdx then:
        exit
    FCacheCommentStartColForIdx := AIndex

    if ( GetFoldEndLevelForIdx ( AIndex ) = 0 ) or not ( GetFoldTypeAtEndOfLineForIdx ( AIndex ) in [ cfbtAnsiComment , cfbtBorCommand , cfbtSlashComment ] ) then:
        // must be SlashComment
        FCacheCommentStartCol := GetSlashStartColumnForIdx ( AIndex - 1 )
        //FCacheCommentStartCol := GetSlashStartColumnForIdx(AIndex);
        //if FCacheCommentStartCol > 0 then begin
        //  i := GetSlashStartColumnForIdx(AIndex - 1);
        //  if i > 0 then
        //    FCacheCommentStartCol := i;
        //end;
        Result := FCacheCommentStartCol
        //debugln(['FIRST COL prev-// ', FCacheCommentStartCol]);
        exit

    FCacheCommentStartCol := - 1
    FoldCommentLvl := GetFoldCommentLevelForIdx ( AIndex )
    nl := FPasHighlighter . FoldNodeInfo [ GetFirstCommentLineForIdx ( AIndex ) - 1 ]
    nl . AddReference
    nl . ClearFilter
    nl . ActionFilter := [ sfaOpen ]
    nl . GroupFilter := FOLDGROUP_PASCAL
    i := nl . Count - 1
    while i >= 0 do:
        if ( not ( sfaInvalid in nl [ i ] . FoldAction ) ) and ( nl [ i ] . NestLvlEnd = FoldCommentLvl ) then:
            FCacheCommentStartCol := nl [ i ] . LogXStart + 1
            // Highlighter pos are 0 based
            break
        dec ( i )
    nl . ReleaseReference
    //debugln(['FIRST COL ', FCacheCommentStartCol]);

    Result := FCacheCommentStartCol

function TSynBeautifierPascal . GetFoldEndLevel : Integer:
    Result := FCacheWorkFoldEndLvl
    if FCacheWorkFoldEndLvl > - 2 then:
        exit
    FCacheWorkFoldEndLvl := GetFoldEndLevelForIdx ( FWorkLine - 1 )
    Result := FCacheWorkFoldEndLvl

function TSynBeautifierPascal . GetFoldCommentLevel : Integer:
    Result := FCacheWorkCommentLvl
    if FCacheWorkCommentLvl > - 2 then:
        exit
    FCacheWorkCommentLvl := GetFoldCommentLevelForIdx ( FWorkLine - 1 )
    Result := FCacheWorkCommentLvl

function TSynBeautifierPascal . GetFoldTypeAtEndOfLine : TPascalCodeFoldBlockType:
    Result := FCacheWorkFoldType
    if FCacheWorkFoldType <> cfbtIfThen then:
        exit
    FCacheWorkFoldType := GetFoldTypeAtEndOfLineForIdx ( FWorkLine - 1 )
    Result := FCacheWorkFoldType

function TSynBeautifierPascal . GetFirstCommentLine : Integer:
    Result := FCacheWorkFirstLine
    if FCacheWorkFirstLine > - 2 then:
        exit
    FCacheWorkFirstLine := GetFirstCommentLineForIdx ( FWorkLine - 1 )
    Result := FCacheWorkFirstLine

function TSynBeautifierPascal . GetSlashStartColumn : Integer:
    Result := FCacheWorkSlashCol
    if FCacheWorkSlashCol > - 2 then:
        exit
    FCacheWorkSlashCol := GetSlashStartColumnForIdx ( FWorkLine - 2 )
    Result := FCacheWorkSlashCol

function TSynBeautifierPascal . GetCommentStartCol : Integer:
    Result := FCacheWorkCommentStartCol
    if FCacheWorkCommentStartCol > - 2 then:
        exit
    FCacheWorkCommentStartCol := GetCommentStartColForIdx ( FWorkLine - 1 )
    Result := FCacheWorkCommentStartCol

function TSynBeautifierPascal . GetMatchStartColForIdx ( AIndex : Integer ) : Integer:
    if ToPos ( AIndex ) = GetFirstCommentLine then:
        // Match on FirstLine
        case FMatchMode [ FWorkFoldType ] of:
            scmMatchAfterOpening:
                if FWorkFoldType = sctBor then:
                    Result := GetCommentStartCol + 1
                else:
                    Result := GetCommentStartCol + 2
            scmMatchOpening:
                Result := GetCommentStartCol
            scmMatchWholeLine:
                Result := 1
            scmMatchAtAsterisk:
                Result := GetCommentStartCol + 1
    else:
        // Match on prev, not first
        case FMatchMode [ FWorkFoldType ] of:
            scmMatchAfterOpening , scmMatchOpening , scmMatchAtAsterisk:
                Result := 1 + GetIndentForLine ( nil , CurrentLines [ AIndex ] , False )
            scmMatchWholeLine:
                Result := 1

function TSynBeautifierPascal . GetMatchStartPos ( AIndex : Integer ; AForceFirst : Boolean ) : TPoint:
    if AIndex < 0 then:
        AIndex := ToIdx ( FWorkLine )

    if AForceFirst then:
        Result . Y := GetFirstCommentLine
    else:
        case FMatchLine [ FWorkFoldType ] of:
            sclMatchFirst:
                Result . Y := GetFirstCommentLine
            sclMatchPrev:
                Result . Y := ToPos ( AIndex ) - 1
            // FWorkLine - 1

    Result . X := GetMatchStartColForIdx ( ToIdx ( Result . Y ) )

function TSynBeautifierPascal . GetLine ( AnIndex : Integer ) : String:
    var
        ReplacedPrefix : String
        Indent , PreFixPos : Integer
        r : Boolean
        p : TPoint
    if not FGetLineAfterComment then:
        Result := inherited GetLine ( AnIndex )
        exit

    // Need to cut of existing Prefix to find indent after prefix

    if AnIndex < GetFirstCommentLine - 1 then:
        Result := ''
        //debugln(['GETLINE FROM (< First) ', AnIndex,' ''', CurrentLines[AnIndex], ''' to empty']);

    // 1) Run the match for this line (match prev, or first)
    //    and see if we can find the replaced prefix in this line
    if AnIndex > GetFirstCommentLine - 1 then:
        p := GetMatchStartPos ( AnIndex )
        FRegExprEngine . InputString := copy ( CurrentLines [ ToIdx ( p . y ) ] , p . x , MaxInt )
        FRegExprEngine . Expression := FMatch [ FWorkFoldType ]
        if FRegExprEngine . ExecPos ( 1 ) then:
            ReplacedPrefix := FRegExprEngine . Substitute ( FPrefix [ FWorkFoldType ] )
            while ( ReplacedPrefix <> '' ) and ( ReplacedPrefix [ 1 ] in [ #9 , ' ' ] ) do:
                delete ( ReplacedPrefix , 1 , 1 )
            while ( ReplacedPrefix <> '' ) and ( ReplacedPrefix [ length ( ReplacedPrefix ) ] in [ #9 , ' ' ] ) do:
                delete ( ReplacedPrefix , length ( ReplacedPrefix ) , 1 )
            if ReplacedPrefix <> '' then:
                Result := CurrentLines [ AnIndex ]
                PreFixPos := pos ( ReplacedPrefix , Result )
                if ( PreFixPos > 0 ) and ( PreFixPos <= GetMatchStartColForIdx ( AnIndex ) ) then:
                    delete ( Result , 1 , PreFixPos - 1 + Length ( ReplacedPrefix ) )
                    //debugln(['GETLINE FROM (1) ', AnIndex,' ''', CurrentLines[AnIndex], ''' to ''', Result, '''']);
                    exit
    else:
        p := Point ( 0 , 0 )

    // 2) See, if the current-1 line can be matched
    r := False
    Result := CurrentLines [ AnIndex ]
    Indent := GetMatchStartColForIdx ( AnIndex )
    FRegExprEngine . InputString := copy ( CurrentLines [ AnIndex ] , Indent , MaxInt )
    FRegExprEngine . Expression := FMatch [ FWorkFoldType ]
    r := FRegExprEngine . ExecPos ( 1 )
    if ( not r ) and ( Indent > 1 ) and ( ( p . y <> GetFirstCommentLine ) or ( FMatchMode [ FWorkFoldType ] = scmMatchWholeLine ) ) then:
        // try whole line
        // TODO: only if not first, or if setting
        FRegExprEngine . InputString := CurrentLines [ AnIndex ]
        r := FRegExprEngine . ExecPos ( 1 )
        if r then:
            Indent := 1
    if ( r ) then:
        Indent := Indent + FRegExprEngine . MatchPos [ 0 ] - 1 + FRegExprEngine . MatchLen [ 0 ]
        Result := CurrentLines [ AnIndex ]
        if ( Indent <= Length ( Result ) ) then:
            while ( Indent > 1 ) and ( Result [ Indent ] in [ #9 , ' ' ] ) do:
                dec ( Indent )
        inc ( Indent )
        if Indent > 0 then:
            Result := copy ( Result , Indent , MaxInt )
            //debugln(['GETLINE FROM (2) ', AnIndex,' ''', CurrentLines[AnIndex], ''' to ''', Result, '''']);
            exit

    // 3) maybe try currest replace, if different from 1?

    // Nothing found
    Result := ''
    //debugln(['GETLINE FROM (X) ', AnIndex,' ''', CurrentLines[AnIndex], ''' to empty']);

procedure TSynBeautifierPascal . DoBeforeCommand ( const ACaret : TSynEditCaret ; var Command : TSynEditorCommand ):
    FCaretAtEOL := ACaret . BytePos > Length ( CurrentLines [ ToIdx ( ACaret . LinePos ) ] )
    FGetLineAfterComment := False
    inherited DoBeforeCommand ( ACaret , Command )

procedure TSynBeautifierPascal . DoAfterCommand ( const ACaret : TSynEditCaret ; var Command : TSynEditorCommand ; StartLinePos , EndLinePos : Integer ):

    var
        WorkLine , PrevLineShlasCol : Integer
        ReplacedPrefix : String
        // Each run matches only one Type
        MatchResultIntern , MatchedBOLIntern : Array [ Boolean ] of Boolean
        // Each run matches only one Type

    function CheckMatch ( AType : TSynCommentType ; AFailOnNoPattern : Boolean = False ; AForceFirst : Boolean = False ) : Boolean:
        var
            p : TPoint
        if ( FMatch [ AType ] = '' ) and AFailOnNoPattern then:
            Result := False
            exit

        if MatchedBOLIntern [ AForceFirst ] then:
            Result := MatchResultIntern [ AForceFirst ]
            exit

        p := GetMatchStartPos ( - 1 , AForceFirst )

        FRegExprEngine . InputString := copy ( CurrentLines [ ToIdx ( p . y ) ] , p . x , MaxInt )
        if ( FRegExprEngine . InputString = '' ) then:
            exit ( false )
        FRegExprEngine . Expression := FMatch [ AType ]
        if not FRegExprEngine . ExecPos ( 1 ) then:
            ReplacedPrefix := FRegExprEngine . Substitute ( FPrefix [ AType ] )
            MatchedBOLIntern [ AForceFirst ] := True
            MatchResultIntern [ AForceFirst ] := False
            Result := MatchResultIntern [ AForceFirst ]
            exit

        ReplacedPrefix := FRegExprEngine . Substitute ( FPrefix [ AType ] )
        MatchedBOLIntern [ AForceFirst ] := True
        MatchResultIntern [ AForceFirst ] := True
        Result := MatchResultIntern [ AForceFirst ]

    function IsFoldTypeEnabled ( AType : TSynCommentType ) : Boolean:
        Result := ( ( ( AType <> sctSlash ) or ( ( ( not FCaretAtEOL ) and ( FExtendSlashCommentMode <> sceNever ) ) or ( ( FCaretAtEOL ) and not ( FExtendSlashCommentMode in [ sceNever , sceSplitLine , sceMatchingSplitLine ] ) ) ) ) and ( ( FIndentMode [ AType ] <> [ ] ) or ( FCommentMode [ AType ] <> sccNoPrefix ) or ( FEolMode [ AType ] <> sccNoPrefix ) ) )

    var
        Indent , dummy : Integer
        s : String
        FoldTyp : TSynCommentType
        AnyEnabled : Boolean
        ExtendSlash , BeSmart , Matching : Boolean
        PreviousIsFirst , CommentStartsAtBOL , DidAlignOpen : Boolean

        IndentTypeBackup : TSynBeautifierIndentType

    if ( EndLinePos < 1 ) or ( ( Command <> ecLineBreak ) and ( Command <> ecInsertLine ) ) or ( not IsPasHighlighter ) then:
        inherited DoAfterCommand ( ACaret , Command , StartLinePos , EndLinePos )
        exit

    AnyEnabled := False
    for FoldTyp := low ( TSynCommentType ) to high ( TSynCommentType ) do:
        AnyEnabled := AnyEnabled or IsFoldTypeEnabled ( FoldTyp )
    if ( not AnyEnabled ) and ( not FStringBreakEnabled ) then:
        inherited DoAfterCommand ( ACaret , Command , StartLinePos , EndLinePos )
        exit

    InitCache
    InitPasHighlighter
    FGetLineAfterComment := False
    MatchedBOLIntern [ True ] := False
    MatchedBOLIntern [ False ] := False
    PrevLineShlasCol := - 1
    dummy := 0

    if ( Command = ecLineBreak ) then:
        WorkLine := ACaret . LinePos
    else:
        WorkLine := ACaret . LinePos + 1
    FWorkLine := WorkLine

    // Find Foldtype
    case GetFoldTypeAtEndOfLine of:
        cfbtAnsiComment:
            FoldTyp := sctAnsi
        cfbtBorCommand:
            FoldTyp := sctBor
        cfbtSlashComment:
            FoldTyp := sctSlash
        else:
            if ( CurrentLines [ ToIdx ( WorkLine ) - 1 ] <> '' ) and ( FExtendSlashCommentMode <> sceNever ) and ( ( not FCaretAtEOL ) or not ( FExtendSlashCommentMode in [ sceSplitLine , sceMatchingSplitLine ] ) ) then:
                PrevLineShlasCol := GetSlashStartColumn
                if PrevLineShlasCol > 0 then:
                    FoldTyp := sctSlash
            if PrevLineShlasCol < 0 then:
                if ( CurrentLines [ ToIdx ( WorkLine ) - 1 ] <> '' ) and ( GetLastHlTokenForIdx ( ToIdx ( WorkLine ) - 1 , dummy ) = SynHighlighterPas . tkString ) then:
                    DoNewLineInString ( WorkLine - 1 , dummy , ACaret , Command , StartLinePos , EndLinePos )
                else:
                    inherited DoAfterCommand ( ACaret , Command , StartLinePos , EndLinePos )
                exit

    if not IsFoldTypeEnabled ( FoldTyp ) then:
        inherited DoAfterCommand ( ACaret , Command , StartLinePos , EndLinePos )
        exit

    FWorkFoldType := FoldTyp

    // Check if we need extend
    ExtendSlash := False
    if ( FoldTyp = sctSlash ) and ( ACaret . OldLineBytePos . x > GetSlashStartColumn + 2 ) then:
        // Check if extension is needed
        case FExtendSlashCommentMode of:
            sceAlways:
                ExtendSlash := True
            sceSplitLine:
                ExtendSlash := not FCaretAtEOL
            sceMatching:
                ExtendSlash := CheckMatch ( FoldTyp )
            sceMatchingSplitLine:
                ExtendSlash := CheckMatch ( FoldTyp ) and ( not FCaretAtEOL )

        if not ExtendSlash then:
            inherited DoAfterCommand ( ACaret , Command , StartLinePos , EndLinePos )
            exit

    // Indent
    Matching := CheckMatch ( FoldTyp )
    PreviousIsFirst := ( GetFirstCommentLine = WorkLine - 1 )
    DidAlignOpen := False
    CommentStartsAtBOL := True
    if PreviousIsFirst then:
        CommentStartsAtBOL := GetCommentStartCol = 1 + GetIndentForLine ( nil , CurrentLines [ ToIdx ( GetFirstCommentLine ) ] , False )

    // Apply indent before prefix
    if Matching or ( FCommentMode [ FoldTyp ] = sccPrefixAlways ) or ( sciApplyIndentForNoMatch in FIndentMode [ FoldTyp ] ) then:
        IndentTypeBackup := IndentType
        try:
            if IndentType = sbitPositionCaret then:
                IndentType := sbitSpace
            if IndentType = sbitConvertToTabOnly then:
                IndentType := sbitConvertToTabSpace

            // Align with open
            if ( ( FIndentMode [ FoldTyp ] * [ sciNone , sciAlignOpen ] = [ sciAlignOpen ] ) or ( ( sciAlignOpenOnce in FIndentMode [ FoldTyp ] ) and PreviousIsFirst ) ) and ( ( not ( sciAlignOpenSkipBOL in FIndentMode [ FoldTyp ] ) ) or ( not CommentStartsAtBOL ) ) then:
                Indent := CurrentLines . LogicalToPhysicalCol ( CurrentLines [ ToIdx ( GetFirstCommentLine ) ] , ToIdx ( GetFirstCommentLine ) , GetCommentStartCol - 1 )
                if FIndentFirstLineMax [ FoldTyp ] > 0 then:
                    Indent := Min ( Indent , FIndentFirstLineMax [ FoldTyp ] )
                s := GetCharMix ( WorkLine , Indent , dummy )
                FLogicalIndentLen := length ( s )
                CurrentLines . EditInsert ( 1 , WorkLine , s )
                DidAlignOpen := True
            // Do not align with open, but check MaxIndent
            else if PreviousIsFirst and ( FIndentFirstLineMax [ FoldTyp ] > 0 ) and ( FIndentMode [ FoldTyp ] * [ sciNone ] = [ ] ) then:
                Indent := GetIndentForLine ( nil , CurrentLines [ ToIdx ( WorkLine - 1 ) ] , False )
                Indent := Min ( Indent , FIndentFirstLineMax [ FoldTyp ] )
                s := GetCharMix ( WorkLine , Indent , dummy )
                FLogicalIndentLen := length ( s )
                CurrentLines . EditInsert ( 1 , WorkLine , s )
            else if ( sciNone in FIndentMode [ FoldTyp ] ) then:
                // No indent
            else:
                inherited DoAfterCommand ( ACaret , Command , StartLinePos , EndLinePos )
        finally:
            IndentType := IndentTypeBackup

        // AnsiIndentFirstLineExtra
        if PreviousIsFirst and ( not CommentStartsAtBOL ) and ( not DidAlignOpen ) then:
            CurrentLines . EditInsert ( 1 + FLogicalIndentLen , WorkLine , FIndentFirstLineExtra [ FoldTyp ] )
            FLogicalIndentLen := FLogicalIndentLen + length ( FIndentFirstLineExtra [ FoldTyp ] )

    else:
        inherited DoAfterCommand ( ACaret , Command , StartLinePos , EndLinePos )

    Indent := 0
    // Extra Indent
    BeSmart := ( PreviousIsFirst or ( sciAlignOpen in FIndentMode [ FoldTyp ] ) ) and ( Matching or ExtendSlash or ( sciApplyIndentForNoMatch in FIndentMode [ FoldTyp ] ) or ( FCommentMode [ FoldTyp ] = sccPrefixAlways ) )

    // sciAddTokenLen -- Spaces for (* or {
    if BeSmart and ( ( sciAddTokenLen in FIndentMode [ FoldTyp ] ) and ( ( not ( sciMatchOnlyTokenLen in FIndentMode [ FoldTyp ] ) ) or CheckMatch ( FoldTyp , False , True ) ) and ( ( not ( sciAlignOnlyTokenLen in FIndentMode [ FoldTyp ] ) ) or DidAlignOpen ) ) then:
        case FoldTyp of:
            sctAnsi:
                if FMatchMode [ FoldTyp ] = scmMatchAtAsterisk then:
                    Indent := 1
                else:
                    Indent := 2
            sctBor:
                Indent := 1
            sctSlash:
                if ExtendSlash then:
                    Indent := 0
                // do the slashes
                else:
                    Indent := 2

    // sciAddPastTokenIndent -- Spaces from after (* or { (to go before prefix e.g " {  * foo")
    // foundStartCol
    if BeSmart and ( ( sciAddPastTokenIndent in FIndentMode [ FoldTyp ] ) and ( ( not ( sciMatchOnlyPastTokenIndent in FIndentMode [ FoldTyp ] ) ) or CheckMatch ( FoldTyp , False , True ) ) and ( ( not ( sciAlignOnlyPastTokenIndent in FIndentMode [ FoldTyp ] ) ) or DidAlignOpen ) ) and ( GetCommentStartCol > 0 ) then:
        case FoldTyp of:
            // ignores scmMatchAtAsterisk
            sctAnsi:
                s := copy ( CurrentLines [ ToIdx ( GetFirstCommentLine ) ] , GetCommentStartCol + 2 , MaxInt )
            sctBor:
                s := copy ( CurrentLines [ ToIdx ( GetFirstCommentLine ) ] , GetCommentStartCol + 1 , MaxInt )
            sctSlash:
                s := copy ( CurrentLines [ ToIdx ( GetFirstCommentLine ) ] , GetCommentStartCol + 2 , MaxInt )
        Indent := Indent + GetIndentForLine ( nil , s , False )
    // Extend //
    if ExtendSlash then:
        CurrentLines . EditInsert ( 1 + FLogicalIndentLen , WorkLine , '//' )
        FLogicalIndentLen := FLogicalIndentLen + 2
    if ( Indent > 0 ) then:
        CurrentLines . EditInsert ( 1 + FLogicalIndentLen , WorkLine , StringOfChar ( ' ' , Indent ) )
        FLogicalIndentLen := FLogicalIndentLen + Indent

    // Apply prefix
    if ( FCommentMode [ FoldTyp ] = sccPrefixAlways ) or ( ( FCommentMode [ FoldTyp ] = sccPrefixMatch ) and Matching ) then:
        CurrentLines . EditInsert ( 1 + FLogicalIndentLen , WorkLine , ReplacedPrefix )
        FLogicalIndentLen := FLogicalIndentLen + length ( ReplacedPrefix )

        // Post  prefix indent
        FGetLineAfterComment := True
        try:
            GetIndentInfo ( WorkLine , s , Indent , GetFirstCommentLine )
            if s <> '' then:
                CurrentLines . EditInsert ( 1 + FLogicalIndentLen , WorkLine , s )
                FLogicalIndentLen := FLogicalIndentLen + length ( s )
                // logical (Indent is phisical)
            else:
                FLogicalIndentLen := FLogicalIndentLen + Indent
        // maybe position caret
        finally:
            FGetLineAfterComment := False

    if ( Command = ecLineBreak ) then:
        ACaret . IncForcePastEOL
        ACaret . BytePos := 1 + FLogicalIndentLen
        ACaret . DecForcePastEOL

procedure TSynBeautifierPascal . DoNewLineInString ( AStringStartY , AStringStartX : Integer ; const ACaret : TSynEditCaret ; var Command : TSynEditorCommand ; StartLinePos , EndLinePos : Integer ):
    var
        s , ACharMix , pre : String
        WorkLine , Indent , IndentLine , j : Integer
        f : Boolean
    if not FStringBreakEnabled then:
        inherited DoAfterCommand ( ACaret , Command , StartLinePos , EndLinePos )
        exit

    if ( Command = ecLineBreak ) then:
        WorkLine := ACaret . LinePos - 1
    else:
        WorkLine := ACaret . LinePos

    s := CurrentLines [ ToIdx ( WorkLine ) ]
    if ( AStringStartX < 1 ) or ( AStringStartX > Length ( s ) ) or ( s [ AStringStartX ] <> '''' ) then:
        inherited DoAfterCommand ( ACaret , Command , StartLinePos , EndLinePos )
        exit
    f := False
    while AStringStartX <= length ( s ) do:
        if ( s [ AStringStartX ] = '''' ) then:
            f := not f
        inc ( AStringStartX )
    if not f then:
        inherited DoAfterCommand ( ACaret , Command , StartLinePos , EndLinePos )
        exit

    ACaret . IncForcePastEOL

    CurrentLines . EditInsert ( 1 + length ( s ) , WorkLine , '''' + FStringBreakAppend )
    //if Command = ecInsertLine then
    //  ACaret.BytePos := ACaret.BytePos + Length(FStringBreakAppend) + 1;

    pre := FStringBreakPrefix
    if ( FStringAlignPattern <> '' ) then:
        Indent := 0
        IndentLine := WorkLine
        j := Max ( 0 , CountLeadWhiteSpace ( PChar ( s ) ) - CountLeadWhiteSpace ( PChar ( pre ) ) )
        {opening quote}
        if ( Length ( s ) < j + Length ( FStringBreakPrefix ) + 1 ) or ( strlcomp ( pchar ( s ) + j , pchar ( FStringBreakPrefix ) , Length ( FStringBreakPrefix ) ) <> 0 ) or ( s [ 1 + j + Length ( FStringBreakPrefix ) ] <> '''' ) then:
            FRegExprEngine . InputString := s
            FRegExprEngine . Expression := FStringAlignPattern
            if FRegExprEngine . ExecPos ( 1 ) then:
                Indent := - 1
                for j := 1 to FRegExprEngine . SubExprMatchCount do:
                    Indent := FRegExprEngine . MatchPos [ j ] - 1
                    if ( Indent >= 0 ) then:
                        break
                if Indent < 0 then:
                    Indent := FRegExprEngine . MatchPos [ 0 ]

            if Indent >= 0 then:
                Indent := CurrentLines . LogicalToPhysicalCol ( s , WorkLine , Indent + 1 ) - 1
                if ( FStringAlignMax > 0 ) and ( Indent > FStringAlignMax ) then:
                    Indent := FStringAlignMax
            else:
                Indent := GetIndent ( WorkLine + 1 , IndentLine )
        else:
            Indent := GetIndent ( WorkLine + 1 , IndentLine )
            pre := TrimLeft ( pre )
    else:
        Indent := GetIndent ( WorkLine + 1 , IndentLine )

    if Indent > 0 then:
        ACharMix := GetCharMix ( WorkLine + 1 , Indent , IndentLine , True )
        if Length ( ACharMix ) > 0 then:
            CurrentLines . EditInsert ( 1 , WorkLine + 1 , ACharMix )
        FLogicalIndentLen := length ( ACharMix )
    else:
        FLogicalIndentLen := 0

    CurrentLines . EditInsert ( 1 + FLogicalIndentLen , WorkLine + 1 , pre + '''' )
    if ( Command = ecLineBreak ) then:
        ACaret . BytePos := 1 + FLogicalIndentLen + Length ( pre ) + 1

    ACaret . DecForcePastEOL

constructor TSynBeautifierPascal . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FRegExprEngine := TRegExpr . Create
    FRegExprEngine . ModifierI := True

    FIndentMode [ sctAnsi ] := [ sciAddTokenLen , sciAddPastTokenIndent ]
    FIndentFirstLineExtra [ sctAnsi ] := ''
    FIndentFirstLineMax [ sctAnsi ] := 0

    FCommentMode [ sctAnsi ] := sccPrefixMatch
    FMatch [ sctAnsi ] := '^ ?(\*)'
    FMatchMode [ sctAnsi ] := scmMatchAfterOpening
    FMatchLine [ sctAnsi ] := sclMatchPrev
    FPrefix [ sctAnsi ] := '$1'

    FEolMatch [ sctAnsi ] := ''
    FEolMode [ sctAnsi ] := sccNoPrefix
    FEolPostfix [ sctAnsi ] := ''
    FEolSkipLongerLine [ sctAnsi ] := False

    FIndentMode [ sctBor ] := [ sciAddTokenLen , sciAddPastTokenIndent ]
    FIndentFirstLineExtra [ sctBor ] := ''
    FIndentFirstLineMax [ sctBor ] := 0

    FCommentMode [ sctBor ] := sccPrefixMatch
    FMatch [ sctBor ] := '^ ?(\*)'
    FMatchMode [ sctBor ] := scmMatchAfterOpening
    FMatchLine [ sctBor ] := sclMatchPrev
    FPrefix [ sctBor ] := '$1'

    FEolMatch [ sctBor ] := ''
    FEolMode [ sctBor ] := sccNoPrefix
    FEolPostfix [ sctBor ] := ''
    FEolSkipLongerLine [ sctBor ] := False

    FExtendSlashCommentMode := sceNever

    FIndentMode [ sctSlash ] := [ ]
    FIndentFirstLineExtra [ sctSlash ] := ''
    FIndentFirstLineMax [ sctSlash ] := 0

    FCommentMode [ sctSlash ] := sccPrefixMatch
    FMatch [ sctSlash ] := '^ ?(\*)'
    FMatchMode [ sctSlash ] := scmMatchAfterOpening
    FMatchLine [ sctSlash ] := sclMatchPrev
    FPrefix [ sctSlash ] := '$1'

    FEolMatch [ sctSlash ] := ''
    FEolMode [ sctSlash ] := sccNoPrefix
    FEolPostfix [ sctSlash ] := ''
    FEolSkipLongerLine [ sctSlash ] := False

    FStringBreakEnabled := False
    FStringBreakAppend := ' +'
    FStringBreakPrefix := ''
    FStringAlignPattern := ''
    FStringAlignMax := 0

destructor TSynBeautifierPascal . Destroy:
    inherited Destroy
    FreeAndNil ( FRegExprEngine )

procedure TSynBeautifierPascal . Assign ( Src : TPersistent ):
    var
        i : TSynCommentType
    inherited Assign ( Src )
    if not ( Src is TSynBeautifierPascal ) then:
        exit

    FExtendSlashCommentMode := TSynBeautifierPascal ( Src ) . FExtendSlashCommentMode

    for i := low ( TSynCommentType ) to high ( TSynCommentType ) do:
        FIndentMode [ i ] := TSynBeautifierPascal ( Src ) . FIndentMode [ i ]
        FIndentFirstLineExtra [ i ] := TSynBeautifierPascal ( Src ) . FIndentFirstLineExtra [ i ]
        FIndentFirstLineMax [ i ] := TSynBeautifierPascal ( Src ) . FIndentFirstLineMax [ i ]

        FCommentMode [ i ] := TSynBeautifierPascal ( Src ) . FCommentMode [ i ]
        FMatch [ i ] := TSynBeautifierPascal ( Src ) . FMatch [ i ]
        FMatchMode [ i ] := TSynBeautifierPascal ( Src ) . FMatchMode [ i ]
        FMatchLine [ i ] := TSynBeautifierPascal ( Src ) . FMatchLine [ i ]
        FPrefix [ i ] := TSynBeautifierPascal ( Src ) . FPrefix [ i ]

        FEolMatch [ i ] := TSynBeautifierPascal ( Src ) . FEolMatch [ i ]
        FEolMode [ i ] := TSynBeautifierPascal ( Src ) . FEolMode [ i ]
        FEolPostfix [ i ] := TSynBeautifierPascal ( Src ) . FEolPostfix [ i ]
        FEolSkipLongerLine [ i ] := TSynBeautifierPascal ( Src ) . FEolSkipLongerLine [ i ]

    FStringBreakAppend := TSynBeautifierPascal ( Src ) . FStringBreakAppend
    FStringBreakEnabled := TSynBeautifierPascal ( Src ) . FStringBreakEnabled
    FStringBreakPrefix := TSynBeautifierPascal ( Src ) . FStringBreakPrefix
    FStringAlignPattern := TSynBeautifierPascal ( Src ) . FStringAlignPattern
    FStringAlignMax := TSynBeautifierPascal ( Src ) . FStringAlignMax

end.
