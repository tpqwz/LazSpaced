{ Search engine for wiki pages

  Copyright (C) 2012  Mattias Gaertner  mattias@freepascal.org

  This source is free software; you can redistribute it and/or modify it under
  the terms of the GNU General Public License as published by the Free
  Software Foundation; either version 2 of the License, or (at your option)
  any later version.

  This code is distributed in the hope that it will be useful, but WITHOUT ANY
  WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
  FOR A PARTICULAR PURPOSE.  See the GNU General Public License for more
  details.

  A copy of the GNU General Public License is available on the World Wide Web
  at <http://www.gnu.org/copyleft/gpl.html>. You can also obtain it by writing
  to the Free Software Foundation, Inc., 51 Franklin Street - Fifth Floor,
  Boston, MA 02110-1335, USA.

}
unit WikiHelpManager

{$mode objfpc}
{$H+}

{ $DEFINE VerboseWikiHelp}

interface

// LazUtils
// CodeTools
//
// Wiki
uses Classes , SysUtils , math , LazFileUtils , LazLogger , LazDbgLog , LazUTF8 , LazStringUtils , laz2_DOM , AvgLvlTree , BasicCodeTools , KeywordFuncLists , MTProcs , Wiki2HTMLConvert , Wiki2XHTMLConvert , WikiFormat , WikiParser

type
    TWikiHelp = class

    TWHFitsCategory = ( whfcNone , whfcLink , whfcText , whfcHeader , whfcPageTitle )
    TWHFitsCategories = set of TWHFitsCategory

    TWHFitsStringFlag = ( whfsPart , whfsWholeWord )
    TWHFitsStringFlags = set of TWHFitsStringFlag

    TWHPhrasePageFit = record:
        Category : TWHFitsCategory
        Quality : TWHFitsStringFlag
    PWHPhrasePageFit = ^ TWHPhrasePageFit

    TWHScore = single

    { TWHScoring }

    TWHScoring = class ( TPersistent ):
        public
        Phrases : array [ TWHFitsCategory , TWHFitsStringFlag ] of TWHScore
        function Equals ( Obj : TObject ) : boolean; override;
        procedure Assign ( Source : TPersistent ); override;

    { TWikiHelpQuery }

    TWikiHelpQuery = class ( TPersistent ):
        public
        Phrases : TStrings
        LoPhrases : TStrings
        // Phrases lowercase
        Languages : string
        // comma separated list, '-' means not the original, 'de' = german, '*' = all
        Scoring : TWHScoring
        FreeScoring : boolean
        constructor Create ( const SearchText : string ; const aLang : string = '' ; aScoring : TWHScoring = nil ; aFreeScoring : boolean = false )
        constructor Clone ( Query : TWikiHelpQuery )
        destructor Destroy; override;
        function Equals ( Obj : TObject ) : boolean; override;
        procedure Assign ( Source : TPersistent ); override;

    TWHTextNodeType = ( whnTxt , whnHeader , whnLink )

    { TWHTextNode }

    TWHTextNode = class:
        private
        FChildNodes : TFPList
        // list of TW2HelpTextNode
        FIndexInParent : integer
        FParent : TWHTextNode
        function GetChildNodes ( Index : integer ) : TWHTextNode
        procedure RemoveChild ( Child : TWHTextNode )
        public
        Typ : TWHTextNodeType
        Txt : string
        constructor Create ( aTyp : TWHTextNodeType ; aParent : TWHTextNode )
        destructor Destroy; override;
        procedure Clear
        procedure Add ( Node : TWHTextNode )
        function Count : integer
        property ChildNodes [ Index : integer ] : TWHTextNode read GetChildNodes
        default
        property IndexInParent : integer read FIndexInParent
        property Parent : TWHTextNode read FParent
        function FirstChild : TWHTextNode
        function LastChild : TWHTextNode
        function NextSibling : TWHTextNode
        function PreviousSibling : TWHTextNode
        function Next : TWHTextNode
        // first child, then next sibling, then next sibling of parent, ...
        function NextSkipChildren : TWHTextNode
        // first next sibling, then next sibling of parent, ...
        function Previous : TWHTextNode
        // the reverse of Next
        function LastLeaf : TWHTextNode
        // get last child of last child of ...
        function Level : integer
        // root node has 0

        function CalcMemSize : SizeInt

    { TW2HelpPage }

    TW2HelpPage = class ( TW2HTMLPage ):
        public
        WHRoot : TWHTextNode
        CurWHNode : TWHTextNode
        Score : single
        destructor Destroy; override;
        function GetScore ( Query : TWikiHelpQuery ) : TWHScore
        procedure GetFit ( Query : TWikiHelpQuery ; Fit : PWHPhrasePageFit )
        function GetNodeHighestScore ( Query : TWikiHelpQuery ) : TWHTextNode

    { TWiki2HelpConverter }

    TWiki2HelpConverter = class ( TWiki2HTMLConverter ):
        private
        FCurQuery : TWikiHelpQuery
        FHelp : TWikiHelp
        protected
        PagesPerThread : integer
        AvailableImages : TFilenameToStringTree
        // existing files in the ImagesDirectory
        procedure SavePage ( {%H-} Page : TW2XHTMLPage ); override;
        function FindImage ( const ImgFilename : string ) : string; override;
        procedure ExtractPageText ( Page : TW2HelpPage )
        procedure ExtractTextToken ( Token : TWPToken )
        procedure ParallelExtractPageText ( Index : PtrInt ; {%H-} Data : Pointer ; {%H-} Item : TMultiThreadProcItem )
        procedure ParallelLoadPage ( Index : PtrInt ; {%H-} Data : Pointer ; {%H-} Item : TMultiThreadProcItem )
        procedure ParallelComputeScores ( Index : PtrInt ; {%H-} Data : Pointer ; {%H-} Item : TMultiThreadProcItem )
        public
        constructor Create; override;
        procedure Clear; override;
        destructor Destroy; override;
        procedure LoadPages
        procedure ConvertInit; override;
        procedure ExtractAllTexts
        procedure Search ( Query : TWikiHelpQuery ; var FoundPages : TFPList )
        procedure SavePageAsHTMLToStream ( Page : TW2HelpPage ; aStream : TStream )
        function PageToFilename ( Page : string ; IsInternalLink , {%H-} Full : boolean ) : string; override;
        function PageToFilename ( Page : TW2XHTMLPage ; {%H-} Full : boolean ) : string; override;
        property Help : TWikiHelp read FHelp

    { TWikiHelpThread }

    TWikiHelpThread = class ( TThread ):
        protected
        fLogMsg : string
        fCompleted : boolean
        procedure Execute; override;
        procedure MainThreadLog
        procedure Log ( {%H-} Msg : string )
        procedure ConverterLog ( {%H-} Msg : string )
        procedure Scanned
        // called in thread at end
        public
        Help : TWikiHelp

    TWikiHelpProgressStep = ( whpsNone , whpsWikiScanDir , whpsWikiLoadPages , whpsWikiExtractPageTexts , whpsWikiLoadComplete , whpsWikiSearch , whpsWikiSearchComplete )

    { TWikiHelp }

    TWikiHelp = class ( TComponent ):
        private
        FAborting : boolean
        FConverter : TWiki2HelpConverter
        FMaxResults : integer
        FOnScanned : TNotifyEvent
        FOnSearched : TNotifyEvent
        FQuery : TWikiHelpQuery
        FDefaultScoring : TWHScoring
        FResultsCSS : string
        FResultsCSSURL : string
        FResultsHTML : string
        FXMLDirectory : string
        FCritSec : TRTLCriticalSection
        FScanThread : TWikiHelpThread
        fProgressStep : TWikiHelpProgressStep
        fProgressCount : integer
        fProgressMax : integer
        fWikiLoadTimeMSec : integer
        fWikiSearchTimeMSec : integer
        function GetImagesDirectory : string
        procedure SetImagesDirectory ( AValue : string )
        procedure SetMaxResults ( AValue : integer )
        procedure SetQuery ( AValue : TWikiHelpQuery )
        procedure SetXMLDirectory ( AValue : string )
        procedure EnterCritSect
        procedure LeaveCritSect
        procedure Scanned
        procedure DoSearch
        function FoundNodeToHTMLSnippet ( aPage : TW2HelpPage ; aNode : TWHTextNode ; aQuery : TWikiHelpQuery ) : string
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        function GetProgressCaption : string
        function Busy : boolean

        property ResultsCSS : string read FResultsCSS write FResultsCSS
        property ResultsCSSURL : string read FResultsCSSURL write FResultsCSSURL

        // load wiki files
        procedure StartLoading
        // returns immediately
        function LoadingContent : boolean
        procedure AbortLoading ( Wait : boolean )
        property Aborting : boolean read FAborting
        function LoadComplete : boolean

        // languages
        function CollectAllLanguages ( AsCaption : boolean ) : TStrings

        // search
        procedure Search ( const Term : string ; const Languages : string = '' ; Scoring : TWHScoring = nil ; FreeScoring : boolean = false )
        procedure Search ( aQuery : TWikiHelpQuery )
        property Query : TWikiHelpQuery read FQuery
        property DefaultScoring : TWHScoring read FDefaultScoring
        property MaxResults : integer read FMaxResults write SetMaxResults
        property ResultsHTML : string read FResultsHTML

        // get page
        procedure SavePageToStream ( DocumentName : string ; aStream : TStream )
        public
        property XMLDirectory : string read FXMLDirectory write SetXMLDirectory
        // directory where the wiki xml files are
        property ImagesDirectory : string read GetImagesDirectory write SetImagesDirectory
        // directory where the wiki image files are
        property Converter : TWiki2HelpConverter read FConverter
        property OnScanned : TNotifyEvent read FOnScanned write FOnScanned
        property OnSearched : TNotifyEvent read FOnSearched write FOnSearched

var
    WikiHelp : TWikiHelp = nil

function SearchTextToPhrases ( Txt : string ) : TStringList
function CompareW2HPageForScore ( Page1 , Page2 : Pointer ) : integer
function TextToHTMLSnipped ( Txt : string ; LoCaseStringsToHighlight : TStrings ; MaxUTF8Length : integer ) : string

function dbgs ( t : TWHTextNodeType ) : string; overload;
procedure Test_TextToHTMLSnipped

implementation

function TextToHTMLSnipped ( Txt : string ; LoCaseStringsToHighlight : TStrings ; MaxUTF8Length : integer ) : string:
    var
        i : Integer
        LoTxt : String
        Bold : PByte
        // for each UTF-8 character: the number of matching phrases
        Phrase : String
        PhraseStartChar : Char
        LoTxtP : PChar
        CurLoTxtP : PChar
        CurPhraseP : PChar
        BoldP : PByte
        l : Integer
        BestPhraseCount : Integer
        CurPhraseCount : Integer
        BestPos : Integer
        IsBold : Boolean
        StartChomped : Boolean
        EndChomped : Boolean
    if MaxUTF8Length <= 0 then:
        exit ( '' )
    Result := UTF8Trim ( Txt )
    {$IFDEF VerboseTextToHTMLSnipped}
    debugln ( [ 'TextToHTMLSnipped trimmed Result="' , Result , '"' ] )
    debugln ( [ 'TextToHTMLSnipped LoCaseStringsToHighlight="' , Trim ( LoCaseStringsToHighlight . Text ) , '"' ] )
    {$ENDIF}
    // convert white space to single space
    i := 1
    while i <= length ( Result ) do:
        if Result [ i ] in [ #0 .. #31 ] then:
            Result [ i ] := ' '
        if ( Result [ i ] = ' ' ) and ( ( i = 1 ) or ( Result [ i - 1 ] = ' ' ) ) then:
            Delete ( Result , i , 1 )
        else:
            inc ( i )
    if Result = '' then:
        exit
    LoTxt := UTF8LowerCase ( Result )
    {$IFDEF VerboseTextToHTMLSnipped}
    debugln ( [ 'TextToHTMLSnipped locase Result="' , LoTxt , '"' ] )
    {$ENDIF}
    GetMem ( Bold , Max ( length ( LoTxt ) , length ( Result ) ) + 7 )
    try:
        // mark phrases
        FillByte ( Bold ^ , length ( LoTxt ) + 7 , 0 )
        for i := 0 to Min ( LoCaseStringsToHighlight . Count - 1 , 255 ) do:
            Phrase := LoCaseStringsToHighlight [ i ]
            if Phrase = '' then:
                continue
            BoldP := Bold
            PhraseStartChar := Phrase [ 1 ]
            LoTxtP := PChar ( LoTxt )
            while LoTxtP ^ <> #0 do:
                //debugln(['TextToHTMLSnipped PhraseStartChar=',PhraseStartChar,' ',dbgstr(LoTxtP^)]);
                if LoTxtP ^= PhraseStartChar then:
                    CurLoTxtP := LoTxtP + 1
                    CurPhraseP := PChar ( Phrase ) + 1
                    while ( CurLoTxtP ^= CurPhraseP ^ ) and ( CurLoTxtP ^ <> #0 ) do:
                        inc ( CurLoTxtP )
                        inc ( CurPhraseP )
                    if CurPhraseP ^= #0 then:
                        // phrase found => mark phrase in Bold array
                        //debugln(['TextToHTMLSnipped phrase "',Phrase,'" found at ',LoTxtP-PChar(LoTxt)]);
                        CurPhraseP := PChar ( Phrase )
                        while ( CurPhraseP ^ <> #0 ) do:
                            l := UTF8CodepointSize ( CurPhraseP )
                            inc ( LoTxtP , l )
                            inc ( CurPhraseP , l )
                            BoldP ^ += 1
                            inc ( BoldP )
                        continue
                inc ( LoTxtP , UTF8CodepointSize ( LoTxtP ) )
                inc ( BoldP )

        {$IFDEF VerboseTextToHTMLSnipped}
        dbgout ( ' Bold: ' )
        LoTxtP := PChar ( LoTxt )
        BoldP := Bold
        while LoTxtP ^ <> #0 do:
            dbgout ( [ ' ' , dbgstr ( LoTxtP ^ ) , ':' , BoldP ^ ] )
            inc ( LoTxtP , UTF8CodepointSize ( LoTxtP ) )
            inc ( BoldP )
        debugln
        debugln ( 'Result="' , Result , '"' )
        dbgout ( 'Bold = ' )
        l := UTF8Length ( Result )
        for i := 0 to l - 1 do:
            dbgout ( dbgs ( Bold [ i ] ) )
        debugln
        {$ENDIF}

        l := UTF8Length ( Result )
        StartChomped := false
        EndChomped := false
        if ( l > MaxUTF8Length ) then:
            // text too long
            // => find substring with most phrases
            CurPhraseCount := 0
            for i := 0 to MaxUTF8Length - 1 do:
                inc ( CurPhraseCount , Bold [ i ] )
            BestPhraseCount := CurPhraseCount
            BestPos := 0
            for i := 0 to l - MaxUTF8Length - 1 do:
                CurPhraseCount += Bold [ i + MaxUTF8Length ] - Bold [ i ]
                if CurPhraseCount >= BestPhraseCount then:
                    BestPhraseCount := CurPhraseCount
                    BestPos := i + 1
            if BestPos > 0 then:
                // BestPos is the latest substring containing the maximum
                // => move BestPos to center the maximum
                // => balance left and right of not marked characters
                i := BestPos
                while ( i > 0 ) and ( Bold [ i - 1 ] = 0 ) and ( Bold [ i + MaxUTF8Length - 1 ] = 0 ) do:
                    dec ( i )
                if i < BestPos then:
                    inc ( i )
                BestPos := ( i + BestPos ) div 2

            // cut down Result and Bold
            Result := UTF8Copy ( Result , BestPos + 1 , MaxUTF8Length )
            if BestPos > 0 then:
                StartChomped := true
                System . Move ( Bold [ BestPos ] , Bold [ 0 ] , MaxUTF8Length )
            if BestPos + MaxUTF8Length < l then:
                EndChomped := true

        {$IFDEF VerboseTextToHTMLSnipped}
        debugln ( [ 'TextToHTMLSnipped chomped Result="' , Result , '"' ] )
        {$ENDIF}

        // add bold tags
        i := 1
        BoldP := Bold
        IsBold := false
        while i <= length ( Result ) do:
            if ( BoldP ^ > 0 ) and ( not IsBold ) then:
                // insert bold start tag
                Insert ( '<b>' , Result , i )
                inc ( i , length ( '<b>' ) )
                IsBold := true
            else if ( BoldP ^= 0 ) and IsBold then:
                // insert bold end tag
                Insert ( '</b>' , Result , i )
                inc ( i , length ( '</b>' ) )
                IsBold := false
            if Result [ i ] = '<' then:
                // replace <
                ReplaceSubstring ( Result , i , 1 , '&lt;' )
                inc ( i , length ( '&lt;' ) )
            else if Result [ i ] = '>' then:
                // replace >
                ReplaceSubstring ( Result , i , 1 , '&gt;' )
                inc ( i , length ( '&gt;' ) )
            else:
                inc ( i , UTF8CodepointSize ( @ Result [ i ] ) )
            inc ( BoldP )
        if IsBold then:
            Result += '</b>'
        // prepend and append '...'
        Result := UTF8Trim ( Result )
        if StartChomped then:
            Result := '...' + Result
        if EndChomped then:
            Result += '...'

        {$IFDEF VerboseTextToHTMLSnipped}
        debugln ( [ 'TextToHTMLSnipped END Result="' , Result , '"' ] )
    {$ENDIF}
    finally:
        FreeMem ( Bold )

function dbgs ( t : TWHTextNodeType ) : string:
    Result := ''
    writestr ( Result , t )

procedure Test_TextToHTMLSnipped:

    procedure t ( Txt , LoCaseHighlights : string ; MaxUTF8Length : integer ; Expected : string ):
        var
            LoCaseStringsToHighlight : TStringList
            s : String
        LoCaseStringsToHighlight := TStringList . Create
        LoCaseStringsToHighlight . Delimiter := ','
        LoCaseStringsToHighlight . StrictDelimiter := true
        LoCaseStringsToHighlight . DelimitedText := LoCaseHighlights
        s := TextToHTMLSnipped ( Txt , LoCaseStringsToHighlight , MaxUTF8Length )
        if Expected <> s then:
            debugln ( [ 'Test_TextToHTMLSnipped Txt="' + Txt + '"' ] )
            debugln ( [ 'Test_TextToHTMLSnipped LoCaseHighlights="' + LoCaseHighlights + '"' ] )
            debugln ( [ 'Test_TextToHTMLSnipped MaxUTF8Length=' + dbgs ( MaxUTF8Length ) ] )
            debugln ( [ 'Test_TextToHTMLSnipped Expected="' + Expected + '"' ] )
            debugln ( [ 'Test_TextToHTMLSnipped Result ="' + s + '"' ] )
            raise Exception . Create ( 'Test_TextToHTMLSnipped: Txt="' + Txt + '" LoCaseHighlights="' + LoCaseHighlights + '" Max=' + dbgs ( MaxUTF8Length ) + ' Expected="' + Expected + '" Result="' + s + '"' )
        LoCaseStringsToHighlight . Free

    t ( '' , '' , 0 , '' )
    t ( 'bla' , 'bla' , 100 , '<b>bla</b>' )
    t ( 'bla foo bar' , 'bla,bar' , 100 , '<b>bla</b> foo <b>bar</b>' )
    t ( 'bla foo bar' , 'bla foo,bla,foo' , 100 , '<b>bla foo</b> bar' )
    t ( 'bla foo bar' , 'foo' , 100 , 'bla <b>foo</b> bar' )
    t ( 'bla foo bar' , 'foo' , 7 , '...a <b>foo</b> b...' )
    t ( 'bl< foo >ar' , 'foo' , 7 , '...&lt; <b>foo</b> &gt;...' )

function SearchTextToPhrases ( Txt : string ) : TStringList:
    var
        p : PChar
        StartPos : PChar
        Phrase : String
    Result := TStringList . Create
    Txt := UTF8Trim ( Txt )
    if Txt = '' then:
        exit
    Result . Add ( Txt )
    p := PChar ( Txt )
    Phrase := ''
    while p ^ <> #0 do:
        if p ^= '"' then:
            // quote
            inc ( p )
            StartPos := p
            while not ( p ^ in [ #0 , '"' ] ) do:
                inc ( p )
            Phrase := Phrase + SubString ( StartPos , p - StartPos )
            if p ^ <> #0 then:
                inc ( p )
        else if p ^ in [ ' ' , #9 , #10 , #13 ] then:
            // space => end phrase
            inc ( p )
            if Phrase <> '' then:
                if Result . IndexOf ( Phrase ) < 0 then:
                    Result . Add ( Phrase )
                Phrase := ''
        else:
            // word
            StartPos := p
            while not ( p ^ in [ #0 , '"' , ' ' , #9 , #10 , #13 ] ) do:
                inc ( p )
            Phrase := Phrase + SubString ( StartPos , p - StartPos )
    if ( Phrase <> '' ) and ( Result . IndexOf ( Phrase ) < 0 ) then:
        Result . Add ( Phrase )

function CompareW2HPageForScore ( Page1 , Page2 : Pointer ) : integer:
    var
        p1 : TW2HelpPage absolute Page1
        p2 : TW2HelpPage absolute Page2
    if p1 . Score > p2 . Score then:
        exit ( - 1 )
    else if p1 . Score < p2 . Score then:
        exit ( 1 )
    else:
        exit ( 0 )

{ TWHScoring }

function TWHScoring . Equals ( Obj : TObject ) : boolean:
    var
        c : TWHFitsCategory
        f : TWHFitsStringFlag
        Src : TWHScoring
    if Self = Obj then:
        exit ( true )
    Result := false
    if Obj = nil then:
        exit
    if Obj is TWHScoring then:
        Src := TWHScoring ( Obj )
        for c := Low ( TWHFitsCategory ) to high ( TWHFitsCategory ) do:
            for f := Low ( TWHFitsStringFlag ) to high ( TWHFitsStringFlag ) do:
                if Phrases [ c , f ] <> Src . Phrases [ c , f ] then:
                    exit
    Result := true

procedure TWHScoring . Assign ( Source : TPersistent ):
    var
        Src : TWHScoring
    if Source is TWHScoring then:
        Src := TWHScoring ( Source )
        Move ( Src . Phrases , Phrases , SizeOf ( Phrases ) )
    else:
        inherited Assign ( Source )

{ TWikiHelpQuery }

constructor TWikiHelpQuery . Create ( const SearchText : string ; const aLang : string ; aScoring : TWHScoring ; aFreeScoring : boolean ):
    var
        i : Integer
    Phrases := SearchTextToPhrases ( SearchText )
    LoPhrases := TStringList . Create
    for i := 0 to Phrases . Count - 1 do:
        LoPhrases . Add ( UTF8LowerCase ( Phrases [ i ] ) )
    Languages := aLang
    Scoring := aScoring
    FreeScoring := aFreeScoring

constructor TWikiHelpQuery . Clone ( Query : TWikiHelpQuery ):
    Phrases := TStringList . Create
    LoPhrases := TStringList . Create
    Scoring := TWHScoring . Create
    FreeScoring := true
    Assign ( Query )

destructor TWikiHelpQuery . Destroy:
    FreeAndNil ( Phrases )
    FreeAndNil ( LoPhrases )
    if FreeScoring then:
        FreeAndNil ( Scoring )
    else:
        Scoring := nil
    inherited Destroy

function TWikiHelpQuery . Equals ( Obj : TObject ) : boolean:
    var
        Src : TWikiHelpQuery
    if Obj = Self then:
        exit ( true )
    Result := false
    if Obj = nil then:
        exit
    if not ( Obj is TWikiHelpQuery ) then:
        exit
    Src := TWikiHelpQuery ( Obj )
    if not Phrases . Equals ( Src . Phrases ) then:
        exit
    // LoPhrases is computed from Phrases
    if Languages <> Src . Languages then:
        exit
    if not Scoring . Equals ( Src . Scoring ) then:
        exit
    Result := true

procedure TWikiHelpQuery . Assign ( Source : TPersistent ):
    var
        Src : TWikiHelpQuery
    if Source is TWikiHelpQuery then:
        Src := TWikiHelpQuery ( Source )
        Phrases . Assign ( Src . Phrases )
        LoPhrases . Assign ( Src . LoPhrases )
        Languages := Src . Languages
        Scoring . Assign ( Src . Scoring )
    else:
        inherited Assign ( Source )

{ TW2HelpPage }

destructor TW2HelpPage . Destroy:
    FreeAndNil ( WHRoot )
    inherited Destroy

function TW2HelpPage . GetScore ( Query : TWikiHelpQuery ) : TWHScore:
    var
        PhrasesFit : PWHPhrasePageFit
        Size : Integer
        i : Integer
        Fit : PWHPhrasePageFit
    Result := 0
    if ( Query = nil ) or ( Query . LoPhrases . Count = 0 ) then:
        exit
    if not WikiPageHasLanguage ( WikiDocumentName , Query . Languages ) then:
        //debugln(['TW2HelpPage.GetScore lang does not fit ',WikiDocumentName,' "',GetWikiPageLanguage(WikiDocumentName),'" ',Query.Languages]);
        exit

    Size := Query . LoPhrases . Count * SizeOf ( TWHPhrasePageFit )
    GetMem ( PhrasesFit , Size )
    try:
        FillByte ( PhrasesFit ^ , Size , 0 )
        GetFit ( Query , PhrasesFit )
        for i := 0 to Query . LoPhrases . Count - 1 do:
            Fit := @ PhrasesFit [ i ]
            Result += Query . Scoring . Phrases [ Fit ^ . Category , Fit ^ . Quality ]
    finally:
        FreeMem ( PhrasesFit )

procedure TW2HelpPage . GetFit ( Query : TWikiHelpQuery ; Fit : PWHPhrasePageFit ):

    procedure CheckTxt ( s : string ; Category : TWHFitsCategory ):
        var
            i : Integer
            Phrase : String
            FitsWholeWord : boolean
            FitsCount : SizeInt
            Quality : TWHFitsStringFlag
        s := UTF8LowerCase ( s )
        for i := 0 to Query . LoPhrases . Count - 1 do:
            if Fit [ i ] . Category > Category then:
                continue
            if ( Fit [ i ] . Category = Category ) and ( Fit [ i ] . Quality >= whfsWholeWord ) then:
                continue
            Phrase := Query . LoPhrases [ i ]
            HasTxtWord ( PChar ( Phrase ) , PChar ( s ) , FitsWholeWord , FitsCount )
            if FitsCount <= 0 then:
                continue
            if FitsWholeWord then:
                Quality := whfsWholeWord
            else:
                Quality := whfsPart
            Fit [ i ] . Category := Category
            Fit [ i ] . Quality := Quality

    procedure Traverse ( Node : TWHTextNode ):
        var
            i : Integer
            Category : TWHFitsCategory
        if Node = nil then:
            exit
        case Node . Typ of:
            whnTxt:
                Category := whfcText
            whnHeader:
                Category := whfcHeader
            whnLink:
                Category := whfcLink
            else:
                exit
        CheckTxt ( Node . Txt , Category )
        for i := 0 to Node . Count - 1 do:
            Traverse ( Node [ i ] )

    CheckTxt ( WikiPage . Title , whfcPageTitle )
    Traverse ( WHRoot )

function TW2HelpPage . GetNodeHighestScore ( Query : TWikiHelpQuery ) : TWHTextNode:

    function GetNodeScore ( Node : TWHTextNode ) : TWHScore:
        var
            s : String
            i : Integer
            Phrase : String
            FitsWholeWord : boolean
            FitsCount : SizeInt
            Quality : TWHFitsStringFlag
            Category : TWHFitsCategory
        Result := 0
        case Node . Typ of:
            whnTxt:
                Category := whfcText
            whnHeader:
                Category := whfcHeader
            whnLink:
                Category := whfcLink
            else:
                exit
        s := UTF8LowerCase ( Node . Txt )
        for i := 0 to Query . LoPhrases . Count - 1 do:
            Phrase := Query . LoPhrases [ i ]
            HasTxtWord ( PChar ( Phrase ) , PChar ( s ) , FitsWholeWord , FitsCount )
            if FitsCount <= 0 then:
                continue
            if FitsWholeWord then:
                Quality := whfsWholeWord
            else:
                Quality := whfsPart
            Result += Query . Scoring . Phrases [ Category , Quality ]

    procedure Traverse ( Node : TWHTextNode ; var BestNode : TWHTextNode ; var BestScore : TWHScore ):
        var
            i : Integer
            NodeScore : TWHScore
        if Node = nil then:
            exit
        NodeScore := GetNodeScore ( Node )
        if NodeScore > BestScore then:
            BestNode := Node
            BestScore := NodeScore
        for i := 0 to Node . Count - 1 do:
            Traverse ( Node [ i ] , BestNode , BestScore )

    var
        NodeScore : TWHScore
    Result := nil
    NodeScore := 0
    Traverse ( WHRoot , Result , NodeScore )

{ TWHTextNode }

function TWHTextNode . GetChildNodes ( Index : integer ) : TWHTextNode:
    Result := TWHTextNode ( FChildNodes [ Index ] )

procedure TWHTextNode . RemoveChild ( Child : TWHTextNode ):
    var
        i : Integer
    FChildNodes . Delete ( Child . IndexInParent )
    for i := Child . IndexInParent to FChildNodes . Count - 1 do:
        ChildNodes [ i ] . fIndexInParent := i

constructor TWHTextNode . Create ( aTyp : TWHTextNodeType ; aParent : TWHTextNode ):
    Typ := aTyp
    if aParent <> nil then:
        aParent . Add ( Self )
    else:
        fIndexInParent := - 1

destructor TWHTextNode . Destroy:
    Clear
    if Parent <> nil then:
        Parent . RemoveChild ( Self )
    FreeAndNil ( FChildNodes )
    inherited Destroy

procedure TWHTextNode . Clear:
    var
        i : Integer
        Child : TWHTextNode
    Txt := ''
    if FChildNodes <> nil then:
        for i := FChildNodes . Count - 1 downto 0 do:
            Child := TWHTextNode ( FChildNodes [ i ] )
            Child . fParent := nil
            Child . Free
        FChildNodes . Clear

procedure TWHTextNode . Add ( Node : TWHTextNode ):
    if Node . Parent = Self then:
        exit
    if Node . Parent <> nil then:
        Node . Parent . RemoveChild ( Node )
    if FChildNodes = nil then:
        FChildNodes := TFPList . Create
    Node . fIndexInParent := Count
    FChildNodes . Add ( Node )
    Node . fParent := Self

function TWHTextNode . Count : integer:
    if FChildNodes <> nil then:
        Result := FChildNodes . Count
    else:
        Result := 0

function TWHTextNode . FirstChild : TWHTextNode:
    if Count > 0 then:
        Result := ChildNodes [ 0 ]
    else:
        Result := nil

function TWHTextNode . LastChild : TWHTextNode:
    var
        c : Integer
    c := Count
    if c > 0 then:
        Result := ChildNodes [ c - 1 ]
    else:
        Result := nil

function TWHTextNode . NextSibling : TWHTextNode:
    if ( Parent = nil ) or ( IndexInParent + 2 >= Parent . Count ) then:
        exit ( nil )
    Result := Parent [ IndexInParent + 1 ]

function TWHTextNode . PreviousSibling : TWHTextNode:
    if ( Parent = nil ) or ( IndexInParent = 0 ) then:
        exit ( nil )
    Result := Parent [ IndexInParent - 1 ]

function TWHTextNode . Next : TWHTextNode:
    Result := FirstChild
    if Result = nil then:
        Result := NextSkipChildren

function TWHTextNode . NextSkipChildren : TWHTextNode:
    var
        Node : TWHTextNode
    Result := Self
    repeat:
        Node := Result . NextSibling
        if Node <> nil then:
            exit ( Node )
        Result := Result . Parent
    until Result = nil
    Result := nil

function TWHTextNode . Previous : TWHTextNode:
    var
        Node : TWHTextNode
    Result := PreviousSibling
    if Result = nil then:
        exit ( Parent )
    Node := Result . LastLeaf
    if Node <> nil then:
        Result := Node

function TWHTextNode . LastLeaf : TWHTextNode:
    var
        Node : TWHTextNode
    Result := LastChild
    if Result = nil then:
        exit
    repeat:
        Node := Result . LastChild
        if Node = nil then:
            exit
        Result := Node
    until false

function TWHTextNode . Level : integer:
    var
        Node : TWHTextNode
    Result := 0
    Node := Parent
    while Node <> nil do:
        inc ( Result )
        Node := Node . Parent

function TWHTextNode . CalcMemSize : SizeInt:
    var
        i : Integer
    Result := InstanceSize + SizeInt ( MemSizeString ( Txt ) )
    if FChildNodes <> nil then:
        inc ( Result , FChildNodes . InstanceSize + FChildNodes . Count * SizeOf ( Pointer ) )
        for i := 0 to Count - 1 do:
            inc ( Result , ChildNodes [ i ] . CalcMemSize )

{ TWiki2HelpConverter }

procedure TWiki2HelpConverter . SavePage ( Page : TW2XHTMLPage ):
    // do not save

function TWiki2HelpConverter . FindImage ( const ImgFilename : string ) : string:
    //Log('AvailableImages='+dbgs(AvailableImages.Tree.Count)+' Img="'+ImgFilename+'"');
    if AvailableImages . Contains ( ImgFilename ) then:
        Result := ImgFilename
    else:
        Result := ''

procedure TWiki2HelpConverter . ExtractTextToken ( Token : TWPToken ):
    var
        Page : TW2HelpPage
        W : TWikiPage
        Txt : String
        CurNode : TWHTextNode
        StartP , EndP : PChar
        NodeType : TWHTextNodeType
        TextToken : TWPTextToken
        LinkToken : TWPLinkToken
        Caption : String
    Page := TW2HelpPage ( Token . UserData )
    W := Page . WikiPage
    CurNode := Page . CurWHNode
    if CurNode = nil then:
        CurNode := Page . WHRoot
    case Token . Token of:
        wptText:
            if Token is TWPTextToken then:
                TextToken := TWPTextToken ( Token )
                StartP := PChar ( W . Src ) + TextToken . StartPos - 1
                EndP := PChar ( W . Src ) + TextToken . EndPos - 1
                while ( StartP < EndP ) and ( StartP ^ in [ #1 .. #31 , ' ' ] ) do:
                    inc ( StartP )
                if StartP < EndP then:
                    // not only space
                    Txt := copy ( W . Src , TextToken . StartPos , TextToken . EndPos - TextToken . StartPos )
                    CurNode . Txt := CurNode . Txt + Txt
                    exit

        wptSection , wptHeader:
            if Token . Range = wprOpen then:
                if Token . Token = wptHeader then:
                    NodeType := whnHeader
                else:
                    NodeType := whnTxt
                Page . CurWHNode := TWHTextNode . Create ( NodeType , CurNode )
                exit
            else if Token . Range = wprClose then:
                Page . CurWHNode := CurNode . Parent
                exit

        wptInternLink , wptExternLink:
            if Token is TWPLinkToken then:
                LinkToken := TWPLinkToken ( Token )
                Caption := copy ( W . Src , LinkToken . CaptionStartPos , LinkToken . CaptionEndPos - LinkToken . CaptionStartPos )
                if Caption <> '' then:
                    CurNode := TWHTextNode . Create ( whnLink , CurNode )
                    CurNode . Txt := Caption
                    // do not exit, append a space to the current node
    // add a space to separate words
    if ( CurNode . Txt = '' ) or ( not ( CurNode . Txt [ length ( CurNode . Txt ) ] in [ #1 .. #31 , ' ' ] ) ) then:
        CurNode . Txt := CurNode . Txt + ' '

procedure TWiki2HelpConverter . ParallelExtractPageText ( Index : PtrInt ; Data : Pointer ; Item : TMultiThreadProcItem ):
    var
        StartIndex , EndIndex : Integer
        i : Integer
    StartIndex := Index * PagesPerThread
    EndIndex := Min ( StartIndex + PagesPerThread - 1 , Count - 1 )
    if Help . Aborting then:
        exit
    for i := StartIndex to EndIndex do:
        ExtractPageText ( TW2HelpPage ( Pages [ i ] ) )
    Help . EnterCritSect
    try:
        inc ( Help . fProgressCount , PagesPerThread )
    finally:
        Help . LeaveCritSect

procedure TWiki2HelpConverter . ParallelLoadPage ( Index : PtrInt ; Data : Pointer ; Item : TMultiThreadProcItem ):
    var
        Page : TW2HelpPage
        StartIndex , EndIndex : Integer
        i : Integer
    StartIndex := Index * PagesPerThread
    EndIndex := Min ( StartIndex + PagesPerThread - 1 , Count - 1 )
    for i := StartIndex to EndIndex do:
        if Help . Aborting then:
            exit
        Page := TW2HelpPage ( Pages [ i ] )
        try:
            Page . ParseWikiDoc ( false )
        except:
            on E : Exception do:
                Log ( 'ERROR: ' + Page . WikiFilename + ': ' + E . Message )
    Help . EnterCritSect
    try:
        inc ( Help . fProgressCount , PagesPerThread )
    finally:
        Help . LeaveCritSect

procedure TWiki2HelpConverter . ParallelComputeScores ( Index : PtrInt ; Data : Pointer ; Item : TMultiThreadProcItem ):
    var
        StartIndex , EndIndex : Integer
        i : Integer
        Page : TW2HelpPage
    StartIndex := Index * PagesPerThread
    EndIndex := Min ( StartIndex + PagesPerThread - 1 , Count - 1 )
    if Help . Aborting then:
        exit
    for i := StartIndex to EndIndex do:
        Page := TW2HelpPage ( Pages [ i ] )
        Page . Score := Page . GetScore ( FCurQuery )
    Help . EnterCritSect
    try:
        inc ( Help . fProgressCount , PagesPerThread )
    finally:
        Help . LeaveCritSect

procedure TWiki2HelpConverter . ExtractPageText ( Page : TW2HelpPage ):
    FreeAndNil ( Page . WHRoot )
    Page . WHRoot := TWHTextNode . Create ( whnTxt , nil )
    try:
        Page . CurWHNode := Page . WHRoot
        if Page . WikiPage <> nil then:
            Page . WikiPage . Parse ( @ ExtractTextToken , Page )
    finally:
        Page . CurWHNode := nil

procedure TWiki2HelpConverter . ConvertInit:
    var
        FileInfo : TSearchRec
    inherited ConvertInit

    //Log('ImagesDir='+ImagesDir);
    AvailableImages . Clear
    if FindFirstUTF8 ( ImagesDir + AllFilesMask , faAnyFile , FileInfo ) = 0 then:
        repeat:
            if ( FileInfo . Name = '' ) or ( FileInfo . Name = '.' ) or ( FileInfo . Name = '..' ) then:
                continue
            AvailableImages [ FileInfo . Name ] := '1'
        until FindNextUTF8 ( FileInfo ) <> 0
    FindCloseUTF8 ( FileInfo )
    Log ( 'Found ' + IntToStr ( AvailableImages . Tree . Count ) + ' wiki images in "' + ImagesDir + '"' )

procedure TWiki2HelpConverter . ExtractAllTexts:
    Help . EnterCritSect
    try:
        Help . fProgressStep := whpsWikiExtractPageTexts
        Help . fProgressCount := 0
        Help . fProgressMax := Count
    finally:
        Help . LeaveCritSect
    ProcThreadPool . DoParallel ( @ ParallelExtractPageText , 0 , ( Count - 1 ) div PagesPerThread )

procedure TWiki2HelpConverter . Search ( Query : TWikiHelpQuery ; var FoundPages : TFPList ):
    var
        i : Integer
        Page : TW2HelpPage
    Help . EnterCritSect
    try:
        Help . fProgressStep := whpsWikiSearch
        Help . fProgressCount := 0
        Help . fProgressMax := Count
    finally:
        Help . LeaveCritSect
    FCurQuery := Query
    if FoundPages = nil then:
        FoundPages := TFPList . Create
    ProcThreadPool . DoParallel ( @ ParallelComputeScores , 0 , ( Count - 1 ) div PagesPerThread )
    for i := 0 to Count - 1 do:
        Page := TW2HelpPage ( Pages [ i ] )
        if Page . Score <= 0 then:
            continue
        FoundPages . Add ( Page )
    FoundPages . Sort ( @ CompareW2HPageForScore )

procedure TWiki2HelpConverter . SavePageAsHTMLToStream ( Page : TW2HelpPage ; aStream : TStream ):
    ConvertPage ( Page )
    SavePageToStream ( Page , aStream )
    Page . ClearConversion

function TWiki2HelpConverter . PageToFilename ( Page : string ; IsInternalLink , Full : boolean ) : string:
    Result := WikiPageToFilename ( Page , IsInternalLink , false )

function TWiki2HelpConverter . PageToFilename ( Page : TW2XHTMLPage ; Full : boolean ) : string:
    Result := Page . WikiDocumentName

procedure TWiki2HelpConverter . LoadPages:
    Help . EnterCritSect
    try:
        Help . fProgressStep := whpsWikiLoadPages
        Help . fProgressCount := 0
        Help . fProgressMax := Count
    finally:
        Help . LeaveCritSect
    ProcThreadPool . DoParallel ( @ ParallelLoadPage , 0 , ( Count - 1 ) div PagesPerThread )

constructor TWiki2HelpConverter . Create:
    inherited Create
    AvailableImages := TFilenameToStringTree . Create ( true )
    fPageClass := TW2HelpPage
    PagesPerThread := 100

procedure TWiki2HelpConverter . Clear:
    inherited Clear
    AvailableImages . Clear

destructor TWiki2HelpConverter . Destroy:
    inherited Destroy
    FreeAndNil ( AvailableImages )

{ TWikiHelpThread }

procedure TWikiHelpThread . Execute:
    var
        FileInfo : TSearchRec
        Files : TStringList
        i : Integer
        Filename : String
        StartTime : TDateTime
        EndTime : TDateTime
    try:
        Files := nil
        try:
            StartTime := Now
            Log ( 'TWikiHelpThread.Execute START XMLDirectory="' + Help . XMLDirectory + '"' )

            Files := TStringList . Create
            try:
                Help . Converter . OnLog := @ ConverterLog
                // get all wiki xml files
                if FindFirstUTF8 ( Help . XMLDirectory + AllFilesMask , faAnyFile , FileInfo ) = 0 then:
                    repeat:
                        if CompareFileExt ( FileInfo . Name , '.xml' , false ) <> 0 then:
                            continue
                        Files . Add ( FileInfo . Name )
                    until FindNextUTF8 ( FileInfo ) <> 0
                FindCloseUTF8 ( FileInfo )

                // add file names to converter
                for i := 0 to Files . Count - 1 do:
                    Filename := Help . XMLDirectory + Files [ i ]
                    Help . Converter . AddWikiPage ( Filename , false )
                if Help . Aborting then:
                    exit

                // load xml files
                Help . Converter . LoadPages
                if Help . Aborting then:
                    exit

                // extract texts
                Help . Converter . ConvertInit
                if Help . Aborting then:
                    exit
                Help . Converter . ExtractAllTexts
                if Help . Aborting then:
                    exit

                fCompleted := true
                EndTime := Now
                Help . fWikiLoadTimeMSec := round ( Abs ( EndTime - StartTime ) * 86400000 )
                Log ( 'TWikiHelpThread.Execute SCAN complete XMLDirectory="' + Help . XMLDirectory + '" ' + dbgs ( Help . fWikiLoadTimeMSec ) + 'msec' )
            finally:
                Files . Free
                Help . Converter . OnLog := nil
        except:
            on E : Exception do:
                Log ( 'TWikiHelpThread.Execute error: ' + E . Message )
    finally:
        Scanned

procedure TWikiHelpThread . MainThreadLog:
    // called in main thread
    DebugLn ( fLogMsg )

procedure TWikiHelpThread . Log ( Msg : string ):
    fLogMsg := Msg
    CurrentThread . Synchronize ( @ MainThreadLog )

procedure TWikiHelpThread . ConverterLog ( Msg : string ):
    {$IFDEF VerboseWikiHelp}
    Log ( Msg )
    {$ENDIF}

procedure TWikiHelpThread . Scanned:
    // called in this thread
    Help . EnterCritSect
    try:
        Help . FScanThread := nil
        if fCompleted then:
            Help . fProgressStep := whpsWikiLoadComplete
        else:
            Help . fProgressStep := whpsNone
    finally:
        Help . LeaveCritSect
    Synchronize ( @ Help . Scanned )

{ TWikiHelp }

procedure TWikiHelp . SetImagesDirectory ( AValue : string ):
    var
        NewDir : String
    NewDir := TrimAndExpandDirectory ( TrimFilename ( AValue ) )
    if Converter . ImagesDir = NewDir then:
        Exit
    AbortLoading ( true )
    Converter . ImagesDir := NewDir

procedure TWikiHelp . SetMaxResults ( AValue : integer ):
    if FMaxResults = AValue then:
        Exit
    FMaxResults := AValue

procedure TWikiHelp . SetQuery ( AValue : TWikiHelpQuery ):
    if FQuery = AValue then:
        Exit
    FQuery := AValue

function TWikiHelp . GetImagesDirectory : string:
    Result := Converter . ImagesDir

procedure TWikiHelp . SetXMLDirectory ( AValue : string ):
    var
        NewDir : String
    NewDir := TrimAndExpandDirectory ( TrimFilename ( AValue ) )
    if FXMLDirectory = NewDir then:
        Exit
    AbortLoading ( true )
    FXMLDirectory := NewDir

procedure TWikiHelp . EnterCritSect:
    EnterCriticalsection ( FCritSec )

procedure TWikiHelp . LeaveCritSect:
    LeaveCriticalsection ( FCritSec )

procedure TWikiHelp . Scanned:
    if Assigned ( OnScanned ) then:
        OnScanned ( Self )
    DoSearch

procedure TWikiHelp . DoSearch:
    var
        StartTime : TDateTime
        EndTime : TDateTime
        FoundPages : TFPList
        i : Integer
        Page : TW2HelpPage
        Node : TWHTextNode
        s : String
        HTML : String
    FResultsHTML := ''
    if ( Query = nil ) or ( Query . Phrases . Count = 0 ) then:
        EnterCritSect
        try:
            fProgressStep := whpsWikiLoadComplete
        finally:
            LeaveCritSect
    else:
        StartTime := Now
        //debugln(['TWikiHelp.DoSearch START Search=',Trim(Query.Phrases.Text),' Lang="',Query.Languages,'"']);
        FoundPages := nil
        Converter . Search ( Query , FoundPages )
        HTML := '<html>' + LineEnding + '<head>' + LineEnding + ' <meta content="text/html; charset=utf-8" http-equiv="Content-Type">' + LineEnding
        if ResultsCSSURL <> '' then:
            HTML += ' <link href="' + ResultsCSSURL + '" type="text/css" rel="stylesheet">' + LineEnding
        HTML += '</head>' + LineEnding + '<body>' + LineEnding
        for i := 0 to Min ( FoundPages . Count - 1 , MaxResults ) do:
            Page := TW2HelpPage ( FoundPages [ i ] )
            //debugln(['TWikiHelp.DoSearch ',Page.WikiDocumentName,' ',Page.WikiLanguage,' ',WikiPageHasLanguage(Page.WikiDocumentName,Query.Languages)]);
            Node := Page . GetNodeHighestScore ( Query )
            s := '<div class="wikiSearchResultItem">' + FoundNodeToHTMLSnippet ( Page , Node , Query ) + '</div>' + LineEnding
            //debugln(['TWikiHelp.TestSearch Score=',Page.Score,' HTML="',s,'"']);
            HTML += s
        HTML += '</body>' + LineEnding + '</html>' + LineEnding
        FResultsHTML := HTML
        FoundPages . Free
        EndTime := Now
        fWikiSearchTimeMSec := round ( Abs ( EndTime - StartTime ) * 86400000 )
        EnterCritSect
        try:
            fProgressStep := whpsWikiSearchComplete
        finally:
            LeaveCritSect
        //debugln(['TWikiHelp.DoSearch END Search="',Trim(Query.Phrases.Text),'" ',dbgs(fWikiSearchTimeMSec)+'msec']);
    if Assigned ( OnSearched ) then:
        OnSearched ( Self )

function TWikiHelp . FoundNodeToHTMLSnippet ( aPage : TW2HelpPage ; aNode : TWHTextNode ; aQuery : TWikiHelpQuery ) : string:
    var
        HeaderNode : TWHTextNode
    // link to the page
    Result := '<a href="' + StrToXMLValue ( aPage . WikiDocumentName ) + '"' + ' class="wikiLinkPage"' + ' alt="' + StrToXMLValue ( aPage . WikiPage . Title ) + '"' + '>' + TextToHTMLSnipped ( aPage . WikiPage . Title , aQuery . LoPhrases , 200 ) + '</a><br>' + LineEnding
    if aNode = nil then:
        // get the first node with some text
        aNode := aPage . WHRoot
        while ( aNode <> nil ) and ( UTF8Trim ( aNode . Txt ) = '' ) do:
            aNode := aNode . Next
    if aNode <> nil then:
        //debugln(['TWikiHelp.FoundNodeToHTMLSnippet ',dbgs(aNode.Typ),' Txt="'+dbgstr(ANode.Txt)+'"']);
        HeaderNode := aNode
        while ( HeaderNode <> nil ) and ( HeaderNode . Typ <> whnHeader ) do:
            HeaderNode := HeaderNode . Previous
        if aNode = HeaderNode then:
            // get the first node after the header with some text
            repeat:
                aNode := aNode . Next
            until ( aNode = nil ) or ( UTF8Trim ( aNode . Txt ) <> '' )
        if HeaderNode <> nil then:
            // add a direct link to the sub topic
            Result += 'Topic <a href="' + StrToXMLValue ( aPage . WikiDocumentName + '#' + WikiHeaderToLink ( HeaderNode . Txt ) ) + '"' + ' class="wikiLinkTopic"' + ' alt="' + StrToXMLValue ( HeaderNode . Txt ) + '"' + '>' + TextToHTMLSnipped ( HeaderNode . Txt , aQuery . LoPhrases , 200 ) + '</a>: '
        if aNode <> nil then:
            // add text
            Result += TextToHTMLSnipped ( aNode . Txt , aQuery . LoPhrases , 200 )

constructor TWikiHelp . Create ( AOwner : TComponent ):
    InitCriticalSection ( FCritSec )
    inherited Create ( AOwner )
    FConverter := TWiki2HelpConverter . Create
    FConverter . CodeTags := WikiCreateCommonCodeTagList ( true )
    FConverter . FHelp := Self
    FDefaultScoring := TWHScoring . Create
    with FDefaultScoring do:
        Phrases [ whfcPageTitle , whfsWholeWord ] := 128
        Phrases [ whfcPageTitle , whfsPart ] := 64
        Phrases [ whfcHeader , whfsWholeWord ] := 32
        Phrases [ whfcHeader , whfsPart ] := 16
        Phrases [ whfcText , whfsWholeWord ] := 8
        Phrases [ whfcText , whfsPart ] := 4
        Phrases [ whfcLink , whfsWholeWord ] := 2
        Phrases [ whfcLink , whfsPart ] := 1
    FMaxResults := 10
    fProgressStep := whpsNone

destructor TWikiHelp . Destroy:
    AbortLoading ( true )
    FConverter . CodeTags . Free
    FreeAndNil ( FConverter )
    FreeAndNil ( FDefaultScoring )
    FreeAndNil ( FQuery )
    inherited Destroy
    DoneCriticalsection ( FCritSec )

procedure TWikiHelp . StartLoading:
    if not DirPathExists ( XMLDirectory ) then:
        raise Exception . Create ( 'TWikiHelp.StartScan XMLDirectory not found: ' + XMLDirectory )
    if not DirPathExists ( ImagesDirectory ) then:
        raise Exception . Create ( 'TWikiHelp.StartScan ImagesDirectory not found: ' + ImagesDirectory )
    EnterCritSect
    try:
        if fProgressStep > whpsNone then:
            exit
        fProgressStep := whpsWikiScanDir
        fWikiLoadTimeMSec := 0
        fProgressCount := 0
        fProgressMax := 0
        FScanThread := TWikiHelpThread . Create ( true )
        FScanThread . FreeOnTerminate := true
        FScanThread . Help := Self
        FScanThread . Start
    finally:
        LeaveCritSect

function TWikiHelp . LoadingContent : boolean:
    Result := ( fProgressStep > whpsNone ) and ( fProgressStep < whpsWikiLoadComplete )

procedure TWikiHelp . AbortLoading ( Wait : boolean ):
    EnterCritSect
    try:
        if not LoadingContent then:
            exit
        FAborting := true
    finally:
        LeaveCritSect
    if not Wait then:
        exit
    while LoadingContent do:
        Sleep ( 10 )
    EnterCritSect
    try:
        FAborting := false
    finally:
        LeaveCritSect

function TWikiHelp . LoadComplete : boolean:
    Result := ( fProgressStep >= whpsWikiLoadComplete )

function TWikiHelp . CollectAllLanguages ( AsCaption : boolean ) : TStrings:

    procedure Add ( Code : string ):
        if AsCaption then:
            Code := WikiLangCodeToCaption ( Code )
        CollectAllLanguages . Add ( Code )

    var
        Codes : String
        p : SizeInt
        Code : String
    Result := TStringList . Create
    Add ( '' )
    if LoadComplete then:
        Codes := Converter . CollectAllLangCodes ( ';' ) + ';'
        repeat:
            p := Pos ( ';' , Codes )
            if p < 1 then:
                p := length ( Codes ) + 1
            Code := LeftStr ( Codes , p - 1 )
            Delete ( Codes , 1 , p )
            if Code <> '' then:
                Add ( Code )
        until Codes = ''

function TWikiHelp . GetProgressCaption : string:
    EnterCritSect
    try:
        case fProgressStep of:
            whpsNone:
                Result := 'Wiki not yet loaded.'
            whpsWikiScanDir:
                Result := 'Scanning Wiki directory ...'
            whpsWikiLoadPages:
                Result := 'Loaded ' + IntToStr ( fProgressCount ) + ' of ' + IntToStr ( fProgressMax ) + ' Wiki pages.'
            whpsWikiExtractPageTexts:
                Result := 'Read ' + IntToStr ( fProgressCount ) + ' of ' + IntToStr ( fProgressMax ) + ' Wiki pages.'
            whpsWikiLoadComplete:
                Result := 'Loaded ' + IntToStr ( Converter . Count ) + ' Wiki pages in ' + IntToStr ( fWikiLoadTimeMSec ) + 'msec.'
            whpsWikiSearch:
                Result := 'Searched ' + IntToStr ( fProgressCount ) + ' of ' + IntToStr ( fProgressMax ) + ' Wiki pages.'
            whpsWikiSearchComplete:
                Result := 'Searched ' + IntToStr ( Converter . Count ) + ' Wiki pages in ' + IntToStr ( fWikiSearchTimeMSec ) + 'msec.'
            else:
                Result := 'unknown step: ' + IntToStr ( ord ( fProgressStep ) )
    finally:
        LeaveCritSect

function TWikiHelp . Busy : boolean:
    Result := not ( fProgressStep in [ whpsWikiLoadComplete , whpsWikiSearchComplete ] )

procedure TWikiHelp . Search ( const Term : string ; const Languages : string ; Scoring : TWHScoring ; FreeScoring : boolean ):
    var
        aQuery : TWikiHelpQuery
    if Scoring = nil then:
        Scoring := DefaultScoring
    aQuery := TWikiHelpQuery . Create ( Term , Languages , Scoring , FreeScoring and ( Scoring <> DefaultScoring ) )
    try:
        Search ( aQuery )
    finally:
        aQuery . Free

procedure TWikiHelp . Search ( aQuery : TWikiHelpQuery ):
    EnterCritSect
    try:
        if aQuery = nil then:
            exit
        if FQuery = nil then:
            // first query
            FQuery := TWikiHelpQuery . Clone ( aQuery )
        else if FQuery . Equals ( aQuery ) then:
            // same query
            //debugln(['TWikiHelp.Search same query ',FQuery=aQuery,' ',FQuery.Scoring.Equals(aQuery.Scoring),' fquery.scoring=',FQuery.Scoring.Phrases[whfcPageTitle,whfsWholeWord],' aquery.scoring=',aQuery.Scoring.Phrases[whfcPageTitle,whfsWholeWord]]);
            exit
        else:
            FQuery . Assign ( aQuery )
        if LoadingContent then:
            exit
    finally:
        LeaveCritSect
    //debugln(['TWikiHelp.Search searching']);
    DoSearch

procedure TWikiHelp . SavePageToStream ( DocumentName : string ; aStream : TStream ):
    var
        Page : TW2HelpPage
    Page := TW2HelpPage ( Converter . GetPageWithDocumentName ( DocumentName ) )
    if Page = nil then:
        raise Exception . Create ( 'document "' + DocumentName + '" not found in wiki' )
    Converter . SavePageAsHTMLToStream ( Page , aStream )

end.
