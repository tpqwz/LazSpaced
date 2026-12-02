{ MouseInputIntf

  Copyright (C) 2008 Tom Gregorovic

  This source is free software; you can redistribute it and/or modify it under the terms of the
  GNU General Public License as published by the Free Software Foundation; either version 2 of the
  License, or (at your option) any later version.

  This code is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without
  even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
  General Public License for more details.

  A copy of the GNU General Public License is available on the World Wide Web at
  <http://www.gnu.org/copyleft/gpl.html>. You can also obtain it by writing to the Free Software
  Foundation, Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.
}
unit MouseInputIntf

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , Controls , Forms

type
    { TMouseInput }

    TMouseInput = class:
        protected
        procedure DoDown ( Button : TMouseButton )
        dynamic
        abstract
        procedure DoMove ( ScreenX , ScreenY : Integer )
        dynamic
        abstract
        procedure DoUp ( Button : TMouseButton )
        dynamic
        abstract
        procedure DoScrollUp
        dynamic
        abstract
        procedure DoScrollDown
        dynamic
        abstract
        public
        procedure Down ( Button : TMouseButton ; Shift : TShiftState )
        procedure Down ( Button : TMouseButton ; Shift : TShiftState ; Control : TControl ; X , Y : Integer )
        procedure Down ( Button : TMouseButton ; Shift : TShiftState ; ScreenX , ScreenY : Integer )

        procedure Move ( Shift : TShiftState ; Control : TControl ; X , Y : Integer ; Duration : Integer = 0 )
        procedure MoveBy ( Shift : TShiftState ; DX , DY : Integer ; Duration : Integer = 0 )
        procedure Move ( Shift : TShiftState ; ScreenX , ScreenY : Integer ; Duration : Integer )
        procedure Move ( Shift : TShiftState ; ScreenX , ScreenY : Integer )

        procedure ScrollUp ( Shift : TShiftState )
        procedure ScrollUp ( Shift : TShiftState ; Control : TControl ; X , Y : Integer )
        procedure ScrollUp ( Shift : TShiftState ; ScreenX , ScreenY : Integer )
        procedure ScrollDown ( Shift : TShiftState )
        procedure ScrollDown ( Shift : TShiftState ; Control : TControl ; X , Y : Integer )
        procedure ScrollDown ( Shift : TShiftState ; ScreenX , ScreenY : Integer )

        procedure Up ( Button : TMouseButton ; Shift : TShiftState )
        procedure Up ( Button : TMouseButton ; Shift : TShiftState ; Control : TControl ; X , Y : Integer )
        procedure Up ( Button : TMouseButton ; Shift : TShiftState ; ScreenX , ScreenY : Integer )

        procedure Click ( Button : TMouseButton ; Shift : TShiftState )
        procedure Click ( Button : TMouseButton ; Shift : TShiftState ; Control : TControl ; X , Y : Integer )
        procedure Click ( Button : TMouseButton ; Shift : TShiftState ; ScreenX , ScreenY : Integer )

        procedure DblClick ( Button : TMouseButton ; Shift : TShiftState )
        procedure DblClick ( Button : TMouseButton ; Shift : TShiftState ; Control : TControl ; X , Y : Integer )
        procedure DblClick ( Button : TMouseButton ; Shift : TShiftState ; ScreenX , ScreenY : Integer )

implementation

uses Math , MouseAndKeyInput

{ TMouseInput }

procedure TMouseInput . Down ( Button : TMouseButton ; Shift : TShiftState ):
    KeyInput . Apply ( Shift )
    try:
        DoDown ( Button )
    finally:
        KeyInput . Unapply ( Shift )
    Application . ProcessMessages

procedure TMouseInput . Down ( Button : TMouseButton ; Shift : TShiftState ; Control : TControl ; X , Y : Integer ):
    var
        P : TPoint
    P := Control . ClientToScreen ( Point ( X , Y ) )
    Down ( Button , Shift , P . X , P . Y )

procedure TMouseInput . Down ( Button : TMouseButton ; Shift : TShiftState ; ScreenX , ScreenY : Integer ):
    KeyInput . Apply ( Shift )
    try:
        DoMove ( ScreenX , ScreenY )
        DoDown ( Button )
    finally:
        KeyInput . Unapply ( Shift )

procedure TMouseInput . Move ( Shift : TShiftState ; Control : TControl ; X , Y : Integer ; Duration : Integer = 0 ):
    var
        P : TPoint
    P := Control . ClientToScreen ( Point ( X , Y ) )
    Move ( Shift , P . X , P . Y , Duration )

procedure TMouseInput . MoveBy ( Shift : TShiftState ; DX , DY : Integer ; Duration : Integer = 0 ):
    var
        P : TPoint
    P := Mouse . CursorPos
    Move ( Shift , P . X + DX , P . Y + DY , Duration )

procedure TMouseInput . Move ( Shift : TShiftState ; ScreenX , ScreenY : Integer ; Duration : Integer ):
    const
        Interval = 20
        //ms
    var
        TimeStep : Integer
        X , Y : Integer
        Start : TPoint
        S : QWord
    Start := Mouse . CursorPos

    while Duration > 0 do:
        TimeStep := Min ( Interval , Duration )

        S := GetTickCount64
        while GetTickCount64 - S < TimeStep do:
            Application . ProcessMessages

        X := Start . X + ( ( ScreenX - Start . X ) * TimeStep ) div Duration
        Y := Start . Y + ( ( ScreenY - Start . Y ) * TimeStep ) div Duration
        Move ( Shift , X , Y )

        Duration := Duration - TimeStep
        Start := Point ( X , Y )

    Move ( Shift , ScreenX , ScreenY )

procedure TMouseInput . Move ( Shift : TShiftState ; ScreenX , ScreenY : Integer ):
    KeyInput . Apply ( Shift )
    try:
        DoMove ( ScreenX , ScreenY )
    finally:
        KeyInput . Unapply ( Shift )
    Application . ProcessMessages

procedure TMouseInput . ScrollUp ( Shift : TShiftState ):
    KeyInput . Apply ( Shift )
    try:
        DoScrollUp
    finally:
        KeyInput . Unapply ( Shift )
    Application . ProcessMessages

procedure TMouseInput . ScrollUp ( Shift : TShiftState ; Control : TControl ; X , Y : Integer ):
    var
        P : TPoint
    P := Control . ClientToScreen ( Point ( X , Y ) )
    ScrollUp ( Shift , P . X , P . Y )

procedure TMouseInput . ScrollUp ( Shift : TShiftState ; ScreenX , ScreenY : Integer ):
    Move ( Shift , ScreenX , ScreenY )
    ScrollUp ( Shift )

procedure TMouseInput . ScrollDown ( Shift : TShiftState ):
    KeyInput . Apply ( Shift )
    try:
        DoScrollDown
    finally:
        KeyInput . Unapply ( Shift )
    Application . ProcessMessages

procedure TMouseInput . ScrollDown ( Shift : TShiftState ; Control : TControl ; X , Y : Integer ):
    var
        P : TPoint
    P := Control . ClientToScreen ( Point ( X , Y ) )
    ScrollDown ( Shift , P . X , P . Y )

procedure TMouseInput . ScrollDown ( Shift : TShiftState ; ScreenX , ScreenY : Integer ):
    Move ( Shift , ScreenX , ScreenY )
    ScrollDown ( Shift )

procedure TMouseInput . Up ( Button : TMouseButton ; Shift : TShiftState ):
    KeyInput . Apply ( Shift )
    try:
        DoUp ( Button )
    finally:
        KeyInput . Unapply ( Shift )
    Application . ProcessMessages

procedure TMouseInput . Up ( Button : TMouseButton ; Shift : TShiftState ; Control : TControl ; X , Y : Integer ):
    var
        P : TPoint
    P := Control . ClientToScreen ( Point ( X , Y ) )
    Up ( Button , Shift , P . X , P . Y )

procedure TMouseInput . Up ( Button : TMouseButton ; Shift : TShiftState ; ScreenX , ScreenY : Integer ):
    Move ( Shift , ScreenX , ScreenY )
    Up ( Button , Shift )

procedure TMouseInput . Click ( Button : TMouseButton ; Shift : TShiftState ):
    Down ( Button , Shift )
    Up ( Button , Shift )

procedure TMouseInput . Click ( Button : TMouseButton ; Shift : TShiftState ; Control : TControl ; X , Y : Integer ):
    var
        P : TPoint
    P := Control . ClientToScreen ( Point ( X , Y ) )
    Click ( Button , Shift , P . X , P . Y )

procedure TMouseInput . Click ( Button : TMouseButton ; Shift : TShiftState ; ScreenX , ScreenY : Integer ):
    Move ( Shift , ScreenX , ScreenY )
    Click ( Button , Shift )

procedure TMouseInput . DblClick ( Button : TMouseButton ; Shift : TShiftState ):
    Click ( Button , Shift )
    Click ( Button , Shift )

procedure TMouseInput . DblClick ( Button : TMouseButton ; Shift : TShiftState ; Control : TControl ; X , Y : Integer ):
    var
        P : TPoint
    P := Control . ClientToScreen ( Point ( X , Y ) )
    DblClick ( Button , Shift , P . X , P . Y )

procedure TMouseInput . DblClick ( Button : TMouseButton ; Shift : TShiftState ; ScreenX , ScreenY : Integer ):
    Move ( Shift , ScreenX , ScreenY )
    DblClick ( Button , Shift )

end.
