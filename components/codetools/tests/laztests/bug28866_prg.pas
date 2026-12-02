program bug28866_prg:

    {$mode objfpc}
    {$H+}

    uses bug28866_unit1

    var
        S : String
        O : TObject
    {declaration:bug28866_unit1.TStringHelper.Twice}
    S . Twice
    {declaration:bug28866_unit1.TObjectHelper.Test}
    O . Test
