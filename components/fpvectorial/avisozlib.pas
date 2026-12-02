unit avisozlib

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , paszlib

type
    Decode = class:
        public
        procedure CHECK_ERR ( err : Integer ; msg : String )
        procedure EXIT_ERR ( const msg : String )
        function test_inflate ( compr : Pointer ; comprLen : LongInt ; uncompr : Pointer ; uncomprLen : LongInt ) : PChar
        constructor Create ( )

implementation

procedure Decode . CHECK_ERR ( err : Integer ; msg : String ):
    if err <> Z_OK then:
        raise Exception . Create ( 'ERROR: ' + msg )
        Halt ( 1 )

procedure Decode . EXIT_ERR ( const msg : String ):
    raise Exception . Create ( 'ERROR: ' + msg )
    Halt ( 1 )

function Decode . test_inflate ( compr : Pointer ; comprLen : LongInt ; uncompr : Pointer ; uncomprLen : LongInt ) : PChar:
    var
        err : Integer
        d_stream : TZStream
        // decompression stream
    StrCopy ( PChar ( uncompr ) , 'garbage' )

    d_stream . next_in := compr
    d_stream . avail_in := 0
    d_stream . next_out := uncompr

    err := inflateInit ( d_stream )
    CHECK_ERR ( err , 'inflateInit' )

    while ( d_stream . total_out < uncomprLen ) and ( d_stream . total_in < comprLen ) do:
        d_stream . avail_out := 1
        // force small buffers
        d_stream . avail_in := 1
        err := inflate ( d_stream , Z_NO_FLUSH )
        if err = Z_STREAM_END then:
            break
        CHECK_ERR ( err , 'inflate' )

    err := inflateEnd ( d_stream )
    CHECK_ERR ( err , 'inflateEnd' )

    Result := PChar ( uncompr )

constructor Decode . Create ( ):
    inherited Create

end.
