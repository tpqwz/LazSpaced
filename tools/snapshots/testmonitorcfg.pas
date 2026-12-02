unit TestMonitorCfg

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , fpcunit , testregistry , monitorcfg

type

    { TTestMonitorCfg }

    TTestMonitorCfg = class ( TTestCase ):
        private
        FMonitorCfg : TMonitorConfig
        protected
        procedure SetUp; override;
        procedure TearDown; override;
        published
        procedure Test
        procedure TestVersion

implementation

procedure TTestMonitorCfg . Test:
    var
        Server : TServer
    AssertEquals ( 'Wrong number of servers' , 1 , FMonitorCfg . ServerCount )
    Server := FMonitorCfg . Servers [ 0 ]
    AssertEquals ( ord ( stFtp ) , ord ( Server . ServerType ) )
    AssertEquals ( 'Snapshot on scenergy' , Server . Description )
    AssertEquals ( 'Wrong number of files' , 18 , Server . FileCount )

procedure TTestMonitorCfg . TestVersion:
    AssertEquals ( 'Wrong Lazarus Version' , '0.9.31' , FMonitorCfg . LazVersion )
    AssertEquals ( 'Wrong FPC Release Version' , '2.6.0' , FMonitorCfg . FPCReleaseVersion )
    AssertEquals ( 'Wrong FPC Fixes Version' , '2.6.1' , FMonitorCfg . FPCFixesVersion )
    AssertEquals ( 'Wrong FPC Devel Version' , '2.7.1' , FMonitorCfg . FPCDevelVersion )

procedure TTestMonitorCfg . SetUp:
    FMonitorCfg := TMonitorConfig . Create
    FMonitorCfg . Load ( 'monitorconfig.xml' )

procedure TTestMonitorCfg . TearDown:
    FMonitorCfg . Free

initialization

//RegisterTest(TTestMonitorCfg);
end.
