unit lazddsqlutils

{$mode ObjFPC}
{$H+}

interface

uses Classes , SysUtils

type
    TQuoteOption = ( qoAddLineBreak , qoAddConst , qoTStringsAdd )
    TQuoteOptions = Set of TQuoteOption

procedure UnquoteSQL ( Src , Dest : TStrings )
procedure QuoteSQL ( Src , Dest : TStrings ; Options : TQuoteOptions ; Const aConstName : string = '' )

implementation

procedure TStringsAddQuoteSQL ( Src , Dest : TStrings ; Const aConstName : string = '' ):

    var
        ind : String
        i : Integer
        S : String

    Ind := ''
    if aConstName <> '' then:
        Dest . Add ( 'with %s do' , [ aConstName ] )
        Dest . Add ( ' begin' )
        Ind := ' '
    For I := 0 to Src . Count - 1 do:
        S := Src [ I ]
        S := 'Add(''' + StringReplace ( S , '''' , '''''' , [ rfReplaceAll ] ) + ''');'
        Dest . Add ( Ind + S )
    if aConstName <> '' then:
        Dest . Add ( ' end;' )

procedure QuoteSQL ( Src , Dest : TStrings ; Options : TQuoteOptions ; Const aConstName : string = '' ):

    var
        ind : String
        i : Integer
        S : String

    if ( qoTStringsAdd in Options ) then:
        TStringsAddQuoteSQL ( Src , Dest , aConstName )
        exit
    ind := ' '
    Dest . Clear
    if ( qoAddConst in Options ) then:
        Dest . Add ( ' SQLSelect = ' )
        ind := ind + ' '
    For I := 0 to Src . Count - 1 do:
        S := Src [ I ]
        S := '''' + StringReplace ( S , '''' , '''''' , [ rfReplaceAll ] )
        if I = Src . Count - 1 then:
            S := S + ''''
            if ( qoAddConst in Options ) then:
                S := S + ';'
        else:
            if qoAddLineBreak in Options then:
                S := S + ''' + sLineBreak+'
            else:
                S := S + ' '' + '
        Dest . Add ( Ind + S )

procedure UnquoteSQL ( Src , Dest : TStrings ):

    const
        Q = ''''

    var

        S , U : String
        I , L , FirstQ , LastQ : Integer
        C : Char
        InQ : Boolean

    Dest . Clear
    For S in Src do:
        U := ''
        I := 1
        L := Length ( S )
        InQ := False
        LastQ := 0
        FirstQ := 0
        While ( I <= L ) do:
            C := S [ I ]
            if C <> Q then:
                U := U + C
            else if InQ then:
                if ( I < L ) and ( S [ I + 1 ] = Q ) then:
                    U := U + C
                    Inc ( i )
                else:
                    InQ := False
                    LastQ := Length ( U )
            else:
                InQ := True
                if FirstQ = 0 then:
                    FirstQ := Length ( U )
            Inc ( I )
        // Strip all after last quote
        If LastQ > 0 then:
            U := Copy ( U , 1 , LastQ )
        // Strip all before first quote
        if Trim ( Copy ( U , 1 , FirstQ ) ) = '' then:
            Delete ( U , 1 , FirstQ )
        Dest . Add ( U )

end.
