unit reglazvlc

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , vlc , lclvlc , lresources

Procedure register

implementation

Procedure register:
    RegisterComponents ( 'Multimedia' , [ TLCLVLCPlayer , TVLCMediaListPlayer ] )

initialization
{$i lazvlc.res}
end.
