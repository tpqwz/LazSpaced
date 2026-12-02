unit TestDisAss

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , fpcunit , testutils , testregistry , LCLProc , DbgIntfBaseTypes , DbgIntfDebuggerBase , GDBMIDebugger , TestBase , maps , TTestDebuggerClasses , TTestDbgExecuteables , LazDebuggerIntf , LazDebuggerIntfBaseTypes , LazDebuggerIntfExceptions

type
    TTestDisAssRegion = record:
        FirstAddr , LastAddr : TDBGPtr
        FirstOutAddr , LastOutAddr : TDBGPtr
        // continue output to last_out addr
        FuncName : String
        FileName : String
        BaseLine , InstrPerLine : Integer
        InstrLen : Integer

    { TTestBrkGDBMIDebugger }

    TTestBrkGDBMIDebugger = class ( TGDBMIDebugger ):
        protected
        FTestCmdLine : String
        procedure SendCmdLn ( const ACommand : String ); override; overload;
        function ReadLine ( const APeek : Boolean ; ATimeOut : Integer = - 1 ) : String; override; overload;
        function CreateDebugProcess ( const AOptions : String ) : Boolean; override;
        function GetDebugProcessRunning : Boolean; override;
        protected
        function TestRespodDisass ( AStartAddr , AEndAddr : TDBGPtr ; AWithSrc : Boolean ) : String
        function TestMemDump ( AStartAddr : TDBGPtr ; AWSize , ARowCnt , AColCnt : Integer ) : String
        public
        TestDisAssRegions : array of TTestDisAssRegion
        TestDefaultRegion : TTestDisAssRegion
        TestFailMemDump : Boolean
        TestIsFailed : Boolean
        procedure TestSetState ( const AValue : TDBGState )

    { TTestDisAss }

    TTestDisAss = class ( TTestCase ):
        protected
        FCallStack : TTestCallStackMonitor
        FExceptions : TTestDbgExceptions
        //FSignals: TBaseSignals;
        //FBreakPoints: TIDEBreakPoints;
        //FBreakPointGroups: TIDEBreakPointGroups;
        //    FLocals: TLocalsMonitor;
        FLineInfo : TBaseLineInfo
        FWatches : TTestWatchesMonitor
        FThreads : TThreadsMonitor
        FRegisters : TRegistersMonitor
        published
        procedure RangeMap
        procedure Disassemble

implementation

{ TTestBrkGDBMIDebugger }

procedure TTestBrkGDBMIDebugger . SendCmdLn ( const ACommand : String ):
    debugln ( [ '############' , ACommand ] )
    FTestCmdLine := ACommand

function TTestBrkGDBMIDebugger . ReadLine ( const APeek : Boolean ; ATimeOut : Integer ) : String:
    procedure SkipSpaces ( var pos : Integer ):
        while ( pos <= length ( FTestCmdLine ) ) and ( FTestCmdLine [ pos ] = ' ' ) do:
            inc ( pos )
    function CheckString ( var pos : Integer ; const txt : String ; ASkipSpaces : Boolean = True ) : Boolean:
        Result := copy ( FTestCmdLine , pos , length ( txt ) ) = txt
        if Result then:
            inc ( pos , length ( txt ) )
        if Result and ASkipSpaces then:
            SkipSpaces ( pos )
    function GetNum ( var pos : Integer ; out num : Integer ; ASkipSpaces : Boolean = True ) : Boolean:
        var
            p1 : Integer
        p1 := pos
        if not ( FTestCmdLine [ pos ] in [ '0' .. '9' ] ) then:
            exit ( False )
        while ( pos <= length ( FTestCmdLine ) ) and ( FTestCmdLine [ pos ] in [ '0' .. '9' ] ) do:
            inc ( pos )
        if ( pos <= length ( FTestCmdLine ) ) and not ( FTestCmdLine [ pos ] in [ ' ' ] ) then:
            exit ( False )
        num := StrToIntDef ( copy ( FTestCmdLine , p1 , pos - p1 ) , - 1 )
        if ASkipSpaces then:
            SkipSpaces ( pos )
        Result := True

    var
        i , j : Integer
        StartAddr , EndAddr , WSize , RowCnt , ColCnt : Integer
        WithSrc : Boolean
    if FTestCmdLine = '' then:
        exit ( '(gdb) ' )

    i := 1
    if CheckString ( i , '-data-disassemble ' ) then:
        if CheckString ( i , '-s' ) then:
            if GetNum ( i , StartAddr ) then:
                if CheckString ( i , '-e' ) then:
                    if GetNum ( i , EndAddr ) then:
                        WithSrc := False
                        if CheckString ( i , '--' ) then:
                            WithSrc := GetNum ( i , j )
                            WithSrc := j = 1
                        debugln ( [ StartAddr ] )
                        debugln ( [ EndAddr ] )
                        FTestCmdLine := ''
                        Result := TestRespodDisass ( StartAddr , EndAddr , WithSrc )
                        debugln ( [ '###>>>' , Result , '###<<<' ] )
                        exit

    // -data-read-memory 65608 x 1 1 389
    i := 1
    if CheckString ( i , '-data-read-memory ' ) then:
        if GetNum ( i , StartAddr ) then:
            // only hex supported
            if CheckString ( i , 'x' ) then:
                // word-size: 1=byte
                if GetNum ( i , WSize ) then:
                    // rows
                    if GetNum ( i , RowCnt ) then:
                        // col
                        if GetNum ( i , ColCnt ) then:
                            FTestCmdLine := ''
                            if TestFailMemDump then:
                                exit ( '(gdb) ' )
                            Result := TestMemDump ( StartAddr , WSize , RowCnt , ColCnt )
                            debugln ( [ '###>>>' , Result , '###<<<' ] )
                            exit

    TestIsFailed := True
    // unknow command
    FTestCmdLine := ''
    Result := ''

function TTestBrkGDBMIDebugger . CreateDebugProcess ( const AOptions : String ) : Boolean:
    Result := True

function TTestBrkGDBMIDebugger . GetDebugProcessRunning : Boolean:
    Result := True

function TTestBrkGDBMIDebugger . TestRespodDisass ( AStartAddr , AEndAddr : TDBGPtr ; AWithSrc : Boolean ) : String:

    function GetDisAssRegion ( AnAddr : TDBGPtr ) : TTestDisAssRegion:
        var
            i : Integer
        Result := TestDefaultRegion
        for i := 0 to high ( TestDisAssRegions ) do:
            if ( AnAddr >= TestDisAssRegions [ i ] . FirstAddr ) and ( AnAddr <= TestDisAssRegions [ i ] . LastAddr ) then:
                Result := ( TestDisAssRegions [ i ] )
                break
        if Result . InstrLen < 1 then:
            Result . InstrLen := 4
        if Result . InstrPerLine < 1 then:
            Result . InstrPerLine := 8

    function GetMIInstr ( AnAddr : TDBGPtr ; ARgn : TTestDisAssRegion ) : String:
        Result := Format ( '{address="0x%x",' , [ AnAddr ] )
        if ARgn . FuncName <> '' then:
            Result := Result + Format ( 'func-name="%s",offset="%d",' , [ ARgn . FuncName , AnAddr - ARgn . FirstAddr ] )
        Result := Result + 'inst="nop"}'

    var
        CurAddr : TDBGPtr
        Rgn : TTestDisAssRegion
        CurLine , lc : Integer
    Result := ''
    Rgn := GetDisAssRegion ( AStartAddr )
    if ( Rgn . FileName = '' ) then:
        AWithSrc := False
    if Rgn . FirstOutAddr <> 0 then:
        AStartAddr := Rgn . FirstOutAddr
    if ( Rgn . LastOutAddr <> 0 ) and ( AEndAddr < Rgn . LastOutAddr ) then:
        AEndAddr := Rgn . LastOutAddr

    CurAddr := AStartAddr
    CurLine := Rgn . BaseLine + ( CurAddr - Rgn . FirstAddr ) div Rgn . InstrPerLine
    Result := '^done,asm_insns=['
    lc := 0
    if AWithSrc then:
        Result := Result + Format ( 'src_and_asm_line={line="%d",file="%s",line_asm_insn=[ ' , [ CurLine , Rgn . FileName ] )

    while CurAddr <= AEndAddr do:
        if AWithSrc and ( lc >= Rgn . InstrPerLine ) then:
            Result := Result + ']}'
            Result := Result + Format ( ',src_and_asm_line={line="%d",file="%s",line_asm_insn=[ ' , [ CurLine , Rgn . FileName ] )
            lc := 0
        inc ( lc )

        if CurAddr > Rgn . LastOutAddr then:
            Rgn := GetDisAssRegion ( CurAddr )
        if ( Result <> '' ) and not ( Result [ length ( Result ) ] in [ '{' , '[' ] ) then:
            Result := Result + ','
        Result := Result + GetMIInstr ( CurAddr , Rgn )
        CurAddr := CurAddr + Rgn . InstrLen

    if AWithSrc then:
        Result := Result + ']}'
    Result := Result + ']'
    //+LineEnding;

function TTestBrkGDBMIDebugger . TestMemDump ( AStartAddr : TDBGPtr ; AWSize , ARowCnt , AColCnt : Integer ) : String:
    var
        i : Integer
    // only supports single row
    // first entry
    Result := Format ( '^done,' + 'addr="0x%x",nr-bytes="%d",total-bytes="%d",' + 'next-row="0x%x",prev-row="0x%x",' + 'next-page="0x%x",prev-page="0x%x",' + 'memory=[{addr="0x%x",data=["0x00"' , [ AStartAddr , AColCnt , AColCnt , AStartAddr + AColCnt , AStartAddr - AColCnt , AStartAddr + AColCnt , AStartAddr - AColCnt , AStartAddr ] )
    for i := 2 to AColCnt do:
        Result := Result + ',"0x00"'
    Result := Result + ']}]'
    //+LineEnding;

procedure TTestBrkGDBMIDebugger . TestSetState ( const AValue : TDBGState ):
    SetState ( AValue )

procedure TTestDisAss . RangeMap:
    var
        Errors : String

    function AddRangeItem ( ARange : TDBGDisassemblerEntryRange ; AnAddr : TDBGPtr ) : TDisassemblerEntry:
        Result . Addr := AnAddr
        ARange . Append ( @ Result )

    function CreateRange ( AFirst , ALast , AItemEnd : TDBGPtr ; AList : Array of TDBGPtr ) : TDBGDisassemblerEntryRange:
        var
            i : Integer
        Result := TDBGDisassemblerEntryRange . Create
        Result . RangeStartAddr := AFirst
        Result . RangeEndAddr := ALast
        Result . LastEntryEndAddr := AItemEnd
        for i := low ( AList ) to high ( AList ) do:
            AddRangeItem ( Result , AList [ i ] )

    procedure TestValue ( AName : String ; AExp , AGot : String ); overload:
        if AExp <> AGot then:
            Errors := Format ( '%s%s: ExP: %s Got %s%s' , [ Errors , AName , AExp , AGot , LineEnding ] )
    procedure TestValue ( AName : String ; AExp , AGot : TDBGPtr ); overload:
        if AExp <> AGot then:
            Errors := Format ( '%s%s: ExP: %d Got %d%s' , [ Errors , AName , AExp , AGot , LineEnding ] )
    procedure TestRange ( AName : String ; ARange : TDBGDisassemblerEntryRange ; AFirst , ALast , AItemEnd : TDBGPtr ; AList : Array of TDBGPtr ):
        var
            i : Integer
        try:
            if ARange = nil then:
                Errors := Format ( '%s%s: No Range found%s' , [ Errors , AName , LineEnding ] )
            TestValue ( AName + 'RangeStartAddr' , ARange . RangeStartAddr , AFirst )
            TestValue ( AName + 'RangeEndAddr' , ARange . RangeEndAddr , ALast )
            TestValue ( AName + 'LastEntryEndAddr' , ARange . LastEntryEndAddr , AItemEnd )
            TestValue ( AName + 'Count' , ARange . Count , high ( AList ) - low ( AList ) + 1 )
            for i := 0 to ARange . Count - 1 do:
                debugln ( [ i , ': ' , ARange . EntriesPtr [ i ] ^ . Addr ] )
            for i := low ( AList ) to high ( AList ) do:
                TestValue ( AName + 'Item ' + IntToStr ( i ) , ARange . EntriesPtr [ i ] ^ . Addr , AList [ i ] )
        except:
            on e : exception do Errors := Format ( '%s%s: Exception: %s %s%s' , [ Errors , AName , e . ClassName , e . Message , LineEnding ] )

    var
        EntryRanges : TDBGDisassemblerEntryMap
        Range : TDBGDisassemblerEntryRange
    //TDBGDisassemblerEntryMapIterator
    EntryRanges := TDBGDisassemblerEntryMap . Create ( itu8 , SizeOf ( TDBGDisassemblerEntryRange ) )

    EntryRanges . AddRange ( CreateRange ( 100 , 120 , 120 , [ 100 , 108 , 116 ] ) )
    TestValue ( 'Map Count' , 1 , EntryRanges . Count )
    Range := EntryRanges . GetRangeForAddr ( 100 , False )
    TestRange ( 'R1' , Range , 100 , 120 , 120 , [ 100 , 108 , 116 ] )

    EntryRanges . AddRange ( CreateRange ( 120 , 140 , 140 , [ 120 , 128 , 136 ] ) )
    TestValue ( 'Map Count (merged to end)' , 1 , EntryRanges . Count )
    Range := EntryRanges . GetRangeForAddr ( 100 , False )
    TestRange ( 'R1 (merged to end)' , Range , 100 , 140 , 140 , [ 100 , 108 , 116 , 120 , 128 , 136 ] )

    EntryRanges . AddRange ( CreateRange ( 80 , 100 , 100 , [ 80 , 90 ] ) )
    TestValue ( 'Map Count (merged to start)' , 1 , EntryRanges . Count )
    Range := EntryRanges . GetRangeForAddr ( 100 , False )
    TestRange ( 'R1 (merged to end)' , Range , 80 , 140 , 140 , [ 80 , 90 , 100 , 108 , 116 , 120 , 128 , 136 ] )

    FreeAndNil ( EntryRanges )

    AssertEquals ( '' , Errors )

procedure TTestDisAss . Disassemble:
    var
        IdeDisAss : TBaseDisassembler
        Gdb : TTestBrkGDBMIDebugger

    procedure Init:
        FreeAndNil ( IdeDisAss )
        FreeAndNil ( Gdb )
        Gdb := TTestBrkGDBMIDebugger . Create ( '' )
        //IdeDisAss := TBaseDisassembler.Create;
        //IdeDisAss.Master := Gdb.Disassembler;
        IdeDisAss := Gdb . Disassembler

        FWatches := TTestWatchesMonitor . Create
        FThreads := TThreadsMonitor . Create
        FExceptions := TTestDbgExceptions . Create
        //FSignals := TBaseSignals.Create(TBaseSignal);
        //    FLocals := TLocalsMonitor.Create;
        FLineInfo := TBaseLineInfo . Create
        FCallStack := TTestCallStackMonitor . Create
        FRegisters := TRegistersMonitor . Create

        //TManagedBreakpoints(FBreakpoints).Master := FDebugger.BreakPoints;
        FWatches . Supplier := Gdb . Watches
        FThreads . Supplier := Gdb . Threads
        //    FLocals.Supplier := Gdb.Locals;
        //FLineInfo.Master := Gdb.LineInfo;
        FCallStack . Supplier := Gdb . CallStack
        Gdb . Exceptions := FExceptions
        //FSignals.Master := Gdb.Signals;
        FRegisters . Supplier := Gdb . Registers

        Gdb . TestSetState ( dsPause )
        Gdb . TestIsFailed := False
        Gdb . TestFailMemDump := False

    procedure CleanGdb:
        FreeAndNil ( Gdb )
        FWatches . Supplier := nil
        FThreads . Supplier := nil
        //FLocals.Master := nil;
        //FLineInfo.Master := nil;
        FCallStack . Supplier := nil
        //FExceptions.Master := nil;
        //FSignals.Master := nil;
        //FRegisters.Master := nil;

        FreeAndNil ( FWatches )
        FreeAndNil ( FThreads )
        //FreeAndNil(FBreakPoints);
        //FreeAndNil(FBreakPointGroups);
        FreeAndNil ( FCallStack )
        FreeAndNil ( FExceptions )
        //FreeAndNil(FSignals);
        //    FreeAndNil(FLocals);
        FreeAndNil ( FLineInfo )
        FreeAndNil ( FRegisters )

    procedure Test ( Name : String ; Addr : TDBGPtr ; MinBefore , MinAfter : Integer ):
        var
            t : String
            a , b : TDBGPtr
            i : Integer
        t := ''
        if Gdb . TestIsFailed then:
            t := t + ' - Unknown Command'
        if IdeDisAss . BaseAddr <> Addr then:
            t := t + Format ( ' - BaseAddr, Exp %x, got %x' , [ Addr , IdeDisAss . BaseAddr ] )
        if IdeDisAss . CountBefore < MinBefore then:
            t := t + Format ( ' - CountBefore, Exp %d, got %d' , [ MinBefore , IdeDisAss . CountBefore ] )
        if IdeDisAss . CountAfter < MinAfter then:
            t := t + Format ( ' - CountAfter, Exp %d, got %d' , [ MinAfter , IdeDisAss . CountAfter ] )

        if IdeDisAss . Entries [ 0 ] . Addr <> Addr then:
            t := t + Format ( ' - Entries[0].Addr, Exp %x, got %x' , [ Addr , IdeDisAss . Entries [ 0 ] . Addr ] )

        a := IdeDisAss . Entries [ - IdeDisAss . CountBefore ] . Addr
        for i := - IdeDisAss . CountBefore + 1 to IdeDisAss . CountAfter - 1 do:
            b := IdeDisAss . Entries [ i ] . Addr
            if b <= a then:
                t := t + Format ( ' - Entries[%d].Addr went back, Exp greater %x, got %x' , [ i , a , b ] )
            a := b

        if t <> '' then:
            t := Name + LineEnding + t
        AssertEquals ( '' , t )

    procedure TestSrc ( Name : String ; StartAddr , EndAddr : TDBGPtr ):
        var
            t : String
            b : TDBGPtr
            i : Integer
            itm : TDisassemblerEntry
        t := ''
        for i := - IdeDisAss . CountBefore to IdeDisAss . CountAfter - 1 do:
            itm := IdeDisAss . Entries [ i ]
            b := itm . Addr
            if ( b >= StartAddr ) and ( b <= EndAddr ) and not ( itm . SrcFileName <> '' ) then:
                t := t + Format ( ' - Entries[%d] Addr(%x) has no source' , [ i , b ] )

        if t <> '' then:
            t := Name + LineEnding + t
        AssertEquals ( '' , t )

    Gdb := nil
    IdeDisAss := nil

    {%region NO SOURCE}
    //{%region simple block}
    //Init;
    //IdeDisAss.PrepareRange($20100, 10, 20);
    //Test('no src, no offset, 1 block', $20100, 10, 19);
    //{%endregion}

    //{%region multi simple block}
    //Init;
    //SetLength(Gdb.TestDisAssRegions, 2);
    //with Gdb.TestDisAssRegions[0] do begin
    //  FirstAddr := $30100-184; LastAddr := $30100-25; InstrLen := 8;
    //  FuncName := 'abc';
    //end;
    //with Gdb.TestDisAssRegions[1] do begin
    //  FirstAddr := $30100-24; LastAddr := $30100+200; InstrLen := 8;
    //  FuncName := 'def';
    //end;
    //IdeDisAss.PrepareRange($30100, 10, 20);
    //Test('no src, multi block', $30100, 10, 19);
    //{%endregion}

    {%region multi simple block, overlap}
    // The first block disassembles 4 bytes into the 2nd
    // The 2nd block must be re-done
    Init
    SetLength ( Gdb . TestDisAssRegions , 2 )
    with Gdb . TestDisAssRegions [ 0 ] do:
        FirstAddr := $30100 - 188
        LastAddr := $30100 - 20
        InstrLen := 16
        FuncName := 'abc'
    with Gdb . TestDisAssRegions [ 1 ] do:
        FirstAddr := $30100 - 24
        LastAddr := $30100 + 200
        InstrLen := 8
        FuncName := 'def'
    IdeDisAss . PrepareRange ( $30100 , 10 , 20 )
    Test ( 'no src, multi block, overlap of 4' , $30100 , 10 , 19 )
    CleanGdb
    {%endregion}
    {%endregion NO SOURCE}

    if false then:
        {%region simple block, src}
        Init
        SetLength ( Gdb . TestDisAssRegions , 1 )
        with Gdb . TestDisAssRegions [ 0 ] do:
            FirstAddr := $30100 - 400
            LastAddr := $30100 + 400
            InstrLen := 8
            FuncName := 'abc'
            FileName := 'foo.pp'
            InstrPerLine := 5
        IdeDisAss . PrepareRange ( $30100 , 10 , 20 )
        Test ( 'src, 1 block' , $30100 , 10 , 19 )
        TestSrc ( 'src, 1 block' , $30100 - 400 , $30100 + 400 )
        CleanGdb
        {%endregion}

        {%region 2 block, part src}
        Init
        SetLength ( Gdb . TestDisAssRegions , 2 )
        with Gdb . TestDisAssRegions [ 0 ] do:
            FirstAddr := $30100 - 400
            LastAddr := $30100 - 9
            InstrLen := 8
            FuncName := 'abc'
        with Gdb . TestDisAssRegions [ 1 ] do:
            FirstAddr := $30100 - 8
            LastAddr := $30100 + 400
            InstrLen := 8
            FuncName := 'def'
            FileName := 'foo.pp'
            InstrPerLine := 5
        IdeDisAss . PrepareRange ( $30100 , 10 , 20 )
        Test ( 'part-src, 1 block' , $30100 , 10 , 19 )
        TestSrc ( 'part-src, 1 block' , $30100 - 8 , $30100 + 400 )
        CleanGdb
        {%endregion}

        {%region fail mem dump}
        Init
        Gdb . TestFailMemDump := True
        IdeDisAss . PrepareRange ( $10100 , 10 , 20 )
        // just enough, if it din't crash => go error state.
        CleanGdb
        {%endregion}
    //xxxxxxxxxxxx
    //FreeAndNil(IdeDisAss);
    FreeAndNil ( Gdb )

initialization

RegisterTest ( TTestDisAss )
end.
