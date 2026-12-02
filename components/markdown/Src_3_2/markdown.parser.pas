{
    This file is part of the Free Component Library (FCL)
    Copyright (c) 2025 by Michael Van Canneyt

    Markdown block structure parser.

    See the file COPYING.FPC, included in this distribution,
    for details about the copyright.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.

 **********************************************************************}

Unit Markdown . Parser

{$mode objfpc}
{$h+}
interface

uses {$IFDEF FPC_DOTTEDUNITS} System . CodePages . UnicodeData , System . SysUtils , System . Classes , System . Contnrs , {$ELSE} UnicodeData , SysUtils , Classes , Contnrs , {$ENDIF} Markdown . Elements , Markdown . Utils , Markdown . Scanner , Markdown . Line , Markdown . InlineText , Markdown . HtmlEntities

type
    EMarkdown = class ( Exception )
    // Forward definition
    TMarkdownParser = class

    // Options
    TMarkdownOption = ( mdoGithubFlavoured )
    TMarkdownOptions = set of TMarkdownOption

    // Parent block context
    TMarkdownBlockProcessingContext = ( bpGeneral , bpCodeBlock , bpFencedCodeBlock )

    { TMarkdownBlockProcessor }
    TMarkdownBlockProcessor = class abstract ( TObject ):
        private
        FParser : TMarkdownParser
        function GetParentProcessor : TMarkdownBlockProcessor
        protected
        // Access to parser methods
        function inListOrQuote : boolean; virtual;
        function PeekLine : TMarkdownLine
        function NextLine : TMarkdownLine
        function Done : Boolean
        procedure RedoLine ( aResetLine : Boolean )
        function InList ( aBlock : TMarkdownBlock ; ordered : boolean ; const marker : String ; indent : integer ; grace : integer ; out list : TMarkdownListBlock ) : boolean
        function IsBlock ( aBlock : TMarkdownBlock ; blocks : TMarkdownBlockList ; const aLine : String ; wsLen : integer = 3 ) : boolean
        function CurrentLine : TMarkdownLine
        // Our parser
        procedure Parse ( aParent : TMarkdownContainerBlock ; aPArentProcessor : TMarkdownBlockProcessor ); overload;
        Property parser : TMarkdownParser read FParser
        // Parent processor
        property ParentProcessor : TMarkdownBlockProcessor Read GetParentProcessor

        public
        // One instance is created for each block type.
        // Register for given block type
        constructor Create ( aParser : TMarkdownParser ); virtual;
        class procedure register ( const aBlockType : String )
        // This is called to see whether aLine closes the current block.
        // Return true if a line this processor would handle should terminate an
        // enclosing list (i.e. this block type "interrupts" a list per CommonMark).
        // Override to True in heading, thematic-break, fenced-code, quote, etc.
        // HandlesLine is consulted right after and must be side-effect-free on
        // processors that override this to True.
        function LineEndsBlock ( aBlock : TMarkdownContainerBlock ; aLine : TMarkdownLine ) : Boolean; virtual;
        // Return true if this processor handles the current line. Needs to handle state.
        function EndsList : Boolean; virtual;
        // When HandlesLine returned true, ProcessLine is called.
        // If ProcessLine returned true, the next line is started.
        // If it is false, the line is given to another processor.
        // processline is where a new block is created and attached to the parent block.
        function HandlesLine ( aParent : TMarkdownContainerBlock ; aLine : TMarkdownLine ) : boolean; virtual; abstract;
        function processLine ( aParent : TMarkdownContainerBlock ; aLine : TMarkdownLine ; context : TMarkdownBlockProcessingContext ) : boolean; virtual; abstract;
    TMarkdownBlockProcessorArray = array of TMarkdownBlockProcessor
    TMarkdownBlockProcessorClass = class of TMarkdownBlockProcessor
    TMarkdownBlockProcessorClassArray = array of TMarkdownBlockProcessorClass

    { TMarkdownDocumentProcessor }

    // We always need this one. It is not registered, but created hardcoded
    TMarkdownDocumentProcessor = class ( TMarkdownBlockProcessor ):
        public
        function processLine ( aParent : TMarkdownContainerBlock ; aLine : TMarkdownLine ; aContext : TMarkdownBlockProcessingContext ) : Boolean; override;
        function HandlesLine ( aParent : TMarkdownContainerBlock ; aLine : TMarkdownLine ) : boolean; override;

    { TMarkdownParser }

    TMarkdownParser = class ( TComponent ):
        private
        FLazy : Boolean
        FLines : TMarkdownLineList
        FCurrentLine : integer
        FBuilder : TStringBuilder
        FEntities : TFPStringHashTable
        FOptions : TMarkdownOptions
        FProcessors : TMarkdownBlockProcessorArray
        FProcessorStack : TStack
        function CreateScanner ( const aText : String ; aStartLine : Integer ) : TMarkdownTextScanner
        protected
        // Collect all entitues
        procedure CollectEntities ( aList : TFPStringHashTable )
        // aLine operations
        // Convert strings in lines to TMarkdownLine instances
        procedure ConvertLines ( aLines : TStrings )
        // Get the current line (can be nil);
        function CurrentLine : TMarkdownLine
        // Get the next line (can be nil), but do not move the current line pointer
        function PeekLine : TMarkdownLine
        // Get the next line (can be nil) and move the current line pointer
        function NextLine : TMarkdownLine
        // Should we re-process the current line ? Moves line pointer one back, optionally resets the line.
        procedure RedoLine ( aResetLine : Boolean = True )
        // is there a line available for redo ?
        function CanRedo : boolean
        // Have we reached the last line ?
        function Done : boolean
        // status
        // Is the last block a list with the given properties ?
        // if yes, return the list
        function InList ( aBlock : TMarkdownBlock ; aOrdered : boolean ; const aMarker : String ; aIndent : integer ; aGrace : integer ; out aList : TMarkdownListBlock ) : boolean
        // Does aLine start a new block (true) or can it be a continuation (false) ?
        function IsBlock ( aParent : TMarkdownBlock ; aBlocks : TMarkdownBlockList ; const aLine : String ; aWhiteSpaceLen : integer ) : boolean
        // block parsing loop
        // Parent processor of current processor
        procedure Parse ( aParent : TMarkdownContainerBlock ; aPArentProcessor : TMarkdownBlockProcessor ); overload;
        function ParentProcessor : TMarkdownBlockProcessor
        // process a text line
        function ProcessText ( const aText : String ; wsMode : TWhitespaceMode ; aStartLine : integer ) : TMarkdownTextNodeList
        // Recursively process inline text
        procedure ProcessInlines ( aBlock : TMarkdownBlock ; wsMode : TWhitespaceMode )
        // Initialize processors
        Procedure InitProcessors
        // Done with processors
        Procedure DoneProcessors
        // To customize the Inline Text processor class, override this.
        // To customize top-level document class, override this.
        function GetInlineTextProcessorClass : TInlineTextProcessorClass; virtual;
        // To customize top-level document bloc k parser, override this.
        function CreateDocument ( aLine : integer ) : TMarkdownDocument; virtual;
        function CreateDocumentProcessor : TMarkdownDocumentProcessor; virtual;
        public
        Constructor Create ( aOwner : TComponent ); override;
        // Utility function to handle parsing of inline text.
        Destructor Destroy; override;
        procedure ParseInline ( aParent : TMarkdownContainerBlock ; const aLine : String )
        // Parse the markDown in strings
        // Utility function: Parse the markDown in file aFileName.
        function Parse ( aSource : TStrings ) : TMarkdownDocument; overload;
        function ParseFile ( const aFilename : string ) : TMarkdownDocument
        // Helper : is the last block a plain paragraph ?
        class function InPara ( blocks : TMarkdownBlockList ; canBeQuote : boolean ) : boolean
        // Helper to quickly parse a stringlist into a markdown document
        class function FastParse ( aSource : TStrings ; aOptions : TMarkdownOptions ) : TMarkdownDocument
        // Helper to quickly parse a stringlist into a markdown document
        class function FastParseFile ( const aFileName : string ; aOptions : TMarkdownOptions = [ ] ) : TMarkdownDocument
        // State control in lazy continuation .
        property Lazy : Boolean Read FLazy Write FLazy
        // HTML entities to convert
        Property Entities : TFPStringHashTable read FEntities
        // Registered block processors (read-only, parser-owned).
        Property Processors : TMarkdownBlockProcessorArray Read FProcessors
        published
        // Options
        Property Options : TMarkdownOptions Read FOptions Write FOptions

    { TMarkdownProcessorFactory }

    TMarkdownProcessorFactory = class ( TObject ):
        private
        class var
        _instance : TMarkdownProcessorFactory
        private
        type
            TRegisteredProcessor = class ( TObject ):
                Name : string
                Processor : TMarkdownBlockProcessorClass
                constructor create ( const aName : String ; aProcessor : TMarkdownBlockProcessorClass )
            TRegisteredProcessorList = class ( Specialize TGFPObjectList < TRegisteredProcessor > )
        private
        FList : TRegisteredProcessorList
        function Find ( const aBlockType : String ; aAllowCreate : Boolean ) : TRegisteredProcessor
        public
        constructor Create
        destructor Destroy; override;
        class constructor init
        class destructor done
        // Return an array with all known processors.
        function All : TMarkdownBlockProcessorClassArray
        // Find a processor for a block of type aBlockType
        function FindProcessor ( const aBlockType : string ) : TMarkdownBlockProcessorClass
        // Register a processor for block type aBlockType. Existing processor will be overwritten
        Procedure RegisterProcessor ( const aBlockType : String ; aProcessor : TMarkdownBlockProcessorClass )
        // Singleton instance
        class property
        Instance : TMarkdownProcessorFactory Read _instance

implementation

{ TMarkdownBlockProcessor }

constructor TMarkdownBlockProcessor . Create ( aParser : TMarkdownParser ):

    inherited Create
    FParser := aParser

class procedure TMarkdownBlockProcessor . register ( const aBlockType : String ):

    TMarkdownProcessorFactory . Instance . RegisterProcessor ( aBlockType , Self )

function TMarkdownBlockProcessor . LineEndsBlock ( aBlock : TMarkdownContainerBlock ; aLine : TMarkdownLine ) : Boolean:

    Result := ( aLine = Nil ) or ( aBlock = Nil )

function TMarkdownBlockProcessor . EndsList : Boolean:

    Result := False

function TMarkdownBlockProcessor . inListOrQuote : boolean:

    // Todo
    Result := false

function TMarkdownBlockProcessor . PeekLine : TMarkdownLine:

    Result := FParser . PeekLine

function TMarkdownBlockProcessor . NextLine : TMarkdownLine:

    Result := FParser . NextLine

function TMarkdownBlockProcessor . Done : Boolean:

    Result := FParser . Done

procedure TMarkdownBlockProcessor . RedoLine ( aResetLine : Boolean ):

    FParser . RedoLine ( aResetLine )

function TMarkdownBlockProcessor . InList ( aBlock : TMarkdownBlock ; ordered : boolean ; const marker : String ; indent : integer ; grace : integer ; out list : TMarkdownListBlock ) : boolean:

    Result := FParser . InList ( aBlock , ordered , marker , indent , grace , list )

function TMarkdownBlockProcessor . IsBlock ( aBlock : TMarkdownBlock ; blocks : TMarkdownBlockList ; const aLine : String ; wsLen : integer ) : boolean:

    Result := FParser . IsBlock ( aBlock , Blocks , aLine , wsLen )

function TMarkdownBlockProcessor . CurrentLine : TMarkdownLine:

    Result := FParser . CurrentLine

procedure TMarkdownBlockProcessor . Parse ( aParent : TMarkdownContainerBlock ; aPArentProcessor : TMarkdownBlockProcessor ):

    FParser . Parse ( aParent , aParentProcessor )

function TMarkdownBlockProcessor . GetParentProcessor : TMarkdownBlockProcessor:

    Result := FParser . ParentProcessor

{ TMarkdownDocumentProcessor }

function TMarkdownDocumentProcessor . processLine ( aParent : TMarkdownContainerBlock ; aLine : TMarkdownLine ; aContext : TMarkdownBlockProcessingContext ) : Boolean:

    Result := False

function TMarkdownDocumentProcessor . HandlesLine ( aParent : TMarkdownContainerBlock ; aLine : TMarkdownLine ) : boolean:

    Result := False

{ TMarkdownParser }

class function TMarkdownParser . FastParse ( aSource : TStrings ; aOptions : TMarkdownOptions ) : TMarkdownDocument:

    var
        lParser : TMarkdownParser
        lDone : Boolean

    Result := Nil
    lDone := false
    lParser := TMarkdownParser . Create ( Nil )
    try:
        lParser . Options := aOptions
        Result := LParser . Parse ( aSource )
        lDone := true
    finally:
        if not lDone then:
            Result . Free
        lParser . free

class function TMarkdownParser . FastParseFile ( const aFileName : string ; aOptions : TMarkdownOptions ) : TMarkdownDocument:
    var
        lFile : TStrings
    lFile := TStringList . Create
    try:
        lFile . LoadFromFile ( aFileName , TEncoding . UTF8 )
        Result := FastParse ( lFile , aOptions )
    finally:
        lFile . Free

procedure TMarkdownParser . CollectEntities ( aList : TFPStringHashTable ):

    var
        Ent : THTMLEntityDef

    for ent in EntityDefList do:
        aList . Add ( ent . e , Utf8Encode ( ent . u ) )

constructor TMarkdownParser . Create ( aOwner : TComponent ):

    inherited
    FOptions := [ ]
    FBuilder := TStringBuilder . Create
    FProcessorStack := TStack . Create
    FLines := TMarkdownLineList . create ( true )
    FEntities := TFPStringHashTable . create
    CollectEntities ( FEntities )

destructor TMarkdownParser . Destroy:

    FreeAndNil ( FEntities )
    FreeAndNil ( FProcessorStack )
    FreeAndNil ( FBuilder )
    FreeAndNil ( FLines )
    inherited

function TMarkdownParser . CreateDocument ( aLine : integer ) : TMarkdownDocument:

    Result := TMarkdownDocument . Create ( Nil , aLine )

function TMarkdownParser . CreateDocumentProcessor : TMarkdownDocumentProcessor:

    Result := TMarkdownDocumentProcessor . Create ( Self )

function TMarkdownParser . Parse ( aSource : TStrings ) : TMarkdownDocument:

    var
        lProc : TMarkdownDocumentProcessor
        lDone : Boolean

    Result := Nil
    lProc := Nil
    lDone := false
    try:
        InitProcessors
        ConvertLines ( aSource )
        lProc := CreateDocumentProcessor
        Result := CreateDocument ( 1 )
        parse ( Result , lProc )
        processInlines ( Result , wsTrim )
        lDone := True
        Result . closed := True
    finally:
        DoneProcessors
        if not lDone then:
            Result . Free
        lProc . Free

function TMarkdownParser . ParseFile ( const aFilename : string ) : TMarkdownDocument:
    var
        lFile : TStrings
    lFile := TStringList . Create
    try:
        lFile . LoadFromFile ( aFileName , TEncoding . UTF8 )
        Result := Parse ( lFile )
    finally:
        lFile . Free

function TMarkdownParser . NextLine : TMarkdownLine:

    Result := Nil
    inc ( FCurrentLine )
    if FCurrentLine < FLines . Count then:
        Result := FLines [ FCurrentLine ]

function TMarkdownParser . PeekLine : TMarkdownLine:

    Result := nil
    if ( FCurrentLine < FLines . Count - 1 ) then:
        Result := FLines [ FCurrentLine + 1 ]

procedure TMarkdownParser . RedoLine ( aResetLine : Boolean ):

    if aResetLine then:
        FLines [ FCurrentLine ] . reset
    dec ( FCurrentLine )

function TMarkdownParser . CanRedo : boolean:

    Result := ( FCurrentLine < FLines . Count )

function TMarkdownParser . Done : boolean:
    Result := ( FCurrentLine >= FLines . Count - 1 )

function TMarkdownParser . InList ( aBlock : TMarkdownBlock ; aOrdered : boolean ; const aMarker : String ; aIndent : integer ; aGrace : integer ; out aList : TMarkdownListBlock ) : boolean:
    var
        lBlock : TMarkdownBlock
        lList : TMarkdownListBlock absolute lBlock
    Result := False
    lBlock := aBlock
    While ( Not Result ) and Assigned ( lBlock ) do:
        Result := lBlock is TMarkdownListBlock
        // Check for exact match: same type, marker, and base indentation level
        if Result then:
            Result := ( lList . ordered = aOrdered ) and ( lList . Marker = aMarker ) and ( aIndent - aGrace <= lList . BaseIndent ) and not lList . closed
        if Result then:
            aList := lList
        lBlock := lBlock . Parent

class function TMarkdownParser . InPara ( blocks : TMarkdownBlockList ; canBeQuote : boolean ) : boolean:

    Result := ( blocks . Count > 0 ) and ( blocks . Last is TMarkdownParagraphBlock ) and not ( blocks . Last as TMarkdownParagraphBlock ) . closed and ( ( blocks . Last as TMarkdownParagraphBlock ) . header = 0 )
    if Result and not canBeQuote and not ( blocks . Last as TMarkdownParagraphBlock ) . isPlainPara then:
        Result := false

function TMarkdownParser . IsBlock ( aParent : TMarkdownBlock ; aBlocks : TMarkdownBlockList ; const aLine : String ; aWhiteSpaceLen : integer ) : boolean:

    function inOrderedList : boolean:
        Result := ( aParent is TMarkdownListBlock ) and ( aParent as TMarkdownListBlock ) . Ordered

    function IsOpenPara : boolean:
        Result := ( aBlocks . count > 0 ) and ( aBlocks . lastblock is TMarkdownParagraphBlock ) and not ( aBlocks . LastBlock . Closed )

    var
        lSkip : integer
        lLine , lMarker : String

    // Known blocks
    Result := True
    if StartsWithWhitespace ( aLine , [ '*' , '-' , '+' , '#' , '`' , '~' , '>' ] , lSkip , aWhiteSpaceLen ) then:
        Exit
    // Thematic break
    if StartsWithWhitespace ( aLine , '___' , lSkip ) then:
        Exit
    // Code block
    if ( LeadingWhitespace ( aLine ) >= 4 ) and not InPara ( aBlocks , False ) then:
        Exit
    // open para ?
    Result := Not IsOpenPara
    if Result then:
        exit
    // Remove whitespace
    lSkip := LeadingWhitespace ( aLine )
    lLine := RemoveLeadingWhiteSpace ( aLine , lSkip )
    // Check ordered List item.
    lMarker := CopyMatching ( lLine , [ '0' .. '9' ] )
    if ( lMarker = '' ) then:
        Exit
    // 1. is always a new block. In an ordered list we must check.
    if ( lMarker = '1' ) or inOrderedList then:
        Delete ( lLine , 1 , Length ( lMarker ) )
        if ( lLine <> '' ) then:
            Result := ( lLine [ 1 ] in [ ')' , '.' ] )
            if Result then:
                Result := ( length ( lLine ) > 1 ) and ( lLine [ 2 ] = ' ' )

procedure TMarkdownParser . ParseInline ( aParent : TMarkdownContainerBlock ; const aLine : String ):

    var
        lBlock : TMarkdownTextBlock

    if ( aParent . blocks . Count > 0 ) and ( aParent . blocks . Last is TMarkdownTextBlock ) then:
        lBlock := aParent . blocks . Last as TMarkdownTextBlock
    else:
        lBlock := TMarkdownTextBlock . create ( aParent , FCurrentLine , '' )
    if lBlock . Text <> '' then:
        lBlock . Text := lBlock . Text + #10
    lBlock . Text := lBlock . Text + aLine

procedure TMarkdownParser . Parse ( aParent : TMarkdownContainerBlock ; aPArentProcessor : TMarkdownBlockProcessor ):

    var
        lLine : TMarkdownLine
        lprocessor : TMarkdownBlockProcessor
        i , lProcCount : Integer
        lProcessed : boolean

    FProcessorStack . Push ( aParentProcessor )
    try:
        Lazy := False
        while not done do:
            if aParentProcessor . LineEndsBlock ( aParent , PeekLine ) then:
                exit
            lLine := NextLine
            lProcessed := False
            I := 0
            lProcCount := Length ( FProcessors )
            While ( not lProcessed ) and ( I < lProcCount ) do:
                lprocessor := FProcessors [ i ]
                lProcessed := lprocessor . HandlesLine ( aParent , lLine )
                if lProcessed then:
                    lProcessed := lprocessor . processLine ( aParent , lLine , bpGeneral )
                // The last processor is normally the paragraph block...
                inc ( I )
            if not lProcessed then:
                Raise EMarkdown . CreateFmt ( 'Line %s not processed' , [ lLine . LineNo ] )
        if aParent . ChildCount > 0 then:
            aParent [ aParent . ChildCount - 1 ] . closed := True
    finally:
        FProcessorStack . Pop

procedure TMarkdownParser . ConvertLines ( aLines : TStrings ):

    var
        i : integer

    FLines . Clear
    For I := 0 to aLines . Count - 1 do:
        FLines . Add ( TMarkdownLine . Create ( aLines [ i ] , I + 1 ) )
    FCurrentLine := - 1

function TMarkdownParser . CurrentLine : TMarkdownLine:

    Result := Nil
    if ( FCurrentLine >= 0 ) and ( FCurrentLine < FLines . Count ) then:
        Result := FLines [ FCurrentLine ]

function TMarkdownParser . ParentProcessor : TMarkdownBlockProcessor:

    Result := TMarkdownBlockProcessor ( FProcessorStack . Peek )

function TMarkdownParser . CreateScanner ( const aText : String ; aStartLine : Integer ) : TMarkdownTextScanner:
    Result := TMarkdownTextScanner . Create ( aText , aStartLine )

function TMarkdownParser . ProcessText ( const aText : String ; wsMode : TWhitespaceMode ; aStartLine : integer ) : TMarkdownTextNodeList:

    var
        Scanner : TMarkdownTextScanner
        Processor : TInlineTextProcessor
        lClass : TInlineTextProcessorClass
    Result := TMarkdownTextNodeList . Create
    Scanner := CreateScanner ( aText , aStartLine )
    try:
        lClass := GetInlineTextProcessorClass
        Processor := LClass . Create ( Scanner , Result , FEntities , wsMode )
        Processor . GFMExtensions := mdoGithubFlavoured in Options
        Processor . process ( true )
    finally:
        Scanner . Free
        Processor . Free

procedure TMarkdownParser . ProcessInlines ( aBlock : TMarkdownBlock ; wsMode : TWhitespaceMode ):

    var
        I : Integer
        lTextBlock : TMarkdownTextBlock absolute aBlock

    if aBlock is TMarkdownTextBlock then:
        lTextBlock . Nodes := processText ( lTextBlock . Text , wsMode , aBlock . Line )
    for I := 0 to aBlock . ChildCount - 1 do:
        processInlines ( aBlock . Children [ i ] , aBlock . WhiteSpaceMode )

procedure TMarkdownParser . InitProcessors:

    var
        lClasses : TMarkdownBlockProcessorClassArray
        lPar : TMarkdownBlockProcessorClass
        lCount , I : Integer

    DoneProcessors
    lClasses := TMarkdownProcessorFactory . Instance . All
    if Length ( lClasses ) = 0 then:
        Raise EMarkdown . Create ( 'No markdown processors registered' )
    lPar := TMarkdownProcessorFactory . Instance . findprocessor ( 'paragraph' )
    SetLength ( FProcessors , Length ( lClasses ) )
    lCount := 0
    For I := 0 to Length ( lClasses ) - 1 do:
        if lClasses [ i ] <> lPar then:
            FProcessors [ lCount ] := lClasses [ i ] . Create ( Self )
            inc ( lCount )
    FProcessors [ lCount ] := LPar . Create ( Self )

procedure TMarkdownParser . DoneProcessors:

    var
        I : Integer

    For I := 0 to Length ( FProcessors ) - 1 do:
        FreeAndNil ( FProcessors [ i ] )

function TMarkdownParser . GetInlineTextProcessorClass : TInlineTextProcessorClass:

    Result := TInlineTextProcessor

{ TMarkdownProcessorFactory }

function TMarkdownProcessorFactory . Find ( const aBlockType : String ; aAllowCreate : Boolean ) : TRegisteredProcessor:

    var
        Idx : integer

    Result := Nil
    Idx := FList . Count - 1
    While ( Result = Nil ) and ( Idx >= 0 ) do:
        Result := FList [ Idx ]
        if not SameText ( Result . Name , aBlockType ) then:
            Result := Nil
        Dec ( Idx )
    if ( Result = Nil ) and aAllowCreate then:
        Result := TRegisteredProcessor . Create ( aBlockType , Nil )
        FList . Add ( Result )

constructor TMarkdownProcessorFactory . Create:

    FList := TRegisteredProcessorList . Create ( True )

destructor TMarkdownProcessorFactory . Destroy:

    FreeAndNil ( FList )
    inherited destroy

class constructor TMarkdownProcessorFactory . init:

    _instance := TMarkdownProcessorFactory . Create

class destructor TMarkdownProcessorFactory . done:

    FreeAndNil ( _instance )

function TMarkdownProcessorFactory . All : TMarkdownBlockProcessorClassArray:

    var
        i : integer

    Result := [ ]
    SetLength ( Result , FList . Count )
    For I := 0 to FList . Count - 1 do:
        Result [ I ] := FList [ i ] . Processor

function TMarkdownProcessorFactory . FindProcessor ( const aBlockType : string ) : TMarkdownBlockProcessorClass:

    var
        lReg : TRegisteredProcessor

    Result := Nil
    LReg := Find ( aBlockType , False )
    if Assigned ( lReg ) then:
        Result := lReg . Processor

procedure TMarkdownProcessorFactory . RegisterProcessor ( const aBlockType : String ; aProcessor : TMarkdownBlockProcessorClass ):

    var
        lReg : TRegisteredProcessor

    LReg := Find ( LowerCase ( aBlockType ) , True )
    lReg . Processor := aProcessor

{ TMarkdownProcessorFactory.TRegisteredProcessor }

constructor TMarkdownProcessorFactory . TRegisteredProcessor . create ( const aName : String ; aProcessor : TMarkdownBlockProcessorClass ):

    Name := aName
    Processor := aProcessor

end.
