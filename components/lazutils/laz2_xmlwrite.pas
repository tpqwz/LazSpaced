{
 **********************************************************************
  This file is part of LazUtils.
  It is based on the FCL unit xmlwrite svn revision 15251.

  See the file COPYING.FPC, included in this distribution,
  for details about the license.
 **********************************************************************

  XML writing routines
  Copyright (c) 1999-2000 by Sebastian Guenther, sg@freepascal.org
  Modified in 2006 by Sergei Gorelkin, sergei_gorelkin@mail.ru
  Converted to use UTF8 instead of widestrings by Mattias Gaertner.

}

unit Laz2_XMLWrite

{$ifdef fpc}
{$MODE objfpc}
{$endif}
{$H+}

{$DEFINE UseUTF8}
{off $DEFINE UseWideString}

interface

uses Classes , SysUtils , LazUTF8 , Laz2_DOM , Laz2_XMLUtils

type
    // Do not throw an exception, when #0 is written in an attribute value (always encoded as &#0;
    // write #01..#31 as it is (just the byte itself) instead of as &xD;
    TXMLWriterFlag = ( xwfAllowNullCharsInAttributeValue , xwfSpecialCharsInAttributeValue , xwfPreserveWhiteSpace )
    TXMLWriterFlags = set of TXMLWriterFlag

procedure WriteXMLFile ( doc : TXMLDocument ; const AFileName : String ; Flags : TXMLWriterFlags = [ ] ); overload;
procedure WriteXMLFile ( doc : TXMLDocument ; var AFile : Text ; Flags : TXMLWriterFlags = [ ] ); overload;
procedure WriteXMLFile ( doc : TXMLDocument ; AStream : TStream ; Flags : TXMLWriterFlags = [ ] ); overload;
procedure WriteXML ( Element : TDOMNode ; const AFileName : String ; Flags : TXMLWriterFlags = [ ] ); overload;
procedure WriteXML ( Element : TDOMNode ; var AFile : Text ; Flags : TXMLWriterFlags = [ ] ); overload;
// ===================================================================
procedure WriteXML ( Element : TDOMNode ; AStream : TStream ; Flags : TXMLWriterFlags = [ ] ); overload;
implementation

type
    TXMLWriter = class
    TSpecialCharCallback = procedure ( Sender : TXMLWriter ; const s : DOMString ; var idx : Integer )

    { EXMLWriteError }

    EXMLWriteError = class ( Exception ):
        private
        FErrorMessage : string
        FNode : TDOMNode
        public
        constructor Create ( const msg : string ; ANode : TDOMNode )
        property ErrorMessage : string read FErrorMessage
        property Node : TDOMNode read FNode

    PAttrFixup = ^ TAttrFixup
    TAttrFixup = record:
        Attr : TDOMNode
        Prefix : PHashItem

    { TXMLWriter }

    TXMLWriter = class ( TObject ):
        private
        FInsideTextNode : Boolean
        FCanonical : Boolean
        FIndent : DOMString
        FIndentCount : Integer
        FBuffer : PChar
        FBufPos : PChar
        FCapacity : Integer
        FLineBreak : DOMString
        FNSHelper : TNSSupport
        FAttrFixups : TFPList
        FScratch : TFPList
        FNSDefs : TFPList
        FWriteFlags : TXMLWriterFlags
        FCurrentNode : TDOMNode
        procedure wrtChars ( Src : DOMPChar ; Length : Integer )
        procedure IncIndent
        procedure DecIndent; {$IFDEF HAS_INLINE} inline; {$ENDIF}
        procedure wrtStr ( const ws : DOMString ); {$IFDEF HAS_INLINE} inline; {$ENDIF}
        procedure wrtChr ( c : DOMChar ); {$IFDEF HAS_INLINE} inline; {$ENDIF}
        procedure wrtIndent; {$IFDEF HAS_INLINE} inline; {$ENDIF}
        procedure wrtQuotedLiteral ( const ws : DOMString )
        procedure ConvWrite ( const s : DOMString ; const SpecialChars : TSysCharSet ; const SpecialCharCallback : TSpecialCharCallback )
        procedure WriteNSDef ( B : TBinding )
        procedure NamespaceFixup ( Element : TDOMElement )
        protected
        procedure Write ( const Buffer ; Count : Longint ); virtual; abstract;
        procedure WriteNode ( Node : TDOMNode )
        procedure VisitDocument ( Node : TDOMNode )
        procedure VisitDocument_Canonical ( Node : TDOMNode )
        procedure VisitElement ( Node : TDOMNode )
        procedure VisitText ( Node : TDOMNode )
        procedure VisitCDATA ( Node : TDOMNode )
        procedure VisitComment ( Node : TDOMNode )
        procedure VisitFragment ( Node : TDOMNode )
        procedure VisitAttribute ( Node : TDOMNode )
        procedure VisitEntityRef ( Node : TDOMNode )
        procedure VisitDocumentType ( Node : TDOMNode )
        procedure VisitPI ( Node : TDOMNode )
        public
        constructor Create
        destructor Destroy; override;
        property WriteFlags : TXMLWriterFlags read FWriteFlags write FWriteFlags

    TTextXMLWriter = Class ( TXMLWriter ):
        private
        F : ^ Text
        protected
        Procedure Write ( Const Buffer ; Count : Longint ); override;
        public
        constructor Create ( var AFile : Text )

    TStreamXMLWriter = Class ( TXMLWriter ):
        private
        F : TStream
        protected
        Procedure Write ( Const {%H-} Buffer ; Count : Longint ); override;
        public
        constructor Create ( AStream : TStream )

    { EXMLWriteError }

constructor EXMLWriteError . Create ( const msg : string ; ANode : TDOMNode ):
    inherited Create ( msg )
    FNode := ANode

{ ---------------------------------------------------------------------
    TTextXMLWriter
  ---------------------------------------------------------------------}

constructor TTextXMLWriter . Create ( var AFile : Text ):
    inherited Create
    f := @ AFile

procedure TTextXMLWriter . Write ( const Buffer ; Count : Longint ):
    var
        s : string
    if Count > 0 then:
        SetString ( s , PChar ( @ Buffer ) , Count )
        system . Write ( f ^ , s )

{ ---------------------------------------------------------------------
    TStreamXMLWriter
  ---------------------------------------------------------------------}

constructor TStreamXMLWriter . Create ( AStream : TStream ):
    inherited Create
    F := AStream

procedure TStreamXMLWriter . Write ( const Buffer ; Count : Longint ):
    if Count > 0 then:
        F . Write ( Buffer , Count )

{ ---------------------------------------------------------------------
    TXMLWriter
  ---------------------------------------------------------------------}

const
    // false: default
    // true: write special characters
    AttrSpecialChars : array [ boolean ] of TSysCharSet = ( [ '<' , '"' , '''' , '&' , #0 .. #31 ] , [ '<' , '"' , '''' , '&' , #0 ] )
    TextSpecialChars = [ '<' , '>' , '&' , #0 .. #31 ]
    CDSectSpecialChars = [ ']' ]
    LineEndingChars = [ #13 , #10 ]
    QuotStr = '&quot;'
    AposStr = '&apos;'
    AmpStr = '&amp;'
    ltStr = '&lt;'
    gtStr = '&gt;'
    HexChr : PChar = '0123456789ABCDEF'

constructor TXMLWriter . Create:
    var
        I : Integer
    inherited Create
    // some overhead - always be able to write at least one extra UCS4
    FBuffer := AllocMem ( 512 + 32 )
    FBufPos := FBuffer
    FCapacity := 512
    // Later on, this may be put under user control
    // for now, take OS setting
    if FCanonical then:
        FLineBreak := #10
    else:
        FLineBreak := sLineBreak
    // Initialize Indent string
    // TODO: this must be done in setter of FLineBreak
    SetLength ( FIndent , 100 )
    FIndent [ 1 ] := FLineBreak [ 1 ]
    if Length ( FLineBreak ) > 1 then:
        FIndent [ 2 ] := FLineBreak [ 2 ]
    else:
        FIndent [ 2 ] := ' '
    for I := 3 to 100 do:
        FIndent [ I ] := ' '
    FIndentCount := 0
    FNSHelper := TNSSupport . Create
    FScratch := TFPList . Create
    FNSDefs := TFPList . Create
    FAttrFixups := TFPList . Create

destructor TXMLWriter . Destroy:
    var
        I : Integer
    for I := FAttrFixups . Count - 1 downto 0 do:
        Dispose ( PAttrFixup ( FAttrFixups . List ^ [ I ] ) )
    FAttrFixups . Free
    FNSDefs . Free
    FScratch . Free
    FNSHelper . Free
    if FBufPos > FBuffer then:
        write ( FBuffer ^ , FBufPos - FBuffer )

    FreeMem ( FBuffer )
    inherited Destroy

procedure TXMLWriter . wrtChars ( Src : DOMPChar ; Length : Integer ):
    var
        pb : PChar
        wc : Cardinal
        SrcEnd : DOMPChar
    pb := FBufPos
    SrcEnd := Src + Length
    while Src < SrcEnd do:
        if pb >= @ FBuffer [ FCapacity ] then:
            write ( FBuffer ^ , FCapacity )
            Dec ( pb , FCapacity )
            if pb > FBuffer then:
                Move ( FBuffer [ FCapacity ] , FBuffer ^ , pb - FBuffer )

        wc := Cardinal ( Src ^ )
        Inc ( Src )
        {$IFDEF UseUTF8}
        pb ^ := char ( wc )
        Inc ( pb )
        {$ENDIF}
        {$IFDEF UseWideString}
        case wc of:
            0 .. $7F:
                pb ^ := char ( wc )
                Inc ( pb )

            $80 .. $7FF:
                pb ^ := Char ( $C0 or ( wc shr 6 ) )
                pb [ 1 ] := Char ( $80 or ( wc and $3F ) )
                Inc ( pb , 2 )

            $D800 .. $DBFF:
                if ( Src < SrcEnd ) and ( Src ^ >= #$DC00 ) and ( Src ^ <= #$DFFF ) then:
                    wc := ( ( LongInt ( wc ) - $D7C0 ) shl 10 ) + LongInt ( word ( Src ^ ) xor $DC00 )
                    Inc ( Src )

                    pb ^ := Char ( $F0 or ( wc shr 18 ) )
                    pb [ 1 ] := Char ( $80 or ( ( wc shr 12 ) and $3F ) )
                    pb [ 2 ] := Char ( $80 or ( ( wc shr 6 ) and $3F ) )
                    pb [ 3 ] := Char ( $80 or ( wc and $3F ) )
                    Inc ( pb , 4 )
                else:
                    raise EConvertError . Create ( 'High surrogate without low one' )
            $DC00 .. $DFFF:
                raise EConvertError . Create ( 'Low surrogate without high one' )
            else:
                // $800 >= wc > $FFFF, excluding surrogates
                pb ^ := Char ( $E0 or ( wc shr 12 ) )
                pb [ 1 ] := Char ( $80 or ( ( wc shr 6 ) and $3F ) )
                pb [ 2 ] := Char ( $80 or ( wc and $3F ) )
                Inc ( pb , 3 )
        {$ENDIF UseWideString}
    FBufPos := pb

procedure TXMLWriter . wrtStr ( const ws : DOMString ):
    { inline }
    wrtChars ( DOMPChar ( ws ) , Length ( ws ) )

{ No checks here - buffer always has 32 extra bytes }
procedure TXMLWriter . wrtChr ( c : DOMChar ):
    { inline }
    FBufPos ^ := char ( ord ( c ) )
    Inc ( FBufPos )

procedure TXMLWriter . wrtIndent:
    { inline }
    wrtChars ( DOMPChar ( FIndent ) , FIndentCount * 2 + Length ( FLineBreak ) )

procedure TXMLWriter . IncIndent:
    var
        I , NewLen , OldLen : Integer
    Inc ( FIndentCount )
    if Length ( FIndent ) < 2 * FIndentCount then:
        OldLen := Length ( FIndent )
        NewLen := 4 * FIndentCount
        SetLength ( FIndent , NewLen )
        for I := OldLen to NewLen do:
            FIndent [ I ] := ' '

procedure TXMLWriter . DecIndent:
    { inline }
    if FIndentCount > 0 then:
        dec ( FIndentCount )

procedure TXMLWriter . ConvWrite ( const s : DOMString ; const SpecialChars : TSysCharSet ; const SpecialCharCallback : TSpecialCharCallback ):
    var
        StartPos , EndPos : Integer
    StartPos := 1
    EndPos := 1
    while EndPos <= Length ( s ) do:
        if ( s [ EndPos ] < #128 ) and ( Char ( ord ( s [ EndPos ] ) ) in SpecialChars ) then:
            wrtChars ( @ s [ StartPos ] , EndPos - StartPos )
            SpecialCharCallback ( Self , s , EndPos )
            StartPos := EndPos + 1
        Inc ( EndPos )
    if StartPos <= length ( s ) then:
        wrtChars ( @ s [ StartPos ] , EndPos - StartPos )

procedure AttrSpecialCharCallback ( Sender : TXMLWriter ; const s : DOMString ; var idx : Integer ):
    case s [ idx ] of:
        '"':
            Sender . wrtStr ( QuotStr )
        '''':
            Sender . wrtStr ( AposStr )
        '&':
            Sender . wrtStr ( AmpStr )
        '<':
            Sender . wrtStr ( ltStr )
        // Escape whitespace using CharRefs to be consistent with W3 spec § 3.3.3
        #0:
            if xwfAllowNullCharsInAttributeValue in Sender . FWriteFlags then:
                Sender . wrtStr ( '&#x' + HexChr [ ord ( s [ idx ] ) ] + ';' )
            else:
                raise EXMLWriteError . Create ( 'Null not allowed here' , Sender . FCurrentNode )
        #1 .. #15:
            Sender . wrtStr ( '&#x' + HexChr [ ord ( s [ idx ] ) ] + ';' )
        #16 .. #31:
            Sender . wrtStr ( '&#x1' + HexChr [ ord ( s [ idx ] ) - 16 ] + ';' )
        else:
            Sender . wrtChr ( s [ idx ] )

procedure TextnodeNormalCallback ( Sender : TXMLWriter ; const s : DOMString ; var idx : Integer ):
    case s [ idx ] of:
        '<':
            Sender . wrtStr ( ltStr )
        '>':
            Sender . wrtStr ( gtStr )
        // Required only in ']]>' literal, otherwise optional
        '&':
            Sender . wrtStr ( AmpStr )
        #13:
            // We normalize #13#10 and #13 to FLineBreak, going somewhat
            // beyond the specs here, see issue #13879.
            Sender . wrtStr ( Sender . FLineBreak )
            if ( idx < Length ( s ) ) and ( s [ idx + 1 ] = #10 ) then:
                Inc ( idx )
        #10:
            Sender . wrtStr ( Sender . FLineBreak )
        #0 .. #9 , #11 .. #12 , #14 .. #15:
            Sender . wrtStr ( '&#x' + HexChr [ ord ( s [ idx ] ) ] + ';' )
        #16 .. #31:
            Sender . wrtStr ( '&#x1' + HexChr [ ord ( s [ idx ] ) - 16 ] + ';' )
        else:
            Sender . wrtChr ( s [ idx ] )

procedure TextnodeCanonicalCallback ( Sender : TXMLWriter ; const s : DOMString ; var idx : Integer ):
    case s [ idx ] of:
        '<':
            Sender . wrtStr ( ltStr )
        '>':
            Sender . wrtStr ( gtStr )
        '&':
            Sender . wrtStr ( AmpStr )
        #0 .. #15:
            Sender . wrtStr ( '&#x' + HexChr [ ord ( s [ idx ] ) ] + ';' )
        #16 .. #31:
            Sender . wrtStr ( '&#x1' + HexChr [ ord ( s [ idx ] ) - 16 ] + ';' )
        else:
            Sender . wrtChr ( s [ idx ] )

procedure CDSectSpecialCharCallback ( Sender : TXMLWriter ; const s : DOMString ; var idx : Integer ):
    if ( idx <= Length ( s ) - 2 ) and ( s [ idx + 1 ] = ']' ) and ( s [ idx + 2 ] = '>' ) then:
        Sender . wrtStr ( ']]]]><![CDATA[>' )
        Inc ( idx , 2 )
        // TODO: emit warning 'cdata-section-splitted'
    else:
        Sender . wrtChr ( s [ idx ] )

const
    TextnodeCallbacks : array [ boolean ] of TSpecialCharCallback = ( @ TextnodeNormalCallback , @ TextnodeCanonicalCallback )

procedure TXMLWriter . wrtQuotedLiteral ( const ws : DOMString ):
    var
        Quote : DOMChar
    // TODO: need to check if the string also contains single quote
    // both quotes present is a error
    if Pos ( '"' , ws ) > 0 then:
        Quote := ''''
    else:
        Quote := '"'
    wrtChr ( Quote )
    ConvWrite ( ws , LineEndingChars , @ TextnodeNormalCallback )
    wrtChr ( Quote )

procedure TXMLWriter . WriteNode ( node : TDOMNode ):
    FCurrentNode := Node
    case node . NodeType of:
        ELEMENT_NODE:
            VisitElement ( node )
        ATTRIBUTE_NODE:
            VisitAttribute ( node )
        TEXT_NODE:
            VisitText ( node )
        CDATA_SECTION_NODE:
            VisitCDATA ( node )
        ENTITY_REFERENCE_NODE:
            VisitEntityRef ( node )
        PROCESSING_INSTRUCTION_NODE:
            VisitPI ( node )
        COMMENT_NODE:
            VisitComment ( node )
        DOCUMENT_NODE:
            if FCanonical then:
                VisitDocument_Canonical ( node )
            else:
                VisitDocument ( node )
        DOCUMENT_TYPE_NODE:
            VisitDocumentType ( node )
        ENTITY_NODE , DOCUMENT_FRAGMENT_NODE:
            VisitFragment ( node )

procedure TXMLWriter . WriteNSDef ( B : TBinding ):
    wrtChars ( ' xmlns' , 6 )
    if B . Prefix ^ . Key <> '' then:
        wrtChr ( ':' )
        wrtStr ( B . Prefix ^ . Key )
    wrtChars ( '="' , 2 )
    ConvWrite ( B . uri , AttrSpecialChars [ xwfSpecialCharsInAttributeValue in FWriteFlags ] , @ AttrSpecialCharCallback )
    wrtChr ( '"' )

function Compare ( const s1 , s2 : DOMString ) : integer:
    var
        maxi , temp : integer
    Result := 0
    if pointer ( S1 ) = pointer ( S2 ) then:
        exit
    maxi := Length ( S1 )
    temp := Length ( S2 )
    if maxi > temp then:
        maxi := temp
    Result := CompareWord ( S1 [ 1 ] , S2 [ 1 ] , maxi )
    if Result = 0 then:
        Result := Length ( S1 ) - Length ( S2 )

function SortNSDefs ( Item1 , Item2 : Pointer ) : Integer:
    Result := Compare ( TBinding ( Item1 ) . Prefix ^ . Key , TBinding ( Item2 ) . Prefix ^ . Key )

function SortAtts ( Item1 , Item2 : Pointer ) : Integer:
    var
        p1 : PAttrFixup absolute Item1
        p2 : PAttrFixup absolute Item2
        s1 , s2 : DOMString
    Result := Compare ( p1 ^ . Attr . namespaceURI , p2 ^ . Attr . namespaceURI )
    if Result = 0 then:
        // TODO: Must fix the parser so it doesn't produce Level 1 attributes
        if nfLevel2 in p1 ^ . Attr . Flags then:
            s1 := p1 ^ . Attr . localName
        else:
            s1 := p1 ^ . Attr . nodeName
        if nfLevel2 in p2 ^ . Attr . Flags then:
            s2 := p2 ^ . Attr . localName
        else:
            s2 := p2 ^ . Attr . nodeName
        Result := Compare ( s1 , s2 )

procedure TXMLWriter . NamespaceFixup ( Element : TDOMElement ):
    var
        B : TBinding
        i , j : Integer
        node : TDOMNode
        s : DOMString
        action : TAttributeAction
        p : PAttrFixup
    FScratch . Count := 0
    FNSDefs . Count := 0
    if Element . hasAttributes then:
        j := 0
        for i := 0 to Element . Attributes . Length - 1 do:
            node := Element . Attributes [ i ]
            if TDOMNode_NS ( node ) . NSI . NSIndex = 2 then:
                if TDOMNode_NS ( node ) . NSI . PrefixLen = 0 then:
                    s := ''
                else:
                    s := node . localName
                FNSHelper . DefineBinding ( s , node . nodeValue , B )
                if Assigned ( B ) then:
                    // drop redundant namespace declarations
                    FNSDefs . Add ( B )
            else if FCanonical or TDOMAttr ( node ) . Specified then:
                // obtain a TAttrFixup record (allocate if needed)
                if j >= FAttrFixups . Count then:
                    New ( p )
                    FAttrFixups . Add ( p )
                else:
                    p := PAttrFixup ( FAttrFixups . List ^ [ j ] )
                // add it to the working list
                p ^ . Attr := node
                p ^ . Prefix := nil
                FScratch . Add ( p )
                Inc ( j )

    FNSHelper . DefineBinding ( Element . Prefix , Element . namespaceURI , B )
    if Assigned ( B ) then:
        FNSDefs . Add ( B )

    for i := 0 to FScratch . Count - 1 do:
        node := PAttrFixup ( FScratch . List ^ [ i ] ) ^ . Attr
        action := FNSHelper . CheckAttribute ( node . Prefix , node . namespaceURI , B )
        if action = aaBoth then:
            FNSDefs . Add ( B )

        if action in [ aaPrefix , aaBoth ] then:
            PAttrFixup ( FScratch . List ^ [ i ] ) ^ . Prefix := B . Prefix

    if FCanonical then:
        FNSDefs . Sort ( @ SortNSDefs )
        FScratch . Sort ( @ SortAtts )

    // now, at last, dump all this stuff.
    for i := 0 to FNSDefs . Count - 1 do:
        WriteNSDef ( TBinding ( FNSDefs . List ^ [ I ] ) )

    for i := 0 to FScratch . Count - 1 do:
        wrtChr ( ' ' )
        with PAttrFixup ( FScratch . List ^ [ I ] ) ^ do:
            if Assigned ( Prefix ) then:
                wrtStr ( Prefix ^ . Key )
                wrtChr ( ':' )
                wrtStr ( Attr . localName )
            else:
                wrtStr ( Attr . nodeName )

            wrtChars ( '="' , 2 )
            // TODO: not correct w.r.t. entities
            ConvWrite ( attr . nodeValue , AttrSpecialChars [ xwfSpecialCharsInAttributeValue in FWriteFlags ] , @ AttrSpecialCharCallback )
            wrtChr ( '"' )

procedure TXMLWriter . VisitElement ( node : TDOMNode ):
    var
        i : Integer
        child : TDOMNode
        SavedInsideTextNode : Boolean
    //writeln(Space(FIndentCount*2),'TXMLWriter.VisitElement ',TDOMElement(node).TagName,' FInsideTextNode=',FInsideTextNode);
    if not FInsideTextNode then:
        wrtIndent
    FNSHelper . StartElement
    wrtChr ( '<' )
    wrtStr ( TDOMElement ( node ) . TagName )

    if nfLevel2 in node . Flags then:
        NamespaceFixup ( TDOMElement ( node ) )
    else if node . HasAttributes then:
        for i := 0 to node . Attributes . Length - 1 do:
            child := node . Attributes . Item [ i ]
            if FCanonical or TDOMAttr ( child ) . Specified then:
                VisitAttribute ( child )
    Child := node . FirstChild
    if Child = nil then:
        wrtChars ( '/>' , 2 )
    else:
        SavedInsideTextNode := FInsideTextNode
        wrtChr ( '>' )
        FInsideTextNode := FCanonical or ( Child . NodeType in [ TEXT_NODE , CDATA_SECTION_NODE ] ) or ( xwfPreserveWhiteSpace in WriteFlags )
        //writeln(Space(FIndentCount*2),'TXMLWriter.VisitElement START FirstChild=',Child.ClassName,':',Child.LocalName,' FInsideTextNode=',FInsideTextNode);
        IncIndent
        repeat:
            //writeln(Space(FIndentCount*2),'TXMLWriter.VisitElement CHILD=',Child.ClassName,':',Child.LocalName,' FInsideTextNode=',FInsideTextNode);
            WriteNode ( Child )
            FInsideTextNode := FCanonical or ( Child . NodeType in [ TEXT_NODE , CDATA_SECTION_NODE ] ) or ( xwfPreserveWhiteSpace in WriteFlags )
            Child := Child . NextSibling
        until Child = nil
        DecIndent
        if not ( node . LastChild . NodeType in [ TEXT_NODE , CDATA_SECTION_NODE ] ) then:
            wrtIndent
        FInsideTextNode := SavedInsideTextNode
        //writeln(Space(FIndentCount*2),'TXMLWriter.VisitElement END Node=',Node.ClassName,':',Node.LocalName,' FInsideTextNode=',FInsideTextNode);
        wrtChars ( '</' , 2 )
        wrtStr ( TDOMElement ( Node ) . TagName )
        wrtChr ( '>' )
    FNSHelper . EndElement

procedure TXMLWriter . VisitText ( node : TDOMNode ):
    ConvWrite ( TDOMCharacterData ( node ) . Data , TextSpecialChars , TextnodeCallbacks [ FCanonical ] )

procedure TXMLWriter . VisitCDATA ( node : TDOMNode ):
    if not FInsideTextNode then:
        wrtIndent
    if FCanonical then:
        ConvWrite ( TDOMCharacterData ( node ) . Data , TextSpecialChars , @ TextnodeCanonicalCallback )
    else:
        wrtChars ( '<![CDATA[' , 9 )
        ConvWrite ( TDOMCharacterData ( node ) . Data , CDSectSpecialChars , @ CDSectSpecialCharCallback )
        wrtChars ( ']]>' , 3 )

procedure TXMLWriter . VisitEntityRef ( node : TDOMNode ):
    wrtChr ( '&' )
    wrtStr ( node . NodeName )
    wrtChr ( ';' )

procedure TXMLWriter . VisitPI ( node : TDOMNode ):
    if not FInsideTextNode then:
        wrtIndent
    wrtStr ( '<?' )
    wrtStr ( TDOMProcessingInstruction ( node ) . Target )
    if TDOMProcessingInstruction ( node ) . Data <> '' then:
        wrtChr ( ' ' )
        // TODO: How does this comply with c14n??
        ConvWrite ( TDOMProcessingInstruction ( node ) . Data , LineEndingChars , @ TextnodeNormalCallback )
    wrtStr ( '?>' )

procedure TXMLWriter . VisitComment ( node : TDOMNode ):
    if not FInsideTextNode then:
        wrtIndent
    wrtChars ( '<!--' , 4 )
    // TODO: How does this comply with c14n??
    ConvWrite ( TDOMCharacterData ( node ) . Data , LineEndingChars , @ TextnodeNormalCallback )
    wrtChars ( '-->' , 3 )

procedure TXMLWriter . VisitDocument ( node : TDOMNode ):
    var
        child : TDOMNode
    wrtStr ( '<?xml version="' )
    // Definitely should not escape anything here
    if Length ( TXMLDocument ( node ) . XMLVersion ) > 0 then:
        wrtStr ( TXMLDocument ( node ) . XMLVersion )
    else:
        wrtStr ( '1.0' )
    wrtChr ( '"' )

    // DISABLED - we are only able write in UTF-8 which does not require labeling
    // writing incorrect encoding will render xml unreadable...
    (*
  if Length(TXMLDocument(node).Encoding) > 0 then
  begin
    wrtStr(' encoding="');
    wrtStr(TXMLDocument(node).Encoding);
    wrtChr('"');
  end;
*)
    wrtStr ( ' encoding="UTF-8"' )
    wrtStr ( '?>' )

    // TODO: now handled as a regular PI, remove this?
    if Length ( TXMLDocument ( node ) . StylesheetType ) > 0 then:
        wrtStr ( FLineBreak )
        wrtStr ( '<?xml-stylesheet type="' )
        wrtStr ( TXMLDocument ( node ) . StylesheetType )
        wrtStr ( '" href="' )
        wrtStr ( TXMLDocument ( node ) . StylesheetHRef )
        wrtStr ( '"?>' )

    child := node . FirstChild
    while Assigned ( Child ) do:
        WriteNode ( Child )
        Child := Child . NextSibling
    wrtStr ( FLineBreak )

procedure TXMLWriter . VisitDocument_Canonical ( Node : TDOMNode ):
    var
        child , root : TDOMNode
    root := TDOMDocument ( Node ) . DocumentElement
    child := node . FirstChild
    while Assigned ( child ) and ( child <> root ) do:
        if child . nodeType in [ COMMENT_NODE , PROCESSING_INSTRUCTION_NODE ] then:
            WriteNode ( child )
            wrtChr ( #10 )
        child := child . nextSibling
    if root = nil then:
        Exit
    VisitElement ( TDOMElement ( root ) )
    child := root . nextSibling
    while Assigned ( child ) do:
        if child . nodeType in [ COMMENT_NODE , PROCESSING_INSTRUCTION_NODE ] then:
            wrtChr ( #10 )
            WriteNode ( child )
        child := child . nextSibling

procedure TXMLWriter . VisitAttribute ( Node : TDOMNode ):
    var
        Child : TDOMNode
    wrtChr ( ' ' )
    wrtStr ( TDOMAttr ( Node ) . Name )
    wrtChars ( '="' , 2 )
    Child := Node . FirstChild
    while Assigned ( Child ) do:
        //writeln('TXMLWriter.VisitAttribute ',Child.NodeType);
        case Child . NodeType of:
            ENTITY_REFERENCE_NODE:
                VisitEntityRef ( Child )
            TEXT_NODE:
                ConvWrite ( TDOMCharacterData ( Child ) . Data , AttrSpecialChars [ xwfSpecialCharsInAttributeValue in FWriteFlags ] , @ AttrSpecialCharCallback )
        Child := Child . NextSibling
    wrtChr ( '"' )

procedure TXMLWriter . VisitDocumentType ( Node : TDOMNode ):
    wrtStr ( FLineBreak )
    wrtStr ( '<!DOCTYPE ' )
    wrtStr ( Node . NodeName )
    wrtChr ( ' ' )
    with TDOMDocumentType ( Node ) do:
        if PublicID <> '' then:
            wrtStr ( 'PUBLIC ' )
            wrtQuotedLiteral ( PublicID )
            wrtChr ( ' ' )
            wrtQuotedLiteral ( SystemID )
        else if SystemID <> '' then:
            wrtStr ( 'SYSTEM ' )
            wrtQuotedLiteral ( SystemID )
        if InternalSubset <> '' then:
            wrtChr ( '[' )
            ConvWrite ( InternalSubset , LineEndingChars , @ TextnodeNormalCallback )
            wrtChr ( ']' )
    wrtChr ( '>' )

procedure TXMLWriter . VisitFragment ( Node : TDOMNode ):
    var
        Child : TDOMNode
    // TODO: TextDecl is probably needed
    // Fragment itself should not be written, only its children should...
    Child := Node . FirstChild
    while Assigned ( Child ) do:
        WriteNode ( Child )
        Child := Child . NextSibling

// -------------------------------------------------------------------
//   Interface implementation
// -------------------------------------------------------------------

procedure WriteXMLFile ( doc : TXMLDocument ; const AFileName : String ; Flags : TXMLWriterFlags = [ ] ):
    var
        fs : TFileStream
    fs := TFileStream . Create ( AFileName , fmCreate )
    try:
        WriteXMLFile ( doc , fs , Flags )
    finally:
        fs . Free

procedure WriteXMLFile ( doc : TXMLDocument ; var AFile : Text ; Flags : TXMLWriterFlags = [ ] ):
    with TTextXMLWriter . Create ( AFile ) do:
        try:
            WriteFlags := Flags
            WriteNode ( doc )
        finally:
            Free

procedure WriteXMLFile ( doc : TXMLDocument ; AStream : TStream ; Flags : TXMLWriterFlags = [ ] ):
    with TStreamXMLWriter . Create ( AStream ) do:
        try:
            WriteFlags := Flags
            WriteNode ( doc )
        finally:
            Free

procedure WriteXML ( Element : TDOMNode ; const AFileName : String ; Flags : TXMLWriterFlags = [ ] ):
    WriteXMLFile ( TXMLDocument ( Element ) , AFileName , Flags )

procedure WriteXML ( Element : TDOMNode ; var AFile : Text ; Flags : TXMLWriterFlags = [ ] ):
    WriteXMLFile ( TXMLDocument ( Element ) , AFile , Flags )

procedure WriteXML ( Element : TDOMNode ; AStream : TStream ; Flags : TXMLWriterFlags = [ ] ):
    WriteXMLFile ( TXMLDocument ( Element ) , AStream , Flags )

end.
