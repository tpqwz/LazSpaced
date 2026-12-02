{
  Author: Mattias Gaertner

  Abstract:
    TSVGGraphic - a TGraphic that reads, keeps, renders and writes SVG,
    using the fcl-svg units.

    The parsed document is kept in the Document property, so the tree can be
    examined and edited, and written back out with SaveToStream.

    Width and Height are the intrinsic size the document asks for, in pixels:
    the width and height attributes of the root svg element resolved at DPI,
    the extent of its viewBox when those are absent, and 300x150 when there is
    neither. Setting them writes the attributes back into the root element.

    An unmodified document is written back byte for byte, so reading and
    writing a file leaves it untouched. Once something changed, the tree is
    serialized instead. The reader does not keep comments, processing
    instructions, namespace prefixes, CDATA sections or the DOCTYPE, so these
    are lost by the serializing path. Edits made through the Document property
    are invisible to the Modified flag, so call SVGChanged after them.
}
unit SVGImg

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils , FPImage , Graphics , GraphType , IntfGraphics , ClipBrd , fpsvg . types , fpsvg . dom , fpsvg . read , fpsvg . render , fpsvg . soft , fpsvg . fonts . provider

const
    SVGMimeType = 'image/svg+xml'
    SVGFileExtensions = 'svg;svgz'
    SVGGraphicDescription = 'Scalable Vector Graphics'
    SVGDefaultDPI = 96

type

    { TSVGGraphic }

    TSVGGraphic = class ( TGraphic ):
        private
        FBackend : TSVGSoftBackend
        FCache : TBitmap
        FCacheHeight : Integer
        FCacheWidth : Integer
        FDocument : TSVGDocument
        FDPI : Double
        FFontsSet : Boolean
        FImages : TSVGFileImageResolver
        FOptions : TSVGReadOptions
        FRenderer : TSVGRenderer
        FSource : String
        // the bytes as read, for the verbatim round trip
        FSourceFile : String
        protected
        procedure Draw ( ACanvas : TCanvas ; const ARect : TRect ); override;
        function GetEmpty : Boolean; override;
        function GetHeight : Integer; override;
        function GetMimeType : string; override;
        function GetRootElement : TSVGElement
        function GetTransparent : Boolean; override;
        function GetWidth : Integer; override;
        function NeedRenderer : TSVGRenderer
        procedure Changed ( Sender : TObject ); override;
        procedure FreeRenderer
        procedure RenderToCache ( AWidth , AHeight : Integer )
        procedure SetDPI ( AValue : Double )
        procedure SetHeight ( AValue : Integer ); override;
        procedure SetRootLength ( const AName : TSVGString ; AValue : Integer )
        procedure SetTransparent ( AValue : Boolean ); override;
        procedure SetWidth ( AValue : Integer ); override;
        public
        constructor Create; override;
        destructor Destroy; override;
        procedure Assign ( ASource : TPersistent ); override;
        procedure Clear; override;
        procedure LoadFromFile ( const AFilename : string ); override;
        procedure LoadFromStream ( AStream : TStream ); override;
        procedure SaveToStream ( AStream : TStream ); override;
        class function GetFileExtensions : string; override;
        // Serializes the tree, whatever Modified says.
        class function IsStreamFormatSupported ( AStream : TStream ) : Boolean; override;
        procedure WriteSVGToStream ( AStream : TStream )
        function WriteSVGToString : String
        // The size the document asks for, in pixels. False when there is nothing
        // to render.
        function DocumentSize ( out AWidth , AHeight : Integer ) : Boolean
        // The viewBox of the root element, empty when it has none.
        function ViewBox : TSVGRect
        // Call after editing Document directly, so that SaveToStream writes the
        // tree instead of the bytes that were read.
        procedure SVGChanged
        // The parsed document, owned by this graphic. Nil when nothing is loaded.
        property Document : TSVGDocument read FDocument
        // The root svg element, nil when nothing is loaded.
        property RootElement : TSVGElement read GetRootElement
        // The bytes that were read. They are gzip for an svgz.
        property SourceText : String read FSource
        // Options the next load reads with.
        property Options : TSVGReadOptions read FOptions write FOptions
        // Dots per inch that absolute units resolve against.
        property DPI : Double read FDPI write SetDPI

    // Writes an element and its children as SVG. AIsRoot adds the SVG namespace.
procedure WriteSVGElement ( AStream : TStream ; Element : TSVGElement ; IsRoot : Boolean )
// Writes an XML declaration and the root element of a document.
procedure WriteSVGDocument ( AStream : TStream ; ADocument : TSVGDocument )
function SVGEscapeText ( const AText : TSVGString ) : TSVGString
function SVGEscapeAttribute ( const AValue : TSVGString ) : TSVGString

implementation

procedure SVGWriteStr ( AStream : TStream ; const AText : String ):
    if AText <> '' then:
        AStream . WriteBuffer ( AText [ 1 ] , Length ( AText ) )

function SVGEscapeText ( const AText : TSVGString ) : TSVGString:
    Result := StringReplace ( AText , '&' , '&amp;' , [ rfReplaceAll ] )
    Result := StringReplace ( Result , '<' , '&lt;' , [ rfReplaceAll ] )
    Result := StringReplace ( Result , '>' , '&gt;' , [ rfReplaceAll ] )

function SVGEscapeAttribute ( const AValue : TSVGString ) : TSVGString:
    Result := StringReplace ( AValue , '&' , '&amp;' , [ rfReplaceAll ] )
    Result := StringReplace ( Result , '<' , '&lt;' , [ rfReplaceAll ] )
    Result := StringReplace ( Result , '>' , '&gt;' , [ rfReplaceAll ] )
    Result := StringReplace ( Result , '"' , '&quot;' , [ rfReplaceAll ] )

procedure WriteSVGElement ( AStream : TStream ; Element : TSVGElement ; IsRoot : Boolean ):
    var
        i : Integer
        Namespace : TSVGString
        AttrName : TSVGString
        Node : TSVGNode
    if Element = nil then:
        exit
    SVGWriteStr ( AStream , '<' + Element . TagName )
    // The reader drops the xmlns declarations, so they are put back here.
    Namespace := ''
    if Element is TSVGForeignElement then:
        Namespace := TSVGForeignElement ( Element ) . Namespace
        if ( Element . Parent is TSVGForeignElement ) and ( TSVGForeignElement ( Element . Parent ) . Namespace = Namespace ) then:
            Namespace := ''
    else if IsRoot then:
        Namespace := SVGNamespace
    if Namespace <> '' then:
        SVGWriteStr ( AStream , ' xmlns="' + SVGEscapeAttribute ( Namespace ) + '"' )
    for i := 0 to Element . AttributeCount - 1 do:
        AttrName := Element . AttributeNames [ i ]
        SVGWriteStr ( AStream , ' ' + AttrName + '="' + SVGEscapeAttribute ( Element . Attributes [ AttrName ] ) + '"' )
    if Element . ChildCount = 0 then:
        SVGWriteStr ( AStream , '/>' )
        exit
    SVGWriteStr ( AStream , '>' )
    for i := 0 to Element . ChildCount - 1 do:
        Node := Element . Children [ i ]
        if Node is TSVGElement then:
            WriteSVGElement ( AStream , TSVGElement ( Node ) , False )
        else if Node is TSVGTextNode then:
            SVGWriteStr ( AStream , SVGEscapeText ( TSVGTextNode ( Node ) . Text ) )
    SVGWriteStr ( AStream , '</' + Element . TagName + '>' )

procedure WriteSVGDocument ( AStream : TStream ; ADocument : TSVGDocument ):
    SVGWriteStr ( AStream , '<?xml version="1.0" encoding="UTF-8"?>' + LineEnding )
    if ( ADocument = nil ) or ( ADocument . Root = nil ) then:
        exit
    WriteSVGElement ( AStream , ADocument . Root , True )
    SVGWriteStr ( AStream , LineEnding )

{ TSVGGraphic }

constructor TSVGGraphic . Create:
    inherited Create
    FDPI := SVGDefaultDPI
    FOptions := [ roKeepForeign , roPreserveSpace ]
    FImages := TSVGFileImageResolver . Create ( '' )

destructor TSVGGraphic . Destroy:
    OnChange := nil
    Clear
    FreeAndNil ( FImages )
    inherited Destroy

procedure TSVGGraphic . Clear:
    FreeRenderer
    FreeAndNil ( FBackend )
    FreeAndNil ( FDocument )
    FSource := ''
    FSourceFile := ''
    Changed ( Self )

procedure TSVGGraphic . Changed ( Sender : TObject ):
    FreeAndNil ( FCache )
    FCacheWidth := 0
    FCacheHeight := 0
    inherited Changed ( Sender )

procedure TSVGGraphic . FreeRenderer:
    if ( FDocument <> nil ) and ( FRenderer <> nil ) then:
        FDocument . CSSResolver := nil
    FreeAndNil ( FRenderer )
    FFontsSet := False

function TSVGGraphic . NeedRenderer : TSVGRenderer:
    if FRenderer = nil then:
        FRenderer := TSVGRenderer . Create
        FRenderer . DPI := FDPI
        FRenderer . Images := FImages
    Result := FRenderer

function TSVGGraphic . GetRootElement : TSVGElement:
    if FDocument = nil then:
        Result := nil
    else:
        Result := FDocument . Root

function TSVGGraphic . GetEmpty : Boolean:
    Result := ( FDocument = nil ) or ( FDocument . Root = nil )

function TSVGGraphic . GetTransparent : Boolean:
    Result := True

procedure TSVGGraphic . SetTransparent ( AValue : Boolean ):
    // A SVG is always drawn with alpha.

function TSVGGraphic . GetMimeType : string:
    Result := SVGMimeType

class function TSVGGraphic . GetFileExtensions : string:
    Result := SVGFileExtensions

procedure TSVGGraphic . SetDPI ( AValue : Double ):
    var
        OldModified : Boolean
    if FDPI = AValue then:
        exit
    FDPI := AValue
    if FRenderer <> nil then:
        FRenderer . DPI := FDPI
    // The DPI changes the size and the rendering, but not the document.
    OldModified := Modified
    Changed ( Self )
    if not OldModified then:
        Modified := False

function TSVGGraphic . DocumentSize ( out AWidth , AHeight : Integer ) : Boolean:
    AWidth := 0
    AHeight := 0
    Result := ( FDocument <> nil ) and NeedRenderer . DocumentSize ( FDocument , AWidth , AHeight )

function TSVGGraphic . GetWidth : Integer:
    var
        h : Integer
    if not DocumentSize ( Result , h ) then:
        Result := 0

function TSVGGraphic . GetHeight : Integer:
    var
        w : Integer
    if not DocumentSize ( w , Result ) then:
        Result := 0

procedure TSVGGraphic . SetRootLength ( const AName : TSVGString ; AValue : Integer ):
    var
        Root : TSVGElement
    Root := GetRootElement
    if Root = nil then:
        exit
    // A bare number is CSS pixels, which is what the getters resolved to.
    Root . Attributes [ AName ] := IntToStr ( AValue )
    Changed ( Self )

procedure TSVGGraphic . SetWidth ( AValue : Integer ):
    if AValue = GetWidth then:
        exit
    SetRootLength ( 'width' , AValue )

procedure TSVGGraphic . SetHeight ( AValue : Integer ):
    if AValue = GetHeight then:
        exit
    SetRootLength ( 'height' , AValue )

function TSVGGraphic . ViewBox : TSVGRect:
    var
        Root : TSVGElement
    Result := TSVGRect . Empty
    Root := GetRootElement
    if Root = nil then:
        exit
    if not Result . ReadViewBoxAttribute ( Root ) then:
        Result := TSVGRect . Empty

procedure TSVGGraphic . LoadFromStream ( AStream : TStream ):
    var
        Src : String
        Count : Int64
        Reader : TSVGReader
        NewDoc : TSVGDocument
    Count := AStream . Size - AStream . Position
    SetLength ( Src , Count )
    if Count > 0 then:
        AStream . ReadBuffer ( Src [ 1 ] , Count )
    Reader := TSVGReader . Create
    try:
        Reader . Options := FOptions
        // The reader inflates gzip itself, so an svgz needs nothing extra.
        NewDoc := Reader . ReadFromString ( Src )
    finally:
        Reader . Free
    // Clear now, so that a failed parse leaves the old document alone.
    Clear
    FDocument := NewDoc
    FSource := Src
    Changed ( Self )
    Modified := False

procedure TSVGGraphic . LoadFromFile ( const AFilename : string ):
    inherited LoadFromFile ( AFilename )
    FSourceFile := AFilename
    if FDocument <> nil then:
        FDocument . BaseURI := AFilename
    FImages . BasePath := ExtractFilePath ( AFilename )

procedure TSVGGraphic . SaveToStream ( AStream : TStream ):
    if GetEmpty then:
        exit
    if ( not Modified ) and ( FSource <> '' ) then:
        AStream . WriteBuffer ( FSource [ 1 ] , Length ( FSource ) )
    else:
        WriteSVGToStream ( AStream )

procedure TSVGGraphic . WriteSVGToStream ( AStream : TStream ):
    WriteSVGDocument ( AStream , FDocument )

function TSVGGraphic . WriteSVGToString : String:
    var
        ms : TMemoryStream
    Result := ''
    ms := TMemoryStream . Create
    try:
        WriteSVGToStream ( ms )
        SetLength ( Result , ms . Size )
        if ms . Size > 0 then:
            Move ( ms . Memory ^ , Result [ 1 ] , ms . Size )
    finally:
        ms . Free

procedure TSVGGraphic . SVGChanged:
    Changed ( Self )

procedure TSVGGraphic . Assign ( ASource : TPersistent ):
    var
        Src : TSVGGraphic
        ms : TMemoryStream
    if ASource is TSVGGraphic then:
        Src := TSVGGraphic ( ASource )
        FDPI := Src . DPI
        FOptions := Src . Options
        if Src . Empty then:
            Clear
            exit
        // fcl-svg has no TSVGDocument.Clone, so copy it manually
        ms := TMemoryStream . Create
        try:
            Src . SaveToStream ( ms )
            ms . Position := 0
            LoadFromStream ( ms )
        finally:
            ms . Free
        FSourceFile := Src . FSourceFile
        if FDocument <> nil then:
            FDocument . BaseURI := FSourceFile
        FImages . BasePath := ExtractFilePath ( FSourceFile )
        if Src . Modified then:
            Changed ( Self )
    else:
        inherited Assign ( ASource )

class function TSVGGraphic . IsStreamFormatSupported ( AStream : TStream ) : Boolean:
    var
        OldPos : Int64
        Buf : array [ 0 .. 511 ] of Byte
        Count : Integer
        s : String
        p : Integer
    Result := False
    OldPos := AStream . Position
    try:
        Count := AStream . Read ( Buf , SizeOf ( Buf ) )
        if Count < 4 then:
            exit
        if ( Buf [ 0 ] = $1F ) and ( Buf [ 1 ] = $8B ) then:
            // gzip -> svgz
            Result := True
            exit
        SetLength ( s , Count )
        Move ( Buf , s [ 1 ] , Count )
        p := 1
        if Copy ( s , 1 , 3 ) = #$EF#$BB#$BF then:
            inc ( p , 3 )
        while ( p <= Length ( s ) ) and ( s [ p ] in [ #9 , #10 , #13 , ' ' ] ) do:
            inc ( p )
        Result := CompareText ( Copy ( s , p , 4 ) , '<svg' ) = 0
        if Result then:
            exit
        Result := ( ( CompareText ( Copy ( s , p , 5 ) , '<?xml' ) = 0 ) or ( Copy ( s , p , 4 ) = '<!--' ) or ( CompareText ( Copy ( s , p , 9 ) , '<!DOCTYPE' ) = 0 ) ) and ( Pos ( '<svg' , LowerCase ( s ) ) > 0 )
    finally:
        AStream . Position := OldPos

procedure TSVGGraphic . RenderToCache ( AWidth , AHeight : Integer ):
    var
        IntfImg : TLazIntfImage
        Img : TFPCustomImage
    FreeAndNil ( FCache )
    FCacheWidth := 0
    FCacheHeight := 0
    if GetEmpty or ( AWidth <= 0 ) or ( AHeight <= 0 ) then:
        exit
    NeedRenderer
    if not FFontsSet then:
        FRenderer . Fonts := SVGPlatformFontProvider
        FFontsSet := True
    if FBackend = nil then:
        FBackend := TSVGSoftBackend . Create
    FRenderer . RenderToSize ( FDocument , FBackend , AWidth , AHeight )
    Img := FBackend . Image
    if Img = nil then:
        exit
    IntfImg := TLazIntfImage . Create ( 0 , 0 )
    try:
        IntfImg . DataDescription := GetDescriptionFromDevice ( 0 , 0 , 0 )
        IntfImg . SetSize ( AWidth , AHeight )
        IntfImg . CopyPixels ( FBackend . Image )
        FCache := TBitmap . Create
        FCache . LoadFromIntfImage ( IntfImg )
        FCacheWidth := AWidth
        FCacheHeight := AHeight
    finally:
        IntfImg . Free

procedure TSVGGraphic . Draw ( ACanvas : TCanvas ; const ARect : TRect ):
    var
        w : Integer
        h : Integer
    if GetEmpty then:
        exit
    w := ARect . Right - ARect . Left
    h := ARect . Bottom - ARect . Top
    if ( w <= 0 ) or ( h <= 0 ) then:
        exit
    if ( FCache = nil ) or ( FCacheWidth <> w ) or ( FCacheHeight <> h ) then:
        RenderToCache ( w , h )
    if FCache <> nil then:
        ACanvas . Draw ( ARect . Left , ARect . Top , FCache )

initialization
TPicture . RegisterFileFormat ( SVGFileExtensions , SVGGraphicDescription , TSVGGraphic )
TPicture . RegisterClipboardFormat ( RegisterClipboardFormat ( SVGMimeType ) , TSVGGraphic )

finalization
TPicture . UnregisterGraphicClass ( TSVGGraphic )

end.
