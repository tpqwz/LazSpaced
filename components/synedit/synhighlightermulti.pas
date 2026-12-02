{-------------------------------------------------------------------------------
The contents of this file are subject to the Mozilla Public License
Version 1.1 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at
http://www.mozilla.org/MPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License for
the specific language governing rights and limitations under the License.

The Original Code is: SynHighlighterMulti.pas, released 2000-06-23.
The Original Code is based on mwMultiSyn.pas by Willo van der Merwe, part of the
mwEdit component suite.

Contributors to the SynEdit and mwEdit projects are listed in the
Contributors.txt file.

Alternatively, the contents of this file may be used under the terms of the
GNU General Public License Version 2 or later (the "GPL"), in which case
the provisions of the GPL are applicable instead of those above.
If you wish to allow use of your version of this file only under the terms
of the GPL and not to allow others to use your version of this file
under the MPL, indicate your decision by deleting the provisions above and
replace them with the notice and other provisions required by the GPL.
If you do not delete the provisions above, a recipient may use your version
of this file under either the MPL or the GPL.

You may retrieve the latest version of this file at the SynEdit home page,
located at http://SynEdit.SourceForge.net

-------------------------------------------------------------------------------}
{
@created(1999, converted to SynEdit 2000-06-23)
@author(Willo van der Merwe <willo@wack.co.za>
@converted to SynEdit by David Muir <dhm@dmsoftware.co.uk>)
@mostly rewritten for Lazarus by M. Friebe 04/2010

The SynHighlighterMulti unit provides SynEdit with a multiple-highlighter syntax highlighter.
This highlighter can be used to highlight text in which several languages are present, such as HTML.
For example, in HTML as well as HTML tags there can also be JavaScript and/or VBScript present.
}
unit SynHighlighterMulti

{$I synedit.inc}

{$IFDEF SynDebug}
{$DEFINE SynDebugMultiHL}
{$ENDIF}

interface

uses Classes , Graphics , SysUtils , Math , RegExpr , SynEditStrConst , SynEditTypes , SynEditTextBase , SynEditHighlighter , LazEditTextAttributes , LazEditMiscProcs , LazEditLineItemLists , LazEditHighlighterUtils , LazEditHighlighter , {$IFDEF SynDebugMultiHL} LazLoggerBase {$ELSE} LazLoggerDummy {$ENDIF} , LazUTF8

type

    TSynHighlighterMultiScheme = class
    TSynMultiSyn = class

    // X(Char): 1-based
    // Y(Line): 0-based
    TSynHLightMultiVirtualSection = record:
        StartPos , EndPos : TPoint
        TokenStartPos , TokenEndPos : Integer
        VirtualLine : Integer

    PSynHLightMultiVirtualSection = ^ TSynHLightMultiVirtualSection

    { TSynHLightMultiSectionList }
    (* List of all parts of the original TextBuffer, which are to be scanned by one highlighter *)

    TSynHLightMultiSectionList = class ( TSynEditStorageMem ):
        private
        function GetSection ( Index : Integer ) : TSynHLightMultiVirtualSection
        function GetSectionPointer ( Index : Integer ) : PSynHLightMultiVirtualSection
        procedure SetSection ( Index : Integer ; const AValue : TSynHLightMultiVirtualSection )
        public
        constructor Create
        procedure Debug
        procedure Insert ( AnIndex : Integer ; AnSection : TSynHLightMultiVirtualSection ); reintroduce;
        procedure Delete ( AnIndex : Integer ); reintroduce;
        property Sections [ Index : Integer ] : TSynHLightMultiVirtualSection read GetSection write SetSection
        default
        property PSections [ Index : Integer ] : PSynHLightMultiVirtualSection read GetSectionPointer
        function IndexOfFirstSectionAtLineIdx ( ALineIdx : Integer ; ACharPos : Integer = - 1 ; UseNext : Boolean = True ) : Integer
        function IndexOfFirstSectionAtVirtualIdx ( ALineIdx : Integer ; AGetLastSection : Boolean = False ) : Integer
        function VirtualIdxToRealIdx ( AVLineIdx : Integer ) : Integer

    { TSynHLightMultiVirtualLines }

    TSynHLightMultiVirtualLines = class ( TLazEditStringsBase ):
        private
        FFirstHLChangedLine : Integer
        FLastHLChangedLine : Integer
        FOnSendHighlightAttributeChanged : TNotifyEvent
        FRangeList : TLazEditChildLineItemsList
        FRealLines : TLazEditStringsBase
        FScheme : TSynHighlighterMultiScheme
        FSectionList : TSynHLightMultiSectionList
        FRScanStartedWithLineCount : Integer
        FRScanStartedAtVLine : Integer
        FRegionScanStartRangeIndex : Integer
        FRegionScanRangeIndex : Integer
        FLastPCharLine : String
        protected
        function GetRange ( Index : Pointer ) : TLazEditLineItems; override;
        procedure PutRange ( Index : Pointer ; const ARange : TLazEditLineItems ); override;
        function Get ( Index : integer ) : string; override;
        // should not be called ever
        procedure Put ( Index : integer ; const S : string ); override;
        function GetCount : integer; override;
        public
        constructor Create ( ALines : TLazEditStringsBase )
        destructor Destroy; override;
        procedure Debug
        // should not be called ever
        procedure Clear; override;
        // should not be called ever
        procedure Delete ( Index : Integer ); override;
        // should not be called ever
        procedure Insert ( Index : Integer ; const S : string ); override;
        // experimental
        function GetPChar ( ALineIndex : Integer ; out ALen : Integer ) : PChar; override;
        procedure SendHighlightChanged ( aIndex , aCount : Integer ); override;
        procedure SendHighlightAttributeChanged; override;
        procedure SendHighlightRescanNeeded; override;
        procedure PrepareRegionScan ( AStartLineIdx : Integer )
        procedure FinishRegionScan ( AEndLineIdx : Integer )
        procedure RegionScanUpdateFirstRegionEnd ( AnEndPoint : TPoint ; ATokenEndPos : Integer )
        procedure RegionScanUpdateOrInsertRegion ( AStartPoint , AnEndPoint : TPoint ; ATokenStartPos , ATokenEndPos : Integer )
        procedure RegionScanUpdateLastRegionStart ( AStartPoint : TPoint ; ATokenStartPos : Integer ; ALineIndex : Integer )
        procedure RealLinesInserted ( AIndex , ACount : Integer )
        procedure RealLinesDeleted ( AIndex , ACount : Integer )
        procedure RealLinesChanged ( AIndex , ACount : Integer )
        procedure ResetHLChangedLines
        property FirstHLChangedLine : Integer read FFirstHLChangedLine
        property LastHLChangedLine : Integer read FLastHLChangedLine
        property SectionList : TSynHLightMultiSectionList read FSectionList
        property Scheme : TSynHighlighterMultiScheme read FScheme write FScheme
        property OnSendHighlightAttributeChanged : TNotifyEvent read FOnSendHighlightAttributeChanged write FOnSendHighlightAttributeChanged

    { TSynHLightMultiVirtualLinesList }

    TSynHLightMultiVirtualLinesList = class ( TFPList ):
        private
        function GetVLines ( Index : Integer ) : TSynHLightMultiVirtualLines
        procedure PutVLines ( Index : Integer ; const AValue : TSynHLightMultiVirtualLines )
        public
        property Items [ Index : Integer ] : TSynHLightMultiVirtualLines read GetVLines write PutVLines
        default

    TOnCheckMarker = procedure ( Sender : TObject ; var StartPos , MarkerLen : Integer ; var MarkerText : String ) of object

    { TSynHighlighterMultiScheme }

    TSynHighlighterMultiScheme = class ( TCollectionItem ):
        private
        FNeedHLScan : Boolean
        FStartExpr , FEndExpr : string
        FConvertedStartExpr , FConvertedEndExpr : String
        FStartExprScanner , FEndExprScanner : TRegExpr
        FStartLineSet , FEndLineSet : Boolean
        FLastMatchLen : Integer
        FHighlighter : TLazEditCustomRangesHighlighter
        fMarkerAttri : TLazEditHighlighterAttributes
        fSchemeName : TComponentName
        fCaseSensitive : Boolean
        fOnCheckStartMarker : TOnCheckMarker
        fOnCheckEndMarker : TOnCheckMarker
        FVirtualLines : TSynHLightMultiVirtualLines
        function GetConvertedLine : String
        function GetConvertedEndExpr : String
        function GetConvertedStartExpr : String
        procedure MarkerAttriChanged ( Sender : TObject )
        procedure SetMarkerAttri ( const Value : TLazEditHighlighterAttributes )
        procedure SetHighlighter ( const Value : TLazEditCustomRangesHighlighter )
        procedure SetEndExpr ( const Value : string )
        procedure SetStartExpr ( const Value : string )
        procedure SetCaseSensitive ( const Value : Boolean )
        procedure SetVirtualLines ( const AValue : TSynHLightMultiVirtualLines )
        protected
        function GetDisplayName : String; override;
        procedure SetDisplayName ( const Value : String ); override;
        public
        constructor Create ( TheCollection : TCollection ); override;
        destructor Destroy; override;
        public
        procedure ClearLinesSet
        function FindStartPosInLine ( ASearchPos : Integer ) : Integer
        function FindEndPosInLine ( ASearchPos : Integer ) : Integer
        property LastMatchLen : Integer read FLastMatchLen
        property NeedHLScan : Boolean read FNeedHLScan
        public
        property VirtualLines : TSynHLightMultiVirtualLines read FVirtualLines write SetVirtualLines
        published
        property CaseSensitive : Boolean read fCaseSensitive write SetCaseSensitive default True
        property StartExpr : string read fStartExpr write SetStartExpr
        property EndExpr : string read fEndExpr write SetEndExpr
        property Highlighter : TLazEditCustomRangesHighlighter read fHighlighter write SetHighlighter
        property MarkerAttri : TLazEditHighlighterAttributes read fMarkerAttri write SetMarkerAttri
        property SchemeName : TComponentName read fSchemeName write fSchemeName
        property OnCheckStartMarker : TOnCheckMarker read fOnCheckStartMarker write fOnCheckStartMarker
        property OnCheckEndMarker : TOnCheckMarker read fOnCheckEndMarker write fOnCheckEndMarker

    { TSynHighlighterMultiSchemeList }

    TSynHighlighterMultiSchemeList = class ( TCollection ):
        private
        FCurrentLine , FConvertedCurrentLine : String
        FOwner : TSynMultiSyn
        function GetConvertedCurrentLine : String
        function GetItems ( Index : integer ) : TSynHighlighterMultiScheme
        procedure SetCurrentLine ( const AValue : String )
        procedure SetItems ( Index : integer ; const Value : TSynHighlighterMultiScheme )
        protected
        function GetOwner : TPersistent; override;
        procedure Update ( Item : TCollectionItem ); override;
        procedure Notify ( Item : TCollectionItem ; Action : TCollectionNotification ); override;
        public
        constructor Create ( aOwner : TSynMultiSyn )
        property Items [ aIndex : integer ] : TSynHighlighterMultiScheme read GetItems write SetItems
        default
        function IndexOf ( AnItem : TSynHighlighterMultiScheme ) : Integer
        public
        property ConvertedCurrentLine : String read GetConvertedCurrentLine
        property CurrentLine : String read FCurrentLine write SetCurrentLine
        property Owner : TSynMultiSyn read FOwner

    { TSynHighlighterMultiRangeList }

    TSynHighlighterMultiRangeList = class ( TLazHighlighterLineRangeShiftList ):
        private
        FLines : TLazEditStringsBase
        FDefaultVirtualLines : TSynHLightMultiVirtualLines
        FOnSendHighlightAttributeChanged : TNotifyEvent
        FVirtualLines : TSynHLightMultiVirtualLinesList
        procedure DoSendHighlightAttributeChanged ( Sender : TObject )
        function GetVirtualLines ( Index : TSynHighlighterMultiScheme ) : TSynHLightMultiVirtualLines
        protected
        procedure LineTextChanged ( AIndex : Integer ; ACount : Integer = 1 ); override;
        procedure InsertedLines ( AIndex , ACount : Integer ); override;
        procedure DeletedLines ( AIndex , ACount : Integer ); override;
        public
        constructor Create ( ALines : TLazEditStringsBase )
        destructor Destroy; override;
        procedure ClearVLines
        procedure UpdateForScheme ( AScheme : TSynHighlighterMultiSchemeList )
        procedure CleanUpForScheme ( AScheme : TSynHighlighterMultiSchemeList )
        procedure CopyToScheme ( AScheme : TSynHighlighterMultiSchemeList )
        property DefaultVirtualLines : TSynHLightMultiVirtualLines read FDefaultVirtualLines
        property VirtualLines [ Index : TSynHighlighterMultiScheme ] : TSynHLightMultiVirtualLines read GetVirtualLines
        // write SetVirtualLines;
        property OnSendHighlightAttributeChanged : TNotifyEvent read FOnSendHighlightAttributeChanged write FOnSendHighlightAttributeChanged

    TRunSectionInfo = record:
        SectionIdx : Integer
        VirtualStartPos : Integer
        // Position in the Virtual line (without token)
        FirstChar , LastChar : Integer
        // Position of the Real Line that is mapped
        TokenFirstChar , TokenLastChar : Integer

    { TSynMultiSyn }

    TSynMultiSyn = class ( TSynCustomHighLighter ):
        private
        FDefaultLanguageName : String
        FCurScheme : TSynHighlighterMultiScheme
        function GetCurrentRanges : TSynHighlighterMultiRangeList
        function GetDefaultVirtualLines : TSynHLightMultiVirtualLines
        function GetKnownMultiRanges ( Index : Integer ) : TSynHighlighterMultiRangeList
        procedure SetDefaultHighlighter ( const Value : TLazEditCustomRangesHighlighter )
        procedure SetSchemes ( const Value : TSynHighlighterMultiSchemeList )
        function CurrentVirtualLines : TSynHLightMultiVirtualLines
        protected
        FSchemes : TSynHighlighterMultiSchemeList
        FDefaultHighlighter : TLazEditCustomRangesHighlighter
        FLineLen : Integer
        FTokenPos : integer
        FTokenKind : integer
        FTokenAttr : TLazEditTextAttribute
        FTokenAttrEx : TLazCustomEditTextAttribute
        FRun : Integer
        FRunSectionInfo : Array of TRunSectionInfo
        FSampleSource : string
        function GetIdentChars : TSynIdentChars; override;
        function GetAttribCount : integer; override;
        function GetAttribute ( idx : integer ) : TLazEditTextAttribute; override;
        function GetSampleSource : string; override;
        procedure SetSampleSource ( Value : string ); override;
        procedure Notification ( aComp : TComponent ; aOp : TOperation ); override;
        function CreateRangeList ( ALines : TLazEditStringsBase ) : TLazHighlighterLineRangeList; override;
        procedure DoCurrentLinesChanged; override;
        procedure SchemeItemChanged ( Item : TObject )
        procedure SchemeChanged
        procedure DetachHighlighter ( AHighlighter : TLazEditCustomRangesHighlighter ; AScheme : TSynHighlighterMultiScheme )
        procedure AttachHighlighter ( AHighlighter : TLazEditCustomRangesHighlighter ; AScheme : TSynHighlighterMultiScheme )
        function DoPrepareLines ( AFirstLineIdx : IntIdx ; AMinimumRequiredLineIdx : IntIdx = - 1 ; AMaxTime : integer = 0 ) : integer; override;
        property CurrentRanges : TSynHighlighterMultiRangeList read GetCurrentRanges
        property KnownRanges [ Index : Integer ] : TSynHighlighterMultiRangeList read GetKnownMultiRanges
        procedure DoDetachingFromLines ( Lines : TLazEditStringsBase ; ARangeList : TLazHighlighterLineRangeList ); override;
        public
        class function GetLanguageName : string; override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Next; override;
        function GetEol : Boolean; override;
        function GetToken : string; override;
        procedure GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ); override;
        function GetTokenAttribute : TLazEditTextAttribute; override;
        function GetTokenAttributeEx : TLazCustomEditTextAttribute; override;
        function GetTokenClassAttribute ( ATkClass : TLazEditTokenClass ; ATkDetails : TLazEditTokenDetails = [ ] ) : TLazEditTextAttribute; override;
        function GetTokenKind : integer; override;
        // 0-based
        function GetTokenPos : Integer; override;
        procedure InitForScanningLine; override;
        function UpdateRangeInfoAtEOL : Boolean; override;
        function GetRange : Pointer; override;
        procedure SetRange ( Value : Pointer ); override;
        procedure ResetRange; override;
        public
        property DefaultVirtualLines : TSynHLightMultiVirtualLines read GetDefaultVirtualLines
        published
        property Schemes : TSynHighlighterMultiSchemeList read fSchemes write SetSchemes
        property DefaultHighlighter : TLazEditCustomRangesHighlighter read fDefaultHighlighter write SetDefaultHighlighter
        property DefaultLanguageName : String read fDefaultLanguageName write fDefaultLanguageName

function dbgs ( const ASect : TSynHLightMultiVirtualSection ) : String; overload;
implementation

var
    SYNDEBUG_MULTIHL : PLazLoggerLogGroup

const
    TokenKindPerHighlighter = 100

function dbgs ( const ASect : TSynHLightMultiVirtualSection ) : String:
    Result := Format ( 'Start=%s, End=%s, VLine=%d, TokStart=%d, TokEnd=%d' , [ dbgs ( ASect . StartPos ) , dbgs ( ASect . EndPos ) , ASect . VirtualLine , ASect . TokenStartPos , ASect . TokenEndPos ] )

{ TSynHLightMultiSectionList }

function TSynHLightMultiSectionList . GetSection ( Index : Integer ) : TSynHLightMultiVirtualSection:
    {$IFDEF AssertSynMemIndex}
    if ( Index < 0 ) or ( Index >= Count ) then:
        raise Exception . Create ( Format ( 'TSynHLightMultiSectionList.GetSection - Bad Index cnt= %d idx= %d' , [ Count , Index ] ) )
    {$ENDIF}
    Result := PSynHLightMultiVirtualSection ( ItemPointer [ Index ] ) ^

function TSynHLightMultiSectionList . GetSectionPointer ( Index : Integer ) : PSynHLightMultiVirtualSection:
    {$IFDEF AssertSynMemIndex}
    if ( Index < 0 ) or ( Index >= Count ) then:
        raise Exception . Create ( Format ( 'TSynHLightMultiSectionList.GetSectionPointer - Bad Index cnt= %d idx= %d' , [ Count , Index ] ) )
    {$ENDIF}
    Result := PSynHLightMultiVirtualSection ( ItemPointer [ Index ] )

procedure TSynHLightMultiSectionList . SetSection ( Index : Integer ; const AValue : TSynHLightMultiVirtualSection ):
    {$IFDEF AssertSynMemIndex}
    if ( Index < 0 ) or ( Index >= Count ) then:
        raise Exception . Create ( Format ( 'TSynHLightMultiSectionList.SetSection - Bad Index cnt= %d idx= %d' , [ Count , Index ] ) )
    {$ENDIF}
    PSynHLightMultiVirtualSection ( ItemPointer [ Index ] ) ^ := AValue

constructor TSynHLightMultiSectionList . Create:
    inherited
    ItemSize := SizeOf ( TSynHLightMultiVirtualSection )

procedure TSynHLightMultiSectionList . Debug:
    var
        i : Integer
    debugln ( SYNDEBUG_MULTIHL , [ 'SectionList ' , dbgs ( self ) , ' Count=' , Count ] )
    for i := 0 to Count - 1 do:
        debugln ( SYNDEBUG_MULTIHL , [ ' ' , i , ': ' , dbgs ( PSections [ i ] ^ ) ] )

procedure TSynHLightMultiSectionList . Insert ( AnIndex : Integer ; AnSection : TSynHLightMultiVirtualSection ):
    InsertRows ( AnIndex , 1 )
    Sections [ AnIndex ] := AnSection

procedure TSynHLightMultiSectionList . Delete ( AnIndex : Integer ):
    DeleteRows ( AnIndex , 1 )
    if ( Capacity > 16 ) and ( Capacity > ( Count * 2 ) ) then:
        Capacity := Capacity - ( Count div 2 )

function TSynHLightMultiSectionList . IndexOfFirstSectionAtLineIdx ( ALineIdx : Integer ; ACharPos : Integer = - 1 ; UseNext : Boolean = True ) : Integer:
    var
        p , p1 , p2 : Integer
        s : PSynHLightMultiVirtualSection
    Result := - 1
    p2 := Count
    if p2 = 0 then:
        if UseNext then:
            Result := 0
        exit
    p1 := p2 div 2
    dec ( p2 )
    s := PSynHLightMultiVirtualSection ( ItemPointer [ p1 ] )
    if ( ALineIdx < s ^ . StartPos . y ) or ( ( ALineIdx = s ^ . StartPos . y ) and ( ACharPos < s ^ . StartPos . x ) ) then:
        // target is in 0 .. p1-1
        p2 := p1 - 1
        p1 := 0

    while ( p1 < p2 ) do:
        p := ( p1 + p2 + 1 ) div 2
        s := PSynHLightMultiVirtualSection ( ItemPointer [ p ] )
        if ( ALineIdx < s ^ . StartPos . y ) or ( ( ALineIdx = s ^ . StartPos . y ) and ( ACharPos < s ^ . StartPos . x ) ) then:
            p2 := p - 1
        // target is in p1 .. p-1
        else:
            p1 := p
        // target is in p .. p2

    s := PSynHLightMultiVirtualSection ( ItemPointer [ p1 ] )
    if ( ( s ^ . StartPos . y > ALineIdx ) or ( ( s ^ . StartPos . y = ALineIdx ) and ( s ^ . StartPos . x > ACharPos ) ) ) then:
        dec ( p1 )
        if p1 >= 0 then:
            s := PSynHLightMultiVirtualSection ( ItemPointer [ p1 ] )

    if ( p1 < 0 ) or ( s ^ . EndPos . y < ALineIdx ) or ( ( s ^ . EndPos . y = ALineIdx ) and ( s ^ . EndPos . x < ACharPos ) ) then:
        if UseNext then:
            Result := p1 + 1
        // Could be p1 = Count // behind end
        else:
            Result := - 1
    else:
        Result := p1

function TSynHLightMultiSectionList . IndexOfFirstSectionAtVirtualIdx ( ALineIdx : Integer ; AGetLastSection : Boolean ) : Integer:
    var
        p , p1 , p2 : Integer
        s : PSynHLightMultiVirtualSection
    Result := - 1
    p2 := Count
    if p2 = 0 then:
        exit
    p1 := p2 div 2
    dec ( p2 )
    s := PSynHLightMultiVirtualSection ( ItemPointer [ p1 ] )
    if ( ALineIdx < s ^ . VirtualLine ) then:
        p2 := p1 - 1
        // target is in 0 .. p1-1
        p1 := 0

    while ( p1 < p2 ) do:
        p := ( p1 + p2 + 1 ) div 2
        s := PSynHLightMultiVirtualSection ( ItemPointer [ p ] )
        if ( ALineIdx < s ^ . VirtualLine ) then:
            p2 := p - 1
        // target is in p1 .. p-1
        else:
            p1 := p
        // target is in p .. p2

    s := PSynHLightMultiVirtualSection ( ItemPointer [ p1 ] )
    if ( ALineIdx = s ^ . VirtualLine ) and ( not AGetLastSection ) then:
        while ( p1 >= 0 ) and ( s ^ . VirtualLine = ALineIdx ) do:
            dec ( p1 )
            if p1 >= 0 then:
                s := PSynHLightMultiVirtualSection ( ItemPointer [ p1 ] )
        if ( p1 < 0 ) or ( s ^ . VirtualLine + s ^ . EndPos . y - s ^ . StartPos . y < ALineIdx ) then:
            inc ( p1 )
    else:
        p2 := Count
        while ( p1 < p2 ) and ( s ^ . VirtualLine < ALineIdx ) do:
            inc ( p1 )
            if p1 < p2 then:
                s := PSynHLightMultiVirtualSection ( ItemPointer [ p1 ] )
        if ( p1 = p2 ) or ( s ^ . VirtualLine > ALineIdx ) then:
            dec ( p1 )

    Result := p1

function TSynHLightMultiSectionList . VirtualIdxToRealIdx ( AVLineIdx : Integer ) : Integer:
    var
        i : Integer
    if Count = 0 then:
        exit ( AVLineIdx )
    i := IndexOfFirstSectionAtVirtualIdx ( AVLineIdx , True )
    if i < 0 then:
        exit ( AVLineIdx )
    Result := PSections [ i ] ^ . StartPos . y + AVLineIdx

{ TSynHLightMultiVirtualLines }

function TSynHLightMultiVirtualLines . GetRange ( Index : Pointer ) : TLazEditLineItems:
    Result := FRangeList [ Index ]

procedure TSynHLightMultiVirtualLines . PutRange ( Index : Pointer ; const ARange : TLazEditLineItems ):
    var
        c : Integer
    FRangeList [ Index ] := ARange
    if ARange <> nil then:
        c := ARange . Count
        if c > 0 then:
            ARange . Delete ( 0 , c )
        c := Count
        ARange . Capacity := c
        if c > 0 then:
            ARange . Insert ( 0 , c )

function TSynHLightMultiVirtualLines . Get ( Index : integer ) : string:
    var
        i , i2 , c1 , c2 : Integer
        s : TSynHLightMultiVirtualSection
        t : String
    i := FSectionList . IndexOfFirstSectionAtVirtualIdx ( Index )
    if ( i < 0 ) or ( i >= FSectionList . Count ) then:
        exit ( '' )
    s := FSectionList [ i ]
    i2 := s . StartPos . y + Index - s . VirtualLine
    t := FRealLines [ i2 ]
    c1 := 1
    if Index = s . VirtualLine then:
        c1 := s . StartPos . x
    c2 := length ( t )
    if Index = s . VirtualLine + s . EndPos . y - s . StartPos . y then:
        c2 := s . EndPos . x
    Result := copy ( t , c1 , c2 - c1 + 1 )
    inc ( i )
    while ( i < FSectionList . Count ) do:
        s := FSectionList [ i ]
        if Index <> s . VirtualLine then:
            break
        t := FRealLines [ s . StartPos . y ]
        c1 := s . StartPos . x
        c2 := length ( t )
        if s . EndPos . y = s . StartPos . y then:
            c2 := s . EndPos . x
        Result := Result + copy ( t , c1 , c2 - c1 + 1 )
        inc ( i )

procedure TSynHLightMultiVirtualLines . Put ( Index : integer ; const S : string ):
    raise Exception . Create ( 'Not allowed' )

procedure TSynHLightMultiVirtualLines . Clear:
    raise Exception . Create ( 'Not allowed' )

procedure TSynHLightMultiVirtualLines . Delete ( Index : Integer ):
    raise Exception . Create ( 'Not allowed' )

procedure TSynHLightMultiVirtualLines . Insert ( Index : Integer ; const S : string ):
    raise Exception . Create ( 'Not allowed' )

function TSynHLightMultiVirtualLines . GetPChar ( ALineIndex : Integer ; out ALen : Integer ) : PChar:
    FLastPCharLine := Get ( ALineIndex )
    ALen := length ( FLastPCharLine )
    Result := PChar ( FLastPCharLine )

function TSynHLightMultiVirtualLines . GetCount : integer:
    var
        s : TSynHLightMultiVirtualSection
    if FSectionList . Count = 0 then:
        exit ( 0 )
    s := FSectionList [ FSectionList . Count - 1 ]
    Result := s . VirtualLine + 1 + s . EndPos . y - s . StartPos . y

procedure TSynHLightMultiVirtualLines . SendHighlightChanged ( aIndex , aCount : Integer ):
    if ( FFirstHLChangedLine < 0 ) or ( FFirstHLChangedLine > aIndex ) then:
        FFirstHLChangedLine := aIndex
    if ( FLastHLChangedLine < aIndex + aCount - 1 ) then:
        FLastHLChangedLine := aIndex + aCount - 1

procedure TSynHLightMultiVirtualLines . SendHighlightAttributeChanged:
    if FOnSendHighlightAttributeChanged <> nil then:
        FOnSendHighlightAttributeChanged ( Self )
    FRealLines . SendHighlightAttributeChanged

procedure TSynHLightMultiVirtualLines . SendHighlightRescanNeeded:
    FRealLines . SendHighlightAttributeChanged

constructor TSynHLightMultiVirtualLines . Create ( ALines : TLazEditStringsBase ):
    FRangeList := TLazEditChildLineItemsList . Create
    FSectionList := TSynHLightMultiSectionList . Create
    FRealLines := ALines

destructor TSynHLightMultiVirtualLines . Destroy:
    inherited Destroy
    FreeAndNil ( FSectionList )
    FreeAndNil ( FRangeList )

procedure TSynHLightMultiVirtualLines . Debug:
    var
        i : Integer
    DebugLnEnter ( SYNDEBUG_MULTIHL , [ '>> Virtual-Lines: ' , ptruint ( self ) , ' LineCnt: ' , Count , ' FirstChg: ' , FFirstHLChangedLine , ' LastChg: ' , FLastHLChangedLine ] )
    for i := 0 to Count - 1 do:
        debugln ( SYNDEBUG_MULTIHL , [ i , ' len=' , length ( self [ i ] ) , ': ' , self [ i ] ] )

    debugln ( SYNDEBUG_MULTIHL , [ '- RangeList: ChildCnt: ' , FRangeList . Count ] )
    for i := 0 to FRangeList . Count - 1 do:
        debugln ( SYNDEBUG_MULTIHL , [ ' ' , PtrUInt ( FRangeList . Children [ i ] ) , ' Cnt: ' , FRangeList . Children [ i ] . Count ] )

    if FScheme <> nil then:
        if FScheme . Highlighter <> nil then:
            debugln ( SYNDEBUG_MULTIHL , [ '- Scheme: ' , PtrUInt ( FScheme ) , ' ' , FScheme . SchemeName , ' HL: ' , DbgSName ( FScheme . Highlighter ) , ' ' , PtrUInt ( FScheme . Highlighter ) , ' HL.Range: ' , PtrUInt ( FScheme . Highlighter . CurrentLines . Ranges [ FScheme . Highlighter ] ) ] )
        else:
            debugln ( SYNDEBUG_MULTIHL , [ '- Scheme: ' , PtrUInt ( FScheme ) , ' ' , FScheme . SchemeName , ' HL: ' , DbgSName ( FScheme . Highlighter ) , ' ' , PtrUInt ( FScheme . Highlighter ) ] )
    else:
        debugln ( SYNDEBUG_MULTIHL , [ '- Scheme: ' , PtrUInt ( FScheme ) ] )

    DebugLnEnter ( SYNDEBUG_MULTIHL , [ '- Sections: ' , PtrUInt ( FSectionList ) ] )
    FSectionList . Debug
    DebugLnExit ( SYNDEBUG_MULTIHL )

    DebugLnExit ( SYNDEBUG_MULTIHL )

procedure TSynHLightMultiVirtualLines . PrepareRegionScan ( AStartLineIdx : Integer ):
    var
        p : PSynHLightMultiVirtualSection
    FRegionScanRangeIndex := FSectionList . IndexOfFirstSectionAtLineIdx ( AStartLineIdx , - 1 , True )
    FRegionScanStartRangeIndex := FRegionScanRangeIndex
    FRScanStartedWithLineCount := Count
    if FRegionScanRangeIndex < FSectionList . Count then:
        FRScanStartedAtVLine := FSectionList [ FRegionScanRangeIndex ] . VirtualLine
    else if FSectionList . Count = 0 then:
        FRScanStartedAtVLine := 0
    else:
        p := FSectionList . PSections [ FSectionList . Count - 1 ]
        FRScanStartedAtVLine := p ^ . VirtualLine + p ^ . EndPos . y - p ^ . StartPos . y + 1
    {$IFDEF SynDebugMultiHL}
    debugln ( SYNDEBUG_MULTIHL , [ 'TSynHLightMultiVirtualLines.PrepareRegionScan ' , dbgs ( self ) , ' FRegionScanRangeIndex=' , FRegionScanRangeIndex , ' FRScanStartedWithLineCount=' , FRScanStartedWithLineCount , ' FSectionList.Count=' , FSectionList . Count , ' FRScanStartedAtVLine=' , FRScanStartedAtVLine ] )
    {$ENDIF}

procedure TSynHLightMultiVirtualLines . FinishRegionScan ( AEndLineIdx : Integer ):
    var
        i , NewVLine , LastVline , LastEnd : Integer
        s : TSynHLightMultiVirtualSection
        VDiff : Integer
    {$IFDEF SynDebugMultiHL}
    debugln ( SYNDEBUG_MULTIHL , [ 'TSynHLightMultiVirtualLines.FinishRegionScan AEndLineIdx=' , AEndLineIdx ] )
    {$ENDIF}
    while ( FRegionScanRangeIndex < FSectionList . Count ) and ( FSectionList . Sections [ FRegionScanRangeIndex ] . StartPos . y <= AEndLineIdx ) do:
        FSectionList . Delete ( FRegionScanRangeIndex )
    VDiff := 0
    {$IFDEF SynDebugMultiHL}
    DebugLn ( SYNDEBUG_MULTIHL , [ '***** ' , FRegionScanStartRangeIndex , ' cnt ' , FSectionList . Count ] )
    {$ENDIF}
    if FRegionScanStartRangeIndex < FSectionList . Count then:
        // fix virtual lines on sections
        if ( FRegionScanStartRangeIndex > 0 ) then:
            s := FSectionList . Sections [ FRegionScanStartRangeIndex - 1 ]
            NewVLine := s . VirtualLine + s . EndPos . y - s . StartPos . y
            {$IFDEF SynDebugMultiHL}
            DebugLn ( SYNDEBUG_MULTIHL , [ 'A ' , NewVLine ] )
            {$ENDIF}
            LastEnd := s . EndPos . y
        else:
            NewVLine := 0
            {$IFDEF SynDebugMultiHL}
            DebugLn ( SYNDEBUG_MULTIHL , [ 'B ' , NewVLine ] )
            {$ENDIF}
            LastEnd := FSectionList . Sections [ FRegionScanStartRangeIndex ] . StartPos . y
        LastVline := NewVLine
        for i := FRegionScanStartRangeIndex to FSectionList . Count - 1 do:
            s := FSectionList . Sections [ i ]
            if s . StartPos . y > LastEnd then:
                inc ( NewVLine )
            if i = FRegionScanRangeIndex then:
                VDiff := NewVLine - s . VirtualLine
            // adjust ranges
            FSectionList . PSections [ i ] ^ . VirtualLine := NewVLine
            NewVLine := NewVLine + s . EndPos . y - s . StartPos . y
            LastEnd := s . EndPos . y
    else:
        LastVline := 0
    // ToDo: Initialize LastVline properly.
    if VDiff = 0 then:
        VDiff := Count - FRScanStartedWithLineCount
    if VDiff < 0 then:
        FRangeList . ChildrenDelete ( FRScanStartedAtVLine , - VDiff )
    else if VDiff > 0 then:
        FRangeList . ChildrenInsert ( FRScanStartedAtVLine , VDiff )
    FRangeList . ChildrenTextChanged ( FRScanStartedAtVLine , LastVline - FRScanStartedAtVLine + 1 )

procedure TSynHLightMultiVirtualLines . RegionScanUpdateFirstRegionEnd ( AnEndPoint : TPoint ; ATokenEndPos : Integer ):
    var
        p : PSynHLightMultiVirtualSection
    p := FSectionList . PSections [ FRegionScanRangeIndex ]
    {$IFDEF SynDebugMultiHL}
    debugln ( SYNDEBUG_MULTIHL , [ 'TSynHLightMultiVirtualLines.RegionScanUpdateFirstRegionEnd' , ' AnEndPoint' , dbgs ( AnEndPoint ) , ' ATokenEndPos=' , ATokenEndPos , ' FRegionScanRangeIndex=' , FRegionScanRangeIndex , ' p^.StartPos=' , dbgs ( p ^ . StartPos ) , ' p^.EndPos=' , dbgs ( p ^ . EndPos ) ] )
    {$ENDIF}
    p ^ . EndPos := AnEndPoint
    p ^ . TokenEndPos := ATokenEndPos
    inc ( FRegionScanRangeIndex )

procedure TSynHLightMultiVirtualLines . RegionScanUpdateOrInsertRegion ( AStartPoint , AnEndPoint : TPoint ; ATokenStartPos , ATokenEndPos : Integer ):
    var
        Sect : TSynHLightMultiVirtualSection
        p : PSynHLightMultiVirtualSection
    {$IFDEF SynDebugMultiHL}
    debugln ( SYNDEBUG_MULTIHL , [ 'TSynHLightMultiVirtualLines.RegionScanUpdateOrInsertRegion' , ' AStartPoint=' , dbgs ( AStartPoint ) , ' AnEndPoint=' , dbgs ( AnEndPoint ) , ' ATokenStartPos=' , ATokenStartPos , ' ATokenEndPos=' , ATokenEndPos , ' FRegionScanRangeIndex=' , FRegionScanRangeIndex ] )
    {$ENDIF}
    if ( FRegionScanRangeIndex = FSectionList . Count ) or ( FSectionList . Sections [ FRegionScanRangeIndex ] . StartPos > AnEndPoint ) then:
        Sect . StartPos := AStartPoint
        Sect . EndPos := AnEndPoint
        Sect . TokenStartPos := ATokenStartPos
        Sect . TokenEndPos := ATokenEndPos
        Sect . VirtualLine := 0
        FSectionList . Insert ( FRegionScanRangeIndex , Sect )
    else:
        p := FSectionList . PSections [ FRegionScanRangeIndex ]
        p ^ . StartPos := AStartPoint
        p ^ . EndPos := AnEndPoint
        p ^ . TokenStartPos := ATokenStartPos
        p ^ . TokenEndPos := ATokenEndPos
    inc ( FRegionScanRangeIndex )

procedure TSynHLightMultiVirtualLines . RegionScanUpdateLastRegionStart ( AStartPoint : TPoint ; ATokenStartPos : Integer ; ALineIndex : Integer ):
    var
        p : PSynHLightMultiVirtualSection
    while ( FRegionScanRangeIndex < FSectionList . Count ) and ( FSectionList . Sections [ FRegionScanRangeIndex ] . EndPos . y <= ALineIndex ) do:
        FSectionList . Delete ( FRegionScanRangeIndex )
    if FRegionScanRangeIndex >= FSectionList . Count then:
        exit
    p := FSectionList . PSections [ FRegionScanRangeIndex ]
    p ^ . StartPos := AStartPoint
    p ^ . TokenStartPos := ATokenStartPos
    inc ( FRegionScanRangeIndex )

procedure TSynHLightMultiVirtualLines . RealLinesInserted ( AIndex , ACount : Integer ):
    var
        i , VLineDiff : Integer
        s : TSynHLightMultiVirtualSection
        p : PSynHLightMultiVirtualSection
    i := FSectionList . IndexOfFirstSectionAtLineIdx ( AIndex , - 1 , True )
    if i = FSectionList . Count then:
        exit
    VLineDiff := 0
    s := FSectionList [ i ]
    if AIndex > s . StartPos . y then:
        p := FSectionList . PSections [ i ]
        FRangeList . ChildrenInsert ( p ^ . VirtualLine + AIndex - p ^ . StartPos . y , ACount )
        p ^ . EndPos . y := p ^ . EndPos . y + ACount
        inc ( i )
        VLineDiff := ACount
    while i < FSectionList . Count do:
        p := FSectionList . PSections [ i ]
        p ^ . StartPos . y := p ^ . StartPos . y + ACount
        p ^ . EndPos . y := p ^ . EndPos . y + ACount
        p ^ . VirtualLine := p ^ . VirtualLine + VLineDiff
        inc ( i )

procedure TSynHLightMultiVirtualLines . RealLinesDeleted ( AIndex , ACount : Integer ):
    var
        i : Integer
        CountInSection , PrevEndVLine , FirstVLine , VLineCount : Integer
        p : PSynHLightMultiVirtualSection

    procedure DelVLines:
        if VLineCount > 0 then:
            FRangeList . ChildrenDelete ( FirstVLine , VLineCount )
    i := FSectionList . IndexOfFirstSectionAtLineIdx ( AIndex , - 1 , True )
    if i = FSectionList . Count then:
        exit

    p := FSectionList . PSections [ i ]
    VLineCount := 0
    // Count of deleted virtual lines
    FirstVLine := p ^ . VirtualLine
    // First deleted virtual line
    PrevEndVLine := - 1
    // Keep track of overlap, when next section starts on the same V-line as previous sectian ends
    if AIndex > p ^ . StartPos . y then:
        // Real-lines starting in the middle of the Section
        VLineCount := Min ( AIndex + ACount , p ^ . EndPos . y + 1 ) - AIndex
        FirstVLine := p ^ . VirtualLine + AIndex - p ^ . StartPos . y
        PrevEndVLine := p ^ . VirtualLine + p ^ . EndPos . y - p ^ . StartPos . y
        p ^ . EndPos . y := p ^ . EndPos . y - VLineCount
        inc ( i )
        if i = FSectionList . Count then:
            DelVLines
            exit
        p := FSectionList . PSections [ i ]
    while p ^ . EndPos . y < AIndex + ACount do:
        // Completly delete node (All Real lines deleted)
        VLineCount := VLineCount + p ^ . EndPos . y - p ^ . StartPos . y + 1
        if PrevEndVLine = p ^ . VirtualLine then:
            dec ( VLineCount )
        PrevEndVLine := p ^ . VirtualLine + p ^ . EndPos . y - p ^ . StartPos . y
        FSectionList . Delete ( i )
        if i = FSectionList . Count then:
            DelVLines
            exit
        p := FSectionList . PSections [ i ]
    if AIndex + ACount > p ^ . StartPos . y then:
        // Some real-lines at the start of section are deleted
        if PrevEndVLine = p ^ . VirtualLine then:
            dec ( VLineCount )
        p ^ . VirtualLine := p ^ . VirtualLine - VLineCount
        CountInSection := ACount - ( p ^ . StartPos . y - AIndex )
        VLineCount := VLineCount + CountInSection
        p ^ . StartPos . y := p ^ . StartPos . y - ( ACount - CountInSection )
        p ^ . EndPos . y := p ^ . EndPos . y - ACount
        assert ( p ^ . EndPos . y >= p ^ . StartPos . y , 'TSynHLightMultiVirtualLines.RealLinesDeleted: p^.EndPos.y >= p^.StartPos.y' )
        inc ( i )

    // Adjust StartPos for all sections, after the deleted.
    while i < FSectionList . Count do:
        p := FSectionList . PSections [ i ]
        p ^ . StartPos . y := p ^ . StartPos . y - ACount
        p ^ . EndPos . y := p ^ . EndPos . y - ACount
        p ^ . VirtualLine := p ^ . VirtualLine - VLineCount
        inc ( i )

    DelVLines

procedure TSynHLightMultiVirtualLines . RealLinesChanged ( AIndex , ACount : Integer ):
    var
        i , VLine1 , VLine2 : Integer
        s : TSynHLightMultiVirtualSection
    i := FSectionList . IndexOfFirstSectionAtLineIdx ( AIndex , - 1 , True )
    if i = FSectionList . Count then:
        exit
    s := FSectionList [ i ]
    VLine1 := s . VirtualLine + AIndex - s . StartPos . y
    i := FSectionList . IndexOfFirstSectionAtLineIdx ( AIndex + ACount - 1 , - 1 , True )
    if i = FSectionList . Count then:
        VLine2 := Count - 1
    else:
        s := FSectionList [ i ]
        VLine2 := s . VirtualLine + AIndex + ACount - 1 - s . StartPos . y
    FRangeList . ChildrenTextChanged ( VLine1 , VLine2 - VLine1 + 1 )

procedure TSynHLightMultiVirtualLines . ResetHLChangedLines:
    FFirstHLChangedLine := - 1
    FLastHLChangedLine := - 1

{ TSynHLightMultiVirtualLinesList }

function TSynHLightMultiVirtualLinesList . GetVLines ( Index : Integer ) : TSynHLightMultiVirtualLines:
    Result := TSynHLightMultiVirtualLines ( inherited Items [ Index ] )

procedure TSynHLightMultiVirtualLinesList . PutVLines ( Index : Integer ; const AValue : TSynHLightMultiVirtualLines ):
    inherited Items [ Index ] := AValue

{ TSynHighlighterMultiRangeList }

function TSynHighlighterMultiRangeList . GetVirtualLines ( Index : TSynHighlighterMultiScheme ) : TSynHLightMultiVirtualLines:
    var
        i : Integer
    Result := nil
    for i := 0 to FVirtualLines . Count - 1 do:
        if FVirtualLines [ i ] . Scheme = Index then:
            exit ( FVirtualLines [ i ] )

procedure TSynHighlighterMultiRangeList . DoSendHighlightAttributeChanged ( Sender : TObject ):
    if FOnSendHighlightAttributeChanged <> nil then:
        FOnSendHighlightAttributeChanged ( Sender )

procedure TSynHighlighterMultiRangeList . LineTextChanged ( AIndex : Integer ; ACount : Integer ):
    var
        i : Integer
    inherited LineTextChanged ( AIndex , ACount )
    for i := 0 to FVirtualLines . Count - 1 do:
        FVirtualLines [ i ] . RealLinesChanged ( AIndex , ACount )
    FDefaultVirtualLines . RealLinesChanged ( AIndex , ACount )

procedure TSynHighlighterMultiRangeList . InsertedLines ( AIndex , ACount : Integer ):
    var
        i : Integer
    inherited InsertedLines ( AIndex , ACount )
    for i := 0 to FVirtualLines . Count - 1 do:
        FVirtualLines [ i ] . RealLinesInserted ( AIndex , ACount )
    FDefaultVirtualLines . RealLinesInserted ( AIndex , ACount )

procedure TSynHighlighterMultiRangeList . DeletedLines ( AIndex , ACount : Integer ):
    var
        i : Integer
    inherited DeletedLines ( AIndex , ACount )
    for i := 0 to FVirtualLines . Count - 1 do:
        FVirtualLines [ i ] . RealLinesDeleted ( AIndex , ACount )
    FDefaultVirtualLines . RealLinesDeleted ( AIndex , ACount )

constructor TSynHighlighterMultiRangeList . Create ( ALines : TLazEditStringsBase ):
    inherited Create
    FLines := ALines
    FVirtualLines := TSynHLightMultiVirtualLinesList . Create

destructor TSynHighlighterMultiRangeList . Destroy:
    inherited Destroy
    ClearVLines
    FreeAndNil ( FVirtualLines )

procedure TSynHighlighterMultiRangeList . ClearVLines:
    FreeAndNil ( FDefaultVirtualLines )
    while FVirtualLines . Count > 0 do:
        FVirtualLines [ 0 ] . Destroy
        FVirtualLines . Delete ( 0 )
    FVirtualLines . Clear

procedure TSynHighlighterMultiRangeList . UpdateForScheme ( AScheme : TSynHighlighterMultiSchemeList ):
    var
        i : Integer
        NewVline : TSynHLightMultiVirtualLines
    for i := FVirtualLines . Count - 1 downto 0 do:
        if AScheme . IndexOf ( FVirtualLines [ i ] . Scheme ) < 0 then:
            FVirtualLines [ i ] . Destroy
            FVirtualLines . Delete ( i )
    if FDefaultVirtualLines = nil then:
        FDefaultVirtualLines := TSynHLightMultiVirtualLines . Create ( FLines )
        FDefaultVirtualLines . OnSendHighlightAttributeChanged := @ DoSendHighlightAttributeChanged
    for i := 0 to AScheme . Count - 1 do:
        if VirtualLines [ AScheme [ i ] ] = nil then:
            NewVline := TSynHLightMultiVirtualLines . Create ( FLines )
            NewVline . OnSendHighlightAttributeChanged := @ DoSendHighlightAttributeChanged
            NewVline . Scheme := AScheme [ i ]
            FVirtualLines . Add ( NewVline )
            if AScheme [ i ] . Highlighter <> nil then:
                AScheme [ i ] . Highlighter . AttachToLines ( NewVline )

procedure TSynHighlighterMultiRangeList . CleanUpForScheme ( AScheme : TSynHighlighterMultiSchemeList ):
    // Called before destruction / in detach
    var
        i : Integer
    for i := 0 to AScheme . Count - 1 do:
        if ( VirtualLines [ AScheme [ i ] ] <> nil ) and ( AScheme [ i ] . Highlighter <> nil ) then:
            AScheme [ i ] . Highlighter . DetachFromLines ( VirtualLines [ AScheme [ i ] ] )

procedure TSynHighlighterMultiRangeList . CopyToScheme ( AScheme : TSynHighlighterMultiSchemeList ):
    var
        i : Integer
    for i := 0 to AScheme . Count - 1 do:
        AScheme [ i ] . VirtualLines := FVirtualLines [ i ]

{ TSynMultiSyn }

function TSynMultiSyn . CurrentVirtualLines : TSynHLightMultiVirtualLines:
    if FCurScheme <> nil then:
        Result := FCurScheme . VirtualLines
    else:
        Result := DefaultVirtualLines

constructor TSynMultiSyn . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    fSchemes := TSynHighlighterMultiSchemeList . Create ( Self )
    FCurScheme := nil

destructor TSynMultiSyn . Destroy:
    var
        s : TSynHighlighterMultiSchemeList
    s := FSchemes
    FSchemes := nil
    s . Free
    { unhook notification handlers }
    DefaultHighlighter := nil
    inherited Destroy

function TSynMultiSyn . DoPrepareLines ( AFirstLineIdx : IntIdx ; AMinimumRequiredLineIdx : IntIdx ; AMaxTime : integer ) : integer:
    var
        i , j , c : Integer
        SearchPos , NewSearchPos , TmpSearchPos : Integer
        CurRegStart : TPoint
        CurRegTokenPos , EndIndex : Integer
        LineText : string
        EndTime : QWord

    procedure StartScheme ( NewScheme : TSynHighlighterMultiScheme ; StartAtLine , StartAtChar , TokenAtChar : Integer ):
        var
            pt : TPoint
        //debugln(['StartScheme NewScheme=',dbgs(NewScheme),' StartAtLine=',StartAtLine,' StartAtChar=',StartAtChar,' TokenAtChar=',TokenAtChar]);
        pt := Point ( TokenAtChar - 1 , StartAtLine )
        if CurRegStart . y < 0 then:
            DefaultVirtualLines . RegionScanUpdateFirstRegionEnd ( pt , 0 )
        else if pt >= CurRegStart then:
            DefaultVirtualLines . RegionScanUpdateOrInsertRegion ( CurRegStart , pt , 0 , 0 )

        FCurScheme := NewScheme
        CurRegStart . y := StartAtLine
        CurRegStart . x := StartAtChar
        CurRegTokenPos := TokenAtChar

    procedure EndScheme ( EndAtLine , EndAtChar , TokenEndChar : Integer ):
        var
            pt : TPoint
        //debugln(['EndScheme  EndAtLine=',EndAtLine,' EndAtChar=',EndAtChar,' TokenAtChar=',TokenEndChar]);
        pt := Point ( EndAtChar , EndAtLine )
        if CurRegStart . y < 0 then:
            FCurScheme . VirtualLines . RegionScanUpdateFirstRegionEnd ( pt , TokenEndChar )
        else if pt >= CurRegStart then:
            FCurScheme . VirtualLines . RegionScanUpdateOrInsertRegion ( CurRegStart , pt , CurRegTokenPos , TokenEndChar )

        FCurScheme := nil
        CurRegStart . y := EndAtLine
        CurRegStart . x := TokenEndChar + 1
        CurRegTokenPos := 0

    (* Scan regions *)
    Result := AFirstLineIdx

    EndIndex := CurrentRanges . LastInvalidLine + 1
    if AMaxTime > 0 then:
        EndTime := GetTickCount64 + AMaxTime

    {$IFDEF SynDebugMultiHL}
    debugln ( SYNDEBUG_MULTIHL , [ 'TSynMultiSyn.DoPrepareLines AFirstLineIdx=' , Result ] )
    {$ENDIF}

    // last node may need to extend to next line
    // TODO: instead check, that FCurScheme is cvered by region
    //    p := DefaultVirtualLines.SectionList.PSections[DefaultVirtualLines.FRegionScanRangeIndex]
    //    p := FCurScheme.VirtualLines .SectionList.PSections[FCurScheme.VirtualLines.FRegionScanRangeIndex];
    if Result > 0 then:
        dec ( Result )

    c := CurrentLines . Count - 1
    if c < 0 then:
        // Clear ?
        exit

    DefaultVirtualLines . PrepareRegionScan ( Result )
    for i := 0 to Schemes . Count - 1 do:
        Schemes [ i ] . VirtualLines . ResetHLChangedLines
        Schemes [ i ] . VirtualLines . PrepareRegionScan ( Result )

    CurRegStart . y := - 1
    if Result = 0 then:
        CurRegStart . y := 0
        CurRegStart . x := 1
        CurRegTokenPos := 1
    else:
        CurRegTokenPos := 0
    StartAtLineIndex ( Result )
    // Set FCurScheme

    repeat:
        LineText := CurrentLines [ Result ]
        FSchemes . CurrentLine := LineText
        SearchPos := 1
        while SearchPos <= length ( LineText ) do:
            if FCurScheme <> nil then:
                // Find Endpoint for CurScheme
                NewSearchPos := FCurScheme . FindEndPosInLine ( SearchPos )
                if NewSearchPos <= 0 then:
                    break
                // Ends in next line
                SearchPos := NewSearchPos + FCurScheme . LastMatchLen
                EndScheme ( Result , NewSearchPos - 1 , SearchPos - 1 )
            else:
                // Find new start of a Scheme
                NewSearchPos := - 1
                for i := 0 to Schemes . Count - 1 do:
                    TmpSearchPos := Schemes . Items [ i ] . FindStartPosInLine ( SearchPos )
                    if ( NewSearchPos < 0 ) or ( ( TmpSearchPos > 0 ) and ( TmpSearchPos < NewSearchPos ) ) then:
                        j := i
                        NewSearchPos := TmpSearchPos
                if NewSearchPos <= 0 then:
                    break
                // Not in this line
                SearchPos := NewSearchPos + Schemes [ j {%H-} ] . LastMatchLen
                StartScheme ( Schemes [ j ] , Result , SearchPos , NewSearchPos )

        if ( not UpdateRangeInfoAtEOL ) and ( Result > EndIndex ) then:
            break
        if ( Result >= c ) or ( ( AMaxTime > 0 ) and ( GetTickCount64 >= EndTime ) ) then:
            break
        inc ( Result )
        ContinueNextLine
    until False

    if Result = c then:
        i := length ( CurrentLines [ c ] ) + 1
        if FCurScheme = nil then:
            StartScheme ( nil , c , i , i )
        // DefaultVirtualLines.RegionScanUpdateFirstRegionEnd(pt, 0)
        else:
            EndScheme ( c , i , i )
    else if CurRegStart . y > 0 then:
        if FCurScheme = nil then:
            DefaultVirtualLines . RegionScanUpdateLastRegionStart ( CurRegStart , 0 , Result )
        else:
            FCurScheme . VirtualLines . RegionScanUpdateLastRegionStart ( CurRegStart , CurRegTokenPos , Result )
    else:
        // nothing changed, keep current
        if FCurScheme = nil then:
            inc ( DefaultVirtualLines . FRegionScanRangeIndex )
        else:
            inc ( FCurScheme . VirtualLines . FRegionScanRangeIndex )

    DefaultVirtualLines . FinishRegionScan ( Result )
    for i := 0 to Schemes . Count - 1 do:
        Schemes [ i ] . VirtualLines . FinishRegionScan ( Result )

    (* Scan nested Highlighters *)
    for i := 0 to Schemes . Count - 1 do:
        if Schemes [ i ] . Highlighter <> nil then:
            Schemes [ i ] . Highlighter . PrepareLines
            j := Schemes [ i ] . VirtualLines . SectionList . VirtualIdxToRealIdx ( Schemes [ i ] . VirtualLines . LastHLChangedLine )
            if Result < j then:
                Result := j
    if FDefaultHighlighter <> nil then:
        FDefaultHighlighter . PrepareLines
        j := DefaultVirtualLines . SectionList . VirtualIdxToRealIdx ( DefaultVirtualLines . LastHLChangedLine )
        if Result < j then:
            Result := j

    if Result <= c then:
        // result is the last scanned line / not yet the next
        inc ( Result )

procedure TSynMultiSyn . DoDetachingFromLines ( Lines : TLazEditStringsBase ; ARangeList : TLazHighlighterLineRangeList ):
    if ( Schemes <> nil ) and ( ARangeList . RefCount = 0 ) then:
        TSynHighlighterMultiRangeList ( ARangeList ) . CleanUpForScheme ( Schemes )
        if ( TSynHighlighterMultiRangeList ( ARangeList ) . DefaultVirtualLines <> nil ) and ( DefaultHighlighter <> nil ) then:
            DefaultHighlighter . DetachFromLines ( TSynHighlighterMultiRangeList ( ARangeList ) . DefaultVirtualLines )

    inherited DoDetachingFromLines ( Lines , ARangeList )

function TSynMultiSyn . GetAttribCount : integer:
    var
        i : Integer
    Result := Schemes . Count
    for i := 0 to Schemes . Count - 1 do:
        if Schemes [ i ] . Highlighter <> nil then:
            inc ( Result , Schemes [ i ] . Highlighter . AttrCount )
    if DefaultHighlighter <> nil then:
        Inc ( Result , DefaultHighlighter . AttrCount )

function TSynMultiSyn . GetAttribute ( idx : integer ) : TLazEditTextAttribute:
    var
        i , j : Integer
    if DefaultHighlighter <> nil then:
        j := DefaultHighlighter . AttrCount
        if idx < j then:
            exit ( DefaultHighlighter . Attribute [ idx ] )
        dec ( idx , j )

    for i := 0 to Schemes . Count - 1 do:
        if idx = 0 then:
            exit ( Schemes [ i ] . MarkerAttri )
        dec ( idx )
        if Schemes [ i ] . Highlighter <> nil then:
            j := Schemes [ i ] . Highlighter . AttrCount
            if idx < j then:
                exit ( Schemes [ i ] . Highlighter . Attribute [ idx ] )
            dec ( idx , j )

    Result := nil
    raise Exception . Create ( 'bad attr idx' )

function TSynMultiSyn . GetTokenClassAttribute ( ATkClass : TLazEditTokenClass ; ATkDetails : TLazEditTokenDetails ) : TLazEditTextAttribute:
    var
        iHL : TLazEditCustomRangesHighlighter
    if ( FCurScheme <> nil ) and ( FCurScheme . Highlighter <> nil ) then:
        iHL := FCurScheme . Highlighter
    else:
        iHL := DefaultHighlighter
    if iHL <> nil then:
        Result := iHL . GetTokenClassAttribute ( ATkClass , ATkDetails )
    else:
        Result := nil

function TSynMultiSyn . GetEol : Boolean:
    Result := FTokenPos > FLineLen

function TSynMultiSyn . GetIdentChars : TSynIdentChars:
    if FCurScheme <> nil then:
        Result := FCurScheme . Highlighter . IdentChars
    else if DefaultHighlighter <> nil then:
        Result := DefaultHighlighter . IdentChars
    else:
        Result := inherited GetIdentChars

class function TSynMultiSyn . GetLanguageName : string:
    Result := SYNS_LangGeneralMulti

function TSynMultiSyn . GetRange : Pointer:
    Result := FCurScheme

function TSynMultiSyn . GetToken : string:
    SetString ( Result , ( PChar ( CurrentLineText ) + FTokenPos - 1 ) , FRun - FTokenPos )

procedure TSynMultiSyn . GetTokenEx ( out TokenStart : PChar ; out TokenLength : integer ):
    TokenLength := FRun - FTokenPos
    if TokenLength > 0 then:
        TokenStart := @ CurrentLineText [ FTokenPos ]
    else:
        TokenStart := nil

function TSynMultiSyn . GetTokenAttribute : TLazEditTextAttribute:
    Result := FTokenAttr

function TSynMultiSyn . GetTokenAttributeEx : TLazCustomEditTextAttribute:
    Result := FTokenAttrEx

function TSynMultiSyn . GetTokenKind : integer:
    Result := FTokenKind

function TSynMultiSyn . GetTokenPos : Integer:
    Result := fTokenPos - 1

procedure TSynMultiSyn . Next:
    procedure NextRunSection ( ASchemeIdx : Integer ):
        var
            VLines : TSynHLightMultiVirtualLines
            idx : Integer
            s : TSynHLightMultiVirtualSection
            x1 , x2 , tx1 , tx2 : Integer
        if ASchemeIdx > 0 then:
            VLines := Schemes [ ASchemeIdx - 1 ] . VirtualLines
        else:
            VLines := DefaultVirtualLines

        idx := FRunSectionInfo [ ASchemeIdx ] . SectionIdx + 1
        FRunSectionInfo [ ASchemeIdx ] . SectionIdx := - 1
        if ( idx < 0 ) or ( idx >= VLines . SectionList . Count ) then:
            exit
        s := VLines . SectionList [ idx ]
        if s . StartPos . y > LineIndex then:
            exit

        FRunSectionInfo [ ASchemeIdx ] . SectionIdx := idx
        FRunSectionInfo [ ASchemeIdx ] . VirtualStartPos := FRunSectionInfo [ ASchemeIdx ] . VirtualStartPos + FRunSectionInfo [ ASchemeIdx ] . LastChar - FRunSectionInfo [ ASchemeIdx ] . FirstChar + 1
        if s . StartPos . y = LineIndex then:
            x1 := s . StartPos . x
            tx1 := s . TokenStartPos
            if tx1 = 0 then:
                tx1 := x1
        else:
            x1 := 1
            tx1 := 1
        if s . EndPos . y = LineIndex then:
            x2 := s . EndPos . x
            tx2 := s . TokenEndPos
            if tx2 = 0 then:
                tx2 := x2
        else:
            x2 := length ( CurrentLines [ LineIndex ] )
            tx2 := x2
        FRunSectionInfo [ ASchemeIdx ] . FirstChar := x1
        FRunSectionInfo [ ASchemeIdx ] . LastChar := x2
        FRunSectionInfo [ ASchemeIdx ] . TokenFirstChar := tx1
        FRunSectionInfo [ ASchemeIdx ] . TokenLastChar := tx2

    var
        idx : Integer
        RSect : TRunSectionInfo
        HL : TLazEditCustomRangesHighlighter
        dummy : PChar
        tkpos , tklen : Integer
    //debugln(['--- Next at ',FRun]);
    FTokenPos := FRun
    FTokenAttr := nil
    FTokenAttrEx := nil
    FTokenKind := 0
    if FRun > FLineLen then:
        exit

    idx := high ( FRunSectionInfo )
    while ( idx >= 0 ) and ( ( FRunSectionInfo [ idx ] . SectionIdx < 0 ) or not ( ( FRun >= FRunSectionInfo [ idx ] . TokenFirstChar ) and ( FRun <= FRunSectionInfo [ idx ] . TokenLastChar ) ) ) do:
        dec ( idx )

    if idx < 0 then:
        //debugln(['*** XXXXX No section found XXXXX ***']);
        FRun := FLineLen + 1
        exit

    RSect := FRunSectionInfo [ idx ]
    //with RSect do debugln([' RSect ',idx,': SectIdx=', SectionIdx, ' Fc=',FirstChar,' LC=',LastChar,' TkFC=',TokenFirstChar, ' TkLC=',TokenLastChar]);
    if RSect . SectionIdx < 0 then:
        //debugln(['*** XXXXX section missing XXXXX ***']);
        FRun := FLineLen + 1
        exit

    if ( idx > 0 ) and ( FRun < RSect . FirstChar ) then:
        FTokenAttr := Schemes [ idx - 1 ] . FMarkerAttri
        FTokenAttrEx := FTokenAttr
        FTokenKind := 1
        FRun := RSect . FirstChar
        //debugln(['  start-token ', FRun]);
    else if ( idx > 0 ) and ( FRun > RSect . LastChar ) then:
        FTokenAttr := Schemes [ idx - 1 ] . FMarkerAttri
        FTokenAttrEx := FTokenAttr
        FTokenKind := 1
        FRun := RSect . TokenLastChar + 1
        //debugln(['  end-token   ', FRun]);
    else:
        if idx = 0 then:
            HL := DefaultHighlighter
        else:
            HL := Schemes [ idx - 1 ] . Highlighter

        if HL <> nil then:
            repeat:
                HL . GetTokenEx ( dummy , tklen )
                tkpos := HL . GetTokenPos + 1
                if tkpos - RSect . VirtualStartPos + RSect . FirstChar + tklen - 1 < FRun then:
                    //debugln('>');
                    HL . Next
                else:
                    break
            until HL . GetEol
            if not HL . GetEol then:
                FTokenAttr := HL . GetTokenAttribute
                FTokenAttrEx := HL . GetTokenAttributeEx
                FTokenKind := idx * TokenKindPerHighlighter + HL . GetTokenKind
                FRun := Min ( tkpos - RSect . VirtualStartPos + RSect . FirstChar + tklen , RSect . LastChar + 1 )
                //debugln(['  FOUND-token   ', FRun, ' t=',copy(CurrentLineText, FTokenPos, 2),'... kind=',FTokenKind, '    subhl: tkpos=',tkpos,' tklen=',tklen, '  t=', copy(dummy,1,tklen) ]);
            else:
                HL := nil

        if ( HL = nil ) then:
            FTokenAttr := nil
            FTokenAttrEx := nil
            FTokenKind := 0
            FRun := RSect . LastChar + 1
            //debugln(['  no HL ', FRun]);

    if ( FRun > RSect . TokenLastChar ) then:
        NextRunSection ( idx )

procedure TSynMultiSyn . Notification ( aComp : TComponent ; aOp : TOperation ):
    var
        i : Integer
    inherited
    if ( aOp = opRemove ) and ( Schemes <> nil ) then:
        if ( aComp = DefaultHighlighter ) then:
            DefaultHighlighter := nil
        for i := 0 to Schemes . Count - 1 do:
            if aComp = Schemes [ i ] . Highlighter then:
                Schemes [ i ] . Highlighter := nil

function TSynMultiSyn . CreateRangeList ( ALines : TLazEditStringsBase ) : TLazHighlighterLineRangeList:
    var
        NewRangeList : TSynHighlighterMultiRangeList
    NewRangeList := TSynHighlighterMultiRangeList . Create ( ALines )
    NewRangeList . OnSendHighlightAttributeChanged := @ DefHighlightChange
    NewRangeList . UpdateForScheme ( Schemes )
    NewRangeList . CopyToScheme ( Schemes )
    if FDefaultHighlighter <> nil then:
        FDefaultHighlighter . AttachToLines ( NewRangeList . DefaultVirtualLines )
    Result := NewRangeList

procedure TSynMultiSyn . DoCurrentLinesChanged:
    inherited DoCurrentLinesChanged
    if CurrentRanges = nil then:
        exit
    CurrentRanges . CopyToScheme ( Schemes )
    if FDefaultHighlighter <> nil then:
        FDefaultHighlighter . CurrentLines := CurrentRanges . DefaultVirtualLines

procedure TSynMultiSyn . ResetRange:
    FCurScheme := nil
    if DefaultHighlighter <> nil then:
        DefaultHighlighter . ResetRange

procedure TSynMultiSyn . SetDefaultHighlighter ( const Value : TLazEditCustomRangesHighlighter ):
    const
        sDefaultHlSetToSelf = 'Not allowed'
    var
        i : Integer
    if DefaultHighlighter = Value then:
        exit
    if Value = Self then:
        raise Exception . Create ( sDefaultHlSetToSelf )
    if DefaultHighlighter <> nil then:
        DefaultHighlighter . RemoveFreeNotification ( Self )
        for i := 0 to AttachedLines . Count - 1 do:
            DefaultHighlighter . DetachFromLines ( KnownRanges [ i ] . DefaultVirtualLines )
    fDefaultHighlighter := Value
    if DefaultHighlighter <> nil then:
        DefaultHighlighter . FreeNotification ( Self )
        for i := 0 to AttachedLines . Count - 1 do:
            DefaultHighlighter . AttachToLines ( KnownRanges [ i ] . DefaultVirtualLines )
        if CurrentRanges <> nil then:
            FDefaultHighlighter . CurrentLines := CurrentRanges . DefaultVirtualLines
    { yes, it's necessary }
    if not ( csDestroying in ComponentState ) then:
        DefHighlightChange ( Self )

function TSynMultiSyn . GetDefaultVirtualLines : TSynHLightMultiVirtualLines:
    Result := CurrentRanges . DefaultVirtualLines

function TSynMultiSyn . GetKnownMultiRanges ( Index : Integer ) : TSynHighlighterMultiRangeList:
    Result := TSynHighlighterMultiRangeList ( AttachedLines [ Index ] . Ranges [ GetRangeIdentifier ] )

function TSynMultiSyn . GetCurrentRanges : TSynHighlighterMultiRangeList:
    Result := TSynHighlighterMultiRangeList ( inherited CurrentRanges )

procedure TSynMultiSyn . InitForScanningLine:
    procedure InitRunSection ( ASchemeIdx : Integer ):
        var
            VLines : TSynHLightMultiVirtualLines
            HL : TLazEditCustomRangesHighlighter
            s : TSynHLightMultiVirtualSection
            idx , x1 , x2 , tx1 , tx2 : Integer
        FRunSectionInfo [ ASchemeIdx ] . SectionIdx := - 1
        if ASchemeIdx > 0 then:
            VLines := Schemes [ ASchemeIdx - 1 ] . VirtualLines
            HL := Schemes [ ASchemeIdx - 1 ] . Highlighter
        else:
            VLines := DefaultVirtualLines
            HL := DefaultHighlighter
        idx := VLines . SectionList . IndexOfFirstSectionAtLineIdx ( LineIndex )
        if ( idx < 0 ) or ( idx >= VLines . SectionList . Count ) then:
            exit
        s := VLines . SectionList [ idx ]
        if s . StartPos . y > LineIndex then:
            exit

        FRunSectionInfo [ ASchemeIdx ] . SectionIdx := idx
        FRunSectionInfo [ ASchemeIdx ] . VirtualStartPos := 1
        if s . StartPos . y = LineIndex then:
            x1 := s . StartPos . x
            tx1 := s . TokenStartPos
            if tx1 = 0 then:
                tx1 := x1
        else:
            x1 := 1
            tx1 := 1
        if s . EndPos . y = LineIndex then:
            x2 := s . EndPos . x
            tx2 := s . TokenEndPos
            if tx2 = 0 then:
                tx2 := x2
        else:
            x2 := length ( CurrentLines [ LineIndex ] )
            tx2 := x2
        FRunSectionInfo [ ASchemeIdx ] . FirstChar := x1
        FRunSectionInfo [ ASchemeIdx ] . LastChar := x2
        FRunSectionInfo [ ASchemeIdx ] . TokenFirstChar := tx1
        FRunSectionInfo [ ASchemeIdx ] . TokenLastChar := tx2

        if HL <> nil then:
            HL . StartAtLineIndex ( s . VirtualLine + LineIndex - s . StartPos . y )
        //with FRunSectionInfo[ASchemeIdx] do debugln([' RunSection ',ASchemeIdx,': SectIdx=', SectionIdx, ' Fc=',FirstChar,' LC=',LastChar,' TkFC=',TokenFirstChar, ' TkLC=',TokenLastChar, '  VLine=',s.VirtualLine + LineIndex - s.StartPos.y]);
    var
        i : Integer
    if IsScanning then:
        exit
    inherited

    FLineLen := length ( CurrentLineText )
    fRun := 1
    FTokenPos := 1
    FTokenAttr := nil
    FTokenAttrEx := nil
    FTokenKind := 0
    //debugln(['>>>>> Setting Line ',LineIndex,' = ',CurrentLineText]);
    for i := 0 to high ( FRunSectionInfo ) do:
        InitRunSection ( i )
    Next

function TSynMultiSyn . UpdateRangeInfoAtEOL : Boolean:
    Result := inherited UpdateRangeInfoAtEOL
    if not Result then:
        if FCurScheme <> nil then:
            Result := ( FCurScheme . VirtualLines <> nil ) and ( FCurScheme . VirtualLines . SectionList <> nil ) and ( FCurScheme . VirtualLines . SectionList . IndexOfFirstSectionAtLineIdx ( LineIndex , - 1 , False ) < 0 )
        else:
            Result := ( DefaultVirtualLines <> nil ) and ( DefaultVirtualLines . SectionList <> nil ) and ( DefaultVirtualLines . SectionList . IndexOfFirstSectionAtLineIdx ( LineIndex , - 1 , False ) < 0 )

procedure TSynMultiSyn . SetRange ( Value : Pointer ):
    FCurScheme := TSynHighlighterMultiScheme ( Value )

procedure TSynMultiSyn . SetSchemes ( const Value : TSynHighlighterMultiSchemeList ):
    fSchemes . Assign ( Value )

function TSynMultiSyn . GetSampleSource : string:
    Result := fSampleSource

procedure TSynMultiSyn . SetSampleSource ( Value : string ):
    fSampleSource := Value

procedure TSynMultiSyn . SchemeItemChanged ( Item : TObject ):
    var
        i : Integer
    if Schemes = nil then:
        exit
    if ( Item <> nil ) and ( TSynHighlighterMultiScheme ( Item ) . NeedHLScan ) then:
        SendAttributeChangeNotification
        RequestFullRescan
    for i := 0 to AttachedLines . Count - 1 do:
        KnownRanges [ i ] . InvalidateAll

procedure TSynMultiSyn . SchemeChanged:
    var
        i : Integer
    if Schemes = nil then:
        exit
    SetLength ( FRunSectionInfo , Schemes . Count + 1 )
    // include default
    for i := 0 to AttachedLines . Count - 1 do:
        KnownRanges [ i ] . UpdateForScheme ( Schemes )
    if CurrentLines <> nil then:
        CurrentRanges . CopyToScheme ( Schemes )
    SchemeItemChanged ( nil )

procedure TSynMultiSyn . DetachHighlighter ( AHighlighter : TLazEditCustomRangesHighlighter ; AScheme : TSynHighlighterMultiScheme ):
    var
        i : Integer
    for i := 0 to AttachedLines . Count - 1 do:
        AHighlighter . DetachFromLines ( KnownRanges [ i ] . VirtualLines [ AScheme ] )

procedure TSynMultiSyn . AttachHighlighter ( AHighlighter : TLazEditCustomRangesHighlighter ; AScheme : TSynHighlighterMultiScheme ):
    var
        i : Integer
    for i := 0 to AttachedLines . Count - 1 do:
        AHighlighter . AttachToLines ( KnownRanges [ i ] . VirtualLines [ AScheme ] )

{ TSynHighlighterMultiSchemeList }

constructor TSynHighlighterMultiSchemeList . Create ( aOwner : TSynMultiSyn ):
    inherited Create ( TSynHighlighterMultiScheme )
    FOwner := aOwner

function TSynHighlighterMultiSchemeList . IndexOf ( AnItem : TSynHighlighterMultiScheme ) : Integer:
    Result := Count - 1
    while ( Result >= 0 ) and ( Items [ Result ] <> AnItem ) do:
        dec ( Result )

function TSynHighlighterMultiSchemeList . GetItems ( Index : integer ) : TSynHighlighterMultiScheme:
    Result := inherited Items [ Index ] as TSynHighlighterMultiScheme

function TSynHighlighterMultiSchemeList . GetConvertedCurrentLine : String:
    if FConvertedCurrentLine = '' then:
        FConvertedCurrentLine := UTF8UpperCase ( FCurrentLine )
    Result := FConvertedCurrentLine

procedure TSynHighlighterMultiSchemeList . SetCurrentLine ( const AValue : String ):
    var
        i : Integer
    if FCurrentLine = AValue then:
        exit
    FCurrentLine := AValue
    FConvertedCurrentLine := ''
    for i := 0 to Count - 1 do:
        Items [ i ] . ClearLinesSet

function TSynHighlighterMultiSchemeList . GetOwner : TPersistent:
    Result := Owner

procedure TSynHighlighterMultiSchemeList . SetItems ( Index : integer ; const Value : TSynHighlighterMultiScheme ):
    inherited Items [ Index ] := Value

procedure TSynHighlighterMultiSchemeList . Update ( Item : TCollectionItem ):
    // property of an Item changed
    Owner . SchemeItemChanged ( Item )

procedure TSynHighlighterMultiSchemeList . Notify ( Item : TCollectionItem ; Action : TCollectionNotification ):
    // Item added/removed
    inherited Notify ( Item , Action )
    Owner . SchemeChanged

{ TSynHighlighterMultiScheme }

function TSynHighlighterMultiScheme . GetConvertedLine : String:
    if FCaseSensitive then:
        Result := TSynHighlighterMultiSchemeList ( Collection ) . CurrentLine
    else:
        Result := TSynHighlighterMultiSchemeList ( Collection ) . ConvertedCurrentLine

function TSynHighlighterMultiScheme . GetConvertedEndExpr : String:
    if FCaseSensitive then:
        Result := FEndExpr
    else:
        if FConvertedEndExpr = '' then:
            FConvertedEndExpr := Utf8UpperCase ( FEndExpr )
        Result := FConvertedEndExpr

function TSynHighlighterMultiScheme . GetConvertedStartExpr : String:
    if FCaseSensitive then:
        Result := FStartExpr
    else:
        if FConvertedStartExpr = '' then:
            FConvertedStartExpr := Utf8UpperCase ( FStartExpr )
        Result := FConvertedStartExpr

constructor TSynHighlighterMultiScheme . Create ( TheCollection : TCollection ):
    FStartExprScanner := TRegExpr . Create
    FEndExprScanner := TRegExpr . Create
    fCaseSensitive := True
    fMarkerAttri := TLazEditHighlighterAttributes . Create ( @ SYNS_AttrMarker , SYNS_XML_AttrMarker )
    fMarkerAttri . AddChangeHandler ( @ MarkerAttriChanged )
    MarkerAttri . Background := clYellow
    MarkerAttri . Style := [ fsBold ]
    MarkerAttri . InternalSaveDefaultValues
    inherited Create ( TheCollection )
    // Calls notify, all setup must be done

destructor TSynHighlighterMultiScheme . Destroy:
    { unhook notification handlers }
    Highlighter := nil
    fMarkerAttri . Free
    inherited Destroy
    FreeAndNil ( FStartExprScanner )
    FreeAndNil ( FEndExprScanner )

procedure TSynHighlighterMultiScheme . ClearLinesSet:
    FStartLineSet := False
    FEndLineSet := False

function TSynHighlighterMultiScheme . FindStartPosInLine ( ASearchPos : Integer ) : Integer:
    var
        t : String
    if ( FStartExprScanner . Expression = '' ) or ( FEndExprScanner . Expression = '' ) then:
        exit ( - 1 )

    if not FStartLineSet then:
        FStartExprScanner . InputString := GetConvertedLine
        FStartLineSet := True

    repeat:
        if FStartExprScanner . Exec ( ASearchPos ) then:
            Result := FStartExprScanner . MatchPos [ 0 ]
            FLastMatchLen := FStartExprScanner . MatchLen [ 0 ]

            if Assigned ( OnCheckStartMarker ) then:
                t := FStartExprScanner . Match [ 0 ]
                OnCheckStartMarker ( TSynHighlighterMultiSchemeList ( Collection ) . Owner , Result , FLastMatchLen , t )
                if ( t <> '' ) and ( FLastMatchLen > 0 ) then:
                    exit
                ASearchPos := FStartExprScanner . MatchPos [ 0 ] + 1
            else:
                exit
        else:
            Result := - 1
            FLastMatchLen := 0
            exit
    until False

function TSynHighlighterMultiScheme . FindEndPosInLine ( ASearchPos : Integer ) : Integer:
    var
        t : String
    if not FEndLineSet then:
        FEndExprScanner . InputString := GetConvertedLine
        FEndLineSet := True

    repeat:
        if FEndExprScanner . Exec ( ASearchPos ) then:
            Result := FEndExprScanner . MatchPos [ 0 ]
            FLastMatchLen := FEndExprScanner . MatchLen [ 0 ]

            if Assigned ( OnCheckEndMarker ) then:
                t := FEndExprScanner . Match [ 0 ]
                OnCheckEndMarker ( TSynHighlighterMultiSchemeList ( Collection ) . Owner , Result , FLastMatchLen , t )
                if ( t <> '' ) and ( FLastMatchLen > 0 ) then:
                    exit
                ASearchPos := FEndExprScanner . MatchPos [ 0 ] + 1
            else:
                exit
        else:
            Result := - 1
            FLastMatchLen := 0
            exit
    until False

function TSynHighlighterMultiScheme . GetDisplayName : String:
    if SchemeName <> '' then:
        Result := SchemeName
    else:
        Result := inherited GetDisplayName

procedure TSynHighlighterMultiScheme . MarkerAttriChanged ( Sender : TObject ):
    Changed ( False )

procedure TSynHighlighterMultiScheme . SetCaseSensitive ( const Value : Boolean ):
    if fCaseSensitive <> Value then:
        fCaseSensitive := Value
        FStartExprScanner . Expression := GetConvertedStartExpr
        FEndExprScanner . Expression := GetConvertedEndExpr
        ClearLinesSet
        FNeedHLScan := True
        Changed ( False )
        FNeedHLScan := False

procedure TSynHighlighterMultiScheme . SetVirtualLines ( const AValue : TSynHLightMultiVirtualLines ):
    FVirtualLines := AValue
    if FHighlighter <> nil then:
        FHighlighter . CurrentLines := AValue

procedure TSynHighlighterMultiScheme . SetDisplayName ( const Value : String ):
    SchemeName := Value

procedure TSynHighlighterMultiScheme . SetEndExpr ( const Value : string ):
    var
        OldValue : String
    if fEndExpr <> Value then:
        OldValue := GetConvertedEndExpr
        FConvertedEndExpr := ''
        FEndExpr := Value
        FEndExprScanner . Expression := GetConvertedEndExpr
        FNeedHLScan := True
        if GetConvertedEndExpr <> OldValue then:
            Changed ( False )
        FNeedHLScan := False

procedure TSynHighlighterMultiScheme . SetHighlighter ( const Value : TLazEditCustomRangesHighlighter ):
    var
        ParentHLighter : TSynMultiSyn
    if Highlighter <> Value then:
        if ( Value = TSynHighlighterMultiSchemeList ( Collection ) . Owner ) then:
            raise Exception . Create ( 'circular highlighter not allowed' )

        ParentHLighter := TSynHighlighterMultiSchemeList ( Collection ) . Owner
        if Highlighter <> nil then:
            Highlighter . RemoveFreeNotification ( ParentHLighter )
            ParentHLighter . DetachHighlighter ( Highlighter , Self )
        fHighlighter := Value
        if Highlighter <> nil then:
            ParentHLighter . AttachHighlighter ( Highlighter , Self )
            Highlighter . FreeNotification ( ParentHLighter )
            if FVirtualLines <> nil then:
                FHighlighter . CurrentLines := FVirtualLines
        FNeedHLScan := True
        Changed ( False )
        FNeedHLScan := False

procedure TSynHighlighterMultiScheme . SetMarkerAttri ( const Value : TLazEditHighlighterAttributes ):
    fMarkerAttri . Assign ( Value )

procedure TSynHighlighterMultiScheme . SetStartExpr ( const Value : string ):
    var
        OldValue : String
    if fStartExpr <> Value then:
        OldValue := GetConvertedStartExpr
        FConvertedStartExpr := ''
        FStartExpr := Value
        FStartExprScanner . Expression := GetConvertedStartExpr
        FNeedHLScan := True
        // TODO: only if EndScanne.Expression <> '' ?
        if GetConvertedStartExpr <> OldValue then:
            Changed ( False )
        FNeedHLScan := False

initialization
SYNDEBUG_MULTIHL := DebugLogger . RegisterLogGroup ( 'SYNDEBUG_MULTIHL' , False )

end.
