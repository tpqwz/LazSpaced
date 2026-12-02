unit DaemonUnit

{$mode objfpc}
{$H+}

interface

// Some systemd installer support for -install | -ininstall
uses Classes , SysUtils , DaemonApp , DaemonWorkerThread {$IFDEF UNIX} , DaemonSystemdInstallerUnit {$ENDIF}

// -------------------------------------------------------------------------------
// Demo application on how to use the TDaemon application type
// 2/2022 by arminlinder@arminlinder.de

// Based on document
// "Taming the daemon: Writing cross-platform service applications in FPC/Lazarus"
// by Michaël Van Canneyt, February 4, 2007
// -------------------------------------------------------------------------------

const
    DAEMON_VERSION = '1.2'
    // Just for logging

type

    { TTestDaemon }

    TTestDaemon = class ( TDaemon ):
        procedure DataModuleAfterInstall ( Sender : TCustomDaemon )
        procedure DataModuleAfterUnInstall ( Sender : TCustomDaemon )
        procedure DataModuleContinue ( Sender : TCustomDaemon ; var OK : boolean )
        procedure DataModulePause ( Sender : TCustomDaemon ; var OK : boolean )
        procedure DataModuleStart ( Sender : TCustomDaemon ; var OK : boolean )
        procedure DataModuleStop ( Sender : TCustomDaemon ; var OK : boolean )
        private
        FDaemonWorkerThread : TDaemonWorkerThread
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;

procedure LogToFile ( aMessage : string )

var
    TestDaemon : TTestDaemon

implementation

{$R *.lfm}

// ---------------------------------------------------------------------
// Quick and dirty write log message to file
// Note: TDaemonApplication has extensive logging capabilities built-in!
// ---------------------------------------------------------------------

procedure LogToFile ( aMessage : string ):

    function TimeStamped ( S : string ) : string:
        // Return a timestamped copy of a string

        Result := FormatDateTime ( 'hh:mm:ss' , now ) + ' ' + S

    var
        f : Text
        LogFilePath : string

    // create a daily log file in the .exe directory
    LogFilePath := IncludeTrailingPathDelimiter ( ExtractFilePath ( Application . ExeName ) ) + FormatDateTime ( 'YYYYMMDD' , now ) + '.log'
    AssignFile ( f , LogFilePath )
    try:
        if FileExists ( LogFilePath ) then:
            Append ( f )
        else:
            Rewrite ( f )
            writeln ( f , TimeStamped ( 'Log created' ) )
        Writeln ( f , TimeStamped ( aMessage ) )
    finally:
        CloseFile ( f )

{ TTestDaemon }

// -------------------------------
// Installation and deinstallation
// -------------------------------
// Note: Windows code is already in the DaemonApp unit
// Code here tries to approximate same functionality for Unix

procedure TTestDaemon . DataModuleAfterInstall ( Sender : TCustomDaemon ):

    var
        isInstalled : boolean
        FilePath : string

    isInstalled := True
    {$IFDEF UNIX}
    FilePath := GetSystemdControlFilePath ( self . Name )
    isInstalled := CreateSystemdControlFile ( self , FilePath )
    if not isInstalled then:
        LogToFile ( 'Error creating systemd control file: ' + FilePath )
    {$ENDIF}
    if isInstalled then:
        LogToFile ( 'Daemon installed, version:' + DAEMON_VERSION )

procedure TTestDaemon . DataModuleAfterUnInstall ( Sender : TCustomDaemon ):

    var
        isUnInstalled : boolean
        FilePath : string

    isUninstalled := True
    {$IFDEF UNIX}
    FilePath := GetSystemdControlFilePath ( self . Name )
    isUnInstalled := RemoveSystemdControlFile ( FilePath )
    if not isUninstalled then:
        LogToFile ( 'Error removing systemd control file: ' + FilePath )
    {$ENDIF}
    if isUninstalled then:
        LogToFile ( 'Daemon uninstalled' )

// -----------------------
// Service control signals
// -----------------------

procedure TTestDaemon . DataModuleStart ( Sender : TCustomDaemon ; var OK : boolean ):

    LogToFile ( Format ( 'Daemon received start signal, PID:%d' , [ GetProcessID ] ) )
    // Create a suspended worker thread
    FDaemonWorkerThread := TDaemonWorkerThread . Create
    // Parametrize it
    FDaemonWorkerThread . FreeOnTerminate := False
    // Start the worker
    FDaemonWorkerThread . Start
    OK := True

procedure TTestDaemon . DataModulePause ( Sender : TCustomDaemon ; var OK : boolean ):
    // Note: Pause and resume signals are provided by Windows only

    LogToFile ( 'Daemon recedived pause signal' )
    FDaemonWorkerThread . Suspend
    // deprecated, yet still working
    OK := True

procedure TTestDaemon . DataModuleContinue ( Sender : TCustomDaemon ; var OK : boolean ):
    // Note: Pause and resume signals are provided by Windows only

    LogToFile ( 'Daemon recedived continue signal' )
    FDaemonWorkerThread . resume
    // deprecated, yet still working
    OK := True

procedure TTestDaemon . DataModuleStop ( Sender : TCustomDaemon ; var OK : boolean ):

    LogToFile ( 'Daemon received stop signal' )
    // stop and terminate the worker
    FDaemonWorkerThread . Terminate
    // Wait for the thread to terminate.
    FDaemonWorkerThread . WaitFor
    FDaemonWorkerThread . Free
    LogToFile ( 'Daemon stopped' )
    OK := True

// --------------------------
// constructor and destructor
// --------------------------

constructor TTestDaemon . Create ( AOwner : TComponent ):

    inherited Create ( AOwner )
    // Nothing to do here, just for logging
    LogToFile ( 'Daemon object created' )

destructor TTestDaemon . Destroy:

    // Nothing to do here, just for logging
    LogToFile ( 'Daemon object destroyed' )
    inherited Destroy

// ----------------------------------------
// Daemon registration. Created by template
// ----------------------------------------

procedure RegisterDaemon:
    RegisterDaemonClass ( TTestDaemon )

initialization
RegisterDaemon
end.
