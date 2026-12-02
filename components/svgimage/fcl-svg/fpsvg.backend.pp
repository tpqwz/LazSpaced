{
    This file is part of the Free Pascal run time library.
    Copyright (c) 2026 by Michael Van Canneyt

    Abstract SVG rendering backend and its class registry.

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}
unit fpsvg . backend

{$mode objfpc}
{$H+}
{$IFDEF UNICODERTL}
{$modeswitch unicodestrings}
{$ENDIF}

interface

{$IFDEF FPC_DOTTEDUNITS}
uses System . SysUtils , System . Classes , fpsvg . types
{$ELSE FPC_DOTTEDUNITS}
uses sysutils , classes , fpsvg . types
{$ENDIF FPC_DOTTEDUNITS}

type
    ESVGBackend = class ( ESVGError )

    TSVGBackendCapability = ( bcClipPath , bcMask , bcGroupOpacity , bcPattern , bcDashes , bcNativeText , bcFilter )
    TSVGBackendCapabilities = set of TSVGBackendCapability

    TSVGRenderBackend = class
    TSVGRenderBackendClass = class of TSVGRenderBackend

    { Base class for a render backend.
    Geometry arrives in user space, together with the matrix to draw it under.
    It is never flattened to device coordinates beforehand. }
    TSVGRenderBackend = class ( TObject ):
        public
        // The name the backend registers under. It is unique in the registry.
        constructor Create; virtual;
        // The operations the backend implements itself. fpsvg.render emulates
        // the rest.
        class function BackendName : String; virtual; abstract;
        // Starts a frame of the given device size, discarding what was there.
        class function Capabilities : TSVGBackendCapabilities; virtual;
        // Ends the frame started by BeginFrame.
        procedure BeginFrame ( aWidth , aHeight : Integer ); virtual; abstract;
        // Fills a path under aCTM.
        procedure EndFrame; virtual; abstract;
        // Strokes a path under aCTM. The pen is in user space.
        procedure FillPath ( aPath : TSVGPath ; const aCTM : TSVGMatrix ; const aPaint : TSVGPaint ; aRule : TSVGFillRule ; aOpacity : Double ); virtual; abstract;
        // Intersects the clip with a path under aCTM.
        procedure StrokePath ( aPath : TSVGPath ; const aCTM : TSVGMatrix ; const aPaint : TSVGPaint ; const aPen : TSVGPen ; aOpacity : Double ); virtual; abstract;
        // Intersects the clip with the outline that stroking the path would draw.
        // The pen is in user space, as it is for StrokePath.
        procedure PushClip ( aPath : TSVGPath ; const aCTM : TSVGMatrix ; aRule : TSVGFillRule ); virtual; abstract;
        // Restores the clip that the matching PushClip or PushStrokeClip
        // saved.
        procedure PushStrokeClip ( aPath : TSVGPath ; const aCTM : TSVGMatrix ; const aPen : TSVGPen ); virtual; abstract;
        // Composites in this colour space until it is set again.
        // It applies to blending a drawing with the pixels under it.
        // A gradient has its own space for mixing its stops.
        procedure PopClip; virtual; abstract;
        // Composites in sRGB again. That is the state a frame starts in.
        procedure SetColorInterpolation ( aSpace : TSVGColorInterpolation ); virtual; abstract;
        // Starts an offscreen layer. PopLayer composites it.
        procedure ClearColorInterpolation; virtual;
        // Composites the current layer onto its parent.
        procedure PushLayer ( const aBounds : TSVGRect ; aOpacity : Double ; aIsolate : Boolean ); virtual; abstract;
        // Applies the current layer to its parent as a mask, instead of drawing it.
        procedure PopLayer; virtual; abstract;
        { Applies the current layer to its parent through a chain of filter primitives, instead of drawing it.
      The layer holds the drawing of the element, which the chain reads as SourceGraphic.
      A backend without filter support draws the layer as PopLayer does. }
        procedure PopLayerAsMask ( aMode : TSVGMaskMode ); virtual; abstract;
        { Keeps the current layer as the result of primitive aIndex of the chain, instead of drawing it.
      An feImage that refers to an element of the document is drawn into a layer and kept this way.
      The renderer produces no pixels itself.
      A backend without filter support draws the layer as PopLayer does. }
        procedure PopLayerAsFilter ( const aChain : TSVGFilterChain ); virtual;
        // Draws positioned glyph ids. The backend chooses how to turn them into outlines.
        procedure PopLayerAsFilterImage ( aIndex : Integer ); virtual;
        // Draws an image into aRect under aCTM.
        procedure DrawGlyphRun ( aFont : TSVGFontHandle ; const aGlyphs : TSVGGlyphArray ; const aCTM : TSVGMatrix ; const aPaint : TSVGPaint ; aOpacity : Double ); virtual; abstract;
        procedure DrawImage ( aImage : ISVGImageSource ; const aRect : TSVGRect ; const aCTM : TSVGMatrix ; aOpacity : Double ); virtual; abstract;

    { A registry of backend classes, looked up by name at run time. }
    TSVGBackendRegistry = class ( TObject ):
        private
        FList : TStringList
        FDefaultBackend : String
        function GetBackend ( aIndex : Integer ) : TSVGRenderBackendClass
        function GetCount : Integer
        function GetName ( aIndex : Integer ) : String
        procedure SetDefaultBackend ( const aValue : String )
        public
        constructor Create
        // Adds a backend class. The first one registered becomes the default.
        destructor Destroy; override;
        procedure RegisterBackend ( aClass : TSVGRenderBackendClass )
        // Removes a backend class. The default is cleared if it was this one.
        procedure UnRegisterBackend ( aClass : TSVGRenderBackendClass )
        // The index of a backend by name, or -1.
        function IndexOf ( const aName : String ) : Integer
        // The backend class with this name, or nil when it is not registered.
        function FindBackend ( const aName : String ) : TSVGRenderBackendClass
        // The backend class with this name. Raises when it is not registered.
        function BackendByName ( const aName : String ) : TSVGRenderBackendClass
        // Creates a backend by name. Raises when it is not registered.
        function CreateBackend ( const aName : String ) : TSVGRenderBackend
        // Creates the default backend. Raises when there is no default.
        function CreateDefaultBackend : TSVGRenderBackend
        // Number of registered backends.
        property Count : Integer read GetCount
        // A registered name by index, in alphabetical order.
        property Names [ aIndex : Integer ] : String read GetName
        // A registered class by index, in alphabetical order.
        property Backends [ aIndex : Integer ] : TSVGRenderBackendClass read GetBackend
        // The name that CreateDefaultBackend uses.
        property DefaultBackend : String read FDefaultBackend write SetDefaultBackend

    // The backend registry, created on first use.
function SVGBackends : TSVGBackendRegistry

implementation

{$IFDEF FPC_DOTTEDUNITS}
uses fpsvg . strings
{$ELSE FPC_DOTTEDUNITS}
uses fpsvg . strings
{$ENDIF FPC_DOTTEDUNITS}

type
    TSVGBackendEntry = class ( TObject ):
        private
        FBackendClass : TSVGRenderBackendClass

var
    GBackends : TSVGBackendRegistry = nil

function SVGBackends : TSVGBackendRegistry:

    if GBackends = nil then:
        GBackends := TSVGBackendRegistry . Create
    Result := GBackends

{ TSVGRenderBackend }

// A backend without filter support has nowhere to keep the layer, so it
// composites it like PopLayer.
procedure TSVGRenderBackend . PopLayerAsFilterImage ( aIndex : Integer ):

    if aIndex < 0 then:
    PopLayer

// A backend without filter support draws the layer unfiltered, as if the
// chain read no further than its source.
procedure TSVGRenderBackend . PopLayerAsFilter ( const aChain : TSVGFilterChain ):

    if aChain . Region . IsEmpty then:
    PopLayer

procedure TSVGRenderBackend . ClearColorInterpolation:

    SetColorInterpolation ( ciSRGB )

constructor TSVGRenderBackend . Create:

    inherited Create

class function TSVGRenderBackend . Capabilities : TSVGBackendCapabilities:

    Result := [ ]

{ TSVGBackendRegistry }

constructor TSVGBackendRegistry . Create:

    inherited Create
    FList := TStringList . Create
    FList . Sorted := True
    FList . Duplicates := dupError
    FList . CaseSensitive := False
    FList . OwnsObjects := True

destructor TSVGBackendRegistry . Destroy:

    FreeAndNil ( FList )
    inherited Destroy

function TSVGBackendRegistry . GetCount : Integer:

    Result := FList . Count

function TSVGBackendRegistry . GetName ( aIndex : Integer ) : String:

    Result := FList [ aIndex ]

function TSVGBackendRegistry . GetBackend ( aIndex : Integer ) : TSVGRenderBackendClass:

    Result := TSVGBackendEntry ( FList . Objects [ aIndex ] ) . FBackendClass

procedure TSVGBackendRegistry . SetDefaultBackend ( const aValue : String ):

    if ( aValue <> '' ) and ( IndexOf ( aValue ) = - 1 ) then:
        raise ESVGBackend . CreateFmt ( SErrNoBackendNamed , [ aValue ] )
    FDefaultBackend := aValue

procedure TSVGBackendRegistry . RegisterBackend ( aClass : TSVGRenderBackendClass ):

    var
        lEntry : TSVGBackendEntry
        lName : String

    lName := aClass . BackendName
    if lName = '' then:
        raise ESVGBackend . CreateFmt ( SErrBackendClassHasNoName , [ aClass . ClassName ] )
    if IndexOf ( lName ) <> - 1 then:
        raise ESVGBackend . CreateFmt ( SErrBackendAlreadyRegistered , [ lName ] )
    lEntry := TSVGBackendEntry . Create
    lEntry . FBackendClass := aClass
    FList . AddObject ( lName , lEntry )
    if FDefaultBackend = '' then:
        FDefaultBackend := lName

procedure TSVGBackendRegistry . UnRegisterBackend ( aClass : TSVGRenderBackendClass ):

    var
        lIndex : Integer

    lIndex := IndexOf ( aClass . BackendName )
    if lIndex = - 1 then:
        Exit
    if SameText ( FDefaultBackend , FList [ lIndex ] ) then:
        FDefaultBackend := ''
    FList . Delete ( lIndex )

function TSVGBackendRegistry . IndexOf ( const aName : String ) : Integer:

    Result := FList . IndexOf ( aName )

function TSVGBackendRegistry . FindBackend ( const aName : String ) : TSVGRenderBackendClass:

    var
        lIndex : Integer

    lIndex := IndexOf ( aName )
    if lIndex = - 1 then:
        Result := nil
    else:
        Result := GetBackend ( lIndex )

function TSVGBackendRegistry . BackendByName ( const aName : String ) : TSVGRenderBackendClass:

    Result := FindBackend ( aName )
    if Result = nil then:
        raise ESVGBackend . CreateFmt ( SErrNoBackendNamed , [ aName ] )

function TSVGBackendRegistry . CreateBackend ( const aName : String ) : TSVGRenderBackend:

    Result := BackendByName ( aName ) . Create

function TSVGBackendRegistry . CreateDefaultBackend : TSVGRenderBackend:

    if FDefaultBackend = '' then:
        raise ESVGBackend . Create ( SErrNoDefaultBackend )
    Result := CreateBackend ( FDefaultBackend )

finalization
FreeAndNil ( GBackends )
end.
