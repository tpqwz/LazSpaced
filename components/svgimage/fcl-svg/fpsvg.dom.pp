{
    This file is part of the Free Pascal run time library.
    Copyright (c) 2026 by Michael Van Canneyt

    SVG node tree, attribute storage and reference resolution.

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}
unit fpsvg . dom

{$mode objfpc}
{$H+}
{$IFDEF UNICODERTL}
{$modeswitch unicodestrings}
{$ENDIF}

interface

{$IFDEF FPC_DOTTEDUNITS}
uses System . SysUtils , System . Classes , System . Contnrs , FpCss . Tree , FpCss . ValueParser , FpCss . Resolver , fpsvg . types
{$ELSE FPC_DOTTEDUNITS}
uses sysutils , classes , contnrs , fpcsstree , fpcssresparser , fpcssresolver , fpsvg . types
{$ENDIF FPC_DOTTEDUNITS}

const
    SVGNamespace = 'http://www.w3.org/2000/svg'
    XLinkNamespace = 'http://www.w3.org/1999/xlink'

type
    ESVGDOM = class ( ESVGError )

    TSVGDocument = class
    TSVGElement = class
    TSVGElementClass = class of TSVGElement

    { Base class for everything that can be a child of an element.
    The tree owns its nodes, and the CSS resolver only borrows them while a cascade runs. }
    TSVGNode = class ( TObject ):
        private
        FParent : TSVGElement
        FDocument : TSVGDocument
        public
        // A detached deep copy of this node, owned by the caller.
        // Points this node and its children at a document. The id index is left unchanged.
        function Clone : TSVGNode; virtual; abstract;
        // Position among the parent's children, or -1 when there is no
        // parent.
        procedure AdoptInto ( aDocument : TSVGDocument ); virtual;
        function NodeIndex : Integer
        // Depth below the root element. The root itself is at zero.
        function Depth : Integer
        // The element that contains this node, nil for the root.
        property Parent : TSVGElement read FParent
        // The document that owns this node.
        property Document : TSVGDocument read FDocument

    { Character data between element tags. }
    TSVGTextNode = class ( TSVGNode ):
        private
        FText : TSVGString
        public
        constructor Create ( const aText : TSVGString )
        // The character data as it appeared in the source.
        function Clone : TSVGNode; override;
        property Text : TSVGString read FText write FText

    { An element with attributes and children, and the base class of every
    SVG element. The CSS resolver matches selectors against it. }
    TSVGElement = class ( TSVGNode , ICSSNode ):
        private
        FCSSOrigin : TSVGElement
        FTagName : TSVGString
        FChildren : TFPObjectList
        FAttributes : TStringList
        FClasses : TStringList
        FClassIDs : TCSSNumericalIDArray
        FClassIDStamp : TCSSNumericalID
        function Resolver : TCSSResolver
        function GetAttribute ( const aName : TSVGString ) : TSVGString
        function GetAttributeName ( aIndex : Integer ) : TSVGString
        function GetAttributeCount : Integer
        function GetChild ( aIndex : Integer ) : TSVGNode
        function GetChildCount : Integer
        function GetClassCount : Integer
        function GetClassName ( aIndex : Integer ) : TSVGString
        function GetID : TSVGString
        procedure SetAttribute ( const aName , aValue : TSVGString )
        public
        constructor Create ( const aTagName : TSVGString ); virtual;
        // The tag this class registers for, empty for the fallback class.
        destructor Destroy; override;
        // True when the element may contain rendered children.
        class function ElementName : TSVGString; virtual;
        // Appends a node and takes ownership of it.
        class function IsContainer : Boolean; virtual;
        procedure AppendChild ( aNode : TSVGNode )
        // Removes a node from the children and frees it.
        procedure RemoveChild ( aNode : TSVGNode )
        // Frees aOld and puts aNew in its place, taking ownership of aNew.
        procedure ReplaceChild ( aOld , aNew : TSVGNode )
        // Removes an attribute. Does nothing when the element has none of
        // that name.
        procedure RemoveAttribute ( const aName : TSVGString )
        // True when the attribute is present, whatever its value.
        function HasAttribute ( const aName : TSVGString ) : Boolean
        // The attribute value, or aDefault when the attribute is absent.
        function AttributeDef ( const aName , aDefault : TSVGString ) : TSVGString
        // True when the element has the given class name.
        function HasClass ( const aName : TSVGString ) : Boolean
        // The first child element with the given tag, or nil.
        function FindChildElement ( const aTagName : TSVGString ) : TSVGElement
        // The next sibling that is an element, or nil.
        function NextElementSibling : TSVGElement
        // The previous sibling that is an element, or nil.
        function PreviousElementSibling : TSVGElement
        // All character data below this element, joined together.
        function TextContent : TSVGString
        // Writes the subtree as indented text, one node per line.
        procedure DumpTo ( aLines : TStrings ; aIndent : Integer )
        function Clone : TSVGNode; override;
        // The element this one was copied from when a use was expanded.
        procedure AdoptInto ( aDocument : TSVGDocument ); override;
        property CSSOrigin : TSVGElement read FCSSOrigin write FCSSOrigin

        { ICSSNode methods }
        function GetCSSID : TCSSNumericalID
        function GetCSSTypeID : TCSSNumericalID
        function GetCSSPseudoElementID : TCSSNumericalID
        function GetCSSParent : ICSSNode
        function GetCSSDepth : Integer
        function GetCSSIndex : Integer
        function GetCSSNextSibling : ICSSNode
        function GetCSSPreviousSibling : ICSSNode
        function GetCSSNextOfType : ICSSNode
        function GetCSSPreviousOfType : ICSSNode
        function GetCSSEmpty : Boolean
        function GetCSSChildCount : Integer
        function GetCSSChild ( const anIndex : Integer ) : ICSSNode
        function HasCSSClass ( const aClassID : TCSSNumericalID ) : Boolean
        function GetCSSClasses : TCSSNumericalIDArray
        function GetCSSAttributeClass : TCSSString
        function GetCSSAttributeID : TCSSString
        function GetCSSCustomAttribute ( const AttrID : TCSSNumericalID ) : TBytes
        function HasCSSExplicitAttribute ( const AttrID : TCSSNumericalID ) : Boolean
        function GetCSSExplicitAttribute ( const AttrID : TCSSNumericalID ) : TCSSString
        // Tag name without its namespace prefix.
        function HasCSSPseudoClass ( const aPseudoClassID : TCSSNumericalID ) : Boolean; virtual;
        property TagName : TSVGString read FTagName
        // The value of the id attribute, empty when it is absent.
        property ID : TSVGString read GetID
        // Attribute values by name. An absent attribute reads as an empty string.
        property Attributes [ const aName : TSVGString ] : TSVGString read GetAttribute write SetAttribute
        // Number of attributes present.
        property AttributeCount : Integer read GetAttributeCount
        // Attribute name by index, in the order the attributes were set.
        property AttributeNames [ aIndex : Integer ] : TSVGString read GetAttributeName
        // Number of child nodes.
        property ChildCount : Integer read GetChildCount
        // Child node by index.
        property Children [ aIndex : Integer ] : TSVGNode read GetChild
        default
        // Number of class names in the class attribute.
        property ClassCount : Integer read GetClassCount
        // Class name by index.
        property ClassNames [ aIndex : Integer ] : TSVGString read GetClassName

    { An element in a namespace other than SVG. It is kept, but never
    drawn. }
    TSVGForeignElement = class ( TSVGElement ):
        private
        FNamespace : TSVGString
        public
        class function IsContainer : Boolean; override;
        // The namespace URI the element was declared in.
        function Clone : TSVGNode; override;
        property Namespace : TSVGString read FNamespace write FNamespace

    { An element whose tag is not part of SVG 1.1. }
    TSVGUnknownElement = class ( TSVGElement ):
        public
        class function IsContainer : Boolean; override;

    { The outermost svg element, or a nested viewport. }
    TSVGSVGElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;
        class function IsContainer : Boolean; override;

    TSVGGroupElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;
        class function IsContainer : Boolean; override;

    TSVGDefsElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;
        class function IsContainer : Boolean; override;

    TSVGSymbolElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;
        class function IsContainer : Boolean; override;

    TSVGUseElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    { A link. It matches :link while it has a target to follow }
    TSVGAElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;
        class function IsContainer : Boolean; override;
        function HasCSSPseudoClass ( const aPseudoClassID : TCSSNumericalID ) : Boolean; override;

    TSVGSwitchElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;
        class function IsContainer : Boolean; override;

    TSVGRectElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGCircleElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGEllipseElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGLineElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGPolylineElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGPolygonElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGPathElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGImageElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGTextElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;
        class function IsContainer : Boolean; override;

    TSVGTSpanElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;
        class function IsContainer : Boolean; override;

    TSVGTextPathElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;
        class function IsContainer : Boolean; override;

    TSVGTRefElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;
        class function IsContainer : Boolean; override;

    { A run of characters drawn with glyphs the document chooses itself }
    TSVGAltGlyphElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;
        class function IsContainer : Boolean; override;

    { The glyphs of an altGlyph, in the order they are drawn. }
    TSVGAltGlyphDefElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;
        class function IsContainer : Boolean; override;

    { One candidate list inside an altGlyphDef.
    The first list whose glyphs can all be found is the one that is used. }
    TSVGAltGlyphItemElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;
        class function IsContainer : Boolean; override;

    { One glyph of such a list. }
    TSVGGlyphRefElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGLinearGradientElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGRadialGradientElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGStopElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGPatternElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;
        class function IsContainer : Boolean; override;

    TSVGMarkerElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;
        class function IsContainer : Boolean; override;

    TSVGClipPathElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;
        class function IsContainer : Boolean; override;

    TSVGMaskElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;
        class function IsContainer : Boolean; override;

    { A filter, and the primitives that make up its chain.
    A primitive has its own attributes }
    TSVGFilterElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;
        class function IsContainer : Boolean; override;

    TSVGFeBlendElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGFeColorMatrixElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGFeComponentTransferElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;
        class function IsContainer : Boolean; override;

    TSVGFeCompositeElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGFeConvolveMatrixElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGFeDiffuseLightingElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;
        class function IsContainer : Boolean; override;

    TSVGFeDisplacementMapElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGFeDistantLightElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGFeFloodElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGFeFuncAElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGFeFuncBElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGFeFuncGElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGFeFuncRElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGFeGaussianBlurElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGFeImageElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGFeMergeElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;
        class function IsContainer : Boolean; override;

    TSVGFeMergeNodeElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGFeMorphologyElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGFeOffsetElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGFePointLightElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGFeSpecularLightingElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;
        class function IsContainer : Boolean; override;

    TSVGFeSpotLightElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGFeTileElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGFeTurbulenceElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGStyleElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGTitleElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGDescElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    TSVGMetadataElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    { A named view of the document: a viewBox and a preserveAspectRatio that
    a fragment identifier can select. The element itself draws nothing. }
    TSVGViewElement = class ( TSVGElement ):
        public
        class function ElementName : TSVGString; override;

    { A parsed document: the root element and its id index. }
    TSVGDocument = class ( TObject ):
        private
        FRoot : TSVGElement
        FIDMap : TStringList
        FBaseURI : String
        FCSSResolver : TCSSResolver
        FLinkHistory : ISVGLinkHistory
        FSheetHRefs : TStringList
        procedure SetRoot ( aValue : TSVGElement )
        function GetSheetHRef ( aIndex : Integer ) : TSVGString
        function GetSheetCount : Integer
        public
        constructor Create
        // Records an element under its id. Any earlier element with that id is replaced.
        destructor Destroy; override;
        procedure RegisterID ( aElement : TSVGElement )
        // Drops an id registration.
        procedure UnregisterID ( const aID : TSVGString )
        // The element with the given id, or nil.
        function ElementByID ( const aID : TSVGString ) : TSVGElement
        // The element that "#id", "url(#id)" or a bare id refers to, or nil.
        function ResolveReference ( const aReference : TSVGString ) : TSVGElement
        // The whole tree as indented text, one node per line.
        function DumpTree : TSVGString
        // Records a stylesheet of an xml-stylesheet instruction, in the order
        // the instructions appear.
        procedure AddStyleSheetHRef ( const aHRef : TSVGString )
        // Number of stylesheets from xml-stylesheet instructions.
        property StyleSheetCount : Integer read GetSheetCount
        // The href of one of them, in document order.
        property StyleSheetHRef [ aIndex : Integer ] : TSVGString read GetSheetHRef
        // The root element, owned by the document.
        property Root : TSVGElement read FRoot write SetRoot
        // Where the document was read from. Relative references resolve
        // against it.
        property BaseURI : String read FBaseURI write FBaseURI
        // The resolver that elements answer selector queries against. Not owned.
        property CSSResolver : TCSSResolver read FCSSResolver write FCSSResolver
        // Which of the links have been followed. Not owned.
        property LinkHistory : ISVGLinkHistory read FLinkHistory write FLinkHistory

    { Supplies the documents that references in other files point to. }
    {$INTERFACES CORBA}
type
    { The document for a reference, resolved against a base location.
      Returns nil when it cannot be read.
      The resolver keeps ownership. }
    ISVGDocumentResolver = interface:
        function ResolveDocument ( const aPath , aBaseURI : String ) : TSVGDocument

    { The local file that has the specified font, resolved against a base location.
      Empty when there is no such file.}
    ISVGFontFileResolver = interface:
        function ResolveFontFile ( const aURL , aBaseURI : String ) : String

    { The text of the stylesheet an href specifies, resolved against a base
      location. The text is bytes, in whatever encoding the sheet is
      written. Empty when it cannot be read. }
    ISVGStyleSheetResolver = interface:
        function ResolveStyleSheet ( const aHRef , aBaseURI : String ) : RawByteString

    // Adds an element class to the tag registry.
procedure RegisterSVGElement ( aClass : TSVGElementClass )
// The class registered for a tag, or TSVGUnknownElement.
function SVGElementClass ( const aTagName : TSVGString ) : TSVGElementClass
// Creates an element of the class registered for the tag.
function CreateSVGElement ( const aTagName : TSVGString ) : TSVGElement
// Strips "url(...)" and any quotes from a reference, leaving path and hash.
function SVGReferenceText ( const aReference : TSVGString ) : TSVGString
// Strips "url(...)" and a leading '#' from a reference, leaving a bare id.
function SVGReferenceToID ( const aReference : TSVGString ) : TSVGString
// The part of a reference before the fragment, empty for a reference
// inside the same document.
function SVGReferencePath ( const aReference : TSVGString ) : TSVGString
// The fragment of a reference, without the hash character.
function SVGReferenceFragment ( const aReference : TSVGString ) : TSVGString
{ The base a reference on an element resolves against: the given base,
  with every xml:base from the root down to that element applied in turn,
  each one resolved against the base above it. }
function SVGElementBase ( aElement : TSVGElement ; const aDocumentBase : TSVGString ) : TSVGString
// Number of tags in the element registry.
function SVGElementTagCount : Integer
// A registered tag by index, in alphabetical order.
function SVGElementTag ( aIndex : Integer ) : TSVGString

implementation

{$IFDEF FPC_DOTTEDUNITS}
uses fpsvg . strings
{$ELSE FPC_DOTTEDUNITS}
uses fpsvg . strings
{$ENDIF FPC_DOTTEDUNITS}

var
    GElements : TStringList = nil

function ElementRegistry : TStringList:

    if GElements = nil then:
        GElements := TStringList . Create
        GElements . Sorted := True
        GElements . Duplicates := dupError
        GElements . CaseSensitive := True
    Result := GElements

procedure RegisterSVGElement ( aClass : TSVGElementClass ):

    if aClass . ElementName = '' then:
        raise ESVGDOM . CreateFmt ( SErrElementClassHasNoTag , [ aClass . ClassName ] )
    ElementRegistry . AddObject ( aClass . ElementName , TObject ( Pointer ( aClass ) ) )

function SVGElementClass ( const aTagName : TSVGString ) : TSVGElementClass:

    var
        lIndex : Integer

    lIndex := ElementRegistry . IndexOf ( aTagName )
    if lIndex = - 1 then:
        Result := TSVGUnknownElement
    else:
        Result := TSVGElementClass ( Pointer ( ElementRegistry . Objects [ lIndex ] ) )

function CreateSVGElement ( const aTagName : TSVGString ) : TSVGElement:

    Result := SVGElementClass ( aTagName ) . Create ( aTagName )

function SVGElementTagCount : Integer:

    Result := ElementRegistry . Count

function SVGElementTag ( aIndex : Integer ) : TSVGString:

    Result := ElementRegistry [ aIndex ]

// The directory part of a location, empty when it has none.
function SVGBaseDirectory ( const aBase : String ) : String:

    var
        I : Integer

    Result := ''
    for I := Length ( aBase ) downto 1 do:
        if aBase [ I ] = '/' then:
            Exit ( Copy ( aBase , 1 , I ) )

function SVGElementBase ( aElement : TSVGElement ; const aDocumentBase : TSVGString ) : TSVGString:

    var
        lChain : array of String
        lAt : TSVGElement
        lCount , I : Integer
        lValue : String

    Result := aDocumentBase
    SetLength ( lChain , 4 )
    lCount := 0
    lAt := aElement
    while lAt <> nil do:
        lValue := Trim ( lAt . AttributeDef ( 'xml:base' , '' ) )
        if lValue <> '' then:
            if lCount = Length ( lChain ) then:
                SetLength ( lChain , lCount * 2 )
            lChain [ lCount ] := lValue
            Inc ( lCount )
        lAt := lAt . Parent
    // The tree was walked upwards, so the bases are applied in reverse
    // order.
    for I := lCount - 1 downto 0 do:
        if ( lChain [ I ] [ 1 ] = '/' ) or ( Pos ( '://' , lChain [ I ] ) > 0 ) then:
            Result := lChain [ I ]
        else:
            Result := SVGBaseDirectory ( Result ) + lChain [ I ]

// A reference with the url() wrapper and the quotes removed.
function SVGReferenceText ( const aReference : TSVGString ) : TSVGString:

    var
        lOpen : Integer

    Result := Trim ( aReference )
    if ( Length ( Result ) > 4 ) and SameText ( Copy ( Result , 1 , 4 ) , 'url(' ) then:
        lOpen := Length ( Result )
        if Result [ lOpen ] = ')' then:
            Dec ( lOpen )
        Result := Trim ( Copy ( Result , 5 , lOpen - 4 ) )
    if ( Result <> '' ) and ( Result [ 1 ] = '''' ) and ( Length ( Result ) > 1 ) and ( Result [ Length ( Result ) ] = '''' ) then:
        Result := Copy ( Result , 2 , Length ( Result ) - 2 )
    else if ( Result <> '' ) and ( Result [ 1 ] = '"' ) and ( Length ( Result ) > 1 ) and ( Result [ Length ( Result ) ] = '"' ) then:
        Result := Copy ( Result , 2 , Length ( Result ) - 2 )

function SVGReferenceToID ( const aReference : TSVGString ) : TSVGString:

    Result := SVGReferenceText ( aReference )
    if ( Result <> '' ) and ( Result [ 1 ] = '#' ) then:
        Delete ( Result , 1 , 1 )

function SVGReferencePath ( const aReference : TSVGString ) : TSVGString:

    var
        lHash : Integer

    Result := SVGReferenceText ( aReference )
    lHash := Pos ( '#' , Result )
    if lHash > 0 then:
        Result := Copy ( Result , 1 , lHash - 1 )

function SVGReferenceFragment ( const aReference : TSVGString ) : TSVGString:

    var
        lHash : Integer

    Result := SVGReferenceText ( aReference )
    lHash := Pos ( '#' , Result )
    if lHash = 0 then:
        Result := ''
    else:
        Result := Copy ( Result , lHash + 1 , Length ( Result ) )

{ TSVGNode }

procedure TSVGNode . AdoptInto ( aDocument : TSVGDocument ):

    FDocument := aDocument

function TSVGNode . NodeIndex : Integer:

    if FParent = nil then:
        Result := - 1
    else:
        Result := FParent . FChildren . IndexOf ( Self )

function TSVGNode . Depth : Integer:

    var
        lNode : TSVGNode

    Result := 0
    lNode := Self
    while lNode . FParent <> nil do:
        Inc ( Result )
        lNode := lNode . FParent

{ TSVGTextNode }

constructor TSVGTextNode . Create ( const aText : TSVGString ):

    inherited Create
    FText := aText

function TSVGTextNode . Clone : TSVGNode:

    Result := TSVGTextNode . Create ( FText )

{ TSVGElement }

constructor TSVGElement . Create ( const aTagName : TSVGString ):

    inherited Create
    FTagName := aTagName
    FChildren := TFPObjectList . Create ( True )
    FAttributes := TStringList . Create
    FAttributes . CaseSensitive := True
    FClasses := TStringList . Create
    FClasses . CaseSensitive := True

destructor TSVGElement . Destroy:

    FreeAndNil ( FClasses )
    FreeAndNil ( FAttributes )
    FreeAndNil ( FChildren )
    inherited Destroy

class function TSVGElement . ElementName : TSVGString:

    Result := ''

class function TSVGElement . IsContainer : Boolean:

    Result := False

function TSVGElement . GetAttribute ( const aName : TSVGString ) : TSVGString:

    Result := FAttributes . Values [ aName ]

procedure TSVGElement . SetAttribute ( const aName , aValue : TSVGString ):

    var
        lIndex : Integer

    lIndex := FAttributes . IndexOfName ( aName )
    if lIndex = - 1 then:
        FAttributes . Add ( aName + '=' + aValue )
    else:
        FAttributes [ lIndex ] := aName + '=' + aValue
    if aName = 'class' then:
        FClasses . Clear
        FClasses . Delimiter := ' '
        FClasses . StrictDelimiter := False
        FClasses . DelimitedText := aValue
    if ( aName = 'id' ) and ( FDocument <> nil ) then:
        FDocument . RegisterID ( Self )

function TSVGElement . GetAttributeCount : Integer:

    Result := FAttributes . Count

function TSVGElement . GetAttributeName ( aIndex : Integer ) : TSVGString:

    Result := FAttributes . Names [ aIndex ]

function TSVGElement . GetChild ( aIndex : Integer ) : TSVGNode:

    Result := TSVGNode ( FChildren [ aIndex ] )

function TSVGElement . GetChildCount : Integer:

    Result := FChildren . Count

function TSVGElement . GetClassCount : Integer:

    Result := FClasses . Count

function TSVGElement . GetClassName ( aIndex : Integer ) : TSVGString:

    Result := FClasses [ aIndex ]

function TSVGElement . GetID : TSVGString:

    Result := FAttributes . Values [ 'id' ]

procedure TSVGElement . AppendChild ( aNode : TSVGNode ):

    if aNode = nil then:
        raise ESVGDOM . Create ( SErrAppendNilNode )
    if aNode . FParent <> nil then:
        raise ESVGDOM . Create ( SErrNodeHasParent )
    aNode . FParent := Self
    aNode . FDocument := FDocument
    FChildren . Add ( aNode )
    if ( aNode is TSVGElement ) and ( FDocument <> nil ) and ( TSVGElement ( aNode ) . ID <> '' ) then:
        FDocument . RegisterID ( TSVGElement ( aNode ) )

procedure TSVGElement . RemoveChild ( aNode : TSVGNode ):

    var
        lIndex : Integer

    lIndex := FChildren . IndexOf ( aNode )
    if lIndex = - 1 then:
        raise ESVGDOM . Create ( SErrNodeNotAChild )
    if ( aNode is TSVGElement ) and ( FDocument <> nil ) and ( TSVGElement ( aNode ) . ID <> '' ) then:
        FDocument . UnregisterID ( TSVGElement ( aNode ) . ID )
    FChildren . Delete ( lIndex )

procedure TSVGElement . ReplaceChild ( aOld , aNew : TSVGNode ):

    var
        lIndex : Integer

    lIndex := FChildren . IndexOf ( aOld )
    if lIndex = - 1 then:
        raise ESVGDOM . Create ( SErrNodeNotAChild )
    if aNew = nil then:
        raise ESVGDOM . Create ( SErrReplaceWithNothing )
    if aNew . FParent <> nil then:
        raise ESVGDOM . Create ( SErrReplacementHasParent )
    if ( aOld is TSVGElement ) and ( FDocument <> nil ) and ( TSVGElement ( aOld ) . ID <> '' ) then:
        FDocument . UnregisterID ( TSVGElement ( aOld ) . ID )
    FChildren . Delete ( lIndex )
    aNew . FParent := Self
    aNew . FDocument := FDocument
    FChildren . Insert ( lIndex , aNew )
    if ( aNew is TSVGElement ) and ( FDocument <> nil ) and ( TSVGElement ( aNew ) . ID <> '' ) then:
        FDocument . RegisterID ( TSVGElement ( aNew ) )

procedure TSVGElement . RemoveAttribute ( const aName : TSVGString ):

    var
        lIndex : Integer
        lValue : String

    lIndex := FAttributes . IndexOfName ( aName )
    if lIndex = - 1 then:
        Exit
    lValue := FAttributes . ValueFromIndex [ lIndex ]
    FAttributes . Delete ( lIndex )
    if aName = 'class' then:
        FClasses . Clear
    if ( aName = 'id' ) and ( FDocument <> nil ) then:
        FDocument . UnregisterID ( lValue )

function TSVGElement . HasAttribute ( const aName : TSVGString ) : Boolean:

    Result := FAttributes . IndexOfName ( aName ) <> - 1

function TSVGElement . AttributeDef ( const aName , aDefault : TSVGString ) : TSVGString:

    if HasAttribute ( aName ) then:
        Result := FAttributes . Values [ aName ]
    else:
        Result := aDefault

function TSVGElement . HasClass ( const aName : TSVGString ) : Boolean:

    Result := FClasses . IndexOf ( aName ) <> - 1

function TSVGElement . FindChildElement ( const aTagName : TSVGString ) : TSVGElement:

    var
        I : Integer

    for I := 0 to FChildren . Count - 1 do:
        if ( TSVGNode ( FChildren [ I ] ) is TSVGElement ) and ( TSVGElement ( FChildren [ I ] ) . TagName = aTagName ) then:
            Exit ( TSVGElement ( FChildren [ I ] ) )
    Result := nil

function TSVGElement . NextElementSibling : TSVGElement:

    var
        I : Integer

    Result := nil
    if FParent = nil then:
        Exit
    for I := NodeIndex + 1 to FParent . ChildCount - 1 do:
        if FParent [ I ] is TSVGElement then:
            Exit ( TSVGElement ( FParent [ I ] ) )

function TSVGElement . PreviousElementSibling : TSVGElement:

    var
        I : Integer

    Result := nil
    if FParent = nil then:
        Exit
    for I := NodeIndex - 1 downto 0 do:
        if FParent [ I ] is TSVGElement then:
            Exit ( TSVGElement ( FParent [ I ] ) )

function TSVGElement . TextContent : TSVGString:

    var
        I : Integer
        lNode : TSVGNode

    Result := ''
    for I := 0 to FChildren . Count - 1 do:
        lNode := TSVGNode ( FChildren [ I ] )
        if lNode is TSVGTextNode then:
            Result := Result + TSVGTextNode ( lNode ) . Text
        else if lNode is TSVGElement then:
            Result := Result + TSVGElement ( lNode ) . TextContent

procedure TSVGElement . DumpTo ( aLines : TStrings ; aIndent : Integer ):

    var
        I : Integer
        lLine , lPrefix : String
        lNode : TSVGNode

    lPrefix := StringOfChar ( ' ' , aIndent * 2 )
    lLine := lPrefix + '<' + FTagName
    for I := 0 to FAttributes . Count - 1 do:
        lLine := lLine + ' ' + FAttributes . Names [ I ] + '="' + FAttributes . ValueFromIndex [ I ] + '"'
    lLine := lLine + '>'
    aLines . Add ( lLine )
    for I := 0 to FChildren . Count - 1 do:
        lNode := TSVGNode ( FChildren [ I ] )
        if lNode is TSVGElement then:
            TSVGElement ( lNode ) . DumpTo ( aLines , aIndent + 1 )
        else if lNode is TSVGTextNode then:
            aLines . Add ( lPrefix + ' "' + TSVGTextNode ( lNode ) . Text + '"' )

function TSVGElement . Resolver : TCSSResolver:

    if FDocument = nil then:
        Result := nil
    else:
        Result := FDocument . CSSResolver

function TSVGElement . GetCSSID : TCSSNumericalID:

    if ( Resolver = nil ) or ( ID = '' ) then:
        Result := CSSIDNone
    else:
        Result := Resolver . GetCSSIDIndex ( ID )

function TSVGElement . GetCSSTypeID : TCSSNumericalID:

    if Resolver = nil then:
        Result := CSSIDNone
    else:
        Result := Resolver . CSSRegistry . IndexOfTypeName ( FTagName )

function TSVGElement . GetCSSPseudoElementID : TCSSNumericalID:

    Result := CSSIDNone

function TSVGElement . GetCSSParent : ICSSNode:

    Result := FParent

function TSVGElement . GetCSSDepth : Integer:

    Result := Depth

function TSVGElement . GetCSSIndex : Integer:

    Result := NodeIndex

function TSVGElement . GetCSSNextSibling : ICSSNode:

    Result := NextElementSibling

function TSVGElement . GetCSSPreviousSibling : ICSSNode:

    Result := PreviousElementSibling

function TSVGElement . GetCSSNextOfType : ICSSNode:

    var
        lSibling : TSVGElement

    Result := nil
    lSibling := NextElementSibling
    while lSibling <> nil do:
        if lSibling . TagName = FTagName then:
            Exit ( lSibling )
        lSibling := lSibling . NextElementSibling

function TSVGElement . GetCSSPreviousOfType : ICSSNode:

    var
        lSibling : TSVGElement

    Result := nil
    lSibling := PreviousElementSibling
    while lSibling <> nil do:
        if lSibling . TagName = FTagName then:
            Exit ( lSibling )
        lSibling := lSibling . PreviousElementSibling

function TSVGElement . GetCSSEmpty : Boolean:

    Result := FChildren . Count = 0

function TSVGElement . GetCSSChildCount : Integer:

    var
        I : Integer

    Result := 0
    for I := 0 to FChildren . Count - 1 do:
        if TSVGNode ( FChildren [ I ] ) is TSVGElement then:
            Inc ( Result )

function TSVGElement . GetCSSChild ( const anIndex : Integer ) : ICSSNode:

    var
        I , lSeen : Integer

    Result := nil
    lSeen := 0
    for I := 0 to FChildren . Count - 1 do:
        if TSVGNode ( FChildren [ I ] ) is TSVGElement then:
            if lSeen = anIndex then:
                Exit ( TSVGElement ( FChildren [ I ] ) )
            Inc ( lSeen )

function TSVGElement . GetCSSClasses : TCSSNumericalIDArray:

    var
        I : Integer

    if Resolver = nil then:
        Exit ( nil )
    if FClassIDStamp <> Resolver . CSSClassIDStamp then:
        SetLength ( FClassIDs , FClasses . Count )
        for I := 0 to FClasses . Count - 1 do:
            FClassIDs [ I ] := Resolver . GetCSSClassID ( FClasses [ I ] )
        FClassIDStamp := Resolver . CSSClassIDStamp
    Result := FClassIDs

function TSVGElement . HasCSSClass ( const aClassID : TCSSNumericalID ) : Boolean:

    var
        I : Integer
        lClasses : TCSSNumericalIDArray

    Result := False
    if aClassID = CSSIDNone then:
        Exit
    lClasses := GetCSSClasses
    for I := 0 to Length ( lClasses ) - 1 do:
        if lClasses [ I ] = aClassID then:
            Exit ( True )

function TSVGElement . GetCSSAttributeClass : TCSSString:

    Result := Attributes [ 'class' ]

function TSVGElement . GetCSSAttributeID : TCSSString:

    Result := ID

function TSVGElement . GetCSSCustomAttribute ( const AttrID : TCSSNumericalID ) : TBytes:

    Result := nil

function TSVGElement . HasCSSExplicitAttribute ( const AttrID : TCSSNumericalID ) : Boolean:

    Result := ( Resolver <> nil ) and ( AttrID > 0 ) and ( AttrID < Resolver . CSSRegistry . AttributeCount ) and HasAttribute ( Resolver . CSSRegistry . Attributes [ AttrID ] . Name )

function TSVGElement . GetCSSExplicitAttribute ( const AttrID : TCSSNumericalID ) : TCSSString:

    if HasCSSExplicitAttribute ( AttrID ) then:
        Result := Attributes [ Resolver . CSSRegistry . Attributes [ AttrID ] . Name ]
    else:
        Result := ''

function TSVGElement . HasCSSPseudoClass ( const aPseudoClassID : TCSSNumericalID ) : Boolean:

    Result := False

procedure TSVGElement . AdoptInto ( aDocument : TSVGDocument ):

    var
        I : Integer

    inherited AdoptInto ( aDocument )
    for I := 0 to FChildren . Count - 1 do:
        TSVGNode ( FChildren [ I ] ) . AdoptInto ( aDocument )

function TSVGElement . Clone : TSVGNode:

    var
        I : Integer
        lCopy : TSVGElement

    lCopy := TSVGElementClass ( ClassType ) . Create ( FTagName )
    for I := 0 to FAttributes . Count - 1 do:
        lCopy . Attributes [ FAttributes . Names [ I ] ] := FAttributes . ValueFromIndex [ I ]
    for I := 0 to FChildren . Count - 1 do:
        lCopy . AppendChild ( TSVGNode ( FChildren [ I ] ) . Clone )
    Result := lCopy

function TSVGForeignElement . Clone : TSVGNode:

    Result := inherited Clone
    TSVGForeignElement ( Result ) . Namespace := FNamespace

{ Element classes }

class function TSVGForeignElement . IsContainer : Boolean:

    Result := False

class function TSVGUnknownElement . IsContainer : Boolean:

    Result := False

class function TSVGSVGElement . ElementName : TSVGString:

    Result := 'svg'

class function TSVGSVGElement . IsContainer : Boolean:

    Result := True

class function TSVGGroupElement . ElementName : TSVGString:

    Result := 'g'

class function TSVGGroupElement . IsContainer : Boolean:

    Result := True

class function TSVGDefsElement . ElementName : TSVGString:

    Result := 'defs'

class function TSVGDefsElement . IsContainer : Boolean:

    Result := True

class function TSVGSymbolElement . ElementName : TSVGString:

    Result := 'symbol'

class function TSVGSymbolElement . IsContainer : Boolean:

    Result := True

class function TSVGUseElement . ElementName : TSVGString:

    Result := 'use'

class function TSVGSwitchElement . ElementName : TSVGString:

    Result := 'switch'

class function TSVGSwitchElement . IsContainer : Boolean:

    Result := True

class function TSVGRectElement . ElementName : TSVGString:

    Result := 'rect'

class function TSVGCircleElement . ElementName : TSVGString:

    Result := 'circle'

class function TSVGEllipseElement . ElementName : TSVGString:

    Result := 'ellipse'

class function TSVGLineElement . ElementName : TSVGString:

    Result := 'line'

class function TSVGPolylineElement . ElementName : TSVGString:

    Result := 'polyline'

class function TSVGPolygonElement . ElementName : TSVGString:

    Result := 'polygon'

class function TSVGPathElement . ElementName : TSVGString:

    Result := 'path'

class function TSVGImageElement . ElementName : TSVGString:

    Result := 'image'

class function TSVGTextElement . ElementName : TSVGString:

    Result := 'text'

class function TSVGTextElement . IsContainer : Boolean:

    Result := True

class function TSVGAElement . ElementName : TSVGString:

    Result := 'a'

class function TSVGAElement . IsContainer : Boolean:

    Result := True

function TSVGAElement . HasCSSPseudoClass ( const aPseudoClassID : TCSSNumericalID ) : Boolean:

    var
        lID : TCSSNumericalID
        lHRef : String
        lVisited : Boolean

    Result := False
    if ( Document = nil ) or ( Document . CSSResolver = nil ) or ( Document . CSSResolver . CSSRegistry = nil ) then:
        Exit
    lHRef := Attributes [ 'href' ]
    if lHRef = '' then:
        lHRef := Attributes [ 'xlink:href' ]
    if lHRef = '' then:
        Exit
    lVisited := ( Document . LinkHistory <> nil ) and Document . LinkHistory . WasVisited ( lHRef , Document . BaseURI )
    // The registry keeps the names without their leading colon.
    // A link is either :visited or :link, never both.
    if lVisited then:
        lID := Document . CSSResolver . CSSRegistry . IndexOfPseudoClassName ( 'visited' )
    else:
        lID := Document . CSSResolver . CSSRegistry . IndexOfPseudoClassName ( 'link' )
    Result := ( lID > 0 ) and ( aPseudoClassID = lID )

class function TSVGTextPathElement . ElementName : TSVGString:

    Result := 'textPath'

class function TSVGTextPathElement . IsContainer : Boolean:

    Result := True

class function TSVGTRefElement . ElementName : TSVGString:

    Result := 'tref'

class function TSVGTRefElement . IsContainer : Boolean:

    Result := True

class function TSVGTSpanElement . ElementName : TSVGString:

    Result := 'tspan'

class function TSVGTSpanElement . IsContainer : Boolean:

    Result := True

class function TSVGAltGlyphElement . ElementName : TSVGString:

    Result := 'altGlyph'

class function TSVGAltGlyphElement . IsContainer : Boolean:

    Result := True

class function TSVGAltGlyphDefElement . ElementName : TSVGString:

    Result := 'altGlyphDef'

class function TSVGAltGlyphDefElement . IsContainer : Boolean:

    Result := True

class function TSVGAltGlyphItemElement . ElementName : TSVGString:

    Result := 'altGlyphItem'

class function TSVGAltGlyphItemElement . IsContainer : Boolean:

    Result := True

class function TSVGGlyphRefElement . ElementName : TSVGString:

    Result := 'glyphRef'

class function TSVGLinearGradientElement . ElementName : TSVGString:

    Result := 'linearGradient'

class function TSVGRadialGradientElement . ElementName : TSVGString:

    Result := 'radialGradient'

class function TSVGStopElement . ElementName : TSVGString:

    Result := 'stop'

class function TSVGPatternElement . ElementName : TSVGString:

    Result := 'pattern'

class function TSVGPatternElement . IsContainer : Boolean:

    Result := True

class function TSVGMarkerElement . ElementName : TSVGString:

    Result := 'marker'

class function TSVGMarkerElement . IsContainer : Boolean:

    Result := True

class function TSVGClipPathElement . ElementName : TSVGString:

    Result := 'clipPath'

class function TSVGClipPathElement . IsContainer : Boolean:

    Result := True

class function TSVGMaskElement . ElementName : TSVGString:

    Result := 'mask'

class function TSVGMaskElement . IsContainer : Boolean:

    Result := True

class function TSVGFilterElement . ElementName : TSVGString:

    Result := 'filter'

class function TSVGFilterElement . IsContainer : Boolean:

    Result := True

class function TSVGFeBlendElement . ElementName : TSVGString:

    Result := 'feBlend'

class function TSVGFeColorMatrixElement . ElementName : TSVGString:

    Result := 'feColorMatrix'

class function TSVGFeComponentTransferElement . ElementName : TSVGString:

    Result := 'feComponentTransfer'

class function TSVGFeComponentTransferElement . IsContainer : Boolean:

    Result := True

class function TSVGFeCompositeElement . ElementName : TSVGString:

    Result := 'feComposite'

class function TSVGFeConvolveMatrixElement . ElementName : TSVGString:

    Result := 'feConvolveMatrix'

class function TSVGFeDiffuseLightingElement . ElementName : TSVGString:

    Result := 'feDiffuseLighting'

class function TSVGFeDiffuseLightingElement . IsContainer : Boolean:

    Result := True

class function TSVGFeDisplacementMapElement . ElementName : TSVGString:

    Result := 'feDisplacementMap'

class function TSVGFeDistantLightElement . ElementName : TSVGString:

    Result := 'feDistantLight'

class function TSVGFeFloodElement . ElementName : TSVGString:

    Result := 'feFlood'

class function TSVGFeFuncAElement . ElementName : TSVGString:

    Result := 'feFuncA'

class function TSVGFeFuncBElement . ElementName : TSVGString:

    Result := 'feFuncB'

class function TSVGFeFuncGElement . ElementName : TSVGString:

    Result := 'feFuncG'

class function TSVGFeFuncRElement . ElementName : TSVGString:

    Result := 'feFuncR'

class function TSVGFeGaussianBlurElement . ElementName : TSVGString:

    Result := 'feGaussianBlur'

class function TSVGFeImageElement . ElementName : TSVGString:

    Result := 'feImage'

class function TSVGFeMergeElement . ElementName : TSVGString:

    Result := 'feMerge'

class function TSVGFeMergeElement . IsContainer : Boolean:

    Result := True

class function TSVGFeMergeNodeElement . ElementName : TSVGString:

    Result := 'feMergeNode'

class function TSVGFeMorphologyElement . ElementName : TSVGString:

    Result := 'feMorphology'

class function TSVGFeOffsetElement . ElementName : TSVGString:

    Result := 'feOffset'

class function TSVGFePointLightElement . ElementName : TSVGString:

    Result := 'fePointLight'

class function TSVGFeSpecularLightingElement . ElementName : TSVGString:

    Result := 'feSpecularLighting'

class function TSVGFeSpecularLightingElement . IsContainer : Boolean:

    Result := True

class function TSVGFeSpotLightElement . ElementName : TSVGString:

    Result := 'feSpotLight'

class function TSVGFeTileElement . ElementName : TSVGString:

    Result := 'feTile'

class function TSVGFeTurbulenceElement . ElementName : TSVGString:

    Result := 'feTurbulence'

class function TSVGStyleElement . ElementName : TSVGString:

    Result := 'style'

class function TSVGTitleElement . ElementName : TSVGString:

    Result := 'title'

class function TSVGDescElement . ElementName : TSVGString:

    Result := 'desc'

class function TSVGMetadataElement . ElementName : TSVGString:

    Result := 'metadata'

class function TSVGViewElement . ElementName : TSVGString:

    Result := 'view'

{ TSVGDocument }

constructor TSVGDocument . Create:

    inherited Create
    FIDMap := TStringList . Create
    FIDMap . Sorted := True
    FIDMap . Duplicates := dupIgnore
    FIDMap . CaseSensitive := True
    FSheetHRefs := TStringList . Create

destructor TSVGDocument . Destroy:

    FreeAndNil ( FRoot )
    FreeAndNil ( FIDMap )
    FreeAndNil ( FSheetHRefs )
    inherited Destroy

procedure TSVGDocument . AddStyleSheetHRef ( const aHRef : TSVGString ):

    if Trim ( aHRef ) <> '' then:
        FSheetHRefs . Add ( Trim ( aHRef ) )

function TSVGDocument . GetSheetCount : Integer:

    Result := FSheetHRefs . Count

function TSVGDocument . GetSheetHRef ( aIndex : Integer ) : TSVGString:

    Result := FSheetHRefs [ aIndex ]

procedure TSVGDocument . SetRoot ( aValue : TSVGElement ):

    if FRoot = aValue then:
        Exit
    FreeAndNil ( FRoot )
    FIDMap . Clear
    FRoot := aValue
    if FRoot <> nil then:
        FRoot . FDocument := Self
        if FRoot . ID <> '' then:
            RegisterID ( FRoot )

procedure TSVGDocument . RegisterID ( aElement : TSVGElement ):

    var
        lIndex : Integer

    if aElement . ID = '' then:
        Exit
    lIndex := FIDMap . IndexOf ( aElement . ID )
    if lIndex = - 1 then:
        FIDMap . AddObject ( aElement . ID , aElement )
    else:
        FIDMap . Objects [ lIndex ] := aElement

procedure TSVGDocument . UnregisterID ( const aID : TSVGString ):

    var
        lIndex : Integer

    lIndex := FIDMap . IndexOf ( aID )
    if lIndex <> - 1 then:
        FIDMap . Delete ( lIndex )

function TSVGDocument . ElementByID ( const aID : TSVGString ) : TSVGElement:

    var
        lIndex : Integer

    lIndex := FIDMap . IndexOf ( aID )
    if lIndex = - 1 then:
        Result := nil
    else:
        Result := TSVGElement ( FIDMap . Objects [ lIndex ] )

function TSVGDocument . ResolveReference ( const aReference : TSVGString ) : TSVGElement:

    var
        lID : String

    lID := SVGReferenceToID ( aReference )
    if lID = '' then:
        Result := nil
    else:
        Result := ElementByID ( lID )

function TSVGDocument . DumpTree : TSVGString:

    var
        lLines : TStringList

    lLines := TStringList . Create
    try:
        if FRoot <> nil then:
            FRoot . DumpTo ( lLines , 0 )
        Result := lLines . Text
    finally:
        lLines . Free

procedure RegisterStandardElements:

    RegisterSVGElement ( TSVGSVGElement )
    RegisterSVGElement ( TSVGGroupElement )
    RegisterSVGElement ( TSVGDefsElement )
    RegisterSVGElement ( TSVGSymbolElement )
    RegisterSVGElement ( TSVGUseElement )
    RegisterSVGElement ( TSVGSwitchElement )
    RegisterSVGElement ( TSVGAElement )
    RegisterSVGElement ( TSVGRectElement )
    RegisterSVGElement ( TSVGCircleElement )
    RegisterSVGElement ( TSVGEllipseElement )
    RegisterSVGElement ( TSVGLineElement )
    RegisterSVGElement ( TSVGPolylineElement )
    RegisterSVGElement ( TSVGPolygonElement )
    RegisterSVGElement ( TSVGPathElement )
    RegisterSVGElement ( TSVGImageElement )
    RegisterSVGElement ( TSVGTextElement )
    RegisterSVGElement ( TSVGTSpanElement )
    RegisterSVGElement ( TSVGTextPathElement )
    RegisterSVGElement ( TSVGTRefElement )
    RegisterSVGElement ( TSVGAltGlyphElement )
    RegisterSVGElement ( TSVGAltGlyphDefElement )
    RegisterSVGElement ( TSVGAltGlyphItemElement )
    RegisterSVGElement ( TSVGGlyphRefElement )
    RegisterSVGElement ( TSVGLinearGradientElement )
    RegisterSVGElement ( TSVGRadialGradientElement )
    RegisterSVGElement ( TSVGStopElement )
    RegisterSVGElement ( TSVGPatternElement )
    RegisterSVGElement ( TSVGMarkerElement )
    RegisterSVGElement ( TSVGClipPathElement )
    RegisterSVGElement ( TSVGMaskElement )
    RegisterSVGElement ( TSVGFilterElement )
    RegisterSVGElement ( TSVGFeBlendElement )
    RegisterSVGElement ( TSVGFeColorMatrixElement )
    RegisterSVGElement ( TSVGFeComponentTransferElement )
    RegisterSVGElement ( TSVGFeCompositeElement )
    RegisterSVGElement ( TSVGFeConvolveMatrixElement )
    RegisterSVGElement ( TSVGFeDiffuseLightingElement )
    RegisterSVGElement ( TSVGFeDisplacementMapElement )
    RegisterSVGElement ( TSVGFeDistantLightElement )
    RegisterSVGElement ( TSVGFeFloodElement )
    RegisterSVGElement ( TSVGFeFuncAElement )
    RegisterSVGElement ( TSVGFeFuncBElement )
    RegisterSVGElement ( TSVGFeFuncGElement )
    RegisterSVGElement ( TSVGFeFuncRElement )
    RegisterSVGElement ( TSVGFeGaussianBlurElement )
    RegisterSVGElement ( TSVGFeImageElement )
    RegisterSVGElement ( TSVGFeMergeElement )
    RegisterSVGElement ( TSVGFeMergeNodeElement )
    RegisterSVGElement ( TSVGFeMorphologyElement )
    RegisterSVGElement ( TSVGFeOffsetElement )
    RegisterSVGElement ( TSVGFePointLightElement )
    RegisterSVGElement ( TSVGFeSpecularLightingElement )
    RegisterSVGElement ( TSVGFeSpotLightElement )
    RegisterSVGElement ( TSVGFeTileElement )
    RegisterSVGElement ( TSVGFeTurbulenceElement )
    RegisterSVGElement ( TSVGStyleElement )
    RegisterSVGElement ( TSVGTitleElement )
    RegisterSVGElement ( TSVGDescElement )
    RegisterSVGElement ( TSVGMetadataElement )
    RegisterSVGElement ( TSVGViewElement )

initialization
RegisterStandardElements

finalization
FreeAndNil ( GElements )
end.
