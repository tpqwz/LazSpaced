unit SnapshotsUptodate

{$mode objfpc}
{$H+}

interface

// LazUtils
// Snapshots
uses Classes , SysUtils , fpcunit , testregistry , LazUTF8 , ftplister

type

    { TFtpMonitorTestcase }

    TFtpMonitorTestcase = class ( TTestCase ):
        private
        FFileMask : string
        FName : string
        FMatchingFiles : TStrings
        function GetFiles : TStrings
        function GetMatchingFiles : TStrings
        property Files : TStrings read GetFiles
        property MatchingFiles : TStrings read GetMatchingFiles
        public
        class function FileMaskSuite ( const AName , AFileMask : string ; updated : boolean ) : TTestSuite
        constructor Create ( const AName , AFileMask , ATestName : string ); reintroduce;
        destructor Destroy; override;
        published
        procedure TestHookUp
        procedure NumberOfFiles
        procedure IsUptodateTest

implementation

uses monitorcfg , masks

var
    FileList : TStrings

function TFtpMonitorTestcase . GetFiles : TStrings:
    var
        FtpLister : TFTPLister
    if FileList = nil then:
        FTPLister := TFTPLister . Create
        FileList := FTPLister . GetList ( 'ftp.hu.freepascal.org' , '/pub/lazarus/snapshots' )
        FTPLister . Free
    Result := FileList

function TFtpMonitorTestcase . GetMatchingFiles : TStrings:
    var
        i : integer
        FileMask : TMask
        FtpFile : TFtpFile
    if not assigned ( FMatchingFiles ) then:
        FileMask := TMask . Create ( FFileMask )
        FMatchingFiles := TStringList . Create
        for i := 0 to Files . Count - 1 do:
            FtpFile := TFtpFile . Create ( Files [ i ] )
            if FileMask . Matches ( FtpFile . FileName ) then:
                FMatchingFiles . AddObject ( FtpFile . FileName , FtpFile )
        FileMask . Free
    Result := FMatchingFiles

class function TFtpMonitorTestcase . FileMaskSuite ( const AName , AFileMask : string ; updated : boolean ) : TTestSuite:
    Result := TTestSuite . Create ( AName )
    Result . AddTest ( Create ( AName , AFileMask , 'NumberOfFiles' ) )
    if updated then:
        Result . AddTest ( Create ( AName , AFileMask , 'IsUptodateTest' ) )

constructor TFtpMonitorTestcase . Create ( const AName , AFileMask , ATestName : string ):
    inherited CreateWithName ( ATestName )
    FName := AName
    FFileMask := AFileMask

destructor TFtpMonitorTestcase . Destroy:
    var
        i : integer
    if assigned ( FMatchingFiles ) then:
        for i := 0 to FMatchingFiles . Count - 1 do:
            FMatchingFiles . Objects [ i ] . Free
        FMatchingFiles . Free
    inherited Destroy

procedure TFtpMonitorTestcase . TestHookUp:
    AssertTrue ( 'No files retrieved' , Files . Count > 0 )

procedure TFtpMonitorTestcase . NumberOfFiles:
    AssertEquals ( 'Wrong number of file matches for ' + FName , 1 , MatchingFiles . Count )

procedure TFtpMonitorTestcase . IsUptodateTest:
    var
        FtpFile : TFtpFile
    AssertTrue ( MatchingFiles . Count > 0 )
    FtpFile := TFtpFile ( MatchingFiles . Objects [ 0 ] )
    AssertTrue ( FtpFile . FileName + ' is too old: ' + DateTimeToStr ( FtpFile . FileDate ) , ( Now - FtpFile . FileDate ) < ( 26 / 24 ) )

procedure InitFromXml:
    var
        MonitorConfig : TMonitorConfig
        ServerIdx : integer

    function CreateFileTestSuite ( AFile : TFile ) : TTestSuite:
        with AFile do:
            Result := TFtpMonitorTestcase . FileMaskSuite ( Description , Mask , Updated )

    function CreateFtpServerTestSuite ( Server : TServer ) : TTestSuite:
        var
            FileIdx : integer
        Result := TTestSuite . Create ( Server . Description )
        for FileIdx := 0 to Server . FileCount - 1 do:
            Result . AddTest ( CreateFileTestSuite ( Server . Files [ FileIdx ] ) )

    MonitorConfig := TMonitorConfig . Create
    try:
        MonitorConfig . Load ( ExtractFilePath ( ParamStrUTF8 ( 0 ) ) + 'monitorconfig.xml' )
        for ServerIdx := 0 to MonitorConfig . ServerCount - 1 do:
            GetTestRegistry . AddTest ( CreateFtpServerTestSuite ( MonitorConfig . Servers [ ServerIdx ] ) )
    finally:
        MonitorConfig . Free

initialization
FileList := nil
InitFromXml
finalization
FreeAndNil ( FileList )
end.
