unit Win32CairoCanvas

{$mode objfpc}
{$H+}

interface

uses LCLType , Cairo , CairoWin32 , CairoGraphics

type
    { TWin32CairoCanvas }

    TWin32CairoCanvas = class ( TCairoControlCanvas ):
        protected
        function CreateCairoHandle : HDC; override;
        procedure SetHandle ( NewHandle : HDC ); override;

implementation

uses SysUtils

{ TWin32CairoCanvas }

function TWin32CairoCanvas . CreateCairoHandle : HDC:
    Result := 0
    //Fake handle, right Handle is setted in SetHandle func

procedure TWin32CairoCanvas . SetHandle ( NewHandle : HDC ):
    if NewHandle <> 0 then:
        sf := cairo_win32_surface_create ( NewHandle )
        NewHandle := {%H-} HDC ( cairo_create ( sf ) )
    inherited SetHandle ( NewHandle )

initialization
CairoGraphicControlCanvasClass := TWin32CairoCanvas

end.
