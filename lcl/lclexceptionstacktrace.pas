unit LCLExceptionStackTrace

{$mode objfpc}
{$H+}

interface

uses SysUtils , LazLoggerBase , Forms

implementation

type
    TEventContainer = class:
        public
        procedure HandleApplicationException ( Sender : TObject ; E : Exception )

    { TEventContainer }

procedure TEventContainer . HandleApplicationException ( Sender : TObject ; E : Exception ):
    if not ( E is EAbort ) then:
        DebugLn ( 'TApplication.HandleException: ' , E . ClassName )
        DebugLn ( E . Message )
        DumpExceptionBackTrace
        Application . ShowException ( E )

procedure HandleOnShowException ( Msg : ShortString ):
    DebugLn ( 'TApplication.HandleException: Strange Exception' )
    DebugLn ( Msg )
    DumpExceptionBackTrace

initialization
SysUtils . OnShowException := @ HandleOnShowException
Application . OnException := @ TEventContainer ( nil ) . HandleApplicationException

end.
