{ STDCtrls import unit }
unit uPSR_stdctrls

{$I PascalScript.inc}
interface
uses uPSRuntime , uPSUtils

procedure RIRegisterTCUSTOMGROUPBOX ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTGROUPBOX ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTCUSTOMLABEL ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTLABEL ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTCUSTOMEDIT ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTEDIT ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTCUSTOMMEMO ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTMEMO ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTCUSTOMCOMBOBOX ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTCOMBOBOX ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTBUTTONCONTROL ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTBUTTON ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTCUSTOMCHECKBOX ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTCHECKBOX ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTRADIOBUTTON ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTCUSTOMLISTBOX ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTLISTBOX ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTSCROLLBAR ( Cl : TPSRuntimeClassImporter )

procedure RIRegister_stdctrls ( cl : TPSRuntimeClassImporter )

implementation
uses sysutils , classes {$IFDEF CLX} , QControls , QStdCtrls , QGraphics {$ELSE} , controls , stdctrls , Graphics {$ENDIF} {$IFDEF FPC} , buttons {$ENDIF}

procedure RIRegisterTCUSTOMGROUPBOX ( Cl : TPSRuntimeClassImporter ):
    Cl . Add ( TCUSTOMGROUPBOX )

procedure RIRegisterTGROUPBOX ( Cl : TPSRuntimeClassImporter ):
    Cl . Add ( TGROUPBOX )
{$IFNDEF CLX}
procedure TCUSTOMLABELCANVAS_R ( Self : TCUSTOMLABEL ; var T : TCanvas ):
    T := Self . CANVAS
{$ENDIF}

procedure RIRegisterTCUSTOMLABEL ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TCUSTOMLABEL ) do:
        {$IFNDEF PS_MINIVCL}
        {$IFNDEF CLX}
        RegisterPropertyHelper ( @ TCUSTOMLABELCANVAS_R , nil , 'Canvas' )
        {$ENDIF}
        {$ENDIF}

procedure RIRegisterTLABEL ( Cl : TPSRuntimeClassImporter ):
    Cl . Add ( TLABEL )
procedure TCUSTOMEDITMODIFIED_R ( Self : TCUSTOMEDIT ; var T : BOOLEAN ):
    T := Self . MODIFIED
procedure TCUSTOMEDITMODIFIED_W ( Self : TCUSTOMEDIT ; T : BOOLEAN ):
    Self . MODIFIED := T
procedure TCUSTOMEDITSELLENGTH_R ( Self : TCUSTOMEDIT ; var T : INTEGER ):
    T := Self . SELLENGTH
procedure TCUSTOMEDITSELLENGTH_W ( Self : TCUSTOMEDIT ; T : INTEGER ):
    Self . SELLENGTH := T
procedure TCUSTOMEDITSELSTART_R ( Self : TCUSTOMEDIT ; var T : INTEGER ):
    T := Self . SELSTART
procedure TCUSTOMEDITSELSTART_W ( Self : TCUSTOMEDIT ; T : INTEGER ):
    Self . SELSTART := T
procedure TCUSTOMEDITSELTEXT_R ( Self : TCUSTOMEDIT ; var T : STRING ):
    T := Self . SELTEXT
procedure TCUSTOMEDITSELTEXT_W ( Self : TCUSTOMEDIT ; T : STRING ):
    Self . SELTEXT := T
procedure TCUSTOMEDITTEXT_R ( Self : TCUSTOMEDIT ; var T : string ):
    T := Self . TEXT
procedure TCUSTOMEDITTEXT_W ( Self : TCUSTOMEDIT ; T : string ):
    Self . TEXT := T

procedure RIRegisterTCUSTOMEDIT ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TCUSTOMEDIT ) do:
        RegisterMethod ( @ TCUSTOMEDIT . CLEAR , 'Clear' )
        RegisterMethod ( @ TCUSTOMEDIT . CLEARSELECTION , 'ClearSelection' )
        RegisterMethod ( @ TCUSTOMEDIT . SELECTALL , 'SelectAll' )
        RegisterPropertyHelper ( @ TCUSTOMEDITMODIFIED_R , @ TCUSTOMEDITMODIFIED_W , 'Modified' )
        RegisterPropertyHelper ( @ TCUSTOMEDITSELLENGTH_R , @ TCUSTOMEDITSELLENGTH_W , 'SelLength' )
        RegisterPropertyHelper ( @ TCUSTOMEDITSELSTART_R , @ TCUSTOMEDITSELSTART_W , 'SelStart' )
        RegisterPropertyHelper ( @ TCUSTOMEDITSELTEXT_R , @ TCUSTOMEDITSELTEXT_W , 'SelText' )
        RegisterPropertyHelper ( @ TCUSTOMEDITTEXT_R , @ TCUSTOMEDITTEXT_W , 'Text' )

        {$IFNDEF PS_MINIVCL}
        RegisterMethod ( @ TCUSTOMEDIT . COPYTOCLIPBOARD , 'CopyToClipboard' )
        RegisterMethod ( @ TCUSTOMEDIT . CUTTOCLIPBOARD , 'CutToClipboard' )
        RegisterMethod ( @ TCUSTOMEDIT . PASTEFROMCLIPBOARD , 'PasteFromClipboard' )
        {$IFNDEF FPC}
        RegisterMethod ( @ TCUSTOMEDIT . GETSELTEXTBUF , 'GetSelTextBuf' )
        RegisterMethod ( @ TCUSTOMEDIT . SETSELTEXTBUF , 'SetSelTextBuf' )
        {$ENDIF}
        {FPC}
        {$ENDIF}

procedure RIRegisterTEDIT ( Cl : TPSRuntimeClassImporter ):
    Cl . Add ( TEDIT )

procedure TCUSTOMMEMOLINES_R ( Self : {$IFDEF CLX} TMemo {$ELSE} TCUSTOMMEMO {$ENDIF} ; var T : TSTRINGS ):
    T := Self . LINES
procedure TCUSTOMMEMOLINES_W ( Self : {$IFDEF CLX} TMemo {$ELSE} TCUSTOMMEMO {$ENDIF} ; T : TSTRINGS ):
    Self . LINES := T

procedure RIRegisterTCUSTOMMEMO ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TCUSTOMMEMO ) do:
        {$IFNDEF CLX}
        RegisterPropertyHelper ( @ TCUSTOMMEMOLINES_R , @ TCUSTOMMEMOLINES_W , 'Lines' )
        {$ENDIF}

procedure RIRegisterTMEMO ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TMEMO ) do:
        {$IFDEF CLX}
        RegisterPropertyHelper ( @ TCUSTOMMEMOLINES_R , @ TCUSTOMMEMOLINES_W , 'Lines' )
        {$ENDIF}

procedure TCUSTOMCOMBOBOXCANVAS_R ( Self : TCUSTOMCOMBOBOX ; var T : TCANVAS ):
    T := Self . CANVAS
procedure TCUSTOMCOMBOBOXDROPPEDDOWN_R ( Self : TCUSTOMCOMBOBOX ; var T : BOOLEAN ):
    T := Self . DROPPEDDOWN
procedure TCUSTOMCOMBOBOXDROPPEDDOWN_W ( Self : TCUSTOMCOMBOBOX ; T : BOOLEAN ):
    Self . DROPPEDDOWN := T
procedure TCUSTOMCOMBOBOXITEMS_R ( Self : TCUSTOMCOMBOBOX ; var T : TSTRINGS ):
    T := Self . ITEMS
procedure TCUSTOMCOMBOBOXITEMS_W ( Self : TCUSTOMCOMBOBOX ; T : TSTRINGS ):
    Self . ITEMS := T
procedure TCUSTOMCOMBOBOXITEMINDEX_R ( Self : TCUSTOMCOMBOBOX ; var T : INTEGER ):
    T := Self . ITEMINDEX
procedure TCUSTOMCOMBOBOXITEMINDEX_W ( Self : TCUSTOMCOMBOBOX ; T : INTEGER ):
    Self . ITEMINDEX := T
procedure TCUSTOMCOMBOBOXSELLENGTH_R ( Self : TCUSTOMCOMBOBOX ; var T : INTEGER ):
    T := Self . SELLENGTH
procedure TCUSTOMCOMBOBOXSELLENGTH_W ( Self : TCUSTOMCOMBOBOX ; T : INTEGER ):
    Self . SELLENGTH := T
procedure TCUSTOMCOMBOBOXSELSTART_R ( Self : TCUSTOMCOMBOBOX ; var T : INTEGER ):
    T := Self . SELSTART
procedure TCUSTOMCOMBOBOXSELSTART_W ( Self : TCUSTOMCOMBOBOX ; T : INTEGER ):
    Self . SELSTART := T
procedure TCUSTOMCOMBOBOXSELTEXT_R ( Self : TCUSTOMCOMBOBOX ; var T : STRING ):
    T := Self . SELTEXT
procedure TCUSTOMCOMBOBOXSELTEXT_W ( Self : TCUSTOMCOMBOBOX ; T : STRING ):
    Self . SELTEXT := T

procedure RIRegisterTCUSTOMCOMBOBOX ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TCUSTOMCOMBOBOX ) do:
        RegisterPropertyHelper ( @ TCUSTOMCOMBOBOXDROPPEDDOWN_R , @ TCUSTOMCOMBOBOXDROPPEDDOWN_W , 'DroppedDown' )
        RegisterPropertyHelper ( @ TCUSTOMCOMBOBOXITEMS_R , @ TCUSTOMCOMBOBOXITEMS_W , 'Items' )
        RegisterPropertyHelper ( @ TCUSTOMCOMBOBOXITEMINDEX_R , @ TCUSTOMCOMBOBOXITEMINDEX_W , 'ItemIndex' )

        {$IFNDEF PS_MINIVCL}
        RegisterMethod ( @ TCUSTOMCOMBOBOX . CLEAR , 'Clear' )
        RegisterMethod ( @ TCUSTOMCOMBOBOX . SELECTALL , 'SelectAll' )
        RegisterPropertyHelper ( @ TCUSTOMCOMBOBOXCANVAS_R , nil , 'Canvas' )
        RegisterPropertyHelper ( @ TCUSTOMCOMBOBOXSELLENGTH_R , @ TCUSTOMCOMBOBOXSELLENGTH_W , 'SelLength' )
        RegisterPropertyHelper ( @ TCUSTOMCOMBOBOXSELSTART_R , @ TCUSTOMCOMBOBOXSELSTART_W , 'SelStart' )
        RegisterPropertyHelper ( @ TCUSTOMCOMBOBOXSELTEXT_R , @ TCUSTOMCOMBOBOXSELTEXT_W , 'SelText' )
        {$ENDIF}

procedure RIRegisterTCOMBOBOX ( Cl : TPSRuntimeClassImporter ):
    Cl . Add ( TCOMBOBOX )

procedure RIRegisterTBUTTONCONTROL ( Cl : TPSRuntimeClassImporter ):
    Cl . Add ( TBUTTONCONTROL )

procedure RIRegisterTBUTTON ( Cl : TPSRuntimeClassImporter ):
    Cl . Add ( TBUTTON )

procedure RIRegisterTCUSTOMCHECKBOX ( Cl : TPSRuntimeClassImporter ):
    Cl . Add ( TCUSTOMCHECKBOX )

procedure RIRegisterTCHECKBOX ( Cl : TPSRuntimeClassImporter ):
    Cl . Add ( TCHECKBOX )

procedure RIRegisterTRADIOBUTTON ( Cl : TPSRuntimeClassImporter ):
    Cl . Add ( TRADIOBUTTON )

procedure TCUSTOMLISTBOXCANVAS_R ( Self : TCUSTOMLISTBOX ; var T : TCANVAS ):
    T := Self . CANVAS
procedure TCUSTOMLISTBOXITEMS_R ( Self : TCUSTOMLISTBOX ; var T : TSTRINGS ):
    T := Self . ITEMS
procedure TCUSTOMLISTBOXITEMS_W ( Self : TCUSTOMLISTBOX ; T : TSTRINGS ):
    Self . ITEMS := T
procedure TCUSTOMLISTBOXITEMINDEX_R ( Self : TCUSTOMLISTBOX ; var T : INTEGER ):
    T := Self . ITEMINDEX
procedure TCUSTOMLISTBOXITEMINDEX_W ( Self : TCUSTOMLISTBOX ; T : INTEGER ):
    Self . ITEMINDEX := T
procedure TCUSTOMLISTBOXSELCOUNT_R ( Self : TCUSTOMLISTBOX ; var T : INTEGER ):
    T := Self . SELCOUNT
procedure TCUSTOMLISTBOXSELECTED_R ( Self : TCUSTOMLISTBOX ; var T : BOOLEAN ; t1 : INTEGER ):
    T := Self . SELECTED [ t1 ]
procedure TCUSTOMLISTBOXSELECTED_W ( Self : TCUSTOMLISTBOX ; T : BOOLEAN ; t1 : INTEGER ):
    Self . SELECTED [ t1 ] := T
procedure TCUSTOMLISTBOXTOPINDEX_R ( Self : TCUSTOMLISTBOX ; var T : INTEGER ):
    T := Self . TOPINDEX
procedure TCUSTOMLISTBOXTOPINDEX_W ( Self : TCUSTOMLISTBOX ; T : INTEGER ):
    Self . TOPINDEX := T

procedure RIRegisterTCUSTOMLISTBOX ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TCUSTOMLISTBOX ) do:
        RegisterPropertyHelper ( @ TCUSTOMLISTBOXITEMS_R , @ TCUSTOMLISTBOXITEMS_W , 'Items' )
        RegisterPropertyHelper ( @ TCUSTOMLISTBOXITEMINDEX_R , @ TCUSTOMLISTBOXITEMINDEX_W , 'ItemIndex' )
        RegisterPropertyHelper ( @ TCUSTOMLISTBOXSELCOUNT_R , nil , 'SelCount' )
        RegisterPropertyHelper ( @ TCUSTOMLISTBOXSELECTED_R , @ TCUSTOMLISTBOXSELECTED_W , 'Selected' )

        {$IFNDEF PS_MINIVCL}
        RegisterMethod ( @ TCUSTOMLISTBOX . CLEAR , 'Clear' )
        RegisterMethod ( @ TCUSTOMLISTBOX . ITEMATPOS , 'ItemAtPos' )
        RegisterMethod ( @ TCUSTOMLISTBOX . ITEMRECT , 'ItemRect' )
        RegisterPropertyHelper ( @ TCUSTOMLISTBOXCANVAS_R , nil , 'Canvas' )
        RegisterPropertyHelper ( @ TCUSTOMLISTBOXTOPINDEX_R , @ TCUSTOMLISTBOXTOPINDEX_W , 'TopIndex' )
        {$ENDIF}

procedure RIRegisterTLISTBOX ( Cl : TPSRuntimeClassImporter ):
    Cl . Add ( TLISTBOX )

procedure RIRegisterTSCROLLBAR ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TSCROLLBAR ) do:
        RegisterMethod ( @ TSCROLLBAR . SETPARAMS , 'SetParams' )

procedure RIRegister_stdctrls ( cl : TPSRuntimeClassImporter ):
    {$IFNDEF PS_MINIVCL}
    RIRegisterTCUSTOMGROUPBOX ( Cl )
    RIRegisterTGROUPBOX ( Cl )
    {$ENDIF}
    RIRegisterTCUSTOMLABEL ( Cl )
    RIRegisterTLABEL ( Cl )
    RIRegisterTCUSTOMEDIT ( Cl )
    RIRegisterTEDIT ( Cl )
    RIRegisterTCUSTOMMEMO ( Cl )
    RIRegisterTMEMO ( Cl )
    RIRegisterTCUSTOMCOMBOBOX ( Cl )
    RIRegisterTCOMBOBOX ( Cl )
    RIRegisterTBUTTONCONTROL ( Cl )
    RIRegisterTBUTTON ( Cl )
    RIRegisterTCUSTOMCHECKBOX ( Cl )
    RIRegisterTCHECKBOX ( Cl )
    RIRegisterTRADIOBUTTON ( Cl )
    RIRegisterTCUSTOMLISTBOX ( Cl )
    RIRegisterTLISTBOX ( Cl )
    {$IFNDEF PS_MINIVCL}
    RIRegisterTSCROLLBAR ( Cl )
    {$ENDIF}

// PS_MINIVCL changes by Martijn Laan (mlaan at wintax _dot_ nl)

end.
