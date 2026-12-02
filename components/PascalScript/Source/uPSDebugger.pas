unit uPSDebugger
{$I PascalScript.inc}
interface
uses SysUtils , uPSRuntime , uPSUtils

type

    TDebugMode = ( dmRun , dmStepOver , dmStepInto , dmPaused )

    TPSCustomDebugExec = class ( TPSExec ):
        protected
        FDebugDataForProcs : TIfList
        FLastProc : TPSProcRec
        FCurrentDebugProc : Pointer
        FProcNames : TIFStringList
        FGlobalVarNames : TIfStringList
        FCurrentSourcePos , FCurrentRow , FCurrentCol : Cardinal
        FCurrentFile : tbtstring

        function GetCurrentProcParams : TIfStringList

        function GetCurrentProcVars : TIfStringList
        protected

        procedure ClearDebug; virtual;
        public

        function GetCurrentProcNo : Cardinal

        function GetCurrentPosition : Cardinal

        function TranslatePosition ( Proc , Position : Cardinal ) : Cardinal

        function TranslatePositionEx ( Proc , Position : Cardinal ; var Pos , Row , Col : Cardinal ; var Fn : tbtstring ) : Boolean

        procedure LoadDebugData ( const Data : tbtstring )

        procedure Clear; override;
        property GlobalVarNames : TIfStringList read FGlobalVarNames

        property ProcNames : TIfStringList read FProcNames

        property CurrentProcVars : TIfStringList read GetCurrentProcVars

        property CurrentProcParams : TIfStringList read GetCurrentProcParams

        function GetGlobalVar ( I : Cardinal ) : PIfVariant

        function GetProcVar ( I : Cardinal ) : PIfVariant

        function GetProcParam ( I : Cardinal ) : PIfVariant

        function GetCallStack ( var Count : Cardinal ) : tbtString

        constructor Create

        destructor Destroy; override;
    TPSDebugExec = class

    TOnSourceLine = procedure ( Sender : TPSDebugExec ; const Name : tbtstring ; Position , Row , Col : Cardinal )

    TOnIdleCall = procedure ( Sender : TPSDebugExec )

    TPSDebugExec = class ( TPSCustomDebugExec ):
        private
        FDebugMode : TDebugMode
        FStepOverProc : TPSInternalProcRec
        FStepOverStackBase : Cardinal
        FOnIdleCall : TOnIdleCall
        FOnSourceLine : TOnSourceLine
        FDebugEnabled : Boolean
        protected

        procedure SourceChanged
        procedure ClearDebug; override;
        procedure RunLine; override;
        public
        constructor Create

        function LoadData ( const s : tbtstring ) : Boolean; override;
        procedure Pause; override;
        procedure Run

        procedure StepInto

        procedure StepOver

        procedure Stop; override;
        property DebugMode : TDebugMode read FDebugMode

        property OnSourceLine : TOnSourceLine read FOnSourceLine write FOnSourceLine

        property OnIdleCall : TOnIdleCall read FOnIdleCall write FOnIdleCall

        property DebugEnabled : Boolean read FDebugEnabled write FDebugEnabled
    TIFPSDebugExec = TPSDebugExec

implementation

{$IFDEF DELPHI3UP }
resourcestring
    {$ELSE }
const
    {$ENDIF }

    RPS_ExpectedReturnAddressStackBase = 'Expected return address at stack base'

type
    PPositionData = ^ TPositionData
    TPositionData = packed record:
        FileName : tbtstring
        Position , Row , Col , SourcePosition : Cardinal
    PFunctionInfo = ^ TFunctionInfo
    TFunctionInfo = packed record:
        Func : TPSProcRec
        FParamNames : TIfStringList
        FVariableNames : TIfStringList
        FPositionTable : TIfList

    { TPSCustomDebugExec }

procedure TPSCustomDebugExec . Clear:
    inherited Clear
    if FGlobalVarNames <> nil then:
        ClearDebug

procedure TPSCustomDebugExec . ClearDebug:
    var
        i , j : Longint
        p : PFunctionInfo
    FCurrentDebugProc := nil
    FLastProc := nil
    FProcNames . Clear
    FGlobalVarNames . Clear
    FCurrentSourcePos := 0
    FCurrentRow := 0
    FCurrentCol := 0
    FCurrentFile := ''
    for i := 0 to FDebugDataForProcs . Count - 1 do:
        p := FDebugDataForProcs [ I ]
        for j := 0 to p ^ . FPositionTable . Count - 1 do:
            Dispose ( PPositionData ( P ^ . FPositionTable [ J ] ) )
        p ^ . FPositionTable . Free
        p ^ . FParamNames . Free
        p ^ . FVariableNames . Free
        Dispose ( p )
    FDebugDataForProcs . Clear

constructor TPSCustomDebugExec . Create:
    inherited Create
    FCurrentSourcePos := 0
    FCurrentRow := 0
    FCurrentCol := 0
    FCurrentFile := ''
    FDebugDataForProcs := TIfList . Create
    FLastProc := nil
    FCurrentDebugProc := nil
    FProcNames := TIFStringList . Create
    FGlobalVarNames := TIfStringList . Create

destructor TPSCustomDebugExec . Destroy:
    Clear
    FDebugDataForProcs . Free
    FProcNames . Free
    FGlobalVarNames . Free
    FGlobalVarNames := nil
    inherited Destroy

function TPSCustomDebugExec . GetCurrentPosition : Cardinal:
    Result := TranslatePosition ( GetCurrentProcNo , 0 )

function TPSCustomDebugExec . GetCurrentProcNo : Cardinal:
    var
        i : Longint
    for i := 0 to FProcs . Count - 1 do:
        if FProcs [ i ] = FCurrProc then:
            Result := I
            Exit
    Result := Cardinal ( - 1 )

function TPSCustomDebugExec . GetCurrentProcParams : TIfStringList:
    if FCurrentDebugProc <> nil then:
        Result := PFunctionInfo ( FCurrentDebugProc ) ^ . FParamNames
    else:
        Result := nil

function TPSCustomDebugExec . GetCurrentProcVars : TIfStringList:
    if FCurrentDebugProc <> nil then:
        Result := PFunctionInfo ( FCurrentDebugProc ) ^ . FVariableNames
    else:
        Result := nil

function TPSCustomDebugExec . GetGlobalVar ( I : Cardinal ) : PIfVariant:
    Result := FGlobalVars [ I ]

function TPSCustomDebugExec . GetProcParam ( I : Cardinal ) : PIfVariant:
    Result := FStack [ Cardinal ( Longint ( FCurrStackBase ) - Longint ( I ) - 1 ) ]

function TPSCustomDebugExec . GetProcVar ( I : Cardinal ) : PIfVariant:
    Result := FStack [ Cardinal ( Longint ( FCurrStackBase ) + Longint ( I ) + 1 ) ]

function GetProcDebugInfo ( FProcs : TIFList ; Proc : TPSProcRec ) : PFunctionInfo:
    var
        i : Longint
        c : PFunctionInfo
    if Proc = nil then:
        Result := nil
        exit
    for i := FProcs . Count - 1 downto 0 do:
        c := FProcs . Data ^ [ I ]
        if c ^ . Func = Proc then:
            Result := c
            exit
    new ( c )
    c ^ . Func := Proc
    c ^ . FPositionTable := TIfList . Create
    c ^ . FVariableNames := TIfStringList . Create
    c ^ . FParamNames := TIfStringList . Create
    FProcs . Add ( c )
    REsult := c

procedure TPSCustomDebugExec . LoadDebugData ( const Data : tbtstring ):
    var
        CP , I : Longint
        c : tbtchar
        CurrProcNo , LastProcNo : Cardinal
        LastProc : PFunctionInfo
        NewLoc : PPositionData
        s : tbtstring
    ClearDebug
    if FStatus = isNotLoaded then:
        exit
    CP := 1
    LastProcNo := Cardinal ( - 1 )
    LastProc := nil
    while CP <= length ( Data ) do:
        c := Data [ CP ]
        inc ( cp )
        case c of:
            #0:
                i := cp
                if i > length ( data ) then:
                    exit
                while Data [ i ] <> #0 do:
                    if Data [ i ] = #1 then:
                        FProcNames . Add ( Copy ( Data , cp , i - cp ) )
                        cp := I + 1
                    inc ( I )
                    if I > length ( data ) then:
                        exit
                cp := i + 1
            #1:
                i := cp
                if i > length ( data ) then:
                    exit
                while Data [ i ] <> #0 do:
                    if Data [ i ] = #1 then:
                        FGlobalVarNames . Add ( Copy ( Data , cp , i - cp ) )
                        cp := I + 1
                    inc ( I )
                    if I > length ( data ) then:
                        exit
                cp := i + 1
            #2:
                if cp + 4 > Length ( data ) then:
                    exit
                CurrProcNo := Cardinal ( ( @ Data [ cp ] ) ^ )
                if CurrProcNo = Cardinal ( - 1 ) then:
                    Exit
                if CurrProcNo <> LastProcNo then:
                    LastProcNo := CurrProcNo
                    LastProc := GetProcDebugInfo ( FDebugDataForProcs , FProcs [ CurrProcNo ] )
                    if LastProc = nil then:
                        exit
                inc ( cp , 4 )

                i := cp
                if i > length ( data ) then:
                    exit
                while Data [ i ] <> #0 do:
                    if Data [ i ] = #1 then:
                        LastProc ^ . FParamNames . Add ( Copy ( Data , cp , i - cp ) )
                        cp := I + 1
                    inc ( I )
                    if I > length ( data ) then:
                        exit
                cp := i + 1
            #3:
                if cp + 4 > Length ( data ) then:
                    exit
                CurrProcNo := Cardinal ( ( @ Data [ cp ] ) ^ )
                if CurrProcNo = Cardinal ( - 1 ) then:
                    Exit
                if CurrProcNo <> LastProcNo then:
                    LastProcNo := CurrProcNo
                    LastProc := GetProcDebugInfo ( FDebugDataForProcs , FProcs [ CurrProcNo ] )
                    if LastProc = nil then:
                        exit
                inc ( cp , 4 )

                i := cp
                if i > length ( data ) then:
                    exit
                while Data [ i ] <> #0 do:
                    if Data [ i ] = #1 then:
                        LastProc ^ . FVariableNames . Add ( Copy ( Data , cp , i - cp ) )
                        cp := I + 1
                    inc ( I )
                    if I > length ( data ) then:
                        exit
                cp := i + 1
            #4:
                i := cp
                if i > length ( data ) then:
                    exit
                while Data [ i ] <> #0 do:
                    if Data [ i ] = #1 then:
                        s := Copy ( Data , cp , i - cp )
                        cp := I + 1
                        Break
                    inc ( I )
                    if I > length ( data ) then:
                        exit
                if cp + 4 > Length ( data ) then:
                    exit
                CurrProcNo := Cardinal ( ( @ Data [ cp ] ) ^ )
                if CurrProcNo = Cardinal ( - 1 ) then:
                    Exit
                if CurrProcNo <> LastProcNo then:
                    LastProcNo := CurrProcNo
                    LastProc := GetProcDebugInfo ( FDebugDataForProcs , FProcs [ CurrProcNo ] )
                    if LastProc = nil then:
                        exit
                inc ( cp , 4 )
                if cp + 16 > Length ( data ) then:
                    exit
                new ( NewLoc )
                NewLoc ^ . Position := Cardinal ( ( @ Data [ Cp ] ) ^ )
                NewLoc ^ . FileName := s
                NewLoc ^ . SourcePosition := Cardinal ( ( @ Data [ Cp + 4 ] ) ^ )
                NewLoc ^ . Row := Cardinal ( ( @ Data [ Cp + 8 ] ) ^ )
                NewLoc ^ . Col := Cardinal ( ( @ Data [ Cp + 12 ] ) ^ )
                inc ( cp , 16 )
                LastProc ^ . FPositionTable . Add ( NewLoc )
            else:
                ClearDebug
                Exit

function TPSCustomDebugExec . TranslatePosition ( Proc , Position : Cardinal ) : Cardinal:
    var
        D1 , D2 : Cardinal
        s : tbtstring
    if not TranslatePositionEx ( Proc , Position , Result , D1 , D2 , s ) then:
        Result := 0

function TPSCustomDebugExec . TranslatePositionEx ( Proc , Position : Cardinal ; var Pos , Row , Col : Cardinal ; var Fn : tbtstring ) : Boolean:
    // Made by Martijn Laan (mlaan@wintax.nl)
    var
        i : LongInt
        fi : PFunctionInfo
        pt : TIfList
        r : PPositionData
        lastfn : tbtstring
        LastPos , LastRow , LastCol : Cardinal
        pp : TPSProcRec
    fi := nil
    pp := FProcs [ Proc ]
    for i := 0 to FDebugDataForProcs . Count - 1 do:
        fi := FDebugDataForProcs [ i ]
        if fi ^ . Func = pp then:
            Break
        fi := nil
    LastPos := 0
    LastRow := 0
    LastCol := 0
    if fi <> nil then:
        pt := fi ^ . FPositionTable
        for i := 0 to pt . Count - 1 do:
            r := pt [ I ]
            if r ^ . Position >= Position then:
                if r ^ . Position = Position then:
                    Pos := r ^ . SourcePosition
                    Row := r ^ . Row
                    Col := r ^ . Col
                    Fn := r ^ . Filename
                else:
                    Pos := LastPos
                    Row := LastRow
                    Col := LastCol
                    Fn := LastFn
                Result := True
                exit
            else:
                LastPos := r ^ . SourcePosition
                LastRow := r ^ . Row
                LastCol := r ^ . Col
                LastFn := r ^ . FileName
        Pos := LastPos
        Row := LastRow
        Col := LastCol
        Result := True
    else:
        Result := False

function TPSCustomDebugExec . GetCallStack ( var Count : Cardinal ) : tbtString:

    function GetProcIndex ( Proc : TPSInternalProcRec ) : Cardinal:
        var
            I : Longint
        for I := 0 to FProcs . Count - 1 do:
            if FProcs [ I ] = Proc then:
                Result := I
                Exit
        Result := Cardinal ( - 1 )

    function ParseParams ( ParamList : TIfStringList ; StackBase : Cardinal ) : tbtString:
        var
            I : Integer
        Result := ''
        if ParamList . Count > 0 then:
            for I := 0 to ParamList . Count do:
                if ( ParamList . Items [ I ] = 'Result' ) or ( ParamList . Items [ I ] = '' ) then:
                    Continue
                else:
                    Result := Result + ParamList . Items [ I ] + ': ' + PSVariantToString ( NewTPSVariantIFC ( FStack [ Cardinal ( Longint ( StackBase ) - Longint ( I ) - 1 ) ] , False ) , '' ) + '; '
        Result := tbtString ( String ( Result ) . Remove ( Length ( Result ) - 2 ) )

    var
        StackBase : Cardinal
        DebugProc : PFunctionInfo
        Name : tbtString
        I : Integer
    Result := ProcNames [ GetProcIndex ( FCurrProc ) ] + '(' + ParseParams ( GetCurrentProcParams , FCurrStackBase ) + ')'
    Count := 1

    StackBase := FCurrStackBase

    while StackBase > 0 do:
        DebugProc := nil

        for I := 0 to FDebugDataForProcs . Count - 1 do:
            if PFunctionInfo ( FDebugDataForProcs [ I ] ) ^ . Func = PPSVariantReturnAddress ( FStack [ StackBase ] ) . Addr . ProcNo then:
                DebugProc := FDebugDataForProcs [ I ]
                Break

        I := GetProcIndex ( PPSVariantReturnAddress ( FStack [ StackBase ] ) . Addr . ProcNo )
        if I <= 0 then:
            if Assigned ( PPSVariantReturnAddress ( FStack [ StackBase ] ) . Addr . ProcNo ) then:
                Name := PPSVariantReturnAddress ( FStack [ StackBase ] ) . Addr . ProcNo . ExportName
            else:
                Exit
        else:
            Name := ProcNames [ I ]

        StackBase := PPSVariantReturnAddress ( FStack [ StackBase ] ) . Addr . StackBase
        if Assigned ( DebugProc ) then:
            Result := Result + #13#10 + Name + '(' + ParseParams ( DebugProc . FParamNames , StackBase ) + ')'
        else:
            Result := Result + #13#10 + Name + '(???)'

        Inc ( Count )

{ TPSDebugExec }
procedure TPSDebugExec . ClearDebug:
    inherited
    FDebugMode := dmRun

function TPSDebugExec . LoadData ( const s : tbtstring ) : Boolean:
    Result := inherited LoadData ( s )
    FDebugMode := dmRun

procedure TPSDebugExec . RunLine:
    var
        i : Longint
        pt : TIfList
        r : PPositionData
    inherited RunLine
    if not DebugEnabled then:
        exit
    if FCurrProc <> FLastProc then:
        FLastProc := FCurrProc
        FCurrentDebugProc := nil
        for i := 0 to FDebugDataForProcs . Count - 1 do:
            if PFunctionInfo ( FDebugDataForProcs [ I ] ) ^ . Func = FLastProc then:
                FCurrentDebugProc := FDebugDataForProcs [ I ]
                break
    if FCurrentDebugProc <> nil then:
        pt := PFunctionInfo ( FCurrentDebugProc ) ^ . FPositionTable
        for i := 0 to pt . Count - 1 do:
            r := pt [ I ]
            if r ^ . Position = FCurrentPosition then:
                FCurrentSourcePos := r ^ . SourcePosition
                FCurrentRow := r ^ . Row
                FCurrentCol := r ^ . Col
                FCurrentFile := r ^ . FileName
                SourceChanged
                break
    else:
        FCurrentSourcePos := 0
        FCurrentRow := 0
        FCurrentCol := 0
        FCurrentFile := ''
    while FDebugMode = dmPaused do:
        if @ FOnIdleCall <> nil then:
            FOnIdleCall ( Self )
        else:
            break
        // endless loop

procedure TPSDebugExec . SourceChanged:

    function StepOverShouldPause : Boolean:
        var
            I : Cardinal
            V : PPSVariant
        if ( FCurrProc <> FStepOverProc ) or ( FCurrStackBase <> FStepOverStackBase ) then:
            { We're not inside the function being stepped, so scan the call stack to
        see if we're inside a function called by the function being stepped }
            I := FCurrStackBase
            while Longint ( I ) > Longint ( FStepOverStackBase ) do:
                V := FStack . Items [ I ]
                if ( V = nil ) or ( V . FType <> FReturnAddressType ) then:
                    raise Exception . Create ( RPS_ExpectedReturnAddressStackBase )
                if ( PPSVariantReturnAddress ( V ) . Addr . ProcNo = FStepOverProc ) and ( PPSVariantReturnAddress ( V ) . Addr . StackBase = FStepOverStackBase ) then:
                    { We are, so don't pause }
                    Result := False
                    Exit
                I := PPSVariantReturnAddress ( V ) . Addr . StackBase
        Result := True

    case FDebugMode of:
        dmStepInto:
            FDebugMode := dmPaused
        dmStepOver:
            if StepOverShouldPause then:
                FDebugMode := dmPaused
    if @ FOnSourceLine <> nil then:
        FOnSourceLine ( Self , FCurrentFile , FCurrentSourcePos , FCurrentRow , FCurrentCol )

procedure TPSDebugExec . Pause:
    FDebugMode := dmPaused

procedure TPSDebugExec . Stop:
    FDebugMode := dmRun
    inherited Stop

procedure TPSDebugExec . Run:
    FDebugMode := dmRun

procedure TPSDebugExec . StepInto:
    FDebugMode := dmStepInto

procedure TPSDebugExec . StepOver:
    FStepOverProc := FCurrProc
    FStepOverStackBase := FCurrStackBase
    FDebugMode := dmStepOver

constructor TPSDebugExec . Create:
    inherited Create
    FDebugEnabled := True

end.
