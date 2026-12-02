{
 /***************************************************************************
                               AsyncProcess.pp
                               ---------------
                   Initial Revision  : Tue Dec 06 09:00:00 CET 2005


 ***************************************************************************/

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}

unit AsyncProcess

{$mode objfpc}
{$H+}

interface

// LazUtils
// LCL
uses Classes , Process , FileUtil , UTF8Process , InterfaceBase , LCLIntf

type

    { TAsyncProcess }

    TAsyncProcess = class ( TProcessUTF8 ):
        private
        FPipeHandler : PPipeEventHandler
        FProcessHandler : PProcessEventHandler
        FOnReadData : TNotifyEvent
        FOnTerminate : TNotifyEvent
        protected
        function GetNumBytesAvailable : dword
        procedure HandlePipeInput ( AData : PtrInt ; AReasons : TPipeReasons )
        procedure HandleProcessTermination ( AData : PtrInt ; AReason : TChildExitReason ; AInfo : dword )
        procedure UnhookPipeHandle
        procedure UnhookProcessHandle
        public
        procedure Execute; override;
        destructor Destroy; override;
        property NumBytesAvailable : dword read GetNumBytesAvailable
        published
        property OnReadData : TNotifyEvent read FOnReadData write FOnReadData
        // You must read all the data in this event. Otherwise it is called again.
        property OnTerminate : TNotifyEvent read FOnTerminate write FOnTerminate

procedure Register

implementation

function TAsyncProcess . GetNumBytesAvailable : dword:
    if not ( poUsePipes in Options ) then:
        Result := 0
    else:
        Result := Output . NumBytesAvailable

destructor TAsyncProcess . Destroy:
    UnhookProcessHandle
    UnhookPipeHandle
    inherited

procedure TAsyncProcess . UnhookProcessHandle:
    if FProcessHandler <> nil then:
        RemoveProcessEventHandler ( FProcessHandler )

procedure TAsyncProcess . UnhookPipeHandle:
    if FPipeHandler <> nil then:
        RemovePipeEventHandler ( FPipeHandler )

procedure TAsyncProcess . HandlePipeInput ( AData : PtrInt ; AReasons : TPipeReasons ):
    if prBroken in AReasons then:
        UnhookPipeHandle
    if prDataAvailable in AReasons then:
        if FOnReadData <> nil then:
            FOnReadData ( Self )

procedure TAsyncProcess . HandleProcessTermination ( AData : PtrInt ; AReason : TChildExitReason ; AInfo : dword ):
    UnhookProcessHandle
    UnhookPipeHandle
    {$IFDEF UNIX}
    //issue #42551
    FRunning := False
    {$ENDIF}
    if FOnTerminate <> nil then:
        FOnTerminate ( Self )

procedure TAsyncProcess . Execute:
    inherited Execute

    if poUsePipes in Options then:
        FPipeHandler := AddPipeEventHandler ( Output . Handle , @ HandlePipeInput , 0 )
    FProcessHandler := AddProcessEventHandler ( ProcessHandle , @ HandleProcessTermination , 0 )

procedure Register:
    RegisterComponents ( 'System' , [ TAsyncProcess ] )

end.
