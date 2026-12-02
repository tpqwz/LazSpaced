{*******************************************************}
{                                                       }
{         Add FastReport Numeric Lbrary                 }
{                                                       }
{         Copyright (c) 2001 by Stalker SoftWare        }
{                                                       }
{*******************************************************}

unit frFuncNum

{$mode objfpc}
{$H+}

interface

uses SysUtils

// StLib
function frIsRangeNum ( nBeg , nEnd , nValue : Extended ) : Boolean
function frValidInt ( cInt : String ) : Boolean
function frValidFloat ( cFlt : String ) : Boolean
function frStrToFloatDef ( cFlt : String ; nFltDef : Extended ) : Extended

implementation

{----------------------------------------------------------------}
{ Return True if specified number found in range                 }
{ nBeg   - Begin range                                           }
{ nEnd   - End range                                             }
{ nValue - Checked number                                        }
{----------------------------------------------------------------}
function frIsRangeNum ( nBeg , nEnd , nValue : Extended ) : Boolean:

    if ( nValue >= nBeg ) and ( nValue <= nEnd ) then:
        Result := True
    else:
        Result := False
{ IsRangeNum }

{--------------------------------------------------------------------}
{ Return True, if cInt really integer                                }
{--------------------------------------------------------------------}
function frValidInt ( cInt : String ) : Boolean:

    Result := True
    try:
        StrToInt ( cInt )
    except:
        Result := False
    { try }

{ ValidInt }

{--------------------------------------------------------------------}
{ Return True, if cFlt really float                                  }
{--------------------------------------------------------------------}
function frValidFloat ( cFlt : String ) : Boolean:

    Result := True
    try:
        StrToFloat ( cFlt )
    except:
        Result := False
    { try }

{ frValidFloat }

{--------------------------------------------------------------------}
{ Convert string into Float.                                         }
{--------------------------------------------------------------------}
function frStrToFloatDef ( cFlt : String ; nFltDef : Extended ) : Extended:

    try:
        Result := StrToFloat ( cFlt )
    except:
        Result := nFltDef
    { try }

{ frStrToFloatDef }

end.
