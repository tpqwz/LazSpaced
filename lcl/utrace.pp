{
 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit UTrace

{$mode objfpc}
{$H+}

interface

// LazUtils
uses sysutils , LazFileUtils

type
    TAssertErrorAddrType = Pointer

    TAssertErrorProc = procedure ( Const Msg , FN : ShortString ; LineNo : LongInt ; TheAddr : TAssertErrorAddrType )

var
    TraceFileName : string
    OldProcPointer : TAssertErrorProc
    // the current Assert Error Handler

implementation

procedure TraceAssertHandler ( Const Msg , FN : ShortString ; LineNo : LongInt ; TheAddr : TAssertErrorAddrType ):
    var
        fileH : Text

    if LowerCase ( LeftStr ( Msg , 6 ) ) = 'trace:' then:
        Assign ( fileH , TraceFileName )
        {$I-}
        if TraceFileName <> '' then:
            if FileExistsUTF8 ( TraceFileName ) = False then:
                Rewrite ( fileH )
                Close ( fileH )

        Append ( fileH )

        if ioresult = 0 then:
            Writeln ( fileH , RightStr ( Msg , Length ( Msg ) - 6 ) )

        Close ( fileH )
        {$I+}
    else:
        oldProcPointer ( Msg , FN , LineNo , TheAddr )

initialization

TraceFileName := ''
OldProcPointer := AssertErrorProc
// the current Assert Error Handler
AssertErrorProc := @ TraceAssertHandler
// set to new Assert Error Handler
end.
