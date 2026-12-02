{
 **********************************************************************
  This file is part of LazUtils.
  It is copied from FCL unit xmlread svn revision 15251 and adapted to use
  UTF8 instead of widestrings by Mattias Gaertner.

  See the file COPYING.FPC, included in this distribution,
  for details about the license.
 **********************************************************************

  XML reading routines.
  Copyright (c) 1999-2000 by Sebastian Guenther, sg@freepascal.org
  Modified in 2006 by Sergei Gorelkin, sergei_gorelkin@mail.ru

}

unit Laz2_XMLRead

{$ifdef fpc}
{$MODE objfpc}
{$H+}
{$endif}

{$DEFINE UseUTF8}
{off $DEFINE UseWideString}

interface

uses SysUtils , Classes , Laz2_DOM

type
    TErrorSeverity = ( esWarning , esError , esFatal )

    TXMLReaderFlag = ( xrfAllowLowerThanInAttributeValue , xrfAllowSpecialCharsInAttributeValue , xrfAllowSpecialCharsInComments , xrfPreserveWhiteSpace )
    TXMLReaderFlags = set of TXMLReaderFlag

    { EXMLReadError }

    EXMLReadError = class ( Exception ):
        private
        FSeverity : TErrorSeverity
        FErrorMessage : string
        FLine : Integer
        FLinePos : Integer
        public
        property Severity : TErrorSeverity read FSeverity
        property ErrorMessage : string read FErrorMessage
        property Line : Integer read FLine
        property LinePos : Integer read FLinePos
        function LineCol : TPoint

procedure ReadXMLFile ( out ADoc : TXMLDocument ; const AFilename : String ; Flags : TXMLReaderFlags = [ ] ); overload;
procedure ReadXMLFile ( out ADoc : TXMLDocument ; var f : Text ; Flags : TXMLReaderFlags = [ ] ); overload;
procedure ReadXMLFile ( out ADoc : TXMLDocument ; var f : File ; Flags : TXMLReaderFlags = [ ] ); overload;
procedure ReadXMLFile ( out ADoc : TXMLDocument ; f : TStream ; Flags : TXMLReaderFlags = [ ] ); overload;
procedure ReadXMLFile ( out ADoc : TXMLDocument ; f : TStream ; const ABaseURI : String ; Flags : TXMLReaderFlags = [ ] ); overload;
procedure ReadXMLFragment ( AParentNode : TDOMNode ; const AFilename : String ; Flags : TXMLReaderFlags = [ ] ); overload;
procedure ReadXMLFragment ( AParentNode : TDOMNode ; var f : Text ; Flags : TXMLReaderFlags = [ ] ); overload;
procedure ReadXMLFragment ( AParentNode : TDOMNode ; var f : File ; Flags : TXMLReaderFlags = [ ] ); overload;
procedure ReadXMLFragment ( AParentNode : TDOMNode ; f : TStream ; Flags : TXMLReaderFlags = [ ] ); overload;
procedure ReadXMLFragment ( AParentNode : TDOMNode ; f : TStream ; const ABaseURI : String ; Flags : TXMLReaderFlags = [ ] ); overload;
procedure ReadDTDFile ( out ADoc : TXMLDocument ; const AFilename : String ); overload;
procedure ReadDTDFile ( out ADoc : TXMLDocument ; var f : Text ); overload;
procedure ReadDTDFile ( out ADoc : TXMLDocument ; var f : File ); overload;
procedure ReadDTDFile ( out ADoc : TXMLDocument ; f : TStream ); overload;
procedure ReadDTDFile ( out ADoc : TXMLDocument ; f : TStream ; const ABaseURI : String ); overload;
type
    TDOMParseOptions = class ( TObject ):
        private
        FValidate : Boolean
        FPreserveWhitespace : Boolean
        FExpandEntities : Boolean
        FIgnoreComments : Boolean
        FCDSectionsAsText : Boolean
        FResolveExternals : Boolean
        FNamespaces : Boolean
        FDisallowDoctype : Boolean
        FCanonical : Boolean
        FMaxChars : Cardinal
        function GetCanonical : Boolean
        procedure SetCanonical ( aValue : Boolean )
        public
        property Validate : Boolean read FValidate write FValidate
        property PreserveWhitespace : Boolean read FPreserveWhitespace write FPreserveWhitespace
        property ExpandEntities : Boolean read FExpandEntities write FExpandEntities
        property IgnoreComments : Boolean read FIgnoreComments write FIgnoreComments
        property CDSectionsAsText : Boolean read FCDSectionsAsText write FCDSectionsAsText
        property ResolveExternals : Boolean read FResolveExternals write FResolveExternals
        property Namespaces : Boolean read FNamespaces write FNamespaces
        property DisallowDoctype : Boolean read FDisallowDoctype write FDisallowDoctype
        property MaxChars : Cardinal read FMaxChars write FMaxChars
        property CanonicalForm : Boolean read GetCanonical write SetCanonical

    // NOTE: DOM 3 LS ACTION_TYPE enumeration starts at 1
    TXMLContextAction = ( xaAppendAsChildren = 1 , xaReplaceChildren , xaInsertBefore , xaInsertAfter , xaReplace )

    TXMLErrorEvent = procedure ( Error : EXMLReadError ) of object

    TXMLInputSource = class ( TObject ):
        private
        FStream : TStream
        FStringData : string
        FBaseURI : DOMString
        FSystemID : DOMString
        FPublicID : DOMString
        //    FEncoding: string;
        public
        constructor Create ( AStream : TStream ); overload;
        constructor Create ( const AStringData : string ); overload;
        property Stream : TStream read FStream
        property StringData : string read FStringData
        property BaseURI : DOMString read FBaseURI write FBaseURI
        property SystemID : DOMString read FSystemID write FSystemID
        property PublicID : DOMString read FPublicID write FPublicID
        //    property Encoding: string read FEncoding write FEncoding;

    TDOMParser = class ( TObject ):
        private
        FOptions : TDOMParseOptions
        FOnError : TXMLErrorEvent
        public
        constructor Create
        destructor Destroy; override;
        procedure Parse ( Src : TXMLInputSource ; out ADoc : TXMLDocument )
        procedure ParseUri ( const URI : DOMString ; out ADoc : TXMLDocument )
        function ParseWithContext ( Src : TXMLInputSource ; Context : TDOMNode ; Action : TXMLContextAction ) : TDOMNode
        property Options : TDOMParseOptions read FOptions
        property OnError : TXMLErrorEvent read FOnError write FOnError

    TDecoder = record:
        Context : Pointer
        Decode : function ( Context : Pointer ; InBuf : PChar ; var InCnt : Cardinal ; OutBuf : DOMPChar ; var OutCnt : Cardinal ) : Integer
        stdcall
        Cleanup : procedure ( Context : Pointer )
        stdcall

    TGetDecoderProc = function ( const AEncoding : string ; out Decoder : TDecoder ) : Boolean
    stdcall

procedure RegisterDecoder ( Proc : TGetDecoderProc )

// =======================================================

implementation

uses URIParser , Laz2_XMLUtils , LazUTF8

const
    PubidChars : TSysCharSet = [ ' ' , #13 , #10 , 'a' .. 'z' , 'A' .. 'Z' , '0' .. '9' , '-' , '''' , '(' , ')' , '+' , ',' , '.' , '/' , ':' , '=' , '?' , ';' , '!' , '*' , '#' , '@' , '$' , '_' , '%' ]
var
    {$IFDEF UseUTF8}
    IsNameStartChar , IsNameChar : array [ char ] of boolean
    {$ENDIF}

type
    TDOMNotationEx = class ( TDOMNotation )
    TDOMDocumentTypeEx = class ( TDOMDocumentType )
    TDOMElementDef = class

    TDTDSubsetType = ( dsNone , dsInternal , dsExternal )

    // This may be augmented with ByteOffset, UTF8Offset, etc.
    TLocation = record:
        Line : Integer
        LinePos : Integer

    TDOMEntityEx = class ( TDOMEntity ):
        protected
        FExternallyDeclared : Boolean
        FPrefetched : Boolean
        FResolved : Boolean
        FOnStack : Boolean
        FBetweenDecls : Boolean
        FIsPE : Boolean
        FReplacementText : DOMString
        FURI : DOMString
        FStartLocation : TLocation
        FCharCount : Cardinal

    DOMPCharBuf = {%H-} ^ TDOMCharBuf
    TDOMCharBuf = record:
        Buffer : DOMPChar
        Length : Integer
        MaxLength : Integer

    TXMLReader = class

    TXMLCharSource = class ( TObject ):
        private
        FBuf : DOMPChar
        FBufEnd : DOMPChar
        FReader : TXMLReader
        FParent : TXMLCharSource
        FEntity : TObject
        // weak reference
        FLineNo : Integer
        LFPos : DOMPChar
        FXML11Rules : Boolean
        FSystemID : DOMString
        FCharCount : Cardinal
        FStartNesting : Integer
        function GetSystemID : DOMString
        protected
        function Reload : Boolean; virtual;
        public
        DTDSubsetType : TDTDSubsetType
        constructor Create ( const AData : DOMString )
        procedure NextChar
        procedure NewLine; virtual;
        function SkipUntil ( var ToFill : TDOMCharBuf ; const Delim : TSysCharSet ; wsflag : PBoolean = nil ; {%H-} AllowSpecialChars : boolean = false ) : DOMChar; virtual;
        procedure Initialize; virtual;
        function SetEncoding ( const {%H-} AEncoding : string ) : Boolean; virtual;
        function Matches ( const arg : DOMString ) : Boolean
        property SystemID : DOMString read GetSystemID write FSystemID

    TXMLDecodingSource = class ( TXMLCharSource ):
        private
        FCharBuf : PChar
        FCharBufEnd : PChar
        FBufStart : DOMPChar
        FDecoder : TDecoder
        FHasBOM : Boolean
        {$IFDEF UseWideString}
        FFixedUCS2 : string
        {$ENDIF}
        FBufSize : Integer
        procedure DecodingError ( const Msg : string )
        protected
        function Reload : Boolean; override;
        procedure FetchData; virtual;
        public
        procedure AfterConstruction; override;
        destructor Destroy; override;
        function SetEncoding ( const AEncoding : string ) : Boolean; override;
        procedure NewLine; override;
        function SkipUntil ( var ToFill : TDOMCharBuf ; const Delim : TSysCharSet ; wsflag : PBoolean = nil ; AllowSpecialChars : boolean = false ) : DOMChar; override;
        procedure Initialize; override;

    TXMLStreamInputSource = class ( TXMLDecodingSource ):
        private
        FAllocated : PChar
        FStream : TStream
        FCapacity : Integer
        FOwnStream : Boolean
        FEof : Boolean
        public
        constructor Create ( AStream : TStream ; AOwnStream : Boolean )
        destructor Destroy; override;
        procedure FetchData; override;

    TXMLFileInputSource = class ( TXMLDecodingSource ):
        private
        FFile : ^ Text
        FString : string
        FTmp : string
        public
        constructor Create ( var AFile : Text )
        procedure FetchData; override;

    PForwardRef = ^ TForwardRef
    TForwardRef = record:
        Value : DOMString
        Loc : TLocation

    TCPType = ( ctName , ctChoice , ctSeq )
    TCPQuant = ( cqOnce , cqZeroOrOnce , cqZeroOrMore , cqOnceOrMore )

    TContentParticle = class ( TObject ):
        private
        FParent : TContentParticle
        FChildren : TFPList
        FIndex : Integer
        function GetChildCount : Integer
        function GetChild ( Index : Integer ) : TContentParticle
        public
        CPType : TCPType
        CPQuant : TCPQuant
        Def : TDOMElementDef
        destructor Destroy; override;
        function Add : TContentParticle
        function IsRequired : Boolean
        function FindFirst ( aDef : TDOMElementDef ) : TContentParticle
        function FindNext ( aDef : TDOMElementDef ; ChildIdx : Integer ) : TContentParticle
        function MoreRequired ( ChildIdx : Integer ) : Boolean
        property ChildCount : Integer read GetChildCount
        property Children [ Index : Integer ] : TContentParticle read GetChild

    TElementValidator = object:
        FElement : TDOMElement
        FElementDef : TDOMElementDef
        FCurCP : TContentParticle
        FFailed : Boolean
        function IsElementAllowed ( Def : TDOMElementDef ) : Boolean
        function Incomplete : Boolean

    TXMLReadState = ( rsProlog , rsDTD , rsRoot , rsEpilog )

    TElementContentType = ( ctUndeclared , ctAny , ctEmpty , ctMixed , ctChildren )

    TCheckNameFlags = set of ( cnOptional , cnToken )

    TPrefixedAttr = record:
        Attr : TDOMAttr
        PrefixLen : Integer
        // to avoid recalculation

    TLiteralType = ( ltPlain , ltAttr , ltTokAttr , ltPubid , ltEntity )

    { TXMLReader }

    TXMLReader = class:
        private
        FFlags : TXMLReaderFlags
        FSource : TXMLCharSource
        FCtrl : TDOMParser
        FXML11 : Boolean
        FState : TXMLReadState
        FRecognizePE : Boolean
        FHavePERefs : Boolean
        FInsideDecl : Boolean
        FDocNotValid : Boolean
        FValue : TDOMCharBuf
        FEntityValue : TDOMCharBuf
        FName : TDOMCharBuf
        FTokenStart : TLocation
        FStandalone : Boolean
        // property of Doc ?
        FNamePages : PByteArray
        FDocType : TDOMDocumentTypeEx
        // a shortcut
        FPEMap : TDOMNamedNodeMap
        FIDRefs : TFPList
        FNotationRefs : TFPList
        FCurrContentType : TElementContentType
        FSaViolation : Boolean
        FDTDStartPos : DOMPChar
        FIntSubset : TDOMCharBuf
        FAttrTag : Cardinal
        FOwnsDoctype : Boolean
        FDTDProcessed : Boolean

        FNSHelper : TNSSupport
        FWorkAtts : array of TPrefixedAttr
        FNsAttHash : TDblHashArray
        FStdPrefix_xml : PHashItem
        FStdPrefix_xmlns : PHashItem

        FColonPos : Integer
        FValidate : Boolean
        // parsing options, copy of FCtrl.Options
        FPreserveWhitespace : Boolean
        FExpandEntities : Boolean
        FIgnoreComments : Boolean
        FCDSectionsAsText : Boolean
        FResolveExternals : Boolean
        FNamespaces : Boolean
        FDisallowDoctype : Boolean
        FCanonical : Boolean
        FMaxChars : Cardinal

        procedure SetFlags ( AValue : TXMLReaderFlags )
        procedure SkipQuote ( out Delim : DOMChar ; required : Boolean = True )
        procedure Initialize ( ASource : TXMLCharSource )
        function ContextPush ( AEntity : TDOMEntityEx ) : Boolean
        function ContextPop ( Forced : Boolean = False ) : Boolean
        procedure XML11_BuildTables
        procedure ParseQuantity ( CP : TContentParticle )
        procedure StoreLocation ( out Loc : TLocation )
        function ValidateAttrSyntax ( AttrDef : TDOMAttrDef ; const aValue : DOMString ) : Boolean
        procedure ValidateAttrValue ( Attr : TDOMAttr ; const aValue : DOMString )
        procedure AddForwardRef ( aList : TFPList ; Buf : DOMPChar ; Length : Integer )
        procedure ClearRefs ( aList : TFPList )
        procedure ValidateIdRefs
        procedure StandaloneError ( LineOffs : Integer = 0 )
        procedure CallErrorHandler ( E : EXMLReadError )
        function FindOrCreateElDef : TDOMElementDef
        function SkipUntilSeq ( const Delim : TSysCharSet ; c1 : DOMChar ; c2 : DOMChar = #0 ; AllowSpecialChars : boolean = false ) : Boolean
        procedure CheckMaxChars
        protected
        FCursor : TDOMNode_WithChildren
        FNesting : Integer
        FValidator : array of TElementValidator

        procedure DoError ( Severity : TErrorSeverity ; const descr : string ; LineOffs : Integer = 0 )
        procedure DoErrorPos ( Severity : TErrorSeverity ; const descr : string ; const ErrPos : TLocation )
        procedure FatalError ( const descr : String ; LineOffs : Integer = 0 ); overload;
        procedure FatalError ( const descr : string ; const args : array of const ; LineOffs : Integer = 0 ); overload;
        procedure FatalError ( Expected : DOMChar ); overload;
        function SkipWhitespace ( PercentAloneIsOk : Boolean = False ) : Boolean
        function SkipS ( required : Boolean = False ) : Boolean
        procedure ExpectWhitespace
        procedure ExpectString ( const s : String )
        procedure ExpectChar ( wc : DOMChar )
        function CheckForChar ( c : DOMChar ) : Boolean

        procedure RaiseNameNotFound
        function CheckName ( aFlags : TCheckNameFlags = [ ] ) : Boolean
        procedure CheckNCName
        function ExpectName : DOMString
        // [5]
        function ParseLiteral ( var ToFill : TDOMCharBuf ; aType : TLiteralType ; Required : Boolean ; Normalized : PBoolean = nil ) : Boolean
        procedure ExpectAttValue
        // [10]
        procedure ParseComment
        // [15]
        procedure ParsePI
        // [16]
        procedure ParseXmlOrTextDecl ( TextDecl : Boolean )
        procedure ExpectEq
        procedure ParseDoctypeDecl
        // [28]
        procedure ParseMarkupDecl
        // [29]
        procedure ParseElement
        // [39]
        procedure ParseEndTag
        // [42]
        procedure DoEndElement ( ErrOffset : Integer )
        procedure ParseAttribute ( Elem : TDOMElement ; ElDef : TDOMElementDef )
        procedure ParseContent
        // [43]
        function ResolvePredefined : Boolean
        function EntityCheck ( NoExternals : Boolean = False ) : TDOMEntityEx
        procedure AppendReference ( AEntity : TDOMEntityEx )
        function PrefetchEntity ( AEntity : TDOMEntityEx ) : Boolean
        procedure StartPE
        function ParseRef ( var ToFill : TDOMCharBuf ) : Boolean
        // [67]
        // [75]
        function ParseExternalID ( out SysID , PubID : DOMString ; SysIdOptional : Boolean ) : Boolean

        procedure BadPENesting ( S : TErrorSeverity = esError )
        procedure ParseEntityDecl
        procedure ParseAttlistDecl
        procedure ExpectChoiceOrSeq ( CP : TContentParticle )
        procedure ParseElementDecl
        procedure ParseNotationDecl
        function ResolveEntity ( const SystemID , {%H-} PublicID , BaseURI : DOMString ; out Source : TXMLCharSource ) : Boolean
        procedure ProcessDefaultAttributes ( Element : TDOMElement ; Map : TDOMNamedNodeMap )
        procedure ProcessNamespaceAtts ( Element : TDOMElement )
        procedure AddBinding ( Attr : TDOMAttr ; PrefixPtr : DOMPChar ; PrefixLen : Integer )

        procedure PushVC ( aElement : TDOMElement ; aElDef : TDOMElementDef )
        procedure PopVC
        procedure UpdateConstraints
        procedure ValidateDTD
        procedure ValidateRoot
        procedure ValidationError ( const Msg : string ; const args : array of const ; LineOffs : Integer = - 1 )
        procedure DoAttrText ( ch : DOMPChar ; Count : Integer )
        procedure DTDReloadHook
        procedure ConvertSource ( SrcIn : TXMLInputSource ; out SrcOut : TXMLCharSource )
        // Some SAX-alike stuff (at a very early stage)
        procedure DoText ( ch : DOMPChar ; Count : Integer ; Whitespace : Boolean = False )
        procedure DoComment ( ch : DOMPChar ; Count : Integer )
        procedure DoCDSect ( ch : DOMPChar ; Count : Integer )
        procedure DoNotationDecl ( const aName , aPubID , aSysID : DOMString )
        public
        doc : TDOMDocument
        constructor Create; overload;
        constructor Create ( AParser : TDOMParser ); overload;
        destructor Destroy; override;
        procedure ProcessXML ( ASource : TXMLCharSource )
        // [1]
        procedure ProcessFragment ( ASource : TXMLCharSource ; AOwner : TDOMNode )
        procedure ProcessDTD ( ASource : TXMLCharSource )
        // ([29])

        property Flags : TXMLReaderFlags read FFlags write SetFlags

    // Attribute/Element declarations

    TDOMElementDef = class ( TDOMElement ):
        public
        FExternallyDeclared : Boolean
        ContentType : TElementContentType
        IDAttr : TDOMAttrDef
        NotationAttr : TDOMAttrDef
        RootCP : TContentParticle
        destructor Destroy; override;

const
    NullLocation : TLocation = ( Line : 0 ; LinePos : 0 )

    { Decoders }

var
    Decoders : array of TGetDecoderProc

procedure RegisterDecoder ( Proc : TGetDecoderProc ):
    var
        L : Integer
    L := Length ( Decoders )
    SetLength ( Decoders , L + 1 )
    Decoders [ L ] := Proc

function FindDecoder ( const AEncoding : string ; out Decoder : TDecoder ) : Boolean:
    var
        I : Integer
    Result := False
    for I := 0 to High ( Decoders ) do:
        if Decoders [ I ] ( AEncoding , Decoder ) then:
            Result := True
            Exit

{$IFDEF UseUTF8}
function WriteUTF8 ( u : cardinal ; var OutBuf : DOMPChar ; var OutCnt : Cardinal ) : boolean; inline:
    case u of:
        0 .. $7f:
            if OutCnt < 1 then:
                exit ( false )
            dec ( OutCnt )
            OutBuf [ 0 ] := char ( byte ( u ) )
            inc ( OutBuf )
        $80 .. $7ff:
            if OutCnt < 2 then:
                exit ( false )
            dec ( OutCnt , 2 )
            OutBuf [ 0 ] := char ( byte ( $c0 or ( u shr 6 ) ) )
            OutBuf [ 1 ] := char ( byte ( $80 or ( u and $3f ) ) )
            inc ( OutBuf , 2 )
        $800 .. $ffff:
            if OutCnt < 3 then:
                exit ( false )
            dec ( OutCnt , 3 )
            OutBuf [ 0 ] := char ( byte ( $e0 or ( u shr 12 ) ) )
            OutBuf [ 1 ] := char ( byte ( ( u shr 6 ) and $3f ) or $80 )
            OutBuf [ 2 ] := char ( byte ( u and $3f ) or $80 )
            inc ( OutBuf , 3 )
        $10000 .. $10ffff:
            if OutCnt < 4 then:
                exit ( false )
            dec ( OutCnt , 4 )
            OutBuf [ 0 ] := char ( byte ( $f0 or ( u shr 18 ) ) )
            OutBuf [ 1 ] := char ( byte ( ( u shr 12 ) and $3f ) or $80 )
            OutBuf [ 2 ] := char ( byte ( ( u shr 6 ) and $3f ) or $80 )
            OutBuf [ 3 ] := char ( byte ( u and $3f ) or $80 )
            inc ( OutBuf , 3 )
        else:
            exit ( false )
    Result := true
{$ENDIF}

function Decode_UCS2 ( {%H-} Context : Pointer ; InBuf : PChar ; var InCnt : Cardinal ; OutBuf : DOMPChar ; var OutCnt : Cardinal ) : Integer; stdcall:
    {$IFDEF UseUTF8}
    var
        u : cardinal
        OldOutCnt : cardinal
    begin:
        Result := 0
        OldOutCnt := OutCnt
        while InCnt > 1 do:
            u := PWord ( InBuf ) ^
            inc ( InBuf , 2 )
            if not WriteUTF8 ( u , OutBuf , OutCnt ) then:
                break
            dec ( InCnt , 2 )
        Result := OldOutCnt - OutCnt
    {$ENDIF UseUTF8}
    {$IFDEF UseWideString}
    var
        cnt : Cardinal
    begin:
        cnt := OutCnt
        // num of DOMchars
        if cnt > InCnt div sizeof ( DOMChar ) then:
            cnt := InCnt div sizeof ( DOMChar )
        Move ( InBuf ^ , OutBuf ^ , cnt * sizeof ( DOMChar ) )
        Dec ( InCnt , cnt * sizeof ( DOMChar ) )
        Dec ( OutCnt , cnt )
        Result := cnt
    {$ENDIF UseWideString}

function Decode_UCS2_Swapped ( {%H-} Context : Pointer ; InBuf : PChar ; var InCnt : Cardinal ; OutBuf : DOMPChar ; var OutCnt : Cardinal ) : Integer; stdcall:
    {$IFDEF UseUTF8}
    var
        u : cardinal
        OldOutCnt : cardinal
    begin:
        Result := 0
        OldOutCnt := OutCnt
        while InCnt > 1 do:
            u := ( ord ( InBuf ^ ) shl 8 ) or ord ( InBuf [ 1 ] )
            inc ( InBuf , 2 )
            if not WriteUTF8 ( u , OutBuf , OutCnt ) then:
                break
            dec ( InCnt , 2 )
        Result := OldOutCnt - OutCnt
    {$ENDIF UseUTF8}
    {$IFDEF UseWideString}
    var
        I : Integer
        cnt : Cardinal
        InPtr : PChar
    begin:
        cnt := OutCnt
        // num of DOMchars
        if cnt > InCnt div sizeof ( DOMChar ) then:
            cnt := InCnt div sizeof ( DOMChar )
        InPtr := InBuf
        for I := 0 to cnt - 1 do:
            OutBuf [ I ] := DOMChar ( ( ord ( InPtr ^ ) shl 8 ) or ord ( InPtr [ 1 ] ) )
            Inc ( InPtr , 2 )
        Dec ( InCnt , cnt * sizeof ( DOMChar ) )
        Dec ( OutCnt , cnt )
        Result := cnt
    {$ENDIF UseWideString}

function Decode_88591 ( {%H-} Context : Pointer ; InBuf : PChar ; var InCnt : Cardinal ; OutBuf : DOMPChar ; var OutCnt : Cardinal ) : Integer; stdcall:
    {$IFDEF UseUTF8}
    // convert ISO-8859-1 to UTF-8
    var
        u : cardinal
        OldOutCnt : cardinal
    begin:
        Result := 0
        OldOutCnt := OutCnt
        while InCnt > 0 do:
            u := ord ( InBuf ^ )
            inc ( InBuf )
            if u < 128 then:
                if OutCnt < 1 then:
                    break
                dec ( OutCnt )
                OutBuf [ 0 ] := char ( byte ( u ) )
                inc ( OutBuf )
            else if u < 192 then:
                if OutCnt < 2 then:
                    break
                dec ( OutCnt , 2 )
                OutBuf [ 0 ] := #194
                OutBuf [ 1 ] := char ( byte ( u ) )
                inc ( OutBuf , 2 )
            else:
                if OutCnt < 2 then:
                    break
                dec ( OutCnt , 2 )
                OutBuf [ 0 ] := #195
                OutBuf [ 1 ] := char ( byte ( u - 64 ) )
                inc ( OutBuf , 2 )
            dec ( InCnt )
        Result := OldOutCnt - OutCnt
    {$ENDIF UseUTF8}
    {$IFDEF UseWideString}
    var
        I : Integer
        cnt : Cardinal
    begin:
        cnt := OutCnt
        // num of DOMchars
        if cnt > InCnt then:
            cnt := InCnt
        for I := 0 to cnt - 1 do:
            // ToDo: check for >#127
            OutBuf [ I ] := DOMChar ( ord ( InBuf [ I ] ) )
        Dec ( InCnt , cnt )
        Dec ( OutCnt , cnt )
        Result := cnt
    {$ENDIF}

function Decode_UTF8 ( {%H-} Context : Pointer ; InBuf : PChar ; var InCnt : Cardinal ; OutBuf : DOMPChar ; var OutCnt : Cardinal ) : Integer; stdcall:
    {$IFDEF UseUTF8}
    var
        cnt : Cardinal
    begin:
        cnt := OutCnt
        // num of DOMchars
        if cnt > InCnt then:
            cnt := InCnt
        if cnt > 0 then:
            System . Move ( InBuf ^ , OutBuf ^ , cnt )
            Dec ( InCnt , cnt )
            Dec ( OutCnt , cnt )
        Result := cnt
    {$ENDIF UseUTF8}
    {$IFDEF UseWideString}
    const
        MaxCode : array [ 1 .. 4 ] of Cardinal = ( $7F , $7FF , $FFFF , $1FFFFF )
    var
        i , j , bc : Cardinal
        Value : Cardinal
    begin:
        result := 0
        i := OutCnt
        while ( i > 0 ) and ( InCnt > 0 ) do:
            bc := 1
            Value := ord ( InBuf ^ )
            if Value < $80 then:
                OutBuf ^ := DOMChar ( Value )
            else:
                if Value < $C2 then:
                    Result := - 1
                    Break
                Inc ( bc )
                if Value > $DF then:
                    Inc ( bc )
                    if Value > $EF then:
                        Inc ( bc )
                        if Value > $F7 then:
                            // never encountered in the tests.
                            Result := - 1
                            Break
                if InCnt < bc then:
                    Break
                j := 1
                while j < bc do:
                    if InBuf [ j ] in [ #$80 .. #$BF ] then:
                        Value := ( Value shl 6 ) or ( Cardinal ( InBuf [ j ] ) and $3F )
                    else:
                        Result := - 1
                        Break
                    Inc ( j )
                Value := Value and MaxCode [ bc ]
                // RFC2279 check
                if Value <= MaxCode [ bc - 1 ] then:
                    Result := - 1
                    Break
                case Value of:
                    0 .. $D7FF , $E000 .. $FFFF:
                        OutBuf ^ := DOMChar ( Value )
                    $10000 .. $10FFFF:
                        if i < 2 then:
                            Break
                        OutBuf ^ := DOMChar ( $D7C0 + ( Value shr 10 ) )
                        OutBuf [ 1 ] := DOMChar ( $DC00 xor ( Value and $3FF ) )
                        Inc ( OutBuf )
                        // once here
                        Dec ( i )
                    else:
                        Result := - 1
                        Break
            Inc ( OutBuf )
            Inc ( InBuf , bc )
            Dec ( InCnt , bc )
            Dec ( i )
        if Result >= 0 then:
            Result := OutCnt - i
        OutCnt := i
    {$ENDIF UseWideString}

function Is_8859_1 ( const AEncoding : string ) : Boolean:
    // This one is not in character-sets.txt, but was used in FPC documentation,
    // and still being used in fcl-registry package
    Result := SameText ( AEncoding , 'ISO-8859-1' ) or SameText ( AEncoding , 'ISO_8859-1' ) or SameText ( AEncoding , 'latin1' ) or SameText ( AEncoding , 'iso-ir-100' ) or SameText ( AEncoding , 'l1' ) or SameText ( AEncoding , 'IBM819' ) or SameText ( AEncoding , 'CP819' ) or SameText ( AEncoding , 'csISOLatin1' ) or SameText ( AEncoding , 'ISO8859-1' )

function Is_UTF8 ( const AEncoding : String ) : Boolean:
    Result := SameText ( AEncoding , 'UTF-8' ) or SameText ( AEncoding , 'UTF8' )

procedure BufAllocate ( var ABuffer : TDOMCharBuf ; ALength : Integer ):
    ABuffer . MaxLength := ALength
    ABuffer . Length := 0
    ABuffer . Buffer := AllocMem ( ABuffer . MaxLength * SizeOf ( DOMChar ) )

procedure BufAppend ( var ABuffer : TDOMCharBuf ; wc : DOMChar ):
    if ABuffer . Length >= ABuffer . MaxLength then:
        ReallocMem ( ABuffer . Buffer , ABuffer . MaxLength * 2 * SizeOf ( DOMChar ) )
        FillChar ( ABuffer . Buffer [ ABuffer . MaxLength ] , ABuffer . MaxLength * SizeOf ( DOMChar ) , 0 )
        ABuffer . MaxLength := ABuffer . MaxLength * 2
    ABuffer . Buffer [ ABuffer . Length ] := wc
    Inc ( ABuffer . Length )

procedure BufAppendChunk ( var ABuf : TDOMCharBuf ; pstart , pend : DOMPChar ):
    var
        Len : Integer
    Len := PEnd - PStart
    if Len <= 0 then:
        Exit
    if Len >= ABuf . MaxLength - ABuf . Length then:
        ABuf . MaxLength := ( Len + ABuf . Length ) * 2
        // note: memory clean isn't necessary here.
        // To avoid garbage, control Length field.
        ReallocMem ( ABuf . Buffer , ABuf . MaxLength * sizeof ( DOMChar ) )
    Move ( pstart ^ , ABuf . Buffer [ ABuf . Length ] , Len * sizeof ( DOMChar ) )
    Inc ( ABuf . Length , Len )

function BufEquals ( const ABuf : TDOMCharBuf ; const Arg : DOMString ) : Boolean:
    Result := ( ABuf . Length = Length ( Arg ) ) and CompareMem ( ABuf . Buffer , Pointer ( Arg ) , ABuf . Length * sizeof ( DOMChar ) )

{ TDOMParseOptions }

function TDOMParseOptions . GetCanonical : Boolean:
    { (not normalizeCharacters) and }
    { namespaceDeclarations and }
    Result := FCanonical and FExpandEntities and FCDSectionsAsText and FNamespaces and FPreserveWhitespace

procedure TDOMParseOptions . SetCanonical ( aValue : Boolean ):
    FCanonical := aValue
    if aValue then:
        FExpandEntities := True
        FCDSectionsAsText := True
        FNamespaces := True
        FPreserveWhitespace := True
        { normalizeCharacters := False; }
        { namespaceDeclarations := True; }
        { wellFormed := True; }

{ TXMLInputSource }

constructor TXMLInputSource . Create ( AStream : TStream ):
    inherited Create
    FStream := AStream

constructor TXMLInputSource . Create ( const AStringData : string ):
    inherited Create
    FStringData := AStringData

{ TDOMParser }

constructor TDOMParser . Create:
    FOptions := TDOMParseOptions . Create

destructor TDOMParser . Destroy:
    FOptions . Free
    inherited Destroy

procedure TDOMParser . Parse ( Src : TXMLInputSource ; out ADoc : TXMLDocument ):
    var
        InputSrc : TXMLCharSource
    with TXMLReader . Create ( Self ) do:
        try:
            ConvertSource ( Src , InputSrc )
            // handles 'no-input-specified' case
            ProcessXML ( InputSrc )
        finally:
            ADoc := TXMLDocument ( doc )
            Free

procedure TDOMParser . ParseUri ( const URI : DOMString ; out ADoc : TXMLDocument ):
    var
        Src : TXMLCharSource
    ADoc := nil
    with TXMLReader . Create ( Self ) do:
        try:
            if ResolveEntity ( URI , '' , '' , Src ) then:
                ProcessXML ( Src )
            else:
                DoErrorPos ( esFatal , 'The specified URI could not be resolved' , NullLocation )
        finally:
            ADoc := TXMLDocument ( doc )
            Free

function TDOMParser . ParseWithContext ( Src : TXMLInputSource ; Context : TDOMNode ; Action : TXMLContextAction ) : TDOMNode:
    var
        InputSrc : TXMLCharSource
        Frag : TDOMDocumentFragment
        node : TDOMNode
    if Action in [ xaInsertBefore , xaInsertAfter , xaReplace ] then:
        node := Context . ParentNode
    else:
        node := Context
    // TODO: replacing document isn't yet supported
    if ( Action = xaReplaceChildren ) and ( node . NodeType = DOCUMENT_NODE ) then:
        raise EDOMNotSupported . Create ( 'DOMParser.ParseWithContext' )

    if not ( node . NodeType in [ ELEMENT_NODE , DOCUMENT_FRAGMENT_NODE ] ) then:
        raise EDOMHierarchyRequest . Create ( 'DOMParser.ParseWithContext' )

    with TXMLReader . Create ( Self ) do:
        try:
            ConvertSource ( Src , InputSrc )
            // handles 'no-input-specified' case
            Frag := Context . OwnerDocument . CreateDocumentFragment
            try:
                ProcessFragment ( InputSrc , Frag )
                Result := Frag . FirstChild
                case Action of:
                    xaAppendAsChildren:
                        Context . AppendChild ( Frag )

                    xaReplaceChildren:
                        Context . TextContent := ''
                        // removes children
                        Context . ReplaceChild ( Frag , Context . FirstChild )
                    xaInsertBefore:
                        node . InsertBefore ( Frag , Context )
                    xaInsertAfter:
                        node . InsertBefore ( Frag , Context . NextSibling )
                    xaReplace:
                        node . ReplaceChild ( Frag , Context )
            finally:
                Frag . Free
        finally:
            Free

{ TXMLCharSource }

constructor TXMLCharSource . Create ( const AData : DOMString ):
    inherited Create
    FLineNo := 1
    FBuf := DOMPChar ( AData )
    FBufEnd := FBuf + Length ( AData )
    LFPos := FBuf - 1
    FCharCount := Length ( AData )

procedure TXMLCharSource . Initialize:

function TXMLCharSource . SetEncoding ( const AEncoding : string ) : Boolean:
    Result := True
    // always succeed

function TXMLCharSource . GetSystemID : DOMString:
    if FSystemID <> '' then:
        Result := FSystemID
    else if Assigned ( FParent ) then:
        Result := FParent . SystemID
    else:
        Result := ''

function TXMLCharSource . Reload : Boolean:
    Result := False

procedure TXMLCharSource . NewLine:
    Inc ( FLineNo )
    LFPos := FBuf

function TXMLCharSource . SkipUntil ( var ToFill : TDOMCharBuf ; const Delim : TSysCharSet ; wsflag : PBoolean ; AllowSpecialChars : boolean ) : DOMChar:
    var
        old : DOMPChar
        nonws : Boolean
    old := FBuf
    nonws := False
    repeat:
        if FBuf ^ = #10 then:
            NewLine
        if ( FBuf ^ < #255 ) and ( Char ( ord ( FBuf ^ ) ) in Delim ) then:
            Break
        if ( FBuf ^ > #32 ) or not ( Char ( ord ( FBuf ^ ) ) in [ #32 , #9 , #10 , #13 ] ) then:
            nonws := True
        Inc ( FBuf )
    until False
    Result := FBuf ^
    BufAppendChunk ( ToFill , old , FBuf )
    if Assigned ( wsflag ) then:
        wsflag ^ := wsflag ^ or nonws

function TXMLCharSource . Matches ( const arg : DOMString ) : Boolean:
    Result := False
    if ( FBufEnd >= FBuf + Length ( arg ) ) or Reload then:
        Result := CompareMem ( Pointer ( arg ) , FBuf , Length ( arg ) * sizeof ( DOMChar ) )
    if Result then:
        Inc ( FBuf , Length ( arg ) )
        if FBuf >= FBufEnd then:
            Reload

{ TXMLDecodingSource }

procedure TXMLDecodingSource . AfterConstruction:
    inherited AfterConstruction
    FBufStart := AllocMem ( 4096 )
    FBuf := FBufStart
    FBufEnd := FBuf
    LFPos := FBuf - 1

destructor TXMLDecodingSource . Destroy:
    FreeMem ( FBufStart )
    if Assigned ( FDecoder . Cleanup ) then:
        FDecoder . Cleanup ( FDecoder . Context )
    inherited Destroy

procedure TXMLDecodingSource . FetchData:

procedure TXMLDecodingSource . DecodingError ( const Msg : string ):
    // count line endings to obtain correct error location
    while FBuf < FBufEnd do:
        // ToDo #$2028
        if ( FBuf ^ = #10 ) or ( FBuf ^ = #13 ) or ( FXML11Rules and ( ( FBuf ^ = #$85 ) or ( FBuf ^ = #$2028 ) ) ) then:
            if ( FBuf ^ = #13 ) and ( FBuf < FBufEnd - 1 ) and ( ( FBuf [ 1 ] = #10 ) or ( FXML11Rules and ( FBuf [ 1 ] = #$85 ) ) ) then:
                Inc ( FBuf )
            LFPos := FBuf
            Inc ( FLineNo )
        Inc ( FBuf )
    FReader . FatalError ( Msg )

function TXMLDecodingSource . Reload : Boolean:
    var
        Remainder : PtrInt
        r , inLeft : Cardinal
        rslt : Integer
    if DTDSubsetType = dsInternal then:
        FReader . DTDReloadHook
    Remainder := FBufEnd - FBuf
    if Remainder > 0 then:
        Move ( FBuf ^ , FBufStart ^ , Remainder * sizeof ( DOMChar ) )
    Dec ( LFPos , FBuf - FBufStart )
    FBuf := FBufStart
    FBufEnd := FBufStart + Remainder

    repeat:
        inLeft := FCharBufEnd - FCharBuf
        if inLeft < 4 then:
            // may contain an incomplete char
            FetchData
            inLeft := FCharBufEnd - FCharBuf
            if inLeft <= 0 then:
                Break
        r := FBufStart + FBufSize - FBufEnd
        if r = 0 then:
            Break
        rslt := FDecoder . Decode ( FDecoder . Context , FCharBuf , inLeft , FBufEnd , r )
        { Sanity checks: r and inLeft must not increase. }
        if inLeft + FCharBuf <= FCharBufEnd then:
            FCharBuf := FCharBufEnd - inLeft
        else:
            DecodingError ( 'Decoder error: input byte count out of bounds' )
        if r + FBufEnd <= FBufStart + FBufSize then:
            FBufEnd := FBufStart + FBufSize - r
        else:
            DecodingError ( 'Decoder error: output char count out of bounds' )

        if rslt = 0 then:
            Break
        else if rslt < 0 then:
            DecodingError ( 'Invalid character in input stream' )
        else:
            Inc ( FCharCount , Cardinal ( rslt ) )
            FReader . CheckMaxChars
    until False

    FBufEnd ^ := #0
    Result := FBuf < FBufEnd

const
    XmlSign : array [ 0 .. 4 ] of DOMChar = ( '<' , '?' , 'x' , 'm' , 'l' )

procedure TXMLDecodingSource . Initialize:
    inherited
    FLineNo := 1
    FXml11Rules := FReader . FXML11

    FDecoder . Decode := @ Decode_UTF8

    {$IFDEF UseWideString}
    FFixedUCS2 := ''
    if FCharBufEnd - FCharBuf > 1 then:
        if ( FCharBuf [ 0 ] = #$FE ) and ( FCharBuf [ 1 ] = #$FF ) then:
            FFixedUCS2 := 'UTF-16BE'
            FDecoder . Decode := {$IFNDEF ENDIAN_BIG} @ Decode_UCS2_Swapped {$ELSE} @ Decode_UCS2 {$ENDIF}
        else if ( FCharBuf [ 0 ] = #$FF ) and ( FCharBuf [ 1 ] = #$FE ) then:
            FFixedUCS2 := 'UTF-16LE'
            FDecoder . Decode := {$IFDEF ENDIAN_BIG} @ Decode_UCS2_Swapped {$ELSE} @ Decode_UCS2 {$ENDIF}
    {$ENDIF}
    FBufSize := 8
    //  possible BOM and '<?xml'
    Reload
    {$IFDEF UseWideString}
    if FBuf ^ = #$FEFF then:
        FHasBOM := True
        Inc ( FBuf )
    {$ELSE}
    if ( FBuf [ 0 ] = #$EF ) and ( FBuf [ 1 ] = #$BB ) and ( FBuf [ 2 ] = #$BF ) then:
        FHasBOM := true
        inc ( FBuf , 3 )
    {$ENDIF}
    LFPos := FBuf - 1
    if CompareMem ( FBuf , @ XmlSign [ 0 ] , sizeof ( XmlSign ) ) then:
        FBufSize := 3
        // don't decode past XML declaration
        Inc ( FBuf , Length ( XmlSign ) )
        FReader . ParseXmlOrTextDecl ( FParent <> nil )
    FBufSize := 2047

function TXMLDecodingSource . SetEncoding ( const AEncoding : string ) : Boolean:
    var
        NewDecoder : TDecoder
    Result := True
    {$IFDEF UseWideString}
    if ( FFixedUCS2 = '' ) and Is_UTF8 ( AEncoding ) then:
        Exit
    if FFixedUCS2 <> '' then:
        Result := SameText ( AEncoding , FFixedUCS2 ) or SameText ( AEncoding , 'UTF-16' ) or SameText ( AEncoding , 'unicode' )
        Exit
    // TODO: must fail when a byte-based stream is labeled as word-based.
    // see rmt-e2e-61, it now fails but for a completely different reason.
    {$ELSE}
    if IS_UTF8 ( AEncoding ) then:
        Exit
    {$ENDIF}
    FillChar ( NewDecoder {%H-} , sizeof ( TDecoder ) , 0 )
    if Is_8859_1 ( AEncoding ) then:
        FDecoder . Decode := @ Decode_88591
    else if FindDecoder ( AEncoding , NewDecoder ) then:
        FDecoder := NewDecoder
    else:
        Result := False

procedure TXMLDecodingSource . NewLine:
    case FBuf ^ of:
        #10:
            Inc ( FLineNo )
            LFPos := FBuf
        #13:
            Inc ( FLineNo )
            LFPos := FBuf
            // Reload trashes the buffer, it should be consumed beforehand
            if ( FBufEnd >= FBuf + 2 ) or Reload then:
                if ( FBuf [ 1 ] = #10 ) or ( FXML11Rules and ( FBuf [ 1 ] = #$85 ) ) then:
                    Inc ( FBuf )
                    Inc ( LFPos )
                FBuf ^ := #10
        #$85:
            if FXML11Rules then:
                FBuf ^ := #10
                Inc ( FLineNo )
                LFPos := FBuf

{ TXMLStreamInputSource }

const
    Slack = 16

constructor TXMLStreamInputSource . Create ( AStream : TStream ; AOwnStream : Boolean ):
    FStream := AStream
    FCapacity := 4096
    GetMem ( FAllocated , FCapacity + Slack )
    FCharBuf := FAllocated + ( Slack - 4 )
    FCharBufEnd := FCharBuf
    FOwnStream := AOwnStream
    FetchData

destructor TXMLStreamInputSource . Destroy:
    FreeMem ( FAllocated )
    if FOwnStream then:
        FStream . Free
    inherited Destroy

procedure TXMLStreamInputSource . FetchData:
    var
        Remainder , BytesRead : Integer
        OldBuf : PChar
    Assert ( FCharBufEnd - FCharBuf < Slack - 4 )
    if FEof then:
        Exit
    OldBuf := FCharBuf
    Remainder := FCharBufEnd - FCharBuf
    if Remainder < 0 then:
        Remainder := 0
    FCharBuf := FAllocated + Slack - 4 - Remainder
    if Remainder > 0 then:
        Move ( OldBuf ^ , FCharBuf ^ , Remainder )
    BytesRead := FStream . Read ( FAllocated [ Slack - 4 ] , FCapacity )
    if BytesRead < FCapacity then:
        FEof := True
    FCharBufEnd := FAllocated + ( Slack - 4 ) + BytesRead
    { Null-termination has been removed:
    1) Built-in decoders don't need it because they respect the buffer length.
    2) It was causing unaligned access errors on ARM CPUs.
  }
    //DOMPChar(FCharBufEnd)^ := #0;

{ TXMLFileInputSource }

constructor TXMLFileInputSource . Create ( var AFile : Text ):
    FFile := @ AFile
    SystemID := FilenameToURI ( TTextRec ( AFile ) . Name )
    FetchData

procedure TXMLFileInputSource . FetchData:
    var
        Remainder : Integer
    if not Eof ( FFile ^ ) then:
        Remainder := FCharBufEnd - FCharBuf
        if Remainder > 0 then:
            SetString ( FTmp , FCharBuf , Remainder )
        ReadLn ( FFile ^ , FString )
        FString := FString + #10
        // bad solution...
        if Remainder > 0 then:
            Insert ( FTmp , FString , 1 )
        FCharBuf := PChar ( FString )
        FCharBufEnd := FCharBuf + Length ( FString )

{ helper that closes handle upon destruction }
type
    THandleOwnerStream = class ( THandleStream ):
        public
        destructor Destroy; override;

destructor THandleOwnerStream . Destroy:
    FileClose ( Handle )
    inherited Destroy

{ TXMLReader }

procedure TXMLReader . ConvertSource ( SrcIn : TXMLInputSource ; out SrcOut : TXMLCharSource ):
    SrcOut := nil
    if Assigned ( SrcIn ) then:
        if Assigned ( SrcIn . FStream ) then:
            SrcOut := TXMLStreamInputSource . Create ( SrcIn . FStream , False )
        else if SrcIn . FStringData <> '' then:
            SrcOut := TXMLStreamInputSource . Create ( TStringStream . Create ( SrcIn . FStringData ) , True )
        else if ( SrcIn . SystemID <> '' ) then:
            ResolveEntity ( SrcIn . SystemID , SrcIn . PublicID , SrcIn . BaseURI , SrcOut )
    if ( SrcOut = nil ) and ( FSource = nil ) then:
        DoErrorPos ( esFatal , 'No input source specified' , NullLocation )

procedure TXMLReader . StoreLocation ( out Loc : TLocation ):
    Loc . Line := FSource . FLineNo
    Loc . LinePos := FSource . FBuf - FSource . LFPos

function TXMLReader . ResolveEntity ( const SystemID , PublicID , BaseURI : DOMString ; out Source : TXMLCharSource ) : Boolean:
    var
        AbsSysID : DOMString
        Filename : string
        Stream : TStream
        fd : THandle
    Source := nil
    Result := False
    if not ResolveRelativeURI ( BaseURI , SystemID , AbsSysID ) then:
        Exit
    { TODO: alternative resolvers
    These may be 'internal' resolvers or a handler set by application.
    Internal resolvers should probably produce a TStream
    ( so that internal classes need not be exported ).
    External resolver will produce TXMLInputSource that should be converted.
    External resolver must NOT be called for root entity.
    External resolver can return nil, in which case we do the default }
    if URIToFilename ( AbsSysID , Filename ) then:
        fd := FileOpen ( Filename , fmOpenRead + fmShareDenyWrite )
        if fd <> THandle ( - 1 ) then:
            Stream := THandleOwnerStream . Create ( fd )
            Source := TXMLStreamInputSource . Create ( Stream , True )
            Source . SystemID := AbsSysID
            // <- Revisit: Really need absolute sysID?
    Result := Assigned ( Source )

procedure TXMLReader . Initialize ( ASource : TXMLCharSource ):
    ASource . FParent := FSource
    FSource := ASource
    FSource . FReader := Self
    FSource . FStartNesting := FNesting
    FSource . Initialize

procedure TXMLReader . FatalError ( Expected : DOMChar ):
    // FIX: don't output what is found - anything may be found, including exploits...
    FatalError ( 'Expected "%1s"' , [ string ( Expected ) ] )

procedure TXMLReader . FatalError ( const descr : String ; LineOffs : Integer ):
    DoError ( esFatal , descr , LineOffs )

procedure TXMLReader . FatalError ( const descr : string ; const args : array of const ; LineOffs : Integer ):
    DoError ( esFatal , Format ( descr , args ) , LineOffs )

procedure TXMLReader . ValidationError ( const Msg : string ; const args : array of const ; LineOffs : Integer ):
    FDocNotValid := True
    if FValidate then:
        DoError ( esError , Format ( Msg , Args ) , LineOffs )

procedure TXMLReader . DoError ( Severity : TErrorSeverity ; const descr : string ; LineOffs : Integer ):
    var
        Loc : TLocation
    StoreLocation ( Loc )
    if LineOffs >= 0 then:
        Dec ( Loc . LinePos , LineOffs )
        DoErrorPos ( Severity , descr , Loc )
    else:
        DoErrorPos ( Severity , descr , FTokenStart )

procedure TXMLReader . DoErrorPos ( Severity : TErrorSeverity ; const descr : string ; const ErrPos : TLocation ):
    var
        E : EXMLReadError
        sysid : DOMString
    if Assigned ( FSource ) then:
        sysid := FSource . FSystemID
        if ( sysid = '' ) and Assigned ( FSource . FEntity ) then:
            sysid := TDOMEntityEx ( FSource . FEntity ) . FURI
        E := EXMLReadError . CreateFmt ( 'In ''%s'' (line %d pos %d): %s' , [ sysid , ErrPos . Line , ErrPos . LinePos , descr ] )
    else:
        E := EXMLReadError . Create ( descr )
    E . FSeverity := Severity
    E . FErrorMessage := descr
    E . FLine := ErrPos . Line
    E . FLinePos := ErrPos . LinePos
    CallErrorHandler ( E )
    // No 'finally'! If user handler raises exception, control should not get here
    // and the exception will be freed in CallErrorHandler (below)
    E . Free

procedure TXMLReader . CheckMaxChars:
    var
        src : TXMLCharSource
        total : Cardinal
    if FMaxChars = 0 then:
        Exit
    src := FSource
    total := 0
    repeat:
        Inc ( total , src . FCharCount )
        if total > FMaxChars then:
            FatalError ( 'Exceeded character count limit' )
        src := src . FParent
    until src = nil

procedure TXMLReader . CallErrorHandler ( E : EXMLReadError ):
    try:
        if Assigned ( FCtrl ) and Assigned ( FCtrl . FOnError ) then:
            FCtrl . FOnError ( E )
        if E . Severity = esFatal then:
            raise E
    except:
        if ExceptObject <> E then:
            E . Free
        raise

function TXMLReader . SkipWhitespace ( PercentAloneIsOk : Boolean ) : Boolean:
    Result := False
    repeat:
        Result := SkipS or Result
        if FSource . FBuf ^ = #0 then:
            Result := True
            // report whitespace upon exiting the PE
            if not ContextPop then:
                Break
        else if FSource . FBuf ^ = '%' then:
            if not FRecognizePE then:
                Break
            // This is the only case where look-ahead is needed
            if FSource . FBuf > FSource . FBufEnd - 2 then:
                FSource . Reload

            if ( not PercentAloneIsOk ) or ( Byte ( FSource . FBuf [ 1 ] ) in NamingBitmap [ FNamePages ^ [ $100 + hi ( Word ( FSource . FBuf [ 1 ] ) ) ] ] ) or ( FXML11 and ( FSource . FBuf [ 1 ] >= #$D800 ) and ( FSource . FBuf [ 1 ] <= #$DB7F ) ) then:
                Inc ( FSource . FBuf )
                // skip '%'
                CheckName
                ExpectChar ( ';' )
                StartPE
                Result := True
                // report whitespace upon entering the PE
            else:
                Break
        else:
            Break
    until False

procedure TXMLReader . ExpectWhitespace:
    if not SkipWhitespace then:
        FatalError ( 'Expected whitespace' )

function TXMLReader . SkipS ( required : Boolean ) : Boolean:
    var
        p : DOMPChar
    Result := False
    repeat:
        p := FSource . FBuf
        repeat:
            // ToDo #$2028
            if ( p ^ = #10 ) or ( p ^ = #13 ) or ( FXML11 and ( ( p ^ = #$85 ) or ( p ^ = #$2028 ) ) ) then:
                FSource . FBuf := p
                FSource . NewLine
                p := FSource . FBuf
            else if ( p ^ <> #32 ) and ( p ^ <> #9 ) then:
                Break
            Inc ( p )
            Result := True
        until False
        FSource . FBuf := p
    until ( p ^ <> #0 ) or ( not FSource . Reload )
    if ( not Result ) and Required then:
        FatalError ( 'Expected whitespace' )

procedure TXMLReader . ExpectString ( const s : String ):
    var
        I : Integer
    for I := 1 to Length ( s ) do:
        if FSource . FBuf ^ <> DOMChar ( ord ( s [ i ] ) ) then:
            FatalError ( 'Expected "%s"' , [ s ] , i - 1 )
        FSource . NextChar

function TXMLReader . CheckForChar ( c : DOMChar ) : Boolean:
    Result := ( FSource . FBuf ^ = c )
    if Result then:
        Inc ( FSource . FBuf )
        if FSource . FBuf >= FSource . FBufEnd then:
            FSource . Reload

procedure TXMLReader . SkipQuote ( out Delim : DOMChar ; required : Boolean ):
    Delim := #0
    if ( FSource . FBuf ^ = '''' ) or ( FSource . FBuf ^ = '"' ) then:
        Delim := FSource . FBuf ^
        FSource . NextChar
        // skip quote
        StoreLocation ( FTokenStart )
    else if required then:
        FatalError ( 'Expected single or double quote' )

procedure TXMLReader . SetFlags ( AValue : TXMLReaderFlags ):
    if FFlags = AValue then:
        Exit
    FFlags := AValue
    FPreserveWhitespace := xrfPreserveWhiteSpace in Flags

const
    PrefixDefault : array [ 0 .. 4 ] of DOMChar = ( 'x' , 'm' , 'l' , 'n' , 's' )

constructor TXMLReader . Create:
    inherited Create
    BufAllocate ( FName , 128 )
    BufAllocate ( FValue , 512 )
    FIDRefs := TFPList . Create
    FNotationRefs := TFPList . Create

    FNSHelper := TNSSupport . Create

    FNsAttHash := TDblHashArray . Create
    SetLength ( FWorkAtts , 16 )
    FStdPrefix_xml := FNSHelper . GetPrefix ( PChar ( @ PrefixDefault ) , 3 )
    FStdPrefix_xmlns := FNSHelper . GetPrefix ( PChar ( @ PrefixDefault ) , 5 )
    // Set char rules to XML 1.0
    FNamePages := PByteArray ( @ NamePages )
    SetLength ( FValidator , 16 )

constructor TXMLReader . Create ( AParser : TDOMParser ):
    Create
    FCtrl := AParser
    FValidate := FCtrl . Options . Validate
    FPreserveWhitespace := FCtrl . Options . PreserveWhitespace
    FExpandEntities := FCtrl . Options . ExpandEntities
    FCDSectionsAsText := FCtrl . Options . CDSectionsAsText
    FIgnoreComments := FCtrl . Options . IgnoreComments
    FResolveExternals := FCtrl . Options . ResolveExternals
    FNamespaces := FCtrl . Options . Namespaces
    FDisallowDoctype := FCtrl . Options . DisallowDoctype
    FCanonical := FCtrl . Options . CanonicalForm
    FMaxChars := FCtrl . Options . MaxChars

destructor TXMLReader . Destroy:
    if Assigned ( FEntityValue . Buffer ) then:
        FreeMem ( FEntityValue . Buffer )
    FreeMem ( FName . Buffer )
    FreeMem ( FValue . Buffer )
    if Assigned ( FSource ) then:
        while ContextPop ( True ) do:
    // clean input stack
    FSource . Free
    FPEMap . Free
    ClearRefs ( FNotationRefs )
    ClearRefs ( FIDRefs )
    FNsAttHash . Free
    FNSHelper . Free
    if FOwnsDoctype then:
        FDocType . Free

    FNotationRefs . Free
    FIDRefs . Free
    inherited Destroy

procedure TXMLReader . XML11_BuildTables:
    FNamePages := Xml11NamePages
    FXML11 := True
    FSource . FXml11Rules := True

procedure TXMLReader . ProcessXML ( ASource : TXMLCharSource ):
    doc := TXMLDocument . Create
    doc . documentURI := ASource . SystemID
    // TODO: to be changed to URI or BaseURI
    FCursor := doc
    FState := rsProlog
    FNesting := 0
    Initialize ( ASource )
    ParseContent

    if FState < rsRoot then:
        FatalError ( 'Root element is missing' )

    if FValidate and Assigned ( FDocType ) then:
        ValidateIdRefs

procedure TXMLReader . ProcessFragment ( ASource : TXMLCharSource ; AOwner : TDOMNode ):
    doc := AOwner . OwnerDocument
    FCursor := AOwner as TDOMNode_WithChildren
    FState := rsRoot
    Initialize ( ASource )
    FXML11 := doc . InheritsFrom ( TXMLDocument ) and ( TXMLDocument ( doc ) . XMLVersion = '1.1' )
    ParseContent

function TXMLReader . CheckName ( aFlags : TCheckNameFlags ) : Boolean:
    var
        p : DOMPChar
        NameStartFlag : Boolean
    p := FSource . FBuf
    FName . Length := 0
    FColonPos := - 1
    NameStartFlag := not ( cnToken in aFlags )
    //writeln('TXMLReader.CheckName ',PtrUInt(FSource.FBuf),' ',ord(p^));
    repeat:
        if NameStartFlag then:
            if {$IFDEF UseWideString} ( Byte ( p ^ ) in NamingBitmap [ FNamePages ^ [ hi ( Word ( p ^ ) ) ] ] ) {$ELSE} IsNameStartChar [ p ^ ] {$ENDIF} or ( ( p ^ = ':' ) and ( not FNamespaces ) ) then:
                Inc ( p )
            {$IFDEF UseWideString}
            else if FXML11 and ( ( p ^ >= #$D800 ) and ( p ^ <= #$DB7F ) and ( p [ 1 ] >= #$DC00 ) and ( p [ 1 ] <= #$DFFF ) ) then:
                Inc ( p , 2 )
            {$ENDIF}
            else:
                // here we come either when first char of name is bad (it may be a colon),
                // or when a colon is not followed by a valid NameStartChar
                Result := False
                Break
            NameStartFlag := False

        {$IFDEF UseWideString}
        if FXML11 then:
            repeat:
                if Byte ( p ^ ) in NamingBitmap [ FNamePages ^ [ $100 + hi ( Word ( p ^ ) ) ] ] then:
                    Inc ( p )
                else if ( ( p ^ >= #$D800 ) and ( p ^ <= #$DB7F ) and ( p [ 1 ] >= #$DC00 ) and ( p [ 1 ] <= #$DFFF ) ) then:
                    Inc ( p , 2 )
                else:
                    Break
            until False
        else:
            while Byte ( p ^ ) in NamingBitmap [ FNamePages ^ [ $100 + hi ( Word ( p ^ ) ) ] ] do:
                Inc ( p )
        {$ELSE}
        while IsNameChar [ p ^ ] do:
            inc ( p )
        {$ENDIF}

        if p ^ = ':' then:
            if ( cnToken in aFlags ) or not FNamespaces then:
                // colon has no specific meaning
                Inc ( p )
                if p ^ <> #0 then:
                    Continue
            else if FColonPos = - 1 then:
                // this is the first colon, remember it
                FColonPos := p - FSource . FBuf + FName . Length
                NameStartFlag := True
                Inc ( p )
                if p ^ <> #0 then:
                    Continue

        BufAppendChunk ( FName , FSource . FBuf , p )
        Result := ( FName . Length > 0 )

        FSource . FBuf := p
        if ( p ^ <> #0 ) or not FSource . Reload then:
            Break

        p := FSource . FBuf
    until False
    //writeln('TXMLReader.CheckName END ',PtrUInt(FSource.FBuf),' Result=',Result);
    if not ( Result or ( cnOptional in aFlags ) ) then:
        RaiseNameNotFound

procedure TXMLReader . CheckNCName:
    if FNamespaces and ( FColonPos <> - 1 ) then:
        FatalError ( 'Names of entities, notations and processing instructions may not contain colons' , FName . Length )

procedure TXMLReader . RaiseNameNotFound:
    if FColonPos <> - 1 then:
        FatalError ( 'Bad QName syntax, local part is missing' )
    else:
        // Coming at no cost, this allows more user-friendly error messages
        with FSource do:
            if ( FBuf ^ = #32 ) or ( FBuf ^ = #10 ) or ( FBuf ^ = #9 ) or ( FBuf ^ = #13 ) then:
                FatalError ( 'Whitespace is not allowed here' )
            else:
                FatalError ( 'Name starts with invalid character ' + IntToStr ( ord ( fbuf ^ ) ) )

function TXMLReader . ExpectName : DOMString:
    CheckName
    SetString ( Result , FName . Buffer , FName . Length )

function TXMLReader . ResolvePredefined : Boolean:
    var
        wc : DOMChar
    Result := False
    with FName do:
        if ( Length = 2 ) and ( Buffer [ 1 ] = 't' ) then:
            if Buffer [ 0 ] = 'l' then:
                wc := '<'
            else if Buffer [ 0 ] = 'g' then:
                wc := '>'
            else:
                Exit
        else if Buffer [ 0 ] = 'a' then:
            if ( Length = 3 ) and ( Buffer [ 1 ] = 'm' ) and ( Buffer [ 2 ] = 'p' ) then:
                wc := '&'
            else if ( Length = 4 ) and ( Buffer [ 1 ] = 'p' ) and ( Buffer [ 2 ] = 'o' ) and ( Buffer [ 3 ] = 's' ) then:
                wc := ''''
            else:
                Exit
        else if ( Length = 4 ) and ( Buffer [ 0 ] = 'q' ) and ( Buffer [ 1 ] = 'u' ) and ( Buffer [ 2 ] = 'o' ) and ( Buffer [ 3 ] = 't' ) then:
            wc := '"'
        else:
            Exit
    // with
    BufAppend ( FValue , wc )
    Result := True

function TXMLReader . ParseRef ( var ToFill : TDOMCharBuf ) : Boolean:
    // [67]
    var
        Value : Integer
    FSource . NextChar
    // skip '&'
    Result := CheckForChar ( '#' )
    if Result then:
        Value := 0
        if CheckForChar ( 'x' ) then:
            repeat:
                case FSource . FBuf ^ of:
                    '0' .. '9':
                        Value := Value * 16 + Ord ( FSource . FBuf ^ ) - Ord ( '0' )
                    'a' .. 'f':
                        Value := Value * 16 + Ord ( FSource . FBuf ^ ) - ( Ord ( 'a' ) - 10 )
                    'A' .. 'F':
                        Value := Value * 16 + Ord ( FSource . FBuf ^ ) - ( Ord ( 'A' ) - 10 )
                    else:
                        Break
                FSource . NextChar
            until Value > $10FFFF
        else:
            repeat:
                case FSource . FBuf ^ of:
                    '0' .. '9':
                        Value := Value * 10 + Ord ( FSource . FBuf ^ ) - Ord ( '0' )
                    else:
                        Break
                FSource . NextChar
            until Value > $10FFFF

        case Value of:
            $00:
                if ( xrfAllowSpecialCharsInAttributeValue in FFlags ) then:
                    BufAppend ( ToFill , DOMChar ( Value ) )
                else:
                    FatalError ( 'Invalid character reference' )
            $01 .. $08 , $0B .. $0C , $0E .. $1F:
                if FXML11 or ( xrfAllowSpecialCharsInAttributeValue in FFlags ) then:
                    BufAppend ( ToFill , DOMChar ( Value ) )
                else:
                    FatalError ( 'Invalid character reference' )
            $09 , $0A , $0D , $20 .. $7F:
                BufAppend ( ToFill , DOMChar ( Value ) )
            {$IFDEF UseUTF8}
            $80 .. $7ff:
                BufAppend ( ToFill , DOMChar ( byte ( $c0 or ( Value shr 6 ) ) ) )
                BufAppend ( ToFill , DOMChar ( byte ( $80 or ( Value and $3f ) ) ) )
            $800 .. $ffff:
                BufAppend ( ToFill , DOMChar ( byte ( $e0 or ( Value shr 12 ) ) ) )
                BufAppend ( ToFill , DOMChar ( byte ( ( Value shr 6 ) and $3f ) or $80 ) )
                BufAppend ( ToFill , DOMChar ( byte ( Value and $3f ) or $80 ) )
            $10000 .. $10ffff:
                BufAppend ( ToFill , DOMChar ( byte ( $f0 or ( Value shr 18 ) ) ) )
                BufAppend ( ToFill , DOMChar ( byte ( ( Value shr 12 ) and $3f ) or $80 ) )
                BufAppend ( ToFill , DOMChar ( byte ( ( Value shr 6 ) and $3f ) or $80 ) )
                BufAppend ( ToFill , DOMChar ( byte ( Value and $3f ) or $80 ) )
            {$ENDIF}
            {$IFDEF UseWideString}
            $D7FF , $E000 .. $FFFD:
                BufAppend ( ToFill , DOMChar ( Value ) )
            $10000 .. $10FFFF:
                BufAppend ( ToFill , DOMChar ( $D7C0 + ( Value shr 10 ) ) )
                BufAppend ( ToFill , DOMChar ( $DC00 xor ( Value and $3FF ) ) )
            {$ENDIF}
            else:
                FatalError ( 'Invalid character reference' )
    else:
        CheckName
    ExpectChar ( ';' )

const
    // false: default
    // true: xrfAllowSpecialCharsInAttributeValue
    AttrDelims : array [ boolean ] of TSysCharSet = ( [ #0 , '<' , '&' , '''' , '"' , #9 , #10 , #13 ] , [ #0 , '<' , '&' , '''' , '"' ] )
    GT_Delim : TSysCharSet = [ #0 , '>' ]

procedure TXMLReader . ExpectAttValue:
    var
        wc : DOMChar
        Delim : DOMChar
        ent : TDOMEntityEx
        start : TObject
        AllowSpecialChars : boolean
    SkipQuote ( Delim )
    FValue . Length := 0
    start := FSource . FEntity
    AllowSpecialChars := xrfAllowSpecialCharsInAttributeValue in Flags
    repeat:
        wc := FSource . SkipUntil ( FValue , AttrDelims [ AllowSpecialChars ] , nil , AllowSpecialChars )
        if ( wc = '<' ) and ( not ( xrfAllowLowerThanInAttributeValue in Flags ) ) then:
            FatalError ( 'Character ''<'' is not allowed in attribute value' )
        else if wc = '&' then:
            if ParseRef ( FValue ) or ResolvePredefined then:
                Continue

            ent := EntityCheck ( True )
            if ( ent = nil ) or ( not FExpandEntities ) then:
                if FValue . Length > 0 then:
                    DoAttrText ( FValue . Buffer , FValue . Length )
                    FValue . Length := 0
                AppendReference ( ent )
            else:
                ContextPush ( ent )
        else if wc <> #0 then:
            FSource . NextChar
            if ( wc = Delim ) and ( FSource . FEntity = start ) then:
                Break
            if ( not FPreserveWhitespace ) and ( ord ( wc ) in [ 9 , 10 , 13 ] ) then:
                wc := #32
            BufAppend ( FValue , wc )
        else if ( FSource . FEntity = start ) or not ContextPop then:
            // #0
            FatalError ( 'Literal has no closing quote' , - 1 )
    until False
    if FValue . Length > 0 then:
        DoAttrText ( FValue . Buffer , FValue . Length )
    FValue . Length := 0

const
    PrefixChar : array [ Boolean ] of string = ( '' , '%' )

function TXMLReader . ContextPush ( AEntity : TDOMEntityEx ) : Boolean:
    var
        Src : TXMLCharSource
    if AEntity . FOnStack then:
        FatalError ( 'Entity ''%s%s'' recursively references itself' , [ PrefixChar [ AEntity . FIsPE ] , AEntity . FName ] )

    if ( AEntity . SystemID <> '' ) and not AEntity . FPrefetched then:
        Result := ResolveEntity ( AEntity . SystemID , AEntity . PublicID , AEntity . FURI , Src )
        if not Result then:
            // TODO: a detailed message like SysErrorMessage(GetLastError) would be great here
            ValidationError ( 'Unable to resolve external entity ''%s''' , [ AEntity . FName ] )
            Exit
    else:
        Src := TXMLCharSource . Create ( AEntity . FReplacementText )
        Src . FLineNo := AEntity . FStartLocation . Line
        Src . LFPos := Src . FBuf - AEntity . FStartLocation . LinePos
        // needed in case of prefetched external PE
        if AEntity . SystemID <> '' then:
            Src . SystemID := AEntity . FURI

    AEntity . FOnStack := True
    Src . FEntity := AEntity

    Initialize ( Src )
    Result := True

function TXMLReader . ContextPop ( Forced : Boolean ) : Boolean:
    var
        Src : TXMLCharSource
        Error : Boolean
    Result := Assigned ( FSource . FParent ) and ( Forced or ( FSource . DTDSubsetType = dsNone ) )
    if Result then:
        Src := FSource . FParent
        Error := False
        if Assigned ( FSource . FEntity ) then:
            TDOMEntityEx ( FSource . FEntity ) . FOnStack := False
            TDOMEntityEx ( FSource . FEntity ) . FCharCount := FSource . FCharCount
            // [28a] PE that was started between MarkupDecls may not end inside MarkupDecl
            Error := TDOMEntityEx ( FSource . FEntity ) . FBetweenDecls and FInsideDecl
        FSource . Free
        FSource := Src
        // correct position of this error is after PE reference
        if Error then:
            BadPENesting ( esFatal )

function TXMLReader . EntityCheck ( NoExternals : Boolean ) : TDOMEntityEx:
    var
        RefName : DOMString
        cnt : Integer
        SaveCursor : TDOMNode_WithChildren
        SaveState : TXMLReadState
        SaveElDef : TDOMElementDef
        SaveValue : TDOMCharBuf
    Result := nil
    SetString ( RefName , FName . Buffer , FName . Length )
    cnt := FName . Length + 2

    if Assigned ( FDocType ) then:
        Result := FDocType . Entities . GetNamedItem ( RefName ) as TDOMEntityEx

    if Result = nil then:
        if FStandalone or ( FDocType = nil ) or not ( FHavePERefs or ( FDocType . SystemID <> '' ) ) then:
            FatalError ( 'Reference to undefined entity ''%s''' , [ RefName ] , cnt )
        else:
            ValidationError ( 'Undefined entity ''%s'' referenced' , [ RefName ] , cnt )
        Exit

    if FStandalone and Result . FExternallyDeclared then:
        FatalError ( 'Standalone constraint violation' , cnt )
    if Result . NotationName <> '' then:
        FatalError ( 'Reference to unparsed entity ''%s''' , [ RefName ] , cnt )

    if NoExternals and ( Result . SystemID <> '' ) then:
        FatalError ( 'External entity reference is not allowed in attribute value' , cnt )

    if not Result . FResolved then:
        // To build children of the entity itself, we must parse it "out of context"
        SaveCursor := FCursor
        SaveElDef := FValidator [ FNesting ] . FElementDef
        SaveState := FState
        SaveValue := FValue
        if ContextPush ( Result ) then:
            try:
                FCursor := Result
                // build child node tree for the entity
                Result . SetReadOnly ( False )
                FState := rsRoot
                FValidator [ FNesting ] . FElementDef := nil
                UpdateConstraints
                FSource . DTDSubsetType := dsExternal
                // avoids ContextPop at the end
                BufAllocate ( FValue , 256 )
                ParseContent
                Result . FResolved := True
            finally:
                FreeMem ( FValue . Buffer )
                FValue := SaveValue
                Result . SetReadOnly ( True )
                ContextPop ( True )
                FCursor := SaveCursor
                FState := SaveState
                FValidator [ FNesting ] . FElementDef := SaveElDef
                UpdateConstraints
    // at this point we know the charcount of the entity being included
    Inc ( FSource . FCharCount , Result . FCharCount - cnt )
    CheckMaxChars

procedure TXMLReader . StartPE:
    var
        PEName : DOMString
        PEnt : TDOMEntityEx
    SetString ( PEName , FName . Buffer , FName . Length )
    PEnt := nil
    if Assigned ( FPEMap ) then:
        PEnt := FPEMap . GetNamedItem ( PEName ) as TDOMEntityEx
    if PEnt = nil then:
        ValidationError ( 'Undefined parameter entity ''%s'' referenced' , [ PEName ] , FName . Length + 2 )
        // cease processing declarations, unless document is standalone.
        FDTDProcessed := FStandalone
        Exit

    { cache an external PE so it's only fetched once }
    if ( PEnt . SystemID <> '' ) and ( not PEnt . FPrefetched ) and ( not PrefetchEntity ( PEnt ) ) then:
        FDTDProcessed := FStandalone
        Exit
    Inc ( FSource . FCharCount , PEnt . FCharCount )
    CheckMaxChars

    PEnt . FBetweenDecls := not FInsideDecl
    ContextPush ( PEnt )
    FHavePERefs := True

function TXMLReader . PrefetchEntity ( AEntity : TDOMEntityEx ) : Boolean:
    Result := ContextPush ( AEntity )
    if Result then:
        try:
            FValue . Length := 0
            FSource . SkipUntil ( FValue , [ #0 ] )
            SetString ( AEntity . FReplacementText , FValue . Buffer , FValue . Length )
            AEntity . FCharCount := FValue . Length
            AEntity . FStartLocation . Line := 1
            AEntity . FStartLocation . LinePos := 1
            AEntity . FURI := FSource . SystemID
        // replace base URI with absolute one
        finally:
            ContextPop
            AEntity . FPrefetched := True
            FValue . Length := 0

procedure Normalize ( var Buf : TDOMCharBuf ; Modified : PBoolean ):
    var
        Dst , Src : Integer
    Dst := 0
    Src := 0
    // skip leading space if any
    while ( Src < Buf . Length ) and ( Buf . Buffer [ Src ] = ' ' ) do:
        Inc ( Src )

    while Src < Buf . Length do:
        if Buf . Buffer [ Src ] = ' ' then:
            // Dst cannot be 0 here, because leading space is already skipped
            if Buf . Buffer [ Dst - 1 ] <> ' ' then:
                Buf . Buffer [ Dst ] := ' '
                Inc ( Dst )
        else:
            Buf . Buffer [ Dst ] := Buf . Buffer [ Src ]
            Inc ( Dst )
        Inc ( Src )
    // trailing space (only one possible due to compression)
    if ( Dst > 0 ) and ( Buf . Buffer [ Dst - 1 ] = ' ' ) then:
        Dec ( Dst )

    if Assigned ( Modified ) then:
        Modified ^ := Dst <> Buf . Length
    Buf . Length := Dst

const
    // ltPlain
    // ltAttr
    // ltTokAttr
    // ltPubid
    // ltEntity
    LiteralDelims : array [ TLiteralType ] of TSysCharSet = ( [ #0 , '''' , '"' ] , [ #0 , '<' , '&' , '''' , '"' , #9 , #10 , #13 ] , [ #0 , '<' , '&' , '''' , '"' , #9 , #10 , #13 ] , [ #0 , '''' , '"' , #13 , #10 ] , [ #0 , '%' , '&' , '''' , '"' ] )

function TXMLReader . ParseLiteral ( var ToFill : TDOMCharBuf ; aType : TLiteralType ; Required : Boolean ; Normalized : PBoolean ) : Boolean:
    var
        start : TObject
        wc , Delim : DOMChar
        ent : TDOMEntityEx
    SkipQuote ( Delim , Required )
    Result := ( Delim <> #0 )
    if not Result then:
        Exit
    ToFill . Length := 0
    start := FSource . FEntity
    repeat:
        wc := FSource . SkipUntil ( ToFill , LiteralDelims [ aType ] )
        if wc = '%' then:
            { ltEntity only }
            FSource . NextChar
            CheckName
            ExpectChar ( ';' )
            if FSource . DTDSubsetType = dsInternal then:
                FatalError ( 'PE reference not allowed here in internal subset' , FName . Length + 2 )
            StartPE
        else if wc = '&' then:
            { ltAttr, ltTokAttr, ltEntity }
            if ParseRef ( ToFill ) then:
                // charRefs always expanded
                Continue
            if aType = ltEntity then:
                // bypass
                BufAppend ( ToFill , '&' )
                BufAppendChunk ( ToFill , FName . Buffer , FName . Buffer + FName . Length )
                BufAppend ( ToFill , ';' )
            else:
                // include
                if ResolvePredefined then:
                    Continue
                ent := EntityCheck ( True )
                if ent = nil then:
                    Continue
                ContextPush ( ent )
        else if wc = '<' then:
            FatalError ( 'Character ''<'' is not allowed in attribute value' )
        else if wc <> #0 then:
            FSource . NextChar
            if ( wc = #10 ) or ( wc = #13 ) or ( wc = #9 ) then:
                wc := #32
            // terminating delimiter must be in the same context as the starting one
            else if ( wc = Delim ) and ( start = FSource . FEntity ) then:
                Break
            BufAppend ( ToFill , wc )
        else if ( FSource . FEntity = start ) or not ContextPop then:
            // #0
            FatalError ( 'Literal has no closing quote' , - 1 )
    until False
    if aType in [ ltTokAttr , ltPubid ] then:
        Normalize ( ToFill , Normalized )

function TXMLReader . SkipUntilSeq ( const Delim : TSysCharSet ; c1 : DOMChar ; c2 : DOMChar ; AllowSpecialChars : boolean ) : Boolean:
    var
        wc : DOMChar
    Result := False
    FValue . Length := 0
    StoreLocation ( FTokenStart )
    repeat:
        wc := FSource . SkipUntil ( FValue , Delim , nil , AllowSpecialChars )
        if wc <> #0 then:
            FSource . NextChar
            if ( FValue . Length > ord ( c2 <> #0 ) ) then:
                if ( FValue . Buffer [ FValue . Length - 1 ] = c1 ) and ( ( c2 = #0 ) or ( ( c2 <> #0 ) and ( FValue . Buffer [ FValue . Length - 2 ] = c2 ) ) ) then:
                    Dec ( FValue . Length , ord ( c2 <> #0 ) + 1 )
                    Result := True
                    Exit
            BufAppend ( FValue , wc )
    until wc = #0

procedure TXMLReader . ParseComment:
    // [15]
    var
        AllowSpecialChars : Boolean
    ExpectString ( '--' )
    AllowSpecialChars := xrfAllowSpecialCharsInComments in FFlags
    if SkipUntilSeq ( [ #0 , '-' ] , '-' , #0 , AllowSpecialChars ) then:
        ExpectChar ( '>' )
        DoComment ( FValue . Buffer , FValue . Length )
    else:
        FatalError ( 'Unterminated comment' , - 1 )

procedure TXMLReader . ParsePI:
    // [16]
    var
        Name , Value : DOMString
        PINode : TDOMProcessingInstruction
    FSource . NextChar
    // skip '?'
    Name := ExpectName
    CheckNCName
    with FName do:
        if ( Length = 3 ) and ( ( Buffer [ 0 ] = 'X' ) or ( Buffer [ 0 ] = 'x' ) ) and ( ( Buffer [ 1 ] = 'M' ) or ( Buffer [ 1 ] = 'm' ) ) and ( ( Buffer [ 2 ] = 'L' ) or ( Buffer [ 2 ] = 'l' ) ) then:
            if Name <> 'xml' then:
                FatalError ( '''xml'' is a reserved word; it must be lowercase' , FName . Length )
            else:
                FatalError ( 'XML declaration is not allowed here' , FName . Length )

    if FSource . FBuf ^ <> '?' then:
        SkipS ( True )

    if SkipUntilSeq ( GT_Delim , '?' ) then:
        SetString ( Value , FValue . Buffer , FValue . Length )
        // SAX: ContentHandler.ProcessingInstruction(Name, Value);
        if FCurrContentType = ctEmpty then:
            ValidationError ( 'Processing instructions are not allowed within EMPTY elements' , [ ] )

        PINode := Doc . CreateProcessingInstruction ( Name , Value )
        if Assigned ( FCursor ) then:
            FCursor . AppendChild ( PINode )
        else:
            // to comply with certain tests, insert PI from DTD before DTD
            Doc . InsertBefore ( PINode , FDocType )
    else:
        FatalError ( 'Unterminated processing instruction' , - 1 )

const
    verStr : array [ Boolean ] of DOMString = ( '1.0' , '1.1' )

procedure TXMLReader . ParseXmlOrTextDecl ( TextDecl : Boolean ):
    var
        TmpStr : DOMString
        IsXML11 : Boolean
        Delim : DOMChar
        buf : array [ 0 .. 31 ] of DOMChar
        I : Integer
    SkipS ( True )
    // [24] VersionInfo: optional in TextDecl, required in XmlDecl
    if ( not TextDecl ) or ( FSource . FBuf ^ = 'v' ) then:
        ExpectString ( 'version' )
        ExpectEq
        SkipQuote ( Delim )
        I := 0
        while ( I < 3 ) and ( FSource . FBuf ^ <> Delim ) do:
            buf [ I ] := FSource . FBuf ^
            Inc ( I )
            FSource . NextChar
        if ( I <> 3 ) or ( buf [ 0 ] <> '1' ) or ( buf [ 1 ] <> '.' ) or ( ( buf [ 2 ] <> '0' ) and ( buf [ 2 ] <> '1' ) ) then:
            FatalError ( 'Illegal version number' , - 1 )

        ExpectChar ( Delim )
        IsXML11 := buf [ 2 ] = '1'

        if not TextDecl then:
            if doc . InheritsFrom ( TXMLDocument ) then:
                TXMLDocument ( doc ) . XMLVersion := verStr [ IsXML11 ]
            // buf[0..2] works with FPC only
        // parsing external entity
        else if IsXML11 and not FXML11 then:
            FatalError ( 'XML 1.0 document cannot invoke XML 1.1 entities' , - 1 )

        if TextDecl or ( FSource . FBuf ^ <> '?' ) then:
            SkipS ( True )

    // [80] EncodingDecl: required in TextDecl, optional in XmlDecl
    if TextDecl or ( FSource . FBuf ^ = 'e' ) then:
        ExpectString ( 'encoding' )
        ExpectEq
        SkipQuote ( Delim )
        I := 0
        while ( I < 30 ) and ( FSource . FBuf ^ <> Delim ) and ( FSource . FBuf ^ < #127 ) and ( ( Char ( ord ( FSource . FBuf ^ ) ) in [ 'A' .. 'Z' , 'a' .. 'z' ] ) or ( ( I > 0 ) and ( Char ( ord ( FSource . FBuf ^ ) ) in [ '0' .. '9' , '.' , '-' , '_' ] ) ) ) do:
            buf [ I ] := FSource . FBuf ^
            Inc ( I )
            FSource . NextChar
        if not CheckForChar ( Delim ) then:
            FatalError ( 'Illegal encoding name' , i )

        SetString ( TmpStr , buf , i )
        if not FSource . SetEncoding ( TmpStr ) then:
            // <-- Wide2Ansi conversion here
            FatalError ( 'Encoding ''%s'' is not supported' , [ TmpStr ] , i + 1 )
        // getting here means that specified encoding is supported
        // TODO: maybe assign the 'preferred' encoding name?
        if not TextDecl and doc . InheritsFrom ( TXMLDocument ) then:
            TXMLDocument ( doc ) . Encoding := TmpStr

        if FSource . FBuf ^ <> '?' then:
            SkipS ( not TextDecl )

    // [32] SDDecl: forbidden in TextDecl, optional in XmlDecl
    if ( not TextDecl ) and ( FSource . FBuf ^ = 's' ) then:
        ExpectString ( 'standalone' )
        ExpectEq
        SkipQuote ( Delim )
        if FSource . Matches ( 'yes' ) then:
            FStandalone := True
        else if not FSource . Matches ( 'no' ) then:
            FatalError ( 'Only "yes" or "no" are permitted as values of "standalone"' , - 1 )
        ExpectChar ( Delim )
        SkipS

    ExpectString ( '?>' )
    { Switch to 1.1 rules only after declaration is parsed completely. This is to
    ensure that NEL and LSEP within declaration are rejected (rmt-056, rmt-057) }
    if ( not TextDecl ) and IsXML11 then:
        XML11_BuildTables

procedure TXMLReader . DTDReloadHook:
    var
        p : DOMPChar
    { FSource converts CR, NEL and LSEP linebreaks to LF, and CR-NEL sequences to CR-LF.
  We must further remove the CR chars and have only LF's left. }
    p := FDTDStartPos
    while p < FSource . FBuf do:
        while ( p < FSource . FBuf ) and ( p ^ <> #13 ) do:
            Inc ( p )
        BufAppendChunk ( FIntSubset , FDTDStartPos , p )
        if p ^ = #13 then:
            Inc ( p )
        FDTDStartPos := p
    FDTDStartPos := TXMLDecodingSource ( FSource ) . FBufStart

procedure TXMLReader . ParseDoctypeDecl:
    // [28]
    var
        Src : TXMLCharSource
    if FState >= rsDTD then:
        FatalError ( 'Markup declaration is not allowed here' )
    if FDisallowDoctype then:
        FatalError ( 'Document type is prohibited by parser settings' )

    ExpectString ( 'DOCTYPE' )
    SkipS ( True )

    FDocType := TDOMDocumentTypeEx ( TDOMDocumentType . Create ( doc ) )
    FDTDProcessed := True
    // assume success
    FState := rsDTD
    try:
        FDocType . FName := ExpectName
        if SkipS ( false ) then:
            ParseExternalID ( FDocType . FSystemID , FDocType . FPublicID , False )
            SkipS
    finally:
        // DONE: append node after its name has been set; always append to avoid leak
        if FCanonical then:
            FOwnsDoctype := True
        else:
            Doc . AppendChild ( FDocType )
        FCursor := nil

    if CheckForChar ( '[' ) then:
        BufAllocate ( FIntSubset , 256 )
        FSource . DTDSubsetType := dsInternal
        try:
            FDTDStartPos := FSource . FBuf
            ParseMarkupDecl
            DTDReloadHook
            // fetch last chunk
            SetString ( FDocType . FInternalSubset , FIntSubset . Buffer , FIntSubset . Length )
        finally:
            FreeMem ( FIntSubset . Buffer )
            FSource . DTDSubsetType := dsNone
        ExpectChar ( ']' )
        SkipS
    ExpectChar ( '>' )

    if ( FDocType . SystemID <> '' ) then:
        if ResolveEntity ( FDocType . SystemID , FDocType . PublicID , FSource . SystemID , Src ) then:
            Initialize ( Src )
            try:
                Src . DTDSubsetType := dsExternal
                ParseMarkupDecl
            finally:
                ContextPop ( True )
        else:
            ValidationError ( 'Unable to resolve external DTD subset' , [ ] )
            FDTDProcessed := FStandalone
    FCursor := Doc
    ValidateDTD
    FDocType . SetReadOnly ( True )

procedure TXMLReader . ExpectEq:
    // [25]
    if FSource . FBuf ^ <> '=' then:
        SkipS
    if FSource . FBuf ^ <> '=' then:
        FatalError ( 'Expected "="' )
    FSource . NextChar
    SkipS

{ DTD stuff }

procedure TXMLReader . BadPENesting ( S : TErrorSeverity ):
    if ( S = esFatal ) or FValidate then:
        DoError ( S , 'Parameter entities must be properly nested' )

procedure TXMLReader . StandaloneError ( LineOffs : Integer ):
    ValidationError ( 'Standalone constriant violation' , [ ] , LineOffs )

procedure TXMLReader . ParseQuantity ( CP : TContentParticle ):
    case FSource . FBuf ^ of:
        '?':
            CP . CPQuant := cqZeroOrOnce
        '*':
            CP . CPQuant := cqZeroOrMore
        '+':
            CP . CPQuant := cqOnceOrMore
        else:
            Exit
    FSource . NextChar

function TXMLReader . FindOrCreateElDef : TDOMElementDef:
    var
        p : PHashItem
    CheckName
    p := doc . Names . FindOrAdd ( FName . Buffer , FName . Length )
    Result := TDOMElementDef ( p ^ . Data )
    if Result = nil then:
        Result := TDOMElementDef . Create ( doc )
        Result . FNSI . QName := p
        p ^ . Data := Result

procedure TXMLReader . ExpectChoiceOrSeq ( CP : TContentParticle ):
    // [49], [50]
    var
        Delim : DOMChar
        CurrentEntity : TObject
        CurrentCP : TContentParticle
    Delim := #0
    repeat:
        CurrentCP := CP . Add
        SkipWhitespace
        if CheckForChar ( '(' ) then:
            CurrentEntity := FSource . FEntity
            ExpectChoiceOrSeq ( CurrentCP )
            if CurrentEntity <> FSource . FEntity then:
                BadPENesting
            FSource . NextChar
        else:
            CurrentCP . Def := FindOrCreateElDef

        ParseQuantity ( CurrentCP )
        SkipWhitespace
        if FSource . FBuf ^ = ')' then:
            Break
        if Delim = #0 then:
            if ( FSource . FBuf ^ = '|' ) or ( FSource . FBuf ^ = ',' ) then:
                Delim := FSource . FBuf ^
            else:
                FatalError ( 'Expected pipe or comma delimiter' )
        else if FSource . FBuf ^ <> Delim then:
            FatalError ( Delim )
        FSource . NextChar
        // skip delimiter
    until False
    if Delim = '|' then:
        CP . CPType := ctChoice
    else:
        CP . CPType := ctSeq
    // '(foo)' is a sequence!

procedure TXMLReader . ParseElementDecl:
    // [45]
    var
        ElDef : TDOMElementDef
        CurrentEntity : TObject
        I : Integer
        CP : TContentParticle
        Typ : TElementContentType
        ExtDecl : Boolean
    CP := nil
    Typ := ctUndeclared
    // satisfy compiler
    ExpectWhitespace
    ElDef := FindOrCreateElDef
    if ElDef . ContentType <> ctUndeclared then:
        ValidationError ( 'Duplicate declaration of element ''%s''' , [ ElDef . TagName ] , FName . Length )

    ExtDecl := FSource . DTDSubsetType <> dsInternal

    ExpectWhitespace
    if FSource . Matches ( 'EMPTY' ) then:
        Typ := ctEmpty
    else if FSource . Matches ( 'ANY' ) then:
        Typ := ctAny
    else if CheckForChar ( '(' ) then:
        CP := TContentParticle . Create
        try:
            CurrentEntity := FSource . FEntity
            SkipWhitespace
            if FSource . Matches ( '#PCDATA' ) then:
                // Mixed section [51]
                SkipWhitespace
                Typ := ctMixed
                while FSource . FBuf ^ <> ')' do:
                    ExpectChar ( '|' )
                    SkipWhitespace

                    with CP . Add do:
                        Def := FindOrCreateElDef
                        for I := CP . ChildCount - 2 downto 0 do:
                            if Def = CP . Children [ I ] . Def then:
                                ValidationError ( 'Duplicate token in mixed section' , [ ] , FName . Length )
                    SkipWhitespace
                if CurrentEntity <> FSource . FEntity then:
                    BadPENesting
                FSource . NextChar
                if ( not CheckForChar ( '*' ) ) and ( CP . ChildCount > 0 ) then:
                    FatalError ( DOMChar ( '*' ) )
            else:
                // Children section [47]
                Typ := ctChildren
                ExpectChoiceOrSeq ( CP )
                if CurrentEntity <> FSource . FEntity then:
                    BadPENesting
                FSource . NextChar
                ParseQuantity ( CP )
        except:
            CP . Free
            raise
    else:
        FatalError ( 'Invalid content specification' )
    // SAX: DeclHandler.ElementDecl(name, model);
    if FDTDProcessed and ( ElDef . ContentType = ctUndeclared ) then:
        ElDef . FExternallyDeclared := ExtDecl
        ElDef . ContentType := Typ
        ElDef . RootCP := CP
    else:
        CP . Free

procedure TXMLReader . ParseNotationDecl:
    // [82]
    var
        Name , SysID , PubID : DOMString
    ExpectWhitespace
    Name := ExpectName
    CheckNCName
    ExpectWhitespace
    if not ParseExternalID ( SysID , PubID , True ) then:
        FatalError ( 'Expected external or public ID' )
    if FDTDProcessed then:
        DoNotationDecl ( Name , PubID , SysID )

const
    AttrDataTypeNames : array [ TAttrDataType ] of DOMString = ( 'CDATA' , 'ID' , 'IDREF' , 'IDREFS' , 'ENTITY' , 'ENTITIES' , 'NMTOKEN' , 'NMTOKENS' , 'NOTATION' )

procedure TXMLReader . ParseAttlistDecl:
    // [52]
    var
        ElDef : TDOMElementDef
        AttDef : TDOMAttrDef
        dt : TAttrDataType
        Found , DiscardIt : Boolean
        Offsets : array [ Boolean ] of Integer
    ExpectWhitespace
    ElDef := FindOrCreateElDef
    SkipWhitespace
    while FSource . FBuf ^ <> '>' do:
        CheckName
        ExpectWhitespace
        AttDef := doc . CreateAttributeDef ( FName . Buffer , FName . Length )
        try:
            AttDef . ExternallyDeclared := FSource . DTDSubsetType <> dsInternal
            // In case of duplicate declaration of the same attribute, we must discard it,
            // not modifying ElDef, and suppressing certain validation errors.
            DiscardIt := ( not FDTDProcessed ) or Assigned ( ElDef . GetAttributeNode ( AttDef . Name ) )
            if not DiscardIt then:
                ElDef . SetAttributeNode ( AttDef )

            if CheckForChar ( '(' ) then:
                // [59]
                AttDef . DataType := dtNmToken
                repeat:
                    SkipWhitespace
                    CheckName ( [ cnToken ] )
                    if not AttDef . AddEnumToken ( FName . Buffer , FName . Length ) then:
                        ValidationError ( 'Duplicate token in enumerated attribute declaration' , [ ] , FName . Length )
                    SkipWhitespace
                until not CheckForChar ( '|' )
                ExpectChar ( ')' )
                ExpectWhitespace
            else:
                StoreLocation ( FTokenStart )
                // search topside-up so that e.g. NMTOKENS is matched before NMTOKEN
                for dt := dtNotation downto dtCData do:
                    Found := FSource . Matches ( AttrDataTypeNames [ dt ] )
                    if Found then:
                        Break
                if Found and SkipWhitespace then:
                    AttDef . DataType := dt
                    if ( dt = dtId ) and not DiscardIt then:
                        if Assigned ( ElDef . IDAttr ) then:
                            ValidationError ( 'Only one attribute of type ID is allowed per element' , [ ] )
                        else:
                            ElDef . IDAttr := AttDef
                    else if dt = dtNotation then:
                        // no test cases for these ?!
                        if not DiscardIt then:
                            if Assigned ( ElDef . NotationAttr ) then:
                                ValidationError ( 'Only one attribute of type NOTATION is allowed per element' , [ ] )
                            else:
                                ElDef . NotationAttr := AttDef
                            if ElDef . ContentType = ctEmpty then:
                                ValidationError ( 'NOTATION attributes are not allowed on EMPTY elements' , [ ] )
                        ExpectChar ( '(' )
                        repeat:
                            SkipWhitespace
                            StoreLocation ( FTokenStart )
                            CheckName
                            CheckNCName
                            if not AttDef . AddEnumToken ( FName . Buffer , FName . Length ) then:
                                ValidationError ( 'Duplicate token in NOTATION attribute declaration' , [ ] , FName . Length )

                            if not DiscardIt then:
                                AddForwardRef ( FNotationRefs , FName . Buffer , FName . Length )
                            SkipWhitespace
                        until not CheckForChar ( '|' )
                        ExpectChar ( ')' )
                        ExpectWhitespace
                else:
                    // don't report 'expected whitespace' if token does not match completely
                    Offsets [ False ] := 0
                    Offsets [ True ] := Length ( AttrDataTypeNames [ dt ] )
                    if Found and ( FSource . FBuf ^ < 'A' ) then:
                        ExpectWhitespace
                    else:
                        FatalError ( 'Illegal attribute type for ''%s''' , [ AttDef . Name ] , Offsets [ Found ] )
            StoreLocation ( FTokenStart )
            if FSource . Matches ( '#REQUIRED' ) then:
                AttDef . Default := adRequired
            else if FSource . Matches ( '#IMPLIED' ) then:
                AttDef . Default := adImplied
            else if FSource . Matches ( '#FIXED' ) then:
                AttDef . Default := adFixed
                ExpectWhitespace
            else:
                AttDef . Default := adDefault

            if AttDef . Default in [ adDefault , adFixed ] then:
                if AttDef . DataType = dtId then:
                    ValidationError ( 'An attribute of type ID cannot have a default value' , [ ] )

                FCursor := AttDef
                // See comments to valid-sa-094: PE expansion should be disabled in AttDef.
                // ExpectAttValue() does not recognize PEs anyway, so setting FRecognizePEs isn't needed
                // Saving/restoring FCursor is also redundant because it is always nil here.
                ExpectAttValue
                FCursor := nil
                if not ValidateAttrSyntax ( AttDef , AttDef . NodeValue ) then:
                    ValidationError ( 'Default value for attribute ''%s'' has wrong syntax' , [ AttDef . Name ] )
            // SAX: DeclHandler.AttributeDecl(...)
            if DiscardIt then:
                AttDef . Free
        except:
            AttDef . Free
            raise
        SkipWhitespace

procedure TXMLReader . ParseEntityDecl:
    // [70]
    var
        IsPE : Boolean
        Entity : TDOMEntityEx
        Map : TDOMNamedNodeMap
    if not SkipWhitespace ( True ) then:
        FatalError ( 'Expected whitespace' )
    IsPE := False
    Map := FDocType . Entities
    if CheckForChar ( '%' ) then:
        // [72]
        ExpectWhitespace
        IsPE := True
        if FPEMap = nil then:
            FPEMap := TDOMNamedNodeMap . Create ( FDocType , ENTITY_NODE )
        Map := FPEMap

    Entity := TDOMEntityEx . Create ( Doc )
    Entity . SetReadOnly ( True )
    try:
        Entity . FExternallyDeclared := FSource . DTDSubsetType <> dsInternal
        Entity . FIsPE := IsPE
        Entity . FName := ExpectName
        CheckNCName
        ExpectWhitespace

        // remember where the entity is declared
        Entity . FURI := FSource . SystemID

        if FEntityValue . Buffer = nil then:
            BufAllocate ( FEntityValue , 256 )

        if ParseLiteral ( FEntityValue , ltEntity , False ) then:
            SetString ( Entity . FReplacementText , FEntityValue . Buffer , FEntityValue . Length )
            Entity . FCharCount := FEntityValue . Length
            Entity . FStartLocation := FTokenStart
        else:
            if not ParseExternalID ( Entity . FSystemID , Entity . FPublicID , False ) then:
                FatalError ( 'Expected entity value or external ID' )

            if not IsPE then:
                // [76]
                if FSource . FBuf ^ <> '>' then:
                    ExpectWhitespace
                if FSource . Matches ( 'NDATA' ) then:
                    ExpectWhitespace
                    StoreLocation ( FTokenStart )
                    Entity . FNotationName := ExpectName
                    AddForwardRef ( FNotationRefs , FName . Buffer , FName . Length )
                    // SAX: DTDHandler.UnparsedEntityDecl(...);
    except:
        Entity . Free
        raise

    // Repeated declarations of same entity are legal but must be ignored
    if FDTDProcessed and ( Map . GetNamedItem ( Entity . FName ) = nil ) then:
        Map . SetNamedItem ( Entity )
    else:
        Entity . Free

procedure TXMLReader . ParseMarkupDecl:
    // [29]
    var
        IncludeLevel : Integer
        IgnoreLevel : Integer
        CurrentEntity : TObject
        IncludeLoc : TLocation
        IgnoreLoc : TLocation
        wc : DOMChar
        CondType : ( ctUnknown , ctInclude , ctIgnore )
    IncludeLevel := 0
    IgnoreLevel := 0
    repeat:
        FRecognizePE := True
        // PERef between declarations should always be recognized
        SkipWhitespace
        FRecognizePE := False

        if ( FSource . FBuf ^ = ']' ) and ( IncludeLevel > 0 ) then:
            ExpectString ( ']]>' )
            Dec ( IncludeLevel )
            Continue

        if not CheckForChar ( '<' ) then:
            Break

        CurrentEntity := FSource . FEntity

        if FSource . FBuf ^ = '?' then:
            ParsePI
        else:
            ExpectChar ( '!' )
            if FSource . FBuf ^ = '-' then:
                ParseComment
            else if CheckForChar ( '[' ) then:
                if FSource . DTDSubsetType = dsInternal then:
                    FatalError ( 'Conditional sections are not allowed in internal subset' , 1 )

                FRecognizePE := True
                SkipWhitespace

                CondType := ctUnknown
                // satisfy compiler
                if FSource . Matches ( 'INCLUDE' ) then:
                    CondType := ctInclude
                else if FSource . Matches ( 'IGNORE' ) then:
                    CondType := ctIgnore
                else:
                    FatalError ( 'Expected "INCLUDE" or "IGNORE"' )

                SkipWhitespace
                if CurrentEntity <> FSource . FEntity then:
                    BadPENesting
                ExpectChar ( '[' )
                if CondType = ctInclude then:
                    if IncludeLevel = 0 then:
                        StoreLocation ( IncludeLoc )
                    Inc ( IncludeLevel )
                else if CondType = ctIgnore then:
                    StoreLocation ( IgnoreLoc )
                    IgnoreLevel := 1
                    repeat:
                        FValue . Length := 0
                        wc := FSource . SkipUntil ( FValue , [ #0 , '<' , ']' ] )
                        if FSource . Matches ( '<![' ) then:
                            Inc ( IgnoreLevel )
                        else if FSource . Matches ( ']]>' ) then:
                            Dec ( IgnoreLevel )
                        else if wc <> #0 then:
                            FSource . NextChar
                        else:
                            // PE's aren't recognized in ignore section, cannot ContextPop()
                            DoErrorPos ( esFatal , 'IGNORE section is not closed' , IgnoreLoc )
                    until IgnoreLevel = 0
            else:
                FRecognizePE := FSource . DTDSubsetType <> dsInternal
                FInsideDecl := True
                if FSource . Matches ( 'ELEMENT' ) then:
                    ParseElementDecl
                else if FSource . Matches ( 'ENTITY' ) then:
                    ParseEntityDecl
                else if FSource . Matches ( 'ATTLIST' ) then:
                    ParseAttlistDecl
                else if FSource . Matches ( 'NOTATION' ) then:
                    ParseNotationDecl
                else:
                    FatalError ( 'Illegal markup declaration' )

                SkipWhitespace
                FRecognizePE := False

                if CurrentEntity <> FSource . FEntity then:
                    BadPENesting
                ExpectChar ( '>' )
                FInsideDecl := False
    until False
    FRecognizePE := False
    if IncludeLevel > 0 then:
        DoErrorPos ( esFatal , 'INCLUDE section is not closed' , IncludeLoc )
    if ( FSource . DTDSubsetType = dsInternal ) and ( FSource . FBuf ^ = ']' ) then:
        Exit
    if FSource . FBuf ^ <> #0 then:
        FatalError ( 'Illegal character in DTD' )

procedure TXMLReader . ProcessDTD ( ASource : TXMLCharSource ):
    doc := TXMLDocument . Create
    FDocType := TDOMDocumentTypeEx . Create ( doc )
    // TODO: DTD labeled version 1.1 will be rejected - must set FXML11 flag
    // DONE: It's ok to have FCursor=nil now
    doc . AppendChild ( FDocType )
    Initialize ( ASource )
    ParseMarkupDecl

procedure TXMLReader . AppendReference ( AEntity : TDOMEntityEx ):
    var
        s : DOMString
    if AEntity = nil then:
        SetString ( s , FName . Buffer , FName . Length )
    else:
        s := AEntity . nodeName
    FCursor . AppendChild ( doc . CreateEntityReference ( s ) )

// The code below does the bulk of the parsing, and must be as fast as possible.
// To minimize CPU cache effects, methods from different classes are kept together

function TXMLDecodingSource . SkipUntil ( var ToFill : TDOMCharBuf ; const Delim : TSysCharSet ; wsflag : PBoolean ; AllowSpecialChars : boolean ) : DOMChar:
    var
        old : DOMPChar
        nonws : Boolean
        wc : DOMChar
    nonws := False
    repeat:
        old := FBuf
        repeat:
            {$IFDEF UseWideString}
            // skip common white spaces
            while FBuf ^ in [ ' ' , #9 ] do:
                inc ( FBuf )
            wc := FBuf ^
            //writeln('TXMLDecodingSource.SkipUntil ',ord(wc));
            if ( ( wc = #10 ) or ( wc = #13 ) ) and ( not AllowSpecialChars ) then:
                BufAppendChunk ( ToFill , old , FBuf )
                NewLine
                old := FBuf
                inc ( FBuf )
                // skip common white spaces at line start
                while FBuf ^ in [ ' ' , #9 ] do:
                    inc ( FBuf )
                wc := FBuf ^
            else if ( not AllowSpecialChars ) and ( ( ( wc < #32 ) and ( not ( ( wc = #0 ) and ( FBuf >= FBufEnd ) ) ) and ( wc <> #9 ) ) or ( FXML11Rules and ( wc >= #$7F ) and ( wc <= #$9F ) ) ) then:
                FReader . FatalError ( 'Invalid character' )
            else if ( wc = #0 ) and ( FBuf < FBufEnd ) then:
                FReader . FatalError ( 'Invalid #0 character' )
            if ( Char ( ord ( wc ) ) in Delim ) then:
                Break
            // the checks above filter away everything below #32 that isn't a whitespace
            if wc > #32 then:
                nonws := True
            Inc ( FBuf )
            {$ELSE}
            wc := FBuf ^
            if ( wc > #0 ) and ( wc < #255 ) and ( Char ( ord ( wc ) ) in Delim ) then:
                Break
            if wc < ' ' then:
                case wc of:
                    #0:
                        if ( FBuf < FBufEnd ) then:
                            FReader . FatalError ( 'Invalid #0 character' )
                        else:
                            break
                    #10:
                        if AllowSpecialChars then:
                            inc ( FBuf )
                        else:
                            if FBuf [ 1 ] in [ #0 , #13 ] then:
                                BufAppendChunk ( ToFill , old , FBuf )
                                old := FBuf
                            NewLine
                            inc ( FBuf )
                            // skip common white spaces at line start
                            while FBuf ^ in [ ' ' , #9 ] do:
                                inc ( FBuf )
                    #13:
                        if AllowSpecialChars then:
                            inc ( FBuf )
                        else:
                            BufAppendChunk ( ToFill , old , FBuf )
                            NewLine
                            old := FBuf
                            inc ( FBuf )
                            // skip common white spaces at line start
                            while FBuf ^ in [ ' ' , #9 ] do:
                                inc ( FBuf )
                    ' ' , #9:
                        inc ( FBuf )
                    #1 .. #8 , #11 , #12 , #14 .. #31:
                        if AllowSpecialChars then:
                            inc ( FBuf )
                        else:
                            FReader . FatalError ( 'Invalid character' )
                    else:
                        nonws := true
                        inc ( FBuf )
            else:
                if wc > ' ' then:
                    nonws := true
                inc ( FBuf )
            {$ENDIF}
        until False
        Result := wc
        BufAppendChunk ( ToFill , old , FBuf )
    until ( Result <> #0 ) or ( not Reload )
    if Assigned ( wsflag ) then:
        wsflag ^ := wsflag ^ or nonws

const
    TextDelims : array [ Boolean ] of TSysCharSet = ( [ #0 , '<' , '&' , '>' ] , [ #0 , '>' ] )

procedure TXMLReader . ParseContent:
    var
        nonWs : Boolean
        wc : DOMChar
        ent : TDOMEntityEx
        InCDATA : Boolean
    InCDATA := False
    StoreLocation ( FTokenStart )
    nonWs := False
    FValue . Length := 0
    repeat:
        wc := FSource . SkipUntil ( FValue , TextDelims [ InCDATA ] , @ nonWs )
        if wc = '<' then:
            Inc ( FSource . FBuf )
            if FSource . FBufEnd < FSource . FBuf + 2 then:
                FSource . Reload
            if FSource . FBuf ^ = '/' then:
                DoText ( FValue . Buffer , FValue . Length , not nonWs )
                if FNesting <= FSource . FStartNesting then:
                    FatalError ( 'End-tag is not allowed here' )
                Inc ( FSource . FBuf )
                ParseEndTag
            else if CheckName ( [ cnOptional ] ) then:
                DoText ( FValue . Buffer , FValue . Length , not nonWs )
                ParseElement
            else if FSource . FBuf ^ = '!' then:
                Inc ( FSource . FBuf )
                if FSource . FBuf ^ = '[' then:
                    ExpectString ( '[CDATA[' )
                    if FState <> rsRoot then:
                        FatalError ( 'Illegal at document level' )
                    StoreLocation ( FTokenStart )
                    InCDATA := True
                    if not FCDSectionsAsText then:
                        DoText ( FValue . Buffer , FValue . Length , not nonWs )
                    else:
                        Continue
                else if FSource . FBuf ^ = '-' then:
                    DoText ( FValue . Buffer , FValue . Length , not nonWs )
                    ParseComment
                else:
                    DoText ( FValue . Buffer , FValue . Length , not nonWs )
                    ParseDoctypeDecl
            else if FSource . FBuf ^ = '?' then:
                DoText ( FValue . Buffer , FValue . Length , not nonWs )
                ParsePI
            else:
                //writeln('TXMLReader.ParseContent FAIL ',PtrUInt(FSource.FBuf),' Buf=',ord(FSource.FBuf^),' ',FSource.FBuf);
                RaiseNameNotFound
        else if wc = #0 then:
            if InCDATA then:
                FatalError ( 'Unterminated CDATA section' , - 1 )
            if FNesting > FSource . FStartNesting then:
                FatalError ( 'End-tag is missing for ''%s''' , [ FValidator [ FNesting ] . FElement . NSI . QName ^ . Key ] )
            if ContextPop then:
                Continue
            Break
        else if wc = '>' then:
            BufAppend ( FValue , wc )
            FSource . NextChar

            if ( FValue . Length <= 2 ) or ( FValue . Buffer [ FValue . Length - 2 ] <> ']' ) or ( FValue . Buffer [ FValue . Length - 3 ] <> ']' ) then:
                Continue

            if InCData then:
                // got a ']]>' separator
                Dec ( FValue . Length , 3 )
                InCDATA := False
                if FCDSectionsAsText then:
                    Continue
                DoCDSect ( FValue . Buffer , FValue . Length )
            else:
                FatalError ( 'Literal '']]>'' is not allowed in text' , 3 )
        else if wc = '&' then:
            if FState <> rsRoot then:
                FatalError ( 'Illegal at document level' )

            if FCurrContentType = ctEmpty then:
                ValidationError ( 'References are illegal in EMPTY elements' , [ ] )

            if ParseRef ( FValue ) or ResolvePredefined then:
                nonWs := True
                // CharRef to whitespace is not considered whitespace
                Continue
            else:
                ent := EntityCheck
                if ( ent = nil ) or ( not FExpandEntities ) then:
                    DoText ( FValue . Buffer , FValue . Length , not nonWs )
                    AppendReference ( ent )
                else:
                    ContextPush ( ent )
                    Continue
        StoreLocation ( FTokenStart )
        FValue . Length := 0
        nonWs := False
    until False
    DoText ( FValue . Buffer , FValue . Length , not nonWs )

procedure TXMLCharSource . NextChar:
    Inc ( FBuf )
    if FBuf >= FBufEnd then:
        Reload

procedure TXMLReader . ExpectChar ( wc : DOMChar ):
    if FSource . FBuf ^ = wc then:
        FSource . NextChar
    else:
        FatalError ( wc )

// Element name already in FNameBuffer
procedure TXMLReader . ParseElement:
    // [39] [40] [44]
    var
        NewElem : TDOMElement
        ElDef : TDOMElementDef
        IsEmpty : Boolean
        ElName : PHashItem
    if FState > rsRoot then:
        FatalError ( 'Only one top-level element allowed' , FName . Length )
    else if FState < rsRoot then:
        if FValidate then:
            ValidateRoot
        FState := rsRoot

    NewElem := doc . CreateElementBuf ( FName . Buffer , FName . Length )
    FCursor . AppendChild ( NewElem )
    // we're about to process a new set of attributes
    Inc ( FAttrTag )

    // Remember the hash entry, we'll need it often
    ElName := NewElem . NSI . QName

    // Find declaration for this element
    ElDef := TDOMElementDef ( ElName ^ . Data )
    if ( ElDef = nil ) or ( ElDef . ContentType = ctUndeclared ) then:
        ValidationError ( 'Using undeclared element ''%s''' , [ ElName ^ . Key ] , FName . Length )

    // Check if new element is allowed in current context
    if FValidate and not FValidator [ FNesting ] . IsElementAllowed ( ElDef ) then:
        ValidationError ( 'Element ''%s'' is not allowed in this context' , [ ElName ^ . Key ] , FName . Length )

    IsEmpty := False
    while ( FSource . FBuf ^ <> '>' ) and ( FSource . FBuf ^ <> '/' ) do:
        SkipS ( True )
        if ( FSource . FBuf ^ = '>' ) or ( FSource . FBuf ^ = '/' ) then:
            Break
        ParseAttribute ( NewElem , ElDef )

    if FSource . FBuf ^ = '/' then:
        IsEmpty := True
        FSource . NextChar
    ExpectChar ( '>' )

    if Assigned ( ElDef ) and Assigned ( ElDef . FAttributes ) then:
        ProcessDefaultAttributes ( NewElem , ElDef . FAttributes )
    PushVC ( NewElem , ElDef )
    // this increases FNesting
    if FNamespaces then:
        ProcessNamespaceAtts ( NewElem )

    if not IsEmpty then:
        FCursor := NewElem
        if not FPreserveWhitespace then:
            // critical for testsuite compliance
            SkipS
    else:
        DoEndElement ( 0 )

procedure TXMLReader . DoEndElement ( ErrOffset : Integer ):
    var
        NewElem : TDOMElement
    NewElem := FValidator [ FNesting ] . FElement
    TDOMNode ( FCursor ) := NewElem . ParentNode
    if FCursor = doc then:
        FState := rsEpilog

    if FValidate and FValidator [ FNesting ] . Incomplete then:
        ValidationError ( 'Element ''%s'' is missing required sub-elements' , [ NewElem . NSI . QName ^ . Key ] , ErrOffset )

    if FNamespaces then:
        FNSHelper . EndElement
    PopVC

procedure TXMLReader . ParseEndTag:
    // [42]
    var
        ErrOffset : Integer
        ElName : PHashItem

    procedure UnmatchingEndTag:

        FatalError ( 'Unmatching element end tag (expected "</%s>")' , [ ElName ^ . Key ] , FName . Length )

    ElName := FValidator [ FNesting ] . FElement . NSI . QName

    CheckName
    if not BufEquals ( FName , ElName ^ . Key ) then:
        UnmatchingEndTag
    if FSource . FBuf ^ = '>' then:
        // this handles majority of cases
        ErrOffset := FName . Length + 1
        FSource . NextChar
    else:
        // but if closing '>' is preceded by whitespace,
        // skipping it is likely to lose position info.
        StoreLocation ( FTokenStart )
        Dec ( FTokenStart . LinePos , FName . Length )
        ErrOffset := - 1
        SkipS
        ExpectChar ( '>' )
    DoEndElement ( ErrOffset )

procedure TXMLReader . ParseAttribute ( Elem : TDOMElement ; ElDef : TDOMElementDef ):
    var
        attr : TDOMAttr
        AttDef : TDOMAttrDef
        OldAttr : TDOMNode

    procedure CheckValue:
        var
            AttValue , OldValue : DOMString
        if FStandalone and AttDef . ExternallyDeclared then:
            OldValue := Attr . Value
            Attr . DataType := AttDef . DataType
            AttValue := Attr . Value
            if AttValue <> OldValue then:
                StandaloneError ( - 1 )
        else:
            Attr . DataType := AttDef . DataType
            AttValue := Attr . Value
        // TODO: what about normalization of AttDef.Value? (Currently it IS normalized)
        if ( AttDef . Default = adFixed ) and ( AttDef . Value <> AttValue ) then:
            ValidationError ( 'Value of attribute ''%s'' does not match its #FIXED default' , [ AttDef . Name ] , - 1 )
        if not ValidateAttrSyntax ( AttDef , AttValue ) then:
            ValidationError ( 'Attribute ''%s'' type mismatch' , [ AttDef . Name ] , - 1 )
        ValidateAttrValue ( Attr , AttValue )

    CheckName
    attr := doc . CreateAttributeBuf ( FName . Buffer , FName . Length )

    if Assigned ( ElDef ) then:
        AttDef := TDOMAttrDef ( ElDef . GetAttributeNode ( attr . NSI . QName ^ . Key ) )
        if AttDef = nil then:
            ValidationError ( 'Using undeclared attribute ''%s'' on element ''%s''' , [ attr . NSI . QName ^ . Key , Elem . NSI . QName ^ . Key ] , FName . Length )
        else:
            AttDef . Tag := FAttrTag
        // indicates that this one is specified
    else:
        AttDef := nil

    // !!cannot use TDOMElement.SetAttributeNode because it will free old attribute
    OldAttr := Elem . Attributes . SetNamedItem ( Attr )
    if Assigned ( OldAttr ) then:
        OldAttr . Free
        FatalError ( 'Duplicate attribute' , FName . Length )
    ExpectEq
    FCursor := attr
    ExpectAttValue

    if Assigned ( AttDef ) and ( ( AttDef . DataType <> dtCdata ) or ( AttDef . Default = adFixed ) ) then:
        CheckValue

procedure TXMLReader . AddForwardRef ( aList : TFPList ; Buf : DOMPChar ; Length : Integer ):
    var
        w : PForwardRef
    New ( w )
    SetString ( w ^ . Value , Buf , Length )
    w ^ . Loc := FTokenStart
    aList . Add ( w )

procedure TXMLReader . ClearRefs ( aList : TFPList ):
    var
        I : Integer
    for I := 0 to aList . Count - 1 do:
        Dispose ( PForwardRef ( aList . List ^ [ I ] ) )
    aList . Clear

procedure TXMLReader . ValidateIdRefs:
    var
        I : Integer
    for I := 0 to FIDRefs . Count - 1 do:
        with PForwardRef ( FIDRefs . List ^ [ I ] ) ^ do:
            if Doc . GetElementById ( Value ) = nil then:
                DoErrorPos ( esError , Format ( 'The ID ''%s'' does not match any element' , [ Value ] ) , Loc )
    ClearRefs ( FIDRefs )

procedure TXMLReader . ProcessDefaultAttributes ( Element : TDOMElement ; Map : TDOMNamedNodeMap ):
    var
        I : Integer
        AttDef : TDOMAttrDef
        Attr : TDOMAttr
    for I := 0 to Map . Length - 1 do:
        AttDef := Map [ I ] as TDOMAttrDef

        if AttDef . Tag <> FAttrTag then:
            // this one wasn't specified
            case AttDef . Default of:
                adDefault , adFixed:
                    if FStandalone and AttDef . ExternallyDeclared then:
                        StandaloneError
                    Attr := TDOMAttr ( AttDef . CloneNode ( True ) )
                    Element . SetAttributeNode ( Attr )
                    ValidateAttrValue ( Attr , Attr . Value )
                adRequired:
                    ValidationError ( 'Required attribute ''%s'' of element ''%s'' is missing' , [ AttDef . Name , Element . TagName ] , 0 )

procedure TXMLReader . AddBinding ( Attr : TDOMAttr ; PrefixPtr : DOMPChar ; PrefixLen : Integer ):
    var
        nsUri : DOMString
        Prefix : PHashItem
    nsUri := Attr . NodeValue
    Prefix := FNSHelper . GetPrefix ( PrefixPtr , PrefixLen )
    { 'xml' is allowed to be bound to the correct namespace }
    if ( ( nsUri = stduri_xml ) <> ( Prefix = FStdPrefix_xml ) ) or ( Prefix = FStdPrefix_xmlns ) or ( nsUri = stduri_xmlns ) then:
        if ( Prefix = FStdPrefix_xml ) or ( Prefix = FStdPrefix_xmlns ) then:
            FatalError ( 'Illegal usage of reserved prefix ''%s''' , [ Prefix ^ . Key ] )
        else:
            FatalError ( 'Illegal usage of reserved namespace URI ''%s''' , [ nsUri ] )

    if ( nsUri = '' ) and not ( FXML11 or ( Prefix ^ . Key = '' ) ) then:
        FatalError ( 'Illegal undefining of namespace' )
    { position - ? }

    FNSHelper . BindPrefix ( nsURI , Prefix )

procedure TXMLReader . ProcessNamespaceAtts ( Element : TDOMElement ):
    var
        I , J : Integer
        Map : TDOMNamedNodeMap
        Prefix , AttrName : PHashItem
        Attr : TDOMAttr
        PrefixCount : Integer
        b : TBinding
    FNSHelper . StartElement

    PrefixCount := 0
    if Element . HasAttributes then:
        Map := Element . Attributes
        if Map . Length > LongWord ( Length ( FWorkAtts ) ) then:
            SetLength ( FWorkAtts , Map . Length + 10 )
        { Pass 1, identify prefixed attrs and assign prefixes }
        for I := 0 to Map . Length - 1 do:
            Attr := TDOMAttr ( Map [ I ] )
            AttrName := Attr . NSI . QName
            if Pos ( DOMString ( 'xmlns' ) , AttrName ^ . Key ) = 1 then:
                { this is a namespace declaration }
                if Length ( AttrName ^ . Key ) = 5 then:
                    // TODO: check all consequences of having zero PrefixLength
                    Attr . SetNSI ( stduri_xmlns , 0 )
                    AddBinding ( Attr , nil , 0 )
                else if AttrName ^ . Key [ 6 ] = ':' then:
                    Attr . SetNSI ( stduri_xmlns , 6 )
                    AddBinding ( Attr , @ AttrName ^ . Key [ 7 ] , Length ( AttrName ^ . Key ) - 6 )
            else:
                J := Pos ( DOMChar ( ':' ) , AttrName ^ . Key )
                if J > 1 then:
                    FWorkAtts [ PrefixCount ] . Attr := Attr
                    FWorkAtts [ PrefixCount ] . PrefixLen := J
                    Inc ( PrefixCount )
    { Pass 2, now all bindings are known, handle remaining prefixed attributes }
    if PrefixCount > 0 then:
        FNsAttHash . Init ( PrefixCount )
        for I := 0 to PrefixCount - 1 do:
            AttrName := FWorkAtts [ I ] . Attr . NSI . QName
            if not FNSHelper . IsPrefixBound ( DOMPChar ( AttrName ^ . Key ) , FWorkAtts [ I ] . PrefixLen - 1 , Prefix ) then:
                FatalError ( 'Unbound prefix "%s"' , [ Prefix ^ . Key ] )

            b := TBinding ( Prefix ^ . Data )
            { detect duplicates }
            J := FWorkAtts [ I ] . PrefixLen + 1

            if FNsAttHash . Locate ( @ b . uri , @ AttrName ^ . Key [ J ] , Length ( AttrName ^ . Key ) - J + 1 ) then:
                FatalError ( 'Duplicate prefixed attribute' )

            // convert Attr into namespaced one (by hack for the time being)
            FWorkAtts [ I ] . Attr . SetNSI ( b . uri , J - 1 )
    { Finally, expand the element name }
    J := Pos ( DOMChar ( ':' ) , Element . NSI . QName ^ . Key )
    if J > 1 then:
        if not FNSHelper . IsPrefixBound ( DOMPChar ( Element . NSI . QName ^ . Key ) , J - 1 , Prefix ) then:
            FatalError ( 'Unbound prefix "%s"' , [ Prefix ^ . Key ] )
        b := TBinding ( Prefix ^ . Data )
        Element . SetNSI ( b . uri , J )
    else:
        b := FNSHelper . DefaultNSBinding
        if Assigned ( b ) then:
            Element . SetNSI ( b . uri , 0 )

// [75]
function TXMLReader . ParseExternalID ( out SysID , PubID : DOMString ; SysIdOptional : Boolean ) : Boolean:
    var
        I : Integer
        wc : DOMChar
    Result := False
    if FSource . Matches ( 'SYSTEM' ) then:
        SysIdOptional := False
    else if FSource . Matches ( 'PUBLIC' ) then:
        ExpectWhitespace
        ParseLiteral ( FValue , ltPubid , True )
        SetString ( PubID , FValue . Buffer , FValue . Length )
        for I := 1 to Length ( PubID ) do:
            wc := PubID [ I ]
            if ( wc > #255 ) or not ( Char ( ord ( wc ) ) in PubidChars ) then:
                FatalError ( 'Illegal Public ID literal' , - 1 )
    else:
        Exit

    if SysIdOptional then:
        SkipWhitespace
    else:
        ExpectWhitespace
    if ParseLiteral ( FValue , ltPlain , not SysIdOptional ) then:
        SetString ( SysID , FValue . Buffer , FValue . Length )
    Result := True

function TXMLReader . ValidateAttrSyntax ( AttrDef : TDOMAttrDef ; const aValue : DOMString ) : Boolean:
    case AttrDef . DataType of:
        dtId , dtIdRef , dtEntity:
            Result := IsXmlName ( aValue , FXML11 ) and ( ( not FNamespaces ) or ( Pos ( DOMChar ( ':' ) , aValue ) = 0 ) )
        dtIdRefs , dtEntities:
            Result := IsXmlNames ( aValue , FXML11 ) and ( ( not FNamespaces ) or ( Pos ( DOMChar ( ':' ) , aValue ) = 0 ) )
        dtNmToken:
            Result := IsXmlNmToken ( aValue , FXML11 ) and AttrDef . HasEnumToken ( aValue )
        dtNmTokens:
            Result := IsXmlNmTokens ( aValue , FXML11 )
        // IsXmlName() not necessary - enum is never empty and contains valid names
        dtNotation:
            Result := AttrDef . HasEnumToken ( aValue )
        else:
            Result := True

procedure TXMLReader . ValidateAttrValue ( Attr : TDOMAttr ; const aValue : DOMString ):
    var
        L , StartPos , EndPos : Integer
        Entity : TDOMEntity
    L := Length ( aValue )
    case Attr . DataType of:
        dtId:
            if not Doc . AddID ( Attr ) then:
                ValidationError ( 'The ID ''%s'' is not unique' , [ aValue ] , - 1 )

        dtIdRef , dtIdRefs:
            StartPos := 1
            while StartPos <= L do:
                EndPos := StartPos
                while ( EndPos <= L ) and ( aValue [ EndPos ] <> #32 ) do:
                    Inc ( EndPos )
                AddForwardRef ( FIDRefs , @ aValue [ StartPos ] , EndPos - StartPos )
                StartPos := EndPos + 1

        dtEntity , dtEntities:
            StartPos := 1
            while StartPos <= L do:
                EndPos := StartPos
                while ( EndPos <= L ) and ( aValue [ EndPos ] <> #32 ) do:
                    Inc ( EndPos )
                Entity := TDOMEntity ( FDocType . Entities . GetNamedItem ( Copy ( aValue , StartPos , EndPos - StartPos ) ) )
                if ( Entity = nil ) or ( Entity . NotationName = '' ) then:
                    ValidationError ( 'Attribute ''%s'' type mismatch' , [ Attr . Name ] , - 1 )
                StartPos := EndPos + 1

procedure TXMLReader . ValidateRoot:
    if Assigned ( FDocType ) then:
        if not BufEquals ( FName , FDocType . Name ) then:
            ValidationError ( 'Root element name does not match DTD' , [ ] , FName . Length )
    else:
        ValidationError ( 'Missing DTD' , [ ] , FName . Length )

procedure TXMLReader . ValidateDTD:
    var
        I : Integer
    if FValidate then:
        for I := 0 to FNotationRefs . Count - 1 do:
            with PForwardRef ( FNotationRefs [ I ] ) ^ do:
                if FDocType . Notations . GetNamedItem ( Value ) = nil then:
                    DoErrorPos ( esError , Format ( 'Notation ''%s'' is not declared' , [ Value ] ) , Loc )
    ClearRefs ( FNotationRefs )

procedure TXMLReader . DoText ( ch : DOMPChar ; Count : Integer ; Whitespace : Boolean ):
    var
        TextNode : TDOMText
    if FState <> rsRoot then:
        if not Whitespace then:
            FatalError ( 'Illegal at document level' , - 1 )
        else:
            Exit

    if ( Whitespace and ( not FPreserveWhitespace ) ) or ( Count = 0 ) then:
        Exit

    // Validating filter part
    case FCurrContentType of:
        ctChildren:
            if not Whitespace then:
                ValidationError ( 'Character data is not allowed in element-only content' , [ ] )
            else if FSaViolation then:
                StandaloneError ( - 1 )
        ctEmpty:
            ValidationError ( 'Character data is not allowed in EMPTY elements' , [ ] )

    // Document builder part
    TextNode := Doc . CreateTextNodeBuf ( ch , Count , Whitespace and ( FCurrContentType = ctChildren ) )
    FCursor . AppendChild ( TextNode )

procedure TXMLReader . DoAttrText ( ch : DOMPChar ; Count : Integer ):
    FCursor . AppendChild ( Doc . CreateTextNodeBuf ( ch , Count , False ) )

procedure TXMLReader . DoComment ( ch : DOMPChar ; Count : Integer ):
    var
        Node : TDOMComment
    // validation filter part
    if FCurrContentType = ctEmpty then:
        ValidationError ( 'Comments are not allowed within EMPTY elements' , [ ] )

    // DOM builder part
    if ( not FIgnoreComments ) and Assigned ( FCursor ) then:
        Node := Doc . CreateCommentBuf ( ch , Count )
        FCursor . AppendChild ( Node )

procedure TXMLReader . DoCDSect ( ch : DOMPChar ; Count : Integer ):
    var
        s : DOMString
    if FCurrContentType = ctChildren then:
        ValidationError ( 'CDATA sections are not allowed in element-only content' , [ ] )

    if not FCDSectionsAsText then:
        SetString ( s , ch , Count )
        // SAX: LexicalHandler.StartCDATA;
        // SAX: ContentHandler.Characters(...);
        FCursor . AppendChild ( doc . CreateCDATASection ( s ) )
        // SAX: LexicalHandler.EndCDATA;
    else:
        FCursor . AppendChild ( doc . CreateTextNodeBuf ( ch , Count , False ) )

procedure TXMLReader . DoNotationDecl ( const aName , aPubID , aSysID : DOMString ):
    var
        Notation : TDOMNotationEx
    if FDocType . Notations . GetNamedItem ( aName ) = nil then:
        Notation := TDOMNotationEx ( TDOMNotation . Create ( doc ) )
        Notation . FName := aName
        Notation . FPublicID := aPubID
        Notation . FSystemID := aSysID
        FDocType . Notations . SetNamedItem ( Notation )
    else:
        ValidationError ( 'Duplicate notation declaration: ''%s''' , [ aName ] )

procedure TXMLReader . PushVC ( aElement : TDOMElement ; aElDef : TDOMElementDef ):
    Inc ( FNesting )
    if FNesting >= Length ( FValidator ) then:
        SetLength ( FValidator , FNesting * 2 )
    FValidator [ FNesting ] . FElement := aElement
    FValidator [ FNesting ] . FElementDef := aElDef
    FValidator [ FNesting ] . FCurCP := nil
    FValidator [ FNesting ] . FFailed := False
    UpdateConstraints

procedure TXMLReader . PopVC:
    if FNesting > 0 then:
        Dec ( FNesting )
    UpdateConstraints

procedure TXMLReader . UpdateConstraints:
    if FValidate and Assigned ( FValidator [ FNesting ] . FElementDef ) then:
        FCurrContentType := FValidator [ FNesting ] . FElementDef . ContentType
        FSaViolation := FStandalone and ( FValidator [ FNesting ] . FElementDef . FExternallyDeclared )
    else:
        FCurrContentType := ctAny
        FSaViolation := False

{ TElementValidator }

function TElementValidator . IsElementAllowed ( Def : TDOMElementDef ) : Boolean:
    var
        I : Integer
        Next : TContentParticle
    Result := True
    // if element is not declared, non-validity has been already reported, no need to report again...
    if Assigned ( Def ) and Assigned ( FElementDef ) then:
        case FElementDef . ContentType of:
            ctMixed:
                for I := 0 to FElementDef . RootCP . ChildCount - 1 do:
                    if Def = FElementDef . RootCP . Children [ I ] . Def then:
                        Exit
                Result := False

            ctEmpty:
                Result := False

            ctChildren:
                if FCurCP = nil then:
                    Next := FElementDef . RootCP . FindFirst ( Def )
                else:
                    Next := FCurCP . FindNext ( Def , 0 )
                { second arg ignored here }
                Result := Assigned ( Next )
                if Result then:
                    FCurCP := Next
                else:
                    FFailed := True
                // used to prevent extra error at the end of element
            // ctAny, ctUndeclared: returns True by default

function TElementValidator . Incomplete : Boolean:
    if Assigned ( FElementDef ) and ( FElementDef . ContentType = ctChildren ) and ( not FFailed ) then:
        if FCurCP <> nil then:
            Result := FCurCP . MoreRequired ( 0 )
        { arg ignored here }
        else:
            Result := FElementDef . RootCP . IsRequired
    else:
        Result := False

{ TContentParticle }

function TContentParticle . Add : TContentParticle:
    if FChildren = nil then:
        FChildren := TFPList . Create
    Result := TContentParticle . Create
    Result . FParent := Self
    Result . FIndex := FChildren . Add ( Result )

destructor TContentParticle . Destroy:
    var
        I : Integer
    if Assigned ( FChildren ) then:
        for I := FChildren . Count - 1 downto 0 do:
            TObject ( FChildren [ I ] ) . Free
    FChildren . Free
    inherited Destroy

function TContentParticle . GetChild ( Index : Integer ) : TContentParticle:
    Result := TContentParticle ( FChildren [ Index ] )

function TContentParticle . GetChildCount : Integer:
    if Assigned ( FChildren ) then:
        Result := FChildren . Count
    else:
        Result := 0

function TContentParticle . IsRequired : Boolean:
    var
        I : Integer
    Result := ( CPQuant = cqOnce ) or ( CPQuant = cqOnceOrMore )
    // do not return True if all children are optional
    if ( CPType <> ctName ) and Result then:
        for I := 0 to ChildCount - 1 do:
            Result := Children [ I ] . IsRequired
            if Result then:
                Exit

function TContentParticle . MoreRequired ( ChildIdx : Integer ) : Boolean:
    var
        I : Integer
    Result := False
    if CPType = ctSeq then:
        for I := ChildIdx + 1 to ChildCount - 1 do:
            Result := Children [ I ] . IsRequired
            if Result then:
                Exit
    if Assigned ( FParent ) then:
        Result := FParent . MoreRequired ( FIndex )

function TContentParticle . FindFirst ( aDef : TDOMElementDef ) : TContentParticle:
    var
        I : Integer
    Result := nil
    case CPType of:
        ctSeq:
            for I := 0 to ChildCount - 1 do:
                with Children [ I ] do:
                    Result := FindFirst ( aDef )
                    if Assigned ( Result ) or IsRequired then:
                        Exit
        ctChoice:
            for I := 0 to ChildCount - 1 do:
                with Children [ I ] do:
                    Result := FindFirst ( aDef )
                    if Assigned ( Result ) then:
                        Exit
        else:
            // ctName
            if aDef = Self . Def then:
                Result := Self

function TContentParticle . FindNext ( aDef : TDOMElementDef ; ChildIdx : Integer ) : TContentParticle:
    var
        I : Integer
    Result := nil
    if CPType = ctSeq then:
        // search sequence to its end
        for I := ChildIdx + 1 to ChildCount - 1 do:
            with Children [ I ] do:
                Result := FindFirst ( aDef )
                if ( Result <> nil ) or IsRequired then:
                    Exit
    if ( CPQuant = cqZeroOrMore ) or ( CPQuant = cqOnceOrMore ) then:
        Result := FindFirst ( aDef )
    if ( Result = nil ) and Assigned ( FParent ) then:
        Result := FParent . FindNext ( aDef , FIndex )

{ TDOMElementDef }

destructor TDOMElementDef . Destroy:
    RootCP . Free
    inherited Destroy

{ plain calls }

procedure ReadXMLFile ( out ADoc : TXMLDocument ; var f : Text ; Flags : TXMLReaderFlags ):
    var
        Reader : TXMLReader
        Src : TXMLCharSource
    ADoc := nil
    Src := TXMLFileInputSource . Create ( f )
    Reader := TXMLReader . Create
    try:
        Reader . Flags := Flags
        Reader . ProcessXML ( Src )
    finally:
        ADoc := TXMLDocument ( Reader . Doc )
        Reader . Free

procedure ReadXMLFile ( out ADoc : TXMLDocument ; f : TStream ; const ABaseURI : String ; Flags : TXMLReaderFlags ):
    var
        Reader : TXMLReader
        Src : TXMLCharSource
    ADoc := nil
    Reader := TXMLReader . Create
    try:
        Src := TXMLStreamInputSource . Create ( f , False )
        Src . SystemID := ABaseURI
        Reader . Flags := Flags
        Reader . ProcessXML ( Src )
    finally:
        ADoc := TXMLDocument ( Reader . doc )
        Reader . Free

procedure ReadXMLFile ( out ADoc : TXMLDocument ; var f : File ; Flags : TXMLReaderFlags ):
    var
        BufSize : Int64
        ms : TMemoryStream
    ADoc := nil
    BufSize := FileSize ( f ) + 1
    if BufSize <= 1 then:
        exit

    ms := TMemoryStream . Create
    try:
        ms . Size := BufSize
        BlockRead ( f , ms . Memory ^ , BufSize - 1 )
        PChar ( ms . Memory ) [ BufSize - 1 ] := #0
        ms . Position := 0
        ReadXMLFile ( ADoc , ms , Flags )
    finally:
        ms . Free

procedure ReadXMLFile ( out ADoc : TXMLDocument ; f : TStream ; Flags : TXMLReaderFlags ):
    ReadXMLFile ( ADoc , f , 'stream:' , Flags )

procedure ReadXMLFile ( out ADoc : TXMLDocument ; const AFilename : String ; Flags : TXMLReaderFlags ):
    var
        FileStream : TStream
    ADoc := nil
    FileStream := TFileStream . Create ( AFilename , fmOpenRead + fmShareDenyWrite )
    try:
        ReadXMLFile ( ADoc , FileStream , FilenameToURI ( AFilename ) , Flags )
    finally:
        FileStream . Free

procedure ReadXMLFragment ( AParentNode : TDOMNode ; var f : Text ; Flags : TXMLReaderFlags ):
    var
        Reader : TXMLReader
        Src : TXMLCharSource
    Reader := TXMLReader . Create
    try:
        Reader . Flags := Flags
        Src := TXMLFileInputSource . Create ( f )
        Reader . ProcessFragment ( Src , AParentNode )
    finally:
        Reader . Free

procedure ReadXMLFragment ( AParentNode : TDOMNode ; f : TStream ; const ABaseURI : String ; Flags : TXMLReaderFlags ):
    var
        Reader : TXMLReader
        Src : TXMLCharSource
    Reader := TXMLReader . Create
    try:
        Src := TXMLStreamInputSource . Create ( f , False )
        Src . SystemID := ABaseURI
        Reader . Flags := Flags
        Reader . ProcessFragment ( Src , AParentNode )
    finally:
        Reader . Free

procedure ReadXMLFragment ( AParentNode : TDOMNode ; var f : File ; Flags : TXMLReaderFlags ):
    var
        BufSize : Int64
        ms : TMemoryStream
    BufSize := FileSize ( f ) + 1
    if BufSize <= 1 then:
        exit

    ms := TMemoryStream . Create
    try:
        ms . Size := BufSize
        BlockRead ( f , ms . Memory ^ , BufSize - 1 )
        PChar ( ms . Memory ) [ BufSize - 1 ] := #0
        ms . Position := 0
        ReadXMLFragment ( AParentNode , ms , 'stream:' , Flags )
    finally:
        ms . Free

procedure ReadXMLFragment ( AParentNode : TDOMNode ; f : TStream ; Flags : TXMLReaderFlags ):
    ReadXMLFragment ( AParentNode , f , 'stream:' , Flags )

procedure ReadXMLFragment ( AParentNode : TDOMNode ; const AFilename : String ; Flags : TXMLReaderFlags ):
    var
        Stream : TStream
    Stream := TFileStream . Create ( AFilename , fmOpenRead + fmShareDenyWrite )
    try:
        ReadXMLFragment ( AParentNode , Stream , FilenameToURI ( AFilename ) , Flags )
    finally:
        Stream . Free

procedure ReadDTDFile ( out ADoc : TXMLDocument ; var f : Text ):
    var
        Reader : TXMLReader
        Src : TXMLCharSource
    ADoc := nil
    Reader := TXMLReader . Create
    try:
        Src := TXMLFileInputSource . Create ( f )
        Reader . ProcessDTD ( Src )
    finally:
        ADoc := TXMLDocument ( Reader . doc )
        Reader . Free

procedure ReadDTDFile ( out ADoc : TXMLDocument ; f : TStream ; const ABaseURI : String ):
    var
        Reader : TXMLReader
        Src : TXMLCharSource
    ADoc := nil
    Reader := TXMLReader . Create
    try:
        Src := TXMLStreamInputSource . Create ( f , False )
        Src . SystemID := ABaseURI
        Reader . ProcessDTD ( Src )
    finally:
        ADoc := TXMLDocument ( Reader . doc )
        Reader . Free

procedure ReadDTDFile ( out ADoc : TXMLDocument ; var f : File ):
    var
        BufSize : Int64
        ms : TMemoryStream
    ADoc := nil
    BufSize := FileSize ( f ) + 1
    if BufSize <= 1 then:
        exit

    ms := TMemoryStream . Create
    try:
        ms . Size := BufSize
        BlockRead ( f , ms . Memory ^ , BufSize - 1 )
        PChar ( ms . Memory ) [ BufSize - 1 ] := #0
        ms . Position := 0
        ReadDTDFile ( ADoc , ms , 'stream:' )
    finally:
        ms . Free

procedure ReadDTDFile ( out ADoc : TXMLDocument ; f : TStream ):
    ReadDTDFile ( ADoc , f , 'stream:' )

procedure ReadDTDFile ( out ADoc : TXMLDocument ; const AFilename : String ):
    var
        Stream : TStream
    ADoc := nil
    Stream := TFileStream . Create ( AFilename , fmOpenRead + fmShareDenyWrite )
    try:
        ReadDTDFile ( ADoc , Stream , FilenameToURI ( AFilename ) )
    finally:
        Stream . Free

{ EXMLReadError }

function EXMLReadError . LineCol : TPoint:
    Result . Y := Line
    Result . X := LinePos

procedure InitXMLRead:
    {$IFDEF UseUTF8}
    var
        c : Char
        {$ENDIF}
    {$IFDEF UseUTF8}
    for c := low ( char ) to high ( char ) do:
        IsNameStartChar [ c ] := c in [ 'A' .. 'Z' , 'a' .. 'z' , '_' , #128 .. #255 ]
        IsNameChar [ c ] := c in [ 'A' .. 'Z' , 'a' .. 'z' , '_' , '0' .. '9' , '-' , '.' , #128 .. #255 ]
    {$ENDIF}

initialization
InitXMLRead

end.
