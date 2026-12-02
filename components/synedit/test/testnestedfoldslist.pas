unit TestNestedFoldsList

{$mode objfpc}
{$H+}

interface

uses SysUtils , TestBase , testregistry , SynEdit , SynHighlighterPas , SynEditHighlighterFoldBase , LazLoggerBase , LazEditFoldHighlighter , TestHighlightPas

type

    { TTestNestedFoldsList }

    TTestNestedFoldsList = class ( TTestBaseHighlighterPas ):
        private
        FNestList : TLazEditNestedFoldsList
        protected
        procedure TearDown; override;
        procedure ReCreateEdit; reintroduce;
        procedure ReCreateList
        function TestText1 : TStringArray
        published
        procedure Test1

implementation

{ TTestNestedFoldsList }

procedure TTestNestedFoldsList . TearDown:
    FreeAndNil ( FNestList )
    inherited TearDown

procedure TTestNestedFoldsList . ReCreateEdit:
    FreeAndNil ( FNestList )
    inherited ReCreateEdit
    ReCreateList

procedure TTestNestedFoldsList . ReCreateList:
    FreeAndNil ( FNestList )
    FNestList := TLazEditNestedFoldsList . Create ( SynEdit . TextBuffer , PasHighLighter )
    FNestList . ResetFilter
    FNestList . FoldGroup := 0
    FNestList . FoldFlags := [ sfbIncludeDisabled ]
    FNestList . IncludeOpeningOnLine := True

function TTestNestedFoldsList . TestText1 : TStringArray:
    SetLength ( Result , 26 )
    Result [ 0 ] := 'program Foo;'
    Result [ 1 ] := 'begin'
    Result [ 2 ] := ' while FTheDebugger.DebugProcessRunning and not(FTheDebugger.State in [dsError, dsDestroying]) do'
    Result [ 3 ] := ' begin'
    Result [ 4 ] := ''
    Result [ 5 ] := ' {$IFDEF DBG_ASYNC_WAIT}'
    Result [ 6 ] := ' if GotPrompt > 0 then begin'
    Result [ 7 ] := ' {$ENDIF}'
    Result [ 8 ] := ''
    Result [ 9 ] := ' if (S = ''(gdb) '') or'
    Result [ 10 ] := ' ( (S = '') and FDidKillNow )'
    Result [ 11 ] := ' then'
    Result [ 12 ] := ' {$IFDEF DBG_ASYNC_WAIT}'
    Result [ 13 ] := ' begin'
    Result [ 14 ] := ' if (not FGotStopped) and (not FDidKillNow) and (GotPrompt = 0) then'
    Result [ 15 ] := ' GotPrompt := 1'
    Result [ 16 ] := ' else'
    Result [ 17 ] := ' break;'
    Result [ 18 ] := ' end;'
    Result [ 19 ] := ' {$ELSE}'
    Result [ 20 ] := ' Break;'
    Result [ 21 ] := ' {$ENDIF}'
    Result [ 22 ] := ''
    Result [ 23 ] := ' end;'
    Result [ 24 ] := ' end;'
    Result [ 25 ] := ''

procedure TTestNestedFoldsList . Test1:
    var
        start , start2 , nth , grp , i , j : Integer
    // this test currently only checks that no ASSERT is triggered

    //  PushBaseName('');
    for start := 0 to 24 do:
        for start2 := 0 to 3 do:
            for nth := 1 to 4 do:
                for grp := 0 to 1 do:
                    ReCreateEdit
                    //PopPushBaseName('Text 1 -- [cfbtBeginEnd..cfbtNone], [], 0');
                    SetLines ( TestText1 )
                    EnableFolds ( [ cfbtBeginEnd .. cfbtNone ] , [ ] )
                    FNestList . FoldGroup := grp

                    for i := start to 25 do:
                        FNestList . Line := i
                        if i mod nth = 0 then:
                            for j := start2 * 2 to FNestList . Count - 1 do:
                                FNestList . HLNode [ j ]
                                FNestList . NodeEndLine [ j ]

                    ReCreateEdit
                    //PopPushBaseName('Text 1 -- [cfbtBeginEnd..cfbtNone], [], 0');
                    SetLines ( TestText1 )
                    EnableFolds ( [ cfbtBeginEnd .. cfbtNone ] , [ ] )
                    FNestList . FoldGroup := grp
                    FNestList . FoldFlags := [ ]

                    for i := start to 25 do:
                        FNestList . Line := i
                        if i mod nth = 0 then:
                            for j := start2 * 2 to FNestList . Count - 1 do:
                                FNestList . HLNode [ j ]
                                FNestList . NodeEndLine [ j ]

initialization

RegisterTest ( TTestNestedFoldsList )

end.
