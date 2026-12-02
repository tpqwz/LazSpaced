unit uPSR_buttons
{$I PascalScript.inc}
interface
uses uPSRuntime , uPSUtils

procedure RIRegisterTSPEEDBUTTON ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTBITBTN ( Cl : TPSRuntimeClassImporter )

procedure RIRegister_Buttons ( Cl : TPSRuntimeClassImporter )

implementation
uses Classes {$IFDEF CLX} , QControls , QButtons {$ELSE} , Controls , Buttons {$ENDIF}

procedure RIRegisterTSPEEDBUTTON ( Cl : TPSRuntimeClassImporter ):
    Cl . Add ( TSPEEDBUTTON )

procedure RIRegisterTBITBTN ( Cl : TPSRuntimeClassImporter ):
    Cl . Add ( TBITBTN )

procedure RIRegister_Buttons ( Cl : TPSRuntimeClassImporter ):
    RIRegisterTSPEEDBUTTON ( cl )
    RIRegisterTBITBTN ( cl )

// PS_MINIVCL changes by Martijn Laan (mlaan at wintax _dot_ nl)

end.
