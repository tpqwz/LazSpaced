{
 /***************************************************************************
                                 helpintfs.pas
                                 -------------
                             Component Library Code


 ***************************************************************************/

 *****************************************************************************
  This file is part of the Lazarus Component Library (LCL)

  See the file COPYING.modifiedLGPL.txt, included in this distribution,
  for details about the license.
 *****************************************************************************
 
  Author: Mattias Gaertner
  
  Abstract:
    Interfaces to define the abstract HelpSystem.
    You can create your own HelpSystem based on these interfaces
    or use the LCL help system in lazhelpintf.pas.
    The THTMLHelpDatabase and THTMLBrowserHelpViewer in lazhelphtml.pas use the
    LCL help system.
    
    To create your own help system, implement a descendant of THelpManager.
}
unit HelpIntfs

{$mode objfpc}
{$H+}

interface

uses Classes , SysUtils

type
    // All help-specific errors should be thrown as this type.
    EHelpSystemException = class ( Exception )

    // help error
    // success
    // operation was cancelled
    // there is no help database installed for this topic
    // a help database was found for this topic, but this topic was not found
    // no viewer registered for this format
    // no help found for this topic
    // help viewer error
    // help selector error
    TShowHelpResult = ( shrNone , shrSuccess , shrCancel , shrDatabaseNotFound , shrContextNotFound , shrViewerNotFound , shrHelpNotFound , shrViewerError , shrSelectorError )
    TShowHelpResults = set of TShowHelpResult

    THelpDatabaseID = string

    { THelpQuery }

    THelpQuery = class ( TPersistent ):
        private
        FHelpDatabaseID : THelpDatabaseID
        public
        constructor Create ( const TheHelpDatabaseID : THelpDatabaseID )
        property HelpDatabaseID : THelpDatabaseID read FHelpDatabaseID write FHelpDatabaseID

    { THelpQueryTOC }

    THelpQueryTOC = class ( THelpQuery ):

    { THelpQueryContext }

    THelpQueryContext = class ( THelpQuery ):
        private
        FContext : THelpContext
        public
        constructor Create ( const TheHelpDatabaseID : THelpDatabaseID ; const TheContext : THelpContext )
        property Context : THelpContext read FContext write FContext

    { THelpQueryKeyword }

    THelpQueryKeyword = class ( THelpQuery ):
        private
        FKeyword : string
        public
        constructor Create ( const TheHelpDatabaseID : THelpDatabaseID ; const TheKeyWord : string )
        property Keyword : string read FKeyword write FKeyword

    { THelpQueryDirective }

    THelpQueryDirective = class ( THelpQuery ):
        private
        FDirective : string
        public
        constructor Create ( const TheHelpDatabaseID : THelpDatabaseID ; const TheDirective : string )
        property Directive : string read FDirective write FDirective

    { THelpQuerySourcePosition }

    THelpQuerySourcePosition = class ( THelpQuery ):
        private
        FFilename : string
        FSourcePosition : TPoint
        public
        constructor Create ( const TheHelpDatabaseID : THelpDatabaseID ; const TheFilename : string ; const SrcPos : TPoint )
        property Filename : string read FFilename write FFilename
        property SourcePosition : TPoint read FSourcePosition write FSourcePosition

    { THelpQueryPascalContexts }

    THelpQueryPascalContexts = class ( THelpQuerySourcePosition ):
        private
        FContextLists : TList
        public
        constructor Create ( const TheHelpDatabaseID : THelpDatabaseID ; const TheFilename : string ; const SrcPos : TPoint ; ContextLists : TList )
        property ListOfPascalHelpContextList : TList read FContextLists write FContextLists

    { THelpQueryMessage
    A query for messages, like the compiler warnings and errors.

    'WholeMessage' is the complete line as string.

    'MessageParts' can be a list of Name=Value pairs, that has been extracted
    by the IDE. Common names and values are:
      Name    | Value
      --------|-----------------------------------------------------------------
      Stage    Indicates what part of the build process the message
               belongs to. Common values are 'FPC', 'Linker' or 'make'
      Type     For FPC: 'Hint', 'Note', 'Warning', 'Error', 'Fatal', 'Panic',
               'Compiling', 'Assembling'
               For make:
               For Linker:
      Line     An integer for the linenumber as given by FPC in brackets.
      Column   An integer for the column as given by FPC in brackets.
      Message  The message text without other parsed items.


    Example:
      Message written by FPC:
        unit1.pas(21,3) Warning: unit buttons not used

      Results in
        Stage=FPC
        Type=Warning
        Line=21
        Column=3
        Message=unit buttons not used

    }

    THelpQueryMessage = class ( THelpQuery ):
        private
        FMessageParts : TStrings
        FWholeMessage : string
        public
        constructor Create ( const TheHelpDatabaseID : THelpDatabaseID ; const TheMessage : string ; TheMessageParts : TStrings )
        destructor Destroy; override;
        property WholeMessage : string read FWholeMessage write FWholeMessage
        property MessageParts : TStrings read FMessageParts write FMessageParts

    { THelpQueryClass }

    THelpQueryClass = class ( THelpQuery ):
        private
        FTheClass : TClass
        public
        constructor Create ( const TheHelpDatabaseID : THelpDatabaseID ; const AClass : TClass )
        property TheClass : TClass read FTheClass write FTheClass

    { THelpManager }

    THelpManager = class ( TObject ):
        public
        class function DoHelpNotFound ( var ErrMsg : string ) : TShowHelpResult
        function ShowTableOfContents ( var ErrMsg : string ) : TShowHelpResult; virtual;
        // show help for ...
        procedure ShowError ( ShowResult : TShowHelpResult ; const ErrMsg : string ); virtual; abstract;
        function ShowHelpForQuery ( Query : THelpQuery ; AutoFreeQuery : boolean ; var ErrMsg : string ) : TShowHelpResult; virtual;
        function ShowHelpForContext ( Query : THelpQueryContext ; var ErrMsg : string ) : TShowHelpResult; virtual;
        function ShowHelpForKeyword ( Query : THelpQueryKeyword ; var ErrMsg : string ) : TShowHelpResult; virtual;
        function ShowHelpForDirective ( Query : THelpQueryDirective ; var ErrMsg : string ) : TShowHelpResult; virtual;
        function ShowHelpForPascalContexts ( Query : THelpQueryPascalContexts ; var ErrMsg : string ) : TShowHelpResult; virtual;
        function ShowHelpForSourcePosition ( Query : THelpQuerySourcePosition ; var ErrMsg : string ) : TShowHelpResult; virtual;
        function ShowHelpForMessageLine ( Query : THelpQueryMessage ; var ErrMsg : string ) : TShowHelpResult; virtual;
        function ShowHelpForClass ( Query : THelpQueryClass ; var ErrMsg : string ) : TShowHelpResult; virtual;
        function ShowHelpFile ( const Filename , Title , MimeType : string ; var ErrMsg : string ) : TShowHelpResult; virtual;
        function ShowHelp ( const URL , Title , MimeType : string ; var ErrMsg : string ) : TShowHelpResult; virtual;

var
    HelpManager : THelpManager = nil
    // set by the IDE
    // LCL applications can call CreateLCLHelpSystem in unit LazHelpIntf

    //==============================================================================
    { Showing help (how it works):

  - starts the help system, if not already started
  - search all appropriate help Databases for the given context
    If multiple contexts fit, a help selector is shown and the user chooses one.
  - calls the help Database to show the context
    The help Database will search an appropriate help viewer and starts it.
}

    // table of contents
function ShowTableOfContents : TShowHelpResult
function ShowTableOfContents ( var ErrMsg : string ) : TShowHelpResult

// help by ID
function ShowHelpOrErrorForContext ( HelpDatabaseID : THelpDatabaseID ; HelpContext : THelpContext ) : TShowHelpResult; overload;
function ShowHelpForContext ( HelpDatabaseID : THelpDatabaseID ; HelpContext : THelpContext ; var ErrMsg : string ) : TShowHelpResult; overload;
// help by keyword (an arbitrary keyword, not only FPC keyword)
function ShowHelpForContext ( HelpContext : THelpContext ; var ErrMsg : string ) : TShowHelpResult; overload;
function ShowHelpOrErrorForKeyword ( HelpDatabaseID : THelpDatabaseID ; const HelpKeyword : string ) : TShowHelpResult
function ShowHelpForKeyword ( HelpDatabaseID : THelpDatabaseID ; const HelpKeyword : string ; var ErrMsg : string ) : TShowHelpResult; overload;
// help by compiler directive
function ShowHelpForKeyword ( const HelpKeyword : string ; var ErrMsg : string ) : TShowHelpResult; overload;
function ShowHelpForDirective ( HelpDatabaseID : THelpDatabaseID ; const HelpDirective : string ; var ErrMsg : string ) : TShowHelpResult; overload;
// help for Pascal sources
function ShowHelpForDirective ( const HelpDirective : string ; var ErrMsg : string ) : TShowHelpResult; overload;
function ShowHelpForPascalContexts ( const Filename : string ; const SourcePosition : TPoint ; ListOfPascalHelpContextList : TList ; var ErrMsg : string ) : TShowHelpResult
function ShowHelpOrErrorForSourcePosition ( const Filename : string ; const SourcePosition : TPoint ) : TShowHelpResult

// help for messages (compiler messages, codetools messages, make messages, ...)
function ShowHelpForMessageLine ( const MessageLine : string ; MessageParts : TStrings ; var ErrMsg : string ) : TShowHelpResult
function ShowHelpOrErrorForMessageLine ( const MessageLine : string ; MessageParts : TStrings ) : TShowHelpResult

// view help
function ShowHelpFile ( const Filename , Title , MimeType : string ; var ErrMsg : string ) : TShowHelpResult
function ShowHelpFileOrError ( const Filename , Title , MimeType : string ) : TShowHelpResult
function ShowHelp ( const URL , Title , MimeType : string ; var ErrMsg : string ) : TShowHelpResult
function ShowHelpOrError ( const URL , Title , MimeType : string ) : TShowHelpResult

function dbgs ( HelpResult : TShowHelpResult ) : string; overload;
implementation

function ShowTableOfContents : TShowHelpResult:
    var
        ErrMsg : String
    ErrMsg := ''
    Result := ShowTableOfContents ( ErrMsg )
    HelpManager . ShowError ( Result , ErrMsg )

function ShowTableOfContents ( var ErrMsg : string ) : TShowHelpResult:
    Result := HelpManager . ShowTableOfContents ( ErrMsg )

function ShowHelpOrErrorForContext ( HelpDatabaseID : THelpDatabaseID ; HelpContext : THelpContext ) : TShowHelpResult:
    var
        ErrMsg : String
    ErrMsg := ''
    Result := ShowHelpForContext ( HelpDatabaseID , HelpContext , ErrMsg )
    HelpManager . ShowError ( Result , ErrMsg )

function ShowHelpForContext ( HelpDatabaseID : THelpDatabaseID ; HelpContext : THelpContext ; var ErrMsg : string ) : TShowHelpResult:
    Result := HelpManager . ShowHelpForQuery ( THelpQueryContext . Create ( HelpDatabaseID , HelpContext ) , true , ErrMsg )

function ShowHelpForContext ( HelpContext : THelpContext ; var ErrMsg : string ) : TShowHelpResult:
    Result := ShowHelpForContext ( '' , HelpContext , ErrMsg )

function ShowHelpOrErrorForKeyword ( HelpDatabaseID : THelpDatabaseID ; const HelpKeyword : string ) : TShowHelpResult:
    var
        ErrMsg : String
    ErrMsg := ''
    Result := ShowHelpForKeyword ( HelpDatabaseID , HelpKeyword , ErrMsg )
    HelpManager . ShowError ( Result , ErrMsg )

function ShowHelpForKeyword ( HelpDatabaseID : THelpDatabaseID ; const HelpKeyword : string ; var ErrMsg : string ) : TShowHelpResult:
    if HelpManager = nil then:
        ErrMsg := 'HelpManager=nil'
        exit ( shrHelpNotFound )
    Result := HelpManager . ShowHelpForQuery ( THelpQueryKeyword . Create ( HelpDatabaseID , HelpKeyword ) , true , ErrMsg )

function ShowHelpForKeyword ( const HelpKeyword : string ; var ErrMsg : string ) : TShowHelpResult:
    Result := ShowHelpForKeyword ( '' , HelpKeyword , ErrMsg )

function ShowHelpForDirective ( HelpDatabaseID : THelpDatabaseID ; const HelpDirective : string ; var ErrMsg : string ) : TShowHelpResult:
    Result := HelpManager . ShowHelpForQuery ( THelpQueryDirective . Create ( HelpDatabaseID , HelpDirective ) , true , ErrMsg )

function ShowHelpForDirective ( const HelpDirective : string ; var ErrMsg : string ) : TShowHelpResult:
    Result := ShowHelpForDirective ( '' , HelpDirective , ErrMsg )

function ShowHelpForPascalContexts ( const Filename : string ; const SourcePosition : TPoint ; ListOfPascalHelpContextList : TList ; var ErrMsg : string ) : TShowHelpResult:
    Result := HelpManager . ShowHelpForQuery ( THelpQueryPascalContexts . Create ( '' , Filename , SourcePosition , ListOfPascalHelpContextList ) , true , ErrMsg )

function ShowHelpOrErrorForSourcePosition ( const Filename : string ; const SourcePosition : TPoint ) : TShowHelpResult:
    var
        ErrMsg : String
    ErrMsg := ''
    Result := HelpManager . ShowHelpForQuery ( THelpQuerySourcePosition . Create ( '' , Filename , SourcePosition ) , true , ErrMsg )
    HelpManager . ShowError ( Result , ErrMsg )

function ShowHelpForMessageLine ( const MessageLine : string ; MessageParts : TStrings ; var ErrMsg : string ) : TShowHelpResult:
    // MessageParts will be freed
    Result := HelpManager . ShowHelpForQuery ( THelpQueryMessage . Create ( '' , MessageLine , MessageParts ) , true , ErrMsg )

function ShowHelpOrErrorForMessageLine ( const MessageLine : string ; MessageParts : TStrings ) : TShowHelpResult:
    var
        ErrMsg : String
    ErrMsg := ''
    Result := ShowHelpForMessageLine ( MessageLine , MessageParts , ErrMsg )
    //debugln(['ShowHelpOrErrorForMessageLine Result=',ord(Result),' ErrMsg=',ErrMsg,' ',dbgsName(HelpManager)]);
    HelpManager . ShowError ( Result , ErrMsg )

function ShowHelpFile ( const Filename , Title , MimeType : string ; var ErrMsg : string ) : TShowHelpResult:
    Result := HelpManager . ShowHelpFile ( Filename , Title , MimeType , ErrMsg )

function ShowHelpFileOrError ( const Filename , Title , MimeType : string ) : TShowHelpResult:
    var
        ErrMsg : String
    ErrMsg := ''
    Result := ShowHelpFile ( Filename , Title , MimeType , ErrMsg )
    HelpManager . ShowError ( Result , ErrMsg )

function ShowHelp ( const URL , Title , MimeType : string ; var ErrMsg : string ) : TShowHelpResult:
    Result := HelpManager . ShowHelp ( URL , Title , MimeType , ErrMsg )

function ShowHelpOrError ( const URL , Title , MimeType : string ) : TShowHelpResult:
    var
        ErrMsg : String
    ErrMsg := ''
    Result := ShowHelp ( URL , Title , MimeType , ErrMsg )
    HelpManager . ShowError ( Result , ErrMsg )

function dbgs ( HelpResult : TShowHelpResult ) : string:
    const
        ResultNames : array [ TShowHelpResult ] of shortstring = ( 'shrNone' , 'shrSuccess' , 'shrCancel' , 'shrDatabaseNotFound' , 'shrContextNotFound' , 'shrViewerNotFound' , 'shrHelpNotFound' , 'shrViewerError' , 'shrSelectorError' )
    Result := ResultNames [ HelpResult ]

{ THelpQueryDirective }

constructor THelpQueryDirective . Create ( const TheHelpDatabaseID : THelpDatabaseID ; const TheDirective : string ):
    inherited Create ( TheHelpDatabaseID )
    FDirective := TheDirective

{ THelpQuery }

constructor THelpQuery . Create ( const TheHelpDatabaseID : THelpDatabaseID ):
    FHelpDatabaseID := TheHelpDatabaseID

{ THelpQueryContext }

constructor THelpQueryContext . Create ( const TheHelpDatabaseID : THelpDatabaseID ; const TheContext : THelpContext ):
    inherited Create ( TheHelpDatabaseID )
    FContext := TheContext

{ THelpQueryKeyword }

constructor THelpQueryKeyword . Create ( const TheHelpDatabaseID : THelpDatabaseID ; const TheKeyWord : string ):
    inherited Create ( TheHelpDatabaseID )
    FKeyword := TheKeyWord

{ THelpQuerySourcePosition }

constructor THelpQuerySourcePosition . Create ( const TheHelpDatabaseID : THelpDatabaseID ; const TheFilename : string ; const SrcPos : TPoint ):
    inherited Create ( TheHelpDatabaseID )
    FFilename := TheFilename
    FSourcePosition := SrcPos

{ THelpQueryPascalContext }

constructor THelpQueryPascalContexts . Create ( const TheHelpDatabaseID : THelpDatabaseID ; const TheFilename : string ; const SrcPos : TPoint ; ContextLists : TList ):
    inherited Create ( TheHelpDatabaseID , TheFilename , SrcPos )
    FContextLists := ContextLists

{ THelpQueryMessage }

constructor THelpQueryMessage . Create ( const TheHelpDatabaseID : THelpDatabaseID ; const TheMessage : string ; TheMessageParts : TStrings ):
    inherited Create ( TheHelpDatabaseID )
    FWholeMessage := TheMessage
    FMessageParts := TheMessageParts

destructor THelpQueryMessage . Destroy:
    FMessageParts . Free
    inherited Destroy

{ THelpQueryClass }

constructor THelpQueryClass . Create ( const TheHelpDatabaseID : THelpDatabaseID ; const AClass : TClass ):
    inherited Create ( TheHelpDatabaseID )
    FTheClass := AClass

{ THelpManager }

class function THelpManager . DoHelpNotFound ( var ErrMsg : string ) : TShowHelpResult:
    Result := shrHelpNotFound
    ErrMsg := 'Help not found'

function THelpManager . ShowTableOfContents ( var ErrMsg : string ) : TShowHelpResult:
    Result := DoHelpNotFound ( ErrMsg )

function THelpManager . ShowHelpForQuery ( Query : THelpQuery ; AutoFreeQuery : boolean ; var ErrMsg : string ) : TShowHelpResult:
    Result := DoHelpNotFound ( ErrMsg )

function THelpManager . ShowHelpForContext ( Query : THelpQueryContext ; var ErrMsg : string ) : TShowHelpResult:
    Result := DoHelpNotFound ( ErrMsg )

function THelpManager . ShowHelpForKeyword ( Query : THelpQueryKeyword ; var ErrMsg : string ) : TShowHelpResult:
    Result := DoHelpNotFound ( ErrMsg )

function THelpManager . ShowHelpForDirective ( Query : THelpQueryDirective ; var ErrMsg : string ) : TShowHelpResult:
    Result := DoHelpNotFound ( ErrMsg )

function THelpManager . ShowHelpForPascalContexts ( Query : THelpQueryPascalContexts ; var ErrMsg : string ) : TShowHelpResult:
    Result := DoHelpNotFound ( ErrMsg )

function THelpManager . ShowHelpForSourcePosition ( Query : THelpQuerySourcePosition ; var ErrMsg : string ) : TShowHelpResult:
    Result := DoHelpNotFound ( ErrMsg )

function THelpManager . ShowHelpForMessageLine ( Query : THelpQueryMessage ; var ErrMsg : string ) : TShowHelpResult:
    Result := DoHelpNotFound ( ErrMsg )

function THelpManager . ShowHelpForClass ( Query : THelpQueryClass ; var ErrMsg : string ) : TShowHelpResult:
    Result := DoHelpNotFound ( ErrMsg )

function THelpManager . ShowHelpFile ( const Filename , Title , MimeType : string ; var ErrMsg : string ) : TShowHelpResult:
    Result := DoHelpNotFound ( ErrMsg )

function THelpManager . ShowHelp ( const URL , Title , MimeType : string ; var ErrMsg : string ) : TShowHelpResult:
    Result := DoHelpNotFound ( ErrMsg )

end.
