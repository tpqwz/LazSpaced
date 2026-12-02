unit tcTests

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , fpcunit , testutils , testregistry

type
    Suite1 = class ( TTestCase ):
        published
        procedure Test1
        procedure Test2

    { Suite2 }

    Suite2 = class ( TTestCase ):
        published
        procedure Test1
        procedure Test2
        procedure Test3

implementation

{ Suite2 }

procedure Suite2 . Test1:
    Fail ( 'Test 1 fails' )

procedure Suite2 . Test2:
    AssertTrue ( 'Test 2 OK' , True )

procedure Suite2 . Test3:
    Raise Exception . Create ( 'test 3 errors' )

procedure Suite1 . Test1:
    Fail ( 'Test 1 fails' )

procedure Suite1 . Test2:
    AssertTrue ( 'Test 2 OK' , True )

initialization
RegisterTests ( [ Suite1 , Suite2 ] )
end.
