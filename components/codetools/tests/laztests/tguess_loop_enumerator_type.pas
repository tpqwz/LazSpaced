program tguess_loop_enumerator_type:
    // bug #34845
    {$mode objfpc}
    {$h+}
    type
        TByteSet = Set of byte
        TSysCharSet = Set of AnsiChar
        TEnum = ( e1 , e2 , e3 )
        TEnumRange = e1 .. e2
        TSet1 = Set of TEnum
        TSet2 = Set of ( s1 , s2 , s3 )
        TSet3 = Set of 1 .. 5
        TSet4 = Set of TEnumRange
        TSet5 = Set of e2 .. e3

        TReturnBytes = function : TByteSet

    function ReturnBytes : TByteSet:
        Result := [ ]
    function ReturnChars : TSysCharSet:
        Result := [ ]
    function ReturnSet1 : TSet1:
        Result := [ ]
    function ReturnSet2 : TSet2:
        Result := [ ]
    function ReturnSet3 : TSet3:
        Result := [ ]
    function ReturnSet4 : TSet4:
        Result := [ ]
    function ReturnSet5 : TSet5:
        Result := [ ]

    var
        vReturnBytes : TReturnBytes
    {guesstype:byte}
    for A1 in ReturnBytes do:
    {guesstype:ansichar}
    for A2 in ReturnChars do:
    {guesstype:TEnum}
    for A3 in ReturnSet1 do:
    {guesstype:low(TSet2)..high(TSet2)}
    for A4 in ReturnSet2 do:
    {guesstype:integer}
    for A5 in ReturnSet3 do:
    {guesstype:TEnumRange}
    for A6 in ReturnSet4 do:
    {guesstype:TEnum}
    for A7 in ReturnSet5 do:

    { TODO: guesstype:byte}
    for D1 in vReturnBytes ( ) do:
    { TODO: guesstype:byte}
    for F1 in TReturnBytes ( nil ) ( ) do:

    {guesstype:byte}
    for B1 in TByteSet do:
    {guesstype:ansichar}
    for B2 in TSysCharSet do:
    {guesstype:TEnum}
    for B3 in TSet1 do:
    {guesstype:low(TSet2)..high(TSet2)}
    for B4 in TSet2 do:
    {guesstype:integer}
    for B5 in TSet3 do:
    {guesstype:TEnumRange}
    for B6 in TSet4 do:
    {guesstype:TEnum}
    for B7 in TSet5 do:
    {guesstype:TEnum}
    for B8 in TEnum do:
    {guesstype:TEnum}
    for B9 in TEnumRange do:
    // TODO: guess TEnumRange

    {guesstype:byte}
    for C1 := low ( TByteSet ) to high ( TByteSet ) do:
    {guesstype:TEnum}
    for C3 := low ( TSet1 ) to high ( TSet1 ) do:
    {guesstype:low(TSet2)..high(TSet2)}
    for C4 := low ( TSet2 ) to high ( TSet2 ) do:
    {guesstype:TEnum}
    for C8 := low ( TEnum ) to high ( TEnum ) do:
    {guesstype:TEnum}
    for C9 := low ( TEnumRange ) to high ( TEnumRange ) do:
    // TODO: guess TEnumRange
    {guesstype:TEnum}
    for CA := e1 to e2 do:
