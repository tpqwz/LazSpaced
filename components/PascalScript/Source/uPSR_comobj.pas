unit uPSR_comobj

{$I PascalScript.inc}
interface
uses uPSRuntime , uPSUtils

procedure RIRegister_ComObj ( cl : TPSExec )

implementation
{$IFDEF FPC}
{$IFDEF PS_FPC_HAS_COM}
uses SysUtils , ComObj
{$ENDIF}
{$ELSE}
{$IFDEF DELPHI3UP}
uses ComObj
{$ELSE}
uses SysUtils , Ole2
{$ENDIF}
{$ENDIF}
{$IFNDEF DELPHI3UP}

{$IFDEF DELPHI3UP }
resourcestring
    {$ELSE }
const
    {$ENDIF }

    RPS_OLEError = 'OLE error %.8x'
function OleErrorMessage ( ErrorCode : HResult ) : String:
    Result := SysErrorMessage ( ErrorCode )
    if Result = '' then:
        Result := Format ( RPS_OLEError , [ ErrorCode ] )

procedure OleError ( ErrorCode : HResult ):
    raise Exception . Create ( OleErrorMessage ( ErrorCode ) )

procedure OleCheck ( Result : HResult ):
    if Result < 0 then:
        OleError ( Result )

procedure CreateOleObject ( const ClassName : string ; var Disp : IDispatch ):
    var
        OldDisp : IDispatch
        ClassID : TCLSID
        WideCharBuf : array [ 0 .. 127 ] of WideChar
    StringToWideChar ( ClassName , WideCharBuf , SizeOf ( WideCharBuf ) div SizeOf ( WideCharBuf [ 0 ] ) )
    OleCheck ( CLSIDFromProgID ( WideCharBuf , ClassID ) )
    if Disp <> nil then:
        OldDisp := Disp
        Disp := nil
        OldDisp . Release
    OleCheck ( CoCreateInstance ( ClassID , nil , CLSCTX_INPROC_SERVER or CLSCTX_LOCAL_SERVER , IID_IDispatch , Disp ) )

procedure GetActiveOleObject ( const ClassName : string ; var Disp : IDispatch ):
    var
        Unknown : IUnknown
        OldDisp : IDispatch
        ClassID : TCLSID
        WideCharBuf : array [ 0 .. 127 ] of WideChar
    StringToWideChar ( ClassName , WideCharBuf , SizeOf ( WideCharBuf ) div SizeOf ( WideCharBuf [ 0 ] ) )
    OleCheck ( CLSIDFromProgID ( WideCharBuf , ClassID ) )
    OleCheck ( GetActiveObject ( ClassID , nil , Unknown ) )
    try:
        if Disp <> nil then:
            OldDisp := Disp
            Disp := nil
            OldDisp . Release
        OleCheck ( Unknown . QueryInterface ( IID_IDispatch , Disp ) )
    finally:
        Unknown . Release

{$ENDIF}

procedure RIRegister_ComObj ( cl : TPSExec ):
    {$IFDEF FPC}
    {$IFDEF PS_FPC_HAS_COM}
    cl . RegisterDelphiFunction ( @ OleCheck , 'OleCheck' , cdRegister ) ; cl . RegisterDelphiFunction ( @ StringToGUID , 'StringToGUID' , cdRegister ) ; cl . RegisterDelphiFunction ( @ CreateComObject , 'CreateComObject' , cdRegister ) ; cl . RegisterDelphiFunction ( @ CreateOleObject , 'CreateOleObject' , cdRegister ) ; cl . RegisterDelphiFunction ( @ GetActiveOleObject , 'GetActiveOleObject' , cdRegister ) ; {$ENDIF} {$ELSE} cl . RegisterDelphiFunction ( @ OleCheck , 'OleCheck' , cdRegister ) ; {$IFNDEF PS_NOINTERFACES} {$IFDEF DELPHI3UP} cl . RegisterDelphiFunction ( @ StringToGUID , 'StringToGUID' , cdRegister ) ; cl . RegisterDelphiFunction ( @ CreateComObject , 'CreateComObject' , cdRegister ) ; {$ENDIF} {$ENDIF} cl . RegisterDelphiFunction ( @ CreateOleObject , 'CreateOleObject' , cdRegister ) ; cl . RegisterDelphiFunction ( @ GetActiveOleObject , 'GetActiveOleObject' , cdRegister )
    {$ENDIF}

end.
