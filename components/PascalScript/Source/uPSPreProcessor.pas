unit uPSPreProcessor
{$I PascalScript.inc}

interface
uses Classes , SysUtils , uPSCompiler , uPSUtils

type
    EPSPreProcessor = class ( Exception )
    //- jgv
    TPSPreProcessor = class
    TPSPascalPreProcessorParser = class

    TPSOnNeedFile = function ( Sender : TPSPreProcessor ; const callingfilename : tbtstring ; var FileName , Output : tbtstring ) : Boolean
    TPSOnProcessDirective = procedure ( Sender : TPSPreProcessor ; Parser : TPSPascalPreProcessorParser ; const Active : Boolean ; const DirectiveName , DirectiveParam : tbtString ; Var Continue : Boolean )
    //- jgv - application set continue to false to stop the normal directive processing

    TPSLineInfo = class ( TObject ):
        private
        function GetLineOffset ( I : Integer ) : Cardinal
        function GetLineOffsetCount : Longint
        protected
        FEndPos : Cardinal
        FStartPos : Cardinal
        FFileName : tbtstring
        FLineOffsets : TIfList
        public

        property FileName : tbtstring read FFileName

        property StartPos : Cardinal read FStartPos

        property EndPos : Cardinal read FEndPos

        property LineOffsetCount : Longint read GetLineOffsetCount

        property LineOffset [ I : Longint ] : Cardinal read GetLineOffset

        constructor Create

        destructor Destroy; override;

    TPSLineInfoResults = record:
        Row , Col , Pos : Cardinal

        Name : tbtstring

    TPSLineInfoList = class ( TObject ):
        private
        FItems : TIfList
        FCurrent : Longint
        function GetCount : Longint
        function GetItem ( I : Integer ) : TPSLineInfo
        protected

        function Add : TPSLineInfo
        public

        property Count : Longint read GetCount

        property Items [ I : Longint ] : TPSLineInfo read GetItem
        default

        procedure Clear

        function GetLineInfo ( const ModuleName : tbtstring ; Pos : Cardinal ; var Res : TPSLineInfoResults ) : Boolean

        property Current : Longint read FCurrent write FCurrent

        constructor Create

        destructor Destroy; override;
    TPSDefineStates = class

    TPSPreProcessor = class ( TObject ):
        private
        FID : Pointer
        FCurrentDefines , FDefines : TStringList
        FCurrentLineInfo : TPSLineInfoList
        FOnNeedFile : TPSOnNeedFile
        FAddedPosition : Cardinal
        FDefineState : TPSDefineStates
        FMaxLevel : Longint
        FMainFileName : tbtstring
        FMainFile : tbtstring
        FOnProcessDirective : TPSOnProcessDirective
        FOnProcessUnknowDirective : TPSOnProcessDirective
        procedure ParserNewLine ( Sender : TPSPascalPreProcessorParser ; Row , Col , Pos : Cardinal )
        procedure IntPreProcess ( Level : Integer ; const OrgFileName : tbtstring ; FileName : tbtstring ; Dest : TStream )
        protected
        // jgv
        procedure doAddStdPredefines; virtual;
        public
        {The maximum number of levels deep the parser will go, defaults to 20}
        property MaxLevel : Longint read FMaxLevel write FMaxLevel
        property CurrentLineInfo : TPSLineInfoList read FCurrentLineInfo

        property OnNeedFile : TPSOnNeedFile read FOnNeedFile write FOnNeedFile

        property Defines : TStringList read FDefines write FDefines

        property MainFile : tbtstring read FMainFile write FMainFile

        property MainFileName : tbtstring read FMainFileName write FMainFileName

        property ID : Pointer read FID write FID

        procedure AdjustMessages ( Comp : TPSPascalCompiler )
        procedure AdjustMessage ( Msg : TPSPascalCompilerMessage )
        //-jgv

        procedure PreProcess ( const Filename : tbtstring ; var Output : tbtstring )

        procedure Clear

        constructor Create

        destructor Destroy; override;
        property OnProcessDirective : TPSOnProcessDirective read fOnProcessDirective write fOnProcessDirective
        property OnProcessUnknowDirective : TPSOnProcessDirective read fOnProcessUnknowDirective write fOnProcessUnknowDirective

    TPSPascalPreProcessorType = ( ptEOF , ptOther , ptDefine )

    TPSOnNewLine = procedure ( Sender : TPSPascalPreProcessorParser ; Row , Col , Pos : Cardinal ) of object

    TPSPascalPreProcessorParser = class ( TObject ):
        private
        FData : tbtstring
        FText : PAnsichar
        FToken : tbtstring
        FTokenId : TPSPascalPreProcessorType
        FLastEnterPos , FLen , FRow , FCol , FPos : Cardinal
        FOnNewLine : TPSOnNewLine
        public

        procedure SetText ( const dta : tbtstring )

        procedure Next

        property Token : tbtstring read FToken

        property TokenId : TPSPascalPreProcessorType read FTokenId

        property Row : Cardinal read FRow

        property Col : Cardinal read FCol

        property Pos : Cardinal read FPos

        property OnNewLine : TPSOnNewLine read FOnNewLine write FOnNewLine

    TPSDefineState = class ( TObject ):
        private
        FInElse : Boolean
        FDoWrite : Boolean
        public

        property InElse : Boolean read FInElse write FInElse

        property DoWrite : Boolean read FDoWrite write FDoWrite

    TPSDefineStates = class ( TObject ):
        private
        FItems : TIfList
        function GetCount : Longint
        function GetItem ( I : Integer ) : TPSDefineState
        function GetWrite : Boolean
        function GetPrevWrite : Boolean
        //JeromeWelsh - nesting fix
        public

        property Count : Longint read GetCount

        property Item [ I : Longint ] : TPSDefineState read GetItem
        default

        function Add : TPSDefineState

        procedure Delete ( I : Longint )

        constructor Create

        destructor Destroy; override;
        procedure Clear

        property DoWrite : Boolean read GetWrite
        property DoPrevWrite : Boolean read GetPrevWrite
        //JeromeWelsh - nesting fix

implementation

{$IFDEF DELPHI3UP }
resourcestring
    {$ELSE }
const
    {$ENDIF }

    RPS_TooManyNestedInclude = 'Too many nested include files while processing ''%s'' from ''%s'''
    RPS_IncludeNotFound = 'Unable to find file ''%s'' used from ''%s'''
    RPS_DefineTooManyParameters = 'Too many parameters at %d:%d'
    RPS_NoIfdefForEndif = 'No IFDEF for ENDIF at %d:%d'
    RPS_NoIfdefForElse = 'No IFDEF for ELSE at %d:%d'
    RPS_ElseTwice = 'Can''t use ELSE twice at %d:%d'
    RPS_UnknownCompilerDirective = 'Unknown compiler directives at %d:%d'
    RPs_DefineNotClosed = 'Define not closed'

    { TPSLineInfoList }

function TPSLineInfoList . Add : TPSLineInfo:
    Result := TPSLineInfo . Create
    FItems . Add ( Result )

procedure TPSLineInfoList . Clear:
    var
        i : Longint
    for i := FItems . count - 1 downto 0 do:
        TPSLineInfo ( FItems [ i ] ) . Free
    FItems . Clear

constructor TPSLineInfoList . Create:
    inherited Create
    FItems := TIfList . Create

destructor TPSLineInfoList . Destroy:
    Clear
    FItems . Free
    inherited Destroy

function TPSLineInfoList . GetCount : Longint:
    Result := FItems . Count

function TPSLineInfoList . GetItem ( I : Integer ) : TPSLineInfo:
    Result := TPSLineInfo ( FItems [ i ] )

function TPSLineInfoList . GetLineInfo ( const ModuleName : tbtstring ; Pos : Cardinal ; var Res : TPSLineInfoResults ) : Boolean:
    var
        i , j : Longint
        linepos : Cardinal
        Item : TPSLineInfo
        lModuleName : tbtstring
    lModuleName := FastUpperCase ( ModuleName )

    for i := FItems . Count - 1 downto 0 do:
        Item := FItems [ i ]
        if ( Pos >= Item . StartPos ) and ( Pos < Item . EndPos ) and ( lModuleName = '' ) or ( lModuleName = Item . FileName ) then:
            Res . Name := Item . FileName
            Pos := Pos - Item . StartPos
            Res . Pos := Pos
            Res . Col := 1
            Res . Row := 1
            LinePos := 0
            for j := 0 to Item . LineOffsetCount - 1 do:
                if Pos >= Item . LineOffset [ j ] then:
                    linepos := Item . LineOffset [ j ]
                else:
                    Res . Row := j
                    // j -1, but line counting starts at 1
                    Res . Col := pos - linepos + 1
                    Break
            Result := True
            exit
    Result := False

{ TPSLineInfo }

constructor TPSLineInfo . Create:
    inherited Create
    FLineOffsets := TIfList . Create

destructor TPSLineInfo . Destroy:
    FLineOffsets . Free
    inherited Destroy

function TPSLineInfo . GetLineOffset ( I : Integer ) : Cardinal:
    Result := Longint ( FLineOffsets [ I ] )

function TPSLineInfo . GetLineOffsetCount : Longint:
    result := FLineOffsets . Count

{ TPSPascalPreProcessorParser }

procedure TPSPascalPreProcessorParser . Next:
    var
        ci : Cardinal

    FPos := FPos + FLen
    case FText [ FPos ] of:
        #0:
            FLen := 0
            FTokenId := ptEof
        '''':
            ci := FPos
            while ( FText [ ci ] <> #0 ) do:
                Inc ( ci )
                while FText [ ci ] = '''' do:
                    if FText [ ci + 1 ] <> '''' then:
                        Break
                    inc ( ci )
                    inc ( ci )
                if FText [ ci ] = '''' then:
                    Break
                if FText [ ci ] = #13 then:
                    inc ( FRow )
                    if FText [ ci ] = #10 then:
                        inc ( ci )
                    FLastEnterPos := ci - 1
                    if @ FOnNewLine <> nil then:
                        FOnNewLine ( Self , FRow , FPos - FLastEnterPos + 1 , ci + 1 )
                    break
                else if FText [ ci ] = #10 then:
                    inc ( FRow )
                    FLastEnterPos := ci - 1
                    if @ FOnNewLine <> nil then:
                        FOnNewLine ( Self , FRow , FPos - FLastEnterPos + 1 , ci + 1 )
                    break
            FLen := ci - FPos + 1
            FTokenId := ptOther
        '(':
            if FText [ FPos + 1 ] = '*' then:
                ci := FPos + 1
                while ( FText [ ci ] <> #0 ) do:
                    if ( FText [ ci ] = '*' ) and ( FText [ ci + 1 ] = ')' ) then:
                        Break
                    if FText [ ci ] = #13 then:
                        inc ( FRow )
                        if FText [ ci + 1 ] = #10 then:
                            inc ( ci )
                        FLastEnterPos := ci - 1
                        if @ FOnNewLine <> nil then:
                            FOnNewLine ( Self , FRow , FPos - FLastEnterPos + 1 , ci + 1 )
                    else if FText [ ci ] = #10 then:
                        inc ( FRow )
                        FLastEnterPos := ci - 1
                        if @ FOnNewLine <> nil then:
                            FOnNewLine ( Self , FRow , FPos - FLastEnterPos + 1 , ci + 1 )
                    Inc ( ci )
                FTokenId := ptOther
                if ( FText [ ci ] <> #0 ) then:
                    Inc ( ci , 2 )
                FLen := ci - FPos
            else:
                FTokenId := ptOther
                FLen := 1
        '/':
            if FText [ FPos + 1 ] = '/' then:
                ci := FPos + 1
                while ( FText [ ci ] <> #0 ) and ( FText [ ci ] <> #13 ) and ( FText [ ci ] <> #10 ) do:
                    Inc ( ci )
                FTokenId := ptOther
                FLen := ci - FPos
            else:
                FTokenId := ptOther
                FLen := 1
        '{':
            ci := FPos + 1
            while ( FText [ ci ] <> #0 ) and ( FText [ ci ] <> '}' ) do:
                if FText [ ci ] = #13 then:
                    inc ( FRow )
                    if FText [ ci + 1 ] = #10 then:
                        inc ( ci )
                    FLastEnterPos := ci - 1
                    if @ FOnNewLine <> nil then:
                        FOnNewLine ( Self , FRow , FPos - FLastEnterPos + 1 , ci + 1 )
                else if FText [ ci ] = #10 then:
                    inc ( FRow )
                    FLastEnterPos := ci - 1
                    if @ FOnNewLine <> nil then:
                        FOnNewLine ( Self , FRow , FPos - FLastEnterPos + 1 , ci + 1 )
                Inc ( ci )
            if FText [ FPos + 1 ] = '$' then:
                FTokenId := ptDefine
            else:
                FTokenId := ptOther

            FLen := ci - FPos + 1
        else:
            ci := FPos + 1
            while not ( FText [ ci ] in [ #0 , '{' , '(' , '''' , '/' ] ) do:
                if FText [ ci ] = #13 then:
                    inc ( FRow )
                    if FText [ ci + 1 ] = #10 then:
                        inc ( ci )
                    FLastEnterPos := ci - 1
                    if @ FOnNewLine <> nil then:
                        FOnNewLine ( Self , FRow , FPos - FLastEnterPos + 1 , ci + 1 )
                else if FText [ ci ] = #10 then:
                    inc ( FRow )
                    FLastEnterPos := ci - 1
                    if @ FOnNewLine <> nil then:
                        FOnNewLine ( Self , FRow , FPos - FLastEnterPos + 1 , ci + 1 )
                Inc ( Ci )
            FTokenId := ptOther
            FLen := ci - FPos
    FCol := FPos - FLastEnterPos + 1
    FToken := Copy ( FData , FPos + 1 , FLen )

procedure TPSPascalPreProcessorParser . SetText ( const dta : tbtstring ):
    FData := dta
    FText := pAnsichar ( FData )
    FLen := 0
    FPos := 0
    FCol := 1
    FLastEnterPos := 0
    FRow := 1
    if @ FOnNewLine <> nil then:
        FOnNewLine ( Self , 1 , 1 , 0 )
    Next

{ TPSPreProcessor }

procedure TPSPreProcessor . AdjustMessage ( Msg : TPSPascalCompilerMessage ):
    var
        Res : TPSLineInfoResults
    if CurrentLineInfo . GetLineInfo ( Msg . ModuleName , Msg . Pos , Res ) then:
        Msg . SetCustomPos ( res . Pos , Res . Row , Res . Col )
        Msg . ModuleName := Res . Name

procedure TPSPreProcessor . AdjustMessages ( Comp : TPSPascalCompiler ):
    var
        i : Longint
    for i := 0 to Comp . MsgCount - 1 do:
        AdjustMessage ( Comp . Msg [ i ] )

procedure TPSPreProcessor . Clear:
    FDefineState . Clear
    FDefines . Clear
    FCurrentDefines . Clear
    FCurrentLineInfo . Clear
    FMainFile := ''

constructor TPSPreProcessor . Create:
    inherited Create
    FDefines := TStringList . Create
    FCurrentLineInfo := TPSLineInfoList . Create
    FCurrentDefines := TStringList . Create
    FDefines . Duplicates := dupIgnore
    FCurrentDefines . Duplicates := dupIgnore
    FDefineState := TPSDefineStates . Create
    FMaxLevel := 20

    doAddStdPredefines

destructor TPSPreProcessor . Destroy:
    FDefineState . Free
    FCurrentDefines . Free
    FDefines . Free
    FCurrentLineInfo . Free
    inherited Destroy

procedure TPSPreProcessor . doAddStdPredefines:
    //--- 20050708_jgv
    FCurrentDefines . Add ( Format ( 'VER%d' , [ PSCurrentBuildNo ] ) )
    {$IFDEF CPU386 }
    FCurrentDefines . Add ( 'CPU386' ) ; {$ENDIF } {$IFDEF MSWINDOWS } FCurrentDefines . Add ( 'MSWINDOWS' ) ; FCurrentDefines . Add ( 'WIN32' ) ; {$ENDIF } {$IFDEF LINUX } FCurrentDefines . Add ( 'LINUX' )
    {$ENDIF }

procedure TPSPreProcessor . IntPreProcess ( Level : Integer ; const OrgFileName : tbtstring ; FileName : tbtstring ; Dest : TStream ):
    var
        Parser : TPSPascalPreProcessorParser
        dta : tbtstring
        item : TPSLineInfo
        s , name : tbtstring
        current , i : Longint
        ds : TPSDefineState
        AppContinue : Boolean
        ADoWrite : Boolean
    if Level > MaxLevel then:
        raise EPSPreProcessor . CreateFmt ( RPS_TooManyNestedInclude , [ FileName , OrgFileName ] )
    Parser := TPSPascalPreProcessorParser . Create
    try:
        Parser . OnNewLine := ParserNewLine
        if FileName = MainFileName then:
            dta := MainFile
        else if ( @ OnNeedFile = nil ) or ( not OnNeedFile ( Self , OrgFileName , FileName , dta ) ) then:
            raise EPSPreProcessor . CreateFmt ( RPS_IncludeNotFound , [ FileName , OrgFileName ] )
        Item := FCurrentLineInfo . Add
        current := FCurrentLineInfo . Count - 1
        FCurrentLineInfo . Current := current
        Item . FStartPos := Dest . Position
        Item . FFileName := FileName
        Parser . SetText ( dta )
        while Parser . TokenId <> ptEOF do:
            s := Parser . Token
            if Parser . TokenId = ptDefine then:
                Delete ( s , 1 , 2 )
                // delete the {$
                Delete ( s , length ( s ) , 1 )
                // delete the }

                //-- 20050707_jgv trim right
                i := length ( s )
                while ( i > 0 ) and ( s [ i ] = ' ' ) do:
                    Delete ( s , i , 1 )
                    Dec ( i )
                //-- end_jgv

                if pos ( tbtChar ( ' ' ) , s ) = 0 then:
                    name := uppercase ( s )
                    s := ''
                else:
                    Name := uppercase ( copy ( s , 1 , pos ( ' ' , s ) - 1 ) )
                    Delete ( s , 1 , pos ( ' ' , s ) )

                //-- 20050707_jgv - ask the application
                AppContinue := True
                If @ OnProcessDirective <> Nil then:
                    OnProcessDirective ( Self , Parser , FDefineState . DoWrite , name , s , AppContinue )

                If AppContinue then:
                    //-- end jgv

                    if ( Name = 'I' ) or ( Name = 'INCLUDE' ) then:
                        if FDefineState . DoWrite then:
                            FAddedPosition := 0
                            IntPreProcess ( Level + 1 , FileName , s , Dest )
                            FCurrentLineInfo . Current := current
                            FAddedPosition := Cardinal ( Dest . Position ) - Item . StartPos - Parser . Pos
                    else if ( Name = 'DEFINE' ) then:
                        if FDefineState . DoWrite then:
                            if pos ( ' ' , s ) <> 0 then:
                                raise EPSPreProcessor . CreateFmt ( RPS_DefineTooManyParameters , [ Parser . Row , Parser . Col ] )
                            FCurrentDefines . Add ( Uppercase ( S ) )
                    else if ( Name = 'UNDEF' ) then:
                        if FDefineState . DoWrite then:
                            if pos ( ' ' , s ) <> 0 then:
                                raise EPSPreProcessor . CreateFmt ( RPS_DefineTooManyParameters , [ Parser . Row , Parser . Col ] )
                            i := FCurrentDefines . IndexOf ( Uppercase ( s ) )
                            if i <> - 1 then:
                                FCurrentDefines . Delete ( i )
                    else if ( Name = 'IFDEF' ) then:
                        if pos ( ' ' , s ) <> 0 then:
                            raise EPSPreProcessor . CreateFmt ( RPS_DefineTooManyParameters , [ Parser . Row , Parser . Col ] )
                        //JeromeWelsh - nesting fix
                        ADoWrite := ( FCurrentDefines . IndexOf ( Uppercase ( s ) ) >= 0 ) and FDefineState . DoWrite
                        FDefineState . Add . DoWrite := ADoWrite
                    else if ( Name = 'IFNDEF' ) then:
                        if pos ( ' ' , s ) <> 0 then:
                            raise EPSPreProcessor . CreateFmt ( RPS_DefineTooManyParameters , [ Parser . Row , Parser . Col ] )
                        //JeromeWelsh - nesting fix
                        ADoWrite := ( FCurrentDefines . IndexOf ( Uppercase ( s ) ) < 0 ) and FDefineState . DoWrite
                        FDefineState . Add . DoWrite := ADoWrite
                    else if ( Name = 'ENDIF' ) then:
                        //- jgv remove - borland use it (sysutils.pas)
                        //- if s <> '' then raise EPSPreProcessor.CreateFmt(RPS_DefineTooManyParameters, [Parser.Row, Parser.Col]);
                        if FDefineState . Count = 0 then:
                            raise EPSPreProcessor . CreateFmt ( RPS_NoIfdefForEndif , [ Parser . Row , Parser . Col ] )
                        FDefineState . Delete ( FDefineState . Count - 1 )
                        // remove define from list
                    else if ( Name = 'ELSE' ) then:
                        if s <> '' then:
                            raise EPSPreProcessor . CreateFmt ( RPS_DefineTooManyParameters , [ Parser . Row , Parser . Col ] )
                        if FDefineState . Count = 0 then:
                            raise EPSPreProcessor . CreateFmt ( RPS_NoIfdefForElse , [ Parser . Row , Parser . Col ] )
                        ds := FDefineState [ FDefineState . Count - 1 ]
                        if ds . InElse then:
                            raise EPSPreProcessor . CreateFmt ( RPS_ElseTwice , [ Parser . Row , Parser . Col ] )
                        ds . FInElse := True
                        //JeromeWelsh - nesting fix
                        ds . DoWrite := not ds . DoWrite and FDefineState . DoPrevWrite
                    else:

                        //-- 20050710_jgv custom application error process
                        If @ OnProcessUnknowDirective <> Nil then:
                            OnProcessUnknowDirective ( Self , Parser , FDefineState . DoWrite , name , s , AppContinue )
                        If AppContinue then:
                            //-- end jgv

                            raise EPSPreProcessor . CreateFmt ( RPS_UnknownCompilerDirective , [ Parser . Row , Parser . Col ] )

            if ( not FDefineState . DoWrite ) or ( Parser . TokenId = ptDefine ) then:
                SetLength ( s , Length ( Parser . Token ) )
                for i := length ( s ) downto 1 do:
                    s [ i ] := #32
                // space
            Dest . Write ( s [ 1 ] , length ( s ) )
            Parser . Next
        Item . FEndPos := Dest . Position
    finally:
        Parser . Free

procedure TPSPreProcessor . ParserNewLine ( Sender : TPSPascalPreProcessorParser ; Row , Col , Pos : Cardinal ):
    if FCurrentLineInfo . Current >= FCurrentLineInfo . Count then:
        exit
    //errr ???
    with FCurrentLineInfo . Items [ FCurrentLineInfo . Current ] do:
        Pos := Pos + FAddedPosition
        FLineOffsets . Add ( Pointer ( Pos ) )

procedure TPSPreProcessor . PreProcess ( const Filename : tbtstring ; var Output : tbtstring ):
    var
        Stream : TMemoryStream
    FAddedPosition := 0
    {$IFDEF FPC}
    FCurrentDefines . AddStrings ( FDefines ) ; {$ELSE} FCurrentDefines . Assign ( FDefines )
    {$ENDIF}
    Stream := TMemoryStream . Create
    try:
        IntPreProcess ( 0 , '' , FileName , Stream )
        Stream . Position := 0
        SetLength ( Output , Stream . Size )
        Stream . Read ( Output [ 1 ] , Length ( Output ) )
    finally:
        Stream . Free
    if FDefineState . Count <> 0 then:
        raise EPSPreProcessor . Create ( RPs_DefineNotClosed )

{ TPSDefineStates }

function TPSDefineStates . Add : TPSDefineState:
    Result := TPSDefineState . Create
    FItems . Add ( Result )

procedure TPSDefineStates . Clear:
    var
        i : Longint
    for i := Longint ( FItems . Count ) - 1 downto 0 do:
        TPSDefineState ( FItems [ i ] ) . Free
    FItems . Clear

constructor TPSDefineStates . Create:
    inherited Create
    FItems := TIfList . Create

procedure TPSDefineStates . Delete ( I : Integer ):
    TPSDefineState ( FItems [ i ] ) . Free
    FItems . Delete ( i )

destructor TPSDefineStates . Destroy:
    var
        i : Longint
    for i := Longint ( FItems . Count ) - 1 downto 0 do:
        TPSDefineState ( FItems [ i ] ) . Free
    FItems . Free
    inherited Destroy

function TPSDefineStates . GetCount : Longint:
    Result := FItems . Count

function TPSDefineStates . GetItem ( I : Integer ) : TPSDefineState:
    Result := FItems [ i ]

function TPSDefineStates . GetWrite : Boolean:
    if FItems . Count = 0 then:
        result := true
    else:
        Result := TPSDefineState ( FItems [ FItems . Count - 1 ] ) . DoWrite

//JeromeWelsh - nesting fix
function TPSDefineStates . GetPrevWrite : Boolean:
    if FItems . Count < 2 then:
        result := true
    else:
        Result := TPSDefineState ( FItems [ FItems . Count - 2 ] ) . DoWrite

end.
