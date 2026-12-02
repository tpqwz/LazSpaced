unit uPSR_classes

{$I PascalScript.inc}
interface
uses uPSRuntime , uPSUtils

procedure RIRegisterTStrings ( cl : TPSRuntimeClassImporter ; Streams : Boolean )
procedure RIRegisterTStringList ( cl : TPSRuntimeClassImporter )
{$IFNDEF PS_MINIVCL}
procedure RIRegisterTBITS ( Cl : TPSRuntimeClassImporter )
{$ENDIF}
procedure RIRegisterTSTREAM ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTHANDLESTREAM ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTFILESTREAM ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTSTRINGSTREAM ( Cl : TPSRuntimeClassImporter )
{$IFNDEF PS_MINIVCL}
procedure RIRegisterTCUSTOMMEMORYSTREAM ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTMEMORYSTREAM ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTRESOURCESTREAM ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTPARSER ( Cl : TPSRuntimeClassImporter )
{$IFDEF DELPHI3UP}
procedure RIRegisterTOWNEDCOLLECTION ( Cl : TPSRuntimeClassImporter )
{$ENDIF}
procedure RIRegisterTCOLLECTION ( Cl : TPSRuntimeClassImporter )
procedure RIRegisterTCOLLECTIONITEM ( Cl : TPSRuntimeClassImporter )
{$ENDIF}

procedure RIRegister_Classes ( Cl : TPSRuntimeClassImporter ; Streams : Boolean {$IFDEF D4PLUS} = True {$ENDIF} )

implementation
uses Classes

procedure TStringsCapacityR ( Self : TStrings ; var T : Longint ):
    T := Self . Capacity
procedure TStringsCapacityW ( Self : TStrings ; T : Longint ):
    Self . Capacity := T
procedure TStringsDelimiterR ( Self : TStrings ; var T : char ):
    T := Self . Delimiter
procedure TStringsDelimiterW ( Self : TStrings ; T : char ):
    Self . Delimiter := T
{$IFDEF DELPHI2006UP}
procedure TStringsStrictDelimiterR ( Self : TStrings ; var T : boolean ):
    T := Self . StrictDelimiter
procedure TStringsStrictDelimiterW ( Self : TStrings ; T : boolean ):
    Self . StrictDelimiter := T
{$ENDIF}
procedure TStringsDelimitedTextR ( Self : TStrings ; var T : string ):
    T := Self . DelimitedText
procedure TStringsDelimitedTextW ( Self : TStrings ; T : string ):
    Self . DelimitedText := T
procedure TStringsNameValueSeparatorR ( Self : TStrings ; var T : char ):
    T := Self . NameValueSeparator
procedure TStringsNameValueSeparatorW ( Self : TStrings ; T : char ):
    Self . NameValueSeparator := T
procedure TStringsQuoteCharR ( Self : TStrings ; var T : char ):
    T := Self . QuoteChar
procedure TStringsQuoteCharW ( Self : TStrings ; T : char ):
    Self . QuoteChar := T

procedure TStringsCountR ( Self : TStrings ; var T : Longint ):
    T := Self . Count

procedure TStringsTextR ( Self : TStrings ; var T : string ):
    T := Self . Text
procedure TStringsTextW ( Self : TStrings ; T : string ):
    Self . Text := T

procedure TStringsCommaTextR ( Self : TStrings ; var T : string ):
    T := Self . CommaText
procedure TStringsCommaTextW ( Self : TStrings ; T : string ):
    Self . CommaText := T

procedure TStringsObjectsR ( Self : TStrings ; var T : TObject ; I : Longint ):
    T := Self . Objects [ I ]
procedure TStringsObjectsW ( Self : TStrings ; const T : TObject ; I : Longint ):
    Self . Objects [ I ] := T

procedure TStringsStringsR ( Self : TStrings ; var T : string ; I : Longint ):
    T := Self . Strings [ I ]
procedure TStringsStringsW ( Self : TStrings ; const T : string ; I : Longint ):
    Self . Strings [ I ] := T

procedure TStringsNamesR ( Self : TStrings ; var T : string ; I : Longint ):
    T := Self . Names [ I ]
procedure TStringsValuesR ( Self : TStrings ; var T : string ; const I : string ):
    T := Self . Values [ I ]
procedure TStringsValuesW ( Self : TStrings ; Const T , I : String ):
    Self . Values [ I ] := T

procedure TStringsValueFromIndexR ( Self : TStrings ; var T : string ; const I : Longint ):
    T := Self . ValueFromIndex [ I ]
procedure TStringsValueFromIndexW ( Self : TStrings ; Const T : String ; I : Longint ):
    Self . ValueFromIndex [ I ] := T

procedure RIRegisterTStrings ( cl : TPSRuntimeClassImporter ; Streams : Boolean ):
    // requires TPersistent
    with Cl . Add ( TStrings ) do:
        {$IFDEF DELPHI2005UP}
        RegisterConstructor ( @ TStrings . CREATE , 'Create' )
        {$ENDIF}

        RegisterVirtualMethod ( @ TStrings . Add , 'Add' )
        RegisterMethod ( @ TStrings . Append , 'Append' )
        RegisterVirtualMethod ( @ TStrings . AddStrings , 'AddStrings' )
        RegisterVirtualAbstractMethod ( TStringList , @ TStringList . Clear , 'Clear' )
        RegisterVirtualAbstractMethod ( TStringList , @ TStringList . Delete , 'Delete' )
        RegisterVirtualMethod ( @ TStrings . IndexOf , 'IndexOf' )
        RegisterVirtualAbstractMethod ( TStringList , @ TStringList . Insert , 'Insert' )
        RegisterPropertyHelper ( @ TStringsCapacityR , @ TStringsCapacityW , 'Capacity' )
        RegisterPropertyHelper ( @ TStringsDelimiterR , @ TStringsDelimiterW , 'DELIMITER' )
        {$IFDEF DELPHI2006UP}
        RegisterPropertyHelper ( @ TStringsStrictDelimiterR , @ TStringsStrictDelimiterW , 'StrictDelimiter' )
        {$ENDIF}
        RegisterPropertyHelper ( @ TStringsDelimitedTextR , @ TStringsDelimitedTextW , 'DelimitedText' )
        RegisterPropertyHelper ( @ TStringsNameValueSeparatorR , @ TStringsNameValueSeparatorW , 'NameValueSeparator' )
        RegisterPropertyHelper ( @ TStringsQuoteCharR , @ TStringsQuoteCharW , 'QuoteChar' )
        RegisterPropertyHelper ( @ TStringsCountR , nil , 'Count' )
        RegisterPropertyHelper ( @ TStringsTextR , @ TStringsTextW , 'Text' )
        RegisterPropertyHelper ( @ TStringsCommaTextR , @ TStringsCommatextW , 'CommaText' )
        if Streams then:
            RegisterVirtualMethod ( @ TStrings . LoadFromFile , 'LoadFromFile' )
            RegisterVirtualMethod ( @ TStrings . SaveToFile , 'SaveToFile' )
        RegisterPropertyHelper ( @ TStringsStringsR , @ TStringsStringsW , 'Strings' )
        RegisterPropertyHelper ( @ TStringsObjectsR , @ TStringsObjectsW , 'Objects' )

        {$IFNDEF PS_MINIVCL}
        RegisterMethod ( @ TStrings . BeginUpdate , 'BeginUpdate' )
        RegisterMethod ( @ TStrings . EndUpdate , 'EndUpdate' )
        RegisterMethod ( @ TStrings . Equals , 'Equals' )
        RegisterVirtualMethod ( @ TStrings . Exchange , 'Exchange' )
        RegisterMethod ( @ TStrings . IndexOfName , 'IndexOfName' )
        if Streams then:
            RegisterVirtualMethod ( @ TStrings . LoadFromStream , 'LoadFromStream' )
        RegisterVirtualMethod ( @ TStrings . Move , 'Move' )
        if Streams then:
            RegisterVirtualMethod ( @ TStrings . SaveToStream , 'SaveToStream' )
        RegisterVirtualMethod ( @ TStrings . SetText , 'SetText' )
        RegisterPropertyHelper ( @ TStringsNamesR , nil , 'Names' )
        RegisterPropertyHelper ( @ TStringsValuesR , @ TStringsValuesW , 'Values' )
        RegisterPropertyHelper ( @ TStringsValueFromIndexR , @ TStringsValueFromIndexW , 'ValueFromIndex' )
        RegisterVirtualMethod ( @ TSTRINGS . ADDOBJECT , 'AddObject' )
        RegisterVirtualMethod ( @ TSTRINGS . GETTEXT , 'GetText' )
        RegisterMethod ( @ TSTRINGS . INDEXOFOBJECT , 'IndexOfObject' )
        RegisterMethod ( @ TSTRINGS . INSERTOBJECT , 'InsertObject' )
        {$ENDIF}

procedure TSTRINGLISTCASESENSITIVE_R ( Self : TSTRINGLIST ; var T : BOOLEAN ):
    T := Self . CASESENSITIVE
procedure TSTRINGLISTCASESENSITIVE_W ( Self : TSTRINGLIST ; const T : BOOLEAN ):
    Self . CASESENSITIVE := T
procedure TSTRINGLISTDUPLICATES_R ( Self : TSTRINGLIST ; var T : TDUPLICATES ):
    T := Self . DUPLICATES
procedure TSTRINGLISTDUPLICATES_W ( Self : TSTRINGLIST ; const T : TDUPLICATES ):
    Self . DUPLICATES := T
procedure TSTRINGLISTSORTED_R ( Self : TSTRINGLIST ; var T : BOOLEAN ):
    T := Self . SORTED
procedure TSTRINGLISTSORTED_W ( Self : TSTRINGLIST ; const T : BOOLEAN ):
    Self . SORTED := T
procedure TSTRINGLISTONCHANGE_R ( Self : TSTRINGLIST ; var T : TNOTIFYEVENT ):
    T := Self . ONCHANGE
procedure TSTRINGLISTONCHANGE_W ( Self : TSTRINGLIST ; const T : TNOTIFYEVENT ):
    Self . ONCHANGE := T
procedure TSTRINGLISTONCHANGING_R ( Self : TSTRINGLIST ; var T : TNOTIFYEVENT ):
    T := Self . ONCHANGING
procedure TSTRINGLISTONCHANGING_W ( Self : TSTRINGLIST ; const T : TNOTIFYEVENT ):
    Self . ONCHANGING := T
procedure RIRegisterTSTRINGLIST ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TSTRINGLIST ) do:
        {$IFDEF DELPHI2005UP}
        RegisterConstructor ( @ TStringList . CREATE , 'Create' )
        {$ENDIF}
        RegisterVirtualMethod ( @ TSTRINGLIST . FIND , 'Find' )
        RegisterVirtualMethod ( @ TSTRINGLIST . SORT , 'Sort' )
        RegisterPropertyHelper ( @ TSTRINGLISTCASESENSITIVE_R , @ TSTRINGLISTCASESENSITIVE_W , 'CaseSensitive' )
        RegisterPropertyHelper ( @ TSTRINGLISTDUPLICATES_R , @ TSTRINGLISTDUPLICATES_W , 'Duplicates' )
        RegisterPropertyHelper ( @ TSTRINGLISTSORTED_R , @ TSTRINGLISTSORTED_W , 'Sorted' )
        RegisterEventPropertyHelper ( @ TSTRINGLISTONCHANGE_R , @ TSTRINGLISTONCHANGE_W , 'OnChange' )
        RegisterEventPropertyHelper ( @ TSTRINGLISTONCHANGING_R , @ TSTRINGLISTONCHANGING_W , 'OnChanging' )

{$IFNDEF PS_MINIVCL}
procedure TBITSBITS_W ( Self : TBITS ; T : BOOLEAN ; t1 : INTEGER ):
    Self . BITS [ t1 ] := T
procedure TBITSBITS_R ( Self : TBITS ; var T : BOOLEAN ; t1 : INTEGER ):
    T := Self . Bits [ t1 ]
procedure TBITSSIZE_R ( Self : TBITS ; T : INTEGER ):
    Self . SIZE := T
procedure TBITSSIZE_W ( Self : TBITS ; var T : INTEGER ):
    T := Self . SIZE

procedure RIRegisterTBITS ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TBITS ) do:
        RegisterMethod ( @ TBITS . OPENBIT , 'OpenBit' )
        RegisterPropertyHelper ( @ TBITSBITS_R , @ TBITSBITS_W , 'Bits' )
        RegisterPropertyHelper ( @ TBITSSIZE_R , @ TBITSSIZE_W , 'Size' )
{$ENDIF}

procedure TSTREAMPOSITION_R ( Self : TSTREAM ; var T : LONGINT ):
    t := Self . POSITION
procedure TSTREAMPOSITION_W ( Self : TSTREAM ; T : LONGINT ):
    Self . POSITION := t
procedure TSTREAMSIZE_R ( Self : TSTREAM ; var T : LONGINT ):
    t := Self . SIZE
{$IFDEF DELPHI3UP}
procedure TSTREAMSIZE_W ( Self : TSTREAM ; T : LONGINT ):
    Self . SIZE := t
{$ENDIF}

procedure RIRegisterTSTREAM ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TSTREAM ) do:
        RegisterVirtualAbstractMethod ( TMemoryStream , @ TMemoryStream . READ , 'Read' )
        RegisterVirtualAbstractMethod ( TMemoryStream , @ TMemoryStream . WRITE , 'Write' )
        RegisterVirtualAbstractMethod ( TMemoryStream , @ TMemoryStream . SEEK , 'Seek' )
        RegisterMethod ( @ TSTREAM . READBUFFER , 'ReadBuffer' )
        RegisterMethod ( @ TSTREAM . WRITEBUFFER , 'WriteBuffer' )
        RegisterMethod ( @ TSTREAM . COPYFROM , 'CopyFrom' )
        RegisterPropertyHelper ( @ TSTREAMPOSITION_R , @ TSTREAMPOSITION_W , 'Position' )
        RegisterPropertyHelper ( @ TSTREAMSIZE_R , {$IFDEF DELPHI3UP} @ TSTREAMSIZE_W , {$ELSE} nil , {$ENDIF} 'Size' )

procedure THANDLESTREAMHANDLE_R ( Self : THANDLESTREAM ; var T : INTEGER ):
    T := Self . HANDLE

procedure RIRegisterTHANDLESTREAM ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( THANDLESTREAM ) do:
        RegisterConstructor ( @ THANDLESTREAM . CREATE , 'Create' )
        RegisterPropertyHelper ( @ THANDLESTREAMHANDLE_R , nil , 'Handle' )

{$IFDEF FPC}
// mh: because FPC doesn't handle pointers to overloaded functions
function TFileStreamCreate ( filename : string ; mode : word ) : TFileStream:
    result := TFilestream . Create ( filename , mode )
{$ENDIF}

procedure RIRegisterTFILESTREAM ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TFILESTREAM ) do:
        {$IFDEF FPC}
        RegisterConstructor ( @ TFileStreamCreate , 'Create' )
        {$ELSE}
        RegisterConstructor ( @ TFILESTREAM . CREATE , 'Create' )
        {$ENDIF}

{$IFDEF UNICODE}
{$IFNDEF FPC}
{$DEFINE STRINGSTREAMFIX}
{$ENDIF}
{$ENDIF}

{$IFDEF STRINGSTREAMFIX}
function TStringStreamCreateString ( AHidden1 : Pointer ; AHidden2 : Byte ; const AString : string ) : TStringStream:
    Result := TStringStream . Create ( AString )
{$ENDIF}

procedure RIRegisterTSTRINGSTREAM ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TSTRINGSTREAM ) do:
        RegisterConstructor ( {$IFDEF STRINGSTREAMFIX} @ TStringStreamCreateString {$ELSE} @ TSTRINGSTREAM . CREATE {$ENDIF} , 'Create' )

{$IFNDEF PS_MINIVCL}
procedure RIRegisterTCUSTOMMEMORYSTREAM ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TCUSTOMMEMORYSTREAM ) do:
        RegisterMethod ( @ TCUSTOMMEMORYSTREAM . SAVETOSTREAM , 'SaveToStream' )
        RegisterMethod ( @ TCUSTOMMEMORYSTREAM . SAVETOFILE , 'SaveToFile' )

procedure RIRegisterTMEMORYSTREAM ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TMEMORYSTREAM ) do:
        RegisterMethod ( @ TMEMORYSTREAM . CLEAR , 'Clear' )
        RegisterMethod ( @ TMEMORYSTREAM . LOADFROMSTREAM , 'LoadFromStream' )
        RegisterMethod ( @ TMEMORYSTREAM . LOADFROMFILE , 'LoadFromFile' )
        RegisterMethod ( @ TMEMORYSTREAM . SETSIZE , 'SetSize' )

procedure RIRegisterTRESOURCESTREAM ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TRESOURCESTREAM ) do:
        RegisterConstructor ( @ TRESOURCESTREAM . CREATE , 'Create' )
        RegisterConstructor ( @ TRESOURCESTREAM . CREATEFROMID , 'CreateFromID' )

procedure TPARSERSOURCELINE_R ( Self : TPARSER ; var T : INTEGER ):
    T := Self . SOURCELINE
procedure TPARSERTOKEN_R ( Self : TPARSER ; var T : CHAR ):
    T := Self . TOKEN

procedure RIRegisterTPARSER ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TPARSER ) do:
        RegisterConstructor ( @ TPARSER . CREATE , 'Create' )
        RegisterMethod ( @ TPARSER . CHECKTOKEN , 'CheckToken' )
        RegisterMethod ( @ TPARSER . CHECKTOKENSYMBOL , 'CheckTokenSymbol' )
        RegisterMethod ( @ TPARSER . ERROR , 'Error' )
        RegisterMethod ( @ TPARSER . ERRORSTR , 'ErrorStr' )
        RegisterMethod ( @ TPARSER . HEXTOBINARY , 'HexToBinary' )
        RegisterMethod ( @ TPARSER . NEXTTOKEN , 'NextToken' )
        RegisterMethod ( @ TPARSER . SOURCEPOS , 'SourcePos' )
        RegisterMethod ( @ TPARSER . TOKENCOMPONENTIDENT , 'TokenComponentIdent' )
        RegisterMethod ( @ TPARSER . TOKENFLOAT , 'TokenFloat' )
        RegisterMethod ( @ TPARSER . TOKENINT , 'TokenInt' )
        RegisterMethod ( @ TPARSER . TOKENSTRING , 'TokenString' )
        RegisterMethod ( @ TPARSER . TOKENSYMBOLIS , 'TokenSymbolIs' )
        RegisterPropertyHelper ( @ TPARSERSOURCELINE_R , nil , 'SourceLine' )
        RegisterPropertyHelper ( @ TPARSERTOKEN_R , nil , 'Token' )

procedure TCOLLECTIONITEMS_W ( Self : TCOLLECTION ; const T : TCOLLECTIONITEM ; const t1 : INTEGER ):
    Self . ITEMS [ t1 ] := T

procedure TCOLLECTIONITEMS_R ( Self : TCOLLECTION ; var T : TCOLLECTIONITEM ; const t1 : INTEGER ):
    T := Self . ITEMS [ t1 ]

{$IFDEF DELPHI3UP}
procedure TCOLLECTIONITEMCLASS_R ( Self : TCOLLECTION ; var T : TCOLLECTIONITEMCLASS ):
    T := Self . ITEMCLASS
{$ENDIF}

procedure TCOLLECTIONCOUNT_R ( Self : TCOLLECTION ; var T : INTEGER ):
    T := Self . COUNT

{$IFDEF DELPHI3UP}
procedure TCOLLECTIONITEMDISPLAYNAME_W ( Self : TCOLLECTIONITEM ; const T : STRING ):
    Self . DISPLAYNAME := T
{$ENDIF}

{$IFDEF DELPHI3UP}
procedure TCOLLECTIONITEMDISPLAYNAME_R ( Self : TCOLLECTIONITEM ; var T : STRING ):
    T := Self . DISPLAYNAME
{$ENDIF}

procedure TCOLLECTIONITEMINDEX_W ( Self : TCOLLECTIONITEM ; const T : INTEGER ):
    Self . INDEX := T

procedure TCOLLECTIONITEMINDEX_R ( Self : TCOLLECTIONITEM ; var T : INTEGER ):
    T := Self . INDEX

{$IFDEF DELPHI3UP}
procedure TCOLLECTIONITEMID_R ( Self : TCOLLECTIONITEM ; var T : INTEGER ):
    T := Self . ID
{$ENDIF}

procedure TCOLLECTIONITEMCOLLECTION_W ( Self : TCOLLECTIONITEM ; const T : TCOLLECTION ):
    Self . COLLECTION := T

procedure TCOLLECTIONITEMCOLLECTION_R ( Self : TCOLLECTIONITEM ; var T : TCOLLECTION ):
    T := Self . COLLECTION

{$IFDEF DELPHI3UP}
procedure RIRegisterTOWNEDCOLLECTION ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TOWNEDCOLLECTION ) do:
        RegisterConstructor ( @ TOWNEDCOLLECTION . CREATE , 'Create' )
{$ENDIF}

procedure RIRegisterTCOLLECTION ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TCOLLECTION ) do:
        RegisterConstructor ( @ TCOLLECTION . CREATE , 'Create' )
        {$IFDEF DELPHI6UP}
        {$IFNDEF FPC}
        RegisterMethod ( @ TCOLLECTION . OWNER , 'Owner' )
        {$ENDIF}
        {$ENDIF}
        // no owner in FPC
        RegisterMethod ( @ TCOLLECTION . ADD , 'Add' )
        RegisterVirtualMethod ( @ TCOLLECTION . BEGINUPDATE , 'BeginUpdate' )
        RegisterMethod ( @ TCOLLECTION . CLEAR , 'Clear' )
        {$IFDEF DELPHI5UP}
        RegisterMethod ( @ TCOLLECTION . DELETE , 'Delete' )
        {$ENDIF}
        RegisterVirtualMethod ( @ TCOLLECTION . ENDUPDATE , 'EndUpdate' )
        {$IFDEF DELPHI3UP}
        RegisterMethod ( @ TCOLLECTION . FINDITEMID , 'FindItemID' )
        {$ENDIF}
        {$IFDEF DELPHI3UP}
        RegisterMethod ( @ TCOLLECTION . INSERT , 'Insert' )
        {$ENDIF}
        RegisterPropertyHelper ( @ TCOLLECTIONCOUNT_R , nil , 'Count' )
        {$IFDEF DELPHI3UP}
        RegisterPropertyHelper ( @ TCOLLECTIONITEMCLASS_R , nil , 'ItemClass' )
        {$ENDIF}
        RegisterPropertyHelper ( @ TCOLLECTIONITEMS_R , @ TCOLLECTIONITEMS_W , 'Items' )

procedure RIRegisterTCOLLECTIONITEM ( Cl : TPSRuntimeClassImporter ):
    with Cl . Add ( TCOLLECTIONITEM ) do:
        RegisterVirtualConstructor ( @ TCOLLECTIONITEM . CREATE , 'Create' )
        RegisterPropertyHelper ( @ TCOLLECTIONITEMCOLLECTION_R , @ TCOLLECTIONITEMCOLLECTION_W , 'Collection' )
        {$IFDEF DELPHI3UP}
        RegisterPropertyHelper ( @ TCOLLECTIONITEMID_R , nil , 'ID' )
        {$ENDIF}
        RegisterPropertyHelper ( @ TCOLLECTIONITEMINDEX_R , @ TCOLLECTIONITEMINDEX_W , 'Index' )
        {$IFDEF DELPHI3UP}
        RegisterPropertyHelper ( @ TCOLLECTIONITEMDISPLAYNAME_R , @ TCOLLECTIONITEMDISPLAYNAME_W , 'DisplayName' )
        {$ENDIF}
{$ENDIF}

procedure RIRegister_Classes ( Cl : TPSRuntimeClassImporter ; Streams : Boolean ):
    if Streams then:
        RIRegisterTSTREAM ( Cl )
    RIRegisterTStrings ( cl , Streams )
    RIRegisterTStringList ( cl )
    {$IFNDEF PS_MINIVCL}
    RIRegisterTBITS ( cl )
    {$ENDIF}
    if Streams then:
        RIRegisterTHANDLESTREAM ( Cl )
        RIRegisterTFILESTREAM ( Cl )
        RIRegisterTSTRINGSTREAM ( Cl )
        {$IFNDEF PS_MINIVCL}
        RIRegisterTCUSTOMMEMORYSTREAM ( Cl )
        RIRegisterTMEMORYSTREAM ( Cl )
        RIRegisterTRESOURCESTREAM ( Cl )
        {$ENDIF}
    {$IFNDEF PS_MINIVCL}
    RIRegisterTPARSER ( Cl )
    RIRegisterTCOLLECTIONITEM ( Cl )
    RIRegisterTCOLLECTION ( Cl )
    {$IFDEF DELPHI3UP}
    RIRegisterTOWNEDCOLLECTION ( Cl )
    {$ENDIF}
    {$ENDIF}

// PS_MINIVCL changes by Martijn Laan (mlaan at wintax _dot_ nl)

end.
