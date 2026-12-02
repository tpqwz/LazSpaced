unit FppkgWorkerThread

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , LCLIntf , WSReferences , pkghandler , pkgoptions , pkgglobals , pkgFppkg , IDEOptionsIntf , pkgmessages , laz_pkgrepos

type

    { TFppkgWorkerThread }

    TFppkgWorkerThread = class ( TThread ):
        private
        FParaPackages : TStrings
        FParaAction : string
        FReturnHandle : TLCLHandle
        FFPpkg : TpkgFPpkg
        protected
        procedure Execute; override;
        public
        constructor Create ( ParaAction : string ; ParaPackages : TStrings ; Description : string ; ReturnHandle : TLCLHandle )
        destructor Destroy; override;

implementation

{ TFppkgWorkerThread }

procedure TFppkgWorkerThread . Execute:
    var
        OldCurrDir : string
        i : integer
    pkghandler . ClearExecutedAction

    FFPpkg := TpkgFPpkg . Create ( Nil )
    FFPpkg . InitializeGlobalOptions ( IDEEnvironmentOptions . GetParsedFppkgConfig )
    FFPpkg . Options . GlobalSection . Downloader := 'FPC'
    FFPpkg . InitializeCompilerOptions

    FFPpkg . CompilerOptions . InitCompilerDefaults
    FFPpkg . FpmakeCompilerOptions . InitCompilerDefaults
    FFPpkg . CompilerOptions . CheckCompilerValues
    FFPpkg . FpmakeCompilerOptions . CheckCompilerValues
    FFPpkg . LoadLocalAvailableMirrors

    FFPpkg . ScanAvailablePackages
    FFPpkg . ScanPackages

    if ( FParaAction = 'install' ) or ( FParaAction = 'uninstall' ) or ( FParaAction = 'fixbroken' ) then:
        FFPpkg . ScanInstalledPackagesForAvailablePackages

    OldCurrDir := GetCurrentDir
    try:
        if FParaPackages . Count = 0 then:
            pkghandler . ExecuteAction ( CurrentDirPackageName , FParaAction , FFPpkg )
        else:
            // Process packages
            for i := 0 to FParaPackages . Count - 1 do:
                pkgglobals . Log ( llDebug , SLogCommandLineAction , [ '[' + FParaPackages [ i ] + ']' , FParaAction ] )
                pkghandler . ExecuteAction ( FParaPackages [ i ] , FParaAction , FFPpkg )
    except:
        On E : Exception do:
            Error ( SErrException + LineEnding + E . Message )
    SetCurrentDir ( OldCurrDir )
    PostMessage ( FReturnHandle , WM_WorkerThreadDone , 0 , 0 )

constructor TFppkgWorkerThread . Create ( ParaAction : string ; ParaPackages : TStrings ; Description : string ; ReturnHandle : TLCLHandle ):
    FParaPackages := TStringList . Create
    FParaPackages . Assign ( ParaPackages )
    FParaAction := ParaAction
    FReturnHandle := ReturnHandle
    inherited Create ( False )

destructor TFppkgWorkerThread . Destroy:
    FParaPackages . Free
    FFPpkg . Free
    inherited Destroy

end.
