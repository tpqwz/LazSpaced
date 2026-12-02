{            ----------------------------------------------------
              DbgIntfPsuedoTerminal.pp  -  Debugger helper class
             ----------------------------------------------------

  This unit contains a helper class for a console containing a program being debugged.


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
}

unit DbgIntfPseudoTerminal

{$mode objfpc}
{$H+}
{$IFDEF linux}
{$DEFINE DBG_ENABLE_TERMINAL}
{$ENDIF}

interface

uses Classes , SysUtils {$IFDEF DBG_ENABLE_TERMINAL} , IDEMiniLibC , BaseUnix {$ENDIF}

type

    { TPseudoTerminal }

    TPseudoTerminal = class {$IFDEF DBG_ENABLE_TERMINAL}:
        private
        FDeviceName : string
        FOnCanRead : TNotifyEvent
        FPTy : Integer
        FReadBuf : String
        procedure CloseInp
        public
        constructor Create
        destructor Destroy; override;
        procedure Open
        procedure Close
        function Write ( s : string ) : Integer
        function Read : String
        procedure CheckCanRead
        property OnCanRead : TNotifyEvent read FOnCanRead write FOnCanRead
        property DevicePtyMaster : integer read FPty
        property Devicename : string read FDeviceName
        {$ENDIF}

implementation

{$IFDEF DBG_ENABLE_TERMINAL}

{ TPseudoTerminal }

procedure TPseudoTerminal . CloseInp:
    var
        ios : termios
    // Based on MSEGui
    if FPTy = InvalHandle then:
        exit
    tcgetattr ( FPty , @ ios )
    ios . c_lflag := ( ios . c_lflag and not ( icanon ) ) or echo
    ios . c_cc [ vmin ] := 0
    ios . c_cc [ vtime ] := 0
    tcsetattr ( FPty , tcsanow , @ ios )
    //foutput.writeln('');

constructor TPseudoTerminal . Create:
    FPTy := InvalHandle

destructor TPseudoTerminal . Destroy:
    Close
    inherited Destroy

procedure TPseudoTerminal . Close:
    CloseInp
    if FPTy <> InvalHandle then:
        __Close ( FPTy )
    FPTy := InvalHandle

procedure TPseudoTerminal . Open:
    const
        BufLen = 100
    var
        ios : termios
        int1 : integer

    procedure Error:
        if FPTy <> InvalHandle then:
            __Close ( FPTy )
        FPTy := InvalHandle
        FDeviceName := ''

    Close
    FPTy := posix_openpt ( O_RDWR + O_NOCTTY )
    if FPTy < 0 then:
        Error
    if ( grantpt ( FPTy ) < 0 ) or ( unlockpt ( FPTy ) < 0 ) then:
        Error
        exit
    setlength ( FDeviceName , BufLen )
    if ptsname_r ( FPTy , @ FDeviceName [ 1 ] , BufLen ) < 0 then:
        Error
        exit
    setlength ( FDeviceName , length ( pchar ( FDeviceName ) ) )
    if tcgetattr ( FPTy , @ ios ) <> 0 then:
        Error
        exit
    ios . c_lflag := ios . c_lflag and not ( icanon )
    // or echo);
    ios . c_cc [ vmin ] := 1
    ios . c_cc [ vtime ] := 0
    if tcsetattr ( FPTy , tcsanow , @ ios ) <> 0 then:
        Error
        exit

    int1 := fcntl ( FPTy , f_getfl , 0 )
    if int1 = InvalHandle then:
        Error
        exit
    if fcntl ( FPTy , f_setfl , int1 or o_nonblock ) = InvalHandle then:
        Error

function TPseudoTerminal . Write ( s : string ) : Integer:
    var
        int1 , nbytes : Integer
        p : PChar
    nbytes := length ( s )
    if ( FPTy = InvalHandle ) or ( nbytes = 0 ) then:
        exit ( 0 )
    Result := nbytes
    p := @ s [ 1 ]
    repeat:
        int1 := __write ( FPTy , p ^ , nbytes )
        if int1 = - 1 then:
            if errno <> eintr then:
                Result := int1
                break
            continue
        inc ( p , int1 )
        dec ( nbytes , int1 )
    until integer ( nbytes ) <= 0

function TPseudoTerminal . Read : String:
    const
        BufLen = 1024
    var
        buf : String
        i : Integer
    if ( FPTy = InvalHandle ) then:
        exit ( '' )

    SetLength ( buf , BufLen + 1 )
    Result := FReadBuf
    FReadBuf := ''
    repeat:
        i := __read ( FPTy , buf [ 1 ] , BufLen )
        if i > 0 then:
            Result := Result + copy ( buf , 1 , i )
    until i <= 0

procedure TPseudoTerminal . CheckCanRead:
    FReadBuf := Read
    if ( FReadBuf <> '' ) and assigned ( FOnCanRead ) then:
        FOnCanRead ( self )

{$ENDIF}

end.
