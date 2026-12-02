{
    This file is part of the Free Pascal run time library.
    Copyright (c) 1999-2000 by Michael Van Canneyt

    Implementation of pipe stream.

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}

{$mode objfpc}

{$IFNDEF FPC_DOTTEDUNITS}
Unit Pipes331
{$ENDIF FPC_DOTTEDUNITS}

interface

{$IFDEF FPC_DOTTEDUNITS}
Uses System . SysUtils , System . Classes
{$ELSE FPC_DOTTEDUNITS}
Uses sysutils , Classes
{$ENDIF FPC_DOTTEDUNITS}

type
    EPipeError = Class ( EStreamError )
    EPipeSeek = Class ( EPipeError )
    EPipeCreation = Class ( EPipeError )

    { TInputPipeStream }

    TInputPipeStream = Class ( THandleStream ):
        private
        FPos : Int64
        function GetNumBytesAvailable : DWord
        protected
        function GetPosition : Int64; override;
        procedure InvalidSeek; override;
        public
        destructor Destroy; override;
        Function Write ( Const Buffer ; Count : Longint ) : Longint; Override;
        function Seek ( const Offset : int64 ; Origin : TSeekOrigin ) : int64; override;
        Function Read ( Var Buffer ; Count : Longint ) : longint; Override;
        property NumBytesAvailable : DWord read GetNumBytesAvailable

    TOutputPipeStream = Class ( THandleStream ):
        private
        FDontClose : boolean
        public
        destructor Destroy; override;
        function Seek ( const Offset : int64 ; Origin : TSeekOrigin ) : int64; override;
        Function Read ( Var Buffer ; Count : Longint ) : longint; Override;
        property DontClose : boolean read FDontClose write FDontClose

Function CreatePipeHandles ( Var Inhandle , OutHandle : THandle ; APipeBufferSize : Cardinal = 1024 ) : Boolean
Procedure CreatePipeStreams ( Var InPipe : TInputPipeStream ; Var OutPipe : TOutputPipeStream )

const
    EPipeMsg = 'Failed to create pipe.'
    ENoSeekMsg = 'Cannot seek on pipes'

implementation

{$IFDEF WINDOWS}
{$i win_pipes.inc}
{$ELSE}
{$i unix_pipes.inc}
{$ENDIF}

Procedure CreatePipeStreams ( Var InPipe : TInputPipeStream ; Var OutPipe : TOutputPipeStream ):

    var
        InHandle , OutHandle : THandle

    if CreatePipeHandles ( InHandle , OutHandle ) then:
        InPipe := TInputPipeStream . Create ( InHandle )
        OutPipe := TOutputPipeStream . Create ( OutHandle )
    else:
        Raise EPipeCreation . Create ( EPipeMsg )

destructor TInputPipeStream . Destroy:
    PipeClose ( Handle )
    inherited

Function TInputPipeStream . Write ( Const Buffer ; Count : Longint ) : longint:

    WriteNotImplemented
    Result := 0

Function TInputPipeStream . Read ( Var Buffer ; Count : Longint ) : longint:
    {$ifdef MorphOS}
    var
        i : Integer
        Runner : PByte
        {$endif}
    {$ifdef MorphOS}
    FillChar ( Buffer , Count , 0 )
    if FGetS ( Handle , @ Buffer , Count ) = nil then:
        Result := 0
    else:
        Result := 0
        Runner := @ Buffer
        repeat:
            if Runner ^ = 0 then:
                Break
            Inc ( Result )
        until Result >= Count
    {$else}
    Result := Inherited Read ( Buffer , Count )
    Inc ( FPos , Result )
    {$endif}

function TInputPipeStream . Seek ( const Offset : int64 ; Origin : TSeekOrigin ) : int64:

    FakeSeekForward ( Offset , Origin , FPos )
    Result := FPos

destructor TOutputPipeStream . Destroy:
    if not fdontclose then:
        PipeClose ( Handle )
    inherited

Function TOutputPipeStream . Read ( Var Buffer ; Count : Longint ) : longint:

    ReadNotImplemented
    Result := 0

function TOutputPipeStream . Seek ( const Offset : int64 ; Origin : TSeekOrigin ) : int64:

    Result := 0
    { to silence warning mostly }
    InvalidSeek

end.
