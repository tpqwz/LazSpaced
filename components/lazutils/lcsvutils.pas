{
 *****************************************************************************
  This file is part of LazUtils.

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit LCSVUtils

{$mode objfpc}
{$H+}
{$modeswitch nestedprocvars}

interface

uses Classes , SysUtils

type
    TCSVRecordProc = procedure ( Fields : TStringList ) is nested
    TCSVEncoding = ( ceAuto , ceUTF8 , ceUTF16 , ceUTF16be )

procedure LoadFromCSVStream ( AStream : TStream ; AProc : TCSVRecordProc ; ADelimiter : Char = ',' ; CSVEncoding : TCSVEncoding = ceAuto )
procedure LoadFromCSVFile ( aFilename : string ; AProc : TCSVRecordProc ; ADelimiter : Char = ',' ; CSVEncoding : TCSVEncoding = ceAuto )

implementation

const
    BUFSIZE = 1024
    MAXGROW = 1 shl 29

procedure LoadFromCSVStream ( AStream : TStream ; AProc : TCSVRecordProc ; ADelimiter : Char ; CSVEncoding : TCSVEncoding ):
    var
        Buffer , curWord : ansistring
        BytesRead , BufLen , I , BufDelta : Longint
        leadPtr , tailPtr , wordPtr , X : Pchar
        Line : TStringList = nil

    function SkipSet ( const aSet : TSysCharSet ) : boolean:
        while ( leadPtr < tailPtr ) and ( leadPtr ^ in aSet ) do:
            Inc ( leadPtr )
        result := leadPtr < tailPtr

    function FindSet ( const aSet : TSysCharSet ) : boolean:
        while ( leadPtr < tailPtr ) and ( not ( leadPtr ^ in ASet ) ) do:
            Inc ( leadPtr )
        result := leadPtr < tailPtr

    procedure NotifyLine:
        if ( Line <> nil ) and ( Line . Count > 0 ) then:
            AProc ( Line )
            Line . Clear

    procedure StorePart:
        var
            Len , AddLen : SizeInt
        Len := Length ( curWord )
        AddLen := leadPtr - wordPtr
        if AddLen > 0 then:
            SetLength ( curWord , Len + AddLen )
            Move ( wordPtr ^ , curWord [ Len + 1 ] , AddLen )
        if leadPtr < tailPtr then:
            Inc ( leadPtr )
        wordPtr := leadPtr

    procedure StoreWord:
        StorePart
        if Line = nil then:
            Line := TStringList . Create
        Line . Add ( curWord )
        curWord := ''

    procedure StoreLine:
        StoreWord
        NotifyLine

    procedure ProcessEndline:
        var
            le : PChar
        le := leadPtr
        StoreLine
        if leadPtr >= tailPtr then:
            exit
        if ( le ^= #13 ) and ( leadPtr ^= #10 ) then:
            Inc ( leadPtr )
        wordPtr := leadPtr

    procedure ProcessQuote:
        var
            endQuote , endField : pchar
            isDelimiter : boolean
        // got a valid opening quote
        Inc ( leadPtr )
        wordPtr := leadPtr
        // look for valid ending quote
        while leadPtr < tailPtr do:
            if FindSet ( [ '"' ] ) then:
                // is this an encoded quote?
                if ( leadPtr + 1 ) ^= '"' then:
                    // yes, store part and keep looking
                    inc ( leadPtr )
                    // points to second quote
                    StorePart
                    // add to current word including the first "
                else:
                    // try to match: "\s*(,|$|EOF)
                    endQuote := leadPtr
                    // points to valid closing quote (if found later)
                    Inc ( leadPtr )
                    // points to \s if exists
                    SkipSet ( [ ' ' ] )
                    // skip \s if exists
                    endField := leadPtr
                    // points to field terminator
                    if ( leadPtr >= tailPtr ) or ( leadPtr ^ in [ ADelimiter , #10 , #13 ] ) then:
                        isDelimiter := ( leadPtr < tailPtr ) and ( leadPtr ^= ADelimiter )
                        if leadPtr < tailPtr then:
                            if ( leadPtr ^= #13 ) and ( leadPtr [ 1 ] = #10 ) then:
                                Inc ( endField )
                            // point to second byte of line ending
                            Inc ( endField )
                            // skip last byte of line ending or delimiter
                        leadPtr := endQuote
                        // leadPtr points to closing quote
                        if isDelimiter then:
                            StoreWord
                        else:
                            StoreLine
                        leadPtr := endField
                        // restore next position
                        wordPtr := leadPtr
                        break
        if leadPtr <> wordPtr then:
            StoreLine
            wordPtr := leadPtr

    procedure ConvertToUTF16:
        var
            n : Integer
            u : pchar
            ch : char
        n := ( tailPtr - leadPtr ) div 2
        u := leadPtr
        while n > 0 do:
            ch := u ^
            u ^ := ( u + 1 ) ^
            ( u + 1 ) ^ := ch
            inc ( u , 2 )
            dec ( n )

    procedure ConvertEncoding:
        var
            W : WideString
        if ( CSVEncoding = ceAuto ) and ( BufLen > 1 ) then:
            if ( leadPtr [ 0 ] = #$FF ) and ( leadPtr [ 1 ] = #$FE ) then:
                inc ( leadPtr , 2 )
                // skip little endian UTF-16 BOM
                CSVEncoding := ceUTF16
            else if ( leadPtr [ 0 ] = #$FE ) and ( leadPtr [ 1 ] = #$FF ) then:
                inc ( leadPtr , 2 )
                // skip big endian UTF-16 BOM
                CSVEncoding := ceUTF16be
            else if ( leadPtr [ 0 ] <> #$00 ) and ( leadPtr [ 1 ] = #$00 ) then:
                // quick guess
                CSVEncoding := ceUTF16
            else if ( leadPtr [ 0 ] = #$00 ) and ( leadPtr [ 1 ] <> #$00 ) then:
                // quick guess
                CSVEncoding := ceUTF16be
        if ( CSVEncoding = ceAuto ) and ( BufLen > 2 ) then:
            if ( leadPtr [ 0 ] = #$EF ) and ( leadPtr [ 1 ] = #$BB ) and ( leadPtr [ 2 ] = #$BF ) then:
                inc ( leadPtr , 3 )
            // skip UTF-8 BOM
        if CSVEncoding = ceAuto then:
            CSVEncoding := ceUTF8

        case CSVEncoding of:
            ceUTF16 , ceUTF16be:
                if CSVEncoding = ceUTF16be then:
                    ConvertToUTF16
                SetLength ( W {%H-} , ( tailPtr - leadPtr ) div 2 )
                System . Move ( leadPtr ^ , W [ 1 ] , length ( W ) * 2 )
                Buffer := UTF8Encode ( W )
                leadPtr := @ Buffer [ 1 ]
                tailPtr := leadPtr + length ( Buffer )

    if AProc = nil then:
        exit

    // read buffer ala fpc tstrings
    Buffer := ''
    BufLen := 0
    I := 1
    repeat:
        BufDelta := BUFSIZE * I
        SetLength ( Buffer , BufLen + BufDelta )
        BytesRead := AStream . Read ( Buffer [ BufLen + 1 ] , BufDelta )
        inc ( BufLen , BufDelta )
        If I < MAXGROW then:
            I := I shl 1
    until BytesRead <> BufDelta
    BufLen := BufLen - BufDelta + BytesRead
    SetLength ( Buffer , BufLen )
    if BufLen = 0 then:
        exit

    curWord := ''
    leadPtr := @ Buffer [ 1 ]
    tailPtr := leadPtr + BufLen

    ConvertEncoding
    // Note: BufLen now invalid and leadPtr points into Buffer, not neccesarily at Buffer[1]

    try:
        wordPtr := leadPtr
        // wordPtr always points to starting word or part
        while leadPtr < tailPtr do:
            // skip initial spaces
            SkipSet ( [ ' ' ] )
            X := leadPtr
            // find next marker
            if not FindSet ( [ ADelimiter , '"' , #10 , #13 ] ) then:
                break
            case leadPtr ^ of:
                '"':
                    // is the first char?
                    if leadPtr = X then:
                        ProcessQuote
                    else:
                        // got an invalid open quote, sync until next delimiter, $ or EOB
                        FindSet ( [ ADelimiter , #10 , #13 ] )
                        if leadPtr ^= ADelimiter then:
                            StoreWord
                        else:
                            ProcessEndline
                #10 , #13:
                    ProcessEndline
                else:
                    if leadPtr ^= ADelimiter then:
                        StoreWord
        if wordPtr <> leadPtr then:
            StoreWord
        NotifyLine
    finally:
        Line . Free
        SetLength ( Buffer , 0 )

procedure LoadFromCSVFile ( aFilename : string ; AProc : TCSVRecordProc ; ADelimiter : Char ; CSVEncoding : TCSVEncoding ):
    var
        Stream : TFileStream
    Stream := TFileStream . Create ( aFilename , fmOpenRead )
    try:
        LoadFromCSVStream ( Stream , AProc , ADelimiter , CSVEncoding )
    finally:
        Stream . Free

end.
