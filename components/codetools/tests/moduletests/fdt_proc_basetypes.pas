unit fdt_proc_basetypes

{$mode objfpc}
{$H+}

interface

{#boolean}
procedure DoIt ( p : boolean ); external;
{#byte}
procedure DoIt ( p : byte ); external;
{#shortint}
procedure DoIt ( p : shortint ); external;
{#word}
procedure DoIt ( p : word ); external;
{#smallint}
procedure DoIt ( p : smallint ); external;
{#cardinal}
procedure DoIt ( p : cardinal ); external;
{#longint}
procedure DoIt ( p : longint ); external;
{#qword}
procedure DoIt ( p : qword ); external;
{#int64}
procedure DoIt ( p : int64 ); external;
{#single}
procedure DoIt ( p : single ); external;
{#double}
procedure DoIt ( p : double ); external;
{#char}
procedure DoIt ( p : char ); external;
{#string}
procedure DoIt ( p : string ); external;
{#widechar}
procedure DoIt ( p : widechar ); external;
{#unicodestring}
procedure DoIt ( p : unicodestring ); external;
{#widestring}
procedure DoIt ( p : widestring ); external;
{#rawbytestring}
procedure DoIt ( p : rawbytestring ); external;
{#pointer}
procedure DoIt ( p : pointer ); external;
{#boolean8}
procedure DoIt ( b : boolean8 ); external;
{#bytebool}
procedure DoIt ( b : bytebool ); external;
implementation

var
    bo : boolean
    by : byte
    shi : shortint
    w : word
    smi : smallint
    ca : cardinal
    l : longint
    qw : qword
    i64 : int64
    si : single
    d : double
    ch : char
    st : string
    wc : widechar
    ws : widestring
    us : unicodestring
    rs : rawbytestring
    p : pointer
    b8 : boolean8
    bb : bytebool
initialization
{@boolean}
DoIt ( bo )
{@byte}
DoIt ( by )
{@shortint}
DoIt ( shi )
{@word}
DoIt ( w )
{@smallint}
DoIt ( smi )
{@cardinal}
DoIt ( ca )
{@longint}
DoIt ( l )
{@qword}
DoIt ( qw )
{@int64}
DoIt ( i64 )
{@single}
DoIt ( si )
{@double}
DoIt ( d )
{@char}
DoIt ( ch )
{ TODO @string}
DoIt ( st )
{@widechar}
DoIt ( wc )
{@widestring}
DoIt ( ws )
{@unicodestring}
DoIt ( us )
{@rawbytestring}
DoIt ( rs )
{@pointer}
DoIt ( p )
{@boolean8}
DoIt ( b8 )
{@bytebool}
DoIt ( bb )
end.
