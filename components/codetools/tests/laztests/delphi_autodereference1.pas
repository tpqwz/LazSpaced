program delphi_autodereference1:

    {$mode Delphi}

    type
        TRec = record:
            v : char
        PRec = ^ TRec

    var
        p : PRec
    {declaration:TRec.v}
    p . v
