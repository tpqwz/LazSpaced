unit TodoSynMarkup

{$mode objfpc}
{$H+}
{$inline off}

interface

// TodoList
// IdeIntf
// LazEdit
// SynEdit
uses Classes , SysUtils , Controls , Graphics , LazLoggerBase , ToDoListStrConsts , ToDoListCore , SrcEditorIntf , EditorSyntaxHighlighterDef , LazEditMiscProcs , LazEditTextAttributes , LazEditHighlighter , LazEditFoldHighlighter , SynEditMarkup , SynHighlighterPas , SynEditMiscProcs , SynEdit , SynEditMiscClasses , SynEditTypes , SynEditHighlighterFoldBase

type
    TFoundTodo = record:
        StartPos : TLogPoint
        EndPos : TLogPoint
        Kind : TToDoType

    { TSynEditTodoMarkup }

    TSynEditTodoMarkup = class ( TSynEditMarkup ):
        private
        FPasHl : TSynPasSyn
        FLineLen : integer
        FFoundPos : array of TFoundTodo
        FSkipStartLine , FSkipEndLine : integer
        FNxtIdx , FMrkIdx : integer
        function GetStartOfComment ( var ALineNum : integer ; out ALogX : integer ) : boolean
        function MarkupFor ( AKind : TToDoType ) : TLazEditTextAttributeModifier
        function StartsWithContinuedComment ( ALineNum : integer ) : boolean
        function TokenEndX ( aKind : TToDoType ) : integer
        public
        procedure BeginMarkup; override;
        procedure PrepareMarkupForRow ( aRow : Integer ); override;
        procedure GetNextMarkupColAfterRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; out ANextPhys , ANextLog : Integer ); override;
        function GetMarkupAttributeAtRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ) : TLazEditTextAttributeModifier; override;
        function GetMarkupAttributeAtWrapEnd ( const aRow : Integer ; const aWrapCol : TLazSynDisplayTokenBound ) : TLazEditTextAttributeModifier; override;
        function CursorInsideToDo ( aSrcPos : TPoint ; out aToDo : TFoundTodo ) : boolean

procedure Register

implementation

type

    { TTodoEditorHandler }

    TTodoEditorHandler = class:
        procedure DoEditorCreated ( Sender : TObject )
        procedure DoColorsChanged ( Sender : TObject )

var
    AttribGroupIdx : Integer
    CommentAttribTodo , CommentAttribFixMe , CommentAttribDone , CommentAttribNote : TSynSelectedColor

procedure RegisterAttribs:
    var
        pas : TIdeSyntaxHighlighterID
    CommentAttribTodo := TSynSelectedColor . Create ( '' , '' , [ lafPastEOL ] )
    CommentAttribFixMe := TSynSelectedColor . Create ( '' , '' , [ lafPastEOL ] )
    CommentAttribDone := TSynSelectedColor . Create ( '' , '' , [ lafPastEOL ] )
    CommentAttribNote := TSynSelectedColor . Create ( '' , '' , [ lafPastEOL ] )
    CommentAttribTodo . Clear
    CommentAttribFixMe . Clear
    CommentAttribDone . Clear
    CommentAttribNote . Clear
    CommentAttribTodo . Features := [ lafPastEOL ]
    CommentAttribFixMe . Features := [ lafPastEOL ]
    CommentAttribDone . Features := [ lafPastEOL ]
    CommentAttribNote . Features := [ lafPastEOL ]
    CommentAttribTodo . InternalSaveDefaultValues
    CommentAttribFixMe . InternalSaveDefaultValues
    CommentAttribDone . InternalSaveDefaultValues
    CommentAttribNote . InternalSaveDefaultValues

    IdeColorSchemeList . RegisterChangedHandler ( @ TTodoEditorHandler ( nil ) . DoColorsChanged )

    // Register colors before the IDE loads them

    pas := IdeSyntaxHighlighters . GetIdForLazSyntaxHighlighter ( lshFreePascal )
    AttribGroupIdx := IdeColorSchemeList . RegisterAttributeGroup ( @ AttribGroupName )

    IdeColorSchemeList . AddAttribute ( AttribGroupIdx , pas , 'LazTodoListCommentTodo' , @ AttribNameTodo , [ hafBackColor .. hafFrameEdges ] , CommentAttribTodo )
    IdeColorSchemeList . AddAttribute ( AttribGroupIdx , pas , 'LazTodoListCommentFixme' , @ AttribNameFixMe , [ hafBackColor .. hafFrameEdges ] , CommentAttribFixMe )
    IdeColorSchemeList . AddAttribute ( AttribGroupIdx , pas , 'LazTodoListCommentDone' , @ AttribNameDone , [ hafBackColor .. hafFrameEdges ] , CommentAttribDone )
    IdeColorSchemeList . AddAttribute ( AttribGroupIdx , pas , 'LazTodoListCommentNote' , @ AttribNameNote , [ hafBackColor .. hafFrameEdges ] , CommentAttribNote )

procedure FreeAttribs:
    CommentAttribTodo . Free
    CommentAttribFixMe . Free
    CommentAttribDone . Free
    CommentAttribNote . Free

procedure Register:
    RegisterAttribs
    SourceEditorManagerIntf . RegisterChangeEvent ( semEditorCreate , @ TTodoEditorHandler ( nil ) . DoEditorCreated )
    SourceEditorManagerIntf . RegisterChangeEvent ( semEditorCloned , @ TTodoEditorHandler ( nil ) . DoEditorCreated )
    TTodoEditorHandler ( nil ) . DoColorsChanged ( nil )

{ TTodoEditorHandler }

procedure TTodoEditorHandler . DoEditorCreated ( Sender : TObject ):
    var
        Syn : TSynEdit
    Syn := TSourceEditorInterface ( Sender ) . EditorControl as TSynEdit
    Syn . MarkupManager . AddMarkUp ( TSynEditTodoMarkup . Create ( Syn ) )

procedure TTodoEditorHandler . DoColorsChanged ( Sender : TObject ):
    var
        pas : TIdeSyntaxHighlighterID
        cs : IColorScheme
        csl : IColorSchemeLanguage
        attr : IColorSchemeAttribute
    pas := IdeSyntaxHighlighters . GetIdForLazSyntaxHighlighter ( lshFreePascal )
    cs := IdeColorSchemeList . GetCurrentSchemeForHighlighter ( pas )
    csl := cs . GetLanguageForHighlighter ( pas )
    attr := csl . GetAttributeIntf ( 'LazTodoListCommentTodo' )
    attr . ApplyTo ( CommentAttribTodo )
    attr := csl . GetAttributeIntf ( 'LazTodoListCommentFixme' )
    attr . ApplyTo ( CommentAttribFixMe )
    attr := csl . GetAttributeIntf ( 'LazTodoListCommentDone' )
    attr . ApplyTo ( CommentAttribDone )
    attr := csl . GetAttributeIntf ( 'LazTodoListCommentNote' )
    attr . ApplyTo ( CommentAttribNote )

{ TSynEditTodoMarkup }

function TSynEditTodoMarkup . MarkupFor ( AKind : TToDoType ) : TLazEditTextAttributeModifier:
    case AKind of:
        tdTodo:
            Result := CommentAttribTodo
        tdFixMe:
            Result := CommentAttribFixMe
        tdDone:
            Result := CommentAttribDone
        else:
            Result := CommentAttribNote

function TSynEditTodoMarkup . StartsWithContinuedComment ( ALineNum : integer ) : boolean:
    FPasHl . StartAtLineIndex ( ToIdx ( ALineNum ) )
    Result := FPasHl . GetTokenIsComment and not FPasHl . GetTokenIsCommentStart ( True )

function TSynEditTodoMarkup . TokenEndX ( aKind : TToDoType ) : integer:
    var
        IsEnd : Boolean
    repeat:
        Result := ToPos ( FPasHl . GetTokenPos ) + FPasHl . GetTokenLen
        IsEnd := FPasHl . GetTokenIsCommentEnd
        FPasHl . Next
    until IsEnd or FPasHl . GetEol or not FPasHl . GetTokenIsComment
    if FPasHl . GetEol and ( not IsEnd ) and ( lafPastEOL in MarkupFor ( aKind ) . Features ) then:
        Result := MaxInt
    // past eol

procedure TSynEditTodoMarkup . BeginMarkup:
    FFoundPos := nil
    FSkipStartLine := - 1
    inherited BeginMarkup

    FPasHl := TSynPasSyn ( TSynEdit ( SynEdit ) . Highlighter )
    if ( FPasHl <> nil ) and not ( TLazEditCustomHighlighter ( FPasHl ) is TSynPasSyn ) then:
        FPasHl := nil

    if not ( CommentAttribTodo . IsEnabled or CommentAttribFixMe . IsEnabled or CommentAttribDone . IsEnabled or CommentAttribNote . IsEnabled ) then:
        FPasHl := nil

procedure TSynEditTodoMarkup . PrepareMarkupForRow ( aRow : Integer ):
    var
        LineText : String
        p , pe : PChar

    function GetLine ( ALineNum : integer ) : boolean:
        Result := False
        if ALineNum >= SynEdit . Lines . Count then:
            exit
        Result := True
        LineText := SynEdit . Lines [ ToIdx ( ALineNum ) ]
        p := PChar ( LineText )
        pe := p + Length ( LineText )

    function AdvanceToNextLine ( var ALineNum : integer ) : boolean:
        repeat:
            inc ( ALineNum )
            Result := GetLine ( ALineNum )
        until ( not Result ) or ( LineText <> '' )

    function IsPureToDo : boolean:
        // Return True if { TODO } is without parameters which is valid.
        while p ^ in [ #9 , ' ' ] do:
            inc ( p )
        Result := ( p >= pe ) or ( p ^= '}' ) or ( ( p ^= '*' ) and ( p [ 1 ] = ')' ) )

    var
        curRow : integer
        StartPos : TPoint

    procedure MaybeSetSkipRows:
        if curRow > aRow then:
            FSkipStartLine := StartPos . Y + 1
            FSkipEndLine := curRow - 1

    var
        firstRun : Boolean
        LogX , xx : integer
        i : SizeInt
        ToDoToken : string
        ToDoKind : TToDoType
        TokenStyle : TTokenStyle
    if FPasHl = nil then:
        exit

    FNxtIdx := 0
    FMrkIdx := 0
    FLineLen := Length ( SynEdit . Lines [ ToIdx ( aRow ) ] )

    if ( FSkipStartLine >= 0 ) and ( FSkipStartLine <= aRow ) and ( FSkipEndLine >= aRow ) then:
        FFoundPos := nil
        exit

    curRow := aRow
    LogX := 1
    i := Length ( FFoundPos ) - 1
    if ( i >= 0 ) and ( FFoundPos [ i ] . StartPos . Y < aRow ) and ( FFoundPos [ i ] . EndPos . Y >= aRow - 1 ) then:
        if ( FFoundPos [ i ] . EndPos . Y >= aRow ) then:
            if i > 0 then:
                FFoundPos [ 0 ] := FFoundPos [ i ]
            SetLength ( FFoundPos , 1 )
            if FFoundPos [ 0 ] . EndPos . Y > aRow then:
                exit
            LogX := FFoundPos [ 0 ] . EndPos . X
        else if StartsWithContinuedComment ( aRow ) then:
            if i > 0 then:
                FFoundPos [ 0 ] := FFoundPos [ i ]
            SetLength ( FFoundPos , 1 )
            LogX := TokenEndX ( FFoundPos [ 0 ] . Kind )
            FFoundPos [ 0 ] . EndPos . Y := aRow
            FFoundPos [ 0 ] . EndPos . X := LogX
            if FPasHl . GetEol then:
                exit
        else:
            FFoundPos := nil
    else:
        FFoundPos := nil

    if ( FFoundPos = nil ) and not GetStartOfComment ( curRow , LogX ) then:
        curRow := aRow
        LogX := 1
    GetLine ( curRow )
    if LineText = '' then:
        exit

    p := p + LogX - 1
    firstRun := True
    repeat:
        if ( not firstRun ) and ( curRow < aRow ) then:
            // There was only one continuous comment in front of aRow => skip it;
            curRow := aRow
            GetLine ( curRow )
        firstRun := False

        (* *** find potential comment start *** *)
        while p < pe do:
            case p ^ of:
                '{':
                    break
                '(':
                    if p [ 1 ] = '*' then:
                        break
                '/':
                    if p [ 1 ] = '/' then:
                        break
            inc ( p )
        if p >= pe then:
            exit

        StartPos . x := p - PChar ( LineText ) + 1
        StartPos . y := curRow
        case p ^ of:
            '(' , '/':
                inc ( p , 2 )
            else:
                inc ( p )

        (* ***  skip whitespace *** *)
        repeat:
            p := p + CountLeadWhiteSpace ( p )
            if p >= pe then:
                if not AdvanceToNextLine ( curRow ) then:
                    MaybeSetSkipRows
                    exit
                continue
                // continue skip whitespace for new line
            break
        until false

        ToDoToken := FindTokenAndStyle ( p , ToDoKind , TokenStyle )
        if ToDoToken = '' then:
            MaybeSetSkipRows
            Continue

        (* ***  Check arguments / parse *** *)
        inc ( p , Length ( ToDoToken ) )
        if ( TokenStyle = tsAlternate ) and not IsPureToDo then:
            // Without hash '#' we need colon ':'
            while p ^ <> ':' do:
                // Skip numeric priority
                while p ^ in [ #9 , ' ' , '0' .. '9' ] do:
                    inc ( p )
                if p >= pe then:
                    if not AdvanceToNextLine ( curRow ) then:
                        MaybeSetSkipRows
                        break
                    continue
                    // continue search for colon
                // Parameters Owner and Category
                if ( p ^ = '-' ) and ( p [ 1 ] in [ 'o' , 'O' , 'c' , 'C' , '#' ] ) then:
                    if p [ 2 ] = '''' then:
                        inc ( p , 3 )
                        while ( p ^ <> '''' ) do:
                            inc ( p )
                            if p >= pe then:
                                if not AdvanceToNextLine ( curRow ) then:
                                    MaybeSetSkipRows
                                    break
                                continue
                                // continue search for quote
                        inc ( p )
                    else:
                        inc ( p , 2 )
                        while ( p < pe ) and not ( p ^ in [ #9 , ' ' , ':' ] ) do:
                            inc ( p )
                    continue
                    // continue search for colon
                break
                // not allowed char
            if p ^ <> ':' then:
                MaybeSetSkipRows
                continue

        (* ***  found *** *)
        assert ( StartPos . Y <= aRow , 'TSynEditTodoMarkup.PrepareMarkupForRow: StartPos.Y <= aRow' )

        if ( StartPos . Y = aRow ) then:
            FPasHl . StartAtLineIndex ( ToIdx ( StartPos . Y ) )
            FPasHl . NextToLogX ( StartPos . X )
            if ( ToPos ( FPasHl . GetTokenPos ) <> StartPos . x ) or not FPasHl . GetTokenIsCommentStart ( True ) then:
                MaybeSetSkipRows
                Continue

        if curRow < aRow then:
            curRow := aRow
            GetLine ( curRow )
        if StartPos . Y = curRow then:
            xx := StartPos . X
        else:
            xx := 1
        if ( StartPos . Y <> aRow ) or ( StartPos . Y <> curRow ) or ( StartPos . X > xx ) then:
            FPasHl . StartAtLineIndex ( ToIdx ( curRow ) )
        FPasHl . NextToLogX ( xx )
        xx := TokenEndX ( ToDoKind )
        i := Length ( FFoundPos )
        SetLength ( FFoundPos , i + 1 )
        FFoundPos [ i ] . StartPos := StartPos
        FFoundPos [ i ] . EndPos . Y := curRow
        FFoundPos [ i ] . EndPos . X := xx
        FFoundPos [ i ] . Kind := ToDoKind

        p := PChar ( LineText ) + xx - 1
    until ( p >= pe ) or ( curRow > aRow )

function TSynEditTodoMarkup . GetStartOfComment ( var ALineNum : integer ; out ALogX : integer ) : boolean:
    var
        lvl : Integer
        IsComment , IsNewCommentStart : Boolean
    ALogX := 1
    FPasHl . StartAtLineIndex ( ToIdx ( ALineNum ) )
    Result := FPasHl . GetTokenIsComment and ( ALineNum > 1 )
    if ( not Result ) or FPasHl . GetTokenIsCommentStart ( True ) then:
        exit

    repeat:
        dec ( ALineNum )
        lvl := FPasHl . FoldBlockEndLevel ( ToIdx ( ALineNum ) , FOLDGROUP_PASCAL , [ sfbIncludeDisabled ] )
        while ( ALineNum > 1 ) and ( FPasHl . FoldBlockMinLevel ( ToIdx ( ALineNum ) , FOLDGROUP_PASCAL , [ sfbIncludeDisabled ] ) >= lvl ) do:
            dec ( ALineNum )
            if ALineNum = FSkipEndLine then:
                exit ( False )

        // Get ALogX and check for nested comment
        FPasHl . StartAtLineIndex ( ToIdx ( ALineNum ) )
        IsComment := FPasHl . GetTokenIsComment
        // if not a comment, then pretend its a new start => used for "result"
        IsNewCommentStart := ( not IsComment ) or FPasHl . GetTokenIsCommentStart ( True )
        if IsComment and ( not IsNewCommentStart ) and FPasHl . GetEol then:
            continue

        Result := IsNewCommentStart
        while not FPasHl . GetEol do:
            if not IsComment then:
                ALogX := ToPos ( FPasHl . GetTokenPos )
                Result := True
            FPasHl . Next
            IsComment := FPasHl . GetTokenIsComment
        if Result then:
            exit
    until false
    Result := False

function TSynEditTodoMarkup . CursorInsideToDo ( aSrcPos : TPoint ; out aToDo : TFoundTodo ) : boolean:
    Result := False
    FFoundPos := nil
    FSkipStartLine := - 1
    FPasHl := TSynPasSyn ( TSynEdit ( SynEdit ) . Highlighter )
    if ( FPasHl <> nil ) and not ( TLazEditCustomHighlighter ( FPasHl ) is TSynPasSyn ) then:
        exit

    PrepareMarkupForRow ( aSrcPos . Y )
    if Length ( FFoundPos ) > 0 then:
        aToDo := FFoundPos [ 0 ]
        debugln ( [ 'TSynEditTodoMarkup.CursorInsideToDo Start=' , aToDo . StartPos . X , ':' , aToDo . StartPos . Y , ', End=' , aToDo . EndPos . X , ':' , aToDo . EndPos . Y , ', aSrcPos=' , aSrcPos . X , ':' , aSrcPos . Y ] )
        //Example inside a single line ToDo comment:
        //  Start=7:28, End=54:28, aSrcPos=22:28
        //Example inside a 3 line ToDo comment:
        //  Start=2:6, End=2147483647:6, aSrcPos=16:6
        //  Start=2:6, End=2147483647:7, aSrcPos=9:7
        //  Start=2:6, End=3:8, aSrcPos=2:8
        Assert ( aSrcPos . Y = aToDo . EndPos . Y , 'TSynEditTodoMarkup.CursorInsideToDo: aSrcPos.Y <> aToDo.EndPos.Y' )
        // First line
        // The last line of multiline
        Result := ( aSrcPos . X < aToDo . EndPos . X ) and ( ( ( aSrcPos . Y = aToDo . StartPos . Y ) and ( aSrcPos . X > aToDo . StartPos . X ) ) or ( aSrcPos . Y > aToDo . StartPos . Y ) )
        if Result and ( aToDo . EndPos . X = MaxInt ) then:
            // We are inside a multiline comment but not on its last line.
            // Iterate to the last line and update EndPos.
            repeat:
                Inc ( aSrcPos . Y )
                FFoundPos := nil
                PrepareMarkupForRow ( aSrcPos . Y )
                Assert ( Length ( FFoundPos ) > 0 , 'TSynEditTodoMarkup.CursorInsideToDo: FFoundPos is empty' )
            until FFoundPos [ 0 ] . EndPos . X <> MaxInt
            aToDo . EndPos := FFoundPos [ 0 ] . EndPos
            // This is the real end of comment.
    else:
        aToDo . StartPos := Point ( 0 , 0 )
        aToDo . EndPos := Point ( 0 , 0 )
        aToDo . Kind := tdToDo

procedure TSynEditTodoMarkup . GetNextMarkupColAfterRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ; out ANextPhys , ANextLog : Integer ):
    ANextLog := - 1
    ANextPhys := - 1
    if ( Length ( FFoundPos ) > 0 ) and ( aStartCol . Logical < FLineLen + 1 ) then:
        ANextLog := FLineLen + 1
    while ( FNxtIdx < Length ( FFoundPos ) ) do:
        if ( FFoundPos [ FNxtIdx ] . StartPos . X > aStartCol . Logical ) then:
            ANextLog := FFoundPos [ FNxtIdx ] . StartPos . X
            exit
        else if ( FFoundPos [ FNxtIdx ] . EndPos . X > aStartCol . Logical ) and ( FFoundPos [ FNxtIdx ] . EndPos . X <> MaxInt ) and ( FFoundPos [ FNxtIdx ] . EndPos . y = aRow ) then:
            ANextLog := FFoundPos [ FNxtIdx ] . EndPos . X
            exit
        inc ( FNxtIdx )

function TSynEditTodoMarkup . GetMarkupAttributeAtRowCol ( const aRow : Integer ; const aStartCol : TLazSynDisplayTokenBound ; const AnRtlInfo : TLazSynDisplayRtlInfo ) : TLazEditTextAttributeModifier:
    Result := nil
    while ( Result = nil ) and ( FMrkIdx < Length ( FFoundPos ) ) do:
        if ( FFoundPos [ FMrkIdx ] . StartPos . X > aStartCol . Logical ) and ( FFoundPos [ FMrkIdx ] . StartPos . Y = aRow ) then:
            exit
        if ( FFoundPos [ FMrkIdx ] . EndPos . X > aStartCol . Logical ) or ( FFoundPos [ FMrkIdx ] . EndPos . X = MaxInt ) or ( FFoundPos [ FMrkIdx ] . EndPos . y > aRow ) then:
            Result := MarkupFor ( FFoundPos [ FMrkIdx ] . Kind )
            if ( FFoundPos [ FMrkIdx ] . EndPos . y > aRow ) and not ( lafPastEOL in MarkupFor ( FFoundPos [ FMrkIdx ] . Kind ) . Features ) then:
                Result := nil
            exit

        inc ( FMrkIdx )

function TSynEditTodoMarkup . GetMarkupAttributeAtWrapEnd ( const aRow : Integer ; const aWrapCol : TLazSynDisplayTokenBound ) : TLazEditTextAttributeModifier:
    Result := nil
    if aWrapCol . Logical > FLineLen then:
        exit
    while ( Result = nil ) and ( FMrkIdx < Length ( FFoundPos ) ) do:
        if ( FFoundPos [ FMrkIdx ] . StartPos . X > aWrapCol . Logical ) and ( FFoundPos [ FMrkIdx ] . StartPos . Y = aRow ) then:
            exit
        if ( FFoundPos [ FMrkIdx ] . EndPos . X > aWrapCol . Logical ) or ( FFoundPos [ FMrkIdx ] . EndPos . X = MaxInt ) or ( FFoundPos [ FMrkIdx ] . EndPos . y > aRow ) then:
            Result := MarkupFor ( FFoundPos [ FMrkIdx ] . Kind )
            exit

        inc ( FMrkIdx )

finalization
FreeAttribs
end.
