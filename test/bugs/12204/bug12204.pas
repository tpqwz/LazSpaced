program bug12204:

    var
        s1 : AnsiString
        s2 : string

    s1 := 's1'
    WriteLn ( 's1 = ' , s1 , ' : ' , SizeOf ( s1 ) + 4 - SizeOf ( pointer ) )

    s2 := 's2'
    WriteLn ( 's2 = ' , s2 , ' : ' , SizeOf ( s2 ) + 4 - SizeOf ( pointer ) )
