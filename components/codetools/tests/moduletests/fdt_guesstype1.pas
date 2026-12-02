program fdt_guesstype1:

    {$mode objfpc}
    {$H+}

    uses Classes , SysUtils

    procedure DoIt ( s : string ):
        {guesstype:sizeint}
        i := length ( s )
        {guesstype:string}
        d := copy ( s , 1 , 3 )
        {guesstype:integer}
        i := default ( integer )
