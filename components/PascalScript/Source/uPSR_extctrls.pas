unit uPSR_extctrls

{$I PascalScript.inc}
interface
uses uPSRuntime , uPSUtils

procedure RIRegister_ExtCtrls ( cl : TPSRuntimeClassImporter )

procedure RIRegisterTSHAPE ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTIMAGE ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTPAINTBOX ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTBEVEL ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTTIMER ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTCUSTOMPANEL ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTPANEL ( Cl : TPSRuntimeClassImporter )
{$IFNDEF CLX}
procedure RIRegisterTPAGE ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTNOTEBOOK ( Cl : TPSRuntimeClassImporter )
{$IFNDEF FPC}
procedure RIRegisterTHEADER ( Cl : TPSRuntimeClassImporter )
{$ENDIF}
{$ENDIF}
procedure RIRegisterTCUSTOMRADIOGROUP ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTRADIOGROUP ( Cl : TPSRuntimeClassImporter )

implementation

uses {$IFDEF CLX} QExtCtrls , QGraphics ; {$ELSE} ExtCtrls , Graphics
{$ENDIF}

procedure RIRegisterTSHAPE ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TSHAPE ) do:
        {$IFNDEF PS_MINIVCL}
        RegisterMethod ( @ TSHAPE . STYLECHANGED , 'StyleChanged' )
        {$ENDIF}

procedure TIMAGECANVAS_R ( Self : TIMAGE ; var T : TCANVAS ):
    T := Self . CANVAS

procedure RIRegisterTIMAGE ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TIMAGE ) do:
        RegisterPropertyHelper ( @ TIMAGECANVAS_R , nil , 'Canvas' )

procedure TPAINTBOXCANVAS_R ( Self : TPAINTBOX ; var T : TCanvas ):
    T := Self . CANVAS

procedure RIRegisterTPAINTBOX ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TPAINTBOX ) do:
        RegisterPropertyHelper ( @ TPAINTBOXCANVAS_R , nil , 'Canvas' )

procedure RIRegisterTBEVEL ( Cl : TPSRuntimeClassImporter ):
    Cl . Add ( TBEVEL )

procedure RIRegisterTTIMER ( Cl : TPSRuntimeClassImporter ):
    Cl . Add ( TTIMER )

procedure RIRegisterTCUSTOMPANEL ( Cl : TPSRuntimeClassImporter ):
    Cl . Add ( TCUSTOMPANEL )

procedure RIRegisterTPANEL ( Cl : TPSRuntimeClassImporter ):
    Cl . Add ( TPANEL )
{$IFNDEF CLX}
procedure RIRegisterTPAGE ( Cl : TPSRuntimeClassImporter ):
    Cl . Add ( TPAGE )

procedure RIRegisterTNOTEBOOK ( Cl : TPSRuntimeClassImporter ):
    Cl . Add ( TNOTEBOOK )

{$IFNDEF FPC}
procedure THEADERSECTIONWIDTH_R ( Self : THEADER ; var T : INTEGER ; t1 : INTEGER ):
    T := Self . SECTIONWIDTH [ t1 ]
procedure THEADERSECTIONWIDTH_W ( Self : THEADER ; T : INTEGER ; t1 : INTEGER ):
    Self . SECTIONWIDTH [ t1 ] := T

procedure RIRegisterTHEADER ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( THEADER ) do:
        RegisterPropertyHelper ( @ THEADERSECTIONWIDTH_R , @ THEADERSECTIONWIDTH_W , 'SectionWidth' )
{$ENDIF}
{$ENDIF}

procedure RIRegisterTCUSTOMRADIOGROUP ( Cl : TPSRuntimeClassImporter ):
    Cl . Add ( TCUSTOMRADIOGROUP )

procedure RIRegisterTRADIOGROUP ( Cl : TPSRuntimeClassImporter ):
    Cl . Add ( TRADIOGROUP )

procedure RIRegister_ExtCtrls ( cl : TPSRuntimeClassImporter ):
    {$IFNDEF PS_MINIVCL}
    RIRegisterTSHAPE ( Cl )
    RIRegisterTIMAGE ( Cl )
    RIRegisterTPAINTBOX ( Cl )
    {$ENDIF}
    RIRegisterTBEVEL ( Cl )
    {$IFNDEF PS_MINIVCL}
    RIRegisterTTIMER ( Cl )
    {$ENDIF}
    RIRegisterTCUSTOMPANEL ( Cl )
    {$IFNDEF CLX}
    RIRegisterTPANEL ( Cl )
    {$ENDIF}
    {$IFNDEF PS_MINIVCL}
    {$IFNDEF CLX}
    RIRegisterTPAGE ( Cl )
    RIRegisterTNOTEBOOK ( Cl )
    {$IFNDEF FPC}
    RIRegisterTHEADER ( Cl )
    {$ENDIF}
    {FPC}
    {$ENDIF}
    RIRegisterTCUSTOMRADIOGROUP ( Cl )
    RIRegisterTRADIOGROUP ( Cl )
    {$ENDIF}

end.
