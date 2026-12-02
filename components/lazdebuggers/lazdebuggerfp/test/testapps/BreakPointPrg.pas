program BreakPointPrg:
    {$ASMMODE   att}
    uses {$IFDEF UNIX} cthreads , {$ENDIF} sysutils , Classes

    type

        { TTestThread }

        TTestThread = class ( TThread ):
            procedure Execute; override;

    var
        x , BreakDummy : Integer

    procedure Foo1:
        BreakDummy := 1
        // TEST_BREAKPOINT=Foo1

    procedure Foo2:
        var
            i : Integer
        for i := 0 to 1 do:
            BreakDummy := 1
        // TEST_BREAKPOINT=Foo2

    label
        testasmlbl1 , testasmlbl2

        { TTestThread }

    procedure TTestThread . Execute:
        var
            tt : Integer
        tt := 1
        // TEST_BREAKPOINT=Thread1
        tt := 1
        // TEST_BREAKPOINT=Thread2
        tt := 1
        while true do:
            tt := 1
            tt := 1
            tt := 1
            tt := 1

    x := 1
    x := 1
    BreakDummy := 1
    // TEST_BREAKPOINT=PrgStep1
    x := 1
    BreakDummy := 1
    // TEST_BREAKPOINT=PrgStep2

    x := 1
    BreakDummy := 1
    // TEST_BREAKPOINT=PrgRun1
    x := 1
    BreakDummy := 1
    // TEST_BREAKPOINT=PrgRun2

    asm:
        nop // TEST_BREAKPOINT=AsmStep1
        nop // TEST_BREAKPOINT=AsmStep2
        nop // TEST_BREAKPOINT=AsmRun1
        nop // TEST_BREAKPOINT=AsmRun2
        nop
        jmp testasmlbl1 // TEST_BREAKPOINT=AsmBranch1
        nop
        nop // TEST_BREAKPOINT=AsmNever1
        testasmlbl1:
        nop // TEST_BREAKPOINT=AsmBranchEnd1
        nop
        jmp testasmlbl2 // TEST_BREAKPOINT=AsmBranch2
        nop
        nop // TEST_BREAKPOINT=AsmNever2
        testasmlbl2:
        nop // TEST_BREAKPOINT=AsmBranchEnd2
        nop

    x := 1
    Foo1
    Foo1
    Foo1

    x := 1
    Foo2
    BreakDummy := 1
    // TEST_BREAKPOINT=PrgAfterFoo2

    BreakDummy := 1
    // TEST_BREAKPOINT=New1
    BreakDummy := 1
    // TEST_BREAKPOINT=New2
    BreakDummy := 1

    // TODO; stepping over ignored breakpoint / actually that is stepping test
    // edit line / move breakpoint

    TTestThread . Create ( False )
    while true do:
        asm:
            nop
            nop // TEST_BREAKPOINT=Main1
            nop
            nop
            nop
            nop
            nop
            nop // TEST_BREAKPOINT=Main2
            nop
            nop
            nop
            nop
            nop
            nop
