{
 *****************************************************************************
  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
}
unit lazdaemonapp

interface

uses daemonapp

type
    TLazDaemonApplication = Class ( TCustomDaemonApplication ):
        Procedure CreateDaemonInstance ( Var ADaemon : TCustomDaemon ; DaemonDef : TDaemonDef ); override;

implementation

uses classes , lresources

Procedure TLazDaemonApplication . CreateDaemonInstance ( Var ADaemon : TCustomDaemon ; DaemonDef : TDaemonDef ):

    ADaemon := DaemonDef . DaemonClass . Create ( Self )

initialization
RegisterInitComponentHandler ( TComponent , @ InitLazResourceComponent )
RegisterDaemonApplicationClass ( TLazDaemonApplication )
end.
