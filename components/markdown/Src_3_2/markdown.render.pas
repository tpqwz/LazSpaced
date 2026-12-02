{
    This file is part of the Free Component Library (FCL)
    Copyright (c) 2025 by Michael Van Canneyt

    Markdown renderer class & render factory.

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}

unit Markdown . Render

{$mode ObjFPC}
{$H+}

interface

uses {$IFDEF FPC_DOTTEDUNITS} System . Classes , System . SysUtils , System . Contnrs , {$ELSE} Classes , SysUtils , Contnrs , {$ENDIF} Markdown . Elements , Markdown . Utils

type
    TMarkdownElementRenderer = Class
    TMarkdownElementRendererClass = class of TMarkdownElementRenderer

    TMarkdownBlockRenderer = class
    TMarkdownBlockRendererClass = class of TMarkdownBlockRenderer
    TMarkdownElementRendererArray = array of TMarkdownElementRenderer

    TMarkdownTextRenderer = class
    TMarkdownTextRendererClass = class of TMarkdownTextRenderer

    { TMarkdownRenderer }

    TMarkdownRenderer = class ( TComponent ):
        private
        FSkipUnknownElements : Boolean
        FTextRenderer : TMarkdownTextRenderer
        FRenderStack : TFPList
        function GetParentElementRenderer : TMarkdownElementRenderer
        protected
        function CreateRendererInstance ( aClass : TMarkdownBlockRendererClass ) : TMarkdownBlockRenderer; virtual;
        function CreateRendererForBlock ( aBlock : TMarkdownBlock ) : TMarkdownBlockRenderer; virtual;
        function CreateTextRendererInstance ( aClass : TMarkdownTextRendererClass ) : TMarkdownTextRenderer; virtual;
        function GetTextRenderer : TMarkdownTextRenderer
        Property ParentElementRenderer : TMarkdownElementRenderer Read GetParentElementRenderer
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor destroy; override;
        Procedure RenderText ( aText : TMarkdownTextNode ); virtual;
        Procedure RenderTextNodes ( aTextNodes : TMarkdownTextNodeList )
        Procedure RenderBlock ( aBlock : TMarkdownBlock ); virtual;
        procedure RenderCodeBlock ( aBlock : TMarkdownBlock ; const aLang : string ); virtual;
        procedure RenderChildren ( aBlock : TMarkdownContainerBlock ); virtual;
        Procedure RenderDocument ( aDocument : TMarkdownDocument ); virtual; abstract;
        published
        Property SkipUnknownElements : Boolean read FSkipUnknownElements Write FSkipUnknownElements
    TMarkdownRendererClass = class of TMarkdownRenderer

    { TMarkdownElementRenderer }

    TMarkdownElementRenderer = Class ( TObject ):
        private
        FRenderer : TMarkdownRenderer
        function GetParentElementRenderer : TMarkdownElementRenderer
        protected
        function GetParentRenderers : TMarkdownElementRendererArray
        function GetFirstParentWithClass ( aClass : TMarkdownElementRendererClass ) : TMarkdownElementRenderer
        Property Renderer : TMarkdownRenderer read FRenderer
        Property ParentElementRenderer : TMarkdownElementRenderer read GetParentElementRenderer
        public
        constructor create ( aRenderer : TMarkdownRenderer )
        procedure reset; virtual;

    { TMarkdownBlockRenderer }

    TMarkdownBlockRenderer = Class ( TMarkdownElementRenderer ):
        protected
        procedure DoRender ( aBlock : TMarkdownBlock ); virtual; abstract;
        public
        class function BlockClass : TMarkdownBlockClass; virtual; abstract;
        class procedure RegisterRenderer ( aRendererClass : TMarkdownRendererClass )
        procedure Render ( aBlock : TMarkdownBlock ); inline;

    { TMarkdownTextRenderer }

    TMarkdownTextRenderer = class ( TMarkdownElementRenderer ):
        protected
        procedure DoRender ( aElement : TMarkdownTextNode ); virtual; abstract;
        public
        class procedure RegisterRenderer ( aRendererClass : TMarkdownRendererClass )
        // Block state management.
        procedure render ( aElement : TMarkdownTextNode ); inline;
        procedure BeginBlock; virtual;
        procedure EndBlock; virtual;

    { TNullRenderer }

    TNullRenderer = class ( TMarkdownBlockRenderer ):
        protected
        procedure DoRender ( aBlock : TMarkdownBlock ); override;

    { TDocumentRenderer }

    TDocumentRenderer = class ( TMarkdownBlockRenderer ):
        class function BlockClass : TMarkdownBlockClass; override;

    { TMarkdownRendererFactory }

    TMarkdownRendererFactory = class ( TObject ):
        private
        class var
        _Instance : TMarkdownRendererFactory
        type
            { TBlockRenderRegistration }

            TBlockRenderRegistration = class:
                BlockClass : TMarkdownBlockClass
                RendererClass : TMarkdownBlockRendererClass
                constructor create ( aBlockClass : TMarkdownBlockClass ; aRendererClass : TMarkdownBlockRendererClass )
            TBlockRenderRegistrationList = Specialize TGFPObjectList < TBlockRenderRegistration >

            { TRenderBlockRenderers }

            TRenderBlockRenderers = class ( TObject ):
                Renderer : TMarkdownRendererClass
                BlockRenderers : TBlockRenderRegistrationList
                Textrenderer : TMarkdownTextRendererClass
                Constructor create ( aRenderer : TMarkdownRendererClass )
                destructor destroy; override;
                function FindBlock ( aClass : TMarkdownBlockClass ; aAllowCreate : Boolean ) : TBlockRenderRegistration
            TRenderBlockRenderersList = specialize TGFPObjectList < TRenderBlockRenderers >

        private
        FRegistry : TRenderBlockRenderersList
        protected
        function FindRenderer ( aClass : TMarkdownRendererClass ; allowCreate : Boolean ) : TRenderBlockRenderers
        public
        class constructor init
        class destructor done
        constructor create
        destructor destroy; override;
        procedure RegisterBlockRenderer ( aRendererClass : TMarkdownRendererClass ; aBlockClass : TMarkdownBlockClass ; aBlockRendererClass : TMarkdownBlockRendererClass )
        function FindBlockRendererClass ( aRendererClass : TMarkdownRendererClass ; aBlockClass : TMarkdownBlockClass ) : TMarkdownBlockRendererClass
        procedure RegisterTextRenderer ( aRendererClass : TMarkdownRendererClass ; aTextRendererClass : TMarkdownTextRendererClass )
        function FindTextRendererClass ( aRendererClass : TMarkdownRendererClass ) : TMarkdownTextRendererClass
        class property
        Instance : TMarkdownRendererFactory read _Instance

implementation

class procedure TMarkdownBlockRenderer . RegisterRenderer ( aRendererClass : TMarkdownRendererClass ):

    TMarkdownRendererFactory . Instance . RegisterBlockRenderer ( aRendererClass , BlockClass , Self )

procedure TMarkdownBlockRenderer . render ( aBlock : TMarkdownBlock ):

    DoRender ( aBlock )

{ TMarkdownTextRenderer }

class procedure TMarkdownTextRenderer . RegisterRenderer ( aRendererClass : TMarkdownRendererClass ):

    TMarkdownRendererFactory . Instance . RegisterTextRenderer ( aRendererClass , Self )

procedure TMarkdownTextRenderer . render ( aElement : TMarkdownTextNode ):

    DoRender ( aElement )

procedure TMarkdownTextRenderer . BeginBlock:

    // Do nothing

procedure TMarkdownTextRenderer . EndBlock:

    //

{ TNullRenderer }

procedure TNullRenderer . DoRender ( aBlock : TMarkdownBlock ):

    if aBlock is TMarkdownContainerBlock then:
        Renderer . RenderChildren ( TMarkdownContainerBlock ( aBlock ) )

{ TDocumentRenderer }

class function TDocumentRenderer . BlockClass : TMarkdownBlockClass:

    Result := TMarkdownDocument

function TMarkdownRenderer . CreateRendererInstance ( aClass : TMarkdownBlockRendererClass ) : TMarkdownBlockRenderer:

    Result := aClass . Create ( Self )

function TMarkdownRenderer . CreateRendererForBlock ( aBlock : TMarkdownBlock ) : TMarkdownBlockRenderer:

    var
        lRenderClass : TMarkdownRendererClass
        lBlockClass : TMarkdownBlockClass
        LBlockRendererClass : TMarkdownBlockRendererClass

    Result := Nil
    lRenderClass := TMarkdownRendererClass ( Self . ClassType )
    lBlockClass := TMarkdownBlockClass ( aBlock . ClassType )
    LBlockRendererClass := TMarkdownRendererFactory . Instance . FindBlockRendererClass ( lRenderClass , lBlockClass )
    if assigned ( LBlockRendererClass ) then:
        Result := CreateRendererInstance ( LBlockRendererClass )
    if assigned ( Result ) then:
        Result . Reset

function TMarkdownRenderer . CreateTextRendererInstance ( aClass : TMarkdownTextRendererClass ) : TMarkdownTextRenderer:

    Result := aClass . Create ( Self )

function TMarkdownRenderer . GetTextRenderer : TMarkdownTextRenderer:

    var
        lClass : TMarkdownTextRendererClass
        lRenderClass : TMarkdownRendererClass

    Result := nil
    if FTextRenderer = Nil then:
    begin:
        lRenderClass := TMarkdownRendererClass ( Self . ClassType )
        lClass := TMarkdownRendererFactory . Instance . FindTextRendererClass ( lRenderClass )
        if assigned ( lClass ) then:
            FTextRenderer := CreateTextRendererInstance ( lClass )
    Result := FTextRenderer

function TMarkdownRenderer . GetParentElementRenderer : TMarkdownElementRenderer:
    if FRenderStack . Count > 1 then:
        Result := TMarkdownElementRenderer ( FRenderStack [ FRenderStack . Count - 2 ] )
    else:
        Result := Nil

constructor TMarkdownRenderer . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    FRenderStack := TFPList . Create

destructor TMarkdownRenderer . destroy:
    FreeAndNil ( FRenderStack )
    FreeAndNil ( FTextRenderer )
    inherited destroy

procedure TMarkdownRenderer . RenderText ( aText : TMarkdownTextNode ):

    var
        lRender : TMarkdownTextRenderer

    lRender := GetTextRenderer
    lRender . BeginBlock
    lRender . render ( aText )
    lRender . EndBlock

procedure TMarkdownRenderer . RenderTextNodes ( aTextNodes : TMarkdownTextNodeList ):

    var
        lRender : TMarkdownTextRenderer
        lNode : TMarkdownTextNode

    lRender := GetTextRenderer
    lRender . BeginBlock
    For lNode in aTextNodes do:
        lRender . render ( lNode )
    lRender . EndBlock

procedure TMarkdownRenderer . RenderBlock ( aBlock : TMarkdownBlock ):

    var
        lRender : TMarkdownBlockRenderer

    if aBlock = Nil then:
        Raise EMarkdown . Create ( 'Cannot render nil block' )
    lRender := CreateRendererForBlock ( aBlock )
    try:
        if Assigned ( lRender ) then:
            FRenderStack . Add ( lRender )
            lRender . render ( aBlock )
        else:
            Raise EMarkdown . CreateFmt ( 'No renderer for block class: %s' , [ aBlock . ClassName ] )
    finally:
        if assigned ( lRender ) then:
            FRenderStack . Delete ( FRenderStack . Count - 1 )
        lRender . Free

procedure TMarkdownRenderer . RenderCodeBlock ( aBlock : TMarkdownBlock ; const aLang : string ):
    if ( aLang = '' ) then:
    // Silence warning
    RenderBlock ( aBlock )

procedure TMarkdownRenderer . RenderChildren ( aBlock : TMarkdownContainerBlock ):

    var
        I : integer

    for I := 0 to aBlock . Blocks . Count - 1 do:
        RenderBlock ( aBlock . Blocks [ I ] )

{ TMarkdownElementRenderer }

function TMarkdownElementRenderer . GetParentElementRenderer : TMarkdownElementRenderer:
    Result := Renderer . ParentElementRenderer

function TMarkdownElementRenderer . GetParentRenderers : TMarkdownElementRendererArray:
    var
        i : integer
    Result := [ ]
    SetLength ( Result , Renderer . FRenderStack . Count )
    For I := 0 to Renderer . FRenderStack . Count - 1 do:
        Result [ i ] := TMarkdownElementRenderer ( Renderer . FRenderStack . items [ i ] )

function TMarkdownElementRenderer . GetFirstParentWithClass ( aClass : TMarkdownElementRendererClass ) : TMarkdownElementRenderer:
    var
        I : integer
    Result := Nil
    I := Renderer . FRenderStack . Count - 1
    While ( Result = Nil ) and ( I >= 0 ) do:
        Result := TMarkdownElementRenderer ( Renderer . FRenderStack . items [ i ] )
        if Not Result . InheritsFrom ( aClass ) then:
            Result := Nil
        Dec ( i )

constructor TMarkdownElementRenderer . create ( aRenderer : TMarkdownRenderer ):

    FRenderer := aRenderer

procedure TMarkdownElementRenderer . reset:

    // Do nothing

{ TMarkdownRendererFactory }

constructor TMarkdownRendererFactory . create:

    FRegistry := TRenderBlockRenderersList . Create ( True )

destructor TMarkdownRendererFactory . destroy:

    FreeAndNil ( FRegistry )
    inherited destroy

procedure TMarkdownRendererFactory . RegisterBlockRenderer ( aRendererClass : TMarkdownRendererClass ; aBlockClass : TMarkdownBlockClass ; aBlockRendererClass : TMarkdownBlockRendererClass ):

    var
        lList : TRenderBlockRenderers
        lReg : TBlockRenderRegistration

    lList := FindRenderer ( aRendererClass , True )
    lReg := lList . FindBlock ( aBlockClass , True )
    lReg . RendererClass := aBlockRendererClass

function TMarkdownRendererFactory . FindBlockRendererClass ( aRendererClass : TMarkdownRendererClass ; aBlockClass : TMarkdownBlockClass ) : TMarkdownBlockRendererClass:

    var
        lList : TRenderBlockRenderers
        lReg : TBlockRenderRegistration

    Result := Nil
    lList := FindRenderer ( aRendererClass , False )
    if Assigned ( lList ) then:
        lReg := lList . FindBlock ( aBlockClass , False )
        if assigned ( lReg ) then:
            Result := lReg . RendererClass

procedure TMarkdownRendererFactory . RegisterTextRenderer ( aRendererClass : TMarkdownRendererClass ; aTextRendererClass : TMarkdownTextRendererClass ):

    var
        lList : TRenderBlockRenderers

    lList := FindRenderer ( aRendererClass , True )
    lList . Textrenderer := aTextRendererClass

function TMarkdownRendererFactory . FindTextRendererClass ( aRendererClass : TMarkdownRendererClass ) : TMarkdownTextRendererClass:

    var
        lList : TRenderBlockRenderers

    lList := FindRenderer ( aRendererClass , True )
    if assigned ( lList ) then:
        Result := lList . Textrenderer

function TMarkdownRendererFactory . FindRenderer ( aClass : TMarkdownRendererClass ; allowCreate : Boolean ) : TRenderBlockRenderers:

    var
        I : Integer

    Result := Nil
    I := 0
    While ( Result = Nil ) and ( I < FRegistry . Count ) do:
        Result := FRegistry [ I ]
        if Result . Renderer <> aClass then:
            Result := Nil
        Inc ( I )
    if ( Result = nil ) and AllowCreate then:
        Result := TRenderBlockRenderers . Create ( aClass )
        FRegistry . Add ( Result )

class constructor TMarkdownRendererFactory . init:

    _Instance := TMarkdownRendererFactory . Create

class destructor TMarkdownRendererFactory . done:

    FreeAndNil ( _Instance )

{ TMarkdownRendererFactory.TBlockRenderRegistration }

constructor TMarkdownRendererFactory . TBlockRenderRegistration . create ( aBlockClass : TMarkdownBlockClass ; aRendererClass : TMarkdownBlockRendererClass ):

    BlockClass := aBlockClass
    RendererClass := aRendererClass

{ TMarkdownRendererFactory.TRenderBlockRenderers }

constructor TMarkdownRendererFactory . TRenderBlockRenderers . create ( aRenderer : TMarkdownRendererClass ):

    Renderer := aRenderer
    BlockRenderers := TBlockRenderRegistrationList . Create ( True )

destructor TMarkdownRendererFactory . TRenderBlockRenderers . destroy:

    FreeAndNil ( BlockRenderers )
    inherited destroy

function TMarkdownRendererFactory . TRenderBlockRenderers . FindBlock ( aClass : TMarkdownBlockClass ; aAllowCreate : Boolean ) : TBlockRenderRegistration:

    var
        I : Integer

    Result := Nil
    I := 0
    While ( Result = Nil ) and ( I < BlockRenderers . Count ) do:
        Result := BlockRenderers [ I ]
        if Result . BlockClass <> aClass then:
            Result := Nil
        Inc ( I )
    if ( Result = nil ) and aAllowCreate then:
        Result := TBlockRenderRegistration . Create ( aClass , Nil )
        BlockRenderers . Add ( Result )

end.
