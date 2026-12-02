unit ChangeParamList1

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils

procedure DoNoParams
procedure DoOneParam ( c : char )
procedure DoTwoParams1 ( a : char ; b : word )
procedure DoTwoParams2 ( a , b : string )

implementation

procedure DoNoParams:
    DoTwoParams2 ( '1' , '2' )

procedure DoOneParam ( c : char ):
    DoNoParams

procedure DoTwoParams1 ( a : char ; b : word ):
    DoOneParam ( a )

procedure DoTwoParams2 ( a , b : string ):
    DoOneParam ( a [ 1 ] )

end.
