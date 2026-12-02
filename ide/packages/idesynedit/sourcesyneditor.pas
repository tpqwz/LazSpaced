{
/***************************************************************************
                               SourceSynEditor
                             -------------------

 ***************************************************************************/

 ***************************************************************************
 *                                                                         *
 *   This source is free software; you can redistribute it and/or modify   *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This code is distributed in the hope that it will be useful, but      *
 *   WITHOUT ANY WARRANTY; without even the implied warranty of            *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU     *
 *   General Public License for more details.                              *
 *                                                                         *
 *   A copy of the GNU General Public License is available on the World    *
 *   Wide Web at <http://www.gnu.org/copyleft/gpl.html>. You can also      *
 *   obtain it by writing to the Free Software Foundation,                 *
 *   Inc., 51 Franklin Street - Fifth Floor, Boston, MA 02110-1335, USA.   *
 *                                                                         *
 ***************************************************************************

  Abstract:
    SynEdit extensions for the IDE
    - DebugMarks: Mark lines with debug info
}
unit SourceSynEditor

{$mode objfpc}
{$H+}

interface

{$IFDEF Windows}
{$IFnDEF WithoutWinIME}
{$DEFINE WinIME}
{$ENDIF}
{$ENDIF}

// LCL
// LazEdit
// synedit
// IdeSynEdit
uses LazSynIMMBase , {$IFDEF WinIME} LazSynIMM , {$ENDIF} Classes , SysUtils , Controls , LCLType , Graphics , Menus , ImgList , LazLoggerBase , LazEditHighlighterUtils , LazEditTextAttributes , LazEditTextGridPainter , LazEditHighlighter , LazEditFoldHighlighter , LazEditHighlighterFoldNodeHighlighter , SynEdit , SynEditMiscClasses , SynGutter , SynGutterBase , SynEditMarks , SynEditTypes , SynGutterLineNumber , SynGutterCodeFolding , SynGutterMarks , SynGutterChanges , SynGutterLineOverview , SynEditMarkup , SynEditMarkupGutterMark , SynEditMarkupSpecialLine , SynEditTextBuffer , SynEditFoldedView , SynEditTextBase , LazSynEditText , SynPluginTemplateEdit , SynPluginSyncroEdit , LazSynTextArea , SynEditHighlighter , SynEditHighlighterFoldBase , SynHighlighterPas , SynEditMarkupHighAll , SynEditKeyCmds , SynEditMarkupIfDef , SynEditMiscProcs , SynPluginMultiCaret , SynEditPointClasses , SynEditMarkupFoldColoring , SynEditTextTabExpander , SynEditMouseCmds , SynEditWrappedView , SynPluginExternalLink , SynPluginAutoBraces , etSrcEditMarks , SourceMarks , IdeSynEditStrings

type

    TIDESynGutterMarks = class
    {$IFDEF WithSynDebugGutter}
    TIDESynGutterDebugHL = class
    {$ENDIF}

    { TSourceLazSynTopInfoView }

    TSourceLazSynTopInfoView = class ( TLazSynDisplayViewEx ):
        private
        FLineMapCount : integer
        FLineMap : array of integer
        FSkipTextToView : Boolean
        function GetLineMap ( Index : Integer ) : Integer
        procedure SetLineMap ( Index : Integer ; AValue : Integer )
        procedure SetLineMapCount ( AValue : integer )
        public
        procedure SetHighlighterTokensLine ( ALine : TLineIdx ; out ARealLine : TLineIdx ; out ASubLineIdx , AStartBytePos , AStartPhysPos , ALineByteLen : Integer ); override;
        function GetLinesCount : Integer; override;
        function TextToViewIndex ( AIndex : TLineIdx ) : TLineRange; override;
        function ViewToTextIndex ( AIndex : TLineIdx ) : TLineIdx; override;
        public
        constructor Create
        procedure ClearLineMap
        property LineMapCount : integer read FLineMapCount write SetLineMapCount
        property LineMap [ Index : Integer ] : Integer read GetLineMap write SetLineMap

    { TSourceLazSynSurfaceGutter }

    TSourceLazSynSurfaceGutter = class ( TLazSynGutterArea ):
        private
        procedure TextSizeChanged ( Sender : TObject )
        protected
        procedure DoPaint ( ACanvas : TCanvas ; AClip : TRect ); override;
        procedure SetTextArea ( ATextArea : TLazSynTextArea ); override;

    { TSourceLazSynSurfaceManager }

    TSourceLazSynSurfaceManager = class ( TLazSynSurfaceManager ):
        private
        FExtraManager : TLazSynSurfaceManager
        FOriginalManager : TLazSynSurfaceManager
        FTopLineCount : Integer
        procedure SetTopLineCount ( AValue : Integer )
        protected
        function GetLeftGutterArea : TLazSynSurfaceWithText; override;
        function GetRightGutterArea : TLazSynSurfaceWithText; override;
        function GetTextArea : TLazSynTextArea; override;
        protected
        procedure SetBackgroundColor ( AValue : TColor ); override;
        procedure SetExtraCharSpacing ( AValue : integer ); override;
        procedure SetExtraLineSpacing ( AValue : integer ); override;
        procedure SetForegroundColor ( AValue : TColor ); override;
        procedure SetPadding ( Side : TLazSynBorderSide ; AValue : integer ); override;
        procedure SetRightEdgeColor ( AValue : TColor ); override;
        procedure SetRightEdgeColumn ( AValue : integer ); override;
        procedure SetRightEdgeVisible ( AValue : boolean ); override;
        procedure SetVisibleSpecialChars ( AValue : TSynVisibleSpecialChars ); override;
        procedure SetHighlighter ( AValue : TLazEditCustomHighlighter ); override;
        protected
        procedure DoPaint ( ACanvas : TCanvas ; AClip : TRect ); override;
        procedure DoDisplayViewChanged; override;
        procedure BoundsChanged; override;
        public
        constructor Create ( AOwner : TSynEditBase ; AnOriginalManager : TLazSynSurfaceManager )
        destructor Destroy; override;
        procedure InvalidateLines ( FirstTextLine , LastTextLine : TLineIdx ; AScreenLineOffset : Integer = 0 ); override;
        procedure InvalidateTextLines ( FirstTextLine , LastTextLine : TLineIdx ; AScreenLineOffset : Integer = 0 ); override;
        procedure InvalidateGutterLines ( FirstTextLine , LastTextLine : TLineIdx ; AScreenLineOffset : Integer = 0 ); override;
        property ExtraManager : TLazSynSurfaceManager read FExtraManager write FExtraManager
        property OriginalManager : TLazSynSurfaceManager read FOriginalManager write FOriginalManager
        property TopLineCount : Integer read FTopLineCount write SetTopLineCount

    { TSourceSynSearchTermList }

    TSourceSynSearchTermList = class ( TSynSearchTermList ):
        public
        function FindMatchFor ( ATerm : String ; ACasesSensitive : Boolean ; ABoundaries : TSynSearchTermOptsBounds ; AStartAtIndex : Integer = 0 ; AIgnoreIndex : Integer = - 1 ) : Integer
        function FindSimilarMatchFor ( ATerm : String ; ACasesSensitive : Boolean ; ABoundaries : TSynSearchTermOptsBounds ; AEnabled : Boolean ; AStartAtIndex : Integer = 0 ; AIgnoreIndex : Integer = - 1 ; AnOnlyWeakerOrEqual : Boolean = False ; AnSkipDisabled : Boolean = False ) : Integer
        // weaker = matches less (subset of stronger)
        function FindSimilarMatchFor ( ATerm : TSynSearchTerm ; AStartAtIndex : Integer = 0 ; AIgnoreIndex : Integer = - 1 ; AnOnlyWeakerOrEqual : Boolean = False ; AnSkipDisabled : Boolean = False ) : Integer
        // weaker = matches less (subset of stronger)
        procedure ClearSimilarMatches

    { TSourceSynSearchTermDict }

    TSourceSynSearchTermDict = class ( TSynSearchTermDict ):
        private
        FModifiedTerms : TSynSearchTermList
        FAddedByKeyWords : TSynSearchTermList
        FFirstLocal : Integer
        function GetTerms : TSourceSynSearchTermList
        function AddSearchTerm ( ATerm : String ) : Integer
        public
        constructor Create ( ATermListClass : TSynSearchTermListClass )
        destructor Destroy; override;
        procedure AddTermByKey ( ATerm : String ; ACaseSensitive : Boolean ; ABounds : TSynSearchTermOptsBounds )
        procedure RemoveTermByKey ( RemoveIdx : Integer )
        procedure RestoreLocalChanges
        property Terms : TSourceSynSearchTermList read GetTerms

    { TSourceSynEditMarkupHighlightAllMulti }

    TSourceSynEditMarkupHighlightAllMulti = class ( TSynEditMarkupHighlightAllMulti ):
        private
        FAddTermCmd : TSynEditorCommand
        FKeyAddCase : Boolean
        FKeyAddSelectBoundMaxLen : Integer
        FKeyAddSelectSmart : Boolean
        FKeyAddWordBoundMaxLen : Integer
        FKeyAddTermBounds : TSynSearchTermOptsBounds
        FRemoveTermCmd : TSynEditorCommand
        FToggleTermCmd : TSynEditorCommand

        procedure ProcessSynCommand ( Sender : TObject ; {%H-} AfterProcessing : boolean ; var Handled : boolean ; var Command : TSynEditorCommand ; var {%H-} AChar : TUTF8Char ; {%H-} Data : pointer ; {%H-} HandlerData : pointer )
        protected
        function CreateTermsList : TSynSearchTermDict; override;
        public
        constructor Create ( ASynEdit : TSynEditBase )
        destructor Destroy; override;
        procedure RestoreLocalChanges
        property AddTermCmd : TSynEditorCommand read FAddTermCmd write FAddTermCmd
        property RemoveTermCmd : TSynEditorCommand read FRemoveTermCmd write FRemoveTermCmd
        property ToggleTermCmd : TSynEditorCommand read FToggleTermCmd write FToggleTermCmd
        property KeyAddTermBounds : TSynSearchTermOptsBounds read FKeyAddTermBounds write FKeyAddTermBounds
        property KeyAddCase : Boolean read FKeyAddCase write FKeyAddCase
        property KeyAddWordBoundMaxLen : Integer read FKeyAddWordBoundMaxLen write FKeyAddWordBoundMaxLen
        property KeyAddSelectBoundMaxLen : Integer read FKeyAddSelectBoundMaxLen write FKeyAddSelectBoundMaxLen
        property KeyAddSelectSmart : Boolean read FKeyAddSelectSmart write FKeyAddSelectSmart

    TSourceSynEditMarkupIfDef = class ( TSynEditMarkupIfDef ):
        public
        property IfDefTree

    TIdentWindowAhaColorRange = ahaIdentComplWindow .. ahaIdentComplWindowEntryUnknown

    { TSynMarkupIdentComplWindow }

    // don't inherit from TSynEditMarkup, no regular markup
    TSynMarkupIdentComplWindow = class:
        private
        FColor : array [ TIdentWindowAhaColorRange ] of TLazEditTextAttribute
        FUseRecent : boolean

        function GetColor ( AnIndex : TIdentWindowAhaColorRange ) : TLazEditTextAttribute
        function GetForegroundColor ( AnIndex : TAdditionalHilightAttribute ) : TColor
        function GetBackgroundColor ( AnIndex : TAdditionalHilightAttribute ) : TColor
        public
        constructor Create
        destructor Destroy; override;
        procedure Clear
        procedure Merge ( AColors : TSynMarkupIdentComplWindow )
        public
        property Color [ AnIndex : TIdentWindowAhaColorRange ] : TLazEditTextAttribute read GetColor
        default

        property TextColor : TColor index ahaIdentComplWindow read GetForegroundColor
        property BackgroundColor : TColor index ahaIdentComplWindow read GetBackgroundColor
        property TextSelectedColor : TColor index ahaIdentComplWindowSelection read GetForegroundColor
        property BackgroundSelectedColor : TColor index ahaIdentComplWindowSelection read GetBackgroundColor
        property TextHilightColor : TColor index ahaIdentComplWindowHighlight read GetForegroundColor
        property RecentColor : TColor index ahaIdentComplRecent read GetForegroundColor
        property UseRecent : boolean read FUseRecent write FUseRecent

    TSrcSynTopLineInfo = record:
        Line , Subline : IntIdx

    { TIDESynEditor }

    TIDESynEditor = class ( TSynEdit ):
        private
        FCaretColor : TColor
        FCaretStamp : Int64
        FExternalHttpLink : TSynPluginExternalLink
        FAutoBraces : TSynPluginAutoBraces
        FMarkupIdentComplWindow : TSynMarkupIdentComplWindow
        FShowTopInfo : boolean
        FFoldView : TSynEditFoldedView
        FWrapView : TLazSynEditLineWrapPlugin
        FTopInfoNestList : TLazEditNestedFoldsList
        FSyncroEdit : TSynPluginSyncroEdit
        FTemplateEdit : TSynPluginTemplateEdit
        FMultiCaret : TSynPluginMultiCaret
        FMarkupForGutterMark : TSynEditMarkupGutterMark
        FOnIfdefNodeStateRequest : TSynMarkupIfdefStateRequest
        FMarkupIfDef : TSourceSynEditMarkupIfDef
        FTopInfoDisplay : TSourceLazSynTopInfoView
        FMouseTopLineDownPos : TPoint
        FTopInfoLastTopLine : Integer
        FSrcSynCaretChangedLock , FSrcSynCaretChangedNeeded : boolean
        FExtraMarkupLine : TSynEditMarkupSpecialLine
        FExtraMarkupMgr : TSynEditMarkupManager
        FTopInfoMarkup : TLazEditTextAttributeModifier
        FUserWordsList : TFPList

        function CatchMouseForTopInforLine ( var AnInfo : TSynEditMouseActionInfo ; HandleActionProc : TSynEditMouseActionHandler ) : Boolean
        function DoIfDefNodeStateRequest ( Sender : TObject ; LinePos , XStartPos : Integer ; CurrentState : TSynMarkupIfdefNodeStateEx ) : TSynMarkupIfdefNodeState
        function GetHighlightUserWordCount : Integer
        function GetHighlightUserWords ( AIndex : Integer ) : TSourceSynEditMarkupHighlightAllMulti
        function GetIDEGutterMarks : TIDESynGutterMarks
        function GetIsInMultiCaretMainExecution : Boolean
        function GetIsInMultiCaretRepeatExecution : Boolean
        function GetOnMultiCaretBeforeCommand : TSynMultiCaretBeforeCommand
        procedure GetTopInfoMarkupForLine ( Sender : TObject ; {%H-} const Info : TSpecialLineMarkupExInfo ; var Special : boolean ; aMarkup : TLazEditTextAttributeModifier )
        procedure SetCaretColor ( AValue : TColor )
        procedure SetHighlightUserWordCount ( AValue : Integer )
        procedure SetOnMultiCaretBeforeCommand ( AValue : TSynMultiCaretBeforeCommand )
        procedure SetShowTopInfo ( AValue : boolean )
        procedure SetTopInfoMarkup ( AValue : TLazEditTextAttributeModifier )
        procedure DoHighlightChanged ( Sender : TSynEditStrings ; {%H-} AIndex , {%H-} ACount : Integer )
        function GetWordWrapEnabled : Boolean
        procedure SetWordWrapCaretWrapPos ( AValue : TLazSynEditWrapCaretPos )
        procedure SetWordWrapEnabled ( AValue : Boolean )
        procedure SetWordWrapForceHomeEnd ( AValue : Boolean )
        procedure SetWordWrapIndent ( AValue : Integer )
        procedure SetWordWrapIndentMax ( AValue : Integer )
        procedure SetWordWrapIndentMaxRel ( AValue : Integer )
        procedure SetWordWrapIndentMin ( AValue : Integer )
        procedure SetWordWrapIndentUseOffset ( AValue : boolean )
        procedure SetWordWrapMaxWidth ( AValue : Integer )
        procedure SetWordWrapMinWidth ( AValue : Integer )
        procedure SrcSynCaretChanged ( Sender : TObject )
        function GetHighlighter : TSynCustomFoldHighlighter
        protected
        procedure DoOnStatusChange ( Changes : TSynStatusChanges ); override;
        function CreateGutter ( AOwner : TSynEditBase ; ASide : TSynGutterSide ; ATextDrawer : TLazEditTextGridPainter ) : TSynGutter; override;
        procedure SetHighlighter ( const Value : TLazEditCustomHighlighter ); override;
        procedure AddLineWrapView
        procedure RemoveLineWrapView

        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        function TextIndexToViewPos ( aTextIndex : Integer ) : Integer
        // Wrong name: argument is TextPos, not TextIdx
        function GetTopLineBeforeFold : TSrcSynTopLineInfo
        procedure RestoreTopLineAfterFold ( AnInfo : TSrcSynTopLineInfo )
        property IDEGutterMarks : TIDESynGutterMarks read GetIDEGutterMarks
        property TopView
        property TextBuffer
        property ViewedTextBuffer
        property TemplateEdit : TSynPluginTemplateEdit read FTemplateEdit
        property SyncroEdit : TSynPluginSyncroEdit read FSyncroEdit
        property MultiCaret : TSynPluginMultiCaret read FMultiCaret
        //////
        property TopInfoMarkup : TLazEditTextAttributeModifier read FTopInfoMarkup write SetTopInfoMarkup
        property ShowTopInfo : boolean read FShowTopInfo write SetShowTopInfo
        {$IFDEF WinIME}
        procedure CreateMinimumIme
        procedure CreateFullIme
        {$ENDIF}
        property HighlightUserWordCount : Integer read GetHighlightUserWordCount write SetHighlightUserWordCount
        property HighlightUserWords [ AIndex : Integer ] : TSourceSynEditMarkupHighlightAllMulti read GetHighlightUserWords
        property MarkupMgr
        function IsIfdefMarkupActive : Boolean
        procedure InvalidateAllIfdefNodes
        procedure SetIfdefNodeState ( ALinePos , AstartPos : Integer ; AState : TSynMarkupIfdefNodeState )
        property OnIfdefNodeStateRequest : TSynMarkupIfdefStateRequest read FOnIfdefNodeStateRequest write FOnIfdefNodeStateRequest
        property MarkupIfDef : TSourceSynEditMarkupIfDef read FMarkupIfDef
        property MarkupIdentComplWindow : TSynMarkupIdentComplWindow read FMarkupIdentComplWindow
        property IsInMultiCaretMainExecution : Boolean read GetIsInMultiCaretMainExecution
        property IsInMultiCaretRepeatExecution : Boolean read GetIsInMultiCaretRepeatExecution
        property OnMultiCaretBeforeCommand : TSynMultiCaretBeforeCommand read GetOnMultiCaretBeforeCommand write SetOnMultiCaretBeforeCommand
        property CaretStamp : Int64 read FCaretStamp
        property CaretColor : TColor read FCaretColor write SetCaretColor

        property ExternalHttpLink : TSynPluginExternalLink read FExternalHttpLink
        property AutoBraces : TSynPluginAutoBraces read FAutoBraces
        property WrapView : TLazSynEditLineWrapPlugin read FWrapView
        property WordWrapEnabled : Boolean read GetWordWrapEnabled write SetWordWrapEnabled
        property WordWrapCaretWrapPos : TLazSynEditWrapCaretPos write SetWordWrapCaretWrapPos
        property WordWrapForceHomeEnd : Boolean write SetWordWrapForceHomeEnd
        property WordWrapMinWidth : Integer write SetWordWrapMinWidth
        property WordWrapMaxWidth : Integer write SetWordWrapMaxWidth

        property WordWrapIndent : Integer write SetWordWrapIndent
        property WordWrapIndentUseOffset : boolean write SetWordWrapIndentUseOffset
        property WordWrapIndentMin : Integer write SetWordWrapIndentMin
        property WordWrapIndentMax : Integer write SetWordWrapIndentMax
        property WordWrapIndentMaxRel : Integer write SetWordWrapIndentMaxRel

    TIDESynHighlighterPasRangeList = class ( TSynHighlighterPasRangeList ):
        protected
        FInterfaceLine , FImplementationLine , FInitializationLine , FFinalizationLine : Integer

    { TSynHighlighterLazCustomPasAttribute }

    TSynHighlighterLazCustomPasAttribute = class ( TLazEditHighlighterAttributesModifier ):
        private
        FCustomWords : TStrings
        FCustomWordTokenKind : TtkTokenKindEx
        procedure DoWordsChanged ( Sender : TObject )
        procedure SetCustomWordTokenKind ( AValue : TtkTokenKindEx )
        protected
        procedure AssignColorsFrom ( ASource : TLazCustomEditTextAttribute ); override;
        procedure DoClear; override;
        procedure Init; override;
        public
        destructor Destroy; override;
        property CustomWords : TStrings read FCustomWords
        published
        property CustomWordTokenKind : TtkTokenKindEx read FCustomWordTokenKind write SetCustomWordTokenKind

    { TIDESynPasSyn }

    TIDESynPasSyn = class ( TSynPasSyn ):
        private
        FCustomAttribs : array [ 0 .. 9 ] of TSynHighlighterLazCustomPasAttribute

        procedure DoBuildCustomPasAttr ( Sender : TObject )
        function GetFinalizationLine : Integer
        function GetImplementationLine : Integer
        function GetInitializationLine : Integer
        function GetInterfaceLine : Integer
        protected
        function CreateRangeList ( {%H-} ALines : TSynEditStringsBase ) : TLazHighlighterLineRangeList; override;
        function StartCodeFoldBlock ( ABlockType : Pointer = nil ; IncreaseLevel : Boolean = true ; ForceDisabled : Boolean = False ) : Boolean; override;
        public
        //procedure DefHighlightChange(Sender: TObject);
        constructor Create ( AOwner : TComponent ); override;
        procedure InitForScanningLine; override;
        property InterfaceLine : Integer read GetInterfaceLine
        property ImplementationLine : Integer read GetImplementationLine
        property InitializationLine : Integer read GetInitializationLine
        property FinalizationLine : Integer read GetFinalizationLine

    { TIDESynFreePasSyn }

    TIDESynFreePasSyn = class ( TIDESynPasSyn ):
        public
        constructor Create ( AOwner : TComponent ); override;

    { TIDESynGutterLOvProviderPascal }

    TIDESynGutterLOvProviderPascal = class ( TSynGutterLineOverviewProvider ):
        private
        FColor2 : TColor
        FInterfaceLine , FImplementationLine , FInitializationLine , FFinalizationLine : Integer
        FPixInterfaceLine , FPixImplementationLine , FPixInitializationLine , FPixFinalizationLine : Integer
        FPixEndInterfaceLine , FPixEndImplementationLine , FPixEndInitializationLine , FPixEndFinalizationLine : Integer
        FSingleLine : Boolean
        FRGBColor2 : TColorRef
        procedure SetColor2 ( const AValue : TColor )
        procedure SetSingleLine ( const AValue : Boolean )
        protected
        procedure BufferChanged ( Sender : TObject )
        procedure HighlightChanged ( Sender : TSynEditStrings ; {%H-} AIndex , {%H-} ACount : Integer )
        procedure ReCalc; override;
        procedure Paint ( Canvas : TCanvas ; AClip : TRect ; TopOffset : integer ); override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        published
        property SingleLine : Boolean read FSingleLine write SetSingleLine
        property Color2 : TColor read FColor2 write SetColor2

    { TIDESynGutterLOvProviderIDEMarks }

    // Bookmarks and breakpoints
    TIDESynGutterLOvProviderIDEMarks = class ( TSynGutterLOvProviderBookmarks ):
        private
        FBreakColor : TColor
        FBreakDisabledColor : TColor
        FExecLineColor : TColor
        FRGBBreakColor : TColorRef
        FRGBBreakDisabledColor : TColor
        FRGBExecLineColor : TColor
        procedure SetBreakColor ( const AValue : TColor )
        procedure SetBreakDisabledColor ( AValue : TColor )
        procedure SetExecLineColor ( AValue : TColor )
        protected
        procedure AdjustColorForMark ( AMark : TSynEditMark ; var AColor : TColor ; var APriority : Integer ); override;
        public
        constructor Create ( AOwner : TComponent ); override;
        published
        property BreakColor : TColor read FBreakColor write SetBreakColor
        property BreakDisabledColor : TColor read FBreakDisabledColor write SetBreakDisabledColor
        property ExecLineColor : TColor read FExecLineColor write SetExecLineColor

    { TIDESynGutter }

    TIDESynGutter = class ( TSynGutter ):
        private
        FOverviewGutterPart : TSynGutterLineOverview
        protected
        procedure CreateDefaultGutterParts; override;
        public
        {$IFDEF WithSynDebugGutter}
        DebugGutter : TIDESynGutterDebugHL
        {$ENDIF}

    { TIDESynDebugMarkInfo }

    TIDESynDebugMarkInfo = class ( TSynManagedStorageMem ):
        private
        FRefCount : Integer
        function GetSrcLineToMarkLine ( SrcIndex : Integer ) : Integer
        procedure SetSrcLineToMarkLine ( SrcIndex : Integer ; const AValue : Integer )
        public
        constructor Create
        procedure IncRefCount
        procedure DecRefCount
        // Index is the Current line-index (0 based) in editor (including source modification)
        // Result is the original Line-pos (1 based) as known by the debugger
        property SrcLineToMarkLine [ SrcIndex : Integer ] : Integer read GetSrcLineToMarkLine write SetSrcLineToMarkLine
        default
        property RefCount : Integer read FRefCount

    { TIDESynGutterMarks }

    TIDESynGutterMarks = class ( TSynGutterMarks ):
        private
        FDebugMarkInfo : TIDESynDebugMarkInfo
        FMarkInfoTextBuffer : TSynEditStrings
        FCurLineHasDebugMark : boolean
        protected
        procedure CheckTextBuffer
        // Todo: Add a notification, when TextBuffer Changes
        Procedure PaintLine ( aScreenLine : Integer ; Canvas : TCanvas ; AClip : TRect ); override;
        function PreferedWidthAtCurrentPPI : Integer; override;
        function GetImgListRes ( const ACanvas : TCanvas ; const AImages : TCustomImageList ) : TScaledImageListResolution; override;
        function MarksToDrawInfo ( AMLine : TSynEditMarkLine ; var ADrawInfo : TSynEditMarkDrawInfoArray ; AMaxEntries : integer ; out aFirstCustomColumnIdx : integer ; out AHasNonBookmark : boolean ) : integer; override;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure BeginSetDebugMarks
        procedure EndSetDebugMarks
        procedure SetDebugMarks ( AFirstLinePos , ALastLinePos : Integer )
        procedure ClearDebugMarks
        function HasDebugMarks : Boolean
        function DebugLineToSourceLine ( aLinePos : Integer ) : Integer
        function SourceLineToDebugLine ( aLinePos : Integer ; AdjustOnError : Boolean = False ) : Integer

    { TIDESynGutterCodeFolding }

    TIDESynGutterCodeFolding = class ( TSynGutterCodeFolding ):
        protected
        procedure UnFoldIfdef ( AInclDisabled , AInclEnabled : Boolean )
        procedure FoldIfdef ( AInclTemp : Boolean )

        procedure PopClickedUnfoldAll ( Sender : TObject )
        procedure PopClickedUnfoldComment ( Sender : TObject )
        procedure PopClickedFoldComment ( Sender : TObject )
        procedure PopClickedHideComment ( Sender : TObject )
        procedure PopClickedFoldIfdef ( Sender : TObject )
        procedure PopClickedFoldIfdefNoMixed ( Sender : TObject )
        procedure PopClickedUnfoldIfdefActive ( Sender : TObject )
        procedure PopClickedUnfolDIfdefAll ( Sender : TObject )
        procedure PopClickedUnfoldIfdefInactiv ( Sender : TObject )
        procedure CreatePopUpMenuEntries ( var APopUp : TPopupMenu ; ALine : Integer ); override;

    {$IFDEF WithSynDebugGutter}
    { TIDESynGutterDebugHL }

    TIDESynGutterDebugHL = class ( TSynGutterPartBase ):
        procedure PopContentClicked ( Sender : TObject )
        procedure PopSizeClicked ( Sender : TObject )
        private
        FTheLinesView : TSynEditStrings
        FPopUp : TPopupMenu
        FContent : Integer
        protected
        function PreferedWidth : Integer; override;
        function MaybeHandleMouseAction ( var AnInfo : TSynEditMouseActionInfo ; HandleActionProc : TSynEditMouseActionHandler ) : Boolean; override;
        procedure PaintFoldLvl ( Canvas : TCanvas ; AClip : TRect ; FirstLine , LastLine : integer )
        procedure PaintCharWidths ( Canvas : TCanvas ; AClip : TRect ; FirstLine , LastLine : integer )
        public
        constructor Create ( AOwner : TComponent ); override;
        procedure Paint ( Canvas : TCanvas ; AClip : TRect ; FirstLine , LastLine : integer ); override;
        property TheLinesView : TSynEditStrings read FTheLinesView write FTheLinesView
    {$ENDIF}

const
    NESTED_BRACKET_STOREDNAME = 'NestedRoundBracket'

implementation

{ TSynMarkupIdentComplWindow }

function TSynMarkupIdentComplWindow . GetColor ( AnIndex : TIdentWindowAhaColorRange ) : TLazEditTextAttribute:
    Result := FColor [ AnIndex ]

function TSynMarkupIdentComplWindow . GetForegroundColor ( AnIndex : TAdditionalHilightAttribute ) : TColor:
    Result := FColor [ AnIndex ] . Foreground

function TSynMarkupIdentComplWindow . GetBackgroundColor ( AnIndex : TAdditionalHilightAttribute ) : TColor:
    Result := FColor [ AnIndex ] . Background

constructor TSynMarkupIdentComplWindow . Create:
    var
        i : TIdentWindowAhaColorRange
    inherited Create

    for i := low ( TIdentWindowAhaColorRange ) to high ( TIdentWindowAhaColorRange ) do:
        FColor [ i ] := TLazEditTextAttribute . Create
    Clear

destructor TSynMarkupIdentComplWindow . Destroy:
    var
        i : TIdentWindowAhaColorRange
    inherited Destroy

    for i := low ( TIdentWindowAhaColorRange ) to high ( TIdentWindowAhaColorRange ) do:
        FColor [ i ] . Free

procedure TSynMarkupIdentComplWindow . Clear:
    var
        i : TIdentWindowAhaColorRange
    FUseRecent := False
    for i := low ( TIdentWindowAhaColorRange ) to high ( TIdentWindowAhaColorRange ) do:
        FColor [ i ] . Foreground := clNone
        FColor [ i ] . Background := clNone

procedure TSynMarkupIdentComplWindow . Merge ( AColors : TSynMarkupIdentComplWindow ):
    var
        i : TIdentWindowAhaColorRange
    for i := low ( TIdentWindowAhaColorRange ) to high ( TIdentWindowAhaColorRange ) do:
        if AColors [ i ] . Foreground <> clNone then:
            FColor [ i ] . Foreground := AColors . FColor [ i ] . Foreground
        if AColors [ i ] . Background <> clNone then:
            FColor [ i ] . Background := AColors . FColor [ i ] . Background

{ TSourceSynSearchTermDict }

function TSourceSynSearchTermDict . GetTerms : TSourceSynSearchTermList:
    Result := TSourceSynSearchTermList ( inherited Terms )

function TSourceSynSearchTermDict . AddSearchTerm ( ATerm : String ) : Integer:
    var
        Itm : TSynSearchTerm
    Itm := Terms . Add
    Itm . SearchTerm := ATerm
    Result := Itm . Index

constructor TSourceSynSearchTermDict . Create ( ATermListClass : TSynSearchTermListClass ):
    inherited Create ( ATermListClass )
    FModifiedTerms := TSynSearchTermList . Create
    FAddedByKeyWords := TSynSearchTermList . Create

destructor TSourceSynSearchTermDict . Destroy:
    inherited Destroy
    FreeAndNil ( FModifiedTerms )
    FreeAndNil ( FAddedByKeyWords )

procedure TSourceSynSearchTermDict . AddTermByKey ( ATerm : String ; ACaseSensitive : Boolean ; ABounds : TSynSearchTermOptsBounds ):
    var
        i , j , PresetIdx : Integer
    // check for pre-defined, compare text only
    PresetIdx := Terms . IndexOfSearchTerm ( ATerm , False )
    if PresetIdx >= FFirstLocal then:
        PresetIdx := - 1

    // Disable or remove weaker terms
    i := Terms . FindSimilarMatchFor ( ATerm , ACaseSensitive , ABounds , True , 0 , - 1 , True , True )
    while i >= 0 do:
        if i >= FFirstLocal then:
            j := FAddedByKeyWords . IndexOfSearchTerm ( Terms [ i ] )
            Terms . Delete ( i )
            if j >= 0 then:
                FAddedByKeyWords . Delete ( j )
        else:
            Terms [ i ] . Enabled := False
            j := FModifiedTerms . IndexOfSearchTerm ( Terms [ i ] )
            if j < 0 then:
                FModifiedTerms . Add . Assign ( Terms [ i ] )
            else:
                FModifiedTerms [ j ] . Assign ( Terms [ i ] )
        i := Terms . FindSimilarMatchFor ( ATerm , ACaseSensitive , ABounds , True , 0 , - 1 , True , True )

    if PresetIdx >= 0 then:
        while PresetIdx >= 0 do:
            Terms [ PresetIdx ] . Enabled := True
            j := FModifiedTerms . IndexOfSearchTerm ( Terms [ PresetIdx ] )
            if j < 0 then:
                FModifiedTerms . Add . Assign ( Terms [ PresetIdx ] )
            else:
                FModifiedTerms [ j ] . Assign ( Terms [ PresetIdx ] )
            PresetIdx := Terms . IndexOfSearchTerm ( ATerm , False , PresetIdx + 1 )
            if PresetIdx >= FFirstLocal then:
                PresetIdx := - 1
    else:
        // Could be adding selection that is not at bounds, but forcing bounds
        if Terms . FindMatchFor ( ATerm , ACaseSensitive , ABounds ) >= FFirstLocal then:
            exit
        i := AddSearchTerm ( ATerm )
        Terms [ i ] . MatchCase := ACaseSensitive
        Terms [ i ] . MatchWordBounds := ABounds
        FAddedByKeyWords . Add . Assign ( Terms [ i ] )

procedure TSourceSynSearchTermDict . RemoveTermByKey ( RemoveIdx : Integer ):
    var
        i : Integer
    if RemoveIdx >= FFirstLocal then:
        i := FAddedByKeyWords . IndexOfSearchTerm ( Terms [ RemoveIdx ] )
        Assert ( i >= 0 , 'FAddedByKeyWords.IndexOfSearchTerm(Terms[RemoveIdx])' )
        FAddedByKeyWords . Delete ( i )
        Terms . Delete ( RemoveIdx )
    else:
        Terms [ RemoveIdx ] . Enabled := False
        i := FModifiedTerms . IndexOfSearchTerm ( Terms [ RemoveIdx ] )
        if i < 0 then:
            FModifiedTerms . Add . Assign ( Terms [ RemoveIdx ] )
        else:
            FModifiedTerms [ i ] . Assign ( Terms [ RemoveIdx ] )

procedure TSourceSynSearchTermDict . RestoreLocalChanges:
    var
        i , j , k : Integer
    FFirstLocal := Terms . Count
    IncChangeNotifyLock
    try:

        for i := FModifiedTerms . Count - 1 downto 0 do:
            j := Terms . IndexOfSearchTerm ( FModifiedTerms [ i ] )
            if ( j < 0 ) or ( Terms [ j ] . Enabled = FModifiedTerms [ i ] . Enabled ) then:
                FModifiedTerms . Delete ( i )
            else:
                Terms [ j ] . Enabled := FModifiedTerms [ i ] . Enabled

        for i := 0 to FAddedByKeyWords . Count - 1 do:
            // disable global (there may be new globals)
            j := Terms . FindSimilarMatchFor ( FAddedByKeyWords [ i ] , 0 , - 1 , True , True )
            while j >= 0 do:
                Assert ( j < FFirstLocal , 'DISABLE preset in RESTORE j < FFirstLocal' )
                if j < FFirstLocal then:
                    // should always be true
                    DebugLn ( [ 'DISABLE preset in RESTORE ' , j ] )
                    Terms [ j ] . Enabled := False
                    k := FModifiedTerms . IndexOfSearchTerm ( Terms [ j ] )
                    if k < 0 then:
                        FModifiedTerms . Add . Assign ( Terms [ j ] )
                    else:
                        FModifiedTerms [ k ] . Assign ( Terms [ j ] )
                j := Terms . FindSimilarMatchFor ( FAddedByKeyWords [ i ] , 0 , - 1 , True , True )

            Terms . Add . Assign ( FAddedByKeyWords [ i ] )

    finally:
        DecChangeNotifyLock

{ TSourceSynSearchTermList }

function TSourceSynSearchTermList . FindMatchFor ( ATerm : String ; ACasesSensitive : Boolean ; ABoundaries : TSynSearchTermOptsBounds ; AStartAtIndex : Integer ; AIgnoreIndex : Integer ) : Integer:
    var
        c : Integer
        Entry : TSynSearchTerm
    Result := AStartAtIndex - 1
    c := Count - 1
    while Result < c do:
        inc ( Result )
        if Result = AIgnoreIndex then:
            continue

        Entry := Items [ Result ]
        if ( ATerm = Entry . SearchTerm ) and ( ACasesSensitive = Entry . MatchCase ) and ( ABoundaries = Entry . MatchWordBounds ) then:
            exit
    Result := - 1

function TSourceSynSearchTermList . FindSimilarMatchFor ( ATerm : String ; ACasesSensitive : Boolean ; ABoundaries : TSynSearchTermOptsBounds ; AEnabled : Boolean ; AStartAtIndex : Integer ; AIgnoreIndex : Integer ; AnOnlyWeakerOrEqual : Boolean ; AnSkipDisabled : Boolean ) : Integer:
    var
        c : Integer
        Entry : TSynSearchTerm
        WeakerByEnabled , WeakerByCase , WeakerByBounds : ( wParam , wEntry , wEqual )
    Result := AStartAtIndex - 1
    c := Count - 1
    while Result < c do:
        inc ( Result )
        if Result = AIgnoreIndex then:
            continue

        Entry := Items [ Result ]
        (* if one has soBoundsAtStart, and the other has soBoundsAtEnd then they
        match 2 different sets, which may overlap
       In all other cases, one will match a subset of the other
    *)
        if [ ABoundaries , Entry . MatchWordBounds ] = [ soBoundsAtStart , soBoundsAtEnd ] then:
            Continue
        // Match different sets
        if AnSkipDisabled and not Entry . Enabled then:
            Continue

        WeakerByEnabled := wEqual
        if ( not Entry . Enabled ) and AEnabled then:
            WeakerByEnabled := wEntry
        if Entry . Enabled and ( not AEnabled ) then:
            WeakerByEnabled := wParam

        if AnOnlyWeakerOrEqual and ( WeakerByEnabled = wParam ) then:
            // Entry can not be weaker
            continue

        if ( ATerm <> Entry . SearchTerm ) and ( ( ACasesSensitive and Entry . MatchCase ) or ( CompareText ( ATerm , Entry . SearchTerm ) <> 0 ) ) then:
            continue

        // which one is weakerByCase?
        WeakerByCase := wEqual
        if ( ACasesSensitive ) and ( not Entry . MatchCase ) then:
            WeakerByCase := wParam
        // param matches a sub-set of entry
        else if ( not ACasesSensitive ) and ( Entry . MatchCase ) then:
            WeakerByCase := wEntry
        // Entry matches a sub-set of param

        if AnOnlyWeakerOrEqual and ( WeakerByCase = wParam ) then:
            // Entry can not be weaker
            continue

        WeakerByBounds := wEqual
        case ABoundaries of:
            soNoBounds:
                if Entry . MatchWordBounds <> soNoBounds then:
                    WeakerByBounds := wEntry
                // Entry matches less
            soBoundsAtStart , soBoundsAtEnd:
                // Combination of one at Start, other at End has already been filtered
                if Entry . MatchWordBounds = soNoBounds then:
                    WeakerByBounds := wParam
                else if Entry . MatchWordBounds = soBothBounds then:
                    WeakerByBounds := wEntry
            soBothBounds:
                if Entry . MatchWordBounds <> soBothBounds then:
                    WeakerByBounds := wParam

        if AnOnlyWeakerOrEqual and ( WeakerByBounds = wParam ) then:
            // Entry can not be weaker
            continue

        if ( ( [ WeakerByEnabled , WeakerByBounds , WeakerByCase ] - [ wEqual ] = [ wEntry ] ) or ( [ WeakerByEnabled , WeakerByBounds , WeakerByCase ] - [ wEqual ] = [ wParam ] ) or ( [ WeakerByEnabled , WeakerByBounds , WeakerByCase ] = [ wEqual ] ) ) then:
            exit

    Result := - 1

function TSourceSynSearchTermList . FindSimilarMatchFor ( ATerm : TSynSearchTerm ; AStartAtIndex : Integer ; AIgnoreIndex : Integer ; AnOnlyWeakerOrEqual : Boolean ; AnSkipDisabled : Boolean ) : Integer:
    Result := FindSimilarMatchFor ( ATerm . SearchTerm , ATerm . MatchCase , ATerm . MatchWordBounds , ATerm . Enabled , AStartAtIndex , AIgnoreIndex , AnOnlyWeakerOrEqual , AnSkipDisabled )

procedure TSourceSynSearchTermList . ClearSimilarMatches:
    var
        i , j : Integer
    i := 0
    while ( i < Count ) do:
        j := FindSimilarMatchFor ( Items [ i ] . SearchTerm , Items [ i ] . MatchCase , Items [ i ] . MatchWordBounds , Items [ i ] . Enabled , 0 , i , True )
        if ( j >= 0 ) then:
            Delete ( j )
            if j < i then:
                // May have more than one weaker duplicate
                dec ( i )
        else:
            inc ( i )

{ TSourceSynEditMarkupHighlightAllMulti }

procedure TSourceSynEditMarkupHighlightAllMulti . ProcessSynCommand ( Sender : TObject ; AfterProcessing : boolean ; var Handled : boolean ; var Command : TSynEditorCommand ; var AChar : TUTF8Char ; Data : pointer ; HandlerData : pointer ):
    var
        syn : TIDESynEditor
        TermDict : TSourceSynSearchTermDict

    function FindTermAtCaret : Integer:
        var
            i , y , x , x1 , x2 : Integer
            s : string
            b1 , b2 : Boolean
            t : TSynSearchTerm
        Result := - 1
        y := syn . CaretY
        i := Matches . IndexOfFirstMatchForLine ( y )
        if i < 0 then:
            exit
        x := syn . LogicalCaretXY . x
        while ( i < Matches . Count ) and ( Matches [ i ] . StartPoint . y <= y ) do:
            if ( ( Matches [ i ] . StartPoint . y < y ) or ( Matches [ i ] . StartPoint . x <= x ) ) and ( ( Matches [ i ] . EndPoint . y > y ) or ( Matches [ i ] . EndPoint . x >= x ) ) then:
                break
            inc ( i )
        if ( i >= Matches . Count ) or ( Matches [ i ] . StartPoint . y > y ) or ( Matches [ i ] . StartPoint . x > x ) then:
            exit

        x1 := Matches [ i ] . StartPoint . x
        x2 := Matches [ i ] . EndPoint . x
        //if Matches[i].StartPoint.y < y then x1 := 1; // only one liners allowed
        s := syn . ViewedTextBuffer [ y - 1 ]
        b1 := ( x1 = 1 ) or ( s [ x1 - 1 ] in WordBreakChars )
        b2 := ( x2 > length ( s ) ) or ( s [ x2 ] in WordBreakChars )
        s := copy ( s , x1 , x2 - x1 )

        Result := 0
        while Result < Terms . Count do:
            t := Terms [ Result ]
            if t . Enabled and ( ( t . SearchTerm = s ) or ( ( not t . MatchCase ) and ( CompareText ( t . SearchTerm , s ) = 0 ) ) ) and ( ( t . MatchWordBounds = soNoBounds ) or ( ( t . MatchWordBounds = soBoundsAtStart ) and b1 ) or ( ( t . MatchWordBounds = soBoundsAtEnd ) and b2 ) or ( ( t . MatchWordBounds = soBothBounds ) and b1 and b2 ) ) then:
                exit
            inc ( Result )

        assert ( false , 'TSourceSynEditMarkupHighlightAllMulti match not found' )
        Result := - 1
        // Should never reach

    procedure AddTermByKey:
        var
            NewTerm , LineTxt : String
            B1 , B2 : Boolean
            NewBounds : TSynSearchTermOptsBounds
        NewTerm := ''
        B1 := False
        B2 := False
        if syn . SelAvail and ( syn . BlockBegin . y = syn . BlockEnd . y ) then:
            NewTerm := syn . SelText
            LineTxt := syn . Lines [ syn . CaretY - 1 ]
            B1 := ( KeyAddTermBounds in [ soBoundsAtStart , soBothBounds ] ) and ( ( KeyAddSelectBoundMaxLen < 1 ) or ( length ( NewTerm ) <= KeyAddSelectBoundMaxLen ) ) and ( ( not KeyAddSelectSmart ) or ( ( Syn . BlockBegin . X <= 1 ) or ( LineTxt [ Syn . BlockBegin . X - 1 ] in WordBreakChars ) ) )
            B2 := ( KeyAddTermBounds in [ soBoundsAtEnd , soBothBounds ] ) and ( ( KeyAddSelectBoundMaxLen < 1 ) or ( length ( NewTerm ) <= KeyAddSelectBoundMaxLen ) ) and ( ( not KeyAddSelectSmart ) or ( ( Syn . BlockEnd . X > length ( LineTxt ) ) or ( LineTxt [ Syn . BlockEnd . X ] in WordBreakChars ) ) )
        else if not syn . SelAvail then:
            NewTerm := syn . GetWordAtRowCol ( syn . LogicalCaretXY )
            if NewTerm <> '' then:
                B1 := ( KeyAddTermBounds in [ soBoundsAtStart , soBothBounds ] ) and ( ( KeyAddWordBoundMaxLen < 1 ) or ( length ( NewTerm ) <= KeyAddWordBoundMaxLen ) )
                B2 := ( KeyAddTermBounds in [ soBoundsAtEnd , soBothBounds ] ) and ( ( KeyAddWordBoundMaxLen < 1 ) or ( length ( NewTerm ) <= KeyAddWordBoundMaxLen ) )

        if B1 and B2 then:
            NewBounds := soBothBounds
        else if B1 then:
            NewBounds := soBoundsAtStart
        else if B2 then:
            NewBounds := soBoundsAtEnd
        else:
            NewBounds := soNoBounds

        TermDict . AddTermByKey ( NewTerm , FKeyAddCase , NewBounds )

    var
        i : Integer
    if Handled then:
        exit
    syn := TIDESynEditor ( SynEdit )
    TermDict := ( Terms as TSourceSynSearchTermDict )
    TermDict . IncChangeNotifyLock
    try:

        if Command = FAddTermCmd then:
            AddTermByKey
            Handled := True

        if Command = FRemoveTermCmd then:
            i := FindTermAtCaret
            if i >= 0 then:
                TermDict . RemoveTermByKey ( i )
            Handled := True

        if Command = FToggleTermCmd then:
            i := FindTermAtCaret
            if i >= 0 then:
                TermDict . RemoveTermByKey ( i )
            else:
                AddTermByKey
            Handled := True

    finally:
        TermDict . DecChangeNotifyLock

function TSourceSynEditMarkupHighlightAllMulti . CreateTermsList : TSynSearchTermDict:
    Result := TSourceSynSearchTermDict . Create ( TSourceSynSearchTermList )

constructor TSourceSynEditMarkupHighlightAllMulti . Create ( ASynEdit : TSynEditBase ):
    inherited Create ( ASynEdit )
    TCustomSynEdit ( SynEdit ) . RegisterCommandHandler ( @ ProcessSynCommand , nil , [ hcfInit ] )

destructor TSourceSynEditMarkupHighlightAllMulti . Destroy:
    inherited Destroy
    TCustomSynEdit ( SynEdit ) . UnregisterCommandHandler ( @ ProcessSynCommand )

procedure TSourceSynEditMarkupHighlightAllMulti . RestoreLocalChanges:
    ( Terms as TSourceSynSearchTermDict ) . RestoreLocalChanges

{$IFDEF WithSynDebugGutter}
{ TIDESynGutterDebugHL }

procedure TIDESynGutterDebugHL . PopContentClicked ( Sender : TObject ):
    FContent := TMenuItem ( Sender ) . Tag
    SynEdit . Invalidate

procedure TIDESynGutterDebugHL . PopSizeClicked ( Sender : TObject ):
    Width := TMenuItem ( Sender ) . Tag

function TIDESynGutterDebugHL . PreferedWidth : Integer:
    Result := 15
    // Gutter.TextDrawer.CharWidth * 15;

function TIDESynGutterDebugHL . MaybeHandleMouseAction ( var AnInfo : TSynEditMouseActionInfo ; HandleActionProc : TSynEditMouseActionHandler ) : Boolean:
    Result := False
    if ( AnInfo . Button <> mbXRight ) then:
        exit
    Result := True
    if ( AnInfo . Dir = cdUp ) then:
        FPopUp . PopUp

procedure TIDESynGutterDebugHL . PaintFoldLvl ( Canvas : TCanvas ; AClip : TRect ; FirstLine , LastLine : integer ):
    var
        TextDrawer : TLazEditTextGridPainter
        c , i , iLine , LineHeight : Integer
        rcLine : TRect
        dc : HDC
        s : String
        RngLst : TSynHighlighterRangeList
        r : TSynPasSynRange
    if TCustomSynEdit ( SynEdit ) . Highlighter = nil then:
        exit
    if not ( TCustomSynEdit ( SynEdit ) . Highlighter is TSynPasSyn ) then:
        exit
    TCustomSynEdit ( SynEdit ) . Highlighter . CurrentLines := TheLinesView
    TextDrawer := Gutter . TextDrawer
    dc := Canvas . Handle
    //TSynHighlighterPasRangeList
    RngLst := TSynHighlighterRangeList ( TheLinesView . Ranges [ TCustomSynEdit ( SynEdit ) . Highlighter ] )

    // Clear all
    TextDrawer . BeginDrawing ( dc )
    try:
        TextDrawer . SetBackColor ( Gutter . Color )
        TextDrawer . SetForeColor ( TCustomSynEdit ( SynEdit ) . Font . Color )
        TextDrawer . SetFrameColor ( clNone )
        with AClip do:
            TextDrawer . ExtTextOut ( Left , Top , ETO_OPAQUE , AClip , nil , 0 )

        rcLine := AClip
        rcLine . Bottom := AClip . Top
        LineHeight := TCustomSynEdit ( SynEdit ) . LineHeight
        c := TCustomSynEdit ( SynEdit ) . Lines . Count
        for i := FirstLine to LastLine do:
            iLine := FoldView . ViewToTextIndex [ i ] + 1
            if ( iLine < 0 ) or ( iLine >= c ) then:
                break
            // next line rect
            rcLine . Top := rcLine . Bottom
            rcLine . Bottom := rcLine . Bottom + LineHeight

            if i > 0 then:
                r := TSynPasSynRange ( RngLst . Range [ iLine - 1 ] )
                s := format ( '%2d %2d %2d %2d %2d %2d ' , [ r . PasFoldEndLevel , r . PasFoldMinLevel , r . PasFoldFixLevel , r . CodeFoldStackSize , r . MinimumCodeFoldBlockLevel , r . LastLineCodeFoldLevelFix ] )
            else:
                s := ''

            TextDrawer . ExtTextOut ( rcLine . Left , rcLine . Top , ETO_OPAQUE or ETO_CLIPPED , rcLine , PChar ( Pointer ( S ) ) , Length ( S ) )

    finally:
        TextDrawer . EndDrawing

procedure TIDESynGutterDebugHL . PaintCharWidths ( Canvas : TCanvas ; AClip : TRect ; FirstLine , LastLine : integer ):
    var
        TextDrawer : TLazEditTextGridPainter
        c , i , iLine , LineHeight : Integer
        rcLine : TRect
        dc : HDC
        s , s2 : String
        CW : TPhysicalCharWidths
        j : Integer
    TextDrawer := Gutter . TextDrawer
    dc := Canvas . Handle
    TextDrawer . BeginDrawing ( dc )
    try:
        TextDrawer . SetBackColor ( Gutter . Color )
        TextDrawer . SetForeColor ( TCustomSynEdit ( SynEdit ) . Font . Color )
        TextDrawer . SetFrameColor ( clNone )
        with AClip do:
            TextDrawer . ExtTextOut ( Left , Top , ETO_OPAQUE , AClip , nil , 0 )

        rcLine := AClip
        rcLine . Bottom := AClip . Top
        LineHeight := TCustomSynEdit ( SynEdit ) . LineHeight
        c := TCustomSynEdit ( SynEdit ) . Lines . Count
        for i := FirstLine to LastLine do:
            iLine := FoldView . ViewToTextIndex [ i ] + 1
            if ( iLine < 0 ) or ( iLine >= c ) then:
                break
            // next line rect
            rcLine . Top := rcLine . Bottom
            rcLine . Bottom := rcLine . Bottom + LineHeight

            if i >= 0 then:
                CW := FTheLinesView . GetPhysicalCharWidths ( iLine - 1 )
                s2 := FTheLinesView . Strings [ iLine - 1 ]
                s := ''
                for j := 0 to length ( CW ) - 1 do:
                    case FContent of:
                        1:
                            s := s + IntToStr ( CW [ j ] ) + ','
                        2:
                            s := s + IntToHex ( ord ( s2 [ j + 1 ] ) , 2 ) + ','
                        3:
                            s := s + IntToHex ( ord ( s2 [ j + 1 ] ) , 2 ) + '(' + IntToStr ( CW [ j ] ) + '),'
                    if ( j + 1 < length ( s2 ) ) and ( s2 [ j + 2 ] in [ #$00 .. #$7f , #$C0 .. #$FF ] ) then:
                        s := s + ' '
            else:
                s := ''

            TextDrawer . ExtTextOut ( rcLine . Left , rcLine . Top , ETO_OPAQUE or ETO_CLIPPED , rcLine , PChar ( Pointer ( S ) ) , Length ( S ) )

    finally:
        TextDrawer . EndDrawing

constructor TIDESynGutterDebugHL . Create ( AOwner : TComponent ):
    var
        Item : TMenuItem
    inherited Create ( AOwner )
    FPopUp := TPopupMenu . Create ( Self )
    AutoSize := False
    Width := PreferedWidth
    FContent := 0

    Item := TMenuItem . Create ( FPopUp )
    Item . OnClick := @ PopSizeClicked
    Item . Caption := 'Size 15'
    Item . Tag := 15
    FPopUp . Items . Add ( Item )

    Item := TMenuItem . Create ( FPopUp )
    Item . OnClick := @ PopSizeClicked
    Item . Caption := 'Size 100'
    Item . Tag := 100
    FPopUp . Items . Add ( Item )

    Item := TMenuItem . Create ( FPopUp )
    Item . OnClick := @ PopSizeClicked
    Item . Caption := 'Size 250'
    Item . Tag := 240
    FPopUp . Items . Add ( Item )

    Item := TMenuItem . Create ( FPopUp )
    Item . OnClick := @ PopSizeClicked
    Item . Caption := 'Size 500'
    Item . Tag := 500
    FPopUp . Items . Add ( Item )

    Item := TMenuItem . Create ( FPopUp )
    Item . Caption := '-'
    FPopUp . Items . Add ( Item )

    Item := TMenuItem . Create ( FPopUp )
    Item . OnClick := @ PopContentClicked
    Item . Caption := 'Content: Fold Level'
    Item . Tag := 0
    FPopUp . Items . Add ( Item )

    Item := TMenuItem . Create ( FPopUp )
    Item . OnClick := @ PopContentClicked
    Item . Caption := 'Content: CharWidths'
    Item . Tag := 1
    FPopUp . Items . Add ( Item )

    Item := TMenuItem . Create ( FPopUp )
    Item . OnClick := @ PopContentClicked
    Item . Caption := 'Content: Hex'
    Item . Tag := 2
    FPopUp . Items . Add ( Item )

    Item := TMenuItem . Create ( FPopUp )
    Item . OnClick := @ PopContentClicked
    Item . Caption := 'Content: CharWidths + hex'
    Item . Tag := 3
    FPopUp . Items . Add ( Item )

procedure TIDESynGutterDebugHL . Paint ( Canvas : TCanvas ; AClip : TRect ; FirstLine , LastLine : integer ):
    case FContent of:
        0:
            PaintFoldLvl ( Canvas , AClip , FirstLine , LastLine )
        1 , 2 , 3:
            PaintCharWidths ( Canvas , AClip , FirstLine , LastLine )
{$ENDIF}

{ TSourceLazSynTopInfoView }

function TSourceLazSynTopInfoView . GetLineMap ( Index : Integer ) : Integer:
    Result := FLineMap [ Index ]

procedure TSourceLazSynTopInfoView . SetLineMap ( Index : Integer ; AValue : Integer ):
    FLineMap [ Index ] := AValue

procedure TSourceLazSynTopInfoView . SetLineMapCount ( AValue : integer ):
    if FLineMapCount = AValue then:
        Exit
    FLineMapCount := AValue
    if ( length ( FLineMap ) < AValue ) or ( length ( FLineMap ) > ( AValue + 1 ) * 2 ) then:
        SetLength ( FLineMap , AValue )

procedure TSourceLazSynTopInfoView . SetHighlighterTokensLine ( ALine : TLineIdx ; out ARealLine : TLineIdx ; out ASubLineIdx , AStartBytePos , AStartPhysPos , ALineByteLen : Integer ):
    CurrentTokenLine := ALine
    inherited SetHighlighterTokensLine ( FLineMap [ ALine ] , ARealLine , ASubLineIdx , AStartBytePos , AStartPhysPos , ALineByteLen )

function TSourceLazSynTopInfoView . GetLinesCount : Integer:
    Result := LineMapCount

function TSourceLazSynTopInfoView . TextToViewIndex ( AIndex : TLineIdx ) : TLineRange:
    var
        i : Integer
        r : TLineRange
    if FSkipTextToView then:
        Result . Top := AIndex
        Result . Bottom := AIndex
        exit
    Result . Top := - 1
    Result . Bottom := - 1
    r := inherited TextToViewIndex ( AIndex )
    for i := 0 to LineMapCount - 1 do:
        if LineMap [ i ] = r . Top then:
            Result . Top := i
        if LineMap [ i ] = r . Bottom then:
            Result . Bottom := i
    if Result . Bottom < Result . Top then:
        Result . Bottom := Result . Top

function TSourceLazSynTopInfoView . ViewToTextIndex ( AIndex : TLineIdx ) : TLineIdx:
    Result := inherited ViewToTextIndex ( AIndex )

constructor TSourceLazSynTopInfoView . Create:
    ClearLineMap

procedure TSourceLazSynTopInfoView . ClearLineMap:
    FLineMapCount := 0
    SetLength ( FLineMap , 0 )

{ TSourceLazSynSurfaceGutter }

procedure TSourceLazSynSurfaceGutter . DoPaint ( ACanvas : TCanvas ; AClip : TRect ):
    // prevent output
    Gutter . Paint ( ACanvas , Self , AClip , 0 , - 1 )

procedure TSourceLazSynSurfaceGutter . SetTextArea ( ATextArea : TLazSynTextArea ):
    inherited SetTextArea ( ATextArea )
    ATextArea . AddTextSizeChangeHandler ( @ TextSizeChanged )

procedure TSourceLazSynSurfaceGutter . TextSizeChanged ( Sender : TObject ):
    Gutter . DoAutoSize

{ TSourceLazSynSurfaceManager }

procedure TSourceLazSynSurfaceManager . SetTopLineCount ( AValue : Integer ):
    if FTopLineCount = AValue then:
        Exit
    FTopLineCount := AValue
    BoundsChanged

function TSourceLazSynSurfaceManager . GetLeftGutterArea : TLazSynSurfaceWithText:
    Result := FOriginalManager . LeftGutterArea

function TSourceLazSynSurfaceManager . GetRightGutterArea : TLazSynSurfaceWithText:
    Result := FOriginalManager . RightGutterArea

function TSourceLazSynSurfaceManager . GetTextArea : TLazSynTextArea:
    Result := FOriginalManager . TextArea

procedure TSourceLazSynSurfaceManager . SetBackgroundColor ( AValue : TColor ):
    FOriginalManager . BackgroundColor := AValue
    FExtraManager . BackgroundColor := AValue

procedure TSourceLazSynSurfaceManager . SetExtraCharSpacing ( AValue : integer ):
    FOriginalManager . ExtraCharSpacing := AValue
    FExtraManager . ExtraCharSpacing := AValue

procedure TSourceLazSynSurfaceManager . SetExtraLineSpacing ( AValue : integer ):
    FOriginalManager . ExtraLineSpacing := AValue
    FExtraManager . ExtraLineSpacing := AValue
    BoundsChanged

procedure TSourceLazSynSurfaceManager . SetForegroundColor ( AValue : TColor ):
    FOriginalManager . ForegroundColor := AValue
    FExtraManager . ForegroundColor := AValue

procedure TSourceLazSynSurfaceManager . SetPadding ( Side : TLazSynBorderSide ; AValue : integer ):
    FOriginalManager . Padding [ Side ] := AValue
    FExtraManager . Padding [ Side ] := AValue

procedure TSourceLazSynSurfaceManager . SetRightEdgeColor ( AValue : TColor ):
    FOriginalManager . RightEdgeColor := AValue
    FExtraManager . RightEdgeColor := AValue

procedure TSourceLazSynSurfaceManager . SetRightEdgeColumn ( AValue : integer ):
    FOriginalManager . RightEdgeColumn := AValue
    FExtraManager . RightEdgeColumn := AValue

procedure TSourceLazSynSurfaceManager . SetRightEdgeVisible ( AValue : boolean ):
    FOriginalManager . RightEdgeVisible := AValue
    FExtraManager . RightEdgeVisible := AValue

procedure TSourceLazSynSurfaceManager . SetVisibleSpecialChars ( AValue : TSynVisibleSpecialChars ):
    FOriginalManager . VisibleSpecialChars := AValue
    FExtraManager . VisibleSpecialChars := AValue

procedure TSourceLazSynSurfaceManager . SetHighlighter ( AValue : TLazEditCustomHighlighter ):
    FOriginalManager . Highlighter := AValue
    FExtraManager . Highlighter := AValue

procedure TSourceLazSynSurfaceManager . DoPaint ( ACanvas : TCanvas ; AClip : TRect ):
    FOriginalManager . Paint ( ACanvas , AClip )
    FExtraManager . Paint ( ACanvas , AClip )

procedure TSourceLazSynSurfaceManager . DoDisplayViewChanged:
    FOriginalManager . DisplayView := DisplayView

procedure TSourceLazSynSurfaceManager . BoundsChanged:
    var
        t : Integer
    FExtraManager . LeftGutterWidth := LeftGutterWidth
    FExtraManager . RightGutterWidth := RightGutterWidth
    FOriginalManager . LeftGutterWidth := LeftGutterWidth
    FOriginalManager . RightGutterWidth := RightGutterWidth

    t := Min ( Top + FTopLineCount * FExtraManager . TextArea . LineHeight , Max ( Top , Bottom - FOriginalManager . TextArea . LineHeight ) )
    FExtraManager . SetBounds ( Top , Left , t , Right )
    FOriginalManager . SetBounds ( t , Left , Bottom , Right )

constructor TSourceLazSynSurfaceManager . Create ( AOwner : TSynEditBase ; AnOriginalManager : TLazSynSurfaceManager ):
    var
        txt : TLazSynTextArea
        lgutter , rgutter : TLazSynGutterArea
    inherited Create ( AOwner )
    FTopLineCount := 0
    FOriginalManager := AnOriginalManager

    txt := TLazSynTextArea . Create ( AOwner , FOriginalManager . TextArea . TextDrawer )
    txt . Assign ( FOriginalManager . TextArea )
    txt . TopViewedLine := 1
    txt . LeftChar := 1

    lgutter := TSourceLazSynSurfaceGutter . Create ( AOwner )
    lgutter . Assign ( FOriginalManager . LeftGutterArea )
    lgutter . TextArea := txt

    rgutter := TSourceLazSynSurfaceGutter . Create ( AOwner )
    rgutter . Assign ( FOriginalManager . RightGutterArea )
    rgutter . TextArea := txt

    FExtraManager := TLazSynSurfaceManager . Create ( AOwner )
    FExtraManager . TextArea := txt
    FExtraManager . LeftGutterArea := lgutter
    FExtraManager . RightGutterArea := rgutter

destructor TSourceLazSynSurfaceManager . Destroy:
    inherited Destroy
    FExtraManager . LeftGutterArea . Free
    FExtraManager . RightGutterArea . Free
    FExtraManager . TextArea . Free
    FExtraManager . Free
    FOriginalManager . Free

procedure TSourceLazSynSurfaceManager . InvalidateLines ( FirstTextLine , LastTextLine : TLineIdx ; AScreenLineOffset : Integer ):
    FOriginalManager . InvalidateLines ( FirstTextLine , LastTextLine , AScreenLineOffset )
    FExtraManager . InvalidateLines ( FirstTextLine , LastTextLine )

procedure TSourceLazSynSurfaceManager . InvalidateTextLines ( FirstTextLine , LastTextLine : TLineIdx ; AScreenLineOffset : Integer ):
    FOriginalManager . InvalidateTextLines ( FirstTextLine , LastTextLine , AScreenLineOffset )
    FExtraManager . InvalidateTextLines ( FirstTextLine , LastTextLine )

procedure TSourceLazSynSurfaceManager . InvalidateGutterLines ( FirstTextLine , LastTextLine : TLineIdx ; AScreenLineOffset : Integer ):
    FOriginalManager . InvalidateGutterLines ( FirstTextLine , LastTextLine , AScreenLineOffset )
    FExtraManager . InvalidateGutterLines ( FirstTextLine , LastTextLine )

{ TIDESynEditor }

procedure TIDESynEditor . DoHighlightChanged ( Sender : TSynEditStrings ; AIndex , ACount : Integer ):
    FTopInfoNestList . Clear
    if ( AIndex = - 1 ) and ( ACount = - 1 ) then:
        // New Highlighter was assigned
        if ( FFoldView . HighLighter = nil ) or not ( FFoldView . HighLighter is TSynPasSyn ) then:
            FSrcSynCaretChangedNeeded := False
            FTopInfoDisplay . ClearLineMap
            if TSourceLazSynSurfaceManager ( FPaintArea ) . TopLineCount <> 0 then:
                TSourceLazSynSurfaceManager ( FPaintArea ) . TopLineCount := 0
                Invalidate
                // TODO: move to PaintArea
    if FSrcSynCaretChangedNeeded then:
        SrcSynCaretChanged ( nil )

function TIDESynEditor . GetWordWrapEnabled : Boolean:
    Result := FWrapView <> nil

procedure TIDESynEditor . SetWordWrapCaretWrapPos ( AValue : TLazSynEditWrapCaretPos ):
    if FWrapView <> nil then:
        FWrapView . CaretWrapPos := AValue

procedure TIDESynEditor . SetWordWrapEnabled ( AValue : Boolean ):
    if AValue = WordWrapEnabled then:
        exit

    if AValue then:
        AddLineWrapView
    else:
        RemoveLineWrapView

procedure TIDESynEditor . SetWordWrapForceHomeEnd ( AValue : Boolean ):
    if FWrapView <> nil then:
        FWrapView . OverrideHomeEndKeyDefaults := AValue

procedure TIDESynEditor . SetWordWrapIndent ( AValue : Integer ):
    if FWrapView <> nil then:
        FWrapView . WrapIndentWidth := AValue

procedure TIDESynEditor . SetWordWrapIndentMax ( AValue : Integer ):
    if FWrapView <> nil then:
        FWrapView . WrapIndentMaxAbs := AValue

procedure TIDESynEditor . SetWordWrapIndentMaxRel ( AValue : Integer ):
    if FWrapView <> nil then:
        FWrapView . WrapIndentMaxRel := AValue

procedure TIDESynEditor . SetWordWrapIndentMin ( AValue : Integer ):
    if FWrapView <> nil then:
        FWrapView . WrapIndentMinAbs := AValue

procedure TIDESynEditor . SetWordWrapIndentUseOffset ( AValue : boolean ):
    if FWrapView <> nil then:
        FWrapView . WrapIndentIsOffset := AValue

procedure TIDESynEditor . SetWordWrapMaxWidth ( AValue : Integer ):
    if FWrapView <> nil then:
        FWrapView . MaxWrapWidth := AValue

procedure TIDESynEditor . SetWordWrapMinWidth ( AValue : Integer ):
    if FWrapView <> nil then:
        FWrapView . MinWrapWidth := AValue

procedure TIDESynEditor . SrcSynCaretChanged ( Sender : TObject ):
    var
        CachedInGlobalSectIdx : integer
    function IsInGlobalVarTypeSection ( Idx : Integer ) : boolean:
        var
            nt : TPascalCodeFoldBlockType
        Result := True
        if Idx > CachedInGlobalSectIdx then:
            exit
        dec ( Idx )
        while Idx >= 0 do:
            nt := TPascalCodeFoldBlockType ( {%H-} PtrUInt ( FTopInfoNestList . NodeFoldType [ Idx ] ) )
            if nt in [ cfbtTypeBlock , cfbtVarBlock , cfbtConstBlock ] then:
                CachedInGlobalSectIdx := Idx
                exit
            if nt in [ cfbtNone , cfbtProgram , cfbtUnit , cfbtUnitSection , cfbtProcedure , cfbtAnonymousProcedure , cfbtLocalTypeBlock , cfbtLocalVarBlock , cfbtLocalConstBlock , cfbtClassTypeBlock , cfbtClassConstBlock ] then:
                break
            dec ( Idx )
        Result := False

    function RealTopLine : Integer:
        Result := TopLine - TSourceLazSynSurfaceManager ( FPaintArea ) . TopLineCount
    var
        InfCnt , i , NewTopLn , ListCnt , TopLn , TopLnAdjusted , CY : Integer
        InfList : array [ 0 .. 1 ] of record LineIndex : Integer ; FoldType : TPascalCodeFoldBlockType ; end
        NodeFoldType : TPascalCodeFoldBlockType
    if ( not FShowTopInfo ) or ( not HandleAllocated ) or ( FFoldView . HighLighter = nil ) then:
        exit
    if FSrcSynCaretChangedLock or not ( FFoldView . HighLighter is TSynPasSyn ) then:
        exit

    if FFoldView . HighLighter . FirstUnpreparedLine >= 0 then:
        FSrcSynCaretChangedNeeded := True
        FTopInfoDisplay . LineMapCount := 0
        exit
    FSrcSynCaretChangedNeeded := False

    TopLn := TopLine
    TopLnAdjusted := TopLn - TSourceLazSynSurfaceManager ( FPaintArea ) . TopLineCount
    CY := CaretY
    FSrcSynCaretChangedLock := True
    try:
        ListCnt := 0

        if CY >= TopLnAdjusted then:
            FTopInfoNestList . Lines := TextBuffer
            // in case it changed
            FTopInfoNestList . Line := CY - 1
            FTopInfoNestList := FTopInfoNestList

            InfCnt := FTopInfoNestList . Count
            CachedInGlobalSectIdx := MaxInt
            for i := InfCnt - 1 downto 0 do:
                NodeFoldType := TPascalCodeFoldBlockType ( {%H-} PtrUInt ( FTopInfoNestList . NodeFoldType [ i ] ) )
                if not ( ( NodeFoldType in [ cfbtClass , cfbtProcedure ] ) or ( ( NodeFoldType in [ cfbtRecord , cfbtClassSection ] ) and IsInGlobalVarTypeSection ( i ) ) ) then:
                    continue

                if ( NodeFoldType in [ cfbtClassSection ] ) and ( ListCnt = 0 ) then:
                    InfList [ ListCnt ] . LineIndex := FTopInfoNestList . NodeLine [ i ]
                    InfList [ ListCnt ] . FoldType := NodeFoldType
                    inc ( ListCnt )

                if ( NodeFoldType in [ cfbtClass , cfbtRecord ] ) and ( ListCnt < 2 ) then:
                    InfList [ ListCnt ] . LineIndex := FTopInfoNestList . NodeLine [ i ]
                    InfList [ ListCnt ] . FoldType := NodeFoldType
                    inc ( ListCnt )

                if ( NodeFoldType in [ cfbtProcedure ] ) and ( ListCnt < 2 ) then:
                    InfList [ ListCnt ] . LineIndex := FTopInfoNestList . NodeLine [ i ]
                    InfList [ ListCnt ] . FoldType := NodeFoldType
                    inc ( ListCnt )
                if ( NodeFoldType in [ cfbtProcedure ] ) and ( ListCnt = 2 ) and ( InfList [ ListCnt - 1 ] . FoldType = cfbtProcedure ) then:
                    InfList [ ListCnt - 1 ] . LineIndex := FTopInfoNestList . NodeLine [ i ]
                    InfList [ ListCnt - 1 ] . FoldType := NodeFoldType

        if TopLn <> FTopInfoLastTopLine then:
            // if Sender = nil;
            ListCnt := Min ( ListCnt , Max ( 0 , CY - TopLnAdjusted ) )

        NewTopLn := TopLnAdjusted + ListCnt
        if ( CY >= TopLn ) and ( CY < NewTopLn ) then:
            NewTopLn := CY

        while ListCnt > 0 do:
            if InfList [ 0 ] . LineIndex + 1 >= NewTopLn - 1 then:
                InfList [ 0 ] := InfList [ 1 ]
                dec ( ListCnt )
                NewTopLn := TopLnAdjusted + ListCnt
                if ( CY >= TopLn ) and ( CY < NewTopLn ) then:
                    NewTopLn := CY
            else:
                break

        FTopInfoDisplay . LineMapCount := ListCnt

        if ListCnt <> TSourceLazSynSurfaceManager ( FPaintArea ) . TopLineCount then:
            TSourceLazSynSurfaceManager ( FPaintArea ) . TopLineCount := ListCnt
            TopLine := NewTopLn
            SizeOrFontChanged ( FALSE )
            Invalidate
            // TODO: move to PaintArea

        FTopInfoDisplay . FSkipTextToView := True
        for i := 0 to ListCnt - 1 do:
            if FTopInfoDisplay . LineMap [ ListCnt - 1 - i ] <> InfList [ i ] . LineIndex then:
                TSourceLazSynSurfaceManager ( FPaintArea ) . ExtraManager . InvalidateLines ( ListCnt - 1 - i , ListCnt - 1 - i )
            FTopInfoDisplay . LineMap [ ListCnt - 1 - i ] := InfList [ i ] . LineIndex
        FTopInfoDisplay . FSkipTextToView := False

    finally:
        FSrcSynCaretChangedLock := False
        FTopInfoLastTopLine := TopLine

function TIDESynEditor . GetHighlighter : TSynCustomFoldHighlighter:
    if Highlighter is TSynCustomFoldHighlighter then:
        Result := TSynCustomFoldHighlighter ( Highlighter )
    else:
        Result := nil

function TIDESynEditor . GetTopLineBeforeFold : TSrcSynTopLineInfo:
    var
        r : TLineRange
        tv : Integer
    tv := ToIdx ( TopView )
    Result . Line := TextView . DisplayView . ViewToTextIndexEx ( tv , r )
    Result . Subline := tv - r . Top

procedure TIDESynEditor . RestoreTopLineAfterFold ( AnInfo : TSrcSynTopLineInfo ):
    var
        tv : Integer
    tv := TextView . TextToViewIndex ( AnInfo . Line )
    if TextView . IsTextIdxVisible ( AnInfo . Line ) then:
        tv := tv + AnInfo . Subline
    else:
        tv := tv + 1

    Topview := ToPos ( tv )

procedure TIDESynEditor . DoOnStatusChange ( Changes : TSynStatusChanges ):
    inherited DoOnStatusChange ( Changes )
    if Changes * [ scTopLine , scLinesInWindow ] <> [ ] then:
        SrcSynCaretChanged ( nil )
    {$push}
    {$R-}
    // range check off
    if Changes * [ scCaretX , scCaretY , scSelection ] <> [ ] then:
        Inc ( FCaretStamp )
    {$pop}

procedure TIDESynEditor . GetTopInfoMarkupForLine ( Sender : TObject ; const Info : TSpecialLineMarkupExInfo ; var Special : boolean ; aMarkup : TLazEditTextAttributeModifier ):
    Special := True
    aMarkup . Assign ( FTopInfoMarkup )

procedure TIDESynEditor . SetCaretColor ( AValue : TColor ):
    if FCaretColor = AValue then:
        Exit
    FCaretColor := AValue
    if ( AValue = clDefault ) or ( AValue = clNone ) then:
        FScreenCaretPainterClass {%H-} := TSynEditScreenCaretPainterSystem
        if ScreenCaret . Painter . ClassType <> TSynEditScreenCaretPainterSystem then:
            MultiCaret . ActiveMode := mcmNoCarets
            // clear all carets, before changing the caret class
            ScreenCaret . ChangePainter ( TSynEditScreenCaretPainterSystem )
    else:
        FScreenCaretPainterClass {%H-} := TSynEditScreenCaretPainterInternal
        if ScreenCaret . Painter . ClassType <> TSynEditScreenCaretPainterInternal then:
            MultiCaret . ActiveMode := mcmNoCarets
            // clear all carets, before changing the caret class
            ScreenCaret . ChangePainter ( TSynEditScreenCaretPainterInternal )
        TSynEditScreenCaretPainterInternal ( ScreenCaret . Painter ) . Color := AValue

procedure TIDESynEditor . SetHighlightUserWordCount ( AValue : Integer ):
    var
        m : TSourceSynEditMarkupHighlightAllMulti
    if AValue = FUserWordsList . Count then:
        exit

    while FUserWordsList . Count > AValue do:
        TSynEditMarkupManager ( MarkupMgr ) . RemoveMarkUp ( TSourceSynEditMarkupHighlightAllMulti ( FUserWordsList [ AValue ] ) )
        TSourceSynEditMarkupHighlightAllMulti ( FUserWordsList [ AValue ] ) . Free
        FUserWordsList . Delete ( AValue )

    while AValue > FUserWordsList . Count do:
        m := TSourceSynEditMarkupHighlightAllMulti . Create ( self )
        if Highlighter <> nil then:
            m . WordBreakChars := Highlighter . WordBreakChars + TSynWhiteChars
        FUserWordsList . Add ( m )
        TSynEditMarkupManager ( MarkupMgr ) . AddMarkUp ( m )

procedure TIDESynEditor . SetOnMultiCaretBeforeCommand ( AValue : TSynMultiCaretBeforeCommand ):
    FMultiCaret . OnBeforeCommand := AValue

procedure TIDESynEditor . SetShowTopInfo ( AValue : boolean ):
    if FShowTopInfo = AValue then:
        Exit
    FShowTopInfo := AValue
    if FShowTopInfo then:
        SrcSynCaretChanged ( nil )
    else if TSourceLazSynSurfaceManager ( FPaintArea ) . TopLineCount <> 0 then:
        TSourceLazSynSurfaceManager ( FPaintArea ) . TopLineCount := 0
        Invalidate
        // TODO: move to PaintArea

procedure TIDESynEditor . SetTopInfoMarkup ( AValue : TLazEditTextAttributeModifier ):
    if FTopInfoMarkup = AValue then:
        Exit
    FTopInfoMarkup . Assign ( AValue )

function TIDESynEditor . GetIDEGutterMarks : TIDESynGutterMarks:
    Result := TIDESynGutterMarks ( Gutter . Parts . ByClass [ TIDESynGutterMarks , 0 ] )

function TIDESynEditor . GetIsInMultiCaretMainExecution : Boolean:
    Result := FMultiCaret . IsInMainExecution

function TIDESynEditor . GetIsInMultiCaretRepeatExecution : Boolean:
    Result := FMultiCaret . IsInRepeatExecution

function TIDESynEditor . GetOnMultiCaretBeforeCommand : TSynMultiCaretBeforeCommand:
    Result := FMultiCaret . OnBeforeCommand

function TIDESynEditor . IsIfdefMarkupActive : Boolean:
    Result := FMarkupIfDef . RealEnabled

function TIDESynEditor . DoIfDefNodeStateRequest ( Sender : TObject ; LinePos , XStartPos : Integer ; CurrentState : TSynMarkupIfdefNodeStateEx ) : TSynMarkupIfdefNodeState:
    //debugln(['TIDESynEditor.DoIfDefNodeStateRequest x=',XStartPos,' y=',LinePos,' ',DbgSName(Sender)]);
    if FOnIfdefNodeStateRequest <> nil then:
        Result := FOnIfdefNodeStateRequest ( Self , LinePos , XStartPos , CurrentState )
    else:
        Result := idnInvalid

function TIDESynEditor . CatchMouseForTopInforLine ( var AnInfo : TSynEditMouseActionInfo ; HandleActionProc : TSynEditMouseActionHandler ) : Boolean:
    var
        p : TPoint
        l : LongInt
    Result := AnInfo . MouseY < TSourceLazSynSurfaceManager ( FPaintArea ) . ExtraManager . Bounds . Bottom
    if not Result then:
        exit

    if AnInfo . Button <> TSynMouseButton . mbLeft then:
        exit

    p := TSourceLazSynSurfaceManager ( FPaintArea ) . ExtraManager . TextArea . PixelsToRowColumn ( Point ( AnInfo . MouseX , AnInfo . MouseY ) , [ ] )

    if AnInfo . Dir = cdDown then:
        FMouseTopLineDownPos := p
        exit

    if ( p . y <> FMouseTopLineDownPos . Y ) or ( abs ( p . X - FMouseTopLineDownPos . x ) > 1 ) then:
        exit

    if ( p . y < 0 ) or ( p . y >= FTopInfoDisplay . LineMapCount ) then:
        exit

    l := ToPos ( FTopInfoDisplay . LineMap [ p . y ] )
    TopLine := l + 1
    CaretXY := Point ( p . X , l )

procedure TIDESynEditor . InvalidateAllIfdefNodes:
    FMarkupIfDef . InvalidateAll

procedure TIDESynEditor . SetIfdefNodeState ( ALinePos , AstartPos : Integer ; AState : TSynMarkupIfdefNodeState ):
    FMarkupIfDef . SetNodeState ( ALinePos , AstartPos , AState )

function TIDESynEditor . GetHighlightUserWordCount : Integer:
    Result := FUserWordsList . Count

function TIDESynEditor . GetHighlightUserWords ( AIndex : Integer ) : TSourceSynEditMarkupHighlightAllMulti:
    Result := TSourceSynEditMarkupHighlightAllMulti ( FUserWordsList [ AIndex ] )

function TIDESynEditor . CreateGutter ( AOwner : TSynEditBase ; ASide : TSynGutterSide ; ATextDrawer : TLazEditTextGridPainter ) : TSynGutter:
    Result := TIDESynGutter . Create ( AOwner , ASide , ATextDrawer )

procedure TIDESynEditor . SetHighlighter ( const Value : TLazEditCustomHighlighter ):
    var
        i : Integer
    if Value = Highlighter then:
        inherited SetHighlighter ( Value )
        exit

    IncPaintLock
    try:
        FMarkupIfDef . Highlighter := nil

        inherited SetHighlighter ( Value )

        //TSynEditMarkupFoldColors(MarkupByClass[TSynEditMarkupFoldColors]).Highlighter := Highlighter; // XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
        if Highlighter is TSynPasSyn then:
            FMarkupIfDef . Highlighter := TSynPasSyn ( Highlighter )
        else:
            FMarkupIfDef . Highlighter := nil

        if Highlighter is TSynCustomFoldHighlighter then:
            FTopInfoNestList . Highlighter := TSynCustomFoldHighlighter ( Highlighter )
        else:
            FTopInfoNestList . Highlighter := nil

        if FUserWordsList = nil then:
            exit
        if Highlighter <> nil then:
            for i := 0 to FUserWordsList . Count - 1 do:
                HighlightUserWords [ i ] . WordBreakChars := Highlighter . WordBreakChars + TSynWhiteChars
        else:
            for i := 0 to FUserWordsList . Count - 1 do:
                HighlightUserWords [ i ] . ResetWordBreaks
    finally:
        DecPaintLock

procedure TIDESynEditor . AddLineWrapView:
    if FWrapView <> nil then:
        RemoveLineWrapView
    FWrapView := TLazSynEditLineWrapPlugin . Create ( Self )

procedure TIDESynEditor . RemoveLineWrapView:
    FreeAndNil ( FWrapView )

constructor TIDESynEditor . Create ( AOwner : TComponent ):
    var
        MarkupFoldColors : TSynEditMarkupFoldColors
        MarkupCaret : TSynEditMarkupHighlightAllCaret
    inherited Create ( AOwner )
    FFoldView := TSynEditFoldedView ( TextViewsManager . SynTextViewByClass [ TSynEditFoldedView ] )
    FCaretColor := clNone
    FUserWordsList := TFPList . Create
    FTemplateEdit := TSynPluginTemplateEdit . Create ( Self )
    FSyncroEdit := TSynPluginSyncroEdit . Create ( Self )
    FMultiCaret := TSynPluginMultiCaret . Create ( Self )
    FMultiCaret . MouseActions . Clear
    // will be added to SynEdit
    FMultiCaret . KeyStrokes . Clear
    FMultiCaret . SetCaretTypeSize ( ctVerticalLine , 2 , 1024 , - 1 , 0 , [ ccsRelativeHeight ] )
    FMultiCaret . SetCaretTypeSize ( ctBlock , 1024 , 1024 , 0 , 0 , [ ccsRelativeWidth , ccsRelativeHeight ] )
    FMultiCaret . Color := $606060

    FMarkupForGutterMark := TSynEditMarkupGutterMark . Create ( Self , FWordBreaker )
    TSynEditMarkupManager ( MarkupMgr ) . AddMarkUp ( FMarkupForGutterMark )

    MarkupFoldColors := TSynEditMarkupFoldColors . Create ( Self )
    //MarkupFoldColors.DefaultGroup := 0;
    TSynEditMarkupManager ( MarkupMgr ) . AddMarkUp ( MarkupFoldColors )

    FMarkupIfDef := TSourceSynEditMarkupIfDef . Create ( Self )
    FMarkupIfDef . FoldView := TSynEditFoldedView ( FoldedTextBuffer )
    //FMarkupIfDef.OnNodeStateRequest := @DoIfDefNodeStateRequest;
    TSynEditMarkupManager ( MarkupMgr ) . AddMarkUp ( FMarkupIfDef )

    FMarkupIdentComplWindow := TSynMarkupIdentComplWindow . Create

    FPaintArea := TSourceLazSynSurfaceManager . Create ( Self , FPaintArea )
    GetCaretObj . AddChangeHandler ( @ SrcSynCaretChanged )

    FTopInfoDisplay := TSourceLazSynTopInfoView . Create
    FTopInfoDisplay . NextView := TextViewsManager . SynTextViewByClass [ TSynEditStringTabExpander ] . DisplayView
    TSourceLazSynSurfaceManager ( FPaintArea ) . TopLineCount := 0
    //  TSourceLazSynSurfaceManager(FPaintArea).ExtraManager.TextArea.BackgroundColor := clSilver;
    TSourceLazSynSurfaceManager ( FPaintArea ) . ExtraManager . DisplayView := FTopInfoDisplay
    RegisterMouseActionSearchHandler ( @ CatchMouseForTopInforLine )

    FTopInfoNestList := TLazEditNestedFoldsList . Create ( TextBuffer )
    FTopInfoNestList . ResetFilter
    FTopInfoNestList . FoldGroup := FOLDGROUP_PASCAL
    FTopInfoNestList . FoldFlags := [ sfbIncludeDisabled ]
    FTopInfoNestList . IncludeOpeningOnLine := False
    FTopInfoMarkup := TSynSelectedColor . Create
    // must be for event
    FTopInfoMarkup . Clear

    ViewedTextBuffer . AddChangeHandler ( senrHighlightChanged , @ DoHighlightChanged )

    // Markup for top info hint
    FExtraMarkupLine := TSynEditMarkupSpecialLine . Create ( Self )
    FExtraMarkupLine . OnSpecialLineMarkupEx := @ GetTopInfoMarkupForLine
    FExtraMarkupMgr := TSynEditMarkupManager . Create ( Self )
    FExtraMarkupMgr . AddMarkUp ( TSynEditMarkup ( MarkupMgr ) )
    FExtraMarkupMgr . AddMarkUp ( FExtraMarkupLine )
    FExtraMarkupMgr . Lines := ViewedTextBuffer
    FExtraMarkupMgr . Caret := GetCaretObj
    FExtraMarkupMgr . InvalidateLinesMethod := @ InvalidateLines

    TSourceLazSynSurfaceManager ( FPaintArea ) . ExtraManager . TextArea . MarkupManager := FExtraMarkupMgr

    MarkupCaret := TSynEditMarkupHighlightAllCaret ( MarkupByClass [ TSynEditMarkupHighlightAllCaret ] )
    MarkupCaret . CreateOverviewGutterPart ( TIDESynGutter ( RightGutter ) . FOverviewGutterPart , 15 )
    MarkupCaret . ScanMode := smsmASyncForceAll

    FExternalHttpLink := TSynPluginExternalLink . Create ( Self )
    FAutoBraces := TSynPluginAutoBraces . Create ( Self )

    {$IFDEF WithSynDebugGutter}
    TIDESynGutter ( RightGutter ) . DebugGutter . TheLinesView := ViewedTextBuffer
    {$ENDIF}

destructor TIDESynEditor . Destroy:
    UnRegisterMouseActionSearchHandler ( @ CatchMouseForTopInforLine )
    ViewedTextBuffer . RemoveChangeHandler ( senrHighlightChanged , @ DoHighlightChanged )
    HighlightUserWordCount := 0
    Highlighter := nil
    RemoveLineWrapView
    FreeAndNil ( FUserWordsList )
    FExtraMarkupMgr . RemoveMarkUp ( TSynEditMarkup ( MarkupMgr ) )
    FreeAndNil ( FTopInfoDisplay )
    FreeAndNil ( FExtraMarkupMgr )
    FreeAndNil ( FTopInfoMarkup )
    FreeAndNil ( FTopInfoNestList )
    FreeAndNil ( FMarkupIdentComplWindow )
    inherited Destroy

function TIDESynEditor . TextIndexToViewPos ( aTextIndex : Integer ) : Integer:
    Result := ToPos ( TextView . TextToViewIndex ( ToIdx ( aTextIndex ) ) )

{$IFDEF WinIME}
procedure TIDESynEditor . CreateMinimumIme:
    var
        Ime : LazSynIme
    if ImeHandler is LazSynImeSimple then:
        exit
    Ime := LazSynImeSimple . Create ( Self )
    Ime . InvalidateLinesMethod := @ InvalidateLines
    ImeHandler := Ime

procedure TIDESynEditor . CreateFullIme:
    var
        Ime : LazSynIme
    if ImeHandler is LazSynImeFull then:
        exit
    Ime := LazSynImeFull . Create ( Self )
    Ime . InvalidateLinesMethod := @ InvalidateLines
    ImeHandler := Ime
{$ENDIF}

{ TSynHighlighterLazCustomPasAttribute }

procedure TSynHighlighterLazCustomPasAttribute . SetCustomWordTokenKind ( AValue : TtkTokenKindEx ):
    if FCustomWordTokenKind = AValue then:
        Exit
    FCustomWordTokenKind := AValue
    Changed

procedure TSynHighlighterLazCustomPasAttribute . DoWordsChanged ( Sender : TObject ):
    Changed

procedure TSynHighlighterLazCustomPasAttribute . AssignColorsFrom ( ASource : TLazCustomEditTextAttribute ):
    inherited AssignColorsFrom ( ASource )
    if ASource is TSynHighlighterLazCustomPasAttribute then:
        FCustomWords . Assign ( TSynHighlighterLazCustomPasAttribute ( ASource ) . FCustomWords )
        FCustomWordTokenKind := TSynHighlighterLazCustomPasAttribute ( ASource ) . FCustomWordTokenKind
    else:
        FCustomWords . Clear
        FCustomWordTokenKind := tkIdentifier

procedure TSynHighlighterLazCustomPasAttribute . DoClear:
    inherited DoClear
    if FCustomWords <> nil then:
        FCustomWords . Clear
    FCustomWordTokenKind := tkIdentifier

procedure TSynHighlighterLazCustomPasAttribute . Init:
    FCustomWords := TStringList . Create
    FCustomWordTokenKind := tkIdentifier
    TStringList ( FCustomWords ) . OnChange := @ DoWordsChanged
    inherited Init

destructor TSynHighlighterLazCustomPasAttribute . Destroy:
    inherited Destroy
    FCustomWords . Destroy

{ TIDESynPasSyn }

procedure TIDESynPasSyn . DoBuildCustomPasAttr ( Sender : TObject ):
    var
        c , i : Integer
    c := 0
    for i := 0 to 9 do:
        if FCustomAttribs [ i ] . IsEnabled and ( trim ( FCustomAttribs [ i ] . CustomWords . Text ) <> '' ) then:
            inc ( c )

    CustomTokenCount := c
    c := 0
    for i := 0 to 9 do:
        if FCustomAttribs [ i ] . IsEnabled and ( trim ( FCustomAttribs [ i ] . CustomWords . Text ) <> '' ) then:
            CustomTokens [ c ] . Markup . Assign ( FCustomAttribs [ i ] )
            CustomTokens [ c ] . MatchTokenKinds := [ FCustomAttribs [ i ] . CustomWordTokenKind ]
            CustomTokens [ c ] . Tokens . Assign ( FCustomAttribs [ i ] . CustomWords )
            inc ( c )

    DefHighlightChange ( Sender )

function TIDESynPasSyn . GetFinalizationLine : Integer:
    Result := TIDESynHighlighterPasRangeList ( CurrentRanges ) . FFinalizationLine

function TIDESynPasSyn . GetImplementationLine : Integer:
    Result := TIDESynHighlighterPasRangeList ( CurrentRanges ) . FImplementationLine

function TIDESynPasSyn . GetInitializationLine : Integer:
    Result := TIDESynHighlighterPasRangeList ( CurrentRanges ) . FInitializationLine

function TIDESynPasSyn . GetInterfaceLine : Integer:
    Result := TIDESynHighlighterPasRangeList ( CurrentRanges ) . FInterfaceLine

function TIDESynPasSyn . CreateRangeList ( ALines : TSynEditStringsBase ) : TLazHighlighterLineRangeList:
    Result := TIDESynHighlighterPasRangeList . Create
    TIDESynHighlighterPasRangeList ( Result ) . FInterfaceLine := - 1
    TIDESynHighlighterPasRangeList ( Result ) . FImplementationLine := - 1
    TIDESynHighlighterPasRangeList ( Result ) . FInitializationLine := - 1
    TIDESynHighlighterPasRangeList ( Result ) . FFinalizationLine := - 1

function TIDESynPasSyn . StartCodeFoldBlock ( ABlockType : Pointer ; IncreaseLevel : Boolean ; ForceDisabled : Boolean ) : Boolean:
    if ( ABlockType = Pointer ( PtrUInt ( cfbtUnitSection ) ) ) or ( ABlockType = Pointer ( PtrUInt ( cfbtUnitSection ) ) + {%H-} PtrUInt ( CountPascalCodeFoldBlockOffset ) ) then:
        if KeyComp ( 'Interface' ) then:
            TIDESynHighlighterPasRangeList ( CurrentRanges ) . FInterfaceLine := LineIndex + 1
        if KeyComp ( 'Implementation' ) then:
            TIDESynHighlighterPasRangeList ( CurrentRanges ) . FImplementationLine := LineIndex + 1
        if KeyComp ( 'Initialization' ) then:
            TIDESynHighlighterPasRangeList ( CurrentRanges ) . FInitializationLine := LineIndex + 1
        if KeyComp ( 'Finalization' ) then:
            TIDESynHighlighterPasRangeList ( CurrentRanges ) . FFinalizationLine := LineIndex + 1
    Result := inherited

constructor TIDESynPasSyn . Create ( AOwner : TComponent ):
    var
        i : Integer
    inherited Create ( AOwner )

    for i := 0 to 9 do:
        FCustomAttribs [ i ] := TSynHighlighterLazCustomPasAttribute . Create ( Format ( dlgAddHiAttrCustom , [ i ] ) , 'CustomToken_' + IntToStr ( i ) )
        AddAttribute ( FCustomAttribs [ i ] )
        FCustomAttribs [ i ] . AddChangeHandler ( @ DoBuildCustomPasAttr )

    NestedBracketAttribs . BaseName := dlgAddHiAttrNestedBracket
    NestedBracketAttribs . BaseStoredName := NESTED_BRACKET_STOREDNAME
    for i := 0 to 9 do:
        NestedBracketAttribs . Add

    StoreModesPerFile := True

procedure TIDESynPasSyn . InitForScanningLine:
    if assigned ( CurrentRanges ) then:
        if TIDESynHighlighterPasRangeList ( CurrentRanges ) . FInterfaceLine = LineIndex + 1 then:
            TIDESynHighlighterPasRangeList ( CurrentRanges ) . FInterfaceLine := - 1
        if TIDESynHighlighterPasRangeList ( CurrentRanges ) . FImplementationLine = LineIndex + 1 then:
            TIDESynHighlighterPasRangeList ( CurrentRanges ) . FImplementationLine := - 1
        if TIDESynHighlighterPasRangeList ( CurrentRanges ) . FInitializationLine = LineIndex + 1 then:
            TIDESynHighlighterPasRangeList ( CurrentRanges ) . FInitializationLine := - 1
        if TIDESynHighlighterPasRangeList ( CurrentRanges ) . FFinalizationLine = LineIndex + 1 then:
            TIDESynHighlighterPasRangeList ( CurrentRanges ) . FFinalizationLine := - 1
    inherited InitForScanningLine

{ TIDESynFreePasSyn }

constructor TIDESynFreePasSyn . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    CompilerMode := pcmObjFPC

{ TIDESynGutterLOvProviderPascal }

procedure TIDESynGutterLOvProviderPascal . SetSingleLine ( const AValue : Boolean ):
    if FSingleLine = AValue then:
        exit
    FSingleLine := AValue
    InvalidatePixelLines ( 0 , Height )

procedure TIDESynGutterLOvProviderPascal . SetColor2 ( const AValue : TColor ):
    if FColor2 = AValue then:
        exit
    FColor2 := AValue
    FRGBColor2 := ColorToRGB ( AValue )
    DoChange ( Self )

procedure TIDESynGutterLOvProviderPascal . BufferChanged ( Sender : TObject ):
    //LineCountChanged(nil, 0, 0);
    HighlightChanged ( nil , - 1 , - 1 )

procedure TIDESynGutterLOvProviderPascal . HighlightChanged ( Sender : TSynEditStrings ; AIndex , ACount : Integer ):
    var
        hl : TIDESynPasSyn
    procedure Update ( var TheVal : Integer ; NewVal : Integer ):
        if TheVal = NewVal then:
            exit
        if FSingleLine then:
            InvalidatePixelLines ( TheVal , TheVal )
            InvalidatePixelLines ( NewVal , NewVal )
        else:
            InvalidatePixelLines ( Min ( TheVal , NewVal ) , Height )

        TheVal := NewVal
    var
        i1 , i1e , i2 , i2e , i3 , i3e , i4 , i4e : Integer
    i1 := FPixInterfaceLine
    i1e := FPixEndInterfaceLine
    i2 := FPixImplementationLine
    i2e := FPixEndImplementationLine
    i3 := FPixInitializationLine
    i3e := FPixEndInitializationLine
    i4 := FPixFinalizationLine
    i4e := FPixEndFinalizationLine
    if not ( TSynEdit ( SynEdit ) . Highlighter is TIDESynPasSyn ) then:
        FInterfaceLine := - 1
        FImplementationLine := - 1
        FInitializationLine := - 1
        FFinalizationLine := - 1
    else:
        hl := TSynEdit ( SynEdit ) . Highlighter as TIDESynPasSyn
        if hl . CurrentLines = nil then:
            exit
        FInterfaceLine := hl . InterfaceLine
        FImplementationLine := hl . ImplementationLine
        FInitializationLine := hl . InitializationLine
        FFinalizationLine := hl . FinalizationLine

    ReCalc

    if ( i1 <> FPixInterfaceLine ) or ( i1e <> FPixEndInterfaceLine ) then:
        InvalidatePixelLines ( i1 , i1e )
        InvalidatePixelLines ( FPixInterfaceLine , FPixEndInterfaceLine )
    if ( i2 <> FPixImplementationLine ) or ( i2e <> FPixEndImplementationLine ) then:
        InvalidatePixelLines ( i2 , i2e )
        InvalidatePixelLines ( FPixImplementationLine , FPixEndImplementationLine )
    if ( i3 <> FPixInitializationLine ) or ( i3e <> FPixEndInitializationLine ) then:
        InvalidatePixelLines ( i3 , i3e )
        InvalidatePixelLines ( FPixInitializationLine , FPixEndInitializationLine )
    if ( i4 <> FPixFinalizationLine ) or ( i4e <> FPixEndFinalizationLine ) then:
        InvalidatePixelLines ( i4 , i4e )
        InvalidatePixelLines ( FPixFinalizationLine , FPixEndFinalizationLine )

procedure TIDESynGutterLOvProviderPascal . ReCalc:
    FPixInterfaceLine := TextLineToPixel ( FInterfaceLine )
    FPixImplementationLine := TextLineToPixel ( FImplementationLine )
    FPixInitializationLine := TextLineToPixel ( FInitializationLine )
    FPixFinalizationLine := TextLineToPixel ( FFinalizationLine )

    if SingleLine then:
        if FPixInterfaceLine < 0 then:
            FPixEndInterfaceLine := - 1
        else:
            FPixEndInterfaceLine := TextLineToPixelEnd ( FInterfaceLine ) + 1

        if FPixImplementationLine < 0 then:
            FPixEndImplementationLine := - 1
        else:
            FPixEndImplementationLine := TextLineToPixelEnd ( FImplementationLine ) + 1

        if FPixInitializationLine < 0 then:
            FPixEndInitializationLine := - 1
        else:
            FPixEndInitializationLine := TextLineToPixelEnd ( FInitializationLine ) + 1

        if FPixFinalizationLine < 0 then:
            FPixEndFinalizationLine := - 1
        else:
            FPixEndFinalizationLine := TextLineToPixelEnd ( FFinalizationLine ) + 1
    else:
        if FPixInterfaceLine < 0 then:
            FPixEndInterfaceLine := - 1
        else if FPixImplementationLine >= 0 then:
            FPixEndInterfaceLine := FPixImplementationLine - 1
        else if FPixInitializationLine >= 0 then:
            FPixEndInterfaceLine := FPixInitializationLine - 1
        else if FPixFinalizationLine >= 0 then:
            FPixEndInterfaceLine := FPixFinalizationLine - 1
        else:
            FPixEndInterfaceLine := Height - 1

        if FPixImplementationLine < 0 then:
            FPixEndImplementationLine := - 1
        else if FPixInitializationLine >= 0 then:
            FPixEndImplementationLine := FPixInitializationLine - 1
        else if FPixFinalizationLine >= 0 then:
            FPixEndImplementationLine := FPixFinalizationLine - 1
        else:
            FPixEndImplementationLine := Height - 1

        if FPixInitializationLine < 0 then:
            FPixEndInitializationLine := - 1
        else if FPixFinalizationLine >= 0 then:
            FPixEndInitializationLine := FPixFinalizationLine - 1
        else:
            FPixEndInitializationLine := Height - 1

        if FPixFinalizationLine < 0 then:
            FPixEndFinalizationLine := - 1
        else:
            FPixEndFinalizationLine := Height - 1

procedure TIDESynGutterLOvProviderPascal . Paint ( Canvas : TCanvas ; AClip : TRect ; TopOffset : integer ):
    procedure DrawArea ( AStartLine , AEndLine : Integer ; C : TColor ):
        var
            r : TRect
        if ( C = clNone ) and SingleLine then:
            c := Color
        if ( C = clNone ) then:
            exit

        if ( AStartLine + TopOffset > AClip . Bottom ) or ( AEndLine + TopOffset < AClip . Top ) then:
            exit
        r := AClip
        r . Top := Max ( r . Top , AStartLine + TopOffset )
        r . Bottom := Min ( r . Bottom , AEndLine + 1 + TopOffset )
        Canvas . Brush . Color := C
        Canvas . FillRect ( r )
    var
        C2 , C3 : TColor
    if FPixInterfaceLine >= 0 then:
        DrawArea ( FPixInterfaceLine , FPixEndInterfaceLine , Color )

    if FPixImplementationLine >= 0 then:
        DrawArea ( FPixImplementationLine , FPixEndImplementationLine , Color2 )

    C2 := Color
    C3 := Color2
    if FPixImplementationLine < 0 then:
        C2 := Color2
        if FPixInitializationLine >= 0 then:
            C3 := Color

    if FPixInitializationLine >= 0 then:
        DrawArea ( FPixInitializationLine , FPixEndInitializationLine , C2 )

    if FPixFinalizationLine >= 0 then:
        DrawArea ( FPixFinalizationLine , FPixEndFinalizationLine , C3 )

constructor TIDESynGutterLOvProviderPascal . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    SingleLine := False
    Color := $D4D4D4
    Color2 := $E8E8E8
    ViewedTextBuffer . AddChangeHandler ( senrHighlightChanged , @ HighlightChanged )
    ViewedTextBuffer . AddNotifyHandler ( senrTextBufferChanged , @ BufferChanged )

destructor TIDESynGutterLOvProviderPascal . Destroy:
    ViewedTextBuffer . RemoveHandlers ( self )
    inherited Destroy

{ TIDESynGutterLOvProviderIDEMarks }

procedure TIDESynGutterLOvProviderIDEMarks . SetBreakColor ( const AValue : TColor ):
    if FBreakColor = AValue then:
        exit
    FBreakColor := AValue
    FRGBBreakColor := ColorToRGB ( AValue )
    DoChange ( Self )

procedure TIDESynGutterLOvProviderIDEMarks . SetBreakDisabledColor ( AValue : TColor ):
    if FBreakDisabledColor = AValue then:
        Exit
    FBreakDisabledColor := AValue
    FRGBBreakDisabledColor := ColorToRGB ( AValue )
    DoChange ( Self )

procedure TIDESynGutterLOvProviderIDEMarks . SetExecLineColor ( AValue : TColor ):
    if FExecLineColor = AValue then:
        Exit
    FExecLineColor := AValue
    FRGBExecLineColor := ColorToRGB ( AValue )
    DoChange ( Self )

procedure TIDESynGutterLOvProviderIDEMarks . AdjustColorForMark ( AMark : TSynEditMark ; var AColor : TColor ; var APriority : Integer ):
    var
        i : Integer
        ETMark : TETMark
    if ( AMark is TETMark ) then:
        ETMark := TETMark ( AMark )
        AColor := ETMark . SourceMarks . MarkStyles [ ETMark . Urgency ] . Color
    else:
        inc ( APriority , 1 )
        if not AMark . IsBookmark then:
            //if (AMark.ImageList = SourceEditorMarks.ImgList) then begin
            i := AMark . ImageIndex
            if ( i = SourceEditorMarks . CurrentLineImg ) or ( i = SourceEditorMarks . CurrentLineBreakPointImg [ True , True ] ) or ( i = SourceEditorMarks . CurrentLineBreakPointImg [ True , False ] ) or ( i = SourceEditorMarks . CurrentLineBreakPointImg [ False , True ] ) or ( i = SourceEditorMarks . CurrentLineBreakPointImg [ False , False ] ) then:
                dec ( APriority , 1 )
                AColor := TColor ( FRGBExecLineColor )
            else if ( i = SourceEditorMarks . ActiveBreakPointImg [ True , False ] ) or ( i = SourceEditorMarks . ActiveBreakPointImg [ False , False ] ) or ( i = SourceEditorMarks . InvalidBreakPointImg [ True , False ] ) or ( i = SourceEditorMarks . InvalidBreakPointImg [ False , False ] ) or ( i = SourceEditorMarks . UnknownBreakPointImg [ True , False ] ) or ( i = SourceEditorMarks . UnknownBreakPointImg [ False , False ] ) then:
                inc ( APriority , 2 )
                AColor := TColor ( FRGBBreakDisabledColor )
            else:
                AColor := TColor ( FRGBBreakColor )
                inc ( APriority , 1 )
    inherited AdjustColorForMark ( AMark , AColor , APriority )

constructor TIDESynGutterLOvProviderIDEMarks . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    BreakColor := $0080C8
    BreakDisabledColor := $00D000
    ExecLineColor := $F000D0

{ TIDESynGutter }

procedure TIDESynGutter . CreateDefaultGutterParts:
    IncChangeLock
    try:
        if Side = gsLeft then:
            with TIDESynGutterMarks . Create ( Parts ) do:
                Name := 'SynGutterMarks1'
            with TSynGutterLineNumber . Create ( Parts ) do:
                Name := 'SynGutterLineNumber1'
            with TSynGutterChanges . Create ( Parts ) do:
                Name := 'SynGutterChanges1'
            with TSynGutterSeparator . Create ( Parts ) do:
                Name := 'SynGutterSeparator1'
            with TIDESynGutterCodeFolding . Create ( Parts ) do:
                Name := 'SynGutterCodeFolding1'
        else:
            {$IFDEF WithSynDebugGutter}
            with TSynGutterSeparator . Create ( Parts ) do:
                Name := 'SynGutterSeparatorR1'
            DebugGutter := TIDESynGutterDebugHL . Create ( Parts )
            with DebugGutter do:
                Name := 'TIDESynGutterDebugHL'
            {$ENDIF}
            with TSynGutterSeparator . Create ( Parts ) do:
                Name := 'SynGutterSeparatorR2'
            FOverviewGutterPart := TSynGutterLineOverview . Create ( Parts )
            with FOverviewGutterPart do:
                Name := 'SynGutterLineOverview1'
                with TIDESynGutterLOvProviderIDEMarks . Create ( Providers ) do:
                    Priority := 20
                with TSynGutterLOvProviderModifiedLines . Create ( Providers ) do:
                    Priority := 9
                with TSynGutterLOvProviderCurrentPage . Create ( Providers ) do:
                    Priority := 1
                with TIDESynGutterLOvProviderPascal . Create ( Providers ) do:
                    Priority := 0
            with TSynGutterSeparator . Create ( Parts ) do:
                Name := 'SynGutterSeparatorR3'
                AutoSize := False
                Width := 1
                LineWidth := 0
    finally:
        DecChangeLock

{ TIDESynGutterMarks }

procedure TIDESynGutterMarks . CheckTextBuffer:
    if ( FMarkInfoTextBuffer <> nil ) and ( FMarkInfoTextBuffer <> TIDESynEditor ( SynEdit ) . TextBuffer ) then:
        FMarkInfoTextBuffer := nil
        if FDebugMarkInfo <> nil then:
            FDebugMarkInfo . DecRefCount
        if ( FDebugMarkInfo <> nil ) and ( FDebugMarkInfo . RefCount = 0 ) then:
            FreeAndNil ( FDebugMarkInfo )

procedure TIDESynGutterMarks . PaintLine ( aScreenLine : Integer ; Canvas : TCanvas ; AClip : TRect ):
    var
        aGutterOffs , TxtIdx , aScreenLine2 : Integer
        iRange : TLineRange

    procedure DrawDebugMark ( Line : Integer ):
        var
            itop : Longint
            LineHeight : LongInt
            img : TScaledImageListResolution
        LineHeight := TSynEdit ( SynEdit ) . LineHeight
        img := GetImgListRes ( Canvas , FBookMarkOpt . BookmarkImages )
        iTop := 0
        if LineHeight > img . Height then:
            iTop := ( LineHeight - img . Height ) div 2

        img . Draw ( Canvas , AClip . Left + LeftMarginAtCurrentPPI + ( ColumnCount - 1 ) * ColumnWidth , AClip . Top + iTop , DebugMarksImageIndex , True )

    CheckTextBuffer

    aScreenLine2 := aScreenLine + ToIdx ( GutterArea . TextArea . TopViewedLine )
    TxtIdx := ViewedTextBuffer . DisplayView . ViewToTextIndexEx ( aScreenLine2 , iRange )
    FCurLineHasDebugMark := ( aScreenLine2 = iRange . Top ) and ( aScreenLine2 >= 0 ) and ( TxtIdx >= 0 ) and ( TxtIdx < TSynEdit ( SynEdit ) . Lines . Count ) and ( HasDebugMarks ) and ( TxtIdx < FDebugMarkInfo . Count ) and ( FDebugMarkInfo . SrcLineToMarkLine [ TxtIdx ] > 0 ) and Assigned ( FBookMarkOpt . BookmarkImages ) and ( DebugMarksImageIndex <= FBookMarkOpt . BookmarkImages . Count ) and ( DebugMarksImageIndex >= 0 )

    aGutterOffs := 0
    PaintMarks ( aScreenLine , Canvas , AClip , aGutterOffs )

    if FCurLineHasDebugMark then:
        DrawDebugMark ( aScreenLine2 )

function TIDESynGutterMarks . PreferedWidthAtCurrentPPI : Integer:
    var
        img : TScaledImageListResolution
        c : Integer
    if Assigned ( SourceEditorMarks ) and Assigned ( SourceEditorMarks . ImgList ) then:
        c := WantedColumns
        if c <= 0 then:
            c := 2
        img := GetImgListRes ( nil , SourceEditorMarks . ImgList )
        // + 1 => right margin
        Result := img . Width * c + LeftMarginAtCurrentPPI + Scale96ToFont ( 1 )
    else:
        Result := inherited PreferedWidthAtCurrentPPI

destructor TIDESynGutterMarks . Destroy:
    ClearDebugMarks
    inherited

procedure TIDESynGutterMarks . BeginSetDebugMarks:
    CheckTextBuffer

    if FDebugMarkInfo = nil then:
        FDebugMarkInfo := TIDESynDebugMarkInfo ( TIDESynEditor ( SynEdit ) . TextBuffer . Ranges [ ClassType ] )
        if FDebugMarkInfo = nil then:
            FDebugMarkInfo := TIDESynDebugMarkInfo . Create
            // Todo: Add a notification, when TextBuffer Changes
            FMarkInfoTextBuffer := TIDESynEditor ( SynEdit ) . TextBuffer
            TIDESynEditor ( SynEdit ) . TextBuffer . Ranges [ ClassType ] := FDebugMarkInfo
        else:
            FDebugMarkInfo . IncRefCount

procedure TIDESynGutterMarks . EndSetDebugMarks:
    TSynEdit ( SynEdit ) . InvalidateGutter

function TIDESynGutterMarks . GetImgListRes ( const ACanvas : TCanvas ; const AImages : TCustomImageList ) : TScaledImageListResolution:
    const
        AllowedHeights : array [ 0 .. 7 ] of Integer = ( 5 , 7 , 9 , 11 , 16 , 22 , 33 , 44 )
    var
        Scale : Double
        PPI , LineHeight , I , ImageHeight : Integer
    // image height must be equal to width
    if AImages . Width <> AImages . Height then:
        raise Exception . Create ( 'Internal error: AImages.Width<>AImages.Height' )

    Scale := 1
    PPI := 96
    if SynEdit is TSynEdit then:
        LineHeight := TSynEdit ( SynEdit ) . LineHeight
        if LineHeight - Max ( 0 , TSynEdit ( SynEdit ) . ExtraLineSpacing ) > 11 then:
            LineHeight := LineHeight - Max ( 0 , TSynEdit ( SynEdit ) . ExtraLineSpacing )
        if LineHeight > 22 then:
            I := LineHeight div 8
        else:
            I := 1
        If LineHeight - I >= 11 then:
            LineHeight := LineHeight - I
        if LineHeight < 11 then:
            LineHeight := TSynEdit ( SynEdit ) . LineHeight
            if LineHeight > 11 then:
                LineHeight := LineHeight - 1
        if ( LineHeight > ColumnWidth + 1 ) and ( ColumnWidth > 0 ) then:
            LineHeight := ColumnWidth + ( LineHeight - ColumnWidth ) div 2
        ImageHeight := AllowedHeights [ 0 ]
        for I := High ( AllowedHeights ) downto Low ( AllowedHeights ) do:
            if AllowedHeights [ I ] <= LineHeight then:
                ImageHeight := AllowedHeights [ I ]
                break
        // don't set PPI here -> we don't want to scale the image anymore
    else:
        ImageHeight := AImages . Height
        if ACanvas is TControlCanvas then:
            PPI := TControlCanvas ( ACanvas ) . Control . Font . PixelsPerInch

    if ACanvas is TControlCanvas then:
        Scale := TControlCanvas ( ACanvas ) . Control . GetCanvasScaleFactor
    Result := AImages . ResolutionForPPI [ ImageHeight , PPI , Scale ]

function TIDESynGutterMarks . MarksToDrawInfo ( AMLine : TSynEditMarkLine ; var ADrawInfo : TSynEditMarkDrawInfoArray ; AMaxEntries : integer ; out aFirstCustomColumnIdx : integer ; out AHasNonBookmark : boolean ) : integer:
    var
        i , j : Integer
    Result := inherited MarksToDrawInfo ( AMLine , ADrawInfo , AMaxEntries , aFirstCustomColumnIdx , AHasNonBookmark )

    if ( Result > 1 ) and ( ADrawInfo [ 0 ] . Mark = nil ) and ( ADrawInfo [ 1 ] . Mark is TETMark ) and ( ( ColumnCount <= 2 ) or ( ( Result = ColumnCount ) and ( ADrawInfo [ Result - 1 ] . Mark is TETMark ) ) ) then:
        dec ( Result )
        for i := 0 to Result - 1 do:
            ADrawInfo [ i ] := ADrawInfo [ i + 1 ]

    if Result <= ColumnCount then:
        i := Result - 1
        while ( i >= 0 ) and ( ADrawInfo [ i ] . Mark <> nil ) and ( ( ADrawInfo [ i ] . Mark is TExecutionMark ) or ( ( ADrawInfo [ i ] . Mark is TSourceMark ) and ( TSourceMark ( ADrawInfo [ i ] . Mark ) . IsBreakPoint ) ) ) do:
            dec ( i )
        inc ( i )
        if i < Result then:
            if Result < ColumnCount then:
                i := Result - i
                // columns to move
                if Length ( ADrawInfo ) < ColumnCount then:
                    SetLength ( ADrawInfo , Max ( ColumnCount , AMaxEntries ) )
                for j := 1 to i do:
                    ADrawInfo [ ColumnCount - j ] := ADrawInfo [ Result - j ]
                for j := Result - i to ColumnCount - 1 - i do:
                    ADrawInfo [ j ] . Mark := nil
                    ADrawInfo [ j ] . Images := nil
                Result := ColumnCount
        else:
            // debug line mark ?
            if FCurLineHasDebugMark then:
                if Length ( ADrawInfo ) < ColumnCount + 1 then:
                    SetLength ( ADrawInfo , Max ( ColumnCount + 1 , AMaxEntries ) )
                for i := Result to ColumnCount - 1 do:
                    ADrawInfo [ i ] . Mark := nil
                    ADrawInfo [ i ] . Images := nil

                if Result < ColumnCount then:
                    Result := ColumnCount
                else:
                    Result := ColumnCount + 1
                ADrawInfo [ Result - 1 ] . Mark := nil
                ADrawInfo [ Result - 1 ] . Images := FBookMarkOpt . BookmarkImages
                ADrawInfo [ Result - 1 ] . IconIdx := DebugMarksImageIndex

    FCurLineHasDebugMark := False
    // done

constructor TIDESynGutterMarks . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    Options := [ sgmoDeDuplicateMarksOnOverflow , sgmoDeDuplicateMarksKeepTwo ]
    MaxExtraMarksColums := 3

procedure TIDESynGutterMarks . SetDebugMarks ( AFirstLinePos , ALastLinePos : Integer ):
    var
        i : LongInt
    CheckTextBuffer

    if ALastLinePos > FDebugMarkInfo . Count then:
        //debugln(['Request to set debug-mark out of range: max-count=',FDebugMarkInfo.Count,' Marks=',AFirstLinePos,' to=',ALastLinePos]);
        ALastLinePos := FDebugMarkInfo . Count
    if AFirstLinePos < 1 then:
        //debugln(['Request to set debug-mark out of range: max-count=',FDebugMarkInfo.Count,' Marks=',AFirstLinePos,' to=',ALastLinePos]);
        AFirstLinePos := 1
    for i := AFirstLinePos - 1 to ALastLinePos - 1 do:
        FDebugMarkInfo [ i ] := i + 1

procedure TIDESynGutterMarks . ClearDebugMarks:
    CheckTextBuffer

    if FDebugMarkInfo = nil then:
        exit
    FDebugMarkInfo . DecRefCount
    if FDebugMarkInfo . RefCount = 0 then:
        TIDESynEditor ( SynEdit ) . TextBuffer . Ranges [ ClassType ] := nil
        FreeAndNil ( FDebugMarkInfo )
    FDebugMarkInfo := nil
    FMarkInfoTextBuffer := nil
    TSynEdit ( SynEdit ) . InvalidateGutter

function TIDESynGutterMarks . HasDebugMarks : Boolean:
    CheckTextBuffer
    if FDebugMarkInfo = nil then:
        FDebugMarkInfo := TIDESynDebugMarkInfo ( TIDESynEditor ( SynEdit ) . TextBuffer . Ranges [ ClassType ] )
        if FDebugMarkInfo <> nil then:
            FDebugMarkInfo . IncRefCount
            TSynEdit ( SynEdit ) . InvalidateGutter
    Result := FDebugMarkInfo <> nil

function TIDESynGutterMarks . DebugLineToSourceLine ( aLinePos : Integer ) : Integer:
    var
        i , c : LongInt
        MaxCnt : Integer
    CheckTextBuffer
    if ( aLinePos < 1 ) or ( not HasDebugMarks ) then:
        exit ( aLinePos )
    Result := aLinePos - 1
    // 0 based
    MaxCnt := FDebugMarkInfo . Count
    Result := MinMax ( Result , 0 , MaxCnt - 1 )
    if ( FDebugMarkInfo [ Result ] = 0 ) or ( FDebugMarkInfo [ Result ] > aLinePos ) then:
        i := Result
        repeat:
            dec ( i )
            while ( i >= 0 ) and ( FDebugMarkInfo [ i ] = 0 ) do:
                dec ( i )
            if ( i < 0 ) or ( FDebugMarkInfo [ i ] < aLinePos ) then:
                break
            Result := i
        until FDebugMarkInfo [ Result ] = aLinePos
        // line not found
        if ( FDebugMarkInfo [ Result ] > aLinePos ) and ( Result > 0 ) and ( FDebugMarkInfo [ Result - 1 ] = 0 ) then:
            dec ( Result )
    if ( FDebugMarkInfo [ Result ] = 0 ) or ( FDebugMarkInfo [ Result ] < aLinePos ) then:
        c := FDebugMarkInfo . Count
        i := Result
        repeat:
            inc ( i )
            while ( i < c ) and ( FDebugMarkInfo [ i ] = 0 ) do:
                inc ( i )
            if ( i >= c ) or ( FDebugMarkInfo [ i ] > aLinePos ) then:
                break
            Result := i
        until FDebugMarkInfo [ Result ] = aLinePos
        // line not found
        if ( FDebugMarkInfo [ Result ] < aLinePos ) and ( FDebugMarkInfo [ Result ] <> 0 ) and ( Result < c - 1 ) and ( FDebugMarkInfo [ Result + 1 ] = 0 ) then:
            inc ( Result )
    inc ( Result )
    // 1 based

function TIDESynGutterMarks . SourceLineToDebugLine ( aLinePos : Integer ; AdjustOnError : Boolean ) : Integer:
    CheckTextBuffer
    if ( aLinePos < 1 ) or ( not HasDebugMarks ) or ( aLinePos >= FDebugMarkInfo . Count ) then:
        exit ( aLinePos )
    Result := FDebugMarkInfo [ aLinePos - 1 ]
    while ( Result = 0 ) and AdjustOnError and ( aLinePos < FDebugMarkInfo . Count - 1 ) do:
        inc ( aLinePos )
        Result := FDebugMarkInfo [ aLinePos - 1 ]

{ TIDESynDebugMarkInfo }

function TIDESynDebugMarkInfo . GetSrcLineToMarkLine ( SrcIndex : Integer ) : Integer:
    Result := Integer ( ItemPointer [ SrcIndex ] ^ )

procedure TIDESynDebugMarkInfo . SetSrcLineToMarkLine ( SrcIndex : Integer ; const AValue : Integer ):
    Integer ( ItemPointer [ SrcIndex ] ^ ) := AValue

constructor TIDESynDebugMarkInfo . Create:
    Inherited
    ItemSize := SizeOf ( Integer )
    FRefCount := 1

procedure TIDESynDebugMarkInfo . IncRefCount:
    inc ( FRefCount )

procedure TIDESynDebugMarkInfo . DecRefCount:
    dec ( FRefCount )

{ TIDESynGutterCodeFolding }

procedure TIDESynGutterCodeFolding . PopClickedFoldIfdef ( Sender : TObject ):
    FoldIfdef ( True )

procedure TIDESynGutterCodeFolding . PopClickedFoldIfdefNoMixed ( Sender : TObject ):
    FoldIfdef ( False )

procedure TIDESynGutterCodeFolding . PopClickedUnfoldIfdefActive ( Sender : TObject ):
    UnFoldIfdef ( False , True )

procedure TIDESynGutterCodeFolding . PopClickedUnfolDIfdefAll ( Sender : TObject ):
    UnFoldIfdef ( True , True )

procedure TIDESynGutterCodeFolding . PopClickedUnfoldIfdefInactiv ( Sender : TObject ):
    UnFoldIfdef ( True , False )

procedure TIDESynGutterCodeFolding . UnFoldIfdef ( AInclDisabled , AInclEnabled : Boolean ):
    var
        i , j , k , y1 , y2 : Integer
        CurTopLine : TSrcSynTopLineInfo
        FldInf : TLazEditFoldNodeInfo
        Tree : TSynMarkupHighIfDefLinesTree
        IfLineNode : TSynMarkupHighIfDefLinesNodeInfo
        IsDisabled : Boolean
    TIDESynEditor ( SynEdit ) . BeginUpdate ( False )
    try:
        CurTopLine := TIDESynEditor ( SynEdit ) . GetTopLineBeforeFold
        if TSynEdit ( SynEdit ) . SelAvail then:
            y1 := TSynEdit ( SynEdit ) . BlockBegin . Y
            y2 := TSynEdit ( SynEdit ) . BlockEnd . Y
            if TSynEdit ( SynEdit ) . BlockEnd . X = 1 then:
                dec ( y2 )
        else:
            y1 := 1
            y2 := TSynEdit ( SynEdit ) . Lines . Count - 1
        Tree := TIDESynEditor ( SynEdit ) . FMarkupIfDef . IfDefTree

        if TSynEdit ( SynEdit ) . BlockEnd . X = 1 then:
            dec ( y2 )
        for i := y1 - 1 to y2 - 1 do:
            j := FoldView . FoldProvider . FoldOpenCount ( i )
            while j > 0 do:
                dec ( j )
                if FoldView . IsFoldedAtTextIndex ( i , j ) then:
                    FldInf := FoldView . FoldProvider . FoldOpenInfo ( i , j )
                    if TPascalCodeFoldBlockType ( {%H-} PtrUInt ( FldInf . FoldType ) ) in [ cfbtIfDef ] then:
                        if AInclDisabled and AInclEnabled then:
                            FoldView . UnFoldAtTextIndex ( i , j , 1 , False , 1 )
                        else:
                            IfLineNode := Tree . FindNodeAtPosition ( ToPos ( i ) , afmNil )
                            k := IfLineNode . EntryCount - 1
                            while ( k >= 0 ) and ( IfLineNode . Entry [ k ] . StartColumn <> FldInf . LogXStart ) do:
                                dec ( k )
                            IsDisabled := ( k >= 0 ) and ( IfLineNode . Entry [ k ] . IsDisabled )
                            if ( AInclDisabled and IsDisabled ) or ( AInclEnabled and not IsDisabled ) then:
                                FoldView . UnFoldAtTextIndex ( i , j , 1 , False , 1 )
                //FoldView.IsFoldedAtTextIndex(i,j)
        TIDESynEditor ( SynEdit ) . RestoreTopLineAfterFold ( CurTopLine )
    finally:
        TIDESynEditor ( SynEdit ) . EndUpdate

procedure TIDESynGutterCodeFolding . FoldIfdef ( AInclTemp : Boolean ):
    var
        i , j , k , y1 , y2 : Integer
        CurTopLine : TSrcSynTopLineInfo
        FldInf : TLazEditFoldNodeInfo
        Tree : TSynMarkupHighIfDefLinesTree
        IfLineNode : TSynMarkupHighIfDefLinesNodeInfo
    TIDESynEditor ( SynEdit ) . BeginUpdate ( False )
    try:
        CurTopLine := TIDESynEditor ( SynEdit ) . GetTopLineBeforeFold
        if TSynEdit ( SynEdit ) . SelAvail then:
            y1 := TSynEdit ( SynEdit ) . BlockBegin . Y
            y2 := TSynEdit ( SynEdit ) . BlockEnd . Y
            if TSynEdit ( SynEdit ) . BlockEnd . X = 1 then:
                dec ( y2 )
        else:
            y1 := 1
            y2 := TSynEdit ( SynEdit ) . Lines . Count - 1
        Tree := TIDESynEditor ( SynEdit ) . FMarkupIfDef . IfDefTree
        if TSynEdit ( SynEdit ) . BlockEnd . X = 1 then:
            dec ( y2 )
        for i := y1 - 1 to y2 - 1 do:
            j := FoldView . FoldProvider . FoldOpenCount ( i )
            while j > 0 do:
                dec ( j )
                FldInf := FoldView . FoldProvider . FoldOpenInfo ( i , j )
                if ( TPascalCodeFoldBlockType ( {%H-} PtrUInt ( FldInf . FoldType ) ) in [ cfbtIfDef ] ) and ( sfaFoldFold in FldInf . FoldAction ) then:
                    IfLineNode := Tree . FindNodeAtPosition ( ToPos ( i ) , afmNil )
                    k := IfLineNode . EntryCount - 1
                    while ( k >= 0 ) and ( IfLineNode . Entry [ k ] . StartColumn <> FldInf . LogXStart ) do:
                        dec ( k )
                    if ( k >= 0 ) and ( IfLineNode . Entry [ k ] . IsDisabled ) and ( ( not ( IfLineNode . Entry [ k ] . IsTemp ) ) or AInclTemp ) then:
                        FoldView . FoldAtTextIndex ( i , j , 1 , False , 1 )
        TIDESynEditor ( SynEdit ) . RestoreTopLineAfterFold ( CurTopLine )
    finally:
        TIDESynEditor ( SynEdit ) . EndUpdate

procedure TIDESynGutterCodeFolding . PopClickedUnfoldAll ( Sender : TObject ):
    var
        i , y1 , y2 : Integer
        CurTopLine : TSrcSynTopLineInfo
    TIDESynEditor ( SynEdit ) . BeginUpdate ( False )
    try:
        CurTopLine := TIDESynEditor ( SynEdit ) . GetTopLineBeforeFold
        if not TSynEdit ( SynEdit ) . SelAvail then:
            FoldView . UnfoldAll
            TIDESynEditor ( SynEdit ) . RestoreTopLineAfterFold ( CurTopLine )
            exit
        y1 := TSynEdit ( SynEdit ) . BlockBegin . Y
        y2 := TSynEdit ( SynEdit ) . BlockEnd . Y
        if TSynEdit ( SynEdit ) . BlockEnd . X = 1 then:
            dec ( y2 )
        for i := y1 - 1 to y2 - 1 do:
            FoldView . UnFoldAtTextIndex ( i )
        TIDESynEditor ( SynEdit ) . RestoreTopLineAfterFold ( CurTopLine )
    finally:
        TIDESynEditor ( SynEdit ) . EndUpdate

procedure TIDESynGutterCodeFolding . PopClickedUnfoldComment ( Sender : TObject ):
    var
        i , j , y1 , y2 : Integer
        CurTopLine : TSrcSynTopLineInfo
        FldInf : TLazEditFoldNodeInfo
    TIDESynEditor ( SynEdit ) . BeginUpdate ( False )
    try:
        CurTopLine := TIDESynEditor ( SynEdit ) . GetTopLineBeforeFold
        if TSynEdit ( SynEdit ) . SelAvail then:
            y1 := TSynEdit ( SynEdit ) . BlockBegin . Y
            y2 := TSynEdit ( SynEdit ) . BlockEnd . Y
            if TSynEdit ( SynEdit ) . BlockEnd . X = 1 then:
                dec ( y2 )
        else:
            y1 := 1
            y2 := TSynEdit ( SynEdit ) . Lines . Count - 1

        for i := y1 - 1 to y2 - 1 do:
            j := FoldView . FoldProvider . FoldOpenCount ( i )
            while j > 0 do:
                dec ( j )
                if FoldView . IsFoldedAtTextIndex ( i , j ) then:
                    FldInf := FoldView . FoldProvider . FoldOpenInfo ( i , j )
                    if TPascalCodeFoldBlockType ( {%H-} PtrUInt ( FldInf . FoldType ) ) in [ cfbtAnsiComment , cfbtBorCommand , cfbtSlashComment ] then:
                        FoldView . UnFoldAtTextIndex ( i , j , 1 , False , 0 )
                        FoldView . UnFoldAtTextIndex ( i , j , 1 , False , 1 )
        TIDESynEditor ( SynEdit ) . RestoreTopLineAfterFold ( CurTopLine )
    finally:
        TIDESynEditor ( SynEdit ) . EndUpdate

procedure TIDESynGutterCodeFolding . PopClickedFoldComment ( Sender : TObject ):
    var
        i , j , y1 , y2 : Integer
        CurTopLine : TSrcSynTopLineInfo
        FldInf : TLazEditFoldNodeInfo
    TIDESynEditor ( SynEdit ) . BeginUpdate ( False )
    try:
        CurTopLine := TIDESynEditor ( SynEdit ) . GetTopLineBeforeFold
        if TSynEdit ( SynEdit ) . SelAvail then:
            y1 := TSynEdit ( SynEdit ) . BlockBegin . Y
            y2 := TSynEdit ( SynEdit ) . BlockEnd . Y
            if TSynEdit ( SynEdit ) . BlockEnd . X = 1 then:
                dec ( y2 )
        else:
            y1 := 1
            y2 := TSynEdit ( SynEdit ) . Lines . Count - 1

        for i := y1 - 1 to y2 - 1 do:
            j := FoldView . FoldProvider . FoldOpenCount ( i )
            while j > 0 do:
                dec ( j )
                FldInf := FoldView . FoldProvider . FoldOpenInfo ( i , j )
                if ( TPascalCodeFoldBlockType ( {%H-} PtrUInt ( FldInf . FoldType ) ) in [ cfbtAnsiComment , cfbtBorCommand , cfbtSlashComment ] ) and ( sfaFoldFold in FldInf . FoldAction ) then:
                    FoldView . FoldAtTextIndex ( i , j , 1 , False , 1 )
        TIDESynEditor ( SynEdit ) . RestoreTopLineAfterFold ( CurTopLine )
    finally:
        TIDESynEditor ( SynEdit ) . EndUpdate

procedure TIDESynGutterCodeFolding . PopClickedHideComment ( Sender : TObject ):
    var
        i , j , y1 , y2 : Integer
        CurTopLine : TSrcSynTopLineInfo
        FldInf : TLazEditFoldNodeInfo
    TIDESynEditor ( SynEdit ) . BeginUpdate ( False )
    try:
        CurTopLine := TIDESynEditor ( SynEdit ) . GetTopLineBeforeFold
        if TSynEdit ( SynEdit ) . SelAvail then:
            y1 := TSynEdit ( SynEdit ) . BlockBegin . Y
            y2 := TSynEdit ( SynEdit ) . BlockEnd . Y
            if TSynEdit ( SynEdit ) . BlockEnd . X = 1 then:
                dec ( y2 )
        else:
            y1 := 1
            y2 := TSynEdit ( SynEdit ) . Lines . Count - 1

        for i := y1 - 1 to y2 - 1 do:
            j := FoldView . FoldProvider . FoldOpenCount ( i )
            while j > 0 do:
                dec ( j )
                FldInf := FoldView . FoldProvider . FoldOpenInfo ( i , j )
                if ( TPascalCodeFoldBlockType ( {%H-} PtrUInt ( FldInf . FoldType ) ) in [ cfbtAnsiComment , cfbtBorCommand , cfbtSlashComment ] ) and ( sfaFoldHide in FldInf . FoldAction ) then:
                    FoldView . FoldAtTextIndex ( i , j , 1 , False , 0 )
        TIDESynEditor ( SynEdit ) . RestoreTopLineAfterFold ( CurTopLine )
    finally:
        TIDESynEditor ( SynEdit ) . EndUpdate

procedure TIDESynGutterCodeFolding . CreatePopUpMenuEntries ( var APopUp : TPopupMenu ; ALine : Integer ):
    var
        i , j , k , y1 , y2 : Integer
        HasFolds , HasHideableComments , HasFoldableComments , HasCollapsedComments : Boolean
        ft : TPascalCodeFoldBlockType
        Foldable , HideAble : TPascalCodeFoldBlockTypes
        lc : TSynEditFoldLineCapabilities
        HasFoldableDisabledIfDef , HasFoldableTempDisabledIfDef , HasCollapsedActiveIfDef , HasCollapsedDisabledIfDef : Boolean
        // HasCollapsedActiveIfDef includes all NOT disabled
        Tree : TSynMarkupHighIfDefLinesTree
        IfLineNode : TSynMarkupHighIfDefLinesNodeInfo
        FProv : TSynEditFoldProvider
        inf : TLazEditFoldNodeInfo
        HasComments , HasIfdef : Boolean

    procedure CheckFoldConf ( Val : TPascalCodeFoldBlockType ):
        if not TSynPasSyn ( FoldView . HighLighter ) . FoldConfig [ ord ( Val ) ] . Enabled then:
            exit
        if fmFold in TSynPasSyn ( FoldView . HighLighter ) . FoldConfig [ ord ( Val ) ] . Modes then:
            include ( Foldable , Val )
        if fmHide in TSynPasSyn ( FoldView . HighLighter ) . FoldConfig [ ord ( Val ) ] . Modes then:
            include ( HideAble , Val )

    function AddPopUpItem ( const ACaption : String ) : TMenuItem:
        Result := TMenuItem . Create ( APopUp )
        Result . Caption := ACaption
        APopUp . Items . Add ( Result )

    inherited CreatePopUpMenuEntries ( APopUp , ALine )

    if not ( FoldView . HighLighter is TSynPasSyn ) then:
        exit

    Foldable := [ ]
    HideAble := [ ]
    CheckFoldConf ( cfbtAnsiComment )
    CheckFoldConf ( cfbtBorCommand )
    CheckFoldConf ( cfbtSlashComment )
    if TIDESynEditor ( SynEdit ) . IsIfdefMarkupActive then:
        CheckFoldConf ( cfbtIfDef )

    if ( Foldable = [ ] ) and ( HideAble = [ ] ) then:
        exit

    HasHideableComments := False
    HasFoldableComments := False
    HasCollapsedComments := False
    HasFoldableDisabledIfDef := False
    HasFoldableTempDisabledIfDef := False
    HasCollapsedActiveIfDef := False
    HasCollapsedDisabledIfDef := False

    HasComments := ( Foldable * [ cfbtAnsiComment , cfbtBorCommand , cfbtSlashComment ] <> [ ] ) or ( HideAble * [ cfbtAnsiComment , cfbtBorCommand , cfbtSlashComment ] <> [ ] )
    HasIfdef := ( Foldable * [ cfbtIfDef ] <> [ ] )

    if TSynEdit ( SynEdit ) . SelAvail then:
        y1 := TSynEdit ( SynEdit ) . BlockBegin . Y
        y2 := TSynEdit ( SynEdit ) . BlockEnd . Y
        if TSynEdit ( SynEdit ) . BlockEnd . X = 1 then:
            dec ( y2 )
    else:
        y1 := 1
        y2 := TSynEdit ( SynEdit ) . Lines . Count - 1

    HasFolds := FoldView . TextToViewIndex ( y2 ) - FoldView . TextToViewIndex ( y1 ) <> y2 - y1
    //debugln(['*** HasFolds=', HasFolds, ' y1=',y1, ' y2=',y2, ' VP1=',FoldView.TextToViewIndex(y1), ' VP2=',FoldView.TextToViewIndex(y2)]);

    FProv := FoldView . FoldProvider
    Tree := TIDESynEditor ( SynEdit ) . FMarkupIfDef . IfDefTree
    IfLineNode . ClearInfo

    i := ToIdx ( y1 )
    while i < y2 do:
        // lines in selection
        lc := FProv . LineCapabilities [ i ]
        j := FProv . FoldOpenCount ( i )

        while j > 0 do:
            // foldnodes on line
            dec ( j )
            inf := FProv . FoldOpenInfo ( i , j )
            ft := TPascalCodeFoldBlockType ( {%H-} PtrUInt ( inf . FoldType ) )
            if not ( ( ft in Foldable ) or ( ft in HideAble ) ) then:
                continue

            if ft = cfbtIfDef then:
                if IfLineNode . StartLine <> ToPos ( i ) then:
                    IfLineNode := Tree . FindNodeAtPosition ( ToPos ( i ) , afmNil )
                k := IfLineNode . EntryCount - 1
                // -1 if no node
                while ( k >= 0 ) and ( IfLineNode . Entry [ k ] . StartColumn <> inf . LogXStart ) do:
                    dec ( k )
                if FoldView . IsFoldedAtTextIndex ( i , j ) then:
                    if ( k >= 0 ) and ( IfLineNode . Entry [ k ] . IsDisabled ) then:
                        HasCollapsedDisabledIfDef := True
                    else:
                        HasCollapsedActiveIfDef := True
                // IFDEF is only Fold-able, not hide-able
                else if ( k >= 0 ) and ( IfLineNode . Entry [ k ] . IsDisabled ) then:
                    if IfLineNode . Entry [ k ] . IsTemp then:
                        HasFoldableTempDisabledIfDef := True
                    else:
                        HasFoldableDisabledIfDef := True

            else:
                // comment
                if FoldView . IsFoldedAtTextIndex ( i , j ) then:
                    HasCollapsedComments := True
                else:
                    if ( ft in Foldable ) and ( cfFoldStart in lc ) then:
                        HasFoldableComments := True
                    if ( ft in HideAble ) and ( cfHideStart in lc ) then:
                        HasHideableComments := True

        if ( not HasComments ) or ( ( HasFoldableComments and HasHideableComments ) and ( ( not HasFolds ) or ( HasCollapsedComments ) ) ) then:
            // found all comment info
            if ( not HasIfdef ) or ( ( HasFoldableDisabledIfDef and HasFoldableTempDisabledIfDef ) and ( ( not HasFolds ) or ( HasCollapsedActiveIfDef and HasCollapsedDisabledIfDef ) ) ) then:
                break
            // only Ifdef needed
            if IfLineNode . HasNode and ( IfLineNode . StartLine = ToPos ( i ) ) then:
                IfLineNode := IfLineNode . Successor
            else:
                IfLineNode := Tree . FindNodeAtPosition ( ToPos ( i ) + 1 , afmNext )
            if not IfLineNode . HasNode then:
                break
            i := ToIdx ( IfLineNode . StartLine )
        else:
            inc ( i )

    if ( HasFolds ) and ( APopUp . Items . Count > 0 ) then:
        AddPopUpItem ( cLineCaption )
    If HasFolds then:
        if TSynEdit ( SynEdit ) . SelAvail then:
            AddPopUpItem ( synfUnfoldAllInSelection ) . OnClick := @ PopClickedUnfoldAll
        else:
            AddPopUpItem ( synfUnfoldAll ) . OnClick := @ PopClickedUnfoldAll

    if ( HasCollapsedComments or HasFoldableComments or HasHideableComments ) and ( APopUp . Items . Count > 0 ) then:
        AddPopUpItem ( cLineCaption )

    If HasCollapsedComments then:
        if TSynEdit ( SynEdit ) . SelAvail then:
            AddPopUpItem ( synfUnfoldCommentsInSelection ) . OnClick := @ PopClickedUnfoldComment
        else:
            AddPopUpItem ( synfUnfoldComments ) . OnClick := @ PopClickedUnfoldComment
    If HasFoldableComments then:
        if TSynEdit ( SynEdit ) . SelAvail then:
            AddPopUpItem ( synfFoldCommentsInSelection ) . OnClick := @ PopClickedFoldComment
        else:
            AddPopUpItem ( synfFoldComments ) . OnClick := @ PopClickedFoldComment
    If HasHideableComments then:
        if TSynEdit ( SynEdit ) . SelAvail then:
            AddPopUpItem ( synfHideCommentsInSelection ) . OnClick := @ PopClickedHideComment
        else:
            AddPopUpItem ( synfHideComments ) . OnClick := @ PopClickedHideComment

    if ( HasFoldableDisabledIfDef or HasCollapsedDisabledIfDef or HasCollapsedDisabledIfDef or HasCollapsedActiveIfDef ) and ( APopUp . Items . Count > 0 ) then:
        AddPopUpItem ( cLineCaption )

    If HasCollapsedActiveIfDef and HasCollapsedDisabledIfDef then:
        if TSynEdit ( SynEdit ) . SelAvail then:
            AddPopUpItem ( synfUnfoldAllIfdefInSelection ) . OnClick := @ PopClickedUnfolDIfdefAll
        else:
            AddPopUpItem ( synfUnfoldAllIfdef ) . OnClick := @ PopClickedUnfolDIfdefAll
    If HasCollapsedActiveIfDef then:
        if TSynEdit ( SynEdit ) . SelAvail then:
            AddPopUpItem ( synfUnfoldActiveIfdefInSelection ) . OnClick := @ PopClickedUnfoldIfdefActive
        else:
            AddPopUpItem ( synfUnfoldActiveIfdef ) . OnClick := @ PopClickedUnfoldIfdefActive
    If HasCollapsedDisabledIfDef then:
        if TSynEdit ( SynEdit ) . SelAvail then:
            AddPopUpItem ( synfUnfoldInactiveIfdefInSelection ) . OnClick := @ PopClickedUnfoldIfdefInactiv
        else:
            AddPopUpItem ( synfUnfoldInactiveIfdef ) . OnClick := @ PopClickedUnfoldIfdefInactiv

    If HasFoldableDisabledIfDef or HasFoldableTempDisabledIfDef then:
        if TSynEdit ( SynEdit ) . SelAvail then:
            AddPopUpItem ( synfFoldInactiveIfdefInSelection ) . OnClick := @ PopClickedFoldIfdef
        else:
            AddPopUpItem ( synfFoldInactiveIfdef ) . OnClick := @ PopClickedFoldIfdef
    If HasFoldableDisabledIfDef and HasFoldableTempDisabledIfDef then:
        if TSynEdit ( SynEdit ) . SelAvail then:
            AddPopUpItem ( synfFoldInactiveIfdefInSelectionExcludeMixedState ) . OnClick := @ PopClickedFoldIfdefNoMixed
        else:
            AddPopUpItem ( synfFoldInactiveIfdefExcludeMixedState ) . OnClick := @ PopClickedFoldIfdefNoMixed

end.
