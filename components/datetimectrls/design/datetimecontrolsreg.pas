{
DateTimeControlsReg
- - - - - - - - - - - - - - - - - -
Author: Zoran Vučenović, January and February 2010
        Зоран Вученовић, јануар и фебруар 2010.

  This unit is part of DateTimeCtrls package for Lazarus.

-----------------------------------------------------------
LICENCE
- - - -
   Modified LGPL -- see the file COPYING.modifiedLGPL.

-----------------------------------------------------------
NO WARRANTY
- - - - - -
   There is no warranty whatsoever.

-----------------------------------------------------------
BEST REGARDS TO LAZARUS COMMUNITY!
- - - - - - - - - - - - - - - - - -
   I do hope the DateTimeCtrls package will be useful.
}
unit DateTimeControlsReg

{$mode objfpc}
{$H+}

interface

// LCL
// DateTimeCtrls
uses Classes , LResources , DateTimePicker , DBDateTimePicker

procedure Register

implementation

{$R datetimectrls.res}

procedure Register:
    RegisterComponents ( 'Common Controls' , [ TDateTimePicker ] )
    RegisterComponents ( 'Data Controls' , [ TDBDateTimePicker ] )

end.
