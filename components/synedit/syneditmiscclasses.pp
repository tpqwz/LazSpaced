{-------------------------------------------------------------------------------
The contents of this file are subject to the Mozilla Public License
Version 1.1 (the "License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at
http://www.mozilla.org/MPL/

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License for
the specific language governing rights and limitations under the License.

The Original Code is: SynEditMiscClasses.pas, released 2000-04-07.
The Original Code is based on the mwSupportClasses.pas file from the
mwEdit component suite by Martin Waldenburg and other developers, the Initial
Author of this file is Michael Hieke.
All Rights Reserved.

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

$Id$

You may retrieve the latest version of this file at the SynEdit home page,
located at http://SynEdit.SourceForge.net

Known Issues:
-------------------------------------------------------------------------------}

unit SynEditMiscClasses

{$I synedit.inc}
{$ModeSwitch advancedrecords}
{$ModeSwitch typehelpers}
{ $INLINE off}

interface

// LazUtils
// LCL
// SynEdit
uses Classes , SysUtils , LazMethodList , LazUtilities , LazLoggerBase , LCLIntf , LCLType , Graphics , Controls , Clipbrd , ImgList , SynEditHighlighter , SynEditMiscProcs , SynEditTypes , LazSynEditText , SynEditPointClasses , SynEditMouseCmds , SynEditTextBase , LazEditTextAttributes , LazEditMatchingBracketUtils , LazEditTypes , LazEditHighlighter

const
    SYNEDIT_DEFAULT_MOUSE_OPTIONS = [ ]

    // MouseAction related options MUST NOT be included here
    SYNEDIT_DEFAULT_OPTIONS = [ eoAutoIndent , eoScrollPastEol , eoSmartTabs , eoTabsToSpaces , eoTrimTrailingSpaces , eoGroupUndo , eoBracketHighlight ]

    SYNEDIT_DEFAULT_OPTIONS2 = [ eoFoldedCopyPaste , eoOverwriteBlock , eoAcceptDragDropEditing ]

    // Those will be prevented from being set => so evtl they may be removed
    //TODO Automatically resizes the MaxScrollWidth property when inserting text
    //TODO Disables the scroll bar arrow buttons when you can't scroll in that direction any more
    //TODO Allows the editor accept file drops
    //TODO if enabled, then the ScrollBars will only show when necessary.  If you have ScrollPastEOL, then it the horizontal bar will always be there (it uses MaxLength instead)
    //TODO similar to Smart Tabs, but when you delete characters
    ////eoSpecialLineDefaultFg,    //TODO disables the foreground text color override when using the OnSpecialLineColor event
    // Indent text inserted from clipboard
    // Converts space characters to tabs and spaces
    SYNEDIT_UNIMPLEMENTED_OPTIONS = [ eoAutoSizeMaxScrollWidth , eoDisableScrollArrows , eoDropFiles , eoHideShowScrollBars , eoSmartTabDelete , eoAutoIndentOnPaste , eoSpacesToTabs ]

type

    TSynUndoRedoItemEvent = function ( Caller : TObject ; Item : TSynEditUndoItem ) : Boolean of object

    { TSynWordBreaker }

    TSynWordBreaker = class:
        private
        FIdentChars : TSynIdentChars
        FWhiteChars : TSynIdentChars
        FWordBreakChars : TSynIdentChars
        FWordChars : TSynIdentChars
        procedure SetIdentChars ( const AValue : TSynIdentChars )
        procedure SetWhiteChars ( const AValue : TSynIdentChars )
        procedure SetWordBreakChars ( const AValue : TSynIdentChars )
        public
        constructor Create
        procedure Reset

        // aX is the position between the chars (as in CaretX)
        // 1 is in front of the first char
        function IsInWord ( aLine : String ; aX : Integer ) : Boolean
        // Includes at word boundary
        function IsAtWordStart ( aLine : String ; aX : Integer ) : Boolean
        function IsAtWordEnd ( aLine : String ; aX : Integer ) : Boolean
        function NextWordStart ( aLine : String ; aX : Integer ; aIncludeCurrent : Boolean = False ) : Integer
        function NextWordEnd ( aLine : String ; aX : Integer ; aIncludeCurrent : Boolean = False ) : Integer
        function PrevWordStart ( aLine : String ; aX : Integer ; aIncludeCurrent : Boolean = False ) : Integer
        function PrevWordEnd ( aLine : String ; aX : Integer ; aIncludeCurrent : Boolean = False ) : Integer

        function NextBoundary ( aLine : String ; aX : Integer ; aIncludeCurrent : Boolean = False ) : Integer
        function PrevBoundary ( aLine : String ; aX : Integer ; aIncludeCurrent : Boolean = False ) : Integer

        property IdentChars : TSynIdentChars read FIdentChars write SetIdentChars
        property WordChars : TSynIdentChars read FWordChars
        property WordBreakChars : TSynIdentChars read FWordBreakChars write SetWordBreakChars
        property WhiteChars : TSynIdentChars read FWhiteChars write SetWhiteChars

    TLazSynSurface = class
    TSynSelectedColor = class
    TSynBookMarkOpt = class

    TSynGutterDispatchBase = class ( TPersistent ):
        protected
        procedure MouseDown ( const AnInfo : TSynEditMouseActionInfo ); virtual; abstract;
        procedure MouseUp ( const AnInfo : TSynEditMouseActionInfo ); virtual; abstract;
        procedure MouseMove ( Shift : TShiftState ; X , Y : Integer ); virtual; abstract;

    { TSynEditBase }

    TSynEditBase = class ( TCustomControl ):
        private
        FMouseOptions : TSynEditorMouseOptions
        fReadOnly : Boolean
        fHideSelection : boolean
        fBookMarkOpt : TSynBookMarkOpt
        fExtraCharSpacing : integer
        fExtraLineSpacing : integer
        procedure BookMarkOptionsChanged ( Sender : TObject )
        function IsMouseActionsStored : Boolean
        function IsMouseSelActionsStored : Boolean
        function IsMouseTextActionsStored : Boolean
        procedure SetHideSelection ( Value : boolean )
        protected
        FWordBreaker : TSynWordBreaker
        FBlockSelection : TSynEditSelection
        FScreenCaret : TSynEditScreenCaret
        FOptions : TSynEditorOptions
        FOptions2 : TSynEditorOptions2
        function GetMarkupMgr : TObject; virtual; abstract;
        function GetLines : TStrings; virtual; abstract;
        function GetCanRedo : boolean; virtual; abstract;
        function GetCanUndo : boolean; virtual; abstract;
        function GetCaretObj : TSynEditCaret; virtual; abstract;
        function GetModified : Boolean; virtual; abstract;
        function GetReadOnly : boolean; virtual;
        function GetIsBackwardSel : Boolean
        function GetHighlighterObj : TLazEditCustomHighlighter; virtual; abstract;
        function GetMarksObj : TObject; virtual; abstract;
        function GetSelText : string
        function GetSelAvail : Boolean
        function GetSelectedColor : TLazEditHighlighterAttributesModifier; virtual; abstract;
        function GetTextViewsManager : TSynTextViewsManager; virtual; abstract;
        procedure SetLines ( Value : TStrings ); virtual; abstract;
        function GetViewedTextBuffer : TSynEditStringsLinked; virtual; abstract;
        function GetFoldedTextBuffer : TObject; virtual; abstract;
        function GetTextBuffer : TSynEditStrings; virtual; abstract;
        // TLazSynSurfaceManager
        function GetPaintArea : TLazSynSurface; virtual; abstract;
        procedure SetModified ( Value : boolean ); virtual; abstract;
        procedure SetMouseOptions ( AValue : TSynEditorMouseOptions ); virtual;
        procedure SetReadOnly ( Value : boolean ); virtual;
        procedure StatusChanged ( AChanges : TSynStatusChanges ); virtual; abstract;
        procedure SetOptions ( AOptions : TSynEditorOptions ); virtual; abstract;
        procedure SetOptions2 ( AOptions2 : TSynEditorOptions2 ); virtual; abstract;
        procedure SetSelectedColor ( const aSelectedColor : TLazEditHighlighterAttributesModifier ); virtual; abstract;
        function GetCharsInWindow : Integer; virtual; abstract;
        function GetCharWidth : integer; virtual; abstract;
        function GetLeftChar : Integer; virtual; abstract;
        function GetLineHeight : integer; virtual; abstract;
        function GetLinesInWindow : Integer; virtual; abstract;
        function GetTopLine : Integer; virtual; abstract;
        function GetBottomLine : Integer; virtual; abstract;
        function GetPartialBottomLine : Integer; virtual; abstract;
        procedure SetLeftChar ( Value : Integer ); virtual; abstract;
        procedure SetTopLine ( Value : Integer ); virtual; abstract;
        function GetBlockBegin : TPoint; virtual; abstract;
        function GetBlockEnd : TPoint; virtual; abstract;
        function GetSelEnd : Integer; virtual; abstract;
        function GetSelStart : Integer; virtual; abstract;
        procedure SetBlockBegin ( Value : TPoint ); virtual; abstract;
        procedure SetBlockEnd ( Value : TPoint ); virtual; abstract;
        procedure SetSelEnd ( const Value : Integer ); virtual; abstract;
        procedure SetSelStart ( const Value : Integer ); virtual; abstract;
        procedure SetSelTextExternal ( const Value : string ); virtual; abstract;
        procedure CallGutterMouseDown ( AGutter : TSynGutterDispatchBase ; const AnInfo : TSynEditMouseActionInfo )
        procedure CallGutterMouseUp ( AGutter : TSynGutterDispatchBase ; const AnInfo : TSynEditMouseActionInfo )
        procedure CallGutterMouseMove ( AGutter : TSynGutterDispatchBase ; Shift : TShiftState ; X , Y : Integer )

        function GetMouseActions : TSynEditMouseActions; virtual; abstract;
        function GetMouseSelActions : TSynEditMouseActions; virtual; abstract;
        function GetMouseTextActions : TSynEditMouseActions; virtual; abstract;
        procedure SetMouseActions ( const AValue : TSynEditMouseActions ); virtual; abstract;
        procedure SetMouseSelActions ( const AValue : TSynEditMouseActions ); virtual; abstract;
        procedure SetMouseTextActions ( AValue : TSynEditMouseActions ); virtual; abstract;
        procedure SetExtraCharSpacing ( const AValue : integer ); virtual;
        procedure SetExtraLineSpacing ( const AValue : integer ); virtual;
        function GetCaretX : Integer; virtual; abstract;
        function GetCaretY : Integer; virtual; abstract;
        function GetCaretXY : TPoint; virtual; abstract;
        procedure SetCaretX ( const Value : Integer ); virtual; abstract;
        procedure SetCaretY ( const Value : Integer ); virtual; abstract;
        procedure SetCaretXY ( Value : TPoint ); virtual; abstract;
        function GetLogicalCaretXY : TPoint; virtual; abstract;
        procedure SetLogicalCaretXY ( const NewLogCaretXY : TPoint ); virtual; abstract;
        property MarkupMgr : TObject read GetMarkupMgr
        property FoldedTextBuffer : TObject read GetFoldedTextBuffer
        // TSynEditFoldedView
        property ViewedTextBuffer : TSynEditStringsLinked read GetViewedTextBuffer
        // As viewed internally (with uncommited spaces / TODO: expanded tabs, folds). This may change, use with care
        property TextBuffer : TSynEditStrings read GetTextBuffer
        // (TSynEditStringList) No uncommited (trailing/trimmable) spaces
        property WordBreaker : TSynWordBreaker read FWordBreaker
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        function FindGutterFromGutterPartList ( const APartList : TObject ) : TObject; virtual; abstract;
        public
        // Caret
        function CaretXPix : Integer; virtual; abstract;
        function CaretYPix : Integer; virtual; abstract;
        function ScreenRowToRow ( ScreenRow : integer ; LimitToLines : Boolean = True ) : integer; virtual; abstract; deprecated 'use ScreenXYToTextXY';
        (* ScreenXY:
       First visible (scrolled in) screen line is 1
       First column is 1 => column does not take scrolling into account
    *)
        function RowToScreenRow ( PhysicalRow : integer ) : integer; virtual; abstract; deprecated 'use TextXYToScreenXY';
        function ScreenXYToTextXY ( AScreenXY : TPhysScreenPoint ; LimitToLines : Boolean = True ) : TPhysPoint; virtual; abstract;
        function TextXYToScreenXY ( APhysTextXY : TPhysPoint ) : TPhysScreenPoint; virtual; abstract;
        procedure GetWordBoundsAtRowCol ( const XY : TPoint ; out StartX , EndX : integer ); virtual; abstract;
        // Cursor
        function GetWordAtRowCol ( XY : TPoint ) : string; virtual; abstract;
        procedure UpdateCursorOverride; virtual; abstract;
        public
        // Undo Redo
        procedure BeginUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( ACaller : String = '' ) {$ENDIF}; virtual; abstract;
        procedure BeginUpdate ( WithUndoBlock : Boolean = True ); virtual; abstract;
        procedure EndUndoBlock {$IFDEF SynUndoDebugBeginEnd} ( ACaller : String = '' ) {$ENDIF}; virtual; abstract;
        procedure EndUpdate; virtual; abstract;
        procedure ClearUndo; virtual; abstract;
        procedure Redo; virtual; abstract;
        procedure Undo; virtual; abstract;
        property CanRedo : boolean read GetCanRedo
        property CanUndo : boolean read GetCanUndo
        public
        // matching brackets
        procedure FindMatchingBracket; virtual; abstract;
        // Returns Physical
        function FindMatchingBracket ( PhysStartBracket : TPoint ; StartIncludeNeighborChars , MoveCaret , SelectBrackets , OnlyVisible : Boolean ) : TPoint; virtual; abstract;
        // Returns Logical
        function FindMatchingBracketLogical ( LogicalStartBracket : TPoint ; StartIncludeNeighborChars , MoveCaret , SelectBrackets , OnlyVisible : Boolean ) : TPoint; virtual; abstract;
        // Returns Logical
        function FindMatchingBracketLogical ( var LogicalStartBracket : TLogTokenPos ; SearchSide : TLazEditBracketSearchDirection ; MoveCaret : Boolean = False ; SelectBrackets : Boolean = False ; OnlyVisible : Boolean = False ) : TLogTokenPos; virtual; abstract;
        public
        // handlers
        procedure RegisterCommandHandler ( AHandlerProc : THookedCommandEvent ; AHandlerData : pointer ; AFlags : THookedCommandFlags = [ hcfPreExec , hcfPostExec ] ); virtual; abstract;
        procedure UnregisterCommandHandler ( AHandlerProc : THookedCommandEvent ); virtual; abstract;
        procedure RegisterMouseActionSearchHandler ( AHandlerProc : TSynEditMouseActionSearchProc ); virtual; abstract;
        procedure UnregisterMouseActionSearchHandler ( AHandlerProc : TSynEditMouseActionSearchProc ); virtual; abstract;
        procedure RegisterMouseActionExecHandler ( AHandlerProc : TSynEditMouseActionExecProc ); virtual; abstract;
        procedure UnregisterMouseActionExecHandler ( AHandlerProc : TSynEditMouseActionExecProc ); virtual; abstract;
        procedure RegisterMouseLastCaretHandler ( AHandlerProc : TSynMouseLastCaretEvent ); virtual; abstract;
        procedure UnregisterMouseLastCaretHandler ( AHandlerProc : TSynMouseLastCaretEvent ); virtual; abstract;
        procedure RegisterKeyTranslationHandler ( AHandlerProc : THookedKeyTranslationEvent ); virtual; abstract;
        procedure UnRegisterKeyTranslationHandler ( AHandlerProc : THookedKeyTranslationEvent ); virtual; abstract;
        procedure RegisterUndoRedoItemHandler ( AHandlerProc : TSynUndoRedoItemEvent ); virtual; abstract;
        procedure UnRegisterUndoRedoItemHandler ( AHandlerProc : TSynUndoRedoItemEvent ); virtual; abstract;
        procedure RegisterStatusChangedHandler ( AStatusChangeProc : TStatusChangeEvent ; AChanges : TSynStatusChanges ); virtual; abstract;
        procedure UnRegisterStatusChangedHandler ( AStatusChangeProc : TStatusChangeEvent ); virtual; abstract;
        procedure RegisterBeforeMouseDownHandler ( AHandlerProc : TMouseEvent ); virtual; abstract;
        procedure UnregisterBeforeMouseDownHandler ( AHandlerProc : TMouseEvent ); virtual; abstract;
        procedure RegisterQueryMouseCursorHandler ( AHandlerProc : TSynQueryMouseCursorEvent ); virtual; abstract;
        procedure UnregisterQueryMouseCursorHandler ( AHandlerProc : TSynQueryMouseCursorEvent ); virtual; abstract;
        procedure RegisterBeforeKeyDownHandler ( AHandlerProc : TKeyEvent ); virtual; abstract;
        procedure UnregisterBeforeKeyDownHandler ( AHandlerProc : TKeyEvent ); virtual; abstract;
        procedure RegisterBeforeKeyUpHandler ( AHandlerProc : TKeyEvent ); virtual; abstract;
        procedure UnregisterBeforeKeyUpHandler ( AHandlerProc : TKeyEvent ); virtual; abstract;
        procedure RegisterBeforeKeyPressHandler ( AHandlerProc : TKeyPressEvent ); virtual; abstract;
        procedure UnregisterBeforeKeyPressHandler ( AHandlerProc : TKeyPressEvent ); virtual; abstract;
        procedure RegisterBeforeUtf8KeyPressHandler ( AHandlerProc : TUTF8KeyPressEvent ); virtual; abstract;
        procedure UnregisterBeforeUtf8KeyPressHandler ( AHandlerProc : TUTF8KeyPressEvent ); virtual; abstract;
        procedure RegisterPaintEventHandler ( APaintEventProc : TSynPaintEventProc ; AnEvents : TSynPaintEvents ); virtual; abstract;
        procedure UnRegisterPaintEventHandler ( APaintEventProc : TSynPaintEventProc ); virtual; abstract;
        procedure RegisterScrollEventHandler ( AScrollEventProc : TSynScrollEventProc ; AnEvents : TSynScrollEvents ); virtual; abstract;
        procedure UnRegisterScrollEventHandler ( AScrollEventProc : TSynScrollEventProc ); virtual; abstract;
        public
        // invalidate lines
        function IsLinkable ( Y , X1 , X2 : Integer ) : Boolean; virtual; abstract;
        procedure InvalidateGutter; virtual; abstract;
        procedure InvalidateLine ( Line : integer ); virtual; abstract;
        // Currently invalidates full line => that may change
        procedure InvalidateGutterLines ( FirstLine , LastLine : integer ); virtual; abstract;
        // text / lines
        procedure InvalidateLines ( FirstLine , LastLine : integer ); virtual; abstract;
        function GetLineState ( ALine : Integer ) : TSynLineState; virtual; abstract;
        public
        // Byte to Char
        function LogicalToPhysicalPos ( const p : TPoint ) : TPoint; virtual; abstract;
        // Char to Byte
        function LogicalToPhysicalCol ( const Line : String ; Index , LogicalPos : integer ) : integer; virtual; abstract;
        function PhysicalToLogicalPos ( const p : TPoint ) : TPoint; virtual; abstract;
        function PhysicalToLogicalCol ( const Line : string ; Index , PhysicalPos : integer ) : integer; virtual; abstract;
        function PhysicalLineLength ( Line : String ; Index : integer ) : integer; virtual; abstract;
        public
        property BookMarkOptions : TSynBookMarkOpt read fBookMarkOpt write fBookMarkOpt
        // ToDo: check "write fBookMarkOpt"
        property ExtraCharSpacing : integer read fExtraCharSpacing write SetExtraCharSpacing default 0
        property ExtraLineSpacing : integer read fExtraLineSpacing write SetExtraLineSpacing default 0
        property Lines : TStrings read GetLines write SetLines
        // See SYNEDIT_UNIMPLEMENTED_OPTIONS for deprecated Values
        property Options : TSynEditorOptions read FOptions write SetOptions default SYNEDIT_DEFAULT_OPTIONS
        property Options2 : TSynEditorOptions2 read FOptions2 write SetOptions2 default SYNEDIT_DEFAULT_OPTIONS2
        property ReadOnly : Boolean read GetReadOnly write SetReadOnly default FALSE
        property Modified : Boolean read GetModified write SetModified

        property CaretX : Integer read GetCaretX write SetCaretX
        property CaretY : Integer read GetCaretY write SetCaretY
        property CaretXY : TPoint read GetCaretXY write SetCaretXY
        // screen position
        property LogicalCaretXY : TPoint read GetLogicalCaretXY write SetLogicalCaretXY

        property CharsInWindow : Integer read GetCharsInWindow
        property CharWidth : integer read GetCharWidth
        property LeftChar : Integer read GetLeftChar write SetLeftChar
        property LineHeight : integer read GetLineHeight
        property LinesInWindow : Integer read GetLinesInWindow
        // Excludes partially visible last line
        property TopLine : Integer read GetTopLine write SetTopLine
        property BottomLine : Integer read GetBottomLine
        // Fully visible bottomline
        property PartialBottomLine : Integer read GetPartialBottomLine
        // Partly visible bottomline

        property BlockBegin : TPoint read GetBlockBegin write SetBlockBegin
        // Set Blockbegin. For none persistent also sets Blockend. Setting Caret may undo this and should be done before setting block
        property BlockEnd : TPoint read GetBlockEnd write SetBlockEnd
        property SelStart : Integer read GetSelStart write SetSelStart
        // 1-based byte pos of first selected char
        property SelEnd : Integer read GetSelEnd write SetSelEnd
        // 1-based byte pos of first char after selction end
        property IsBackwardSel : Boolean read GetIsBackwardSel
        property SelText : string read GetSelText write SetSelTextExternal

        property MouseActions : TSynEditMouseActions read GetMouseActions write SetMouseActions stored IsMouseActionsStored
        // Mouseactions, if mouse is over selection => fallback to normal
        property MouseSelActions : TSynEditMouseActions read GetMouseSelActions write SetMouseSelActions stored IsMouseSelActionsStored
        property MouseTextActions : TSynEditMouseActions read GetMouseTextActions write SetMouseTextActions stored IsMouseTextActionsStored
        property MouseOptions : TSynEditorMouseOptions read FMouseOptions write SetMouseOptions default SYNEDIT_DEFAULT_MOUSE_OPTIONS

        property TextViewsManager : TSynTextViewsManager read GetTextViewsManager
        experimental
        // Only use to Add/remove views

        property SelectedColor : TLazEditHighlighterAttributesModifier read GetSelectedColor write SetSelectedColor
        property SelAvail : Boolean read GetSelAvail
        property HideSelection : boolean read fHideSelection write SetHideSelection default false

        property Highlighter : TLazEditCustomHighlighter read GetHighlighterObj
        property Marks : TObject read GetMarksObj

    { TSynEditFriend }
    // TODO: Redesign

    TSynEditFriend = class ( TComponent ):
        private
        FFriendEdit : TSynEditBase
        function GetCaretObj : TSynEditCaret
        function GetFoldedTextBuffer : TObject
        function GetIsRedoing : Boolean
        function GetIsUndoing : Boolean
        function GetMarkupMgr : TObject
        function GetPaintArea : TLazSynSurface
        // TLazSynSurfaceManager
        function GetScreenCaret : TSynEditScreenCaret
        function GetSelectionObj : TSynEditSelection
        function GetTextBuffer : TSynEditStrings
        function GetViewedTextBuffer : TSynEditStringsLinked
        function GetWordBreaker : TSynWordBreaker
        protected
        property FriendEdit : TSynEditBase read FFriendEdit write FFriendEdit
        property FoldedTextBuffer : TObject read GetFoldedTextBuffer
        // TSynEditFoldedView
        property ViewedTextBuffer : TSynEditStringsLinked read GetViewedTextBuffer
        // As viewed internally (with uncommited spaces / TODO: expanded tabs, folds). This may change, use with care
        property TextBuffer : TSynEditStrings read GetTextBuffer
        // (TSynEditStringList)
        property CaretObj : TSynEditCaret read GetCaretObj
        property ScreenCaret : TSynEditScreenCaret read GetScreenCaret
        // TODO: should not be exposed
        property SelectionObj : TSynEditSelection read GetSelectionObj
        property PaintArea : TLazSynSurface read GetPaintArea
        // TLazSynSurfaceManager
        property MarkupMgr : TObject read GetMarkupMgr
        property IsUndoing : Boolean read GetIsUndoing
        property IsRedoing : Boolean read GetIsRedoing
        property WordBreaker : TSynWordBreaker read GetWordBreaker

    TSynObjectListItem = class

    { TSynObjectList }

    TSynObjectList = class ( TComponent ):
        private
        FList : TList
        FOnChange : TNotifyEvent
        FOwner : TComponent
        FSorted : Boolean
        function GetBasePart ( Index : Integer ) : TSynObjectListItem
        procedure PutBasePart ( Index : Integer ; const AValue : TSynObjectListItem )
        procedure SetSorted ( const AValue : Boolean )
        protected
        function GetChildOwner : TComponent; override;
        procedure GetChildren ( Proc : TGetChildProc ; Root : TComponent ); override;
        procedure SetChildOrder ( Child : TComponent ; Order : Integer ); override;
        procedure RegisterItem ( AnItem : TSynObjectListItem ); virtual;
        procedure DoChange ( Sender : TObject ); virtual;
        property List : TList read FList
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        procedure Assign ( Source : TPersistent ); override;
        Function Add ( AnItem : TSynObjectListItem ) : Integer
        Procedure Delete ( Index : Integer )
        Procedure Clear
        Function Count : Integer
        Function IndexOf ( AnItem : TSynObjectListItem ) : Integer
        Procedure Move ( AOld , ANew : Integer )
        procedure Sort
        property Sorted : Boolean read FSorted write SetSorted
        property Owner : TComponent read FOwner
        property BaseItems [ Index : Integer ] : TSynObjectListItem read GetBasePart write PutBasePart
        default
        property OnChange : TNotifyEvent read FOnChange write FOnChange

    { TSynObjectListItem }

    TSynObjectListItem = class ( TSynEditFriend ):
        private
        FOwner : TSynObjectList
        function GetIndex : Integer
        procedure SetIndex ( AValue : Integer )
        protected
        function Compare ( Other : TSynObjectListItem ) : Integer; virtual;
        function GetDisplayName : String; virtual;
        property Owner : TSynObjectList read FOwner
        // Use Init to setup things that are needed before Owner.RegisterItem (bur require Owner to be set)
        procedure Init; virtual;
        public
        constructor Create ( AOwner : TComponent ); override;
        destructor Destroy; override;
        property Index : Integer read GetIndex write SetIndex
        property DisplayName : String read GetDisplayName
        // for child order in stream reading
        function GetParentComponent : TComponent; override;

    TSynObjectListItemClass = class of TSynObjectListItem

    TLazSynDisplayTokenBound = TLazEditDisplayTokenBound

    { TSynSelectedColor }

    TSynSelectedColor = class ( TLazEditHighlighterAttributesModifier ):
        protected
        procedure Init; override;

    TSynSelectedColorAlphaEntry = record:
        Color : TColor
        Alpha : Integer
        Priority : Integer

    TSynSelectedColorMergeInfo = record:
        BaseColor : TColor
        BasePriority : Integer
        AlphaCount : Integer
        AlphaStack : Array of TSynSelectedColorAlphaEntry

    TSynSelectedColorEnum = ( sscBack , sscFore , sscFrameLeft , sscFrameRight , sscFrameTop , sscFrameBottom )

    { TSynSelectedColorMergeResult }
    TSynSelectedColorMergeResult = TLazEditTextAttributeMergeResult deprecated 'Use TLazEditTextAttributeMergeResult // To be removed in 5.99'

    { TLazSynSurface }

    TLazSynSurface = class:
        private
        FBounds : TRect
        FBoundsChangeList : TMethodList
        FDisplayView : TLazSynDisplayView
        FOwner : TSynEditBase
        function GetHandle : HWND
        procedure SetDisplayView ( AValue : TLazSynDisplayView )
        protected
        procedure BoundsChanged; virtual;
        procedure DoPaint ( ACanvas : TCanvas ; AClip : TRect ); virtual; abstract;
        procedure DoDisplayViewChanged; virtual;
        property Handle : HWND read GetHandle
        property Owner : TSynEditBase read FOwner
        public
        constructor Create ( AOwner : TSynEditBase )
        destructor Destroy; override;
        procedure Assign ( Src : TLazSynSurface ); virtual;
        procedure AddBoundsChangeHandler ( AHandler : TNotifyEvent )
        procedure RemoveBoundsChangeHandler ( AHandler : TNotifyEvent )

        procedure Paint ( ACanvas : TCanvas ; AClip : TRect )
        procedure InvalidateLines ( FirstTextLine , LastTextLine : TLineIdx ; AScreenLineOffset : Integer = 0 ); virtual;
        procedure SetBounds ( ATop , ALeft , ABottom , ARight : Integer )

        property Left : Integer read FBounds . Left
        property Top : Integer read FBounds . Top
        property Right : Integer read FBounds . Right
        property Bottom : integer read FBounds . Bottom
        property Bounds : TRect read FBounds

        property DisplayView : TLazSynDisplayView read FDisplayView write SetDisplayView

    { TSynBookMarkOpt }

    TSynBookMarkOpt = class ( TPersistent ):
        private
        fBookmarkImages : TCustomImageList
        fDrawBookmarksFirst : boolean
        //mh 2000-10-12
        fEnableKeys : Boolean
        fGlyphsVisible : Boolean
        fLeftMargin : Integer
        fOwner : TComponent
        fXoffset : integer
        fOnChange : TNotifyEvent
        procedure SetBookmarkImages ( const Value : TCustomImageList )
        procedure SetDrawBookmarksFirst ( Value : boolean )
        //mh 2000-10-12
        procedure SetGlyphsVisible ( Value : Boolean )
        procedure SetLeftMargin ( Value : Integer )
        procedure SetXOffset ( Value : integer )
        public
        constructor Create ( AOwner : TComponent )
        published
        property BookmarkImages : TCustomImageList read fBookmarkImages write SetBookmarkImages
        //mh 2000-10-12
        property DrawBookmarksFirst : boolean read fDrawBookmarksFirst write SetDrawBookmarksFirst default True
        property EnableKeys : Boolean read fEnableKeys write fEnableKeys default True
        property GlyphsVisible : Boolean read fGlyphsVisible write SetGlyphsVisible default True
        property LeftMargin : Integer read fLeftMargin write SetLeftMargin default 2
        property Xoffset : integer read fXoffset write SetXOffset default 12
        property OnChange : TNotifyEvent read fOnChange write fOnChange

    { TSynInternalImage }

    TSynInternalImage = class ( TObject ):
        public
        constructor Create ( const AName : string ; Count : integer )
        destructor Destroy; override;
        procedure DrawMark ( ACanvas : TCanvas ; Number , X , Y , LineHeight : integer )

    { TSynEditSearchCustom }

    TSynEditSearchCustom = class ( TComponent ):
        protected
        function GetPattern : string; virtual; abstract;
        procedure SetPattern ( const Value : string ); virtual; abstract;
        function GetLength ( aIndex : integer ) : integer; virtual; abstract;
        function GetResult ( aIndex : integer ) : integer; virtual; abstract;
        function GetResultCount : integer; virtual; abstract;
        procedure SetOptions ( const Value : TSynSearchOptions ); virtual; abstract;
        public
        function FindAll ( const NewText : string ) : integer; virtual; abstract;
        property Pattern : string read GetPattern write SetPattern
        property ResultCount : integer read GetResultCount
        property Results [ aIndex : integer ] : integer read GetResult
        property Lengths [ aIndex : integer ] : integer read GetLength
        property Options : TSynSearchOptions write SetOptions

    {$IFDEF FPC_REQUIRES_PROPER_ALIGNMENT}
    TSynClipboardStreamTag = type integer
    {$ELSE }
    TSynClipboardStreamTag = type word
    {$ENDIF}

    { TSynClipboardStream }

    TSynClipboardStream = class:
        private
        FMemStream : TMemoryStream
        FText : String
        FTextP : PChar
        FIsPlainText : Boolean
        FColumnModeFlag : Boolean

        function GetMemory : Pointer
        function GetSize : LongInt
        function GetSelectionMode : TSynSelectionMode
        procedure SetSelectionMode ( const AValue : TSynSelectionMode )
        procedure SetInternalText ( const AValue : String )
        procedure SetText ( const AValue : String )
        public
        constructor Create
        destructor Destroy; override;
        class function ClipboardFormatId : TClipboardFormat
        class function ClipboardFormatMSDEVColumnSelect : TClipboardFormat
        class function ClipboardFormatBorlandIDEBlockType : TClipboardFormat

        function CanReadFromClipboard ( AClipboard : TClipboard ) : Boolean
        function ReadFromClipboard ( AClipboard : TClipboard ) : Boolean
        function WriteToClipboard ( AClipboard : TClipboard ) : Boolean

        procedure Clear

        function HasTag ( ATag : TSynClipboardStreamTag ) : Boolean
        function GetTagPointer ( ATag : TSynClipboardStreamTag ) : Pointer
        function GetTagLen ( ATag : TSynClipboardStreamTag ) : Integer
        // No check for duplicates
        Procedure AddTag ( ATag : TSynClipboardStreamTag ; Location : Pointer ; Len : Integer )
        property IsPlainText : Boolean read FIsPlainText

        // Currently Each method (or each method of a pair) must be assigned only ONCE
        property TextP : PChar read FTextP
        property Text : String write SetText
        property InternalText : String write SetInternalText

        property SelectionMode : TSynSelectionMode read GetSelectionMode write SetSelectionMode

        property Memory : Pointer read GetMemory
        property Size : LongInt read GetSize

    { TSynMethodList }

    TSynMethodList = Class ( TMethodList ):
        private
        function IndexToObjectIndex ( const AnObject : TObject ; AnIndex : Integer ) : integer
        function GetObjectItems ( AnObject : TObject ; Index : integer ) : TMethod
        procedure SetObjectItems ( AnObject : TObject ; Index : integer ; const AValue : TMethod )
        public
        function CountByObject ( const AnObject : TObject ) : integer
        procedure DeleteByObject ( const AnObject : TObject ; Index : integer )
        procedure AddCopyFrom ( AList : TSynMethodList ; AOwner : TObject = nil )
        public
        property ItemsByObject [ AnObject : TObject ; Index : integer ] : TMethod read GetObjectItems write SetObjectItems
        default

    TSynFilteredMethodListEntry = record:
        FHandler : TMethod
        FFilter : LongInt

    { TSynFilteredMethodList }

    TSynFilteredMethodList = Class:
        private
        FCount : Integer
        protected
        FItems : Array of TSynFilteredMethodListEntry
        function IndexOf ( AHandler : TMethod ) : Integer
        function IndexOf ( AHandler : TMethod ; AFilter : LongInt ) : Integer
        function NextDownIndex ( var Index : integer ) : boolean
        function NextDownIndexNumFilter ( var Index : integer ; AFilter : LongInt ) : boolean
        function NextDownIndexBitFilter ( var Index : integer ; AFilter : LongInt ) : boolean
        procedure Delete ( AIndex : Integer )
        public
        constructor Create
        procedure AddNumFilter ( AHandler : TMethod ; AFilter : LongInt )
        // Separate entries for same method with diff filter
        procedure AddBitFilter ( AHandler : TMethod ; AFilter : LongInt )
        // Filter is bitmask
        procedure Remove ( AHandler : TMethod )
        procedure Remove ( AHandler : TMethod ; AFilter : LongInt )
        procedure CallNotifyEventsNumFilter ( Sender : TObject ; AFilter : LongInt )
        procedure CallNotifyEventsBitFilter ( Sender : TObject ; AFilter : LongInt )
        // filter is Bitmask
        property Count : Integer read FCount

const
    synClipTagText = TSynClipboardStreamTag ( 1 )
    synClipTagExtText = TSynClipboardStreamTag ( 2 )
    synClipTagMode = TSynClipboardStreamTag ( 3 )
    synClipTagFold = TSynClipboardStreamTag ( 4 )

type

    TReplacedChildSite = ( rplcLeft , rplcRight )

    { TSynSizedDifferentialAVLNode }

    TSynSizedDifferentialAVLNode = Class:
        private
        procedure SetLeftSizeSum ( AValue : Integer )
        protected
        (* AVL Tree structure *)
        FParent , FLeft , FRight : TSynSizedDifferentialAVLNode
        (* AVL Links *)
        FBalance : shortint
        (* AVL Balance *)

        (* Position:  stores difference to parent value
    *)
        FPositionOffset : Integer

        (* Size:  Each node can have a Size, or similar value.
              LeftSizeSum is the Sum of all sizes on the Left. This allows one to quickly
              calculate the sum of all preceding nodes together
    *)
        FSize : Integer
        FLeftSizeSum : Integer

        property LeftSizeSum : Integer read FLeftSizeSum write SetLeftSizeSum
        {$IFDEF SynDebug}
        function Debug : String; virtual; {$ENDIF}
        public
        function TreeDepth : integer
        (* longest WAY down. Only one node => 1! *)

        procedure SetLeftChild ( ANode : TSynSizedDifferentialAVLNode ); overload; inline;
        procedure SetLeftChild ( ANode : TSynSizedDifferentialAVLNode ; anAdjustChildPosOffset : Integer ); overload; inline;
        procedure SetLeftChild ( ANode : TSynSizedDifferentialAVLNode ; anAdjustChildPosOffset , aLeftSizeSum : Integer ); overload; inline;
        procedure SetRightChild ( ANode : TSynSizedDifferentialAVLNode ); overload; inline;
        procedure SetRightChild ( ANode : TSynSizedDifferentialAVLNode ; anAdjustChildPosOffset : Integer ); overload; inline;
        function ReplaceChild ( OldNode , ANode : TSynSizedDifferentialAVLNode ) : TReplacedChildSite; overload; inline;
        function ReplaceChild ( OldNode , ANode : TSynSizedDifferentialAVLNode ; anAdjustChildPosOffset : Integer ) : TReplacedChildSite; overload; inline;
        procedure AdjustLeftCount ( AValue : Integer )
        procedure AdjustParentLeftCount ( AValue : Integer )
        procedure AdjustPosition ( AValue : Integer )
        // Must not change order with prev/next node

        function Precessor : TSynSizedDifferentialAVLNode
        function Successor : TSynSizedDifferentialAVLNode
        function Precessor ( var aStartPosition , aSizesBeforeSum : Integer ) : TSynSizedDifferentialAVLNode
        function Successor ( var aStartPosition , aSizesBeforeSum : Integer ) : TSynSizedDifferentialAVLNode

        function GetSizesBeforeSum : Integer
        function GetPosition : Integer

    TSynSizedDiffAVLFindMode = ( afmNil , afmCreate , afmPrev , afmNext )

    { TSynSizedDifferentialAVLTree }

    TSynSizedDifferentialAVLTree = class:
        protected
        FRoot : TSynSizedDifferentialAVLNode
        FRootOffset : Integer
        // Always 0, unless subclassed with nested trees

        // SetRoot, does not obbey fRootOffset => use SetRoot(node, -fRootOffset)
        procedure SetRoot ( ANode : TSynSizedDifferentialAVLNode ); virtual; overload;
        procedure SetRoot ( ANode : TSynSizedDifferentialAVLNode ; anAdjustChildPosOffset : Integer ); virtual; overload;
        procedure ReplaceInParentOrRoot ( ANode , AReplacementNode : TSynSizedDifferentialAVLNode ; anAdjustChildPosOffset : Integer ); inline;
        procedure DisposeNode ( var ANode : TSynSizedDifferentialAVLNode ); virtual;
        function InsertNode ( ANode : TSynSizedDifferentialAVLNode ) : Integer
        // returns FoldedBefore // ANode may not have children
        procedure RemoveNode ( ANode : TSynSizedDifferentialAVLNode )
        // Does not Free
        procedure BalanceAfterInsert ( ANode : TSynSizedDifferentialAVLNode )
        procedure BalanceAfterDelete ( ANode : TSynSizedDifferentialAVLNode )

        function CreateNode ( APosition : Integer ) : TSynSizedDifferentialAVLNode; virtual;
        public
        constructor Create
        destructor Destroy; override;
        {$IFDEF SynDebug}
        procedure Debug
        {$ENDIF}

        procedure Clear; virtual;
        function First : TSynSizedDifferentialAVLNode
        function Last : TSynSizedDifferentialAVLNode
        function First ( out aStartPosition , aSizesBeforeSum : Integer ) : TSynSizedDifferentialAVLNode
        function Last ( out aStartPosition , aSizesBeforeSum : Integer ) : TSynSizedDifferentialAVLNode

        function FindNodeAtLeftSize ( ALeftSum : INteger ; out aStartPosition , aSizesBeforeSum : Integer ) : TSynSizedDifferentialAVLNode
        function FindNodeAtPosition ( APosition : INteger ; AMode : TSynSizedDiffAVLFindMode ; out aStartPosition , aSizesBeforeSum : Integer ) : TSynSizedDifferentialAVLNode
        procedure AdjustForLinesInserted ( AStartLine , ALineCount : Integer )
        procedure AdjustForLinesDeleted ( AStartLine , ALineCount : Integer )

    { TGenericSynSizedDifferentialAVLNode }

    generic TGenericSynSizedDifferentialAVLNode < T : class > = class ( TSynSizedDifferentialAVLNode ):
        protected
        function Left : T; inline;
        function Parent : T; inline;
        function Right : T; inline;
        public
        function Precessor : T; reintroduce; inline;
        function Successor : T; reintroduce; inline;
        function Precessor ( var aStartPosition , aSizesBeforeSum : Integer ) : T; reintroduce; inline;
        function Successor ( var aStartPosition , aSizesBeforeSum : Integer ) : T; reintroduce; inline;

    { TGenericSynSizedDifferentialAVLNodeHolder }

    generic TGenericSynSizedDifferentialAVLNodeHolder < NODE_T : TSynSizedDifferentialAVLNode > = record:
        private
        _FData : NODE_T
        _FStartLine : Integer
        _FLeftSizeSum : Integer
        public
        property Page : NODE_T read _FData
        property StartLine : Integer read _FStartLine
        property LeftSizeSum : Integer read _FLeftSizeSum
        public
        procedure Init ( aData : NODE_T ; aStartLine , aLeftSum : Integer ); inline;
        procedure DisposeNode ( ATree : TSynSizedDifferentialAVLTree )
        procedure ClearData; inline;
        procedure _ChangeStartLine ( aStartLine : Integer ); inline;
        function Next : TGenericSynSizedDifferentialAVLNodeHolder
        function Prev : TGenericSynSizedDifferentialAVLNodeHolder

    { TGenericSynSizedDifferentialAVLTree }

    generic TGenericSynSizedDifferentialAVLTree < HOLDER_T ; NODE_T : TSynSizedDifferentialAVLNode > = class ( TSynSizedDifferentialAVLTree ):
        function FirstPage : HOLDER_T
        function LastPage : HOLDER_T

implementation

{ TSynEditBase }

constructor TSynEditBase . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )

    FMouseOptions := SYNEDIT_DEFAULT_MOUSE_OPTIONS
    fBookMarkOpt := TSynBookMarkOpt . Create ( Self )
    fBookMarkOpt . OnChange := @ BookMarkOptionsChanged

procedure TSynEditBase . BookMarkOptionsChanged ( Sender : TObject ):
    InvalidateGutter

function TSynEditBase . IsMouseActionsStored : Boolean:
    Result := MouseActions . IsModified

function TSynEditBase . IsMouseSelActionsStored : Boolean:
    Result := MouseSelActions . IsModified

function TSynEditBase . IsMouseTextActionsStored : Boolean:
    Result := MouseTextActions . IsModified

destructor TSynEditBase . Destroy:
    FreeAndNil ( fBookMarkOpt )

    inherited Destroy

function TSynEditBase . GetReadOnly : boolean:
    Result := fReadOnly

function TSynEditBase . GetSelAvail : Boolean:
    Result := FBlockSelection . SelAvail

function TSynEditBase . GetIsBackwardSel : Boolean:
    Result := FBlockSelection . SelAvail and FBlockSelection . IsBackwardSel

function TSynEditBase . GetSelText : string:
    Result := FBlockSelection . SelText

procedure TSynEditBase . SetExtraCharSpacing ( const AValue : integer ):
    fExtraCharSpacing := AValue

procedure TSynEditBase . SetExtraLineSpacing ( const AValue : integer ):
    fExtraLineSpacing := AValue

procedure TSynEditBase . SetHideSelection ( Value : boolean ):
    if fHideSelection <> Value then:
        FHideSelection := Value
        Invalidate

procedure TSynEditBase . SetMouseOptions ( AValue : TSynEditorMouseOptions ):
    if FMouseOptions = AValue then:
        Exit
    FMouseOptions := AValue

procedure TSynEditBase . SetReadOnly ( Value : boolean ):
    if fReadOnly <> Value then:
        fReadOnly := Value
        StatusChanged ( [ scReadOnly ] )

procedure TSynEditBase . CallGutterMouseDown ( AGutter : TSynGutterDispatchBase ; const AnInfo : TSynEditMouseActionInfo ):
    AGutter . MouseDown ( AnInfo )

procedure TSynEditBase . CallGutterMouseUp ( AGutter : TSynGutterDispatchBase ; const AnInfo : TSynEditMouseActionInfo ):
    AGutter . MouseUp ( AnInfo )

procedure TSynEditBase . CallGutterMouseMove ( AGutter : TSynGutterDispatchBase ; Shift : TShiftState ; X , Y : Integer ):
    AGutter . MouseMove ( Shift , X , Y )

{ TSynEditFriend }

function TSynEditFriend . GetViewedTextBuffer : TSynEditStringsLinked:
    Result := FFriendEdit . ViewedTextBuffer

function TSynEditFriend . GetWordBreaker : TSynWordBreaker:
    Result := FFriendEdit . WordBreaker

function TSynEditFriend . GetMarkupMgr : TObject:
    Result := FFriendEdit . MarkupMgr

function TSynEditFriend . GetPaintArea : TLazSynSurface:
    Result := FFriendEdit . GetPaintArea

function TSynEditFriend . GetScreenCaret : TSynEditScreenCaret:
    Result := FFriendEdit . FScreenCaret

function TSynEditFriend . GetSelectionObj : TSynEditSelection:
    Result := FFriendEdit . FBlockSelection

function TSynEditFriend . GetTextBuffer : TSynEditStrings:
    Result := FFriendEdit . TextBuffer

function TSynEditFriend . GetIsRedoing : Boolean:
    Result := FFriendEdit . ViewedTextBuffer . IsRedoing

function TSynEditFriend . GetCaretObj : TSynEditCaret:
    Result := FFriendEdit . GetCaretObj

function TSynEditFriend . GetFoldedTextBuffer : TObject:
    Result := FFriendEdit . FoldedTextBuffer

function TSynEditFriend . GetIsUndoing : Boolean:
    Result := FFriendEdit . ViewedTextBuffer . IsUndoing

{ TSynSelectedColor }

procedure TSynSelectedColor . Init:
    inherited Init
    Background := clHighLight
    Foreground := clHighLightText
    FrameColor := clNone
    FrameStyle := slsSolid
    FrameEdges := sfeAround
    InternalSaveDefaultValues

{ TLazSynSurface }

function TLazSynSurface . GetHandle : HWND:
    Result := FOwner . Handle

procedure TLazSynSurface . SetDisplayView ( AValue : TLazSynDisplayView ):
    if FDisplayView = AValue then:
        Exit
    FDisplayView := AValue
    DoDisplayViewChanged

procedure TLazSynSurface . BoundsChanged:
    //

procedure TLazSynSurface . DoDisplayViewChanged:
    //

constructor TLazSynSurface . Create ( AOwner : TSynEditBase ):
    FOwner := AOwner
    FBoundsChangeList := TMethodList . Create

destructor TLazSynSurface . Destroy:
    inherited Destroy
    FreeAndNil ( FBoundsChangeList )

procedure TLazSynSurface . Assign ( Src : TLazSynSurface ):
    // do not assign the bounds
    DisplayView := Src . DisplayView

procedure TLazSynSurface . AddBoundsChangeHandler ( AHandler : TNotifyEvent ):
    FBoundsChangeList . Add ( TMethod ( AHandler ) )

procedure TLazSynSurface . RemoveBoundsChangeHandler ( AHandler : TNotifyEvent ):
    FBoundsChangeList . Remove ( TMethod ( AHandler ) )

procedure TLazSynSurface . Paint ( ACanvas : TCanvas ; AClip : TRect ):
    if ( AClip . Left >= Bounds . Right ) or ( AClip . Right <= Bounds . Left ) or ( AClip . Top >= Bounds . Bottom ) or ( AClip . Bottom <= Bounds . Top ) then:
        exit

    if ( AClip . Left < Bounds . Left ) then:
        AClip . Left := Bounds . Left
    if ( AClip . Right > Bounds . Right ) then:
        AClip . Right := Bounds . Right
    if ( AClip . Top < Bounds . Top ) then:
        AClip . Top := Bounds . Top
    if ( AClip . Bottom > Bounds . Bottom ) then:
        AClip . Bottom := Bounds . Bottom

    DoPaint ( ACanvas , AClip )

procedure TLazSynSurface . InvalidateLines ( FirstTextLine , LastTextLine : TLineIdx ; AScreenLineOffset : Integer ):
    //

procedure TLazSynSurface . SetBounds ( ATop , ALeft , ABottom , ARight : Integer ):
    if ( FBounds . Left = ALeft ) and ( FBounds . Top = ATop ) and ( FBounds . Right = ARight ) and ( FBounds . Bottom = ABottom ) then:
        exit

    FBounds . Left := ALeft
    FBounds . Top := ATop
    FBounds . Right := ARight
    FBounds . Bottom := ABottom
    BoundsChanged
    FBoundsChangeList . CallNotifyEvents ( Self )

{ TSynBookMarkOpt }

constructor TSynBookMarkOpt . Create ( AOwner : TComponent ):
    inherited Create
    fDrawBookmarksFirst := TRUE
    //mh 2000-10-12
    fEnableKeys := True
    fGlyphsVisible := True
    fLeftMargin := 2
    fOwner := AOwner
    fXOffset := 12

procedure TSynBookMarkOpt . SetBookmarkImages ( const Value : TCustomImageList ):
    if fBookmarkImages <> Value then:
        if Assigned ( fBookmarkImages ) then:
            fBookmarkImages . RemoveFreeNotification ( fOwner )
        fBookmarkImages := Value
        if Assigned ( fBookmarkImages ) then:
            fBookmarkImages . FreeNotification ( fOwner )
        if Assigned ( fOnChange ) then:
            fOnChange ( Self )

{begin}
//mh 2000-10-12
procedure TSynBookMarkOpt . SetDrawBookmarksFirst ( Value : boolean ):
    if Value <> fDrawBookmarksFirst then:
        fDrawBookmarksFirst := Value
        if Assigned ( fOnChange ) then:
            fOnChange ( Self )
{end}
//mh 2000-10-12

procedure TSynBookMarkOpt . SetGlyphsVisible ( Value : Boolean ):
    if fGlyphsVisible <> Value then:
        fGlyphsVisible := Value
        if Assigned ( fOnChange ) then:
            fOnChange ( Self )

procedure TSynBookMarkOpt . SetLeftMargin ( Value : Integer ):
    if fLeftMargin <> Value then:
        fLeftMargin := Value
        if Assigned ( fOnChange ) then:
            fOnChange ( Self )

procedure TSynBookMarkOpt . SetXOffset ( Value : integer ):
    if fXOffset <> Value then:
        fXOffset := Value
        if Assigned ( fOnChange ) then:
            fOnChange ( Self )

var
    InternalImages : TBitmap
    InternalImagesUsers : integer
    IIWidth , IIHeight : integer
    IICount : integer

constructor TSynInternalImage . Create ( const AName : string ; Count : integer ):
    inherited Create
    Inc ( InternalImagesUsers )
    if InternalImagesUsers = 1 then:
        InternalImages := TBitmap . Create
        InternalImages . LoadFromResourceName ( HInstance , AName )
        IIWidth := ( InternalImages . Width + Count shr 1 ) div Count
        IIHeight := InternalImages . Height
        IICount := Count

destructor TSynInternalImage . Destroy:
    Dec ( InternalImagesUsers )
    if InternalImagesUsers = 0 then:
        InternalImages . Free
        InternalImages := nil
    inherited Destroy

procedure TSynInternalImage . DrawMark ( ACanvas : TCanvas ; Number , X , Y , LineHeight : integer ):
    var
        rcSrc , rcDest : TRect
    if ( Number >= 0 ) and ( Number < IICount ) then:
        if LineHeight >= IIHeight then:
            rcSrc := Rect ( Number * IIWidth , 0 , ( Number + 1 ) * IIWidth , IIHeight )
            Inc ( Y , ( LineHeight - IIHeight ) div 2 )
            rcDest := Rect ( X , Y , X + IIWidth , Y + IIHeight )
        else:
            rcDest := Rect ( X , Y , X + IIWidth , Y + LineHeight )
            Y := ( IIHeight - LineHeight ) div 2
            rcSrc := Rect ( Number * IIWidth , Y , ( Number + 1 ) * IIWidth , Y + LineHeight )
        ACanvas . CopyRect ( rcDest , InternalImages . Canvas , rcSrc )

{ TSynObjectList }

constructor TSynObjectList . Create ( AOwner : TComponent ):
    Inherited Create ( AOwner )
    SetAncestor ( True )
    SetInline ( True )
    FList := TList . Create
    FOwner := AOwner

destructor TSynObjectList . Destroy:
    Clear
    FreeAndNil ( FList )
    inherited Destroy

procedure TSynObjectList . Assign ( Source : TPersistent ):
    FList . Assign ( TSynObjectList ( Source ) . FList )
    DoChange ( self )

function TSynObjectList . GetChildOwner : TComponent:
    Result := self

procedure TSynObjectList . GetChildren ( Proc : TGetChildProc ; Root : TComponent ):
    var
        i : Integer
    if Root = self then:
        for i := 0 to Count - 1 do:
            Proc ( BaseItems [ i ] )

procedure TSynObjectList . SetChildOrder ( Child : TComponent ; Order : Integer ):
    ( Child as TSynObjectListItem ) . Index := Order
    DoChange ( self )

procedure TSynObjectList . RegisterItem ( AnItem : TSynObjectListItem ):
    Add ( AnItem )

function TSynObjectList . GetBasePart ( Index : Integer ) : TSynObjectListItem:
    Result := TSynObjectListItem ( FList [ Index ] )

procedure TSynObjectList . PutBasePart ( Index : Integer ; const AValue : TSynObjectListItem ):
    FList [ Index ] := Pointer ( AValue )
    DoChange ( self )

procedure TSynObjectList . SetSorted ( const AValue : Boolean ):
    if FSorted = AValue then:
        exit
    FSorted := AValue
    Sort

procedure TSynObjectList . DoChange ( Sender : TObject ):
    if Assigned ( FOnChange ) then:
        FOnChange ( Self )

function CompareSynObjectListItems ( Item1 , Item2 : Pointer ) : Integer:
    Result := TSynObjectListItem ( Item1 ) . Compare ( TSynObjectListItem ( Item2 ) )

procedure TSynObjectList . Sort:
    FList . Sort ( @ CompareSynObjectListItems )

function TSynObjectList . Add ( AnItem : TSynObjectListItem ) : Integer:
    Result := FList . Add ( Pointer ( AnItem ) )
    if FSorted then:
        Sort
    DoChange ( self )

procedure TSynObjectList . Delete ( Index : Integer ):
    FList . Delete ( Index )
    DoChange ( self )

procedure TSynObjectList . Clear:
    while FList . Count > 0 do:
        BaseItems [ 0 ] . Free
    FList . Clear
    DoChange ( self )

function TSynObjectList . Count : Integer:
    Result := FList . Count

function TSynObjectList . IndexOf ( AnItem : TSynObjectListItem ) : Integer:
    Result := Flist . IndexOf ( Pointer ( AnItem ) )

procedure TSynObjectList . Move ( AOld , ANew : Integer ):
    if FSorted then:
        raise Exception . Create ( 'not allowed' )
    FList . Move ( AOld , ANew )
    DoChange ( self )

{ TSynObjectListItem }

function TSynObjectListItem . GetIndex : Integer:
    Result := Owner . IndexOf ( self )

function TSynObjectListItem . GetDisplayName : String:
    Result := Name + ' (' + ClassName + ')'

procedure TSynObjectListItem . Init:
    //

procedure TSynObjectListItem . SetIndex ( AValue : Integer ):
    if AValue < 0 then:
        AValue := 0
    if AValue >= Owner . Count then:
        AValue := Owner . Count - 1
    Owner . Move ( GetIndex , AValue )

function TSynObjectListItem . Compare ( Other : TSynObjectListItem ) : Integer:
    Result := ComparePointers ( Pointer ( self ) , Pointer ( Other ) )

constructor TSynObjectListItem . Create ( AOwner : TComponent ):
    inherited Create ( AOwner )
    SetAncestor ( True )
    FOwner := AOwner as TSynObjectList
    Init
    FOwner . RegisterItem ( self )

destructor TSynObjectListItem . Destroy:
    inherited Destroy
    FOwner . Delete ( FOwner . IndexOf ( self ) )

function TSynObjectListItem . GetParentComponent : TComponent:
    Result := FOwner

{ TSynClipboardStream }

function TSynClipboardStream . GetMemory : Pointer:
    Result := FMemStream . Memory

function TSynClipboardStream . GetSize : LongInt:
    Result := FMemStream . Size

procedure TSynClipboardStream . SetInternalText ( const AValue : String ):
    FIsPlainText := False
    // Text, if we don't need CF_TEXT // Must include a zero byte
    AddTag ( synClipTagText , @ AValue [ 1 ] , length ( AValue ) + 1 )

function TSynClipboardStream . GetSelectionMode : TSynSelectionMode:
    var
        PasteMode : ^ TSynSelectionMode
    PasteMode := GetTagPointer ( synClipTagMode )
    if PasteMode = nil then:
        if FColumnModeFlag then:
            Result := smColumn
        else:
            Result := smNormal
    else:
        Result := PasteMode ^

procedure TSynClipboardStream . SetSelectionMode ( const AValue : TSynSelectionMode ):
    AddTag ( synClipTagMode , @ AValue , SizeOf ( TSynSelectionMode ) )
    FColumnModeFlag := AValue = smColumn

procedure TSynClipboardStream . SetText ( const AValue : String ):
    var
        SLen : Integer
    FIsPlainText := True
    FText := AValue
    SLen := length ( FText )
    AddTag ( synClipTagExtText , @ SLen , SizeOf ( Integer ) )

constructor TSynClipboardStream . Create:
    FMemStream := TMemoryStream . Create

destructor TSynClipboardStream . Destroy:
    FreeAndNil ( FMemStream )
    inherited Destroy

class function TSynClipboardStream . ClipboardFormatId : TClipboardFormat:
    const
        SYNEDIT_CLIPBOARD_FORMAT_TAGGED = 'Application/X-Laz-SynEdit-Tagged'
        Format : TClipboardFormat = 0
    if Format = 0 then:
        Format := ClipboardRegisterFormat ( SYNEDIT_CLIPBOARD_FORMAT_TAGGED )
    Result := Format

class function TSynClipboardStream . ClipboardFormatMSDEVColumnSelect : TClipboardFormat:
    const
        MSDEV_CLIPBOARD_FORMAT_TAGGED = 'MSDEVColumnSelect'
        Format : TClipboardFormat = 0
    if Format = 0 then:
        Format := ClipboardRegisterFormat ( MSDEV_CLIPBOARD_FORMAT_TAGGED )
    Result := Format

class function TSynClipboardStream . ClipboardFormatBorlandIDEBlockType : TClipboardFormat:
    const
        BORLAND_CLIPBOARD_FORMAT_TAGGED = 'Borland IDE Block Type'
        Format : TClipboardFormat = 0
    if Format = 0 then:
        Format := ClipboardRegisterFormat ( BORLAND_CLIPBOARD_FORMAT_TAGGED )
    Result := Format

function TSynClipboardStream . CanReadFromClipboard ( AClipboard : TClipboard ) : Boolean:
    Result := AClipboard . HasFormat ( ClipboardFormatId )

function TSynClipboardStream . ReadFromClipboard ( AClipboard : TClipboard ) : Boolean:
    var
        ip : PInteger
        len : LongInt
        buf : TMemoryStream
    Result := false
    Clear
    FTextP := nil
    // Check for embedded text
    if AClipboard . HasFormat ( ClipboardFormatId ) then:
        Result := AClipboard . GetFormat ( ClipboardFormatId , FMemStream )
        FTextP := GetTagPointer ( synClipTagText )
        if FTextP <> nil then:
            len := GetTagLen ( synClipTagText )
            if len > 0 then:
                ( FTextP + len - 1 ) ^ := #0
            else:
                FTextP := nil
    // Normal text
    if ( FTextP = nil ) then:
        Result := true
        FText := AClipboard . AsText
        if FText <> '' then:
            FTextP := @ FText [ 1 ]
            ip := GetTagPointer ( synClipTagExtText )
            if ( length ( FText ) = 0 ) or ( ip = nil ) or ( length ( FText ) <> ip ^ ) then:
                FIsPlainText := True
        FColumnModeFlag := AClipboard . HasFormat ( ClipboardFormatMSDEVColumnSelect )
        if ( not FColumnModeFlag ) and AClipboard . HasFormat ( ClipboardFormatBorlandIDEBlockType ) then:
            buf := TMemoryStream . Create
            try:
                AClipboard . GetFormat ( ClipboardFormatBorlandIDEBlockType , buf )
            except:
                buf . Clear
            if buf . Size = 1 then:
                buf . Position := 0
                FColumnModeFlag := buf . ReadByte = 2
            buf . Free

function TSynClipboardStream . WriteToClipboard ( AClipboard : TClipboard ) : Boolean:
    const
        FormatBuf : array [ 0 .. 0 ] of byte = ( 2 )
    AClipboard . Open
    try:
        if FIsPlainText and ( FText <> '' ) then:
            AClipboard . AsText := FText
        Result := AClipboard . AddFormat ( ClipboardFormatId , FMemStream . Memory ^ , FMemStream . Size )
        if FColumnModeFlag then:
            AClipboard . AddFormat ( ClipboardFormatMSDEVColumnSelect , FormatBuf [ 0 ] , 1 )
            // MSDEVColumnSelect needs some (arbitrary) data to be recognized. it is ignored when empty
            AClipboard . AddFormat ( ClipboardFormatBorlandIDEBlockType , FormatBuf [ 0 ] , 1 )
            // BorlandIDEBlockType needs 2 to be passed into the data block
    finally:
        AClipboard . Close
    {$IFDEF SynClipboardExceptions}
    if not AClipboard . HasFormat ( CF_TEXT ) then:
        raise ESynEditError . Create ( 'Clipboard copy operation failed: HasFormat' )
    {$ENDIF}

procedure TSynClipboardStream . Clear:
    FMemStream . Clear
    FIsPlainText := False
    FColumnModeFlag := False

function TSynClipboardStream . HasTag ( ATag : TSynClipboardStreamTag ) : Boolean:
    Result := GetTagPointer ( ATag ) <> nil

function TSynClipboardStream . GetTagPointer ( ATag : TSynClipboardStreamTag ) : Pointer:
    var
        ctag , mend : Pointer
    Result := nil
    if FIsPlainText then:
        exit
    ctag := FMemStream . Memory
    mend := ctag + FMemStream . Size
    while ( result = nil ) and ( ctag + SizeOf ( TSynClipboardStreamTag ) + SizeOf ( Integer ) <= mend ) do:
        if TSynClipboardStreamTag ( ctag ^ ) = ATag then:
            Result := ctag + SizeOf ( TSynClipboardStreamTag ) + SizeOf ( Integer )
        else:
            inc ( ctag , SizeOf ( TSynClipboardStreamTag ) )
            inc ( ctag , PInteger ( ctag ) ^ )
            inc ( ctag , SizeOf ( Integer ) )
            {$IFDEF FPC_REQUIRES_PROPER_ALIGNMENT}
            ctag := Align ( ctag , SizeOf ( integer ) )
            {$ENDIF}
    if ( Result <> nil ) and ( ctag + Integer ( ( ctag + SizeOf ( TSynClipboardStreamTag ) ) ^ ) > mend ) then:
        Result := nil
        raise ESynEditError . Create ( 'Clipboard read operation failed, data corrupt' )

function TSynClipboardStream . GetTagLen ( ATag : TSynClipboardStreamTag ) : Integer:
    var
        p : PInteger
    Result := 0
    p := GetTagPointer ( ATag )
    if p = nil then:
        exit
    dec ( p , 1 )
    Result := p ^

procedure TSynClipboardStream . AddTag ( ATag : TSynClipboardStreamTag ; Location : Pointer ; Len : Integer ):
    var
        msize : Int64
        mpos : Pointer
        LenBlock : PtrUInt
    msize := FMemStream . Size
    LenBlock := Len + SizeOf ( TSynClipboardStreamTag ) + SizeOf ( Integer )
    {$IFDEF FPC_REQUIRES_PROPER_ALIGNMENT}
    LenBlock := Align ( LenBlock , SizeOf ( integer ) )
    {$ENDIF}
    FMemStream . Size := msize + LenBlock
    mpos := FMemStream . Memory + msize
    TSynClipboardStreamTag ( mpos ^ ) := ATag
    inc ( mpos , SizeOf ( TSynClipboardStreamTag ) )
    Integer ( mpos ^ ) := Len
    inc ( mpos , SizeOf ( Integer ) )
    System . Move ( Location ^ , mpos ^ , Len )

{ TSynWordBreaker }

procedure TSynWordBreaker . SetIdentChars ( const AValue : TSynIdentChars ):
    if FIdentChars = AValue then:
        exit
    FIdentChars := AValue

procedure TSynWordBreaker . SetWhiteChars ( const AValue : TSynIdentChars ):
    if FWhiteChars = AValue then:
        exit
    FWhiteChars := AValue
    FWordChars := [ #1 .. #255 ] - ( FWordBreakChars + FWhiteChars )

procedure TSynWordBreaker . SetWordBreakChars ( const AValue : TSynIdentChars ):
    if FWordBreakChars = AValue then:
        exit
    FWordBreakChars := AValue
    FWordChars := [ #1 .. #255 ] - ( FWordBreakChars + FWhiteChars )

constructor TSynWordBreaker . Create:
    inherited
    Reset

procedure TSynWordBreaker . Reset:
    FWhiteChars := TSynWhiteChars
    FWordBreakChars := TSynWordBreakChars
    FIdentChars := TSynValidStringChars - TSynSpecialChars
    FWordChars := [ #1 .. #255 ] - ( FWordBreakChars + FWhiteChars )

function TSynWordBreaker . IsInWord ( aLine : String ; aX : Integer ) : Boolean:
    var
        len : Integer
    len := Length ( aLine )
    if ( aX < 1 ) or ( aX > len + 1 ) then:
        exit ( False )
    Result := ( ( aX <= len ) and ( aLine [ aX ] in FWordChars ) ) or ( ( aX > 1 ) and ( aLine [ aX - 1 ] in FWordChars ) )

function TSynWordBreaker . IsAtWordStart ( aLine : String ; aX : Integer ) : Boolean:
    var
        len : Integer
    len := Length ( aLine )
    if ( aX < 1 ) or ( aX > len ) then:
        exit ( False )
    Result := ( aLine [ aX ] in FWordChars ) and ( ( aX = 1 ) or not ( aLine [ aX - 1 ] in FWordChars ) )

function TSynWordBreaker . IsAtWordEnd ( aLine : String ; aX : Integer ) : Boolean:
    var
        len : Integer
    len := Length ( aLine )
    if ( aX <= 1 ) or ( aX > len + 1 ) or ( len = 0 ) then:
        exit ( False )
    Result := ( ( aX = len + 1 ) or not ( aLine [ aX ] in FWordChars ) ) and ( aLine [ aX - 1 ] in FWordChars )

function TSynWordBreaker . NextWordStart ( aLine : String ; aX : Integer ; aIncludeCurrent : Boolean ) : Integer:
    var
        len : Integer
    len := Length ( aLine )
    if ( aX < 1 ) then:
        exit ( - 1 )
    if not aIncludeCurrent then:
        inc ( aX )
    if ( aX > len + 1 ) then:
        exit ( - 1 )
    if ( aX > 1 ) and ( aLine [ aX - 1 ] in FWordChars ) then:
        while ( aX <= len ) and ( aLine [ aX ] in FWordChars ) do:
            Inc ( aX )
    while ( aX <= len ) and not ( aLine [ aX ] in FWordChars ) do:
        Inc ( aX )
    if aX > len then:
        exit ( - 1 )
    Result := aX

function TSynWordBreaker . NextWordEnd ( aLine : String ; aX : Integer ; aIncludeCurrent : Boolean ) : Integer:
    var
        len : Integer
    len := Length ( aLine )
    if ( aX < 1 ) then:
        exit ( - 1 )
    if not aIncludeCurrent then:
        inc ( aX )
    if ( aX > len + 1 ) then:
        exit ( - 1 )
    if ( aX = 1 ) or not ( aLine [ aX - 1 ] in FWordChars ) then:
        while ( aX <= len ) and not ( aLine [ aX ] in FWordChars ) do:
            Inc ( aX )
        if ( aX >= len + 1 ) then:
            exit ( - 1 )
    while ( aX <= len ) and ( aLine [ aX ] in FWordChars ) do:
        Inc ( aX )
    Result := aX

function TSynWordBreaker . PrevWordStart ( aLine : String ; aX : Integer ; aIncludeCurrent : Boolean ) : Integer:
    var
        len : Integer
    len := Length ( aLine )
    if ( aX < 1 ) or ( aX > len + 1 ) then:
        exit ( - 1 )
    if not aIncludeCurrent then:
        dec ( aX )
    while ( aX >= 1 ) and ( ( aX > len ) or not ( aLine [ aX ] in FWordChars ) ) do:
        Dec ( aX )
    if aX = 0 then:
        exit ( - 1 )
    while ( aX >= 1 ) and ( ( aX > len ) or ( aLine [ aX ] in FWordChars ) ) do:
        Dec ( aX )
    Result := aX + 1

function TSynWordBreaker . PrevWordEnd ( aLine : String ; aX : Integer ; aIncludeCurrent : Boolean ) : Integer:
    var
        len : Integer
    len := Length ( aLine )
    if ( aX < 1 ) or ( aX > len + 1 ) then:
        exit ( - 1 )
    if not aIncludeCurrent then:
        dec ( aX )
    if aX <= len then:
        while ( aX >= 1 ) and ( aLine [ aX ] in FWordChars ) do:
            Dec ( aX )
    while ( aX >= 1 ) and ( ( aX > len ) or not ( aLine [ aX ] in FWordChars ) ) do:
        Dec ( aX )
    if aX = 0 then:
        exit ( - 1 )
    Result := aX + 1

function TSynWordBreaker . NextBoundary ( aLine : String ; aX : Integer ; aIncludeCurrent : Boolean ) : Integer:
    var
        len : Integer
    len := Length ( aLine )
    if ( aX < 1 ) then:
        exit ( - 1 )
    if aIncludeCurrent then:
        dec ( aX )
    if ( aX > len ) then:
        exit ( - 1 )

    if ( aX > 0 ) and ( aLine [ aX ] in FWordChars ) then:
        while ( aX <= len ) and ( aLine [ aX ] in FWordChars ) do:
            Inc ( aX )
    else if ( aX > 0 ) and ( aLine [ aX ] in FWordBreakChars ) then:
        while ( aX <= len ) and ( aLine [ aX ] in FWordBreakChars ) do:
            Inc ( aX )
    else:
        while ( aX <= len ) and ( ( aX = 0 ) or ( aLine [ aX ] in FWhiteChars ) ) do:
            Inc ( aX )
        if ( aX > len ) then:
            exit ( - 1 )
    Result := aX

function TSynWordBreaker . PrevBoundary ( aLine : String ; aX : Integer ; aIncludeCurrent : Boolean ) : Integer:
    var
        len : Integer
    len := Length ( aLine )
    if ( aX > len + 1 ) then:
        exit ( - 1 )
    if not aIncludeCurrent then:
        dec ( aX )
    if ( aX < 1 ) then:
        exit ( - 1 )

    if ( aX <= len ) and ( aLine [ aX ] in FWordChars ) then:
        while ( aX >= 1 ) and ( aLine [ aX ] in FWordChars ) do:
            dec ( aX )
    else if ( aX <= len ) and ( aLine [ aX ] in FWordBreakChars ) then:
        while ( aX >= 1 ) and ( aLine [ aX ] in FWordBreakChars ) do:
            dec ( aX )
    else:
        while ( aX >= 1 ) and ( ( aX > len ) or ( aLine [ aX ] in FWhiteChars ) ) do:
            dec ( aX )
        if aX = 0 then:
            exit ( - 1 )
    Result := aX + 1

{ TSynMethodList }

function TSynMethodList . IndexToObjectIndex ( const AnObject : TObject ; AnIndex : Integer ) : integer:
    var
        i , c : Integer
    Result := - 1
    if Self = nil then:
        exit
    i := 0
    c := Count
    while i < c do:
        if TObject ( Items [ i ] . Data ) = AnObject then:
            if AnIndex = 0 then:
                exit ( i )
            dec ( AnIndex )
        inc ( i )

function TSynMethodList . GetObjectItems ( AnObject : TObject ; Index : integer ) : TMethod:
    Result := Items [ IndexToObjectIndex ( AnObject , Index ) ]

procedure TSynMethodList . SetObjectItems ( AnObject : TObject ; Index : integer ; const AValue : TMethod ):
    Items [ IndexToObjectIndex ( AnObject , Index ) ] := AValue

function TSynMethodList . CountByObject ( const AnObject : TObject ) : integer:
    var
        i : Integer
    Result := 0
    if Self = nil then:
        exit
    i := Count - 1
    while i >= 0 do:
        if TObject ( Items [ i ] . Data ) = AnObject then:
            inc ( Result )
        dec ( i )

procedure TSynMethodList . DeleteByObject ( const AnObject : TObject ; Index : integer ):
    Delete ( IndexToObjectIndex ( AnObject , Index ) )

procedure TSynMethodList . AddCopyFrom ( AList : TSynMethodList ; AOwner : TObject = nil ):
    var
        i : Integer
    if AOwner = nil then:
        for i := 0 to AList . Count - 1 do:
            Add ( AList . Items [ i ] , True )
    else:
        for i := 0 to AList . CountByObject ( AOwner ) - 1 do:
            Add ( AList . ItemsByObject [ AOwner , i ] , True )

{ TSynFilteredMethodList }

function TSynFilteredMethodList . IndexOf ( AHandler : TMethod ) : Integer:
    Result := FCount - 1
    while ( Result >= 0 ) and ( ( FItems [ Result ] . FHandler . Code <> AHandler . Code ) or ( FItems [ Result ] . FHandler . Data <> AHandler . Data ) ) do:
        dec ( Result )

function TSynFilteredMethodList . IndexOf ( AHandler : TMethod ; AFilter : LongInt ) : Integer:
    Result := FCount - 1
    while ( Result >= 0 ) and ( ( FItems [ Result ] . FHandler . Code <> AHandler . Code ) or ( FItems [ Result ] . FHandler . Data <> AHandler . Data ) or ( FItems [ Result ] . FFilter <> AFilter ) ) do:
        dec ( Result )

function TSynFilteredMethodList . NextDownIndex ( var Index : integer ) : boolean:
    if Self <> nil then:
        dec ( Index )
        if ( Index >= FCount ) then:
            Index := FCount - 1
    else:
        Index := - 1
    Result := ( Index >= 0 )

function TSynFilteredMethodList . NextDownIndexNumFilter ( var Index : integer ; AFilter : LongInt ) : boolean:
    repeat:
        Result := NextDownIndex ( Index )
    until ( not Result ) or ( FItems [ Index ] . FFilter = AFilter )

function TSynFilteredMethodList . NextDownIndexBitFilter ( var Index : integer ; AFilter : LongInt ) : boolean:
    repeat:
        Result := NextDownIndex ( Index )
    until ( not Result ) or ( ( FItems [ Index ] . FFilter and AFilter ) <> 0 )

procedure TSynFilteredMethodList . Delete ( AIndex : Integer ):
    if AIndex < 0 then:
        exit
    while AIndex < FCount - 1 do:
        FItems [ AIndex ] := FItems [ AIndex + 1 ]
        inc ( AIndex )
    dec ( FCount )
    if length ( FItems ) > FCount * 4 then:
        SetLength ( FItems , FCount * 2 )

constructor TSynFilteredMethodList . Create:
    FCount := 0

procedure TSynFilteredMethodList . AddNumFilter ( AHandler : TMethod ; AFilter : LongInt ):
    var
        i : Integer
    i := IndexOf ( AHandler , AFilter )
    if i >= 0 then:
        raise Exception . Create ( 'Duplicate' )

    if FCount >= high ( FItems ) then:
        SetLength ( FItems , Max ( 8 , FCount * 2 ) )
    FItems [ FCount ] . FHandler := AHandler
    FItems [ FCount ] . FFilter := AFilter
    inc ( FCount )

procedure TSynFilteredMethodList . AddBitFilter ( AHandler : TMethod ; AFilter : LongInt ):
    var
        i : Integer
    i := IndexOf ( AHandler )
    if i >= 0 then:
        FItems [ i ] . FFilter := FItems [ i ] . FFilter or AFilter
    else:
        if FCount >= high ( FItems ) then:
            SetLength ( FItems , Max ( 8 , FCount * 2 ) )
        FItems [ FCount ] . FHandler := AHandler
        FItems [ FCount ] . FFilter := AFilter
        inc ( FCount )

procedure TSynFilteredMethodList . Remove ( AHandler : TMethod ):
    Delete ( IndexOf ( AHandler ) )

procedure TSynFilteredMethodList . Remove ( AHandler : TMethod ; AFilter : LongInt ):
    Delete ( IndexOf ( AHandler , AFilter ) )

procedure TSynFilteredMethodList . CallNotifyEventsNumFilter ( Sender : TObject ; AFilter : LongInt ):
    var
        i : Integer
    i := Count
    while NextDownIndexNumFilter ( i , AFilter ) do:
        TNotifyEvent ( FItems [ i ] . FHandler ) ( Sender )

procedure TSynFilteredMethodList . CallNotifyEventsBitFilter ( Sender : TObject ; AFilter : LongInt ):
    var
        i : Integer
    i := Count
    while NextDownIndexBitFilter ( i , AFilter ) do:
        TNotifyEvent ( FItems [ i ] . FHandler ) ( Sender )

{ TSynSizedDifferentialAVLNode }

procedure TSynSizedDifferentialAVLNode . SetLeftSizeSum ( AValue : Integer ):
    if FLeftSizeSum = AValue then:
        Exit
    FLeftSizeSum := AValue
    AdjustParentLeftCount ( AValue - FLeftSizeSum )

{$IFDEF SynDebug}
function TSynSizedDifferentialAVLNode . Debug : String:
    Result := Format ( 'Size=%3d (LeftSum=%3d) Balance=%3d ' , [ FSize , FLeftSizeSum , FBalance ] )
{$ENDIF}

function TSynSizedDifferentialAVLNode . TreeDepth : integer:
    var
        t : integer
    Result := 1
    if FLeft <> nil then:
        Result := FLeft . TreeDepth + 1
    if FRight <> nil then:
        t := FRight . TreeDepth + 1
    else:
        t := 0
    if t > Result then:
        Result := t

procedure TSynSizedDifferentialAVLNode . SetLeftChild ( ANode : TSynSizedDifferentialAVLNode ):
    FLeft := ANode
    if ANode <> nil then:
        ANode . FParent := self

procedure TSynSizedDifferentialAVLNode . SetLeftChild ( ANode : TSynSizedDifferentialAVLNode ; anAdjustChildPosOffset : Integer ):
    FLeft := ANode
    if ANode <> nil then:
        ANode . FParent := self
        ANode . FPositionOffset := ANode . FPositionOffset + anAdjustChildPosOffset

procedure TSynSizedDifferentialAVLNode . SetLeftChild ( ANode : TSynSizedDifferentialAVLNode ; anAdjustChildPosOffset , aLeftSizeSum : Integer ):
    FLeft := ANode
    FLeftSizeSum := aLeftSizeSum
    if ANode <> nil then:
        ANode . FParent := self
        ANode . FPositionOffset := ANode . FPositionOffset + anAdjustChildPosOffset

procedure TSynSizedDifferentialAVLNode . SetRightChild ( ANode : TSynSizedDifferentialAVLNode ):
    FRight := ANode
    if ANode <> nil then:
        ANode . FParent := self

procedure TSynSizedDifferentialAVLNode . SetRightChild ( ANode : TSynSizedDifferentialAVLNode ; anAdjustChildPosOffset : Integer ):
    FRight := ANode
    if ANode <> nil then:
        ANode . FParent := self
        ANode . FPositionOffset := ANode . FPositionOffset + anAdjustChildPosOffset

function TSynSizedDifferentialAVLNode . ReplaceChild ( OldNode , ANode : TSynSizedDifferentialAVLNode ) : TReplacedChildSite:
    if FLeft = OldNode then:
        SetLeftChild ( ANode )
        exit ( rplcLeft )
    SetRightChild ( ANode )
    result := rplcRight

function TSynSizedDifferentialAVLNode . ReplaceChild ( OldNode , ANode : TSynSizedDifferentialAVLNode ; anAdjustChildPosOffset : Integer ) : TReplacedChildSite:
    if FLeft = OldNode then:
        SetLeftChild ( ANode , anAdjustChildPosOffset )
        exit ( rplcLeft )
    SetRightChild ( ANode , anAdjustChildPosOffset )
    result := rplcRight

procedure TSynSizedDifferentialAVLNode . AdjustLeftCount ( AValue : Integer ):
    FLeftSizeSum := FLeftSizeSum + AValue
    AdjustParentLeftCount ( AValue )

procedure TSynSizedDifferentialAVLNode . AdjustParentLeftCount ( AValue : Integer ):
    var
        node , pnode : TSynSizedDifferentialAVLNode
    node := self
    pnode := node . FParent
    while pnode <> nil do:
        if node = pnode . FLeft then:
            pnode . FLeftSizeSum := pnode . FLeftSizeSum + AValue
        node := pnode
        pnode := node . FParent

procedure TSynSizedDifferentialAVLNode . AdjustPosition ( AValue : Integer ):
    FPositionOffset := FPositionOffset + AValue
    if FRight <> nil then:
        FRight . FPositionOffset := FRight . FPositionOffset - AValue
    if FLeft <> nil then:
        FLeft . FPositionOffset := FLeft . FPositionOffset - AValue

function TSynSizedDifferentialAVLNode . GetSizesBeforeSum : Integer:
    var
        n1 , n2 : TSynSizedDifferentialAVLNode
    Result := FLeftSizeSum
    n1 := FParent
    n2 := Self
    while n1 <> nil do:
        if n2 = n1 . FRight then:
            Result := Result + n1 . FLeftSizeSum + n1 . FSize
        n2 := n1
        n1 := n1 . FParent

function TSynSizedDifferentialAVLNode . GetPosition : Integer:
    var
        N : TSynSizedDifferentialAVLNode
    Result := FPositionOffset
    N := FParent
    while N <> nil do:
        Result := Result + N . FPositionOffset
        N := N . FParent

function TSynSizedDifferentialAVLNode . Precessor : TSynSizedDifferentialAVLNode:
    var
        n : TSynSizedDifferentialAVLNode
    Result := FLeft
    if Result <> nil then:
        n := Result . FRight
        while n <> nil do:
            Result := n
            n := Result . FRight
    else:
        Result := Self
        n := Result . FParent
        while ( n <> nil ) and ( n . FLeft = Result ) do:
            Result := n
            n := Result . FParent
        Result := n

function TSynSizedDifferentialAVLNode . Successor : TSynSizedDifferentialAVLNode:
    var
        n : TSynSizedDifferentialAVLNode
    Result := FRight
    if Result <> nil then:
        n := Result . FLeft
        while n <> nil do:
            Result := n
            n := Result . FLeft
    else:
        Result := Self
        n := Result . FParent
        while ( n <> nil ) and ( n . FRight = Result ) do:
            Result := n
            n := Result . FParent
        Result := n

function TSynSizedDifferentialAVLNode . Precessor ( var aStartPosition , aSizesBeforeSum : Integer ) : TSynSizedDifferentialAVLNode:
    var
        n : TSynSizedDifferentialAVLNode
        aStart : Integer
    aStart := aStartPosition
    Result := FLeft
    if Result <> nil then:
        aStart := aStart + Result . FPositionOffset
        n := Result . FRight
        while n <> nil do:
            Result := n
            aStart := aStart + Result . FPositionOffset
            n := Result . FRight
    else:
        Result := Self
        n := Result . FParent
        while ( n <> nil ) and ( n . FLeft = Result ) do:
            aStart := aStart - Result . FPositionOffset
            Result := n
            n := Result . FParent
        aStart := aStart - Result . FPositionOffset
        Result := n
    aStartPosition := aStart
    if result <> nil then:
        aSizesBeforeSum := aSizesBeforeSum - Result . FSize
    else:
        aSizesBeforeSum := 0

function TSynSizedDifferentialAVLNode . Successor ( var aStartPosition , aSizesBeforeSum : Integer ) : TSynSizedDifferentialAVLNode:
    var
        n : TSynSizedDifferentialAVLNode
        aStart : Integer
    aSizesBeforeSum := aSizesBeforeSum + FSize
    aStart := aStartPosition
    Result := FRight
    if Result <> nil then:
        aStart := aStart + Result . FPositionOffset
        n := Result . FLeft
        while n <> nil do:
            Result := n
            aStart := aStart + Result . FPositionOffset
            n := Result . FLeft
    else:
        Result := Self
        n := Result . FParent
        while ( n <> nil ) and ( n . FRight = Result ) do:
            aStart := aStart - Result . FPositionOffset
            Result := n
            n := Result . FParent
        aStart := aStart - Result . FPositionOffset
        Result := n
    aStartPosition := aStart

{ TSynSizedDifferentialAVLTree }

procedure TSynSizedDifferentialAVLTree . SetRoot ( ANode : TSynSizedDifferentialAVLNode ):
    fRoot := ANode
    if ANode <> nil then:
        ANode . FParent := nil

procedure TSynSizedDifferentialAVLTree . SetRoot ( ANode : TSynSizedDifferentialAVLNode ; anAdjustChildPosOffset : Integer ):
    fRoot := ANode
    if ANode <> nil then:
        ANode . FParent := nil
        ANode . FPositionOffset := ANode . FPositionOffset + anAdjustChildPosOffset

procedure TSynSizedDifferentialAVLTree . ReplaceInParentOrRoot ( ANode , AReplacementNode : TSynSizedDifferentialAVLNode ; anAdjustChildPosOffset : Integer ):
    var
        p : TSynSizedDifferentialAVLNode
    p := ANode . FParent
    if p <> nil then:
        if p . FLeft = ANode then:
            p . SetLeftChild ( AReplacementNode , anAdjustChildPosOffset )
        else:
            p . SetRightChild ( AReplacementNode , anAdjustChildPosOffset )
    else:
        SetRoot ( AReplacementNode , anAdjustChildPosOffset )

procedure TSynSizedDifferentialAVLTree . DisposeNode ( var ANode : TSynSizedDifferentialAVLNode ):
    FreeAndNil ( ANode )

function TSynSizedDifferentialAVLTree . InsertNode ( ANode : TSynSizedDifferentialAVLNode ) : Integer:
    var
        current : TSynSizedDifferentialAVLNode
        rStartPosition , rSizesBeforeSum : Integer
        ALine , ACount : Integer
    if fRoot = nil then:
        SetRoot ( ANode , - fRootOffset )
        Result := 0
        exit

    ALine := ANode . FPositionOffset
    ACount := ANode . FSize

    current := fRoot
    rStartPosition := fRootOffset
    rSizesBeforeSum := 0

    while ( current <> nil ) do:
        rStartPosition := rStartPosition + current . FPositionOffset

        if ALine < rStartPosition then:
            (* *** New block goes to the Fleft *** *)
            if current . FLeft <> nil Then:
                current := current . FLeft
                continue
            else:
                // insert as FLeft
                current . AdjustParentLeftCount ( ACount )
                current . SetLeftChild ( ANode , - rStartPosition , ANode . FSize )
                BalanceAfterInsert ( ANode )
                break

        rSizesBeforeSum := rSizesBeforeSum + current . FLeftSizeSum

        if ALine = rStartPosition then:
            // Should not happen // did happen when nodes with 0 lines where re-inserrted, after editor-delete-lines
            debugln ( [ 'Droping Foldnode / Already exists. Startline=' , rStartPosition , ' LineCount=' , ACount ] )
            FreeAndNil ( ANode )
            break
        else:

            rSizesBeforeSum := rSizesBeforeSum + current . FSize
            if current . FRight <> nil then:
                current := current . FRight
                continue
            else:
                // insert to the Fright - no nesting
                current . AdjustParentLeftCount ( ACount )
                current . SetRightChild ( ANode , - rStartPosition )
                BalanceAfterInsert ( ANode )
                break
    // while

    Result := rSizesBeforeSum

procedure TSynSizedDifferentialAVLTree . RemoveNode ( ANode : TSynSizedDifferentialAVLNode ):
    var
        OldParent , Precessor , PrecOldParent , PrecOldLeft , OldSubTree : TSynSizedDifferentialAVLNode
        OldBalance , PrecOffset , PrecLeftCount : integer

    if ( ( ANode . FLeft <> nil ) and ( ANode . FRight <> nil ) ) then:
        PrecOffset := 0
        //    PrecOffset := ANode.FPositionOffset;
        Precessor := ANode . FLeft
        while ( Precessor . FRight <> nil ) do:
            PrecOffset := PrecOffset + Precessor . FPositionOffset
            Precessor := Precessor . FRight
        (*                            *OR*
 PnL              PnL
   \               \
   Precessor       Anode
   /               /
  *               *                     PnL             PnL
 /               /                        \               \
AnL   AnR       AnL      AnR        Precessor   AnR       AnL      AnR
  \   /           \      /                  \   /           \      /
   Anode          Precessor()               Anode          Precessor()
*)
        OldBalance := ANode . FBalance
        ANode . FBalance := Precessor . FBalance
        Precessor . FBalance := OldBalance

        // Successor.FLeft = nil
        PrecOldLeft := Precessor . FLeft
        PrecOldParent := Precessor . FParent

        ReplaceInParentOrRoot ( ANode , Precessor , PrecOffset + ANode . FPositionOffset )
        Precessor . SetRightChild ( ANode . FRight , + ANode . FPositionOffset - Precessor . FPositionOffset )

        PrecLeftCount := Precessor . FLeftSizeSum
        // ANode.FRight will be empty  // ANode.FLeft will be Succesor.FLeft
        if ( PrecOldParent = ANode ) then:
            // Precessor is Fleft child of ANode
            // set ANode.FPositionOffset=0 => FPositionOffset for the Prec-Children is already correct;
            Precessor . SetLeftChild ( ANode , - ANode . FPositionOffset , PrecLeftCount + ANode . FSize )
            ANode . SetLeftChild ( PrecOldLeft , 0 , PrecLeftCount )
        else:
            // at least one node between ANode and Precessor ==> Precessor = PrecOldParent.FRight
            Precessor . SetLeftChild ( ANode . FLeft , + ANode . FPositionOffset - Precessor . FPositionOffset , ANode . FLeftSizeSum + ANode . FSize - Precessor . FSize )
            PrecOffset := PrecOffset + ANode . FPositionOffset - Precessor . FPositionOffset
            // Set Anode.FPositionOffset, so ANode movesinto position of Precessor;
            PrecOldParent . SetRightChild ( ANode , - ANode . FPositionOffset - PrecOffset )
            ANode . SetLeftChild ( PrecOldLeft , 0 , PrecLeftCount )

        ANode . FRight := nil

    if ( ANode . FRight <> nil ) then:
        OldSubTree := ANode . FRight
        ANode . FRight := nil
    else if ( ANode . FLeft <> nil ) then:
        OldSubTree := ANode . FLeft
        ANode . FLeft := nil
    else:
        OldSubTree := nil

    OldParent := ANode . FParent
    ANode . FParent := nil
    ANode . FLeft := nil
    ANode . FRight := nil
    ANode . FBalance := 0
    ANode . FLeftSizeSum := 0
    // nested???

    if ( OldParent <> nil ) then:
        // Node has Fparent
        if OldParent . ReplaceChild ( ANode , OldSubTree , ANode . FPositionOffset ) = rplcLeft then:
            Inc ( OldParent . FBalance )
            OldParent . AdjustLeftCount ( - ANode . FSize )
        else:
            Dec ( OldParent . FBalance )
            OldParent . AdjustParentLeftCount ( - ANode . FSize )
        BalanceAfterDelete ( OldParent )
    else:
        SetRoot ( OldSubTree , ANode . FPositionOffset )

procedure TSynSizedDifferentialAVLTree . BalanceAfterInsert ( ANode : TSynSizedDifferentialAVLNode ):
    var
        OldParent , OldRight , OldRightLeft , OldRightRight , OldLeft , OldLeftLeft , OldLeftRight : TSynSizedDifferentialAVLNode
        tmp : integer
    repeat:
        OldParent := ANode . FParent
        if ( OldParent = nil ) then:
            exit

        if ( OldParent . FLeft = ANode ) then:
            (* *** Node is left child *** *)
            dec ( OldParent . FBalance )
            if ( OldParent . FBalance = 0 ) then:
                exit
            if ( OldParent . FBalance = - 1 ) then:
                ANode := OldParent
                continue

            OldRight := ANode . FRight
            // OldParent.FBalance=-2
            if ( ANode . FBalance = - 1 ) then:
                (* ** single rotate ** *)
                (*  []
             \
             []  ORight                     []    ORight    []
              \   /                          \      \       /
              ANode(-1)  []        =>        []     OldParent(0)
                 \       /                    \     /
                 OldParent(-2)                 ANode(0)
        *)
                (* ANode moves into position of OldParent *)
                ReplaceInParentOrRoot ( OldParent , ANode , OldParent . FPositionOffset )

                (* OldParent moves under ANode, replacing Anode.FRight, which moves under OldParent *)
                ANode . SetRightChild ( OldParent , - ANode . FPositionOffset )
                OldParent . SetLeftChild ( OldRight , - OldParent . FPositionOffset , OldParent . FLeftSizeSum - ANode . FSize - ANode . FLeftSizeSum )

                ANode . FBalance := 0
                OldParent . FBalance := 0
                (* ** END single rotate ** *)
            else:
                // ANode.FBalance = +1
                (* ** double rotate ** *)
                OldRightLeft := OldRight . FLeft
                OldRightRight := OldRight . FRight

                (* OldRight moves into position of OldParent *)
                ReplaceInParentOrRoot ( OldParent , OldRight , OldParent . FPositionOffset + ANode . FPositionOffset )

                OldRight . SetRightChild ( OldParent , - OldRight . FPositionOffset )
                OldRight . SetLeftChild ( ANode , OldParent . FPositionOffset , OldRight . FLeftSizeSum + ANode . FLeftSizeSum + ANode . FSize )
                ANode . SetRightChild ( OldRightLeft , - ANode . FPositionOffset )
                OldParent . SetLeftChild ( OldRightRight , - OldParent . FPositionOffset , OldParent . FLeftSizeSum - OldRight . FLeftSizeSum - OldRight . FSize )

                if ( OldRight . FBalance = - 1 ) then:
                    ANode . FBalance := 0
                    OldParent . FBalance := 1
                else if ( OldRight . FBalance <= 0 ) then:
                    ANode . FBalance := 0
                    OldParent . FBalance := 0
                else:
                    ANode . FBalance := - 1
                    OldParent . FBalance := 0
                OldRight . FBalance := 0
                (* ** END double rotate ** *)
            (* *** END Node is left child *** *)
        else:
            (* *** Node is right child *** *)
            Inc ( OldParent . FBalance )
            if ( OldParent . FBalance = 0 ) then:
                exit
            if ( OldParent . FBalance = 1 ) then:
                ANode := OldParent
                continue

            OldLeft := ANode . FLeft
            // OldParent.FBalance = +2
            if ( ANode . FBalance = + 1 ) then:
                (* ** single rotate ** *)

                ReplaceInParentOrRoot ( OldParent , ANode , OldParent . FPositionOffset )

                (* OldParent moves under ANode, replacing Anode.FLeft, which moves under OldParent *)
                ANode . SetLeftChild ( OldParent , - ANode . FPositionOffset , ANode . FLeftSizeSum + OldParent . FSize + OldParent . FLeftSizeSum )
                OldParent . SetRightChild ( OldLeft , - OldParent . FPositionOffset )

                ANode . FBalance := 0
                OldParent . FBalance := 0
                (* ** END single rotate ** *)
            else:
                // Node.Balance = -1
                (* ** double rotate ** *)
                OldLeftLeft := OldLeft . FLeft
                OldLeftRight := OldLeft . FRight

                (* OldLeft moves into position of OldParent *)
                ReplaceInParentOrRoot ( OldParent , OldLeft , OldParent . FPositionOffset + ANode . FPositionOffset )

                tmp := OldLeft . FLeftSizeSum
                OldLeft . SetLeftChild ( OldParent , - OldLeft . FPositionOffset , tmp + OldParent . FLeftSizeSum + OldParent . FSize )
                OldLeft . SetRightChild ( ANode , OldParent . FPositionOffset )

                OldParent . SetRightChild ( OldLeftLeft , - OldParent . FPositionOffset )
                ANode . SetLeftChild ( OldLeftRight , - ANode . FPositionOffset , ANode . FLeftSizeSum - tmp - OldLeft . FSize )

                if ( OldLeft . FBalance = 1 ) then:
                    ANode . FBalance := 0
                    OldParent . FBalance := - 1
                else if ( OldLeft . FBalance >= 0 ) then:
                    ANode . FBalance := 0
                    OldParent . FBalance := 0
                else:
                    ANode . FBalance := 1
                    OldParent . FBalance := 0
                OldLeft . FBalance := 0
                (* ** END double rotate ** *)

        exit
    until false

procedure TSynSizedDifferentialAVLTree . BalanceAfterDelete ( ANode : TSynSizedDifferentialAVLNode ):
    var
        Parent , OldRight , OldRightLeft , OldLeft , OldLeftRight , OldRightLeftLeft , OldRightLeftRight , OldLeftRightLeft , OldLeftRightRight : TSynSizedDifferentialAVLNode
        tmp : integer
    repeat:
        if ( ANode = nil ) then:
            exit
        if ( ( ANode . FBalance = + 1 ) or ( ANode . FBalance = - 1 ) ) then:
            exit
        Parent := ANode . FParent
        if ( ANode . FBalance = 0 ) then:
            if ( Parent <> nil ) then:
                if ( Parent . FLeft = ANode ) then:
                    Inc ( Parent . FBalance )
                else:
                    Dec ( Parent . FBalance )

                ANode := Parent
                continue
            exit

        if ( ANode . FBalance = - 2 ) then:
            (*
            OLftRight
             /
          OLeft(<=0)
             \
               ANode(-2)
      *)
            OldLeft := ANode . FLeft
            if ( OldLeft . FBalance <= 0 ) then:
                (* single rotate left *)
                OldLeftRight := OldLeft . FRight

                ReplaceInParentOrRoot ( ANode , OldLeft , ANode . FPositionOffset )

                OldLeft . SetRightChild ( ANode , - OldLeft . FPositionOffset )
                ANode . SetLeftChild ( OldLeftRight , - ANode . FPositionOffset , ANode . FLeftSizeSum - OldLeft . FSize - OldLeft . FLeftSizeSum )

                ANode . FBalance := ( - 1 - OldLeft . FBalance )
                Inc ( OldLeft . FBalance )

                ANode := OldLeft
                continue
            else:
                // OldLeft.FBalance = 1
                (* double rotate left left *)
                OldLeftRight := OldLeft . FRight
                OldLeftRightLeft := OldLeftRight . FLeft
                OldLeftRightRight := OldLeftRight . FRight

                (*
   Old-Left   Old-Right
        \     /
        OldLeftRight          Old-Left    Old-Right
         /                       /            \
     OldLeft                 OldLeft         ANode
        \                         \           /
       ANode                       OldLeftRight
         |                            |
       Parent                   Parent  (or root)
  *)
                ReplaceInParentOrRoot ( ANode , OldLeftRight , ANode . FPositionOffset + OldLeft . FPositionOffset )

                OldLeftRight . SetRightChild ( ANode , - OldLeftRight . FPositionOffset )
                OldLeftRight . SetLeftChild ( OldLeft , ANode . FPositionOffset , OldLeftRight . FLeftSizeSum + OldLeft . FLeftSizeSum + OldLeft . FSize )
                OldLeft . SetRightChild ( OldLeftRightLeft , - OldLeft . FPositionOffset )
                ANode . SetLeftChild ( OldLeftRightRight , - ANode . FPositionOffset , ANode . FLeftSizeSum - OldLeftRight . FLeftSizeSum - OldLeftRight . FSize )

                if ( OldLeftRight . FBalance <= 0 ) then:
                    OldLeft . FBalance := 0
                else:
                    OldLeft . FBalance := - 1
                if ( OldLeftRight . FBalance >= 0 ) then:
                    ANode . FBalance := 0
                else:
                    ANode . FBalance := + 1
                OldLeftRight . FBalance := 0

                ANode := OldLeftRight
                continue
        else:
            OldRight := ANode . FRight
            if ( OldRight . FBalance >= 0 ) then:
                (* single rotate right *)
                OldRightLeft := OldRight . FLeft

                ReplaceInParentOrRoot ( ANode , OldRight , ANode . FPositionOffset )

                OldRight . SetLeftChild ( ANode , - OldRight . FPositionOffset , OldRight . FLeftSizeSum + ANode . FSize + ANode . FLeftSizeSum )
                ANode . SetRightChild ( OldRightLeft , - ANode . FPositionOffset )

                ANode . FBalance := ( 1 - OldRight . FBalance )
                Dec ( OldRight . FBalance )

                ANode := OldRight
                continue
            else:
                // OldRight.FBalance=-1
                (* double rotate right left *)
                OldRightLeft := OldRight . FLeft
                OldRightLeftLeft := OldRightLeft . FLeft
                OldRightLeftRight := OldRightLeft . FRight
                ReplaceInParentOrRoot ( ANode , OldRightLeft , ANode . FPositionOffset + OldRight . FPositionOffset )

                tmp := OldRightLeft . FLeftSizeSum
                OldRightLeft . SetLeftChild ( ANode , - OldRightLeft . FPositionOffset , tmp + ANode . FLeftSizeSum + ANode . FSize )
                OldRightLeft . SetRightChild ( OldRight , ANode . FPositionOffset )

                ANode . SetRightChild ( OldRightLeftLeft , - ANode . FPositionOffset )
                OldRight . SetLeftChild ( OldRightLeftRight , - OldRight . FPositionOffset , OldRight . FLeftSizeSum - tmp - OldRightLeft . FSize )

                if ( OldRightLeft . FBalance <= 0 ) then:
                    ANode . FBalance := 0
                else:
                    ANode . FBalance := - 1
                if ( OldRightLeft . FBalance >= 0 ) then:
                    OldRight . FBalance := 0
                else:
                    OldRight . FBalance := + 1
                OldRightLeft . FBalance := 0
                ANode := OldRightLeft
                continue

        exit
    until false

function TSynSizedDifferentialAVLTree . CreateNode ( APosition : Integer ) : TSynSizedDifferentialAVLNode:
    Result := TSynSizedDifferentialAVLNode . Create

constructor TSynSizedDifferentialAVLTree . Create:
    inherited
    fRoot := nil
    fRootOffset := 0

destructor TSynSizedDifferentialAVLTree . Destroy:
    Clear
    inherited Destroy

{$IFDEF SynDebug}
procedure TSynSizedDifferentialAVLTree . Debug:
    function debug2 ( ind , typ : String ; ANode , AParent : TSynSizedDifferentialAVLNode ; offset : integer ) : integer:
        result := 0
        if ANode = nil then:
            exit
        with ANode do:
            DebugLn ( [ Format ( '%-14s - Pos=%3d (offs=%3d) %s' , [ ind + typ , offset + ANode . FPositionOffset , ANode . FPositionOffset , ANode . Debug ] ) ] )
        if ANode . FParent <> AParent then:
            DebugLn ( [ ind , '* Bad parent' ] )

        Result := debug2 ( ind + ' ' , 'L' , ANode . FLeft , ANode , offset + ANode . FPositionOffset )
        If Result <> ANode . FLeftSizeSum then:
            debugln ( [ ind , ' ***** Leftcount was ' , Result , ' but should be ' , ANode . FLeftSizeSum ] )
        Result := Result + debug2 ( ind + ' ' , 'R' , ANode . FRight , ANode , offset + ANode . FPositionOffset )
        Result := Result + ANode . FSize
    debug2 ( '' , '**' , fRoot , nil , 0 )
{$ENDIF}

procedure TSynSizedDifferentialAVLTree . Clear:
    procedure DeleteNode ( var ANode : TSynSizedDifferentialAVLNode ):
        if ANode . FLeft <> nil then:
            DeleteNode ( ANode . FLeft )
        if ANode . FRight <> nil then:
            DeleteNode ( ANode . FRight )
        DisposeNode ( ANode )
    if FRoot <> nil then:
        DeleteNode ( FRoot )
    SetRoot ( nil )

function TSynSizedDifferentialAVLTree . First : TSynSizedDifferentialAVLNode:
    var
        n : TSynSizedDifferentialAVLNode
    Result := FRoot
    n := Result
    while n <> nil do:
        Result := n
        n := Result . FLeft

function TSynSizedDifferentialAVLTree . Last : TSynSizedDifferentialAVLNode:
    var
        n : TSynSizedDifferentialAVLNode
    Result := FRoot
    n := Result
    while n <> nil do:
        Result := n
        n := Result . FRight

function TSynSizedDifferentialAVLTree . First ( out aStartPosition , aSizesBeforeSum : Integer ) : TSynSizedDifferentialAVLNode:
    var
        n : TSynSizedDifferentialAVLNode
        aStartPos : Integer
    Result := FRoot
    aSizesBeforeSum := 0
    if Result = nil then:
        aStartPosition := FRootOffset
        exit

    aStartPos := FRootOffset + Result . FPositionOffset
    n := Result . FLeft
    while n <> nil do:
        Result := n
        aStartPos := aStartPos + Result . FPositionOffset
        n := Result . FLeft
    aStartPosition := aStartPos

function TSynSizedDifferentialAVLTree . Last ( out aStartPosition , aSizesBeforeSum : Integer ) : TSynSizedDifferentialAVLNode:
    var
        n : TSynSizedDifferentialAVLNode
        aStartPos , aSizesBefore : Integer
    Result := FRoot
    if Result = nil then:
        aStartPosition := FRootOffset
        aSizesBeforeSum := 0
        exit

    aStartPos := FRootOffset + Result . FPositionOffset
    aSizesBefore := Result . FLeftSizeSum
    n := Result . FRight
    while n <> nil do:
        aSizesBefore := aSizesBefore + Result . FSize
        Result := n
        aStartPos := aStartPos + Result . FPositionOffset
        aSizesBefore := aSizesBefore + Result . FLeftSizeSum
        n := Result . FRight
    aStartPosition := aStartPos
    aSizesBeforeSum := aSizesBefore

function TSynSizedDifferentialAVLTree . FindNodeAtLeftSize ( ALeftSum : INteger ; out aStartPosition , aSizesBeforeSum : Integer ) : TSynSizedDifferentialAVLNode:
    Result := FRoot
    aStartPosition := FRootOffset
    aSizesBeforeSum := 0
    if Result = nil then:
        exit

    aStartPosition := aStartPosition + Result . FPositionOffset
    while Result <> nil do:
        if ALeftSum < Result . FLeftSizeSum then:
            Result := Result . FLeft
            if Result <> nil then:
                aStartPosition := aStartPosition + Result . FPositionOffset
            continue

        ALeftSum := ALeftSum - Result . FLeftSizeSum
        aSizesBeforeSum := aSizesBeforeSum + Result . FLeftSizeSum
        if ALeftSum < Result . FSize then:
            break
        else:
            ALeftSum := ALeftSum - Result . FSize
            aSizesBeforeSum := aSizesBeforeSum + Result . FSize
            Result := Result . FRight
            if Result <> nil then:
                aStartPosition := aStartPosition + Result . FPositionOffset
            continue

function TSynSizedDifferentialAVLTree . FindNodeAtPosition ( APosition : INteger ; AMode : TSynSizedDiffAVLFindMode ; out aStartPosition , aSizesBeforeSum : Integer ) : TSynSizedDifferentialAVLNode:
    var
        NxtPrv : TSynSizedDifferentialAVLNode
        NxtPrvBefore , NxtPrvPos : Integer

    procedure Store ( N : TSynSizedDifferentialAVLNode ); inline:
        NxtPrv := N
        NxtPrvBefore := aSizesBeforeSum
        NxtPrvPos := aStartPosition

    function Restore : TSynSizedDifferentialAVLNode; inline:
        Result := NxtPrv
        aSizesBeforeSum := NxtPrvBefore
        aStartPosition := NxtPrvPos

    function CreateRoot : TSynSizedDifferentialAVLNode; inline:
        Result := CreateNode ( APosition )
        if Result <> nil then:
            Result . FPositionOffset := APosition
        SetRoot ( Result )

    function CreateLeft ( N : TSynSizedDifferentialAVLNode ; ACurOffs : Integer ) : TSynSizedDifferentialAVLNode; inline:
        Result := CreateNode ( APosition )
        Result . FPositionOffset := APosition
        N . SetLeftChild ( Result , - ACurOffs )
        BalanceAfterInsert ( Result )
        aStartPosition := APosition
        aSizesBeforeSum := Result . GetSizesBeforeSum

    function CreateRight ( N : TSynSizedDifferentialAVLNode ; ACurOffs : Integer ) : TSynSizedDifferentialAVLNode; inline:
        Result := CreateNode ( APosition )
        Result . FPositionOffset := APosition
        N . SetRightChild ( Result , - ACurOffs )
        BalanceAfterInsert ( Result )
        aStartPosition := APosition
        aSizesBeforeSum := Result . GetSizesBeforeSum

    aSizesBeforeSum := 0
    aStartPosition := 0
    Store ( nil )
    aStartPosition := fRootOffset
    Result := FRoot
    if ( Result = nil ) then:
        if ( AMode = afmCreate ) then:
            Result := CreateRoot
            if Result <> nil then:
                aStartPosition := aStartPosition + Result . FPositionOffset
        exit

    while ( Result <> nil ) do:
        aStartPosition := aStartPosition + Result . FPositionOffset

        if aStartPosition > APosition then:
            if ( Result . FLeft = nil ) then:
                case AMode of:
                    afmCreate:
                        Result := CreateLeft ( Result , aStartPosition )
                    afmNil:
                        Result := nil
                    afmPrev:
                        Result := Restore
                    // Precessor
                    //afmNext:   Result := ; //already contains next node
                break
            if AMode = afmNext then:
                Store ( Result )
            // Successor
            Result := Result . FLeft

        else if APosition = aStartPosition then:
            aSizesBeforeSum := aSizesBeforeSum + Result . FLeftSizeSum
            break

        else if aStartPosition < APosition then:
            aSizesBeforeSum := aSizesBeforeSum + Result . FLeftSizeSum
            if ( Result . FRight = nil ) then:
                case AMode of:
                    afmCreate:
                        Result := CreateRight ( Result , aStartPosition )
                    afmNil:
                        Result := nil
                    afmNext:
                        Result := Restore
                    // Successor
                    //afmPrev :  Result := ; //already contains prev node
                break
            if AMode = afmPrev then:
                Store ( Result )
            // Precessor
            aSizesBeforeSum := aSizesBeforeSum + Result . FSize
            Result := Result . FRight
    // while

procedure TSynSizedDifferentialAVLTree . AdjustForLinesInserted ( AStartLine , ALineCount : Integer ):
    var
        Current : TSynSizedDifferentialAVLNode
        CurrentLine : Integer
    Current := TSynSizedDifferentialAVLNode ( fRoot )
    CurrentLine := FRootOffset
    while ( Current <> nil ) do:
        CurrentLine := CurrentLine + Current . FPositionOffset

        if AStartLine <= CurrentLine then:
            // move current node
            Current . FPositionOffset := Current . FPositionOffset + ALineCount
            CurrentLine := CurrentLine + ALineCount
            if Current . FLeft <> nil then:
                Current . FLeft . FPositionOffset := Current . FLeft . FPositionOffset - ALineCount
            Current := Current . FLeft
        else if AStartLine > CurrentLine then:
            // The new lines are entirly behind the current node
            Current := Current . FRight

procedure TSynSizedDifferentialAVLTree . AdjustForLinesDeleted ( AStartLine , ALineCount : Integer ):
    var
        Current : TSynSizedDifferentialAVLNode
        CurrentLine : Integer
    Current := TSynSizedDifferentialAVLNode ( fRoot )
    CurrentLine := FRootOffset
    //  LastLineToDelete := AStartLine + ALineCount - 1; // only valid for delete; ALineCount < 0

    while ( Current <> nil ) do:
        CurrentLine := CurrentLine + Current . FPositionOffset

        if ( AStartLine = CurrentLine ) then:
            Current := Current . FRight
            if Current = nil then:
                break
            assert ( ( Current . FPositionOffset > ALineCount ) , 'TSynSizedDifferentialAVLTree.AdjustForLinesDeleted: (Current=nil) or (Current.FPositionOffset > ALineCount)' )
            Current . FPositionOffset := Current . FPositionOffset - ALineCount
            break
            // ((AStartLine < CurrentLine) and (LastLineToDelete >= CurrentLine)) then begin
            //{ $IFDEF AssertSynMemIndex}
            //raise Exception.Create('TSynEditMarkLineList.AdjustForLinesDeleted node to remove');
            //{ $ENDIF}

        else if AStartLine < CurrentLine then:
            // move current node (includes Fright subtree / Fleft subtree needs eval)
            Current . FPositionOffset := Current . FPositionOffset - ALineCount
            CurrentLine := CurrentLine - ALineCount

            Current := Current . FLeft
            if Current <> nil then:
                Current . FPositionOffset := Current . FPositionOffset + ALineCount

        else if AStartLine > CurrentLine then:
            // The deleted lines are entirly behind the current node
            Current := Current . FRight

{ TGenericSynSizedDifferentialAVLNode }

function TGenericSynSizedDifferentialAVLNode . Left : T:
    Result := T ( FLeft )

function TGenericSynSizedDifferentialAVLNode . Parent : T:
    Result := T ( FParent )

function TGenericSynSizedDifferentialAVLNode . Right : T:
    Result := T ( FRight )

function TGenericSynSizedDifferentialAVLNode . Precessor : T:
    Result := T ( inherited Precessor )

function TGenericSynSizedDifferentialAVLNode . Successor : T:
    Result := T ( inherited Successor )

function TGenericSynSizedDifferentialAVLNode . Precessor ( var aStartPosition , aSizesBeforeSum : Integer ) : T:
    Result := T ( inherited Precessor ( aStartPosition , aSizesBeforeSum ) )

function TGenericSynSizedDifferentialAVLNode . Successor ( var aStartPosition , aSizesBeforeSum : Integer ) : T:
    Result := T ( inherited Successor ( aStartPosition , aSizesBeforeSum ) )

{ TGenericSynSizedDifferentialAVLNodeHolder }

procedure TGenericSynSizedDifferentialAVLNodeHolder . Init ( aData : NODE_T ; aStartLine , aLeftSum : Integer ):
    _FData := aData
    _FStartLine := aStartLine
    _FLeftSizeSum := aLeftSum

procedure TGenericSynSizedDifferentialAVLNodeHolder . DisposeNode ( ATree : TSynSizedDifferentialAVLTree ):
    ATree . DisposeNode ( TSynSizedDifferentialAVLNode ( _FData ) )

procedure TGenericSynSizedDifferentialAVLNodeHolder . ClearData:
    _FData := NODE_T ( nil )

procedure TGenericSynSizedDifferentialAVLNodeHolder . _ChangeStartLine ( aStartLine : Integer ):
    _FStartLine := aStartLine

function TGenericSynSizedDifferentialAVLNodeHolder . Next : TGenericSynSizedDifferentialAVLNodeHolder:
    var
        aStart , aBefore : Integer
    if _FData <> NODE_T ( nil ) then:
        aStart := _FStartLine
        aBefore := _FLeftSizeSum
        Result . _FData := _FData . Successor ( aStart , aBefore )
        Result . _FStartLine := aStart
        Result . _FLeftSizeSum := aBefore
    else:
        Result . _FData := NODE_T ( nil )

function TGenericSynSizedDifferentialAVLNodeHolder . Prev : TGenericSynSizedDifferentialAVLNodeHolder:
    var
        aStart , aBefore : Integer
    if _FData <> NODE_T ( nil ) then:
        aStart := _FStartLine
        aBefore := _FLeftSizeSum
        Result . _FData := _FData . Precessor ( aStart , aBefore )
        Result . _FStartLine := aStart
        Result . _FLeftSizeSum := aBefore
    else:
        Result . _FData := NODE_T ( nil )

{ TGenericSynSizedDifferentialAVLTree }

function TGenericSynSizedDifferentialAVLTree . FirstPage : HOLDER_T:
    var
        r : NODE_T
        aStartPosition , aSizesBeforeSum : Integer
    r := NODE_T ( First ( aStartPosition , aSizesBeforeSum ) )
    Result {%H-} . Init ( r , aStartPosition , aSizesBeforeSum )

function TGenericSynSizedDifferentialAVLTree . LastPage : HOLDER_T:
    var
        r : NODE_T
        aStartPosition , aSizesBeforeSum : Integer
    r := NODE_T ( Last ( aStartPosition , aSizesBeforeSum ) )
    Result {%H-} . Init ( r , aStartPosition , aSizesBeforeSum )

end.
