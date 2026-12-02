Program TestDaemon:

    { add your units here }
    Uses {$IFDEF UNIX} {$IFDEF UseCThreads} CThreads , {$ENDIF} {$ENDIF} DaemonApp , lazdaemonapp , daemonmapperunit , DaemonUnit , DaemonWorkerThread , DaemonSystemdInstallerUnit

    Application . Initialize
    Application . Run
