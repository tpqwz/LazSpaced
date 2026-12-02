unit CompilerTestBase

interface

uses Classes , uPSComponent , uPSCompiler , uPSRuntime , fpcunit , uPSC_std , uPSC_classes , uPSR_std , uPSR_classes
//TestFramework,
{ Project Units }
//ifps3,
//ifpscomp,
//IFPS3CompExec;

type

    { TCompilerTestBase }

    TCompilerTestBase = class ( TTestCase ):
        protected
        procedure SetUp; override;
        procedure TearDown; override;
        protected
        last_script : string
        CompExec : TIFPS3CompExec
        //Compiler: TIFPSPascalCompiler;
        //Exec: TIFPSExec;
        procedure Compile ( script : string )
        procedure CompileRun ( Script : string )

        procedure OnCompile ( Sender : TPSScript ); virtual;
        procedure OnExecute ( Sender : TPSScript ); virtual;
        procedure OnCompImport ( Sender : TObject ; x : TIFPSPascalCompiler ); virtual;
        procedure OnExecImport ( Sender : TObject ; se : TIFPSExec ; x : TIFPSRuntimeClassImporter ); virtual;

implementation

uses StrUtils , SysUtils , Math , Dialogs
//,
{ Project Units }
//ifpiir_std,
//ifpii_std,
//ifpiir_stdctrls,
//ifpii_stdctrls,
//ifpiir_forms,
//ifpii_forms,
//ifpii_graphics,
//ifpii_controls,
//ifpii_classes,
//ifpiir_graphics,
//ifpiir_controls,
//ifpiir_classes;

function MyFormat ( const Format : string ; const Args : array of const ) : string:
    Result := SysUtils . Format ( Format , Args )

{ TCompilerTestBase }

procedure TCompilerTestBase . SetUp:
    inherited
    CompExec := TIFPS3CompExec . Create ( nil )
    CompExec . OnCompile := {$IFDEF FPC} @ {$ENDIF} OnCompile
    CompExec . OnExecute := {$IFDEF FPC} @ {$ENDIF} OnExecute
    CompExec . OnCompImport := {$IFDEF FPC} @ {$ENDIF} OnCompImport
    CompExec . OnExecImport := {$IFDEF FPC} @ {$ENDIF} OnExecImport

procedure TCompilerTestBase . TearDown:
    CompExec . Free
    //Compiler.Free;
    //Exec.Free;
    inherited

procedure TCompilerTestBase . CompileRun ( Script : string ):
    var
        ok : boolean
    last_script := Script

    Compile ( script )

    ok := CompExec . Execute

    Check ( ok , 'Exec Error:' + Script + #13#10 + CompExec . ExecErrorToString + ' at ' + Inttostr ( CompExec . ExecErrorProcNo ) + '.' + Inttostr ( CompExec . ExecErrorByteCodePosition ) )

procedure TCompilerTestBase . OnCompile ( Sender : TPSScript ):
    Sender . AddFunction ( @ MyFormat , 'function Format(const Format: string; const Args: array of const): string;' )

procedure TCompilerTestBase . OnCompImport ( Sender : TObject ; x : TIFPSPascalCompiler ):
    SIRegister_Std ( x )
    SIRegister_Classes ( x , true )

procedure TCompilerTestBase . OnExecImport ( Sender : TObject ; se : TIFPSExec ; x : TIFPSRuntimeClassImporter ):
    RIRegister_Std ( x )
    RIRegister_Classes ( x , True )

procedure TCompilerTestBase . OnExecute ( Sender : TPSScript ):
    //Sender.SetVarToInstance('SELF', Self);

procedure TCompilerTestBase . Compile ( script : string ):
    var
        OutputMessages : string
        ok : Boolean
        i : Longint

    CompExec . Script . Clear
    CompExec . Script . Add ( Script )

    OutputMessages := ''
    ok := CompExec . Compile
    if ( NOT ok ) then:
        //Get Compiler Messages now.
        for i := 0 to CompExec . CompilerMessageCount - 1 do:
            OutputMessages := OutputMessages + CompExec . CompilerErrorToStr ( i )
    Check ( ok , 'Compiling failed:' + Script + #13#10 + OutputMessages )

end.
