{runtime DB support}
Unit uPSR_DB
{$I PascalScript.inc}
interface
Uses uPSRuntime , uPSUtils , SysUtils

procedure RIRegisterTDATASET ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTPARAMS ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTPARAM ( Cl : TPSRuntimeClassImporter )

{$IFNDEF FPC}
procedure RIRegisterTGUIDFIELD ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTVARIANTFIELD ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTREFERENCEFIELD ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTDATASETFIELD ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTARRAYFIELD ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTADTFIELD ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTOBJECTFIELD ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTWIDESTRINGFIELD ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTFIELDLIST ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTFIELDDEFLIST ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTFLATLIST ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTDEFCOLLECTION ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTNAMEDITEM ( Cl : TPSRuntimeClassImporter )

{$IFDEF DELPHI6UP}
procedure RIRegisterTFMTBCDFIELD ( Cl : TPSRuntimeClassImporter )
{$ENDIF}
procedure RIRegisterTBCDFIELD ( Cl : TPSRuntimeClassImporter )

{$ENDIF}

procedure RIRegisterTGRAPHICFIELD ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTMEMOFIELD ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTBLOBFIELD ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTVARBYTESFIELD ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTBYTESFIELD ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTBINARYFIELD ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTTIMEFIELD ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTDATEFIELD ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTDATETIMEFIELD ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTBOOLEANFIELD ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTCURRENCYFIELD ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTFLOATFIELD ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTAUTOINCFIELD ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTWORDFIELD ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTLARGEINTFIELD ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTSMALLINTFIELD ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTINTEGERFIELD ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTNUMERICFIELD ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTSTRINGFIELD ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTFIELD ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTLOOKUPLIST ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTFIELDS ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTINDEXDEFS ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTINDEXDEF ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTFIELDDEFS ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTFIELDDEF ( Cl : TPSRuntimeClassImporter )
procedure RIRegister_DB ( CL : TPSRuntimeClassImporter )

implementation
Uses DB , {$IFDEF DELPHI6UP} {$IFNDEF FPC} FMTBcd , MaskUtils , {$ENDIF} {$ENDIF} Classes

procedure TDATASETONPOSTERROR_W ( Self : TDATASET ; const T : TDATASETERROREVENT ):
    Self . ONPOSTERROR := T

procedure TDATASETONPOSTERROR_R ( Self : TDATASET ; var T : TDATASETERROREVENT ):
    T := Self . ONPOSTERROR

procedure TDATASETONNEWRECORD_W ( Self : TDATASET ; const T : TDATASETNOTIFYEVENT ):
    Self . ONNEWRECORD := T

procedure TDATASETONNEWRECORD_R ( Self : TDATASET ; var T : TDATASETNOTIFYEVENT ):
    T := Self . ONNEWRECORD

procedure TDATASETONFILTERRECORD_W ( Self : TDATASET ; const T : TFILTERRECORDEVENT ):
    Self . ONFILTERRECORD := T

procedure TDATASETONFILTERRECORD_R ( Self : TDATASET ; var T : TFILTERRECORDEVENT ):
    T := Self . ONFILTERRECORD

procedure TDATASETONEDITERROR_W ( Self : TDATASET ; const T : TDATASETERROREVENT ):
    Self . ONEDITERROR := T

procedure TDATASETONEDITERROR_R ( Self : TDATASET ; var T : TDATASETERROREVENT ):
    T := Self . ONEDITERROR

procedure TDATASETONDELETEERROR_W ( Self : TDATASET ; const T : TDATASETERROREVENT ):
    Self . ONDELETEERROR := T

procedure TDATASETONDELETEERROR_R ( Self : TDATASET ; var T : TDATASETERROREVENT ):
    T := Self . ONDELETEERROR

procedure TDATASETONCALCFIELDS_W ( Self : TDATASET ; const T : TDATASETNOTIFYEVENT ):
    Self . ONCALCFIELDS := T

procedure TDATASETONCALCFIELDS_R ( Self : TDATASET ; var T : TDATASETNOTIFYEVENT ):
    T := Self . ONCALCFIELDS

{$IFNDEF FPC}
procedure TDATASETAFTERREFRESH_W ( Self : TDATASET ; const T : TDATASETNOTIFYEVENT ):
    Self . AFTERREFRESH := T

procedure TDATASETAFTERREFRESH_R ( Self : TDATASET ; var T : TDATASETNOTIFYEVENT ):
    T := Self . AFTERREFRESH

procedure TDATASETBEFOREREFRESH_W ( Self : TDATASET ; const T : TDATASETNOTIFYEVENT ):
    Self . BEFOREREFRESH := T

procedure TDATASETBEFOREREFRESH_R ( Self : TDATASET ; var T : TDATASETNOTIFYEVENT ):
    T := Self . BEFOREREFRESH

{$ENDIF}

procedure TDATASETAFTERSCROLL_W ( Self : TDATASET ; const T : TDATASETNOTIFYEVENT ):
    Self . AFTERSCROLL := T

procedure TDATASETAFTERSCROLL_R ( Self : TDATASET ; var T : TDATASETNOTIFYEVENT ):
    T := Self . AFTERSCROLL

procedure TDATASETBEFORESCROLL_W ( Self : TDATASET ; const T : TDATASETNOTIFYEVENT ):
    Self . BEFORESCROLL := T

procedure TDATASETBEFORESCROLL_R ( Self : TDATASET ; var T : TDATASETNOTIFYEVENT ):
    T := Self . BEFORESCROLL

procedure TDATASETAFTERDELETE_W ( Self : TDATASET ; const T : TDATASETNOTIFYEVENT ):
    Self . AFTERDELETE := T

procedure TDATASETAFTERDELETE_R ( Self : TDATASET ; var T : TDATASETNOTIFYEVENT ):
    T := Self . AFTERDELETE

procedure TDATASETBEFOREDELETE_W ( Self : TDATASET ; const T : TDATASETNOTIFYEVENT ):
    Self . BEFOREDELETE := T

procedure TDATASETBEFOREDELETE_R ( Self : TDATASET ; var T : TDATASETNOTIFYEVENT ):
    T := Self . BEFOREDELETE

procedure TDATASETAFTERCANCEL_W ( Self : TDATASET ; const T : TDATASETNOTIFYEVENT ):
    Self . AFTERCANCEL := T

procedure TDATASETAFTERCANCEL_R ( Self : TDATASET ; var T : TDATASETNOTIFYEVENT ):
    T := Self . AFTERCANCEL

procedure TDATASETBEFORECANCEL_W ( Self : TDATASET ; const T : TDATASETNOTIFYEVENT ):
    Self . BEFORECANCEL := T

procedure TDATASETBEFORECANCEL_R ( Self : TDATASET ; var T : TDATASETNOTIFYEVENT ):
    T := Self . BEFORECANCEL

procedure TDATASETAFTERPOST_W ( Self : TDATASET ; const T : TDATASETNOTIFYEVENT ):
    Self . AFTERPOST := T

procedure TDATASETAFTERPOST_R ( Self : TDATASET ; var T : TDATASETNOTIFYEVENT ):
    T := Self . AFTERPOST

procedure TDATASETBEFOREPOST_W ( Self : TDATASET ; const T : TDATASETNOTIFYEVENT ):
    Self . BEFOREPOST := T

procedure TDATASETBEFOREPOST_R ( Self : TDATASET ; var T : TDATASETNOTIFYEVENT ):
    T := Self . BEFOREPOST

procedure TDATASETAFTEREDIT_W ( Self : TDATASET ; const T : TDATASETNOTIFYEVENT ):
    Self . AFTEREDIT := T

procedure TDATASETAFTEREDIT_R ( Self : TDATASET ; var T : TDATASETNOTIFYEVENT ):
    T := Self . AFTEREDIT

procedure TDATASETBEFOREEDIT_W ( Self : TDATASET ; const T : TDATASETNOTIFYEVENT ):
    Self . BEFOREEDIT := T

procedure TDATASETBEFOREEDIT_R ( Self : TDATASET ; var T : TDATASETNOTIFYEVENT ):
    T := Self . BEFOREEDIT

procedure TDATASETAFTERINSERT_W ( Self : TDATASET ; const T : TDATASETNOTIFYEVENT ):
    Self . AFTERINSERT := T

procedure TDATASETAFTERINSERT_R ( Self : TDATASET ; var T : TDATASETNOTIFYEVENT ):
    T := Self . AFTERINSERT

procedure TDATASETBEFOREINSERT_W ( Self : TDATASET ; const T : TDATASETNOTIFYEVENT ):
    Self . BEFOREINSERT := T

procedure TDATASETBEFOREINSERT_R ( Self : TDATASET ; var T : TDATASETNOTIFYEVENT ):
    T := Self . BEFOREINSERT

procedure TDATASETAFTERCLOSE_W ( Self : TDATASET ; const T : TDATASETNOTIFYEVENT ):
    Self . AFTERCLOSE := T

procedure TDATASETAFTERCLOSE_R ( Self : TDATASET ; var T : TDATASETNOTIFYEVENT ):
    T := Self . AFTERCLOSE

procedure TDATASETBEFORECLOSE_W ( Self : TDATASET ; const T : TDATASETNOTIFYEVENT ):
    Self . BEFORECLOSE := T

procedure TDATASETBEFORECLOSE_R ( Self : TDATASET ; var T : TDATASETNOTIFYEVENT ):
    T := Self . BEFORECLOSE

procedure TDATASETAFTEROPEN_W ( Self : TDATASET ; const T : TDATASETNOTIFYEVENT ):
    Self . AFTEROPEN := T

procedure TDATASETAFTEROPEN_R ( Self : TDATASET ; var T : TDATASETNOTIFYEVENT ):
    T := Self . AFTEROPEN

procedure TDATASETBEFOREOPEN_W ( Self : TDATASET ; const T : TDATASETNOTIFYEVENT ):
    Self . BEFOREOPEN := T

procedure TDATASETBEFOREOPEN_R ( Self : TDATASET ; var T : TDATASETNOTIFYEVENT ):
    T := Self . BEFOREOPEN

procedure TDATASETAUTOCALCFIELDS_W ( Self : TDATASET ; const T : BOOLEAN ):
    Self . AUTOCALCFIELDS := T

procedure TDATASETAUTOCALCFIELDS_R ( Self : TDATASET ; var T : BOOLEAN ):
    T := Self . AUTOCALCFIELDS

procedure TDATASETACTIVE_W ( Self : TDATASET ; const T : BOOLEAN ):
    Self . ACTIVE := T

procedure TDATASETACTIVE_R ( Self : TDATASET ; var T : BOOLEAN ):
    T := Self . ACTIVE

procedure TDATASETFILTEROPTIONS_W ( Self : TDATASET ; const T : TFILTEROPTIONS ):
    Self . FILTEROPTIONS := T

procedure TDATASETFILTEROPTIONS_R ( Self : TDATASET ; var T : TFILTEROPTIONS ):
    T := Self . FILTEROPTIONS

procedure TDATASETFILTERED_W ( Self : TDATASET ; const T : BOOLEAN ):
    Self . FILTERED := T

procedure TDATASETFILTERED_R ( Self : TDATASET ; var T : BOOLEAN ):
    T := Self . FILTERED

procedure TDATASETFILTER_W ( Self : TDATASET ; const T : String ):
    Self . FILTER := T

procedure TDATASETFILTER_R ( Self : TDATASET ; var T : String ):
    T := Self . FILTER

procedure TDATASETSTATE_R ( Self : TDATASET ; var T : TDATASETSTATE ):
    T := Self . STATE

{$IFNDEF FPC}
procedure TDATASETSPARSEARRAYS_W ( Self : TDATASET ; const T : BOOLEAN ):
    Self . SPARSEARRAYS := T

procedure TDATASETSPARSEARRAYS_R ( Self : TDATASET ; var T : BOOLEAN ):
    T := Self . SPARSEARRAYS
{$ENDIF}

procedure TDATASETRECORDSIZE_R ( Self : TDATASET ; var T : WORD ):
    T := Self . RECORDSIZE

procedure TDATASETRECNO_W ( Self : TDATASET ; const T : INTEGER ):
    Self . RECNO := T

procedure TDATASETRECNO_R ( Self : TDATASET ; var T : INTEGER ):
    T := Self . RECNO

procedure TDATASETRECORDCOUNT_R ( Self : TDATASET ; var T : INTEGER ):
    T := Self . RECORDCOUNT

{$IFNDEF FPC}
procedure TDATASETOBJECTVIEW_W ( Self : TDATASET ; const T : BOOLEAN ):
    Self . OBJECTVIEW := T

procedure TDATASETOBJECTVIEW_R ( Self : TDATASET ; var T : BOOLEAN ):
    T := Self . OBJECTVIEW
{$ENDIF}

procedure TDATASETMODIFIED_R ( Self : TDATASET ; var T : BOOLEAN ):
    T := Self . MODIFIED

{$IFDEF DELPHI6UP}
procedure TDATASETISUNIDIRECTIONAL_R ( Self : TDATASET ; var T : BOOLEAN ):
    T := Self . ISUNIDIRECTIONAL
{$ENDIF}

procedure TDATASETFOUND_R ( Self : TDATASET ; var T : BOOLEAN ):
    T := Self . FOUND

procedure TDATASETFIELDVALUES_W ( Self : TDATASET ; const T : VARIANT ; const t1 : String ):
    Self . FIELDVALUES [ t1 ] := T

procedure TDATASETFIELDVALUES_R ( Self : TDATASET ; var T : VARIANT ; const t1 : String ):
    T := Self . FIELDVALUES [ t1 ]

procedure TDATASETFIELDS_R ( Self : TDATASET ; var T : TFIELDS ):
    T := Self . FIELDS

{$IFNDEF FPC}

procedure TDATASETFIELDLIST_R ( Self : TDATASET ; var T : TFIELDLIST ):
    T := Self . FIELDLIST

procedure TDATASETFIELDDEFLIST_R ( Self : TDATASET ; var T : TFIELDDEFLIST ):
    T := Self . FIELDDEFLIST

procedure TDATASETFIELDDEFS_W ( Self : TDATASET ; const T : TFIELDDEFS ):
    Self . FIELDDEFS := T

procedure TDATASETFIELDDEFS_R ( Self : TDATASET ; var T : TFIELDDEFS ):
    T := Self . FIELDDEFS

procedure TDATASETBLOCKREADSIZE_W ( Self : TDATASET ; const T : INTEGER ):
    Self . BLOCKREADSIZE := T

procedure TDATASETBLOCKREADSIZE_R ( Self : TDATASET ; var T : INTEGER ):
    T := Self . BLOCKREADSIZE

procedure TDATASETDESIGNER_R ( Self : TDATASET ; var T : TDATASETDESIGNER ):
    T := Self . DESIGNER

procedure TDATASETDATASETFIELD_W ( Self : TDATASET ; const T : TDATASETFIELD ):
    Self . DATASETFIELD := T

procedure TDATASETDATASETFIELD_R ( Self : TDATASET ; var T : TDATASETFIELD ):
    T := Self . DATASETFIELD

procedure TDATASETAGGFIELDS_R ( Self : TDATASET ; var T : TFIELDS ):
    T := Self . AGGFIELDS

{$ENDIF}

procedure TDATASETFIELDCOUNT_R ( Self : TDATASET ; var T : INTEGER ):
    T := Self . FIELDCOUNT

procedure TDATASETEOF_R ( Self : TDATASET ; var T : BOOLEAN ):
    T := Self . EOF

procedure TDATASETDEFAULTFIELDS_R ( Self : TDATASET ; var T : BOOLEAN ):
    T := Self . DEFAULTFIELDS

procedure TDATASETDATASOURCE_R ( Self : TDATASET ; var T : TDATASOURCE ):
    T := Self . DATASOURCE

procedure TDATASETCANMODIFY_R ( Self : TDATASET ; var T : BOOLEAN ):
    T := Self . CANMODIFY

//procedure TDATASETBOOKMARK_W(Self: TDATASET; const T: TBOOKMARKSTR);
//begin Self.BOOKMARK := T; end;

//procedure TDATASETBOOKMARK_R(Self: TDATASET; var T: TBOOKMARKSTR);
//begin T := Self.BOOKMARK; end;

procedure TDATASETBOF_R ( Self : TDATASET ; var T : BOOLEAN ):
    T := Self . BOF

procedure TPARAMSPARAMVALUES_W ( Self : TPARAMS ; const T : VARIANT ; const t1 : String ):
    Self . PARAMVALUES [ t1 ] := T

procedure TPARAMSPARAMVALUES_R ( Self : TPARAMS ; var T : VARIANT ; const t1 : String ):
    T := Self . PARAMVALUES [ t1 ]

procedure TPARAMSITEMS_W ( Self : TPARAMS ; const T : TPARAM ; const t1 : INTEGER ):
    Self . ITEMS [ t1 ] := T

procedure TPARAMSITEMS_R ( Self : TPARAMS ; var T : TPARAM ; const t1 : INTEGER ):
    T := Self . ITEMS [ t1 ]

procedure TPARAMVALUE_W ( Self : TPARAM ; const T : VARIANT ):
    Self . VALUE := T

procedure TPARAMVALUE_R ( Self : TPARAM ; var T : VARIANT ):
    T := Self . VALUE

{$IFDEF DELPHI6UP}
procedure TPARAMSIZE_W ( Self : TPARAM ; const T : INTEGER ):
    Self . SIZE := T

procedure TPARAMSIZE_R ( Self : TPARAM ; var T : INTEGER ):
    T := Self . SIZE
{$ENDIF}

procedure TPARAMPARAMTYPE_W ( Self : TPARAM ; const T : TPARAMTYPE ):
    Self . PARAMTYPE := T

procedure TPARAMPARAMTYPE_R ( Self : TPARAM ; var T : TPARAMTYPE ):
    T := Self . PARAMTYPE

procedure TPARAMNAME_W ( Self : TPARAM ; const T : String ):
    Self . NAME := T

procedure TPARAMNAME_R ( Self : TPARAM ; var T : String ):
    T := Self . NAME

{$IFDEF DELPHI6UP}
procedure TPARAMNUMERICSCALE_W ( Self : TPARAM ; const T : INTEGER ):
    Self . NUMERICSCALE := T

procedure TPARAMNUMERICSCALE_R ( Self : TPARAM ; var T : INTEGER ):
    T := Self . NUMERICSCALE
{$ENDIF}
{$IFDEF DELPHI6UP}

procedure TPARAMPRECISION_W ( Self : TPARAM ; const T : INTEGER ):
    Self . PRECISION := T

procedure TPARAMPRECISION_R ( Self : TPARAM ; var T : INTEGER ):
    T := Self . PRECISION
{$ENDIF}
procedure TPARAMDATATYPE_W ( Self : TPARAM ; const T : TFIELDTYPE ):
    Self . DATATYPE := T

procedure TPARAMDATATYPE_R ( Self : TPARAM ; var T : TFIELDTYPE ):
    T := Self . DATATYPE

procedure TPARAMTEXT_W ( Self : TPARAM ; const T : String ):
    Self . TEXT := T

procedure TPARAMTEXT_R ( Self : TPARAM ; var T : String ):
    T := Self . TEXT

procedure TPARAMNATIVESTR_W ( Self : TPARAM ; const T : String ):
    Self . NATIVESTR := T

procedure TPARAMNATIVESTR_R ( Self : TPARAM ; var T : String ):
    T := Self . NATIVESTR

procedure TPARAMISNULL_R ( Self : TPARAM ; var T : BOOLEAN ):
    T := Self . ISNULL

procedure TPARAMBOUND_W ( Self : TPARAM ; const T : BOOLEAN ):
    Self . BOUND := T

procedure TPARAMBOUND_R ( Self : TPARAM ; var T : BOOLEAN ):
    T := Self . BOUND

procedure TPARAMASWORD_W ( Self : TPARAM ; const T : LONGINT ):
    Self . ASWORD := T

procedure TPARAMASWORD_R ( Self : TPARAM ; var T : LONGINT ):
    T := Self . ASWORD

procedure TPARAMASTIME_W ( Self : TPARAM ; const T : TDATETIME ):
    Self . ASTIME := T

procedure TPARAMASTIME_R ( Self : TPARAM ; var T : TDATETIME ):
    T := Self . ASTIME

procedure TPARAMASSTRING_W ( Self : TPARAM ; const T : String ):
    Self . ASSTRING := T

procedure TPARAMASSTRING_R ( Self : TPARAM ; var T : String ):
    T := Self . ASSTRING

procedure TPARAMASMEMO_W ( Self : TPARAM ; const T : String ):
    Self . ASMEMO := T

procedure TPARAMASMEMO_R ( Self : TPARAM ; var T : String ):
    T := Self . ASMEMO

procedure TPARAMASSMALLINT_W ( Self : TPARAM ; const T : LONGINT ):
    Self . ASSMALLINT := T

procedure TPARAMASSMALLINT_R ( Self : TPARAM ; var T : LONGINT ):
    T := Self . ASSMALLINT

procedure TPARAMASINTEGER_W ( Self : TPARAM ; const T : LONGINT ):
    Self . ASINTEGER := T

procedure TPARAMASINTEGER_R ( Self : TPARAM ; var T : LONGINT ):
    T := Self . ASINTEGER

procedure TPARAMASFLOAT_W ( Self : TPARAM ; const T : DOUBLE ):
    Self . ASFLOAT := T

procedure TPARAMASFLOAT_R ( Self : TPARAM ; var T : DOUBLE ):
    T := Self . ASFLOAT

procedure TPARAMASDATETIME_W ( Self : TPARAM ; const T : TDATETIME ):
    Self . ASDATETIME := T

procedure TPARAMASDATETIME_R ( Self : TPARAM ; var T : TDATETIME ):
    T := Self . ASDATETIME

procedure TPARAMASDATE_W ( Self : TPARAM ; const T : TDATETIME ):
    Self . ASDATE := T

procedure TPARAMASDATE_R ( Self : TPARAM ; var T : TDATETIME ):
    T := Self . ASDATE

procedure TPARAMASCURRENCY_W ( Self : TPARAM ; const T : CURRENCY ):
    Self . ASCURRENCY := T

procedure TPARAMASCURRENCY_R ( Self : TPARAM ; var T : CURRENCY ):
    T := Self . ASCURRENCY

procedure TPARAMASBOOLEAN_W ( Self : TPARAM ; const T : BOOLEAN ):
    Self . ASBOOLEAN := T

procedure TPARAMASBOOLEAN_R ( Self : TPARAM ; var T : BOOLEAN ):
    T := Self . ASBOOLEAN

procedure TPARAMASBLOB_W ( Self : TPARAM ; const T : TBLOBDATA ):
    Self . ASBLOB := T

procedure TPARAMASBLOB_R ( Self : TPARAM ; var T : TBLOBDATA ):
    T := Self . ASBLOB

{$IFNDEF FPC}

{$IFDEF DELPHI6UP}
procedure TPARAMASFMTBCD_W ( Self : TPARAM ; const T : TBCD ):
    Self . ASFMTBCD := T

procedure TPARAMASFMTBCD_R ( Self : TPARAM ; var T : TBCD ):
    T := Self . ASFMTBCD
{$ENDIF}
procedure TPARAMASBCD_W ( Self : TPARAM ; const T : CURRENCY ):
    Self . ASBCD := T

procedure TPARAMASBCD_R ( Self : TPARAM ; var T : CURRENCY ):
    T := Self . ASBCD

procedure TREFERENCEFIELDREFERENCETABLENAME_W ( Self : TREFERENCEFIELD ; const T : String ):
    Self . REFERENCETABLENAME := T

procedure TREFERENCEFIELDREFERENCETABLENAME_R ( Self : TREFERENCEFIELD ; var T : String ):
    T := Self . REFERENCETABLENAME

procedure TDATASETFIELDINCLUDEOBJECTFIELD_W ( Self : TDATASETFIELD ; const T : BOOLEAN ):
    Self . INCLUDEOBJECTFIELD := T

procedure TDATASETFIELDINCLUDEOBJECTFIELD_R ( Self : TDATASETFIELD ; var T : BOOLEAN ):
    T := Self . INCLUDEOBJECTFIELD

procedure TDATASETFIELDNESTEDDATASET_R ( Self : TDATASETFIELD ; var T : TDATASET ):
    T := Self . NESTEDDATASET

procedure TOBJECTFIELDOBJECTTYPE_W ( Self : TOBJECTFIELD ; const T : String ):
    Self . OBJECTTYPE := T

procedure TOBJECTFIELDOBJECTTYPE_R ( Self : TOBJECTFIELD ; var T : String ):
    T := Self . OBJECTTYPE

procedure TOBJECTFIELDUNNAMED_R ( Self : TOBJECTFIELD ; var T : BOOLEAN ):
    T := Self . UNNAMED

procedure TOBJECTFIELDFIELDVALUES_W ( Self : TOBJECTFIELD ; const T : VARIANT ; const t1 : INTEGER ):
    Self . FIELDVALUES [ t1 ] := T

procedure TOBJECTFIELDFIELDVALUES_R ( Self : TOBJECTFIELD ; var T : VARIANT ; const t1 : INTEGER ):
    T := Self . FIELDVALUES [ t1 ]

procedure TOBJECTFIELDFIELDS_R ( Self : TOBJECTFIELD ; var T : TFIELDS ):
    T := Self . FIELDS

procedure TOBJECTFIELDFIELDCOUNT_R ( Self : TOBJECTFIELD ; var T : INTEGER ):
    T := Self . FIELDCOUNT
{$ENDIF}

{$IFNDEF FPC}
{$IFDEF DELPHI6UP}
procedure TBLOBFIELDGRAPHICHEADER_W ( Self : TBLOBFIELD ; const T : BOOLEAN ):
    Self . GRAPHICHEADER := T

procedure TBLOBFIELDGRAPHICHEADER_R ( Self : TBLOBFIELD ; var T : BOOLEAN ):
    T := Self . GRAPHICHEADER
{$ENDIF}
{$ENDIF}

procedure TBLOBFIELDBLOBTYPE_W ( Self : TBLOBFIELD ; const T : TBLOBTYPE ):
    Self . BLOBTYPE := T

procedure TBLOBFIELDBLOBTYPE_R ( Self : TBLOBFIELD ; var T : TBLOBTYPE ):
    T := Self . BLOBTYPE

procedure TBLOBFIELDTRANSLITERATE_W ( Self : TBLOBFIELD ; const T : BOOLEAN ):
    Self . TRANSLITERATE := T

procedure TBLOBFIELDTRANSLITERATE_R ( Self : TBLOBFIELD ; var T : BOOLEAN ):
    T := Self . TRANSLITERATE

procedure TBLOBFIELDVALUE_W ( Self : TBLOBFIELD ; const T : String ):
    {$IFDEF DELPHI2009UP}
    var
        b : TBytes
    begin:
        setLEngth ( b , Length ( T ) )
        Move ( T [ 1 ] , b [ 0 ] , Length ( T ) )
        self . Value := b
    {$ELSE}
    begin:
        Self . VALUE := T
    {$ENDIF}

procedure TBLOBFIELDVALUE_R ( Self : TBLOBFIELD ; var T : String ):
    {$IFDEF DELPHI2009UP}
    SetLength ( t , Length ( SElf . Value ) )
    Move ( Self . Value [ 0 ] , t [ 1 ] , LEngth ( T ) )
    {$ELSE}
    T := Self . VALUE
    {$ENDIF}

procedure TBLOBFIELDMODIFIED_W ( Self : TBLOBFIELD ; const T : BOOLEAN ):
    Self . MODIFIED := T

procedure TBLOBFIELDMODIFIED_R ( Self : TBLOBFIELD ; var T : BOOLEAN ):
    T := Self . MODIFIED

procedure TBLOBFIELDBLOBSIZE_R ( Self : TBLOBFIELD ; var T : INTEGER ):
    T := Self . BLOBSIZE

{$IFNDEF FPC}
{$IFDEF DELPHI6UP}
procedure TFMTBCDFIELDPRECISION_W ( Self : TFMTBCDFIELD ; const T : INTEGER ):
    Self . PRECISION := T

procedure TFMTBCDFIELDPRECISION_R ( Self : TFMTBCDFIELD ; var T : INTEGER ):
    T := Self . PRECISION

procedure TFMTBCDFIELDMINVALUE_W ( Self : TFMTBCDFIELD ; const T : String ):
    Self . MINVALUE := T

procedure TFMTBCDFIELDMINVALUE_R ( Self : TFMTBCDFIELD ; var T : String ):
    T := Self . MINVALUE

procedure TFMTBCDFIELDMAXVALUE_W ( Self : TFMTBCDFIELD ; const T : String ):
    Self . MAXVALUE := T

procedure TFMTBCDFIELDMAXVALUE_R ( Self : TFMTBCDFIELD ; var T : String ):
    T := Self . MAXVALUE

procedure TFMTBCDFIELDCURRENCY_W ( Self : TFMTBCDFIELD ; const T : BOOLEAN ):
    Self . CURRENCY := T

procedure TFMTBCDFIELDCURRENCY_R ( Self : TFMTBCDFIELD ; var T : BOOLEAN ):
    T := Self . CURRENCY

procedure TFMTBCDFIELDVALUE_W ( Self : TFMTBCDFIELD ; const T : TBCD ):
    Self . VALUE := T

procedure TFMTBCDFIELDVALUE_R ( Self : TFMTBCDFIELD ; var T : TBCD ):
    T := Self . VALUE
{$ENDIF}

procedure TBCDFIELDPRECISION_W ( Self : TBCDFIELD ; const T : INTEGER ):
    Self . PRECISION := T

procedure TBCDFIELDPRECISION_R ( Self : TBCDFIELD ; var T : INTEGER ):
    T := Self . PRECISION

procedure TBCDFIELDMINVALUE_W ( Self : TBCDFIELD ; const T : CURRENCY ):
    Self . MINVALUE := T

procedure TBCDFIELDMINVALUE_R ( Self : TBCDFIELD ; var T : CURRENCY ):
    T := Self . MINVALUE

procedure TBCDFIELDMAXVALUE_W ( Self : TBCDFIELD ; const T : CURRENCY ):
    Self . MAXVALUE := T

procedure TBCDFIELDMAXVALUE_R ( Self : TBCDFIELD ; var T : CURRENCY ):
    T := Self . MAXVALUE

procedure TBCDFIELDCURRENCY_W ( Self : TBCDFIELD ; const T : BOOLEAN ):
    Self . CURRENCY := T

procedure TBCDFIELDCURRENCY_R ( Self : TBCDFIELD ; var T : BOOLEAN ):
    T := Self . CURRENCY

procedure TBCDFIELDVALUE_W ( Self : TBCDFIELD ; const T : CURRENCY ):
    Self . VALUE := T

procedure TBCDFIELDVALUE_R ( Self : TBCDFIELD ; var T : CURRENCY ):
    T := Self . VALUE
{$ENDIF}

procedure TDATETIMEFIELDDISPLAYFORMAT_W ( Self : TDATETIMEFIELD ; const T : String ):
    Self . DISPLAYFORMAT := T

procedure TDATETIMEFIELDDISPLAYFORMAT_R ( Self : TDATETIMEFIELD ; var T : String ):
    T := Self . DISPLAYFORMAT

procedure TDATETIMEFIELDVALUE_W ( Self : TDATETIMEFIELD ; const T : TDATETIME ):
    Self . VALUE := T

procedure TDATETIMEFIELDVALUE_R ( Self : TDATETIMEFIELD ; var T : TDATETIME ):
    T := Self . VALUE

procedure TBOOLEANFIELDDISPLAYVALUES_W ( Self : TBOOLEANFIELD ; const T : String ):
    Self . DISPLAYVALUES := T

procedure TBOOLEANFIELDDISPLAYVALUES_R ( Self : TBOOLEANFIELD ; var T : String ):
    T := Self . DISPLAYVALUES

procedure TBOOLEANFIELDVALUE_W ( Self : TBOOLEANFIELD ; const T : BOOLEAN ):
    Self . VALUE := T

procedure TBOOLEANFIELDVALUE_R ( Self : TBOOLEANFIELD ; var T : BOOLEAN ):
    T := Self . VALUE

procedure TFLOATFIELDPRECISION_W ( Self : TFLOATFIELD ; const T : INTEGER ):
    Self . PRECISION := T

procedure TFLOATFIELDPRECISION_R ( Self : TFLOATFIELD ; var T : INTEGER ):
    T := Self . PRECISION

procedure TFLOATFIELDMINVALUE_W ( Self : TFLOATFIELD ; const T : DOUBLE ):
    Self . MINVALUE := T

procedure TFLOATFIELDMINVALUE_R ( Self : TFLOATFIELD ; var T : DOUBLE ):
    T := Self . MINVALUE

procedure TFLOATFIELDMAXVALUE_W ( Self : TFLOATFIELD ; const T : DOUBLE ):
    Self . MAXVALUE := T

procedure TFLOATFIELDMAXVALUE_R ( Self : TFLOATFIELD ; var T : DOUBLE ):
    T := Self . MAXVALUE

{$IFNDEF FPC}
procedure TFLOATFIELDCURRENCY_W ( Self : TFLOATFIELD ; const T : BOOLEAN ):
    Self . CURRENCY := T

procedure TFLOATFIELDCURRENCY_R ( Self : TFLOATFIELD ; var T : BOOLEAN ):
    T := Self . CURRENCY
{$ENDIF}

procedure TFLOATFIELDVALUE_W ( Self : TFLOATFIELD ; const T : DOUBLE ):
    Self . VALUE := T

procedure TFLOATFIELDVALUE_R ( Self : TFLOATFIELD ; var T : DOUBLE ):
    T := Self . VALUE

procedure TLARGEINTFIELDMINVALUE_W ( Self : TLARGEINTFIELD ; const T : LARGEINT ):
    Self . MINVALUE := T

procedure TLARGEINTFIELDMINVALUE_R ( Self : TLARGEINTFIELD ; var T : LARGEINT ):
    T := Self . MINVALUE

procedure TLARGEINTFIELDMAXVALUE_W ( Self : TLARGEINTFIELD ; const T : LARGEINT ):
    Self . MAXVALUE := T

procedure TLARGEINTFIELDMAXVALUE_R ( Self : TLARGEINTFIELD ; var T : LARGEINT ):
    T := Self . MAXVALUE

procedure TLARGEINTFIELDVALUE_W ( Self : TLARGEINTFIELD ; const T : LARGEINT ):
    Self . VALUE := T

procedure TLARGEINTFIELDVALUE_R ( Self : TLARGEINTFIELD ; var T : LARGEINT ):
    T := Self . VALUE

procedure TLARGEINTFIELDASLARGEINT_W ( Self : TLARGEINTFIELD ; const T : LARGEINT ):
    Self . ASLARGEINT := T

procedure TLARGEINTFIELDASLARGEINT_R ( Self : TLARGEINTFIELD ; var T : LARGEINT ):
    T := Self . ASLARGEINT

procedure TINTEGERFIELDMINVALUE_W ( Self : TINTEGERFIELD ; const T : LONGINT ):
    Self . MINVALUE := T

procedure TINTEGERFIELDMINVALUE_R ( Self : TINTEGERFIELD ; var T : LONGINT ):
    T := Self . MINVALUE

procedure TINTEGERFIELDMAXVALUE_W ( Self : TINTEGERFIELD ; const T : LONGINT ):
    Self . MAXVALUE := T

procedure TINTEGERFIELDMAXVALUE_R ( Self : TINTEGERFIELD ; var T : LONGINT ):
    T := Self . MAXVALUE

procedure TINTEGERFIELDVALUE_W ( Self : TINTEGERFIELD ; const T : LONGINT ):
    Self . VALUE := T

procedure TINTEGERFIELDVALUE_R ( Self : TINTEGERFIELD ; var T : LONGINT ):
    T := Self . VALUE

procedure TNUMERICFIELDEDITFORMAT_W ( Self : TNUMERICFIELD ; const T : String ):
    Self . EDITFORMAT := T

procedure TNUMERICFIELDEDITFORMAT_R ( Self : TNUMERICFIELD ; var T : String ):
    T := Self . EDITFORMAT

procedure TNUMERICFIELDDISPLAYFORMAT_W ( Self : TNUMERICFIELD ; const T : String ):
    Self . DISPLAYFORMAT := T

procedure TNUMERICFIELDDISPLAYFORMAT_R ( Self : TNUMERICFIELD ; var T : String ):
    T := Self . DISPLAYFORMAT

{$IFNDEF FPC}
procedure TWIDESTRINGFIELDVALUE_W ( Self : TWIDESTRINGFIELD ; const T : WIDESTRING ):
    Self . VALUE := T

procedure TWIDESTRINGFIELDVALUE_R ( Self : TWIDESTRINGFIELD ; var T : WIDESTRING ):
    T := Self . VALUE

procedure TSTRINGFIELDTRANSLITERATE_W ( Self : TSTRINGFIELD ; const T : BOOLEAN ):
    Self . TRANSLITERATE := T

procedure TSTRINGFIELDTRANSLITERATE_R ( Self : TSTRINGFIELD ; var T : BOOLEAN ):
    T := Self . TRANSLITERATE

procedure TSTRINGFIELDFIXEDCHAR_W ( Self : TSTRINGFIELD ; const T : BOOLEAN ):
    Self . FIXEDCHAR := T

procedure TSTRINGFIELDFIXEDCHAR_R ( Self : TSTRINGFIELD ; var T : BOOLEAN ):
    T := Self . FIXEDCHAR
{$ENDIF}

procedure TSTRINGFIELDVALUE_W ( Self : TSTRINGFIELD ; const T : String ):
    Self . VALUE := T

procedure TSTRINGFIELDVALUE_R ( Self : TSTRINGFIELD ; var T : String ):
    T := Self . VALUE

procedure TFIELDONVALIDATE_W ( Self : TFIELD ; const T : TFIELDNOTIFYEVENT ):
    Self . ONVALIDATE := T

procedure TFIELDONVALIDATE_R ( Self : TFIELD ; var T : TFIELDNOTIFYEVENT ):
    T := Self . ONVALIDATE

procedure TFIELDONSETTEXT_W ( Self : TFIELD ; const T : TFIELDSETTEXTEVENT ):
    Self . ONSETTEXT := T

procedure TFIELDONSETTEXT_R ( Self : TFIELD ; var T : TFIELDSETTEXTEVENT ):
    T := Self . ONSETTEXT

procedure TFIELDONGETTEXT_W ( Self : TFIELD ; const T : TFIELDGETTEXTEVENT ):
    Self . ONGETTEXT := T

procedure TFIELDONGETTEXT_R ( Self : TFIELD ; var T : TFIELDGETTEXTEVENT ):
    T := Self . ONGETTEXT

procedure TFIELDONCHANGE_W ( Self : TFIELD ; const T : TFIELDNOTIFYEVENT ):
    Self . ONCHANGE := T

procedure TFIELDONCHANGE_R ( Self : TFIELD ; var T : TFIELDNOTIFYEVENT ):
    T := Self . ONCHANGE

procedure TFIELDVISIBLE_W ( Self : TFIELD ; const T : BOOLEAN ):
    Self . VISIBLE := T

procedure TFIELDVISIBLE_R ( Self : TFIELD ; var T : BOOLEAN ):
    T := Self . VISIBLE

procedure TFIELDREQUIRED_W ( Self : TFIELD ; const T : BOOLEAN ):
    Self . REQUIRED := T

procedure TFIELDREQUIRED_R ( Self : TFIELD ; var T : BOOLEAN ):
    T := Self . REQUIRED

procedure TFIELDREADONLY_W ( Self : TFIELD ; const T : BOOLEAN ):
    Self . READONLY := T

procedure TFIELDREADONLY_R ( Self : TFIELD ; var T : BOOLEAN ):
    T := Self . READONLY

procedure TFIELDPROVIDERFLAGS_W ( Self : TFIELD ; const T : TPROVIDERFLAGS ):
    Self . PROVIDERFLAGS := T

procedure TFIELDPROVIDERFLAGS_R ( Self : TFIELD ; var T : TPROVIDERFLAGS ):
    T := Self . PROVIDERFLAGS

procedure TFIELDORIGIN_W ( Self : TFIELD ; const T : String ):
    Self . ORIGIN := T

procedure TFIELDORIGIN_R ( Self : TFIELD ; var T : String ):
    T := Self . ORIGIN

procedure TFIELDLOOKUPCACHE_W ( Self : TFIELD ; const T : BOOLEAN ):
    Self . LOOKUPCACHE := T

procedure TFIELDLOOKUPCACHE_R ( Self : TFIELD ; var T : BOOLEAN ):
    T := Self . LOOKUPCACHE

procedure TFIELDKEYFIELDS_W ( Self : TFIELD ; const T : String ):
    Self . KEYFIELDS := T

procedure TFIELDKEYFIELDS_R ( Self : TFIELD ; var T : String ):
    T := Self . KEYFIELDS

procedure TFIELDLOOKUPRESULTFIELD_W ( Self : TFIELD ; const T : String ):
    Self . LOOKUPRESULTFIELD := T

procedure TFIELDLOOKUPRESULTFIELD_R ( Self : TFIELD ; var T : String ):
    T := Self . LOOKUPRESULTFIELD

procedure TFIELDLOOKUPKEYFIELDS_W ( Self : TFIELD ; const T : String ):
    Self . LOOKUPKEYFIELDS := T

procedure TFIELDLOOKUPKEYFIELDS_R ( Self : TFIELD ; var T : String ):
    T := Self . LOOKUPKEYFIELDS

procedure TFIELDLOOKUPDATASET_W ( Self : TFIELD ; const T : TDATASET ):
    Self . LOOKUPDATASET := T

procedure TFIELDLOOKUPDATASET_R ( Self : TFIELD ; var T : TDATASET ):
    T := Self . LOOKUPDATASET

procedure TFIELDIMPORTEDCONSTRAINT_W ( Self : TFIELD ; const T : String ):
    Self . IMPORTEDCONSTRAINT := T

procedure TFIELDIMPORTEDCONSTRAINT_R ( Self : TFIELD ; var T : String ):
    T := Self . IMPORTEDCONSTRAINT

procedure TFIELDINDEX_W ( Self : TFIELD ; const T : INTEGER ):
    Self . INDEX := T

procedure TFIELDINDEX_R ( Self : TFIELD ; var T : INTEGER ):
    T := Self . INDEX

procedure TFIELDHASCONSTRAINTS_R ( Self : TFIELD ; var T : BOOLEAN ):
    T := Self . HASCONSTRAINTS

procedure TFIELDFIELDNAME_W ( Self : TFIELD ; const T : String ):
    Self . FIELDNAME := T

procedure TFIELDFIELDNAME_R ( Self : TFIELD ; var T : String ):
    T := Self . FIELDNAME

procedure TFIELDFIELDKIND_W ( Self : TFIELD ; const T : TFIELDKIND ):
    Self . FIELDKIND := T

procedure TFIELDFIELDKIND_R ( Self : TFIELD ; var T : TFIELDKIND ):
    T := Self . FIELDKIND

procedure TFIELDDISPLAYWIDTH_W ( Self : TFIELD ; const T : INTEGER ):
    Self . DISPLAYWIDTH := T

procedure TFIELDDISPLAYWIDTH_R ( Self : TFIELD ; var T : INTEGER ):
    T := Self . DISPLAYWIDTH

procedure TFIELDDISPLAYLABEL_W ( Self : TFIELD ; const T : String ):
    Self . DISPLAYLABEL := T

procedure TFIELDDISPLAYLABEL_R ( Self : TFIELD ; var T : String ):
    T := Self . DISPLAYLABEL

procedure TFIELDDEFAULTEXPRESSION_W ( Self : TFIELD ; const T : String ):
    Self . DEFAULTEXPRESSION := T

procedure TFIELDDEFAULTEXPRESSION_R ( Self : TFIELD ; var T : String ):
    T := Self . DEFAULTEXPRESSION

procedure TFIELDCONSTRAINTERRORMESSAGE_W ( Self : TFIELD ; const T : String ):
    Self . CONSTRAINTERRORMESSAGE := T

procedure TFIELDCONSTRAINTERRORMESSAGE_R ( Self : TFIELD ; var T : String ):
    T := Self . CONSTRAINTERRORMESSAGE

procedure TFIELDCUSTOMCONSTRAINT_W ( Self : TFIELD ; const T : String ):
    Self . CUSTOMCONSTRAINT := T

procedure TFIELDCUSTOMCONSTRAINT_R ( Self : TFIELD ; var T : String ):
    T := Self . CUSTOMCONSTRAINT

{$IFNDEF FPC}
procedure TFIELDAUTOGENERATEVALUE_W ( Self : TFIELD ; const T : TAUTOREFRESHFLAG ):
    Self . AUTOGENERATEVALUE := T

procedure TFIELDAUTOGENERATEVALUE_R ( Self : TFIELD ; var T : TAUTOREFRESHFLAG ):
    T := Self . AUTOGENERATEVALUE

procedure TFIELDVALIDCHARS_W ( Self : TFIELD ; const T : TFIELDCHARS ):
    Self . VALIDCHARS := T

procedure TFIELDVALIDCHARS_R ( Self : TFIELD ; var T : TFIELDCHARS ):
    T := Self . VALIDCHARS

procedure TFIELDPARENTFIELD_W ( Self : TFIELD ; const T : TOBJECTFIELD ):
    Self . PARENTFIELD := T

procedure TFIELDPARENTFIELD_R ( Self : TFIELD ; var T : TOBJECTFIELD ):
    T := Self . PARENTFIELD

{$ENDIF}

procedure TFIELDALIGNMENT_W ( Self : TFIELD ; const T : TALIGNMENT ):
    Self . ALIGNMENT := T

procedure TFIELDALIGNMENT_R ( Self : TFIELD ; var T : TALIGNMENT ):
    T := Self . ALIGNMENT

procedure TFIELDVALUE_W ( Self : TFIELD ; const T : VARIANT ):
    Self . VALUE := T

procedure TFIELDVALUE_R ( Self : TFIELD ; var T : VARIANT ):
    T := Self . VALUE

procedure TFIELDTEXT_W ( Self : TFIELD ; const T : String ):
    Self . TEXT := T

procedure TFIELDTEXT_R ( Self : TFIELD ; var T : String ):
    T := Self . TEXT

procedure TFIELDSIZE_W ( Self : TFIELD ; const T : INTEGER ):
    Self . SIZE := T

procedure TFIELDSIZE_R ( Self : TFIELD ; var T : INTEGER ):
    T := Self . SIZE

procedure TFIELDOLDVALUE_R ( Self : TFIELD ; var T : VARIANT ):
    T := Self . OLDVALUE

procedure TFIELDOFFSET_R ( Self : TFIELD ; var T : INTEGER ):
    T := Self . OFFSET

procedure TFIELDNEWVALUE_W ( Self : TFIELD ; const T : VARIANT ):
    Self . NEWVALUE := T

procedure TFIELDNEWVALUE_R ( Self : TFIELD ; var T : VARIANT ):
    T := Self . NEWVALUE

procedure TFIELDLOOKUPLIST_R ( Self : TFIELD ; var T : TLOOKUPLIST ):
    T := Self . LOOKUPLIST

{$IFNDEF FPC}
procedure TFIELDLOOKUP_W ( Self : TFIELD ; const T : BOOLEAN ):
    Self . LOOKUP := T

procedure TFIELDLOOKUP_R ( Self : TFIELD ; var T : BOOLEAN ):
    T := Self . LOOKUP

procedure TFIELDFULLNAME_R ( Self : TFIELD ; var T : String ):
    T := Self . FULLNAME

procedure TFIELDEDITMASKPTR_R ( Self : TFIELD ; var T : String ):
    T := Self . EDITMASKPTR

procedure TFIELDEDITMASK_W ( Self : TFIELD ; const T : String ):
    Self . EDITMASK := T

procedure TFIELDEDITMASK_R ( Self : TFIELD ; var T : String ):
    T := Self . EDITMASK

{$ENDIF}

procedure TFIELDISNULL_R ( Self : TFIELD ; var T : BOOLEAN ):
    T := Self . ISNULL

procedure TFIELDISINDEXFIELD_R ( Self : TFIELD ; var T : BOOLEAN ):
    T := Self . ISINDEXFIELD

procedure TFIELDFIELDNO_R ( Self : TFIELD ; var T : INTEGER ):
    T := Self . FIELDNO

procedure TFIELDDISPLAYTEXT_R ( Self : TFIELD ; var T : String ):
    T := Self . DISPLAYTEXT

procedure TFIELDDISPLAYNAME_R ( Self : TFIELD ; var T : String ):
    T := Self . DISPLAYNAME

procedure TFIELDDATATYPE_R ( Self : TFIELD ; var T : TFIELDTYPE ):
    T := Self . DATATYPE

procedure TFIELDDATASIZE_R ( Self : TFIELD ; var T : INTEGER ):
    T := Self . DATASIZE

procedure TFIELDDATASET_W ( Self : TFIELD ; const T : TDATASET ):
    Self . DATASET := T

procedure TFIELDDATASET_R ( Self : TFIELD ; var T : TDATASET ):
    T := Self . DATASET

procedure TFIELDCURVALUE_R ( Self : TFIELD ; var T : VARIANT ):
    T := Self . CURVALUE

procedure TFIELDCANMODIFY_R ( Self : TFIELD ; var T : BOOLEAN ):
    T := Self . CANMODIFY

procedure TFIELDCALCULATED_W ( Self : TFIELD ; const T : BOOLEAN ):
    Self . CALCULATED := T

procedure TFIELDCALCULATED_R ( Self : TFIELD ; var T : BOOLEAN ):
    T := Self . CALCULATED

procedure TFIELDATTRIBUTESET_W ( Self : TFIELD ; const T : String ):
    Self . ATTRIBUTESET := T

procedure TFIELDATTRIBUTESET_R ( Self : TFIELD ; var T : String ):
    T := Self . ATTRIBUTESET

procedure TFIELDASVARIANT_W ( Self : TFIELD ; const T : VARIANT ):
    Self . ASVARIANT := T

procedure TFIELDASVARIANT_R ( Self : TFIELD ; var T : VARIANT ):
    T := Self . ASVARIANT

procedure TFIELDASSTRING_W ( Self : TFIELD ; const T : String ):
    Self . ASSTRING := T

procedure TFIELDASSTRING_R ( Self : TFIELD ; var T : String ):
    T := Self . ASSTRING

procedure TFIELDASINTEGER_W ( Self : TFIELD ; const T : LONGINT ):
    Self . ASINTEGER := T

procedure TFIELDASINTEGER_R ( Self : TFIELD ; var T : LONGINT ):
    T := Self . ASINTEGER

procedure TFIELDASFLOAT_W ( Self : TFIELD ; const T : DOUBLE ):
    Self . ASFLOAT := T

procedure TFIELDASFLOAT_R ( Self : TFIELD ; var T : DOUBLE ):
    T := Self . ASFLOAT

procedure TFIELDASDATETIME_W ( Self : TFIELD ; const T : TDATETIME ):
    Self . ASDATETIME := T

procedure TFIELDASDATETIME_R ( Self : TFIELD ; var T : TDATETIME ):
    T := Self . ASDATETIME

procedure TFIELDASCURRENCY_W ( Self : TFIELD ; const T : CURRENCY ):
    Self . ASCURRENCY := T

procedure TFIELDASCURRENCY_R ( Self : TFIELD ; var T : CURRENCY ):
    T := Self . ASCURRENCY

procedure TFIELDASBOOLEAN_W ( Self : TFIELD ; const T : BOOLEAN ):
    Self . ASBOOLEAN := T

procedure TFIELDASBOOLEAN_R ( Self : TFIELD ; var T : BOOLEAN ):
    T := Self . ASBOOLEAN

{$IFNDEF FPC}
{$IFDEF DELPHI6UP}
procedure TFIELDASBCD_W ( Self : TFIELD ; const T : TBCD ):
    Self . ASBCD := T

procedure TFIELDASBCD_R ( Self : TFIELD ; var T : TBCD ):
    T := Self . ASBCD
{$ENDIF}

procedure TFIELDLISTFIELDS_R ( Self : TFIELDLIST ; var T : TFIELD ; const t1 : INTEGER ):
    T := Self . FIELDS [ t1 ]

procedure TFIELDDEFLISTFIELDDEFS_R ( Self : TFIELDDEFLIST ; var T : TFIELDDEF ; const t1 : INTEGER ):
    T := Self . FIELDDEFS [ t1 ]

procedure TFLATLISTDATASET_R ( Self : TFLATLIST ; var T : TDATASET ):
    T := Self . DATASET

procedure TINDEXDEFGROUPINGLEVEL_W ( Self : TINDEXDEF ; const T : INTEGER ):
    Self . GROUPINGLEVEL := T

procedure TINDEXDEFGROUPINGLEVEL_R ( Self : TINDEXDEF ; var T : INTEGER ):
    T := Self . GROUPINGLEVEL

{$ENDIF}

procedure TFIELDSFIELDS_W ( Self : TFIELDS ; const T : TFIELD ; const t1 : INTEGER ):
    Self . FIELDS [ t1 ] := T

procedure TFIELDSFIELDS_R ( Self : TFIELDS ; var T : TFIELD ; const t1 : INTEGER ):
    T := Self . FIELDS [ t1 ]

procedure TFIELDSDATASET_R ( Self : TFIELDS ; var T : TDATASET ):
    T := Self . DATASET

procedure TFIELDSCOUNT_R ( Self : TFIELDS ; var T : INTEGER ):
    T := Self . COUNT

procedure TINDEXDEFSITEMS_W ( Self : TINDEXDEFS ; const T : TINDEXDEF ; const t1 : INTEGER ):
    Self . ITEMS [ t1 ] := T

procedure TINDEXDEFSITEMS_R ( Self : TINDEXDEFS ; var T : TINDEXDEF ; const t1 : INTEGER ):
    T := Self . ITEMS [ t1 ]

procedure TINDEXDEFSOURCE_W ( Self : TINDEXDEF ; const T : String ):
    Self . SOURCE := T

procedure TINDEXDEFSOURCE_R ( Self : TINDEXDEF ; var T : String ):
    T := Self . SOURCE

procedure TINDEXDEFOPTIONS_W ( Self : TINDEXDEF ; const T : TINDEXOPTIONS ):
    Self . OPTIONS := T

procedure TINDEXDEFOPTIONS_R ( Self : TINDEXDEF ; var T : TINDEXOPTIONS ):
    T := Self . OPTIONS

procedure TINDEXDEFFIELDS_W ( Self : TINDEXDEF ; const T : String ):
    Self . FIELDS := T

procedure TINDEXDEFFIELDS_R ( Self : TINDEXDEF ; var T : String ):
    T := Self . FIELDS

procedure TINDEXDEFEXPRESSION_W ( Self : TINDEXDEF ; const T : String ):
    {$IFNDEF FPC}
    Self . EXPRESSION := T
    {$ENDIF}

procedure TINDEXDEFEXPRESSION_R ( Self : TINDEXDEF ; var T : String ):
    T := Self . EXPRESSION

{$IFNDEF FPC}
procedure TINDEXDEFDESCFIELDS_W ( Self : TINDEXDEF ; const T : String ):
    Self . DESCFIELDS := T

procedure TINDEXDEFDESCFIELDS_R ( Self : TINDEXDEF ; var T : String ):
    T := Self . DESCFIELDS

procedure TINDEXDEFCASEINSFIELDS_W ( Self : TINDEXDEF ; const T : String ):
    Self . CASEINSFIELDS := T

procedure TINDEXDEFCASEINSFIELDS_R ( Self : TINDEXDEF ; var T : String ):
    T := Self . CASEINSFIELDS

procedure TINDEXDEFFIELDEXPRESSION_R ( Self : TINDEXDEF ; var T : String ):
    T := Self . FIELDEXPRESSION

procedure TFIELDDEFSPARENTDEF_R ( Self : TFIELDDEFS ; var T : TFIELDDEF ):
    T := Self . PARENTDEF

{$ENDIF}

procedure TFIELDDEFSITEMS_W ( Self : TFIELDDEFS ; const T : TFIELDDEF ; const t1 : INTEGER ):
    Self . ITEMS [ t1 ] := T

procedure TFIELDDEFSITEMS_R ( Self : TFIELDDEFS ; var T : TFIELDDEF ; const t1 : INTEGER ):
    T := Self . ITEMS [ t1 ]

procedure TFIELDDEFSHIDDENFIELDS_W ( Self : TFIELDDEFS ; const T : BOOLEAN ):
    Self . HIDDENFIELDS := T

procedure TFIELDDEFSHIDDENFIELDS_R ( Self : TFIELDDEFS ; var T : BOOLEAN ):
    T := Self . HIDDENFIELDS

procedure TFIELDDEFSIZE_W ( Self : TFIELDDEF ; const T : INTEGER ):
    Self . SIZE := T

procedure TFIELDDEFSIZE_R ( Self : TFIELDDEF ; var T : INTEGER ):
    T := Self . SIZE

procedure TFIELDDEFPRECISION_W ( Self : TFIELDDEF ; const T : INTEGER ):
    Self . PRECISION := T

procedure TFIELDDEFPRECISION_R ( Self : TFIELDDEF ; var T : INTEGER ):
    T := Self . PRECISION

procedure TFIELDDEFDATATYPE_W ( Self : TFIELDDEF ; const T : TFIELDTYPE ):
    Self . DATATYPE := T

procedure TFIELDDEFDATATYPE_R ( Self : TFIELDDEF ; var T : TFIELDTYPE ):
    T := Self . DATATYPE

{$IFNDEF FPC}
procedure TFIELDDEFCHILDDEFS_W ( Self : TFIELDDEF ; const T : TFIELDDEFS ):
    Self . CHILDDEFS := T

procedure TFIELDDEFCHILDDEFS_R ( Self : TFIELDDEF ; var T : TFIELDDEFS ):
    T := Self . CHILDDEFS

procedure TFIELDDEFREQUIRED_W ( Self : TFIELDDEF ; const T : BOOLEAN ):
    Self . REQUIRED := T

procedure TFIELDDEFPARENTDEF_R ( Self : TFIELDDEF ; var T : TFIELDDEF ):
    T := Self . PARENTDEF

{$ENDIF}

procedure TFIELDDEFATTRIBUTES_W ( Self : TFIELDDEF ; const T : TFIELDATTRIBUTES ):
    Self . ATTRIBUTES := T

procedure TFIELDDEFATTRIBUTES_R ( Self : TFIELDDEF ; var T : TFIELDATTRIBUTES ):
    T := Self . ATTRIBUTES

procedure TFIELDDEFREQUIRED_R ( Self : TFIELDDEF ; var T : BOOLEAN ):
    T := Self . REQUIRED

procedure TFIELDDEFINTERNALCALCFIELD_W ( Self : TFIELDDEF ; const T : BOOLEAN ):
    Self . INTERNALCALCFIELD := T

procedure TFIELDDEFINTERNALCALCFIELD_R ( Self : TFIELDDEF ; var T : BOOLEAN ):
    T := Self . INTERNALCALCFIELD

{$IFNDEF FPC}
procedure TFIELDDEFFIELDNO_W ( Self : TFIELDDEF ; const T : INTEGER ):
    Self . FIELDNO := T

procedure TDEFCOLLECTIONUPDATED_W ( Self : TDEFCOLLECTION ; const T : BOOLEAN ):
    Self . UPDATED := T

procedure TDEFCOLLECTIONUPDATED_R ( Self : TDEFCOLLECTION ; var T : BOOLEAN ):
    T := Self . UPDATED

procedure TDEFCOLLECTIONDATASET_R ( Self : TDEFCOLLECTION ; var T : TDATASET ):
    T := Self . DATASET

procedure TNAMEDITEMNAME_W ( Self : TNAMEDITEM ; const T : String ):
    Self . NAME := T

procedure TNAMEDITEMNAME_R ( Self : TNAMEDITEM ; var T : String ):
    T := Self . NAME

{$ENDIF}

procedure TFIELDDEFFIELDNO_R ( Self : TFIELDDEF ; var T : INTEGER ):
    T := Self . FIELDNO

procedure TFIELDDEFFIELDCLASS_R ( Self : TFIELDDEF ; var T : TFIELDCLASS ):
    T := Self . FIELDCLASS

procedure RIRegisterTDATASET ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TDATASET ) do:
        RegisterMethod ( @ TDATASET . ACTIVEBUFFER , 'ActiveBuffer' )
        RegisterMethod ( @ TDATASET . APPEND , 'Append' )
        RegisterMethod ( @ TDATASET . APPENDRECORD , 'AppendRecord' )
        //  RegisterVirtualMethod(@TDATASET.BOOKMARKVALID, 'BookmarkValid');
        RegisterVirtualMethod ( @ TDATASET . CANCEL , 'Cancel' )
        RegisterMethod ( @ TDATASET . CHECKBROWSEMODE , 'CheckBrowseMode' )
        RegisterMethod ( @ TDATASET . CLEARFIELDS , 'ClearFields' )
        RegisterMethod ( @ TDATASET . CLOSE , 'Close' )
        RegisterMethod ( @ TDATASET . CONTROLSDISABLED , 'ControlsDisabled' )
        //  RegisterVirtualMethod(@TDATASET.COMPAREBOOKMARKS, 'CompareBookmarks');
        RegisterVirtualMethod ( @ TDATASET . CREATEBLOBSTREAM , 'CreateBlobStream' )
        RegisterMethod ( @ TDATASET . CURSORPOSCHANGED , 'CursorPosChanged' )
        RegisterMethod ( @ TDATASET . DELETE , 'Delete' )
        RegisterMethod ( @ TDATASET . DISABLECONTROLS , 'DisableControls' )
        RegisterMethod ( @ TDATASET . EDIT , 'Edit' )
        RegisterMethod ( @ TDATASET . ENABLECONTROLS , 'EnableControls' )
        RegisterMethod ( @ TDATASET . FIELDBYNAME , 'FieldByName' )
        RegisterMethod ( @ TDATASET . FINDFIELD , 'FindField' )
        RegisterMethod ( @ TDATASET . FINDFIRST , 'FindFirst' )
        RegisterMethod ( @ TDATASET . FINDLAST , 'FindLast' )
        RegisterMethod ( @ TDATASET . FINDNEXT , 'FindNext' )
        RegisterMethod ( @ TDATASET . FINDPRIOR , 'FindPrior' )
        RegisterMethod ( @ TDATASET . FIRST , 'First' )
        //  RegisterVirtualMethod(@TDATASET.FREEBOOKMARK, 'FreeBookmark');
        //  RegisterVirtualMethod(@TDATASET.GETBOOKMARK, 'GetBookmark');
        RegisterVirtualMethod ( @ TDATASET . GETCURRENTRECORD , 'GetCurrentRecord' )
        //  RegisterVirtualMethod(@TDATASET.GETDETAILDATASETS, 'GetDetailDataSets');
        //  RegisterVirtualMethod(@TDATASET.GETDETAILLINKFIELDS, 'GetDetailLinkFields');
        //  RegisterVirtualMethod(@TDATASET.GETBLOBFIELDDATA, 'GetBlobFieldData');
        //  RegisterMethod(@TDATASET.GETFIELDLIST, 'GetFieldList');
        RegisterMethod ( @ TDATASET . GETFIELDNAMES , 'GetFieldNames' )
        //  RegisterMethod(@TDATASET.GOTOBOOKMARK, 'GotoBookmark');
        RegisterMethod ( @ TDATASET . INSERT , 'Insert' )
        RegisterMethod ( @ TDATASET . INSERTRECORD , 'InsertRecord' )
        RegisterMethod ( @ TDATASET . ISEMPTY , 'IsEmpty' )
        RegisterMethod ( @ TDATASET . ISLINKEDTO , 'IsLinkedTo' )
        RegisterVirtualMethod ( @ TDATASET . ISSEQUENCED , 'IsSequenced' )
        RegisterMethod ( @ TDATASET . LAST , 'Last' )
        RegisterVirtualMethod ( @ TDATASET . LOCATE , 'Locate' )
        RegisterVirtualMethod ( @ TDATASET . LOOKUP , 'Lookup' )
        RegisterMethod ( @ TDATASET . MOVEBY , 'MoveBy' )
        RegisterMethod ( @ TDATASET . NEXT , 'Next' )
        RegisterMethod ( @ TDATASET . OPEN , 'Open' )
        RegisterVirtualMethod ( @ TDATASET . POST , 'Post' )
        RegisterMethod ( @ TDATASET . PRIOR , 'Prior' )
        RegisterMethod ( @ TDATASET . REFRESH , 'Refresh' )
        //  RegisterVirtualMethod(@TDATASET.RESYNC, 'Resync');
        RegisterMethod ( @ TDATASET . SETFIELDS , 'SetFields' )
        RegisterVirtualMethod ( @ TDATASET . TRANSLATE , 'Translate' )
        RegisterMethod ( @ TDATASET . UPDATECURSORPOS , 'UpdateCursorPos' )
        RegisterMethod ( @ TDATASET . UPDATERECORD , 'UpdateRecord' )
        RegisterVirtualMethod ( @ TDATASET . UPDATESTATUS , 'UpdateStatus' )
        RegisterPropertyHelper ( @ TDATASETBOF_R , nil , 'BOF' )
        //  RegisterPropertyHelper(@TDATASETBOOKMARK_R,@TDATASETBOOKMARK_W,'Bookmark');
        RegisterPropertyHelper ( @ TDATASETCANMODIFY_R , nil , 'CanModify' )
        RegisterPropertyHelper ( @ TDATASETDATASOURCE_R , nil , 'DataSource' )
        RegisterPropertyHelper ( @ TDATASETDEFAULTFIELDS_R , nil , 'DefaultFields' )
        RegisterPropertyHelper ( @ TDATASETEOF_R , nil , 'EOF' )
        RegisterPropertyHelper ( @ TDATASETFIELDCOUNT_R , nil , 'FieldCount' )
        RegisterPropertyHelper ( @ TDATASETFIELDS_R , nil , 'Fields' )
        RegisterPropertyHelper ( @ TDATASETFIELDVALUES_R , @ TDATASETFIELDVALUES_W , 'FieldValues' )
        RegisterPropertyHelper ( @ TDATASETFOUND_R , nil , 'Found' )
        {$IFDEF DELPHI6UP}
        RegisterPropertyHelper ( @ TDATASETISUNIDIRECTIONAL_R , nil , 'IsUnidirectional' )
        {$ENDIF}
        RegisterPropertyHelper ( @ TDATASETMODIFIED_R , nil , 'Modified' )
        RegisterPropertyHelper ( @ TDATASETRECORDCOUNT_R , nil , 'RecordCount' )
        RegisterPropertyHelper ( @ TDATASETRECNO_R , @ TDATASETRECNO_W , 'RecNo' )
        RegisterPropertyHelper ( @ TDATASETRECORDSIZE_R , nil , 'RecordSize' )
        RegisterPropertyHelper ( @ TDATASETSTATE_R , nil , 'State' )
        RegisterPropertyHelper ( @ TDATASETFILTER_R , @ TDATASETFILTER_W , 'Filter' )
        RegisterPropertyHelper ( @ TDATASETFILTERED_R , @ TDATASETFILTERED_W , 'Filtered' )
        RegisterPropertyHelper ( @ TDATASETFILTEROPTIONS_R , @ TDATASETFILTEROPTIONS_W , 'FilterOptions' )
        RegisterPropertyHelper ( @ TDATASETACTIVE_R , @ TDATASETACTIVE_W , 'Active' )
        RegisterPropertyHelper ( @ TDATASETAUTOCALCFIELDS_R , @ TDATASETAUTOCALCFIELDS_W , 'AutoCalcFields' )
        RegisterPropertyHelper ( @ TDATASETBEFOREOPEN_R , @ TDATASETBEFOREOPEN_W , 'BeforeOpen' )
        RegisterPropertyHelper ( @ TDATASETAFTEROPEN_R , @ TDATASETAFTEROPEN_W , 'AfterOpen' )
        RegisterPropertyHelper ( @ TDATASETBEFORECLOSE_R , @ TDATASETBEFORECLOSE_W , 'BeforeClose' )
        RegisterPropertyHelper ( @ TDATASETAFTERCLOSE_R , @ TDATASETAFTERCLOSE_W , 'AfterClose' )
        RegisterPropertyHelper ( @ TDATASETBEFOREINSERT_R , @ TDATASETBEFOREINSERT_W , 'BeforeInsert' )
        RegisterPropertyHelper ( @ TDATASETAFTERINSERT_R , @ TDATASETAFTERINSERT_W , 'AfterInsert' )
        RegisterPropertyHelper ( @ TDATASETBEFOREEDIT_R , @ TDATASETBEFOREEDIT_W , 'BeforeEdit' )
        RegisterPropertyHelper ( @ TDATASETAFTEREDIT_R , @ TDATASETAFTEREDIT_W , 'AfterEdit' )
        RegisterPropertyHelper ( @ TDATASETBEFOREPOST_R , @ TDATASETBEFOREPOST_W , 'BeforePost' )
        RegisterPropertyHelper ( @ TDATASETAFTERPOST_R , @ TDATASETAFTERPOST_W , 'AfterPost' )
        RegisterPropertyHelper ( @ TDATASETBEFORECANCEL_R , @ TDATASETBEFORECANCEL_W , 'BeforeCancel' )
        RegisterPropertyHelper ( @ TDATASETAFTERCANCEL_R , @ TDATASETAFTERCANCEL_W , 'AfterCancel' )
        RegisterPropertyHelper ( @ TDATASETBEFOREDELETE_R , @ TDATASETBEFOREDELETE_W , 'BeforeDelete' )
        RegisterPropertyHelper ( @ TDATASETAFTERDELETE_R , @ TDATASETAFTERDELETE_W , 'AfterDelete' )
        RegisterPropertyHelper ( @ TDATASETBEFORESCROLL_R , @ TDATASETBEFORESCROLL_W , 'BeforeScroll' )
        RegisterPropertyHelper ( @ TDATASETAFTERSCROLL_R , @ TDATASETAFTERSCROLL_W , 'AfterScroll' )
        {$IFNDEF FPC}
        RegisterPropertyHelper ( @ TDATASETFIELDLIST_R , nil , 'FieldList' )
        RegisterPropertyHelper ( @ TDATASETDESIGNER_R , nil , 'Designer' )
        RegisterPropertyHelper ( @ TDATASETBLOCKREADSIZE_R , @ TDATASETBLOCKREADSIZE_W , 'BlockReadSize' )
        RegisterPropertyHelper ( @ TDATASETBEFOREREFRESH_R , @ TDATASETBEFOREREFRESH_W , 'BeforeRefresh' )
        RegisterPropertyHelper ( @ TDATASETAFTERREFRESH_R , @ TDATASETAFTERREFRESH_W , 'AfterRefresh' )
        RegisterPropertyHelper ( @ TDATASETAGGFIELDS_R , nil , 'AggFields' )
        RegisterPropertyHelper ( @ TDATASETDATASETFIELD_R , @ TDATASETDATASETFIELD_W , 'DataSetField' )
        RegisterPropertyHelper ( @ TDATASETOBJECTVIEW_R , @ TDATASETOBJECTVIEW_W , 'ObjectView' )
        RegisterPropertyHelper ( @ TDATASETSPARSEARRAYS_R , @ TDATASETSPARSEARRAYS_W , 'SparseArrays' )
        RegisterPropertyHelper ( @ TDATASETFIELDDEFS_R , @ TDATASETFIELDDEFS_W , 'FieldDefs' )
        RegisterPropertyHelper ( @ TDATASETFIELDDEFLIST_R , nil , 'FieldDefList' )

        {$ENDIF}
        RegisterEventPropertyHelper ( @ TDATASETONCALCFIELDS_R , @ TDATASETONCALCFIELDS_W , 'OnCalcFields' )
        RegisterEventPropertyHelper ( @ TDATASETONDELETEERROR_R , @ TDATASETONDELETEERROR_W , 'OnDeleteError' )
        RegisterEventPropertyHelper ( @ TDATASETONEDITERROR_R , @ TDATASETONEDITERROR_W , 'OnEditError' )
        RegisterEventPropertyHelper ( @ TDATASETONFILTERRECORD_R , @ TDATASETONFILTERRECORD_W , 'OnFilterRecord' )
        RegisterEventPropertyHelper ( @ TDATASETONNEWRECORD_R , @ TDATASETONNEWRECORD_W , 'OnNewRecord' )
        RegisterEventPropertyHelper ( @ TDATASETONPOSTERROR_R , @ TDATASETONPOSTERROR_W , 'OnPostError' )

procedure RIRegisterTPARAMS ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TPARAMS ) do:
        //  RegisterMethod(@TPARAMS.ASSIGNVALUES, 'AssignValues');
        RegisterMethod ( @ TPARAMS . ADDPARAM , 'AddParam' )
        RegisterMethod ( @ TPARAMS . REMOVEPARAM , 'RemoveParam' )
        RegisterMethod ( @ TPARAMS . CREATEPARAM , 'CreateParam' )
        RegisterMethod ( @ TPARAMS . GETPARAMLIST , 'GetParamList' )
        RegisterMethod ( @ TPARAMS . ISEQUAL , 'IsEqual' )
        RegisterMethod ( @ TPARAMS . PARSESQL , 'ParseSQL' )
        RegisterMethod ( @ TPARAMS . PARAMBYNAME , 'ParamByName' )
        RegisterMethod ( @ TPARAMS . FINDPARAM , 'FindParam' )
        RegisterPropertyHelper ( @ TPARAMSITEMS_R , @ TPARAMSITEMS_W , 'Items' )
        RegisterPropertyHelper ( @ TPARAMSPARAMVALUES_R , @ TPARAMSPARAMVALUES_W , 'ParamValues' )

procedure RIRegisterTPARAM ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TPARAM ) do:
        RegisterMethod ( @ TPARAM . ASSIGNFIELD , 'AssignField' )
        RegisterMethod ( @ TPARAM . ASSIGNFIELDVALUE , 'AssignFieldValue' )
        RegisterMethod ( @ TPARAM . CLEAR , 'Clear' )
        //  RegisterMethod(@TPARAM.GETDATA, 'GetData');
        RegisterMethod ( @ TPARAM . GETDATASIZE , 'GetDataSize' )
        RegisterMethod ( @ TPARAM . LOADFROMFILE , 'LoadFromFile' )
        RegisterMethod ( @ TPARAM . LOADFROMSTREAM , 'LoadFromStream' )
        //  RegisterMethod(@TPARAM.SETBLOBDATA, 'SetBlobData');
        //  RegisterMethod(@TPARAM.SETDATA, 'SetData');
        {$IFNDEF FPC}
        RegisterPropertyHelper ( @ TPARAMASBCD_R , @ TPARAMASBCD_W , 'AsBCD' )
        {$IFDEF DELPHI6UP}
        RegisterPropertyHelper ( @ TPARAMASFMTBCD_R , @ TPARAMASFMTBCD_W , 'AsFMTBCD' )
        {$ENDIF}
        {$ENDIF}
        RegisterPropertyHelper ( @ TPARAMASBLOB_R , @ TPARAMASBLOB_W , 'AsBlob' )
        RegisterPropertyHelper ( @ TPARAMASBOOLEAN_R , @ TPARAMASBOOLEAN_W , 'AsBoolean' )
        RegisterPropertyHelper ( @ TPARAMASCURRENCY_R , @ TPARAMASCURRENCY_W , 'AsCurrency' )
        RegisterPropertyHelper ( @ TPARAMASDATE_R , @ TPARAMASDATE_W , 'AsDate' )
        RegisterPropertyHelper ( @ TPARAMASDATETIME_R , @ TPARAMASDATETIME_W , 'AsDateTime' )
        RegisterPropertyHelper ( @ TPARAMASFLOAT_R , @ TPARAMASFLOAT_W , 'AsFloat' )
        RegisterPropertyHelper ( @ TPARAMASINTEGER_R , @ TPARAMASINTEGER_W , 'AsInteger' )
        RegisterPropertyHelper ( @ TPARAMASSMALLINT_R , @ TPARAMASSMALLINT_W , 'AsSmallInt' )
        RegisterPropertyHelper ( @ TPARAMASMEMO_R , @ TPARAMASMEMO_W , 'AsMemo' )
        RegisterPropertyHelper ( @ TPARAMASSTRING_R , @ TPARAMASSTRING_W , 'AsString' )
        RegisterPropertyHelper ( @ TPARAMASTIME_R , @ TPARAMASTIME_W , 'AsTime' )
        RegisterPropertyHelper ( @ TPARAMASWORD_R , @ TPARAMASWORD_W , 'AsWord' )
        RegisterPropertyHelper ( @ TPARAMBOUND_R , @ TPARAMBOUND_W , 'Bound' )
        RegisterPropertyHelper ( @ TPARAMISNULL_R , nil , 'IsNull' )
        RegisterPropertyHelper ( @ TPARAMNATIVESTR_R , @ TPARAMNATIVESTR_W , 'NativeStr' )
        RegisterPropertyHelper ( @ TPARAMTEXT_R , @ TPARAMTEXT_W , 'Text' )
        RegisterPropertyHelper ( @ TPARAMDATATYPE_R , @ TPARAMDATATYPE_W , 'DataType' )
        {$IFDEF DELPHI6UP}
        RegisterPropertyHelper ( @ TPARAMPRECISION_R , @ TPARAMPRECISION_W , 'Precision' )
        RegisterPropertyHelper ( @ TPARAMNUMERICSCALE_R , @ TPARAMNUMERICSCALE_W , 'NumericScale' )
        RegisterPropertyHelper ( @ TPARAMSIZE_R , @ TPARAMSIZE_W , 'Size' )
        {$ENDIF}
        RegisterPropertyHelper ( @ TPARAMNAME_R , @ TPARAMNAME_W , 'Name' )
        RegisterPropertyHelper ( @ TPARAMPARAMTYPE_R , @ TPARAMPARAMTYPE_W , 'ParamType' )
        RegisterPropertyHelper ( @ TPARAMVALUE_R , @ TPARAMVALUE_W , 'Value' )

{$IFNDEF FPC}
procedure RIRegisterTGUIDFIELD ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TGUIDFIELD ) do:

procedure RIRegisterTVARIANTFIELD ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TVARIANTFIELD ) do:

procedure RIRegisterTREFERENCEFIELD ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TREFERENCEFIELD ) do:
        RegisterPropertyHelper ( @ TREFERENCEFIELDREFERENCETABLENAME_R , @ TREFERENCEFIELDREFERENCETABLENAME_W , 'ReferenceTableName' )

procedure RIRegisterTDATASETFIELD ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TDATASETFIELD ) do:
        RegisterPropertyHelper ( @ TDATASETFIELDNESTEDDATASET_R , nil , 'NestedDataSet' )
        RegisterPropertyHelper ( @ TDATASETFIELDINCLUDEOBJECTFIELD_R , @ TDATASETFIELDINCLUDEOBJECTFIELD_W , 'IncludeObjectField' )

procedure RIRegisterTARRAYFIELD ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TARRAYFIELD ) do:

procedure RIRegisterTADTFIELD ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TADTFIELD ) do:

procedure RIRegisterTOBJECTFIELD ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TOBJECTFIELD ) do:
        RegisterPropertyHelper ( @ TOBJECTFIELDFIELDCOUNT_R , nil , 'FieldCount' )
        RegisterPropertyHelper ( @ TOBJECTFIELDFIELDS_R , nil , 'Fields' )
        RegisterPropertyHelper ( @ TOBJECTFIELDFIELDVALUES_R , @ TOBJECTFIELDFIELDVALUES_W , 'FieldValues' )
        RegisterPropertyHelper ( @ TOBJECTFIELDUNNAMED_R , nil , 'UnNamed' )
        RegisterPropertyHelper ( @ TOBJECTFIELDOBJECTTYPE_R , @ TOBJECTFIELDOBJECTTYPE_W , 'ObjectType' )
{$ENDIF}

procedure RIRegisterTGRAPHICFIELD ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TGRAPHICFIELD ) do:

procedure RIRegisterTMEMOFIELD ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TMEMOFIELD ) do:

procedure RIRegisterTBLOBFIELD ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TBLOBFIELD ) do:
        RegisterMethod ( @ TBLOBFIELD . LOADFROMFILE , 'LoadFromFile' )
        RegisterMethod ( @ TBLOBFIELD . LOADFROMSTREAM , 'LoadFromStream' )
        RegisterMethod ( @ TBLOBFIELD . SAVETOFILE , 'SaveToFile' )
        RegisterMethod ( @ TBLOBFIELD . SAVETOSTREAM , 'SaveToStream' )
        RegisterPropertyHelper ( @ TBLOBFIELDBLOBSIZE_R , nil , 'BlobSize' )
        RegisterPropertyHelper ( @ TBLOBFIELDMODIFIED_R , @ TBLOBFIELDMODIFIED_W , 'Modified' )
        RegisterPropertyHelper ( @ TBLOBFIELDVALUE_R , @ TBLOBFIELDVALUE_W , 'Value' )
        RegisterPropertyHelper ( @ TBLOBFIELDTRANSLITERATE_R , @ TBLOBFIELDTRANSLITERATE_W , 'Transliterate' )
        RegisterPropertyHelper ( @ TBLOBFIELDBLOBTYPE_R , @ TBLOBFIELDBLOBTYPE_W , 'BlobType' )
        {$IFNDEF FPC}
        {$IFDEF DELPHI6UP}
        RegisterPropertyHelper ( @ TBLOBFIELDGRAPHICHEADER_R , @ TBLOBFIELDGRAPHICHEADER_W , 'GraphicHeader' )
        {$ENDIF}
        {$ENDIF}

{$IFNDEF FPC}
{$IFDEF DELPHI6UP}

procedure RIRegisterTFMTBCDFIELD ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TFMTBCDFIELD ) do:
        RegisterPropertyHelper ( @ TFMTBCDFIELDVALUE_R , @ TFMTBCDFIELDVALUE_W , 'Value' )
        RegisterPropertyHelper ( @ TFMTBCDFIELDCURRENCY_R , @ TFMTBCDFIELDCURRENCY_W , 'Currency' )
        RegisterPropertyHelper ( @ TFMTBCDFIELDMAXVALUE_R , @ TFMTBCDFIELDMAXVALUE_W , 'MaxValue' )
        RegisterPropertyHelper ( @ TFMTBCDFIELDMINVALUE_R , @ TFMTBCDFIELDMINVALUE_W , 'MinValue' )
        RegisterPropertyHelper ( @ TFMTBCDFIELDPRECISION_R , @ TFMTBCDFIELDPRECISION_W , 'Precision' )
{$ENDIF}
procedure RIRegisterTBCDFIELD ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TBCDFIELD ) do:
        RegisterPropertyHelper ( @ TBCDFIELDVALUE_R , @ TBCDFIELDVALUE_W , 'Value' )
        RegisterPropertyHelper ( @ TBCDFIELDCURRENCY_R , @ TBCDFIELDCURRENCY_W , 'Currency' )
        RegisterPropertyHelper ( @ TBCDFIELDMAXVALUE_R , @ TBCDFIELDMAXVALUE_W , 'MaxValue' )
        RegisterPropertyHelper ( @ TBCDFIELDMINVALUE_R , @ TBCDFIELDMINVALUE_W , 'MinValue' )
        RegisterPropertyHelper ( @ TBCDFIELDPRECISION_R , @ TBCDFIELDPRECISION_W , 'Precision' )
{$ENDIF}

procedure RIRegisterTVARBYTESFIELD ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TVARBYTESFIELD ) do:

procedure RIRegisterTBYTESFIELD ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TBYTESFIELD ) do:

procedure RIRegisterTBINARYFIELD ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TBINARYFIELD ) do:

procedure RIRegisterTTIMEFIELD ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TTIMEFIELD ) do:

procedure RIRegisterTDATEFIELD ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TDATEFIELD ) do:

procedure RIRegisterTDATETIMEFIELD ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TDATETIMEFIELD ) do:
        RegisterPropertyHelper ( @ TDATETIMEFIELDVALUE_R , @ TDATETIMEFIELDVALUE_W , 'Value' )
        RegisterPropertyHelper ( @ TDATETIMEFIELDDISPLAYFORMAT_R , @ TDATETIMEFIELDDISPLAYFORMAT_W , 'DisplayFormat' )

procedure RIRegisterTBOOLEANFIELD ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TBOOLEANFIELD ) do:
        RegisterPropertyHelper ( @ TBOOLEANFIELDVALUE_R , @ TBOOLEANFIELDVALUE_W , 'Value' )
        RegisterPropertyHelper ( @ TBOOLEANFIELDDISPLAYVALUES_R , @ TBOOLEANFIELDDISPLAYVALUES_W , 'DisplayValues' )

procedure RIRegisterTCURRENCYFIELD ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TCURRENCYFIELD ) do:

procedure RIRegisterTFLOATFIELD ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TFLOATFIELD ) do:
        {$IFNDEF FPC}
        RegisterPropertyHelper ( @ TFLOATFIELDCURRENCY_R , @ TFLOATFIELDCURRENCY_W , 'Currency' )
        {$ENDIF}
        RegisterPropertyHelper ( @ TFLOATFIELDVALUE_R , @ TFLOATFIELDVALUE_W , 'Value' )
        RegisterPropertyHelper ( @ TFLOATFIELDMAXVALUE_R , @ TFLOATFIELDMAXVALUE_W , 'MaxValue' )
        RegisterPropertyHelper ( @ TFLOATFIELDMINVALUE_R , @ TFLOATFIELDMINVALUE_W , 'MinValue' )
        RegisterPropertyHelper ( @ TFLOATFIELDPRECISION_R , @ TFLOATFIELDPRECISION_W , 'Precision' )

procedure RIRegisterTAUTOINCFIELD ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TAUTOINCFIELD ) do:

procedure RIRegisterTWORDFIELD ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TWORDFIELD ) do:

procedure RIRegisterTLARGEINTFIELD ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TLARGEINTFIELD ) do:
        RegisterPropertyHelper ( @ TLARGEINTFIELDASLARGEINT_R , @ TLARGEINTFIELDASLARGEINT_W , 'AsLargeInt' )
        RegisterPropertyHelper ( @ TLARGEINTFIELDVALUE_R , @ TLARGEINTFIELDVALUE_W , 'Value' )
        RegisterPropertyHelper ( @ TLARGEINTFIELDMAXVALUE_R , @ TLARGEINTFIELDMAXVALUE_W , 'MaxValue' )
        RegisterPropertyHelper ( @ TLARGEINTFIELDMINVALUE_R , @ TLARGEINTFIELDMINVALUE_W , 'MinValue' )

procedure RIRegisterTSMALLINTFIELD ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TSMALLINTFIELD ) do:

procedure RIRegisterTINTEGERFIELD ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TINTEGERFIELD ) do:
        RegisterPropertyHelper ( @ TINTEGERFIELDVALUE_R , @ TINTEGERFIELDVALUE_W , 'Value' )
        RegisterPropertyHelper ( @ TINTEGERFIELDMAXVALUE_R , @ TINTEGERFIELDMAXVALUE_W , 'MaxValue' )
        RegisterPropertyHelper ( @ TINTEGERFIELDMINVALUE_R , @ TINTEGERFIELDMINVALUE_W , 'MinValue' )

procedure RIRegisterTNUMERICFIELD ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TNUMERICFIELD ) do:
        RegisterPropertyHelper ( @ TNUMERICFIELDDISPLAYFORMAT_R , @ TNUMERICFIELDDISPLAYFORMAT_W , 'DisplayFormat' )
        RegisterPropertyHelper ( @ TNUMERICFIELDEDITFORMAT_R , @ TNUMERICFIELDEDITFORMAT_W , 'EditFormat' )

{$IFNDEF FPC}
procedure RIRegisterTWIDESTRINGFIELD ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TWIDESTRINGFIELD ) do:
        RegisterPropertyHelper ( @ TWIDESTRINGFIELDVALUE_R , @ TWIDESTRINGFIELDVALUE_W , 'Value' )
{$ENDIF}

procedure RIRegisterTSTRINGFIELD ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TSTRINGFIELD ) do:
        RegisterPropertyHelper ( @ TSTRINGFIELDVALUE_R , @ TSTRINGFIELDVALUE_W , 'Value' )
        {$IFNDEF FPC}
        RegisterPropertyHelper ( @ TSTRINGFIELDFIXEDCHAR_R , @ TSTRINGFIELDFIXEDCHAR_W , 'FixedChar' )
        RegisterPropertyHelper ( @ TSTRINGFIELDTRANSLITERATE_R , @ TSTRINGFIELDTRANSLITERATE_W , 'Transliterate' )
        {$ENDIF}

procedure RIRegisterTFIELD ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TFIELD ) do:
        RegisterMethod ( @ TFIELD . ASSIGNVALUE , 'AssignValue' )
        RegisterVirtualMethod ( @ TFIELD . CLEAR , 'Clear' )
        RegisterMethod ( @ TFIELD . FOCUSCONTROL , 'FocusControl' )
        //  RegisterMethod(@TFIELD.GETDATA, 'GetData');
        RegisterVirtualMethod ( @ TFIELD . ISVALIDCHAR , 'IsValidChar' )
        RegisterMethod ( @ TFIELD . REFRESHLOOKUPLIST , 'RefreshLookupList' )
        //  RegisterMethod(@TFIELD.SETDATA, 'SetData');
        RegisterVirtualMethod ( @ TFIELD . SETFIELDTYPE , 'SetFieldType' )
        //  RegisterMethod(@TFIELD.VALIDATE, 'Validate');
        {$IFNDEF FPC}

        RegisterPropertyHelper ( @ TFIELDEDITMASK_R , @ TFIELDEDITMASK_W , 'EditMask' )
        RegisterPropertyHelper ( @ TFIELDEDITMASKPTR_R , nil , 'EditMaskPtr' )
        RegisterPropertyHelper ( @ TFIELDEDITMASK_R , @ TFIELDEDITMASK_W , 'EditMask' )
        RegisterPropertyHelper ( @ TFIELDEDITMASKPTR_R , nil , 'EditMaskPtr' )
        RegisterPropertyHelper ( @ TFIELDFULLNAME_R , nil , 'FullName' )
        RegisterPropertyHelper ( @ TFIELDLOOKUP_R , @ TFIELDLOOKUP_W , 'Lookup' )
        RegisterPropertyHelper ( @ TFIELDPARENTFIELD_R , @ TFIELDPARENTFIELD_W , 'ParentField' )
        RegisterPropertyHelper ( @ TFIELDVALIDCHARS_R , @ TFIELDVALIDCHARS_W , 'ValidChars' )
        RegisterPropertyHelper ( @ TFIELDAUTOGENERATEVALUE_R , @ TFIELDAUTOGENERATEVALUE_W , 'AutoGenerateValue' )

        {$IFDEF DELPHI6UP}
        RegisterPropertyHelper ( @ TFIELDASBCD_R , @ TFIELDASBCD_W , 'AsBCD' )
        {$ENDIF}
        {$ENDIF}
        RegisterPropertyHelper ( @ TFIELDASBOOLEAN_R , @ TFIELDASBOOLEAN_W , 'AsBoolean' )
        RegisterPropertyHelper ( @ TFIELDASCURRENCY_R , @ TFIELDASCURRENCY_W , 'AsCurrency' )
        RegisterPropertyHelper ( @ TFIELDASDATETIME_R , @ TFIELDASDATETIME_W , 'AsDateTime' )
        RegisterPropertyHelper ( @ TFIELDASFLOAT_R , @ TFIELDASFLOAT_W , 'AsFloat' )
        RegisterPropertyHelper ( @ TFIELDASINTEGER_R , @ TFIELDASINTEGER_W , 'AsInteger' )
        RegisterPropertyHelper ( @ TFIELDASSTRING_R , @ TFIELDASSTRING_W , 'AsString' )
        RegisterPropertyHelper ( @ TFIELDASVARIANT_R , @ TFIELDASVARIANT_W , 'AsVariant' )
        RegisterPropertyHelper ( @ TFIELDATTRIBUTESET_R , @ TFIELDATTRIBUTESET_W , 'AttributeSet' )
        RegisterPropertyHelper ( @ TFIELDCALCULATED_R , @ TFIELDCALCULATED_W , 'Calculated' )
        RegisterPropertyHelper ( @ TFIELDCANMODIFY_R , nil , 'CanModify' )
        RegisterPropertyHelper ( @ TFIELDCURVALUE_R , nil , 'CurValue' )
        RegisterPropertyHelper ( @ TFIELDDATASET_R , @ TFIELDDATASET_W , 'Dataset' )
        RegisterPropertyHelper ( @ TFIELDDATASIZE_R , nil , 'DataSize' )
        RegisterPropertyHelper ( @ TFIELDDATATYPE_R , nil , 'DataType' )
        RegisterPropertyHelper ( @ TFIELDDISPLAYNAME_R , nil , 'DisplayName' )
        RegisterPropertyHelper ( @ TFIELDDISPLAYTEXT_R , nil , 'DisplayText' )
        RegisterPropertyHelper ( @ TFIELDFIELDNO_R , nil , 'FieldNo' )
        RegisterPropertyHelper ( @ TFIELDISINDEXFIELD_R , nil , 'IsIndexField' )
        RegisterPropertyHelper ( @ TFIELDISNULL_R , nil , 'IsNull' )
        RegisterPropertyHelper ( @ TFIELDLOOKUPLIST_R , nil , 'LookupList' )
        RegisterPropertyHelper ( @ TFIELDNEWVALUE_R , @ TFIELDNEWVALUE_W , 'NewValue' )
        RegisterPropertyHelper ( @ TFIELDOFFSET_R , nil , 'Offset' )
        RegisterPropertyHelper ( @ TFIELDOLDVALUE_R , nil , 'OldValue' )
        RegisterPropertyHelper ( @ TFIELDSIZE_R , @ TFIELDSIZE_W , 'Size' )
        RegisterPropertyHelper ( @ TFIELDTEXT_R , @ TFIELDTEXT_W , 'Text' )
        RegisterPropertyHelper ( @ TFIELDVALUE_R , @ TFIELDVALUE_W , 'Value' )
        RegisterPropertyHelper ( @ TFIELDALIGNMENT_R , @ TFIELDALIGNMENT_W , 'Alignment' )
        RegisterPropertyHelper ( @ TFIELDCUSTOMCONSTRAINT_R , @ TFIELDCUSTOMCONSTRAINT_W , 'CustomConstraint' )
        RegisterPropertyHelper ( @ TFIELDCONSTRAINTERRORMESSAGE_R , @ TFIELDCONSTRAINTERRORMESSAGE_W , 'ConstraintErrorMessage' )
        RegisterPropertyHelper ( @ TFIELDDEFAULTEXPRESSION_R , @ TFIELDDEFAULTEXPRESSION_W , 'DefaultExpression' )
        RegisterPropertyHelper ( @ TFIELDDISPLAYLABEL_R , @ TFIELDDISPLAYLABEL_W , 'DisplayLabel' )
        RegisterPropertyHelper ( @ TFIELDDISPLAYWIDTH_R , @ TFIELDDISPLAYWIDTH_W , 'DisplayWidth' )
        RegisterPropertyHelper ( @ TFIELDFIELDKIND_R , @ TFIELDFIELDKIND_W , 'FieldKind' )
        RegisterPropertyHelper ( @ TFIELDFIELDNAME_R , @ TFIELDFIELDNAME_W , 'FieldName' )
        RegisterPropertyHelper ( @ TFIELDHASCONSTRAINTS_R , nil , 'HasConstraints' )
        RegisterPropertyHelper ( @ TFIELDINDEX_R , @ TFIELDINDEX_W , 'Index' )
        RegisterPropertyHelper ( @ TFIELDIMPORTEDCONSTRAINT_R , @ TFIELDIMPORTEDCONSTRAINT_W , 'ImportedConstraint' )
        RegisterPropertyHelper ( @ TFIELDLOOKUPDATASET_R , @ TFIELDLOOKUPDATASET_W , 'LookupDataSet' )
        RegisterPropertyHelper ( @ TFIELDLOOKUPKEYFIELDS_R , @ TFIELDLOOKUPKEYFIELDS_W , 'LookupKeyFields' )
        RegisterPropertyHelper ( @ TFIELDLOOKUPRESULTFIELD_R , @ TFIELDLOOKUPRESULTFIELD_W , 'LookupResultField' )
        RegisterPropertyHelper ( @ TFIELDKEYFIELDS_R , @ TFIELDKEYFIELDS_W , 'KeyFields' )
        RegisterPropertyHelper ( @ TFIELDLOOKUPCACHE_R , @ TFIELDLOOKUPCACHE_W , 'LookupCache' )
        RegisterPropertyHelper ( @ TFIELDORIGIN_R , @ TFIELDORIGIN_W , 'Origin' )
        RegisterPropertyHelper ( @ TFIELDPROVIDERFLAGS_R , @ TFIELDPROVIDERFLAGS_W , 'ProviderFlags' )
        RegisterPropertyHelper ( @ TFIELDREADONLY_R , @ TFIELDREADONLY_W , 'ReadOnly' )
        RegisterPropertyHelper ( @ TFIELDREQUIRED_R , @ TFIELDREQUIRED_W , 'Required' )
        RegisterPropertyHelper ( @ TFIELDVISIBLE_R , @ TFIELDVISIBLE_W , 'Visible' )
        RegisterEventPropertyHelper ( @ TFIELDONCHANGE_R , @ TFIELDONCHANGE_W , 'OnChange' )
        RegisterEventPropertyHelper ( @ TFIELDONGETTEXT_R , @ TFIELDONGETTEXT_W , 'OnGetText' )
        RegisterEventPropertyHelper ( @ TFIELDONSETTEXT_R , @ TFIELDONSETTEXT_W , 'OnSetText' )
        RegisterEventPropertyHelper ( @ TFIELDONVALIDATE_R , @ TFIELDONVALIDATE_W , 'OnValidate' )

procedure RIRegisterTLOOKUPLIST ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TLOOKUPLIST ) do:
        RegisterConstructor ( @ TLOOKUPLIST . CREATE , 'Create' )
        {$IFDEF DELPHI2009UP}
        RegisterVirtualAbstractMethod ( TDefaultLookupList , @ TDefaultLookupList . ADD , 'Add' )
        RegisterVirtualAbstractMethod ( TDefaultLookupList , @ TDefaultLookupList . CLEAR , 'Clear' )
        RegisterVirtualAbstractMethod ( TDefaultLookupList , @ TDefaultLookupList . VALUEOFKEY , 'ValueOfKey' )
        {$ELSE}
        RegisterMethod ( @ TLOOKUPLIST . ADD , 'Add' )
        RegisterMethod ( @ TLOOKUPLIST . CLEAR , 'Clear' )
        RegisterMethod ( @ TLOOKUPLIST . VALUEOFKEY , 'ValueOfKey' )
        {$ENDIF}

procedure RIRegisterTFIELDS ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TFIELDS ) do:
        RegisterConstructor ( @ TFIELDS . CREATE , 'Create' )
        RegisterMethod ( @ TFIELDS . ADD , 'Add' )
        RegisterMethod ( @ TFIELDS . CHECKFIELDNAME , 'CheckFieldName' )
        RegisterMethod ( @ TFIELDS . CHECKFIELDNAMES , 'CheckFieldNames' )
        RegisterMethod ( @ TFIELDS . CLEAR , 'Clear' )
        RegisterMethod ( @ TFIELDS . FINDFIELD , 'FindField' )
        RegisterMethod ( @ TFIELDS . FIELDBYNAME , 'FieldByName' )
        RegisterMethod ( @ TFIELDS . FIELDBYNUMBER , 'FieldByNumber' )
        RegisterMethod ( @ TFIELDS . GETFIELDNAMES , 'GetFieldNames' )
        RegisterMethod ( @ TFIELDS . INDEXOF , 'IndexOf' )
        RegisterMethod ( @ TFIELDS . REMOVE , 'Remove' )
        RegisterPropertyHelper ( @ TFIELDSCOUNT_R , nil , 'Count' )
        RegisterPropertyHelper ( @ TFIELDSDATASET_R , nil , 'Dataset' )
        RegisterPropertyHelper ( @ TFIELDSFIELDS_R , @ TFIELDSFIELDS_W , 'Fields' )

{$IFNDEF FPC}
procedure RIRegisterTFIELDLIST ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TFIELDLIST ) do:
        RegisterMethod ( @ TFIELDLIST . FIELDBYNAME , 'FieldByName' )
        RegisterMethod ( @ TFIELDLIST . FIND , 'Find' )
        RegisterPropertyHelper ( @ TFIELDLISTFIELDS_R , nil , 'Fields' )

procedure RIRegisterTFIELDDEFLIST ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TFIELDDEFLIST ) do:
        RegisterMethod ( @ TFIELDDEFLIST . FIELDBYNAME , 'FieldByName' )
        RegisterMethod ( @ TFIELDDEFLIST . FIND , 'Find' )
        RegisterPropertyHelper ( @ TFIELDDEFLISTFIELDDEFS_R , nil , 'FieldDefs' )

procedure RIRegisterTFLATLIST ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TFLATLIST ) do:
        RegisterConstructor ( @ TFLATLIST . CREATE , 'Create' )
        RegisterMethod ( @ TFLATLIST . UPDATE , 'Update' )
        RegisterPropertyHelper ( @ TFLATLISTDATASET_R , nil , 'Dataset' )
{$ENDIF}

procedure RIRegisterTINDEXDEFS ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TINDEXDEFS ) do:
        RegisterConstructor ( @ TINDEXDEFS . CREATE , 'Create' )
        RegisterMethod ( @ TINDEXDEFS . ADDINDEXDEF , 'AddIndexDef' )
        RegisterMethod ( @ TINDEXDEFS . FIND , 'Find' )
        RegisterMethod ( @ TINDEXDEFS . UPDATE , 'Update' )
        RegisterMethod ( @ TINDEXDEFS . FINDINDEXFORFIELDS , 'FindIndexForFields' )
        RegisterMethod ( @ TINDEXDEFS . GETINDEXFORFIELDS , 'GetIndexForFields' )
        RegisterMethod ( @ TINDEXDEFS . ADD , 'Add' )
        RegisterPropertyHelper ( @ TINDEXDEFSITEMS_R , @ TINDEXDEFSITEMS_W , 'Items' )

procedure RIRegisterTINDEXDEF ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TINDEXDEF ) do:
        RegisterConstructor ( @ TINDEXDEF . CREATE , 'Create' )
        {$IFNDEF FPC}
        RegisterPropertyHelper ( @ TINDEXDEFFIELDEXPRESSION_R , nil , 'FieldExpression' )
        RegisterPropertyHelper ( @ TINDEXDEFCASEINSFIELDS_R , @ TINDEXDEFCASEINSFIELDS_W , 'CaseInsFields' )
        RegisterPropertyHelper ( @ TINDEXDEFGROUPINGLEVEL_R , @ TINDEXDEFGROUPINGLEVEL_W , 'GroupingLevel' )
        RegisterPropertyHelper ( @ TINDEXDEFDESCFIELDS_R , @ TINDEXDEFDESCFIELDS_W , 'DescFields' )

        {$ENDIF}
        RegisterPropertyHelper ( @ TINDEXDEFEXPRESSION_R , @ TINDEXDEFEXPRESSION_W , 'Expression' )
        RegisterPropertyHelper ( @ TINDEXDEFFIELDS_R , @ TINDEXDEFFIELDS_W , 'Fields' )
        RegisterPropertyHelper ( @ TINDEXDEFOPTIONS_R , @ TINDEXDEFOPTIONS_W , 'Options' )
        RegisterPropertyHelper ( @ TINDEXDEFSOURCE_R , @ TINDEXDEFSOURCE_W , 'Source' )

procedure RIRegisterTFIELDDEFS ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TFIELDDEFS ) do:
        RegisterConstructor ( @ TFIELDDEFS . CREATE , 'Create' )
        RegisterMethod ( @ TFIELDDEFS . ADDFIELDDEF , 'AddFieldDef' )
        RegisterMethod ( @ TFIELDDEFS . FIND , 'Find' )
        RegisterMethod ( @ TFIELDDEFS . UPDATE , 'Update' )
        {$IFNDEF FPC}
        RegisterMethod ( @ TFIELDDEFS . ADD , 'Add' )
        RegisterPropertyHelper ( @ TFIELDDEFSPARENTDEF_R , nil , 'ParentDef' )

        {$ENDIF}
        RegisterPropertyHelper ( @ TFIELDDEFSHIDDENFIELDS_R , @ TFIELDDEFSHIDDENFIELDS_W , 'HiddenFields' )
        RegisterPropertyHelper ( @ TFIELDDEFSITEMS_R , @ TFIELDDEFSITEMS_W , 'Items' )

procedure RIRegisterTFIELDDEF ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TFIELDDEF ) do:
        //  RegisterConstructor(@TFIELDDEF.CREATE, 'Create');
        {$IFNDEF FPC}
        RegisterMethod ( @ TFIELDDEF . ADDCHILD , 'AddChild' )
        RegisterMethod ( @ TFIELDDEF . HASCHILDDEFS , 'HasChildDefs' )

        {$ENDIF}
        RegisterMethod ( @ TFIELDDEF . CREATEFIELD , 'CreateField' )
        {$IFNDEF FPC}
        RegisterPropertyHelper ( @ TFIELDDEFFIELDNO_R , @ TFIELDDEFFIELDNO_W , 'FieldNo' )
        RegisterPropertyHelper ( @ TFIELDDEFPARENTDEF_R , nil , 'ParentDef' )
        RegisterPropertyHelper ( @ TFIELDDEFCHILDDEFS_R , @ TFIELDDEFCHILDDEFS_W , 'ChildDefs' )
        RegisterPropertyHelper ( @ TFIELDDEFREQUIRED_R , @ TFIELDDEFREQUIRED_W , 'Required' )

        {$ENDIF}
        RegisterPropertyHelper ( @ TFIELDDEFFIELDCLASS_R , nil , 'FieldClass' )
        RegisterPropertyHelper ( @ TFIELDDEFINTERNALCALCFIELD_R , @ TFIELDDEFINTERNALCALCFIELD_W , 'InternalCalcField' )
        RegisterPropertyHelper ( @ TFIELDDEFATTRIBUTES_R , @ TFIELDDEFATTRIBUTES_W , 'Attributes' )
        RegisterPropertyHelper ( @ TFIELDDEFDATATYPE_R , @ TFIELDDEFDATATYPE_W , 'DataType' )
        RegisterPropertyHelper ( @ TFIELDDEFPRECISION_R , @ TFIELDDEFPRECISION_W , 'Precision' )
        RegisterPropertyHelper ( @ TFIELDDEFSIZE_R , @ TFIELDDEFSIZE_W , 'Size' )

{$IFNDEF FPC}
procedure RIRegisterTDEFCOLLECTION ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TDEFCOLLECTION ) do:
        RegisterConstructor ( @ TDEFCOLLECTION . CREATE , 'Create' )
        RegisterMethod ( @ TDEFCOLLECTION . FIND , 'Find' )
        RegisterMethod ( @ TDEFCOLLECTION . GETITEMNAMES , 'GetItemNames' )
        RegisterMethod ( @ TDEFCOLLECTION . INDEXOF , 'IndexOf' )
        RegisterPropertyHelper ( @ TDEFCOLLECTIONDATASET_R , nil , 'Dataset' )
        RegisterPropertyHelper ( @ TDEFCOLLECTIONUPDATED_R , @ TDEFCOLLECTIONUPDATED_W , 'Updated' )

procedure RIRegisterTNAMEDITEM ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TNAMEDITEM ) do:
        RegisterPropertyHelper ( @ TNAMEDITEMNAME_R , @ TNAMEDITEMNAME_W , 'Name' )
{$ENDIF}

procedure RIRegister_DB ( CL : TPSRuntimeClassImporter ):
    RIRegisterTFIELDDEF ( Cl )
    RIRegisterTFIELDDEFS ( Cl )
    RIRegisterTINDEXDEF ( Cl )
    RIRegisterTINDEXDEFS ( Cl )
    RIRegisterTFIELDS ( Cl )
    RIRegisterTLOOKUPLIST ( Cl )
    RIRegisterTFIELD ( Cl )
    RIRegisterTSTRINGFIELD ( Cl )
    RIRegisterTNUMERICFIELD ( Cl )
    RIRegisterTINTEGERFIELD ( Cl )
    RIRegisterTSMALLINTFIELD ( Cl )
    RIRegisterTLARGEINTFIELD ( Cl )
    RIRegisterTWORDFIELD ( Cl )
    RIRegisterTAUTOINCFIELD ( Cl )
    RIRegisterTFLOATFIELD ( Cl )
    RIRegisterTCURRENCYFIELD ( Cl )
    RIRegisterTBOOLEANFIELD ( Cl )
    RIRegisterTDATETIMEFIELD ( Cl )
    RIRegisterTDATEFIELD ( Cl )
    RIRegisterTTIMEFIELD ( Cl )
    RIRegisterTBINARYFIELD ( Cl )
    RIRegisterTBYTESFIELD ( Cl )
    RIRegisterTVARBYTESFIELD ( Cl )
    {$IFNDEF FPC}
    RIRegisterTNAMEDITEM ( Cl )
    RIRegisterTDEFCOLLECTION ( Cl )
    RIRegisterTWIDESTRINGFIELD ( Cl )
    RIRegisterTFLATLIST ( Cl )
    RIRegisterTFIELDDEFLIST ( Cl )
    RIRegisterTFIELDLIST ( Cl )
    RIRegisterTBCDFIELD ( Cl )
    {$IFDEF DELPHI6UP}
    RIRegisterTFMTBCDFIELD ( Cl )
    {$ENDIF}
    {$ENDIF}

    RIRegisterTBLOBFIELD ( Cl )
    RIRegisterTMEMOFIELD ( Cl )
    RIRegisterTGRAPHICFIELD ( Cl )
    {$IFNDEF FPC}
    RIRegisterTOBJECTFIELD ( Cl )
    RIRegisterTADTFIELD ( Cl )
    RIRegisterTARRAYFIELD ( Cl )
    RIRegisterTDATASETFIELD ( Cl )
    RIRegisterTREFERENCEFIELD ( Cl )
    RIRegisterTVARIANTFIELD ( Cl )
    RIRegisterTGUIDFIELD ( Cl )
    {$ENDIF}
    RIRegisterTPARAM ( Cl )
    RIRegisterTPARAMS ( Cl )
    RIRegisterTDATASET ( Cl )

{$IFDEF USEIMPORTER}
initialization
RIImporter . Invoke ( RIRegister_DB )
{$ENDIF}
end.
