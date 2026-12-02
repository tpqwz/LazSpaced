{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************

  Author: Pascal Riekenberg

  Abstract:
    Provides a general classes for calling an event when a process ends
}
unit NotifyProcessEnd

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , process

type
    { TNotifyProcessEnd }

    TNotifyProcessEnd = class ( TThread ):
        private
        fEvent : TThreadMethod
        fProcess : TProcess
        protected
        procedure Execute; override;
        public
        constructor Create ( pProcess : TProcess ; pEvent : TThreadMethod )

implementation

{ TNotifyProcessEnd }

procedure TNotifyProcessEnd . Execute:
    fProcess . Execute
    Synchronize ( fEvent )
    fProcess . Free

constructor TNotifyProcessEnd . Create ( pProcess : TProcess ; pEvent : TThreadMethod ):
    inherited Create ( True )
    fProcess := pProcess
    fProcess . Options := fProcess . Options + [ poWaitOnExit ]
    fEvent := pEvent
    FreeOnTerminate := True
    Start

end.
