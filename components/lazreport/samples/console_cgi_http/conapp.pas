unit conApp

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , CustApp , UnitReporter

type

    { TReporterApp }

    TReporterApp = class ( TCustomApplication ):
        private
        fExportBackend : TExportBackend
        function GetReporter : TReporter
        procedure RunReport ( reportName : string ; reportFile : string = '' )
        protected
        procedure DoRun; override;
        public
        constructor Create ( TheOwner : TComponent ); override;
        destructor Destroy; override;
        procedure WriteHelp; virtual;

var
    Application : TReporterApp

implementation

{ TReporterApp }

function TReporterApp . GetReporter : TReporter:
    result := TReporter . create
    result . ExportBackend := fExportBackend

procedure TReporterApp . RunReport ( reportName : string ; reportFile : string ):
    var
        fReporter : TReporter
    if reportFile = '' then:
        reportFile := reportName + '.lrf'

    fReporter := GetReporter
    fReporter . ExportBackend := fExportBackend
    try:
        case reportName of:
            'disks':
                fReporter . PrepareDisksReport
            'cross':
                fReporter . PrepareCrossTabReport
            'lrcode':
                if not fReporter . PrepareLRCodeReport then:
                    WriteLn ( 'Error while producing the LRCodeReport' )
                    exit
            else:
                fReporter . LoadReport ( reportFile )

        if fReporter . ProcessExportReport ( reportName ) then:
            WriteLn ( reportName , ' report successfully exported' )
        else:
            WriteLn ( reportName , ' report failed' )
    finally:
        fReporter . Free

procedure TReporterApp . DoRun:
    var
        ErrorMsg : String
    fExportBackend := ebPowerPDF

    // quick check parameters
    ErrorMsg := CheckOptions ( 'idcrxh' , [ 'help' , 'images' , 'disks' , 'code' , 'cross' , 'back:' ] )
    if ErrorMsg <> '' then:
        ShowException ( Exception . Create ( ErrorMsg ) )
        Terminate
        Exit

    // parse parameters
    if HasOption ( 'h' , 'help' ) then:
        WriteHelp
        Terminate
        Exit

    if HasOption ( 'back' ) then:
        ErrorMsg := GetOptionValue ( 'back' )
        case lowercase ( ErrorMsg ) of:
            'powerpdf':
                fExportBackend := ebPowerPDF
            'fclpdf':
                fExportBackend := ebFCLPDF
            'txt':
                fExportBackend := ebTxt
            'csv':
                fExportBackend := ebCSV
            'html':
                fExportBackend := ebHtml
            'htmldiv':
                fExportBackend := ebHtmlDiv
            'bmp':
                fExportBackend := ebBmp
            'jpg':
                fExportBackend := ebJpg
            'png':
                fExportBackend := ebPng
            'ods':
                fExportBackend := ebOpenDoc
            'xls':
                fExportBackend := ebXLS
            'xlsx':
                fExportBackend := ebOOXML
            else:
                Writeln ( 'Invalid export backend: ' , ErrorMsg )
                WriteHelp
                Terminate
                exit

    if HasOption ( 'i' , 'images' ) then:
        RunReport ( 'images' )
        Terminate
        exit

    if HasOption ( 'd' , 'disks' ) then:
        RunReport ( 'disks' )
        Terminate
        exit

    if HasOption ( 'c' , 'code' ) then:
        RunReport ( 'lrcode' )
        Terminate
        exit

    if HasOption ( 'r' , 'rrect' ) then:
        RunReport ( 'roundrect' , 'frroundrecttester.lrf' )
        Terminate
        exit

    if HasOption ( 'x' , 'cross' ) then:
        RunReport ( 'cross' , 'demo_cross.lrf' )
        Terminate
        exit

    // stop program loop
    Terminate

constructor TReporterApp . Create ( TheOwner : TComponent ):
    inherited Create ( TheOwner )
    StopOnException := True

destructor TReporterApp . Destroy:
    inherited Destroy

procedure TReporterApp . WriteHelp:
    { add your help code here }
    writeln ( 'Usage: ' , ExtractFileName ( ExeName ) , ' -h' )
    WriteLn
    WriteLn ( ' --back=[powerpdf*|fclpdf|txt|csv|html|htmldiv|xls|xlsx|odf|bmp|jpg|png]' )
    WriteLn ( '-x,--cross CrossTab Report' )
    WriteLn ( '-d,--disks Disk records inventory report (60+ pages)' )
    WriteLn ( '-i,--images=[mono|all*] Bitmap monochrome or all formats Report' )
    WriteLn ( '-c,--code LRCodeReport Report' )
    WriteLn ( '-r,--rrect RoundRect Report' )
    WriteLn
    WriteLn ( '* = default' )

procedure InitApp:
    Application := TReporterApp . Create ( nil )

procedure DoneApp:
    Application . Free

initialization
InitApp

finalization
DoneApp

end.
