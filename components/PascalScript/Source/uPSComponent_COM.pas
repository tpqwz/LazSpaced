unit uPSComponent_COM

interface
uses SysUtils , Classes , uPSComponent , uPSCompiler , uPSRuntime
type

    TPSImport_ComObj = class ( TPSPlugin ):
        private
        public
        procedure CompileImport1 ( CompExec : TPSScript ); override;
        procedure ExecImport1 ( CompExec : TPSScript ; const ri : TPSRuntimeClassImporter ); override;

    TIFPS3CE_ComObj = class ( TPSImport_ComObj )

implementation
uses uPSC_comobj , uPSR_comobj

{ TPSImport_ComObj }

procedure TPSImport_ComObj . CompileImport1 ( CompExec : TPSScript ):
    SIRegister_ComObj ( CompExec . Comp )

procedure TPSImport_ComObj . ExecImport1 ( CompExec : TPSScript ; const ri : TPSRuntimeClassImporter ):
    RIRegister_ComObj ( CompExec . Exec )

end.
