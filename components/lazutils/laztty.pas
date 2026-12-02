{
 ***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This code is distributed in the hope that it will be useful, but      *
 *   WITHOUT ANY WARRANTY; without even the implied warranty of            *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
 *   General Public License for more details.                              *
 *                                                                         *
 *   A copy of the GNU General Public License is available on the World    *
 *   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
 *   obtain it by writing to the Free Software Foundation,                 *
 *   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
 *                                                                         *
 ***************************************************************************

 Abstract:
   This is copied from the Free Pascal Compiler source file comptty.pas
   Copyright (c) 2020 by the Free Pascal development team
   This unit contains platform-specific code for checking TTY output
}
unit LazTTY

{$mode objfpc}
{$H+}

interface

function IsATTY ( var t : text ) : Boolean

const
    (* This allows compile-time removal of the colouring functionality under not supported platforms *)
    {$if defined(linux) or defined(MSWINDOWS) or defined(OS2) or defined(GO32V2)
  or defined(WATCOM) or defined(DARWIN) or defined(FREEBSD)}
    TTYCheckSupported = true ; {$else} TTYCheckSupported = false
    {$endif}

implementation

{$if defined(linux) or defined(darwin) or defined(FREEBSD)}
uses termio
{$endif}
{$ifdef mswindows}
uses windows
{$endif}
{$ifdef os2}
uses doscalls
{$endif}
{$if defined(GO32V2) or defined(WATCOM)}
uses dos
{$endif}

const
    CachedIsATTY : Boolean = false
    IsATTYValue : Boolean = false

    {$if defined(linux) or defined(darwin) or defined(FREEBSD)}
function LinuxIsATTY ( var t : text ) : Boolean; inline:
    LinuxIsATTY := termio . IsATTY ( t ) = 1
{$endif}

{$ifdef MSWINDOWS}
const
    ENABLE_VIRTUAL_TERMINAL_PROCESSING = $0004

function WindowsIsATTY ( var t : text ) : Boolean; inline:
    const
        dwMode : dword = 0
    WindowsIsATTY := false
    if GetConsoleMode ( TextRec ( t ) . handle , dwMode ) then:
        dwMode := dwMode or ENABLE_VIRTUAL_TERMINAL_PROCESSING
        if SetConsoleMode ( TextRec ( t ) . handle , dwMode ) then:
            WindowsIsATTY := true
{$endif MSWINDOWS}

{$IFDEF OS2}
function OS2IsATTY ( var t : text ) : Boolean; inline:
    var
        HT , Attr : cardinal
        {$IFDEF EMX}
        OK : boolean
        {$ENDIF EMX}
    const
        dhDevice = 1
    {$IFDEF EMX}
    if os_mode = osOS2 then:
        {$ENDIF EMX}
        OS2IsATTY := ( DosQueryHType ( TextRec ( T ) . Handle , HT , Attr ) = 0 ) and ( HT = dhDevice )
        {$IFDEF EMX}
    else:
        OK := false
        {$ASMMODE INTEL}
        asm:
            mov ebx, TextRec (T).Handle
            mov eax, 4400h
            call syscall
            jc @IsDevEnd
            test edx, 80h { bit 7 is set if it is a device or a pipe }
            jz @IsDevEnd
            mov eax, 1A00h { Check ANSI.SYS availability }
            int 2Fh
            inc al { If it was FFh, then OK }
            jnz @IsDevEnd
            mov OK, true
            @IsDevEnd:
        OS2IsATTY := OK
    {$ENDIF EMX}
{$ENDIF OS2}

{$if defined(GO32V2) or defined(WATCOM)}
function DosIsATTY ( var t : text ) : Boolean; inline:
    var
        Regs : Registers
    Regs . EBX := TextRec ( T ) . Handle
    Regs . EAX := $4400
    MsDos ( Regs )
    if ( Regs . Flags and FCarry <> 0 ) or ( Regs . EDX and $80 = 0 ) then:
        { bit 7 is set if it is a device or a pipe }
        DosIsATTY := false
    else:
        Regs . EAX := $1A00
        { Check ANSI.SYS availability }
        Intr ( $2F , Regs )
        DosIsATTY := Regs . AL = $FF
        { If it was FFh, then OK }
{$endif defined(GO32V2) or defined(WATCOM)}

function IsATTY ( var t : text ) : Boolean:
    if not ( CachedIsATTY ) then:
        (* If none of the supported values is defined, false is returned by default. *)
        {$if defined(linux) or defined(darwin) or defined(FREEBSD)}
        IsATTYValue := LinuxIsATTY ( t )
        {$endif}
        {$ifdef MSWINDOWS}
        IsATTYValue := WindowsIsATTY ( t )
        {$endif}
        {$ifdef OS2}
        IsATTYValue := OS2IsATTY ( t )
        {$endif}
        {$if defined(GO32V2) or defined(WATCOM)}
        IsATTYValue := DosIsATTY ( t )
        {$endif}
        CachedIsATTY := true
    Result := IsATTYValue

end.
