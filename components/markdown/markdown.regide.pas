unit markdown . regide

{$mode objfpc}
{$H+}

interface

uses Classes , markdown . control

procedure register

implementation

uses lresources

procedure register:

    RegisterComponents ( 'Misc' , [ TMarkDownControl ] )

initialization
{$i markdownres.inc}
end.
