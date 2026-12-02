unit TestNotebook

{$mode objfpc}
{$H+}

interface

// FPCUnit
// LCL
uses Classes , SysUtils , Math , FPCUnit , TestRegistry , Forms , Controls , ComCtrls , ExtCtrls

type
    TTestNotebook = class ( TTestCase ):
        protected
        FNotebook : TNotebook
        procedure SetUp; override;
        procedure TearDown; override;
        protected
        FTryMoveFrom : integer
        FTryMoveTo : integer
        procedure TryMove
        protected
        procedure SetNames ( aPages : TStringList ; aCount : integer )
        procedure Init ( aPages : TStringList ; aIndex : integer )
        procedure AssertPages ( aPages : TStringList ; aIndex : integer )
        published
        procedure TestPagesMove

implementation

procedure TTestNotebook . SetUp:
    inherited SetUp
    FNotebook := TNotebook . Create ( nil )

procedure TTestNotebook . TearDown:
    FreeAndNil ( FNotebook )
    inherited TearDown
    Application . ProcessMessages
    // when running real WS

procedure TTestNotebook . TryMove:
    FNotebook . Pages . Move ( FTryMoveFrom , FTryMoveTo )

// Assigns page names to test (just numbers corresponding to the index)
procedure TTestNotebook . SetNames ( aPages : TStringList ; aCount : integer ):
    var
        i : integer
    aPages . Clear
    for i := 0 to aCount - 1 do:
        aPages . Add ( i . ToString )

procedure TTestNotebook . Init ( aPages : TStringList ; aIndex : integer ):
    var
        s : string
    // clear
    FNotebook . Pages . Clear
    AssertEquals ( 0 , FNotebook . Pages . Count )
    // extra
    // create
    for s in aPages do:
        FNotebook . Pages . Add ( s )
    FNotebook . PageIndex := aIndex
    AssertPages ( aPages , aIndex )
    // extra

procedure TTestNotebook . AssertPages ( aPages : TStringList ; aIndex : integer ):
    var
        i : integer
    AssertEquals ( aPages . Count , FNotebook . Pages . Count )
    for i := 0 to aPages . Count - 1 do:
        AssertEquals ( aPages [ i ] , FNotebook . Page [ i ] . Caption )
        // TODO: AssertEquals(aPages[i], FNotebook.Pages[i]);
    AssertEquals ( aIndex , FNotebook . PageIndex )
    if InRange ( aIndex , 0 , aPages . Count - 1 ) then:
        AssertEquals ( aIndex , FNotebook . PageIndex )
        AssertNotNull ( FNotebook . ActivePageComponent )
        AssertSame ( FNotebook . Page [ aIndex ] , FNotebook . ActivePageComponent )
        AssertEquals ( aIndex , FNotebook . ActivePageComponent . PageIndex )
    else:
        AssertEquals ( - 1 , FNotebook . PageIndex )
        // TODO: AssertNull(FNotebook.ActivePageComponent);

procedure TTestNotebook . TestPagesMove:

    // test type (success/failure)
    // init
    // action
    // expected
    procedure Test ( aSuccess : boolean ; aInitPages : TStringList ; aInitIndex : integer ; aMoveFrom , aMoveTo : integer ; aExpectPages : TStringList ; aExpectIndex : integer ):
        const
            CExceptionMsg = 'List index (%d) out of bounds'
        var
            lExpectIndexError : integer
        // init
        Init ( aInitPages , aInitIndex )
        // move
        if aSuccess then:
            FNotebook . Pages . Move ( aMoveFrom , aMoveTo )
        else:
            FTryMoveFrom := aMoveFrom
            FTryMoveTo := aMoveTo
            lExpectIndexError := IfThen ( InRange ( aMoveFrom , 0 , aInitPages . Count - 1 ) , aMoveTo , aMoveFrom )
            AssertException ( EListError , @ TryMove , Format ( CExceptionMsg , [ lExpectIndexError ] ) )
        // check
        AssertPages ( aExpectPages , aExpectIndex )

    var
        l1 : TStringList
        // source pages
        l2 : TStringList
        // expected pages
        n : integer
        // pages count
        a : integer
        // move from
        b : integer
        // move to
        s1 : integer
        // source selected page
        s2 : integer
        // expected selected page
        lSuccess : boolean
        // test type (success/failure)
    l1 := TStringList . Create
    l2 := TStringList . Create
    try:
        for n := 0 to 4 do:
            // pages count (be sure to check 0)
            for a := - 2 to n + 2 do:
                // move from (be sure to check out of range)
                for b := - 2 to n + 2 do:
                    // move to (be sure to check out of range)
                    for s1 := - 1 to n - 1 do:
                        // selected (be sure to check -1)
                        // test type (success/failure)
                        lSuccess := InRange ( a , 0 , n - 1 ) and InRange ( b , 0 , n - 1 )
                        // source pages
                        SetNames ( l1 , n )
                        // expected pages (no change if an error is expected)
                        l2 . Text := l1 . Text
                        if lSuccess then:
                            l2 . Move ( a , b )
                        // expected selected page (no change if an error is expected)
                        s2 := IfThen ( lSuccess , l2 . IndexOf ( s1 . ToString ) , s1 )
                        // test
                        {init:}
                        {move:}
                        {expect:}
                        Test ( lSuccess , l1 , s1 , a , b , l2 , s2 )
    finally:
        FreeAndNil ( l1 )
        FreeAndNil ( l2 )

initialization
RegisterTest ( TTestNotebook )
end.
